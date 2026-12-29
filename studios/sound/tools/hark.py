"""Reads what game/tests/hark.gd recorded:   python hark.py C:/folder [bus]
For each bus how loud it is; the jumps (a sample that leaps far beyond what the last ones foretold) with what sounded then; and whose it is: a crack that lies in a bed's own recording is no fault."""
import glob, json, os, sys
import numpy as np

def load(d, bus): return np.fromfile(f"{d}/{bus}.f32", "<f4").reshape(-1, 2).astype(float)

def residual(x, order=16, block=4096):
	"""What a linear foretelling from the last 16 samples does not explain, block by block."""
	out = np.zeros_like(x)
	for i in range(0, len(x), block):
		s = x[max(0, i - order):i + block]
		if np.abs(s).max() < 1e-7: continue
		r = np.correlate(s, s, "full")[len(s) - 1:len(s) + order]
		R = np.array([[r[abs(a - b)] for b in range(order)] for a in range(order)]) + np.eye(order) * r[0] * 1e-5
		c = np.linalg.solve(R, r[1:])
		out[i:i + block] = np.convolve(np.r_[1, -c], s)[:len(s)][-len(x[i:i + block]):]
	return out

def jumps(x, k=14):
	"""Where the residual stands k times above its own neighbourhood (20 ms)."""
	r = np.abs(residual(x)); w = 882
	level = np.sqrt(np.convolve(r * r, np.ones(w) / w, "same")) + 1e-9
	i = np.flatnonzero(r > np.maximum(k * np.median(level), 6 * level)); o = []
	for q in i:
		if not o or q - o[-1][0] > 220: o.append([q, r[q] / np.median(level), r[q]])
		elif r[q] > o[-1][2]: o[-1] = [q, r[q] / np.median(level), r[q]]
	return o

_own = {}
def whose(m, q, beds, rate):
	"""Which bed's recording has this very wave in it, and how alike (1 = the same): 8 ms round the jump, looked for all through the file."""
	from lab import read
	root = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../game/sounds"); w = m[max(0, q - 176):q + 176] ; best = ("", 0.0)
	if len(w) < 352: return best
	w = np.diff(w); w = w - w.mean(); w /= np.linalg.norm(w) + 1e-12
	for n in beds:
		for f in glob.glob(f"{root}/*/{n}_*.*"):
			if f.endswith(".import"): continue
			if f not in _own: _own[f] = np.diff(read(f, sr=int(rate)))
			x = _own[f]; k = 1 << int(np.ceil(np.log2(len(x) + len(w)))); c = np.fft.irfft(np.fft.rfft(x, k) * np.conj(np.fft.rfft(w, k)), k)[:len(x) - len(w)]
			s = np.r_[0, np.cumsum(x * x)]; e = np.sqrt(np.maximum(s[len(w):len(w) + len(c)] - s[:len(c)], 1e-10)); a = float(np.abs(c / e).max())
			if a > best[1]: best = (n, a)
	return best

if __name__ == "__main__":
	d = sys.argv[1]; J = json.load(open(d + "/hark.json")); R = J["rows"]; rate = J["rate"]
	n = np.array([r["n"] for r in R])
	for b in ["Master", "Effects", "World", "Outside", "Music"]:
		x = load(d, b); m = x.mean(1); o = jumps(m)
		print("%-8s rms %6.1f dB, peak %6.1f dB, %d jumps" % (b, 20 * np.log10(np.sqrt((m ** 2).mean()) + 1e-9), 20 * np.log10(np.abs(x).max() + 1e-9), len(o)))
		if b in (sys.argv[2:] or ["World"]):
			for q in sorted(sorted(o, key=lambda q: -q[1])[:40]):
				f = min(len(R) - 1, int(np.searchsorted(n, q[0]))); f0 = max(0, f - 4)
				was = {(a[0], a[1]): a for a in R[f0]["on"]}; new = [a[1] for a in R[f]["on"] if (a[0], a[1]) not in was or was[(a[0], a[1])][2] > a[2] + .02]
				end = [f"{k[1]} at {a[2]:.2f} of {a[5]:.2f}" for k, a in was.items() if not any((z[0], z[1]) == k and z[2] >= a[2] - .02 for z in R[f]["on"])]
				o_, a_ = whose(m, q[0], R[f]["beds"], rate)
				print("   %7.3f s  x%-4.0f %6.1f dB  %-22s fire %.2f %s  begun %s  ended %s" % (q[0] / rate, q[1], 20 * np.log10(q[2] + 1e-9), "%s %.2f" % (o_, a_), R[f]["fire"], "" if R[f]["at"] else "(none)", new, end))

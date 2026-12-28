"""How a struck thing rings, in numbers, to choose recordings for a parry by: how fast it bites, how long until it is a tenth (after 20 ms), how much of it lies where metal
bites the ear (3.5 to 9 kHz), its strongest tones and how long they last, and how rough they are against each other.   python ring.py FILES or NAMES (kenney by name)"""
import sys
from new_effects import *

def tones(x, k=5):
    m = x[int(.03 * SR):int(.03 * SR) + int(.35 * SR)]; N = 1 << 17; F = np.abs(np.fft.rfft(m * np.hanning(len(m)), N)); f = np.fft.rfftfreq(N, 1 / SR); F[(f < 150) | (f > 12000)] = 0; L = []
    for _ in range(k):
        i = int(F.argmax()); L.append((f[i], float(F[i]))); F[(f > f[i] * .965) & (f < f[i] * 1.035)] = 0
    t = L[0][1]; return [(int(a), round(float(db(b / t)))) for a, b in L]

def rough(T):
    """Two tones closer than about a third of an octave in the critical band rub (Plomp and Levelt, summed over the pairs)."""
    r = 0
    for i, (a, u) in enumerate(T):
        for b, v in T[i + 1:]: s = .24 / (.021 * min(a, b) + 19); d = abs(a - b) * s; r += lin(u + v) * (np.exp(-3.5 * d) - np.exp(-5.75 * d))
    return r

def ring(x):
    e = frames(x, .008, .002); p = int(e.argmax()); q = np.nonzero(e > e[p] * .1)[0][-1]; a = np.nonzero(e > e[p] * lin(-30))[0][0]
    late = e[min(len(e) - 1, p + 10):]; h = np.nonzero(late < late[0] * lin(-12))[0]; F = np.abs(np.fft.rfft(x)) ** 2; f = np.fft.rfftfreq(len(x), 1 / SR); T = tones(np.concatenate([x[p * int(.002 * SR):], np.zeros(SR)]))
    return "bite %3d ms, tenth %4d ms, ring -12 dB after %4d ms, centre %4d, sharp %2d%%, low %2d%%, rough %.2f, tones %s" % ((p - a) * 2, (q - p) * 2, (h[0] if len(h) else len(late)) * 2, (F * f).sum() / F.sum(), 100 * F[(f > 3500) & (f < 9000)].sum() / F.sum(), 100 * F[f < 300].sum() / F.sum(), rough(T), " ".join("%d/%d" % t for t in T))

if __name__ == "__main__":
    for n in sys.argv[1:]:
        try: x = ref(n, -30)[:int(2.5 * SR)]; print("%-34s %.2fs %s" % (os.path.basename(n)[-34:], len(x) / SR, ring(x)))
        except Exception as e: print(n, e)

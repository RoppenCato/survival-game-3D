"""The raid's music measured: does it drive, is anything lost or in the way, does it stay in one key? (warsong.py makes it.) Doug, SD's.
    python warlook.py song a b c            each version as the game would play it, state by state: loudness, how hard and how often strokes begin, the pulse, the balance; beside it the songs there are
    python warlook.py answer a harpa1 ...   what the song model played, against the group it was given
Nothing here plays anything."""
import sys
import song_check
from band import *
import warsong as W


def strokes(y, bpm):
    """How sharply things begin (dB from one hundredth to the next, the strongest twentieth), how many clear strokes a second, and how much of the coming and going keeps the pulse (0 to 1)."""
    m = y.mean(1); e = db(frames(highpass(m, 1200), .012, .006) + 1e-5); lo = db(frames(lowpass(m, 160), .02, .006) + 1e-5); n = min(len(e), len(lo)); d = np.maximum(0, np.diff(e[:n])) + np.maximum(0, np.diff(lo[:n])); start = float(np.percentile(np.diff(e), 98)); top = np.percentile(d, 99)
    k = [i for i in range(2, len(d) - 2) if d[i] == d[max(0, i - 8):i + 9].max() and d[i] > top * .4]; z = d - d.mean(); A = np.fft.irfft(np.abs(np.fft.rfft(z, 2 * len(z))) ** 2)[:len(z)]; A = A / A[0]; b = 60 / bpm / .006
    return start, len(k) / (len(d) * .006), float(max(A[int(b * q) - 2:int(b * q) + 3].max() for q in (1, 2, 4)))


def line_(name, y, bpm):
    F = facts(y); s, many, p = strokes(y, bpm); low = lowpass(y.mean(1), 100); e = frames(low, .05, .025); print("  %-10s loud %.1f crest %.1f | begins %.1f dB, %.1f strokes a second, keeps the pulse %.2f, the bottom goes %.0f dB up and down | %s" % (name, F["loud"], F["crest"], s, many, p, float(np.percentile(db(e), 95) - np.percentile(db(e), 20)), F["bands"]))


if __name__ == "__main__":
    if sys.argv[1] == "song":
        for v in sys.argv[2:]:
            X, E, H = W.got(v); R_, T_, _ = W.rules(); bpm = H["bpm"]; print("%s: %d beats a minute, %d bars, %.0f s; the layers' chroma against D or A as home: %s" % (v, bpm, H["bars"], H["bars"] * 240 / bpm, ""))
            for st in ("near", "up", "storm", "ours", "home"):
                tune = {"near": [], "up": ["harpa"], "storm": ["men", "harpa"], "ours": ["men"], "home": ["harpa"]}[st]; y = sum(x * (np.sin(np.pi / 2 * (R_[st].get(p, [0, 0])[0] * .4 + R_[st].get(p, [0, 0])[1] * .6)) if p not in ("harpa", "lur", "men") else float(p in tune)) for p, x in X.items()); line_(st, y, bpm)
            for k, x in E.items(): line_(k, x, bpm)
            rms = lambda p, a, b: float(db(np.sqrt((weighted(X[p][int(a):int(b)].mean(1)) ** 2).mean()) + 1e-9)); bar = 240 / bpm * SR; ph = W.PHRASE[v]
            for p in X: print("    %-8s by phrases of %d bars: %s" % (p, ph, " ".join("%.0f" % rms(p, k * ph * bar, (k + 1) * ph * bar) for k in range(H["bars"] // ph))))
    elif sys.argv[1] == "old":
        for f, b in (("new/song_fight.ogg", 132), ("new/song_rite.ogg", 72), ("old/" + sys.argv[2], 120) if len(sys.argv) > 2 else ("new/song_sea_voyage.ogg", 108)): line_(os.path.basename(f)[:-4][-10:], song_check.load(os.path.join(GAME, f)), b)
    else: W.look_answer(sys.argv[2], sys.argv[3:])

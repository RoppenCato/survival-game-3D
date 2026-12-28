"""Old against new, by measurement: what each sound should be like, how far each set is from it, and which is therefore used.
     python compare.py            measures all the new ones, writes studios/sound/compared.txt and drops from new/index.json what came out worse
   A sound is a point for each thing it does as it should; the new one must have at least as many as the old."""
import json, os, sys
from lab import *

NEW, OLD = os.path.join(GAME, "new"), os.path.join(GAME, "old")
# what is wanted, by kind: (what, lowest, highest). late: ms from the file's start to its strike; low: share under 125 Hz; mid: share 1 to 4 kHz;
# air: share over 8 kHz; differ: how unlike its takes are (dB, over the pitch); takes: how many
WANT = {
    "blow":  [("late", 0, 9), ("attack_ms", 0, 6), ("to20_ms", 40, 330), ("low", 0, .30), ("mid", .15, .85), ("differ", 3, 99), ("takes", 4, 99)],
    "hit":   [("late", 0, 6), ("attack_ms", 0, 5), ("to20_ms", 40, 260), ("low", 0, .20), ("mid", .30, .90), ("centre", 700, 2400), ("differ", 3, 99), ("takes", 4, 99)],
    "heavy": [("late", 0, 90), ("to20_ms", 120, 1500), ("low", 0, .55), ("mid", .08, .8), ("differ", 3, 99), ("takes", 3, 99)],
    "ring":  [("late", 0, 6), ("attack_ms", 0, 5), ("to20_ms", 90, 320), ("low", 0, .10), ("mid", .25, .9), ("centre", 1200, 4500), ("differ", 2, 99), ("takes", 4, 99)],
    "air":   [("late", 0, 170), ("attack_ms", 20, 170), ("low", 0, .12), ("mid", .02, .6), ("centre", 280, 1900), ("differ", 2, 99), ("takes", 4, 99)],
    "soft":  [("late", 0, 420), ("low", 0, .30), ("mid", .10, .95), ("air", 0, .15), ("differ", 3, 99), ("takes", 4, 99)],
    "step":  [("late", 0, 45), ("to20_ms", 25, 330), ("low", 0, .25), ("mid", .15, .9), ("air", 0, .12), ("differ", 2.5, 99), ("takes", 6, 99)],
    "voice": [("late", 0, 260), ("low", 0, .30), ("mid", .08, .95), ("differ", 3, 99), ("harm", .05, 1), ("takes", 4, 99)],
    "call":  [("sec", .4, 9), ("low", 0, .05), ("rough", .06, 9), ("differ", 2, 99), ("takes", 4, 99)],
    "long":  [("low", 0, .40), ("mid", .02, .95), ("differ", 2.5, 99), ("takes", 4, 99)],
    "bed":   [("sec", 9, 60), ("seam", 0, 1.6), ("lump", 0, 2.5), ("low", 0, .35), ("whistle", 0, 14)],
}


def third(x):
    f = np.geomspace(100, 12000, 22); n = max(len(x), 8192); P = np.abs(np.fft.rfft(x, n)) ** 2; w = np.fft.rfftfreq(n, 1 / SR)
    v = np.array([P[(w >= a) & (w < b)].sum() + 1e-12 for a, b in zip(f, f[1:])]); v = 10 * np.log10(v / v.sum()); return np.maximum(v, -45)


def facts(files, folder, kind):
    X = [read(os.path.join(folder, f)) for f in files]; M = [measure(x) for x in X]; q = {}
    for k in ("attack_ms", "to20_ms", "centre", "sec", "loud"): q[k] = float(np.median([m[k] for m in M]))
    B = np.array([m["bands"] for m in M]) / 100
    q["low"] = float(B[:, 0].mean()); q["mid"] = float(B[:, 4:6].sum(1).mean()); q["air"] = float(B[:, 7].mean())
    late = []
    for x in X: e = frames(x, 0.003, 0.0005); late.append(float(np.nonzero(e > e.max() * lin(-6))[0][0] * 0.5))
    q["late"] = float(np.median(late)); q["takes"] = len(X)
    T = [third(x) for x in X]
    q["differ"] = float(np.mean([np.abs(a - b).mean() for i, a in enumerate(T) for b in T[:i]])) if len(T) > 1 else 0.0
    if kind == "bed":
        x = X[0]; q["seam"] = seam(x); e = db(frames(np.concatenate([x, x[:SR]]), 0.4, 0.05)); q["lump"] = float(e.std())
        n = 8192; S = np.mean([np.abs(np.fft.rfft(x[i:i + n] * np.hanning(n))) ** 2 for i in range(0, len(x) - n, n)], 0)[20:2500]
        q["whistle"] = float((10 * np.log10(S) - np.convolve(10 * np.log10(S), np.ones(61) / 61, "same"))[31:-31].max())     # a tone standing out of the noise
    if kind in ("voice", "call"):
        h, r = [], []
        for x in X:
            c = int(frames(x, 0.05, 0.005).argmax() * 0.005 * SR); y = x[c:c + 2048]; y = np.pad(y, (0, 2048 - len(y)))
            a = np.fft.irfft(np.abs(np.fft.rfft(y * np.hanning(2048), 4096)) ** 2); a /= a[0] + 1e-12; h.append(a[40:600].max())      # a voice: it repeats itself
            n = 1024; F = np.abs(np.stack([np.fft.rfft(x[i:i + n] * np.hanning(n)) for i in range(0, max(1, len(x) - n), n // 2)])) + 1e-9
            k = F[F.max(1) > F.max() * .05]; k = k / k.sum(1, keepdims=True); r.append(float(np.abs(np.diff(k, axis=0)).sum(1).mean()) if len(k) > 2 else 0)
        q["harm"] = float(np.median(h)); q["rough"] = float(np.median(r))
    return q


def points(q, kind): return [(k, lo <= round(q[k], 3) <= hi) for k, lo, hi in WANT[kind]]


if __name__ == "__main__":
    import new_effects as E
    ip = os.path.join(NEW, "index.json"); idx = json.load(open(ip, encoding="utf8")); old = json.load(open(os.path.join(OLD, "index.json"), encoding="utf8"))["sounds"]
    out, drop = [], []
    for n, a in E.ABOUT.items():
        if n not in idx["sounds"]: continue
        kind = a["kind"]; new = idx["sounds"][n]; b = n.split("@")[0]
        N = facts(new["f"], NEW, kind); pn = points(N, kind)
        show = lambda q: "late %4.0f att %5.1f to-20 %5.0f mid %5d low %3d 1-4k %3d air %2d differ %4.1f takes %d" % (q["late"], q["attack_ms"], q["to20_ms"], q["centre"], 100 * q["low"], 100 * q["mid"], 100 * q["air"], q["differ"], q["takes"]) + ("  seam %.2f lump %.1f tone %.0f %.0fs" % (q["seam"], q["lump"], q["whistle"], q["sec"]) if kind == "bed" else "")
        miss = lambda p: " ".join(k for k, ok in p if not ok) or "-"
        if b in old:
            O = facts(old[b]["f"], OLD, kind); po = points(O, kind); so, sn = sum(ok for _, ok in po), sum(ok for _, ok in pn)
            worse = sn < so
            out.append("%-13s %-5s old %d/%d  %s  | misses %s" % (n, kind, so, len(po), show(O), miss(po)))
            out.append("%-13s %-5s new %d/%d  %s  | misses %s%s" % ("", "", sn, len(pn), show(N), miss(pn), "   WORSE, NOT USED" if worse else ""))
            if worse: drop.append(n)
        else: out.append("%-13s %-5s new %d/%d  %s  | misses %s   (nothing old to replace)" % (n, kind, sum(ok for _, ok in pn), len(pn), show(N), miss(pn)))
    print("\n".join(out)); print("worse:", drop)
    if "keep" not in sys.argv:
        head = "Made by studios/sound/tools/compare.py. late: ms to the strike; att: ms from first sound to nearly full; to-20: ms to a tenth of it; mid: centre in Hz;\nlow, 1-4k, air: per cent under 125 Hz, in 1 to 4 kHz, over 8 kHz; differ: dB between takes. Points: how many of the wanted things it has (WANT in the script).\n\n"
        open(os.path.join(STUDIO, "compared.txt"), "w", encoding="utf8").write(head + "\n".join(out) + "\n\nWorse than the old, so not used: " + (", ".join(drop) or "none") + "\n")
        for n in drop:
            for f in idx["sounds"].pop(n)["f"]: os.remove(os.path.join(NEW, f))
        json.dump(idx, open(ip, "w", encoding="utf8"), ensure_ascii=False, indent=1)

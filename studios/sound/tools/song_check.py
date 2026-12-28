"""The finished songs against the old ones, measured: length, top, loudness, thinnest second, seam, width, balance by pitch;
and whether they are the same music: the notes sounding in every beat (chroma) laid beside the old version's.
    python song_check.py [names]      also writes ../compared_songs.txt when all are looked at"""
import json, sys
from band import *
OLD, NEW = os.path.join(GAME, "old"), os.path.join(GAME, "new")
SAME = {"day": (118, 100, 1, 1), "night": (72, 48, 1, 1), "village": (108, 56, 1, 1), "sea": (84, 20, 1, 1), "title": (76, 12, 1, 1), "mountain": (64, 16, 1, 1), "cave": (60, 10, 1, 1)}    # tempo, bars that are the same, where they begin


def load(p):
    x, sr = sf.read(p, always_2d=True); x = x if x.shape[1] == 2 else np.repeat(x, 2, 1); return stretch(x, sr / SR) if sr != SR else x


def chroma(x, bpm, bars):
    m = x.mean(1); w = 60 / bpm * SR; out = []
    f = np.fft.rfftfreq(32768, 1 / SR); ok = (f > 200) & (f < 1500); pc = np.round(69 + 12 * np.log2(np.maximum(f, 1) / 440)).astype(int) % 12
    for i in range(bars * 4):
        y = m[int(i * w):int((i + 1) * w)]; y = y * np.hanning(len(y)); F = np.abs(np.fft.rfft(y, 32768)); c = np.bincount(pc[ok], F[ok], 12); out.append(c / (np.linalg.norm(c) + 1e-9))
    return np.array(out)


if __name__ == "__main__":
    IO, IN = (json.load(open(os.path.join(d, "index.json"), encoding="utf-8"))["music"] for d in (OLD, NEW)); L = []
    for n in sys.argv[1:] or IN:
        b = n.split("@")[0]; x = load(os.path.join(NEW, IN[n]["f"])); F = facts(x); t = "%-10s new %s" % (n, F)
        if n in IO:
            y = load(os.path.join(OLD, IO[n]["f"])); t += "\n%-10s old %s" % ("", facts(y))
            if n in SAME:
                bpm, bars, _, _ = SAME[n]; A, B = chroma(x, bpm, bars), chroma(y, bpm, bars); c = (A * B).sum(1); w = np.array([(A * np.roll(B, k, 0)).sum(1).mean() for k in range(5, 60, 6)]).mean()
                t += "\n%-10s the same notes beat by beat: %.2f (against beats elsewhere %.2f), least alike in bars %s" % ("", c.mean(), w, [int(i) + 1 for i in np.argsort(c.reshape(-1, 4).mean(1))[:5]])
        print(t); L.append(t)
    if len(sys.argv) == 1: open(os.path.join(STUDIO, "compared_songs.txt"), "w", encoding="utf-8", newline="\n").write("\n".join(L) + "\n")

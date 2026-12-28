"""What game/tests/heard.gd wrote down, as a table: every sound of every scene, how often, how loud at his ear, against what else is heard there.
   python heard.py C:/folder [out.txt]
How loud: the game's own numbers (asked for, the sound's level, how far off, the bus) and the file's own loudest twentieth of a second as the ear weighs it; in dB, his own common blow being 0."""
import glob, json, os, subprocess, sys
import numpy as np
from lab import loud50, read, db

GAME = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "game", "sounds")
VOL = {"Effects": 0.8, "World": 0.7, "Music": 0.32}
IDX = {s: json.load(open(os.path.join(GAME, s, "index.json"), encoding="utf8")) for s in ("new", "old")}
_seen = {}


def entry(n):
    for s in ("new", "old"):
        if n in IDX[s]["sounds"]: return s, IDX[s]["sounds"][n]
    return None, None


def own(n):
    """The files' loudness and their bus."""
    if n not in _seen:
        s, e = entry(n)
        if e is None: _seen[n] = None
        else:
            f = e["f"] if isinstance(e["f"], list) else [e["f"]]
            x = [read(os.path.join(GAME, s, q)) for q in f]
            if "loop" in e: v = np.mean([float(db(np.sqrt((q ** 2).mean()))) for q in x])      # one that goes on: all of it
            else: v = np.mean([loud50(q) for q in x])
            _seen[n] = (v + float(db(VOL[e.get("bus", "Effects")])), s)
    return _seen[n]


def main(folder, out=None):
    zero = own("hit")[0] + float(db(entry("hit")[1]["g"]))
    L = ["What is heard in play, scene by scene (game/tests/heard.gd, tools/heard.py). Loudness in dB against his own blow on a beast; a minute has 60 seconds of play.", ""]
    for f in sorted(glob.glob(os.path.join(folder, "heard_*.json"))):
        d = json.load(open(f, encoding="utf8"))
        L.append("== %s, %.0f s, music %s" % (d["scene"], d["secs"], " > ".join(d["music"])))
        by = {}
        for t, n, how, g, far, rate in d["log"]:
            if how not in ("music", "echo"): by.setdefault(n, []).append((t, g, far, how))
        rows = []
        for n, q in by.items():
            o = own(n)
            if o is None:
                rows.append((99, "   %-12s %4d  NO SUCH SOUND" % (n, len(q)))); continue
            v = [o[0] + float(db(min(1.4, max(1e-6, g)))) - zero for _, g, _, _ in q]
            gap = min([b[0] - a[0] for a, b in zip(q, q[1:])], default=0)
            rows.append((-max(v), "   %-12s %4d  %6.1f a minute  loudest %6.1f  common %6.1f  %s%s" % (n, len(q), len(q) * 60 / d["secs"], max(v), np.median(v),
                "from %.0f to %.0f m" % (min(x[2] for x in q), max(x[2] for x in q)) if any(x[2] for x in q) else "his own", "" if o[1] == "new" else "  (old set)")))
        L += [r for _, r in sorted(rows)]
        for n, g in d["beds"].items():
            o = own(n)
            L.append("   %-12s goes on             %6.1f" % (n, o[0] + float(db(max(1e-6, g))) - zero))
        L.append("")
    t = "\n".join(L)
    if out: open(out, "w", encoding="utf8", newline="\n").write(t)
    else: print(t)


if __name__ == "__main__": main(*sys.argv[1:])

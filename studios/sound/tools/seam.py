"""Do the ends of the loops meet?   python seam.py          looks at every loop of the new set and says which tick once a round
                                  python seam.py mend      closes those (they are written once more; `closed` in new_effects.py does it for whatever is made from now on)"""
import sys, json, subprocess
from new_effects import *
def step(x):
    y = np.r_[x[-8820:], x[:8820]]; d = np.abs(np.diff(y)); return d[8819] / (np.sort(d)[-200] + 1e-9)
ip = os.path.join(OUT, "index.json"); idx = json.load(open(ip, encoding="utf8")); bad = 0
for n, e in idx["sounds"].items():
    if not e.get("loop"): continue
    for f in e["f"] if isinstance(e["f"], list) else [e["f"]]:
        p = os.path.join(OUT, f); ch = int(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "stream=channels", "-of", "csv=p=0", p], capture_output=True, text=True).stdout.split()[0]); x = read(p); k = step(x)
        if k < 2: continue
        if len(sys.argv) > 1 and ch == 1:
            l = loud50(x); write(p, closed(x), q=6); y = read(p); print("%-18s %.1f -> %.1f, loudness %+.2f dB, length %+d" % (f, k, step(y), loud50(y) - l, len(y) - len(x))); bad += step(y) >= 2
        else: print("%-18s %.1f times what is usual, %d channel(s)" % (f, k, ch)); bad += 1
print("loops that tick:", bad)

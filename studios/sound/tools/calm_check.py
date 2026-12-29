"""The quiet pieces' notes, read without playing: two a half tone apart that sound together for longer than a beat, and a held note longer than its recording.   python calm_check.py"""
import sys, band, calm, choir
choir.sing = lambda n, *a, **k: __import__('numpy').zeros((n, 2))      # the voices are written with the chords; reckoning them takes minutes
from band import *
N = ["C", "C#", "D", "Eb", "E", "F", "F#", "G", "Ab", "A", "Bb", "B"]; nm = lambda n: N[n % 12] + str(n // 12 - 1)
class Quiet(Exception): pass
LONG = {}
for place in sys.argv[1:] or calm.P:
    for i in range(len(calm.P[place][2])):
        got = []; keep = Song.note, Song.hit, Song.mix
        def note(s, part, inst, at, long, n, *a, **k):
            z = min(zones(inst), key=lambda q: abs(q[1] - n)); far = abs(z[1] - n)
            if (inst, z[0]) not in LONG: LONG[inst, z[0]] = sf.info(z[0]).duration
            got.append((at, long, n, inst, LONG[inst, z[0]] / 2 ** ((n - z[1]) / 12), long * s.beat, far))
        def stop(s, **k): raise Quiet
        Song.note, Song.hit, Song.mix = note, lambda *a, **k: None, stop
        try: calm.make(place, i)
        except Quiet: pass
        Song.note, Song.hit, Song.mix = keep; got.sort(); bad = []
        for j, a in enumerate(got):
            for b in got[j + 1:]:
                over = min(a[0] + a[1], b[0] + b[1]) - b[0]
                if over >= 1.4 and abs(a[2] - b[2]) in (1, 13): bad.append("%d %s %s/%s %s %.1f" % (b[0] // 4 + 1, a[3], nm(a[2]), b[3], nm(b[2]), over))
        short = ["%d %s %s %.1f of %.1f s" % (a[0] // 4 + 1, a[3], nm(a[2]), a[4], a[5]) for a in got if not KIT[a[3]].get("ring") and a[4] < a[5] + .5]; far = ["%s %s %.0f" % (a[3], nm(a[2]), a[6]) for a in got if a[6] > 4]
        print(place, i, "| rubs:", "; ".join(bad) or "-", "| too short:", "; ".join(short) or "-", "| far from a recording:", "; ".join(far) or "-", flush=True)

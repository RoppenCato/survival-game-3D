"""Reads the songs' notes without playing them: two notes a half tone apart (or a ninth of one) sounding together for longer than a passing note,
where the chord of the bar does not hold them both; and notes outside the song's scale.   python notes_check.py [names]"""
import sys, band, songs
N = ["C", "C#", "D", "Eb", "E", "F", "F#", "G", "Ab", "A", "Bb", "B"]


class Quiet(Exception): pass


BED = ("harp", "pad", "piano", "strum", "bass", "pizz"); long_ = "all" in sys.argv


def look(name):
    got = {}
    def mix(s, **k): got["s"] = s; raise Quiet
    band.Song.mix, old = mix, band.Song.mix; note = band.Song.note; hit = band.Song.hit
    def only(s, part, inst, at, long, n, *a, **k):
        if n is not None: s.score.append((part, at, s.held(part, at, long), n))
    band.Song.note, band.Song.hit = only, lambda *a, **k: None
    ch = []; keep = songs.chords
    songs.chords = lambda t: (ch.append(keep(t)) or ch[-1])
    try: songs.SONGS[name][0]()
    except Quiet: pass
    songs.chords = keep; band.Song.mix, band.Song.note, band.Song.hit = old, note, hit
    s, CH = got["s"], ch[0]; S = sorted(s.score, key=lambda e: e[1]); bad = {}
    P = {p: s.how[p]["db"] for p in s.how}
    for i, (p, a, d, n) in enumerate(S):
        if d < .2: continue
        for q, b, e, m in S[i + 1:]:
            if b >= a + d: break
            over = min(a + d, b + e) - b
            if p == q and p in ("harp", "piano", "ptune", "box"): continue
            if abs(n - m) % 12 in (1, 11) and over >= .74:
                bar = int(b // s.per); have = {x % 12 for x in CH[bar % len(CH)]["notes"]} | {CH[bar % len(CH)]["bass"] % 12}
                if n % 12 in have and m % 12 in have: continue
                bad.setdefault((bar + 1, p, N[n % 12] + str(n // 12 - 1), q, N[m % 12] + str(m // 12 - 1)), round(over, 1))
    out = {(int(a // s.per) + 1, p, N[n % 12]) for p, a, d, n in S if n % 12 not in songs.SCALE and n % 12 not in {x % 12 for x in CH[int(a // s.per) % len(CH)]["notes"]}}
    print("==", name, len(S), "notes;", len(bad), "rubs:"); print("  ", "; ".join("%d %s %s/%s %s %.1f" % (k + (v,)) for k, v in sorted(bad.items()) if long_ or not (k[1] in BED or k[3] in BED)))
    if out: print("   outside the scale:", sorted(out)[:30])


for n in [a for a in sys.argv[1:] if a != "all"] or songs.SONGS: look(n)

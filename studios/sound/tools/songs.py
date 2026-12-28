"""The songs, played by the band in band.py (recorded instruments, CC0) and written to game/sounds/new/song_*.ogg.
The tunes are the 2D studio's that Robin liked (their hooks note for note, music/*/*.rb in C:/dev/SG/Sound Director) with new arrangements,
and three of my own (dusk, the birch path; the sea by day is the studio's third voyage).

    python songs.py            all of them
    python songs.py day dusk   some
    python songs.py day wav    also as work/songs/day.wav, whole
    python songs.py index      only the list of them (after making some)
"""
import json, sys
from band import *

OUT = os.path.join(GAME, "new")
SONGS = {}


def song(name, words, old=None):
    def d(f): SONGS[name] = (f, words, old); return f
    return d


# ---------------------------------------------------------------- what the players do when they only have the chords

def chords(s): return [chord(c) for c in s.split()]


def part_of(b, plan):
    """The name of the section a bar is in: plan is "intro 4 a 8 ..."."""
    w = plan.split(); t = 0
    for n, k in zip(w[::2], w[1::2]):
        t += int(k)
        if b <= t: return n
    return w[-2]


def pad(s, CH, lift, seats, most=7.5, swell=(0.25, 0.5), slow=False):
    """Held strings that move as little as they can from chord to chord; a note that stays is held on. seats: [(part, instrument, lowest, highest, "bass" or "any")];
    lift: how hard in each bar (0 is silent)."""
    now = [None] * len(seats); held = [None] * len(seats)

    def let_go(i):
        if held[i]: at, long, n, v = held[i]; p, inst = seats[i][0], seats[i][1]; s.note(p, inst, at, long, n, v, 0.012, swell, 0.10, quick=False); held[i] = None
    for b, c in enumerate(CH):
        used = []
        for i, (p, inst, lo, hi, what) in enumerate(seats):
            v = lift[b]
            if v <= 0: let_go(i); now[i] = None; continue
            if what == "bass": C_ = [n for n in range(lo, hi + 1) if n % 12 == c["bass"] % 12]
            elif what == "third": C_ = [n for n in range(lo, hi + 1) if n % 12 == c["notes"][1] % 12]
            elif what == "fifth": C_ = [n for n in range(lo, hi + 1) if (n - c["root"]) % 12 in (0, 7)]
            else: C_ = [n for n in range(lo, hi + 1) if n % 12 in {q % 12 for q in c["notes"]}]
            mid_ = now[i] if now[i] is not None else (lo + hi) / 2
            n = min(C_, key=lambda q: abs(q - mid_) + (5 if q % 12 in used and what == "any" else 0) + (0.3 if q > mid_ else 0)); used.append(n % 12)
            if held[i] and held[i][2] == n and abs(held[i][3] - v) < 0.05 and (held[i][1] + s.per) * s.beat < most: held[i][1] += s.per
            else: let_go(i); held[i] = [b * s.per, s.per, n, v]
            now[i] = n
    for i in range(len(seats)): let_go(i)


def figure(s, part, inst, bar, notes, step, v, first=0.06, ring=2.0, accent=4):
    """One bar of plucked notes; None is a rest."""
    for i, n in enumerate(notes):
        if n is not None: s.note(part, inst, (bar - 1) * s.per + i * step, ring, n, v + (first if i % accent == 0 else 0), 0.009)


def roll_(s, part, inst, bar, at, notes, v, gap=0.07, ring=4):
    for i, n in enumerate(notes): s.note(part, inst, (bar - 1) * s.per + at + i * gap, ring, n, v - 0.01 * i, 0.006)


def walk(s, part, inst, b, CH, style, v=0.8):
    """The bass: 'long' root (and fifth), 'bounce' the skipping one, 'walk' four steps, each leaning to the next bar's root."""
    c, nx = CH[b - 1], CH[b % len(CH)]; r = c["bass"] - 12; rn = nx["bass"] - 12; t = (b - 1) * s.per
    while r > 45: r -= 12
    while rn > 45: rn -= 12
    q = (c["root"] + (7 if c["bass"] % 12 == c["root"] % 12 else 0)) % 12; f = min((n for n in range(28, 51) if n % 12 == q), key=lambda n: abs(n - r - 4)); last = lean(r, rn)
    P = {"long": [(0, 3.6, r, 1)], "half": [(0, 1.9, r, 1), (2, 1.8, f, .85)], "lean": [(0, 1.8, r, 1), (2, 1.3, f, .85), (3.5, .5, last, .75)],
         "bounce": [(0, 1.4, r, 1), (1.5, .5, r, .75), (2, .95, f, .9), (3, .45, f, .72), (3.5, .5, last, .78)],
         "walk": [(0, .95, r, 1), (1, .95, c["notes"][1] - 24 if c["notes"][1] - 24 > 27 else c["notes"][1] - 12, .85), (2, .95, f, .88), (3, .95, last, .85)]}[style]
    for at, d, n, k in P: s.note(part, inst, t + at, d, n, v + db(k) / 26, 0.006)


def lean(r, rn):
    """The step of the scale beside the next root, on the side one comes from."""
    if rn == r: return r
    d = -1 if rn > r else 1; return rn + d if (rn + d) % 12 in SCALE else rn + 2 * d


SCALE = {0, 2, 4, 5, 7, 9, 10}                      # set by each song: the notes a passing bass step may use


def scale(names):
    global SCALE; SCALE = {midi(n + "4") % 12 for n in names.split()}


def cut_in(s, part, inst, text, bar, v, low=2, least=1.0, **k):
    """The line as a whistle or a fiddle plays it: a quick note from just below into every long one."""
    s.play(part, inst, text, bar, v, **k)
    for t, d, n in line(text):
        if n is not None and d >= least:
            m = n - low
            while m % 12 not in SCALE: m += 1
            if m < n: s.note(part, inst, (bar - 1) * s.per + t - 0.13, 0.12, m, v - 0.1, 0.003, (0, .5), 0.0)


def lifts(plan, bars, table): return [table.get(part_of(b, plan), 0) for b in range(1, bars + 1)]


# ---------------------------------------------------------------- the meadow by day

DAY_A = ("F5:q. E5:e D5:q C5:q | D5:q. C5:e A4:h | Bb4:e C5:e D5:q F5:q D5:q | C5:h. r:e C5:e | "
         "F5:e E5:e F5:q G5:e F5:e E5:q | E5:q C5:e A4:e C5:h | D5:q. C5:e Bb4:q A4:q | G4:h. r:q | ")
DAY_A2 = ("A4:e C5:e F5:q E5:q D5:q | D5:q. C5:e A4:h | Bb4:q A4:q G4:q Bb4:q | C5:h. r:q | "
          "C5:e D5:e E5:q F5:q G5:q | A5:q. G5:e F5:h | D5:e E5:e F5:q E5:q D5:q | C5:h. r:q | ")
DAY_END = ("A4:e C5:e F5:q E5:q D5:q | D5:q. C5:e A4:h | Bb4:q A4:q G4:q Bb4:q | C5:h. r:q | "
           "C5:e D5:e E5:q F5:q G5:q | A5:q. G5:e F5:h | D5:q. C5:e Bb4:q G4:q | F4:h. r:q | ")
R = "r:w | "


@song("day", "The meadow", "song_day.mp3")
def day():
    """The third meadow (F, 118, 100 bars), hook note for note; a wooden flute and a recorder sing it, real strings hold it."""
    scale("F G A Bb C D E")
    s = Song("day", 118, 100, seed=11); CH = chords("""F Bb F C  F Dm7 Bb C F Am7 Bb C7  F Dm7 Gm7 C7 F/A Bb Gm7 C7  G Em7 C D G Bm7 C D7  Gm7 C7 Gm7 C7
        F Dm7 Bb C F Am7 Bb C7  F Dm7 Gm7 C7 F/A Bb Gm7 C7  Bb C Am7 Dm7 Gm7 Am7 Bb C7  F Dm7 Bb C F Am7 Bb C7  Dm Bb C Am7 Dm Gm7 Bb A7  Gm7 C7 Gm7 C7
        F Dm7 Bb C F Am7 Bb C7  F Dm7 Gm7 C7 F/A Bb Gm7 C7  Gm7 C7 Gm7 Csus Fmaj7 Bb Fmaj7 F""")
    P = "intro 4 a 8 a2 8 b 8 bridge 4 hook 8 a4 8 walk 8 clar 8 minor 8 bridge2 4 hook2 8 a5 8 tail 8"; s.plan = P
    s.part("flute", 0, -0.12, -8); s.part("rec", -7, 0.2, -7); s.part("bells", -6.5, 0.3, -6); s.part("clar", -1, 0.22, -9); s.part("harp", -7, -0.38, -8)
    s.part("piano", -9.5, 0.15, -10); s.part("ptune", 1, 0.05, -9); s.part("pad", -14, 0, -6); s.part("line", -9, -0.3, -6); s.part("horn", -11, 0.4, -4); s.part("bass", -5.5, 0.05, -18)
    s.part("shake", -9, 0.45, -12); s.part("tap", -6, -0.2, -11); s.part("frame", -6, 0.1, -10)
    pick = "r:h r:q C5:e D5:e | "
    for b, t in ((5, DAY_A), (13, DAY_A2), (33, DAY_A), (41, DAY_END), (77, DAY_A), (85, DAY_END)):
        s.play("flute", "flute", t, b, 0.82, want=8)
        if b > 30: s.play("rec", "recorder", t, b, 0.78, want=8); s.play("bells", "glock", up(t), b, 0.62, want=8)
    for b in (4, 32, 76): s.play("flute", "flute", pick, b, 0.76)
    s.play("bells", "glock", "r:w | r:q F5:e A5:e C6:h | r:w | r:q E5:e G5:e C6:h | ".replace("5", "6").replace("C6", "C7"), 1, 0.72, want=4)
    for b in (13, 57): s.play("bells", "glock", R * 3 + "r:h C6:e D6:e E6:e F6:e | " + R * 3 + "r:h. A5:e C6:e | ", b, 0.72, want=8)
    B = ("B5:e D6:e G6:q F#6:e E6:e D6:q | E6:q. D6:e B5:h | C6:e D6:e E6:q G6:q E6:q | D6:h. r:q | "
         "G6:e F#6:e G6:q A6:e G6:e F#6:q | F#6:q D6:e B5:e D6:h | E6:q. D6:e C6:q B5:q | A5:h. r:q | ")
    s.play("bells", "glock", B, 21, 0.86, want=8); s.play("flute", "whistle", B, 21, 0.62, want=8); s.play("ptune", "harp", up(B, -1), 21, 0.72, want=8)      # B: the bells, a whistle in their shadow, the harp below
    s.play("clar", "clarinet", "Bb4:q. A4:e G4:q Bb4:q | C5:w | Bb4:q. A4:e G4:q E4:q | G4:h. r:q | ", 29, 0.84, want=4)
    s.play("ptune", "piano", "D5:q. C5:e Bb4:q F4:q | E5:q. D5:e C5:q G4:q | C5:q. A4:e E5:q C5:q | D5:h. r:q | Bb4:q. A4:e G4:q D5:q | C5:q. A4:e E5:q G5:q | F5:q. E5:e D5:q Bb4:q | C5:h. r:q | ", 49, 0.8, want=8)
    s.play("bells", "glock", "r:w | r:h. G6:e r:e | r:w | r:h D6:h | r:w | r:h. E6:e r:e | r:w | r:h. C6:e r:e | ", 49, 0.74, want=8)
    s.play("clar", "clarinet", up(DAY_A, -1), 57, 0.86, want=8)
    s.play("flute", "flute", "A5:q. G5:e F5:q D5:q | F5:q. E5:e D5:h | E5:q. D5:e C5:q E5:q | A4:h. r:q | A5:q. G5:e F5:q A5:q | Bb5:q. A5:e G5:h | F5:q. E5:e D5:q F5:q | E5:h C#5:h | ", 65, 0.8, want=8)
    s.play("clar", "clarinet", "D4:w | D4:w | E4:w | C4:w | F4:w | D4:w | D4:w | C#4:w | ", 65, 0.7, want=8)
    s.play("ptune", "harp", "Bb4:q. A4:e G4:q Bb4:q | C5:w | Bb4:q. A4:e G4:q E4:q | G4:h. r:q | ", 73, 0.78); s.play("bells", "glock", "Bb5:q. A5:e G5:q Bb5:q | C6:w | Bb5:q. A5:e G5:q E6:q | G5:h. r:q | ", 73, 0.8, want=4)
    s.play("bells", "glock", "Bb5:q. A5:e G5:q Bb5:q | C6:w | Bb5:q. A5:e G5:q E6:q | G5:h. r:q | r:w | r:w | F5:e A5:e C6:e F6:e A6:h | F6:h. r:q | ", 93, 0.76, want=8)
    s.play("flute", "flute", "r:w | r:w | r:w | r:w | A5:h. G5:q | F5:w | r:w | r:w | ", 93, 0.72, want=8)
    # a second line of the violins under the returning hook, and a horn far off: mine
    under = "A4:h C5:h | F4:h A4:h | F4:h Bb4:h | E4:h G4:q E4:q | A4:h C5:h | G4:h E4:h | F4:h D4:h | E4:h Bb4:h | "
    under2 = "C5:h A4:h | A4:h F4:h | D4:h F4:h | E4:h G4:q Bb4:q | A4:h C5:h | D5:h Bb4:h | G4:h D4:h | E4:h Bb4:q G4:q | "
    for b in (33, 77): s.play("line", "violins", under, b, 0.78, want=8)
    for b in (41, 85): s.play("line", "violins", under2, b, 0.78, want=8)
    s.play("horn", "horn", "F4:w | D4:w | D4:w | C4:h E4:h | F4:w | E4:w | D4:w | C4:h E4:h | ", 77, 0.72, want=8); s.play("horn", "horn", "F4:w | F4:w | D4:w | E4:w | F4:w | F4:w | D4:w | C4:h E4:h | ", 85, 0.72, want=8)
    L = lifts(P, 100, dict(intro=.72, a=.76, a2=.78, b=.82, bridge=.72, hook=.8, a4=.8, walk=.76, clar=.78, minor=.82, bridge2=.74, hook2=.82, a5=.8, tail=.74))
    pad(s, CH, L, [("pad", "cellos", 41, 53, "bass"), ("pad", "cellos", 50, 62, "any"), ("pad", "violas", 55, 67, "any"), ("pad", "violins", 60, 72, "any")])
    for b in range(1, 101):
        c = CH[b - 1]; q = part_of(b, P); n0, n1, n2 = c["notes"][:3]
        if b in (21, 29): scale("G A B C D E F#" if b == 21 else "F G A Bb C D E")
        if n0 > 67: n0, n1, n2 = n0 - 12, n1 - 12, n2 - 12
        if q in ("bridge", "bridge2"): roll_(s, "harp", "harp", b, 0, [n0 - 12, n2 - 12, n1, n0 + 12], 0.8)
        elif q == "b": roll_(s, "harp", "harp", b, 0, [n0, n1, n2, n0 + 12], 0.8, 0.03); roll_(s, "harp", "harp", b, 2, [n0, n1, n2, n0 + 12], 0.74, 0.03)
        elif b == 99: figure(s, "harp", "harp", b, [n0 - 12, n1 - 12, n2 - 12, n0, n1, n2, n0 + 12, n1 + 12], .5, 0.8)
        elif b == 100: figure(s, "harp", "harp", b, [n2 + 12, n0 + 24], .5, 0.78, ring=4)
        elif q == "tail": figure(s, "harp", "harp", b, [n0, n2, n1 + 12, n0 + 12], .5, 0.74)
        elif q in ("a2", "walk", "minor", "a5"): figure(s, "harp", "harp", b, [n0, n2, n1 + 12, n2, n0 + 12, n2, n1 + 12, n2], .5, 0.70 if q == "walk" else 0.74)
        else: figure(s, "harp", "harp", b, [n0, n1, n2, n0 + 12, n1 + 12, n0 + 12, n2, n1], .5, 0.74)
        tri = [n0 - 12, n1 - 12, n2 - 12]; t = (b - 1) * 4
        if q == "b":
            for i in (1, 3, 5, 7):
                for n in tri + [n0]: s.note("piano", "piano", t + i * .5, .45, n, 0.72 if i % 4 == 1 else 0.68, 0.008)
        elif q in ("a2", "hook", "a4", "clar", "minor", "hook2", "a5") or (q == "tail" and b < 99):
            for i in (1, 3):
                for n in tri: s.note("piano", "piano" if q != "minor" else "pianosoft", t + i, .8, n, 0.74 if i == 1 else 0.70, 0.008)
        if b > 2 and q not in ("bridge", "bridge2"):
            walk(s, "bass", "bass", b, CH, "half" if b == 100 else "walk" if q in ("b", "a4", "a5", "minor") else "bounce", 0.8)
        if q not in ("intro", "bridge", "bridge2") and b < 99:
            for i in range(8): s.hit("shake", "shake_dn" if i % 2 == 0 else "shake_up", t + i * .5, 0.74 if i % 2 == 0 else 0.84)
            if q != "walk":
                for i in (1, 3): s.hit("tap", "framesmute", t + i, 0.76, rate_=1.25)
            if q in ("hook", "a4", "hook2", "a5", "b"):
                for i, v in ((0, .78), (2.5, .66)): s.hit("frame", "hand", t + i, v)
    s.mix(hall=1.7, dark=4500, loud=-19.5)
    return s


# ---------------------------------------------------------------- the birch path (mine): another day song

@song("day@birch", "The birch path")
def birch():
    """Mine: a walking tune in D with the flat seventh, six to the bar, for a fiddle and a whistle; the harp and a hand drum carry it."""
    scale("D E F# G A B C")
    s = Song("birch", 200, 64, per=6, seed=21)                                                  # beats are eighths: 200 an eighth, 67 steps a minute
    A = ("D5:q E5:e F#5:q A5:e | G5:q F#5:e E5:q D5:e | E5:q F#5:e G5:q B5:e | A5:h. r:h. | "
         "D5:q E5:e F#5:q A5:e | B5:q A5:e G5:q E5:e | E5:q D5:e C5:q B4:e | D5:h. r:h. | ").replace("h.", "q.")
    # the bar is six eighths and an eighth is the beat, so the lengths are written twice as long
    dbl = lambda t: " ".join(w if w == "|" else w.split(":")[0] + ":" + {"e": "q", "q": "h", "q.": "h.", "h.": "w."}[w.split(":")[1]] for w in t.split())
    A = dbl(A)
    A2 = dbl("A5:q F#5:e D5:q F#5:e | G5:q A5:e B5:q G5:e | A5:q F#5:e E5:q F#5:e | E5:q. r:q. | A5:q F#5:e D5:q F#5:e | G5:q A5:e B5:q D6:e | C6:q B5:e A5:q G5:e | A5:q. r:q. |")
    BB = dbl("B5:q. A5:q G5:e | A5:q. F#5:q. | G5:q. F#5:q E5:e | F#5:h. | B5:q. A5:q G5:e | A5:q B5:e C6:q A5:e | G5:q F#5:e E5:q C5:e | D5:h. |")
    CHs = {"a": "D C G A D G C D", "a2": "D G D A D G C A", "b": "G D Em Bm G D C D", "in": "D C G D", "br": "Bm G Em A Bm G C A", "out": "G A Bm G"}
    plan = "in 4 a 8 a2 8 b 8 br 8 a3 8 a4 8 b2 8 out 4"; s.plan = plan
    CH = chords(" ".join(CHs[{"a3": "a", "a4": "a2", "b2": "b"}.get(n, n)] for n in plan.split()[::2]))
    s.part("fiddle", -1, -0.18, -9); s.part("whistle", -3, 0.25, -7); s.part("harp", -5.5, -0.35, -9); s.part("strum", -8, 0.35, -12); s.part("pad", -13, 0, -6); s.part("cello", -4, 0.12, -8)
    s.part("bass", -5.5, 0, -18); s.part("drum", -5, 0.1, -11); s.part("shake", -10, 0.4, -12); s.part("bells", -13, 0.3, -5)
    at = {}; t = 1
    for n, k in zip(plan.split()[::2], plan.split()[1::2]): at[n] = t; t += int(k)
    cut_in(s, "whistle", "whistle", A, at["a"], 0.8, least=3)
    cut_in(s, "fiddle", "fiddle", A2, at["a2"], 0.8, least=3)
    s.play("fiddle", "fiddle", BB, at["b"], 0.82); s.play("whistle", "whistle", BB, at["b"], 0.7)
    s.play("cello", "cellos", dbl("D4:q. F#4:q. | G4:q. B3:q. | E4:q. G4:q. | A4:h. | F#4:q. D4:q. | B3:q. G4:q. | E4:q. C4:q. | C#4:q. E4:q. |"), at["br"], 0.82)
    s.play("bells", "glock", dbl("r:h. | r:q. D6:q. | r:h. | r:q. E6:q. | r:h. | r:q. D6:q. | r:h. | r:q. A6:q. |"), at["br"], 0.74)
    cut_in(s, "fiddle", "fiddle", A, at["a3"], 0.82, least=3); s.play("fiddle", "fiddle", shift(A, -12), at["a3"], 0.68)
    cut_in(s, "whistle", "whistle", A, at["a3"], 0.72, least=3)
    s.play("fiddle", "fiddlef", A2, at["a4"], 0.82); s.play("whistle", "whistle", A2, at["a4"], 0.74)
    s.play("cello", "cellos", dbl("F#4:q. D4:q. | B3:q. D4:q. | F#4:q. D4:q. | C#4:q. E4:q. | F#4:q. A4:q. | G4:q. B3:q. | C4:q. E4:q. | A3:q. C#4:q. |"), at["a4"], 0.76)
    s.play("fiddle", "fiddlef", BB, at["b2"], 0.84); s.play("whistle", "whistle", BB, at["b2"], 0.74); s.play("cello", "cellos", shift(BB, -12), at["b2"], 0.72)
    s.play("fiddle", "fiddle", dbl("D5:h. | E5:h. | F#5:h. | D5:q. r:q. |"), at["out"], 0.74)
    L = lifts(plan, 64, {"in": .7, "a": .73, "a2": .76, "b": .8, "br": .76, "a3": .78, "a4": .8, "b2": .82, "out": .74})
    pad(s, CH, L, [("pad", "cellos", 38, 50, "bass"), ("pad", "violas", 52, 64, "any"), ("pad", "violins", 59, 71, "any")])
    for b in range(1, 65):
        c = CH[b - 1]; q = part_of(b, plan); n0, n1, n2 = c["notes"][:3]; t = (b - 1) * 6
        while n0 > 66: n0, n1, n2 = n0 - 12, n1 - 12, n2 - 12
        figure(s, "harp", "harp", b, [n0 - 12, n2 - 12, n0, n1, n0, n2 - 12] if q != "br" else [n0 - 12, n2 - 12, n1, n0 + 12, n2, n1], 1, 0.76, ring=4, accent=3)
        r = c["bass"] - 12; r -= 12 if r > 45 else 0
        if q != "in" or b > 2:
            s.note("bass", "bass", t, 2.8, r, 0.8)
            s.note("bass", "bass", t + 3, 2.4, r + 7 if r < 40 else r - 5, 0.76)
            if b % 2 == 0: s.note("bass", "bass", t + 5, .9, r + 7 if r < 40 else r - 5, 0.72)
        if q not in ("in", "br", "out", "a"):
            for i, v in ((2, .72), (3, .78), (5, .74)):
                for k, n in enumerate((n0 - 12 if n0 - 12 >= 50 else n0, n1, n2)): s.note("strum", "dulcimer", t + i + k * .06, .9, n, v, 0.005)
        if q not in ("in", "br") and b < 63:
            for i, w, v in ((0, "frame", .78), (2, "framesmute", .66), (3, "hand", .74), (5, "framesmute", .7)): s.hit("drum", w, t + i, v)
            if q not in ("a",):
                for i in range(6): s.hit("shake", "shake_dn" if i % 3 == 0 else "shake_up", t + i, .84 if i % 3 == 0 else .74)
    s.mix(hall=1.6, dark=4500, loud=-19.5)
    return s


# ---------------------------------------------------------------- dusk (mine)

@song("dusk", "The long evening")
def dusk():
    """Mine: between the meadow (F) and the night (D minor), in Bb: the clarinet and a cello talk while the light goes; 76 a minute."""
    scale("Bb C D Eb F G A")
    s = Song("dusk", 76, 40, seed=31); P = "in 4 a 8 a2 8 b 8 a3 8 out 4"; s.plan = P
    CH = chords("Bbmaj7 Ebmaj7 Bbmaj7 F7sus  Bbmaj7 Gm7 Ebmaj7 F7sus Bbmaj7 Dm7 Ebmaj7 F  Bbmaj7 Gm7 Ebmaj7 F7sus Gm7 Dm7 F7 Bb  Ebmaj7 F Dm7 Gm7 Ebmaj7 Bb/D Cm7 F7sus  Bbmaj7 Gm7 Ebmaj7 F7sus Gm7 Dm7 F7 Bb  Ebmaj7 Bbmaj7 Ebmaj7 F7sus")
    A = "F4:q Bb4:q D5:h | C5:q. Bb4:e G4:h | G4:q Bb4:q Eb5:q. D5:e | C5:h. r:q | F4:q Bb4:q D5:h | F5:q. D5:e A4:h | G4:q A4:q Bb4:q D5:q | C5:h. r:q | "
    A2 = "F4:q Bb4:q D5:h | C5:q. Bb4:e G4:h | G4:q Bb4:q Eb5:q. D5:e | C5:h. r:q | D5:q. C5:e Bb4:q G4:q | A4:q F4:q D4:h | Eb4:q G4:q A4:q. F4:e | Bb4:h. r:q | "
    B = "G5:h. F5:q | Eb5:q C5:q A4:h | F5:h. Eb5:q | D5:q Bb4:q G4:h | G5:h. F5:q | D5:q F5:q Bb5:h | G5:q. F5:e Eb5:q C5:q | F5:w | "
    s.part("clar", 0, 0.12, -7); s.part("cello", -2, -0.2, -8); s.part("flute", -2, -0.05, -7); s.part("harp", -5.5, -0.4, -7); s.part("piano", -5, 0.2, -8); s.part("pad", -11, 0, -5); s.part("bass", -7, 0, -16)
    s.part("bells", -11, 0.35, -4); s.part("horn", -8, 0.42, -3)
    s.play("clar", "clarinet", A, 5, 0.8, want=8); s.play("cello", "cellos", up(A2, -1), 13, 0.82, want=8); s.play("clar", "clarinet", "r:w | r:w | r:w | r:h. F4:q | r:w | r:w | r:w | r:h D4:h | ", 13, 0.72)
    s.play("flute", "flute", B, 21, 0.78, want=8); s.play("cello", "cellos", "Eb3:h. D3:q | C3:h. F3:q | A3:h. G3:q | G3:h. D3:q | Eb3:h. D3:q | D3:h. F3:q | C3:h Eb3:h | F3:w | ", 21, 0.76, want=8)
    s.play("clar", "clarinet", A2, 29, 0.82, want=8); s.play("flute", "flute", up(A2), 29, 0.62, want=8)
    s.play("horn", "horn", "D4:h F4:h | Bb3:w | Bb3:h G3:h | C4:h F4:h | D4:w | A3:w | G3:h C4:h | D4:w | ", 29, 0.74, want=8)
    s.play("bells", "glock", "r:h. F6:q | r:w | r:h. D6:q | r:h C6:h | ", 1, 0.72); s.play("bells", "glock", "r:h. D6:q | r:w | r:h. Bb5:q | r:h C6:h | ", 37, 0.72); s.play("bells", "glock", "r:w | r:h. D6:q | r:w | r:h. F6:q | " * 2, 13, 0.7)
    s.play("clar", "clarinet", "G4:h. Bb4:q | D4:w | G4:h. A4:q | C4:h. r:q | ", 37, 0.72, want=4)
    pad(s, CH, lifts(P, 40, dict(a=.74, a2=.76, b=.82, a3=.8, out=.74, **{"in": .74})), [("pad", "cellos", 41, 53, "bass"), ("pad", "violas", 53, 65, "any"), ("pad", "violas", 57, 69, "any"), ("pad", "violins", 58, 69, "any")], most=9)
    for b in range(1, 41):
        c = CH[b - 1]; q = part_of(b, P); N = c["notes"]; n0, n1, n2 = N[:3]; top = N[3] if len(N) > 3 else N[2]; t = (b - 1) * 4
        if n0 > 65: n0, n1, n2, top = n0 - 12, n1 - 12, n2 - 12, top - 12
        if q in ("in", "out"): figure(s, "harp", "harp", b, [n0 - 12, n2 - 12, n0, n1, top, n2, n1, n2 - 12][:8 if b != 40 else 5], .5, .74, ring=3)
        elif q == "b": figure(s, "harp", "harp", b, [n0 - 12, n2 - 12, n1, n2, n0 + 12, n2, n1, n2 - 12], .5, .76, ring=3)
        elif q == "a": figure(s, "harp", "harp", b, [n0, None, n2, None, n1 + 12, None, n0 + 12, n2], .5, .74, ring=3)
        else: figure(s, "harp", "harp", b, [n0, None, n2, n1, n1 + 12, None, n0 + 12, n2], .5, .74, ring=3)
        if q in ("a2", "a3", "b"): roll_(s, "piano", "pianosoft", b, 0, [n0 - 12, n1, top], .76, .03, 2); [s.note("piano", "pianosoft", t + 2, 1.9, n, .72) for n in (n1, top)]
        elif q == "a": roll_(s, "piano", "pianosoft", b, 0, [n0 - 12, n1, top], .72, .04, 3)
        if b > 2: walk(s, "bass", "bass", b, CH, "long" if q in ("in", "out", "a") else "lean", .78)
    s.mix(hall=2.3, dark=3600, loud=-21.5)
    return s


# ---------------------------------------------------------------- the meadow by night

@song("night", "The meadow by night", "song_night.mp3")
def night():
    """The third night (D minor, 72, 48 bars), its tune note for note, an instrument lower and warmer all through."""
    scale("D E F G A Bb C")
    s = Song("night", 72, 48, seed=41); P = "sway 4 tune 8 box 4 hearth 8 still 4 tune2 8 box2 4 close 4 end 4"; s.plan = P
    CH = chords("Dm7 Bbmaj7 Dm7 Bbmaj7  Dm7 Bbmaj7 Dm7 Bbmaj7 Gm7 Bbmaj7 Dm7 A7  Dm7 Bbmaj7 Dm7 Bbmaj7  Dm7 Bbmaj7 Dm7 Bbmaj7 Gm7 Bbmaj7 Dm7 A7  Gm7 Dm7 Bbmaj7 A7  Dm7 Bbmaj7 Dm7 Bbmaj7 Gm7 Bbmaj7 Dm7 A7  Dm7 Bbmaj7 Dm7 Bbmaj7  Gm7 A7 Dm Dm  Dm7 Bbmaj7 Dm7 Dm7")
    N = "A4:q. Bb4:e A4:q F4:q | D4:h. r:q | A4:q. Bb4:e C5:q D5:q | F5:h D5:h | Bb4:q. C5:e Bb4:q G4:q | A4:h. r:q | A4:q. Bb4:e A4:q F4:q | E4:w | "
    X = "A5:q. Bb5:e A5:q F5:q | D5:h. r:q | A5:q. Bb5:e C6:q D6:q | F6:h D6:h | "
    s.part("flute", 0, -0.08, -6); s.part("clar", 0, 0.15, -7); s.part("cello", -6, 0.28, -6); s.part("box", -5, 0.25, -5); s.part("harp", -4.5, -0.38, -6); s.part("piano", -5, 0.15, -8); s.part("pad", -10, 0, -5); s.part("bass", -7, 0, -16)
    s.play("flute", "tenorrec", N, 5, 0.8, want=8, tj=.014); s.play("clar", "clarinet", up(N, -1), 17, .82, want=8, tj=.014); s.play("flute", "flute", N, 29, .8, want=8, tj=.014)
    s.play("flute", "tenorrec", "Bb4:q. C5:e Bb4:q G4:q | A4:h. E4:q | F4:h E4:h | D4:h. r:q | ", 41, .76, want=4, tj=.014)
    for b, v in ((13, .78), (37, .72)): s.play("box", "harp", X, b, v, want=4); s.play("box", "glock", X.replace("D5", "D6"), b, v - .1, want=4)
    s.play("box", "glock", "r:h. A5:e r:e | r:w | r:h. F6:e r:e | r:h D6:h | ", 1, .7); s.play("box", "glock", "r:w | r:h. F6:e r:e | r:w | r:h E6:h | ", 25, .7); s.play("box", "glock", "r:h. A5:e r:e | r:w | r:h. F6:e r:e | D6:h. r:q | ", 45, .7)
    s.play("box", "glock", "Bb5:q. C6:e Bb5:q G5:q | A5:h. r:q | A5:q. Bb5:e A5:q F6:q | E6:w | ", 33, .62)
    # the cello's own song under the second time round: mine
    s.play("cello", "cellos", "F3:h. A3:q | F3:h D3:h | A3:h. C4:q | Bb3:h. A3:q | G3:h Bb3:h | F3:h. G3:q | A3:h F3:h | E3:h C#3:h | ", 29, .8, want=8); s.play("cello", "cellos", "D3:w | F3:w | D3:w | A3:h F3:h | ", 13, .74); s.play("cello", "cellos", "Bb3:h. A3:q | F3:w | D3:h. F3:q | E3:w | ", 25, .82, want=4)
    pad(s, CH, lifts(P, 48, dict(sway=.72, tune=.76, box=.76, hearth=.75, still=.72, tune2=.78, box2=.76, close=.74, end=.72)), [("pad", "cellos", 38, 50, "bass"), ("pad", "cellos", 50, 60, "any"), ("pad", "violas", 55, 67, "any"), ("pad", "violins", 60, 72, "any")], most=9)
    for b in range(1, 49):
        c = CH[b - 1]; q = part_of(b, P); n = c["notes"]; n0, n1, n2 = n[:3]; top = n[3] if len(n) > 3 else n[2]; t = (b - 1) * 4
        if n0 > 67: n0, n1, n2, top = n0 - 12, n1 - 12, n2 - 12, top - 12
        seq = [n2 + 12, n1 + 12, n0 + 12, n2] if b % 2 else [n0, n2, n1 + 12, n0 + 12]
        thin = q in ("hearth", "still", "end")
        for i, m in enumerate(seq):
            if (b == 48 and i > 1) or (thin and i % 2): continue
            s.note("harp", "harp", t + i, 3, m, .78 if i == 0 else .72, .014)
        if q in ("sway", "tune", "tune2") and b < 48: s.note("harp", "harp", t, 4, n0 - 12, .74, .012); s.note("harp", "harp", t + 2.5, 2, n2 - 12, .68, .012)
        low = [n0 - 12, n1, top]
        if q in ("hearth", "tune2"): roll_(s, "piano", "pianosoft", b, 0, low, .78, .035, 2); [s.note("piano", "pianosoft", t + 2, 2, m, .73) for m in (n1, top)]
        elif q == "still":
            for i, m in enumerate([n0 - 12, n2 - 12, n1, top]): s.note("piano", "pianosoft", t + i, 2, m, .76, .012)
        elif q == "box2": roll_(s, "piano", "pianosoft", b, 0, low, .73, .035, 3)
        if q != "sway": s.note("bass", "bass", t, 3.6 if b < 48 else 2, c["bass"] - 12 - (12 if c["bass"] > 57 else 0), .78 if q not in ("still", "end") else .73)
    s.mix(hall=2.6, dark=3200, loud=-22)
    return s


# ---------------------------------------------------------------- the sea: the crossing, and the voyage by day

SEA_A = "E5:h. D5:q | C5:q A4:q B4:h | C5:h. D5:q | E5:w | E5:h. G5:q | F#5:q E5:q D5:h | B4:h. C5:q | A4:w | "
SEA_B = "A5:h. G5:q | F#5:q E5:q D5:h | E5:h. F#5:q | G5:w | A5:h. B5:q | A5:q G5:q E5:h | D5:h. C5:q | A4:w | "


@song("sea", "The crossing", "song_sea.ogg")
def sea():
    """The crossing (A Dorian, 84), its tune note for note, grown from 24 to 48 bars: the fiddle takes it after the flute, and a cello alone in the middle."""
    scale("A B C D E F# G")
    s = Song("sea", 84, 48, seed=51); P = "in 4 a 8 b 8 mid 8 a2 8 b2 8 tail 4"; s.plan = P
    CH = chords("Am7 Am7 D D  Am7 D Am7 D Cmaj7 Gmaj7 Am7 D  Am7 D Cmaj7 Gmaj7 Em7 D Am7 Am7  Fmaj7 C G Am7 Fmaj7 C D D  Am7 D Am7 D Cmaj7 Gmaj7 Am7 D  Am7 D Cmaj7 Gmaj7 Em7 D Am7 Am7  Am7 D Am7 Am7")
    s.part("flute", 0, -0.1, -7); s.part("fiddle", -1.5, 0.2, -7); s.part("cello", -2, 0.1, -7); s.part("harp", -5, -0.35, -8); s.part("bells", -10, 0.35, -4); s.part("pad", -11, 0, -5); s.part("high", -9, -0.25, -5); s.part("bass", -6.5, 0, -16); s.part("horn", -9, 0.4, -3)
    s.part("drum", -3, 0, -10); s.part("water", -16, 0.3, -12)
    s.play("flute", "flute", SEA_A, 5, .8, want=8, tj=.012); s.play("flute", "flute", SEA_B, 13, .82, want=8, tj=.012); s.play("fiddle", "fiddle", SEA_B, 13, .68, want=8)
    s.play("cello", "cellos", "A3:h. C4:q | E4:q D4:q C4:h | B3:h. D4:q | C4:h E3:h | A3:h. C4:q | G4:q E4:q C4:h | D4:h. E4:q | F#4:w | ", 21, .84, want=8)
    s.play("fiddle", "fiddle", SEA_A, 29, .82, want=8, tj=.012); s.play("flute", "flute", "r:w | r:h F#4:h | A4:w | r:h F#4:q A4:q | G4:w | r:h B4:h | G4:w | F#4:w | ", 29, .72, want=8)
    s.play("fiddle", "fiddlef", SEA_B, 37, .82, want=8, tj=.012); s.play("flute", "flute", SEA_B, 37, .76, want=8); s.play("high", "violins", SEA_B, 37, .8, want=8)
    s.play("flute", "flute", "r:h E5:h | D5:w | C5:h B4:h | A4:h. r:q | ", 45, .74, want=4)
    s.play("horn", "horn", "A3:w | D4:w | C4:w | D4:h B3:h | B3:w | D4:h F#4:h | E4:w | C4:w | ", 37, .76, want=8); s.play("horn", "horn", "r:w | r:w | r:h B3:h | C4:w | r:w | r:w | r:w | A3:h D4:h | ", 21, .74, want=8)
    s.play("bells", "glock", "r:h. E6:q | r:w | r:h. A6:q | r:h. G6:q | ", 1, .72); s.play("bells", "glock", "r:w | r:h A5:e C6:e E6:q | r:w | A6:h. r:q | ", 45, .74)
    pad(s, CH, lifts(P, 48, dict(a=.74, b=.79, mid=.78, a2=.77, b2=.83, tail=.74, **{"in": .74})), [("pad", "cellos", 38, 50, "bass"), ("pad", "cellos", 48, 60, "fifth"), ("pad", "violas", 53, 65, "any"), ("pad", "violins", 57, 69, "any")], most=8.5, swell=(.35, .5))
    for b in range(1, 49):
        c = CH[b - 1]; q = part_of(b, P); n0, n1, n2 = c["notes"][:3]; t = (b - 1) * 4
        if n0 > 65: n0, n1, n2 = n0 - 12, n1 - 12, n2 - 12
        seq = [n0, n1, n2, n0 + 12, n2 + 12, n0 + 12, n2, n1]; on = [1, 0, 1, 1, 0, 1, 0, 0] if q == "tail" else [1] * 8
        for i, m in enumerate(seq):
            if on[i] and not (b == 48 and i > 4): s.note("harp", "harp", t + i * .5, 2.5, m, .80 if i in (0, 4) else .76 if i == 3 else .70, .012)
        if b > 1: walk(s, "bass", "bass", b, CH, "half" if q in ("in", "a", "tail") else "lean", .8)
        if q in ("b", "a2", "b2", "mid") or (q == "tail" and b < 47):
            s.hit("drum", "bdrumsoft" if q in ("mid", "tail") else "warsoft", t, .78 if q != "b2" else .82, .008)
            if q in ("b", "b2", "a2"): s.hit("drum", "warhandp", t + 2, .72, .008); s.hit("drum", "warhandp", t + 3.5, .64, .008)
        if q != "in" and b < 48:
            for i, v in ((0, .7), (2, .8)): s.hit("water", "ocean", t + i, v, cut=1.8)
    s.mix(hall=2.4, dark=3800, loud=-20.5)
    return s


@song("sea@voyage", "Fair wind")
def voyage():
    """The third voyage (D with the flat seventh, 132), written after Robin's "traversing water and going on adventure" and never judged; grown to 48 bars."""
    scale("D E F# G A B C")
    s = Song("voyage", 132, 52, seed=52); P = "in 4 a 8 b 8 a2 8 mid 8 b2 8 tail 8"; s.plan = P
    CH = chords("D C G A  D D C G D D G A  G A F#m Bm G A Bm A  D D C G D D A D  Bm G D A Bm G C A  G A F#m Bm G A Bm A  D D C G D D C D")
    T = "D5:h. A4:e D5:e | F#5:q. E5:e D5:q A5:q | G5:h. E5:q | D5:h. r:e D5:e | D5:h. A4:e D5:e | F#5:q. G5:e A5:q D6:q | B5:q. A5:e G5:q E5:q | A5:h. r:q | "
    TE = "D5:h. A4:e D5:e | F#5:q. E5:e D5:q A5:q | G5:h. E5:q | D5:h. r:e D5:e | D5:h. A4:e D5:e | F#5:q. G5:e A5:q D6:q | B5:q. C#6:e A5:q E5:q | D6:h. r:q | "
    LF = "D5:h B4:q G4:q | C#5:h A4:q E4:q | F#4:q. G4:e A4:q C#5:q | B4:w | D5:h B4:q G4:q | E5:h C#5:q A4:q | F#5:q. E5:e D5:q B4:q | C#5:h. r:q | "
    s.part("horn", 0, 0.2, -6); s.part("bone", -8, 0.35, -6); s.part("vl", -2, -0.3, -7); s.part("fiddle", -5, -0.12, -8); s.part("pizz", -8, 0.3, -10); s.part("run", -7, -0.2, -9); s.part("pad", -11, 0, -6); s.part("bass", -5.5, 0, -16)
    s.part("timp", -1, 0.05, -8); s.part("hand", -5, 0.25, -10); s.part("shake", -11, 0.45, -12); s.part("flute", -4, -0.05, -7); s.part("cym", -16, 0.1, -6)
    lowT, lowTE = up(T, -1), up(TE, -1)
    s.play("horn", "hornloud", "r:w | r:w | D4:q. B3:e D4:q G4:q | A4:h. r:q | ", 1, .84, want=4)
    s.play("horn", "hornloud", lowT, 5, .84, want=8); s.play("vl", "violins", T, 5, .72, want=8)
    s.play("horn", "hornloud", LF, 13, .82, want=8); s.play("vl", "violinsf", up(LF), 13, .82, want=8)
    s.play("horn", "hornloud", lowTE, 21, .85, want=8); s.play("vl", "violinsf", TE, 21, .82, want=8); s.play("fiddle", "fiddlef", TE, 21, .78, want=8)
    # the middle, mine: the wind drops, a flute over the running strings
    s.play("flute", "flute", "F#5:h. D5:q | B4:q D5:q G5:h | F#5:q. E5:e D5:q A4:q | E5:h. r:q | F#5:h. D5:q | B4:q D5:q G5:q B5:q | G5:q. E5:e C5:q E5:q | A5:h. r:q | ", 29, .82, want=8)
    s.play("horn", "horn", "B3:w | G3:w | A3:w | C#4:w | D4:w | B3:h D4:h | C4:h E4:h | E4:h. r:q | ", 29, .74, want=8)
    s.play("horn", "hornloud", LF, 37, .85, want=8); s.play("vl", "violinsf", up(LF), 37, .84, want=8); s.play("bone", "bonesoft", up(LF, -1), 37, .8, want=8); s.play("fiddle", "fiddlef", up(LF), 37, .74, want=8)
    s.play("horn", "hornloud", up("D5:h. A4:e D5:e | F#5:q. E5:e D5:q A5:q | G5:q. E5:e C5:q E5:q | D5:q. B4:e G4:q B4:q | A4:q. D5:e F#5:q A5:q | D5:w | G5:h E5:h | D5:h. r:q | ", -1), 45, .84, want=8)
    s.play("vl", "violinsf", "D5:h. A4:e D5:e | F#5:q. E5:e D5:q A5:q | G5:q. E5:e C5:q E5:q | D5:q. B4:e G4:q B4:q | A4:q. D5:e F#5:q A5:q | D6:w | r:w | r:w | ", 45, .8, want=8)
    pad(s, CH, lifts(P, 52, dict(a=.74, b=.79, a2=.8, mid=.78, b2=.82, tail=.78, **{"in": .72})), [("pad", "cellos", 38, 50, "bass"), ("pad", "violas", 50, 62, "fifth"), ("pad", "violas", 57, 69, "any")])
    for b in range(1, 53):
        c = CH[b - 1]; q = part_of(b, P); n0, n1, n2 = c["notes"][:3]; t = (b - 1) * 4; r = n0 - 12
        lv = {"in": -.02, "a": -.02, "b": 0, "a2": .02, "mid": -.06, "b2": .03, "tail": 0}[q]
        for j in range(16):
            k = j % 4
            if k == 3 or (b == 52 and j >= 8): continue
            n = r + 7 if k == 2 else r; v = (.80, .70, .76)[k] + lv
            s.note("run", "vspiccato" if n >= 48 else "spiccato", t + j * .25, .25, n, v, .004)
            if k != 1: s.note("pizz", "cellopizz", t + j * .25, .5, n if n > 47 else n, v, .004)
        if b < 52:
            rr = c["bass"] - 12; rr -= 12 if rr > 45 else 0; nx = CH[b]["bass"] - 12; nx -= 12 if nx > 45 else 0; f = rr + 7 if rr < 40 else rr - 5
            for i, n in enumerate((rr, rr, f, f, rr, rr, f, lean(rr, nx))): s.note("bass", "bass", t + i * .5, .42, n, .82 if i == 0 else .74 if i % 2 else .78, .005)
        else: s.note("bass", "bass", t, 2, 38, .82)
        big = q in ("b", "a2", "b2", "tail")
        if b < 52 and not (q == "mid" and b < 33):
            s.hit("timp", "bdrumhard" if big else "bdrum", t, .8, cut=2.0)
            if big: s.hit("timp", "tomlo", t + 2, .76)
        if b < 52:
            for i in (1, 3): s.hit("hand", "frames" if q != "mid" else "framesmute", t + i, .78)
            s.hit("hand", "hand", t + 2.5, .7)
            for i in range(8): s.hit("shake", "shake_dn" if i % 2 == 0 else "shake_up", t + i * .5, .74 if i % 2 == 0 else .84)
        if b in (4, 12, 20, 28, 36, 44, 52):
            for j in range(8): s.hit("timp", "tomhi" if j % 3 else "tomlo", t + 2 + j * .25, .6 + .028 * j)
        if b in (4, 20, 36, 52): s.hit("cym", "cymroll", t + 4 - 2.0 / s.beat, .8, cut=2.4)
    s.mix(hall=1.9, dark=4600, loud=-18.5)
    return s


# ---------------------------------------------------------------- the village

@song("village", "The village", "song_village.ogg")
def village():
    """The village (G, 108, 56 bars), both its tunes note for note; the strummed box and the pizzicato make it folk's own music."""
    scale("G A B C D E F#")
    s = Song("village", 108, 56, seed=61); P = "in 4 a 8 a2 8 b 8 br 4 hook 8 b2 8 tail 8"; s.plan = P
    CH = chords("G C G Dsus  G C G D Em C Am Dsus  G C G D Em C Dsus G  C G Am D C G D Dsus  Am Dsus Am Dsus  G C G D Em C Am Dsus  C G Am D C G D G  Em C G Dsus G C G G")
    A = "D4:q G4:q B4:q. A4:e | G4:q E4:q D4:h | E4:q G4:q A4:q. B4:e | A4:h. r:q | B4:q D5:q C5:q. B4:e | A4:q G4:q E4:h | D4:q E4:q G4:q. A4:e | G4:h. r:q | "
    A2 = A.replace("D4:q E4:q G4:q. A4:e", "D4:q E4:q G4:q. F#4:e")
    B = "G5:q F#5:e E5:e D5:q B4:q | C5:q D5:q E5:h | D5:q C5:e B4:e A4:q G4:q | A4:h. r:q | G5:q F#5:e E5:e D5:q B4:q | C5:q D5:q E5:h | F#5:q G5:q A5:q F#5:q | G5:h. r:q | "
    s.part("clar", 0, 0.12, -9); s.part("flute", -1, -0.18, -8); s.part("bells", -8, 0.35, -6); s.part("harp", -7, -0.4, -9); s.part("strum", -6.5, 0.3, -13); s.part("piano", -10.5, 0.1, -11); s.part("pizz", -4, -0.25, -10); s.part("pad", -11.5, 0, -6)
    s.part("fiddle", -4, -0.05, -9); s.part("bass", -5, 0, -18); s.part("shake", -10, 0.45, -12); s.part("tap", -6, -0.15, -11); s.part("frame", -5, 0.05, -11)
    s.play("clar", "clarinet", A, 5, .8, want=8); s.play("clar", "clarinet", A2, 13, .8, want=8); s.play("flute", "flute", R * 6 + "r:h r:q B4:e D5:e | G5:q. F#5:e D5:h | ", 13, .76, want=8)
    s.play("flute", "flute", B, 21, .8, want=8); s.play("bells", "glock", up(B), 21, .64, want=8)
    s.play("clar", "clarinet", A, 33, .82, want=8); s.play("fiddle", "fiddle", up(A), 33, .72, want=8); s.play("bells", "glock", up(A, 2), 33, .6, want=8)
    s.play("flute", "flute", B, 41, .82, want=8); s.play("clar", "clarinet", up(B, -1), 41, .74, want=8); s.play("fiddle", "fiddle", "G4:h E4:h | D4:h G4:h | E4:h C5:h | F#4:h. A4:q | G4:h E4:h | D4:h G4:h | A4:h F#4:h | B4:h. r:q | ", 41, .76, want=8)
    s.play("bells", "glock", "r:q D6:e G6:e B6:q r:q | r:w | r:q C6:e E6:e G6:q r:q | r:h. D6:e F#6:e | ", 1, .74, want=4); s.play("bells", "glock", R * 3 + "r:h. D6:e E6:e | " + R * 4, 13, .72)
    s.play("bells", "glock", "E6:q. C6:e A5:h | D6:w | E6:q. C6:e A5:q C6:q | D6:h. r:q | ", 29, .78, want=4); s.play("flute", "recorder", "C5:h A4:h | G4:w | C5:h E5:h | D5:h. r:q | ", 29, .72, want=4)
    s.play("bells", "glock", "B5:q. A5:e G5:q B5:q | C6:w | B5:q. A5:e G5:q E6:q | D6:w | r:w | r:w | G5:e B5:e D6:e G6:e B6:h | G6:h. r:q | ", 49, .74, want=8); s.play("clar", "clarinet", "G4:w | E4:w | D4:h G4:h | G4:h F#4:h | D4:h G4:h | E4:w | r:w | r:w | ", 49, .74, want=8)
    pad(s, CH, lifts(P, 56, dict(a=.72, a2=.75, b=.79, br=.76, hook=.8, b2=.81, tail=.75, **{"in": .7})), [("pad", "cellos", 41, 53, "bass"), ("pad", "violas", 52, 64, "any"), ("pad", "violins", 56, 67, "any")])
    for b in range(1, 57):
        c = CH[b - 1]; q = part_of(b, P); n0, n1, n2 = c["notes"][:3]; t = (b - 1) * 4
        if n0 > 65: n0, n1, n2 = n0 - 12, n1 - 12, n2 - 12
        if q == "br": roll_(s, "harp", "harp", b, 0, [n0 - 12, n2 - 12, n1, n0 + 12], .8)
        elif b == 55: figure(s, "harp", "harp", b, [n0 - 12, n1 - 12, n2 - 12, n0, n1, n2, n0 + 12, n1 + 12], .5, .8)
        elif b == 56: figure(s, "harp", "harp", b, [n2 + 12, n0 + 24], .5, .78, ring=4)
        elif q in ("in", "a"): figure(s, "harp", "harp", b, [n0, n2, n1 + 12, n0 + 12], .5, .76)
        else: figure(s, "harp", "harp", b, [n0, n1, n2, n0 + 12, n1 + 12, n0 + 12, n2, n1], .5, .72)
        if q != "br" and b < 55:
            full = q in ("b", "hook", "b2")
            for i in (1, 3, 5, 7):
                v = (.76 if i % 4 == 1 else .71) - (.04 if q == "in" else 0)
                for k, n in enumerate([m if m >= 50 else m + 12 for m in (n0 - 12, n1 - 12, n2 - 12)] + ([n0] if full else [])): s.note("strum", "dulcimer", t + i * .5 + k * (.03 if i % 4 == 1 else .02), .45, n, v, .005)
                if full:
                    for n in (n0 - 12, n1 - 12, n2 - 12): s.note("piano", "piano", t + i * .5, .4, n, v, .006)
            if q in ("a2", "hook"):
                for i, n in ((0, n0), (1, n2), (2, n1), (3, n2)): s.note("pizz", "pizz", t + i, .9, n if n >= 55 else n + 12, .74, .006)
        if q != "br" and b > 2: walk(s, "bass", "bass", b, CH, "half" if b > 54 else "walk" if q in ("b", "b2") else "bounce", .8)
        if q not in ("in", "br") and b < 55:
            for i in range(8): s.hit("shake", "shake_dn" if i % 2 == 0 else "shake_up", t + i * .5, .72 if i % 2 == 0 else .82)
            for i in (1, 3): s.hit("tap", "framesmute", t + i, .74, rate_=1.25)
            s.hit("frame", "hand", t, .74); s.hit("frame", "hand", t + 2.5, .64)
    s.mix(hall=1.5, dark=4500, loud=-20)
    return s


# ---------------------------------------------------------------- the title

@song("title", "Skargard", "song_title.ogg")
def title():
    """The calm title (G with the flat seventh, 76), its hummable tune note for note; a second verse and a middle of my own, so it lasts two minutes."""
    scale("G A B C D E F")
    s = Song("title", 76, 40, seed=71); P = "in 4 t 8 t2 8 mid 8 t3 8 out 4"; s.plan = P
    CH = chords("G F C G  G Em7 C G Em C Dm7 F  G Em7 C G Em C Dm7 F  Em C G F Em C F Dsus  G Em7 C G Em C Dm7 G  Em F G G")
    T = "G4:q B4:q D5:h | E5:q D5:q B4:h | A4:q B4:q G4:q E4:q | D4:w | G4:q B4:q D5:h | E5:q D5:q G5:h | F5:q E5:q D5:q B4:q | G4:w | "
    s.part("flute", 0, -0.1, -6); s.part("clar", -1, 0.18, -7); s.part("cello", -3, 0.15, -6); s.part("vl", -3, -0.25, -5); s.part("horn", -5, 0.35, -3); s.part("harp", -4.5, -0.3, -7); s.part("pad", -11, 0, -4); s.part("bells", -8, 0.35, -4); s.part("bass", -7, 0, -14)
    s.part("drum", -2, 0, -6); s.part("cym", -17, 0, -6)
    s.play("flute", "flute", T, 5, .8, want=8, tj=.012); s.play("clar", "clarinet", "r:w | r:w | r:w | D4:h. r:q | r:w | r:w | r:w | F4:h. r:q | ", 5, .72)
    s.play("cello", "cellos", up(T, -1), 13, .84, want=8)
    s.play("flute", "flute", "r:w | r:w | r:w | B4:h D5:h | r:w | r:w | r:w | A4:h C5:h | ", 13, .72, want=8); s.play("bells", "glock", "r:h. D6:q | r:w | r:h. B5:q | D6:h. r:q | " * 2, 13, .72)
    s.play("vl", "violins", "B4:h. G4:q | C5:h E5:h | D5:q. C5:e B4:h | A4:h C5:h | B4:h. G4:q | E5:h G5:h | F5:q. E5:e D5:q C5:q | D5:w | ", 21, .8, want=8); s.play("horn", "horn", "E4:w | E4:w | D4:w | F4:w | E4:w | G4:h E4:h | C4:h F4:h | D4:w | ", 21, .78, want=8)
    s.play("flute", "flute", T, 29, .8, want=8); s.play("vl", "violinsf", T, 29, .8, want=8); s.play("horn", "horn", "D4:w | E4:h B3:h | C4:w | D4:w | B3:h D4:h | E4:h C4:h | C4:h F4:h | D4:w | ", 29, .8, want=8)
    s.play("bells", "glock", R * 4 + "G5:q B5:q D6:h | E6:q D6:q G6:h | F6:q E6:q D6:q B5:q | G5:w | ", 29, .66, want=8)
    s.play("flute", "flute", "G4:q B4:q D5:h | C5:q A4:q F4:h | G4:w | r:w | ", 37, .72, want=4)
    pad(s, CH, lifts(P, 40, dict(t=.74, t2=.76, mid=.8, t3=.83, out=.74, **{"in": .7})), [("pad", "cellos", 41, 53, "bass"), ("pad", "cellos", 50, 60, "fifth"), ("pad", "violas", 53, 65, "any"), ("pad", "violins", 57, 69, "any")], most=9, swell=(.35, .5))
    for b in range(1, 41):
        c = CH[b - 1]; q = part_of(b, P); n0, n1, n2 = c["notes"][:3]; t = (b - 1) * 4
        if n0 > 65: n0, n1, n2 = n0 - 12, n1 - 12, n2 - 12
        f = [n0 - 12, n2 - 12, n0, n2, n0 + 12, n2, n0, n2 - 12]                                # open fifths, no third: old and wide
        if q in ("mid", "t3"): f = [n0 - 12, n2 - 12, n0, n1, n2, n0 + 12, n2, n1]
        if b >= 39: f = [n0 - 12, None, n2 - 12, None, n0, None, n2, None] if b == 39 else [n0 + 12]
        figure(s, "harp", "harp", b, f, .5, .76, ring=3.5)
        if b > 4: s.note("bass", "bass" if q not in ("mid", "t3") else "bassbow", t, 3.8, c["bass"] - 12 - (12 if c["bass"] > 57 else 0), .78)
        if b in (13, 21, 25, 29, 33, 37) or (q in ("mid", "t3") and b % 2 == 1): s.hit("drum", "bdrumsoft" if q in ("t2", "out") else "warsoft", t, .8)
        if b in (20, 28): s.hit("cym", "cymroll", t + 4 - 2.0 / s.beat, .74, cut=2.6)
    s.mix(hall=2.8, dark=3600, loud=-20.5)
    return s


# ---------------------------------------------------------------- the mountains

@song("mountain", "The high fells", "song_mountain.ogg")
def mountain():
    """The mountain view (D, the raised fourth at its top, 64), tune note for note; fiddle, whistle and a real horn; a verse of the whistle alone is mine."""
    scale("D E F# G A B C#")
    s = Song("mountain", 64, 32, seed=81); P = "in 4 v 8 top 4 low 8 v2 8"; s.plan = P
    CH = chords("D D A A  D Bm G D G D E A  G D Bm D  Bm A G D Bm A Em7 Asus  D Bm G D G D Em7 A")
    T = "D4:h A4:h | D5:w | B4:h. A4:q | F#4:w | G4:h B4:h | A4:h. F#4:q | E4:h G#4:h | A4:w | "; T2 = T.replace("E4:h G#4:h", "E4:h G4:h"); TOP = "D5:h. r:q | A4:h D5:h | F#5:w | D5:h. r:q | "
    s.part("fiddle", 0, -0.15, -7); s.part("whistle", -3, 0.22, -5); s.part("horn", -3.5, 0.35, -3); s.part("harp", -5, -0.38, -7); s.part("pad", -10, 0, -4); s.part("bass", -8, 0, -12); s.part("drum", -9, 0.05, -8); s.part("bells", -10, 0.3, -3); s.part("cello", -6, 0.1, -6)
    cut_in(s, "fiddle", "fiddle", T, 5, .8, least=2, tj=.012); s.play("horn", "horn", T, 5, .74, want=8); cut_in(s, "whistle", "whistle", R * 4 + up("G4:h B4:h | A4:h. F#4:q | E4:h G#4:h | A4:w | "), 5, .7, least=2)
    cut_in(s, "fiddle", "fiddlef", TOP, 13, .8, least=2); cut_in(s, "whistle", "whistle", up(TOP), 13, .7, least=2); s.play("horn", "horn", "B3:w | F#3:h A3:h | D4:w | A3:h. r:q | ", 13, .74)
    cut_in(s, "whistle", "whistle", "F#5:h. E5:q | C#5:q E5:q A5:h | G5:q. F#5:e E5:q D5:q | F#5:w | F#5:h. E5:q | C#5:q E5:q A5:q B5:q | G5:q. F#5:e E5:q D5:q | E5:h. r:q | ", 17, .8, least=2, tj=.014)
    s.play("cello", "cellos", "D3:h F#3:h | E3:w | D3:h B2:h | A2:w | D3:h F#3:h | E3:h C#3:h | B2:h E3:h | A2:w | ", 17, .8, want=8)
    cut_in(s, "fiddle", "fiddlef", up(T2), 25, .8, least=2, tj=.012); s.play("horn", "hornloud", T2, 25, .76, want=8); s.play("fiddle", "fiddle", T2, 25, .7, want=8)
    s.play("bells", "glock", "r:w | r:h. A6:q | r:w | r:h D6:h | ", 1, .74); s.play("bells", "glock", "r:h A6:q r:q | D6:h. r:q | r:h F#6:h | A6:h. r:q | ", 13, .74); s.play("bells", "glock", "r:w | r:h D6:e F#6:e A6:q | r:w | A6:w | ", 21, .72)
    pad(s, CH, lifts(P, 32, dict(v=.78, top=.82, low=.75, v2=.84, **{"in": .72})), [("pad", "cellos", 38, 50, "bass"), ("pad", "cellos", 48, 60, "fifth"), ("pad", "violas", 53, 65, "any"), ("pad", "violins", 57, 69, "any")], most=8, swell=(.4, .5))
    for b in range(1, 33):
        c = CH[b - 1]; q = part_of(b, P); n0, n1, n2 = c["notes"][:3]; t = (b - 1) * 4
        if n0 > 65: n0, n1, n2 = n0 - 12, n1 - 12, n2 - 12
        figure(s, "harp", "harp", b, [n0 - 12, n2 - 12, n0, n2, n1 + 12, n2, n0, n2 - 12] if q in ("v", "v2") else [n0 - 12, None, n2 - 12, None, n1, None, n0 + 12, None] if q != "top" else [n0 - 12, n2 - 12, n0, n1, n2, n0 + 12, n1 + 12, n2 + 12], .5, .75, ring=3.5)
        if b > 2: s.note("bass", "bassbow", t, 3.9, c["bass"] - 12 - (12 if c["bass"] > 57 else 0), .78, shape=(.3, .5))
        if q in ("v", "v2", "top"): s.hit("drum", "frame", t, .78); s.hit("drum", "hand", t + 1, .7); s.hit("drum", "hand", t + 2.5, .7)
        elif b % 2: s.hit("drum", "frame", t, .72)
    s.mix(hall=3.2, dark=3800, loud=-20.5)
    return s


# ---------------------------------------------------------------- the cave

@song("cave", "The troll's cave", "song_cave.ogg")
def cave():
    """The troll's cave (D minor, 60): no tune; a drone, the low harp's three notes, the clarinet's two-note call, glints; twice as long, never a major chord at rest."""
    scale("D E F G A Bb C")
    s = Song("cave", 60, 32, seed=91); P = "dark 4 deep 6 ore 2 dark2 4 deep2 8 ore2 2 gone 6"; s.plan = P
    CH = chords("Dm Dm Dm Dm  Dm Bb Dm Gm Dm Dm  Gm Asus  Dm Dm Dm Dm  Dm Dm Gm Gm Dm Bb Asus Dm  Gm Asus  Dm Dm Dm Gm Dm Dm")
    s.part("drone", -3, 0, -6); s.part("low", -6, -0.1, -5); s.part("pad", -9, 0, -3); s.part("harp", -4, -0.35, -3); s.part("clar", -2, 0.3, -1); s.part("call", -5, -0.45, 1); s.part("drip", -9, 0.5, 2); s.part("beat", -5, 0, -4); s.part("trem", -11, 0.2, -4)
    for b in range(1, 33, 2):
        s.note("drone", "bassbow", (b - 1) * 4, 8.3, 38, .78, .02, (.4, .5), .4); s.note("low", "cellos", (b - 1) * 4 + 2, 7.8, 38, .72, .02, (.5, .5), .4)
        if 10 not in {n % 12 for i in (0, 1) for n in CH[(b - 1 + i) % 32]["notes"]}: s.note("low", "cellos", (b - 1) * 4 + 1, 6, 45, .68, .02, (.6, .6), .4)
    pad(s, CH, lifts(P, 32, dict(dark=0, deep=.72, ore=.76, dark2=0, deep2=.75, ore2=.78, gone=.68)), [("pad", "violas", 53, 65, "any"), ("pad", "violas", 57, 69, "any")], most=8, swell=(.6, .5))
    r = s.r
    for b, q in [(b, part_of(b, P)) for b in range(1, 33)]:
        t = (b - 1) * 4; c = CH[b - 1]; n0, n1, n2 = c["notes"][:3]
        if n0 > 65: n0, n1, n2 = n0 - 12, n1 - 12, n2 - 12
        if q in ("deep", "deep2") and b % 2: [s.note("harp", "harp", t + i, 4, n, .8 - .02 * i, .02) for i, n in ((0, n0 - 24 if n0 - 24 > 36 else n0 - 12), (1.5, n2 - 12), (3, n1))]
        if q in ("ore", "ore2"): figure(s, "harp", "harp", b, [n0 - 12, n2 - 12, n0, n1, n2, n0 + 12, n2, n1], .5, .72, ring=4)
        if q in ("dark", "dark2", "gone") and b % 2 == 0: s.hit("beat", "bdrumsoft", t, .74, .02); s.hit("beat", "bdrumsoft", t + .75, .66, .02)
        if q in ("deep", "deep2"): s.hit("beat", "bdrumsoft", t, .78, .02); s.hit("beat", "bdrumsoft", t + .75, .7, .02)
        if q == "deep2": s.note("trem", "cellotrem", t, 4.2, 50, .68, .02, (.7, .5), .2)
        if r.random() < .75: s.note("drip", "harp" if r.random() < .5 else "psalpluck", t + r.uniform(0, 3.8), 2, int(r.choice([81, 86, 84, 88, 89])), r.uniform(.62, .76), .0)
    s.play("clar", "clarinet", "D3:h F3:h | r:w | C#3:h D3:h | r:w | D3:h. r:q | ".replace("C#3", "D3").replace("D3:h D3:h", "E3:h D3:h"), 6, .8, tj=.02); s.play("clar", "clarinet", "D3:h F3:h | r:w | G3:h F3:h | E3:h D3:h | r:w | F3:h E3:h | r:w | D3:h. r:q | ", 17, .8, tj=.02)
    s.play("call", "horn", "r:w | A3:h. G3:q | r:w | r:w | r:w | r:w | D4:h. A3:q | r:w | ", 17, .66, tj=.02); s.play("call", "bassrec", "r:h A3:h | F3:w | r:w | r:h. G3:q | A3:w | r:w | ", 27, .72, tj=.02); s.play("call", "bassrec", "r:w | r:h A3:h | F3:w | r:w | ", 1, .7, tj=.02)
    s.mix(hall=5.0, dark=2600, loud=-23.5, pre=.045)
    return s


# ---------------------------------------------------------------- something passes below

@song("deep", "Something passes below", "song_deep.ogg")
def deep():
    """The serpent passes (E Phrygian, 66), its winding tune note for note, on a low recorder, with real basses for the thing itself; half as long again."""
    scale("E F G A B C D")
    s = Song("deep", 66, 24, seed=95); s.plan = P = "in 4 a 4 b 4 under 6 back 4 sink 2"
    CH = chords("Em Fmaj7 Em Fmaj7  Em Fmaj7 C G  E Dm E Fmaj7  Em Em Fmaj7 Fmaj7 Em Dm  E Dm E Fmaj7  Em Em")
    s.part("drone", -2, 0, -6); s.part("thing", -4, 0.1, -4); s.part("pad", -9, 0, -3); s.part("tune", 0, -0.12, -3); s.part("high", -8, 0.2, -2); s.part("harp", -7, -0.35, -3); s.part("beat", -2, 0, -6); s.part("bells", -14, 0.35, -1); s.part("horn", -7, 0.4, -1)
    for b in range(1, 25, 2): s.note("drone", "bassbow", (b - 1) * 4, 8.3, 28 if (b // 2) % 2 == 0 else 40, .8, .02, (.4, .5), .4)
    s.play("tune", "tenorrec", "E5:h. F5:q | E5:h D5:h | C5:h. D5:q | B4:w | ", 5, .8, want=4, tj=.02); s.play("tune", "flute", "G#5:h A5:h | B5:h. A5:q | G#5:q F5:q E5:h | F5:w | ", 9, .8, want=4, tj=.02)
    s.play("high", "violins", "G#5:h A5:h | A5:h. F5:q | G#5:q F5:q E5:h | F5:w | ", 9, .74, tj=.02); s.play("high", "violins", "G#5:h A5:h | B5:h. A5:q | G#5:q F5:q E5:h | F5:w | ", 19, .76, tj=.02); s.play("tune", "tenorrec", "G#5:h A5:h | B5:h. A5:q | G#5:q F5:q E5:h | F5:w | E5:w | E5:h. r:q | ", 19, .8, want=6, tj=.02)
    # under the keel: the basses and a horn say the tune four times as deep. Mine
    s.play("thing", "cellosf", "E2:h. F2:q | E2:h D2:h | C2:h. D2:q | F2:h C2:h | E2:w | D2:h F2:h | ", 13, .84, want=6, tj=.02); s.play("horn", "horn", "r:w | B2:w | r:w | A2:h C3:h | B2:w | r:w | ", 13, .74, tj=.02)
    pad(s, CH, lifts(P, 24, {"in": .72, "a": .74, "b": .82, "under": .72, "back": .83, "sink": .7}), [("pad", "cellos", 45, 57, "any"), ("pad", "violas", 52, 64, "any"), ("pad", "violas", 57, 69, "any")], most=8, swell=(.6, .5))
    for b in range(1, 25):
        c = CH[b - 1]; q = part_of(b, P); n0, n1, n2 = c["notes"][:3]; t = (b - 1) * 4
        if q != "under" and b % 2 == 0: figure(s, "harp", "harp", b, [None, n2 + 12, n1 + 12, None, n0 + 12, None, n2, None], .5, .72, ring=2.5)        # bubbles, falling
        if q in ("a", "b", "under", "back") or b % 2: s.hit("beat", "bdrumsoft", t, .82, .02); s.hit("beat", "bdrumsoft", t + .8, .72, .02)
    s.play("bells", "glock", "r:h. B5:q | r:w | r:h E6:q r:q | r:w | ", 1, .72); s.play("bells", "glock", "r:h B5:q r:q | E6:h. r:q | ", 23, .7)
    s.mix(hall=4.2, dark=2800, loud=-22, pre=.04)
    return s


# ---------------------------------------------------------------- a fight

@song("fight", "Shield wall")
def fight():
    """Shield wall (D minor, 124): the chant Robin liked, on a real war horn; two bars to raise it, then drums all the way. No plucked string, no F major."""
    scale("D E F G A Bb C C#")
    s = Song("fight", 124, 44, seed=101); P = "rise 2 a 8 a2 8 b 8 low 6 a3 8 a4 4"; s.plan = P
    CH = chords("Dm A  Dm Dm Bb C Dm Dm Gm A  Dm Dm Bb C Dm Dm Gm A  Bb C Dm Dm Gm Bb A A  Dm Dm Gm Gm Bb A  Dm Dm Bb C Dm Dm Gm A  Bb Gm Asus A")
    T = "D4:q D4:e D4:e F4:q E4:q | D4:h. A4:q | Bb4:q A4:e A4:e G4:q F4:q | G4:h. E4:q | D4:q D4:e D4:e F4:q A4:q | D5:h. C5:q | Bb4:q A4:e A4:e G4:q Bb4:q | A4:h. r:q | "
    RUN = "D5:q C5:e Bb4:e F5:q D5:q | E5:q D5:e C5:e G5:q E5:q | F5:q E5:e D5:e A5:q F5:q | D6:h. A5:q | Bb5:q A5:e G5:e D5:q G5:q | F5:q E5:e D5:e F5:q Bb5:q | A5:q G5:e F5:e E5:q C#5:q | E5:h. r:q | "
    s.part("horn", 0, 0.12, -8); s.part("bone", -5, 0.3, -8); s.part("vl", -3, -0.32, -9); s.part("fiddle", -5, -0.1, -10); s.part("bow", -7.5, 0.05, -10); s.part("bass", -5, 0, -16); s.part("pad", -5.5, 0, -7)
    s.part("war", 5, 0, -10); s.part("tom", 2, -0.25, -10); s.part("tomh", 1, 0.32, -10); s.part("shield", 1.5, 0.2, -11); s.part("frame", -2.5, -0.35, -11); s.part("cym", -10, 0.1, -8)
    s.play("horn", "hornloud", "D4:h. A3:q | E4:h A4:h | ", 1, .86); s.play("bone", "bone", "D3:w | A2:h E3:h | ", 1, .82)
    for b, v in ((3, .84), (11, .86), (33, .88)): s.play("horn", "hornloud", T, b, v, want=8, tj=.005)
    s.play("bone", "bone", up(T, -1), 11, .8, want=8, tj=.005); s.play("bone", "bone", up(T, -1), 33, .84, want=8, tj=.005)
    s.play("vl", "violinsf", up(T), 11, .78, want=8, tj=.006); s.play("vl", "violinsf", RUN, 19, .84, want=8, tj=.006); s.play("vl", "violinsf", up(T), 33, .84, want=8, tj=.006)
    s.play("fiddle", "fiddlef", RUN, 19, .84, want=8, tj=.006); s.play("fiddle", "fiddlef", up(T), 33, .8, want=8, tj=.006)
    s.play("horn", "hornloud", "D4:w | E4:w | F4:w | A4:w | G4:w | F4:w | E4:w | E4:h. r:q | ", 19, .82, want=8); s.play("bone", "bone", "Bb2:w | C3:w | D3:w | F3:w | D3:w | Bb2:w | A2:w | A2:h. r:q | ", 19, .82, want=8)
    # the low place: only drums, basses and a horn call and its answer; then up again. Mine
    s.play("bone", "bone", "D3:q D3:e D3:e F3:q E3:q | D3:h. r:q | G3:q G3:e G3:e Bb3:q A3:q | G3:h. r:q | ", 27, .84, want=4, tj=.005); s.play("horn", "hornloud", "r:w | A3:q A3:e A3:e D4:h | r:w | D4:q D4:e D4:e G4:h | Bb3:h D4:h | A3:h C#4:q E4:q | ", 27, .84, want=6, tj=.005)
    s.play("horn", "hornloud", "D4:q F4:q Bb4:h | A4:q G4:q D4:h | E4:h D4:h | C#4:h. r:q | ", 41, .86, want=4); s.play("vl", "violinsf", "D5:q F5:q Bb5:h | A5:q G5:q D5:h | E5:h D5:h | C#5:h E5:h | ", 41, .84, want=4); s.play("bone", "bone", "Bb2:w | G2:w | A2:w | A2:h. r:q | ", 41, .84)
    pad(s, CH, lifts(P, 44, dict(rise=.74, a=.76, a2=.78, b=.8, low=.74, a3=.82, a4=.82)), [("pad", "violas", 52, 63, "third"), ("pad", "violas", 57, 69, "any")])
    for b in range(1, 45):
        c = CH[b - 1]; q = part_of(b, P); t = (b - 1) * 4; r = c["bass"] - 12; r -= 12 if r > 45 else 0; f = c["root"] - 12
        while f > 55: f -= 12
        full = q in ("b", "a3", "a4"); lv = .02 if full else 0
        if q != "rise":
            for h in (0, 2):
                for n in [f, f + 7] + ([f + 12] if full else []): s.note("bow", "cellosf" if n < 60 else "violas", t + h, 1.7, n, .8 + lv, .008, (.05, .3), .02)
            for at, d, v in ((0, .9, .84), (1.5, .45, .76), (2, .9, .82), (3.5, .45, .76)): s.note("bass", "bass", t + at, d, r, v, .005); s.note("bass", "bassbow", t + at, d, r, v - .08, .005)
        else: s.note("bow", "cellotrem", t, 4, f, .76 + .06 * b, .01, (0, .5)); s.note("bow", "cellotrem", t, 4, f + 7, .72 + .06 * b, .01, (0, .5)); s.note("bass", "bassbow", t, 4, r, .8)
        # drums
        if q == "rise":
            for j in range(16):
                k = (b - 1) * 16 + j
                if b == 1 and j % 2: continue
                s.hit("tom", "tomlo", t + j * .25, .58 + .0095 * k); s.hit("tomh", "tenor", t + j * .25, .52 + .0095 * k)
            for h in ((0, 2) if b == 1 else (0, 1, 2, 3)): s.hit("war", "war", t + h, .74 + .04 * b)
            if b == 2: s.hit("cym", "cymroll", t + 4 - 2.0 / s.beat, .84, cut=2.5)
            continue
        last4 = b in (6, 10, 14, 18, 22, 26, 32, 36, 40, 44)
        for at, v in ((0, .88), (1.5, .76), (2, .84)) + (((1, .74), (3, .78)) if q in ("b", "a3") else ()): s.hit("war", "war", t + at, v + lv)
        s.hit("war", "bdrumhard", t, .78, cut=1.4)
        for at, v in ((.75, .7), (1.25, .7), (2.75, .74), (3, .8), (3.5, .78)): s.hit("tom", "tomlo", t + at, v + lv)
        if q != "low":
            for at in (1, 3): s.hit("shield", "rim", t + at, .82); s.hit("shield", "block", t + at, .66, rate_=.55)
        if q in ("a2", "b", "a3", "a4", "low"):
            for j in range(16): s.hit("frame", "framehard" if j % 4 == 0 else "framemute" if j % 2 else "hand", t + j * .25, .76 if j % 4 == 0 else .62 + .05 * (j % 4 == 2))
        if last4:
            for j in range(8): s.hit("tomh" if j < 4 else "tom", "tomhi" if j < 4 else "tomlo", t + 2 + j * .25, .74 + .018 * j)
        if b in (3, 11, 19, 33, 41): s.hit("cym", "cymhit", t, .78, cut=3.5)
        if b in (32, 26): s.hit("cym", "cymroll", t + 4 - 2.0 / s.beat, .82, cut=2.5)
    s.mix(hall=1.8, dark=4200, loud=-16.5, glue=2.6, top=-2.2)
    return s


# ---------------------------------------------------------------- out

def main():
    A = sys.argv[1:]; wav = "wav" in A; A = [a for a in A if a not in ("wav", "index")]; os.makedirs(os.path.join(WORK, "songs"), exist_ok=True)
    for name in A or ([] if "index" in sys.argv else SONGS):
        f, words, old = SONGS[name]; s = f(); x = s.out; file = "song_" + name.replace("@", "_") + ".ogg"
        save_song(os.path.join(OUT, file), x)
        if wav: sf.write(os.path.join(WORK, "songs", name.replace("@", "_") + ".wav"), x, SR, subtype="PCM_16")
        F = facts(x); print("   ", F, "%.1f MB" % (os.path.getsize(os.path.join(OUT, file)) / 1e6))
    if not A: index()


LOUD = {"day": -24.4, "day@birch": -24.4, "dusk": -25, "night": -25.5, "sea": -23, "sea@voyage": -22.5, "village": -24, "title": -22.5, "mountain": -23.5, "cave": -28, "deep": -23, "fight": -20}    # what the old ones measured (the sea and the title were loud, the cave faint); the fight over them all: mine


def index():
    """The songs in the new set's list, each turned to the loudness it should have among the others."""
    p = os.path.join(OUT, "index.json"); I = json.load(open(p, encoding="utf-8")); I["music"] = {}
    for name, (f, words, old) in SONGS.items():
        file = "song_" + name.replace("@", "_") + ".ogg"
        if not os.path.exists(os.path.join(OUT, file)): continue
        x = sf.read(os.path.join(OUT, file), always_2d=True)[0]; I["music"][name] = {"f": file, "name": words, "g": round(float(lin(LOUD[name] - db(np.sqrt((weighted(x.mean(1)) ** 2).mean())))), 3)}
    json.dump(I, open(p, "w", encoding="utf-8", newline="\n"), ensure_ascii=False, indent=1)


def save_song(path, x):
    """An ogg whose last sample leads into its first."""
    tmp = os.path.join(WORK, "songs", os.path.basename(path) + ".wav"); sf.write(tmp, x, SR, subtype="PCM_24")
    import subprocess; subprocess.run([FF, "-v", "error", "-y", "-i", tmp, "-c:a", "libvorbis", "-q:a", "5", path], check=True); os.remove(tmp)


if __name__ == "__main__": main()

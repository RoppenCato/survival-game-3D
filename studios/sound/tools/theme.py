"""The title's theme anew ("Skargard" in the hall), calmer: Robin wants the music more ambient (2026-12-28): the hummed tune note for note, a new arrangement of Doug, SD's, played by the band in band.py, with its
strings, its voices and its bowed lead given to the song model in soundbox (cover.py says how) to be played by a hall full of people.

    python theme.py stems            writes the groups to studios/sound/work/theme/hall/_<group>.wav (each with its own end before it and its beginning after it)
    python theme.py mix hall         our own groups and the chosen answers together -> game/sounds/new/song_title_hall.ogg
    python theme.py mix band         the same with nobody but our own players -> game/sounds/new/song_title_band.ogg
    python theme.py look strings1    an answer measured against the group it was made from
Nothing here plays anything."""
import sys
import songs
from band import *

BPM, BARS, ROUND = 66, 44, 8
PLAN = "in 4 t 8 air 4 t2 8 mid 8 air2 4 last 8"
CHORDS = "G5 G5 Em7 G  G Em7 C G Em C Dm7 F  Cadd9 G Cadd9 Dsus  G Em7 C G Em C Dm7 F  Em C G F Em C F Dsus  Cadd9 G/B Am7 Dsus  G Em7 C G Em C Dm7 G"
T = "G4:q B4:q D5:h | E5:q D5:q B4:h | A4:q B4:q G4:q E4:q | D4:w | G4:q B4:q D5:h | E5:q D5:q G5:h | F5:q E5:q D5:q B4:q | G4:w | "
MID = "B4:h. G4:q | C5:h E5:h | D5:q. C5:e B4:h | A4:h C5:h | B4:h. G4:q | E5:h G5:h | F5:q. E5:e D5:q C5:q | D5:w | "
HUM = up(T, -1).replace("D3", "D4").replace("E3", "E4")
R = "r:w | "


class Breath(Song):
    """People do not count: a phrase of four bars leans forward to its middle and takes its time at its end, a tenth of a second at the most, and all of them together."""
    lean = 0.10

    def w(s, t):
        p = 4 * s.per; u = (t % p) / p; return t + s.lean / s.beat * (-np.sin(2 * np.pi * u) * .62 - np.sin(4 * np.pi * u) * .16)

    def note(s, part, inst, at, long, n, *a, **k):
        if n is None: return
        long = Song.held(s, part, at, long); x = s.w(at); Song.note(s, part, inst, x, s.w(at + long) - x, n, *a, **k)

    def held(s, part, at, long): return long
    def hit(s, part, what, at, *a, **k): Song.hit(s, part, what, s.w(at), *a, **k)


def arrange():
    songs.scale("G A B C D E F"); s = Breath("hall", BPM, BARS, seed=171); s.plan = PLAN; CH = songs.chords(CHORDS); part = lambda b: songs.part_of(b, PLAN)
    # who sits where: (loudness, from left to right, how much hall)
    s.part("flute", 0, -.08, -7); s.part("fiddle", -2.5, .14, -7); s.part("clar", -4, .22, -7); s.part("harp", -4.5, -.32, -8); s.part("bells", -10, .35, -4); s.part("bass", -7, 0, -14); s.part("drum", -3, 0, -7); s.part("cym", -17, 0, -6)
    s.part("strings", -3, 0, -7); s.part("voices", -5, 0, -5); s.part("horn", -5, .3, -4)
    P = lambda p, i, t, b, v, **k: s.play(p, i, t, b, v, **k)
    # the horn far out says the tune's first three notes; the flute has not heard it yet
    P("horn", "horn", "r:h G3:q B3:q | D4:w | r:h G3:q B3:q | D4:w | ", 1, .66)
    # first time: the flute, nearly alone
    P("flute", "flute", T, 5, .78, want=8, tj=.014); P("clar", "clarinet", R * 3 + "D4:h. r:q | " + R * 3 + "F4:h. r:q | ", 5, .68)
    # nobody plays the tune: voices, and the hall
    P("voices", "violins", "E5:w | D5:w | E5:w | D5:w | ", 13, .76, want=4); P("voices", "violas", "G4:w | G4:w | G4:w | G4:h A4:h | ", 13, .74, want=4); P("bells", "glock", "r:h. G5:q | D6:h. r:q | r:h. G5:q | A5:h. r:q | ", 13, .64)
    # second: the bowed one, low and near, the voices under it; the flute answers where it rests
    P("fiddle", "fiddle", T, 17, .78, want=8, tj=.014); P("voices", "violas", "D4:w | E4:w | E4:w | D4:w | B3:h D4:h | E4:h C4:h | A3:w | C4:w | ", 17, .72, want=8)
    P("flute", "flute", R * 3 + "B4:h D5:h | " + R * 3 + "A4:q C5:h. | ", 17, .68, want=8)
    # the middle: the strings take over, voices behind them, the horn beneath; it opens, it does not storm
    P("strings", "violins", MID, 25, .8, want=8); P("strings", "violas", "G4:w | G4:w | G4:h D4:h | F4:w | G4:w | C5:h G4:h | A4:h A4:h | A4:w | ", 25, .72, want=8)
    P("voices", "violas", "E4:w | E4:w | D4:w | C4:w | E4:w | G4:w | A4:w | G4:h A4:h | ", 25, .74, want=8); P("voices", "violins", R * 4 + "B4:w | C5:w | C5:w | D5:w | ", 25, .74, want=8)
    P("horn", "horn", "E4:w | E4:w | D4:w | F4:w | E4:w | G4:h E4:h | C4:h F4:h | D4:w | ", 25, .72, want=8)
    # again only voices and the hall
    P("voices", "violins", "E5:w | D5:w | C5:w | D5:w | ", 33, .74, want=4); P("voices", "violas", "G4:w | G4:w | E4:w | G4:h A4:h | ", 33, .72, want=4); P("horn", "horn", "r:w | G3:h B3:h | C4:w | D4:w | ", 33, .66)
    # last: the flute has it back; the voices hum it with him, the bowed one answers
    P("flute", "flute", T, 37, .78, want=8, tj=.014); P("voices", "violas", HUM, 37, .72, want=8); P("fiddle", "fiddle", R * 3 + "B4:h D5:h | " + R * 4, 37, .68)
    v = songs.lifts(PLAN, BARS, dict(t=.7, air=.72, t2=.73, mid=.78, air2=.74, last=.72, **{"in": .7}))
    songs.pad(s, CH, v, [("strings", "cellos", 41, 53, "bass"), ("strings", "cellos", 50, 60, "fifth"), ("strings", "violas", 53, 65, "any"), ("strings", "violins", 57, 69, "any")], most=7.5, swell=(.45, .5))
    for b in range(1, BARS + 1):
        c = CH[b - 1]; q = part(b); n0, n1, n2 = c["notes"][:3]; t = (b - 1) * 4
        if n0 > 65: n0, n1, n2 = n0 - 12, n1 - 12, n2 - 12
        f = {"in": [n0 - 12, None, n2 - 12, None], "air": [n0 - 12, n2 - 12, n0, None], "air2": [n0 - 12, n2 - 12, n0, None]}.get(q, [n0 - 12, n2 - 12, n0, n2] if b % 2 else [n0 - 12, n2 - 12, n0 + 12, None])      # one note a beat, and he lets some go by
        if q == "mid": f = [n0 - 12, n2 - 12, n0, n1]
        if b == BARS: f = [n0 - 12, n2 - 12, n0, None]
        songs.figure(s, "harp", "harp", b, f, 1, .74, ring=3.8)
        if q in ("t", "t2", "mid", "last") and (q != "t" or b % 2): s.note("bass", "bassbow" if q == "mid" else "bass", t, 3.8, c["bass"] - 12 - (12 if c["bass"] > 57 else 0), .74)
        if q in ("t2", "mid", "last") and b % 2: s.hit("drum", "bdrumsoft", t, .74 if q != "mid" else .8)      # a slow heart, felt more than heard
        if b == 24: s.hit("cym", "cymroll", t + 4 - 2.0 / s.beat, .7, cut=2.6)
    return s


HALL = os.path.join(WORK, "theme", "hall")


def vowel(x, hills):
    """A bowed line given the hollow of a mouth, so that the model hears people in it: hills of (Hz, dB, octaves wide)."""
    return circ(x, lambda w: lin(-14 + sum(g * np.exp(-.5 * (np.log2(np.maximum(w, 1) / f) / k) ** 2) for f, g, k in hills)))


def stems():
    """Every group by itself, dry, as it was played; and those for the model in a little hall, with eight beats of the song's end before and of its beginning after."""
    os.makedirs(HALL, exist_ok=True); s = arrange()
    for p, x in s.parts.items(): np.save(os.path.join(HALL, p + ".npy"), x.astype(np.float32))
    k = int(round(ROUND * 60 / BPM * SR)); ir = room(2.0, 3800, .02)
    for p in ("strings", "voices", "fiddle"):
        x = s.parts[p]
        if p == "voices": x = vowel(x, [(300, 12, .5), (850, 15, .35), (1350, 13, .3), (2900, 9, .3)])
        x = x + circ_conv(x, ir) * lin(-8); x = x * lin(-20 - float(db(np.sqrt((weighted(x.mean(1)) ** 2).mean())))); x = tops(x, -1.5)
        write(os.path.join(HALL, "_" + p + ".wav"), np.concatenate([x[-k:], x, x[:k]]), SR)


def answer(name, wide=.55):
    """What the model played, laid in step with our own group and made a circle: where it comes round again its own playing-on is blended into its beginning."""
    n = int(round(BARS * 4 * 60 / BPM * SR)); k = int(round(ROUND * 60 / BPM * SR)); src = read(os.path.join(HALL, "_%s.wav" % re.sub(r"\d+$", "", name)), mono=False); x = read(os.path.join(HALL, name + ".wav"), mono=False)
    late = lag(src, x); x = np.roll(x, -late, 0); x = np.concatenate([x, np.zeros((max(0, 2 * k + n - len(x)), 2))]); c = int(1.6 * SR); u = np.linspace(0, np.pi / 2, c)[:, None]
    y = x[k:k + n].copy(); y[:c] = y[:c] * np.sin(u) + x[k + n:k + n + c] * np.cos(u); m = y.mean(1, keepdims=True); y = m + (y - m) * wide
    # it keeps to our dynamics half the way: what it sank to nothing comes up again, what it shouted comes down
    e = lambda q: np.maximum(circ_soft(weighted(q.mean(1)) ** 2, 1.2), 1e-9); A, B = db(e(src[k:k + n])) / 2, db(e(y)) / 2; g = A - B; g = np.clip(g - np.median(g), -8, 8) * .5
    y = y * lin(g)[:, None]; return y * lin(-20 - float(db(np.sqrt((weighted(y.mean(1)) ** 2).mean())))), late / SR * 1000


def circ_soft(x, sec):
    k = int(sec * SR / 2); c = np.cumsum(np.concatenate([[0], x[-k:], x, x[:k]])); return (c[2 * k:2 * k + len(x)] - c[:len(x)]) / (2 * k)


def lag(a, b):
    """How many samples b comes after a, by how their loudness rises and falls (within 0.15 s)."""
    f = lambda x: np.maximum(0, np.diff(db(frames(highpass(x.mean(1), 300), .02, .002) + 1e-4))); A, B = f(a), f(b); n = min(len(A), len(B)); A, B = A[:n] - A[:n].mean(), B[:n] - B[:n].mean()
    C = np.fft.irfft(np.fft.rfft(B, 2 * n) * np.conj(np.fft.rfft(A, 2 * n)), 2 * n); j = np.arange(-75, 76); return int(j[C[j].argmax()] * .002 * SR)


def mix(plan, out=None, loud=-20.5):
    """plan: {what: (loudness, hall or None, from left to right)}; a name with a number is the model's, else our own group."""
    s = Breath("hall", BPM, BARS); s.plan = PLAN; how = arrange_chairs()
    for name, v in plan.items():
        g, room_, pan = (list(v) + [None, None])[:3]; base = re.sub(r"\d+$", "", name); d = how[base]
        if name[-1].isdigit(): x, late = answer(name); print("   %s came %.0f ms late" % (name, late))
        else: x = np.load(os.path.join(HALL, name + ".npy")).astype(np.float64)
        e = frames(weighted(x.mean(1)), .4, .1); x = x * lin(-20 - float(db(np.sqrt((e[e > e.max() * .05] ** 2).mean()))))      # as loud while it plays, however seldom it does
        s.part(name, g, d["pan"] if pan is None else pan, d["room"] if room_ is None else room_, wide=1 if name[-1].isdigit() else .5); s.parts[name][:] = x
    s.mix(hall=2.8, dark=3800, loud=loud); return s


# who is heard how loud; a name with a number is the model's answer
OURS = dict(flute=(0,), clar=(-6,), harp=(-5.5,), bells=(-14,), bass=(-9,), drum=(-13,), cym=(-22,), horn=(-8,))
MIX = dict(hall=dict(OURS, strings3=(-5,), voices1=(-5.5,), fiddle2=(-1.5,)), band=dict(OURS, strings=(-5,), voices=(-6.5,), fiddle=(-1.5,)))


def arrange_chairs():
    """The chairs as arrange() sets them, without a note played."""
    keep, Song.note, h, Song.hit = Song.note, (lambda *a, **k: None), Song.hit, (lambda *a, **k: None)
    try: return arrange().how
    finally: Song.note, Song.hit = keep, h


def look(names):
    """Each answer against the group it was made from: how late, the same notes, whether its tune stands out (first: as our own group has it), how steady in pitch, how clearly it begins, thin places, balance."""
    import cover, song_check
    V = dict(strings=[(25, MID)], voices=[(37, HUM)], fiddle=[(17, T)]); n = int(round(BARS * 4 * 60 / BPM * SR)); k = int(round(ROUND * 60 / BPM * SR))
    for name in names:
        base = re.sub(r"\d+$", "", name); y = answer(name, 1)[0] if name[-1].isdigit() else read(os.path.join(HALL, "_%s.wav" % base), mono=False)[k:k + n]; S = read(os.path.join(HALL, "_%s.wav" % base), mono=False)[k:k + n]
        A, B = song_check.chroma(S, BPM, BARS), song_check.chroma(y, BPM, BARS); on = np.repeat(np.sqrt((S.mean(1)[:len(S) // (BARS * 4) * BARS * 4].reshape(BARS * 4, -1) ** 2).mean(1)) > .01, 1); c = (A * B).sum(1)[on].mean()
        t, off, un = cover.tune(y, "hall", V[base]); F = facts(y); m = y.mean(1); hi = db(np.sqrt((highpass(m, 6000) ** 2).mean()) / np.sqrt((m ** 2).mean()))
        print("%-10s late %+.0f ms same %.2f tune %s off %+.0f+-%.0f c starts %.1f thin %.1f crest %.1f wide %.2f air %.0f bands %s" % (name, answer(name)[1] if name[-1].isdigit() else 0, c, " ".join("%.2f" % v for v in t), off, un, cover.attack(y), F["quietest"], F["crest"], F["wide"], hi, F["bands"]), flush=True)


if __name__ == "__main__":
    if sys.argv[1] == "stems": stems()
    elif sys.argv[1] == "mix":
        s = mix(MIX[sys.argv[2]]); f = os.path.join(GAME, "new", "song_title_%s.ogg" % sys.argv[2]); write(f, s.out, SR, 5); x = s.out; F = facts(x); k = 4 * int(60 / BPM * SR)
        W = lambda a, b: float(db(np.sqrt((weighted(x[int((a - 1) * 4 * 60 / BPM * SR):int((b - 1) * 4 * 60 / BPM * SR)].mean(1)) ** 2).mean())))
        print(sys.argv[2], F, "%.1f s, %.1f MB" % (len(x) / SR, os.path.getsize(f) / 1e6)); print("   verse by verse:", " ".join("%s %.1f" % (q, W(a, b)) for q, a, b in (("in", 1, 5), ("t", 5, 13), ("air", 13, 17), ("t2", 17, 25), ("mid", 25, 33), ("air2", 33, 37), ("last", 37, 45))))
    elif sys.argv[1] == "look": look(sys.argv[2:])

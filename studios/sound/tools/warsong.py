"""The raid's music (2026-12-29), Doug, SD's. Robin: "We need to make epic raiding music with the new tools. Something with drums that gets you worked up and excited."
Three answers, each one pulse and one key from the first sight of the shore to the way home: ten layers of one round of about two minutes that go round in step (Snd.raid brings them in and out), and two endings that begin on a bar.
    a  "The storm"    132 beats a minute, on D: war drums at a gallop, shields on the beat, men who sing in one voice
    b  "The oars"     108, every beat in three, on A: a rower's swing, one man calls and all answer
    c  "The wolves"   76 with quick hands over it, on D with the low second: slow great blows, a growl of voices, one woman far off
Drums, horns and bows are recordings (VSCO 2 CE, VCSL: CC0), the shouts are recorded men (CREDITS.md), the singing is reckoned (choir.py). Nothing of the film trailer: no brass walls, no risers, no cymbals, no chords that march; a drone, open fifths, one tune at a time.

    python warsong.py make a          the layers and the endings -> work/theme/raid_a/
    python warsong.py game a          that one into the game: game/sounds/new/raid_<layer>.ogg and its place in index.json
    python warsong.py listen a b c    a whole raid in three minutes, as the game would play it -> studios/sound/listen/ (mp3, to be opened with a double click)
    python warsong.py look a          measured
Nothing here plays anything."""
import json, sys
from band import *
from choir import sing
import raid as R

LEN.update({"t": 1 / 3, "k": 2 / 3})      # a third of a beat, and two
KIT["fspic"] = dict(d=V + "Strings/Solo Violin/spic", rel=.25, lo=120, ring=1, take="_v2_")
LAYERS = ("drone", "heart", "war", "run", "thunder", "shout", "harpa", "lur", "men", "shields")
# how loud each layer is within the whole (its loudest four seconds, dB)
LEVEL = dict(drone=-28, heart=-24.5, war=-18.5, run=-24.5, thunder=-18, shout=-20, harpa=-20, lur=-19.5, men=-18, shields=-25)
LISTEN = os.path.join(STUDIO, "listen")


# ---------------------------------------------------------------- the drums: never one man, always a company

def company(parts, players, scatter, seed, many=7, sec=1.1, dull=None):
    """A stroke of several men on several skins, seven times differently. parts: (skin, rate, dB, seconds until it has died 20 dB, lowest Hz)."""
    r = np.random.default_rng(seed); out = []
    for i in range(many):
        y = np.zeros((int(sec * SR), 2))
        for p in range(players):
            what, q, g, die, lo = parts[p % len(parts)]; L = skin(what); x = _rated(what, int(r.integers(len(L))), round(q * r.uniform(.96, 1.05), 3)) if True else L[0]
            t = np.arange(len(x)) / SR; x = x * (10 ** (-t / die))[:, None]; x = highpass_(x, lo) if lo else x
            a = 0 if p == 0 else int(abs(r.normal(0, scatter)) * SR); m = min(len(x), len(y) - a); pan = (np.clip(r.normal(0, .45), -.8, .8) + 1) * np.pi / 4
            y[a:a + m] += x[:m].mean(1, keepdims=True) * np.array([np.cos(pan), np.sin(pan)]) * 1.41 * lin(g - r.uniform(0, 2.5) * (p > 0)) * .6 + x[:m] * lin(g) * .4
        y = fade(y, .0005, .12); out.append(y * lin(-20 - float(db(frames(weighted(y.mean(1)), .05, .01).max()))))
    return out


def highpass_(x, f): return np.stack([highpass(x[:, i], f) for i in (0, 1)], 1)
def _rated(what, i, r): from band import _rated as g; return g(what, i, r)


@lru_cache(None)
def kind(name):
    K = dict(
        # the great skins: a bottom that is felt, a wooden knock over it, gone before the next
        great=lambda: company((("war", .74, 0, .30, 0), ("bdrumhard", 1.32, -3, .42, 0), ("framehard", .72, -3, .34, 0), ("tomlo", .72, -4, .3, 0), ("warstick", .9, -5, .22, 0), ("tenor", .72, -9, .2, 150), ("rim", .8, -21, .12, 900)), 9, .007, 1),
        # felt more than heard, and near nobody
        heart=lambda: company((("warhandp", .72, 0, .5, 0), ("bdrumsoft", 1.2, -2, .6, 0), ("frame", .66, -6, .5, 0)), 3, .006, 2, sec=1.6),
        mid=lambda: company((("warhand", 1.0, 0, .2, 0), ("war", 1.08, -2, .18, 0), ("tomhi", .92, -4, .2, 0), ("framemute", 1.1, -4, .2, 0), ("tenor", .92, -9, .15, 150)), 6, .006, 3, sec=.7),
        soft=lambda: company((("warhandp", 1.1, 0, .22, 0), ("framemute", .95, -3, .2, 0), ("warhand", 1.15, -8, .15, 0)), 3, .005, 4, sec=.6),
        stick=lambda: company((("framesmute", 1.05, 0, .14, 90), ("warstick", 1.45, -2, .12, 110), ("tenor", 1.25, -5, .12, 200), ("frames", 1.12, -7, .16, 90), ("rim", 1.0, -17, .08, 1200)), 5, .004, 5, sec=.5),
        hand=lambda: company((("framesmute", .9, 0, .14, 80), ("frames", .95, -8, .2, 80), ("hand", 1.1, -12, .1, 150)), 2, .003, 6, sec=.5),
        low=lambda: company((("bdrumhard", 1.05, 0, .7, 0), ("war", .55, 0, .45, 0), ("framehard", .55, -3, .5, 0), ("tomlo", .55, -3, .45, 0), ("warstick", .7, -4, .3, 0), ("tenor", .6, -8, .25, 120)), 12, .011, 7, sec=1.8),
        shield=lambda: shield_(), hey=lambda: gang("hey"), hu=lambda: gang("hu"), ho=lambda: gang("ho"))
    return K[name]()


def shield_():
    """Axe shafts and sword hilts on shields, a dozen men."""
    out = []
    for i in range(7):
        r = np.random.default_rng(90 + i); y = np.zeros((int(.6 * SR), 2))
        for k in range(11):
            x = R.strike(rate_(R.ref("impactPlank_medium_00%d.ogg" % int(r.integers(0, 5)), -16), r.uniform(.62, .98)), .07); x = x[:int(.5 * SR)]; a = int(abs(r.normal(0, .011)) * SR); m = min(len(x), len(y) - a); pan = (r.uniform(-.85, .85) + 1) * np.pi / 4; y[a:a + m] += x[:m, None] * np.array([np.cos(pan), np.sin(pan)]) * lin(-r.uniform(0, 6))
        out.append(fade(highpass_(y, 260), .0005, .1) * lin(-20 - float(db(frames(weighted(y.mean(1)), .05, .01).max()))))
    return out


def rate_(x, q): return R.rate(x, q)


def gang(what):
    """Men who shout one syllable together: the recorded men of the raid, cut short and laid on one moment, each bigger or smaller than he was."""
    N = dict(hey=("1yell2", "1yell8", "1yell7", "1yell1", "3yell4", "1yell9", "1yell6", "3yell3", "2yell1", "1yell15"), ho=("1yell16", "3yell3", "yell6", "3yell5", "yell3", "1yell10", "2yell9", "yell12"), hu=("3grunt4", "3grunt5", "3grunt1", "3yell3", "1yell16", "3grunt6"))[what]
    q0, q1, sec, men = dict(hey=(.74, .98, .34, 15), ho=(.72, .98, .5, 13), hu=(.7, .95, .24, 12))[what]; out = []
    for i in range(6):
        r = np.random.default_rng(300 + i + 40 * len(what) + ord(what[1])); y = np.zeros((int((sec + .25) * SR), 2))
        for k in range(men):
            x = R.man_(N[(i * 3 + k) % len(N)], r.uniform(q0, q1), body=3); e = frames(weighted(x), .02, .002); b = int(np.argmax(e > e.max() * .6) * .002 * SR); lead = int(BUILT * SR); x = np.concatenate([np.zeros(max(0, lead - b)), x[max(0, b - lead):]])
            x = x[:lead + int(sec * r.uniform(.8, 1.1) * SR)]; x = fade(x, .012, .11); x = x / (np.sqrt((x ** 2).mean()) + 1e-9) * .1; a = int(np.clip(r.normal(.018, .016), 0, .06) * SR); m = min(len(x), len(y) - a); pan = (r.uniform(-.9, .9) + 1) * np.pi / 4; y[a:a + m] += x[:m, None] * np.array([np.cos(pan), np.sin(pan)]) * lin(-r.uniform(0, 5))
        out.append(fade(y, .004, .1) * lin(-20 - float(db(frames(weighted(y.mean(1)), .05, .01).max()))))
    return out


BUILT = .07      # so far into its file a shout is laid
LEAD = dict(hey=.09, ho=.09, hu=.085)      # and so far into it the ear says "now": a shout swells, a drum does not
HARD = {"X": .92, "x": .78, "o": .62, "-": .7}


class War(Song):
    """Song with companies of drummers. at in beats; steps written as strings, one sign a step: X hard, x, - , o hardly, . nothing."""

    def blow(s, part, what, at, v=.8, tj=.0035):
        L = kind(what); i = int(s.r.integers(len(L))); i = (i + 1) % len(L) if s.last.get(what) == i else i; s.last[what] = i; x = L[i]
        if v < .72: x = softer(what, i, round(v, 1))
        s._add(s.parts[part], x * lin((v - .8) * 30 + s.r.normal(0, .5)), at * s.beat - LEAD.get(what, 0) + s.r.normal(0, tj))

    def steps(s, part, what, bar, text, v=0.0, per=None):
        """A bar of steps, or several bars parted by a stroke; per: how many steps a beat has."""
        for k, b in enumerate(text.split("|")):
            b = b.strip(); n = len(b) / s.per
            for i, c in enumerate(b):
                if c != ".": s.blow(part, what, (bar - 1 + k) * s.per + i / n, HARD[c] + v)

    def roll(s, part, what, at, beats_, a, b, per=4):
        """Strokes that grow from a to b until the moment at + beats_."""
        n = int(round(beats_ * per))
        for i in range(n): s.blow(part, what, at + i / per, a + (b - a) * (i / n) ** 1.3)

    def harpa(s, part, text, bar, v=.8, drone="D3", low=None, accents=(0, 1.5, 3)):
        """The bowed harp with horsehair strings: every stroke of the bow takes the drone with it. A long note is bowed anew each beat and a half."""
        for t, d, n in line(text):
            if n is None: continue
            k = max(1, int(np.ceil(d / 1.5 - 1e-6)))
            for j in range(k):
                a = (bar - 1) * s.per + t + d * j / k; l = d / k; on = min(abs(a % s.per - q) for q in accents) < .05; u = v + (.09 if on else 0) - (.04 if j else 0)
                s.note(part, "fiddlef", a, l * .86, n, u, .006, (.45, .2), .0); s.note(part, "fspic", a, l, n, u, .005)
                if drone: s.note(part, "fiddlef", a, l * .8, midi(drone), u - .24, .006, (.5, .15), .0)
                if low and (on or l > .9): s.note(part, "cellosf", a, l * .7, midi(low), u - .24, .006, (.5, .15), .0)

    def horns(s, part, text, bar, v=.8, two=None):
        """The lur: a bronze horn as tall as a man, between a horn and a trombone; two of them blow side by side."""
        s.play(part, "bone", text, bar, v, tj=.012, shape=(.35, .5)); s.play(part, "hornloud", text, bar, v - .03, tj=.012, shape=(.35, .5))
        if two: s.play(part, "bone", two, bar, v - .08, tj=.02, shape=(.35, .5)); s.play(part, "horn", two, bar, v - .06, tj=.02, shape=(.35, .5))


@lru_cache(None)
def softer(what, i, v):
    from band import _softer
    return _softer(kind(what)[i], v)


def new(name, bpm, bars, seed):
    s = War(name, bpm, bars, seed=seed); s.last = {}; s.sung = []; s.plan = "all %d" % bars
    for p, hall in (("drone", -8), ("heart", -9), ("war", -13), ("run", -14), ("thunder", -11), ("shout", -9), ("harpa", -10), ("lur", -4), ("men", -7), ("shields", -11)): s.part(p, 0, 0, hall, wide=1 if p in ("war", "run", "thunder", "shout", "shields") else .6)
    return s


# ================================================================ a: the storm

MEN_A = ("D3:q. D3:e F3:q G3:q | A3:h. G3:q | F3:q. E3:e D3:q C3:q | D3:h. r:q | D3:q. D3:e F3:q G3:q | A3:h C4:h | A3:q. G3:e F3:q E3:q | D3:h. r:q | ",
         "A3:q. A3:e C4:q A3:q | D4:h. C4:q | A3:q. G3:e F3:q G3:q | A3:h. r:q | F3:q. F3:e G3:q A3:q | C4:h A3:h | G3:q. F3:e E3:q C3:q | D3:h. r:q | ")
HARPA_A = ("D4:e D4:e F4:e D4:e G4:e F4:e D4:e C4:e | D4:e D4:e F4:e D4:e A4:q G4:e F4:e | D4:e D4:e F4:e D4:e G4:e F4:e D4:e C4:e | A3:e C4:e D4:e E4:e D4:h | ",
           "A4:e A4:e C5:e A4:e G4:e A4:e F4:e G4:e | A4:e G4:e F4:e D4:e F4:q G4:e E4:e | D4:e D4:e F4:e D4:e G4:e F4:e D4:e C4:e | A3:e C4:e D4:e E4:e D4:h | ")
LUR_A = ("r:w | A3:e A3:e D4:h. | D4:h. r:q | r:w | r:w | A3:e A3:e D4:h. | E4:q D4:h r:q | r:w | ", "r:w | D3:e D3:e A3:h. | A3:h. r:q | r:w | r:w | D3:e D3:e A3:h. | A3:q A3:h r:q | r:w | ")


def storm():
    s = new("a", 132, 64, 501); B = range(1, 65)
    for b in B:      # what is there from the first: a low bow that changes hands, breath-long; the half tone leans on it now and then
        t = (b - 1) * 4
        if b % 2: s.note("drone", "bassbow", t, 8.6, midi("D2"), .84, shape=(.45, .5)); s.note("drone", "cellos", t + 2, 8.4, midi("A2" if b % 8 != 7 else "Bb2"), .7, shape=(.6, .5), quick=False)
        if b % 4 == 1: s.note("drone", "fiddle", t, 8.0, midi("D3"), .66, shape=(.7, .6), quick=False)
        if b % 16 == 9: s.note("drone", "bonesoft", t, 11.0, midi("D2"), .7, shape=(.7, .5))
        # a heart that goes at half the pace
        s.steps("heart", "heart", b, "X.......o......." if b % 2 else "X.....o.o.....o.")
        s.steps("heart", "hand", b, ("....o.....o.....", "....o.....o..o..", "....o.....o.....", "..o.o...o.o.o.oo")[(b - 1) % 4])
    P1 = "X.....x.X..x..x.|X.....x.X.x.X.x."; P2 = "X..X..x.X...X.x.|X..X..x.X.X.XxXx"; P3 = "X...x.X.X...x.X.|X...x.X.X.x.X.X."; G = "X.oxx.oxX.oxx.ox"; G2 = "X.oxx.oxX.oxx.xx"
    for k, b in enumerate(range(1, 65, 2)):
        sec = (b - 1) // 16; last = b % 16 == 15
        if 45 <= b <= 48:      # the drums step back for four bars: feet and voices, then all of them again
            s.steps("war", "great", b, "X.......X.......|X.......X......." if b == 45 else "X.......X.......|X.x.X.x.XxXxXXXX"); s.steps("war", "mid", b, "..x...x...x...x.|..x...x...x...x." if b == 45 else "..x...x...x...x.|x.x.x.x.xxxxXXXX"); continue
        s.steps("war", "great", b, (P1, P2, P1, P3)[sec] if not last else ("X.....x.X..x..x.|X.x.X.x.X.X.XXXX", "X..X..x.X...X.x.|XxXxXxXxX..X..X.", "", "X...x.X.X...x.X.|X.X.X.X.XxXxXXXX")[sec]); s.steps("war", "mid", b, (G + "|" + G2) if not last else (G + "|x.x.x.x.xxxxxxxx"))
        s.steps("war", "stick", b, "....x.......x...|....x.......x.x." if sec % 2 else "............x...|....x.......x...", -.06)
    for b in B:      # quick hands: sixteenths, their weight goes three and three and two
        s.steps("run", "stick", b, ("XooXooXoXooXooXo", "XooXooXoXooXoXox")[b % 2] if (b - 1) // 8 % 2 else ("XoxoXoxoXoxoXoxo", "XoxoXoxoXoxxXoxx")[b % 2], -.02); s.steps("run", "hand", b, "x.o.x.o.x.o.x.oo")
        if b % 8 == 0: s.roll("run", "stick", (b - 1) * 4 + 2, 2, .62, .95, 8)
    for b in B:      # everybody, on the great skins
        s.steps("thunder", "low", b, ("X.......X.......", "X.......X.....x.", "X.......X.......", "X.....X.X...X.X.")[(b - 1) % 4]); s.steps("thunder", "great", b, ("X.....X.X.....X.", "X.....X.X..X..X.", "X.....X.X.....X.", "X..X..X.X.X.X.X.")[(b - 1) % 4])
        if b % 8 == 0: s.roll("thunder", "mid", (b - 1) * 4 + 1, 3, .6, .98, 4); s.steps("thunder", "low", b, "............X.X.")
    for b in B:
        if 45 <= b <= 48: s.steps("shields", "shield", b, "X...X...X...X..." if b < 48 else "X...X...X.X.XXXX"); s.steps("shout", "hu", b, "X.......X......." if b < 47 else "X...X...X...X..."); s.steps("shout", "hey", b, "............X..." if b % 2 == 0 else "................"); continue
        s.steps("shields", "shield", b, "....X.......X..." if b % 4 else "....X.......X.X."); k = (b - 1) % 8
        s.steps("shout", "hey", b, {3: "............X.X.", 7: "....X.......X..."}.get(k, "................")); s.steps("shout", "hu", b, {0: "X...............", 1: "X...............", 4: "X...............", 5: "X......."}.get(k, "................"))
    for b, w in ((1, 0), (5, 1), (9, 0), (13, 1), (17, 1), (21, 0), (25, 1), (29, 0), (33, 0), (37, 1), (41, 0), (49, 1), (53, 0), (57, 1), (61, 0)): s.harpa("harpa", HARPA_A[w], b, .8, "D3", "D3" if b >= 17 else None)
    for b in (1, 9, 17, 25, 33, 49, 57): s.horns("lur", LUR_A[0], b, .8, LUR_A[1] if b % 16 == 1 else None)
    s.horns("lur", "D4:h. C4:q | D4:h. r:q | A3:h. C4:q | D4:h. r:q | ", 41, .78, "A3:h. G3:q | A3:h. r:q | D3:h. G3:q | A3:h. r:q | ")
    for b, w in ((1, 0), (9, 1), (17, 0), (25, 1), (33, 0), (49, 0), (57, 1)): s.sung.append((MEN_A[w], b, 0, 9, ("o", "a"))); s.sung.append((MEN_A[w], b, -12, 4, ("o", "o")))
    s.sung.append((MEN_A[1], 57, 7, 3, ("o", "a")))
    return s


def ends_a():
    """Won: a bar's roll, then the men's tune once more in long steps with every drum under it, and one stroke that is left to ring. Lost: one stroke, and what was a dance falls to pieces."""
    w = new("a_won", 132, 14, 77); w.roll("war", "mid", 0, 4, .55, .98, 4); w.roll("thunder", "great", 2, 2, .7, .98, 4); w.steps("war", "stick", 1, "........xxxxXXXX")
    for b in range(2, 8): w.steps("thunder", "low", b, "X.......X......."); w.steps("war", "great", b, "X...x.X.X...x.X."); w.steps("war", "mid", b, "X.oxx.oxX.oxx.xx"); w.steps("shields", "shield", b, "....X.......X..."); w.steps("run", "stick", b, "XoxoXoxoXoxoXoxo")
    w.steps("war", "great", 8, "X...X...XxXxXXXX"); w.steps("thunder", "low", 8, "X...X...X...X..."); w.steps("war", "mid", 8, "x.x.x.x.xxxxXXXX"); w.steps("thunder", "low", 9, "X..............."); w.steps("thunder", "great", 9, "X..............."); w.steps("shout", "ho", 9, "X..............."); w.steps("shields", "shield", 9, "X..............."); w.steps("shout", "hey", 8, "....X.......X...")
    M = "D3:h F3:q G3:q | A3:h. A3:q | C4:h A3:h | D4:h. C4:q | A3:h G3:h | F3:q G3:q E3:h | r:w | D4:w | D4:h. r:q | "; w.sung += [(M, 2, 0, 9, ("o", "a")), (M, 2, -12, 5, ("o", "a")), ("D3:h F3:q G3:q | A3:h. A3:q | C4:h A3:h | A3:h. A3:q | A3:h G3:h | F3:q G3:q E3:h | r:w | A3:w | A3:h. r:q | ", 2, 0, 4, ("o", "a"))]
    w.horns("lur", "r:w | r:h A3:e A3:e D4:q | D4:h. r:q | r:h A3:e A3:e D4:q | D4:h E4:h | D4:h r:h | A3:q A3:q D4:q D4:q | A4:w | A4:h. r:q | ", 2, .84, "r:w | r:h D3:e D3:e A3:q | A3:h. r:q | r:h D3:e D3:e A3:q | A3:h A3:h | A3:h r:h | D3:q D3:q A3:q A3:q | D4:w | D4:h. r:q | "); w.note("drone", "bassbow", 4, 16, midi("D2"), .84); w.note("drone", "bassbow", 20, 20, midi("D2"), .84); w.note("drone", "bone", 32, 7, midi("D2"), .8)
    l = new("a_lost", 132, 14, 78); fall_apart(l, "D", ("A3:h. G3:q | F3:h E3:h | D3:w | r:w | ", "D3"), "D4:h. C4:q | A3:h. G3:q | F3:w | E3:w | D3:w | D3:w | ")
    return dict(won=w, lost=l)


def fall_apart(l, root, voice, bow):
    """The end nobody wanted: a stroke on everything, a drum that stumbles after it and forgets to go on, one bow alone with a tune that sinks, a horn that does not get up again."""
    l.steps("thunder", "low", 2, "X..............."); l.steps("thunder", "great", 2, "X...............")
    for at, v in ((6.5, .74), (8.75, .68), (12.0, .66), (16.0, .62), (21.0, .56), (27.0, .5)): l.blow("heart", "heart", at, v + .1)
    l.play("harpa", "fiddle", bow, 4, .76, shape=(.3, .4)); l.play("harpa", "cellos", shift(bow, -12), 4, .66, shape=(.4, .4)); l.note("drone", "bassbow", 4, 18, midi(root + "2"), .84, shape=(.3, .2)); l.note("drone", "bassbow", 22, 20, midi(root + "2"), .74, shape=(.3, .2))
    l.play("lur", "bonesoft", voice[0], 6, .7, shape=(.4, .4)); l.sung.append((voice[0], 8, -12, 4, ("m", "u")))



# ================================================================ b: the oars

# in thirds of a beat (t one, k two): the caller, and all who answer
CALL_B = ("A3:k A3:t C4:k B3:t A3:q G3:q | A3:q. r:e r:h | r:w | r:w | C4:k C4:t E4:k D4:t C4:q B3:q | A3:q. r:e r:h | r:w | r:w | ", "E4:k E4:t E4:k D4:t C4:q D4:q | E4:q. r:e r:h | r:w | r:w | D4:k D4:t C4:k B3:t A3:q G3:q | A3:q. r:e r:h | r:w | r:w | ")
ALL_B = ("r:w | r:w | A2:k A2:t C3:k D3:t E3:q D3:q | E3:h E3:h | r:w | r:w | E3:k D3:t C3:k B2:t C3:q G2:q | A2:h A2:h | ", "r:w | r:w | E3:k E3:t G3:k E3:t D3:q C3:q | D3:h E3:h | r:w | r:w | E3:k D3:t C3:k B2:t C3:q B2:q | A2:h A2:h | ")
TOGETHER_B = "A2:k A2:t C3:k D3:t E3:h | G3:k E3:t D3:k C3:t D3:h | A2:k A2:t C3:k D3:t E3:q G3:q | A3:h E3:h | A3:k G3:t E3:k D3:t E3:h | D3:k C3:t B2:k C3:t D3:h | E3:k D3:t C3:k B2:t C3:q G2:q | A2:h A2:h | "
HARPA_B = ("A3:k A3:t C4:k B3:t A3:k G3:t A3:q | A3:k C4:t D4:k C4:t E4:k D4:t C4:q | A3:k A3:t C4:k B3:t A3:k G3:t A3:q | G3:k A3:t B3:k G3:t A3:h | ", "E4:k E4:t D4:k E4:t G4:k E4:t D4:q | E4:k D4:t C4:k D4:t C4:k B3:t A3:q | E4:k E4:t D4:k E4:t G4:k E4:t D4:q | C4:k B3:t A3:k G3:t A3:h | ")
LUR_B = ("A3:h. E3:q | A3:h. r:q | r:w | r:h E4:h | D4:h. E4:q | A3:h. r:q | r:w | r:w | ", "E3:h. E3:q | E3:h. r:q | r:w | r:h A3:h | A3:h. A3:q | E3:h. r:q | r:w | r:w | ")


def oars():
    s = new("b", 108, 48, 602); B = range(1, 49)
    for b in B:
        t = (b - 1) * 4
        if b % 2: s.note("drone", "bassbow", t, 8.6, midi("A1"), .84, shape=(.45, .5)); s.note("drone", "cellos", t + 2, 8.4, midi("E3" if b % 8 != 7 else "D3"), .68, shape=(.6, .5), quick=False)
        if b % 4 == 1: s.note("drone", "cellos", t, 8.0, midi("A2"), .72, shape=(.7, .6), quick=False)
        # the oars: in on one, the pull, out on three
        s.steps("heart", "heart", b, "X.....x....." if b % 2 else "X.....x...x."); s.steps("heart", "hand", b, "..o..oo..o.o" if b % 4 else "..o..oo.oooo")
    P1 = "X..x.xX..x..|X..x.xX.xX.x"; P2 = "X.xX..X.xX..|X.xX..X.xXxx"; P3 = "X..X..X.xX.x|X..X..X.xXxx"; G = "X.xx.xX.xx.x"; G2 = "X.xx.xX.xxxx"
    for b in range(1, 49, 2):
        sec = (b - 1) // 12; last = b % 12 == 11
        if b in (33, 35):
            s.steps("war", "great", b, "X.....X.....|X.....X....." if b == 33 else "X.....X.....|X..X..XxXXXX"); s.steps("war", "mid", b, "...x.....x..|...x.....x.." if b == 33 else "...x.....x..|x..x..xxxXXX"); continue
        s.steps("war", "great", b, (P1, P2, P1, P3)[sec] if not last else "X..x.xX..x..|X.xX.xXxxXXX"); s.steps("war", "mid", b, G + "|" + (G2 if not last else "x.xx.xxxxxxx")); s.steps("war", "stick", b, "...x.....x..|...x.....x.x", -.04)
    for b in B:
        s.steps("run", "stick", b, "XoxXoxXoxXox" if (b - 1) // 8 % 2 == 0 else "XoxXxoXoxXxx", -.02); s.steps("run", "hand", b, "x.ox.ox.ox.o")
        if b % 8 == 0: s.roll("run", "stick", (b - 1) * 4 + 2, 2, .62, .95, 6)
        s.steps("thunder", "low", b, ("X.....X.....", "X.....X..x..", "X.....X.....", "X..X..X.....")[(b - 1) % 4]); s.steps("thunder", "great", b, ("X.....X..x..", "X....xX..X..", "X.....X..x..", "X..X..X.xX.x")[(b - 1) % 4])
        if b % 8 == 0: s.roll("thunder", "mid", (b - 1) * 4 + 2, 2, .6, .98, 6)
        if 33 <= b <= 36: s.steps("shields", "shield", b, "X..X..X..X.." if b < 36 else "X..X..X.XXXX"); s.steps("shout", "ho", b, "X.....X....." if b < 36 else "X..X..X....."); s.steps("shout", "hey", b, "...X.....X.." if b < 36 else ".........X.."); continue
        s.steps("shields", "shield", b, "...X.....X.." if b % 4 else "...X.....X.X"); k = (b - 1) % 8; s.steps("shout", "hey", b, {1: "......X..X..", 5: "......X..X..", 3: ".........X..", 7: "......X..X.."}.get(k, "............")); s.steps("shout", "hu", b, {0: "X...........", 4: "X..........."}.get(k, "............"))
    for i, b in enumerate(range(1, 49, 4)):
        if b != 33: s.harpa("harpa", HARPA_B[i % 3 == 2 or i in (4, 9)], b, .8, "A3" if i % 3 != 2 else "E3", "A2" if b >= 13 else None, accents=(0, 2, 3))
    for b in (1, 9, 17, 25, 37): s.horns("lur", LUR_B[0], b, .8, LUR_B[1] if b != 9 else None)
    for b, w in ((1, 0), (9, 1), (17, 0), (37, 1)):
        c = CALL_B[w] if b < 41 else CALL_B[w]; s.sung.append((c, b, 0, 2, ("a", "o"))); s.sung.append((ALL_B[w], b, 0, 9, ("o", "a"))); s.sung.append((ALL_B[w], b, 12, 4, ("o", "a")))
    s.sung.append((TOGETHER_B, 25, 0, 9, ("o", "a"))); s.sung.append((TOGETHER_B, 25, 12, 4, ("o", "a"))); s.sung.append(("A2:k A2:t C3:k D3:t E3:h | G3:k E3:t D3:k C3:t D3:h | E3:k D3:t C3:k B2:t C3:q G2:q | A2:h A2:h | ", 45, 0, 9, ("o", "a")))
    return s


def ends_b():
    w = new("b_won", 108, 12, 79); w.roll("war", "mid", 0, 4, .55, .98, 3); w.roll("thunder", "great", 2, 2, .7, .98, 3)
    for b in range(2, 7): w.steps("thunder", "low", b, "X.....X....."); w.steps("war", "great", b, "X..X..X.xX.x"); w.steps("war", "mid", b, "X.xx.xX.xx.x"); w.steps("shields", "shield", b, "...X.....X.."); w.steps("run", "stick", b, "XoxXoxXoxXox")
    w.steps("war", "great", 7, "X..X..XxXXXX"); w.steps("war", "mid", 7, "x..x..xxxXXX"); w.steps("thunder", "low", 7, "X..X..X....."); w.steps("shout", "hey", 7, "...X.....X.."); [w.steps(p, k, 8, "X...........") for p, k in (("thunder", "low"), ("thunder", "great"), ("shout", "ho"), ("shields", "shield"))]
    M = "A2:k A2:t C3:k D3:t E3:h | G3:q E3:q D3:h | A2:k A2:t C3:k D3:t E3:q G3:q | A3:h G3:h | E3:k D3:t C3:k B2:t C3:q G2:q | r:w | A2:w | A2:h. r:q | "; w.sung += [(M, 2, 0, 9, ("o", "a")), (M, 2, 12, 5, ("o", "a"))]
    w.horns("lur", "A3:w | r:h E3:q A3:q | C4:h. r:q | r:h A3:q D4:q | E4:h. r:q | A3:q A3:q E4:q E4:q | A4:w | A4:h. r:q | ", 2, .84, "E3:w | r:h E3:q E3:q | A3:h. r:q | r:h D3:q A3:q | A3:h. r:q | E3:q E3:q A3:q A3:q | E4:w | E4:h. r:q | "); w.note("drone", "bassbow", 4, 16, midi("A1"), .84); w.note("drone", "bassbow", 20, 16, midi("A1"), .84); w.note("drone", "bone", 28, 7, midi("A2"), .8)
    l = new("b_lost", 108, 12, 80); fall_apart(l, "A", ("E3:h. D3:q | C3:h B2:h | A2:w | r:w | ", "A2"), "A4:h. G4:q | E4:h. D4:q | C4:w | B3:w | A3:w | A3:w | ")
    return dict(won=w, lost=l)


# ================================================================ c: the wolves

GROWL_C = ("D2:h. r:q | D2:h Eb2:h | D2:h. r:q | F2:h Eb2:h | D2:h. r:q | D2:h Eb2:h | G2:h F2:h | D2:h. r:q | ", "D3:e D3:e D3:q Eb3:e D3:e C3:q | D3:h. r:q | D3:e D3:e F3:q Eb3:e D3:e C3:q | D3:h. r:q | G3:e G3:e G3:q F3:e Eb3:e D3:q | Eb3:h C3:h | D3:e D3:e F3:q Eb3:e C3:e C3:q | D3:h. r:q | ")
HER_C = ("r:w | A4:q. Bb4:e A4:h | r:w | D5:q. C5:e A4:h | r:w | A4:e Bb4:e D5:q C5:h | r:h Bb4:q G4:q | A4:h. r:q | ", "D5:h. Eb5:q | D5:h A4:h | r:w | C5:q. Bb4:e G4:h | A4:h. r:q | r:w | D5:e Eb5:e D5:q C5:q Bb4:q | A4:h. r:q | ")
HARPA_C = ("D3:s D3:s D3:e Eb3:e D3:e F3:e Eb3:e D3:q | D3:s D3:s D3:e G3:e F3:e Eb3:e C3:e D3:q | ", "D4:s D4:s D4:e Eb4:e D4:e F4:e Eb4:e D4:q | A3:s A3:s A3:e C4:e Bb3:e A3:e G3:e A3:q | ")


def wolves():
    s = new("c", 76, 40, 703); B = range(1, 41)
    for b in B:
        t = (b - 1) * 4
        if b % 2: s.note("drone", "bassbow", t, 8.5, midi("D2"), .86, shape=(.45, .5)); s.note("drone", "cellotrem", t + 1, 6.5, midi("D3" if b % 8 != 5 else "Eb3"), .66, shape=(.8, .6))
        if b % 4 == 3: s.note("drone", "bonesoft", t, 6.0, midi("D2"), .72, shape=(.8, .6))
        s.steps("heart", "heart", b, "X..x......x....." if b % 2 else "X..x....x.x....."); s.steps("heart", "hand", b, "......oo......oo")
        fill = b % 8 == 0
        s.steps("war", "great", b, ("X..X..X.....X...", "X..X..X...X.X.x.", "X..X..X.....X...", "X..X..X.X.X.XxXx")[(b - 1) % 4] if not 25 <= b <= 28 else ("X...............", "X...............", "X.......X.......", "X...X...X.X.XXXX")[b - 25]); s.steps("war", "low", b, "X..............." if not fill else "X.......X...X..."); s.steps("war", "mid", b, "..x.x..xx.x.x..x" if not fill else "x.x.xxxxxxxxXXXX", -.03)
        s.steps("run", "stick", b, "XooxXooxXooxXoxx" if b % 2 else "XooxXooxXoxoXxxx"); s.steps("run", "stick", b, "XoooXoooXoooXooo", -.12); s.steps("run", "soft", b, "x.xxx.xxx.xxx.xx")
        s.steps("thunder", "low", b, ("X.....X.........", "X.....X.....X...", "X.....X.........", "X...X...X...X.X.")[(b - 1) % 4]); s.steps("thunder", "great", b, ("X..X..X.....X...", "X..X..X.....X.X.")[b % 2])
        if fill: s.roll("thunder", "mid", (b - 1) * 4 + 2, 2, .62, .98, 8)
        s.steps("shields", "shield", b, "....X.......X..." if not 25 <= b <= 28 else "X.X.X.X.X.X.X.X."); k = (b - 1) % 4; s.steps("shout", "hu", b, "X..X..X........." if k in (0, 2) else "............X..." if k == 1 else "................"); s.steps("shout", "ho", b, "............X..." if k == 3 else "................")
    for i, b in enumerate(range(1, 41, 2)):
        if not 25 <= b <= 28: s.harpa("harpa", HARPA_C[(i // 4) % 2], b, .8, "D3" if (i // 4) % 2 == 0 else "D3", "D3" if i % 2 else None, accents=(0, 1, 3))
    for b in (3, 11, 19, 29, 35): s.horns("lur", "D3:h. r:q | r:h Eb3:h | D3:h. r:q | ", b, .82, "A2:h. r:q | r:h Bb2:h | A2:h. r:q | ")
    for b, w in ((1, 0), (9, 1), (17, 0), (25, 1), (33, 1)): s.sung.append((GROWL_C[w], b, 0, 9, ("u", "o") if w == 0 else ("o", "a"))); s.sung.append((GROWL_C[w], b, 12 if w == 0 else -12, 5, ("u", "o")))
    s.her = [(HER_C[0], 1, 1), (HER_C[1], 17, 1), (HER_C[0], 33, 2)]
    return s


def ends_c():
    w = new("c_won", 76, 9, 81); w.roll("war", "mid", 0, 4, .55, .98, 4); w.roll("thunder", "great", 3, 1, .7, .98, 4)
    for b in range(2, 5): w.steps("thunder", "low", b, "X.....X.....X..."); w.steps("war", "great", b, "X..X..X...X.X.x."); w.steps("war", "mid", b, "..x.x..xx.x.x..x"); w.steps("shields", "shield", b, "....X.......X..."); w.steps("run", "stick", b, "XooxXooxXooxXoxx")
    w.steps("war", "great", 5, "X...X...XxXxXXXX"); w.steps("thunder", "low", 5, "X...X...X...X..."); [w.steps(p, k, 6, "X...............") for p, k in (("thunder", "low"), ("thunder", "great"), ("shout", "ho"), ("shields", "shield"))]
    M = "D3:e D3:e F3:q G3:h | A3:q. G3:e F3:h | G3:e F3:e E3:q C3:h | r:w | D3:w | D3:h. r:q | "; w.sung += [(M, 2, 0, 9, ("o", "a")), (M, 2, -12, 5, ("o", "a"))]; w.horns("lur", "D3:w | A3:h. r:q | C4:h A3:h | A3:q A3:q D4:q D4:q | A3:w | A3:h. r:q | ", 2, .84, "A2:w | D3:h. r:q | G3:h E3:h | D3:q D3:q A3:q A3:q | D3:w | D3:h. r:q | "); w.note("drone", "bassbow", 4, 16, midi("D2"), .84); w.note("drone", "bone", 20, 7, midi("D2"), .8); w.her = [("r:w | D5:h. A4:q | C5:h A4:h | r:w | A4:w | A4:h. r:q | ", 2, 2)]
    l = new("c_lost", 76, 9, 82); fall_apart(l, "D", ("A3:h. G3:q | F3:h Eb3:h | D3:w | ", "D3"), "D4:h. C4:q | A3:h. G3:q | F3:h Eb3:h | D3:w | D3:h. r:q | "); return dict(won=w, lost=l)


# ---------------------------------------------------------------- from a score to layers

def voices(s, folder_, name):
    """The men (and in c the woman), kept in work/, for the reckoning takes minutes."""
    f = os.path.join(folder_, "_voices_%s.npz" % name); key = repr(s.sung) + repr(getattr(s, "her", [])) + str(s.n)
    if os.path.exists(f):
        z = np.load(f)
        if str(z["key"]) == key: return z["men"].astype(float), z["her"].astype(float)
    men = np.zeros((s.n, 2)); her = np.zeros((s.n, 2)); T = {}
    for text, bar, sh, many, vowel in s.sung:      # one and the same singers through the whole piece
        T.setdefault((sh, many, vowel), []).extend(((bar - 1) * 4 + at, d, p + sh) for at, d, p in line(text) if p is not None)
    for k, ((sh, many, vowel), L) in enumerate(sorted(T.items(), key=str)): men += sing(s.n, s.bpm, sorted(L), "men", many, vowel, 700 + k, straight=.75, air=-20, slide=.07, rise=(.05, .11), fall=(.1, .22)) * lin({9: 0, 5: -4, 4: -4, 3: -7}.get(many, -3))
    for k, (text, bar, many) in enumerate(getattr(s, "her", [])): her += sing(s.n, s.bpm, text, "women", many, ("a", "o"), 800 + k, straight=.85, air=-26, slide=.09, bar=bar, rise=(.08, .16), fall=(.2, .4))
    np.savez(f, men=men.astype(np.float32), her=her.astype(np.float32), key=key); return men, her


def warm(x, over):
    """Skins driven hard: what stands more than `over` dB above the ordinary is rounded, and gets its overtones from it."""
    t = np.sqrt((x ** 2).mean()) * lin(over); return np.tanh(x / t) * t


def colour(p, y):
    if p in ("war", "thunder"):      # the edge of the stick is lifted before the skins are driven, so that small speakers hear the stroke as well as large ones feel it
        y = circ(y, lambda w: lin(3 * np.exp(-.5 * (np.log2(np.maximum(w, 1) / 72) / .6) ** 2) - 3.5 * np.exp(-.5 * (np.log2(np.maximum(w, 1) / 260) / .7) ** 2) - 3 * np.exp(-.5 * (np.log2(np.maximum(w, 1) / 800) / .8) ** 2) + 11 / (1 + (1500 / np.maximum(w, 1e-3)) ** 2))); return warm(y, 10.5 if p == "war" else 10)
    if p == "run": return circ(warm(y, 12), lambda w: lin(8 / (1 + (1600 / np.maximum(w, 1e-3)) ** 2)) / np.sqrt(1 + (90 / np.maximum(w, 1e-3)) ** 4))
    if p == "heart": return circ(y, tilt(2, -3, 90, 2000))
    if p == "harpa":      # a small hollow box and strings of hair: hoarse, a little nasal, no silk on top
        y = y + warm(y, 5) * .6; return circ(y, lambda w: lin(5 * np.exp(-.5 * (np.log2(np.maximum(w, 1) / 480) / .35) ** 2) + 6 * np.exp(-.5 * (np.log2(np.maximum(w, 1) / 1250) / .4) ** 2) - 9 / (1 + (5200 / np.maximum(w, 1e-3)) ** 3)) / np.sqrt(1 + (120 / np.maximum(w, 1e-3)) ** 4))
    if p == "lur": return circ(y + warm(y, 6) * .35, tilt(-2, 1.5, 120, 1500))
    if p == "men": return circ(y + warm(y, 6) * .5, tilt(-1, 3, 120, 2000))      # not a church: they have been shouting all day
    if p == "shout": return circ(y, lambda w: 1 / np.sqrt(1 + (170 / np.maximum(w, 1e-3)) ** 4) / np.sqrt(1 + (w / 5200) ** 4))
    if p == "shields": return circ(y, lambda w: lin(4 * np.exp(-.5 * (np.log2(np.maximum(w, 1) / 900) / .8) ** 2)) / np.sqrt(1 + (w / 6500) ** 4) / np.sqrt(1 + (240 / np.maximum(w, 1e-3)) ** 6))
    return y


def layers_of(s, folder_, name):
    """Every layer by itself, in the open between hills, at its own place in the whole."""
    men, her = voices(s, folder_, name); s.parts["men"][:] = men
    if np.abs(her).max() > 0: s.part("her", 0, 0, -2, wide=1)[:] = her
    near, wide_ = room(1.5, 3000, .02), room(3.2, 3400, .035); X = {}
    for p, x in s.parts.items():
        if np.abs(x).max() < 1e-6: continue
        h = s.how[p]; m = x.mean(1, keepdims=True); x = m + (x - m) * h["wide"]; x = colour(p, x); y = x + circ_conv(x, wide_ if p in ("lur", "men", "her", "drone", "shout") else near) * lin(h["room"]); X[p] = circ(y, lambda w: 1 / np.sqrt(1 + (32 / np.maximum(w, 1e-3)) ** 6))
    return X


def level(X, table=LEVEL):
    for p in X: e = frames(weighted(X[p].mean(1)), 4.0, .5); X[p] = tops(X[p] * lin(table.get(p, -23) - float(db(e.max()))), -1.5)
    return X


SONGS = dict(a=(storm, ends_a), b=(oars, ends_b), c=(wolves, ends_c))


def folder(v): d = os.path.join(WORK, "theme", "raid_" + v); os.makedirs(d, exist_ok=True); return d


def make(v):
    s = SONGS[v][0](); D = folder(v); X = layers_of(s, D, "all"); loud = lambda x: float(db(np.sqrt((weighted(x.mean(1)) ** 2).mean())))
    for p, (name, under) in PLAYED[v].items():      # the song model has the lead, our own lies under it: the drone and the weight
        if not os.path.exists(os.path.join(D, name + ".wav")): print("   %s is not there: our own alone" % name); continue
        y, late = answer(v, name); m = y.mean(1, keepdims=True); y = m + (y - m) * .6; X[p] = y * lin(loud(X[p]) - loud(y)) + X[p] * lin(under)
    X = level(X)
    if "her" in X: X["men"] = tops(X["men"] + X.pop("her") * lin(1), -1.5)
    for p, x in X.items(): np.save(os.path.join(D, p + ".npy"), x.astype(np.float32))
    for k, e in SONGS[v][1]().items():
        Y = level(layers_of(e, D, k), {**LEVEL, **({"harpa": -22, "lur": -25, "men": -26, "heart": -24, "thunder": -17} if k == "lost" else {"men": -18.5, "lur": -20})}); y = sum(Y.values()); n = len(y); y = squeeze(y, -12, 1.6); y = tops(y, -1.5); y[-int(1.5 * SR):] *= np.linspace(1, 0, int(1.5 * SR))[:, None] ** 1.5; np.save(os.path.join(D, "_" + k + ".npy"), y.astype(np.float32))
    json.dump(dict(bpm=s.bpm, bars=s.bars), open(os.path.join(D, "how.json"), "w"))


ROUND = 8      # beats of the round before and after it that the song model gets, so that its answer can be made a round again


def ask(v, groups=("harpa", "lur", "men", "war")):
    """The groups the song model is to play anew (cover.py, raid_a and so on), each as we have it, as loud as the model likes it."""
    D = folder(v); H = json.load(open(os.path.join(D, "how.json"))); k = int(round(ROUND * 60 / H["bpm"] * SR))
    for p in groups: x = np.load(os.path.join(D, p + ".npy")).astype(float); x = tops(x * lin(-20 - float(db(np.sqrt((weighted(x.mean(1)) ** 2).mean())))), -1.5); write(os.path.join(D, "_" + p + ".wav"), np.concatenate([x[-k:], x, x[:k]]), SR)


def answer(v, name):
    """What the model played, laid in step with our own group, made a round, kept to our dynamics half the way. Also how many milliseconds late it came."""
    import theme
    D = folder(v); H = json.load(open(os.path.join(D, "how.json"))); n = int(round(H["bars"] * 240 / H["bpm"] * SR)); k = int(round(ROUND * 60 / H["bpm"] * SR)); src = read(os.path.join(D, "_%s.wav" % re.sub(r"\d+$", "", name)), mono=False); x = read(os.path.join(D, name + ".wav"), mono=False)
    late = theme.lag(src, x); x = np.roll(x, -late, 0); x = np.concatenate([x, np.zeros((max(0, 2 * k + n - len(x)), 2))]); c = int(.5 * SR); u = np.linspace(0, np.pi / 2, c)[:, None]; y = x[k:k + n].copy(); y[:c] = y[:c] * np.sin(u) + x[k + n:k + n + c] * np.cos(u)
    e = lambda q: np.maximum(theme.circ_soft(weighted(q.mean(1)) ** 2, .8), 1e-9); A, B = db(e(src[k:k + n])) / 2, db(e(y)) / 2; g = A - B; g = np.clip(g - np.median(g), -12, 8) * .5; return y * lin(g)[:, None], late / SR * 1000


def look_answer(v, names):
    """The same strokes and notes? How late, how alike beat by beat, how sharply it begins, what it adds where we are still."""
    import song_check, warlook
    D = folder(v); H = json.load(open(os.path.join(D, "how.json"))); n = int(round(H["bars"] * 240 / H["bpm"] * SR)); k = int(round(ROUND * 60 / H["bpm"] * SR))
    for name in names:
        S = read(os.path.join(D, "_%s.wav" % re.sub(r"\d+$", "", name)), mono=False)[k:k + n]; y, late = answer(v, name); A, B = song_check.chroma(S, H["bpm"], H["bars"]), song_check.chroma(y, H["bpm"], H["bars"]); c = (A * B).sum(1); far = np.array([(A * np.roll(B, j, 0)).sum(1).mean() for j in range(5, 60, 6)]).mean()
        a, b = db(frames(weighted(S.mean(1)), .05, .025) + 1e-5), db(frames(weighted(y.mean(1)), .05, .025) + 1e-5); m = min(len(a), len(b)); on = a[:m] > np.percentile(a, 95) - 25; print("%-8s %.0f ms late, notes alike %.2f (elsewhere %.2f), goes as ours goes %.2f, where we are still it is %.0f dB down" % (name, late, c.mean(), far, np.corrcoef(a[:m][on], b[:m][on])[0, 1], (b[:m][~on].mean() if (~on).any() else -99) - b[:m][on].mean()))
        for w, x in (("ours", S), ("its", y)): warlook.line_("  " + w, x, H["bpm"])


# who plays what in each version besides our own band: an answer of the song model's, and how far under it our own group lies (dB)
PLAYED = dict(a=dict(harpa=("harpa1", -8)), b={}, c={})


def got(v):
    D = folder(v); X = {p: np.load(os.path.join(D, p + ".npy")).astype(float) for p in LAYERS if os.path.exists(os.path.join(D, p + ".npy"))}; return X, {k: np.load(os.path.join(D, "_%s.npy" % k)).astype(float) for k in ("won", "lost")}, json.load(open(os.path.join(D, "how.json")))


def rules():
    """How loud each layer is in each state, and who has the tune: read out of snd.gd, so that what Robin hears here is what the game does."""
    t = open(os.path.join(ROOT, "game", "src", "snd.gd"), encoding="utf-8").read()
    f = lambda n: json.loads(re.sub(r"##.*", "", re.search(r"const %s := (\{.*?\})\s*(?:##[^\n]*)?\n(?=##|const|\n)" % n, t, re.S)[1])); return f("RAID"), f("TUNES"), f("SOONER")


# a raid in three minutes: seconds, state, how hot from and to, whose tune it is (as the game might have rolled it)
TALE = ((26, "near", 0, .7, [[]]), (16, "up", 0, 0, [["lur"]]), (58, "storm", .4, 1, [["men", "harpa"], ["men", "lur"]]), (16, "up", 0, 0, [["harpa"]]), (30, "storm", .8, 1, [["harpa", "lur", "men"]]), (24, "ours", 0, 0, [["men"]]), (30, "home", .2, .6, [["harpa"], ["harpa", "men"]]))


def played(v, g=1.0):
    """What the game would make of that tale: every layer eased as snd.gd eases it, the tune changing on a phrase, the end on a bar."""
    X, E, H = got(v); R_, _, S_ = rules(); bar = 240 / H["bpm"]; hop = .02; tale = []; t = 0
    for sec, st, a, b, tunes in TALE: tale.append((t, t + sec, st, a, b, tunes)); t += sec
    end = np.ceil(t / bar) * bar; n = int(end * SR); K = int(end / hop) + 2; vol = {p: np.zeros(K) for p in X}; now = dict.fromkeys(X, 0.0); ph = 16 if v != "b" else 12
    if v == "c": ph = 8
    for k in range(K):
        T = min(k * hop, t - .01); a, b, st, h0, h1, tunes = next(q for q in tale if q[0] <= T < q[1]); heat = h0 + (h1 - h0) * (T - a) / (b - a); i = min(len(tunes) - 1, int(T / bar / ph) - int(a / bar / ph))
        for p in X:
            c = R_[st].get(p, [0, 0]); w = c[0] + (c[1] - c[0]) * heat if p not in ("harpa", "lur", "men") else float(p in tunes[i]); secs = S_.get(st, 3.2) if w > 0 else max(S_.get(st, 3.2), 2.2); now[p] += np.clip(w - now[p], -hop / secs, hop / secs); vol[p][k] = np.sin(min(now[p], 1) * np.pi / 2)
    y = np.zeros((n + len(E["won"]), 2)); tt = np.arange(n) / SR
    for p, x in X.items(): y[:n] += np.resize(np.arange(len(x)), n)[:, None] * 0 + x[np.arange(n) % len(x)] * np.interp(tt, np.arange(K) * hop, vol[p])[:, None]
    m = int(bar * SR); y[n - m:n] *= 1; y[n:n + int(.1 * SR)] += x[:int(.1 * SR)] * 0; e = E["won"]; y[n - m:n - m + len(e)] += e
    return y[:n - m + len(e)] * g, n


def listen(v, name):
    """To be opened with a double click: as loud as the other songs, a little held together so that small speakers bear it."""
    y, _ = played(v); y = squeeze(y, -13, 1.8); y = y * lin(-16 - float(db(np.sqrt((weighted(y.mean(1)) ** 2).mean())))); y = tops(y, -1.2); os.makedirs(LISTEN, exist_ok=True); f = os.path.join(LISTEN, name); sf.write(f, y, SR, format="MP3", subtype="MPEG_LAYER_III"); print(os.path.relpath(f, ROOT), "%.0f s, %.1f MB" % (len(y) / SR, os.path.getsize(f) / 1e6), facts(y))


NAMES = dict(a="raid music A - the storm.mp3", b="raid music B - the oars.mp3", c="raid music C - the wolves.mp3")
PHRASE = dict(a=16, b=12, c=8)
G = .85      # so loud the layers are in the game (index.json, "g")


def game(v):
    """That one into the game."""
    X, E, H = got(v); O = os.path.join(GAME, "new"); p = os.path.join(O, "index.json"); I = json.load(open(p, encoding="utf-8"))
    for n, x in X.items(): write(os.path.join(O, "raid_%s.ogg" % n), x, SR, 3)
    for k, x in E.items(): write(os.path.join(O, "raid_%s.ogg" % k), x, SR, 4)
    I["layers"]["raid"] = {n: {"f": "raid_%s.ogg" % n, "g": G} for n in X}; I["pulse"] = {"raid": {"bpm": H["bpm"], "phrase": PHRASE[v]}}
    for k, w in (("won", "Away with it"), ("lost", "He fell")): I["music"]["raid@" + k] = {"f": "raid_%s.ogg" % k, "name": w, "g": round(G * 1.1, 2), "apart": 1}
    json.dump(I, open(p, "w", encoding="utf-8", newline="\n"), ensure_ascii=False, indent=1); print("in the game: %s, %.1f MB" % (v, sum(os.path.getsize(os.path.join(O, "raid_%s.ogg" % n)) for n in list(X) + list(E)) / 1e6))


if __name__ == "__main__":
    what, L = sys.argv[1], sys.argv[2:]
    for v in L:
        if what == "make": make(v)
        if what == "listen": listen(v, NAMES[v]); continue
        if what == "game": game(v); continue
        X, E, H = got(v)
        if what in ("make", "look"):
            for p, x in X.items(): F = facts(x); print("%-8s loud %.1f peak %.1f crest %.1f thin %.1f wide %.2f bands %s" % (p, F["loud"], F["peak"], F["crest"], F["quietest"], F["wide"], F["bands"]))
            for k, x in E.items(): F = facts(x); print("%-8s %.1f s loud %.1f peak %.1f bands %s" % (k, F["sec"], F["loud"], F["peak"], F["bands"]))
            y = sum(X.values()); print("all together: peak %.1f loud %.1f" % (db(np.abs(y).max()), db(np.sqrt((weighted(y.mean(1)) ** 2).mean()))))

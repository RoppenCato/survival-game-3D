"""The trolls' own sounds where they borrowed another's (docs/state/trolls.md; asked for by Angus, GD on 2026-12-29), Doug, SD's. `python trolls.py lean_laugh ...`, no name = all.
The lean one is dry: bones, nails, breath, little voice. The rime-thurs is ice, snow and a pine; the very old one is a hill: hardly a voice, only rock that moves and air that goes in and out of it.
The tussar talk without a word in it: a made voice cut into its syllables and laid in another order (`nonsense` in chapter2.py)."""
import sys
from runes import *
from places import _raw
import new_effects as E, chapter2 as C
from chapter2 import ice_run, hum, tones
MINE_ = set(E.RECIPES)
W = dict(bus="World")


def bone(i, r=1.6): return strike(rate(cut("clack_%d" % (1 + i % 2)), r), .03)
def nails(g, n, t0, gap, v=-6): return [(claw(g, .005), t0 + gap * j * g.uniform(.8, 1.2), v - 1.5 * j) for j in range(n)]
def sheet(i, sec, r=.8):      # a sheet of snow lets go, slides and falls soft
    g = np.random.default_rng(400 + i); s = band(g.standard_normal(int(sec * SR)), 180, 3800); s = steady(norm(s, 0), .05) * np.interp(np.linspace(0, 1, int(sec * SR)), [0, .12, .5, .75, 1], [0, .25, 1, .5, 0])
    return norm(lay(sec + .5, (s, 0, -3), (fade(grit(i, min(.55, sec), 250, 5200), .08, .3), 0, -5), (soft(i, r * .5, .35), sec * .62, -1), (soft(i + 2, r * .62, .25), sec * .74, -5)), 0)
def pine(i, r, sec, up=.45):      # a whole pine through the air: its stem hums, its crown hisses
    c = norm(band(np.random.default_rng(500 + i).standard_normal(int(sec * SR)), 700, 7000), 0); s = warp(air(i, r, sec, 45, 900, up), 1.25, .8); return norm(fade(lay(sec, (s, 0, 0), (hill(steady(c, .03), up, 2.4), 0, -8)), .08, .3), 0)
def rock(i, sec, r=.3, up=.4): return hill(norm(lay(sec, (grind(i, sec, r, 30, 900), 0, 0), (drag(i, sec, 120, 1600), 0, -9)), 0), up, 1.1)
def hollow(i, sec, r, lo=25, hi=700, up=.45): return hill(steady(norm(band(np.random.default_rng(600 + i).standard_normal(int(sec * SR)), lo, hi), 0), .2), up, 1.4)      # air through a throat as wide as a barn door


# ================================================================ the lean one (jutul)
@sound("lean_laugh", kind="long", spread=.04, far=16, **W, **at(-25))
def lean_laugh():
    """The torch is out, and it goes off laughing: three times, each farther into the dark, the last hardly there."""
    A = (("leanchuckle_3", .35, 1.5, .8), ("leanchuckle_6", .3, 1.5, .84), ("leanchuckle_8", .4, 1.6, .82), ("leanchuckle_5", .5, 1.6, .86))
    def one(i):
        q = [clip(*A[(i + j) % 4][:3], A[(i + j) % 4][3] * (1 + .05 * j), 180, 7600, 14, .02, .25) for j in range(3)]
        return fade(lay(5.0, (bell(highpass(q[0], 220), 1500, 5, .8), 0, 0), (norm(E.far(lowpass(q[1], 3200), 1.8, -5, 2600, i), 0), 1.35, -6), (norm(E.far(lowpass(q[2], 1700), 2.6, 0, 1500, i + 4), 0), 2.6, -12), (norm(E.far(lay(.6, *nails(np.random.default_rng(i), 4, 0, .09)), 1.6, -4, 3000, i), 0), 1.0, -17)), .01, 1.0)
    return many(4, one)


@sound("lean_wake", kind="long", spread=.04, far=10, **W, **at(-24))
def lean_wake():
    """That was no dripstone: lime cracks off it, a long back straightens joint by joint, and it breathes in."""
    def one(i):
        g = np.random.default_rng(i); L = [(bone(j, 1.0 + .09 * j), .35 + .11 * j + g.uniform(-.02, .02), -5 - g.uniform(0, 4)) for j in range(7)]
        return fade(E.far(lay(2.2, (snap(i % 4), 0, -3), (pebbles(i, 1.0, 22, lambda t: 1 - t), .06, -9), *L, (hill(norm(oak(i, .5, 1.0, .6, 90, 1500), 0), .6), .3, -7), (fade(breath(i, .95, 1.1, 900, 7000, .6), .15, .4), 1.1, -5)), 1.4, -12, 3500, i), .001, .35)
    return many(4, one)


@sound("lean_swing", kind="air", spread=.05, far=11, **W, **at(-24))
def lean_swing():
    """An arm as long as a man, and five nails after it: a thin tearing of air."""
    def one(i): return fade(lay(.6, (air(i, 1.15, .42, 250, 7000, .55), 0, 0), *[(norm(whistle(i * 5 + j, .2, 2100 + 420 * j, 1500 + 300 * j), 0), .1 + .022 * j, -15 - j) for j in range(4)], (cloth(i, .2), .04, -14)), .004, .12)
    return many(4, one)


@sound("lean_throw", kind="air", spread=.05, far=11, **W, **at(-24.5))
def lean_throw():
    """A small stone out of a long arm: it hums past."""
    return many(4, lambda i: fade(lay(.7, (air(i + 1, 1.3, .25, 300, 6500, .6), 0, -2), (round_(norm(whistle(20 + i, .5, 900, 520), 0), 17, .6), .16, -7)), .004, .15))


@sound("lean_slam", kind="blow", spread=.04, far=18, **W, **at(-17.5))
def lean_slam():
    """Both hands straight down: ten nails go into stone."""
    def one(i):
        g = np.random.default_rng(50 + i); return fade(E.far(lay(1.3, (rockhit(i, .62), 0, 0), (soft(i, .55, .2), 0, -4), *[(claw(g, .008), .002 + .006 * j, -4 - g.uniform(0, 5)) for j in range(9)], (norm(fade(band(rate(cut("scrape_%d" % (1 + i % 6)), .7), 900, 8000)[:int(.5 * SR)], .01, .2), 0), .05, -9), (pebbles(i, .8, 20, lambda t: 1 - t), .1, -13)), 1.2, -14, 3000, i), .0006, .3)
    return many(4, one)


@sound("lean_fall", kind="hit", spread=.04, far=14, **W, **at(-21))
def lean_fall():
    """It goes down like a bundle of poles: knee, hip, ribs, the long arms last, and a skull on stone."""
    def one(i):
        g = np.random.default_rng(70 + i); L = [(soft(i + j, .7 + .05 * j, .12), .0 + .17 * j, -3 - j) for j in range(4)] + [(bone(j, g.uniform(.8, 1.4)), .03 + .09 * j + g.uniform(-.02, .02), -5 - g.uniform(0, 5)) for j in range(9)]
        return fade(E.far(lay(1.9, *L, (rockhit(i, .8), .74, -4), *nails(g, 4, 1.0, .1, -10)), 1.2, -14, 3000, i), .001, .35)
    return many(3, one)


# ================================================================ the rime-thurs
@sound("thurs_notice", kind="long", spread=.03, far=45, **W, **at(-21))
def thurs_notice():
    """It has seen him: ice cracks at the neck as the head turns, a long breath in, and a low question."""
    def one(i):
        q = norm(warp(clip("thursgroan_%d" % (1 + i), *E.loudest("thursgroan_%d" % (1 + i), 1.5, 1, 60)[0][:2], .62, 40, 3000, 8, .1, .3), .85, 1.12), 0)
        return fade(valley(lay(4.4, (ice_run(300 + i, .6, 8, 20, 120), 0, -5), (breath(i, 1.2, .35, 90, 1800, .75), .25, -6), (fat(chest(under(q, .5, -3), 90, 5), 2.2, 1400), 1.4, 0)), 2.8, -9, 40, 1400, i), .01, 1.3)
    return many(3, one)


@sound("thurs_rise", kind="long", spread=.02, far=60, **W, **at(-18.5))
def thurs_rise():
    """The hill gets up: first only cracks in the crust, then a groan from under the snow, sheets go off its back one after the other, and two feet are set."""
    def one(i):
        g = np.random.default_rng(i); a = warp(clip("cowlow_%d" % (1 + i), .4, 2.1, .33, 40, 2600, 8, .2, .5), .8, 1.05); x = fat(under(a, .5, 0), 2.6, 900); L = [(sheet(i * 6 + j, g.uniform(.7, 1.1), g.uniform(.6, .9)), 1.5 + .62 * j + g.uniform(-.12, .12), -3 - g.uniform(0, 5)) for j in range(6)]
        foot = lambda k: norm(lay(1.2, (strike(rate(ref("impactSoft_heavy_00%d.ogg" % k, -14), .2), .5), 0, 0), (lowpass(slab(k, .3), 700), .004, -4), (grit(k, .55, 250, 6000, .01), 0, -8)), 0)
        return fade(valley(lay(7.4, (ice_run(310 + i, 1.6, 16, 15, 160), 0, -4), (rock(i, 2.6, .28, .6), .5, -6), (rough(x, 15, .35, i), 1.0, -1), *L, (foot(i), 4.3, -1), (foot(i + 2), 5.4, 0)), 3.0, -10, 40, 1500, i), .01, 1.6)
    return many(2, one)


@sound("thurs_lies", kind="long", spread=.02, far=50, **W, **at(-20.5))
def thurs_lies():
    """Morning: knee, knee, brow to the ground, and a breath that goes out for a long time. Snow settles."""
    def one(i):
        k = lambda j, r: norm(lay(1.0, (strike(rate(ref("impactSoft_heavy_00%d.ogg" % (j % 5), -14), r), .6), 0, 0), (grit(j, .55, 200, 4200, .01), 0, -7)), 0); o = norm(warp(clip("whale_%d" % (5, 1)[i], *E.loudest("whale_%d" % (5, 1)[i], 1.5, 1, 60)[0][:2], .42, 40, 1500, 8, .1, .5), 1.0, .6), 0)
        return fade(valley(lay(7.0, (ice_run(330 + i, 1.0, 7), 0, -9), (k(i, .22), .5, 0), (k(i + 1, .2), 1.5, -1), (k(i + 2, .3), 2.7, -5), (hollow(i, 2.8, .4, 60, 900, .25), 2.9, -6), (o, 2.8, -7), (sheet(40 + i, 1.0, .8), 4.6, -12)), 3.2, -9, 40, 1200, i), .02, 1.8)
    return many(2, one)


@sound("thurs_breath", kind="long", spread=.05, far=18, **W, **at(-29))
def thurs_breath():
    """By day: a snow hill, and in it something breathes. In, a wait, and out."""
    def one(i): return fade(lay(6.2, (hollow(i, 1.9, .5, 60, 750, .6), 0, -4), (hollow(i + 7, 2.7, .4, 45, 520, .28), 2.7, 0), (hill(norm(lowpass(rate(clip("thursgroan_%d" % (1 + i), *E.loudest("thursgroan_%d" % (1 + i), .9, 1, 60)[0][:2], 1.0, 40, 1500, 8, .1, .3), .4), 260), 0), .4), 2.8, -9)), .3, 1.0)
    return many(3, one)


@sound("thurs_swing", kind="air", spread=.04, far=34, **W, **at(-18))
def thurs_swing():
    """Eleven metres of pine come round: the stem hums, the crown hisses after it."""
    return many(3, lambda i: fade(valley(pine(i, .3, 1.15, .5), 1.4, -13, 60, 2000, i), .02, .4))


@sound("thurs_throw", kind="air", spread=.04, far=34, **W, **at(-19.5))
def thurs_throw():
    """A boulder leaves the hand: a grunt of the arm, and it goes over like a gust."""
    def one(i): b = norm(whole([(38, 0), (57, -5)], 1.2, .2, .4), 0); return fade(valley(lay(1.7, (pine(i + 3, .42, .6, .6), 0, -3), (round_(norm(air(i, .3, 1.2, 40, 1100, .3), 0), 5.5, .5), .3, 0), (hill(b, .3), .3, -9)), 1.4, -13, 60, 1800, i), .01, .5)
    return many(3, one)


@sound("thurs_fall", kind="hit", spread=.02, far=70, **W, **at(-13.5))
def thurs_fall():
    """All of him comes down in the snow: the ground gives like a drum, the crust goes round about, and then it snows."""
    def one(i):
        g = strike(rate(ref("impactSoft_heavy_00%d.ogg" % i, -14), .14), 1.1); q = np.random.default_rng(i).standard_normal(int(2.6 * SR)); dust = hill(steady(norm(band(q, 500, 5200), 0), .2), .15, 1.6)
        return fade(valley(norm(np.tanh(norm(lay(4.6, (strike(rate(ref("impactSoft_heavy_00%d.ogg" % (i + 1), -14), .22), .4), 0, -5), (g, .38, 0), (lowpass(slab(i, .24), 900), .38, -3), (ice_run(360 + i, 1.4, 20, 20, 200), .4, -8), (sheet(50 + i, 1.0, .5), .5, -5), (dust, .55, -11), (sheet(55 + i, .8, .8), 1.7, -11)), 0) * 1.5), 0), 3.2, -10, 35, 1300, i), .001, 1.4)
    return many(2, one)


# ================================================================ the very old one
@sound("old_breath", kind="long", spread=.03, far=60, **W, **at(-24))
def old_breath():
    """It breathes: the whole gorge draws in, holds, and lets go. Small stones roll with it."""
    def one(i): return fade(valley(lay(8.0, (hollow(20 + i, 2.8, .4, 28, 420, .7), 0, -3), (hollow(30 + i, 3.6, .4, 24, 300, .25), 3.6, 0), (hill(whole([(30.9, 0), (46.2, -6)], 3.4, .4, .35), .35), 3.7, -4), (pebbles(i, 1.8, 14, lambda t: 1 - t), 3.9, -20)), 4.4, -7, 28, 700, i), .4, 2.0)
    return many(2, one)


@sound("old_tell", kind="long", spread=.04, far=45, **W, **at(-22.5))
def old_tell():
    """A hand as large as a barn is lifted: rock turns in its bed, and grit runs off it."""
    return many(3, lambda i: fade(valley(lay(1.9, (rock(i, 1.6, .2, .7), 0, 0), (slab(i, .22), .06, -6), (pebbles(i, 1.4, 40, lambda t: .3 + .7 * t), .3, -12), (hollow(40 + i, 1.5, .4, 40, 600, .8), .2, -7)), 2.4, -10, 30, 1000, i), .04, .4))


@sound("old_hand", kind="blow", spread=.03, far=90, **W, **at(-12.5))
def old_hand():
    """And comes down: the ledge jumps, and pieces of it go over the edge and are heard a long time after."""
    def one(i):
        g = np.random.default_rng(i); L = [(slab(i + j, .5 + .07 * j), 1.5 + .28 * j + g.uniform(-.08, .08), -11 - 2.2 * j) for j in range(5)]
        y = lay(4.4, (strike(rate(ref("impactSoft_heavy_00%d.ogg" % i, -14), .13), 1.0), 0, 0), (slab(i, .2), 0, -1), (slab(i + 1, .33), .02, -4), (strike(highpass(cut("crack_%d" % (1 + i % 3)), 250), .15), 0, -7), (low_(62, 24, 1.3, i, .4), 0, -2), (pebbles(i, 1.5, 60, lambda t: 1 - t), .08, -11), *L)
        return fade(valley(norm(np.tanh(norm(y, 0) * 1.7), 0), 4.2, -9, 28, 1200, i), .0006, 1.6)
    return many(4, one)


@sound("old_drag", kind="long", spread=.03, far=60, **W, **at(-16.5))
def old_drag():
    """The edge of its hand is drawn along the stone: a millstone as long as a ship, coming."""
    def one(i): return fade(valley(lay(2.6, (hill(norm(grind(i, 2.2, .22, 28, 1500), 0), .55, .8), 0, 0), (hill(norm(drag(i, 2.2, 150, 2600), 0), .6, .8), 0, -7), (low_(44, 34, 2.0, i, .4), 0, -8), (pebbles(i, 1.8, 70, lambda t: .4 + .6 * t), .2, -11)), 3.0, -10, 28, 1200, i), .06, .8)
    return many(3, one)


@sound("old_hurt", kind="long", spread=.03, far=60, **W, **at(-18))
def old_hurt():
    """Its hand is cut, and it is a while before it knows: rock splits, and far down something complains."""
    def one(i):
        x = norm(warp(clip("whale_%d" % (2, 5, 1)[i], *E.loudest("whale_%d" % (2, 5, 1)[i], 1.5, 1, 60)[0][:2], .36, 28, 1200, 8, .15, .4), 1.0, .66), 0)
        return fade(valley(lay(4.8, (slab(i, .36), 0, -2), (snap(i % 4), 0, -8), (rock(i + 2, 1.0, .3, .2), .05, -8), (fat(under(x, .5, 0), 2.6, 700), .5, 0), (pebbles(i, 1.4, 26, lambda t: 1 - t), .3, -14)), 4.0, -7, 28, 800, i), .001, 1.8)
    return many(3, one)


# ================================================================ in the cave
@sound("troll_far", kind="long", spread=.06, far=60, **W, **at(-33))
def troll_far():
    """Somewhere in the mountain one calls; one waits; from another hall it is answered."""
    def one(i):
        v = lambda n, r, k: norm(E.far(lowpass(clip(n, *E.loudest(n, 1.2, 1, 80)[0][:2], r, 50, 2200, 10, .08, .35), 900), 3.2, 3, 900, k), 0)
        return fade(valley(lay(8.5, (v("trollgrowl_%d" % (1 + i), .55, i), 0, 0), (v("thursgroan_%d" % (2 + i), .7, i + 5), 3.6 + .5 * i, -5)), 4.2, 0, 45, 700, i), .05, 2.6)
    return many(4, one)


@sound("troll_drag", kind="long", spread=.05, far=40, **W, **at(-34))
def troll_drag():
    """Something heavy is dragged over stone behind the wall. It stops. It is dragged on."""
    def one(i): a = ((1.7, 1.1), (1.2, 1.9), (1.4, .8))[i]; return fade(valley(lowpass(lay(6.5, (hill(norm(drag(i, a[0], 90, 1500), 0), .4, .8), 0, 0), (soft(i, .5, .2), a[0] + .05, -6), (hill(norm(drag(i + 3, a[1], 90, 1500), 0), .55, 1.8), a[0] + 1.9, -1), (soft(i + 1, .42, .3), a[0] + a[1] + 1.95, -3)), 1300), 3.0, -2, 45, 1000, i), .1, 1.8)
    return many(3, one)


# ================================================================ the tussar talk
def nonsense(n, a, b, seed, r=1.0, least=.09, how=99):
    """As in chapter2.py, but the syllables hardly heard are left out, and between the others there is no more than a breath: talk, not single words."""
    x = E.hush(band(_raw(C.GEN + n + ".wav"), 90, 7600), 14)[int(a * SR):int(b * SR)]; e = E.frames(x, .03, .005); g = np.random.default_rng(seed); cuts = [0]
    for i in range(3, len(e) - 3):
        if e[i] == e[max(0, i - 8):i + 9].min() and i * .005 - cuts[-1] > least: cuts.append(i * .005)
    cuts.append(len(x) / SR); P = [x[int(p * SR):int(q * SR)] for p, q in zip(cuts[:-1], cuts[1:]) if q - p > .05]; loud = max(np.sqrt(np.mean(p ** 2)) for p in P); P = [trim(p, -26, .01, .03) for p in P if np.sqrt(np.mean(p ** 2)) > loud * .16]
    y = [np.zeros(1)]
    for j, k in enumerate(g.permutation(len(P))[:how]): y += [fade(P[k], .012, .03)] + ([np.zeros(int(g.uniform(.0, .05) * SR))] if j % 3 != 2 else [np.zeros(int(g.uniform(.09, .2) * SR))])
    return norm(rate(np.concatenate(y), r), 0)


@sound("tussar_father", kind="soft", spread=.03, far=6, **W, **at(-30))
def tussar_father():
    """The father speaks: few words, from a barrel of a chest, and he is in no hurry."""
    A = (("mumble_1", .75, 2.0, .7), ("mumble_5", .9, 2.6, .72), ("mumble_4", 1.0, 2.5, .7), ("mumble_7", .8, 2.1, .72), ("mumble_3", .9, 2.0, .7), ("mumble_8", 1.3, 2.6, .71))
    return many(6, lambda i: fade(lowpass(chest(nonsense(*A[i][:3], 30 + i, A[i][3]), 140, 6), 1700), .02, .15))


@sound("tussar_wife", kind="soft", spread=.03, far=6, **W, **at(-30))
def tussar_wife():
    """The mother speaks: warm, a little hoarse, and as if she smiled over somebody's head."""
    W_ = ((2, .77), (3, .9), (6, .78), (5, .68), (4, .66), (1, .6)); P = [trim(E.hush(band(_raw(C.GEN + "mumblewoman_%d.wav" % n), 90, 7600), 14), -24, .01, .04) for n, _ in W_]
    def one(i):
        g = np.random.default_rng(60 + i); q = [0, 1, 2, 0, 3, 1, 2, 4, 5]; o = [q[(i * 2 + k) % len(q)] for k in range(3 + i % 3)]; L = []; t = 0.0
        for j, k in enumerate(o):
            x = norm(fade(rate(P[k], W_[k][1] * (1.06, 1.0, .97, .94, .9)[j] * g.uniform(.98, 1.02)), .012, .05), 0); L.append((x, t, -1.2 * j)); t += len(x) / SR + g.uniform(-.03, .06) + (.16 if j == 1 else 0)
        return fade(lowpass(chest(lay(t + .1, *L), 210, 4), 2300), .02, .12)
    return many(6, one)


@sound("tussar_lad", kind="soft", spread=.05, far=6, **W, **at(-30))
def tussar_lad():
    """The young one speaks: quicker, his voice not settled yet, and there is always a question at the end."""
    A = (("mumble_3", .9, 2.0), ("mumble_5", 1.4, 2.6), ("mumble_7", 1.2, 2.2), ("mumble_1", .75, 1.7), ("mumble_4", 1.6, 2.8))
    def one(i):
        x = nonsense(*A[i], 90 + i, 1.02, .07); m = int(len(x) * .72); return fade(lowpass(bell(np.concatenate([x[:m], warp(x[m:], 1.0, 1.28)]), 900, 4, .8), 3000), .02, .08)
    return many(5, one)


@sound("tussar_child", kind="soft", spread=.06, far=6, **W, **at(-31))
def tussar_child():
    """The child by himself: he tells his stones something, all in small notes."""
    def one(i): L = []; t = 0.0; r = np.random.default_rng(i); return fade(lowpass(lay(1.6, *[(animal("cute_0%d" % (3, 1, 8, 5, 9, 2)[(i + 2 * j) % 6], r.uniform(1.0, 1.25), 200, 7000)[:int(.5 * SR)], .38 * j + r.uniform(0, .08), -3 * r.random()) for j in range(2 + i % 2)]), 4200), .01, .1)
    return many(5, one)


@sound("tussar_child_shy", kind="soft", spread=.06, far=8, **W, **at(-28))
def tussar_child_shy():
    """Somebody comes: a gasp, and bare feet are gone."""
    def one(i): return fade(lay(1.1, (warp(animal("cute_0%d" % (9, 5, 2)[i], 1.3, 250, 8000), .85, 1.35)[:int(.35 * SR)], 0, 0), (breath(i, .22, 1.7, 900, 8000, .7), 0, -5), *[(strike(rate(ref("impactSoft_heavy_00%d.ogg" % (j % 5), -14), 1.1), .05), .3 + .1 * j, -8 - 3 * j) for j in range(5)]), .004, .12)
    return many(3, one)


@sound("tussar_child_gift", kind="soft", spread=.03, far=7, **W, **at(-29))
def tussar_child_gift():
    """He lays something down, a tooth on stone, and says what it is."""
    return many(3, lambda i: fade(lay(1.8, (claw(np.random.default_rng(i), .012), 0, -4), (strike(rate(cut("clack_1"), 2.6), .015), .05, -9), (warp(animal("cute_0%d" % (1, 8, 3)[i], 1.1, 200, 7000), .95, 1.2), .45, 0), (warp(animal("cute_0%d" % (3, 1, 5)[i], 1.15, 200, 7000), 1.0, 1.15), .95, -4)), .001, .12))


@sound("tussar_talk", kind="long", spread=.03, far=7, **W, **at(-34))
def tussar_talk():
    """The family by the fire, heard from across the hall: he says something, she answers, the old one mutters, somebody laughs low."""
    F, M, O, Y, G = tussar_father(), tussar_wife(), C.tussar_old(), tussar_lad(), C.tussar_laugh()
    def one(i):
        t = 0.0; L = []; order = (("F", "M", "F", "G"), ("M", "Y", "F", "M"), ("O", "F", "M", "Y"), ("F", "Y", "G", "M"))[i]
        for j, w in enumerate(order): x = norm(dict(F=F, M=M, O=O, Y=Y, G=G)[w][(i * 2 + j) % len(dict(F=F, M=M, O=O, Y=Y, G=G)[w])], 0); L.append((x, t, dict(F=0, M=-1, O=-4, Y=-3, G=-3)[w])); t += len(x) / SR + (.25, .5, .15, .4)[(i + j) % 4]
        return fade(E.far(lowpass(lay(t + .8, *L), 1900), 1.1, -7, 2200, i), .02, .5)
    return many(4, one)


if __name__ == "__main__":
    make(sys.argv[1:] or [n for n in RECIPES if n not in MINE_])

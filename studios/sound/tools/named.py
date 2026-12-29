"""Sounds under the names the builders gave them (docs/state/boats.md, arms.md; 2026-12-29), Doug, SD's: the shipyard stroke by stroke, new arms' bites, the smithy's work. `python named.py ship.keel ...`, no name = all.
Names that are only another word for one there already stand in ALSO in game/src/snd.gd."""
import sys
from gear import *
from places import _raw
import new_effects as E, gear as G2
MINE = set(E.RECIPES)
YARD = dict(kind="hit", bus="World")
AX = ["ax_hit_log_02.wav", "ax_hit_log_04.wav", "ax_hit_log_06.wav", "ax_hit_log_03.wav", "ax_hit_log_05.wav"]
def creaky(i, r, sec, lo=120, hi=2600): return norm(band(rate(_raw(SC + "kcreak_%d.wav" % (1 + i % 3)), r), lo, hi), 0)[:int(sec * SR)]
def splash(i, r): return norm(rate(ref(S + "weather/ref/cut/splash_%d.wav" % (1 + i % 4), -24), r), 0)
def sea(i, r, sec): x = norm(rate(highpass(ref(glob.glob(S + "world/ref/beach_waves/wave_0%d*.flac" % (1 + i % 4))[0]), 60), r), 0)[:int(sec * SR)]; return x * np.linspace(1, .1, len(x))


@sound("ship.keel", spread=.04, far=16, **YARD, **at(-20))
def keel():
    """A great timber set down on the blocks: green oak on oak, and the ground under it."""
    return many(3, lambda i: fade(lay(1.1, (bump(i, .32), 0, 0), (hard(i, .5), 0, -5), (strike(rate(ref("impactSoft_heavy_00%d.ogg" % i, -14), .35), .3), .004, -2), (hard(i + 1, .45), .17, -9), (hill(creaky(i, .6, .6), .3), .1, -12)), .001, .3))


@sound("ship.adze", spread=.07, far=12, **YARD, **at(-26))
def adze():
    """An adze takes a chip off a strake."""
    return many(6, lambda i: fade(lay(.3, (strike(highpass(rate(ref(W + AX[i % 5], -16), 1.3 + .04 * (i % 3)), 450), .035), 0, 0), (hard(i, 1.05), 0, -9), (strike(highpass(rate(ref(W + "ax_cut_branch_0%d.wav" % (3 + i % 5), -18), 1.5), 1200), .02), .05, -14)), .0006, .08))


@sound("ship.rivet", spread=.05, far=14, **YARD, **at(-27))
def rivet():
    """A small hammer on a rivet, a hull's hollow behind it."""
    return many(6, lambda i: fade(lay(.4, (middle(i, 1.25, .03), 0, 0), (hard(i, .95), 0, -3), (sing([(2700 + 90 * (i % 3), 0, 1), (4300, -5, .6)], .25, .035, i), 0, -13), (bump(i, .85), .001, -5)), .0005, .1))


@sound("ship.plank", spread=.05, far=14, **YARD, **at(-24))
def plank_():
    """A long board clapped home."""
    return many(4, lambda i: fade(lay(.6, (hard(i, .68), 0, 0), (strike(highpass(ref(D + ("wood_slam_01.ogg", "wood_misc_03.ogg", "wood_misc_08.ogg", "wood_hit_06.ogg")[i], -16), 120), .1), .002, -3), (bump(i, .6), 0, -6), (hard(i + 1, .8), .1, -10)), .0008, .2))


@sound("ship.mast", spread=.03, far=22, kind="long", bus="World", **at(-20.5))
def mast():
    """The mast slides down into its foot, and stands."""
    def one(i): s = norm(np.concatenate([grit(i + j, .28, 120, 2000, .06) for j in range(4)]), 0); return fade(lay(2.6, (hill(s, .7, 1.2), .05, -7), (hill(creaky(i, .5, 1.1, 80), .7), .1, -4), (bump(i, .27), 1.15, 0), (strike(rate(ref("impactSoft_heavy_00%d.ogg" % i, -14), .26), .5), 1.15, -1), (hard(i, .45), 1.155, -6), (hill(creaky(i + 1, .7, .6), .2), 1.45, -13)), .02, .6)
    return many(3, one)


@sound("ship.brush", spread=.07, far=7, kind="soft", bus="World", **at(-35))
def brush():
    """A wet broom of tar over wood, once."""
    return many(5, lambda i: fade(lay(.7, (hill(norm(band(np.random.default_rng(i).standard_normal(int(.5 * SR)), 350, 3600), 0) * (1 + .4 * np.interp(np.arange(int(.5 * SR)), np.arange(0, .5 * SR + 1, 500), np.random.default_rng(i + 9).normal(0, 1, int(.5 * SR / 500) + 1))), .3 + .05 * i, 1.0), 0, 0), (strike(band(ref(F + "splat_%d.wav" % (3 + i % 3), -20), 250, 2500), .05), .01, -9)), .02, .12))


@sound("ship.ready", spread=.02, far=16, kind="long", bus="World", **at(-24))
def ready():
    """The last knock, set down with care; and she answers."""
    return many(3, lambda i: fade(far(lay(1.7, (hard(i, .8), 0, -4), (hard(i + 1, .8), .34, -3), (hard(i + 2, .66), .74, 0), (bump(i, .5), .74, -1), (hill(creaky(i, .75, .6), .3), .95, -13)), 1.3, -12, 2600, i), .001, .7))


@sound("ship.slide", spread=.02, far=30, kind="long", bus="World", **at(-22))
def slide():
    """She runs down the rollers, 3 s, faster and faster."""
    def one(i):
        n = int(3.0 * SR); u = np.linspace(0, 1, n); s = band(rate(_raw(GEN + "hullslide_%d.wav" % (2, 5, 4)[i])[:int(4.4 * SR)], .8), 45, 3000); s = norm(np.resize(steady(s, .4), n), 0) * np.interp(u, [0, .1, .85, 1], [0, .3, 1, .5]); r = np.random.default_rng(i); return fade(lay(3.2, (s, 0, -3), *[(bump(int(r.integers(0, 5)), r.uniform(.3, .42)), .15 + 2.7 * (1 - (1 - j / 12) ** 1.6), -4 - r.uniform(0, 4)) for j in range(12)], (hill(norm(band(rate(_raw(SC + "treecreak_%d.wav" % (1, 3, 1)[i]), .5), 60, 2000), 0)[:int(1.6 * SR)], .5), .1, -5)), .03, .3)
    return many(3, one)


@sound("ship.launch", spread=.03, far=40, kind="long", bus="World", **at(-20))
def launch():
    """Her stem strikes the water: a deep broad splash, and the wave that goes out from it."""
    return many(3, lambda i: fade(far(lay(3.2, (splash(i, .4), 0, 0), (splash(i + 1, .3), .07, -2), (strike(rate(ref("impactSoft_heavy_00%d.ogg" % i, -14), .22), .8), 0, -2), (sea(i, .8, 2.4), .3, -4)), 1.4, -14, 2400, i), .003, .9))


@sound("ship.sail", spread=.03, far=16, kind="long", bus="World", **at(-25))
def sail():
    """The sail is let fall, runs down, and fills with one clap."""
    return many(3, lambda i: fade(lay(2.9, *[(rate(highpass(ref(SH + "luff_%d.wav" % (1 + (2 * i + j) % 8), -40), 90), .8 - .04 * j), .05 + .3 * j, -6 + j) for j in range(4)], (hill(creaky(i, .85, .5, 200, 3500), .4), .05, -7), (rate(ref(SH + "flag_%s.wav" % ("6", "8", "4")[i], -40), .6)[:int(1.2 * SR)], 1.35, 0), (lowpass(strike(ref("impactSoft_heavy_00%d.ogg" % i, -14), .16), 420), 1.38, -2), (hill(creaky(i + 1, .65, .7), .3), 1.7, -9)), .01, .5))


@sound("ship.crack", spread=.05, far=18, kind="hit", bus="World", **at(-23))
def crack_():
    """A gust fills her hard: one short clap of wool."""
    return many(4, lambda i: fade(lay(.7, (rate(ref(SH + ("flag_6", "flag_8", "flag_4", "flag_3a")[i] + ".wav", -40), .7)[:int(.5 * SR)], 0, 0), (lowpass(strike(ref("impactSoft_heavy_00%d.ogg" % i, -14), .12), 600), .01, -1), (snap(i % 4) * .5, .012, -8)), .004, .25))


@sound("ship.shipoars", spread=.04, far=12, kind="long", bus="World", **at(-27))
def shipoars():
    """The oars drawn in over the wale, and laid down."""
    def one(i): r = np.random.default_rng(i); return fade(lay(1.9, *[(hill(norm(band(rate(_raw(SC + "kcreak_%d.wav" % (1 + j % 3)), r.uniform(.8, 1.1)), 250, 3000), 0)[:int(.35 * SR)], .4), .02 + .11 * j, -8 - r.uniform(0, 4)) for j in range(5)], *[(hard(int(r.integers(0, 5)), r.uniform(.7, 1.0)), .45 + .95 * r.random() ** 1.2, -r.uniform(0, 10)) for _ in range(12)]), .01, .3)
    return many(3, one)


@sound("ship.spray", spread=.05, far=12, kind="long", bus="World", **at(-26))
def spray():
    """A slap at the stem, and the drops over the boards."""
    def one(i): r = np.random.default_rng(i); return fade(lay(1.6, (splash(i, .75), 0, 0), (bump(i, .4), 0, -7), *[(strike(rate(ref("impactPlank_medium_00%d.ogg" % int(r.integers(0, 5)), -16), r.uniform(2.2, 3.4)), .006), .28 + .8 * r.random() ** 1.3, -14 - r.uniform(0, 12)) for _ in range(34)]), .002, .5)
    return many(4, one)


@sound("ship.shove", spread=.04, far=10, kind="long", bus="World", **at(-27))
def shove_():
    """Shoved off: wood over stones, water let in under her."""
    def one(i): g = norm(np.concatenate([grit(i + j, .26, 200, 2800, .05) for j in range(4)]), 0); return fade(lay(1.9, (hill(g, .35, 1.0), 0, -2), (hard(i, .5), .02, -6), (hill(creaky(i, .8, .6), .4), .1, -9), (fade(sea(i, 1.0, 1.4), .3, .4), .4, -4)), .01, .5)
    return many(3, one)


@sound("ship.call", spread=.01, far=60, kind="long", bus="World", **at(-25))
def call():
    """A horn a good way off over water: she has heard, and comes."""
    import band as Bd
    def one(i):
        T = ("A2:q E3:h. | E3:h r:h", "E3:h. r:q | A2:q E3:h.", "A2:q E3:q A2:h | r:w")[i]; return fade(valley(lowpass(played(5.2, 90 + i, lambda q: (q.part("h", 0, 0, -8), q.play("h", "bonesoft", T, 1, .72)), 1.8).mean(1), 1500), 3.4, -3, 60, 1500, i), .02, 1.6)
    return many(3, one)


# ---------------------------------------------------------------- arms, silver, the smithy
@sound("arms.mace", spread=.05, kind="blow", bus="World", far=14, **at(-19))
def mace():
    """An iron head on a haft: short, heavy, flanged; no edge."""
    return many(5, lambda i: fade(lay(.4, (blow(i), 0, 0), (strike(rate(ref(F + "lowpunch_%d.wav" % (1 + (i + 3) % 9), -16), .75), .1), 0, -2), (middle(i, .75, .05), 0, -7), (cracked_(i), .004, -9)), .0005, .1))
def cracked_(i): return strike(rate(snap(i % 4), .6), .012)


@sound("arms.axe", spread=.05, kind="blow", bus="World", far=14, **at(-19.5))
def axe_():
    """A bearded axe bites: the edge first, then its weight."""
    def one(i): L = E.flesh(i + 2, -3, .12); return fade(lay(.4, *L, (strike(highpass(ref(W + AX[i], -16), 700), .025), 0, -6), (earth(i, 1.0), .004, -5)), .0005, .1)
    return many(5, one)


@sound("arms.knife", spread=.06, kind="blow", bus="World", far=9, **at(-22))
def knife():
    """A seax goes in: quick and quiet."""
    def one(i): L = E.flesh(i, -8, .06); return fade(lay(.26, *[(p, t, d - (4 if j == 1 else 0)) for j, (p, t, d) in enumerate(L)], (strike(highpass(ref(RC + "seax_%d.wav" % (1 + i % 4), -16), 1500), .03), 0, -7)), .0005, .07)
    return many(5, one)


@sound("trade.silver", spread=.04, kind="soft", bus="Effects", **at(-27))
def weighed():
    """Hacked silver laid in a scale pan, a piece at a time; the pan settles."""
    import raid
    def one(i): r = np.random.default_rng(i); return fade(lay(1.3, *[(lay(.3, (raid.ping(r.uniform(.6, .85), int(r.integers(0, 40))), 0, 0), (strike(highpass(ref(D + "metal_hit_0%d.ogg" % (1 + j % 5)), 2200), .012), 0, -5)), .02 + .17 * j + r.uniform(0, .05), -r.uniform(0, 6)) for j in range(4 + i % 2)], (sing([(1310, 0, 1), (2890, -6, .6)], .5, .09, i), .75, -13)), .002, .3)
    return many(4, one)


def work(sec, n, i, f):
    r = np.random.default_rng(i); L = []; t = .1
    while t < sec - .4: L += f(len(L), t, r); t += n * r.uniform(.94, 1.06)
    return L


@sound("smith.strike", spread=.02, kind="long", bus="World", far=20, **at(-25))
def strikes():
    """Four seconds at the anvil: heavy, light, heavy, light, and a turn of the iron between."""
    def one(i):
        hit_ = lambda j: lay(1.0, (strike(highpass(rate(ref("impactMetal_medium_00%d.ogg" % (j % 5), -16), .88), 250), .06), 0, 0), (sing([(1480, 0, 1), (2350, -3, .8), (3890, -6, .5), (5320, -10, .35)], .9, .11, j % 6), 0, -12), (hard(j, .8), 0, -8)); tap_ = lambda j: lay(.8, (strike(highpass(rate(ref("impactMetal_medium_00%d.ogg" % (j % 5), -16), 1.25), 400), .03), 0, -2), (sing([(1480, 0, 1), (2350, -3, .8), (3890, -6, .5)], .8, .16, j % 6), 0, -6))
        L = work(4.1, .62, i, lambda k, t, r: [(hit_(k), t, -r.uniform(0, 3)), (tap_(k + 1), t + .29 + r.uniform(-.02, .02), -9 - r.uniform(0, 3))] if (k // 2) % 4 != 3 else [(strike(highpass(ref(D + "metal_open_01.ogg") if os.path.exists(D + "metal_open_01.ogg") else ref(D + "metal_hit_02.ogg"), 700), .08), t + .1, -14), (tap_(k), t + .3, -12)]); return fade(far(lay(4.6, *L), .7, -16, 3000, i), .001, .5)
    return many(3, one)


@sound("smith.furnace", spread=.02, kind="long", bus="World", far=12, **at(-28))
def bellows():
    """Four seconds at the furnace: the bellows twice, the fire that roars up after them, copper shifted in the coals."""
    n = 4.6; f = furnace()[0]; return [fade(norm(lay(n, (f[int(a * SR):int((a + n) * SR)], 0, 0), (iron("metal_misc_01.ogg" if os.path.exists(D + "metal_misc_01.ogg") else "metal_hit_03.ogg", .8, .1), 2.2, -12)), 0), .25, .8) for a in (0.0, 4.0, 8.0)]


@sound("smith.clamp", spread=.02, kind="long", bus="World", far=9, **at(-31))
def clamp():
    """Four seconds at the charcoal clamp: earth laid on, a slow crackle within."""
    def one(i): r = np.random.default_rng(i); return fade(lay(4.6, *[(lay(.5, (earth(j, .8), 0, 0), (grit(i + j, .3, 300, 3500, .06), .01, -5)), .1 + .85 * j + r.uniform(0, .1), -r.uniform(0, 4)) for j in range(5)], *[(rate(snap(int(r.integers(0, 4))), r.uniform(.5, 1.4)), 4.2 * r.random(), -12 - r.uniform(0, 14)) for _ in range(40)], (norm(spun(band(_raw(RC + "flame_1.wav"), 50, 700), 4.4, .2 * i), 0), 0, -15)), .05, .7)
    return many(3, one)


if __name__ == "__main__":
    make(sys.argv[1:] or [n for n in RECIPES if RECIPES[n].__module__ == "__main__"])

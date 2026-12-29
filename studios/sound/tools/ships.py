"""The ships by their size (docs/state/boats.md; Angus, GD's list of 2026-12-29), Doug, SD's: crews from four oars to thirty, small and vast sails, a big hull in the swell, caulking, the lantern. `python ships.py ship.caulk ...`, no name = all.
Which of them plays is chosen by the ship he is aboard (ALSO in game/src/snd.gd, Ears tells which ship and how many men)."""
import sys
from named import *
from places import _raw
import new_effects as E
MINE_ = set(E.RECIPES)
LONG = dict(kind="long", bus="World")
def luff(i, r, lo=90): return rate(highpass(ref(SH + "luff_%d.wav" % (1 + i % 8), -40), lo), r)
def clap(i, r, sec=1.2): return rate(ref(SH + ("flag_6", "flag_8", "flag_4", "flag_3a")[i % 4] + ".wav", -40), r)[:int(sec * SR)]
def top(x): return float(np.argmax(np.abs(x))) / SR      # when it is loudest
def oak(i, r, sec, up=.35, lo=70, hi=1800): return hill(norm(band(rate(_raw(SC + ("treecreak_1.wav", "kcreak_1.wav", "treecreak_3.wav", "kcreak_2.wav", "kcreak_3.wav")[i % 5]), r), lo, hi), 0)[:int(sec * SR)], up, 1.1)
def soft(i, r, tail=.3): return strike(rate(ref("impactSoft_heavy_00%d.ogg" % (i % 5), -14), r), tail)
def rush(i, r, sec, up=.3): return hill(sea(i, r, sec), up, 1.3)


# ---------------------------------------------------------------- the oars: the game asks louder the more they are (0.35 + 0.08 a man), so the greater crews lie lower here
@sound("ship.stroke.4", kind="soft", bus="World", spread=.05, far=12, **at(-26.5))
def stroke4():
    """Four at the oars: each of them is heard."""
    return many(6, lambda i: fade(lay(1.35, *stroke(200 + i, 4, .97, .03, None)), .005, .3))


@sound("ship.stroke.8", kind="soft", bus="World", spread=.04, far=16, **at(-26))
def stroke8():
    """Eight, and they breathe with it."""
    return many(6, lambda i: fade(lay(1.5, *stroke(220 + i, 9, .92, .032, -15)), .005, .35))


@sound("ship.stroke.16", kind="soft", bus="World", spread=.03, far=26, **at(-27))
def stroke16():
    """Sixteen to twenty: one blow of wood, one breath, one long pull of water."""
    return many(6, lambda i: fade(far(lay(1.75, *stroke(240 + i, 17, .84, .035, -9), (rush(i, .9, 1.2), .12, -9)), .7, -18, 2600, i), .005, .45))


@sound("ship.stroke.30", kind="soft", bus="World", spread=.02, far=40, **at(-28.5))
def stroke30():
    """Thirty oars: the whole ship leaps under them, and the sea is torn along both her sides."""
    return many(6, lambda i: fade(far(lay(1.85, *stroke(260 + i, 28, .78, .04, -7), (soft(i, .4, .2), .05, -5), (rush(i, .7, 1.4), .1, -4), (oak(i, .6, .8, .3), .15, -14)), .9, -16, 2400, i), .005, .5))


# ---------------------------------------------------------------- the sails: a faering's cloth is a few arms wide, the great longship's a house's roof
@sound("ship.sail.small", spread=.04, far=10, **LONG, **at(-27))
def sail_small():
    """A little sail shaken out in one pull: quick, light, and full."""
    return many(3, lambda i: fade(lay(1.6, *[(luff(2 * i + j, 1.12 - .05 * j, 160), .02 + .2 * j, -7 + j) for j in range(3)], (hill(creaky(i, 1.2, .3, 300, 4000), .4), .02, -9), (clap(i, .92, .7), .68, 0), (thole(i), .8, -14)), .008, .3))


@sound("ship.sail.great", spread=.03, far=28, **LONG, **at(-24))
def sail_great():
    """A hundred square metres of wool: it falls in heavy folds, thunders, and takes the wind with a blow that goes through the ship."""
    def one(i): return fade(far(lay(4.3, *[(luff(3 * i + j, .62 - .02 * j, 50), .05 + .36 * j, -7 + .8 * j) for j in range(6)], (oak(i, .7, 1.4, .4, 120, 2600), .05, -9), (clap(i, .42, 1.8), 2.25, 0), (soft(i, .26, .5), 2.25 + top(clap(i, .42, 1.8)), -1), (oak(i + 1, .5, 1.3, .3), 2.5, -7), (clap(i + 1, .5, 1.2), 2.9, -10)), 1.0, -17, 2200, i), .02, .7)
    return many(3, one)


@sound("ship.furl.small", spread=.04, far=9, **LONG, **at(-28))
def furl_small():
    """Taken in by one man, over his arm."""
    return many(3, lambda i: fade(lay(1.4, *[(luff(i + 2 * j, 1.1, 180), .02 + .28 * j, -3 - 2 * j) for j in range(3)], (cloth(i, .35, 150), .55, -3), (hard(i, 1.1), .8, -6), (cloth(i + 1, .3, 150), .95, -8)), .01, .3))


@sound("ship.furl.great", spread=.03, far=24, **LONG, **at(-25))
def furl_great():
    """Many hands: the yard comes down by jerks, the wool is dragged together, the yard lies."""
    def one(i): return fade(lay(3.7, (hill(drag(i, 1.68, 300, 3000), .4, 1), 0, -8), *[(luff(2 * i + j, .64, 60), .05 + .42 * j, -2 - j) for j in range(5)], *[(oak(i + j, .75, .4, .4, 150, 2800), .1 + .55 * j, -9) for j in range(3)], (bump(i, .3), 2.1, 0), (soft(i, .3, .4), 2.1, -4), (hard(i, .45), 2.13, -5), *[(cloth(i + j, .5, 90), 2.3 + .27 * j, -4 - 2 * j) for j in range(3)]), .02, .5)
    return many(3, one)


@sound("ship.luff.small", spread=.06, far=9, kind="soft", bus="World", **at(-29))
def luff_small():
    """A small sail shivers: quick, thin."""
    return many(5, lambda i: fade(lay(.95, *[(luff(i + 3 * j, 1.15 - .06 * j, 170), .02 + .2 * j, -2 * j) for j in range(4)]), .01, .25))


@sound("ship.luff.great", spread=.05, far=24, kind="soft", bus="World", **at(-25.5))
def luff_great():
    """The great sail shakes: slow, heavy, and the mast feels it."""
    return many(5, lambda i: fade(lay(2.4, *[(luff(i + 3 * j, (.56, .5, .6, .53)[j], 45), .04 + .5 * j, -1.5 * j) for j in range(4)], *[(soft(i + j, .42, .15), .1 + .52 * j, -9) for j in range(3)], (oak(i, .55, .9, .3), .9, -12)), .015, .5))


@sound("ship.crack.great", spread=.04, far=34, kind="hit", bus="World", **at(-21.5))
def crack_great():
    """A gust strikes the great sail: a clap like a door in a hall, and everything in her takes the strain."""
    def one(i): c = clap(i, .45, 1.5); a = max(0, top(c) - .12); c = fade(c[int(a * SR):], .03, .3); t = top(c); return fade(far(lay(1.9, (c, 0, 0), (soft(i, .3, .35), t - .005, 0), (snap(i % 4) * .5, t, -9), (oak(i, .55, 1.1, .25), t + .12, -7), (thole(i), t + .2, -13)), .9, -16, 2300, i), .001, .5)
    return many(4, one)


# ---------------------------------------------------------------- a big hull in the swell
@sound("ship.creak.great", spread=.06, far=16, kind="long", bus="World", **at(-30))
def creak_great():
    """Twenty-five metres of clinker bend over a sea: it begins at the stem and goes aft, plank by plank."""
    return many(5, lambda i: fade(lay(2.0, *[(oak(i + j, .5 + .05 * ((i + j) % 3), .9, .45, 60, 1700), .02 + .36 * j, -3 * abs(j - 1)) for j in range(3)]), .05, .7))


def swell_(i, r, sec, depth): return fade(lay(sec, (hill(sea(i + 1, r * 1.1, 1.0), .8, 1.5), 0, -9), (soft(i, .3 * depth, .5), .72, 0), (splash(i, .55 * r), .74, -3), (rush(i, r, sec - 1.0, .12), .8, -4), (oak(i, .6 * r, 1.0, .3), .95, -8), (oak(i + 2, .55 * r, .9, .3), 1.4, -11), (bump(i, .3 * r), .73, -4)), .05, .7)
@sound("hull_dip", spread=.05, far=14, kind="long", bus="World", **at(-27.5))
def hull_dip():
    """A karve comes down off a wave: a thump under the boards, and foam along her."""
    return many(4, lambda i: swell_(i, 1.0, 2.6, 1.15))


@sound("hull_plunge", spread=.04, far=26, kind="long", bus="World", **at(-24.5))
def hull_plunge():
    """A longship comes down off a wave: a deep blow at the stem that is felt in the feet, the sea thrown aside on both hands, and the timbers answer one after another."""
    return many(5, lambda i: swell_(i, .72, 3.8, .85))


@sound("ship.beach.great", spread=.03, far=30, **LONG, **at(-22.5))
def beach_great():
    """A longship's keel on sand: she does not stop at once. A long hiss, deeper and deeper, then her whole weight."""
    def one(i):
        g = drag(i, 2.70, 60, 2000); g = g * np.interp(np.arange(len(g)) / len(g), [0, .05, .5, 1], [0, 1, .75, 0]); s = norm(band(rate(_raw(GEN + "hullslide_%d.wav" % (3, 1, 6)[i])[:int(2.6 * SR)], .55), 30, 700), 0); return fade(lay(4.2, (g, 0, -4), (s * np.interp(np.arange(len(s)) / len(s), [0, .06, .5, 1], [0, 1, .6, 0]), 0, 0), (soft(i, .26, .6), .02, -4), (rush(i, .8, 2.0, .2), .05, -7), (oak(i, .5, 1.2, .4), 1.5, -6), (bump(i, .27), 2.75, -5)), .008, .7)
    return many(3, one)


# ---------------------------------------------------------------- the yard, and her light
@sound("ship.caulk", spread=.06, far=12, kind="hit", bus="World", **at(-27.5))
def caulk():
    """Tarred wool driven into a seam: a wooden mallet on an iron, and the hull behind it. The seam sounds fuller for every blow."""
    return many(6, lambda i: fade(lay(.42, (strike(rate(ref("impactWood_heavy_00%d.ogg" % (i % 5), -16), 1.02 + .03 * (i % 3)), .06), 0, 0), (middle(i, .85, .02), 0, -7), (bump(i, .7), .001, -4), (cloth(i, .1, 500), .004, -13)), .0005, .1))


@sound("ship.lantern", spread=.04, far=7, kind="long", bus="World", **at(-34))
def lantern():
    """The lantern at her stern is lit: steel on flint twice, the wick takes, the horn pane is shut."""
    wick = lambda i: hill(norm(spun(band(_raw(RC + "flame_1.wav"), 150, 4500), .85, .2 * i), 0), .2, 1.2)
    F_ = lambda i: strike(highpass(rate(ref(RC + "stone_%d.wav" % (1 + i % 5), -18), 2.4), 1800), .02)
    return many(3, lambda i: fade(lay(2.1, (F_(i), .02, -2), (light(i, 2.1, .02), .022, -9), (F_(i + 1), .42, 0), (light(i + 1, 2.2, .02), .422, -8), (wick(i), .52, -7), (light(i + 2, 1.5, .03), 1.42, -6), (hard(i, 2.0), 1.425, -10)), .002, .3))


@sound("lantern_swing", spread=.08, far=5, kind="soft", bus="World", **at(-40))
def lantern_swing():
    """Its iron ring turns on the hook as she rolls."""
    return many(5, lambda i: fade(lay(.7, (hill(norm(band(rate(_raw(SC + "squeak_2.wav" if i % 2 else SC + "kcreak_3.wav"), 1.5 + .12 * i), 900, 6000), 0)[:int(.4 * SR)], .5, 1.2), 0, 0), (light(i, 1.8, .03), .15, -6)), .02, .15))


if __name__ == "__main__":
    make(sys.argv[1:] or [n for n in RECIPES if n not in MINE_])

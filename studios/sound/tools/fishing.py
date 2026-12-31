"""Fishing (docs/fishing.md): the float goes under, the line hums, one sits down.   `python fishing.py floatunder ...`, no name = all."""
import sys
from gear import *
import new_effects as E
from new_effects import hide
MINE_ = set(E.RECIPES)

BOWL = S + "runes/ref/bsb_drops_bowls/bsb_1385.flac"


@sound("floatunder", like="plop", up=5, kind="soft", spread=.03, far=16)
def floatunder():
    """The float goes under: water closes over it. One deep, round gulp out of a real drop in a bowl, two octaves down, a smaller one rising after it. Nothing else in the game sounds so."""
    e = sorted(events(BOWL, -22, .2, .05, 200), key=lambda q: -q[2])
    def one(i):
        d = [piece(BOWL, e[(i + j) % len(e)][0], e[(i + j) % len(e)][0] + .35, .001, .2) for j in (0, 2)]
        gulp = lowpass(rate(d[0], (.235, .250, .220)[i])[:int(.55 * SR)], 900); up = lowpass(rate(d[1], (.27, .30, .255)[i])[:int(.45 * SR)], 1500)
        wet = strike(band(ref(E.SP[(0, 5, 2)[i]], -16), 180, 1500), .12)
        return fade(lay(.95, (fade(norm(gulp, 0), .004, .3), 0, 0), (norm(wet, 0), .004, -12), (fade(norm(up, 0), .003, .2), .20 + .02 * i, -9)), .001, .25)
    return many(3, one)


@sound("linehum", kind="bed", bus="World", loop=1, like="plop", up=-3)
def linehum():
    """A wet line drawn tight through water: a low, breathing string, an octave and a fifth over it hardly there, and the water that runs off it. A loop; the game says how loud by how hard he draws."""
    n = int(4.0 * SR); t = np.arange(n) / SR; y = np.zeros(n); g = np.random.default_rng(77)
    for f, a in ((92, 1.0), (184, .42), (276, .30), (368, .10), (552, .07)):      # whole turns in four seconds, so that it closes on itself
        for d in (-.25, 0, .5): y += a * np.sin(TAU_ * (f + d) * t + g.uniform(0, 6.28)) * (1 + .22 * np.sin(TAU_ * (3.25 + g.integers(0, 4) * .25) * t + g.uniform(0, 6.28)))
    w = band(g.normal(0, 1, n + SR), 500, 2600)[SR // 2:SR // 2 + n]; k = int(.4 * SR); r = np.linspace(0, 1, k); w[:k] = w[:k] * r + band(g.normal(0, 1, n), 500, 2600)[:k] * (1 - r)
    return [norm(norm(y, 0) + norm(w, 0) * .10, 0)]


@sound("sit_down", like="take", up=-4, kind="soft", spread=.05)
def sit_down():
    """He sits down: cloth that folds, his weight on boards or grass, a breath of straw."""
    return many(3, lambda i: fade(lay(.6, (hide(i, .22, 700), 0, -6), (strike(lowpass(ref("footstep_grass_00%d.ogg" % i), 700), .10), .16, -2), (hide(i + 2, .18, 600), .24, -9)), .003, .12))


TAU_ = 6.283185307179586

if __name__ == "__main__": make(sys.argv[1:] or [n for n in E.RECIPES if n not in MINE_])

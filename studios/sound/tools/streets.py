"""What happens now and then in the places of chapter 2, and the last small animals the game asks for (docs/state/sound-names.md, "Places"; asked for by Angus, GD on 2026-12-29), Doug, SD's.
`python streets.py market_cry ...`, no name = all. Nobody says a word that can be understood: men's and women's made voices, cut and turned (`nonsense` in trolls.py)."""
import sys
from trolls import *
from places import _raw
import new_effects as E, raid as R, trolls as T
from raid import man_, outdoors, crowd
MINE_ = set(E.RECIPES)
W = dict(bus="World")


def sung(k, a, sec, r, bend): x = E.hush(band(_raw(E.GEN + "womanthin_%d.wav" % k), 160, 6500), 12)[int(a * SR):int((a + sec * r) * SR)]; return norm(fade(warp(rate(x, r), 1.0, bend), .03, .12), 0)
def steps(kind, i, n, gap, r=1.0, lo=120, hi=6000):
    g = np.random.default_rng(i); f = lambda j: strike(band(rate(ref(kind % int(g.integers(0, 5)), -18), r * g.uniform(.93, 1.07)), lo, hi), .09); return [(f(j), gap * j * 1.0 + g.uniform(-.02, .02) + .03, -9 * abs(j / max(1, n - 1) - .5) - g.uniform(0, 3)) for j in range(n)]


# ================================================================ Steinborg, by day and by night
@sound("market_cry", kind="long", spread=.05, far=22, **W, **at(-24))
def market_cry():
    """Somebody has something to sell: the same three notes he has called since he was a boy; and a woman two stalls on."""
    M = (("1yell4", "1yell8"), ("3yell2", "1yell10"), ("3yell14", "1yell9"))
    def one(i):
        if i < 3: a, b = (man_(M[i][0], (.98, .92, 1.04)[i], body=2, b=.2), man_(M[i][1], (.98, .92, 1.04)[i], body=2)); L = [(warp(b, 1.0, 1.06), 0, -2), (warp(b, 1.12, 1.1), .42, -3), (warp(a, 1.0, .8, 1.4), .84, 0)]
        else: k, a = ((1, 2.6), (3, .3), (6, 4.6))[i - 3]; L = [(sung(k, a, .34, 1.02, 1.0), 0, -2), (sung(k, a + .9, .36, 1.12, 1.0), .4, -3), (sung(k, a + 1.6, .8, 1.02, .84), .8, 0)]
        return fade(E.far(lowpass(lay(2.4, *L), 4200), 1.3, -9, 2600, i), .01, .5)
    return many(6, one)


@sound("quay_load", kind="long", spread=.05, far=18, **W, **at(-25))
def quay_load():
    """A load comes ashore: the pawl of the crane clicks round, the rope complains, and it is set down on the planks."""
    def one(i):
        g = np.random.default_rng(i); n = 9 + 2 * i; L = [(strike(rate(cut("clack_%d" % (1 + j % 2)), 1.1), .03), .03 + .21 * j + g.uniform(-.015, .015), -7 - 2 * g.random()) for j in range(n)]; t = .21 * n + .5
        return fade(outdoors(lay(t + 1.6, *L, (hill(norm(oak(i, .9, t, .8, 160, 2600), 0), .8, 1.0), .1, -9), (soft(i, .5, .3), t, 0), (R.plank(i, .6, .12), t + .01, -3), (R.plank(i + 1, .75, .1), t + .16, -8), (norm(highpass(rustle(i, .4, 500, 5000, .3), 400), 0), t + .3, -16)), -14, 1.4, i), .003, .4)
    return many(4, one)


@sound("quay_call", kind="long", spread=.05, far=26, **W, **at(-25.5))
def quay_call():
    """A ship calls to the quay, and the quay answers."""
    A = (("1yell8", "3yell5", .9, 1.0), ("3yell4", "1yell2", 1.02, .88), ("1yell12", "3yell9", .95, .92), ("2yell9", "1yell14", .86, 1.0))
    def one(i): a, b, p, q = A[i]; return fade(lay(3.4, (outdoors(warp(man_(a, p, body=2, b=.2), 1.0, .9), -7, 1.8, i), 0, 0), (outdoors(lowpass(man_(b, q, body=2, b=.2), 2600), -3, 2.0, i + 1), 1.5 + .15 * i, -6)), .004, .6)
    return many(4, one)


@sound("night_watch", kind="long", spread=.03, far=30, **W, **at(-26))
def night_watch():
    """The watchman goes his round: a staff on the cobbles, three times, and one long call that all is quiet."""
    def one(i):
        k = lambda j: norm(lay(.5, (strike(rate(cut("clack_%d" % (1 + j % 2)), .72), .05), 0, 0), (strike(rate(ref("footstep_concrete_00%d.ogg" % (j % 5), -18), .6), .05), 0, -5), (iron("metal_hit_01.ogg", 1.1, .03), .001, -16)), 0)
        v = lowpass(warp(norm(np.concatenate([man_(("1yell4", "3yell2", "3yell1")[i], .74, body=3, b=.1), np.zeros(1)]), 0), 1.0, .86, 1.2), 2400); return fade(E.far(lay(5.2, (k(i), 0, 0), (k(i + 1), .62, -1), (k(i + 2), 1.24, 0), (v, 2.1, -2)), 2.4, -5, 2000, i), .001, 1.2)
    return many(3, one)


@sound("loom_far", kind="long", spread=.05, far=9, **W, **at(-31))
def loom_far():
    """Behind a wall somebody weaves: the shed is changed, the sword beats the weft up, twice, and again."""
    def one(i):
        g = np.random.default_rng(i); L = []; t = .05
        for j in range(4 + i % 2):
            L += [(strike(rate(cut("clack_%d" % (1 + j % 2)), .8), .03), t, -9), (strike(norm(highpass(ref(E.U_cloth(j)), 300)[:int(.2 * SR)], 0), .1), t + .12, -11), (R.plank(j, .9, .05), t + .52, -1), (R.plank(j + 1, .92, .05), t + .74, -3)]; t += 1.28 + g.uniform(-.08, .1)
        return fade(E.far(lowpass(lay(t + .3, *L), 1500), .7, -10, 1400, i), .004, .3)
    return many(4, one)


@sound("neighbours", kind="long", spread=.04, far=8, **W, **at(-32))
def neighbours():
    """Two talk over a fence: he says something, she knows better, he laughs a little through his nose."""
    M = lambda k, s: T.nonsense("menlow_%d" % k, *E.loudest("menlow_%d" % k, 1.9, 1, 120)[0][:2], s, 1.0, .08); F = [rate(q, 1 / .86) for q in T.tussar_wife()]
    def one(i): a, b, c = M(1 + i, i), F[i], M(1 + (i + 3) % 8, i + 9); ta = len(a) / SR + .2; tb = ta + len(b) / SR + .3; return fade(E.far(lowpass(lay(tb + 2.4, (norm(a, 0), 0, 0), (norm(b, 0), ta, -1), (norm(c, 0), tb, -3)), 3000), .5, -14, 2600, i), .02, .4)
    return many(5, one)


# ================================================================ Skuggaby and Rimfonn
@sound("skuggaby_market", kind="bed", bus="World", loop=1, **at(-32))
def skuggaby_market():
    """Trade in the blue dusk: low voices under a roof, furs laid over each other, a scale, silver on wood, a kettle that never quite boils. Nobody calls out here."""
    from places import ring, lev, murmur, scatter, ringroom, gusty, embers, windy
    n = 28; fur = [norm(lowpass(highpass(ref(E.U_cloth(i)), 150), 1800), 0) for i in range(4)]; coin = [light(i, 1.5, .08) for i in range(3)]; tap = [R.plank(i, .8, .07) for i in range(3)]; snow = [lowpass(norm(_raw(E.S + "weather/ref/cut/snowA_%d.wav" % i), 0), 2600) for i in range(1, 6)]
    return ring((lev(lowpass(murmur(("inn_4", "market_4", "inn_5", "market_6"), n, 171, 120, 2200), 1500) * gusty(n, 172, 2.6, .5)), 0), (lev(ringroom(scatter(n, [(fur, 14, -5, 8), (coin, 9, -14, 8), (tap, 8, -9, 8), (snow, 16, -8, 8)], 173), .5, -12, 1800)), -5), (embers(n, 174, 40), -9), (windy(n, 8, 60, 400, .3, .8), -8))


@sound("door_warm", kind="long", spread=.05, far=9, **W, **at(-28))
def door_warm():
    """A door opens on the snow: for two breaths there are voices, a fire, somebody who laughs; and it is shut again, and still."""
    def one(i):
        from places import murmur
        v = murmur(("inn_3", "inn_4", "inn_5"), 4.0, 180 + i, 140, 3600); t = np.arange(len(v)) / SR; o = np.interp(t, [0, .35, .8, 2.5, 2.75, 2.8, 4], [.02, .1, 1, .9, .3, .015, .01]); v = lowpass(v, 420) * (1 - o) * .12 + v * o
        s = lambda r, a: norm(oak(i + a, r, .7, .5, 200, 3000), 0)
        return fade(E.far(lay(4.2, (norm(v, 0), .1, -2), (s(1.0, 0), .1, -9), (s(1.15, 1), 2.1, -10), (R.plank(i, .6, .15), 2.78, 0), (soft(i, .8, .1), 2.78, -4), (strike(rate(cut("clack_1"), 1.4), .02), 2.95, -8), (norm(lowpass(rate(C.tussar_laugh()[i % 3], 1.5), 2600), 0), 1.3, -8)), .5, -16, 2000, i), .02, .5)
    return many(3, one)


@sound("snow_steps", kind="long", spread=.05, far=8, **W, **at(-32))
def snow_steps():
    """Somebody goes by between the houses: packed snow squeaks under each foot."""
    def one(i):
        g = np.random.default_rng(i); L = [(norm(fade(rate(_raw(E.S + "weather/ref/cut/snowA_%d.wav" % (1 + int(g.integers(0, 5)))), g.uniform(.95, 1.2)), .004, .05), 0), .1 + .56 * j + g.uniform(-.02, .02), -14 * abs(j / 6 - .5) - 2 * g.random()) for j in range(7)]
        return fade(E.far(lay(4.6, *L), .4, -18, 2600, i), .01, .4)
    return many(4, one)


@sound("snow_gust", kind="long", spread=.05, far=40, **W, **at(-28))
def snow_gust():
    """A gust comes over the open snow: one hears it before it is there, then dry snow runs hissing past at the height of the knee, and it is gone over the edge."""
    def one(i):
        x = steady(band(_raw(E.GEN + "snowwind_%d.wav" % (1 + 2 * i)), 90, 3000), .7)[int(.3 * SR):]; n = int(6.0 * SR); x = np.resize(x, n); t = np.arange(n) / SR; e = np.interp(t, [0, 1.8, 2.9, 3.6, 6.0], [.02, .25, 1, .75, .01]) ** 1.3
        h = norm(band(np.random.default_rng(i).standard_normal(n), 2600, 9500), 0) * np.interp(t, [0, 2.2, 3.1, 4.4, 6.0], [0, .05, 1, .35, 0]) * (1 + .4 * np.sin(2 * np.pi * 2.3 * t + 1.7 * np.sin(1.1 * t))); return fade(lay(6.0, (norm(x * e, 0), 0, 0), (norm(h, 0), 0, -9)), .3, 1.0)
    return many(4, one)


@sound("pole_rag", kind="long", spread=.05, far=9, **W, **at(-31))
def pole_rag():
    """The red rag on a pole over Rimfonn: it flutters, stops, flutters; and the pole knocks in its hole in the ice."""
    def one(i): return fade(lay(2.6, (norm(clap(i, 1.25, .9), 0), 0, 0), (norm(clap(i + 1, 1.4, .7), 0), 1.05, -4), (strike(rate(cut("clack_%d" % (1 + i % 2)), .9), .04), .5, -10), (strike(rate(cut("clack_%d" % (2 - i % 2)), .85), .04), 1.5, -12)), .02, .4)
    return many(4, one)


# ================================================================ the last small ones
def buzz(sec, hz, i, wob=.03):
    n = int(sec * SR); t = np.arange(n) / SR; r = np.random.default_rng(i); f = hz * (1 + wob * np.interp(t, np.arange(0, sec + .2, .07), r.normal(0, 1, int((sec + .2) / .07) + 1)[:len(np.arange(0, sec + .2, .07))])); p = np.cumsum(f) / SR
    return norm(sum(np.sin(2 * np.pi * h * p + h * h) / h ** (.75) for h in range(1, 18)) + .15 * r.standard_normal(n), 0)


@sound("bee", kind="soft", spread=.08, far=3, **W, **at(-36))
def bee():
    """A bumblebee comes past his ear, sits down on a flower and is still."""
    def one(i): s = (1.3, 1.0, 1.6, 1.2)[i]; x = lowpass(buzz(s, (168, 182, 160, 175)[i], i), 2600); t = np.linspace(0, 1, len(x)); x = warp(x, 1.04, .94); t = np.linspace(0, 1, len(x)); return fade(x * np.interp(t, [0, .45, .8, .93, 1], [.05, 1, .5, .4, 0]), .05, .05)
    return many(4, one)


@sound("hopper", kind="soft", spread=.1, far=3, **W, **at(-37))
def hopper():
    """A grasshopper leaps: a tick of the legs, and dry wings."""
    def one(i):
        n = int(.22 * SR); t = np.arange(n) / SR; w = band(np.random.default_rng(i).standard_normal(n), 3500, 11000) * (.5 + .5 * np.sign(np.sin(2 * np.pi * (62 + 6 * i) * t))) * np.interp(t, [0, .02, .12, .22], [0, 1, .5, 0]); return fade(lay(.3, (claw(np.random.default_rng(i), .003), 0, -2), (norm(w, 0), .01, -4)), .0005, .03)
    return many(5, one)


@sound("robin", kind="soft", spread=.04, far=9, **W, **at(-31))
def robin():
    """A robin says a line of its song, thin and clear, and waits."""
    def one(i): k = 1 + i % 3; a, b = E.loudest("robin_%d" % k, 1.8, 2, 1500)[i // 3 if i // 3 < 2 else 0][:2]; return fade(norm(highpass(clip("robin_%d" % k, a, b, 1.0, 1500, 7800, 14, .03, .2), 1500), 0), .02, .2)
    return many(5, one)


@sound("wagtail", kind="soft", spread=.05, far=8, **W, **at(-32))
def wagtail():
    """A wagtail over the shore stones: tsi-lit, and once more as it dips."""
    def ch(f0, f1, sec, i): n = int(sec * SR); u = np.arange(n) / n; f = f0 + (f1 - f0) * u ** .7; p = 2 * np.pi * np.cumsum(f) / SR; return (np.sin(p) + .18 * np.sin(2 * p) + .05 * np.random.default_rng(i).standard_normal(n)) * np.sin(np.pi * u) ** .6
    def one(i): g = np.random.default_rng(i); q = lambda t, d: [(ch(5200 * g.uniform(.96, 1.04), 6300, .055, i), t, d), (ch(6100 * g.uniform(.97, 1.03), 4300, .075, i + 1), t + .085, d - 1)]; return fade(E.far(lay(.9, *q(.01, 0), *(q(.42, -3) if i % 3 else [])), .25, -20, 6000, i), .003, .1)
    return many(5, one)


@sound("crab", kind="soft", spread=.1, far=3, **W, **at(-37))
def crab():
    """A crab goes sideways over the stones, and stops."""
    def one(i): g = np.random.default_rng(i); t = np.sort(np.concatenate([np.arange(11) * .036, np.arange(11) * .036 + .013])) + g.uniform(-.005, .005, 22); return fade(lay(.6, *[(strike(rate(claw(g, .004), g.uniform(.6, .9)), .006), abs(float(q)) + .005, -g.uniform(0, 9)) for q in t]), .001, .05)
    return many(5, one)


@sound("skitter", kind="soft", spread=.1, far=3, **W, **at(-38))
def skitter():
    """Eight thin legs over rock, close, in the dark."""
    def one(i): g = np.random.default_rng(40 + i); t = np.cumsum(g.exponential(.017, 34)); return fade(E.far(lay(.9, *[(strike(highpass(rate(claw(g, .0022), g.uniform(1.0, 1.5)), 2600), .003), float(q), -g.uniform(0, 14)) for q in t if q < .8]), .5, -16, 5000, i), .001, .1)
    return many(5, one)


@sound("bat_flit", kind="soft", spread=.08, far=5, **W, **at(-33))
def bat_flit():
    """One bat past his head: skin wings that beat eleven times a second, and a needle of a cry."""
    def one(i):
        n = int(.75 * SR); t = np.arange(n) / SR; w = band(np.random.default_rng(i).standard_normal(n), 180, 2600) * np.maximum(0, np.sin(2 * np.pi * (11 + i) * t)) ** 2.2 * np.interp(t, [0, .3, .75], [.1, 1, .02]); u = np.arange(int(.03 * SR)) / SR; q = np.sin(2 * np.pi * (9500 * u - 40000 * u ** 2)) * np.hanning(len(u))
        return fade(E.far(lay(.9, (norm(w, 0), 0, 0), (q, .18, -17), (q, .27, -20)), .7, -14, 4500, i), .01, .2)
    return many(4, one)


@sound("pick_ring", kind="hit", bus="Effects", spread=.04, **at(-19))
def pick_ring():
    """The pick on rock too hard for it: the point skips, the head rings, and it stings in the hands."""
    def one(i): return fade(lay(1.1, (strike(rate(ref(D + "metal_hit_0%d.ogg" % (1 + i)), .9), .12), 0, 0), (sing([(1420, 0, 1), (2310, -4, .8), (3890, -9, .5)], .9, .22, i), .002, -8), (claw(np.random.default_rng(i), .006), 0, -6), (soft(i, .9, .06), 0, -6), (pebbles(i, .5, 7, lambda t: 1 - t), .06, -16)), .0005, .25)
    return many(4, one)


if __name__ == "__main__":
    make(sys.argv[1:] or [n for n in RECIPES if n not in MINE_])

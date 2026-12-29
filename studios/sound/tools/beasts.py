"""Small beasts, dogs, cats, horses and birds (chapter 2, 2026-12-29), Doug, SD's. `python beasts.py dog cat ...`, no name = all."""
import sys
from places import *
from places import _raw
import new_effects as E
MINE = set(E.RECIPES)
TICK = {"kind": "call", "bus": "World"}


def said(L, lo, hi, quiet=12, fa=.02, fb=.14, air=None): return [norm(c if air is None else fade(far(c, 1.0, air, 3000, i), .002, .3), 0) for i, c in enumerate(clip(n, a, b, r, lo, hi, quiet, fa, fb) for n, a, b, r in L)]
def best(n, k, sec, lead=.25, lo=200, which=0): a, b = loudest(n + "_%d" % k, sec, which + 1, lo, lead)[which]; return a, b
def picks(n, ks, sec, r=1.0, lo=200, lead=.25): return [("%s_%d" % (n, k), *best(n, k, sec, lead, lo), r) for k in ks]
def barks(): return sorted(glob.glob(FL_ + "cut/bark_*.wav"))
FL_ = S + "flesh/ref/"


# ---------------------------------------------------------------- dogs, cats, horses, pigs
@sound("dog", spread=0.05, far=16, **at(-25), bus="World")
def dog():
    """A farm dog: once, twice, and it has said it."""
    def one(i):
        B = barks(); r = np.random.default_rng(40 + i); q = (.7, .78, .64, .84, .72)[i]; L = []; t = 0.0
        for _ in range(1 + i % 3): x = rate(ref(B[int(r.integers(0, len(B)))], -20), q * r.uniform(.97, 1.04)); L.append((fade(bell(x, 420, 4, 1.0), .002, .06), t, -r.uniform(0, 3))); t += len(x) / SR + r.uniform(.05, .22)
        return fade(far(lay(t + .1, *L), 1.0, -16, 2800, i), .002, .3)
    return many(5, one)


@sound("dog_growl", spread=0.05, far=8, **at(-30), bus="World")
def dog_growl():
    """It does not like him: low, with the teeth in it."""
    return said(picks("doggrowl", (1, 3, 4, 6), 1.5, .92, 90), 70, 5000, 12, .06, .3)


@sound("dog_whine", spread=0.05, far=6, **at(-33), bus="World")
def dog_whine():
    """It wants something, or has missed somebody."""
    return said(picks("dogwhine", (1, 2, 4, 5), 1.0, 1.0, 400), 300, 7000, 16, .04, .25)


@sound("dog_pant", spread=0.04, far=4, **at(-39), bus="World")
def dog_pant():
    """It has run and is happy."""
    return said(picks("dogpant", (1, 2, 3), 1.7, 1.0, 400), 250, 7000, 8, .1, .3)


@sound("cat", spread=0.05, far=8, **at(-32), bus="World")
def cat():
    """A cat says something: the mouth opens and shuts again on one falling tone."""
    def one(i):
        n, a, b, r = (("catmeow_1", 0, .78, 1.3), ("catmeow_2", 1.12, 1.99, 1.05), ("catmeow_5", 0, .74, 1.42), ("catmeow_6", 0, .98, 1.24), ("catmeow_3", 1.2, 1.99, 1.3), ("catmeow_7", 0, .76, 1.36))[i]
        x = clip(n, a, b, r, 300, 7600, 18, .03, .16); x = warp(x, .9, .92, 1.0) if i % 2 else warp(x, 1.06, .86, 1.2); u = np.linspace(0, 1, len(x)); o = np.interp(u, [0, .12, .35, .6, 1], [0, .15, 1, .75, .05]); y = lowpass(x, 1000) * (1 - o) + bell(x, 1900, 5, 1.0) * o; return norm(y * np.interp(u, [0, .1, .4, .75, 1], [0, .55, 1, .7, 0]), 0)
    return many(6, one)


@sound("cat_purr", spread=0.04, far=2.5, **at(-41), bus="World")
def cat_purr():
    """A cat by a warm fire: in and out, never quite stopping."""
    def one(i):
        n = 3.6; t = np.arange(int(n * SR)) / SR; r = np.random.default_rng(i); f = 25.5 + 1.2 * np.sin(2 * np.pi * t / 1.7 + i); ph = np.cumsum(f) / SR; p = np.exp(-((ph % 1.0) / .16)); z = band(r.standard_normal(len(t)), 90, 1400) * p; b = np.sin(2 * np.pi * t / 1.75) > 0; w = np.convolve(np.where(b, 1.0, .62), np.hanning(3000) / np.hanning(3000).sum(), "same"); return fade(norm(bell(z, 240, 6, 1.0) * w, 0), .25, .5)
    return many(3, one)


@sound("cat_hiss", spread=0.05, far=6, **at(-32), bus="World")
def cat_hiss():
    """A cat with its back up: a spit, and the breath through its teeth."""
    def one(i):
        r = np.random.default_rng(i); n = int((.75, .6, .9)[i] * SR); t = np.arange(n) / SR; z = bell(bell(band(r.standard_normal(n), 1500, 10000), 3300 + 200 * i, 7, 1.2), 6200, 4, 1.4); y = z * np.minimum(1, t / .006) * np.interp(t / t[-1], [0, .05, .5, 1], [1, .6, .7, 0]) * (1 + .25 * np.interp(t, np.arange(0, 1, .03), r.normal(0, 1, 34))); return norm(lay(1.0, (y, 0, 0), (strike(rate(snap(i), .6), .008), 0, -8)), 0)
    return many(3, one)


@sound("horse", spread=0.05, far=14, **at(-28), bus="World")
def horse():
    """A horse blows through its nose and lets its lips flap."""
    def one(i):
        n, a, b, r = picks("horsesnort", (1, 2, 5, 6), 1.1, .92, 300, .2)[i]; x = clip(n, a, b, r, 120, 6000, 10, .03, .3); t = np.arange(len(x)) / SR; fl = 1 + .7 * np.sign(np.sin(2 * np.pi * (17 - 5 * t) * t)) * np.interp(t, [0, .3, .5, 1.3], [0, 0, 1, .7]); fl = np.convolve(fl, np.hanning(300) / np.hanning(300).sum(), "same"); return norm(x * fl, 0)
    return many(4, one)


def neighing(i):
    """A horse's call reckoned: it breaks up at once to its highest, holds, and shakes its way down; two tones that do not fit together, as in the living beast."""
    r = np.random.default_rng(i); n = (1.75, 1.5, 1.95)[i]; t = np.arange(int(n * SR)) / SR; u = t / n; f = np.interp(u, [0, .06, .3, .6, .85, 1], [620, 1150, 1060, 820, 560, 380]) * (1 + np.interp(u, [0, .25, .5, 1], [0, .015, .07, .1]) * np.sin(2 * np.pi * np.cumsum(np.interp(u, [0, 1], [9, 12.5])) / SR)); ph = np.cumsum(f) / SR; g = np.cumsum(f * .47) / SR
    y = sum(np.sin(2 * np.pi * h * ph) / h ** .8 for h in range(1, 8)) + .8 * sum(np.sin(2 * np.pi * h * g) / h ** .7 for h in range(1, 14)); y = np.tanh(y * .8) + .35 * band(r.standard_normal(len(t)), 700, 5000); y = bell(bell(bell(band(y, 250, 6500), 1100, 8, 1.4), 2400, 6, 1.6), 600, 3, 1.0); e = np.interp(u, [0, .05, .35, .75, 1], [0, 1, .9, .55, 0]) * (1 + .3 * np.sin(2 * np.pi * np.cumsum(np.interp(u, [0, 1], [9, 12.5])) / SR + .6)); return norm(y * e, 0)


@sound("horse_call", spread=0.05, far=26, **at(-24), bus="World")
def horse_call():
    """A horse calls to another."""
    return many(3, lambda i: fade(far(lay(2.6, (neighing(i), 0, 0), (hill(norm(band(rate(cre("breath"), .8), 300, 4000), 0)[:int(.5 * SR)], .2, 1.4), 1.7, -14)), 1.4, -13, 2600, i), .004, .5))


@sound("horse_step", kind="step", bus="World", spread=0.08, far=10, **at(-33))
def horse_step():
    """One hoof on a trodden road."""
    return many(8, lambda i: fade(lay(.26, (strike(rate(ref("footstep_concrete_00%d.ogg" % (i % 5)), .6 + .02 * (i % 3)), .06), 0, 0), (earth(i, .8), 0, -3), (grit(i, .12, 900, 4500, .01), .015, -14)), .001, .06))


@sound("pig", spread=0.05, far=10, **at(-30), bus="World")
def pig():
    """A pig about its business: two or three grunts through the snout."""
    return said(picks("pig", (1, 2, 3, 5, 6), 1.2, .95, 250), 130, 5000, 16, .02, .2)


@sound("pig_squeal", spread=0.05, far=20, **at(-25), bus="World")
def pig_squeal():
    """A pig that somebody has caught, or that runs."""
    return said(picks("pigsqueal", (1, 2, 4), .95, 1.12, 700), 400, 7000, 16, .02, .2, -16)


@sound("reindeer", spread=0.05, far=10, **at(-31), bus="World")
def reindeer():
    """A reindeer among others: a hoarse grunt, and the click of its feet as it goes."""
    def one(i):
        n, a, b, r = picks("puffin", (2, 5, 1, 2), .42, .66, 250, .2)[i]; g = clip(n, a, b, r, 90, 2600, 14, .02, .12); return fade(lay(1.4, (g, .05, 0), *([(rate(g, 1.06), .62, -4)] if i % 2 else []), *[(strike(rate(snap(j), .75), .006), .5 + .22 * j, -15 - j) for j in range(3)]), .01, .25)
    return many(4, one)


@sound("seal", spread=0.05, far=22, **at(-27), bus="World")
def seal():
    """A seal on a skerry: it groans and sings through its nose."""
    return said((("seal_2", 1.4, 3.7, .84), ("seal_4", 1.9, 3.8, .86), ("seal_5", 1.4, 2.6, .8), ("seal_8", 0.0, 1.35, .82), ("seal_6", .75, 2.45, .8)), 160, 4200, 16, .08, .35, -11)


# ---------------------------------------------------------------- the small ones
@sound("fox", spread=0.05, far=26, **at(-27), bus="World")
def fox():
    """A fox at dusk: three hoarse barks and quiet."""
    return said((("foxbark_4", .85, 2.75, .95), ("foxbark_1", 0.0, .75, .92), ("foxbark_6", 1.5, 2.75, .95), ("foxbark_3", .1, 1.1, .96)), 450, 6000, 18, .01, .15, -12)


@sound("squirrel", spread=0.06, far=14, **at(-31), bus="World")
def squirrel():
    """A squirrel scolds from its branch."""
    return said((("squirrel_1", .2, 1.4, 1.35), ("squirrel_4", .1, 2.0, 1.3), ("squirrel_6", .1, .9, 1.4), ("squirrel_2", .2, 1.6, 1.3)), 700, 8000, 18, .004, .1)


@sound("hedgehog", spread=0.06, far=4, **at(-39), bus="World")
def hedgehog():
    """A hedgehog noses through leaves: it snuffles louder than it is big."""
    def one(i):
        r = np.random.default_rng(i); L = [(norm(band(hill(norm(band(rate(cre("breath"), 1.5 + .2 * r.random()), 700, 6500), 0)[:int(.13 * SR)], .35, 1.2), 600, 6500), 0), .1 + .24 * j + r.uniform(0, .07), -r.uniform(0, 6)) for j in range(6)]; return fade(lay(1.9, *L, (rustle(i, 1.5, 1500, 9000, .5), .1, -11)), .02, .25)
    return many(4, one)


@sound("mouse", spread=0.06, far=5, **at(-38), bus="World")
def mouse():
    """A mouse: a thread of a squeak, and off through the straw."""
    def one(i):
        r = np.random.default_rng(i); L = []
        for j in range(1 + i % 3):
            m = int(r.uniform(.03, .07) * SR); u = np.linspace(0, 1, m); f = r.uniform(5200, 6800) * (1 + .12 * np.sin(np.pi * u) - .08 * u); L.append((np.sin(2 * np.pi * np.cumsum(f) / SR) * np.sin(np.pi * u) ** .8, .02 + .11 * j, -3 * j))
        return fade(lay(.7, *L, (rustle(i, .35, 2500, 10000, .3), .3, -10)), .002, .12)
    return many(5, one)


@sound("frog_call", spread=0.06, far=10, **at(-34), bus="World")
def frog_call():
    """One frog by itself at the water's edge."""
    return said((("frogs_5", .4, 1.3, .8), ("frogs_1", 2.0, 2.9, .76), ("frogs_3", 4.0, 5.0, .84), ("frogs_4", 6.0, 6.9, .78)), 300, 5000, 14, .02, .12)


@sound("scuttle", kind="soft", bus="World", spread=0.07, far=5, **at(-38))
def scuttle():
    """Something small runs over ground, close by the wall."""
    def one(i):
        g = np.random.default_rng(i); L = []; t = .01
        while t < .75: L.append((highpass(claw(g, .004), 2200), t, -g.uniform(0, 7) - 10 * abs(t / .75 - .4))); t += g.uniform(.022, .05)
        return fade(lay(.9, *L, (rustle(i, .6, 2500, 9000, .4), .05, -12)), .002, .12)
    return many(4, one)


@sound("flutter", kind="soft", bus="World", spread=0.06, far=9, **at(-32))
def flutter():
    """A small bird, or three, up from the ground: wings too quick to count."""
    def one(i):
        r = np.random.default_rng(i); L = []
        for b in range(1 + i % 3):
            t = .02 + .07 * b; gap = r.uniform(.042, .055)
            for j in range(int(.75 / gap)): L.append((norm(highpass(ref(E.U_cloth(j + b)), 700)[:int(.045 * SR)] * np.hanning(int(.045 * SR)), 0), t + j * gap, -14 * (j * gap / .75) - r.uniform(0, 3) - 2 * b))
        return fade(lay(1.1, *L), .002, .2)
    return many(4, one)


# ---------------------------------------------------------------- birds
@sound("skylark", kind="long", bus="World", spread=0.03, far=30, **at(-31))
def skylark():
    """A lark high over a field: it does not draw breath."""
    return [norm(fade(far(band(E.gen("skylark_%d" % k, a, a + 6.0, 1800, 9000, .4, .9, 16), 1900, 9000), 1.0, -17, 5000, i), .4, 1.2), 0) for i, (k, a) in enumerate(((2, .3), (3, 1.0), (4, .2), (6, .8)))]


@sound("swallow", spread=0.05, far=18, **at(-31), bus="World")
def swallow():
    """Swallows pass: quick bright twitter, a rattle at the end."""
    def one(i):
        r = np.random.default_rng(50 + i); L = []; t = .02
        for j in range(int(r.integers(6, 11))):
            m = int(r.uniform(.035, .075) * SR); u = np.linspace(0, 1, m); a, b = r.uniform(3200, 5200), r.uniform(4200, 7000); f = a + (b - a) * (np.sin(np.pi * u) if j % 2 else u); x = (np.sin(2 * np.pi * np.cumsum(f) / SR) + .25 * np.sin(4 * np.pi * np.cumsum(f) / SR)) * np.sin(np.pi * u) ** .7; L.append((x, t, -r.uniform(0, 7))); t += m / SR + r.uniform(.015, .075)
        m = int(.28 * SR); u = np.arange(m) / SR; z = band(np.random.default_rng(i).standard_normal(m), 3000, 7000) * np.maximum(0, np.sin(2 * np.pi * 34 * u)) ** 2 * np.linspace(1, .4, m)
        return fade(far(lay(t + .5, *L, *([(z, t + .02, -9)] if i % 2 else [])), 1.0, -13, 4500, i), .002, .3)
    return many(5, one)


@sound("jackdaw", spread=0.05, far=24, **at(-29), bus="World")
def jackdaw():
    """Jackdaws about a tower: short, bright, a little surprised."""
    return said((("jackdaws_5", 0.0, .75, 1.12), ("jackdaws_5", .95, 2.55, 1.15), ("jackdaws_2", 0.0, 1.3, 1.0), ("jackdaws_3", .7, 1.45, 1.05), ("jackdaws_6", 3.1, 3.9, 1.1)), 400, 7500, 14, .006, .12, -11)


@sound("pigeon", kind="long", bus="World", spread=0.04, far=12, **at(-34))
def pigeon():
    """A dove on a roof ridge."""
    return [norm(fade(far(band(E.gen("pigeon_%d" % k, a, b, 180, 1400, .06, .3, 16), 200, 1400), .8, -17, 2500, i), .05, .4), 0) for i, (k, a, b) in enumerate(((4, .1, 3.6), (3, .3, 4.2), (6, .2, 3.6), (8, .5, 4.3), (7, .6, 4.4)))]


@sound("rooster", kind="long", bus="World", spread=0.04, far=45, **at(-24))
def rooster():
    """A cock crows; it is morning whatever anyone thinks."""
    return [norm(fade(far(clip("rooster_%d" % k, a, b, 1.0, 300, 7500, 12, .02, .2), 1.5, -11, 3000, i), .01, .5), 0) for i, (k, a, b) in enumerate(((2, .3, 2.7), (4, .1, 3.2), (6, 0.0, 2.0), (7, 0.0, 2.3)))]


@sound("duck", spread=0.05, far=16, **at(-29), bus="World")
def duck():
    """Ducks on a pond: a run of quacks that dies away."""
    return said((("ducks_1", 0.0, 1.5, 1.0), ("ducks_8", 0.0, 1.9, 1.0), ("ducks_4", 1.5, 3.0, .96), ("ducks_6", .1, 1.2, 1.04), ("ducks_5", 2.3, 3.6, 1.0)), 250, 7000, 14, .01, .15)


@sound("tern", spread=0.05, far=24, **at(-29), bus="World")
def tern():
    """A tern over its nest: harsh, thin, again and again."""
    def one(i):
        r = np.random.default_rng(i); L = []; t = .02
        for j in range(2 + i % 3):
            n = r.uniform(.16, .3); k = int(n * SR); u = np.linspace(0, 1, k); f = np.interp(u, [0, .25, 1], [3300, 4100, 3000]) * r.uniform(.95, 1.05); p = 2 * np.pi * np.cumsum(f) / SR; x = (np.sin(p) + .5 * np.sin(2 * p)) * (.45 + .55 * np.maximum(0, np.sin(2 * np.pi * 95 * u * n))) + .25 * band(r.standard_normal(k), 2500, 8000); L.append((norm(x * np.sin(np.pi * u) ** .5, 0), t, -r.uniform(0, 4))); t += n + r.uniform(.08, .2)
        return fade(far(lay(t + .2, *L), 1.2, -13, 4500, i), .003, .3)
    return many(4, one)


@sound("eider", kind="long", bus="World", spread=0.04, far=22, **at(-30))
def eider():
    """Eiders on the swell: as if they had just been told something."""
    return [norm(fade(far(band(E.gen("eider_%d" % k, a, b, 220, 3500, .08, .3, 16), 240, 3500), 1.2, -14, 2600, i), .05, .5), 0) for i, (k, a, b) in enumerate(((3, .3, 1.8), (4, 1.4, 3.3), (1, 1.7, 2.9), (6, .8, 2.0), (3, 3.2, 4.7)))]


@sound("puffin", spread=0.05, far=12, **at(-31), bus="World")
def puffin():
    """Puffins under the turf: a low growl that goes up and down, like somebody sawing slowly."""
    return said((("puffin_1", .3, 2.5, .8), ("puffin_3", .5, 1.8, .78), ("puffin_5", .3, 2.2, .82)), 150, 3200, 14, .05, .3)


@sound("ptarmigan", spread=0.05, far=22, **at(-29), bus="World")
def ptarmigan():
    """A ptarmigan goes up out of the snow: a wooden rattle that slows down, and wings."""
    def one(i):
        r = np.random.default_rng(i); L = []; t = .02; gap = .036
        for j in range(26):
            m = int(.03 * SR); u = np.arange(m) / SR; x = bell(bell(band(r.standard_normal(m) * np.exp(-u / .004) + np.sin(2 * np.pi * 1050 * u) * np.exp(-u / .006), 400, 5000), 1100, 12, 3), 2300, 8, 3); L.append((norm(x, 0), t, -abs(j - 8) * .35 - r.uniform(0, 1.5))); t += gap; gap *= 1.045
        w = [(norm(highpass(ref(E.U_cloth(j)), 400)[:int(.06 * SR)] * np.hanning(int(.06 * SR)), 0), .05 + .062 * j, -9 - .7 * j) for j in range(16)] if i % 2 == 0 else []
        return fade(far(lay(t + .2, *L, *w), 1.0, -14, 3200, i), .002, .3)
    return many(4, one)


if __name__ == "__main__":
    make(sys.argv[1:] or [n for n in RECIPES if RECIPES[n].__module__ == "__main__"])

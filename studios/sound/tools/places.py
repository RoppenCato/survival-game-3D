"""The places of chapter 2 (2026-12-29), Doug, SD's: the south's city by day and night, the church, the castle, Skuggaby, the snow, the ice, the trolls' cave, orchard and pond.
`python places.py city_market church_bell ...`, no name = all. A bed is made to be heard at volume 1 in the middle of its place (`Ears.spot`)."""
import sys
from chapter2 import *
from chapter2 import _raw
import new_effects as E, chapter2 as C2
MINE = set(E.RECIPES)
SC = S + "ships/ref/cut/"


def spun(x, n, off=0.0, cross=1.2):
    """A clip made into a ring and laid out n seconds long, begun anywhere on it."""
    y = loop(x, min(cross, len(x) / SR / 4)); k = int(n * SR); return np.resize(np.roll(y, -int(off * len(y))), k)
def murmur(names, n, seed, lo=140, hi=5200, mix=1, back=-5):
    """Many people talking at once: several clips over each other at other speeds, one of them backwards, so that nobody says a word."""
    r = np.random.default_rng(seed); y = np.zeros(int(n * SR))
    for j, q in enumerate(names):
        x = steady(band(rate(_raw(G_ + q + ".wav"), r.uniform(.86, 1.08)), lo, hi), .8); x = x[int(.3 * SR):-int(.3 * SR)]
        if j % 3 == 1: x = x[::-1]
        y += spun(norm(x, 0), n, r.random()) * lin(back if j % 3 == 1 else 0) / rms_(x)
    return norm(y, 0)
def rms_(x): return float(np.sqrt(np.mean(norm(x, 0) ** 2))) + 1e-9
def gusty(n, seed, step=1.6, deep=.5):
    """Slow breaths of loudness that close on themselves after n seconds."""
    r = np.random.default_rng(seed); k = max(4, int(round(n / step))); v = np.clip(1 + r.normal(0, deep, k), .12, 2.2); t = np.arange(int(n * SR)) / SR / n * k; i = t.astype(int) % k; f = t - np.floor(t); f = f * f * (3 - 2 * f); return v[i] * (1 - f) + v[(i + 1) % k] * f
def scatter(n, L, seed, room_=None):
    """[(sound, how many times, dB, how much weaker the weakest)] strewn over a ring of n seconds."""
    r = np.random.default_rng(seed); k = int(n * SR); y = np.zeros(k)
    for S_, m, g, d in L:
        for j in range(m):
            x = S_[int(r.integers(0, len(S_)))]; x = rate(x, r.uniform(.92, 1.08)) * lin(g - r.uniform(0, d)); a = int((j + r.uniform(.1, .9)) / m * k); np.add.at(y, (a + np.arange(len(x))) % k, x)
    return y
def ringroom(y, sec, wet, dark=2600, seed=0):
    """An echo that goes round with the ring."""
    r = np.random.default_rng(60 + seed); m = int(sec * SR); h = lowpass(r.standard_normal(m) * np.exp(-6.9 * np.arange(m) / m), dark); h /= np.sqrt(np.sum(h ** 2)); H = np.fft.rfft(np.resize(np.pad(h, (0, max(0, len(y) - m))), len(y))); w = np.fft.irfft(np.fft.rfft(y) * H, len(y)); return y + w * lin(wet)
def ring(*parts): y = sum(p * lin(g) for p, g in parts); return [norm(y, -1.5)]
def lev(x): return x / (np.sqrt(np.mean(x ** 2)) + 1e-9) * .1            # every layer of a bed at one loudness, before its dB

G_ = GEN
def hard(i, r=1.0): return strike(rate(ref("impactPlank_medium_00%d.ogg" % (i % 5), -16), r), .1)
def bump(i, r=.5): return strike(lowpass(rate(ref("impactWood_heavy_00%d.ogg" % (i % 5), -16), r), 1500), .3)
def ropes(): return [norm(band(_raw(SC + n), 180, 4000), 0) for n in ("kcreak_1.wav", "kcreak_2.wav", "kcreak_3.wav", "treecreak_1.wav")]
def lapping(n, seed, lo=60, hi=2600):
    """Small water under planks: quiet water, let up and down."""
    x = steady(band(_raw(glob.glob(G_ + "hullwater_1.wav")[0]), lo, hi), .8); z = steady(band(_raw(G_ + "harbournight_3.wav"), 60, 350), .5); return lev(spun(x, n, .3) / rms_(x) * gusty(n, seed, .9, .55) + .4 * spun(z, n, .6) / rms_(z))
def windy(n, seed, lo=60, hi=1500, deep=.45, r=1.0): x = rate(_raw(S + "weather/ref/bsb_wind/bsb_0146.ogg")[int(6 * SR):int(40 * SR)], r); return lev(spun(steady(band(x, lo, hi), 1.0), n, .1 * seed, 2.0) * gusty(n, seed, 2.4, deep))
def embers(n, seed, how): r = np.random.default_rng(seed); return lev(spun(band(_raw(RC + "flame_1.wav"), 60, 2500), n, .2) * .5 + scatter(n, [([rate(snap(j), r.uniform(.6, 1.6)) for j in range(4)], how, -6, 26)], seed) * .6)
def feet(kind, seed, rr=1.0): r = np.random.default_rng(seed); g = .52 / rr; return lay(5.2, *[(strike(highpass(rate(ref("footstep_concrete_00%d.ogg" % int(r.integers(0, 5))), rr * r.uniform(.95, 1.05)), 180), .06), .2 + j * g, -14 * abs(j / 8 - .5) - r.uniform(0, 3)) for j in range(9)])


# ---------------------------------------------------------------- the south's city
@sound("city_harbour", kind="bed", bus="World", loop=1, **at(-28))
def city_harbour():
    """The city's harbour by day: water under the piers, ships that rub and creak, men at work, talk along the quay."""
    n = 26; return ring((lapping(n, 1), 0), (lev(murmur(("market_4", "market_8", "market_6"), n, 2, 160, 2600)), -5), (lev(ringroom(scatter(n, [(ropes(), 9, -9, 8), ([bump(i) for i in range(5)], 12, -4, 10), ([hard(i, .9) for i in range(5)], 14, -12, 12), ([strike(rate(ref("impactWood_medium_00%d.ogg" % i), .9), .06) for i in range(3)], 18, -14, 10)], 3), .9, -10)), -4))


@sound("harbour_night", kind="bed", bus="World", loop=1, **at(-34))
def harbour_night():
    """The harbour asleep: water, a hull against its fenders, a rope that draws tight."""
    n = 24; return ring((lapping(n, 5, 50, 1700), 0), (lev(ringroom(scatter(n, [(ropes(), 5, -8, 8), ([bump(i, .42) for i in range(5)], 7, 0, 10)], 6), 1.2, -8)), -5), (windy(n, 2, 80, 700), -10))


@sound("city_market", kind="bed", bus="World", loop=1, **at(-27))
def city_market():
    """The market at its fullest: many voices and not a word of them, wood on wood, crockery, scales."""
    n = 28; pots = [strike(rate(ref(D + "metal_hit_0%d.ogg" % i), .9), .1) for i in (1, 2, 3)] + [ref(D + "metal_hit_0%d.ogg" % i) for i in (4, 5)]
    return ring((lev(murmur(("market_1", "market_5", "market_7", "market_3", "market_8", "market_2"), n, 11, 150, 5600)), 0), (lev(ringroom(scatter(n, [([hard(i, 1.0) for i in range(5)], 26, -8, 12), (pots, 10, -13, 10), ([norm(highpass(ref(U_cloth(i)), 300), 0) for i in range(4)], 14, -14, 8)], 12), .7, -9)), -7))


@sound("city_street", kind="bed", bus="World", loop=1, **at(-31))
def city_street():
    """A street between tall houses: steps on stone, somebody talking behind a shutter, a hammer some yards off."""
    n = 26; h = [far(strike(rate(ref("impactWood_medium_00%d.ogg" % (i % 3)), .8), .08), .9, -4, 2000, i) for i in range(3)]
    return ring((lev(murmur(("market_4", "market_6", "market_2"), n, 21, 170, 1800)), 0), (lev(ringroom(scatter(n, [([feet(0, j, .9 + .1 * j) for j in range(4)], 7, -4, 9), (h, 16, -14, 6), ([hard(i, .7) for i in range(3)], 3, -10, 6)], 22), 1.1, -7, 3200)), -3), (windy(n, 3, 80, 600), -10))


@sound("city_night", kind="bed", bus="World", loop=1, **at(-38))
def city_night():
    """The city by night: air between the roofs, a tavern some streets away, a single pair of feet."""
    n = 28; return ring((windy(n, 4, 70, 800, .35), 0), (lev(lowpass(murmur(("market_5", "market_1", "inn_4"), n, 31, 120, 900), 600) * gusty(n, 32, 3, .5)), -6), (lev(ringroom(scatter(n, [([lowpass(feet(0, 9), 2200)], 2, -4, 4), ([hard(i, .6) for i in range(3)], 2, -8, 6)], 33), 1.6, -5, 1800)), -9))


@sound("inn", kind="bed", bus="World", loop=1, **at(-29))
def inn():
    """A tavern full of people: talk, laughter that is only a sound, mugs on boards, the fire."""
    n = 26; mugs = [strike(lay(.2, (hard(i, 1.3), 0, 0), (hard(i + 1, 1.7), .012, -6)), .07) for i in range(5)]
    return ring((lev(ringroom(murmur(("inn_3", "inn_4", "inn_5", "market_1", "inn_2", "inn_3"), n, 41, 130, 3600), .5, -8, 2600)), 0), (lev(ringroom(scatter(n, [(mugs, 26, -4, 12), ([bump(i, .7) for i in range(4)], 8, -8, 8)], 42), .5, -8)), -6), (embers(n, 43, 50), -9))


def still(n, seed, lo, hi, tone=()):
    """The air of a great room: hardly a sound, but one hears that it is large."""
    r = np.random.default_rng(seed); k = int(n * SR); f = np.fft.rfftfreq(k, 1 / SR); s = 1 / np.maximum(f, 20) ** .9 * (1 / (1 + (lo / np.maximum(f, 1)) ** 4)) * (1 / (1 + (f / hi) ** 4))
    for a, g in tone: s = s * (1 + lin(g) * np.exp(-.5 * ((f - a) / (a * .02)) ** 2))
    return lev(np.fft.irfft(s * np.exp(1j * r.uniform(0, 6.28, len(f))), k) * gusty(n, seed, 2.5, .3))


@sound("church", kind="bed", bus="World", loop=1, **at(-39))
def church():
    """Within the church: high stone, a bench, somebody's steps far up the aisle, a flame."""
    n = 26; return ring((still(n, 51, 90, 900, ((146.8, 9), (220, 6), (293.7, 4))), 0), (lev(ringroom(scatter(n, [([lowpass(feet(0, 4, .8), 2600)], 2, -6, 5), ([hard(i, .6) for i in range(4)], 4, -4, 8), ([norm(highpass(ref(U_cloth(i)), 300), 0) for i in range(3)], 4, -12, 6)], 52), 3.2, 2, 2200)), -5))


@sound("castle", kind="bed", bus="World", loop=1, **at(-33))
def castle():
    """Up at the castle: wind over the wall, a banner, the city as a hum below."""
    n = 26; fl = [norm(band(_raw(SC + "flag_%s.wav" % q), 90, 3500), 0) for q in ("1", "2", "4", "6")]
    return ring((windy(n, 6, 70, 1600, .5), 0), (lev(scatter(n, [(fl, 9, -2, 8)], 61)), -6), (lev(lowpass(murmur(("market_1", "market_6", "market_8"), n, 62, 120, 700), 500)), -9), (lev(ringroom(scatter(n, [([lowpass(feet(0, 6, .85), 3000)], 2, -4, 4), ([strike(highpass(ref(D + "metal_hit_0%d.ogg" % i), 900), .05) for i in (2, 4)], 3, -16, 6)], 63), .9, -8)), -9))


# ---------------------------------------------------------------- the north
@sound("skuggaby", kind="bed", bus="World", loop=1, **at(-37))
def skuggaby():
    """Skuggaby: snow takes the edge off everything; roofs that settle, a door, talk and a fire behind the shutters, never a cold sound."""
    n = 30; tim = [far(lowpass(q, 1600), 1.2, -8, 1200, i) for i, q in enumerate(ropes())]
    return ring((windy(n, 7, 60, 420, .35, .8), 0), (lev(lowpass(murmur(("inn_4", "market_4", "inn_5"), n, 71, 110, 700), 420) * gusty(n, 72, 3.5, .6)), -8), (lev(ringroom(scatter(n, [(tim, 4, -4, 8), ([lowpass(bump(i, .8), 700) for i in range(4)], 5, -2, 8), ([lowpass(norm(_raw(S + "weather/ref/cut/snowA_%d.wav" % i), 0), 1800) for i in range(1, 6)], 9, -10, 8)], 73), .5, -12, 900)), -6), (lowpass(embers(n, 74, 60), 1500), -10))


@sound("warmhouse", kind="bed", bus="World", loop=1, **at(-33))
def warmhouse():
    """In from the cold: a fire that has burnt long, a pot that simmers, the wind outside where it belongs."""
    n = 26; r = np.random.default_rng(8); k = int(n * SR); pot = np.zeros(k)
    for t in r.random(420) * n:
        f = r.uniform(260, 900); m = int(.05 * SR); u = np.arange(m) / SR; x = np.sin(2 * np.pi * f * u * (1 + 5 * u)) * np.exp(-u / .012) * lin(-r.uniform(0, 22)); np.add.at(pot, (int(t * SR) + np.arange(m)) % k, x)
    return ring((embers(n, 81, 160), 0), (lev(pot * gusty(n, 82, 2.5, .5)), -11), (windy(n, 8, 60, 260, .5), -7), (lev(ringroom(scatter(n, [([lowpass(q, 1800) for q in ropes()], 4, -4, 8), ([hard(i, .9) for i in range(4)], 3, -6, 8)], 83), .4, -10)), -11))


@sound("snowfield", kind="bed", bus="World", loop=1, **at(-30))
def snowfield():
    """The open snow: wind with nothing in its way, and the dry snow that runs along the crust."""
    n = 30; e = gusty(n, 91, 2.6, .55); r = np.random.default_rng(9); w = np.zeros(int(n * SR))
    for j, q in enumerate(("snowwind_3", "snowwind_5", "snowwind_7")): x = steady(band(_raw(G_ + q + ".wav")[int(.4 * SR):int(7.4 * SR)], 80, 2600), .7); w += spun(x / rms_(x), n, .3 * j, 1.6)
    dry = lev(band(r.standard_normal(int(n * SR)), 2600, 8500) * np.maximum(np.roll(e, int(.4 * SR)) - .55, .04) ** 1.6); return ring((lev(w * e), 0), (windy(n, 9, 50, 900, .3), -2), (dry, -13))


@sound("fjord_ice", kind="bed", bus="World", loop=1, **at(-35))
def fjord_ice():
    """The frozen fjord: thin wind, and under it the ice, which speaks a long way off."""
    n = 30; far_ = [norm(lowpass(through_ice(np.pad(snap(j), (0, 200)), (500, 800, 1100)[j % 3]), 3500), 0) for j in range(4)]
    return ring((windy(n, 11, 120, 1500, .5, 1.1), 0), (lev(ringroom(scatter(n, [(far_, 7, -4, 10)], 111), 2.5, 0, 2400)), -6))


@sound("troll_deep", kind="bed", bus="World", loop=1, **at(-32))
def troll_deep():
    """The trolls' cave: warm stale air that moves as if the mountain breathed, stone that settles, drops into black water."""
    n = 32; k = int(n * SR); t = np.arange(k) / SR; b = .35 + .65 * np.clip(np.sin(2 * np.pi * t * 4 / n), 0, 1) ** 1.3 + .45 * np.clip(-np.sin(2 * np.pi * t * 4 / n), 0, 1) ** 2
    dr = [far(strike(rate(p, .8), .1), 2.6, 0, 2600, j) for j, p in enumerate((_raw(q)[:int(.5 * SR)] for q in sorted(glob.glob(GAME + "/new/drip_*.mp3"))[:3]))]; st = [lowpass(norm(_raw(G_ + "stonegrind_%d.wav" % j)[int(.4 * SR):int(1.5 * SR)], 0), 700) * np.hanning(int(1.1 * SR)) for j in (1, 2, 3)]
    return ring((still(n, 121, 40, 260, ((73.4, 8), (110, 5))) * b, 0), (lev(spun(steady(band(rate(_raw(G_ + "trollcave_6.wav"), .7), 50, 420), 1.0), n) * b), -4), (lev(ringroom(scatter(n, [([norm(d, 0) for d in dr], 9, -4, 12), (st, 4, -2, 8)], 122), 3.0, -3, 1500)), -8))


# ---------------------------------------------------------------- fields and ponds
@sound("bees", kind="bed", bus="World", loop=1, far=9, **at(-38))
def bees():
    """An orchard in flower, bees in it: each on its own note, coming and going."""
    n = 20; k = int(n * SR); r = np.random.default_rng(13); y = np.zeros(k); t = np.arange(k) / SR
    for j in range(22):
        f = r.uniform(170, 250) * (1 + .03 * (gusty(n, 200 + j, .35, .5) - 1)); m = max(1, round(np.mean(f) * n)); ph = np.cumsum(f) / SR; ph *= round(ph[-1]) / ph[-1]; e = np.maximum(gusty(n, 300 + j, 1.3, .9) - .7, 0) ** 1.5
        y += sum(np.sin(2 * np.pi * h * ph + r.uniform(0, 6)) / h ** 1.1 for h in range(1, 9)) * e * r.uniform(.2, 1)
    return ring((lev(band(y, 150, 3000)), 0))


@sound("frogs", kind="bed", bus="World", loop=1, far=14, **at(-36))
def frogs():
    """A pond on a warm night: frogs answering each other across it."""
    n = 24; a = steady(band(_raw(G_ + "frogs_3.wav")[int(.3 * SR):], 250, 4500), 1.0); b = steady(band(rate(_raw(G_ + "frogs_1.wav")[int(.3 * SR):], .84), 250, 4500), 1.0); return ring((lev(spun(a, n, 0) * gusty(n, 141, 3, .6)), 0), (lev(spun(b, n, .4) * gusty(n, 142, 3, .7)), -3), (lapping(n, 14, 80, 900), -14))


# ---------------------------------------------------------------- single sounds
def bell_(f, sec, seed, hard_=0.0, old=1):
    """A cast bell reckoned from what bells do: its tones [(against the strike note, dB, seconds to die)], each split in two by the metal's own unevenness, the clapper's knock before them."""
    P = [(.51, -9, 1.0), (1.0, -3, .62), (1.21, -2, .55), (1.53, -13, .38), (2.0, 0, .36), (2.55, -12, .2), (2.68, -11, .19), (3.02, -7, .17), (3.7, -15, .11), (4.18, -10, .1), (5.4, -14, .07), (6.75, -17, .05), (8.2, -20, .035)]; r = np.random.default_rng(seed); t = np.arange(int(sec * SR)) / SR; y = np.zeros(len(t))
    for q, g, d in P:
        g += hard_ * (q > 2.2) - 1.5 * r.random(); w = q * f * (1 + (r.normal(0, .004) if old else 0)); b = r.uniform(.25, .9) * q ** .3; T = d * sec * .42; y += lin(g) * np.exp(-t / T) * (np.sin(2 * np.pi * w * t + r.uniform(0, 6)) + .7 * np.sin(2 * np.pi * (w + b) * t + r.uniform(0, 6)))
    k = strike(highpass(rate(ref("impactMetal_medium_00%d.ogg" % (seed % 5), -16), .8), 300), .05); return norm(lay(sec, (y / np.abs(y).max(), .002, 0), (norm(k, 0), 0, -12)), 0)


@sound("church_bell", kind="long", bus="World", spread=0.0, far=90, **at(-21))
def church_bell():
    """The great bell, one stroke, and what the city does with it."""
    return many(3, lambda i: fade(far(lowpass(bell_(293.7, 11.5, 40, (0, 1.5, -1.5)[i]), 5200), 3.2, -11, 2400, i)[:int(12 * SR)], .001, 3.5))


@sound("bell_small", kind="hit", bus="World", spread=0.01, far=22, **at(-29))
def bell_small():
    """A small bell: at a door, on a ship, on a cow in the south."""
    return many(3, lambda i: fade(lay(2.4, (bell_(1174, 2.2, 7, -2), 0, 0), (bell_(1174, 2.2, 7, -4), .28 + .03 * i, -5), *([(bell_(1174, 2.0, 7, -4), .6, -8)] if i else [])), .001, .7))


@sound("anvil", kind="hit", bus="World", spread=0.02, far=26, **at(-25))
def anvil():
    """A smith at work: heavy on the iron, light on the anvil, three or four times."""
    def blow(i, soft): return lay(1.3, (strike(highpass(rate(ref("impactMetal_medium_00%d.ogg" % (i % 5), -16), .9 if not soft else 1.25), 250), .06 if not soft else .04), 0, 0), (sing([(1480, 0, 1), (2350, -3, .8), (3890, -6, .5), (5320, -10, .35), (7100, -14, .2)], 1.2, .22 if soft else .12, i), .0005, -6 if soft else -12), *([(hard(i, .8), 0, -8)] if not soft else []))
    def one(i):
        r = np.random.default_rng(i); L = []; t = 0.0
        for b in range(3 + i % 2): L += [(blow(i + b, 0), t, -r.uniform(0, 2)), (blow(i + b + 1, 1), t + .3 + r.uniform(-.02, .02), -9 - r.uniform(0, 3))]; t += .66 + r.uniform(-.03, .04)
        return fade(far(lay(t + 1.1, *L), .8, -15, 3000, i), .0005, .5)
    return many(5, one)


@sound("cart", kind="long", bus="World", spread=0.03, far=20, **at(-28))
def cart():
    """A cart goes by over stones: rims, axle, a horse before it."""
    def one(i):
        r = np.random.default_rng(i); n = 6.4; e = np.interp(np.arange(int(n * SR)) / SR, [0, 2.6, 3.8, n], [.05, 1, 1, .05]); x = band(rate(_raw(G_ + ("cart_4", "cart_2", "cart_5")[i] + ".wav"), .9), 160, 5000); x = spun(steady(x[int(1.6 * SR):int(5.2 * SR)], .5), n)
        hoof = [(strike(rate(ref("footstep_concrete_00%d.ogg" % int(r.integers(0, 5))), .62 * r.uniform(.95, 1.05)), .07), .1 + .29 * j + .05 * (j % 2), -r.uniform(0, 4)) for j in range(21)]; ax = norm(band(_raw(SC + "squeak_1.wav"), 300, 3000), 0); y = lay(n, (lev(x) * 6, 0, 0), (norm(lay(n, *hoof), 0), 0, -4), *[(ax[:int(.6 * SR)] * np.hanning(len(ax[:int(.6 * SR)])), .5 + 1.25 * j, -15) for j in range(4)], *[(bump(j, .8), r.uniform(.3, n - .6), -6 - r.uniform(0, 6)) for j in range(7)]); return fade(far(y[:int(n * SR)] * e, .8, -14, 2800, i), .1, .8)
    return many(3, one)


@sound("saw", kind="long", bus="World", spread=0.04, far=14, **at(-31))
def saw():
    """A long saw through a plank, back and forth."""
    def one(i):
        r = np.random.default_rng(i); L = []; t = 0.0
        for j in range(7):
            m = int(r.uniform(.34, .42) * SR); u = np.linspace(0, 1, m); f = (62 if j % 2 else 78) * (.6 + .8 * np.sin(np.pi * u)); q = np.maximum(0, np.sin(2 * np.pi * np.cumsum(f) / SR)) ** 3; x = band(r.standard_normal(m), 700, 6500) * (.25 + q) * np.sin(np.pi * u) ** .7; L.append((norm(bell(x, 1500 if j % 2 else 1900, 6, 1.2), 0), t, -4 * (j % 2) - r.uniform(0, 2))); t += m / SR + r.uniform(.02, .08)
        return fade(far(lay(t + .3, *L, (hard(i, .7), t - .1, -9)), .5, -15, 3200, i), .01, .3)
    return many(4, one)


@sound("children", kind="long", bus="World", spread=0.04, far=24, **at(-32))
def children():
    """Children at play some houses away: squeals and laughter, no words."""
    def one(i):
        n = 5.5; y = np.zeros(int(n * SR))
        for j in range(2): x = band(rate(_raw(G_ + "children_%d.wav" % (1 + (i + 2 * j) % 6)), 1 + .07 * j), 350, 5200); x = x[int(.3 * SR):]; x = x[::-1] if j else x; y += spun(x / rms_(x), n, .2 * i + .3 * j) * (1, .6)[j]
        return fade(far(norm(y * np.interp(np.arange(len(y)) / len(y), [0, .15, .5, .8, 1], [0, 1, .5, .9, 0]), 0), 1.3, -5, 2400, i), .3, 1.0)
    return many(4, one)


@sound("chant", kind="long", bus="World", spread=0.0, far=30, **at(-29))
def chant():
    """Monks at their hours: one line, all on it, no word to be made out, and the church after them."""
    import choir
    T = ["D3:h E3:q F3:q E3:h D3:h | F3:q G3:q A3:h G3:q F3:q E3:h | D3:w", "A3:h G3:q A3:q Bb3:h A3:h | G3:q F3:q G3:h A3:h | G3:q F3:q E3:h D3:w", "D3:h A3:h A3:q G3:q | A3:h Bb3:q A3:q G3:h | F3:q G3:q E3:h D3:w"]
    def one(i):
        x = choir.sing(int(12.5 * SR), 96, T[i].replace("| ", ""), who="men", many=7, vowel=("o", "a"), seed=60 + i, straight=.9, air=-26, slide=.12, bar=1, wide=.3); x = x.mean(1) if x.ndim > 1 else x; e = np.abs(x) > np.abs(x).max() * .02; x = x[:np.nonzero(e)[0][-1]]; return fade(far(lowpass(norm(x, 0), 3200), 3.4, -3, 2200, i), .05, 2.2)
    return many(3, one)


@sound("sleigh", kind="long", bus="World", spread=0.02, far=24, **at(-32))
def sleigh():
    """A horse with a sledge goes by on snow: soft hoofs, runners, two or three small bells on the harness, low and dull, no jingle."""
    def one(i):
        r = np.random.default_rng(i); n = 6.5; e = np.interp(np.arange(int(n * SR)) / SR, [0, 2.6, 3.8, n], [.04, 1, 1, .04]); L = []; gap = .36
        for j in range(17):
            t = .1 + j * gap; sn = norm(lowpass(rate(_raw(S + "weather/ref/cut/snow%s_%d.wav" % ("AB"[j % 2], 1 + int(r.integers(0, 5)))), .8), 3000), 0); L += [(sn, t, -2 - r.uniform(0, 3)), (strike(rate(ref("impactSoft_heavy_00%d.ogg" % int(r.integers(0, 5)), -14), .7), .06), t, -9)]
            for f, g in ((622, 0), (830, -4), (740, -6)):
                if r.random() < .75: L.append((sing([(f * r.uniform(.998, 1.002), 0, 1), (f * 2.32, -9, .6), (f * 3.9, -17, .35)], .7, .13, int(f) % 5), t + r.uniform(0, .07), -13 + g - r.uniform(0, 5)))
        run = band(np.random.default_rng(50 + i).standard_normal(int(n * SR)), 350, 3200); return fade(far(lay(n, *L, (norm(run, 0) * .5, 0, -9))[:int(n * SR)] * e, 1.0, -13, 2400, i), .1, .8)
    return many(3, one)


def UP(t): import band; return band.up(t)
@sound("lyre", kind="long", bus="World", spread=0.0, far=30, **at(-31))
def lyre():
    """Somebody plays for themself indoors: a few strings, slowly, the way one does with nobody listening."""
    T = [("D3:q A3:q D4:q F4:q | E4:h A3:h | G3:q D4:q Bb3:q A3:q | D3:w"), ("A3:q D4:q E4:q F4:e E4:e | D4:h A3:h | Bb3:q C4:q D4:q A3:q | A3:q G3:q D3:h"), ("D3:q F3:q A3:q D4:q | C4:h G3:h | F3:q A3:q G3:q E3:q | D3:w")]
    def one(i): return fade(far(lowpass(played(11.5, 70 + i, lambda q: (q.part("str", 0, 0, -9), q.play("str", "psalpluck" if i == 1 else "harp", UP(T[i]) if i == 1 else T[i], 1, .55)), 1.4).mean(1), 3000), 1.4, -9, 2000, i), .01, 1.8)
    return many(3, one)


@sound("gate_open", kind="long", bus="World", spread=0.03, far=30, **at(-23))
def gate_open():
    """The city's gate: the beam lifted out, both leaves drawn back on their posts."""
    def one(i):
        c = norm(band(rate(_raw(S + "ships/ref/cut/treecreak_%d.wav" % (1, 3)[i % 2]), .55), 60, 2400), 0)[:int(1.9 * SR)]; k = norm(highpass(rate(_raw(find("creak%d.ogg" % (1 + i))), .5), 120), 0)[:int(1.6 * SR)]
        return fade(far(lay(3.2, (hard(i, .6), 0, -3), (bump(i, .5), .02, -2), (iron_(i), .1, -14), (hill(c, .5), .55, -2), (hill(k, .5), .7, -5), (bump(i + 1, .35), 2.45, 0), (hard(i + 2, .5), 2.47, -6)), 1.4, -13, 2200, i), .001, .7)
    return many(3, one)
def iron_(i): return strike(highpass(rate(ref(D + "metal_falling_0%d.ogg" % (1 + i % 2)), .7), 300), .2)


@sound("gate_shut", kind="long", bus="World", spread=0.03, far=34, **at(-20))
def gate_shut():
    """It closes: a groan, two tons of oak against stone, the beam dropped."""
    def one(i):
        k = norm(highpass(rate(_raw(find("creak%d.ogg" % (1 + i))), .5), 120), 0)[:int(1.1 * SR)]; return fade(far(lay(3.0, (hill(k, .7), 0, -7), (bump(i, .3), .95, 0), (strike(rate(ref("impactSoft_heavy_00%d.ogg" % i, -14), .3), .5), .95, -3), (hard(i, .45), .96, -4), (hard(i + 1, .55), 1.75, -2), (bump(i + 1, .5), 1.76, -3), (iron_(i), 1.8, -13)), 1.6, -11, 2200, i), .01, .7)
    return many(3, one)


@sound("step_cobble", like="step_rock", kind="step", bus="Effects", spread=0.07)
def step_cobble():
    """A paved street: a sole on a round stone, a little hollow, the next stone's edge."""
    def one(i): k = fade(strike(highpass(ref("footstep_concrete_00%d.ogg" % (i % 5)), 110), .08), .002, .01); return lay(.24, (rate(k, .92 + .05 * (i % 3)), 0, 0), (strike(rate(ref(STONE_TAP(i)), 1.1), .02), .012, -13), (grit(i, .1, 1200, 5000, .006), .01, -14))
    return many(8, one)
def STONE_TAP(i): return "footstep_concrete_00%d.ogg" % ((i + 2) % 5)


@sound("step_ice", like="step_rock", kind="step", bus="Effects", spread=0.06)
def step_ice():
    """Bare ice under a leather sole: a hard short knock, a squeak of rime, the sheet answering low."""
    def one(i):
        r = np.random.default_rng(i); k = strike(highpass(rate(ref("footstep_concrete_00%d.ogg" % (i % 5)), 1.15), 200), .05); s_ = norm(band(rate(_raw(S + "weather/ref/cut/snowC_%d.wav" % (1 + i % 4)), 1.4), 1500, 8000), 0)[:int(.13 * SR)]; return lay(.32, (k, 0, 0), (fade(s_, .004, .06), .008, -9), (sing([(r.uniform(170, 210), 0, 1), (r.uniform(400, 470), -6, .6)], .24, .028, i), .002, -19), (strike(snap(i % 4), .01), .02, -17))
    return many(8, one)


if __name__ == "__main__":
    make(sys.argv[1:] or [n for n in RECIPES if RECIPES[n].__module__ == "__main__"])

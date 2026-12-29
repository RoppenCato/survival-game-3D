"""New weapons and armour, the smithy, the ships by size, the runes (chapter 2, 2026-12-29), Doug, SD's. `python gear.py hit_mail oars_great rune_slam ...`, no name = all."""
import sys
from places import *
from places import _raw
import new_effects as E
from new_effects import SH, R2, thole, squelch, shaken
MINE = set(E.RECIPES)
def iron(n, r=1.0, tail=.1, lo=250): return strike(highpass(rate(ref(D + n), r), lo), tail)
def ken(n): return glob.glob(S + "ui/ref/kenney/**/" + n, recursive=True)[0]
def light(i, r, tail=.2): return strike(rate(ref("impactMetal_light_00%d.ogg" % (i % 5)), r), tail)
def middle(i, r, tail=.12): return strike(rate(ref("impactMetal_medium_00%d.ogg" % (i % 5)), r), tail)
def drag(i, sec, lo, hi):      # something heavy drawn over stones and sand: many small scrapes laid over each other out of step, so that it never ticks
    r = np.random.default_rng(900 + i); n = int(sec / .085); return norm(lay(sec + .4, *[(grit(int(r.integers(0, 40)), r.uniform(.22, .42), lo, hi, .1), j * .085 + r.uniform(0, .07), -r.uniform(0, 5)) for j in range(n)]), 0)[:int(sec * SR)]
def cloth(i, sec=.25, lo=250): return strike(norm(highpass(ref(E.U_cloth(i)), lo)[:int(sec * SR)], 0), sec * .4)
def blow(i): return strike(highpass(ref(F + "lowpunch_%d.wav" % (1 + i % 9), -16), 120), .08)
def rings(i, sec, how, lo=2200, hi=9500):
    """Mail: hundreds of small riveted rings that fall against each other: a hiss with grains in it, no chain's clank."""
    r = np.random.default_rng(1300 + i); y = np.zeros(int((sec + .1) * SR)); ch = highpass(_raw(RC + "chain_1.wav"), 1800)
    for t in sec * r.random(how) ** 1.5:
        f = r.uniform(3200, 8800); m = int(.018 * SR); u = np.arange(m) / SR; x = np.sin(2 * np.pi * f * u + r.uniform(0, 6)) * np.exp(-u / r.uniform(.0012, .005)) * lin(-18 * r.random()); a = int(t * SR); y[a:a + m] += x[:len(y) - a]
    a = int(r.uniform(0, .4) * max(1, len(ch) - sec * SR)); c = ch[a:a + int(sec * SR)]; e = np.linspace(1, .1, len(c)) ** 1.5; return band(lay(sec + .1, (norm(y, 0), 0, 0), (norm(c * e, 0), 0, -8)), lo, hi)


# ---------------------------------------------------------------- a blade on what a man wears
HIT = dict(kind="blow", bus="World", spread=.05, far=14)
@sound("hit_iron", **HIT, **at(-20))
def hit_iron():
    """Iron on iron, no parry in it: a hard dull clang that the arm feels."""
    return many(5, lambda i: fade(lay(.42, (middle(i, .84, .12), 0, 0), (light(i, .6, .14), 0, -4), (iron("metal_hit_0%d.ogg" % (1 + i), .8, .08), 0, -5), (blow(i), 0, -9)), .0005, .1))


@sound("hit_mail", **HIT, **at(-20))
def hit_mail():
    """A blade that mail stops: the blow goes in dull, and all the rings around it hiss."""
    return many(5, lambda i: fade(lay(.42, (blow(i), 0, 0), (iron("metal_hit_0%d.ogg" % (1 + i), 1.05, .03, 900), 0, -5), (rings(i, .22, 130), .001, -4), (cloth(i, .2), 0, -9)), .0005, .1))


@sound("hit_lamellar", **HIT, **at(-20))
def hit_lamellar():
    """Small plates laced over each other: the edge skids, a row of them clacks."""
    def one(i): r = np.random.default_rng(i); return fade(lay(.4, (blow(i), 0, -2), (iron("metal_hit_0%d.ogg" % (1 + i), 1.2, .04, 500), 0, 0), *[(iron("metal_hit_0%d.ogg" % int(r.integers(1, 6)), r.uniform(1.4, 1.9), .014, 1200), .012 + .014 * j + r.uniform(0, .006), -6 - 1.6 * j) for j in range(7)], (cloth(i, .18), 0, -9)), .0005, .1)
    return many(5, one)


@sound("hit_padded", **HIT, **at(-21))
def hit_padded():
    """Into a quilted coat: a thump with nothing sharp left of it."""
    return many(5, lambda i: fade(lay(.36, (lowpass(blow(i), 1600), 0, 0), (lowpass(earth(i, 1.2), 1200), 0, -3), (cloth(i, .22, 180), 0, -4), (cloth(i + 1, .16, 700), .012, -10)), .0008, .1))


@sound("hit_painted", **HIT, **at(-20))
def hit_painted():
    """A round painted shield takes it: thin linden, hide over it, a loud flat drum."""
    return many(5, lambda i: fade(lay(.42, (strike(highpass(ref(D + ("wood_hit_04.ogg", "wood_slam_01.ogg", "wood_misc_03.ogg", "wood_misc_08.ogg", "wood_hit_06.ogg")[i], -16), 110), .11), 0, 0), (hard(i, .72), 0, -3), (lowpass(earth(i, 1.5), 900), 0, -5), (iron("metal_hit_0%d.ogg" % (1 + i), 1.0, .03, 1500), .004, -15)), .0005, .1))


@sound("hit_bound", **HIT, **at(-19.5))
def hit_bound():
    """A shield bound with iron: oak under it, and the band rings short."""
    return many(5, lambda i: fade(lay(.5, (strike(highpass(ref(D + ("wood_hit_04.ogg", "wood_slam_01.ogg", "wood_misc_03.ogg", "wood_misc_08.ogg", "wood_hit_06.ogg")[i], -16), 110), .1), 0, 0), (middle(i, .8, .1), 0, -2), (light(i, .7, .16), .001, -7), (bump(i, .7), 0, -5)), .0005, .12))


@sound("axe_back", kind="air", bus="Effects", spread=.04, **at(-26))
def axe_back():
    """The axe comes back to him: the air cut at each turn, nearer and nearer, the last one close."""
    def one(i):
        every = (.115, .108, .122, .112)[i]; L = [(lowpass(whoosh(SWING[k % 2], 1.6 + .13 * k, .13, 300, 6000, .45), 1700 + 900 * k), .03 + every * k, -15 + 3 * k) for k in range(6)]; return fade(lay(.8, *L), .004, .05)
    return many(4, one)


@sound("axe_catch", kind="hit", bus="Effects", spread=.05, **at(-25))
def axe_catch():
    """The haft smacks into his palm and is held."""
    return many(4, lambda i: fade(lay(.3, (strike(highpass(ref(F + "slap_%02d.wav" % (15, 19, 20, 9)[i], -16), 350), .04), 0, 0), (hard(i, 1.35), 0, -4), (cloth(i, .18), 0, -9), (iron("metal_hit_0%d.ogg" % (1 + i), 1.2, .02, 1800), .004, -17)), .0008, .08))


@sound("mail_step", kind="soft", bus="World", spread=.08, far=7, **at(-42))
def mail_step():
    """A man in mail puts his foot down: the shirt swings and settles."""
    return many(8, lambda i: fade(lay(.34, (rings(20 + i, .2, 55), 0, 0), (cloth(i, .2, 300), 0, -7)), .012, .12))


@sound("armour_on", kind="soft", bus="Effects", spread=.03, **at(-29))
def armour_on():
    """Twelve kilos of iron over his head: it runs down him, he shakes it straight, the belt."""
    def one(i): return fade(lay(1.7, (cloth(i, .5, 200), 0, -5), (hill(rings(40 + i, .7, 420)[:int(.75 * SR)], .5, 1.2), .15, 0), (rings(50 + i, .25, 150), .85, -3), (blow(i), .84, -13), (norm(highpass(ref(ken("beltHandle%d.ogg" % (1 + i % 2))), 250), 0)[:int(.4 * SR)], 1.15, -4)), .03, .25)
    return many(3, one)


@sound("helm_on", kind="soft", bus="Effects", spread=.04, **at(-30))
def helm_on():
    """A helmet set on his head: the lining, the iron, the strap."""
    return many(3, lambda i: fade(lay(.9, (cloth(i, .3, 200), 0, -3), (middle(i, .7, .06), .2, -5), (lowpass(iron("metal_hit_0%d.ogg" % (1 + i), .7, .05), 3500), .2, -3), (norm(highpass(ref(ken("handleSmallLeather.ogg")), 300), 0)[:int(.3 * SR)], .45, -4)), .01, .2))


# ---------------------------------------------------------------- the smithy
@sound("ore", kind="blow", bus="World", spread=.05, far=14, **at(-20))
def ore():
    """The pick finds ore: stone, and something in it that answers brighter."""
    return many(5, lambda i: fade(lay(.6, (strike(ref(RC + "stone_%d.wav" % (1 + i), -16), .1), 0, 0), (middle(i, 1.1, .05), 0, -4), (sing([(2150 + 170 * i, 0, 1), (3420 + 210 * i, -5, .7), (5230, -11, .4)], .5, .07, i), .001, -11), (grit(i, .3, 900, 7000, .05), .03, -12)), .0005, .15))


@sound("furnace", kind="bed", bus="World", loop=1, far=9, **at(-29))
def furnace():
    """A bloomery with the bellows going: the draught roars and sinks with each push."""
    n = 16; k = int(n * SR); t = np.arange(k) / SR; p = (t % 2.0) / 2.0; b = .4 + .6 * np.interp(p, [0, .12, .45, .6, 1], [0, 1, .8, .2, 0]); x = spun(steady(band(_raw(RC + "flame_1.wav"), 45, 2600), .6), n, .1); r = np.random.default_rng(2); air = band(r.standard_normal(k), 250, 1500) * np.interp(p, [0, .1, .45, .55, 1], [0, 1, .7, 0, 0])
    cr = scatter(n, [([norm(band(_raw(SC + q), 200, 2500), 0)[:int(.6 * SR)] * np.hanning(len(norm(band(_raw(SC + q), 200, 2500), 0)[:int(.6 * SR)])) for q in ("kcreak_1.wav", "kcreak_2.wav")], 8, 0, 4)], 3); return ring((lev(x * b), 0), (lev(air), -8), (embers(n, 5, 90), -7), (lev(cr), -15))


@sound("pour", kind="long", bus="World", spread=.03, far=8, **at(-29))
def pour():
    """Copper run into a mould: thick, heavy, hissing at its edges."""
    h = norm(highpass(_raw(RC + "hiss_1.wav"), 2500), 0)
    def one(i):
        r = np.random.default_rng(i); n = 2.0; y = np.zeros(int(n * SR))
        for t in np.sort(r.random(130)) * 1.7: f = r.uniform(140, 420) * (1 + .5 * t); m = int(.05 * SR); u = np.arange(m) / SR; a = int(t * SR); y[a:a + m] += (np.sin(2 * np.pi * f * u * (1 + 4 * u)) * np.exp(-u / .014) * lin(-14 * r.random()))[:len(y) - a]
        z = h[int(.1 * i * SR):][:int(2.2 * SR)]; return fade(lay(2.6, (norm(y, 0), 0, 0), (z * np.interp(np.arange(len(z)) / SR, [0, .3, 1.7, 2.2], [0, .6, 1, 0]), .1, -7)), .05, .5)
    return many(3, one)


@sound("quench", kind="long", bus="World", spread=.04, far=14, **at(-24))
def quench():
    """Hot iron into water."""
    h = norm(highpass(_raw(RC + "hiss_1.wav"), 1500), 0)
    def one(i):
        z = h[int(.15 * i * SR):][:int(1.9 * SR)]; r = np.random.default_rng(i); b = band(r.standard_normal(int(1.2 * SR)), 150, 900) * np.repeat(r.random(int(1.2 * 45) + 1), SR // 45 + 1)[:int(1.2 * SR)] * np.exp(-np.arange(int(1.2 * SR)) / SR / .4); return fade(lay(2.2, (strike(ref(S + "weather/ref/cut/splash_%d.wav" % (1 + i), -20), .12), 0, -7), (z * np.exp(-np.arange(len(z)) / SR / .55), .01, 0), (norm(b, 0), .02, -7)), .002, .5)
    return many(3, one)


# ---------------------------------------------------------------- ships
def hull_(n, seed, low, r, foam):
    """Water along a hull: the smaller the ship the higher and quicker it talks; a great one pushes it aside in long breaths."""
    y = lev(spun(steady(band(rate(_raw(GEN + "hullwater_1.wav"), r), low, 6000 * r), .8), n, .2)) + lev(spun(steady(band(rate(_raw(GEN + "bowwave_%d.wav" % (2, 4, 6)[seed % 3]), r), low, 6500), .7), n, .5)) * foam; return lev(y * gusty(n, 400 + seed, (1.1, 1.7, 2.6)[seed % 3], (.35, .4, .45)[seed % 3]))


@sound("hull_small", kind="bed", bus="World", loop=1, **at(-29))
def hull_small():
    """A small boat under way: laps and gurgles close by the ear."""
    return ring((hull_(14, 0, 170, 1.05, .35), 0))


@sound("hull_mid", kind="bed", bus="World", loop=1, **at(-27.5))
def hull_mid():
    """A karve: a steady rush along the strakes, the timbers working a little."""
    n = 20; return ring((hull_(n, 1, 100, .85, .8), 0), (lev(scatter(n, [([lowpass(q, 2500) for q in ropes()], 5, 0, 8)], 7)), -14))


@sound("hull_great", kind="bed", bus="World", loop=1, **at(-26))
def hull_great():
    """A longship: she lifts, comes down, and the sea goes white along her; everything in her gives."""
    n = 24; k = int(n * SR); t = np.arange(k) / SR; w = .55 + .45 * np.sin(2 * np.pi * t * 5 / n) ** 2; return ring((hull_(n, 2, 60, .7, 1.2) * w, 0), (lev(lowpass(hull_(n, 5, 40, .45, 1.0), 320) * w), -5), (lev(scatter(n, [([lowpass(rate(q, .7), 1800) for q in ropes()], 7, 0, 8), ([bump(j, .35) for j in range(4)], 5, -6, 8)], 8)), -11))


OARS = ["oar_quick_%d" % i for i in (1, 2, 3, 4, 5)] + ["oar_slow_%d" % i for i in (1, 2, 4, 5)]
def stroke(i, men, r, spread_, grunt):
    """One stroke of a crew: the looms against the tholes, all blades in, the pull, the drip."""
    g = np.random.default_rng(1500 + i); L = [(rate(highpass(ref(SH + OARS[int(g.integers(0, len(OARS)))] + ".wav", -40), 130), r * g.uniform(.9, 1.1)), .06 + abs(g.normal(0, spread_)), -g.uniform(0, 6)) for _ in range(men)] + [(thole(int(g.integers(0, 9))), g.uniform(0, .1), -9 - g.uniform(0, 6)) for _ in range(max(1, men // 3))] + [(bump(j, .8), .02 + g.uniform(0, .06), -12 - g.uniform(0, 5)) for j in range(men // 3)]
    if grunt: L.append((lowpass(crowd_(i, men // 2), 2200), .05, grunt))
    return L
def crowd_(i, k): g = np.random.default_rng(i); return norm(lay(.9, *[(band(rate(ref(FLM + "3grunt%d.wav" % (1 + int(g.integers(0, 5))), -26), g.uniform(.78, .95)), 100, 5000), abs(g.normal(0, .03)), -g.uniform(0, 7)) for _ in range(k)]), 0)
FLM = S + "flesh/ref/oga_male_grunts/files/yelling sounds/"


@sound("oar_small", kind="soft", bus="World", spread=.06, far=8, **at(-30))
def oar_small():
    """Two oars, one man."""
    return many(6, lambda i: fade(lay(1.2, *stroke(i, 2, 1.0, .02, None)), .005, .25))


@sound("oars_mid", kind="soft", bus="World", spread=.04, far=16, **at(-26.5))
def oars_mid():
    """Six or eight oars, together."""
    return many(5, lambda i: fade(lay(1.5, *stroke(20 + i, 8, .92, .035, None)), .005, .35))


@sound("oars_great", kind="soft", bus="World", spread=.03, far=30, **at(-23.5))
def oars_great():
    """Twenty oars and a breath from every chest."""
    return many(5, lambda i: fade(far(lay(1.8, *stroke(40 + i, 18, .82, .045, -9)), .8, -17, 2500, i), .005, .45))


@sound("sail_up", kind="long", bus="World", spread=.04, far=16, **at(-26))
def sail_up():
    """The yard goes up in three heaves, the rope runs over oak, the wool shakes itself out."""
    def one(i): return fade(lay(3.3, *[(hill(norm(band(rate(_raw(SC + ("kcreak_1.wav", "kcreak_2.wav", "kcreak_3.wav")[(i + j) % 3]), .8), 180, 3500), 0)[:int(.6 * SR)], .5, 1.2), .05 + .75 * j, -3) for j in range(3)], *[(hill(grit(i + j, .5, 500, 4000, .1), .4, 1), .1 + .75 * j, -10) for j in range(3)], *[(rate(highpass(ref(SH + "luff_%d.wav" % (1 + (i + j) % 8), -40), 90), .75), .5 + .55 * j, -5 + j) for j in range(4)], (rate(ref(SH + "flag_%s.wav" % ("6", "8", "4")[i], -40), .65)[:int(1.2 * SR)], 2.1, 0)), .02, .5)
    return many(3, one)


@sound("sail_down", kind="long", bus="World", spread=.04, far=14, **at(-27))
def sail_down():
    """The rope let go, the yard comes down on its crutch, the cloth over everything."""
    def one(i): return fade(lay(2.6, (hill(drag(i, 1.12, 400, 3500), .4, 1), .0, -6), *[(rate(highpass(ref(SH + "luff_%d.wav" % (1 + (2 * i + j) % 8), -40), 90), .8), .1 + .4 * j, -3 - j) for j in range(3)], (bump(i, .5), 1.25, 0), (hard(i, .6), 1.27, -5), (cloth(i, .5, 120), 1.35, -4), (cloth(i + 1, .5, 120), 1.6, -7)), .02, .4)
    return many(3, one)


@sound("sail_flap", kind="soft", bus="World", spread=.05, far=14, **at(-27))
def sail_flap():
    """A great sail that has lost the wind."""
    return many(5, lambda i: fade(lay(1.5, *[(rate(highpass(ref(SH + "luff_%d.wav" % (1 + (i + 3 * j) % 8), -40), 60), (.72, .66, .78)[j]), .05 + .38 * j, -2 * j) for j in range(3)], (lowpass(strike(ref("impactSoft_heavy_00%d.ogg" % i, -14), .1), 500), .06, -7)), .01, .3))


@sound("sail_fill", kind="soft", bus="World", spread=.04, far=16, **at(-24.5))
def sail_fill():
    """And has it again: one deep clap of wool, ropes that take the strain, the mast's word."""
    return many(4, lambda i: fade(lay(1.7, (rate(ref(SH + ("flag_6", "flag_8", "flag_4", "flag_3a")[i] + ".wav", -40), .58)[:int(1.2 * SR)], 0, 0), (lowpass(strike(ref("impactSoft_heavy_00%d.ogg" % i, -14), .16), 420), .03, -2), (hill(norm(band(rate(_raw(SC + "kcreak_%d.wav" % (1 + i % 3)), .65), 120, 2600), 0)[:int(.9 * SR)], .3, 1.2), .3, -7), (thole(i), .42, -13)), .008, .4))


@sound("ship_creak", kind="soft", bus="World", spread=.08, far=10, **at(-33))
def ship_creak():
    """A ship at rest or at sea: a plank against its rivets, a rope round a post."""
    P_ = ("kcreak_1.wav", "kcreak_2.wav", "kcreak_3.wav", "treecreak_1.wav", "treecreak_3.wav", "squeak_2.wav")
    return many(6, lambda i: fade(hill(norm(band(rate(_raw(SC + P_[i]), (.7, .62, .75, .6, .55, .6)[i]), 110, 3200), 0)[:int(1.2 * SR)], .45, 1.1), .03, .3))


@sound("ship_launch", kind="long", bus="World", spread=.02, far=40, **at(-21))
def ship_launch():
    """She goes down the rollers: they heave, she groans, she starts, faster, and the sea takes her with a great clap."""
    def one(i):
        n = int(2.8 * SR); u = np.linspace(0, 1, n); s = band(rate(_raw(GEN + "hullslide_%d.wav" % (2, 5, 4)[i])[:int(4.2 * SR)], .8), 45, 3200); s = norm(np.resize(steady(s, .4), n), 0) * np.interp(u, [0, .12, .8, 1], [0, .35, 1, .15]); r = np.random.default_rng(i); roll = [(bump(int(r.integers(0, 5)), r.uniform(.3, .42)), .9 + 1.9 * (1 - (1 - j / 9) ** 1.6), -6 - r.uniform(0, 3)) for j in range(9)]
        sp = lambda k, q: norm(rate(ref(S + "weather/ref/cut/splash_%d.wav" % (1 + k % 4), -24), q), 0); return fade(far(lay(5.4, (crowd_(i, 8), 0, -8), (hill(norm(band(rate(_raw(SC + "treecreak_%d.wav" % (1, 3, 1)[i]), .5), 60, 2000), 0)[:int(1.3 * SR)], .5), .2, -4), (s, .6, -3), *roll, (sp(i, .4), 2.95, 0), (sp(i + 1, .3), 3.02, -2), (strike(rate(ref("impactSoft_heavy_00%d.ogg" % i, -14), .22), .8), 2.95, -3), (norm(rate(highpass(ref(glob.glob(S + "world/ref/beach_waves/wave_0%d*.flac" % (1 + i))[0]), 60), .8), 0)[:int(2.1 * SR)] * np.linspace(1, .1, int(2.1 * SR))[:len(norm(rate(highpass(ref(glob.glob(S + "world/ref/beach_waves/wave_0%d*.flac" % (1 + i))[0]), 60), .8), 0)[:int(2.1 * SR)])], 3.2, -4)), 1.4, -14, 2400, i), .02, .9)
    return many(3, one)


@sound("ship_ground", kind="long", bus="World", spread=.04, far=18, **at(-24))
def ship_ground():
    """The keel runs up on sand: a long low scrape that slows and stops, wood that complains."""
    def one(i):
        g = drag(i, 1.50, 90, 2200); g = g * np.interp(np.arange(len(g)) / len(g), [0, .08, .4, 1], [0, 1, .8, 0]); s = norm(band(rate(_raw(GEN + "hullslide_%d.wav" % (3, 1, 6)[i])[int(.5 * SR):int(2.2 * SR)], .7), 40, 900), 0); return fade(lay(2.4, (g, 0, -2), (s * np.interp(np.arange(len(s)) / len(s), [0, .08, .4, 1], [0, 1, .6, 0]), 0, 0), (bump(i, .35), .02, -4), (hill(norm(band(rate(_raw(SC + "kcreak_%d.wav" % (1 + i)), .6), 120, 2400), 0)[:int(.9 * SR)], .4), .8, -8)), .006, .5)
    return many(3, one)


@sound("ship_bump", kind="hit", bus="World", spread=.06, far=16, **at(-25))
def ship_bump():
    """Hull against a pier, or another hull: hollow, heavy, and water between."""
    return many(4, lambda i: fade(lay(1.0, (bump(i, .33), 0, 0), (hard(i, .5), 0, -6), (strike(rate(ref("impactSoft_heavy_00%d.ogg" % i, -14), .4), .2), 0, -3), (hill(norm(band(rate(_raw(SC + "kcreak_%d.wav" % (1 + i % 3)), .7), 150, 2600), 0)[:int(.6 * SR)], .3), .12, -10), (strike(ref(S + "weather/ref/cut/splash_%d.wav" % (1 + i), -24), .12), .06, -14)), .001, .3))


@sound("crew_heave", kind="long", bus="World", spread=.03, far=22, **at(-22))
def crew_heave():
    """All together: a breath in, and they put their backs into it."""
    def one(i): return fade(far(lay(1.9, (hill(norm(band(rate(cre("breath"), .8), 300, 3500), 0)[:int(.4 * SR)], .7, 1.3), 0, -14), (crowd_(60 + i, 9), .38, 0), (crowd_(70 + i, 6), .9, -5), (hill(norm(band(rate(_raw(SC + "kcreak_%d.wav" % (1 + i % 3)), .7), 150, 2600), 0)[:int(.8 * SR)], .4), .45, -11)), 1.1, -14, 2600, i), .01, .4)
    return many(4, one)


@sound("yard_build", kind="long", bus="World", spread=.04, far=20, **at(-26))
def yard_build():
    """Somebody builds a ship: an adze along a strake, a mallet on a rivet, a plank laid down."""
    def one(i):
        r = np.random.default_rng(i); A_ = ["ax_hit_log_02.wav", "ax_hit_log_04.wav", "ax_hit_log_06.wav"]; L = []
        if i % 2 == 0: L = [(strike(highpass(rate(ref(W + A_[int(r.integers(0, 3))], -16), 1.35), 500), .035), .05 + .34 * j + r.uniform(-.02, .02), -r.uniform(0, 4)) for j in range(6)] + [(hard(1, .7), 2.2, -3), (hard(2, .8), 2.31, -7)]
        else: L = [(lay(.3, (hard(j, .95), 0, 0), (middle(j, 1.1, .04), 0, -6), (sing([(2700, 0, 1), (4300, -5, .6)], .25, .04, j), 0, -14)), .05 + .4 * j + r.uniform(-.02, .02), -r.uniform(0, 3)) for j in range(5)] + [(bump(1, .8), 2.25, -3)]
        return fade(far(lay(2.7, *L), .9, -15, 3000, i), .001, .4)
    return many(4, one)


# ---------------------------------------------------------------- runes: earth, blood, iron, weather; nothing that glitters
def low_(f0, f1, sec, i=0, soft=1.0): n = int(sec * SR); u = np.arange(n) / n; p = 2 * np.pi * np.cumsum(f1 + (f0 - f1) * np.exp(-u * 4.5)) / SR; return norm((np.sin(p) + .22 * np.sin(2 * p + .7)) * np.minimum(1, u * n / (.004 * SR)) * np.exp(-u * 4.2 / soft ** .35) * (1 - u ** 3), 0)      # a deep blow's own tone: it falls at once and dies away, never a glide that stops
def bowl(r, sec, lo=120, hi=4000): return fade(norm(band(rate(ref(RC + "bowl_%d.wav" % 1), r), lo, hi), 0)[:int(sec * SR)], 0, sec * .5)


@sound("rune_ready", kind="soft", bus="Effects", spread=.02, **at(-31))
def rune_ready():
    """It has drunk enough: one beat of a heart, and a low tone that waits."""
    def one(i): h = norm(lowpass(_raw(RC + "heart_%d.wav" % (1 + i % 2)), 400), 0)[:int(.8 * SR)]; b = bowl((.42, .4, .44)[i], 1.4); return fade(lay(1.6, (h, 0, 0), (hill(b, .25, 1.0), .06, -5)), .005, .6)
    return many(3, one)


@sound("rune_go", kind="hit", bus="Effects", spread=.04, **at(-24))
def rune_go():
    """A rune is let go: air drawn in and thrown out, deep."""
    return many(4, lambda i: fade(lay(.8, (norm(lowpass(whoosh(SWING[i % 2], .55, .4, 60, 2500, .3), 2500), 0), 0, 0), (low_(130, 48, .4), .03, -2), (bowl(.5 + .02 * i, .6), .02, -13)), .003, .2))


@sound("rune_slam", kind="blow", bus="Effects", spread=.04, **at(-15.5))
def rune_slam():
    """The ground takes it and passes it on: a blow, a deep wave out from it, stones that jump."""
    return many(4, lambda i: fade(lay(1.5, (strike(rate(ref("impactSoft_heavy_00%d.ogg" % i, -14), .3), .4), 0, 0), (strike(ref(RC + "stone_%d.wav" % (1 + i), -16), .12), 0, -4), (low_(95, 34, .7, 0, .4), 0, -1), (bump(i, .3), 0, -4), (grit(i, .9, 250, 5000, .2), .05, -11)), .0008, .5))


@sound("rune_leap", kind="air", bus="Effects", spread=.04, **at(-23.5))
def rune_leap():
    """Off the ground, farther than a man can: earth thrown back, a long rush."""
    return many(4, lambda i: fade(lay(1.0, (earth(i, .8), 0, -1), (grass(i, .8), 0, -5), (hill(norm(whoosh(SWING[i % 2], .6, .8, 90, 3500, .35), 0), .3, 1.0), .03, 0), (low_(60, 150, .5), .02, -7)), .002, .3))


@sound("rune_back", kind="air", bus="Effects", spread=.04, **at(-26))
def rune_back():
    """Gone from here, standing there: air falls together where he was."""
    return many(4, lambda i: fade(lay(.6, (norm(whoosh(SWING[i % 2], .9, .3, 150, 4500, .7), 0)[::-1], 0, 0), (strike(lowpass(rate(ref("impactSoft_heavy_00%d.ogg" % i, -14), .8), 700), .06), .27, -3), (cloth(i, .2), .26, -8)), .01, .15))


@sound("rune_chill", kind="long", bus="World", spread=.04, far=12, **at(-25))
def rune_chill():
    """Cold runs out of the blade: rime that grows over everything it meets."""
    return many(4, lambda i: fade(lay(1.3, (norm(E.ticks(.8, 70, 60 + i, 3, 25, .03, .7, 1400, 11000), 0), 0, 0), (norm(band(ref(S + "weather/ref/cut/snowC_%d.wav" % (1 + i)), 800, 7000), 0)[:int(.4 * SR)], 0, -5), (hill(norm(band(np.random.default_rng(i).standard_normal(int(1.1 * SR)), 1800, 7000), 0), .15, 1.6), 0, -13), (sing([(1870, 0, 1), (2960, -4, .7), (4410, -9, .5)], 1.0, .18, i), .03, -17)), .001, .4))


@sound("rune_burn", kind="long", bus="World", spread=.04, far=14, **at(-23))
def rune_burn():
    """Fire takes hold of somebody: one deep breath of flame, and crackling."""
    return many(4, lambda i: fade(lay(1.5, (hill(norm(lowpass(whoosh(SWING[i % 2], .4, .7, 50, 1500, .3), 1500), 0), .25), 0, 0), (norm(spun(band(_raw(RC + "flame_1.wav"), 60, 5000), 1.3, .23 * i), 0) * np.linspace(1, .1, int(1.3 * SR)), .1, -4), *[(rate(snap((i + j) % 4), .7 + .12 * j), .12 + .1 * j, -7 - j) for j in range(9)]), .004, .5))


@sound("rune_fear", kind="long", bus="World", spread=.03, far=26, **at(-20))
def rune_fear():
    """A roar that is not quite his own: they hear a beast in it."""
    def one(i):
        y = norm(band(rate(ref(FLM + ("3yell16", "yell10", "yell2")[i] + ".wav", -26), .74), 70, 6000), 0); b = norm(band(rate(ref(FLM + ("3yell16", "yell10", "yell2")[i] + ".wav", -26), .42), 40, 1800), 0); m = min(len(y), len(b), int(2.1 * SR)); y = fade(y[:m], 0, .6); b = fade(b[:m], 0, .7); return fade(far(lay(m / SR + .1, (y, 0, 0), (fat(b, 2.5, 1800), 0, -3)), 1.8, -10, 1800, i), .01, .7)
    return many(3, one)


@sound("rune_bleed", kind="hit", bus="World", spread=.05, far=9, **at(-23))
def rune_bleed():
    """The cut that does not close: a tear, and drops."""
    def one(i): return fade(lay(.9, *[(p, t, d - 2) for p, t, d in E.flesh(i, -4, .1)], (norm(band(ref(F + "splat_%d.wav" % (3 + i % 3), -20), 300, 4500), 0)[:int(.25 * SR)], .02, -4), *[(norm(ref(RC + "drop_%d.wav" % (1 + (i + j) % 6), -20), 0)[:int(.15 * SR)], .3 + .17 * j, -13 - 2 * j) for j in range(3)]), .001, .15)
    return many(4, one)


@sound("spark", kind="hit", bus="World", spread=.05, far=18, **at(-20))
def spark():
    """Lightning leaps to the struck: a dry crack, no thunder after it."""
    return many(5, lambda i: fade(lay(.55, (snap(i % 4), 0, 0), (norm(lightning(i, 1.0, 9000, .3, 1.0), 0)[:int(.35 * SR)], .002, -3), (low_(180, 60, .16), 0, -5), *[(rate(snap(j), 1.5), .06 + .05 * j, -9 - 2 * j) for j in range(4)]), .0003, .15))


@sound("rune_seal", kind="long", bus="Effects", spread=.03, **at(-25))
def rune_seal():
    """Into the water, and the water is his: the surface shuts over him, all sound goes soft."""
    def one(i): s = norm(ref(S + "weather/ref/cut/splash_%d.wav" % (1 + i), -20), 0)[:int(.6 * SR)]; r = np.random.default_rng(i); b = [(np.sin(2 * np.pi * r.uniform(180, 500) * (u := np.arange(int(.07 * SR)) / SR) * (1 + 5 * u)) * np.exp(-u / .02), .35 + .1 * j + r.uniform(0, .05), -10 - j) for j in range(9)]; return fade(lay(1.7, (fade(s, 0, .3), 0, 0), (lowpass(norm(rate(s, .5), 0), 500), .08, -2), (low_(120, 55, 1.0), .12, -7), *b), .002, .5)
    return many(3, one)


@sound("rune_climb", kind="soft", bus="Effects", spread=.05, **at(-30))
def rune_climb():
    """His hands find holds in what has none: fingers, grit, a pull."""
    return many(4, lambda i: fade(lay(.6, (grit(i, .22, 700, 6000, .03), 0, 0), (cloth(i, .25), .1, -4), (strike(rate(ref("footstep_concrete_00%d.ogg" % i), 1.2), .03), .02, -3), (grit(i + 4, .15, 900, 6000, .03), .33, -5)), .003, .12))


@sound("rune_grow", kind="long", bus="Effects", spread=.01, **at(-24))
def rune_grow():
    """It has become a step stronger: the stone hums, a fifth opens over it, one deep skin struck."""
    def one(i):
        import band as Bd; d = norm(Bd.skin("warsoft")[i % len(Bd.skin("warsoft"))].mean(1), 0)[:int(1.6 * SR)]; return fade(lay(2.8, (d, 0, -1), (hill(bowl(.35, 2.4), .3, 1.0), .05, 0), (hill(bowl(.525, 2.0), .4, 1.0), .4, -4), (hill(bowl(.7, 1.6), .4, 1.0), .75, -8)), .003, .9)
    return many(2, one)


@sound("rune_board", kind="soft", bus="Effects", spread=.04, **at(-29))
def rune_board():
    """A rune stone set in its place: a small stone on a great one, and it is taken in."""
    return many(4, lambda i: fade(lay(.9, (strike(rate(ref(RC + "stone_%d.wav" % (1 + i), -18), 1.25), .05), 0, 0), (grit(i, .12, 900, 6000, .02), .03, -9), (hill(bowl(.5 + .015 * i, .7), .2, 1.2), .05, -9)), .001, .3))


if __name__ == "__main__":
    make(sys.argv[1:] or [n for n in RECIPES if RECIPES[n].__module__ == "__main__"])

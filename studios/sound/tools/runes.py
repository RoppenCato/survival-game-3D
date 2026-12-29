"""Every rune's own sound (docs/state/runes.md, "The thirty-seven"; asked for by Angus, GD on 2026-12-29), Doug, SD's. `python runes.py rune.thor ...`, no name = all.
`rune.<id>` as the move begins; `rune.<id>.<moment>` for what follows (THEN in game/src/snd.gd: the same name asked for again within a few seconds is that moment). The eleven the game has no moment for yet sound on his rune board.
What they are made of: things that exist (stone, air, iron, breath, animals), a low tone on D under those that are more than a man can do, so that they lie in the rite's key. No sparkle, no bell, nothing that glitters."""
import sys
from ships import *
from places import _raw
import new_effects as E
MINE_ = set(E.RECIPES)
FX = dict(bus="Effects")
D2, A2, D3 = 73.4, 110.0, 146.8
def best(n, sec, r=1.0, lo=60, hi=7600, k=0, fb=.12):
    a, b = E.loudest(n, sec * r, k + 1, 200)[k][:2]; return norm(rate(gen(n, a, b, lo, hi, .012, fb, 10), r), 0)
def air(i, r, sec, lo, hi, up=.4): return norm(lowpass(whoosh(SWING[i % 2], r, sec, lo, hi, up), hi), 0)
def tone(sec, up=.3, *notes): return whole([(f, g) for f, g in notes] or [(D2, 0), (A2, -5), (D3, -10)], sec, .3, up)
def beat(i, r=.8, sec=.8): x = _raw(RC + "heart_%d.wav" % (1 + i % 2)); q = sorted(events(RC + "heart_%d.wav" % (1 + i % 2), -18, .1, .03), key=lambda e: -e[2])[0][0]; return norm(fade(lowpass(rate(x[int(max(0, q - .02) * SR):int((q + sec * r) * SR)], r), 300), .008, .25), 0)
def rockhit(i, r=.5): return norm(lay(.9, (slab(i, r), 0, 0), (snap(i % 4), 0, -8), (soft(i, r * .8, .3), 0, -3)), 0)
def raven_(i, r=.72): a, b = ((.35, 1.25), (.9, 1.5), (.35, .72))[i % 3]; return norm(rate(gen("raven_4", a, b, 380, 3300, .03, .12, 14), r), 0)
def roarman(i, r): return norm(band(rate(ref(FLM + ("3yell16", "yell10", "yell2")[i % 3] + ".wav", -26), r), 60, 6500), 0)
def flame(i, sec, fade_=1.0): return norm(spun(band(_raw(RC + "flame_1.wav"), 60, 5000), sec, .23 * i), 0) * np.linspace(1, 1 - fade_, int(sec * SR))
def bowshot(i, r=.85): return norm(rate(E.shoot()[i % 5], r), 0)
def shot(x): return norm(rate(x, 1.25), 0)      # the game plays the shot itself a fifth lower (0.8): made so much higher here
def round_(x, hz, k=.8, ph=0.0): t = np.arange(len(x)) / SR; return x * (1 - k * (.5 + .5 * np.cos(2 * np.pi * hz * t + ph)))      # something that turns: near, far, near
WB = [1,2,]
MOVE = dict(kind="blow", bus="World")
SOFT = dict(kind="soft", bus="Effects")


# ================================================================ the heavy blow
@sound("rune.stoneBiter", spread=.03, far=20, **MOVE, **at(-15))
def stoneBiter():
    """The blade goes into the ground and the ground breaks: one great crack, then slab after slab away from him, and the crumbs."""
    def one(i):
        r = np.random.default_rng(i); run = [(rockhit(i + j, r.uniform(.42, .62)), .05 + .062 * j + r.uniform(-.008, .008), -3 - 1.1 * j) for j in range(8)]
        return fade(lay(2.0, (rockhit(i, .34), 0, 0), (low_(88, 33, .8, 0, .4), 0, -2), *run, (hill(grind(i, .8, .6, 40, 1800), .2, 1.0), .02, -7), (pebbles(i, 1.2, 40, lambda t: 1 - t), .35, -12)), .0006, .6)
    return many(4, one)


@sound("rune.whirl", spread=.03, far=14, kind="air", bus="World", **at(-19))
def whirl():
    """The blade goes all the way round him: the air comes past the ear twice."""
    def one(i): w = lambda r, up: air(i, r, .5, 80, 3200, up); return fade(lay(1.2, (w(.62, .5), 0, 0), (w(.7, .5), .3, -3), (round_(air(i + 1, .4, .95, 60, 900, .4), 2.6), 0, -4), (cloth(i, .3), .05, -12), (rustle(i, .5, 900, 7000, .3), .25, -14)), .004, .25)
    return many(4, one)


@sound("rune.reaper", spread=.03, far=22, kind="air", bus="World", **at(-18.5))
def reaper():
    """The blow leaves the blade: a scythe's long stroke that does not stop, going away from him over the grass."""
    def one(i):
        n = int(1.25 * SR); go = norm(steady(lowpass(warp(air(i, .55, 1.25, 120, 5000, .3), 1.0, .62), 5200), .12), 0)[:n]; go = go * np.interp(np.arange(len(go)) / SR, [0, .15, .6, 1.25], [.6, 1, .4, .06])
        return fade(lay(1.6, (air(i + 1, .8, .35, 170, 4500, .5), 0, -1), (go, .08, 0), (sing([(1730, 0, 1), (2790, -5, .7), (4310, -11, .4)], 1.1, .28, i), .1, -17), (norm(steady(highpass(rustle(i, 1.0, 900, 8000, .2), 700), .1), 0) * np.linspace(1, .1, int(1.0 * SR)), .2, -11)), .003, .5)
    return many(4, one)


@sound("rune.thor", spread=.03, far=45, **MOVE, **at(-13.5))
def thor():
    """Lightning comes down on the one he struck: the crack and the blow are one, and the sky answers short and low."""
    def one(i):
        x = lightning(70 + i, (7, 9, 6)[i], 1400, 2.4, .6)[:int(2.4 * SR)]; x = x * np.interp(np.arange(len(x)) / SR, [0, .12, .5, 2.4], [1, 1, .22, .15]); y = lay(2.8, (tearing(i, .03), 0, -10), (x, .03, 0), (rockhit(i, .3), .032, -4), (strike(highpass(cut("crack_%d" % (1 + i % 3)), 500), .12), .03, -5), (roll_((3115, 3116, 2718)[i], (.3, .2, 0)[i], 2.4, .1, 1.6), .08, -10), (middle(i, .55, .3), .031, -14))
        return fade(lowpass(norm(np.tanh(norm(y, 0) * 1.7), 0), 13000, 1), .0005, 1.2)
    return many(3, one)


@sound("rune.hawk", spread=.03, far=16, kind="air", bus="World", **at(-21))
def hawk():
    """Off the ground and up: a thump of the heels, three beats of great wings, and the air thins."""
    def one(i): w = [(norm(lowpass(best("wingbeat_%d" % WB[(i + j) % len(WB)], .22, .55, 60, 3000, 0), 2600), 0), .05 + .17 * j, -2 - 3 * j) for j in range(3)]; return fade(lay(1.1, (earth(i, .7), 0, -1), (soft(i, .5, .12), 0, -5), *w, (hill(air(i, .7, .9, 150, 5200, .3), .25, 1.0), .03, -3)), .001, .35)
    return many(3, one)


@sound("rune.hawk.down", spread=.03, far=30, **MOVE, **at(-14.5))
def hawk_down():
    """And down on him: a short scream of air, and all his weight through the point of the blade."""
    return many(3, lambda i: fade(lay(1.7, (air(i, 1.3, .16, 300, 7000, .9), 0, -6), (rockhit(i, .36), .14, 0), (low_(105, 32, .75, 0, .4), .14, -1), (bump(i, .28), .14, -5), (iron("metal_hit_03.ogg", .8, .06), .14, -13), (pebbles(i, .9, 26, lambda t: 1 - t), .3, -13)), .002, .6))


# ================================================================ the guard's blow
@sound("rune.ram", spread=.03, far=16, **MOVE, **at(-18.5))
def ram():
    """A wild ox puts its head down: a blast through the nose, and the ground under the hooves."""
    def one(i):
        s = best("cowsnort_%d" % (1 + i), .5, .62, 50, 5000); L = [(norm(lay(.2, (earth(i + j, .62, 40), 0, 0), (soft(i + j, .5, .08), 0, -3)), 0), .16 + .105 * j, -2 - .6 * j) for j in range(6)]
        return fade(lay(1.1, (s, 0, 0), (under(s, .5), 0, -7), *L, (cloth(i, .4, 150), .1, -9), (air(i, .5, .8, 60, 1500, .5), .1, -7)), .004, .25)
    return many(4, one)


@sound("rune.ram.hit", spread=.03, far=26, **MOVE, **at(-16))
def ram_hit_():
    """And drives him into what stands behind: the shield's whole face, ribs, and wood."""
    return many(3, lambda i: fade(lay(1.0, (bump(i, .36), 0, 0), (soft(i, .36, .3), 0, 0), (hard(i, .5), 0, -5), (blow(i), .003, -4), (snap(i % 4), .02, -10), (iron("metal_hit_03.ogg", .6, .06), 0, -13), (low_(110, 45, .4), 0, -5), (grit(i, .4, 250, 4000, .1), .06, -21)), .0006, .35))


def link(i, r=1.5): return norm(lay(.1, (light(i, r, .02), 0, 0), (light(i + 2, r * 1.27, .015), .006, -5)), 0)
@sound("rune.hook", spread=.03, far=16, kind="hit", bus="World", **at(-20))
def hook():
    """An iron hook on a chain: it runs out link by link, bites, and is hauled taut."""
    def one(i):
        r = np.random.default_rng(i); out = [(link(i + j, r.uniform(1.4, 1.9)), .03 + .012 * j + r.uniform(0, .004), -8 - r.uniform(0, 6)) for j in range(17)]; back = [(link(i + j, r.uniform(1.05, 1.35)), .36 + .055 * j ** .95 + r.uniform(0, .02), -5 - r.uniform(0, 7)) for j in range(10)]
        return fade(lay(1.2, (air(i, 1.25, .28, 300, 6500, .4), 0, -5), *out, (iron("metal_hit_03.ogg", 1.05, .08), .27, -2), (middle(i, .9, .06), .272, -3), *back, (creaky(i, .8, .5, 150, 3000), .36, -11), (low_(120, 70, .25), .3, -9)), .002, .25)
    return many(4, one)


@sound("rune.cast", spread=.03, far=20, kind="air", bus="World", **at(-20))
def cast_():
    """The shield leaves the arm and spins: lime boards that hum round and round, a rim of iron in it."""
    def one(i): h = round_(air(i, .42, 1.3, 90, 1500, .14), 8.3, .85); return fade(lay(1.4, (cloth(i, .2, 200), 0, -5), (air(i, .9, .25, 200, 4500, .5), 0, -2), (h, .06, 0), (round_(low_(128, 104, 1.2, 0, .8), 8.3, .8), .06, -8), (round_(sing([(610, 0, 1), (1490, -6, .5)], 1.2, .5, i), 8.3, .7), .06, -16)), .003, .5)
    return many(3, one)


@sound("rune.cry", spread=.02, far=45, kind="long", bus="World", **at(-15))
def cry():
    """His war-cry, and more than his: a bear's chest under it, a wolf's edge over it, and the hills throw it back."""
    def one(i):
        a = roarman(i, .82)[:int(1.7 * SR)]; b = norm(band(roarman(i, .44), 35, 1400), 0)[:len(a)]; w = best("wolfsnarl_%d" % (1 + i), .9, .7, 200, 7000); y = lay(1.9, (fade(a, 0, .4), 0, 0), (fade(fat(b, 2.5, 1600), .02, .5), 0, -2), (rough(w, 60, .4, i), .12, -9)); return fade(valley(y, 2.6, -8, 80, 1900, i), .008, 1.4)
    return many(3, one)


# ================================================================ the dash
@sound("rune.hare", spread=.05, far=9, kind="air", bus="World", **at(-24.5))
def hare():
    """Both feet at once, and gone: a drum of the heels, a tuft of grass, light air."""
    return many(5, lambda i: fade(lay(.6, (earth(i, 1.15), 0, 0), (earth(i + 1, 1.3), .028, -3), (grass(i, 1.1), .004, -4), (hill(air(i, 1.05, .45, 250, 6500, .3), .25, 1.0), .02, -2)), .001, .2))


@sound("step_stone", spread=.08, far=9, kind="step", bus="World", **at(-29))
def step_stone():
    """A hard small foot on rock: a goat's, or his own when he runs like one."""
    return many(8, lambda i: fade(lay(.22, (strike(highpass(rate(ref("footstep_concrete_00%d.ogg" % (i % 5)), 1.45 + .06 * (i % 3)), 350), .025), 0, 0), (norm(strike(highpass(rate(ref(RC + "stone_%d.wav" % (1 + i % 5), -18), 2.1), 900), .015), 0), .001, -5), (grit(i, .12, 1200, 7000, .02), .02, -15)), .0005, .06))


@sound("rune.goat", spread=.04, far=10, kind="hit", bus="World", **at(-24))
def goat_():
    """Up the rock: hooves that find hold where there is none, and small stones that fall a long way."""
    def one(i): s = step_stone(); return fade(lay(1.5, (earth(i, 1.0), 0, -4), *[(norm(s[(i + j) % 8], 0), .05 + .085 * j, -1 - j * .6) for j in range(5)], (air(i, .95, .45, 200, 4500, .4), .02, -9), (pebbles(i, 1.1, 14, lambda t: 1 - .6 * t, 1.2), .35, -10)), .001, .4)
    return many(4, one)


@sound("rune.seal", spread=.03, far=12, kind="long", bus="World", **at(-22))
def seal():
    """The water shuts over him and is his: a smooth plunge, and a long rush under the surface."""
    def one(i):
        s = splash(i, .95)[:int(.5 * SR)]; r = np.random.default_rng(i); w = lowpass(air(i, .5, 1.1, 60, 800, .35), 800); b = [(np.sin(2 * np.pi * r.uniform(180, 520) * (u := np.arange(int(.06 * SR)) / SR) * (1 + 5 * u)) * np.exp(-u / .018), .25 + .07 * j + r.uniform(0, .05), -12 - .6 * j) for j in range(11)]
        return fade(lay(1.5, (fade(s, 0, .3), 0, 0), (norm(w, 0), .08, -1), (lowpass(norm(rate(splash(i + 1, .5), .8), 0), 600)[:int(1.0 * SR)], .1, -5), *b), .002, .4)
    return many(3, one)


@sound("rune.seal.slide", spread=.04, far=10, kind="long", bus="World", **at(-23))
def seal_slide():
    """On land: down on the hip, over grass and gravel, low."""
    return many(4, lambda i: fade(lay(.95, (earth(i, .8), 0, -1), (cloth(i, .3, 150), .01, -4), (hill(drag(i, .7, 180, 4200), .2, 1.0), .02, 0), (hill(rustle(i, .6, 700, 7000, .2), .2, 1.0), .04, -8)), .001, .3))


@sound("rune.shadow", spread=.03, far=8, kind="long", bus="World", **at(-27))
def shadow():
    """Gone from their eyes: the air closes where he was, and for a breath everything is far away."""
    return many(3, lambda i: fade(lay(1.7, (air(i, .8, .4, 120, 3500, .3)[::-1], 0, 0), (strike(lowpass(soft(i, .6, .1), 500), .1), .37, -3), (hill(tone(1.3, .3, (D2, 0), (77.8, -6), (A2, -9)), .2, 1.2), .3, -7), (breath(i, .6, .8, 700, 5000, .3), .45, -14)), .01, .7))


@sound("rune.shadow.cut", spread=.03, far=14, **MOVE, **at(-17.5))
def shadow_cut():
    """The blow nobody saw coming: no swing before it, only the blade there, and one beat of a heart."""
    def one(i): return fade(lay(1.1, (air(i, 1.4, .07, 500, 7000, .95), 0, -9), *[(p, t + .05, d) for p, t, d in E.flesh(i, 0, .14)], (soft(i, .5, .15), .052, -2), (strike(highpass(ref(RC + "seax_%d.wav" % (1 + i % 4), -16), 1500), .05), .05, -6), (beat(i, .75), .14, -4)), .001, .4)
    return many(3, one)


@sound("rune.raven", spread=.03, far=18, kind="long", bus="World", **at(-20.5))
def raven_cloak():
    """The cloak opens on the wind with a clap: heavy wings, a raven's word, and then only air."""
    def one(i): w = [(norm(lowpass(best("wingbeat_%d" % WB[(i + j) % len(WB)], .24, .5, 60, 2800, 0), 2400), 0), .22 + .24 * j, -4 - 2 * j) for j in range(2)]; return fade(lay(2.6, (earth(i, .8), 0, -4), (clap(i, .95, .5), .05, 0), (cloth(i, .4, 120), .04, -4), *w, (raven_(i), .5, -7), (hill(norm(windy(2.0, i, 150, 2600, .3), 0), .4, 1.2), .3, -11)), .002, .9)
    return many(3, one)


@sound("rune.north", spread=.02, far=20, kind="long", bus="World", **at(-22))
def north():
    """The northern lights lie down under his feet: a long cold breath, tones like a finger round the rim of ice, and the faint dry crackle that folk say one hears on the stillest nights."""
    def one(i):
        t = np.arange(int(3.4 * SR)) / SR; y = sum(lin(g) * np.sin(2 * np.pi * (f * (1 + .0012 * np.sin(2 * np.pi * (.4 + .13 * k) * t + k + i))) * t) * (.55 + .45 * np.sin(2 * np.pi * (.5 + .21 * k) * t + 1.7 * k + i)) for k, (f, g) in enumerate([(293.7, 0), (440, -3), (587.3, -5), (659.3, -8), (880, -11), (1174.7, -16)]))
        h = hill(norm(band(np.random.default_rng(i).standard_normal(len(t)), 500, 4200), 0), .15, 1.2); return fade(far(lay(3.5, (hill(norm(y, 0), .18, 1.0), 0, 0), (h, 0, -8), (norm(E.ticks(2.6, 26, 90 + i, 3, 20, .1, .9, 2500, 9500), 0), .2, -15), (tone(2.6, .2, (D2, 0), (A2, -4)), 0, -6)), 2.0, -9, 4500, i), .02, 1.4)
    return many(2, one)


# ================================================================ the shot and the throw (the shot itself, then what comes of it)
@sound("rune.pin", spread=.03, far=18, **MOVE, **at(-19))
def pin():
    """A nail as long as an arrow leaves the string: harder, with iron in its voice."""
    return many(3, lambda i: shot(fade(lay(.7, (bowshot(i, .78), 0, 0), (thole(i), 0, -6), (sing([(980, 0, 1), (2210, -6, .5)], .5, .12, i), .01, -14), (air(i, .9, .4, 300, 5000, .2), .02, -7)), .0006, .2)))


@sound("rune.pin.in", spread=.03, far=20, **MOVE, **at(-16.5))
def pin_in():
    """It goes in, and through, and fast: one stroke of a sledge on a spike, and the shaft shivers."""
    def one(i):
        t = np.arange(int(.7 * SR)) / SR; q = norm(np.sin(2 * np.pi * 43 * t) * np.exp(-t / .14) * (1 + .5 * np.sin(2 * np.pi * 172 * t)), 0); return fade(lay(1.0, (bump(i, .5), 0, 0), (middle(i, .8, .05), 0, -5), (strike(highpass(ref(W + AX[i], -16), 400), .04), 0, -3), (hard(i, .7), .002, -4), *[(p, x, d - 5) for p, x, d in E.flesh(i, -6, .08)], (band(q, 90, 1600), .02, -2)), .0005, .3)
    return many(3, one)


def whistle(i, sec, f0, f1): n = int(sec * SR); u = np.arange(n) / n; r = np.random.default_rng(i); w = norm(lowpass(r.standard_normal(n), 450), 0) * .9 + .12; return norm(hill(w * np.sin(2 * np.pi * np.cumsum(f0 + (f1 - f0) * u) / SR) + .12 * norm(band(r.standard_normal(n), 1500, 7000), 0), .6, 1.4), 0)      # feathers and a shaft: a narrow, unsteady whistle that slides
@sound("rune.rain", spread=.03, far=18, kind="air", bus="World", **at(-20.5))
def rain():
    """One shaft goes up, and there are many in its voice."""
    return many(3, lambda i: shot(fade(lay(1.1, (bowshot(i, .85), 0, 0), *[(whistle(10 * i + j, .5 + .05 * j, 1300 + 210 * j, 2500 + 260 * j), .03 + .05 * j, -11 - j) for j in range(6)], (air(i, .8, .7, 200, 5000, .25), .03, -5)), .0006, .4)))


@sound("rune.rain.in", spread=.03, far=26, kind="long", bus="World", **at(-20))
def rain_in():
    """It turns in the sky and comes down: a whole company's arrows, falling. (Each one's stroke in the ground is the game's own.)"""
    def one(i): r = np.random.default_rng(i); L = [(whistle(40 * i + j, r.uniform(.35, .5), r.uniform(3000, 4200), r.uniform(1300, 2000)), .02 + r.uniform(0, 1.05), -5 - r.uniform(0, 9)) for j in range(26)]; return fade(lay(1.8, *L, (hill(norm(band(r.standard_normal(int(1.5 * SR)), 700, 4500), 0), .4, 1.2), 0, -15), (air(i, .45, 1.4, 60, 900, .5), .05, -6)), .02, .5)
    return many(3, one)


@sound("rune.homing", spread=.04, far=16, kind="air", bus="World", **at(-20))
def homing():
    """It leaves the hand, turning, and does not sound like something that is lost."""
    return many(3, lambda i: shot(fade(lay(1.0, (air(i, 1.0, .22, 200, 4500, .4), 0, 0), (round_(air(i + 1, .7, .9, 120, 3200, .2), 9.5, .85), .06, -2), (sing([(740, 0, 1), (1480, -9, .6)], .9, .3, i), .05, -17)), .002, .35)))


@sound("rune.homing.in", spread=.04, far=18, kind="air", bus="World", **at(-20))
def homing_in():
    """It turns, and comes: the same whirl, nearer and nearer."""
    return many(3, lambda i: fade(lay(1.0, (hard(i, .9), 0, -12), (round_(warp(norm(steady(air(i, .7, .85, 120, 4200, .5), .08), 0), .85, 1.15), 9.5, .75) * np.linspace(.08, 1, len(warp(air(i, .7, .85, 120, 4200, .5), .85, 1.15))) ** 1.5, .03, 0), (sing([(740, 0, 1), (1480, -9, .6)], .8, .6, i) * np.linspace(.1, 1, int(.8 * SR)), .05, -15)), .003, .12))


@sound("rune.fire", spread=.04, far=16, kind="air", bus="World", **at(-20))
def fire():
    """The shaft burns as it goes: the string, and a torn flame after it."""
    return many(3, lambda i: shot(fade(lay(1.0, (bowshot(i, .9), 0, 0), (hill(flame(i, .8, .5), .15, 1.0), .02, -2), (air(i, .5, .7, 60, 1300, .25), .02, -3)), .0006, .35)))


@sound("rune.fire.in", spread=.04, far=30, **MOVE, **at(-16.5))
def fire_in():
    """The red cockerel spreads its wings: fire goes out from it in one breath, and stays."""
    return many(3, lambda i: fade(lay(2.0, (hill(air(i, .32, .8, 40, 1500, .22), .15, 1.0), 0, 0), (low_(75, 38, .5), 0, -4), (soft(i, .4, .2), 0, -4), (flame(i, 1.7, .9), .06, -2), *[(rate(snap((i + j) % 4), .7 + .12 * j), .06 + .11 * j, -7 - j) for j in range(11)]), .002, .7))


@sound("rune.line", spread=.04, far=16, kind="air", bus="World", **at(-20.5))
def line_():
    """A shaft with a line on it: the coil runs out over his hand, humming."""
    def one(i): t = np.arange(int(.7 * SR)) / SR; z = norm(band(np.random.default_rng(i).standard_normal(len(t)), 900, 5000) * (.5 + .5 * np.sin(2 * np.pi * np.cumsum(np.linspace(95, 45, len(t))) / SR)), 0); return shot(fade(lay(.95, (bowshot(i, .92), 0, 0), (z * np.linspace(1, .25, len(t)), .03, -6), (cloth(i, .3, 400), .05, -12)), .0006, .25))
    return many(3, one)


@sound("rune.line.in", spread=.04, far=14, kind="long", bus="World", **at(-19.5))
def line_in():
    """It holds. The line goes taut with a twang, and takes him off his feet."""
    def one(i):
        t = np.arange(int(.5 * SR)) / SR; f = 82 * (1 + .6 * np.exp(-t / .03)); tw = norm(sum(np.sin(2 * np.pi * np.cumsum(f * k) / SR) / k for k in (1, 2, 3, 5)) * np.exp(-t / .13), 0)
        return fade(lay(1.3, (tw, 0, 0), (creaky(i, 1.1, .35, 200, 4000), 0, -4), (earth(i, .9), .03, -5), (hill(air(i, .75, 1.0, 100, 4800, .75), .7, 1.2), .06, 0), (cloth(i, .5, 200), .1, -8)), .001, .25)
    return many(3, one)


# ================================================================ the hand
@sound("rune.running", spread=.04, far=14, **MOVE, **at(-17.5))
def running():
    """All his speed goes into the blade, and through."""
    return many(3, lambda i: fade(lay(.7, (air(i, 1.0, .12, 200, 6000, .9), 0, -7), (soft(i, .5, .15), .09, 0), (earth(i, .7, 40), .09, -2), *[(p, t + .09, d - 3) for p, t, d in E.flesh(i + 2, -3, .1)], (air(i + 1, .6, .4, 100, 3000, .15), .12, -8)), .001, .2))


@sound("rune.height", spread=.04, far=18, **MOVE, **at(-17))
def height():
    """From above: it presses him into the ground."""
    return many(3, lambda i: fade(lay(1.0, (bump(i, .4), 0, 0), (soft(i, .32, .35), 0, 0), (blow(i), 0, -3), (low_(100, 38, .5), 0, -3), (earth(i, .6, 40), .06, -3), (grit(i, .4, 300, 4500, .1), .07, -21)), .0006, .35))


@sound("rune.tooth", spread=.04, far=12, **MOVE, **at(-18.5))
def tooth():
    """The third blow bites like a wolf: jaws that shut, and tear."""
    def one(i): return fade(lay(.9, (best("wolfsnarl_%d" % (1 + i), .45, .85, 180, 7000), 0, -4), (snap(i), .06, -3), (snap(i + 1), .085, -7), *[(p, t + .07, d) for p, t, d in E.flesh(i, -1, .16)], (norm(band(ref(F + "splat_%d.wav" % (3 + i % 3), -20), 250, 4500), 0)[:int(.3 * SR)], .1, -6)), .001, .25)
    return many(3, one)


@sound("rune.bloodlust", spread=.04, **SOFT, **at(-27))
def bloodlust():
    """The raven has been fed: a low croak near by, and he draws a breath that does him good."""
    return many(3, lambda i: fade(lay(1.6, (raven_(i, .62), 0, 0), (breath(i, .8, .75, 250, 3500, .6), .35, -5), (tone(1.1, .3), .4, -4)), .01, .5))


# ================================================================ the foot
@sound("rune.catFoot", spread=.05, **SOFT, **at(-36))
def catFoot():
    """A cat sits down beside him; that is all."""
    return many(3, lambda i: fade(lay(1.3, (cloth(i, .3, 350), 0, -6), (hill(best("catpurr_%d" % (1 + i % 2), 1.0, .8, 40, 2500), .3, 1.0), .15, 0)), .02, .5))


@sound("rune.landing", spread=.03, far=26, **MOVE, **at(-15))
def landing():
    """A troll sets its foot down, and it is his: the ground jumps in a ring round him."""
    return many(3, lambda i: fade(lay(1.6, (soft(i, .22, .6), 0, 0), (bump(i, .26), 0, -2), (low_(80, 28, .9, 0, .4), 0, 0), (slab(i, .4), .004, -5), (pebbles(i, 1.0, 34, lambda t: 1 - t), .12, -9), (hill(grit(i, .7, 200, 3500, .15), .2, 1.0), .05, -10)), .0008, .6))


@sound("rune.hunterStride", spread=.03, **SOFT, **at(-32))
def hunterStride():
    """The wood knows him: leaves that settle, a deep breath of some large animal, unafraid."""
    return many(3, lambda i: fade(lay(2.0, (hill(rustle(i, 1.3, 600, 7000, .4), .4, 1.2), 0, 0), (hill(best("horsesnort_%d" % (1 + i % 2), .7, .8, 80, 3000), .4, 1.2), .5, -5), (tone(1.5, .3, (A2, 0), (D3, -5)), .3, -9)), .05, .7))


@sound("rune.ull", spread=.03, **SOFT, **at(-28))
def ull():
    """Skis on hard snow: three long strides."""
    return many(3, lambda i: fade(lay(1.7, *[(hill(norm(steady(band(ref(S + "weather/ref/cut/snowC_%d.wav" % (1 + (i + j) % 4)), 500, 7500), .08), 0)[:int(.12 * SR)], .3), .02 + .5 * j, -5) for j in range(3)], *[(hill(norm(band(np.random.default_rng(3 * i + j).standard_normal(int(.5 * SR)), 1100, 6000), 0), .3, 1.3), .05 + .5 * j, -2 * j) for j in range(3)], *[(hill(norm(lowpass(whoosh(SWING[j % 2], .6, .5, 80, 900, .4), 900), 0), .4), .05 + .5 * j, -5 - 2 * j) for j in range(3)]), .01, .35))


# ================================================================ the eye
@sound("rune.sugar", spread=.04, **SOFT, **at(-29))
def sugar():
    """A berry bursts, and the blood goes quicker: a heart that takes two short beats."""
    return many(3, lambda i: fade(lay(1.2, (norm(band(ref(F + "splat_%d.wav" % (3 + i % 3), -20), 500, 6000), 0)[:int(.09 * SR)], 0, -6), (beat(i, 1.15, .45), .16, 0), (beat(i + 1, 1.25, .45), .5, -2), (breath(i, .5, 1.1, 500, 5000, .4), .3, -12)), .002, .35))


@sound("rune.tracker", spread=.04, **SOFT, **at(-31))
def tracker():
    """A nose to the ground: two quick breaths in, and a twig."""
    return many(3, lambda i: fade(lay(1.0, (breath(i, .16, 1.3, 700, 6500, .6), 0, 0), (breath(i + 1, .22, 1.2, 700, 6500, .6), .2, -1), (snap(i), .55, -9), (grass(i, .9), .54, -7)), .005, .25))


@sound("rune.archer", spread=.04, **SOFT, **at(-31))
def archer():
    """The string at the cheek, the breath held, and the world stands still at the end of the arrow."""
    return many(3, lambda i: fade(lay(1.5, (creaky(i, 1.25, .5, 250, 4500), 0, -2), (breath(i, .4, .9, 500, 4500, .7), .05, -6), (tone(1.0, .15, (D3, 0), (220, -7)), .45, -4)), .02, .6))


@sound("rune.keenEye", spread=.03, **SOFT, **at(-31))
def keenEye():
    """High up, and very clear: thin wind under a wing, and one far beat of it."""
    return many(3, lambda i: fade(lay(1.9, (hill(norm(band(np.random.default_rng(i).standard_normal(int(1.7 * SR)), 900, 3600), 0), .4, 1.2), 0, -4), (norm(lowpass(best("wingbeat_%d" % WB[i % len(WB)], .24, .6, 60, 2600, 0), 2200), 0), .5, -3), (tone(1.5, .4, (D3, 0), (220, -4), (293.7, -9)), .1, -3)), .05, .6))


@sound("rune.sight", spread=.02, **SOFT, **at(-31))
def sight():
    """He stands still, and the walls grow thin: all near sound sinks, a low tone, a breath that is not his."""
    return many(3, lambda i: fade(lay(2.6, (tone(2.4, .45, (D2, 0), (A2, -4), (220, -12)), 0, 0), (hill(best("growl_%d" % (1 + i), 1.2, .5, 40, 900), .5, 1.2), .5, -11), (breath(i, .9, .6, 300, 3000, .5), .9, -12)), .1, 1.0))


# ================================================================ the heart
@sound("rune.bloodDebt", spread=.03, **SOFT, **at(-26))
def bloodDebt():
    """What was taken comes back: a heart that was slow strikes hard, and iron answers it."""
    return many(3, lambda i: fade(lay(1.3, (beat(i, .7), 0, -4), (beat(i + 1, .85), .42, 0), (light(i, .7, .2), .44, -14), (breath(i, .5, .8, 300, 3500, .7), .05, -11)), .004, .4))


@sound("rune.grudge", spread=.03, **SOFT, **at(-26))
def grudge():
    """He was struck, and he remembers it: a growl that stays in the chest."""
    return many(3, lambda i: fade(lay(1.2, (hill(best("growl_%d" % (1 + i), .9, .62, 40, 2200), .3, 1.0), 0, 0), (beat(i, .8), .05, -4)), .01, .4))


@sound("rune.stoneGuard", spread=.03, far=12, **MOVE, **at(-20))
def stoneGuard():
    """The shield stands like a boulder: the blow comes to nothing, and stone says so."""
    return many(3, lambda i: fade(lay(.9, (slab(i, .52), 0, 0), (bump(i, .5), 0, -2), (hard(i, .6), 0, -7), (grit(i, .25, 300, 4000, .06), .02, -13)), .0006, .3))


@sound("rune.einherjar", spread=.0, far=40, kind="long", bus="World", **at(-15.5))
def einherjar():
    """The blow that should have felled him: it lands, his heart stands still; then a great drum, men's voices from a hall far off, and he rises with all the air in his chest."""
    def one(i):
        import band as Bd; d = norm(Bd.skin("warsoft")[i % len(Bd.skin("warsoft"))].mean(1), 0)[:int(1.8 * SR)]; v = [norm(rate(roarman(j, r), 1.0), 0)[:int(1.6 * SR)] for j, r in ((0, .62), (1, .55), (2, .7))]
        return fade(valley(lay(4.0, (bump(i, .42), 0, 2), (soft(i, .4, .4), 0, 2), (hard(i, .55), 0, -1), (blow(i), 0, 0), (iron("metal_hit_03.ogg", .6, .1), 0, -8), (beat(i, .6), .35, -9), (d, .85, 0), (low_(70, 30, 1.2, 0, .5), .85, -2), *[(hill(x, .3, .9), .9 + .04 * j, -7 - 2 * j) for j, x in enumerate(v)], (breath(i, .8, .7, 200, 4500, .8), .55, -7), (tone(2.4, .2, (D2, 0), (A2, -2), (D3, -6), (220, -10)), .85, -5)), 3.0, -9, 60, 1700, i), .0008, 1.8)
    return many(2, one)


# ================================================================ the cairn on Vardey
@sound("rune.cairn", spread=.0, far=30, kind="long", bus="World", **at(-19))
def cairn():
    """The last stone is laid: the wind comes round the top, goes in between the stones, and the whole cairn sounds like a horn somebody blows under the ground."""
    def one(i):
        t = np.arange(int(5.5 * SR)) / SR; h = norm(sum(lin(g) * band(np.random.default_rng(5 * i + k).standard_normal(len(t)), f * .985, f * 1.015) for k, (f, g) in enumerate([(D2, 0), (A2, -2), (D3, -3), (220, -8), (293.7, -12)])), 0)
        return fade(valley(lay(6.0, (hill(norm(steady(windy(5.5, i, 90, 2600, .5), .5), 0), .3, 1.2), 0, -3), (hill(h, .4, 1.1), .3, 0), (tone(4.5, .4, (D2, 0), (A2, -3), (D3, -8)), .6, -3), (grind(i, .5, .7, 60, 2500), 0, -9), (slab(i, .5), .42, -5)), 3.5, -8, 60, 1800, i), .02, 2.4)
    return many(2, one)


# ================================================================ small names the cairn and the ground ask for
@sound("stone_lift", spread=.05, far=9, kind="hit", bus="World", **at(-24))
def stone_lift():
    """A stone as big as a loaf is taken up from where it has lain, or set down on others."""
    return many(5, lambda i: fade(lay(.7, (hill(grit(i, .3, 250, 3800, .06), .5, 1.0), 0, -5), (slab(i, .85), .24, 0), (strike(rate(ref(RC + "stone_%d.wav" % (1 + (i + 2) % 5), -18), 1.1), .06), .3, -7), (earth(i, 1.2), .24, -8)), .003, .2))


if __name__ == "__main__":
    make(sys.argv[1:] or [n for n in RECIPES if n not in MINE_])

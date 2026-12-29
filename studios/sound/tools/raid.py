"""The raid's sounds (chapter 2, 2026-12-29), Doug, SD's: men's shouts without words, dogs, doors, ram, chest, fire in a roof, many feet, a line of shields, the loot. `python raid.py shout_alarm door_break ...`, no name = all."""
import sys
from chapter2 import *
from chapter2 import _raw
import new_effects as E
MINE = set(E.RECIPES)
FL = S + "flesh/ref/"


def yell(n): return ref(FL + "oga_male_grunts/files/yelling sounds/%s.wav" % n, -26)
def man_(n, r=1.0, lo=110, hi=9500, body=0.0, b=.12):
    """One of the four men, a little bigger or smaller, so that a whole village is not four."""
    x = band(rate(yell(n), r), lo, hi); return norm(fade(bell(x, 230 * r, body, 1.0) if body else x, .006, b), 0)
def short(x, sec, b=.12): return fade(x[:int(sec * SR)], 0, b)
def outdoors(x, wet=-15, sec=1.4, i=0): return far(x, sec, wet, 2600, i)
def turned(L, i, n=1): return [L[(i * n + k) % len(L)] for k in range(n)]


@sound("shout_warn", kind="hit", bus="World", spread=0.05, far=12, **at(-23))
def shout_warn():
    """Somebody has heard something: a short call that goes up at the end, and waits for an answer."""
    A = (("1yell9", .86), ("1yell10", .84), ("1yell8", .9), ("1yell9", .98), ("1yell14", .82), ("yell13", .96))
    return many(6, lambda i: fade(outdoors(short(warp(man_(*A[i], body=3), .96, 1.1, 1.3), .8), -15, 1.3, i), .004, .3))


@sound("shout_alarm", kind="hit", bus="World", spread=0.05, far=22, **at(-18.5))
def shout_alarm():
    """To arms: long, from the bottom of the chest, twice, meant for the last house."""
    A = (("1yell4", .92), ("3yell2", 1.0), ("2yell1", .84), ("1yell5", .86), ("3yell14", .9), ("3yell9", .95), ("3yell1", .92))
    def one(i):
        x = man_(*A[i], body=2, b=.2); y = man_(*(("1yell8", .92), ("3yell4", 1.0), ("2yell9", .84), ("1yell2", .86), ("3yell5", .92), ("3yell3", .95), ("3yell8", .92))[i], body=2); return fade(outdoors(lay(len(x) / SR + .2 + len(y) / SR, (y, 0, -2), (x, len(y) / SR * .8 + .12, 0)), -12, 1.8, i), .004, .5)
    return many(7, one)


@sound("shout_order", kind="hit", bus="World", spread=0.05, far=16, **at(-21))
def shout_order():
    """One who is used to being obeyed: short and hard, one beat or two."""
    A = (("1yell7", .84), ("2yell9", .86), ("1yell15", .84), ("3yell3", .9), ("yell13", .9), ("1yell12", .86))
    def one(i):
        x = short(man_(*A[i], body=3), .7); L = [(x, 0, 0)] + ([(short(man_(*A[(i + 3) % 6], body=3), .6), .5, -1)] if i % 2 else []); return fade(outdoors(lay(1.2, *L), -15, 1.3, i), .003, .3)
    return many(6, one)


@sound("shout_charge", kind="hit", bus="World", spread=0.05, far=20, **at(-18.5))
def shout_charge():
    """He comes: a roar that goes on as long as he runs."""
    A = (("3yell16", .96), ("yell10", 1.0), ("yell11", .95), ("3yell10", .92), ("yell5", .96), ("yell2", .92), ("1yell5", .84), ("3yell13", .9))
    return many(8, lambda i: fade(outdoors(short(man_(*A[i], body=2, b=.3), 2.0, .5), -16, 1.4, i), .005, .4))


@sound("shout_pain", kind="hit", bus="World", spread=0.06, far=11, **at(-23))
def shout_pain():
    """Cut, and still on his feet."""
    A = (("2yell7", .92), ("1yell16", .9), ("yell3", 1.0), ("3yell8", 1.0), ("1yell6", .92), ("yell6", 1.02), ("yell7", .98), ("3yell12", 1.0))
    return many(8, lambda i: fade(outdoors(short(man_(*A[i]), .75), -18, 1.0, i), .002, .25))


@sound("shout_die", kind="hit", bus="World", spread=0.05, far=13, **at(-22.5))
def shout_die():
    """The last of him: a cry that sinks, and the air after it."""
    A = (("2yell10", .9), ("yell8", .95), ("yell7", .86), ("yell4", .9), ("3yell7", .92), ("1yell13", .84))
    def one(i):
        x = warp(man_(*A[i], b=.25), 1.02, .8, 1.4); o = hill(norm(band(rate(cre("breath"), .8), 300, 4000), 0)[:int(.7 * SR)], .15, 1.4); return fade(outdoors(lay(len(x) / SR + .6, (x, 0, 0), (o, len(x) / SR * .8, -14)), -16, 1.2, i), .003, .35)
    return many(6, one)


@sound("shout_flee", kind="hit", bus="World", spread=0.06, far=14, **at(-22))
def shout_flee():
    """He has had enough and runs: high, short of breath."""
    A = (("2yell2", 1.04), ("2yell3", 1.05), ("1yell11", 1.04), ("2yell8", 1.03), ("2yell5", 1.05))
    def one(i):
        x = short(man_(*A[i]), 1.1); p = [(breath(i + j, .22, 1.25, 500, 6000, .4), len(x) / SR + .1 + .3 * j, -13 - j) for j in range(2)]; return fade(outdoors(lay(len(x) / SR + .8, (x, 0, 0), *p), -15, 1.2, i), .003, .3)
    return many(5, one)


@sound("shout_who", kind="hit", bus="World", spread=0.05, far=9, **at(-27))
def shout_who():
    """Half to himself: a grunt with a question in it, out of the dark."""
    A = (("3grunt2", .82), ("3grunt3", .84), ("1yell9", .8), ("3grunt5", .8)); return many(4, lambda i: fade(outdoors(lowpass(warp(man_(*A[i], body=4), .9, 1.12), 3200), -17, 1.0, i), .01, .2))


def crowd(names, sec, seed, spread_=.25, r0=.84, r1=1.08, k=9):
    r = np.random.default_rng(seed); return norm(lay(sec, *[(man_(names[(seed + j * 3) % len(names)], r.uniform(r0, r1), b=.25), abs(r.normal(0, spread_)), -r.uniform(0, 8)) for j in range(k)]), 0)


@sound("shout_crew", kind="hit", bus="World", spread=0.04, far=24, **at(-18.5))
def shout_crew():
    """His own men answer him, all at once and not quite together."""
    N = ("3yell2", "yell12", "3yell5", "2yell9", "1yell8", "3yell11", "yell4", "2yell1", "3yell7")
    def one(i): return fade(outdoors(lay(2.2, (crowd(N, 2.0, i, .06), 0, 0), (clip("crewcheer_%d" % (1 + i), *loudest("crewcheer_%d" % (1 + i), 1.6, 1, 250)[0], .95, 200, 7600, 8, .05, .4), 0, -9)), -13, 1.6, i), .004, .5)
    return many(4, one)


@sound("cheer", kind="long", bus="World", spread=0.03, far=30, **at(-19))
def cheer():
    """It is over and they live: they shout, and beat on what they have in their hands."""
    N = ("3yell2", "yell12", "3yell5", "2yell9", "1yell8", "3yell11", "yell4", "2yell1", "3yell7", "3yell9", "1yell4")
    def one(i):
        r = np.random.default_rng(i); K = [(strike(rate(ref("impactPlank_medium_00%d.ogg" % int(r.integers(0, 5)), -16), r.uniform(.6, .9)), .08), .35 + .42 * b + float(np.clip(r.normal(0, .03), -.1, .1)), -8 - r.uniform(0, 7)) for b in range(6) for _ in range(5)]
        return fade(outdoors(lay(3.6, (crowd(N, 3.2, 20 + i, .5, k=16), 0, 0), (crowd(N, 2.0, 30 + i, .1), 1.3, -2), *K), -13, 1.8, i), .01, .8)
    return many(3, one)


@sound("cry_fear", kind="hit", bus="World", spread=0.05, far=15, **at(-23))
def cry_fear():
    """Someone who cannot fight sees them come."""
    W_ = (("womancry_1", .4, 1.55, .97), ("womancry_3", .35, 1.45, 1.0), ("womancry_5", .55, 2.0, .94), ("womancry_2", .35, 1.7, 1.02)); L = [fade(outdoors(clip(n, a, b, r, 200, 7600, 14, .01, .25), -13, 1.5, i), .005, .4) for i, (n, a, b, r) in enumerate(W_)]
    return L + [fade(outdoors(man_(n, r), -14, 1.4, i), .004, .3) for i, (n, r) in enumerate((("1yell2", 1.08), ("2yell3", 1.1)))]


@sound("crowd_fear", kind="long", bus="World", spread=0.03, far=28, **at(-25))
def crowd_fear():
    """Many of them, some way off: running, calling to each other."""
    def one(i):
        x = clip("panic_%d" % (1, 3, 5)[i], .2, 6.8, .95, 180, 6000, 6, .4, 1.0); r = np.random.default_rng(i); c = [(outdoors(clip("womancry_%d" % (1 + int(r.integers(0, 5))), .35, 1.5, r.uniform(.9, 1.1), 200, 6000, 14, .01, .3), -6, 1.6, j), .5 + 1.7 * j + r.uniform(0, .5), -10 - r.uniform(0, 5)) for j in range(3)]
        return fade(outdoors(lay(6.8, (lowpass(x, 3500), 0, 0), *c, (lowpass(run_(i, 6.0, 7), 1800), .2, -13)), -9, 1.8, i), .3, 1.2)
    return many(3, one)


def run_(i, sec, men, soil="grass"):
    """Men running, each at his own pace: feet, cloth, what hangs at the belt."""
    r = np.random.default_rng(700 + i); L = []
    for m in range(men):
        t = r.uniform(0, .3); gap = r.uniform(.29, .35); lv = -r.uniform(0, 9); q = r.uniform(.8, 1.1); near = 0
        while t < sec - .2:
            f = ref("footstep_grass_00%d.ogg" % int(r.integers(0, 5))) if soil == "grass" else ref("footstep_concrete_00%d.ogg" % int(r.integers(0, 5)), -18); L.append((strike(rate(f, q * r.uniform(.92, 1.08)), .08), t, lv + r.uniform(-2, 1)))
            L.append((strike(rate(ref("impactSoft_heavy_00%d.ogg" % int(r.integers(0, 5)), -14), .9 * q), .05), t, lv - 7))
            if r.random() < .4: L.append((strike(norm(highpass(ref(U_cloth(int(r.integers(0, 4)))), 300)[:int(.15 * SR)], 0), .1), t + .05, lv - 11))
            if m % 3 == 0 and r.random() < .5: L.append((strike(highpass(rate(ref(glob.glob(S + "ui/ref/kenney/**/beltHandle%d.ogg" % (1 + int(r.integers(0, 2))), recursive=True)[0]), .7), 1500), .05), t + .03, lv - 17))
            t += gap * r.uniform(.96, 1.05)
    return norm(lay(sec, *L), 0)


@sound("feet_many", kind="long", bus="World", spread=0.05, far=14, **at(-24))
def feet_many():
    """A dozen men come running over grass: a rumble that is feet when it is near."""
    return many(4, lambda i: fade(run_(i, 3.2, 11 + i) * np.interp(np.arange(int(3.2 * SR)), [0, .5 * SR, 2.4 * SR, 3.2 * SR], [.3, 1, 1, .3]), .1, .5))


@sound("dog_alarm", kind="long", bus="World", spread=0.05, far=22, **at(-21.5))
def dog_alarm():
    """A dog has caught their smell: it does not stop."""
    def one(i):
        r = np.random.default_rng(i); L = []; t = 0.0; B_ = sorted(glob.glob(FL + "cut/bark_*.wav")); q = (.66, .74, .6, .7)[i]
        while t < 2.9:
            for _ in range(int(r.integers(1, 4))):
                x = rate(ref(B_[int(r.integers(0, len(B_)))], -20), q * r.uniform(.96, 1.05)); L.append((fade(bell(x, 420, 4, 1.0), .002, .06), t, -r.uniform(0, 4))); t += max(.21, len(x) / SR * .8) * r.uniform(.95, 1.15)
            t += r.uniform(.12, .4)
        return fade(outdoors(lay(3.6, *L), -14, 1.5, i), .002, .4)
    return many(4, one)


# ---------------------------------------------------------------- doors, chests, the ram
def plank(i, r=1.0, tail=.12): return strike(highpass(rate(ref("impactPlank_medium_00%d.ogg" % (i % 5), -16), r), 60), tail)
def oak(i, r=.5, tail=.25): return strike(rate(ref("impactWood_heavy_00%d.ogg" % (i % 5), -16), r), tail)
def cracked(i, r=1.0, tail=.3): return strike(highpass(rate(ref(glob.glob(FL + "oga_wood_cracks/**/" + CRACKS[i % 4], recursive=True)[0], -14), r), 180), tail)
def iron(n, r=1.0, tail=.1): return strike(highpass(rate(ref(D + n), r), 250), tail)
def splinters(i, sec=.6): r = np.random.default_rng(i); return lay(sec, *[(strike(highpass(rate(ref(W + "ax_cut_branch_0%d.wav" % int(r.integers(3, 8)), -18), r.uniform(1.0, 1.7)), 900), .04), sec * .7 * r.random() ** 1.4, -r.uniform(0, 14)) for _ in range(9)])


@sound("door_hit", kind="hit", bus="World", spread=0.05, far=14, **at(-18.5))
def door_hit():
    """An axe in a door: the edge bites, the whole door booms against its bar, a splinter goes."""
    return many(6, lambda i: fade(lay(.7, (strike(highpass(ref(W + "ax_hit_log_0%d.wav" % (1 + i), -16), 500), .06), 0, -2), (oak(i, .62, .22), 0, 0), (plank(i, .7), .002, -4), (iron("lock_open_01.ogg", .7 + .05 * i, .06), .012, -13), (splinters(i, .3), .03, -13)), .0008, .2))


@sound("door_break", kind="hit", bus="World", spread=0.04, far=18, **at(-15.5))
def door_break():
    """It gives: the boards crack through, the bar breaks, the door swings in and strikes the wall."""
    def one(i):
        return fade(lay(1.6, (cracked(i, .8, .4), 0, -1), (oak(i, .5, .3), 0, 0), (strike(highpass(ref(D + "wood_breaking_01.ogg", -16), 120), .4), .015, -3), (splinters(20 + i, .8), .04, -7), (cracked(i + 1, .65, .4), .09 + .02 * i, -4), (oak(i + 2, .56, .25), .5 + .05 * i, -3), (iron("metal_falling_01.ogg", .8, .2), .55, -16), *[(plank(i + j, .7 + .1 * j), .68 + .11 * j, -10 - 2 * j) for j in range(4)]), .0008, .3)
    return many(4, one)


@sound("bar_door", kind="hit", bus="World", spread=0.05, far=9, **at(-25))
def bar_door():
    """From within: the door pulled to, a beam dropped into its hooks."""
    return many(3, lambda i: fade(lay(1.1, (oak(i, .8, .12), 0, -3), (plank(i, .8, .08), 0, -6), (plank(i + 1, .62, .12), .42 + .05 * i, 0), (iron("lock_open_01.ogg", .8, .06), .43 + .05 * i, -11), (plank(i + 2, .7, .1), .55 + .05 * i, -5)), .001, .2))


@sound("ram_hit", kind="hit", bus="World", spread=0.04, far=30, **at(-14.5))
def ram_hit():
    """A tree trunk and four men against a gate: they grunt as one, and the whole wall booms."""
    def one(i):
        g = crowd(("3grunt1", "3grunt2", "3grunt4", "3grunt5"), .7, i, .03, .8, .95, 5); b = strike(rate(ref("impactWood_heavy_00%d.ogg" % i, -16), .3), .6); return fade(outdoors(lay(2.0, (g, 0, -13), (b, .2, 0), (strike(rate(ref("impactSoft_heavy_00%d.ogg" % i, -14), .3), .4), .2, -2), (cracked(i, .5, .3), .205, -8), (plank(i, .5, .2), .22, -8), (iron("metal_falling_02.ogg", .6, .3), .25, -17), *[(plank(i + j, .55, .1), .4 + .09 * j, -14 - 2 * j) for j in range(3)]), -14, 1.8, i), .002, .5)
    return many(5, one)


@sound("gate_break", kind="long", bus="World", spread=0.03, far=40, **at(-13))
def gate_break():
    """The gate goes: a beam as thick as a man breaks, both leaves come in, timber falls for two seconds."""
    def one(i):
        r = np.random.default_rng(i); L = [(plank(int(r.integers(0, 5)), r.uniform(.4, .8), .15), .5 + 1.6 * r.random() ** 1.2, -r.uniform(4, 14)) for _ in range(16)] + [(oak(int(r.integers(0, 5)), r.uniform(.35, .55), .3), .5 + 1.2 * r.random(), -r.uniform(3, 10)) for _ in range(6)]
        return fade(outdoors(lay(3.4, (strike(rate(ref("impactWood_heavy_00%d.ogg" % i, -16), .28), .7), 0, 0), (cracked(i, .42, .7), 0, -1), (cracked(i + 1, .5, .6), .14, -3), (strike(rate(ref(D + "wood_breaking_01.ogg", -16), .6), .8), .05, -3), (strike(rate(ref("impactSoft_heavy_00%d.ogg" % i, -14), .22), .7), .75, -1), (splinters(40 + i, 1.4), .1, -7), (iron("metal_falling_01.ogg", .55, .4), .8, -12), *L), -13, 2.0, i), .001, .7)
    return many(3, one)


@sound("chest_force", kind="hit", bus="World", spread=0.05, far=10, **at(-22))
def chest_force():
    """An axe's beard under the lid: wood groans, the lock springs, the lid falls back."""
    def one(i):
        c = norm(highpass(rate(_raw(find("creak%d.ogg" % (1 + i))), .8), 200), 0)[:int(.6 * SR)]; return fade(lay(1.7, (hill(c, .7), 0, -5), (cracked(i, 1.2, .12), .55, 0), (iron("metal_spring_0%d.ogg" % (1 + i % 2), .8, .12), .56, -6), (iron("lock_open_01.ogg", 1.0, .1), .565, -4), (oak(i, .95, .12), .82, -3), (plank(i, .9, .08), .83, -6), (iron("metal_hit_0%d.ogg" % (1 + i), 1.1, .06), .84, -13)), .02, .25)
    return many(3, one)


# ---------------------------------------------------------------- fire
FIRE_ = sorted(glob.glob(RT + "bsb_fire_heart/*"))
def flames(sec, lo, hi, r=1.0, k=0, at0=0.0):
    x = rate(_raw(RC + "flame_1.wav"), r); n = int(sec * SR); return norm(band(np.resize(x[int(at0 * SR):], n) if len(x) - int(at0 * SR) < n else x[int(at0 * SR):][:n], lo, hi), 0)
def spits(i, sec, how, big=.3):
    """Straw and dry wood in a fire: sharp small bursts, now and then a big one."""
    r = np.random.default_rng(800 + i); y = np.zeros(int((sec + .3) * SR))
    for t in r.random(how) * sec: q = rate(snap(int(r.integers(0, 4))), r.uniform(.45, 2.2)) * lin(-30 * r.random() ** (.5 if r.random() > big * .1 else 3)); a = int(t * SR); y[a:a + len(q)] += q[:len(y) - a]
    return norm(y, 0)


@sound("roof_catch", kind="long", bus="World", spread=0.04, far=18, **at(-21))
def roof_catch():
    """Thatch takes fire: it creeps with small sounds, then the whole slope goes up in one breath."""
    def one(i):
        n = int(2.9 * SR); u = np.linspace(0, 1, n); e = np.where(u < .45, .12 + .3 * u, np.minimum(1, .25 + (u - .45) * 5)) * np.where(u > .8, 1 - (u - .8) * 2.5, 1)
        w = hill(norm(lowpass(whoosh(SWING[i % 2], .3, 1.2, 40, 700, .4), 700), 0), .4); return fade(lay(3.0, (flames(2.9, 60, 5000, .8, i, .2 * i) * e, 0, 0), (w, 1.1, -2), (spits(i, 2.8, 260)[:n] * e, 0, -5), (rustle(i, 1.5, 700, 8000, .6), .2, -14)), .05, .6)
    return many(3, one)


@sound("blaze", kind="bed", bus="World", loop=1, far=16, **at(-21))
def blaze():
    """A house on fire: it roars in its own wind, timbers crack."""
    n = 16; r = np.random.default_rng(4); x = norm(sum(steady(flames(n + 2, 40, 900 if j == 0 else 5000, (.55, .8)[j], 0, .1 + .3 * j), 1.0) * (1, .7)[j] for j in range(2)), 0); t = np.arange(len(x)) / SR; x = x * (1 + .25 * np.interp(t, np.arange(0, 20, .7), r.normal(0, 1, 29)))
    y = lay(n + 2, (x, 0, 0), (spits(9, n + 1.6, 900), 0, -5), *[(strike(rate(ref(glob.glob(FL + "oga_wood_cracks/**/" + CRACKS[j % 4], recursive=True)[0], -14), r.uniform(.6, 1.0)), .2), 1 + 2.1 * j + r.uniform(0, 1), -10 - r.uniform(0, 6)) for j in range(7)]); return [bed(y[:int((n + 1.5) * SR)], 1.5)]


@sound("roof_fall", kind="long", bus="World", spread=0.03, far=35, **at(-15.5))
def roof_fall():
    """The roof falls in: rafters give one after another, the whole weight comes down, sparks and a breath of fire go up."""
    def one(i):
        r = np.random.default_rng(i); L = [(cracked(j + i, r.uniform(.5, .8), .3), .12 * j * r.uniform(.8, 1.3), -7 + j) for j in range(6)] + [(plank(int(r.integers(0, 5)), r.uniform(.45, .8), .2), .9 + 1.2 * r.random(), -r.uniform(3, 12)) for _ in range(14)]
        f = flames(2.6, 50, 5000, .7); f = f * np.interp(np.linspace(0, 1, len(f)), [0, .12, .3, 1], [0, 1, .6, 0]); return fade(outdoors(lay(4.2, *L, (strike(rate(ref("impactWood_heavy_00%d.ogg" % i, -16), .28), .7), .85, 0), (strike(rate(ref("impactSoft_heavy_00%d.ogg" % i, -14), .22), .8), .86, -1), (f, 1.0, -3), (spits(50 + i, 2.6, 330) * 1, 1.0, -8)), -14, 1.8, i), .002, .8)
    return many(3, one)


@sound("bucket", kind="hit", bus="World", spread=0.06, far=10, **at(-24))
def bucket():
    """Water thrown on a burning thatch: a slap, and steam."""
    h = norm(highpass(_raw(RC + "hiss_1.wav"), 3000), 0)
    return many(4, lambda i: fade(lay(1.8, (strike(ref(turn(SP, i), -20), .3), 0, 0), (h[int(.2 * i * SR):][:int(1.5 * SR)] * np.exp(-np.arange(len(h[int(.2 * i * SR):][:int(1.5 * SR)])) / SR / .45), .08, -5), (plank(i, 1.2, .04), .02, -13)), .001, .4))


# ---------------------------------------------------------------- shields
def shield_knock(i, r=1.0): return strike(lay(.3, (plank(i, .8 * r, .07), 0, 0), (oak(i, 1.0 * r, .06), 0, -3), (iron("metal_hit_0%d.ogg" % (1 + i % 5), .8, .03), .001, -17)), .1)


@sound("shields_close", kind="hit", bus="World", spread=0.04, far=18, **at(-18.5))
def shields_close():
    """A line shuts: board over board from one end to the other, then feet, then nothing."""
    def one(i):
        r = np.random.default_rng(i); L = [(shield_knock(j + i, r.uniform(.8, 1.15)), .035 * j + abs(r.normal(0, .015)) + .01, -abs(r.normal(0, 4))) for j in range(11)]; return fade(outdoors(lay(1.1, *L, *[(earth(j, .8), .4 + .05 * j + r.uniform(0, .03), -8 - r.uniform(0, 5)) for j in range(6)], *[(strike(norm(highpass(ref(U_cloth(j)), 300)[:int(.2 * SR)], 0), .1), .1 * j, -14) for j in range(4)]), -16, 1.4, i), .001, .35)
    return many(4, one)


@sound("shields_beat", kind="long", bus="World", spread=0.03, far=30, **at(-18.5))
def shields_beat():
    """Hafts and hilts against the boards, together: they want him to hear how many they are."""
    def one(i):
        r = np.random.default_rng(i); L = [(shield_knock(int(r.integers(0, 5)), r.uniform(.75, 1.1)), .05 + b * .56 + float(np.clip(r.normal(0, .02), -.045, .06)), -abs(r.normal(0, 4)) + (0 if b % 2 == 0 else -2)) for b in range(6) for _ in range(9)]; h = [(crowd(("3grunt1", "3grunt3", "3grunt5", "1yell9"), .6, i * 7 + b, .025, .8, .95, 7), b * .56, -9) for b in (1, 3, 5)]; return fade(outdoors(lay(3.9, *L, *h), -13, 1.8, i), .001, .5)
    return many(3, one)


@sound("drop_arms", kind="hit", bus="World", spread=0.06, far=10, **at(-25))
def drop_arms():
    """He throws it down: blade and board on the ground, and open hands."""
    return many(4, lambda i: fade(lay(1.0, (iron("metal_falling_0%d.ogg" % (1 + i % 2), .9 + .06 * i, .2), .0, -3), (earth(i, 1.0), 0, -4), (shield_knock(i, .9), .24 + .04 * i, -4), (earth(i + 1, .8), .26 + .04 * i, -5)), .001, .2))


# ---------------------------------------------------------------- what he takes
COIN = sorted(glob.glob(S + "**/handleCoins*.ogg", recursive=True))
def ping(r, seed): g = np.random.default_rng(seed); f = g.uniform(3800, 7200) * r; return strike(sing([(f, 0, 1), (f * 1.58, -5, .8), (f * 2.41, -10, .5)], .16, .035, seed), .05)
def coins(i, sec, how):
    r = np.random.default_rng(900 + i); L = [(ping(r.uniform(.8, 1.1), int(r.integers(0, 40))), sec * r.random() ** 1.3, -r.uniform(0, 16)) for _ in range(how)] + [(strike(highpass(rate(ref(D + "keys_0%d.ogg" % int(r.integers(1, 8))), r.uniform(.8, 1.1)), 1800), .08), sec * .6 * r.random(), -10 - r.uniform(0, 5)) for _ in range(3)]
    return norm(lay(sec + .2, *L, *([(highpass(ref(COIN[i % len(COIN)]), 900), 0, -5)] if COIN else [])), 0)


@sound("silver", kind="soft", bus="Effects", spread=0.05, **at(-26))
def silver():
    """Hacked silver and coins into a leather bag: small, bright, heavy for its size."""
    return many(5, lambda i: fade(lay(.7, (coins(i, .35, 9), 0, 0), (strike(norm(highpass(ref(U_cloth(i)), 200)[:int(.25 * SR)], 0), .1), .03, -8), (earth(i, 1.6, 150), .18, -13)), .002, .15))


@sound("loot_small", kind="soft", bus="Effects", spread=0.06, **at(-27))
def loot_small():
    """Something small and good goes into the bag."""
    return many(5, lambda i: fade(lay(.45, (strike(norm(highpass(ref(U_cloth(i)), 250)[:int(.3 * SR)], 0), .12), 0, 0), (coins(20 + i, .12, 2), .05, -9), (plank(i, 1.8, .03), .09, -12)), .003, .1))


@sound("loot_heavy", kind="soft", bus="World", spread=0.05, far=8, **at(-24))
def loot_heavy():
    """A great thing taken in his arms: it scrapes, he grunts, what is in it shifts."""
    def one(i):
        g = lowpass(man_("3grunt%d" % (2 + i), .88, body=3), 3500); return fade(lay(1.2, (strike(rate(ref(D + "wood_misc_0%d.ogg" % (3, 7, 8)[i % 3], -18), .7), .15), 0, -5), (short(g, .5), .1, -5), (norm(highpass(rate(_raw(find("creak%d.ogg" % (1 + i % 3))), .9), 200), 0)[:int(.5 * SR)], .2, -11), (coins(40 + i, .3, 10), .32, -8), (plank(i, .8, .08), .42, -7)), .003, .2)
    return many(4, one)


@sound("snore", kind="soft", bus="World", spread=0.05, far=4, **at(-34))
def snore():
    """A man asleep: in with a rattle, out with a sigh."""
    def one(i): return fade(lay(2.9, (hill(lowpass(norm(band(rate(cre(("snore", "snore_02", "snore")[i]), (.5, .62, .44)[i]), 90, 2600), 0), 1800)[:int(1.1 * SR)], .7, 1.3), 0, 0), (hill(norm(band(rate(cre("breath"), .55), 250, 2600), 0)[:int(1.1 * SR)], .25, 1.4), 1.35, -7)), .05, .3)
    return many(3, one)


@sound("quiet_kill", kind="hit", bus="Effects", spread=0.05, **at(-26))
def quiet_kill():
    """From behind, a hand over his mouth: cloth, a short breath that stops, the weight let down."""
    def one(i): return fade(lay(1.5, (strike(norm(highpass(ref(U_cloth(i)), 250)[:int(.3 * SR)], 0), .14), 0, -2), *[(p, t + .06, d - 4) for p, t, d in flesh(i, -4, .08)], (lowpass(man_("3grunt%d" % (3 + i), .95), 1100)[:int(.3 * SR)], .07, -5), (hill(norm(band(rate(cre("breath"), .8), 300, 2500), 0)[:int(.5 * SR)], .1, 1.5), .25, -13), (earth(i, .7), .85, -5), (strike(norm(highpass(ref(U_cloth(i + 1)), 200)[:int(.3 * SR)], 0), .15), .8, -8)), .003, .3)
    return many(3, one)


# ================================================================ asked for on 2026-12-29, once the raids stood in the game
@sound("lur.war", kind="long", bus="World", spread=0.02, far=70, **at(-16))
def lur_war():
    """The alarm on the horn: not the rite's long call, but short, short, long, hard blown, by a man who has just run."""
    def one(i):
        def f(q):
            q.part("a", 0, 0, -6); q.part("b", -9, 0, -4); q.part("c", 7, 0, -9)
            n = ("D3:e r:s D3:e r:s A3:h. r:w", "D3:e r:s D3:e r:s D3:q A3:h r:w", "A2:e r:s A2:e r:s E3:h. r:w")[i]
            q.play("a", "hornloud", n, 1, .98, shape=(.5, .2)); q.play("b", "bone", n, 1, .85, shape=(.5, .3)); q.play("c", "hornloud", n, 1.012, .8, shape=(.5, .2))
        x = played(5.0, 170 + i, f, 1.6).mean(1); x = norm(np.tanh(norm(x, 0) * 2.0), 0); return fade(outdoors(x, -10, 2.2, i), .006, 1.0)
    return many(3, one)


@sound("lur.answer", kind="long", bus="World", spread=0.03, far=260, **at(-25))
def lur_answer():
    """And from over the hill another answers: they have heard it, and they are coming."""
    def one(i):
        def f(q): q.part("a", 0, 0, -6); q.part("b", -9, 0, -4); n = ("A2:q D3:h. r:w", "D3:q A2:h. r:w")[i]; q.play("a", "hornloud", n, 1, .8, shape=(.35, .4)); q.play("b", "bone", n, 1, .7, shape=(.35, .4))
        x = lowpass(played(5.0, 180 + i, f, 2.4).mean(1), 900); return fade(valley(x, 4.0, -1, 60, 900, i), .05, 1.8)
    return many(2, one)


@sound("town_awake", kind="bed", bus="World", loop=1, far=40, **at(-29))
def town_awake():
    """The place is up: men call from yard to yard, feet between the houses, a door, iron that is taken down, a dog that will not stop. No word in it."""
    n = 18; r = np.random.default_rng(12); L = [(lowpass(run_(3, 8.5, 5), 2600), 0, -11), (lowpass(run_(5, 8.5, 6), 2600), 8.6, -9)]
    Y = ("1yell4", "3yell2", "1yell8", "3yell14", "2yell9", "1yell2", "3yell5", "yell13", "3yell8", "1yell12")
    for j in range(13): d = r.uniform(0, 12); L.append((lowpass(outdoors(man_(Y[int(r.integers(0, len(Y)))], r.uniform(.82, 1.02), body=2, b=.2), -9 + d * .5, 1.8, j), 5200 - 260 * d), .5 + 1.28 * j + r.uniform(0, .6), -3 - d))
    for j in range(5): L.append((lowpass(outdoors(iron("metal_hit_0%d.ogg" % (1 + j), .8, .06), -10, 1.4, j), 4000), 1.5 + 3.3 * j + r.uniform(0, 1), -17))
    for j in range(3): L.append((lowpass(outdoors(bar_door()[j], -8, 1.4, j), 2400), 2.4 + 5.4 * j, -13))
    for j in range(2): L.append((lowpass(outdoors(dog_alarm()[j], -5, 1.8, j), 1900), 3.0 + 8.0 * j, -14))
    return [bed(highpass(lay(n + 2, *L), 110)[:int((n + 1.5) * SR)], 1.5)]


@sound("door_crack", kind="hit", bus="World", spread=0.05, far=16, **at(-19))
def door_crack():
    """It holds, but a board has split from top to bottom."""
    return many(4, lambda i: fade(outdoors(lay(1.0, (cracked(i, .75, .3), 0, 0), (cracked(i + 2, .95, .2), .07, -5), (splinters(20 + i, .5), .04, -6), (oak(i, .6, .2), 0, -7)), -15, 1.3, i), .001, .3))


@sound("gate_crack", kind="hit", bus="World", spread=0.04, far=32, **at(-15.5))
def gate_crack():
    """The gate holds, but the beam behind it has begun to go: a long tearing groan in oak."""
    def one(i):
        g = hill(norm(band(rate(_raw(S + "ships/ref/cut/" + ("kcreak_1.wav", "kcreak_2.wav", "kcreak_3.wav")[i]), .42), 60, 1800), 0)[:int(1.3 * SR)], .25, 1.2)
        return fade(outdoors(lay(2.2, (cracked(i, .45, .6), 0, 0), (cracked(i + 1, .6, .4), .16, -5), (g, .1, -4), (splinters(60 + i, .9), .1, -9), (oak(i, .35, .3), 0, -5), *[(plank(i + j, .5, .12), .7 + .14 * j, -13 - j) for j in range(3)]), -13, 1.8, i), .001, .5)
    return many(3, one)


@sound("line_breaks", kind="hit", bus="World", spread=0.04, far=24, **at(-18.5))
def line_breaks():
    """The wall of shields is no wall any more: they knock apart, one goes down, feet everywhere."""
    def one(i):
        r = np.random.default_rng(90 + i); L = [(shield_knock(j + i, r.uniform(.7, 1.15)), .9 * r.random() ** 1.4, -abs(r.normal(0, 5))) for j in range(12)]
        return fade(outdoors(lay(2.2, *L, (crowd(("3grunt1", "3grunt3", "1yell9", "3grunt5"), 1.0, i, .3, .85, 1.0, 6), .05, -5), (run_(40 + i, 1.8, 6), .3, -9), (iron("metal_falling_0%d.ogg" % (1 + i % 2), .8, .3), .5, -12)), -14, 1.6, i), .001, .5)
    return many(3, one)


@sound("pry", kind="soft", bus="World", spread=0.06, far=5, **at(-31))
def pry():
    """A blade between two boards, and the bar comes up a finger's breadth."""
    K = [norm(band(rate(_raw(S + "ships/ref/cut/kcreak_%d.wav" % k), 1.3), 300, 5000), 0) for k in (1, 2, 3)]
    def one(i):
        x = K[i % 3]; n = int(.38 * SR); h = int(.02 * SR); e = np.convolve(x ** 2, np.ones(n), "valid")[::h]; o = np.argsort(-e); a = int(o[0]); b = next((int(q) for q in o if abs(int(q) - a) * h > n), a); s = x[(a if i < 3 else b) * h:][:n]
        return fade(lay(.6, (hill(norm(s, 0), .5, 1.0), 0, 0), (strike(highpass(rate(ref(D + "metal_hit_0%d.ogg" % (1 + i)), 1.5), 1200), .015), .02, -11), (plank(i, 1.4, .03), .34, -8)), .004, .1)
    return many(4, one)


@sound("torch_throw", kind="air", bus="World", spread=0.05, far=12, **at(-25))
def torch_throw():
    """A lit torch through the air, end over end: the flame flaps and lies down, flaps and lies down."""
    def one(i): n = int(.9 * SR); t = np.arange(n) / SR; f = norm(steady(flames(1.2, 80, 4200, 1.0, 0, .2 * i), .12), 0)[:n]; return fade(f * (.25 + .75 * np.maximum(0, np.sin(2 * np.pi * (4.6 + .4 * i) * t)) ** .7) * np.interp(t, [0, .1, .6, .9], [.3, 1, .7, .1]), .01, .2)
    return many(3, one)


if __name__ == "__main__":
    make(sys.argv[1:] or [n for n in RECIPES if RECIPES[n].__module__ == "__main__"])

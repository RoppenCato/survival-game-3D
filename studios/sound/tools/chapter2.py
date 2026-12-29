"""Chapter 2's sounds (2026-12-29), Doug, SD's: the rite, the trolls. Made the way new_effects.py makes them, with its tools: `python chapter2.py bolt brute_roar ...`, no name = all of them.
Recordings first; what soundbox made (`gen`) where we have none; the near strike is reckoned from what lightning is."""
import sys
from new_effects import *
import new_effects as E
from new_effects import _raw
MINE = set(E.RECIPES)          # what was there before: not made again from here

RT = S + "runes/ref/"; CR = S + "flesh/ref/"
def cut(n): return ref(RC + n + ".wav", -24)
def cre(n): return ref(glob.glob(CR + "oga_creature*/files/%s.ogg" % n)[0], -26)
def lower(x, r, lo=30, hi=9000): return band(rate(x, r), lo, hi)


def fat(x, drive=3.0, dark=2500):
    """A throat too big for its own voice: bent until it rasps, and the rasp made dark."""
    y = norm(x, 0); return norm(lowpass(np.tanh(y * drive), dark), 0)


def deep(x, r=0.5, under=-5, lo=28, hi=400, win=0.09):
    """The same voice an octave (or so) down, laid under itself in the same time: pieces of it played slower, one over the other."""
    n = len(x); w = int(win * SR); h = w // 2; W = np.hanning(w); src = np.pad(x, (w, 2 * w)); y = np.zeros(n + 3 * w)
    for i in range(0, n + w, h):
        g = np.interp(np.arange(w) * r, np.arange(w), src[i:i + w]); y[i:i + w] += g * W
    y = norm(band(y[w:w + n], lo, hi), 0); return norm(norm(x, 0) + y * lin(under), 0)


def warp(x, a, b=None, shape=1.0):
    """Its pitch and pace glide from a to b."""
    b = a if b is None else b; return bend(x, lambda u: a + (b - a) * u ** shape)


def hill(x, up=.35, curve=2.0): return x * swell(len(x) / SR + .002, up, curve)[:len(x)]
def breath(i, sec, r=1.0, lo=500, hi=5200, up=.55):
    """new_effects' breath, slowed when it is asked to last longer than the recording does."""
    x = _raw(RC + "breath_%d.wav" % (1 + i % 4)); a = int((.08 + .05 * (i % 3)) * SR); r = min(r, (len(x) - a) / (sec * SR) * .98)
    return norm(hill(band(rate(x[a:], r), lo, hi)[:int(sec * SR)], up, 1.5), 0)
def valley(x, sec=4.0, wet=-6, lo=60, hi=1500, seed=3):
    """The hills' answer to something great or far: long, dark, with its low end left in it."""
    r = np.random.default_rng(seed); n = int(sec * SR); t = np.arange(n) / SR; ir = r.standard_normal(n) * np.exp(-t / sec * 5) * np.minimum(1, t / .06)
    ir += sum(np.roll(r.standard_normal(n) * np.exp(-t / .12), int(q * SR)) * (t > q) * a for q, a in ((.31, .8), (.62, .5), (1.1, .35)) if q < sec); X = np.fft.rfft(ir); w = np.fft.rfftfreq(n, 1 / SR); X *= 1 / np.sqrt(1 + (lo / np.maximum(w, 1)) ** 4) / (1 + (w / (hi * .5)) ** 1.5); ir = np.fft.irfft(X, n); ir /= np.sqrt((ir ** 2).sum())
    m = len(x) + n; y = np.fft.irfft(np.fft.rfft(x, m) * np.fft.rfft(ir, m), m); d = np.zeros(m); d[:len(x)] = x; return d + y * lin(wet)
def cave(x, sec=1.4, wet=-9, dark=2600, seed=3): return far(x, sec, wet, dark, seed)


# ================================================================ lightning, reckoned

def lightning(seed, near, high=2600.0, sec=9.0, wild=0.5):
    """What a stroke is: a crooked channel kilometres long, every metre of it a small bang at the same moment. The nearest metres come first and all at once (the crack), the rest as long as
    sound needs from further up (the roll); a stretch that lies across the way to the ear comes in one clap, one that points away is drawn out. Each bang is a short N of pressure, and the air keeps the high tones of the far ones."""
    r = np.random.default_rng(seed); n = int(sec * SR); step = 0.6
    def path(at, up, metres, crook):
        P = [np.array(at, float)]; d = np.array(up, float); d /= np.linalg.norm(d); aim = d.copy(); k = int(metres / step); slow = np.zeros(3)
        for i in range(k):
            if i % 10 == 0: slow = r.normal(0, crook, 3)                    # a bend every few metres, small ones within it
            d = d * .82 + aim * .18 + slow * .28 + r.normal(0, crook * .55, 3) * .5; d /= np.linalg.norm(d); P.append(P[-1] + d * step)
        return np.array(P)
    main = path((near, 0, 0), (r.normal(0, .25), r.normal(0, .25), 1), high, wild); L = [(main, 1.0)]
    top = main[-1]; way = r.normal(0, 1, 2); L.append((path(top, (way[0], way[1], .12), high * 1.1, wild), .8))      # and on through the cloud
    for _ in range(9):                                                                                                # branches, weaker, downwards
        q = main[int(r.uniform(.04, .8) * len(main))]; L.append((path(q, (r.normal(0, 1), r.normal(0, 1), -.6), r.uniform(60, 420), wild), r.uniform(.2, .5)))
    X = np.concatenate([p for p, _ in L]); g = np.concatenate([np.full(len(p), a) for p, a in L]); d = np.sqrt((X ** 2).sum(1)); t = (d - d.min()) / 343.0
    y = np.zeros(n + SR); edges = [0, 40, 80, 150, 300, 500, 800, 1200, 1800, 2600, 9999]
    for a, b in zip(edges[:-1], edges[1:]):
        k = (d >= a) & (d < b) & (t < sec)
        if not k.any(): continue
        h = np.bincount((t[k] * SR).astype(int), weights=g[k] / d[k] ** .85, minlength=n)[:n]; m = (max(a, near) + min(b, 3000)) / 2
        w = int(SR * (.0011 + .00055 * m ** .34)); N = np.linspace(1, -1, 2 * w)                                       # the N grows longer on its way
        f = np.convolve(h, N)[:n]; y[:n] += lowpass(f, min(16000, 2.4e6 / max(m, 40) ** 1.05), 1)
    return norm(highpass(y[:n], 24), 0)


def tearing(seed, sec, lo=1400, hi=14000):
    """Cloth torn across the sky: hundreds of dry snaps, thicker and thicker up to the strike."""
    r = np.random.default_rng(seed); n = int(sec * SR); y = np.zeros(n); m = int(sec * 900)
    for at, a in zip(np.sort(r.random(m) ** .55) * (n - 60), r.random(m) ** 3): k = int(at); y[k:k + 3] += np.array([1, -.7, .2])[:max(0, min(3, n - k))] * a
    return norm(band(y, lo, hi) * np.linspace(.12, 1, n) ** 1.6, 0)


TH = S + "weather/ref/bsb_thunder/bsb_%d.flac"
def roll_(k, t0, sec, a=.4, b=2.5, lo=26): return norm(fade(highpass(_raw((TH if k in (2718, 3113, 3114, 3115, 3116, 3179, 3180) else RT + "bsb_thunder_falls/bsb_%d.flac") % k)[int(t0 * SR):int((t0 + sec) * SR)], lo), a, b), 0)


@sound("bolt", up=3.5, kind="long", bus="World", spread=0.03, far=60)
def bolt():
    """Lightning strikes beside him: the air tears for a moment, a crack with nothing before it, the body of it in the ground, stone and wood going, and the whole sky rolls away after."""
    def one(i):
        x = lightning(40 + i, (16, 24, 13, 31)[i], (2300, 2800, 2000, 3000)[i], 9.0, (.55, .5, .62, .45)[i]); T = (.05, .035, .06, .045)[i]; tear = tearing(i, T)
        c = [strike(highpass(cut("crack_%d" % (1 + i % 3)), 500), .12), strike(rate(ref(glob.glob(CR + "oga_wood_cracks/**/" + CRACKS[i], recursive=True)[0], -14), .7), .3)]
        body = norm(np.concatenate([np.zeros(0), sum(np.pad(strike(rate(ref(RC + "stone_%d.wav" % (1 + (i + j) % 5), -20), (.3, .24, .36)[j]), (.5, .8, .4)[j]), (0, SR * 3))[:SR * 2] * lin((0, -2, -4)[j]) for j in range(3))]), 0)
        rolling = roll_((3115, 3116, 2718, 3115)[i], (.3, .2, 0, 4.0)[i], 8.8, .15, 4.0)
        y = lay(9.2, (tear, 0, -13), (x, T, 0), (c[0], T, -7), (c[1], T + .004, -9), (lowpass(body, 420), T + .002, -5), (rolling, T + .12, (-7, -7, -8, -6)[i]), (roll_(3113, (1.0, 2.2, 3.4, 1.0)[i], 1.5, .004, 1.0), T + .02, -5))
        y = y + np.pad(tearing(20 + i, .9, 900)[::-1] * np.exp(-np.arange(int(.9 * SR)) / SR / .22), (int(T * SR), len(y)))[:len(y)] * lin(-9)
        y = norm(y, 0); y = norm(np.tanh(y * 1.9) , 0)                      # so near that the ear itself gives way
        return fade(lowpass(y, 13000, 1), .0005, 3.0)
    return many(4, one)


@sound("thunder", up=0, kind="long", bus="World", spread=0.06, far=90)
def thunder_far():
    """Far off, behind the hills: it mutters, swells and dies; four from the sky itself, three reckoned, each longer and darker than the last."""
    def real(k, t0, sec): return roll_(k, t0, sec, .5, 4.0, 30)
    def made(i):
        x = lightning(70 + i, (1500, 2300, 3200)[i], 3000, 9.5, .6); return fade(lowpass(norm(x, 0), (520, 380, 300)[i], 2), .25, 4.5)
    return [real(3116, 0, 10), real(3180, 0, 10), real(3181, 2, 11), real(3183, 12, 11)] + [lay(11.5, (made(i), 0, 0), (roll_((3179, 3114, 3181)[i], (0, 0, 20)[i], 10, 1.5, 4.5, 30), .6, -5)) for i in range(3)]


# ================================================================ the rite

STONE_LOG = sorted(glob.glob(RT + "bsb_stone/*.flac"))
def grind(i, sec, r, lo=40, hi=5000):
    x = _raw(RC + "grind_%d.wav" % (1 + i % 2)); y = rate(x, r); k = int(np.ceil(sec * SR / len(y))) + 1; w = int(.25 * SR); z = y
    for _ in range(k - 1): u = np.linspace(0, 1, w); z = np.concatenate([z[:-w], z[-w:] * np.cos(u * np.pi / 2) + y[:w] * np.sin(u * np.pi / 2), y[w:]])
    return norm(band(z[:int(sec * SR)], lo, hi), 0)


def pebbles(i, sec, how, when, small=1.0):
    """Small stones and crumbs of earth that run off something: `when` of 0..1 is how thick they come."""
    r = np.random.default_rng(500 + i); C = clacks(); X = _raw(STONES); y = np.zeros(int((sec + .4) * SR))
    for t in np.sort(r.random(how)):
        s, e, _ = C[r.integers(0, len(C))]; p = rate(X[int(s * SR):int((s + .09) * SR)], r.uniform(1.0, 2.3) * small); p = norm(strike(highpass(p, 500), .025), 0) * lin(r.uniform(-20, 0)) * when(t); k = int(t * sec * SR); y[k:k + len(p)] += p
    return norm(y, 0)


@sound("stone_rise", like="rise", up=3, kind="long", bus="World", spread=0.05, far=9)
def stone_rise():
    """A stone breaks up through the turf: roots tear one after another, it grinds up out of the ground with its whole weight, earth and pebbles run off it, and it comes to rest with one deep knock."""
    def one(i):
        r = np.random.default_rng(i); S_ = 3.1; g = grind(i, S_, (.42, .5, .37, .46, .4)[i], 34, 2600); sc = grind(i + 1, S_, (.8, .7, .9, .75, .85)[i], 300, 6000); t = np.linspace(0, 1, len(g))
        lump = np.interp(t, np.linspace(0, 1, 15), np.concatenate([[.1], r.uniform(.45, 1, 13), [.12]])) * np.minimum(1, t / .1)      # it comes in heaves
        roots = [(strike(band(rate(grass(j, r.uniform(.5, .8), .16), 1), 200, 7000), .12), .05 + .11 * j + r.uniform(0, .05), -3 - r.uniform(0, 6)) for j in range(9)]
        snaps = [(strike(rate(snap(j), r.uniform(.3, .6)), .01), r.uniform(.05, 1.3), -11 - r.uniform(0, 7)) for j in range(6)]
        turf = [(earth(j, r.uniform(.45, .7)), r.uniform(.1, .9) if j < 3 else r.uniform(1, 3), -4 - r.uniform(0, 6)) for j in range(8)]
        knock = [(lowpass(strike(rate(ref(RC + "stone_%d.wav" % (1 + i % 5), -20), .34), .5), 900), S_, 0), (earth(i, .4, 30), S_ + .005, -1), (strike(rate(cut("clack_%d" % (1 + i % 2)), .55), .12), S_, -9)]
        return fade(lay(4.3, (norm(g * lump, 0), 0, -4), (norm(sc * lump ** 2, 0), 0, -13), (rustle(i, 1.6, 200, 5000, .25), 0, -9), (pebbles(i, 3.6, 90, lambda u: .25 + u), .5, -8), *roots, *snaps, *turf, *knock), .02, .5)
    return many(5, one)


@sound("stone_shatter", like="break", up=1.5, kind="long", bus="World", spread=0.06, far=14)
def stone_shatter():
    """A standing stone struck to pieces: a crack through the whole of it, the halves breaking, and for two seconds the pieces land in the grass and on each other."""
    def one(i):
        r = np.random.default_rng(60 + i); q = [strike(rate(ref(RC + "stone_%d.wav" % (1 + (i + j) % 5), -20), (.9, .6, .42)[j]), (.12, .25, .4)[j]) for j in range(3)]
        big = [(strike(rate(ref(RC + "stone_%d.wav" % (1 + r.integers(0, 5)), -20), r.uniform(.6, 1.1)), .1), .28 + 1.1 * r.random() ** 1.5, r.uniform(-14, -5)) for _ in range(9)]
        soft = [(earth(j, r.uniform(.6, 1)), .3 + 1.2 * r.random(), r.uniform(-14, -6)) for j in range(7)]
        return fade(lay(2.7, (highpass(cut("crack_%d" % (1 + i % 3)), 300), 0, -1), (q[0], 0, -2), (q[1], .012, -2), (lowpass(q[2], 500), .01, -1), (strike(highpass(ref(glob.glob(CR + "oga_wood_cracks/**/" + CRACKS[i % 4], recursive=True)[0], -14), 1200), .05), .001, -6), (pebbles(30 + i, 2.0, 130, lambda u: (1 - u) ** 1.2 + .08), .1, -6), *big, *soft), .0005, .5)
    return many(5, one)


@sound("blood_run", like="drip", up=3, kind="soft", bus="World", spread=0.05, far=5)
def blood_run():
    """Blood along a channel in stone: thick, slow, a thread of it finding its way down, drops at the end of it."""
    def one(i):
        r = np.random.default_rng(80 + i); y = np.zeros(int(4.2 * SR)); D_ = [rate(cut("drop_%d" % (1 + j)), .62) for j in range(6)]
        for j in range(70):                                                     # a run is many small drops too close to tell apart
            t = 3.4 * r.random(); p = band(rate(D_[r.integers(0, 6)], r.uniform(.8, 1.7)), 180, 3500); p = strike(p, r.uniform(.01, .035)) * lin(-r.uniform(4, 20)) * (np.sin(min(1, t / 1.0) * 1.57) * (1 - t / 4.2)); k = int(t * SR); y[k:k + len(p)] += p[:len(y) - k]
        sq = [(hill(squelch(i + j, .5, 150, 1800), .3), .1 + .8 * j, -13 - 2 * j) for j in range(3)]
        dr = [(strike(D_[(i + j) % 6], .12), 2.2 + .55 * j + r.uniform(0, .2), -4 - 2 * j) for j in range(3)]
        return fade(lay(4.4, (norm(y, 0), 0, -3), *sq, *dr), .05, .6)
    return many(4, one)


@sound("drip", up=0, kind="soft", bus="World", spread=0.08, far=5)
def drip():
    """A drop of blood falls on the stone: heavier than water, no ring."""
    return many(6, lambda i: strike(lay(.5, (band(rate(cut("drop_%d" % (1 + i)), (.7, .62, .75, .66, .58, .7)[i]), 120, 4000), 0, 0), (squelch(i, .12, 300, 2500), 0, -10), (strike(claw(np.random.default_rng(i), .004), .01), 0, -16)), .2))


def whole(notes, sec, vib=0.0, up=.4):
    """Glasses that sing, low: [(Hz, dB)], coming and going."""
    t = np.arange(int(sec * SR)) / SR; y = np.zeros(len(t))
    for j, (f, g) in enumerate(notes):
        for d in (-.35, .4): y += lin(g) * np.sin(2 * np.pi * (f + d) * t + j * 1.7 + 3 * np.sin(2 * np.pi * .21 * t + j) * vib)
    return norm(hill(y, up, 1.6), 0)


@sound("rune_fill", like="rise", up=-3, kind="long", bus="World", spread=0.02, far=7)
def rune_fill():
    """Red runs into the rune: a low tone opens in the stone, the stone ticks as it warms, a breath of fire at the end of it."""
    bowl = [_raw(RC + "bowl_%d.wav" % (1 + j)) for j in range(4)]; fire = _raw(RC + "flame_1.wav")
    def one(i):
        b = rate(bowl[i % 4], (.35, .3, .4)[i % 3]); b = norm(lowpass(b, 480)[int(.02 * SR):int(2.0 * SR)], 0); b = hill(b, .5, 1.5)
        T = [(strike(claw(np.random.default_rng(10 * i + j), .005), .008), .1 + 1.3 * j / 9, -20 + j * .4) for j in range(9)]
        w = norm(band(fire, 120, 2400)[int(i * .3 * SR):][:int(1.7 * SR)], 0); w = hill(w, .72, 2)
        return fade(lay(2.1, (whole([(73.4, 0), (110, -4), (146.8, -8), (220, -15)], 1.9, .4, .6), 0, -1), (b, .05, -5), (w, .1, -9), *T), .05, .4)
    return many(3, one)


@sound("rune_look", like="page", up=1, kind="soft", bus="World", spread=0.05, far=6)
def rune_look():
    """The stone he looks at wakes: hardly more than the stone warming and one low breath of a tone."""
    return many(4, lambda i: fade(lay(1.0, (whole([((110, 146.8, 98, 130.8)[i], 0), ((220, 293.7, 196, 261.6)[i], -9)], .9, .3, .3), 0, 0), *[(strike(claw(np.random.default_rng(60 * i + j), .004), .006), .04 + .09 * j, -14 - j) for j in range(4)]), .03, .3))


@sound("rune_take", like="rise", up=0, kind="long", bus="World", spread=0.02)
def rune_take():
    """It goes into him: air drawn in, two beats of a heart, and a warm low tone that stays a moment in the chest."""
    def one(i):
        h = _raw(RC + "heart_%d.wav" % (1 + i % 2)); q = sorted(events(RC + "heart_%d.wav" % (1 + i % 2), -18, .1, .03), key=lambda e: -e[2])[0][0]; h = norm(fade(lowpass(rate(h[int(max(0, q - .02) * SR):int((q + 1.0) * SR)], .8), 260), .01, .3), 0)
        b = breath(i, .7, .8, 250, 3800, .75); w = whoosh(SWING[i % 2], .5, .7, 70, 900, .8)
        return fade(lay(2.6, (b, 0, -9), (norm(w, 0), .02, -6), (h, .66, 0), (whole([(73.4, 0), (110, -3), (185, -11), (220, -13)], 1.8, .3, .25), .66, -4)), .03, .7)
    return many(3, one)


@sound("rite_wind", kind="bed", bus="World", loop=1, like="hit", up=-4.5)
def rite_wind():
    """The wind that comes when it is called: gusts laid over each other, low, with a hollow tone in it, nothing like the everyday one."""
    g = [_raw(S + "weather/ref/cut/gust_%d.wav" % (1 + k)) for k in range(4)]; n = int(18 * SR); y = np.zeros(n)
    for k in range(9): q = rate(g[k % 4], (.7, .82, .6, .9)[k % 4]); q = norm(hill(q, .5, 1.2), 0); a = int(k * 2 * SR); idx = np.arange(a, a + len(q)) % n; np.add.at(y, idx, q * lin((0, -3, -1, -4)[k % 4]))
    y = norm(band(y, 70, 3200), 0); h = norm(bell(bell(band(y, 150, 900), 220, 14, .25), 330, 11, .2), 0); return [norm(steady(y + h * lin(-3), 2.0), -1.5)]


@sound("lur", like="rise", up=2, kind="long", bus="World", spread=0.0, far=30)
def lur():
    """One long call of the bronze horn: a low note that leans into the fifth over it, and hangs in the hills."""
    def one(i):
        def f(q):
            q.part("a", 0, 0, -6); q.part("b", -9, 0, -3)
            q.play("a", "hornloud", ("D3:e A3:h. r:e", "A2:e E3:h. r:e", "D3:q. A3:q D4:q. r:w")[i], 1, .86, shape=(.25, .5)); q.play("b", "bone", ("D3:h. r:q", "A2:h. r:q", "D3:h. r:q")[i], 1, .7, shape=(.3, .5))
        x = played(5.6, 70 + i, f, 2.4).mean(1); return fade(far(x, 2.6, -7, 1900, i), .02, 1.2)
    return many(3, one)


@sound("drum", like="break", up=-3, kind="hit", bus="World", spread=0.03, far=16)
def drum():
    """One blow on a great skin over a frame: the mallet, the hide, the ring of the wood, and the ground under it."""
    import band as B
    def one(i):
        def f(q):
            q.part("a", 0, 0, -9); q.hit("a", "frame", 0, .95, rate_=(.7, .66, .72, .68)[i]); q.hit("a", "bdrum", 0.0, .8, rate_=.95); q.hit("a", "warhand", 0.0, .6, rate_=.8)
        return strike(trim(played(2.4, 80 + i, f, 1.2).mean(1), -40, .002, .3), .8, .1)
    return many(4, one)



@sound("rite_rise", like="bolt", up=-1, kind="long", bus="World", spread=0.0, far=60)
def rite_rise():
    """Eight seconds that climb without a stop: wind, a roll on the great skins, men and women on tones that slide upwards against each other, beats closer and closer; and then nothing, for the strike to fall into."""
    import band as B, choir
    N = int(8.0 * SR); t = np.arange(N) / SR; u = t / 8.0; up_ = lambda k, floor=.02: floor + (1 - floor) * u ** k
    def one(i):
        who = [("men", [(0, 14, 38)], 3, ("u", "o")), ("men", [(0, 14, 50)], 4, ("o", "a")), ("women", [(1.2, 13, 62)], 4, ("o", "a")), ("women", [(3.0, 11.4, 69)], 3, ("a", "a"))]; y = np.zeros(N)
        for k, (w, L, m, v) in enumerate(who):
            x = choir.sing(int(12.5 * SR), 72, L, w, m, v, 60 + 7 * i + k, .9).mean(1); x = bend(x, lambda q, k=k: .97 + (.10, .16, .28, .42)[k] * np.clip(q * 1.25, 0, 1) ** 2.2)[:N]; x = np.pad(x, (0, N - len(x))); y += norm(x, 0) * up_((1.2, 1.4, 2, 2.6)[k]) * lin((-4, -3, -2, -3)[k])
        g = norm(band(np.resize(_raw(S + "weather/ref/cut/gust_%d.wav" % (1 + i)), N), 160, 6000), 0); g = lowpass(g, 900) * (1 - u) + g * u; y += g * up_(1.8) * lin(-5)
        d = np.zeros(N + SR); at_ = .1; gap = .82; j = 0; hit_ = [strike(trim(played(1.5, 90 + q, lambda s, q=q: (s.part("a", 0, 0, -9), s.hit("a", "frame" if q % 2 else "war", 0, .9, rate_=.75)), 1.0).mean(1), -40, .001, .2), .4, .05) for q in range(3)]
        while at_ < 7.95:
            h = hit_[j % 3] * lin(-9 + 9 * at_ / 8); k = int(at_ * SR); h = h[:len(d) - k]; d[k:k + len(h)] += h; at_ += gap; gap = max(.075, gap * .91); j += 1
        y += norm(d[:N], 0) * lin(-1); r = roll_(3114, 1.0, 8.0, 1, .01); y[:len(r[:N])] += r[:N] * up_(2.4)[:len(r[:N])] * lin(-5)
        y = norm(y, 0); y = np.tanh(y * (1 + 1.2 * u)); return fade(norm(highpass(y, 32), 0), .3, .012)
    return many(2, one)


@sound("rite_voice", like="rise", up=-4.5, kind="long", bus="World", spread=0.0, far=40)
def rite_voice():
    """After it: one woman's voice, thin and alone, calling as one calls cattle home over a valley, and the hills after her."""
    A = ((("womanthin_5", .1, 8.2), ("kulning_5", .85, 5.6)), (("kulning_5", .85, 5.6), ("womanthin_1", .85, 8.0)), (("kulning_7", .45, 4.3), ("womanthin_5", .1, 8.2)))
    def one(i):
        (n, a, b), (m, c, d) = A[i]; f = lambda q, x0, x1, r, k: norm(rate(gen(q, x0, x1, 250, 7600, .25, .7, 16), r), 0); x = f(n, a, b, (.94, .9, .92)[i], 0); y = f(m, c, d, .94, 1); L = len(x) / SR; return fade(valley(lay(L + 1.2 + len(y) / SR, (x, 0, 0), (lowpass(y, 3000), L + .5, -8)), 4.2, -4, 180, 3200, i), .15, 3.0)
    return many(3, one)

@sound("crowd_breath", like="tell", up=2, kind="soft", bus="World", spread=0.0, far=10)
def crowd_breath():
    """Thirty people draw their breath at once, and hold it."""
    def one(i):
        r = np.random.default_rng(i); L = [(breath(int(r.integers(0, 4)), r.uniform(.6, .95), r.uniform(.72, 1.25), 350, 5200, r.uniform(.6, .8)), r.uniform(0, .28), -r.uniform(2, 14)) for _ in range(26)]
        return fade(far(lay(1.4, *L), .9, -10, 3500, i), .05, .3)
    return many(3, one)


@sound("torch_on", like="wake", up=0, kind="hit", bus="World", spread=0.06, far=8)
def torch_on():
    """Pitch catches: a soft thump of air, then it burns up and settles."""
    x = _raw(RC + "flame_1.wav"); c = _raw(RC + "crackle_1.wav")
    def one(i):
        n = int(1.5 * SR); a = hill(norm(band(np.resize(x[int(.3 * i * SR):], n), 60, 6000), 0), .16, 1.2); p = norm(lowpass(rate(whoosh(SWING[i % 2], .4, .5, 50, 500, .3), .7), 420), 0)
        return fade(lay(1.6, (a, 0, 0), (p, 0, -3), (norm(highpass(np.resize(c[int(.4 * i * SR):], n), 900), 0) * np.linspace(.1, 1, n) * np.linspace(1, 0, n), .1, -8)), .01, .5)
    return many(3, one)


# ================================================================ the trolls
def at(level): return dict(like="hit", up=level + 19.5)          # so loud, close to, in the same measure as the old sounds (his own hit is -19.5, a step on rock -38.5)
def rough(x, hz=70, k=.7, seed=0):
    """What makes a scream unbearable is its shake, 30 to 150 times a second (it is what a crying child and a siren share)."""
    t = np.arange(len(x)) / SR; r = np.random.default_rng(seed); w = np.interp(t, np.arange(0, t[-1] + .1, .04), 1 + r.normal(0, .16, int((t[-1] + .1) / .04) + 1)[:len(np.arange(0, t[-1] + .1, .04))])
    return x * (1 - k * (.5 + .5 * np.sin(2 * np.pi * np.cumsum(hz * w) / SR)))


def clip(n, a, b, r=1.0, lo=60, hi=7600, quiet=8, fa=.02, fb=.15): return norm(rate(gen(n, a, b, lo, hi, fa, fb, quiet), r), 0)
def animal(n, r, lo=30, hi=7000): return norm(fade(band(rate(cre(n), r), lo, hi), .015, .12), 0)
def under(x, r=.5, dB=-5): return deep(x, r, dB)
def chest(x, f=170, dB=6): return norm(bell(bell(x, f, dB, 1.2), 420, 3, 1.0), 0)      # a bigger chest than a man's
ROAR = (("trollroar_1", .25, 1.25), ("trollroar_6", .3, 1.75), ("trollroar_8", .1, 1.5), ("trollroar_5", .02, 1.4), ("trollroar_3", .0, .95))


@sound("brute_roar", kind="long", bus="World", spread=0.05, far=26, **at(-17.5))
def brute_roar():
    """The brute has seen him: a breath, then a roar out of a chest as big as a barrel, more bull than man, breaking into gravel at the end."""
    def one(i):
        n, a, b = ROAR[i]; x = clip(n, a, b, (.7, .74, .66, .7, .55)[i]); bull = clip("cowlow_%d" % (1 + i), .45, 2.0, (.62, .55, .6, .5, .58)[i], 50, 5000); b2 = animal(("roar_06", "roar_05", "roar_04", "monster_20", "roar_06")[i], (.55, .6, .5, .62, .48)[i])
        s = len(x) / SR; y = lay(max(s, 2.0) + .3, (under(x, .5, -3), .12, 0), (fat(bull, 5, 2200), .1, -6), (fat(b2, 3, 3500), .16, -5), (breath(i, .3, .6, 200, 2600, .7), 0, -14))
        y = chest(rough(fat(y, 1.8, 6000), (34, 28, 31, 26, 36)[i], .45, i)); return fade(warp(y, 1.06, .86, 1.5), .04, .5)
    return many(5, one)


@sound("brute_grunt", kind="hit", bus="World", spread=0.07, far=11, **at(-25.5))
def brute_grunt():
    """A brute to itself: short, through nose and throat."""
    A = (("grunt_01", .62), ("monster_09", .6), ("grunt_09", .55), ("monster_15", .6), ("grunt_06", .5), ("monster_04", .8))
    return many(6, lambda i: fade(chest(fat(lay(1.3, (under(animal(*A[i]), .55, -4)[:int(1.1 * SR)], 0, 0), (snort(i, .5, 100, 1800), .02, -7)), 1.8, 4000), 150, 4), .02, .2))


@sound("brute_breath", kind="soft", bus="World", spread=0.06, far=8, **at(-32))
def brute_breath():
    """In through a wide nose, a catch, and out again, heavy, with spit in it."""
    def one(i):
        a = hill(norm(band(rate(cre(("snore", "snore_02", "breath", "snore_02")[i]), (.42, .6, .5, .5)[i]), 70, 2600), 0)[:int(1.0 * SR)], .6, 1.3); b = hill(clip("trollbreath_%d" % (1, 3, 5, 2)[i], (.55, .8, .6, 1.5)[i], (1.7, 2.0, 1.8, 2.7)[i], .9, 60, 5000, 6), .25, 1.3)
        o = hill(norm(band(rate(cre("breath"), (.4, .45, .37, .42)[i]), 110, 3000), 0)[:int(1.3 * SR)], .2, 1.4); return fade(lay(2.6, (a, 0, -3), (b, 1.0, -3), (o, 1.05, 0), (squelch(i, .2, 300, 2000), 1.1, -20)), .05, .3)
    return many(4, one)


@sound("brute_sniff", kind="soft", bus="World", spread=0.06, far=9, **at(-31))
def brute_sniff():
    """It has his scent: two or three short pulls of air, a long one."""
    def one(i):
        s = lambda j, r, sec: hill(norm(band(rate(_raw(RC + "breath_%d.wav" % (1 + (i + j) % 4))[int(.08 * SR):], r), 260, 3600), 0)[:int(sec * SR)], .7, 1.2); n = 2 + i % 2
        return fade(lay(1.7, *[(s(j, .8 + .1 * j, .15), .2 * j + .02 * i, -4 + j) for j in range(n)], (s(3, .5, .7), .22 * n + .06, 0), (snort(i, .55, 120, 1500), .22 * n + .85, -8)), .02, .1)
    return many(4, one)


@sound("brute_tell", kind="soft", bus="World", spread=0.05, far=8, **at(-31))
def brute_tell():
    """Before its blow: the breath goes in, a hoarse rattle in it, its feet take hold."""
    def one(i):
        g = hill(norm(band(rate(cre(("snore", "snore_02", "monster_04", "snore")[i]), (.8, .9, 1.1, .7)[i]), 80, 1500), 0)[:int(.5 * SR)], .7, 1.4); return fade(lay(.58, (breath(i, .46, .62, 180, 3000, .75), 0, 0), (g, .02, -5), (earth(i, .6, 45), .03, -6)), .02, .08)
    return many(4, one)


@sound("brute_hurt", kind="hit", bus="World", spread=0.06, far=14, **at(-22))
def brute_hurt():
    """Struck: angry rather than hurt."""
    A = (("trollhurt_2", .05, 1.0, .75), ("trollhurt_4", .2, 1.0, .72), ("trollhurt_6", .3, 1.0, .8), ("trollhurt_7", .02, .8, .7), ("trollhurt_1", .1, .9, .78))
    def one(i):
        n, a, b, r = A[i]; x = clip(n, a, b, r, 90, 6000, 10, .01, .25); y = animal(("hurt_05", "monster_10", "grunt_03", "troll_02", "monster_18")[i], (.6, .62, .6, .55, .6)[i]); return fade(chest(rough(fat(lay(1.1, (under(x, .5, -5), 0, 0), (y, .01, -4)), 2.2, 4500), 32, .35, i)), .006, .25)
    return many(5, one)


@sound("brute_die", kind="long", bus="World", spread=0.04, far=20, **at(-21))
def brute_die():
    """The roar goes out of it: down and down, a rattle, the last of the air."""
    def one(i):
        n, a, b = ROAR[(1, 3, 2)[i]]; x = warp(clip(n, a, b, .85), .95, .42, .8); m = warp(clip("cowlow_%d" % (2 + i), .45, 2.0, .7, 50, 4000), 1, .5); d = animal(("die_03", "monster_20", "die_02")[i], .5)
        out = hill(norm(band(rate(cre("breath"), .33), 90, 2200), 0)[:int(1.6 * SR)], .15, 1.5); y = chest(fat(lay(3.0, (under(x, .5, -3), 0, 0), (fat(m, 4, 1800), .05, -6), (d, .9, -6)), 1.6, 4500)); return fade(lay(3.8, (rough(y, 24, .5, i), 0, 0), (out, 2.1, -13)), .02, .6)
    return many(3, one)


@sound("brute_step", kind="step", bus="World", spread=0.09, far=10, **at(-28.5))
def brute_step():
    """A foot as broad as a shield: the ground gives, and what lies on it."""
    return many(6, lambda i: fade(lay(.6, (strike(rate(ref("impactSoft_heavy_00%d.ogg" % (i % 5), -14), (.36, .4, .33, .38, .42, .35)[i]), .2), 0, 0), (lowpass(strike(rate(cre("stomp_01"), (.8, .9, .7, .85, .95, .75)[i]), .2), 500), 0, -4), (grass(i, .55, .14), .004, -5), (strike(rate(ref("footstep_concrete_00%d.ogg" % (i % 5), -18), .45), .07), .002, -9), (rustle(i, .3, 300, 4000, .2), .02, -14)), .0008, .15))


@sound("brute_slam", kind="hit", bus="World", spread=0.05, far=20, **at(-15.5))
def brute_slam():
    """Both fists into the ground: a thump one feels in the feet, turf torn up, stones thrown and falling back."""
    def one(i):
        g = strike(rate(ref("impactSoft_heavy_00%d.ogg" % i, -14), .27), .4); st = strike(rate(ref(RC + "stone_%d.wav" % (1 + i), -20), .4), .3); w = strike(rate(ref("impactWood_heavy_00%d.ogg" % i, -16), .5), .15)
        y = lay(1.7, (g, 0, 0), (lowpass(st, 1600), 0, -3), (w, 0, -8), (strike(grass(i, .5, .3), .3), .005, -8), (pebbles(90 + i, 1.0, 40, lambda u: 1 - u), .16, -15), *[(earth(j, .8), .3 + .13 * j + .03 * i, -13 - j) for j in range(5)]); return fade(norm(np.tanh(norm(y, 0) * 1.7), 0), .0005, .4)
    return many(4, one)


@sound("troll_hit", kind="hit", bus="World", spread=0.06, far=10, **at(-19.5))
def troll_hit():
    """His own blow on such a hide: thick, like a sack of wet sand with a stone in it."""
    return many(6, lambda i: strike(lay(.4, (strike(rate(ref("impactPunch_heavy_00%d.ogg" % (i % 5), -14), (.62, .7, .58, .66, .74, .6)[i]), .13), 0, 0), (strike(lowpass(rate(ref(RC + "stone_%d.wav" % (1 + i % 5), -20), .8), 1800), .06), 0, -8), (earth(i, .7), 0, -4), (squelch(i, .16, 200, 2600), .008, -12)), .3))


def scurry(seed, sec, hard=1.0, feet=4):
    """Nails on rock: it moves in bursts, one limb after another, and stops to listen."""
    g = np.random.default_rng(seed); L = []; t = .02
    while t < sec - .15:
        n = int(g.integers(3, 8)); gap = g.uniform(.05, .085)
        for k in range(n):
            u = t + k * gap + g.uniform(-.008, .008); dB = -g.uniform(0, 7) - (3 if k % feet else 0)
            for q in range(int(g.integers(2, 4))): L.append((claw(g, .005), u + q * g.uniform(.004, .011), dB - 2 * q))        # a hand's nails come down one after another
            if g.random() < .3: x = band(rate(cut("scrape_%d" % g.integers(1, 7)), g.uniform(1.2, 1.7)), 1700, 9000)[:int(.09 * SR)]; L.append((fade(hill(norm(x, 0), .3), .004, .03), u + .01, dB - 9))
            L.append((strike(lowpass(rate(ref("footstep_concrete_00%d.ogg" % g.integers(0, 5), -18), 1.0), 900), .02), u, dB - 9))
        t += n * gap + g.uniform(.12, .5)
    return norm(lay(sec + .1, *L), 0)


@sound("crawl_nails", kind="soft", bus="World", spread=0.05, far=9, **at(-30))
def crawl_nails():
    """What one hears before one sees it: long nails on rock, quick, then still."""
    return many(6, lambda i: fade(far(scurry(40 + i, (1.1, 1.4, .9, 1.6, 1.2, 1.0)[i]), 1.3, -11, 4500, i), .001, .3))


@sound("crawl_click", kind="soft", bus="World", spread=0.05, far=10, **at(-29))
def crawl_click():
    """A throat that clicks: slow, slower, a run of them, like something counting in the dark."""
    def one(i):
        g = np.random.default_rng(i + 7); y = np.zeros(int(1.7 * SR)); t = 0.02; gaps = [(.16, .13, .1, .075, .055, .045, .04, .04, .045, .06, .09, .14), (.05, .045, .04, .04, .045, .05, .06, .075, .1, .14, .2), (.3, .22, .12, .06, .045, .04, .04, .04, .04, .05), (.045, .045, .05, .055, .3, .045, .045, .05, .06, .08)][i % 4]
        k = snap(i)
        for j, d in enumerate(gaps):
            f = 1 + .25 * np.sin(j / len(gaps) * 3) + g.uniform(-.03, .03); p = np.zeros(int(.06 * SR)); q = rate(k, .7 * f); p[:len(q)] = q[:len(p)]
            p = norm(bell(bell(band(p, 380, 6500), 780 * f, 15, .35), 1750 * f, 13, .3), 0) * lin(-abs(g.normal(0, 3))); a = int(t * SR); y[a:a + len(p)] += p[:len(y) - a]; t += d * g.uniform(.94, 1.08)
        w = hill(norm(band(cre("snore_02"), 500, 3500), 0), .5) * lin(-22); y[:len(w)] += w; return fade(far(norm(y, 0), 1.3, -13, 4000, i), .001, .3)
    return many(5, one)


@sound("crawl_breath", kind="soft", bus="World", spread=0.05, far=6, **at(-31.5))
def crawl_breath():
    """Close, wet, through an open mouth: in, a bubble, out over a tongue too long."""
    def one(i):
        a = hill(norm(band(rate(cre(("alien_05", "misc_06", "bug_06", "spit_03")[i]), .42), 350, 5200), 0)[:int(.95 * SR)], .65, 1.4); b = hill(norm(band(rate(cre(("slime_04", "burble_01", "slime_01", "burble_02")[i]), .7), 260, 4500), 0), .4, 1.2); o = hill(norm(band(rate(cre("breath"), .52), 300, 4200), 0)[:int(1.2 * SR)], .25, 1.5)
        return fade(lay(2.5, (rough(a, 27, .5, i), 0, 0), (b, .85, -11), (rough(o, 22, .45, i + 4), 1.1, -2), (squelch(i, .15, 700, 4500), 1.95, -14)), .04, .3)
    return many(4, one)


SHRIEK = (("crawlshriek_1", .42, 1.3), ("crawlshriek_7", .35, 1.35), ("crawlshriek_2", .3, 1.5), ("crawlshriek_6", 1.35, 2.05), ("crawlshriek_5", .45, 1.3))
def shriek(i, r, sec, up=1.0, down=.8):
    n, a, b = SHRIEK[i % 5]; x = clip(n, a, b, r, 250, 7600, 14, .004, .12); y = warp(x, up, down, 1.6); p = clip("squeal_%d" % (1 + i % 5), *loudest("squeal_%d" % (1 + i % 5), min(.9, sec), 1, 400)[0], .72, 300, 7600, 10, .004, .1); s = animal(("scream_01", "scream_02", "monster_19", "scream_01", "monster_16")[i % 5], .9, 300, 14000)
    m = max(len(y), len(p), len(s)); z = lay(m / SR, (y, 0, 0), (rate(y, .749), .004, -6), (p, .01, -8), (s, 0, -5)); air = band(np.random.default_rng(i).standard_normal(len(z)), 5000, 13000) * np.interp(np.arange(len(z)), np.arange(0, len(z), 200), frames(z, .01, 200 / SR)[:len(range(0, len(z), 200))] if len(frames(z, .01, 200 / SR)) >= len(range(0, len(z), 200)) else np.resize(frames(z, .01, 200 / SR), len(range(0, len(z), 200))))
    z = norm(z, 0) + norm(air, 0) * lin(-17); return norm(rough(z, (74, 88, 66, 95, 80)[i % 5], .75, i)[:int(sec * SR)], 0)


@sound("crawl_shriek", kind="hit", bus="World", spread=0.05, far=24, **at(-16.5))
def crawl_shriek():
    """It lets go of the dark: a shriek with nothing before it, three voices in one throat that do not agree, shaking as no beast's does."""
    return many(5, lambda i: fade(far(fade(shriek(i, (1.0, .92, 1.05, .95, 1.02)[i], 1.5, 1.05, .78), .003, .2), 1.6, -10, 4200, i), .001, .5))


@sound("crawl_tell", kind="soft", bus="World", spread=0.05, far=8, **at(-30))
def crawl_tell():
    """Before it springs: a rattle drawn in, the nails take hold."""
    return many(4, lambda i: fade(lay(.46, (rough(breath(i, .4, .9, 600, 7000, .8), 38, .8, i), 0, 0), (scurry(80 + i, .3)[:int(.3 * SR)], .1, -7)), .015, .06))


@sound("crawl_drop", kind="hit", bus="World", spread=0.05, far=12, **at(-22))
def crawl_drop():
    """It lets go of the roof and lands beside him on all four."""
    def one(i):
        g = np.random.default_rng(i); return fade(lay(.7, *[(p, t + .03, d) for p, t, d in flesh(i, -2, .14)], *[(claw(g, .006), .02 + .013 * j, -7 - g.uniform(0, 5)) for j in range(9)], (earth(i, .6, 45), .03, -2), (strike(rate(ref(RC + "stone_%d.wav" % (1 + i), -20), 1.1), .05), .034, -10), (scurry(70 + i, .35), .22, -9)), .0008, .15)
    return many(4, one)


@sound("crawl_hurt", kind="hit", bus="World", spread=0.07, far=14, **at(-22))
def crawl_hurt():
    """Struck: a short yelp of the same voice."""
    return many(5, lambda i: fade(shriek(i + 1, 1.2, .45, 1.1, .8), .003, .18))


@sound("crawl_die", kind="long", bus="World", spread=0.04, far=16, **at(-21))
def crawl_die():
    """The shriek breaks, runs down, and ends in the clicking, slower and slower."""
    def one(i):
        x = shriek(i, .85, 1.5, 1.0, .5); g = np.random.default_rng(90 + i); k = snap(i); C = []; t = 1.2
        for j in range(9): C.append((norm(bell(bell(band(np.pad(rate(k, .6), (0, 2500)), 300, 5000), 640, 15, .35), 1500, 12, .3), 0), t, -12 - j)); t += .06 + .028 * j
        o = hill(norm(band(rate(cre("breath"), .4), 250, 3500), 0)[:int(1.4 * SR)], .15, 1.4); return fade(far(lay(3.0, (fade(x, .003, .5), 0, 0), *C, (rough(o, 20, .6, i), 1.25, -15)), 1.2, -13, 3800, i), .001, .5)
    return many(3, one)


# ---- the lean one: clever, close to the ear, never loud
@sound("lean_whisper", kind="soft", bus="World", spread=0.04, far=6, **at(-32))
def lean_whisper():
    """Whispering that is nearly words: real whispers laid backwards over each other, so that nothing in it can be understood."""
    def one(i):
        n = "leanwhisper_%d" % (1, 2, 4, 6, 8, 7)[i]; a, b = loudest(n, 2.0, 1, 500, .3)[0]; x = hush(band(_raw(GEN + n + ".wav"), 500, 7600), 14)[int(a * SR):int(b * SR)][::-1]; m = "leanwhisper_%d" % (5, 7, 8, 3, 1, 2)[i]; c, d = loudest(m, 1.6, 1, 500, .3)[0]; y = hush(band(_raw(GEN + m + ".wav"), 700, 7600), 14)[int(c * SR):int(d * SR)][::-1]
        s = band(np.random.default_rng(i).standard_normal(int(2.2 * SR)), 5000, 12000); q = lay(2.3, (norm(fade(x, .05, .2), 0), 0, 0), (norm(rate(fade(y, .1, .2), 1.18), 0), .35, -5)); e = np.interp(np.arange(len(q)), np.arange(len(frames(q, .012, .004))) * .004 * SR, frames(q, .012, .004)); return fade(q + norm(np.resize(s, len(q)) * e ** 1.5, 0) * lin(-13), .04, .3)
    return many(6, one)


@sound("lean_chuckle", kind="soft", bus="World", spread=0.05, far=9, **at(-28))
def lean_chuckle():
    """It is amused: a dry little laugh behind the teeth, somewhere in the dark."""
    A = (("leanchuckle_3", .35, 1.9, .84), ("leanchuckle_5", .5, 2.0, .9), ("leanchuckle_7", .4, 1.8, .82), ("leanchuckle_2", .4, 1.6, .86), ("leanchuckle_8", .4, 1.7, .88))
    def one(i):
        n, a, b, r = A[i]; x = clip(n, a, b, r, 180, 7600, 14, .02, .3); w = highpass(x, 900) * band(np.random.default_rng(i).standard_normal(len(x)), 900, 9000); return fade(far(lay(len(x) / SR, (bell(highpass(x, 260), 1500, 5, .8), 0, -2), (norm(w, 0), 0, -7)), 1.2, -12, 3800, i), .01, .4)
    return many(5, one)


@sound("lean_fingers", kind="soft", bus="World", spread=0.04, far=6, **at(-32.5))
def lean_fingers():
    """Long fingers on stone: they drum, one after the other, and draw their nails along it."""
    def one(i):
        g = np.random.default_rng(30 + i); L = []
        for k in range(2 + i % 2):
            for j in range(4): u = .05 + .42 * k + j * (.062 + .012 * g.random()); L += [(claw(g, .004), u, -j * .8 - 2 * g.random()), (strike(rate(cut("clack_%d" % (1 + j % 2)), 1.9 + .15 * j), .008), u, -7)]
        s = band(rate(cut("scrape_%d" % (1 + (i * 2) % 6)), .8), 1500, 9000)[:int(.7 * SR)]; L.append((fade(hill(norm(s, 0), .4), .05, .2), .5 + .42 * (1 + i % 2), -8)); return fade(far(lay(2.0, *L), 1.0, -13, 4200, i), .001, .25)
    return many(4, one)


@sound("lean_step", kind="step", bus="World", spread=0.08, far=6, **at(-38))
def lean_step():
    """Bare narrow feet, set down with care."""
    return many(5, lambda i: fade(lay(.3, (strike(lowpass(rate(ref("footstep_concrete_00%d.ogg" % i, -18), .85), 1500), .035), 0, 0), (squelch(i, .1, 300, 2400), .004, -9), (claw(np.random.default_rng(i), .003), .05, -12)), .001, .08))


@sound("lean_snuff", kind="soft", bus="World", spread=0.04, far=8, **at(-27))
def lean_snuff():
    """It puts out his torch: a breath, the flame flutters and dies, the pitch hisses."""
    def one(i):
        f = norm(band(_raw(RC + "flame_1.wav"), 90, 3500), 0)[int(.4 * i * SR):][:int(.5 * SR)]; h = norm(highpass(_raw(RC + "hiss_1.wav"), 2200), 0)[int(.35 * i * SR):][:int(1.4 * SR)]
        return fade(lay(1.9, (breath(i, .34, 1.0, 350, 6500, .4), 0, 0), (f * np.linspace(1, 0, len(f)) ** 2 * (.5 + .5 * np.sin(np.arange(len(f)) / SR * 110)), .1, -5), (h * np.exp(-np.arange(len(h)) / SR / .4), .4, -9)), .01, .4)
    return many(3, one)


@sound("lean_tell", kind="soft", bus="World", spread=0.05, far=6, **at(-33))
def lean_tell():
    """A breath through its teeth, no more."""
    return many(4, lambda i: fade(lay(.3, (breath(i, .26, 1.35, 1500, 9000, .7), 0, 0), (claw(np.random.default_rng(i), .004), .05, -9), (claw(np.random.default_rng(i + 9), .004), .11, -11)), .01, .05))


@sound("lean_hurt", kind="hit", bus="World", spread=0.06, far=10, **at(-24))
def lean_hurt():
    """Struck: a thin hiss of a cry, offended."""
    return many(4, lambda i: fade(lay(.6, (rough(animal(("hurt_02", "hurt_03", "hurt_02", "misc_08")[i], (.72, .78, .8, .8)[i], 200, 9000), 55, .4, i), 0, 0), (breath(i, .4, 1.1, 1200, 9000, .15), .01, -7)), .003, .2))


@sound("lean_die", kind="long", bus="World", spread=0.03, far=12, **at(-24))
def lean_die():
    """It laughs once more, and the laugh runs out of air."""
    def one(i):
        x = warp(clip("leanchuckle_%d" % (3, 6)[i], .3, 1.9, 1.0, 180, 7600, 14, .02, .4), 1.0, .5, .8); h = rough(animal("hurt_02", .6, 200, 8000), 40, .5, i); o = hill(norm(band(rate(cre("breath"), .5), 500, 6000), 0)[:int(1.2 * SR)], .1, 1.4); return fade(lay(3.4, (h, 0, 0), (highpass(x, 250), .5, -5), (o, 2.0, -11)), .003, .6)
    return many(2, one)


# ---- the rime-thurs: a man's shape as high as a mast, more glacier than flesh
def ice_run(i, sec, how, near=40, far_=260):
    """The ice in it gives as it moves: cracks through a thick sheet, each a falling tone."""
    r = np.random.default_rng(200 + i); y = np.zeros(int((sec + .6) * SR))
    for t in np.sort(r.random(how)) * sec: q = norm(band(through_ice(rate(snap(int(r.integers(0, 4))), r.uniform(.25, .6)), r.uniform(near, far_), .7), 90, 8000), 0) * lin(-r.uniform(0, 13)); a = int(t * SR); q = q[:len(y) - a]; y[a:a + len(q)] += q
    return norm(y, 0)
def slab(i, r=.4): return strike(rate(ref(RC + "stone_%d.wav" % (1 + i % 5), -20), r), .5)


@sound("thurs_ice", kind="hit", bus="World", spread=0.06, far=24, **at(-25))
def thurs_ice():
    """It moves, and the ice on it cracks."""
    return many(5, lambda i: fade(far(lay(1.3, (ice_run(i, .8, 7), 0, 0), (strike(grit(i, .4, 400, 7000), .3), .05, -12)), 1.6, -11, 3500, i), .001, .4))


@sound("thurs_groan", kind="long", bus="World", spread=0.03, far=45, **at(-21.5))
def thurs_groan():
    """A groan like a glacier's: so deep that it is felt before it is heard, slowly bending, with cracks running through it."""
    def one(i):
        a = warp(clip("cowlow_%d" % (1 + i), .4, 2.1, .36, 40, 3500, 8, .1, .3), 1.0, .7, 1.0); b = warp(clip("whale_%d" % (5, 1, 2)[i % 3], *loudest("whale_%d" % (5, 1, 2)[i % 3], 1.6, 1, 60)[0], .5, 40, 2500, 8, .1, .3), .9, .7); n = max(len(a), len(b)) / SR
        x = fat(lay(n, (under(a, .5, 0), 0, 0), (b, .3, -5)), 3, 900); return fade(valley(lay(n + .4, (hill(rough(x, 17, .4, i), .4, 1.2), 0, 0), (ice_run(20 + i, n - .4, 9), .3, -11)), 2.8, -8, 45, 1500, i), .1, 1.4)
    return many(4, one)


@sound("thurs_roar", kind="long", bus="World", spread=0.03, far=50, **at(-16.5))
def thurs_roar():
    """Its roar: wind, ice and a throat like a gorge."""
    def one(i):
        n, a, b = ROAR[(2, 1, 3)[i]]; x = clip(n, a, b, .46); c = clip("cowlow_%d" % (3 + i), .45, 2.0, .42, 45, 4000); g = norm(highpass(_raw(S + "weather/ref/cut/gust_%d.wav" % (1 + i)), 150), 0)[:int(3.2 * SR)]; n = max(len(x), len(c)) / SR
        y = chest(rough(fat(lay(n, (under(x, .5, -1), 0, 0), (fat(c, 4, 1500), .02, -4)), 2.4, 3800), 22, .5, i), 110, 6); return fade(valley(lay(n + .6, (y, .05, 0), (hill(g, .4), 0, -13), (ice_run(40 + i, 1.8, 14), .1, -9)), 3.2, -8, 50, 1900, i), .03, 1.4)
    return many(3, one)


@sound("thurs_step", kind="hit", bus="World", spread=0.06, far=40, **at(-20.5))
def thurs_step():
    """A step of hers or his: snow packed to ice under it, the ground ringing like a door."""
    def one(i): return fade(valley(lay(1.6, (strike(rate(ref("impactSoft_heavy_00%d.ogg" % (i % 5), -14), .2), .5), 0, 0), (lowpass(slab(i, .3), 700), .004, -4), (grit(i, .55, 250, 6000, .01), 0, -7), (grit(i + 3, .4, 200, 4000), .09, -10), (ice_run(60 + i, .5, 3, 30, 120), .03, -15)), 2.0, -11, 40, 1100, i), .001, .5)
    return many(5, one)


@sound("thurs_far", kind="long", bus="World", spread=0.05, far=300, **at(-28))
def thurs_far():
    """The same step a kilometre off: one low knock in the snow, and the hills give it back."""
    return many(4, lambda i: fade(valley(lowpass(lay(1.4, (strike(rate(ref("impactSoft_heavy_00%d.ogg" % i, -14), .24), .5), 0, 0), (slab(i, .28), .01, -3)), 260), 4.0, -4, 40, 300, i), .01, 2.0))


@sound("thurs_tell", kind="soft", bus="World", spread=0.04, far=20, **at(-28))
def thurs_tell():
    """It lifts its arm: ice creaks at the shoulder, air is drawn in."""
    return many(3, lambda i: fade(lay(1.0, (breath(i, .85, .4, 120, 2200, .75), 0, 0), (ice_run(70 + i, .7, 6), .05, -5), (hill(norm(lowpass(grind(i, .8, .6), 700), 0), .7), .05, -6)), .05, .12))


@sound("thurs_slam", kind="hit", bus="World", spread=0.04, far=60, **at(-13.5))
def thurs_slam():
    """Its blow: the ground jumps, the crust breaks for thirty metres round, blocks of snow and ice come down."""
    def one(i):
        g = strike(rate(ref("impactSoft_heavy_00%d.ogg" % i, -14), .18), .7); y = lay(2.8, (g, 0, 0), (lowpass(slab(i, .3), 1200), 0, -2), (strike(highpass(cut("crack_%d" % (1 + i % 3)), 300), .15), 0, -6), (ice_run(80 + i, 1.4, 22, 20, 200), .02, -5), *[(strike(rate(grit(i + j, .4, 200, 6000), .7), .25), .25 + .17 * j, -8 - j) for j in range(7)], *[(earth(j, .5, 40), .4 + .21 * j, -8 - j) for j in range(5)])
        return fade(valley(norm(np.tanh(norm(y, 0) * 1.7), 0), 2.6, -10, 40, 1300, i), .0006, .8)
    return many(4, one)


@sound("thurs_hurt", kind="hit", bus="World", spread=0.05, far=35, **at(-19.5))
def thurs_hurt():
    """Struck: ice splits off it, a grunt from far down."""
    return many(4, lambda i: fade(lay(1.4, (chest(fat(under(clip(*(("trollhurt_2", .05, .9, .5), ("trollhurt_4", .2, 1.0, .48), ("trollhurt_7", .02, .8, .5), ("trollhurt_6", .3, 1.0, .52))[i], 90, 5000, 10, .01, .25), .5, -2), 2.4, 2800), 110, 5), .02, 0), (ice_run(100 + i, .4, 7, 15, 90), 0, -3), (strike(highpass(cut("crack_%d" % (1 + i % 3)), 500), .06), 0, -8)), .002, .4))


@sound("thurs_die", kind="long", bus="World", spread=0.0, far=60, **at(-16.5))
def thurs_die():
    """It goes down as a cliff of ice does: the groan sinks, the ice lets go everywhere, and the fall comes a long time after."""
    def one(i):
        x = warp(clip("cowlow_%d" % (2 + i), .4, 2.1, .4, 40, 3500, 8, .05, .3), 1.0, .45, .8); y = fat(under(x, .5, 0), 3, 1200); T = 3.3
        return fade(valley(lay(7.5, (rough(y, 15, .4, i), 0, -2), (ice_run(120 + i, 3.4, 40, 20, 240), .1, -6), (strike(rate(ref("impactSoft_heavy_00%d.ogg" % i, -14), .15), 1.0), T, 0), (slab(i, .24), T, -2), (roll_(3114, 3.6, 3.6, .1, 2.5), T + .05, -8), *[(slab(i + j, .4 + .06 * j), T + .3 + .24 * j, -7 - j) for j in range(7)], (ice_run(130 + i, 1.6, 26, 15, 120), T, -8)), 3.4, -9, 40, 1400, i), .02, 1.8)
    return many(2, one)


# ---- the very old one, and the tussar
@sound("old_step", kind="long", bus="World", spread=0.05, far=220, **at(-24))
def old_step():
    """A step like thunder beyond the hills: one does not hear where it comes from, only that something was set down."""
    def one(i): return fade(valley(lay(4.0, (lowpass(strike(rate(ref("impactSoft_heavy_00%d.ogg" % i, -14), .13), 1.4), 240), 0, 0), (lowpass(roll_((3180, 3179, 3181, 3183)[i], (0, .5, 6, 2)[i], 3.6, .05, 2.4), 330), .05, -3)), 4.6, -5, 35, 260, i), .03, 2.4)
    return many(4, one)


@sound("old_note", kind="long", bus="World", spread=0.0, far=400, **at(-23))
def old_note():
    """One deep note, held as long as a hill would hold it: a throat, a horn and the wind in a gorge at once."""
    def one(i):
        f = (36.7, 32.7)[i]; n = int(9.5 * SR); t = np.arange(n) / SR; r = np.random.default_rng(i); w = np.cumsum(np.interp(t, np.arange(0, 11, .35), 1 + r.normal(0, .004, 32))) / SR; y = np.zeros(n)
        for h in range(1, 15): a = np.interp(t, np.arange(0, 11, .5), np.maximum(.1, 1 + r.normal(0, .35, 22))); y += np.sin(2 * np.pi * f * h * w + r.random() * 6) * a * lin((-7, -1, 0, -3, -5, -8, -9, -12, -14, -15, -18, -20, -22, -24)[h - 1])
        z = warp(clip("cowlow_%d" % (4 - i), .5, 2.0, .3, 40, 1500, 8, .3, .5), .75, .7); z = np.pad(z, (0, max(0, n - len(z))))[:n]; g = norm(band(np.resize(_raw(S + "weather/ref/cut/gust_2.wav"), n), 120, 900), 0)
        x = lay(9.5, (norm(y, 0), 0, 0), (z, .8, -9), (g, 0, -17)); return fade(valley(norm(hill(np.tanh(norm(x, 0) * 1.6), .3, 1.2), 0), 4.2, -7, 32, 600, i), .4, 3.0)
    return many(2, one)


def hum(tune, seed, body=(260, 1100), breathy=-26, beat=.62):
    """Somebody hums to himself with his mouth shut: a throat's pulses with every small unsteadiness left in, through a closed mouth. `tune`: [(Hz, beats)], 0 = a breath."""
    r = np.random.default_rng(seed); F, A = [], []
    for f, b in tune:
        n = int(b * beat * SR * r.uniform(.96, 1.05)); F.append(np.full(n, float(f))); e = np.ones(n); w = int(.06 * SR); e[:w] = np.linspace(.35, 1, w); e[-w:] = np.linspace(1, .35, w); A.append(e * (0 if f == 0 else 1) * np.linspace(1, .8, n))
    for j in range(len(tune)):
        if tune[j][0] and (j + 1 == len(tune) or not tune[j + 1][0]): m = min(len(A[j]) - 1, int(.5 * SR)); A[j][-m:] *= np.linspace(1, 0, m) ** 1.3
    F, A = np.concatenate(F), np.concatenate(A); g = np.where(F > 0, F, np.nan); ok = np.flatnonzero(~np.isnan(g)); g = np.interp(np.arange(len(g)), ok, g[ok]); k = np.hanning(int(.13 * SR)); k /= k.sum()
    pad = len(k); g = np.exp(np.convolve(np.pad(np.log(g), pad, "edge"), k, "same")[pad:-pad]); A = np.convolve(np.pad(A, pad), k[::2] / k[::2].sum(), "same")[pad:-pad]; t = np.arange(len(g)) / SR
    slow = np.interp(t, np.arange(0, t[-1] + 1, .12), r.normal(0, 1, int((t[-1] + 1) / .12) + 1)[:len(np.arange(0, t[-1] + 1, .12))]); g = g * 2 ** ((slow * 9 + 12 * np.sin(2 * np.pi * 5.1 * t + np.sin(t)) * np.clip(A, 0, 1)) / 1200); p = np.cumsum(g) / SR
    y = sum(np.sin(2 * np.pi * h * p + h) / h ** 1.1 for h in range(1, 22)); y = y * (1 + .08 * slow); y = bell(bell(lowpass(y, 700, 1), body[0], 8, .8), body[1], 7, .6); y = norm(y, 0) + norm(band(r.standard_normal(len(y)), 500, 3500), 0) * lin(breathy); return norm(y * A, 0)
def tones(s, base): return [(0 if q[0] == "-" else base * 2 ** (int(q.split(":")[0]) / 12), float(q.split(":")[1])) for q in s.split()]


@sound("tussar_hum", kind="long", bus="World", spread=0.02, far=6, **at(-31))
def tussar_hum():
    """The father of the house hums at his work: an old slow step tune, a phrase at a time, sometimes only the end of it."""
    T = ("0:1 3:1 5:1 7:2 5:1 3:1 5:1 0:3 -:1 0:1 3:1 5:1 3:1 2:1 0:1 -2:2 0:3", "7:2 8:1 7:1 5:1 3:1 5:3 -:1 3:1 5:1 3:1 2:1 -2:1 0:4", "0:1 0:1 7:2 5:1 3:1 2:1 3:3 -:1 5:1 3:1 2:1 0:1 0:3", "12:1 10:1 8:1 7:2 5:1 7:1 3:3 -:1 5:1 3:1 2:1 0:4")
    return many(4, lambda i: fade(far(hum(tones(T[i], (98, 92.5, 87.3, 98)[i]), i, (240, 950)), .7, -14, 2500, i), .05, .5))


def nonsense(n, a, b, seed, r=1.0, least=.09):
    """A made voice cut into its syllables and set in another order: the tune of talk is left, no word is."""
    x = hush(band(_raw(GEN + n + ".wav"), 90, 7600), 14)[int(a * SR):int(b * SR)]; e = frames(x, .03, .005); g = np.random.default_rng(seed); cuts = [0]
    for i in range(3, len(e) - 3):
        if e[i] == e[max(0, i - 8):i + 9].min() and i * .005 - cuts[-1] > least: cuts.append(i * .005)
    cuts.append(len(x) / SR); P = [x[int(p * SR):int(q * SR)] for p, q in zip(cuts[:-1], cuts[1:]) if q - p > .05]; o = g.permutation(len(P)); y = [np.zeros(1)]
    for k in o: y.append(fade(P[k], .015, .03))
    return norm(rate(np.concatenate(y), r), 0)


@sound("tussar_mumble", kind="soft", bus="World", spread=0.03, far=5, **at(-31))
def tussar_mumble():
    """He mutters into his beard, content; it is no language."""
    A = (("mumble_1", .75, 2.0, .8), ("mumble_3", .9, 2.8, .82), ("mumble_5", .9, 4.0, .85), ("mumble_8", 1.3, 3.0, .8), ("mumble_4", 1.0, 3.7, .84), ("mumble_7", .8, 2.9, .82))
    return many(6, lambda i: fade(lowpass(chest(nonsense(*A[i][:3], i, A[i][3]), 160, 4), 1500), .02, .15))


@sound("tussar_mother", kind="soft", bus="World", spread=0.03, far=5, **at(-31))
def tussar_mother():
    """The mother: a warm word or two that is none, or a line of a lullaby."""
    T = ("0:1 3:1 7:2 5:1 3:1 5:2 -:1 3:1 2:1 0:3", "7:1 5:1 3:2 5:1 2:1 0:3")
    return [fade(lowpass(nonsense("mumblewoman_%d" % n, 0, s, n, .86, .07), 2200), .02, .1) for n, s in ((4, 1.0), (2, .76), (5, .8))] + [fade(far(hum(tones(T[i], (196, 185)[i]), 20 + i, (300, 1300), -28, .56), .7, -14, 2800, i), .05, .4) for i in range(2)]


@sound("tussar_young", kind="soft", bus="World", spread=0.07, far=6, **at(-30))
def tussar_young():
    """The young one: curious little sounds with a question in them."""
    return many(6, lambda i: fade(lowpass(animal("cute_0%d" % (3, 1, 8, 5, 9, 2)[i], (.74, .7, .76, .72, .78, .7)[i], 120, 6000), 3500), .02, .1))


@sound("tussar_old", kind="soft", bus="World", spread=0.03, far=5, **at(-31))
def tussar_old():
    """The old one by the fire: slow, half a snore, half a story."""
    A = (("mumble_3", .9, 2.8, .66), ("mumble_8", 1.3, 3.0, .64), ("mumble_1", .75, 2.0, .62))
    return many(3, lambda i: fade(lay(4.0, (lowpass(chest(rough(nonsense(*A[i][:3], 10 + i, A[i][3]), 26, .3, i), 140, 5), 1200), .7, 0), (hill(norm(band(rate(cre("snore"), .5), 90, 1500), 0), .5), 0, -9)), .03, .3))


@sound("tussar_laugh", kind="soft", bus="World", spread=0.05, far=8, **at(-28))
def tussar_laugh():
    """A kind, slow laugh from the belly."""
    A = (("leanchuckle_4", .1, 1.15, .62), ("leanchuckle_7", .4, 1.5, .56), ("leanchuckle_2", .4, 1.4, .58))
    return many(3, lambda i: fade(lowpass(chest(under(clip(*A[i], 100, 6000, 14), .5, -9), 180, 6), 1700), .02, .25))


@sound("tussar_step", kind="step", bus="World", spread=0.08, far=5, **at(-35))
def tussar_step():
    """Big soft feet on a floor of earth."""
    return many(5, lambda i: fade(lay(.35, (strike(rate(ref("impactSoft_heavy_00%d.ogg" % i, -14), .6), .07), 0, 0), (strike(grass(i, .7, .1), .06), .01, -12)), .001, .1))


@sound("to_stone", kind="long", bus="World", spread=0.03, far=16, **at(-22.5))
def to_stone():
    """The sun finds it: skin stiffens with a creak that climbs, cracks run through it, tighter and tighter, one last knock; a few grains fall, and there is a stone."""
    def one(i):
        g = np.random.default_rng(i); S_ = 2.15; k = grind(i, S_, .55, 60, 3500); k = warp(k, .7, 1.5, 1.4); k = k * np.linspace(.2, 1, len(k)) ** 1.5; n = len(k) / SR; tree = norm(highpass(rate(_raw(GEN + "treecreak_%d.wav" % (1 + i))[:int(2.0 * SR)], .8), 200), 0); L = [(k, 0, -3), (hill(tree[:int(n * SR)], .8), 0, -8)]; t = .15; d = .3
        while t < n - .03: L.append((strike(rate(cut("crack_small_%d" % (1 + int(g.integers(0, 2)))) if g.random() < .5 else snap(int(g.integers(0, 4))), .5 + .5 * t / n), .02), t, -13 + 9 * t / n - g.uniform(0, 4))); t += d; d = max(.02, d * .87)
        return fade(lay(n + 1.0, *L, (strike(rate(ref(RC + "stone_%d.wav" % (1 + i), -20), .5), .22), n, 0), (earth(i, .5, 40), n, -2), (strike(highpass(cut("crack_%d" % (1 + i % 3)), 700), .03), n, -6), (pebbles(150 + i, .7, 14, lambda u: 1 - u), n + .15, -13)), .05, .3)
    return many(4, one)


if __name__ == "__main__":
    make(sys.argv[1:] or [n for n in RECIPES if RECIPES[n].__module__ == "__main__"])

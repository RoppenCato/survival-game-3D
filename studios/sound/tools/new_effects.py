"""Makes the new effects: game/sounds/new/*.mp3, *.ogg and the "sounds" part of its index.json.
   Plain recordings, cut at their first sound, laid in at most a few layers (what Robin picked nine times of nine in the 2D game),
   all from the CC0 recordings the 2D game's studio gathered, and a few animals from soundbox (studios/sound/soundbox.md).
     python new_effects.py             all
     python new_effects.py chop hit    only these
   Every take of a sound is made equally loud to the ear, and the index's gain puts the new one as loud as the old one it replaces.
   compare.py then measures old against new; a new one that comes out worse is left out (compared.json)."""
import json, os, sys, glob, zlib
from functools import lru_cache
from lab import *

S = SG + "/sfx/"
W = S + "world/ref/wood_chopping/files/wood stuff wav/"
D = S + "world/ref/rubberduck/files/"
K = S + "world/ref/kenney/"
F = S + "flesh/ref/cut/"
GEN = os.path.join(WORK, "gen") + "/"
OUT = os.path.join(GAME, "new")
RECIPES, ABOUT = {}, {}
R = np.random.default_rng(7)


@lru_cache(None)
def _raw(path): return read(path)


def find(name):
    """A file by its path, or by its name under Kenney's folders."""
    if os.path.exists(name): return name
    g = glob.glob(K + "**/" + name, recursive=True)
    if not g: raise FileNotFoundError(name)
    return g[0]


def ref(path, under=-34):
    """A recording from its first real sound, full."""
    return norm(fade(trim(_raw(find(path)), under, 0.002, 0.03), 0.001, 0.005), 0)


def piece(path, t0, t1, a=0.004, b=0.04): return norm(fade(_raw(find(path))[int(t0 * SR):int(t1 * SR)], a, b), 0)


def events(path, up=-26, gap=0.12, least=0.04, lo=0):
    """The separate sounds in a long recording: [(start, end, how loud)], in seconds. `lo`: the low end left out when looking."""
    x = _raw(find(path))
    if lo: x = highpass(x, lo)
    e = frames(x, 0.006, 0.002)
    on = e > np.percentile(e, 99.7) * lin(up)
    L, i = [], 0
    while i < len(on):
        if not on[i]: i += 1; continue
        j = i; quiet = 0
        while j < len(on) and quiet < gap / 0.002:
            quiet = 0 if on[j] else quiet + 1
            j += 1
        end = j - quiet
        if (end - i) * 0.002 >= least: L.append((i * 0.002, end * 0.002 + 0.006, float(db(e[i:end + 1].max()))))
        i = j + 1
    return L


def strike(x, tail, hold=0.0):
    """A blow's end: held, then let go over `tail` seconds."""
    n = len(x); t = np.arange(n) / SR
    return fade(x * np.exp(-np.maximum(0, t - hold - 0.012) / tail * 1.15), 0.0006, 0.02)


def swell(sec, up=0.35, curve=2.0):
    """A hill: how a rustle or a stroke comes and goes."""
    t = np.linspace(0, 1, int(sec * SR))
    return np.where(t < up, np.sin(np.minimum(t / up, 1) * np.pi / 2) ** curve, np.maximum(0, np.cos(np.maximum(0, t - up) / (1 - up) * np.pi / 2)) ** curve)


def limit(x, down, sr=SR):
    """The top taken down by `down` dB at most: the gain dips 0.4 ms before a peak and comes back over 25 ms, so a blow keeps its edge and gains body."""
    top = np.abs(x).max() * lin(-down); need = np.minimum(1, top / np.maximum(np.abs(x), 1e-9))
    w = int(0.0004 * sr); k = len(need)
    ahead = need.copy()
    for j in range(1, w + 1): ahead[:-j] = np.minimum(ahead[:-j], need[j:])
    g = np.empty(k); a = np.exp(-1 / (0.025 * sr)); v = 1.0
    for i, q in enumerate(ahead.tolist()):
        v = q if q < v else 1 - (1 - v) * a
        g[i] = v
    g = np.convolve(np.pad(g, (w, 0), "edge"), np.ones(w + 1) / (w + 1), "valid")
    y = x * g; m = np.abs(y).max()
    return y * min(1, top / m)


def many(n, make): return [make(i) for i in range(n)]
def turn(L, i): return L[i % len(L)]


def sound(name, like=None, up=0.0, kind="blow", **more):
    """like: the old sound whose loudness it takes (its own name by itself); up: that many dB over it."""
    def put(f):
        RECIPES[name] = f
        ABOUT[name] = dict(like=like or name, up=up, kind=kind, more=more, doc=(f.__doc__ or "").strip())
        return f
    return put


# ================================================================ wood and gathering

@sound("chop", kind="blow")
def chop():
    """The trunk's own knock (eight recorded chops of an axe into a tree), a dry crack from a log on top, chips a moment after."""
    B = ["tree_chop_ax_0%d.wav" % i for i in (1, 6, 3, 8, 4, 2, 5)]
    C = ["ax_hit_log_0%d.wav" % i for i in (1, 3, 6, 2, 5, 4)]
    E = ["ax_cut_branch_05.wav", "ax_split_log_03.wav", "ax_cut_branch_04.wav", "ax_cut_branch_07.wav"]
    def one(i):
        body = strike(highpass(ref(W + turn(B, i), -20), 95), 0.24, 0.05)
        crack = highpass(ref(W + turn(C, i), -20), 700)
        chips = highpass(ref(W + turn(E, i), -20), 1800)[:int(0.16 * SR)]
        return lay(0.46, (body, 0, -1), (norm(crack, 0), 0, -2.5), (fade(chips, 0.003, 0.08), 0.045 + 0.012 * (i % 3), -17))
    return many(7, one)


@sound("creaktree", like="creak", up=2, kind="long")
def creaktree():
    """A real tree creaking, and a trunk's fibres letting go in it."""
    T = _raw(S + "world/ref/tree_creak/tree_creak.flac")
    e = events(S + "world/ref/tree_creak/tree_creak.flac", -20, 0.25, 0.25, 300)
    def one(i):
        a, b, _ = turn(e, i)
        b = min(b + 0.1, a + 1.9)
        x = norm(fade(highpass(rate(T[int(a * SR):int(b * SR)], (0.8, 0.72, 0.88, 0.66)[i % 4]), 160), 0.03, 0.15), 0)
        k = highpass(ref(D + "wood_cracking_0%d.ogg" % (1 + i % 4)), 900)
        n = len(x) / SR
        return lay(n + 0.1, (x, 0, 0), (lowpass(k, 5000), n * 0.55, -13), (rate(k, 1.2), n * 0.8, -16))
    return many(4, one)


@sound("fall", kind="long")
def fall():
    """The whole fall: the last fibres crack, she leans with a groan, the crown rushes down through its neighbours, the ground takes her."""
    fell = _raw(W + "tree_felling_01.wav")
    rush = [_raw(W + "tree_shaking_branches_0%d.wav" % i) for i in (1, 2)]
    creak = _raw(S + "world/ref/tree_creak/tree_creak.flac")
    C = ["crack02.mp3.flac", "crack06.mp3.flac", "crack04.mp3.flac", "crack08.mp3.flac"]
    def one(i):
        k = highpass(ref(W + "large_branch_cracking.wav"), 200)
        c = highpass(ref(glob.glob(S + "flesh/ref/oga_wood_cracks/**/" + C[i], recursive=True)[0]), 250)
        g = norm(rate(creak, (0.7, 0.62, 0.78, 0.66)[i])[:int(1.8 * SR)], 0)
        r = norm(highpass(rush[i % 2], 250), 0)
        r = r[:int(3.2 * SR)]; r = r * swell(len(r) / SR, 0.75, 1.5)[:len(r)]
        f = norm(fell[int((0.0, 0.5, 0.25, 0.7)[i] * SR):], 0)
        return fade(lay(5.4, (rate(k, (1, 0.85, 1.12, 0.94)[i]), 0, -3), (c, 0.35, (-9, -3, -5, -4)[i]), (fade(g, 0.05, 0.4), 0.15, (-10, -5, -7, -3)[i]), (rate(r, (1, 0.85, 1.15, 0.95)[i]), 0.9, (-8, -2, -4, -3)[i]), (fade(f, 0.25, 0.3), 0.5, (-1, -9, -7, -11)[i])), 0.001, 0.4)
    return many(4, one)


@sound("crash", like="fall", up=1, kind="heavy")
def crash():
    """A trunk's weight on the ground: big timber coming down, branches breaking under it, leaves settling."""
    def one(i):
        P = glob.glob(S + "flesh/ref/oga_wood_cracks/**/impactwood%02d.mp3.flac" % (8, 12, 10, 11)[i], recursive=True)[0]
        L = glob.glob(S + "flesh/ref/oga_wood_cracks/**/impactwood%02d.mp3.flac" % (6, 4, 5, 2)[i], recursive=True)[0]
        top = strike(ref(P, -20), 0.9, 0.15); low = strike(lowpass(ref(L, -18), 260), 0.7, 0.1)
        leaf = _raw(W + "tree_shaking_branches_0%d.wav" % (1 + i % 2)); a = int((1.0, 2.2, 3.0, 3.6)[i] * SR); leaf = norm(highpass(leaf[a:a + int(1.5 * SR)], 700), 0)
        leaf = leaf * swell(len(leaf) / SR, 0.08, 1.4)[:len(leaf)]
        thud = ref(S + "runes/ref/bsb_thunder_falls/bsb_245%d.flac" % (3, 5, 3, 5)[i], -14)
        return fade(lay(1.9, (top, 0, -3), (low, 0, -3), (strike(lowpass(thud, 900), 0.4), 0.004, -5), (leaf, 0.03, -10)), 0.0005, 0.3)
    return many(4, one)


@sound("thud", kind="blow")
def thud():
    """A log dropped: a dull wooden body on turf."""
    H = ["wood_hit_07.ogg", "wood_misc_08.ogg", "wood_hammer_01.ogg", "wood_hit_08.ogg", "wood_misc_06.ogg"]
    def one(i):
        b = strike(highpass(ref(D + H[i], -18), 90), 0.16, 0.02)
        g = strike(ref("footstep_grass_00%d.ogg" % i), 0.12)
        return lay(0.34, (rate(b, (0.8, 0.85, 0.75, 0.9, 0.8)[i]), 0, 0), (g, 0.002, -6))
    return many(5, one)


@sound("break", kind="blow")
def brk():
    """Wood giving way: a crack, the split running, a splinter or two."""
    A = ["wood_breaking_01.ogg", "wood_falling_03.ogg", "wood_slam_02.ogg", "wood_misc_09.ogg"]
    B = ["ax_split_log_04.wav", "ax_split_log_05.wav", "ax_split_log_02.wav", "ax_split_log_06.wav"]
    return many(4, lambda i: fade(lay(0.62, (strike(highpass(ref(W + B[i], -22), 120), 0.4, 0.05), 0, 0), (strike(highpass(ref(D + A[i], -18), 140), 0.25), 0.003, -5)), 0.0005, 0.15))


@sound("rock", kind="blow")
def rock():
    """A pick on stone: iron's short bite, the stone's clack, grit falling."""
    e = sorted(events(S + "runes/ref/bsb_stone/bsb_1022.flac", -24, 0.1), key=lambda q: -q[2])[:12]
    def one(i):
        a, b, _ = e[(i * 5) % len(e)]
        st = piece(S + "runes/ref/bsb_stone/bsb_1022.flac", a, min(b, a + 0.35), 0.0005, 0.08); st = ref_onset(st)
        m = strike(highpass(ref("impactMetal_light_00%d.ogg" % i), 1500), 0.05)
        k = strike(highpass(ref("impactMining_00%d.ogg" % (i % 3)), 130), 0.09)
        a2, b2, _ = e[(i * 5 + 3) % len(e)]
        g = highpass(piece(S + "runes/ref/bsb_stone/bsb_1022.flac", a2, min(b2, a2 + 0.2)), 1500)
        return fade(lay(0.42, (st, 0, 0), (m, 0, -9), (k, 0, -5), (g, 0.09, -18)), 0.0003, 0.08)
    return many(5, one)


def ref_onset(x, under=-14): return norm(trim(x, under, 0.002, 0.0) if len(x) else x, 0)


def rustle(i, sec, lo=900, hi=9000, up=0.3):
    """A handful of real leaves, a different one each time."""
    x = _raw(W + "tree_shaking_branches_0%d.wav" % (1 + i % 2))
    e = frames(highpass(x, 500), 0.2, 0.02)
    n = int(sec * SR)
    spots = np.argsort(-e)[::6]                      # the livelier places first
    a = min(int(spots[(i * 3) % min(24, len(spots))] * 0.02 * SR), len(x) - n - 1)
    y = band(x[a:a + n], lo, hi)
    return norm(y * swell(sec, up)[:n], 0)


@sound("cut", kind="soft")
def cut():
    """A plant cut: a snap in green stalks."""
    B = ["ax_cut_branch_0%d.wav" % i for i in (3, 5, 7, 4)]
    return many(4, lambda i: lay(0.3, (strike(highpass(ref(W + B[i], -18), 300), 0.07), 0, -2), (rustle(i, 0.26, 1200, 9000, 0.12), 0.0, -5)))


@sound("bush", like="cut", up=-3, kind="soft", spread=0.12)
def bush():
    """Brushed past: leaves over cloth."""
    return many(6, lambda i: lay(0.55, (rustle(i + 1, 0.5, 500, 8000, 0.35), 0, 0), (rustle(i + 4, 0.3, 1500, 9000, 0.4), 0.12, -7)))


@sound("pickbush", like="cut", up=-1, kind="soft", spread=0.1)
def pickbush():
    """Picked: a quick grab in the leaves and a twig's snap."""
    def one(i):
        t = strike(highpass(ref(W + "ax_hit_log_0%d.wav" % (1 + i % 6), -18), 1200), 0.02)
        return lay(0.36, (rustle(i + 2, 0.2, 900, 9000, 0.2), 0, -1), (t, 0.085 + 0.01 * i, -11), (rustle(i + 7, 0.2, 700, 7000, 0.25), 0.12, -4))
    return many(5, one)


@sound("take", kind="soft")
def take():
    """Into the bag: a small soft knock and leather."""
    B = ["bookPlace1.ogg", "bookPlace2.ogg", "bookPlace3.ogg", "bookPlace2.ogg", "bookPlace1.ogg"]
    U = S + "ui/ref/kenney/"
    def one(i):
        k = strike(band(ref(glob.glob(U + "**/" + B[i], recursive=True)[0], -16), 180, 3500), 0.05)
        l = highpass(ref(glob.glob(U + "**/handleSmallLeather%s.ogg" % ("2" if i % 2 else ""), recursive=True)[0]), 300)
        return lay(0.2, (rate(k, (1, 1.08, 0.94, 0.9, 1.13)[i]), 0, 0), (fade(l[:int(0.17 * SR)], 0.01, 0.06), 0.015, -9))
    return many(5, one)


# ================================================================ fighting

SWING = [S + "combat/ref/swing_e.wav", S + "combat/ref/swing_f.wav"]


def whoosh(path, r, sec, cutlow=170, cuthigh=2600, top=0.38):
    x = rate(_raw(path), r)
    e = frames(x, 0.02, 0.002); c = int(e.argmax() * 0.002 * SR)
    a = max(0, c - int(sec * top * SR)); y = x[a:a + int(sec * SR)]
    y = np.concatenate([y, np.zeros(max(0, int(sec * SR) - len(y)))])
    return norm(band(y, cutlow, cuthigh) * swell(sec, top, 1.2)[:len(y)], 0)


@sound("swish", kind="air", spread=0.05)
def swish():
    """The swing Robin picked, in six speeds, with a little more air in it so that it carries over the leaves."""
    return many(6, lambda i: lay(0.36, (whoosh(SWING[0], (1.0, 1.08, 0.94, 1.15, 0.9, 1.04)[i], 0.34, 170, 3000), 0, 0), (whoosh(SWING[1], (1.5, 1.6, 1.42, 1.7, 1.36, 1.55)[i], 0.24, 700, 6000), 0.04, -9)))


@sound("heavy", kind="air", spread=0.04)
def heavy():
    """The heavy swing Robin picked, slower, with a low breath under."""
    return many(4, lambda i: lay(0.5, (whoosh(SWING[1], (0.92, 0.86, 0.98, 0.82)[i], 0.46, 110, 2400, 0.42), 0, 0), (whoosh(SWING[0], (0.62, 0.58, 0.66, 0.6)[i], 0.44, 90, 900, 0.45), 0, -5)))


@sound("spear", kind="air", spread=0.05)
def spear():
    """A thrust: shorter and higher than a swing."""
    return many(4, lambda i: lay(0.3, (whoosh(SWING[0], (1.35, 1.45, 1.28, 1.52)[i], 0.24, 260, 4200, 0.45), 0, 0), (whoosh(SWING[1], (1.9, 2.0, 1.8, 2.1)[i], 0.18, 900, 7000, 0.45), 0.02, -8)))


def flesh(i, low, tail):
    s = highpass(ref(F + "slap_%02d.wav" % (15, 19, 20, 9, 13, 10, 8)[i % 7], -16), 500)
    p = strike(highpass(ref(F + "lowpunch_%d.wav" % (4, 6, 2, 8, 9, 1, 3)[i % 7], -16), 150), 0.08)
    m = strike(highpass(ref(F + "meat_%d.wav" % (1 + i % 5), -14), 120), tail, 0.01)
    w = strike(band(ref(F + "splat_%d.wav" % (3, 4, 5, 3, 4, 5, 3)[i % 7], -20), 500, 4500), 0.09)
    v = (1, 0.92, 1.09, 0.97, 1.05, 0.88, 1.0)[i % 7]; t = (0, 5, -4, 3, -2, 6, 1)[i % 7]
    return [(shelf(lowpass(rate(s, v), 5200), 1800, t), 0, -2.5), (rate(p, v), 0, 0), (rate(m, 1 / v), 0.001, low), (w, 0.012, -13)]


@sound("hit", kind="hit")
def hit():
    """A sharp fleshy slap, a fist's knock, the body behind it, something wet after."""
    return many(6, lambda i: lay(0.28, *flesh(i, -6, 0.18)))


@sound("big", kind="hit")
def big():
    """The same blow with a man's whole weight: more body, and something in him gives."""
    def one(i):
        h = strike(lowpass(ref("impactPunch_heavy_00%d.ogg" % i, -14), 420), 0.12)
        c = strike(highpass(ref(D + "wood_cracking_0%d.ogg" % (1 + i % 4), -14), 1200), 0.04)
        return lay(0.38, *flesh(i + 2, -6, 0.26), (highpass(h, 90), 0.003, -12), (rate(lowpass(c, 5000), (0.7, 0.55, 0.85, 0.62, 0.75)[i]), 0.003, (-4, -1, -6, -2, -5)[i]))
    return many(5, one)


@sound("club", kind="hit")
def club():
    """A club: blunt, wood and flesh together."""
    return many(4, lambda i: lay(0.3, *flesh(i + 2, -2, 0.14), (strike(highpass(ref(D + "wood_hit_0%d.ogg" % (5, 7, 5, 7)[i], -16), 200), 0.06), 0, -5)))


@sound("hitshield", like="block", kind="blow")
def hitshield():
    """A blade into linden boards: a hard flat crack, the board's body, the rim's small rattle."""
    A = ["wood_hit_04.ogg", "wood_slam_01.ogg", "wood_misc_03.ogg", "wood_misc_08.ogg", "wood_hit_06.ogg"]
    def one(i):
        a = strike(highpass(ref(D + A[i], -16), 160), 0.13)
        c = strike(highpass(ref(W + "ax_hit_wood_0%d.wav" % (1, 4, 5, 1, 4)[i], -18), 250), 0.1)
        m = strike(band(ref(D + "metal_hit_0%d.ogg" % (1, 3, 1, 3, 1)[i], -14), 1500, 6000), 0.06)
        return lay(0.32, (a, 0, 0), (c, 0, -2), (m, 0.008, -14))
    return many(5, one)


@sound("block", kind="blow")
def block():
    """Stopped on the shield: duller than a hit, wood and an arm behind it."""
    A = ["wood_hit_07.ogg", "wood_hammer_01.ogg", "wood_misc_08.ogg", "wood_hit_05.ogg", "wood_slam_02.ogg"]
    def one(i):
        a = strike(highpass(ref(D + A[i], -16), 130), 0.14)
        c = strike(highpass(ref(W + "ax_hit_log_0%d.wav" % (1 + i), -16), 800), 0.03)
        t = strike(band(ref(F + "meat_%d.wav" % (1 + i), -14), 100, 700), 0.1)
        return lay(0.3, (a, 0, 0), (c, 0, -8), (t, 0.002, -8))
    return many(5, one)


# the shield as it locks (Robin, 2026-12-28: "it would feel nice if the shield kinda snaps in place"): from the two recordings of the pick Robin made for it in the 2D game, the boards'
# light knock and handled leather. The knock is the file's first moment; all is over when the shield stands still, 0.17 s after. 9 dB under a blow caught, and higher and shorter than it.
BOARDS = ["C:/dev/SG/Game Developer/assets/sfx/free/raise_e_%d.ogg" % i for i in range(1, 6)]
STRAPS = [S + "ui/ref/kenney/handleSmallLeather.ogg", S + "ui/ref/kenney/handleSmallLeather2.ogg"]


def edge(i, lo=900, hi=5000, tail=0.012): return strike(band(rate(ref(D + "wood_hit_01.ogg", -24), (1, 1.12, .92, 1.06, .97)[i]), lo, hi), tail)


@sound("shieldup", kind="blow", spread=0.02, **{"as": "boards and straps"})
def shieldup():
    """The shield locks: a light knock of the boards with an edge to it, and the straps taking the weight as it settles."""
    def one(i):
        a = strike(rate(ref(BOARDS[i]), 1.25), 0.05); s = fade(rate(ref(STRAPS[i % 2]), (1.1, 1.0, 1.0, 1.08, 1.18)[i]), 0.004, 0.05)[:int(0.16 * SR)]
        return lay(0.2, (a, 0, 0), (edge(i), 0, -7), (fade(s, 0.002, 0.04), 0.004, -7))
    return many(5, one)


@sound("shieldup@b", like="shieldup", kind="blow", spread=0.02, **{"as": "a firm snap"})
def shieldup_b():
    """The same, drier: wood shut on wood, nothing after it."""
    A = ["wood_close_02.ogg", "wood_close_01.ogg", "wood_close_02.ogg", "wood_hit_08.ogg", "wood_close_01.ogg"]
    def one(i):
        a = strike(highpass(rate(ref(D + A[i], -24), (1.35, 1.3, 1.5, 1.4, 1.45)[i]), 180), 0.028)
        return lay(0.11, (a, 0, 0), (edge(i, 1100, 6000, 0.01), 0, -4))
    return many(5, one)


@sound("shieldup@c", like="shieldup", kind="blow", spread=0.02, **{"as": "straps pulled tight"})
def shieldup_c():
    """Mostly leather: the straps jerk taut on the arm, the boards only felt under them."""
    def one(i):
        x = rate(ref(STRAPS[i % 2]), (1.0, 1.0, 1.12, 0.92, 1.2)[i]); e = frames(x, 0.006, 0.001); j = max(0, int(e.argmax() * 0.001 * SR) - int(0.002 * SR))
        return lay(0.2, (strike(x[j:], 0.09, 0.02), 0, 0), (strike(rate(ref(BOARDS[i]), 1.1), 0.04), 0, -8), (edge(i, 900, 4000, 0.01), 0, -12))
    return many(5, one)


@sound("hithelm", like="parry", kind="blow")
def hithelm():
    """Iron over a skull: a dull clank, not a bell."""
    def one(i):
        a = strike(ref("impactMetal_medium_00%d.ogg" % i), 0.13)
        b = strike(highpass(ref(D + "metal_slam_01.ogg", -10), 200), 0.12)
        c = strike(lowpass(ref(D + "metal_hit_0%d.ogg" % (1, 4, 1, 4, 1)[i], -14), 5000), 0.05)
        p = strike(highpass(ref(F + "lowpunch_%d.wav" % (1 + i), -16), 150), 0.06)
        return lay(0.34, (a, 0, 0), (rate(b, (1, 1.1, 0.9, 1.15, 0.95)[i]), 0, -7), (c, 0, -8), (p, 0, -7))
    return many(5, one)


BOWL = S + "runes/ref/cut/bowl_1.wav"


def sing(tones, sec, tail, seed=0):
    """What a struck blade does when nobody holds it still: each of its tones [(Hz, dB, how long against the others)] dying at its own pace, a pair a hair apart so that it lives."""
    r = np.random.default_rng(300 + seed); t = np.arange(int(sec * SR)) / SR; y = np.zeros(len(t))
    for f, g, k in tones:
        for d, h in ((0, 0), (1.3 + r.uniform(0, .8), -5)): y += lin(g + h) * np.sin(2 * np.pi * (f + d) * t + r.uniform(0, 6.28)) * np.exp(-t / (tail * k))
    return fade(norm(y, 0), 0.0015, 0.05)


@sound("parry", kind="ring", **{"as": "clear"})
def parry():
    """Blade on blade, let to ring: one light strike of iron, plain, and its own three tones going on after it."""
    def one(i):
        n, T = ((0, (2640, 3875, 910)), (1, (2343, 3377, 892)), (3, (2979, 4441, 930)), (4, (2403, 3478, 896)))[i]; r = (.8, .87, .74, .83)[i]
        a = strike(rate(ref("impactMetal_light_00%d.ogg" % n), r), 0.3); c = strike(rate(ref("impactMetal_medium_00%d.ogg" % i), .9), 0.09)
        z = sing([(T[0] * r, 0, 1), (T[1] * r, -8, .6), (T[2] * r, -4, .8)], 0.75, 0.15, i)
        return shelf(lay(0.8, (a, 0, 0), (c, 0, -5), (z, 0.002, -9)), 5000, -4)
    return many(4, one)


@sound("parry@b", like="parry", kind="ring", **{"as": "singing"})
def parry_b():
    """The same strike, and the blade sings: a struck bowl, short, under the iron."""
    def one(i):
        r = (.8, .87, .74, .83)[i]; a = strike(rate(ref("impactMetal_light_00%d.ogg" % (0, 1, 3, 4)[i]), r), 0.2); c = strike(rate(ref("impactMetal_medium_00%d.ogg" % i), .9), 0.08)
        b = lowpass(strike(rate(ref(BOWL)[:int(1.6 * SR)], (.953, .9, .85, .92)[i]), 0.4), 6500)[:int(1.05 * SR)]
        return lay(1.1, (a, 0, 0), (c, 0, -4), (fade(b, 0.001, 0.2), 0.001, -5))
    return many(4, one)


@sound("parry@c", like="parry", kind="ring", **{"as": "iron and oak"})
def parry_c():
    """Turned aside with weight: the shield's oak, the iron deeper, a short low ring."""
    def one(i):
        n, T = ((0, (2640, 3875, 910)), (1, (2343, 3377, 892)), (3, (2979, 4441, 930)), (4, (2403, 3478, 896)))[i]; r = (.56, .61, .52, .58)[i]
        a = strike(rate(ref("impactMetal_light_00%d.ogg" % n), r), 0.25); c = strike(rate(ref("impactMetal_medium_00%d.ogg" % i), .72), 0.1)
        w = strike(highpass(ref(D + "wood_hit_0%d.ogg" % (1 + i)), 140), 0.09); z = sing([(T[0] * r, 0, 1), (T[1] * r, -9, .6), (T[2] * r, -1, 1.1)], 0.7, 0.14, 10 + i)
        return shelf(lay(0.75, (a, 0, -1), (c, 0, -2), (w, 0, -3), (z, 0.002, -9)), 5000, -4)
    return many(4, one)


@sound("parry@d", like="parry", kind="ring", **{"as": "dry"})
def parry_d():
    """Blade on blade: a hard bite and a short clear ring of iron. The first of the new ones; Robin wanted a nicer (2026-12-28)."""
    def one(i):
        a = strike(ref(D + "metal_hit_0%d.ogg" % (1, 4, 1, 4)[i], -16), 0.16)
        b = strike(ref("impactMetal_light_00%d.ogg" % i), 0.22)
        c = strike(ref("impactMetal_medium_00%d.ogg" % i), 0.12)
        d = strike(highpass(ref(D + "metal_spring_0%d.ogg" % (1 + i % 2), -20), 2500), 0.14)
        return lay(0.42, (rate(a, (1, 0.95, 1.1, 1.05)[i]), 0, 0), (rate(b, (0.8, 0.86, 0.75, 0.9)[i]), 0, -7), (c, 0, -4), (d, 0.01, -20))
    return many(4, one)


@sound("gbreak", kind="blow")
def gbreak():
    """The guard broken: boards split, the rim lets go."""
    def one(i):
        a = strike(highpass(ref(D + "wood_breaking_01.ogg" if i % 2 else D + "wood_slam_02.ogg", -16), 150), 0.25)
        b = strike(highpass(ref(W + ("ax_split_log_04.wav", "ax_split_log_05.wav", "ax_split_log_03.wav")[i], -18), 150), 0.3)
        m = strike(band(ref(D + "metal_falling_01.ogg"), 900, 6500), 0.2)
        return lay(0.6, (b, 0, 0), (a, 0.002, -2), (m, 0.05, -16))
    return many(3, one)


GR = S + "flesh/ref/oga_male_grunts/"
def voice(n):
    g = [p for p in glob.glob(GR + "**/*.wav", recursive=True) if os.path.basename(p).endswith(n + ".wav")]
    g.sort(key=len)
    return ref(g[0], -28)


@sound("hurt", kind="hit")
def hurt():
    """You are struck: the blow as it feels from inside, low and close, with enough middle to be heard on any speaker."""
    def one(i):
        h = strike(lowpass(ref("impactPunch_heavy_00%d.ogg" % i, -14), 700), 0.1)
        c = strike(ref(U_cloth(i)), 0.1)
        return lay(0.28, *flesh(i + 3, -4, 0.17), (highpass(h, 80), 0, -8), (c, 0.01, -14))
    return many(5, one)


def U_cloth(i): return glob.glob(S + "ui/ref/kenney/**/cloth%d.ogg" % (1 + i % 4), recursive=True)[0]


@sound("hurt@b", like="hurt", kind="hit")
def hurt_b():
    """The same with the hero's own short grunt."""
    L = hurt()
    G = ["3grunt1", "3grunt2", "3grunt3", "3grunt4", "3grunt5"]
    return [lay(0.42, (norm(x, 0), 0, -1), (fade(highpass(voice(G[i]), 120)[:int(0.36 * SR)], 0.004, 0.12), 0.02, -4)) for i, x in enumerate(L)]


@sound("man", kind="voice", spread=0.05)
def man():
    """A man struck: a short breath knocked out of him."""
    G = ["3grunt1", "3grunt2", "3grunt3", "3grunt4", "3grunt5", "3grunt6"]
    return many(6, lambda i: fade(highpass(voice(G[i]), 110)[:int(0.45 * SR)], 0.002, 0.15))


# What comes before a blow (Robin, 2026-12-28: "the sound effect should be more subtle"): a breath drawn, cloth, a foot set; no signal, no growl. 7 dB under the old one,
# under the middle of the music and over the footsteps. All is over in a quarter of a second.
def breath(i, sec, r=1.0, lo=500, hi=5200, up=0.55):
    """A man drawing breath through his teeth."""
    x = _raw(S + "runes/ref/cut/breath_%d.wav" % (1 + i % 4)); n = int(sec * SR); a = int((0.08 + 0.05 * (i % 3)) * SR)
    return norm(band(rate(x[a:], r), lo, hi)[:n] * swell(sec, up, 1.5)[:n], 0)


def snort(i, r, lo, hi):
    """A beast's breath out through its nose."""
    n, a, b = (("cowsnort_4", 0.9, 1.2), ("cowsnort_2", 0.68, 0.98), ("cowsnort_5", 1.2, 1.46), ("cowsnort_4", 2.25, 2.55), ("cowsnort_1", 0.33, 0.56))[i % 5]
    x = band(rate(_raw(GEN + n + ".wav")[int(a * SR):int(b * SR)], r), lo, hi)
    return norm(fade(trim(x, -20, 0.004, 0.01), 0.012, 0.07), 0)


def set_foot(i, r=0.9): return strike(lowpass(rate(ref("footstep_grass_00%d.ogg" % (i % 5)), r), 2600), 0.05)


@sound("tell", up=-7, kind="soft", spread=0.05)
def tell():
    """Someone gathers himself for a blow: cloth, a foot set, a breath drawn."""
    return many(5, lambda i: fade(lay(0.24, (norm(highpass(ref(U_cloth(i)), 300)[:int(0.2 * SR)], 0), 0, -5), (breath(i, 0.2, (1, 1.08, .94, 1.04, .98)[i]), 0.01, -2), (set_foot(i), 0.015, -4)), 0.003, 0.05))


@sound("tell_man", like="tell", up=-7, kind="soft", spread=0.05)
def tell_man():
    """A man before his blow: his foot, his sleeve, a short breath in through the teeth."""
    return many(6, lambda i: fade(lay(0.24, (set_foot(i, 1.0), 0, -4), (norm(highpass(ref(U_cloth(i + 1)), 350)[:int(0.18 * SR)], 0), 0.01, -4), (breath(i, 0.19, (1.12, 1.2, 1.05, 1.16, 1.1, 1.24)[i], 700, 6000, 0.6), 0.02, -1)), 0.003, 0.05))


@sound("tell_wolf", like="tell", up=-7, kind="soft", spread=0.05)
def tell_wolf():
    """A wolf before it springs: a quick breath, its paws taking hold, hardly a growl under it."""
    def one(i):
        g = fade(band(_raw(GEN + "growl_1.wav")[int((0.3 + 0.17 * i) * SR):][:int(0.2 * SR)], 150, 1400), 0.03, 0.09)
        return fade(lay(0.24, (norm(breath(i, 0.13, 1.45, 600, 7000, 0.35), 0), 0, -1), (norm(g, 0), 0, -9), (set_foot(i, 1.5), 0.0, -7), (set_foot(i + 2, 1.6), 0.075, -9)), 0.003, 0.05)
    return many(5, one)


@sound("tell_boar", like="tell", up=-6, kind="soft", spread=0.05)
def tell_boar():
    """A boar before it runs or hooks: air blown through the snout, a hoof in the turf."""
    return many(5, lambda i: fade(lay(0.26, (snort(i, 1.12, 260, 4200), 0, 0), (set_foot(i, 1.15), 0.03, -5)), 0.003, 0.06))


@sound("tell_bear", like="tell", up=-5, kind="soft", spread=0.05)
def tell_bear():
    """A bear before it strikes: a heavy breath, and the weight shifting onto one paw."""
    return many(5, lambda i: fade(lay(0.36, (snort(i, 0.66, 130, 3000), 0, 0), (set_foot(i, 0.6), 0.04, -3)), 0.004, 0.09))


@sound("cry", kind="voice", spread=0.05)
def cry():
    """A war cry."""
    G = ["2yell3", "3yell5", "1yell7", "2yell8", "3yell11", "yell4"]
    return many(6, lambda i: fade(highpass(voice(G[i]), 120)[:int(1.1 * SR)], 0.003, 0.25))


@sound("die", kind="heavy", spread=0.05)
def die():
    """A body goes down: knees, then the weight, cloth and leather."""
    def one(i):
        P = S + "runes/ref/bsb_thunder_falls/bsb_245%d.flac" % (3, 5, 3)[i % 3]
        a = strike(band(ref(P, -12), 60, 2500), 0.28, 0.02)
        m = strike(highpass(ref(F + "meat_%d.wav" % (2 + i), -14), 90), 0.16)
        g = strike(ref("footstep_grass_00%d.ogg" % i), 0.12)
        c = ref(U_cloth(i))
        return fade(lay(0.62, (g, 0, -9), (c, 0.0, -10), (rate(a, (1, 0.92, 1.08, 0.97)[i]), 0.055, 0), (m, 0.055, -4), (g, 0.2, -13)), 0.001, 0.15)
    return many(4, one)


@sound("dash", kind="air", spread=0.06)
def dash():
    """A dodge: cloth and a foot pushing off."""
    def one(i):
        w = whoosh(SWING[0], (0.9, 1.0, 0.82, 0.95)[i], 0.26, 200, 2500, 0.35)
        return lay(0.32, (norm(highpass(ref(U_cloth(i)), 250), 0), 0, -3), (w, 0.01, -2), (strike(ref("footstep_grass_00%d.ogg" % i), 0.06), 0, -8))
    return many(4, one)


# ================================================================ the bow

BOW = S + "bow/ref/cut/"


@sound("bowdraw", like="draw", up=-2, kind="long", spread=0.06)
def bowdraw():
    """The string drawn: a real longbow's limbs creaking as they bend."""
    P = glob.glob(S + "bow/ref/oga_medieval/**/Scythian Recurve Draw.wav", recursive=True)[0]
    Q = glob.glob(S + "bow/ref/oga_medieval/**/English Longbow Draw.wav", recursive=True)[0]
    L = []
    for path, k in ((P, 3), (Q, 2)):
        e = [q for q in sorted(events(path, -22, 0.35, 0.35, 250), key=lambda q: -q[2])][:k]
        for a, b, _ in e:
            x = highpass(_raw(path)[int(a * SR):int(min(b, a + 0.85) * SR)], 220)
            L.append(norm(lowpass(fade(x, 0.04, 0.16), 7000), 0))
    return L


@sound("shoot", kind="blow", spread=0.05)
def shoot():
    """Loosed: the string's slap and the shaft leaving, the arrow's hiss right after."""
    A = ["lb_0.wav", "lb_1.wav", "rc_2.wav", "rc_3.wav", "lb_2.wav", "rc_4.wav"]
    def one(i):
        s = strike(highpass(ref(BOW + A[i], -12), 110), 0.12, 0.01)
        w = highpass(ref(BOW + "pass_%d.wav" % (1 + i % 4)), 900); c = int(np.abs(frames(w, 0.02, 0.002)).argmax() * 0.002 * SR)
        w = w[c:c + int(0.2 * SR)]
        b = strike(band(ref(D + "wood_hit_05.ogg", -16), 150, 900), 0.05)
        return lay(0.3, (s, 0, 0), (fade(w, 0.02, 0.15), 0.018, -13), (rate(b, 1.1), 0, -9))
    return many(6, one)


@sound("arrow", like="shoot", up=0, kind="blow", spread=0.06)
def arrow():
    """The arrow strikes: a point into wood or hide, the shaft shaking."""
    def one(i):
        k = strike(highpass(ref(W + "ax_hit_log_0%d.wav" % (2, 4, 5, 6, 3)[i], -16), 350), 0.05)
        b = strike(band(ref(D + ("wood_hit_05.ogg", "wood_hammer_02.ogg")[i % 2], -16), 160, 1200), 0.07)
        n = int(0.22 * SR); t = np.arange(n) / SR
        q = band(ref(D + "wood_misc_03.ogg")[:n], 300, 1800); q = np.pad(q, (0, n - len(q)))
        q = norm(q, 0) * (0.5 + 0.5 * np.sin(2 * np.pi * (38 + 5 * i) * t)) * np.exp(-t / 0.07)
        return lay(0.28, (k, 0, 0), (b, 0, -3), (q, 0.012, -10))
    return many(5, one)


@sound("draw", kind="soft")
def draw():
    """Taken in hand: a blade out of leather, short."""
    P = [glob.glob(S + "runes/ref/oga_medieval2/**/" + n, recursive=True)[0] for n in ("Seax Draw Fast.wav", "Dagger Draw Fast.wav", "Katana Draw Fast.wav")]
    L = []
    for p in P:
        e = sorted(events(p, -22, 0.12, 0.08, 400), key=lambda q: -q[2])[:2]
        for a, b, _ in e: L.append(lay(0.34, (norm(fade(band(_raw(p)[int(a * SR):int(min(b, a + 0.32) * SR)], 300, 7000), 0.004, 0.1), 0), 0, 0), (strike(ref(glob.glob(S + "ui/ref/kenney/**/handleSmallLeather.ogg", recursive=True)[0]), 0.1), 0, -8)))
    return L[:5]


# ================================================================ moving

def grass_foot(i, tail=0.09): return fade(strike(highpass(ref("footstep_grass_00%d.ogg" % (i % 5)), 110), tail), 0.004, 0.01)


@sound("step_grass", kind="step", bus="Effects", spread=0.09)
def step_grass():
    """A shoe in grass: a soft foot, blades bending."""
    return many(8, lambda i: lay(0.24, (rate(grass_foot(i, 0.08), 1 + 0.05 * (i % 3 - 1)), 0, -2), (rustle(i * 2 + 1, 0.17, 1300, 8000, 0.3), 0.0, -5)))


SNOWC = S + "weather/ref/bsb_steps/bsb_2890.flac"
@lru_cache(None)
def crisp(): return [q for q in events(SNOWC, -20, 0.1, 0.12, 1500)]


def grit(i, sec, lo, hi, a=0.02):
    """Many grains shifting under a foot (snow walked on, its ring taken out)."""
    e = crisp(); s, b, _ = e[(i * 7 + 2) % len(e)]
    x = _raw(SNOWC)[int(s * SR):int((s + sec) * SR)]
    return norm(fade(band(x, lo, hi), a, sec * 0.6), 0)


@sound("step_sand", kind="step", bus="Effects", spread=0.09)
def step_sand():
    """Dry sand: the heel sinks, the grains run."""
    return many(8, lambda i: lay(0.28, (rate(grit(i, 0.22, 450, (4200, 3200, 5000, 3700)[i % 4], 0.015), 1 + 0.05 * (i % 5 - 2)), 0, 0), (rate(grass_foot(i, 0.07), 0.9 + 0.05 * (i % 4)), 0.004, (-2, -5, 0, -3)[i % 4])))


MUD = S + "weather/ref/bsb_steps/bsb_0495.ogg"
@lru_cache(None)
def mudsteps(): return [q for q in events(MUD, -20, 0.09, 0.08, 800)]


def squelch(i, sec, lo, hi):
    e = mudsteps(); s, b, _ = e[(i * 3) % len(e)]
    return norm(fade(band(_raw(MUD)[int(s * SR):int((s + sec) * SR)], lo, hi), 0.008, sec * 0.5), 0)


@sound("step_wetsand", kind="step", bus="Effects", spread=0.09)
def step_wetsand():
    """Wet sand: a firm flat foot and a little water pressed out."""
    return many(8, lambda i: lay(0.26, (rate(grass_foot(i, 0.06), 1.05), 0, 0), (squelch(i, 0.2, 700, 5000), 0.012, -5), (grit(i + 3, 0.12, 600, 3500, 0.008), 0, -8)))


@sound("step_mud", kind="step", bus="Effects", spread=0.09)
def step_mud():
    """Mud: it takes the foot and lets it go."""
    return many(6, lambda i: lay(0.34, (rate(grass_foot(i, 0.08), 0.85), 0, -2), (squelch(i + 1, 0.3, 300, 5000), 0.0, 0)))


SNOW = S + "weather/ref/bsb_steps/bsb_3363.flac"
@lru_cache(None)
def snowsteps(): return [q for q in events(SNOW, -18, 0.16, 0.15, 150)]


@sound("step_snow", kind="step", up=-3, bus="Effects", spread=0.08)
def step_snow():
    """Snow: it packs under the shoe."""
    def one(i):
        e = snowsteps(); s, b, _ = e[(i * 5 + 1) % len(e)]
        x = highpass(_raw(SNOW)[int(s * SR):int((s + min(0.36, b - s + 0.05)) * SR)], 140)
        return lay(0.38, (norm(fade(x, 0.004, 0.1), 0), 0, 0), (grit(i, 0.2, 1200, 6000, 0.03), 0.01, -9))
    return many(8, one)


@sound("step_rock", kind="step", bus="Effects", spread=0.07)
def step_rock():
    """Stone: a leather sole's knock, a grain under it."""
    def one(i):
        k = fade(strike(highpass(ref("footstep_concrete_00%d.ogg" % (i % 5)), 140), 0.07), 0.002, 0.01)
        return lay(0.2, (rate(k, 1 + 0.06 * (i % 3 - 1)), 0, 0), (grit(i + 5, 0.08, 1500, 6000, 0.004), 0.006, -12))
    return many(8, one)


STONES = S + "runes/ref/bsb_stone/bsb_1022.flac"
@lru_cache(None)
def clacks(): return [q for q in sorted(events(STONES, -30, 0.05, 0.03, 500), key=lambda q: q[2])]


@sound("step_gravel", kind="step", bus="Effects", spread=0.08)
def step_gravel():
    """Pebbles giving way."""
    def one(i):
        e = clacks(); L = [(grit(i + 2, 0.2, 700, 6500, 0.006), 0, 0), (grass_foot(i, 0.06), 0, -5)]
        for j in range(3):
            s, b, _ = e[(i * 3 + j * 5) % max(1, len(e) // 2)]
            L.append((strike(highpass(piece(STONES, s, min(b, s + 0.09), 0.0005, 0.03), 900), 0.03), 0.015 + 0.04 * j + 0.01 * (i % 3), -9 - 3 * j))
        return lay(0.28, *L)
    return many(8, one)


@sound("step_wood", kind="step", bus="Effects", spread=0.07)
def step_wood():
    """Boards: a hollow knock."""
    A = (0, 1, 2, 5, 6, 7, 8, 9)
    def one(i):
        k = strike(band(ref("footstep0%d.ogg" % A[i], -20), 110, 4500), 0.08)
        b = strike(highpass(ref("impactWood_medium_00%d.ogg" % (i % 5)), 150), 0.05)
        return lay(0.24, (k, 0, 0), (rate(b, 0.9 + 0.05 * (i % 4)), 0, -7))
    return many(8, one)


SP = [S + "weather/ref/bsb_steps/bsb_%d.flac" % i for i in (1529, 1530, 1531, 1532, 1533, 1534)]
STIR = S + "fishing/ref/bsb_rope_water/bsb_0651.ogg"
@lru_cache(None)
def stirs(): return [q for q in events(STIR, -24, 0.12, 0.18, 300)]


@sound("step_water", kind="step", bus="Effects", spread=0.09)
def step_water():
    """Wading: the leg pushes through, drops fall off it."""
    def one(i):
        e = stirs(); s, b, _ = e[(i * 3 + 1) % len(e)]
        x = band(_raw(STIR)[int(s * SR):int((s + 0.42) * SR)], 250, 6000)
        y = highpass(ref(SP[i % 6], -18), 300)[:int(0.3 * SR)]
        return lay(0.44, (norm(fade(x, 0.012, 0.2), 0), 0, 0), (fade(y, 0.004, 0.2), 0, -4))
    return many(8, one)


@sound("swim", like="oar", up=1, kind="soft", spread=0.08)
def swim():
    """A stroke: the arm in, the pull, water running off."""
    A = ["oar_slow_1", "oar_slow_4", "oar_slow_3", "oar_slow_5", "oar_slow_2"]
    def one(i):
        o = band(ref(S + "ships/ref/cut/%s.wav" % A[i], -40), 200, 4500)
        e = stirs(); s, b, _ = e[(i * 4 + 3) % len(e)]
        x = band(_raw(STIR)[int(s * SR):int(s * SR) + int(0.69 * SR)], 250, 4000)
        n = int(1.05 * SR); o = o[:n] * swell(1.05, 0.38, 1.0)[:len(o[:n])]
        return lay(1.1, (norm(o, 0), 0, 0), (norm(x * swell(0.7, 0.35, 1.0)[:len(x)], 0), 0.12, -4))
    return many(5, one)


@sound("splash", kind="soft")
def splash():
    """Into the water: the slap, the hollow under it, the drops coming down."""
    def one(i):
        x = highpass(ref(SP[(4, 1, 3, 0, 2)[i]], -16), 90)[:int(0.95 * SR)]
        t = strike(lowpass(ref(F + "meat_%d.wav" % (1 + i), -14), 500), 0.14)
        return lay(1.0, (fade(x, 0.001, 0.5), 0, 0), (t, 0, -7))
    return many(5, one)


@sound("puddle", kind="soft", bus="World")
def puddle():
    """Through a puddle."""
    return many(6, lambda i: fade(highpass(ref(SP[i], -16), 200)[:int(0.42 * SR)], 0.001, 0.25))


@sound("jump", kind="soft")
def jump():
    """Off the ground: a push, cloth."""
    return many(4, lambda i: lay(0.22, (grass_foot(i, 0.05), 0, 0), (fade(highpass(ref(U_cloth(i)), 300)[:int(0.2 * SR)], 0.01, 0.1), 0.01, -7)))


@sound("land", kind="heavy")
def land():
    """Down again: both feet and the weight over them."""
    def one(i):
        a = strike(band(ref(S + "runes/ref/bsb_thunder_falls/bsb_245%d.flac" % (3, 5, 3, 5)[i], -12), 80, 1800), 0.14)
        g = strike(highpass(ref("footstep_grass_00%d.ogg" % i), 90), 0.12); h = grass_foot(i + 1, 0.1)
        return lay(0.42, (g, 0, 0), (h, 0.018, -3), (rate(a, (1, 0.93, 1.07, 1)[i]), 0.0, -4), (rustle(i, 0.25, 1200, 7000, 0.1), 0, -11), (fade(highpass(ref(U_cloth(i)), 250)[:int(0.3 * SR)], 0.01, 0.15), 0.02, -10))
    return many(4, one)


# ================================================================ building

@sound("lay", kind="blow")
def lay_():
    """A piece set: timber on timber, a mallet's knock to seat it."""
    A = ["wood_hammer_01.ogg", "wood_close_01.ogg", "wood_misc_08.ogg", "wood_hammer_02.ogg", "wood_misc_06.ogg"]
    def one(i):
        a = strike(highpass(ref(D + A[i], -16), 110), 0.12)
        p = strike(highpass(ref("impactPlank_medium_00%d.ogg" % i, -16), 110), 0.1)
        k = strike(highpass(ref(W + "ax_hit_log_0%d.wav" % (1 + i), -16), 500), 0.03)
        return lay(0.36, (a, 0, 0), (p, 0, -5), (k, 0, -12))
    return many(5, one)


@sound("unlay", like="lay", up=-1, kind="soft")
def unlay():
    """Taken up again: a tenon drawn out, the piece free."""
    def one(i):
        q = highpass(ref(D + "wood_squeak_0%d.ogg" % (1 + i % 2)), 250)
        a = strike(highpass(ref(D + ("wood_close_02.ogg", "wood_misc_01.ogg", "wood_falling_04.ogg")[i], -16), 140), 0.1)
        return lay(0.5, (rate(fade(q, 0.01, 0.08), (0.8, 0.9, 0.72)[i]), 0, -4), (a, 0.14, 0))
    return many(3, one)


@sound("tumble", like="lay", up=2, kind="heavy")
def tumble():
    """A piece falls: it breaks loose, knocks, comes to rest."""
    A = ["wood_falling_01.ogg", "wood_falling_03.ogg", "wood_falling_05.ogg", "wood_falling_06.ogg"]
    B = ["wood_slam_02.ogg", "wood_hit_07.ogg", "wood_hammer_01.ogg", "wood_misc_08.ogg"]
    return many(4, lambda i: fade(lay(0.9, (strike(highpass(ref(D + B[i], -16), 110), 0.2), 0, 0), (lowpass(highpass(ref(D + A[i], -18), 200), 5500), 0.07, -5), (strike(highpass(ref(D + B[(i + 1) % 4], -16), 130), 0.12), 0.33, -9)), 0.0005, 0.2))


@sound("stone", kind="blow")
def stone():
    """Stone set on stone."""
    e = sorted(events(STONES, -24, 0.1, 0.05, 300), key=lambda q: -q[2])[:10]
    def one(i):
        s, b, _ = e[(i * 3) % len(e)]
        x = strike(ref_onset(piece(STONES, s, min(b, s + 0.5), 0.0003, 0.1)), 0.18, 0.03)
        k = strike(highpass(ref("impactMining_00%d.ogg" % (i % 3)), 120), 0.1)
        return lay(0.5, (x, 0, 0), (k, 0, -7))
    return many(5, one)


@sound("creak", kind="long")
def creak():
    """A door on wooden hinges."""
    P = [("creak1.ogg", 0.62), ("creak2.ogg", 0.6), ("creak3.ogg", 0.5), ("creak2.ogg", 0.5)]
    def one(i):
        x = rate(ref(P[i][0]), P[i][1]); x = bell(lowpass(highpass(x, 180), 3800), 700, 4, 2)
        k = strike(band(ref(D + "wood_close_0%d.ogg" % (1 + i % 2), -16), 120, 1500), 0.06)
        return lay(len(x) / SR + 0.05, (fade(x, 0.02, 0.12), 0.0, 0), (k, 0.0, -12))
    return many(4, one)


# ================================================================ quests and menus

UI = lambda n: glob.glob(S + "ui/ref/kenney/**/" + n, recursive=True)[0]


@sound("page", kind="soft", spread=0.05)
def page():
    """A leaf of vellum turned."""
    return many(4, lambda i: fade(rate(band(ref(UI("bookFlip%d.ogg" % (3, 2, 1, 3)[i]), -30), 250, 7500), (0.86, 0.95, 1.0, 1.05)[i])[-int(0.36 * SR):], 0.004, 0.06))


@sound("open", kind="soft")
def opn():
    """The book opens: leather, the board laid down."""
    def one(i):
        l = highpass(ref(UI("handleSmallLeather%s.ogg" % ("2" if i % 2 else ""))), 200)
        b = strike(band(ref(UI("bookPlace%d.ogg" % (1 + i % 3)), -16), 120, 2500), 0.06)
        p = band(ref(UI("bookFlip%d.ogg" % (3 if i % 2 else 2)), -30), 400, 7000)
        return lay(0.42, (l, 0, -3), (rate(b, 0.9), 0.12, 0), (p[:int(0.2 * SR)], 0.17, -10))
    return many(4, one)


@sound("close", kind="soft")
def cls():
    """The book shuts."""
    return many(4, lambda i: lay(0.3, (rate(strike(band(ref(UI("bookClose.ogg"), -16), 160, 5000), 0.08), (1, 1.15, 0.88, 1.05)[i]), 0, -2), (rate(strike(band(ref(UI("bookPlace%d.ogg" % (1 + i % 3)), -16), 300, 5000), 0.06), (1, 1.1, 1, 0.85)[i]), 0.008 * i, 0), (highpass(ref(UI("handleSmallLeather%s.ogg" % ("2" if i % 2 else ""))), 300)[:int(0.2 * SR)], 0.03, -9)))


@sound("tap", like="next", up=6, kind="soft")
def tap():
    """A press in a menu: a fingernail on oak."""
    return many(4, lambda i: lay(0.09, (strike(band(ref(W + "ax_hit_log_0%d.wav" % (2, 5, 4, 6)[i], -16), 400, 3200), 0.02), 0, 0), (strike(band(ref(D + "wood_hit_05.ogg", -16), 200, 1500), 0.025), 0, -5)))


@sound("next", kind="soft")
def nxt():
    """The next line: a softer one."""
    return many(4, lambda i: lay(0.08, (rate(strike(band(ref(D + "wood_hit_05.ogg", -16), 250, 2200), 0.018), (1, 1.25, 0.9, 1.1)[i]), 0, -2), (rate(strike(band(ref(W + "ax_hit_log_0%d.wav" % (4, 6, 2, 5)[i], -16), 600, 3200), 0.014), (1, 0.85, 1.1, 0.95)[i]), 0, (0, -3, 0, -5)[i])))


# ================================================================ animals

def gen(name, t0, t1, lo=120, hi=7600, a=0.02, b=0.12, quiet=0):
    """A piece of what soundbox made; `quiet`: its own background taken down (a gate per band, 1/8 s wide)."""
    x = _raw(GEN + name + ".wav")
    x = band(x, lo, hi)
    if quiet: x = hush(x, quiet)
    return norm(fade(x[int(t0 * SR):int(t1 * SR)], a, b), 0)


def hush(x, down=12, n=2048):
    """What lies under the call all the time is pulled down: each pitch's quietest tenth is its floor."""
    h = n // 4; w = np.hanning(n + 1)[:n]
    m = (len(x) + n) // h + 1
    y = np.pad(x, (n, 2 * n)); X = np.stack([np.fft.rfft(y[i * h:i * h + n] * w) for i in range(m)])
    A = np.abs(X); fl = np.percentile(A[4:-4], 20, axis=0) * 2.2
    g = np.clip((A - fl) / (A + 1e-9), lin(-down), 1)
    k = np.ones(3) / 3; g = np.apply_along_axis(lambda c: np.convolve(c, k, "same"), 0, g); g = np.apply_along_axis(lambda c: np.convolve(c, k, "same"), 1, g)
    out = np.zeros(m * h + n)
    for i in range(m): out[i * h:i * h + n] += np.fft.irfft(X[i] * g[i], n) * w
    return out[n:n + len(x)] / 1.5


def loudest(name, sec, k=1, lo=200, lead=0.3, hi=7600):
    """The k loudest stretches of that length in a made sound: [(t0, t1)]."""
    x = band(_raw(GEN + name + ".wav"), lo, hi); e = frames(x, sec * 0.5, 0.01).copy(); L = []
    for _ in range(k):
        c = int(e.argmax()); t = max(0, c * 0.01 - sec * lead * 0.5); L.append((t, min(t + sec, len(x) / SR))); e[max(0, c - int(sec * 80)):c + int(sec * 80)] = 0
    return L


def far(x, sec=1.6, wet=-8, dark=2500, seed=3):
    """Heard across a wood: the woods' own answer (noise that dies away, darker the longer it lasts), nothing like a hall."""
    r = np.random.default_rng(seed); n = int(sec * SR); t = np.arange(n) / SR
    ir = r.standard_normal(n) * np.exp(-t / sec * 5) * np.minimum(1, t / 0.03)
    ir = lowpass(highpass(ir, 250), dark); ir /= np.sqrt((ir ** 2).sum())
    m = len(x) + n; y = np.fft.irfft(np.fft.rfft(x, m) * np.fft.rfft(ir, m), m)
    d = np.zeros(m); d[:len(x)] = x
    return d + y * lin(wet)


@sound("howl", like="cry", up=-3, kind="call", bus="World", spread=0.04)
def howl():
    """Wolves over the woods: one begins, another answers lower."""
    a = gen("howl_4", 0.2, 5.0, 220, 3500, 0.4, 0.8, 12); b = gen("howl_2", 0.4, 3.2, 260, 3500, 0.2, 0.5, 12); c = gen("howl_3", 0.3, 3.0, 260, 3500, 0.2, 0.4, 12); d = gen("howl_1", 0.8, 4.0, 220, 3500, 0.1, 0.4, 12)
    return [fade(norm(far(lay(6.4, *L), 2.4, -7, 1800), 0), 0.01, 0.6) for L in (
        ((a, 0, 0), (rate(b, 0.94), 2.1, -5)), ((b, 0, 0), (rate(c, 0.88), 1.6, -4), (rate(a, 1.06), 2.4, -7)), ((d, 0, 0), (c, 2.2, -5)), ((rate(c, 0.92), 0, 0), (rate(b, 1.05), 1.9, -5)))]


@sound("gull", kind="call", bus="World", spread=0.07)
def gull():
    """A herring gull."""
    return [lowpass(gen("gull_%d" % n, t0, t1, 700, 7000, 0.04, 0.15, 14), 5500) for n, t0, t1 in ((1, 0.45, 1.95), (2, 0.6, 1.8), (3, 0.3, 2.5), (4, 0.75, 1.9))]


@sound("geese", like="gull", up=2, kind="call", bus="World", spread=0.05)
def geese():
    """Geese going over."""
    A = [gen("geese2_1", 0.3, 5.9, 600, 5500, 0.8, 1.2, 14), gen("geese2_2", 0.2, 5.9, 600, 5500, 0.8, 1.2, 14), gen("geese_2", 1.0, 7.5, 450, 5000, 0.8, 1.5, 14)]
    return [fade(norm(far(lay(7.5, (rate(A[i], v), 0, 0), (rate(A[j], w), 0.9, -6)), 1.2, -12, 3000), 0), 0.8, 2.0) for i, v, j, w in ((0, 0.9, 1, 0.8), (1, 0.85, 2, 1.0), (2, 0.95, 0, 0.8), (0, 0.8, 2, 0.9))]


@sound("crow", kind="call", bus="World", spread=0.06)
def crow():
    """A crow."""
    return [gen("crow_3", 0.15, 1.75, 380, 5500, 0.03, 0.2, 14), gen("crow_1", 0.5, 1.0, 380, 5500, 0.03, 0.12, 14), gen("crow_3", 0.15, 0.95, 380, 5500, 0.03, 0.12, 14), rate(gen("crow_3", 0.5, 1.75, 380, 5500, 0.03, 0.2, 14), 1.06)]


@sound("raven", kind="call", bus="World", spread=0.05)
def raven():
    """A raven: deeper, slower."""
    return [rate(gen("raven_4", a, b, 450, 4500, 0.03, 0.12, 14), 0.72) for a, b in ((0.35, 1.25), (0.9, 1.5), (1.65, 2.85), (0.35, 0.72))]


@sound("blackbird", kind="call", bus="World", spread=0.04)
def blackbird():
    """A blackbird's phrases, and two of a warbler's."""
    return [gen(n, a, b, 1100, 7600, 0.02, 0.15, 14) for n, a, b in (("blackbird_2", 0.15, 2.45), ("blackbird_1", 0.1, 1.95), ("blackbird_3", 0.1, 1.85), ("blackbird_4", 0.2, 1.7), ("cuckoo_2", 0.7, 3.1), ("cuckoo_1", 0.2, 2.45))]


@sound("warbler", kind="call", bus="World", spread=0.04)
def warbler():
    """Small singers in the wood."""
    return [gen(n, a, b, 1400, 7600, 0.02, 0.15, 14) for n, a, b in (("cuckoo_3", 0.2, 1.9), ("cuckoo_4", 0.2, 2.9), ("owl_2", 0.4, 4.2), ("owl_1", 0.4, 2.4), ("cuckoo_3", 2.6, 4.3), ("owl_3", 0.3, 4.4))]


@sound("wolf", kind="voice")
def wolf():
    """A wolf at you: a snarl; hurt, a yelp."""
    L = [("wolfsnarl_1", 0.5), ("wolfsnarl_3", 0.5), ("wolfsnarl_4", 0.6), ("wolfsnarl_2", 0.5), ("yelp_3", 0.32)]
    return [fade(ref_onset(gen(n, *loudest(n, sec, 1, 400)[0], 220, 7000, 0.005, 0.15), -10), 0.008, 0.12) for n, sec in L]


@sound("boar", kind="voice")
def boar():
    """A boar: snorts, and a squeal."""
    P = S + "flesh/ref/cut/"
    e = sorted(events(P + "piggrumble_3.wav", -18, 0.08, 0.1, 150), key=lambda q: -q[2])[:3]
    L = [norm(fade(highpass(rate(_raw(P + "piggrumble_3.wav")[int(a * SR):int(min(b, a + 0.45) * SR)], 0.85), 110), 0.006, 0.08), 0) for a, b, _ in e]
    L.append(gen("squeal_4", *loudest("squeal_4", 0.5, 1, 500)[0], 350, 6500, 0.01, 0.12))
    L.append(gen("squeal_3", 0.2, 0.75, 350, 6500, 0.01, 0.12))
    return L


@sound("bear", kind="voice")
def bear():
    """A bear: a long low growl out of a big chest."""
    return [norm(shelf(gen(n, a, b, 90, 6000, 0.03, 0.3), 900, 14), 0) for n, a, b in (("bear2_4", 0.05, 1.4), ("bear2_6", 1.85, 2.6), ("bear2_3", 1.0, 2.2), ("bear_3", 0.35, 1.5), ("bear_4", 0.7, 1.6))]


@sound("deer", kind="voice")
def deer():
    """A deer in fright: a short bleat."""
    return [ref_onset(rate(gen(n, a, b, 250, 5000, 0.01, 0.1), r), -12) for n, a, b, r in (("deercry_1", 0.5, 0.86, 0.72), ("deer_1", 0.42, 0.9, 1.0), ("deercry_3", 0.7, 1.1, 0.66), ("deer_3", 1.5, 2.0, 1.0), ("deer_2", 0.92, 1.4, 1.05))]


# ================================================================ the sea and fishing

SH = S + "ships/ref/cut/"


def thole(i):
    """The oar's loom working against its pin."""
    x = _raw(S + "world/ref/tree_creak/tree_creak.flac"); e = events(S + "world/ref/tree_creak/tree_creak.flac", -20, 0.2, 0.2, 300)
    a, b, _ = e[i % len(e)]
    return norm(fade(band(rate(x[int(a * SR):int((a + 0.4) * SR)], 1.3), 300, 3000), 0.03, 0.15), 0)


@sound("oar", kind="soft", spread=0.06)
def oar():
    """One stroke: the blade in, the pull, the drip; the loom creaks."""
    A = ["oar_slow_2", "oar_slow_5", "oar_slow_4", "oar_quick_4", "oar_slow_1", "oar_quick_3"]
    return many(6, lambda i: lay(1.2, (highpass(ref(SH + A[i] + ".wav", -40), 160), 0, 0), (thole(i), 0.05, -17)))


@sound("oars", like="oar", up=3, kind="soft", spread=0.04)
def oars():
    """A crew's stroke: many blades, never quite together."""
    A = ["oar_quick_%d" % i for i in (1, 2, 3, 4, 5)] + ["oar_slow_%d" % i for i in (1, 2, 4, 5)]
    def one(i):
        r = np.random.default_rng(i); L = []
        for j in range(6):
            x = highpass(ref(SH + A[(i * 2 + j) % len(A)] + ".wav", -40), 160)
            L.append((rate(x, r.uniform(0.9, 1.12)), r.uniform(0, 0.11), -r.uniform(0, 5)))
        return fade(lay(1.45, *L, (thole(i), 0.05, -12), (thole(i + 1), 0.11, -14)), 0.005, 0.3)
    return many(4, one)


@sound("sfill", kind="soft")
def sfill():
    """The sail fills: wool takes the wind, once, and stands."""
    A = ["flag_6", "flag_8", "flag_4", "flag_3a"]
    return many(4, lambda i: lay(1.1, (rate(ref(SH + A[i] + ".wav", -40), 0.8)[:int(1.05 * SR)], 0, 0), (fade(rate(ref(SH + "luff_%d.wav" % (1 + i), -40), 0.7), 0.05, 0.3), 0.15, -7), (thole(i), 0.4, -20)))


@sound("sflap", kind="soft")
def sflap():
    """The sail slack and flapping."""
    return many(6, lambda i: fade(rate(highpass(ref(SH + "luff_%d.wav" % (3, 5, 7, 8, 1, 4)[i], -40), 90), (0.9, 0.85, 1, 0.95, 0.9, 0.8)[i]), 0.01, 0.15))


@sound("shove", kind="soft")
def shove():
    """The keel off the sand: a long scrape, water taking her."""
    def one(i):
        g = np.concatenate([grit(i + j, 0.28, 250, 3000, 0.05) for j in range(4)]); g = g[:int(1.0 * SR)] * swell(1.0, 0.3, 1)[:int(1.0 * SR)]
        w = highpass(ref(glob.glob(S + "world/ref/beach_waves/wave_0%d*.flac" % (1 + i))[0]), 200)[:int(1.4 * SR)]
        return fade(lay(1.7, (norm(g, 0), 0, -2), (fade(w, 0.2, 0.7), 0.3, -4), (thole(i), 0.1, -9)), 0.01, 0.5)
    return many(3, one)


@sound("wave", kind="long", bus="World", spread=0.08)
def wave():
    """A wave comes in, breaks small, and runs back through the sand."""
    P = sorted(glob.glob(S + "world/ref/beach_waves/wave_*.flac"))
    def one(i):
        x = _raw(P[i % 4]); x = rate(x, (0.8, 0.86, 0.75, 0.9, 1.0, 0.95)[i])
        return norm(lowpass(highpass(fade(x, 0.25, 0.9), 90), 7500), 0)
    return many(6, one)


@sound("fcast", kind="soft")
def fcast():
    """The cast: the rod's whip through the air, the line running after."""
    P = S + "fishing/ref/bsb_rope_water/bsb_18%d.ogg"
    return many(4, lambda i: lay(0.9, (whoosh(SWING[0], (1.6, 1.75, 1.5, 1.85)[i], 0.24, 500, 7000, 0.45), 0, 0), (fade(band(ref(P % (18, 19, 20, 18)[i], -30), 700, 6000)[:int(0.6 * SR)], 0.08, 0.4), 0.16, -12)))


@sound("plop", kind="soft")
def plop():
    """The float lands."""
    e = [q for q in events(S + "runes/ref/bsb_drops_bowls/bsb_1385.flac", -22, 0.2, 0.05, 200)]
    def one(i):
        s, b, _ = sorted(e, key=lambda q: -q[2])[i % len(e)]
        d = piece(S + "runes/ref/bsb_drops_bowls/bsb_1385.flac", s, s + 0.35, 0.001, 0.2)
        x = highpass(ref(SP[5 if i % 2 else 0], -14), 500)[:int(0.25 * SR)]
        return lay(0.42, (rate(d, 0.8 + 0.06 * i), 0, 0), (fade(x, 0.001, 0.2), 0, -7))
    return many(4, one)


@sound("fland", kind="soft")
def fland():
    """A fish on the bank: it slaps, twice."""
    def one(i):
        a = highpass(ref(F + "slap_%02d.wav" % (9, 10, 20)[i], -16), 300); w = band(ref(F + "splat_%d.wav" % (3, 4, 5)[i], -20), 200, 4500)
        return fade(lay(0.62, (strike(w, 0.15), 0, 0), (a, 0, -4), (strike(ref(F + "lowpunch_%d.wav" % (2 + i)), 0.05), 0.0, -4), (a, 0.17 + 0.02 * i, -7), (strike(w, 0.08), 0.17 + 0.02 * i, -7), (a, 0.3 + 0.03 * i, -12)), 0.0005, 0.1)
    return many(3, one)


# ================================================================ weather and place

def steady(x, sec=0.6):
    """Its loudness evened out slowly, so that a loop has no lump that comes back."""
    e = frames(np.pad(x, int(sec * SR / 2), "reflect"), sec, 0.01); t = np.arange(len(x)) / SR
    g = np.interp(t, np.arange(len(e)) * 0.01, 1 / np.maximum(e, e.mean() * 0.2)); g = g / g.mean()
    return x * g


def soft(x, over=1.6, rounds=3):
    """A loop without its snaps: in each of four bands whatever stands more than `over` times above its own 80 ms for a millisecond or two is pressed down to that; the rustle itself is left."""
    n = len(x); X = np.fft.rfft(x); f = np.fft.rfftfreq(n, 1 / SR); edge = (0, 2200, 3600, 5600, SR); y = np.zeros(n)
    def ring(v, sec): k = max(3, int(sec * SR) | 1); w = np.hanning(k + 2)[1:-1]; return np.convolve(np.r_[v[-k:], v, v[:k]], w / w.sum(), "same")[k:-k]      # the end goes over into the beginning
    for lo, hi in zip(edge, edge[1:]):
        b = np.fft.irfft(X * ((f >= lo) & (f < hi)), n)
        for _ in range(rounds):
            quick = np.sqrt(ring(b * b, 0.0015)); slow = np.exp(ring(np.log(quick + 1e-7), 0.08)); g = np.minimum(1, over * slow / (quick + 1e-9)); b = b * ring(g, 0.001)
        y += b
    return y


def bed(x, cross=1.2): return norm(loop(x, cross), -1.5)


@sound("wind", kind="bed", bus="World", loop=1)
def wind():
    """A real strong wind, far off, its gusts evened."""
    x = _raw(S + "weather/ref/bsb_wind/bsb_0146.ogg")
    x = x[int(6 * SR):int(36 * SR)]
    return [bed(steady(band(x, 90, 1400), 1.2), 3.0)]


@sound("leaves", kind="bed", bus="World", loop=1)
def leaves():
    """Real leaves moving, three layers of two trees; the twigs that snap in the recordings are pressed down, or it crackles."""
    a, b = (_raw(W + "tree_shaking_branches_0%d.wav" % i) for i in (1, 2))
    n = int(15 * SR); y = np.zeros(n)
    r = np.random.default_rng(5)
    for src in (a, b):
        s = steady(band(src, 1500, 9500), 0.35)[int(0.3 * SR):-int(0.3 * SR)]
        t = 0
        while t < n:                                      # grains a second and more long, laid over one another
            m = int(r.uniform(1.2, 2.2) * SR); m = min(m, len(s) - 1); o = int(r.uniform(0, len(s) - m)); g = s[o:o + m] * np.hanning(m)
            i = np.arange(t, t + m) % n; y[i] += g; t += m // 3
    return [norm(soft(y), -1.5)]


@sound("brook", kind="bed", bus="World", loop=1)
def brook():
    """Water stirred by hand in many layers: a small stream over stones."""
    s = band(_raw(STIR), 350, 6000); n = int(14 * SR); y = np.zeros(n); r = np.random.default_rng(9)
    s = steady(s, 0.4)
    for v in (0.8, 1.0, 1.25, 0.7):
        q = rate(s, v); t = 0
        while t < n:
            m = int(r.uniform(1.0, 2.4) * SR); o = int(r.uniform(0, len(q) - m)); i = np.arange(t, t + m) % n; y[i] += q[o:o + m] * np.hanning(m); t += m // 2
    return [norm(y, -1.5)]


@sound("wash", kind="bed", bus="World", loop=1)
def wash():
    """The sea lying behind the waves: many real waves over one another, far out."""
    P = [lowpass(highpass(_raw(p), 70), 2600) for p in sorted(glob.glob(S + "world/ref/beach_waves/wave_*.flac"))]
    n = int(18 * SR); y = np.zeros(n); r = np.random.default_rng(11); t = 0; k = 0
    while t < n * 3:
        x = rate(P[k % 4], r.uniform(0.6, 0.95)); x = x / np.sqrt((x ** 2).mean()) * np.hanning(len(x)); i = np.arange(t, t + len(x)) % n; y[i] += x; t += int(r.uniform(0.35, 0.75) * SR); k += 1
    return [norm(y, -1.5)]


@sound("hull", kind="bed", bus="World", loop=1)
def hull():
    """Water along the boards: laps and gurgles (soundbox), real water stirred under them."""
    a = band(_raw(GEN + "hullwater_1.wav"), 150, 6000); b = band(_raw(GEN + "hullwater_2.wav"), 150, 6000)
    n = int(14 * SR); y = np.zeros(n); r = np.random.default_rng(13)
    for s, g in ((steady(a, 0.8), 1.0), (steady(b, 0.8), 1.0), (steady(band(_raw(STIR), 200, 2500), 0.5), 0.5)):
        s = s / np.sqrt((s ** 2).mean()); t = int(r.uniform(0, 1) * SR); end = t + n
        while t < end:
            m = min(int(r.uniform(2.0, 3.6) * SR), len(s) - 1); o = int(r.uniform(0, len(s) - m)); i = np.arange(t, t + m) % n; y[i] += g * s[o:o + m] * np.hanning(m); t += m // 2
    return [norm(y, -1.5)]


@sound("fire", kind="bed", bus="World", loop=1)
def fire():
    """A real fire's breath, without its cracks (those are laid on it one by one)."""
    x = _raw(S + "runes/ref/bsb_fire_heart/bsb_3322.ogg")
    y = _raw(S + "runes/ref/bsb_fire_heart/bsb_1340.ogg")
    s = steady(band(y if len(y) > len(x) else x, 60, 1800), 0.25)
    n = int(12 * SR); z = np.zeros(n); r = np.random.default_rng(17); t = 0
    while t < n * 2:
        m = min(int(r.uniform(1.0, 2.0) * SR), len(s) - 1); o = int(r.uniform(0, len(s) - m)); i = np.arange(t, t + m) % n; z[i] += s[o:o + m] * np.hanning(m); t += m // 2
    return [norm(z, -1.5)]


@sound("crackle", kind="soft", bus="World", spread=0.1)
def crackle():
    """Sparks: dry wood letting go."""
    L = []
    for i in range(10):
        x = highpass(ref(D + "wood_cracking_0%d.ogg" % (1 + i % 4), -10), 900 + 150 * (i % 3))
        L.append(strike(rate(x, 1 + 0.12 * (i % 5 - 2)), 0.012 + 0.006 * (i % 4))[:int(0.08 * SR)])
    return L


@sound("pop", kind="soft", bus="World", spread=0.1)
def pop():
    """A log pops."""
    return many(5, lambda i: strike(highpass(ref(W + "ax_hit_log_0%d.wav" % (1 + i), -14), 350), 0.03)[:int(0.12 * SR)])


@sound("drop", kind="soft", bus="World", spread=0.1)
def drop():
    """Drops in the cave: real ones, with the cave's own answer."""
    P = S + "runes/ref/bsb_drops_bowls/bsb_1385.flac"
    e = sorted(events(P, -30, 0.2, 0.03, 300), key=lambda q: -q[2])
    return many(6, lambda i: fade(far(rate(piece(P, e[i % len(e)][0], e[i % len(e)][0] + 0.3, 0.001, 0.15), 0.85 + 0.08 * (i % 5)), 1.8, -6, 3000, i), 0.0005, 0.5))


RAIN = S + "weather/ref/bsb_rain/"


def rain_loop(name, t0, sec, lo=120, hi=12000):
    x = _raw(RAIN + name)[int(t0 * SR):int((t0 + sec + 3) * SR)]
    return steady(band(x, lo, hi), 1.0)


def quietest(name, sec):
    """Where in a long recording that many seconds are the most even (no car, no thunder)."""
    x = highpass(_raw(RAIN + name), 150); e = db(frames(x, 0.1, 0.05)); w = int(sec / 0.05)
    v = [e[i:i + w].std() + 0.02 * abs(np.median(e[i:i + w]) - np.median(e)) for i in range(20, len(e) - w - 20, 20)]
    return (20 + int(np.argmin(v)) * 20) * 0.05


for _n, _f, _lo, _hi, _d in (("rainL", "bsb_1289.flac", 250, 9000, "Light rain, twenty seconds before it comes round."), ("rainM", "bsb_1019.flac", 150, 10000, "Rain."), ("rainH", "bsb_0740.flac", 90, 11000, "Hard rain."), ("rainW", "bsb_1290.flac", 200, 11000, "Rain on water.")):
    def _rain(f=_f, lo=_lo, hi=_hi): return [bed(rain_loop(f, quietest(f, 23), 20, lo, hi), 2.5)]
    _rain.__doc__ = _d
    sound(_n, kind="bed", loop=1)(_rain)


@sound("thunder", kind="long", bus="World")
def thunder():
    """Thunder: seven rolls, two of them near."""
    P = S + "weather/ref/bsb_thunder/bsb_%d.flac"; Q = S + "runes/ref/bsb_thunder_falls/bsb_%d.flac"
    L = []
    for p in [P % i for i in (2718, 3113, 3114, 3115, 3116)] + [Q % 3181, Q % 3183]:
        x = _raw(p); x = trim(x, -34, 0.05, 0.5)[:int(11 * SR)]
        L.append(norm(fade(highpass(x, 35), 0.03, 2.0), 0))
    return L


# ================================================================ a quest given, a quest done: played, by the band of the songs

def played(sec, seed, f, hall=1.6):
    """A few bars by the band: `f` writes them; what rings out is kept."""
    import band
    q = band.Song("jingle", 96, int(np.ceil(sec / 2.5)) + 3, seed=seed); f(q); x = q.mix(hall=hall, dark=3600, loud=-24, report=False)[:int(sec * SR)]
    return fade(x, 0.0, 0.9)


@sound("questnew", like="rise", up=1, kind="long")
def questnew():
    """Something is asked of him: a harp takes two steps up and stays there, unfinished, a horn far off holding under it. No bells."""
    T = [("D4:e A4:e D5:h", "D3:h.", "A3:h."), ("D4:e G4:e C5:h", "C3:h.", "G3:h."), ("A3:e E4:e A4:h", "A2:h.", "E3:h."), ("E4:e A4:e E5:h", "A2:h.", "A3:h.")]
    def one(i):
        def f(q):
            q.part("harp", 0, -0.15, -8); q.part("horn", -7, 0.25, -4); q.part("low", -9, 0, -6)
            a, b, c = T[i]; q.play("harp", "harp", a, 1, 0.84, tj=0.004); q.play("horn", "horn", c, 1, 0.72, shape=(0.5, 0.5)); q.play("low", "cellos", b, 1, 0.74, shape=(0.5, 0.5))
        return played(3.4, 300 + i, f)
    return [one(i) for i in range(4)]


@sound("questdone", like="rise", up=2, kind="long")
def questdone():
    """Something is done: the same steps, now all the way home, horn and strings opening under the last note, one soft stroke of a drum."""
    T = [("D4:e A4:e D5:e F#5:e A5:h.", "D3:h D3:h.", "A3:h F#4:h."), ("D4:e G4:e B4:e D5:e G5:h.", "G2:h G2:h.", "B3:h D4:h."), ("A3:e E4:e A4:e C#5:e E5:h.", "A2:h A2:h.", "C#4:h E4:h."), ("D4:e A4:e E5:e D5:e A5:h.", "D3:h D3:h.", "A3:h D4:h.")]
    def one(i):
        def f(q):
            q.part("harp", 0, -0.15, -8); q.part("horn", -5, 0.25, -4); q.part("low", -8, 0, -6); q.part("vl", -9, -0.3, -5); q.part("drum", -6, 0, -8)
            a, b, c = T[i]; q.play("harp", "harp", a, 1, 0.84, tj=0.004); q.play("horn", "horn", c, 1, 0.76, shape=(0.4, 0.5)); q.play("low", "cellos", b, 1, 0.76, shape=(0.4, 0.5))
            q.play("vl", "violins", "r:h " + a.split()[-1].replace("5", "4"), 1, 0.76, shape=(0.4, 0.5)); q.hit("drum", "warsoft", 2.0, 0.78)
        return played(4.2, 320 + i, f)
    return [one(i) for i in range(4)]


@sound("crack", like="break", up=3, kind="heavy")
def crack():
    """The last fibres of a trunk let go: a crack like a shot, then the splinters."""
    P = ("crack02.mp3.flac", "crack06.mp3.flac", "crack04.mp3.flac", "crack08.mp3.flac")
    def one(i):
        c = highpass(ref(glob.glob(S + "flesh/ref/oga_wood_cracks/**/" + P[i], recursive=True)[0], -16), 160); k = highpass(ref(W + "large_branch_cracking.wav", -16), 180); t = highpass(ref(D + "wood_cracking_0%d.ogg" % (1 + i % 4), -18), 500)
        return lay(1.1, (strike(rate(c, (0.82, 0.9, 0.78, 0.86)[i]), 0.35, 0.03), 0, 0), (strike(rate(k, (0.9, 1.05, 0.8, 1.0)[i]), 0.5, 0.05), 0.004, -4), (strike(t, 0.4, 0.1), (0.11, 0.16, 0.09, 0.2)[i], -9), (strike(rate(t, 1.2), 0.3), (0.3, 0.38, 0.26, 0.44)[i], -14))
    return many(4, one)


# ================================================================ the winter ice

def through_ice(x, metres, thick=0.4, more=None):
    """What a crack becomes on its way through a sheet of ice: the sheet bends, and its high tones run ahead of its low ones (a floating plate's own law,
    a wave's speed goes as the root of its pitch). So a click far off arrives as a tone that falls: that is how a frozen lake sings."""
    c = (9e9 * thick ** 3 / 12 / 0.91 / (917 * thick)) ** 0.25
    sec = metres / (2 * np.sqrt(2 * np.pi * 45) * c)                   # when 45 Hz comes in
    n = len(x) + int((sec + 0.1) * SR) if more is None else int(more * SR)
    m = int(2 ** np.ceil(np.log2(n * 2)))
    w = 2 * np.pi * np.fft.rfftfreq(m, 1 / SR)
    y = np.fft.irfft(np.fft.rfft(x, m) * np.exp(-1j * metres * np.sqrt(w) / c) * np.exp(-w / (2 * np.pi) * metres / 9e6), m)
    return y[:n]


def bend(x, speed):
    """Played at a speed that changes on the way: `speed` of 0..1, how far it has come."""
    n = len(x); u = np.linspace(0, 1, n); at = np.concatenate([[0], np.cumsum(speed(u))])
    m = int(np.searchsorted(at, n - 1))
    return np.interp(at[:m], np.arange(n), x)


CRACKS = ("crack02.mp3.flac", "crack06.mp3.flac", "crack04.mp3.flac", "crack08.mp3.flac")
@lru_cache(None)
def snap(i):
    """The first few thousandths of a recorded crack: hard and dry, no wood left in it."""
    x = highpass(ref(glob.glob(S + "flesh/ref/oga_wood_cracks/**/" + CRACKS[i % 4], recursive=True)[0], -12), 900)
    return norm(strike(x[:int(0.03 * SR)], 0.0035), 0)


def ticks(sec, many_, seed, near=6, far_=60, thick=0.08, grow=1.0, lo=500, hi=11000):
    """Small cracks running through thin ice, each from its own place; `grow` over 1: they come thicker and thicker."""
    r = np.random.default_rng(seed); y = np.zeros(int((sec + 0.5) * SR))
    for k in range(many_):
        t = sec * r.random() ** (1 / grow); d = near + (far_ - near) * r.random() ** 2
        q = through_ice(rate(snap(int(r.integers(4))), 0.8 + 0.9 * r.random()), d, thick, 0.35) * lin(-16 * r.random()) * (near / d) ** 0.3
        i = int(t * SR); q = q[:len(y) - i]; y[i:i + len(q)] += q
    return norm(band(y, lo, hi), 0)


@sound("icecreak", like="creak", up=2, kind="soft", spread=0.03)
def icecreak():
    """Thin ice under a foot: it groans upward as it bends, small cracks run out through it."""
    def one(i):
        r = np.random.default_rng(40 + i); sec = (0.75, 0.9, 0.65, 0.82)[i]; n = int(sec * SR); p = np.zeros(n + int(0.1 * SR))
        t = 0.0                                                         # it sticks and slips, faster and faster
        while t < sec - 0.02:
            u = t / sec; q = snap(int(r.integers(4)))[:int(0.012 * SR)] * (0.5 + 0.5 * r.random()) * np.sin(np.pi * min(1, u * 1.15 + 0.06)) ** 0.7
            k = int(t * SR); p[k:k + len(q)] += q; t += (1 / (38 + 85 * u ** 1.4)) * (0.75 + 0.5 * r.random())
        g = sum(bell(band(p, f * 0.8, f * 1.25), f, 6, 0.4) * a for f, a in ((430, 1.0), (980, 0.8), (1720, 0.6), (2900, 0.4)))     # the sheet's own tones
        g = bend(through_ice(g, 9, 0.08, sec + 0.3), lambda u: 0.72 + 0.75 * u)      # and all of it rises
        return fade(lay(sec + 0.35, (norm(g, 0), 0, 0), (ticks(sec, 16, 60 + i, 6, 45, 0.08, 1.6, 900), 0.03, -4)), 0.004, 0.2)
    return many(4, one)


@sound("icecrack", like="hit", up=-1, kind="blow", spread=0.04)
def icecrack():
    """The last warning: a crack like a whip, and it runs away through the ice."""
    def one(i):
        a = snap(i); b = highpass(ref(glob.glob(S + "flesh/ref/oga_wood_cracks/**/" + CRACKS[(i + 1) % 4], recursive=True)[0], -14), 420)
        run = through_ice(a, (70, 110, 90, 140)[i], 0.1, 0.8)
        return fade(lay(1.0, (a, 0, 0), (strike(rate(b, 1.35), 0.09), 0.0005, -3), (norm(band(run, 200, 9000), 0), 0.002, -5), (ticks(0.5, 22, 80 + i, 10, 90, 0.08, 0.6), 0.02, -9)), 0.0003, 0.25)
    return many(4, one)


@sound("icebreak", like="hit", up=1, kind="heavy", spread=0.05)
def icebreak():
    """The ice gives way: two cracks, plates of it breaking over one another, and the water taking him."""
    def one(i):
        a = snap(i); b = highpass(ref(glob.glob(S + "flesh/ref/oga_wood_cracks/**/" + CRACKS[(i + 2) % 4], recursive=True)[0], -14), 300)
        sp = highpass(ref(SP[(4, 1, 3, 0)[i]], -16), 90)[:int(1.3 * SR)]; low = strike(lowpass(ref(F + "meat_%d.wav" % (1 + i), -14), 420), 0.22)
        e = stirs(); s0 = e[(i * 5 + 2) % len(e)][0]; w = band(_raw(STIR)[int(s0 * SR):int((s0 + 1.1) * SR)], 200, 4000)
        return fade(lay(1.9, (a, 0, 0), (strike(rate(b, 1.15), 0.16), 0.001, -1), (rate(snap(i + 1), 0.8), 0.07, -3), (ticks(0.55, 60, 100 + i, 3, 25, 0.1, 0.7), 0.02, -5),
            (fade(sp, 0.004, 0.6), 0.09, -1), (low, 0.09, -4), (norm(w * swell(len(w) / SR, 0.2, 1.0)[:len(w)], 0), 0.45, -9)), 0.0003, 0.4)
    return many(4, one)


@sound("icecut", like="chop", up=-1, kind="blow", spread=0.06)
def icecut():
    """An axe into thick ice: a short dead bite, no ring of wood, splinters skating off."""
    def one(i):
        k = strike(band(ref("impactMining_00%d.ogg" % (i % 3)), 160, 5200), 0.045); a = strike(rate(snap(i), 0.7), 0.02)
        low = strike(lowpass(ref(F + "lowpunch_%d.wav" % (4, 6, 2, 8, 9)[i]), 380), 0.07)
        return fade(lay(0.6, (rate(k, (0.85, 0.95, 0.78, 0.9, 1.0)[i]), 0, 0), (a, 0, -2), (low, 0, -4), (ticks(0.26, 20, 120 + i, 2, 10, 0.3, 0.7, 1800, 14000), 0.012, -9)), 0.0003, 0.2)
    return many(5, one)


@sound("icesing", like="owl", up=-6, kind="call", bus="World", spread=0.06)
def icesing():
    """A frozen lake sings: somewhere far out it cracks from the cold, and the tone comes falling in through the ice, once more from the other shore."""
    def one(i):
        r = np.random.default_rng(140 + i); d = (2600, 4200, 3300, 5200, 1900)[i]; h = (0.45, 0.6, 0.35, 0.5, 0.4)[i]
        c = snap(i); L = [(through_ice(c, d, h), 0, 0), (through_ice(rate(c, 0.8), d * 1.45, h), 0.12, -7), (through_ice(rate(c, 1.1), d * 2.1, h), 0.3, -13)]
        if i % 2: L.append((through_ice(snap(i + 1), d * 0.8, h), 1.1 + r.random(), -8))
        L = [(norm(shelf(band(x, 70, 3200), 700, -10), 0), t, g) for x, t, g in L]
        return fade(norm(far(lay(7.0, *L), 2.6, -5, 1600, 9 + i), 0), 0.02, 1.8)
    return many(5, one)


# ================================================================ the longest shadow

@sound("passes", like="thunder", up=-2, kind="call", bus="World", spread=0.02)
def passes():
    """The longest shadow goes by below: a pressure that comes, leans on him and goes; two deep tones that beat slowly against each other, water moved
    in one piece, and once a voice so low that it is hardly one. Nearly all of it under 110 Hz; a little lies higher, for small loudspeakers."""
    def one(i):
        r = np.random.default_rng(160 + i); sec = (11.0, 12.5, 10.0)[i]; n = int(sec * SR); t = np.arange(n) / SR; u = t / sec
        f = (37, 34, 40)[i] * (1 + 0.10 * np.sin(np.pi * u) - 0.16 * u); a = 2 * np.pi * np.cumsum(f) / SR; b = 2 * np.pi * np.cumsum(f * 1.018 + 0.35) / SR
        tone = sum((np.sin(k * a + k) + 0.8 * np.sin(k * b)) * lin(g) for k, g in ((1, 0), (2, -5), (3, -12), (4, -19)))
        hill = np.sin(np.pi * np.clip(u, 0, 1) ** 0.8) ** 1.7
        x = lowpass(r.standard_normal(n), 95, 3); x = x * (0.6 + 0.4 * np.sin(2 * np.pi * 0.31 * t + i)); x = highpass(x, 24)
        g = gen("bear2_4", 0.05, 1.4, 90, 2500, 0.1, 0.4); g = lowpass(rate(g, 0.21), 150, 3); g = g * swell(len(g) / SR, 0.4, 1.2)[:len(g)]
        sea = _raw(STIR); k = int(r.integers(2, 8)) * SR; sea = lowpass(rate(sea[k:k + 4 * SR], 0.33), 170, 5); sea = sea[:n] * swell(len(sea) / SR, 0.45, 1.3)[:len(sea)][:n]
        return fade(norm(lay(sec, (norm(tone * hill, 0), 0, 0), (norm(x * hill, 0), 0, -4), (norm(g, 0), sec * 0.4, -3), (norm(sea, 0), 0.3, -11)), 0), 0.6, 1.5)
    return many(3, one)


# ================================================================ the boar against a tree

@sound("trunkhit", like="big", up=1, kind="heavy", spread=0.05)
def trunkhit():
    """A heavy beast runs its head into a standing trunk: the body's dull weight, the trunk's low answer, and the whole crown shivers."""
    def one(i):
        body = strike(lowpass(ref(S + "runes/ref/bsb_thunder_falls/bsb_245%d.flac" % (3, 5, 3, 5)[i], -14), 700), 0.22, 0.02); p = strike(lowpass(ref("impactPunch_heavy_00%d.ogg" % i, -14), 500), 0.14)
        k = strike(band(rate(ref(W + "tree_chop_ax_0%d.wav" % (1, 6, 3, 8)[i], -20), 0.62), 70, 900), 0.2, 0.03)
        leaf = _raw(W + "tree_shaking_branches_0%d.wav" % (1 + i % 2)); a = int((1.2, 2.6, 3.4, 0.6)[i] * SR); leaf = norm(highpass(leaf[a:a + int(1.5 * SR)], 900), 0)
        t = np.arange(len(leaf)) / SR; leaf = leaf * swell(len(leaf) / SR, 0.07, 1.3)[:len(leaf)] * (0.72 + 0.28 * np.sin(2 * np.pi * (7.5 - 1.5 * t) * t))      # it shivers, and comes to rest
        hit_ = lay(1.7, (body, 0, 0), (p, 0, -2), (k, 0.002, -1)); leaf = leaf * lin(loud50(hit_) - 13 - loud50(leaf))
        return fade(hit_ + lay(1.7, (leaf, 0.05, 0)), 0.0005, 0.3)
    return many(4, one)


# ================================================================ the farm

def tremble(x, hz, loud, high, seed=0):
    """A bleat's shake: in loudness (`loud`, 0 to 1) and in pitch (`high`, a share of it), never quite even."""
    n = len(x); t = np.arange(n) / SR; r = np.random.default_rng(seed); p = 2 * np.pi * np.cumsum(hz * (1 + 0.12 * np.sin(2 * np.pi * 1.3 * t + r.random() * 6))) / SR
    y = np.interp(np.clip(np.arange(n) + high * hz ** -1 * SR / 6.28 * np.sin(p), 0, n - 1), np.arange(n), x)
    return y * (1 - loud * (0.5 + 0.5 * np.sin(p + 1.2)))


def calls(L, lo, hi, quiet=12): return [fade(ref_onset(rate(gen(n, a, b, lo, hi, 0.02, 0.15, quiet), r), -24), 0.03, 0.14) for n, a, b, r in L]


@sound("cow", like="boar", up=-4, kind="call", bus="World", spread=0.02)
def cow():
    """A cow lows, at peace."""
    return calls((("cow_1", 0.45, 1.85, 0.9), ("cow_2", 0.55, 1.75, 0.92), ("cow_4", 0.75, 2.45, 0.88), ("cow_6", 0.45, 1.95, 0.94), ("cowlow_1", 0.35, 1.85, 1.0), ("cowlow_4", 0.4, 2.45, 1.0)), 90, 4500)


@sound("cow_start", like="boar", up=-1, kind="voice", bus="World", spread=0.03)
def cow_start():
    """A cow startled: a short grunt through the nose."""
    return [shelf(x, 1100, -7) for x in calls((("cowsnort_5", 2.05, 2.5, 0.82), ("cowsnort_5", 0.38, 0.72, 0.76), ("cowsnort_1", 2.08, 2.5, 0.78), ("cowsnort_6", 1.02, 1.32, 0.76), ("cowsnort_4", 2.25, 2.65, 0.76)), 80, 5500, 10)]


@sound("sheep", like="boar", up=-6, kind="call", bus="World", spread=0.02)
def sheep():
    """A sheep bleats, at peace."""
    L = calls((("sheepstart_2", 0.78, 2.0, 0.86), ("sheepstart_4", 1.48, 2.8, 0.9), ("sheepstart_1", 0.84, 2.0, 0.84), ("sheep_5", 1.3, 3.0, 1.05), ("sheepstart_3", 0.4, 1.6, 0.84)), 200, 6000)
    return [tremble(x, (8.0, 7.2, 8.6, 7.6, 8.2)[i], 0.45, 0.03, i) for i, x in enumerate(L)]


@sound("sheep_start", like="boar", up=-3, kind="voice", bus="World", spread=0.03)
def sheep_start():
    """A sheep startled: one short bleat."""
    return calls((("sheepstart_1", 0.32, 0.72, 1.0), ("sheepstart_2", 0.38, 0.76, 1.0), ("sheepstart_4", 0.3, 0.68, 1.02), ("sheepstart_3", 1.6, 2.35, 1.05)), 220, 6500)


@sound("goat", like="boar", up=-6, kind="call", bus="World", spread=0.02)
def goat():
    """A goat bleats, trembling."""
    L = calls((("goat_1", 0.36, 0.8, 0.82), ("goat_2", 0.5, 1.45, 0.94), ("goat_4", 0.42, 1.0, 0.9), ("goat_5", 2.17, 2.92, 0.9), ("goat_6", 1.75, 2.55, 0.94), ("goat_5", 0.4, 1.0, 0.88)), 200, 6000)
    return [tremble(x, (11, 12, 10.5, 11.5, 12.5, 11)[i], 0.6, 0.055, 10 + i) for i, x in enumerate(L)]


@sound("goat_start", like="boar", up=-3, kind="voice", bus="World", spread=0.03)
def goat_start():
    """A goat startled: short and high."""
    return calls((("goatstart_1", 0.68, 1.04, 0.9), ("goat_5", 2.2, 2.6, 1.2), ("goat_4", 0.44, 0.84, 1.22), ("goat_1", 0.38, 0.72, 1.18)), 220, 6500)


@sound("hen", like="boar", up=-10, kind="call", bus="World", spread=0.02)
def hen():
    """A hen talks to herself while she scratches."""
    L = (("hen_2", 0.55, 2.2, 1.0), ("hen_2", 3.8, 4.8, 1.0), ("hen_5", 1.05, 2.1, 1.0), ("hen_6", 3.1, 4.6, 1.0), ("hen_4", 0.7, 1.6, 1.0), ("hen_3", 1.1, 2.3, 1.04))
    return [fade(norm(rate(gen(n, a, b, 380, 3600, 0.03, 0.2, 18), r), 0), 0.03, 0.2) for n, a, b, r in L]


@sound("hen_start", like="boar", up=-5, kind="voice", bus="World", spread=0.04)
def hen_start():
    """A hen startled: a squawk, and wings."""
    def one(i):
        n, a, b, r = (("henstart_3", 1.12, 1.75, 0.95), ("henstart_2", 1.2, 1.95, 0.9), ("henstart_3", 0.32, 0.82, 0.95), ("henstart_1", 0.55, 1.1, 0.88))[i]
        x = fade(rate(gen(n, a, b, 500, 7000, 0.01, 0.12, 12), r), 0.01, 0.12); w = np.zeros(int(0.5 * SR)); c = highpass(ref(U_cloth(i)), 350)[:int(0.07 * SR)]
        for k in range(5): q = fade(c, 0.012, 0.03) * lin(-k); j = int(k * 0.085 * SR); w[j:j + len(q)] += q
        return lay(max(len(x) / SR, 0.62) + 0.02, (x, 0, 0), (norm(w, 0), 0.08, -10))
    return many(4, one)


# ================================================================ the maker

def closed(x, sec=0.012):
    """A loop whose last sample meets its first: the step between them is spread over 12 ms on either side, or it ticks once a round."""
    x = np.array(x, float); n = int(sec * SR); d = (x[0] - x[-1]) - (x[-1] - x[-2] + x[1] - x[0]) / 2; w = (1 + np.cos(np.linspace(0, np.pi, n))) / 2
    x[:n] -= d / 2 * w; x[-n:] += d / 2 * w[::-1]; return x


def make(names):
    os.makedirs(OUT, exist_ok=True)
    old = json.load(open(os.path.join(GAME, "old", "index.json"), encoding="utf8"))["sounds"]
    ip = os.path.join(OUT, "index.json")
    idx = json.load(open(ip, encoding="utf8")) if os.path.exists(ip) else {"name": "New", "sounds": {}, "music": {}}
    for n in names:
        a = ABOUT[n]; long_ = a["kind"] in ("bed", "long", "call")
        o = old.get(a["like"])
        want = np.mean([loud50(read(os.path.join(GAME, "old", f))) for f in o["f"]]) + db(o["g"]) + a["up"]
        L = [trim(x, -60, 0.0005, 0.005) if a["kind"] not in ("bed",) else x for x in RECIPES[n]()]
        assert all(len(x) and np.isfinite(x).all() for x in L), n
        if a["kind"] == "bed": L = [norm(closed(x) if a["more"].get("loop") else x, -1.5) for x in L]
        else:                                                                 # each as loud as the others, the loudest one's top at -1.5 dB
            v = [loud50(norm(x, 0)) for x in L]; low = min(v)
            L = [norm(x, 0) * lin(low - q - 1.5) for x, q in zip(L, v)]
            for _ in range(3):                                                # too sharp-topped to be as loud as it should without clipping: the tops down
                over = want - np.mean([loud50(x) for x in L])
                if over <= 0.05: break
                goal = np.mean([loud50(x) for x in L]) + over
                L = [limit(x * lin(goal - loud50(x)), max(0.0, float(db(np.abs(x * lin(goal - loud50(x))).max())) + 1.5)) for x in L]
        for f in glob.glob(os.path.join(OUT, n + "_[0-9]*.*")): os.remove(f)
        fs = []
        for i, x in enumerate(L):
            f = "%s_%d.%s" % (n, i, "ogg" if long_ else "mp3")
            write(os.path.join(OUT, f), x, q=4 if a["kind"] == "bed" else 5); fs.append(f)
        got = np.mean([loud50(read(os.path.join(OUT, f))) for f in fs])
        idx["sounds"][n] = dict({"g": round(float(lin(want - got)), 4), "f": fs}, **a["more"])
        print("%-12s %d takes, gain %.3f  %s" % (n, len(fs), idx["sounds"][n]["g"], a["doc"][:90]), flush=True)
        json.dump(idx, open(ip, "w", encoding="utf8"), ensure_ascii=False, indent=1)


# ================================================================ thrown things, great weapons, the crossbow (Angus, GD's list, 2026-12-28)

R2 = "C:/dev/SG/Game Developer/assets/sfx/runes/"          # what the 2D game's studio cut for the runes, from the same free recordings
RC = S + "runes/ref/cut/"
XB = S + "bow/ref/oga_medieval/files/"


def shaken(sec, hz, tail, lo=250, hi=1700, i=0):
    """A shaft or a haft that shivers after it has struck."""
    n = int(sec * SR); t = np.arange(n) / SR
    q = band(ref(D + "wood_misc_0%d.ogg" % (3, 7)[i % 2])[:n], lo, hi); q = norm(np.pad(q, (0, n - len(q))), 0)
    return q * (0.5 + 0.5 * np.sin(2 * np.pi * hz * t)) * np.exp(-t / tail)


def earth(i, r=1.0, lo=70): return strike(band(rate(ref("impactSoft_heavy_00%d.ogg" % (i % 5), -14), r), lo, 1500), 0.08)
def grass(i, r=1.0, tail=0.09): return strike(rate(ref("footstep_grass_00%d.ogg" % (i % 5)), r), tail)


@sound("throw_spear", like="swish", kind="air", spread=0.04)
def throw_spear():
    """A spear leaves the hand: a foot down, the sleeve, and the shaft gone in one long breath of air."""
    def one(i):
        w = whoosh(SWING[0], (1.2, 1.28, 1.13, 1.24)[i], 0.34, 230, 3800, 0.28); a = whoosh(SWING[1], (1.75, 1.85, 1.65, 1.8)[i], 0.3, 900, 6500, 0.3)
        return lay(0.4, (w, 0, 0), (a, 0.03, -8), (norm(highpass(ref(U_cloth(i)), 300)[:int(0.2 * SR)], 0), 0, -9), (grass(i, 1.0, 0.05), 0, -9))
    return many(4, one)


@sound("throw_axe", like="swish", up=1, kind="air", spread=0.04)
def throw_axe():
    """An axe leaves the hand and turns in the air: its swing, then the same air cut again at each turn, farther off each time."""
    def one(i):
        first = norm(fade(highpass(ref(R2 + "axe_throw_a_%d.wav" % (1, 3, 1, 3)[i], -20), 180)[:int(0.16 * SR)], 0.002, 0.07), 0); every = (0.115, 0.108, 0.122, 0.112)[i]
        L = [(first, 0, 0), (norm(highpass(ref(U_cloth(i + 1)), 300)[:int(0.16 * SR)], 0), 0, -10)]
        for k in range(1, 5): L.append((lowpass(whoosh(SWING[k % 2], (1.75, 2.1)[k % 2] - 0.04 * k, 0.11, 350, 5200, 0.45), 5200 - 700 * k), 0.05 + every * k, -6.5 - 3.5 * k))
        return fade(lay(0.62, *L), 0.001, 0.08)
    return many(4, one)


@sound("stick_wood", like="hit", kind="blow", spread=0.05)
def stick_wood():
    """A thrown edge bites into a trunk and stays; the haft shivers."""
    A = ["ax_hit_log_02.wav", "hatchet_chop_tree_01.wav", "ax_hit_log_04.wav", "hatchet_chop_tree_03.wav", "ax_hit_log_06.wav"]
    return many(5, lambda i: lay(0.42, (strike(highpass(ref(W + A[i], -14), 170), 0.09), 0, 0), (strike(band(ref(D + "wood_hit_0%d.ogg" % (5, 8, 5, 8, 5)[i], -16), 130, 1300), 0.07), 0, -4), (shaken(0.34, 23 + 3 * i, 0.1, i=i), 0.02, -11)))


@sound("stick_ground", like="thud", kind="blow", spread=0.06)
def stick_ground():
    """It goes into the turf and stands there."""
    return many(5, lambda i: lay(0.34, (norm(earth(i, 1.35, 190), 0), 0, -3), (norm(strike(highpass(grass(i, 1.1), 300), 0.06), 0), 0, 0), (strike(highpass(ref("footstep_snow_00%d.ogg" % i), 300), 0.03), 0.004, -5), (shaken(0.28, 26 + 3 * i, 0.06, 250, 1200, i), 0.02, -15)))


@sound("stick_flesh", like="hit", up=0.5, kind="hit", spread=0.05)
def stick_flesh():
    """It strikes a body and stays in it: short, deep, no slap."""
    def one(i):
        L = flesh(i + 1, -3, 0.12); L[0] = (L[0][0], 0, -8)
        p = strike(highpass(ref(W + "ax_hit_log_0%d.wav" % (2, 4, 5, 6, 3)[i], -16), 900), 0.02)
        return lay(0.3, *L, (p, 0, -7), (shaken(0.22, 25 + 3 * i, 0.06, 250, 1100, i), 0.02, -18))
    return many(5, one)


@sound("stick_shield", like="block", up=-3, kind="blow", spread=0.05)
def stick_shield():
    """It sits in the boards of a shield: a split knock, the board ringing hollow, the haft wagging."""
    A = ["wood_hit_04.ogg", "wood_misc_03.ogg", "wood_hit_06.ogg", "wood_slam_01.ogg", "wood_hit_04.ogg"]
    def one(i):
        c = strike(highpass(ref(W + "ax_hit_wood_0%d.wav" % (1, 4, 5, 2, 3)[i], -18), 250), 0.07); a = strike(highpass(rate(ref(D + A[i], -16), (1, 1, 1.05, 1, .92)[i]), 170), 0.11)
        return lay(0.42, (c, 0, 0), (a, 0, -1), (strike(ref(D + "wood_cracking_0%d.ogg" % (1 + i % 4), -14), 0.05), 0.006, -10), (shaken(0.3, 21 + 2 * i, 0.09, 300, 1500, i), 0.02, -10))
    return many(5, one)


@sound("pull_loose", like="lay", up=1, kind="soft", spread=0.05)
def pull_loose():
    """Worked loose and taken up again: the wood gives it back with a small creak, then it is in the hand."""
    def one(i):
        c = norm(band(rate(ref(D + "wood_squeak_0%d.ogg" % (1 + i % 2)), (1.0, 0.9, 1.15, 1.05)[i]), 350, 4500), 0); n = int(0.17 * SR); c = c[:n] * np.linspace(0.25, 1, len(c[:n])) ** 1.5
        p = strike(highpass(ref(D + "wood_misc_0%d.ogg" % (8, 3, 8, 3)[i], -16), 250), 0.03)
        return lay(0.42, (fade(c, 0.01, 0.012), 0, -4), (p, 0.165, 0), (norm(highpass(ref(STRAPS[i % 2]), 250)[:int(0.16 * SR)], 0), 0.19, -8))
    return many(4, one)


@sound("shield_stop", like="block", up=-1, kind="blow", spread=0.04)
def shield_stop():
    """His own blow stops dead on a raised shield: a flat, dull knock with nothing after it but the blade springing back. No flesh, no crack, no ring: nothing came of it."""
    A = ["wood_hit_09.ogg", "wood_hit_08.ogg", "wood_hammer_02.ogg", "wood_hit_09.ogg", "wood_close_02.ogg"]
    def one(i):
        a = norm(strike(lowpass(highpass(rate(ref(D + A[i], -14), (1.6, 1.3, 1, 1.75, 1)[i]), 260), 1900), 0.035), 0)
        b = norm(strike(band(rate(ref("impactWood_heavy_00%d.ogg" % i, -14), 1.3), 240, 1700), 0.04), 0); t = strike(band(ref(D + "metal_hit_0%d.ogg" % (1, 3, 1, 3, 1)[i], -14), 1400, 4200), 0.012)
        return lay(0.17, (a, 0, 0), (b, 0, -1), (t, 0, -10), (strike(lowpass(a, 900), 0.02), 0.075, -15))
    return many(5, one)


@sound("shield_break", like="block", kind="heavy", spread=0.04)
def shield_break():
    """A bash beats the shield aside: boards against boards, the rim jarred, the straps wrenched and the shield flung wide."""
    def one(i):
        a = strike(highpass(ref(D + "wood_slam_0%d.ogg" % (3, 4, 2, 1)[i], -16), 110), 0.16); b = strike(highpass(ref("impactPlank_medium_00%d.ogg" % i, -14), 200), 0.09)
        m = strike(band(ref(D + "metal_hit_0%d.ogg" % (2, 4, 5, 3)[i], -14), 700, 5000), 0.1); s = norm(highpass(ref(STRAPS[i % 2]), 250), 0)
        return lay(0.5, (a, 0, 0), (b, 0.003, -3), (m, 0.004, -9), (earth(i, 0.9), 0, -5), (s, 0.05, -10), (whoosh(SWING[1], 1.2, 0.26, 200, 2600, 0.35), 0.07, -13))
    return many(4, one)


@sound("leap_slam", like="big", up=1, kind="heavy", spread=0.04)
def leap_slam():
    """Down out of a leap with the weapon before him: both feet, as Robin picked it for the long leap in the 2D game, and the blow going into the ground under them."""
    def one(i):
        f = ref(R2 + "leap_land_a_%d.wav" % (1 + i % 3), -20); n, t = (("fall_2", 0.43), ("fall_1", 0.18), ("fall_1", 0.81), ("fall_2", 0.24))[i]      # (not fall_4 or bsb_2455: the man in them grunts)
        b = strike(band(ref_onset(_raw(RC + n + ".wav")[int((t - 0.03) * SR):int((t + 0.24) * SR)], -14), 60, 1600), 0.16)
        k = strike(ref("impactMining_00%d.ogg" % i, -14), 0.05)
        return lay(0.6, (norm(earth(i, 0.85, 90), 0), 0, -3), (norm(highpass(b, 130), 0), 0, -1), (f, 0, 0), (highpass(k, 250), 0, -8), (rustle(i, 0.32, 900, 6500, 0.1), 0.02, -12))
    return many(4, one)


@sound("leap_stab", like="heavy", up=2, kind="heavy", spread=0.04)
def leap_stab():
    """Out of a leap with the point first: the thrust, then his feet."""
    def one(i):
        f = ref(R2 + "leap_land_a_%d.wav" % (1 + i % 3), -20)
        return lay(0.4, (whoosh(SWING[0], (1.3, 1.4, 1.24, 1.35)[i], 0.22, 240, 4200, 0.3), 0, 0), (whoosh(SWING[1], 1.9, 0.16, 900, 7000, 0.3), 0.01, -8), (f, 0.075, -1), (earth(i, 1.1), 0.075, -8), (norm(highpass(ref(U_cloth(i)), 300)[:int(0.22 * SR)], 0), 0.02, -12))
    return many(4, one)


@sound("swish_great", like="heavy", up=1.5, kind="air", spread=0.04)
def swish_great():
    """A long two-handed weapon comes round: the 2D game's swing for the Dane axe, Robin's own two swings slowed, loudest a quarter of a second in, when the blow lands."""
    def at(x, t): return (x, max(0, t - int(frames(x, 0.03, 0.002).argmax()) * 0.002))
    return many(4, lambda i: lay(0.62, (*at(whoosh(SWING[1], (0.86, 0.8, 0.92, 0.83)[i], 0.5, 150, 2200, 0.44), 0.21), 0), (whoosh(SWING[0], (0.6, 0.56, 0.64, 0.58)[i], 0.5, 110, 700, 0.4), 0, -8), (*at(whoosh(SWING[1], (1.4, 1.32, 1.48, 1.36)[i], 0.3, 700, 5200, 0.5), 0.23), -7)))


@sound("hit_great", like="big", up=1.5, kind="hit", spread=0.04)
def hit_great():
    """A two-handed edge goes through: the cut wide and wet, the whole weight, bone under it."""
    def one(i):
        c = strike(highpass(ref(D + "wood_cracking_0%d.ogg" % (1 + (i + 1) % 4), -14), 900), 0.05); w = strike(highpass(rate(ref(F + "splat_%d.wav" % (1, 6, 3, 4, 5)[i], -18), 0.85), 350), 0.14)
        e = strike(band(ref(W + "ax_split_log_0%d.wav" % (1 + i), -16), 250, 5000), 0.05)
        return lay(0.5, *[(x, a, g) for x, a, g in flesh(i + 4, -3, 0.3)], (strike(lowpass(ref("impactPunch_heavy_00%d.ogg" % i, -14), 500), 0.16), 0, -5), (rate(lowpass(c, 5000), (0.6, 0.7, 0.55, 0.8, 0.65)[i]), 0.01, -4), (w, 0.02, -8), (e, 0, -7))
    return many(5, one)


@sound("hit_maul", like="big", up=1.5, kind="hit", spread=0.04)
def hit_maul():
    """A maul: all weight and no edge. A deep dull blow, ribs giving, the breath out of him."""
    def one(i):
        p = strike(band(rate(ref("impactPunch_heavy_00%d.ogg" % i, -14), 0.9), 85, 1100), 0.16); k = norm(strike(band(rate(ref(D + "wood_hit_0%d.ogg" % (5, 8, 7, 5, 8)[i], -16), 0.9), 220, 1800), 0.07), 0)
        c = strike(highpass(ref(D + "wood_cracking_0%d.ogg" % (1 + i % 4), -14), 700), 0.06); m = strike(highpass(ref(F + "meat_%d.wav" % (1 + i), -14), 100), 0.2)
        return lay(0.46, (p, 0, -5), (k, 0, 0), (norm(highpass(m, 160), 0), 0.002, -3), (rate(lowpass(c, 3500), (0.55, 0.62, 0.5, 0.7, 0.58)[i]), 0.012, -4), (norm(strike(highpass(ref(F + "lowpunch_%d.wav" % (4, 6, 2, 8, 9)[i], -16), 200), 0.08), 0), 0, -1))
    return many(5, one)


@sound("hit_spikes", like="big", kind="hit", spread=0.04)
def hit_spikes():
    """A spiked head: a club's blow and the spikes going in, one just after the other."""
    def one(i):
        k = strike(highpass(ref(D + "wood_hit_0%d.ogg" % (5, 7, 5, 7, 5)[i], -16), 200), 0.05); g = np.random.default_rng(40 + i)
        s = [(strike(band(rate(ref(F + "splat_%d.wav" % (3 + (i + j) % 6), -16), 1.35 + 0.12 * j), 700, 6500), 0.022), 0.001 + 0.013 * j + g.uniform(0, 0.004), -4 - 2 * j) for j in range(4)]
        m = strike(band(ref(D + "metal_hit_0%d.ogg" % (1, 3, 1, 3, 1)[i], -14), 1500, 5500), 0.03)
        return lay(0.36, *flesh(i + 3, -3, 0.16), (k, 0, -6), (m, 0, -14), *s)
    return many(5, one)


@sound("cross_loose", like="shoot", up=2, kind="blow", spread=0.03)
def cross_loose():
    """A crossbow let go: the real one's snap, and the stock's knock against his shoulder."""
    e = events(XB + "Crossbow Shoot.wav", -22, 0.12, 0.02, 300)
    def one(i):
        a, b, _ = e[(4, 0, 2, 5, 1)[i]]; x = highpass(piece(XB + "Crossbow Shoot.wav", a - 0.002, a + 0.3, 0.0005, 0.12), 140)
        return lay(0.34, (x, 0, 0), (strike(band(ref(D + "wood_hit_0%d.ogg" % (5, 8, 5, 8, 9)[i], -16), 110, 1100), 0.06), 0, -4), (shaken(0.2, 48, 0.04, 200, 900, i), 0.01, -14))
    return many(5, one)


@sound("cross_load", like="draw", up=-1, kind="long", spread=0.02)
def cross_load():
    """The crossbow spanned: a foot in the stirrup, the string hauled back while the bow creaks, the nut takes it, the bolt laid in the groove. Two seconds, done when he is."""
    P, N_, Q = XB + "Scythian Recurve Draw.wav", XB + "Crossbow Set Nut Against Sear.wav", XB + "Crossbow Place Bolt.wav"
    d = [q for q in sorted(events(P, -22, 0.35, 0.35, 250), key=lambda q: -q[2])][:3]; n = [q for q in events(N_, -22, 0.12, 0.02, 300) if q[2] > -31]; b = [q for q in events(Q, -22, 0.12, 0.02, 300) if 0.05 < q[1] - q[0] < 0.2]
    def one(i):
        x = _raw(P)[int(d[i][0] * SR):int(min(d[i][1], d[i][0] + 1.0) * SR)]; x = norm(fade(band(rate(x, 0.86), 200, 6000), 0.15, 0.1), 0); x = x * np.linspace(0.45, 1, len(x))
        k = strike(highpass(piece(N_, n[i][0] - 0.003, n[i][1] + 0.08, 0.001, 0.05), 250), 0.05); l = highpass(piece(Q, b[2 * i][0] - 0.005, b[2 * i][1] + 0.06, 0.002, 0.05), 250); r = b[2 * i + 1]
        return fade(lay(2.05, (grass(i, 0.9, 0.06), 0, -9), (norm(highpass(ref(STRAPS[i % 2]), 250)[:int(0.2 * SR)], 0), 0.1, -12), (x, 0.24, -4), (k, 1.36, 0), (strike(band(ref(D + "wood_close_0%d.ogg" % (1 + i % 2), -16), 150, 2500), 0.04), 1.36, -5),
            (l, 1.66, -5), (highpass(piece(Q, r[0] - 0.005, r[1] + 0.06, 0.002, 0.05), 250), 1.86, -8)), 0.001, 0.05)
    return many(3, one)


# ================================================================ his hands at work: as long as the making takes (a second by hand, a second and a half at bench and loom), many small sounds
# with air between, so that it may be broken off anywhere (`Snd.cut`) and may overlap itself when five are made at once

def tap_wood(i, r=1.0, lo=250, tail=0.045):
    A = ("wood_hammer_01.ogg", "wood_hit_05.ogg", "wood_hammer_02.ogg", "wood_misc_08.ogg", "wood_hit_08.ogg")
    return norm(strike(lowpass(highpass(rate(ref(D + A[i % 5], -16), r), lo), 4500), tail), 0)


def shave(i, sec, r=1.25):
    """A blade drawn through wood: one stroke of a real saw, thinner."""
    e = ((0.96, 0.25), (1.69, 0.27), (2.41, 0.26), (3.54, 0.21), (0.63, 0.24))[i % 5]; x = rate(_raw(W + "handsaw_2x4_loop_8_seconds.wav")[int(e[0] * SR):int((e[0] + 0.36) * SR)], r)[:int(sec * SR)]
    return norm(band(x, 650, 6500) * swell(len(x) / SR, 0.55, 1.0)[:len(x)], 0)


def hide(i, sec, lo=300): return norm(fade(highpass(ref(U_cloth(i)), lo)[:int(sec * SR)], 0.015, 0.08), 0)
def strap(i, r=1.0): return norm(fade(highpass(rate(ref(STRAPS[i % 2]), r), 250), 0.004, 0.05), 0)


@sound("make_hand", like="lay", up=-5, kind="soft", spread=0.05)
def make_hand():
    """Something made with the hands alone: stuff turned over, a strap pulled tight, a small knock as it fits."""
    return many(5, lambda i: lay(0.95, (hide(i, 0.24), 0, -5), (strap(i, 1.0), (0.24, 0.28, 0.22, 0.26, 0.3)[i], -2), (hide(i + 2, 0.18), (0.44, 0.46, 0.4, 0.45, 0.47)[i], -7), (strap(i + 1, 1.15), (0.58, 0.6, 0.62, 0.56, 0.63)[i], 0), (tap_wood(i, 1.35, 400, 0.025), (0.78, 0.8, 0.76, 0.79, 0.8)[i], -3)))


@sound("make_bench", like="lay", up=-3, kind="soft", spread=0.05)
def make_bench():
    """At the workbench: a blade drawn through wood once or twice, then a mallet, light."""
    def one(i):
        k = tap_wood(i, 1.1)
        if i % 2: return lay(1.42, (shave(i, 0.24), 0, -4), (shave(i + 1, 0.22), 0.33, -5), (k, 0.74, 0), (k, 0.96, -2), (tap_wood(i + 1, 1.2), 1.2, -4))
        return lay(1.42, (k, 0, -1), (k, 0.23, 0), (shave(i, 0.26), 0.5, -4), (shave(i + 2, 0.24), 0.84, -4), (tap_wood(i, 1.2), 1.22, -3))
    return many(4, one)


@sound("make_loom", like="lay", up=-4, kind="soft", spread=0.04)
def make_loom():
    """At the upright loom: the heddle rod knocks into its rest, the thread is drawn through, the weights of clay tick, and the weft is beaten up twice."""
    def one(i):
        t = norm(fade(highpass(lowpass(hide(i, 0.36, 900), 7000), 900), 0.05, 0.15), 0); g = np.random.default_rng(70 + i)
        c = [(norm(strike(band(rate(ref(RC + "click_%d.wav" % (1 + (i + j) % 5), -18), 0.8), 500, 4500), 0.02), 0), 0.1 + 0.05 * j + g.uniform(0, 0.03), -12 - 1.5 * j) for j in range(4)]
        b = norm(strike(band(ref("impactWood_medium_00%d.ogg" % i, -16), 170, 1900), 0.05), 0)
        return lay(1.42, (tap_wood(i, 0.95), 0, -2), *c, (t, 0.36, -1), (b, 0.86, -2), (hide(i + 1, 0.12), 0.86, -9), (b, 1.1, -4), (hide(i + 2, 0.12), 1.1, -11))
    return many(4, one)


@sound("make_done", like="lay", up=-2, kind="soft", spread=0.04)
def make_done():
    """Finished: it is turned once in the hand and set down. No jingle."""
    B = ["bookPlace1.ogg", "bookPlace2.ogg", "bookPlace3.ogg", "bookPlace1.ogg"]
    return many(4, lambda i: lay(0.36, (strap(i, 1.1), 0, -9), (norm(strike(band(ref(S + "ui/ref/kenney/" + B[i], -16), 150, 3500), 0.07), 0), 0.02, 0), (tap_wood(i, 0.9, 200, 0.05), 0.02, -4)))


# ================================================================ under the ground: small lives

def flap(k): return norm(band(rate(ref(U_cloth(k)), 1.7), 350, 4200)[int(0.03 * SR):][:int(0.055 * SR)] * swell(0.055, 0.35)[:int(0.055 * SR)], 0)
def squeak(i, r): return norm(fade(highpass(rate(ref(F + "cr_cute_0%d.wav" % (1 + i % 9)), r), 1500), 0.004, 0.02), 0)


@sound("bat", like="drop", up=1, kind="call", bus="World", spread=0.06)
def bat():
    """A bat passes, a good way off: leather wings beating quickly, nearer and gone, and two or three thin squeaks. The rock answers."""
    def one(i):
        g = np.random.default_rng(90 + i); sec = (1.0, 1.2, 0.9, 1.1, 1.0)[i]; hz = (13, 12, 14.5, 12.5, 13.5)[i]; L = []
        for k in range(int(sec * hz)):
            u = k / (sec * hz); f = flap(i + k)
            L.append((f, k / hz + g.uniform(0, 0.008), -11 - 16 * abs(u - 0.42)))
        for k in range(2 + i % 2): L.append((squeak(i + 2 * k, g.uniform(6.5, 8.5)), 0.18 + 0.2 * k + g.uniform(0, 0.09), -1 - 2 * k))
        return fade(far(lowpass(lay(sec + 0.15, *L), 8500), 1.2, -11, 3500, i), 0.002, 0.4)
    return many(5, one)


def claw(g, tail=0.007): return norm(strike(band(rate(ref("footstep_concrete_00%d.ogg" % g.integers(0, 5), -18), g.uniform(2.4, 3.2)), 1900, 11000), tail), 0)


@sound("rat", like="drop", up=1, kind="soft", bus="World", spread=0.07)
def rat():
    """A rat sits up and looks at him: a thin squeak or two, and its claws set down."""
    def one(i):
        g = np.random.default_rng(120 + i); L = [(squeak(i + 3, (4.6, 5.2, 4.9, 5.6, 5.0)[i]), 0.02, 0)]
        if i % 2: L.append((squeak(i + 5, 5.8), 0.2, -4))
        for k in range(3): L.append((claw(g), 0.3 + 0.05 * k + g.uniform(0, 0.02), -9 - 2 * k))
        return fade(far(lay(0.5, *L), 0.7, -14, 4000, i), 0.0005, 0.25)
    return many(5, one)


@sound("rat_run", like="drop", up=2, kind="soft", bus="World", spread=0.07)
def rat_run():
    """It scurries along the wall: claws on stone, four and four, as quick as its feet go; the voice stays where the rat is, so one follows the other as it runs."""
    def one(i):
        g = np.random.default_rng(140 + i); L = []; t = 0.0; k = 0
        while t < 0.72:
            L.append((claw(g, 0.006), t, (0, -4, -2, -6)[k % 4] + g.uniform(-2.5, 0) - 3 * abs(t / 0.72 - 0.45)))
            t += (0.026, 0.034, 0.026, 0.044)[k % 4] * g.uniform(0.9, 1.12); k += 1
        L.append((norm(band(rustle(i, 0.6, 1500, 7000, 0.4), 1500, 7000), 0), 0.05, -21))
        return fade(far(lay(0.8, *L), 0.4, -16, 4500, i), 0.0005, 0.2)[:int(0.95 * SR)]
    return [fade(x, 0.0005, 0.12) for x in many(6, one)]


@sound("bats_burst", like="swish", up=-3, kind="long", bus="World", spread=0.03)
def bats_burst():
    """Six and twenty of them let go of the roof within a second, wheel about his head and are gone the way he came: wings thick as rain, squeaks, a rush of air, and the dark again."""
    def one(i):
        g = np.random.default_rng(160 + i); W_ = [flap(k) for k in range(8)]; Q = [squeak(k, r) for k, r in enumerate((6.4, 7.2, 8.0, 6.8, 7.6, 8.4, 7.0, 6.6, 7.8))]; L = []
        for b in range(26):
            t0 = 1.05 * ((b * 0.618) % 1.0); on = g.uniform(1.0, 1.5); hz = g.uniform(11.5, 15); near = g.uniform(0.35, 0.6); own = g.uniform(-6, 0)      # each its own way past his ear
            for k in range(int(on * hz)):
                u = k / (on * hz); L.append((W_[(b + k) % 8], t0 + k / hz + g.uniform(0, 0.01), own - 22 * abs(u - near) - 5))
            if b % 2 == 0: L.append((Q[b % 9], t0 + g.uniform(0, 0.5), g.uniform(-11, -3)))
            if b % 5 == 0: L.append((Q[(b + 4) % 9], t0 + g.uniform(0.5, 1.0), g.uniform(-14, -7)))
        n = lay(2.6, *L); air = norm(band(whoosh(SWING[1], 0.42, 1.9, 140, 1500, 0.5), 140, 1500), 0)
        x = lay(2.6, (norm(n, 0), 0, 0), (air, 0.25, -11)); m = len(x); t = np.arange(m) / SR
        away = np.clip((t - 1.45) / 0.95, 0, 1); x = x * (1 - away) + lowpass(x, 1500) * away * 0.45      # they go: softer and duller
        return fade(far(x, 1.1, -13, 3000, i), 0.004, 0.6)[:int(3.1 * SR)]
    return [fade(x, 0.004, 0.4) for x in many(3, one)]


@sound("frog", like="drip", up=-3, kind="soft", bus="World", spread=0.06)
def frog():
    """A frog goes into the puddle: a small round plop, a few drops, and a push of water."""
    def one(i):
        d = rate(ref(RC + "drop_%d.wav" % (1 + (i * 2) % 6), -20), (0.62, 0.7, 0.57, 0.66)[i]); s = fade(band(ref(SP[(0, 5, 2, 3)[i]], -16), 600, 6000)[:int(0.16 * SR)], 0.0008, 0.12)
        return fade(far(lay(0.4, (highpass(d, 200), 0, 0), (norm(s, 0), 0.002, -7), (rate(d, 1.7), 0.15, -15)), 0.8, -15, 3500, i), 0.0005, 0.3)
    return many(4, one)


@sound("drip_near", like="drip", up=-1, kind="soft", bus="World", spread=0.09)
def drip_near():
    """A drop falls close by: real ones, clear, with the small second drop they throw up, and only a little of the cave."""
    return many(6, lambda i: fade(far(highpass(rate(ref(RC + "drop_%d.wav" % (1 + i), -20), (1.0, 0.9, 1.1, 0.95, 1.16, 0.86)[i]), 300), 1.3, -13, 4500, i), 0.0005, 0.4))


if __name__ == "__main__":
    make(sys.argv[1:] or list(RECIPES))

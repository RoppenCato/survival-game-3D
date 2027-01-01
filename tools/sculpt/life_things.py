"""KEEP=1 blender -b --factory-startup -P tools/sculpt/life_things.py -- <work>/life_things [names] : what the villages' people have in their hands (Robin, 2026-12-31: "that they walk around the village and do things"),
all of it what they had: no wheel for spinning, no knitting, no barrow with a wheel. Brought in by tools/sculpt/one.sh. 100 to 900 triangles each; the game sets them in a fist (src/doings_of.gd, src/ways.gd LOAD).

Written in the game's own measure through G(x, y, z): y up along a haft, x its edge, z before it. A long haft begins where it works (the blade, the rake's head: y nought) and goes up from there;
what is held in one hand has nought in the fist. docs/state/figures.md, "What he holds"."""
import sys, os, math; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from village_kit import *
def G(x, y, z): return V(x, -z, y)
def GG(P): return [G(*p) for p in P]
ASH = '#a98d63'; PALE = '#cbb084'; WORN = '#8d7250'; IRON = '#5c6065'; BRIGHT = '#b9bfc2'; LINEN = '#cfc6b0'; YARN = '#e0d8c4'
def out(name, L, share=.45, k=.40, least=70, glow=False):
    if not want(name): return
    s = join(L if isinstance(L, list) else [L])
    if s.n is None: s.normals()
    lit = s.w > .5; keep = s.c.copy(); s.w = np.maximum(s.w, 0) if glow else s.w * 0; ao(s, None, k, None)
    if glow: s.c[lit] = keep[lit]
    O.add(name, s, distant(s, max(least, int(len(s.f) * share)))); print('LIFE', name, len(s.f))
def woody(c, a=.16, f=3.0, seed=0): return lambda t, A, p: np.clip(hx(c) * (1 - a + 2 * a * noise(p[:, 0] * 26 + seed + np.cos(A) * 1.3, p[:, 1] * 26 + np.sin(A), p[:, 2] * f))[:, None], 0, 1)
def haft(P, r, c=ASH, sides=7, seg=None, seed=0): return tube(GG(P), r if isinstance(r, list) else [r], sides, seg, woody(c, seed=seed), cap=True)
def wound(y0, y1, r, c, x=0., z=0.): n = max(3, int((y1 - y0) / .014)); return cord([G(x + math.cos(a) * r, lerp(y0, y1, a / (n * 6.2832)), z + math.sin(a) * r) for a in np.linspace(0, n * 6.2832, n * 5)], .005, c, sides=3)
def flat(P, th, c, edge=None):
    """a thin plate: P [m, 2, 3] of its two edges, in the game's measure"""
    P = np.array([[G(*q) for q in row] for row in P]); C = np.zeros(P.shape); C[:] = hx(c)
    if edge is not None: C[:, 1] = hx(edge)
    C = np.clip(C * (.86 + .28 * noise(P[..., 0] * 40, P[..., 1] * 40, P[..., 2] * 40))[..., None], 0, 1); return sheet(P, C, th)
def cloth(P, C, th=.007): return sheet(np.array([[G(*q) for q in row] for row in P]), C, th)
def wool(c, r, seed, col=YARN, sq=(1, 1, 1), sides=9, rows=7, rough=.22):
    s = ball((0, 0, 0), 1, seed, (1, 1, 1), sides, rows, rough, 0); p = s.p * r * np.array([sq[0], sq[2], sq[1]]); g = noise(p[:, 0] * 60 + seed, p[:, 1] * 60, p[:, 2] * 22); s.c = np.clip(hx(col) * (.74 + .36 * g)[:, None], 0, 1); s.p = p + G(*c); s.normals(); s.w[:] = 0; return s
def one(*a): return float(np.ravel(noise(*[np.array([float(q)]) for q in a]))[0])

# ---- hay
E1 = math.radians(40); DOWN = np.array([0, -math.sin(E1), -math.cos(E1)]); TOHIM = np.array([0, math.cos(E1), -math.sin(E1)])      # the ground, and the way to him, as seen from a haft that leans 40 degrees
def scythe():
    L = [haft([(0, -.02, 0), (.012, .55, 0), (0, 1.1, .01), (0, 1.62, 0)], [.0165, .0150, .0140, .0150], ASH, 7, 9)]; P = []
    for t in np.linspace(0, 1, 9): x = -.02 + .54 * t; b = -.030 + .085 * t ** 1.7; w = .060 * (1 - t ** 3.2) + .003; a = np.array([x, 0, 0]) + TOHIM * b; P.append([a, a + TOHIM * w + DOWN * .004])
    return L + [flat(P, .004, IRON, BRIGHT), wound(-.005, .075, .0195, '#6d5a3c'), wound(.88, 1.0, .0160, '#6b4c33'), wound(1.38, 1.50, .0160, '#6b4c33')]
def rake():
    L = [haft([(0, .0, 0), (0, .85, .006), (0, 1.72, 0)], [.0150, .0135, .0130], ASH, 7, 7), haft([(-.30, 0, 0), (0, .012, 0), (.30, 0, 0)], [.0150, .0185, .0150], WORN, 6, 5, 4)]
    for i in range(9): a = np.array([lerp(-.27, .27, i / 8), .0, 0]); L.append(haft([tuple(a - DOWN * .018), tuple(a + DOWN * .075)], [.0065, .0035], PALE, 4, 1, i))
    return L + [haft([(q * .13, .004, 0), (0, .20, 0)], .0055, PALE, 4, 1) for q in (-1, 1)]
# ---- water
def yoke():
    n, m = 13, 8; P, C = np.zeros((n, m, 3)), np.zeros((n, m, 3)); A = np.arange(m) / m * 6.2832
    for i, u in enumerate(np.linspace(-1, 1, n)):
        k = abs(u); wz = lerp(.062, .022, ss(.18, .75, k)); hy = lerp(.024, .019, k); y = .035 * (1 - k ** 2) - .012; z = .018 * ss(.35, .0, k)
        for j, a in enumerate(A): P[i, j] = G(u * .54, y + math.sin(a) * hy, z + math.cos(a) * wz)
        C[i] = hx(WORN) * (.86 + .3 * noise(P[i, :, 0] * 6, P[i, :, 1] * 50, P[i, :, 2] * 50))[:, None]
    return [loft(P, np.clip(C, 0, 1), X_, X_, hx(PALE))]
def pail(full):
    top = -.70; r = .150; h = .27; L = [cord([G(0, 0, 0), G(.002, top + .16, 0)], .006, '#b39768', sides=4), cord([G(math.cos(a) * r, top + math.sin(a) * .165, 0) for a in np.linspace(0, math.pi, 9)], .008, '#5a4c3c', sides=4)]
    st = lambda A, z, i: np.clip(hx('#a98a60') * (.80 + .28 * noise(np.floor(A / 6.2832 * 14 + .01) * 7.3, z * 3, z * 0))[:, None] * np.where(np.abs((A / 6.2832 * 14) % 1) < .12, .72, 1.)[:, None], 0, 1)
    L.append(lathe([(.0005, top - h), (.124, top - h), (r, top), (r - .014, top), (.112, top - h + .02), (.0005, top - h + .02)], 14, st, (0, 0, 0)))
    for y, q in ((top - .06, .1475), (top - h + .05, .1310)): L.append(tube([G(math.cos(a) * q, y, math.sin(a) * q) for a in np.linspace(0, 6.2832, 15)], [.0075], 4, 14, hx('#6a5136')))
    return L + ([water(0, top - .035, r - .016)] if full else [])
def water(x, y, r):
    s = lathe([(r, 0), (r * .55, .001), (.0005, 0)], 14, '#6f8f96', G(x, y, 0)); g = noise(s.p[:, 0] * 18, s.p[:, 1] * 26, s.p[:, 2] * 0 + 2); s.c = np.clip(lerp(hx('#46606a'), hx('#8fa9ad'), ss(.45, .72, g)[:, None]), 0, 1); s.n = np.tile(Z_, (len(s.p), 1)); return s
# ---- wool
def distaff():
    L = [haft([(0, -.30, 0), (.004, .1, 0), (0, .52, 0)], [.0075, .0085, .0060], PALE, 6, 5), wool((0, .33, 0), 1, 3, YARN, (.056, .165, .052), 10, 9), wool((.010, .20, .012), 1, 5, '#d8cfba', (.036, .075, .036), 8, 6)]
    return L + [cord([G(math.cos(a) * r, y + a * .004, math.sin(a) * r) for a in np.linspace(0, 12.6, 20)], .0045, '#a5392f', sides=3) for y, r in ((.30, .054), (.40, .042))]
def spindle(): return [haft([(0, .0, 0), (0, -.27, 0)], [.0045, .0060], PALE, 5, 2), lathe([(.0005, -.232), (.024, -.230), (.026, -.222), (.022, -.212), (.0005, -.210)], 10, '#8d8577', (0, 0, 0)), wool((0, -.155, 0), 1, 9, YARN, (.018, .050, .018), 8, 6, .05)]
# ---- washing
def bat(): return [haft([(0, -.10, 0), (0, .16, 0)], [.0150, .0135], WORN, 6, 3), flat([[(0, y, -w), (0, y, w)] for y, w in ((.10, .018), (.15, .045), (.22, .055), (.36, .056), (.43, .050), (.45, .036))], .021, '#b59a70')]
def heap(cols, seed, w=.20, d=.14, h=.075):
    """wet cloth in a heap, folded over itself"""
    R = np.random.RandomState(seed); L = []
    for i, c in enumerate(cols):
        n, m = 7, 7; P = np.zeros((n, m, 3)); C = np.zeros((n, m, 3)); a = R.uniform(-.5, .5); y0 = h * (i + .8) / len(cols); k = 1 - .14 * i; ox, oz = R.uniform(-.03, .03, 2)
        for q, u in enumerate(np.linspace(-1, 1, n)):
            for j, v in enumerate(np.linspace(-1, 1, m)):
                e = max(abs(u), abs(v)); g = one(u * 2.2 + seed + i * 3, v * 2.2, 1.); x, z = u * w * k * (1 - .12 * v * v), v * d * k * (1 - .12 * u * u); x, z = x * math.cos(a) - z * math.sin(a), x * math.sin(a) + z * math.cos(a)
                P[q, j] = (x + ox, max(.004, y0 * (1 - ss(.55, 1.0, e) * .92) + .030 * (g - .5) * (1 - e ** 3)), z + oz); C[q, j] = hx(c) * (.70 + .50 * g)
        L.append(cloth(P, np.clip(C, 0, 1), .012))
    return L
def twist():
    n = 15; P = [(lerp(-.27, .27, t), .012 * math.sin(t * 9), .010 * math.cos(t * 7)) for t in np.linspace(0, 1, n)]
    return [tube(GG(P), [.030, .034, .026, .030, .024, .031, .034, .028], 8, n - 1, lambda t, A, p: np.clip(hx('#b9b7a8') * (.62 + .45 * (.5 + .5 * np.sin(A * 2 + t * 26)))[:, None], 0, 1), lambda t, A: .22 * np.sin(A * 2 + t * 26), cap=True)]
def hung(c, seed, w=.36, h=.82):
    """a cloth held by its two upper corners, or over a line"""
    n, m = 9, 7; P = np.zeros((n, m, 3)); C = np.zeros((n, m, 3))
    for i, u in enumerate(np.linspace(-1, 1, n)):
        for j, v in enumerate(np.linspace(0, 1, m)): f = math.sin(u * 7.5 + seed + v * .8) * .030 * (.35 + .8 * v); P[i, j] = (u * w * (1 - .07 * v), -h * v - .030 * (1 - u * u) * (1 - v), f); C[i, j] = hx(c) * (.88 + 4.8 * f) * (.90 + .16 * one(u * 9. + seed, v * 9., 0.)) * (1 if .05 < v < .93 else .86)
    return [cloth(P, np.clip(C, 0, 1), .006)]
def slab():
    a = cobble(G(0, .07, .0), (.36, .25, .085), 5, '#8d8c88', 14, 7, 4.5); a.c = np.clip(a.c * np.where(a.p[:, 2:3] > .10, .80, 1.0), 0, 1); return [a, cobble(G(-.26, .03, .16), (.12, .10, .07), 8, '#86837c', 8, 5), cobble(G(.30, .03, -.10), (.10, .09, .06), 9, '#938f88', 8, 5)]
# ---- fish
def cod(L_, seed, x=0., z=0.):
    n, m = 10, 8; A = np.arange(m) / m * 6.2832; P = np.zeros((n, m, 3)); C = np.zeros((n, m, 3)); R = np.random.RandomState(seed)
    for i, t in enumerate(np.linspace(0, 1, n)):      # from the tail, where it hangs, down to its nose
        r = [.006, .010, .018, .030, .042, .048, .047, .042, .030, .008][i]; y = -.05 - L_ * t
        for j, a in enumerate(A): P[i, j] = G(x + math.cos(a) * r * .60, y, z + math.sin(a) * r); C[i, j] = lerp(hx('#d9d4c4'), hx('#7d7a63'), ss(.35, .75, .5 + .5 * math.sin(a))) * (.86 + .3 * R.rand())
    return [loft(P, np.clip(C, 0, 1), -Z_, -Z_, hx('#8a6a58')), flat([[(x, -.065, z - .007), (x, -.065, z + .007)], [(x + .004, .012, z - .040), (x + .004, .012, z + .040)]], .004, '#8f8b74'), flat([[(x, -.05 - L_ * .38, z + .030), (x, -.05 - L_ * .38, z + .062)], [(x, -.05 - L_ * .66, z + .046), (x, -.05 - L_ * .60, z + .066)]], .004, '#8a866d')]
def fishpair(): return cod(.40, 2, -.026, .012) + cod(.43, 7, .030, -.010) + [cord([G(-.026, -.045, .012), G(-.012, -.004, 0), G(.012, -.004, 0), G(.030, -.045, -.010)], .0045, '#b39768'), cord([G(-.034, -.052, .012), G(.036, -.052, -.012)], .0045, '#b39768')]
def lapnet():
    """a net over his knees and down before them"""
    K = np.array([(0, .60, .06), (0, .615, .28), (0, .60, .46), (0, .50, .56), (0, .30, .575), (0, .10, .60)]); T = np.linspace(0, 1, len(K)); L = []; n, m = 9, 13
    at = lambda u, v: np.array([lerp(-.34, .34, u) * (1 + .10 * math.sin(v * 9)) + .015 * math.sin(v * 21 + u * 9), np.interp(v, T, K[:, 1]) + .020 * math.sin(u * 17 + v * 6) - .055 * math.exp(-((u - .5) / .14) ** 2) * (1 if v < .6 else 0), np.interp(v, T, K[:, 2]) + .016 * math.sin(u * 23)])
    for i in range(n + 1):
        for s in (-1, 1): L.append(tube([G(*at(min(1, max(0, (i + s * (j % 2) * .5) / n)), j / m)) for j in range(m + 1)], [.0036], 3, m, hx('#7a684a')))
    L.append(cord([G(*(at(u, 1.0) + np.array([0, 0, .004]))) for u in np.linspace(0, 1, 9)], .008, '#a08a62', sides=4)); return L + [ball(G(*at(u, 1.0)), .024, int(u * 9), hx('#b08a55'), 7, 5, .1, 0) for u in (.05, .35, .65, .95)]
def needle(): return [flat([[(-.004, -.05, 0), (.004, -.05, 0)], [(-.013, -.03, 0), (.013, -.03, 0)], [(-.013, .09, 0), (.013, .09, 0)], [(-.002, .13, 0), (.002, .13, 0)]], .005, '#d9c79c'), wool((0, .03, 0), 1, 4, '#8a7650', (.016, .040, .008), 7, 5, .05)]
# ---- wood, bone, stone, food
def blank(): return [haft([(0, -.06, 0), (.003, .05, 0), (0, .12, 0)], [.0095, .0080, .0085], '#e0c896', 6, 4), wool((0, .155, 0), 1, 6, '#e6d2a4', (.024, .040, .012), 8, 6, .10)]
def comb():
    return [flat([[(-.004, -.045, 0), (.020, -.045, 0)], [(-.012, .02, 0), (.022, .02, 0)], [(-.004, .085, 0), (.020, .085, 0)]], .009, '#dccba4')] + [flat([[(.018, y, 0), (.018, y + .0055, 0)], [(.048, y, 0), (.048, y + .0035, 0)]], .003, '#d2bf94') for y in np.linspace(-.042, .078, 13)]
def hone(): return [board(G(0, -.06, 0), G(0, .12, 0), .026, .018, (1, 0, 0), '#7f8583', 3, 2)]
def ladle():
    """its bowl opens away from z: up, when the haft lies level over an open palm"""
    q = lathe([(.0005, 0), (.034, .010), (.046, .040), (.040, .040), (.028, .017), (.0005, .012)], 12, '#7d6140', (0, 0, 0)); q.p = np.stack([q.p[:, 0], q.p[:, 2] - .020, q.p[:, 1] - .020], 1); q.f = q.f[:, ::-1]; q.n = None; q.normals()
    return [haft([(0, .02, .006), (.0, .32, .004), (0, .74, 0)], [.0110, .0095, .0100], WORN, 6, 5), q]
def tongs(hot):
    L = [flat([[(s * .020, -.20, -.006), (s * .020, -.20, .006)], [(s * .010, .06, -.006), (s * .010, .06, .006)], [(-s * .006, .16, -.007), (-s * .006, .16, .007)], [(-s * .011, .22, -.007), (-s * .011, .22, .007)]], .008, '#4a4d52') for s in (-1, 1)] + [ball(G(0, .10, 0), .012, 3, hx('#55585c'), 6, 4, .1, 0)]
    b = board(G(0, .19, 0), G(0, .47, 0), .020, .011, (1, 0, 0), '#5a5c60', 3, 5); t = np.clip((b.p[:, 2] - .24) / .20, 0, 1)
    if hot: b.c = np.clip(np.where(t[:, None] < .5, lerp(hx('#5a3a34'), hx('#d8431c'), t[:, None] * 2), lerp(hx('#d8431c'), hx('#ffb347'), t[:, None] * 2 - 1)), 0, 1); b.w = np.where(t > .1, .4 + .6 * t, 0.)
    elif b.w is not None: b.w[:] = 0
    return L + [b]
def stick(): return [tube(GG([(0, 0, 0), (.006, .30, .004), (-.004, .62, 0), (0, .86, 0), (.0, .905, .030), (0, .895, .075)]), [.0125, .0135, .0145, .0170, .0175, .0140], 7, 12, woody('#7d6345', .2, 5), lambda t, A: .05 * np.sin(t * 40 + A), cap=True)]
def sackover():
    """a full sack over one shoulder: nought is on the shoulder, half of it hangs behind"""
    n, m = 10, 10; A = np.arange(m) / m * 6.2832; Q = [(0, .02, .30), (0, .10, .20), (0, .135, .06), (0, .12, -.08), (0, .05, -.20), (0, -.08, -.29), (0, -.20, -.33), (0, -.29, -.33)]; P = np.zeros((n, m, 3)); C = np.zeros((n, m, 3)); R = [.030, .085, .125, .140, .150, .160, .155, .135, .095, .010]; pts = np.array([G(*q) for q in Q]); c = [spline(pts, u) for u in np.linspace(0, 1, n)]
    for i in range(n):
        d = unit(c[min(n - 1, i + 1)] - c[max(0, i - 1)]); u = np.cross(d, X_)
        for j, a in enumerate(A): k = R[i] * (1 + .10 * (one(math.cos(a) * 1.4, math.sin(a) * 1.4, i * .8) - .5)); P[i, j] = c[i] + X_ * math.cos(a) * k * 1.12 + u * math.sin(a) * k * .84; C[i, j] = hx('#b5a27e') * (.80 + .34 * one(math.cos(a) * 3., math.sin(a) * 3., i * 1.7))
    return [loft(P, np.clip(C, 0, 1), unit(c[1] - c[0]), unit(c[-1] - c[-2]), hx('#a18f6c')), cord([G(math.cos(a) * .052, .035 + .02 * math.sin(a), .275) for a in np.linspace(0, 6.3, 9)], .008, '#7d6542'), wool((0, .0, .335), 1, 5, '#a89672', (.050, .045, .030), 8, 5, .2)]
def broom():
    R = np.random.RandomState(4); L = [haft([(0, .24, 0), (.004, .8, 0), (0, 1.38, 0)], [.0140, .0135, .0130], ASH, 7, 6)]
    for i in range(26): a = R.uniform(0, 6.28); q = R.uniform(.2, 1) ** .5; x, z = math.cos(a) * q, math.sin(a) * q; L.append(haft([(x * .018, .40, z * .018), (x * .040, .22, z * .030), (x * .115 + R.uniform(-.01, .01), R.uniform(-.005, .02), z * .060)], [.0050, .0050, .0025], ['#7a5a3c', '#8a6846', '#6b4e36'][i % 3], 3, 3, i))
    return L + [wound(.27, .30, .040, '#c0a676'), wound(.35, .38, .028, '#c0a676')]
def shavings():
    R = np.random.RandomState(8); L = []
    for i in range(15):
        r = R.uniform(0, 1) ** .7 * .26; a = R.uniform(0, 6.28); x, z = math.cos(a) * r, math.sin(a) * r * .8; t = R.uniform(0, 6.28); l = R.uniform(.03, .07); w = R.uniform(.006, .012); q = []; h = .010 + .030 * max(0, 1 - r / .13) * R.rand()
        for u in np.linspace(0, 1, 4): d = (u - .5) * l; y = h + .014 * math.sin(u * R.uniform(2, 5)); q.append([(x + math.cos(t) * d - math.sin(t) * w, y, z + math.sin(t) * d + math.cos(t) * w), (x + math.cos(t) * d + math.sin(t) * w, y + .004, z + math.sin(t) * d - math.cos(t) * w)])
        L.append(flat(q, .002, ['#e6d2a4', '#d9c08c', '#efe0ba'][i % 3]))
    return L
# ---- the smith's bellows: two bags side by side, trodden by hand, the one down while the other goes up. Nought is under the hinge, he stands 1.1 m from it (z before him: they lie toward him, at -z)
def bellows_base():
    L = []
    for q in (-1, 1):
        L += [board(G(q * .165, .47, .02), G(q * .165, .47, -.64), .27, .030, (1, 0, 0), '#8a6d49', q + 3, 4), tube(GG([(q * .165, .485, .0), (q * .10, .47, .20), (q * .03, .45, .42)]), [.030, .024, .017], 7, 5, hx('#4c4f53'), cap=True)]
        for z in (-.08, -.52): L.append(haft([(q * .19, 0, z), (q * .18, .46, z)], .026, WORN, 6, 2, z * 9 + q))
    for z in (-.08, -.52): L.append(haft([(-.31, .435, z), (.31, .435, z)], .022, ASH, 6, 3, z * 5))
    return L
def bellows_top():
    """one bag, 0.40 high at its open end: the game makes it lower and higher"""
    H = .40; path = [(-.118, -.02), (-.118, -.22), (-.118, -.42), (-.112, -.60), (-.06, -.625), (.06, -.625), (.112, -.60), (.118, -.42), (.118, -.22), (.118, -.02)]; n = 9; P = np.zeros((len(path), n, 3)); C = np.zeros((len(path), n, 3))
    for i, (x, z) in enumerate(path):
        for j in range(n): h = H * min(1, -z / .60) + .012; k = .90 if j % 2 else 1.03; P[i, j] = G(x * k, .018 + (h - .018) * j / (n - 1), z * (k if j % 2 == 0 else .97)); C[i, j] = hx('#7a5236') * (.62 if j % 2 else 1.05) * (.86 + .26 * one(i * 1.3, j * .7, 3))
    b = board(G(0, .035, .02), G(0, H + .030, -.62), .27, .028, (1, 0, 0), '#947650', 6, 4); h = haft([(0, H * .93, -.52), (0, H + .060, -.70), (0, H + .055, -.80)], [.017, .016, .019], PALE, 6, 4)
    return [sheet(P, np.clip(C, 0, 1), .006), b, h]
# ---- what the work leaves, and a line with nothing on it (washLine_1's poles and rope: its middle 1.79 high)
def bare_line():
    X = (-2.0, 2.0); L = [haft([(x, -.35, 0), (x * 1.005, .8, .012), (x * 1.01, 1.92, 0)], [.045, .041, .036], '#8a7558', 7, 4, i * 3) for i, x in enumerate(X)] + [haft([(x * 1.01, 1.84, 0), (x * 1.01 + d, 2.08, 0)], [.024, .014], '#8a7558', 6, 2, 5) for x in X for d in (-.10, .10)] + [haft([(x * 1.28, 0, 0), (x * 1.01, 1.70, 0)], [.024, .020], '#7e6a4e', 6, 3, 7) for x in X]
    return L + [cord([G(t * 2.02, 1.92 - .13 * (1 - t * t), 0) for t in np.linspace(-1, 1, 13)], .010, '#b9a988', sides=4)]
def chips():
    R = np.random.RandomState(8); L = []
    for i in range(34):
        r = abs(R.normal(0, .17)); a = R.uniform(0, 6.283); l = R.uniform(.025, .065); w = R.uniform(.010, .024); y = .012 + .035 * math.exp(-(r / .12) ** 2) * R.rand(); d = R.uniform(0, 6.283); u = np.array([math.cos(d), R.uniform(-.25, .25), math.sin(d)]); v = np.array([-math.sin(d), R.uniform(-.3, .3), math.cos(d)]); c = np.array([math.cos(a) * r, y, math.sin(a) * r])
        L.append(flat([[c - u * l + v * w, c - u * l - v * w], [c + np.array([0, .006, 0]) + v * w * 1.1, c + np.array([0, .006, 0]) - v * w * 1.1], [c + u * l + v * w * .7, c + u * l - v * w * .7]], .005, ('#d9bd88', '#c7a56e', '#e6cf9f')[i % 3]))
    return L
def bucket_full():
    r = .150; h = .29; L = pail(False)[2:]
    for g in L: g.p = g.p + G(0, .97, 0)
    return L + [water(0, .235, r - .016), haft([(-r, .20, 0), (-r + .002, .335, 0)], .012, '#6a5136', 5, 1), haft([(r, .20, 0), (r - .002, .335, 0)], .012, '#6a5136', 5, 1), haft([(-r - .012, .33, 0), (0, .345, 0), (r + .012, .33, 0)], .0115, WORN, 6, 3)]
# ---- on the head: nought is where the head is borne (1.575 up as one of 1.8 m stands). The hair under it is cut away by the game (Fig.helmed), its rim lies a little under that cut
def curve(q): a, b = np.array(q, float).T; return lambda t: float(np.interp(t, a, b))
def skull(t, v, grow=0.0):
    """a place on the hair: t round from the brow (0) to the nape (pi), v from the brow's height (0) to the crown (1); how far out by how high"""
    ct = math.cos(t); r = lerp(lerp(.124, .119, abs(math.sin(t)) ** 2), .140, ss(.1, -1., ct)); k = max(0.0, 1 - max(0., v) ** 2.6) ** (1 / 2.2); return math.sin(t) * (r + grow) * k, math.cos(t) * (r + grow) * k - .020
def shell(rim, top, cols, grow=0.0, n=24, m=8, fold=0.0, seed=0, stripe=None, th=.006, dome=0.0):
    P = np.zeros((n + 1, m, 3)); C = np.zeros((n + 1, m, 3))
    for i in range(n + 1):
        t = lerp(-math.pi, math.pi, i / n); y0 = rim(abs(t))
        for j in range(m):
            y = lerp(y0, top, 1 - (1 - j / (m - 1)) ** 1.5); v = (y - 1.735) / (top - 1.735); g = one(math.cos(t) * 3 + seed, math.sin(t) * 3, y * 26); w = fold * (g - .5) * (1 - .7 * max(0, v)); x, z = skull(t, v, grow + w + dome * max(0, v) * (1 - max(0, v)) * 4)
            P[i, j] = (x, y - 1.575 + fold * .4 * (g - .5), z); c = cols[1] if stripe and j <= stripe else cols[0]; C[i, j] = hx(c) * (.80 + .36 * g)
    return cloth(P[:, ::-1], np.clip(C[:, ::-1], 0, 1), th)
def kerchief(c, edge, seed):
    rim = curve([(0, 1.750), (.6, 1.742), (1.1, 1.720), (1.5, 1.694), (1.9, 1.640), (2.5, 1.585), (3.15, 1.560)]); L = [shell(lambda t: float(rim(t)), 1.862, (c, edge), .001, 26, 9, .016, seed, 0)]; k = G(.0, 1.600 - 1.575, -.172)
    L.append(cobble(k, (.026, .016, .018), seed, c, 8, 5, 2.4))
    for q in (-1, 1): L.append(cloth([[(q * (.012 + .050 * u) + w * .020, .020 - .115 * u + .012 * math.sin(u * 5 + q), -.180 - .012 * u + .006 * w) for w in (-1, 1)] for u in np.linspace(0, 1, 5)], np.array([[hx(c) * (.95 - .2 * u)] * 2 for u in np.linspace(0, 1, 5)]), .005))
    return L
def softly(rows, col, n=28, seed=0, grow=.006, crease=.006, lumps=(0., 30.), gores=0):
    """a soft thing on the head, out of rings from the rim to the top. rows: [middle x, y, z, how wide (1: the head's own outline), leaning over to his left, backward]. crease: how it folds, more the higher it goes; lumps: how far a fleece stands out, how fine; gores: of so many pieces"""
    A = np.arange(n) / n * 6.2832 - math.pi; O = np.array([skull(t, 0, grow) for t in A]) + np.array([0, .020]); low = np.array([(1 - math.cos(t)) / 2 for t in A]); m = len(rows); P, C = np.zeros((m, n, 3)), np.zeros((m, n, 3))
    for i, (cx, cy, cz, w, lean, back) in enumerate(rows):
        u = i / (m - 1); Q = np.stack([O[:, 0] * w, np.zeros(n), O[:, 1] * w], 1); r = np.linalg.norm(Q, axis=1, keepdims=True) + 1e-6; N = Q / r
        f = noise(np.cos(A) * 2.1 + seed, np.sin(A) * 2.1 + cy * 7, cy * 9 + seed) - .5; f2 = noise(np.cos(A) * 5.2 + seed, np.sin(A) * 5.2 + 3, cy * 16) - .5; d = crease * ss(.12, .5, u) * (2.4 * f + 1.1 * f2) * min(1., w * 1.6)
        g = noise(np.cos(A) * r[:, 0] * lumps[1] + seed, np.sin(A) * r[:, 0] * lumps[1], cy * lumps[1]); d = d + lumps[0] * (g - .35)
        if gores: q = np.abs(np.sin(A * gores / 2 + .4)); d = d - .0065 * (1 - ss(0, .30, q)) * ss(0, .2, u) + .003 * q
        Q = Q + N * d[:, None]; Q[:, 1] += crease * ss(.3, .8, u) * 2.2 * (noise(np.cos(A) * 1.7 + 9, np.sin(A) * 1.7 + seed, 2.) - .5)
        a, b = math.radians(lean), math.radians(back); x, y, z = Q[:, 0], Q[:, 1], Q[:, 2]; x, y = x * math.cos(a) + y * math.sin(a), y * math.cos(a) - x * math.sin(a); z, y = z * math.cos(b) - y * math.sin(b), y * math.cos(b) + z * math.sin(b)
        y = y + cy - 1.575 - .058 * (low - .5) * (1 - ss(0, .55, u)); P[i] = np.stack([x + cx, -(z + cz - .020), y], 1)
        k = .74 + .34 * noise(np.cos(A) * 6 + seed, np.sin(A) * 6, cy * 60) + .22 * (g - .5 if lumps[0] else f2); c = np.array([hx(col(i, t)) for t in A]) if callable(col) else hx(col); C[i] = c * k[:, None]
        if lumps[0]: C[i] *= (.70 + .55 * ss(.2, .75, g))[:, None]
    return loft(P, np.clip(C, 0, 1), -Z_, Z_, C[-1].mean(0), seed)
def band(col, y0, high, thick, seed=0, grow=.010, n=28, rag=.003, lumps=(0., 40.)):
    """what goes round the edge: turned up, or a thin roll of fleece; nowhere quite as wide as next to it"""
    P, C = np.zeros((n + 1, 6, 3)), np.zeros((n + 1, 6, 3)); K = np.arange(6) / 6 * 6.2832 + .5236
    for i in range(n + 1):
        t = (i % n) / n * 6.2832 - math.pi; x, z = skull(t, 0, grow); z += .020; r = math.hypot(x, z); ux, uz = x / r, z / r; g = one(math.cos(t) * 3 + seed, math.sin(t) * 3); h = high * (.84 + .36 * g); yy = y0 - 1.575 - .058 * ((1 - math.cos(t)) / 2 - .5) + rag * (one(math.cos(t) * 5 + seed, math.sin(t) * 5, 4) - .5) * 2
        e = noise(np.cos(K) * 1.3 + math.cos(t) * r * lumps[1], np.sin(K) * 1.3 + math.sin(t) * r * lumps[1], seed); o = np.sign(np.cos(K)) * np.abs(np.cos(K)) ** .7 * thick / 2 + lumps[0] * (e - .4) * np.cos(K); v = np.sign(np.sin(K)) * np.abs(np.sin(K)) ** .7 * h / 2 + lumps[0] * (e - .4) * np.sin(K); P[i] = np.stack([ux * (r + o), -(uz * (r + o) - .020), yy + h / 2 + v], 1); C[i] = hx(col) * (.66 + .50 * noise(np.cos(K) + math.cos(t) * 7, np.sin(K) + math.sin(t) * 7, seed + 2) + (.30 * (e - .5) if lumps[0] else 0))[:, None]
    s = loft(P, np.clip(C, 0, 1), X_, X_, hx(col), seed, caps=False); v = np.cross(s.p[s.f[0, 1]] - s.p[s.f[0, 0]], s.p[s.f[0, 2]] - s.p[s.f[0, 0]])
    if v @ (s.p[s.f[0]].mean(0) - P[0].mean(0)) < 0: s.f = s.f[:, ::-1]; s.normals()
    return s
def locks(rows, col, seed=0, tiers=((.03, .24, 27), (.16, .38, 27), (.30, .53, 24), (.45, .68, 21), (.60, .82, 16), (.74, .94, 11), (.87, 1., 6))):
    """the wool of a pelt: rows of locks that lie down over each other, each with its own point and its own shade. tiers: how far up a row hangs down to, where it is fast, how many"""
    R = np.random.RandomState(seed); q = np.array(rows, float); m = len(q) - 1; L = []
    def at(t, u, o):
        f = np.clip(u, 0, 1) * m; i = min(int(f), m - 1); cx, cy, cz, w = lerp(q[i], q[i + 1], f - i)[:4]; x, z = skull(t, 0, .002); r = math.hypot(x, z + .020); return G(x * (w + o / r) + cx, cy - 1.575 - .058 * ((1 - math.cos(t)) / 2 - .5) * (1 - float(ss(0, .55, u))), (z + .020) * (w + o / r) + cz - .020)
    for k, (lo, hi, n) in enumerate(tiers):
        J = np.cumsum(R.uniform(.7, 1.3, n)); J = J / J[-1] * 6.2832 + k * .4
        for i in range(n):
            a, b = J[i - 1] - (6.2832 if i == 0 else 0), J[i]; d = R.uniform(-.075, .055); s_ = R.uniform(-.8, .8) * (b - a); out_ = R.uniform(.006, .019); p = np.array([at(a, hi, .001), at(b, hi, .001), at(a - .02, lerp(hi, lo, .62) + d, .006), at(b + .02, lerp(hi, lo, .62) + d, .006), at((a + b) / 2, lerp(hi, lo, .5), .013), at((a + b) / 2 + s_, lo - .03 + d, out_)])
            s = Skin.of(p, [(0, 4, 1), (0, 2, 4), (1, 4, 3), (2, 5, 4), (4, 5, 3)]); c = hx(col) * R.uniform(.86, 1.10); s.c = np.clip(np.array([.80, .80, .76, .76, 1.02, 1.14])[:, None] * c, 0, 1); s.normals()
            if s.n[4] @ (p[4] - G(0, 1.76 - 1.575, -.02)) < 0: s.f = s.f[:, ::-1]; s.normals()
            u = p - G(0, 1.74 - 1.575, -.02); u /= np.linalg.norm(u, axis=1, keepdims=True); s.n = s.n * .5 + u; s.n /= np.linalg.norm(s.n, axis=1, keepdims=True); L.append(s)
    return L
def cap(kind):
    """soft caps, none like iron: felt whose top has fallen over to one side; a sheepskin with its wool out; a sewn one of four pieces; one looped of thick yarn with its slack hanging behind"""
    if kind == 'felt': return [softly([(0, 1.718, 0, 1.00, 0, 0), (0, 1.744, 0, 1.07, 0, 0), (.002, 1.776, -.001, 1.05, 0, 2), (.006, 1.806, -.004, .95, 4, 4), (.014, 1.834, -.008, .77, 14, 5), (.036, 1.850, -.016, .61, 34, 6), (.068, 1.853, -.026, .46, 60, 6), (.100, 1.838, -.036, .33, 90, 6), (.126, 1.806, -.044, .22, 116, 4), (.140, 1.774, -.048, .10, 130, 0)], '#75624a', 24, 3, .006, .0090), band('#665340', 1.702, .030, .010, 3, .006, 22)]
    if kind == 'fleece':
        rows = [(0, 1.708, 0, 1.00, 0, 0), (0, 1.724, 0, 1.04, 0, 0), (0, 1.748, 0, 1.05, 0, 0), (.002, 1.778, -.002, 1.03, 0, 0), (.004, 1.806, -.005, .95, 0, 0), (.007, 1.830, -.010, .82, 0, 0), (.010, 1.848, -.016, .62, 0, 0), (.012, 1.858, -.021, .36, 0, 0), (.012, 1.861, -.024, .10, 0, 0)]; return [softly(rows, '#7d6d56', 16, 8, .001, .002)] + locks(rows, '#a8957a', 8)
    if kind == 'sewn':
        n = 28; b = softly([(0, 1.722, 0, 1.01, 0, 0), (-.001, 1.744, 0, 1.10, 0, 0), (-.004, 1.770, -.002, 1.11, -2, 1), (-.010, 1.796, -.006, 1.04, -6, 3), (-.018, 1.818, -.012, .91, -11, 6), (-.028, 1.834, -.020, .73, -17, 10), (-.040, 1.843, -.029, .53, -24, 15), (-.053, 1.844, -.038, .32, -32, 22), (-.064, 1.838, -.045, .12, -40, 30)], lambda i, t: ('#7a5140', '#8f8064')[int(math.floor((t + .2) / 1.5708 + 8)) % 2], n, 6, .006, .0110, gores=4)
        seams = [tube([b.p[i * n + k] for i in range(9)], [.0032], 3, 8, hx('#43332a')) for k in (int(round(((q * 1.5708 - .2) + math.pi) / 6.2832 * n)) % n for q in range(4))]; return [b, *seams, band('#96866c', 1.700, .030, .011, 8, .005, 22, lumps=(.006, 60.))]
    R = [(0, 1.712), (0, 1.728), (0, 1.744), (0, 1.760), (-.001, 1.776), (-.003, 1.792), (-.007, 1.808), (-.012, 1.823), (-.019, 1.837), (-.028, 1.848), (-.040, 1.855), (-.054, 1.856), (-.066, 1.850)]; W = [1, 1.02, 1.03, 1.04, 1.04, 1.02, .99, .94, .86, .75, .60, .40, .15]; B = [0, 0, 0, 0, 1, 2, 4, 6, 9, 13, 18, 24, 30]
    return [softly([(.004 * i / 12, y, z, W[i] + (.007 if i % 2 else -.007), 0, B[i]) for i, (z, y) in enumerate(R)], lambda i, t: '#8a5040' if i in (5, 6) else ('#ab9d83' if i % 2 else '#978a72'), 24, 11, .006, .0085), band('#9d9078', 1.701, .032, .012, 12, .011, 22)]
def straw_hat():
    rim = lambda t: 1.752; n = 30; L = [shell(rim, 1.872, ('#cdb375', '#cdb375'), .004, n, 7, .004, 3, None, .006, .006)]; P = np.zeros((n + 1, 4, 3)); C = np.zeros((n + 1, 4, 3))
    for i in range(n + 1):
        t = lerp(-math.pi, math.pi, i / n)
        for j, u in enumerate((0, .33, .66, 1)): x, z = skull(t, -.05, .004 + .135 * u); g = one(math.cos(t) * 9, math.sin(t) * 9, j * 3); P[i, j] = (x, 1.757 - 1.575 - .010 * u + .026 * u * math.cos(t) - .010 * u * math.cos(t * 2) + .010 * (g - .5) * u, z); C[i, j] = hx('#c9ad6b' if j % 2 else '#dcc68c') * (.78 + .36 * g)
    L.append(cloth(P, np.clip(C, 0, 1), .006)); Q = [(lambda q: G(q[0], 1.772 - 1.575, q[1]))(skull(t, .05, .011)) for t in np.linspace(-math.pi, math.pi, 25)]; L.append(tube(Q, [.008], 5, 24, hx('#7d4a36'))); return L
# ---- for the second round of what they do: flowers, wool and rope, dough, a spade, games and music, what is borne on the back and under an arm
def sprig(n=7, seed=3, cols=('#f2efe2', '#7f8fc4', '#e2c04a')):
    """flowers in a fist: nought in the fist, the heads above the thumb"""
    R = np.random.RandomState(seed); L = []
    for i in range(n):
        a = R.uniform(0, 6.28); d = R.uniform(.02, .075); h = R.uniform(.13, .22); x, z = math.cos(a) * d, math.sin(a) * d
        L.append(haft([(-x * .25, -.09, -z * .25), (x * .15, .03, z * .15), (x, h, z)], [.0028, .0022], ('#6d7f3f', '#7d8c4a')[i % 2], 3, 2, i)); L.append(wool((x, h + .006, z), 1, i, cols[i % len(cols)], (.017, .012, .017), 6, 4, .3))
        if i % 2: L.append(flat([[(x * .4, .05, z * .4 - .006), (x * .4, .05, z * .4 + .006)], [(x * 1.3, .085, z * 1.3 - .009), (x * 1.3, .085, z * 1.3 + .009)], [(x * 2., .09, z * 2.), (x * 2. + .002, .09, z * 2.)]], .002, '#71853f'))
    return L
def lyre():
    """as the ones out of the graves: a long flat box, its two arms and the yoke over them, six strings. Nought is the middle of its foot, up it goes, its face toward z"""
    W = [(0, .060), (.03, .092), (.16, .100), (.30, .098), (.40, .092)]; L = [flat([[(-w, y, -.006), (w, y, -.006)] for y, w in W], .030, '#8a6238')]
    for q in (-1, 1): L.append(tube([G(q * .078, .39, -.006), G(q * .080, .52, -.006), G(q * .074, .66, -.006)], [.0165, .0145, .0165], 6, 5, woody('#8a6238', .12, 9)))
    L += [haft([(-.090, .665, -.006), (0, .680, -.006), (.090, .665, -.006)], [.0170, .0180, .0170], '#7a532e', 6, 4), board(G(-.045, .14, .016), G(.045, .14, .016), .008, .014, (0, 0, 1), '#d9c79c', 2, 2)]
    L += [cord([G(lerp(-.030, .030, i / 5), .04, .012), G(lerp(-.032, .032, i / 5), .14, .026), G(lerp(-.040, .040, i / 5), .68, .012)], .0016, '#e8ddc0', sides=3) for i in range(6)]
    return L + [wool((lerp(-.05, .05, i / 5), .694, -.006), 1, i, '#d9c79c', (.0045, .012, .0045), 5, 3, .05) for i in range(6)]
def flute():
    f = haft([(0, -.10, 0), (.002, 0, 0), (0, .10, 0)], [.0085, .0072, .0080], '#e2d6b6', 8, 6); return [f] + [ball(G(0, y, .0072), .0030, 1, hx('#4a3a28'), 5, 3, 0, 0) for y in (-.06, -.03, .0)]
def tarbrush(): return [haft([(0, -.09, 0), (0, .20, 0)], [.0125, .0110], WORN, 6, 3), wool((0, .235, 0), 1, 5, '#2c231c', (.026, .055, .020), 8, 6, .25), wound(.185, .215, .017, '#a98d63')]
def pole(): return [haft([(0, 0, 0), (.006, .7, .003), (0, 1.45, 0)], [.0190, .0170, .0160], '#8f7a5c', 7, 7, 4)]
def spade():
    B = [(0, .055), (.05, .080), (.16, .082), (.24, .070), (.28, .020)]; E = [(-.004, .050), (0, .076), (.055, .086), (.075, .080)]
    return [haft([(0, .24, 0), (.004, .7, 0), (0, 1.12, 0)], [.0165, .0150, .0150], ASH, 7, 6), haft([(-.055, 1.125, 0), (.055, 1.125, 0)], .0145, WORN, 6, 2), flat([[(-w, y, 0), (w, y, 0)] for y, w in B], .017, '#a98a5c'), flat([[(-w, y, 0), (w, y, 0)] for y, w in E], .021, IRON, BRIGHT)]
def dough(): a = wool((0, .035, 0), 1, 7, '#e6d8b8', (.105, .045, .085), 12, 7, .16); return [a, wool((.045, .060, .02), 1, 3, '#eadfc4', (.055, .028, .048), 9, 5, .2)]
def loaf(): a = wool((0, 0, 0), 1, 7, '#b98a4e', (.105, .020, .105), 14, 5, .10); a.c = np.clip(a.c * (.75 + .4 * noise(a.p[:, 0] * 40, a.p[:, 1] * 40, a.p[:, 2] * 9))[:, None], 0, 1); return [a]
def tafl():
    """a board of nine by nine with its men: nought is the middle of its underside"""
    L = [board(G(-.21, .012, 0), G(.21, .012, 0), .42, .022, (0, 0, 1), '#9a7446', 2, 3)] + [haft([(-.215, .020, q * .212), (.215, .020, q * .212)], .009, '#6f4f2e', 4, 1) for q in (-1, 1)] + [haft([(q * .212, .020, -.215), (q * .212, .020, .215)], .009, '#6f4f2e', 4, 1) for q in (-1, 1)]
    for i in range(1, 9): u = -.198 + i * .044; L += [flat([[(u - .0012, .0245, -.198), (u + .0012, .0245, -.198)], [(u - .0012, .0245, .198), (u + .0012, .0245, .198)]], .0012, '#4f3820'), flat([[(-.198, .0245, u - .0012), (-.198, .0245, u + .0012)], [(.198, .0245, u - .0012), (.198, .0245, u + .0012)]], .0012, '#4f3820')]
    men = [(0, 0, 2), (1, 0, 1), (-1, 0, 1), (0, 1, 1), (0, -2, 1), (2, 1, 1), (-3, 1, 0), (-4, 0, 0), (4, 1, 0), (3, -1, 0), (0, 4, 0), (1, 3, 0), (-1, -4, 0), (0, -3, 0), (-2, 2, 0), (4, -2, 0)]
    return L + [wool((x * .044, .024 + (.016 if k == 2 else .011), z * .044), 1, x * 3 + z, ('#3e2f24', '#e4d8ba', '#c99a4a')[k], (.0125, .020 if k == 2 else .014, .0125), 6, 5, .05) for x, z, k in men]
def man_(): return [wool((0, .012, 0), 1, 2, '#e4d8ba', (.0125, .014, .0125), 6, 5, .05)]
def crook(): return [tube(GG([(0, 0, 0), (.008, .6, .004), (-.004, 1.2, 0), (0, 1.62, 0), (0, 1.74, .03), (0, 1.765, .085), (0, 1.72, .130), (0, 1.675, .125)]), [.0135, .0145, .0150, .0150, .0145, .0130, .0115, .0100], 7, 15, woody('#8a7250', .2, 4), cap=True)]
def pack():
    """nought is between his shoulder blades, z behind him is less: a sack in a frame of bent ash, a rolled skin over it, straps to his shoulders"""
    L = [wool((0, -.16, -.13), 1, 5, '#8c7450', (.165, .215, .105), 12, 9, .16), wool((0, .075, -.12), 1, 8, '#7a5a3e', (.125, .060, .075), 10, 6, .14)]; r = tube([G(-.24, .13, -.13), G(0, .150, -.135), G(.24, .13, -.13)], [.058, .062, .058], 9, 6, lambda t, A, p: np.clip(hx('#a99a80') * (.7 + .4 * noise(p[:, 0] * 30, p[:, 1] * 60, p[:, 2] * 60))[:, None], 0, 1), cap=True); L.append(r)
    for q in (-1, 1): L += [cord([G(q * .13, .20, -.12), G(q * .13, .06, -.075), G(q * .13, .13, -.20)], .008, '#5b4128', sides=4), haft([(q * .15, .19, -.045), (q * .165, -.05, -.030), (q * .15, -.36, -.045)], .0105, ASH, 5, 4, q), tube([G(q * .115, .135, -.05), G(q * .118, .150, .045), G(q * .125, .06, .115), G(q * .140, -.10, .105), G(q * .165, -.24, .02), G(q * .15, -.30, -.04)], [.013, .015, .014, .012, .012, .012], 5, 10, hx('#5e4329'))]
    return L + [haft([(-.17, y, -.045), (.17, y, -.045)], .010, ASH, 5, 2, y * 9) for y in (-.34, .12)]
def woolcomb():
    """nought in the fist, its teeth toward x, a tuft of fleece in them"""
    L = [haft([(0, -.07, 0), (.003, .05, 0), (0, .165, 0)], [.0135, .0120, .0140], WORN, 6, 4), haft([(0, .165, -.066), (0, .172, 0), (0, .165, .066)], [.0140, .0165, .0140], ASH, 6, 3, 3)]
    for r, (y, n) in enumerate(((.160, 9), (.176, 8))):
        for z in np.linspace(-.058, .058, n) + (0 if r == 0 else .0): L.append(tube(GG([(.008, y, z), (.062, y - .002, z), (.110, y - .012, z)]), [.0022, .0019, .0007], 3, 2, hx('#4d5156')))
    return L + [wool((.046, .168, 0), 1, 11, YARN, (.030, .026, .062), 9, 6, .30), wool((.070, .205, .012), 1, 5, '#e9e3d3', (.022, .040, .040), 8, 5, .34)]
def fleeces():
    """combed wool, wound into soft balls"""
    return [wool(c, 1, i * 3 + 2, col, (r, r * .72, r * .9), 9, 6, .16) for i, (c, r, col) in enumerate((((-.07, .055, .03), .080, YARN), ((.075, .050, .055), .072, '#d2c7b0'), ((.01, .050, -.070), .076, '#e9e3d3'), ((.015, .120, .015), .066, '#c9bda4')))]
def tub():
    """to wash in, on three short legs: its rim is 0.56 high"""
    r, y0, y1 = .315, .20, .56
    st = lambda A, z, i: np.clip(hx('#a08259') * (.78 + .30 * noise(np.floor(A / 6.2832 * 20 + .01) * 7.3, z * 3, z * 0))[:, None] * np.where(np.abs((A / 6.2832 * 20) % 1) < .10, .70, 1.)[:, None], 0, 1)
    L = [lathe([(.0005, y0), (r - .045, y0), (r, y1), (r - .020, y1), (r - .062, y0 + .03), (.0005, y0 + .03)], 20, st, (0, 0, 0))]
    for y in (y0 + .07, y1 - .07): q = lerp(r - .045, r, (y - y0) / (y1 - y0)) + .003; L.append(tube([G(math.cos(a) * q, y, math.sin(a) * q) for a in np.linspace(0, 6.2832, 21)], [.0095], 4, 20, hx('#6a5136')))
    for a in (.5, 2.6, 4.7): c, d = math.cos(a), math.sin(a); L.append(haft([(c * .27, .0, d * .27), (c * .235, .24, d * .235)], [.024, .028], WORN, 6, 2, a))
    P = np.zeros((6, 8, 3)); C = np.zeros((6, 8, 3))      # a piece of the washing hangs over the rim
    for i, u in enumerate(np.linspace(-.42, .42, 6)):
        for j, (k, y) in enumerate([(-.10, y1 - .13), (-.05, y1 - .05), (-.028, y1 + .012), (.004, y1 + .024), (.024, y1 + .004), (.024, y1 - .08), (.020, y1 - .16), (.022, y1 - .22 - .03 * math.sin(i * 2.))]): t = 2.5 + u; q = r + k + .012 * math.sin(i * 2.4 + j * .5); P[i, j] = (math.cos(t) * q, y, math.sin(t) * q); C[i, j] = hx('#b7b3a4') * (.80 + .26 * one(i * 1.3, j * 1.1, 2.))
    return L + [water(0, y1 - .105, r - .040), cloth(P, np.clip(C, 0, 1), .009)]
def dicing():
    """a hide spread on the ground to throw on, a few bits of hacked silver at its side"""
    R = np.random.RandomState(5); n, m = 3, 15; P = np.zeros((n, m, 3)); C = np.zeros((n, m, 3))
    for i, k in enumerate((.02, .55, 1.0)):
        for j, a in enumerate(np.linspace(0, 6.2832, m)): q = k * (1 + (.13 * math.sin(a * 3 + 1) + .09 * math.sin(a * 5)) * (k > .9)); P[i, j] = (math.cos(a) * .30 * q, .010 + .010 * one(a * 2, k * 3, 1.) * (k > .1), math.sin(a) * .23 * q); C[i, j] = hx('#8d6a48') * (.84 + .26 * one(math.cos(a) * 3, math.sin(a) * 3, k))
    P[:, -1] = P[:, 0]; C[:, -1] = C[:, 0]
    return [cloth(P, np.clip(C, 0, 1), .008)] + [haft([(x, .024, z), (x + d, .026, z + e)], .0065, c, 5, 1, i) for i, (x, z, d, e, c) in enumerate(((.17, .06, .030, .010, '#c3c7c8'), (.20, .03, .020, -.022, '#aeb4b6'), (.15, .02, .034, -.006, '#d0d2d0'), (-.19, -.02, .026, .016, '#bfc4c5'), (-.17, -.06, .018, .026, '#a9afb2')))]
def dice(k):
    """two of bone, longer than broad"""
    o = ((-.028, .4, .010), (.030, 1.9, -.014)) if k == 1 else ((-.012, 2.7, -.026), (.036, .9, .020)); L = []
    for x, a, z in o:
        c, s = math.cos(a), math.sin(a); L.append(haft([(x - c * .017, .031, z - s * .017), (x + c * .017, .031, z + s * .017)], .0150, '#e8dfc6', 4, 1, a))
    return L
def cartbed():
    """a hand cart, laden, without its wheels: he stands between the shafts, nought is on the ground under him, the axle 0.33 up and 1.42 behind"""
    L = []
    for q in (-1, 1):
        L += [haft([(q * .40, .885, .10), (q * .395, .82, -.20), (q * .33, .53, -.88), (q * .31, .47, -1.12), (q * .31, .455, -1.92)], [.0190, .0205, .0240, .0250, .0230], ASH, 7, 8, q), haft([(q * .31, .335, -1.42), (q * .31, .46, -1.42)], .036, WORN, 5, 1, q)]
        L += [haft([(q * .31, .46, z), (q * .335, .735, z)], .0135, WORN, 5, 1, z * 5) for z in (-1.02, -1.45, -1.87)] + [flat([[(q * (.300 + .026 * k), y, z), (q * (.300 + .026 * k + .012), y + .100, z)] for z in (-.98, -1.45, -1.91)], .015, c) for k, y, c in ((0, .500, '#8d7250'), (.5, .612, '#9c7f58'))]
    L += [haft([(-.52, .33, -1.42), (.52, .33, -1.42)], .0245, WORN, 7, 3, 2)] + [haft([(-.33, .452, z), (.33, .452, z)], .018, ASH, 5, 2, z * 7) for z in (-1.02, -1.86)]
    L += [flat([[(x - .048, .485, z), (x + .048, .485, z)] for z in (-.97, -1.45, -1.92)], .018, ('#8d7250', '#9c7f58', '#84694a')[i % 3]) for i, x in enumerate(np.linspace(-.25, .25, 6))]
    L += [flat([[(x, .50, z), (x, .70, z)] for x in (-.29, 0, .29)], .016, '#94784f') for z in (-.985, -1.905)]
    sacks = [((-.13, .635, -1.20), (.145, .150, .200), '#b5a27e', 4), ((.14, .625, -1.24), (.140, .145, .215), '#a59069', 9), ((-.10, .63, -1.62), (.165, .145, .200), '#a89671', 2), ((.15, .615, -1.68), (.125, .130, .190), '#bba984', 7), ((.02, .800, -1.40), (.165, .110, .215), '#af9b76', 5)]
    for c, q, col, i in sacks: L += [wool(c, 1, i, col, q, 9, 7, .13)]
    return L + [wool((.02 + .02, .845, -1.62), 1, 3, '#a08c66', (.040, .036, .055), 6, 4, .2), haft([(-.30, .77, -1.80), (.30, .79, -1.77)], .055, '#7a5a3e', 8, 3, 5)]
def cartlegs():
    """what a hand cart stands on when he has let go of the shafts: a leg under each, pinned to it, and a rail from the one to the other"""
    return [haft([(q * .372, 0, -.47), (q * .366, .35, -.48), (q * .362, .72, -.49)], [.0190, .0175, .0165], WORN, 6, 4, q) for q in (-1, 1)] + [haft([(-.372, .27, -.478), (.372, .27, -.478)], .0135, ASH, 5, 2, 3)]
def pan():
    """an iron pan on a long haft for the embers, with a flat loaf in it (such lie in graves at Birka). Nought where the haft meets it; the pan lies level when the haft goes up from it at 30 degrees."""
    s, c = math.sin(math.radians(30)), math.cos(math.radians(30)); up, to = np.array([0, s, c]), np.array([0, -c, s])
    def lies(a, y):      # (what the makers give back lies as Blender has it: x, -z, y)
        q = a.p[:, :1] * np.array([[1., 0, 0]]) + (a.p[:, 2:3] + y) * up - a.p[:, 1:2] * to + to * .125; a.p = np.stack([q[:, 0], -q[:, 2], q[:, 1]], 1); return a
    plate = wool((0, 0, 0), 1, 3, '#4b4844', (.132, .007, .132), 18, 4, .0); rim = tube([G(math.cos(t) * .130, 0, math.sin(t) * .130) for t in np.linspace(0, 6.2832, 21)], [.0065], 5, 20, hx('#55514b'))
    return [lies(plate, 0), lies(rim, .010), lies(loaf()[0], .024), haft([(0, -.03, 0), (0, .20, .0), (0, .42, 0)], [.0075, .0085, .0095], '#4b4844', 6, 3), haft([(0, .40, 0), (0, .66, 0), (0, .92, 0)], [.0150, .0135, .0145], ASH, 7, 4)]
def wheel():
    """of a hand cart: nought in its middle, the axle along x; eight spokes and 0.3295 to its rim, so that it goes round once while he takes two steps"""
    r = .3110; L = [tube([G(0, math.cos(a) * r, math.sin(a) * r) for a in np.linspace(0, 6.2832, 25)], [.0262], 4, 24, woody('#8a6f4c', .2, 5)), haft([(-.075, 0, 0), (0, 0, 0), (.075, 0, 0)], [.036, .050, .036], WORN, 8, 4)]
    return L + [haft([(0, math.cos(a) * .035, math.sin(a) * .035), (0, math.cos(a) * .300, math.sin(a) * .300)], [.0155, .0125], ASH, 5, 1, a) for a in np.arange(8) * 6.2832 / 8]
def leatherball(): a = wool((0, 0, 0), 1, 2, '#8d5f3a', (.075, .075, .075), 11, 8, .04); th = np.arctan2(a.p[:, 1], a.p[:, 0]); a.c = np.clip(a.c * np.where(np.abs(np.sin(th * 2)) < .16, .6, 1.)[:, None], 0, 1); return [a]
def goose():
    """under an arm: nought in the middle of its body, its breast toward z, the neck up"""
    L = [wool((0, 0, 0), 1, 4, '#d8d3c6', (.095, .100, .200), 12, 9, .06)]; n, m = 8, 7; path = [(0, .030, .150), (0, .085, .205), (0, .165, .225), (0, .245, .215), (0, .300, .215), (0, .318, .240), (0, .312, .275)]; L.append(tube(GG(path), [.058, .036, .024, .021, .027, .026, .016], m, 14, hx('#cfc9ba'), cap=True))
    L.append(tube(GG([(0, .314, .268), (0, .305, .300), (0, .300, .322)]), [.0140, .0110, .0060], 6, 3, hx('#d08a3a'), cap=True)); L += [ball(G(q * .021, .325, .252), .0045, 1, hx('#2a221c'), 5, 3, 0, 0) for q in (-1, 1)]
    for q in (-1, 1): L.append(flat([[(q * .096, .055, .10), (q * .100, -.040, .09)], [(q * .104, .060, -.02), (q * .106, -.045, -.04)], [(q * .080, .045, -.17), (q * .078, -.010, -.17)], [(q * .035, .030, -.27), (q * .034, .015, -.27)]], .012, '#a29a8a', '#7f776a'))
    return L + [flat([[(-.055, .040, -.17), (.055, .040, -.17)], [(-.040, .050, -.28), (.040, .050, -.28)]], .012, '#ece8dc')]
def jug():
    """nought in the fist about its handle; its mouth toward z"""
    c = lambda A, z, i: np.clip(hx('#8a5f42') * (.80 + .3 * noise(np.cos(A) * 3, np.sin(A) * 3, z * 30))[:, None], 0, 1); q = lathe([(.0005, -.115), (.058, -.115), (.080, -.050), (.074, .020), (.044, .070), (.046, .105), (.038, .105), (.036, .070), (.0005, .055)], 14, c, G(0, 0, .105)); return [q, tube(GG([(0, .075, .062), (0, .080, .015), (0, .030, -.004), (0, -.030, .004), (0, -.060, .030)]), [.0105, .0100, .0105, .0100, .0090], 6, 8, hx('#7f573c'))]
def netover():
    """a net in a bundle over one shoulder: nought on the shoulder, before him it is held, behind him it hangs to the hip with its floats"""
    K = np.array([(.0, -.20, .235), (0, -.02, .165), (0, .055, .04), (0, .04, -.09), (0, -.10, -.165), (0, -.30, -.185), (0, -.52, -.175)]); T = np.linspace(0, 1, len(K)); L = []; R = np.random.RandomState(4)
    for i in range(15):
        a = i / 15 * 6.283; w = .055 + .02 * R.rand(); P = []
        for v in np.linspace(0, 1, 11): k = w * (.45 + .85 * v) * (1 + .25 * math.sin(v * 13 + i * 2.1)); x, y, z = [np.interp(v, T, K[:, j]) for j in range(3)]; P.append((x + math.cos(a + v * 1.6) * k, y + math.sin(a + v * 1.6) * k * (.55 if v < .6 else .25), z + math.sin(a + v * 1.6) * k * .45))
        L.append(tube(GG(P), [.0060], 3, 12, hx(('#7a684a', '#8b7856', '#6b5b40')[i % 3])))
    L += [ball(G(R.uniform(-.07, .07), y, -.19 - R.rand() * .03), .024, int(y * 90) % 7, hx('#b08a55'), 7, 5, .1, 0) for y in (-.28, -.38, -.46, -.55)]; return L + [cord([G(math.cos(a) * .050, -.12 + math.sin(a) * .02, .215 + math.sin(a) * .03) for a in np.linspace(0, 6.3, 9)], .007, '#a08a62', sides=4)]
def baby():
    """swaddled: nought in the middle, its head toward x (his left)"""
    n, m = 9, 9; A = np.arange(m) / m * 6.2832; P = np.zeros((n, m, 3)); C = np.zeros((n, m, 3)); R = [.022, .045, .058, .068, .074, .074, .068, .060, .046]
    for i, t in enumerate(np.linspace(-.24, .13, n)):
        for j, a in enumerate(A): k = R[i] * (1 + .05 * math.sin(a * 2 + i * 2.2)); P[i, j] = G(t, math.sin(a) * k * .9, math.cos(a) * k); C[i, j] = hx('#d6cbb2') * (.80 + .16 * (.5 + .5 * math.sin(a + i * 2.1))) * (.9 + .2 * one(i, j * 2., 1.))
    h = wool((.185, .012, 0), 1, 2, '#e0aa86', (.056, .054, .052), 10, 8, .02); cap = wool((.200, .004, -.004), 1, 3, '#b9a47c', (.058, .062, .060), 10, 7, .06); return [loft(P, np.clip(C, 0, 1), -X_, X_, hx('#cfc3a8')), h, cap]
def playthings():
    """what a child has set up on the ground: a pen of twigs, cows of cones with twigs for legs"""
    R = np.random.RandomState(6); L = []
    for i in range(12): a = lerp(-.4, 4.6, i / 11); x, z = math.cos(a) * .17, math.sin(a) * .13; L.append(haft([(x, -.01, z), (x + R.uniform(-.01, .01), R.uniform(.05, .08), z)], [.0050, .0035], ('#8a7250', '#6f5a40')[i % 2], 4, 1, i))
    for i in range(11): a, b = [lerp(-.4, 4.6, (i + k) / 11) for k in (0, 1)]; L.append(haft([(math.cos(a) * .17, .040, math.sin(a) * .13), (math.cos(b) * .17, .044, math.sin(b) * .13)], .0032, '#7d6748', 3, 1, i))
    for x, z, t in ((-.05, .02, .4), (.06, -.04, 2.2), (.03, .05, 4.0), (.26, .06, 5.2)):
        c, s_ = math.cos(t), math.sin(t); L.append(tube([G(x - c * .032, .038, z - s_ * .032), G(x, .040, z), G(x + c * .032, .040, z + s_ * .032)], [.008, .016, .010], 6, 4, hx('#7a5232'), lambda u, A: .2 * np.sin(u * 60 + A * 3), cap=True)); L += [haft([(x + c * a - s_ * b, 0, z + s_ * a + c * b), (x + c * a * .8, .036, z + s_ * a * .8)], .0024, '#a08560', 3, 1) for a in (-.02, .02) for b in (-.012, .012)]
    return L
def coil():
    L = [cord([G(math.cos(a) * (.13 + .03 * math.sin(a * .37)), .012 + a / 6.283 * .011, math.sin(a) * (.13 + .03 * math.cos(a * .41))) for a in np.linspace(0, 6.283 * 4, 56)], .010, '#b39a6c', sides=5)]; return L + [cord([G(.13, .05, 0), G(.05, .20, -.10), G(0, .42, -.12)], .010, '#b39a6c', sides=5)] * 0
def clod(): return [wool((0, .05, .02), 1, 6, '#4a382a', (.070, .075, .038), 8, 6, .35), wool((.02, .16, .018), 1, 2, '#5a4634', (.045, .040, .028), 7, 5, .4), flat([[(-.03, .10, .05), (-.02, .10, .052)], [(-.045, .15, .075), (-.04, .15, .076)]], .002, '#71853f')]
def lyingcod():
    """one fish on its side, nought in its middle, its head toward x"""
    L = cod(.42, 2)
    for a in L: a.p = np.stack([-(a.p[:, 2] + .27), a.p[:, 1], a.p[:, 0] + .030], 1); a.n = None; a.normals()
    return L
def sledge():
    """a sledge a man draws, laden: nought is on the ground under his heels, it stands behind him, its rope comes up over his shoulder"""
    L = []
    for q in (-1, 1):
        L.append(tube(GG([(q * .24, .20, -.92), (q * .24, .085, -1.00), (q * .24, .022, -1.14), (q * .24, .020, -1.70), (q * .24, .022, -2.12)]), [.020, .024, .026, .026, .022], 6, 9, woody(ASH, .16, 3, q), cap=True)); L += [haft([(q * .24, .03, z), (q * .22, .19, z)], .017, WORN, 5, 1, z) for z in (-1.24, -1.62, -2.02)]
    L += [haft([(-.28, .195, z), (.28, .195, z)], .019, ASH, 6, 2, z * 7) for z in (-1.24, -1.62, -2.02)] + [flat([[(x - .054, .222, z), (x + .054, .222, z)] for z in (-1.10, -1.60, -2.12)], .020, ('#8d7250', '#9c7f58')[i % 2]) for i, x in enumerate((-.18, -.06, .06, .18))]
    R = np.random.RandomState(3)
    for i, (x, y) in enumerate([(-.17, .29), (-.06, .285), (.06, .29), (.17, .285), (-.11, .385), (.01, .39), (.12, .38), (-.04, .485), (.07, .48)]): L.append(haft([(x + R.uniform(-.02, .02), y, -1.20 + R.uniform(-.03, .03)), (x + R.uniform(-.02, .02), y, -1.98 + R.uniform(-.05, .05))], [.050, .046], ('#8a7358', '#7a6248', '#97805f')[i % 3], 6, 2, i))
    L += [cord([G(math.cos(a) * .255, .335 + math.sin(a) * .205, z) for a in np.linspace(-.35, math.pi + .35, 9)], .008, '#b39a6c', sides=4) for z in (-1.40, -1.80)]
    for q in (-1, 1): L.append(cord([G(q * .24, .20, -.92), G(q * .14 - .05, .72, -.52), G(-.10 + q * .035, 1.30, -.115)], .008, '#b39a6c', sides=4))
    return L + [tube(GG([(-.11, 1.30, -.115), (-.135, 1.475, -.055), (-.140, 1.500, .03), (-.120, 1.44, .10), (-.085, 1.33, .165), (-.06, 1.24, .20)]), [.012], 5, 9, hx('#b39a6c'))]
for n, f in dict(life_scythe=scythe, life_rake=rake, life_yoke=yoke, life_pail=lambda: pail(False), life_pailFull=lambda: pail(True), life_distaff=distaff, life_spindle=spindle, life_bat=bat, life_wet=lambda: heap(['#b7b3a4', '#a9a596'], 3), life_heap=lambda: heap(['#cfc6b0', '#8f4a3c', '#6d8296', '#c9bea2'], 5, .21, .16, .15), life_twist=twist,
                 life_cloth_1=lambda: hung('#dcd3be', 1.), life_cloth_2=lambda: hung('#a65440', 2.2), life_cloth_3=lambda: hung('#6f8ba3', 4.1), life_slab=slab, life_fishpair=fishpair, life_lapnet=lapnet, life_needle=needle, life_blank=blank, life_comb=comb, life_hone=hone, life_ladle=ladle,
                 life_tongs=lambda: tongs(False), life_stick=stick, life_sackover=sackover, life_broom=broom, life_water=lambda: [water(0, 0, .130)], life_shavings=shavings, life_bellowsBase=bellows_base, life_bellowsTop=bellows_top, life_line=bare_line, life_chips=chips, life_bucketFull=bucket_full,
                 life_kerchief_1=lambda: kerchief('#d8cfba', '#c9bda2', 2), life_kerchief_2=lambda: kerchief('#9c4a38', '#7f3a2c', 5), life_kerchief_3=lambda: kerchief('#6b8299', '#54697e', 9), life_kerchief_4=lambda: kerchief('#c2a25a', '#a88a48', 12),
                 life_cap_1=lambda: cap('felt'), life_cap_2=lambda: cap('looped'), life_cap_3=lambda: cap('sewn'), life_cap_4=lambda: cap('fleece'), life_straw=straw_hat,
                 life_cartBed=cartbed, life_wheel=wheel, life_woolcomb=woolcomb, life_fleeces=fleeces, life_tub=tub, life_dicing=dicing, life_dice_1=lambda: dice(1), life_dice_2=lambda: dice(2),
                 life_sprig=sprig, life_lyre=lyre, life_flute=flute, life_tarbrush=tarbrush, life_pole=pole, life_spade=spade, life_dough=dough, life_loaf=loaf, life_pan=pan, life_cartLegs=cartlegs, life_tafl=tafl, life_taflman=man_, life_crook=crook, life_pack=pack, life_ball=leatherball, life_goose=goose, life_jug=jug, life_netover=netover, life_baby=baby, life_play=playthings, life_coil=coil, life_clod=clod, life_cod=lyingcod, life_sledge=sledge).items():
    if want(n): out(n, f())
if want('life_tongsHot'): out('life_tongsHot', tongs(True), glow=True)
O.save()

"""KEEP=1 blender -b --factory-startup -P tools/sculpt/flues.py -- <work>/flues [name,name] : the ways out for the smoke of a fire no ridge is over (Robin, 2026-12-31: "Maybe a chimney should be added automatically in the roof above?"),
and the other fires he can have: a raised bed, a fireplace of clay on a frame of timber, one of stone. Laid out by game/src/flues.gd and hearths.gd, whose numbers stand here as well (HALF, HOOD, PLAIN, MOUTH, HEAD, BUILT, BACK).
flueClay*, flueStone*: a metre of flue, nought its foot. flueHood*: nought the middle of its mouth, its neck .72 up; the game draws its mouth out to the fires it hangs over. flueMouth: the same under a slope, in the straw from the middle up.
flueHead*: nought the top of the roof where it goes through; flueCollar lies round it. flueFrame: nought the top of the floor. fire*: nought what they stand on, their front toward -y. Brought in by tools/sculpt/one.sh."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
_a = sys.argv[sys.argv.index('--') + 1:]; sys.argv = ['x', '--', _a[0], 'none']
import build as B
from build import *
HALF, HOOD, PLAIN, HEAD, BUILT, BACK = .27, .72, .62, 1.45, 2.30, .15
DRY, GLOWS, STRAWY = 250 / 255, 242 / 255, .5      # the weights the game's shader and shades.gd read: under a roof, it glows, it is straw
WOOD = ['#5b4331', '#533c2b', '#644b37']; WATTLE = '#d9bd96'; SOOT = '#2a211b'; STN = ['#928c83', '#857f77', '#a19a8e', '#7b766f', '#978d7d']
def dry(L, w=DRY):
    for q in L: q.w = np.where((q.w == GLOWS) | (q.w == STRAWY), q.w, w)
    return L
def straw(L):
    for q in L: q.w[:] = STRAWY
    return L

# ---- a face of clay on wattle, or of soot, between two edges: a its foot, b its head, each (from, to)
def face(a0, a1, b0, b1, out, seed, c=WATTLE, nu=8, nv=9, bulge=.016, rough=.012, soot=0.):
    """clay smeared on by hand: it swells a little in the middle and is true at its ends, where the next begins"""
    a0, a1, b0, b1, out = (np.array(p, float) for p in (a0, a1, b0, b1, out)); u, t = np.meshgrid(np.linspace(0, 1, nu), np.linspace(0, 1, nv), indexing='ij'); U, T = u[..., None], t[..., None]; P = lerp(lerp(a0, a1, U), lerp(b0, b1, U), T)
    k = ss(0, .16, u) * ss(0, .16, 1 - u) * ss(0, .10, t) * ss(0, .10, 1 - t); g = noise(P[..., 0] * 5 + seed, P[..., 1] * 5, P[..., 2] * 4); P = P + out * (k * (bulge + rough * 2 * (g - .5)))[..., None]
    C = lerp(np.broadcast_to(hx(c), P.shape), hx('#b08e66'), (ss(.50, .80, noise(P[..., 0] * 3.1 + seed + 5, P[..., 1] * 3.1, P[..., 2] * 2.3)) * .55)[..., None]) * (.90 + .20 * noise(P[..., 0] * 19, P[..., 1] * 19, P[..., 2] * 19 + seed))[..., None]
    if soot: C = lerp(C, hx(SOOT), (ss(soot, 0, t) * .8 * (.6 + .8 * g))[..., None].clip(0, 1))
    return facing(skin(P, C), out)
def ring(h0, h1, z0, z1, seed, inside=False, off=(0, 0, 0, 0), **q):
    """four faces of a shaft or a funnel: h0 half as broad at its foot, h1 at its head (a number, or x0, x1, y0, y1)"""
    r = lambda h: h if isinstance(h, tuple) else (-h, h, -h, h); a, b = r(h0), r(h1); L = []
    for i, (p, s) in enumerate((((0, 2), (1, 2)), ((1, 2), (1, 3)), ((1, 3), (0, 3)), ((0, 3), (0, 2)))):
        n = V(*((0, -1, 0), (1, 0, 0), (0, 1, 0), (-1, 0, 0))[i]); L.append(face((a[p[0]], a[p[1]], z0), (a[s[0]], a[s[1]], z0), (b[p[0]], b[p[1]], z1), (b[s[0]], b[s[1]], z1), -n if inside else n, seed + i * 7, **q))
    return L
def within(h0, h1, z0, z1): return ring(h0, h1, z0, z1, 1, True, c=SOOT, nu=3, nv=3, bulge=0, rough=0)
def lid(h, z, c='#15100d', up=1): r = h if isinstance(h, tuple) else (-h, h, -h, h); return [facing(skin(np.array([[V(x, y, z) for y in r[2:]] for x in r[:2]]), hx(c)), (0, 0, up))]
def bars(h, z, w, t, seed=0, c=WOOD, over=.0):
    """four timbers round a shaft; two of them lie over its corners"""
    r = h if isinstance(h, tuple) else (-h, h, -h, h); L = []
    for s, y in ((-1, r[2]), (1, r[3])): L.append(timber((r[0] - over, y, z), (r[1] + over, y, z), w, t, (0, s, 0), c=c, ch=.010, seg=3))
    for s, x in ((-1, r[0]), (1, r[1])): L.append(timber((x, r[2] - over * .8, z + .004), (x, r[3] + over * .8, z + .004), w * .96, t * .96, (s, 0, 0), c=c, ch=.010, seg=3))
    return L
def clay_shaft(z0, z1, seed, rails, nv=9, soot=0.):
    e = HALF - .040; L = [timber((x * e, y * e, z0), (x * e, y * e, z1), .080, .080, c=WOOD, ch=.012, seg=3) for x in (-1, 1) for y in (-1, 1)]; L += ring(HALF - .034, HALF - .034, z0, z1, seed, nv=nv, soot=soot)
    for z in rails: L += bars(HALF - .030, z, .072, .062, seed)
    return L

# ---- stones laid in courses round a shaft, a funnel, a fireplace
GREY = ['#a8a298', '#98938a', '#b4aea3', '#8c8880', '#a69c8b', '#a0a099']; MORTAR = '#978f81'      # as his walls of stone are (masonry.py)
def cells(n):
    """the skin of a cube, n squares to a side"""
    P, F = [], []; g = np.linspace(-1, 1, n + 1)
    for ax in range(3):
        for sg in (-1, 1):
            a, b = np.meshgrid(g, g, indexing='ij'); q = np.zeros((n + 1, n + 1, 3)); q[..., ax] = sg; q[..., (ax + 1) % 3] = a; q[..., (ax + 2) % 3] = b; k = sum(len(x) for x in P); P.append(q.reshape(-1, 3)); i, j = np.meshgrid(np.arange(n), np.arange(n), indexing='ij'); v = (i * (n + 1) + j).ravel() + k
            f = np.concatenate([np.stack([v, v + n + 1, v + n + 2], 1), np.stack([v, v + n + 2, v + 1], 1)]); F.append(f if sg > 0 else f[:, ::-1])
    p = np.concatenate(P); f = np.concatenate(F); u, k = np.unique(np.round(p, 6), axis=0, return_inverse=True); return u, k.ravel()[f]
CUBE = {n: cells(n) for n in (2, 3)}
def block(lo, hi, out, R, slope=0., cc=GREY, n=3, soot=0.):
    """one stone in its place, worn at its edges, its face with what lies behind it left out; slope: how fast its face goes back as one goes up"""
    lo, hi, out = (np.array(q, float) for q in (lo, hi, out)); half = (hi - lo) / 2 - .007; sd = int(R.randint(99999)) * .37; p, f = CUBE[n]; p = p * ((np.abs(p) ** 9.0).sum(1) ** (-1 / 9.0))[:, None]
    q = unit(R.choice([-1, 1], 3) * R.uniform(.35, 1, 3)); m = (p @ q).max() * R.uniform(.90, .98); p = p - np.maximum(0, p @ q - m)[:, None] * q; p = p * (1 + .05 * (noise(p[:, 0] * 1.4 + sd, p[:, 1] * 1.4, p[:, 2] * 1.4) - .5))[:, None]
    s = Skin(p * half, f); s.p = s.p + out * ((p @ out > .5) * (R.uniform(-.006, .009) + (noise(p[:, 0] * 1.7 + sd, p[:, 1] * 1.7, p[:, 2] * 1.7) - .5) * .010))[:, None] - out * (s.p[:, 2] * slope)[:, None]; s.normals()
    w = s.p * 7 + sd; b = fbm(w[:, 0], w[:, 1], w[:, 2]); s.c = col(cc, R) * R.uniform(.92, 1.08) * (.88 + .24 * b)[:, None] * (1 + .06 * s.n[:, 2:3]); s.c = np.clip(lerp(s.c, s.c * np.array([1.05, .99, .90]), (ss(.5, .8, noise(w[:, 0] * .5 + 9, w[:, 1] * .5, w[:, 2] * .5)) * .7)[:, None]), 0, 1)
    t = np.cross(s.p[s.f[:, 1]] - s.p[s.f[:, 0]], s.p[s.f[:, 2]] - s.p[s.f[:, 0]]); k = t @ -out < .93 * np.linalg.norm(t, axis=1); s.f = s.f[k]; s.p = s.p + (lo + hi) / 2; s.w[:] = 0; return s
def course(r, z, h, R, turn, sides='flrb', deep=.13, cc=GREY, big=.27, sx=0., sy=0.):
    """one course: long stones over the corners by turns on this side and on that. r: x0, x1, y0, y1, their outer faces; sx, sy: how fast those go back as it goes up"""
    L = []; x0, x1, y0, y1 = r
    def row(a, b, fixed, along, out):      # along x (0) or y (1)
        n = max(1, int(round((b - a) / big))); e = np.linspace(a, b, n + 1); e[1:-1] += R.uniform(-.18, .18, n - 1) * (b - a) / n; u, v = sorted((fixed, fixed - out * deep))
        for p, q in zip(e[:-1], e[1:]): L.append(block((p, u, z) if along == 0 else (u, p, z), (q, v, z + h) if along == 0 else (v, q, z + h), (0, out, 0) if along == 0 else (out, 0, 0), R, (sy, sx)[along], cc))
    ins = deep * .97 if turn else 0.; cut = 0. if turn else deep * .97
    for s, y, o in (('f', y0, -1), ('b', y1, 1)):
        if s in sides: row(x0 + (ins if 'l' in sides else 0), x1 - (ins if 'r' in sides else 0), y, 0, o)
    for s, x, o in (('l', x0, -1), ('r', x1, 1)):
        if s in sides: row(y0 + (cut if 'f' in sides else 0), y1 - (cut if 'b' in sides else 0), x, 1, o)
    return L
def mortar(a, b, z0, z1, seed): return ring(a, b, z0, z1, seed, c=MORTAR, nu=5, nv=7, bulge=.0, rough=.004)
def stone_shaft(z0, z1, seed, n=None):
    R = np.random.RandomState(seed); n = n or int(round((z1 - z0) / .2)); h = (z1 - z0) / n; L = []
    for i in range(n): L += course((-HALF - .005, HALF + .005, -HALF - .005, HALF + .005), z0 + i * h, h, R, i % 2)
    return L + mortar(HALF - .038, HALF - .038, z0, z1, seed)

# ---- the hoods
def hood_clay():
    L = []; e0, e1, z0 = PLAIN - .050, HALF - .040, .10
    L += bars(PLAIN - .055, .060, .115, .105, 3, over=.05)
    for x in (-1, 1):
        for y in (-1, 1): L.append(timber((x * e0, y * e0, z0 - .02), (x * e1, y * e1, HOOD), .085, .075, (x, y, .4), c=WOOD, ch=.012, seg=3))
    L += ring(PLAIN - .046, HALF - .034, z0, HOOD, 11, nv=8, bulge=.008, rough=.010) + within(PLAIN - .10, .16, .02, HOOD - .02) + lid(.17, HOOD - .03, '#0d0a08', -1)
    m = .42; a = lerp(PLAIN - .046, HALF - .034, (m - z0) / (HOOD - z0)); L += bars(a + .004, m, .062, .060, 5)
    return dry(L)
def hood_stone():
    """on a frame of heavy timber, since it bears stone"""
    R = np.random.RandomState(31); L = bars(PLAIN - .075, .085, .17, .15, 3, over=.075); z0 = .165; n = 4; h = (HOOD - z0) / n
    a, b = PLAIN - .025, HALF + .005; k = (a - b) / (HOOD - z0)
    for i in range(n): r = lerp(a, b, (i + .5) / n); L += course((-r, r, -r, r), z0 + i * h, h, R, i % 2, deep=.15, sx=k, sy=k)
    return dry(L + mortar(a - .040, b - .040, z0, HOOD, 9) + within(PLAIN - .15, .16, .02, HOOD - .02) + lid(.17, HOOD - .03, '#0d0a08', -1))
def mouth():
    """hung under the rafters: a frame, clay on wattle that goes up into the straw"""
    W = .50; L = bars(W - .035, .045, .085, .075, 3, over=.045)
    for x in (-1, 1):
        for y in (-1, 1): L.append(timber((x * (W - .04), y * (W - .04), .06), (x * (HALF - .03), y * (HALF - .03), .70), .070, .065, (x, y, .4), c=WOOD, ch=.010, seg=2))
    return dry(L + ring(W - .035, HALF - .03, .075, .70, 17, nv=7, bulge=.018) + ring(HALF - .03, HALF - .03, .70, 1.02, 18, nv=3) + within(W - .075, .15, .015, .68) + lid(.16, .67, '#0d0a08', -1))

# ---- over the roof
def gablet(run, up, half, z0, seed, boards=False):
    """a small roof over the chimney, its ridge along x"""
    r = np.random.RandomState(seed); L = []; ca = 1 / math.hypot(1, up); sa = up * ca; E = run / ca
    for d in (-1, 1):
        N, D = V(0, d * sa, ca), V(0, d * ca, -sa); P = lambda x, u, n: np.stack(np.broadcast_arrays(x, d * (ca * np.asarray(u, float) + sa * np.asarray(n, float)), z0 + run * up + ca * np.asarray(n, float) - sa * np.asarray(u, float)), -1)
        if boards:
            for i in range(3): u = E * (i + .5) / 3; L.append(timber(P(-half, u, .028 + .012 * (2 - i))[()], P(half, u, .028 + .012 * (2 - i))[()], E / 3 + .05, .032, N, c=['#6f5a45', '#66523f', '#79634c'], ch=.008, seg=4))
            continue
        X = np.linspace(-half, half, 13); q = []
        for i, (u0, u1, n0, n1, b) in enumerate(((-.02, E * .62, .080, .095, .045), (E * .45, E + .05, .050, .080, .0))):
            x, t = np.meshgrid(X, np.linspace(0, 1, 5), indexing='ij'); rag = .030 * (noise(X * 9 + seed, i) - .5) * 2; u = u0 + t * (u1 + rag[:, None] - u0); n = n0 + (n1 - n0) * t + .014 * (noise(x * 9 + seed, u * 6 + i) - .5)
            c = lerp(np.broadcast_to(hx('#c6a55d'), x.shape + (3,)), hx('#94773c'), ss(.35, .75, noise(x * 40 + seed, u * 3 + i) * .7 + noise(x * 5, u * 4 + seed) * .4)[..., None] * .8) * (.88 + .16 * t)[..., None]; q.append(facing(skin(P(x, u, n), c), N))
            xx, s = np.meshgrid(X, np.linspace(0, 1, 2), indexing='ij'); q.append(facing(skin(P(xx, u[:, -1:] - .02 * s, n[:, -1:] + (b - n[:, -1:]) * s), hx('#c4a65f') * ((1.0 - .4 * s) * (.72 + .5 * noise(xx * 60, s * 3 + seed)))[..., None]), D))
            k = 34; xs = r.uniform(-half + .02, half - .02, k); ue = np.interp(xs, X, u[:, -1]); q.append(straws(P(xs, ue - .03, n1 - r.uniform(.0, .06, k)), np.tile(D, (k, 1)) + r.normal(0, .10, (k, 3)), np.tile(N, (k, 1)), .06, .009, seed + i, ['#d3b56d', '#b89a55', '#9c7f43']))
        for sx in (-half + .002, half - .002): u, s = np.meshgrid(np.linspace(0, E - .03, 6), [0, 1], indexing='ij'); q.append(facing(skin(P(np.full(u.shape, sx), u, s * .082), hx('#ab8c49') * (.6 + .6 * noise(s * 9 + seed, u * 40))[..., None]), (sx, 0, 0)))
        L += straw(q); L.append(facing(skin(P(*np.meshgrid([-half + .01, half - .01], [0, E - .02], indexing='ij'), .0), hx('#241b15')), -N))
    z = z0 + run * up
    if boards: L += [timber((x, d * -.10, z + .13), (x, d * (run + .05), z0 - .03), .075, .030, (np.sign(x), 0, 0), c=['#5e4835', '#66503b'], ch=.008, seg=3) for x in (-half - .012, half + .012) for d in (-1, 1)] + [timber((-half - .02, 0, z + .075), (half + .02, 0, z + .075), .10, .045, (0, 0, 1), c=WOOD, ch=.010, seg=3)]
    else: L += straw([tube([V(x, 0, z + .095 + .008 * math.sin(x * 9)) for x in np.linspace(-half - .01, half + .01, 6)], [.062, .072, .074, .072, .062], 10, 10, lambda t, A, p: lerp(np.broadcast_to(hx('#c2a159'), (len(t), 3)), hx('#90743b'), (ss(.35, .75, noise(A * 5, t * 4)) * .8)[:, None]) * (.80 + .25 * noise(A * 11, t * 7))[:, None], cap=True)]) + [cord([V(x + .012 * math.sin(a * 2), .080 * math.cos(a), z + .095 + .080 * math.sin(a)) for a in np.linspace(-.6, 3.75, 9)], .009) for x in (-half * .6, 0., half * .6)]
    return L
LOW = -.60      # so far down in the straw
def head_clay(v):
    top = .94; L = clay_shaft(LOW, top, 61 + v * 9, (.34, top - .05) if v == 0 else (top - .05,), nv=13) + lid(HALF - .04, top - .01)
    for x in (-1, 1):
        for y in (-1, 1): L.append(timber((x * (HALF - .055), y * (HALF - .055), top - .06), (x * (HALF - .055), y * (HALF - .055), top + .20), .060, .060, c=WOOD, ch=.008, seg=1))
    for y in (-1, 1): L.append(timber((-HALF - .13, y * (HALF - .050), top + .195), (HALF + .13, y * (HALF - .050), top + .195), .065, .070, (0, y, 0), c=WOOD, ch=.010, seg=2))
    return L + gablet(.42, .66, HALF + .17, top + .13, 71 + v, v == 1)
def slab(c, r, seed, tilt=(0, 0)):
    q = cobble((0, 0, 0), r, seed, STN, 14, 7, 6.0); m = rot(tilt[0], tilt[1], 0); q.p = q.p @ m.T + V(*c); q.normals(); return q
def head_stone(v):
    top = .96; L = stone_shaft(LOW, top - .10, 83 + v * 5) + course((-HALF - .045, HALF + .045, -HALF - .045, HALF + .045), top - .10, .10, np.random.RandomState(5 + v), 1, deep=.17) + lid(HALF - .02, top - .02)
    if v == 0: L += [cobble((x * .195, y * .195, top + .085), (.080, .080, .100), 90 + x * 3 + y, STN, 9, 6, 4.0) for x in (-1, 1) for y in (-1, 1)] + [slab((0, .01, top + .215), (.40, .38, .045), 95, (.03, .02)), cobble((.09, -.05, top + .295), (.13, .10, .060), 97, STN, 9, 6, 3.4, moss=.5)]
    else:
        for x in (-1, 1): L.append(cobble((x * .19, 0, top + .10), (.075, .20, .125), 101 + x, STN, 10, 6, 4.4))
        for d in (-1, 1): L.append(slab((0, d * .185, top + .235), (.40, .265, .036), 105 + d, (-d * .72, 0)))
        L.append(cobble((.02, 0, top + .405), (.30, .070, .050), 109, STN, 11, 6, 4.0, moss=.4))
    return L
def collar():
    """straw laid up against its foot and out over the roof's own, all the way round; the game leans it as the slope does"""
    h = HALF + .012; P0, N = [], []
    for j, (sx, sy) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1))):
        a0 = j * math.pi / 2; ex, ey = ((-h, h), (-h, -h), (h, -h), (h, h))[j]
        for k in range(5): a = a0 + k / 4 * math.pi / 2; P0.append((sx * h, sy * h)); N.append((math.cos(a), math.sin(a)))
        for k in range(1, 5): t = k / 5; P0.append((sx * h + (ex - sx * h) * t, sy * h + (ey - sy * h) * t)); N.append((math.cos(a0 + math.pi / 2), math.sin(a0 + math.pi / 2)))
    P0.append(P0[0]); N.append(N[0]); P0, N = np.array(P0), np.array(N); T = np.array([0, .10, .24, .42, .60, .80, 1.]); out = .31 + .06 * (noise(P0[:, 0] * 5 + 41, P0[:, 1] * 5) - .5); out[-1] = out[0]; x = P0[:, None, 0] + N[:, None, 0] * T * out[:, None]; y = P0[:, None, 1] + N[:, None, 1] * T * out[:, None]
    z = .175 - .02 * T - .10 * T ** 2 - .15 * T ** 5 + .030 * (noise(x * 7 + 41, y * 7) - .5) * (T > 0); c = hx('#b8964f') * (.62 + .42 * noise(x * 34, y * 34) + .22 * noise(x * 6 + 3, y * 6))[..., None] * (.70 + .30 * ss(0, .25, T))[None, :, None]; L = [facing(skin(np.stack([x, y, z], 2), c), (0, 0, 1))]
    r = np.random.RandomState(47); k = 120; i = r.randint(0, len(P0) - 1, k); t = r.uniform(.35, .85, k); at = np.stack([P0[i, 0] + N[i, 0] * t * out[i], P0[i, 1] + N[i, 1] * t * out[i], .175 - .02 * t - .10 * t ** 2 - .15 * t ** 5 + .016], 1); L.append(straws(at, np.stack([N[i, 0], N[i, 1], np.full(k, -.35)], 1) + r.normal(0, .12, (k, 3)), np.tile(V(0, 0, 1), (k, 1)), .11, .010, 48, ['#d3b56d', '#b89a55', '#9c7f43']))
    return straw(L) + [cord([V(sx * (h + .035) * a, sy * (h + .035) * b, .150 + .006 * k) for k, (sx, sy, a, b) in enumerate(((1, 1, 1, 1), (-1, 1, 1, 1), (-1, -1, 1, 1), (1, -1, 1, 1), (1, 1, 1, 1)))], .012)]
def frame_():
    """the boards round its hole in a floor, and what bears those under it"""
    i, o = HALF + .008, HALF + .135; L = [timber((-o, s * (i + o) / 2, .034), (o, s * (i + o) / 2, .034), o - i, .034, (0, 0, 1), c=['#7d6148', '#735840', '#876a4f'], ch=.008, seg=3) for s in (-1, 1)] + [timber((s * (i + o) / 2, -i, .036), (s * (i + o) / 2, i, .036), o - i, .034, (0, 0, 1), c=['#7d6148', '#735840', '#876a4f'], ch=.008, seg=3) for s in (-1, 1)]
    return dry(L + [timber((-.50, s * (HALF + .055), -.185), (.50, s * (HALF + .055), -.185), .095, .085, (0, 0, 1), c=WOOD, ch=.012, seg=3) for s in (-1, 1)] + [timber((s * (HALF + .055), -HALF - .02, -.182), (s * (HALF + .055), HALF + .02, -.182), .090, .085, (0, 0, 1), c=WOOD, ch=.012, seg=2) for s in (-1, 1)])

# ---- the fires
CH = ['#2b2623', '#332d29', '#241f1d']
def coals(R, n, rx, ry, h, z0, at=(0, 0)):
    L = []
    for i in range(n):
        a, d = R.uniform(0, 6.283), math.sqrt(R.rand()) * .95; q = cobble((at[0] + math.cos(a) * d * rx, at[1] + math.sin(a) * d * ry, z0 + h * (1 - d * d) + .012), (R.uniform(.018, .036), R.uniform(.016, .030), R.uniform(.012, .024)), int(R.randint(9999)), CH, 6, 4, 5)
        k = ss(.9, .1, d) * ss(.75, .35, noise(q.p[:, 0] * 60 + i, q.p[:, 1] * 60, q.p[:, 2] * 60)); q.c = np.clip(lerp(q.c, lerp(hx('#b5381a'), hx('#ffb347'), noise(q.p[:, 0] * 40, q.p[:, 1] * 40)[:, None]), k[:, None]), 0, 1); q.w[:] = GLOWS if k.max() > .12 else 0; L.append(q)
    return L
def embers(rx, ry, h, z0, seed, at=(0, 0)):
    a, d = np.meshgrid(np.linspace(0, 6.28318, 21), np.linspace(1, .04, 7), indexing='ij'); x, y = np.cos(a) * d * rx, np.sin(a) * d * ry; q = noise(x * 24 + seed, y * 24); k = np.clip(ss(1.0, .35, d) * (.30 + .85 * q), 0, 1)[..., None]
    c = np.where(k < .5, lerp(hx('#3a1a10'), hx('#d4501a'), k * 2), lerp(hx('#d4501a'), hx('#ffb950'), k * 2 - 1)); s = facing(skin(np.stack([x + at[0], y + at[1], z0 + h * .62 * (1 - d * d) + .012 * q], 2), c), (0, 0, 1)); s.w[:] = GLOWS; return [s]
def ash(rx, ry, z0, seed, at=(0, 0)):
    a, d = np.meshgrid(np.linspace(0, 6.28318, 21), np.linspace(1, .05, 5), indexing='ij'); w = 1 + .16 * (noise(np.cos(a) * 2 + seed, np.sin(a) * 2) - .5); x, y = np.cos(a) * d * rx * w, np.sin(a) * d * ry * w; c = lerp(hx('#4a4139'), hx('#968c80'), (ss(1., .55, d) * (.4 + .6 * noise(x * 14, y * 14 + seed)))[..., None]); return [facing(skin(np.stack([x + at[0], y + at[1], z0 + .012 * (1 - d * d)], 2), c), (0, 0, 1))]
def sticks(z0, k, seed, at=(0, 0), n=6):
    """billets leaning together over the coals, black where they burn"""
    R = np.random.RandomState(seed); L = []
    for i in range(n):
        a = i / n * 6.283 + R.uniform(-.2, .2); r = R.uniform(.034, .046) * k; d = V(math.cos(a), math.sin(a), 0); f = d * .36 * k * R.uniform(.88, 1.08) + V(0, 0, r * .9); t = -d * .07 * k + V(0, 0, (.17 + .05 * (i % 3)) * k)
        q = log(f, t, r, r * .82, ['#6f543c', '#7b5f45', '#634a35'], 200 + seed + i, 8, 6, .07, end='#a58258'); u = np.clip(((q.p - f) @ (t - f)) / ((t - f) @ (t - f)), 0, 1); q.c = lerp(q.c, hx('#1d1816') * (.8 + .6 * noise(q.p[:, 0] * 40, q.p[:, 1] * 40, q.p[:, 2] * 40))[:, None], (ss(.22, .55, u + .15 * (noise(q.p[:, 0] * 20, q.p[:, 1] * 20) - .5)))[:, None]); q.p = q.p + V(at[0], at[1], z0); L.append(q)
    return L
def fire(z0, k, seed, at=(0, 0)): return ash(.36 * k, .34 * k, z0 + .004, seed, at) + embers(.27 * k, .25 * k, .055 * k, z0 + .012, seed, at) + coals(np.random.RandomState(seed), int(26 * k), .29 * k, .27 * k, .04 * k, z0 + .012, at) + sticks(z0 + .01, k, seed, at)

BL, BW, BZ = .78, .62, .30      # half as long and as wide as the raised bed is, and its top
def raised(x0, x1, seed, ends=(), hot=True):
    """an edge of stones in two courses, clay beaten flat within it, flat stones in the clay, soot where the fire is"""
    R = np.random.RandomState(seed); L = []; T = .150
    def soot(q): d = np.hypot(np.maximum(np.abs(q.p[:, 0]) - (0 if len(ends) == 2 else 9), 0), q.p[:, 1]); k = (ss(.52, .22, np.abs(q.p[:, 1]) if len(ends) < 2 else np.hypot(q.p[:, 0], q.p[:, 1])) * .62)[:, None]; q.c = lerp(q.c, hx('#3b322b') * (.8 + .4 * noise(q.p[:, 0] * 9, q.p[:, 1] * 9))[:, None], k); return q
    sides = 'fb' + ('l' if x0 in ends else '') + ('r' if x1 in ends else '')
    for i, (h, g) in enumerate(((.150, .012), (.145, .0))): L += course((x0 - (g if x0 in ends else 0), x1 + (g if x1 in ends else 0), -BW - g, BW + g), i * .150, h, R, i % 2, sides, .16, big=.25)
    xa, xb = x0 + (.10 if x0 in ends else 0), x1 - (.10 if x1 in ends else 0); X, Y = np.meshgrid(np.linspace(xa, xb, 11), np.linspace(-BW + .10, BW - .10, 11), indexing='ij'); Z = BZ - .035 + .014 * (noise(X * 5 + seed, Y * 5) - .5) * ss(0, .1, X - xa) * ss(0, .1, xb - X); L.append(soot(facing(skin(np.stack([X, Y, Z], 2), hx('#a58763') * (.80 + .36 * noise(X * 11 + seed, Y * 11))[..., None]), (0, 0, 1))))
    y = -BW + .17
    while y < BW - .19:
        d = min(R.uniform(.17, .24), BW - .15 - y); x = xa + (.05 if x0 in ends else R.uniform(0, .04))
        while x < xb - .10:
            w = min(R.uniform(.17, .30), xb - (.04 if x1 in ends else 0) - x)
            if w > .08: L.append(soot(cobble((x + w / 2, y + d / 2, BZ - .045), (w * .47, d * .46, .026 + R.uniform(0, .006)), int(R.randint(9999)), STN, 10, 4, 5.0)))
            x += w + .014
        y += d + .012
    return L
def fire_bed(): return dry(raised(-BL, BL, 121, (-BL, BL)) + fire(BZ - .012, 1.0, 131))
OPEN_, LINTEL = .62, 1.20      # half its opening, and how high that is
def place_(stone):
    """a raised hearth against the wall, a back and two cheeks, a beam before it, and a hood that draws in to its flue. Its back is at y .42"""
    R = np.random.RandomState(151 + stone); L = []; X, Y0, Y1, Z = .76, -.42, .42, .36; neck = (-HALF, HALF, .42 - 2 * HALF, .42)
    for i in range(2): L += course((-X, X, Y0, Y1), i * .175, .175, R, i % 2, 'flr', .17, big=.27)
    x, y = np.meshgrid(np.linspace(-X + .10, X - .10, 11), np.linspace(Y0 + (.20 if stone else .10), Y1, 8), indexing='ij'); q = facing(skin(np.stack([x, y, Z - .012 + .012 * (noise(x * 5, y * 5) - .5)], 2), hx('#8f8778' if stone else '#a58763') * (.80 + .36 * noise(x * 11, y * 11))[..., None]), (0, 0, 1)); q.c = lerp(q.c, hx('#352d27'), (ss(.50, .16, np.hypot(q.p[:, 0], (q.p[:, 1] - .02) * 1.2)) * .7)[:, None]); L.append(q)
    if stone:
        for i, w in enumerate(np.linspace(-X + .18, X - .18, 5)): L.append(block((w - .142, Y0 - .012, Z - .050), (w + .142, Y0 + .235, Z + .022), (0, 0, 1), R, n=3))
    z, i = Z - .02, 0      # the cheeks, deeper toward the foot
    if stone:
        n = 5; h = (LINTEL - z) / n
        for i in range(n): f = -.02 - .16 * (i / (n - 1)) ** 2 if i else -.02; [L.extend(course((min(s * OPEN_, s * X), max(s * OPEN_, s * X), f, Y1), z + i * h, h, R, (i + s) % 2, 'flr' if False else ('fl' if s < 0 else 'fr'), .145, big=.24)) for s in (-1, 1)]
        for s in (-1, 1): L += [face((s * (OPEN_ - .010), .06, z), (s * (OPEN_ - .010), Y1, z), (s * (OPEN_ - .010), .0, LINTEL), (s * (OPEN_ - .010), Y1, LINTEL), (-s, 0, 0), 5, c='#6d6459', nu=4, nv=6)]
        for i in range(5):      # its back of stones as well
            e = np.linspace(-OPEN_ - .02, OPEN_ + .02, 6 if i % 2 else 5); L += [block((a, Y1 - .09, z + i * h), (b, Y1, z + (i + 1) * h), (0, -1, 0), R, cc=['#5d564e', '#544d46', '#665f56']) for a, b in zip(e[:-1], e[1:])]
        L.append(face((-OPEN_, Y1 - .052, z), (OPEN_, Y1 - .052, z), (-OPEN_, Y1 - .052, LINTEL), (OPEN_, Y1 - .052, LINTEL), (0, -1, 0), 13, c='#4b443c', nu=3, nv=3, bulge=0, rough=0))
    else:
        for s in (-1, 1):
            a, b = s * OPEN_, s * X; L += [face((b, .0, z), (b, Y1, z), (b, -.12, LINTEL), (b, Y1, LINTEL), (s, 0, 0), 3 + s, nu=5, nv=7), face((a, .0, z), (a, Y1, z), (a, -.12, LINTEL), (a, Y1, LINTEL), (-s, 0, 0), 7 + s, nu=5, nv=7, soot=.9), face((a, .0, z), (b, .0, z), (a, -.12, LINTEL), (b, -.12, LINTEL), (0, -1, 0), 9 + s, nu=4, nv=7, bulge=.028)]
        L.append(face((-OPEN_, Y1 - .04, z), (OPEN_, Y1 - .04, z), (-OPEN_, Y1 - .04, LINTEL), (OPEN_, Y1 - .04, LINTEL), (0, -1, 0), 13, nu=9, nv=7, soot=1.1))
    # the beam and what it lies on
    zb = LINTEL + (.085 if stone else .065); yb = Y0 + .10; t = .17 if stone else .13; L.append(timber((-X - .05, yb, zb), (X + .05, yb, zb), t, .15, (0, -1, 0), c=WOOD if not stone else ['#6a5340', '#604a38'], ch=.016, seg=4))
    for s in (-1, 1):
        L.append(timber((s * (X - .045), yb, zb), (s * (X - .045), Y1 - .01, zb), t * .96, .12, (s, 0, 0), c=WOOD, ch=.014, seg=3))
        if stone: L.append(block((min(s * (OPEN_ - .02), s * (X + .015)), -.36, LINTEL - .165), (max(s * (OPEN_ - .02), s * (X + .015)), .0, LINTEL + .01), (0, 0, -1), R))
        else: L.append(timber((s * (X - .050), -.045, .80), (s * (X - .050), yb + .02, LINTEL + .02), .085, .080, (s, 0, 0), c=WOOD, ch=.012, seg=2))
    z0 = zb + t / 2 - .01; base = (-X + .02, X - .02, Y0 + .05, Y1)
    at = lambda u: tuple(lerp(base[i], neck[i], u) for i in range(4))
    if stone:
        n = 5; h = (BUILT - z0) / n; kx, ky = (base[1] - neck[1]) / (BUILT - z0), (neck[2] - base[2]) / (BUILT - z0)
        for i in range(n): L += course(at((i + .5) / n), z0 + i * h, h, R, i % 2, 'flr', .15, sx=kx, sy=ky)
        ins = lambda r, d: (r[0] + d, r[1] - d, r[2] + d, r[3]); L += mortar(ins(base, .038), ins(neck, .038), z0, BUILT, 9)
    else:
        ins = lambda r, d: (r[0] + d, r[1] - d, r[2] + d, r[3]); m, k = ins(base, .012), ins(neck, .030); q = ring(m, k, z0, BUILT, 23, nv=11, bulge=.012, rough=.012); L += q
        for s in (0, 1): L.append(timber((base[s] + (.045, -.045)[s], base[2] + .045, z0 - .02), (neck[s] + (.040, -.040)[s], neck[2] + .040, BUILT), .080, .075, ((-1, 1)[s], -1, .4), c=WOOD, ch=.012, seg=4))
        r = ins(at(.52), .006); L.append(timber((r[0], r[2], lerp(z0, BUILT, .52)), (r[1], r[2], lerp(z0, BUILT, .52)), .065, .050, (0, -1, 0), c=WOOD, ch=.010, seg=3)); L += [timber((r[s], r[2], lerp(z0, BUILT, .52)), (r[s], r[3], lerp(z0, BUILT, .52)), .063, .050, ((-1, 1)[s], 0, 0), c=WOOD, ch=.010, seg=2) for s in (0, 1)]
    ins = lambda r, d: (r[0] + d, r[1] - d, r[2] + d, r[3] - .03); L += within(ins(base, .11), ins(neck, .12), LINTEL + .02, BUILT - .05) + lid(ins(neck, .10), BUILT - .06, '#0d0a08', -1)
    return dry(L + fire(Z, .76, 141 + stone, (0, -.02)))

ONLY = _a[1].split(',') if len(_a) > 1 else None
def out(n, make, *a):
    if ONLY is None or n in ONLY: B.out(n, make(), *a)
for v in range(2): out('flueClay%d' % v, lambda: dry(clay_shaft(0, 1, 51 + v * 9, (.036,))), .03, .5, None); out('flueStone%d' % v, lambda: dry(stone_shaft(0, 1, 55 + v * 9)), .03, .5, None); out('flueHeadClay%d' % v, lambda: head_clay(v), .03, .5, None); out('flueHeadStone%d' % v, lambda: head_stone(v), .03, .5, None)
out('flueHoodClay', hood_clay, .03, .5, None); out('flueHoodStone', hood_stone, .03, .5, None); out('flueMouth', mouth, .03, .5, None); out('flueCollar', collar, .03, .5, None); out('flueFrame', frame_, .03, .5, None)
out('fireBed', fire_bed, .02, .5); out('fireBedEnd', lambda: dry(raised(-BL, 0., 122, (-BL,))), .02, .5); out('fireLogs', lambda: dry(fire(BZ - .012, 1.0, 131)), .02, .5, None)
for v in range(2): out('fireBedMid%d' % v, lambda: dry(raised(-.5, .5, 123 + v)), .02, .5)
out('fireplaceClay', lambda: place_(0), .025, .5); out('fireplaceStone', lambda: place_(1), .025, .5)
O.save()

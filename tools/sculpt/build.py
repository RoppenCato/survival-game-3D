"""blender -b --factory-startup -P tools/sculpt/build.py -- data/build [names] : the building pieces (src/pieces.js), each variant whole, new-hewn.
x along the piece from -1 to 1, z up from its foot, its front toward -y (the page's +z); a roof's low edge is toward -y. What runs to an end
stops at 1 and goes on a little thinner (a tongue), so that it hides in the next piece in line and fills the notch where two meet at a corner."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from wood import *
from lines import slivers
from ch1kit import far_of
A_ = sys.argv[sys.argv.index('--') + 1:]; O = Out(A_[0]); ONLY = set(A_[1].split(',')) if len(A_) > 1 else None
PINE = ['#ba9566', '#ae885a', '#c6a476', '#a37e52']; OAK = ['#7f6344', '#745a3d', '#8a6d4b']; ENDW = '#d3b484'; HAZEL = ['#7d6242', '#8b6e4a', '#6f573b']; MOSS = ['#66763a', '#5a6a34', '#74803f']; ROCK = ['#8f8a82', '#827d77', '#9d968a', '#77736f', '#938877']; IR = '#3f4144'
WT, WH = 2.8, 1.4; S2 = math.sqrt(.5); R = np.random.RandomState(5)
def out(name, L, vox=.03, k=.66, ground=0.0, far=None):
    """far: its shape from afar, for a thing the world is set with as well (b*); a piece has none"""
    s = join(L) if isinstance(L, list) else L
    if s.n is None: s.normals()
    near = ao(s, vox, k, ground, (.34, .25, .24)); O.add(name, *([near] if far is None else [near, join(far)]))
def crisp(s, m, n, D, S, U):
    """flat faces: a point on a broad side looks straight out, only the chamfers turn"""
    k = m * n; q = s.n[:k]; A = np.stack([S, -S, U, -U]); d = q @ A.T; b = d.argmax(1); f = d.max(1) > .62; q[f] = A[b[f]]; s.n[:k] = q; return s
def strokes(s, m, n, faces, count, r, k=.62, w=.0045):
    """the grain drawn: thin dark lines lying on the wood's own faces, a few of them round a knot"""
    P, N, C = (q[:m * n].reshape(m, n, 3) for q in (s.p, s.n, s.c)); p, f, c, nn = [], [], [], []
    for j in range(count):
        a, b = faces[r.randint(len(faces))]; l = min(m - 1, r.randint(1, 4)); i0 = r.randint(0, m - l); u = r.uniform(.15, .85); b0 = len(p)
        for i in range(l + 1):
            u2 = np.clip(u + r.uniform(-.10, .10), .05, .95); q = P[i0 + i, a] * (1 - u2) + P[i0 + i, b] * u2; e = P[i0 + i, b] - P[i0 + i, a]; e = e / (np.linalg.norm(e) + 1e-9); h = w * (.12 if i in (0, l) else 1) * r.uniform(.7, 1.3); g = N[i0 + i, a]
            if i == 0: q = q + (P[i0 + 1, a] - P[i0, a]) * r.uniform(.05, .45)
            if i == l: q = q - (P[i0 + l, a] - P[i0 + l - 1, a]) * r.uniform(.05, .45)
            p += [q - e * h + g * .0013, q + e * h + g * .0013]; c += [C[i0 + i, a] * k] * 2; nn += [g, g]
            if i: v = b0 + i * 2; f += [(v - 2, v - 1, v + 1), (v - 2, v + 1, v)]
    if not f: return s
    q = Skin(np.array(p), np.array(f)); q.normals(); fl = (q.n * np.array(nn)).sum(1).mean() < 0
    f = np.array(f); fnn = np.cross(q.p[f[:, 1]] - q.p[f[:, 0]], q.p[f[:, 2]] - q.p[f[:, 0]]); bad = (fnn * np.array(nn)[f[:, 0]]).sum(1) < 0; f[bad] = f[bad][:, ::-1]; q.f = f; q.n = np.array(nn); q.c = np.clip(np.array(c), 0, 1); return join([s, q])
def timber(a, b, w, t, up=(0, -1, 0), c=OAK, ch=.016, seed=None, seg=None, rough=1.0, caps=True):
    """hewn with an axe: chamfered, its faces in shallow bites"""
    seed = seed_(seed); r = np.random.RandomState(seed); a, b = np.array(a, float), np.array(b, float); L = np.linalg.norm(b - a); D, S, U = frame(a, b, up); hw, ht = w / 2, t / 2; ch = min(ch, hw * .6, ht * .6); f = np.array([-.33, .33])
    x = np.concatenate([[-hw + ch], f * hw, [hw - ch, hw], [hw] * 2, [hw, hw - ch], -f * hw, [-hw + ch, -hw], [-hw] * 2, [-hw]]); y = np.concatenate([[ht] * 4, [ht - ch], -f * ht, [-ht + ch, -ht], [-ht] * 2, [-ht, -ht + ch], f * ht, [ht - ch]]); n = len(x); edge = np.array([1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1]); side = np.array([0] * 4 + [1] * 4 + [2] * 4 + [3] * 4)
    seg = seg or max(2, int(L / .30)); T = np.linspace(0, 1, seg + 1); T[1:-1] += r.uniform(-.28, .28, seg - 1) / seg; m = len(T); P, C = np.zeros((m, n, 3)), np.zeros((m, n, 3)); base = col(c, r) * r.uniform(.94, 1.07); g = .90 + .22 * noise(np.arange(n) * 3.1 + seed, seed * .7)
    for i, u in enumerate(T):
        bite = r.uniform(-1, 1, 4)[side] * .0035 * rough * (0 if i in (0, m - 1) else 1); xx = x + np.sign(x) * bite * (side % 2); yy = y + np.sign(y) * bite * (1 - side % 2); P[i] = a + D * (u * L) + S * xx[:, None] + U * yy[:, None]; C[i] = base * ((g + .10 * (noise(np.arange(n) * 1.3 + seed, u * L * 1.6) - .5) + .05 * r.uniform(-1, 1, 4)[side]) * (1 + .14 * edge))[:, None]
    s = crisp(loft(P, C, D, D, col(ENDW) * r.uniform(.88, 1), seed, caps, ((.45, .95),)), m, n, D, S, U); return strokes(s, m, n, [(0, 1), (1, 2), (2, 3), (4, 5), (5, 6), (6, 7), (8, 9), (9, 10), (10, 11), (12, 13), (13, 14), (14, 15)], int(L * 5) if w > .06 and rough else 0, r)
def ran(a, b, w, t, up=(0, -1, 0), c=OAK, tip=.0, **q):
    """a timber to both ends of the side, and its tongues"""
    a, b = np.array(a, float), np.array(b, float); D = unit(b - a); tip = tip or t / 2 - .006; return [timber(a, b, w, t, up, c, **q)] + [timber(p - d * .10, p + d * tip, w - .012, t - .012, up, c, seg=2, rough=0) for p, d in ((a, -D), (b, D))]
def stud(p, d, r, l, c, lit=1.12):
    """a peg or a nail's head: only what shows"""
    d = unit(d); S = unit(np.cross(d, V(.31, .2, .9))); U = np.cross(d, S); A = np.arange(6) / 6 * 6.2832; k = (np.outer(np.cos(A), S) + np.outer(np.sin(A), U)) * r; p = np.array(p, float); q = Skin(np.concatenate([p + k * 1.1, p + d * l + k, p + d * l + k]), [t for i in range(6) for t in ((i, (i + 1) % 6, 6 + (i + 1) % 6), (i, 6 + (i + 1) % 6, 6 + i))] + [(12, 12 + i, 13 + i) for i in range(1, 5)]); q.normals()
    if (q.n[12:] @ d).mean() < 0: q.f = q.f[:, ::-1]; q.normals()
    q.c = np.clip(hx(c) * np.repeat([.5, .9, lit], 6)[:, None], 0, 1); return q
def pegs(P, y=-.10, r=.013, l=.016, c='#c9a878'): return [stud((x, y + (.004 if y < 0 else -.004), z), (0, np.sign(y), 0), r, l + .004, c) for x, z in P]
def plank(a, b, w, t=.05, up=(0, -1, 0), c=PINE, knots=1, seg=4, **q):
    seg = min(seg, max(2, math.ceil(np.linalg.norm(np.array(b, float) - a) / .45))); s = board(a, b, w, t, up, c, None, seg, bow=0, end=ENDW, wear=.8, crack=.35, **q); r = np.random.RandomState(int(abs(s.p[0] @ V(911, 373, 177)) * 1e3) % 99991); a, b = np.array(a, float), np.array(b, float)
    D, S, U = frame(a, b, up); m = seg + 3; L = np.linalg.norm(b - a); s = crisp(s, m, 14, D, S, U); s = strokes(s, m, 14, [(1, 2), (2, 3), (3, 4), (4, 5), (8, 9), (9, 10), (10, 11), (11, 12)], int(3 + L * 2.4) if L > .5 else 1, r)
    for _ in range(knots if r.rand() < .7 else 0):      # a knot: a dark eye with a ring round it, on the side that shows and the other
        k = a + (b - a) * r.uniform(.12, .88) + S * r.uniform(-.28, .28) * w
        for q in (1, -1): g = k + U * q * (t / 2 + .0015); A = np.arange(8) / 8 * 6.2832; e = r.uniform(.011, .017); y = Skin(np.concatenate([g + (np.outer(np.cos(A) * 1.5, D) + np.outer(np.sin(A), S)) * e * z for z in (1.9, 1.35, 1.0)] + [g[None]]), [tt for z in (0, 8) for i in range(8) for tt in ((z + i, z + (i + 1) % 8, z + 8 + (i + 1) % 8), (z + i, z + 8 + (i + 1) % 8, z + 8 + i))] + [(16 + i, 16 + (i + 1) % 8, 24) for i in range(8)]); y.normals(); y.f = y.f if (y.n @ U).mean() * q > 0 else y.f[:, ::-1]; y.n = np.tile(U * q, (25, 1)); y.c = s.c[:98].mean(0) * np.concatenate([np.full(8, .98), np.full(8, .62), np.full(8, .80), [.55]])[:, None]; s = join([s, y])
    return s
def widths(x0, x1, n, seed, un=.30): r = np.random.RandomState(seed); w = 1 + r.uniform(-un, un, n); e = np.concatenate([[0], np.cumsum(w)]) / w.sum() * (x1 - x0) + x0; return list(zip(e[:-1], e[1:]))
def upright(x0, x1, z0, top, n, seed, t=.045, step=.022, **q):
    L = []
    for i, (a, b) in enumerate(widths(x0, x1, n, seed)): x = (a + b) / 2; h = top(x) if callable(top) else top; L.append(plank((x, (i % 2 - .5) * step, z0), (x, (i % 2 - .5) * step, h), (b - a) + .026, t, **q)) if h - z0 > .04 else None
    return L
def ribbon(P, w, h, c, up):
    """a flat raised band, for carving"""
    P = np.array(P, float); D = np.gradient(P, axis=0); D /= np.linalg.norm(D, axis=1, keepdims=True) + 1e-9; U = np.broadcast_to(np.array(up, float), P.shape); S = np.cross(D, U); r = np.stack([P - S * w / 2 - U * .003, P - S * w * .34 + U * h[:, None], P + S * w * .34 + U * h[:, None], P + S * w / 2 - U * .003], 1); m = len(P); f = [t for i in range(m - 1) for k in range(3) for t in ((i * 4 + k, i * 4 + k + 1, i * 4 + k + 5), (i * 4 + k, i * 4 + k + 5, i * 4 + k + 4))]; s = Skin(r.reshape(-1, 3), f); s.normals()
    if (s.n * np.repeat(U, 4, 0)).sum(1).mean() < 0: s.f = s.f[:, ::-1]; s.normals()
    s.c = np.clip(np.tile(np.array([.55, 1.12, 1.12, .55]), m)[:, None] * hx(c), 0, 1); return s
def knot(a, b, w, up, c='#b78d58', wave=.30, per=11):
    """two strands that go over and under each other from a to b"""
    a, b = np.array(a, float), np.array(b, float); L = np.linalg.norm(b - a); D, S, U = frame(a, b, up); n = max(1, round(L / wave)); m = n * per + 1; u = np.linspace(0, 1, m); L2 = []
    for s in (1, -1): h = .008 + .005 * s * np.cos(u * n * 2 * math.pi + .0) ; L2.append(ribbon(a + np.outer(u * L, D) + np.outer(s * np.sin(u * n * 2 * math.pi) * w * .32, S), w * .26, h, c, U))
    return L2
def mossline(a, b, r=.03, seed=0): return tube([a, (np.array(a) + b) / 2, b], [r], 5, 14, lambda t, A, p: np.array([hx(MOSS[0])]) * (.62 + .75 * noise(p[:, 0] * 17 + seed, p[:, 1] * 9, p[:, 2] * 17))[:, None], lambda t, A: .55 * (noise(np.cos(A) + t * 25 + seed, np.sin(A)) - .5))
def ends(H, d=.17, c=OAK, tw=.14):     # a wall's two posts, proud of its boards, and the tongues that close a corner
    L = []
    for s in (-1, 1): L += [timber((s * (1 - tw / 2), 0, 0), (s * (1 - tw / 2), 0, H), tw, d, c=c), timber((s * (1 + d / 2 - .046), 0, .01), (s * (1 + d / 2 - .046), 0, H - .01), .08, d - .012, c=c, seg=5, rough=0)]
    return L
SILL, PLATE = .17, .15
def wallframe(H, c=OAK, mid=None, d=.17):
    L = ends(H, d, c) + ran((-1, 0, SILL / 2), (1, 0, SILL / 2), SILL, .205, c=c) + ran((-1, 0, H - PLATE / 2), (1, 0, H - PLATE / 2), PLATE, .195, c=c)
    if mid: L += [timber((-.87, 0, mid), (.87, 0, mid), .12, .125, c=c)] + pegs([(-.93, mid), (.93, mid)], -.085) + pegs([(-.93, mid), (.93, mid)], .085)
    return L + pegs([(-.93, H - .075), (.93, H - .075), (-.93, .085), (.93, .085)], -.10) + pegs([(-.93, H - .075), (.93, H - .075)], .098)
def brace(a, b, y=-.052, w=.115, t=.06, c=OAK): return [timber((a[0], y, a[1]), (b[0], y, b[1]), w, t, c=c)]
def want(n): return not ONLY or n in ONLY
def nails(x0, x1, z, n, seed): return pegs([((a + b) / 2, z) for a, b in widths(x0, x1, n, seed)], -.064, .009, .010, '#4a4a4c')
# ---- walls
if want('wall'):
    for v in range(3):
        n = (8, 7, 9)[v]; L = upright(-.88, .88, .15, WT - .13, n, 20 + v) + wallframe(WT, mid=1.42)
        if v == 1: L += brace((-.82, .24), (.10, 1.36)) + pegs([(-.70, .38), (0, 1.24)], -.082)
        if v == 0: L += [plank((x, -.040, .17), (x, -.040, 1.36), .05, .026, knots=0) for x in [a for a, b in widths(-.88, .88, n, 20)][1:]]
        out('bWall_%d' % (v + 1), L)
if want('half'):
    for v in range(3): L = upright(-.88, .88, .15, WH - .13, (8, 7, 9)[v], 30 + v) + wallframe(WH); L += brace((-.82, .24), (.82, 1.20)) if v == 1 else []; out('bHalf_%d' % (v + 1), L)
arc = lambda p, N: np.stack([np.cos(q_ := .55 * np.sin(p[:, 0] * 1.9 + p[:, 2] * 1.3) + .40 * np.sin(p[:, 2] * 4.1 + p[:, 0])), 0 * p[:, 0], np.sin(q_)], 1)      # the way the hand went over the clay, in flat bows
STROKES = [(30, arc, (.14, .38), (.010, .022), (.945, .975), .5, (1.025, 1.055)), (24, arc, (.06, .24), (.003, .006), (.78, .90), .3, (1.05, 1.10)), (16, lambda p, N: np.stack([np.sin(p[:, 2] * 91), 0 * p[:, 0], np.cos(p[:, 0] * 83)], 1), (.025, .07), (.003, .005), (.70, .86), .4, (1.08, 1.15))]      # soft strokes of the trowel and the lime brush, thin ones, chaff in the clay: how many a square metre, along what, how long, broad and dark, how many light and how light (Robin, 2026-12-31: "Theres like no texture to it")
def panel(x0, x1, z0, z1, seed, hole=None, nu=9, nv=12, strokes=True):
    """clay and lime on wattle: a soft uneven face each side, and where it has fallen the woven rods"""
    L = []
    for s in (-1, 1):
        a, b = (nu, nv) if hole is None or s > 0 else (30, 30); u, z = np.meshgrid(np.linspace(x0, x1, a), np.linspace(z0, z1, b), indexing='ij'); h = .046 + .024 * (noise(u * 2.2 + seed, z * 1.6 + s) - .5) + .012 * (noise(u * 6 + seed, z * 7) - .5) + .005 * (noise(u * 9 + seed, z * 23) - .5); g = noise(u * 3.1 + seed, z * 2.3 + s * 4); c = lerp(np.broadcast_to(hx('#cdb68c'), u.shape + (3,)), hx('#b39a6e'), ss(.45, .75, g)[..., None] * .8) * (.90 + .12 * noise(u * 21, z * 21 + seed) + .09 * noise(u * 4 + seed, z * 15 + 3 * np.sin(u * 2)))[..., None]; c = lerp(c, hx('#8f7650'), (ss(.42, .12, z + .14 * (g - .5)) * .7)[..., None])
        if hole and s < 0: d = np.hypot((u - hole[0]) / 1.1, z - hole[1]) / hole[2] + .8 * (noise(u * 6 + seed, z * 6) - .5) + .25 * (noise(u * 19, z * 19) - .5); q = d < 1; h = np.where(q, .002, h); c = np.where(q[..., None], hx('#4a3826'), c); c = np.where((~q & (d < 1.16))[..., None], hx('#9c835a'), c)
        i, k = np.meshgrid(np.arange(a - 1), np.arange(b - 1), indexing='ij'); j = (i * b + k).ravel(); f = np.concatenate([np.stack([j, j + b, j + b + 1], 1), np.stack([j, j + b + 1, j + 1], 1)]); f = f if s < 0 else f[:, ::-1]; q = Skin(np.stack([u, s * h, z], 2).reshape(-1, 3), f); q.normals(); q.c = c.reshape(-1, 3).copy(); L.append(q)
        sound = lambda p, N: np.hypot((p[:, 0] - hole[0]) / 1.1, p[:, 2] - hole[1]) > hole[2] * 1.45 if hole and s < 0 else np.ones(len(p)); A_m = (x1 - x0) * (z1 - z0); L += [] if not strokes else [k for k in (slivers(q, int(A_m * d), w, l, b, sh, seed * 7 + s + i, sound, .0016, li, br) for i, (d, w, l, b, sh, li, br) in enumerate(STROKES)) if k is not None]
    if hole:
        cx, cz, r = hole; r0 = np.random.RandomState(seed)
        for j in range(int(r * 2 / .045)): z = cz - r + j * .045; X = np.linspace(max(x0, cx - r * 1.2), min(x1, cx + r * 1.2), 11); L.append(tube([V(x, -.022 - .012 * math.sin(x * 25 + j * math.pi), z) for x in X], [.013, .011], 5, 12, hx(HAZEL[j % 3]) * r0.uniform(1, 1.25)))
    return L
if want('daub'):
    for v in range(3):
        L = wallframe(WT, d=.18) + [timber((0, 0, .15), (0, 0, WT - .13), .125, .165)]      # upright timbers and rails only: slanting ones between clay look like a later age's (2026-12-31)
        for mid in ((1.42,), (.98,), (1.42,))[v]:
            for s in (-1, 1): L += [timber((s * .07, 0, mid), (s * .87, 0, mid), .115, .15)] + pegs([(s * .035, mid)], -.084)
        hole = (.46, .62, .27) if v == 2 else None; clay = join(panel(-.88, .88, .15, WT - .13, 40 + v, hole, 7, 9, False)); far = [far_of(ao(join(L), .03, .66, 0., (.34, .25, .24)), 260), far_of(clay, 420) if hole else clay]          # thinned apart from each other, or the clay takes the timber's colour
        L += panel(-.88, .88, .15, WT - .13, 40 + v, hole, 25, 34)
        out('bDaub_%d' % (v + 1), L, far=far)
if want('logs'):
    for v in range(2):
        n = 10; g = WT / n; L = []; r = np.random.RandomState(50 + v)
        for i in range(n):
            z = (i + .5) * g; big = .148; c = ['#a5845c', '#9a7a54', '#ae8d64'][r.randint(3)]; L.append(log((-1, 0, z), (1, 0, z), big, big, c, 5000 + v * 40 + i, 10, 6, .022, end=ENDW, knots=3))
            for s in (-1, 1): e = 1.20 + r.uniform(-.03, .05); L.append(log((s * .99, 0, z), (s * e, 0, z), .137, .130, c, None, 9, 1, .02, end=ENDW))
            if i: L += [mossline((-1.0, s * .080, i * g), (1.0, s * .080, i * g), .030, i * 3 + s) for s in (-1, 1)]
        out('bLogs_%d' % (v + 1), L, .035)
if want('window'):
    for v in range(2):
        L = upright(-.88, .88, .15, 1.16, 8, 60 + v) + upright(-.88, .88, 2.04, WT - .13, 8, 60 + v) + upright(-.88, -.50, 1.1, 2.1, 2, 62 + v) + upright(.50, .88, 1.1, 2.1, 2, 64 + v) + wallframe(WT)
        L += [timber((-.62, 0, 1.155), (.62, 0, 1.155), .10, .27), timber((-.60, 0, 2.055), (.60, 0, 2.055), .13, .20)] + [timber((s * .49, 0, 1.20), (s * .49, 0, 2.0), .10, .17) for s in (-1, 1)] + pegs([(-.52, 2.055), (.52, 2.055)], -.10)
        if v == 0: L += knot((-.44, -.101, 2.055), (.44, -.101, 2.055), .10, (0, -1, 0), wave=.22, per=9)
        for s in (-1, 1):     # its shutters, folded back or standing half open
            q = []; q += [plank((x, 0, .0), (x, 0, .78), .152, .028, knots=1, seg=3) for x in (.075, .22, .365)] + [timber((.01, -.026, z), (.43, -.026, z), .07, .028, ch=.006, seg=2) for z in (.13, .65)] + [timber((-.02, .018, z), (.25, .018, z), .03, .012, c=[IR], ch=.004, seg=1) for z in (.13, .65)]; q = join(q); a = -.04 if v == 0 else (-.95 if s > 0 else -.62); m = rot(0, 0, a); q.p = q.p @ m.T
            if s < 0: q.p = q.p * V(-1, 1, 1); q.f = q.f[:, ::-1]
            q.normals(); q.p = q.p + V(s * .535, -.118, 1.215); L.append(q)
        out('bWindow_%d' % (v + 1), L)
if want('door'):
    for v in range(2):
        L = upright(-.88, -.55, .15, WT - .13, 2, 70 + v) + upright(.55, .88, .15, WT - .13, 2, 72 + v) + upright(-.60, .60, 2.28, WT - .13, 5, 74 + v) + ends(WT) + ran((-1, 0, WT - .075), (1, 0, WT - .075), PLATE, .195) + pegs([(-.93, WT - .075), (.93, WT - .075)], -.10)
        for s in (-1, 1): L += [timber((s * .78, 0, .085), (s * .998, 0, .085), .17, .205), timber((s * .59, 0, .085), (s * .80, 0, .085), .165, .20), timber((s * .575, 0, 0), (s * .575, 0, 2.26), .11, .20)] + [timber((s * .92, 0, .085), (s * 1.095, 0, .085), .158, .193, seg=2, rough=0)]
        L += [timber((-.72, 0, 2.33), (.72, 0, 2.33), .19, .235), timber((-.52, 0, .02), (.52, 0, .02), .04, .19)] + pegs([(-.62, 2.33), (.62, 2.33)], -.118, .016)
        for y in (-1, 1): L += knot((-.52, y * .1185, 2.33), (.52, y * .1185, 2.33), .15, (0, y, 0), wave=.26 if v == 0 else .35)
        out('bDoor_%d' % (v + 1), L)
if want('leaf'):       # hangs from its left edge: 0 to 1.02 along x, its front toward -y
    L = []
    for i, (a, b) in enumerate(widths(.0, 1.02, 4, 81, .22)): L.append(plank(((a + b) / 2, 0, .06), ((a + b) / 2, 0, 2.235), b - a - .004, .05, seg=6, knots=2))
    for z in (.45, 1.78): L += [timber((-.03, -.032, z), (.80, -.032, z), .055, .012, c=[IR], ch=.004, seg=4)] + [timber((.78, -.032, z), (.90, -.032, z + s * .07), .035, .012, c=[IR], ch=.004, seg=1) for s in (-1, 1)] + pegs([(x, z) for x in (.10, .33, .56, .76)], -.038, .013, .009, '#55575b') + [timber((.05, .036, z), (.97, .036, z), .13, .036, seg=5)] + pegs([(x, z) for x in (.15, .5, .85)], .054, .012, .01)
    L += [timber((.08, .036, .55), (.94, .036, 1.68), .11, .032, seg=5)] + [tube([V(.90 + .055 * math.sin(a), -.040 - .012 * math.sin(a / 2), 1.06 - .055 + .055 * math.cos(a)) for a in np.linspace(0, 6.283, 13)], [.0085], 6, 12, hx(IR)), log((.90, -.02, 1.062), (.90, -.052, 1.062), .017, c=IR, sides=6, seg=1, bark=0, end=IR), tube([V(.90, .03, .98), V(.90, .07, 1.0), V(.90, .07, 1.12), V(.90, .03, 1.14)], [.014, .013], 6, 8, hx('#9a7147'))]
    out('bLeaf_1', L, .02, ground=None)
if want('gable'):
    for v in range(2):
        n = (9, 8)[v]; L = []; bw = .31
        for i, (a, b) in enumerate(widths(-.88, 1.0, n, 90 + v)):      # boards cut to the slope
            x = (a + b) / 2; q = plank((x, (i % 2 - .5) * .022, 0), (x, (i % 2 - .5) * .022, 1), b - a + .02, .045, seg=5); q.p[:, 2] = .10 + q.p[:, 2] * np.maximum(1 - q.p[:, 0] - .10, .01); q.normals(); L.append(q)
        L += ran((-1, 0, .075), (1, 0, .075), .15, .17) + [timber((-.93, 0, .02), (-.93, 0, 1.93), .14, .17), timber((-.86, 0, .80), (.16, 0, .80), .11, .12)] + pegs([(-.93, .80), (-.93, .075), (.7, .075)], -.088) + pegs([(-.93, .80)], .088)
        D = V(S2, 0, -S2); N = V(S2, 0, S2)
        L.append(timber(V(-1, 0, 2) + N * .085 + D * .01, V(1, 0, 0) + N * .085 + D * .385, .27, .235, (0, -1, 0), seg=6))
        for y, e0 in ((-.137, .30), (.128, .02)):      # the bargeboards: one goes past the peak and crosses its fellow there
            a, b = V(-1, 0, 2) + N * .090 - D * e0 + V(0, y, 0), V(1, 0, 0) + N * .090 + D * .40 + V(0, y, 0); L.append(timber(a, b, bw, .045, (0, np.sign(y), 0), c=['#94754d'], ch=.012, seg=9)); u = V(0, np.sign(y), 0); L += knot(a + N * .055 + D * (.10 if y > 0 else .20) + u * .0235, b + N * .055 - D * .07 + u * .0235, .145, u, '#bd9a68', .30 if v == 0 else .24, 8)
            if y < 0: L += [tube([a + D * .03 + N * .02, a - D * .10 + N * .05, a - D * .19 + N * .14, a - D * .17 + N * .23, a - D * .10 + N * .23], [.080, .064, .044, .024, .010], 7, 10, lambda t, A, p: np.array([hx('#94754d')]) * (.8 + .4 * noise(t * 9, A))[:, None], cap=True)]     # its end carved to a curl
        out('bGable_%d' % (v + 1), L, ground=None)
if want('gableL'):
    for v in range(1):
        n = (9, 8)[v]; L = []; bw = .31
        for i, (a, b) in enumerate(widths(-.88, 1.0, n, 90 + v)):      # boards cut to the slope
            x = (a + b) / 2; q = plank((x, (i % 2 - .5) * .022, 0), (x, (i % 2 - .5) * .022, 1), b - a + .02, .045, seg=5); q.p[:, 2] = .10 + q.p[:, 2] * np.maximum((1 - q.p[:, 0]) / 2 - .08, .01); q.normals(); L.append(q)
        L += ran((-1, 0, .075), (1, 0, .075), .15, .17) + [timber((-.93, 0, .02), (-.93, 0, .93), .14, .17), timber((-.86, 0, .46), (.05, 0, .46), .10, .12)] + pegs([(-.93, .46), (-.93, .075), (.7, .075)], -.088) + pegs([(-.93, .46)], .088)
        D = V(2, 0, -1) / math.sqrt(5); N = V(1, 0, 2) / math.sqrt(5)
        L.append(timber(V(-1, 0, 1) + N * .085 + D * .01, V(1, 0, 0) + N * .085 + D * .385, .27, .235, (0, -1, 0), seg=6))
        for y, e0 in ((-.137, .30), (.128, .02)):      # the bargeboards: one goes past the peak and crosses its fellow there
            a, b = V(-1, 0, 1) + N * .090 - D * e0 + V(0, y, 0), V(1, 0, 0) + N * .090 + D * .40 + V(0, y, 0); L.append(timber(a, b, bw, .045, (0, np.sign(y), 0), c=['#94754d'], ch=.012, seg=9)); u = V(0, np.sign(y), 0); L += knot(a + N * .055 + D * (.10 if y > 0 else .20) + u * .0235, b + N * .055 - D * .07 + u * .0235, .145, u, '#bd9a68', .30 if v == 0 else .24, 8)
            if y < 0: L += [tube([a + D * .03 + N * .02, a - D * .10 + N * .05, a - D * .19 + N * .14, a - D * .17 + N * .23, a - D * .10 + N * .23], [.080, .064, .044, .024, .010], 7, 10, lambda t, A, p: np.array([hx('#94754d')]) * (.8 + .4 * noise(t * 9, A))[:, None], cap=True)]     # its end carved to a curl
        out('bGableL_%d' % (v + 1), L, ground=None)
# ---- timbers
def band(p, D, w, up, c='#b98c55'):      # a carved band round a post: two rounds and a row of points between
    D = unit(D); L = []; a, S, U = frame(p, p + D, up)
    for q in (-.075, .075): L.append(timber(p + D * (q - .013), p + D * (q + .013), w + .022, w + .022, up, [c], .02, seg=1, rough=0))
    for X, Y in ((S, U), (U, -S), (-S, -U), (-U, S)): zz = [p + Y * (w / 2 + .0005) + X * ((k / 6 - .5) * w * .84) + D * (.042 * (1 if k % 2 else -1)) for k in range(7)]; L.append(ribbon(zz, .018, np.full(7, .008), c, Y))
    return L
for nm, H in (('post', WT), ('postS', WH)):
    if want(nm):
        for v in range(2): L = [timber((0, 0, 0), (0, 0, H), .19, .19, ch=.030, seg=int(H / .16))] + (band(V(0, 0, H - .32), (0, 0, 1), .19, (0, -1, 0)) if v == 0 else []) + (band(V(0, 0, H * .5), (0, 0, 1), .19, (0, -1, 0)) if v == 1 and H > 2 else []); out(('bPost_%d' if nm == 'post' else 'bPostS_%d') % (v + 1), L)
if want('beam'):
    for v in range(2): out('bBeam_%d' % (v + 1), ran((-1, 0, 0), (1, 0, 0), .19, .18, ch=.028) + (band(V(0, 0, 0), (1, 0, 0), .185, (0, -1, 0)) if v == 1 else pegs([(-.9, 0), (.9, 0)], -.092)), ground=None)
if want('rake'):
    for v in range(2): out('bRake_%d' % (v + 1), [timber((-1.03, 0, -.03), (1.03, 0, 2.03), .17, .16, ch=.026)] + pegs([(-.86, .14), (.86, 1.86)], -.082), ground=None)
# ---- floors
def floor(w, d, n, seed, name):
    L = []; r = np.random.RandomState(seed)
    for i, (a, b) in enumerate(widths(-d, d, n, seed, .26)):
        z = -.028 - r.uniform(0, .006); y = (a + b) / 2; cut = r.uniform(-.45, .45) * w if r.rand() < .45 else None
        for x0, x1 in ([(-w, cut - .004), (cut + .004, w)] if cut is not None else [(-w, w)]): L.append(plank((x0, y, z), (x1, y, z), b - a - .010, .052, (0, 0, 1), seg=5, knots=2)); L += [stud((x, y + s * (b - a) * .24, z + .022), (0, 0, 1), .010, .0065, '#5d4a36', 1) for x in ((-.86 * w, .86 * w) if w > .6 else (0,)) for s in (-1, 1)]
    for x in ((-.86 * w, 0, .86 * w) if w > .6 else (-.36, .36)): L.append(timber((x, -d, -.115), (x, d, -.115), .13, .12, (0, 0, 1), seg=6))
    out(name, L, .028, ground=None)
if want('floor'):
    for v in range(3): floor(1, 1, (8, 7, 8)[v], 100 + v, 'bFloor_%d' % (v + 1))
if want('floorS'):
    for v in range(2): floor(.5, .5, 4, 110 + v, 'bFloorS_%d' % (v + 1))
# ---- roofs: u down the slope from the peak's line, n out from it, x along
# pitch(rise, run) sets the slope all of it is made for: CA along, SA down
CA = SA = S2; LEN = 2 / S2; RISE = 2
def pitch(rise, run):
    global CA, SA, LEN, RISE
    LEN = math.hypot(rise, run); CA, SA, RISE = run / LEN, rise / LEN, rise
def roofp(run): return lambda x, u, n: np.stack(np.broadcast_arrays(x, run / 2 - CA * np.asarray(u, float) - SA * np.asarray(n, float), RISE + CA * np.asarray(n, float) - SA * np.asarray(u, float)), -1)
def skin(P, C, flip=False):
    m, n = P.shape[:2]; i, k = np.meshgrid(np.arange(m - 1), np.arange(n - 1), indexing='ij'); j = (i * n + k).ravel(); f = np.concatenate([np.stack([j, j + n, j + n + 1], 1), np.stack([j, j + n + 1, j + 1], 1)]); s = Skin(P.reshape(-1, 3), f[:, ::-1] if flip else f); s.normals(); s.c = np.clip(np.broadcast_to(C, P.shape), 0, 1).reshape(-1, 3).copy(); return s
def facing(s, d):
    if (s.n @ np.array(d, float)).mean() < 0: s.f = s.f[:, ::-1]; s.normals()
    return s
def under(run, seed, boards):
    """rafters, battens and what lies on them, seen from inside"""
    q = roofp(run); L_ = LEN; L = []; a, b = -.0, L_ + .20; N = (0, -SA, CA)
    for x in (-.90, 0, .90): L.append(timber(q(x, a, 0), q(x, b, 0), .12, .12, N, seg=int(6 * run)))
    if boards:
        for i, (u, w) in enumerate(widths(-.02, b + .06, int(round((b + .06) / .24)), seed)): L.append(plank(q(-1, (u + w) / 2, .083), q(1, (u + w) / 2, .083), w - u - .006, .036, N, seg=4))
    else:
        for i in range(int(L_ / .30) + 1): u = .10 + i * .30; L.append(log(q(-1, u, .075), q(1, u, .075), .021, .019, HAZEL, None, 6, 4, .08))
        x, u = np.meshgrid(np.linspace(-1, 1, 24), np.linspace(-.09, b + .05, 7 * run + 2), indexing='ij'); L.append(facing(skin(q(x, u, .092 + .010 * noise(x * 14, u * 3)), hx('#bb9d62') * (.66 + .5 * noise(x * 30 + seed, u * 2.2))[..., None]), (0, SA, -CA)))
    return L
def edge(x): return ss(1.0, .86, np.abs(x))      # nothing uneven where two roofs meet
def level(x): return edge(x) * ss(.03, .11, np.abs(np.abs(x) - .5))      # nor where the half metre past a gable, the outer end of the same roof once more (eaves.gd), begins
STRAW_ = .215      # how thick it lies
def course(i, rows, E, seed):
    """one course of a thatched slope: from where to where down it, how ragged its cut end is at x, and how high it lies and in what colour at a place (x, u), t of its own way down"""
    h0 = STRAW_; lip = lambda k: E * (k + 1) / rows; last = i == rows - 1; u0 = -h0 if i == 0 else lip(i - 1) - .10
    rag = lambda x: (.012 * (noise(x * 7 + seed, 3) - .5) * 2 if last else .060 * (noise(x * 6 + seed + i * 9, i) - .5) * 2 + .05 * (noise(x * 23 + seed, i) - .5) * 2) * edge(x)
    high = lambda x, u, t: h0 + (.055 if last else .030) * t ** 1.5 - (.045 if i else 0) * (1 - t) ** 2 + (.030 * (noise(x * 3.3 + seed + i * 5, u * 2.1) - .5) + .014 * (noise(x * 13 + seed, u * 1.7) - .5)) * edge(x)
    return u0, lip(i), rag, high, lambda x, u, t: straw_(noise(x * 27 + seed + i * 3, u * 1.3), noise(x * 2.4 + seed, u * 1.4 + i), t)
def straw_(fine, bro, t): return lerp(np.broadcast_to(hx('#c6a55d'), fine.shape + (3,)), hx('#94773c'), ss(.35, .75, fine * .7 + bro * .4)[..., None] * .8) * (.88 + .16 * t)[..., None]
def thatch(run, seed, name, clear=0.0):      # clear: so far from the hip, in metres, no crossed spars are set on it: there the hip has its own (hipthatch)
    q = roofp(run); r = np.random.RandomState(seed); E = LEN + .46; L = under(run, seed, False); nx = 46; X = np.linspace(-1, 1, nx); rows = run + 1; h0 = STRAW_
    for i in range(rows):      # each course laid over the one below, thickest at its cut end
        u0, u1, rag, high, shade = course(i, rows, E, seed); u = np.linspace(0, 1, 6); x, t = np.meshgrid(X, u, indexing='ij'); uu = u0 + t * (u1 + rag(X)[:, None] - u0); nn = high(x, uu, t); L.append(facing(skin(q(x, uu, nn), shade(x, uu, t)), (0, -SA, CA)))
        bot = .09 if i == rows - 1 else h0 - .035; z = np.linspace(0, 1, 4 if i == rows - 1 else 2); xx, s = np.meshgrid(X, z, indexing='ij'); eu = uu[:, -1:] - s * (.05 if i == rows - 1 else .02); en = nn[:, -1:] + (bot - nn[:, -1:]) * s; cc = hx('#c4a65f') * ((1.0 - .45 * s) * (.72 + .5 * noise(xx * 46, s * 3 + seed)))[..., None]; L.append(facing(skin(q(xx, eu, en), cc), (0, -CA, -SA)))
        k = 90 if i < rows - 1 else 60; xs = r.uniform(-.97, .97, k); ue = np.interp(xs, X, uu[:, -1]); ne = np.interp(xs, X, nn[:, -1]) - r.uniform(.005, .05 if i < rows - 1 else .15, k); L.append(straws(q(xs, ue - .05, ne), q(xs + r.normal(0, .02, k), ue + .05, ne - .004) - q(xs, ue, ne), np.tile(V(0, -SA, CA), (k, 1)), .13, .015, seed + i, ['#d3b56d', '#b89a55', '#9c7f43']))
        k = 60; xs = r.uniform(-.95, .95, k); us = r.uniform(.25, .85, k); us = u0 + us * (u1 - u0); L.append(straws(q(xs, us, h0 + .012 + .03 * ((us - u0) / (u1 - u0)) ** 1.5), q(xs * 0, us * 0 + 1, us * 0 + .05) - q(xs * 0, us * 0, us * 0), np.tile(V(0, -SA, CA), (k, 1)), .22, .013, seed + 50 + i, ['#d3b56d', '#b89a55', '#a98a4b']))
        if rodded(i, rows):      # hazel rods along it, pinned with crossed spars
            for k, uo in enumerate(RODS): g = u1 - uo; L.append(tube([q(a, g + .008 * math.sin(a * 9.4248) * 0, h0 + .052) for a in np.linspace(-1, 1, 9)], [.012], 5, 10, hx(HAZEL[k]) * 1.1))
            for k in range(5):
                a = -1 + (k + .5) * .4
                if (1 - a) * (CA * (u1 - .41) + SA * h0) / 2 >= clear: L += [tube([q(a - .11 * s, u1 - .53, h0 + .058), q(a, u1 - .41, h0 + .072), q(a + .11 * s, u1 - .29, h0 + .060)], [.0085], 4, 4, hx(HAZEL[(k + s) % 3])) for s in (-1, 1)]
    for sx in (-1, 1): u, s = np.meshgrid(np.linspace(-.12, E - .03, 6 * run), np.linspace(0, 1, 4), indexing='ij'); n = .09 + s * (h0 - .085); uu = np.where(u < 0, -n, u); L.append(facing(skin(q(np.full(u.shape, sx * .998), uu, n), hx('#ab8c49') * (.55 + .7 * noise(s * 9 + seed, u * 26))[..., None]), (sx, 0, 0)))
    return L if name is None else out(name, L, .034, .42, None)
RODS = (.30, .52)      # so far above a course's cut end they lie,
def rodded(i, rows): return i == rows - 1 or (i == 0 and rows > 2)      # and on which courses
SOD = .275      # how thick it lies
def sod(x, u, t, seed):
    """how high the sod lies at a place of the slope, and its colour there; t goes from the peak to the eaves, 0 to 1"""
    n = SOD + (.075 * (noise(x * 2.6 + seed, u * 2.4) - .5) + .035 * (noise(x * 7 + seed, u * 7) - .5)) * level(x) * ss(.36, .70, u) - .05 * ss(.94, 1, t)
    c = lerp(np.broadcast_to(hx('#6f8240'), x.shape + (3,)), hx('#828a47'), ss(.5, .8, noise(x * 5 + seed, u * 5))[..., None]); return n, lerp(c, hx('#566c34'), ss(.45, .2, noise(x * 3 + seed, u * 3))[..., None]) * (.80 + .40 * noise(x * 13, u * 13 + seed))[..., None]
def turf(run, seed, name, most=1.0):      # most: how far toward x 1 grass grows, whose place is taken by the hip's own (hipsod)
    q = roofp(run); r = np.random.RandomState(seed); E = LEN + .30; L = under(run, seed, True); h0 = SOD
    for k in range(5): w = .44; x = -1 + (k + .5) * .4; u, s = np.meshgrid(np.linspace(E - .5, E + .07 + r.uniform(0, .05), 4), np.linspace(-.5, .5, 5), indexing='ij'); P = q(np.clip(x + s * w, -1, 1), u, .112 + .012 * (k % 2) + .02 * (s * 2) ** 2 * 0); c = lerp(np.broadcast_to(hx('#8f6a48'), P.shape), hx('#4f3a2a'), (ss(.55, .72, noise(P[..., 0] * 5 + k, u * 22)) * .85)[..., None]); L.append(sheet(P, c, .010))      # birch bark under the sod, its brown inner side down: the white one shone like tin under the eaves
    L.append(facing(skin(q(*np.meshgrid([-1, 1], np.linspace(-.1, E, 11 * run), indexing='ij'), .104), hx('#5a4632')), (0, SA, -CA)))      # as many rows as the sod over it: the eaves bend it with the rest (eaves.gd), and a flat sheet would come through
    X = np.sort(np.concatenate([np.linspace(-1, 1, 30), [-.53, -.5, -.47, .47, .5, .53]])); u = np.linspace(0, 1, 11 * run); x, t = np.meshgrid(X, u, indexing='ij'); uu = -h0 + t * (E - .06 + h0) + (t == 1) * .03 * (noise(x * 6 + seed, 1) - .5) * level(x); nn, c = sod(x, uu, t, seed); L.append(facing(skin(q(x, uu, nn), c), (0, -SA, CA)))
    xx, s = np.meshgrid(X, np.linspace(0, 1, 5), indexing='ij'); L.append(facing(skin(q(xx, uu[:, -1:] - .03 * s + .02 * (noise(xx * 12, s * 5 + seed) - .5) * level(xx), nn[:, -1:] + (.115 - nn[:, -1:]) * s), lerp(np.broadcast_to(hx('#5b6a34'), xx.shape + (3,)), hx('#4a3627'), ss(.05, .35, s)[..., None]) * (.7 + .6 * noise(xx * 20, s * 9))[..., None]), (0, -CA, -SA)))
    for sx in (-1, 1): a, s = np.meshgrid(np.linspace(-.2, E - .06, 7 * run), np.linspace(0, 1, 5), indexing='ij'); n = .10 + s * (h0 - .10 - .05 * ss(.94, 1, (a + h0) / (E - .06 + h0))); L.append(facing(skin(q(np.full(a.shape, sx * .998), np.where(a < 0, -n, a), n), lerp(np.broadcast_to(hx('#4d3929'), a.shape + (3,)), hx('#5f6e36'), ss(.72, .95, s)[..., None]) * (.7 + .6 * noise(a * 16, s * 8 + seed))[..., None]), (sx, 0, 0)))
    L += [log(q(-1, E + .005, .158), q(1, E + .005, .158), .078, .076, ['#8a6a48'], None, 10, 6, .05, end=ENDW)] + [tube([q(a, E - .10, .0), q(a, E + .10, .02), q(a, E + .125, .155), q(a, E + .085, .238)], [.026, .024, .018], 6, 8, hx(OAK[0])) for a in (-.55, .55)]      # the log that holds the sod, on wooden hooks; both lie lower than the sod is thick, and that lies even (.36) so far down: where another roof goes on below they are under its sod
    k = 420 * run; xs, us = r.uniform(-.98, .98, k), r.uniform(.30, E - .06, k); cl = noise(xs * 3 + seed, us * 3); keep = (r.rand(k) < 1.6 * ss(.30, .75, cl) + .08) & (xs < most); xs, us, cl = xs[keep], us[keep], cl[keep]; k = len(xs); ns = np.full(k, h0 - .035) + .06 * (noise(xs * 2.6 + seed, us * 2.4) - .5); D = np.stack([r.normal(0, .35, k), r.normal(-.15, .3, k), np.ones(k)], 1); gc = np.array([hx(z) for z in ('#758a42', '#8a9450', '#5f7638', '#a09a58')])[r.randint(4, size=k)] * r.uniform(.8, 1.15, (k, 1)); s = cards(q(xs, us, ns), D, np.tile(V(0, -SA, CA), (k, 1)), r.uniform(.016, .030, k), r.uniform(.09, .17, k) * (.7 + .8 * cl), gc, 0, .1, 1.18); b2 = Skin(s.p.copy(), s.f[:, ::-1].copy()); b2.c, b2.w, b2.n = s.c * .9, s.w, s.n; L += [s, b2]
    for j in range(9 * run // 2): a, u_ = r.uniform(-.85, .85), r.uniform(.2, E - .3); p = q(a, u_, h0 + .10); fc = hx(('#e6e0cf', '#d9b23f', '#a884a0')[r.randint(3)]); L += [ball(p + V(0, 0, .02), (.020, .020, .011), j, fc, 6, 3, .1, 0), ball(p + V(0, 0, .03), .008, j, hx('#c99b34'), 5, 3, 0, 0)]
    return L if name is None else out(name, L, .034, .55, None)
def bent(L, way):
    """a corner: one slope cut along the line from the peak's corner to the eaves', and its fellow across that line. way 1: outward (a hip), its low
    corner at x 1, y -1; way -1: inward (a valley), the only low corner there"""
    s = join(L); s = Skin(s.p, s.f) if s.n is None else s; z = -s.p[:, 1]; x = s.p[:, 0].copy(); c = s.c.copy(); w = s.w.copy(); f = np.clip((1 + z) / 2, 0, None) if way > 0 else np.clip((1 - z) / 2, 0, 1); p = s.p.copy(); p[:, 0] = -1 + (x + 1) * f if way > 0 else 1 - (1 - x) * f
    A = Skin(p, s.f); A.n, A.c, A.w = s.n.copy(), c, w; keep = np.linalg.norm(np.cross(p[s.f[:, 1]] - p[s.f[:, 0]], p[s.f[:, 2]] - p[s.f[:, 0]]), axis=1) > 1e-6; A.f = A.f[keep]
    m = lambda q: np.stack([-q[:, 1], -q[:, 0], q[:, 2]], 1); B = Skin(m(p), A.f[:, ::-1]); B.n, B.c, B.w = m(A.n), c.copy(), w.copy(); return [A, B]
def hipsod(run, seed):
    """what lies along the hip of a turf roof: the sod itself swells there and is trodden round, a hand's breadth high in the middle, under the same grass and in the same
    colours as beside it, and runs out to nothing at the foot. Row for row it goes with the sod of `turf`, so that the eaves bend both alike (eaves.gd)"""
    q = roofp(run); r = np.random.RandomState(seed + 9); E = LEN + .30; m = 13; rows = 11 * run; t, s = np.meshgrid(np.linspace(0, 1, rows), np.linspace(-1, 1, m), indexing='ij'); u = -SOD + t * (E - .06 + SOD)
    def lay(u, t, s, over=0.0):      # u down the slope, s across the hip from -1 to 1: what lies there, on the one slope or the other
        y = q(0 * u, u, 0 * u + SOD)[..., 1]; f = np.maximum((1 - y) / 2, 1e-4); w = np.minimum(.40 + .06 * noise(u * 1.7, seed + np.sign(s) * 3), 1.9 * f) * np.abs(s); x = 1 - w / f; n, c = sod(x, u, t, seed)
        high = np.minimum(1, f / .30) * (.010 + .036 * ss(1, .88, t) + .080 * ss(1, .55, t) * (.72 + .56 * noise(u * 2.3 + seed, s * .8))); n = n + high * ss(1, .05, np.abs(s)) - .012 * np.abs(s) ** 8 + over; p = q(0 * u, u, n); p[..., 0] = -p[..., 1] - w
        b = np.stack([-p[..., 1], -p[..., 0], p[..., 2]], -1); return np.where(s[..., None] >= 0, p, b), c * (1 + (.22 * noise(u * 4 + 3, s * 2 + seed) - .11) * ss(1, .5, np.abs(s)))[..., None]
    P, c = lay(u, t, s); round_ = ss(1, .86, t[:, 1:-1, None])      # trodden round, which takes 3 cm of what it swells; its corner at the foot is the sod's own
    for _ in range(3): P[:, 1:-1] += ((P[:, :-2] + P[:, 2:]) / 2 - P[:, 1:-1]) / 2 * round_
    top = facing(skin(P, c), unit(V(1, -1, 1.4))); e = np.broadcast_to(s[:1], P.shape[:2]).ravel(); k = ss(.45, .95, np.abs(e))[:, None]; g = top.n * (1 - k) + np.where(e[:, None] >= 0, V(0, -SA, CA), V(SA, 0, CA)) * k; top.n = g / np.linalg.norm(g, axis=1, keepdims=True)      # lit at its sides as the sod it comes out of
    L = [top, facing(skin(np.stack([P[-1], lay(u[-1:] + .004, t[-1:], s[-1:], -.12)[0][0]]), np.stack([c[-1] * .8, c[-1] * 0 + hx('#4a3627')])), (1, -1, -.5))]
    k = 230 * run; t = r.uniform(.12, .95, k); s = r.uniform(-1, 1, k); u = -SOD + t * (E - .06 + SOD); p, c = lay(u, t, s, -.045); keep = r.rand(k) < 1.6 * ss(.30, .75, noise(u * 3 + seed, s * 1.5)) + .16; k = keep.sum(); N = np.where(s[keep, None] >= 0, V(0, -SA, CA), V(SA, 0, CA))
    gc = np.array([hx(z) for z in ('#758a42', '#8a9450', '#5f7638', '#a09a58')])[r.randint(4, size=k)] * r.uniform(.8, 1.15, (k, 1)); g = cards(p[keep], np.stack([r.normal(0, .3, k), r.normal(0, .3, k), np.ones(k)], 1), N, r.uniform(.016, .030, k), r.uniform(.09, .17, k) * r.uniform(.8, 1.3, k), gc, 0, .1, 1.18)
    b = Skin(g.p.copy(), g.f[:, ::-1].copy()); b.c, b.w, b.n = g.c * .9, g.w, g.n; return L + [g, b]
def hipthatch(run, seed):
    """what lies along the hip of a thatched roof: the thatch itself, course by course, laid round over it. Each course goes on in the same straw from the one slope to the other, swells there by a hand's breadth and has its cut end
    round the corner; the hazel rods go over it with it, and a pair of spars holds them on the hip. Row for row it goes with `thatch`, so that the eaves bend both alike (eaves.gd)"""
    q = roofp(run); r = np.random.RandomState(seed + 9); E = LEN + .46; rows = run + 1; h0 = STRAW_; m = 17; T = np.linspace(0, 1, 6); S = np.linspace(-1, 1, m); L = []; NA, NB = V(0, -SA, CA), V(SA, 0, CA)
    def at(u, n, w, s):      # the place so far down the slope, so high over it and w from the hip, on the one slope or the other
        p = q(0 * u, u, n); p[..., 0] = -p[..., 1] - w; return np.where(s[..., None] >= 0, p, np.stack([-p[..., 1], -p[..., 0], p[..., 2]], -1))
    for i in range(rows):
        u0, u1, rag, high, shade = course(i, rows, E, seed); t, s = np.meshgrid(T, S, indexing='ij'); a = np.abs(s); u = u0 + t * (u1 - u0); f = np.maximum((CA * u + SA * h0) / 2, 1e-4); wide = np.minimum(HIP + .07 * (noise(u * 1.7 + i * 3, seed + np.sign(s) * 3) - .5), 1.9 * f); x = 1 - wide * a / f
        mid = ss(1, .1, a); u = u + t * (rag(x) + (.045 + .05 * (noise(s * 5 + seed, i * 3) - .5)) * ss(1, .25, a)); n = high(x, u, t); w = (1 - x) * np.maximum((CA * u + SA * n) / 2, 0); foot = ss(1, .5, t) if i == rows - 1 else 1.0
        n = n + mid * np.minimum(1, f / .30) * (.050 + .035 * foot + .020 * t ** 2 + .025 * (noise(u * 2.3 + seed, s * .8) - .5)) - .010 * a ** 8; P = at(u, n, w, s)
        for _ in range(3): P[:, 1:-1] += ((P[:, :-2] + P[:, 2:]) / 2 - P[:, 1:-1]) / 2
        d = P[-1] - P[-2]; P += (d / np.linalg.norm(d, axis=1, keepdims=True) * ((.05 if i < rows - 1 else .02) * (noise(S * 9 + seed * .7, i * 5) - .5) * 2 * ss(1, .8, np.abs(S)))[:, None])[None] * T[:, None, None] ** 3      # and ragged
        own = straw_(noise(np.sign(s) * w * 34 + seed, u * 1.3 + i * 3), noise(np.sign(s) * w * 3 + seed, u * 1.4 + i), t); c = lerp(own, shade(x, u, t), ss(.45, .95, a)[..., None]); top = facing(skin(P, c), unit(V(1, -1, 1.4)))
        k = ss(.45, .95, a).reshape(-1, 1); g = top.n * (1 - k) + np.where(s.reshape(-1, 1) >= 0, NA, NB) * k; top.n = g / np.linalg.norm(g, axis=1, keepdims=True); L.append(top)      # lit at its sides as the thatch it comes out of
        last = i == rows - 1; h = np.linspace(0, 1, 4 if last else 3)[:, None]; I = at(u[-1:] - (.05 if last else .02), np.full((1, m), .09 if last else h0 - .035), w[-1:], s[-1:])[0]
        for _ in range(3): I[1:-1] += ((I[:-2] + I[2:]) / 2 - I[1:-1]) / 2
        cut = P[-1][None] * (1 - h[..., None]) + I[None] * h[..., None]; L.append(facing(skin(cut, hx('#c4a65f') * ((1.0 - .45 * h) * (.72 + .5 * noise(s[:1] * wide[-1:] * 46, h * 3 + seed)))[..., None]), unit(V(1, -1, -.6))))      # its cut end
        G = top.n.reshape(P.shape); on = lambda A, tt, ss_: np.stack([np.interp(ss_, S, [np.interp(tt, T, A[:, j, d]) for j in range(m)]) for d in range(3)], -1)      # a place on it, or what stands straight up from it there
        for k, lo, hi, long, wd in ((26 if last else 34, 1.0, 1.0, .13, .015), (22, .25, .85, .22, .013)):      # loose straws: at the cut end, and lying on it
            z, y = r.uniform(-.92, .92, k), r.uniform(lo, hi, k); p = np.array([on(P, b, d) for b, d in zip(y, z)]); g = np.array([on(G, b, d) for b, d in zip(y, z)]); D = p - np.array([on(P, b - .2, d) for b, d in zip(y, z)]); D /= np.linalg.norm(D, axis=1, keepdims=True) + 1e-9
            p = p - D * .05 - g * (r.uniform(.005, .12 if last else .05, k)[:, None] if lo == 1.0 else -.004); L.append(straws(p, D + r.normal(0, .03 if lo == 1.0 else .06, (k, 3)), g, long, wd, seed + i + int(lo * 40), ['#d3b56d', '#b89a55', '#9c7f43']))
        if rodded(i, rows):
            lie = lambda uo, d, over=0.0: on(P, (u1 - uo - u0) / (u1 - u0), d) + on(G, (u1 - uo - u0) / (u1 - u0), d) * (.012 + .016 * ss(.6, 1, abs(d)) + over)
            L += [tube([lie(uo, d) for d in np.linspace(-1.04, 1.04, 11).clip(-1, 1)], [.012], 5, 14, hx(HAZEL[k]) * 1.1) for k, uo in enumerate(RODS)]
            L += [tube([lie(.55, -.30 * b), lie(.48, -.2 * b, .010), lie(.41, 0, .014 + .004 * b), lie(.34, .2 * b, .010), lie(.27, .30 * b)], [.0095], 4, 6, hx(HAZEL[(1 + b) % 3])) for b in (-1, 1)]
    return L
HIP = .40      # so far from the hip, to either side, the thatch swells
def opened(L):
    """the two slopes of a hip without what lies under its own thatch"""
    for s in L:
        y, x = (s.p[:, 1], s.p[:, 0]) if s is L[0] else (-s.p[:, 0], -s.p[:, 1]); n = SA * (1 - y) + CA * (s.p[:, 2] - RISE); hid = (n > STRAW_ - .05) & (-y - x < .5 * np.minimum(HIP - .04, .95 * (1 - y))); s.f = s.f[~hid[s.f].all(1)]; k, s.f = np.unique(s.f, return_inverse=True); s.f = s.f.reshape(-1, 3); s.p, s.n, s.c, s.w = s.p[k], s.n[k], s.c[k], s.w[k]
    return L
def corner(make, seed, way, name, rise=2):
    pitch(rise, 2); turfy = make is turf; L = bent(make(2, seed, None, .82 if turfy else .30) if way > 0 else make(2, seed, None), way)
    if way > 0: L = (L + hipsod(2, seed) if turfy else opened(L) + hipthatch(2, seed)) + [timber(V(-1.04, 1.04, RISE * 1.02 - .10), V(1.10, -1.10, -.05 * RISE - .10), .14, .13, (0, 0, 1), seg=8)]
    else: L.append(timber(V(-1, 1, RISE - .12), V(1.04, -1.04, -.12), .15, .14, (0, 0, 1), seg=8))
    out(name, L, .040, .45, None)
if want('roof'):
    pitch(2, 2)
    for v in range(3): thatch(2, 200 + v * 7, 'bRoof_%d' % (v + 1))
if want('roofS'):
    pitch(1, 1)
    for v in range(2): thatch(1, 230 + v * 7, 'bRoofS_%d' % (v + 1))
if want('roofT'):
    pitch(2, 2)
    for v in range(3): turf(2, 260 + v * 7, 'bRoofT_%d' % (v + 1))
if want('roofL'):
    pitch(1, 2)
    for v in range(2): thatch(2, 245 + v * 7, 'bRoofL_%d' % (v + 1))
if want('roofO'): corner(thatch, 271, 1, 'bRoofO_1')
if want('roofI'): corner(thatch, 274, -1, 'bRoofI_1')
if want('roofLO'): corner(thatch, 281, 1, 'bRoofLO_1', 1)
if want('roofLI'): corner(thatch, 284, -1, 'bRoofLI_1', 1)
if want('roofTO'): corner(turf, 291, 1, 'bRoofTO_1')
if want('roofTI'): corner(turf, 294, -1, 'bRoofTI_1')
def ridges(nm, vs):
    for v in range(vs):
        seed = 300 + v; r = np.random.RandomState(seed); X = np.linspace(-1, 1, 40); t = np.linspace(-1, 1, 17); x, w = np.meshgrid(X, t, indexing='ij'); rag = .05 * (noise(X * 8 + seed, 2) - .5) * 2 * edge(X); G = .62 + np.where(t[None] < 0, rag[:, None], rag[::-1][:, None] * -1); a = np.abs(w); sg = np.sign(w); d = a * G; n = .36 - .055 * a ** 2 + (.030 * (noise(x * 3.2 + seed, w * 2) - .5) + .013 * (noise(x * 14, w * 2 + seed) - .5)) * edge(x); bend = .12; dd = np.sqrt(d * d + bend * bend) - bend; Y = sg * (CA * dd + SA * n * ss(0, .30, d)); Z = CA * n - SA * dd + n * (1.358 - CA) * (1 - ss(0, .34, d)); P = np.stack([x, Y, Z + 0], 2); c = lerp(np.broadcast_to(hx('#c2a159'), P.shape), hx('#90743b'), ss(.35, .75, noise(x * 27 + seed, w * 2))[..., None] * .8) * (.92 + .14 * a)[..., None]; L = [facing(skin(P, c), (0, 0, 1))]
        for sd, e in ((-1, 0), (1, -1)): p = P[:, e]; xx, s = np.meshgrid(X, np.linspace(0, 1, 3), indexing='ij'); q = p[:, None] + (V(0, -sd * SA, -CA) * .13)[None, None] * s[..., None]; L.append(facing(skin(q, hx('#a98945') * ((.9 - .4 * s) * (.7 + .5 * noise(xx * 46, s * 3)))[..., None]), (0, sd * CA, -SA))); k = 40; xs = r.uniform(-.96, .96, k); pp = np.stack([np.interp(xs, X, p[:, i]) for i in range(3)], 1) - V(0, sd, 1) * 0 + V(0, -sd * SA, -CA) * r.uniform(.005, .09, k)[:, None]; dn = V(0, sd * CA, -SA); L.append(straws(pp - dn * .05, np.tile(dn, (k, 1)) + np.stack([r.normal(0, .08, k), 0 * xs, 0 * xs], 1), np.tile(V(0, sd * SA, CA), (k, 1)), .10, .014, seed + sd, ['#d3b56d', '#b89a55', '#9c7f43']))
        for sx in (-1, 1): m = len(t); q = np.stack([P[0 if sx < 0 else -1], P[0 if sx < 0 else -1] * V(1, .55, 1) - V(0, 0, .14)], 1); q[..., 0] = sx * .998; L.append(facing(skin(q, hx('#a08244') * (.6 + .6 * noise(np.arange(m) * 2.7, seed))[:, None, None]), (sx, 0, 0)))
        L += ran((-1, 0, -.03), (1, 0, -.03), .16, .15) + [tube([V(a, sd * .40, .10 if CA < .8 else .19) + 0 for a in np.linspace(-1, 1, 7)], [.014], 5, 8, hx(HAZEL[0]) * 1.1) for sd in (-1, 1)]
        for i in range(2 + v): a = -1 + (i + .5) * 2 / (2 + v); L += [log((a + sd * .035, -sd * .15, (.68 if CA < .8 else .62) + r.uniform(-.03, .05)), (a + sd * .035, sd * .56, (-.04 if CA < .8 else .12) - r.uniform(0, .05)), .034, .029, ['#8a6a46', '#7b5d3e'], None, 7, 4, .07, end=ENDW, knots=1) for sd in (-1, 1)] + [cord([(a - .06, -.05, .53), (a + .06, -.05, .50), (a + .06, .05, .53), (a - .06, .05, .50), (a - .06, -.05, .53)], .011)]
        out(nm + '_%d' % (v + 1), L, .034, .55, None)
def ridgehip(name, seed=305):
    """the end of a ridge where a hip begins: the thatch over the top goes on down round it, over the two hips and what lies between them, with its cut end and the rod that holds it. x out from the ridge's end, whose own arch it goes on from"""
    r = np.random.RandomState(seed); steep = CA < .8; T = np.linspace(-1, 1, 33); A_ = np.linspace(0, 1, 9); t, a = np.meshgrid(T, A_, indexing='ij'); th = t * math.pi / 2; c, s = np.cos(th), np.sin(th); k = (np.abs(c) ** 5 + np.abs(s) ** 5) ** -.2; free = ss(1, .84, np.abs(t))      # its outline is a square with round corners, as the roof under it
    rag = .05 * (noise(T * 7 + seed, 2) - .5) * 2 * free[:, 0]; d = a * (.62 + rag[:, None]); n = .36 - .055 * a ** 2 + (.030 * (noise(t * 5 + seed, a * 2) - .5) + .013 * (noise(t * 20, a * 2 + seed) - .5)) * free * ss(0, .3, a)
    bend = .12; dd = np.sqrt(d * d + bend * bend) - bend; Y = CA * dd + SA * n * ss(0, .30, d); Z = CA * n - SA * dd + n * (1.358 - CA) * (1 - ss(0, .34, d)); Z = Z + (.115 if steep else .085) * np.sin(2 * np.abs(th)) ** 2 * ss(.15, 1, a)      # over what swells along the hips
    P = np.stack([Y * k * c, Y * k * s, Z], 2); col = lerp(np.broadcast_to(hx('#c2a159'), P.shape), hx('#90743b'), ss(.35, .75, noise(t * 17 + seed, a * 2))[..., None] * .8) * (.92 + .14 * a)[..., None]; top = facing(skin(P, col), (0, 0, 1)); L = [top]; G = top.n.reshape(P.shape)
    e = P[:, -1]; h = np.linspace(0, 1, 3)[None, :, None]; down = np.stack([-SA * c[:, 0], -SA * s[:, 0], np.full(len(T), -CA)], 1); L.append(facing(skin(e[:, None] + down[:, None] * .13 * h, hx('#a98945') * (.9 - .4 * h) * (.7 + .5 * noise(t[:, :1] * 30, h[..., 0] * 3))[..., None]), (1, 0, -.3)))
    m = 44; z = r.uniform(-.95, .95, m); at = lambda X: np.stack([np.interp(z, T, X[:, i]) for i in range(3)], 1); g = at(P[:, -1] - P[:, -2]); g /= np.linalg.norm(g, axis=1, keepdims=True); L.append(straws(at(e) - g * .05 + at(down) * r.uniform(.005, .09, m)[:, None], g + r.normal(0, .05, (m, 3)), at(G[:, -1]), .10, .014, seed, ['#d3b56d', '#b89a55', '#9c7f43']))
    hoop = []
    for j in range(0, len(T), 2): i = np.interp(.40, Y[j], np.arange(9)); q, u = int(i), i % 1; p = P[j, q] * (1 - u) + P[j, q + 1] * u; hoop.append(p + G[j, q + 1] * .016 * free[j, 0] if 0 < j < len(T) - 1 else V(0, math.copysign(.40, T[j]), .10 if steep else .19))
    L.append(tube(hoop, [.014], 5, 30, hx('#825f3e') * 1.1)); out(name, L, .034, .55, None)
if want('ridgeO'): pitch(2, 2); ridgehip('piece.ridgeO.0'); pitch(1, 2); ridgehip('piece.ridgeLO.0')
if want('ridge'): pitch(2, 2); ridges('bRidge', 2)
if want('ridgeL'): pitch(1, 2); ridges('bRidgeL', 1)
# ---- the rest
if want('stair'):
    L = [timber((x, -1.24, -.10), (x, 1.20, WT - .10), .27, .075, (1, 0, 0), seg=14) for x in (-.455, .455)]
    for i in range(1, 12): z = i * WT / 11 - .035; y = -1.2 + (i - .45) * 2.4 / 11; L += [timber((-.47, y, z), (.47, y, z), .255, .062, (0, 0, 1), PINE, seg=5)] + [stud((s * .49, y, z - .045), (s, 0, 0), .018, .025, '#c9a878') for s in (-1, 1)]
    out('bStair_1', L, .035, ground=None)
def pole(a, b, r1, r2, c=['#8d7252', '#80664a', '#9a7f5c'], **q): return log(a, b, r1, r2, c, None, 8, None, .06, end=ENDW, **q)
if want('fence'):       # slanting split rails between pairs of poles, bound with withies: the roundpole fence of these parts
    for v in range(3):
        r = np.random.RandomState(400 + v); L = []
        for x in (-.60, .60): L += [pole((x + r.uniform(-.02, .02), s * .062, -.28), (x + r.uniform(-.04, .04), s * .055, 1.14 + r.uniform(-.06, .10)), .029, .022) for s in (-1, 1)]
        for i in range(5): z = .10 + i * .205; k = r.uniform(-.015, .015); L.append(timber((-1.06, .008 * (i % 2), z - .10 + k), (1.06, -.008 * (i % 2), z + .10 + k), .085, .050, (0, -1, 0), ['#a48661', '#967855', '#b0926b'], .020, seg=7, rough=2.0))
        for x in (-.60, .60):
            for z in (.30, .74): zz = z + .1 * x; L.append(cord([(x - .045, -.095, zz), (x + .045, -.095, zz + .03), (x + .04, .095, zz), (x - .045, .095, zz + .03), (x - .045, -.095, zz)], .012, '#8a6d45'))
        if v == 2: L.append(pole((.18, -.09, -.2), (.30, -.05, 1.02), .026, .020))
        out('bFence_%d' % (v + 1), L)
if want('wattle'):
    for v in range(3):
        r = np.random.RandomState(420 + v); L = []; d = 2 / 7
        for i in range(7): x = -1 + (i + .5) * d; L.append(pole((x, 0, -.25), (x + r.uniform(-.02, .02), r.uniform(-.015, .015), 1.12 + r.uniform(-.03, .13)), .026, .021))
        z = .045; j = 0
        while z < 1.04:
            h = r.uniform(.019, .026); X = np.linspace(-1.02, 1.02, 29); am = .034 * (1 if j % 2 else -1); L.append(tube([V(x, am * math.cos((x + 1) / d * math.pi - math.pi / 2), z + .006 * math.sin(x * 5 + j)) for x in X], [h, h * .85], 5, 28, lambda t, A, p, c=hx(['#8a6b46', '#7a5e3f', '#9c7c53', '#6d5539'][r.randint(4)]) * r.uniform(.9, 1.15): c * (.80 + .4 * noise(t * 30 + j, np.cos(A) * 2))[:, None])); z += h * 1.75; j += 1
        for _ in range(3): x = r.uniform(-.7, .7); q = r.uniform(.3, .9); L.append(tube([V(x, -.03, q), V(x + .05, -.09, q + .02), V(x + .12, -.12, q + .06)], [.010, .006], 4, 4, hx('#8a6b46')))
        out('bWattle_%d' % (v + 1), L, .022)
if want('rail'):
    for v in range(2):
        L = [timber((x, 0, -.02), (x, 0, .95), .105, .105, ch=.018) for x in (-.62, .62)] + ran((-1, 0, .965), (1, 0, .965), .085, .135, c=['#a57a48'], tip=.06) + ran((-1, 0, .10), (1, 0, .10), .075, .07, tip=.03) + pegs([(-.62, .90), (.62, .90)], -.053)
        if v == 0: L += [timber((-.57, -.014, .14), (.57, -.014, .92), .065, .035), timber((-.57, .018, .92), (.57, .018, .14), .065, .035)] + pegs([(0, .53)], -.032)
        else: L += [timber((x, 0, .12), (x, 0, .94), .05, .05, c=['#a57a48']) for x in (-.88, -.36, -.12, .12, .36, .88)] + knot((-.52, -.069, .965), (.52, -.069, .965), .075, (0, -1, 0), wave=.2)
        out('bRail_%d' % (v + 1), L, ground=None)
def stone(c, r, moss=0.0, sides=9, rows=6, sq=4.5): return cobble(c, r, None, ROCK, sides, rows, sq, moss=moss)
if want('found') or want('stoneW'): from logs import ashlar, rubble
if want('found'):
    for v in range(3):
        r = np.random.RandomState(440 + v); L = [board((-.84, 0, -.52), (.84, 0, -.52), 1.68, .84, (0, 0, 1), ['#332e2a'], None, 1, end='#332e2a')]
        for s in range(4):                 # each side takes one corner, so the corners are bonded
            m = rot(0, 0, s * math.pi / 2)
            for i, (a, b, c, d) in enumerate(rubble(-.985, .69, -1.02, -.005, 450 + v * 20 + s)):
                q = ashlar((0, 0, 0), ((b - a) / 2 * 1.03, .155, (d - c) / 2 * 1.03), 4500 + v * 400 + s * 60 + i, ROCK, 4 if (b - a) * (d - c) > .062 else 3, .5 if d > -.05 else 0, 3, back=(0, 1, 0) if d < -.05 else None); q.p = (q.p + V((a + b) / 2, -.835 + r.uniform(-.014, .014), (c + d) / 2)) @ m.T; q.normals(); L.append(q)
        for i, (a, b, c, d) in enumerate(rubble(-.70, .70, -.70, .70, 470 + v, .20, .07, .24)): L.append(ashlar(((a + b) / 2, (c + d) / 2, -.09), ((b - a) / 2 * 1.02, (d - c) / 2 * 1.02, .085), 7000 + v * 60 + i, ROCK, 3, .25, 3, back=(0, 0, -1)))
        q = join(L); q.p[:, 2] = np.where(q.p[:, 2] > -.045, -.045 + (q.p[:, 2] + .045) * .25, q.p[:, 2]); q.p[:, 2] = np.minimum(q.p[:, 2], -.022); q.normals(); out('bFound_%d' % (v + 1), q, .035, .8, None)
if want('stoneW'):
    for v in range(3):
        r = np.random.RandomState(480 + v); L = [board((-.97, 0, .34), (.97, 0, .34), .20, .72, (0, 0, 1), ['#332e2a'], None, 1, end='#332e2a')]
        for s in (-1, 1): L += [ashlar(((a + b) / 2, s * (.130 - .035 * (c + d) / 2), (c + d) / 2), ((b - a) / 2 * 1.03, .135, (d - c) / 2 * 1.03), 8000 + v * 200 + (s > 0) * 70 + i, ROCK, 4 if (b - a) * (d - c) > .055 else 3, .35, 3, back=(0, -s, 0) if -.8 < a and b < .8 else None) for i, (a, b, c, d) in enumerate(rubble(-1.0, 1.0, -.08, .80, 490 + v * 9 + s, .10))]
        L += [ashlar(((a + b) / 2, r.uniform(-.015, .015), .845 + r.uniform(-.008, .008)), ((b - a) / 2 * 1.02, .215 + r.uniform(-.02, .03), .068), 9000 + v * 20 + i, ROCK, 5, .6, 4) for i, (a, b) in enumerate(widths(-1.0, 1.0, 4 + v % 2, 530 + v, .35))]; out('bStoneW_%d' % (v + 1), L, .03, .8)
if want('torch'):
    L = [timber((0, 0, -.30), (0, 0, 1.34), .085, .085, ch=.020)] + band(V(0, 0, 1.02), (0, 0, 1), .085, (0, -1, 0)) + [timber((0, 0, .02), (s * .20 * c, s * .20 * d, -.05), .06, .05, (0, 0, 1)) for s in (-1, 1) for c, d in ((1, 0), (0, 1))]
    L += [tube([V(math.cos(a) * .045, math.sin(a) * .045, 1.24), V(math.cos(a) * .06, math.sin(a) * .06, 1.36), V(math.cos(a) * .125, math.sin(a) * .125, 1.46), V(math.cos(a) * .145, math.sin(a) * .145, 1.60), V(math.cos(a) * .175, math.sin(a) * .175, 1.66)], [.012, .011, .009], 5, 9, hx(IR) * 1.1) for a in np.arange(6) / 6 * 6.283] + [lathe([(q, z - .012), (q + .010, z - .010), (q + .010, z + .010), (q, z + .012)], 16, IR) for q, z in ((.044, 1.27), (.128, 1.48), (.146, 1.60))]
    r = np.random.RandomState(7); L += [log((math.cos(a) * .09, math.sin(a) * .09, 1.44), (-math.cos(a) * .05, -math.sin(a) * .05, 1.63), .030, .026, CH, None, 7, 3, .1, end='#4a3a2e') for a in (0, 1.3, 2.5, 3.8, 5.1)] + [ball((0, 0, 1.47), (.10, .10, .05), 3, hx('#2b2320'), 9, 5)]; out('bTorch_1', L, .018)
if want('seat'):
    for v in range(2): L = [timber((-.72, 0, .445), (.72, 0, .445), .33, .075, (0, 0, 1), PINE, .018, seg=8)] + [log((x * .50, y * .09, .43), (x * .60, y * .15, 0), .034, .028, OAK, None, 8, 3, .04, end=ENDW) for x in (-1, 1) for y in (-1, 1)] + [stud((x * .505, y * .094, .474), (0, 0, 1), .030, .0125, '#caa678') for x in (-1, 1) for y in (-1, 1)] + ([timber((-.52, 0, .20), (.52, 0, .20), .05, .04)] + [timber((s * .55, -.12, .20), (s * .55, .12, .20), .05, .04, seg=2) for s in (-1, 1)] if v else knot((-.6, -.166, .445), (.6, -.166, .445), .06, (0, -1, 0), wave=.2)); out('bSeat_%d' % (v + 1), L, .02)
if want('mallet'):     # a carpenter's: gripped at nought like the stone axe, its block across the top, a face toward +x; beech, its faces bruised, a wedge in the haft's head
    from logs import cells; nx, ns = 22, 28; X = np.concatenate([[-.108, -.1065], np.linspace(-.100, .100, nx), [.1065, .108]]); A = np.arange(ns) / ns * 6.2832; ca, sa = np.cos(A), np.sin(A); q = (np.abs(ca) ** 7 + np.abs(sa) ** 7) ** (-1 / 7); Y, Z = ca * q, sa * q; P, C = [], []
    for i, x in enumerate(X): d = abs(x) / .108; e = .955 if i in (0, len(X) - 1) else 1; bump = .05 * ss(.78, 1, d) * noise(ca * 3 + x * 9, sa * 3, 2) + .012 * (noise(Y * 9, Z * 9, x * 12) - .5); hy, hz = (.043 + .0035 * d ** 2) * e, (.050 + .0050 * d ** 2) * e; P.append(np.stack([np.full(ns, x), Y * hy * (1 + bump), .275 + Z * hz * (1 + bump)], 1)); g = noise(Y * 7 + 1, Z * 22, x * 3.2); r = np.abs(((Z * 5 + 1.2 * noise(Y * 1.5, x * 7) + .4 * Y) % 1) - .5) * 2; c = lerp(hx('#c9a26c'), hx('#a87d4b'), (ss(.55, .95, r) * .8)[:, None]) * (.80 + .36 * g)[:, None]; c = lerp(c, hx('#7d5c38'), (ss(.86, 1.0, d) * (.35 + .5 * noise(ca * 5, sa * 5, x * 40)))[:, None]); c = lerp(c, hx('#6b4c2d'), (ss(.80, .86, noise(Y * 3 + 7, Z * 8, x * 14)) * .5)[:, None]); C.append(c)
    from logs import face; b = loft(np.array(P), np.array(C), V(1, 0, 0), V(1, 0, 0), hx('#b48a58'), 3, caps=False); ends_ = []
    for ring, D in ((P[0], V(-1, 0, 0)), (P[-1], V(1, 0, 0))): f = face(ring, D, '#c19764', 3, 0, 8); p = f.p; f.c = np.clip(hx('#c49b68') * (.70 + .42 * (np.abs(((np.hypot(p[:, 1] * 24 + 2.1, (p[:, 2] - .275) * 24 - 1.4) * 1.6) % 1) - .5) * 2))[:, None] * (.80 + .36 * noise(p[:, 1] * 90, p[:, 2] * 90))[:, None], 0, 1); f.c[:ns] *= .62; ends_.append(f)
    h = tube([V(0, 0, -.15), V(.003, 0, -.10), V(.001, 0, .0), V(-.002, 0, .12), V(0, 0, .24), V(0, 0, .340)], [.0205, .0165, .0175, .0150, .0165, .0165], 12, 26, lambda q, A, p: lerp(hx('#a9824f'), hx('#7f5b38'), (ss(.4, .8, noise(np.cos(A) * 3, np.sin(A) * 3, q * 3)))[:, None]) * (.78 + .40 * noise(np.cos(A) * 7, np.sin(A) * 7, q * 7))[:, None] * (1 - .22 * ss(.60, .30, q))[:, None], lambda q, A: .06 * np.cos(2 * A), cap=True); w = timber((-.014, 0, .3395), (.014, 0, .3395), .0055, .010, (0, 0, 1), ['#4f3822'], .001, 9002, 1, 0)
    out('mallet', [b, *ends_, h, w, cord([V(math.cos(a) * .0185, math.sin(a) * .0185, -.118 + a * .0009) for a in np.linspace(0, 12.566, 25)], .0030, '#5b3d28')], .008, .5, None)
O.save()

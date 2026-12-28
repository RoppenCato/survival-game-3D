"""ONLY=cave_scree_1 blender -b --factory-startup -P tools/sculpt/cave_lies.py -- <work>/lies
What lies, grows and was left in the old cave (Robin, 2026-12-28: "needs more details to not make it look so empty and "stoney"). Then tools/world/cave_shapes.sh packs them.
  stone      cave_scree_1..3 (a slope of rubble, the wall behind it at +y), cave_slab_1..3 (one fallen block), cave_grit_1..2 (a scatter a stride wide)
  growing    cave_roots_1..3 (hanging, their hold at nought), cave_pale_1..2 (shoots that lean to the light, +x), cave_moss_1..2, cave_litter_1..2 (leaves and twigs blown in), cave_shelf_1 (fungi on dead wood)
  beasts     cave_ribs_1, cave_bones_1..2, cave_skull_1, cave_fur_1..2
  men        cave_drift_1..2 (wood the water left), cave_bucket_1, cave_fire_1, cave_pack_1, cave_stub_1 (a burnt-out torch), cave_rope_1 (a coil), cave_peg_1, cave_pot_1, cave_knife_1
  trolls     cave_snag_1 (a trunk snapped off and carried in), cave_heap_1 (great bones in a heap)
The colour's alpha is how much air moves it for what hangs, and how wet it is for all else. Laid by tools/world/cave_lay.js."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from logs import *
import bmesh
O = Out(sys.argv[sys.argv.index('--') + 1]); ONLY = os.environ.get('ONLY')
UP = V(0, 0, 1)


def want(n): return not ONLY or any(n.startswith(q) for q in ONLY.split(','))
def turned(R, tilt=.5): return rot(R.uniform(-tilt, tilt), R.uniform(-tilt, tilt), R.uniform(0, 6.283))
def rough(s, amt=.16, f=9.0, seed=0.0): s.c = np.clip(s.c * (1 + amt * 2 * (noise(s.p[:, 0] * f + seed, s.p[:, 1] * f, s.p[:, 2] * f) - .5))[:, None], 0, 1); return s


# ---------------------------------------------------------------- stone

STONE = ['#66656a', '#716d67', '#78705f', '#5d5c63', '#73665a', '#827b70']


def shard(R, size, c=None, n=11, flat=(.45, .85)):
    """an angular piece: the hull of a few points, its faces broken and not worn, each a little lighter or darker"""
    q = R.normal(size=(n, 3)); q /= np.linalg.norm(q, axis=1, keepdims=True)
    q = q * R.uniform(.72, 1.0, (n, 1)) * V(1, R.uniform(.6, .95), R.uniform(*flat)) * size
    bm = bmesh.new()
    for p in q: bm.verts.new(p)
    o = bmesh.ops.convex_hull(bm, input=bm.verts)
    bmesh.ops.delete(bm, geom=[v for v in o['geom_interior'] if isinstance(v, bmesh.types.BMVert)], context='VERTS')
    bmesh.ops.triangulate(bm, faces=bm.faces)
    bm.verts.index_update()
    s = Skin.of(np.array([v.co[:] for v in bm.verts]), [tuple(v.index for v in f.verts) for f in bm.faces])
    bm.free()
    s.paint(hx(c or STONE[R.randint(len(STONE))]) * R.uniform(.82, 1.12))
    s.facet(); s.normals()
    s.c = np.clip(s.c * (.80 + .26 * np.clip(s.n[:, 2:3], -1, 1) + .18 * R.rand(len(s.f)).repeat(3)[:, None]), 0, 1)
    return s


def scree(seed, wide=1.3, deep=1.25, high=.95, n=120, far=False):
    """what came off the wall and lies as it slid: the great ones at the foot, the small in between and above"""
    R = np.random.RandomState(seed); L = []
    lies = lambda x, t: high * np.clip(1 - t, 0, 1) ** 1.25 * (1 - .92 * np.clip(np.abs(x) / (wide * (.45 + .55 * t)), 0, 1) ** 2.2)
    # the heap itself, of gravel and earth, under and between the stones: from no side is there air beneath them
    nu, nt = (11, 8) if far else (37, 25); U, T = np.meshgrid(np.linspace(-1, 1, nu), np.linspace(-.06, 1.06, nt)); q = np.clip(T, 0, 1); X = U * wide * (.45 + .55 * q) * 1.06; Y = .30 - T * deep
    Z = lies(X, q) + .05 * (noise(X * 5 + seed, Y * 5) - .5) + .035 * (noise(X * 14, Y * 14 + seed) - .5) + .02; rand = (np.abs(U) > .999) | (T < -.059) | (T > 1.059); Z = np.where(rand, -.40, Z)
    i, k = np.meshgrid(np.arange(nt - 1), np.arange(nu - 1), indexing='ij'); a = (i * nu + k).ravel(); heap = Skin(np.stack([X, Y, Z], 2).reshape(-1, 3), np.concatenate([np.stack([a, a + nu, a + nu + 1], 1), np.stack([a, a + nu + 1, a + 1], 1)])); heap.normals()
    if heap.n[:, 2].mean() < 0: heap.f = heap.f[:, ::-1]; heap.normals()
    g = noise(heap.p[:, 0] * 16 + seed, heap.p[:, 1] * 16, heap.p[:, 2] * 16)[:, None]; heap.c = np.clip(lerp(hx('#4a4038'), hx('#75675a'), ss(.3, .7, g)) * (.8 + .3 * noise(heap.p[:, 0] * 40, heap.p[:, 1] * 40, heap.p[:, 2] * 40))[:, None], 0, 1); L.append(heap)
    for i in range(34 if far else n):
        t = R.rand() ** .8                          # 0 at the wall, 1 at the foot
        big = i < (10 if far else 16)
        size = R.uniform(.20, .40) * (.6 + .6 * t) if big else R.uniform(.05, .17)
        x = R.uniform(-1, 1) * wide * (.45 + .55 * t)
        z = lies(x, t)
        s = shard(R, size, n=12 if big else 8)
        s.move(turned(R, .7), (x, .30 - t * deep, z + size * .04)); s.normals(); L.append(s)
    s = join(L)
    # what is low is dusty with clay
    s.c = lerp(s.c, hx('#7a6248') * (.8 + .4 * noise(s.p[:, 0] * 9, s.p[:, 1] * 9, s.p[:, 2] * 9))[:, None], (ss(.16, .0, s.p[:, 2]) * .6)[:, None])
    return s if far else ao(s, .035, .55)


def slab(seed, r, far):
    """one block fallen out of the roof: a box with its corners broken away, every side flat right out to its edge, the edges a little knocked, split along its bed"""
    R = np.random.RandomState(seed); r = np.array(r)
    N = [q * k for q in np.eye(3) for k in (1, -1)]; K = [np.abs(q) @ r for q in N]
    N = [unit(q + R.normal(size=3) * .07) for q in N]                                  # no two sides quite square to each other
    for i in range(7): d = unit(R.normal(size=3)); N.append(d); K.append((np.abs(d) * r).sum() * R.uniform(.60, .82))
    N, K = np.array(N), np.array(K); P = []
    for i in range(len(N)):                                                           # its corners: where three sides meet and no other cuts them off
        for j in range(i):
            for k in range(j):
                M = N[[i, j, k]]
                if abs(np.linalg.det(M)) < .05: continue
                p = np.linalg.solve(M, K[[i, j, k]])
                if (N @ p < K + 1e-6).all(): P.append(p)
    bm = bmesh.new()
    for p in P: bm.verts.new(p)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.012); o = bmesh.ops.convex_hull(bm, input=bm.verts)
    bmesh.ops.delete(bm, geom=[v for v in o['geom_interior'] if isinstance(v, bmesh.types.BMVert)], context='VERTS')
    bmesh.ops.dissolve_limit(bm, angle_limit=.03, verts=bm.verts, edges=bm.edges)
    bmesh.ops.bevel(bm, geom=list(bm.edges) + list(bm.verts), offset=.022, segments=1 if far else 2, profile=.6, affect='EDGES', clamp_overlap=True)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    if not far:
        for _ in range(2): bmesh.ops.subdivide_edges(bm, edges=[e for e in bm.edges if e.calc_length() > .16], cuts=1); bmesh.ops.triangulate(bm, faces=bm.faces)
    bm.verts.index_update(); s = Skin.of(np.array([v.co[:] for v in bm.verts]), [tuple(v.index for v in f.verts) for f in bm.faces]); bm.free(); s.normals()
    n = s.n.copy(); x, y, z = s.p.T
    s.p = s.p + n * ((.030 * (noise(x * 2.2 + seed, y * 2.2, z * 2.2) - .5) + .016 * (noise(x * 7, y * 7, z * 7) - .5))[:, None]); s.normals(); m = n * .6 + s.n * .4; m /= np.linalg.norm(m, axis=1, keepdims=True)
    turn = np.asarray(rot(R.uniform(-.25, .25), R.uniform(-.25, .25), 0)); s.move(turn); s.n = m @ turn.T
    bed = noise(z * 6 + x * .9 + seed, 3.3); c = lerp(hx('#55555c'), hx('#837a6c'), ss(.30, .70, bed)[:, None])
    c = lerp(c, hx('#7d5a3e'), (ss(.60, .75, noise(x * 1.4 + seed, y * 1.4, z * 1.4)) * .6)[:, None]) * (.84 + .30 * noise(x * 6, y * 6, z * 6))[:, None]
    s.c = np.clip(c * (.84 + .22 * s.n[:, 2:3]), 0, 1); return s


def grit(seed, far, n=70, r=.75):
    R = np.random.RandomState(seed); L = []
    for i in range(n // 3 if far else n):
        a, d = R.uniform(0, 6.283), r * R.rand() ** .8; q = R.uniform(.010, .036) * (1.9 if R.rand() < .08 else 1)
        L.append(shard(R, q, n=7).move(turned(R, .3), (math.cos(a) * d, math.sin(a) * d, q * .25)))
    for s in L: s.normals()
    return join(L)


# ---------------------------------------------------------------- what grows

def roots(seed, far, n=7, long=1.5):
    """they came through the roof after water and found air: brown, crooked, with fine hair at their ends"""
    R = np.random.RandomState(seed); L = []
    bark_ = lambda t, a, p: lerp(hx('#46331f'), hx('#8a6b48'), ss(.3, .75, noise(p[:, 0] * 30 + seed, p[:, 1] * 30, p[:, 2] * 9))[:, None]) * lerp(1.0, .85, t)[:, None]
    for i in range(n):
        x, y = R.uniform(-.55, .55), R.uniform(-.22, .22); l = long * R.uniform(.35, 1.1); r = R.uniform(.010, .030)
        P = [V(x * 1.25, y * 1.25, .22)]; w = R.uniform(0, 6.28)
        for k in range(1, 7): P.append(V(x + .10 * math.sin(w + k * 1.4) * k / 4 + R.uniform(-.03, .03), y + .08 * math.cos(w + k * 1.7) * k / 4 + R.uniform(-.03, .03), .1 - l * k / 6))
        L.append((tube(P, [r, r * .8, r * .55, .002], 4 if far else 6, 8 if far else 18, bark_), .1 - l * 1.0))
        for j in range(2 if far else 9):
            u = R.uniform(.25, .98); b = spline(np.array(P), u); d = unit(V(R.normal(), R.normal(), -1.1)); m = l * R.uniform(.10, .34)
            L.append((tube([b, b + d * m * .5 + V(R.uniform(-.03, .03), R.uniform(-.03, .03), 0), b + V(d[0] * .6, d[1] * .6, d[2] * 1.2) * m], [r * .30, r * .18, .0007], 3, 4, hx('#8f7350') * R.uniform(.8, 1.15)), 0))
    for s, _ in L: s.w[:] = np.clip(-s.p[:, 2] / long, 0, 1) ** 1.6 * .9
    return join([s for s, _ in L])


def pale(seed, far, n=22):
    """shoots of seeds that fell in: long, white and thin, all of them leaning to where the light is, a pair of small yellow-green leaves on each"""
    R = np.random.RandomState(seed); L = []; P, D, N, W, Q, C = [], [], [], [], [], []
    for i in range(n // 2 if far else n):
        a, d = R.uniform(0, 6.283), .30 * R.rand() ** .6; b = V(math.cos(a) * d, math.sin(a) * d, -.02); h = R.uniform(.05, .14); k = R.uniform(.5, 1.0)
        T = [b, b + V(.010 * k, 0, h * .5), b + V(.035 * k, R.uniform(-.01, .01), h * .88), b + V(.065 * k, R.uniform(-.015, .015), h)]
        L.append(tube(T, [.0042, .0032, .0022], 4, 4 if far else 7, hx('#d9d3b4') * R.uniform(.86, 1.05)))
        for sd in (-1, 1): P.append(T[-1]); D.append(V(.35, sd * .9, .10)); N.append(V(.4, 0, 1)); W.append(R.uniform(.026, .040)); Q.append(R.uniform(.040, .070)); C.append(lerp(hx('#c9cf86'), hx('#9db45a'), R.rand()))
    s = cards(np.array(P), np.array(D), np.array(N), np.array(W), np.array(Q), np.array(C), .5); b = Skin(s.p.copy(), s.f[:, ::-1].copy()); b.c, b.w, b.n = s.c * .85, s.w, s.n
    for q in L: q.w[:] = .15
    return join(L + [s, b])


def moss(seed, far):
    """a low cushion of it, all short shoots standing close: dark between, light at their tips, thinning out at the edge"""
    R = np.random.RandomState(seed); n = 100 if far else 640; a, d = R.uniform(0, 6.283, n), R.rand(n) ** .54; edge = .30 * (1 + .30 * np.sin(a * 2 + seed) + .18 * np.sin(a * 5 + seed * 2)); r = edge * d
    lump = .055 * noise(np.cos(a) * r * 9 + seed, np.sin(a) * r * 9) * (1 - d ** 3); P = np.stack([np.cos(a) * r, np.sin(a) * r, lump + .002], 1)
    D = np.stack([np.cos(a) * d * .3 + R.normal(size=n) * .6, np.sin(a) * d * .3 + R.normal(size=n) * .6, np.ones(n)], 1); N = np.stack([np.cos(a) * .4, np.sin(a) * .4, np.ones(n)], 1); k = (2.1 if far else 1.0)
    C = lerp(hx('#3c5220'), hx('#8c9c3c'), np.clip(.15 + 12 * lump + .35 * R.rand(n), 0, 1)[:, None]); s = cards(P, D, N, R.uniform(.010, .017, n) * k, R.uniform(.022, .042, n) * (1.2 if far else 1), C, .15, .4)
    # under them a low crumbling mat of the same green, its edge torn, so that no side of it is straight
    t = np.linspace(0, 2 * math.pi, 40, endpoint=False); e = .30 * (1 + .30 * np.sin(t * 2 + seed) + .18 * np.sin(t * 5 + seed * 2)) * .64; tear = 1 + .30 * (R.rand(40) - .5); L = [(0, 0, .012)]; col = [hx('#36471b')]
    for k, z in ((.5, .009), (.8, .002), (1.0, -.012)): w = e * k * (tear if k == 1 else 1 + .1 * (R.rand(40) - .5)); L += list(np.stack([np.cos(t) * w, np.sin(t) * w, np.full(40, z) + .008 * noise(np.cos(t) * w * 14 + seed, np.sin(t) * w * 14)], 1)); col += [hx('#36471b') * (.80 + .40 * q) for q in R.rand(40)]
    F_ = [(0, i + 1, (i + 1) % 40 + 1) for i in range(40)] + [f for j in range(2) for i in range(40) for f in ((1 + j * 40 + i, 41 + j * 40 + i, 41 + j * 40 + (i + 1) % 40), (1 + j * 40 + i, 41 + j * 40 + (i + 1) % 40, 1 + j * 40 + (i + 1) % 40))]
    g = Skin.of(np.array(L), F_); g.c = np.array(col); g.normals()
    s = join([s, _back(s), g]); s.n = lerp(s.n, UP, .6); s.w[:] = 0; return s


def litter(seed, far):
    """leaves of birch and oak, needles and twigs, blown in or washed down, flat and brown"""
    R = np.random.RandomState(seed); n = 50 if far else 190; a, d = R.uniform(0, 6.283, n), .85 * R.rand(n) ** .65
    P = np.stack([np.cos(a) * d, np.sin(a) * d, .012 + .02 * R.rand(n)], 1); D = np.stack([R.normal(size=n), R.normal(size=n), R.uniform(-.15, .35, n)], 1); N = np.stack([R.normal(size=n) * .35, R.normal(size=n) * .35, np.ones(n)], 1)
    C = np.array([hx(c) for c in ('#6b4a2c', '#7d5a35', '#523a25', '#8c6d38', '#5e4231', '#463426')])[R.randint(6, size=n)] * R.uniform(.75, 1.1, (n, 1))
    m = n // 2; s = [lobed(P[:m], D[:m], N[:m], R.uniform(.032, .055, m), R.uniform(.055, .090, m), C[:m], 0, .5), cards(P[m:], D[m:], N[m:], R.uniform(.022, .038, n - m), R.uniform(.035, .060, n - m), C[m:], 0, .4)]
    L = [q for t in s for q in (t, _back(t))]
    for i in range(3 if far else 11):
        a = R.uniform(0, 6.283); p = V(math.cos(a), math.sin(a), 0) * R.uniform(0, .7) + UP * .012; e = R.uniform(0, 6.283); l = R.uniform(.10, .34); q = V(math.cos(e), math.sin(e), .06)
        L.append(tube([p, p + q * l * .5 + V(.02, -.01, .01), p + q * l], [.006, .005, .002], 4, 4, hx('#5b4431') * R.uniform(.8, 1.2)))
    for q in L: q.w[:] = 0
    return join(L)


def _back(s): b = Skin(s.p - s.n * .001, s.f[:, ::-1].copy()); b.c, b.w, b.n = s.c * .8, s.w, -s.n; return b


# ---------------------------------------------------------------- what beasts left

OLD, STAIN = hx('#b8a988'), hx('#7a6347')


def bony(s, seed, stain=.7):
    """yellowed, brown where it lay in the earth, gnawed and split in places"""
    k = noise(s.p[:, 0] * 5 + seed, s.p[:, 1] * 5, s.p[:, 2] * 5); g = noise(s.p[:, 0] * 45, s.p[:, 1] * 45, s.p[:, 2] * 45)
    s.c = np.clip(lerp(OLD, STAIN, (ss(.42, .72, k) * stain)[:, None]) * (.74 + .42 * g)[:, None], 0, 1); s.w[:] = 0; return s


def long_bone(a, b, r, seed, broke=False, sides=8):
    """a shaft with two knuckles at each end, or one end bitten off"""
    a, b = V(*a), V(*b); D = unit(b - a); S = unit(np.cross(D, UP + V(.1, .05, 0))); m = (a + b) / 2 + S * np.linalg.norm(b - a) * .04
    L = [tube([a, m, b], [r * 1.15, r * .8, r * .78, r * .8, r * (.7 if broke else 1.2)], sides, 10)]
    for e, on in ((a, True), (b, not broke)):
        if on: L += [ball(e + S * k * r * .85, (r * 1.45, r * 1.45, r * 1.25), seed, (1, 1, 1), sides, 6, .12, 0) for k in (-1, 1)]
    return [bony(q, seed) for q in L]


def ribs(far):
    """the half of a deer's cage and its back, still hanging together, tipped on its side; the far ribs are bitten short"""
    L = []; n = 10
    for i in range(n):
        t = i / (n - 1); x = -.42 + .84 * t; b = V(x, .02 * math.sin(i), .055 + .035 * math.sin(t * 3)); L.append(bony(ball(b, (.036, .032, .034), i, (1, 1, 1), 7, 5, .2, 0), i)); L.append(bony(tube([b, b + V(-.01, .055, .045)], [.012, .005], 5, 3), i))
        if 0 < i < n - 1:
            l = .34 * math.sin(.55 + t * 2.0); k = (1.0, .45, 1.0, .85, .35, 1.0, .7, 1.0)[i - 1]
            P = [b + V(l * .10 * u, -l * 1.10 * math.sin(u * 1.9) , l * .95 * (1 - math.cos(u * 1.9)) * .62 + .01) for u in np.linspace(0, k, 6)]; L.append(bony(tube(P, [.010, .011, .010, .006], 5, 5 if far else 10), i + 3))
            if i % 2: Q = [b + V(-l * .08 * u, l * .75 * math.sin(u * 1.5), -.03 + .10 * u) for u in np.linspace(0, .7, 5)]; L.append(bony(tube(Q, [.010, .010, .004], 5, 4 if far else 8), i + 5))
    return ao(join(L), .02, .5)


def bones(seed, far, n=9):
    """leg bones and pieces of them, dragged about; some split for the marrow"""
    R = np.random.RandomState(seed); L = []
    for i in range(n):
        a, d, e = R.uniform(0, 6.283), .48 * R.rand() ** .6, R.uniform(0, 6.283); l = R.uniform(.12, .30); r = l * R.uniform(.045, .062) + .003; c = V(math.cos(a) * d, math.sin(a) * d, r * 1.1); h = V(math.cos(e), math.sin(e), R.uniform(-.03, .12)) * l / 2; L += long_bone(c - h, c + h, r, seed + i, R.rand() < .45, 5 if far else 8)
    for i in range(5):       # loose joints of the back
        a, d = R.uniform(0, 6.283), .55 * R.rand() ** .5; L.append(bony(ball((math.cos(a) * d, math.sin(a) * d, .02), (.028, .022, .022), seed + i, (1, 1, 1), 6, 5, .3, 0), i))
    # half a jaw with its teeth
    P = [V(.30, -.30, .02), V(.38, -.20, .025), V(.44, -.06, .03), V(.43, .02, .10)]; L.append(bony(tube(P, [.008, .016, .020, .012], 6, 9), seed))
    for u in np.linspace(.2, .72, 7): p = spline(np.array(P), u); L.append(ball(p + V(0, 0, .024), (.007, .009, .012), 2, hx('#cfc3a2'), 5, 4, .1, 0))
    return join(L)


def skull(far):
    """a stag's, one antler still on it and gnawed short, the other broken at the crown"""
    f = Field((-.12, -.32, -.02), (.12, .14, .24), .011 if far else .0062)
    f.ell((0, .02, .11), (.062, .080, .058)); f.limb((0, -.02, .10), (0, -.26, .050), .050, .021, .05); f.limb((0, -.10, .105), (0, -.24, .075), .030, .014, .03)
    for s in (-1, 1): f.ell((s * .052, -.045, .108), (.030, .034, .026), .015); f.ell((s * .058, -.052, .108), (.020, .024, .021), .006, None, True); f.limb((s * .030, -.10, .055), (s * .018, -.23, .036), .014, .008, .02); f.limb((s * .034, .02, .150), (s * .046, .03, .185), .018, .016, .015)
    f.limb((0, -.21, .088), (0, -.28, .075), .011, .010, .006, cut=True); f.ell((0, .085, .085), (.020, .022, .020), .008, None, True)
    s = bony(f.mesh(700 if far else 4200), 4, .55); s.normals(); s.shade(f, .03, (.36, .30, .28), .05); L = [s]
    horn = lambda t, a, p: lerp(hx('#5a4431'), hx('#a48c68'), ss(.3, .7, noise(p[:, 0] * 50, p[:, 1] * 50, p[:, 2] * 16) + .25 * t)[:, None])
    B = [V(.045, .03, .18), V(.13, .09, .27), V(.21, .10, .40), V(.24, .04, .52)]; L.append(tube(B, [.018, .015, .013, .010], 5 if far else 8, 12, horn, cap=True))
    for u, d, l in ((.10, V(.25, -.9, .35), .15), (.45, V(.35, -.75, .40), .11), (.80, V(-.1, -.6, .7), .07)): b = spline(np.array(B), u); L.append(tube([b, b + d * l * .6, b + d * l + V(0, 0, l * .35)], [.012, .009, .002], 5 if far else 7, 7, horn))
    L.append(tube([V(-.045, .03, .18), V(-.09, .06, .235), V(-.11, .085, .27)], [.018, .015, .013], 5 if far else 8, 5, horn, cap=True))
    s = join(L); s.w[:] = 0; s.move(rot(-.10, .16, 0), (0, 0, -.012)); s.normals(); return s


def fur(seed, far, n=90):
    """what a wolf left when it lay or squeezed by"""
    R = np.random.RandomState(seed); n = n // 3 if far else n; a, d = R.uniform(0, 6.283, n), .15 * R.rand(n) ** .6
    P = np.stack([np.cos(a) * d * 1.4, np.sin(a) * d, .006 + .035 * R.rand(n) * (1 - d / .16)], 1); e = R.uniform(0, 6.283, n) * .35 + 1.0
    D = np.stack([np.cos(e), np.sin(e), R.uniform(-.12, .12, n)], 1); N = np.stack([R.normal(size=n) * .5, R.normal(size=n) * .5, np.ones(n)], 1)
    C = np.array([hx(c) for c in ('#4b4540', '#7d7266', '#2f2b29', '#a1937e')])[R.randint(4, size=n)]
    s = cards(P, D, N, R.uniform(.005, .009, n), R.uniform(.05, .12, n), C, .35, .3); b = _back(s); s = join([s, b]); s.w[:] = 0; return s


# ---------------------------------------------------------------- what men left, and water

def drift(seed, far, n=15, long=1.2):
    """wood the high water left where it could go no further: grey, barkless, jammed crosswise, with grass and mud caught in it"""
    R = np.random.RandomState(seed); L = []
    for i in range(n):
        big = i < 3; r = R.uniform(.045, .085) if big else R.uniform(.012, .034); l = long * R.uniform(.8, 1.35) if big else long * R.uniform(.3, .95); e = R.uniform(-.55, .55) + (math.pi if R.rand() < .5 else 0); c = V(R.uniform(-.3, .3), R.uniform(-.34, .34), r + (.0 if big else R.uniform(.04, .30))); d = V(math.cos(e), math.sin(e), R.uniform(-.16, .20)) * l / 2; m = c + V(0, R.uniform(-.05, .05), R.uniform(-.02, .05))
        w = lambda t, a, p, s=seed + i: lerp(hx('#5f564b'), hx('#a59a86'), ss(.25, .75, noise(np.cos(a) * 4 + s, np.sin(a) * 4, t * 2.2) * .6 + noise(np.cos(a) * 11 + s, np.sin(a) * 11, t * 6) * .4)[:, None]) * (.72 + .36 * noise(t * 25, a * 3))[:, None]
        L.append(tube([c - d, m, c + d], [r, r * 1.05, r * .85, r * R.uniform(.3, .8)], 5 if far else 10, 6 if far else 16, w, lambda t, a, s=seed + i: .16 * (noise(np.cos(a) * 2 + s, np.sin(a) * 2, t * 7) - .5), cap=True))
        if big and not far:
            for j in range(2): b = c + d * R.uniform(-.8, .8); q = unit(V(R.normal(), R.normal(), .8)); k = R.uniform(.08, .22); L.append(tube([b, b + q * k * .6, b + q * k], [r * .42, r * .32, r * .10], 7, 5, w))
    m = 20 if far else 90; P = np.stack([R.uniform(-.55, .55, m), R.uniform(-.38, .38, m), R.uniform(.02, .26, m)], 1); L.append(straws(P, np.stack([R.normal(size=m), R.normal(size=m) * .5, R.uniform(-.7, .1, m)], 1), np.tile(UP, (m, 1)), np.full(m, .20), .010, seed, ['#8b7a55', '#6f6046', '#9b8c68']))
    return ao(join(L), .04, .5)


def bucket(far):
    """stave-built, on its side, one stave gone and one sprung, the withy hoop slipped"""
    L = []; n = 13; r0, r1, h = .125, .160, .27
    for i in range(n):
        a = i / n * 2 * math.pi
        if i == 9: continue
        o = .035 if i == 8 else 0; d = V(math.cos(a), math.sin(a), 0); L.append(board(d * r0, d * (r1 + o) + UP * h * (.80 if i == 3 else 1), .070, .013, d, ['#7d6a52', '#6c5a45', '#8c7a60', '#5e4f3e'], 40 + i, 2 if far else 4, rag=.012 if i in (3, 8) else .0, crack=1, dirt=0))
    L.append(disc((0, 0, .022), UP, r0 * .97, 3, '#6a5842', 14)); q = disc((0, 0, .012), -UP, r0 * .97, 4, '#5a4a38', 14); L.append(q)
    for z, r in ((.055, .143), (.185, .163)):
        P = [V(math.cos(a) * r, math.sin(a) * r, z + .010 * math.sin(a * 2 + z * 9)) for a in np.linspace(.2, 6.1, 9 if far else 22)]; L.append(cord(P, .0085, '#6b4c31', sides=5))
    s = join(L); s.move(rot(0, math.pi / 2 + .16, .5), (-.12, 0, .135)); s.normals(); s.w[:] = 0; return ao(s, .02, .5)


def fire(far):
    """a small fire that went out long ago: a few stones, ash fallen flat, the ends of the sticks still pointing in"""
    R = np.random.RandomState(9); L = []
    for i in range(8):
        a = i / 8 * 6.283 + R.uniform(-.2, .2)
        if i == 5: continue
        s = shard(R, R.uniform(.075, .12), n=12, flat=(.6, .9)); s.move(turned(R, .4), (math.cos(a) * .33, math.sin(a) * .33, .035)); s.normals(); s.c = lerp(s.c, hx('#1d1a19'), (ss(.36, .22, np.hypot(s.p[:, 0], s.p[:, 1])) * .85)[:, None]); L.append(s)
    A = np.linspace(0, 6.283, 28, endpoint=False); rr = np.linspace(0, .34, 9); P = np.array([[V(math.cos(a) * r * (1 + .12 * math.sin(a * 3)), math.sin(a) * r, .026 * (1 - (r / .34) ** 2) + .010 * (noise(r * 30, a * 4) - .5) - .004) for a in A] for r in rr[::-1]]); x = P[..., 0]; y = P[..., 1]
    c = lerp(hx('#2a2623'), hx('#9b948a'), ss(.35, .65, noise(x * 16, y * 16))[..., None]); m, n = P.shape[:2]; i, k = np.meshgrid(np.arange(m - 1), np.arange(n), indexing='ij'); a, b = (i * n + k).ravel(), (i * n + (k + 1) % n).ravel(); s = Skin(P.reshape(-1, 3), np.concatenate([np.stack([a, b, b + n], 1), np.stack([a, b + n, a + n], 1)])); s.c = c.reshape(-1, 3); s.normals()
    if s.n[:, 2].mean() < 0: s.f = s.f[:, ::-1]; s.normals()
    L.append(s)
    for i in range(6): a = i * 1.1 + .3; d = V(math.cos(a), math.sin(a), 0); L.append(tube([d * .13 + UP * .035, d * .30 + UP * .045, d * R.uniform(.38, .52) + UP * .04], [.007, .016, .019, .017], 5 if far else 8, 8, lambda t, a, p: lerp(hx('#1c1917'), hx('#6b523a'), ss(.45, .72, t + .3 * (noise(p[:, 0] * 40, p[:, 1] * 40, p[:, 2] * 40) - .5))[:, None]), cap=True))
    s = join(L); s.w[:] = 0; return s


def pack(far):
    """Hogni's: a leather bag slumped together, its flap open, a rolled blanket tied on it, a wooden bowl beside"""
    f = Field((-.36, -.30, -.04), (.36, .30, .40), .022 if far else .012); f.ell((0, 0, .12), (.20, .13, .145)); f.ell((.02, -.03, .06), (.24, .16, .085), .06); f.push(lambda X, Y, Z: .022 * (noise(X * 9, Y * 9, Z * 5) - .5) + .014 * np.sin(X * 26 + 4 * noise(X * 5, Y * 5, Z * 5)) * ss(.05, .2, Z))
    s = f.mesh(600 if far else 4200); s.normals(); s.c = np.clip(lerp(hx('#4a3323'), hx('#7a5736'), ss(.3, .7, noise(s.p[:, 0] * 8, s.p[:, 1] * 8, s.p[:, 2] * 8))[:, None]) * (.75 + .35 * noise(s.p[:, 0] * 40, s.p[:, 1] * 40, s.p[:, 2] * 40))[:, None], 0, 1); s.shade(f, .05); L = [s]
    u, v = np.meshgrid(np.linspace(-1, 1, 12), np.linspace(0, 1, 9)); P = np.stack([u * .17, .02 - .20 * np.sin(v * 1.9), .255 + .035 * np.sin(v * 3.1) - .15 * v ** 2 + .008 * np.sin(u * 7)], 2); L.append(sheet(P, np.tile(hx('#5d412b'), P.shape[:2] + (1,)) * (.8 + .3 * noise(u * 5, v * 5))[..., None], .010))
    A, X = np.meshgrid(np.linspace(0, 6.283, 9 if far else 18, endpoint=False), np.linspace(-.27, .27, 8 if far else 18)); r = .075 * (1 + .12 * (noise(X * 9, np.cos(A) * 2, np.sin(A) * 2) - .5) - .28 * np.exp(-((np.abs(X) - .13) / .018) ** 2)); P = np.stack([X, .15 + np.cos(A) * r, .08 + np.sin(A) * r], 2); C = lerp(hx('#6a6358'), hx('#8b8272'), ss(.3, .7, noise(X * 14, A * 3))[..., None]) * np.where((np.abs(np.abs(X) - .22) < .02)[..., None], .55, 1.0)
    s = loft(P, C, V(1, 0, 0), V(1, 0, 0), hx('#6f675a'), 3); L.append(s)
    for x in (-.13, .13): L.append(cord([V(x, .15 + math.cos(a) * .064, .08 + math.sin(a) * .064) for a in np.linspace(0, 6.283, 12)], .006, '#8b7046'))
    s = lathe([(.02, .012), (.055, .010), (.085, .035), (.098, .062), (.090, .062), (.076, .038), (.045, .020), (.001, .018)], 12 if far else 26, '#8a6a47'); s.move(rot(.35, 0, 0), (-.34, -.14, .012)); s.normals(); L.append(grain(s, .2, 22))
    s = join(L); s.w[:] = 0; return ao(s, .025, .45)


def stub(far):
    """a torch burnt down to nothing"""
    L = [tube([V(0, 0, 0), V(.10, .012, .012), V(.24, .0, .018), V(.38, .010, .022)], [.013, .015, .015, .014], 6 if far else 9, 12, lambda t, a, p: lerp(hx('#7a5f43'), hx('#1a1716'), ss(.52, .80, t + .16 * (noise(p[:, 0] * 50, p[:, 1] * 80, p[:, 2] * 80) - .5))[:, None]), cap=True)]
    L.append(ball((.39, .010, .024), (.050, .026, .024), 5, hx('#1b1817'), 8 if far else 14, 6 if far else 10, .5, 0)); s = join(L); s.w[:] = 0; return s


def rope(far):
    """a coil, old and grey, one end run out and frayed"""
    P = []; R = np.random.RandomState(4)
    for i in range(30 if far else 90): t = i / (30 if far else 90); a = t * 6.283 * 4.6; r = .155 + .020 * math.sin(a * 2.3) + .012 * R.uniform(-1, 1); P.append(V(math.cos(a) * r * 1.1, math.sin(a) * r, .014 + .068 * t + .006 * math.sin(a * 3)))
    e = P[-1]; P += [e + V(.10, .05, -.03), V(.42, .10, .013), V(.62, -.02, .012), V(.80, .03, .012)]; Q = np.array(P); n = 90 if far else 420; T = np.linspace(0, 1, n); q = np.array([spline(Q, u) for u in T]); D = np.gradient(q, axis=0); D /= np.linalg.norm(D, axis=1, keepdims=True) + 1e-9; S = np.cross(D, UP); S /= np.linalg.norm(S, axis=1, keepdims=True) + 1e-9; W = np.cross(S, D); k = 4 if far else 7; A = np.arange(k) / k * 6.283; tw = np.arange(n)[:, None] * .9 + A[None] * 1
    rr = .0135 * (1 + .16 * np.sin(np.arange(n)[:, None] * .9 * 1 + A[None] * 3)); G = q[:, None] + (S[:, None] * np.cos(A)[None, :, None] + W[:, None] * np.sin(A)[None, :, None]) * rr[..., None]; C = lerp(hx('#5b4d38'), hx('#9c8a66'), ss(-.4, .8, np.sin(np.arange(n)[:, None] * .9 + A[None] * 3))[..., None]) * (.8 + .3 * noise(np.arange(n)[:, None] * .1, A[None]))[..., None]
    i, j = np.meshgrid(np.arange(n - 1), np.arange(k), indexing='ij'); a, b = (i * k + j).ravel(), (i * k + (j + 1) % k).ravel(); s = Skin(G.reshape(-1, 3), np.concatenate([np.stack([a, b, b + k], 1), np.stack([a, b + k, a + k], 1)])); s.c = np.clip(C.reshape(-1, 3), 0, 1); s.normals()
    if ((s.p - q[np.arange(n).repeat(k)]) * s.n).sum() < 0: s.f = s.f[:, ::-1]; s.normals()
    m = 16; e = Q[-1]; L = [s, straws(np.tile(e, (m, 1)), np.stack([np.ones(m), R.normal(size=m) * .5, R.uniform(-.05, .3, m)], 1), np.tile(UP, (m, 1)), np.full(m, .09), .004, 3, ['#9c8a66', '#7f6f50'])]; s = join(L); s.w[:] = 0; return s


def peg(far):
    """driven in aslant, split at its head by the blows, an end of rope still knotted round it"""
    L = [log((.0, 0, -.25), (.13, 0, .42), .036, .040, c='#6a563f', seed=5, sides=7 if far else 11, seg=5, knots=1, peel=.5)]
    for k in range(3): L.append(cord([V(.045 + .055 * math.cos(a) + .012 * k, .055 * math.sin(a), .13 + .026 * k + .008 * math.sin(a)) for a in np.linspace(0, 6.283, 9 if far else 14)], .011, '#8a7751'))
    L.append(cord([V(.09, .05, .17), V(.16, .10, .06), V(.26, .13, .014), V(.40, .10, .012), V(.48, .16, .011)], .011, '#8a7751')); s = join(L); s.w[:] = 0; return s


def pot(far):
    """of people long before: round-bottomed, thick, a row of slanting strokes under its rim, half of it in pieces"""
    R = np.random.RandomState(6); sides = 22 if far else 64; prof = [(.001, .0), (.05, .004), (.095, .035), (.120, .085), (.118, .135), (.104, .170), (.112, .195), (.102, .197), (.093, .170), (.107, .132), (.108, .086), (.084, .043), (.044, .016), (.001, .013)]
    def cl(a, z, i): k = noise(np.cos(a) * 5, np.sin(a) * 5, z * 30); c = lerp(hx('#5f4433'), hx('#a5764f'), ss(.25, .75, k)[:, None]); m = ((z > .145) & (z < .180) & (np.sin(a * 26 + (z - .16) * 160) > .35)); return np.where(m[:, None], c * .55, c) * (.85 + .25 * noise(np.cos(a) * 20, np.sin(a) * 20, z * 90))[:, None]
    T = np.linspace(0, 1, 40 if not far else 14); prof = np.array([np.interp(T, np.linspace(0, 1, len(prof)), np.array(prof)[:, k]) for k in (0, 1)]).T; s = lathe(prof, sides, cl); brk = lambda p: .115 + .075 * np.sin(np.arctan2(p[:, 1], p[:, 0]) * 1.0 + .6) + .030 * np.abs(((np.arctan2(p[:, 1], p[:, 0]) * .8) % 1) - .5); body = trim(s, lambda p: p[:, 2] < brk(p)); body.move(rot(.30, .22, 0), (0, 0, .004)); body.normals(); L = [body]
    for i in range(6):
        a0, w, z0, h = R.uniform(0, 6.283), R.uniform(.22, .42), R.uniform(.07, .13), R.uniform(.05, .085); q = trim(s, lambda p: (np.abs(np.angle(np.exp(1j * (np.arctan2(p[:, 1], p[:, 0]) - a0)))) + .25 * np.abs(p[:, 2] - z0 - h / 2) / .1 < w) & (p[:, 2] > z0) & (p[:, 2] < z0 + h))
        if len(q.p) < 6: continue
        q.p = q.p - q.p.mean(0); q.p = q.p @ rot(0, 0, -a0).T; q.p = q.p @ rot(0, math.pi / 2 + (math.pi if i % 2 else 0), R.uniform(0, 6.283)).T; d = R.uniform(.17, .34); e = R.uniform(0, 6.283); q.p += V(math.cos(e) * d, math.sin(e) * d, .018 - q.p[:, 2].min() * .2); q.normals(); L.append(q)
    s = join(L); s.w[:] = 0; b = Skin(s.p, s.f[:, ::-1].copy()); b.c, b.w, b.n = s.c * .7, s.w, -s.n; return join([s, b])


def knife(far):
    """a blade eaten by rust, its haft gone but for a stump"""
    n = 10 if far else 26; t = np.linspace(0, 1, n); w = .020 * (1 - ss(.72, 1.0, t) * .96) * (1 + .20 * (noise(t * 14, 3.3) - .5)); P, C = np.zeros((n, 6, 3)), np.zeros((n, 6, 3))
    for i, u in enumerate(t): x = u * .20; e = .0015 + .0025 * (1 - u); P[i] = np.array([(x, -w[i], 0), (x, -w[i] * .2, e), (x, w[i] * .9, e), (x, w[i], 0), (x, w[i] * .9, -e), (x, -w[i] * .2, -e)]); C[i] = lerp(hx('#4a2c1c'), hx('#9a5a2e'), noise(np.arange(6) * 1.7, u * 9)[:, None])
    L = [loft(P, C, V(1, 0, 0), V(1, 0, 0), hx('#5a3420'), 1, rng_=((.4, 1.0),)), log((-.085, .002, 0), (.012, 0, 0), .011, .012, c='#5a4632', seed=8, sides=8, seg=3), tube([V(-.01, 0, 0), V(-.115, .004, 0)], [.004, .002], 4, 2, hx('#6a3c22'))]; s = join(L); s.w[:] = 0; s.move(None, (-.05, 0, .010)); s.normals(); return s


# ---------------------------------------------------------------- what was carried in by something larger

def snag(far):
    """a spruce of seven metres, snapped off and dragged here: splintered at the break, its boughs torn away, long strips of bark hanging"""
    R = np.random.RandomState(14); L = []; f = bark('pine', 3); l = 6.4; na, nl = (12, 14) if far else (44, 90); jag = (lambda A: .30 + .75 * noise(np.cos(A) * 2.3, np.sin(A) * 2.3) ** 1.5 + .25 * noise(np.cos(A) * 11, np.sin(A) * 11), lambda A: .10 * noise(np.cos(A) * 6, np.sin(A) * 6))
    off = lambda A, u: ss(.54, .60, noise(np.cos(A) * 1.5 + 2, np.sin(A) * 1.5, u * 7)); rad = lambda A, u: lerp(.27, .13, u) * (1 + .06 * (noise(np.cos(A) * 1.4, np.sin(A) * 1.4, u * 5) - .5)) * lerp(f(A, u * l, .25)[0], .95, off(A, u)); bare = lambda A, u: lerp(hx('#7d6a50'), hx('#b59b72'), noise(A * 9, u * 5)[..., None]) * (.8 + .3 * noise(A * 30, u * 12))[..., None]
    colr = lambda A, u: lerp(lerp(f(A, u * l, .25)[1], bare(A, u), off(A, u)[..., None]), hx('#c9a878') * (.7 + .5 * noise(A * 14, u * 30))[..., None], ss(.05, .02, u)[..., None])
    a, b = V(-3.2, 0, .27), V(3.2, .25, .20); L.append(round_(a, b, rad, colr, na, nl, jag=jag, ends=('#c39c68', '#a5865c'), seed=3))
    for i in range(8 if far else 24):      # the splinters of the break
        A = R.uniform(0, 6.283); p = a + V(R.uniform(-.25, .1), math.cos(A) * .19, math.sin(A) * .19); L.append(board(p, p + V(-R.uniform(.25, .85), math.cos(A) * .05, math.sin(A) * .06), R.uniform(.03, .08), R.uniform(.010, .024), V(0, math.cos(A), math.sin(A)), ['#c9a673', '#b18c5b', '#d8ba8a'], 60 + i, 3, taper=.15, crack=0))
    for i in range(11):                    # stumps of boughs
        u = R.uniform(.22, .97); A = R.uniform(-.3, 3.4); r = lerp(.27, .13, u); p = a + (b - a) * u; d = V(.45, math.cos(A), math.sin(A)); m = R.uniform(.10, .75); L.append(tube([p + d * r * .7, p + d * (r + m * .5), p + d * (r + m) + V(.1, 0, -.1 * m)], [.032, .026, .019], 5 if far else 8, 7, lambda t, a, p: lerp(hx('#4a392d'), hx('#7d6856'), noise(p[:, 0] * 25, p[:, 1] * 25, p[:, 2] * 25)[:, None]), cap=True))
    s = join(L); s.w[:] = 0; return s if far else ao(s, .07, .45)


def heap(far):
    """bones of no beast he knows, in a heap: ribs taller than a man, shafts as thick as his thigh, an ox's skull between them like a small thing"""
    R = np.random.RandomState(21); L = []; q = 5 if far else 10
    for i in range(7):
        a = i * .9 + R.uniform(-.2, .2); b = V(math.cos(a) * R.uniform(.2, .8), math.sin(a) * R.uniform(.2, .6), .08); l = R.uniform(1.4, 2.3); d = V(math.cos(a + 1.2), math.sin(a + 1.2), 0); P = [b + d * l * .62 * math.sin(u * 2.1) + UP * (l * .52 * (1 - math.cos(u * 2.1)) * (.35 if i % 2 else .9) + .02) for u in np.linspace(0, 1, 7)]; L.append(bony(tube(P, [.050, .058, .054, .044, .022], q, 9 if far else 20), i, .8))
    for i in range(6): a, e = R.uniform(0, 6.283), R.uniform(0, 6.283); c = V(math.cos(a) * .55, math.sin(a) * .45, .12 + .11 * (i % 3)); h = V(math.cos(e), math.sin(e), R.uniform(-.10, .10)) * R.uniform(.45, .85); L += long_bone(c - h, c + h, R.uniform(.060, .085), 30 + i, i % 3 == 0, q)
    for i in range(7): a = R.uniform(0, 6.283); d = R.uniform(.5, 1.15); L.append(bony(ball((math.cos(a) * d, math.sin(a) * d, .08), (.13, .11, .10), i, (1, 1, 1), q, 6, .35, 0), i, .8))
    f = Field((-.30, -.46, -.05), (.30, .20, .34), .03 if far else .015); f.ell((0, .02, .15), (.12, .13, .10)); f.limb((0, -.03, .14), (0, -.38, .07), .092, .052, .07); f.limb((-.20, .06, .21), (.20, .06, .21), .045, .045, .05)
    for s in (-1, 1): f.ell((s * .095, -.08, .145), (.034, .042, .034), .01, None, True); f.ell((s * .028, -.40, .075), (.020, .03, .022), .01, None, True)
    s = bony(f.mesh(500 if far else 2600), 8, .5); s.normals(); s.shade(f, .06, (.36, .30, .28), .05); L2 = [s]
    for s in (-1, 1): L2.append(tube([V(s * .19, .06, .21), V(s * .34, .05, .23), V(s * .46, -.02, .33), V(s * .47, -.05, .46)], [.040, .034, .022, .004], q, 10, lambda t, a, p: lerp(hx('#8d7a5c'), hx('#3c3029'), ss(.4, .95, t)[:, None])))
    s = join(L2); s.move(rot(-.15, .25, .7), (.35, -.62, .16)); s.normals(); L.append(s); s = join(L); s.w[:] = 0; return s if far else ao(s, .05, .5)


def shelf(far):
    """fungi in steps on dead wood"""
    R = np.random.RandomState(3); L = []
    for i in range(7):
        c = V(R.uniform(-.16, .16), 0, R.uniform(.0, .22)); r = R.uniform(.030, .065); A = np.linspace(-1.7, 1.7, 7 if far else 13); prof = [(.02, .40, '#6d5a49'), (.45, .36, '#8a6f54'), (.80, .20, '#a98660'), (1.0, .0, '#dcc79c'), (.85, -.05, '#d6c6a2'), (.02, -.10, '#b7a27c')]
        P = np.array([[c + V(math.sin(a), -math.cos(a), 0) * q * r * (1 + .1 * math.sin(a * 5 + i)) + UP * h * r for a in A] for q, h, _ in prof]); C = np.array([[hx(x) for a in A] for q, h, x in prof]); m, n = P.shape[:2]; u, k = np.meshgrid(np.arange(m - 1), np.arange(n - 1), indexing='ij'); a = (u * n + k).ravel(); s = Skin(P.reshape(-1, 3), np.concatenate([np.stack([a, a + 1, a + n + 1], 1), np.stack([a, a + n + 1, a + n], 1)])); s.c = C.reshape(-1, 3).copy(); s.normals()
        if s.n[:n * 2, 2].mean() < 0: s.f = s.f[:, ::-1]; s.normals()
        L.append(s)
    s = join(L); s.w[:] = 0; return s


MAKE = {'cave_scree_1': lambda far: scree(3, far=far), 'cave_scree_2': lambda far: scree(8, 1.7, 1.0, .55, 110, far), 'cave_scree_3': lambda far: scree(15, 1.0, 1.05, .95, 95, far),
    'cave_slab_1': lambda far: slab(5, (.72, .50, .34), far), 'cave_slab_2': lambda far: slab(9, (.50, .42, .50), far), 'cave_slab_3': lambda far: slab(13, (.95, .55, .22), far),
    'cave_grit_1': lambda far: grit(2, far), 'cave_grit_2': lambda far: grit(6, far, 45, .55),
    'cave_roots_1': lambda far: roots(3, far), 'cave_roots_2': lambda far: roots(8, far, 5, .95), 'cave_roots_3': lambda far: roots(12, far, 9, 2.1),
    'cave_pale_1': lambda far: pale(2, far), 'cave_pale_2': lambda far: pale(7, far, 13), 'cave_moss_1': lambda far: moss(4, far), 'cave_moss_2': lambda far: moss(9, far), 'cave_litter_1': lambda far: litter(5, far), 'cave_litter_2': lambda far: litter(11, far), 'cave_shelf_1': shelf,
    'cave_ribs_1': ribs, 'cave_bones_1': lambda far: bones(3, far), 'cave_bones_2': lambda far: bones(8, far, 5), 'cave_skull_1': skull, 'cave_fur_1': lambda far: fur(2, far), 'cave_fur_2': lambda far: fur(5, far, 45),
    'cave_drift_1': lambda far: drift(4, far), 'cave_drift_2': lambda far: drift(9, far, 9, .8), 'cave_bucket_1': bucket, 'cave_fire_1': fire, 'cave_pack_1': pack, 'cave_stub_1': stub, 'cave_rope_1': rope, 'cave_peg_1': peg, 'cave_pot_1': pot, 'cave_knife_1': knife,
    'cave_snag_1': snag, 'cave_heap_1': heap}
for k, f in MAKE.items():
    if want(k): O.add(k, f(False), f(True))
O.save()

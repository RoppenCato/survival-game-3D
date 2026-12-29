"""The clay the trolls are made of (2026-12-29, Robin: "remake the trolls ... Dont be afraid to redo the whole model"). Everything stands as in the game: metres, y up, he faces +z, x to his left.

1. A body is a list of round forms, each laid on a bone (`Clay`): ellipsoids, limbs, chains, whatever function; melted together or cut away.
2. `skin` takes the skin off it region by region, the face and the hands on a finer net than the back, and hands each region's dense net (1 to 5 mm where it matters) to a function that
   presses in the wrinkles, cracks and warts and paints it. Then it is thinned to its budget; what was painted and how it was turned is averaged down from the dense net, so nothing sparkles.
3. The weights are reckoned from the same forms: whose form a corner lies on, that bone it goes with; near a joint both.
4. Hair is laid as narrow cards that hang over the body (`hang_hair`); the game's shader cuts the strands out of them.
"""
import bpy, math, os, sys, json, struct
import numpy as np, openvdb
from mathutils import kdtree
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
from kit import noise, fbm, smin, ss, lerp, hx, d_ell, d_cone, spline
F = np.float32
def V(*a): return np.array(a, float)
def unit(v): v = np.asarray(v, float); return v / (np.linalg.norm(v, axis=-1, keepdims=True) + 1e-12)
def rx(a): a = math.radians(a); c, s = math.cos(a), math.sin(a); return np.array([[1, 0, 0], [0, c, -s], [0, s, c]])      # nose down when a > 0
def ry(a): a = math.radians(a); c, s = math.cos(a), math.sin(a); return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])      # to his left
def rz(a): a = math.radians(a); c, s = math.cos(a), math.sin(a); return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])      # to his right
def frame(y, z):
    """a frame whose y points along y, whose z looks as nearly along z as it can (the columns are its axes)"""
    y = unit(y); z = np.asarray(z, float); z = unit(z - y * (z @ y)); return np.stack([np.cross(y, z), y, z], 1)
def hash1(i): i = np.asarray(i).astype(np.int64); x = (i * 374761393 + 668265263) & 0xffffffff; x = ((x ^ (x >> 13)) * 1274126177) & 0xffffffff; return ((x ^ (x >> 16)) & 0xffffff) / 16777216.0

# ------------------------------------------------------------------------------------------------- the forms

class Op:
    __slots__ = ('bone', 'f', 'lo', 'hi', 'k', 'mode')
    def __init__(s, bone, f, lo, hi, k, mode): s.bone, s.f, s.lo, s.hi, s.k, s.mode = bone, f, np.array(lo, float), np.array(hi, float), k, mode

class Clay:
    def __init__(s): s.ops = []; s.cache = {}
    def put(s, bone, f, lo, hi, k=0.0, mode='add'): s.ops.append(Op(bone, f, lo, hi, k, mode)); return s
    def ell(s, bone, c, r, k=0.0, R=None, mode='add'):
        c, r = np.array(c, float), np.array(r, float); m = r.max() if R is not None else r
        return s.put(bone, lambda X, Y, Z: d_ell(X, Y, Z, c, r, R), c - m, c + m, k, mode)
    def limb(s, bone, a, b, ra, rb, k=0.0, flat=None, up=(0, 1, 0), mode='add'):
        a, b = np.array(a, float), np.array(b, float); r = max(ra, rb) * (1 if flat is None else max(1, flat)); up = np.array(up, float)
        return s.put(bone, lambda X, Y, Z: d_cone(X, Y, Z, a, b, ra, rb, flat, up), np.minimum(a, b) - r, np.maximum(a, b) + r, k, mode)
    def chain(s, bone, P, R, k=0.0, flat=None, up=(0, 1, 0), mode='add', seg=1):
        """a bent limb through P; bone: one name, or one for each stretch; seg: laid along a smooth curve in so many pieces a stretch"""
        P = np.array(P, float); n = len(P) - 1; bones = bone if isinstance(bone, (list, tuple)) else [bone] * n
        if seg > 1:
            Q = np.array([spline(P, u) for u in np.linspace(0, 1, n * seg + 1)]); R = np.interp(np.linspace(0, n, n * seg + 1), np.arange(n + 1), R); bones = [bones[i // seg] for i in range(n * seg)]; P = Q
        for i in range(len(P) - 1): s.limb(bones[i], P[i], P[i + 1], R[i], R[i + 1], k if i == 0 else max(k * .5, .004), flat, up, mode)
        return s
    def cut(s, *a, **o): return s.ell(None, *a, mode='cut', **o)
    def _do(s, op, d, X, Y, Z):
        q = op.f(X, Y, Z)
        if op.mode == 'cut': return -smin(-d, q, op.k)
        if op.mode == 'and': return -smin(-d, -q, op.k)
        return smin(d, q, op.k)
    def field(s, lo, hi, vox, far=1.2):
        lo, hi = np.array(lo, float), np.array(hi, float); n = np.ceil((hi - lo) / vox).astype(int) + 1; d = np.full(n, far, F); ax = [lo[i] + np.arange(n[i]) * vox for i in range(3)]
        for op in s.ops:
            m = op.k + 8 * vox; a = np.maximum(0, ((op.lo - m - lo) / vox).astype(int)); b = np.minimum(n, ((op.hi + m - lo) / vox).astype(int) + 2)
            if (b <= a).any(): continue
            sl = tuple(slice(a[i], b[i]) for i in range(3)); d[sl] = s._do(op, d[sl], ax[0][sl[0]][:, None, None], ax[1][sl[1]][None, :, None], ax[2][sl[2]][None, None, :]).astype(F)
        return Grid(lo, vox, d, far)
    def at(s, P, far=1.2):
        """how far points lie from the skin"""
        P = np.asarray(P, float); d = np.full(len(P), far); X, Y, Z = P[:, 0], P[:, 1], P[:, 2]
        for op in s.ops:
            m = op.k + .25; i = np.nonzero((X > op.lo[0] - m) & (X < op.hi[0] + m) & (Y > op.lo[1] - m) & (Y < op.hi[1] + m) & (Z > op.lo[2] - m) & (Z < op.hi[2] + m))[0]
            if len(i): d[i] = s._do(op, d[i], X[i], Y[i], Z[i])
        return d
    def by_bone(s, P, bones):
        """how far each point is from the forms of each bone"""
        D = np.full((len(P), len(bones)), 9.0); X, Y, Z = P[:, 0], P[:, 1], P[:, 2]
        for op in s.ops:
            if op.bone is None or op.mode != 'add': continue
            j = bones.index(op.bone); D[:, j] = np.minimum(D[:, j], op.f(X, Y, Z))
        return D

class Grid:
    def __init__(s, lo, vox, d, far): s.lo, s.vox, s.d, s.far = lo, vox, d, far
    def at(s, P):
        q = np.clip((np.asarray(P) - s.lo) / s.vox, 0, np.array(s.d.shape) - 1.001); i = q.astype(int); f = q - i; o = np.zeros(len(P))
        for a in (0, 1):
            for b in (0, 1):
                for c in (0, 1): o += s.d[i[:, 0] + a, i[:, 1] + b, i[:, 2] + c] * (f[:, 0] if a else 1 - f[:, 0]) * (f[:, 1] if b else 1 - f[:, 1]) * (f[:, 2] if c else 1 - f[:, 2])
        return o
    def grad(s, P):
        e = s.vox; return unit(np.stack([s.at(P + V(*(e if i == j else 0 for j in range(3)))) - s.at(P - V(*(e if i == j else 0 for j in range(3)))) for i in range(3)], 1))
    def onto(s, P, out=0.0, n=4):
        P = np.array(P, float).reshape(-1, 3)
        for _ in range(n): P = P - s.grad(P) * np.clip(s.at(P) - out, -.3, .3)[:, None]
        return P
    def mesh(s):
        g = openvdb.FloatGrid(s.far); g.copyFromArray(np.clip(s.d, -s.far, s.far).astype(F)); p, q = g.convertToQuads(0.0); return Net(p * s.vox + s.lo, np.concatenate([q[:, [0, 1, 2]], q[:, [0, 2, 3]]]).astype(int)).outward(s)

# ------------------------------------------------------------------------------------------------- a net of corners and faces

class Net:
    """p corners, f faces, n which way they look, c what is painted (sRGB, 0 to 1), m what it is (see KIND), w weights by bone, uv for hair"""
    def __init__(s, p, f): s.p, s.f = np.asarray(p, float).reshape(-1, 3), np.asarray(f, int).reshape(-1, 3); s.n = None; s.c = np.full((len(s.p), 3), .5); s.m = np.ones(len(s.p)); s.a = np.ones(len(s.p)); s.w = None; s.uv = None; s.seed = None
    def outward(s, grid):
        a, b, c = (s.p[s.f[:, i]] for i in range(3)); nn = np.cross(b - a, c - a); i = np.random.RandomState(1).randint(0, len(s.f), 400); g = grid.grad((a + b + c)[i] / 3)
        if (nn[i] * g).sum() < 0: s.f = s.f[:, ::-1]
        return s
    def normals(s):
        a, b, c = (s.p[s.f[:, i]] for i in range(3)); nn = np.cross(b - a, c - a); o = np.zeros_like(s.p)
        for j in range(3):
            for i in range(3): o[:, j] += np.bincount(s.f[:, i], nn[:, j], len(s.p))
        s.n = unit(o); return s.n
    def smooth_field(s, v, n=1):
        v = np.asarray(v, float); one = v.ndim == 1; v = v[:, None] if one else v; e = np.concatenate([s.f[:, [0, 1]], s.f[:, [1, 2]], s.f[:, [2, 0]]]); e = np.concatenate([e, e[:, ::-1]]); cnt = np.bincount(e[:, 0], minlength=len(s.p)) + 1.0
        for _ in range(n): v = np.stack([(np.bincount(e[:, 0], v[e[:, 1], j], len(s.p)) + v[:, j]) / cnt for j in range(v.shape[1])], 1)
        return v[:, 0] if one else v
    def keep(s, fmask):
        f = s.f[fmask]; u, inv = np.unique(f, return_inverse=True); o = Net(s.p[u], inv.reshape(-1, 3))
        for q in ('n', 'c', 'm', 'a', 'w', 'uv', 'seed'):
            v = getattr(s, q)
            if v is not None: setattr(o, q, v[u])
        return o
    def move(s, R=None, t=(0, 0, 0)):
        if R is not None:
            s.p = s.p @ np.asarray(R).T
            if s.n is not None: s.n = unit(s.n @ np.asarray(R).T)
            if np.linalg.det(np.asarray(R)) < 0: s.f = s.f[:, ::-1]
        s.p = s.p + np.array(t, float); return s
    def thin(s, tris):
        """fewer faces, most of them left where the form bends; the paint and the way it looks are the mean of the corners that went into each"""
        if len(s.f) <= tris: return s
        me = bpy.data.meshes.new('t'); me.from_pydata(s.p.tolist(), [], s.f.tolist()); o = bpy.data.objects.new('t', me); bpy.context.scene.collection.objects.link(o); m = o.modifiers.new('d', 'DECIMATE'); m.ratio = tris / len(s.f); m.use_collapse_triangulate = True
        ev = o.evaluated_get(bpy.context.evaluated_depsgraph_get()); e = ev.to_mesh(); e.calc_loop_triangles(); p = np.zeros(len(e.vertices) * 3); e.vertices.foreach_get('co', p); f = np.zeros(len(e.loop_triangles) * 3, int); e.loop_triangles.foreach_get('vertices', f); ev.to_mesh_clear(); bpy.data.objects.remove(o); bpy.data.meshes.remove(me)
        r = Net(p, f); kd = kdtree.KDTree(len(r.p))
        for i, q in enumerate(r.p): kd.insert(q, i)
        kd.balance(); to = np.array([kd.find(q)[1] for q in s.p]); cnt = np.bincount(to, minlength=len(r.p)); sk = kdtree.KDTree(len(s.p)); own = r.normals().copy()
        def mean(v): v = v[:, None] if v.ndim == 1 else v; return np.stack([np.bincount(to, v[:, j], len(r.p)) / np.maximum(cnt, 1) for j in range(v.shape[1])], 1)
        for q in ('n', 'c', 'm', 'a'):
            v = getattr(s, q); x = mean(v); lost = np.nonzero(cnt == 0)[0]
            if len(lost):
                near = r.smooth_field(np.where(cnt[:, None] > 0, x, 0), 2) / np.maximum(r.smooth_field((cnt > 0).astype(float), 2), 1e-3)[:, None]; x[lost] = near[lost]
            setattr(r, q, x[:, 0] if v.ndim == 1 else x)
        r.n = unit(r.n); bad = (r.n * own).sum(1) < .1; r.n[bad] = own[bad]; return r

def join(L):
    L = [q for q in L if q is not None and len(q.p)]; at = np.cumsum([0] + [len(q.p) for q in L]); o = Net(np.concatenate([q.p for q in L]), np.concatenate([q.f + at[i] for i, q in enumerate(L)]))
    for q in L:
        if q.n is None: q.normals()
    for k in ('n', 'c', 'm', 'a'): setattr(o, k, np.concatenate([getattr(q, k) for q in L]))
    if all(q.w is not None for q in L): o.w = np.concatenate([q.w for q in L])
    if any(q.uv is not None for q in L): o.uv = np.concatenate([q.uv if q.uv is not None else np.zeros((len(q.p), 2)) for q in L]); o.seed = np.concatenate([q.seed if q.seed is not None else np.zeros(len(q.p)) for q in L])
    return o

# ------------------------------------------------------------------------------------------------- what is pressed into the skin

def cells(P, size, seed=0, jit=.92):
    """P among cells of this size: distance to the nearest and the next nearest middle, which cell"""
    q = np.asarray(P) / size; b = np.floor(q).astype(np.int64); f1 = np.full(len(q), 9.0); f2 = f1.copy(); who = np.zeros(len(q), np.int64)
    for i in (-1, 0, 1):
        for j in (-1, 0, 1):
            for k in (-1, 0, 1):
                c = b + np.array([i, j, k]); h = c[:, 0] * 73856093 ^ c[:, 1] * 19349663 ^ c[:, 2] * 83492791 ^ seed; o = np.stack([hash1(h), hash1(h + 11), hash1(h + 23)], 1) * jit; d = np.linalg.norm(c + o - q, axis=1); n = d < f1; f2 = np.where(n, f1, np.minimum(f2, d)); who = np.where(n, h, who); f1 = np.minimum(f1, d)
    return f1 * size, f2 * size, who
def cracks(P, size, wide, warp=.35, seed=0):
    """1 in the cracks between plates of about this size, 0 on them; and which plate"""
    w = size * warp; q = P + w * (np.stack([noise(P[:, 0] / size * 1.7 + 5, P[:, 1] / size * 1.7, P[:, 2] / size * 1.7), noise(P[:, 0] / size * 1.7, P[:, 1] / size * 1.7 + 9, P[:, 2] / size * 1.7), noise(P[:, 0] / size * 1.7, P[:, 1] / size * 1.7, P[:, 2] / size * 1.7 + 3)], 1) - .5) * 2
    a, b, who = cells(q, size, seed); return 1 - ss(0, wide, b - a), who
def warts(P, size, r0, r1, much=.3, seed=0):
    """round bumps, 0 to 1, in so many of the cells"""
    a, b, who = cells(P, size, seed); h = hash1(who + 77); r = r0 + (r1 - r0) * hash1(who + 5); return np.where(h < much, np.sqrt(np.clip(1 - (a / r) ** 2, 0, 1)), 0)
def furrows(u, v, n, deep=.5, seed=0.0):
    """creases that run along v and lie n to each unit of u, broken and wandering: 1 in the crease"""
    q = noise(u * n + seed, v, seed * 1.7) * .62 + noise(u * n * 2.1 + 7 + seed, v * 1.6, seed) * .38; return np.clip(1 - np.abs(q - .5) * 2 / (1 - deep) * .9, 0, 1) ** 2
def stroke(P, L, wide, seg=10):
    """how near points lie to a drawn line: 1 on it, 0 from about twice its width on; and how far along it (0 to 1). wide: one number, or (from, middle, to)"""
    L = np.array(L, float); Q = np.array([spline(L, u) for u in np.linspace(0, 1, seg + 1)]) if len(L) > 2 else np.array([lerp(L[0], L[1], u) for u in np.linspace(0, 1, seg + 1)]); w = np.interp(np.linspace(0, 1, seg + 1), [0, .5, 1], wide if isinstance(wide, (tuple, list)) else (wide * .3, wide, wide * .3)); m = w.max() * 3
    o = np.zeros(len(P)); t = np.zeros(len(P)); i = np.nonzero(((P > Q.min(0) - m) & (P < Q.max(0) + m)).all(1))[0]
    if not len(i): return o, t
    X = P[i]; best = np.full(len(i), 9.0); bt = np.zeros(len(i))
    for j in range(seg):
        a, b = Q[j], Q[j + 1]; d = b - a; u = np.clip(((X - a) @ d) / (d @ d + 1e-12), 0, 1); r = np.linalg.norm(X - a - d * u[:, None], axis=1) / np.maximum(lerp(w[j], w[j + 1], u), 1e-5); n = r < best; best = np.where(n, r, best); bt = np.where(n, (j + u) / seg, bt)
    o[i] = best; t[i] = bt; near = np.zeros(len(P)); near[i] = np.exp(-best ** 2); lip = np.zeros(len(P)); lip[i] = np.exp(-(best - 1.7) ** 2 * 1.6); return near, lip

class Marks:
    """what is pressed in and laid on: `lines` go to `press`, which gives how far the skin moves out (metres) and how dark the crease is"""
    def __init__(s): s.L = []
    def line(s, L, wide=.012, deep=.010, lip=.35, dark=1.0): s.L.append((np.array(L, float), wide, deep, lip, dark)); return s
    def settle(s, clay):
        """the lines are laid on the skin itself"""
        n = [len(q[0]) for q in s.L]
        if not n: return s
        P = np.concatenate([q[0] for q in s.L]); e = .003
        for _ in range(6):
            h = clay.at(P); G = unit(np.stack([clay.at(P + V(*(e if i == j else 0 for j in range(3)))) - clay.at(P - V(*(e if i == j else 0 for j in range(3)))) for i in range(3)], 1)); P = P - G * np.clip(h, -.1, .1)[:, None]
        at = np.cumsum([0] + n); s.L = [(P[at[i]:at[i + 1]],) + q[1:] for i, q in enumerate(s.L)]; return s
    def press(s, P):
        d, k = np.zeros(len(P)), np.zeros(len(P))
        for L, wide, deep, lip, dark in s.L:
            a, b = stroke(P, L, wide); d += deep * (lip * b - a); k = np.maximum(k, a * dark)
        return d, k

def ao(grid, P, N, reach=(.03, .10, .25), much=(.4, .35, .25), whole=None):
    """how open a place lies. whole: the whole body, coarse, for what reaches beyond a region's own box"""
    o = np.ones(len(P))
    for r, q in zip(reach, much): g = whole if whole is not None and r > whole.vox * 2.5 else grid; o -= q * np.clip(1 - np.maximum(g.at(P + N * r), -.002) / r, 0, 1)
    return np.clip(o, 0, 1)

def skin(clay, regions, finish, bones=None):
    """regions: [(name, lo, hi, voxel, faces, more)], the first ones cut out of the last, which is the whole body. finish(name, net, grid): presses and paints the dense net in place. The seams overlap by a few cm, and as both sides are the same forms nobody sees them."""
    out = []; boxes = []
    for name, lo, hi, vox, tris, *more in regions:
        lo, hi = np.array(lo, float), np.array(hi, float); g = clay.field(lo - 6 * vox, hi + 6 * vox, vox); q = g.mesh(); mid = q.p[q.f].mean(1); inside = ((mid > lo) & (mid < hi)).all(1)
        for a, b, v in boxes: s = 4 * vox + 2 * v; inside &= ~((mid > a + s) & (mid < b - s)).all(1)
        boxes.append((lo, hi, vox)); q = q.keep(inside); q.normals(); q.n = unit(q.smooth_field(q.n, 1)); finish(name, q, g); n0 = len(q.f); r = q.thin(tris); out.append(r); print('SKIN', name, n0, '->', len(r.f), flush=True)
    return out

# ------------------------------------------------------------------------------------------------- bones

class Rig:
    def __init__(s): s.names, s.par, s.at, s.soft = [], [], [], []
    def add(s, name, par, at, soft=.05): s.names.append(name); s.par.append(-1 if par is None else s.names.index(par)); s.at.append(np.array(at, float)); s.soft.append(soft); return s
    def __getitem__(s, n): return s.at[s.names.index(n)]
    def i(s, n): return s.names.index(n)
    def one(s, n, count): w = np.zeros((count, len(s.names))); w[:, s.i(n)] = 1; return w

def weigh(net, clay, rig, even=2):
    """each corner's share in each bone: whose forms it lies on, softly over the joints; only bones near each other in the body share one (a chin that hangs before the chest does not pull at it), never his left and his right.
    At the open edge of a region nothing is evened out, so the regions' edges go together when he bends"""
    have = [n for n in rig.names if any(o.bone == n for o in clay.ops)]; D = clay.by_bone(net.p, have); soft = np.array([rig.soft[rig.i(n)] for n in have]); m = D.min(1, keepdims=True); W = np.exp(-(D - m) / soft); K = len(rig.names); far = np.full((K, K), 9); np.fill_diagonal(far, 0)
    for i in range(K):
        if rig.par[i] >= 0: far[i, rig.par[i]] = far[rig.par[i], i] = 1
    for k in range(K): far = np.minimum(far, far[:, [k]] + far[[k], :])
    ix = [rig.i(n) for n in have]; side = np.array([1 if n[-1] == 'L' else -1 if n[-1] == 'R' else 0 for n in have]); ok = (far[np.ix_(ix, ix)] <= 2) & ((side[:, None] * side[None]) >= 0); W *= ok[D.argmin(1)]; W[W < .01] = 0; W /= W.sum(1, keepdims=True)
    if even:
        e = np.sort(np.concatenate([net.f[:, [0, 1]], net.f[:, [1, 2]], net.f[:, [2, 0]]]), 1); u, cnt = np.unique(e, axis=0, return_counts=True); edge = np.zeros(len(net.p)); edge[u[cnt == 1].ravel()] = 1; k = np.clip(net.smooth_field(edge, 5) * 6, 0, 1)[:, None]; W = net.smooth_field(W, even) * (1 - k) + W * k
    o = np.zeros((len(net.p), len(rig.names)))
    for j, n in enumerate(have): o[:, rig.i(n)] = W[:, j]
    net.w = o; return net
def borrow(net, frm, at=None):
    """a thing that lies on the skin goes with the corner of the skin nearest to it"""
    kd = kdtree.KDTree(len(frm.p))
    for i, q in enumerate(frm.p): kd.insert(q, i)
    kd.balance(); net.w = frm.w[np.array([kd.find(q)[1] for q in (net.p if at is None else at)])]; return net

# ------------------------------------------------------------------------------------------------- hard and small things

def ball(c, r, col=None, n=20, R=None):
    c, r = np.array(c, float), np.broadcast_to(np.array(r, float), 3); a = np.linspace(0, np.pi, n + 1); b = np.arange(2 * n) / (2 * n) * 2 * np.pi; p = np.stack([np.outer(np.sin(a), np.cos(b)), np.outer(np.sin(a), np.sin(b)), np.outer(np.cos(a), np.ones(2 * n))], -1).reshape(-1, 3)      # its pole looks along z: rings round what an eye sees with
    i, k = np.meshgrid(np.arange(n), np.arange(2 * n), indexing='ij'); A, B = (i * 2 * n + k).ravel(), (i * 2 * n + (k + 1) % (2 * n)).ravel(); f = np.concatenate([np.stack([A, A + 2 * n, B + 2 * n], 1), np.stack([A, B + 2 * n, B], 1)]); q = p * r; nn = unit(p / r); R = np.eye(3) if R is None else R; o = Net(q @ R.T + c, f); o.n = nn @ R.T; o.local = p
    if col is not None: o.c[:] = col
    return o
def tube(P, r, sides=8, seg=None, col=(.5, .5, .5), bump=None, cap=True, flat=1.0, up=(0, 1, 0), m=1.0):
    P = np.array(P, float); seg = seg or (len(P) - 1) * 4; T = np.linspace(0, 1, seg + 1); Q = np.array([spline(P, u) for u in T]) if len(P) > 2 else np.array([lerp(P[0], P[1], u) for u in T]); rr = np.interp(T, np.linspace(0, 1, len(r)), r); D = unit(np.gradient(Q, axis=0)); u = np.cross(D[0], np.array(up, float) + V(.013, .02, .017)); u = unit(u); p, tt, aa = [], [], []
    for i in range(seg + 1):
        u = unit(u - D[i] * (u @ D[i])); w = np.cross(D[i], u); a = np.arange(sides) / sides * 2 * math.pi; q = rr[i] * (1 + (bump(T[i], a) if bump else 0)); p.append(Q[i] + (u[None] * np.cos(a)[:, None] + w[None] * np.sin(a)[:, None] * flat) * np.broadcast_to(q, a.shape)[:, None]); tt.append(np.full(sides, T[i])); aa.append(a)
    i, k = np.meshgrid(np.arange(seg), np.arange(sides), indexing='ij'); a, b = (i * sides + k).ravel(), (i * sides + (k + 1) % sides).ravel(); f = np.concatenate([np.stack([a, b, b + sides], 1), np.stack([a, b + sides, a + sides], 1)]); p = np.concatenate(p)
    if cap: n = len(p); p = np.concatenate([p, Q[:1], Q[-1:]]); k = np.arange(sides); k2 = (k + 1) % sides; f = np.concatenate([f, np.stack([k2, k, k * 0 + n], 1), np.stack([k + seg * sides, k2 + seg * sides, k * 0 + n + 1], 1)]); tt.append(V(0, 1)); aa.append(V(0, 0))
    s = Net(p, f); s.normals(); t, a = np.concatenate(tt), np.concatenate(aa); s.c = np.broadcast_to(col(t, a) if callable(col) else np.array(col), p.shape).astype(float).copy(); s.m[:] = m; s.t = t; return s
def tooth(at, way, bend, long, r, col0, col1, rot=.0, chip=0.0, m=3.0):
    """a tusk or a tooth: from its root at `at` along `way`, bent toward `bend`; brown at the root, worn or broken off at the point"""
    way, bend = unit(way), np.array(bend, float); P = [at, at + way * long * .5 + bend * long * .10, at + way * long * .85 + bend * long * .36, at + way * long + bend * long * .60]; e = r * (.12 + .5 * chip)
    return tube(P, [r, r * .92, r * .62 + e * .3, e], 9, 8, lambda t, a: lerp(np.array(col0), np.array(col1), ss(.0, .5, t)[:, None]) * (1 - .16 * noise(a * 1.3, t * 9)[:, None]) * (1 - .35 * chip * ss(.93, 1, t)[:, None]), lambda t, a: .10 * np.sin(a * 2 + 1) + .05 * np.sin(a * 5), m=m)
def nail(at, way, up, long, wide, col, bend=.35, thick=.3):
    """a nail: a bent plate that grows out of the finger's end, ridged, its edge uneven"""
    way, up = unit(way), unit(np.array(up, float) - unit(way) * (np.array(up, float) @ unit(way))); side = np.cross(up, way); p, c = [], []; nu, nv = 7, 7; R = np.random.RandomState(int(abs(at[0] * 911 + at[1] * 577 + at[2] * 131) * 1000) % 99991); end = 1 + .10 * np.sin(np.arange(nv) * 1.1 + R.rand() * 6)
    for i in range(nu):
        for j in range(nv):
            u, v = i / (nu - 1), j / (nv - 1) * 2 - 1; w = wide * (1 - .22 * u ** 3) * .5; L = long * end[j] * (1 - .18 * v * v); p.append(np.array(at) + way * L * u + side * w * v + up * (wide * .07 + wide * thick * (1 - v * v) ** .7 + .012 * wide * math.cos(v * 9) - bend * long * u * u)); c.append(np.array(col) * (1.25 - .45 * u - .2 * (j % 2)) * (1 - .3 * (u < .12)))
    n = nu * nv; p = np.array(p); p = np.concatenate([p, p - up * wide * thick * .55]); c = np.array(c + c); i, j = np.meshgrid(np.arange(nu - 1), np.arange(nv - 1), indexing='ij'); a = (i * nv + j).ravel(); f = np.concatenate([np.stack([a, a + nv, a + nv + 1], 1), np.stack([a, a + nv + 1, a + 1], 1)]); g = f[:, ::-1] + n; e = [(k * nv, (k + 1) * nv) for k in range(nu - 1)] + [((nu - 1) * nv + k, (nu - 1) * nv + k + 1) for k in range(nv - 1)] + [((k + 1) * nv + nv - 1, k * nv + nv - 1) for k in range(nu - 1)]; f = np.concatenate([f, g] + [np.array([[x, x + n, y + n], [x, y + n, y]]) for x, y in e])
    s = Net(p, f); a, b, q = (s.p[s.f[:, i]] for i in range(3))
    if (np.cross(b - a, q - a)[:len(f) // 4] @ up).sum() < 0: s.f = s.f[:, ::-1]
    s.normals(); s.c = np.clip(c, 0, 1); s.m[:] = 3; return s

# ------------------------------------------------------------------------------------------------- hair

def hang_hair(P, N, way, grid, long, wide, col, seed=1, seg=6, lift=.35, fall=.5, off=.012, curl=.10, root=.55, tip=1.12, clump=0.0, stiff=0.0, body=None):
    """cards of hair from the places P on the skin: out a little, then along `way` and down, never through the body (grid; `body`: a wider one for what hangs far down). long, wide, col: one for all or one each.
    uv: how far along it (0 the root), and from side to side; `seed` one number a card. stiff: 0 hangs, 1 stands as `way` says
    clump: metres; those that grow so near each other are matted into one tuft, each tuft of its own length and with a bend of its own (`tufts`: the middle one of each, `line`: where every card goes)"""
    n = len(P); R = np.random.RandomState(seed); P, N = np.array(P, float), unit(N); way = np.broadcast_to(np.asarray(way, float), (n, 3)); way = unit(way + curl * 1.6 * (R.rand(n, 3) - .5)); long = np.broadcast_to(np.asarray(long, float), (n,)) * R.uniform(.72, 1.22, n); wide = np.broadcast_to(np.asarray(wide, float), (n,)) * R.uniform(.7, 1.3, n); col = np.broadcast_to(np.asarray(col, float), (n, 3)) * R.uniform(.84, 1.16, (n, 1)); fall = np.broadcast_to(np.asarray(fall, float), (n,))
    lead = np.arange(n)
    if clump:
        o = V(*R.rand(3)); key = np.floor(P / clump + o + .35 * np.sin(P[:, [1, 2, 0]] / clump * 2.3)).astype(int); _, first, who = np.unique(key, axis=0, return_index=True, return_inverse=True); who = who.ravel(); lead = first[who]; m = len(first)
        long = long * R.uniform(.48, 1.32, m)[who]; way = unit(way + (.55 * (R.rand(m, 3) - .5))[who]); tph, tam, tn = R.rand(m)[who] * 6.28, R.uniform(.03, .16, m)[who], R.uniform(3.5, 8.5, m)[who]
    g = body or grid; d = unit(N * lift + way); q = P - N * .3 * off; Q = [q]; bend = (R.rand(n, 3) - .5) * curl; ph = R.rand(n) * 6.28; side0 = unit(np.cross(d, N))
    for i in range(seg):
        u = (i + 1) / seg; d = unit(d + (V(0, -1, 0) * fall[:, None] * (1 - stiff) + way * .25) * 1.6 / seg + bend + side0 * (curl * 1.2 * np.sin(ph + u * 7))[:, None] / seg * 2); q = q + d * (long / seg)[:, None]; h = g.at(q); G = g.grad(q); need = off * (1 + 1.2 * u) - h; push = need > 0; q = q + G * np.where(push, need, 0)[:, None]; d = np.where(push[:, None], unit(d - G * np.minimum(0, (d * G).sum(1))[:, None]), d); Q.append(q)
    Q = np.stack(Q, 1); thin = 1.0
    if clump:
        U = np.linspace(0, 1, seg + 1)[None, :, None]; Q = Q + (Q[lead] - Q) * np.clip(.92 * U ** .8, 0, 1) * R.uniform(.62, 1, n)[:, None, None]; Q = Q + side0[lead][:, None] * (np.sin(tph[:, None] + U[..., 0] * tn[:, None]) * tam[:, None] * long[lead][:, None] * U[..., 0])[..., None]; thin = 1 - .45 * U
        for i in range(1, seg + 1): h = g.at(Q[:, i]); Q[:, i] += g.grad(Q[:, i]) * np.maximum(0, off - h)[:, None]
    T = np.gradient(Q, axis=1); T = unit(T); G = np.stack([g.grad(Q[:, i]) for i in range(seg + 1)], 1); tw = (R.rand(n) - .5) * .9; S = unit(np.cross(T, G)); S = unit(S * np.cos(tw)[:, None, None] + np.cross(T, S) * np.sin(tw)[:, None, None]); w = (wide[:, None] * np.interp(np.linspace(0, 1, seg + 1), [0, .3, 1], [.75, 1, .85]))[..., None] * .5 * thin; A, B = Q - S * w, Q + S * w
    bow = unit(np.cross(S, T)); bow = bow * np.sign((bow * G).sum(-1, keepdims=True) + 1e-6); M = Q + bow * w * .35; p = np.stack([A, M, B], 2).reshape(-1, 3); nn = np.stack([unit(bow * .8 - S * .55 + G * .5), unit(bow + G * .5), unit(bow * .8 + S * .55 + G * .5)], 2).reshape(-1, 3); base = (np.arange(n)[:, None, None] * (seg + 1) * 3 + np.arange(seg)[None, :, None] * 3); f = []
    for a, b in ((0, 1), (1, 2)): f += [np.stack([base + a, base + b, base + b + 3], -1), np.stack([base + a, base + b + 3, base + a + 3], -1)]
    f = np.concatenate([x.reshape(-1, 3) for x in f]); s = Net(p, f); s.n = nn; u = np.linspace(0, 1, seg + 1); s.uv = np.stack([np.tile(np.repeat(u, 3), n), np.tile([0, .5, 1], n * (seg + 1))], 1); shade = np.interp(u, [0, .35, 1], [root, 1, tip]); s.c = np.clip((col[:, None, None] * shade[None, :, None, None]).repeat(3, 2).reshape(-1, 3), 0, 1); s.seed = np.repeat(R.rand(n), (seg + 1) * 3); s.root = np.repeat(P, (seg + 1) * 3, 0); s.u = s.uv[:, 0]; s.m[:] = 1; s.line = Q; s.tufts = np.unique(lead); return s
def sow(net, dens, gap, seed=1, most=60000):
    """places on a net, no nearer each other than about gap where dens (one a corner, 0 to 1) is 1, sparser where it is less"""
    R = np.random.RandomState(seed); a, b, c = (net.p[net.f[:, i]] for i in range(3)); A = np.linalg.norm(np.cross(b - a, c - a), axis=1) / 2; df = dens[net.f].mean(1); w = A * df; tot = w.sum() / (gap * gap * .8); n = int(min(most, tot * 2.2))
    if n < 1: return np.zeros((0, 3)), np.zeros((0, 3)), np.zeros(0, int)
    i = np.searchsorted(np.cumsum(w), R.rand(n) * w.sum()); i = np.minimum(i, len(w) - 1); u, v = R.rand(n), R.rand(n); x = u + v > 1; u[x], v[x] = 1 - u[x], 1 - v[x]; P = a[i] + (b - a)[i] * u[:, None] + (c - a)[i] * v[:, None]; N = unit(net.n[net.f[i, 0]] * (1 - u - v)[:, None] + net.n[net.f[i, 1]] * u[:, None] + net.n[net.f[i, 2]] * v[:, None]); g = gap / np.sqrt(np.maximum(df[i], .05)); grid = {}; ok = []
    for j in range(n):
        k = tuple((P[j] // gap).astype(int)); r = 1 if g[j] < 1.2 * gap else 2; hit = False
        for q in [(k[0] + x, k[1] + y, k[2] + z) for x in range(-r, r + 1) for y in range(-r, r + 1) for z in range(-r, r + 1)]:
            for h in grid.get(q, ()):
                if ((P[h] - P[j]) ** 2).sum() < g[j] ** 2: hit = True; break
            if hit: break
        if not hit: grid.setdefault(k, []).append(j); ok.append(j)
    ok = np.array(ok, int); return P[ok], N[ok], net.f[i[ok], 0]
def hair_goes(h, sk, clay, rig, tip=.35):
    """a card goes with the skin at its root; its end a little with what it lies over"""
    r = Net(h.root[::1], np.zeros((0, 3), int)); borrow(r, sk); e = Net(h.p, np.zeros((0, 3), int)); borrow(e, sk); k = (h.u ** 1.5 * tip)[:, None]; h.w = r.w * (1 - k) + e.w * k; return h

# ------------------------------------------------------------------------------------------------- the file

def save(path, rig, meshes, more=None):
    """meshes: {name: Net}. Corner: place, way, colour (linear, 16 bit; its fourth part Net.a), four bones and weights, uv = the place as made (x, y), uv2 = (z, what it is); for hair uv = (along, across), uv2 = (seed, what it is)"""
    b = bytearray(); views, acc, out_m = [], [], []
    def put(x, kind, comp, mm=False):
        while len(b) % 4: b.append(0)
        views.append({'buffer': 0, 'byteOffset': len(b), 'byteLength': x.nbytes}); b.extend(x.tobytes()); d = {'bufferView': len(views) - 1, 'componentType': comp, 'count': len(x), 'type': kind}
        if mm: d['min'], d['max'] = x.min(0).tolist(), x.max(0).tolist()
        acc.append(d); return len(acc) - 1
    B = len(rig.names); nodes = [{'name': n, 'translation': (rig.at[i] - (rig.at[rig.par[i]] if rig.par[i] >= 0 else 0)).tolist()} for i, n in enumerate(rig.names)]
    for i in range(B):
        k = [j for j in range(B) if rig.par[j] == i]
        if k: nodes[i]['children'] = k
    for name, q in meshes.items():
        o = np.argsort(-q.w, 1)[:, :4]; w = np.take_along_axis(q.w, o, 1); w = w / np.maximum(w.sum(1, keepdims=True), 1e-9); c = np.clip(q.c, 0, 1); c = np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4); c = np.concatenate([c, np.clip(q.a, 0, 1)[:, None]], 1); hair = q.uv is not None
        uv = q.uv if hair else q.p[:, :2]; uv2 = np.stack([q.seed if hair else q.p[:, 2], q.m], 1); at = {'POSITION': put(q.p.astype('<f4'), 'VEC3', 5126, True), 'NORMAL': put(unit(q.n).astype('<f4'), 'VEC3', 5126), 'COLOR_0': put((c * 65535 + .5).astype('<u2'), 'VEC4', 5123), 'JOINTS_0': put(o.astype('u1'), 'VEC4', 5121), 'WEIGHTS_0': put(w.astype('<f4'), 'VEC4', 5126), 'TEXCOORD_0': put(uv.astype('<f4'), 'VEC2', 5126), 'TEXCOORD_1': put(uv2.astype('<f4'), 'VEC2', 5126)}
        acc[at['COLOR_0']]['normalized'] = True; out_m.append({'name': name, 'primitives': [{'attributes': at, 'indices': put(q.f.ravel().astype('<u4'), 'SCALAR', 5125)}]}); nodes.append({'name': name, 'mesh': len(out_m) - 1, 'skin': 0}); print('MESH', name, len(q.p), 'corners', len(q.f), 'faces', flush=True)
    inv = np.tile(np.eye(4), (B, 1, 1))
    for i in range(B): inv[i][:3, 3] = -rig.at[i]
    ib = put(inv.transpose(0, 2, 1).reshape(B, 16).astype('<f4'), 'MAT4', 5126); j = {'asset': {'version': '2.0', 'generator': 'tools/sculpt/trolls'}, 'scene': 0, 'scenes': [{'nodes': [0] + list(range(B, len(nodes)))}], 'nodes': nodes, 'meshes': out_m, 'skins': [{'joints': list(range(B)), 'inverseBindMatrices': ib}], 'accessors': acc, 'bufferViews': views, 'buffers': [{'byteLength': len(b)}], 'extras': more or {}}
    while len(b) % 4: b.append(0)
    j['buffers'][0]['byteLength'] = len(b); t = json.dumps(j).encode(); t += b' ' * (-len(t) % 4); os.makedirs(os.path.dirname(os.path.abspath(path)), exist_ok=True); open(path, 'wb').write(struct.pack('<III', 0x46546C67, 2, 12 + 8 + len(t) + 8 + len(b)) + struct.pack('<II', len(t), 0x4E4F534A) + t + struct.pack('<II', len(b), 0x004E4942) + b); print('SAVED', path, round((len(b) + len(t)) / 1e6, 1), 'MB', flush=True)

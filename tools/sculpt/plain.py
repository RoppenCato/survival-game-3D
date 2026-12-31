"""A third, plain level of what is built (Floyd, for Angus, GD, 2026-12-31): for the many far off (things.gd, _far: from some 140 m on, where a row of shingles is a point and a half of Robin's glass) and for the shadow of what is no longer near.
A roof's slope, a wall, a side of a chimney becomes one face with a picture on it of what was there (tools/sculpt/plain_pack.py lays all the pictures on one sheet, game/shapes/plain.res): every shingle, stone, board and window stays as it is seen, at a hundredth of the triangles. What no eye can come to goes, and what is smaller than a point; the rest keeps its form.
  sh tools/sculpt/plain.sh        blender -b --factory-startup -P tools/sculpt/plain.py -- <folder of bot=flat_dump> <folder for the .npz> <names, or a file of them> [part/of]"""
import sys, os, json, math, struct
import numpy as np
import bpy, bmesh
from mathutils.bvhtree import BVHTree
from mathutils import Vector
lin = lambda c: np.where(c <= .04045, c / 12.92, ((np.maximum(c, 0) + .055) / 1.055) ** 2.4)
srgb = lambda c: np.where(c <= .0031308, c * 12.92, 1.055 * np.maximum(c, 1e-9) ** (1 / 2.4) - .055)
COVERS = ('shake', 'thatch', 'tile', 'board', 'slate', 'sod')

def read(f):
    b = open(f, 'rb').read(); n, = struct.unpack_from('<I', b); o = 4; P, N, C, T, at = [], [], [], [], 0
    for _ in range(n):
        v, i, m, c = struct.unpack_from('<4I', b, o); o += 16
        P.append(np.frombuffer(b, '<f4', v * 3, o).reshape(-1, 3).astype(float)); o += v * 12
        N.append(np.frombuffer(b, '<f4', m * 3, o).reshape(-1, 3).astype(float)); o += m * 12
        C.append(np.frombuffer(b, 'u1', c, o).reshape(-1, 4) / 255.); o += c
        T.append((np.frombuffer(b, '<i4', i, o) if i else np.arange(v)).reshape(-1, 3) + at); o += i * 4; at += v
    return [np.concatenate(q) for q in (P, N, C, T)]

def round_about(low, n):
    """n ways to look from, evenly over the sky down to `low` (the sine of how far under the level)"""
    k = np.arange(n) + .5; y = 1 - k / n * (1 - low); a = k * math.pi * (1 + 5 ** .5); r = np.sqrt(np.maximum(0, 1 - y * y)); return np.stack([np.cos(a) * r, y, np.sin(a) * r], 1)

def seen(P, N, T, others=(), low=-.17, n=48):
    """which faces an eye outside can see: from the middle of each and from near its corners, along n ways; others: what stands about it always (a house's roof, a roof's house)"""
    Q, F = P, T
    for p, t in others: F = np.concatenate([F, t + len(Q)]); Q = np.concatenate([Q, p])
    tree = BVHTree.FromPolygons([Vector(q) for q in Q], F.tolist()); W = round_about(low, n)
    c = P[T]; m = N[T].mean(1); m /= np.linalg.norm(m, axis=1, keepdims=True) + 1e-9; mid = c.mean(1); S = np.stack([mid, *(mid * .25 + c[:, k] * .75 for k in range(3))], 1); D = m @ W.T; out = np.zeros(len(T), bool)
    for i in range(len(T)):
        for d in np.argsort(-D[i]):
            if D[i, d] < .03: break
            v = Vector(W[d])
            if any(tree.ray_cast(Vector(s + m[i] * .004 + W[d] * .003), v)[0] is None for s in S[i]): out[i] = True; break
    # and what is met from afar through a door or an open shop: a net of rays from outside
    m_ = len(T); lo, hi = P.min(0), P.max(0); mid, big = (lo + hi) / 2, np.linalg.norm(hi - lo) / 2 + .05; hits = np.zeros(m_, int)
    for w in round_about(max(low, -.05), 26):
        u = np.cross((0, 1, 0), w); u /= np.linalg.norm(u) + 1e-9; v = np.cross(w, u); G = np.arange(-big, big, max(.17, big / 60)); d = Vector(-w)
        for x in G:
            for y in G:
                h = tree.ray_cast(Vector(mid + u * x + v * y + w * big), d)
                if h[0] is not None and h[2] < m_: hits[h[2]] += 1
    out |= (hits > 0) & (areas(P, T) > .05) | (hits > 2)
    return out

def areas(P, T): return np.linalg.norm(np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]]), axis=1) / 2

FAULT, WORST = .25, .8          # a hole or a stain of so many square metres: tried again; not used
PX = 10.          # points of a picture to the metre (as many as Robin's glass has for it at 140 m); half of it for what looks down

def lying(P, A, T, k, w, size=.75):
    """of those that lie in one plane the most that hang together, with no bare stretch between"""
    u = np.cross((0, 1, 0), w) if abs(w[1]) < .97 else np.array((1., 0, 0)); u /= np.linalg.norm(u); v = np.cross(w, u); R = np.random.RandomState(3); n = np.maximum(1, np.round(A[k] * 14)).astype(int); q = np.repeat(k, n); b = R.dirichlet((1, 1, 1), len(q)); one = np.concatenate([[0], np.cumsum(n)[:-1]]); b[one] = 1 / 3
    p = (P[T[q]] * b[..., None]).sum(1); c = np.stack([np.floor(p @ u / size), np.floor(p @ v / size)], 1).astype(int); cells, inv = np.unique(c, axis=0, return_inverse=True); inv = inv.ravel(); at = {tuple(x): i for i, x in enumerate(cells)}; g = np.full(len(cells), -1); of = np.repeat(np.arange(len(k)), n); touch = [set() for _ in cells]
    for f, i in zip(of, inv): touch[inv[one[f]]].add(i); touch[i].add(inv[one[f]])          # a long board joins what it lies over
    for s in range(len(cells)):
        if g[s] >= 0: continue
        g[s] = s; todo = [s]
        while todo:
            i = todo.pop(); x, y = cells[i]
            for j in [*touch[i], *(at.get((x + d, y + e), -1) for d in (-1, 0, 1) for e in (-1, 0, 1))]:
                if j >= 0 and g[j] < 0: g[j] = s; todo.append(j)
    h = g[inv[one]]; return k[h == np.bincount(h, A[k]).argmax()]

def sheets(P, N, C, T, whole, R, slab=.13, bow=0., like=.86, least=.55):
    """the broad faces: [(which faces of T they take in, corners, faces, way, where in its picture, the picture)]. slab: how deep what lies on it may be; bow: how far a roof may sag from the plane"""
    A = areas(P, T); m = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]]); m /= np.linalg.norm(m, axis=1, keepdims=True) + 1e-12
    s = np.sign((m * N[T].mean(1)).sum(1)); m *= np.where(s == 0, 1, s)[:, None]; free, own, out = np.ones(len(T), bool), np.zeros(len(T), bool), [];  mid = P[T].mean(1); thick = slab + bow; V3 = [Vector(q) for q in P]; wm = N[whole].mean(1)
    for _ in range(140):
        i = np.nonzero(free & (A > 1e-7))[0]
        if not len(i) or A[i].sum() < least: break
        best = None; cand = i[R.choice(len(i), min(90, len(i)), False, A[i] / A[i].sum())]
        for j in cand:
            k = i[(m[i] @ m[j]) > like]; g = np.abs((mid[k] - mid[j]) @ m[j]) < thick; a = A[k[g]].sum()
            if best is None or a > best[0]: best = (a, j, k[g])
        a, j, k = best
        if a < least: free[cand] = False; continue
        k = lying(P, A, T, k, m[j]); a = A[k].sum()          # (a tower's roof and one far behind it in the same plane are two)
        if a < least: free[k] = False; continue
        w = (m[k] * A[k][:, None]).sum(0); w /= np.linalg.norm(w)
        if bow and len(k) > 7: q = mid[k] - np.average(mid[k], 0, A[k]); w2 = np.linalg.svd(q * np.sqrt(A[k])[:, None], full_matrices=False)[2][2]; w = w2 * np.sign(w2 @ w) if abs(w2 @ w) > .9 else w
        if not bow and abs(w[1]) < .3: w[1] = 0; w /= np.linalg.norm(w)
        h0 = np.average(mid[k] @ w, weights=A[k]); u = np.cross((0, 1, 0), w) if abs(w[1]) < .97 else np.array((1., 0, 0)); u /= np.linalg.norm(u); v = np.cross(w, u); at = lambda X: np.stack([X @ u, X @ v, X @ w], -1)
        n_ = np.maximum(1, np.round(A[k] * 9)).astype(int); q = np.repeat(k, n_); b = R.dirichlet((1, 1, 1), len(q)); b[np.concatenate([[0], np.cumsum(n_)[:-1]])] = 1 / 3; K, KA = at((P[T[q]] * b[..., None]).sum(1)), np.repeat(A[k] / n_, n_)
        def height(X):          # how high the roof lies there: the plane through what lies about it
            if not bow: return np.full(len(X), h0)
            o = np.zeros(len(X))
            for x in range(len(X)): D = np.stack([np.ones(len(K)), K[:, 0] - X[x, 0], K[:, 1] - X[x, 1]], 1); g = (np.exp(-(D[:, 1] / 1.6) ** 2 - (D[:, 2] / .8) ** 2) * KA + 1e-9 * KA)[:, None]; o[x] = np.clip(np.linalg.solve((D * g).T @ D + np.eye(3) * 1e-7, (D * g).T @ K[:, 2])[0], K[:, 2].min(), K[:, 2].max())
            return o
        up = m @ w; flat = A < .015 if bow else A < 9; flat |= np.abs(m @ u) < .6; near = np.nonzero(~own & (np.abs(mid @ w - h0) < thick * 1.5) & ((up > .5) | free & (up > -.15) & flat))[0]          # (a board's edge as long as the roof is a face of its own)
        c = at(P[T[near]]); inn = near[(np.abs(c[..., 2] - height(c.reshape(-1, 3)).reshape(-1, 3)) < slab * 1.35).all(1)]
        if len(inn) < 6: free[k] = False; continue          # (it is as plain as it can be)
        hull = outline(at(P[T[inn]]).reshape(-1, 3)[:, :2]); lo, hi = hull.min(0), hull.max(0); fine = PX if w[1] > -.3 else PX / 2; W, H = np.maximum(2, np.ceil((hi - lo) * fine)).astype(int); im = np.zeros((H, W, 4)); reach = slab * 1.35 + .03
        # the picture: what one meets looking straight at it, four looks to a point
        gx, gy = np.meshgrid((np.arange(W * 2) + .5) / 2, (np.arange(H * 2) + .5) / 2); X = np.stack([lo[0] + gx.ravel() / W * (hi[0] - lo[0]), lo[1] + gy.ravel() / H * (hi[1] - lo[1])], 1)
        if bow: ax, ay = np.linspace(lo[0], hi[0], 9), np.linspace(lo[1], hi[1], 7); hg = height(np.array([(x, y) for y in ay for x in ax])).reshape(7, 9); fx = np.clip((X[:, 0] - lo[0]) / (hi[0] - lo[0]) * 8, 0, 7.999); fy = np.clip((X[:, 1] - lo[1]) / (hi[1] - lo[1]) * 6, 0, 5.999); ix, iy = fx.astype(int), fy.astype(int); fx -= ix; fy -= iy; hh = (hg[iy, ix] * (1 - fx) + hg[iy, ix + 1] * fx) * (1 - fy) + (hg[iy + 1, ix] * (1 - fx) + hg[iy + 1, ix + 1] * fx) * fy
        else: hh = np.full(len(X), h0)
        tilt = w - v * (.36 if bow else 0); S = X[:, :1] * u + X[:, 1:] * v + hh[:, None] * w + tilt * reach; px = np.zeros((len(X), 4)); d = Vector(-tilt / np.linalg.norm(tilt)); front = whole[wm @ tilt > .02]; tree = BVHTree.FromPolygons(V3, front.tolist()); hit = [tree.ray_cast(Vector(q), d, reach * 2) for q in S]; ok = np.array([q[2] if q[0] is not None else -1 for q in hit]); pt = np.array([q[0] if q[0] is not None else (0, 0, 0) for q in hit]); g = ok >= 0
        t = front[ok[g]]; q = pt[g]; a_, b_, c_ = P[t[:, 0]], P[t[:, 1]], P[t[:, 2]]; n_ = np.cross(b_ - a_, c_ - a_); nn = (n_ ** 2).sum(1) + 1e-18; wb = (np.cross(q - a_, c_ - a_) * n_).sum(1) / nn; wc = (np.cross(b_ - a_, q - a_) * n_).sum(1) / nn; wb, wc = np.clip(wb, 0, 1), np.clip(wc, 0, 1); wa = np.clip(1 - wb - wc, 0, 1); col = C[t[:, 0]] * wa[:, None] + C[t[:, 1]] * wb[:, None] + C[t[:, 2]] * wc[:, None]; no = N[t[:, 0]] * wa[:, None] + N[t[:, 1]] * wb[:, None] + N[t[:, 2]] * wc[:, None]; no /= np.linalg.norm(no, axis=1, keepdims=True) + 1e-9
        px[g, :3] = lin(col[:, :3]) * np.clip(1 + .42 * (no[:, 1] - w[1]), .62, 1.3)[:, None]; px[g, 3] = 1; im = px.reshape(H, 2, W, 2, 4).sum((1, 3)); cover = im[..., 3] / 4; im[..., :3] = srgb(im[..., :3] / np.maximum(im[..., 3:], 1)); im[..., 3] = cover
        # as few faces as hold what is there: in squares, none where nothing lay
        bm = bmesh.new(); bm.faces.new([bm.verts.new((*p, 0)) for p in hull]); size = (2.4, 1.2) if bow else (.8, .8); step = [(hi[x] - lo[x]) / max(1, round((hi[x] - lo[x]) / size[x])) for x in (0, 1)]
        for x in (0, 1):
            for t in range(1, max(1, round((hi[x] - lo[x]) / size[x]))): co = [0, 0, 0]; no = [0, 0, 0]; co[x] = lo[x] + step[x] * t; no[x] = 1; bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=co, plane_no=no, dist=.02)
        lone, got, big = [], 0, 0
        for f in bm.faces:
            q = np.array([p.co[:2] for p in f.verts]); a0 = np.maximum(0, np.floor((q.min(0) - lo) / (hi - lo) * (W, H))).astype(int); a1 = np.ceil((q.max(0) - lo) / (hi - lo) * (W, H)).astype(int); r = cover[a0[1]:max(a1[1], a0[1] + 1), a0[0]:max(a1[0], a0[0] + 1)]
            if not r.size or r.sum() < .10 * f.calc_area() * fine * fine: lone.append(f)
            else: got += r.sum() / fine ** 2; big += f.calc_area()
        if got < .42 * big or got < least * .6: bm.free(); free[k] = False; continue
        bmesh.ops.delete(bm, geom=lone, context='FACES')
        if not bow: bmesh.ops.dissolve_limit(bm, angle_limit=.01, use_dissolve_boundaries=False, verts=bm.verts[:], edges=bm.edges[:])
        bmesh.ops.triangulate(bm, faces=bm.faces[:]); bm.verts.index_update(); V = np.array([p.co[:2] for p in bm.verts]); t_ = np.array([[p.index for p in f.verts] for f in bm.faces]); bm.free()
        z = np.cross(V[t_[:, 1]] - V[t_[:, 0]], V[t_[:, 2]] - V[t_[:, 0]]); t_ = np.where((z > 0)[:, None], t_[:, ::-1], t_)          # (the game's faces turn with the clock)
        rest = np.nonzero(free & ((up > .5) | (up > -.15) & flat))[0]; e = at(P[T[rest]]); rest = rest[(np.abs(e[..., 2] - height(e.reshape(-1, 3)).reshape(-1, 3)) < slab * 2.1).all(1)]; e = at(mid[rest]); hn = np.roll(hull, -1, 0) - hull; ins = np.ones(len(e), bool)
        for x in range(len(hull)): ins &= hn[x, 0] * (e[:, 1] - hull[x, 1]) - hn[x, 1] * (e[:, 0] - hull[x, 0]) > -.03
        inn = np.unique(np.concatenate([inn, rest[ins & (A[rest] < .3)]])); free[inn] = False; free[k] = False; own[inn[up[inn] > .5]] = True; out.append((inn, V[:, :1] * u + V[:, 1:] * v + w * height(V)[:, None], t_, w, (V - lo) / (hi - lo) * (W, H), im))
    return out

def outline(X):
    """the hull about them, without corners that stand out less than four centimetres"""
    X = np.unique(np.round(X, 3), axis=0); X = X[np.lexsort((X[:, 1], X[:, 0]))]
    def half(X):
        H = []
        for p in X:
            while len(H) > 1 and (H[-1][0] - H[-2][0]) * (p[1] - H[-2][1]) - (H[-1][1] - H[-2][1]) * (p[0] - H[-2][0]) <= 0: H.pop()
            H.append(p)
        return H
    H = half(X)[:-1] + half(X[::-1])[:-1]
    while len(H) > 3:
        s = [abs((H[i - 2][0] - H[i][0]) * (H[i - 1][1] - H[i][1]) - (H[i - 2][1] - H[i][1]) * (H[i - 1][0] - H[i][0])) / (np.linalg.norm(H[i - 2] - H[i]) + 1e-9) for i in range(len(H))]; i = int(np.argmin(s))
        if s[i] > .04: break
        H.pop(i - 1)
    return np.array(H)
def area2(H): x, y = H[:, 0], H[:, 1]; return abs((x * np.roll(y, -1) - y * np.roll(x, -1)).sum()) / 2

def lumps(P, T):
    """which piece each face belongs to, by the corners they share"""
    key = np.unique(np.round(P / .002).astype(int), axis=0, return_inverse=True)[1].ravel(); g = np.arange(key.max() + 1); f = key[T]
    while True:
        l = g[f].min(1); h = g.copy(); [np.minimum.at(h, f[:, i], l) for i in range(3)]; h = h[h]
        if (h == g).all(): return g[f[:, 0]]
        g = h

def together(P, d):
    """corners nearer than d to one another are one, in the middle of them"""
    bm = bmesh.new(); V = [bm.verts.new(p) for p in P]; bm.verts.index_update(); m = bmesh.ops.find_doubles(bm, verts=bm.verts[:], dist=d)['targetmap']; g = np.arange(len(P))
    for a, b in m.items(): g[a.index] = b.index
    bm.free()
    for _ in range(4): g = g[g]
    n = np.bincount(g, minlength=len(P)); return np.stack([np.bincount(g, P[:, k], len(P)) / np.maximum(n, 1) for k in range(3)], 1)[g]

def fewer(P, N, C, T, small=.10, turn=9., step=.07, one=.06):
    """the rest: pieces no larger than a point go, and faces that lie in one with the same colour are one"""
    if not len(T): return P[:0], N[:0], C[:0], T
    L = lumps(P, T); keep = np.ones(len(T), bool)
    for l in np.unique(L):
        k = L == l; q = P[T[k]].reshape(-1, 3); s = np.sort(np.ptp(q, axis=0))
        if s[2] < .22 or s[1] < small * .6 and s[2] < 1.2 or areas(P, T[k]).sum() < .03: keep[k] = False
    T = T[keep]
    if not len(T): return P[:0], N[:0], C[:0], T
    fc = srgb(lin(C[T][:, :, :3]).mean(1)); P0 = P; u = np.unique(T); P = P.copy(); P[u] = together(P[u], one); k = areas(P, T) > 2e-4; T, fc = T[k], fc[k]
    if not len(T): return P[:0], N[:0], C[:0], T
    bm = bmesh.new(); lay = bm.faces.layers.int.new('src'); key, inv = np.unique(np.round(P / .002).astype(int), axis=0, return_inverse=True); inv = inv.ravel(); first = np.zeros(len(key), int); first[inv[::-1]] = np.arange(len(P))[::-1]; V = [bm.verts.new(P[i]) for i in first]
    for i, t in enumerate(T):
        a = [V[inv[q]] for q in t]
        if a[0] is a[1] or a[1] is a[2] or a[0] is a[2]: continue
        try: bm.faces.new(a)[lay] = i
        except ValueError:          # a board so thin that its two sides are one: both are kept
            o = bm.faces.get(a)
            if o and N[T[o[lay]]].mean(0) @ N[T[i]].mean(0) < -.2:
                try: bm.faces.new([bm.verts.new(q.co) for q in a])[lay] = i
                except ValueError: pass
    for e in bm.edges:
        if len(e.link_faces) == 2: a, b = (f[lay] for f in e.link_faces); e.seam = bool(np.abs(fc[a] - fc[b]).max() > step)
        else: e.seam = True
    bmesh.ops.dissolve_limit(bm, angle_limit=math.radians(turn), use_dissolve_boundaries=False, verts=bm.verts[:], edges=bm.edges[:], delimit={'SEAM'}); bmesh.ops.triangulate(bm, faces=bm.faces[:])
    # corners anew: each face its own way and the mean colours that lay on it, shared where they are the same
    p, n, c, t = [], [], [], []; had = {}; cen = P[T].mean(1); fn = N[T].mean(1); fn /= np.linalg.norm(fn, axis=1, keepdims=True) + 1e-9
    from mathutils.kdtree import KDTree
    kd = KDTree(len(P)); [kd.insert(q, i) for i, q in enumerate(P)]; kd.balance()
    for f in bm.faces:
        i = f[lay]; w = fn[i]; g = np.array(f.normal); w = g * (1 if g @ w >= 0 else -1); r = []
        for v in f.verts:
            near = [j for _, j, d in kd.find_range(v.co, .003)] or [kd.find(v.co)[1]]; s = [abs(C[j, :3] - fc[i]).max() - .3 * (N[j] @ w) for j in near]; j = near[int(np.argmin(s))]; k = (tuple(np.round(v.co, 3)), tuple(np.round(w, 1)), j)
            if k not in had: had[k] = len(p); p.append(tuple(v.co)); n.append(w); c.append(C[j])
            r.append(had[k])
        a, b, d = (np.array(p[q]) for q in r); r = r if np.cross(b - a, d - a) @ w < 0 else r[::-1]; t.append(r)          # (the game's faces turn with the clock)
    bm.free(); return np.array(p), np.array(n), np.array(c), np.array(t, int)

def plain(name, near, others, R, **k):
    P, N, C, T = near; was = len(T); whole = T; T = T[seen(P, N, T, others)]; mid = len(T); S = sheets(P, N, C, T, whole, R, **k); left = np.ones(len(T), bool); out = []
    for n, (inn, p, t, w, uv, im) in enumerate(S): left[inn] = False; out.append((p, np.tile(w, (len(p), 1)), np.ones((len(p), 4)), t, uv, n))
    q = fewer(P, N, C, T[left]); out.append((*q, np.zeros((len(q[0]), 2)), -1)); at = 0; L = [[], [], [], [], [], []]
    for p, n, c, t, uv, s in out:
        if not len(t): continue
        for l, x in zip(L, (p, n, c, t + at, uv, np.full(len(p), s))): l.append(x)
        at += len(p)
    if not at: print('PLAIN %-28s is too small: it stays as it is' % name); return None, None
    L = [np.concatenate(q) for q in L]; print('PLAIN %-28s %5d faces, %5d of them seen, %d sheets (%d), now %4d' % (name, was, mid, len(S), sum(len(q[2]) for q in S), len(L[3])), flush=True); return L, [q[5] for q in S]

def lost(near, L, ims, others=(), step=.22):
    """what an eye would miss of it: along ten ways, on a net of rays, those that met it and now go past, or passed it and now meet something, or find another colour. (the share of them, the worst way; the largest hole or stain, in square metres: only what is whole two thirds of a metre across counts)"""
    P, N, C, T = near; p, n, c, t, uv, sh = L; tree = lambda P, T: BVHTree.FromPolygons([Vector(q) for q in P], T.tolist()); a, b, more = tree(P, T), tree(p, t), [tree(*o) for o in others]; faces = lambda P, T: -np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]]); way, own = faces(p, t), faces(P, T); mid = (P.min(0) + P.max(0)) / 2; big = np.linalg.norm(P.max(0) - P.min(0)) / 2 + .1; share, hole = 0., 0.
    def colour(P, C, t, q): A, B, D = P[t]; n = np.cross(B - A, D - A); k = n @ n + 1e-18; x, y = np.cross(q - A, D - A) @ n / k, np.cross(B - A, q - A) @ n / k; return C[t[0]] * (1 - x - y) + C[t[1]] * x + C[t[2]] * y
    for k in range(10):
        e = .22 if k < 8 else .85; g = k * math.pi / 4 + .3; w = np.array([math.cos(g) * math.cos(e), math.sin(e), math.sin(g) * math.cos(e)]); u = np.cross((0, 1, 0), w); u /= np.linalg.norm(u); v = np.cross(w, u); d = Vector(-w); G = np.arange(-big, big, step); bad, both, off, had = np.zeros((len(G), len(G)), bool), np.zeros((len(G), len(G), 1)), np.zeros((len(G), len(G), 3)), 0
        for x, gx in enumerate(G):
            for y, gy in enumerate(G):
                o = mid + u * gx + v * gy + w * big * 1.5; O = Vector(o); h = a.ray_cast(O, d); q, got, at = o, None, 0.
                while h[0] is not None and own[h[2]] @ w <= 0: at += h[3] + .002; h = a.ray_cast(O + d * at, d)          # (a face's back is not drawn)
                near_ = at + h[3] if h[0] is not None else 1e9
                for _ in range(12):
                    r = b.ray_cast(Vector(q), d)
                    if r[0] is None: break
                    i = r[2]; q = np.array(r[0]) - w * .002
                    if way[i] @ w <= 0: continue
                    z = sh[t[i, 0]]
                    if z < 0: got = colour(p, c, t[i], np.array(r[0]))[:3]; break
                    s = colour(p, uv, t[i], np.array(r[0])); im = ims[int(z)]; m = im[min(max(int(s[1]), 0), im.shape[0] - 1), min(max(int(s[0]), 0), im.shape[1] - 1)]
                    if m[3] > .45: got = m[:3]; break
                if h[0] is None and got is None: continue
                at = min(near_, np.linalg.norm(q - o) if got is not None else 1e9)
                if any(f[0] is not None and f[3] < at + .05 for f in (m.ray_cast(O, d) for m in more)): continue
                had += 1; bad[x, y] = (h[0] is None) != (got is None)
                if not bad[x, y]: both[x, y] = 1; off[x, y] = got - colour(P, C, T[h[2]], np.array(h[0]))[:3]
        if had < 30: continue
        round_ = lambda q: sum(np.roll(q, (x, y), (0, 1)) for x in (-1, 0, 1) for y in (-1, 0, 1)); bad |= both[..., 0].astype(bool) & (np.abs(round_(off) / np.maximum(round_(both), 1)).mean(2) > .11)          # (one shingle lighter than the next is no stain)
        z = round_(bad.astype(int)) == 9
        share = max(share, bad.sum() / had); hole = max(hole, z.sum() * step * step)
    return share, hole

if __name__ == '__main__':
    a = sys.argv[sys.argv.index('--') + 1:]; src, dst = a[:2]; names = [l.strip() for l in open(a[2])] if os.path.exists(a[2]) else a[2].split(','); names = [n for n in names if n]; os.makedirs(dst, exist_ok=True); have = {f.split('.')[0] for f in os.listdir(src) if f.endswith('.bin')}
    if len(a) > 3: i, of = map(int, a[3].split('/')); names = names[i::of]
    level = lambda n: read(src + '/%s.%d.bin' % (n, 1 if os.path.exists(src + '/%s.1.bin' % n) else 0))
    def mates(n):          # what stands about it always: a house's roof, a roof's house
        body, cover = n.rsplit('_', 1) if n.rsplit('_', 1)[-1] in COVERS else (n, None); return cover, [(q[0], q[3]) for q in (level(m) for m in ([body] if cover else [m for m in ('%s_%s' % (n, c) for c in COVERS) if m in have][:1]) if m in have)]
    if len(a) > 4:          # ... check: only how much each that is made has lost
        for n in names:
            if os.path.exists(dst + '/%s.npz' % n): d = np.load(dst + '/%s.npz' % n); print('LOST %-28s %.3f %.2f' % (n, *lost(level(n), [d[k] for k in ('P', 'N', 'C', 'T', 'uv', 'sh')], [d['im%d' % i] / 255. for i in range(int(d['n']))], mates(n)[1])), flush=True)
        sys.exit()
    for n in names:
        cover, others = mates(n)
        kind = dict(bow=.18, like=.8) if cover else dict(slab=.2, like=.7) if n.startswith('bStoneW') else dict(like=.5, least=.35) if n.startswith('bWattle') else {}
        best = None; had = level(n)
        for x, more in enumerate(({}, dict(like=.7, slab=.2), dict(like=.93, least=1.2))):          # what comes out with a hole in it is tried in other ways, and goes without if none is whole
            q, ims = plain(n, had, others, np.random.RandomState(7 + x), **{**kind, **more})
            if q is None: break
            l = lost(had, q, ims, others)
            if best is None or l[1] < best[0][1]: best = l, q, ims
            if l[1] <= FAULT: break
        if best is None: continue
        (share, hole), q, ims = best; print('LOST  %-28s %.3f %.2f%s' % (n, share, hole, '' if hole <= WORST else '   left as it is'), flush=True)
        if hole > WORST: continue
        P, N, C, T, uv, sh = q; np.savez_compressed(dst + '/%s.npz' % n, P=P, N=N, C=C, T=T, uv=uv, sh=sh, n=len(ims), **{'im%d' % i: np.clip(np.round(q * 255), 0, 255).astype('u1') for i, q in enumerate(ims)})

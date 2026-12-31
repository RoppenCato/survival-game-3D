"""The hand's own lines on things that stood bare (T106, 2026-12-31): a barrel's staves and the boards of its head, short strokes along a fold, a grain or a clay wall. A shape of ours carries no picture, only a colour at every
corner, so a broad face without such lines looks as if its picture were missing. Everything here goes on the near shape and, where it is broad, on the far one."""
from logs import *
from mathutils import Vector
from mathutils.bvhtree import BVHTree
rs = lambda seed: np.random.RandomState(int(seed) % (2 ** 31))
def slivers(s, n, way, long=(.10, .30), w=(.004, .010), shade=(.55, .74), seed=0, keep=None, lift=.0035, light=0.0, bright=(1.12, 1.28)):
    """n thin strokes over a skin, each with the lie of the face it is on. way(p, N): along what; keep(p, N) -> bool; light: how many of them are lighter than the ground instead of darker, and bright: how much"""
    R = rs(seed + 301); P, F_ = s.p, s.f; s.n is None and s.normals(); g = np.cross(P[F_[:, 1]] - P[F_[:, 0]], P[F_[:, 2]] - P[F_[:, 0]]); a = np.linalg.norm(g, axis=1); N = g / (a[:, None] + 1e-12); N = N * np.where((N * s.n[F_].mean(1)).sum(1) < 0, -1, 1)[:, None]; mid = P[F_].mean(1); a = a * (keep(mid, N) if keep else 1.0)
    if a.sum() <= 0: return None
    i = R.choice(len(a), n, p=a / a.sum()); u, v = R.rand(n), R.rand(n); q = u + v > 1; u, v = np.where(q, 1 - u, u), np.where(q, 1 - v, v); p = P[F_[i, 0]] * (1 - u - v)[:, None] + P[F_[i, 1]] * u[:, None] + P[F_[i, 2]] * v[:, None]; c = s.c[F_[i, 0]] * (1 - u - v)[:, None] + s.c[F_[i, 1]] * u[:, None] + s.c[F_[i, 2]] * v[:, None]; m = N[i]
    d = np.broadcast_to(np.asarray(way(p, m), float), p.shape) + R.normal(0, .06, (n, 3)); d = d - m * (d * m).sum(1, keepdims=True); d /= np.linalg.norm(d, axis=1, keepdims=True) + 1e-9; e = np.cross(m, d); l = R.uniform(*long, n)[:, None] / 2; h = R.uniform(*w, n)[:, None] / 2; b = R.normal(0, .06, (n, 1)) * l
    # both ends are laid back on the skin, or a stroke stands off a round one
    t = BVHTree.FromPolygons(P.tolist(), F_.tolist()); Q = np.stack([p - d * l, p + e * (h + b), p + d * l, p - e * (h - b)], 1).reshape(-1, 3)
    for j, x in enumerate(Q):
        k, kn, _, _ = t.find_nearest(Vector(x)); k = np.array(k); kn = np.array(kn); kn = -kn if kn @ m[j // 4] < 0 else kn; Q[j] = k + kn * lift
    o = Skin(Q, (np.arange(n)[:, None, None] * 4 + np.array([(0, 3, 1), (1, 3, 2)])[None]).reshape(-1, 3)); f = np.cross(Q[o.f[:, 1]] - Q[o.f[:, 0]], Q[o.f[:, 2]] - Q[o.f[:, 0]]); bad = (f * np.repeat(m, 2, 0)).sum(1) < 0; o.f[bad] = o.f[bad][:, ::-1]
    o.n = np.repeat(m, 4, 0); k = np.where(R.rand(n) < light, R.uniform(*bright, n), R.uniform(*shade, n)); o.c = np.repeat(np.clip(c * k[:, None], 0, 1), 4, 0); return o
def barked(s, n, seed, axis=(0, 0, 1), light=.3):
    """the cracks of a log's bark along it, some ridges between them lighter; its sawn ends are left alone"""
    A = np.array(axis, float); A /= np.linalg.norm(A); return slivers(s, n, lambda p, N: A, (.05, .20), (.005, .014), (.40, .62), seed, lambda p, N: np.abs(N @ A) < .6, light=light)
def grained(s, n, seed, axis, up=(0, 0, 1)):
    """the grain and the splits of boards seen from above"""
    A, U = np.array(axis, float), np.array(up, float); return slivers(s, n, lambda p, N: A, (.10, .55), (.004, .010), (.52, .74), seed, lambda p, N: N @ U > .5, light=.25)
def facing(s):
    """every face turned the way its corners' normals look"""
    g = np.cross(s.p[s.f[:, 1]] - s.p[s.f[:, 0]], s.p[s.f[:, 2]] - s.p[s.f[:, 0]]); b = (g * s.n[s.f].mean(1)).sum(1) < 0; s.f[b] = s.f[b][:, ::-1]; return s
def staved(prof, n, pal, seed, gap=.007, inside=None, tone=(.86, 1.12), joints=True):
    """a wall of staves, each in its own shade, a dark joint laid over every seam: prof (radius, height) up its outer side; inside: the same down its inner side, for an open tub. The staves lie edge to edge with
    the same normals there: where two faces of a thing part at a seam, the drawn line (a shell pushed out along the normals) breaks up in dots."""
    R = rs(seed + 311); pal = np.array([hx(q) for q in pal]); L = []; w = R.uniform(.8, 1.2, n); e = np.cumsum(np.append(0, w)) / w.sum() * 6.2832
    for pr, sg in ((prof, 1), (inside, -1)):
        if not pr: continue
        r, z = np.array(pr, float).T; m = len(r); A = np.stack([e[:-1], (e[:-1] + e[1:]) / 2, e[1:]], 1); k = 3; c = pal[R.randint(len(pal), size=n)] * R.uniform(*tone, n)[:, None] * (1 if sg > 0 else .72); T = np.linspace(0, 1, m) if sg > 0 else np.linspace(1, 0, m); slope = np.gradient(r) / (np.abs(np.gradient(z)) + 1e-6) * sg
        N = np.stack([np.cos(A)[:, :, None].repeat(m, 2), np.sin(A)[:, :, None].repeat(m, 2), np.broadcast_to(-slope, (n, k, m))], -1) * V(sg, sg, 1); N = (N / np.linalg.norm(N, axis=-1, keepdims=True)).reshape(-1, 3)
        P = np.stack([np.cos(A)[:, :, None] * r, np.sin(A)[:, :, None] * r, np.broadcast_to(z, (n, k, m))], -1); grain = 1 + .16 * (noise(A[:, :, None] * 40 + seed, z * 1.3) - .5); C = c[:, None, None] * np.array([.97, 1.05, .97])[None, :, None, None] * grain[..., None] * (.80 + .22 * ss(0, .22, T))[None, None, :, None]
        a, b = np.meshgrid(np.arange(k - 1), np.arange(m - 1), indexing='ij'); q = (a * m + b).ravel(); f = np.concatenate([np.stack([q, q + m, q + m + 1], 1), np.stack([q, q + m + 1, q + 1], 1)]); s = Skin(P.reshape(-1, 3), (np.arange(n)[:, None, None] * k * m + f[None]).reshape(-1, 3)); s.n = N; s.c = np.clip(C.reshape(-1, 3), 0, 1); L.append(facing(s))
        if not joints: continue          # from afar the staves' own shades do
        j = np.stack([e[:-1] - gap / 2 / r.max(), e[:-1] + gap / 2 / r.max()], 1); J = np.stack([np.cos(j)[:, :, None] * (r + .003 * sg), np.sin(j)[:, :, None] * (r + .003 * sg), np.broadcast_to(z, (n, 2, m))], -1); q = np.arange(m - 1); f = np.concatenate([np.stack([q, q + m, q + m + 1], 1), np.stack([q, q + m + 1, q + 1], 1)]); d = Skin(J.reshape(-1, 3), (np.arange(n)[:, None, None] * 2 * m + f[None]).reshape(-1, 3)); d.n = N.reshape(n, k, m, 3)[:, [0, 0]].reshape(-1, 3); d.c = np.tile(pal.mean(0) * .40, (len(d.p), 1)); L.append(facing(d))
    return join(L)
def headboards(r, z, n, pal, seed, up=1, turn=0.0, grain=True):
    """the round head of a barrel, laid of n boards"""
    R = rs(seed + 321); pal = np.array([hx(q) for q in pal]); e = np.linspace(-r, r, n + 1); L = [lathe([(.001, z - .002 * up), (r, z - .002 * up)], 16, pal.mean(0) * .36)]; L[0].n = np.tile(V(0, 0, up), (len(L[0].p), 1)); c_, s_ = math.cos(turn), math.sin(turn)
    if (np.cross(L[0].p[L[0].f[0, 1]] - L[0].p[L[0].f[0, 0]], L[0].p[L[0].f[0, 2]] - L[0].p[L[0].f[0, 0]])[2]) * up < 0: L[0].f = L[0].f[:, ::-1]
    for a, b in zip(e[:-1], e[1:]):
        y = np.linspace(a + .005, b - .005, 4); x = np.sqrt(np.maximum(0, r * r - y * y)); p = np.concatenate([np.stack([-x, y], 1), np.stack([x, y], 1)]); i = np.arange(3); s = Skin(np.stack([p[:, 0] * c_ - p[:, 1] * s_, p[:, 0] * s_ + p[:, 1] * c_, np.full(8, z + .001 * up)], 1), np.concatenate([np.stack([i, i + 4, i + 5], 1), np.stack([i, i + 5, i + 1], 1)])); s.f = s.f if up > 0 else s.f[:, ::-1]; s.n = np.tile(V(0, 0, up), (8, 1)); s.c = np.clip(np.tile(pal[R.randint(len(pal))] * R.uniform(.88, 1.12), (8, 1)) * R.uniform(.95, 1.05, (8, 1)), 0, 1); L.append(s)
    q = join(L[1:]); return join(L + [k for k in (slivers(q, n * 3, lambda p, N: V(c_, s_, 0), (.06, .20), (.003, .006), seed=seed) if grain else None,) if k is not None])

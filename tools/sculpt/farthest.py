"""A tree's farthest shape (`<name>.far`, shown from 165 m on), made of its far one: the bole and the limbs with few corners, and the leaves gathered into lumps that lie where they lie,
as large and as long as they are and with their colours, so that the crown keeps its own outline. It was a stick with one ball on it.
  blender --background --factory-startup --python tools/sculpt/farthest.py -- <folder for the .glb> <stem of trees.py's pieces> [<stem of another set> ..]
Then tools/art/to_shapes.gd, which also gives each lump the twig it closes on in winter."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import math
import numpy as np
from out import *
import pieces_glb as PG
import far as FA
from ch1kit import weld
lin = lambda c: np.where(c <= .04045, c / 12.92, ((np.maximum(c, 0) + .055) / 1.055) ** 2.4)
srgb = lambda c: np.where(c <= .0031308, c * 12.92, 1.055 * np.maximum(c, 1e-9) ** (1 / 2.4) - .055)
MAKE = dict(oak=(34, 1.35, .10, 1.80, 95, .58), elm=(36, 1.45, .10, 1.80, 100, .68), birch=(25, 1.3, .035, 1.80, 80, .27), pine=(0, 2.2, .09, 0, 125, .36), oldPine=(16, 2.2, .09, 1.80, 75, .65))      # how many lumps; how long a length of limb; the thinnest that is kept; how far a lump reaches against the spread of its leaves; how many single sprays, and how large (m2)
EIGHT = np.array([(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)], float); FACES = np.array([(0, 2, 4), (2, 1, 4), (1, 3, 4), (3, 0, 4), (2, 0, 5), (1, 2, 5), (3, 1, 5), (0, 3, 5)])
def parts(p, c, w, f):
    """the leaves' faces and the wood's: a leaf is green and goes with the wind"""
    g = (c[:, 1] > np.maximum(c[:, 0], c[:, 2]) * 1.02) & (w > .12); l = g[f].all(1); return f[l], f[~l]
def gathered(P, A, k, R):
    """k middles of the leaves, the large ones counting for more"""
    M = P[R.choice(len(P), k, False, A / A.sum())]
    for _ in range(25): J = ((P[:, None] - M[None]) ** 2).sum(2).argmin(1); s = np.bincount(J, A, k); M = np.where(s[:, None] > 0, np.stack([np.bincount(J, A * P[:, i], k) for i in range(3)], 1) / np.maximum(s, 1e-9)[:, None], M)
    return M, J
def bones(p, c, f, step, least, sides=3):
    """bole and limbs as plain tubes: the wood is cut in lengths by the way back to its foot, over the skin; each piece of a length is a joint, tied to the one before it. least: thinner ones are left out"""
    W = Skin(p, f); W.c = c; W.w = np.zeros(len(p)); W = weld(W); P, F = W.p, W.f; C = lin(c[[((p - x) ** 2).sum(1).argmin() for x in P]]); E = np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]); E = np.concatenate([E, E[:, ::-1]]); l = np.linalg.norm(P[E[:, 0]] - P[E[:, 1]], axis=1); way = np.full(len(P), np.inf); way[P[:, 2] < P[:, 2].min() + .5] = 0; J = []      # J: middle, thickness, colour, the joint before
    while True:
        while True:
            w = way.copy(); np.minimum.at(w, E[:, 1], way[E[:, 0]] + l)
            if np.allclose(w, way, equal_nan=True): break
            way = w
        out = np.isinf(way)
        if not out.any(): break
        q = np.nonzero(out)[0]; h = np.nonzero(~out)[0]; h = h[np.random.RandomState(1).permutation(len(h))[:1500]]; d = ((P[q][:, None] - P[h][None]) ** 2).sum(2); i = d.min(1).argmin(); way[q[i]] = way[h[d[i].argmin()]] + math.sqrt(d[i].min())      # a loose limb grows from what is nearest to it
    k = (way / step).astype(int); g = np.arange(len(P)); same = k[E[:, 0]] == k[E[:, 1]]; e = E[same]
    while True:
        h = g.copy(); np.minimum.at(h, e[:, 1], g[e[:, 0]]); h = h[h]
        if (h == g).all(): break
        g = h
    U = {}
    for r in np.unique(g):
        o = np.nonzero(g == r)[0]; m = P[o].mean(0); A = np.linalg.eigvalsh(np.cov((P[o] - m).T) + np.eye(3) * 1e-9) if len(o) > 3 else np.zeros(3); U[r] = [m, math.sqrt(max(A[0] + A[1], 0)), C[o].mean(0), int(k[o[0]]), None, o]
    for r, u in U.items():
        b = [(q, v) for q, v in U.items() if v[3] == u[3] - 1]; u[4] = min(b, key=lambda x: ((x[1][0] - u[0]) ** 2).sum())[0] if b else None
    L = []; foot = max(u[1] for u in U.values() if u[4] is None)
    for r, u in U.items():
        if u[1] < least or u[4] is None and u[1] < foot * .6: continue
        v = U[u[4]] if u[4] is not None else [u[0] * (1, 1, 0) - (0, 0, .15), u[1] * 1.15, u[2]]      # a bole stands in the ground; the ends of the roots are left out
        d = u[0] - v[0]; n = np.linalg.norm(d)
        if n < 1e-3 or n > step * 3: continue
        d /= n; x = np.cross(d, (0, 0, 1) if abs(d[2]) < .9 else (1, 0, 0)); x /= np.linalg.norm(x); y = np.cross(d, x); N = np.stack([x * math.cos(t) + y * math.sin(t) for t in np.arange(sides) * 2 * math.pi / sides]); r0, r1 = min(v[1], u[1] * 1.7), u[1]; i = np.arange(sides); j = (i + 1) % sides; t = Skin(np.concatenate([v[0] - d * r0 * .3 + N * r0 * 1.2, u[0] + d * r1 * .3 + N * r1 * 1.2]), np.concatenate([np.stack([i, j, j + sides], 1), np.stack([i, j + sides, i + sides], 1)])); t.n = np.concatenate([N, N]); t.c = np.clip(srgb(np.repeat(np.stack([v[2], u[2]]), sides, 0)), 0, 1); t.w = np.zeros(sides * 2); L.append(t)
    return L
def skirts(m, A, C, R, tier=1.0, arms=5):
    """a spruce: a ragged skirt for each tier of boughs, as wide each way as the boughs are there"""
    top = m[:, 2].max(); low = m[:, 2].min(); L = []; z = low + tier * .5
    while z < top - .15:
        o = np.abs(m[:, 2] - z) < tier * .75
        if o.sum() > 5:
            q = m[o]; a = np.arctan2(q[:, 1], q[:, 0]); r = np.hypot(q[:, 0], q[:, 1]); all_ = np.percentile(r, 88); t = (np.arange(arms * 2) + R.rand()) * math.pi / arms; w = np.array([np.percentile(r[k], 92) if (k := np.abs((a - x + math.pi) % (2 * math.pi) - math.pi) < .5).sum() > 4 else all_ for x in t]); w = np.minimum(w, all_ * 1.25) * np.where(np.arange(arms * 2) % 2, .45, .80); zz = z - tier * .62 + np.where(np.arange(arms * 2) % 2, tier * .22, 0) + R.uniform(-.06, .06, arms * 2)
            p = np.concatenate([np.stack([np.cos(t) * w, np.sin(t) * w, zz], 1), [(0, 0, min(z + tier * 1.05, top + .1))]]); i = np.arange(arms * 2); f = np.stack([i, (i + 1) % (arms * 2), np.full(arms * 2, arms * 2)], 1); s = Skin(p, f); up = .75; s.n = np.concatenate([np.stack([np.cos(t) * .66, np.sin(t) * .66, np.full(arms * 2, up)], 1), [(0, 0, 1.)]]); c = (C[o] * A[o][:, None]).sum(0) / A[o].sum(); s.c = np.clip(srgb(np.concatenate([np.repeat([c * .80], arms * 2, 0), [c * .50]])), 0, 1); s.w = np.full(arms * 2 + 1, .5); L.append(s)
        z += tier * (1.0 if z < low + (top - low) * .7 else .8)
    return L
def sprays(q, m, A, N, C, k, area, R, shade=1.0):
    """k of the leaves themselves, each grown to `area`, of those that are seen and spread evenly: they break the outline and the smooth sides, so that the tree looks no other than the one it takes over from at 165 m"""
    long_ = np.stack([np.linalg.norm(q[:, i] - q[:, i - 1], axis=1) for i in range(3)], 1).max(1); fit = A > long_ ** 2 * .07      # a leader or a thin blade, grown, is a thorn
    v = np.nonzero((FA.seen(m, A) > .35) & fit)[0]; v = v if len(v) > k * 2 else np.nonzero(fit)[0]; v = v[R.permutation(len(v))[:2500]]; pick = [v[0]]; d = ((m[v] - m[v[0]]) ** 2).sum(1)
    while len(pick) < min(k, len(v)): i = d.argmax(); pick.append(v[i]); d = np.minimum(d, ((m[v] - m[v[i]]) ** 2).sum(1))
    o = np.array(pick); x = m[o][:, None] + (q[o] - m[o][:, None]) * np.sqrt(area * R.uniform(.6, 1.5, len(o)) / np.maximum(A[o], 1e-6))[:, None, None]; x[:, :, 2] = np.minimum(x[:, :, 2], m[:, 2].max()); s = Skin(x.reshape(-1, 3), np.arange(len(o) * 3).reshape(-1, 3)); s.n = np.repeat(N[o] / (np.linalg.norm(N[o], axis=1, keepdims=True) + 1e-9), 3, 0); s.c = np.clip(srgb(np.repeat(C[o] * shade, 3, 0)), 0, 1); s.w = np.full(len(s.p), .5); return s
def farthest(name, p, n, c, w, f):
    kind = name.split('_')[0]; k, step, least, reach, many, area = MAKE[kind]; R = np.random.RandomState(len(name) * 7 + int(name[-1])); lf, wf = parts(p, c, w, f); q = p[lf]; m = q.mean(1); A = np.linalg.norm(np.cross(q[:, 1] - q[:, 0], q[:, 2] - q[:, 0]), axis=1) / 2; C = lin(c)[lf].mean(1); u, i = np.unique(wf, return_inverse=True); W = bones(p[u], c[u], i.reshape(-1, 3), step, least)
    N = n[lf].mean(1); S = [sprays(q, m, A, N, C, many, area, R)]
    if kind == 'pine': L = skirts(m, A, C, R); return told(name, W, L + S, p)
    M, J = gathered(m, A, k, R); L = []; low, top = m[:, 2].min(), m[:, 2].max()
    for i in range(k):
        o = J == i
        if o.sum() < 3: continue
        a = np.repeat(A[o] / A[o].sum() / 3, 3); x = q[o].reshape(-1, 3); mid = (x * a[:, None]).sum(0); d = x - mid; e, V = np.linalg.eigh((d * a[:, None]).T @ d); r = np.maximum(np.sqrt(np.maximum(e, 0)) * reach, .16); V = V * np.sign(np.linalg.det(V)); s = Skin(mid + (EIGHT * r * R.uniform(.82, 1.18, (6, 1))) @ V.T, FACES.copy())
        own = (EIGHT / r) @ V.T; own /= np.linalg.norm(own, axis=1, keepdims=True); b = (N[o] * A[o][:, None]).sum(0); b /= np.linalg.norm(b) + 1e-9; s.n = own * .65 + b * .75; s.n /= np.linalg.norm(s.n, axis=1, keepdims=True); col = (C[o] * A[o][:, None]).sum(0) / A[o].sum() * (.72 + .24 * (mid[2] - low) / (top - low)); s.c = np.clip(srgb(col * (1 + .30 * own[:, 2:3])), 0, 1); s.w = np.full(6, .5); L.append(s)
    return told(name, W, L + S, p)
def told(name, W, L, p):
    s = join(W + L); print('FARTHEST', name, 'lumps', len(L), 'limbs', len(W), 'corners', len(s.p), 'faces', len(s.f), 'height %.2f, was %.2f' % (s.p[:, 2].max(), p[:, 2].max()), flush=True); return s
if __name__ == '__main__':
    a = sys.argv[sys.argv.index('--') + 1:]; os.makedirs(a[0], exist_ok=True)
    for stem in a[1:]:
        for name, l in PG.read(stem).items():
            if name.split('_')[0] in MAKE and len(l) > 1: s = farthest(name, *l[1][:5]); PG.write(os.path.join(a[0], name + '.far.glb'), name, [(s.p, s.n, s.c, s.w, s.f)], ['far'])

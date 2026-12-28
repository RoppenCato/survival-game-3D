"""A tree's far shape, made of its near one, so that nothing changes at the switch: the same bole and limbs with fewer corners, painted with
the mean of what the near ones have there; the same leaves on the same places, or every so-and-so-many of them, larger by as much as is left out."""
import numpy as np
from out import *
import out as OU
from mathutils.kdtree import KDTree
from ch1kit import weld
lin = lambda c: np.where(c <= .04045, c / 12.92, ((np.maximum(c, 0) + .055) / 1.055) ** 2.4)
srgb = lambda c: np.where(c <= .0031308, c * 12.92, 1.055 * np.maximum(c, 1e-9) ** (1 / 2.4) - .055)
def wood_of(s, tris):
    """fewer corners; each takes the mean paint and face of all that lay nearest to it, and more than half of the nearest one's own, or the clefts of the bark are wiped away"""
    s = join(s) if isinstance(s, list) else s
    if s.n is None: s.normals()
    r = weld(s).thin(tris); r.normals(); t = KDTree(len(r.p)); [t.insert(p, i) for i, p in enumerate(r.p)]; t.balance()
    J = np.array([t.find(p)[1] for p in s.p]); k = np.bincount(J, minlength=len(r.p)).astype(float); q = lambda x: np.stack([np.bincount(J, x[:, i], len(r.p)) for i in range(x.shape[1])], 1) / np.maximum(k, 1)[:, None]
    t = KDTree(len(s.p)); [t.insert(p, i) for i, p in enumerate(s.p)]; t.balance(); I = np.array([t.find(p)[1] for p in r.p]); c = np.where(k[:, None] > 0, lerp(q(lin(s.c)), lin(s.c)[I], .6), lin(s.c)[I]); r.c = np.clip(srgb(c), 0, 1); r.w = s.w[I].copy(); m = q(s.n); m /= np.linalg.norm(m, axis=1, keepdims=True) + 1e-9; ok = (k > 2) & ((m * r.n).sum(1) > .5); r.n[ok] = m[ok]
    return r
def seen(P, A, v=.30):
    """how much of a leaf is seen from without, 0 to 1: the leaves lie as a mist in a net of cells, looked through 26 ways"""
    lo = P.min(0) - 2 * v; J = ((P - lo) / v).astype(int); G = np.zeros(J.max(0) + 3); np.add.at(G, tuple(J.T), A * .5 / v ** 2); o = np.zeros(len(P)); D = [np.array(d) for d in np.ndindex(3, 3, 3) if d != (1, 1, 1)]
    for d in D:
        d = d - 1; h = float(np.linalg.norm(d)); t = np.zeros(len(P)); q = J.copy()
        for _ in range(int(max(G.shape) / max(1, h)) + 1): q = q + d; ok = ((q >= 0) & (q < G.shape)).all(1); t[ok] += G[tuple(q[ok].T)] * h
        o += np.exp(-t) / len(D)
    return o
def leaves_of(rec, corners, four=False, blunt=.80, sway=1.0, seed=3, tip=1.06, cut=0.0):
    """rec: what the near leaves were (out.REC); corners: how many it may cost. Each a face of three corners, or of four; together they cover what the near ones cover. blunt: how long against that; a long thin one shows as a thorn. cut: they are twigs the shader cuts needles out of (out.sprigs), so much wider for what is cut away"""
    P, D, N, W, L, C = (np.concatenate([r[i] for r in rec]) for i in range(6)); A = W * L * np.concatenate([np.full(len(r[0]), r[6]) for r in rec]); n = len(P); e = [.90, 1.0, tip, 1.0] if four else [.98, tip, .98]; c = len(e); m = min(n, corners // c); R = np.random.RandomState(seed); pr = np.maximum(seen(P, A), .02); lo, hi = 0.0, 1e4
    for _ in range(60): k = (lo + hi) / 2; lo, hi = (k, hi) if np.clip(pr * k, 0, 1).sum() < m else (lo, k)      # what is seen is kept, small as it was; of what lies within the crown a few large ones stand for the rest
    pr = np.clip(pr * k, 0, 1); i = np.nonzero(R.rand(n) < pr)[0]; k = np.minimum(1 / pr[i], 5.0); k = k * A.sum() / (A[i] * k).sum() if (pr < 1).any() else k
    P, D, N, L, C, A = P[i], D[i], N[i], L[i], C[i], A[i] * k; D = D / (np.linalg.norm(D, axis=1, keepdims=True) + 1e-9); S = np.cross(D, N); S /= np.linalg.norm(S, axis=1, keepdims=True) + 1e-9; l = L * np.sqrt(k) * blunt; w = (2 * A / l)[:, None] * (cut or 1); P = P + D * (L - l)[:, None] * .48; l = l[:, None]; m = len(P); print('  leaves', n, '->', m, 'larger by', np.round(np.percentile(np.sqrt(k), [5, 25, 50, 75, 95]), 2), flush=True)
    if four: p = np.stack([P, P + D * l * .36 + S * w / 2, P + D * l, P + D * l * .36 - S * w / 2], 1); f = np.arange(m)[:, None] * 4; f = np.concatenate([f + [0, 1, 2], f + [0, 2, 3]])
    else: q = R.uniform(-.34, .34, (m, 1)); p = np.stack([P + D * l * (.10 + q * .4) + S * w / 2, P + D * l * 1.10 + S * w * q, P + D * l * (.10 - q * .4) - S * w / 2], 1); f = np.arange(m * 3).reshape(-1, 3)
    s = Skin(p.reshape(-1, 3), f); s.n = np.repeat(N / (np.linalg.norm(N, axis=1, keepdims=True) + 1e-9), c, 0); s.c = np.clip(np.repeat(C, c, 0) * np.tile(e, m)[:, None], 0, 1); s.w = np.full(len(s.p), float(sway)); s.uv = np.tile(np.array([(.01, .5), (.36, 1), (1, .5), (.36, 0)]), (m, 1)) if cut else None; return s
def above(s, z): return Skin_(s, s.f[(s.p[s.f][:, :, 2] > z).any(1)])
def Skin_(s, f): u, i = np.unique(f, return_inverse=True); r = Skin(s.p[u], i.reshape(-1, 3)); r.c, r.w, r.n = s.c[u], s.w[u], (s.n if s.n is not None else s.normals())[u]; return r
def far(wood, corners, **k):
    """wood: skins laid as they are, and (skin, faces) to be thinned; corners: what the whole tree may cost. Takes the leaves laid since OU.REC was emptied, and empties it"""
    w = join([wood_of(*q) if isinstance(q, tuple) else q for q in wood]); s = join([w, leaves_of(OU.REC, corners - len(w.p), **k)]); print('  wood', len(w.f), 'whole', len(s.p), len(s.f), flush=True); OU.REC.clear(); return s

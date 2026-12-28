"""Cloth that hangs as it is worn. Our garments are cut over a body with its arms out; what lies over the shoulders must be shaped with the arms down, where it is seen.
  M = arms_down()                     how every bone stands against its rest when he stands idle, the arms alone (z up, metres)
  X = settle(posed(P, W, M), ...)     a net of points let hang: its own weight, its own lengths, a body it lies on
  P = unposed(X, W, M)                back to where the bones expect it"""
import os
import numpy as np
from moves import Figure
C = np.array([[1, 0, 0, 0], [0, 0, 1, 0], [0, -1, 0, 0], [0, 0, 0, 1]], float)      # ours (z up) to the .glb's (y up)
def _mat(q, t):
    x, y, z, w = q; m = np.eye(4); m[:3, :3] = [[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)], [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)], [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]]; m[:3, 3] = t; return m
def arms_down(glb=None, clip='idle', only=('Shoulder', 'Arm', 'ForeArm', 'Hand')):
    f = Figure(glb or os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../game/models/people.glb')); tr = f.clips[clip]['tr']; o = {}; G = {}
    def world(i):
        if i in G: return G[i]
        up = world(f.par[i]) if f.par[i] >= 0 else np.eye(4); n = f.names[i]; here = np.linalg.inv(f.G0[f.par[i]]) @ f.G0[i] if f.par[i] >= 0 else f.G0[i]
        if any(n == s + k for s in ('Left', 'Right') for k in only) and i in tr and tr[i][0] is not None: here = _mat(tr[i][0][0], here[:3, 3])
        G[i] = up @ here; return G[i]
    for i in f.j['skins'][0]['joints']: o[f.names[i]] = np.linalg.inv(C) @ world(i) @ np.linalg.inv(f.G0[i]) @ C
    return o
def _blend(W, M):
    n = len(next(iter(W.values()))); B = np.zeros((n, 4, 4)); s = np.zeros(n)
    for k, w in W.items(): B += w[:, None, None] * M.get(k.replace('mixamorig:', ''), M['Spine2']); s += w
    return B / s[:, None, None]
def posed(P, W, M): B = _blend(W, M); return np.einsum('nij,nj->ni', B[:, :3, :3], P) + B[:, :3, 3]
def unposed(X, W, M): B = np.linalg.inv(_blend(W, M)); return np.einsum('nij,nj->ni', B[:, :3, :3], X) + B[:, :3, 3]
def settle(X, L, mask, pin, body, off=.012, steps=260, rounds=14, g=5.0, bend=.12, fold=.0):
    """X: where the net starts (rows, columns, 3); L: the net its lengths are taken from; mask: where there is cloth; pin: 0 to 1, how firmly a point stays; body: a Field it lies on;
    fold: from this row down no fold goes over itself (the columns stay in their order from side to side)"""
    X = X.copy(); X0 = X.copy(); V = np.zeros_like(X); w = np.where(mask, 1 - pin, 0.0); dt = 1 / 60; G = []
    def group(ax, step, k):
        for s in range(step * 2):
            a = [slice(None)] * 2; b = [slice(None)] * 2; m = X.shape[ax]; ia = np.array([i for i in range(m - step) if i % (step * 2) == s], int)
            if not len(ia): continue
            a[ax], b[ax] = ia, ia + step; a, b = tuple(a), tuple(b); ok = mask[a] & mask[b]
            if step == 2: c = list(a); c[ax] = ia + 1; ok = ok & mask[tuple(c)]
            G.append((a, b, np.linalg.norm(L[a] - L[b], axis=-1), ok * k))
    group(0, 1, 1.0); group(1, 1, 1.0); group(0, 2, bend); group(1, 2, bend)
    h = .006; E = np.eye(3) * h; m = mask.copy()
    def hold(Q):
        p = Q[m]; d = body.at(p) - off; k = d < 0
        if not k.any(): return
        q = p[k]; n = np.stack([body.at(q + e) - body.at(q - e) for e in E], 1); n /= np.linalg.norm(n, axis=1, keepdims=True) + 1e-9; p[k] = q - n * d[k][:, None]; Q[m] = p
    for s in range(steps):
        Y = X.copy(); V *= .965; V[..., 2] -= g * dt; X = X + V * dt * (w > 0)[..., None]
        for r in range(rounds):
            for a, b, l, k in G:
                d = X[b] - X[a]; n = np.linalg.norm(d, axis=-1) + 1e-9; t = w[a] + w[b]; c = np.where(t > 0, k * (n - l) / n / np.maximum(t, 1e-9), 0)[..., None] * d; X[a] += c * w[a][..., None]; X[b] -= c * w[b][..., None]
            if r % 4 == 3:
                if fold:
                    x = X[int(fold):, :, 0]; ok = mask[int(fold):, 1:] & mask[int(fold):, :-1]; lo = np.linalg.norm(L[int(fold):, 1:] - L[int(fold):, :-1], axis=-1) * .42; sg = np.sign(L[-1, np.nonzero(mask[-1])[0][-1], 0] - L[-1, np.nonzero(mask[-1])[0][0], 0]); e = np.where(ok, np.maximum(0, lo - sg * (x[:, 1:] - x[:, :-1])), 0) * .5 * sg; x[:, :-1] -= e; x[:, 1:] += e
                hold(X)
        X = np.where((pin > 0)[..., None], X + (X0 - X) * pin[..., None], X); hold(X); V = (X - Y) / dt; v = np.linalg.norm(V, axis=-1, keepdims=True); V *= np.minimum(1, .8 / np.maximum(v, 1e-9))
    return X

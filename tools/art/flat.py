"""Which shapes have large faces without any pattern, and which lose theirs too near (T106). Points are strewn over each shape as thick as the eye sees them; in every small square of its surface the
spread of light and dark and of the ways it faces is measured. A square with neither is bare; what is bare with bare neighbours all round is a face that "looks like it is missing texture".
  sh tools/run.sh bot=flat_dump out=<folder>/raw most=300 ; python tools/art/flat.py <folder>/raw <folder>/flat.json [names,...]"""
import json, sys, os
import numpy as np

raw, out = sys.argv[1], sys.argv[2]
only = sys.argv[3].split(",") if len(sys.argv) > 3 else None
kinds = json.load(open(raw + "/kinds.json"))
PX = 1440 / 2 / np.tan(np.radians(27))      # points of the picture for a metre at a metre
rng = np.random.default_rng(1)

def read(p):
    b = open(p, "rb").read(); at = 4; V, N, C, I = [np.zeros((0, 3), "f4")], [np.zeros((0, 3), "f4")], [np.zeros((0, 4), "f4")], [np.zeros(0, "i4")]; base = 0
    for _ in range(int(np.frombuffer(b, "<u4", 1)[0])):
        nv, ni, nn, nc = (int(q) for q in np.frombuffer(b, "<u4", 4, at)); at += 16
        v = np.frombuffer(b, "<f4", nv * 3, at).reshape(-1, 3); at += nv * 12
        n = np.frombuffer(b, "<f4", nn * 3, at).reshape(-1, 3); at += nn * 12
        c = np.frombuffer(b, "u1", nc, at); at += nc
        i = np.frombuffer(b, "<i4", ni, at); at += ni * 4
        V.append(v); N.append(n if nn else np.zeros_like(v))
        C.append(c.reshape(nv, -1)[:, :4].astype("f4") / 255 if nc == nv * 4 else np.frombuffer(c.tobytes(), "<f4").reshape(nv, -1)[:, :4] if nc else np.full((nv, 4), -1, "f4"))
        I.append((i if ni else np.arange(nv)) + base); base += nv
    return np.concatenate(V), np.concatenate(N), np.concatenate(C), np.concatenate(I).reshape(-1, 3)

def measure(p, cell, most=900000):
    v, n, c, t = read(p)
    if not len(t): return None
    a, b, d = v[t[:, 0]], v[t[:, 1]], v[t[:, 2]]
    cr = np.cross(b - a, d - a); ar = np.linalg.norm(cr, axis=1) / 2; A = float(ar.sum())
    if A < 1e-6: return None
    k = int(min(most, max(4000, A / (cell * cell) * 40)))
    ti = np.searchsorted(np.cumsum(ar), rng.random(k) * A).clip(0, len(t) - 1)
    r1, r2 = np.sqrt(rng.random(k)), rng.random(k)
    w = np.stack([1 - r1, r1 * (1 - r2), r1 * r2], 1)[:, :, None].astype("f4")
    P = (v[t[ti]] * w).sum(1); K = (c[t[ti]] * w).sum(1); F = cr[ti] / np.maximum(2 * ar[ti], 1e-12)[:, None]
    # a square of the surface: the place, and which of six ways it faces
    ax = np.argmax(np.abs(F), 1); side = ax * 2 + (F[np.arange(k), ax] > 0)
    q = np.floor(P / cell).astype("i8") + 4096
    key = ((q[:, 0] * 8192 + q[:, 1]) * 8192 + q[:, 2]) * 8 + side
    u, inv, cnt = np.unique(key, return_inverse=True, return_counts=True)
    def mean(x): return np.stack([np.bincount(inv, x[:, j], len(u)) for j in range(x.shape[1])], 1) / cnt[:, None]
    lum = K[:, :3] ** (1 / 1.0)
    mc = mean(lum); sc = np.sqrt(np.maximum(mean(lum * lum) - mc * mc, 0)).max(1) / np.maximum(mc.max(1), .12)      # how much of its own light it differs by
    mf = mean(F); sf = 1 - np.linalg.norm(mf, axis=1)
    bare = (sc < .035) & (sf < .012) & (cnt >= 6)
    # bare with bare all round: every square beside it in its own plane
    has = {}
    ks = u[bare]; s = set(ks.tolist())
    X = [8192 * 8192 * 8, 8192 * 8, 8]
    core = np.zeros(len(ks), bool)
    for i, kk in enumerate(ks.tolist()):
        o = X[(kk & 7) // 2 - 0] if False else None
        j = (kk & 7) // 2
        e = [X[m] for m in range(3) if m != j]
        f = X[j]
        core[i] = all(any((kk + p0 * e[0] + p1 * e[1] + g * f) in s for g in (0, 1, -1)) for p0 in (-1, 0, 1) for p1 in (-1, 0, 1) if p0 or p1)
    share = cnt / k * A
    bi = np.nonzero(bare)[0]
    return dict(area=A, tris=len(t), bare=float(share[bare].sum()), core=float(share[bi[core]].sum()), sc=float((sc * cnt).sum() / k),
                white=float(share[(mc.min(1) > .93)].sum()), grey=float(share[(np.ptp(mc, axis=1) < .004) & (mc.max(1) > .1)].sum()), nocol=bool(c.min() < 0),
                col=[round(float(q), 3) for q in K[:, :3].mean(0)])

res = {}
for n in kinds if only is None else only:
    K = kinds[n]; r = {"mat": K["mat"], "full": K["full"], "end": K["end"], "levels": {}}
    for l in K["levels"]:
        p = "%s/%s.%s.bin" % (raw, n, l)
        if l == "far": continue
        big = max(K["box"][1][i] - K["box"][0][i] for i in range(3))
        r["levels"][str(l)] = measure(p, .12 if big < 9 else .2)
        if len(K["levels"]) > 1: r["levels"][str(l) + "at"] = measure(p, max(.05, 20 * K["full"] / PX), 300000)      # both as seen where the one gives way to the other: twenty points of the picture
    res[n] = r
json.dump(res, open(out, "w"))
print(len(res))

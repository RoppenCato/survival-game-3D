"""Lines laid over things that are already made, by their name, as the last thing before they are written (out.py, Out.add; T106, Robin, 2026-12-31: "Theres like no texture to it"): the grain along every board and log, the
joints between a cask's staves, the cracks and the lichen of a flat stone. Only the near shape: the far one has the size of a hand on the screen. A thing without a line here is as its script made it."""
from lines import *
def parts(s):
    """the pieces a thing is joined of, each a skin of its own: what hangs together by faces or by corners in one place"""
    _, at = np.unique(np.round(s.p * 4000).astype(int), axis=0, return_inverse=True); at = at.ravel(); f = at[s.f]; n = at.max() + 1; up = np.arange(n)
    while True:
        m = np.minimum.reduce([up[f[:, 0]], up[f[:, 1]], up[f[:, 2]]]); new = up.copy()
        for k in range(3): np.minimum.at(new, f[:, k], m)
        new = new[new]
        if (new == up).all(): break
        up = new
    of = up[f[:, 0]]
    for k in np.unique(of): F_ = s.f[of == k]; i, j = np.unique(F_, return_inverse=True); q = Skin(s.p[i], j.reshape(-1, 3)); q.n, q.c = s.n[i], s.c[i]; yield q
def wooded(s, seed=1, dense=75, w=(.0030, .0085), shade=(.52, .76), light=.30, least=.16, skip=None):
    """the grain of every board, beam and log among its pieces, each along its own length; what is round, small or not of wood is left alone"""
    L = [s]
    for i, q in enumerate(parts(s)):
        c = q.c.mean(0); g = np.cross(q.p[q.f[:, 1]] - q.p[q.f[:, 0]], q.p[q.f[:, 2]] - q.p[q.f[:, 0]]); a = np.linalg.norm(g, axis=1) / 2; m = q.p - q.p.mean(0)
        if a.sum() < .008 or c[0] < c[2] * 1.03 or c[1] > c[0] * 1.02 or skip and skip(q): continue
        e, v = np.linalg.eigh(np.cov(m.T)); A = v[:, 2]; l = np.ptp(m @ A)
        if e[2] < e[1] * 1.8 or l < least: continue
        r = slivers(q, int(a.sum() * dense) + 2, lambda p, N: A + N * 0, (min(.09, l * .25), min(.50, l * .60)), w, shade, seed + i * 7, lambda p, N: np.abs(N @ A) < .55, light=light, lift=.0018, bright=(1.08, 1.22))
        if r is not None: L.append(r)
    return join(L)
def staves(s, n, off, prof, seed=1, w=.0055, dense=60, tone=.42):
    """a cask that was turned in one piece: a dark joint between every two of its staves, all the way up, and the grain between them. prof: (radius, height) up its outer side; off: where in a stave's breadth, 0 to 1, the joint lies"""
    r, z = np.array(prof, float).T; a = (np.arange(n) + off) / n * 6.2832; e = w / 2 / r.max(); m = len(z); P = np.stack([np.stack([np.cos(b)[:, None] * (r + .0020), np.sin(b)[:, None] * (r + .0020), np.broadcast_to(z, (n, m))], -1) for b in (a - e, a + e)], 1).reshape(-1, 3)
    k = np.arange(m - 1); f = np.concatenate([np.stack([k, k + m, k + m + 1], 1), np.stack([k, k + m + 1, k + 1], 1)]); q = Skin(P, (np.arange(n)[:, None, None] * 2 * m + f[None]).reshape(-1, 3)); h = np.repeat(a, 2 * m); q.n = np.stack([np.cos(h), np.sin(h), 0 * h], 1); c = np.median(s.c[(np.abs(np.hypot(s.p[:, 0], s.p[:, 1]) - r.mean()) < .06)], 0); q.c = np.tile(c * tone, (len(P), 1)); q = facing(q)
    R_ = lambda p: np.abs(np.hypot(p[:, 0], p[:, 1]) - np.interp(p[:, 2], z, r)) < .012; g = slivers(s, int(6.2832 * r.mean() * np.ptp(z) * dense * 1.6), lambda p, N: V(0, 0, 1) + N * 0, (.06, .26), (.0025, .0060), (.60, .80), seed, lambda p, N: R_(p) & (np.abs(N[:, 2]) < .5), light=.3, lift=.0018, bright=(1.06, 1.18)); return join([s, q] + ([g] if g is not None else []))
def cracks(s, paths, w=.0045, lift=.0022, tone=.50):
    """lines that run on over a face, broken a little on their way: each a row of places on it, thinnest at both ends"""
    t = BVHTree.FromPolygons(s.p.tolist(), s.f.tolist()); L = []
    for p in paths:
        p = np.array(p, float); d = np.gradient(p, axis=0); e = np.stack([-d[:, 1], d[:, 0], 0 * d[:, 0]], 1); e /= np.linalg.norm(e, axis=1, keepdims=True) + 1e-9; k = np.sin(np.linspace(.12, math.pi - .05, len(p)))[:, None] * w / 2; q = np.concatenate([p + e * k, p - e * k]); n = len(p); h = [t.ray_cast(Vector((x, y, 2.)), Vector((0, 0, -1))) for x, y, _ in q]
        if any(a[0] is None for a in h): continue
        i = np.arange(n - 1); o = Skin(np.array([a[0] for a in h]) + V(0, 0, lift), np.concatenate([np.stack([i, i + n, i + n + 1], 1), np.stack([i, i + n + 1, i + 1], 1)])); o.n = np.array([a[1] for a in h]); o.n = o.n * np.where(o.n[:, 2:] < 0, -1, 1); o.c = np.tile(np.clip(s.c[s.f[h[n // 2][2], 0]] * tone, 0, 1), (2 * n, 1)); L.append(facing(o))
    return L
def flagged(s, seed=1, moss=.3, up=.6):
    """a flat stone's face: a crack or two that run on over it, chips and grains, moss in flecks where it starts at the edge. For one stone, its middle anywhere"""
    R = rs(seed + 9); top = lambda p, N: N[:, 2] > up; lo, hi = s.p.min(0), s.p.max(0); mid, half = (lo + hi) / 2, (hi - lo) / 2; g = np.cross(s.p[s.f[:, 1]] - s.p[s.f[:, 0]], s.p[s.f[:, 2]] - s.p[s.f[:, 0]]); A = (np.linalg.norm(g, axis=1) / 2 * (s.n[s.f].mean(1)[:, 2] > up)).sum(); any_ = lambda f: lambda p, N: np.stack([np.cos(q_ := p[:, 0] * f + p[:, 1] * 1.7 * f), np.sin(q_), 0 * q_], 1); P = []
    for i in range(1 + int(A * 5)):
        a = R.uniform(0, 6.28); n = 9; r = np.linspace(R.uniform(.80, .95), R.uniform(-.5, .1), n); b = a + np.cumsum(R.normal(0, .09, n)); P.append(np.stack([mid[0] + np.cos(b) * r * half[0], mid[1] + np.sin(b) * r * half[1], 0 * r], 1))
    L = [s] + cracks(s, P); L += [q for q in (slivers(s, int(A * d) + 2, any_(f), l, w, sh, seed + i, top, .0018, li, br) for i, (d, f, l, w, sh, li, br) in enumerate(((40, 7.3, (.02, .07), (.004, .010), (.74, .88), .45, (1.07, 1.16)), (50, 31., (.010, .022), (.006, .012), (.70, .85), .5, (1.08, 1.18))))) if q is not None]
    if moss:
        edge = lambda p: np.hypot((p[:, 0] - mid[0]) / half[0], (p[:, 1] - mid[1]) / half[1]); q = slivers(s, int(A * 800 * moss), any_(23.), (.018, .046), (.014, .028), (1, 1), seed + 40, lambda p, N: top(p, N) & (edge(p) + 1.1 * (noise(p[:, 0] * 5 + seed, p[:, 1] * 5) - .5) > 1.05 - .35 * moss), .0035)
        if q is not None: n = len(q.p) // 4; k = R.rand(n)[:, None]; q.c = np.repeat(lerp(np.broadcast_to(hx('#5f6d33'), (n, 3)), hx('#8f9a4e'), k) * R.uniform(.88, 1.1, (n, 1)), 4, 0); L.append(q)
    return join(L)
def slab(c, a, b, h, seed, moss=.3, cols=('#9a958c', '#a49c90', '#8f8b84', '#a39488', '#969084'), far=False, deep=.4):
    """a flat stone as it is broken: half as broad as a and b, its top h over c, its foot deep times as far under, its edge knocked off here and there, the rim worn pale, its side dark"""
    R = rs(seed + 3); n = 14 if far else 28; t = np.arange(n) / n * 6.2832; u = np.stack([np.cos(t), np.sin(t)], 1); r = (np.abs(u[:, 0]) ** 2.7 + np.abs(u[:, 1]) ** 2.7) ** (-1 / 2.7)
    for i in range(6): q = i * 1.047 + R.uniform(-.35, .35); r = np.minimum(r, R.uniform(.88, 1.02) / np.maximum(.2, np.cos(t - q)))          # where it broke off straight
    r = r * (1 + .05 * (noise(u[:, 0] * 2.5 + seed, u[:, 1] * 2.5) - .5) + (0 if far else .035 * (noise(u[:, 0] * 9 + seed, u[:, 1] * 9) - .5))); K = [(0, 1), (.55, 1), (.92, .96), (1, .72), (1.03, -deep)] if far else [(0, 1), (.38, 1), (.68, 1), (.90, .98), (.925, .97), (.985, .86), (1.0, .74), (1.015, .70), (1.03, -deep)]
    m = hx(cols[R.randint(len(cols))]) * R.uniform(.92, 1.06); P, C = [], []
    for k, z in K:
        x, y = u[:, 0] * r * k, u[:, 1] * r * k; g = noise(x * 2.2 + seed, y * 2.2); f = noise(x * 6 + seed, y * 6, 3.); low = .10 * ss(.52, .60, g) * (k < .95); P.append(np.stack([x * a, y * b, h * (z - low + .05 * (f - .5) * (k < .95))], 1))          # the face came off in two layers
        tone = .90 + .16 * g + .10 * (f - .5) - .07 * ss(.52, .60, g) if k < .94 else 1.07 + .06 * (f - .5) if k < .99 else .72 if k < 1.01 else .60 if z > 0 else .50; C.append(np.clip(m[None] * np.broadcast_to(tone, (n,))[:, None], 0, 1))
    i, j = np.meshgrid(np.arange(len(K) - 1), np.arange(n), indexing='ij'); q, w = (i * n + j).ravel(), (i * n + (j + 1) % n).ravel(); F_ = np.concatenate([np.stack([q, q + n, w + n], 1), np.stack([q, w + n, w], 1)]); F_ = F_[(F_[:, 0] >= n) | (F_[:, 1] >= n) | (F_[:, 2] >= n)]; s = Skin(np.concatenate(P), F_); s = s if far else s; s.n = None; s.normals(); s.n[:n] = V(0, 0, 1); s.c = np.concatenate(C)
    d = R.uniform(-.3, .3); s.p = s.p @ rot(R.uniform(-.03, .03), R.uniform(-.03, .03), d).T; s.n = s.n @ rot(0, 0, d).T; s = s if far else flagged(s, seed, moss); s.p = s.p + np.array(c, float); return s
def turned(s, z0, n, seed=2):
    """the grain across a round seat, all one way"""
    g = slivers(s, n, lambda p, N: V(1, .12, 0) + N * 0, (.05, .20), (.0022, .0055), (.60, .80), seed, lambda p, N: (p[:, 2] > z0) & (N[:, 2] > .6), .0018, .3, (1.06, 1.16)); return join([s, g])
def thatched(s, seed=1, dense=110):
    """the straws of a ridge's own thatch, each down the way the rain goes; what is bound on it, rods and logs, is left alone"""
    L = [s]
    for i, q in enumerate(parts(s)):
        a = np.linalg.norm(np.cross(q.p[q.f[:, 1]] - q.p[q.f[:, 0]], q.p[q.f[:, 2]] - q.p[q.f[:, 0]]), axis=1).sum() / 2; c = q.c.mean(0)
        if a < .9 or c[0] < c[2] * 1.6: continue
        L += [k for k in (slivers(q, int(a * dense * d), lambda p, N: V(0, 0, -1) + N * 0, l, w, sh, seed + i * 5 + j, lambda p, N: np.abs(N[:, 0]) < .5, .0022, li, br) for j, (d, l, w, sh, li, br) in enumerate(((.55, (.10, .34), (.003, .008), (.66, .84), 0, (1, 1)), (.45, (.08, .28), (.003, .007), (1, 1), 1, (1.08, 1.24))))) if k is not None]
    return join(L)
CASKS = dict(       # its staves, how its side goes, and at which heights it has corners (the joint has them there too, or it sinks into the side between them): as in gear.py and village.py
    barrel=(15, lambda z: .262 + .062 * (1 - ((z - .405) / .405) ** 2), (.012, .1, .2, .3, .405, .51, .61, .71, .798)),
    barrel2=(17, lambda z: .285 + .055 * (1 - ((z - .48) / .48) ** 2) - .012 * z, (.012, .1, .22, .35, .48, .61, .74, .86, .948)),
    brineTub=(22, lambda z: .50 * (.90 + .10 * z / .72), (.02, .24, .48, .71)))
def lined(name, s):
    k = name.rstrip('0123456789').rstrip('_') if name[-1:].isdigit() and '_' in name else name
    if name in CASKS: n, r, z = CASKS[name]; z = np.array(z); return staves(wooded(s, 5, skip=lambda q: np.ptp(q.p[:, 2]) > .4), n, 0., np.stack([r(z) * .992, z], 1), 7)
    if k == 'stool': return wooded(turned(s, .40, 34), 3, WOODEN[k])
    if k in ('bRidge', 'bRidgeL'): return thatched(s, 9)
    if k in WOODEN: return wooded(s, 3, WOODEN[k])
    return s
WOODEN = dict(stool=95, bPier=45, crate=75, crate2=70, bench=75, table=70, chest=60, workbench=60, logSeat=95, trough=95, timber=110, hBoard=80, hBeam=70, hPost=80, iBrace=95, grindstone=70, city_wheel=80, treeBench=70, cart=50, chair=60)      # how many strokes a square metre

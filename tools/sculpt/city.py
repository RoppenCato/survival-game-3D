"""What the city is built with (2026-12-29), on top of the village's kit: a mason who lays real stones over any curved face, sawn and hewn wood a
hundred pieces at a time, shingles, tiles, thatch, limewash and ivy. Every maker knows two measures: near (LOD 0), each stone and board a solid of its
own, and far (LOD 1), the same faces as broad patches painted with the mean of what lies there near by. `both(name, f)` makes the two of one plan.
Blender's axes: x along, z up, the front (out of the city, or to the street) toward -y. A face is a map at(a, b, h): a to the right, b up, h out."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from village_kit import *
from mathutils.kdtree import KDTree
LOD = [0]
LIME = ['#b8ad98', '#b1a591', '#beb39e', '#aaa08e', '#b9b0a0', '#aea698', '#c2b69f', '#b5a78f']          # the south's limestone, warm
FIELD = ['#9c978f', '#a59b91', '#918e8a', '#a9958a', '#978f84', '#aaa396', '#8b8983', '#a09184']         # stones picked off the fields: grey, some reddish
FLAG = ['#b0a690', '#a59b87', '#bbb19b', '#9c937f']; MORTAR = '#958b7b'
OAKG = ['#8d7f6c', '#7f7261', '#998b77', '#736757']; TARD = ['#4a3b30', '#41342b', '#54443a', '#3b302a']; NEW = ['#a9875c', '#9c7b52', '#b59468', '#8f7049']
SHAKE = ['#8f8578', '#7f766b', '#9c9284', '#756b5f', '#887a68', '#a0958a']; TILE = ['#b5583a', '#a84e34', '#c0664a', '#9d4a33', '#b86044']; REED = ['#b39a62', '#a48b57', '#c0a870', '#947d50']
far_ = lambda: LOD[0] > 0
def both(name, f, vox=.10, ground=0.0, k=.62):
    if not want(name): return
    LOD[0] = 0; _n0 = sum(map(ord, name)) % 997; import wood; wood._n[0] = _n0; near = join([q for q in f() if q is not None]); LOD[0] = 1; wood._n[0] = _n0; fa = [q for q in f() if q is not None]; LOD[0] = 0
    for q in [near] + fa: q.normals() if q.n is None else 0; q.n = np.nan_to_num(q.n)
    add(name, near, vox, k, ground, far=fa)
def rs(seed): return np.random.RandomState(int(seed) % (2 ** 31))
# --- faces
def frame_at(at, a, b, e=.01):
    """where a point of the face lies, and its three ways: to the right, up, out"""
    p = at(a, b, 0 * a); A = at(a + e, b, 0 * a) - p; B = at(a, b + e, 0 * a) - p; A /= np.linalg.norm(A, axis=-1, keepdims=True) + 1e-12; N = np.cross(A, B); N /= np.linalg.norm(N, axis=-1, keepdims=True) + 1e-12; return A, np.cross(N, A), N
class Hole:
    """a way through a face: a round arch on straight sides (w wide, from z0, its spring at zs), or a plain square one"""
    def __init__(s, u, w, z0, zs, arch=True, zt=None): s.u, s.r, s.z0, s.zs, s.arch, s.top = u, w / 2, z0, zs, arch, zs + w / 2 if arch else zs; s.fit = 1.0
    def deep(s, a, b):
        """how far in from the edge, over nought inside"""
        x = np.abs(a - s.u); d = np.minimum(np.minimum(s.r - x, b - s.z0), s.zs - b) if not s.arch else np.where(b < s.zs, np.minimum(s.r - x, b - s.z0), s.r - np.hypot(x, b - s.zs)); return d
    def shifted(s, d): return Hole(s.u + d, s.r * 2, s.z0, s.zs, s.arch)
    def push(s, a, b):
        a, b = a.copy(), b.copy(); d = s.deep(a, b); i = d > 0; sg = np.where(a >= s.u, 1.0, -1.0)
        up = i & ((b >= s.zs) if s.arch else (s.zs - b < s.r - np.abs(a - s.u)))
        if s.arch: q = np.hypot(a - s.u, b - s.zs) + 1e-9; na, nb = s.u + (a - s.u) / q * s.r, s.zs + (b - s.zs) / q * s.r
        else: na, nb = a, np.full_like(b, s.zs)
        lo = i & ~up & (b - s.z0 < s.r - np.abs(a - s.u)); si = i & ~up & ~lo; a[up], b[up] = na[up], nb[up]; b[lo] = s.z0; a[si] = (s.u + sg * s.r)[si]; return a, b
# --- the mason
COURSE = np.array([.35, .27, .11, .39, .26, .12]); PER = float(COURSE.sum()); TOOTH = np.array([.14, -.12, .05, .16, -.14, -.05])          # they come again every metre and a half, so that a piece set 1.5 m higher still meets its neighbour
def levels(z0, z1, big=1.0, least=.09):
    c = COURSE * big; per = c.sum(); base = np.concatenate([[0], np.cumsum(c)]); out = []
    for k in range(int(math.floor(z0 / per)) - 1, int(math.ceil(z1 / per)) + 1):
        for i in range(len(c)): a, b = k * per + base[i], k * per + base[i + 1]; a, b = max(a, z0), min(b, z1); out += [[a, b, i]] if b - a > 1e-6 else []
    if len(out) > 1 and out[0][1] - out[0][0] < least: out[1][0] = out[0][0]; out.pop(0)
    if len(out) > 1 and out[-1][1] - out[-1][0] < least: out[-2][1] = out[-1][1]; out.pop()
    return out
def laid(u0, u1, z0, z1, seed, big=1.0, long=(1.15, 2.7), tooth=False, split=.13):
    """the stones of a face: a0, a1, b0, b1 of each"""
    R = rs(seed); o = []
    for a, b, i in levels(z0, z1, big):
        h = b - a; x0, x1 = (u0 + TOOTH[i], u1 + TOOTH[i]) if tooth else (u0, u1); w = []; t = 0
        while t < x1 - x0: q = np.clip(max(COURSE[i], .17) * big * R.uniform(*long), .20 * big, 1.05 * big); w.append(q); t += q
        w = np.array(w) * (x1 - x0) / t if len(w) else np.array([x1 - x0]); e = np.concatenate([[0], np.cumsum(w)]) + x0
        for p, q in zip(e[:-1], e[1:]):
            if h > .24 and R.rand() < split: m = a + h * R.uniform(.38, .62); o += [(p, q, a, m), (p, q, m, b)]
            else: o.append((p, q, a, b))
    return np.array(o)
def outline(S, seed, cut=.3, jit=.010, joint=.011):
    """eight corners a stone, going round it against the clock"""
    R = rs(seed + 1); n = len(S); a0, a1, b0, b1 = S.T; a0, a1, b0, b1 = a0 + joint, a1 - joint, b0 + joint, b1 - joint; m = np.minimum(a1 - a0, b1 - b0); c = R.uniform(.25, 1, (n, 8)) * cut * m[:, None]
    A = np.stack([a0 + c[:, 0], a1 - c[:, 1], a1, a1, a1 - c[:, 4], a0 + c[:, 5], a0, a0], 1); B = np.stack([b0, b0, b0 + c[:, 2], b1 - c[:, 3], b1, b1, b1 - c[:, 6], b0 + c[:, 7]], 1); return A + R.uniform(-jit, jit, (n, 8)), B + R.uniform(-jit, jit, (n, 8))
def stones(at, A, B, seed, pal=LIME, proud=(.018, .060), bevel=.13, tilt=.10, deep=.012, dirt=.72, round_=.28, light=1.0, tone=(.90, 1.09), nick=.0):
    """a block for every outline: its sides, a worn edge, a face that leans a little its own way"""
    R = rs(seed + 2); n = len(A)
    if n == 0: return None
    ca, cb = A.mean(1, keepdims=True), B.mean(1, keepdims=True); hs = np.minimum(np.ptp(A, axis=1), np.ptp(B, axis=1))[:, None] / 2 + 1e-6; k = 1 - np.clip(bevel * R.uniform(.7, 1.3, (n, 1)), .02, .5) * np.minimum(1, .16 / hs) ** .5; h1 = R.uniform(*proud, (n, 1)); tl = R.normal(0, tilt, (n, 2)); lim = .75 * h1 / (.55 * np.stack([np.ptp(A, axis=1), np.ptp(B, axis=1)], 1) / 2 + 1e-6); tl = np.clip(tl, -lim, lim); ia, ib = ca + (A - ca) * k, cb + (B - cb) * k
    ih = h1 + (ia - ca) * tl[:, :1] * .55 + (ib - cb) * tl[:, 1:] * .55 + R.uniform(-.004, .004, (n, 8)); a = np.concatenate([A, ia, ca], 1); b = np.concatenate([B, ib, cb], 1); h = np.concatenate([np.full((n, 8), -deep), ih, h1 + R.uniform(0, .010, (n, 1))], 1); P = at(a, b, h); FA, FB, FN = frame_at(at, a, b)
    da, db = a - ca, b - cb; q = np.hypot(da, db) + 1e-9; da, db = da / q, db / q; w = np.concatenate([np.full(8, .95), np.full(8, round_), [0]])[None, :, None]; ta, tb = -tl[:, :1, None], -tl[:, 1:, None]; N = FN * (1 - w * .55) + (FA * da[..., None] + FB * db[..., None]) * w + (FA * ta + FB * tb) * (1 - .6 * w); N /= np.linalg.norm(N, axis=2, keepdims=True)
    pc = np.array([hx(c) for c in pal])[R.randint(len(pal), size=n)] * R.uniform(*tone, n)[:, None] * light; wm = noise(P[:, 16, 0] * .35 + seed, P[:, 16, 1] * .35, P[:, 16, 2] * .45)[:, None] - .5; pc = pc * (1 + wm * np.array([.20, .13, .02])); g = noise(P[..., 0] * 5.1 + seed, P[..., 1] * 5.1, P[..., 2] * 5.1) - .5; tn = np.concatenate([np.full(8, dirt), R.uniform(.90, 1.10, 8), [1.05]])[None] * np.concatenate([np.ones((n, 8)), R.uniform(.93, 1.07, (n, 9))], 1) * (1 + .30 * g); C = pc[:, None] * tn[..., None]
    i = np.arange(8); j = (i + 1) % 8; f = np.concatenate([np.stack([i, j, j + 8], 1), np.stack([i, j + 8, i + 8], 1), np.stack([i + 8, j + 8, 0 * i + 16], 1)]); s = Skin(P.reshape(-1, 3), (np.arange(n)[:, None, None] * 17 + f[None]).reshape(-1, 3)); s.n = N.reshape(-1, 3); s.c = np.clip(C.reshape(-1, 3), 0, 1)
    if far_() or not nick: return s
    big = np.nonzero((np.minimum(np.ptp(A, axis=1), np.ptp(B, axis=1)) > .15) & (R.rand(n) < nick))[0]; m = len(big)          # a crack or the mark of a chisel: a thin dark sliver on the face
    if m == 0: return s
    q = R.uniform(-.38, .38, (m, 2)); w = np.stack([np.ptp(A, axis=1), np.ptp(B, axis=1)], 1)[big]; d = R.normal(0, 1, (m, 2)) * (1, .6); d /= np.linalg.norm(d, axis=1, keepdims=True); l = R.uniform(.10, .34, (m, 1)) * w.max(1, keepdims=True); o = np.stack([-d[:, 1], d[:, 0]], 1) * R.uniform(.0025, .0055, (m, 1)); k0 = q * w * .9; k1 = np.clip(k0 + d * l * .5 + o * R.uniform(-3, 3, (m, 1)), -.42 * w, .42 * w); k2 = np.clip(k0 + d * l, -.42 * w, .42 * w)
    E = np.stack([k0, k1 + o, k2, k1 - o], 1); a, b = E[..., 0], E[..., 1]; h = h1[big] + a * tl[big, :1] * .55 + b * tl[big, 1:] * .55 + .0115; a, b = a + ca[big], b + cb[big]; t = Skin(at(a, b, h).reshape(-1, 3), (np.arange(m)[:, None, None] * 4 + np.array([(0, 2, 1), (0, 3, 2)])[None]).reshape(-1, 3)); t.n = frame_at(at, a, b)[2].reshape(-1, 3); t.c = np.repeat(np.clip(pc[big] * R.uniform(.5, .68, (m, 1)), 0, 1), 4, 0)
    g = np.cross(t.p[t.f[:, 1]] - t.p[t.f[:, 0]], t.p[t.f[:, 2]] - t.p[t.f[:, 0]]); bad = (g * t.n[t.f[:, 0]]).sum(1) < 0; t.f[bad] = t.f[bad][:, ::-1]; s.nick = t; return s
def snap(X, at_):
    for v in at_:
        if X[0] + 1e-6 < v < X[-1] - 1e-6 and np.abs(X - v).min() > 1e-6: X = np.sort(np.append(X, v))
    return X
def net(at, u0, u1, z0, z1, step, holes=(), c=None, h=0.0, ua=None, rows=(), fine=False, cols=()):
    """a plain skin over a face, its holes left open; ua: its ends by height, for a toothed one"""
    nu, nz = max(1, int(round((u1 - u0) / step))), max(1, int(round((z1 - z0) / step))); X, Y = np.linspace(u0, u1, nu + 1), np.linspace(z0, z1, nz + 1)
    for o in holes:          # a line of the net on every edge of an opening, so that nothing slants across its corners
        X = snap(X, (o.u - o.r, o.u + o.r)); Y = snap(Y, (o.z0, o.zs)); X, Y = (snap(X, [o.u + o.r * k for k in (-.87, -.5, 0, .5, .87)]), snap(Y, [o.zs + o.r * k for k in (.5, .87, 1)])) if fine and o.arch else (X, Y)          # fine: an arch cut round through a plain skin
    X = snap(X, cols); Y = snap(Y, rows); nu, nz = len(X) - 1, len(Y) - 1; a, b = np.meshgrid(X, Y, indexing='ij'); a, b = a.ravel(), b.ravel(); ins = np.zeros(len(a), bool)
    for o in holes: ins |= o.deep(a, b) > -1e-6
    i, k = np.meshgrid(np.arange(nu), np.arange(nz), indexing='ij'); p = (i * (nz + 1) + k).ravel(); f = np.stack([p, p + nz + 1, p + nz + 2, p + 1], 1); ma, mb = a[f].mean(1), b[f].mean(1); mid = np.zeros(len(f), bool)
    for o in holes: mid |= o.deep(ma, mb) > -1e-6
    f = f[~(ins[f].all(1) & mid)]          # (a cell between two openings has all its corners on their edges and is wall all the same)
    for i, o in enumerate(holes): a, b = o.push(a, b)
    f = np.concatenate([f[:, [0, 1, 2]], f[:, [0, 2, 3]]]); u, g = np.unique(f, return_inverse=True); g = g.reshape(-1, 3); a, b = a[u], b[u]; P = at(a, b, a * 0 + h); s = Skin(P, g); s.n = frame_at(at, a, b)[2]; s.a, s.b = a, b; s.c = np.tile(hx(MORTAR) if c is None else hx(c) if isinstance(c, str) else c, (len(P), 1)); v = np.cross(P[g[:, 1]] - P[g[:, 0]], P[g[:, 2]] - P[g[:, 0]]); s.f = s.f[np.linalg.norm(v, axis=1) > 1e-7]; return s
def mean_of(s, P, r=.55, dim=.93):
    """what the near stones look like from afar round each of the points P"""
    if s is None: return np.tile(hx(MORTAR), (len(P), 1))
    m = np.arange(len(s.p)) % 17 > 7; p, c = s.p[m], s.c[m]; t = KDTree(len(p)); [t.insert(q, i) for i, q in enumerate(p)]; t.balance(); o = []
    for q in P: l = t.find_n(q, 60); o.append(c[[i for _, i, d in l]].mean(0) if l else hx(MORTAR))
    return np.array(o) * dim
def flat(at, A, B, s, sink=-9e9):
    """the stones from afar: a face of two triangles each, painted with the mean of what it is near by"""
    n = len(A); k = (A.min(1) + .012, A.max(1) - .012, B.min(1) + .012, B.max(1) - .012); a = np.stack([k[0], k[1], k[1], k[0]], 1); b = np.stack([k[2], k[2], k[3], k[3]], 1); P = at(a, b, a * 0 + .035); keep = P[..., 2].max(1) > sink; c = s.c.reshape(n, 17, 3)[:, 8:].mean(1) if len(s.c) == n * 17 else None
    if c is None: t = KDTree(len(s.p) // 17); [t.insert(s.p[i * 17 + 16], i) for i in range(len(s.p) // 17)]; t.balance(); M = s.c.reshape(-1, 17, 3)[:, 8:].mean(1); c = M[[t.find(q)[1] for q in at(A.mean(1), B.mean(1), A[:, 0] * 0 + .04)]]
    a, b, P, c = a[keep], b[keep], P[keep], c[keep]; q = Skin(P.reshape(-1, 3), (np.arange(len(P))[:, None, None] * 4 + np.array([(0, 1, 2), (0, 2, 3)])[None]).reshape(-1, 3)); q.n = frame_at(at, a, b)[2].reshape(-1, 3); q.c = np.repeat(c, 4, 0); return q
def cutto(q, keep):          # the ground under a pavement ends where its stones do
    i = keep(q.a[q.f].mean(1), q.b[q.f].mean(1)); q.f = q.f[i]; return q
def parted(S, holes):
    """a stone too big to give way before an opening is cut where the opening stands: left of it, right of it, under and over it"""
    for o in holes:
        l, h, b, t = o.u - o.r, o.u + o.r, o.z0, o.zs + (o.r if o.arch else 0); a0, a1, b0, b1 = S.T; j = (np.minimum(a1, h) - np.maximum(a0, l) > .02) & (b0 < t - .02) & (b1 > b + .02) & ((a1 - a0 > .9 * o.r) | ((a0 < l) & (a1 > h)))
        if j.any(): a0, a1, b0, b1 = S[j].T; q = np.concatenate([np.stack(x, 1) for x in ((a0, np.minimum(a1, l), b0, b1), (np.maximum(a0, h), a1, b0, b1), (np.maximum(a0, l), np.minimum(a1, h), b0, np.minimum(b1, b)), (np.maximum(a0, l), np.minimum(a1, h), np.maximum(b0, t), b1))]); S = np.concatenate([S[~j], q[(q[:, 1] - q[:, 0] > .07) & (q[:, 3] - q[:, 2] > .07)]])
    return S
def mason(at, u0, u1, z0, z1, seed, holes=(), pal=LIME, big=1.0, tooth=False, cut=.22, step=None, warp=.045, weather=None, keep=None, pals=None, farstep=1.5, long=(1.15, 2.7), back=True, trim=False, split=.10, plain=False, sink=-.9, fine=False, **kw):
    """a face laid with stones. holes: ways through it; pals: [(palette, where(a, b) -> bool)] over the common one; weather(s): what the years did to it"""
    S = parted(laid(u0, u1, z0, z1, seed, big, long, tooth, split), holes); m = (S[:, :2].mean(1), S[:, 2:].mean(1)); k = np.ones(len(S), bool)
    for o in holes: k &= o.deep(*m) < .02
    if keep is not None: k &= keep(*m)
    S = S[k]; A, B = outline(S, seed, cut)
    if warp: e = ss(0, .9, np.minimum(A - u0 + .2, u1 + .2 - A)) * ss(0, .35, np.minimum(B - z0, z1 - B) + .02); B = B + warp * 2 * e * (noise(A * .55 + seed, B * .35) - .5)
    for o in holes: A, B = o.push(A, B)
    G = np.zeros(len(S), int); L = []
    for i, (p, w) in enumerate(pals or []): G[w(S[:, :2].mean(1), S[:, 2:].mean(1))] = i + 1
    for i in range(len(pals or []) + 1):
        j = G == i
        if j.any(): L.append(stones(at, A[j], B[j], seed + i * 31, pal if i == 0 else pals[i - 1][0], **{'nick': .6, **kw}))
    nk = [q.nick for q in L if hasattr(q, 'nick')]; s = join(L) if L else None
    if far_():
        t = s; q = None          # each stone one flat face, before a darker ground
        if back or trim or plain or keep is None: q = net(at, u0 - .012, u1 + .012, z0, z1, farstep, holes, h=.0, rows=np.arange(-.6, 2.7, .55) if z0 < 0 else (), fine=any(o.arch and o.r > .8 for o in holes)); q = cutto(q, keep) if trim else q; q.c = mean_of(s, q.p, dim=.80)          # (who cuts a gable out of the stones lays its own ground)
        s = q if q is not None and (plain or t is None) else join([k for k in (q, flat(at, A, B, t, sink)) if k is not None])
    elif back:
        q = net(at, u0 - .012, u1 + .012, z0, z1, step or .42, holes, fine=fine); q = cutto(q, keep) if trim else q; q.c = q.c * (.80 + .4 * noise(q.p[:, 0] * 3, q.p[:, 1] * 3, q.p[:, 2] * 3))[:, None]; s = join([s, q]) if s is not None else q
    if weather is not None: weather(s)
    return join([s] + nk) if nk else s
def both_ways(q): z = Skin(q.p.copy(), q.f[:, ::-1].copy()); z.c, z.w, z.n = q.c.copy(), q.w.copy(), -q.n; return join([q, z])          # a thin skin that shades whichever side the sun is on
def worn(foot=0.0, top=None, moss=.55, streak=.5, seed=0, lichen=.35, green=1.4):
    """damp and moss at the foot and on what looks up, dark runs down from the edge above, spots of lichen"""
    def f(s):
        x, y, z = s.p.T; n1, n2 = noise(x * 1.1 + seed, y * 1.1, z * 1.1), noise(x * 4.3 + seed, y * 4.3, z * 4.3); up = s.n[:, 2]; c = s.c
        d = ss(green, .05, z - foot + 1.0 * (n1 - .5)); c = c * (1 - .30 * d)[:, None]; c = lerp(c, hx('#6f7a42') * (.75 + .5 * n2)[:, None], (moss * np.clip(d * ss(.40, .72, n2 * .55 + n1 * .5) + ss(.5, .9, up) * ss(.42, .66, n1 * .6 + n2 * .45), 0, 1) * .75)[:, None])
        if top is not None: k = ss(.52, .78, noise(x * 2.4 + seed, y * 2.4, z * .16 + 3)) * ss(top - 3.4, top - .1, z) * (z < top + .1) * streak; c = c * (1 - .38 * k)[:, None]
        l = ss(.66, .76, noise(x * 3.1 + seed + 9, y * 3.1, z * 3.1)) * ss(.8, 2.4, z - foot) * lichen; c = lerp(c, np.where((noise(x * .8, y * .8, z * .8 + seed) > .60)[:, None], hx('#c4a158'), hx('#d3cfb8')), (l * .55)[:, None]); s.c = np.clip(c, 0, 1)
    return f
def tunnel(at, o, d0, d1, seed, pal=LIME, **kw):
    """the lining of an arched way: the length round its opening is the a, how deep in the b"""
    h = o.zs - o.z0; n = math.pi * o.r if o.arch else 2 * o.r; T = 2 * h + n
    def g(a, b, q):          # from the right foot up, over and down the left: seen from inside
        a, b, q = np.broadcast_arrays(np.asarray(a, float), b, q); t = np.clip((a - h) / n, 0, 1) * math.pi
        if o.arch: x, z, nx, nz = np.cos(t) * (o.r - q), np.where(a < h, o.z0 + a, np.where(a > h + n, o.z0 + (T - a), o.zs + np.sin(t) * (o.r - q))), 0, 0
        else: s = np.clip((a - h) / n, 0, 1); x, z = np.where(a < h, o.r - q, np.where(a > h + n, -o.r + q, o.r - s * n)), np.where(a < h, o.z0 + a, np.where(a > h + n, o.z0 + (T - a), o.zs - q))
        return at(o.u + x, z, -b)
    return mason(lambda a, b, q: g(b, d1 - np.asarray(a, float), q), 0, d1 - d0, 0, T, seed, pal=pal, warp=0, **{'step': .22, **kw})
def arch(at, o, seed, ring=.42, n=None, out_=(.05, .09), pal=LIME, jambs=True, light=1.06, key=True):
    """dressed stones round an opening: wedges over it, long and short ones by turns down its sides"""
    R = rs(seed); A, B = [], []
    if o.arch:
        n = n or max(7, int(round(math.pi * (o.r + ring / 2) / .30)) | 1); e = np.linspace(0, math.pi, n + 1)
        for i in range(n):
            a, b = e[i] + .012, e[i + 1] - .012; r1 = o.r + ring * (1.22 if key and i == n // 2 else R.uniform(.92, 1.06)); m = (a + b) / 2; P = [(o.r, b), (o.r, m), (o.r, a), ((o.r + r1) / 2, a), (r1, a), (r1, m), (r1, b), ((o.r + r1) / 2, b)]; A.append([o.u + r * math.cos(t) for r, t in P]); B.append([o.zs + r * math.sin(t) for r, t in P])
    elif ring:
        A.append([o.u - o.r - .22, o.u, o.u + o.r + .22, o.u + o.r + .22, o.u + o.r + .22, o.u, o.u - o.r - .22, o.u - o.r - .22]); B.append([o.zs, o.zs, o.zs, o.zs + ring * .5, o.zs + ring, o.zs + ring, o.zs + ring, o.zs + ring * .5])
    if jambs:
        for sg in (1, -1):
            z = o.z0; i = 0 if sg > 0 else 1
            while z < o.zs - .06:
                h = min(R.uniform(.26, .36), o.zs - z); h = o.zs - z if o.zs - z - h < .12 else h; w = ring * (1.45 if i % 2 else .85); x0, x1 = sorted((o.u + sg * o.r, o.u + sg * (o.r + w))); j = .008; A.append([x0 + .02, x1 - .02, x1, x1, x1 - .02, x0 + .02, x0, x0]); B.append([z + j, z + j, z + .03, z + h - .03, z + h - j, z + h - j, z + h - .03, z + .03]); z += h; i += 1
    A, B = np.array(A, float), np.array(B, float)
    if len(A) == 0: return None
    if far_():
        s = stones(at, A, B, seed, pal, out_, .05, .02, light=light * .96, round_=.2); q = np.arange(len(s.f)).reshape(len(A), 24)[:, 16:].ravel(); s.f = s.f[q]; return s
    return stones(at, A, B, seed, pal, out_, .07, .035, round_=.25, light=light, tone=(.92, 1.08))
def cuboids(at, Q, seed, pal=LIME, cut=.10, **kw):
    """squared stones standing out of a face: [a0, a1, b0, b1, how far out]"""
    Q = np.array(Q, float)
    if far_():
        P, F, N, C = [], [], [], []; R = rs(seed)
        for a0, a1, b0, b1, h in Q:
            k = len(P) * 8; g = np.array([(a0, b0, 0), (a1, b0, 0), (a1, b1, 0), (a0, b1, 0), (a0, b0, h), (a1, b0, h), (a1, b1, h), (a0, b1, h)]); P.append(at(g[:, 0], g[:, 1], g[:, 2])); F += [(k + a, k + b, k + c) for a, b, c in ((4, 5, 6), (4, 6, 7), (0, 1, 5), (0, 5, 4), (1, 2, 6), (1, 6, 5), (2, 3, 7), (2, 7, 6), (3, 0, 4), (3, 4, 7))]; C.append(np.tile(hx(pal[R.randint(len(pal))]) * R.uniform(.9, 1.08), (8, 1)))
        s = facets(Skin(np.concatenate(P), F), np.concatenate(C)); return s
    A, B = outline(Q[:, :4], seed, cut, .004, .004); s = None; L = []
    for h in np.unique(np.round(Q[:, 4], 3)): j = np.abs(Q[:, 4] - h) < .002; L.append(stones(at, A[j], B[j], seed + int(h * 100), pal, (h, h + .012), kw.get('bevel', .06), .02, 0, .72, .3, kw.get('light', 1.0), (.90, 1.1)))
    return join(L)
def facets(s, c=None):
    """every face with corners of its own, flat"""
    c = s.c if c is None else c; q = Skin(s.p[s.f].reshape(-1, 3), np.arange(len(s.f) * 3).reshape(-1, 3)); n = np.cross(q.p[1::3] - q.p[0::3], q.p[2::3] - q.p[0::3]); n /= np.linalg.norm(n, axis=1, keepdims=True) + 1e-12; q.n = np.repeat(n, 3, 0); q.c = c[s.f].reshape(-1, 3).copy(); q.w = s.w[s.f].ravel(); return q
def block(W, u0, u1, h0, h1, z0, z1, seed, sides='fblrt', pal=LIME, big=1.0, holes=(), **kw):
    """a body of laid stone in a wall's own measures W(u, z, h): its front, back, both ends and top"""
    L = []; q = dict(pal=pal, big=big, **kw)
    if 'f' in sides: L.append(mason(lambda a, b, h: W(a, b, h1 + h), u0, u1, z0, z1, seed, holes, **q))
    if 'b' in sides: L.append(mason(lambda a, b, h: W(-a, b, h0 - h), -u1, -u0, z0, z1, seed + 5, [Hole(-o.u, o.r * 2, o.z0, o.zs, o.arch) for o in holes], **q))
    if 'r' in sides: L.append(mason(lambda a, b, h: W(u1 + h, b, -a), -h1, -h0, z0, z1, seed + 11, **q))
    if 'l' in sides: L.append(mason(lambda a, b, h: W(u0 - h, b, a), h0, h1, z0, z1, seed + 17, **q))
    if 't' in sides: L.append(mason(lambda a, b, h: W(a, z1 + h, -b), u0, u1, -h1, -h0, seed + 23, **q))
    return join(L)
def cope(W, u0, u1, h0, h1, z, seed, th=.16, over=.05, n=None, pal=FLAG, ridge=.0):
    """dressed slabs laid along the top, a little out over both sides"""
    R = rs(seed); n = n or max(1, int(round((u1 - u0) / .62))); e = np.linspace(u0, u1, n + 1); L = []
    for i in range(n):
        a, b = e[i] + .006, e[i + 1] - .006; t = th * R.uniform(.92, 1.08); m = (h0 + h1) / 2; pts = [(a, z, h0 - over), (b, z, h0 - over), (b, z, h1 + over), (a, z, h1 + over), (a, z + t, h0 - over * .6), (b, z + t, h0 - over * .6), (b, z + t, h1 + over * .6), (a, z + t, h1 + over * .6), (a + .01, z + t + ridge + .006, m), (b - .01, z + t + ridge + .006, m)]
        P = np.array(pts); P = W(P[:, 0], P[:, 1], P[:, 2]); c = hx(pal[R.randint(len(pal))]) * R.uniform(.9, 1.08); q = Skin.of(P, [(0, 1, 5, 4), (2, 3, 7, 6), (1, 2, 6, 5), (3, 0, 4, 7), (4, 5, 9, 8), (6, 7, 8, 9), (1, 9, 5), (5, 6, 9), (4, 8, 7), (0, 3, 2, 1)]); L.append(facets(q, np.clip(np.tile(c, (10, 1)) * np.array([.8] * 4 + [1.02] * 4 + [1.08] * 2)[:, None], 0, 1)))
    return join(L)
def dark(at, a0, a1, b0, b1, h=.03, c='#1f1b1a'):
    """a small black hole in a face"""
    a, b = np.array([a0, a1, a1, a0], float), np.array([b0, b0, b1, b1], float); s = Skin(at(a, b, a * 0 + h), [(0, 1, 2), (0, 2, 3)]); s.n = frame_at(at, a, b)[2]; s.c = np.tile(hx(c), (4, 1)); return s
def lights(u, z, w=.55, h=.95, two=False): return [Hole(q, w, z, z + h - w / 2) for q in ((u - w * .70, u + w * .70) if two else (u,))]
def window(at, H, seed=0, c='#262225', d=.22, ring=.20):
    """small round-headed lights in their dressed stones, one or two under one sill; H: their holes, which the wall must have too"""
    L = []; ring = .10 + .0 * ring if len(H) > 1 else ring
    for o in H: L += [arch(at, o, seed + int(o.u * 9), ring, out_=(.06, .08), n=7), arched(at, o, -d if not far_() else .045, c)]; L.append(reveal(at, o, d) if not far_() else None)
    a0, a1 = min(o.u - o.r for o in H), max(o.u + o.r for o in H); z = H[0].z0; L.append(cuboids(at, [(a0 - .22, a1 + .22, z - .17, z - .01, .12)], seed + 3, LIME, .05)); return [q for q in L if q is not None]
def outl(o, n=9): t = np.linspace(0, math.pi, n) if o.arch else np.array([0, math.pi]); return np.concatenate([[o.u + o.r], o.u + o.r * np.cos(t), [o.u - o.r]]), np.concatenate([[o.z0], o.zs + (o.r * np.sin(t) if o.arch else 0 * t), [o.z0]])
def arched(at, o, h, c): a, b = outl(o); s = Skin(at(a, b, a * 0 + h), [(0, i, i + 1) for i in range(1, len(a) - 1)]); s.n = frame_at(at, a, b)[2]; s.c = np.tile(hx(c), (len(a), 1)); return s
def reveal(at, o, d, c='#a79c87', h=.05):
    """the thickness of the wall seen in an opening"""
    a, b = outl(o); a, b = np.append(a, a[0]), np.append(b, b[0]); m = len(a) - 1; P = np.stack([at(a[:-1], b[:-1], a[1:] * 0 + h), at(a[1:], b[1:], a[1:] * 0 + h), at(a[1:], b[1:], a[1:] * 0 - d), at(a[:-1], b[:-1], a[1:] * 0 - d)], 1); s = Skin(P.reshape(-1, 3), (np.arange(m)[:, None, None] * 4 + np.array([(0, 2, 1), (0, 3, 2)])[None]).reshape(-1, 3)); s.normals(); s.c = np.tile(hx(c), (4 * m, 1)) * np.tile([1, 1, .55, .55], m)[:, None]; return s
def slit(at, u, z, w=.13, h=1.15, seed=0, foot=True):
    """an arrow slit in its dressed frame"""
    if far_(): return join([dark(at, u - w * .8, u + w * .8, z, z + h, .05)])
    Q = []; R = rs(seed); y = z - .05
    for i in range(4): t = (h + .10) / 4; e = .24 + .10 * (i % 2); Q += [(u - w / 2 - e, u - w / 2, y + .004, y + t - .004, .05), (u + w / 2, u + w / 2 + .34 - .10 * (i % 2), y + .004, y + t - .004, .05)]; y += t
    Q += [(u - .36, u + .36, z + h + .055, z + h + .28, .06), (u - .34, u + .34, z - .24, z - .055, .07)]; Q = [(a, b, c, d, e + .03) for a, b, c, d, e in Q]; L = [cuboids(at, Q, seed, LIME, .06, light=1.08), dark(at, u - w / 2 - .02, u + w / 2 + .02, z - .06, z + h + .06, .066)]
    return join(L)
# --- wood, many at a time
def bars(A, B, w, t, up=(0, 0, 1), c=OAKG, seed=0, rings=3, ch=.012, wob=.006, grain=3, end=None, tone=(.86, 1.12), dirt=0.0, ends=True):
    """hewn or sawn pieces from A[i] to B[i], w broad and t thick, `up` out of their broad side: chamfered, a little uneven, streaked along the grain"""
    A, B = np.atleast_2d(np.array(A, float)), np.atleast_2d(np.array(B, float)); n = len(A); R = rs(seed + 77); w, t = np.broadcast_to(np.asarray(w, float), (n,)), np.broadcast_to(np.asarray(t, float), (n,)); D = B - A; L = np.linalg.norm(D, axis=1); D = D / (L[:, None] + 1e-9); U = np.broadcast_to(np.array(up, float), (n, 3)); S = np.cross(D, U); bad = np.linalg.norm(S, axis=1) < 1e-6; S[bad] = np.cross(D[bad], V(.1, 1, .2)); S /= np.linalg.norm(S, axis=1, keepdims=True); U = np.cross(S, D)
    pal = np.array([hx(q) for q in (c if isinstance(c, (list, tuple)) else [c])]); base = pal[R.randint(len(pal), size=n)] * R.uniform(*tone, n)[:, None]
    if far_():
        x = np.array([-1, 1, 1, -1]) / 2; y = np.array([1, 1, -1, -1]) / 2; P = np.stack([(A if e == 0 else B)[:, None] + S[:, None] * (x[None] * w[:, None])[..., None] + U[:, None] * (y[None] * t[:, None])[..., None] for e in (0, 1)], 1).reshape(n, 8, 3); f = [(0, 1, 5), (0, 5, 4), (1, 2, 6), (1, 6, 5), (2, 3, 7), (2, 7, 6), (3, 0, 4), (3, 4, 7)] + ([(0, 3, 2), (0, 2, 1), (4, 5, 6), (4, 6, 7)] if ends else []); s = Skin(P.reshape(-1, 3), (np.arange(n)[:, None, None] * 8 + np.array(f)[None]).reshape(-1, 3)); v = (np.cross(s.p[s.f[0, 1]] - s.p[s.f[0, 0]], s.p[s.f[0, 2]] - s.p[s.f[0, 0]]) @ U[0]) < 0
        if v: s.f = s.f[:, ::-1]
        s.c = np.repeat(base, 8, 0) * .97; s = facets(s, np.clip(s.c, 0, 1)); return s
    hw, ht = w[:, None] / 2, t[:, None] / 2; e = np.minimum(np.minimum(ch, hw * .5), ht * .5); z0 = np.zeros((n, 1)); x = np.concatenate([-hw + e, z0 + R.uniform(-.3, .3, (n, 1)) * hw, hw - e, hw, hw, hw - e, z0 + R.uniform(-.3, .3, (n, 1)) * hw, -hw + e, -hw, -hw], 1); y = np.concatenate([ht, ht, ht, ht - e, -ht + e, -ht, -ht, -ht, -ht + e, ht - e], 1); m = 10; K = rings
    T = np.linspace(0, 1, K + 1); P = np.zeros((n, K + 1, m, 3)); C = np.zeros((n, K + 1, m, 3)); g = R.uniform(.84, 1.12, (n, 1, m)); lit = np.array([1.14, 1, 1.14, 1.08, .94, .92, .9, .92, .94, 1.08])
    for k, u in enumerate(T): q = 0 if k in (0, K) else 1; ox, oy = R.normal(0, wob * .6, (n, 1)) * q, R.normal(0, wob * .6, (n, 1)) * q; P[:, k] = (A + D * (L * u)[:, None])[:, None] + S[:, None] * (x + ox + R.normal(0, wob * .25, (n, m)) * q)[..., None] + U[:, None] * (y + oy + R.normal(0, wob * .25, (n, m)) * q)[..., None]; C[:, k] = base[:, None] * (g[:, 0] * R.uniform(.93, 1.07, (n, m)) * lit[None])[..., None]
    i, k = np.meshgrid(np.arange(K), np.arange(m), indexing='ij'); i, k = i.ravel(), k.ravel(); a, b = i * m + k, i * m + (k + 1) % m; f = np.concatenate([np.stack([a, b, b + m], 1), np.stack([a, b + m, a + m], 1)]); s = Skin(P.reshape(-1, 3), (np.arange(n)[:, None, None] * (K + 1) * m + f[None]).reshape(-1, 3))
    way = np.zeros((m, 2)); way[[0, 1, 2]] = (0, 1); way[[5, 6, 7]] = (0, -1); way[[3, 4]] = (1, 0); way[[8, 9]] = (-1, 0); N = S[:, None] * way[None, :, :1] + U[:, None] * way[None, :, 1:]; s.n = np.repeat(N[:, None], K + 1, 1).reshape(-1, 3).copy(); s.c = np.clip(C.reshape(-1, 3), 0, 1)
    if (np.cross(s.p[f[0, 1]] - s.p[f[0, 0]], s.p[f[0, 2]] - s.p[f[0, 0]]) @ s.n[f[0, 0]]) < 0: s.f = s.f[:, ::-1]
    O_ = [s]
    if ends:
        ec = hx(end) if end else None
        for e_, sg in ((0, -1), (K, 1)):
            q = P[:, e_]; cc = np.repeat((base * 1.05 if ec is None else np.tile(ec, (n, 1)) * R.uniform(.85, 1.08, (n, 1)))[:, None], m, 1) * R.uniform(.82, 1.08, (n, m, 1)); r = Skin(q.reshape(-1, 3), (np.arange(n)[:, None, None] * m + np.array([(0, i, i + 1) for i in range(1, m - 1)])[None]).reshape(-1, 3)); r.n = np.repeat(D * sg, m, 0); r.c = np.clip(cc.reshape(-1, 3), 0, 1)
            if (np.cross(r.p[3] - r.p[0], r.p[6] - r.p[0]) @ r.n[0]) < 0: r.f = r.f[:, ::-1]          # not by its first three points: they lie on one line
            O_.append(r)
    if grain:          # the ink of the grain: thin dark slivers along the broad sides
        cnt = np.maximum(0, np.round(L * grain * np.clip(w / .2, .4, 1.4) + R.uniform(-.5, .5, n))).astype(int); j = np.repeat(np.arange(n), cnt)
        if len(j):
            q = len(j); sd = np.where(R.rand(q) < .5, 1, -1)[:, None]; l0 = R.uniform(.02, .75, q); l1 = np.minimum(.985, l0 + R.uniform(.10, .45, q)); v = R.uniform(-.40, .40, q) * w[j]; dv = R.normal(0, .012, q); hh = np.clip(R.uniform(.0018, .0042, q), 0, .1); ps = []
            for u, x_, o in ((l0, 0, 0), ((l0 + l1) / 2, .5, 1), (l1, 1, 0), ((l0 + l1) / 2, .5, -1)): ps.append(A[j] + D[j] * (L[j] * u)[:, None] + S[j] * (v + dv * x_ + hh * o)[:, None] + U[j] * sd * (t[j] / 2 + wob * .55 + .0012)[:, None])
            r = Skin(np.stack(ps, 1).reshape(-1, 3), (np.arange(q)[:, None, None] * 4 + np.array([(0, 1, 2), (0, 2, 3)])[None]).reshape(-1, 3)); r.n = np.repeat(U[j] * sd, 4, 0); r.c = np.repeat(base[j] * R.uniform(.45, .66, q)[:, None], 4, 0); fn = np.cross(r.p[r.f[:, 1]] - r.p[r.f[:, 0]], r.p[r.f[:, 2]] - r.p[r.f[:, 0]]); bad = (fn * r.n[r.f[:, 0]]).sum(1) < 0; r.f[bad] = r.f[bad][:, ::-1]; O_.append(r)
    s = join(O_)
    if dirt: s.c = np.clip(s.c * (1 - .40 * ss(dirt, 0, s.p[:, 2]))[:, None], 0, 1)
    return s
def bar(a, b, w, t, up=(0, 0, 1), c=OAKG, seed=0, rings=3, **k): return bars([a], [b], w, t, up, c, seed, rings, **k)
# --- ivy
def ivy(at, u, z0, high, wide, seed, n=700, grow=.75):
    """stems that part as they climb, and leaves that lie over each other"""
    R = rs(seed); L = []; P = []
    def climb(a, b, d, l, r, dep):
        Q = [(a, b)]; k = max(2, int(l / .35))
        for i in range(k): d = d * .8 + R.normal(0, .35) * .5; a += math.sin(d) * l / k; b += math.cos(d) * l / k; a = np.clip(a, u - wide / 2, u + wide / 2); Q.append((a, b))
        Q = np.array(Q); P.append(Q)
        if not far_(): L.append(tube(at(Q[:, 0], Q[:, 1], np.full(len(Q), .055)), [r, r * .45], 4, len(Q), hx('#5b4a38')))
        if dep < 3:
            for _ in range(2 if dep else 4): i = R.randint(1, len(Q)); climb(Q[i, 0], Q[i, 1], R.uniform(-1.1, 1.1), l * R.uniform(.45, .8), r * .62, dep + 1)
    for i in range(max(1, int(wide / 1.3))): climb(u + R.uniform(-.3, .3) * wide, z0, R.uniform(-.3, .3), high * grow, .026, 0)
    Q = np.concatenate([np.stack([np.interp(np.linspace(0, len(q) - 1, 12), np.arange(len(q)), q[:, i]) for i in (0, 1)], 1) for q in P]); n = n // 7 if far_() else n; i = R.randint(len(Q), size=n); a, b = Q[i, 0] + R.normal(0, .15, n), np.maximum(z0 + .05, Q[i, 1] + R.normal(0, .14, n)); h = R.uniform(.05, .15, n); p = at(a, b, h); FA, FB, FN = frame_at(at, a, b); D = -FB * R.uniform(.4, 1, n)[:, None] + FA * R.normal(0, .7, n)[:, None] + FN * R.uniform(0, .35, n)[:, None]; N = FN + FA * R.normal(0, .35, n)[:, None] + FB * R.uniform(0, .5, n)[:, None]
    c = np.array([hx(q) for q in ('#4a6a30', '#587a38', '#41602d', '#668a42', '#395429')])[R.randint(5, size=n)] * R.uniform(.80, 1.16, n)[:, None]; k = 2.3 if far_() else 1.0; sz = R.uniform(.075, .135, n) * k
    s = (cards if far_() else lobed)(p, D, N, sz * 1.25, sz * 1.15, c, 0, .10); fn = np.cross(s.p[s.f[:, 1]] - s.p[s.f[:, 0]], s.p[s.f[:, 2]] - s.p[s.f[:, 0]]); bad = (fn * s.n[s.f[:, 0]]).sum(1) < 0; s.f[bad] = s.f[bad][:, ::-1]; return join(L + [s])
# --- roofs
def shakes(at, b0, b1, wide, seed, pal=SHAKE, w=.17, show=.26, th=.022, moss=.5, sag=0.0, long=1.55, jag=.25, fw=.34, fshow=.30, under='#4a3f35', light=1.0):
    """split shingles in rows from the eave (b0) to the ridge (b1). at(t, b, h): t from 0 to 1 across the slope, b metres up it, h out of it; wide(b): how wide the slope is there"""
    if far_(): w, show, th, jag = max(w, fw), max(show, fshow), th * 1.6, .1
    R = rs(seed + 5); n = max(1, int(math.ceil((b1 - b0) / show))); T0, T1, B0, B1 = [], [], [], []
    for i in range(n):
        b = b0 + i * (b1 - b0) / n; W = max(.05, wide(b)); m = max(1, int(round(W / w))); e = np.concatenate([[0], np.cumsum(R.uniform(.7, 1.3, m))]); e = e / e[-1]; off = (i % 2) * .5 / m; T0.append(e[:-1]); T1.append(e[1:]); B0.append(np.full(m, b) - R.uniform(0, jag, m) * show * .4); B1.append(np.full(m, min(b1 + .02, b + show * long)))
    t0, t1, a0, a1 = map(np.concatenate, (T0, T1, B0, B1)); n = len(t0); g = .05 * (t1 - t0) if not far_() else 0 * t0; t0, t1 = t0 + g, t1 - g; u = R.uniform(-.3, .3, n) * th; h0 = th * R.uniform(.9, 1.7, n)
    t = np.stack([t0, t1, t1, t0, t0, t1], 1); b = np.stack([a0, a0, a1, a1, a0, a0], 1); h = np.stack([h0 + u, h0 - u, 0 * h0 + .003, 0 * h0 + .003, 0 * h0 - .02, 0 * h0 - .02], 1); P = at(t, b, h); N = np.cross(P[:, 1] - P[:, 0], P[:, 3] - P[:, 0]); N /= np.linalg.norm(N, axis=1, keepdims=True) + 1e-9; D = P[:, 0] - P[:, 3]; D /= np.linalg.norm(D, axis=1, keepdims=True) + 1e-9
    P = np.concatenate([P[:, [0, 1, 2, 3]], P[:, [4, 5, 1, 0]]], 1); s = Skin(P.reshape(-1, 3), (np.arange(n)[:, None, None] * 8 + np.array([(0, 1, 2), (0, 2, 3), (4, 5, 6), (4, 6, 7)])[None]).reshape(-1, 3)); s.n = np.concatenate([np.repeat(N[:, None], 4, 1), np.repeat(D[:, None], 4, 1)], 1).reshape(-1, 3)
    c = np.array([hx(q) for q in pal])[R.randint(len(pal), size=n)] * R.uniform(.80, 1.14, n)[:, None] * light; c = c if not far_() else lerp(c.mean(0)[None], c, .62); mid = P[:, 0]; q = ss(.50, .72, noise(mid[:, 0] * .8 + seed, mid[:, 1] * .8, mid[:, 2] * .8) * .7 + .35 * R.rand(n)) * moss; c = lerp(c, np.array([hx(x) for x in ('#6d7b3c', '#7b8645', '#5f6d38')])[R.randint(3, size=n)], q[:, None] * .75)
    s.c = np.clip((c[:, None] * np.array([1.08, 1.04, .74, .74, .42, .42, .60, .60])[None, :, None] * (1 if far_() else R.uniform(.93, 1.07, (n, 8, 1)))).reshape(-1, 3), 0, 1); return s
def tiles(at, b0, b1, wide, seed, pal=TILE, w=.25, show=.36, h=.055, moss=.25, light=1.0):
    """burnt clay tiles, a hollow and a back by turns, row over row"""
    R = rs(seed + 5); k = 1
    if far_(): w, k = .5, 2
    n = max(1, int(round((b1 - b0) / show))); P, C, NN = [], [], []; m = max(1, int(round(wide((b0 + b1) / 2) / w))); x = np.array([0, .25, .50, .75, 1.0]) if not far_() else np.array([0, .5, 1]); y = h * np.sin(x * 2 * math.pi) * (1 if not far_() else 0); K = len(x)
    i, j = np.meshgrid(np.arange(n), np.arange(m), indexing='ij'); i, j = i.ravel(), j.ravel(); N = len(i); b = b0 + i * (b1 - b0) / n; e = R.uniform(-.012, .012, N); l0 = b + e; l1 = b + (b1 - b0) / n * 1.22; tw = R.normal(0, .010, N)
    t = (j[:, None] + x[None]) / m; lo = at(t, np.repeat(l0[:, None], K, 1), y[None] + .050 + tw[:, None] * (x[None] - .5)); hi = at(t, np.repeat(np.minimum(l1, b1 + .02)[:, None], K, 1), y[None] + .012); un = at(t, np.repeat(l0[:, None], K, 1), y[None] + .015); P = np.concatenate([lo, hi, un, lo], 1)
    f = [q for a in range(K - 1) for q in ((a, a + 1, K + a + 1), (a, K + a + 1, K + a), (2 * K + a, 2 * K + a + 1, 3 * K + a + 1), (2 * K + a, 3 * K + a + 1, 3 * K + a))]; s = Skin(P.reshape(-1, 3), (np.arange(N)[:, None, None] * 4 * K + np.array(f)[None]).reshape(-1, 3)); s.normals()
    c = np.array([hx(q) for q in pal])[R.randint(len(pal), size=N)] * R.uniform(.82, 1.12, N)[:, None] * light; c = c if not far_() else lerp(c.mean(0)[None], c, .6); mid = P[:, 0]; q = ss(.56, .76, noise(mid[:, 0] * .9 + seed, mid[:, 1] * .9, mid[:, 2] * .9) * .75 + .3 * R.rand(N)) * moss; c = lerp(c, hx('#7d7a45'), q[:, None] * .7); hol = .80 + .28 * (y / (h + 1e-9) * .5 + .5) if not far_() else np.full(K, .92)
    s.c = np.clip((c[:, None] * np.concatenate([hol * 1.05, hol * .82, hol * .45, hol * .6])[None, :, None]).reshape(-1, 3), 0, 1); return s
def thatch(at, b0, b1, wide, seed, pal=REED, th=.30, lay=.55, moss=.35, tuft=1.0):
    """reed laid thick, combed down in courses, its eave cut blunt; at its edges it lies down on the strips that close it (`gable_edge`)"""
    R = rs(seed + 5); W = wide((b0 + b1) / 2); nu, nb = (max(4, int(W / .30)), max(3, int((b1 - b0) / 1.1))) if far_() else (int(W / .11), int((b1 - b0) / .13)); Y = np.linspace(b0, b1, nb + 1)
    if far_(): k = np.arange(int(math.ceil((b1 - b0) / lay))) * lay + b0; Y = np.unique(np.clip(np.concatenate([k + .01, k + .15, k + lay - .01]), b0, b1)); nb = len(Y) - 1
    t, b = np.meshgrid(np.linspace(0, 1, nu + 1), Y, indexing='ij'); u = t * W; st = ((b - b0) / lay + (.25 * noise(u * .7 + seed, b * .3) if not far_() else 0)) % 1; q = noise(u * (9 if not far_() else 4.2) + seed, b * (1.1 if not far_() else .7)); g = noise(u * .8 + seed, b * .8)
    h = th + .035 * (1 - st) + .035 * (q - .5) + .09 * (g - .5) if not far_() else th + .03 * (1 - st); h = lerp(h, th, np.maximum(ss(.32, .02, np.minimum(u, W - u)), ss(.16, .01, b - b0))) - .10 * ss(.30, 0, b - b0); P = at(t, b, h); p = np.array([hx(c) for c in pal]); c = p[0] * (.80 + .42 * q)[..., None] * ((.80 + .26 * ss(0, .35, st)) if not far_() else (1.0 - (.05 + .13 * noise(u * 1.3 + seed, b * 2.1)) * ss(.2, 0, st)))[..., None]; c = lerp(c, p[2], (ss(.55, .75, g) * .5)[..., None]); c = lerp(c, hx('#7c8248') * (.7 + .5 * q)[..., None], (ss(.54, .72, noise(u * .45 + seed + 4, b * .5)) * moss)[..., None])
    i, k = np.meshgrid(np.arange(nu), np.arange(nb), indexing='ij'); a = (i * (nb + 1) + k).ravel(); s = Skin(P.reshape(-1, 3), np.concatenate([np.stack([a, a + nb + 1, a + nb + 2], 1), np.stack([a, a + nb + 2, a + 1], 1)])); s.normals(); s.c = np.clip(c.reshape(-1, 3), 0, 1); L = [s]
    e = np.linspace(0, 1, nu + 1); lo = [at(e, e * 0 + b0, e * 0 + th - .10), at(e, e * 0 + b0 + .06, e * 0 - .02), at(e, e * 0 + b0 + .5, e * 0 - .03)]
    for x, y, k in ((0, 1, .60), (1, 2, .42)): Q = np.concatenate([lo[y], lo[x]]); m = nu + 1; i = np.arange(nu); z = Skin(Q, np.concatenate([np.stack([i, i + 1, i + 1 + m], 1), np.stack([i, i + 1 + m, i + m], 1)])); z.normals(); z.c = np.clip(np.tile(p[1] * k, (2 * m, 1)) * (.8 + .4 * noise(np.tile(e, 2) * W * 14, seed))[:, None], 0, 1); L.append(z)
    if not far_():
        n = int(W * 26 * tuft); tt = R.uniform(0, 1, n); q = at(tt, tt * 0 + b0 + .02, R.uniform(0, th - .08, n)); d = at(tt, tt * 0 + b0 - .3, tt * 0) - at(tt, tt * 0 + b0, tt * 0); nn = at(tt, tt * 0 + b0, tt * 0 + .1) - at(tt, tt * 0 + b0, tt * 0); L.append(straws(q, d + R.normal(0, .04, (n, 3)), nn, R.uniform(.08, .20, n), .016, seed, pal))
        n = int(W * (b1 - b0) * 9 * tuft); tt, bb = R.uniform(0, 1, n), R.uniform(b0 + .2, b1, n); q = at(tt, bb, tt * 0 + th - .005); d = at(tt, bb - .3, tt * 0 + .05) - at(tt, bb, tt * 0); nn = at(tt, bb, tt * 0 + .1) - at(tt, bb, tt * 0); L.append(straws(q, d + R.normal(0, .03, (n, 3)), nn, R.uniform(.12, .30, n), .015, seed + 1, pal, (.72, 1.10)))
    return join(L)

"""ONLY=cave_drip_1 blender -b --factory-startup -P tools/sculpt/cave_drips.py -- <work>/drips
What dripping water has built in the old cave (Robin, 2026-12-28: "needs more details to not make it look so empty and "stoney"). Then tools/world/cave_shapes.sh packs them.
  cave_drip_1..4     what hangs, one metre long and .30 broad at its root, which lies at nought and reaches a little way up into the rock
  cave_mite_1..5     what stands, one metre high and .50 broad at its foot (4: broken off, its upper piece beside it)
  cave_curtain_1..3  a thin wall of it, hanging in folds: two metres along x, some 1.3 m down
  cave_flow_1..3     water turned to stone down a wall: the wall is behind it (towards +y here, -z in the game), its foot at nought
  cave_rim_1..2      small basins with a rim, each spilling into the next, falling away from the wall
The colour's alpha is how wet a spot is; at 1 it is water that stands in it. Laid by tools/world/cave_lay.js, drawn by game/shaders/cave_prop.gdshaderinc."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from wood import *
O = Out(sys.argv[sys.argv.index('--') + 1]); ONLY = os.environ.get('ONLY')
CREAM, BONE, OCHRE, RUST, GREY, SLATE = (hx(c) for c in ('#cdbf9f', '#b3a384', '#a07d4c', '#7d5030', '#857d70', '#5a5a5e'))


def want(n): return not ONLY or any(n.startswith(q) for q in ONLY.split(','))


def net(P, C, W=None):
    """a net of points [m, n, 3], closed the second way, as a skin that faces outward"""
    m, n = P.shape[:2]
    i, k = np.meshgrid(np.arange(m - 1), np.arange(n), indexing='ij')
    a, b = (i * n + k).ravel(), (i * n + (k + 1) % n).ravel()
    s = Skin.of(P.reshape(-1, 3), np.concatenate([np.stack([a, b, b + n], 1), np.stack([a, b + n, a + n], 1)]).tolist())
    s.c = np.clip(C.reshape(-1, 3), 0, 1)
    if W is not None: s.w = np.clip(W.reshape(-1), 0, .98)
    s.normals()
    return s


def lime(x, y, z, t, seed, wet=0.0, dark=0.0):
    """the colour of it: cream and bone in runs that follow the water down, a run of ochre or rust among them, grey where it is old and dry"""
    a = np.arctan2(y, x)
    run = noise(np.cos(a) * 2.6 + seed, np.sin(a) * 2.6, z * .35) * .65 + noise(np.cos(a) * 6 + seed, np.sin(a) * 6, z * .8) * .35
    c = lerp(BONE, CREAM, ss(.35, .62, run)[..., None])
    c = lerp(c, OCHRE, (ss(.62, .78, noise(np.cos(a) * 1.7 + seed + 9, np.sin(a) * 1.7, z * .3)) * .75)[..., None])
    c = lerp(c, RUST, (ss(.70, .82, noise(np.cos(a) * 3.1 + seed + 21, np.sin(a) * 3.1, z * .25)) * .55)[..., None])
    c = lerp(c, GREY, (ss(.50, .72, noise(x * 3 + seed, y * 3, z * 1.6 + 5)) * (.45 + dark))[..., None])
    return c * (.80 + .34 * noise(x * 14 + seed, y * 14, z * 9))[..., None]


def drip(seed, far, bend=.05, taper=.85, knots=1.0, fat=.15):
    """rings where it paused in its growth, ribs down its sides, no axis quite straight, the tip wet"""
    m, n = (12, 7) if far else (46, 16)
    t = np.linspace(-.18, 1, m)
    A = np.arange(n) / n * 2 * math.pi
    T, AA = np.meshgrid(t, A, indexing='ij')
    u = np.clip(T, 0, 1)
    ring = noise(T * 13 + seed, seed * .7, np.cos(AA) * .5) - .5
    lip = np.abs(((T * 6.5 + noise(T * 3 + seed, 2.2) * 1.6) % 1) - .5) * 2
    rib = noise(np.cos(AA) * 3.4 + seed, np.sin(AA) * 3.4, T * 1.4) - .5
    r = fat * (1 - u) ** taper * (1 + knots * (.24 * ring + .07 * (lip - .5) * (1 - u)) + .46 * rib) + .006
    r = r + .09 * np.exp(-np.clip(T + .18, 0, 9) / .10)
    cx = bend * (noise(T * 2.4 + seed, 7.1) - .5) * 2 * u + .012 * np.sin(T * 9 + seed)
    cy = bend * (noise(T * 2.1 + seed, 3.7) - .5) * 2 * u
    P = np.stack([cx + np.cos(AA) * r, cy + np.sin(AA) * r, -T], 2)
    c = lime(P[..., 0] * 3, P[..., 1] * 3, P[..., 2] * 2, T, seed) * (.92 + .08 * ss(.1, .8, lip) + .30 * rib)[..., None]
    c = c * lerp(.60, 1.0, ss(-.15, .22, T))[..., None]
    wet = .30 + .55 * ss(.55, 1.0, u) + .25 * ss(.52, .70, noise(np.cos(AA) * 2 + seed, np.sin(AA) * 2, 4.4))
    c = c * (1 - .25 * ss(.80, 1, u))[..., None]
    P[-1] = P[-1].mean(0)
    return net(P, c, wet)


def mite(seed, far, form):
    m, n = (14, 9) if far else (52, 22)
    t = np.linspace(-.22, 1, m)
    A = np.arange(n) / n * 2 * math.pi
    T, AA = np.meshgrid(t, A, indexing='ij')
    u = np.clip(T, 0, 1)
    rib = noise(np.cos(AA) * 3.0 + seed, np.sin(AA) * 3.0, T * 1.6) - .5
    lump = noise(np.cos(AA) * 1.5 + seed, np.sin(AA) * 1.5, T * 4.5) - .5
    if form == 'candle':        # slim and nearly even, with a cup worn into its top by the drop
        base = .105 * (1 - .28 * u) + .13 * np.exp(-u / .10)
        ring = .22 * (noise(T * 15 + seed, 1.1) - .5)
    elif form == 'cone':        # broad, run over from above in long folds, swollen here and there
        base = .185 * (1 - u) ** .72 + .055 * np.exp(-u / .12) + .022
        w = noise(T * 3.1 + seed, np.cos(AA) * .5, np.sin(AA) * .5)
        ring = .34 * (w - .5) + .20 * (np.abs(np.sin(AA * 3.5 + 2.2 * noise(T * 1.3 + seed, 4.4))) - .5) * (1 - .5 * u)
    else:                        # pagoda: plates that the splashing drops built one over the other
        base = .155 * (1 - .42 * u) + .10 * np.exp(-u / .09)
        w = (T * 7 + 2.4 * noise(T * 2.6 + seed, 6.1) + .55 * noise(np.cos(AA) * 1.4 + seed, np.sin(AA) * 1.4, T * 3)) % 1
        ring = (.16 + .34 * noise(T * 4 + seed, 9.4)) * (np.exp(-((w - .72) / .22) ** 2) - .35)
    r = base * (1 + ring + .34 * rib + .34 * lump) + .005
    top = ss(.90, 1.0, u)
    r = r * (1 - top * .55)
    cx = .05 * (noise(T * 1.8 + seed, 5.5) - .5) * 2 * u
    cy = .05 * (noise(T * 1.6 + seed, 8.8) - .5) * 2 * u
    z = T - .035 * top * (1 if form == 'candle' else .4)
    P = np.stack([cx + np.cos(AA) * r, cy + np.sin(AA) * r, z], 2)
    c = lime(P[..., 0] * 3, P[..., 1] * 3, P[..., 2] * 2, T, seed) * (.92 + .28 * ring + .34 * rib)[..., None]
    c = lerp(c, hx('#6d5a44') * (.75 + .5 * noise(P[..., 0] * 16, P[..., 1] * 16, T * 16))[..., None], (ss(.16, -.02, T + .10 * lump) * .85)[..., None])      # clay splashed about its foot
    wet = .28 + .50 * ss(.72, 1, u) + .28 * ss(.55, .7, noise(np.cos(AA) * 2 + seed, np.sin(AA) * 2, 1.4))
    P[-1] = P[-1].mean(0) - (V(0, 0, .02) if form == 'candle' else 0)
    return net(P, c, wet)


def snapped(seed, far):
    """broken off at half its height: pale and clean inside, with the rings of its growth, and what fell lies by it"""
    s = mite(seed, far, 'candle')
    cut = lambda p: .46 + .16 * p[:, 0] / .11 + .05 * (noise(p[:, 0] * 30, p[:, 1] * 30) - .5)
    over = s.p[:, 2] > cut(s.p)
    s0 = Skin(s.p.copy(), s.f[~over[s.f].all(1)].copy())
    s0.c, s0.w = s.c, s.w
    for k in range(3): s0.p[over, 2] = cut(s0.p)[over]          # the break itself is even, not the edge of a net
    low = trim(s0, lambda p: np.ones(len(p), bool))
    low.w = np.full(len(low.p), .3)
    low.normals()
    q = low.p[:, 2] > cut(low.p) - .004
    ring = low.p[q]
    ang = np.argsort(np.arctan2(ring[:, 1] - ring[:, 1].mean(), ring[:, 0] - ring[:, 0].mean()))
    ring = ring[ang]
    cen = ring.mean(0)
    R = [ring] + [cen + (ring - cen) * k for k in (.7, .45, .2)]
    C = [np.tile(CREAM * k, (len(ring), 1)) for k in (.95, .72, 1.05, .70)]
    face = net(np.array(R), np.array(C))
    if (face.n[:, 2]).mean() < 0: face.f = face.f[:, ::-1]; face.normals()
    up = trim(s, lambda p: p[:, 2] > .50)
    up.p = (up.p - V(0, 0, .5)) @ rot(0, math.pi / 2 - .10, 2.1).T + V(.22, -.10, .075)
    up.normals()
    return join([low, face, up])


def curtain(seed, far, long=1.3):
    """a sheet a finger thick, hanging in folds, striped along its lower edge as it grew down"""
    nx, nz = (34, 9) if far else (110, 30)
    X, T = np.meshgrid(np.linspace(-1, 1, nx), np.linspace(0, 1, nz))
    R = np.random.RandomState(seed)
    edge = .45 + .40 * noise(X * 2.2 + seed, 3.1) + .22 * noise(X * 7 + seed, 1.4)
    edge = edge * (.25 + .75 * np.sin((X + 1) / 2 * math.pi) ** .6) * long * 1.15
    fold = (.05 + .17 * T) * (np.sin(X * 7.0 + seed + 1.4 * noise(X * 1.6 + seed, 2)) + .45 * np.sin(X * 15 + seed * 2))
    fold *= .62
    z = -T * edge
    P = np.stack([X, fold, z + .28 * (T == 0) + .12 * noise(X * 1.4 + seed, 9) * (1 - T)], 2)
    v = (1 - T) * long * (.9 + .25 * noise(X * 1.1 + seed, 6.6))          # how far up from its lower edge: the stripes run with that edge
    s1, s2 = noise(v * 7 + seed, 4.2), noise(v * 13 + seed, 8.2)
    c = lerp(BONE, CREAM, ss(.2, .6, noise(X * 6 + seed, T * 3))[..., None])
    c = lerp(c, OCHRE, (ss(.44, .68, s1) * .34)[..., None])
    c = lerp(c, RUST, (ss(.56, .76, s2) * .30)[..., None])
    c = c * (.66 + .5 * ss(-.14, .14, fold))[..., None] * lerp(.62, 1, ss(0, .3, T))[..., None]
    s = sheet(P, c, .022)
    s.w[:] = np.clip(.25 + .6 * ss(.6, 1, np.interp(s.p[:, 2], [-1.6, 0], [1, 0])), 0, .95)
    L = [s]
    if not far:
        for i in range(16):       # where its edge drips
            x = R.uniform(-.92, .92)
            k = np.argmin(np.abs(P[-1, :, 0] - x))
            d = drip(seed + i, True, .02, .8, .7, .15)
            l = R.uniform(.10, .30)
            d.p = d.p * V(l * .9, l * .9, l) + P[-1, k] + V(0, 0, .03)
            d.normals(); L.append(d)
    return join(L)


def flow(seed, far, wide=1.0, high=2.6, tiers=5):
    """a frozen fall: one skirt under the other, each hanging out over the next, fluted like the pipes of an organ, with a fringe of small teeth along its lip"""
    R = np.random.RandomState(seed)
    per = 7 if far else 16
    nx = 30 if far else 104
    top = [high * (1 - i / tiers) ** 1.12 for i in range(tiers)] + [-.12]
    out = [.16 + .17 * i + R.uniform(-.05, .05) for i in range(tiers)]
    xs = np.linspace(-1.12, 1.12, nx)
    rows, tone, lips = [], [], []
    for i in range(tiers):
        zt = top[i] + .22 * (noise(xs * 1.7 + seed + i * 5, 2.2) - .5) * (2 if i else 1)
        zl = top[i + 1] + .22 * (noise(xs * 1.7 + seed + i * 5 + 5, 2.2) - .5) * 2 + .04
        a0 = out[i - 1] - .15 if i else .02
        w = wide * (.62 + .50 * (i + 1) / tiers)
        pipe = np.abs(np.sin(xs * (8.5 - .6 * i) * w + seed + i * 1.3 + 1.1 * noise(xs * 2.2 + seed, i * 3.1)))
        fine = noise(xs * 26 + seed, i * 7.3)
        for j in range(per):
            u = j / (per - 1)
            if u < .80:
                a = u / .80
                d = lerp(a0, out[i], math.sin(a * math.pi / 2) ** .75)
                z = lerp(zt, zl, a ** 1.15)
                k = a
            else:
                b = (u - .80) / .20
                d = lerp(out[i], out[i] - .17, b)
                z = zl - .035 * math.sin(b * math.pi) + .05 * b
                k = 1 - .6 * b
            belly = (1 - np.abs(xs / 1.12) ** 2.6)
            dep = d + (.105 * (pipe - .55) + .03 * (fine - .5)) * k + .10 * (noise(xs * 1.6 + seed + i * 3, u * 1.5) - .5)
            dep = dep * belly - .45 * (1 - belly)
            rows.append(np.stack([xs * w, .10 - dep, z], 1))
            tone.append(np.stack([np.full(nx, k), pipe, np.full(nx, 1.0 if u < .80 else .45), np.full(nx, u + i)], 1))
        lips.append((np.stack([xs * w, .10 - (out[i] + .02) * belly + .45 * (1 - belly), zl], 1), belly, pipe))
    P, Q = np.array(rows), np.array(tone)
    m, n = P.shape[:2]
    x, y, z = P[..., 0], P[..., 1], P[..., 2]
    run = noise(x * 6 + seed, 1.2, z * .22) * .6 + noise(x * 15 + seed, 3.3, z * .5) * .4
    c = lerp(BONE, CREAM, ss(.34, .60, run)[..., None])
    c = lerp(c, OCHRE, (ss(.55, .74, noise(x * 2.7 + seed + 3, z * .22)) * .8)[..., None])
    c = lerp(c, RUST, (ss(.66, .80, noise(x * 4.6 + seed + 7, z * .2)) * .65)[..., None])
    c = lerp(c, GREY, (ss(.55, .75, noise(x * 1.8 + seed, y * 2, z * 1.3)) * .4)[..., None])
    c = c * (.60 + .30 * Q[..., 1] * Q[..., 0] + .22 * Q[..., 0])[..., None] * Q[..., 2:3] * (.88 + .24 * noise(x * 20, y * 20, z * 7))[..., None]
    i, k = np.meshgrid(np.arange(m - 1), np.arange(n - 1), indexing='ij')
    a = (i * n + k).ravel()
    s = Skin(P.reshape(-1, 3), np.concatenate([np.stack([a, a + n, a + n + 1], 1), np.stack([a, a + n + 1, a + 1], 1)]))
    s.c = np.clip(c.reshape(-1, 3), 0, 1)
    s.normals()
    if s.n[:, 1].mean() > 0: s.f = s.f[:, ::-1]; s.normals()
    s.w = np.clip(.45 + .5 * ss(.45, .65, noise(x * 4 + seed, y * 2, z * .4 + 3)), 0, .95).reshape(-1)
    L = [s]
    for i, (lp, belly, pipe) in enumerate(lips[:-1]):
        for q in range(8 if far else 26):
            j = R.randint(3, n - 3)
            if belly[j] < .35 or (pipe[j] < .5 and R.rand() < .7): continue
            l = R.uniform(.07, .30) * (1.2 - .1 * i)
            d = drip(seed + i * 31 + q, True, .02, .8, .8, .15)
            d.p = d.p * V(l * .62, l * .62, l) + lp[j] + V(0, .075, .055)
            d.normals(); L.append(d)
    return join(L)


def rims(seed, far):
    """small basins the running water has built itself: each behind a thin crooked lip, each a finger's length lower than the last, still water in most of them; the skirt of it goes well down into the ground"""
    na, nr = (40, 15) if far else (132, 62)
    R = np.random.RandomState(seed); A = np.arange(na) / na * 2 * math.pi; D = np.linspace(0, 1, nr) ** .85; DD, AA = np.meshgrid(D, A, indexing='ij')
    out = 1.15 + .30 * (noise(np.cos(AA) * 1.5 + seed, np.sin(AA) * 1.5) - .5) * 2 + .10 * (noise(np.cos(AA) * 4 + seed, np.sin(AA) * 4) - .5)
    X, Y = np.cos(AA) * out * DD * 1.15, np.sin(AA) * out * DD
    q = np.array([(x + (.24 if j % 2 else 0), y) for j, y in enumerate(np.arange(-1.15, 1.2, .40)) for x in np.arange(-1.45, 1.5, .52)]); q = q + R.uniform(-.12, .12, q.shape); n = len(q)
    wx, wy = X + .16 * (noise(X * 3.1 + seed, Y * 3.1) - .5) * 2, Y + .16 * (noise(X * 3.1, Y * 3.1 + seed) - .5) * 2
    d = np.sqrt((wx[..., None] - q[:, 0]) ** 2 + ((wy[..., None] - q[:, 1]) * 1.2) ** 2); o = np.argsort(d, 2); near, next_ = o[..., 0], o[..., 1]; edge = np.take_along_axis(d, o, 2); edge = edge[..., 1] - edge[..., 0]
    level = .075 * (q[:, 1] + 1.1) / .40 + .022 * R.uniform(-1, 1, n)
    lip = ss(.085, .02, edge); top = np.maximum(level[near], level[next_]) + .030 + .014 * noise(X * 9 + seed, Y * 9)
    wet = (edge > .080) & (DD < .80) & (R.uniform(0, 1, n)[near] < .88)
    z = lerp(level[near] - .004, top, lip)
    fall = ss(.80, 1.0, DD); z = lerp(z, -.42, fall ** 1.5) + (1 - fall) * .03
    flute = noise(np.cos(AA) * 9 + seed, np.sin(AA) * 9, z * 2)
    c = lerp(BONE, CREAM, ss(.3, .7, noise(X * 5 + seed, Y * 5))[..., None]) * (.62 + .26 * lip)[..., None]; c = lerp(c, OCHRE * .8, (ss(.50, .75, noise(X * 1.8 + seed, Y * 1.8, 3)) * .55)[..., None])
    c = c * lerp(1, .72 + .5 * flute, fall)[..., None]; c = np.where(wet[..., None], hx('#2b2f2c'), c); c = lerp(c, hx('#6d5a44') * .72, (ss(.88, 1.0, DD) * .85)[..., None])
    i, k = np.meshgrid(np.arange(nr - 1), np.arange(na), indexing='ij'); a, b = (i * na + k).ravel(), (i * na + (k + 1) % na).ravel()
    s = Skin(np.stack([X, Y, z], 2).reshape(-1, 3), np.concatenate([np.stack([a, a + na, b + na], 1), np.stack([a, b + na, b], 1)])); s.c = np.clip(c.reshape(-1, 3), 0, 1); s.normals()
    if s.n[:, 2].mean() < 0: s.f = s.f[:, ::-1]; s.normals()
    s.w = np.where(wet, 1.0, .40).reshape(-1); return s


MAKE = {}
for i, (b, t, k) in enumerate([(.04, .92, 1.0), (.07, .60, 1.3), (.16, .85, 1.0), (.05, 1.25, .7)]): MAKE['cave_drip_%d' % (i + 1)] = lambda far, i=i, b=b, t=t, k=k: drip(11 + i * 7, far, b, t, k)
for i, f in enumerate(['candle', 'cone', 'pagoda']): MAKE['cave_mite_%d' % (i + 1)] = lambda far, i=i, f=f: mite(31 + i * 5, far, f)
MAKE['cave_mite_4'] = lambda far: snapped(52, far)
MAKE['cave_mite_5'] = lambda far: join([mite(61, far, 'cone'), mite(67, far, 'candle').move(np.diag([.8, .8, .62]), (.23, .06, 0)), mite(71, far, 'pagoda').move(np.diag([.6, .6, .40]), (-.12, -.22, 0))])
for i in range(3): MAKE['cave_curtain_%d' % (i + 1)] = lambda far, i=i: curtain(81 + i * 3, far, (1.3, .95, 1.6)[i])
for i, (w, h, t) in enumerate([(1.1, 2.6, 5), (1.45, 1.5, 3), (.80, 3.4, 6)]): MAKE['cave_flow_%d' % (i + 1)] = lambda far, i=i, w=w, h=h, t=t: flow(101 + i * 7, far, w, h, t)
for i in range(2): MAKE['cave_rim_%d' % (i + 1)] = lambda far, i=i: rims(121 + i * 11, far)
for k, f in MAKE.items():
    if want(k): O.add(k, f(False), f(True))
O.save()

"""ONLY=fallenTree_1,wreckedBoat blender -b --factory-startup -P tools/sculpt/shore.py -- <work>/shore
What Robin met first on the starter island and found wanting (Robin, 2026-12-28): the fallen tree ("like it has no textures"), the wreck ("a new model that looks like a crashed broken boat"),
the berry bush ("a specific berry bush (with variation), and the berries should just go from the bush when picked") and the stones and wood of the fire.
Every berryBush_n has a twin berryBush_n_bare: the same bush to the last leaf, without its berries."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from logs import *
O = Out(sys.argv[sys.argv.index('--') + 1]); ONLY = os.environ.get('ONLY'); X_, Y_, Z_ = V(1, 0, 0), V(0, 1, 0), V(0, 0, 1)
def want(n): return not ONLY or n in ONLY.split(',')
def grid(P, C, wrap=True, out=None):
    """a net of points [m, n, 3] as a skin; wrap: the last of each row meets the first. out: a point it is to face away from"""
    m, n = P.shape[:2]; i, k = np.meshgrid(np.arange(m - 1), np.arange(n if wrap else n - 1), indexing='ij'); a, b = (i * n + k).ravel(), (i * n + (k + 1) % n).ravel(); f = np.concatenate([np.stack([a, b, b + n], 1), np.stack([a, b + n, a + n], 1)]); s = Skin(P.reshape(-1, 3), f)
    q = s.p - (s.p.mean(0) if out is None else np.asarray(out)); v = np.einsum('ij,ij->i', q[f[:, 0]], np.cross(s.p[f[:, 1]] - s.p[f[:, 0]], s.p[f[:, 2]] - s.p[f[:, 0]])).sum()
    if v < 0: s.f = s.f[:, ::-1]
    s.c = np.clip(np.broadcast_to(C, P.shape).reshape(-1, 3), 0, 1).copy(); s.normals(); return s
def slivers(R, p, d, up, n, l, w, cols, spread=.03, t=.4):
    """a break: long splinters that stand on from it"""
    L = []; d = unit(d); S = unit(np.cross(d, up))
    for i in range(n): o = p + S * R.uniform(-1, 1) * spread + unit(up) * R.uniform(-.3, .3) * w; e = unit(d + S * R.uniform(-.16, .16) + unit(up) * R.uniform(-.14, .14)); m = l * R.uniform(.35, 1.1); L.append(board(o - e * .05, o + e * m, w * R.uniform(.6, 1.2), w * t, up, cols, R.randint(9999), 2, taper=.16, crack=0))
    return L
# ---------------------------------------------------------------- the fallen tree: an old pine blown over with its root
def dead(p, D, seed=0): u = p @ D; k = noise(p[:, 0] * 40 + seed, p[:, 1] * 40, p[:, 2] * 40) * .5 + noise(u * 3, p[:, 1] * 60, p[:, 2] * 60) * .5; return lerp(hx('#6a5d50'), hx('#a89b86'), ss(.25, .75, k)[:, None])
def rooty(seed): return lambda t, a, p: lerp(hx('#4c3426'), hx('#8a6145'), ss(.3, .72, .55 * noise(np.cos(a) * 3 + seed, np.sin(a) * 3, t * 5) + .45 * noise(p[:, 0] * 26, p[:, 1] * 26, p[:, 2] * 26))[:, None])
def shelf(c, d, r, seed):
    """a bracket fungus: grey crown, a band of rust, a pale rim"""
    d = unit(V(d[0], d[1], 0)); s = V(-d[1], d[0], 0); prof = [(.02, .42, '#5b524b'), (.42, .40, '#6a5f56'), (.70, .28, '#4d443e'), (.86, .17, '#9a5328'), (.96, .07, '#cf8f4a'), (1.0, .0, '#efdcae'), (.90, -.05, '#e6d3a8'), (.02, -.10, '#cdb88f')]; A = np.linspace(-1.75, 1.75, 15)
    P = np.array([[V(*c) + (d * math.cos(a) + s * math.sin(a)) * q * r * (1 + .10 * math.sin(a * 5 + seed)) + Z_ * h * r for a in A] for q, h, _ in prof]); C = np.array([[hx(x) * (.86 + .3 * noise(a * 3 + seed, q * 6)) for a in A] for q, h, x in prof]); return grid(P, C, False, V(*c) - d * r * .4)
def fallen(far):
    R = np.random.RandomState(31); L = []; nx, up_, dn = (54, 20, 4) if far else (226, 52, 6); A = np.concatenate([np.linspace(-.62, math.pi + .62, up_, endpoint=False), np.linspace(math.pi + .62, 2 * math.pi - .62, dn, endpoint=False)]); xs = np.linspace(-2.30, 2.42, nx)
    cz = lambda x: .20 + .03 * np.sin(x * 1.1) + .05 * ss(-1.4, -2.3, x); cy = lambda x: .05 * np.sin(x * .9 + .5); r0 = lambda x: np.interp(x, [-2.3, -1.5, 0, 2.5], [.37, .32, .265, .205])
    AA, X = np.meshgrid(A, xs); ca, sa = np.cos(AA), np.sin(AA); r = r0(X); fl = ss(-1.45, -2.30, X)
    e, w = cells(AA / 6.2832 * 21, X / .155 + .5 * noise(ca * 3, sa * 3, X * 2), 5); e2, w2 = cells(AA / 6.2832 * 48, X / .05, 9); pl = ss(.03, .26, e); fine = noise(ca * 11 + w * 9, sa * 11, X * 24)
    c = lerp(hx('#2a201b'), lerp(lerp(hx('#6d5547'), hx('#94826f'), w[..., None]), hx('#a0633f'), (ss(.62, .9, w2) * .55)[..., None]) * (.72 + .5 * fine)[..., None] * (.80 + .20 * ss(.05, .3, e2))[..., None], pl[..., None]); h = .020 * pl + .006 * ss(.05, .3, e2) * pl + .008 * (fine - .5)
    off = ss(.565, .60, noise(X * .85 + 3.3, ca * 1.5 + 2, sa * 1.5) + .10 * (w - .5)) * (1 - fl); st = noise(AA * 13, X * .7, 3); crk = ss(.66, .74, noise(AA * 8 + 2, X * .55, 7)); wood = lerp(hx('#6d6050'), hx('#bfb094'), ss(.30, .70, .5 * st + .5 * noise(AA * 17, X * 2.4, 5))[..., None]) * (1 - .70 * crk)[..., None]        # where the bark has come off: grey wood, cracked along its length
    c = lerp(c, wood, off[..., None]); h = h * (1 - off) + off * (-.016 - .012 * crk); edge = off * (1 - off) * 4; c = c * (1 - .55 * edge)[..., None]
    m = ss(.36, .60, sa * .62 + 1.05 * (fbm(X * 1.5 + 7, ca * 1.8, sa * 1.2) - .5) + .30 * (noise(X * 8, AA * 5) - .5) + .10 * (1 - pl)) * ss(2.35, 2.1, X) * (1 - .55 * off); tuft = noise(X * 17, AA * 6.5, 2) * .6 + noise(X * 38, AA * 15, 4) * .4; mc = lerp(lerp(hx('#2c4019'), hx('#5b7a2b'), ss(.28, .55, tuft)[..., None]), hx('#a3b34e'), (ss(.56, .78, tuft) * .8)[..., None]) * (.78 + .44 * noise(X * 3.1, AA * 1.7, 8))[..., None]; c = lerp(c, mc, m[..., None]); h = h * (1 - .7 * m) + m * (.008 + .034 * tuft)
    lit = ss(.35, .6, noise(X * 5, ca * 4, sa * 4)) * ss(.25, -.1, sa); c = lerp(c, hx('#8f9a80') * (.8 + .4 * fine)[..., None], (lit * .38 * (1 - m) * (1 - off))[..., None])        # pale lichen on its sides
    c = c * (.55 + .45 * ss(-.75, .1, sa))[..., None]; r = r * (1 + .05 * (noise(X * 1.3, ca * 1.4, sa * 1.4) - .5)) + h + fl * (.07 + .075 * np.cos(AA * 5 + .6)); jag = np.zeros_like(X); jr = R.uniform(0, 1, len(A)); jag[-1] = .30 * jr ** 2 + .05; jag[-2] = .10 * jr
    P = np.stack([X + jag, cy(X) + ca * r, cz(X) + sa * r], 2); L.append(grid(P, c))
    # the break: torn wood, pale at the rim and rotten in the heart
    cen = V(2.42, cy(2.42), cz(2.42)); ring = P[-1]; n = len(A); Q, C = [ring], [np.tile(hx('#a98a62'), (n, 1))]
    for u, dx, k in ((.86, .10, 1.0), (.66, -.02, .8), (.45, -.14, .55), (.22, -.30, .40), (.03, -.36, .3)): q = cen + (ring - cen) * u; q[:, 0] = 2.42 + dx + R.uniform(-.09, .16, n) * u; Q.append(q); C.append(lerp(hx('#4e392a'), hx('#c2a274'), np.clip(k * R.uniform(.7, 1.15, n), 0, 1)[:, None]))
    L.append(grid(np.array(Q), np.array(C), True, cen - X_ * .6))
    if not far:
        for i in range(17): a = R.uniform(-.4, 3.5); rr = .19 * R.uniform(.45, 1.0); L += slivers(R, cen + V(-.03, math.cos(a) * rr, math.sin(a) * rr), V(1, math.cos(a) * .12, math.sin(a) * .12), V(0, math.cos(a), math.sin(a)), 1, .34, .040, ['#c2a274', '#ab8a5e', '#96805f'], .02, .45)
    # stubs and dead boughs
    for x, a, l, q, long in ((-1.05, 1.05, .52, .062, 0), (-.35, 2.35, .30, .050, 0), (.35, .55, .38, .046, 0), (.72, 1.85, .95, .046, 1), (1.30, 2.65, .60, .038, 1), (1.62, .95, .72, .034, 1), (-.62, .10, .26, .045, 0), (2.02, 1.45, .28, .030, 0)):
        d = unit(V(.55, math.cos(a), math.sin(a))); b = V(x, float(cy(x)), float(cz(x))) + V(0, math.cos(a), math.sin(a)) * float(r0(x)) * .80; bend = V(R.uniform(-.05, .16), 0, R.uniform(.0, .12)) * l; pts = [b, b + d * l * .30, b + d * l * .65 + bend * .5, b + d * l + bend]; rad = [q * 1.75, q * 1.05, q * .8, q * (.28 if long else .62)]; s = tube(pts, rad, 6 if far else 9, 5 if far else 11, None, None if far else (lambda t, A_: .16 * (noise(np.cos(A_) * 3 + x * 9, np.sin(A_) * 3, t * 9) - .5) + .07 * np.sin(A_ * 7)), cap=True); s.c = dead(s.p, d, x * 7) * lerp(.55, 1, ss(.0, .25 * l, (s.p - b) @ d))[:, None]; m = ss(.35, .7, s.n[:, 2] + .5 * (noise(s.p[:, 0] * 9, s.p[:, 1] * 9, s.p[:, 2] * 9) - .5)) * ss(.55 * l, .1 * l, (s.p - b) @ d); s.c = lerp(s.c, hx('#6d8434') * (.6 + .8 * noise(s.p[:, 0] * 30, s.p[:, 1] * 30, s.p[:, 2] * 30))[:, None], m[:, None]); L.append(s); tip = pts[-1]
        if not far and not long: L += slivers(R, tip, d, V(-d[2], 0, d[0]), 5, .15, .020, ['#b8a586', '#9c8b70'], q * .5, .5)
        if long:
            for j in range(2 if far else 5): u = R.uniform(.35, .98); e = spline(np.array(pts), u); L += twigged(R, e, unit(d + rnd(R, 1)[0] * .75 + Z_ * .1), R.uniform(.22, .42), .009, hx('#8b7d6a') * R.uniform(.8, 1.1), 0, 1 if far else 2, 3 if far else 4)
    # the root: what was the ground stands on edge, moss on the side that was up and earth on the other, the roots torn out of it
    f = Field((-2.95, -1.15, -.40), (-1.95, 1.15, 1.35), .030 if not far else .06); f.ell((-2.40, 0, .34), (.17, .80, .78), 0); f.ell((-2.36, -.34, .62), (.16, .42, .38), .1); f.ell((-2.38, .42, .52), (.15, .46, .44), .1); f.push(lambda x, y, z: .16 * (fbm(x * 3, y * 3.4, z * 3.4) - .5) + .06 * (noise(x * 13, y * 13, z * 13) - .5)); s = whole(f.mesh(900 if far else 11000), .2); s.normals(); p = s.p; g = noise(p[:, 0] * 9, p[:, 1] * 9, p[:, 2] * 9) * .35 + noise(p[:, 0] * 31, p[:, 1] * 31, p[:, 2] * 31) * .65; s.p = p + s.n * (.045 * (g - .4))[:, None]; s.normals(); s.c = lerp(hx('#36271d'), hx('#7a5b40'), ss(.22, .78, g)[:, None]); m = ss(-.15, .45, s.n[:, 0] + .8 * (noise(p[:, 0] * 5, p[:, 1] * 5, p[:, 2] * 5) - .5) + .25 * ss(.7, 1.1, p[:, 2])); s.c = lerp(s.c, lerp(lerp(hx('#2b3d18'), hx('#56722a'), ss(.28, .52, g)[:, None]), hx('#94a548'), (ss(.55, .74, g) * .75)[:, None]) * (.74 + .5 * noise(p[:, 0] * 3, p[:, 1] * 3, p[:, 2] * 3 + 4))[:, None], (m * .92)[:, None]); L.append(s)
    n = 9 if far else 17
    for i in range(n):
        a = i / n * 6.2832 + R.uniform(-.14, .14); d = V(0, math.cos(a), math.sin(a)); l = R.uniform(.82, 1.22) * (1 if d[2] > -.25 else .55); c0 = V(-2.42, 0, .34); q = R.uniform(.050, .095); bow = R.uniform(-.30, .30); s_ = V(0, -d[2], d[1]); ws = R.uniform(0, 6)
        pts = [c0 + d * .06 + V(.02, 0, 0), c0 + d * l * .28 + V(-.13, 0, 0) + s_ * bow * .10, c0 + d * l * .55 + V(-.17 + .05 * math.sin(ws), 0, 0) + s_ * bow * .30, c0 + d * l * .80 + V(-.16 + .10 * math.sin(ws * 2), 0, 0) + s_ * bow * .45, c0 + d * l + V(-.20 + .16 * math.sin(ws * 3), 0, 0) + s_ * bow * .8 - Z_ * .06]; rad = [q * 1.5, q, q * .72, q * .42, .008]; L.append(tube(pts, rad, 5 if far else 7, 7 if far else 15, rooty(i), None if far else (lambda t, A_, i=i: .22 * (noise(np.cos(A_) * 2 + i, np.sin(A_) * 2, t * 8) - .5) + .06 * np.sin(A_ * 5 + i))))
        for j in range(0 if far else 3): u = R.uniform(.35, .85); b = spline(np.array(pts), u); e = unit(d * R.uniform(.3, 1) + s_ * R.choice([-1, 1]) * R.uniform(.5, 1) - X_ * R.uniform(-.1, .6)); m = R.uniform(.18, .46); k = np.interp(u, np.linspace(0, 1, 5), rad) * .62; L.append(tube([b, b + e * m * .4 + rnd(R, 1)[0] * .04, b + e * m * .75 + rnd(R, 1)[0] * .06, b + e * m - Z_ * .07], [k, k * .7, k * .4, .003], 5, 7, rooty(i + j * 31)))
    for i in range(0 if far else 34): a = R.uniform(-.5, 3.6); q = R.uniform(.2, .95); b = V(-2.55, math.cos(a) * q, .34 + math.sin(a) * q); L.append(tube([b, b + V(-.06, R.uniform(-.06, .06), -.05), b + V(-.08 + R.uniform(-.04, .04), R.uniform(-.09, .09), -R.uniform(.10, .30))], [.0055, .004, .0012], 3, 4, hx('#6b4c38') * R.uniform(.7, 1.2)))
    for i in range(5 if far else 7):
        a = .35 + i / 7 * 6.2832; d = V(0, math.cos(a), math.sin(a)); c0 = V(-1.45, 0, .22); t_ = V(0, -d[2], d[1]) * R.uniform(-.12, .12); q = tube([c0 + d * .12, c0 + d * .30 + V(-.36, 0, 0), c0 + d * .47 + V(-.68, 0, 0) + t_, c0 + d * .76 + V(-.88, 0, 0) + t_ * 2, c0 + d * 1.02 + V(-.98, 0, 0) + t_ * 3], [.10, .115, .088, .055, .012], 6 if far else 14, 6 if far else 22, None, None if far else (lambda t, A_, i=i: .26 * (noise(np.cos(A_) * 3 + i, np.sin(A_) * 3, t * 9) - .5) + .07 * np.sin(A_ * 6 + 3 * t)), cap=True); p = q.p; q.normals(); g = noise(p[:, 0] * 30, p[:, 1] * 30, p[:, 2] * 30); q.c = lerp(hx('#3a2c23'), hx('#80695a'), ss(.25, .75, .6 * g + .4 * noise(p[:, 0] * 5, p[:, 1] * 22, p[:, 2] * 22))[:, None]); m = ss(.10, .62, q.n[:, 2] + .9 * (noise(p[:, 0] * 7, p[:, 1] * 7, p[:, 2] * 7) - .5)); q.c = lerp(q.c, lerp(hx('#2f431a'), hx('#8ea143'), ss(.3, .75, g)[:, None]), m[:, None]); L.append(q)        # the trunk goes over into its roots
    for y, z, q in ((-.45, .70, .10), (.38, .92, .075), (.12, .12, .12), (-.70, .30, .07), (.62, .44, .06)): L.append(cobble((-2.56, y, z), (q * .7, q, q * .8), int(q * 999), ['#8a847d', '#77716b'], 9 if not far else 6, 7 if not far else 4))
    if not far: L += [shelf((x, float(cy(x)) + math.cos(a) * float(r0(x)) * .98, float(cz(x)) + math.sin(a) * float(r0(x)) * .98), V(0, math.cos(a), 0), q, i) for i, (x, a, q) in enumerate(((-.98, .42, .125), (-.80, .20, .090), (-1.16, .12, .075), (1.02, .30, .10), (1.18, .52, .065), (-.10, 2.80, .115), (.08, 3.0, .08), (1.85, 2.72, .09)))]
    s = join(L); ao(s, .055, .62, 0.0); return s
if want('fallenTree_1'): O.add('fallenTree_1', fallen(False), fallen(True))
# ---------------------------------------------------------------- the wreck. She ran up the beach, struck a rock and broke her back on it: the bow lies up on the sand over on her side, open to him who wakes beside her (0, 2.4), the stern in the surf.
# The ground under her climbs from the sea (which stands at .37) toward -x and toward +y.
LN, NS = 3.30, 7
def bw(t): return 1.04 * np.clip(1 - np.abs(t) ** 2.7, 0, 1) ** .82 + .02
def kz(t): return .02 + .60 * np.abs(t) ** 4.2
def sz(t): return .74 + .68 * np.abs(t) ** 2.5
def hull(t, u, o=0.0):
    t, u = np.asarray(t, float), np.asarray(u, float); a = u * math.pi / 2; return np.stack(np.broadcast_arrays(t * LN * (.86 + .14 * u), (bw(t) + o) * np.sin(a) ** .82, kz(t) + (sz(t) - kz(t)) * (1 - np.cos(a) ** 1.15) - o * .3), -1)
BREAK = ['#c4a272', '#b08c5f', '#d0b184']
def strake(R, s, i, t0, t1, rag, far, spring=0.0):
    """one plank of her side from t0 to t1; rag: which ends are torn; spring: how far its torn end has sprung out"""
    u0, u1 = i / NS - .020, (i + 1) / NS + .012; m = max(4, int((t1 - t0) * (9 if far else 21))); T = np.linspace(t0, t1, m); us = np.array([0, .06, .22, .40, .58, .76, .94, 1, .94, .6, .3, .06]) if not far else np.array([0, .06, .5, .94, 1, .5]); ou = np.array([.030, .042, .038, .034, .030, .025, .018, .010, -.006, -.002, .002, .010]) if not far else np.array([.030, .042, .034, .018, .004, .0]); n = len(us); P, C = np.zeros((m, n, 3)), np.zeros((m, n, 3)); jg = R.uniform(-1, .35, (2, n)) * .055; jg[:, :] = np.where(R.rand(2, n) < .25, jg * 1.9, jg); tone = R.uniform(.80, 1.16); free = np.abs(T - (t1 if rag[1] else t0)); k = spring * ss(.34, 0, free) ** 1.5 if spring else T * 0
    red = i == NS - 1; inner = np.arange(n) > (7 if not far else 4)
    for j, t in enumerate(T):
        t_ = t - (jg[0] if j == 0 and rag[0] else 0) + (jg[1] if j == m - 1 and rag[1] else 0); q = hull(np.clip(t_, -.985, .985), lerp(u0, u1, us).clip(0, 1.0), ou + k[j]); q[:, 1] *= s; P[j] = q; g = noise(np.arange(n) * 2.3 + i * 5 + s, t * 6, 1); g2 = noise(np.arange(n) * 5.1 + i * 3, t * 26, s + 3); hi = np.clip((i + us) / NS + .35 * (g - .5), 0, 1)
        col_ = lerp(lerp(hx('#3b2d25'), hx('#7c6149'), ss(.10, .55, hi)[:, None]), hx('#a28d72'), (ss(.55, 1, hi) * .8)[:, None]) * tone * (.66 + .42 * g + .22 * g2)[:, None]; col_ = lerp(col_, hx('#5f6b4a') * (.7 + .5 * g2)[:, None], (ss(.42, .10, hi) * .45 * ss(.35, .65, g))[:, None])
        if red: col_ = lerp(col_, hx('#9c3f2c') * (.72 + .5 * g2)[:, None], (ss(.60, .42, g2 * .6 + g * .4) * .85 * ~inner)[:, None])
        col_[inner] = (hx('#7d644b') * tone * (.62 + .55 * g + .2 * g2)[:, None])[inner]; col_[0] *= .45; C[j] = col_
    L = [loft(P, C, X_ * -1, X_, hx('#c3a37a'))]
    if far: return L
    for t in np.arange(t0 + .02, t1 - .015, .085): q = hull(np.array([t]), np.array([u0 + .030]), .045 + (np.interp(t, T, k)))[0]; q[1] *= s; o = unit(V(0, s, -.35)); L.append(log(q, q + o * .009, .013, .009, '#4c4a4a', None, 5, 1, 0, end='#5d5a58'))
    for end, tt, d in ((0, t0, -1), (1, t1, 1)):
        if rag[end]:
            for u in R.uniform(.12, .92, 4): v = lerp(u0, u1, u); a = hull(np.array([tt - d * .03]), np.array([v]), .018 + k[-1 if end else 0])[0]; b = hull(np.array([np.clip(tt + d * .06, -.98, .98)]), np.array([v]), .018 + k[-1 if end else 0] * 1.15)[0]; a[1] *= s; b[1] *= s; L += slivers(R, a, b - a, V(0, s, .4), 1, .30, .040, BREAK, .0, .42)
    return L
def rib(R, t, s, top, far):
    """a rib up one side of her; top under 1: broken off there"""
    U = np.linspace(.0, .97 * top, 9); q = hull(np.full(9, t), U, -.030); q[:, 1] *= s; k = lock(q, [.034, .036, .034, .030], [.036, .038, .034, .028], lambda p, s=s: unit(V(0, -p[1], .8)), 6 if far else 16, 0, 4 if far else 6); k.c = lerp(hx('#54402f'), hx('#8e7356'), ss(.3, .7, noise(k.p[:, 0] * 30 + t * 9, k.p[:, 1] * 7, k.p[:, 2] * 7))[:, None]); L = [k]
    if top < 1 and not far: L += slivers(R, q[-1], q[-1] - q[-2], V(1, 0, 0), 5, .17, .030, BREAK, .02, .7)
    return L
def keel(R, T, far, br):
    q = np.stack([T * LN * .86, T * 0, kz(T) - .045], 1); k = lock(q, [.046] * 2, [.066] * 2, Z_, 10 if far else 26, 0, 6); k.c = hx('#4f3b2d') * (.7 + .6 * noise(k.p[:, 0] * 3, k.p[:, 1] * 40, k.p[:, 2] * 40))[:, None]; L = [k]; e = q[br]; d = q[br] - q[br - 1 if br else 1]
    return L + ([] if far else slivers(R, e, d, Z_, 9, .42, .050, BREAK, .035, .8))
def rail(s, t0, t1, far): T = np.linspace(t0, t1, 14); q = hull(T, np.full(14, .985), .014); q[:, 1] *= s; q[:, 2] += .022; k = lock(q, [.040] * 2, [.028] * 2, Z_, 7 if far else 20, 0, 4 if far else 6); k.c = hx('#8a6d50') * (.72 + .5 * noise(k.p[:, 0] * 6, k.p[:, 1] * 40))[:, None]; return k
def thwart(x, z, w, far, broken=None):
    c = ['#8b6d4e', '#7f6349']
    return [board((x, -w, z), (x, w, z), .20, .04, c=c, seg=6)] if broken is None else [board((x, broken * w, z), (x + .04, broken * w * .15, z - .05), .20, .04, c=c, rag=.08)]
def bowhalf(far):
    R = np.random.RandomState(77); L = []        # the side towards him (+1) is stove in: its upper planks are gone and her ribs stand bare
    torn = {(1, 6): [(-.985, -.60, 0)], (1, 5): [(-.985, -.50, .10)], (1, 4): [(-.985, -.63, 0), (-.30, -.02, 0)], (1, 3): [(-.985, -.36, .14)], (1, 2): [(-.985, -.10, 0)], (1, 1): [(-.985, .04, 0)], (1, 0): [(-.985, .07, 0)], (-1, 0): [(-.985, .05, 0)], (-1, 1): [(-.985, .0, 0)], (-1, 2): [(-.985, -.08, 0)], (-1, 3): [(-.985, .03, .10)], (-1, 4): [(-.985, -.14, 0)], (-1, 5): [(-.985, -.05, 0)], (-1, 6): [(-.985, -.20, .16)]}
    for (s, i), l in torn.items():
        for a, b, sp in l: L += strake(R, s, i, a, b, (a > -.9, 1), far, sp)
    for t, l, r_ in ((-.86, 1, 1), (-.72, 1, 1), (-.58, 1, .97), (-.45, 1, 1), (-.32, 1, .62), (-.19, 1, .93), (-.06, .72, .50)): L += rib(R, t, -1, l, far) + rib(R, t, 1, r_, far)
    L += keel(R, np.linspace(-.97, .04, 20), far, -1) + [rail(-1, -.96, -.24, far), rail(1, -.96, -.62, far)]
    P = [V(-2.62, 0, .40), V(-2.98, 0, .80), V(-3.24, 0, 1.32), V(-3.32, 0, 1.78), V(-3.30, 0, 2.08), V(-3.14, 0, 2.27), V(-2.96, 0, 2.25), V(-2.90, 0, 2.11), V(-2.99, 0, 2.03), V(-3.07, 0, 2.10)]; k = lock(P, [.125, .125, .115, .090, .068, .052, .044, .036, .030, .024], [.110, .108, .104, .068, .050, .042, .037, .034, .032, .030], Y_, 18 if far else 52, 0, 6 if far else 10); g = np.sin(np.linspace(0, 1, 19 if far else 53).repeat(6 if far else 10)[:len(k.p)] * 95); k.c = lerp(hx('#5d4532'), hx('#93775a'), ss(.3, .7, noise(k.p[:, 0] * 16, k.p[:, 1] * 24, k.p[:, 2] * 7))[:, None]) * np.where((g > .55) & (k.p[:, 2] > 1.0), .50, 1)[:, None]; L.append(k)
    for x, z, w, b in ((-1.75, .60, .74, None), (-1.05, .50, .88, -1), (-.42, .47, .90, -1)): L += thwart(x, z, w, far, b)
    for x0, x1, y in ((-2.1, -.9, -.24), (-2.2, -.7, .0), (-1.9, -1.1, .24)): L.append(board((x0, y, .20), (x1, y, .17), .20, .025, c=PL, rag=.03))
    return L
def sternhalf(far):
    R = np.random.RandomState(41); L = []        # her side toward him has a hole beaten through it
    torn = {(1, 0): [(.08, .985, 0)], (1, 1): [(.12, .985, 0)], (1, 2): [(.05, .30, 0), (.60, .985, 0)], (1, 3): [(.16, .34, .08), (.66, .985, 0)], (1, 4): [(.20, .42, 0), (.58, .985, 0)], (1, 5): [(.10, .985, .12)], (1, 6): [(.30, .985, 0)], (-1, 0): [(.10, .985, 0)], (-1, 1): [(.05, .985, 0)], (-1, 2): [(.20, .985, 0)], (-1, 3): [(.12, .985, .1)], (-1, 4): [(.26, .985, 0)], (-1, 5): [(.34, .985, 0)], (-1, 6): [(.40, .985, 0)]}
    for (s, i), l in torn.items():
        for a, b, sp in l: L += strake(R, s, i, a, b, (1, b < .9), far, sp)
    for t, l, r_ in ((.14, .55, .84), (.27, .8, 1), (.40, 1, 1), (.53, 1, 1), (.67, 1, 1), (.82, 1, 1)): L += rib(R, t, -1, l, far) + rib(R, t, 1, r_, far)
    L += keel(R, np.linspace(.02, .97, 20), far, 0) + [rail(-1, .44, .96, far), rail(1, .34, .96, far)]
    P = [V(2.62, 0, .40), V(2.98, 0, .80), V(3.22, 0, 1.30), V(3.30, 0, 1.62)]; k = lock(P, [.125, .120, .110, .085], [.110, .108, .100, .085], Y_, 8 if far else 18, 0, 8); k.c = hx('#745a43') * (.70 + .6 * noise(k.p[:, 0] * 16, k.p[:, 1] * 24, k.p[:, 2] * 7))[:, None]; L.append(k); L += [] if far else slivers(R, P[-1], V(.05, 0, 1), Y_, 8, .30, .05, BREAK, .05, .8)
    for x, z, w, b in ((1.05, .50, .86, 1), (1.85, .62, .70, None)): L += thwart(x, z, w, far, b)
    q = hull(np.array([.80]), np.array([.93]), .10)[0]; L += [log(q + V(.02, .04, .62), q + V(.16, .10, -.42), .040, .036, PL, 71, 9, 6, .03), board(q + V(.13, .10, -.30), q + V(.30, .15, -1.18), .26, .040, Y_, ['#7f6349'], 72, 6, rag=.02), cord([q + V(.05, -.10, .02), q + V(.0, .10, .06), q + V(.10, .12, .0), q + V(.12, -.08, -.03)], .014)]        # the steering oar still hangs at her side
    return L
def sail(R, x0, x1, path, far, hem, seed):
    """a torn piece of it: a path across, laid along x"""
    m, n = (12, 9) if far else (40, 34); u, v = np.meshgrid(np.linspace(0, 1, m), np.linspace(0, 1, n), indexing='ij'); B = np.array([spline(np.array(path, float), q) for q in u[:, 0]]); x = lerp(x0, x1, v) + .05 * np.sin(u * 7 + v * 4 + seed); f = np.sin(v * 15 + 2.4 * noise(u * 1.6 + seed, v * 2)) ; hang = ss(.10, .35, u); P = np.stack([x, B[:, None, 0] + .055 * f * hang + .02, B[:, None, 1] + .025 * f * (1 - hang) + .02], 2); P[-1, :, 1] += hem * (noise(v[-1] * 9, seed) - .2); P[-2, :, 1] += hem * .5 * (noise(v[-1] * 9, seed) - .2)
    st = (np.floor(v * 7) % 2) > 0; c = np.where(st[..., None], hx('#9e4335'), hx('#d8ccb1')) * (.72 + .34 * noise(u * 9, v * 14, seed) + .12 * f * hang)[..., None]; c = lerp(c, hx('#6f6a52'), (ss(.62, 1.0, u) * .5)[..., None]); k = sheet(P, c, .010); q = noise(k.p[:, 0] * 3.2 + seed, k.p[:, 1] * 3.2, k.p[:, 2] * 3.2); k.f = k.f[~(q > .74)[k.f].any(1)]; return k
def wreck(far):
    R = np.random.RandomState(19); A = join(bowhalf(far)); A.move(rot(-.42, .27, .07), (-.22, .10, .16)); B = join(sternhalf(far)); B.move(rot(.20, .16, -.25), (.62, -.52, -.06)); L = [A, B]
    # the rock she struck, dark and wet below, bare above
    f = Field((-.55, -1.75, -1.5), (1.45, .35, 1.05), .045 if not far else .09); f.ell((.42, -.78, -.35), (.72, .74, 1.05), 0, rot(.2, .15, .5)); f.ell((.80, -1.05, -.45), (.55, .50, .72), .06); cut = [(unit(V(*d)), h) for d, h in (((.5, .5, .75), .62), ((-.7, .35, .6), .60), ((.2, -.8, .6), .66), ((-.2, .95, .2), .60), ((.9, -.1, .4), .70))]
    f.push(lambda x, y, z: .10 * (fbm(x * 2.2, y * 2.2, z * 2.2) - .5) + .03 * (noise(x * 9, y * 9, z * 9) - .5))
    for d, h in cut: f.d = np.maximum(f.d, (f.ax[0][:, None, None] - .42) * d[0] + (f.ax[1][None, :, None] + .78) * d[1] + (f.ax[2][None, None, :] + .15) * d[2] - h).astype(F)
    s = f.mesh(600 if far else 4200); s.normals(); p = s.p; g = fbm(p[:, 0] * 3, p[:, 1] * 3, p[:, 2] * 3); g2 = noise(p[:, 0] * 24, p[:, 1] * 24, p[:, 2] * 24); cr = ss(.035, .0, np.abs(noise(p[:, 0] * 2.1, p[:, 1] * 2.1, p[:, 2] * 3.1 + 5) - .5)); s.c = lerp(hx('#77767a'), hx('#a8a39b'), ss(.35, .65, g)[:, None]) * (.80 + .36 * g2)[:, None] * (1 - .5 * cr)[:, None] * (.84 + .26 * np.clip(s.n[:, 2:3], 0, 1)); w = ss(.66, .44, p[:, 2] + .16 * (g - .5)); s.c = lerp(s.c, lerp(hx('#33383a'), hx('#4d5a34'), ss(.45, .62, noise(p[:, 0] * 6, p[:, 1] * 6, p[:, 2] * 6))[:, None]) * (.8 + .4 * g2)[:, None], w[:, None]); L.append(s)
    # the mast: a stump in her, the rest over her stern with its yard and what is left of the sail
    M = rot(-.42, .27, .07); at = lambda *q: V(*q) @ M.T + V(-.22, .10, .16); a, b = at(-.55, 0, .10), at(-.62, .02, .92); L.append(log(a, b, .090, .082, PL, 91, 8 if far else 14, 6, .03)); L += [] if far else slivers(R, b, b - a, Y_, 14, .46, .060, BREAK, .06, .8)
    m0, m1 = V(.02, .62, .95), V(3.55, 1.28, .60); L.append(log(m0, m1, .080, .050, PL, 92, 8 if far else 13, 12, .03, bend=.02)); L += [] if far else slivers(R, m0, m0 - m1, Z_, 11, .40, .052, BREAK, .05, .8); y0, y1 = V(1.05, 1.22, 1.02), V(3.10, .30, 1.10); L.append(log(y0, y1, .046, .036, PL, 93, 7 if far else 10, 8, .03)); L.append(cord([lerp(y0, y1, .46) + V(math.cos(t) * .04, math.sin(t) * .10, math.cos(t) * .10 - .05) for t in np.linspace(0, 15, 20)], .013))
    L += [sail(R, 1.18, 2.45, [(.92, 1.02), (1.12, 1.03), (1.26, .84), (1.32, .58), (1.40, .40), (1.75, .365), (2.05, .36)], far, .22, 3), sail(R, 2.50, 2.98, [(.42, 1.06), (.70, 1.08), (.98, .82), (1.10, .52), (1.16, .36), (1.34, .345)], far, .30, 8)]
    if not far: L += [cord(q, .012) for q in ([m0 + V(.6, .12, .02), V(.45, 1.02, .62), V(.10, 1.32, .60), V(-.35, 1.40, .72), V(-.70, 1.62, .90), V(-.45, 1.86, .86)], [b + V(0, 0, -.15), b + V(.25, .30, -.22), V(-.35, 1.02, .52), V(-1.0, 1.25, .84), V(-1.35, 1.15, .84)])]
    # what the sea has thrown up round her: planks, an oar, a shield; each on the sand where it lies
    gr = lambda x, y: float(np.interp(x, [-4.5, -3.5, -2.5, -1.5, -.5, .5, 1.5, 2.5, 3.5], np.array([[1.77, 1.48, 1.07, .67, .30, -.13, -.53, -.83, -1.08], [1.97, 1.69, 1.29, .85, .51, .25, .05, -.09, -.21], [2.25, 1.84, 1.50, 1.04, .70, .49, .38, .32, .27], [2.63, 2.05, 1.72, 1.34, .97, .74, .63, .59, .56]])[min(3, max(0, int(round(y))))]))
    for x, y, l, a_, w in ((-2.05, 1.55, 1.25, .35, .19), (-2.95, 1.25, .80, -.5, .18), (.75, 1.95, .95, .15, .19), (-1.45, 2.25, .62, 1.0, .17), (1.75, 2.45, 1.10, -.28, .18)):
        d = V(math.cos(a_), math.sin(a_), 0) * l / 2; p, q = V(x, y, 0) - d, V(x, y, 0) + d; p[2], q[2] = gr(p[0], p[1]) + .045, gr(q[0], q[1]) + .030; L.append(board(p, q, w, .028, Z_, ['#a28d72', '#8b7a66'], None, 6, rag=.09)); L += [] if far else slivers(R, q, q - p, Z_, 4, .20, .035, BREAK, .05, .4)
    p, q = V(-3.3, 2.05, gr(-3.3, 2) + .05), V(-1.75, 2.75, gr(-1.75, 3) + .02); L += [log(p, q, .028, .024, PL, 96, 6 if far else 9, 6, .02), board(q, q + (q - p) * .34, .15, .024, Z_, PL, 97, 3, taper=.8)]
    s = join(L); ao(s, .09 if not far else .16, .60, None); return s
if want('wreckedBoat'): O.add('wreckedBoat', wreck(False), wreck(True))
# ---------------------------------------------------------------- the berry bush: wild red currant, stems arching out from one root, leaves of three lobes, the berries hanging in strings under them
def palm(P, D, N, wid, col, sway=1.0):
    """currant leaves: three broad lobes, each a point"""
    P, D, N = (np.asarray(q, float) for q in (P, D, N)); n = len(P); D = nrm_(D); S = nrm_(np.cross(D, N)); U = np.cross(S, D); w = np.broadcast_to(np.asarray(wid, float), (n,))[:, None]; ol = ((0, 0, 0), (-.12, .34, .04), (.30, .54, -.03), (.52, .33, .06), (.92, 0, -.09), (.52, -.33, .06), (.30, -.54, -.03), (-.12, -.34, .04), (.30, 0, .0)); p = np.stack([P + D * w * u + S * w * v + U * w * h for u, v, h in ol], 1).reshape(-1, 3); b = np.arange(n)[:, None] * 9; s = Skin(p, np.concatenate([b + [8, i, i + 1] for i in range(1, 7)] + [b + [8, 0, 1], b + [8, 7, 0]])); s.n = np.repeat(nrm_(N), 9, 0); C = np.repeat(np.asarray(col, float), 9, 0); k = np.tile([.80, .95, 1.08, .92, 1.14, .92, 1.08, .95, .78], n); s.c = np.clip(C * k[:, None], 0, 1); s.w = np.full(len(p), float(sway)); return s
def nrm_(v): return v / (np.linalg.norm(v, axis=-1, keepdims=True) + 1e-9)
def currant(seed, n, high, wide, lean, far, bare):
    R = np.random.RandomState(seed); L = []; B = []; LP, LD, LN_, LW, LC = [], [], [], [], []; cols = [hx('#3c5f27'), hx('#5f8a37'), hx('#8fae52')]
    for i in range(n):
        a = i / n * 6.2832 * 1.618 * 2 + R.uniform(-.3, .3); d = V(math.cos(a), math.sin(a), 0); q = R.uniform(.15, 1.0) if i > n * .35 else R.uniform(.75, 1.0); l = high * R.uniform(.82, 1.12); b = d * R.uniform(.02, .07) - Z_ * .06; e = d * wide * q; pts = np.array([b, b + e * .22 + V(lean * .15, 0, l * .45), b + e * .60 + V(lean * .5, 0, l * .86), b + e * 1.02 + V(lean, 0, l * (1.0 - .22 * q))]); L.append(tube(pts, [.012, .009, .006, .002], 3 if far else 5, 4 if far else 9, hx('#7b6249') * R.uniform(.8, 1.15), sway=.25)); m = 15 if not far else 8
        for j in range(m):
            u = .24 + .76 * (j + R.uniform(0, .8)) / m; p = spline(pts, min(u, 1)); t = spline(pts, min(u + .04, 1)) - spline(pts, min(u, .96)); sd = unit(np.cross(t, rnd(R, 1)[0])); k = 1 if far else 3
            for z in range(k): o = unit(sd * math.cos(z * 2.2) + np.cross(unit(t), sd) * math.sin(z * 2.2) + d * .35 + Z_ * .15); st = R.uniform(.03, .10) * (1.4 if far else 1); LP.append(p + o * st); LD.append(o + Z_ * R.uniform(-.55, .05)); LN_.append(unit(Z_ * .95 + o * .55 + rnd(R, 1)[0] * .30)); LW.append((.176 if far else .118) * R.uniform(.72, 1.18) * (1.06 - .22 * u)); g = np.clip(p[2] / high * .75 + R.uniform(-.25, .28), 0, 1); LC.append(lerp(lerp(cols[0], cols[1], min(1, g * 1.7)), cols[2], max(0, g - .62) * 1.7) * R.uniform(.90, 1.10))
            if j % 4 == i % 4 and .34 < u < .97 and q > .3: B.append((p + d * .05 * q, d, R.randint(9999)))
    n0 = 44 if far else 140; a = R.uniform(0, 6.2832, n0); r = np.sqrt(R.uniform(0, 1, n0)) * wide * .72; z = R.uniform(.06, .55, n0) * high; o = np.stack([np.cos(a), np.sin(a), a * 0], 1); LP += list(np.stack([o[:, 0] * r + lean * z / high * .5, o[:, 1] * r, z], 1)); LD += list(o + V(0, 0, -.2)); LN_ += list(nrm_(o * .5 + Z_ + rnd(R, n0) * .3)); LW += list((.18 if far else .136) * R.uniform(.7, 1.1, n0)); LC += list(np.array(cols[0]) * R.uniform(.72, 1.05, (n0, 1)))        # the dark within, down to the ground
    L.append(palm(np.array(LP), np.array(LD), np.array(LN_), np.array(LW), np.array(LC)))
    for p, d, sd in ([] if bare else B):
        Q = np.random.RandomState(sd); k = 2 if far else 7; l = Q.uniform(.075, .115); s_ = V(-d[1], d[0], 0); L += [] if far else [tube([p, p + d * .025 - Z_ * l * .4, p + d * .030 - Z_ * l], [.0022, .0018, .001], 3, 3, hx('#8a9a4a'), sway=.55)]
        for j in range(k): u = (j + .6) / k; side = (j % 2 * 2 - 1); rr = (.031 if far else .0150 * (1.08 - .40 * u)) * Q.uniform(.9, 1.1); c = p + d * (.026 + .009 * math.cos(j * 2)) + s_ * side * rr * .85 - Z_ * (l * u + .012); s = ball(c, rr, 1, hx('#c4231d') * Q.uniform(.88, 1.15), 4 if far else 5, 2 if far else 3, 0, .55); s.c = np.clip(lerp(s.c * .60, lerp(s.c, hx('#ff8a6a'), .28) * 1.12, ss(-.5, .85, s.n[:, 2])[:, None]), 0, 1); L.append(s)
    return join(L)
for i, (sd, n, h_, w_, ln) in enumerate(((21, 15, .86, .66, .06), (22, 13, 1.10, .50, .0), (23, 14, .92, .60, -.26))):
    for bare in (False, True):
        k = 'berryBush_%d%s' % (i + 1, '_bare' if bare else '')
        if want(k): O.add(k, currant(sd, n, h_, w_, ln, False, bare), currant(sd, n, h_, w_, ln, True, bare))
# ---------------------------------------------------------------- the fire: a ring of stones black on the inside, burnt sticks leant together over ash and coals
def fire(far):
    R = np.random.RandomState(21); L = []; a = .2; i = 0
    while a < 6.2: w = R.uniform(.085, .150); a += w / .50; r = .50 + R.uniform(-.025, .03); q = cobble((0, 0, 0), (w * .80, w * 1.02, w * R.uniform(.62, .90)), 60 + i, ['#8f8a84', '#7b7671', '#9f978c', '#86796d'], 8 if far else 18, 6 if far else 13, 2.7, moss=.0); g = noise(q.p[:, 0] * 34, q.p[:, 1] * 34, q.p[:, 2] * 34 + i); g3 = noise(q.p[:, 0] * 13 + i, q.p[:, 1] * 13, q.p[:, 2] * 13); q.p *= (1 + .10 * (g3 - .5) + .04 * (g - .5))[:, None]; q.c *= (.62 + .40 * g + .36 * g3)[:, None]; q.c = lerp(q.c, hx('#a9a58c'), (ss(.66, .8, g3) * .5)[:, None]); q.move(rot(R.uniform(-.15, .15), R.uniform(-.15, .15), a), (math.cos(a) * r, math.sin(a) * r, w * .26)); q.normals(); d = np.hypot(q.p[:, 0], q.p[:, 1]); so = ss(.50, .39, d + .05 * (g - .5)); q.c = lerp(q.c, hx('#221d1a') * (.8 + .5 * g)[:, None], (so * .88)[:, None]); L.append(q); a += w / .50 * R.uniform(.94, 1.04); i += 1
    m, n = (6, 14) if far else (15, 40); u, v = np.meshgrid(np.linspace(0, 1, m), np.linspace(0, 6.2832, n + 1), indexing='ij'); r = u * .47; x, y = np.cos(v) * r, np.sin(v) * r; g = fbm(x * 9 + 3, y * 9); P = np.stack([x, y, .030 + .050 * (1 - u ** 2) + .030 * (g - .5)], 2); c = lerp(hx('#2b2623'), hx('#a19c95'), ss(.44, .60, g + .18 * (u - .5))[..., None]) * (.85 + .3 * noise(x * 60, y * 60))[..., None]; s = grid(P, c, False, (0, 0, -1)); L.append(s)
    for j in range(10 if far else 44): a, q = R.uniform(0, 6.28), np.sqrt(R.rand()) * .33; w = R.uniform(.016, .036); s = ball((math.cos(a) * q, math.sin(a) * q, .075 + .03 * (1 - q / .33) + w * .3), (w * 1.2, w, w * .8), j, hx('#26211f') * R.uniform(.7, 1.5), 6, 4, .3, 0); s.c = lerp(s.c, hx('#8d8882'), (ss(.4, .9, s.n[:, 2]) * R.uniform(0, .7))[:, None]); L.append(s)
    for j, (a, l, z, q, h_) in enumerate(((.35, .56, .10, .050, .30), (1.42, .50, .11, .043, .33), (2.50, .58, .10, .047, .29), (3.62, .48, .11, .040, .34), (4.55, .55, .10, .050, .31), (5.52, .46, .12, .038, .35), (.95, .40, .07, .036, .13), (3.05, .42, .07, .038, .12))):        # thick ends out over the stones, their heads together in the middle
        d = V(math.cos(a), math.sin(a), 0); o = V(-d[1], d[0], 0); p0, p1 = d * l + V(0, 0, z), -d * .035 + o * .025 * (-1) ** j + V(0, 0, h_); na, nl = (7, 7) if far else (15, 26); f_ = bark(('birch', 'pine', 'oak')[j % 3], j); T = np.linspace(0, 1, nl + 1); LL_ = np.linalg.norm(p1 - p0)
        def rad(A, u, q=q, f_=f_, LL_=LL_): b = ss(.38, .62, u + .10 * (noise(np.cos(A) * 2 + j, np.sin(A) * 2, u * 5) - .5)); e, w = cells(A / 6.2832 * 7, u * LL_ / .032, j); return q * lerp(1, .52, ss(.45, 1, u)) * (f_(A, u * LL_, q)[0] * (1 - b) + b * (.90 + .16 * ss(.05, .35, e)))
        def colf(A, u, q=q, f_=f_, LL_=LL_): b = ss(.36, .54, u + .16 * (noise(np.cos(A) * 2 + j, np.sin(A) * 2, u * 5) - .5)); e, w = cells(A / 6.2832 * 7, u * LL_ / .032, j); ch = lerp(hx('#6f6a66'), lerp(hx('#141213'), hx('#2b2726'), w[..., None]), ss(.01, .12, e)[..., None]); return lerp(f_(A, u * LL_, q)[1], ch, b[..., None])
        L.append(round_(p0, p1, rad, colf, na, nl, T=T, ends=('#cfa873', '#1d1a19'), seed=j))
    s = join(L); ao(s, .028, .60, 0.0); return s
if want('campfire_base'): O.add('campfire_base', fire(False), fire(True))
O.save()

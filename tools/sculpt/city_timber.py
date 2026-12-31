"""Wood, cloth and colour on the castle's and the town's stone (Lloyd, for Angus, GD, 2026-12-31): the boarded gallery hung out before a wall's head or round a tower's (a hoarding), the roof over the
walk, roofs over towers, shields along a breast of boards, long banners, stairs and sheds against a wall's inner side. The makers only; the sets that lay them out are city_hoard.py, city_towers.py and city_keeps.py.
A wall's own measures as in city_stone.py: W(u, z, h), u along it, z up, h out of its middle. What hangs on a wall's head is reckoned from its walk (z 0), so that the same piece fits the town's wall and the castle's."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import city_stone as S
from city_house import *
FRAME = ['#523a28', '#4a3423', '#5b412d', '#463021']; BOARD = ['#7d5c3d', '#735337', '#896645', '#6c4e34']; PALE_ = ['#96754f', '#8b6b48', '#a07e57']
TIMB.update(hoard=BOARD, pale=PALE_, frame=FRAME)
MADDER, GILT, WOAD, CHALK, SOOT, BONE = '#8a3a2a', '#c4a058', '#3a566f', '#d9cfb4', '#2e2824', '#b8a077'
# roofs, one shade a tower: weathered silver, tarred, brown, and the two tiles
SILVER = ['#97907f', '#8a8374', '#a59d8b', '#7d7668', '#928a78']; TARRED = ['#5b4c40', '#514338', '#66564a', '#493d33', '#705f51']; RUST = ['#86654a', '#785a42', '#927053', '#6d513b', '#80604a']
SLATE = ['#66727c', '#5a6671', '#727d85', '#505c68', '#636c73', '#5d6a77']          # the jarl's own roofs: slate brought by ship; nobody else in the land has it
CLAY = ['#a9573d', '#9c4e37', '#b5644a', '#92482f', '#a4593f']; MOSSY = ['#7e7a5c', '#726e54', '#8a8567', '#66634b']
def seg(p0, p1):
    """a flat face from p0 to p1 (x, y), seen from its outer side with p0 on the left: at(a, b, h)"""
    p0, p1 = np.array(p0, float), np.array(p1, float); L = float(np.hypot(*(p1 - p0))); t = (p1 - p0) / L; n = np.array([t[1], -t[0]])
    def at(a, b, h): a, b, h = np.broadcast_arrays(np.asarray(a, float), np.asarray(b, float), np.asarray(h, float)); return np.stack([p0[0] + t[0] * a + n[0] * h, p0[1] + t[1] * a + n[1] * h, b], -1)
    return at, L
def xy(W, u, h): return W(np.array([u]), np.array([0.]), np.array([h]))[0][:2]
def two(q):
    """a thin skin seen from both sides"""
    return both_ways(q)
def fringe(at, a0, a1, z, seed, cs=(MADDER, BONE), w=.24, drop=.34):
    """the ends of the boards under a gallery, sawn to points and painted by turns: the line of colour one sees from afar"""
    n = max(1, int(round((a1 - a0) / w))); e = np.linspace(a0, a1, n + 1); P, F_, C, N = [], [], [], nrm(at); R = rs(seed)
    for i in range(n):
        a, b = e[i] + .008, e[i + 1] - .008; m = (a + b) / 2; k = len(P); P += [at(a, z, .045), at(b, z, .045), at(b, z - drop * .62, .045), at(m, z - drop, .045), at(a, z - drop * .62, .045)]; F_ += [(k, k + 4, k + 3), (k, k + 3, k + 2), (k, k + 2, k + 1)]; C += [hx(cs[i % len(cs)]) * R.uniform(.88, 1.08)] * 5
    s = Skin(np.array(P).reshape(-1, 3), F_); s.n = np.tile(N, (len(s.p), 1)); s.c = np.clip(np.array(C), 0, 1); g = np.cross(s.p[s.f[:, 1]] - s.p[s.f[:, 0]], s.p[s.f[:, 2]] - s.p[s.f[:, 0]]) @ N < 0; s.f = np.where(g[:, None], s.f[:, ::-1], s.f); return two(s)
def flap(at, o, seed, paint):
    """a small shutter hung at its upper edge and propped open"""
    N = nrm(at); a0, a1 = o.u - o.r, o.u + o.r; h = o.z1 - o.z0; e = (np.arange(3) + .5) / 3; f = lambda t: (o.z1 + .02 - h * t * .62, .05 + h * t * .80); L = [bars([at(a0, *f(t)) for t in e], [at(a1, *f(t)) for t in e], h / 3 * 1.02, .03, N * .62 + Z_ * .80, [paint] if paint else BOARD, seed, 2, grain=2, tone=(.9, 1.08))]
    if not far_(): L.append(bar(at(o.u, o.z0 + .02, .04), at(o.u, *f(.95)), .035, .035, N, FRAME, seed + 1, 1, grain=0))
    return L
def bay(at, L_, z0, z1, seed, ops=(), wood=BOARD, plank=.22):
    """boards standing side by side from sill to plate, with their openings"""
    if far_():
        q = upright(at, 0, L_, z0, flat_top(z1), list(ops), seed, wood, w=plank, th=.05, double=True); return [q] + [dark(at, o.u - o.r, o.u + o.r, o.z0, o.z1, .02, '#241d19') for o in ops]
    return [upright(at, 0, L_, z0, flat_top(z1), list(ops), seed, wood, w=plank, th=.05), two(dark(at, .02, L_ - .02, z1 - .02, z1, -.02, '#3a2d22'))]
def shield(at, u, z, r_, a, b, seed, kind=0, h=.0):
    """a round shield hung on boards: planks painted in two colours, rim and boss of iron"""
    n = 20 if not far_() else 9; t = np.arange(n) / n * 6.2832; Q = np.array([(u, z, h + .10)] + [(u + math.cos(q) * r_ * .97, z + math.sin(q) * r_ * .97, h + .055) for q in t]); s = Skin(at(Q[:, 0], Q[:, 1], Q[:, 2]), [(0, i + 1, (i + 1) % n + 1) for i in range(n)]); s = facets(s, np.tile(hx(a), (n + 1, 1))); N = nrm(at); s.n = np.tile(N, (len(s.p), 1)); m = np.repeat(t, 3) + math.pi / n
    w = (np.floor(m / (math.pi / 2)) % 2 == 0, np.sin(m) > 0, np.floor(m / (math.pi / 4)) % 2 == 0, np.abs(np.sin(m * 1.5)) > .7)[kind % 4]; s.c = np.where(w[:, None], hx(a), hx(b)) * (.88 + .20 * noise(s.p[:, 0] * 3 + seed, s.p[:, 1] * 3, s.p[:, 2] * 9))[:, None]
    g = (np.cross(s.p[s.f[:, 1]] - s.p[s.f[:, 0]], s.p[s.f[:, 2]] - s.p[s.f[:, 0]]) @ N) < 0; s.f = np.where(g[:, None], s.f[:, ::-1], s.f); L = [s]
    if far_(): return L
    e = np.linspace(0, 6.2832, 25); L.append(ribbon(at(u + np.cos(e) * r_, z + np.sin(e) * r_, e * 0 + h + .06), .05, np.full(25, .014), '#5b4c3e', N)); q = lathe([(.095, 0), (.09, .03), (.06, .065), (.002, .08)], 10, hx('#73767b')); o = at(np.array([u]), np.array([z]), np.array([h + .09]))[0]; A = unit(at(u + 1., z, 0.) - at(u, z, 0.)); B = np.cross(N, A); M = np.stack([A, B, N]); q.p, q.n = q.p @ M + o, q.n @ M; return L + [q]
DEVICES = [(MADDER, CHALK), (WOAD, CHALK), (GILT, SOOT), (MADDER, GILT), (WOAD, GILT), (CHALK, SOOT)]
# --- the gallery before a wall's head
SILL, PLATE, OUT = -.60, 1.86, 3.02          # its floor and its plate over the walk, its boards' distance from the wall's middle (the wall's face is at 1.5)
def hoard(W, posts, seed, ends=(True, True), first=0, wood=BOARD, trim=(MADDER, BONE), shields=False, out=OUT, plate=PLATE, brace=True, base=1.5, breast=None):
    """beams through the wall at every post, a floor of boards with gaps to look down through, a breast of boards with slits and flaps. posts: where along the wall they stand; it is straight from each to the next, as carpenters make it. breast: open over that height (a gallery with a roof on posts)"""
    L = []; N = [unit(W(np.array([u]), np.array([0.]), np.array([out]))[0] - W(np.array([u]), np.array([0.]), np.array([0.]))[0]) for u in posts]; P = lambda u, z, h: W(np.array([u]), np.array([z]), np.array([h]))[0]; zt = plate if breast is None else breast
    L.append(bars([P(u, SILL - .16, base - .20) for u in posts], [P(u, SILL - .16, out + .16) for u in posts], .20, .22, (0, 0, 1), FRAME, seed, 3, end='#a98a5c'))
    if brace: L.append(bars([P(u, SILL - 1.75, base + .03) for u in posts], [P(u, SILL - .24, out - .22) for u in posts], .17, .17, (0, 0, 1), FRAME, seed + 1, 3, ch=.03))
    L.append(bars([P(u, SILL, out + .02) for u in posts], [P(u, plate, out + .02) for u in posts], .17, .19, N[0], FRAME, seed + 2, 3, ch=.03))
    for i, (u0, u1) in enumerate(zip(posts[:-1], posts[1:])):
        if u1 - u0 < .05: continue
        at, ln = seg(xy(W, u0, out), xy(W, u1, out)); ops = []; k = i + first; f0, f1 = xy(W, u0, base + .22), xy(W, u1, base + .22); n_ = nrm(at)
        if ln > 1.0 and breast is None: ops = [Op('win', ln * .5, .52, .72, 1.34)] if k % 2 == 0 else [Op('win', ln * q, .11, .35, 1.30) for q in ((.3, .7) if ln > 1.3 else (.5,))]
        L += bay(at, ln, SILL - .04, zt, seed + 10 + i, ops, wood)
        for o in ops: L += flap(at, o, seed + 30 + i, trim[0]) if o.r > .2 else []
        L += [bar(at(-.04, z, .03), at(ln + .04, z, .03), hh, .13, n_, FRAME, seed + 40 + i + j, 3) for j, (z, hh) in enumerate(((SILL + .05, .20), (plate - .06, .20)) + (((breast, .12),) if breast is not None else ()))]
        if trim: L.append(fringe(at, 0, ln, SILL - .04, seed + 50 + i, trim))
        if shields and ln > .9: c = DEVICES[(k * 5 + seed) % 6]; L += shield(at, ln * .5, .28 if breast is not None else -.02, .42, *c, seed + i, k, .06)
        d = np.linspace(0, 1, 6)[1:-1] if not far_() else [.5]; A, B = np.array([*f0, SILL]), np.array([*f1, SILL]); C, D = at(0., SILL, -.05), at(ln, SILL, -.05); L.append(bars([lerp(A, C, t) for t in d], [lerp(B, D, t) for t in d], .24 if not far_() else 1.1, .05, (0, 0, 1), BOARD, seed + 60 + i, 2, grain=1))
    for e, u in ((ends[0], posts[0]), (ends[1], posts[-1])):          # its ends boarded up
        if e: s = -1 if u == posts[0] else 1; a, b = xy(W, u, base + .20), xy(W, u, out); at, ln = seg(*((a, b) if s > 0 else (b, a))); L += bay(at, ln, SILL, plate, seed + 70 + s, (), wood); L.append(bar(at(0, plate - .06, .02), at(ln, plate - .06, .02), .18, .10, nrm(at), FRAME, seed + 72, 2))
    return L
RIDGE, EAVE, INNER = (.70, 4.42), (3.62, 1.46), (-2.02, 2.12)          # the roof over the walk: where its ridge and its two eaves lie (h, z)
def slope_of(W, u0, u1, lo, hi):
    """one side of a roof that follows a wall: t along it, b up it from the eave, d out of it"""
    dh, dz = hi[0] - lo[0], hi[1] - lo[1]; S_ = math.hypot(dh, dz); C, K = abs(dh) / S_, dz / S_; sg = 1 if lo[0] > hi[0] else -1
    def at(t, b, d): t, b, d = np.broadcast_arrays(np.asarray(t, float), np.asarray(b, float), np.asarray(d, float)); u = lerp(u0, u1, t) if sg > 0 else lerp(u1, u0, t); return W(u, lo[1] + b * K + d * C, lo[0] - sg * (b * C - d * K))
    return at, S_
def walkroof(W, u0, u1, posts, seed, pal=SILVER, ends=(True, True), ridge=RIDGE, eave=EAVE, inner=INNER, horns=None):
    """shingles over gallery and walk; toward the yard it stands on posts, so that the walk under it is a gallery too"""
    L = []; P = lambda u, z, h: W(np.array([u]), np.array([z]), np.array([h]))[0]; wd = lambda b: u1 - u0; o_ = lambda at: at(.5, 1., 1.) - at(.5, 1., 0.)
    for lo, k in ((eave, 0), (inner, 1)):
        at, ln = slope_of(W, u0, u1, lo, ridge); L.append(shakes(at, 0, ln, wd, seed + k, pal, w=.21, show=.33, moss=.42)); q = net(lambda a, b, h: at(a, b, h - np.where(b < 0, .022, .05)), 0, 1, -.05, ln, 9, c='#4c3e33') if W_flat(W, u0, u1) else net(lambda a, b, h: at(a / 4., b, h - np.where(b < 0, .022, .05)), 0, 4, -.05, ln, 1.0, c='#4c3e33'); L.append(two(q)); T = [(u - u0) / (u1 - u0) for u in np.linspace(u0 + .3, u1 - .3, max(2, int((u1 - u0) / 1.1)))]
        if not far_(): L.append(bars([at(t, .05, -.12) for t in T], [at(t, ln - .1, -.12) for t in T], .12, .14, o_(at), FRAME, seed + 3 + k, 2, grain=1))
        for t, e in ((0, ends[0] if k == 0 else ends[1]), (1, ends[1] if k == 0 else ends[0])):          # the board that shuts its end
            if e: s = unit(at(t, 1., 0.) - at(1 - t, 1., 0.)); L.append(bar(at(t, -.08, -.03) + s * .04, at(t, ln + .05, -.03) + s * .04, .26, .05, s, [MADDER], seed + 5 + k, 4, tone=(.86, 1.04)))
    m = 1 if W_flat(W, u0, u1) else 4; E = np.linspace(u0, u1, m + 1)
    for a, b in zip(E[:-1], E[1:]): L += [bar(P(a - .02, ridge[1] + .07, ridge[0] + s * .10), P(b + .02, ridge[1] + .07, ridge[0] + s * .10), .24, .04, V(0, 0, 1) + .7 * s * (P(a, 0, 1.) - P(a, 0, 0.)), FRAME, seed + 7 + s, 4) for s in (1, -1)]
    zi = inner[1] + .40; hi = -1.30; L.append(bars([P(u, -.02, hi) for u in posts], [P(u, zi, hi) for u in posts], .16, .16, (0, 1, 0), FRAME, seed + 9, 3, ch=.03)); Q = [u0] + list(posts) + [u1]
    L += [bar(P(a, zi + .02, hi), P(b, zi + .02, hi), .18, .20, (0, 0, 1), FRAME, seed + 10 + i, 3) for i, (a, b) in enumerate(zip(Q[:-1], Q[1:])) if b - a > .05]
    if not far_():
        L.append(bars([P(u, zi - .62, hi) for u in posts for s in (1, -1)], [P(np.clip(u + s * .55, u0, u1), zi - .02, hi) for u in posts for s in (1, -1)], .11, .11, (0, 0, 1), FRAME, seed + 20, 2, grain=0)); L.append(bars([P(u, zi + .10, hi - .1) for u in posts], [P(u, zi + .10, 1.4) for u in posts], .15, .17, (0, 0, 1), FRAME, seed + 21, 3)); L.append(bars([P(u, zi + .1, ridge[0]) for u in posts], [P(u, ridge[1] - .1, ridge[0]) for u in posts], .13, .13, (0, 1, 0), FRAME, seed + 22, 2, grain=0))
    return L
def W_flat(W, u0, u1): a, b, m = (W(np.array([u]), np.array([0.]), np.array([0.]))[0] for u in (u0, u1, (u0 + u1) / 2)); return float(np.linalg.norm((a + b) / 2 - m)) < .01
# --- round a tower
def ringmap(R_):
    """a round tower's head in a wall's measures: its face at h 1.5, u along the face from the front, z from its floor"""
    return lambda u, z, h: np.stack(np.broadcast_arrays(np.sin(np.asarray(u, float) / R_) * (R_ - 1.5 + np.asarray(h, float)), -np.cos(np.asarray(u, float) / R_) * (R_ - 1.5 + np.asarray(h, float)), np.asarray(z, float)), -1)
def raised(L, z):
    for q in L:
        if q is None: continue
        if q.n is None: q.normals()
        q.p = q.p + V(0, 0, z)
    return L
def ringhoard(R_, z, seed, n=14, **o):
    e = np.linspace(-math.pi * R_, math.pi * R_, n + 1); return raised(hoard(ringmap(R_), list(e), seed, ends=(False, False), **o), z)
def bell(R_, z, high, seed, pal=SILVER, kick=.55, tile=False, tip=1.0, under=True):
    """a pointed roof that spreads at its foot, as the old ones do to throw the rain clear: R_ its eave, z where that lies, high its height"""
    t = np.linspace(0, 1, 40); r = R_ * (1 - t); zz = high * (t + kick * .16 * (np.exp(-t * 7) - 1) * (1 - t)); zz -= zz[0]; s = np.concatenate([[0], np.cumsum(np.hypot(np.diff(r), np.diff(zz)))]); S_ = float(s[-1])
    rb, zb = (lambda b: np.interp(b, s, r)), (lambda b: np.interp(b, s, zz)); e = .02
    def at(t, b, h): t, b, h = np.broadcast_arrays(np.asarray(t, float), np.asarray(b, float), np.asarray(h, float)); dr, dz = rb(np.clip(b + e, 0, S_)) - rb(np.clip(b - e, 0, S_)), zb(np.clip(b + e, 0, S_)) - zb(np.clip(b - e, 0, S_)); m = np.hypot(dr, dz) + 1e-9; q = np.maximum(rb(np.clip(b, 0, S_)) + np.where(b < 0, -b, 0) + h * dz / m, .004); w = (t * 2 - 1) * math.pi; return np.stack([np.sin(w) * q, -np.cos(w) * q, z + zb(np.clip(b, 0, S_)) + np.minimum(b, 0) * .5 - h * dr / m], -1)
    wide = lambda b: 2 * math.pi * max(.03, float(rb(b))); L = [shakes(at, 0, S_ - .12, wide, seed, pal, w=.21, show=.33, moss=.4)] if not tile else rounds(at, S_ - .3, wide, seed, pal)
    B = [(-.07, -.022)] + [(b, -.07) for b in (S_ * np.linspace(0, 1, 13) ** 1.6)[1:-1]]; q = lathe([(max(.01, float(-at(.5, *v)[1])), float(at(.5, *v)[2])) for v in B], 32 if not far_() else 12, hx('#4a3c31')); L.append(two(q))
    if under and not far_():
        a = np.arange(20) / 20; g = S_ * np.array([0, .10, .24, .92]); g[0] = .10
        for b0, b1 in zip(g[:-1], g[1:]): L.append(bars(at(a, a * 0 + b0, a * 0 - .15), at(a, a * 0 + b1, a * 0 - .15), .11, .11, (0, 0, 1), FRAME, seed + 2, 1, grain=0))
    if tip: k = tip; zt = z + high; L.append(lathe([(.20 * k, zt - .55), (.16 * k, zt - .05), (.06 * k, zt + .12 * k), (.05 * k, zt + .70 * k), (.17 * k, zt + .84 * k), (.20 * k, zt + 1.0 * k), (.10 * k, zt + 1.18 * k), (.02, zt + 2.0 * k)], 8 if far_() else 12, hx('#7d6330')))
    return L
def rounds(at, S_, wide, seed, pal):
    """clay tiles on a round roof: rows of their own number, so that they stay as broad all the way up"""
    L = []; n = max(2, int(S_ / 1.5)); e = np.linspace(0, S_, n + 1)
    for i, (a, b) in enumerate(zip(e[:-1], e[1:])): L.append(tiles(at, a, b, wide, seed + i, pal, w=.27, show=.37, h=.05, moss=.22))
    return L
# --- cloth
def longbanner(seed, w=1.5, high=6.4, c=(WOAD, GILT), tails=True, hang=.10):
    """a banner as long as two men and a half, hung from its pole at 0, in two tails: the jarl's ship on one field, two bars of his other colour below it, all sewn with a clean edge"""
    def lie(u, v): return V((u - .5) * w * (1 - .03 * math.sin(v * 5 + seed)), -hang - .11 * v * math.sin(u * 7 + v * 5 + seed) * .7 - .05 * math.sin(v * 9 + seed), -.05 - v * high)
    f, b = c; h = w / high; e = .10; tip = lambda u: 1 - (.17 * (1 - abs(u * 2 - 1)) if tails else -.05 * (1 - abs(u * 2 - 1))); y1 = .03; y2 = .60; y3 = .66; y4 = .72; y5 = .78
    L = S.fields(lie, [(0, e, 0, tip, b), (1 - e, 1, 0, tip, b), (e, 1 - e, 0, y1, b), (e, 1 - e, y1, y2, f), (e, 1 - e, y2, y3, b), (e, 1 - e, y3, y4, f), (e, 1 - e, y4, y5, b), (e, 1 - e, y5, tip, f)], seed, .010)
    L += [log((-w / 2 - .16, -hang, .0), (w / 2 + .16, -hang, .0), .045, .040, '#6b5440', seed, 8, 2)] + [ball(V(s * (w / 2 + .20), -hang, 0), .075, 3, hx(GILT), 8, 5, 0, 0) for s in (1, -1)] + [bar((s * w * .32, .02, .02), (s * w * .32, -hang - .02, .02), .05, .05, (0, 0, 1), [IR], 4, 1, grain=0) for s in (1, -1)]
    at = lambda u, v: lie(u, v) + V(0, -.022, 0); y = lambda v: .09 + v * .52; hull = [(.20, y(.70)), (.27, y(.83)), (.50, y(.87)), (.73, y(.83)), (.80, y(.70))]
    L.append(ribbon([at(*spline(np.array([(a, q, 0) for a, q in hull], float), t)[:2]) for t in np.linspace(0, 1, 14)], .15, np.full(14, .010), c[1], (0, -1, 0))); L += [ribbon([at(*(np.array(p) * (1 - t) + np.array(q) * t)) for t in np.linspace(0, 1, 6)], r, np.full(6, .010), c[1], (0, -1, 0)) for p, q, r in (((.5, y(.84)), (.5, y(.16)), .05), ((.26, y(.22)), (.74, y(.22)), .045))]
    for k in range(4): u = .32 + k * .12; L.append(ribbon([at(u + .01 * math.sin(t * 3), y(.24 + .38 * t)) for t in np.linspace(0, 1, 6)], w * .118, np.full(6, .008), [MADDER, CHALK][k % 2], (0, -1, 0)))
    return L
def mast(z0, z1, seed, long=3.4, c=(GILT, WOAD), hw_=.62):
    """a mast on a tower's top and the pennant on it, held out by the wind: his one colour over the other, a clean seam between; static, so its folds are many"""
    def lie(t, q):
        hw = hw_ * (1 - .80 * t); v = q - .5; return V(.05 + long * t * .96, .06 * long * t * math.sin(t * 8.5 + 1) + .05 * math.sin(v * 5 + t * 14) * t, z1 - .10 - hw_ - v * 2 * hw - .16 * long * t * t + .10 * math.sin(t * 7))
    n, m = (18, 3) if not far_() else (8, 2); L = [log((0, 0, z0), (0, 0, z1), .075, .045, '#6b5440', seed, 9, 4), ball(V(0, 0, z1 + .08), .11, 3, hx(GILT), 8, 6, 0, 0)]
    for a, b, k in ((0, .5, c[0]), (.5, 1, c[1])): P = np.array([[lie(t, a + (b - a) * q) for q in np.linspace(0, 1, m)] for t in np.linspace(0, 1, n)]); C = np.array([[hx(k) * (.95 + .09 * noise(t * 7 + seed, q * 2)) for q in np.linspace(0, 1, m)] for t in np.linspace(0, 1, n)]); L.append(sheet(P, C.reshape(-1, 3), .010))
    return L
# --- a square body of stone, a room of boards upon it
def boxfaces(hx, hy, f):
    """the four sides of a body 2 hx by 2 hy about 0,0, front (-y) first and on round by the right: each at(a, b, h) and its half breadth. f(z): how far it spreads at the foot"""
    o = []
    for q, (n, u) in enumerate(((hy, hx), (hx, hy), (hy, hx), (hx, hy))):
        N, U = V((0, 1, 0, -1)[q], (-1, 0, 1, 0)[q], 0), V((1, 0, -1, 0)[q], (0, 1, 0, -1)[q], 0)
        def at(a, b, h, N=N, U=U, n=n, u=u): a, b, h = np.broadcast_arrays(np.asarray(a, float), np.asarray(b, float), np.asarray(h, float)); d = f(b); return N * (n + d + h)[..., None] + U * (a * (u + d) / u)[..., None] + V(0, 0, 1) * b[..., None]
        o.append((at, u))
    return o
def quoins(at, hw, z0, z1, seed, ht=.5, sides=(1, -1), pal=LIME, light=1.04, out=.055):
    """squared stones up a corner, long and short by turns"""
    n = max(1, int((z1 - z0) / ht)); return cuboids(at, [(*sorted((s * (hw + .02), s * (hw - (.80 if (k + (s > 0)) % 2 else .44)))), z0 + k * ht, z0 + k * ht + ht - .015, out) for k in range(n) for s in sides], seed, pal, .06, light=light)
def stringcourse(at, hw, z, seed, high=.22, out=.15, pal=FLAG):
    """a band of long stones round a wall, where a floor lies within"""
    n = max(1, int(round(2 * hw / 1.15))); e = np.linspace(-hw - out, hw + out, n + 1); return cuboids(at, [(a + .004, b - .004, z, z + high, out) for a, b in zip(e[:-1], e[1:])], seed, pal, .05)
def boxcrown(hx, hy, z, seed, sides=(0, 1, 2, 3), floor=True, m=None):
    """breastwork and merlons round a square top, and its flags"""
    L = []
    for i, (at, u) in enumerate(boxfaces(hx, hy, lambda b: 0 * b)):
        if i not in sides: continue
        n = m or max(2, int(round((2 * u + .4) / 2.0))); w = (2 * u + .4) / n; g = .36; M = [(-u - .2 + j * w + (0 if j == 0 else g), -u - .2 + (j + 1) * w - (0 if j == n - 1 else g)) for j in range(n)]; W = lambda a, b, h, at=at: at(a, b, np.asarray(h, float) - S.HALF); L += S.crown(W, seed + i * 9, -u - .2, u + .2, merl=M, wk=z, kerb=False, walk=False, slits=i % 2 == 0)
    if floor: L.append(mason(lambda a, b, h: np.stack(np.broadcast_arrays(np.asarray(a, float), np.asarray(b, float), z + np.asarray(h, float)), -1), -hx, hx, -hy, hy, seed + 60, pal=FLAG, big=1.8, warp=0, proud=(.004, .02), tilt=.02, plain=True, farstep=3, nick=0))
    return L
def boxroom(x0, x1, y0, y1, z0, z1, seed, ops=((), (), (), ()), base=None, wood='hoard', trim=(MADDER, BONE), paint='red', shields=(), see=False):
    """a storey of upright boards between posts: front, right, back, left. base: x0, x1, y0, y1 of the stone it juts out over, for the braces"""
    L = []; Q = [((x0, y0), (x1, y0)), ((x1, y0), (x1, y1)), ((x1, y1), (x0, y1)), ((x0, y1), (x0, y0))]
    for i, (p0, p1) in enumerate(Q):
        at, ln = seg(p0, p1); N = nrm(at); O_ = [Op('win', ln * u, w, z0 + z, z0 + z + h, paint=paint) for u, w, z, h in ops[i]]; L.append(planks(at, 0, ln, z0, flat_top(z1), O_, seed + i, wood, w=.23)); L += [window_(at, o, seed + 9 + i, 'frame', PAINT[paint], see) for o in O_]
        n = max(1, int(round(ln / 1.9))); X = [x for x in np.linspace(.09, ln - .09, n + 1) if not any(abs(x - o.u) < o.r + .10 for o in O_)]; L.append(bars([at(x, z0, .03) for x in X], [at(x, z1, .03) for x in X], .19, .17, N, FRAME, seed + 20 + i, 3, ch=.03)); L += [bar(at(-.05, z, .03), at(ln + .05, z, .03), hh, .17, N, FRAME, seed + 24 + i, 4) for z, hh in ((z0 + .10, .24), (z1 - .10, .22))]
        if trim: L.append(fringe(at, 0, ln, z0 + .0, seed + 28 + i, trim))
        if base is not None:
            b = seg(*[(np.clip(p[0], base[0], base[1]), np.clip(p[1], base[2], base[3])) for p in (p0, p1)])[0]; bl = np.hypot(*(np.clip([p1[0], p1[1]], [base[0], base[2]], [base[1], base[3]]) - np.clip([p0[0], p0[1]], [base[0], base[2]], [base[1], base[3]]))); m = max(2, int(round(bl / 1.25))); X = np.linspace(.18, bl - .18, m + 1); d = float(np.abs((at(0, 0, 0) - b(0, 0, 0)) @ N)); L.append(bars([b(x, z0 - .13, -.3) for x in X], [b(x, z0 - .13, d + .14) for x in X], .20, .22, (0, 0, 1), FRAME, seed + 32 + i, 2, end='#a98a5c'))
            if d > .55: L.append(bars([b(x, z0 - .2 - d * 1.3, .02) for x in X], [b(x, z0 - .22, d - .10) for x in X], .15, .15, (0, 0, 1), FRAME, seed + 36 + i, 2))
        for k, u in enumerate(shields[i] if i < len(shields) else ()): L += shield(at, ln * u, z0 + .62, .42, *DEVICES[(k * 5 + seed + i) % 6], seed + k, k, .09)
    L.append(quadz(x0, x1, y0, y1, z0 - .02, '#4a3d31'))
    return L
def stonestair(seed, SX, SZ, SY0, SY1, breast=True, ground=0.0):
    """steps of stone along a wall, from the left up to a landing 2 SX broad before its door; SY0 the wall, SY1 the stair's outer side, SZ how high"""
    r_, t = .25, .29; n = int(round(SZ / r_)); L = []; xe = -SX - n * t; line = lambda x: np.where(x > -SX, SZ, np.clip(SZ - np.ceil((-SX - x) / t - 1e-6) * r_, 0, SZ)); w = worn(0, SZ, .5, .3, seed); PY = S.PL_
    for y, sg in ((SY1, 1), (SY0, -1)):
        f = PY(0, y, sg)
        if sg < 0 and far_(): continue
        L.append(mason(f, *sorted((sg * xe, sg * SX)), S.DEEP, SZ - .16, seed + sg, keep=lambda a, b: b < line(a * sg) - .04, weather=w, back=False)); q = net(f, *sorted((sg * xe, sg * SX)), S.DEEP, SZ - .02, .29 if not far_() else 1, h=-.01); q.p[:, 2] = np.minimum(q.p[:, 2], line(q.p[:, 0]) + .10); q.c = q.c * .85; L.append(q)
    L.append(mason(S.SD_(SX, 0, 1), SY1, SY0 + .4, S.DEEP, SZ - .16, seed + 3, weather=w)); W = lambda u, z, h: np.stack(np.broadcast_arrays(np.asarray(u, float), -np.asarray(h, float), np.asarray(z, float)), -1); L.append(cope(W, -SX, SX, -SY0 - .5, -SY1, SZ - .16, seed + 4, .16, .03, 4)); k = 1 if not far_() else 3
    for i in range(1, n, k): x1 = -SX - (i - 1) * t; L.append(cope(W, x1 - k * t - .02, x1 + .02, -SY0, -SY1, SZ - i * r_ - .16, seed + i, .16, .02, 1)); L.append(bar((x1 - k * t, SY1 + .02, SZ - i * r_ - .29), (x1 - k * t, SY0, SZ - i * r_ - .29), .26 + .2 * (k - 1), .02, (-1, 0, 0), ['#9b907c'], i, rings=1, grain=0))
    if breast:
        P = lambda a, b, h: np.stack(np.broadcast_arrays(np.asarray(a, float), SY1 - .02 - np.asarray(h, float), np.asarray(b, float) + np.where(np.asarray(a, float) < -SX, (np.asarray(a, float) + SX) * r_ / t, 0)), -1); Wb = lambda u, z, h: P(u, z, np.asarray(h, float) - .30); L.append(block(Wb, xe + .4, SX + .02, 0, .30, SZ - .1, SZ + .85, seed + 40, 'fblr', warp=0, big=.9)); L.append(cope(Wb, xe + .36, SX + .06, 0, .30, SZ + .84, seed + 41, .11, .05, 10))
        We = lambda u, z, h: np.stack(np.broadcast_arrays(SX - .30 + np.asarray(h, float), np.asarray(u, float), np.asarray(z, float)), -1); L.append(block(We, SY1, SY0 + .1, 0, .30, SZ - .1, SZ + .85, seed + 42, 'fb', warp=0, big=.9)); L.append(cope(We, SY1, SY0 + .1, 0, .30, SZ + .84, seed + 43, .11, .05, 3))
    return L
def stonestair_row(r, SX, SZ, SY0, SY1):
    n = int(round(SZ / .25)); xe = -SX - n * .29; D = S.DEEP; r.stand([(xe - .29, SY1 + .28), (xe - .29, SY0), (-SX, SY0), (-SX, SY1 + .28)], [0, 0, SZ, SZ]); r.box(-SX, SX, SY1 + .28, SY0 + .4, SZ); r.wall(SX - .15, SY1, SX - .15, SY0, .15, D, SZ + .95); e = np.linspace(xe, -SX, 6)
    for a, b in zip(e[:-1], e[1:]): z = SZ + (b + SX) / .29 * .25; r.wall(a, (SY0 + SY1) / 2, b, (SY0 + SY1) / 2, (SY0 - SY1) / 2, D, z - (b - a) / .29 * .25 - .25) if z > 1.4 else None; r.wall(a, SY1 + .15, b, SY1 + .15, .15, D, z + .9)
    r.wall(-SX, (SY0 + SY1) / 2, SX, (SY0 + SY1) / 2, (SY0 - SY1) / 2, D, SZ - .3); r.wall(-SX, SY1 + .15, SX, SY1 + .15, .15, D, SZ + .95)
def gabled(x, y0, y1, z, rise, seed, pal=SLATE, heads='dragon', size=1.3, over=.55, front=.70, back=.70, kind='shake', loft=.95):
    """a steep roof with its ridge along y, both gables boarded, beasts' heads at both ends"""
    L = []
    for at, k in ((S.PL_(0, y0), 0), (S.PL_(0, y1, -1), 1)): o = Op('win', 0, .80, z + loft, z + loft + 1.1); L += [planks(at, -x, x, z - .02, tent(x, z, rise), [o], seed + k, 'hoard', batten=True), window_(at, o, seed + 2 + k, 'frame', PAINT['red'])]
    L += roof(x, y0 - front, y1 + back, z + .17, rise, seed + 10, kind, over, 'frame', pal=pal, cut=GOLD, heads=heads, size=size, horns=False)
    if heads: C, K = x / math.hypot(x, rise), rise / math.hypot(x, rise); L += [head(V(s * .02, y1 + back + .06, z + rise + .21), s, size, heads, FRAME[0], seed + 5, C, K) for s in (1, -1)]
    return L

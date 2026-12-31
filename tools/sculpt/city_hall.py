"""blender -b --factory-startup -P tools/sculpt/city_hall.py -- <work>/city_hall [names] : what stands within the castle's walls (Angus, GD's order E2, 2026-12-29): the jarl's hall, 30 by 11 m,
"in the grandest manner: carved posts, painted, shield-hung, tall roof", its door's leaves, the barracks, the stable, the well. The hall has a high nave on two rows of carved posts and a lower
roof round it, as the oldest stave churches do; its gable, with the porch, looks to the court (-y). It stands on a foot of stone 0.9 m high, with broad steps."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import city_stone as S
from city_house import *
RED, GLD, BLU, WHT, BLK = '#8a3a2a', '#c4a058', '#3f5f78', '#d9cfb4', '#2e2824'
def discs(at, u, z, r_, a, b, seed, kind=0, tilt=.0):
    """a painted shield hung on a wall: a round of planks in two colours, its boss and rim of iron"""
    n = 20 if not far_() else 10; t = np.arange(n) / n * 6.2832; P = [(u, z, .11)] + [(u + math.cos(q) * r_ * .97, z + math.sin(q) * r_ * .97, .065) for q in t]; Q = np.array(P); s = Skin(at(Q[:, 0], Q[:, 1], Q[:, 2]), [(0, i + 1, (i + 1) % n + 1) for i in range(n)]); s = facets(s, np.tile(hx(a), (n + 1, 1))); N = nrm(at); s.n = np.tile(N, (len(s.p), 1)); m = (np.repeat(t, 3) + math.pi / n)
    w = dict(enumerate((np.floor(m / (math.pi / 2)) % 2 == 0, np.sin(m) > 0, np.floor(m / (math.pi / 4)) % 2 == 0, np.abs(np.sin(m * 1.5)) > .7)))[kind % 4]; s.c = np.where(w[:, None], hx(a), hx(b)) * (.86 + .22 * noise(s.p[:, 0] * 3 + seed, s.p[:, 1] * 3, s.p[:, 2] * 9))[:, None]; L = [s]
    if far_(): return L
    e = np.linspace(0, 6.2832, 25); L.append(ribbon(at(u + np.cos(e) * r_, z + np.sin(e) * r_, e * 0 + .068), .055, np.full(25, .014), '#6a5a48', N)); q = lathe([(.095, 0), (.09, .03), (.06, .065), (.002, .08)], 10, hx('#73767b')); o = at(np.array([u]), np.array([z]), np.array([.10]))[0]; A = unit(at(np.array([u + 1.]), np.array([z]), np.array([0.]))[0] - at(np.array([u]), np.array([z]), np.array([0.]))[0]); B = np.cross(N, A); M = np.stack([A, B, N]); q.p, q.n = q.p @ M + o, q.n @ M; return L + [q]
def carvedpost(p, r_, z0, z1, seed, c='#6b4a34', bands=(RED, GLD), turns=2.2, head_=True):
    """a round post with a cut band winding up it, a turned foot and a carved head"""
    x, y = p; h = z1 - z0; prof = [(r_ * 1.45, 0), (r_ * 1.45, .16), (r_ * 1.1, .26), (r_ * 1.02, .34), (r_, h * .5), (r_ * .95, h - .42), (r_ * 1.05, h - .36), (r_ * 1.3, h - .22), (r_ * 1.5, h - .05), (r_ * 1.5, h)]; s = lathe(prof, 14 if not far_() else 7, hx(c)); s.p = s.p + V(x, y, z0); s.c = np.clip(s.c * (.84 + .3 * noise(s.p[:, 0] * 7, s.p[:, 1] * 7, s.p[:, 2] * .8 + seed))[:, None], 0, 1); L = [s]
    if far_(): return L
    n = 64
    for k, b in enumerate(bands): t = np.linspace(0, 1, n); a = (t * turns + k * .5) * 6.2832; z = z0 + .42 + t * (h - .9); N = np.stack([np.cos(a), np.sin(a), a * 0], 1); q = N * (r_ * (1.0 - .05 * t) + .012)[:, None] + np.stack([a * 0 + x, a * 0 + y, z], 1); L.append(sweepband(q, N, .075, b))
    for z, b in ((z0 + .38, GLD), (z1 - .47, GLD)): a = np.linspace(0, 6.2832, 19); N = np.stack([np.cos(a), np.sin(a), a * 0], 1); L.append(sweepband(N * (r_ + .02) + V(x, y, z), N, .06, b))
    return L
def sweepband(P, N, w, c):
    """a flat band along P lying on a round thing whose outward ways are N"""
    P, N = np.asarray(P), np.asarray(N); T_ = np.gradient(P, axis=0); T_ /= np.linalg.norm(T_, axis=1, keepdims=True) + 1e-9; B = np.cross(N, T_); n = len(P); Q = np.concatenate([P - B * w / 2, P + N * .012, P + B * w / 2]); i = np.arange(n - 1); f = np.concatenate([np.stack([i + a * n, i + 1 + a * n, i + 1 + (a + 1) * n], 1) for a in (0, 1)] + [np.stack([i + a * n, i + 1 + (a + 1) * n, i + (a + 1) * n], 1) for a in (0, 1)]); s = Skin(Q, f); s.n = np.concatenate([N, N, N]); g = np.cross(s.p[f[:, 1]] - s.p[f[:, 0]], s.p[f[:, 2]] - s.p[f[:, 0]]); m = (g * s.n[f[:, 0]]).sum(1) < 0; s.f = np.where(m[:, None], f[:, ::-1], f); s.c = np.tile(hx(c), (3 * n, 1)) * np.concatenate([np.full(n, .82), np.full(n, 1.06), np.full(n, .82)])[:, None]; return s
def knot(at, u0, u1, z, amp, n, seed, cs=(RED, GLD), w=.06, vert=False):
    """a plait of two bands running along a beam, or up a plank"""
    if far_(): return []
    m = int(n * 14); t = np.linspace(0, 1, m); L = []
    for k, c in enumerate(cs): a = lerp(u0, u1, t); b = z + amp * np.sin(t * n * 6.2832 + k * math.pi); h = .012 + .010 * np.cos(t * n * 6.2832 * 2 + k * math.pi); P = at(a, b, h) if not vert else at(b, a, h); L.append(sweepband(P, np.tile(nrm(at), (m, 1)), w, c))
    return L
HO, HN, Y0, Y1, ZB, ZE, ZC, ZN, RISE = 5.5, 3.1, -15.0, 15.0, .9, 4.0, 6.35, 7.7, 5.7          # half breadth of the house and of its nave, its two ends, floor, lower eaves, where the lower roof meets the nave, the nave's eaves, its roof's rise
PY = np.array([-12.5, -7.5, -2.5, 2.5, 7.5, 12.5]); WY = np.array([-11.16, -3.72, 3.72, 11.16]); DW, DH = 2.5, 3.05
def prof(a): a = np.abs(np.asarray(a, float)); return np.where(a > HN, ZE + (HO - a) * (ZC - ZE) / (HO - HN), ZN + (HN - a) * RISE / HN)
def tight(at, u0, u1, z0, top, ops):
    """a dark skin in the middle of a boarded wall, so that no daylight stands between its planks"""
    if far_(): return None
    q = net(lambda a, b, h: at(a, np.minimum(b, top(a) - .02), h), u0, u1, z0, float(np.max(top(np.linspace(u0, u1, 31)))), .5, ops, c='#2f2620', h=-.025); return both_ways(q)
def hall(seed):
    L = []; far = far_(); F, B, R_, L_ = PL_(Y0), PL_(Y1, -1), SD_(HO), SD_(-HO, -1); door = Op('door', 0, DW, ZB, ZB + DH); back = Op('door', -3.9, 1.15, ZB, ZB + 2.1, paint='red'); wall = 'brown'
    L += plinth(-HO, HO, Y0, Y1, ZB - .02, seed, -3.0, out_=.28)
    top = lambda a: prof(a) - .03; hi = [Op('win', u, .62, ZN + .9, ZN + 1.75, shut=0) for u in (-.95, .95)] + [Op('win', 0, .62, ZN + 2.5, ZN + 3.3, shut=0)]
    L.append(planks(F, -HO, HO, ZB, top, [door] + hi, seed + 1, wall, batten=True)); L.append(planks(B, -HO, HO, ZB, top, [back] + hi, seed + 2, wall, batten=True)); L += [tight(F, -HO, HO, ZB, top, [door] + hi), tight(B, -HO, HO, ZB, top, [back] + hi)]
    for at, k in ((F, 0), (B, 10)): L += [window_(at, o, seed + 3 + k + i, 'dark') for i, o in enumerate(hi)]
    sw = {1: [Op('win', y, .62, 2.45, 3.25, paint='red', shut=0) for y in WY], -1: [Op('win', -y, .62, 2.45, 3.25, paint='red', shut=0) for y in WY]}
    for s, at in ((1, R_), (-1, L_)):
        u0, u1 = (Y0, Y1) if s > 0 else (-Y1, -Y0); L.append(planks(at, u0, u1, ZB, flat_top(ZE), sw[s], seed + 5 + s, wall)); L.append(tight(at, u0, u1, ZB, flat_top(ZE), sw[s])); L += [window_(at, o, seed + 20 + i, 'dark') for i, o in enumerate(sw[s])]
        st = np.linspace(u0 + .12, u1 - .12, 13); L.append(bars([at(u, ZB - .05, .02) for u in st], [at(u, ZE - .1, .02) for u in st], .30, .30, nrm(at), TIMB['red'], seed + 7 + s, 5, ch=.09, wob=.004, grain=1))          # round staves, painted
        L.append(bar(at(u0 - .1, ZB + .08, .02), at(u1 + .1, ZB + .08, .02), .30, .30, nrm(at), TARD, seed + 9 + s, 8)); L.append(bar(at(u0 - .1, ZE - .16, .02), at(u1 + .1, ZE - .16, .02), .34, .30, nrm(at), TARD, seed + 11 + s, 8)); L += knot(lambda a, b, h, at=at: at(a, b, h + .175), u0, u1, ZE - .16, .075, 22, seed + 12)
        for i, (a, b) in enumerate(zip(st[:-1], st[1:])):          # a shield between every two staves, two where no window is
            m = (a + b) / 2; w_ = any(abs(m - o.u) < .7 for o in sw[s]); r = rs(seed + i * 7 + s); cs = [(RED, WHT), (BLU, WHT), (GLD, BLK), (RED, GLD), (BLU, GLD), (WHT, BLK)]
            for q in ((m,) if not w_ else ()): L += discs(at, q, 2.55 + r.uniform(-.03, .03), .47, *cs[(i * 5 + (s > 0) * 2) % 6], seed + i, i + (s > 0))
        # the nave's wall over the lower roof
        N = SD_(s * HN, s); cw = [Op('win', s * (y + 0), .60, 6.75, 7.30, shut=0) for y in PY]; L.append(planks(N, u0, u1, ZC - .9, flat_top(ZN), cw, seed + 14 + s, 'dark')); L.append(tight(N, u0, u1, ZC - .9, flat_top(ZN), cw)); L += [window_(N, o, seed + 40 + i, 'dark') for i, o in enumerate(cw)]; L.append(bar(N(u0 - .1, ZN - .10, .02), N(u1 + .1, ZN - .10, .02), .24, .24, nrm(N), TIMB['red'], seed + 16 + s, 8))
        # the lower roof
        run = HO - HN; up_ = ZC - ZE; at2, _ = slope_at(HO, Y0 - .75, Y1 + .55, ZE, HO * up_ / run, .85, s); ln = math.hypot(run, up_) + .85 + .06; wd = Y1 - Y0 + 1.3; L.append(shakes(at2, 0, ln, lambda b: wd, seed + 17 + s, SHAKE, w=.24, show=.36, th=.028, moss=.5)); u = net(lambda a, b, h: at2(a / wd, b, h - .05), 0, wd, .02, ln, .9 if not far else 4, c='#5a4b3d'); L.append(both_ways(u))
        if not far: T = np.linspace(.012, .988, 27); L.append(bars([at2(t, .06, -.13) for t in T], [at2(t, ln, -.13) for t in T], .13, .17, at2(.5, 1, 1.) - at2(.5, 1, 0.), TIMB['brown'], seed + 18 + s, 3, grain=1))
        for t, sg in ((0, -1 if s > 0 else 1), (1, 1 if s > 0 else -1)): o = V(0, sg, 0); p0, p1 = at2(t, -.10, -.02) + o * .04, at2(t, ln + .05, -.02) + o * .04; L.append(bar(p0, p1, .32, .06, o, TIMB['red'], seed + 19 + sg, 5, grain=3))
        L.append(head(at2(0 if s > 0 else 1, -.10, .10) + V(s * .02, -.06, 0), s, .75, 'curl', TIMB['red'][0], seed, .8, .6))
    # the great roof with its carved gable
    L += roof(HN, Y0 - 1.15, Y1 + .9, ZN, RISE, seed + 50, 'board' if False else 'shake', .85, 'red', inside=True, horns=False, cut=None, heads='dragon', size=1.75, moss=.5); L.append(head(V(.02, Y1 + .9, ZN + RISE + .06), 1, 1.35, 'dragon', TIMB['red'][0], seed, .47, .88)); L.append(head(V(-.02, Y1 + .9, ZN + RISE + .06), -1, 1.35, 'dragon', TIMB['red'][0], seed, .47, .88))
    if not far:
        for s in (1, -1): at3, ln = slope_at(HN, Y0 - 1.15, Y1 + .9, ZN, RISE, .85, s); b = np.linspace(.1, ln - .2, 90); q = 0 if s > 0 else 1; L += [sweepband(at3(b * 0 + q, b, .0 + b * 0 + sg * .06 * np.sin(b * 5.5)) + V(0, -.075, 0), np.tile(V(0, -1, 0), (90, 1)), .055, k) for sg, k in ((1, GLD), (-1, WHT))]
    for y in (-8, 0, 8): L += [bars([(sx * .5, y + sy * .75, ZN + RISE - .75) for sx in (1, -1) for sy in (1, -1)], [(sx * .5, y + sy * .75, ZN + RISE + .75) for sx in (1, -1) for sy in (1, -1)], .12, .12, (0, 1, 0), TIMB['red'], seed + y, 2, grain=0), *[q for q in roof(.62, y - 1.05, y + 1.05, ZN + RISE + .68, .85, seed + 60 + y, 'shake', .22, 'red', horns=True, moss=.4)]]          # where the smoke goes out
    # beams across the front, painted, and the staves of the gable
    for z, w in ((ZE - .10, HO + .1), (ZN - .05, HN + .12)):
        for at, sd in ((F, 0), (B, 1)): L.append(bar(at(-w, z, .06), at(w, z, .06), .36, .26, nrm(at), TIMB['red'], seed + 70 + sd, 8)); L += knot(lambda a, b, h, at=at: at(a, b, h + .195), -w, w, z, .085, w * 1.1, seed + 71)
    for at, sd in ((F, 0), (B, 1)): X = [-HO + .1, -HN, HN, HO - .1]; L.append(bars([at(x, ZB - .05, .05) for x in X], [at(x, float(prof(x)) - .25, .05) for x in X], .34, .34, nrm(at), TIMB['red'], seed + 72 + sd, 6, ch=.10, wob=.004, grain=1))
    for x, c in ((-4.3, (RED, WHT)), (4.3, (BLU, WHT)), (-2.45, (GLD, BLK)), (2.45, (GLD, BLK))): L += discs(F, x, 2.6, .52, *c, seed, 2 if abs(x) > 4 else 0)
    # the door, its frame as wide planks carved from top to bottom
    for s in (1, -1): L.append(bar(F(s * (DW / 2 + .24), ZB, .05), F(s * (DW / 2 + .24), ZB + DH + .30, .05), .46, .20, V(0, -1, 0), TIMB['brown'], seed + 75 + s, 6)); L += knot(lambda a, b, h: F(a, b, h + .155), ZB + .1, ZB + DH + .2, s * (DW / 2 + .24), .13, 3.5, seed + 76, (GLD, RED), .07, True)
    L.append(bar(F(-DW / 2 - .55, ZB + DH + .24, .06), F(DW / 2 + .55, ZB + DH + .24, .06), .46, .24, V(0, -1, 0), TIMB['brown'], seed + 77, 6)); L += knot(lambda a, b, h: F(a, b, h + .185), -DW / 2 - .5, DW / 2 + .5, ZB + DH + .24, .13, 3.5, seed + 78, (GLD, RED), .07)
    if far: L.append(dark(B, -3.9 - .575, -3.9 + .575, ZB, ZB + 2.1, -.12))          # from afar there is nothing within: the sky stood in the doorway
    L.append(doorframe(B, back, seed + 79, 'dark')); L.append(block(lambda u, z, h: np.stack(np.broadcast_arrays(3.9 + np.asarray(u, float), Y1 + .28 + np.asarray(h, float), np.asarray(z, float)), -1), -.8, .8, 0, .5, -.4, .56, seed + 80, 'fblrt', pal=FIELD, big=2.2, warp=0)); L.append(block(lambda u, z, h: np.stack(np.broadcast_arrays(3.9 + np.asarray(u, float), Y1 + .78 + np.asarray(h, float), np.asarray(z, float)), -1), -.8, .8, 0, .4, -.4, .26, seed + 81, 'fblrt', pal=FIELD, big=2.2, warp=0))
    # the porch before it, on four carved posts, and its steps
    pw, p0 = 2.15, Y0 - 3.1; pe, pr = 4.45, 2.9; L.append(block(lambda u, z, h: np.stack(np.broadcast_arrays(np.asarray(u, float), Y0 - .2 - np.asarray(h, float), np.asarray(z, float)), -1), -pw - .45, pw + .45, 0, 3.25, -3.0, ZB - .02, seed + 82, 'flrt', big=1.5, warp=0))
    for i in range(3): L.append(block(lambda u, z, h, i=i: np.stack(np.broadcast_arrays(np.asarray(u, float), Y0 - 3.45 - i * .38 - np.asarray(h, float), np.asarray(z, float)), -1), -pw - .45 - i * .0, pw + .45 + i * .0, 0, .40, -3.0, ZB - .02 - (i + 1) * .225, seed + 83 + i, 'flrt', pal=FLAG, big=2.2, warp=0, nick=.3))
    for x in (pw, -pw):
        for y in (p0, Y0 - .30): L += carvedpost((x, y), .19, ZB, pe, seed + int(x * 3 + y), TIMB['brown'][0])
        L.append(bar((x, p0 - .25, pe + .12), (x, Y0 - .06, pe + .12), .26, .28, (0, 0, 1), TIMB['red'], seed + 86, 4)); L.append(bars([(x, p0 + .25, ZB + .55), (x, p0 + .25, ZB + .95)], [(x, Y0 - .45, ZB + .55), (x, Y0 - .45, ZB + .95)], .12, .12, (1, 0, 0), TIMB['brown'], seed + 87, 4)); L.append(bars([(x, y, ZB) for y in np.linspace(p0 + .5, Y0 - .7, 7)], [(x, y, ZB + .95) for y in np.linspace(p0 + .5, Y0 - .7, 7)], .07, .07, (1, 0, 0), TIMB['brown'], seed + 88, 2, grain=0))
    L.append(bar((-pw - .25, p0, pe + .16), (pw + .25, p0, pe + .16), .34, .28, (0, -1, 0), TIMB['red'], seed + 89, 6)); PF = PL_(p0); L += knot(lambda a, b, h: PF(a, b, h + .15), -pw - .2, pw + .2, pe + .16, .08, 4, seed + 90); L += roof(pw + .1, p0 - .75, Y0 - .12, pe + .28, pr, seed + 91, 'shake', .55, 'red', inside=True, horns=False, cut=(GLD, WHT), heads='dragon', size=1.05, moss=.5)
    L.append(planks(PF, -pw, pw, pe + .3, tent(pw + .1, pe + .28, pr, .12), [], seed + 92, 'brown', batten=True)); L += discs(PF, 0, pe + 1.25, .50, RED, GLD, seed, 1)
    if far: return L
    L += inside(seed + 200, back); return L
def inside(seed, back):
    """the nave between its posts, the long fires, the benches along the walls, the high seat"""
    L = []; e = .16; L.append(floorboards(-HO + e, HO - e, Y0 + e, Y1 - e, ZB, seed, 'x', TIMB['brown'], .30))
    for i, y in enumerate(PY):
        for s in (1, -1): L += carvedpost((s * HN, y), .25, ZB, 6.1, seed + i * 2 + s, TIMB['brown'][1], (RED, GLD), 2.6); L += knee((s * HN, y), s, seed + i)
        L.append(bar((-HN - .2, y, 6.95), (HN + .2, y, 6.95), .34, .30, (0, 1, 0), TIMB['dark'], seed + 20 + i, 6)); f = lambda a, b, h, y=y: np.stack(np.broadcast_arrays(np.asarray(a, float), y - .155 - np.asarray(h, float), np.asarray(b, float)), -1); L += knot(f, -HN, HN, 6.95, .08, 5, seed); L.append(bars([(0, y, 7.1)], [(0, y, ZN + RISE - .3)], .22, .22, (0, 1, 0), TIMB['dark'], seed + 30 + i, 4)); L.append(bars([(s * HN, y, 5.9) for s in (1, -1)], [(s * (HO - .1), y, 3.8) for s in (1, -1)], .16, .20, (0, 1, 0), TIMB['dark'], seed + 40 + i, 3))
    for s in (1, -1):
        L.append(bar((s * HN, Y0 + .1, 6.25), (s * HN, Y1 - .1, 6.25), .34, .36, (0, 0, 1), TIMB['red'], seed + 50 + s, 8)); g = SD_(s * (HN - .18), -s); L += knot(g, -14.8, 14.8, 6.27, .085, 20, seed + 51)
        # round arches of plank from post to post
        for a, b in zip(PY[:-1], PY[1:]): t = np.linspace(0, math.pi, 13); m, r_ = (a + b) / 2, (b - a) / 2 - .25; P = np.stack([t * 0 + s * HN, m + np.cos(t) * r_, 5.05 + np.sin(t) * .95], 1); L.append(bars(P[:-1], P[1:], .24, .13, (s, 0, 0), TIMB['brown'], seed + 52, 2, grain=0))
        # the benches along the walls, two steps up
        x0, x1 = sorted((s * (HO - .2), s * (HO - 1.75))); L.append(floorboards(x0, x1, -13.4, 10.4, ZB + .42, seed + 55, 'x', OAKG, .28)); f = SD_(s * (HO - 1.75), -s); L.append(planks(f, *((-10.4, 13.4) if s > 0 else (-13.4, 10.4)), ZB, flat_top(ZB + .38), [], seed + 56, 'brown'))
    L += [walllamp((s * (HO - .3), y, ZB + 2.3), V(s, 0, 0), .26) for s in (1, -1) for y in (-7.44, 0, 7.44)]
    # the fires: three hearths in one long frame of stone
    W = lambda u, z, h: np.stack(np.broadcast_arrays(np.asarray(h, float), np.asarray(u, float), np.asarray(z, float)), -1)
    for a, b, c, d in ((-9, 6, .72, .98), (-9, 6, -.98, -.72)): L.append(block(W, a, b, c, d, ZB - .02, ZB + .24, seed + 60, 'fblrt', big=1.5, warp=0, nick=.2))
    for y in (-9, -4, 1, 6): L.append(block(W, y - .13, y + .13, -.74, .74, ZB - .02, ZB + .24, seed + 61, 'lrt', big=1.5, warp=0, nick=0))
    q = net(UP_(ZB + .05), -.74, .74, -9, 6, .25); q.c = hx('#6a5a4c') * (.65 + .8 * noise(q.p[:, 0] * 5, q.p[:, 1] * 5))[:, None]; L.append(q)
    # the high seat on its step, between two tall pillars with beasts' heads
    L.append(floorboards(-HO + .2, HO - .2, 11.0, 14.8, ZB + .30, seed + 70, 'x', TIMB['red'], .30)); L.append(planks(PL_(11.0), -HO + .2, HO - .2, ZB, flat_top(ZB + .27), [], seed + 71, 'brown')); L += knot(lambda a, b, h: PL_(11.0)(a, b, h + .03), -HO + .3, HO - .3, ZB + .14, .06, 9, seed + 72); L.append(floorboards(-1.9, 1.9, 12.3, 14.8, ZB + .62, seed + 73, 'x', TIMB['brown'], .28)); L.append(planks(PL_(12.3), -1.9, 1.9, ZB + .3, flat_top(ZB + .58), [], seed + 74, 'red'))
    for s in (1, -1): L += carvedpost((s * 1.35, 13.3), .17, ZB + .62, 5.0, seed + 75 + s, TIMB['red'][0], (GLD, WHT), 3); L.append(head(V(s * 1.35, 13.3, 5.05), s, 1.0, 'dragon', TIMB['red'][0], seed, .9, .3)); L += [planks(SD_(s * -1.9, s), *sorted((s * 12.3, s * 14.8)), ZB + .3, flat_top(ZB + .58), [], seed + 76, 'red')]
    z = ZB + .62; at = PL_(14.1); L += [planks(at, -1.05, 1.05, z, lambda a: z + 2.35 + .55 * np.cos(np.asarray(a, float) * 1.45), [], seed + 77, 'brown'), *knot(at, -.95, .95, z + 2.2, .15, 3, seed + 78, (GLD, RED), .08), *discs(at, 0, z + 1.55, .36, RED, GLD, seed, 2), bar((-.95, 13.75, z + .52), (.95, 13.75, z + .52), .75, .08, (0, 0, 1), TIMB['brown'], seed + 79, 4), planks(PL_(13.4), -.95, .95, z, flat_top(z + .5), [], seed + 80, 'red'), *knot(lambda a, b, h: PL_(13.4)(a, b, h + .02), -.9, .9, z + .25, .13, 3, seed + 81, (GLD, WHT), .06)]
    for s in (1, -1): L.append(bar((s * .92, 13.3, z + .95), (s * .92, 14.1, z + .95), .12, .10, (0, 0, 1), TIMB['red'], seed + 82, 3)); L.append(bar((s * .92, 13.42, z), (s * .92, 13.42, z + .95), .12, .12, (0, 1, 0), TIMB['red'], seed + 83, 3))
    f = lambda a, b, h: np.stack(np.broadcast_arrays(np.asarray(a, float), Y1 - .16 - np.asarray(h, float), np.asarray(b, float)), -1)          # cloths on the wall behind
    for x, w, c, d in ((0, 2.6, RED, GLD), (-2.15, 1.2, BLU, WHT), (2.15, 1.2, BLU, WHT)):
        u, v = np.meshgrid(np.linspace(-.5, .5, 13), np.linspace(0, 1, 12), indexing='ij'); P = f(x + u * w, 6.4 - v * 2.6 - .28 * (v > .99) * (1 - np.abs(u * 2)), .05 + .05 * np.sin(u * 14 + v * 2) * v); C = np.where(((np.abs(u) > .43) | (v < .06) | (v > .9) | (np.abs(np.abs(u) - .5 * np.abs(np.sin(v * 9))) < .05))[..., None], hx(d), hx(c)) * (.85 + .25 * noise(u * 9 + x, v * 12))[..., None]; L.append(sheet(P, C.reshape(-1, 3), .008))
    for s, at in ((1, SD_(HO - .16, -1)), (-1, SD_(-HO + .16, 1))):          # shields within
        for i, y in enumerate((-8.68, -6.2, -1.24, 1.24, 6.2, 8.68)): L += discs(at, -s * y if s > 0 else y, 2.95, .42, *((RED, WHT), (BLU, WHT), (GLD, BLK), (RED, GLD))[i % 4], seed + i, i)
    return L
def knee(p, s, seed): x, y = p; return [bars([(x - s * .12, y, 5.3)], [(x - s * 1.05, y, 6.78)], .20, .18, (0, 1, 0), TIMB['brown'], seed, 3), bars([(x, y + q * .12, 5.2) for q in (1, -1)], [(x, y + q * .75, 6.1) for q in (1, -1)], .16, .16, (1, 0, 0), TIMB['brown'], seed + 1, 3)]
both('city_hall_1', lambda: hall(1301), .16, None)
def hall_row(r):
    e = .16; h = 9.5; r.wall(-HO, Y0 + e / 2, -DW / 2, Y0 + e / 2, .15, -3, h); r.wall(DW / 2, Y0 + e / 2, HO, Y0 + e / 2, .15, -3, h); r.wall(-DW / 2, Y0 + e / 2, DW / 2, Y0 + e / 2, .15, ZB + DH, h); r.wall(-DW / 2, Y0 + e / 2, DW / 2, Y0 + e / 2, .15, -3, ZB - .3)
    bx = 3.9; r.wall(-HO, Y1 - e / 2, bx - .575, Y1 - e / 2, .15, -3, h); r.wall(bx + .575, Y1 - e / 2, HO, Y1 - e / 2, .15, -3, h); r.wall(bx - .575, Y1 - e / 2, bx + .575, Y1 - e / 2, .15, ZB + 2.1, h)
    for s in (1, -1):
        r.wall(s * (HO - e / 2), Y0, s * (HO - e / 2), Y1, .15, -3, ZE); r.wall(s * (HO + .15), Y0, s * (HO + .15), Y1, .15, -3, ZB); r.put('doors', s * DW / 4, Y0, ZB, 0, w=DW / 2, h=DH, open=True, leaf='city_doorHall_1', hinge=s)
        for y in PY: r.wall(s * HN, y - .02, s * HN, y + .02, .27, ZB, 6.1)
        for y in (Y0 - 3.1, Y0 - .3): r.wall(s * 2.15, y - .02, s * 2.15, y + .02, .22, ZB, 4.6)
        r.wall(s * 2.15, Y0 - 3.0, s * 2.15, Y0 - .3, .08, ZB - 1.2, ZB + 1.0); r.box(*sorted((s * (HO - 1.75), s * (HO - .2))), -13.4, 10.4, ZB + .42); r.wall(s * 1.35, 13.28, s * 1.35, 13.32, .2, ZB, 5.0); r.wall(s * .85, -9.1, s * .85, 6.1, .15, ZB - .1, ZB + .26)
        for i in range(7): r.put('seats', s * (HO - .95), -12 + i * 3.4, ZB + .42, -90 * s)
        for y in (-7.44, 0, 7.44): r.put('lamps', s * (HO - .3), y, ZB + 2.3, -90 * s)
        for y in (-7.5, -2.5, 2.5): r.put('things', s * 1.95, y, ZB, 90, n='table'); r.put('things', s * 2.6, y, ZB, -90 * s, n='bench')
        r.put('things', s * 3.6, 12.3, ZB + .3, 180, n='chest'); r.put('things', s * 4.7, -13.9, ZB, 0, n='barrel')
    r.wall(-1.05, 14.15, 1.05, 14.15, .12, ZB, 4.0); r.wall(-.95, 13.75, .95, 13.75, .38, ZB, ZB + 1.1); r.wall(0, -9, 0, 6, .7, ZB - .1, ZB + .2)
    r.box(-HO, HO, Y0, 11.0, ZB); r.box(-HO, HO, 11.0, Y1, ZB + .30); r.box(-1.9, 1.9, 12.3, 14.8, ZB + .62); r.box(-HO, HO, Y0 + 26, Y1, ZB); r.box(-2.6, 2.6, Y0 - 3.45, Y0 + .1, ZB)
    for i in range(3): r.box(-2.6, 2.6, Y0 - 3.45 - (i + 1) * .38, Y0 - 3.45 - i * .38, ZB - (i + 1) * .225)
    r.box(bx - .8, bx + .8, Y1 - .1, Y1 + .78, .58); r.box(bx - .8, bx + .8, Y1 + .78, Y1 + 1.18, .28); r.put('doors', bx, Y1, ZB, 180, w=1.15, h=2.1, open=True, leaf='city_door_red', hinge=-1)
    for z in (1,):
        for y in WY: r.put('windows', HO, y, 2.85, 90, w=.62, h=.8, open=False); r.put('windows', -HO, y, 2.85, -90, w=.62, h=.8, open=False)
        for y in PY: r.put('windows', HN, y, 7.02, 90, w=.6, h=.55, open=False); r.put('windows', -HN, y, 7.02, -90, w=.6, h=.55, open=False)
        for x, z in ((-.95, ZN + 1.32), (.95, ZN + 1.32), (0, ZN + 2.9)): r.put('windows', x, Y0, z, 0, w=.62, h=.85, open=False)
    r['rooms'].append(dict(x0=-5.3, x1=5.3, z0=-14.8, z1=14.8, y=ZB, ceil=ZN, top=ZN + RISE)); r.put('seats', 0, 13.7, ZB + .62, 0, high=True); r['hearth'] = dict(x=0.0, y=ZB + .05, z=1.5, yaw=0.0, size=1.1); r['hearths'] = [dict(x=0.0, y=ZB + .05, z=v, yaw=0.0, size=1.1) for v in (6.5, 1.5, -3.5)]; r['smoke'] = dict(x=0.0, y=ZN + RISE + 1.4, z=0.0)
if want('city_hall_1'): r = Row('city_hall_1'); r.update(kind='hall', foot=dict(x0=-5.8, x1=5.8, z0=-15.3, z1=18.5), over=dict(x0=-6.4, x1=6.4, z0=-16, z1=19.6), eave=ZN, ridge=rd(ZN + RISE), floor=ZB, enter=True, cover='shake'); hall_row(r); keep(r)
def hallleaf(seed):
    """one of the two leaves: 1.25 by 3.05, carved all over, hung at 0"""
    at = PL_(0.); w, h = 1.25, DH; return [doorleaf(at, 0, w, .02, h - .02, seed, '#6d4630', 1, h=-.04), *knot(lambda a, b, q: at(a, b, q + .012), .25, h - .25, w * .5, .34, 2.5, seed, (GLD, RED), .085, True), *knot(lambda a, b, q: at(a, b, q + .012), .25, h - .25, w * .5, .16, 5, seed, (WHT, GLD), .035, True)]
both('city_doorHall_1', lambda: hallleaf(1391), .07, None)
# --- the hall of a lesser castle: nine metres by sixteen under one steep roof, its staves painted, shields between them, a porch before its gable
def lesser(seed):
    half, a, b, e, z0, rise = 4.4, -8.2, 8.2, 3.5, .30, 5.6; U = lambda y: W_(y, 1.75, .55, .75, paint='red', shut=0); ys = (-5.1, 0., 5.1); pw, py = 1.75, a - 2.35
    def more(L_):
        L = []; far = far_()
        for s, at in ((1, SD_(half)), (-1, SD_(-half, -1))):
            st = np.linspace(a + .14, b - .14, 9) * s; st = np.sort(st); L.append(bars([at(u, z0 - .05, .03) for u in st], [at(u, e - .05, .03) for u in st], .28, .28, nrm(at), TIMB['red'], seed + 7 + s, 5, ch=.085, wob=.004, grain=1)); L.append(bar(at(st[0] - .2, e - .16, .05), at(st[-1] + .2, e - .16, .05), .32, .28, nrm(at), TARD, seed + 11 + s, 8)); L += knot(lambda p, q, h, at=at: at(p, q, h + .20), st[0], st[-1], e - .16, .07, 14, seed + 12)
            for i, (p, q) in enumerate(zip(st[:-1], st[1:])):
                m = (p + q) / 2; cs = [(RED, WHT), (GLD, BLK), (BLU, WHT), (RED, GLD), (WHT, BLK), (BLU, GLD)]
                if all(abs(m - s * y) > .8 for y in ys): L += discs(at, m, 2.35, .44, *cs[(i * 5 + (s > 0) * 2) % 6], seed + i, i + (s > 0))
        for at in (PL_(a), PL_(b, -1)): L.append(bar(at(-half - .12, e - .02, .07), at(half + .12, e - .02, .07), .36, .26, nrm(at), TIMB['red'], seed + 15, 8)); L += knot(lambda p, q, h, at=at: at(p, q, h + .205), -half, half, e - .02, .085, 8, seed + 16); L.append(bars([at(x, z0 - .05, .06) for x in (-half + .1, -1.9, 1.9, half - .1)], [at(x, e if abs(x) > 2 else e + rise * (1 - 1.9 / half) - .3, .06) for x in (-half + .1, -1.9, 1.9, half - .1)], .32, .32, nrm(at), TIMB['red'], seed + 17, 6, ch=.10, wob=.004, grain=1))
        for x, c in ((-3.1, (RED, GLD)), (3.1, (BLU, GLD))): L += discs(PL_(a), x, 2.3, .50, *c, seed, 2)
        # the porch: two carved posts, its own small gable
        for x in (pw, -pw): L += carvedpost((x, py), .17, z0 - .28, 3.0, seed + int(x * 3), TIMB['brown'][0]); L.append(bar((x, py - .22, 3.1), (x, a - .02, 3.1), .24, .24, (0, 0, 1), TIMB['red'], seed + 21, 4))
        L.append(bar((-pw - .22, py, 3.14), (pw + .22, py, 3.14), .30, .26, (0, -1, 0), TIMB['red'], seed + 22, 6)); PF = PL_(py); L += knot(lambda p, q, h: PF(p, q, h + .14), -pw - .15, pw + .15, 3.14, .075, 4, seed + 23); L += roof(pw + .08, py - .65, a - .06, 3.24, 2.15, seed + 24, 'shake', .45, 'red', inside=True, horns=False, cut=(GLD, WHT), heads='dragon', size=.9, moss=.5); L.append(planks(PF, -pw, pw, 3.26, tent(pw + .08, 3.24, 2.15, .12), [], seed + 25, 'brown', batten=True)); L += discs(PF, 0, 3.95, .40, RED, GLD, seed, 1)
        L.append(block(lambda u, z, h: np.stack(np.broadcast_arrays(np.asarray(u, float), a - .05 - np.asarray(h, float), np.asarray(z, float)), -1), -pw - .35, pw + .35, 0, 2.75, -1.2, .13, seed + 26, 'flrt', pal=FLAG, big=2.0, warp=0, nick=.3))
        if far: return L
        # within: two rows of slender carved posts, a step at the far end with the high seat before a painted wall of planks
        for y in (-3.4, 1.6, 5.0):
            for s in (1, -1): L += carvedpost((s * 2.05, y), .15, z0, 3.42, seed + int(y * 3) + s, TIMB['brown'][1], (RED, GLD), 2.2)
        d = z0 + .26; L.append(floorboards(-half + .2, half - .2, 5.0, b - .18, d, seed + 30, 'x', TIMB['red'], .30)); L.append(planks(PL_(5.0), -half + .2, half - .2, z0, flat_top(d - .03), [], seed + 31, 'brown')); L += knot(lambda p, q, h: PL_(5.0)(p, q, h + .03), -half + .3, half - .3, z0 + .13, .055, 8, seed + 32)
        at = PL_(7.45); L += [planks(at, -1.0, 1.0, d, lambda q: d + 2.2 + .55 * np.cos(np.asarray(q, float) * 1.5), [], seed + 33, 'brown'), *knot(at, -.9, .9, d + 2.05, .14, 3, seed + 34, (GLD, RED), .08), *discs(at, 0, d + 1.5, .34, RED, GLD, seed, 2), bar((-.9, 7.1, d + .50), (.9, 7.1, d + .50), .72, .08, (0, 0, 1), TIMB['brown'], seed + 35, 4), planks(PL_(6.76), -.9, .9, d, flat_top(d + .48), [], seed + 36, 'red')]
        for s in (1, -1): L += carvedpost((s * 1.3, 6.7), .14, d, 4.3, seed + 37 + s, TIMB['red'][0], (GLD, WHT), 3); L.append(head(V(s * 1.3, 6.7, 4.35), s, .85, 'dragon', TIMB['red'][0], seed, .9, .3)); L += [bar((s * .87, 6.7, d + .92), (s * .87, 7.4, d + .92), .11, .09, (0, 0, 1), TIMB['red'], seed + 39, 3), bar((s * .87, 6.8, d), (s * .87, 6.8, d + .92), .11, .11, (0, 1, 0), TIMB['red'], seed + 40, 3)]
        W = lambda u, z, h: np.stack(np.broadcast_arrays(np.asarray(h, float), np.asarray(u, float), np.asarray(z, float)), -1)          # the long fire's frame of stone
        for p, q, c, f in ((-3.0, 1.8, .60, .84), (-3.0, 1.8, -.84, -.60)): L.append(block(W, p, q, c, f, z0 - .02, z0 + .20, seed + 41, 'fblrt', big=1.5, warp=0, nick=.2))
        for y in (-3.0, -.6, 1.8): L.append(block(W, y - .12, y + .12, -.62, .62, z0 - .02, z0 + .20, seed + 42, 'lrt', big=1.5, warp=0, nick=0))
        q = net(UP_(z0 + .04), -.62, .62, -3.0, 1.8, .25); q.c = hx('#6a5a4c') * (.65 + .8 * noise(q.p[:, 0] * 5, q.p[:, 1] * 5))[:, None]; L.append(q)
        return L
    def told(r):
        for s in (1, -1):
            r.wall(s * pw, py - .02, s * pw, py + .02, .2, z0 - .5, 3.1); r.wall(s * 1.3, 6.68, s * 1.3, 6.72, .16, z0, 4.2)
            for y in (-3.4, 1.6, 5.0): r.wall(s * 2.05, y - .02, s * 2.05, y + .02, .16, z0, 3.4)
        r.wall(-.9, 7.2, .9, 7.2, .38, z0, z0 + 2.4); r.wall(0, -3.0, 0, 1.8, .62, z0 - .1, z0 + .18); r.box(-half, half, 5.0, b, z0 + .26); r.box(-pw - .35, pw + .35, a - 2.8, a - .05, .13); r.put('seats', 0, 6.95, z0 + .26, 0, high=True)
        r['hearths'] = [dict(x=0., y=z0 + .04, z=v, yaw=0., size=1.) for v in (1.8, -.6)]; r['foot']['z1'] = rd(-py + .4); r['over']['z1'] = rd(-py + .9)
    house('city_hall_2', 'hall', half, a, b, [dict(z0=z0, z1=e, wall='plank', plank='brown', batten=True, ops=dict(front=[D_(0, 1.7, 2.45, z=z0, paint='red', carved=True), W_(0, e + 1.6, .6, .8, open=False, shut=0)], back=[D_(-3.0, 1.1, 2.05, z=z0, paint='red'), W_(0, e + 1.6, .6, .8, open=False, shut=0)], right=[U(y) for y in ys], left=[U(y) for y in ys]))], 'shake', rise, seed, True, hearth=(0, .6, 1.0), base=z0, over=.9, back_over=.6, eaves=.75, wood='red', heads='dragon', size=1.35, moss=.5, carve=True, extra=more, fill=told, deep=-2.4,
        lamps=[(s * (half - .3), y, 2.0) for s in (1, -1) for y in (-2.6, 2.6)], beds=[(-3.1, -7.0, 90), (3.1, -7.0, -90)], seats=[(s * 1.32, y, 90 if s < 0 else -90) for s in (1, -1) for y in (-2.3, .9)],
        things=[('table', s * 2.75, y, 0, 90) for s in (1, -1) for y in (-1.5, 3.3)] + [('bench', s * 3.6, y, 0, -90 * s) for s in (1, -1) for y in (-1.5, 3.3)] + [('chest', -3.4, 5.9, .26, 90), ('chest', 3.4, 5.9, .26, -90), ('wallHanging_1', -2.3, 7.9, 1.6, 0), ('wallHanging_2', 2.3, 7.9, 1.6, 0), ('barrel', 3.8, -4.9, 0, 0), ('shelf', -3.95, -4.4, 0, 90)])
lesser(1311)
# --- where the jarl's men sleep: sixteen metres, a stone foot and planks over it, bunks on both sides
def barracks(seed):
    half, a, b = 3.7, -8.0, 8.0; e1, e2 = 2.9, 5.5; W = lambda u, p='blue': W_(u, 1.35, .5, .62, paint=p, shut=1); U = lambda u: W_(u, e1 + 1.1, .55, .75, paint='blue', shut=1)
    house('city_barracks_1', 'barracks', half, a, b, [dict(z0=.18, z1=e1, wall='stone', ops=dict(right=[W(-6), W(-3.4), D_(-.6, 1.3, 2.1, carved=True, paint='blue', hood=True), W(2.2), W(5.6)], left=[W(-5), W(0), W(5)], back=[D_(0, 1.1, 2.05, paint='blue')])), dict(z0=e1 + .1, z1=e2, wall='plank', plank='brown', batten=True, ops=dict(right=[U(u) for u in (-6, -3, 0, 3, 6)], left=[U(u) for u in (-5, 0, 5)], front=[U(0)], back=[U(0)]))], 'shake', 4.4, seed, True, hearth=(-.2, 0, .8), walls_in=[(4.6, .6, 1.0, 2.8)], turn=True, over=.6, back_over=.6, wood='dark', heads='horse', size=.9, chim=(-half + .6, 0, .9, .9, 2.7, 10.6), vent=False,
        lamps=[(half - .55, -2.0, 1.8), (-half + .55, 2.2, 1.8), (half - .55, 3.6, 1.8)], beds=[(s * (half - 1.45), y, 90 if s < 0 else -90) for y in (-6.9, -5.4, -3.9) for s in (1, -1)] + [(-half + 1.45, 6.4, 90)], seats=[(-.9, 1.7, 90), (.9, 1.7, -90), (-.9, 2.6, 90)],
        things=[('table', 0, 2.1, 0, 90), ('bench', -.85, 2.1, 0, 90), ('bench', .85, 2.1, 0, -90), ('chest', half - .75, 3.0, 0, -90), ('toolRail', half - .5, -2.6, 1.5, -90), ('shelf', -half + .6, 3.6, 0, 90), ('barrel', half - .9, 6.6, 0, 0), ('barrel2', half - .9, 5.6, 0, 0), ('crate', -half + .95, 4.9, 0, 8), ('grindstone', -half + 1.1, -2.2, 0, 0)])
barracks(1401)
# --- the stable: five wide half doors to the yard, thatch, a hayloft
def stable(seed):
    half, a, b = 3.2, -7.0, 7.0; e = 2.9; ys = np.linspace(-5.4, 5.4, 5)
    def stalls(L):
        if far_(): return []
        Q = [bars([(half - .1, y, z) for z in (.35, .75, 1.15)], [(-.1, y, z) for z in (.35, .75, 1.15)], .20, .07, (0, 1, 0), OAKG, seed + int(y * 9), 4) for y in (ys[:-1] + ys[1:]) / 2] + [log((-.1, y, -.1), (-.1, y, 2.9), .10, .09, '#6b5642', seed, 8, 4) for y in (ys[:-1] + ys[1:]) / 2]; R = rs(seed); n = 900; x, y = R.uniform(-half + .3, half - .3, n), R.uniform(a + .3, b - .3, n); Q.append(straws(np.stack([x, y, x * 0 + .16], 1), np.stack([R.normal(0, 1, n), R.normal(0, 1, n), R.uniform(0, .12, n)], 1), R.normal(0, 1, (n, 3)) + V(0, 0, 3), R.uniform(.2, .45, n), .02, seed, REED, (.85, 1.2))); return Q
    house('city_stable_1', 'stable', half, a, b, [dict(z0=.10, z1=e, wall='plank', plank='brown', ops=dict(right=[D_(y, 1.5, 2.25, z=.14, paint='green' if i % 2 else 'red') for i, y in enumerate(ys)], front=[W_(0, e + .7, .9, 1.0, open=False, shut=0)], back=[W_(0, e + .7, .9, 1.0, open=False, shut=0)], left=[W_(y, 1.6, .5, .4, shut=0) for y in (-4, 0, 4)]))], 'thatch', 3.9, seed, True, whole=True, shade='grey', hearth=None, floor='clay', base=.14, turn=True, over=.5, back_over=.5, eaves=.6, wood='dark', vent=False, moss=.75, extra=stalls,
        lamps=[(-half + .3, -2.0, 1.9)], things=[('trough', half - .9, y, 0, 90) for y in ()] + [('hayHeap', -1.6, 5.6, 0, 0), ('bucket', -half + .6, 3.6, 0, 0), ('bucket', half - 1.1, 5.0, 0, 0), ('iTools', -half + .2, -2, 1.3, 90)])
stable(1423)
# --- the court's well under its own roof
def well(seed):
    r_ = 1.05; O_ = lambda a, b, h: np.stack(np.broadcast_arrays(np.sin(np.asarray(a) / r_) * (r_ + h), -np.cos(np.asarray(a) / r_) * (r_ + h), np.asarray(b, float)), -1); ri = .74; I_ = lambda a, b, h: np.stack(np.broadcast_arrays(np.sin(-np.asarray(a) / ri) * (ri - h), -np.cos(np.asarray(a) / ri) * (ri - h), np.asarray(b, float)), -1); L = [mason(O_, -math.pi * r_, math.pi * r_, -1.2, .82, seed, weather=worn(0, .8, .7, .3, seed), big=.95), mason(I_, -math.pi * ri, math.pi * ri, -1.2, .82, seed + 1, big=.9, light=.6)]; T = lambda u, z, h: np.stack(np.broadcast_arrays(np.sin(np.asarray(u, float) / r_) * (r_ + np.asarray(h, float)), -np.cos(np.asarray(u, float) / r_) * (r_ + np.asarray(h, float)), np.asarray(z, float)), -1); L.append(cope(T, -math.pi * r_, math.pi * r_, -.32, .0, .81, seed + 2, .15, .05, 14)); k = np.arange(14) / 14 * 6.2832; q = Skin(np.stack([np.sin(k) * .74, -np.cos(k) * .74, k * 0 - .55], 1), [(0, j, j + 1) for j in range(1, 13)]); q.n = np.tile(Z_, (14, 1)); q.c = np.tile(hx('#24343a'), (14, 1)); L.append(q)
    L += [cobblesround(seed)] if not far_() else []
    for s in (1, -1): L += [bar((s * 1.32, 0, -.3), (s * 1.32, 0, 2.75), .20, .20, (0, 1, 0), TIMB['dark'], seed + 3 + s, 5), bars([(s * 1.32, q * .75, 1.9) for q in (1, -1)], [(s * 1.32, q * .06, 2.68) for q in (1, -1)], .12, .12, (1, 0, 0), TIMB['dark'], seed + 5, 2), bar((s * 1.32, -.95, 2.42), (s * 1.32, .95, 2.42), .14, .15, (0, 0, 1), TIMB['dark'], seed + 6, 3)]
    rf = roof(.95, -1.75, 1.75, 2.45, 1.05, seed + 7, 'shake', .35, 'dark', inside=True, heads='curl', size=.5, horns=False); L += turned([q for q in rf])
    L += [log((-1.3, 0, 1.55), (1.3, 0, 1.55), .13, .13, '#7d6a54', seed, 10, 5), cord([V(.1, -.13, 1.55), V(.1, -.13, .9), V(.1, -.1, .5)], .016), log((1.42, 0, 1.55), (1.62, 0, 1.55), .03, .03, '#6b5a48', 3, 6, 2)] + ([bar((1.6, 0, 1.55), (1.6, -.3, 1.32), .05, .05, (1, 0, 0), OAKG, 4)] if not far_() else []); return L
def cobblesround(seed): return S.cobbles(-2.3, 2.3, -2.3, 2.3, .02, seed + 11, keep=lambda x, y: (np.hypot(x, y) < 2.25 + .25 * noise(x * 2, y * 2)) & (np.hypot(x, y) > 1.0))
both('city_well_1', lambda: well(1451), .08, None)
if want('city_well_1'): r = Row('city_well_1'); r.update(kind='well', foot=dict(x0=-1.5, x1=1.5, z0=-1.2, z1=1.2), radius=1.1); [r.wall(math.sin(a) * .9, -math.cos(a) * .9, math.sin(a + .785) * .9, -math.cos(a + .785) * .9, .18, -1.2, .96) for a in np.arange(8) * .785]; [r.wall(s * 1.32, -.02, s * 1.32, .02, .12, -.3, 2.7) for s in (1, -1)]; keep(r)
O.save()

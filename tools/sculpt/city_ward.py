"""blender -b --factory-startup -P tools/sculpt/city_ward.py -- <work>/city_ward [names] : what makes yards of the ground within a ring (Lloyd, for Angus, GD, 2026-12-31): the wall that holds up a higher yard, its end piers,
the sheds that lean against the ring's inner side, and a stair of wood up to its walk. A length of the holding wall is 4 m, its nought is the higher yard's edge; a shed is as long as a length of the ring and bends with it (city_stone.course),
its nought is the ring's foot. The front of the holding wall toward -y; the sheds open toward +y, the yard."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from city_timber import *
from city_street import pillar
# --- the wall between a higher yard and a lower one
LOW = -7.6; lean = lambda b: .055 * np.maximum(-np.asarray(b, float), 0)
def edge_(W, seed): return mason(lambda a, b, h: W(a, np.asarray(h, float) - .02, -np.asarray(b, float)), -2, 2, .10, 1.78, seed + 9, pal=FLAG, big=1.7, proud=(.004, .018), bevel=.05, tilt=.02, cut=.12, warp=0, farstep=1.5, dirt=.66)          # the flags one walks on along it
def ward(seed, var='plain'):
    W = S.course(0); O_ = lambda a, b, h: W(a, b, .30 + lean(b) + np.asarray(h, float)); w = worn(-5, 0, .7, .6, seed); L = []
    L.append(mason(O_, -2, 2, LOW, -.02, seed, tooth=True, pals=[(FIELD, lambda a, b: b < -4.4 + 1.6 * noise(a * .9 + seed, b * .4)), (FIELD, lambda a, b: noise(a * .7 + seed, b * .7) > .74)], weather=w, big=1.25, farstep=1.3, sink=-99))          # sink: its nought is its upper edge, all of it is seen (its far shape was a bare sheet under the first course)
    L += [cuboids(O_, [(-2 + i * 1.0 + .004, -1 + i * 1.0 - .004, -.10, .10, .11) for i in range(4)], seed + 1, FLAG, .05)]
    if var != 'ivy': L.append(dark(O_, .42, .47, -4.42, -4.27, .06))          # where the water gets out from behind it
    if var == 'rib':
        for z0, z1, d, hw in ((LOW, -3.4, 1.15, .62), (-3.4, -1.1, .62, .50)): L.append(block(O_, -hw, hw, 0, d, z0, z1, seed + int(-z0 * 7) + 40, 'flr', big=1.15, weather=w, sink=-99)); L.append(S.slope(O_, hw, d, z1, .62, seed + 3))
    if var == 'ivy': L.append(ivy(lambda a, b, h: O_(a, b, h), -.4, -4.6, 3.7, 2.8, seed + 4, 1700))
    L.append(edge_(W, seed)); P = lambda u, z, h: W(u, z, h); L.append(block(P, -2, 2, -.12, .30, .08, .86, seed + 5, 'fb', warp=0, big=.95, weather=worn(-9, .8, .5, .3, seed))); L.append(cope(P, -2, 2, -.12, .30, .85, seed + 6, .13, .055, 4)); return L
for n, v, s in (('city_wardWall_1', 'plain', 5003), ('city_wardWall_2', 'rib', 5011), ('city_wardWall_3', 'ivy', 5023)):
    both(n, lambda: ward(s, v), .12, None); S.told(n, lambda r: (r.wall(-2, -.09, 2, -.09, .21, LOW, .98), r.box(-2, 2, .10, 1.78, 0)))
both('city_wardWalk_1', lambda: [edge_(S.course(0), 5031)], .12, None); S.told('city_wardWalk_1', lambda r: r.box(-2, 2, .10, 1.78, 0))          # and where there is a stair and no breastwork
def pier(seed): L = [pillar(0, 0, LOW, 1.30, .52, seed)]; w = worn(-5, 1.3, .7, .5, seed); [w(q) for q in L]; return L + [facet_ball((0, 0, 1.72), .27, seed)]
def facet_ball(p, r_, seed): s = ashlar(V(*p), (r_ * .82, r_ * .82, r_ * .78), seed, LIME[1], 4, .62); return s
both('city_wardPier_1', lambda: pier(5051), .10, None); S.told('city_wardPier_1', lambda r: r.wall(-.2, 0, .2, 0, .5, LOW, 1.4))
# --- sheds against the ring's inner side. h under nought is within the ring
S.heights(10.0); IN_, EV, TOPZ, EVZ = -1.62, -5.9, 7.7, 3.75          # the wall's face, the eave, how high the roof meets the wall and how high the eave lies
bent = lambda bend: S.course(bend)
def yardside(W, h_): return lambda a, b, h: W(-np.asarray(a, float), b, h_ - np.asarray(h, float))          # seen from the yard: a runs to one's right
def shed(bend, seed, kind, pal=SILVER, trim=None):
    W = bent(bend); P = lambda u, z, h: W(np.array([u]), np.array([z]), np.array([h]))[0]; u0, u1 = -2.94, 2.94; n = {0: 3, 30: 2, -30: 4}[bend]; X = list(np.linspace(u0 + .12, u1 - .12, n + 1)); hp = EV + .55; L = []
    at, ln = slope_of(W, u0 - .05, u1 + .05, (EV, EVZ), (IN_ + .02, TOPZ)); mid = lambda b: float(np.linalg.norm(at(0., b, 0.) - at(1., b, 0.))); L.append(shakes(at, 0, ln, mid, seed, pal, w=.24, show=.36, moss=.5, long=1.5))
    N = V(0, 0, 1); m = 1 if not bend else 5; E = np.linspace(0, 1, m + 1); L.append(two(net(lambda a, b, h: at(np.asarray(a, float) / 6, b, h - np.where(np.asarray(b) < 0, .022, .05)), 0, 6, -.05, ln, 1.2 if bend else 9, c='#4c3e33')))
    ze = EVZ + (hp - EV) / (IN_ - EV) * (TOPZ - EVZ) - .38; Q = [u0] + X[1:-1] + [u1]
    L.append(bars([P(u, -1.4, hp) for u in X], [P(u, ze, hp) for u in X], .23, .23, (0, 1, 0), FRAME, seed + 1, 4, ch=.04)); L += [bar(P(a, ze + .06, hp), P(b, ze + .06, hp), .24, .22, N, FRAME, seed + 2 + i, 4) for i, (a, b) in enumerate(zip(Q[:-1], Q[1:]))]
    L += [bar(P(a, TOPZ - .30, IN_ - .12), P(b, TOPZ - .30, IN_ - .12), .20, .20, N, FRAME, seed + 6 + i, 3) for i, (a, b) in enumerate(zip(Q[:-1], Q[1:]))]
    if not far_():
        T = np.linspace(.04, .96, max(3, n * 3)); o_ = unit(at(.5, 1., 1.) - at(.5, 1., 0.)); L.append(bars([at(t, .06, -.13) for t in T], [at(t, ln - .08, -.13) for t in T], .12, .14, o_, FRAME, seed + 12, 2, grain=1)); L.append(bars([P(u, ze - .75, hp) for u in X for s in (1, -1) if u0 < u + s * .6 < u1], [P(u + s * .62, ze - .04, hp) for u in X for s in (1, -1) if u0 < u + s * .6 < u1], .13, .13, N, FRAME, seed + 13, 2, grain=0))
        for u in X[:1] + X[-1:] if kind != 'open' else X[1:-1]: L += [bar(P(u, ze - .1, hp), P(u, ze - .1, IN_), .17, .19, N, FRAME, seed + 14, 3), bar(P(u, ze - .1, (hp + IN_) / 2 + .4), P(u, 6.0, (hp + IN_) / 2 + .4), .14, .14, (1, 0, 0), FRAME, seed + 15, 2, grain=0)]
    L += [bar(at(t, -.10, .0), at(t, ln, .0), .25, .05, unit(at(t, 1., 0.) - at(1 - t, 1., 0.)), FRAME, seed + 16, 4) for t in (0., 1.)]          # the boards along its two ends
    Y = yardside(W, hp - .02); f_ = lambda a, b: [(-b_, -a_) for a_, b_ in zip(X[:-1], X[1:])][::-1][a:b]          # its bays, as seen from the yard
    def boards(i, z1, ops=(), z0=-1.2, pal_='hoard'):
        a, b = f_(i, i + 1)[0]; p, q = P(-a, 0, hp - .02)[:2], P(-b, 0, hp - .02)[:2]; g, l = seg(p, q); L.append(planks(g, 0, l, z0, flat_top(z1), list(ops), seed + 20 + i, pal_, w=.25)); return g, l
    ends = lambda s: seg(*[P(s * 2.90, 0, h)[:2] for h in ((hp, IN_ - .1) if s > 0 else (IN_ - .1, hp))])
    def side_(s, high=None, pal_='hoard'):
        g, l = ends(s); t = (lambda a: ze + .1 + (np.asarray(a, float) if s > 0 else l - np.asarray(a, float)) / l * (TOPZ - ze - .55)) if high is None else flat_top(high); L.append(two(planks(g, 0, l, -1.2, t, [], seed + 30 + s, pal_, w=.25)) if not far_() else planks(g, 0, l, -1.2, t, [], seed + 30 + s, pal_, double=True))
    if kind == 'store':          # boarded, with a door and a hatch over it: what the castle eats
        for i in range(n):
            a, b = f_(i, i + 1)[0]; l = float(np.linalg.norm(P(-a, 0, hp) - P(-b, 0, hp))); o = Op('door', l / 2, 1.25, -.1, 2.15) if i == n // 2 else Op('win', l / 2, .70, 1.5, 2.3, paint='red'); g, l = boards(i, ze, [o])
            if i == n // 2: L.append(doorleaf(g, o.u - .62, 1.24, -.05, 2.12, seed + 40, side=1)); L.append(bars([g(o.u + s * .70, -.1, .03) for s in (1, -1)] + [g(o.u - .82, 2.22, .03)], [g(o.u + s * .70, 2.2, .03) for s in (1, -1)] + [g(o.u + .82, 2.22, .03)], .17, .12, nrm(g), FRAME, seed + 41, 3))
            else: L.append(window_(g, o, seed + 42, 'frame', PAINT['red']))
            L.append(fringe(g, 0, l, ze - .02, seed + 43 + i, trim or (MADDER, BONE)))
        side_(1); side_(-1)
    elif kind == 'work':          # a bench behind half a wall, a row of pegs with what one works with
        for i in range(n):
            if i == (n - 1): continue
            g, l = boards(i, .92, z0=-1.2); L.append(bar(g(-.02, .97, -.02), g(l + .02, .97, -.02), .30, .07, N, PALE_, seed + 44 + i, 4))
        side_(1, 2.0, 'pale'); side_(-1)
        if not far_():
            I_ = yardside(W, IN_ - .02); L.append(bar(I_(-2.4, 1.75, .05), I_(2.4, 1.75, .05), .14, .05, N, PALE_, seed + 50, 3) if not bend else None); R = rs(seed)
            for k, u in enumerate(np.linspace(-2.1, 2.1, 7)): L += [bar(I_(u, 1.76, .10), I_(u, 1.0 - .3 * R.rand(), .10), .05, .04, nrm(I_), PALE_, seed + 51 + k, 2, grain=0), bar(I_(u - .13, 1.05, .10), I_(u + .13, 1.05 + .08 * (k % 3), .10), .10, .03, N, ['#5b5d60'] if k % 2 else FRAME, seed + 58 + k, 2, grain=0)]
    else:          # open: the carts stand here, and what must keep dry
        side_(1, 1.7, 'pale')
        if n > 2: g, l = boards(0, 1.0, z0=-1.2, pal_='pale')
    return [q for q in L if q is not None]
def shed_row(r, bend, kind):
    W = bent(bend); A = lambda u, h: S.arc_(bend, u, h); n = {0: 3, 30: 2, -30: 4}[bend]; X = list(np.linspace(-2.82, 2.82, n + 1)); hp = EV + .55
    for u in X: p = A(u, hp); r.wall(p[0] - .02, p[1], p[0] + .02, p[1], .13, -1.4, 3.8)
    for i, (a, b) in enumerate(zip(X[:-1], X[1:])):
        j = n - 1 - i
        if kind == 'store' or (kind == 'work' and j != n - 1) or (kind == 'open' and n > 2 and j == 0): r.wall(*A(a, hp), *A(b, hp), .07, -1.4, 3.8 if kind == 'store' else 1.0)
    for s in (1, -1):
        if kind != 'open' or s > 0: r.wall(*A(s * 2.9, hp), *A(s * 2.9, IN_ - .1), .07, -1.4, 4.4 if kind == 'store' or (kind == 'work' and s < 0) else 1.8)
for n, b, k, s, p in (('city_wardShed_1', 0, 'open', 5101, SILVER), ('city_wardShed_2', 0, 'store', 5113, RUST), ('city_wardShed_3', 0, 'work', 5119, SILVER), ('city_wardShedOut30_1', 30, 'open', 5131, SILVER), ('city_wardShedOut30_2', 30, 'store', 5147, RUST), ('city_wardShedIn30_1', -30, 'work', 5153, SILVER)):
    both(n, lambda: shed(b, s, k, p), .14, None); S.told(n, lambda r: shed_row(r, b, k))
# --- a stair of wood up to the walk, in two flights one before the other
SPAN_ = {0: (3.75, -2.75, 1.74), -30: (2.92, -2.05, 1.70)}; LAND, TOPW = 5.3, 10.0          # its head comes out before its own length of wall: the next one has a rail of its own
def woodstair(bend, seed):
    W = bent(bend); P = lambda u, z, h: W(np.array([u]), np.array([z]), np.array([h]))[0]; a0, a1, b1 = SPAN_[bend]; L = []; N = V(0, 0, 1); lanes = ((a0, a1, 0., LAND, -2.98, -4.12), (a1, b1, LAND, TOPW, -1.66, -2.80))
    for k, (u0, u1, z0, z1, h0, h1) in enumerate(lanes):
        n = int(round((z1 - z0) / .225)); T = np.linspace(u0, u1, n + 1); Z = np.linspace(z0, z1, n + 1); m = 1 if not bend else 4; J = np.linspace(0, n, m + 1); g = lambda j: (np.interp(j, range(n + 1), T), np.interp(j, range(n + 1), Z))
        L += [bar(P(g(p)[0], g(p)[1] - .16, h), P(g(q)[0], g(q)[1] - .16, h), .34, .10, N, FRAME, seed + k * 9 + i, 4) for h in (h0 + .04, h1 - .04) for i, (p, q) in enumerate(zip(J[:-1], J[1:]))]
        e = 1 if not far_() else 2; L.append(bars([P((T[i] + T[i + 1]) / 2, Z[i + 1] - .035, h0) for i in range(0, n, e)], [P((T[i] + T[i + 1]) / 2, Z[i + 1] - .035, h1) for i in range(0, n, e)], .30 * e, .06, N, BOARD, seed + 20 + k, 2, grain=1))
        side = h1 - .05; I = range(0, n + 1, max(1, n // 5)); L.append(bars([P(T[i], Z[i] - .1, side) for i in I], [P(T[i], Z[i] + .98, side) for i in I], .11, .11, (0, 1, 0), FRAME, seed + 24 + k, 3)); L += [bar(P(g(p)[0], g(p)[1] + y, side), P(g(q)[0], g(q)[1] + y, side), .12, .08, N, PALE_, seed + 28 + i, 3) for y in (.96, .50) for i, (p, q) in enumerate(zip(J[:-1], J[1:]))]
    lo, hi = a1 - 1.25, a1 + .02; F = lambda u0, u1, h0, h1, z, s: L.append(bars([P(u, z - .035, h0) for u in np.arange(u0 + .12, u1, .25)], [P(u, z - .035, h1) for u in np.arange(u0 + .12, u1, .25)], .24, .06, N, BOARD, seed + s, 3)); F(lo, hi, -1.62, -4.15, LAND, 40); F(b1 - .02, b1 + 1.2, -1.40, -2.85, TOPW, 41)
    legs = [(lo + .1, -4.1, LAND), (lo + .1, -1.75, LAND), (hi - .06, -4.1, LAND), (hi - .06, -2.89, LAND), (b1 + 1.1, -2.80, TOPW), (b1 - .02, -2.88, TOPW), ((a1 + b1) / 2, -2.88, (LAND + TOPW) / 2 - .2)]; L.append(bars([P(u, -1.5, h) for u, h, _ in legs], [P(u, z - .08, h) for u, h, z in legs], .22, .22, (0, 1, 0), FRAME, seed + 50, 4, ch=.03))
    L += [bar(P(lo + .1, LAND - .16, -4.1), P(lo + .1, LAND - .16, -1.7), .20, .16, N, FRAME, seed + 51, 3), bar(P(hi - .06, LAND - .16, -4.1), P(hi - .06, LAND - .16, -1.7), .20, .16, N, FRAME, seed + 52, 3), bar(P(b1 - .02, TOPW - .16, -2.86), P(b1 + 1.15, TOPW - .16, -2.86), .20, .16, N, FRAME, seed + 53, 3)]
    for y in (.96, .50): L += [bar(P(lo + .03, LAND + y, -4.1), P(hi, LAND + y, -4.1), .12, .08, N, PALE_, seed + 54, 3), bar(P(lo + .03, LAND + y, -4.1), P(lo + .03, LAND + y, -1.62), .12, .08, N, PALE_, seed + 55, 3), bar(P(b1 - .02, TOPW + y, -2.84), P(b1 + 1.17, TOPW + y, -2.84), .12, .08, N, PALE_, seed + 56, 3), bar(P(b1 + 1.17, TOPW + y, -2.84), P(b1 + 1.17, TOPW + y, -1.42), .12, .08, N, PALE_, seed + 57, 3)]
    L.append(bars([P(lo + .03, LAND, -1.66), P(lo + .03, LAND, -4.1), P(b1 + 1.17, TOPW, -2.84), P(b1 + 1.17, TOPW, -1.46)], [P(lo + .03, LAND + 1.0, -1.66), P(lo + .03, LAND + 1.0, -4.1), P(b1 + 1.17, TOPW + 1.0, -2.84), P(b1 + 1.17, TOPW + 1.0, -1.46)], .12, .12, (0, 1, 0), FRAME, seed + 58, 3))
    if not far_(): L.append(bars([P(hi - .06, .4, -4.1), P(b1 + 1.1, 5.6, -2.85)], [P(lo + .1, LAND - .3, -4.1), P(b1 - .02, TOPW - .3, -2.86)], .13, .13, N, FRAME, seed + 59, 3))
    return L
def woodstair_row(r, bend):
    A = lambda u, h: S.arc_(bend, u, h); a0, a1, b1 = SPAN_[bend]; m = 1 if not bend else 4
    for u0, u1, z0, z1, h0, h1 in ((a0 + .25, a1, -.2, LAND, -2.98, -4.12), (a1, b1, LAND, TOPW, -1.62, -2.84)):
        T, Z = np.linspace(u0, u1, m + 1), np.linspace(z0, z1, m + 1)
        for a, b, p, q in zip(T[:-1], T[1:], Z[:-1], Z[1:]): r.stand([A(a, h0), A(a, h1), A(b, h1), A(b, h0)], [p, p, q, q])
        T, Z = np.linspace(u0, u1, 9), np.linspace(z0, z1, 9)          # the handrail climbs with the steps: as one wall over the whole flight it held nobody but at the top
        for a, b, p, q in zip(T[:-1], T[1:], Z[:-1], Z[1:]): r.wall(*A(a, h1 - .05), *A(b, h1 - .05), .05, p - .1, q + .95)
    lo, hi = a1 - 1.25, a1 + .05; r.stand([A(lo, -1.6), A(hi, -1.6), A(hi, -4.15), A(lo, -4.15)], LAND); r.stand([A(b1 - .05, -1.30), A(b1 + 1.2, -1.30), A(b1 + 1.2, -2.85), A(b1 - .05, -2.85)], TOPW)
    r.wall(*A(lo, -4.1), *A(hi, -4.1), .05, LAND - .4, LAND + .95); r.wall(*A(lo, -4.1), *A(lo, -1.6), .05, LAND - .4, LAND + .95); r.wall(*A(b1, -2.84), *A(b1 + 1.2, -2.84), .05, TOPW - .4, TOPW + .95); r.wall(*A(b1 + 1.2, -2.84), *A(b1 + 1.2, -1.45), .05, TOPW - .4, TOPW + .95)
    for u, h in ((lo + .1, -4.1), (hi - .06, -4.1), (b1 + 1.1, -2.80)): p = A(u, h); r.wall(p[0] - .02, p[1], p[0] + .02, p[1], .11, -1.5, LAND - .1)
    r['foot_at'] = [rd(v) for v in A(a0 + .9, -3.55)]
for n, b, s in (('city_wardStairWood_1', 0, 5201), ('city_wardStairWoodIn30_1', -30, 5209)): both(n, lambda: woodstair(b, s), .12, None); S.told(n, lambda r: woodstair_row(r, b))
# --- what hangs from a cliff's edge: turf that leans out over it, and ivy down from it. Its nought is the edge, it hangs toward -y and down
def hanging(seed, wide, low, n):
    O_ = lambda a, b, h: np.stack(np.broadcast_arrays(np.asarray(a, float), -.25 - .16 * np.sqrt(np.maximum(-np.asarray(b, float), 0) + .05) - np.asarray(h, float), np.asarray(b, float)), -1); L = []; R = rs(seed)
    for i in range(3): u = (i - 1) * wide * .30 + R.uniform(-.3, .3); d = low * R.uniform(.5, 1.0); L.append(ivy(lambda a, b, h: O_(-np.asarray(a, float), .35 - np.asarray(b, float), h), u, 0., d, wide * .46, seed + i, int(n * d / low)))
    return [q for q in L if q is not None]
for n, w, d, k, s in (('city_cragGreen_1', 4.2, 3.4, 640, 5401), ('city_cragGreen_2', 3.0, 2.0, 420, 5411)): both(n, lambda: hanging(s, w, d, k), .12, None)
# --- what stands in a castle's yard: a rail with saddles on it, a rack of spears with shields, a butt of straw to shoot at
MAT = ('#8c3b2c', '#37566b', '#b98a3c'); LEATHER = ['#6d4a30', '#5f402a']; IRON_ = '#5d6066'
def saddle(x, z, seed, cloth):
    """a wooden saddle with its cloth over a rail that runs along x: a board on each side, a bow before and one behind, straps and stirrups hanging"""
    R = rs(seed); L = []; g = lambda a, k: V(x + a, 0, z) + k          # a: along the rail; b: over it from one side to the other
    over = lambda half, lift, low: (lambda a, b, h: np.stack(np.broadcast_arrays(x + np.asarray(a, float), (.10 + .16 * np.minimum(np.abs(b), 1)) * np.sign(b) * np.minimum(np.abs(np.asarray(b, float)) * 3, 1) + np.sign(b) * np.asarray(h, float) * .8, z + lift + np.asarray(h, float) * .5 - low * np.maximum(np.abs(np.asarray(b, float)) - .18, 0) ** 1.15), -1))
    q = net(over(.42, .09, .62), -.44, .44, -1, 1, .11, c=cloth); m = np.abs(np.abs(q.b) - .90) < .05; q.c[m] = hx('#e2d3ae'); L.append(two(q))
    L.append(two(net(over(.3, .125, .42), -.27, .27, -1, 1, .11, c=LEATHER[0])))
    for a, h in ((-.27, .19), (.27, .24)):
        for k in range(3): T = np.linspace(-1.72, 1.72, 11); L.append(tube(np.array([V(x + a + np.sign(a) * (.045 * max(math.cos(t), 0) + .006 * k), (.262 - .035 * k) * math.sin(t), z + .075 + (h - .05 * k) * math.cos(t)) for t in T]), [.032] * 11, 6, 11, hx(('#7d5533', '#6d482c', '#5f3e27')[k])))          # each bow a thick arched board
    for s in (1, -1): L.append(bar(V(x + .02, s * .27, z - .18), V(x + .02, s * .28, z - .62), .035, .014, (0, 1, 0), LEATHER, seed + s, 2, grain=0)); T = np.linspace(0, 6.283, 9); L.append(tube(np.array([V(x + .02 + .075 * math.sin(t), s * .285, z - .70 + .085 * math.cos(t)) for t in T]), [.012] * 9, 4, 9, hx(IRON_)))
    return L
def saddlerail(seed):
    H_ = 1.02; L = [bar(V(-1.55, 0, H_), V(1.55, 0, H_), .13, .13, (0, 0, 1), FRAME, seed, 4, ch=.03)]
    for s in (1, -1): L += [bar(V(s * 1.30, 0, -.35), V(s * 1.30, 0, H_ - .05), .13, .13, (0, 1, 0), FRAME, seed + 1 + s, 3), bar(V(s * 1.30, .48, -.1), V(s * 1.30, .04, .72), .08, .08, (1, 0, 0), FRAME, seed + 4 + s, 2), bar(V(s * 1.30, -.48, -.1), V(s * 1.30, -.04, .72), .08, .08, (1, 0, 0), FRAME, seed + 7 + s, 2)]
    L += saddle(-.68, H_ + .04, seed + 20, MAT[0]) + saddle(.46, H_ + .04, seed + 30, MAT[1])
    T = np.linspace(0, 6.283, 13); L += [tube(np.array([V(1.42 + .02 * math.sin(3 * t), -.08 - .02 * k, H_ - .30 + .30 * math.cos(t)) + V(.09 * math.sin(t), 0, 0) for t in T]), [.014] * 13, 4, 13, hx(LEATHER[k])) for k in (0, 1)]          # the bridles over its end
    return L
def spearrack(seed):
    """two posts with two rails, the lower with a foot board; spears in it, and shields leaning before them"""
    L = []; R = rs(seed)
    for s in (1, -1): L += [bar(V(s * 1.15, .22, -.35), V(s * 1.15, .30, 1.62), .12, .12, (0, 1, 0), FRAME, seed + s, 3), bar(V(s * 1.15, -.42, -.02), V(s * 1.15, .55, -.02), .13, .10, (0, 0, 1), FRAME, seed + 3 + s, 2)]
    L += [bar(V(-1.22, .22, 1.42), V(1.22, .22, 1.42), .10, .07, (0, 1, 0), FRAME, seed + 6, 4), bar(V(-1.22, .16, .62), V(1.22, .16, .62), .10, .07, (0, 1, 0), FRAME, seed + 7, 4), bar(V(-1.15, -.16, .04), V(1.15, -.16, .04), .26, .05, (0, 0, 1), PALE_, seed + 8, 4)]
    for i, x in enumerate(np.linspace(-.98, .98, 8)):
        if i == 5: continue
        h = R.uniform(2.05, 2.45); a, b = V(x + R.uniform(-.05, .05), -.17, .06), V(x + R.uniform(-.06, .06), .20, h); L.append(bar(a, b, .034, .034, (0, 1, 0), PALE_, seed + 20 + i, 3, grain=0)); u = unit(b - a); w = R.uniform(.035, .05)
        L.append(bar(b - u * .10, b + u * .04, .05, .05, (0, 1, 0), IRON_, seed + 30 + i, 2, grain=0)); P = np.array([b + u * .03 + V(-w, 0, 0) * 0, b + u * .12 + V(-w, 0, 0), b + u * .36, b + u * .12 + V(w, 0, 0), b + u * .15 + V(0, -.016, 0), b + u * .15 + V(0, .016, 0)])
        f = np.array([(0, 4, 1), (1, 4, 2), (2, 4, 3), (3, 4, 0), (0, 1, 5), (1, 2, 5), (2, 3, 5), (3, 0, 5)]); q = Skin(P[f].reshape(-1, 3), np.arange(24).reshape(-1, 3)); q.n = np.repeat(np.cross(P[f[:, 1]] - P[f[:, 0]], P[f[:, 2]] - P[f[:, 0]]), 3, 0); q.n = q.n / (np.linalg.norm(q.n, axis=1)[:, None] + 1e-9); q.c = np.repeat(hx('#8f949b')[None], 24, 0); L.append(two(q))
    face = lambda a, b, h: np.stack(np.broadcast_arrays(np.asarray(a, float), -.36 + .34 * np.asarray(b, float) - np.asarray(h, float), np.asarray(b, float)), -1)
    for i, (x, z) in enumerate(((-.62, .46), (.52, .47))): L += shield(face, x, z, .44, *DEVICES[(i * 2 + seed) % 6], seed + 50 + i, i)
    return L
def butt(seed):
    """straw wound to a thick disc and set on three legs, its middle painted, two arrows in it"""
    L = []; c, n, u = V(0, 0, 1.06), unit([0, -1, .22]), V(1, 0, 0); v = np.cross(u, n) * -1; v = v if v[2] > 0 else -v
    disc = lambda a, b, h: c + (np.cos(np.asarray(a, float))[..., None] * u + np.sin(np.asarray(a, float))[..., None] * v) * np.asarray(b, float)[..., None] + n * (.13 + .016 * np.cos(np.asarray(b, float) * 6.283 / .075) + np.asarray(h, float))[..., None]
    A = lambda a, b, h: disc(*np.broadcast_arrays(np.asarray(a, float), np.asarray(b, float), np.asarray(h, float)))
    q = net(A, 0, 6.2832, .012, .62, .037 if not far_() else .31); r = q.b; t = noise(q.a * 9, r * 30, 0 * r + seed); q.c = (hx('#c9a85c')[None] * (.80 + .36 * t)[:, None]); m = np.abs(r - .30) < .045; q.c[m] = hx('#9b3d2c') * .95; q.c[r < .10] = hx('#9b3d2c'); L.append(two(q))
    e = net(lambda a, b, h: c + (np.cos(np.asarray(a, float))[..., None] * u + np.sin(np.asarray(a, float))[..., None] * v) * .62 + n * np.asarray(b, float)[..., None], 0, 6.2832, -.13, .13, .13 if not far_() else .4); e.c = hx('#b3944f')[None] * (.8 + .3 * noise(e.a * 14, e.b * 20, 0 * e.a))[:, None]; L.append(two(e))
    k = net(A, 0, 6.2832, .012, .62, .31); k.p = k.p - n * .27; k.c = np.repeat(hx('#a5884a')[None], len(k.p), 0); L.append(two(k))
    for s in (1, -1): L.append(bar(V(s * .62, -.32, -.2), V(s * .18, .16, 1.75), .075, .075, (0, 1, 0), FRAME, seed + s, 3))
    L += [bar(V(0, 1.05, -.2), V(0, .12, 1.72), .075, .075, (1, 0, 0), FRAME, seed + 3, 3), bar(V(-.60, -.26, .45), V(.60, -.26, .45), .07, .07, (0, 0, 1), FRAME, seed + 4, 3)]
    for i, (x, z, d) in enumerate(((.13, .10, .05), (-.24, -.18, -.08))): a = c + u * x + v * z + n * .06; b = a + unit(n + u * d) * .66; L += [bar(a, b, .012, .012, (0, 0, 1), PALE_, seed + 8 + i, 2, grain=0), bar(b - (b - a) * .22, b - (b - a) * .02, .055, .006, (0, 0, 1), '#d8d2c4', seed + 10 + i, 2, grain=0)]
    return L
both('city_saddleRail_1', lambda: saddlerail(5501), .10, None); S.told('city_saddleRail_1', lambda r: r.wall(-1.4, 0, 1.4, 0, .30, -.4, 1.35))
both('city_spearRack_1', lambda: spearrack(5511), .10, None); S.told('city_spearRack_1', lambda r: r.wall(-1.1, .05, 1.1, .05, .34, -.4, 1.7))
both('city_butt_1', lambda: butt(5521), .10, None); S.told('city_butt_1', lambda r: r.wall(-.40, .1, .40, .1, .34, -.3, 1.7))
# --- a sod that leans out over a cliff's edge: from below a line of green
def sod(seed, long):
    """A ragged strip of turf along the edge of the rock: low and broad, its outline torn, thin at both ends, its grass hanging over."""
    R = rs(seed)
    def f(a, b, h):
        a, b, h = (np.asarray(v, float) for v in np.broadcast_arrays(a, b, h)); e = 1 - .82 * (np.abs(a) / (long / 2)) ** 3; k = 1 + 1.1 * (noise(a * 1.1 + seed, 0 * a) - .5) + .7 * (noise(a * 3.7 + seed, 0 * a + 3) - .5)
        return np.stack([a, -.44 * np.sin(b) * k * e - h * np.sin(b) + .10, -.13 + .15 * np.cos(b) * (.6 + .4 * e) + .07 * (noise(a * 2.3 + seed, b * 1.6) - .5) + h * np.cos(b) - .08 * (np.abs(a) / (long / 2)) ** 4], -1)
    q = net(f, -long / 2, long / 2, .0, 2.7, .30 if not far_() else .9); q.c = np.array([hx('#75883f'), hx('#87964a'), hx('#979c58')])[R.randint(3, size=len(q.p))] * (.80 + .42 * noise(q.p[:, 0] * 2.2, q.p[:, 2] * 5, q.p[:, 1] * 5))[:, None]; q.c[q.p[:, 2] < -.06] *= .74; L = [two(q)]
    n = int(long * (120 if not far_() else 30)); a, b = R.uniform(-long / 2, long / 2, n), R.uniform(.0, 2.2, n); P = f(a, b, a * 0); N = f(a, b, a * 0 + 1) - P; up = np.stack([R.normal(0, .35, n), 0 * a, 0 * a + .8], -1); d = N + up; d /= np.linalg.norm(d, axis=1)[:, None]; l = R.uniform(.16, .44, n) * (1 if not far_() else 1.05); s = np.stack([np.ones(n), R.normal(0, .3, n), 0 * a], -1) * ((.022 if not far_() else .055) * R.uniform(.7, 1.3, n))[:, None]
    T = np.stack([P - s, P + s, P + d * l[:, None] + np.array([0, -.10, -.10]) * l[:, None]], 1); g = Skin(T.reshape(-1, 3), np.arange(3 * n).reshape(-1, 3)); m = N * .6 + np.array([0, -.2, .7]); m /= np.linalg.norm(m, axis=1)[:, None]; g.n = np.repeat(m, 3, 0); c = np.array([hx('#6f8a3a'), hx('#86a046'), hx('#98a955'), hx('#a9a35c')])[R.randint(4, size=n)] * R.uniform(.8, 1.12, n)[:, None]; g.c = np.repeat(c, 3, 0) * np.tile([.72, .72, 1.12], n)[:, None]; L.append(two(g)); return L
for n, l, s in (('city_cragSod_1', 5.0, 5601), ('city_cragSod_2', 3.2, 5611)): both(n, lambda: sod(s, l), .12, None)
# --- a rail along the inner edge of a castle's walk: posts bolted to the wall's inner face, two poles through them; its nought is the walk
def walkrail(bend, seed, b_=2.98, up=None):
    """up: 1 where the walk climbs a step to the right, -1 to the left (city_castleWallStepR and L): the poles go with it."""
    W = bent(bend); R = rs(seed); P = lambda u, z, h: W(np.array([u]), np.array([z]), np.array([h]))[0]; n = max(1, round({0: 4, 30: 3, -30: 5}[bend] * (b_ + 2.98) / 5.96)); X = np.linspace(-2.78, b_ - .2, n + 1); k = {0: 1, 30: 2, -30: 2}[bend]; N = lambda u: P(u, 0, 1.) - P(u, 0, 0.); L = []
    H = lambda u: 1.5 * min(1., max(0., (up * u + 1.7) / 1.7)) if up else 0.
    if up: X = np.array(sorted([-2.78, -1.7 * up, 0., 2.78, 1.4 * up]))
    for i, u in enumerate(X): L.append(bar(P(u, H(u) - .62, -1.60), P(u, H(u) + 1.10 + R.uniform(-.03, .05), -1.63 + R.uniform(-.02, .02)), .115, .115, N(u), SILVER, seed + i, 3 if not far_() else 1, ch=.02))
    for z, t in ((1.0, .085), (.52, .07)):
        E = np.linspace(-2.98, b_, n * k + 1) if not up else np.array(sorted([-2.98, -1.7 * up, 0., 1.4 * up, 2.98]))
        for i, (a, b) in enumerate(zip(E[:-1], E[1:])): L.append(bar(P(a, H(a) + z + .012 * math.sin(i * 2.1 + seed), -1.55), P(b, H(b) + z + .012 * math.sin(i * 2.1 + 2.1 + seed), -1.55), t, t, N((a + b) / 2), SILVER, seed + 20 + i, 2 if not far_() else 1, ch=.022, grain=1))
    return L
for n, b, k in (('city_walkRail_1', 0, 5701), ('city_walkRail_2', 0, 5711), ('city_walkRailOut30_1', 30, 5721), ('city_walkRailIn30_1', -30, 5731)): both(n, lambda: walkrail(b, k), .10, None)
for n, b, k, b_ in (('city_walkRailUp_1', 0, 5741, 1.68), ('city_walkRailUpIn30_1', -30, 5751, 1.64)): both(n, lambda: walkrail(b, k, b_), .10, None)          # beside a stair's head
for n, s, k in (('city_walkRailStepR_1', 1, 5761), ('city_walkRailStepL_1', -1, 5771)): both(n, lambda: walkrail(0, k, up=s), .10, None)
def railend(seed):
    """The bit of walk between a gate's side door and the next length: its nought in the middle, 1.7 m."""
    R = rs(seed); L = [bar(V(u, 1.60, -.62), V(u, 1.62, 1.08 + R.uniform(-.03, .04)), .115, .115, V(1, 0, 0), SILVER, seed + i, 3 if not far_() else 1, ch=.02) for i, u in enumerate((-.62, .62))]
    return L + [bar(V(-.86, 1.55, z), V(.86, 1.55, z + .01), t, t, V(0, 0, 1), SILVER, seed + 20 + i, 2 if not far_() else 1, ch=.022, grain=1) for i, (z, t) in enumerate(((1.0, .085), (.52, .07)))]
both('city_walkRailEnd_1', lambda: railend(5781), .10, None)
O.save()

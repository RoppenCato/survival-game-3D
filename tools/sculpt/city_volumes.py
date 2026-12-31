"""What the town's houses are given beside their four walls (Floyd, 2026-12-31): dormers and cross gables, closed bays on beams, hoods over doors, small roofs over shops, galleries, stairs outside. Each comes in two halves where it has a roof of the house's own covering:
walls into `extra`, what stands on the roof into `onroof`. A wall's face is at y = 0 and looks to the street; `laid_` puts it where it belongs. Nothing of the Tudors: no black frames on white, no rows of small crosses."""
from city_house import *
def dormer(half, eave, rise, s, y, w=2.0, up=1.25, r=1.15, back=.45, seed=0, wall='plank', plank='brown', wash='cream', wood='brown', paint='red', win=(.62, .74), board='red', shade=None, hatch=False, kick=.30):
    """a small gable on a roof whose ridge runs along y, on its side s at y, its face `back` metres in from the wall. Gives cover -> list"""
    cot = half / rise; zE = eave + back / cot + up; z0 = eave + back / cot - .35; Y = lambda z: (np.asarray(z, float) - eave) * cot - back; tk = {'thatch': .36, 'turf': .22}
    def f(cov):
        near = not far_(); cov_ = 'shake' if cov == 'thatch' and w < 1.5 else cov; L = []; at = PL_(0.); o = [Op('win', 0, win[0], z0 + .62 + tk.get(cov, .08), z0 + .62 + tk.get(cov, .08) + win[1], shut=2 if win[0] > .5 else 0, paint=paint)]; top = tent(w / 2, zE, r); face = (lambda F, u0, u1, ops, tp, sd: planks(F, u0, u1, z0, tp, ops, sd, plank, batten=True, w=.24)) if wall == 'plank' else (lambda F, u0, u1, ops, tp, sd: panel(F, u0, u1, z0, zE + r if ops else zE, ops, tp, 0, wash=wash, seed=sd, foul=0))
        L.append(face(at, -w / 2, w / 2, o, top, seed + 1)); L += [q for q in (window_(at, o[0], seed + 2, wood, PAINT[paint] if paint else None, False),) if q is not None]; yb = float(Y(zE)) + .1
        for sg in (1, -1): L.append(face(SD_(sg * w / 2, sg), *((0., yb) if sg > 0 else (-yb, 0.)), [], flat_top(zE), seed + 5 + sg))
        c = TIMB[wood]; L.append(bars([(sg * (w / 2 - .02), .02, z0) for sg in (1, -1)], [(sg * (w / 2 - .02), .02, zE) for sg in (1, -1)], .15, .15, (0, -1, 0), c, seed + 8, 3, grain=1)); L.append(bar((-w / 2 - .05, .0, zE), (w / 2 + .05, .0, zE), .15, .19, (0, -1, 0), c, seed + 9, 3)); S_ = math.hypot(w / 2, r); K_ = r / S_
        L += roofed(w / 2, -.34, yb + 1, zE, r, seed + 10, cov_, .24, wood, shade=shade, horns=False, kick=kick, board=board, w0=0., ends=lambda q: (np.full(np.shape(q), -.34), Y(zE + np.asarray(q, float) * K_) + .10), moss=.15)
        if near: L.append(bars([(x, .1, z) for x, z in ((-w / 2 + .05, zE - .10), (w / 2 - .05, zE - .10), (0, zE + r - .20))], [(x, -.27, z) for x, z in ((-w / 2 + .05, zE - .10), (w / 2 - .05, zE - .10), (0, zE + r - .20))], .12, .14, Z_, c, seed + 12, 1, grain=0, end='#9c7854'))
        return laid_(L, s * (half - back), y, 90 * s)
    return f
def hood(w, d, z, r, seed, cover='shake', wood='brown', board='red', shade=None, up=.62):
    """a gabled roof over a door, borne by two knees; nothing stands on the ground"""
    c = TIMB[wood]; h = w / 2; L = [bars([(s * h, .05, z - .07) for s in (1, -1)], [(s * h, -d + .10, z - .07) for s in (1, -1)], .13, .15, Z_, c, seed, 2, end='#9c7854'), bar((-h - .10, -d + .26, z - .20), (h + .10, -d + .26, z - .20), .13, .15, Z_, c, seed + 1, 3, end='#9c7854'), bars([(s * h, -.02, z - up - .35) for s in (1, -1)], [(s * h, -.02, z) for s in (1, -1)], .15, .12, (0, -1, 0), c, seed + 2, 2)]
    L += [knee(s * h, 0, z - .14, d - .30, up, c, seed + 3 + s, .12, .11, .10) for s in (1, -1)]; L += roofed(h + .02, -d, .06, z, r, seed + 5, cover, .26, wood, shade=shade, horns=False, kick=.35, board=board, w0=-d + .26, w1=.06, back=False, moss=.3)
    if not far_(): L.append(swept(PL_(-d + .27), arc_((-h + .1, z + .02), (0, z + r * .62), -.10), .11, 0, .07, c, seed + 8)); L.append(swept(PL_(-d + .27), arc_((h - .1, z + .02), (0, z + r * .62), .10), .11, 0, .07, c, seed + 9))
    return L
def bay(w, d, z0, z1, seed, wall='plank', plank='red', wash='cream', wood='brown', paint='blue', win=(.62, .85), n=1, drop=.55, shade=None, roof_='shake', sides=True, bowed=.10):
    """a closed bay on the ends of beams, a small roof of its own over it"""
    c = TIMB[wood]; F = PL_(-d); o = [Op('win', (i - (n - 1) / 2) * w / n, win[0], z0 + .82, z0 + .82 + win[1], shut=0 if n > 1 or w < 1.6 else 2, paint=paint) for i in range(n)]; L = []; near = not far_()
    face = (lambda at, u0, u1, ops, sd: planks(at, u0, u1, z0, flat_top(z1), ops, sd, plank, batten=True, w=.22)) if wall == 'plank' else (lambda at, u0, u1, ops, sd: panel(at, u0, u1, z0, z1, ops, flat_top(z1), 0, wash=wash, seed=sd, foul=0))
    L.append(face(F, -w / 2, w / 2, o, seed + 1)); L += [window_(F, q, seed + 2 + i, wood, PAINT[paint] if paint else None, False) for i, q in enumerate(o)]
    for sg in (1, -1):
        s_ = [Op('win', sg * -d / 2, .30, z0 + .92, z0 + 1.55, shut=0)] if sides and d > .55 else []; at = SD_(sg * w / 2, sg); L.append(face(at, *((-d, .0) if sg > 0 else (0., d)), s_, seed + 5 + sg)); L += [window_(at, q, seed + 7 + sg, wood, None, False) for q in s_]
    X = [(sg * (w / 2 - .03), -d + .03) for sg in (1, -1)]; L.append(bars([(x, y, z0 - .05) for x, y in X], [(x, y, z1 + .05) for x, y in X], .15, .15, (0, -1, 0), c, seed + 10, 3, grain=2)); zz = [z0 + .06, z0 + .70, z1 - .04]
    L.append(bars([(-w / 2 - .05, -d - .02, z) for z in zz], [(w / 2 + .05, -d - .02, z) for z in zz], [.20, .11, .16], [.14, .09, .12], (0, -1, 0), c, seed + 11, 4, grain=2)); L.append(bars([(sg * (w / 2 + .02), .02, z) for z in zz for sg in (1, -1)], [(sg * (w / 2 + .02), -d - .02, z) for z in zz for sg in (1, -1)], [.20, .20, .11, .11, .16, .16], .12, (1, 0, 0), c, seed + 12, 2, grain=1))
    k = max(2, int(round(w / .62)) + 1); L.append(beamends(np.linspace(-w / 2 + .10, w / 2 - .10, k), -d - .10, .2, z0 - .14, c, seed + 13)); L += [knee(sg * (w / 2 - .12), 0, z0 - .23, d - .02, .55 + d * .45, c, seed + 14 + sg, .14, .13, .10) for sg in (1, -1)]; P = np.stack([PL_(0.)(np.array([-w / 2, w / 2]), np.full(2, z0 - .02), np.full(2, h)) for h in (0., d)]); L.append(strip(P, np.tile(-Z_, (2, 1)), np.tile(hx('#5a4636'), (2, 2, 1)), seed))
    if near: x = np.linspace(-w / 2 + .1, w / 2 - .1, int(w * 9)); L += [ribbon(np.stack([x, x * 0 - d - .094, z0 + .06 + sg * .045 * np.sin(x * 11)], 1), .024, np.full(len(x), .006), CARVED['tar'], (0, -1, 0)) for sg in (1, -1)]
    pal = ROOFS['shake' if roof_ != 'tile' else 'tile'].get(shade) or ROOFS['shake']['brown']; L += [q for q in pentroof(-w / 2 - .16, w / 2 + .16, z1 + drop, d + .28, drop, seed + 20, ROOFS['shake']['brown'], c, hold='') if q is not None]; h = 0; return L + cheeks(w, d, z1, drop, seed, wood)
def cheeks(w, d, z, drop, seed, wood):
    """the three-cornered boards at both ends of a small roof"""
    L = []
    for sg in (1, -1): P = np.array([(sg * (w / 2), -d, z), (sg * (w / 2), 0, z), (sg * (w / 2), 0, z + drop - .06)]); s = Skin(P, [(0, 1, 2)]); s.n = np.tile(V(sg, 0, 0), (3, 1)); s.c = np.tile(hx(TIMB[wood][0]), (3, 1)); v = np.cross(P[1] - P[0], P[2] - P[0]); s.f = s.f[:, ::-1] if v[0] * sg < 0 else s.f; L.append(s)
    return L
def gallery(w, d, z, seed, wood='brown', top=None, plank='brown', gap=1.25, rail=.98, drop=None):
    """a walk of boards on beams before a wall, its breast of sawn boards; top: how high its posts go to bear an eave"""
    c = TIMB[wood]; F = PL_(-d + .06); near = not far_(); n = max(1, int(round(w / gap))); X = np.linspace(-w / 2 + .07, w / 2 - .07, n + 1); L = [beamends(X, -d - .12, .2, z - .16, c, seed), bars([(-w / 2, y, z - .04) for y in np.arange(-d + .12, .05, .24)], [(w / 2, y, z - .04) for y in np.arange(-d + .12, .05, .24)], .23, .05, Z_, OAKG, seed + 1, 4, grain=1)]; L += [knee(x, 0, z - .25, d - .04, drop or .55 + d * .4, c, seed + 2 + i, .15, .13, .10) for i, x in enumerate((X[0], X[-1]) if n < 4 else (X[0], X[n // 2], X[-1]))]
    zt = top or z + rail + .06; L.append(bars([F(x, z - .06, 0.) for x in X], [F(x, zt, 0.) for x in X], .13, .13, (0, -1, 0), c, seed + 5, 4, grain=2)); m = max(2, int(w / .19)); e = np.linspace(-w / 2 + .12, w / 2 - .12, m + 1); u = (e[1:] + e[:-1]) / 2
    if near: L.append(bars([F(x, z + .08, -.02) for x in u], [F(x, z + rail - .10, -.02) for x in u], (e[1] - e[0]) * .86, .032, (0, -1, 0), TIMB[plank], seed + 6, 2, grain=2)); L += [dark(F, x + (e[1] - e[0]) / 2 - .03, x + (e[1] - e[0]) / 2 + .03, z + .36, z + .60, .001) for x in u[:-1:2]]
    else: L.append(panel(F, -w / 2, w / 2, z + .06, z + rail - .08, [], flat_top(z + rail), -.01, wash='mud', seed=seed)); L[-1].c = np.tile(hx(TIMB[plank][0]), (len(L[-1].p), 1))
    L.append(bars([F(-w / 2, q, .02) for q in (z + rail, z + .10)], [F(w / 2, q, .02) for q in (z + rail, z + .10)], [.13, .11], .13, (0, -1, 0), c, seed + 7, 5, grain=2)); L.append(bars([(sg * (w / 2 - .06), .0, q) for sg in (1, -1) for q in (z + rail, z + .5)], [(sg * (w / 2 - .06), -d + .06, q) for sg in (1, -1) for q in (z + rail, z + .5)], .11, .07, (1, 0, 0), c, seed + 8, 2, grain=1))
    if top: L += [k_ for i, x in enumerate(X) for k_ in ([swept(F, arc_((x + .05, zt - .50), (x + .44, zt - .02), -.08), .10, -.04, .04, c, seed + 20 + i)] if i < n else []) + ([swept(F, arc_((x - .05, zt - .50), (x - .44, zt - .02), .08), .10, -.04, .04, c, seed + 40 + i)] if i else [])]; L.append(bar(F(-w / 2 - .1, zt + .04, 0.), F(w / 2 + .1, zt + .04, 0.), .17, .17, (0, -1, 0), c, seed + 9, 6))
    return L

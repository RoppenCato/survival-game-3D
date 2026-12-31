"""blender -b --factory-startup -P tools/sculpt/city_keeps.py -- <work>/city_keeps [names] : the keep that rules a castle by its form (Lloyd, for Angus, GD, 2026-12-31; docs/reference-builds.md (e): Orford, 1165).
A drum of twelve sides, 18.8 m across, its walk at 28 m under an open sky; three square turrets five metres higher; a porch tower of its own over the stair to the door on the first floor. Limed a warm cream, worn to the
bare stone at the foot, at the corners and under the spouts. The front toward -y. Nought is the ground at its foot. The old eight-sided keep under its roof (city_keep_1, city_castle.py) stays for lesser castles."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import city
from city_timber import *
S.heights(10.0); DEEP = S.DEEP
CREAM = ['#efe5cc', '#eae0c5', '#f3ead4', '#e6dabd', '#ede2c8']; BARE = ['#b8ac94', '#ada188', '#c0b49b', '#a79c86']
def limed(at, u0, u1, z0, z1, seed, holes=(), foot_=2.6, wear=.76, **kw):
    """a face of stone under old limewash: the stones show faintly through it, and bare where the weather gets at it"""
    m = city.MORTAR; city.MORTAR = '#ddd2b6'; q = {**dict(big=1.6, proud=(.008, .030), tilt=.05, bevel=.08, dirt=.92, fine=True, round_=.2, tone=(.96, 1.04), nick=.25, warp=.06), **kw}
    try: return mason(at, u0, u1, z0, z1, seed, holes, pal=CREAM, pals=[(BARE, lambda a, b: (b < foot_ + 2.2 * (noise(a * .8 + seed, b * .5) - .4)) | (noise(a * .55 + seed * .37, b * .42) > wear))], weather=worn(0, z1, .55, .30, seed, .16), **q)
    finally: city.MORTAR = m
# --- the drum
N12, AP, TH, KF = 12, 9.4, 3.0, [0, 4.5, 11.4, 17.0, 22.5, 28.0]; T12 = math.tan(math.pi / N12); AI = AP - TH; TOP_ = KF[-1]; TURRETS = {2: 34.8, 6: 33.6, 10: 32.6}; HX, HY, RC = 2.9, 2.3, 10.4          # the turrets: which side each stands on and how high, their half breadth and depth, how far out their middle lies
spread = lambda z: .016 * (TOP_ - np.minimum(z, TOP_)) + 1.05 * ss(3.4, -.8, z) ** 1.2
def way12(i): q = i * 2 * math.pi / N12; return V(math.sin(q), -math.cos(q), 0), V(math.cos(q), math.sin(q), 0)
def side(i, sp=True):
    N, U = way12(i)
    def at(a, b, h): a, b, h = np.broadcast_arrays(np.asarray(a, float), np.asarray(b, float), np.asarray(h, float)); d = AP + (spread(b) if sp else 0); return N * (d + h)[..., None] + U * (a * d / AP)[..., None] + V(0, 0, 1) * b[..., None]
    return at
def within(i): N, U = way12(i); return lambda a, b, h: N * (AI - np.asarray(np.broadcast_arrays(a, b, h)[2], float))[..., None] - U * np.asarray(np.broadcast_arrays(a, b, h)[0], float)[..., None] + V(0, 0, 1) * np.asarray(np.broadcast_arrays(a, b, h)[1], float)[..., None]
def wide12(r_, slack=0.0):
    """half how broad the round of twelve is at y"""
    def f(y):
        o = 99.
        for i in range(1, N12 // 2): q = i * 2 * math.pi / N12; o = min(o, (r_ - y * -math.cos(q)) / math.sin(q))
        return max(.05, o + slack) if abs(y) < r_ else .05
    return f
KD = {0: [Hole(0, 1.5, 4.5, 6.4)], 3: [Hole(0, 1.4, 0, 1.75)]}          # doors: from the porch into the hall, into the store at the side
def lit(i):
    """a side's windows: they grow with the height; a pair of lights where one lives, under one hood"""
    if i in TURRETS: return []
    o = [] if i == 0 else [Hole(0, .80, 6.9, 8.7)]; o += [Hole(s * .56, .78, 13.0, 14.7) for s in (1, -1)]; o += [Hole(s * .56, .78, 18.5, 20.1) for s in (1, -1)] if i % 2 else [Hole(0, .85, 18.6, 20.1)]; return o + ([Hole(0, .60, 23.9, 25.0)] if i else [])
PY, PX, PZ = 13.9, 3.3, 9.6          # the porch tower: its front, its half breadth, how high its stone goes
def keep_(seed):
    sd, si = AP * T12, AI * T12; L = []
    for i in range(N12):
        at, inn = side(i), within(i); W_ = lit(i); H = KD.get(i, []) + W_; t = i in TURRETS
        if not t or not far_(): L.append(limed(at, -sd, sd, DEEP if not t else 3, TOP_ - .24, seed + i * 11, H, keep=lambda a, b: (np.abs(a) < sd - .30) | (b < 0)))
        if not t:
            L.append(quoins(at, sd, 0, TOP_ - .5, seed + 60 + i, .56, out=.045)); L += [stringcourse(at, sd, z, seed + 80 + i) for z in (4.15, 11.1, 16.7, 22.2)]
            for k in range(0, len(W_)):          # a hood over each pair, one ring over each lone light
                o = W_[k]
                if o.r > .385 and o.r < .395 and o.u > 0: L.append(arch(at, Hole(0, 2.05, o.z0, o.zs + .12), seed + 90 + i, .24, out_=(.10, .14), jambs=False, key=False)); L.append(cuboids(at, [(-1.25, 1.25, o.z0 - .22, o.z0 - .02, .15)], seed + 91, LIME, .05))
                elif o.r > .395 or o.r < .385: L.append(cuboids(at, [(-o.r - .3, o.r + .3, o.z0 - .20, o.z0 - .02, .13)], seed + 92, LIME, .05))
            if i in (1, 4, 8, 11): L.append(slit(at, 0, 1.6, seed=seed + i))
            if i % 2: L.append(cuboids(at, [(1.55, 1.83, TOP_ - .62, TOP_ - .36, .62)], seed + 93, LIME, .05)); L.append(dark(at, 1.60, 1.78, TOP_ - .56, TOP_ - .43, .64))
        for o in H: L += [arch(at, o, seed + 120 + i, .22 if o.r < .5 else .42, out_=(.05, .09)), tunnel(at, o, 0, TH + .2 if o.r > .5 else 1.1, seed + 130 + i, big=1.7, nick=0, plain=True) if not far_() else dark(at, o.u - o.r, o.u + o.r, o.z0, o.top - .06, .012, '#2b2622')]
        if far_(): continue
        L += [block(at, o.u - o.r - .04, o.u + o.r + .04, -TH - .3, .10, o.z0 - .16, o.z0 + (.0 if o.z0 < .1 else .015), seed + 160 + i, 'ftb', pal=FLAG, warp=0, big=1.6) for o in KD.get(i, [])]
        G = [Hole(-o.u, o.r * 2, o.z0, o.zs) for o in KD.get(i, [])]; L.append(mason(inn, -si, si, -.1, TOP_ - .1, seed + 200 + i, G, big=2.6, warp=0, nick=0, proud=(.01, .03), light=1.02, step=1.4))
        for o in W_: g = Hole(-o.u, o.r * 2 + .1, o.z0 + .1, o.zs); L += [arched(inn, g, .045, '#cfe0e6'), arch(inn, g, seed + 220 + i, .24, out_=(.06, .09))] + [bar(inn(g.u, g.z0, .06), inn(g.u, g.top, .06), .035, .035, way12(i)[0], [IR], seed, 2, grain=0)]          # from within: the light through the pane of horn, a bar before it
    for i in range(N12):
        if i in TURRETS: continue
        W = lambda u, z, h, at=side(i, False): at(u, z, h - S.HALF); m = [(-sd - .06, -sd + .92), (-.72, .72), (sd - .92, sd + .06)]; L += S.crown(W, seed + 300 + i * 9, -sd - .06, sd + .06, merl=m, wk=TOP_, kerb=False, walk=False)
    FF = S.flights(AI, KF); wide = wide12(AI, -.02)
    for i, z in enumerate(KF):
        if far_(): continue
        if i: a, b, y, wd, h = FF[i]; L += S.flight(a, b, y, KF[i - 1] + .02, z, 1.1, seed + i * 9); L += S.disc(AI + .03, z, seed + 400 + i, (h[0], h[1], h[2] - .1, h[3] + .1), wide=lambda y: wide(y) + .05)
        else: L.append(mason(UP_(.0), -AI, AI, -AI, AI, seed + 410, keep=lambda x, y: np.abs(x) < np.vectorize(wide)(y), pal=FLAG, big=1.9, warp=0, proud=(.004, .02), tilt=.02, back=False, plain=True))
    if far_(): k = np.arange(12) / 12 * 6.2832 + math.pi / 12; q = Skin(np.stack([np.sin(k) * AP, -np.cos(k) * AP, k * 0 + TOP_ - .04], 1), [(0, j, j + 1) for j in range(1, 11)]); q.n = np.tile(Z_, (12, 1)); q.c = np.tile(hx(OAKG[1]), (12, 1)); L.append(q)
    for i in range(N12):          # flags on the wall's own breadth, between the boards and the breastwork
        N, U = way12(i); f = lambda a, b, h, N=N, U=-U: N * (AI + np.asarray(np.broadcast_arrays(a, b, h)[1], float))[..., None] + U * (np.asarray(np.broadcast_arrays(a, b, h)[0], float) * (1 + np.asarray(np.broadcast_arrays(a, b, h)[1], float) / AI))[..., None] + V(0, 0, 1) * (TOP_ - .035 + np.asarray(np.broadcast_arrays(a, b, h)[2], float))[..., None]; L.append(mason(f, -si, si, -.05, TH - .7, seed + 450 + i, pal=FLAG, big=1.7, warp=0, proud=(.012, .03), tilt=.02, nick=0)) if not far_() else None
    # --- the turrets
    for i, tz in TURRETS.items():
        q = i * 2 * math.pi / N12; T = []; w4 = {0: [Hole(0, .62, 7.4, 8.7), Hole(0, .62, 13.4, 14.8), Hole(-.5, .55, 19.0, 20.3), Hole(.5, .55, 19.0, 20.3), Hole(0, .62, 24.4, 25.7), Hole(0, .75, 30.0, 31.2)], 1: [Hole(-.9, .5, 16.0, 17.1), Hole(0, .75, 30.0, 31.2)], 2: [Hole(0, 1.1, TOP_, TOP_ + 1.55)], 3: [Hole(.9, .5, 10.0, 11.1), Hole(0, .75, 30.0, 31.2)]}
        for k, (at, u) in enumerate(boxfaces(HX, HY, spread)):
            H = w4[k]; z0 = DEEP if k != 2 else TOP_ - .1; T.append(limed(at, -u, u, z0, tz - .24, seed + 500 + i * 7 + k, H, keep=lambda a, b, u=u: (np.abs(a) < u - .30) | (b < 0))); T.append(quoins(at, u, 0 if k != 2 else TOP_, tz - .5, seed + 520 + i + k, .56, sides=(1, -1) if k in (0, 2) else (1, -1), out=.045))
            if k == 0: T += [stringcourse(at, u, z, seed + 530 + i) for z in (4.15, 11.1, 16.7, 22.2, 28.0)] + [slit(at, 0, 2.0, seed=seed + i)]
            elif k != 2: T += [stringcourse(at, u, z, seed + 531 + i) for z in (4.15, 11.1, 16.7, 22.2, 28.0)]
            for o in H: T += [arch(at, o, seed + 540 + k, .20 if o.r < .5 else .32, out_=(.05, .09)), dark(at, o.u - o.r, o.u + o.r, o.z0, o.top - .06, .012, '#2b2622') if far_() else arched(at, o, -.30, '#262225')] + ([reveal(at, o, .30)] if not far_() else [])
        T += boxcrown(HX, HY, tz, seed + 560 + i * 5)
        if i == 2: T += mast(tz, tz + 8.2, seed + 580, 5.6, hw_=1.05)
        L += S.moved(T, *(way12(i)[0][:2] * RC), 0, q)
    return [k for k in L + porch(seed + 700) if k is not None]
def porch(seed):
    """the porch tower before the door: its foot of stone, its hall over the stair's head, a storey of boards under a steep roof with its beasts' heads"""
    cy = -(PY + AP - 1.2) / 2; hy = (PY - AP + 1.2) / 2; L = []; DR = Hole(0, 1.5, 4.5, 6.3)
    for k, (at, u) in enumerate(boxfaces(PX, hy, lambda b: .5 * spread(b))):
        if k == 2: continue
        H = {0: [DR, Hole(-2.1, .5, 6.2, 7.2), Hole(2.1, .5, 6.2, 7.2)], 1: lights(0, 6.0, .7, 1.7, True), 3: lights(0, 6.0, .7, 1.7, True)}[k]; T = [limed(at, -u, u, DEEP, PZ, seed + k, H, keep=lambda a, b, u=u: (np.abs(a) < u - .30) | (b < 0)), quoins(at, u, 0, PZ - .1, seed + 10 + k, .5, out=.045), stringcourse(at, u, 4.12 if k != 0 else 9.0, seed + 14 + k, .20)]
        for o in H: T += [arch(at, o, seed + 20 + k, .46 if o.r > .5 else .22, out_=(.07, .12)), dark(at, o.u - o.r, o.u + o.r, o.z0, o.top - .06, .012, '#2b2622') if far_() else tunnel(at, o, 0, .8, seed + 24, big=1.6, nick=0, plain=True) if o.r > .5 else arched(at, o, -.30, '#262225')] + ([reveal(at, o, .30)] if not far_() and o.r < .5 else [])
        if k == 0: T.append(arch(at, Hole(0, 2.7, 4.5, 6.35), seed + 26, .30, out_=(.13, .19), jambs=False, light=1.0, key=False))
        L += S.moved(T, 0, cy, 0)
    j = .62; x, y0, y1 = PX + j, -PY - j, -AP - .35; z1 = PZ + 3.0; W2 = [(.27, .72, 1.0, 1.15), (.73, .72, 1.0, 1.15)]; SH = [(.5,), (), (), ()]
    L += boxroom(-x, x, y0, y1, PZ + .14, z1, seed + 30, (W2, [(.5, .72, 1.0, 1.15)], (), [(.5, .72, 1.0, 1.15)]), base=(-PX, PX, -PY, -AP + 1), shields=SH)
    for at, s in ((S.PL_(0, y0), 0),): o = Op('win', 0, .85, z1 + 1.35, z1 + 2.5); L += [planks(at, -x, x, z1 - .02, tent(x, z1, 5.6), [o], seed + 50, 'hoard', batten=True), window_(at, o, seed + 51, 'frame', PAINT['red'])]
    L += roof(x, y0 - .75, y1 + .9, z1 + .17, 5.6, seed + 60, 'shake', .60, 'frame', pal=SLATE, cut=GOLD, heads='dragon', size=1.5, horns=False)
    if not far_():          # within: the porch hall
        k = dict(big=1.7, warp=0, nick=0, proud=(.01, .035), light=.98); a, b, c, d = -PX + .8, PX - .8, -PY + .8, -AP + .05; L.append(mason(S.UP_(4.5), a - .1, b + .1, c - .1, d + .3, seed + 70, pal=FLAG, big=1.5, warp=0, proud=(.004, .02), tilt=.02, plain=True)); L.append(floorboards(a - .1, b + .1, c - .1, d, 8.7, seed + 71, 'y')); L.append(joists(a, b, c, d, 8.52, seed + 72, 'frame'))
        L += [mason(S.PL_(0, c, -1), -b, -a, 4.5, 8.7, seed + 73, [Hole(0, 1.5, 4.5, 6.3)], **k), mason(S.SD_(b, 0, -1), -d, -c, 4.5, 8.7, seed + 74, **k), mason(S.SD_(a, 0, 1), c, d, 4.5, 8.7, seed + 75, **k)]
    return L + S.moved(stonestair(seed + 80, 1.7, 4.5, -PY - .28, -PY - 2.55), 0, 0, 0)
both('city_keepGreat_1', lambda: keep_(3301), .20, None)
both('city_keepBanner_1', lambda: longbanner(3331, 2.1, 8.6), .10, -99)
def keep_row(r):
    m = AP - TH / 2; h = m * T12 + .1; sd = AP * T12; FF = S.flights(AI, KF); wide = wide12(AI, .1)
    for i in range(N12):
        N, U = way12(i); p = lambda a: (N * m + U * a)[:2]; q = lambda a: (N * (AP - .1) + U * a)[:2]
        for o in KD.get(i, []): r.stand([tuple((N * d + U * a)[:2]) for d, a in ((AI - .15, -o.r), (AP + (1.1 if o.z0 < 1 else .3), -o.r), (AP + (1.1 if o.z0 < 1 else .3), o.r), (AI - .15, o.r))], o.z0 + .02)
        if any((i + d) % N12 in KD for d in (-1, 0, 1)):          # a wall's end is round in the game and as wide as the wall is thick: where a doorway is, and beside it, the thick wall is three thin ones
            for d in (AI + .5, AP - TH / 2, AP - .5):
                g = lambda a: (N * d + U * a)[:2]; H = KD.get(i, []); o = H[0] if H else None; e = d * T12
                if o is None: r.wall(*g(-e), *g(e), .5, DEEP, TOP_); continue
                r.wall(*g(-e), *g(-o.r - .5), .5, DEEP, TOP_); r.wall(*g(o.r + .5), *g(e), .5, DEEP, TOP_); r.wall(*g(-o.r), *g(o.r), .5, o.top, TOP_)
                if o.z0 > .1: r.wall(*g(-o.r), *g(o.r), .5, DEEP, o.z0)
        else: r.wall(*p(-h), *p(h), TH / 2, DEEP, TOP_)
        if i not in TURRETS: r.wall(*q(-sd), *q(sd), .3, TOP_, TOP_ + 1.92)
        if i in (1, 4, 5, 7, 8, 9, 11): e = lambda a: (N * (AP + .35) + U * a)[:2]; r.wall(*e(-sd), *e(sd), .5, DEEP, 1.5)
        for o in lit(i): C = N * (AP - .1) + U * o.u; r.put('windows', C[0], C[1], (o.z0 + o.top) / 2, i * 30 if i < 7 else i * 30 - 360, w=rd(o.r * 2), h=rd(o.top - o.z0), open=True)
    for i, tz in TURRETS.items():
        N, U = way12(i)
        F_ = lambda d, u: (N * d + U * u)[:2]; t_ = .6; r.wall(*F_(RC + HY - t_, -HX + t_), *F_(RC + HY - t_, HX - t_), t_, DEEP, TOP_); [r.wall(*F_(AP - .4, k * (HX - t_)), *F_(RC + HY - t_, k * (HX - t_)), t_, DEEP, TOP_) for k in (1, -1)]          # its front and its two sides: one thick wall would stand out before it
        r.wall(*(N * RC - U * (HX - HY))[:2], *(N * RC + U * (HX - HY))[:2], HY, TOP_, tz + 1.9)
    for i, z in enumerate(KF):
        H = None
        if i: a, b, y, w, H = FF[i]; H = (H[0], H[1], H[2] - .1, H[3] + .1); w = 1.1; r.stand([(a, y - w / 2), (a, y + w / 2), (b, y + w / 2), (b, y - w / 2)], [KF[i - 1], KF[i - 1], z, z])
        last = i == len(KF) - 1; k = AP - .35 if last else AI + .1; S.floor_row(r, wide12(AP - .35) if last else wide, -k, k, H, z + (.02 if not i else 0))
        if not last: r['rooms'].append(dict(x0=rd(-AI * .9), x1=rd(AI * .9), z0=rd(-AI * .9), z1=rd(AI * .9), y=rd(z), ceil=rd(KF[i + 1] - .3), top=rd(KF[i + 1] - .3)))
    # the porch: its walls round the hall over the stair, the timber storey above
    c = -PY + .4; r.wall(-PX, c, -.75, c, .4, DEEP, PZ); r.wall(.75, c, PX, c, .4, DEEP, PZ); r.wall(-.75, c, .75, c, .4, DEEP, 4.5); r.wall(-.75, c, .75, c, .4, 7.05, PZ); [r.wall(s * (PX - .4), c, s * (PX - .4), -AP + .2, .4, DEEP, PZ) for s in (1, -1)]; r.wall(0, c, 0, -AP, PX - .4, DEEP, 4.2); r.wall(-PX, -PY + .1, PX, -PY + .1, .5, 8.75, PZ + 4.2); [r.wall(k * PX, -PY + .1, k * PX, -AP, .5, 8.75, PZ + 4.2) for k in (1, -1)]
    r.box(-PX + .7, PX - .7, -PY - .35, -AP + .3, 4.5); r['rooms'].append(dict(x0=rd(-PX + .8), x1=rd(PX - .8), z0=rd(AP), z1=rd(PY - .8), y=4.5, ceil=8.5, top=8.5)); stonestair_row(r, 1.7, 4.5, -PY - .28, -PY - 2.55)
    r.put('doors', 0, -PY - .08, 4.5, 0, w=1.5, h=2.55, open=True, round=True, leaf='city_doorRound_1', hinge=-1); r.put('doors', AP + .45, 0, 0, 90, w=1.4, h=2.45, open=True, round=True, leaf='city_doorRound_1', hinge=-1)
    A = AI - .35
    for x, y, z, a in ((-A, 0, 7.0, 90), (A, 0, 7.0, -90), (0, A, 7.0, 180), (-A, 0, 13.3, 90), (A, 0, 13.3, -90), (0, A, 2.0, 180), (-A, 0, 19.0, 90), (0, -AP - .1, 7.2, 180)): r.put('lamps', x, y, z, a)
    for n, x, y, z, a in (('barrel', -4.6, -3.2, 0, 0), ('barrel2', -5.2, -2.2, 0, 0), ('barrel', -5.4, -1.2, 0, 0), ('sackPile', -4.9, .8, 0, 0), ('crate', 0, 5.4, 0, 0), ('crate', 1.2, 5.2, 0, 15), ('grainBin', -2.0, 5.3, 0, 180), ('sackPile', 3.9, -3.9, 0, 0), ('crate', 5.2, 2.2, 0, 10), ('table', 0, .3, 4.5, 90), ('bench', -.9, .3, 4.5, 90), ('bench', .9, .3, 4.5, -90), ('chest', -5.6, 1.4, 4.5, 90), ('wallHanging_1', 0, 6.3, 6.4, 180), ('wallHanging_2', -6.3, 0, 8.2, 90), ('shelf', 5.9, 1.5, 4.5, -90), ('chest', 5.5, -1.6, 4.5, -90), ('wallHanging_2', 0, 6.3, 12.9, 180), ('chest', 5.5, -1.2, 11.4, -90), ('table', 0, .8, 11.4, 0), ('chair', 0, 1.8, 11.4, 180), ('loom', -5.3, 1.0, 11.4, 90), ('rug', 0, 0, 11.42, 0), ('chest', 5.5, 1.4, 17.0, -90), ('crate', -5.0, 1.4, 17.0, 0), ('table', 0, .4, 17.0, 90), ('crate', 5.0, 1.0, 22.5, 20), ('barrel', -5.2, .6, 22.5, 0), ('sackPile', -4.8, 2.0, 22.5, 0)): r.put('things', x, y, z, a, n=n)
    for x, y, a in ((3.9, 4.0, 180), (-3.9, 4.0, 180)): r.put('beds', x, y, 11.4, a)
    for x, y, a in ((-.9, .3, 90), (.9, .3, -90)): r.put('seats', x, y, 4.5, a)
if want('city_keepGreat_1'): e = RC + HY; r = Row('city_keepGreat_1'); r.update(kind='keep', foot=dict(x0=-12.6, x1=12.6, z0=-12.9, z1=14.4), over=dict(x0=-12.6, x1=12.6, z0=-12.9, z1=16.6), eave=28.0, ridge=36.5, floor=4.5, enter=True, cover='slate', radius=AP, top=TOP_); keep_row(r); keep(r)
O.save()

"""blender -b --factory-startup -P tools/sculpt/city_vest.py -- <work>/city_vest [names] : a walled town that has been raided and waits for the next time: Vesterborg (Lloyd, for Angus, GD, 2026-12-31).
The castle's towers, galleries and roofs (city_timber.py, city_stone.py) at the town wall's height, its walk at 7 m. A raid is weighed on where these walls stand and what one can walk on up there, so every piece here stands on the same foot as the
old one it takes the place of, and what stops a man (its row in city_buildings.json) is that one's to a hand: the shape over it is all that is new. What rises over the old one's top nobody comes up to.
  city_towerVest_1  the high one: a stout shaft and a slender turret on its head, a basket for the warning fire, a pennant      (as city_towerDrum_1)
  city_towerVest_2  a boarded gallery hung out round its head under a low broad roof                                            (as city_towerDrum_2)
  city_towerVest_3  a steep pointed roof of red tiles                                                                           (as city_towerDrum_1)
  city_towerVestHalf_1   a half tower, open; toward the town it has floors, posts and breasts of boards                              (as city_towerHalf_1)
  city_towerVestHalf_2   the same with a storey of boards jutting out over it under a red saddle roof                                (as city_towerHalf_2)
  city_gateSmallVest_1   the great gate: a stone room astride the walk, a storey of boards on it, a steep red roof                   (as city_gateSmall_2)
  city_wallVest_1   a length with swinging shutters hung between its merlons                                                    (as city_wall_1)
  city_wallVest_2   a length that was broken through once and is mended with rough stone and pointed logs                       (as city_wall_1)
  city_vestStakes_1, city_vestPiles_1 and _2, city_vestStones_1, city_vestShut_1: what is made ready beside ways, in the shallows, at a stair's foot, over a window"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from city_timber import *
S.heights(7.0); WK, DEEP, HALF, FIELD, FL = 7.0, S.DEEP, S.HALF, S.FIELD, S.FL
SIDE = [(180, 0, 1.3, 1.75), (90, 7, 1.15, 1.6), (-90, 7, 1.15, 1.6)]
class Without:
    """no stairs drawn above the floor k: nobody comes up there; or no battlement"""
    def __init__(s, k=99, crown=True): s.k, s.crown = k, crown
    def __enter__(s):
        s.f, s.c = S.flights, S.crown; S.flights = lambda *a, **o: {i: q for i, q in s.f(*a, **o).items() if i < s.k}
        if not s.crown: S.crown = lambda *a, **o: []
    def __exit__(s, *a): S.flights, S.crown = s.f, s.c
def around(R_): return lambda a, b, h: np.stack(np.broadcast_arrays(np.sin(np.asarray(a, float) / R_) * (R_ + np.asarray(h, float)), -np.cos(np.asarray(a, float) / R_) * (R_ + np.asarray(h, float)), np.asarray(b, float)), -1)
def course_(R_, z, seed, high=.24, out=.16):
    """a band of long stones round a tower, where a floor lies within"""
    n = int(round(2 * math.pi * R_ / 1.1)) if not far_() else 14; e = np.linspace(-math.pi * R_, math.pi * R_, n + 1); return cuboids(around(R_), [(a + .004, b - .004, z, z + high, out) for a, b in zip(e[:-1], e[1:])], seed, FLAG, .05)
def crownround(R_, z, seed, slits=True):
    T = lambda u, zz, h: around(R_)(u, zz, np.asarray(h, float) - HALF); A = math.pi * R_; n = max(5, int(round(2 * A / 1.75))); e = np.linspace(-A, A, n + 1); g = .33
    c = S.crown(T, seed, -A, A, merl=[(a + g, b - g) for a, b in zip(e[:-1], e[1:])], wk=z, kerb=False, walk=False, slits=slits); w = worn(-9, z + 1, .75, .3, seed, .45); [w(q) for q in c]; return c
def firebasket(z, seed):
    """iron staves on a post, billets laid crosswise in them, dry and unlit: whoever sees ships first lights it"""
    ir = ['#3a3634', '#45403d', '#322f2e']; n = 9 if not far_() else 6; a = np.arange(n) / n * 6.2832; P = lambda r_, h: np.stack([np.cos(a) * r_, np.sin(a) * r_, a * 0 + z + h], 1); R = rs(seed)
    L = [log((0, 0, z - .1), (0, 0, z + 1.7), .10, .08, '#4c3a2c', seed, 8, 2), bars(P(.12, 1.55), P(.48, 1.95), .05, .05, (0, 0, 1), ir, seed + 1, 1, grain=0), bars(P(.48, 1.95), P(.62, 2.65), .05, .05, (0, 0, 1), ir, seed + 2, 1, grain=0)]
    for r_, h in ((.50, 2.0), (.61, 2.55)): k = np.arange(13 if not far_() else 7); k = k / k[-1] * 6.2832; q = np.stack([np.cos(k) * r_, np.sin(k) * r_, k * 0 + z + h], 1); L.append(bars(q[:-1], q[1:], .05, .05, (0, 0, 1), ir, seed + 3, 1, grain=0))
    for i in range(9 if not far_() else 4): t = R.uniform(0, 3.14); c, s = math.cos(t) * R.uniform(.45, .62), math.sin(t) * R.uniform(.45, .62); h = z + 1.98 + .11 * i; L.append(log((-c, -s, h - .04), (c, s, h + .06), .075, .065, ('#8a6b4a', '#a07e57', '#7a5d40')[i % 3], seed + 9 + i, 7, 2, end='#d2b083'))
    return L
# --- 1: the high one
def high(seed):
    R_, th, Z1, R2, Z2 = 4.3, 1.3, 20.2, 2.45, 25.4
    with Without(len(FL)): L = S.tower(R_, th, FL + [15.7, Z1], SIDE, seed, 'open', [(0, 1.6), (52, 4.4), (-52, 4.4), (0, 8.0), (45, 10.2), (-45, 10.2), (135, 10.2), (-135, 10.2), (0, 13.2), (90, 13.2), (-90, 13.2), (180, 13.2), (40, 17.0), (-140, 17.0)])
    L += [course_(R_, z, seed + 60 + i) for i, z in enumerate((9.55, 15.55))]
    L.append(mason(around(R2), -math.pi * R2, math.pi * R2, Z1 - .1, Z2 - .24, seed + 70, weather=worn(Z1, Z2, .5, .5, seed), big=1.05)); L += [slit(around(R2), math.radians(d) * R2, Z1 + 1.9, seed=seed + 71 + d) for d in (10, 130, -110)]; L += crownround(R2, Z2, seed + 80)
    L.append(cuboids(around(R2), [(u - .62, u + .62, Z1 + .1, Z1 + 2.1, .02) for u in (math.pi * R2 * .5,)], seed + 73, ['#5b412d'], .02)) if not far_() else None
    if True: k = np.arange(16) / 16 * 6.2832; q = Skin(np.stack([np.sin(k) * (R2 - .3), -np.cos(k) * (R2 - .3), k * 0 + Z2 - .05], 1), [(0, j, j + 1) for j in range(1, 15)]); q.n = np.tile(Z_, (16, 1)); q.c = np.tile(hx(FLAG[1]), (16, 1)); L.append(q)
    # a boarded bay high on the side toward the town, for whoever has the watch
    B = boxroom(-1.05, 1.05, -R_ - 1.05, -R_ + .3, 16.2, 18.3, seed + 90, (((.28, .5, .85, .75), (.72, .5, .85, .75)), (), (), ()), base=(-1.05, 1.05, -R_ + .05, -R_ + .3)); at = lambda t, b, h: np.stack(np.broadcast_arrays((np.asarray(t, float) - .5) * 2.7, -R_ - 1.45 + np.asarray(b, float) * .74 - np.asarray(h, float) * .67, 18.15 + np.asarray(b, float) * .67 + np.asarray(h, float) * .74), -1)
    B += [shakes(at, 0, 2.05, lambda b: 2.7, seed + 95, SILVER, w=.21, show=.33), two(net(lambda a, b, h: at(a, b, h - .05), 0, 1, 0, 2.05, 9, c='#4c3e33'))]; L += S.moved([q for q in B if q is not None], turn=math.radians(-118))
    L += S.moved(firebasket(Z2, seed + 100), x=.75, y=.3); L += S.moved(mast(Z2 - .1, Z2 + 6.6, seed + 110, 4.6, (MADDER, GILT), hw_=.8), x=-.9, y=-.3)
    return L
both('city_towerVest_1', lambda: high(9011), .14, None)
# --- 2: the gallery round its head
def galleried(seed):
    R_, th, top = 4.3, 1.3, FL[-1]; L = S.tower(R_, th, FL, SIDE, seed, 'open', [(20, 1.6), (-60, 1.6), (52, 4.4), (-20, 4.4), (0, 8.0), (45, 9.6), (-45, 9.6), (135, 9.6), (-135, 9.6)])
    return L + ringhoard(R_, top, seed + 50, 12, shields=True) + bell(R_ + 2.1, top + 1.74, 5.4, seed + 80, SILVER, kick=.9, tip=1.0)
both('city_towerVest_2', lambda: galleried(9031), .14, None)
# --- 3: the pointed roof
def pointed(seed):
    R_, th, top = 4.3, 1.3, FL[-1]; z = top + 2.05; L = S.tower(R_, th, FL, SIDE, seed, 'open', [(20, 1.6), (-60, 1.6), (52, 4.4), (-20, 4.4), (0, 8.0), (45, 10.2), (-45, 10.2), (135, 10.2), (-135, 10.2)], ivy_=(30, 5.5, 2.8)); L.append(course_(R_, 9.55, seed + 60))
    a = (np.arange(8) + .5) / 8 * 6.2832; r1 = R_ - .43; L.append(bars(np.stack([np.sin(a) * r1, -np.cos(a) * r1, a * 0 + z - 2.05], 1), np.stack([np.sin(a) * r1, -np.cos(a) * r1, a * 0 + z + .25], 1), .20, .20, (0, 1, 0), FRAME, seed, 2)); k = np.roll(a, -1); L.append(bars(np.stack([np.sin(a) * r1, -np.cos(a) * r1, a * 0 + z + .14], 1), np.stack([np.sin(k) * r1, -np.cos(k) * r1, a * 0 + z + .14], 1), .20, .22, (0, 0, 1), FRAME, seed + 1, 2))
    return L + bell(R_ + .75, z, 10.2, seed + 80, CLAY, kick=.75, tile=True, tip=1.2)
both('city_towerVest_3', lambda: pointed(9049), .14, None)
# --- the half towers: stone toward the field, carpentry toward the town
HF, HD, ARC = [0, 7.0, 9.7, 12.0], [(78, 7, 1.15, 1.6), (-78, 7, 1.15, 1.6)], 104
def townside(R_, th, seed, top):
    """floors, posts and breasts of boards in its open back, a loft over the ground where what the watch needs is kept dry"""
    A = math.radians(ARC); r2 = R_ - th; y = -math.cos(A) * R_; yi = -math.cos(A) * r2; x0 = math.sin(A) * r2; L = [q for q in S.back_(R_, th, ARC, [0], seed) if q is not None]          # its two jambs, no rails
    for s in (1, -1):          # up to its head in dressed stone (S.back_ reckons them from the last floor)
        L.append(mason(lambda a, b, h, s=s: (lambda r: np.stack(np.broadcast_arrays(s * math.sin(A) * r, -math.cos(A) * r + h, np.asarray(b, float)), -1))(lerp(r2, R_, np.asarray(a, float) / th) if s < 0 else lerp(R_, r2, np.asarray(a, float) / th)), 0, th, 1.0, top + 1.0, seed + 71 + s, long=(1.4, 2.2), cut=.08, warp=0, tone=(.95, 1.06), tilt=.03))
    f = S.PL_(0, yi - .02, -1); X = np.linspace(-x0 + .12, x0 - .12, 4)
    for i, z in enumerate(HF[1:]):
        z1 = HF[i + 2] - .30 if i + 2 < len(HF) else z + 1.08; L.append(bar((-x0 - .1, yi + .04, z - .16), (x0 + .1, yi + .04, z - .16), .26, .32, (0, 0, 1), FRAME, seed + 6 + i)); L += bay(lambda a, b, h: f(np.asarray(a, float) - x0 + .06, b, h), 2 * x0 - .12, z - .06, z + 1.0, seed + 20 + i, (), PALE_ if i % 2 else BOARD); L.append(bar((-x0 + .02, yi + .03, z + 1.04), (x0 - .02, yi + .03, z + 1.04), .10, .16, (0, 0, 1), FRAME, seed + 30 + i, 3))
        L.append(bars([(x, yi + .05, z - .04) for x in X], [(x, yi + .05, z1) for x in X], .16, .16, (0, 1, 0), FRAME, seed + 40 + i, 3, ch=.03))
        if z1 > z + 1.2 and not far_(): L.append(bars([(x, yi + .05, z1 - .60) for x in X for s in (1, -1) if abs(x + s * .5) < x0], [(x + s * .5, yi + .05, z1 - .02) for x in X for s in (1, -1) if abs(x + s * .5) < x0], .11, .11, (0, 1, 0), FRAME, seed + 50 + i, 2, grain=0))
        if far_() and i < 2: q = net(S.PL_(0, yi - .8, -1), -x0, x0, z + 1.0, z1, 3, c='#4b4236'); L.append(q)          # the shade of the room behind
    # the loft
    zl = 3.75; L.append(bar((-x0 - .1, yi + .02, zl - .14), (x0 + .1, yi + .02, zl - .14), .24, .28, (0, 0, 1), FRAME, seed + 60)); L += S.disc(r2 + .05, zl, seed + 61, y1=yi) if not far_() else [quadz(-x0, x0, -1.2, yi, zl, '#7d6248')]; R = rs(seed + 5)
    L.append(bars([(-x0, yi - .05, zl + h) for h in (.45, .88)], [(x0, yi - .05, zl + h) for h in (.45, .88)], .08, .09, (0, 1, 0), PALE_, seed + 62, 3))
    if not far_():
        for i in range(9): x = -1.9 + .11 * i; L.append(bar((x, yi - .55 + R.uniform(-.05, .05), zl), (x + .10 * R.uniform(-1, 1), yi - .35, zl + 2.6), .035, .035, (0, 1, 0), PALE_, seed + 63 + i, 2, grain=0))          # shafts for spears, leaning
        for i, (x, k) in enumerate(((.2, .34), (.85, .38), (1.5, .33), (1.15, .30))): s = lathe([(.02, 0), (k * .9, .04), (k, .25), (k * .86, .55), (k * .4, .72), (k * .52, .82), (.02, .84)], 10, hx(('#a99874', '#9b8a67', '#b5a582')[i % 3])); s.p = s.p + V(x, yi - .55 - (.5 if i == 3 else 0), zl + .02); L.append(s)          # sacks
    return L
def open_(seed):
    R_, th = 3.9, 1.15; L = S.tower(R_, th, HF, HD, seed, 'open', [(0, 1.6), (40, 4.4), (-40, 4.4), (0, 8.0), (40, 10.2), (-40, 10.2)], back=ARC); return L + townside(R_, th, seed + 5, HF[-1]) + S.moved(mast(HF[-1], HF[-1] + 6.2, seed + 110, 3.0, (MADDER, GILT), hw_=.5), y=-1.9)
both('city_towerVestHalf_1', lambda: open_(9061), .13, None)
def boarded(seed):
    R_, th = 3.9, 1.15
    with Without(crown=False): L = S.tower(R_, th, HF, HD, seed, 'open', [(-22, 1.6), (22, 4.4), (0, 8.0), (30, 10.2), (-30, 10.2)], back=ARC, ivy_=(25, 6, 3))
    L += townside(R_, th, seed + 5, HF[-1] - 1.0); x, y0, y1, z0, z1 = R_ + .62, -R_ - .62, 1.25, HF[-1] - .10, HF[-1] + 2.75; W3 = [(u, .62, 1.05, .95) for u in (.2, .5, .8)]; W2 = [(u, .62, 1.05, .95) for u in (.3, .72)]
    L += boxroom(-x, x, y0, y1, z0, z1, seed + 100, (W3, W2, [(u, .85, 1.0, 1.1) for u in (.3, .7)], W2), shields=((.35, .65), (.5,), (), (.5,)), see=True); A, B, C, D = [], [], [], []
    for d in range(-96, 97, 24):          # beams out of the round wall to the square room, a strut under each
        c, n = math.sin(math.radians(d)), -math.cos(math.radians(d)); k = min(x / max(abs(c), 1e-6), -y0 / max(-n, 1e-6) if n < 0 else y1 / max(n, 1e-6)) - .06; A.append((c * (R_ - .3), n * (R_ - .3), z0 - .13)); B.append((c * k, n * k, z0 - .13)); g = min(k - .12, R_ + 1.05); C.append((c * (R_ - .02), n * (R_ - .02), z0 - .3 - (g - R_) * 1.5)); D.append((c * g, n * g, z0 - .26))
    L += [bars(A, B, .22, .22, (0, 0, 1), FRAME, seed + 120, 3), bars(C, D, .17, .17, (0, 0, 1), FRAME, seed + 121, 2)]
    return L + gabled(x, y0, y1, z1, 5.0, seed + 130, CLAY, heads=None, kind='tile', front=.6, back=.5)
both('city_towerVestHalf_2', lambda: boarded(9079), .13, None)
# --- the great gate
def gate(seed):
    L = S.postern(seed, 3.0, 2.3, over=True); x, y0, y1, z1, z2 = 2.75, -1.86, 1.95, 11.2, 13.9; q = dict(weather=worn(0, z1, .4, .5, seed)); D = [Hole(0, 1.15, WK, WK + 1.6)]
    for at, n, z in ((S.PL_(0, y0), 1, S.PAR - .3), (S.PL_(0, y1, -1), 2, WK - .05)):
        L.append(mason(at, -x, x, z, z1, seed + n, **q)); L += [slit(at, u, WK + 1.35, seed=seed + int(u)) for u in ((-1.7, 0, 1.7) if n == 1 else (-1.2, 1.2))]; L.append(quoins(at, x, z + .3, z1 - .1, seed + 10 + n, .42))
    for s in (1, -1):
        f = S.SD_(s * x, 0, s); L.append(mason(f, *sorted((s * y0, s * y1)), WK - .05, z1, seed + 6 + s, D, **q)); L.append(arch(f, D[0], seed + 8, .28))
        if not far_(): L.append(mason(S.SD_(s * (x - .55), 0, -s), *sorted((-s * (y0 + .4), -s * (y1 - .4))), WK, z1 - .1, seed + 12 + s, D, big=1.7, warp=0, nick=0))
    if not far_():
        Y = np.arange(y0 + .6, y1 - .2, .30); L += [bars([(-x + .5, y, z1 - .12) for y in Y], [(x - .5, y, z1 - .12) for y in Y], .29, .05, (0, 0, 1), OAKG, seed + 14, 3), mason(S.PL_(0, y0 + .5, -1), -x + .5, x - .5, WK, z1 - .1, seed + 15, big=1.7, warp=0, nick=0), mason(S.PL_(0, y1 - .5), -x + .5, x - .5, WK, z1 - .1, seed + 16, big=1.7, warp=0, nick=0), mason(S.UP_(WK), -x, x, y0 + .4, y1 - .4, seed + 17, pal=FLAG, big=1.7, warp=0, tilt=.02, back=False)]
    j = .72; X, a, b = x + j, y0 - j, y1 + j; W2 = [(u, .62, .95, 1.0) for u in (.24, .76)]; L += boxroom(-X, X, a, b, z1, z2, seed + 100, ([(u, .5, .95, 1.0) for u in (.14, .5, .86)], W2, W2, W2), base=(-x, x, y0, y1), shields=((.32, .68), (.5,), (.5,), (.5,)), see=True)
    L += S.moved(longbanner(seed + 120, 1.2, 4.1, (MADDER, GILT)), y=-1.94, z=z1 - 1.2)
    return L + gabled(X, a, b, z2, 5.6, seed + 130, CLAY, heads='dragon', size=1.25, kind='tile', front=.65, back=.65)
both('city_gateSmallVest_1', lambda: gate(9103), .13, None)
# --- lengths of wall
def flapped(seed):
    """boards as wide as the gaps, hung on a pole between two merlons, their foot swung out: one throws and shoots under them and takes no arrow"""
    W = S.course(0); L = S.length(0, seed, 'plain'); z = S.TOP - .12; c = [BOARD, PALE_]; h = 1.02; t = .46; zz, hh = -math.cos(t), math.sin(t)
    for i, u in enumerate((-1.0, 1.0)):
        n = 4; w = .86; e = -w / 2 + (np.arange(n) + .5) * w / n; f = lambda x, d: W(np.array([u + x]), np.array([z + zz * d]), np.array([HALF + .26 + hh * d]))[0]
        N = unit(f(0, 0) * 0 + V(0, -math.cos(t), -math.sin(t) * -1)); L.append(bars([f(k, -.06) for k in e], [f(k, h) for k in e], w / n * .98, .045, N, c[(i + seed) % 2], seed + 30 + i, 2)); L.append(bars([f(-w / 2, d) + N * .04 for d in (.16, h - .2)], [f(w / 2, d) + N * .04 for d in (.16, h - .2)], .10, .04, N, FRAME, seed + 34 + i, 2)); L.append(bar(f(-w / 2 - .22, -.02), f(w / 2 + .22, -.02), .08, .08, (0, 0, 1), FRAME, seed + 36 + i, 2))
    return L
both('city_wallVest_1', lambda: flapped(9127), .11, None)
def mended(seed):
    """where they came through the last time: filled with stone from the beach, unlike the rest; the merlons gone, pointed logs set up in their stead and tied to a rail"""
    ROUGH = ['#75736c', '#827d72', '#686560', '#8d8676', '#7a7468']; W = S.course(0); L = []; R = rs(seed); cx, cz = .25, 7.4; hole = lambda a, b: (np.abs(a - cx) + .35 * (noise(a * 1.1 + seed, b * 1.3) - .5) < .75 + (np.asarray(b) - 1.2) * .24) & (np.asarray(b) > 1.4)
    L.append(mason(S.outer(W), -3, 3, DEEP, WK - .24, seed, tooth=True, pals=[(ROUGH, hole), (FIELD, lambda a, b: b < .55 + .7 * noise(a * 1.1 + seed, 3.3))], weather=worn(0, WK - .3, .5, .55, seed))); L.append(mason(S.inner(W), -3, 3, DEEP, WK - .02, seed + 300, pals=[(ROUGH, lambda a, b: hole(-a, b))], weather=worn(0, WK, .5, .35, seed + 5), long=(1.0, 2.2), cut=.3))
    L += S.ends_(W, WK, seed); c = S.crown(W, seed, merl=[(-2.62, -1.75), (2.05, 2.62)]); w = worn(-9, S.PAR, .8, .3, seed + 2, .45); [w(q) for q in c]; L += c; x = -1.62
    while x < 1.9:          # the logs, from the walk to a merlon's height, no two alike
        d = R.uniform(.21, .29); k = R.uniform(-.14, .12); a, b = W(np.array([x + d / 2]), np.array([WK - .02]), np.array([1.06]))[0], W(np.array([x + d / 2 + R.uniform(-.03, .03)]), np.array([S.TOP + k - .22]), np.array([1.08]))[0]; L.append(log(tuple(a), tuple(b), d / 2, d / 2 * .94, ('#8a7a64', '#7a6a55', '#94836c', '#6f604d')[R.randint(4)], seed + int(x * 10) + 40, 8 if not far_() else 5, 2)); tip = lathe([(d / 2 * .94, 0), (.02, .26)], 8 if not far_() else 5, hx('#c2a176')); tip.p = tip.p + b; L.append(tip); x += d
    L += [bar(W(np.array([-1.75]), np.array([WK + h]), np.array([.90]))[0], W(np.array([2.05]), np.array([WK + h]), np.array([.90]))[0], .12, .10, (0, 1, 0), PALE_, seed + 90, 3) for h in (.55, 1.35)]
    # three shores against its foot, a plank over them: it leaned
    G = ['#8f8069', '#84755f', '#9b8b72']
    for i, u in enumerate((-1.25, .15, 1.6)): L.append(log(tuple(W(np.array([u * 1.1]), np.array([-.6]), np.array([3.30]))[0]), tuple(W(np.array([u * .9]), np.array([4.35 + .25 * (i == 1)]), np.array([HALF + .24]))[0]), .12, .10, G[i], seed + 92 + i, 8 if not far_() else 5, 2)); L.append(log(tuple(W(np.array([u * 1.1 + .02]), np.array([-.6]), np.array([3.55]))[0]), tuple(W(np.array([u * 1.1]), np.array([.55]), np.array([3.42]))[0]), .06, .055, G[2 - i], seed + 95 + i, 7 if not far_() else 5, 1))
    L.append(bar(W(np.array([-1.75]), np.array([4.15]), np.array([HALF + .17]))[0], W(np.array([2.1]), np.array([4.27]), np.array([HALF + .17]))[0], .34, .09, (0, 1, 0), PALE_, seed + 98, 4)); return L
both('city_wallVest_2', lambda: mended(9151), .11, None)
# --- what is made ready for the next time: nothing of it stands where men go (south_raids.py lays it)
def stake(a, b, r_, seed, wet=None, burnt=False):
    """a pole hewn to a point at b, paler where the axe went"""
    a, b = V(*a), V(*b); u = unit(b - a); n = 7 if not far_() else 4; c = ('#8a7a64', '#7a6a55', '#94836c', '#6f604d')[seed % 4]; L = [log(tuple(a), tuple(b - u * .30), r_, r_ * .92, '#3a322b' if burnt else c, seed, n, 2)]; T = unit(np.cross(u, V(0, 0, 1) if abs(u[2]) < .9 else V(1, 0, 0))); M = np.cross(u, T); q = lathe([(r_ * .92, 0), (.012, .32)], n, hx('#c2a176' if not burnt else '#5a4a3c')); q.p, q.n = q.p @ np.stack([T, M, u]) + (b - u * .31), q.n @ np.stack([T, M, u])
    if wet is not None: q0 = L[0]; k = ss(wet + .15, wet - .25, q0.p[:, 2])[:, None]; q0.c = lerp(q0.c, hx('#4c5238') * (.8 + .4 * noise(q0.p[:, 0] * 9, q0.p[:, 1] * 9, q0.p[:, 2] * 5))[:, None], k * .85)
    return L + [q]
def rider_(seed):
    """a log with stakes through it crosswise: two men carry it into a way when the horn blows, till then it lies beside it"""
    R = rs(seed); L = [log((-1.75, 0, .52), (1.75, .03, .54), .13, .12, '#7a6a55', seed, 9 if not far_() else 5, 5)]
    for i, x in enumerate(np.linspace(-1.5, 1.5, 7)): t = (.86 if i % 2 else -.86) + R.uniform(-.08, .08); d = V(0, math.sin(t), math.cos(t)); m = V(x, 0, .53); L += stake(m - d * .78, m + d * R.uniform(.98, 1.12), .055, seed + 5 + i)
    return L
both('city_vestStakes_1', lambda: rider_(9203), .07, -99); S.told('city_vestStakes_1', lambda r: r.wall(-1.6, 0, 1.6, 0, .55, -.3, 1.15))
def piles(seed, n=8, long=7.0):
    """stakes driven into the shallows, their points toward the sea, green to the water's edge: no ship is laid here (0: the water)"""
    R = rs(seed); L = []
    for i in range(n): x = -long / 2 + (i + .5) * long / n + R.uniform(-.2, .2); y = (-.7 if i % 2 else .6) + R.uniform(-.25, .25); h = R.uniform(.55, 1.05); L += stake((x, y + .9, -3.2), (x + R.uniform(-.12, .12), y - .35, h), R.uniform(.12, .165), seed + i, wet=.25)
    return L
both('city_vestPiles_1', lambda: piles(9221), .09, -99); both('city_vestPiles_2', lambda: piles(9239, 6, 5.0), .09, -99)
for n, w, k in (('city_vestPiles_1', 3.4, 4), ('city_vestPiles_2', 2.4, 3)): S.told(n, lambda r: r.wall(-w, 0, w, 0, .5, -3., .6))
def stones(seed):
    """stones as large as a head in a bin of wattle, to throw down"""
    R = rs(seed); L = []; n = 11; a = np.arange(n) / n * 6.2832; P = lambda i, h, k=1.: V(math.cos(a[i % n]) * .62 * k, math.sin(a[i % n]) * .50 * k, h)
    L.append(bars([P(i, -.2) for i in range(n)], [P(i, .74 + .05 * (i % 3)) for i in range(n)], .05, .05, (1, 0, 0), FRAME, seed, 1, grain=0))
    for j in range(7 if not far_() else 2): h = .06 + j * .093 if not far_() else .16 + j * .32; b = .075 if not far_() else .30; L.append(bars([P(i, h, 1 + .06 * (1 if (i + j) % 2 else -1)) for i in range(n)], [P(i + 1, h, 1 + .06 * (1 if (i + 1 + j) % 2 else -1)) for i in range(n)], b, .035, (0, 0, 1), ['#8f7a58', '#7d6a4b', '#9d8866'], seed + 2 + j, 1, grain=0))
    for i in range(16 if not far_() else 6): t, d, z = R.uniform(0, 6.28), R.uniform(0, .40), .60 + .24 * (i > 9) + R.uniform(-.03, .06); L.append(ashlar(V(math.cos(t) * d, math.sin(t) * d * .8, z), (R.uniform(.10, .16), R.uniform(.10, .15), R.uniform(.08, .12)), seed + i, ('#8f8a80', '#7d7a72', '#a09a8c', '#6f6d68')[i % 4], 2, .45))
    return L
both('city_vestStones_1', lambda: stones(9257), .06, -99); S.told('city_vestStones_1', lambda r: r.wall(-.12, 0, .12, 0, .52, -.3, .9))
def shut(seed):
    """two shutters closed and a bar across them, one metre by one: laid over a window as large as it is"""
    f = S.PL_(0, 0); N = V(0, -1, 0); r = rs(seed); L = [bars([f(-.5 + (i + .5) / 6, 0, .035) for i in range(6)], [f(-.5 + (i + .5) / 6, 1, .035) for i in range(6)], .163, .035, N, ['#7c2f23', '#863627', '#73291f'], seed, 2)]
    L.append(bars([f(-.47, z, .062) for z in (.18, .82)], [f(.47, z, .062) for z in (.18, .82)], .09, .025, N, FRAME, seed + 1, 1)); L.append(bar(f(-.66, .47, .10), f(.66, .53, .10), .13, .055, N, PALE_, seed + 2, 3)); L.append(bars([f(x, .40, .085) for x in (-.40, .40)], [f(x, .62, .085) for x in (-.40, .40)], .06, .09, N, ['#46484c'], seed + 3, 1, grain=0)); return L
both('city_vestShut_1', lambda: shut(9281), .03, -99)
# --- what the game is told: word for word what it is told of the old ones (city_walls.py)
for n in ('city_towerVest_1', 'city_towerVest_2', 'city_towerVest_3'): S.told(n, lambda r: S.turret(r, 4.3, 1.3, FL, SIDE), radius=4.3, walk=WK, top=12.4)
for n in ('city_towerVestHalf_1', 'city_towerVestHalf_2'): S.told(n, lambda r: (S.turret(r, 3.9, 1.15, HF, [(90, 7, 1.15, 1.6), (-90, 7, 1.15, 1.6)], back=ARC), [r.wall(-2.7, .74, 2.7, .74, .06, z, z + 1.05) for z in HF[1:]]), radius=3.9, walk=WK, top=12.0)
S.told('city_gateSmallVest_1', S.small(3.0, 2.3, over=True), len=6.0, bend=0.0, walk=WK, top=14.6)
S.told('city_wallVest_1', lambda r: S.run(r, 0), len=6.0, bend=0.0, walk=WK)
S.told('city_wallVest_2', lambda r: (S.run(r, 0), [r.wall(u, -2.4, u, -3.5, .14, -1., 2.4) for u in (-1.35, .17, 1.74)]), len=6.0, bend=0.0, walk=WK)          # and its three shores
O.save()

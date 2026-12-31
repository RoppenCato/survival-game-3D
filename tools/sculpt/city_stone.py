"""The city's masons and carpenters of defence (2026-12-29): how a length of wall, a tower, a gate, a stair is built, and the rows of data that go with them. city_walls.py makes the town's
wall of it (walk at 7 m), city_castle.py the castle's (`heights(10)`). x along, out of the city toward -y; the middle of a length over 0,0."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from city import *
from city_house import Row, rd, keep
HALF, WALK, PAR, TOP, DEEP = 1.5, 7.0, 8.0, 8.92, -3.0
def heights(walk):
    """how high the walk lies on every wall made from here on; the breastwork goes with it"""
    global WALK, PAR, TOP
    WALK, PAR, TOP = walk, walk + 1.0, walk + 1.92
def course(bend=0.0):
    """a length's own measures: u along the middle line, z up, h out of it; bend in degrees, over nought: it goes round the city, under: it draws in"""
    t = math.radians(bend); R_ = 6 / t if t else 0
    def W(u, z, h):
        u, z, h = np.broadcast_arrays(np.asarray(u, float), np.asarray(z, float), np.asarray(h, float))
        if not t: return np.stack([u, -h, z], -1)
        a = u / R_; return np.stack([np.sin(a) * (R_ + h), R_ - np.cos(a) * (R_ + h), z], -1)
    return W
foot = lambda z: .02 * (WALK - np.minimum(z, WALK)) + .95 * ss(2.6, -.6, z) ** 1.15          # how far the outer face stands out: it leans, and spreads at the foot
infoot = lambda z: .012 * (WALK - np.minimum(z, WALK)) + .30 * ss(1.2, -.5, z)
def outer(W): return lambda a, b, h: W(a, b, HALF + foot(b) + h)
def inner(W): return lambda a, b, h: W(-a, b, -HALF - infoot(b) - h)
MERL = [(-2.62, -1.38), (-.62, .62), (1.38, 2.62)]          # 2 m from one to the next, over every joint too
def crown(W, seed, u0=-3.0, u1=3.0, broken=(), merl=MERL, slits=True, wk=None, corb=True, kerb=True, walk=True):
    """what stands on a wall: the walk's flags, the breastwork on its corbels, merlons with sloping copes, a low kerb on the city's side"""
    wk = WALK if wk is None else wk
    L = [mason(lambda a, b, h: W(a, wk + h, -b), u0, u1, -1.02, 1.30, seed + 60, pal=FLAG, big=1.7, proud=(.004, .018), bevel=.05, tilt=.02, cut=.12, warp=0, farstep=1.5, dirt=.66)] if walk else []
    P0, P1 = 1.02, HALF + .20; pz = PAR + wk - WALK; F = lambda a, b, h: W(a, b, P1 + h)
    if corb: n, m = int(round((u1 - u0) / .6)), int(round((u1 - u0) / .75)); L.append(cuboids(lambda a, b, h: W(a, b, HALF - .03 + h), [(u0 + (i + .5) * .6 - .13, u0 + (i + .5) * .6 + .13, wk - .52, wk - .26, .24) for i in range(n)], seed + 61, pal=LIME, cut=.16)); L.append(cuboids(lambda a, b, h: W(a, b, HALF - .03 + h), [(u0 + i * (u1 - u0) / m + .004, u0 + (i + 1) * (u1 - u0) / m - .004, wk - .26, wk - .07, .27) for i in range(m)], seed + 62, pal=LIME, cut=.05))
    L.append(net(lambda a, b, h: W(a, wk - .08 - h, b), u0, u1, HALF - .4, P1, .5 if not far_() else 3, c='#6d6457'))          # its underside
    L.append(block(W, u0, u1, P0, P1, wk - .08, pz, seed + 63, 'fb', warp=0)); L.append(gapstones(W, u0, u1, P0, P1, pz, merl, seed + 64))
    for i, (a, b) in enumerate(merl):
        t = TOP + wk - WALK; r = rs(seed + 70 + i)
        if i in broken:          # half of it gone: a ragged stump
            L.append(block(W, a, b, P0, P1, pz, pz + .42, seed + 65 + i * 7, 'fblrt', warp=0)); L += [lump(W, x, (P0 + P1) / 2 + dy, pz + z, r, k) for x, dy, z, k in ((a + .24, .08, .50, 1.2), (a + .70, -.12, .46, .95), (a + .30, -.16, .78, .8))]; continue
        L.append(block(W, a, b, P0, P1, pz, t, seed + 65 + i * 7, 'fblr', warp=0, farstep=1.2)); L.append(cope(W, a - .04, b + .04, P0, P1, t, seed + 90 + i, .13, .07, 2, ridge=.12))
        if slits and i % 2 == 1:
            for g in (F, lambda x, z, h: W(-x, z, P0 - h)): m = (a + b) / 2 * (1 if g is F else -1); L.append(dark(g, m - .055, m + .055, pz + .10, pz + .62, .065)); L.append(cuboids(g, [(m - .055 - .17, m - .055, pz + .08, pz + .66, .07), (m + .055, m + .055 + .17, pz + .08, pz + .66, .07)], seed + 97, LIME, .08, light=1.05)) if not far_() else None
    if kerb: L.append(cope(W, u0, u1, -HALF - .02, -1.06, wk - .02, seed + 99, .22, .03, max(1, int((u1 - u0) / .85))))
    return [q for q in L if q is not None]
def gapstones(W, u0, u1, h0, h1, z, merl, seed):
    e = [u0] + [x for m in merl for x in m] + [u1]; return join([cope(W, a, b, h0, h1, z - .01, seed + i, .10, .05, 1 if b - a < .6 else 2) for i, (a, b) in enumerate(zip(e[0::2], e[1::2])) if b - a > .05])
def lump(W, u, h, z, r, k=1.0): p = W(u, z, h).reshape(3); return ashlar(p, (.20 * k * r.uniform(.8, 1.2), .24 * k * r.uniform(.8, 1.2), .17 * k), r.randint(9999), LIME[r.randint(len(LIME))], 3, .3)
def ends_(W, z1, seed, prof=foot):
    """what is seen of a length's bare ends where the next one stands lower"""
    L = []
    for s in (1, -1):
        def g(a, b, h, s=s): m = np.where(np.asarray(a) * s < 0, 1, 0); d = -s * np.asarray(a, float); e = np.where(d > 0, foot(np.asarray(b, float)), infoot(np.asarray(b, float))) * np.abs(d) / HALF; return W(s * (3 - .17 + h), b, d + np.sign(d) * e)
        L.append(mason(g, -HALF, HALF, DEEP, z1, seed + 40 + s, big=2, warp=0, farstep=1.5, step=1.5))
    return L
def length(bend, seed, var='plain', broken=(), wk0=0.0):
    W = course(bend); O_, I_ = outer(W), inner(W); L = []; pals, holes, kw = [], [], {}; r = rs(seed)
    if var == 'patch': cx, cz = .7, 3.9; pals = [(FIELD, lambda a, b: np.hypot((a - cx) / 1.7, (b - cz) / 1.35) + .5 * (noise(a * 1.7 + seed, b * 1.7) - .5) < 1)]
    pals = [(FIELD, lambda a, b: b < .55 + .7 * noise(a * 1.1 + seed, 3.3))] + pals; w = worn(0, WALK - .3, .75 if var in ('moss', 'ivy') else .5, .55, seed)
    if var == 'gone': kw['keep'] = lambda a, b: noise(a * 2.3 + seed, b * 2.6) < .70          # stones fallen out, the rubble core dark behind
    L.append(mason(O_, -3, 3, DEEP, WALK - .24, seed, holes, tooth=True, pals=pals, weather=w, **kw)); L.append(mason(I_, -3, 3, DEEP, WALK - .02, seed + 300, tooth=False, pals=[(FIELD, lambda a, b: noise(a * .7 + seed, b * .7 + 7) < .34)], weather=worn(0, WALK, .5, .35, seed + 5), long=(1.0, 2.2), cut=.3))
    if var == 'slits': L += [slit(O_, u, 3.1, seed=seed + i) for i, u in enumerate((-1.5, 1.5))]
    if var in ('patch', 'plain', 'slits'):          # putlog holes, where the masons' scaffold stood
        for z in (2.45, 4.45): L += [dark(O_, u - .08, u + .08, z, z + .17, .064) for u in np.array([-2.2, -.1, 1.95]) + r.uniform(-.15, .15, 3) if var != 'slits' or z > 4.4]
    if var == 'moss':          # two buttresses, broad at the foot, stepped back once
        for u in (-1.9, 1.6):
            for z0, z1, d, hw in ((DEEP, 2.9, 1.05, .62), (2.9, 5.3, .62, .52)): B = lambda a, b, h, d=d: W(a, b, HALF + foot(b) + h); G = lambda a, b, h, u=u: W(u + np.asarray(a, float) * 1.0, b, HALF + foot(np.asarray(b, float)) + h); L.append(block(G, -hw, hw, 0, d, z0, z1, seed + int(z0 * 7 + u * 3) + 40, 'flr', big=1.15, weather=w)); L.append(cope(G, -hw - .03, hw + .03, -.05, d, z1 - .02, seed + int(z0) + 9, .12, .06, 2, ridge=0)); L.append(slope(G, hw, d, z1 + .1, .55, seed + 3))
    if var == 'ivy': L.append(ivy(O_, -.7, 0, 6.4, 3.8, seed + 4, 3000)); L.append(ivy(O_, 1.9, 0, 3.8, 1.8, seed + 8, 900))
    L += ends_(W, WALK, seed); c = crown(W, seed, broken=broken); cw = worn(-9, PAR, .8, .3, seed + 2, .45); [cw(q) for q in c]; return L + c
def slope(G, hw, d, z, rise, seed):
    """a buttress's weathering: slabs that throw the rain off"""
    P = np.array([(-hw - .04, z, d + .05), (hw + .04, z, d + .05), (hw + .04, z + rise, .02), (-hw - .04, z + rise, .02), (-hw - .04, z, -.05), (hw + .04, z, -.05)]); P = G(P[:, 0], P[:, 1], P[:, 2]); q = Skin.of(P, [(0, 1, 2, 3), (0, 3, 4), (1, 5, 2), (3, 2, 5, 4), (0, 4, 5, 1)]); return facets(q, np.tile(hx(FLAG[seed % 4]) * .98, (6, 1)))
# --- timber within the stone
def moved(L, x=0.0, y=0.0, z=0.0, turn=0.0):
    c, n = math.cos(turn), math.sin(turn); M = np.array([[c, n, 0], [-n, c, 0], [0, 0, 1.0]])
    for q in L:
        if q.n is None: q.normals()
        q.p, q.n = q.p @ M + V(x, y, z), q.n @ M
    return L
def flight(x0, x1, y, z0, z1, wide=.95, seed=0):
    """an open stair: two strings and treads, from (x0, z0) up to (x1, z1)"""
    n = max(3, int(round((z1 - z0) / .25))); d = np.sign(x1 - x0); e = np.arange(1, n) / n; X = lerp(x0, x1, e); Z = lerp(z0, z1, e); k = math.hypot(x1 - x0, z1 - z0); U = V(-(z1 - z0) * d / k, 0, abs(x1 - x0) / k); L = [bars([V(x0, y + s * wide / 2, z0 - .02), ], [V(x1, y + s * wide / 2, z1 - .06)], .07, .24, U, OAKG, seed + s, 4) for s in (-1, 1)]
    if far_(): return [bar(V(x0, y, z0), V(x1, y, z1), wide, .10, U, OAKG, seed)]
    return L + [bars(np.stack([X, X * 0 + y - wide / 2 + .02, Z - .025], 1), np.stack([X, X * 0 + y + wide / 2 - .02, Z - .025], 1), .27, .05, (0, 0, 1), OAKG, seed + 5, 2, grain=5)]
def disc(r_, z, seed, hatch=None, w=.24, t=.06, beams=True, y0=None, y1=None, pal=OAKG, wide=None):
    """a floor of planks in a round room, its joists under it; hatch: x0, x1, y0, y1 left open"""
    y0, y1 = -r_ if y0 is None else y0, r_ if y1 is None else y1; n = int((y1 - y0) / w); A, B = [], []
    for i in range(n):
        y = y0 + (i + .5) * (y1 - y0) / n; c = math.sqrt(max(.01, r_ * r_ - min(abs(y), r_ - .02) ** 2)) if wide is None else wide(y); seg = [(-c, c)]
        if hatch and hatch[2] < y < hatch[3]: seg = [(-c, hatch[0]), (hatch[1], c)]
        for a, b in seg:
            if b - a > .08: A.append((a, y, z - t / 2)); B.append((b, y, z - t / 2))
    L = [bars(A, B, (y1 - y0) / n - .008, t, (0, 0, 1), pal, seed, 3)]
    if beams: X = [x for x in np.arange(-r_ + .5, r_ - .3, .95)]; c = [math.sqrt(r_ * r_ - x * x) if wide is None else wide(x) for x in X]; Y0 = [max(-q, y0) for q in c]; Y1 = [min(q, y1) for q in c]; L.append(bars([(x, a, z - t - .10) for x, a in zip(X, Y0)], [(x, b, z - t - .10) for x, b in zip(X, Y1)], .16, .20, (0, 0, 1), TARD, seed + 1, 2, grain=1))
    return L
def flights(r2, floors, back=None):
    """the stairs in a round tower: floor by floor, first along the front, then along the back, turn about; each ends a good step short of the wall. For each: which floor it comes to, x from and to, y, its breadth, the hatch it comes up through"""
    o = {}
    for i in range(1, len(floors)):
        if back is not None and floors[i - 1] < 6.9: continue
        s = 1 if i % 2 else -1; y = (-.43 * r2 * s) if back is None else (-1.55 if i % 2 else -.22); a, b = -s * .74 * r2, s * .42 * r2; w = min(.9, .30 * r2); k = min(abs(b - a) + .3, 2.0 * abs(b - a) / (floors[i] - floors[i - 1]) + .15); o[i] = (a, b, y, w, (*sorted((b, b - s * k)), y - w / 2 - .05, y + w / 2 + .05))
    return o
def tower(R_, th, floors, doors, seed, crown_='open', slits_=(), z0=DEEP, stairs=True, ivy_=None, var='plain', back=None):
    """a round tower about 0,0. floors: their heights, the last the open top; doors: (angle in degrees from the front, height, wide, spring over the floor); back: a half tower, open behind, its arc in degrees each way"""
    top = floors[-1]; low = [(math.radians(d) * R_, w) for d, z, w, _ in doors if z < 3]
    def ft(a, b):          # the foot does not spread where a door is
        k = 1.0
        for u, w in low: k = k * ss(w / 2 + .32, w / 2 + 1.5, np.abs((np.asarray(a, float) - u + math.pi * R_) % (2 * math.pi * R_) - math.pi * R_))
        return foot(np.asarray(b, float)) * k + .04 * (1 - k)
    O_ = lambda a, b, h: np.stack(np.broadcast_arrays(np.sin(np.asarray(a) / R_) * (R_ + ft(a, b) + h), -np.cos(np.asarray(a) / R_) * (R_ + ft(a, b) + h), np.asarray(b, float)), -1); r2 = R_ - th
    I_ = lambda a, b, h: np.stack(np.broadcast_arrays(np.sin(-np.asarray(a) / r2) * (r2 - h), -np.cos(np.asarray(a) / r2) * (r2 - h), np.asarray(b, float)), -1); T = lambda u, z, h: np.stack(np.broadcast_arrays(np.sin(np.asarray(u) / R_) * (R_ - HALF + h), -np.cos(np.asarray(u) / R_) * (R_ - HALF + h), np.asarray(z, float)), -1)
    A = math.pi if back is None else math.radians(back); H = [Hole(math.radians(d) * R_, w, z, z + s) for d, z, w, s in doors]; G = [Hole(-math.radians(d) * r2, w, z, z + s) for d, z, w, s in doors]; L = []; H1 = H + [o.shifted(-2 * math.pi * R_) for o in H if o.u > 3.0 * R_]; G1 = G + [o.shifted(2 * math.pi * r2) for o in G if o.u < -3.0 * r2]
    pals = [(FIELD, lambda a, b: b < .5 + .8 * noise(np.cos(a / R_) * 3 + seed, np.sin(a / R_) * 3))]; L.append(mason(O_, -A * R_, A * R_, z0, top - .24, seed, H1, pals=pals, weather=worn(0, top - .3, .55, .55, seed), big=1.25)); L.append(mason(I_, -A * r2, A * r2, -.2, top - .1, seed + 7, G1, big=2.1, warp=0, proud=(.01, .035), light=.96, nick=0) if not far_() else None)
    if far_() and back is not None: L.append(mason(I_, -A * r2, A * r2, -.2, top - .1, seed + 7, G1, big=2.6, warp=0, proud=(.01, .035), light=.96, nick=0))          # its front seen from behind: the whole town looks in there
    for o in H: L += [arch(O_, o, seed + 8 + int(o.u), .34), tunnel(O_, o, 0, th, seed + 9, big=1.6, nick=0) if not far_() else dark(O_, o.u - o.r, o.u + o.r, o.z0, o.top - .1, .01, '#3a332d')]
    for o in G: L.append(arch(I_, o, seed + 8 + int(o.u), .30, out_=(.03, .05)) if not far_() else None)
    L += [slit(O_, math.radians(d) * R_, z, seed=seed + i) for i, (d, z) in enumerate(slits_)]
    if not far_():          # seen from within: a deep slanting niche with the daylight at its end, stones round it
        for i, (d, z) in enumerate(slits_): m = -math.radians(d) * r2; L += [dark(I_, m - .17, m + .17, z, z + 1.05, .040, '#5d5446'), dark(I_, m - .045, m + .045, z + .10, z + .97, .046, '#d9d6c4'), cuboids(I_, [(m - .17 - w, m - .17, z + k * .35, z + k * .35 + .335, .062) for k, w in ((0, .26), (1, .16), (2, .24))] + [(m + .17, m + .17 + w, z + k * .35, z + k * .35 + .335, .062) for k, w in ((0, .17), (1, .27), (2, .15))] + [(m - .36, m + .36, z + 1.05, z + 1.27, .066), (m - .30, m + .30, z - .14, z, .075)], seed + 300 + i, LIME, .08)]
    n = int(round(2 * A * R_ / 2.0)); e = np.linspace(-A * R_, A * R_, n + 1); m = [(a + .38, b - .38) for a, b in zip(e[:-1], e[1:])]; c = crown(T, seed, -A * R_, A * R_, merl=m, wk=top, kerb=False, walk=False); w = worn(-9, top + 1, .75, .3, seed, .45); [w(q) for q in c]; L += c
    yb = None if back is None else -r2 * math.cos(A); FF = flights(r2, floors, back)
    for i, z in enumerate(floors):
        h = None
        if far_() and i < len(floors) - 1 and (back is None or not i): continue
        if far_(): k = np.arange(16) / 16 * 6.2832; q = Skin(np.stack([np.sin(k) * r2, np.maximum(-np.cos(k) * r2, -9) if yb is None else np.minimum(-np.cos(k) * r2, yb), k * 0 + z], 1), [(0, j, j + 1) for j in range(1, 15)]); q.n = np.tile(Z_, (16, 1)); q.c = np.tile(hx(OAKG[1]), (16, 1)); L.append(q)
        if far_() and back is not None and i: q = Skin(q.p - V(0, 0, .22), [t[::-1] for t in q.f]); q.n = np.tile(-Z_, (16, 1)); q.c = np.tile(hx(TARD[0]) * .7, (16, 1)); L.append(q)
        if far_(): continue
        if i in FF and stairs: a, b, y, w, h = FF[i]; L += flight(a, b, y, floors[i - 1] + .02, z, w, seed + i * 9)
        if i: L += disc(r2 + .05, z, seed + 20 + i, h, y1=yb)
        elif back is None: L.append(mason(lambda a, b, k: np.stack(np.broadcast_arrays(np.asarray(a, float), np.asarray(b, float), .03 + k), -1), -r2, r2, -r2, r2, seed + 30, keep=lambda x, y: np.hypot(x, y) < r2 - .05, pal=FLAG, big=1.8, warp=0, proud=(.004, .02), tilt=.02, back=False, plain=True, farstep=3) if not far_() else None)
    if ivy_: L.append(ivy(O_, math.radians(ivy_[0]) * R_, 0, ivy_[1], ivy_[2], seed + 4, int(ivy_[1] * ivy_[2] * 130)))
    if crown_ == 'cone': L += cone(R_ + .62, top + 2.05, R_ * 1.55, seed)
    return [q for q in L if q is not None]
def spire(n, A_, z, high, seed, pal=SHAKE, turn=0.0, posts=2.05, tip=True, w=.19, show=.30):
    """a pointed roof of n slopes, its eaves A_ from the middle of each side"""
    S = math.hypot(A_, high); C, K = A_ / S, high / S; T_ = math.tan(math.pi / n); L = []
    for i in range(n):
        q = i * 2 * math.pi / n + turn; N, U = V(math.sin(q), -math.cos(q), 0), V(math.cos(q), math.sin(q), 0)
        def at(t, b, h, N=N, U=U): t, b, h = np.broadcast_arrays(np.asarray(t, float), np.asarray(b, float), np.asarray(h, float)); d = A_ - b * C; u = (t * 2 - 1) * np.maximum(d, .01) * T_; return N * (d + h * K)[..., None] + U * u[..., None] + V(0, 0, 1) * (z + b * K + h * C)[..., None]
        L.append(shakes(at, 0, S - .12, lambda b: 2 * T_ * max(.02, A_ - b * C), seed + i, pal, w=w, show=show)); P = np.stack([N * A_ - U * A_ * T_, N * A_ + U * A_ * T_, V(0, 0, high - .05)]) + V(0, 0, z - .03); u = Skin(P, [(0, 1, 2)]); u.normals(); u.c = np.tile(hx('#4d4136'), (3, 1)); L.append(both_ways(u))
        e = N * A_ + U * A_ * T_; L.append(bar(e * 1.01 + V(0, 0, z + .05), e * .015 + V(0, 0, z + high + .05), .20, .07, unit(e + V(0, 0, .5 * A_)), TARD, seed + 40 + i, 6))          # the board over each ridge
        if posts: k = (A_ - 1.05) / A_; L.append(bar(e * k + V(0, 0, z - posts), e * k + V(0, 0, z + .3), .24, .24, N, TARD, seed + 60 + i, 2)); g = N * A_ - U * A_ * T_; L.append(bar(e * k + V(0, 0, z + .12), g * k + V(0, 0, z + .12), .22, .24, (0, 0, 1), TARD, seed + 80 + i, 3))
        if not far_(): f = np.linspace(-.8, .8, max(3, int(A_ * T_ * 2 / .9))); L.append(bars([N * (A_ - .06) + U * A_ * T_ * x + V(0, 0, z - .09) for x in f], [N * .12 + V(0, 0, z + high - .35) for x in f], .11, .12, (0, 0, 1), TARD, seed + 100 + i, 2, grain=0))
    if tip: L.append(lathe([(.20, z + high - .5), (.17, z + high - .05), (.06, z + high + .12), (.06, z + high + .7), (.20, z + high + .84), (.23, z + high + 1.0), (.13, z + high + 1.18), (.03, z + high + 2.1)], 8 if far_() else 12, hx('#4a4038')))
    return L
def cone(R_, z, high, seed, pal=SHAKE):
    """a pointed roof of shingles on posts between the merlons"""
    S = math.hypot(R_, high); C, K = R_ / S, high / S; at = lambda t, b, h: np.stack(np.broadcast_arrays(np.sin((np.asarray(t) * 2 - 1) * math.pi) * (R_ - np.asarray(b) * C + h * K), -np.cos((np.asarray(t) * 2 - 1) * math.pi) * (R_ - np.asarray(b) * C + h * K), z + np.asarray(b) * K + h * C), -1); L = [shakes(at, 0, S - .12, lambda b: 2 * math.pi * max(.02, R_ - b * C), seed, pal, w=.19, show=.30)]
    n = 24 if not far_() else 12; a = np.arange(n) / n * 6.2832; P = np.concatenate([np.stack([np.sin(a) * (R_ - .05), -np.cos(a) * (R_ - .05), a * 0 + z - .01], 1), [[0, 0, z + high - .06]]]); q = Skin(P, [((i + 1) % n, i, n) for i in range(n)]); q.normals(); q.c = np.tile(hx('#4d4136'), (len(P), 1)); L.append(both_ways(q))
    e_ = lathe([(R_ - .30, z), (R_ + .16 * C + .05 * K, z - .16 * K + .05 * C)], 48 if not far_() else 12, hx('#4d4136')); L.append(both_ways(e_))          # the underside of the lowest shingles
    a = (np.arange(8) + .5) / 8 * 6.2832; r1 = R_ - 1.05; L.append(bars(np.stack([np.sin(a) * r1, -np.cos(a) * r1, a * 0 + z - 2.05], 1), np.stack([np.sin(a) * r1, -np.cos(a) * r1, a * 0 + z + .25], 1), .20, .20, (0, 1, 0), TARD, seed, 2)); k = np.roll(a, -1); L.append(bars(np.stack([np.sin(a) * r1, -np.cos(a) * r1, a * 0 + z + .14], 1), np.stack([np.sin(k) * r1, -np.cos(k) * r1, a * 0 + z + .14], 1), .20, .22, (0, 0, 1), TARD, seed + 1, 2))
    L += [lathe([(.16, z + high - .45), (.13, z + high - .05), (.05, z + high + .10), (.05, z + high + .55), (.16, z + high + .66), (.18, z + high + .80), (.10, z + high + .95), (.02, z + high + 1.5)], 8 if far_() else 12, hx('#4a4038'))]
    if not far_(): a = np.arange(16) / 16 * 6.2832; L.append(bars(np.stack([np.sin(a) * (R_ - .06), -np.cos(a) * (R_ - .06), a * 0 + z - .06], 1), np.stack([np.sin(a) * .1, -np.cos(a) * .1, a * 0 + z + high - .25], 1), .10, .10, (0, 0, 1), TARD, seed + 2, 2, grain=0))
    return L
def stepped(seed, up=1):
    W0 = course(0); W = (lambda u, z, h: W0(u, z, h)); L = []
    for (u0, u1), wk in (((-3, 0), WALK if up > 0 else WALK + PER), ((0, 3), WALK + PER if up > 0 else WALK)):
        L.append(mason(outer(W), u0, u1, DEEP, wk - .24, seed, tooth=True, pals=[(FIELD, lambda a, b: b < .55 + .7 * noise(a * 1.1 + seed, 3.3))], weather=worn(0, wk - .3, .5, .55, seed))); L.append(mason(inner(W), -u1, -u0, DEEP, wk - .02, seed + 300, weather=worn(0, wk, .5, .35, seed + 5), long=(1.0, 2.2), cut=.3)); m = [(-2.62, -1.38), (-.66, -.03)] if u0 < 0 else [(.03, .66), (1.38, 2.62)]; c = crown(W, seed + (7 if u0 < 0 else 0), u0, u1, merl=m, slits=False, wk=wk); w = worn(-9, wk + 1, .8, .3, seed, .45); [w(q) for q in c]; L += c
    x = 0; s = -up          # the riser between the two, and the steps before it
    L.append(mason(lambda a, b, h: W(s * h, b, s * a) if s > 0 else W(s * h, b, -a), -HALF, HALF, WALK - .1, WALK + PER + 1.0, seed + 31, warp=0, keep=lambda a, b: (b < WALK + PER) | ((a if s > 0 else -a) > 1.02), back=False)); L.append(net(lambda a, b, h: W(s * h, b, s * a) if s > 0 else W(s * h, b, -a), -HALF, HALF, WALK - .1, WALK + PER, 1.5))
    for i in range(1, 6): L.append(cope(W, *sorted((s * .0, s * (i * .34))), -1.04, 1.02, WALK + PER - i * .25 - .16, seed + i, .16, .01, 1)); L.append(block(W, *sorted((s * .01, s * (i * .34 - .02))), -1.03, 1.02, WALK - .02, WALK + PER - i * .25 - .14, seed + 40 + i, 'r' if s > 0 else 'l', warp=0, back=not far_()))
    return L + ends_(W, WALK, seed)
def end(seed):
    W = course(0); L = [mason(outer(W), -3, 0, DEEP, WALK - .24, seed, tooth=False, weather=worn(0, WALK, .5, .5, seed)), mason(inner(W), 0, 3, DEEP, WALK - .02, seed + 300, weather=worn(0, WALK, .5, .35, seed))]
    g = lambda a, b, h: W(h, b, -np.asarray(a, float) * (1 + np.where(np.asarray(a) < 0, foot(np.asarray(b, float)), infoot(np.asarray(b, float))) / HALF)); L.append(mason(g, -HALF, HALF, DEEP, WALK - .24, seed + 9, big=1.3, weather=worn(0, WALK, .5, .5, seed)))
    c = crown(W, seed, -3, 0, merl=[(-2.62, -1.38), (-.62, 0)]); E = lambda u, z, h: W(np.asarray(h, float) - HALF - .02, z, -np.asarray(u, float)); c += crown(E, seed + 3, -1.7, 1.5, merl=[(-1.7, -.9), (-.2, .9)], slits=False, kerb=False, walk=False); w = worn(-9, PAR, .8, .3, seed, .45); [w(q) for q in c]; return L + c
def stairs_(seed):
    n = int((WALK + 1.5) / .25); r_, t = .25, .28; x1 = 4.0; XL = (WALK + 1.5) / r_ * t - x1 + .08; Y0, Y1 = HALF + .02, HALF + 1.62; X = lambda i: x1 - i * t; Z = lambda i: WALK - i * r_; L = []; line = lambda x: np.where(x > x1, WALK, WALK - np.ceil((x1 - x) / t - 1e-6) * r_); W = lambda u, z, h: np.stack(np.broadcast_arrays(np.asarray(u, float), -np.asarray(h, float), np.asarray(z, float)), -1)
    f = lambda a, b, h: np.stack(np.broadcast_arrays(-np.asarray(a, float), Y1 + .12 * ss(1.5, -1, np.asarray(b, float)) + h, np.asarray(b, float)), -1); L.append(mason(f, -5.2, XL, DEEP, WALK - .16, seed, keep=lambda a, b: b < line(-a) - .02, weather=worn(0, WALK, .55, .3, seed), back=False)); q = net(f, -5.2, XL, DEEP, WALK - .02, .28 if not far_() else .84, h=-.01); m = line(-q.a) + (.12 if not far_() else .3); q.p[:, 2] = np.minimum(q.p[:, 2], m); q.c = q.c * .85; L.append(q)
    L.append(mason(lambda a, b, h: np.stack(np.broadcast_arrays(5.2 + h, np.asarray(a, float), np.asarray(b, float)), -1), Y0 - .02, Y1, DEEP, WALK - .16, seed + 2, weather=worn(0, WALK, .5, .3, seed)))
    L.append(cope(W, x1, 5.24, -Y1 - .02, -Y0 + .5, WALK - .16, seed + 3, .16, .03, 2)); k = 1 if not far_() else 3
    for i in range(1, n, k): L.append(cope(W, X(i + k - 1) - .02, X(i - 1) + .03, -Y1 - .02, -Y0 + .02, Z(i) - .16, seed + i, .16 + (k - 1) * 0, .02, 1)); L.append(bar(W(X(i + k - 1), Z(i) - .30, -Y1 + .02), W(X(i + k - 1), Z(i) - .30, -Y0), .30 + .25 * (k - 1), .02, (-1, 0, 0), ['#9b907c'], i, rings=1, grain=0)) if not far_() else None
    return [q for q in L if q is not None]
def back_(R_, th, arc, floors, seed=0):
    """what shuts a half tower's open back: the two jambs of dressed stone, and rails of timber at each floor"""
    A = math.radians(arc); r2 = R_ - th; y = -math.cos(A) * R_; yi = -math.cos(A) * r2; x0, x1 = math.sin(A) * r2, math.sin(A) * R_; L = []; top = floors[-1]
    for s in (1, -1):
        def g(a, b, h, s=s): t = np.asarray(a, float); r = lerp(r2, R_, t) if s < 0 else lerp(R_, r2, t); return np.stack(np.broadcast_arrays(s * (math.sin(A) * r) - s * h * math.cos(math.pi - A) * 0, -math.cos(A) * r + h, np.asarray(b, float)), -1)
        k = th; L.append(mason(lambda a, b, h, g=g: g(np.asarray(a, float) / k, b, h), 0, k, DEEP, top + 1.0, seed + 71 + s, long=(1.4, 2.2), cut=.08, warp=0, tone=(.95, 1.06), tilt=.03))
    for z in floors[1:]:
        if far_(): L += [bar((-x0 - .1, yi + .02, z - .12), (x0 + .1, yi + .02, z - .12), .24, .30, (0, 0, 1), TARD, seed + 6)] + [bar((-x0, yi - .06, z + h), (x0, yi - .06, z + h), .10, .10, (0, 1, 0), OAKG, seed + 4) for h in (.55, 1.05)] + [bar((x, yi - .06, z), (x, yi - .06, z + 1.05), .10, .10, (0, 1, 0), OAKG, seed + 3) for x in (-x0 / 3, x0 / 3)]; continue
        p = [(-x0 + .05, yi - .06), (x0 - .05, yi - .06)]; n = 5; X = np.linspace(-x0 + .1, x0 - .1, n); L += [bars([(x, yi - .06, z) for x in X], [(x, yi - .06, z + 1.05) for x in X], .10, .10, (0, 1, 0), OAKG, seed + 3, 2, grain=1), bars([(-x0, yi - .06, z + h) for h in (.55, 1.05)], [(x0, yi - .06, z + h) for h in (.55, 1.05)], .08, .10, (0, 1, 0), OAKG, seed + 4, 3), bar((-x0 - .1, yi + .02, z - .16), (x0 + .1, yi + .02, z - .16), .24, .30, (0, 0, 1), TARD, seed + 6)]
    return L
def saddle(R_, z, seed, high=3.4, pal=SHAKE):
    """a roof of two slopes on posts, its gables boarded, over a tower's top"""
    x, y0, y1 = R_ + .45, -R_ - .45, R_ * .45; L = []; S = math.hypot(x, high); C, K = x / S, high / S
    for s in (1, -1):
        def at(t, b, h, s=s): t = np.asarray(t, float); yy = lerp(y0, y1, t) if s > 0 else lerp(y1, y0, t); return np.stack(np.broadcast_arrays(s * (x - np.asarray(b) * C + h * K), yy, z + np.asarray(b) * K + h * C), -1)
        L.append(shakes(at, 0, S, lambda b: y1 - y0, seed + s, pal, w=.19, show=.30)); q = net(lambda a, b, h: at(a, b, h - .03), 0, 1, 0, S, 9, c='#4d4136'); L.append(both_ways(q))
        if not far_(): Y = np.linspace(y0 + .2, y1 - .2, 8); L.append(bars([(s * (x - .1), y, z - .08) for y in Y], [(s * .05, y, z + high - .12) for y in Y], .11, .14, (0, 0, 1), TARD, seed + 3 + s, 2, grain=0))
        L.append(bar((s * (x - .85), y0 + .3, z - .02), (s * (x - .85), y1 - .2, z - .02), .2, .22, (0, 0, 1), TARD, seed + 5)); L.append(bars([(s * (x - .95), y, z - 2.0) for y in (-1.55, y1 - .3)], [(s * (x - .95), y, z) for y in (-1.55, y1 - .3)], .2, .2, (0, 1, 0), TARD, seed + 6, 2))
    for y, sg in ((y0 + .22, -1), (y1 - .2, 1)):
        X = np.arange(-x + .55, x - .4, .24); L.append(bars([(q, y, z - .05) for q in X], [(q, y, z + high * (1 - abs(q) / x) - .10) for q in X], .23, .05, (0, sg, 0), OAKG, seed + 8, 2))
        for s in (1, -1): L.append(bar((s * (x + .06), y + sg * .22, z - .10), (-s * .10, y + sg * .22, z + high + .16), .05, .24, (0, sg, 0), TARD, seed + 9) if False else bar((s * (x + .06), y + sg * .24, z - .06), (-s * .12, y + sg * .24, z + high + .14), .26, .05, (0, sg, 0), TARD, seed + 9))
    L.append(bar((0, y0 - .05, z + high + .06), (0, y1 + .05, z + high + .06), .26, .10, (0, 0, 1), TARD, seed + 10)); return L
PL_ = lambda x0, y0, sg=1: (lambda a, b, h: np.stack(np.broadcast_arrays(x0 + sg * np.asarray(a, float), y0 - sg * h, np.asarray(b, float)), -1))          # a flat face looking toward -y (sg 1) or +y (-1)
SD_ = lambda x0, y0, sg=1: (lambda a, b, h: np.stack(np.broadcast_arrays(x0 + sg * h, y0 + sg * np.asarray(a, float), np.asarray(b, float)), -1))          # looking toward +x (sg 1) or -x
UP_ = lambda z: (lambda a, b, h: np.stack(np.broadcast_arrays(np.asarray(a, float), np.asarray(b, float), z + h), -1))
def cobbles(x0, x1, y0, y1, z, seed, big=.85, keep=None): return mason(UP_(z), x0, x1, y0, y1, seed, pal=['#a29b8f', '#948e84', '#aea596', '#8a857d', '#a3978a'], big=big, long=(.9, 1.5), cut=.34, proud=(.004, .030), tilt=.05, warp=0, plain=True, farstep=2 if keep is None else .5, keep=keep, trim=keep is not None, step=.42 if keep is None else .22, nick=0, dirt=.62)
def way(o, y0, y1, seed, ring=.46, orders=2):
    """a passage's arch seen from without: wedges in two orders, the inner one set back; its lining"""
    F = PL_(0, y0); L = [arch(F, o, seed, ring, out_=(.07, .12))]
    if orders > 1: big = Hole(o.u, o.r * 2 + ring * 2.0 + .10, o.z0, o.zs); L.append(arch(F, big, seed + 1, .30, out_=(.13, .19), jambs=False, light=1.0, key=False))
    return L + [tunnel(F, o, 0, y1 - y0, seed + 2, big=1.35, plain=True, nick=.3)]
GF = [0, 3.5, 7.0, 10.6, 13.6]
def gate(seed):
    """the great gate, 18 m along the wall's middle line: two round towers, a vaulted way 4.2 m wide between them, a chamber over it on the walk's height"""
    o = Hole(0, 4.2, 0, 3.3); Yf, Yb, Ht = -2.7, 3.0, 10.6; w = worn(0, Ht, .55, .5, seed); L = []; F, B = PL_(0, Yf), PL_(0, Yb, -1); lo = [Hole(0, 4.2, 0, 3.3)]; Lf, Lb = [lights(u, 7.75, .5, 1.15)[0] for u in (-1.55, 1.55)], lights(0, 7.7, .6, 1.2, True)
    L.append(mason(F, -3.4, 3.4, DEEP, Ht - .24, seed, lo + Lf, weather=w)); L.append(mason(B, -3.5, 3.5, DEEP, Ht - .02, seed + 1, lo + Lb, weather=w)); L += way(o, Yf, Yb, seed + 2); L.append(arch(B, o, seed + 5, .46, out_=(.07, .12)))
    for s in (1, -1): L.append(mason(SD_(3.5 * s, 0, s), *sorted((s * 1.1, s * Yb)), DEEP, Ht - .02, seed + 7 + s, weather=w))
    L.append(cobbles(-2.1, 2.1, Yf - .4, Yb + .4, .04, seed + 9))
    for o in Lf: L += window(F, [o], seed + 10)
    L += window(B, Lb, seed + 12)
    L.append(cuboids(F, [(-1.0, 1.0, 6.15, 6.36, .14)], seed + 13, LIME, .05))          # the ledge the banner hangs under
    W = lambda u, z, h: np.stack(np.broadcast_arrays(np.asarray(u, float), Yf + HALF - np.asarray(h, float), np.asarray(z, float)), -1); c = crown(W, seed + 14, -3.0, 3.0, wk=Ht, kerb=False, walk=False)
    W2 = lambda u, z, h: np.stack(np.broadcast_arrays(-np.asarray(u, float), Yb - HALF + np.asarray(h, float), np.asarray(z, float)), -1); c += crown(W2, seed + 15, -3.4, 3.4, wk=Ht, kerb=False, walk=False, slits=False, merl=[(-3.0, -1.76), (-.62, .62), (1.76, 3.0)]); cw = worn(-9, Ht + 1, .75, .3, seed, .45); [cw(q) for q in c]; L += c
    L.append(mason(UP_(Ht), -3.4, 3.4, Yf + 1.0, Yb - .4, seed + 16, pal=FLAG, big=1.7, warp=0, proud=(.004, .018), tilt=.02, cut=.12, plain=True, farstep=4))
    if not far_():          # the chamber: its floor, its walls, its beams, the windlass
        y0, y1 = Yf + 1.05, Yb - .95; L.append(bars([(x, y0, 6.97) for x in np.arange(-2.9, 3.0, .29)], [(x, y1, 6.97) for x in np.arange(-2.9, 3.0, .29)], .28, .06, (0, 0, 1), OAKG, seed + 17, 4)); q = dict(big=1.9, warp=0, nick=0, proud=(.01, .035), light=.96)
        L += [mason(PL_(0, y0, -1), -3.0, 3.0, 7.0, 10.4, seed + 18, **q), mason(PL_(0, y1), -3.0, 3.0, 7.0, 10.4, seed + 19, **q), bars([(-3.0, y, 10.25) for y in np.linspace(y0 + .2, y1 - .2, 6)], [(3.0, y, 10.25) for y in np.linspace(y0 + .2, y1 - .2, 6)], .22, .26, (0, 0, 1), TARD, seed + 20, 3), bars([(x, y0, 10.42) for x in np.arange(-2.8, 3.0, .5)], [(x, y1, 10.42) for x in np.arange(-2.8, 3.0, .5)], .49, .05, (0, 0, -1), OAKG, seed + 21, 2)]
        L += [log((-1.3, .2, 7.95), (1.3, .2, 7.95), .17, .17, '#7d6a54', seed, 12, 6), *[bar((s * 1.42, .2, 7.0), (s * 1.42, .2, 8.25), .20, .24, (0, 1, 0), TARD, 3) for s in (1, -1)], *[bar((s * .95 + dx * .62, .2 + dy * .62, 7.95 + dz * .62), (s * .95 - dx * .62, .2 - dy * .62, 7.95 - dz * .62), .06, .06, (1, 0, 0), OAKG, 4) for s in (1, -1) for dx, dy, dz in ((0, .7, .7), (0, .7, -.7))]]; L += [lathe([(.185, 0), (.20, .02), (.20, .30), (.185, .32)], 12, hx('#a38a5e'), bump=lambda A, z: .03 * np.sin(z * 120))]; L[-1].p = (L[-1].p @ rot(0, math.pi / 2, 0).T) + V(-.25, .2, 7.95); L[-1].normals()
    for s in (1, -1):
        d = [(180, 0, 1.2, 1.75), (90 * s, 7, 1.15, 1.6), (-90 * s, 7, 1.15, 1.6), (-90 * s, 10.6, 1.15, 1.6)]; T = tower(3.6, 1.2, GF, d, seed + 40 + s * 7, 'open', [(-s * 18, 1.6), (s * 40, 1.6), (s * 15, 4.7), (-s * 25, 8.0), (s * 35, 8.0), (0, 11.5), (s * 50, 11.5)]); L += moved(T, 6.25 * s, -1.25)
    return L
def leaf(seed, state=0, w=2.12, high=5.35, spring=3.3, flip=False):
    """one leaf of the great gate, hung at x 0 and reaching to w, its outer side toward -y: oak plank over plank, iron straps, studs. state 0 whole, 1 cracked, 2 broken in"""
    R = rs(seed); L = []; n = 7; e = np.linspace(.02, w, n + 1); r_ = 2.1; top = lambda x: spring + math.sqrt(max(0, r_ * r_ - (r_ - min(x, r_)) ** 2)) - .04; mid, rag = 1.75, lambda x: 0
    A, B, A2, B2, W_ = [], [], [], [], []
    for i in range(n):
        x = (e[i] + e[i + 1]) / 2; t = min(top(e[i] + .02), top(e[i + 1] - .02)) if i else top(e[1]) - .3; gap = state == 2 and i >= 2; j = R.uniform(-.25, .25)
        if gap: a, b = mid - .75 + j, mid + .95 + R.uniform(-.3, .3); A += [(x, 0, .06), (x, 0, b)]; B += [(x, 0, a), (x, 0, t)]; W_ += [e[i + 1] - e[i] - .008] * 2
        else: A.append((x, 0, .06)); B.append((x, 0, t)); W_.append(e[i + 1] - e[i] - .008)
    L.append(bars(A, B, np.array(W_), .075, (0, -1, 0), OAKG if state < 2 else OAKG, seed, 6, wob=.004, grain=4, end='#b99a70' if state else None))
    for z in (.45, 1.75, 3.05, 4.15):          # the ledges behind, the straps before
        x1 = w - .05 if z < 3.4 else w - .02; cut = state == 2 and 1.0 < z < 2.7; L.append(bar((.05, .075, z), ((.85 if cut else x1), .075, z), .24, .08, (0, 1, 0), OAKG, seed + int(z * 9), 4)); x2 = (.95 if cut else w * .92); L.append(bar((-.06, -.046, z), (x2, -.046 - (.10 if cut else 0), z + (.12 if cut else 0)), .10, .016, (0, -1, 0), [IR], seed + int(z * 7), rings=4, grain=0, tone=(.95, 1.05)))
        if not far_(): L += [stud((x, -.054, z), (0, -1, 0), .026, .022, '#5b5d62') for x in np.arange(.12, x2 - .05, .26)] + [log((0, -.02, z - .12), (0, -.02, z + .12), .05, .05, IR, 5, 8, 1, 0, end=IR)]
    if not far_(): L += [stud((x, -.040, z), (0, -1, 0), .020, .018, '#55575c') for x in np.arange(.2, w, .29) for z in (.95, 1.25, 2.25, 2.55, 3.5) if not (state == 2 and x > .55 and z < 3) and z < top(x) - .2]
    L.append(bar((.35, .10, .55), (w - .2, .10, 1.65), .18, .06, (0, 1, 0), OAKG, seed + 31, 4)) if state < 2 else None
    if state == 1 and not far_():          # cracks from the ram's blows, a sprung plank
        for x, z, l, k in ((1.0, 1.7, .9, 1), (1.25, 1.5, .7, -1), (.8, 2.1, .6, -1), (1.5, 1.9, .8, 1), (1.1, 1.2, .5, 1)): p = [V(x + q * k * .10 + R.uniform(-.03, .03), -.0415, z + (q - .5) * l) for q in np.linspace(0, 1, 6)]; L.append(strip(p, [.002, .030, .036, .022, .002], [.002] * 5, (0, -1, 0), '#1d1714', 10))
        for x, z in ((1.05, 1.62), (1.4, 1.78), (.9, 1.95)): a = R.uniform(0, 6); L.append(bar((x, -.05, z), (x + .20 * math.cos(a), -.16, z + .22 * math.sin(a)), .05, .018, (0, -1, 0), ['#c09a68'], int(z * 99), 2, grain=0, wob=.01))
    if state == 2 and not far_():          # splinters round the hole
        for i in range(16): x = R.uniform(.72, w - .05); up = R.rand() < .5; z = mid - .70 + R.uniform(-.15, .15) if up else mid + .9 + R.uniform(-.2, .2); L.append(bar((x, R.uniform(-.03, .03), z - (.2 if up else -.2)), (x + R.uniform(-.08, .08), R.uniform(-.02, .22), z + (1 if up else -1) * R.uniform(.05, .28)), R.uniform(.03, .08), .02, (0, -1, 0), ['#c09a68', '#b08a5a'], i, 2, grain=0, wob=.01))
    if flip:
        for q in L:
            if q is None: continue
            if q.n is None: q.normals()
            q.p = q.p * V(-1, 1, 1); q.n = q.n * V(-1, 1, 1); q.f = q.f[:, ::-1]
    return L
def grate(w, high, seed, step=.42):
    """the iron-shod grating that hangs in the way: its foot at 0, points down"""
    X = np.linspace(-w / 2 + .10, w / 2 - .10, int(round(w / step)) + 1); L = [bars([(x, 0, .22) for x in X], [(x, 0, high) for x in X], .11, .10, (0, -1, 0), TARD, seed, 3), bars([(-w / 2, -.055, z) for z in np.arange(.55, high, .52)], [(w / 2, -.055, z) for z in np.arange(.55, high, .52)], .11, .06, (0, -1, 0), TARD, seed + 1, 4)]
    L += [lathe([(.002, 0), (.045, .13), (.075, .26), (.070, .34)], 6, hx('#4a4c50'), ) for x in X] if not far_() else []
    for q, x in zip(L[2:], X): q.p += V(x, 0, 0)
    if not far_(): L += [stud((x, -.085, z), (0, -1, 0), .024, .02, '#5a5c61') for x in X for z in np.arange(.55, high, .52)]
    return L
def fields(lie, P, seed, th=.008):
    """cloth sewn of clean fields: each has corners of its own along the seams, so that no colour runs into the next. lie(u, v): where it hangs; P: (u0, u1, v0, v1, colour), v0 and v1 numbers or made from u"""
    L = []; g = lambda f, u: f(u) if callable(f) else f; k = 1 if not far_() else 2.4
    for u0, u1, v0, v1, c in P:
        us = sorted({*np.linspace(u0, u1, max(2, int(round((u1 - u0) * 12 / k)) + 1)).round(5), *([.5] if u0 < .5 < u1 else [])}); long = max(g(v1, u) - g(v0, u) for u in us); n = max(2, int(round(long * 26 / k)) + 1)
        Q = np.array([[lie(u, g(v0, u) + (g(v1, u) - g(v0, u)) * t) for t in np.linspace(0, 1, n)] for u in us]); K = np.array([[hx(c) * (.95 + .09 * noise(u * 5 + seed, t * long * 9)) for t in np.linspace(0, 1, n)] for u in us]); L.append(sheet(Q, K.reshape(-1, 3), th))
    return L
def banner(seed, c=('#34506e', '#d8c28a')):
    """the town's cloth, hung from a pole: 1.5 by 2.6 m, its top at 0"""
    lie = lambda u, v: V(-.75 + 1.5 * u, -.03 - .055 * v * math.sin(u * 9 + v * 3), -.06 - 2.5 * v); tip = lambda u: .94 + .10 * (1 - abs(u * 2 - 1)); hem = lambda u: tip(u) - .055
    L = fields(lie, [(0, .10, 0, tip, c[1]), (.90, 1, 0, tip, c[1]), (.10, .90, 0, .05, c[1]), (.10, .90, .05, hem, c[0]), (.10, .90, hem, tip, c[1])], seed) + [log((-.88, -.02, 0), (.88, -.02, 0), .035, .03, '#6b5440', seed, 8, 2)]
    if True:          # from afar too: a town is known by its sign
        at = lambda u, v: V(-.75 + 1.5 * u, -.050 - .055 * v * math.sin(u * 9 + v * 3), -.06 - 2.5 * v)          # a ship with a striped sail, sewn on
        for pts, w in (([(.22, .62), (.32, .70), (.50, .725), (.68, .70), (.78, .62)], .10), ([(.50, .70), (.50, .28)], .035), ([(.30, .32), (.70, .32)], .03)): L.append(ribbon([at(*np.array(pts[0]) * (1 - t) + np.array(pts[-1]) * t) if len(pts) == 2 else at(*spline(np.array([(a, b, 0) for a, b in pts], float), t)[:2]) for t in np.linspace(0, 1, 12)], w, np.full(12, .010), c[1], (0, -1, 0)))
        for k in range(4): u = .335 + k * .11; L.append(ribbon([at(u + .01 * math.sin(t * 3), .335 + .23 * t) for t in np.linspace(0, 1, 6)], .115, np.full(6, .008), ['#a5432f', '#e4d9bd'][k % 2], (0, -1, 0)))
    return L
def postern(seed, w, spring, over=False, ln=6, z0=0.0, var='plain'):
    W = course(0); O_, I_ = outer(W), inner(W); o = Hole(0, w, z0, spring); e = ln / 2; ft = lambda a, b: foot(b) * ss(w / 2 + .4, w / 2 + 1.6, np.abs(np.asarray(a, float))) + .05; O2 = lambda a, b, h: W(a, b, HALF + ft(np.asarray(a, float), np.asarray(b, float)) + h); hz = [o] if z0 < 0 else [Hole(0, w, z0, spring)]
    L = [mason(O2, -e, e, DEEP - (1.5 if z0 < 0 else 0), WALK - .24, seed, hz, tooth=True, pals=[(FIELD, lambda a, b: b < .55 + .7 * noise(a * 1.1 + seed, 3.3))], weather=worn(0, WALK - .3, .5, .55, seed)), mason(I_, -e, e, DEEP, WALK - .02, seed + 300, hz, weather=worn(0, WALK, .5, .35, seed + 5), long=(1.0, 2.2), cut=.3)]
    L += [arch(O2, o, seed + 2, .42, out_=(.07, .12)), arch(I_, o, seed + 3, .36, out_=(.05, .09)), tunnel(O2, o, 0, 3.12, seed + 4, big=1.3, plain=True)]
    if w > 2.6: L.append(arch(O2, Hole(0, w + .94, z0, spring), seed + 6, .28, out_=(.13, .19), jambs=False, key=False))
    if z0 >= 0: L.append(cobbles(-w / 2, w / 2, -HALF - .5, HALF + .3, .04, seed + 5, .75))
    n = int(ln / 2); m = [(-e + i * 2 + .38, -e + i * 2 + 1.62) for i in range(n)]; c = crown(W, seed, -e, e, merl=m) if not over else crown(W, seed, -e, e, merl=[], slits=False); q = worn(-9, PAR, .8, .3, seed, .45); [q(k) for k in c]; L += c; L += ends_(W, WALK, seed) if ln == 6 else []
    return L
def rider(seed, z0=PAR - .3, z1=11.2, pal=TILE):
    """a saddle tower: a room astride the walk, stepped gables to the field and to the city, tiles on its two slopes"""
    x, y0, y1 = 2.75, -1.86, 1.95; L = []; q = dict(weather=worn(0, z1, .4, .5, seed)); F, B = PL_(0, y0), PL_(0, y1, -1); hi = 3.1; line = lambda a: z1 + hi * (1 - np.abs(a) / x); H = [Hole(0, 1.15, WALK, WALK + 1.6)]
    for at, n in ((F, 1), (B, 2)):
        H2 = lights(0, z1 - .55, .5, 1.1, True); zz = z0 if n == 1 else WALK - .05; g = lambda a: z1 + .30 + np.floor((x + .1 - np.abs(a)) / .55) * .62; L.append(mason(at, -x, x, zz, z1 + hi + .5, seed + n, H2, keep=lambda a, b: b < g(a) - .10, back=False, **q)); k = net(at, -x, x, zz, z1 + hi + .5, .55 if not far_() else 1.1, H2, h=0); k.p[:, 2] = np.minimum(k.p[:, 2], g(np.clip(np.abs(k.a), 0, x - .05)) + .02); k.c *= .85; L.append(k)
        L += window(at, H2, seed + n) + ([slit(at, u, WALK + 1.35, seed=seed) for u in (-1.6, 0, 1.6)] if n == 1 else [])
        for i in range(5): a = x + .1 - i * .55; L += [cope(PL_W(at), *sorted((s * (a - .55), s * a)), -.42, .06, z1 + .30 + (i) * .62 - .02, seed + i, .12, .05, 1) for s in (1, -1)]
        L.append(mason(PL_(0, y0 + .42, -1) if n == 1 else PL_(0, y1 - .42), -x, x, z1 - .3, z1 + hi + .5, seed + n + 4, keep=lambda a, b: b < g(a) - .10, big=1.3, back=False, warp=0)) if not far_() else None
    for s in (1, -1):
        S_ = SD_(s * x, 0, s); L.append(mason(S_, *sorted((s * y0, s * y1)), WALK - .05, z1, seed + 6 + s, H, **q)); L.append(arch(S_, H[0], seed + 8, .28)); C = math.hypot(x, hi); c, k = x / C, hi / C
        def at(t, b, h, s=s): t = np.asarray(t, float); yy = lerp(y0 + .40, y1 - .40, t) if s > 0 else lerp(y1 - .40, y0 + .40, t); return np.stack(np.broadcast_arrays(s * (x + .28 - np.asarray(b) * c + h * k), yy, z1 - .30 + np.asarray(b) * k + h * c), -1)
        L.append(tiles(at, 0, C + .36, lambda b: y1 - y0 - .8, seed + s, pal)); u = net(lambda a, b, h: at(a, b, h - .02), 0, 1, 0, C + .3, 9, c='#4d4136'); L.append(both_ways(u)); L.append(mason(SD_(s * (x - .55), 0, -s), *sorted((-s * (y0 + .4), -s * (y1 - .4))), WALK, z1 - .1, seed + 12 + s, H, big=1.7, warp=0, nick=0)) if not far_() else None
    if not far_(): L.append(bars([(-x + .5, y, z1 - .12) for y in np.arange(y0 + .6, y1 - .2, .30)], [(x - .5, y, z1 - .12) for y in np.arange(y0 + .6, y1 - .2, .30)], .29, .05, (0, 0, 1), OAKG, seed + 14, 3)); L.append(mason(PL_(0, y0 + .5, -1), -x + .5, x - .5, WALK, z1 - .1, seed + 15, big=1.7, warp=0, nick=0)); L.append(mason(PL_(0, y1 - .5), -x + .5, x - .5, WALK, z1 - .1, seed + 16, big=1.7, warp=0, nick=0)); L.append(mason(UP_(WALK), -x, x, y0 + .4, y1 - .4, seed + 17, pal=FLAG, big=1.7, warp=0, tilt=.02, back=False))
    L.append(bar((0, y0 + .35, z1 + hi + .16), (0, y1 - .35, z1 + hi + .16), .34, .12, (0, 0, 1), TILE, seed + 18, 6, grain=0)); return L
def PL_W(at): return lambda u, z, h: at(u, z, h)
FL = [0, 3.5, 7.0, 9.7, 12.4]
def told(name, f, **o):
    if want(name): r = Row(name); r.update(kind='wall', **o); f(r); keep(r)
def arc_(bend, u, h): return course(bend)(np.array([u]), np.array([0.]), np.array([h]))[0][:2]
def run(r, bend=0.0, u0=-3.0, u1=3.0, wk=None, solid=True, z0=DEEP, breast=True):
    """a stretch of common wall: its body, its breastwork, its kerb, the walk between them"""
    wk = WALK if wk is None else wk
    n = max(1, int(math.ceil(abs(bend) * (u1 - u0) / 6 / 7.6))); e = np.linspace(u0, u1, n + 1)
    for a, b in zip(e[:-1], e[1:]):
        if solid: r.wall(*arc_(bend, a, .10), *arc_(bend, b, .10), 1.60, z0, wk)
        if breast: r.wall(*arc_(bend, a, 1.36), *arc_(bend, b, 1.36), .34, wk, wk + 1.92)
        r.stand([arc_(bend, a, 1.02), arc_(bend, b, 1.02), arc_(bend, b, -1.5), arc_(bend, a, -1.5)], wk)
def stairs_row(r):
    x = lambda z: 4.0 - (WALK - z) / .25 * .28; r.stand([(x(-1.5), 1.5), (x(-1.5), 3.12), (4.0, 3.12), (4.0, 1.5)], [-1.5, -1.5, WALK, WALK]); r.box(4.0, 5.24, 1.4, 3.12, WALK)
    for a in np.arange(4.0 - 1.2 * int((WALK + .6) / .25 * .28 / 1.2 + .5), 4.0, 1.2): r.wall(a, 2.32, min(a + 1.2, 5.2), 2.32, .78, DEEP, WALK - (4.0 - a) / .28 * .25 - .3)
    r.wall(4.0, 2.32, 5.2, 2.32, .78, DEEP, WALK - .1)
def floor_row(r, c, ya, yb, hole, z, cx=0.0, cy=0.0):
    """a floor as wide as c(y) at y, from ya to yb, round its hatch"""
    for y0, y1, x0, x1 in ([(ya, yb, -99, 99)] if hole is None else [(ya, hole[2], -99, 99), (hole[2], hole[3], -99, hole[0]), (hole[2], hole[3], hole[1], 99), (hole[3], yb, -99, 99)]):
        e = np.linspace(y0, y1, 6 if y1 - y0 > 1.5 else 3); k = [c(y) for y in e]; P = [(max(-v, x0), y) for v, y in zip(k, e)] + [(min(v, x1), y) for v, y in list(zip(k, e))[::-1]]
        if max(p[0] for p in P) - min(p[0] for p in P) > .15: r.stand([(cx + x, cy + y) for x, y in P], z)
def turret(r, R_, th, floors, doors, cx=0.0, cy=0.0, back=None):
    """a round tower's ring of wall in sixteen pieces, its doors left open, its floors with their hatches, its stairs"""
    r2 = R_ - th; m = R_ - th / 2; k = m / math.cos(math.pi / 16); top = floors[-1]
    for i in range(16):
        d = i * 22.5 - (360 if i > 8 else 0)
        if back is not None and abs(d) > back + 12: continue
        a, b = math.radians(d - 11.25), math.radians(d + 11.25); P = (cx + math.sin(a) * k, cy - math.cos(a) * k, cx + math.sin(b) * k, cy - math.cos(b) * k); z = DEEP
        for q in sorted([q for q in doors if min(abs(q[0] - d), 360 - abs(q[0] - d)) < 13], key=lambda q: q[1]): r.wall(*P, th / 2, z, q[1]) if q[1] > z + .1 else None; z = q[1] + q[3] + q[2] / 2
        r.wall(*P, th / 2, z, top + 1.92)
        if d % 45 == 0 and abs(d) < 180: a = math.radians(d); r.wall(cx + math.sin(a) * (R_ + .1) - math.cos(a) * 1.6, cy - math.cos(a) * (R_ + .1) - math.sin(a) * 1.6, cx + math.sin(a) * (R_ + .1) + math.cos(a) * 1.6, cy - math.cos(a) * (R_ + .1) + math.sin(a) * 1.6, .35, DEEP, 1.6) if not any(q[1] < 3 and abs(q[0] - d) < 46 for q in doors) else None
    yb = r2 if back is None else -r2 * math.cos(math.radians(back)); FF = flights(r2, floors, back)
    for i, z in enumerate(floors):
        if back is not None and i == 0: continue
        hole = None
        if i in FF: a, b, y, w, hole = FF[i]; r.stand([(cx + a, cy + y - w / 2), (cx + a, cy + y + w / 2), (cx + b, cy + y + w / 2), (cx + b, cy + y - w / 2)], [floors[i - 1], floors[i - 1], z, z])
        floor_row(r, lambda y: math.sqrt(max(0, (r2 + .1) ** 2 - y * y)), -r2, yb, hole, z, cx, cy)
    for d, z, w, s in doors: a = math.radians(d); n, t = V(math.sin(a), -math.cos(a), 0), V(math.cos(a), math.sin(a), 0); C = V(cx, cy, 0); r.stand([tuple((C + n * h + t * u)[:2]) for h, u in ((r2 - .2, -w / 2), (R_ + (.75 if z < 1 else .15), -w / 2), (R_ + (.75 if z < 1 else .15), w / 2), (r2 - .2, w / 2))], z)
def gate_row(r):
    for s in (1, -1):
        turret(r, 3.6, 1.2, GF, [(180, 0, 1.2, 1.75), (90, 7, 1.15, 1.6), (-90, 7, 1.15, 1.6), (-90 * s, 10.6, 1.15, 1.6)], 6.25 * s, -1.25); r.wall(2.8 * s, -2.7, 2.8 * s, 3.0, .70, DEEP, WALK); r.wall(3.0 * s, 1.1, 3.0 * s, 3.0, .5, WALK, 10.6)
    r.wall(-3.4, -2.2, 3.4, -2.2, .5, WALK, 12.5); r.wall(-3.4, 2.5, 3.4, 2.5, .5, WALK, 12.5); r.wall(-2.1, -2.2, 2.1, -2.2, .5, 5.4, WALK); r.wall(-2.1, 2.5, 2.1, 2.5, .5, 5.4, WALK)
    r.box(-2.1, 2.1, -3.1, 3.4, .04); r.box(-3.0, 3.0, -1.7, 2.05, WALK); r.box(-3.4, 3.4, -1.7, 2.1, 10.6)
    r['gates'] = [dict(shape='city_gateLeafL', broken=['city_gateLeafL_cracked', 'city_gateLeafL_broken'], x=-2.1, y=.04, z=.95, w=2.1, h=5.3, open=80.0), dict(shape='city_gateLeafR', broken=['city_gateLeafR_cracked', 'city_gateLeafR_broken'], x=2.1, y=.04, z=.95, w=2.1, h=5.3, open=-80.0)]; r['grate'] = dict(shape='city_gateGrate_1', x=0.0, z=2.0, down=.04, up=3.95, w=4.2); r['pass'] = dict(x0=-2.1, x1=2.1, z0=-3.0, z1=2.7, y=.04, high=5.4); r.put('things', 0, -2.92, 6.2, 0, n='city_banner_1')
def small(w, spring, ln=6.0, z0=.04, over=False):
    def f(r):
        e = ln / 2; t = spring + w / 2
        for s in (1, -1): r.wall(s * w / 2, -.10, s * e, -.10, 1.60, DEEP, WALK)
        r.wall(-w / 2, -.10, w / 2, -.10, 1.60, t - .1, WALK); run(r, 0, -e, e, solid=False, breast=not over); r['pass'] = dict(x0=-w / 2, x1=w / 2, z0=-1.6, z1=1.8, y=z0, high=t)
        if z0 > 0: r.box(-w / 2, w / 2, -1.9, 1.9, z0)
        if over: r.wall(-2.75, -1.6, 2.75, -1.6, .3, WALK, 11.2); r.wall(-2.75, 1.7, 2.75, 1.7, .25, WALK, 11.2); [r.wall(s * 2.5, y0, s * 2.5, y1, .27, WALK, 11.2) for s in (1, -1) for y0, y1 in ((-1.86, -.6), (.6, 1.95))]
    return f
def step_row(r, up):
    lo, hi = (WALK, WALK + PER); run(r, 0, *((-3, 0) if up > 0 else (0, 3)), lo); run(r, 0, *((0, 3) if up > 0 else (-3, 0)), hi); a, b = (0, -1.7 * up); r.stand([(a, -1.02), (b, -1.02), (b, 1.04), (a, 1.04)], [hi, lo, lo, hi])

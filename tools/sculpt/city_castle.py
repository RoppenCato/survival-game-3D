"""blender -b --factory-startup -P tools/sculpt/city_castle.py -- <work>/city_castle [names] : the jarl's castle at the top of the town (Angus, GD's order E2, 2026-12-29: "many-sided, never a box").
Its walls are the town's (city_stone.py) with the walk at 10 m; an eight-sided keep, the gatehouse with a roof, two towers. The hall and the other houses within: city_hall.py. The front toward -y."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import city_stone as S
from city_house import *
S.heights(10.0); DEEP = S.DEEP; WK = 10.0
# --- walls
KINDS = [('city_castleWall_1', 0, 1003, 'plain', ()), ('city_castleWall_2', 0, 1019, 'moss', ()), ('city_castleWall_3', 0, 1033, 'ivy', ()), ('city_castleWallOut30_1', 30, 1049, 'plain', ()), ('city_castleWallOut30_2', 30, 1061, 'patch', ()), ('city_castleWallIn30_1', -30, 1075, 'plain', ())]
for n, b, s, v, br in KINDS: both(n, lambda: S.length(b, s, v, br), .12, None); S.told(n, lambda r: S.run(r, b), len=6.0, bend=float(b), walk=WK)
for n, up, s in (('city_castleWallStepR_1', 1, 1091), ('city_castleWallStepL_1', -1, 1103)): both(n, lambda: S.stepped(s, up), .12, None); S.told(n, lambda r: S.step_row(r, up), len=6.0, bend=0.0, walk=WK, rise=S.PER * up)
both('city_castleStairs_1', lambda: S.stairs_(1117), .12, None); S.told('city_castleStairs_1', S.stairs_row, len=15.0)
# --- towers over the joints: a stout one under a cone, a slender open one
T1, T2 = [0, 3.4, 6.8, 10.0, 13.2, 16.4], [0, 3.4, 6.8, 10.0, 12.8, 15.4]; DO = [(180, 0, 1.3, 1.75), (90, 10, 1.15, 1.6), (-90, 10, 1.15, 1.6)]
both('city_castleTower_1', lambda: S.tower(4.9, 1.5, T1, DO, 1131, 'open', [(0, 1.6), (50, 5.0), (-48, 5.0), (12, 8.3), (-30, 11.2), (32, 11.2), (0, 14.4), (-60, 14.4), (140, 14.0), (-140, 5.0)], ivy_=(-34, 8.5, 3.2)) + S.spire(8, 5.75, 16.4 + 2.05, 9.4, 1137, turn=math.pi / 8), .15, None); S.told('city_castleTower_1', lambda r: S.turret(r, 4.9, 1.5, T1, DO), radius=4.9, walk=WK, top=16.4)
both('city_castleTower_2', lambda: S.tower(4.1, 1.25, T2, DO, 1151, 'open', [(20, 1.6), (-50, 4.6), (45, 5.4), (-15, 8.3), (30, 11.0), (-40, 11.0), (0, 13.6), (150, 13.4)]), .14, None); S.told('city_castleTower_2', lambda r: S.turret(r, 4.1, 1.25, T2, DO), radius=4.1, walk=WK, top=15.4)
# --- the gatehouse, 12 m: a gabled tower over the way, a boarded gallery hung out before it
def gatehouse(seed):
    X, Yf, Yb, Z1, Z2 = 4.3, -3.1, 3.1, 10.0, 13.6; o = Hole(0, 4.2, 0, 3.3); w = worn(0, Z2, .5, .5, seed); L = []; F, B = PL_(Yf), PL_(Yb, -1); Fw, Bw = [Hole(u, .6, 11.0, 11.95) for u in (-3.1, 3.1)], lights(0, 11.0, .6, 1.15, True); base = Hole(0, 4.2, 0, 3.3); q = dict(weather=w, big=1.15)
    L.append(mason(F, -X, X, DEEP, Z2, seed, [base] + Fw, **q)); L.append(mason(B, -X, X, DEEP, Z2, seed + 1, [base] + Bw, **q)); L += S.way(o, Yf, Yb, seed + 2); L.append(arch(B, o, seed + 5, .46, out_=(.07, .12)))
    D = Hole(-.35, 1.15, Z1, Z1 + 1.6)
    for s in (1, -1): d = Hole(-.35 * s, 1.15, Z1, Z1 + 1.6); at = SD_(s * X, s); L.append(mason(at, *sorted((s * Yf, s * Yb)), DEEP, Z2, seed + 7 + s, [d], **q)); L += [arch(at, d, seed + 9, .30), tunnel(at, d, 0, .55, seed + 10, big=1.4, nick=0) if not far_() else dark(at, d.u - d.r, d.u + d.r, d.z0, d.top - .1, .01, '#3a332d')]
    c = []          # what is left of the wall on both sides
    W = S.course(0)
    for u0, u1, m in ((-6, -X + .1, [(-5.62, -4.6)]), (X - .1, 6, [(4.6, 5.62)])): L.append(mason(S.outer(W), u0, u1, DEEP, WK - .24, seed + 20, tooth=False, weather=worn(0, WK - .3, .5, .55, seed))); L.append(mason(S.inner(W), -u1, -u0, DEEP, WK - .02, seed + 21, weather=worn(0, WK, .5, .35, seed))); c += S.crown(W, seed + 22, u0, u1, merl=m, slits=False)
    cw = worn(-9, S.PAR, .8, .3, seed, .45); [cw(k) for k in c]; L += c; L.append(S.cobbles(-2.1, 2.1, Yf - .4, Yb + .4, .04, seed + 24))
    for k in Fw: L += window(F, [k], seed + 25)
    L += window(B, Bw, seed + 26)
    for a, z in ((-X, 1), (X, -1)):          # corner stones, long and short by turns
        for at, u, e in ((F, a, z), (B, -a, -z)): n = int(Z2 / .36); L.append(cuboids(at, [(*sorted((u, u + e * (.62 if (i + (u > 0)) % 2 else .34))), i * .36, i * .36 + .345, .055) for i in range(n)], seed + 27, LIME, .08, light=1.04))
    # the gallery: beams through the wall, a boarded breast with slits, its own lean-to roof
    G = PL_(Yf - 1.15); z0, z1 = 10.35, 12.75; g = 2.35; L.append(bars([(x, Yf + .1, z0 - .14) for x in np.linspace(-g + .1, g - .1, 6)], [(x, Yf - 1.32, z0 - .14) for x in np.linspace(-g + .1, g - .1, 6)], .20, .24, (0, 0, 1), TARD, seed + 30, 3, end='#8d7658')); L.append(bars([(x, Yf - .02, z0 - 1.25) for x in (-g + .1, 0, g - .1)], [(x, Yf - 1.05, z0 - .26) for x in (-g + .1, 0, g - .1)], .17, .18, (0, -1, 0), TARD, seed + 31, 3))
    O_ = [Op('win', x, .34, z0 + 1.05, z0 + 1.7) for x in (-1.55, -.52, .52, 1.55)]; L.append(planks(G, -g, g, z0, flat_top(z1), O_, seed + 32, 'dark', batten=True)); L += [dark(G, k.u - k.r, k.u + k.r, k.z0, k.z1, -.05, '#241d19') for k in O_]
    for s in (1, -1): a = SD_(s * g, s); L.append(planks(a, *sorted((s * (Yf - 1.15), s * Yf)), z0, flat_top(z1 + .3), [], seed + 33 + s, 'dark'))
    L.append(bar(G(-g - .05, z0 + .05, .03), G(g + .05, z0 + .05, .03), .22, .20, (0, -1, 0), TARD, seed + 35, 6)); L.append(bar(G(-g - .05, z1, .03), G(g + .05, z1, .03), .20, .18, (0, -1, 0), TARD, seed + 36, 6)); L.append(quadz(-g, g, Yf - 1.15, Yf, z0 - .02, '#4a3d31'))
    if not far_(): x = np.linspace(-g, g, 50); L += [ribbon(np.stack([x, x * 0 + Yf - 1.29, z0 + .05 + sg * .05 * np.sin(x * 8)], 1), .030, np.full(50, .008), k, (0, -1, 0)) for sg, k in ((1, PAINT['red']), (-1, '#cbb27e'))]
    sl = lambda t, b, h: np.stack(np.broadcast_arrays((np.asarray(t, float) - .5) * (2 * g + .5), Yf - 1.62 + np.asarray(b, float) * .80 - np.asarray(h, float) * .60, z1 + .02 + np.asarray(b, float) * .60 + np.asarray(h, float) * .80), -1); L.append(shakes(sl, 0, 2.02, lambda b: 2 * g + .5, seed + 37, SHAKE)); u = net(lambda a, b, h: sl(a, b, h - .04), 0, 1, 0, 2.0, 5, c='#4d4136'); L.append(both_ways(u))
    # under the roof
    hf, rise = X, 5.4; top = tent(hf, Z2, rise, .0); wn = [Op('win', 0, .8, Z2 + 1.1, Z2 + 2.2, paint='red')]
    for at, k in ((PL_(Yf), 0), (PL_(Yb, -1), 1)): L.append(planks(at, -hf, hf, Z2 - .05, top, wn, seed + 40 + k, 'dark', batten=True)); L.append(window_(at, wn[0], seed + 42 + k, 'dark', PAINT['red'])); L.append(bar(at(-hf, Z2 + .02, .02), at(hf, Z2 + .02, .02), .26, .22, nrm(at), TARD, seed + 44 + k, 6))
    L += roof(hf, Yf - .75, Yb + .5, Z2, rise, seed + 50, 'shake', .62, 'tar', cut=GOLD, heads='dragon', size=1.25, horns=False)
    if not far_():          # the room over the way: boards, beams, the windlass
        k = dict(big=1.7, warp=0, nick=0, proud=(.01, .035), light=.96); x0, x1, y0, y1 = -X + .55, X - .55, Yf + .7, Yb - .7; L.append(floorboards(x0 - .1, x1 + .1, y0 - .1, y1 + .1, Z1, seed + 52)); L.append(floorboards(x0, x1, y0, y1, Z2 - .1, seed + 53, 'y')); L.append(joists(x0, x1, y0, y1, Z2 - .26, seed + 54, 'tar'))
        L += [mason(PL_(y0, -1), -x1, -x0, Z1, Z2 - .1, seed + 55, [Hole(-h.u, h.r * 2, h.z0, h.zs) for h in Fw], **k), mason(PL_(y1), x0, x1, Z1, Z2 - .1, seed + 56, [Hole(-h.u, h.r * 2, h.z0, h.zs) for h in Bw], **k), *[mason(SD_(s * x1, -s), *sorted((-s * y0, -s * y1)), Z1, Z2 - .1, seed + 57 + s, [Hole(.35 * s, 1.15, Z1, Z1 + 1.6)], **k) for s in (1, -1)]]
    return L
both('city_castleGate_1', lambda: gatehouse(1171), .15, None)
def gatehouse_row(r):
    X, Yf, Yb = 4.3, -3.1, 3.1
    for s in (1, -1):
        r.wall(s * 3.2, Yf + .1, s * 3.2, Yb - .1, 1.1, DEEP, WK); S.run(r, 0, *sorted((s * X, s * 6)))
        for a, b in ((Yf, -.95), (.22, Yb)): r.wall(s * (X - .27), a, s * (X - .27), b, .27, WK, 13.5)
        r.wall(s * (X - .27), -.95, s * (X - .27), .22, .27, WK + 2.2, 13.5); r.box(*sorted((s * (X - .6), s * (X + .2))), -.95, .22, WK)
    for y in (Yf + .35, Yb - .35): r.wall(-X, y, X, y, .35, WK, 13.5); r.wall(-2.1, y, 2.1, y, .35, 5.4, WK)
    r.box(-2.1, 2.1, Yf - .4, Yb + .4, .04); r.box(-X + .5, X - .5, Yf + .7, Yb - .7, WK); r['rooms'].append(dict(x0=-3.75, x1=3.75, z0=-2.4, z1=2.4, y=WK, ceil=13.2, top=13.2))
    r['gates'] = [dict(shape='city_gateLeaf' + k, broken=['city_gateLeaf%s_cracked' % k, 'city_gateLeaf%s_broken' % k], x=-2.1 * s, y=.04, z=1.3, w=2.1, h=5.3, open=80.0 * s) for k, s in (('L', 1), ('R', -1))]; r['grate'] = dict(shape='city_gateGrate_1', x=0.0, z=2.35, down=.04, up=3.95, w=4.2); r['pass'] = dict(x0=-2.1, x1=2.1, z0=-3.1, z1=3.1, y=.04, high=5.4)
S.told('city_castleGate_1', gatehouse_row, len=12.0, bend=0.0, walk=WK, top=WK)
# --- the keep: eight sides, 7.2 m from its middle to each, a stone stair to its door on the first floor, four floors and a walk under a tall roof
A_, TH, KF = 7.2, 1.9, [0, 4.5, 9.5, 14.5, 19.5]; T8 = math.tan(math.pi / 8); AI = A_ - TH
def eight(i): q = i * math.pi / 4; return V(math.sin(q), -math.cos(q), 0), V(math.cos(q), math.sin(q), 0)
def side(i, spread=True):
    N, U = eight(i)
    def at(a, b, h): a, b, h = np.broadcast_arrays(np.asarray(a, float), np.asarray(b, float), np.asarray(h, float)); d = A_ + (kfoot(b) if spread else 0); return N * (d + h)[..., None] + U * (a * d / A_)[..., None] + V(0, 0, 1) * b[..., None]
    return at
kfoot = lambda z: .018 * (19.5 - np.minimum(z, 19.5)) + 1.0 * ss(3.2, -.8, z) ** 1.2
def within(i): N, U = eight(i); return lambda a, b, h: N * (AI - np.asarray(np.broadcast_arrays(a, b, h)[2], float))[..., None] - U * np.asarray(np.broadcast_arrays(a, b, h)[0], float)[..., None] + V(0, 0, 1) * np.asarray(np.broadcast_arrays(a, b, h)[1], float)[..., None]
KD = {0: [Hole(0, 1.4, 4.5, 6.3)], 2: [Hole(0, 1.3, 0, 1.75)]}          # doors: to the hall floor in front, to the store at the side
KW = {i: [Hole(0, .85, z + 1.15, z + 2.35) for z in (4.5, 9.5, 14.5) if not (i == 0 and z == 4.5) and not (i in (3, 5) and z == 14.5)] for i in range(8)}
def keep_(seed):
    sd, si = A_ * T8, AI * T8; L = []; top = KF[-1]; w = worn(0, top - .3, .55, .5, seed)
    for i in range(8):
        at, inn = side(i), within(i); H = KD.get(i, []) + KW[i]; L.append(mason(at, -sd, sd, DEEP, top - .24, seed + i * 11, H, big=1.45, keep=lambda a, b: (np.abs(a) < sd - .42) | (b < 0), pals=[(FIELD, lambda a, b: b < .5 + .9 * noise(a * .9 + i * 5, 2.2))], weather=w)); n = int((top - .3) / .42)
        L.append(cuboids(at, [(*sorted((s * (sd + .02), s * (sd - (.75 if (k + (s > 0)) % 2 else .40)))), k * .42, k * .42 + .405, .06) for k in range(n) for s in (1, -1)], seed + 100 + i, LIME, .06, light=1.05))
        if i in (0, 1, 2, 4, 6, 7): L.append(slit(at, -1.6 if i else 1.9, 1.7, seed=seed + i)) if i != 2 else None
        for o in H: L += [arch(at, o, seed + 120 + i, .30 if o.r < .5 else .40, out_=(.05, .09)), tunnel(at, o, 0, TH + .2, seed + 130 + i, big=1.7, nick=0, plain=True) if not far_() else dark(at, o.u - o.r, o.u + o.r, o.z0, o.top - .1, .012, '#2b2622')]
        if far_(): continue
        L += [block(at, o.u - o.r - .04, o.u + o.r + .04, -TH - .3, .10, o.z0 - .16, o.z0 + (.0 if o.z0 < .1 else .015), seed + 160 + i, 'ftb', pal=FLAG, warp=0, big=1.6) for o in H]          # a sill through the wall
        L.append(mason(inn, -si, si, -.1, top - .1, seed + 200 + i, [Hole(-o.u, o.r * 2, o.z0, o.zs) for o in H], big=2.2, warp=0, nick=0, proud=(.01, .03), light=.98))
        for o in KW[i]: L.append(bars([at(o.u - o.r, z, -.95) for z in (o.z0 + .5, o.z0 + 1.1)], [at(o.u + o.r, z, -.95) for z in (o.z0 + .5, o.z0 + 1.1)], .035, .035, (0, 0, 1), [IR], seed, 2, grain=0)); L.append(bars([at(o.u, o.z0, -.95)], [at(o.u, o.top, -.95)], .035, .035, eight(i)[0], [IR], seed, 2, grain=0))
        W = lambda u, z, h, at=side(i, False): at(u, z, h - S.HALF); m = [(-sd + .30, -sd + 1.55), (-.62, .62), (sd - 1.55, sd - .30)]; c = S.crown(W, seed + 300 + i * 9, -sd - .1, sd + .1, merl=m, wk=top, kerb=False, walk=False); cw = worn(-9, top + 1, .7, .3, seed, .45); [cw(k) for k in c]; L += c
    if far_():
        for i in range(8): W = lambda u, z, h, at=side(i, False): at(u, z, h - S.HALF); m = [(-sd + .30, -sd + 1.55), (-.62, .62), (sd - 1.55, sd - .30)]; L += S.crown(W, seed + 300 + i * 9, -sd - .1, sd + .1, merl=m, wk=top, kerb=False, walk=False)
    FF = S.flights(AI, KF); wide = lambda y: max(.05, min(AI, AI * (1 + T8) - abs(y)) - .02)
    for i, z in enumerate(KF):
        if far_(): continue
        if i: a, b, y, wd, h = FF[i]; L += S.flight(a, b, y, KF[i - 1] + .02, z, 1.1, seed + i * 9); L += S.disc(AI + .03, z, seed + 400 + i, (h[0], h[1], h[2] - .1, h[3] + .1), wide=lambda y: wide(y) + .05)
        else: L.append(mason(UP_(.0), -AI, AI, -AI, AI, seed + 410, keep=lambda x, y: np.abs(x) < np.minimum(AI, AI * (1 + T8) - np.abs(y)), pal=FLAG, big=1.9, warp=0, proud=(.004, .02), tilt=.02, back=False, plain=True))
    for i in range(8):          # flags on the wall's own breadth, between the floor of boards and the breast wall
        N, U = eight(i); f = lambda a, b, h, N=N, U=-U: N * (AI + np.asarray(np.broadcast_arrays(a, b, h)[1], float))[..., None] + U * (np.asarray(np.broadcast_arrays(a, b, h)[0], float) * (1 + np.asarray(np.broadcast_arrays(a, b, h)[1], float) / AI))[..., None] + V(0, 0, 1) * (top - .035 + np.asarray(np.broadcast_arrays(a, b, h)[2], float))[..., None]; L.append(mason(f, -si, si, -.05, TH - .25, seed + 450 + i, pal=FLAG, big=1.5, warp=0, proud=(.012, .03), tilt=.02, nick=0))
    L += S.spire(8, A_ + .95, top + 2.05, 11.5, seed + 500, w=.24, show=.37)
    # a slender stair tower in the angle of two sides, higher than the walk
    q = math.radians(157.5); L += S.moved(S.tower(1.9, .5, [0, 23.6], [], seed + 600, 'open', [(150, 3.2), (170, 7.5), (145, 12.0), (165, 16.5), (0, 21.4), (120, 21.4), (240, 21.4)], stairs=False), math.sin(q) * 7.9, -math.cos(q) * 7.9); L += S.moved(S.spire(8, 2.55, 23.6 + 2.0, 5.4, seed + 610, turn=math.pi / 8), math.sin(q) * 7.9, -math.cos(q) * 7.9)
    L += [walllamp((x, y, z), n, AI - 4.9) for x, y, z, n in ((-4.9, 0, 6.3, V(-1, 0, 0)), (4.9, 0, 6.3, V(1, 0, 0)), (0, 4.9, 6.3, V(0, 1, 0)), (-4.9, 0, 11.3, V(-1, 0, 0)), (4.9, 0, 11.3, V(1, 0, 0)), (0, 4.9, 1.9, V(0, 1, 0)))]
    return [k for k in L + outerstair(seed + 700) if k is not None]
SX, SZ, SY0, SY1 = 1.55, 4.5, -A_ - .3, -A_ - 2.55          # the landing's half breadth, its height, the stair's two sides
def outerstair(seed):
    """steps of stone along the keep's front, up to its door"""
    r_, t = .25, .29; n = int(SZ / r_); L = []; xe = -SX - n * t; line = lambda x: np.where(x > -SX, SZ, np.clip(SZ - np.ceil((-SX - x) / t - 1e-6) * r_, 0, SZ)); w = worn(0, SZ, .5, .3, seed)
    for y, sg in ((SY1, 1), (SY0 - .0, -1)):
        f = PL_(y, sg)
        if sg < 0 and far_(): continue
        L.append(mason(f, *sorted((sg * xe, sg * SX)), DEEP, SZ - .16, seed + sg, keep=lambda a, b: b < line(a * sg) - .04, weather=w, back=False)); q = net(f, *sorted((sg * xe, sg * SX)), DEEP, SZ - .02, .29 if not far_() else 1, h=-.01); q.p[:, 2] = np.minimum(q.p[:, 2], line(q.p[:, 0]) + .10); q.c = q.c * .85; L.append(q)
    L.append(mason(SD_(SX), SY1, SY0 + .4, DEEP, SZ - .16, seed + 3, weather=w)); W = lambda u, z, h: np.stack(np.broadcast_arrays(np.asarray(u, float), -np.asarray(h, float), np.asarray(z, float)), -1); L.append(cope(W, -SX, SX, -SY0 - .5, -SY1, SZ - .16, seed + 4, .16, .03, 4)); k = 1 if not far_() else 3
    for i in range(1, n, k): x1 = -SX - (i - 1) * t; L.append(cope(W, x1 - k * t - .02, x1 + .02, -SY0, -SY1, SZ - i * r_ - .16, seed + i, .16, .02, 1)); L.append(bar((x1 - k * t, SY1 + .02, SZ - i * r_ - .29), (x1 - k * t, SY0, SZ - i * r_ - .29), .26 + .2 * (k - 1), .02, (-1, 0, 0), ['#9b907c'], i, rings=1, grain=0))
    # the breast on its outer side, going down with the steps, and round the landing
    P = lambda a, b, h: np.stack(np.broadcast_arrays(np.asarray(a, float), SY1 - .02 - np.asarray(h, float), np.asarray(b, float) + np.where(np.asarray(a, float) < -SX, (np.asarray(a, float) + SX) * r_ / t, 0)), -1); Wb = lambda u, z, h: P(u, z, np.asarray(h, float) - .30); L.append(block(Wb, xe + .4, SX + .02, 0, .30, SZ - .1, SZ + .85, seed + 40, 'fblr', warp=0, big=.9)); L.append(cope(Wb, xe + .36, SX + .06, 0, .30, SZ + .84, seed + 41, .11, .05, 10))
    We = lambda u, z, h: np.stack(np.broadcast_arrays(SX - .30 + np.asarray(h, float), np.asarray(u, float), np.asarray(z, float)), -1); L.append(block(We, SY1, SY0 + .1, 0, .30, SZ - .1, SZ + .85, seed + 42, 'fb', warp=0, big=.9)); L.append(cope(We, SY1, SY0 + .1, 0, .30, SZ + .84, seed + 43, .11, .05, 3)); return L
both('city_keep_1', lambda: keep_(1201), .20, None)
def keep_row(r):
    sd = A_ * T8; m = A_ - TH / 2; h = m * T8 + .1; top = KF[-1]; FF = S.flights(AI, KF); wide = lambda y: max(.05, min(AI, AI * (1 + T8) - abs(y)) + .1)
    for i in range(8):
        N, U = eight(i); p = lambda a: (N * m + U * a)[:2]; z = DEEP
        for o in KD.get(i, []): r.wall(*p(-h), *p(-o.r), TH / 2, DEEP, top); r.wall(*p(o.r), *p(h), TH / 2, DEEP, top); r.wall(*p(-o.r), *p(o.r), TH / 2, DEEP, o.z0) if o.z0 > .1 else None; r.wall(*p(-o.r), *p(o.r), TH / 2, o.top, top); r.stand([tuple((N * d + U * a)[:2]) for d, a in ((AI - .15, -o.r), (A_ + (1.05 if o.z0 < 1 else .45), -o.r), (A_ + (1.05 if o.z0 < 1 else .45), o.r), (AI - .15, o.r))], o.z0 + .02)
        if i not in KD: r.wall(*p(-h), *p(h), TH / 2, DEEP, top)
        q = lambda a: (N * (A_ - .1) + U * a)[:2]; r.wall(*q(-sd), *q(sd), .3, top, top + 1.92); q = lambda a: (N * (A_ + .3) + U * a)[:2]; r.wall(*q(-sd), *q(sd), .5, DEEP, 1.4) if i not in (0, 2) else None
        for o in KW[i]: C = N * (A_ - .1); r.put('windows', C[0], C[1], (o.z0 + o.top) / 2, i * 45 if i < 5 else i * 45 - 360, w=rd(o.r * 2), h=rd(o.top - o.z0), open=True)
    for i, z in enumerate(KF):
        H = None
        if i: a, b, y, w, H = FF[i]; H = (H[0], H[1], H[2] - .1, H[3] + .1); w = 1.1; r.stand([(a, y - w / 2), (a, y + w / 2), (b, y + w / 2), (b, y - w / 2)], [KF[i - 1], KF[i - 1], z, z])
        S.floor_row(r, wide if i < 4 else (lambda y: max(.05, min(A_ - .35, (A_ - .35) * (1 + T8) - abs(y)))), -(AI + .1 if i < 4 else A_ - .35), AI + .1 if i < 4 else A_ - .35, H, z + (.02 if not i else 0))
        if i < 4: r['rooms'].append(dict(x0=rd(-AI * .9), x1=rd(AI * .9), z0=rd(-AI * .9), z1=rd(AI * .9), y=rd(z), ceil=rd(KF[i + 1] - .3), top=rd(KF[i + 1] - .3)))
    q = math.radians(157.5); x, y = math.sin(q) * 7.9, -math.cos(q) * 7.9; r.wall(x - .9, y, x + .9, y, 1.7, DEEP, 25.0)
    n = int(SZ / .25); xe = -SX - n * .29; r.stand([(xe - .29, SY1 + .28), (xe - .29, SY0), (-SX, SY0), (-SX, SY1 + .28)], [0, 0, SZ, SZ]); r.box(-SX, SX, SY1 + .28, SY0 + .4, SZ); r.wall(SX - .15, SY1, SX - .15, SY0, .15, DEEP, SZ + .95)
    e = np.linspace(xe, -SX, 6)
    for a, b in zip(e[:-1], e[1:]): z = SZ + (b + SX) / .29 * .25; r.wall(a, (SY0 + SY1) / 2, b, (SY0 + SY1) / 2, (SY0 - SY1) / 2, DEEP, z - (b - a) / .29 * .25 - .25) if z > 1.4 else None; r.wall(a, SY1 + .15, b, SY1 + .15, .15, DEEP, z + .9)
    r.wall(-SX, (SY0 + SY1) / 2, SX, (SY0 + SY1) / 2, (SY0 - SY1) / 2, DEEP, SZ - .3); r.wall(-SX, SY1 + .15, SX, SY1 + .15, .15, DEEP, SZ + .95)
    r.put('doors', 0, -A_ - .08, 4.5, 0, w=1.4, h=2.5, open=True, round=True, leaf='city_doorRound_1', hinge=-1); r.put('doors', A_ + .35, 0, 0, 90, w=1.3, h=2.4, open=True, round=True, leaf='city_doorRound_1', hinge=-1)
    for x, y, z, a in ((-4.9, 0, 6.3, 90), (4.9, 0, 6.3, -90), (0, 4.9, 6.3, 180), (-4.9, 0, 11.3, 90), (4.9, 0, 11.3, -90), (0, 4.9, 1.9, 180)): r.put('lamps', x, y, z, a)
    for n, x, y, z, a in (('barrel', -3.6, -2.6, 0, 0), ('barrel2', -4.2, -1.7, 0, 0), ('barrel', -4.3, -.8, 0, 0), ('sackPile', -3.9, .6, 0, 0), ('crate', 0, 4.4, 0, 0), ('crate', 1.1, 4.3, 0, 15), ('grainBin', -1.6, 4.3, 0, 180), ('sackPile', 3.0, -3.3, 0, 0), ('table', 0, 0, 4.5, 90), ('bench', -.9, 0, 4.5, 90), ('bench', .9, 0, 4.5, -90), ('chest', -4.5, 1.2, 4.5, 90), ('wallHanging_1', 0, 5.2, 5.6, 180), ('shelf', 4.9, 1.2, 4.5, -90), ('wallHanging_2', 0, 5.2, 10.6, 180), ('chest', 4.5, -1.0, 9.5, -90), ('table', 0, .6, 9.5, 0), ('chair', 0, 1.6, 9.5, 180), ('loom', -4.4, .8, 9.5, 90), ('rug', 0, 0, 9.52, 0), ('chest', 4.4, 1.2, 14.5, -90), ('crate', -4.2, 1.0, 14.5, 0)): r.put('things', x, y, z, a, n=n)
    for x, y, a in ((3.2, 3.3, 180), (-3.2, 3.3, 180)): r.put('beds', x, y, 9.5, a)
    for x, y, a in ((-.9, 0, 90), (.9, 0, -90)): r.put('seats', x, y, 4.5, a)
if want('city_keep_1'): r = Row('city_keep_1'); r.update(kind='keep', foot=dict(x0=-8.4, x1=8.4, z0=-9.6, z1=9.9), over=dict(x0=-8.4, x1=8.4, z0=-10.6, z1=9.9), eave=21.5, ridge=35.0, floor=4.5, enter=True, cover='shake', radius=7.2, top=19.5); keep_row(r); keep(r)
O.save()

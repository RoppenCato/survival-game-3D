"""blender -b --factory-startup -P tools/sculpt/city_towers.py -- <work>/city_towers [names] : towers that are not each other's twins (Lloyd, for Angus, GD, 2026-12-31).
The old two stand in city_castle.py (1 a stout one under eight slopes, 2 a slender open one). Here: 3 a broad low drum with a boarded gallery round its head and a wide pointed roof, 4 a tall thin watch tower, 5 an old square one with a storey of boards jutting out over it under a saddle
roof (Stokesay's north tower), 6 a stout open one with battlements and a flag.
All open on the castle's walk (10 m) at both sides and on the yard behind, as the old ones do, so that south_wall.py may put any of them in a line."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from city_timber import *
S.heights(10.0); WK = 10.0; DEEP = S.DEEP; FIELD = S.FIELD
def sides(b=1.3): return [(180, 0, b, 1.75), (90, WK, 1.15, 1.6), (-90, WK, 1.15, 1.6)]
def told(n, R_, th, F_, D_o, **o): S.told(n, lambda r: S.turret(r, R_, th, F_, D_o), radius=R_, walk=WK, top=F_[-1], **o)
F3, D3 = [0, 3.4, 6.8, 10.0, 13.6], sides(1.5)
def drum(seed):
    R_, th = 6.2, 1.8; L = S.tower(R_, th, F3, D3, seed, 'open', [(0, 1.6), (38, 4.8), (-38, 4.8), (70, 7.9), (-12, 7.9), (22, 11.2), (-32, 11.2), (62, 11.2), (140, 5.0), (-145, 11.4)], ivy_=(38, 6.5, 3.0))
    return L + ringhoard(R_, F3[-1], seed + 50, 16, shields=True) + bell(R_ + 2.15, F3[-1] + 1.74, 9.0, seed + 80, SLATE, kick=.8, tip=1.3)
both('city_castleTower_3', lambda: drum(3001), .16, None); told('city_castleTower_3', 6.2, 1.8, F3, D3)
F4, D4 = [0, 3.4, 6.8, 10.0, 13.6, 17.2, 20.8], sides(1.2)
def watch(seed):
    R_, th = 3.6, 1.0; L = S.tower(R_, th, F4, D4, seed, 'open', [(8, 1.6), (-40, 4.6), (35, 7.8), (-8, 11.4), (40, 14.8), (-35, 18.4), (12, 18.4), (150, 14.8)])
    return L + ringhoard(R_, F4[-1], seed + 50, 10, out=2.62, plate=2.05) + bell(R_ + 1.72, F4[-1] + 2.00, 8.2, seed + 80, SLATE, kick=.7, tip=1.1) + mast(F4[-1] + 10.6, F4[-1] + 15.2, seed + 90)
both('city_castleTower_4', lambda: watch(3019), .14, None); told('city_castleTower_4', 3.6, 1.0, F4, D4)
# --- 5: square, 9.2 m a side
F5, H5, TH5 = [0, 3.4, 6.8, 10.0, 14.0, 18.0], 4.6, 1.4; J5 = .72; ZR = 21.0
def square(seed):
    L = []; r2 = H5 - TH5; doors = {2: [Hole(0, 1.3, 0, 1.75)], 1: [Hole(0, 1.15, WK, WK + 1.6)], 3: [Hole(0, 1.15, WK, WK + 1.6)]}; top = F5[-1]; w = worn(0, top, .55, .5, seed); nl = {0: [Hole(-1.5, .5, 7.8, 8.9), Hole(1.5, .5, 11.6, 12.7)] + lights(0, 15.2, .6, 1.4, True), 1: lights(0, 15.2, .6, 1.4, True), 3: lights(0, 15.2, .6, 1.4, True), 2: [Hole(0, .6, 7.6, 8.8), Hole(0, .6, 15.2, 16.3)]}
    for k, (at0, u) in enumerate(boxfaces(H5, H5, lambda b: S.foot(np.minimum(b, 10)) * 1.0)):
        N, U = nrm(boxfaces(H5, H5, lambda b: 0 * b)[k][0]), V(*[(1, 0, 0), (0, 1, 0), (-1, 0, 0), (0, -1, 0)][k])
        def at(a, b, h, k=k, N=N, U=U): a, b, h = np.broadcast_arrays(np.asarray(a, float), np.asarray(b, float), np.asarray(h, float)); d = S.foot(b); e = d * (ss(.97, 2.2, np.abs(a)) if k == 2 else 1) + (.04 if k == 2 else 0); return N * (H5 + e + h)[..., None] + U * (a * (H5 + d) / H5)[..., None] + V(0, 0, 1) * b[..., None]
        H = doors.get(k, []) + nl[k]; L.append(mason(at, -H5, H5, DEEP, top - .1, seed + k * 9, H, pal=LIME, keep=lambda a, b: (np.abs(a) < H5 - .34) | (b < 0), pals=[(FIELD, lambda a, b: (b < .6 + .9 * noise(a * .9 + k * 5, 2.2)) | (noise(a * .5 + k * 7 + seed, b * .4) > .70))], weather=w, big=1.25, fine=True)); L.append(quoins(at, H5, 0, top - .1, seed + 40 + k, .5)); L += [stringcourse(at, H5, 13.7, seed + 44 + k)]
        for o in H: L += [arch(at, o, seed + 50 + k, .34 if o.r > .5 else .20, out_=(.05, .09)), dark(at, o.u - o.r, o.u + o.r, o.z0, o.top - .06, .012, '#2b2622') if far_() else tunnel(at, o, 0, TH5, seed + 54, big=1.6, nick=0) if o.r > .5 else arched(at, o, -.30, '#262225')] + ([reveal(at, o, .30)] if o.r < .5 and not far_() else [])
        if k == 0: L += [slit(at, u, z, seed=seed + int(z)) for u, z in ((-1.7, 1.8), (1.7, 4.6))]
        if k in (0, 1): L += [dark(at, u - .08, u + .08, z, z + .17, .064) for z in (5.9, 11.0) for u in (-3.2, 0.1, 2.9)]
        if not far_(): i_ = lambda a, b, h, N=N, U=U: N * (r2 - np.asarray(np.broadcast_arrays(a, b, h)[2], float))[..., None] - U * np.asarray(np.broadcast_arrays(a, b, h)[0], float)[..., None] + V(0, 0, 1) * np.asarray(np.broadcast_arrays(a, b, h)[1], float)[..., None]; L.append(mason(i_, -r2, r2, -.1, top - .1, seed + 60 + k, [Hole(-o.u, o.r * 2, o.z0, o.zs) for o in doors.get(k, [])], big=2.2, warp=0, nick=0, proud=(.01, .03), light=.98))
    FF = S.flights(r2, F5)
    for i, z in enumerate(F5):
        if far_(): continue
        h = None
        if i: a, b, y, wd, h = FF[i]; L += S.flight(a, b, y, F5[i - 1] + .02, z, wd, seed + i * 9); L += S.disc(r2 + .03, z, seed + 80 + i, h, wide=lambda y: r2 + .02) if i < len(F5) - 1 else S.disc(H5 + J5 - .06, z, seed + 80 + i, h, wide=lambda y: H5 + J5 - .08)
        else: L.append(mason(S.UP_(.0), -r2, r2, -r2, r2, seed + 79, pal=FLAG, big=1.8, warp=0, proud=(.004, .02), tilt=.02, back=False, plain=True))
    x = H5 + J5; W3 = [(.2, .75, 1.0, 1.15), (.5, .75, 1.0, 1.15), (.8, .75, 1.0, 1.15)]; W2 = [(.27, .75, 1.0, 1.15), (.73, .75, 1.0, 1.15)]; L += boxroom(-x, x, -x, x, F5[-1] + .02, ZR, seed + 100, (W2, W2, W3, W2), base=(-H5, H5, -H5, H5), shields=((.5,), (.5,), (), (.5,)), see=True)
    return L + gabled(x, -x, x, ZR, 5.8, seed + 130, SILVER, size=1.5)
def square_row(r):
    c = H5 - TH5 / 2; h = TH5 / 2; r2 = H5 - TH5; top = F5[-1]; FF = S.flights(r2, F5); X = H5 + J5
    for sx, sy, d in ((0, -1, None), (1, 0, (WK, WK + 2.2, .575)), (0, 1, (0, 2.4, .65)), (-1, 0, (WK, WK + 2.2, .575))):
        P = lambda a: (sx * c + abs(sy) * a, sy * c + abs(sx) * a)
        if d is None: r.wall(*P(-H5 + .1), *P(H5 - .1), h, DEEP, top)
        else: r.wall(*P(-H5 + .1), *P(-d[2]), h, DEEP, top); r.wall(*P(d[2]), *P(H5 - .1), h, DEEP, top); r.wall(*P(-d[2]), *P(d[2]), h, d[1], top); (r.wall(*P(-d[2]), *P(d[2]), h, DEEP, d[0]) if d[0] > .1 else None); e = [(sx * n + abs(sy) * a, sy * n + abs(sx) * a) for n, a in ((r2 - .2, -d[2]), (H5 + (.75 if d[0] < 1 else .15), -d[2]), (H5 + (.75 if d[0] < 1 else .15), d[2]), (r2 - .2, d[2]))]; r.stand(e, d[0])
        Q = lambda a: (sx * X + abs(sy) * a, sy * X + abs(sx) * a); r.wall(*Q(-X), *Q(X), .12, top, ZR + .6)
    for i, z in enumerate(F5):
        H = None
        if i: a, b, y, w, H = FF[i]; r.stand([(a, y - w / 2), (a, y + w / 2), (b, y + w / 2), (b, y - w / 2)], [F5[i - 1], F5[i - 1], z, z])
        k = r2 + .1 if i < len(F5) - 1 else X - .1; S.floor_row(r, lambda y: k, -k, k, H, z)
both('city_castleTower_5', lambda: square(3041), .15, None); S.told('city_castleTower_5', square_row, radius=4.9, walk=WK, top=F5[-1])
# --- 6: stout and open, eighteen metres
F6 = [0, 3.4, 6.8, 10.0, 14.0, 18.0]
both('city_castleTower_6', lambda: S.tower(4.9, 1.5, F6, sides(), 3061, 'open', [(-6, 1.6), (44, 5.0), (-52, 4.4), (8, 8.3), (-34, 11.4), (30, 11.4), (0, 15.4), (-66, 15.4), (140, 15.0), (-140, 5.0)], ivy_=(20, 5.0, 2.6)) + mast(18.0, 25.4, 3069, 4.4, hw_=.8), .15, None); told('city_castleTower_6', 4.9, 1.5, F6, sides())
O.save()

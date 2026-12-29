"""Lays the north in the game out of its plan (north.py the land, north_town.py the town), with the maker of waters (water.py): python tools/world/north_lay.py [C:/folder/picture from above]
What the town is made of is in assets/models/cold_buildings.json (Clarence's pieces); STAND_IN says what stands for a piece that is not there: a house of home water's."""
import json, os, sys
from water import *
import north, north_town as town
from north_town import at, LANES, EDGE, WAYS, MARKET

STAND_IN = {'boathouse': 'boathouse'}
COLD = json.load(open(os.path.join(FROM, '../models/cold_buildings.json'), encoding='utf8'))
CALLED = {'cold_longhouse': 'longhouse', 'cold_hall': 'longhouse', 'cold_smithy': 'smithy', 'cold_store': 'store'}      # what kind of house the game takes each for; else a house
CRAFT = {'cold_smithy': 'smith', 'cold_weaver': 'weaver', 'cold_store': 'merchant'}
_kept = {}


def kept(n, long=1.):
    """A piece of the cold set as water.py keeps a house. long: a lane's roof made so much longer."""
    if (n, long) in _kept: return _kept[n, long]
    q = COLD[n]
    y0 = q.get('floor', 0.)
    o = {k: [] for k in ('things', 'walls', 'solids', 'rooms', 'slabs', 'seats', 'beds', 'lamps', 'shafts', 'smokes', 'fires', 'benches', 'tables', 'chests', 'use')}
    w, d = q.get('size', (1., 1.))
    house = bool(q.get('doors'))
    o.update(w=float(w), d=float(d), m=1., big=float(w * d > 120), what=CRAFT.get(n, ''), win=[[p['at'][0], p['at'][2]] for p in q.get('panes', [])], floor=y0 > 0, doors=[], id=CALLED.get(n, 'house' if house else 'lane'), n=0,
             roofs=[[0., 0., w + .8, d + .8, 0.]] if house else [], door=dict(x=0., z=0., y=y0), leaf=-1)
    for s in q['shapes']: o['things'].append([s, 1, 0, 0, 0, 1, 0, 0, 0, long, 0, 0, 0, 1, 1, 1, 0.])
    for p in q.get('things', []):
        a, k = p[4] if len(p) > 4 else 0., p[5] if len(p) > 5 else 1.
        o['things'].append([p[0], np.cos(a) * k, 0, -np.sin(a) * k, 0, k, 0, np.sin(a) * k, 0, np.cos(a) * k, p[1], p[2], p[3], 1, 1, 1, 0.])
    for p in q.get('doors', []):
        a = p['yaw']
        s = p['w'] / 1.46                                             # the leaf is hung at its hinge and stands open, as the game wants to find it
        b = a + buildings.SWING
        o['doors'].append(dict(x=p['at'][0], z=p['at'][2], y=p['at'][1], a=a, leaf=len(o['things'])))
        o['things'].append([p['leaf'], np.cos(b) * s, 0, -np.sin(b) * s, 0, (p['h'] - .03) / 2.71, 0, np.sin(b), 0, np.cos(b), *p['hinge'], 1, 1, 1, 0.])
    o['walls'] = [[*p[:4], p[4], p[5], p[6], 0.] for p in q.get('walls', [])]
    o['solids'] = [[p[0], p[1], p[2], p[3], p[4] if len(p) > 4 else -99., -1] for p in q.get('solids', [])]
    o['rooms'] = [{'loft': None, **r, 'along': float(r['along'])} for r in q.get('rooms', [])]
    o['slabs'] = [dict(p) for p in q.get('slabs', [])]
    if house and y0 > 0: o['slabs'].append(dict(x0=-w / 2, x1=w / 2, z0=-d / 2, z1=d / 2, y=y0))
    o['seats'] = [dict(x=p['at'][0], z=p['at'][2], a=p['yaw']) for p in q.get('seats', [])]
    o['beds'] = [dict(x=p['at'][0], y=p['at'][1], z=p['at'][2], a=p['yaw']) for p in q.get('beds', [])]
    o['lamps'] = [dict(x=p['at'][0], y=p['at'][1], z=p['at'][2]) for p in q.get('lamps', [])]
    o['shafts'] = [dict(x=p[0], y=p[1], z=p[2], top=p[3]) for p in q.get('shafts', [])]
    o['smokes'] = [dict(x=p[0], y=p[1], z=p[2]) for p in q.get('smokes', [])]
    o['fires'] = [dict(x=p['at'][0], y=p['at'][1], z=p['at'][2], k=1., size=p['size'], big=False, high=.2) for p in q.get('fires', [])]
    _kept[n, long] = o
    return o


w = Water('north', seed=11, way=[0, -1], next={'south': 'home'}, season='winter', sun=.12, sun_turn=35., deep=[.62, .80], blue=.9, warm=0., snow=1., sea_ice=True, wind=.55, fells=40., region='north',
          weather={'winter': [['clear', .30], ['fair', .22], ['grey', .10], ['snow', .38]]}, packs=[])
k = w.island('kaldey', 'big', north.OUT, ragged=0., rough=0.)
K = north.kaldey(k.x, k.z)
k.H, k.C = K['H'], K['C']
for x, z, r, y in north.LAKES:
    k.lakes.append(dict(x=x, z=z, r=r, y=y))
    k.busy |= np.hypot(k.x - x, k.z - z) < r

p = k.place('skuggaby', 'town', 10., -40., r=100., trod=.9)
p.focus = at(LANES['B'][0], MARKET[1])

# ---- the houses, each on ground that is there already
for n, x, z, a, y, name in town.houses():
    if n in STAND_IN or n not in COLD:
        p.house(STAND_IN.get(n, 'house'), x, z, float(np.degrees(a)), **({'name': name} if name else {}))
        continue
    B = kept(n)
    if y is None: p.lots, y = p.lots, k.level(Box(x, z, B['w'] + 1.4, B['d'] + 1.4, float(np.degrees(a))), edge=3.)
    q = (B, x, z, round(y, 3), a, p, {'name': name} if name else {})
    k.lots.append(q)
    p.lots.append(q)
    k.busy |= deep_in(k.x, k.z, Box(x, z, B['w'], B['d'], float(np.degrees(a))), 6.) > -.4
# ---- the roofs over the lanes, the boards under them
for n, x, z, a, y, long in town.lanes(): k.lots.append((kept(n, round(float(long), 3)), float(x), float(z), round(float(y), 3), float(a), None, {}))
T, Tm = K['town'], K['town'] > 0
k.busy |= Tm


def board(n, x, z, a, y, long=1.):
    """A stretch of boards, four metres of them, and what bears him on it."""
    w.row(n, (np.cos(a), 0, -np.sin(a), 0, 1, 0, np.sin(a) * long, 0, np.cos(a) * long), (x, y - .03, z))
    w.slabs.append({'x0': x - 2.6, 'x1': x + 2.6, 'z0': z - 2. * long, 'z1': z + 2. * long, 'y': round(y + .10, 3), 'a': float(a)})


for n, x, z, a, y, long in town.lanes():
    if n == 'cold_market': w.row('cold_way_market', yaw_row(a), (x, y - .01, z)); continue
    if n[-1] in '123' and not any(abs((np.degrees(a) - t + 180) % 360 - 180) < .5 for _, _, t in WAYS): board(f'cold_way_{1 + int(w.rng.integers(2))}', x, z, a, y, long)
    elif n[-1] not in '123' and 'mouth' not in n: board('cold_way_1', x, z, float(a), y, 2.)


def steps(th, r0, y0, r1, y1, wide=4.6):
    """Broad steps of stone up from (r0, y0) to (r1, y1), each in three pieces, and an even slope over them for his feet."""
    n = max(2, int(round((y1 - y0) / .22)))
    a = np.radians(th)
    u, v = np.array([np.cos(a), -np.sin(a)]), np.array([np.sin(a), np.cos(a)])
    for i in range(n):
        r, h = r0 + (r1 - r0) * (i + .5) / n, y0 + (y1 - y0) * (i + 1) / n
        c, deep = np.array(at(r, th)), (r0 - r1) / n
        for j in range(3):
            q = c + u * ((j - 1) * wide / 3 + w.rng.uniform(-.05, .05)) + v * w.rng.uniform(-.03, .03)
            s, t = wide / 6 * w.rng.uniform(.97, 1.04), deep * w.rng.uniform(.62, .70)
            w.row(f'bFound_{w.rng.integers(1, 4)}', (u[0] * s, 0, u[1] * s, 0, .5, 0, v[0] * t, 0, v[1] * t), (q[0], h + .015 + w.rng.uniform(-.015, .015), q[1]), [.80 + .12 * w.rng.random()] * 3)
    m = np.array(at((r0 + r1) / 2, th))
    L = r0 - r1
    w.slabs.append({'x0': m[0] - wide / 2, 'x1': m[0] + wide / 2, 'z0': m[1] - L / 2, 'z1': m[1] + L / 2, 'y': round(y1, 3), 'to': round(y0 + .1, 3), 'a': float(a)})
    k.busy |= deep_in(k.x, k.z, Box(*m, wide + 1, L + 1, th), 4.) > 0


for a, b, th in WAYS: steps(th, *town.ends_of(a, b))
steps(0., town.HALL[0] + 6., LANES['A'][1], town.HALL[0] + 1.6, town.HALL[1] + .02, 8.)


# ---- where a terrace ends: stone laid against the rock, and a rail along the lane over it
def edge(n):
    """The outer edge of a lane's terrace as points a metre apart, the market's bulge with it: x, z, th."""
    R = LANES[n][0]
    a, b = town.ENDS[n]
    out = []
    for th in np.arange(a - .4, b + .4, .5):
        r = R + 4.05
        if n == MARKET[0]:
            d = np.radians(th - MARKET[1])
            s = R * np.sin(d)
            if abs(s) < 11.7: r = max(r, R * np.cos(d) + np.sqrt(11.7 ** 2 - s ** 2))
        out.append((*at(r, th), th, r))
    return np.array(out)


def face(L, below, top, down_th):
    P = run([tuple(q[:2]) for q in L], False, 2.)
    for a, b in zip(P, P[1:]):
        m, long = (a + b) / 2, float(np.linalg.norm(b - a))
        u = (b - a) / long
        v = np.array([-u[1], u[0]])
        if v @ (m - np.array(town.C0)) < 0: v = -v
        r, th = town.polar(*m)
        if any(abs(r * np.sin(np.radians(th - t))) < 3.0 for t in down_th): continue      # the steps come up here
        foot = float(k.y(*(m + v * 1.3))) - .4
        h, c = top + .10, 0
        while h > foot:
            q = m + v * (.12 + .05 * c + w.rng.uniform(-.04, .04))
            f = 1. if w.rng.random() < .5 else -1.
            w.row(f'bStoneW_{w.rng.integers(1, 4)}', (u[0] * f * long / 2 * 1.02, 0, u[1] * f * long / 2 * 1.02, 0, 1.12, 0, -v[0] * 1.5 * f, 0, -v[1] * 1.5 * f), (q[0], h - 1.0, q[1]), [.62 + .16 * w.rng.random()] * 3)
            h -= 1.0
            c += 1
        o = v * .35
        w.walls.append([*np.round((*(a + o), *(b + o)), 3), .28, round(top - .05, 3), round(foot - 1, 3), 0.])


for n, under in (('C', 'L'), ('B', 'C'), ('A', 'B')):
    down_th = [t for a, b, t in WAYS if b == n]
    face(edge(n), under, LANES[n][1], down_th)
    R, y = LANES[n]
for n, x, z, a, y, long in town.lanes():                              # the rail, or here and there a wall against the wind, on the lane's open side
    if n[-1] not in '123' or any(abs((np.degrees(a) - t + 180) % 360 - 180) < .5 for _, _, t in WAYS): continue
    o = np.array([np.sin(a - np.pi / 2), np.cos(a - np.pi / 2)]) * 2.45
    B = kept('cold_lane_side' if w.rng.random() < .16 else 'cold_lane_rail', long)
    k.lots.append(({**B, 'walls': [[q[0], q[1] * long, q[2], q[3] * long, *q[4:]] for q in B['walls']]}, x + o[0], z + o[1], y, float(a), None, {}))

# ---- the shore
p.jetty(12, -3, 0, 17, boats=[('small', 1, 9), ('big', -1, 11)])
p.jetty(44, 14, 335, 13, boats=[('small', -1, 8)])
p.jetty(-33, 17, 40, 13, boats=[('small', 1, 8)])
w.wake(11, -8, 180)

# ---- the ways out of it
for n, L in K['ways'].items(): k.roads.append((L, 2.4, 'earth', .8)); k.busy |= near_line(k.x, k.z, L, 4.)[0] < 1.6
for n, x, z, near in (('hetta', *north.TOP[:2], 40.), ('rimfonn', *north.FIELD[0], 60.)): w.mark(n, x, z, near)

# ---- what grows
k.paint('heath', lambda x, z: ss(20, 34, k._at(k.H, x, z)) * .8)
k.wood([(-70, 40), (-44, 70), (-52, 130), (-20, 180), (0, 260), (-60, 280), (-150, 230), (-190, 170), (-110, 110), (-96, 50)], 'north', 1.5)
k.wood([(80, 60), (60, 110), (90, 170), (130, 220), (190, 210), (230, 150), (180, 60), (130, 30)], 'north', 1.4)
k.wood([(-240, -90), (-160, -110), (-110, -60), (-130, 10), (-230, 0)], 'north', .9)
k.wild('north', .28)
k.clear(north.FIELD, True)
k.clear((0, -20, 60))



# ---- the great shade: over every place, how high the sun begins, for each of forty hours of the day (game/src/cold.gd, inSun in the shaders). The engine's own shadows end 120 metres from the eye
def shade(cell=4, n=40, rise=5.6, sets=21.):
    """What sky.gd's sun_at does with sun and sun_turn, and the heights of the land it goes behind."""
    m, c = 60, cell
    H = np.pad(np.where(k.H > 0, k.H, 0), m, constant_values=0.)[::c, ::c].astype(np.float32)
    h, b = H.shape
    J, I = np.mgrid[0:h, 0:b].astype(np.float32)

    def look(j, i):
        j0, i0 = np.floor(j).astype(int), np.floor(i).astype(int)
        ok = (j0 >= 0) & (i0 >= 0) & (j0 < h - 1) & (i0 < b - 1)
        A, B, fj, fi = np.clip(j0, 0, h - 2), np.clip(i0, 0, b - 2), j - j0, i - i0
        return np.where(ok, (H[A, B] * (1 - fi) + H[A, B + 1] * fi) * (1 - fj) + (H[A + 1, B] * (1 - fi) + H[A + 1, B + 1] * fi) * fj, -20.)
    out = []
    for t in np.linspace(rise, sets, n):
        a = np.pi * (t - rise) / (sets - rise)
        d = np.array([np.cos(a) * .95, np.sin(a) * .8 * w.about['sun'], -.30 + .85 * np.sin(a)])
        q = np.radians(w.about['sun_turn'])
        x, z = d[0] * np.cos(q) - d[2] * np.sin(q), d[0] * np.sin(q) + d[2] * np.cos(q)
        f = np.hypot(x, z)
        up = max(d[1] / f, .035)
        S, s = np.full(H.shape, -20., np.float32), 1.5
        while s * c * up < 206: S = np.maximum(S, look(J + z / f * s, I + x / f * s) - s * c * up); s += max(1., s * .04)
        out.append(S)
    with gzip.open(os.path.join(TO, w.id, 'fell.bin.gz'), 'wb') as o: o.write(np.array(out, np.float16).tobytes())
    w.about['fell'] = dict(at=[float(k.x[0, 0] - m), float(k.z[0, 0] - m), b * c, h * c], size=[b, h, n], hours=[rise, sets])


if __name__ == '__main__':
    shade()
    w.save(show=sys.argv[1] if len(sys.argv) > 1 else None)

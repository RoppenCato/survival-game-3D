"""Skuggaby (Roy, 2026-12-29; read by north.py): a hill of low houses round the cave's mouth at the fjord's head. Three lanes lie bowed round the hall, one above the other on terraces hewn in the rock, each under its roof;
steps go up between them in three places, so that no lane is a blind end; every house stands on the upper side of its lane with its door to the south (Robin's rule), so that from the fjord one looks up into row over row of lit fronts.
What is what: `ROWS` which house stands where along a lane, `WAYS` the steps between the lanes, `LOOSE` what stands by itself. The pieces and their sizes: assets/models/cold_buildings.json (Clarence); `SIZE` for those not there yet.
Places are counted round C0: r metres from it, th degrees from south, east over nought."""
import json, os
import numpy as np
from base import *

HERE = os.path.dirname(os.path.abspath(__file__))
C0 = (10., -132.)
LANES = {'A': (79., 18.8), 'B': (96.5, 12.1), 'C': (114., 5.4)}          # how far out each lane lies, how high
ENDS = {'A': (-35.6, 32.6), 'B': (-35.2, 32.2), 'C': (-34.9, 31.9)}     # and from where to where
WEST, MID, EAST = -33., (9.5, 4.75, 0.), 30.                             # the flank ways run straight up, the one in the middle in a slow bend
EDGE = (3.4, 4.6)                                                       # outside its middle a terrace falls to the next between these
HALL = (66., 20.9)                                                      # where the hall's front stands, how high its floor
SHORE = 1.5
WAYS = [(a, b, t) for t in (WEST, EAST) for a, b in (('L', 'C'), ('C', 'B'), ('B', 'A'))] + [('L', 'C', MID[0]), ('C', 'B', MID[1]), ('B', 'A', MID[2])]      # from lane, to lane, th: the steps
MARKET = ('B', -13.8)                                                   # the market's great roof stands on lane B
SIZE = {'cold_rowhouse_1': (5.9, 8.9), 'cold_rowhouse_2': (5.9, 8.9), 'cold_rowhouse_3': (5.9, 8.9), 'cold_home': (5.32, 5.68), 'cold_weaver': (6.7, 8.7), 'cold_longhouse': (8.8, 18.9), 'cold_rockhouse': (6.1, 6.7),
        'cold_store': (4.6, 4.9), 'cold_smithy': (6.9, 6.3), 'cold_bath': (5.34, 6.34), 'cold_trollhome': (9.0, 9.9), 'cold_hall': (13.04, 20.54), 'boathouse': (6., 9.)}
HIGH = {'cold_rowhouse_1': (3.6, 7.7), 'cold_rowhouse_2': (3.6, 7.7), 'cold_rowhouse_3': (3.6, 7.7), 'cold_home': (3.4, 6.5), 'cold_weaver': (3.6, 7.3), 'cold_longhouse': (3.5, 7.6), 'cold_rockhouse': (3.5, 7.4), 'cold_store': (5.3, 7.9),
        'cold_smithy': (3.6, 6.6), 'cold_bath': (3.5, 5.7), 'cold_trollhome': (4.6, 9.6), 'cold_hall': (5.6, 12.4), 'boathouse': (3., 5.5)}
R1, R2, R3 = 'cold_rowhouse_1', 'cold_rowhouse_2', 'cold_rowhouse_3'
HO, WE, TR, RO, ST = 'cold_home', 'cold_weaver', 'cold_trollhome', 'cold_rockhouse', 'cold_store'
# along each lane from west to east: the houses; GAPS, from where to where there is room for them between the steps and the market. A kind may have a name, by which somebody lives there
ROWS = {'A': [[RO, TR + ':trolls', HO + ':skeggi'], [TR + ':olvir', R3 + ':snaefrid']],
        'B': [[HO, WE + ':asgerd'], [HO + ':bard'], [R2, R1, HO, R3, RO]],
        'C': [[RO, WE], [R2 + ':oddny', HO], [HO, TR, R1, RO]]}            # none like the one beside it (Angus, GD: they stood very alike)
GAPS = {'A': [(-29.4, -8.2), (8.2, 26.4)], 'B': [(-30.0, -20.7), (-7.1, -2.8), (2.8, 27.1)], 'C': [(-30.3, -21.0), (-6.9, 2.2), (7.3, 27.4)]}
# by themselves: x, z, how they look out (0 south), what
LOOSE = [('cold_longhouse:cookhouse', -44., 3., -10.), (ST + ':store', 40., -8.5, 14.), ('cold_bath', 53., 2., 24.), (HO + ':eilif', -62., 6., -16.), (R1, -72., 13., -24.), (ST, -56., 22., -20.),
         (R3, 70., -8., 18.), (HO, 80., 3., 26.), (WE, 84., 17., 20.),
         ('cold_smithy:smithy', 90., -36., -20.), (HO + ':ulfhild', 92., -50., -28.), (ST, 86., -20., -30.),
         (HO, 62., -78.5, -8.), (R1, 72., -80., -14.), (HO, 82.5, -77., -24.), (RO, 69., -59., -10.), (HO, 79.5, -58., -20.),                         # up on the slope east of the lanes
         (HO, -51., -57., 22.), (RO, -49.5, -69.5, 18.), (HO, -41.5, -77., 12.), (HO, -61.5, -47., 26.)]                                              # and west of them
NAUSTS = [(-19.6, -8.0, 11., 1.16, 3), (-7.4, -7.0, -9., .90, 2)]         # the boats' roofs by the water, a lane's roof with walls (mine): x, z, how it looks out, how large, how many pieces long
OPEN = {'C': [(-20.6, -7.6)], 'A': [(-7.6, -2.9), (2.9, 7.6)]}           # where a lane lies open: before the market and before the hall, so that both are seen from the fjord


def lips():
    """Where the terraces' faces go: not along the lanes in one line (Robin: walls never look square), but in short runs as the rock let them, out to a ledge and in again, some lower than the lane, and here and there no wall at all but
    the rock itself. {lane: [th], [how far out over the lane's own edge], [how much lower], [1 where the rock stands bare]}, each number holding for the run up to the next."""
    g, out = np.random.default_rng(23), {}
    for n, (R, _) in LANES.items():
        a, b = ENDS[n]
        most = {'A': 1.0, 'B': .7, 'C': 3.6}[n]
        th, T, L, D, K = a - 3, [], [], [], []
        while th < b + 3:
            T.append(th)
            near = min([abs(np.radians(th - t) * R) for lo, hi, t in WAYS if hi == n or lo == n])
            room = ss(3.4, 7., near) * (1 - .8 * ss(9., 6., abs(th + 11.) if n == 'C' else 99.))
            L.append(float(g.uniform(0, 1) ** .8 * most * room))
            D.append(float(g.uniform(-.1, 1.5) * room * (most > 2)))
            K.append(float(room > .7 and most > 2 and g.random() < .34))
            th += np.degrees(g.uniform(2.6, 5.6) / R)
        out[n] = np.array(T), np.array(L), np.array(D), np.array(K)
    return out


def lip(n, th):
    """At th on lane n: how much farther out the terrace goes than the lane needs, how much lower it is there, whether the rock is bare."""
    T, L, D, K = LIPS[n]
    i = np.clip(np.searchsorted(T, th) - 1, 0, len(T) - 2)
    return np.interp(th, T, L), np.interp(th, T, D), K[i]


DOOR = {}                                                               # where a house's door is: across, and out from its middle
CLEAR = 1.05                                                            # metres a door keeps to the side of a lane's post


def sizes():
    f = os.path.join(HERE, '../../assets/models/cold_buildings.json')
    if os.path.exists(f):
        for n, d in json.load(open(f)).items():
            if d.get('size') and d.get('doors') is not None: SIZE[n] = tuple(d['size'])
            if d.get('doors'): DOOR[n] = d['doors'][0]['at'][0], d['doors'][0]['at'][2]
            if d.get('roof') and n in HIGH: HIGH[n] = d['roof']['eave'], d['roof']['ridge']


sizes()
LIPS = lips()


def polar(x, z):
    """How far from C0, and the way round in degrees."""
    return np.hypot(x - C0[0], z - C0[1]), np.degrees(np.arctan2(x - C0[0], z - C0[1]))


def at(r, th): return C0[0] + r * np.sin(np.radians(th)), C0[1] + r * np.cos(np.radians(th))


def ends_of(a, b):
    """Where steps begin and end: r and height at the foot and at the head."""
    rb, yb = LANES[b]
    if a == 'L': return rb + 12.6, SHORE, rb + 2.9, yb
    ra, ya = LANES[a]
    return ra - 2.9, ya, rb + 2.9, yb


def ground(x, z):
    """How high the ground of the town lies (asked only for the low ground at the fjord's head), and which terrace a place belongs to."""
    r, th = polar(x, z)
    T = np.interp(r, (112, 117, 131, 134, 150), (2.4, 1.9, SHORE - .3, .55, .35))
    T = T + ss(131., 126., r) * ss(112., 119., r) * np.clip(noise(x, z, 13, 720) + .15, 0, 1) * 2.6                      # snow and stones lie up against the foot of the lowest wall, here more, there less
    which = np.zeros(x.shape, int)
    for k, (n, lo) in enumerate((('C', 'L'), ('B', 'C'), ('A', 'B'))):
        R, y = LANES[n]
        a, b = ENDS[n]
        far, down, bare = lip(n, th)
        out = R + EDGE[0] + (EDGE[1] - EDGE[0]) * .5 + noise(x, z, 9, 700 + k) * .25 + far
        t = ss(out + .65 + bare * 1.5, out - .65, r)
        y = y - down * ss(R + 2.9, R + 4.6, r)
        if n == MARKET[0]:                                               # it bears the market on a bulge of its own
            mx, mz = at(R, MARKET[1])
            t = np.maximum(t, ss(12.3, 10.9, np.hypot(x - mx, z - mz)))
        side = np.minimum(th - a, b - th)                                 # past its ends the terrace runs out into the slope
        t = t * ss(-1.6, .8, side)
        slope = np.interp(r, (52, 134), (17.6, 1.2)) + noise(x, z, 13, 710) * .5
        T = np.where(side > -9, np.maximum(T, T + (y - T) * t), T)
        T = np.where((side < 2) & (r < 124), T + (np.maximum(slope, T) - T) * ss(1.6, -3.5, side) * (r < R + 9), T)
        which = np.where((t > .5) & (side > 0), k + 1, which)
    # the hall's own floor, and the broad steps before it
    hw = ss(9.6, 7.6, np.abs(x - C0[0]))
    T = np.where(r < 76, T + (np.interp(r, (HALL[0], HALL[0] + 1.6, HALL[0] + 6.), (HALL[1], HALL[1], LANES['A'][1])) - T) * hw, T)
    # the steps
    for a, b, th0 in WAYS:
        r0, y0, r1, y1 = ends_of(a, b)
        px, pz = at((r0 + r1) / 2, th0)
        c, s = np.cos(np.radians(th0)), np.sin(np.radians(th0))
        u, v = (x - px) * c - (z - pz) * s, (x - px) * s + (z - pz) * c           # across and out
        L = (r0 - r1) / 2
        h = y0 + (y1 - y0) * np.clip((L - v) / (2 * L), 0, 1)
        t = ss(3.7, 2.6, np.abs(u)) * ss(L + 1.2, L + .2, np.abs(v))
        T = T + (h - T) * t
    return T, which


# ---------------------------------------------------------------- what stands there

def houses():
    """[(kind, x, z, yaw, floor, name)]: the yaw as the game counts it, 0 looks south."""
    out = []
    posts = {n: [] for n in LANES}
    for k, x, z, a, y, long in lanes(bare=True):
        n = min(LANES, key=lambda q: abs(LANES[q][1] - y))
        if abs(LANES[n][1] - y) < .3 and k in ('cold_lane_1', 'cold_lane_2', 'cold_lane_3') and abs(np.cos(a - np.arctan2(x - C0[0], z - C0[1]))) < .3: posts[n].append(float(np.degrees(np.arctan2(x - C0[0], z - C0[1]))))
    part = lambda k: (k.split(':') + [''])[:2]
    for n, parts in ROWS.items():
        R, y = LANES[n]
        for L, (a, b) in zip(parts, GAPS[n]):
            L, N = zip(*map(part, L))
            w = [SIZE[k][0] + (1.0 if k != RO else 2.2) for k in L]
            back = [R - 3.5 - SIZE[k][1] * .72 for k in L]
            need = [np.degrees(q / r) for q, r in zip(w, back)]
            left = (b - a) - sum(need)
            if left < -.6: print('! row %s, %s: %.1f degrees too little' % (n, ' '.join(L), -left))
            t = before = a + max(0, left) / (2 * len(L))
            for k, q, who in zip(L, need, N):
                th = t + q / 2
                t += q + max(0, left) / len(L)
                s = np.sin(len(out) * 2.4 + 1.)                          # none stands quite as the next: a little turned, a little back
                back_, yaw = R - 3.5 - SIZE[k][1] / 2 - (.45 + .45 * np.sin(len(out) * 3.7)) * (k != TR), np.radians(th + 5. * s)
                x, z = at(back_, th)
                # the roof's posts stand in the middle of each length: a door lies between two of them, so the house goes along the lane until its door is clear
                dx, dz = x + DOOR[k][0] * np.cos(yaw) + DOOR[k][1] * np.sin(yaw), z - DOOR[k][0] * np.sin(yaw) + DOOR[k][1] * np.cos(yaw)
                off = min(((np.degrees(np.arctan2(dx - C0[0], dz - C0[1])) - q_) * np.pi / 180 * (R - 2.45) for q_ in posts[n]), key=abs, default=9.)
                if abs(off) < CLEAR:                                     # to that side where it does not come into its neighbour: the snow on one's eaves hung inside the other
                    th = min((th + np.degrees((g * CLEAR - off) / back_) for g in ((1, -1) if off >= 0 else (-1, 1))), key=lambda e: max(0, before - (e - q / 2)) + max(0, e + q / 2 - b))
                    x, z = at(back_, th)
                before = th + q / 2
                out.append((k, float(x), float(z), float(np.radians(th + 5. * s)), y, who))
    x, z = at(HALL[0] - SIZE['cold_hall'][1] / 2, 0)
    out.append(('cold_hall', x, z, 0., HALL[1], 'hall'))
    for k, x, z, a in LOOSE: out.append((part(k)[0], x, z, float(np.radians(a)), None, part(k)[1]))
    return out


def lanes(bare=False):
    """What stands over the lanes: [(piece, x, z, yaw, y, how much longer than it is made)]. A straight piece runs along its own z; a crossing's arms are south, north, east as it is made (tee: no west)."""
    out = []
    mx, mz = at(LANES['B'][0], MARKET[1])
    out.append(('cold_market', mx, mz, np.radians(MARKET[1]), LANES['B'][1], 1.))
    nodes = {'A': [(WEST, 'corner', 0), (MID[2], 'cross', 0), (EAST, 'corner', -90)], 'B': [(WEST, 'tee', 0), (MID[2], 'tee', 90), (MID[1], 'tee', -90), (EAST, 'tee', 180)],
             'C': [(WEST, 'tee', 0), (MID[1], 'tee', 90), (MID[0], 'tee', -90), (EAST, 'tee', 180)]}
    for n, (R, y) in LANES.items():
        half = np.degrees(4. / R)
        stops = []
        for th, kind, turn in sorted(nodes[n]):
            x, z = at(R, th)
            out.append((f'cold_lane_{kind}', x, z, np.radians(th + turn), y, 1.))
            stops.append((th - half, th + half))
        if n == MARKET[0]: stops.append((MARKET[1] - np.degrees(10.1 / R), MARKET[1] + np.degrees(10.1 / R)))
        stops.sort()
        for (_, a), (b, _) in zip(stops, stops[1:]):
            long = np.radians(b - a) * R
            if long < .25: continue
            k = max(1, int(round(long / 4.)))
            for i in range(k):
                th = a + (b - a) * (i + .5) / k
                if not bare and any(p < th < q for p, q in OPEN.get(n, [])): continue
                x, z = at(R, th)
                out.append((f'cold_lane_{1 + (i * 2 + len(out)) % 3}' if long / k > 2.5 else 'cold_lane_1', x, z, np.radians(th) + np.pi / 2, y, long / k / 4. * 1.045))
    for a, b, th in WAYS:
        r0, y0, r1, y1 = ends_of(a, b)
        lo, hi = (r0 - 1.2 if a == 'L' else LANES[a][0] - 4.), LANES[b][0] + 4.
        k = max(1, int(round((lo - hi) / 4.)))
        h = lambda r: y0 + (y1 - y0) * np.clip((r0 - r) / (r0 - r1), 0, 1)
        for i in range(k):
            r = lo + (hi - lo) * (i + .5) / k
            x, z = at(r, th)
            out.append(('cold_lane_1', x, z, np.radians(th), h(r), (lo - hi) / k / 4. * 1.02))
        if a == 'L':
            x, z = at(lo + 1., th)
            out.append(('cold_lane_mouth', x, z, np.radians(th), h(lo + 1.), 1.))
    return out


def corners(x, z, yaw, w, l):
    c, s = np.cos(yaw), np.sin(yaw)
    return [(x + u * c + v * s, z - u * s + v * c) for u, v in ((-w / 2, -l / 2), (w / 2, -l / 2), (w / 2, l / 2), (-w / 2, l / 2))]


def draw(d, to, scale):
    for k, x, z, a, y, long in lanes():
        P = corners(x, z, a, *((19, 19) if k == 'cold_market' else (6.6, 2.4) if 'mouth' in k else (6.6, 4 * long) if k[-1] in '123' else (8, 8)))
        d.polygon([to(p) for p in P], outline=(150, 100, 40), fill=(232, 214, 180) if scale > 3 else None)
    for k, x, z, a, y, _ in houses():
        P = corners(x, z, a, *SIZE[k])
        d.polygon([to(p) for p in P], outline=(20, 20, 30), fill=(70, 60, 80))
        m = np.array(P[2]) / 2 + np.array(P[3]) / 2
        d.ellipse([to(m)[0] - 3, to(m)[1] - 3, to(m)[0] + 3, to(m)[1] + 3], fill=(240, 150, 50))
        if scale > 3: d.text((to((x, z))[0] - 14, to((x, z))[1] - 5), k.replace('cold_', ''), fill=(255, 255, 255))


BOX = (-112., -126., 240, 176)
FINE = 4


def raster(k):
    """The roofs as heights over the sea and what colour is seen of each spot."""
    x, z = np.meshgrid(BOX[0] + (np.arange(BOX[2] * FINE) + .5) / FINE, BOX[1] + (np.arange(BOX[3] * FINE) + .5) / FINE)
    R, W = np.full(x.shape, -99.), np.zeros(x.shape + (3,))
    H, x0, z0 = k['H'], k['x'][0, 0], k['z'][0, 0]

    def lay(X, Z, a, w, l, eave, ridge, y, out, front, lit=False):
        c, s = np.cos(a), np.sin(a)
        n = int((max(w, l) + 3) * FINE)
        i, j = int((X - BOX[0]) * FINE), int((Z - BOX[1]) * FINE)
        q = slice(max(0, j - n), j + n), slice(max(0, i - n), i + n)
        u, v = (x[q] - X) * c - (z[q] - Z) * s, (x[q] - X) * s + (z[q] - Z) * c
        m = (np.abs(u) < w / 2 + out) & (np.abs(v) < l / 2 + (out if front else 0))
        h = y + ridge - (ridge - eave) * np.abs(u) / (w / 2 + out)
        m &= h > R[q]
        R[q] = np.where(m, h, R[q])
        roof = np.array((104, 124, 180)) * np.clip(1 - .16 * np.sign(u) * np.cos(a - .8), .7, 1.2)[..., None]
        if front:
            wall = np.where(((np.abs(np.abs(u) - w * .26) < .45) | (np.abs(u) < .5))[..., None], (240, 160, 66), (46, 42, 58))
            roof = np.where(((v > l / 2 + out - .6))[..., None], wall, roof)
        if lit: roof = np.where((np.abs(u) > w / 2 + out - .5)[..., None], (190, 122, 58), roof)      # what is lit under its eaves
        W[q] = np.where(m[..., None], roof, W[q])

    g = lambda X, Z: float(bil(H, np.array([X - x0]), np.array([Z - z0]))[0])
    for n, X, Z, a, y, _ in lanes():
        if n == 'cold_market': lay(X, Z, a, 17., 19., 4.0, 12.2, y, .5, False)
        else: lay(X, Z, a, 5.2, 4.1, 3.8, 6.35, y, .7, False)
    for n, X, Z, a, y, _ in houses(): lay(X, Z, a, *SIZE[n], *HIGH[n], g(X, Z) if y is None else y, .5, True)
    return R, W


def at_raster(R, W, px, pz):
    i, j = ((px - BOX[0]) * FINE).astype(int), ((pz - BOX[1]) * FINE).astype(int)
    ok = (i >= 0) & (j >= 0) & (i < R.shape[1]) & (j < R.shape[0])
    i, j = np.where(ok, i, 0), np.where(ok, j, 0)
    return np.where(ok, R[j, i], -99.), W[j, i]

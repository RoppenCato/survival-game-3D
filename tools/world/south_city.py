"""Steinborg: its streets, squares, wall, castle and plots, as data and rules (Vern, for Angus, GD, 2026-12-29). The streets are given by the points they go through and how high they lie there; the houses are laid along them by lot, each looking at
its own street; the ground is then drawn over streets, squares, floors and the wall's foot like a cloth. Nothing here knows of the game: south.py lays it out in things."""
import numpy as np
from base import along, fill, ss, blur, fbm
from south_land import ROCK, QUAY, rock_d, hill
from south_wall import follow, levels, ends, yaw, SPAN, STEP

SEED = 4021
BOX = (-190., -30., 190., 420.)          # x0, z0, x1, z1: the ground this file has a say in

# name: how broad, what it is paved with, the points it goes through (x, z, y), and how the houses stand along it: '' none, 'L' and 'R' on that side only (left and right as one goes along)
STREETS = {
    'strand': (7.0, 'gravel', [(-150, 372, 3.0), (-95, 374, 2.5), (-40, 377, 2.3), (0, 378, 2.3), (45, 377, 2.3), (100, 374, 2.5), (150, 371, 3.0)], ''),
    'gateway': (6.4, 'cobble', [(0, 380, 2.3), (0, 366, 3.2), (0, 352, 4.2), (0, 338, 4.8)], ''),
    'long': (5.6, 'cobble', [(0, 340, 4.7), (-4, 325, 6.4), (5, 308, 8.4), (6, 292, 8.5), (-12, 278, 9.0), (-38, 262, 12.0), (-50, 243, 15.0), (-36, 224, 18.0), (-6, 214, 21.0), (28, 209, 24.0), (54, 194, 27.4), (56, 175, 30.4), (36, 163, 33.0), (10, 160, 34.4), (-14, 148, 37.6), (-37, 135, 41.4),
             (-41, 119, 45.2), (-24, 107, 49.0), (6, 102, 52.6), (36, 98, 57.0), (57, 84, 62.6), (66, 64, 68.6), (63, 48, 73.4), (54, 42, 76.0), (40, 42, 76.0)], 'LR'),
    'west': (4.2, 'earth', [(-4, 326, 6.0), (-40, 325, 6.4), (-76, 314, 7.8), (-97, 292, 10.0), (-100, 264, 12.6), (-84, 246, 14.4), (-50, 243, 15.0)], 'LR'),
    'east': (4.2, 'earth', [(-1, 332, 5.4), (40, 331, 6.0), (78, 319, 7.6), (101, 296, 9.8), (104, 266, 12.8), (92, 238, 17.2), (76, 214, 22.2), (54, 194, 27.4)], 'LR'),
    'cross': (4.0, 'earth', [(18, 293, 8.5), (56, 288, 9.0), (100, 296, 9.8)], 'LR'),
    'kiln': (3.6, 'earth', [(-14, 277, 9.2), (-54, 285, 9.8), (-97, 292, 10.0)], 'LR'),
    'steps': (3.6, 'stair', [(16, 282, 8.5), (15, 258, 13.2), (8, 236, 17.4), (4, 212, 21.6)], 'LR'),
    'middle': (3.6, 'earth', [(15, 258, 13.2), (46, 254, 13.6), (76, 262, 13.0), (104, 266, 12.8)], 'LR'),
    'westgate': (4.2, 'earth', [(-124, 262, 12.4), (-100, 264, 12.6)], ''), 'eastgate': (4.2, 'earth', [(128, 258, 13.4), (104, 266, 12.8)], ''),
    'church': (4.0, 'cobble', [(-36, 224, 18.0), (-64, 220, 21.2), (-87, 203, 25.4), (-92, 180, 29.6), (-79, 157, 34.6), (-57, 144, 38.4), (-37, 135, 41.4)], 'LR'),
    'priest': (3.4, 'stair', [(4, 212, 21.6), (-9, 198, 26.6), (-23, 189, 31.0), (-32, 186, 32.4)], ''),
    'upper': (4.0, 'cobble', [(54, 194, 27.4), (80, 187, 29.0), (90, 166, 32.0), (84, 142, 37.4), (66, 122, 43.8), (44, 112, 49.4), (24, 104, 52.4)], 'LR'),
    'hoist': (3.4, 'stair', [(12, 152, 35.4), (10, 134, 41.8), (4, 116, 48.4), (3, 104, 52.4)], 'LR'),
    # the lanes within the blocks, so narrow that two carts do not meet: along the slope they lie level, up it they are steps
    'mintgang': (3.0, 'lane', [(12.6, 250, 14.7), (-6, 249, 14.8), (-24, 247, 15.0), (-42, 241, 15.5)], 'LR'),
    'kettle': (3.0, 'lane', [(9.5, 240, 16.6), (28, 239, 17.2), (50, 240, 17.6), (70, 236, 18.4), (87, 230, 18.9)], 'LR'),
    'sill': (3.0, 'lane', [(10.2, 136, 41.1), (28, 139, 41.4), (46, 135, 42.3), (66, 122, 43.8)], 'LR'),
    'flax': (3.0, 'lane', [(9.2, 131.5, 42.7), (-8, 130, 42.7), (-24, 127, 43.0), (-40, 126, 43.4)], 'LR'),
    'monk': (3.2, 'stair', [(18, 211, 23.0), (21, 198, 26.4), (17, 184, 30.8), (13, 171, 34.3)], 'LR'),
    'bellgang': (3.0, 'lane', [(-24, 183, 32.6), (-10, 176, 33.3), (1, 168, 34.3)], 'LR'),
    'scar': (2.8, 'lane', [(57, 176, 30.2), (72, 172, 31.0), (88, 171, 31.2)], 'LR'),
    'goat': (3.0, 'stair', [(34, 162, 33.2), (43, 150, 37.6), (46, 135, 42.3)], 'LR'),
    'tanner': (2.8, 'lane', [(57, 289, 9.0), (60, 308, 7.7), (57, 328, 6.4)], 'LR'),
    'cooper': (2.8, 'lane', [(-54, 285, 9.8), (-50, 304, 8.1), (-48, 325, 6.4)], 'LR'),
    'eel': (2.8, 'lane', [(-12, 297, 8.5), (-30, 302, 8.3), (-50, 304, 8.1)], 'LR'),
    'crook': (2.8, 'lane', [(24, 301, 8.5), (41, 307, 8.0), (60, 308, 7.7)], 'LR')}

# squares: x, z, half its breadth and depth, turned, y, what with
SQUARES = {'market': (6, 293, 21, 13.5, .10, 8.5, 'cobble'), 'cloth': (14, 163, 17, 10.5, -.12, 34.4, 'cobble'), 'harbour': (0, 378, 26, 5.6, 0, 2.2, 'cobble'), 'top': (6, 104, 10, 6, 0, 52.7, 'cobble'), 'mint': (-44, 238, 9, 7, .4, 15.6, 'cobble')}

# the churchyard: an oval on a ledge of its own; the church lies along x with its door in the south and its tower in the west
CHURCH = {'x': -46., 'z': 186., 'a': 25., 'b': 17., 'y': 32.6, 'turn': -.10}

# The line the wall follows from the great gate to the castle's rock, west and east, and what stands on it (south_wall.py)
GATE = (0., 353., 4.4)
WEST = [(0, 353), (-14, 353), (-40, 352), (-74, 343), (-103, 317), (-119, 285), (-124, 262), (-122, 238), (-113, 202), (-101, 167), (-86, 134), (-67, 104), (-42, 76)]
WEST_ON = [(-34, 353, 'drum'), (-72, 344, 'half'), (-104, 316, 'cone'), (-118, 287, 'half'), (-124, 262, 'saddle'), (-122, 236, 'drum'), (-112, 200, 'roofed'), (-100, 165, 'drum'), (-84, 132, 'half'), (-68, 105, 'cone')]
EAST = [(0, 353), (14, 353), (42, 353), (78, 344), (109, 318), (125, 284), (128, 258), (125, 232), (116, 196), (108, 160), (99, 128), (92, 98), (82, 72), (58, 52)]
EAST_ON = [(35, 353, 'drum'), (74, 345, 'roofed'), (108, 319, 'drum'), (124, 286, 'half'), (128, 258, 'saddle'), (125, 230, 'cone'), (116, 196, 'half'), (108, 160, 'drum'), (99, 128, 'roofed'), (91, 97, 'drum')]
CASTLE_ON = [(20, 'broad'), (56, 'slim'), (118, 'open'), (166, 'strong'), (206, 'square'), (254, 'watch'), (262, 'slim'), (312, 'open')]          # degrees round the rock from the gate in the east, southward: no tower is its neighbour's twin (Lloyd, 2026-12-31): walks at 13.6, 15.4, 16.4, 18 and 20.8 m, three pointed roofs
# The castle's two yards (Lloyd, 2026-12-31): the lower one at the gate, falling a little toward the south, and the higher one behind a wall of its own, 4.5 m over it, with the keep on a knoll. The ring's walls step up and down with them.
UPPER, KNOLL = 80.5, 1.6
WARD = [(-31.4, 41.), (-27., 41.), (-27., 52.5), (28.4, 52.5), (28.4, 23.2)]          # the higher yard's edge, from the ring in the west to the top of the ramp; the lower ground on its right
STAIR = (20., 52.5)
KEEP = (13., 28.5)


def ringlevel(x, z):
    """How high the ring's foot should stand there."""
    if z > 62: return 73.
    if z > 50 and x < 20: return 76.
    if x < 20 or z < 22: return UPPER
    return 79. if z < 34 else ROCK['top']


def yard(x, z):
    """How high the ground lies within the ring."""
    low = ROCK['top'] - 3. * ss(52, 66, z) * ss(16, 0, x)
    ramp = ROCK['top'] + 3. * np.clip((36 - z) / 15, 0, 1)
    y = np.where((x > 27.1) & (z < 48), ramp, low)
    top = UPPER + KNOLL * (1 - ss(.7, 4.4, bank(x, z)))
    top = top + (np.minimum(ramp, 79.) - top) * ss(22.5, 30, x) * ss(26, 22.5, z)          # it falls evenly to the ramp's top: a step there, and nobody of the castle's came up (net.gd takes no more than 1 m in 1 m)
    high = ((z < 51.2) & (x < 27.1) & (x > -25.7)) | ((z < 39.7) & (x < 27.1)) | (z < 22.5)
    y = np.where(high, top, y)
    under = UPPER - 1. - np.maximum(0, z - STAIR[1]) * .2 / .31          # the great stair is laid on ground, not hung in the air: people walk no floor that is 2.6 m over it
    return np.where((np.abs(x - STAIR[0]) < 1.6) & (z > 50.8) & (z < STAIR[1] + 7.8), np.maximum(y, under), y)


def bank(x, z):
    """Metres out from the keep's foot: its knoll falls there."""
    return np.hypot(np.maximum(np.abs(x - KEEP[0]) - 9.2, 0), np.maximum(np.abs(z - KEEP[1] - 1.4) - 13.3, 0))


# Before the great gate a cleft is cut through the road, with a bridge of timber over it, and on its far side stands a gate of its own, lower than the castle's, with a wall that leans against the broad tower (Lloyd, 2026-12-31). The road is where it was.
OUTER = (57.9, 43.35, 75.2, 66.4)                                      # x, z, foot, which way it looks (degrees)
CLEFT = [(52.5, 45.4), (52.8, 41.5), (53.6, 34.), (55.5, 22.)]
OVER = [(55.5, 42.5), (49.75, 41.6)]                                   # the bridge


def cleft(x, z, H):
    """The heights with the cleft before the gate cut into them, its floor falling to the open cliff in the north."""
    d, t = np.full(x.shape, 1e9), np.zeros(x.shape)
    far = 0.
    for a, b in zip(np.array(CLEFT[:-1]), np.array(CLEFT[1:])):
        e = b - a
        u = np.clip(((x - a[0]) * e[0] + (z - a[1]) * e[1]) / (e @ e), 0, 1)
        q = np.hypot(x - a[0] - e[0] * u, z - a[1] - e[1] * u)
        t = np.where(q < d, far + u * np.hypot(*e), t)
        d = np.minimum(d, q)
        far += np.hypot(*e)
    return np.minimum(H, OUTER[2] - 4.6 - t * .45 + np.maximum(0, d - 1.5) * 7)


def bevel(x, z, H, wall, town, steep=.5):
    """The hill west of the town where its wall climbs to the castle's rock: it stood a man's height over the wall's battlements, cut off three metres before them as a cliff of bare ground nobody could see the wall behind. Now it falls gently to the wall's foot."""
    P = [(q['x'], q['z'], q['y']) for q in wall if q['z'] < 122]
    if len(P) < 2: return H
    d, y = np.full(H.shape, 1e9), np.zeros(H.shape)
    for (ax, az, ay), (bx, bz, by) in zip(P, P[1:]):
        L = (bx - ax) ** 2 + (bz - az) ** 2
        if L > 400: continue
        t = np.clip(((x - ax) * (bx - ax) + (z - az) * (bz - az)) / max(L, 1e-6), 0, 1)
        e = np.hypot(x - ax - t * (bx - ax), z - az - t * (bz - az))
        d, y = np.where(e < d, e, d), np.where(e < d, ay + t * (by - ay), y)
    return np.where(~town & (d < 60), np.minimum(H, y + .2 + steep * np.maximum(0, d - 4.5)), H)


def verge(x, z, H, road):
    """The heights with the road to the castle carried on a pace under its parapets: it ended before them, and the cliff's edge showed as plates of bare rock along the paving."""
    road = road & (np.hypot(x - 60, z - 60) < 27) & (H > 62) & ((x > 57) | (z > 50))
    i, j = (slice(v.min() - 3, v.max() + 4) for v in np.nonzero(road))
    part, on = H[i, j].copy(), road[i, j]
    for _ in range(3):          # a hole or a hump in the paving itself, where the ground under the rock's edge had been cut away: as high as the paving round it
        y = np.where(on, part, np.nan)
        m = np.nanmedian(np.stack([np.roll(y, (a, b), (0, 1))[on] for a in (-2, -1, 0, 1, 2) for b in (-2, -1, 0, 1, 2)]), 0)
        part[on] = np.where(np.abs(part[on] - m) > .9, m, part[on])
    H = H.copy()
    H[i, j] = part
    up, y = np.full(H.shape, -1e9), np.where(road, H, -1e9)
    for i in (-1, 0, 1):
        for j in (-1, 0, 1): up = np.maximum(up, np.roll(y, (i, j), (0, 1)))
    H = np.where(~road & (up > 0) & (H > up - 60) & (H < up), np.maximum(H, up - .12), H)
    y = np.where(road, H, -1e9)          # and the trench between it and the castle's own rock is filled: the rock comes down to the road there
    for _ in range(5):
        u = y.copy()
        for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)): u = np.maximum(u, np.roll(y, (i, j), (0, 1)))
        y = u
    trench = ~road & (x > 56.5) & (x < 64) & (z > 46) & (z < 57.6 - (x - 60) * .3) & (y > 0) & (H < y - .3)
    H = np.where(trench, y - .2, H)
    rock = ~road & (x > 56.5) & (x < 64) & (z > 46) & (z < 59)          # and the rock comes down to its edge in a slope, not as a plate on end
    for _ in range(2):
        m = sum(np.roll(H, (i, j), (0, 1)) for i in (-1, 0, 1) for j in (-1, 0, 1)) / 9
        H = np.where(rock, np.where(H < m, m, np.minimum(H, m + .5)), H)
    return H


def shelf(x, z, H, kept):
    """The heights with a level place beside the road under the castle's cliff, where a bench stands and one looks out over the sea (the island's high place, heights.py)."""
    v = ss(1.65, 1., np.hypot((x - 53.8) / 6.5, (z - 75.6) / 5.5))
    up = np.maximum(H, H + (64. - H) * v)
    up = np.where(np.hypot(x - 56, z - 76) < 3.6, np.minimum(up, 64.), up)
    return np.where(kept, H, up)


def outwork():
    """The outer gate's pieces, as south_wall.py builds them, and the end of its wall over the cliff: (x, z, foot, yaw)."""
    from south_wall import _go
    x, z, y, a = OUTER
    h = np.pi - np.radians(a)
    c = np.array([np.cos(h), np.sin(h)])
    p = np.array([x, z]) + 3 * c
    m = p + 3 * c
    _, _, m2, h2 = _go(p + 6 * c, h, np.radians(30), 1)
    piece = lambda k, m, h, b, n: dict(k=k, x=float(m[0]), z=float(m[1]), h=float(h), y=y, bend=b, step=0, s=1, n=n)
    e = np.array([x, z]) - 6 * c
    return [piece('saddle', (x, z), h, 0, 'city_gateSmall_2'), piece('length', m, h, 0, 'city_wall_3'), piece('length', m2, h2, 30, 'city_wallOut30_1')], (float(e[0]), float(e[1]), y, float(np.radians(a)))
OLD = {'broad': 'cone', 'square': 'cone', 'strong': 'cone', 'open': 'cone'}          # what stands there of the town's own kind while the castle's pieces are not made


def castle_line(inn=4.6):
    """The castle's wall: along the edge of its rock, from the gate in the east round by the south."""
    q, t = ROCK, np.linspace(0, 2 * np.pi, 120, endpoint=False)
    r = 1 + .045 * np.sin(3 * t + 1.0) + .03 * np.sin(5 * t + 2.2) - inn / min(q['a'], q['b'])
    n = (np.abs(np.cos(t)) ** 2.5 + np.abs(np.sin(t)) ** 2.5) ** (1 / 2.5)
    return np.stack([q['x'] + np.cos(t) / n * r * q['a'], q['z'] + np.sin(t) / n * r * q['b']], 1)


def walls(ground, own=False):
    """The town's wall in two halves, west and east, and the castle's ring. The streets that go out by the side gates are led to where these came to stand."""
    W = follow(WEST, WEST_ON, ground, 1, 'gate', y=GATE[2], seed=3)
    E = follow(EAST, EAST_ON, ground, -1, 'gate', y=GATE[2], seed=4)[1:]          # the great gate is in the west's half
    C = castle_line()
    marks = []
    for d, k in CASTLE_ON:
        i = int(round(d / 3)) % 120
        marks.append((*C[i], k))
    if own:                                                            # Murray, AD's own castle
        K = follow(C, marks, lambda x, z: ROCK['top'], 1, 'cgate', y=ROCK['top'], closed=True, plain=0, seed=5, bends=(0, 30, -30))
        levels(K, ringlevel, ROCK['top'])
    else: K = follow(C, [(*q[:2], OLD.get(q[2], 'half')) for q in marks], lambda x, z: ROCK['top'], 1, 'saddle', y=ROCK['top'], closed=True, plain=0, seed=5)
    for k, P, inner in (('westgate', W, (-100, 264, 12.6)), ('eastgate', E, (104, 266, 12.8))):
        q = next(q for q in P if q['k'] == 'saddle')
        out = np.array([np.sin(yaw(q)), np.cos(yaw(q))])
        a, b = np.array([q['x'], q['z']]) + out * 7, np.array([q['x'], q['z']]) - out * 5
        STREETS[k] = (*STREETS[k][:2], [(*a, q['y']), (q['x'], q['z'], q['y']), (*b, q['y'] + .1), inner], '')
    return W, E, K


def town(W, E):
    """What lies within the wall, as an outline."""
    return np.vstack([ends(W)[::-1], ends(E)[::1], [[ROCK['x'] + 20, ROCK['z'] + 10], [ROCK['x'] - 20, ROCK['z'] + 10]]])


_LAID = {}


def street(k):
    """Its points a metre apart: x, z, y. The heights are smoothed so that no step is felt where a slope changes; on a square the street lies as the square does, and where it meets a street that was there before it, as that one does."""
    if k in _LAID: return _LAID[k]
    L = along(STREETS[k][2], 1.)
    P = np.pad(L[:, 2], 6, mode='edge')
    n = len(L)
    e = np.minimum(np.arange(n), np.arange(n)[::-1])
    y = np.where(e < 6, L[:, 2], np.convolve(P, np.ones(13) / 13, 'valid'))
    want = np.full(n, np.nan)
    for q in list(STREETS)[:list(STREETS).index(k)]:
        M = street(q)
        d = np.hypot(L[:, 0, None] - M[None, :, 0], L[:, 1, None] - M[None, :, 1])
        i = d.argmin(1)
        on = d.min(1) < STREETS[q][0] / 2 + .8
        want[on] = M[i[on], 2]
    for q in SQUARES.values():
        on = oval(L[:, 0], L[:, 1], q, 4.) < 1.08
        want[on] = q[5]
    I = np.nonzero(np.isfinite(want))[0]
    if len(I):
        off = want[I] - y[I]
        for i in range(n):                                             # what the fixed places lie over the plan, let go of over some twenty metres
            j = np.searchsorted(I, i)
            l, r = I[j - 1] if j > 0 else None, I[j] if j < len(I) else None
            if r == i: L[i, 2] = want[i]
            elif l is None: L[i, 2] = y[i] + off[j] * max(0, 1 - (r - i) / 22)
            elif r is None: L[i, 2] = y[i] + off[j - 1] * max(0, 1 - (i - l) / 22)
            else:
                t = (i - l) / (r - l)
                a, b = off[j - 1] * max(0, 1 - (i - l) / max(22, 0)), off[j] * max(0, 1 - (r - i) / 22)
                L[i, 2] = y[i] + (off[j - 1] * (1 - t) + off[j] * t if r - l < 44 else a + b)
        P = np.pad(L[:, 2], 3, mode='edge')
        L[:, 2] = np.where(np.isfinite(want), L[:, 2], np.convolve(P, np.ones(7) / 7, 'valid'))
    else: L[:, 2] = y
    _LAID[k] = L
    return L


def side(L):
    """The way it goes at each point, and what lies to its right."""
    T = np.gradient(L[:, :2], axis=0)
    T /= np.linalg.norm(T, axis=1)[:, None]
    return T, np.stack([-T[:, 1], T[:, 0]], 1)


def in_box(x, z, q, grow=0.):
    """How far within a turned rectangle (x, z, half breadth, half depth, turn): 0 at its middle, 1 at its edge."""
    c, s = np.cos(q[4]), np.sin(q[4])
    u, v = (x - q[0]) * c - (z - q[1]) * s, (x - q[0]) * s + (z - q[1]) * c
    return np.maximum(np.abs(u) / (q[2] + grow), np.abs(v) / (q[3] + grow))


def oval(x, z, q, p=3.):
    c, s = np.cos(q[4]), np.sin(q[4])
    u, v = (x - q[0]) * c - (z - q[1]) * s, (x - q[0]) * s + (z - q[1]) * c
    return (np.abs(u / q[2]) ** p + np.abs(v / q[3]) ** p) ** (1 / p)


# ---------------------------------------------------------------- the plots

# what stands along the streets: which house (a row of assets/models/city_buildings.json), how much of it there is in the lower town and in the upper. Sizes come with the house (south_kit.size).
KINDS = {'city_narrow_1': (8, 5), 'city_narrow_2': (7, 3), 'city_narrow_3': (6, 4), 'city_tall_1': (5, 9), 'city_tall_2': (4, 8), 'city_tall_3': (5, 7), 'city_broad_1': (3, 3), 'city_broad_2': (3, 4), 'city_merchant_1': (2, 5), 'city_merchant_2': (2, 5), 'city_poor_1': (4, 1), 'city_poor_2': (4, 1),
         'city_smithy_1': (1.2, .3), 'city_potter_1': (1.2, .3), 'city_dyer_1': (1.2, .2), 'city_cooper_1': (1.2, .3), 'city_shoemaker_1': (1.2, .8), 'city_comber_1': (.8, .8), 'city_baker_1': (1., .8), 'city_weaver_1': (1.2, .8)}
# how many of a street's houses have a storey over the ground floor: two of three where the great people live and trade, hardly one in the lanes (Angus, GD, 2026-12-31)
HIGH = {'square market': .86, 'square cloth': .75, 'square mint': .6, 'long': .68, 'upper': .6, 'church': .5, 'cross': .35, 'west': .22, 'east': .22}
# so many houses stand wall to wall before there is an alley, or a gap for a yard, a tree, a bed of leeks (every third time)
ROW_OF, YARD, ALLEY = (4, 8), (4.2, 7.5), (1.5, 2.1)


def lots(W, E, K, kinds, keep=(), seed=SEED):
    """Every house of the town: kind, x, z, a (its front looks along it: 0 is south), y, street. kinds: {name: (wide, deep, share low, share high, how high its eaves are)}. keep: rectangles (x, z, half breadth, half depth, turn) that are taken.
    Laid from the middle of the town outward, so that the best streets are full. Every street has a lot of its own: a change in one moves no other. Its fronts step: each house 30 to 80 cm before or behind the last, a degree or two askew, its eaves rarely as high as the neighbour's.
    Gives also the yards between them."""
    whole = np.random.default_rng(seed)
    cs = .25
    gx, gz = np.meshgrid(np.arange(BOX[0], BOX[2], cs), np.arange(BOX[1], BOX[3], cs))
    taken = np.zeros(gx.shape, bool)
    def stamp(P, r):
        for p in P[::2]:
            i, j, n = int((p[0] - BOX[0]) / cs), int((p[1] - BOX[1]) / cs), int(r / cs) + 1
            a = slice(max(0, j - n), j + n + 1), slice(max(0, i - n), i + n + 1)
            taken[a] |= np.hypot(gx[a] - p[0], gz[a] - p[1]) <= r
    for k, q in STREETS.items(): stamp(street(k), q[0] / 2 + .2)
    for q in SQUARES.values(): taken |= oval(gx, gz, q, 5) < 1.03
    c = CHURCH
    taken |= oval(gx, gz, (c['x'], c['z'], c['a'], c['b'], c['turn']), 2.4) < 1.08
    taken |= rock_d(gx, gz) > -13.5
    for q in keep: taken |= in_box(gx, gz, q, .6) < 1
    ring = town(W, E)
    for q in W + E:
        d = np.array([np.cos(q['h']), np.sin(q['h'])]) * SPAN.get(q['k'], 6.) / 2
        stamp(np.array([q['x'], q['z']]) + np.linspace(-1, 1, 25)[:, None] * d, 6.0 if q['k'] == 'length' else 7.6 if q['k'] != 'gate' else 9.)
    free = poly(gx, gz, ring) & ~taken
    out, yards, alleys = [], [], []
    def cells(x, z, w, d, a):
        n = np.linspace(-w / 2 - .04, w / 2 + .04, int(w / .24) + 2), np.linspace(-d / 2 - .5, d / 2 + .05, int(d / .24) + 2)
        u, v = np.meshgrid(*n)
        px, pz = x + u * np.cos(a) + v * np.sin(a), z - u * np.sin(a) + v * np.cos(a)
        return ((px - BOX[0]) / cs).astype(int), ((pz - BOX[1]) / cs).astype(int)
    def fits(x, z, w, d, a):
        i, j = cells(x, z, w, d, a)
        return i.min() >= 0 and j.min() >= 0 and i.max() < gx.shape[1] and j.max() < gx.shape[0] and free[j, i].all()
    names = list(kinds)
    fronts = {}
    for k, q in SQUARES.items():                                       # the squares have houses round them that look at them
        if k not in ('market', 'cloth', 'mint'): continue
        a = np.linspace(-.35 * np.pi, 1.65 * np.pi, 721)
        r = (np.abs(np.cos(a)) ** 4 + np.abs(np.sin(a)) ** 4) ** -.25
        u, v, c, s = np.cos(a) * r * (q[2] + .3), np.sin(a) * r * (q[3] + .3), np.cos(q[4]), np.sin(q[4])
        P = along(np.stack([q[0] + u * c + v * s, q[1] - u * s + v * c, np.full(721, q[5])], 1), 1.)
        fronts['square ' + k] = P
    ways = [(k, 'L') for k in fronts] + [(k, s) for k in ('long', 'church', 'upper', 'cross', 'west', 'east', 'steps', 'hoist', 'kiln', 'middle', 'mintgang', 'kettle', 'sill', 'flax', 'monk', 'goat', 'bellgang', 'scar', 'eel', 'crook', 'tanner', 'cooper') for s in STREETS[k][3]]
    last, was = None, 0.
    for k, s in ways:
        rng = np.random.default_rng([seed, *map(ord, k + s)])
        off = float(rng.uniform(.2, .8))                               # how far behind the street's edge the last one stood
        L, half = (fronts[k], 0.) if k in fronts else (street(k), STREETS[k][0] / 2)
        T, N = side(L)
        N = N if s == 'R' else -N
        i, left = 3., int(rng.integers(*ROW_OF))
        while i < len(L) - 3:
            m = int(i)
            low = L[m, 1] > 226
            if k == 'long' and L[m, 2] > 54.5: break                   # the last climb, under the castle's wall, is bare
            share = np.array([kinds[n][2 if low and k not in fronts else 3] * (n != last) * (k not in fronts and k not in ('long', 'upper') or 'poor' not in n) for n in names], float)
            two = np.array([kinds[n][4] > 4. for n in names])
            for m_, p_ in ((two, HIGH.get(k, .12)), (~two, 1 - HIGH.get(k, .12))): share[m_] *= p_ / max(1e-9, share[m_].sum())
            share[[abs(kinds[n][4] - was) < .4 for n in names]] *= .25
            done = False
            step = float(rng.uniform(.3, .8)) * (1. if off < .45 else -1. if off > 1. else rng.choice((-1., 1.)))
            askew = float(np.radians(rng.uniform(-2.4, 2.4)))
            for n in rng.choice(names, size=min(5, (share > 0).sum()), replace=False, p=share / share.sum()):
                w, d = kinds[n][:2]
                j = min(int(i + w / 2), len(L) - 1)
                p = L[j, :2] + N[j] * (half + .40 + np.clip(off + step, .05, 1.5) + d / 2)
                a = np.arctan2(-N[j, 0], -N[j, 1]) + askew             # the front looks back at the street
                if fits(p[0], p[1], w, d, a):
                    out.append({'k': str(n), 'x': float(p[0]), 'z': float(p[1]), 'a': float(a), 'w': w, 'd': d, 'y': float(L[j, 2]), 'street': k, 'low': bool(low)})
                    free[in_box(gx, gz, (p[0], p[1], w / 2, d / 2, a)) < 1] = False
                    left, last, done, was, off = left - 1, n, True, kinds[n][4], float(np.clip(off + step, .05, 1.5))
                    i += w + rng.random() * .12 + .04
                    if left <= 0 and rng.random() < .62:               # an alley
                        g, left = rng.uniform(*ALLEY), int(rng.integers(*ROW_OF))
                        alleys.append((float(L[min(int(i + g / 2), len(L) - 1), 0]), float(L[min(int(i + g / 2), len(L) - 1), 1]), k, s, float(g)))
                        i += g
                    elif left <= 0:                                    # a yard
                        g = rng.uniform(*YARD)
                        j = min(int(i + g / 2), len(L) - 1)
                        b = half + 3.6
                        yards.append({'x': float(L[j, 0] + N[j, 0] * b), 'z': float(L[j, 1] + N[j, 1] * b), 'w': float(g), 'a': float(np.arctan2(-N[j, 0], -N[j, 1])), 'street': k, 'low': bool(low), 'y': float(L[j, 2])})
                        i, left = i + g, int(rng.integers(*ROW_OF))
                    break
            if not done: i += .25
    # behind each house a yard of its own as deep as there is room for, with a fence round it
    backs = []
    for n in whole.permutation(len(out)):
        q = out[n]
        for deep in (7.5, 6., 4.8, 3.6):
            m = q['d'] / 2 + .15 + deep / 2
            p = q['x'] - np.sin(q['a']) * m, q['z'] - np.cos(q['a']) * m
            if fits(*p, q['w'] - .3, deep - .4, q['a']):
                backs.append({'x': float(p[0]), 'z': float(p[1]), 'w': q['w'], 'd': deep, 'a': q['a'], 'y': q['y'], 'low': q['low'], 'of': q})
                free[in_box(gx, gz, (*p, q['w'] / 2, deep / 2, q['a']), .1) < 1] = False
                break
    return out, yards, backs, free[::2, ::2], (gx[::2, ::2], gz[::2, ::2])


def zone(q, ring):
    """What roofs suit there (south_kit.COVERS): red tiles nearly all round the market and up under the castle, thatch low down along the wall, shingles on the rest."""
    m, c = SQUARES['market'], ROCK
    if q['street'] == 'square market' or q['street'] in ('long', 'gateway', 'cross', 'steps') and np.hypot(q['x'] - m[0], q['z'] - m[1]) < 44: return 'market'
    if q['z'] < 128 and q['street'] in ('long', 'upper', 'hoist'): return 'castle'
    P, Q = ring, np.roll(ring, -1, 0)
    e = Q - P
    t = np.clip(((np.array([q['x'], q['z']]) - P) * e).sum(1) / np.maximum(1e-9, (e * e).sum(1)), 0, 1)[:, None]
    return 'wall' if np.min(np.hypot(*(P + e * t - (q['x'], q['z'])).T)) < 34 else 'town'


def poly(x, z, P):
    """Whether a place lies within the outline P."""
    m = np.zeros(x.shape, bool)
    for a, b in zip(P, np.roll(P, -1, 0)):
        c = (a[1] > z) != (b[1] > z)
        with np.errstate(divide='ignore', invalid='ignore'): m ^= c & (x < (b[0] - a[0]) * (z - a[1]) / (b[1] - a[1]) + a[0])
    return m


# ---------------------------------------------------------------- the ground under it all

def lay(x, z, H, houses, W, E, K, rock=True):
    """The land's heights H (on the grid x, z) with the city in it. rock: with the castle's flat ground in it. Gives the heights, where stone, earth and planks lie ({kind: 0 to 1}), and where the ground is given and must not be moved again."""
    m, F = np.zeros(H.shape), np.zeros(H.shape)                        # how firmly the height is given there, and which
    near = np.full(H.shape, 1e9)
    pave = {k: np.zeros(H.shape) for k in ('cobble', 'earth', 'gravel', 'flags')}
    pave['lane'] = pave['earth']
    x0, z0, cs = x[0, 0], z[0, 0], x[0, 1] - x[0, 0]
    def cut(px, pz, r): return slice(max(0, int((pz - r - z0) / cs)), int((pz + r - z0) / cs) + 2), slice(max(0, int((px - r - x0) / cs)), int((px + r - x0) / cs) + 2)
    # the wall's foot first, then plots, then what one walks on: the later has the last word
    r = rock_d(x, z)
    if rock: F[r > .8], m[r > .8] = ROCK['top'], 1
    for q in W + E:
        half = SPAN.get(q['k'], 6.) / 2
        a = cut(q['x'], q['z'], half + 5)
        c, s = np.cos(q['h']), np.sin(q['h'])
        u, v = (x[a] - q['x']) * c + (z[a] - q['z']) * s, -(x[a] - q['x']) * s + (z[a] - q['z']) * c
        f = (np.abs(u) <= half + .3) & (np.abs(v) < (3.1 if q['k'] == 'length' else 5.2)) & (r[a] < -3)
        up = q['step']                                                 # it is higher toward where it goes, or toward where it came from
        y = q['y'] + (STEP * np.clip(up * u / 6 + .5, 0, 1) if up else 0.) - .1
        F[a] = np.where(f, y, F[a]); m[a] = np.where(f, 1, m[a])
    plot, least = np.full(H.shape, 1e9), np.full(H.shape, -1e9)
    for q in houses:                                                   # where two stand wall to wall the ground is the lower one's: the other has its foot of stone
        a = cut(q['x'], q['z'], 11)
        f = (in_box(x[a], z[a], (q['x'], q['z'], q['w'] / 2, q['d'] / 2, q['a']), .75) < 1) & (q['y'] < plot[a])
        # its height is given only from door to door through its middle. Along its sides the ground runs as it does round it, never over its floor and never under its foot (1.6 m): levelled out to the walls it stood in teeth a man high wherever a street fell away beside a house
        # and before the walls only as wide as the doors need (they lie within 1.9 m of the middle): before the whole front of a broad house it was a heap of cobbles against its foot
        half = max(1.3, q['w'] / 2 - 1.6)
        core = f & ((in_box(x[a], z[a], (q['x'], q['z'], half, q['d'] / 2 - .3, q['a'])) < 1) | (in_box(x[a], z[a], (q['x'], q['z'], min(half, 2.5), q['d'] / 2 + .75, q['a'])) < 1))
        F[a] = np.where(f, q['y'], F[a]); m[a] = np.where(f, core, m[a]); plot[a] = np.where(f, q['y'], plot[a])
        least[a] = np.where(f, q['y'] - 1.4, least[a])
    c = CHURCH
    f = oval(x, z, (c['x'], c['z'], c['a'], c['b'], c['turn']), 2.4) < 1
    F[f], m[f] = c['y'], 1
    sq = np.zeros(H.shape, bool)
    for k, q in SQUARES.items():
        o = oval(x, z, q, 4.)
        f = o < 1.04
        sq |= f
        F[f], m[f] = q[5], 1
        pave[q[6]] = np.maximum(pave[q[6]], 1 - ss(.93, 1.03, o))
    for k, q in STREETS.items():
        for p in street(k):
            a = cut(p[0], p[1], q[0] / 2 + 2)
            d = np.hypot(x[a] - p[0], z[a] - p[1])
            f = (d < q[0] / 2 + .5) & (d < near[a]) & ~sq[a]
            F[a] = np.where(f, p[2], F[a]); near[a] = np.where(f, d, near[a]); m[a] = np.where(f, 1, m[a])
            t = 'cobble' if q[1] == 'stair' else q[1]
            e = .8 if q[1] == 'cobble' else 0.                         # stones up to the houses' feet
            pave[t][a] = np.maximum(pave[t][a], 1 - ss(q[0] / 2 - .55 + e, q[0] / 2 + .45 + e, d + .35 * np.sin(p[0] * .9 + p[1] * .7)))
    # between them the ground is stretched, inside the wall and a little outside it; further off it is the land as it was
    ring = poly(x, z, town(W, E))
    zone = np.clip(blur(ring.astype(float), 9 / cs) * 2, 0, 1)
    hole = (m < .5) & (zone > .02)
    S = fill(np.where(m > .5, F, H), hole & ring, 80)
    out = np.where(m > .5, F, H * (1 - zone) + np.where(ring, S, H) * zone)
    out = np.where(m > .5, out, blur(np.where(m > .5, F, out), 1.2 / cs))
    under = (plot < 1e8) & (m < .5)
    return np.where(under, np.clip(out, least, plot), out), pave, (m > .5) | under

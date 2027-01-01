"""Old Aslak's yard by the shore below Brynjasmark (Robin, 2026-12-30: "its better that guy lives around a house that is obvious 'Ship builder person'"): the ground levelled for it, a boathouse of home water's own
pieces, half of it an open shed towards the slip and half of it his room, and the path that leads by it from the landing up to the village. tidy.py calls it: `ground` before the paths are laid, `trodden` after.
What stands about the place, the ship on the slip and what he does all day are in game/src/aslaks_yard.gd, which knows the house by the name of its lot. Where it lies and how it is laid out is mine."""
import gzip, json, os
from base import *

ISLE = 1
NAME = "Old Aslak's yard"
MID, FLOOR = (348., 59.5), 3.4                    # the house's middle, and the ground it stands on
WIDE, DEEP = 14., 6.                              # along the shore, and from it
FOOT = 1.05                                       # the ground at the slip's foot
SLIP = (350.6, 44., 55.4)                         # the slip's line: x, from the sea at z, to the house at z
TAR = (355.5, 45.3)                               # the fire under the tar
# the way up from the landing: x, z and how high it lies there; at its end it is the village's own
WAY = [(360.6, 43.6, .85), (358.7, 45.3, 1.45), (357.4, 48.0, 1.95), (357.2, 51.5, 2.6), (357.9, 55.2, 3.4), (359.7, 58.8, 4.35), (362.3, 62.6, 5.5), (365.6, 66.7, 6.8), (369.2, 70.6, 8.05), (371.2, 73.6, 8.55)]
KEPT = [('oak_1', 140)]                           # it stands on the bank over the yard; the other trees are what he builds of
OLD = [(362.4, 48.4), (361.2, 45.2)]              # a scrap of the old bare way straight up the bank

EARTH = (.96, .95, .95)
DX = DZ = 0.                                      # how far all this is moved: to where the corner of his house is in a world out of a number (home_big.py)


def moved(x, z):
    """His yard laid out elsewhere, the house's north-western corner at x, z; never turned. Every number here is as it is in the world that has always stood."""
    global DX, DZ, MID, SLIP, TAR, WAY, KEPT, OLD
    u, v = x - (MID[0] - WIDE / 2), z - (MID[1] - DEEP / 2)
    DX, DZ = DX + u, DZ + v
    MID, TAR = (MID[0] + u, MID[1] + v), (TAR[0] + u, TAR[1] + v)
    SLIP = SLIP[0] + u, SLIP[1] + v, SLIP[2] + v
    WAY, KEPT, OLD = [(a + u, b + v, y) for a, b, y in WAY], [], []


def yaw(a): return np.array([[np.cos(a), 0, -np.sin(a)], [0, 1, 0], [np.sin(a), 0, np.cos(a)]])


class House:
    """The house about its middle: u along the shore to the east, v from the sea inland, y over its ground. Its rows are the world's (base.World.rows)."""
    def __init__(s, w):
        s.w, s.wall = w, []
        s.rng = np.random.default_rng(1230)

    def at(s, u, v): return round(MID[0] + u, 4), round(MID[1] + v, 4)

    def put(s, n, u, y, v, a=0., size=(1, 1, 1), tint=EARTH):
        x, z = s.at(u, v)
        L = s.w.rows[n]
        L.append(np.r_[(yaw(a) * np.array(size, float)[:, None]).ravel(), x, FLOOR + y, z, tint, 0.])
        return len(L) - 1

    def stops(s, u0, v0, u1, v1, high=2.82):
        s.w.home['walls'].append([*s.at(u0, v0), *s.at(u1, v1), .12, round(FLOOR + high, 3), round(FLOOR - .98, 3), 0.])

    def panel(s, n, u, v, a, high=2.82):
        """Two metres of wall, its outside looking along a."""
        k = s.rng.integers(1, 4)
        s.put(f'{n}_{k}', u, .02, v, a)
        c, e = np.cos(a), -np.sin(a)
        s.stops(u - c, v - e, u + c, v + e, high)

    def door(s, u, v, a):
        """A frame, and the leaf that the game hangs in it. The number of the leaf."""
        s.put('bDoor_1', u, .02, v, a)
        c, e = np.cos(a), -np.sin(a)
        for k, m in ((-1, -.55), (.55, 1)): s.stops(u + c * k, v + e * k, u + c * m, v + e * m)
        q = np.array((-.51, -.03))
        return s.put('bLeaf_1', u + q[0] * np.cos(a) + q[1] * np.sin(a), .02, v - q[0] * np.sin(a) + q[1] * np.cos(a), a + 1.75)

    def post(s, u, v, solid=True):
        s.put('bPost_1', u, .02, v, 0, (1, 1.01, 1))
        if solid: s.w.home['solids'].append([*s.at(u, v), .15, round(FLOOR + 2.85, 3), -99.])

    def gable(s, u, like, end):
        """The boards from the beam up to the ridge, as the village's boathouse has them at that end of it (like)."""
        for t in like:
            if not (t[0].startswith('hBoard') and t[10] * end > 5.0): continue
            s._board(t, u + (t[10] - 5 * end))
            b = np.array(t, dtype=object)                        # and a second row behind their joints, so that no wind comes in
            tall = 2.4 * float(np.hypot(*map(float, t[4:6])))
            b[4:7] = [float(q) * max(.2, (tall - .15) / tall) for q in t[4:7]]
            b[12] = t[12] + .13
            s._board(list(b), u + (t[10] - 5 * end) - .05 * end)

    def _board(s, t, u):
        x, z = s.at(u, t[12])
        s.w.rows[t[0]].append(np.r_[t[1:10], x, FLOOR + t[11], z, t[13:16], 0.])


def like():
    """The pieces of a boathouse that stands already."""
    H = json.loads(gzip.open(os.path.join(FROM, 'houses.json.gz')).read())
    return next(B for B in H if B['id'] == 'boathouse')['things']


def raise_it(w):
    h, B, home = House(w), like(), w.home
    S, N, E_, W_ = 0., np.pi, np.pi / 2, -np.pi / 2       # which way a wall looks: inland, to the sea, east, west
    # his room, u -7 to -1: daubed walls, one window to the sea, a door inland and one into the shed
    for u in (-6, -4): h.panel('bDaub', u, 3, S)
    out = h.door(-2, 3, S)
    h.panel('bDaub', -6, -3, N)
    h.put('bWindow_1', -4, .02, -3, N)
    h.stops(-5, -3, -3, -3)
    h.panel('bDaub', -2, -3, N)
    for v in (-2, 0, 2): h.panel('bDaub', -7, v, W_)
    for v in (0, 2): h.panel('bWall', -1, v, E_)
    inner = h.door(-1, -2, E_)
    # the shed, u -1 to 7: boarded inland, open to the slip, half a wall at its end
    for u in (0, 2, 4, 6): h.panel('bWall', u, 3, S)
    for v in (0, 2): h.panel('bHalf', 7, v, E_, 1.42)
    for u, v in ((-7, -3), (-7, 3), (7, 3), (-1, 3)): h.post(u, v, False)
    for u, v in ((-1, -3), (3, -3), (7, -3), (7, -1)): h.post(u, v)
    # beams: across, and along the open side; the braces that hold them
    for u in (-4, 1, 3, 7): h.put('hBeam_1', u, 2.77, 3, E_, (4, 1.1, 1.1))
    h.put('hBeam_1', -1.05, 2.77, -3, 0, (8.1 / 1.5, 1.35, 1.35))
    for u, a in ((-.93, 0), (2.93, N), (3.07, 0), (6.93, N)): h.put('iBrace', u, 2.72, -3, a, (1.15, 1.15, 1.15), (1, 1, 1))
    for v, a in ((-1.07, E_), (-2.93, W_)): h.put('iBrace', 7, 2.72, v, a, (.8, .95, .95), (1, 1, 1))
    for u in (-4, 1, 3): h.put('iBrace', u, 2.72, 2.9, E_, (1.05, 1.05, 1.05), (1, 1, 1))
    # the gables, and the same boards between his room and the shed
    h.gable(7, B, 1)
    h.gable(-7, B, -1)
    for t in B:
        if t[0].startswith('hBoard') and 5.0 < t[10] < 5.1: h._board(t, -1.)
    # the roof: shingles, and turf along the ridge, as on the village's others
    r = h.rng
    turf, tile = (.59, .82, .43), EARTH
    for u in range(-6, 7, 2):
        for v, a in ((1, 0.), (-1, N)):
            h.put(f'bRoofT_{r.integers(1, 4)}', u, 2.82, 2 * v, a, tint=tile)
            h.put(f'bRoofS_{r.integers(1, 3)}', u, 4.82, .5 * v, a, tint=turf)
        h.put(f'bRidge_{r.integers(1, 3)}', u, 5.82, 0, 0, tint=turf)
    # the hearth in his room, his bed, a lamp in each half
    one = (1, 1, 1)
    fire, bed = (-4.1, .35), (-6.14, -1.72)
    i = h.put('hearth_base', fire[0], .1, fire[1], 0, tint=one)
    x, z = h.at(*fire)
    home['solids'].append([x, z, .38, round(FLOOR + .55, 3), -99., 'hearth_base', float(i)])
    home['v_fires'].append({'id': 'v%d,%d' % (round(x), round(z)), 'x': x, 'y': FLOOR + .1, 'z': z, 'k': 1., 'size': .62, 'big': False, 'l': float(ISLE), 'high': .34})
    home['shafts'].append({'x': x, 'z': z, 'y': FLOOR + .1, 'top': FLOOR + 4.93, 'l': float(ISLE)})
    home['smokes'].append({'x': x, 'y': FLOOR + 5.03, 'z': z})
    y = FOOT + (FLOOR - .05 - FOOT) * (TAR[1] - SLIP[1]) / (SLIP[2] - SLIP[1])
    w.rows['campfire_base'].append(np.r_[yaw(.7).ravel(), TAR[0], y - .02, TAR[1], one, 0.])
    home['solids'].append([*TAR, .55, round(y + .35, 3), -99., 'campfire_base', float(len(w.rows['campfire_base']) - 1)])
    home['v_fires'].append({'id': 'v%d,%d' % (round(TAR[0]), round(TAR[1])), 'x': TAR[0], 'y': round(y, 3), 'z': TAR[1], 'k': 1., 'size': .8, 'big': False, 'l': float(ISLE), 'high': .1})
    i = h.put('bedV', bed[0], .1, bed[1], 0, tint=one)
    x, z = h.at(*bed)
    home['solids'] += [[x, round(z - .55, 3), .62, round(FLOOR + 1.6, 3), -99., 'bedV', float(i)], [x, round(z + .55, 3), .62, round(FLOOR + 1.0, 3), -99.]]
    home['v_beds'].append({'x': x, 'z': z, 'y': FLOOR + .1, 'a': 0., 'l': float(ISLE)})
    for u, v in ((-4, 1.75), (1, -.6)):
        h.put('iLamp', u, 2.7, v, 2.6, (1, .8, 1), one)
        x, z = h.at(u, v)
        home['lamps'].append({'x': x, 'y': round(FLOOR + 1.912, 3), 'z': z})
    # and what the game knows of it
    x, z = h.at(-2, 3)
    lot = {'id': 'yard', 'x': MID[0], 'z': MID[1], 'w': WIDE, 'd': DEEP, 'y': FLOOR, 'm': 2., 'big': 0., 'what': '', 'ruin': 0., 'v': 0., 'win': [list(h.at(-4, -3))], 'name': NAME, 'only': True, 'earth': True, 'open': True,
           'door': {'x': x, 'y': FLOOR + .02, 'z': z}}
    x1, z1 = h.at(-1, -2)
    home['v_doors'] += [{'x': x, 'z': z, 'y': FLOOR + .02, 'l': float(ISLE), 'lot': lot, 'q': ['bLeaf_1', float(out)]},
                        {'x': x1, 'z': z1, 'y': FLOOR + .02, 'l': float(ISLE), 'lot': lot, 'q': ['bLeaf_1', float(inner)], 'a': float(E_)}]
    for u0, u1 in ((-7, -1), (-1, 7)):            # last of all rooms: indoors.gd knows the others by their number
        home['rooms'].append({'x0': MID[0] + u0, 'x1': MID[0] + u1, 'z0': MID[1] - 3, 'z1': MID[1] + 3, 'l': float(ISLE), 'y': FLOOR + .02, 'lot': lot, 'loft': None, 'ridge': FLOOR + 5.82, 'eave': FLOOR + 2.83, 'along': 1.})
    home['roofs'].append([*MID, WIDE + .8, DEEP + .8, 0.])


# ---------------------------------------------------------------- the ground

def out_of(x, z, x0, x1, z0, z1): return np.hypot(np.maximum(np.maximum(x0 - x, x - x1), 0), np.maximum(np.maximum(z0 - z, z - z1), 0))


def by(x0, x1, z0, z1): return x0 + DX, x1 + DX, z0 + DZ, z1 + DZ


def yard(z): return FOOT + (FLOOR - .05 - FOOT) * np.clip((z - SLIP[1]) / (SLIP[2] - SLIP[1]), 0, 1)


def shaped(l):
    """The island's heights with the house's level, the slope of the slip and the path cut into the bank. Every bank is as broad as it is high asks for."""
    x, z = l.grid()
    H = l.H
    n = noise(x, z, 6, 911) * .5
    def lay(H, T, d, steep=1.9, least=1.6):
        """T within d <= 0, and over the breadth its own height wants into H."""
        k = 1 - ss(0, 1, d / np.minimum(least + steep * np.abs(T - H), 8))
        return H + (T - H) * k
    H = lay(H, yard(z), np.maximum(0, out_of(x, z, *by(348.2, 356.3, 44.5, 56)) + n * .6))
    P = along(np.array(WAY), .4)
    D, K = to_line(x, z, P, 14)
    H = lay(H, P[K, 2], np.maximum(0, np.minimum(D, 40) - 1.0 + n * .3), 1.6, 1.2)
    return lay(H, np.full(H.shape, FLOOR), out_of(x, z, MID[0] - WIDE / 2 - 1.0, MID[0] + WIDE / 2 + 1.0, MID[1] - DEEP / 2 - .9, MID[1] + DEEP / 2 + 1.5), 1.7, 1.5)


def taken(x, z):
    """How far a place is from what the yard uses."""
    P = along(np.array(WAY), .5)
    d = np.min([np.hypot(x - p[0], z - p[1]) for p in P], 0) - 1.3
    return np.minimum(np.minimum(d, out_of(x, z, *by(340, 356, 53.0, 64.2))), out_of(x, z, *by(347, 357, 40, 56)))


def ground(l, w):
    """Gives how much of the island it changed (0 to 1)."""
    was = l.H.copy()
    l.H = shaped(l)
    dh = l.H - was
    x, z = l.grid()
    gone, stumps = [], 0
    for n, i in w.inside(lambda X, Z: (X > 325) & (X < 385) & (Z > 35) & (Z < 85)):
        r = w.rows[n][i]
        tree = w.grow.get((n, i), {}).get('k') == 'tree'
        d = float(taken(np.array([r[9]]), np.array([r[11]]))[0])
        if n.startswith(('b', 'h', 'i')) and not n.startswith(('birch', 'bush', 'berryBush', 'boulder', 'branch')): continue        # the village's houses
        if (n, i) in KEPT or d > (3.6 if tree else .5 if not n.startswith('rock') else 1.5):
            k = float(l.at(dh, r[9], r[11]))
            if abs(k) > .005: w.move(n, i, r[9], r[10] + k, r[11])
            continue
        r[15] = 1.
        q = w.solid.pop((n, i), None)
        if q: w.home['solids'].remove(q)
        g = w.grow.pop((n, i), None)
        if g:
            w.home['grow'].remove(g)
            if tree and g.get('alt') and d > .6:          # felled for the yard: the stump stays
                s = w.rows[g['alt'][0]][int(g['alt'][1])]
                s[9:12] = r[9], float(l.at(l.H, r[9], r[11])) + s[10] - r[10], r[11]
                s[15] = 0.
                stumps += 1
        gone.append(n)
    print("Old Aslak's yard: %d trees felled, %d stumps left, %d other things gone, up to %.1f m dug and %.1f m laid on" % (sum(n[:-2] in ('pine', 'oak', 'birch') for n in gone), stumps, len(gone), -dh.min(), dh.max()))
    raise_it(w)
    # no shade and no leaves are left of the trees that are gone
    gx, gz = l.grid_a()
    here = 1 - ss(5, 8, np.minimum(taken(gx, gz), 40.))
    keep = l.A.astype(float)
    F = np.zeros(l.A.shape[:2] + (3,))
    for n, i in w.inside(lambda X, Z: (X > 330) & (X < 378) & (Z > 32) & (Z < 78)):
        r = w.rows[n][i]
        if not r[15]: mark(F, gx, gz, n, r[9], r[11])
    for c in range(3): keep[..., c] = keep[..., c] * (1 - here) + F[..., c] * here
    l.A[..., :3] = np.round(keep[..., :3])
    return np.clip(blur((np.abs(dh) > .02).astype(float), 2) * 1.5, 0, 1)


def trodden(l):
    """Bare earth where he works and walks, over the grass; the old way straight up the bank is grass again."""
    x, z = l.grid_s()
    e = noise(x, z, 2.7, 511) * .5 + noise(x, z, 8, 512) * .4 + noise(x, z, 1.1, 513) * .18
    E = l.S[..., 0] * (ss(2.4, 4.5, np.min([np.hypot(x - a, z - b) for a, b in OLD], 0)) if OLD else 1.)
    D, _ = to_line(x, z, along(np.array(WAY)[:, :2], .4), 6)
    E = np.maximum(E, 215 * (1 - ss(.55, 1.55, np.minimum(D, 99) + e * .8 - .35)))
    E = np.maximum(E, 228 * (1 - ss(-.4, 1.5, out_of(x, z, *by(341, 355.8, 56, 62.8)) + e * 1.3)))                       # the house, and a broad threshold before it
    E = np.maximum(E, 222 * (1 - ss(.2, 2.6, out_of(x, z, *by(350.4, 354.8, 47.5, 56)) + e * 2.2)))                     # round the ship
    E = np.maximum(E, 225 * (1 - ss(.7, 2.0, np.hypot(x - TAR[0], z - TAR[1]) + e * 1.2)))                                # round the tar
    E *= ss(.75, 1.25, l.at(l.H, x, z) + e * .1)                                                                      # the beach is sand
    l.S[..., 0] = np.clip(np.round(E), 0, 255)
    k = np.clip(E / 130, 0, 1)
    for c in (2, 3): l.S[..., c] = np.round(l.S[..., c] * (1 - k))
    gx, gz = l.grid_a()
    bare = 255 * (1 - ss(-.2, .5, out_of(gx, gz, MID[0] - WIDE / 2, MID[0] + WIDE / 2, MID[1] - DEEP / 2, MID[1] + DEEP / 2)))
    l.A[..., 1] = np.maximum(l.A[..., 1], np.round(bare))

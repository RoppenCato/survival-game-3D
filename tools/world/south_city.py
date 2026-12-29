"""Steinborg: its streets, squares, wall, castle and plots, as data and rules (Vern, for Angus, GD, 2026-12-29). The streets are given by the points they go through and how high they lie there; the houses are laid along them by lot, each looking at
its own street; the ground is then drawn over streets, squares, floors and the wall's foot like a cloth. Nothing here knows of the game: south.py lays it out in things."""
import numpy as np
from base import along, fill, ss, blur, fbm
from south_land import ROCK, QUAY, rock_d, hill

SEED = 4021
BOX = (-190., -30., 190., 420.)          # x0, z0, x1, z1: the ground this file has a say in
RISE = 1.5                               # the wall's steps

# name: how broad, what it is paved with, the points it goes through (x, z, y), and how the houses stand along it: '' none, 'L' and 'R' on that side only (left and right as one goes along)
STREETS = {
    'strand': (7.0, 'plank', [(-150, 372, 3.0), (-95, 374, 2.5), (-40, 377, 2.3), (0, 378, 2.3), (45, 377, 2.3), (100, 374, 2.5), (150, 371, 3.0)], ''),
    'gateway': (6.4, 'cobble', [(0, 380, 2.3), (0, 366, 3.2), (0, 352, 4.2), (0, 338, 4.8)], ''),
    'long': (5.6, 'cobble', [(0, 340, 4.7), (-4, 325, 6.0), (5, 308, 7.6), (6, 292, 8.4), (-14, 276, 10.0), (-38, 262, 12.2), (-50, 243, 15.0), (-36, 224, 18.0), (-6, 214, 21.0), (28, 209, 24.0), (54, 194, 27.4), (56, 175, 30.4), (36, 163, 33.0), (10, 160, 34.4), (-14, 148, 37.4), (-37, 135, 41.0),
             (-41, 119, 44.4), (-24, 107, 47.8), (6, 102, 51.0), (36, 98, 55.0), (56, 84, 59.4), (63, 64, 64.4), (59, 48, 68.6), (48, 42, 70.0), (36, 41, 70.0)], 'LR'),
    'west': (4.2, 'earth', [(-4, 326, 6.0), (-40, 325, 6.4), (-76, 314, 7.8), (-97, 292, 10.0), (-100, 264, 12.6), (-84, 246, 14.4), (-50, 243, 15.0)], 'LR'),
    'east': (4.2, 'earth', [(-1, 332, 5.4), (40, 331, 6.0), (78, 319, 7.6), (101, 296, 9.8), (104, 266, 12.8), (92, 238, 17.6), (76, 214, 22.6), (54, 194, 27.4)], 'LR'),
    'cross': (4.0, 'earth', [(18, 293, 8.4), (56, 288, 9.0), (100, 296, 9.8)], 'LR'),
    'kiln': (3.6, 'earth', [(-14, 276, 10.0), (-54, 285, 9.8), (-97, 292, 10.0)], 'LR'),
    'steps': (3.6, 'stair', [(16, 282, 8.8), (15, 258, 13.2), (8, 236, 17.4), (4, 212, 21.6)], 'LR'),
    'middle': (3.6, 'earth', [(15, 258, 13.2), (46, 254, 13.6), (76, 262, 13.0), (104, 266, 12.8)], 'LR'),
    'westgate': (4.2, 'earth', [(-124, 262, 12.4), (-100, 264, 12.6)], ''), 'eastgate': (4.2, 'earth', [(128, 258, 13.4), (104, 266, 12.8)], ''),
    'church': (4.0, 'cobble', [(-36, 224, 18.0), (-64, 220, 21.6), (-87, 203, 26.0), (-90, 180, 30.0), (-76, 157, 34.8), (-56, 144, 38.4), (-37, 135, 41.0)], 'LR'),
    'priest': (3.4, 'stair', [(4, 212, 21.6), (-9, 198, 26.6), (-23, 189, 31.0), (-32, 186, 32.4)], ''),
    'upper': (4.0, 'cobble', [(54, 194, 27.4), (80, 188, 29.6), (88, 166, 33.4), (80, 142, 38.4), (66, 122, 43.6), (44, 112, 48.6), (24, 104, 51.6)], 'LR'),
    'hoist': (3.4, 'stair', [(12, 152, 35.0), (10, 134, 41.0), (4, 116, 47.0), (3, 104, 50.6)], 'LR')}

# squares: x, z, half its breadth and depth, turned, y, what with
SQUARES = {'market': (6, 293, 21, 13.5, .10, 8.5, 'cobble'), 'cloth': (14, 163, 17, 10.5, -.12, 34.4, 'cobble'), 'harbour': (0, 383, 26, 9, 0, 2.2, 'plank'), 'top': (6, 104, 10, 6, 0, 51.0, 'cobble'), 'mint': (-44, 238, 9, 7, .4, 15.6, 'cobble')}

# the churchyard: an oval on a ledge of its own; the church lies along x with its door in the south and its tower in the west
CHURCH = {'x': -46., 'z': 186., 'a': 25., 'b': 17., 'y': 32.6, 'turn': -.10}

# The wall goes from tower to tower: (x, z, what stands there). The west side first, from the south gate to the castle's rock; then the east.
WALL_W = [(0, 353, 'gate'), (-37, 353, 'drum'), (-74, 343, 'half'), (-104, 317, 'drum'), (-119, 285, 'half'), (-124, 262, 'small'), (-121, 238, 'half'), (-112, 202, 'drum'), (-99, 167, 'half'), (-83, 134, 'drum'), (-64, 104, 'half'), (-47, 76, 'end')]
WALL_E = [(0, 353, 'gate'), (38, 354, 'drum'), (77, 345, 'half'), (109, 319, 'drum'), (125, 284, 'half'), (128, 258, 'small'), (124, 232, 'half'), (114, 196, 'drum'), (105, 160, 'half'), (95, 128, 'drum'), (87, 96, 'half'), (80, 66, 'drum'), (68, 36, 'half'), (50, 14, 'end')]

ROOM = {'gate': 7.0, 'small': 3.0, 'drum': 4.3, 'half': 3.9, 'end': 0.}


def street(k):
    """Its points a metre apart: x, z, y; the heights smoothed so that no step is felt where a slope changes."""
    L = along(STREETS[k][2], 1.)
    y = L[:, 2]
    P = np.pad(y, 6, mode='edge')
    L[:, 2] = np.where(np.minimum(np.arange(len(y)), np.arange(len(y))[::-1]) < 6, y, np.convolve(P, np.ones(13) / 13, 'valid'))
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


# ---------------------------------------------------------------- the wall, in lengths of six metres that bend by fifteen degrees or go up a step

def run(a, b, ya, yb, out, rng):
    """The lengths between two towers: how many, which of them bend, which go up; each as (x, z of its middle, turn, bend, y, step). out: +1 if the city lies to the left as one goes from a to b."""
    A, B = np.array(a[:2], float), np.array(b[:2], float)
    long, way = np.linalg.norm(B - A), np.arctan2(*(B - A)[::-1])
    up = int(round((yb - ya) / RISE))
    room = ROOM[a[2]] + ROOM[b[2]]
    best = None
    for n in range(1, int(long / 6) + 3):
        for bends in range(0, 3 if n >= 4 else 2 if n >= 3 else 1):
            if abs(up) > n - bends: continue
            at = {0: [], 1: [n // 2], 2: [1, n - 2]}[bends]
            P, h = [np.zeros(2)], 0.
            M = []
            for i in range(n):
                t = np.radians(15) if i in at else 0.
                c = 6 / t * 2 * np.sin(t / 2) if t else 6.
                d = np.array([np.cos(h + t / 2 * out), np.sin(h + t / 2 * out)])
                M.append((P[-1] + d * c / 2, h + t / 2 * out, t))
                P.append(P[-1] + d * c)
                h += t * out
            chord = np.linalg.norm(P[-1])
            gap = long - chord                    # what is left for the two towers to cover
            bad = max(0, gap - room + 1.2) * 4 + max(0, 1.6 - gap) * 4 + abs(gap - room * .55) * .3 - bends * 1.1
            if best is None or bad < best[0]: best = (bad, n, at, P, M, chord, gap)
    _, n, at, P, M, chord, gap = best
    turn = way - np.arctan2(P[-1][1], P[-1][0])
    c, s = np.cos(turn), np.sin(turn)
    R = np.array([[c, -s], [s, c]])
    from_ = A + (B - A) / long * gap * (ROOM[a[2]] / max(room, .1))
    free = [i for i in range(n) if i not in at]
    ups = set() if up == 0 else set(np.array(free)[np.unique(np.round(np.linspace(0, len(free) - 1, abs(up) + 2)[1:-1]).astype(int))]) if abs(up) + 2 <= len(free) else set(free[:abs(up)])
    k = 0
    while len(ups) < abs(up):
        if free[k] not in ups: ups.add(free[k])
        k += 1
    y, out_ = ya, []
    for i, (m, h, t) in enumerate(M):
        st = int(np.sign(up)) if i in ups else 0
        p = from_ + R @ m
        out_.append({'x': p[0], 'z': p[1], 'way': h + turn, 'bend': t, 'y': y, 'step': st, 'out': out})
        y += st * RISE
    return out_, gap


def wall(ground, W, out, rng):
    """The towers with their heights and the lengths between them."""
    ys = [round(float(ground(q[0], q[1])) / RISE) * RISE for q in W]
    T, L, gaps = [], [], []
    for i, q in enumerate(W): T.append({'x': q[0], 'z': q[1], 'k': q[2], 'y': ys[i]})
    for i in range(len(W) - 1):
        r, g = run(W[i], W[i + 1], ys[i], ys[i + 1], out, rng)
        L += r
        gaps.append(round(g, 1))
    return T, L, gaps


# ---------------------------------------------------------------- the plots

# what stands along the streets: name: breadth along the street, depth, how much of it there is in the harbour, the lower town, the upper town
KINDS = {'narrow': (6.0, 9.0, 0, 9, 6), 'gable': (7.0, 11.0, 0, 7, 9), 'broad': (10.0, 7.5, 0, 3, 5), 'small': (5.0, 6.5, 0, 5, 1), 'shop': (7.5, 9.0, 0, 3, 3)}


def lots(kinds=None, seed=SEED, keep=()):
    """Every house of the town: kind, x, z, turn (its front looks along it: 0 is south), y, street. Laid from the middle of the town outward, so that the best streets are full."""
    kinds = kinds or KINDS
    rng = np.random.default_rng(seed)
    cs = .5
    gx, gz = np.meshgrid(np.arange(BOX[0], BOX[2], cs), np.arange(BOX[1], BOX[3], cs))
    taken = np.zeros(gx.shape, bool)
    def stamp(P, r):
        for p in P[::2]:
            i, j, n = int((p[0] - BOX[0]) / cs), int((p[1] - BOX[1]) / cs), int(r / cs) + 1
            a = slice(max(0, j - n), j + n + 1), slice(max(0, i - n), i + n + 1)
            taken[a] |= np.hypot(gx[a] - p[0], gz[a] - p[1]) <= r
    for k, q in STREETS.items(): stamp(street(k), q[0] / 2 + .3)
    for q in SQUARES.values(): taken |= oval(gx, gz, q, 5) < 1.03
    c = CHURCH
    taken |= oval(gx, gz, (c['x'], c['z'], c['a'], c['b'], c['turn']), 2.4) < 1.08
    taken |= rock_d(gx, gz) > -13.5
    for q in keep: taken |= in_box(gx, gz, q, .6) < 1
    ring = np.array([p[:2] for p in WALL_W[::-1]] + [p[:2] for p in WALL_E[1:]], float)
    town = poly(gx, gz, ring)
    for a, b in zip(ring[:-1], ring[1:]): stamp(a + (b - a) * np.linspace(0, 1, int(np.linalg.norm(b - a) * 2))[:, None], 7.0)
    for q in WALL_W + WALL_E: stamp(np.array([q[:2]]), 9.0)
    free = town & ~taken
    out = []
    def fits(x, z, w, d, a):
        n = np.arange(-w / 2 - .35, w / 2 + .36, .45), np.arange(-d / 2 - .2, d / 2 + .5, .45)
        u, v = np.meshgrid(*n)
        px, pz = x + u * np.cos(a) + v * np.sin(a), z - u * np.sin(a) + v * np.cos(a)
        i, j = ((px - BOX[0]) / cs).astype(int), ((pz - BOX[1]) / cs).astype(int)
        return i.min() >= 0 and j.min() >= 0 and i.max() < gx.shape[1] and j.max() < gx.shape[0] and free[j, i].all()
    names = list(kinds)
    ways = [(k, s) for k in ('long', 'church', 'upper', 'cross', 'west', 'east', 'steps', 'hoist', 'kiln', 'middle') for s in STREETS[k][3]]
    for k, s in ways:
        L = street(k)
        T, N = side(L)
        N = N if s == 'R' else -N
        i = 3.
        while i < len(L) - 3:
            m = int(i)
            low = L[m, 1] > 226
            share = np.array([kinds[n][3 if low else 4] for n in names], float)
            done = False
            for n in rng.choice(names, size=min(4, (share > 0).sum()), replace=False, p=share / share.sum()):
                w, d = kinds[n][:2]
                j = min(int(i + w / 2), len(L) - 1)
                back = STREETS[k][0] / 2 + .55 + rng.random() ** 2 * 1.3 + d / 2
                p = L[j, :2] + N[j] * back
                a = np.arctan2(-N[j, 0], -N[j, 1])          # the front looks back at the street
                if fits(p[0], p[1], w, d, a):
                    out.append({'k': str(n), 'x': p[0], 'z': p[1], 'a': a, 'w': w, 'd': d, 'y': float(L[j, 2]), 'street': k, 'low': bool(low)})
                    taken_ = in_box(gx, gz, (p[0], p[1], w / 2, d / 2, a), .25) < 1
                    free[taken_] = False
                    i += w + (rng.random() * .9 + .3 if rng.random() < .78 else 1.8 + rng.random() * 1.6)          # wall to wall as a rule, an alley now and then
                    done = True
                    break
            if not done: i += 1.
    return out, free, (gx, gz)


def poly(x, z, P):
    """Whether a place lies within the outline P."""
    m = np.zeros(x.shape, bool)
    for a, b in zip(P, np.roll(P, -1, 0)):
        c = (a[1] > z) != (b[1] > z)
        with np.errstate(divide='ignore', invalid='ignore'): m ^= c & (x < (b[0] - a[0]) * (z - a[1]) / (b[1] - a[1]) + a[0])
    return m


# ---------------------------------------------------------------- the ground under it all

def lay(x, z, H, houses, T, L):
    """The land's heights H (on the grid x, z) with the city in it. Gives the heights, and where stone or trodden ground lies: {kind: 0 to 1}."""
    m, F = np.zeros(H.shape), np.zeros(H.shape)          # how firmly the height is given there, and which
    near = np.full(H.shape, 1e9)
    pave = {k: np.zeros(H.shape) for k in ('cobble', 'earth', 'plank', 'stair')}
    x0, z0, cs = x[0, 0], z[0, 0], x[0, 1] - x[0, 0]
    def cut(px, pz, r): return slice(max(0, int((pz - r - z0) / cs)), int((pz + r - z0) / cs) + 2), slice(max(0, int((px - r - x0) / cs)), int((px + r - x0) / cs) + 2)
    def give(a, d, y, half):          # d: metres from its middle line; half: so far it is quite flat
        f = d < half
        k = f & (d < near[a])
        F[a] = np.where(k, y, F[a]); near[a] = np.where(k, d, near[a]); m[a] = np.where(f, 1, m[a])
    # the wall's foot first, then plots, then what one walks on: the later has the last word
    for q in L:
        a = cut(q['x'], q['z'], 7)
        u = (x[a] - q['x']) * np.cos(q['way']) + (z[a] - q['z']) * np.sin(q['way'])
        v = -(x[a] - q['x']) * np.sin(q['way']) + (z[a] - q['z']) * np.cos(q['way'])
        f = (np.abs(u) <= 3.3) & (np.abs(v) < 3.0)
        F[a] = np.where(f, q['y'] + q['step'] * RISE * np.clip(u / 6 + .5, 0, 1) - .1, F[a]); m[a] = np.where(f, 1, m[a])
    for q in T:
        a = cut(q['x'], q['z'], 7)
        f = np.hypot(x[a] - q['x'], z[a] - q['z']) < ROOM[q['k']] + 1.2
        F[a] = np.where(f, q['y'], F[a]); m[a] = np.where(f, 1, m[a])
    for q in houses:
        a = cut(q['x'], q['z'], 10)
        f = in_box(x[a], z[a], (q['x'], q['z'], q['w'] / 2, q['d'] / 2, q['a']), .75) < 1
        F[a] = np.where(f, q['y'], F[a]); m[a] = np.where(f, 1, m[a])
    c = CHURCH
    f = oval(x, z, (c['x'], c['z'], c['a'], c['b'], c['turn']), 2.4) < 1
    F[f], m[f] = c['y'], 1
    r = rock_d(x, z)
    F[r > 1.2], m[r > 1.2] = ROCK['top'], 1
    for k, q in SQUARES.items():
        o = oval(x, z, q, 4.)
        f = o < 1.04
        F[f], m[f] = q[5], 1
        pave[q[6]] = np.maximum(pave[q[6]], 1 - ss(.93, 1.03, o))
    near[:] = 1e9
    for k, q in STREETS.items():
        S = street(k)
        for p in S:
            a = cut(p[0], p[1], q[0] / 2 + 2)
            d = np.hypot(x[a] - p[0], z[a] - p[1])
            give(a, d, p[2], q[0] / 2 + .5)
            pave[q[1]][a] = np.maximum(pave[q[1]][a], 1 - ss(q[0] / 2 - .55, q[0] / 2 + .45, d + .35 * np.sin(p[0] * .9 + p[1] * .7)))
    # between them the ground is stretched, inside the wall and a little outside it; further off it is the land as it was
    ring = np.array([p[:2] for p in WALL_W[::-1]] + [p[:2] for p in WALL_E[1:]], float)
    town = poly(x, z, ring)
    zone = np.clip(blur(town.astype(float), 9 / cs) * 2, 0, 1)
    hole = (m < .5) & ((zone > .02))
    G = np.where(m > .5, F, H)
    S = fill(G, hole & town, 80)
    out = np.where(m > .5, F, H * (1 - zone) + np.where(town, S, H) * zone)
    out = np.where(m > .5, out, blur(np.where(m > .5, F, out), 1.2 / cs))
    return out, pave, m > .5

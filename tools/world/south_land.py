"""The southern water's land as data and rules: every island's outline, how its ground rises, its cliffs, its lake and streams, its roads (Vern, for Angus, GD, 2026-12-29; what Robin asked for: docs/state/south.md).
x grows to the east, z to the south, metres; the middle of the great island is 0,0. south_city.py lays the city on it, south.py puts it all together."""
import numpy as np
from base import ss, fbm, noise, along, blur

SEED = 1187

# An island is a few strokes of a broad brush: lines of (x, z, half its breadth). Where two strokes meet they flow together.
ISLES = {
    'akkerey': {'n': 'Akkerey', 'melt': 46, 'rag': (13, 5.5), 'strokes': [
        [(4, -392, 46), (0, -330, 62), (-6, -230, 88), (0, -100, 128), (0, 60, 158), (0, 220, 160), (0, 268, 134)],          # the shank: the town's hill, and the long wood north of it
        [(-452, -112, 44), (-486, -20, 62), (-476, 70, 78), (-412, 176, 96), (-300, 262, 108), (-150, 296, 108), (0, 300, 104), (150, 296, 108), (300, 260, 110), (420, 170, 96), (486, 60, 78), (498, -30, 62), (468, -122, 44)],      # the crown and the two arms
        [(-452, -112, 44), (-398, -66, 30)], [(-486, -20, 60), (-540, 10, 26)],                                               # the flukes
        [(468, -122, 46), (412, -74, 30)], [(498, -30, 60), (548, 2, 26)],
        [(-112, -372, 25), (0, -366, 40), (116, -378, 25)]]},                                                                  # and the stock
    'skarvey': {'n': 'Skarvey', 'melt': 24, 'rag': (9, 5), 'strokes': [[(-640, -560, 42), (-585, -540, 62), (-520, -500, 48)], [(-600, -545, 40), (-618, -470, 26)]]},
    'lammey': {'n': 'Lammey', 'melt': 30, 'rag': (10, 5), 'strokes': [[(-905, 300, 60), (-835, 345, 88), (-775, 400, 58)], [(-840, 340, 60), (-850, 440, 40)]]},
    'kirkey': {'n': 'Kirkey', 'melt': 20, 'rag': (7, 4), 'strokes': [[(690, 470, 44), (738, 492, 58), (790, 470, 34)]]},
    'havrey': {'n': 'Havrey', 'melt': 34, 'rag': (11, 5), 'strokes': [[(770, -300, 70), (850, -240, 104), (930, -165, 74)], [(850, -240, 80), (900, -340, 52)]]},
    'vestrey': {'n': 'Vestrey', 'melt': 36, 'rag': (12, 6), 'strokes': [[(-1330, -170, 84), (-1235, -95, 122), (-1175, 20, 92)], [(-1235, -95, 90), (-1270, -230, 62)], [(-1235, -95, 80), (-1330, 40, 52)]]}}
ORDER = list(ISLES)


def smax(a, b, k):
    h = np.clip(.5 + .5 * (a - b) / k, 0, 1)
    return b * (1 - h) + a * h + k * h * (1 - h)


def stroke(x, z, P):
    best = np.full(x.shape, -1e9)
    for a, b in zip(P[:-1], P[1:]):
        ex, ez = b[0] - a[0], b[1] - a[1]
        t = np.clip(((x - a[0]) * ex + (z - a[1]) * ez) / (ex * ex + ez * ez), 0, 1)
        best = np.maximum(best, a[2] + (b[2] - a[2]) * t - np.hypot(x - a[0] - ex * t, z - a[1] - ez * t))
    return best


# the shore before the town lies as men have made it: straight, for the Long Quay
QUAY = {'z': 398., 'x': 118.}


def inside(k, x, z):
    """Metres to the shore, near enough: over nought on land. The true ones are reckoned from the heights after (base.coast)."""
    q, i = ISLES[k], ORDER.index(k)
    d = np.full(x.shape, -1e9)
    for n, P in enumerate(q['strokes']): d = stroke(x, z, P) if n == 0 else smax(d, stroke(x, z, P), q['melt'])
    a, b = q['rag']
    d = d + a * fbm(x, z, 150, SEED + i * 31, 2) + 1.25 * a * noise(x, z, 74, SEED + i * 31 + 5) + b * fbm(x, z, 36, SEED + i * 31 + 9, 2) + 1.8 * noise(x, z, 13, SEED + i * 31 + 17)
    if k == 'akkerey':
        w = (1 - ss(QUAY['x'], QUAY['x'] + 60, np.abs(x))) * ss(290, 340, z)
        d = d * (1 - w) + (QUAY['z'] - z) * w
    return d


# Where the land ends in a wall of chalk: (x, z, how far round, how high). Else it goes down to the sea in sand.
CLIFFS = {
    'akkerey': [(-560, 40, 95, 17), (560, 60, 85, 15), (420, 292, 95, 13), (-60, -432, 70, 12), (70, -430, 60, 10), (-392, 300, 60, 9)],
    'skarvey': [(-660, -590, 60, 15), (-570, -610, 60, 11)], 'lammey': [(-960, 290, 70, 12)], 'kirkey': [(812, 480, 45, 11), (740, 556, 40, 9)],
    'havrey': [(985, -230, 120, 21), (930, -390, 90, 18), (985, -110, 60, 16)], 'vestrey': [(-1400, -200, 110, 23), (-1340, -290, 80, 16), (-1390, 40, 70, 14)]}

BEACH = ([-80, -40, -20, -8, 0, 7, 18, 40, 80, 150], [-11, -6.2, -3.0, -1.05, 0, .85, 1.9, 3.6, 5.6, 7.2])

# the town's hill along its middle, from the south gate to the wood in the north: (z, how high, how broad its top, how far it takes to come down)
HILL = [(400, 0, 90, 60), (352, 3.6, 100, 60), (318, 6.5, 104, 60), (270, 12, 106, 64), (222, 20.5, 106, 68), (180, 30, 100, 70), (140, 40, 90, 72), (104, 50, 74, 74), (70, 56, 56, 76), (20, 56, 46, 78), (-14, 46, 38, 76), (-50, 27, 34, 74), (-100, 13, 38, 70), (-180, 7, 40, 70),
        (-260, 3, 40, 60), (-300, 0, 40, 60)]
# the rock the castle stands on: x, z, half its breadth and depth, how high its top lies
ROCK = {'x': 4., 'z': 42., 'a': 43., 'b': 40., 'top': 76.}


def hill(x, z):
    H, q = np.array(HILL, float)[::-1], np.arange(-340, 441.)
    top, w, f = (np.interp(z, q, blur(np.interp(q, H[:, 0], H[:, k])[:, None], 9)[:, 0]) for k in (1, 2, 3))
    side = np.abs(x - 6 * np.sin(z / 60)) + 5 * fbm(x, z, 60, SEED + 77, 2)
    t = np.clip((side - w * .55) / (w * .45 + f), 0, 1)
    return top * (1 - ss(0, 1, t))


def rock_d(x, z):
    """Metres inside the edge of the castle's rock."""
    q = ROCK
    u, v = (x - q['x']) / q['a'], (z - q['z']) / q['b']
    a = np.arctan2(v, u)
    r = 1 + .045 * np.sin(3 * a + 1.0) + .03 * np.sin(5 * a + 2.2)
    return (r - (np.abs(u) ** 2.5 + np.abs(v) ** 2.5) ** (1 / 2.5)) * min(q['a'], q['b'])


# swells and hollows that are there for a reason: (island, x, z, radius, height)
KNOLLS = [('akkerey', -470, 60, 95, 9), ('akkerey', 455, 95, 85, 8), ('akkerey', -330, 330, 70, 5), ('akkerey', 330, 200, 60, 5), ('akkerey', 0, -250, 80, 6),
          ('skarvey', -610, -565, 60, 8), ('lammey', -870, 345, 90, 11), ('kirkey', 742, 494, 60, 7), ('havrey', 880, -260, 120, 9), ('vestrey', -1262, -110, 130, 13), ('vestrey', -1190, 20, 60, 3)]

LAKE = {'x': 2., 'z': -362., 'r': 21., 'y': 3.2}          # the anchor's eye
LAKES = {'akkerey': [LAKE, {'x': 372., 'z': 96., 'r': 15., 'y': 5.4}]}          # and the mill's pond


def bare(k, x, z, rock=True):
    """The land as it lay before anybody came, and how near it is to the shore. rock: with the castle's rock in it, roughly (its cliffs: crag.py)."""
    d, i = inside(k, x, z), ORDER.index(k)
    y = np.interp(d, *BEACH)
    hi = np.zeros(x.shape)
    for q in CLIFFS.get(k, []): hi = np.maximum(hi, q[3] * (1 - ss(.30, 1.0, np.hypot(x - q[0], z - q[1]) / q[2] + .16 * fbm(x, z, 40, SEED + 5 + i, 2))))
    y = np.where((hi > .5) & (d > 0), np.maximum(y, hi * np.interp(d, [0, 2.5, 5.5, 9, 14, 30, 70, 130, 210], [0, .10, .62, .92, 1.0, .97, .72, .36, 0])), y)
    y = y + (2.6 * fbm(x, z, 170, SEED + 40 + i, 2) + .7 * fbm(x, z, 46, SEED + 60 + i, 2)) * ss(18, 90, d)
    for q in KNOLLS:
        if q[0] == k: y = y + q[4] * (1 - ss(0, 1, np.hypot(x - q[1], z - q[2]) / q[3] + .12 * fbm(x, z, 50, SEED + 8, 2))) * ss(4, 40, d)
    if k == 'akkerey':
        y = np.maximum(y, y * .3 + hill(x, z) * ss(0, 26, d))
        r = rock_d(x, z) + 1.5 * fbm(x, z, 17, SEED + 90, 2) - (0 if rock else 1e3)
        y = np.where(r > -26, np.maximum(y, y + (ROCK['top'] - y) * ss(-9.5, .5, r)), y)
    for q in LAKES.get(k, []):
        e = np.hypot(x - q['x'], z - q['z']) + 2.5 * fbm(x, z, 22, SEED + 3, 2)
        y = np.where(e < q['r'] + 22, y + (np.interp(e, [0, q['r'] - 5, q['r'], q['r'] + 3], [q['y'] - 2.6, q['y'] - 1.6, q['y'] - .05, q['y'] + .5]) - y) * (1 - ss(q['r'] + 3, q['r'] + 22, e)), y)
    return y, d


def grid(k, step, margin=44):
    P = np.array([p for S in ISLES[k]['strokes'] for p in S])
    x0, z0 = np.floor((P[:, 0] - P[:, 2]).min() - margin), np.floor((P[:, 1] - P[:, 2]).min() - margin)
    x1, z1 = np.ceil((P[:, 0] + P[:, 2]).max() + margin), np.ceil((P[:, 1] + P[:, 2]).max() + margin)
    return np.meshgrid(np.arange(x0, x1 + step, step), np.arange(z0, z1 + step, step))

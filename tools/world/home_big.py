"""The big island of home water out of a number: the mountain with the cave and the cairn, the river, the three villages and Old Aslak's yard (docs/generated-home.md).
`plan` says where each of them has its ground, on the outline alone, before there is any land; `lay` shapes the land round them and lets everything stand there."""
from water import *

CELL = 8.                   # metres between the points it is planned on
BERTH = (9.6, 14.5)         # Old Aslak's slip meets the water so far east and north of his yard's corner (aslak.py)
GREEN = (38., 50.)          # and the middle of the village lies so far east and south of it, more or less
ROOM = (62., 60., 44.)      # metres from their middles that the three villages are about
FOOT = 152.                 # how far out from its top the mountain is the ground of nobody


# ---------------------------------------------------------------- where everything has its ground

def outline(d):
    """Its shore about 0, 0: long or broad, with bays and points, and in the west a bay whose southern shore looks north: there the ships come in and Old Aslak builds his. Gives it with the heading of that shore."""
    R, two = d.R, d.two
    t = np.linspace(-np.pi, np.pi, 300, endpoint=False)
    r, long, turn = two(262, 296), two(1.0, 1.5), two(0, np.pi)
    k = ((np.cos(t - turn) / long ** .5) ** 2 + (np.sin(t - turn) * long ** .5) ** 2) ** -.5
    k *= 1 + sum(a * two(.4, 1.) * np.cos(n * t + two(0, 6.28)) for n, a in ((1, .07), (2, .07), (3, .13), (4, .08), (5, .06), (7, .03)))
    off = lambda a: (t - a + np.pi) % (2 * np.pi) - np.pi
    side = np.pi + two(-.24, .16)                                   # where the shore lies that looks north (over pi: further to the north)
    for _ in range(int(R.integers(1, 4))):                          # other bays, and a point beside each that shelters it
        a, w = two(0, 6.28), two(.16, .30)
        if abs((a - side + np.pi) % (2 * np.pi) - np.pi) < .75: continue
        k -= two(.16, .34) * np.exp(-(off(a) / w) ** 2)
        k += two(.08, .22) * np.exp(-(off(a + R.choice((-1, 1)) * w * 1.9) / (w * .7)) ** 2)
    r = r * np.clip(k, .55, 1.6)
    wide, deep = two(.30, .42), two(66, 100)
    o = off(side)
    r -= deep * ss(-.05, .05, o) * ss(wide + .2, wide, o)
    r += two(8, 30) * np.exp(-((o + .17) / .10) ** 2)
    return np.stack([r * np.cos(t), r * np.sin(t)], 1), side


def plan(d):
    """Everything about 0, 0: {P: its outline, yard, v: [the middles of the villages], top, mouth, spring, river: its middle, sea: where it runs out, second}. d: new.World with dice of its own."""
    R, two = d.R, d.two
    best, out = -1e9, None
    for n in range(400):
        q = _try(d)
        if q and q['like'] > best: best, out = q['like'], q
        if n > 60 and out: break
    if out is None: raise SystemExit('the big island: no room for its parts')
    return out


def _try(d):
    R, two = d.R, d.two
    P, side = outline(d)
    a, b = P.min(0) - 24, P.max(0) + 24
    x, z = np.meshgrid(np.arange(a[0], b[0], CELL), np.arange(a[1], b[1], CELL))
    land = within(x, z, P)
    D = far_from(~land, 400 / CELL) * CELL
    if b[0] - a[0] > 900 or b[1] - a[1] > 860: return None
    at = lambda F, p: F[int(np.clip(round((p[1] - a[1]) / CELL), 0, F.shape[0] - 1)), int(np.clip(round((p[0] - a[0]) / CELL), 0, F.shape[1] - 1))]
    far = lambda p, *Q: min(float(np.hypot(p[0] - q[0], p[1] - q[1])) for q in Q)
    def one(like):
        """A place where it likes to be, by chance."""
        f = np.where(land, like, 0).ravel()
        if f.sum() <= 0: return None
        j, i = divmod(int(R.choice(f.size, p=f / f.sum())), x.shape[1])
        return np.array([x[j, i], z[j, i]])
    # the shore that looks north, and the village over it
    rs = np.hypot(*P.T)
    t = np.arctan2(P[:, 1], P[:, 0])
    k = np.abs((t - side + .05 + np.pi) % (2 * np.pi) - np.pi) < .16
    E = P[k][np.argsort(rs[k])]
    inn, tip = np.hypot(*E.T).min(), np.hypot(*E.T).max()
    u = np.array([np.cos(side), np.sin(side)])
    for r in np.linspace(inn + 26, tip - 20, 9)[R.permutation(9)]:                     # not in the bay's corner, nor at its very end
        for m in np.arange(-46, 46, 2.):                                     # where the land begins, coming from the north
            p = u * r + (0, m)
            if within(np.array([p[0]]), np.array([p[1]]), P)[0]: break
        else: continue
        y = p - BERTH[0] * np.array([1, 0]) + (0, BERTH[1])
        v0 = y + GREEN + (two(-6, 10), two(-4, 10))
        if at(D, v0) > 40 and at(D, v0 + (-46, 10)) > 14: break
    else: return None
    X = lambda p: np.hypot(x - p[0], z - p[1])
    # the mountain: where nobody lives, on one side in the sea and with land before its south side, for there is the cave
    south = np.zeros(x.shape)                                       # metres of land due south of a place
    for j in range(len(x) - 2, -1, -1): south[j] = np.where(land[j], south[j + 1] + CELL, 0)
    top = one((X(v0) > 225) * (south > 215) * (D > 58) * np.exp(-((D - 100) / 34) ** 2))
    if top is None: return None
    a_ = two(-.42, .42)
    mouth = top + np.array([np.sin(a_), np.cos(a_)]) * two(112, 124)
    if at(D, mouth) < 80 or at(D, mouth + (0, 60)) < 24: return None
    T, M = X(top), X(mouth + (0, 20))
    v1 = one((X(v0) > 185) * (D > 38) * (D < 66) * (M > 74) * (T > FOOT + 34) * np.exp(-((M - 120) / 70) ** 2))
    if v1 is None: return None
    # the river: from the mountain's foot to the sea, where no village has its shore
    edge = (D > 0) & (D < CELL * 1.5)
    sea = one(edge * (X(v0) > 150) * (X(v1) > 130) * (T > 240))
    spring = one((D > 70) * (T > FOOT - 6) * (T < FOOT + 40) * (X(v0) > 110) * (X(v1) > 84) * (M > 74))
    if sea is None or spring is None: return None
    L = far(spring, sea)
    if not 190 < L < 430: return None
    e = (sea - spring) / L
    n = np.array([-e[1], e[0]])
    bow = two(-.16, .16) * L
    line = np.array([spring + e * L * f + n * bow * np.sin(np.pi * f) for f in np.linspace(0, 1, 40)])
    if min(at(D, p) for p in line[2:-6]) < 30 or any(min(far(p, v) for p in line) < r for v, r in ((v0, 96), (v1, 92), (top, FOOT - 10), (mouth + (0, 20), 60))): return None
    # the third village on its bank
    L2 = []
    for f in np.linspace(.3, .72, 15):
        p = spring + e * L * f + n * bow * np.sin(np.pi * f)
        for s in (-1, 1):
            q = p + n * s * two(40, 47)
            if at(D, q) > 46 and far(q, v0) > 165 and far(q, v1) > 150 and far(q, top) > FOOT + 20 and far(q, mouth + (0, 20)) > 84 and min(far(q, c) for c in line) > 34: L2.append((q, s, f))
    if not L2: return None
    v2, hand, f2 = L2[int(R.integers(len(L2)))]
    way = np.min([np.hypot(x - p[0], z - p[1]) for p in line[::2]], 0)
    V = np.minimum.reduce([X(v) for v in (v0, v1, v2)])
    second = one(edge * (V > 165) * (T > 205) * (way > 70) * np.clip(V - 165, 0, 120))
    if second is None: return None
    c = -second / max(1., np.hypot(*second))
    area = land.sum() * CELL ** 2
    like = R.random() * 1.5 + min(1., far(second, v0, v1, v2) / 220) + min(1., far(v0, v1) / 300) - abs(area / 262000 - 1) * 1.5
    return dict(like=like, P=P, yard=y, v=[v0, v1, v2], top=top, mouth=mouth, spring=spring, sea=sea, line=line, hand=hand, at=f2, second=second, r=float(np.sqrt(area / np.pi)))


def lay(s):
    """s: the Home (home.py)."""
    raise SystemExit("not there yet")

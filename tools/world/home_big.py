"""The big island of home water out of a number: the mountain with the cave and the cairn, the river, the three villages and Old Aslak's yard (docs/generated-home.md).
`plan` says where each of them has its ground, on the outline alone, before there is any land; `lay` shapes the land round them and lets everything stand there."""
from water import *
import heapq
import aslak, grow
import home_peak as peak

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
    for _ in range(int(R.integers(2, 5))):                          # other bays, some of them narrow and deep, and a point beside each that shelters it
        a, w = two(0, 6.28), two(.09, .28)
        if abs((a - side + np.pi) % (2 * np.pi) - np.pi) < .75: continue
        k -= two(.18, .30) * (1.45 if w < .17 else 1.) * np.exp(-(off(a) / w) ** 2)
        k += two(.10, .30) * np.exp(-(off(a + R.choice((-1, 1)) * w * 2.) / (w * two(.5, .8))) ** 2)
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
    # where chapter 2's start has his home: ground with the sea to the south of it
    sea_at = lambda m: ~land[np.clip(np.arange(len(x)) + int(round(m / CELL)), 0, len(x) - 1)]
    second = one((D > 20) * (D < 36) * sea_at(36) * sea_at(56) * sea_at(88) * ~sea_at(20) * (V > 150) * (T > 205) * (way > 70) * np.clip(V - 140, 0, 120))
    if second is None: return None
    c = -second / max(1., np.hypot(*second))
    area = land.sum() * CELL ** 2
    like = R.random() * 1.5 + min(1., far(second, v0, v1, v2) / 220) + min(1., far(v0, v1) / 300) - abs(area / 262000 - 1) * 1.5
    return dict(like=like, P=P, yard=y, v=[v0, v1, v2], top=top, mouth=mouth, spring=spring, sea=sea, line=line, hand=hand, at=f2, second=second, r=float(np.sqrt(area / np.pi)))


# ---------------------------------------------------------------- the land

def land(s):
    """Its ground: a land that rises inward, hills, the mountain, the river's valley, and level ground where somebody is to live."""
    q, d, w = s.big, s.dicer('land'), s.w
    R, two = d.R, d.two
    l = w.island(s.called[1], 'big', [tuple(map(float, p)) for p in q['P']], step=1., beach=1.25, ragged=7.)
    V, top, mouth, yard = q['v'], q['top'], q['mouth'], q['yard']
    far = lambda p: min(float(np.hypot(p[0] - v[0], p[1] - v[1])) - r for v, r in zip(V, ROOM))
    off = lambda p, L: float(np.hypot(L[:, 0] - p[0], L[:, 1] - p[1]).min())
    l.far = blur(np.repeat(np.repeat(far_from(l.C[::3, ::3] < 0, 70) * 3, 3, 0), 3, 1)[:l.C.shape[0], :l.C.shape[1]], 2)          # (Isle.C counts no further than 45 m)
    l._add(two(4.5, 7.) * ss(20, 130, l.far))
    l.swell(two(1.0, 1.7), two(85, 130))
    many, hills = int(R.integers(4, 7)), []
    for _ in range(400):                                             # hills, no two alike, where nobody lives
        if len(hills) == many: break
        p = two(l.x0, l.x1), two(l.z0, l.z1)
        r = two(40, 82)
        if l._at(l.far, *np.array(p)[:, None])[0] < 34 or far(p) < r * .6 or np.hypot(*(top - p)) < 170 or off(p, q['line']) < r * .75 or np.hypot(*(q['second'] - p)) < r + 20: continue
        if any(np.hypot(p[0] - u, p[1] - v) < (r + o) * .62 for u, v, o in hills): continue
        hills.append((*p, r))
        h = two(6, 9) + r * two(.03, .13)
        if R.random() < .4:
            a = two(0, 3.14)
            l.ridge([(p[0] + np.cos(a) * r * t, p[1] + np.sin(a) * r * t, h * (1 - t * t * .7)) for t in (-.8, -.3, .2, .8)], r * .62, rock=two(.3, .8), ledge=two(3.5, 5.5))
        else: l.hill(*p, h, r, top=r * two(0, .25))
    q['hills'] = hills
    for _ in range(int(R.integers(1, 3))):                           # a wall of rock over the sea, where nobody lands
        p = q['P'][int(R.integers(len(q['P'])))]
        if far(p) > 34 and np.hypot(*(q['second'] - p)) > 90 and np.hypot(*(yard - p)) > 110 and np.hypot(*(q['sea'] - p)) > 80: l.bluff((*map(float, p), two(40, 75)), two(7, 15))
    s.peak = peak.raise_(l, q, d)
    top = q['top'] = np.array(s.peak['top'])
    _valley(l, q, d)
    _landing(l, q, d)
    for v, r, steep in ((V[0], 60, .055), (V[1], 54, .08), (V[2], 40, .08)): d.ease(l, float(v[0]), float(v[1]), r, steep)
    _leas(l, q, d)
    _second(l, q)
    _holms(s, l, q, d)
    l.C = coast(l.H, l.step, MARGIN, 47)
    # Old Aslak's yard: as aslak.py has it
    aslak.moved(*map(float, yard))
    g = _Ground(l)
    l.H = aslak.shaped(g)
    t = aslak.taken(l.x, l.z)
    l.kept = np.maximum(l.kept, (t < .8) * 1.)
    l.busy |= (t < 3.2) | (aslak.out_of(l.x, l.z, *aslak.by(338, 363, 30, 65)) < 1)
    P = peak.climb(l, s.peak, d)
    if P is None: s.lacks.append('no path goes up the mountain')
    else:
        s.peak['way'] = P
        l.road(P, 1.7, 'gravel', steep=.46, edge=1.6, keep=True, worn=.8)
    return l


def _leas(l, q, d):
    """Level ground in many places, where nobody lives: he builds wherever he wants (Robin, 2027-01-01). Some lie open, some have their wood on them."""
    R, two, V = d.R, d.two, q['v']
    want, L = int(R.integers(14, 19)), []
    for k in range(3000):
        if len(L) == want: break
        p, r = np.array((two(l.x0, l.x1), two(l.z0, l.z1))), two(13, 25) if k < 900 else 12.5
        if l._at(l.far, *p[:, None])[0] < r + 8 or np.hypot(*(p - q['top'])) < FOOT + r + 8 or np.hypot(q['line'][:, 0] - p[0], q['line'][:, 1] - p[1]).min() < r + 20: continue
        if min(np.hypot(*(p - v)) - o for v, o in zip(V, ROOM)) < r + 18 or min(np.hypot(*(p - q['second'])), np.hypot(*(p - q['yard']))) < r + 46: continue
        if any(np.hypot(p[0] - u, p[1] - v) < r + o + 32 for u, v, o in L): continue
        L.append((*map(float, p), float(r)))
    e = noise(l.x, l.z, 22, l._own()) * 6
    for x, z, r in L * 2:                                            # (twice: the edge of one may have tipped another)
        D = np.hypot(l.x - x, l.z - z)
        m = D < r
        A = np.stack([np.ones(m.sum()), l.x[m] - x, l.z[m] - z], 1)
        c, *_ = np.linalg.lstsq(A, l.H[m], rcond=None)
        g = c[1:] * min(1., two(.02, .07) / max(1e-6, np.hypot(*c[1:])))
        H = np.maximum(c[0] + g[0] * (l.x - x) + g[1] * (l.z - z) + .3 * (l.H - blur(l.H, 6)), 1.7)
        l.H = l.H + (H - l.H) * ss(r + 26, r * .9, D + e) * ss(4, 18, l.far)
    q['leas'] = L


def _holms(s, l, q, d):
    """Low rocks and holms off its shores, alone or a few together, clear of every way a boat comes in and of the other islands."""
    R, two, P, V = d.R, d.two, q['P'], q['v']
    out = blur(far_from(l.H > 0, 90) * l.step, 2)
    keep = [(q['yard'] + (10, -60), 150.), (q['second'] + (0, 55), 115.), (q['sea'], 85.)] + [(P[int(np.argmin(np.hypot(*(P - V[1]).T)))], 105.)]
    for _ in range(int(R.integers(5, 10))):
        for _ in range(60):
            k = int(R.integers(len(P)))
            p = P[k] + (P[k] - P.mean(0)) / np.hypot(*(P[k] - P.mean(0))) * two(18, 46)
            if not (l.x0 + 20 < p[0] < l.x1 - 20 and l.z0 + 20 < p[1] < l.z1 - 20) or not 15 < l._at(out, *p[:, None])[0] < 42: continue
            if any(np.hypot(*(p - c)) < r for c, r in keep) or any(np.hypot(p[0] - x, p[1] - z) < r * 1.1 + 128 for i, (x, z, r) in s.where.items() if i != 1): continue
            break
        else: continue
        for _ in range(int(R.integers(1, 4))):
            c, r, a, t = p + (two(-13, 13), two(-13, 13)), two(4, 10), two(0, 3.14), two(1.1, 1.9)
            if l._at(out, *np.array(c)[:, None])[0] < r + 7: continue
            u, v = l.x - c[0], l.z - c[1]
            D = np.maximum(0, np.hypot((u * np.cos(a) + v * np.sin(a)) / t, (v * np.cos(a) - u * np.sin(a)) * t) / r + noise(l.x, l.z, 6, l._own()) * .22)
            l.H = np.maximum(l.H, np.where(D < 2.4, two(.9, 2.8) * (1 - D ** 1.7), -99.))
        keep.append((p, 60.))


class _Ground:
    """An island of water.py's as base.Land gives one: what aslak.py asks."""
    def __init__(s, l): s.l, s.H = l, l.H
    def grid(s): return s.l.x, s.l.z
    def at(s, F, x, z): return bil(F, (np.asarray(x, float) - s.l.x0) / s.l.step, (np.asarray(z, float) - s.l.z0) / s.l.step)


def _valley(l, q, d):
    """The ground falls with the river from its spring to the sea, and toward it from both sides. What is left to rivers.py: its bed, its banks, its bends."""
    P = along(np.array(q['line']), 2.)
    n = len(P)
    t = np.linspace(0, 1, n)
    top = float(np.clip(l.y(*P[0]), 7.5, 13))
    y = top * (1 - t) ** d.two(1.0, 1.35)
    D, K = near_line(l.x, l.z, P, 84)
    e = np.maximum(0, D + noise(l.x, l.z, 40, l._own()) * 9 * ss(12, 40, D))
    high = y[K] + 1. + .05 * np.maximum(0, e - 8) + .10 * np.maximum(0, e - 24) + .014 * np.maximum(0, e - 38) ** 2
    l.H = l.H + (np.minimum(l.H, high) - l.H) * ss(84, 56, D)
    l.H = l.H + (np.maximum(l.H, y[K] + .95) - l.H) * ss(38, 16, D) * ss(1, 14, l.C)
    q['falls'] = P, y


def _landing(l, q, d):
    """The shore that looks north, where Old Aslak has his yard and the ships come in, and the village's broad level ground over it."""
    x0, z0 = q['yard']
    X, Z = l.x - x0, l.z - (z0 - BERTH[1])
    up = np.interp(l.far + np.clip(l.C - l.far, -3, 3), [0, 6, 14, 26, 40, 80], [0, .6, 2.4, 6.2, 8.5, 9.])
    l.H = l.H + (up - l.H) * ss(112, 70, np.hypot(l.x - q['v'][0][0], l.z - q['v'][0][1])) * (l.C > 0)
    n = noise(l.x, l.z, 15, l._own()) * 1.6
    shore = np.interp(Z + n, [-34, -24, -14, -6, 0, 3, 8, 14.5, 18, 24, 31, 40, 60], [-9, -6.5, -3.6, -1.5, 0, .5, 1.6, 3.2, 3.8, 5.6, 8., 8.7, 9.])
    k = ss(-22, -6, X) * ss(56, 38, X) * ss(-40, -24, Z) * ss(78, 46, Z)
    l.H = l.H + (shore - l.H) * k


def _second(l, q):
    """Level ground with a beach and deep water to the south of it: a house with its door that way, a slip, a ship."""
    x0, z0 = q['second']
    X, Z = l.x - x0, l.z - z0
    n = noise(l.x, l.z, 13, l._own()) * 1.5 + noise(l.x, l.z, 37, l._own()) * 5
    # its shore is a shallow bow, no straight edge: round a headland it falls back at the sides, in a bay it comes forward
    wet = l.H[(np.abs(np.abs(X) - 30) < 6) & (np.abs(Z - 18) < 10)]
    bow = .011 * X ** 2 * (1 if len(wet) and (wet < .3).mean() > .3 else -.35)
    to = np.interp(Z + (n + np.clip(bow, -7, 16)) * ss(8, 20, Z), [13, 19, 25, 29, 34, 44, 60, 90], [3.1, 2.3, .8, 0, -1.3, -3.4, -7, -14])
    l.H = l.H + (np.where(Z > 13, to, 3.1) - l.H) * ss(34, 19, np.hypot(np.maximum(0, np.abs(X) - 4), np.minimum(Z, 0) + np.maximum(0, Z - 74)))


# ---------------------------------------------------------------- who lives there

# A village for each of the three (grow.SIZES' words): the crafts are those of Folk.WHO's people, a dwelling for every two of them, and houses for the households beside them (game/text/households.json).
VILLAGES = [
    dict(key='brynjasmark', farms=(8, 8), out=62, boats=(0, 0), fields=(3, 4), smith=1., role='big', stall=False, hall=False, table=True, crafts=['farmer', 'smith', 'weaver', 'farmer', 'weaver', 'fisher', 'weaver', '']),
    dict(key='dagnysnes', farms=(7, 7), out=58, boats=(2, 3), fields=(2, 3), smith=1., role='big', stall=True, hall=False, crafts=['merchant', 'fisher', 'farmer', 'weaver', 'merchant', 'merchant', '']),
    dict(key='torstensdal', farms=(4, 4), out=44, boats=(0, 0), fields=(2, 3), smith=0., role='big', stall=False, hall=False, crafts=['farmer', 'weaver', 'fisher', ''])]
GUEST = (-1.9, 1.05)                                                 # the chest by the first village's butcher's table, in the table's own directions


def villages(s, l):
    q, d = s.big, s.dicer('villages')
    out = []
    for n, S in enumerate(VILLAGES):
        x, z = map(float, q['v'][n])
        p = l.place(s.names[S['key']], 'big', x, z, r=S['out'] + 8)
        p.key = S['key']
        def first(p, L, n=n):
            if n == 0: _altar_and_table(s, l, p, L, d)
            # a stone with runes by the green
            at = _room(l, p, L, d, 1.2, (7.5, 11))
            if at:
                p.put(f'runestone_{1 + n % 2}', *at, float(np.degrees(np.arctan2(x - at[0], z - at[1]))))
                s.w.v['marks'].append({'k': 'runestone', 'x': round(at[0], 2), 'z': round(at[1], 2), 'l': 1., 'v': float(n)})
            if n == 1:
                at = _room(l, p, L, d, 1.6, (10, 17))
                if at:
                    p.put('workbench', *at, float(np.degrees(np.arctan2(x - at[0], z - at[1]))))
                    l.busy |= np.hypot(l.x - at[0], l.z - at[1]) < 3.2          # no house opens its door on it
        down = None
        if n == 0:
            a, b = np.array(aslak.WAY[-1][:2]), np.array((x, z))     # his path from the landing is the lane's lower end
            e = np.array([aslak.WAY[-1][0] - aslak.WAY[-3][0], aslak.WAY[-1][1] - aslak.WAY[-3][1]])
            e = e / np.hypot(*e) * 9
            down = [(x, z), tuple(b + (a + e - b) * .5), tuple(a + e), tuple(a)]
        elif n == 2:                                                 # down to the river's bank
            L = q['falls'][0]
            c = L[np.argmin(np.hypot(L[:, 0] - x, L[:, 1] - z))][:2]
            u = (c - (x, z)) / np.hypot(*(c - (x, z)))
            down = [(x, z), tuple((np.array((x, z)) + c - u * 11) / 2), tuple(c - u * 13)]
        grow.village(l, x, z, s.n * 100 + 11 * s.turn + n, S, place=p, down=down, first=first)
        if p.farms < S['farms'][0]: s.lacks.append(f'{p.name}: {p.farms} farms of {S["farms"][0]}')
        if n == 1 and not p.jet: s.lacks.append(f'{p.name} has no jetty')
        out.append(p)
    return out


def _room(l, p, L, d, r, ring):
    """Open ground r metres about, so far from the village's middle, off its lane: (x, z)."""
    for _ in range(80):
        a, far = d.two(0, 6.28), d.two(*ring)
        x, z = p.focus[0] + np.sin(a) * far, p.focus[1] + np.cos(a) * far
        if np.hypot(L[:, 0] - x, L[:, 1] - z).min() < r + 1.8: continue
        c = l._win(x, z, r)
        if (l.busy[c] & (np.hypot(l.x[c] - x, l.z[c] - z) < r) & (np.hypot(l.x[c] - p.focus[0], l.z[c] - p.focus[1]) > 9.5)).any(): continue
        return float(x), float(z)


def _altar_and_table(s, l, p, L, d):
    """What the first village has before anything else gets its ground: the altar with open grass about it, its face to the green; the butcher's table, and the chest a guest may use beside it."""
    x, z = p.focus
    at = _room(l, p, L, d, 7.5, (16, 19)) or _room(l, p, L, d, 6., (15, 22))
    if at is None: return s.lacks.append('no room for the altar')
    p.put('altar', *at, float(np.degrees(np.arctan2(x - at[0], z - at[1]))))
    l.busy |= np.hypot(l.x - at[0], l.z - at[1]) < 7.
    l.clear((*at, 13.))
    for _ in range(60):
        a = d.two(0, 6.28)
        t = x + np.sin(a) * 6.2, z + np.cos(a) * 6.2
        if np.hypot(L[:, 0] - t[0], L[:, 1] - t[1]).min() > 3.4: break
    b = a + np.pi + d.two(-.3, .3)                                   # it looks toward the fire
    p.put('butcherTable', float(t[0]), float(t[1]), float(np.degrees(b)))
    u = spun(*GUEST, b)
    c = float(t[0] + u[0]), float(t[1] + u[1])
    l.busy |= np.hypot(l.x - c[0], l.z - c[1]) < 1.5
    s.at['guest'] = [round(c[0], 2), round(c[1], 2), round(float((b + np.pi) % (2 * np.pi) - np.pi), 3)]


# ---------------------------------------------------------------- the ways between them

def trail(l, a, b, no=None, step=3.):
    """The way a man has trodden from a to b: round what is steep or wet and round people's houses. no(x, z): where it may not go. A point every three metres or so, or None."""
    n = int(round(step / l.step))
    H, x, z = blur(l.H, 2 / l.step)[::n, ::n], l.x[::n, ::n], l.z[::n, ::n]
    shut = (H < .7) | (far_from(l.busy, 3)[::n, ::n] < 1)
    dear = 1 + .6 * (noise(x, z, 30, l._own()) + 1)
    if no is not None: shut |= no(x, z)
    cell = lambda p: (int(round((p[1] - l.z0) / step)), int(round((p[0] - l.x0) / step)))
    A, B = cell(a), cell(b)
    for c in (A, B): shut[max(0, c[0] - 3):c[0] + 4, max(0, c[1] - 3):c[1] + 4] = False
    best, came, heap = {A: 0.}, {}, [(0., A)]
    N = [(j, i, float(np.hypot(j, i))) for j in range(-2, 3) for i in range(-2, 3) if (j or i) and max(abs(j), abs(i)) * min(abs(j), abs(i)) in (0, 1, 2) and not (max(abs(j), abs(i)) == 2 and min(abs(j), abs(i)) == 0)]
    while heap:
        f, c = heapq.heappop(heap)
        if c == B: break
        g = best[c]
        if f > g + np.hypot(c[0] - B[0], c[1] - B[1]) + 1e-6: continue
        for j, i, L in N:
            m = c[0] + j, c[1] + i
            if not (0 <= m[0] < H.shape[0] and 0 <= m[1] < H.shape[1]) or shut[m]: continue
            up = abs(H[m] - H[c]) / (L * step)
            t = g + L * (dear[m] + 26 * max(0, up - .08) ** 1.4 + (40 if up > .55 else 0))
            if t < best.get(m, 1e18):
                best[m], came[m] = t, c
                heapq.heappush(heap, (t + float(np.hypot(m[0] - B[0], m[1] - B[1])), m))
    if B not in came: return None
    P = [B]
    while P[-1] != A: P.append(came[P[-1]])
    P = np.array([(l.x0 + i * step, l.z0 + j * step) for j, i in P[::-1]])
    P[0], P[-1] = a, b
    return [tuple(map(float, q)) for q in np.array([np.convolve(np.pad(P[:, k], 2, mode='edge'), np.ones(5) / 5, 'valid') for k in (0, 1)]).T[::2]] + [tuple(map(float, b))]


def ways(s, l, V):
    """The paths: from village to village, and up to the cave and the mountain. One footbridge carries them over the river, by the third village."""
    q, d = s.big, s.dicer('ways')
    L, P = q['falls'][0], q['course']
    b = q['bridge']
    c, m = b['at'], b['n']
    over = lambda x, z: (np.abs((x - c[0]) * -m[1] + (z - c[1]) * m[0]) < 2.6) & (np.hypot(x - c[0], z - c[1]) < 13)
    no = lambda x, z: (near_line(x, z, P, 16)[0] < 6.5) & ~over(x, z)
    l.busy &= ~over(l.x, l.z)
    mx, mz = s.peak['mouth']
    shut = lambda x, z: no(x, z) | (np.hypot(x - mx, z - mz + 6) < 9)
    foot = tuple(map(float, s.peak['way'][0])) if 'way' in s.peak else (mx + 14, mz + 27)
    outs = [tuple(map(float, p.lane[0])) for p in V]                 # where each lane comes in from the land
    todo = [(outs[0], outs[1]), (outs[1], foot), (foot, (mx, mz + 1.4)), (outs[2], min((outs[0], outs[1]), key=lambda p: np.hypot(p[0] - outs[2][0], p[1] - outs[2][1])))]
    s.ways = []
    for a, b in todo:
        W = trail(l, a, b, shut)
        if W is None: s.lacks.append('no way from %.0f, %.0f to %.0f, %.0f' % (*a, *b)); continue
        if b == (mx, mz + 1.4): W = [a, (mx + (a[0] - mx) * .3, mz + 11), b]
        l.road(W, 1.15, 'earth', steep=.5, edge=1.5, keep=False, worn=.85)
        s.ways.append(W)


def _crossing(q, l):
    """Where one goes over the river: off the pond, near the third village, where its banks are low."""
    L, y = q['falls']
    far = np.hypot(*np.diff(L, axis=0).T).sum() / (len(L) - 1)
    k0 = int(np.argmin(np.hypot(L[:, 0] - q['v'][2][0], L[:, 1] - q['v'][2][1])))
    best = None
    for k in range(max(8, k0 - int(70 / far)), min(len(L) - int(45 / far), k0 + int(70 / far))):          # where it is crossed: off the pond, near the village
        if abs(k - k0) * far < 26: continue
        e = (L[k + 2] - L[k - 2]) / np.hypot(*(L[k + 2] - L[k - 2]))
        m = np.array([-e[1], e[0]])
        ends = L[k] + m * 7, L[k] - m * 7
        v = abs(abs(k - k0) * far - 36) + 20 * max(0., max(l.y(*p) for p in ends) - y[k] - 2.2)
        if best is None or v < best[0]: best = v, k, m
    _, k, m = best
    c = L[k][:2]
    q['bridge'] = dict(at=c, k=k, n=m, y=float(y[k]))


def _river(s, l, d):
    """The river for rivers.py: its bends, its breadth, the pond by the third village, and how high it may stand. Nobody builds where it is to run."""
    q = s.big
    _crossing(q, l)
    L, y = q['falls']
    far = np.r_[0, np.cumsum(np.hypot(*np.diff(L, axis=0).T))]
    k0, kb = int(np.argmin(np.hypot(L[:, 0] - q['v'][2][0], L[:, 1] - q['v'][2][1]))), q['bridge']['k']
    a, b = far[k0] - 11, far[k0] + 11                                # the pond, before the village
    n = np.gradient(L[:, :2], axis=0)
    n = np.stack([-n[:, 1], n[:, 0]], 1) / np.hypot(*n.T)[:, None]
    wave, size, t0 = d.two(62, 84), d.two(5.5, 8.5), d.two(0, 6.28)
    bow = size * np.sin(far / wave * 6.28 + t0 + .7 * np.sin(far / 131)) * ss(6, 40, far) * ss(far[-1] - 4, far[-1] - 50, far)
    bow *= ss(6, 34, np.abs(far - far[kb])) * (1 - .8 * ss(34, 12, np.abs(far - far[k0])))
    P = L[:, :2] + n * bow[:, None]
    half = .95 + 1.25 * ss(4, 60, far) + .5 * ss(60, far[-1], far) + .35 * np.sin(far / 23 + 1)*ss(40, 70, far)
    half = np.where(np.abs(far - far[kb]) < 12, np.minimum(half, 2.1), half)
    pond = 6.5 * ss(13, 4, np.abs(far - far[k0]))
    half = half + pond + 2.6 * ss(far[-1] - 22, far[-1], far)
    q['course'] = P
    D, K = near_line(l.x, l.z, P, 30)
    l.busy |= D < half[K] + 5.5
    l.busy |= np.hypot(l.x - q['bridge']['at'][0], l.z - q['bridge']['at'][1]) < 11
    i = np.unique(np.r_[np.arange(0, len(L), 4), np.nonzero(np.abs(far - far[k0]) < 16)[0][::2], len(L) - 1])
    pts = [(round(float(P[k][0]), 2), round(float(P[k][1]), 2), round(float(half[k]), 2)) for k in i]
    e = L[-1] - L[-4]
    e = e / np.hypot(*e)
    pts += [(round(float(P[-1][0] + e[0] * m), 2), round(float(P[-1][1] + e[1] * m), 2), r) for m, r in ((9, 5.2), (18, 7.))]
    at = lambda f: int(np.argmin(np.abs(far - f)))
    pin = (float(P[k0][0]), float(P[k0][1]), float(y[k0]) + .05)
    top = [(float(P[k][0]), float(P[k][1]), max(.1, float(y[k]))) for k in range(k0 + int(16 / far[1]), len(L) - 3, 9)]
    def after(land, w, c): _after(s, land, w, c, e)
    return dict(isle=1, seed=s.n * 50 + 4100, w=2.3, pts=pts, pin=[pin], top=top, pond=(tuple(map(float, P[at(a)])), tuple(map(float, P[at(b)]))), bank=2.6, reach=26., under=.7, lush=1.2,
                clear=[(float(q['bridge']['at'][0]), float(q['bridge']['at'][1]), 7.)], then=after)


class _Laid:
    """A land and a world that are written already, as Isle's own hands know them."""
    def __init__(s, l, w): s.l, s.w, s.slabs, s.walls, s.rows = l, s, w.home['slabs'], w.home['walls'], w.rows
    def y(s, x, z): return float(s.l.at(s.l.H, x, z))
    def row(s, n, basis, at, tint=(1, 1, 1)): s.rows.setdefault(n, []).append(np.array([*basis, *at, *tint, 0.], float))


def _after(s, l, w, c, e):
    """When the river runs: the footbridge over it, and by its mouth the hollow where the old pike stands. c: its course; e: which way it goes out."""
    b = s.big['bridge']
    k = c.nr(*b['at'])
    m, mid = b['n'], np.array([c.x[k], c.z[k]])
    half = float(c.r[k]) + 2.7
    ends = mid - m * half, mid + m * half
    deck = max(float(c.y[k]) + .72, *(min(float(l.at(l.H, *(p + o * m * 1.5))), float(c.y[k]) + 1.5) for p, o in zip(ends, (-1, 1))))
    x, z = l.grid()
    for p, o in zip(ends, (-1, 1)):                                  # its ends lie on the banks, not in them and not over them
        u, v = ((x - p[0]) * m[0] + (z - p[1]) * m[1]) * o, (x - p[0]) * -m[1] + (z - p[1]) * m[0]          # outward, and across
        f = np.hypot(np.maximum(0, np.abs(v) - 1.3), np.maximum(0, np.maximum(-.5 - u, u - 1.6)))
        l.H = l.H + (deck - .04 - l.H) * ss(5.5, 0, f) * (u > -.9)
    Isle._bridge(_Laid(l, w), ends[0], ends[1], 1.7, .22, deck)
    gx, gz = l.grid_a()
    t = np.abs((gx - mid[0]) * -m[1] + (gz - mid[1]) * m[0]), np.abs((gx - mid[0]) * m[0] + (gz - mid[1]) * m[1])
    l.A[..., 1] = np.maximum(l.A[..., 1], np.round(255 * ((t[0] < 1.1) & (t[1] < half + .2))).astype(np.uint8))
    l.C = coast(l.H, l.step)
    # the pike: still water beside the mouth, a hollow in the shallows with a rim one could stand on for her reeds, and clean sand to cast from
    end = np.array([c.x[c.sea], c.z[c.sea]])
    best = None
    for side in (-1, 1):
        v = np.array([-e[1], e[0]]) * side
        for far in np.arange(13, 30, 1.5):
            for out in np.arange(4, 26, 1.5):
                p = end + v * far + e * out
                if np.hypot(c.x - p[0], c.z - p[1]).min() < 12: continue
                C = float(l.at(l.C, *p))
                if not -15 < C < -9: continue
                for a in np.linspace(0, 6.28, 24, endpoint=False):
                    f = p + np.array([np.cos(a), np.sin(a)]) * 15.5
                    h = float(l.at(l.H, *f))
                    if not .22 < h < .95 or float(l.at(l.C, *f)) < 1.2: continue
                    way = [float(l.at(l.H, *(p + (f - p) * t))) for t in np.linspace(0, .8, 9)]
                    near = np.hypot(c.x - f[0], c.z - f[1]).min()
                    like = -abs(C + 11.5) * .2 - .05 * far - max(0, max(way) - .1) * 3 - abs(h - .45) - max(0, 7 - near)
                    if best is None or like > best[0]: best = like, p, f
    if best is None: return s.lacks.append('no still water by the river mouth')
    _, p, f = best
    D = np.hypot(x - p[0], z - p[1])
    F = np.hypot(x - f[0], z - f[1])
    n = noise(x, z, 7, 911) * .9
    to = np.interp(D + n, [0, 2.4, 4.2, 6, 8.5], [-1.6, -1.5, -.8, -.48, -.5])
    l.H = l.H + (to - l.H) * ss(12, 8, D) * ss(4, 8, F)
    l.C = coast(l.H, l.step)
    s.at['reeds'], s.at['reeds_from'] = [round(float(v), 2) for v in p], [round(float(v), 2) for v in f]


# ---------------------------------------------------------------- what grows and stands there

def dress(s, l, V):
    """Woods of several kinds with open ground between, what is gathered, the marks on the way up."""
    q, d, w = s.big, s.dicer('dress'), s.w
    R, two = d.R, d.two
    T = s.peak
    X, Z = T['top']
    high = lambda x, z: l._at(l.H, x, z)
    hill = lambda x, z: np.hypot(x - X, z - Z) < 175
    l.sparse.append(lambda x, z: 1 - ss(44, 82, high(x, z)))         # the trees get fewer toward the top
    l.wild('mixed', two(.62, .8))
    l.wild('heath', .7, lambda x, z: ss(34, 58, high(x, z)) * ss(112, 92, high(x, z)))
    l.wild('bare', 1., lambda x, z: ss(20, 60, high(x, z)))
    l.sparse.append(lambda x, z: 1 - .93 * ss(.72, .9, high(x, z) / T['high']))          # and its head is bald
    Q = [('village', *map(float, v)) for v in q['v']] + [('yard', *map(float, q['yard'])), ('second', *map(float, q['second']))]
    for k in range(int(R.integers(6, 9))):                           # woods, each of its own kind
        o = d.open_(l, Q, 34, 20)
        if not o: break
        l.wood((*o, two(38, 74)), str(R.choice(['mixed', 'needle', 'needle', 'birch', 'leaf', 'mixed'])), two(.95, 1.25))
        Q.append(('wood', *o))
    for v, r in zip(q['v'], (56, 46, 38)): l.clear((float(v[0]), float(v[1]), float(r)))
    l.clear((float(q['yard'][0]) + 10, float(q['yard'][1]) - 2, 22.))
    l.clear((float(q['second'][0]), float(q['second'][1]) + 6, 24.))
    for x, z, r in q['leas']:                                        # meadows, of no even shape
        if R.random() < .6: l.clear((x, z, r * .8)); l.clear((x + two(-.7, .7) * r, z + two(-.7, .7) * r, r * two(.4, .7)))
    # so many things to gather as the world that has always stood has on it
    l.sow(('berryBush_1', 'berryBush_2', 'berryBush_3'), 560, 'edge', 1.3)
    l.sow(('bush_1', 'bush_2', 'bush_3'), 380, 'edge', 1.3)
    l.sow(('tallGrass_1', 'tallGrass_2', 'tallGrass_3'), 420, 'open', .8)
    l.sow(('angelica_1', 'angelica_2'), 62, lambda x, z: ss(30, 3, near_line(x, z, q['falls'][0], 40)[0]) * ss(2, 4, near_line(x, z, q['falls'][0], 40)[0]) + .03, 1.2)
    l.sow(('looseStone',), 90, 'near', .9)
    l.sow(('driftwood',), 20, 'beach', 2.)
    l.sow(tuple(f'rock_{k}' for k in range(1, 7)), 220, lambda x, z: .25 + ss(12, 40, high(x, z)), 1.4)
    steep = blur(np.hypot(*np.gradient(l.H, l.step)), 3)              # (a crag of stones set on a wall juts out of it like a bone)
    l.sow(tuple(f'rockFormation_{k}' for k in range(1, 7)), 130, lambda x, z: (ss(14, 40, high(x, z)) + .04) * ss(1., .6, l._at(steep, x, z)), 3.)
    if 'way' in T: l.sow(('roseroot_1', 'roseroot_2'), 57, lambda x, z: ss(62, 76, high(x, z)) * ss(136, 124, high(x, z)) * (.25 + ss(18, 3, near_line(x, z, T['way'], 24)[0])) * (near_line(x, z, T['way'], 24)[0] > 1.6), .9)
    # the cairn on the top, the small ones up the way there, one at every bend
    l.put('varde', X, Z, two(0, 360), y=T['high'] - .05)
    l.busy |= np.hypot(l.x - X, l.z - Z) < 5
    l.info['look'] = [round(float(X), 2), round(float(Z), 2)]
    mx, mz = map(float, T['mouth'])
    if 'way' in T:
        P = T['way']
        l.info['climb'] = [[round(float(p[0]), 1), round(float(p[1]), 1)] for p in list(P[::6]) + [P[-1]]]
        a = np.unwrap(np.arctan2(*np.gradient(P, axis=0).T))
        turns, k = [5], 12
        while k < len(P) - 30:
            if abs(a[min(len(a) - 1, k + 9)] - a[k - 9]) > 1.7: turns.append(k); k += 40
            k += 1
        for k in turns + [k for k in range(55, len(P) - 40, 48) if min(abs(k - o) for o in turns) > 28]:
            c = peak.side_of(l, P, k)
            l.put(f'cairn_{R.integers(1, 3)}', float(c[0]), float(c[1]), two(0, 360), solid=(.5, 1.1))
        l.clear(Line([tuple(map(float, p)) for p in P[::12]], 9.))
    # the cave: its mouth in the wall, and bare trodden ground before it
    w.cave(mx, mz, 0.)
    l.put('caveMouth', mx, mz - 1.4, 0, y=T['y'] + .15)
    l.busy |= (np.abs(l.x - mx) < 6.5) & (l.z > mz - 8) & (l.z < mz + 9)
    l.clear((mx, mz + 8, 15.))
    l.paint('earth', (mx, mz + 1, 2.2), 7., .85)
    l.paint('gravel', (mx, mz - 1, 1.), 5., .5)
    l.info['cave'] = [round(mx, 2), round(mz + 2.2, 2)]
    w.v['marks'].append({'k': 'cave_mouth', 'x': round(mx, 2), 'z': round(mz + 2.2, 2), 'l': 1., 'v': 0.})
    # a dry place under a wall, on the way: who came too late to go up has slept there
    far = lambda c: min(float(np.hypot(np.array(W)[:, 0] - c[0], np.array(W)[:, 1] - c[1]).min()) for W in s.ways) if s.ways else 99
    G = blur(l.H, 1)
    gz, gx = np.gradient(G, l.step)
    up = np.hypot(gx, gz)
    wall = (blur((up > 1.1) * 1., 2) > .25) & (l.H > 5) & (l.H < 40) & ~l.busy
    flat = (blur(up, 3) < .30) & (l.C > 20) & ~l.busy & (np.hypot(l.x - mx, l.z - mz) > 30)
    n = far_from(wall, 7)
    I = np.argwhere(flat & (n > 2) & (n < 6))
    if len(I):
        c = min(((float(l.x[j, i]), float(l.z[j, i])) for j, i in I[R.permutation(len(I))[:300]]), key=lambda c: abs(far(c) - 14) + .02 * np.hypot(c[0] - mx, c[1] - mz))
        j = int(np.argmin(np.hypot(l.x[0] - c[0], l.z[:, 0][:, None] - c[1]).min(0))), int(np.argmin(np.abs(l.z[:, 0] - c[1])))
        a = float(np.arctan2(-gx[j[1], j[0]], -gz[j[1], j[0]]))      # its back to the wall
        l.put('leanTo', c[0], c[1], float(np.degrees(a)))
        b = spun(-1.9, .6, a)
        l.put('firewood', c[0] + b[0], c[1] + b[1], two(0, 360))
        b = spun(2.2, 3.4, a)
        l.put('logSeat', c[0] + b[0], c[1] + b[1], float(np.degrees(a)) + 90)
        l.clear((*c, 9.))
        l.busy |= np.hypot(l.x - c[0], l.z - c[1]) < 4.5
        l.info['shelter'] = [round(c[0], 2), round(c[1], 2)]
        w.v['marks'].append({'k': 'shelter', 'x': round(c[0], 2), 'z': round(c[1], 2), 'l': 1., 'v': 0.})


def _yard(s, l):
    """Old Aslak's house, when all else stands: its rooms are the last of all (indoors.gd knows the others by their number); and the ground he has worn."""
    class W: pass
    def up(w):
        o = W()
        o.rows = {n: w.rows.setdefault(n, []) for n in w.stock.shapes}
        o.home = {k: getattr(w, k) for k in ('walls', 'solids', 'rooms', 'roofs')} | {k: w.v[k] for k in ('v_fires', 'shafts', 'smokes', 'v_beds', 'lamps', 'v_doors')}
        aslak.raise_it(o)
        for n in [n for n, L in w.rows.items() if not L]: del w.rows[n]
        g = lambda w_, h_: np.meshgrid(l.x0 + (np.arange(w_) + .5) * (l.x1 - l.x0) / w_, l.z0 + (np.arange(h_) + .5) * (l.z1 - l.z0) / h_)
        b = W()
        b.H, b.S, b.A = l.H, l.S[0], l.A
        b.grid_s, b.grid_a, b.at = (lambda: g(l.pw, l.ph)), (lambda: g(l.aw, l.ah)), l._at
        aslak.trodden(b)
    s.w.last = getattr(s.w, 'last', []) + [up]


def lay(s):
    """s: the Home (home.py)."""
    l = land(s)
    s.rivers = [_river(s, l, s.dicer('river'))]
    V = villages(s, l)
    ways(s, l, V)
    dress(s, l, V)
    _yard(s, l)
    s.at['second'] = [round(float(v), 2) for v in s.big['second']]
    l.what = 'the big island'

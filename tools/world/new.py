"""A whole new water out of one number (Robin, 2026-12-31: the villages, cities and castles made "So that they can be generated well with new worlds also"): its islands, their hills, lakes, woods and beaches, and on them villages, a castle with its town,
farms and wild land, each on the ground that suits it. Nothing in it is placed by hand; the same number gives the same world.
    python tools/world/new.py 7 [name of its folder: new] [C:/folder/seen from above]        ; sh tools/run.sh water=new go=1 ...
What a settlement is like is not decided here: grow.py (villages), grow_town.py, grow_castle.py. This file shapes the land and finds the ground for them. How: docs/state/waters.md, "A new world"."""
import sys
from water import *

SEED = int(sys.argv[1]) if len(sys.argv) > 1 else 1
ID = sys.argv[2] if len(sys.argv) > 2 else 'new'
SHOW = sys.argv[3] if len(sys.argv) > 3 else None
R = np.random.default_rng(SEED * 7919 + 13)
PLAIN = '--land' in sys.argv                  # the land alone, to look at
two = lambda a, b: float(R.uniform(a, b))

# ---------------------------------------------------------------- the land

def shore(x, z, r, long=1., turn=0., bays=1.):
    """An island's outline about (x, z), r metres to its shore on the whole: longer than broad, with bays and tongues of land, never a disc."""
    t = np.linspace(0, 2 * np.pi, 120, endpoint=False)
    k = 1 + sum(a * bays * two(.5, 1.) * np.cos(n * t + two(0, 6.28)) for n, a in ((1, .10), (2, .16), (3, .13), (4, .08), (5, .07), (7, .035)))
    b0 = two(0, 6.28)
    for b in range(int(R.integers(2, 4)) if bays else 0):              # bays cut deep into it, and beside each a tongue of land that shelters it
        a, wide = b0 + b * 6.28 / 3 + two(-.5, .5), two(.20, .34)
        off = lambda q: (t - q + np.pi) % (2 * np.pi) - np.pi
        side = 1 if R.random() < .5 else -1
        k -= two(.26, .46) * np.exp(-(off(a) / wide) ** 2)
        k += two(.12, .30) * np.exp(-(off(a + side * wide * 1.9) / (wide * .7)) ** 2)
    k = np.clip(k, .38, 1.7)
    u, v = r * k * np.cos(t) * long ** .5, r * k * np.sin(t) / long ** .5
    c, s = np.cos(turn), np.sin(turn)
    return [(float(x + a * c - b * s), float(z + a * s + b * c)) for a, b in zip(u, v)]


def spread(sizes, gap):
    """Where the islands lie: the largest in the middle, the others round it, each so far from its neighbours that a ship goes between them, and no two the same way off."""
    at = [(0., 0.)]
    turn = two(0, 6.28)
    for n, r in enumerate(sizes[1:]):
        for far in np.arange(sizes[0] + r + gap, 4000, 18):
            a = [turn + (n + two(-.32, .32)) * 6.2832 / (len(sizes) - 1) + k * .22 for k in (0, 1, -1)]
            ok = [(np.cos(b) * far, np.sin(b) * far) for b in a]
            ok = [p for p in ok if all(np.hypot(p[0] - q[0], p[1] - q[1]) > r + s + gap * two(.8, 1.3) for q, s in zip(at, sizes))]
            if ok:
                at.append((float(ok[0][0]), float(ok[0][1])))
                break
    return at


def site(i, r, low=14., high=60., lie=.16, near=None, apart=(), rise=None):
    """The best ground on an island for a place r metres about: level enough, so far from the shore, away from what stands there already. near: draws it to a point. rise: how high over the sea it should lie. (x, z), or None."""
    n = max(2, int(6 / i.step))
    x, z, H, C = i.x[::n, ::n], i.z[::n, ::n], blur(i.H, 6 / i.step)[::n, ::n], i.C[::n, ::n]
    gz, gx = np.gradient(H, 6.)
    k = max(1, int(r / 6))
    steep, free = blur(np.hypot(gx, gz), k), blur(np.where((C > 9) & (i.kept[::n, ::n] < .5) & ~i.busy[::n, ::n], 1., 0.), k)
    s = -steep / lie * 1.6 - ((1 - free) * 5) ** 2 + .5 * noise(x, z, 90, i.sd + 501)
    s -= np.maximum(0, low - C) / 6 + np.maximum(0, C - high) / 40
    if near is not None: s -= np.hypot(x - near[0], z - near[1]) / 160
    if rise is not None: s -= np.abs(H - rise) / 14
    for q in apart: s -= 8 * ss(q[2] + r + 70, q[2] + r, np.hypot(x - q[0], z - q[1]))
    s = np.where((C > low * .6) & (free > .62), s, -1e9)
    j = np.unravel_index(np.argmax(s), s.shape)
    return (float(x[j]), float(z[j])) if s[j] > -6 else None


w = Water(ID, seed=SEED, name='', way=[0, -1], next={'south': 'home'}, warm=two(.1, .6), haze=two(.2, .6), wind=two(.7, 1.2), sea_ice=True)
big = two(235, 285)
sizes = [big] + [two(*q) for q in ((130, 170), (115, 150), (86, 112), (60, 90), (34, 52))[:int(R.integers(4, 7))]]
isles = []
for n, ((x, z), r) in enumerate(zip(spread(sizes, 95.), sizes)):
    o = shore(x, z, r, two(1.05, 1.7), two(0, 3.14), 1. if n else .8)
    i = w.island(f'Isle {n + 1}', ('big', 'village', 'village', 'farm', 'wild', 'wild')[n], o, step=1. if r > 100 else .5 if r < 60 else 1., beach=two(.9, 1.7), ragged=two(9, 15) if r > 100 else 6.)
    i.r0, i.at = r, (x, z)
    i.swell(two(1., 1.8), two(60, 110))
    isles.append(i)

taken_by = {}
def relief(i, n):
    """What makes an island one of its own: a high back of rock at one side, a hill or two, a bluff over the sea, a lake, a stream to the shore."""
    x, z = i.at
    a = two(0, 6.28)
    if n == 0 or R.random() < .6:                                      # a back of land across one side of it
        u, v, L = np.cos(a), np.sin(a), i.r0
        P = [(x + u * L * .42 - v * L * t, z + v * L * .42 + u * L * t, h) for t, h in zip(np.linspace(-.62, .62, 6), np.array([.25, .7, 1., .85, .6, .2]) * (two(26, 46) if n == 0 else two(10, 24)))]
        i.ridge(P, L * two(.24, .34), rock=two(.45, .9), ledge=two(4, 7))
    for _ in range(int(R.integers(1, 3))):
        b, d = two(0, 6.28), two(.2, .6) * i.r0
        i.hill(x + np.cos(b) * d, z + np.sin(b) * d, two(5, 13), i.r0 * two(.24, .4))
    if R.random() < .8:
        b = two(0, 6.28)
        q = max(((x + np.cos(b + k) * i.r0, z + np.sin(b + k) * i.r0) for k in np.linspace(0, 6, 7)), key=lambda p: -abs(p[1] - z - i.r0 * .2))
        i.bluff((*q, i.r0 * two(.22, .4)), two(8, 17))
    if n < 3 and R.random() < .85:
        s = site(i, 34, low=52, high=200)
        if s:
            y = i.lake(*s, two(20, 34))
            taken_by.setdefault(id(i), []).append((*s, 34.))

for n, i in enumerate(isles): relief(i, n)

# ---------------------------------------------------------------- who lives there

taken = {i: list(taken_by.get(id(i), [])) for i in isles}
def settle(i, kind, size, **o):
    """Finds the ground for a place and lets it grow there."""
    r = {'town': 95, 'castle': 60}.get(kind) or {'farm': 26, 'hamlet': 36, 'village': 50, 'large': 66}[size]
    s = site(i, r, apart=taken[i], **o)
    if s is None: print(f'{i.name}: no ground for {kind} {size}'); return None
    taken[i].append((*s, r))
    return s

plan = []                                       # (island, what, size, where)
s = settle(isles[0], 'town', '', low=70, high=170, lie=.22)
if s: plan.append((isles[0], 'town', 'great' if big > 262 else 'middle', s))
for i, k in ((isles[0], 'village'), (isles[0], 'farm'), (isles[1], 'large'), (isles[1], 'farm'), (isles[2], 'village'), (isles[3], 'hamlet')):
    s = settle(i, 'village', k, high=46)
    if s: plan.append((i, 'village', k, s))
s = settle(isles[2], 'castle', '', low=22, high=140, lie=.6, rise=14) if len(isles) > 4 else None
if s: plan.append((isles[2], 'castle', 'small', s))

if not PLAIN:
    import grow, grow_town, grow_castle
    for n, (i, what, size, (x, z)) in enumerate(plan):
        f = {'town': grow_town.town, 'village': grow.village, 'castle': grow_castle.castle}[what] if what != 'town' else grow_town.town
        f(i, x, z, SEED * 100 + n, size, None)
for i, what, size, s in plan: print(f'{i.name}: {what} {size} at {s[0]:.0f}, {s[1]:.0f}, {i.y(*s):.0f} m up')

# ---------------------------------------------------------------- what grows
for n, i in enumerate(isles):
    i.wild(str(R.choice(['mixed', 'leaf', 'birch', 'mixed'] if n < 4 else ['heath', 'birch', 'needle'])), two(.4, .7))
    for _ in range(int(R.integers(1, 4)) if n < 4 else 0):
        q = site(i, 40, low=30, high=400, lie=.5, apart=taken[i])
        if q:
            i.wood((*q, two(34, 64)), str(R.choice(['mixed', 'leaf', 'needle', 'birch'])), two(.9, 1.2))
            taken[i].append((*q, 30.))
    for q in taken[i]: i.clear((q[0], q[1], q[2] * .9))

q = isles[0]
a = np.arctan2(1, 0)
w.wake(q.at[0], q.at[1], 180)
w.save(show=SHOW)

"""KEEP=1 blender -b --factory-startup -P tools/sculpt/hearths.py -- <work>/hearths : what his fire gets by itself indoors (Robin, 2026-12-31): a small raised roof over the ridge where the smoke goes out, and a bed of flat stones and clay
with an edge of stones on a floor of boards: whole for one fire, or two ends and as much between them as a row of fires asks.
Laid out by game/src/hearths.gd. smokeHole: x along the ridge, nought where the two slopes meet; hearth*: x along the row, nought under the fire, z nought the boards. Brought in by tools/sculpt/one.sh."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
_a = sys.argv[sys.argv.index('--') + 1:]; sys.argv = ['x', '--', _a[0], 'none']
import build as B
from build import *

RUN, UP = .58, .56      # half its breadth, and how steep it is
WOOD = ['#80603f', '#745538', '#8b6844']
def thatch(L):
    """what is straw in it says so in its weight, which the game reads (src/shades.gd): by its colour soot and shadow made wood of straw and straw of wood, and on a turf roof its posts were green"""
    for q in L: q.w[:] = .5
    return L
def slope(d, seed, z0):
    """one side of its straw: two courses, thick at their cut ends"""
    r = np.random.RandomState(seed); X = np.linspace(-.70, .70, 19); L = []; ca = 1 / math.hypot(1, UP); sa = UP * ca; E = RUN / ca + .06; N = V(0, d * sa, ca); D = V(0, d * ca, -sa)
    P = lambda x, u, n: np.stack(np.broadcast_arrays(x, d * (ca * np.asarray(u, float) + sa * np.asarray(n, float)), z0 + RUN * UP + ca * np.asarray(n, float) - sa * np.asarray(u, float)), -1)
    for i, (u0, u1, n0, n1, b) in enumerate(((-.02, .40, .085, .100, .050), (.30, E, .055, .085, .005))):
        x, t = np.meshgrid(X, np.linspace(0, 1, 5), indexing='ij'); rag = .035 * (noise(X * 9 + seed, i) - .5) * 2; u = u0 + t * (u1 + rag[:, None] - u0); n = n0 + (n1 - n0) * t + .014 * (noise(x * 9 + seed, u * 6 + i) - .5)
        c = lerp(np.broadcast_to(hx('#c6a55d'), x.shape + (3,)), hx('#94773c'), ss(.35, .75, noise(x * 40 + seed, u * 3 + i) * .7 + noise(x * 5, u * 4 + seed) * .4)[..., None] * .8) * (.88 + .16 * t)[..., None]; L.append(facing(skin(P(x, u, n), c), N))
        xx, s = np.meshgrid(X, np.linspace(0, 1, 2), indexing='ij'); L.append(facing(skin(P(xx, u[:, -1:] - .02 * s, n[:, -1:] + (b - n[:, -1:]) * s), hx('#c4a65f') * ((1.0 - .4 * s) * (.72 + .5 * noise(xx * 60, s * 3 + seed)))[..., None]), D))
        k = 46; xs = r.uniform(-.68, .68, k); ue = np.interp(xs, X, u[:, -1]); L.append(straws(P(xs, ue - .03, n1 - r.uniform(.0, .06, k)), np.tile(D, (k, 1)) + r.normal(0, .10, (k, 3)), np.tile(N, (k, 1)), .07, .009, seed + i, ['#d3b56d', '#b89a55', '#9c7f43']))
    L.append(facing(skin(P(*np.meshgrid([-.69, .69], [0, E - .02], indexing='ij'), .0), hx('#2c2019')), -N))      # black with soot from below
    for sx in (-.698, .698): u, s = np.meshgrid(np.linspace(0, E - .03, 6), [0, 1], indexing='ij'); L.append(facing(skin(P(np.full(u.shape, sx), u, s * .085), hx('#ab8c49') * (.6 + .6 * noise(s * 9 + seed, u * 40))[..., None]), (sx, 0, 0)))
    return L
def collar(hl, hw, seed):
    """straw or sod laid up against its foot all the way round, thick by the boards and lying out over the roof, on one as steep as on a low one"""
    P0, N = [], []
    for sx, sy in ((1, 1), (-1, 1), (-1, -1), (1, -1)):
        a0 = {(1, 1): 0, (-1, 1): 1, (-1, -1): 2, (1, -1): 3}[(sx, sy)] * math.pi / 2
        for k in range(5): a = a0 + k / 4 * math.pi / 2; P0.append((sx * hl, sy * hw)); N.append((math.cos(a), math.sin(a)))
        ex, ey = {(1, 1): (-hl, hw), (-1, 1): (-hl, -hw), (-1, -1): (hl, -hw), (1, -1): (hl, hw)}[(sx, sy)]
        for k in range(1, 7): t = k / 7; P0.append((sx * hl + (ex - sx * hl) * t, sy * hw + (ey - sy * hw) * t)); N.append(N[-1] if k > 1 else (math.cos(a0 + math.pi / 2), math.sin(a0 + math.pi / 2)))
    P0.append(P0[0]); N.append(N[0]); P0, N = np.array(P0), np.array(N); m = len(P0); T = np.array([0, .16, .34, .52, .70, .86, 1.]); i = np.arange(m); i[-1] = 0
    out = .29 + .05 * (noise(P0[:, 0] * 4 + seed, P0[:, 1] * 4) - .5); x = P0[:, None, 0] + N[:, None, 0] * T * out[:, None]; y = P0[:, None, 1] + N[:, None, 1] * T * out[:, None]
    z = .60 - .86 * np.abs(P0[:, 1])[:, None] - .02 * T - .61 * T ** 3 + .035 * (noise(x * 7 + seed, y * 7) - .5) * (T > 0); c = hx('#c2a159') * (.70 + .30 * noise(x * 30, y * 30) + .22 * noise(x * 6 + 3, y * 6))[..., None] * (.80 + .20 * ss(0, .3, T))[None, :, None]
    s = skin(np.stack([x, y, z], 2), c); return [facing(s, (0, 0, 1))]
def smoke_hole():
    """four posts through the thatch, boards on all four sides from the roof up to over the ridge, a gap for the smoke, a small roof of straw over it"""
    L = []; hw, hl, lo, hi = .34, .55, .50, .66
    for x in (-hl, hl):
        for y in (-hw, hw): L.append(timber((x, y, -.35), (x, y, hi + .06), .085, .085, c=WOOD, ch=.012, seg=3))
        L += [timber((x + (.012 * (i % 2)) * (1 if x > 0 else -1), -hw, z), (x + (.012 * (i % 2)) * (1 if x > 0 else -1), hw, z), .162, .034, (1, 0, 0), c=WOOD, seg=2) for i, z in enumerate((lo - .085, lo - .235, lo - .385))] + [timber((x, -hw - .10, hi + .03), (x, hw + .10, hi + .03), .075, .085, (1, 0, 0), c=WOOD, seg=2)]
        for z, w in ((hi + .11, .36), (hi + .22, .19), (hi + .32, .06)): L.append(timber((x, -w, z), (x, w, z), .115, .030, (1, 0, 0), c=WOOD, seg=2))
    for s in (-1, 1):
        for i, z in enumerate((lo - .085, lo - .235, lo - .385, lo - .535)): L.append(timber((-hl - .05, s * (hw + .012 * (i % 2)), z), (hl + .05, s * (hw + .012 * (i % 2)), z), .162, .034, (0, s, 0), c=WOOD, seg=3))
        L.append(timber((-hl - .12, s * hw, hi + .03), (hl + .12, s * hw, hi + .03), .075, .085, (0, s, 0), c=WOOD, seg=3))
    L.append(facing(skin(np.array([[V(x, y, lo - .02) for y in (-hw, hw)] for x in (-hl, hl)]), hx('#1f1712')), (0, 0, 1)))      # nothing of the ridge is seen through the gap, only the dark
    for i, d in enumerate((-1, 1)): S = slope(d, 611 + i * 7, hi + .07); L += thatch(S[:-3]) + S[-3:-2] + thatch(S[-2:])      # but its underside, which is soot
    L += thatch(collar(hl + .05, hw + .045, 41))
    z = hi + .07 + RUN * UP + .105; L += thatch([tube([V(x, 0, z + .010 * math.sin(x * 9)) for x in np.linspace(-.71, .71, 7)], [.075, .085, .088, .085, .075], 10, 14, lambda t, A, p: lerp(np.broadcast_to(hx('#c2a159'), (len(t), 3)), hx('#90743b'), (ss(.35, .75, noise(A * 5, t * 4)) * .8)[:, None]) * (.80 + .25 * noise(A * 11, t * 7))[:, None], cap=True)])
    for x in (-.50, -.02, .46): L += [log((x + s * .02, -s * .05, z + .17), (x + s * .02, s * .27, z - .13), .020, .017, ['#8a6a46', '#7b5d3e'], None, 6, 3, .07, end=ENDW) for s in (-1, 1)]
    return L

W2 = .72      # to the middle of its edge stones
CLAY = '#93795a'
def bed(x0, x1, seed, ends=()):
    """clay beaten flat with stones laid in it, black where the fire is; an edge of stones on both sides, and at its ends"""
    r = np.random.RandomState(seed); L = []; far = lambda p: np.hypot(np.maximum(np.abs(p[:, 0]) - (.0 if ends else 9), 0), p[:, 1])
    def soot(q): k = (ss(.66, .30, np.abs(q.p[:, 1])) * .62)[:, None]; q.c = lerp(q.c, hx('#40362f') * (.8 + .4 * noise(q.p[:, 0] * 9, q.p[:, 1] * 9))[:, None], k); return q
    X, Y = np.meshgrid(np.linspace(x0, x1, 9 if x1 - x0 < 1.2 else 13), np.linspace(-W2, W2, 13), indexing='ij'); Z = .030 + .016 * (noise(X * 5 + seed, Y * 5) - .5) * ss(0, .12, X - x0) * ss(0, .12, x1 - X); L.append(soot(facing(skin(np.stack([X, Y, Z], 2), hx(CLAY) * (.80 + .36 * noise(X * 11 + seed, Y * 11))[..., None]), (0, 0, 1))))
    y = -W2 + .12      # the flat stones, in rows
    while y < W2 - .10:
        d = r.uniform(.20, .28); d = min(d, W2 - .06 - y); x = x0 + (.10 if x0 in ends else 0) + r.uniform(0, .05)
        while x < x1 - .12:
            w = min(r.uniform(.20, .36), x1 - (.08 if x1 in ends else 0) - x)
            if w > .09: q = cobble((x + w / 2, y + d / 2, .022), (w * .47, d * .46, .030 + r.uniform(0, .008)), None, ROCK, 11, 5, 5.0); L.append(soot(q))
            x += w + .012
        y += d + .010
    for s in (-1, 1):
        x = x0 - (.05 if x0 in ends else 0)
        while x < x1 - .02:
            w = min(r.uniform(.17, .30), x1 + (.05 if x1 in ends else 0) - x)
            if x1 - x - w < .10: w = x1 + (.05 if x1 in ends else 0) - x
            L.append(cobble((x + w / 2, s * (W2 + r.uniform(-.01, .01)), .040), (w * .52, .072, .066 + r.uniform(-.008, .014)), None, ROCK, 11, 7, 3.4)); x += w
    for e in ends:
        y = -W2 + .06
        while y < W2 - .06:
            w = min(r.uniform(.17, .30), W2 - .05 - y)
            if W2 - .05 - y - w < .10: w = W2 - .05 - y
            L.append(cobble((e, y + w / 2, .040), (.072, w * .52, .066 + r.uniform(-.008, .014)), None, ROCK, 11, 7, 3.4)); y += w
    return L

B.out('smokeHole', smoke_hole(), .03, .5, None)
B.out('hearthOne', bed(-W2, W2, 21, (-W2, W2)), .02, .5); B.out('hearthEnd', bed(-W2, .0, 22, (-W2,)), .02, .5)
for v in range(2): B.out('hearthMid%d' % v, bed(-.5, .5, 23 + v), .02, .5)
O.save()

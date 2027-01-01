"""Running water, and the ponds it goes through: the last thing done to an island's land (make.py for home; for the south water.sh calls this file:  python tools/world/rivers.py south).

A river runs in a valley of its own: its water a little under the meadow beside it, its banks soft, the slope outside a bend steeper than inside it, gravel inside the bend; quick over stones where it goes from one bend
to the next, slow and deep in the bend itself; it widens into a pond and leaves it again in one piece, with one water. Before this, home's river was a trench of one breadth ten metres down in level ground, ending
square against a round hole (Robin, 2026-12-30: "this looks weird", "the river flows weird").

What a river is to the game (land.gd): {k: 'river', w: its half breadth where it is a river, pts: [[x, z, how high it stands, half breadth there, how fast it runs, m a second], ...]}. A pond it goes through is in the list of
waters too, as a lake that says in: 1: it has a name to the ear, the ice and the tests, and no water of its own to draw."""
import sys
from base import *
import tidy

DEEP, SHELF, SLOPE = 2.4, .4, .62        # as tidy.py's lakes: how deep in the middle, how broad the shallow edge, how steep it falls from there

# Every river that is laid. pts: x, z, half breadth: the middle of the water, from its spring to the sea. gone: the old beds, filled up from their rims first: a line, and how far to either side.
# pin: where the water stands at a height of its own (x, z, how high). top: no higher than this there and in between (it has cut its way through what rises before it). berth: where a boat lies, kept clear. pond: the piece of it that is a pond, from (x, z) to (x, z), and its deepest. bank: how broad the slope beside it is, for each metre of its height.
HOME = [dict(
    isle=1, seed=4100, w=2.4,
    pts=[(599.5, 97, .7), (601.2, 101, .85), (605.4, 103.4, .95), (607.6, 106.6, 1.05), (610, 109.4, 1.3), (613, 113, 6), (615.6, 116.4, 9.2), (618.6, 121, 9.6), (620.4, 126, 6.6), (620.8, 131, 4.4), (620.2, 137, 2.9), (617.6, 146, 2.3), (618.8, 158, 2.1), (626, 169, 2.4),
         (634, 181, 2.7), (637.4, 195, 2.4), (633, 208.5, 2.1), (626, 220, 2.5), (623.8, 234, 2.8), (628.6, 248, 2.4), (637, 260, 2.2), (641.6, 274, 2.7), (638.6, 289, 2.3), (631.4, 301, 1.9), (629.6, 314, 1.8), (634, 327, 1.7),
         (641.6, 338, 1.8), (646.4, 350, 2.4), (644.6, 363, 2.7), (642.6, 374, 2.5), (645.4, 385, 2.9), (653.4, 393.5, 3.6), (662, 400.5, 5.), (671, 407, 7.)],
    gone=[([(620.5, 125.7), (622.4, 145), (626, 170), (631.4, 192), (633, 214), (632, 240), (632.6, 262), (634.2, 290), (635.4, 312), (640, 330), (643.4, 343)], 21.), ([(620.2, 123)], 20.), ([(643.4, 343), (645, 360), (646.6, 380), (647.1, 393.6)], 9.)],
    pin=[(609.6, 109, 9.5), (621, 133, 9.5)], under=.75, top=[(628.6, 248, 4.6), (641.6, 274, 3.8), (631.4, 301, 2.95), (634, 327, 2.05), (646.4, 350, 1.25), (642.6, 374, .55), (653.4, 393.5, .12)], pond=((610.2, 109.6), (621, 131)), bank=2.6,
    path=[(624, 662, 121, 136)], stays=[(613, 628.5, 128, 131.5)], berth=[(619.2, 127.4), (621.3, 127.4), (623.4, 127.4)]),
        dict(isle=1, seed=4200, w=12., still=1, pts=[(723, -16, 11.6), (728, -14.6, 13), (732, -13.6, 12.6), (736, -13, 11.4)], gone=[([(728.7, -14)], 25.)], pin=[(728, -14, 6.15)], pond=((723, -16), (736, -13)), bank=3.4, as_=2),
        dict(isle=9, seed=4900, w=.95, pts=[(529.6, 881.4, 1.6), (531.4, 880.4, 3.), (533.2, 877.6, 2.2), (534.2, 874.4, 1.), (533.4, 870.4, .85), (535.6, 866.6, .9), (537.2, 862.6, 1.1), (536.6, 858.6, 1.6), (537.4, 853, 2.4)],
             gone=[([(531.5, 880.7)], 6.), ([(531.7, 879.5), (534.5, 874.7), (529.4, 868.3), (534.7, 864.1)], 3.4)], pin=[], pond=((529.6, 881.4), (533.6, 876.4)), bank=2.2, reach=16., under=.35, lush=.6)]
# the south (Akkerey): the brook through Humleby; the mill's pond, which was a dry hollow, and the river out of it that was a canal from nowhere to nowhere (its bridge is kept); the anchor's eye, a dry hollow with a path round it
SOUTH = [
    dict(isle=0, seed=5100, w=2.2, as_=0, reach=20., bank=2.4,
         pts=[(-374, 301.5, 2.), (-371.6, 298, 3.2), (-368.4, 292.5, 2.2), (-363.4, 285, 1.6), (-363, 275, 1.9), (-357.6, 264, 2.1), (-353, 253, 2.2), (-352.6, 242, 2.3), (-353, 231, 2.2), (-349.6, 219, 2.3), (-354.4, 206, 2.5),
              (-353.4, 194, 2.2), (-346.6, 182, 2.2), (-346.4, 169, 2.5), (-339.6, 157, 2.1), (-332, 146, 2.3), (-332, 134, 2.5), (-327, 124, 3.2), (-326, 115, 4.6), (-327, 105, 6.4)],
         gone=[([(-376, 306), (-362, 276), (-352, 246), (-354, 214), (-342, 176), (-330, 140), (-327, 124)], 7.2)], pin=[(-352.6, 242, 4.95)], pond=((-374, 301.5), (-368.4, 292.5)), level=7.9, deep=1.5, stays=[(-362, -344, 236, 246.5)], path=[(-364, -342, 234, 248)], road=1),
    dict(isle=0, seed=5200, w=2.3, as_=1, drop=2, reach=24., bank=2.6,
         pts=[(363, 90, 6.), (367.4, 94, 10.6), (373, 99, 12.), (379.4, 105.4, 8.4), (384.6, 112.4, 3.8), (388, 121, 2.3), (394.6, 131, 2.3), (403.4, 141, 2.6), (405.4, 153, 2.4), (412, 165.6, 2.2), (423.5, 180, 2.3), (432, 189.6, 2.3),
              (441.6, 194.4, 2.6), (448, 204, 2.4), (457.6, 212, 2.3), (463, 222, 2.7), (473, 229.6, 3.1), (484, 233.6, 4.4), (495, 238.6, 6.4)],
         gone=[([(382, 116), (404, 152), (424, 181), (446, 204), (472, 228)], 10.4), ([(361, 92.5), (346, 82), (342, 79)], 8.)], pin=[(373, 99, 4.5), (384.6, 112.4, 4.5)], top=[(388, 121, 4.1), (403.4, 141, 3.1), (423.5, 180, 2.35), (448, 204, 1.6), (473, 229.6, .35)],
         pond=((363, 90), (384.6, 112.4)), stays=[(414, 433, 169, 191)], path=[(412, 435, 167, 193)], road=1),
    dict(isle=0, seed=5300, w=12., still=1, pts=[(-5, -363, 13.6), (-1, -362.4, 15.6), (3, -361.6, 15.8), (7, -360.6, 14.2)], pin=[(2, -362, 2.95)], pond=((-5, -363), (7, -360.6)), bank=3.4, reach=26., lush=.8)]


class Laid(Land):
    """An island of a water that is made already (game/data/<water>/)."""
    def __init__(s, water, info, i):
        s.i, s.q, s.dir = i, info['lands'][i], os.path.join(TO, water)
        q = s.q
        a = np.frombuffer(s._r(f'land{i}_h.bin'), np.float32).reshape(q['H'], q['W'], 2)
        s.H, s.C = a[..., 0].astype(float), a[..., 1].astype(float)
        s.S = np.frombuffer(s._r(f'land{i}_s.bin'), np.uint8).reshape(q['ph'], q['pw'], 4).copy()
        s.A = np.frombuffer(s._r(f'land{i}_a.bin'), np.uint8).reshape(q['ah'], q['aw'], 4).copy()
        s.T = np.frombuffer(s._r(f'land{i}_t.bin'), np.uint8).reshape(q['ph'], q['pw'], 4).copy() if q.get('more') else None

    def _r(s, n):
        with gzip.open(os.path.join(s.dir, n + '.gz')) as f: return f.read()

    def save(s):
        w = os.path.basename(s.dir)
        write(f'{w}/land{s.i}_h.bin', np.stack([np.round(s.H, 3), np.round(s.C, 2)], -1).astype(np.float32).tobytes())
        write(f'{w}/land{s.i}_s.bin', s.S.tobytes())
        write(f'{w}/land{s.i}_a.bin', s.A.tobytes())
        if s.T is not None: write(f'{w}/land{s.i}_t.bin', s.T.tobytes())


class LaidWorld(World):
    def __init__(s, water):
        s.water = water
        r = lambda n: gzip.open(os.path.join(TO, water, n + '.gz')).read()
        s.home = json.loads(r('home.json'))
        R = np.frombuffer(r('things.bin'), np.float32).reshape(-1, 16).astype(float)
        s.rows = {n: [q for q in R[int(f):int(f + k)].copy()] for n, (f, k) in s.home['things'].items()}
        s.solid, s.grow, s.after, s.next = {}, {}, {}, {}
        for q in s.home['solids']:
            if len(q) > 6 and q[5]: s.solid[q[5], int(q[6])] = q
        for d in s.home['grow']:
            s.grow[d['q'][0], int(d['q'][1])] = d
            if d.get('alt'): s.after[d['alt'][0], int(d['alt'][1])] = d

    def save(s):
        f, R = 0, []
        for n, L in s.rows.items():
            s.home['things'][n] = [f, len(L)]
            f += len(L)
            R += L
        write(f'{s.water}/things.bin', np.array(R, np.float32).tobytes())
        write(f'{s.water}/home.json', json.dumps(s.home, separators=(',', ':'), ensure_ascii=False).encode())


# ---------------------------------------------------------------- its course

def soft(a, n):
    """A row of numbers softened over n of them to either side."""
    n = max(1, int(n))
    for _ in range(2): a = np.convolve(np.pad(a, n, mode='edge'), np.ones(2 * n + 1) / (2 * n + 1), 'valid')
    return a


class Course:
    """The middle of a river, a point every quarter of a metre: x, z, r (half its breadth), y (its water), v (how fast), deep, bend (over nought: it bends to the right; 1 in a tight bend)."""
    STEP = .25

    def __init__(s, c, l, G):
        P = along(np.array(c['pts'], float), s.STEP)
        n = c['seed']
        far = np.r_[0, np.cumsum(np.hypot(*np.diff(P[:, :2], axis=0).T))]
        t = np.arange(0, far[-1], s.STEP)
        s.x, s.z, r = (np.interp(t, far, P[:, k]) for k in range(3))
        s.t, s.n = t, len(t)
        k = 1 / s.STEP
        a = np.unwrap(np.arctan2(np.gradient(s.z), np.gradient(s.x)))
        s.bend = np.clip(soft(np.gradient(a, s.STEP), 3 * k) * 14, -1, 1)
        s.a = soft(a, 1 * k)
        s.wide = np.zeros(s.n)                                              # where it is a pond, and no river
        if 'pond' in c:
            i, j = s.nr(*c['pond'][0]), s.nr(*c['pond'][1])
            if c.get('still'): j = s.n
            s.wide[i:j] = ss(3.4, 5.5, r[i:j]) if r[i:j].max() > 5 else ss(1.2, 1.8, r[i:j])
        s.r = r * (1 + (1 - s.wide) * (.13 * noise(t, t * 0, 9, n + 1) + .07 * noise(t, t * 0, 3.4, n + 2)))
        s.pond = (s.nr(*c['pond'][0]), s.nr(*c['pond'][1])) if 'pond' in c else (0, 0)
        s.sea = s.n - 1 if c.get('still') else np.argmax(l.at(G, s.x, s.z) < -.35) if (l.at(G, s.x, s.z) < -.35).any() else s.n - 1
        s._level(c, l, G)
        s.run(c)

    def run(s, c):
        """How fast it runs and how deep it is, once it is known how it falls."""
        k = 1 / s.STEP
        # quick where it falls and is narrow, slow in the bends, hardly at all in a pond
        fall = soft(np.maximum(-np.gradient(s.y, s.STEP), 0), 1.5 * k)
        s.fall = fall
        s.v = np.clip((.34 + 4.2 * np.sqrt(fall)) * np.clip(c['w'] / np.maximum(s.r, .8), .3, 1.35), .16, 2.1)
        s.v = np.exp(soft(np.log(s.v * (1 - s.wide) + .05 * s.wide), 2 * k))
        s.deep = (1 - ss(.02, .09, fall)) * .42 * np.abs(s.bend) + .55 - .16 * ss(.02, .08, fall)
        s.deep = np.minimum(soft(s.deep, 2 * k), .32 + .3 * s.r)

    def nr(s, x, z): return int(np.argmin(np.hypot(s.x - x, s.z - z)))

    def _level(s, c, l, G):
        """How high the water stands: a little under the lowest of its banks, never uphill; quicker down between two bends, over stones, than in them."""
        k = 1 / s.STEP
        nx, nz = -np.sin(s.a), np.cos(s.a)
        F = blur(G, 1.5 / l.step)
        low = np.min([l.at(F, s.x + nx * o * (s.r + 2.5), s.z + nz * o * (s.r + 2.5)) for o in (-1, 0, 1)], 0) - c.get('under', .75)
        for x, z, y in c.get('pin', ()):
            i = s.nr(x, z)
            low[i:] = np.minimum(low[i:], y)
        if 'top' in c:
            e = [s.nr(*q[:2]) for q in c['top']]
            low = np.minimum(low, soft(np.interp(np.arange(s.n), e, [q[2] for q in c['top']], left=99), 1))
        low = np.maximum(low, -.06)
        if 'pond' in c:
            i, j = s.pond
            level = c.get('level') or next((q[2] for q in c['pin']), float(low[i:j].min()))
            low[i:j], low[:i] = level, np.maximum(low[:i], level)
        y = np.minimum.accumulate(low)
        y = np.minimum.accumulate(np.minimum(soft(y, 9 * k), low + .25))
        if 'pond' in c:
            y[i:j] = level
            y[:i] = np.maximum(y[:i], level)
            e = np.arange(s.n)
            y = np.where(e >= j, np.minimum(y, level), y)
        # the falls gathered over the stones between the bends
        w = 1.9 * (1 - ss(.12, .55, np.abs(s.bend))) ** 1.5 + .22
        w = w * (1 + .5 * noise(s.t, s.t * 0, 7, c['seed'] + 3))
        w = np.maximum(w, .1)
        w = soft(w, 1.5 * k)
        w = w / soft(w, 11 * k)
        d = np.diff(y, prepend=y[0]) * w
        q = y[0] + np.cumsum(d)
        q = np.minimum(q, low + .3)
        # what it lost or won by that it gives back evenly
        g = q.copy()
        for i, j in s._pieces(c):
            if y[i] - y[j] > .01 and g[i] - g[j] > .01: q[i:j + 1] = y[i] + (g[i:j + 1] - g[i]) * (y[j] - y[i]) / (g[j] - g[i])
            else: q[i:j + 1] = y[i:j + 1]
        end = s.sea
        if c.get('still'):
            s.y = np.full(s.n, level)
            return
        i = max(0, end - int(14 * k))
        e = np.clip((np.arange(s.n) - i) / max(1, end - i), 0, 1)
        q = q * (1 - e) - .06 * e                                           # it meets the sea at the sea's height
        s.y = np.minimum.accumulate(soft(np.minimum.accumulate(q), 1 * k))
        if 'pond' in c:
            i, j = s.pond
            s.y[i:j] = level
            s.y[j:] = np.minimum(s.y[j:], level)

    def _pieces(s, c):
        e = sorted({0, s.sea, *(s.nr(*q[:2]) for q in c.get('pin', ()))})
        return list(zip(e, e[1:]))

    def points(s, every=3.):
        """As the game has it."""
        i = np.unique(np.r_[np.arange(0, s.n, int(every / s.STEP)), s.n - 1])
        # closer together where its breadth changes much
        far = np.interp(np.arange(s.n), i, s.r[i])
        more = [k for k in range(0, s.n, 4) if abs(far[k] - s.r[k]) > .35]
        i = np.unique(np.r_[i, more]).astype(int)
        return [[round(float(q), 2) for q in (s.x[k], s.z[k], s.y[k], s.r[k], s.v[k])] for k in i]


# ---------------------------------------------------------------- its bed and its banks

def ease(t): return t * t * (3 - 2 * t)


def lay(l, w, c, say=print):
    """One river: the old bed filled, the new one dug, the ground painted, and all that stood there put where it now belongs. Gives how much of the island it changed (0 to 1)."""
    x, z = l.grid()
    old, oldC = l.H.copy(), l.C.copy()
    n, W = c['seed'], np.zeros(old.shape)
    reach = c.get('reach', 30.)
    X = [p[0] for p in c['pts']] + [p[0] for L, _ in c.get('gone', ()) for p in L]
    Z = [p[1] for p in c['pts']] + [p[1] for L, _ in c.get('gone', ()) for p in L]
    i0, i1 = max(0, int((min(X) - reach - 6 - l.x0) / l.step)), int((max(X) + reach + 6 - l.x0) / l.step)
    j0, j1 = max(0, int((min(Z) - reach - 6 - l.z0) / l.step)), int((max(Z) + reach + 6 - l.z0) / l.step)
    a = slice(j0, j1), slice(i0, i1)
    x, z, H0 = x[a], z[a], old[a]
    # 1. the old bed is gone: the ground from its rims stretched over it, with the unevenness of any meadow
    G, hole = H0.copy(), np.zeros(H0.shape, bool)
    for L, r in c.get('gone', ()):
        D = to_line(x, z, along(L, .5) if len(L) > 1 else L, r + 6)[0]
        hole |= D < r + noise(x, z, 11, n + 11) * 1.5
    if hole.any():
        G = fill(H0, hole)
        inner = np.minimum(far_from(~hole, 8 / l.step) * l.step, 8)
        G += ss(0, 7, inner) * (fbm(x, z, 19, n + 12) * .34 + noise(x, z, 5, n + 13) * .08)
    whole = old.copy(); whole[a] = G
    # 2. the river
    s = Course(c, l, whole)
    def part(i, j):
        """The ground as this piece of the river alone would have it, the metres from its edge, its nearest point and the like."""
        D, K = to_line(x, z, np.stack([s.x, s.z], 1)[i:j], reach + 11)
        K = K + i
        far = np.where(np.isfinite(D), D, 99.)
        side = np.sign((x - s.x[K]) * -np.sin(s.a[K]) + (z - s.z[K]) * np.cos(s.a[K]))        # 1: on its right hand (x east, z south, he looks down it)
        steep = np.gradient(s.r, s.STEP)
        out = (far - s.r[K]) / np.sqrt(1 + np.minimum(np.abs(steep[K]), 1.2) ** 2)          # metres from the water's edge
        out += noise(x, z, 6, n + 21) * (.11 * np.minimum(s.r[K], 2) + 1.0 * s.wide[K]) + noise(x, z, 2.6, n + 22) * .06 * np.minimum(s.r[K], 2)
        y, bend = s.y[K], s.bend[K] * side                                                 # bend: 1 inside a tight one, -1 outside it
        inside = np.clip(bend, 0, 1)
        outside = np.clip(-bend, 0, 1)
        # its bed: a pond's falls away from a shallow edge, a river's lies deepest under the outer bank
        most = s.deep[K] * (1 - s.wide[K]) + c.get('deep', DEEP) * (1 + .1 * noise(x, z, 3.1, 733)) * s.wide[K]
        fall = (.5 + .5 * outside - .22 * inside) * (1 - s.wide[K]) + SLOPE * s.wide[K]
        thin = 1 - ss(.8, 1.5, s.r[K])
        fall, most = fall * (1 + 1.3 * thin), most + .14 * thin      # a narrow one is steep-sided, or the land's metre would leave it dry
        bed = y - np.minimum(np.maximum(0, -out - SHELF * s.wide[K]) * fall + .05, most)
        # its banks: a lip, then a slope the broader the higher it goes, steeper outside a bend, up to the meadow
        up = np.maximum(G - y, 0)
        broad = np.clip(up * c.get('bank', 2.6) * (1 + .35 * noise(x, z, 24, n + 23) + .55 * inside - .42 * outside), 4., reach - 6)
        t = np.clip(out / broad, 0, 1)
        lip = .10 + .16 * ss(0, 1.2, out) + .10 * outside * ss(0, .7, out)
        meadow = np.maximum(G, y + .34 * (1 - ss(5, 14, out)) - 9 * ss(5, 14, out) - 9 * ss(.25, -.1, G))         # no bank lies lower than the water, but by the sea
        bank = y + lip + (meadow - y - lip) * ease(t) ** (.85 + .5 * inside)
        N = np.where(out < 0, np.minimum(bed, bank), np.where(out < .5, y + .02 + (bank - y - .02) * ss(0, .5, out), bank))
        return [np.where(far < 90, N, np.where(out < 0, y, 1e3)), out, K, inside]
    # where a beck runs into a pond each has its own valley, and the ground is the lower of the two
    F = part(s.pond[0], s.n)
    if s.pond[0]:
        # the beck lies in the pond's own slope too, not on it
        b, k = slice(0, s.pond[0]), int(1 / s.STEP)
        i, j = (s.x[b] - x[0, 0]) / l.step, (s.z[b] - z[0, 0]) / l.step
        s.y[b] = np.maximum(np.minimum.accumulate(soft(np.minimum(s.y[b], bil(np.where(F[0] > 900, G, F[0]), i, j) - .32), 1.5 * k)), s.y[s.pond[0]])
        s.y[b] = np.minimum(s.y[b], s.y[s.pond[0]] + .3 * (s.pond[0] - np.arange(s.pond[0])) * s.STEP)
        s.run(c)
        Q = part(0, s.pond[0])
        m = Q[1] < F[1]
        F = [np.minimum(F[0], Q[0])] + [np.where(m, q, f) for q, f in zip(Q[1:], F[1:])]
    N, out, K, inside = F
    N = np.where(N > 900, G, N)
    y = s.y[K]
    # at its mouth it goes out into the sea: from there on the sea's own bed is left as it is, but for the channel
    N = N + (np.minimum(N, G) - N) * ss(s.sea - 12 / s.STEP, s.sea, K)
    H = N + (G - N) * ss(s.sea, s.sea + 9 / s.STEP, K)
    # nobody's house is dug under
    for q in w.home['roofs']:
        if x[0, 0] < q[0] < x[0, -1] and z[0, 0] < q[1] < z[-1, 0]:
            d = np.hypot(np.maximum(0, np.abs(x - q[0]) - q[2] / 2), np.maximum(0, np.abs(z - q[1]) - q[3] / 2))
            H = H0 + (H - H0) * ss(.8, 3.2, d)
    l.H[a] = H
    moved = np.abs(H - H0) > .02
    k = np.clip(blur(moved.astype(float), 2) * 2, 0, 1) * (spread(moved, 3) if moved.any() else 0)
    W[a] = np.maximum(k, blur(hole * 1., 1)) if hole.any() else k
    C = coast(l.H, l.step)
    near = np.zeros(old.shape); near[a] = ss(.02, .6, blur(moved.astype(float), 5))
    l.C = oldC + (C - oldC) * near
    put = things(l, w, c, s, a, dict(x=x, z=z, out=out, y=y, K=K, inside=inside, H0=H0, G=G, k=k, moved=moved))
    paint(l, w, c, s, W, put, dict(n=n))
    # 3. what it is to the game
    land = w.home['lands'][l.i]
    q = {'k': 'river', 'w': c['w'], 'pts': s.points()}
    k = c.get('as_')
    if k is None: k = next((i for i, o in enumerate(land['water']) if o['k'] == 'river'), None)
    if c.get('still'): pass
    elif k is None: land['water'].append(q)
    else: land['water'][k] = q
    if 'drop' in c: del land['water'][c['drop']]
    if 'pond' in c:
        i, j = s.nr(*c['pond'][0]), s.nr(*c['pond'][1])
        m = (out < 0) & (K >= i) & (K <= j)
        cx, cz = float(x[m].mean()), float(z[m].mean())
        A = np.arctan2(z[m] - cz, x[m] - cx)
        R = np.hypot(x[m] - cx, z[m] - cz)
        rs = [float(R[np.abs((A - b * np.pi / 24 + np.pi) % (2 * np.pi) - np.pi) < .16].max(initial=0)) + l.step * .5 for b in range(48)]
        o = {'k': 'lake', 'x': round(cx, 2), 'z': round(cz, 2), 'r': round(float(np.mean(rs)), 2), 'y': round(float(s.y[(i + j) // 2]), 2), 'rs': [round(q, 2) for q in rs], 'in': 1}
        if c.get('still'): del o['in']
        b = next((b for b, q in enumerate(land['water']) if q['k'] == 'lake' and np.hypot(q['x'] - cx, q['z'] - cz) < 14), None)
        if b is None: land['water'].append(o)
        else: land['water'][b] = o
        say('   its pond at %.0f, %.0f: %.0f m2, %.1f m deep' % (cx, cz, m.sum() * l.step ** 2, (y - H)[m].max()))
    say('a river on island %d: %.0f m long, from %.1f down to the sea, %.1f to %.1f m broad, %.2f to %.2f m a second; %.0f m2 of ground moved, up to %.1f up and %.1f down' % (
        l.i, s.t[s.sea], s.y[0], 2 * s.r[:s.sea].min(), 2 * s.r[:s.sea].max(), s.v[:s.sea].min(), s.v[:s.sea].max(), moved.sum() * l.step ** 2, (H - H0).max(), (H0 - H).max()))
    return W, s


def spread(m, n=1):
    for _ in range(n):
        s = m.copy()
        s[1:] |= m[:-1]; s[:-1] |= m[1:]; s[:, 1:] |= m[:, :-1]; s[:, :-1] |= m[:, 1:]
        m = s
    return m


# ---------------------------------------------------------------- what stands there

TREES = ('pine_', 'birch_', 'oak_', 'elm_', 'spruce_', 'oldPine_')
DRY = {'rock': 0, 'reeds': -1, 'lily': -1}
# what more grows along it once the bare slopes are gone, for each hundred metres: the kind, how many, and where it likes to be (metres from the water)
MORE = [('birch_', 5, (2.2, 9)), ('bush_', 6, (1.4, 8)), ('fern', 16, (1.2, 9)), ('tallGrass', 14, (.7, 7)), ('flower_', 10, (1., 12)), ('reeds', 6, (-.7, .1)), ('rock_', 16, (-1.6, 1.2)), ('boulder', 2.4, (-1.4, 2.4))]


def things(l, w, c, s, a, g):
    """Trees come out of the water and up or down with their ground; reeds go to the shallows of slow water, lilies to the pond, stones to where it is quick; the shelves of rock that hid the old walls go where there is no wall left."""
    rng = np.random.default_rng(c['seed'])
    low = lambda p, r: min(f(H, p[0] + u * r, p[1] + v * r) for u in (-1, 0, 1) for v in (-1, 0, 1))      # so that no side of it hangs
    x, z, out, y, K, H, H0 = g['x'], g['z'], g['out'], g['y'], g['K'], l.H[a], g['H0']
    cs = x[0, 1] - x[0, 0]
    f = lambda F, X, Z: float(bil(F, (X - x[0, 0]) / cs, (Z - z[0, 0]) / cs))
    gz, gx = np.gradient(blur(H, 1), l.step)
    flat = 1 / np.sqrt(1 + gx ** 2 + gz ** 2)
    here = lambda X, Z: (bil(g['k'], (X - x[0, 0]) / cs, (Z - z[0, 0]) / cs) > .03) & (X > x[0, 0]) & (X < x[0, -1]) & (Z > z[0, 0]) & (Z < z[-1, 0])
    L = w.inside(here)
    S = Spread(rng, x, z)
    for q in w.home['solids']:                                              # nothing is put into what stands there
        if x[0, 0] < q[0] < x[0, -1] and z[0, 0] < q[1] < z[-1, 0]: S.take(q[0], q[1], q[2] + .5)
    for keep in c.get('clear', ()): S.take(*keep)
    slow = (s.v[K] < .75) & (K <= s.sea)
    wide = s.wide[K] > .5
    river = ((K > 4) & (K < s.sea)) | bool(c.get('still'))
    told, put = {}, []
    tell = lambda k: told.__setitem__(k, told.get(k, 0) + 1)
    def hide(n, i):
        w.rows[n][i][15] = 1.
        if (n, i) in w.grow: w.home['grow'].remove(w.grow.pop((n, i)))
        if (n, i) in w.solid: w.home['solids'].remove(w.solid.pop((n, i)))
    def spot(like, r, at=None, near=None):
        """A place for it: as near `at` as it goes, or anywhere it likes."""
        m = like & ~S.taken
        if at is not None: m &= np.hypot(x - at[0], z - at[1]) < (near or 26)
        P = np.argwhere(m)
        if not len(P): return None
        if at is not None: P = P[np.argsort(np.hypot(x[0, P[:, 1]] - at[0], z[P[:, 0], 0] - at[1]) + rng.uniform(0, 2.5, len(P)))[:1]]
        j, i = P[rng.integers(len(P))]
        X, Z = float(x[j, i] + rng.uniform(-.4, .4) * cs), float(z[j, i] + rng.uniform(-.4, .4) * cs)
        S.take(X, Z, r)
        return X, Z
    boards = np.zeros(out.shape, bool)
    for q in c.get('stays', ()): boards |= (x > q[0] - 1.5) & (x < q[1] + 1.5) & (z > q[2] - 1.5) & (z < q[3] + 1.5)
    for q in c.get('berth', ()): S.take(*q, 2.1)          # a boat lies there: no lilies through her
    reedy = river & slow & (y - H > .05) & (y - H < .42) & (out > -1.1) & (out < .2)
    shelves = [q for q in w.home['solids'] if len(q) < 6 and here(np.array([q[0]]), np.array([q[1]]))[0] and not any(o[0] < q[0] < o[1] and o[2] < q[1] < o[3] for o in c.get('stays', ()))]      # what stops a man at a shelf of rock bears no name: it goes where its shelf goes
    for n, i in L:
        r = w.rows[n][i]
        X, Y, Z = r[9:12]
        if r[15] > .5 or (n, i) in c.get('_keep', ()): continue
        o, dh = f(out, X, Z), f(H, X, Z) - f(H0, X, Z)
        tree = n.startswith(TREES)
        if n.startswith(('bPier', 'bFloor', 'bRail', 'hPost', 'cairn', 'varde', 'caveMouth')): continue
        if n.startswith('cliff_'):
            own = [q for q in shelves if np.hypot(q[0] - X, q[1] - Z) < 3.2]
            shelves = [q for q in shelves if not any(q is o for o in own)]
            if f(flat, X, Z) > .74:
                hide(n, i); tell('rock shelves gone')
                w.home['solids'] = [q for q in w.home['solids'] if not any(q is o for o in own)]
            else:
                w.move(n, i, X, Y + dh, Z)
                for q in own: q[3] = round(q[3] + dh, 3)
            continue
        if n.startswith('reeds'):
            p = spot(reedy, .9, (X, Z), 40)
            if p: w.move(n, i, p[0], f(H, *p), p[1], float(rng.uniform(0, 6))); tell('reeds in the shallows')
            else: hide(n, i)
            continue
        if n.startswith('lily'):
            p = spot(wide & (y - H > .4) & (out > -6.5) & (out < 0) & ~boards, 1.3)
            if p: w.move(n, i, p[0], f(y, *p) + .01, p[1], float(rng.uniform(0, 6))); tell('lilies on the pond')
            else: hide(n, i)
            continue
        if n.startswith('kelp'):
            p = spot((H > .1) & (H < .5) & (l.C[a] > 0) & (l.C[a] < 5), 2.)
            if p and rng.random() < .4: w.move(n, i, p[0], low(p, 1.2), p[1], float(rng.uniform(0, 6))); tell('weed on the shore')
            else: hide(n, i)
            continue
        if n.startswith(('rock', 'boulder', 'rockFormation', 'driftwood')) and not n.startswith('rockF') and o < 6 and abs(dh) > 1.5:
            p = spot(river & ~wide & (out > -1.5) & (out < 1.1), .8, (X, Z), 34)          # what lay along the old bed lies along the new one
            if p:
                w.move(n, i, p[0], f(H, *p) + (Y - f(H0, X, Z)) * .5 - .04, p[1], float(rng.uniform(0, 6))); tell('stones along it')
                put.append((n, *p, 1.))
                continue
        clear = 2.4 if tree else 1.5 if n.startswith(('bush', 'berry', 'rockF', 'boulder', 'fallen', 'drying')) else .55
        if o < clear:
            p = spot((out > clear + .3) & (out < clear + 9) & (flat > (.86 if tree else .8)), 1.9 if tree else .8, (X, Z))
            if p is None: hide(n, i); tell('no room'); continue
            w.move(n, i, p[0], f(H, *p) + (np.clip(Y - f(H0, X, Z), -.4, .1)), p[1]); tell('trees out of the water' if tree else 'herbs and bushes out of the water')
            put.append((n, *p, 1.))
            continue
        w.move(n, i, X, Y + dh, Z)
        put.append((n, X, Z, 1.))
    if shelves: print('   left of the rock shelves: %d' % len(shelves), [(round(q[0]), round(q[1])) for q in shelves[:8]])
    if l.i or not hasattr(w, 'water'): w.home['solids'] = [q for q in w.home['solids'] if not any(q is o for o in shelves)]
    else:
        for q in shelves: q[3] = round(q[3] + f(H, q[0], q[1]) - f(H0, q[0], q[1]), 3)
    # more of it
    if hasattr(w, 'water'):                                                 # reeds grow and lilies lie in every water: where it has none yet, they are home's
        have = World()
        for n in ('reeds_1', 'reeds_2', 'reeds_3', 'lilyPads_1', 'lilyPads_2'):
            if n not in w.rows: w.rows[n] = []
            many = 5 if n[0] == 'r' else 3 if s.wide.any() else 0
            for _ in range(many):
                p = spot(reedy if n[0] == 'r' else wide & (y - H > .4) & (out > -6.5) & ~boards, .9)
                if p is None: break
                w.rows[n].append(have.rows[n][0].copy())
                w.move(n, len(w.rows[n]) - 1, p[0], f(H, *p) if n[0] == 'r' else f(y, *p) + .01, p[1], float(rng.uniform(0, 6)), float(rng.uniform(.9, 1.1)))
                tell(n)
    long = s.t[s.sea] / 100 + .7 * bool(c.get('still'))
    own = w.home.get('yards') if hasattr(w, 'water') else None              # what was laid by rule about the houses (yards.py) is not copied: a change there moved the pond's flowers
    for word, many, (lo, hi) in c.get('more', MORE):
        K0 = [n for n in w.rows if n.startswith(word) and not n.endswith('_bare') and not n.startswith('rockF')]
        have = [(n, i) for n in K0 for i, r in enumerate(w.rows[n]) if r[15] < .5 and not (own and own.get(n, 0) <= i < w.home['things'].get(n, (0, 0))[1]) and (n, i) not in w.after and l.x0 < r[9] < l.x0 + l.q['W'] * l.step and l.z0 < r[11] < l.z0 + l.q['H'] * l.step]
        if not have: continue
        like = river & (out > lo) & (out < hi) & (flat > .84) & g['moved']
        if word == 'reeds': like = reedy
        if word in ('rock_', 'boulder'): like = river & ~wide & (out > lo) & (out < hi) & (rng.random(x.shape) < .15 + .85 * ss(.012, .06, s.fall)[K])
        for _ in range(int(round(many * long * c.get('lush', 1.)))):
            p = spot(like, {'birch_': 2.4, 'bush_': 1.3, 'boulder': 1.6, 'rock_': .55, 'reeds': .7}.get(word, .7))
            if p is None: break
            n, i = have[rng.integers(len(have))]
            r0 = w.rows[n][i]
            off = float(np.clip(r0[10] - l.at(l.H, r0[9], r0[11]), -.35, .05))
            j = w.twin(n, i, l.i)
            size = float(rng.uniform(.8, 1.2))
            w.move(n, j, p[0], (low(p, .5) if word == 'bush_' else f(H, *p)) + off - (.08 if word in ('rock_', 'boulder') else 0), p[1], float(rng.uniform(0, 6.28)), size)
            put.append((n, *p, size))
            tell('more: ' + word)
    print('  ', told)
    return put


# ---------------------------------------------------------------- how the ground looks

def paint(l, w, c, s, W, put, g):
    n = c['seed']
    line = np.stack([s.x, s.z], 1)
    def by(x, z):
        """The part of a picture that lies there, and of each of its points how far it is from the water's edge."""
        lo, hi = line.min(0) - 45, line.max(0) + 45
        i, j = np.nonzero((x[0] > lo[0]) & (x[0] < hi[0]))[0], np.nonzero((z[:, 0] > lo[1]) & (z[:, 0] < hi[1]))[0]
        b = slice(j[0], j[-1] + 1), slice(i[0], i[-1] + 1)
        return b, x[b], z[b]
    x, z = l.grid_s()
    b, x, z = by(x, z)
    D, K = to_line(x, z, line[::2], 42)
    K = K * 2
    D = np.where(np.isfinite(D), D, 99.)
    side = np.sign((x - s.x[K]) * -np.sin(s.a[K]) + (z - s.z[K]) * np.cos(s.a[K]))
    out = D - s.r[K]
    bar = np.clip(s.bend[K] * side, 0, 1) * (1 - s.wide[K])
    h, water = l.at(l.H, x, z), s.y[K]
    up = h - water
    e = noise(x, z, 1.7, n + 41) * .06 + noise(x, z, 5, n + 42) * .10
    k = ss(.08, .6, l.at(W, x, z))
    S = l.S[b].astype(float)
    path = np.zeros(x.shape)
    for q in c.get('path', ()): path = np.maximum(path, ss(0, 1.5, np.minimum(np.minimum(x - q[0], q[1] - x), np.minimum(z - q[2], q[3] - z)) + 1.5))
    still = s.wide[K]
    wet = ss(.13, -.02, up + e) * ss(1.6, .8, out)
    gravel = np.maximum(wet * (1 - still), ss(.55, .25, up + e) * bar * ss(1.9, .6, out / s.r[K])) * (K < s.sea)
    mud = wet * still * (K <= s.sea)
    foot = ss(1.1, .2, out + noise(x, z, 2.3, n + 43) * .6) * ss(.0, .3, noise(x, z, 6, n + 44)) * .55 * (1 - gravel) * (1 - mud) * (K <= s.sea)      # bare earth here and there at the edge
    moss = 255 * np.clip(.34 + .5 * noise(x, z, 24, 304) + .3 * noise(x, z, 9, 305) + .25 * ss(6, 1, out), 0, 1)
    was = S[..., 0] * path, S[..., 1] * path * c.get('road', 0)          # a road of gravel keeps it; what lay round an old shore does not stay
    for ch, v in enumerate((np.maximum(240 * mud, 235 * foot), 240 * gravel, 0 * h, moss * (1 - np.maximum(gravel, mud)))): S[..., ch] = S[..., ch] * (1 - k) + v * k
    for ch in (0, 1): S[..., ch] = np.maximum(S[..., ch], was[ch] * (1 - wet))
    l.S[b] = np.clip(np.round(S), 0, 255).astype(np.uint8)
    if getattr(l, 'T', None) is not None:                                    # no cobbles or snow in the water
        T = l.T[b].astype(float)
        T *= (1 - np.maximum(wet, 0) * k)[..., None]
        l.T[b] = np.clip(np.round(T), 0, 255).astype(np.uint8)
    # the shade: the old walls' is gone
    x, z = l.grid_a()
    b, x, z = by(x, z)
    k = ss(.08, .6, l.at(W, x, z))
    N = np.zeros(x.shape + (3,))
    m = int(40 / l.step)
    i0, i1 = max(0, int((x[0, 0] - l.x0) / l.step) - m), int((x[0, -1] - l.x0) / l.step) + m
    j0, j1 = max(0, int((z[0, 0] - l.z0) / l.step) - m), int((z[-1, 0] - l.z0) / l.step) + m
    shut = np.zeros(l.H.shape)
    shut[j0:j1, i0:i1] = sky_shut(blur(l.H[j0:j1, i0:i1], 1), l.step)
    N[..., 0] = 255 * np.clip(l.at(shut, x, z) * 1.15 - .08, 0, .72)
    for name, X, Z, size in put: mark(N, x, z, name, X, Z, size)
    A = l.A[b].astype(float)
    A[..., :3] = A[..., :3] * (1 - k[..., None]) + N * k[..., None]
    c0 = x[0, 1] - x[0, 0]
    for name in ('looseStone', 'branch'):                                    # as tidy.shown has it: no grass over what is picked up
        for r in w.rows.get(name, ()):
            if r[15] < .5 and x[0, 0] < r[9] < x[0, -1] and z[0, 0] < r[11] < z[-1, 0]: dab(A[..., 1], x, z, r[9], r[11], [0, .3 + .3 * c0, .6 + .3 * c0, .8 + .6 * c0], (255, 235, 120, 0))
    l.A[b] = np.clip(np.round(A), 0, 255).astype(np.uint8)


# ---------------------------------------------------------------- home water

BRIDGE = (613.75, 627.75, 128.75, 130.75)     # Torstensdal's footbridge: x from, to, z from, to


def bridge(l, w, y):
    """The footbridge over the pond's outlet, from bank to bank: it stood thirty centimetres over the old water and does over the new."""
    x0, x1, z0, z1 = BRIDGE
    s = next(q for q in w.home['slabs'] if abs(q['x0'] - x0) < .1 and abs(q['z0'] - z0) < .1)
    d = round(y + .30 - s['y'], 3)
    s['y'] = round(s['y'] + d, 3)
    for n in ('bPier_1', 'hPost_1'):
        for i, r in enumerate(w.rows[n]):
            if x0 - .5 < r[9] < x1 + .5 and z0 - .5 < r[11] < z1 + .5: w.move(n, i, r[9], r[10] + d, r[11])
    for q in w.home['solids']:                                              # its posts stop a man
        if len(q) < 6 and x0 - .5 < q[0] < x1 + .5 and z0 - .5 < q[1] < z1 + .5:
            q[3] = round(q[3] + d, 3)
            if q[4] > -90: q[4] = round(q[4] + d, 3)
    return s['y']


def home(info, w, tidied):
    """Called by make.py when every island is tidied: [(land, what of it changed)], and gives the same again."""
    out = []
    for l, m in tidied:
        for c in HOME:
            if c['isle'] != l.i: continue
            W, s = lay(l, w, c)
            m = {'W': np.maximum(m['W'], W)}
            if 'path' in c: torstensdal(l, w, s)
        out.append((l, m))
    w.home['rivers'] = 2
    return out


def trodden(l, w, a, b, wide, seed, first=()):
    """A path from a to b over ground that is made already, round its waters; only painted. first: points it comes by before a."""
    was, x, z = l.H, *l.grid()
    l.H = l.H.copy()
    for q in w.home['lands'][l.i]['water']:
        if q['k'] == 'lake': l.H[(np.hypot(x - q['x'], z - q['z']) < q['r'] * 1.4) & (was < q['y'] + .05)] = -9
        else:
            for p in q['pts']: l.H[np.hypot(x - p[0], z - p[1]) < p[3] + 1.2] = -9
    P = tidy.route(l, w, a, b)
    l.H = was
    tread(l, np.concatenate([along(np.array([*first, a], float), .5)[:, :2], np.asarray(P)[:, :2]]) if len(first) else P, wide, seed)


def tread(l, P, wide, seed):
    x, z = l.grid_s()
    D, _ = to_line(x, z, P, 5)
    e = noise(x, z, 2.7, seed) * .4 + noise(x, z, 8, seed + 1) * .35
    k = 1 - ss(.55, 1.45, np.minimum(D, 99) + e - wide + .3)
    l.S[..., 0] = np.maximum(l.S[..., 0], np.round(215 * k)).astype(np.uint8)
    l.S[..., 3] = np.round(l.S[..., 3] * np.clip((np.minimum(D, 99) - .4) / 1.2, 0, 1)).astype(np.uint8)


def torstensdal(l, w, s):
    deck = bridge(l, w, s.y[s.nr(620.8, 130)])
    x, z = l.grid()
    x0, x1, z0, z1 = BRIDGE
    # its ends lie on the banks, not in them and not over them
    for X, way in ((x0, -1), (x1, 1)):
        d = np.hypot(np.maximum(0, np.abs(z - (z0 + z1) / 2) - 1.2), np.maximum(0, (X - way * 1.2 - x) * way) + np.maximum(0, (x - X - way * .6) * way))
        k = 1 - ss(0, 4.5, d)
        l.H = l.H + (np.minimum(l.H, deck - .03) - l.H) * k
        k = (1 - ss(0, 2.5, d)) * (l.H > s.y[s.nr(620.8, 130)] + .02)
        l.H = l.H + (deck - .05 - l.H) * k
    # no grass up through its boards, and a path on from its far end: it leads to Dagnysnes (mine: a bridge to nowhere is no bridge)
    x, z = l.grid_a()
    d = np.hypot(np.maximum(0, np.maximum(x0 - .3 - x, x - x1 - .3)), np.maximum(0, np.maximum(z0 - .1 - z, z - z1 - .1)))
    l.A[..., 1] = np.maximum(l.A[..., 1], np.round(255 * ss(.7, .2, d)).astype(np.uint8))
    trodden(l, w, (x0 - 2, z1 + .8), (546.6, 131.5), .3, 4131, [(x0 + .4, (z0 + z1) / 2), (x0 - .8, z1 - .4)])
    tread(l, along(np.array([(x1 - .4, (z0 + z1) / 2), (x1 + .9, z1 + .3), (x1 + 2.6, z1 + 1.7)], float), .5)[:, :2], .3, 4133)          # and up to its near end
    # it was laid as a jetty with a great boat at it, far from the sea: a rowing boat lies on the pond beside it, and who fishes stands on it and looks out over the pond
    v = next(q for q in w.home['v_places'] if q['name'] == 'Torstensdal')
    old = v['jetty']['boats'][0]
    boat = dict(x=621.3, z=127.5, yaw=round(np.pi / 2 + .06, 3), big=False, l=1.)
    v['jetty'].update(root=[627.6, 129.75], boats=[[boat['x'], boat['z'], boat['yaw'], 'small']])
    v['pier'] = dict(x=624.6, z=129., dx=0., dz=-1.)
    b = w.home['v_boats']
    k = min(range(len(b)), key=lambda i: np.hypot(b[i]['x'] - old[0], b[i]['z'] - old[1]))
    b[k] = boat
    print('   the footbridge at %.2f over water at %.2f; the ground at its ends %.2f and %.2f' % (deck, s.y[s.nr(620.8, 130)], float(l.at(l.H, x0 - .3, 129.75)), float(l.at(l.H, x1 + .3, 129.75))))


def far(water, info, l, W):
    """The coarse map of a water, where its land has changed."""
    q = info['far']
    with gzip.open(os.path.join(TO, water, 'far.bin.gz')) as f: F = np.frombuffer(f.read(), np.float32).reshape(q['h'], q['w'], 2).copy()
    x, z = np.meshgrid(q['x0'] + np.arange(q['w']) * q['s'], q['z0'] + np.arange(q['h']) * q['s'])
    i = (x > l.x0 + 6) & (x < l.x0 + (l.q['W'] - 1) * l.step - 6) & (z > l.z0 + 6) & (z < l.z0 + (l.q['H'] - 1) * l.step - 6)
    i &= bil(W, (x - l.x0) / l.step, (z - l.z0) / l.step) > .02
    F[i] = np.stack([l.at(blur(l.H, 1), x[i], z[i]), l.at(l.C, x[i], z[i])], -1)
    write(f'{water}/far.bin', F.tobytes())


def there(water, courses):
    """The rivers of a water that is laid already: water.sh calls this when its own script has written it."""
    with gzip.open(os.path.join(TO, water, 'info.json.gz')) as f: info = json.loads(f.read())
    w = LaidWorld(water)
    if w.home.get('rivers') == 2: raise SystemExit(f'the rivers of {water} are laid already: lay it anew first (water.sh)')
    sq = json.load(open(os.path.join(TO, water, 'squares.json')))
    for i in sorted({c['isle'] for c in courses}):
        l = Laid(water, info, i)
        W = np.zeros(l.H.shape)
        for c in courses:
            if c['isle'] != i: continue
            k, course = lay(l, w, c)
            W = np.maximum(W, k)
            if 'then' in c:                                                 # what its water makes its own there: a bridge (home_big.py)
                was = l.H.copy()
                c['then'](l, w, course)
                W = np.maximum(W, np.clip(blur((np.abs(l.H - was) > .02).astype(float), 2) * 2, 0, 1))
        l.save()
        far(water, info, l, W)
        k = next(k for k, q in enumerate(sq) if q[0] == i)
        sq = sq[:k] + l.squares() + [q for q in sq[k:] if q[0] != i]
    json.dump(sq, open(os.path.join(TO, water, 'squares.json'), 'w'), separators=(',', ':'))
    w.home['rivers'] = 2
    w.save()


if __name__ == '__main__':
    todo = {'south': SOUTH}.get(sys.argv[1])
    if todo: there(sys.argv[1], todo)

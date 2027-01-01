"""The starter island out of a number, its steading and shore as they have always been, taken into a Water as its island 0 (docs/generated-home.md; Gordon, for Angus, GD, 2027-01-01).
    python tools/world/home.py 7 [C:/folder/seen from above] --only=start
What stays to the inch is start.CORE: the farm, the knoll, the pond and the shore before the farm, for the whole beginning is laid out on them. They are taken as they lie in the world that has always stood (game/data),
with all that stands on them, and so is the wreck with what lies round her: she goes to another place on the west shore, and is turned as the shore there runs.
Everything else is the number's: the coast, its bays and tongues of land, the rocks off it, a bog or none, a pond, a crag, which trees grow where, the way from the wreck to the farm, where the beasts live.
The island is about as large as it was and as flat (Robin, 2026-12-28: "too many hills ... It needs to be more flat"): the knoll is the one hill to look out from. From the wreck he sees no farm: a low back of land and a wood lie between."""
import gzip
import buildings, start
from water import *

EYE = (-195.5, 0.)                       # where the start screen looks on from, by the wreck on her old shore; she and it turn together
FARM = (-9., 17.)                        # the steading's middle (Beasts.YARD_AT)
MID = (-45., -12.)                       # round this the shore is drawn
BOX = (-226., -178., 134., 144.)         # no further out than this does any land lie: x0, z0, x1, z1
AREA = (58000., 74000.)                  # square metres of land (it has been 71,000)
AWAY = (168., 232.)                      # from the wreck to the farm as the crow flies (it has been 195)
IN = [[(-88, -26), (-72, -4), (-54, 13), (-34, 27), (-14, 33), (-2, 34)], [(-92, 15), (-72, 19), (-52, 22), (-34, 27), (-14, 33), (-2, 34)], [(-76, 52), (-60, 43), (-46, 34), (-30, 31), (-14, 33), (-2, 34)]]      # how the way comes in to the farm: over the knoll's foot, from the west, along the bay
OUT = [(-30, -76), (8, -66), (66, -44), (74, -18), (60, 34), (46, 30), (-66, 42), (-88, -40)]      # where one goes out from the farm's ground to the rest of the island

_P, _B, _O = (tuple(f'{k}_{i}' for i in (1, 2, 3)) for k in ('pine', 'birch', 'oak'))
_G = lambda n, *k: tuple(f'{n}_{i}' for i in k)
_bush = [(_G('bush', 1, 2, 3), 'open', 1.2, 36), (_G('berryBush', 1, 2, 3), 'open', 1.3, 18)]
_low = _bush + [(_G('tallGrass', 1, 2, 3), 'open', .7, 42), (_G('wildHerbs', 1, 2, 3), 'open', .7, 25), (_G('flower', 0, 1, 2), 'open', .6, 44), (('branch',), 'tree', .6, 36)]
_heath = lambda n: [(_G('heather', 1, 2, 3), 'heath', .8, n), (_G('juniper', 1, 2, 3), 'heath', 1.3, n * .32)]
_fern = lambda n: [(_G('fern', 1, 2, 3), 'fern', .7, n)]
_stone = [(_G('rock', *range(1, 7)), 'stone', 1., 66), (_G('boulder', *range(1, 7)), 'stone', 1.6, 34), (('looseStone',), 'near', .6, 20), (_G('rockFormation', *range(1, 7)), 'big', 3., 10), (_G('cliff', 1, 2, 3), 'wall', 2.4, 60),
          (('driftwood',), 'beach', 1.6, 1.5), (('kelpHeap',), 'beach', 1.6, 1.3)]                     # no flint, elm or mushrooms here: they are chapter 1's (docs/generated-home.md)
_reed = [(_G('reeds', 1, 2, 3), 'reed', .9, 160)]
_trees = {'mixed': [(_P, 'needle', 2.8, 50), (_B, 'leaf', 2.1, 42), (_O, 'leaf', 3.1, 20)], 'pine': [(_P, 'tree', 2.8, 84), (_B, 'edge', 2.1, 20), (_O, 'leaf', 3.1, 6)],
          'birch': [(_B, 'tree', 2.1, 80), (_P, 'needle', 2.8, 20), (_O, 'leaf', 3.1, 8)], 'oak': [(_O, 'tree', 3.1, 42), (_B, 'leaf', 2.1, 32), (_P, 'needle', 2.8, 18)]}
_of = {'pine': [(_P, 'tree', 2.8, 190), (_B, 'edge', 2.1, 14)], 'birch': [(_B, 'tree', 2.1, 200), (_P, 'edge', 2.8, 10)], 'oak': [(_O, 'tree', 3.1, 92), (_B, 'edge', 2.1, 46)], 'mixed': [(_P, 'needle', 2.8, 110), (_B, 'leaf', 2.1, 80), (_O, 'leaf', 3.1, 36)]}
buildings.MIX.update({
    **{f'start_{k}': T + _low + _fern(210) + _heath(50 if k != 'oak' else 24) + _stone + _reed for k, T in _trees.items()},          # the open land, by which tree it has most of
    **{f'start_{k}wood': T + _fern(300) + [(('branch',), 'tree', .6, 40), (('fallenTree_1',), 'tree', 2.6, 3)] for k, T in _of.items()},
    'start_thicket': [(_P, 'tree', 2.4, 150), (_B, 'tree', 2.0, 150), (_G('bush', 1, 2, 3), 'tree', 1.1, 160)] + _fern(400),
    'start_bog': [(_G('tallGrass', 1, 2, 3), 'open', .7, 420), (_G('heather', 1, 2, 3), 'heath', .8, 190), (_B, 'edge', 2.1, 34), (_G('flower', 0, 1, 2), 'open', .6, 60)],
    'start_meadow': [(_G('flower', 0, 1, 2), 'open', .5, 330), (_G('tallGrass', 1, 2, 3), 'open', .6, 180), (_G('wildHerbs', 1, 2, 3), 'open', .7, 60), (_G('berryBush', 1, 2, 3), 'open', 1.3, 30)]})
KIN = {'mixed': ('pine', 'birch', 'oak', 'mixed'), 'pine': ('pine', 'pine', 'birch', 'mixed'), 'birch': ('birch', 'birch', 'pine', 'oak'), 'oak': ('oak', 'oak', 'birch', 'mixed')}          # which woods there are on land of a kind


def off(x, z):
    """Metres outside the ground that stays as it was, under nought within it (start.core)."""
    return np.min([(np.hypot((x - cx) / rx, (z - cz) / rz) - 1) * min(rx, rz) for cx, cz, rx, rz in start.CORE], 0)


def strip(P, w):
    """An outline round a line through the points P, so broad to each side at each of them: a bay, a tongue of land."""
    L = along(np.column_stack([np.array(P, float), w]), 3.)
    d = np.gradient(L[:, :2], axis=0)
    n = np.stack([d[:, 1], -d[:, 0]], 1) / np.maximum(1e-6, np.hypot(*d.T))[:, None] * L[:, 2:]
    return np.vstack([L[:, :2] + n, (L[:, :2] - n)[::-1]])


class Lie:
    """How the island lies in this world: its shore, with bays and tongues. Only lines, no land yet."""
    def __init__(s, R):
        s.R, two = R, R.uniform
        s.beach, s.kind = two(.8, 1.5), str(R.choice(('mixed', 'mixed', 'pine', 'birch', 'oak')))
        t = np.linspace(0, 2 * np.pi, 120, endpoint=False)
        e, w, n, so = two(150, 174), two(142, 178), two(112, 160), two(92, 150)
        r = 1 / np.hypot(np.cos(t) / np.where(np.cos(t) > 0, e, w), np.sin(t) / np.where(np.sin(t) > 0, so, n))
        r = r * (1 + sum(a * two(.3, 1.) * np.cos(k * t + two(0, 6.28)) for k, a in ((2, .17), (3, .17), (4, .1), (5, .07), (7, .04), (9, .02))))
        rr = np.arange(0, 240.)
        o = off(MID[0] + np.cos(t)[:, None] * rr, MID[1] + np.sin(t)[:, None] * rr)
        least = np.array([rr[q < 8].max() for q in o]) + 10            # the ground that stays keeps some land round it
        ax, az = (np.where(c > 0, b - m, m - a) - 6 for c, a, b, m in ((np.cos(t), BOX[0], BOX[2], MID[0]), (np.sin(t), BOX[1], BOX[3], MID[1])))
        far = (np.abs(np.cos(t) / ax) ** 2.5 + np.abs(np.sin(t) / az) ** 2.5) ** -.4 - 5 * (1 + np.cos(5 * t + two(0, 6.28)))          # no corners where it reaches furthest, and no straight coast
        # the bay before the farm: its head as it was, its mouth anywhere between south-west and south-east, broad or narrow
        a = two(-.4, .55)
        b = a + two(-.55, .55)
        P = [(-3., 40.), (-3., 62.)]
        for c, k in ((a, 42), (b, 50), (b, 70)): P.append((P[-1][0] + np.sin(c) * k, P[-1][1] + np.cos(c) * k))
        mid, wide = two(23, 40), two(26, 72)
        s.bay, s.bays, s.spits = np.array(P), [strip(P, [30, 29, mid, wide, wide * 1.4])], []
        taken = [(np.pi / 2, .85)]
        free = lambda c, w: all(abs((c - q + np.pi) % (2 * np.pi) - np.pi) > w + v for q, v in taken)
        for _ in range(int(R.choice((1, 2, 2, 3)))):                   # bays cut into it elsewhere
            for _ in range(30):
                c = two(0, 2 * np.pi)
                k = int(c / (2 * np.pi) * len(t)) % len(t)
                deep = min(two(30, 66), np.clip(r, least, far)[k] - least[k] - 10)
                if deep < 20 or not free(c, .33): continue
                u, v, q = np.array((np.cos(c), np.sin(c))), np.array((-np.sin(c), np.cos(c))), np.clip(r, least, far)[k]
                side = two(-24, 24)
                B = [MID + u * (q + 34) - v * side * .6, MID + u * (q - 2), MID + u * (q - deep * .6) + v * side * .4, MID + u * (q - deep) + v * side]
                if off(*B[-1]) < 18: continue
                s.bays.append(strip(B, [two(26, 44), two(15, 30), two(11, 20), two(6, 11)]))
                taken.append((c, .28))
                break
        for _ in range(int(R.choice((0, 1, 1, 2)))):                   # and tongues of land, low and bare, out into the sea
            for _ in range(30):
                c, long, bend = two(0, 2 * np.pi), two(42, 92), two(-46, 46)
                k = int(c / (2 * np.pi) * len(t)) % len(t)
                u, v, q = np.array((np.cos(c), np.sin(c))), np.array((-np.sin(c), np.cos(c))), np.clip(r, least, far)[k]
                T = [MID + u * (q - 24), MID + u * (q + 4), MID + u * (q + long * .55) + v * bend * .35, MID + u * (q + long) + v * bend]
                if not free(c, .16) or not (BOX[0] < T[-1][0] < BOX[2] and BOX[1] < T[-1][1] < BOX[3]): continue
                s.spits.append(strip(T, [22, 15, two(9, 13), two(4.5, 7)]))
                s.tip = T[-1]
                taken.append((c, .25))
                break
        want = two(*AREA)
        x, z = np.meshgrid(np.arange(BOX[0] - 9, BOX[2] + 9, 3.), np.arange(BOX[1] - 9, BOX[3] + 9, 3.))
        for _ in range(8):
            q = np.maximum(s.held(r, far), least)
            s.P = np.stack([MID[0] + np.cos(t) * q, MID[1] + np.sin(t) * q], 1)
            have = s.land(x, z).sum() * 9.
            r = r * (want / have) ** .5

    def held(s, r, far, soft=9.):
        """No further out than far, and a shore that comes near to that bends before it and does not run along it."""
        return far - soft * np.log1p(np.exp(np.clip((far - r) / soft, -30, 30)))

    def land(s, x, z):
        m = within(x, z, ring(s.P, 2.))
        for q in s.spits: m |= within(x, z, q)
        for q in s.bays: m &= ~within(x, z, q)
        return m


class Old:
    """The starter island as it has always stood: its land (game/data/land0) and all that is on it."""
    def __init__(s, w):
        R = lambda n: gzip.open(os.path.join(TO, n + '.gz')).read()
        s.h, s.info = w.stock.home, w.stock.info
        q = s.q = s.info['lands'][0]
        a = np.frombuffer(R('land0_h.bin'), np.float32).reshape(q['H'], q['W'], 2).astype(float)
        s.H, s.C = a[..., 0], a[..., 1]
        s.S = np.frombuffer(R('land0_s.bin'), np.uint8).reshape(q['ph'], q['pw'], 4)
        s.A = np.frombuffer(R('land0_a.bin'), np.uint8).reshape(q['ah'], q['aw'], 4)
        A = np.frombuffer(R('home/things.bin'), np.float32).reshape(-1, 16).astype(float)
        s.rows = {n: A[int(f):int(f + k)] for n, (f, k) in s.h['things'].items()}
        s.solid = {(o[5], int(o[6])): o for o in s.h['solids'] if len(o) > 6}
        s.grow = {(d['q'][0], int(d['q'][1])): d for d in s.h['grow']}
        s.after = {(d['alt'][0], int(d['alt'][1])) for d in s.h['grow'] if d.get('alt')}

    def at(s, F, x, z): return bil(F, (np.asarray(x, float) - s.q['x0']) / s.q['step'], (np.asarray(z, float) - s.q['z0']) / s.q['step'])

    def laid(s, F, x0, z0, cell, w, h):
        """One of its pictures on a grid that begins elsewhere, whole cells of it: nought where it has none."""
        i, j = int(round((s.q['x0'] - x0) / cell)), int(round((s.q['z0'] - z0) / cell))
        out = np.zeros((h, w, F.shape[2]))
        a, b, c, d = max(0, j), min(h, j + F.shape[0]), max(0, i), min(w, i + F.shape[1])
        out[a:b, c:d] = F[a - j:b - j, c - i:d - i]
        return out


class Start(Isle):
    """Island 0: an island like the others, but for the ground in its middle and the wreck's shore."""
    EVEN = 3.                            # so that the old pictures fall on its own cells (three eighths of a metre)

    def __init__(s, w, q):
        s.q, s.old = q, Old(w)
        super().__init__(w, 0, 'Thorgunnastad', 'starter', [tuple(p) for p in q.P], step=.5, beach=q.beach, ragged=6.)
        s.cx, s.cz, s.r = -50., -14., 150.
        K, dw = s.K, np.hypot(s.x - s.wreck[0], s.z - s.wreck[1])
        s.H = np.where((s.C > 5) & (K < .5), np.maximum(s.H, .5), s.H)          # no hole down to the sea's height inland
        s.H = s.old.at(s.old.H, s.x, s.z) * K + s.H * (1 - K)
        u, v = (s.x - s.wreck[0]) / np.maximum(dw, .1), (s.z - s.wreck[1]) / np.maximum(dw, .1)          # the land round her rises or falls to meet the heights of her old shore (well in under what is laid over it, or a step is left in the ground)
        rim = s.wreck[0] + u * 18, s.wreck[1] + v * 18
        s.H += np.where(dw > 9, s.old.at(s.old.H, *s.there(*rim)) - s._at(s.H, *rim), 0) * ss(78, 18, dw) * ss(1, 13, s.C) * (1 - K)
        s.Kw = ss(24, 13, dw)
        s.H = s.old.at(s.old.H, *s.there(s.x, s.z)) * s.Kw + s.H * (1 - s.Kw)
        s.kept = np.maximum(K, s.Kw)
        s.moss = []

    # ---------------------------------------------------------------- the wreck

    def there(s, x, z):
        """Where a place by the wreck lies on the shore she has always lain on."""
        u, v = spun(x - s.wreck[0], z - s.wreck[1], -s.turn)
        return start.WRECK[0] + u, start.WRECK[1] + v

    def here(s, x, z):
        """And where a place on that shore lies now."""
        u, v = spun(np.asarray(x, float) - start.WRECK[0], np.asarray(z, float) - start.WRECK[1], s.turn)
        return s.wreck[0] + u, s.wreck[1] + v

    def _shore(s, m, wx, wz):
        q, x, z, R = s.q, s.x, s.z, s.q.R
        for p in q.spits: m = m | within(wx, wz, p)
        bx, bz = wx + noise(x, z, 30, s.sd + 31) * 8, wz + noise(x, z, 30, s.sd + 32) * 8          # a bay's shores wander more
        for p in q.bays: m = m & ~within(bx, bz, p)
        K = s.K = start.core(x, z)
        d = coast(np.where(m, 1., -1.), s.step, 30., 30.)
        d = s.old.at(s.old.C, x, z) * K + d * (1 - K)
        d = blur(d, 5 / s.step) * (1 - K) + d * K                      # no sharp points
        from tidy import reached, spread
        n = 4                                                          # what is cut off from the farm's land is no land
        c = d[::n, ::n] > 0
        k = np.zeros_like(c)
        k[int((FARM[1] - s.z0) / s.step / n), int((FARM[0] - s.x0) / s.step / n)] = True
        c = spread(spread(reached(c, k)))
        c = np.repeat(np.repeat(c, n, 0), n, 1)[:d.shape[0], :d.shape[1]]
        d = np.where((d > 0) & ~c, -1., d)
        c = d[::n, ::n] <= 0                                           # nor does a puddle of the sea lie in the middle of it
        k = np.zeros_like(c)
        k[0] = k[-1] = k[:, 0] = k[:, -1] = True
        c = spread(reached(c, k), 2)
        c = np.repeat(np.repeat(c, n, 0), n, 1)[:d.shape[0], :d.shape[1]]
        d = np.where((d <= 0) & ~c, 2., d)
        s._ashore(d)
        kw = ss(28, 13, np.hypot(x - s.wreck[0], z - s.wreck[1]))
        d = s.old.at(s.old.C, *s.there(x, z)) * kw + d * (1 - kw)
        m = d > 0
        # rocks and holms off the shore, none where the boat goes out and none before the wreck
        d = coast(np.where(m, 1., -1.), s.step, 45., 2.)
        n = 6
        X, Z, D = x[::n, ::n], z[::n, ::n], d[::n, ::n]
        ok = (D < -11) & (D > -30) & (np.hypot(X - s.wreck[0], Z - s.wreck[1]) > 30) & (near_line(X, Z, along(q.bay, 3.), 60)[0] > 24) & (X > BOX[0] - 14) & (X < BOX[2] + 14) & (Z > BOX[1] - 14) & (Z < BOX[3] + 14)
        for _ in range(int(R.integers(5, 11))):
            I = np.argwhere(ok)
            if not len(I): break
            j, i = I[R.integers(len(I))]
            r = R.uniform(2.3, 6.2)
            m = m | (np.hypot(wx - X[j, i], wz - Z[j, i]) < r)
            ok &= np.hypot(X - X[j, i], Z - Z[j, i]) > 32
        return m

    def _ashore(s, d):
        """Where the wreck lies: on a shore that looks west, AWAY from the farm, with open water before it. And how she is turned, as the shore there runs."""
        x, z, R = s.x, s.z, s.q.R
        b = blur(d, 9 / s.step)
        gz, gx = np.gradient(b, s.step)
        was = np.arctan2(.9304, .3667)                                 # which way the land rose from her (as a yaw)
        best = -1e9
        deep = lambda X, Z: float(s._at(d, X, Z))
        for zz in np.arange(-100., 96., 2.):
            j = int((zz - s.z0) / s.step)
            i = int(np.argmax(d[j] > 0))
            X = x[j, i]
            far = np.hypot(X - FARM[0], zz - FARM[1])
            a = (np.arctan2(gx[j, i], gz[j, i]) - was + np.pi) % (2 * np.pi) - np.pi
            w = slice(max(0, j - 30), j + 31), slice(max(0, i - 90), max(1, i - 24))
            v = R.uniform(0, 1.) - abs(a) * .8 - 3 * max(0, AWAY[0] - far) - 1. * max(0, far - AWAY[1]) - 30 * float((d[w] > 0).mean()) - 9 * (i < 30) - 9 * (abs(a) > .8)
            v -= sum(max(0., k - deep(X + np.cos(t) * k * 1.7, zz + np.sin(t) * k * 1.7)) for k in (11, 20) for t in (-.5, 0, .5)) * .09          # land behind her, no narrow cape
            if v > best: best, at, turn = v, (X, zz), a
        s.turn = float(np.clip(turn, -.8, .8))
        u = spun(.9304, .3667, s.turn)
        s.wreck = float(at[0] + u[0] * .9), float(at[1] + u[1] * .9)

    # ---------------------------------------------------------------- the land

    def spot(s, r, shore, core, apart=(), like=None):
        """Open land r metres about, so far from the shore and from the ground that stays: (x, z), or None. apart: ((x, z), metres) it is to keep from."""
        n = 6
        x, z = s.x[::n, ::n], s.z[::n, ::n]
        ok = (s.C[::n, ::n] > shore) & (off(x, z) > core) & (s.far[::n, ::n] > r * .9)
        for p, d in apart: ok &= np.hypot(x - p[0], z - p[1]) > d
        if like is not None: ok &= like(x, z)
        I = np.argwhere(ok)
        if not len(I): return None
        j, i = I[s.q.R.integers(len(I))]
        return float(x[j, i]), float(z[j, i])

    def land(s):
        """What makes it an island of its own, but flat: a low back between the wreck and the farm, a swell here and there, a bog with its pools, a pond, a crag."""
        R, W = s.q.R, np.array(s.wreck)
        two = R.uniform
        s.far = np.where(s.C > 0, s.C, 0)
        F = np.array(FARM)
        u = (F - W) / np.hypot(*(F - W))
        v = np.array((-u[1], u[0]))
        d0 = np.linspace(0, 200, 101)
        L = W + u * d0[:, None]
        d1 = d0[np.argmax(off(*L.T) < 6)]                              # so far it is from her to the farm's own ground
        mid = W + u * (d1 * .56)
        s.back = [mid + v * t + u * two(-9, 9) for t in (-84, -56, -28, 0, 28, 56, 84)]
        s.ridge([(*p, two(1.3, 3.)) for p in s.back], 46.)
        clear = lambda r: lambda x, z: near_seg(x, z, W, F) > r
        s.bog, s.pools, s.pond, s.crags = None, [], None, []
        if R.random() < .88:
            for r in (two(22, 31), 21., 17.):
                q = s.spot(r, r * .8, r * .7 + 6, [(W, r + 30)], clear(r + 8))
                if q: s.bog = (*q, r); break
        if s.bog:
            bx, bz, r = s.bog
            n = s._own()
            d = np.hypot(s.x - bx + fbm(s.x, s.z, 40, n) * 8, s.z - bz + fbm(s.x, s.z, 40, n + 5) * 8)
            s._lay(ss(r + 16, r - 5, d) * ss(4, 12, s.C), .95 + noise(s.x, s.z, 6, n + 9) * .16)
            s.H = np.where((d < r + 9) & (s.C > 3), np.maximum(s.H, .3), s.H)
            s.Kb = ss(r + 6, r - 6, d)
            for _ in range(int(R.integers(2, 6))):
                for _ in range(40):
                    a, e, p = two(0, 6.28), two(0, r * .72), two(3.2, 6.2)
                    q = bx + np.cos(a) * e, bz + np.sin(a) * e
                    if all(np.hypot(q[0] - o[0], q[1] - o[1]) > p + o[2] + 3.5 for o in s.pools) and s._at(s.C, *q) > p + 9: break
                else: continue
                s.pools.append((*q, p))
                s.lake(*q, p, .74, deep=min(2.4, p * .42))
        else: s.Kb = np.zeros(s.x.shape)
        wet = lambda r: [((q[0], q[1]), q[2] + r) for q in ([s.bog] if s.bog else [])] + ([((s.pond[0], s.pond[1]), s.pond[2] + r)] if s.pond else [])
        if R.random() < .62:
            r = two(7, 14)
            q = s.spot(r, r + 13, r + 9, [(W, r + 34)] + wet(r + 14), clear(r + 7))
            if q:
                s.pond = (*q, r)
                s.lake(*q, r, deep=2.4)
        rock = []
        for _ in range(int(R.choice((1, 1, 2)))):                      # bare rock, the only walls there are
            q = s.spot(12, 17, 17, [(W, 48)] + wet(13) + [(c, 60) for c in s.crags], clear(13))
            if not q: continue
            a, h = two(0, 3.14), two(5.2, 6.8)
            s.crags.append(q)
            rock.append([(q[0] + np.cos(a) * t * 9 - np.sin(a) * u, q[1] + np.sin(a) * t * 9 + np.cos(a) * u, h * k) for t, u, k in ((-1.5, two(-4, 4), .5), (-.4, 0, 1.), (.7, two(-5, 5), .85), (1.5, two(-6, 6), .5))])
        for _ in range(int(R.integers(3, 6))):
            q = s.spot(10, 16, 16, wet(22) + [(W, 34)])
            if q: s.hill(*q, two(1.3, 2.6), two(32, 46))
        s.H = np.where(s.H > 7.5, s.H + (7.5 + (s.H - 7.5) * .4 - s.H) * (1 - s.kept), s.H)          # the knoll stays the one hill to look out from
        n = s._own()
        x, z = s.x + fbm(s.x, s.z, 14, n) * 3.5, s.z + fbm(s.x, s.z, 14, n + 3) * 3.5
        wander = noise(s.x, s.z, 30, n + 6) * .4
        for p in rock:                                                 # walls with ledges between, as the crag over the bog has always had them (start.py)
            high = max(q[2] for q in p)
            M = start.bumps(x, z, p, 4.6) * min(1., (9.2 - s._at(s.H, *p[1][:2])) / high)      # well under the knoll's top, wherever it stands
            k = M / 3.4 + wander
            f = k - np.floor(k)
            s._add((M + ((np.floor(k) + .35 * f + .65 * ss(.45, .9, f) - wander) * 3.4 - M) * ss(2, 4, M) * .9) * ss(4, 22, s.C))

    def ways(s):
        """The way from the wreck to the farm, in bends, round what is wet or steep; and lanes through the woods, where nothing stands and nobody has trodden."""
        R, two = s.q.R, s.q.R.uniform
        at = lambda *p: np.array(s.here(*p))
        A = [at(-196, 14), at(-191, 21.2), at(-184, 25.5)]
        H = blur(s.H, 3 / s.step)
        best = 1e9
        for _ in range(160):
            e = IN[int(R.integers(len(IN)))]
            a, b = A[-1], np.array(e[0], float)
            L = np.hypot(*(b - a))
            u = (b - a) / L
            v = np.array((-u[1], u[0]))
            n = int(R.integers(2, 4))
            side = two(10, 34) * R.choice((-1, 1))
            M = [a + u * L * (k + 1) / (n + 1) + v * side * (1 if k % 2 == 0 else -two(.3, 1.)) for k in range(n)]
            P = along(np.array([*A, *M, *e], float), 2.)
            Q = P[off(*P.T) > 2]
            y, c = s._at(H, *Q.T), s._at(s.C, *Q.T)
            cost = 6 * np.abs(np.diff(y)).sum() + .25 * len(P) * 2 + 9 * np.maximum(0, 11 - c[12:]).sum() + two(0, 26)
            t = np.diff(P, axis=0)
            t = np.arctan2(t[:, 1], t[:, 0])
            cost += 60 * np.maximum(0, np.abs((np.diff(t) + np.pi) % (2 * np.pi) - np.pi) - .22).sum()
            for q, more in [(s.bog, 6.)] * bool(s.bog) + [(s.pond, 6.)] * bool(s.pond) + [((*q, 11.), 4.) for q in s.crags]: cost += 30 * np.maximum(0, q[2] + more - np.hypot(Q[:, 0] - q[0], Q[:, 1] - q[1])).sum()
            if cost < best: best, s.way = cost, P
        s.path(s.way[::3], 1.1)
        s.open_.append((Line(s.way[::3], 4.4), False))
        s.lanes = []
        ang = two(0, 6.28)
        for k in range(6):
            a = ang + k * 1.047 + two(-.3, .3)
            far = [t for t in np.arange(60, 200, 3.) if s._at(s.C, MID[0] + np.cos(a) * t, MID[1] + np.sin(a) * t) > 9]
            if not far: continue
            to = np.array((MID[0] + np.cos(a) * far[-1], MID[1] + np.sin(a) * far[-1]))
            frm = np.array(min(OUT, key=lambda q: np.hypot(q[0] - to[0], q[1] - to[1])), float)
            if off(*to) < 20: continue
            m = (to + frm) / 2 + np.array((-(to - frm)[1], (to - frm)[0])) * two(-.28, .28)
            L = along(np.array([frm, m, to]), 3.)
            if any(np.hypot(L[:, 0] - q[0], L[:, 1] - q[1]).min() < q[2] + 2 for q in [s.bog] * bool(s.bog) + [s.pond] * bool(s.pond) + [(*c, 13.) for c in s.crags]) or np.hypot(*(to - s.wreck)) < 30: continue
            s.lanes.append(L)
            s.clear(Line(L, two(3.4, 5.)))

    def plant(s):
        R, two, q = s.q.R, s.q.R.uniform, s.q
        kin = lambda: f"start_{R.choice(KIN[q.kind])}wood"
        s.busy |= s.K > .45
        s.busy |= (s.C < 8 + noise(s.x, s.z, 5, 733) * 2.5) & (s.H < 2.6) & (s.H > .58)          # nothing green on the sand (land.gdshaderinc), and below it only what the sea leaves
        s.sparse.append(lambda x, z: 1 - .9 * s.Kb)
        s.wood(Line(s.back, two(40, 54)), kin(), 1.)                   # between the wreck and the farm
        groves = []
        for _ in range(int(R.integers(3, 6))):
            r = two(20, 36)
            p = s.spot(r * .5, 13, 10, [(o, o[2] + r * .7) for o in groves] + ([(s.bog, s.bog[2] + r * .6)] if s.bog else []) + [(s.wreck, r + 16)])
            if p:
                groves.append((*p, r))
                s.wood((*p, r), kin(), two(.8, 1.1))
        for _ in range(int(R.integers(1, 4))):                         # and meadows
            r = two(13, 22)
            p = s.spot(r * .6, 15, 8, [(o, o[2] * .6 + r) for o in groves] + ([(s.bog, s.bog[2] + r)] if s.bog else []) + [(s.wreck, r + 20)], lambda x, z: near_seg(x, z, s.wreck, FARM) > r + 6)
            if p:
                s.clear((*p, r))
                s.wood((*p, r), 'start_meadow', 1.)
        out = s.way[(off(*s.way.T) > 6)]                               # thickets where he would see too far along the way
        for n, k in enumerate(range(16, len(out) - 4, 12)):
            t = out[min(k + 2, len(out) - 1)] - out[k - 2]
            t /= max(1e-6, np.hypot(*t))
            p = out[k] + np.array((t[1], -t[0])) * (1 if n % 2 else -1) * two(9, 13)
            if s._at(s.Kb, *p) < .3: s.wood((*map(float, p), two(6.5, 9)), 'start_thicket', 1.)
        if s.bog: s.wood(s.bog, 'start_bog', 1.)
        for c in s.crags: s.sow(_G('rockFormation', *range(1, 7)), 7, 'big', 2.6, (*c, 13.)).sow(_G('boulder', *range(1, 7)), 6, 'stone', 1.6, (*c, 17.))
        s.wild(f'start_{q.kind}', 1.)
        e = np.array(s.here(*EYE))                                     # from there the start screen looks along the shore (ui/title.gd): nothing close before it
        a = np.pi - .88 + s.turn
        s.open_.append((Line([e - 3 * np.array((np.sin(a), np.cos(a))), e + 12 * np.array((np.sin(a), np.cos(a)))], 4.), True))
        s.eye = [round(float(e[0]), 2), round(float(e[1]), 2), round(s.turn, 4)]

    def stones(s):
        """Loose stones along the way for the first tools, before he has a pickaxe, in twos and threes; and the trail stones that lead him to the farm."""
        R, two = s.q.R, s.q.R.uniform
        P = s.way[np.hypot(*(s.way - s.wreck).T) > 12]
        P = P[off(*P.T) > -6]
        def beside(k, by):
            t = P[min(k + 2, len(P) - 1)] - P[max(0, k - 2)]
            return P[k] + np.array((t[1], -t[0])) / max(1e-6, np.hypot(*t)) * by
        for k in np.linspace(3, len(P) - 3, 15).astype(int):
            o = beside(k, R.choice((-1, 1)) * two(1.1, 1.8))
            for _ in range(2 + int(R.random() < .4)):
                p = o + R.normal(0, .5, 2)
                if near_line(np.array([[p[0], p[0] + .5]]), np.array([[p[1], p[1]]]), P, 3.)[0][0, 0] > .75: s.put('looseStone', float(p[0]), float(p[1]), two(0, 360), lean=True)
        for n, k in enumerate(np.linspace(8, len(P) - 6, 8).astype(int)):
            p = beside(k, 1.75 if n % 2 else -1.75)
            s.put(f'trailStone_{1 + n % 2}', float(p[0]), float(p[1]), two(0, 360))

    def beasts(s, kind, many, near):
        """Where those of a kind live: the first three near the farm (near: metres from its middle), the rest about the island; none on the way from the wreck, none by her, none nearer the farm than 36 m (Beasts.YARD)."""
        n, R = 6, s.q.R
        x, z = s.x[::n, ::n], s.z[::n, ::n]
        farm = np.hypot(x - FARM[0], z - FARM[1])
        ok = (s.C[::n, ::n] > 12) & (s.H[::n, ::n] > .7) & (s.up_[::n, ::n] > .955) & (farm > 38) & (near_line(x, z, s.way, 60)[0] > 30) & (np.hypot(x - s.wreck[0], z - s.wreck[1]) > 46) & (s.Kb[::n, ::n] < .5)
        for q in s.lakes + [o for o in s.old.h['lands'][0]['water'] if off(o['x'], o['z']) < 0]: ok &= np.hypot(x - q['x'], z - q['z']) > q['r'] + 4
        out = s.homes.setdefault(kind, [])
        for k in range(many):
            for apart in (52, 40, 30, 20):                             # from others of its kind; half of it from those of the other
                m = ok & ((farm > near[0]) & (farm < near[1]) if k < 3 else farm > near[1])
                for o, L in s.homes.items():
                    for p in L: m &= np.hypot(x - p[0], z - p[1]) > (apart if o == kind else apart * .4)
                I = np.argwhere(m)
                if len(I): break
            if len(I):
                j, i = I[R.integers(len(I))]
                out.append([round(float(x[j, i])), round(float(z[j, i]))])

    # ---------------------------------------------------------------- what it is when it is written

    def _finish(s):
        super()._finish()
        K = s.K
        s.C = s.old.at(s.old.C, s.x, s.z) * K + s.C * (1 - K)
        s.water += [q for q in s.old.h['lands'][0]['water'] if off(q['x'], q['z']) < 0]

    def _stand(s):
        w, o = s.w, s.old
        keep = lambda x, z: start.core(x, z) > .5
        same = lambda x, z: (x, z)
        way = s.way[::1]
        def free(n, x, z):                                             # the way may come in elsewhere than it did
            d = np.hypot(way[:, 0] - x, way[:, 1] - z).min()
            return d > (1.9 if n[:4] in ('oak_', 'pine', 'birc', 'boul', 'rock') else 1.1) or not (n in s.stock_wild or n.startswith(s.stock_wild)) or off(x, z) > 99 or np.hypot(x - FARM[0], z - FARM[1]) < 24
        s._take(keep, same, 0., free)
        s._take(lambda x, z: np.hypot(x - start.WRECK[0], z - start.WRECK[1]) < 19, s.here, s.turn, lambda n, x, z: not (n.startswith(('rock', 'boulder')) and np.hypot(x - EYE[0], z - EYE[1]) < 5))
        for q in o.h['walls']:
            if keep(q[0], q[1]) and keep(q[2], q[3]): w.walls.append(list(q))
        super()._stand()

    stock_wild = ('pine_', 'birch_', 'oak_', 'bush_', 'berryBush_', 'rock', 'boulder', 'juniper', 'heather', 'fern', 'tallGrass', 'wildHerbs', 'flower_', 'mushrooms', 'branch', 'looseStone', 'fallenTree')

    def _take(s, pick, to, turn, may):
        """What stands in the world that has always been where pick(x, z) holds, set down here with all that is its own: what stops a man, what is gathered of it, what is left of it after."""
        w, o = s.w, s.old
        up = lambda x, z, X, Z: float(s._at(s.H, X, Z) - o.at(o.H, x, z))
        for n, L in o.rows.items():
            if not len(L) or n.startswith('trailStone'): continue
            for i in np.nonzero(pick(L[:, 9], L[:, 11]))[0]:
                if L[i][15] > .5 or (n, int(i)) in o.after or not may(n, L[i][9], L[i][11]): continue
                r = L[i].copy()
                x, z = (float(q) for q in to(r[9], r[11]))
                dy = up(r[9], r[11], x, z)
                if turn and n.startswith(s.stock_wild) and (abs(dy) > .6 or s.y(x, z) < .25): continue      # where the shore runs otherwise now
                def turned(r):
                    r = r.copy()
                    if turn: r[[0, 3, 6]], r[[2, 5, 8]] = spun(r[[0, 3, 6]], r[[2, 5, 8]], turn)
                    r[9:12] = x, r[10] + dy, z
                    return r
                def by(q):
                    a, b = (float(v) for v in to(q[0], q[1])) if turn else (q[0], q[1])
                    return [round(a, 3), round(b, 3), q[2], round(q[3] + dy, 3), q[4] if q[4] < -90 else round(q[4] + dy, 3)]
                R = w.rows.setdefault(n, [])
                R.append(turned(r))
                k = len(R) - 1
                if (n, i) in o.solid: w.solids.append(by(o.solid[n, i]) + [n, float(k)])
                if (n, i) in o.grow:
                    d = o.grow[n, i]
                    w.sown[0] += 1
                    d = {**d, 'id': float(w.sown[0]), 'l': 0., 'x': round(x, 3), 'y': round(d['y'] + dy, 3), 'z': round(z, 3), 'q': [n, float(k)]}
                    if d.get('alt'):
                        m, j = d['alt'][0], int(d['alt'][1])
                        w.rows.setdefault(m, []).append(turned(o.rows[m][j]))
                        d['alt'] = [m, float(len(w.rows[m]) - 1)]
                    w.grow.append(d)
                if turn: s.put_.append((n, x, z, float(np.linalg.norm(r[3:6]))))
                if (n, i) in o.solid and (turn or off(x, z) > -5): s.busy[s._win(x, z, o.solid[n, i][2] + 1.)] = True
        for q in o.h['solids']:                                        # and what stops him without being a thing by itself: her hull, a cliff's foot
            if len(q) < 7 and pick(q[0], q[1]):
                X, Z = (float(v) for v in to(q[0], q[1]))
                dy = up(q[0], q[1], X, Z)
                w.solids.append([round(X, 3), round(Z, 3), q[2], round(q[3] + dy, 3), q[4] if q[4] < -90 else round(q[4] + dy, 3)])

    def _paint(s):
        super()._paint()
        o = s.old
        wide = s.x1 - s.x0
        g = lambda w_, h_: np.meshgrid(s.x0 + (np.arange(w_) + .5) * wide / w_, s.z0 + (np.arange(h_) + .5) * (s.z1 - s.z0) / h_)
        x, z = g(s.pw, s.ph)
        K = start.core(x, z)
        S, O = s.S[0].astype(float), o.laid(o.S, s.x0, s.z0, wide / s.pw, s.pw, s.ph)
        e = noise(x, z, 2.7, 511) * .4 + noise(x, z, 8, 512) * .35
        new = near_line(x, z, along(s.way[::3], .4), 5)[0]
        was = near_line(x, z, along(start.WAY, .5), 5)[0]
        out = np.maximum(np.maximum(-32 - x, x - 12), np.maximum(-2 - z, z - 47))          # (tidy.YARD)
        O[..., 0] *= 1 - ss(3.2, 2.2, was) * ss(0, 3, out) * ss(1.5, 3., new)             # where the way ran in the world that has always stood, and does not here, is grass
        S = O * K[..., None] + S * (1 - K)[..., None]
        path = (1 - ss(.55, 1.45, new + e)) * ss(2, 7, s._at(s.C, x, z))
        S[..., 0] = np.maximum(S[..., 0], 215 * path)
        S[..., 3] *= 1 - path
        H = s._at(s.H, x, z) + noise(x, z, 1.7, 611) * .05
        for q in s.lakes:                                              # mud under still water, and not grass
            k = ss(q['y'] + .04, q['y'] - .05, H) * (np.hypot(x - q['x'], z - q['z']) < q['r'] * 1.3)
            S[..., 0], S[..., 1] = np.maximum(S[..., 0], 240 * k), S[..., 1] * (1 - k)
        S[..., 3] = np.maximum(S[..., 3], 150 * s._at(s.Kb, x, z) * (1 - S[..., 0] / 255))
        s.S[0] = np.clip(np.round(S), 0, 255).astype(np.uint8)
        x, z = g(s.aw, s.ah)
        K = start.core(x, z)[..., None]
        A = s.A[..., :3].astype(float)
        c = x[0, 1] - x[0, 0]
        for n, X, Z, _ in s.put_:                                      # what lies there to be picked up is not drowned in the grass (tidy.shown)
            if n in ('looseStone', 'branch'): dab(A[..., 1], x, z, X, Z, [0, .3 + .3 * c, .6 + .3 * c, .8 + .6 * c], (255, 235, 120, 0))
        s.A[..., :3] = np.clip(np.round(np.maximum(o.laid(o.A, s.x0, s.z0, c, s.aw, s.ah)[..., :3] * K, A * (1 - K))), 0, 255).astype(np.uint8)


    def show(s, path):
        """From above, with every tree and what else one would look for."""
        from PIL import Image, ImageDraw
        k = 1800 / max(s.x1 - s.x0, s.z1 - s.z0) * s.step
        marks = [('', s.way, (150, 90, 40))] + [('', L, (205, 190, 90)) for L in s.lanes] + [('', [(q['x'], q['z'])], (40, 100, 210)) for q in s.water] + [('the wreck', [s.wreck], (0, 0, 0)), ('the farm', [FARM], (0, 0, 0))]
        look(s.H, s.step, path, s.x0, s.z0, lines=1, scale=k, marks=marks)
        im = Image.open(path)
        d = ImageDraw.Draw(im)
        of = {'pine_': ((28, 66, 40), 1.5), 'birch_': (('#9db46a'), 1.4), 'oak_': ((78, 104, 34), 2.3), 'berryBush_': ((190, 40, 60), .9), 'boulder': ((120, 120, 120), 1.), 'rockF': ((100, 100, 104), 1.6), 'cliff': ((70, 70, 74), 1.6), 'driftwood': ((120, 84, 50), .8)}
        for n, L in s.w.rows.items():
            q = next((q for w, q in of.items() if n.startswith(w) and not n.endswith('_bare')), None)
            for r in L if q else ():
                if r[15] > .5: continue
                u, v, r = (r[9] - s.x0) / s.step * k, (r[11] - s.z0) / s.step * k, q[1] / s.step * k
                d.ellipse((u - r, v - r, u + r, v + r), fill=q[0])
        for kind, c in (('boar', (230, 120, 20)), ('deer', (250, 230, 60))):
            for x, z in s.homes.get(kind, ()):
                u, v = (x - s.x0) / s.step * k, (z - s.z0) / s.step * k
                d.rectangle((u - 6, v - 6, u + 6, v + 6), fill=c, outline=(0, 0, 0))
        im.save(path)


def near_seg(x, z, a, b):
    """Metres to the straight line between two points."""
    e = np.subtract(b, a)
    t = np.clip(((x - a[0]) * e[0] + (z - a[1]) * e[1]) / (e @ e), 0, 1)
    return np.hypot(x - a[0] - e[0] * t, z - a[1] - e[1] * t)


def lay(s):
    """s: the Home (home.py)."""
    w = s.w
    w.apart = True
    i = Start(w, Lie(s.dice('start')))
    w.isles.append(i)
    i.land()
    i.ways()
    i.stones()
    i.plant()
    gz, gx = np.gradient(blur(i.H, 2), i.step)
    i.up_ = 1 / np.sqrt(1 + gx ** 2 + gz ** 2)
    i.homes = s.beasts
    i.beasts('boar', 8, (42, 78))
    i.beasts('deer', 9, (52, 96))
    o = i.old.h
    at = i.here(-204.35, 16.88)
    w.wake(float(at[0]), float(at[1]), 180 + np.degrees(i.turn))
    w.way = [[round(float(p[0]), 1), round(float(p[1]), 1)] for p in i.way[::4]]
    w.about['eye'] = i.eye
    here = lambda q: -243 < q['x'] < 141 and -186 < q['z'] < 150
    for k in ('benches', 'tables', 'beds', 'chests'): w.v[k] += [dict(q) for q in o[k] if here(q)]
    w.more.update({k: o[k] for k in ('fire', 'mends', 'floors', 'lore', 'KNOLL')})
    was = ('wreckedBoat', 'fishWeir', 'netTangle')
    w.more['J'] = {**o['J'], 'P': list(i.wreck), 'props': [q for q in o['J']['props'] if q[0] not in was]}
    w.plain.update(walls=i.old.info['walls'], wreck=[round(q, 2) for q in i.wreck])
    home = next(dict(q) for q in o['rooms'] if q['l'] == 0)      # Arnor's house is a room, as in the world that has always stood; the last of them, so that no village's room gets another number
    w.last = getattr(w, 'last', []) + [lambda w: w.rooms.append(home), lambda w: s.lacks.extend(f'the starter island: {q}' for q in lack(i))]


def lack(i):
    """What the island has not that chapter 0 needs: every place to be walked to, the boat's way out to sea, wood, stones and berries early on, beasts, and a farm that is not seen from the wreck."""
    from tidy import reached, spread
    w, out = i.w, []
    n, c = 2, 2 * i.step
    x, z, H, C = (F[::n, ::n] for F in (i.x, i.z, i.H, i.C))
    at = lambda p: (int(round((p[1] - i.z0) / c)), int(round((p[0] - i.x0) / c)))
    gz, gx = np.gradient(blur(H, 1), c)
    shut = (np.hypot(gx, gz) > 1.15) | (H < -1.1)
    for q in w.solids:
        if i.x0 < q[0] < i.x1 and i.z0 < q[1] < i.z1 and q[2] > .3 and q[3] > i.y(q[0], q[1]) + .6:
            r = int((q[2] + .35) / c) + 1
            a, b = at(q)
            k = slice(max(0, a - r), a + r + 1), slice(max(0, b - r), b + r + 1)
            shut[k] |= np.hypot(x[k] - q[0], z[k] - q[1]) < q[2] + .35
    k = np.zeros(shut.shape, bool)
    k[at(w.woke)] = True
    shut[at(w.woke)] = False
    far = reached(~shut, k)
    main = (C > 2) & (near_line(x, z, np.array(w.way), 400)[0] < 400)
    home = np.zeros(shut.shape, bool)                                  # the island itself, not the rocks off it
    home[at(FARM)] = True
    home = reached(main, home)
    if not far[at((-2, 34))]: out.append('the farm is not to be walked to')
    lost = home & ~shut & ~spread(far, 2)
    if lost.sum() > 60: out.append(f'{int(lost.sum())} m2 of it cannot be walked to')
    sea = reached((C < -2.6), np.pad(np.zeros((C.shape[0] - 2, C.shape[1] - 2), bool), 1, constant_values=True))
    lies = None                                                        # where the boat will lie, by the game's own rule (Boat.place): the nearest beach to the farm with open water before it, rather one that looks east
    for t in np.arange(0, 2 * np.pi, .03):
        for r in np.arange(20, 130, .6):
            p = FARM[0] + np.cos(t) * r, FARM[1] + np.sin(t) * r
            v = float(i._at(i.C, *p))
            if v > 3.6: continue
            if v < 2.6: break
            o = -np.array([i._at(i.C, p[0] + 1.5, p[1]) - i._at(i.C, p[0] - 1.5, p[1]), i._at(i.C, p[0], p[1] + 1.5) - i._at(i.C, p[0], p[1] - 1.5)])
            o /= max(1e-6, np.hypot(*o))
            q = p + o * 16
            if i._at(i.C, *q) <= -7 and (lies is None or r - 14 * o[0] < lies[0]): lies = r - 14 * o[0], p, q
            break
    i.boat = lies and tuple(round(float(v), 1) for v in lies[1])
    if not lies or not spread(sea, 2)[at(lies[2])] or not spread(far, 3)[at(lies[1])]: out.append('no place for the boat with the sea before it')
    L = np.array([r[[9, 11]] for k, R in w.rows.items() if k.startswith(('pine_', 'birch_', 'oak_')) and not k.endswith('_bare') for r in R if r[15] < .5])
    a, b = np.array(i.here(-198., 15.)), np.array(FARM)
    e = (b - a) / np.hypot(*(b - a))
    along_, by = (L - a) @ e, np.abs((L - a) @ np.array((-e[1], e[0])))
    trees = int(((along_ > 8) & (along_ < np.hypot(*(b - a)) - 25) & (by < 1.9)).sum())
    if trees < 5: out.append(f'the farm is seen from the wreck ({trees} trees before it)')
    way = np.array(w.way)
    near = lambda d, *names: sum(1 for k, R in w.rows.items() if k.startswith(names) and not k.endswith('_bare') for r in R if r[15] < .5 and i.x0 + 2 < r[9] < i.x1 - 2 and i.z0 + 2 < r[11] < i.z1 - 2 and np.hypot(way[:, 0] - r[9], way[:, 1] - r[11]).min() < d and home[at((r[9], r[11]))])          # (the other islands' are there as well)
    i.has = {k: near(d, *names) for k, d, names in (('branches', 22, ('branch',)), ('stones', 22, ('looseStone',)), ('berries', 45, ('berryBush',)), ('trees', 1e3, ('pine_', 'birch_', 'oak_')), ('bushes', 1e3, ('berryBush',)))}
    for k, least in (('branches', 20), ('stones', 24), ('berries', 14), ('trees', 620), ('bushes', 55)):
        if i.has[k] < least: out.append(f'{i.has[k]} {k}, {least} at the least')
    for k, least in (('boar', 8), ('deer', 8)):
        if len(i.homes[k]) < least: out.append(f'{len(i.homes[k])} places for {k}')
        for p in i.homes[k]:
            if not spread(far, 3)[at(p)]: out.append(f'no way to the {k} at {p}')
    print(f'the starter island of {w.id}:', f'{home.sum() * c * c:.0f} m2 of land, the way {np.hypot(*np.diff(way, axis=0).T).sum():.0f} m, {trees} trees between the wreck and the farm, highest {H[home & (i.K[::n, ::n] < .5)].max():.1f}, {len(i.pools)} pools, {"a pond" if i.pond else "no pond"},', i.has, f'the boat at {i.boat}, {int(lost.sum())} m2 not to be walked to')
    return out

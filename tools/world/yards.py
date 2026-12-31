"""What lies between and round the houses of a village, by rule and seed (Howard, for Angus, GD, 2026-12-31; the rules to build by: docs/nicer-places.md; how it works: docs/state/villages.md).

    yards.dress(place)                 a place of a made water (water.py), when its houses, roads, wells and fields are laid
    yards.home(info, w, lands)         the villages of home water, on the ground they use already (assets/world/their_ground.json); make.py calls it

A house and the store, byre or smithy nearest it are one farm with ground of its own. Of a house the rules know only its box, its doors, its craft and how well off its people are, so any house will do.
In this order, each thing where it is liked best and where there is room for it: how people walk (kept clear for good); the yard, a room out of doors before the house, or behind it where the street runs close, with a fence on two or three
sides of it and never a ring; the bench by the door; the kitchen garden where the sun is; what the craft needs; the wood under the eaves; the beasts; one old tree; and what grows at the foot of the walls.
Things stand against the wall or the fence they belong to. In the open stand only racks, lines, the chopping block and the hay. Nothing is set in a doorway, on a way or on a slope.
The ground is of three kinds with the fence as the line between them: trodden earth where one walks and works, grass cropped short in the yard, tall grass outside it and under the fence.

Turns in degrees, 0 south, 90 east. Lengths in metres. A thing's own directions: u to its right as it looks out, v out before it."""
import gzip, heapq, json, os
import numpy as np
from base import *
from water import Box, Isle, Line, Stock, Water, along, deep_in, near_line, run, spun

C = .25                                               # the squares the ground is kept in
OUT = 24.                                             # so far outside the outermost house it is looked at
SOFT = ('flower', 'tallGrass', 'fern', 'wild', 'grass', 'looseStone', 'heather', 'moss', 'branch', 'bRoof', 'bRidge', 'mushroom', 'lily', 'reeds', 'flint', 'h', 'i', 'swallowNest', 'lanternWall', 'roundShield')      # stops nobody and stands in nobody's way

# which of the houses people live in, and what the others are; a kind that is not here is a home if it is large enough
ROLE = {'store': 'store', 'shed': 'store', 'warehouse': 'store', 'byre': 'byre', 'stable': 'byre', 'barn': 'byre', 'smithy': 'smithy', 'boathouse': 'boats', 'church': 'church', 'oldChurch': 'church', 'chapel': 'church', 'hall': 'hall', 'yard': 'none', 'lean': 'none'}
RICH = {'merchant': .85, 'hall': .95, 'longhouse': .62, 'broad': .62, 'tall': .6, 'inn': .75, 'house': .45, 'narrow': .4, 'poor': .12}
CRAFTS = {'farmer': 0, 'fisher': 0, 'weaver': 0, 'smith': .1, 'merchant': .3, 'thrall': -.35, 'elder': .15, 'godi': .1, 'brewer': .15}


class Lot:
    """One house: its middle, how broad and deep, which way it is turned (radians), its doors (x, z, which way they look out)."""
    def __init__(s, id, x, z, w, d, a, doors, what='', y=0.):
        s.id, s.x, s.z, s.w, s.d, s.a, s.doors, s.what, s.y = id, float(x), float(z), float(w), float(d), float(a), doors, what, y
        word = next((k for k in str(id).replace('-', '_').split('_') if k in ROLE or k in RICH), str(id))
        s.role = ROLE.get(word) or ('home' if w * d >= 18 else 'store')
        s.rich = float(np.clip(RICH.get(word, .4) + CRAFTS.get(what, 0), 0, 1))

    def at(s, u, v):
        q = spun(u, v, s.a)
        return s.x + q[0], s.z + q[1]

    def off(s, x, z):
        """Metres from its walls, nought within."""
        u, v = spun(np.asarray(x) - s.x, np.asarray(z) - s.z, -s.a)
        return np.hypot(np.maximum(np.abs(u) - s.w / 2, 0), np.maximum(np.abs(v) - s.d / 2, 0))

    def sides(s):
        """Its four walls: (which, the wall's middle, the way it looks out, how long)."""
        out = []
        for k, (u, v, t, long) in enumerate(((0, s.d / 2, 0, s.w), (s.w / 2, 0, np.pi / 2, s.d), (0, -s.d / 2, np.pi, s.w), (-s.w / 2, 0, -np.pi / 2, s.d))):
            out.append((k, np.array(s.at(u, v)), s.a + t, long))
        return out


# ---------------------------------------------------------------- what is set out, and how it lies

def feature(k, r, poor=False):
    """A thing or a few that belong together: how broad, how deep, and [name, u, v, turn, size], v from its back."""
    any_ = lambda *L: L[int(r.integers(len(L)))]
    j = lambda a: float(r.uniform(-a, a))
    if k == 'bench':
        side = any_(-1, 1)
        more = any_([('basket', side * 1.02, .3, j(90), 1.)], [('bucket', side * 1.0, .3, j(90), 1.)], [('stool', side * 1.12, .5, j(40), 1.)], [])
        return 2.5, .75, [('bench', -side * .12, .27, j(2), 1.)] + more
    if k == 'wood': return (3.1, 1.0, [('woodpile', -.77, .5, j(2), 1.), ('woodpile', .77, .5, j(2), 1.)]) if not poor else (1.6, 1.0, [('woodpile', 0, .5, j(4), 1.)])
    if k == 'stack': return 2.9, .65, [('city_woodStack_1', 0, .32, 0, 1.)]
    if k == 'woodshed': return 3.2, 1.9, [('woodshed', 0, .95, 0, 1.)]
    if k == 'chop': return 1.7, 1.7, [('choppingBlock', 0, .85, j(180), 1.)] + [('firewood', j(.75), .85 + j(.75), j(180), 1.) for _ in range(5)]
    if k == 'rain': return .9, .85, [('barrel2', 0, .42, j(180), .95)]
    if k == 'tub': return 1.5, 1.1, [('brineTub', 0, .55, any_(0, 180), 1.)]
    if k == 'goods': return any_((1.9, 1.0, [('barrel', -.55, .4, j(180), 1.), ('crate', .3, .38, j(9), 1.), ('basket', .85, .62, j(180), 1.)]), (2.0, .9, [('barrel2', -.55, .42, j(180), .9), ('barrel', .25, .42, j(180), 1.), ('bucket', .75, .6, j(90), 1.)]),
                                 (2.3, 1.2, [('sackPile', -.2, .6, j(6), .95), ('crate', .95, .4, j(12), 1.)]))
    if k == 'casks': return 2.3, .95, [('city_casks_1', 0, .47, 0, 1.)]
    if k == 'crates': return 2.7, 1.7, [('city_crates_1', -.45, .85, j(5), 1.), ('barrel', .85, .5, j(180), 1.), ('barrel', .72, 1.2, j(180), .92)]
    if k == 'bales': return 2.2, 1.5, [('city_bales_1', 0, .75, j(4), 1.)]
    if k == 'skeps': return 2.1, .75, [('beeSkeps', 0, .37, 0, 1.)]
    if k == 'flowers': return any_((2.4, 1.05, [('flowerBed_1', 0, .52, j(4), 1.)]), (1.8, 1.5, [('flowerBed_2', 0, .75, j(30), 1.)]))
    if k == 'bed': return 3.3, 2.2, [('kitchenPlot', 0, 1.1, 90, 1.)]
    if k == 'wallbed': return 2.8, .72, [(any_('wallBed_1', 'wallBed_2', 'wallBed_3', 'wallBed_4'), 0, .36, 0, 1.)]
    if k == 'tools': return any_((2.5, .55, [('toolsWall_1', 0, .2, 0, 1.)]), (2.1, .65, [('toolsWall_2', 0, .24, 0, 1.)]))
    if k == 'wash': return 5.3, .8, [(any_('washLine_1', 'washLine_2'), 0, .4, 0, 1.)]
    if k == 'hens': return 2.7, 2.5, [('city_henhouse_1', 0, 1.25, j(4), 1.)]
    if k == 'sty': return 4.4, 5.9, [('city_sty_1', 0, 2.95, 0, 1.)]
    if k == 'privy': return 2.1, 2.4, [('city_privy_1', 0, 1.2, j(6), 1.)]
    if k == 'shed': return any_((5.2, 5.0, [('city_shed_1', 0, 2.4, 0, 1.)]), (4.4, 4.3, [('city_shed_2', 0, 2.1, 0, 1.)]))
    if k == 'hay': return 3.1, 3.1, [('haystack_1', 0, 1.55, j(180), float(r.uniform(.85, 1.05)))]
    if k == 'hayrack': return 6.1, 1.8, [('hayRack', 0, .9, 0, 1.)]
    if k == 'dung': return 2.8, 2.4, [('midden', 0, 1.2, j(30), 1.)]
    if k == 'cart': return 2.6, 1.6, [('cart', 0, .8, any_(0, 180) + j(8), 1.)]
    if k == 'wagon': return 2.1, 5.8, [('city_wagon_1', 0, 2.9, j(3), 1.)]
    if k == 'barrow': return 1.4, 2.5, [('city_handcart_1', 0, 1.25, j(10), 1.)]
    if k == 'fishrack': return 4.2, 1.6, [('fishRack', 0, .8, 0, 1.)]
    if k == 'netrack': return 3.4, 1.1, [('netRack', 0, .5, 0, 1.)]
    if k == 'drying': return 2.3, .9, [('dryingRack', 0, .45, 0, 1.)]
    if k == 'hide': return 1.7, .6, [('hideFrame', 0, .3, j(8), 1.)]
    if k == 'boat': return 2.3, 4.2, [('beachedBoat', 0, 2.1, j(5), 1.)]
    if k == 'grind': return 1.4, 1.2, [('grindstone', -.25, .6, j(20), 1.), ('bucket', .45, .4, j(90), 1.)]
    if k == 'vats': return 3.9, 1.6, [('city_vats_1', 0, .8, 0, 1.)]
    if k == 'skeins': return 2.2, .7, [('city_skeins_1', 0, .35, 0, 1.)]
    if k == 'cloths': return 5.2, 1.3, [(any_('city_cloths_1', 'city_cloths_2'), 0, .65, 0, 1.)]
    if k == 'coal': return 2.9, 1.5, [('charPile', -.55, .7, j(20), 1.), ('ashHeap', .85, .8, j(90), 1.)]
    if k == 'timber': return 2.2, 1.2, [('timber', -.5, .3 + .2 * i, 90 * 0 + j(4), 1.) for i in range(4)] + [('timber', .53, .32 + .2 * i, j(4), 1.) for i in range(3)]
    if k == 'log': return 5.2, 1.0, [('bigLog', 0, .5, 0, .9)]
    if k == 'wheels': return 1.5, 1.0, [('city_wheel_1', 0, .5, j(6), 1.)]
    if k == 'staves': return 2.7, 2.0, [('city_staves_1', 0, 1.0, 0, 1.)]
    if k == 'trough': return 1.5, .7, [('trough', 0, .35, j(4), 1.15)]
    if k == 'oven': return 2.2, 2.4, [('city_oven_1', 0, 1.1, 0, 1.)]
    raise KeyError(k)


# how each kind of fence is laid: its pieces, how long one is, how thick for whoever walks into it, how high
FENCES = {'wattle': (('bWattle_1', 'bWattle_2', 'bWattle_3'), 2., .07, .95), 'rail': (('bFence_1', 'bFence_2', 'bFence_3'), 2., .08, 1.), 'stone': (('bStoneW_1', 'bStoneW_2', 'bStoneW_3'), 2., .26, .92), 'stakes': (('city_palingsHalf_1',), 2., .08, 1.35)}

# what a craft leaves about the yard, the first of it first: (what, where, how often). Where: front, gable, back (against a wall of the house), corner, shed (against a store, a byre or the smithy), edge (with its back to the fence, else to a wall), open (free in the yard)
CRAFT = {
    'smith': [('grind', 'shed', 1), ('coal', 'shed', 1), ('timber', 'shed', .9), ('wheels', 'shed', .8), ('goods', 'shed', .6), ('cart', 'edge', .6)],
    'weaver': [('cloths', 'open', 1), ('vats', 'edge', .9), ('skeins', 'edge', .8), ('tub', 'corner', .7), ('hens', 'edge', .5)],
    'fisher': [('fishrack', 'open', 1), ('netrack', 'open', 1), ('tub', 'corner', .9), ('drying', 'edge', .7), ('boat', 'edge', .6), ('goods', 'shed', .5)],
    'farmer': [('hay', 'edge', 1), ('sty', 'edge', .5), ('cart', 'edge', .9), ('tools', 'shed', .9), ('hens', 'edge', .8), ('trough', 'shed', .8), ('grind', 'gable', .4), ('hayrack', 'open', .3)],
    'merchant': [('crates', 'shed', 1), ('casks', 'gable', .8), ('bales', 'shed', .8), ('barrow', 'edge', .8), ('goods', 'front', .7)],
    'thrall': [('hens', 'edge', .6), ('tools', 'gable', .5), ('goods', 'corner', .5)],
    '': [('hens', 'edge', .7), ('goods', 'shed', .7), ('barrow', 'edge', .4), ('drying', 'edge', .4)]}


# ---------------------------------------------------------------- the ground of one place

class Yards:
    """The ground of a place and all the rules lay out on it. isle: water.py's Isle, or HomeIsle below. put: (name, x, z, turn, size) as Place.put. may: where anything may be set at all."""
    def __init__(s, isle, put, lots, focus, roads=(), taken=(), keep=(), may=None, seed=1, south=False, fenced=()):
        s.isle, s.put_, s.lots, s.focus, s.south = isle, put, lots, np.array(focus, float), south
        s.r = np.random.default_rng(seed)
        b = np.array([[q.x - max(q.w, q.d) / 2, q.z - max(q.w, q.d) / 2, q.x + max(q.w, q.d) / 2, q.z + max(q.w, q.d) / 2] for q in lots] + [[*focus, *focus]])
        s.x0, s.z0 = np.floor(b[:, :2].min(0) - OUT)
        x1, z1 = np.ceil(b[:, 2:].max(0) + OUT)
        s.X, s.Z = np.meshgrid(np.arange(s.x0 + C / 2, x1, C), np.arange(s.z0 + C / 2, z1, C))
        s.H = isle._at(isle.H, s.X, s.Z)
        gz, gx = np.gradient(blur(s.H, 3), C)
        s.steep = np.hypot(gx, gz)
        s.may = (s.H > .7) & (may(s.X, s.Z) if may else True)
        s.shut = np.zeros(s.X.shape, bool)            # something stands there
        s.way = np.zeros(s.X.shape, bool)             # somebody walks there
        s.road = np.zeros(s.X.shape, bool)
        for P, wide in roads: s.road |= deep_in(s.X, s.Z, Line(P, wide), 6.) > 0
        for t in taken: s.stands(*t)
        s.trees = [t[:2] for t in taken if t[2:5] == (1., 1., 0.)]
        s.off = [q.off(s.X, s.Z) for q in lots]
        for d in s.off: s.shut |= d <= 0
        for x, z, r in keep: s.way |= np.hypot(s.X - x, s.Z - z) < r
        s.way |= s.road
        s.laid, s.said = [], []                       # what has been set out: (kind, x, z, turn, broad, deep)
        s.fenced = [np.array(q, float) for q in fenced]      # fences that stand there already: (from, to)
        s.rail, s.room, s.rim, s.side = {}, {}, {}, {}      # of each farm: its fence's pieces, the squares of its yard, the yard's outline, where the yard lies as seen from the house
        s._households()

    def stands(s, x, z, w, d, a, more=0.):
        s.shut |= deep_in(s.X, s.Z, Box(x, z, w + more * 2, d + more * 2, float(np.degrees(a))), 4.) > 0

    def cell(s, x, z): return np.clip(((np.asarray(z) - s.z0) / C).astype(int), 0, s.X.shape[0] - 1), np.clip(((np.asarray(x) - s.x0) / C).astype(int), 0, s.X.shape[1] - 1)

    # ---- whose ground

    def _households(s):
        """Each home with the outhouses nearest it; an outhouse far from all homes keeps a yard of its own."""
        homes = [i for i, q in enumerate(s.lots) if q.role in ('home', 'hall')]
        s.of = {i: [i] for i in homes}
        for i, q in enumerate(s.lots):
            if i in s.of or q.role in ('none', 'church', 'boats'): continue
            d = [(float(s.lots[h].off(q.x, q.z)) - min(q.w, q.d) / 2, h) for h in homes]
            if d and min(d)[0] < 17: s.of[min(d)[1]].append(i)
            else: s.of[i] = [i]
        reach = np.full(s.X.shape, 99.)
        s.own = np.full(s.X.shape, -1)
        for h, L in s.of.items():
            d = np.min([s.off[i] for i in L], 0)
            m = d < reach
            s.own[m], reach[m] = h, d[m]
        for i, q in enumerate(s.lots):                # the ground close by a church or a boathouse is nobody's yard
            if q.role in ('church', 'boats', 'none'): s.own[s.off[i] < np.minimum(reach, 5.)] = -1
        s.own[reach > 13] = -1
        s.near = reach

    # ---- how people walk

    def ways(s, roads=True):
        """From every door to the middle of the place, or to the nearest road, and from a home's door to its outhouses: round what stands there and by the ways already trodden. Kept clear for good."""
        k = 2
        X, Z = s.X[k // 2::k, k // 2::k], s.Z[k // 2::k, k // 2::k]
        n, m = X.shape
        worn = s.isle.worn(X, Z)
        tight = np.minimum(far_from(s.shut, 8)[k // 2::k, k // 2::k] * C, 2.)
        shut = (tight < .45) | (s.H[k // 2::k, k // 2::k] < .5)
        dear = (1 + 1.5 * (1 - np.clip(worn, 0, 1))) * (1 + 1.2 * ss(1.2, .5, tight)) + 6 * np.maximum(0, s.steep[k // 2::k, k // 2::k] - .3)
        at = lambda x, z: (int(np.clip((z - s.z0) / (C * k), 1, n - 2)), int(np.clip((x - s.x0) / (C * k), 1, m - 2)))
        D = [(i, d) for i, q in enumerate(s.lots) for d in q.doors]
        for _, (x, z, a) in D:                        # one gets out of every door
            for t in np.arange(.2, 1.9, .25):
                c = at(x + np.sin(a) * t, z + np.cos(a) * t)
                shut[c] = False
        def spread(start, stop=None, most=1e9):
            best, came, heap = {c: 0. for c in start}, {}, [(0., c) for c in start]
            heapq.heapify(heap)
            left = set(stop or ())
            while heap:
                g, c = heapq.heappop(heap)
                if g > best[c] + 1e-9: continue
                left.discard(c)
                if stop and not left or g > most: break
                for dj, di, L in ((0, 1, 1), (1, 0, 1), (0, -1, 1), (-1, 0, 1), (1, 1, 1.42), (1, -1, 1.42), (-1, 1, 1.42), (-1, -1, 1.42)):
                    e = c[0] + dj, c[1] + di
                    if not (0 < e[0] < n - 1 and 0 < e[1] < m - 1) or shut[e]: continue
                    if L > 1 and (shut[c[0] + dj, c[1]] or shut[c[0], c[1] + di]): continue
                    t = g + L * dear[e]
                    if t < best.get(e, 1e18):
                        best[e], came[e] = t, c
                        heapq.heappush(heap, (t, e))
            return best, came
        def back(c, came):
            P = [c]
            while c in came: c = came[c]; P.append(c)
            P = np.array([(s.x0 + (i + .5) * C * k, s.z0 + (j + .5) * C * k) for j, i in P])
            if len(P) > 6: P = np.array([np.convolve(np.pad(P[:, q], 3, mode='edge'), np.ones(7) / 7, 'valid') for q in (0, 1)]).T
            return P
        out = lambda d, t=1.5: at(d[0] + np.sin(d[2]) * t, d[1] + np.cos(d[2]) * t)
        start = [at(*s.focus)]
        shut[start[0][0] - 2:start[0][0] + 3, start[0][1] - 2:start[0][1] + 3] = False
        r = s.road[k // 2::k, k // 2::k]
        if roads and r.any(): start += [tuple(c) for c in np.argwhere(r & ~shut)]
        s.paths = []
        _, came = spread(start, [out(d) for _, d in D])
        for i, d in D:
            c = out(d)
            if c not in came and c not in start:
                if s.lots[i].role != 'none': s.said.append(f'no way from the door of {s.lots[i].id} at {d[0]:.0f}, {d[1]:.0f}')
                continue
            P = np.vstack([[d[:2]], back(c, came)])
            s.paths.append((P, 'main' if s.lots[i].role in ('home', 'hall', 'smithy', 'church') else 'side'))
        for h, L in s.of.items():                     # and about the yard
            if len(L) < 2 or not s.lots[h].doors: continue
            d = s.lots[h].doors[0]
            stop = [out(e) for i in L[1:] for e in s.lots[i].doors[:1]]
            if not stop: continue
            _, came = spread([out(d)], stop, 120.)
            for i in L[1:]:
                for e in s.lots[i].doors[:1]:
                    if out(e) in came: s.paths.append((np.vstack([[e[:2]], back(out(e), came)]), 'yard'))
        for P, kind in s.paths:
            D_ = s.close(P)
            s.way |= D_ < {'main': .95, 'side': .8, 'yard': .75}[kind]
        for i, (x, z, a) in D:                        # and nothing before a door
            m = np.array((x, z)) + 1.0 * np.array((np.sin(a), np.cos(a)))
            s.way |= deep_in(s.X, s.Z, Box(m[0], m[1], 1.7, 2.6, float(np.degrees(a))), 4.) > 0

    def close(s, P, reach=3.):
        """Metres from every square to a line, those further than reach left at 99."""
        out = np.full(s.X.shape, 99.)
        for a, b in zip(P, P[1:]):
            j0, i0 = s.cell(min(a[0], b[0]) - reach, min(a[1], b[1]) - reach)
            j1, i1 = s.cell(max(a[0], b[0]) + reach, max(a[1], b[1]) + reach)
            q = slice(int(j0), int(j1) + 1), slice(int(i0), int(i1) + 1)
            e = np.subtract(b, a)
            t = np.clip(((s.X[q] - a[0]) * e[0] + (s.Z[q] - a[1]) * e[1]) / max(1e-9, e @ e), 0, 1)
            out[q] = np.minimum(out[q], np.hypot(s.X[q] - a[0] - e[0] * t, s.Z[q] - a[1] - e[1] * t))
        return out

    # ---- room

    def fits(s, X, Z, A, W, D, pad=0., back=None, steep=.42):
        """Of the places (X, Z), turned A, those with room for a thing W by D and pad metres round it. back: how much behind it, if not pad."""
        back = pad if back is None else back
        u, v = np.meshgrid(np.linspace(-W / 2 - pad, W / 2 + pad, max(2, int(np.ceil((W + 2 * pad) / .24)) + 1)), np.linspace(-D / 2 - back, D / 2 + pad, max(2, int(np.ceil((D + pad + back) / .24)) + 1)))
        u, v = u.ravel(), v.ravel()
        X, Z, A = (np.asarray(q, float)[:, None] for q in (X, Z, A))
        c = s.cell(X + u * np.cos(A) + v * np.sin(A), Z + v * np.cos(A) - u * np.sin(A))
        inside = (np.abs(u) <= W / 2 + .01) & (np.abs(v) <= D / 2 + .01)
        return s.may[c].all(1) & ~s.shut[c].any(1) & ~s.way[c][:, inside].any(1) & (s.steep[c].mean(1) < steep) & (np.ptp(s.H[c], axis=1) < .5 + .16 * max(W, D))

    def set(s, k, x, z, a, W, D, items, shut=True):
        """Lays out a feature whose middle is x, z."""
        for n, u, v, t, size in items:
            if not s.isle.there(n): continue
            q = spun(u, v - D / 2, a)
            s.thing(n, x + q[0], z + q[1], a + np.radians(t), size)
        if shut: s.stands(x, z, W, D, a)
        s.laid.append((k, x, z, a, W, D))

    def thing(s, n, x, z, a=0., size=1.):
        """One thing by the middle of its outline (some shapes have theirs beside it)."""
        b = s.isle.box(n)
        q = spun((b[0] + b[1]) / 2 * size, (b[2] + b[3]) / 2 * size, a) if not n.startswith(TREE) else (0, 0)
        s.put_(n, float(x - q[0]), float(z - q[1]), float(np.degrees(a)), size)

    # ---- where it is liked best

    def by_wall(s, k, h, where, lots=None, door=None):
        """Against a wall of the home, or of one of lots: where, as in CRAFT. door: how far from the door it is liked. Whether it found a place."""
        W, D, items = feature(k, s.r, s.lots[h].rich < .25)
        best, at = -1e9, None
        for i in lots or [h]:
            q = s.lots[i]
            main = q.doors[0] if q.doors else (q.x, q.z + q.d / 2, q.a)
            for side, m, a, long in q.sides():
                turn = abs((a - main[2] + np.pi) % (2 * np.pi) - np.pi)
                face = 'front' if turn < .8 else 'back' if turn > 2.3 else 'gable'
                if long < W * .55 or face == 'front' and k in ('hay', 'dung', 'sty', 'privy', 'hens', 'shed', 'coal') and where == 'back': continue
                t = np.arange(-long / 2 + W / 2 + .1, long / 2 - W / 2 - .1 + 1e-6, .3) if long > W + .3 else np.array([0.])
                e = np.array(spun(1, 0, a)), np.array(spun(0, 1, a))
                P = m + t[:, None] * e[0] + (.16 + D / 2) * e[1]
                ok = s.fits(P[:, 0], P[:, 1], np.full(len(t), a), W, D, .12, 0.)
                if not ok.any(): continue
                like = np.zeros(len(t)) + s.r.uniform(0, .5, len(t))
                if where in ('front', 'gable', 'back'): like += {'front': (2, .6, -1), 'gable': (.4, 2, 1.2), 'back': (-1, 1.2, 2)}[where][('front', 'gable', 'back').index(face)]
                if where == 'corner': like += 1.6 * ss(1.6, .3, long / 2 - np.abs(t) - W / 2) + (.6 if face != 'back' else 0)
                if where == 'shed' and i != h: like += 1.
                if k in ('bench', 'flowers', 'skeps', 'bed'): like += .9 * np.cos(a)      # in the sun
                if k in ('wood', 'stack', 'woodshed'): like += .5 * (face == 'gable') - .4 * np.cos(a)
                if door is not None: like -= .5 * np.abs(np.hypot(P[:, 0] - main[0], P[:, 1] - main[1]) - door - W / 2)
                like[~ok] = -1e9
                n = int(np.argmax(like))
                if like[n] > best: best, at = like[n], (float(P[n, 0]), float(P[n, 1]), a)
        if at is None: return None
        s.set(k, *at, W, D, items)
        return at

    def free(s, k, h, where='near', by=None, pad=1.1, room=1.3, reach=9., turn=None):
        """Standing free in the yard. by: (x, z, how far): near that."""
        W, D, items = feature(k, s.r, s.lots[h].rich < .25)
        q = s.lots[h]
        c = np.argwhere((s.own[::3, ::3] == h) & (s.near[::3, ::3] > room) & (s.near[::3, ::3] < reach + D) & s.may[::3, ::3] & ~s.way[::3, ::3] & ~s.shut[::3, ::3] & (s.room[h][::3, ::3] | (where == 'out')))
        if not len(c): return None
        c = c[s.r.permutation(len(c))[:900]] * 3
        X, Z = s.X[c[:, 0], c[:, 1]], s.Z[c[:, 0], c[:, 1]]
        main = q.doors[0] if q.doors else (q.x, q.z, q.a)
        A = np.full(len(X), q.a) + s.r.choice((0, np.pi / 2, np.pi, -np.pi / 2), len(X)) + s.r.normal(0, .12, len(X)) if turn is None else turn(X, Z)
        ok = s.fits(X, Z, A, W, D, pad)
        if not ok.any(): return None
        to = s.focus - (q.x, q.z)
        to = to / max(1e-6, np.hypot(*to))
        seen = ((X - q.x) * to[0] + (Z - q.z) * to[1]) / 8.
        d = s.near[c[:, 0], c[:, 1]]
        like = s.r.uniform(0, .6, len(X)) - .16 * d
        if where == 'near': like += .8 * np.clip(seen, -1, 1)
        else: like += -1.1 * np.clip(seen, -1.4, 1) + .07 * np.hypot(X - main[0], Z - main[1])
        if by: like -= .45 * np.abs(np.hypot(X - by[0], Z - by[1]) - by[2])
        for o in s.laid: like -= .5 * (o[0] == k) * ss(14, 4, np.hypot(X - o[1], Z - o[2]))
        # it stands with its back to a wall, a fence or the wild, its face to where one walks
        face = s.focus - np.stack([X, Z], 1)
        like += .35 * (np.sin(A) * face[:, 0] + np.cos(A) * face[:, 1]) / np.maximum(1, np.hypot(*face.T))
        like[~ok] = -1e9
        n = int(np.argmax(like))
        s.set(k, float(X[n]), float(Z[n]), float(A[n]), W, D, items)
        return float(X[n]), float(Z[n]), float(A[n])

    # ---- the yard as a room

    def rooms(s):
        """Each farm's yard: before the door if there is room for it there, else behind the house, as far as its own ground goes."""
        for h, L in s.of.items():
            q, r = s.lots[h], s.r
            cx, cz = np.mean([s.lots[i].x for i in L]), np.mean([s.lots[i].z for i in L])
            d = np.min([s.off[i] for i in L], 0)
            door = q.doors[0] if q.doors else (q.x, q.z, q.a)
            face = door[2]
            t = np.arange(.5, 9., .5)
            c = s.cell(door[0] + np.sin(face) * t, door[1] + np.cos(face) * t)
            if s.road[c].any() and t[int(np.argmax(s.road[c]))] < 6.5: face += np.pi      # the street runs by the door
            s.side[h] = face
            T = np.linspace(-np.pi, np.pi, 72, endpoint=False)
            R = np.arange(0, 34, .25)
            m = 2.5 + 5.2 * np.clip(np.cos(T - face), 0, 1) ** .8 + 1.2 * (q.rich > .5)
            c = s.cell(cx + np.sin(T)[:, None] * R, cz + np.cos(T)[:, None] * R)
            mine = (d[c] < m[:, None]) & ((s.own[c] == h) | (d[c] < .5)) & s.may[c] & ~s.road[c]
            mine |= d[c] <= 0
            far = np.array([R[np.flatnonzero(v)[-1]] if v.any() else 2. for v in mine])
            far = np.convolve(np.r_[far[-4:], far, far[:4]], np.ones(9) / 9, 'valid')
            far += .35 * np.convolve(r.normal(0, 1, 76), np.ones(5) / 2.2, 'valid')
            for i in L: far = np.maximum(far, [next((v for v in R[::-1] if s.lots[i].off(cx + np.sin(a) * v, cz + np.cos(a) * v) <= 0), 0) + .0 for a in T])
            s.rim[h] = np.stack([cx + np.sin(T) * far, cz + np.cos(T) * far], 1), T
            A = np.arctan2(s.X - cx, s.Z - cz)
            s.room[h] = np.hypot(s.X - cx, s.Z - cz) < np.interp(A, np.r_[T, np.pi], np.r_[far, far[0]])

    def rails(s, h):
        """The yard's fence: on the sides one does not come from, two of them or three. What stands there already will do."""
        q, r = s.lots[h], s.r
        P, T = s.rim[h]
        old = [f for f in s.fenced if s.own[s.cell(*f.mean(0))] == h and s.near[s.cell(*f.mean(0))] < 9]
        s.rail[h] = old
        if len(old) > 5 or q.role in ('church', 'none', 'boats'): return
        come = min(s.paths, key=lambda p: np.hypot(*(p[0][0] - q.doors[0][:2])))[0] if s.paths and q.doors else None      # one comes in by the way from the door
        d = come[-1] if come is not None and np.hypot(*(come[-1] - (q.x, q.z))) > 4 else s.focus
        open_ = np.arctan2(d[0] - P[:, 0].mean(), d[1] - P[:, 1].mean())
        off = (T - open_ + np.pi) % (2 * np.pi) - np.pi                 # how far round from there
        side = r.choice((-1, 1))
        keep = (np.abs(off) > .75) if q.rich > .35 else (np.abs(off) > .6) & (off * side > 0) | (np.abs(off) > 2.4)
        kind = ('stone' if q.rich > .5 and r.random() < .55 else 'stakes' if q.rich > .7 else str(r.choice(('wattle', 'rail')))) if s.south else ('rail' if r.random() < .6 else 'wattle')
        i = np.argsort((T - open_) % (2 * np.pi))
        runs, L = [], []
        for j in i:
            if keep[j]: L.append(P[j])
            elif L: runs.append(L); L = []
        if L: runs.append(L)
        for L in runs:
            if len(L) > 3: s.rail[h] = s.rail[h] + s.fence(kind, L[::3] + ([L[-1]] if len(L) % 3 != 1 else []))
        s.said += [] if s.rail[h] else [f'no fence round {q.id}']

    def by_fence(s, k, h, pad=.15, door=None):
        """With its back to the yard's fence, inside it."""
        W, D, items = feature(k, s.r, s.lots[h].rich < .25)
        if not len(s.rail.get(h, ())): return None
        q = s.lots[h]
        F = np.array(s.rail[h], float)
        m, e = F.mean(1), F[:, 1] - F[:, 0]
        n = np.stack([-e[:, 1], e[:, 0]], 1) / np.hypot(*e.T)[:, None]
        t = np.array((q.x, q.z)) + 3 * np.array((np.sin(s.side[h]), np.cos(s.side[h]))) - m
        n *= np.sign((n * t).sum(1))[:, None]
        P = m + n * (.24 + D / 2)
        A = np.arctan2(n[:, 0], n[:, 1])
        ok = s.fits(P[:, 0], P[:, 1], A, W, D, pad, 0.)
        ok &= np.array([s.room[h][s.cell(*p)] or s.own[s.cell(*p)] == h for p in P])
        if not ok.any(): return None
        like = s.r.uniform(0, .8, len(P)) - .05 * s.near[s.cell(P[:, 0], P[:, 1])]
        c = (q.doors[0] if q.doors else (q.x, q.z))
        if k in ('sty', 'hay', 'dung', 'privy'): like += .06 * np.hypot(P[:, 0] - c[0], P[:, 1] - c[1])
        for o in s.laid: like -= .8 * (o[0] == k) * ss(14, 4, np.hypot(P[:, 0] - o[1], P[:, 1] - o[2])) + .25 * ss(5, 2.5, np.hypot(P[:, 0] - o[1], P[:, 1] - o[2]))
        like[~ok] = -1e9
        i = int(np.argmax(like))
        s.set(k, float(P[i, 0]), float(P[i, 1]), float(A[i]), W, D, items)
        return float(P[i, 0]), float(P[i, 1]), float(A[i])

    def edge(s, k, h, sheds=()):
        """Against the fence, else against a wall: of an outhouse first, then of the house where it is not seen first."""
        return s.by_fence(k, h) or (s.by_wall(k, h, 'back', [i for i in sheds if i != h]) if any(i != h for i in sheds) else None) or s.by_wall(k, h, 'back')

    # ---- fences

    def fence(s, kind, P, gaps=(), closed=False):
        """A fence through the points P, rounded as it goes, over the ground as it lies. gaps: (x, z, wide). Nothing of it stands on a way."""
        names, long, thick, high = FENCES[kind]
        P = run(P, closed, long * .985)
        n = []
        for a, b in zip(P, P[1:]):
            m = (a + b) / 2
            if any(np.hypot(m[0] - g[0], m[1] - g[1]) < g[2] / 2 + long / 2 - .35 for g in gaps): continue
            t = np.linspace(0, 1, 9)[:, None]
            c = s.cell(*(a + (b - a) * t).T)
            if s.way[c].any() or s.shut[c][2:7].any() or not s.may[c].all(): continue
            s.isle.panel(names[int(s.r.integers(len(names)))], a, b, long, thick, high)
            n.append(np.array([a, b]))
            s.shut |= s.close(np.array([a, b]), 1.) < thick + .06
        return n

    # ---- the garden

    def garden(s, h):
        """Beds of leeks, cabbage and beans within a fence, against the house where the sun is, else a step from it."""
        q, r = s.lots[h], s.r
        rich = q.rich
        kind = 'stakes' if rich > .8 and s.south else 'stone' if s.south and rich > .55 and r.random() < .6 else 'wattle'
        main = q.doors[0] if q.doors else (q.x, q.z + q.d / 2, q.a)
        sizes = [(9.4, 5.6), (7.8, 5.4), (6.6, 5.2), (5.6, 5.0), (7.2, 4.0), (4.6, 4.0), (3.9, 4.0)]
        for W, D in sizes[0 if rich > .5 else 1 if rich > .3 else 3:]:
            best, at = -1e9, None
            for side, m, a, long in q.sides():                         # one of its sides is the house
                if long < 3.5: continue
                e = np.array(spun(1, 0, a)), np.array(spun(0, 1, a))
                lim = max(0., long / 2 - min(W, long) / 2 + .8)
                t = np.arange(-lim, lim + .01, .4)
                P = m + t[:, None] * e[0] + (.3 + D / 2) * e[1]
                ok = s.fits(P[:, 0], P[:, 1], np.full(len(t), a), W, D, .7, 0., .3)
                if not ok.any(): continue
                front = abs((a - main[2] + np.pi) % (2 * np.pi) - np.pi) < .8
                like = 1.3 * np.cos(a) + .5 * (1 - np.abs(np.cos(a))) + .5 * front - .05 * np.hypot(P[:, 0] - main[0], P[:, 1] - main[1]) + r.uniform(0, .5, len(t))
                like[~ok] = -1e9
                n = int(np.argmax(like))
                if like[n] > best: best, at = like[n], (P[n], a, True)
            c = np.argwhere((s.own[::3, ::3] == h) & (s.near[::3, ::3] > D / 2 + 1.4) & (s.near[::3, ::3] < D / 2 + 6) & s.may[::3, ::3] & ~s.way[::3, ::3])
            if len(c):                                                 # or free, with a way between
                c = c[r.permutation(len(c))[:500]] * 3
                X, Z = s.X[c[:, 0], c[:, 1]], s.Z[c[:, 0], c[:, 1]]
                A = q.a + r.choice((0, np.pi / 2, np.pi, -np.pi / 2), len(X)) + r.normal(0, .1, len(X))
                ok = s.fits(X, Z, A, W, D, 1.0, None, .3)
                like = -.5 + .9 * np.cos(np.arctan2(X - q.x, Z - q.z)) - .06 * np.hypot(X - main[0], Z - main[1]) + r.uniform(0, .5, len(X)) - .22 * s.near[c[:, 0], c[:, 1]]
                like[~ok] = -1e9
                n = int(np.argmax(like))
                if like[n] > best: best, at = like[n], (np.array((X[n], Z[n])), float(A[n]), False)
            if at is not None: break
        else: return None
        m, a, wall = at
        w = lambda u, v: np.array(m) + np.array(spun(u, v, a))         # its own directions, v = -D / 2 at the house
        # its outline: never square, never quite the same on both sides
        j = lambda k: float(r.uniform(-k, k))
        L = [w(-W / 2 + j(.15), -D / 2 - (.12 if wall else 0)), w(-W / 2 - .25 + j(.25), j(.6)), w(-W / 2 + .35 + j(.3), D / 2 - .2 + j(.2)), w(j(W * .2), D / 2 + .25 + j(.25)), w(W / 2 - .35 + j(.3), D / 2 - .15 + j(.25)), w(W / 2 + .25 + j(.25), j(.6)), w(W / 2 + j(.15), -D / 2 - (.12 if wall else 0))]
        door = np.array(main[:2])
        g = min([w(-W / 2, -D * .18), w(W / 2, -D * .18), w(-W * .2, D / 2 + .1), w(W * .2, D / 2 + .1)], key=lambda p: np.hypot(*(p - door)) + 3 * s.way[s.cell(*p)])      # its gate, where one comes from the door
        if not wall: L += [w(j(W * .2), -D / 2 - .3 + j(.2))]
        # the beds, side by side with a step between
        beds, u = [], -W / 2 + .55
        while u < W / 2 - 1.2:
            left = W / 2 - .45 - u
            n = str(r.choice(('kitchenPlot', 'city_plot_1', 'city_plot_2', 'city_plot_3'))) if D > 4.8 and left > 2.4 and s.isle.there('city_plot_1') else 'kitchenPlot'
            b = s.isle.box(n)
            wide, deep = b[1] - b[0], b[3] - b[2]
            if wide > left: break
            if deep > D - .9: break
            v = -D / 2 + .55 + deep / 2 + float(r.uniform(0, max(0, D - 1.1 - deep)))
            p = w(u + wide / 2, v)
            if np.hypot(*(p - g)) > .9 + min(wide, deep) / 2: beds.append((n, p, a + np.radians(180 * int(r.integers(2)) + j(3))))
            u += wide + float(r.uniform(.45, .75))
        s.isle.paint('earth', Box(*m, W - .9, D - .7, float(np.degrees(a))), 1.2, .55)
        for n, p, t in beds: s.thing(n, *p, t)
        s.fence(kind, L, [(*g, 1.5)], not wall)
        s.stands(*m, W, D, a, .1)
        s.way |= (s.close(np.array([g, g + (g - m) * .35])) < .6)
        s.laid.append(('garden', *m, a, W, D))
        # a currant bush in a corner, flowers and high grass along the foot of the fence, on both sides
        for u, v in ((-W / 2 + .7, D / 2 - .8), (W / 2 - .7, D / 2 - .8)):
            p = w(u, v)
            if all(np.hypot(*(p - b[1])) > 1.9 for b in beds) and np.hypot(*(p - g)) > 1.4: s.thing(str(r.choice(('bush_1', 'bush_3', 'wildHerbs_1', 'wildHerbs_2'))), *p, j(3), .7)
        for a_, b_ in zip(L, L[1:]):
            for t in np.arange(.2, .95, .8 / max(1., np.hypot(*(b_ - a_)))):
                p = a_ + (b_ - a_) * t
                o = (p - m) / max(.1, np.hypot(*(p - m)))
                p = p + o * float(r.uniform(.3, .55))
                if r.random() < .55 and np.hypot(*(p - g)) > 1.2 and not s.way[s.cell(*p)] and not (s.near[s.cell(*p)] < .7): s.plant(str(r.choice(('tallGrass_1', 'tallGrass_2', 'flower_0', 'flower_1', 'flower_2', 'wildHerbs_3', 'tallGrass_3'))), *p)
        return m

    def plant(s, n, x, z, size=None):
        if s.isle.there(n): s.put_(n, float(x), float(z), float(s.r.uniform(0, 360)), float(s.r.uniform(.8, 1.15)) if size is None else size)

    # ---- a yard, whole

    def yard(s, h):
        q, r = s.lots[h], s.r
        L = s.of[h]
        home = q.role in ('home', 'hall')
        craft = q.what if q.what in CRAFT else ''
        out = [i for i in L if i != h]
        sheds = out or [h]
        for i in L:
            if s.lots[i].role == 'smithy' and craft != 'smith': sheds, craft = [i], 'smith'
        if home:
            for d in q.doors[:1]: s.doorstone(d)
            s.by_wall('bench', h, 'front', door=1.0)
            if r.random() < .2 + q.rich * .9 or q.w * q.d > 60: s.garden(h)
            elif r.random() < .8: s.by_wall('bed', h, 'gable')
            k = 'stack' if r.random() < .55 else 'woodshed' if q.rich > .4 else 'wood'      # the winter's wood, under the eaves
            wood = s.by_wall(k, h, 'gable') or s.by_wall('stack', h, 'back') or s.by_wall('wood', h, 'back')
            if wood: s.free('chop', h, 'near', by=(wood[0], wood[1], 2.4), pad=.5, room=.8)
            if q.rich > .35 and len(out) < 2 and r.random() < .75: s.by_wall('shed', h, 'back', L)          # a lean-to
        s.rails(h)
        for k, where, often in CRAFT[craft]:
            if r.random() > often or k in ('hens', 'sty') and not home: continue
            if k == 'boat' and not s.isle.by_sea(q.x, q.z, 60.): continue
            if where == 'shed': s.by_wall(k, h, 'shed', sheds, door=1.4)
            elif where == 'edge': s.edge(k, h, L)
            elif where == 'open': s.free(k, h, 'near', pad=.9, room=1.6) or s.edge(k, h, L)
            else: s.by_wall(k, h, where)
        for i in L:
            if s.lots[i].role == 'byre':
                s.by_wall('trough', h, 'shed', [i], door=1.)
                s.by_wall('dung', h, 'back', [i])
                s.by_wall('tools', h, 'shed', [i], door=1.2)
                if craft != 'farmer' and r.random() < .7: s.edge('hay', h, L)
            if s.lots[i].role == 'store' and r.random() < .7: s.by_wall('goods', h, 'shed', [i], door=.8)
        if home:
            s.tree(h)
            for _ in range(1 + (q.w > 9) + (q.rich > .5)): s.by_wall('wallbed', h, 'front', door=2.) if r.random() < .8 else None
            if q.rich > .2 and r.random() < .5: s.edge('skeps', h, L)
            if craft != 'weaver' and r.random() < .55: s.free('wash', h, 'near', pad=.7, room=1.5) or s.edge('wash', h, L)
            if s.south and r.random() < .5: s.edge('privy', h, L)
            if r.random() < .6: s.by_wall('tools', h, 'gable')
            if r.random() < .85: s.by_wall('rain', h, 'corner')
            if r.random() < .5: s.by_wall('goods', h, 'corner')

    def doorstone(s, d):
        """Flat stones before a door, the largest where the foot falls first."""
        x, z = d[0] + np.sin(d[2]) * .92, d[1] + np.cos(d[2]) * .92
        c = s.cell(x, z)
        n = str(s.r.choice(('doorStones_1', 'doorStones_2')))
        if s.may[c] and s.isle.there(n): s.put_(n, float(x), float(z), float(np.degrees(d[2])), 1.)

    def tree(s, h):
        """One old tree is kept in each yard, off the gable, a bench under it where there is room and the people have time to sit."""
        q, r = s.lots[h], s.r
        if s.trees_near(h): return
        for n, size, crown in ([('elm_1', .72, 4.2), ('oak_2', .66, 3.6), ('birch_1', .95, 2.1), ('elm_2', .74, 4.2), ('birch_3', .92, 2.1)] if s.south else [('birch_1', 1., 2.2), ('elm_1', .7, 4.1), ('birch_2', .95, 2.2), ('birch_3', 1., 2.2), ('oak_2', .62, 3.4)])[int(r.integers(5)):] + [('birch_1', .8, 1.8), ('birch_3', .72, 1.6)]:
            c = np.argwhere((s.own[::3, ::3] == h) & (s.near[::3, ::3] > crown * .72 + .3) & (s.near[::3, ::3] < crown + 6) & s.may[::3, ::3])
            if not len(c): continue
            c = c[r.permutation(len(c))[:700]] * 3
            X, Z = s.X[c[:, 0], c[:, 1]], s.Z[c[:, 0], c[:, 1]]
            ok = s.fits(X, Z, np.zeros(len(X)), .9, .9, .8)
            u, v = spun(X - q.x, Z - q.z, -q.a)
            like = r.uniform(0, .5, len(X)) - .08 * s.near[c[:, 0], c[:, 1]] + .7 * (np.abs(u) > q.w / 2) + .5 * s.room[h][c[:, 0], c[:, 1]]
            for o in s.laid: like -= 3. * (o[0] == 'tree') * ss(14, 6, np.hypot(X - o[1], Z - o[2])) + 1.2 * (o[0] in ('garden', 'cloths', 'wash', 'skeps')) * (np.hypot(X - o[1], Z - o[2]) < max(o[4], o[5]) / 2 + crown * .6) * (Z > o[2])
            like[~ok] = -1e9
            if not ok.any(): continue
            k = int(np.argmax(like))
            x, z = float(X[k]), float(Z[k])
            s.put_(n, x, z, float(r.uniform(0, 360)), size * float(r.uniform(.94, 1.08)))
            seat = q.rich > .5 and r.random() < .6 and s.isle.there('treeBench_1') and s.fits([x], [z], [0.], 2.9, 2.9, .75)[0]
            if seat: s.put_('treeBench_1', x, z, float(np.degrees(np.arctan2(q.x - x, q.z - z))) - 90., 1.)
            w = 3. if seat else .9
            s.stands(x, z, w, w, 0.)
            s.laid.append(('tree', x, z, 0., w, w))
            for _ in range(6):
                a, d = r.uniform(0, 6.28), r.uniform(.6, 1.1) if seat else r.uniform(.6, 1.6)
                p = x + d * np.cos(a), z + d * np.sin(a)
                if not s.way[s.cell(*p)] and s.may[s.cell(*p)]: s.plant(str(r.choice(('flower_0', 'flower_1', 'flower_2', 'tallGrass_2', 'fern_1'))), *p)
            return

    def trees_near(s, h):
        """Whether a tree stands in the yard already."""
        return any(s.near[s.cell(x, z)] < 7 and s.own[s.cell(x, z)] == h for x, z in s.trees)

    def foot(s):
        """What grows along the foot of the walls where nobody walks: flowers and herbs in the sun, nettles, ferns and high grass behind."""
        r = s.r
        for i, q in enumerate(s.lots):
            if q.role == 'none': continue
            for side, m, a, long in q.sides():
                sun = np.cos(a)
                e = np.array(spun(1, 0, a)), np.array(spun(0, 1, a))
                t = -long / 2 + .5
                while t < long / 2 - .3:
                    p = m + e[0] * t + e[1] * float(r.uniform(.62, .9))
                    c = s.cell(*p)
                    step = float(r.uniform(.7, 1.5))
                    if s.may[c] and not s.way[c] and s.fits([p[0]], [p[1]], [a], .7, .5, 0., 0., .6)[0] and r.random() < .72:
                        end = min(t + long / 2, long / 2 - t)
                        if end < 1.1 and r.random() < .4: s.plant(str(r.choice(('bush_1', 'bush_2', 'bush_3'))), *(p + e[1] * .25), .8)
                        else: s.plant(str(r.choice(('flower_0', 'flower_1', 'flower_2', 'flower_1', 'wildHerbs_1', 'wildHerbs_2', 'tallGrass_2') if sun > -.3 else ('fern_1', 'fern_2', 'fern_3', 'tallGrass_1', 'tallGrass_3', 'wildHerbs_3', 'tallGrass_2'))), *p)
                    t += step

    def tread(s):
        """The earth is bare where they walk and work, worn thin at the ends and broad before the doors."""
        for P, kind in s.paths:
            wide, much = {'main': (1.15, .86), 'side': (.85, .72), 'yard': (.75, .66)}[kind]
            if len(P) > 2: s.isle.paint('earth', Line([tuple(p) for p in P[::3]] + [tuple(P[-1])], wide), .9, much)
        for i, q in enumerate(s.lots):
            for x, z, a in q.doors:
                k = 1.0 if q.role in ('home', 'hall', 'smithy') else .7
                s.isle.paint('earth', (x + np.sin(a) * 1.1, z + np.cos(a) * 1.1, 1.5 * k), 1.3, .9)
        for i, q in enumerate(s.lots):                # and along the wall the door is in
            if q.role in ('none', 'church') or not q.doors: continue
            x, z, a = q.doors[0]
            u = spun(x - q.x, z - q.z, -a)[0]
            long = q.w if abs(np.cos(a - q.a)) > .7 else q.d
            m = (q.x, q.z) + np.array(spun(u * .5, (q.d if long == q.w else q.w) / 2 + .7, a))
            s.isle.paint('earth', Box(*m, long * .72, 1.5, float(np.degrees(a))), 1.4, .62)
        for k, x, z, a, W, D in s.laid:
            if k in ('bench', 'flowers', 'garden', 'tree', 'skeps', 'bed', 'cloths', 'log', 'wallbed', 'wash', 'tools'): continue
            how = .85 if k in ('chop', 'vats', 'trough', 'hens', 'dung', 'coal', 'grind', 'sty') else .5
            s.isle.paint('earth', Box(x, z, W + .5, D + .7, float(np.degrees(a))), 1.3, how)
            if k == 'coal': s.isle.paint('ash', (x, z, 1.5), 1.4, .8)
            if k == 'chop': s.isle.paint('ash', (x, z, .9), 1.2, .15)

    def grass(s):
        """Cropped short in the yard and about the middle of the place, tall outside the fence and along its foot."""
        M = np.zeros(s.X.shape)
        for h, m in s.room.items(): M = np.maximum(M, m * 1.)
        M = np.maximum(M, ss(17, 11, np.hypot(s.X - s.focus[0], s.Z - s.focus[1])))
        M = blur(M, 3) * .52
        U = np.zeros(s.X.shape)
        for h, L in s.rail.items():
            for a, b in L: U = np.maximum(U, ss(.9, .25, s.close(np.array([a, b]), 1.2)))
        s.isle.mow(s.X, s.Z, M * (1 - U), U * .34)
        r = s.r
        for h, L in s.rail.items():
            for a, b in L:
                e = (b - a) / max(.1, np.hypot(*(b - a)))
                for t in np.arange(.15, 1, .34):
                    if r.random() > .62: continue
                    p = a + (b - a) * t + np.array((-e[1], e[0])) * r.choice((-1, 1)) * r.uniform(.22, .5)
                    c = s.cell(*p)
                    if not s.way[c] and s.may[c] and s.near[c] > .5: s.plant(str(r.choice(('tallGrass_1', 'tallGrass_2', 'tallGrass_3', 'tallGrass_1', 'wildHerbs_3', 'flower_1', 'fern_2'))), *p)

    def all(s, roads=True):
        s.ways(roads)
        s.rooms()
        for h in sorted(s.of, key=lambda h: -s.lots[h].rich): s.yard(h)
        s.foot()
        s.tread()
        s.grass()
        return s

    def told(s, name):
        n = {}
        for q in s.laid: n[q[0]] = n.get(q[0], 0) + 1
        print(f'  {name}: {len(s.of)} yards, {sum(len(v) for v in s.rail.values())} lengths of fence;', ', '.join(f'{v} {k}' for k, v in sorted(n.items(), key=lambda q: -q[1])) + (';  ' + '; '.join(s.said) if s.said else ''))


TREE = ('birch', 'elm', 'oak', 'pine', 'apple', 'rowan')


# ---------------------------------------------------------------- the islands of made waters

def _there(s, n): return n in s.w.stock.shapes
def _box(s, n): return s.w.stock.box(n)
def _by_sea(s, x, z, r): return float(s._at(s.C, np.array([x]), np.array([z]))[0]) < r


def _worn(s, x, z):
    """How trodden it is there already."""
    out = np.zeros(x.shape)
    for P, wide, kind, w in s.roads: out = np.maximum(out, ss(1., 0, near_line(x, z, P[::2], wide / 2 + 2)[0] - wide / 2))
    return out


def _panel(s, n, a, b, long, thick, high):
    """One piece of a fence from a to b, laid when the ground is as it will be."""
    s.todo.append(('panel', n, np.array(a, float), np.array(b, float), long, thick, high))


def _lay_panel(s, n, a, b, long, thick, high):
    ya, yb, e = s.y(*a), s.y(*b), b - a
    k = float(np.linalg.norm(e))
    u = e / k
    s.w.row(n, (u[0] * k / long * 1.02, (yb - ya) / long * 1.02, u[1] * k / long * 1.02, 0, 1, 0, -u[1], 0, u[0]), (float(a[0] + b[0]) / 2, (ya + yb) / 2, float(a[1] + b[1]) / 2), [float(s.w.rng.uniform(.86, .98))] * 3)
    s.w.walls.append([*[round(float(v), 3) for v in (*a, *b)], thick, round(max(ya, yb) + high, 3), round(min(ya, yb) - 1, 3), 1. if high < 1.2 else 0.])


def _mow(s, X, Z, short, tall):
    """How short the grass is kept (0 to 1) and how much taller it stands, on squares of a yard's own."""
    if not hasattr(s, 'mown'): s.mown = []
    s.mown.append((X[0, 0], Z[0, 0], X[0, 1] - X[0, 0], short, tall))


def mown(A, x, z, L):
    """Lays what mow() said into the picture that tells the grass how to stand (0: shade, which it grows tall in; 1: bare)."""
    for x0, z0, c, short, tall in L:
        u, v = (x - x0) / c, (z - z0) / c
        m = (u > 0) & (v > 0) & (u < short.shape[1] - 1) & (v < short.shape[0] - 1)
        if not m.any(): continue
        A[..., 1][m] = np.maximum(A[..., 1][m], 255 * bil(short, u[m], v[m]))
        A[..., 0][m] = np.maximum(A[..., 0][m], 255 * bil(tall, u[m], v[m]))


Isle.there, Isle.box, Isle.by_sea, Isle.worn, Isle.panel, Isle._panel = _there, _box, _by_sea, _worn, _panel, _lay_panel
Isle.mow = _mow


def setter(p):
    """How a thing is set down: what home water has goes the way of all things (Isle.put); the city's own pieces bring what stops one with them (south_kit.piece)."""
    import south_kit as kit
    if not hasattr(Isle, '_piece'): Isle._piece = lambda s, n, x, z, a, place: kit.piece(s.w, s, n, x, z, None, a, place)
    def put(n, x, z, turn=0., size=1.):
        l = p.isle
        if n.startswith('city_'): l.todo.append(('piece', n, x, z, float(np.radians(turn)), p))
        else: p.put(n, round(x, 3), round(z, 3), round(turn, 1), round(size, 3))
    return put


def of_place(p):
    """The houses of a made place as the rules see them."""
    out = []
    for B, x, z, y, a, _, o in p.lots:
        D = [(*np.add((x, z), spun(d['x'], d['z'], a)), a + (d.get('a') or 0.)) for d in B.get('doors') or [B['door']]]
        out.append(Lot(o.get('kit') or B['id'], x, z, B['w'], B['d'], a, D, o.get('what') or B.get('what') or '', y))
    return out


def dress(p, seed=None, south=True):
    """All the yards of a place in a made water."""
    l, lots = p.isle, of_place(p)
    x0, x1, z0, z1 = (f(getattr(q, k) for q in lots) + e for f, k, e in ((min, 'x', -OUT - 12), (max, 'x', OUT + 12), (min, 'z', -OUT - 12), (max, 'z', OUT + 12)))
    here = lambda x, z: x0 < x < x1 and z0 < z < z1
    roads = [(P[:, :2][::2], wide) for P, wide, kind, w in l.roads if any(here(*q[:2]) for q in P[::4])]
    taken, keep = [], []
    gone = {id(q) for q in l.ghosts}
    for q in l.todo + l.late:
        if id(q) in gone: continue
        if q[0] == 'set' and here(q[2], q[3]) and not q[1].startswith(SOFT):
            b = l.box(q[1])
            if q[1].startswith(TREE): taken.append((q[2], q[3], 1., 1., 0.))
            else:
                m = spun((b[0] + b[1]) / 2 * q[5], (b[2] + b[3]) / 2 * q[5], q[4])
                taken.append((q[2] + m[0], q[3] + m[1], (b[1] - b[0]) * q[5], (b[3] - b[2]) * q[5], q[4]))
                if q[1] in ('campfire_base', 'well') or q[1].startswith('stall'): keep.append((q[2], q[3], 3.6 if q[1] == 'campfire_base' else 2.4))
        elif q[0] == 'piece' and here(q[2], q[3]):
            b = l.box(q[1])
            taken.append((q[2], q[3], b[1] - b[0], b[3] - b[2], q[4]))
    fields = [Box(f[0], f[1], f[2] + 1.5, f[3] + 1.5, float(np.degrees(f[5])) if len(f) > 5 else 0.) for f in l.fields if here(f[0], f[1])] + getattr(l, 'hops', [])
    def may(X, Z):
        m = np.ones(X.shape, bool)
        for f in fields: m &= deep_in(X, Z, f, 6.) < 0
        for q in l.lakes: m &= np.hypot(X - q['x'], Z - q['z']) > q['r'] + 1.5
        for q in l.rivers: m &= near_line(X, Z, along(np.array([v[:2] for v in q['pts']], float), .5), 8.)[0] > 2.6
        return m
    others = [q for q in l.lots if q[5] is not p and here(q[1], q[2])]
    for B, x, z, y, a, _, _ in others: taken.append((x, z, B['w'], B['d'], a, 1.))
    lay = lambda: Yards(l, setter(p), lots, p.focus, roads, taken, keep, may, l.w.seed + 31 * p.i if seed is None else seed, south).all()
    Y = l.by_rule(lay, [Box(q.x, q.z, q.w + 13, q.d + 13, float(np.degrees(q.a))) for q in lots])      # no boulder of the wild in anybody's yard, and no wood
    Y.told(p.name)
    return Y


# ---------------------------------------------------------------- home water

class HomeWater(Water):
    """Home water as water.py's tools know a water: what is set down goes into base.World."""
    def __init__(s, info, w, lands):
        s.world, s.id, s.seed, s.rng = w, 'home', 1000, np.random.default_rng(1231)
        s.sown, s.by_rule = [0, 0], 0
        n = list(w.rows)
        A = np.vstack([np.array(w.rows[k]).reshape(-1, 16) for k in n])
        k = np.cumsum([0] + [len(w.rows[q]) for q in n])
        h = {**w.home, 'things': {q: [int(k[i]), len(w.rows[q])] for i, q in enumerate(n)}}
        s.stock = Stock((h, info, A, [(l.q, l.H, l.C) for l, _ in lands]))
        s.rows, s.solids, s.walls, s.slabs, s.v = w.rows, w.home['solids'], w.home['walls'], w.home['slabs'], w.home
        s.grow = w.home['grow']
        w.home.setdefault('yards', {q: len(L) for q, L in w.rows.items()})      # from which number on a thing is one of these: the made waters are not to learn from them how things stand (Stock), and settle.gd leaves the plants by the walls

    def thing(s, n, *a, **o):
        s.world.home['yards'].setdefault(n, 0)
        g, q = len(s.grow), len(s.solids)
        i = super().thing(n, *a, **o)
        for e in s.solids[q:]: s.world.solid[e[5], int(e[6])] = e
        for d in s.grow[g:]:                          # what can be gathered gets a number no save knows yet
            l = int(d['l'])
            s.world.next[l] = s.world.next.get(l, l * 100000 + 70000) + 1
            d['id'] = float(s.world.next[l])
            s.world.grow[n, i] = d
            if d.get('alt'): s.world.after[d['alt'][0], int(d['alt'][1])] = d
        return i

    def row(s, n, *a, **o):
        s.world.home['yards'].setdefault(n, 0)
        return super().row(n, *a, **o)


class HomeIsle(Isle):
    """One of home's islands (base.Land): its things are set down and its ground painted at once, for its heights are done."""
    def __init__(s, w, l):
        s.w, s.l, s.i, s.step, s.x0, s.z0, s.H, s.C = w, l, l.i, l.step, l.x0, l.z0, l.H, l.C
        s.plots, s.put_ = w.world.home['lands'][l.i]['plots'], []
        s.gz, s.gx = np.gradient(blur(s.H, 1), s.step)
        x, z = l.grid_s()
        s.e = noise(x, z, 2.7, 511) * .4 + noise(x, z, 8, 512) * .35

    def paint(s, kind, where, edge=2., strength=1.):
        x, z = s.l.grid_s()
        c = where if isinstance(where, tuple) else (where.x, where.z, np.hypot(where.w, where.d) / 2) if isinstance(where, Box) else None
        P = None if c else np.array(where.P)
        x0, x1, z0, z1 = (c[0] - c[2], c[0] + c[2], c[1] - c[2], c[1] + c[2]) if c else (P[:, 0].min() - where.wide, P[:, 0].max() + where.wide, P[:, 1].min() - where.wide, P[:, 1].max() + where.wide)
        k = x[0, 1] - x[0, 0]
        i0, i1, j0, j1 = (int((x0 - x[0, 0]) / k) - 8, int((x1 - x[0, 0]) / k) + 9, int((z0 - z[0, 0]) / k) - 8, int((z1 - z[0, 0]) / k) + 9)
        q = slice(max(0, j0), max(1, j1)), slice(max(0, i0), max(1, i1))
        v = ss(-edge / 2, edge / 2, deep_in(x[q], z[q], where, 6.) + s.e[q] * min(1.5, edge)) * strength
        S = s.l.S[q].astype(float)
        c = {'earth': 0, 'gravel': 1, 'ash': 2, 'moss': 3}[kind]
        for k in range(4):
            if k == c: S[..., k] = np.maximum(S[..., k], v * 235) if kind == 'earth' else np.maximum(S[..., k], v * 255)
            elif kind != 'earth' or k == 3: S[..., k] *= 1 - v
        s.l.S[q] = np.clip(np.round(S), 0, 255).astype(np.uint8)
        return s

    def worn(s, x, z): return np.clip(bil(s.l.S[..., 0].astype(float), (x - s.l.q['NB'][0]) / s.l.q['NB'][2] * s.l.q['pw'] - .5, (z - s.l.q['NB'][1]) / s.l.q['NB'][3] * s.l.q['ph'] - .5) / 150, 0, 1)

    def panel(s, n, a, b, long, thick, high): s._panel(n, np.array(a, float), np.array(b, float), long, thick, high)


def home(info, w, lands, only=None):
    """The yards of home water's villages. Houses, altars, tables, people's places and all that stood there stay; nothing is set outside the ground a village uses already, so that what the player has built beside it stays clear."""
    import south_kit as kit
    W = HomeWater(info, w, lands)
    G = json.loads(gzip.open(os.path.join(FROM, 'their_ground.json.gz')).read())
    gx = {}
    for p in w.home['v_places']:
        if p['role'] == 'ruin' or only and p['name'] not in only: continue
        l = next(l for l, _ in lands if l.i == int(p['l']))
        isle = gx.setdefault(l.i, HomeIsle(W, l))
        g = G[p['name']]
        code = np.array([[int(c) for c in r] for r in g['rows']])
        fine = lambda X, Z, m: bil(m.astype(float), (X - g['x0']) / g['c'] - .5, (Z - g['z0']) / g['c'] - .5) > .5
        b = p['box']
        here = lambda x, z, r=26: b[0] - r < x < b[2] + r and b[1] - r < z < b[3] + r
        L = {}
        for d in w.home['v_doors']:
            q = d['lot']
            if int(d['l']) != l.i or not here(q['x'], q['z'], 6) or q['ruin']: continue
            L.setdefault((q['id'], q['x'], q['z']), [q, []])[1].append((d['x'], d['z'], d.get('a') or 0.))
        lots = [Lot(q['id'], q['x'], q['z'], q['w'], q['d'], q.get('a') or 0., sorted(D, key=lambda e: np.hypot(e[0] - q['door']['x'], e[1] - q['door']['z'])), q['what'], q['y']) for q, D in L.values()]
        taken, keep, fenced = [], [], []
        for n, i in w.inside(np.vectorize(here, otypes=[bool])):
            if n.startswith(SOFT) or n.startswith(('bWall', 'bDaub', 'bPost', 'bWindow', 'bDoor', 'bLeaf', 'bLog', 'bGable', 'bFloor', 'bRake', 'bStair', 'bElm')) or w.rows[n][i][15] > .5: continue
            r = w.rows[n][i]
            size, a = float(np.linalg.norm(r[3:6])), float(np.arctan2(r[6], r[8]))
            if n.startswith(TREE): taken.append((r[9], r[11], 1., 1., 0.))
            else:
                if n.startswith(('bFence', 'bWattle', 'bStoneW')): fenced.append(((r[9] - r[0], r[11] - r[2]), (r[9] + r[0], r[11] + r[2])))
                bx = W.stock.box(n)
                k = float(np.linalg.norm(r[:3]))
                m = spun((bx[0] + bx[1]) / 2 * k, (bx[2] + bx[3]) / 2 * k, a)
                taken.append((r[9] + m[0], r[11] + m[1], (bx[1] - bx[0]) * k, (bx[3] - bx[2]) * size, a))
        for key, r in (('v_things', .9), ('v_seats', 1.), ('v_wells', 2.6), ('v_plots', 2.2)):
            for q in w.home[key]:
                if here(q['x'], q['z']): keep.append((q['x'] + np.sin(q.get('a') or 0.) * .7, q['z'] + np.cos(q.get('a') or 0.) * .7, r) if key == 'v_things' else (q['x'], q['z'], r))
        for q in w.home['v_fires']:
            if q['high'] < .2 and here(q['x'], q['z']): keep.append((q['x'], q['z'], 3.4))
        for k, r in (('table', 3.2), ('altar', 9.)):
            if p.get(k): keep.append((p[k]['x'], p[k]['z'], r))
        if p.get('green'): keep.append((*p['focus'], 5.5))
        free = np.pad(code == 0, 1, constant_values=True)               # a step in from its edge, for a thing makes the ground round it the village's too (their_ground.gd)
        rim = np.max([free[1 + j:free.shape[0] - 1 + j, 1 + i:free.shape[1] - 1 + i] for j in (-1, 0, 1) for i in (-1, 0, 1)], 0)
        may = lambda X, Z: fine(X, Z, np.isin(code, (1, 2, 3, 8, 9)) & ~rim) & ~fine(X, Z, np.isin(code, (4, 5)))
        me = {'i': int(p['i'])}
        def put(n, x, z, turn=0., size=1.):
            a = float(np.radians(turn))
            if n.startswith('city_'): return kit.piece(W, isle, n, x, z, None, a)
            isle._set(n, x, z, a, size, None, None, None, False, {})
        roads = [(np.array(q['pts'])[:, :2], .3) for q in ()]
        Y = Yards(isle, put, lots, p['focus'], roads, taken, keep, may, 1231 + int(p['i']), False, fenced).all(False)
        x, z = l.grid_a()
        A = l.A[..., :3].astype(float)
        for q in isle.put_: mark(A, x, z, *q)
        mown(A, x, z, isle.mown)
        isle.mown = []
        l.A[..., :3] = np.clip(np.round(A), 0, 255)
        isle.put_ = []
        Y.told(p['name'])

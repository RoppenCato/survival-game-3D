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
from water import Box, Isle, Line, Stock, Water, along, deep_in, near_line, run, spun, within

C = .25                                               # the squares the ground is kept in
OUT = 24.                                             # so far outside the outermost house it is looked at
BULKY = ('crate', 'barrel', 'sackPile', 'chest', 'grainBin', 'trough', 'logSeat', 'choppingBlock', 'bench', 'cart', 'tub', 'workbench', 'grindstone', 'dryingRack', 'fishRack', 'netRack', 'stall')      # of a house's own things, what one has to go round
SOFT = ('flower', 'tallGrass', 'fern', 'wild', 'grass', 'looseStone', 'heather', 'moss', 'branch', 'bRoof', 'bRidge', 'mushroom', 'lily', 'reeds', 'flint', *(k + c for k in 'hi' for c in 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'), 'hung', 'hearth', 'highSeat', 'horn', 'iron', 'ivory', 'swallowNest', 'lanternWall', 'roundShield')      # stops nobody and stands in nobody's way

# which of the houses people live in, and what the others are; a kind that is not here is a home if it is large enough
ROLE = {'store': 'store', 'shed': 'store', 'warehouse': 'store', 'byre': 'byre', 'stable': 'byre', 'barn': 'byre', 'smithy': 'smithy', 'boathouse': 'boats', 'church': 'church', 'oldChurch': 'church', 'chapel': 'church', 'hall': 'hall', 'yard': 'none', 'lean': 'none'}
RICH = {'merchant': .85, 'hall': .95, 'longhouse': .62, 'broad': .62, 'tall': .6, 'inn': .75, 'house': .45, 'narrow': .4, 'poor': .12}
CRAFTS = {'farmer': 0, 'fisher': 0, 'weaver': 0, 'smith': .1, 'merchant': .3, 'thrall': -.35, 'elder': .15, 'godi': .1, 'brewer': .15}


def bent(P, cut=1., closed=False):
    """A line whose corners are cut a little: a fence goes round each of them in one short length."""
    P = [np.asarray(p, float) for p in P]
    n, out = len(P), []
    for i, p in enumerate(P):
        if not closed and i in (0, n - 1):
            out.append(p)
            continue
        a, b = P[i - 1] - p, P[(i + 1) % n] - p
        la, lb = max(.01, np.hypot(*a)), max(.01, np.hypot(*b))
        if a @ b / la / lb < -.94: out.append(p)
        else: out += [p + a / la * min(cut, la * .42), p + b / lb * min(cut, lb * .42)]
    return out + out[:1] if closed else out


def soft_(a, n): return np.convolve(np.pad(a, n, mode='edge'), np.ones(2 * n + 1) / (2 * n + 1), 'valid')


class Lot:
    """One house: its middle, how broad and deep, which way it is turned (radians), its doors (x, z, which way they look out). kit: its row in the villages' kit (assets/models/home_buildings.json), which says where its floors
    and low roofs lie and which lengths of its walls something may stand against."""
    def __init__(s, id, x, z, w, d, a, doors, what='', y=0., kit=None):
        s.id, s.x, s.z, s.w, s.d, s.a, s.doors, s.what, s.y = id, float(x), float(z), float(w), float(d), float(a), doors, what, y
        word = next((k for k in str(id).replace('-', '_').split('_') if k in ROLE or k in RICH), str(id))
        s.role = ROLE.get(word) or ('home' if w * d >= 18 else 'store')
        s.rich = float(np.clip(RICH.get(word, .4) + CRAFTS.get(what, 0), 0, 1))
        s.walls_, s.parts = None, [(0., 0., s.w, s.d)]
        if kit and kit.get('free'):
            if 'rank' in kit: s.rich = float(np.clip((.12, .45, .66)[int(kit['rank'])] + CRAFTS.get(what, 0), 0, 1))
            s.walls_ = kit['free']
            q = [(p['x0'], p['z0'], p['x1'], p['z1']) for p in kit.get('slabs', [])]
            s.doors = [d for d in (s._out(d, q) for d in doors) if d]                    # whoever goes out over a porch is out where its floor ends: there lie the flat stones, and there the ways begin
            out = [(d['at'][0] + np.sin(d['yaw']) * .6, d['at'][2] + np.cos(d['yaw']) * .6) for d in kit['doors']]
            q += [p for p in (tuple(p[:4]) for p in kit.get('covers', [])) if not any(p[0] < x < p[2] and p[1] < z_ < p[3] for x, z_ in out)]      # under a little roof before a door it is open ground
            s.parts = [((p[0] + p[2]) / 2, (p[1] + p[3]) / 2, p[2] - p[0], p[3] - p[1]) for p in q] or s.parts

    def _out(s, d, floors):
        t = 0.
        while t < 4.6:
            u, v = spun(d[0] + np.sin(d[2]) * (t + .1) - s.x, d[1] + np.cos(d[2]) * (t + .1) - s.z, -s.a)
            if not any(p[0] - .02 < u < p[2] + .02 and p[1] - .02 < v < p[3] + .02 for p in floors): break
            t += .05
        return (d[0] + np.sin(d[2]) * t, d[1] + np.cos(d[2]) * t, d[2]) if .8 < t < 4.6 else d if t < 1 else None      # a door further in is one between two rooms: nobody comes out of the house by it

    def at(s, u, v):
        q = spun(u, v, s.a)
        return s.x + q[0], s.z + q[1]

    def off(s, x, z):
        """Metres from its walls, nought within."""
        u, v = spun(np.asarray(x) - s.x, np.asarray(z) - s.z, -s.a)
        return np.min([np.hypot(np.maximum(np.abs(u - p[0]) - p[2] / 2, 0), np.maximum(np.abs(v - p[1]) - p[3] / 2, 0)) for p in s.parts], 0)

    def sides(s, tall=0.):
        """Its walls: (which, the wall's middle, the way it looks out, how long). tall: only where so high a thing goes under the eaves and before no window."""
        out = []
        if s.walls_ is None:
            for k, (u, v, t, long) in enumerate(((0, s.d / 2, 0, s.w), (s.w / 2, 0, np.pi / 2, s.d), (0, -s.d / 2, np.pi, s.w), (-s.w / 2, 0, -np.pi / 2, s.d))):
                out.append((k, np.array(s.at(u, v)), s.a + t, long))
            return out
        rows = {}
        for x0, z0, x1, z1, a, high in s.walls_:                       # lengths that lie on in one line are one
            if high < tall - .05: continue
            n, e = (np.sin(a), np.cos(a)), (np.cos(a), -np.sin(a))
            t = sorted((x0 * e[0] + z0 * e[1], x1 * e[0] + z1 * e[1]))
            rows.setdefault((round(a, 1), round(x0 * n[0] + z0 * n[1], 1)), []).append((*t, a, x0 * n[0] + z0 * n[1]))
        for L in rows.values():
            L.sort()
            was = None
            for t0, t1, a, off in L + [(1e9, 1e9, 0, 0)]:
                if was and t0 < was[1] + .1: was[1] = max(was[1], t1); continue
                if was:
                    m, b, o = (was[0] + was[1]) / 2, was[2], was[3]
                    out.append((len(out), np.array(s.at(np.cos(b) * m + np.sin(b) * o, -np.sin(b) * m + np.cos(b) * o)), s.a + b, was[1] - was[0]))
                was = [t0, t1, a, off]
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
    climbs = 1.1                                      # how much of a slope one length of a fence goes up
    tidy = True                                       # no boulder and no tree of the wild within the yards of a made water
    through = False                                   # whether every fence is of rails (south_raids.Raided)

    def __init__(s, isle, put, lots, focus, roads=(), taken=(), keep=(), may=None, seed=1, south=False, fenced=(), there=()):
        """there: (name, x, z) of what stands there already, for the middle of the place."""
        s.isle, s.put_, s.lots, s.focus, s.south, s.there = isle, put, lots, np.array(focus, float), south, list(there)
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
        s.beside = np.min([s.close(q, 2.) for q in s.fenced], 0) < 1.7 if south and s.fenced else np.zeros(s.X.shape, bool)      # no second one runs along them
        s.rail, s.room, s.rim, s.side = {}, {}, {}, {}      # of each farm: its fence's pieces, the squares of its yard, the yard's corners with what lies at each side, where the yard lies as seen from the house
        s.heart, s.laned = [], []                     # what stands about the middle: (name, x, z); the fences of the ways in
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

    def walker(s):
        """The ground as whoever walks on it knows it, on squares of half a metre: (at, spread, back, what is shut, how dear each square is, where there is a road, how worn it is)."""
        k = 2
        X, Z = s.X[k // 2::k, k // 2::k], s.Z[k // 2::k, k // 2::k]
        n, m = X.shape
        worn = s.isle.worn(X, Z)
        tight = np.minimum(far_from(s.shut, 8)[k // 2::k, k // 2::k] * C, 2.)
        shut = (tight < .45) | (s.H[k // 2::k, k // 2::k] < .5)
        dear = (1 + 1.5 * (1 - np.clip(worn, 0, 1))) * (1 + 1.2 * ss(1.2, .5, tight)) + 6 * np.maximum(0, s.steep[k // 2::k, k // 2::k] - .3)
        at = lambda x, z: (int(np.clip((z - s.z0) / (C * k), 1, n - 2)), int(np.clip((x - s.x0) / (C * k), 1, m - 2)))
        for x, z, a in (d for q in s.lots for d in q.doors):      # one gets out of every door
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
        r = s.road[k // 2::k, k // 2::k]
        dear[r] = .55
        return at, spread, back, shut, dear, r, worn

    def ways(s, roads=True):
        """From every door to the middle of the place, by the road where there is one, and from a home's door to its outhouses: round what stands there and by the ways already trodden. Kept clear for good."""
        at, spread, back, shut, dear, r, worn = s.walker()
        D = [(i, d) for i, q in enumerate(s.lots) for d in q.doors]
        out = lambda d, t=1.5: at(d[0] + np.sin(d[2]) * t, d[1] + np.cos(d[2]) * t)
        start = [at(*s.focus)]
        shut[start[0][0] - 2:start[0][0] + 3, start[0][1] - 2:start[0][1] + 3] = False
        s.paths = []
        came = s.home_to(D, out, start, spread, back, dear)
        if roads and r.any() and any(out(d) not in came for _, d in D):      # what the middle is not to be reached from: to the nearest road
            start = [tuple(c) for c in np.argwhere(r & ~shut)]
            _, more = spread(start, [out(d) for _, d in D if out(d) not in came])
            came = {**more, **came}
        for i, d in D:
            c = out(d)
            if c not in came and c not in start:
                if s.lots[i].role != 'none': s.said.append(f'no way from the door of {s.lots[i].id} at {d[0]:.0f}, {d[1]:.0f}')
                continue
            P = np.vstack([[d[:2]], back(c, came)])
            s.paths.append((P, 'main' if s.lots[i].role in ('home', 'hall', 'smithy', 'church') else 'side'))
        s.comes = s.entries(at, back, start, spread, r, worn)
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

    def home_to(s, D, out, start, spread, back, dear):
        """How one comes from the middle to each of the doors: from which square to which."""
        return spread(start, [out(d) for _, d in D])[1]

    def entries(s, at, back, start, spread, road, worn):
        """Where one comes to the place from outside: every trodden way that leaves it, as a line from out there in to the middle."""
        near = np.minimum(np.min(s.off, 0), np.maximum(0, np.hypot(s.X - s.focus[0], s.Z - s.focus[1]) - 4))[1::2, 1::2]
        band = (near > 9) & (near < 11) & (road | (worn > .55)) & (s.H[1::2, 1::2] > .8)
        got, best = [], None
        P = np.argwhere(band)
        if not len(P): return []
        best, came = spread([at(*s.focus)], [tuple(c) for c in P])
        for c in sorted((tuple(c) for c in P), key=lambda c: best.get(c, 1e9)):
            if c not in came: continue
            x = np.array((s.x0 + (c[1] + .5) * C * 2, s.z0 + (c[0] + .5) * C * 2))
            if all(np.hypot(*(x - q[0])) > 14 for q in got): got.append(back(c, came))
        return [q for q in got if len(q) > 14][:4]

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

    # ---- the middle of the place, and the ways in to it

    def has(s, *names, r=16., at=None):
        """What of that kind stands within r metres of the middle: (name, x, z)."""
        at = s.focus if at is None else at
        return [q for q in s.there + s.heart if q[0].startswith(names) and np.hypot(q[1] - at[0], q[2] - at[1]) < r]

    def ring(s, n, W, D, lo, hi, k='heart', pad=.6, off=0., size=1., like=None, items=None):
        """Sets a thing about the middle, lo to hi metres from it, its face to the fire (off: turned so many degrees from that), where it is in nobody's way and not by its like."""
        X, Z = s.X[::2, ::2].ravel(), s.Z[::2, ::2].ravel()
        d = np.hypot(X - s.focus[0], Z - s.focus[1])
        m = (d > lo) & (d < hi)
        X, Z, d = X[m], Z[m], d[m]
        if not len(X): return None
        A = np.arctan2(s.focus[0] - X, s.focus[1] - Z) + np.radians(off)
        ok = s.fits(X, Z, A, W, D, pad)
        if not ok.any(): return None
        L = s.r.uniform(0, .5, len(X)) - .12 * (d - lo)
        for o in s.there + s.heart: L -= .6 * ss(5., 1.5, np.hypot(X - o[1], Z - o[2]))
        L += .5 * ss(0, 3., np.min([o for o in s.off], 0)[::2, ::2].ravel()[m])          # not close under a wall
        if like is not None: L += like(X, Z)
        L[~ok] = -1e9
        i = int(np.argmax(L))
        x, z, a = float(X[i]), float(Z[i]), float(A[i])
        s.set(k, x, z, a, W, D, items or [(n, 0, D / 2, 0, size)])
        s.heart += [((q[0], *(np.array((x, z)) + np.array(spun(q[1], q[2] - D / 2, a))))) for q in (items or [(n, 0, D / 2)])]
        return x, z, a

    def middle(s, stall=False):
        """The heart of the place: about its fire trodden earth eight to twelve metres across, and on the edge of it what they share: a well, one old tree with a bench round it, a stone or a carved post, now and then a stall. What stands there already is not set twice.
        One thing of it stands high enough to be seen from afar, and which differs from place to place."""
        r = s.r
        homes = sum(q.role in ('home', 'hall') for q in s.lots)
        s.own[np.hypot(s.X - s.focus[0], s.Z - s.focus[1]) < np.minimum(6.5, s.near + 4)] = -1      # nobody's yard
        north = lambda X, Z: .35 * np.cos(np.arctan2(s.focus[0] - X, s.focus[1] - Z))               # on the north side it shades nobody and one sees it over the fire
        if not s.has('well', r=26.) and homes > 1: s.ring('well', 1.5, 1.5, 4.6, 9., size=1.)
        tree = s.has(*(t for t in TREE if t != 'pine'), r=11.)
        if not tree:
            n, size, w = ([('elm_1', 1., 3.1), ('oak_1', 1.05, 3.1), ('elm_3', .85, 3.1), ('birch_2', 1.05, 3.1)] if s.south else [('birch_2', 1.05, 3.1), ('elm_1', .95, 3.1), ('birch_1', 1.1, 3.1), ('oak_1', .95, 3.1)])[int(r.integers(4))]
            got = s.ring(n, w, w, 5.4, 11., 'tree', .55, like=north, items=[(n, 0, w / 2, float(r.uniform(0, 360)), size)] + ([('treeBench_1', 0, w / 2, float(r.integers(4)) * 90, 1.)] if s.isle.there('treeBench_1') else [])) \
                or s.ring(n, .9, .9, 4.8, 13., 'tree', .8, like=north, items=[(n, 0, .45, float(r.uniform(0, 360)), size * .85)])
            if got:
                for _ in range(7):
                    a, d = r.uniform(0, 6.28), r.uniform(1.6, 2.3)
                    p = got[0] + d * np.cos(a), got[1] + d * np.sin(a)
                    if not s.way[s.cell(*p)] and s.may[s.cell(*p)]: s.plant(str(r.choice(('flower_0', 'flower_1', 'flower_2', 'tallGrass_2', 'wildHerbs_1'))), *p)
        if not s.has('runestone', 'dragonPost', 'wayPost', r=13.) and homes > 1:
            n = str(r.choice(('runestone_1', 'runestone_2', 'dragonPost', 'wayPost_2')))
            got = s.ring(n, 1.2, .8, 4.6, 9., pad=.5, off=float(r.uniform(-20, 20)))
            for k in range(5 if got else 0):
                p = np.array(got[:2]) + np.array(spun((k - 2) * .34, float(r.uniform(-.5, -.35)) if k % 2 else .45, got[2]))
                s.plant(str(r.choice(('flower_0', 'flower_1', 'tallGrass_2', 'fern_2'))), *p, .8)
        if stall and not s.has('stall', r=14.): s.ring('stall_1', 2.9, 1.7, 4.4, 8., pad=.7, items=[(str(r.choice(('stall_1', 'stall_2'))), 0, .85, 0, 1.)])
        if not s.has('bench', 'elmBench', r=9.): s.ring('bench', 1.6, .6, 3.9, 6.5, pad=.35)
        if s.has('well', r=26.):
            w = s.has('well', r=26.)[0]
            if not [q for q in s.there if q[0].startswith(('trough', 'bucket')) and np.hypot(q[1] - w[1], q[2] - w[2]) < 5]: s.near_to(w, [('trough', 1.4, .6, 1.15), ('bucket', .5, .5, 1.)])

    def near_to(s, o, L, lo=1.6, hi=2.9):
        """Small things by another: (name, broad, deep, size)."""
        for n, W, D, size in L:
            a = s.r.uniform(0, 2 * np.pi, 60)
            d = s.r.uniform(lo, hi, 60)
            X, Z = o[1] + np.sin(a) * d, o[2] + np.cos(a) * d
            ok = s.fits(X, Z, a, W, D, .1)
            if ok.any():
                i = int(np.argmax(ok))
                s.set('small', float(X[i]), float(Z[i]), float(a[i]), W, D, [(n, 0, D / 2, 0, size)])

    def lanes(s):
        """The ways in: where a road or a trodden way comes to the first houses, a short fence stands on either side of it, a carved post at the outer end, and the earth is worn between them. One comes in between things, not over a lawn."""
        r = s.r
        kinds = ('wattle', 'rail', 'stone') if s.south else ('rail', 'wattle')
        few = s.south and sum(q.role in ('home', 'hall') for q in s.lots) < 3      # where two families live one carved post is enough
        for i, P in enumerate(s.comes[:3]):
            P = along(P, .5)[:, :2]
            far = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(P, axis=0).T))])
            e = np.gradient(P, axis=0)
            e = np.stack([soft_(e[:, 0], 5), soft_(e[:, 1], 5)], 1)
            e /= np.maximum(1e-6, np.hypot(*e.T))[:, None]
            side = np.stack([-e[:, 1], e[:, 0]], 1)
            on = s.road[s.cell(*P.T)]
            reach = np.minimum(np.min(s.off, 0)[s.cell(*P.T)], np.maximum(0, np.hypot(*(P - s.focus).T) - 5))
            best, at = .55, None
            for wide in (4.8, 4.4, 4.0, 3.6, 3.3) if not on.mean() > .5 else (5.4, 5., 4.6, 4.2):
                Q = [P + side * k * wide / 2 for k in (-1, 1)]
                ok = []
                for q in Q:
                    c = s.cell(*q.T)
                    apart = np.min([np.hypot(*(q - o[1:3]).T) for o in s.heart], 0) if s.heart else 9.      # and a step between them and the bench or the well
                    ok.append(s.may[c] & ~s.shut[c] & ~s.way[c] & (np.hypot(*(q - s.focus).T) > 6.5) & (apart > 2.1))
                for long in (21, 17, 13):                              # so many half metres
                    for t in range(0, min(len(P) - long, 56)):
                        k = min(float(v[t:t + long].mean()) for v in ok)
                        if k < .6: continue
                        k += .012 * (long - 13) + .12 * (wide > 4) - .012 * abs(reach[t + long // 2] - 4.)
                        if k > best: best, at = k, (t, long, wide)
            if at is None: continue
            t, long, wide = at
            kind = kinds[int(r.integers(len(kinds)))]
            F, n = [], 0
            for k in (-1, 1):
                a, b = t + int(r.integers(0, 2)), t + long - int(r.integers(0, 3))
                L = [P[v] + side[v] * k * (wide / 2 + .3 * ss(t + long * .5, t, v)) for v in (a, (a + b) // 2, b)]      # a little wider where one comes in
                F.append(s.fence(kind, L, dry=True))
                p = L[0] - e[a] * .55
                F[-1] = F[-1], L, p, a, k
            if min(len(f[0]) for f in F) < 2 or sum(len(f[0]) for f in F) < (4 if sum(q.role in ('home', 'hall') for q in s.lots) > 1 else 6): continue      # two lengths and two by a lone house are a scrap of a fence, not a way in
            for f, L, p, a, k in F:
                f = s.fence(kind, L)
                n += len(f)
                s.laned += f
                if f and (k < 0 or i == 0) and not (few and any(o[0].startswith('wayPost') for o in s.heart)) and s.fits([p[0]], [p[1]], [0.], .4, .4, .05)[0]:
                    m = str(r.choice(('wayPost_1', 'wayPost_2')))
                    if s.isle.there(m): s.put_(m, float(p[0]), float(p[1]), float(np.degrees(np.arctan2(-e[a][0], -e[a][1]))), 1.); s.stands(*p, .5, .5, 0.); s.heart.append((m, *p))
            if not n: continue
            s.way |= s.close(P[t:t + long + 1]) < 1.2
            Q = [tuple(v) for v in P[max(0, t - 6):t + long + 7:3]]
            s.isle.paint('earth', Line(Q, wide * .62), 2.6, .8)
            for _ in range(10):
                v, k = int(r.integers(t, t + long)), r.choice((-1, 1))
                p = P[v] + side[v] * k * (wide / 2 + float(r.uniform(.3, .9)))
                if s.may[s.cell(*p)] and not s.shut[s.cell(*p)] and not s.way[s.cell(*p)]: s.plant(str(r.choice(('tallGrass_1', 'tallGrass_2', 'tallGrass_3', 'flower_1', 'flower_2', 'wildHerbs_3'))), *p)
        s.said += [] if s.laned or not s.comes else ['no room for fences where one comes in']

    def steps(s):
        """Flat stones in the grass from some doors on, a step apart; where the way is wet, split logs side by side."""
        r, laid = s.r, []
        for P, kind in s.paths:
            if len(P) < 8 or r.random() < {'main': .4, 'side': .55, 'yard': .6}[kind]: continue
            far = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(P, axis=0).T))])
            on = lambda t: np.array([np.interp(t, far, P[:, 0]), np.interp(t, far, P[:, 1])])
            t, n = 2.9, 0
            most = int(r.integers(2, 6))
            while t < far[-1] - 1.4 and n < most:
                p, e = on(t), on(t + .5) - on(t - .5)
                c = s.cell(*p)
                if s.road[c] or not s.may[c] or np.hypot(*(p - s.focus)) < 4.2: break
                if s.steep[c] < .25 and s.isle.there('stepStones_1') and not any(np.hypot(*(p - o)) < 2.35 for o in laid):
                    laid.append(p)
                    s.put_(('logWay_' if s.H[c] < 1.25 else 'stepStones_') + str(1 + int(r.integers(2))), float(p[0]), float(p[1]), float(np.degrees(np.arctan2(-e[1], e[0]))) + float(r.uniform(-5, 5)), 1.)
                    n += 1
                t += 2.45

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
        tall = max([s.isle.box(e[0])[5] * e[4] for e in items if s.isle.there(e[0])], default=0.)
        gap = 1.35 if k == 'shed' and s.isle.there(items[0][0]) else .16      # a little house of its own has its eaves clear of the great one's, and one gets round it
        best, at = -1e9, None
        for i in lots or [h]:
            q = s.lots[i]
            main = q.doors[0] if q.doors else (q.x, q.z + q.d / 2, q.a)
            for side, m, a, long in q.sides(tall):
                turn = abs((a - main[2] + np.pi) % (2 * np.pi) - np.pi)
                face = 'front' if turn < .8 else 'back' if turn > 2.3 else 'gable'
                if long < W * .55 or face == 'front' and k in ('hay', 'dung', 'sty', 'privy', 'hens', 'shed', 'coal') and where == 'back': continue
                t = np.arange(-long / 2 + W / 2 + .1, long / 2 - W / 2 - .1 + 1e-6, .3) if long > W + .3 else np.array([0.])
                e = np.array(spun(1, 0, a)), np.array(spun(0, 1, a))
                P = m + t[:, None] * e[0] + (gap + D / 2) * e[1]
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
        """Each farm's yard: before the door if there is room for it there, else behind the house, as far as its own ground goes. It has four sides, now and then five, each run straight and none quite square to the next."""
        for h, L in s.of.items():
            q, r = s.lots[h], s.r
            door = q.doors[0] if q.doors else (q.x, q.z, q.a)
            face = door[2]
            t = np.arange(.5, 9., .5)
            c = s.cell(door[0] + np.sin(face) * t, door[1] + np.cos(face) * t)
            if s.road[c].any() and t[int(np.argmax(s.road[c]))] < 6.5: face += np.pi      # the street runs by the door
            s.side[h] = face
            E = np.array([spun(*np.subtract(s.lots[i].at(u * s.lots[i].w / 2, v * s.lots[i].d / 2), (q.x, q.z)), -q.a) for i in L if i == h or float(q.off(s.lots[i].x, s.lots[i].z)) < 9 for u in (-1, 1) for v in (-1, 1)])
            box = [E[:, 1].max(), E[:, 0].max(), -E[:, 1].min(), -E[:, 0].min()]              # how far the houses reach to the front, the right, the back, the left of the house itself
            front = int(np.round((face - q.a) / (np.pi / 2))) % 4
            broad = (front + int(r.choice((1, 3)))) % 4                                        # the gable with the more ground by it
            want = s.wants(q, box, front, broad)
            W = lambda k, m, t: np.array((q.x, q.z)) + np.array(spun(*{0: (t, box[0] + m), 1: (box[1] + m, t), 2: (t, -box[2] - m), 3: (-box[3] - m, t)}[k], q.a))      # t metres along side k, m out from the houses
            def may(k, m):
                e = (3, 1) if k in (0, 2) else (2, 0)
                t = np.arange(-box[e[0]] - want[e[0]] * .8, box[e[1]] + want[e[1]] * .8, .5)
                c = s.cell(*np.array([W(k, m, v) for v in t]).T)
                return float((s.may[c] & ~s.road[c] & ((s.own[c] == h) | (s.own[c] == -1) & (s.near[c] < 9))).mean())
            for k in [front, broad, (broad + 2) % 4, (front + 2) % 4] * 2:
                while want[k] > .8 and may(k, want[k]) < .72: want[k] -= .3
            want = [max(v, .8) for v in want]
            j = lambda: float(r.uniform(-.16, .1))
            P = [W(0, want[0] * (1 + j()), t) for t in (-box[3] - want[3] * (1 + j()), box[1] + want[1] * (1 + j()))] + [W(2, want[2] * (1 + j()), t) for t in (box[1] + want[1] * (1 + j()), -box[3] - want[3] * (1 + j()))]
            far = [k for k in range(4) if want[k] > 3 and want[k - 1] > 3]
            if far and r.random() < .5:                                                        # a corner cut off, where there is ground enough
                k = far[int(r.integers(len(far)))]
                a_, b_ = P[k - 1] - P[k], P[(k + 1) % 4] - P[k]
                cut = [P[k] + e / np.hypot(*e) * min(float(r.uniform(2.6, 4.)), np.hypot(*e) * .4) for e in (a_, b_)]
                P = P[:k] + cut + P[k + 1:]
            s.rim[h] = P, [min(want[k], 9.) for k in range(4)], [W(k, 0., 0.) for k in range(4)]
            s.room[h] = within(s.X, s.Z, np.array(P)) & ~s.road & ((s.own == h) | (s.near < .6))

    def wants(s, q, box, front, broad):
        """How far a yard reaches beyond the houses on each of its four sides. box: how far the houses reach from the middle of the home."""
        return [float(s.r.uniform(6.4, 8.2) + (q.rich > .5) if k == front else s.r.uniform(4.4, 6.4) if k == broad else s.r.uniform(2.4, 3.4)) for k in range(4)]

    def rails(s, h):
        """The yard's fence: along three of its sides, or two if they are poor; the side one comes in by stands open. What stands there already will do."""
        q, r = s.lots[h], s.r
        P, want, _ = s.rim[h]
        n = len(P)
        old = [f for f in s.fenced if s.own[s.cell(*f.mean(0))] == h and s.near[s.cell(*f.mean(0))] < 9]
        s.rail[h] = old
        if len(old) > 5 or q.role in ('church', 'none', 'boats'): return
        mid = np.mean(P, 0)
        come = min(s.paths, key=lambda p: np.hypot(*(p[0][0] - q.doors[0][:2])))[0] if s.paths and q.doors else None      # one comes in by the way from the door
        d = next((p for p, k in zip(come, within(come[:, 0], come[:, 1], np.array(P))) if not k), None) if come is not None else None
        d = s.focus if d is None else d
        def from_side(i):
            a, e = P[i], P[(i + 1) % n] - P[i]
            return float(np.hypot(*(d - a - e * np.clip((d - a) @ e / (e @ e), 0, 1))))
        o = min(range(n), key=from_side)                                # the side it goes out by
        kind = ('stone' if q.rich > .5 and r.random() < .55 else 'stakes' if q.rich > .7 else str(r.choice(('wattle', 'rail')))) if s.south else ('rail' if r.random() < .6 else 'wattle')
        L = [P[(o + 1 + i) % n] for i in range(n)]                      # from one end of the open side round to its other
        gate = np.hypot(*(L[0] - L[-1]))
        if gate > 7:                                                    # and a length of it on that side too
            back = lambda a, b: a + (b - a) / gate * min(gate * .3, 2. * int(r.integers(1, 3)))
            if r.random() < .5: L = [back(L[0], L[-1])] + L
            else: L = L + [back(L[-1], L[0])]
        if q.rich < .35: L = L[1:] if r.random() < .5 else L[:-1]
        runs, R = [], [L[0]]
        for a, b in zip(L, L[1:]):                                      # none a step behind a wall: nobody could get in there
            t = a + (b - a) * np.linspace(.15, .85, 8)[:, None]
            u = np.array((b - a)[::-1]) * (-1, 1)                       # nor one across the way a door looks, close before it
            u = u / max(.1, np.hypot(*u)) * np.sign(u @ ((a + b) / 2 - (q.x, q.z)))
            shut = any(u @ (np.sin(e[2]), np.cos(e[2])) > .7 and 0 < u @ (a - e[:2]) < 4.4 for i in s.of[h] for e in s.lots[i].doors[:1])
            if shut or np.mean([min(float(s.lots[i].off(*p)) for i in s.of[h]) for p in t]) < 2.1:
                if len(R) > 1: runs.append(R)
                R = [b]
            else: R.append(b)
        if len(R) > 1: runs.append(R)
        if sum(len(s.fence(kind, R, own=h, least=3, dry=True)) for R in runs) < 4: runs = []                # a stub of a fence is worse than none
        for R in runs: s.rail[h] = s.rail[h] + s.fence(kind, R, own=h, least=3)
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
        if k in ('sty', 'hay', 'dung', 'privy'):
            like += .06 * np.hypot(P[:, 0] - c[0], P[:, 1] - c[1])
            for i in s.of[h]:
                for e in s.lots[i].doors: ok &= np.hypot(P[:, 0] - e[0], P[:, 1] - e[1]) > 5.5
            if not ok.any(): return None
        for o in s.laid: like -= .8 * (o[0] == k) * ss(14, 4, np.hypot(P[:, 0] - o[1], P[:, 1] - o[2])) + .25 * ss(5, 2.5, np.hypot(P[:, 0] - o[1], P[:, 1] - o[2]))
        like[~ok] = -1e9
        i = int(np.argmax(like))
        s.set(k, float(P[i, 0]), float(P[i, 1]), float(A[i]), W, D, items)
        return float(P[i, 0]), float(P[i, 1]), float(A[i])

    def edge(s, k, h, sheds=()):
        """Against the fence, else against a wall: of an outhouse first, then of the house where it is not seen first."""
        return s.by_fence(k, h) or (s.by_wall(k, h, 'back', [i for i in sheds if i != h]) if any(i != h for i in sheds) else None) or s.by_wall(k, h, 'back')

    # ---- fences

    def fence(s, kind, P, gaps=(), closed=False, own=None, least=2, dry=False):
        """A fence through the corners P: straight from one to the next, going round each in one short length, over the ground as it lies. gaps: (x, z, wide). own: whose it is, it does not run into another's ground. Nothing of it stands on a way.
        least: so many lengths together at the least, for one that stands by itself is no fence."""
        names, long, thick, high = FENCES['rail' if s.through else kind]
        L, J = bent(P, .95, closed), []
        for a, b in zip(L, L[1:]):
            k = max(1, int(round(np.hypot(*(b - a)) / (long * .985))))
            side = np.array((-(b - a)[1], (b - a)[0])) / max(.1, np.hypot(*(b - a)))
            J += [a + (b - a) * i / k + side * (float(s.r.normal(0, .045)) if i else 0.) for i in range(k)]
        J.append(L[-1])
        ok = []
        for a, b in zip(J, J[1:]):
            m, t = (a + b) / 2, np.linspace(0, 1, 9)[:, None]
            c = s.cell(*(a + (b - a) * t).T)
            ok.append(not any(np.hypot(m[0] - g[0], m[1] - g[1]) < g[2] / 2 + long / 2 - .35 for g in gaps) and not s.way[c].any() and not s.shut[c][2:7].any() and s.may[c].all() and np.ptp(s.H[c]) < s.climbs and not (s.south and (s.steep[c].mean() > .62 or s.beside[c].mean() > .5))
                      and (own is None or not ((s.own[c] != own) & (s.own[c] >= 0)).any()))
        n, i = [], 0
        while i < len(ok):
            j = i
            while j < len(ok) and ok[j]: j += 1
            if j - i >= least or closed and j - i:
                for a, b in zip(J[i:j], J[i + 1:j + 1]):
                    if not dry: s.isle.panel(names[int(s.r.integers(len(names)))], a, b, long, thick, high)
                    n.append(np.array([a, b]))
            i = j + 1
        for q in n if not dry else (): s.shut |= s.close(q, 1.) < thick + .06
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
            for side, m, a, long in q.sides(1.):                       # one of its sides is the house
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
        L = [w(-W / 2 + j(.15), -D / 2 - (.12 if wall else 0)), w(-W / 2 - .05 + j(.25), D / 2 + j(.3)), w(W / 2 + .05 + j(.25), D / 2 + j(.3)), w(W / 2 + j(.15), -D / 2 - (.12 if wall else 0))]
        door = np.array(main[:2])
        gates = sorted([w(-W / 2, -D * .18), w(W / 2, -D * .18), w(-W * .2, D / 2 + .1), w(W * .2, D / 2 + .1)], key=lambda p: np.hypot(*(p - door)) + 3 * s.way[s.cell(*p)])      # its gate, where one comes from the door
        # the beds, side by side with a step between; a gate that leaves room for none is no gate
        for g in gates:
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
            if beds: break
        else:
            s.said.append('a garden without a bed'); return None
        s.isle.paint('earth', Box(*m, W - .9, D - .7, float(np.degrees(a))), 1.2, .55)
        for n, p, t in beds:
            b = s.isle.box(n)
            s.isle.paint('earth', Box(*p, b[1] - b[0] + .2, b[3] - b[2] + .2, float(np.degrees(t))), .5, .95)      # bare earth under it and a step round it
            s.thing(n, *p, t)
        s.fence(kind, L, [(*g, 1.5)], not wall, least=1)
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
        """The earth is bare where they walk and work: along the middle of a way, going over into worn grass at its sides, thin at the ends and broad before the doors."""
        for P, kind in s.paths:
            wide, much = {'main': (1.1, .84), 'side': (.8, .7), 'yard': (.7, .64)}[kind]
            if len(P) < 3: continue
            Q = [tuple(p) for p in P[::3]] + [tuple(P[-1])]
            s.isle.paint('earth', Line(Q, wide + 1.1), 2.4, .3)
            s.isle.paint('earth', Line(Q, wide), 1.7, much)
        F = s.focus                                   # the middle, and from the fire to what stands about it
        s.isle.paint('earth', (F[0], F[1], 4.6), 3.2, .5)
        s.isle.paint('earth', (F[0], F[1], 3.3), 2.2, .92)
        for n, x, z in s.has('well', 'stall', 'foodTable', 'butcherTable', 'trough', 'runestone', 'dragonPost', 'city_stall', 'bench', 'elmBench', r=12.):
            big = n.startswith(('stall', 'city_stall', 'well', 'butcher'))
            s.isle.paint('earth', Line([tuple(F), ((F[0] + x) / 2 + float(s.r.uniform(-.5, .5)), (F[1] + z) / 2 + float(s.r.uniform(-.5, .5))), (x, z)], 2.6 if 'stall' in n else 1.5 if big else .9), 1.8, .88 if 'stall' in n else .8 if big else .6)
            s.isle.paint('earth', (x, z, 2.3 if n.startswith(('stall', 'city_stall')) else 1.9 if big else 1.1), 1.8, .88 if big else .6)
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
            if k == 'bed': s.isle.paint('earth', Box(x, z, W - .1, D - .1, float(np.degrees(a))), .5, .9)
            if k in ('bench', 'flowers', 'garden', 'tree', 'skeps', 'bed', 'cloths', 'log', 'wallbed', 'wash', 'tools', 'heart', 'small'): continue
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
        fences = [q for L in s.rail.values() for q in L] + s.laned
        for a, b in fences: U = np.maximum(U, ss(1.15, .3, s.close(np.array([a, b]), 1.4)))
        U = np.maximum(U, .8 * ss(1.1, .4, np.min(s.off, 0)) * (np.min(s.off, 0) > 0)) * ~s.way
        s.isle.mow(s.X, s.Z, M * (1 - U), U * .34)
        r = s.r
        for _ in (0,):
            for a, b in fences:
                e = (b - a) / max(.1, np.hypot(*(b - a)))
                for t in np.arange(.12, 1, .26):
                    if r.random() > .6: continue
                    p = a + (b - a) * t + np.array((-e[1], e[0])) * r.choice((-1, 1)) * r.uniform(.22, .5)
                    c = s.cell(*p)
                    if not s.way[c] and s.may[c] and s.near[c] > .5: s.plant(str(r.choice(('tallGrass_1', 'tallGrass_2', 'tallGrass_3', 'tallGrass_1', 'wildHerbs_3', 'flower_1', 'flower_0', 'flower_2', 'fern_2'))), *p)

    def all(s, roads=True, stall=False):
        s.ways(roads)
        s.middle(stall)
        s.lanes()
        s.rooms()
        for h in sorted(s.of, key=lambda h: -s.lots[h].rich): s.yard(h)
        s.steps()
        s.foot()
        s.tread()
        s.grass()
        return s

    def told(s, name):
        n = {}
        for q in s.laid: n[q[0]] = n.get(q[0], 0) + 1
        print(f'  {name}: {len(s.of)} yards, {sum(len(v) for v in s.rail.values())} lengths of fence, {len(s.comes)} ways in, {len(s.laned)} lengths along them, the middle: {', '.join(q[0] for q in s.heart) or 'as it was'};', ', '.join(f'{v} {k}' for k, v in sorted(n.items(), key=lambda q: -q[1])) + (';  ' + '; '.join(s.said) if s.said else ''))


TREE = ('birch', 'elm', 'oak', 'pine', 'apple', 'rowan')


# ---------------------------------------------------------------- the ground a place had before anything was set out by rule

def kept(water):
    """What the game counted as each village's own ground before there were yards (assets/world/their_ground*.json.gz, by game/tests/ground_kept.gd). Nothing is set down outside it, so that what the player has built beside a village stays clear."""
    f = os.path.join(FROM, 'their_ground.json.gz' if water == 'home' else f'their_ground_{water}.json.gz')
    return {n: {**g, 'code': np.array([[int(c) for c in r] for r in g['rows']])} for n, g in json.loads(gzip.open(f).read()).items()} if os.path.exists(f) else {}


def only_there(g, step=.35):
    """Where the rules may set anything down: on that ground, a foot in from its edge."""
    n, m = g['code'].shape
    mine, other = np.pad(np.isin(g['code'], (1, 2, 3, 8, 9)), 1), np.pad(np.isin(g['code'], (4, 5)), 1)
    def at(k, X, Z): return k[np.clip(np.floor((Z - g['z0']) / g['c']).astype(int) + 1, 0, n + 1), np.clip(np.floor((X - g['x0']) / g['c']).astype(int) + 1, 0, m + 1)]
    def may(X, Z):
        ok = np.ones(np.shape(X), bool)
        for u, v in ((-step, -step), (step, -step), (step, step), (-step, step)): ok &= at(mine, X + u, Z + v) & ~at(other, X + u, Z + v)
        return ok
    return may


def told_game(water, G, names):
    """ground.json beside the water's other files: which squares were free. The game leaves them free, whatever stands on the ground beside them now (their_ground.gd, _keep)."""
    import base64
    out = {n: {'x0': G[n]['x0'], 'z0': G[n]['z0'], 'w': G[n]['code'].shape[1], 'free': base64.b64encode(np.packbits(G[n]['code'] == 0, bitorder='little').tobytes()).decode()} for n in names if n in G}
    with open(os.path.join(TO, '' if water == 'home' else water, 'ground.json'), 'w', encoding='utf-8', newline='\n') as f: json.dump(out, f, separators=(',', ':'), ensure_ascii=False)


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
    s.w.walls.append([*[round(float(v), 3) for v in (*a, *b)], thick, round(max(ya, yb) + high, 3), round(min(ya, yb) - 1, 3), 2. if n.startswith('bFence') else 1. if high < 1.2 else 0.])      # 1: low; 2: low, and one sees through it (Houses.between)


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


def bed(w, isle, n, x, z, a, place=None):
    """One of the town's garden beds, laid along the slope: level, half of it was under the earth."""
    import south_kit as kit
    b = isle.box(n)
    u, v = (q.ravel() for q in np.meshgrid(np.linspace(b[0], b[1], 7), np.linspace(b[2], b[3], 7)))
    dx, dz = spun(u, v, a)
    H = np.array([isle.y(x + p, z + q) for p, q in zip(dx, dz)])
    (gx, gz, y), *_ = np.linalg.lstsq(np.stack([dx, dz, np.ones(len(dx))], 1), H, rcond=None)      # the slope of all the ground it covers, not of the one spot under its middle
    over = H - (y + gx * dx + gz * dz)
    y += min(max(0., float(over.max()) - .02), max(0., float(over.min()) - b[4]))                   # the ground comes through nowhere, as long as no edge of it hangs for that
    kit.piece(w, isle, n, x, z, float(y), a, place)
    r = w.rows[n][-1]
    size = np.linalg.norm(np.array(r[:9], float).reshape(3, 3), axis=1)
    up = np.array([-gx, 1., -gz]) / np.sqrt(1 + gx * gx + gz * gz)
    f = np.array([np.sin(a), 0, np.cos(a)])
    f = f - up * (f @ up)
    f /= np.linalg.norm(f)
    r[:9] = (np.array([np.cross(up, f), up, f]) * size[:, None]).ravel()


def setter(p):
    """How a thing is set down: what home water has goes the way of all things (Isle.put); the city's own pieces bring what stops one with them (south_kit.piece)."""
    import south_kit as kit
    def piece(s, n, x, z, a, place):
        if n.startswith('city_plot'): return bed(s.w, s, n, x, z, a, place)
        kit.piece(s.w, s, n, x, z, sum(s._foot(n, x, z, a, 1.)), a, place)      # no corner of it over the ground
    if not hasattr(Isle, '_piece'): Isle._piece = piece
    def put(n, x, z, turn=0., size=1.):
        l = p.isle
        if n.startswith('city_'): l.todo.append(('piece', n, x, z, float(np.radians(turn)), p))
        elif n == 'kitchenPlot': p.put(n, round(x, 3), round(z, 3), round(turn, 1), round(size, 3), lean=True)      # a bed lies as the ground does: laid level on a slope its upper side was under the grass
        else: p.put(n, round(x, 3), round(z, 3), round(turn, 1), round(size, 3))
    return put


def of_place(p):
    """The houses of a made place as the rules see them."""
    out = []
    for B, x, z, y, a, _, o in p.lots:
        D = [(*np.add((x, z), spun(d['x'], d['z'], a)), a + (d.get('a') or 0.)) for d in B.get('doors') or [B['door']]]
        out.append(Lot(o.get('kit') or B['id'], x, z, B['w'], B['d'], a, D, o.get('what') or B.get('what') or '', y, B.get('row')))
    return out


def dress(p, seed=None, south=True, stall=False, ground=None, maker=None, clear=(), blocks=(), inside=None, off=None):
    """All that lies between the houses of a place in a made water. ground: what kept() gives for it, if it stood there before. maker: the rules, if they are not these alone (grow.py).
    clear: (x, z, r) where nothing may come to stand, as those who guard a place walk there; blocks: (x, z, broad, deep, turn, more) of what stands there and is not among the things set down, as a palisade; inside: an outline nothing goes beyond; off(X, Z): true where nothing of it may lie, a town's market and the strip along its wall."""
    l, lots = p.isle, of_place(p)
    x0, x1, z0, z1 = (f(getattr(q, k) for q in lots) + e for f, k, e in ((min, 'x', -OUT - 12), (max, 'x', OUT + 12), (min, 'z', -OUT - 12), (max, 'z', OUT + 12)))
    here = lambda x, z: x0 < x < x1 and z0 < z < z1
    roads = [(P[:, :2][::2], wide) for P, wide, kind, w in l.roads + l.__dict__.get('streets', []) if any(here(*q[:2]) for q in P[::4])]
    taken, keep, there = [], [], []
    gone = {id(q) for q in l.ghosts}
    only = only_there(ground) if ground else None
    for q in l.todo + l.late:
        if id(q) in gone: continue
        if q[0] in ('set', 'piece') and here(q[2], q[3]): there.append((q[1], q[2], q[3]))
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
        m = ~off(X, Z) if off else np.ones(X.shape, bool)
        for f in fields: m &= deep_in(X, Z, f, 6.) < 0
        for q in l.lakes: m &= np.hypot(X - q['x'], Z - q['z']) > q['r'] + 1.5
        for q in l.rivers: m &= near_line(X, Z, along(np.array([v[:2] for v in q['pts']], float), .5), 8.)[0] > 2.6
        if inside is not None: m &= deep_in(X, Z, inside, 6.) > 1.4
        return m & only(X, Z) if only else m
    fenced = []                                       # what fences and walls run there already, but for their gates
    for points, gaps, closed, thick in [(f[0], f[1], f[2], .3) for f in l.fences] + [(q[1], q[4], q[3], q[2]['thick']) for q in l.todo if q[0] == 'wall']:
        for a, b in (lambda P: zip(P, P[1:]))(run(points, closed, 1.95)):
            m, e = (a + b) / 2, b - a
            if not here(*m) or any(np.hypot(m[0] - g[0], m[1] - g[1]) < g[2] / 2 + .3 for g in gaps): continue
            taken.append((float(m[0]), float(m[1]), float(np.hypot(*e)) + .1, thick + .3, float(np.arctan2(-e[1], e[0]))))
            fenced.append((a, b))
    taken += list(blocks)
    keep += list(clear)
    others = [q for q in l.lots if q[5] is not p and here(q[1], q[2])]
    for B, x, z, y, a, _, _ in others: taken.append((x, z, B['w'], B['d'], a, 1.))
    lay = lambda: (maker or Yards)(l, setter(p), lots, p.focus, roads, taken, keep, may, l.w.seed + 31 * p.i if seed is None else seed, south, fenced, there=there).all(True, stall)
    late = len(l.late)
    tidy = getattr(maker, 'tidy', True)
    Y = l.by_rule(lay, [*getattr(l, 'shifted', [])] + ([(*p.focus, 7.)] + [Box(q.x, q.z, q.w + 13, q.d + 13, float(np.degrees(q.a))) for q in lots] if tidy else []))      # no boulder of the wild in anybody's yard, and no wood
    no_squeeze(l, late, here)
    Y.told(p.name)
    return Y


def no_squeeze(l, late, here):
    """What a house has of its own beside its walls, a crate or a cask, is not among the things set down. Whatever now stands so near one that a man sticks between them is taken away again, last of all, so that nothing else
    stands otherwise for it: at Skarvik a drying rack and such a crate shut a garden, and who was in it stayed there."""
    own = []
    for B, x, z, y, a, _, _ in l.lots:
        for t in B['things'] if here(x, z) else ():
            if not t[0].startswith(BULKY) or t[11] > 1.2 or abs(t[10]) < B['w'] / 2 - .2 and abs(t[12]) < B['d'] / 2 - .2: continue
            b, m = l.box(t[0]), spun(t[10], t[12], a)
            own.append((t[0], x + m[0], z + m[1], min(b[1] - b[0], b[3] - b[2]) / 2))
    away = set()
    for q in l.late[late:]:
        if q[0] != 'set' or not q[1].startswith((*BULKY, 'washLine')): continue
        b = l.box(q[1])
        if max(b[1] - b[0], b[3] - b[2]) * q[5] < 1: continue             # a cask or a bucket by another shuts no way
        r = min(b[1] - b[0], b[3] - b[2]) / 2 * q[5]
        n = next((o[0] for o in own if .2 < np.hypot(q[2] - o[1], q[3] - o[2]) - r - o[3] < .72), None)
        if n:
            away.add(id(q))
            print(f'  taken away: {q[1]} at {q[2]:.1f}, {q[3]:.1f}, too near a {n} to go between')
    l.late[:] = [q for q in l.late if id(q) not in away]


# ---------------------------------------------------------------- home water

class HomeWater(Water):
    """Home water as water.py's tools know a water: what is set down goes into base.World."""
    def __init__(s, info, w, lands):
        s.world, s.id, s.seed, s.rng = w, 'home', 1000, np.random.default_rng(1231)
        s.sown, s.by_rule, s.firm = [0, 0], 1, False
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


def fade(l, may, box):
    """The ways that were trodden there already, softened: bare earth along their middle, worn grass at their sides, nowhere a hard edge."""
    x, z = l.grid_s()
    k = x[0, 1] - x[0, 0]
    q = slice(max(0, int((box[1] - z[0, 0]) / k)), int((box[3] - z[0, 0]) / k) + 1), slice(max(0, int((box[0] - x[0, 0]) / k)), int((box[2] - x[0, 0]) / k) + 1)
    was = l.S[q][..., 0].astype(float)
    B = blur(was, 1) / 235
    e = noise(x[q], z[q], 3.1, 517) * .12 + noise(x[q], z[q], 1.3, 518) * .08
    new = np.maximum(was * (.45 + .55 * ss(.35, .8, B + e)), 80 * ss(.04, .4, B + e))
    m = blur(may(x[q], z[q]) * 1., 1)
    l.S[q[0], q[1], 0] = np.clip(np.round(was + (new - was) * m), 0, 255).astype(np.uint8)


def unfloor(l, q):
    """The floor of the old house that stood there, where the new one leaves it bare: worn earth close to its walls, grass beyond."""
    for (x, z), G, c, most in ((l.grid_s(), l.S, 0, 1.3), (l.grid_a(), l.A, 1, .5)):
        k = x[0, 1] - x[0, 0]
        r = max(q.w, q.d) / 2 + 1.5
        b = slice(max(0, int((q.z - r - z[0, 0]) / k)), int((q.z + r - z[0, 0]) / k) + 1), slice(max(0, int((q.x - r - x[0, 0]) / k)), int((q.x + r - x[0, 0]) / k) + 1)
        X, Z = x[b], z[b]
        u, v = spun(X - q.x, Z - q.z, -q.a)
        m = (np.abs(u) < q.w / 2 + .3) & (np.abs(v) < q.d / 2 + .3)
        G[b][..., c][m] = np.minimum(G[b][..., c], 255 * ss(most, .2, q.off(X, Z) + noise(X, Z, 1.7, 519) * .4))[m]


# What a village of home water has on the open land beside it, where nothing may be set down since it is free for the player to build on: ways worn by feet and hooves (points, how broad, how bare), and the beasts that graze there (as ch1.gd takes them).
OPEN = {'Brynjasmark': dict(tracks=[([(387, 86.6), (391, 84.9), (397, 81.3), (403, 77), (409.5, 73.2), (415, 71.8), (421, 72.6)], 1.7, .64), ([(394, 105.5), (397.5, 100), (403, 92), (407.6, 84), (410.5, 77), (414, 72.3)], 1.5, .56), ([(402, 93.5), (408, 95.5), (415, 101), (418, 107)], 1.4, .48)],
                            stock=[['cow', 404, 72, 2, 8.], ['sheep', 402, 94, 5, 13.], ['cow', 412, 91, 1, 7.], ['goat', 390, 117, 2, 7.], ['hen', 383, 113, 5, 6.]])}


def hay_away(W, l, lots, taken, keep, there, fenced, may):
    """No haystack before the front of a house: what stood there since the world was made (the fisher's at Dagnysnes) goes to the nearest byre, or else to the back of a house, on ground the village has already."""
    def before(q, x, z, r=0.):
        a = q.doors[0][2] if q.doors else q.a
        u, v = spun(x - q.x, z - q.z, -a)
        long, deep = (q.w, q.d) if abs(np.cos(a - q.a)) > .7 else (q.d, q.w)
        return abs(u) < long / 2 + r and deep / 2 < v < deep / 2 + 4. + r
    homes_ = [q for q in lots if q.role in ('home', 'hall', 'smithy')]
    for n in ('haystack_1', 'hayHeap'):
        for i, r in enumerate(W.rows.get(n, [])):
            if r[15] > .5 or (n, float(r[9]), float(r[11])) not in there or not any(before(q, r[9], r[11]) for q in homes_): continue
            was = np.array((r[9], r[11]))
            rest = [t for t in taken if np.hypot(t[0] - was[0], t[1] - was[1]) > .4]
            X, Z = np.meshgrid(np.arange(was[0] - 16, was[0] + 16.1, .5), np.arange(was[1] - 16, was[1] + 16.1, .5))
            ok = may(X, Z)
            for u, v in ((-1.6, 0), (1.6, 0), (0, -1.6), (0, 1.6)): ok &= may(X + u, Z + v)
            score = np.hypot(X - was[0], Z - was[1]) * .3
            wall = np.full(X.shape, 9.)
            for q in lots:
                d = q.off(X, Z)
                ok &= d > 1.75
                wall = np.minimum(wall, d + (0 if q.role == 'byre' else 2.5))
                for x, z, a in q.doors: ok &= np.hypot(X - x - np.sin(a) * 1.5, Z - z - np.cos(a) * 1.5) > 3.
            for t in rest: ok &= deep_in(X, Z, Box(t[0], t[1], t[2], t[3], float(np.degrees(t[4]))), 4.) < -1.6
            for t in keep: ok &= np.hypot(X - t[0], Z - t[1]) > t[2] + 1.6
            for a, b in fenced: ok &= near_line(X, Z, np.array([a, b], float), 4.)[0] > 1.8
            ok &= ~np.vectorize(lambda x, z: any(before(q, x, z, 1.5) for q in homes_), otypes=[bool])(X, Z)
            score = np.where(ok, score + wall, 1e9)
            j = np.unravel_index(np.argmin(score), score.shape)
            if score[j] > 1e8: print(f'  no place for the hay before {n} at {was[0]:.0f}, {was[1]:.0f}'); continue
            x, z = float(X[j]), float(Z[j])
            r[10] += float(l.at(l.H, x, z) - l.at(l.H, *was))
            r[9], r[11] = x, z
            for p in W.world.home['solids']:
                if len(p) > 6 and p[5] == n and int(p[6]) == i: p[0], p[1] = p[0] + x - was[0], p[1] + z - was[1]
            for k in ('v_things', 'v_seats'):
                for q in W.world.home[k]:
                    if np.hypot(q['x'] - was[0], q['z'] - was[1]) < 1.8 and 'hay' in str(q.get('n', '')).lower(): q['x'], q['z'] = q['x'] + x - was[0], q['z'] + z - was[1]
            for L in (taken, there): L[:] = [t for t in L if np.hypot(*( (t[0] - was[0], t[1] - was[1]) if L is taken else (t[1] - was[0], t[2] - was[1]))) > .4]
            taken.append((x, z, 3., 3., 0.)); there.append((n, x, z))
            print(f'  {n} before a front at {was[0]:.0f}, {was[1]:.0f} now stands at {x:.0f}, {z:.0f}')


def home(info, w, lands, only=None):
    """The yards of home water's villages. Houses, altars, tables, people's places and all that stood there stay; nothing is set outside the ground a village uses already, so that what the player has built beside it stays clear."""
    import south_kit as kit
    import buildings, homes
    W = HomeWater(info, w, lands)
    K = buildings.kits()
    new = {(w.home['rooms'][k]['lot']['x'], w.home['rooms'][k]['lot']['z']): K['homes_' + n] for k, n in homes.LOTS.items() if 'homes_' + n in K}      # which lots have a house of the new kit
    G = kept('home')
    gx = {}
    for p in w.home['v_places']:
        if p['role'] == 'ruin' or only and p['name'] not in only: continue
        l = next(l for l, _ in lands if l.i == int(p['l']))
        isle = gx.setdefault(l.i, HomeIsle(W, l))
        g = G[p['name']]
        b = p['box']
        here = lambda x, z, r=26: b[0] - r < x < b[2] + r and b[1] - r < z < b[3] + r
        L = {}
        for d in w.home['v_doors']:
            q = d['lot']
            if int(d['l']) != l.i or not here(q['x'], q['z'], 6) or q['ruin']: continue
            L.setdefault((q['id'], q['x'], q['z']), [q, []])[1].append((d['x'], d['z'], d.get('a') or 0.))
        lots = [Lot(q['id'], q['x'], q['z'], q['w'], q['d'], q.get('a') or 0., sorted(D, key=lambda e: np.hypot(e[0] - q['door']['x'], e[1] - q['door']['z'])), q['what'], q['y'], new.get((q['x'], q['z']))) for q, D in L.values()]
        for q in lots:
            if q.walls_ is not None: unfloor(l, q)
        taken, keep, fenced, there = [], [], [], []
        for k, n in homes.LOTS.items():                  # what has no door is no lot, but stands there: nothing goes into Tangholm's lean-to
            q = w.home['rooms'][k]['lot']
            if 'homes_' + n in K and here(q['x'], q['z'], 6) and (q['id'], q['x'], q['z']) not in L:
                for f in K['homes_' + n]['slabs']: taken.append((q['x'] + (f['x0'] + f['x1']) / 2, q['z'] + (f['z0'] + f['z1']) / 2, f['x1'] - f['x0'], f['z1'] - f['z0'], 0.))
        for n, i in w.inside(np.vectorize(here, otypes=[bool])):
            if n.startswith(SOFT) or n.startswith(('bWall', 'bDaub', 'bPost', 'bWindow', 'bDoor', 'bLeaf', 'bLog', 'bGable', 'bFloor', 'bRake', 'bStair', 'bElm', 'home_', 'homes_')) or w.rows[n][i][15] > .5: continue
            r = w.rows[n][i]
            size, a = float(np.linalg.norm(r[3:6])), float(np.arctan2(r[6], r[8]))
            there.append((n, float(r[9]), float(r[11])))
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
        may = only_there(g)
        hay_away(W, l, lots, taken, keep, there, fenced, may)
        field = lambda X, Z, c=g['code'] == 3, g=g: c[np.clip(np.floor(Z - g['z0']).astype(int), 0, c.shape[0] - 1), np.clip(np.floor(X - g['x0']).astype(int), 0, c.shape[1] - 1)]
        fade(l, lambda X, Z: may(X, Z) & ~field(X, Z), (g['x0'], g['z0'], g['x0'] + g['code'].shape[1], g['z0'] + g['code'].shape[0]))
        for P, wide, bare in OPEN.get(p['name'], {}).get('tracks', ()): isle.paint('earth', Line(P, wide), 1.7, bare)
        if p['name'] in OPEN: p['stock'] = OPEN[p['name']]['stock']
        def put(n, x, z, turn=0., size=1.):
            a = float(np.radians(turn))
            if n.startswith('city_plot'): return bed(W, isle, n, x, z, a)
            if n.startswith('city_'): return kit.piece(W, isle, n, x, z, sum(isle._foot(n, x, z, a, 1.)), a)
            isle._set(n, x, z, a, size, None, None, None, n == 'kitchenPlot', {})
        roads = [(np.array(q['pts'])[:, :2], .3) for q in ()]
        Y = Yards(isle, put, lots, p['focus'], roads, taken, keep, may, 1231 + int(p['i']), False, fenced, there).all(False)
        x, z = l.grid_a()
        A = l.A[..., :3].astype(float)
        for q in isle.put_: mark(A, x, z, *q)
        mown(A, x, z, isle.mown)
        isle.mown = []
        l.A[..., :3] = np.clip(np.round(A), 0, 255)
        isle.put_ = []
        Y.told(p['name'])
    told_game('home', G, [p['name'] for p in w.home['v_places'] if p['role'] != 'ruin'])

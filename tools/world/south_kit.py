"""The south's houses for water.py: Murray, AD's rows (assets/models/city_buildings.json: what he built and what the game must know of it) as buildings, and the one table that says which house stands for a calling or a kind of place.
Vern, for Angus, GD, 2026-12-29."""
import json, os
import numpy as np
from base import ROOT
from water import spun, yaw_row
import buildings, south_wares as sold

AT = [os.path.join(ROOT, 'assets/models/city_buildings.json'), os.path.join(ROOT, '..', 'art', 'assets/models/city_buildings.json')]
ROWS = {}
for p in AT:
    if os.path.exists(p):
        ROWS = json.load(open(p, encoding='utf-8'))
        break


def about(q):
    """A house whose windows and doors all look into it: tools/sculpt/city_house.py turns the shape of inn, barracks, stable, sheds and broad houses a quarter round one way and the places in their rows the other. Its yaws are right, its places half a turn on
    (seen 2026-12-29: the inn's arch on the left, the door in the wall on the right). One that is right is left as it is, so this does nothing any more when the rows are mended."""
    k = [np.sign(r['x'] * np.sin(np.radians(r['yaw'])) + r['z'] * np.cos(np.radians(r['yaw']))) for n in ('doors', 'windows') for r in q.get(n, [])]
    if sum(k) >= 0: return
    for n, v in q.items():
        if n == 'walls': q[n] = [[-w[0], -w[1], -w[2], -w[3], *w[4:]] for w in v]
        for r in (v if isinstance(v, list) else [v]):
            if not isinstance(r, dict): continue
            if 'q' in r: r['q'] = [[-x, -z] for x, z in r['q']]
            if 'x' in r: r['x'], r['z'] = -r['x'], -r['z']
            if 'x0' in r: r['x0'], r['x1'], r['z0'], r['z1'] = -r['x1'], -r['x0'], -r['z1'], -r['z0']


for q in ROWS.values(): about(q)
ROWS.setdefault('city_fireBasket_1', {'kind': 'basket', 'walls': [[-.01, 0., .01, 0., .36, -.1, 1.5]], 'lamps': [{'x': 0., 'y': 1.20, 'z': 0., 'yaw': 0.}]})      # tools/sculpt/city_fire.py
# what burns in the streets from dusk to morning (Angus, GD, 2026-12-29: "with their pools of warm light on the cobbles ... Few enough that dark lanes remain between them")
BURNS = {'lamp': {'e': 2.2, 'reach': 12., 'night': 1., 'seen': 140.}, 'basket': {'e': 3.6, 'reach': 18., 'night': 1., 'size': .72, 'seen': 420.}}

# Until Murray, AD has made a kind, one of home water's stands in its place: (kind, its breadth, its depth). One table, so that it is easily changed.
INSTEAD = {'narrow': ('house', 8., 10.), 'tall': ('house', 8., 10.), 'broad': ('house', 10., 10.), 'merchant': ('house', 10., 10.), 'poor': ('store', 4., 4.)}
SHOP = {'chair', 'stool', 'bench'}


def kind(n): return n.split('_')[1]


def stone(n):
    """What one stands on there is stone: his feet sound so, and up on a wall of it the game knows that he is up on the wall."""
    return n.startswith('city_') and kind(n).startswith(('wall', 'castle', 'tower', 'gate', 'quay', 'streetStairs', 'bridge')) and kind(n) != 'quayWood'


def there(n): return n in ROWS


def size(n):
    """How broad and how deep its plot is."""
    if n in ROWS:
        f = ROWS[n]['foot']
        return f['x1'] - f['x0'], f['z1'] - f['z0']
    return INSTEAD[kind(n)][1:]


def floors(L, wedge=False):
    """What one stands on, as the game's rectangles (x0, x1, z0, z1, y, to, a): Murray, AD gives them as outlines with a height at every corner. A level one is cut into strips, a slope is a rectangle that is turned the way it rises.
    wedge: the bends of a wall and of the quay. One is a rectangle along its two even sides, over its slanting ends a little: in strips it had holes at both ends that he fell through."""
    out = []
    for s in L:
        if 'q' not in s:
            out.append({k: s[k] for k in ('x0', 'x1', 'z0', 'z1', 'y', 'to') if k in s})
            continue
        P, Y = np.array(s['q'], float), np.array(s['y'], float)
        if np.ptp(Y) > .02:
            lo, hi = P[Y < Y.mean()].mean(0), P[Y > Y.mean()].mean(0)
            n = float(np.hypot(*(hi - lo)))
            u = (hi - lo) / n
            wide = np.ptp(P @ np.array([-u[1], u[0]]))
            m = (lo + hi) / 2
            out.append(dict(x0=m[0] - wide / 2, x1=m[0] + wide / 2, z0=m[1] - n / 2, z1=m[1] + n / 2, y=float(Y.min()), to=float(Y.max()), a=float(np.arctan2(u[0], u[1]))))
            continue
        e = P[1] - P[0]
        if len(P) == 4 and abs((P[2] - P[1]) @ e) < .02 and abs((P[3] - P[0]) @ e) < .02:           # it is one already, turned perhaps
            m, a, b = P.mean(0), float(np.hypot(*e)), float(np.hypot(*(P[2] - P[1])))
            t = float(np.arctan2(-e[1], e[0]))
            if abs(np.sin(2 * t)) < .001: out.append(dict(x0=P[:, 0].min(), x1=P[:, 0].max(), z0=P[:, 1].min(), z1=P[:, 1].max(), y=float(Y[0])))
            else: out.append(dict(x0=m[0] - a / 2, x1=m[0] + a / 2, z0=m[1] - b / 2, z1=m[1] + b / 2, y=float(Y[0]), a=t))
            continue
        f = P[2] - P[3] if len(P) == 4 else 0 * e
        if wedge and len(P) == 4 and abs(e[0] * f[1] - e[1] * f[0]) < .02 * np.hypot(*e) * np.hypot(*f):
            u = e / np.hypot(*e); v = np.array([-u[1], u[0]])
            (a0, a1), (b0, b1) = ((k.min(), k.max()) for k in (P @ u, P @ v))
            m = u * (a0 + a1) / 2 + v * (b0 + b1) / 2
            out.append(dict(x0=m[0] - (a1 - a0) / 2, x1=m[0] + (a1 - a0) / 2, z0=m[1] - (b1 - b0) / 2, z1=m[1] + (b1 - b0) / 2, y=float(Y[0]), a=float(np.arctan2(-e[1], e[0]))))
            continue
        z = np.unique(np.round(P[:, 1], 2))
        if np.ptp(z) > 1.5: z = np.linspace(z[0], z[-1], max(3, int(np.ptp(z) / .75) + 1))
        for a, b in zip(z[:-1], z[1:]):
            X = []
            for t in (a + .02, (a + b) / 2, b - .02):                  # from where to where it reaches there
                c = [p[0] + (q[0] - p[0]) * (t - p[1]) / (q[1] - p[1]) for p, q in zip(P, np.roll(P, -1, 0)) if (p[1] > t) != (q[1] > t)]
                if len(c) > 1: X.append((min(c), max(c)))
            if not X: continue
            x0, x1 = np.mean([v[0] for v in X]), np.mean([v[1] for v in X])
            if x1 - x0 > .1: out.append(dict(x0=float(x0), x1=float(x1), z0=float(a), z1=float(b), y=float(Y[0])))
    return out


def on_wheels(w, isle, n, x, z, a):
    """A wagon stands as its wheels do: along the slope, not level with two of them in the air."""
    if not n.startswith(('city_wagon', 'city_handcart')): return
    r = w.rows[n][-1]
    if abs(r[9] - x) > .01 or abs(r[11] - z) > .01: return
    r[10] = float(isle.y(x, z))
    isle._lie(n, len(w.rows[n]) - 1, x, z, a)


def piece(w, isle, n, x, z, y, a=0., place=None, tint=(1, 1, 1)):
    """One of the city's pieces with its floors and what stops him: a length of wall, a tower, a gate with its leaves. a: its yaw."""
    q = ROWS.get(n, {})
    if y is None: y = isle.y(x, z)
    if not q:                                                          # a cart, a kiln, a heap of bales: what stops him is as long as it is, and as broad
        b = w.stock.box(n)
        u, v, half = (b[1] - b[0]) / 2, (b[3] - b[2]) / 2, min(b[1] - b[0], b[3] - b[2]) / 2 * .85
        c = (b[0] + b[1]) / 2, (b[2] + b[3]) / 2
        e = (max(.01, u - half), 0.) if u > v else (0., max(.01, v - half))
        q = {'walls': [[c[0] - e[0], c[1] - e[1], c[0] + e[0], c[1] + e[1], half, 0., b[5]]]} if b[5] > .35 else {}
    at = lambda u, v: (round(float(x + spun(u, v, a)[0]), 3), round(float(z + spun(u, v, a)[1]), 3))
    w.row(n, yaw_row(a), (x, y, z), tint)
    u = w.stock.use.get((n, 'use'))
    if u: w.v['v_things'].append({'n': u['n'], 'r': u['r'], 'x': round(float(x), 3), 'z': round(float(z), 3), 'a': round(float(a + (np.pi if u['n'] == 'stall' else 0.)), 3), 'l': float(isle.i) if isle else 0., **({'p': place.i} if place else {})})
    up, W = n.startswith(('city_wallStairs', 'city_castleStairs')), q.get('walls', [])
    if n.startswith(('city_tower', 'city_castleTower', 'city_gate', 'city_castleGate')): W = drawn(W)
    if n.startswith(('city_wallStep', 'city_castleWallStep')): W = list(stepped(W))
    for e in blocks(W, n.startswith(('city_gateSmall', 'city_gateWater')), up) if up or n.startswith('city_gate') else W: w.walls.append([*at(e[0], e[1]), *at(e[2], e[3]), max(.06, e[4]), round(y + e[6], 3), round(y + e[5], 3), 0.])
    for r in floors(q.get('stands', []), n.startswith(('city_wall', 'city_castleWall', 'city_quay'))):
        c, t = at((r['x0'] + r['x1']) / 2, (r['z0'] + r['z1']) / 2), a + r.get('a', 0.)
        u, v = (r['x1'] - r['x0']) / 2, (r['z1'] - r['z0']) / 2
        w.slabs.append({'x0': c[0] - u, 'x1': c[0] + u, 'z0': c[1] - v, 'z1': c[1] + v, 'y': round(y + r['y'], 3), **({'to': round(y + r['to'], 3)} if 'to' in r else {}), 'a': float(np.arctan2(np.sin(t), np.cos(t))), **({'stone': True} if stone(n) else {})})
    for t in q.get('things', []):
        if t['n'] in w.stock.shapes: w.row(t['n'], yaw_row(a + np.radians(t.get('yaw', 0.))), (at(t['x'], t['z'])[0], y + t['y'], at(t['x'], t['z'])[1]))
    for t in q.get('gates', []):                                       # its leaves, laid open
        w.row(t['shape'], yaw_row(a + np.radians(t['open'])), (at(t['x'], t['z'])[0], y + t['y'], at(t['x'], t['z'])[1]))
    for t in q.get('lamps', []): w.v['lamps'].append({'x': at(t['x'], t['z'])[0], 'y': round(y + t['y'], 3), 'z': at(t['x'], t['z'])[1], **({'l': float(isle.i)} if isle else {}), **BURNS.get(q.get('kind'), {})})
    for t in q.get('lamps', []) if q.get('kind') == 'lamp' else []:      # a street's lantern: its horn panes shine after dusk, on all four sides
        for k in range(4):
            c, b = at(t['x'] + np.sin(k * np.pi / 2) * .125, t['z'] + np.cos(k * np.pi / 2) * .125), a + k * np.pi / 2
            w.v['lit'].append({'x': c[0], 'y': round(y + t['y'] + .02, 3), 'z': c[1], 'a': round(float(b), 3), 'w': .17, 'h': .22})
    t = q.get('grate')
    if t: w.row(t['shape'], yaw_row(a), (at(t['x'], t['z'])[0], y + t['up'], at(t['x'], t['z'])[1]))


# What each sleeper lies on, by the house's means (Floyd, for Angus, GD, 2026-12-31; which, mine). The rows name the place only: 275 slept in the air, and where a straw bed stood they lay across it, its end out through the wall.
# Three kinds, all of them pieces that stood in houses already: straw for the poor, a craftsman and the guard; a bench along the wall with a fell or a blanket on it; a box bed with a fur and pillows for whoever has means.
# [kind, x, z, which way his feet point (degrees; 0 south), the y of the floor if it is not the ground floor's]. A bench has its back 0.37 m from the wall: west of him (feet north) or east (feet south).
STRAW, FELL, BLANKET, BOX = 'strawBed', 'decoBench0', 'decoBench1', 'bedV'
LIE = {STRAW: .30, FELL: .43, BLANKET: .43}      # how high he lies over the place (which is 0.1 over the floor): the game reads it as "h"; a box bed it knows
SMALL = lambda half, back: [(BLANKET, -half + .37, back + 1.19, 180), (FELL, half - .37, back + 1.19, 0)]          # the room behind of a narrow house
RICH = lambda half, back: [(BOX, -half + .72, back + 1.2, 0), (FELL, half - .37, back + 1.19, 0)]
SHOP = lambda half, back: [(STRAW, half - 1.09, back + .64, -90)]                                        # along the wall behind, beside the back door
LIES = {
    'city_narrow_1': SMALL(2.54, -4.34), 'city_narrow_2': SMALL(2.44, -4.14), 'city_narrow_3': SMALL(2.54, -4.24), 'city_narrow_4': SMALL(2.34, -4.54),
    'city_broad_1': [(BOX, -4.14, -2.22, 90), (BLANKET, -4.97, 1.9, 180)], 'city_broad_2': [(BOX, -4.44, -2.42, 90), (BLANKET, -5.27, 2.1, 180)],
    'city_tall_1': [(BOX, 1.92, -3.64, 0)], 'city_inn_1': [(BOX, 7.36, -2.38, 0)], 'city_hall_2': [(FELL, -3.87, 7.0, 180), (FELL, 3.87, 7.0, 0)],
    'city_barracks_1': [(STRAW, x, z, a) for x in (-6.9, -5.4, -3.9) for z, a in ((2.19, 180), (-2.19, 0))] + [(BOX, 6.86, -2.08, 0)],
    'city_keepGreat_1': [(BOX, 3.9, -3.45, 0, 11.4), (BOX, -3.9, -3.45, 0, 11.4)], 'city_keep_1': [(BOX, 3.35, -2.35, 0, 9.5), (BOX, -3.35, -2.35, 0, 9.5)],
    'city_poor_1': [(STRAW, -1.5, -1.62, 0)], 'city_poor_2': [(BLANKET, -1.62, -2.0, 180)],
    'city_baker_1': SHOP(2.48, -3.68), 'city_comber_1': SHOP(2.24, -3.44), 'city_shoemaker_1': SHOP(2.24, -3.54), 'city_cooper_1': SHOP(2.74, -3.74), 'city_dyer_1': SHOP(2.84, -4.04),
    'city_potter_1': SHOP(2.64, -3.64), 'city_smithy_1': SHOP(2.94, -3.84), 'city_weaver_1': SHOP(2.54, -3.64)}
LIES_MEANS = {'city_narrow_1': RICH(2.54, -4.34), 'city_narrow_2': RICH(2.44, -4.14), 'city_narrow_3': RICH(2.54, -4.24), 'city_narrow_4': RICH(2.34, -4.54)}      # under shingles or tiles the couple has a box bed; under straw nobody has


# What is ours to add inside Murray, AD's houses: beds [shape, x, y of the floor, z, turn] for whoever sleeps there, and other things [shape, x, y, z, turn].
# In the hall the jarl's household sleeps on the raised floors along its walls, as was done; Onund on the dais behind his high seat (mine).
INSIDE = {'city_hall_1': {'beds': [('bedV', -4.6, 1.2, -13.6, 0), ('bedV', 4.52, 1.32, -6.7, 0), ('strawBed', -4.5, 1.32, -6.7, 90), ('strawBed', -4.5, 1.32, -3.3, 90)], 'things': [('rug', 0, 1.2, -11.9, 90), ('rug', 3.2, 1.32, -6.7, 0), ('loom', 4.3, 1.32, -2.9, 270), ('shelf', -2.9, 1.2, -14.55, 0)]},
          # the keep: the guard's room, the jarl's own chamber, the look-out's
          'city_keep_1': {'skip': ('wallHanging_1', 'wallHanging_2'), 'beds': [('strawBed', -2.0, 4.5, 3.4, 0), ('strawBed', -2.0, 14.5, 3.4, 0)],
                          'things': [('bearRug', 0, 4.51, .2, 90), ('barrel', -3.5, 4.5, -3.6, 0), ('barrel2', -2.7, 4.5, -4.2, 30), ('grainBin', 3.3, 4.5, -3.8, 40), ('chest', 4.5, 4.5, 1.1, 270), ('stool', 1.9, 4.5, -.9, 0), ('roundShield_2', -4.6, 4.5, 1.2, 90),
                                     ('bearRug', 0, 9.53, .3, 0), ('shelf', -4.9, 9.5, 1.0, 90), ('cradle', 1.5, 9.5, -3.9, 90), ('stool', 1.2, 9.5, .3, 0), ('chair', -3.4, 9.5, 3.5, 135), ('stool', -2.4, 9.5, 3.9, 0),
                                     ('table', -.2, 14.5, 0, 0), ('stool', .9, 14.5, .7, 0), ('stool', -1.1, 14.5, -.6, 0), ('barrel', -3.6, 14.5, 3.5, 0), ('shelf', 4.9, 14.5, 1.0, 270), ('sackPile', -3.4, 14.5, -3.5, 40)]},
          'city_keepGreat_1': {'skip': ('wallHanging_1', 'wallHanging_2'), 'beds': [('strawBed', -3.35, 4.5, 3.9, 0), ('strawBed', 3.45, 17.0, 3.97, 0)],
                               'things': [('bearRug', 0, 4.51, .9, 90), ('barrel', -4.6, 4.5, -4.0, 0), ('grainBin', 4.4, 4.5, -4.0, 40), ('stool', 1.9, 4.5, -.9, 0), ('bearRug', 0, 11.43, .3, 0), ('shelf', -5.9, 11.4, 1.2, 90), ('stool', 1.2, 11.4, .3, 0), ('stool', .9, 17.0, .7, 0), ('stool', -1.1, 17.0, -.6, 0), ('barrel', -4.6, 17.0, 3.7, 0), ('shelf', 5.9, 17.0, 1.2, 270), ('sackPile', -4.4, 17.0, -3.7, 40)]},
          # the soup Osric has for whoever comes, by the door; hangings on the long walls, a cloth before the altar
          'city_church_1': {'things': [('rug', 0, .32, -8.6, 90), ('rug', 0, .32, -5.6, 90), ('basket', 3.7, .3, 3.4, 20), ('barrel', -3.6, .3, 5.9, 0), ('chest', -3.7, .3, 4.4, 90),
                                       ('wallHanging_1', -4.1, 1.7, .2, 90), ('wallHanging_2', 4.1, 1.7, .2, 270), ('wallHanging_3', -4.1, 1.7, -4.4, 90), ('wallHanging_3', 4.1, 1.7, -4.4, 270)]},
          # the old one on Kirkey is poor: a cloth before the altar, the tithe's bin, a basket
          'city_oldChurch_1': {'things': [('rug', 0, .32, -7.5, 90), ('grainBin', 2.75, .3, -3.1, 270), ('basket', -2.9, .3, -4.1, 20)]},
          'city_broad_1': {'skip': ('sackPile',), 'things': [('sackPile', -4.7, .22, -.4, 80)]}, 'city_broad_2': {'skip': ('sackPile',), 'things': [('sackPile', -5.0, .22, -.4, 80)]},      # it stood in the back door
          'city_chapel_1': {'things': [('rug', 0, .32, -4.4, 0), ('chest', -1.3, .3, -7.2, 90), ('wallHanging_2', -2.4, 1.6, .4, 90)]}}


def jambs(e, half, doors):
    """A wall's ends as the game takes them: there they are round and reach on by the wall's half thickness, so that a thick one would close the doorway it ends at. Such an end is drawn in
    (a thin wall's too, since 2026-12-31: the baker's back door, 0.95 m between walls of 0.42, left 0.53 for a man of 0.64)."""
    A, B = np.array(e[:2], float), np.array(e[2:4], float)
    L = float(np.hypot(*(B - A)))
    if half < .12 or L < .05: return e
    u, by = (B - A) / L, [0., 0.]
    for d in doors:
        a = np.radians(d['yaw'])
        for k, p in enumerate((A, B)):
            r = p - (d['x'], d['z'])
            side, deep = r[0] * np.cos(a) - r[1] * np.sin(a), r[0] * np.sin(a) + r[1] * np.cos(a)
            if -.08 < abs(side) - d['w'] / 2 < .25 and abs(deep) < half + .6: by[k] = half - .02
    k = min(1., (L - .02) / max(1e-6, sum(by)))
    A, B = A + u * by[0] * k, B - u * by[1] * k
    return [round(float(v), 3) for v in (*A, *B)]


def drawn(L):
    """The walls of a tower or a gate with their ends drawn in at every doorway (jambs does it for the houses, which say where their doors are). A doorway is what is under a piece that hangs over it from one wall's end to the next,
    or what is between two walls in one line that end over against each other: a gatehouse's room on the walk has nothing over its two (1.15 m wide in the picture, 0.66 for him, who is 0.64: he slid along air beside the jamb)."""
    L = [list(e) for e in L]
    by = {}
    for e in L:
        for f in L:
            if f is e or max(e[4], f[4]) >= 1. or min(e[6], f[6]) - max(e[5], f[5]) < 1.6: continue
            for k in (0, 2):
                for m in (0, 2):
                    way = np.array([f[m] - e[k], f[m + 1] - e[k + 1]]); wide = np.hypot(*way)
                    if not .7 < wide < 2.6: continue
                    out = [np.array(g[i:i + 2]) - np.array(g[2 - i:4 - i]) for g, i in ((e, k), (f, m))]
                    if out[0] @ way > .98 * wide * np.hypot(*out[0]) > 0 and -(out[1] @ way) > .98 * wide * np.hypot(*out[1]) > 0: by[id(e), k] = e[4] - .02
    for e in L:
        for f in L:
            if f is e or f[4] >= 1. or not f[5] < e[5] - 1.2 or not f[6] > e[5] - .6: continue
            for k in (0, 2):
                if min(np.hypot(f[k] - e[0], f[k + 1] - e[1]), np.hypot(f[k] - e[2], f[k + 1] - e[3])) < .08: by[id(f), k] = f[4] - .02
    for f in L:
        a, b = by.get((id(f), 0), 0.), by.get((id(f), 2), 0.)
        n = float(np.hypot(f[2] - f[0], f[3] - f[1]))
        if a + b == 0. or n < .06: continue
        k, u, v = min(1., (n - .05) / (a + b)), (f[2] - f[0]) / n, (f[3] - f[1]) / n
        f[:4] = [f[0] + u * a * k, f[1] + v * a * k, f[2] - u * b * k, f[3] - v * b * k]
    return L


def stepped(L):
    """A length of wall that is higher at its one half, with steps up to it on the walk: the high half's round end stood out over the steps and shut them. It is its two sides and a face set in a little."""
    top = max(e[6] for e in L if e[4] >= 1.)
    for e in L:
        if e[4] < 1. or e[6] < top:
            yield e
            continue
        A, B = sorted((np.array(e[:2], float), np.array(e[2:4], float)), key=lambda p: abs(p[0]))      # the step is in the piece's middle
        u = (B - A) / np.hypot(*(B - A)); v = np.array([-u[1], u[0]]) * (e[4] - .15)
        for P, Q in ((A + v + u * .15, B + v), (A - v + u * .15, B - v), (A + v + u * .45, A - v + u * .45)): yield [*(round(float(x), 3) for x in (*P, *Q)), .15, e[5], e[6]]


def blocks(L, gate=False, stair=False):
    """What is thick beside a doorway. The solid blocks under a stair outdoors, as wide as the stair: in the game their round ends would stand out before the steps and hold him up, so each is its two sides and its lower end instead.
    gate: the same for a small gate's jambs, which are as thick as the wall and closed the whole passage. stair: a stair up a wall, every block of it."""
    for e in L:
        A, B, h = np.array(e[:2], float), np.array(e[2:4], float), e[4]
        if not stair and (h < 1. or not gate and not .5 < e[6] < 5.):
            yield e
            continue
        u = (B - A) / max(1e-6, float(np.hypot(*(B - A)))); v = np.array([-u[1], u[0]]) * (h - .15); t = u * .15
        for P, Q in ((A + v + t, B + v - t), (A - v + t, B - v - t), (A + v + t, A - v + t)): yield [*(round(float(x), 3) for x in (*P, *Q)), .15, e[5], e[6]]


# What a town's roofs are laid with, by where the house stands (Angus, GD, 2026-12-31, after Ross's pictures: shared out by quarter, not house by house, or a town is confetti from afar). Each covering has three shades (what the shape's own is multiplied by); of thatch one in five is new and golden.
COVERS = {'market': (('tile', .72), ('shake', .28)), 'castle': (('tile', .55), ('shake', .45)), 'wall': (('thatch', .62), ('shake', .38)), 'harbour': (('shake', .62), ('thatch', .30), ('tile', .08)), 'town': (('shake', .80), ('thatch', .15), ('tile', .05)), 'village': (('thatch', .62), ('turf', .18), ('shake', .20))}
SHADES = {'shake': ((1, 1, 1), (.98, 1.05, 1.14), (.78, .74, .73), (1.12, 1.15, 1.20)), 'tile': ((1, 1, 1), (.88, .82, .80), (1.06, 1.08, 1.06)), 'thatch': ((1, 1, 1), (.86, .87, .90), (.95, .92, .88), (.80, .80, .80), (1.20, 1.07, .84)), 'turf': ((1, 1, 1), (.90, .92, .86)), 'board': ((1, 1, 1),)}
WALLS = ((1, 1, 1), (.95, .92, .90), (1, .97, .93), (.90, .90, .92), (.97, .94, .97))          # and the house under it: a shade paler, darker, warmer than the next of its kind


def patch(x, z, size, seed):
    """A number from 0 to 1 that changes slowly from place to place."""
    f = lambda i, j: np.modf(abs(np.sin(i * 127.1 + j * 311.7 + seed * 74.7) * 43758.5453))[0]
    u, v = x / size, z / size
    i, j = np.floor(u), np.floor(v)
    a, b = u - i, v - j
    a, b = a * a * (3 - 2 * a), b * b * (3 - 2 * b)
    return float((f(i, j) * (1 - a) + f(i + 1, j) * a) * (1 - b) + (f(i, j + 1) * (1 - a) + f(i + 1, j + 1) * a) * b)


def roofs_on(rows):
    """No small house without its roof, whoever set it down: where a shape whose roof is one of its own (tools/sculpt/city_house.py) stands bare, the roof is laid on it. rows: {name: [the 16 numbers of each]}, as every water has them;
    what is there keeps its number. A henhouse, privies and sheds stood open to the sky in every farmyard until 2026-12-31. How many."""
    n = 0
    for k in [k for k in rows if ROWS.get(k, {}).get('roofs')]:
        R = ROWS[k]['roofs']
        has = {tuple(np.round(q[9:12], 1)) for c in R.values() for q in rows.get(c, [])}
        for q in rows[k]:
            if tuple(np.round(q[9:12], 1)) in has: continue
            L = [R[c] for c in ('thatch', 'shake', 'turf', 'board') if c in R] or list(R.values())
            rows.setdefault(L[int(abs(q[9] * 7 + q[11] * 3)) % len(L)], []).append(np.array([*q[:12], 1., 1., 1., q[15]], float))
            n += 1
    return n


def clad(w, n, x, z, zone='village', wares=None, seed=1):
    """That house with a roof and a shade that suit where it stands: the name of a building water.py knows. Neighbours tend to the same covering, never quite the same shade."""
    if n not in ROWS: return house(w, n, wares=wares)
    roofs = ROWS[n].get('roofs')
    if not roofs: return building(w, n, wares)
    L = [(c, k) for c, k in COVERS[zone] if c in roofs] or [(c, 1.) for c in roofs]
    r = np.random.default_rng([seed, int((x + 5000) * 10), int((z + 5000) * 10)])
    t = np.clip(patch(x, z, 26., seed) * 1.5 - .25 + r.uniform(-.16, .16), 0, .999) if zone in ('town', 'wall') else r.random()
    t *= sum(k for _, k in L)
    for cover, k in L:
        t -= k
        if t < 0: break
    return building(w, n, wares, (cover, int(r.integers(len(SHADES.get(cover, (1,))))), int(r.integers(len(WALLS)))))


def building(w, n, wares=None, look=None):
    """A row as water.py keeps a building: everything about the middle of its plot, its front to the south. wares: what is sold there (south_wares.py) instead of what the row has in the shop. look: its roof's covering, that one's shade and the walls' (clad)."""
    made = w.__dict__.setdefault('_made', {})
    own, made_as = (sold.SHELL[n][wares], f'{n}~{wares}') if wares else ((), n)
    if look: made_as += '/' + '.'.join(str(k) for k in look)
    if made_as in made: return made_as
    q = ROWS[n]
    f, stock = q['foot'], w.stock
    o = {k: [] for k in ('things', 'walls', 'solids', 'rooms', 'slabs', 'seats', 'beds', 'lamps', 'shafts', 'smokes', 'fires', 'benches', 'tables', 'chests', 'use', 'panes', 'lit')}
    y0 = q.get('floor', .22)
    o.update(id={'poor': 'house', 'narrow': 'house', 'tall': 'house', 'broad': 'house', 'merchant': 'house'}.get(q.get('kind', ''), q.get('kind', 'house')), n=0, w=max(f['x1'], -f['x0']) * 2, d=max(f['z1'], -f['z0']) * 2, m=1., big=float((f['x1'] - f['x0']) * (f['z1'] - f['z0']) > 100), what=q.get('what', ''),
             win=[[p['x'], p['z']] for p in q.get('windows', []) if p['y'] < 3.2], floor=True, doors=[], closed=q.get('enter') is False)
    v = q.get('over', f)
    o['roofs'] = [[(v['x0'] + v['x1']) / 2, (v['z0'] + v['z1']) / 2, v['x1'] - v['x0'], v['z1'] - v['z0'], 0.]]
    down = lambda y: y - .3 if y > 2. else -99.                       # what stands upstairs is no pillar down through the rooms under it
    row = lambda name, x, y, z, a=0., s=1.: [name, np.cos(a) * s, 0, -np.sin(a) * s, 0, s, 0, np.sin(a) * s, 0, np.cos(a) * s, x, y, z, 1, 1, 1, 0.]
    o['things'].append(row(n, 0, 0, 0))
    if look: o['things'][0][13:16] = WALLS[look[2]]
    if q.get('roofs'):                                                 # its roof is a shape of its own (tools/sculpt/city_house.py): the covering it was given, or its first
        cover = look[0] if look else next(iter(q['roofs']))
        o['things'].append(row(q['roofs'][cover], 0, 0, 0))
        if look: o['things'][1][13:16] = SHADES.get(cover, ((1, 1, 1),))[look[1]]
    for e in blocks(q.get('walls', [])): o['walls'].append([*jambs(e[:4], e[4], q.get('doors', [])), max(.06, e[4]), e[6], e[5], 0.])
    for d in q.get('doors', []):
        if d['y'] > 1.: continue
        a = float(np.radians(d['yaw']))
        if not d.get('open', True):                                    # shut for good, its leaf drawn with the house: a man went in through it all the same, and so did they
            u, v = np.cos(a) * d['w'] / 2, np.sin(a) * d['w'] / 2
            x, z = d['x'] - np.sin(a) * .12, d['z'] - np.cos(a) * .12
            o['walls'].append([x - u, z + v, x + u, z - v, .08, d['y'] + d['h'] + .1, min([e[5] for e in q.get('walls', [])], default=d['y'] - .3), 0.])
            continue
        leaf = d['leaf'] if d.get('leaf') in stock.shapes else 'bLeaf_1'
        b = stock.box(leaf)
        wide = b[1] - b[0]
        k, h = (d['w'] - .06) / wide, (d['h'] - .04) / (b[5] - min(0, b[4]))
        left = -(d['w'] - .06) / 2
        t = a + buildings.SWING                                        # it stands open in the row; the game shuts it
        u, z = left * np.cos(a) - .03 * np.sin(a), -left * np.sin(a) - .03 * np.cos(a)
        o['doors'].append(dict(x=d['x'], z=d['z'], y=y0 if d['y'] > y0 - 1. else d['y'], a=a, leaf=len(o['things'])))      # (a keep's lower door opens on its ground, not on the hall over it)
        o['things'].append([leaf, np.cos(t) * k, 0, -np.sin(t) * k, 0, h, 0, np.sin(t), 0, np.cos(t), d['x'] + u, d['y'], d['z'] + z, 1, 1, 1, 0.])
    for r in q.get('rooms', []): o['rooms'].append(dict(x0=r['x0'], x1=r['x1'], z0=r['z0'], z1=r['z1'], y=r['y'] + .02, eave=min(r['ceil'], r['top']), ridge=r['top'], along=float(q.get('along', 0)), loft=None))
    o['slabs'] = floors(q.get('stands', []))
    beds = look and look[0] != 'thatch' and LIES_MEANS.get(n) or LIES.get(n)
    if q.get('beds') and not beds: raise SystemExit(f'south_kit.py, LIES: somebody sleeps in {n}, and nothing is said of what he lies on')
    for r in q.get('seats', []): o['seats'].append(dict(x=r['x'], z=r['z'], a=float(np.radians(r['yaw']))))
    for r in q.get('lamps', []): o['lamps'].append(dict(x=r['x'], y=r['y'], z=r['z']))
    for r in q.get('windows', []):                                     # a skin hung in it of an evening, the hearth behind it (lights.gd, _panes); on the street's side its light falls on the ground
        if not r.get('open') and q.get('kind') != 'hall' and (r['x'] * 7.3 + r['y'] * 3.1 + r['z'] * 5.7 + len(n)) % 1. > .5: continue      # upstairs somebody is awake behind every other
        a = float(np.radians(r['yaw']))
        if not r.get('open'):                                          # that one is no hole but a dark recess: its skin hangs in front of the dark
            o['lit'].append(dict(x=r['x'] - np.sin(a) * .03, y=r['y'], z=r['z'] - np.cos(a) * .03, a=a, w=r['w'], h=r['h']))
            continue
        o['lit'].append(dict(x=r['x'] - np.sin(a) * .10, y=r['y'], z=r['z'] - np.cos(a) * .10, a=a, w=r['w'], h=r['h']))
    front = [r for r in q.get('windows', []) if r.get('open') and r['yaw'] == 0 and r['y'] < 3.2]
    if front: o['panes'].append(dict(x=front[0]['x'], y=front[0]['y'], z=front[0]['z'], a=0.))
    for h in q.get('hearths') or ([q['hearth']] if q.get('hearth') else []):
        o['things'].append(row('hearth_base', h['x'], h['y'], h['z'], 0., h.get('size', .6) / .6))
        o['solids'].append([h['x'], h['z'], .42, h['y'] + .45, down(h['y']), len(o['things']) - 1])
        o['fires'].append(dict(x=h['x'], y=h['y'] + .1, z=h['z'], k=1., size=h.get('size', .62), big=False, high=.34))
        o['shafts'].append(dict(x=h['x'], y=h['y'] + .1, z=h['z'], top=q.get('ridge', 6.) - .3))
    s = q.get('smoke')
    if s: o['smokes'].append(dict(x=s['x'], y=s['y'], z=s['z']))
    for t in q.get('things', []):
        if t['n'] == STRAW and beds: continue
        if t['n'] not in stock.shapes or t['n'] in INSIDE.get(n, {}).get('skip', ()) or own and t['n'] not in sold.KEEP[n]: continue
        a = float(np.radians(t.get('yaw', 0.)))
        if t['n'].startswith('wallHanging'):                           # its face is to the room (in the rows of inn and keep it is to the wall)
            r = min(q['rooms'], key=lambda r: abs((r['x0'] + r['x1']) / 2 - t['x']) + abs((r['z0'] + r['z1']) / 2 - t['z']))
            if ((r['x0'] + r['x1']) / 2 - t['x']) * np.sin(a) + ((r['z0'] + r['z1']) / 2 - t['z']) * np.cos(a) < 0: a += np.pi
        o['things'].append(row(t['n'], t['x'], t['y'], t['z'], a, t.get('size', 1.)))
        src = stock.kinds.get(t['n'])
        if src and 'solid' in src[0] and t['y'] < y0 + .5:
            g = src[0]['solid']
            u, z = buildings._spun(g[0], g[1], a - src[0]['yaw'])
            o['solids'].append([t['x'] + u, t['z'] + z, g[2], t['y'] + g[3], down(t['y']), len(o['things']) - 1])
        e = stock.use.get((t['n'], 'use'))
        if e and t['y'] < y0 + .5:                                      # nobody goes up to work: she wove in the air under a loom one floor up
            u, z = buildings._spun(e['dx'], e['dz'], a)
            o['use'].append({**{k: v for k, v in e.items() if k not in ('dx', 'dz', 'da')}, 'x': t['x'] + u, 'z': t['z'] + z, 'a': a + e['da']})
    for k, x, z, a, *up in beds or []:
        y, r = up[0] if up else y0, float(np.radians(a))
        t = r - (0 if k == BOX else np.pi / 2)                            # straw and bench lie along x, their head at its lesser end
        o['things'].append(row(k, x, y, z, t))
        for u in ((0,) if k in (BOX, STRAW) else (-.62, .62)): o['solids'].append([x + np.cos(t) * u, z - np.sin(t) * u, .62 if not u else .36, y + .58, down(y), len(o['things']) - 1])
        o['beds'].append(dict(x=x, y=y + .1, z=z, a=r, **({'h': LIE[k]} if k in LIE else {})))
    more = INSIDE.get(n, {})
    for k, x, y, z, turn in more.get('beds', []) + ([(k, x, y + y0, z, a) for k, x, y, z, a in sold.BED] if own and not q.get('beds') else []):
        o['things'].append(row(k, x, y, z, float(np.radians(turn))))
        o['solids'].append([x, z, .62, y + .58, down(y), len(o['things']) - 1])
        o['beds'].append(dict(x=x, y=y + .1, z=z, a=float(np.radians(turn + (90 if k == 'strawBed' else 0))), **({'h': LIE[k]} if k in LIE else {})))
    for k, x, y, z, turn in more.get('things', []): o['things'].append(row(k, x, y, z, float(np.radians(turn))))
    for k, x, y, z, turn, *lean in own:
        if k not in stock.shapes: raise SystemExit(f'south_wares.py: no shape {k}')
        a, t = float(np.radians(turn)), float(np.radians(lean[0] if lean else 0.))
        r = row(k, x, y0 + y, z, a)
        up, on = np.array([0., 1., 0.]), np.array([np.sin(a), 0., np.cos(a)])
        r[4:10] = [float(v) for v in (*(up * np.cos(t) + on * np.sin(t)), *(on * np.cos(t) - up * np.sin(t)))]
        o['things'].append(r)
        b = stock.box(k)
        if y > .05 or lean or b[5] < .35 or k == 'stool': continue          # what stands on the floor stops him, as long and as broad as it is
        u, v = (b[1] - b[0]) / 2, (b[3] - b[2]) / 2
        half, c, e = min(u, v) * .9, ((b[0] + b[1]) / 2, (b[2] + b[3]) / 2), max(.01, abs(u - v) - .02)
        P = [buildings._spun(c[0] + s * (e if u > v else 0.), c[1] + s * (0. if u > v else e), a) for s in (-1, 1)]
        o['walls'].append([x + P[0][0], z + P[0][1], x + P[1][0], z + P[1][1], half, y0 + b[5], y0 - .1, 0.])
    if not o['doors']:
        d = (q.get('doors') or [dict(x=0., z=f['z1'])])[0]
        o['door'], o['leaf'] = dict(x=d['x'], z=d['z'], y=y0), -1
    made[made_as] = o
    buildings.BUILDINGS.setdefault(made_as, {'id': o['id']})
    return made_as


# The great houses: Murray, AD's by name as soon as he has made them; until then home water's in their place, piece by piece: (kind, which of them, across, deep, turned), first the house itself.
SPECIAL = {'hall': ('city_hall_1', [('longhouse', 5, 0, 0, 0)]), 'keep': ('city_keep_1', [('city_towerDrum_2', 0, 0, 0, 0)]), 'church': ('city_church_1', [('longhouse', 19, 0, 0, 0), ('city_towerHalf_2', 0, -12.6, -.4, 270)]), 'oldchurch': ('city_oldChurch_1', [('longhouse', 19, 0, 0, 0)])}


def special(w, p, kind_, x, z, turn=0., y=None, **o):
    """Sets down one of the great houses, or what stands in for it."""
    name, parts = SPECIAL[kind_]
    if name in ROWS: return p.house(building(w, name), x, z, turn, y=y, edge=2, **o)
    for k, like, u, v, t in parts:
        q = spun(u, v, np.radians(turn))
        if k in ROWS and ROWS[k]['kind'] == 'wall': w.__dict__.setdefault('_later', []).append((k, x + q[0], z + q[1], y, np.radians(turn + t), p))
        else: y = p.house(k, x + q[0], z + q[1], turn + t, y=y, edge=2, like=like, **o)
    return y


def house(w, n, turn=0, wares=None):
    """The name of a building water.py knows for the house n: Murray, AD's own, or what stands in for it until it is made."""
    return building(w, n, wares) if n in ROWS else INSTEAD[kind(n)][0]

"""Akkerey outside the walls: roads, brooks, the villages Humleby, Epleton, Sildevik and Tarwick, the fields, hedges, orchards and woods (Vern, for Angus, GD, 2026-12-29). Turns in degrees: 0 looks south, 90 east."""
import numpy as np
from water import *
import south_kit as kit, wild
from south_town import beside, heap, any_, GOODS, rng as town_rng

rng = np.random.default_rng(311)
FARM = ('barrel', 'crate', 'sackPile', 'barrel2')


def go(P, k): return [tuple(p) for p in P[k:]]


def roads(ak, west, east):
    """west, east: where the ways out of the two side gates begin (x, z, y), and which way they go (x, z)."""
    (wx, wz, wy), (ux, uz) = west
    (ex, ez, ey), (vx, vz) = east
    # the brooks first: a road ends on a bank and a bridge goes over
    ak.river([(-376, 306), (-362, 276), (-352, 246), (-354, 214), (-342, 176), (-330, 140), (-326, 118)], 2.6, 1.0)
    ak.river([(470, 226), (446, 204), (424, 181), (404, 152), (386, 122)], 2.4, .8)
    ak.river([(357, 90), (346, 82), (336, 72), (326, 60)], 2.2, .6)
    R = {
        'west': [(wx, wz), (wx + ux * 10, wz + uz * 10), (-168, 262), (-215, 248), (-262, 236)],
        'humleby': [(-262, 236), (-290, 240), (-318, 243), (-346, 243)],
        'far west': [(-360, 239), (-384, 230), (-424, 196), (-460, 140), (-474, 70), (-470, 0), (-458, -70), (-448, -126)],
        'sildevik': [(-262, 236), (-254, 212), (-252, 186), (-254, 172)],
        'strand west': [(-150, 372), (-196, 362), (-246, 338), (-290, 302), (-318, 262), (-318, 243)],
        'east': [(ex, ez), (ex + vx * 10, ez + vz * 10), (172, 252), (216, 236)],
        'epleton': [(216, 236), (262, 244), (305, 248), (352, 232), (390, 205), (417, 188)],
        'torgnes': [(430, 172), (454, 136), (474, 80), (480, 10), (474, -44), (470, -70)],
        'tarwick': [(216, 236), (222, 212), (226, 190), (226, 178)],
        'strand east': [(150, 371), (206, 354), (256, 322), (290, 284), (305, 248)],
        'north west': [(-168, 262), (-176, 236), (-160, 200), (-128, 128), (-112, 60), (-100, -20), (-72, -100), (-36, -170), (-8, -230), (4, -290), (8, -326)],
        'north east': [(172, 252), (166, 214), (146, 160), (130, 90), (112, 20), (88, -60), (50, -130), (12, -196), (-8, -230)]}
    for k, P in R.items():
        thin = k.startswith('north')
        ya = wy if k == 'west' else ey if k == 'east' else None
        ak.road(P, 2.2 if thin else 3.6 if k in ('west', 'east', 'humleby', 'epleton') else 3., 'earth' if thin or k.startswith('strand') else 'gravel', steep=.2 if thin else .15, ya=ya)
    ak.bridge((-346.5, 243), (-359.5, 239.4), 3.2, .5)
    ak.bridge((417, 188), (430, 172), 3.2, .5)
    ak.dig(Line([(-351.6, 250), (-352.4, 236)], 3.2), 3.9, 1.2)          # the road's bank had half filled the brook under the bridge
    ak.path([(-448, -126), (-430, -142), (-424, -150)])
    ak.path([(-470, 0), (-500, 12), (-528, 34)])
    ak.path([(8, -326), (30, -340), (34, -372), (10, -394), (-14, -402)])
    return R


def signs(ak):
    """Where ways part: a carved post, or a stone with a face like a hand (signposts, as the brief asks: no words on them)."""
    for n, x, z, t in (('dragonPost', -174, 256, 90), ('runestone_1', -266, 230, 120), ('dragonPost', 178, 246, 270), ('runestone_2', 211, 230, 200), ('runestone_1', -322, 248.4, 180), ('runestone_2', 309, 253.6, 180), ('dragonPost', -156, 367, 90), ('dragonPost', 157, 366, 270), ('trailStone_1', -14, -226, 0), ('varde', -16, -406, 0), ('runestone_1', 468, -36, 90),
                       ('cairn_1', -532, 38, 0)): ak.put(n, x, z, t)
    for k in range(9):                                                 # an old ring of stones on the west arm's height
        a = 2 * np.pi * k / 9
        ak.put(('trailStone_1', 'runestone_2', 'trailStone_2')[k % 3 if k % 4 else 0], -500 + 8 * np.cos(a), 62 + 8 * np.sin(a), float(np.degrees(np.pi / 2 - a)), 1.7 if k % 3 != 1 else 1.)


def hedge(ak, points, gaps=(), trees=.05):
    """A hedgerow: thorn and hazel shoulder to shoulder, here and there a tree let grow; gaps: (x, z, wide)."""
    wild.again('south', (rng, town_rng), 'hedge', points[0])
    P = along(np.array(points, float), .95)[:, :2]
    ak.clear(Line(points, 5.))
    for k, (x, z) in enumerate(P):
        if any(np.hypot(x - g[0], z - g[1]) < g[2] / 2 for g in gaps): continue
        x, z = x + rng.normal() * .22, z + rng.normal() * .22
        if ak._at(ak.kept, x, z) > .3 and ak.busy[int((z - ak.z0) / ak.step), int((x - ak.x0) / ak.step)]: continue
        if rng.random() < trees: ak.put(any_('elm_1', 'oak_1', 'birch_2'), x, z, float(rng.uniform(0, 360)), float(rng.uniform(.6, .85)))
        else: ak.put(any_('bush_1', 'bush_2', 'bush_3'), x, z, float(rng.uniform(0, 360)), float(rng.uniform(1.15, 1.6)))


def orchard(ak, x, z, turn, rows, n, every=6.2):
    """Apple trees in crooked rows, the grass cut short under them, skeps for the bees."""
    wild.again('south', (rng, town_rng), 'orchard', (x, z))
    a = np.radians(turn)
    for i in range(rows):
        for j in range(n):
            u, v = (i - (rows - 1) / 2) * every + rng.normal() * .35, (j - (n - 1) / 2) * every + rng.normal() * .35
            p = spun(u, v, a)
            if ak.busy[int((z + p[1] - ak.z0) / ak.step), int((x + p[0] - ak.x0) / ak.step)] or ak.y(x + p[0], z + p[1]) < 1.5: continue
            ak.put(any_('apple_1', 'apple_2') if 'apple_1' in ak.w.stock.shapes else any_('elm_1', 'elm_2', 'oak_2'), x + p[0], z + p[1], float(rng.uniform(0, 360)), float(rng.uniform(.9, 1.1)) * (1 if 'apple_1' in ak.w.stock.shapes else .42))
    ak.clear(Box(x, z, rows * every, n * every, turn))


def houses(p, line, kinds, side, back=(3., 7.), gap=(5., 13.), start=2., turn=9., what=('farmer', 'weaver', 'fisher')):
    """Houses along a road, none like its neighbour: some near it, some drawn back, none quite square to it. side: 1 to the right as one goes, -1 to the left. A kind may be (kind, {name, what, new}): new is a house of the villages' own kit in its place (Place.instead)."""
    wild.again('south', (rng, town_rng), f'houses {side}', line[0])
    P = along(np.array(line, float), .5)[:, :2]
    far = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(P, axis=0).T))])
    on = lambda t: np.array([np.interp(t, far, P[:, 0]), np.interp(t, far, P[:, 1])])
    t, out = start, []
    for k in kinds:
        k, o = k if isinstance(k, tuple) else (k, {})
        o = dict(o)
        new, aside = o.pop('new', None), o.pop('aside', (0., 0.))
        if k.startswith('city_'): k = kit.clad(p.w, k, float(on(t)[0]), float(on(t)[1]))
        B = p.w.building(k, o.pop('like', None), o.get('what'))
        while t + B['w'] / 2 < far[-1]:
            m = t + B['w'] / 2
            u = on(m + 1.5) - on(m - 1.5)
            u /= np.linalg.norm(u)
            v = np.array([-u[1], u[0]]) * side
            c = on(m) + v * (1.6 + rng.uniform(*back) + B['d'] / 2)
            a = float(np.degrees(np.arctan2(-v[0], -v[1])) + rng.uniform(-turn, turn))
            if p.free(k, *c, a, gap=2., like=B['n'], steep=3.):
                o = {'what': any_(*what), **o}
                if new: out.append(p.instead(k, new, float(c[0]), float(c[1]), a, like=B['n'], aside=aside, **o))      # the road is measured by the old one: so all the rest stands where it stood
                else:
                    p.house(k, float(c[0]), float(c[1]), a, like=B['n'], **o)
                    out.append(p.lots[-1])
                t += B['w'] + rng.uniform(*gap)
                break
            t += 1.
        else: print('no room for', k, 'in', p.name)
    return out


def farmyard(p, lots, much=.8, gone=False):
    """Round each house what such people have: wood, a bed of leeks, tubs, a bench in the sun. gone: yards.dress lays all of it later and better, so these only keep their numbers (Isle.ghosts), and whatever is laid after them stands as it stood."""
    ak, n0 = p.isle, len(p.isle.todo)
    for q in lots:
        B = q[0]
        w2, d2 = B['w'] / 2, B['d'] / 2
        def put(n, u, v, t=0., s=1., r=1.):
            m = spun(u, v, q[4])
            x, z = q[1] + m[0], q[2] + m[1]
            if not ak.busy[ak._win(x, z, r)].any() and ak.y(x, z) > .8 and all(np.hypot(x - o[2], z - o[3]) > r + .8 for o in ak.todo if o[0] == 'set'): beside(p, q, n, u, v, t, s)
        if rng.random() < much: put('woodpile', w2 + .7, rng.uniform(-d2 + 1, d2 - 1), 90)
        if rng.random() < much: put(any_('barrel', 'brineTub', 'sackPile'), any_(-1, 1) * (w2 - .7), d2 + .7)
        if rng.random() < .5: put('bench', any_(-1, 1) * w2 * .55, d2 + .6)
        if rng.random() < .55: put('kitchenPlot', -w2 - 2.6, rng.uniform(-2, 2), 90, 1., 1.8)
        if rng.random() < .35: put('choppingBlock', w2 + 2.2, d2 * .4, float(rng.uniform(0, 360)))
        if rng.random() < .3: put('beeSkeps', -w2 - 1.2, -d2 - 1.6, 180)
        if rng.random() < .4: put('flowerBed_1', any_(-1, 1) * w2 * .5, d2 + .8)
        if rng.random() < .5: put(any_('elm_1', 'oak_1', 'birch_1', 'elm_3'), any_(-1, 1) * (w2 + 4.5), -d2 - 2.5, float(rng.uniform(0, 360)), float(rng.uniform(.75, 1.05)), 2.4)
    if gone: ak.ghosts += ak.todo[n0:]


def moved(ak, n, at, to, turn=None):
    """What was set down at one place stands at another. The wild round both grows as if nothing had been moved (the water's one stream of numbers: Isle.by_rule), and only what would stand in it is left out (yards.dress)."""
    k = min((k for k, q in enumerate(ak.todo) if q[0] == 'set' and q[1] == n), key=lambda k: np.hypot(ak.todo[k][2] - at[0], ak.todo[k][3] - at[1]))
    q = ak.todo[k]
    ak.todo[k] = (*q[:2], *to, q[4] if turn is None else float(np.radians(turn)), *q[5:])
    ak.__dict__.setdefault('shifted', []).append((*to, 2.6))


def heart(p, x, z):
    """The fire and the logs about it, laid before the houses were, are moved to where the houses have left an open middle."""
    fx, fz = p.focus
    for q in [q for q in p.isle.todo if q[0] == 'set' and q[1] in ('campfire_base', 'logSeat') and np.hypot(q[2] - fx, q[3] - fz) < 3]: moved(p.isle, q[1], q[2:4], (q[2] + x - fx, q[3] + z - fz))
    p.focus = (x, z)


def villages(w, ak, R):
    H = ak.place('humleby', 'village', -322, 236, r=70)
    H.hearth(-322, 233.5)
    L = houses(H, [(-268, 237), (-290, 240), (-318, 243), (-344, 243)], [('city_broad_1', {'name': 'tyra', 'new': 'broad1'}), ('city_narrow_2', {'name': 'leofrun', 'what': 'weaver', 'new': 'gable3'}), ('longhouse', {'name': 'gudrod', 'like': 5, 'what': 'farmer', 'new': 'farm1'})], -1, start=4)      # north of the road
    L += houses(H, [(-274, 238), (-318, 243), (-344, 243)], [('city_narrow_1', {'name': 'esbern', 'new': 'gable2'}), ('byre', {'new': 'byre1'}), ('city_poor_1', {'new': 'cot1'})], 1, start=2)
    L += houses(H, [(-362, 239), (-384, 230), (-410, 208)], [('city_broad_2', {'new': 'inn1', 'aside': (-4., -2.5)}), ('store', {'new': 'store4'})], -1, start=1)
    L += houses(H, [(-362, 239), (-384, 230), (-410, 208)], [('city_poor_2', {'new': 'cot3'}), ('city_narrow_4', {'new': 'gable4'})], 1, start=1)
    farmyard(H, L, gone=True)
    H.put('well', -311, 236.5, 200).put('stall_1', -330, 238.6, 180)
    moved(ak, 'stall_1', (-330, 238.6), (-327.6, 236.9), 121)          # on the trodden earth by the fire, its face to it
    for x, z, a, wd, dp, k in ((-292, 208, 8, 30, 20, 'plough'), (-300, 268, -8, 26, 18, 'plough'), (-392, 262, 30, 30, 20, 'plough'), (-404, 168, 40, 34, 24, 'hay'), (-380, 190, 32, 24, 16, 'plough')): ak.field(x, z, wd, dp, k, a)
    hops(ak, -331, 268, 4); hops(ak, -280, 254, -6, 3)
    H.sound('orchard', -322, 240, 40).sound('field', -396, 240, 40)

    E = ak.place('epleton', 'village', 306, 240, r=70)
    E.hearth(300, 239)
    L = houses(E, [(262, 244), (305, 248), (352, 232), (372, 220)], [('city_narrow_3', {'name': 'wynfled', 'new': 'gable1'}), ('longhouse', {'name': 'oswy', 'like': 2, 'new': 'farm3'}), ('city_poor_1', {'new': 'cot2'}), ('city_broad_2', {'name': 'gyrid', 'what': 'weaver', 'new': 'broad3'})], -1, start=3)
    L += houses(E, [(262, 244), (290, 248), (330, 241), (372, 220)], [('city_broad_1', {'name': 'dunstan', 'new': 'broad2'}), ('byre', {'new': 'byre2'}), ('city_narrow_4', {'new': 'house2'}), ('store', {'new': 'store6'}), ('city_poor_2', {'new': 'cot1'})], 1, start=6)
    farmyard(E, L, gone=True)
    E.put('well', 314, 240, 150).put('cart', 292, 252.5, 100).put('stall_2', 309, 234, 0)
    heart(E, 299.2, 252.4)                                            # where the track meets the street: between the two houses it stood in before, a log lay in Dunstan's wall
    moved(ak, 'well', (314, 240), (315.6, 239.8)); moved(ak, 'stall_2', (309, 234), (295.4, 250.9), 95)
    for x, z, t, r, n in ((282, 208, 6, 5, 4), (338, 200, -14, 5, 5), (352, 264, 20, 5, 4), (262, 276, -10, 4, 4)): orchard(ak, x, z, t, r, n)
    for x, z, a, wd, dp, k in ((262, 218, 0, 18, 16, 'plough'), (396, 238, 40, 30, 20, 'hay'), (440, 170, 50, 26, 18, 'plough')): ak.field(x, z, wd, dp, k, a)
    E.sound('orchard', 306, 244, 44).sound('orchard', 338, 204, 30)

    S = ak.place('sildevik', 'hamlet', -254, 184, r=46)
    S.hearth(-261, 186, seats=5)
    L = houses(S, [(-258, 222), (-253, 200), (-252, 184), (-254, 172)], [('city_poor_2', {'name': 'bo', 'what': 'fisher', 'new': 'cot3'}), ('city_narrow_2', {'name': 'asfrid', 'what': 'fisher', 'new': 'veranda2'})], 1, start=6, back=(5, 8))
    L += houses(S, [(-258, 222), (-253, 200), (-252, 184), (-254, 172)], [('city_narrow_4', {'name': 'mildrith', 'what': 'weaver', 'new': 'gable1'}), ('city_poor_1', {'name': 'vagn', 'what': 'fisher', 'new': 'hut1'})], -1, start=5, back=(3, 5))
    farmyard(S, L, .6, gone=True)
    shore(ak, S, -254, 172, 'boathouse', 1, 'boathouse1')
    for x, z, n, t in ((-268, 176, 'fishRack', 80), (-272, 180, 'fishRack', 80), (-243, 175, 'netRack', 5), (-239, 178, 'netRack', 175), (-247, 178, 'brineTub', 0)): S.put(n, x, z, t)

    T = ak.place('tarwick', 'hamlet', 226, 194, r=46)
    T.hearth(217, 196, seats=5)
    L = houses(T, [(219, 226), (222, 212), (226, 192), (226, 178)], [('city_narrow_1', {'name': 'ethelfled', 'what': 'farmer', 'new': 'gable4'}), ('city_poor_1', {'name': 'tue', 'what': 'fisher', 'new': 'cot2'})], 1, start=4, back=(6, 9))
    L += houses(T, [(219, 226), (222, 212), (226, 192), (226, 178)], [('city_broad_1', {'name': 'rane', 'what': 'smith', 'new': 'broad1'}), ('store', {'new': 'store5'})], -1, start=4, back=(3, 5))
    farmyard(T, L, .6, gone=True)
    shore(ak, T, 226, 178, 'boathouse', -1, 'boathouse1t')
    # where they burn tar: ash in trodden earth, the kettle over the embers
    ak.paint('earth', (205.5, 188.6, 4.4), 1.6).paint('ash', (206, 187.6, 1.3), 1.1).paint('ash', (203, 190, 1.0), .9).clear((205.5, 188.6, 5.2), True)
    for x, z, n, t in ((206, 187.6, 'cauldron', 0), (205.6, 187.9, 'charPile', 20), (203, 190, 'charPile', 60), (208.4, 190.4, 'barrel', 0), (241, 184, 'timber', 90), (241.6, 185, 'timber', 86), (242, 188, 'bigLog', 100), (236, 190, 'choppingBlock', 10), (243, 181, 'woodpile', 0)): T.put(n, x, z, t)
    return H, E, S, T


def shore(ak, p, x, z, kind, side, new=None):
    """A village's way to the water, northward: from the road's end down over the sand, a jetty with boats, a boathouse beside it."""
    n = z
    while ak.y(x, n) > .75 and n > z - 60: n -= .5
    ak.road([(x, z), (x, n + 1)], 2.4, 'earth', steep=.3, keep=False)
    p.jetty(x, n + 1.5, 180, 16, boats=[('small', 1, 7), ('small', -1, 9)])
    if new: p.instead(kind, new, x + side * 12, n + 7.5, 180)
    else: p.house(kind, x + side * 12, n + 7.5, 180)
    p.sound('harbour', x, n - 2, 30)


def hops(ak, x, z, turn, rows=4):
    """Hop poles in rows, green to the top."""
    a = np.radians(turn)
    for i in range(rows):
        for j in range(5):
            q = spun((j - 2) * 2.6, (i - rows / 2) * 3.0, a)
            if ak.busy[int((z + q[1] - ak.z0) / ak.step), int((x + q[0] - ak.x0) / ak.step)]: continue
            ak.put('bPost_1', x + q[0], z + q[1], float(rng.uniform(0, 360)), 1.0, solid=(.1, 2.6))
            for h in (.2, .95, 1.6): ak.put('bush_2', x + q[0], z + q[1], float(rng.uniform(0, 360)), .62 - h * .08, y=ak.y(x + q[0], z + q[1]) + h, solid=0)
    ak.clear(Box(x, z, 16, rows * 3 + 4, turn))
    ak.__dict__.setdefault('hops', []).append(Box(x, z - 1.5, 13, rows * 3 + 1.5, turn))      # nobody's yard (yards.py)


def growth(ak):
    """Hedges along roads and between fields, woods, meadows."""
    hedge(ak, [(-176, 268), (-215, 255), (-256, 244)]); hedge(ak, [(-228, 239), (-256, 228)])
    hedge(ak, [(-276, 222), (-310, 219)], trees=.1); hedge(ak, [(-276, 197), (-310, 194)]); hedge(ak, [(-312, 280), (-286, 284)]); hedge(ak, [(-424, 188), (-452, 142), (-462, 100)]); hedge(ak, [(-376, 280), (-408, 262), (-418, 244)])
    hedge(ak, [(180, 256), (216, 245), (258, 252)]); hedge(ak, [(232, 230), (252, 233)]); hedge(ak, [(262, 192), (300, 190)], trees=.1); hedge(ak, [(318, 184), (356, 182)]); hedge(ak, [(376, 262), (412, 246)]); hedge(ak, [(462, 134), (482, 84), (490, 30)])
    hedge(ak, [(186, 340), (240, 312), (270, 282)]); hedge(ak, [(-184, 350), (-236, 326), (-276, 296)])
    ak.wood([(-80, -330), (76, -330), (70, -210), (88, -110), (60, -60), (-60, -60), (-104, -130), (-90, -240)], 'leaf', .85)      # the long wood
    ak.wood([(-520, -60), (-480, -130), (-420, -110), (-410, -40), (-440, 20), (-490, -10)], 'leaf', .7)
    ak.wood([(-300, 330), (-250, 352), (-200, 384), (-170, 380), (-230, 316), (-290, 300)], 'leaf', .6)
    ak.wood([(500, -40), (548, 10), (520, 120), (470, 190), (500, 60)], 'leaf', .75)
    ak.wood([(330, 330), (380, 300), (410, 262), (360, 290), (318, 306)], 'birch', .6)
    ak.wood([(-470, 250), (-430, 290), (-440, 240)], 'birch', .8)
    ak.clear(Line([(-150, 372), (150, 372)], 40.))
    ak.wild('meadow', .8)

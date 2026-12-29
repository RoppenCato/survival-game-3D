"""What fills Steinborg beside its houses and walls: the Long Quay with its ships, the market, the churchyard, the castle's yard, wells, gardens, woodpiles, trees, signs of work (Vern, for Angus, GD, 2026-12-29).
south.py calls each part in turn. Turns in degrees, as everywhere in water.py: 0 looks south, 90 east."""
import numpy as np
from water import *
import buildings
import south_city as city, south_kit as kit

rng = np.random.default_rng(77)
any_ = lambda *L: L[int(rng.integers(len(L)))]


def beside(p, lot, n, u, v, turn=0., size=1., **o):
    """A thing by a house, in the house's own directions: u to its right as one looks at it from its street, v out of its door."""
    B, x, z, y, a, _, _ = lot
    q = spun(u, v, a)
    p.put(n, float(x + q[0]), float(z + q[1]), float(np.degrees(a) + turn), size, **o)


def heap(p, x, z, kinds, r=1.5, n=5):
    """Goods that stand together: barrels, chests, sacks."""
    at = []
    for _ in range(60):
        if len(at) >= n: break
        a, d = rng.uniform(0, 2 * np.pi), r * np.sqrt(rng.random())
        q = x + d * np.cos(a), z + d * np.sin(a)
        if all(np.hypot(q[0] - b[0], q[1] - b[1]) > .86 for b in at): at.append(q)
    for q in at: p.put(any_(*kinds), round(q[0], 2), round(q[1], 2), float(rng.uniform(0, 360)))


GOODS = ('barrel', 'barrel2', 'crate', 'crate2', 'barrel', 'sackPile')


# ---------------------------------------------------------------- the Long Quay

QUAY_Y = 1.2
SHEDS = [(-98, 'city_broad_1', 'fisher', 'shed'), (-84, 'city_narrow_2', 'fisher', 'tove'), (-70.5, 'city_merchant_2', 'merchant', ''), (-58, 'city_narrow_4', 'fisher', 'aage'), (-46.5, 'city_poor_2', 'fisher', 'alfric'), (-21, 'city_merchant_1', 'merchant', 'inn'),
         (21.5, 'city_merchant_1', 'merchant', 'palne'), (45, 'city_narrow_3', 'fisher', 'net'), (56, 'city_tall_3', 'merchant', ''), (69, 'city_broad_2', 'merchant', 'store'), (84, 'city_merchant_2', 'merchant', ''), (97, 'city_narrow_1', 'fisher', 'sail')]
JETTIES = (-88., -44., 0., 44., 88.)
# who lies there: which ship, at which jetty, on which side, how far out her middle is, and what she wears
SHIPS = [('knarr', -88, 1, 14.5, {'sail_a': 'bone', 'pattern': 'plain', 'paint_a': 'yellow', 'rail': 'bare', 'tar': 'oiled'}), ('karve', -44, -1, 11, {'sail_a': 'blue'}), ('knarr', 44, -1, 14, {'sail_a': 'brown', 'pattern': 'plain', 'rail': 'bare', 'tar': 'dark'}),
         ('skeid', 88, -1, 18, {'sail_a': 'red', 'head': 'dragon', 'paint_a': 'red', 'paint_b': 'yellow', 'tar': 'black'}), ('snekke', 88, 1, 15, {'sail_a': 'red', 'head': 'dragon', 'tar': 'black'}), ('faering', -44, 1, 8, {'sail_a': 'bone', 'pattern': 'plain', 'rail': 'bare'})]


def harbour(w, ak, p):
    y = QUAY_Y
    q = Box(0, 389.5, 224, 11)
    ak.terrace(q, y, edge=1.2, face='stone')
    ak.kept = np.maximum(ak.kept, (deep_in(ak.x, ak.z, q, 4.) > -.6) * 1.)
    ak.dig(Box(0, 414, 260, 36), -3.2, 2.)
    ak.paint('cobble', Box(0, 389.2, 222, 10.4), 1.)
    for k, (x, n, what, name) in enumerate(SHEDS):
        kit.building(w, n)
        d = kit.size(n)[1]
        z = float(np.interp(x, [-150, -95, -40, 0, 45, 100, 150], [372, 374, 377, 378, 377, 374, 371])) - 3.5 - 1.1 - d / 2 - rng.random() * .8
        p.house(n, x, z, float(rng.uniform(-4, 4)), y=2.55, edge=2.2, name=name or f'strand{k}', what=what)
        a = x + (kit.size(n)[0] / 2 + .9) * (1 if k % 2 else -1)
        if rng.random() < .8: heap(p, a, z + d / 2 + 1.0, GOODS, 1.0, 3)
    for x in JETTIES: p.jetty(x, 395.2, 0, 26 if x else 30, wide=3.)
    p.pier = {'x': 0., 'z': 421., 'dx': 0., 'dz': 1.}
    for k, x, s, out, look in SHIPS:
        half = {'faering': .9, 'karve': 1.5, 'snekke': 1.7, 'skeid': 2.0, 'knarr': 2.5}[k]
        w.v['v_boats'].append({'x': round(x + s * (1.5 + half + .5), 2), 'z': round(395 + out, 2), 'yaw': round(float(rng.uniform(-.03, .03)), 3), 'big': True, 'ship': k, 'look': look, 'l': 0.})
    for x, n in ((-104, 5), (-76, 6), (-60, 4), (-30, 6), (-13, 4), (16, 5), (31, 6), (60, 7), (75, 5), (104, 5)): heap(p, x, 389 + rng.uniform(-2, 2.6), GOODS, 1.9, n)
    for x, z, n, t in ((-96, 387, 'netRack', 10), (-68, 392, 'netRack', 175), (-52, 386.5, 'fishRack', 90), (-34, 385.5, 'brineTub', 20), (27, 386, 'cart', 200), (52, 392, 'timber', 80), (52.2, 392.7, 'timber', 84), (53, 391.4, 'timber', 77), (68, 386.5, 'dryingRack', 0), (-20, 392.5, 'bench', 180),
                       (12, 386, 'lantern', 0), (-12, 386, 'lantern', 0), (96, 388, 'cart', 40), (-120, 388, 'fishRack', 30), (-128, 384, 'netRack', 60), (124, 386, 'fishRack', 80), (131, 389, 'netRack', 110)): p.put(n, x, z, t)
    for x, z, t in ((-126, 392.5, 20), (-133, 391, -10), (122, 392, 15), (129, 391.5, 30), (137, 390, 5)): p.put('beachedBoat', x, z, t)
    p.sound('harbour', -30, 392, 46).sound('harbour', 50, 392, 46)
    p.focus = (0, 384)


# ---------------------------------------------------------------- the streets' edges

def edges(w, ak):
    """Where a street runs along a slope: a low wall of stones on the side that falls away, the bank on the other side held by stones. Gives where they stand."""
    K, S = buildings.FACES['stone'], city.STREETS
    boxes = [(q[1], q[2], q[0]['w'] / 2, q[0]['d'] / 2, q[4]) for q in ak.lots]
    def open_(p, k, r):                                                # no house, no other street, no square there
        for b in boxes:
            if abs(b[0] - p[0]) < 14 and abs(b[1] - p[1]) < 14:
                m = spun(p[0] - b[0], p[1] - b[1], -b[4])
                if abs(m[0]) < b[2] + r and abs(m[1]) < b[3] + r: return False
        for n, q in S.items():
            if n != k and np.min(np.hypot(*(city.street(n)[:, :2] - p).T)) < q[0] / 2 + r + .3: return False
        return all(city.oval(p[0], p[1], q, 4.) > 1.1 for q in city.SQUARES.values())
    low = up = 0
    for k, q in S.items():
        if k in ('strand', 'gateway', 'westgate', 'eastgate'): continue
        L = city.street(k)
        T, N = city.side(L)
        for s in (-1, 1):
            half = q[0] / 2
            kind = []
            for p, n in zip(L, N):
                e, f = p[:2] + s * n * (half + .45), p[:2] + s * n * (half + 2.3)
                d = ak.y(*f) - p[2]
                kind.append(0 if not open_(e, k, .7) else -1 if d < -1.25 else 1 if d > 1.1 else 0)
            i = 0
            while i < len(L):
                j = i
                while j + 1 < len(L) and kind[j + 1] == kind[i]: j += 1
                if kind[i] and j - i >= 3:
                    P = [tuple(L[m, :2] + s * N[m] * (half + (.45 if kind[i] < 0 else .75))) for m in range(i, j + 1, 2)]
                    if len(P) > 1:
                        if kind[i] < 0: ak.wall(P, 'low'); low += 1
                        else: bank(w, ak, P, L[i:j + 1:2, 2], s * N[i:j + 1:2], K); up += 1
                i = j + 1
    print('streets:', low, 'low walls on the falling side,', up, 'banks held by stones')


def bank(w, ak, P, Y, N, K):
    g = K['size']
    for a, b, y, n in zip(P, P[1:], Y, N):
        a, b = np.array(a), np.array(b)
        m, L = (a + b) / 2, float(np.linalg.norm(b - a))
        u = (b - a) / L
        v = np.array([u[1], -u[0]])
        if v @ n > 0: v = -v                                           # out, toward the street
        top = min(ak.y(*(m - v * 1.5)) + .12, y + 3.4)
        h, k = top, 0
        while h > y - .3:
            q = m + v * K['batter'] * k
            h -= K['step']
            f = 1. if rng.random() < .5 else -1.
            w.row(w.any_of(K['shape']), (u[0] * g[0] * f * L / K['long'] * 1.03, 0, u[1] * g[0] * f * L / K['long'] * 1.03, 0, g[1], 0, -v[0] * g[2] * f, 0, -v[1] * g[2] * f), (q[0], h, q[1]), [.84 + .16 * rng.random()] * 3)
            k += 1
        w.walls.append([*np.round((*a, *b), 3), .35, round(top - .1, 3), round(y - 1, 3), 0.])


# ---------------------------------------------------------------- squares, yards, trees

STALLS = [(-9, 288, 240), (-10.5, 294, 275), (-6.5, 299.5, 320), (-1, 285.8, 200), (7.5, 283.6, 170), (15.5, 287.4, 130), (18.5, 300, 60), (12.5, 302.4, 15), (4, 292.6, 0), (4.2, 296, 180), (10.5, 292.2, -5), (10.8, 295.6, 175)]


def market(w, ak, p):
    for k, (x, z, t) in enumerate(STALLS):
        p.put(('stall_1', 'stall_2')[k % 2], x, z, t)
        a = np.radians(t)
        if k % 3 != 2: heap(p, x + 1.9 * np.cos(a) + .6 * np.sin(a), z - 1.9 * np.sin(a) + .6 * np.cos(a), GOODS, .8, 2)      # the seller stands the way it is turned, whoever buys on its other side
    p.put('well', -3.5, 304, 30).put('cart', 22, 295, 100).put('trough', -5.6, 304.8, 40)
    p.focus = (5, 299)
    p.market = before(STALLS, ((-2., 305.6, 230), (-4.6, 302.3, 40), (9, 291, 100), (10.6, 291.4, 280), (-1, 288, 140), (.4, 286.8, 320)))
    p.sound('market', 6, 293, 34)


def before(stalls, more=()):
    """Where those stand who look at what is on the stalls: two before each, and a few by the well."""
    out = []
    for x, z, t in stalls:
        a = np.radians(t)
        for u in (-.8, .75):
            m = spun(u, -1.5 - rng.uniform(-.1, .5), a)
            out.append([round(float(x + m[0]), 2), round(float(z + m[1]), 2), round(float(a + rng.uniform(-.25, .25)), 3)])
    return out + [[x, z, round(float(np.radians(t)), 3)] for x, z, t in more]


def small(w, ak, lower, upper):
    """The cloth market in the upper town, the mint's corner, the square under the castle."""
    C = ((4, 168, 340), (9.5, 169.5, 355), (22, 158, 160), (26.5, 160.5, 140))
    for x, z, t in C: upper.put(any_('stall_1', 'stall_2'), x, z, t)
    upper.market = before(C, ((14.8, 165.4, 220), (11.6, 162.8, 60)))
    upper.put('well', 13, 164, 80).put('bench', 27, 166, 250).put('runestone_1', -1, 160.5, 60)
    upper.focus = (15, 160)
    upper.sound('market', 14, 163, 24)
    lower.put('well', -46, 240, 10).put('bench', -40, 243, 200)
    upper.put('well', 7, 103.4, 0).put('bench', .5, 106, 20).put('dragonPost', 12.5, 100.5, 180)


def yards(w, ak, Y, lower, upper, shut):
    """What stands in the gaps between the houses. shut(x, z, r): whether there is no room there."""
    for q in Y:
        p, a, W = lower if q['low'] else upper, np.degrees(q['a']), q['w']
        at = lambda u, v: tuple(np.array([q['x'], q['z']]) + np.array(spun(u, v, q['a'])))
        def put(n, u, v, t=0., size=1., r=1.):
            x, z = at(u, v)
            if not shut(x, z, r): p.put(n, float(x), float(z), float(a + t), size)
        k = rng.random()
        if k < .24:                                                    # leeks and herbs behind a low hurdle
            put('kitchenPlot', -W * .2, -2.2, 0, 1, 1.6)
            if W > 6.5: put('kitchenPlot', W * .24, -2.4, 4, 1, 1.6)
            put('flowerBed_1', 0, .6, 0, 1, 1.)
            put('beeSkeps', W * .3, -4.6, 0, 1, 1.)
        elif k < .46:                                                  # wood for the winter
            put('woodshed', 0, -3.6, 0, 1, 1.4)
            put('choppingBlock', .4, -.8, rng.uniform(0, 360), 1, .8)
            put('woodpile', -W * .3, -1.4, 90, 1, .8)
        elif k < .62:                                                  # goods and a cart
            put('cart', 0, -2.2, rng.uniform(-30, 30) + 90, 1, 1.4)
            x, z = at(W * .28, -1.)
            if not shut(x, z, 1.4): heap(p, x, z, GOODS, 1.1, 4)
        elif k < .76:
            put('dryingRack', 0, -2.6, 0, 1, 1.2); put('trough', 1.6, -.4, 0, 1, .7)
        elif k < .86: put('haystack_1', 0, -2.8, 0, 1, 1.6)
        else:
            put('bench', 0, -1., 0, 1, .8); put('flowerBed_1', 1.6, -1.6, 0, 1, .8)
        if W > 6 and rng.random() < .55: put(any_('elm_1', 'oak_2', 'birch_2', 'elm_2'), W * .1, -5.6, rng.uniform(0, 360), rng.uniform(.46, .7), 1.6)


def by_doors(ak, lots, much=.55):
    """What people leave by their own door."""
    for q in lots:
        if rng.random() > much: continue
        B = q[0]
        s, side = any_(-1, 1), B['w'] / 2 - .5
        k = any_('barrel', 'bench', 'woodpile', 'crate', 'barrel2', 'flowerBed_1', 'woodpile', 'sackPile')
        d = B['doors'][0] if B.get('doors') else B['door']
        u = s * side
        if abs(u - d['x']) < 1.5: u = -u
        if abs(u - d['x']) < 1.5: continue
        m = spun(u, B['d'] / 2 + .42, q[4])
        if min(np.hypot(city.street(e)[:, 0] - q[1] - m[0], city.street(e)[:, 1] - q[2] - m[1]).min() for e in city.STREETS) < 1.55: continue      # one walks there
        beside(q[5], q, k, u, B['d'] / 2 + .42, 0 if k != 'barrel' else 90)


def trees(p, free, gx, gz, H, n=60):
    """Trees and bushes where the town has room behind its houses."""
    c = blur(free * 1., 5)                                             # the grid's points are half a metre apart
    L = np.argwhere(c > .985)
    rng.shuffle(L)
    at = []
    for j, i in L:
        x, z = float(gx[j, i]), float(gz[j, i])
        big = len(at) < n
        if any(np.hypot(x - q[0], z - q[1]) < (6.5 if big and q[2] else 3.) for q in at): continue
        if len(at) >= n * 2.6: break
        at.append((x, z, big))
        if big: p.put(any_('elm_1', 'elm_2', 'oak_2', 'birch_1', 'birch_3', 'elm_3'), x, z, float(rng.uniform(0, 360)), float(rng.uniform(.5, .82)))
        else: p.put(any_('bush_1', 'bush_2', 'bush_3', 'flower_0', 'flower_1'), x, z, float(rng.uniform(0, 360)), float(rng.uniform(.9, 1.3)))


# ---------------------------------------------------------------- the church and the castle

def church(w, ak, p):
    c = city.CHURCH
    x, z, y = c['x'], c['z'], c['y']
    kit.special(w, p, 'church', x + 3, z - 3, np.degrees(c['turn']), y=y, name='church', what='priest')
    for u, v, t in ((-14, 8, 5), (-11, 10, -8), (-7.5, 11.2, 12), (13, 9, 0), (16, 5.5, 20), (-19, 3, 10), (18.5, -1, -15)): p.put(any_('graveMound_1', 'graveMound_2'), x + u, z + v, t, .62)
    p.put('runestone_2', x + 6, z + 11.5, 10).put('bench', x + 11, z + 10.6, 200)
    for u, v, s in ((-19.5, -6, .8), (20, -6, .7), (-3, -13.5, .75)): p.put('elm_2', x + u, z + v, float(rng.uniform(0, 360)), s)
    p.sound('church', x, z, 60)


def castle(w, ak, p):
    y = city.ROCK['top']
    hall = kit.special(w, p, 'hall', 0, 25, 0, y=y, name='hall', what='farmer')
    for n, x, z, t, name, what in (('city_broad_1', -23, 50, 90, 'guards', 'farmer'), ('smithy', 22, 63, 200, 'castlesmith', 'smith'), ('store', -14, 67, 175, '', ''), ('store', -20, 64, 150, '', ''), ('byre', 5, 69, 180, '', '')):
        if n.startswith('city'): kit.building(w, n)
        p.house(n, x, z, t, y=y, edge=2, what=what, **({'name': name} if name else {}))
    ak.paint('flags', lambda X, Z: np.clip(1.4 - np.hypot((X - 4) / 15, (Z - 46) / 9), 0, 1) * (np.hypot(X - 4, Z - 46) < 40), 1.2)
    ak.paint('gravel', lambda X, Z: np.clip((city.rock_d(X, Z) - 6) / 2, 0, 1) * .55, 2.)
    p.put('well', 15, 50, 30).put('woodpile', 14, 66, 180).put('woodpile', 12.3, 66.4, 184).put('cart', -8, 60, 60).put('hayRack', 5, 62.6, 0).put('trough', 10, 62, 90).put('bench', -10, 33, 0).put('bench', 10, 33, 0)
    p.put('dragonPost', -4.5, 35, 0).put('dragonPost', 4.5, 35, 0).put('grindstone', 25, 57, 60).put('lantern', 31, 47, 270).put('lantern', 31, 37, 270)
    heap(p, -17, 60, GOODS, 1.6, 5); heap(p, 27, 30, GOODS, 1.6, 5)
    p.put('elm_1', 25, 24, 40, .7)
    p.focus = (4, 46)
    p.sound('castle', 4, 42, 48)


# ---------------------------------------------------------------- who lives there

POOL = {'men': list(NAMES['pool']['south']['men']), 'women': list(NAMES['pool']['south']['women'])}      # each name of the lore's is given once
RED = {'body': 'tunicB', 'dye': '7e2f2a', 'cloak': '35343c'}                                             # Onund's guard: madder red under a dark cloak


def some(p, calling, woman=False, **more):
    """One more who lives there, by the next name of the lore's for the south."""
    p.folk(POOL['women' if woman else 'men'].pop(0), calling, woman, **more)


def face(way): return round(float(np.radians(way)), 3)


def guard(p, x, z, way, **more): some(p, 'guard', look=dict(RED), holds={'shieldBack': any_('roundShield_1', 'roundShield_2', 'roundShield_3')}, post=[round(float(x), 2), round(float(z), 2), face(way)], **more)


def beats(P, long=3):
    """Stretches of wall one can go to and fro on without coming through a tower: its lengths, each with the way out of the town."""
    out, run_ = [], []
    for q in P + [{'k': ''}]:
        if q['k'] == 'length': run_.append(q)
        else:
            if len(run_) >= long: out.append(run_)
            run_ = []
    return out


def walker(p, run_):
    import south_wall as rampart
    L = [[round(float(q['x']), 2), round(float(q['z']), 2), round(float(np.arctan2(np.sin(rampart.yaw(q)), np.cos(rampart.yaw(q)))), 3)] for q in run_]
    p.folk('Watchman', 'guard', look=dict(RED), holds={'shieldBack': any_('roundShield_1', 'roundShield_2')}, beat=L, y=round(float(run_[0]['y'] + rampart.WALK), 2), pace=1.05)


def people(w, quay, lower, upper, top, west, east, castle):
    """Those game/text/waters.json names by their names, each in his quarter, and others by the lore's names for the south, so that every quarter has its own by day; the guard at the gates and on the walls.
    The marks are what chapter 2's quests ask for (ch2.gd: seen:steinborg)."""
    import south_wall as rampart
    inn, palne, church = ((q[1], q[2], q[4]) for q in (next(q for q in p.lots if q[6].get('name') == n) for p, n in ((quay, 'inn'), (quay, 'palne'), (upper, 'church'))))
    at = lambda h, u, v, way: [round(float(h[0] + spun(u, v, h[2])[0]), 2), round(float(h[1] + spun(u, v, h[2])[1]), 2), round(float(h[2] + np.radians(way)), 3)]
    rich = lambda dye, **o: {'body': 'tunicB', 'dye': dye, **o}
    quay.folk('gyda', home='inn', at=at(inn, -1.2, 4.0, 0), look={'body': 'dress', 'dye': '7d8a58', 'apron': True, 'head': 'head_f2'}).folk('palne', home='palne', at=at(palne, -1.2, 4.0, 0), look=rich('4c5a68')).folk('aage', home='aage').folk('tove', home='tove').folk('alfric', home='alfric', at=[-9.5, 374.6, face(20)], look={'head': 'head_m3', 'body': 'tunicA', 'dye': '8a7a66', 'cloak': '6a5c4c'})
    for k, f in (('fisher', False), ('fisher', False), ('weaver', True), ('merchant', False)): some(quay, k, f)
    for q in ('ubbe', 'skjalm', 'bodil', 'eadric', 'edburga', 'knut', 'aldith', 'leofric', 'thorvi', 'elfgifu'):
        lower.folk(q, **({'post': [3.6, 361.6, face(8)], 'look': dict(RED, head='head_m3')} if q == 'ubbe' else {'look': rich('3f6a6a', cloak='7a3a34')} if q == 'eadric' else {'look': rich('6a3f58', cloak='3a3f4a')} if q == 'skjalm' else {}))
    for k, f in (('merchant', True), ('farmer', False), ('smith', False), ('weaver', True), ('farmer', True), ('fisher', False), ('weaver', True), ('farmer', False), ('merchant', False), ('elder', False)): some(lower, k, f)
    for q in ('estrid', 'inge', 'wigmund', 'godwin', 'sigrith'): upper.folk(q, **({'look': {'body': 'dress', 'dye': '8c3a3a', 'head': 'head_f3', 'cloak': '3c4a5c'}} if q == 'estrid' else {}))
    upper.folk('osric', home='church', at=[round(church[0] - 3., 2), round(church[1] + 9., 2), face(0)], look={'body': 'robe', 'dye': '4a4540', 'head': 'head_m3'}).folk('eadwin', home='church', look={'body': 'robe', 'dye': '6d6152'})
    for k, f in (('weaver', True), ('smith', False), ('merchant', False), ('weaver', True), ('farmer', False)): some(upper, k, f)
    top.folk('onund', home='hall', look={'body': 'tunicB', 'dye': '8c2f2a', 'cloak': '2f3440', 'head': 'head_m4', 'tall': 1.03}).folk('eadgyth', home='hall', look={'body': 'dress', 'dye': '4a5a72', 'cloak': '6a2f34', 'head': 'head_f3'}).folk('toste', home='guards', look=dict(RED, head='head_m2'))
    some(top, 'smith', home='castlesmith'); some(top, 'weaver', True, home='hall'); some(top, 'farmer', home='guards')
    # the guard: at the great gate and the side gates, at the castle's gate and the hall's door, and to and fro on the walls
    guard(lower, -3.6, 361.6, -8)
    for P, p in ((west, lower), (east, lower), (castle, top)):
        q = next(q for q in P if q['k'] == 'saddle')
        a = rampart.yaw(q)
        m = spun(2.1, 4.4, a)
        guard(p, q['x'] + m[0], q['z'] + m[1], np.degrees(a))
    guard(top, 2.6, 32.6, 0)
    for P, p, n in ((west, lower, (0, 1, 3)), (east, lower, (0, 1)), (castle, top, (1, 4))):
        B = beats(P)
        for k in n:
            if k < len(B): walker(p, B[k])
    # what goes about between their feet
    for p, L in ((quay, [['hen', -66, 380, 3, 5.], ['goat', -96, 384, 1, 4.]]), (lower, [['hen', -30, 305, 3, 6.], ['hen', 60, 300, 4, 6.], ['goat', -60, 262, 2, 5.], ['hen', -48, 250, 3, 5.], ['sheep', -92, 280, 3, 6.]]), (upper, [['hen', 40, 150, 3, 5.], ['goat', 70, 160, 2, 5.], ['hen', -60, 214, 3, 5.]]), (top, [['hen', -8, 64, 4, 5.], ['cow', 10, 74, 1, 4.]])): p.stock = L
    w.mark('steinborg', 0, 356, 20).mark('inn', inn[0], inn[1], 9).mark('church', city.CHURCH['x'], city.CHURCH['z'], 18)

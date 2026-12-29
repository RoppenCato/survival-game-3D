"""What fills Steinborg beside its houses and walls: the Long Quay with its ships, the market, the churchyard, the castle's yard, wells, gardens, woodpiles, trees, signs of work (Vern, for Angus, GD, 2026-12-29).
south.py calls each part in turn. Turns in degrees, as everywhere in water.py: 0 looks south, 90 east."""
import numpy as np
from water import *
import buildings
import south_city as city, south_kit as kit, south_wares as wares

water_run = lambda P: run(P, False, 1.)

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
SHEDS = [(-98, 'city_broad_1', 'fisher', 'shed'), (-84, 'city_narrow_2', 'fisher', 'tove'), (-70.5, 'city_warehouse_2', 'merchant', ''), (-58, 'city_narrow_4', 'fisher', 'aage'), (-46.5, 'city_poor_2', 'fisher', 'alfric'), (-22, 'city_inn_1', 'merchant', 'inn'),
         (21.5, 'city_merchant_1', 'merchant', 'palne'), (45, 'city_narrow_3', 'fisher', 'net'), (56, 'city_warehouse_3', 'merchant', ''), (69, 'city_warehouse_1', 'merchant', 'store'), (84, 'city_merchant_2', 'merchant', ''), (97, 'city_narrow_1', 'fisher', 'sail')]
LANDINGS = []
JETTIES = (-88., -44., 0., 44., 88.)
# who lies there: which ship, at which jetty, on which side, how far out her middle is, and what she wears
SHIPS = [('knarr', -88, 1, 14.5, {'sail_a': 'bone', 'pattern': 'plain', 'paint_a': 'yellow', 'rail': 'bare', 'tar': 'oiled'}), ('karve', -44, -1, 11, {'sail_a': 'blue'}), ('knarr', 44, -1, 14, {'sail_a': 'brown', 'pattern': 'plain', 'rail': 'bare', 'tar': 'dark'}),
         ('skeid', 88, -1, 18, {'sail_a': 'red', 'head': 'dragon', 'paint_a': 'red', 'paint_b': 'yellow', 'tar': 'black'}), ('snekke', 88, 1, 15, {'sail_a': 'red', 'head': 'dragon', 'tar': 'black'}), ('faering', -44, 1, 8, {'sail_a': 'bone', 'pattern': 'plain', 'rail': 'bare'})]


def harbour(w, ak, p):
    y = QUAY_Y
    q = Box(0, 389.6, 214, 4.4)                                        # the last three metres are the quay's own flags (city_quay): under them the ground falls away
    ak._lay(ss(-3, 0, deep_in(ak.x, ak.z, Box(0, 385.2, 214, 5.2), 8.)), 2.25 - np.clip((ak.z - 382.8) / 5, 0, 1) * (2.25 - y))      # from the street behind evenly down to it: no step to stop him
    ak.terrace(q, y, edge=.9)
    for k in range(22):
        x = -105 + 10 * k
        if x in (-105, -75, -35, 5, 35, 75, 105): LANDINGS.append((x - 2., 395., 1))
        later(w, 'city_quayStairs_1' if x in (-105, -75, -35, 5, 35, 75, 105) else any_('city_quay_1', 'city_quay_2'), x, 395., y, 0., p)
    for x, t in ((-110., 270), (110., 90)): later(w, 'city_quay_1', x, 390., y, np.radians(t), p)
    for x in (-118, -96, -80, -58, -52, -36, -22, 14, 24, 38, 52, 62, 80, 96): p.put(any_('city_bollard_1', 'city_bollard_2'), x + 1.5, 394.2, float(rng.uniform(0, 360)), solid=(.24, .7))
    later(w, 'city_crane_1', 61.5, 391.6, y, 0., p)
    ak.kept = np.maximum(ak.kept, (deep_in(ak.x, ak.z, q, 4.) > -.15) * 1.)
    ak.dig(Box(0, 413.4, 219.4, 40), -3.2, .8).dig(Box(0, 416, 260, 32), -3.2, 2.)
    ak.paint('cobble', Box(0, 389.2, 222, 10.4), 1.)
    for k, (x, n, what, name) in enumerate(SHEDS):
        kit.building(w, n)
        d = kit.size(n)[1]
        z = float(np.interp(x, [-150, -95, -40, 0, 45, 100, 150], [372, 374, 377, 378, 377, 374, 371])) - 3.5 - 1.1 - d / 2 - rng.random() * .8
        own = {'set': wares.PALNE[1], 'shop': wares.PALNE[2]} if name == 'palne' else {}
        p.house(kit.building(w, n, own.get('set')), x, z, float(rng.uniform(-4, 4)), y=2.55, edge=2.2, name=name or f'strand{k}', what=what, kit=n, street='strand', **own)
        a = x + (kit.size(n)[0] / 2 + .9) * (1 if k % 2 else -1)
        if rng.random() < .8: heap(p, a, z + d / 2 + 1.0, GOODS, 1.0, 3)
    for x in JETTIES: p.jetty(x, 395.2, 0, 26 if x else 30, wide=3., ashore=y)
    p.pier = {'x': 0., 'z': 421., 'dx': 0., 'dz': 1.}
    for k, x, s, out, look in SHIPS:
        half = {'faering': .9, 'karve': 1.5, 'snekke': 1.7, 'skeid': 2.0, 'knarr': 2.5}[k]
        w.v['v_boats'].append({'x': round(x + s * (1.5 + half + .5), 2), 'z': round(395 + out, 2), 'yaw': round(float(rng.uniform(-.03, .03)), 3), 'big': True, 'ship': k, 'look': look, 'l': 0.})
    for x, n in ((-104, 5), (-76, 6), (-60, 4), (-30, 6), (-13, 4), (16, 5), (31, 6), (60, 7), (75, 5), (104, 5)): heap(p, x, 389 + rng.uniform(-2, 2.6), GOODS, 1.9, n)
    for x, z, n, t in ((-96, 387, 'netRack', 10), (-68, 392, 'netRack', 175), (-52, 386.5, 'fishRack', 90), (-34, 385.5, 'brineTub', 20), (27, 386, 'cart', 200), (52, 392, 'timber', 80), (52.2, 392.7, 'timber', 84), (53, 391.4, 'timber', 77), (68, 386.5, 'dryingRack', 0), (-20, 392.5, 'bench', 180),
                       (96, 388, 'cart', 40), (-120, 388, 'fishRack', 30), (-128, 384, 'netRack', 60), (124, 386, 'fishRack', 80), (131, 389, 'netRack', 110)): p.put(n, x, z, t)
    for x, z, t in ((-126, 392.5, 20), (-133, 391, -10), (122, 392, 15), (129, 391.5, 30), (137, 390, 5)): p.put('beachedBoat', x, z, t)
    for x, z, t in ((-98, 392.4, 90), (-53, 392.6, 90), (-11, 392.4, 90), (11, 392.4, 270), (55, 392.6, 270), (99, 392.4, 270)): later(w, 'city_lampPost_1', x, z, None, np.radians(t), p)      # along the edge, one by each jetty
    later(w, 'city_lampPost_1', -19.4, 374.8, None, np.radians(20), p)                              # by the inn's door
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
                kind.append(0 if not open_(e, k, .7) or in_door(ak, e, e, 1.5) else -1 if d < -1.25 else 1 if d > 1.1 else 0)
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


def tilted(P, i, half):
    """How a flat thing lies on a street at its i-th metre: which way the street goes there and how it climbs; rows for w.row with z along it."""
    a, b = P[max(0, i - half)], P[min(len(P) - 1, i + half)]
    L = float(np.hypot(b[0] - a[0], b[1] - a[1]))
    u, dy = (b[:2] - a[:2]) / L, (b[2] - a[2]) / L
    return u, dy, (a + b) / 2


def paving(w, ak):
    """Planks along the lanes, worn cobbles here and there in the great streets, a stone across the way at every step of the stairs, gutters."""
    S = city.STREETS
    def clear(p, k): return all(city.oval(p[0], p[1], q, 4.) > 1.02 for q in city.SQUARES.values()) and all(n == k or np.min(np.hypot(*(city.street(n)[:, :2] - p[:2]).T)) > S[n][0] / 2 + .6 for n in S)
    planks = bars = 0
    for k, q in S.items():
        P, half = city.street(k), q[0] / 2
        if q[1] in ('lane', 'earth') and k not in ('westgate', 'eastgate'):
            i, left = 3, int(rng.integers(3, 9))
            while i < len(P) - 3:
                if left <= 0:                                          # bare earth and straw for a bit
                    i, left = i + int(rng.integers(3, 8)), int(rng.integers(3, 9))
                    continue
                u, dy, m = tilted(P, i, 2)
                if clear(m, k):
                    n = 'city_plank_3' if half > 1.9 else any_('city_plank_1', 'city_plank_2')
                    f, wide = any_(-1., 1.), .92 if half > 1.9 else .86
                    w.row(n, (u[1] * f * wide, 0, -u[0] * f * wide, 0, 1, 0, u[0] * f, dy * f, u[1] * f), (m[0], m[2] - .03, m[1]), [.86 + .14 * rng.random()] * 3)
                    w.slabs.append({'x0': m[0] - half * .9, 'x1': m[0] + half * .9, 'z0': m[1] - 2.02, 'z1': m[1] + 2.02, 'y': round(m[2] - dy * 2.02 + .06, 3), 'to': round(m[2] + dy * 2.02 + .06, 3), 'a': float(np.arctan2(u[0], u[1]))})
                    planks += 1
                i, left = i + 4, left - 1
        elif q[1] == 'stair':
            y = P[0][2]
            for i in range(2, len(P) - 2):
                if abs(P[i][2] - y) < .30: continue
                y = P[i][2]
                u, dy, m = tilted(P, i, 1)
                if not clear(m, k): continue
                w.row(any_('bStoneW_1', 'bStoneW_2', 'bStoneW_3'), (u[1] * half * .98, 0, -u[0] * half * .98, 0, .36, 0, u[0] * .85, dy * .35, u[1] * .85), (m[0], m[2] - .21, m[1]), [.84 + .16 * rng.random()] * 3)
                bars += 1
        elif q[1] == 'cobble':
            for i in range(4, len(P) - 4, 7):
                if rng.random() < .3: continue
                u, dy, m = tilted(P, i, 2)
                o = float(rng.uniform(-.3, .3)) * half
                t = any_(-1., 1.)
                w.row(any_('city_cobble_1', 'city_cobble_2', 'city_cobble_3'), (u[1] * t, 0, -u[0] * t, 0, 1, 0, u[0] * t, dy * t, u[1] * t), (m[0] + u[1] * o, m[2] - .02, m[1] - u[0] * o), [.88 + .12 * rng.random()] * 3)
            if k in ('long', 'church'):
                for i in range(6, len(P) - 6, 4):
                    u, dy, m = tilted(P, i, 2)
                    e = m[:2] + np.array([-u[1], u[0]]) * (half - .15)
                    if min(ak.y(*(e + np.array([-u[1], u[0]]) * .7 + np.array(u[:2]) * t)) for t in (-1.6, 0., 1.6)) < m[2] - .5: continue      # no gutter out over the rock
                    if clear((*e, 0), k) and rng.random() < .8: w.row(any_('city_drain_1', 'city_drain_1', 'city_drain_2'), (u[1], 0, -u[0], 0, 1, 0, u[0], dy, u[1]), (e[0], m[2] + .01, e[1]), (.95, .95, .95))
    for q in city.SQUARES.values():
        for _ in range(int(q[2] * q[3] / 22)):
            x, z = q[0] + rng.uniform(-.8, .8) * q[2], q[1] + rng.uniform(-.8, .8) * q[3]
            a = rng.uniform(0, 6.28)
            w.row(any_('city_cobble_1', 'city_cobble_2', 'city_cobble_3'), (np.cos(a), 0, -np.sin(a), 0, 1, 0, np.sin(a), 0, np.cos(a)), (x, q[5] - .02, z), [.88 + .12 * rng.random()] * 3)
    print('streets:', planks, 'lengths of planks,', bars, 'steps')


CRAFT = {'smithy': ('hammer', 'city_woodStack_1'), 'potter': ('jug', 'city_kiln_1'), 'dyer': ('skein', 'city_vats_1'), 'cooper': ('barrel', 'city_staves_1'), 'shoemaker': ('shoe', 'city_tub_1'), 'comber': ('comb', 'city_crates_1'), 'baker': ('bread', 'city_oven_1'), 'weaver': ('skein', 'city_cloths_1'), 'inn': ('horn', '')}


def fronts(w, lots):
    """What hangs on the houses: a sign where something is made or sold and nowhere else (they hung by chance before, and told nothing), the great sign of the five he can trade with, an awning over a window."""
    signs = awns = 0
    main = ('long', 'church', 'square market', 'square cloth', 'square mint', 'gateway', 'strand')
    for B, x, z, y, a, p, o in lots:
        q = kit.ROWS.get(B.get('n', ''), None) or kit.ROWS.get(o.get('kit', ''), None)
        if not q: continue
        def hang(n, r, wide=1.):
            m, t = spun(r['x'], r['z'], a), a + np.radians(r['yaw'])
            w.row(n, yaw_row(t, wide), (x + m[0], y + r['y'], z + m[1]))
        of = lambda q, k: CRAFT.get(q['kind'] if q['kind'] in CRAFT else k.split('_')[1])
        k = o.get('was', o.get('kit', '__'))
        if kit.ROWS.get(k, q).get('signs') and not of(kit.ROWS.get(k, q), k) and o.get('street') in main and rng.random() < .3: any_(1, 2)          # so much chance was taken here when they hung by chance: what comes after stays as it was
        craft = wares.SIGN.get(o['set']) if o.get('set') else (of(q, o.get('kit', '__')) or [''])[0]
        if q.get('signs') and o.get('shop'):                          # out from the upper storey, over the street
            r = q['signs'][0]
            hang('city_shopsign_' + o['shop'], {**r, 'yaw': r.get('yaw', 0.) + wares.BEAM, 'y': r['y'] + (.52 if o['name'] == 'palne' else .7), 'z': max([r['z']] + [v['z'] for v in q['windows'] if v['yaw'] == 0 and 3. < v['y'] < 5.6])}); signs += 1
        elif q.get('signs') and craft: hang('city_sign_' + craft, q['signs'][0]); signs += 1
        if q.get('awnings') and rng.random() < (.55 if o.get('street') in main else .12): hang(any_('city_awning_1', 'city_awning_2', 'city_awning_3', 'city_awning_4', 'city_awning_5'), q['awnings'][0], 1); awns += 1
    print('fronts:', signs, 'signs,', awns, 'awnings')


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

STALLS = [(-9, 288, 240), (-10.5, 294, 275), (-6.5, 299.5, 320), (1.6, 283.2, 190), (8.6, 283.9, 170), (15.5, 287.4, 130), (18.5, 300, 60), (12.5, 302.4, 15), (2.2, 292.4, 0), (2.4, 295.8, 180), (11.2, 292.2, -5), (11.5, 295.6, 175)]


KINDS = (1, 2, 3, 4, 5, 6, 7, 8, 1, 2, 3, 7)      # greens, fish, cloth, pots, furs, bread, amber and beads, honey: what each of them sells


def keeps(S, k):
    """Behind that stall, looking over it at who comes."""
    x, z, t = S[k]
    m = spun(0, 1.15, np.radians(t))
    return [round(float(x + m[0]), 2), round(float(z + m[1]), 2), round(float(np.radians(t + 180)), 3)]


def stall(w, ak, p, n, x, z, t):
    """A stall with its goods: who sells stands the way it is turned, whoever buys on its other side."""
    later(w, f'city_stall_{n}', x, z, None, np.radians(t + 180), p)
    ak.busy[ak._win(x, z, 2)] = True


GOODS_OF = {1: ('city_crates_1', 'sackPile'), 2: ('brineTub', 'city_casks_2'), 3: ('city_bales_1', 'city_bales_2'), 4: ('city_jars_1', 'city_crates_1'), 5: ('city_bales_1', 'crate'), 6: ('sackPile', 'barrel'), 7: ('chest', 'crate2'), 8: ('city_jars_1', 'barrel2')}


def market(w, ak, p):
    for k, (x, z, t) in enumerate(STALLS):
        n = KINDS[k]
        stall(w, ak, p, n, x, z, t)
        a = np.radians(t)
        if k % 3 != 2: p.put(any_(*GOODS_OF[n]), x + 2.4 * np.cos(a) + .7 * np.sin(a), z - 2.4 * np.sin(a) + .7 * np.cos(a), float(t + rng.uniform(-20, 20)))
    later(w, 'city_marketCross_1', -.6, 293.4, None, .2, p)
    ak.busy[ak._win(-.6, 293.4, 3)] = True
    p.put('well', -3.5, 304, 30)
    for n, u, v, t in (('roundShield_1', -1.7, -.5, 200), ('roundShield_3', 1.75, -.45, 160), ('hideShield', 2.2, .3, 120)):
        m = spun(u, v, np.radians(STALLS[6][2]))
        if n in w.stock.shapes: p.put(n, STALLS[6][0] + m[0], STALLS[6][1] + m[1], STALLS[6][2] + t)
    for n, x, z, t in (('city_trough_1', -6.2, 303.4, 130), ('city_wagon_1', 22.4, 295.5, 190), ('city_handcart_1', -12.5, 290, 40), ('city_benchStone_1', -2.6, 291.4, 220), ('city_benchStone_1', 1.6, 295., 40), ('city_cages_1', -8.6, 302.6, 150), ('city_lampPost_1', 14.6, 284., 0), ('city_lampPost_1', -11.6, 301., 90), ('city_lampPost_1', 14, 305.2, 180)): later(w, n, x, z, None, np.radians(t), p)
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


CLOTH = ((4, 168, 340), (9.5, 169.5, 355), (22, 158, 160), (22, 165.6, 10))


def small(w, ak, lower, upper):
    """The cloth market in the upper town, the mint's corner, the square under the castle."""
    C = CLOTH
    for n, (x, z, t) in zip((3, 7, 5, 8), C): stall(w, ak, upper, n, x, z, t)
    for n, x, z, t in (('city_lampPost_1', 5.4, 153.2, 0), ('city_lampPost_1', 27.6, 169.6, 250), ('city_lampPost_1', -22, 184.2, 167), ('city_lampPost_1', -64.4, 178.6, 90), ('city_wagon_1', 18.6, 171.2, 80), ('city_benchStone_1', 10.6, 164.6, 200)): later(w, n, x, z, None, np.radians(t), upper)
    upper.market = before(C, ((14.8, 165.4, 220), (11.6, 162.8, 60)))
    upper.put('well', 13, 164, 80).put('bench', 27, 166, 250).put('runestone_1', -1, 160.5, 60)
    upper.focus = (15, 160)
    upper.sound('market', 14, 163, 24)
    lower.put('well', -46, 240, 10).put('bench', -40, 243, 200)
    upper.put('well', 7, 103.4, 0).put('bench', .5, 106, 20).put('dragonPost', 12.5, 100.5, 180)


def doorways(ak):
    """Where one goes in and out: five points before every door of every house on the island."""
    k = ak.__dict__.setdefault('_ways_in', {})
    if len(ak.lots) not in k: k[len(ak.lots)] = np.array([np.array([q[1], q[2]]) + spun(d['x'], d['z'], q[4]) + np.array(spun(0, t, q[4] + d.get('a', 0.))) for q in ak.lots for d in q[0].get('doors') or [q[0]['door']] for t in (0., .4, .8, 1.2, 1.6)])
    return k[len(ak.lots)]


def in_door(ak, a, b, r=.55):
    """Whether something from a to b would stand in somebody's doorway."""
    D, a, b = doorways(ak), np.array(a, float)[:2], np.array(b, float)[:2]
    e = b - a
    t = np.clip((D - a) @ e / max(1e-9, e @ e), 0, 1)
    return bool(np.min(np.hypot(*(a + t[:, None] * e - D).T)) < r)


def shut(w, ak):
    """Where houses stand wall to wall a door may look at the neighbour's wall: that one is shut for good, as in old towns, and he goes in by another."""
    W = np.array([q[:7] for q in w.walls], float)
    A, B = W[:, :2], W[:, 2:4]
    e = B - A
    keep, n, none = [], 0, 0
    for d in w.v['v_doors']:
        a = d.get('a', 0.)
        out, hit = np.array(spun(0, 1, a)), False
        for t in np.arange(1.6, -1.7, -.4):
            p = np.array([d['x'], d['z']]) + out * t
            k = np.clip(((p - A) * e).sum(1) / np.maximum(1e-9, (e * e).sum(1)), 0, 1)[:, None]
            hit |= bool(((np.hypot(*(A + e * k - p).T) < W[:, 4] + .25) & (W[:, 5] > d['y'] + .5) & (W[:, 6] < d['y'] + 1.2)).any())
        p = np.array([d['x'], d['z']]) + out * 1.3
        if abs(p[0]) < 135 and -40 < p[1] < 372:                       # in the city, on its slope: a door that looks at a bank higher than his hip, or over a drop
            g = ak.y(*p) - d['y']
            hit |= bool(g > .8 or g < -1.3) and not any(q['x0'] - .3 < p[0] < q['x1'] + .3 and q['z0'] - .3 < p[1] < q['z1'] + .3 and abs(q['y'] - d['y']) < .8 for q in w.slabs)
        if not hit:
            keep.append(d)
            continue
        n += 1
        r = w.rows[d['q'][0]][int(d['q'][1])]
        b = np.array(r[:9], float).reshape(3, 3)
        u, v = spun(b[:, 0], b[:, 2], -buildings.SWING)
        r[:9] = np.stack([u, b[:, 1], v], 1).ravel()
        s_ = np.array(spun(.62, 0, a))
        w.walls.append([round(float(d['x'] - s_[0]), 3), round(float(d['z'] - s_[1]), 3), round(float(d['x'] + s_[0]), 3), round(float(d['z'] + s_[1]), 3), .08, round(d['y'] + 2.2, 3), round(d['y'] - .3, 3), 0.])
    w.v['v_doors'] = keep
    for lot in {id(d['lot']): d['lot'] for d in keep}.values():        # the door people know him by is one that opens
        own = [d for d in keep if d['lot'] is lot]
        if not any(abs(d['x'] - lot['door']['x']) + abs(d['z'] - lot['door']['z']) < .1 for d in own): lot['door'] = {'x': own[0]['x'], 'y': own[0]['y'], 'z': own[0]['z']}
    print('doors:', len(keep), 'open,', n, 'shut for good')


def clear(w, ak):
    """What stands before an open door is pushed along the wall until it does not: the game does the same as it starts (Village._clear_doors), but into the middle of the lane. What finds no room goes."""
    D = [(np.array([d['x'], d['z']]) + np.array(spun(0, .5, d.get('a', 0.))), np.array(spun(1, 0, d.get('a', 0.))), d['y']) for d in w.v['v_doors']]
    C = np.array([d[0] for d in D])
    moved, gone = 0, []
    free = lambda p, r: np.min(np.hypot(*(C - p).T)) > r + .77
    for q in w.solids:
        if len(q) < 7: continue
        p = np.array(q[:2], float)
        k = int(np.argmin(np.hypot(*(C - p).T)))
        if free(p, q[2]) or abs(q[3] - D[k][2]) > 2.5: continue
        c, u, _ = D[k]
        side = 1. if (p - c) @ u >= 0 else -1.
        off = (p - c) - u * ((p - c) @ u)
        for s_, more in ((side, 0.), (-side, 0.), (side, .5), (-side, .5), (side, 1.1), (-side, 1.1)):
            t = c + off + u * s_ * (np.sqrt(max(0., (q[2] + .8) ** 2 - off @ off)) + more)
            if free(t, q[2]):
                r = w.rows[q[5]][int(q[6])]
                r[9] += t[0] - p[0]; r[11] += t[1] - p[1]
                if abs(r[10] - ak.y(*p)) < .3: r[10] += ak.y(*t) - ak.y(*p)      # it stands on the ground
                q[0], q[1] = round(float(t[0]), 3), round(float(t[1]), 3)
                moved += 1
                break
        else: gone.append((q[5], int(q[6])))
    for n, i in sorted(gone, key=lambda g: -g[1]):
        w.rows[n].pop(i)
        w.solids = [q for q in w.solids if len(q) < 7 or (q[5], int(q[6])) != (n, i)]
        for q in w.solids:
            if len(q) > 6 and q[5] == n and q[6] > i: q[6] -= 1.
    print('before doors:', moved, 'things pushed aside,', len(gone), 'gone')


def hurdle(w, ak, P, gap=None, tall=1.):
    """A wattle fence through the points P, over the ground as it lies; gap: (where along it, how wide). He jumps it."""
    own = 'city_wattle_1' in kit.ROWS and 'city_wattle_1' in w.stock.shapes
    P = np.array(P, float)
    for a, b in zip(P, P[1:]):
        L = float(np.hypot(*(b - a)))
        n = max(1, int(round(L / (4. if own else 2.))))
        for k in range(n):
            p, q = a + (b - a) * k / n, a + (b - a) * (k + 1) / n
            m = (p + q) / 2
            if gap and abs(np.hypot(*(m - P[0])) - gap[0]) < gap[1] / 2 + L / n / 2 - .2: continue
            if any(np.hypot(m[0] - o[0], m[1] - o[1]) < (.7 if L > 3 else .4) for o in HURDLES): continue      # the neighbour's stands there already
            if in_door(ak, p, q, .75): continue
            HURDLES.append(m)
            y0, y1, e = ak.y(*p), ak.y(*q), q - p
            if abs(y1 - y0) > 1.5 * L / n: continue                   # a bank, not a fence's place
            k_ = L / n / (4. if own else 2.) * 1.02
            u = e / np.hypot(*e)
            w.row(any_('city_wattle_1', 'city_wattle_2') if own else any_('bWattle_1', 'bWattle_2', 'bWattle_3'), (u[0] * k_, (y1 - y0) / (L / n) * k_, u[1] * k_, 0, tall, 0, -u[1], 0, u[0]), (m[0], (y0 + y1) / 2 - .04, m[1]), [.86 + .14 * rng.random()] * 3)
            w.walls.append([*np.round((*p, *q), 3), .07, round(max(y0, y1) + .95, 3), round(min(y0, y1) - 1, 3), 1.])


HURDLES, LINES = [], []                                               # LINES: washing hung out behind the houses


def behind(w, ak, B, lower, upper):
    """The yards behind the houses: a hurdle round each, and in it what they live by. Gives what must wait until the ground lies as it will."""
    late = []
    out = {k for k in ('city_shed_1', 'city_shed_2', 'city_privy_1', 'city_henhouse_1', 'city_sty_1', 'city_plot_1', 'city_plot_2', 'city_plot_3', 'city_laundry_1', 'city_woodStack_1') if k in w.stock.shapes}
    line = 0
    for q in B:
        p, a, W, D = lower if q['low'] else upper, np.degrees(q['a']), q['w'], q['d']
        at = lambda u, v, q=q: tuple(np.array([q['x'], q['z']]) + np.array(spun(u, v, q['a'])))
        late.append([at(*c) for c in ((W / 2, D / 2), (W / 2, -D / 2), (-W / 2, -D / 2), (-W / 2, D / 2))])
        def put(n, u, v, t=0., size=1.):
            x, z = at(u, v)
            if n.startswith('city_') and kit.ROWS.get(n, {}).get('walls') is not None: w.__dict__.setdefault('_later', []).append((n, float(x), float(z), None, float(q['a'] + np.radians(t)), p))
            else: p.put(n, float(x), float(z), float(a + t), size)
        left = any_(-1, 1)
        far = -D / 2
        k = rng.random()
        craft = CRAFT.get(q['of']['k'].split('_')[1])
        if craft and craft[1] and D > 3.5: put(craft[1], left * W * .15, far + 1.9, 0)
        elif k < .34: put(any_('city_plot_1', 'city_plot_2', 'city_plot_3') if 'city_plot_1' in out else 'kitchenPlot', left * W * .2, far + 2., 0, 1.)
        elif k < .5: put('city_henhouse_1' if 'city_henhouse_1' in out else 'haystack_1', left * W * .22, far + 1.5, 0, .7 if 'city_henhouse_1' not in out else 1.)
        elif k < .64 and D > 4.5: put('city_sty_1' if 'city_sty_1' in out else 'dryingRack', 0, far + (1.6 if 'city_sty_1' in out else 1.2), 0)
        elif k < .82: put(any_('city_shed_1', 'city_shed_2') if 'city_shed_1' in out else 'woodshed', left * max(0, W / 2 - 2.5), far + 2.0, 0)
        else: put('beeSkeps', left * W * .2, far + .9, 0)
        if D > 4.5:
            if rng.random() < .5: put('city_privy_1' if 'city_privy_1' in out else 'barrel', -left * (W / 2 - 1.), far + 1.1, 0)
            if rng.random() < .6: put('woodpile', -left * (W / 2 - .6), 0, 90)
            if rng.random() < .4: put('choppingBlock', -left * W * .2, .8, float(rng.uniform(0, 360)))
        if D > 5.5 and rng.random() < .4: put(any_('elm_1', 'birch_2', 'elm_2'), left * W * .1, .4, float(rng.uniform(0, 360)), float(rng.uniform(.36, .52)))
        elif rng.random() < .5: put(any_('flowerBed_1', 'flowerBed_2', 'bush_1', 'bush_3'), left * (W / 2 - 1.3), .9, 0, .8)
        if W > 5.2 and D > 5 and rng.random() < .3:
            for u in (-2.35, 2.35): put('bPostS_1', u, .9)
            LINES.append((*at(0, .9), float(q['a'])))
    return late


def yards(w, ak, Y, lower, upper, shut):
    """What stands in the gaps between the houses, a hurdle with an opening toward the street. shut(x, z, r): whether there is no room there. Gives the hurdles, for when the ground lies as it will."""
    late = []
    for q in Y:
        p, a, W = lower if q['low'] else upper, np.degrees(q['a']), q['w']
        at = lambda u, v: tuple(np.array([q['x'], q['z']]) + np.array(spun(u, v, q['a'])))
        def put(n, u, v, t=0., size=1., r=1.):
            x, z = at(u, v)
            if not shut(x, z, r): p.put(n, float(x), float(z), float(a + t), size)
        if not q['street'].startswith('square'): late.append(([at(-W / 2, 2.5), at(W / 2, 2.5)], (W * rng.uniform(.3, .7), 1.5)))
        k = rng.random()
        if k < .4:                                                     # leeks and herbs
            put('kitchenPlot', -W * .2, -1.2, 0, 1, 1.4)
            if W > 6.: put('kitchenPlot', W * .24, -1.4, 4, 1, 1.4)
            put('beeSkeps', W * .3, -4.6, 0, 1, 1.)
        elif k < .65:                                                  # wood for the winter
            put('woodshed', 0, -3.2, 0, 1, 1.4)
            put('choppingBlock', .4, -.8, float(rng.uniform(0, 360)), 1, .8)
        elif k < .8:                                                   # goods and a cart
            put('cart', 0, -1.6, float(rng.uniform(-30, 30)) + 90, 1, 1.4)
            x, z = at(W * .28, -1.)
            if not shut(x, z, 1.4): heap(p, x, z, GOODS, 1.1, 4)
        else:
            put('bench', 0, -1., 0, 1, .8); put('flowerBed_1', 1.6, -1.6, 0, 1, .8)
        put(any_('elm_1', 'oak_2', 'birch_2', 'elm_2'), W * .1, -4.6, float(rng.uniform(0, 360)), float(rng.uniform(.46, .66)), 1.4)
    return late


def by_doors(ak, lots, much=.55):
    """What people leave by their own door."""
    for q in lots:
        if rng.random() > much: continue
        B = q[0]
        s, side = any_(-1, 1), B['w'] / 2 - .5
        k = any_('barrel', 'bench', 'woodpile', 'crate', 'barrel2', 'flowerBed_1', 'woodpile', 'sackPile')
        u = s * side
        m = spun(u, B['d'] / 2 + .42, q[4])
        if in_door(ak, (q[1] + m[0], q[2] + m[1]), (q[1] + m[0], q[2] + m[1]), 1.25):
            u = -u
            m = spun(u, B['d'] / 2 + .42, q[4])
            if in_door(ak, (q[1] + m[0], q[2] + m[1]), (q[1] + m[0], q[2] + m[1]), 1.25): continue
        room = min(np.hypot(city.street(e)[:, 0] - q[1] - m[0], city.street(e)[:, 1] - q[2] - m[1]).min() - city.STREETS[e][0] / 2 for e in city.STREETS)
        if room < (-.25 if k in ('barrel', 'barrel2', 'bench', 'flowerBed_1') else .35): continue      # one walks there
        if k == 'sackPile' and room < 1.6: k = 'sack'                  # a whole pile fills the corner, and folk come round it close to the wall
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

def cross(w, x, z, y, a, h=1.1):
    """A cross of wood at a grave's head."""
    k, c, q = h / 2.8, np.cos(a), np.sin(a)
    lean, t = float(rng.uniform(-.07, .07)), [.80 + .2 * rng.random()] * 3
    w.row(any_('bPost_1', 'bPost_2'), (c * .5, 0, -q * .5, lean * k, k, 0, q * .42, 0, c * .42), (x, y - .06, z), t)
    w.row(any_('bBeam_1', 'bBeam_2'), (c * .30 * h, 0, -q * .30 * h, 0, .45, 0, q * .42, 0, c * .42), (x + lean * h * .3 + q * .02, y + h * .66, z + c * .02), t)


def church(w, ak, p):
    """The Bell Church on its ledge: grass, a path to its door, graves in groups with their heads to the west, elms along the wall."""
    c = city.CHURCH
    own = 'city_church_1' in kit.ROWS and 'city_church_1' in w.stock.shapes
    turn = float(np.degrees(c['turn']))
    x, z, y = c['x'] - 1.5, c['z'] - 2.5, c['y']
    kit.special(w, p, 'church', x, z, 270 + turn if own else turn, y=y, name='church', what='priest')
    P = lambda u, v: tuple(float(o + e) for o, e in zip((x, z), spun(u, v, c['turn'])))            # u to the east, v to the south
    side = P(-4.9, 5.6) if own else P(3, 5.2)
    path = water_run([(-27.5, 184.5), P(15, 7.4), P(side and 6, 9.2), P(-4.9, 8.6), P(-14, 8.6), P(-18.6, 5.), P(-18.4, .6)] if own else [(-27.5, 184.5), P(15, 7.4), P(6, 8.)])
    ak.paint('gravel', lambda X, Z: np.clip(1.5 - near_line(X, Z, path, 4.)[0], 0, 1) * (np.hypot(X - x, Z - z) < 40), 1.)
    ring_ = [P(1.5 + (c['a'] - .9) * np.cos(t) * r, 2.5 + (c['b'] - .9) * np.sin(t) * r) for t in np.linspace(0, 2 * np.pi, 41)[:-1] for r in [(abs(np.cos(t)) ** 2.4 + abs(np.sin(t)) ** 2.4) ** (-1 / 2.4)]]
    ak.wall(ring_, 'low', closed=True, gates=[(-23.6, 183.6, 7.), (-22.3, 189.5, 3.)])
    graves = []
    for u, v, n, m in ((-15.5, 10.6, 4, 2), (-3.5, 11.4, 4, 2), (6.5, 11.8, 3, 1), (13.5, 11., 3, 2), (18.5, -2.5, 2, 3), (8, -10.4, 4, 1), (-7, -10.6, 4, 1)):
        for i in range(n):
            for j in range(m):
                g = P(u + (i - (n - 1) / 2) * 1.9 + rng.uniform(-.25, .25), v + (j - (m - 1) / 2) * 2.1 + rng.uniform(-.2, .2))
                if rng.random() < .13: continue
                graves.append(g)
                if rng.random() < .28: p.put(any_('graveMound_1', 'graveMound_2'), *g, float(turn + 90 + rng.uniform(-8, 8)), .52)
                elif rng.random() < .3: p.put(any_('trailStone_1', 'trailStone_2'), g[0] - .5, g[1], float(rng.uniform(0, 360)), float(rng.uniform(.8, 1.05)))
                else: CROSSES.append((g[0] - .5, g[1], y, float(c['turn'] + np.pi / 2 + rng.uniform(-.12, .12)), float(rng.uniform(.85, 1.25))))
                if rng.random() < .3: p.put(any_('flower_0', 'flower_1'), g[0] + .3, g[1] + .2, float(rng.uniform(0, 360)), .9)
    p.put('runestone_2', *P(-8.6, 10.6), 10).put('bench', *P(1.5, 6.3), 0)
    for u, v, s in ((-20.5, -5.5, .8), (-19, 9.5, .62), (21.5, 6.5, .74), (20.5, -6.5, .66), (-9, -13.2, .7), (3.5, -13.4, .82), (-.5, 14.9, .6), (13, -11.5, .6)): p.put(any_('elm_2', 'elm_1', 'elm_3'), *P(u, v), float(rng.uniform(0, 360)), s)
    p.sound('church', x, z, 60)


CROSSES = []


def later(w, n, x, z, y, a, p=None):
    """One of the city's pieces that is set down when the ground lies as it will. y None: on the ground there."""
    w.__dict__.setdefault('_later', []).append((n, float(x), float(z), y, float(a), p))


def along_(way, half):
    """Where a way of so many metres to each side goes, for paint()."""
    P = np.array(way, float)
    def f(X, Z):
        d = np.full(np.shape(X), 99.)
        for a, b in zip(P[:-1], P[1:]):
            e = b - a
            t = np.clip(((X - a[0]) * e[0] + (Z - a[1]) * e[1]) / max(1e-6, e @ e), 0, 1)
            d = np.minimum(d, np.hypot(X - a[0] - e[0] * t, Z - a[1] - e[1] * t))
        return np.clip((half + .4 - d) / .8, 0, 1)
    return f


def castle(w, ak, p):
    """Within the ring: the keep highest at the back; the jarl's hall on a terrace of its own with stairs up to it, its gable to the south and the sea; barracks, stable, smithy, chapel, kitchen and well round the yard, and something doing in every corner."""
    y = city.ROCK['top']
    up = Box(-14, 32.2, 15.4, 39.6)
    ak.H[deep_in(ak.x, ak.z, up, 2.) > -.25] = y + 1.
    ak.terraces.append((up, y + 1., 'stone'))
    put = lambda n, x, z, t, name='', what='', y=y: p.house(kit.building(w, n), x, z, t, y=y, edge=2, what=what, **({'name': name} if name else {}))
    put('city_hall_1', -14, 29, 0, 'hall', 'farmer', y + 1.)
    put('city_keep_1', 14, 20, 0, 'keep', '')
    put('city_barracks_1', 14, 64.4, 180, 'guards', 'farmer')
    put('city_stable_1', -13, 66.2, 180, 'stable', '')
    put('city_smithy_1', -28.5, 53, 90, 'castlesmith', 'smith')
    put('city_chapel_1', 27, 33, 0, 'chapel', '')
    put('city_shed_1', -27.4, 37.4, 90, 'kitchen', '')
    later(w, 'city_streetStairs_1', -14, 51.9, y + 1., 0., p)
    later(w, 'city_well_1', 5, 45, y, .3, p)
    ak.busy[ak._win(5, 45, 2)] = True
    # grass where nobody goes, trodden earth in the middle, flags from the gate to the hall's stairs, the keep's stair, the well and the chapel, gravel and ash where they wear it
    lumps = lambda X, Z, k: np.sin(X * .61 + k) * np.sin(Z * .53 + 2 * k) + .6 * np.sin(X * 1.37 - Z * .9 + 3 * k)
    yard = lambda X, Z: np.clip(1.5 - np.hypot((X - 3) / 26, (Z - 54) / 10) * 1.05 + .28 * lumps(X, Z, 1.), 0, 1) * (np.hypot(X - 4, Z - 46) < 42)
    ak.paint('earth', yard, 1.4)
    ak.paint('gravel', lambda X, Z: np.clip(lumps(X, Z, 2.4) - .55, 0, 1) * yard(X, Z), 1.2, .8)
    ak.paint('ash', (-24.6, 54, 2.6), 1.6, .7)
    ak.paint('ash', (-25.2, 32, 1.8), 1.4, .7)
    g = next(q for q in w._castle if q['k'] in ('saddle', 'cgate'))
    for way in ([(g['x'], g['z']), (g['x'] * .62, g['z'] * .7 + 14), (16, 50), (4, 51), (-5, 55), (-14, 56.2)], [(12, 50.4), (14, 40), (14, 32.6)], [(17, 49.4), (24, 44), (27, 39.4)]): ak.paint('flags', along_(way, 1.5), .8)
    ak.paint('flags', (5, 45.6, 3.2), .7)
    ak.paint('flags', Box(-14, 50.2, 13, 3.), .6)
    P = [('city_fireBasket_1', -18.8, 58.4, 0), ('city_fireBasket_1', -9.2, 58.4, 40), ('city_plot_1', 27.6, 53.6, 0), ('city_plot_2', 31.8, 50.4, 90), ('city_henhouse_1', -30.6, 44.4, 90), ('city_oven_1', -25.4, 31.6, 90), ('city_tub_1', -23.8, 41.6, 0), ('city_cages_1', -28.2, 61.4, 200), ('city_trough_1', -8, 59.6, 0),
         ('city_wagon_1', -21.4, 59.8, 25), ('city_handcart_1', 23.6, 58.2, 200), ('city_benchStone_1', 21.6, 37.4, 90), ('city_benchStone_1', 9.4, 47.6, 250), ('city_lampPost_1', 33, 46.8, 180), ('city_lampPost_1', 31.4, 41, 0), ('city_lampPost_1', -6.2, 53.6, 180),
         ('city_lampPost_1', 17.6, 53.4, 180), ('city_casks_1', -23.4, 35.4, 0), ('city_crates_1', 27.6, 19.4, 60), ('city_woodStack_1', 23.2, 21.6, 90), ('city_woodStack_1', -24, 28.6, 0), ('city_bales_1', 24, 60.6, 10)]
    for n, x, z, t in P: later(w, n, x, z, None, np.radians(t), p)
    for x in (12.2, 15.8): w.row('city_banner_1', yaw_row(0.), (x, y + 12.6, 27.24))                      # the jarl's colours on the keep, to each side of its window
    for x, z, t in ((-2.6, 57.6, 200), (.4, 58.2, 175), (3.2, 57.4, 150)): p.put('scarecrow', x, z, t)      # men of straw for the guard to strike at
    p.put('hideShield', 5.6, 58.4, 190)
    p.put('dragonPost', -17.9, 54.4, 0).put('dragonPost', -10.1, 54.4, 0)
    p.put('haystack_1', -23.6, 65, 40, .8).put('hayRack', -4.4, 64.6, 90).put('sackPile', -5.6, 62, 30).put('woodpile', -21.2, 56.4, 90).put('grindstone', -22.4, 49.8, 60).put('barrel', -24.6, 38.6, 0).put('barrel2', 22.8, 61.6, 0)
    heap(p, 24.6, 14.5, GOODS, 1.4, 4)
    p.put('elm_1', -29.4, 22, 40, .7).put('elm_2', 34.4, 33.6, 100, .55)
    p.focus = (4, 50)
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


def walker(p, run_, walk=None, torch=False):
    import south_wall as rampart
    L = [[round(float(q['x']), 2), round(float(q['z']), 2), round(float(np.arctan2(np.sin(rampart.yaw(q)), np.cos(rampart.yaw(q)))), 3)] for q in run_]
    p.folk('Watchman', 'guard', look=dict(RED), holds={'shieldBack': any_('roundShield_1', 'roundShield_2')}, beat=L, y=round(float(run_[0]['y'] + (walk or rampart.WALK)), 2), pace=1.05, **({'torch': 1} if torch else {}))


def left(): return {k: len(v) for k, v in POOL.items()}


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
        sells = {'thorvi': 3, 'knut': 4, 'edburga': 5, 'skjalm': 6, 'elfgifu': 7, 'bodil': 8, 'eadric': 11}
        lower.folk(q, home=q if q in wares.SHOPS else None, **({'at': keeps(STALLS, sells[q])} if q in sells else {}), **({'post': [3.6, 361.6, face(8)], 'look': dict(RED, head='head_m3')} if q == 'ubbe' else {'look': rich('3f6a6a', cloak='7a3a34')} if q == 'eadric' else {'look': rich('6a3f58', cloak='3a3f4a')} if q == 'skjalm' else {}))
    for k, f, n in (('merchant', True, 0), ('farmer', False, None), ('smith', False, None), ('weaver', True, 2), ('farmer', True, None), ('fisher', False, 1), ('weaver', True, 10), ('farmer', False, None), ('merchant', False, 9), ('elder', False, None),
                    ('farmer', True, None), ('weaver', True, None), ('farmer', True, None), ('fisher', True, None)): some(lower, k, f, **({'at': keeps(STALLS, n)} if n is not None else {}))
    for q in ('estrid', 'inge', 'wigmund', 'godwin', 'sigrith'): upper.folk(q, home=q if q in wares.SHOPS else None, **({'at': keeps(CLOTH, ('estrid', 'wigmund', 'inge', 'sigrith').index(q))} if q != 'godwin' else {}), **({'look': {'body': 'dress', 'dye': '8c3a3a', 'head': 'head_f3', 'cloak': '3c4a5c'}} if q == 'estrid' else {}))
    upper.folk('osric', home='church', at=[round(church[0] - 3., 2), round(church[1] + 9., 2), face(0)], look={'body': 'robe', 'dye': '4a4540', 'head': 'head_m3'}).folk('eadwin', home='church', look={'body': 'robe', 'dye': '6d6152'})
    for k, f in (('weaver', True), ('smith', False), ('merchant', False), ('weaver', True), ('farmer', False)): some(upper, k, f)
    hall = next((q[1], q[2], q[4]) for q in top.lots if q[6].get('name') == 'hall')
    top.folk('onund', home='hall', at=at(hall, 0, -12.3, 0), look={'body': 'tunicB', 'dye': '8c2f2a', 'cloak': '2f3440', 'head': 'head_m4', 'tall': 1.03}).folk('eadgyth', home='hall', at=at(hall, 1.9, -11.5, -20), look={'body': 'dress', 'dye': '4a5a72', 'cloak': '6a2f34', 'head': 'head_f3'}).folk('toste', home='guards', at=at(hall, -2.3, -10.2, 15), look=dict(RED, head='head_m2'))
    for k in range(3): some(top, 'guard', home='guards', look=dict(RED, head=('head_m1', 'head_m2', 'head_m3')[k]))      # at practice in the yard
    some(top, 'smith', home='castlesmith'); some(top, 'weaver', True, home='hall'); some(top, 'farmer', home='guards')
    for x, t in ((-6.4, 0), (6.4, 30)): later(w, 'city_fireBasket_1', x, 360.8, None, np.radians(t), lower)      # fire in iron on both sides of the south gate
    # two go through the town with a torch, up the great street and down again: one below, one above
    S = city.street('long')
    for p, a, b in ((lower, 336., 214.), (upper, 208., 92.)):
        i, j = (next(k for k, q in enumerate(S) if q[1] < e) for e in (a, b))
        L = S[i:j:3]
        if len(L) > 4: p.folk('Watchman', 'guard', look=dict(RED), holds={'shieldBack': 'roundShield_2'}, beat=[[round(float(q[0]), 2), round(float(q[1]), 2), 3.14] for q in L], pace=1.1, torch=1)
    # the guard: at the great gate and the side gates, at the castle's gate and the hall's door, and to and fro on the walls
    guard(lower, -3.6, 361.6, -8)
    for P, p in ((west, lower), (east, lower), (castle, top)):
        q = next(q for q in P if q['k'] in ('saddle', 'cgate'))
        a = rampart.yaw(q)
        m = spun(2.1, 4.4, a)
        guard(p, q['x'] + m[0], q['z'] + m[1], np.degrees(a))
    guard(top, -10.6, 50.6, 0)
    for P, p, n in ((west, lower, (0, 1, 3)), (east, lower, (0, 1)), (castle, top, (1, 4))):
        B = beats(P)
        for k in n:
            if k < len(B): walker(p, B[k], 10. if P[0]['k'] == 'cgate' else None, k == n[0])
    # what goes about between their feet
    for p, L in ((quay, [['hen', -66, 380, 3, 5.], ['goat', -96, 384, 1, 4.]]), (lower, [['hen', -30, 305, 3, 6.], ['hen', 60, 300, 4, 6.], ['goat', -60, 262, 2, 5.], ['hen', -48, 250, 3, 5.], ['sheep', -92, 280, 3, 6.]]), (upper, [['hen', 40, 150, 3, 5.], ['goat', 70, 160, 2, 5.], ['hen', -60, 214, 3, 5.]]), (top, [['hen', -8, 64, 4, 5.], ['cow', 10, 74, 1, 4.]])): p.stock = L
    w.mark('steinborg', 0, 356, 20).mark('inn', inn[0], inn[1], 9).mark('church', city.CHURCH['x'], city.CHURCH['z'], 18)

"""What fills Steinborg beside its houses and walls: the Long Quay with its ships, the market, the churchyard, the castle's yard, wells, gardens, woodpiles, trees, signs of work (Vern, for Angus, GD, 2026-12-29).
south.py calls each part in turn. Turns in degrees, as everywhere in water.py: 0 looks south, 90 east."""
import numpy as np
from water import *
import buildings
import south_city as city, south_kit as kit, south_wares as wares
from crag import Rock, Taken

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
         ('skeid', 88, -1, 18, {'sail_a': 'red', 'head': 'dragon', 'paint_a': 'red', 'paint_b': 'yellow', 'tar': 'black'}), ('snekke', 88, 1, 15, {'sail_a': 'red', 'head': 'dragon', 'tar': 'black'}), ('faering', -44, 1, 8, {'sail_a': 'bone', 'pattern': 'plain', 'rail': 'bare'}),
         ('faering', -88, -1, 7.5, {'sail_a': 'brown', 'pattern': 'plain', 'rail': 'bare', 'tar': 'oiled'}), ('faering', 44, 1, 8, {'sail_a': 'bone', 'pattern': 'plain', 'rail': 'bare', 'tar': 'dark'})]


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
    for x in (61.5, -58.6): later(w, 'city_crane_1', x, 391.6, y, 0., p)
    ak.kept = np.maximum(ak.kept, (deep_in(ak.x, ak.z, q, 4.) > -.15) * 1.)
    ak.dig(Box(0, 413.4, 219.4, 40), -3.2, .8).dig(Box(0, 416, 260, 32), -3.2, 2.)
    ak.paint('earth', Box(0, 380.6, 236, 8.6), 2.2, .86)               # between the street and the quay: trodden, no lawn
    ak.paint('cobble', Box(0, 382.6, 132, 6.), 2.4, .95)               # before the great gate the paving goes on up to the street: the harbour's own square
    ak.paint('cobble', Box(0, 389.2, 222, 10.4), 1.)
    for k, (x, n, what, name) in enumerate(SHEDS):
        kit.building(w, n)
        d = kit.size(n)[1]
        z = float(np.interp(x, [-150, -95, -40, 0, 45, 100, 150], [372, 374, 377, 378, 377, 374, 371])) - 3.5 - 1.1 - d / 2 - rng.random() * .8
        own = {'set': wares.PALNE[1], 'shop': wares.PALNE[2]} if name == 'palne' else {}
        p.house(kit.clad(w, n, x, z, 'harbour', own.get('set')), x, z, float(rng.uniform(-4, 4)), y=2.55, edge=2.2, name=name or f'strand{k}', what=what, kit=n, street='strand', **own)
        a = x + (kit.size(n)[0] / 2 + .9) * (1 if k % 2 else -1)
        if rng.random() < .8: heap(p, a, z + d / 2 + 1.0, GOODS, 1.0, 3)
    for x in JETTIES: p.jetty(x, 395.2, 0, 26 if x else 30, wide=3., ashore=y)
    p.pier = {'x': 0., 'z': 421., 'dx': 0., 'dz': 1.}
    for k, x, s, out, look in SHIPS:
        half = {'faering': .9, 'karve': 1.5, 'snekke': 1.7, 'skeid': 2.0, 'knarr': 2.5}[k]
        w.v['v_boats'].append({'x': round(x + s * (1.5 + half + .5), 2), 'z': round(395 + out, 2), 'yaw': round(float(rng.uniform(-.03, .03)), 3), 'big': True, 'ship': k, 'look': look, 'l': 0.})
    # what lies on the quay (tools/world/quayside.py): roofs on posts and stacks between them, clear stone before every jetty, landing and stair
    import quayside as Q
    for x, z, L in ((-66, 388.7, ('wool', 'chests')), (-28.6, 388.7, ('wine', 'jars')), (24.4, 388.8, ('corn', 'wine')), (80.4, 388.7, ('chests', 'wool'))): Q.lodge(later, w, p, L, x, z)
    for what, x, z, t in (('fish', -101.4, 389.2, 0), ('sail', -53.2, 389.4, 90), ('jars', -49.6, 386.4, 4), ('wine', 12.6, 389.2, 90), ('long', 38.2, 389.0, 88), ('logs', 53.0, 388.4, 82), ('sail', 68.8, 389.0, 94), ('corn', 95.6, 387.2, 6), ('long', 98.6, 390.4, 84), ('chests', -20.8, 386.2, 0)): Q.stack(later, w, p, what, x, z, t)
    for x, z, n, t in ((-95.2, 386.6, 'netRack', 10), (-104.6, 385.6, 'fishRack', 6), (-107.2, 390.6, 'netRack', 94), (-83.2, 387.4, 'cart', 24), (-58.4, 386.0, 'dryingRack', 0), (28.8, 384.6, 'cart', 200), (50.4, 386.2, 'dryingRack', 4), (-15.2, 392.6, 'bench', 180), (19.0, 392.6, 'bench', 180),
                       (-116, 386, 'fishRack', 84), (-114.5, 379.6, 'netRack', 60), (116.4, 385.6, 'fishRack', 96), (114.6, 380.4, 'netRack', 110)): p.put(n, x, z, t)
    for x, z, n, t in ((-78.6, 380.6, 'city_handcart_1', 70), (-36.4, 383.2, 'city_handcart_1', 250), (31.4, 381.6, 'city_wagon_1', 86), (88.4, 380.4, 'city_wagon_1', 262)): later(w, n, x, z, None, np.radians(t), p)      # on their way up to the town
    for what, x, z, t in (('logs', -88.6, 381.0, 4), ('fish', -68.8, 380.4, 10), ('chests', 60.4, 381.2, -6), ('sail', 98.2, 380.6, 12)): Q.stack(later, w, p, what, x, z, t)
    for x, n in ((-13.6, 2), (-7.4, 4)): stall(w, ak, p, n, x, 388.2, 178)          # what came ashore this morning is sold where it came ashore
    for x, z, n, k in ((-54.6, 381.4, 'elm_3', .8), (15.6, 383.2, 'elm_1', .72), (74.6, 380.8, 'elm_3', .84)): p.put(n, x, z, float(rng.uniform(0, 360)), k)
    # waiting to be taken aboard
    for x, s, L in ((-88, -1, (('barrel', 16.0, 0), ('barrel2', 16.9, 40), ('crate', 18.2, 8))), (-44, 1, (('crate2', 14.4, 84), ('barrel', 15.6, 0))), (44, 1, (('barrel', 15.2, 0), ('barrel', 16.0, 70), ('crate', 17.4, 92), ('sackPile', 18.9, 90))), (88, 1, (('chest', 21.6, 92), ('barrel2', 22.8, 0)))): Q.aboard(p, x, 395, s, .8, L)
    for x, z, t in ((-98, 392.4, 90), (-53, 392.6, 90), (-11, 392.4, 90), (11, 392.4, 270), (55, 392.6, 270), (99, 392.4, 270)): later(w, 'city_lampPost_1', x, z, None, np.radians(t), p)      # along the edge, one by each jetty
    later(w, 'city_lampPost_1', -19.4, 374.8, None, np.radians(20), p)                              # by the inn's door
    p.sound('harbour', -30, 392, 46).sound('harbour', 50, 392, 46)
    p.focus = (0, 384)


# ---------------------------------------------------------------- before the walls

# the two lanes outside: from the quay up under the wall to the side gate, where the road from the villages comes in (tools/world/suburb.py)
LANES = {'ropers': [(-110, 373.2), (-119, 364), (-131, 347), (-141, 324), (-146.5, 301), (-147, 281), (-142, 265.5)], 'carters': [(108, 373), (119, 363), (131.5, 346), (142, 322), (148.5, 299), (150, 279), (145, 261.5)]}


def outside(w, ak):
    """The two quarters before the walls: fishers, ropers and potters in the west, the smith, the carters and their stable in the east; the ditch; the ground before the great gate. Gives the places."""
    import suburb
    wall = {'ropers': [q for q in city.WEST], 'carters': [q for q in city.EAST]}
    side = {'ropers': city.WEST, 'carters': city.EAST}
    ak.streets = [(np.array(city.street(k)), q[0], q[1], 1.) for k, q in city.STREETS.items() if k in ('strand', 'gateway', 'westgate', 'eastgate')]          # laid with the city, not as roads: nobody's yard either (yards.py)
    out = []
    for n, x, kinds, rs, hub in (('ropers', -134, suburb.FISHERS, 4031, (-143.5, 312)), ('carters', 137, suburb.CARTERS, 4037, (146.5, 306))):
        r = np.random.default_rng(rs)
        s = -1 if x < 0 else 1
        p = ak.place(n, 'town', x, 322, r=62, people=False)
        ak.road(LANES[n], 4., 'earth', steep=.14)
        keep = [(*hub, 6.5), (s * 122, 372, 3.)]
        L = suburb.houses(p, LANES[n], kinds, r, n, 4., keep=keep, wall=wall[n], start=7.)
        L += suburb.houses(p, [(s * 121, 372.4), (s * 151, 371)], kinds[7:] + kinds[:7], r, n + ' strand', 7., sides=(-s,), wall=wall[n], start=1.)
        suburb.ditch(ak, side[n][(2 if s < 0 else 2):9], [(side[n][6][0], side[n][6][1], 11.)], out=6.6, wide=3.9, deep=1.35, side=-s)
        suburb.plots(p, [(s * 172, 334, 15, 11, -s * 28, 'plough'), (s * 178, 312, 13, 10, -s * 14, 'plough'), (s * 176, 291, 15, 11, -s * 4, 'hay')], r)
        p.focus = hub
        x, z = hub
        suburb.waits(later, w, p, [('well', x + s * 1.5, z, 0), ('city_trough_1', x - s * 2.6, z + 3.4, 90), ('elm_1' if s < 0 else 'oak_1', x + s * 4.4, z - 3.4, 40, .9), ('city_benchStone_1', x + s * 3.6, z - .6, -s * 80)]
                     + ([('city_wagon_1', x + s * 1.0, z + 5.0, 170), ('cart', x - s * 2.8, z - 4.6, 20)] if s > 0 else [('netRack', x + s * 3.4, z + 4.2, 100), ('city_handcart_1', x - s * 2.8, z - 4.2, 30)]))
        ak.paint('earth', (x + s * .5, z, 5.2), 2., .8)
        out.append(p)
    # before the great gate: whoever comes with a load waits here
    p = out[1]
    suburb.waits(later, w, out[0], [('city_wagon_1', -9.4, 365.4, 78), ('city_trough_1', -5.4, 370.2, 90), ('city_casks_1', -12.2, 361.6, 10), ('sackPile', -10.8, 369.6, 30), ('barrel', -7.4, 362.2, 0), ('barrel', -8.4, 361.8, 40)])
    suburb.waits(later, w, p, [('well', 10.6, 366.6, 0), ('oak_2', 14.4, 361.8, 30, .62), ('city_benchStone_1', 12.9, 363.8, 200), ('city_handcart_1', 6.8, 370.6, 60), ('city_crates_1', 15.4, 371.4, 100), ('flower_0', 12.9, 361.2, 0), ('flower_1', 15.8, 363.0, 0)])
    ak.paint('earth', Box(-8.4, 366.2, 9.6, 11.5), 1.8, .85).paint('earth', Box(10.2, 366.4, 13.4, 11.), 1.8, .85)
    import quayside as Q
    print('boathouses:', Q.boathouses(out[0], (-122., -130.5, -139.), w, np.random.default_rng(4041), 380.), 'in the west,', Q.boathouses(out[1], (123., 131.5), w, np.random.default_rng(4043), 380.), 'in the east')
    print('outside the walls:', ', '.join(f'{p.name} {len(p.lots)} houses' for p in out))
    return out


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
        if np.hypot(p[0] - 54.3, p[1] - 42.6) < 7.4: return False          # the bridge before the castle and its outer gate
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


def on_floor(q, p):
    """Whether that place is on a floor, or within a foot of it, turned as it lies: taken for square to the map the floor of a house at an angle reached out under its own back door, and that stayed open over a fall of six metres."""
    m = (q['x0'] + q['x1']) / 2, (q['z0'] + q['z1']) / 2
    u, v = spun(p[0] - m[0], p[1] - m[1], -q.get('a', 0.))
    return abs(u) < (q['x1'] - q['x0']) / 2 + .3 and abs(v) < (q['z1'] - q['z0']) / 2 + .3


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
            hit |= bool(g > .8 or g < -1.3) and not any(on_floor(q, p) and abs(q['y'] - d['y']) < .8 for q in w.slabs)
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
    let_out(w, ak)


def clear(w, ak):
    """What stands before an open door is pushed along the wall until it does not: the game does the same as it starts (Village._clear_doors), but into the middle of the lane. What finds no room goes."""
    D = [(np.array([d['x'], d['z']]) + np.array(spun(0, o, d.get('a', 0.))), np.array(spun(1, 0, d.get('a', 0.))), d['y']) for o in (.5, 1.1) for d in w.v['v_doors']]
    C = np.array([d[0] for d in D])
    off_ = 0
    for n in ('cliff_1', 'cliff_2', 'cliff_3'):                       # a cliff's face stops him along its whole breadth (Things._cliffs), which no solid says
        L = w.rows.get(n, [])
        for i in range(len(L) - 1, -1, -1):
            r = np.asarray(L[i], float)
            t = np.clip((C - r[[9, 11]]) @ r[[0, 2]] / (r[[0, 2]] @ r[[0, 2]]), -2.3, 2.3)
            if (np.hypot(*(C - r[[9, 11]] - t[:, None] * r[[0, 2]]).T) < 2.1).any(): L.pop(i); off_ += 1
    moved, gone = 0, []
    near = np.arange(len(D)) < len(D) // 2                             # a step further out as well for what is large: a boulder lay a metre and a half before a farm's door
    free = lambda p, r: np.min(np.hypot(*(C[near] - p).T)) > r + .77 and (r < .9 or np.min(np.hypot(*(C - p).T)) > r + .4)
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
    print('before doors:', moved, 'things pushed aside,', len(gone), 'gone,', off_, 'cliffs taken away')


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
            name = any_('city_wattle_1', 'city_wattle_2') if own else any_('bWattle_1', 'bWattle_2', 'bWattle_3')
            w.row(name, (u[0] * k_, (y1 - y0) / (L / n) * k_, u[1] * k_, 0, tall, 0, -u[1], 0, u[0]), (m[0], (y0 + y1) / 2 - .04, m[1]), [.86 + .14 * rng.random()] * 3)
            w.walls.append([*np.round((*p, *q), 3), .07, round(max(y0, y1) + .95, 3), round(min(y0, y1) - 1, 3), 1.])
            w.__dict__.setdefault('_hurdles', []).append((name, w.rows[name][-1], w.walls[-1]))


def let_out(w, ak):
    """A yard with a hurdle all round it, and somebody's only door opens on it: nobody came to the shoemaker of the high town, whose shop has its door at the back. The hurdle gets an opening a stride and a half wide there,
    at the first place from which one comes away. Looked at in squares of half a metre, 11 m about the door, as folk.gd looks at it. No dice are thrown."""
    H = w.__dict__.get('_hurdles', [])
    if not H: return
    R, C = 11., .5
    g = np.arange(-R, R + .01, C)
    X, Z = np.meshgrid(g, g, indexing='ij')
    mid, OUT, IN = np.array([(q[2][0] + q[2][2], q[2][1] + q[2][3]) for q in H]) / 2, [np.array(spun(0, 1, d.get('a', 0.))) for d in w.v['v_doors']], np.arange(-1.3, 1.31, .2)
    at = np.array([(d['x'], d['z']) for d in w.v['v_doors']])
    opened, closed = 0, []

    def comes_away(P, start, base, walls):
        free = base.copy()
        for q in walls:
            a, e = np.array(q[:2], float), np.array(q[2:4], float) - q[:2]
            t = np.clip(((P - a) @ e) / max(1e-9, e @ e), 0, 1)
            free &= np.hypot(*(np.moveaxis(P - a - t[..., None] * e, -1, 0))) > q[4] + .3
        for k in near:                                                 # every doorway of the houses about is open: he may go through one of them
            for t in IN:
                i, j = np.round((at[k] + OUT[k] * t - P[0, 0]) / C).astype(int)
                if 0 <= i < len(g) and 0 <= j < len(g): free[i, j] = True
        seen = np.zeros_like(free)
        todo = [tuple(np.round((start - P[0, 0]) / C).astype(int))]
        while todo:
            i, j = todo.pop()
            if not (0 <= i < len(g) and 0 <= j < len(g)): return True
            if seen[i, j] or not free[i, j]: continue
            seen[i, j] = True
            todo += [(i + 1, j), (i - 1, j), (i, j + 1), (i, j - 1)]
        return False

    fine, line = set(), [(n, d, False) for n, d in enumerate(w.v['v_doors'])]      # fine: houses one comes away from by one door or another; who does not stands in line once more, when all are known
    for n, d, again in line:
        c, y = at[n], d['y']
        k = np.nonzero(np.hypot(*(mid - c).T) < R - 1)[0]
        if not len(k) or np.hypot(*(mid[k] - c).T).min() > 7.: fine.add(id(d['lot'])); continue
        P = np.stack([X + c[0], Z + c[1]], -1)
        near = np.nonzero(np.abs(at - c).max(1) < R)[0]
        G = np.array([[ak.y(*p) for p in r] for r in P])
        for q in w.slabs:
            m = np.array([(q['x0'] + q['x1']) / 2, (q['z0'] + q['z1']) / 2])
            if q.get('high') or q.get('bench') or q['y'] > y + 1.2 or np.abs(m - c).max() > R + 9: continue
            G = np.where(deep_in(P[..., 0], P[..., 1], Box(*m, q['x1'] - q['x0'], q['z1'] - q['z0'], np.degrees(q.get('a', 0.))), .1) > 0, np.maximum(G, q['y']), G)
        base = np.ones(G.shape, bool)
        base[1:-1] &= np.abs(G[2:] - G[:-2]) <= 1.
        base[:, 1:-1] &= np.abs(G[:, 2:] - G[:, :-2]) <= 1.
        for s in w.solids:
            if abs(s[0] - c[0]) < R + 2 and abs(s[1] - c[1]) < R + 2: base &= np.hypot(P[..., 0] - s[0], P[..., 1] - s[1]) > s[2] + .3
        W = [q for q in w.walls if min(q[0], q[2]) < c[0] + R + 1 and max(q[0], q[2]) > c[0] - R - 1 and min(q[1], q[3]) < c[1] + R + 1 and max(q[1], q[3]) > c[1] - R - 1 and q[6] < y + 1.6 and q[5] > y - 4]
        if comes_away(P, c + OUT[n] * 1.2, base, W): fine.add(id(d['lot'])); continue
        if not again: line.append((n, d, True)); continue
        if id(d['lot']) in fine: continue
        done = False
        for i in sorted(k, key=lambda i: np.hypot(*(mid[i] - c))):
            name, row, wall = H[i]
            a, b = np.array(wall[:2], float), np.array(wall[2:4], float)
            L = float(np.hypot(*(b - a)))
            for u in (.5, .3, .7) if L > 2.6 else (.5,):
                parts = [(s, t) for s, t in ((0., u - .8 / L), (u + .8 / L, 1.)) if (t - s) * L > .45] if L > 2.6 else []
                new = [[*np.round((*(a + (b - a) * s), *(a + (b - a) * t)), 3), *wall[4:]] for s, t in parts]
                if comes_away(P, c + OUT[n] * 1.2, base, [q for q in W if q is not wall] + new): done = True; break
            if not done: continue
            for (s, t), q in zip(parts, new):
                m = a + (b - a) * (s + t) / 2
                r = row.copy()
                r[:3] = row[:3] * (t - s)
                r[[9, 11]], r[10] = m, row[10] + (ak.y(*m) - ak.y(*((a + b) / 2)))
                w.rows[name].append(r)
                w.walls.append(q)
                H.append((name, r, q))
            at_ = next(e for e, r in enumerate(w.rows[name]) if r is row)
            w.rows[name].pop(at_)
            for e in range(len(w.walls)):
                if w.walls[e] is wall: w.walls.pop(e); break
            H.pop(i)
            mid = np.array([(q[2][0] + q[2][2], q[2][1] + q[2][3]) for q in H]) / 2
            opened += 1
            fine.add(id(d['lot']))
            break
        if not done: closed.append((round(float(c[0]), 1), round(float(c[1]), 1)))
    print('hurdles opened before a door:', opened, '; doors no opening helps:', closed)


HURDLES, LINES = [], []                                               # LINES: washing hung out behind the houses


def falls(ak, q):
    """Whether a yard behind a house would hang down the slope: more than a man's height and a half from its highest corner to its lowest. A privy stood on bare rock there, and its hurdle ran down a cliff."""
    y = [ak.y(q['x'] + u[0], q['z'] + u[1]) for u in (spun(a * q['w'] / 2, b * q['d'] / 2, q['a']) for a in (-1, 0, 1) for b in (-1, 0, 1))]
    return max(y) - min(y) > 2.7


def behind(w, ak, B, lower, upper):
    """The yards behind the houses: a hurdle round each, and in it what they live by. Gives what must wait until the ground lies as it will."""
    late = []
    out = {k for k in ('city_shed_1', 'city_shed_2', 'city_privy_1', 'city_henhouse_1', 'city_sty_1', 'city_plot_1', 'city_plot_2', 'city_plot_3', 'city_laundry_1', 'city_woodStack_1') if k in w.stock.shapes}
    line = 0
    for q in B:
        p, a, W, D = lower if q['low'] else upper, np.degrees(q['a']), q['w'], q['d']
        at = lambda u, v, q=q: tuple(np.array([q['x'], q['z']]) + np.array(spun(u, v, q['a'])))
        hangs = falls(ak, q)                                           # nothing is set there, but the dice are thrown all the same: the next yards keep what they have
        if not hangs: late.append([at(*c) for c in ((W / 2, D / 2), (W / 2, -D / 2), (-W / 2, -D / 2), (-W / 2, D / 2))])
        def put(n, u, v, t=0., size=1.):
            if hangs: return
            x, z = at(u, v)
            if n.startswith('city_') and kit.ROWS.get(n, {}).get('walls') is not None: w.__dict__.setdefault('_later', []).append((n, float(x), float(z), None, float(q['a'] + np.radians(t)), p))
            else: p.put(n, float(x), float(z), float(a + t), size)
        left = any_(-1, 1)
        far = -D / 2
        k = rng.random()
        craft = CRAFT.get(q['of']['k'].split('_')[1])
        if craft and craft[1] and D > 3.5:
            put(craft[1], left * W * .15, far + 1.9, 0)
            if not hangs: ak.paint('earth', (*map(float, at(left * W * .15, far + 1.9)), 1.7), .5)          # trodden where they work: grass stood up through the water of the shoemaker's tub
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
            if not hangs: LINES.append((*at(0, .9), float(q['a'])))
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


CORNERS = [(('elm_1', 0, 0, 0, .72), ('city_benchStone_1', 0, 1.9, 0), ('city_benchStone_1', -1.9, 0, 270), ('flower_0', 1.5, .9, 0), ('flower_1', -1.3, 1.3, 0)), (('oak_2', 0, -.4, 0, .62), ('bench', .2, 1.7, 0), ('city_casks_1', 2.1, .5, 80)), (('city_wagon_1', 0, 0, 20), ('sackPile', 2.4, .6, 10), ('barrel', -2.3, .8, 0)),
           (('city_well_1', 0, 0, 0), ('bucket', 1.6, .7, 0), ('city_benchStone_1', -1.9, .8, 300)), (('birch_2', -.6, -.6, 0, .7), ('city_handcart_1', 1.4, .5, 70), ('city_crates_1', -1.5, 1.3, 20)), (('woodpile', 0, -.8, 90), ('choppingBlock', .8, .9, 0), ('hayRack', -1.8, .6, 80)), (('elm_2', 0, 0, 0, .66), ('city_trough_1', .3, 1.9, 0), ('bush_1', -1.4, -1., 0)),
           (('city_marketCross_1', 0, 0, 0), ('city_benchStone_1', 2.6, .9, 60), ('flowerBed_1', -2.5, .4, 90)), (('beeSkeps', 0, -.9, 0), ('flowerBed_2', 0, .9, 0), ('elm_3', 1.9, -1.0, 0, .56))]


def corners(w, ak, lower, upper, free, gx, gz):
    """Where the streets leave a corner open there is something: a tree with a seat under it, a well, a cart, a cross. The town had bare trodden earth there as wide as a house. free is taken from as it goes."""
    def edt(a, far=12):
        """How many cells it is from each free one to the nearest taken, as far as `far`."""
        out = np.where(a, float(far), 0.)
        full = np.pad(~a, far)
        for i in range(-far, far + 1):
            for j in range(-far, far + 1):
                d = np.hypot(i, j)
                if 0 < d < far: out = np.where(full[far + i:far + i + a.shape[0], far + j:far + j + a.shape[1]], np.minimum(out, d), out)
        return out
    S = np.concatenate([np.c_[city.street(k)[:, :2], np.full(len(city.street(k)), q[0] / 2)] for k, q in city.STREETS.items() if k not in ('strand', 'gateway')])
    late, n, last = [], 0, -1
    r = edt(free) * .5
    for _ in range(90):
        j, i = np.unravel_index(int(np.argmax(r)), r.shape)
        if r[j, i] < 2.3: break
        x, z, e = float(gx[j, i]), float(gz[j, i]), float(r[j, i])
        near = np.hypot(S[:, 0] - x, S[:, 1] - z) - S[:, 2]
        k = int(near.argmin())
        r[np.hypot(gx - x, gz - z) < max(4.6, e + 2.)] = 0
        if near[k] > 6.5: continue                                     # behind the houses: the trees' and the yards'
        m = min(e, 4.2)
        g = [ak.y(x + np.sin(t) * (m - .5), z + np.cos(t) * (m - .5)) for t in np.linspace(0, 2 * np.pi, 9)[:-1]]
        if max(g) - min(g) > 1.7:                                      # too steep to set anything down on: a tree and what grows round it
            if max(g) - min(g) > 5.5: continue
            p = lower if z > 226 else upper
            p.put(any_('elm_1', 'elm_2', 'elm_3', 'birch_2', 'birch_3', 'oak_2'), x, z, float(rng.uniform(0, 360)), float(rng.uniform(.5, .72)))
            for t in rng.uniform(0, 2 * np.pi, 3): p.put(any_('bush_1', 'bush_3', 'flower_0', 'flower_1', 'flower_0'), x + np.sin(t) * 1.5, z + np.cos(t) * 1.5, float(rng.uniform(0, 360)), float(rng.uniform(.6, 1.)))
            free[np.hypot(gx - x, gz - z) < min(e, 3.2)] = False
            n += 1
            continue
        q = ak._win(x, z, m)                                           # its ground is made even, and runs out before the houses' feet and the street
        ak.H[q] += (np.mean(g) - ak.H[q]) * np.clip((m - np.hypot(ak.x[q] - x, ak.z[q] - z)) / 1.3, 0, 1)
        L = [q for q in range(len(CORNERS)) if q != last and (q not in (0, 3, 7) or e > 3.)]
        last = int(rng.choice(L))
        a = float(np.arctan2(S[k, 0] - x, S[k, 1] - z))                # it looks at the street
        p = lower if z > 226 else upper
        for t in CORNERS[last]:
            m = spun(t[1] * min(1., e / 2.9), t[2] * min(1., e / 2.9), a)
            q = (x + m[0], z + m[1])
            if in_door(ak, q, q, 1.): continue
            turn = float(np.degrees(a) + t[3])
            if t[0].startswith('city_'): later(w, t[0], *q, None, np.radians(turn), p)
            else: p.put(t[0], *q, turn, *(t[4:] or ()))
        free[np.hypot(gx - x, gz - z) < min(e, 3.2)] = False
        n += 1
    print('corners:', n, 'filled')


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


WAYS = {'gate': [(39, 42), (34.5, 46.5), (28, 56.2), (20, 58.6), (4, 57.4), (-10, 57.2), (-19.5, 57.4)], 'court': [(20, 51.4), (10, 49.8), (-6, 49.4), (-19.7, 49.8)], 'keep': [(6, 49.6), (4.4, 47.4), (4.4, 44)], 'chapel': [(-6.5, 49.), (-6.5, 26)], 'ramp': [(34.5, 45), (32.4, 36), (31.6, 25), (27, 18.6), (22.5, 13.2), (10, 11.9), (0, 12.6), (-2.6, 17), (-2.9, 47.5)]}


def castle(w, ak, p, rock):
    """Within the ring, two yards. Below, by the gate: barracks, stable, smithy, hay and the ground where the guard strikes at straw men. Above, behind a wall of its own (terrace) with one stair and one ramp up to it: the jarl's hall, the chapel with a tree before it,
    the kitchen and its garden, and the keep highest, on a knoll."""
    up, low = city.UPPER, city.ROCK['top']
    within = city.poly(ak.x, ak.z, city.ends(w._castle))
    d = np.zeros(ak.H.shape)
    ring_ = Rock(w._castle)
    d[within] = ring_.off(ak.x[within], ak.z[within])[0]                 # metres in from the ring's feet
    rng.bit_generator.advance(16)                                      # as many as the castle that stood here before took of this row of numbers: so all that is laid after it (the raided places' cover, hedges) stands where it stood
    ak.H = np.where(within & (d > 1.2), city.yard(ak.x, ak.z), ak.H)
    lie = lambda x, z: float(city.yard(np.array([float(x)]), np.array([float(z)]))[0])
    w._stood = [('city_keepGreat_1', *city.KEEP, 0)]
    put = lambda n, x, z, t, name='', what='', y=None: w._stood.append((n, x, z, t)) or p.house(kit.building(w, n), x, z, t, y=lie(x, z) if y is None else y, edge=2, what=what, **({'name': name} if name else {}))
    kx, kz = city.KEEP
    put('city_hall_1', -19.7, 28.4, 0, 'hall', 'farmer', up)
    p.house(kit.building(w, 'city_keepGreat_1'), kx, kz, 0, y=up + city.KNOLL, edge=2, what='', name='keep', still=True)          # (still: no earth trodden round it by rule, its bank is grass)
    put('city_chapel_1', -6.5, 19.5, 0, 'chapel', '', up)
    put('city_shed_1', 5.4, 7.6, 0, 'kitchen', '', up)
    put('city_barracks_1', 7, 65.4, 180, 'guards', 'farmer', lie(7, 61))
    put('city_stable_1', -12.5, 63.8, 180, 'stable', '', lie(-12.5, 60.4))
    put('city_smithy_1', -23.5, 56.8, 90, 'castlesmith', 'smith', lie(-20, 57))
    ak.H = np.where(within & (d > 1.2) & ((ak.x > 27.1) & (ak.z < 40) | (city.bank(ak.x, ak.z) < 7)), city.yard(ak.x, ak.z), ak.H)          # the ramp and the keep's bank as they were, whatever a plot has levelled
    ak.H = np.where(within & (d <= 1.2) & (city.bank(ak.x, ak.z) < 7), np.minimum(ak.H, city.yard(ak.x, ak.z)), ak.H)          # nor a lip of it left close to the wall
    w.row('city_keepBanner_1', yaw_row(0.), (kx, up + city.KNOLL + 26.6, kz + 9.75))                      # the jarl's colours on the keep, seen from the market
    # the ground: trodden earth all over, gravel and ash where they wear it, grass on the knoll, in the garden and in the corners nobody crosses, flags where people walk
    lumps = lambda X, Z, k: np.sin(X * .61 + k) * np.sin(Z * .53 + 2 * k) + .6 * np.sin(X * 1.37 - Z * .9 + 3 * k)
    ring = lambda X, Z: city.poly(X, Z, city.ends(w._castle)) * 1.
    ak.paint('earth', ring, .8)
    ak.paint('gravel', lambda X, Z: ring(X, Z) * (lumps(X, Z, 2.4) > .62), 1.2, .7)
    ak.paint('grass', lambda X, Z: ((city.bank(X, Z) > .3) & (city.bank(X, Z) < 4.9) & (X < 26.7) & ~((Z > kz + 11) & (np.abs(X - kx + 2) < 8.4))) * 1., .3)
    ak.paint('gravel', Line(city.CLEFT, 5.4), .8, .8)                  # no cobbles in the cleft under the bridge
    for where in (Box(16, 8.4, 11, 7.4), Box(-29.2, 30, 3.2, 17), Box(-14.6, 9.6, 5, 5), (-10.4, 38.6, 3.2), Box(31.5, 71, 11, 4), (-26.5, 71, 4.)): ak.paint('grass', where, .7)
    for k, (kind, x, z, r) in enumerate((('ash', -19.4, 55.4, 2.4), ('ash', 8.6, 9.6, 1.6), ('moss', -30.4, 48, 2.2))): ak.paint(kind, (x, z, r), 1.4, .75)
    for k, way in WAYS.items(): ak.paint('gravel' if k == 'ramp' else 'flags', along_(way, 2.0 if k == 'gate' else 1.4), .6)
    for x, z, r in ((20, 60.6, 2.6), (13, 45, 3.4), (19.9, 65.3, 2.6)): ak.paint('flags', (x, z, r), .6)
    p.focus = (24, 56)
    p.sound('castle', 4, 42, 48)


def wards(w, ak, p, rock, streets, houses):
    """What stands in the castle's yards and about its rock, by the rules of south_wall.py (terrace, sheds) and crag.py: laid last, so that nothing outside is moved by it."""
    import south_wall as rampart
    up, C, own = city.UPPER, w._castle, np.random.default_rng(78)          # numbers of its own: nothing else is moved by them
    lie = lambda x, z: float(ak.y(x, z))
    rampart.terrace(w, ak, city.WARD, up, p, gaps=[(*city.STAIR, 5.4)], seed=5)
    kit.piece(w, ak, 'city_wardStair_1', *city.STAIR, up, 0., p)
    T = Taken(-75, -40, 95, 125)
    for n, x, z, t in w._stood:                                        # as far as each really reaches: a hall's porch is on one side only
        f = kit.ROWS[n]['foot']
        o = spun((f['x0'] + f['x1']) / 2, (f['z0'] + f['z1']) / 2, np.radians(t))
        T.add(Box(x + o[0], z + o[1], f['x1'] - f['x0'], f['z1'] - f['z0'], t))
    for k, way in WAYS.items(): T.add(Line(way, 3.4 if k == 'gate' else 2.4))
    for q in C:
        if q['k'] != 'length': T.add((q['x'], q['z'], rampart.REACH.get(q['k'], 5.4) - 1.2))
    T.add(Line(city.WARD, 3.2)).add(Box(city.STAIR[0], city.STAIR[1] + 4, 5.6, 9))
    S = rampart.sheds(w, ak, C, T.clear, p, seed=9)
    for k, x, z, a, y in S: T.add((x, z, 3.2))
    put = lambda n, x, z, t=0., size=1., **o: p.put(n, x, z, t, size, **o)
    def lay():
        # a stack of what each trade needs, by the sheds and by the doors
        STOCK = {'open': ('city_handcart_1', 'hayHeap', 'cart', 'woodpile'), 'store': ('sackPile', 'barrel', 'crate', 'barrel2'), 'work': ('timber', 'city_benchStone_1', 'grindstone', 'choppingBlock'), 'stair': ('barrel',)}
        for i, (k, x, z, a, y) in enumerate(S):
            o = np.array([np.sin(a), np.cos(a)]); v = np.array([o[1], -o[0]])
            if k == 'open': put(STOCK[k][i % 4], *(np.array([x, z]) - o * .4), np.degrees(a) + (90 if i % 4 in (0, 2) else 0), .95)
            if k != 'stair': [put(STOCK[k][(i + n + 1) % 4] if k != 'open' else ('sack', 'bucket' if 'bucket' in w.stock.shapes else 'sack')[n], *(np.array([x, z]) + o * 2.6 + v * u), float(own.uniform(0, 360))) for n, u in enumerate((-1.5, 1.6))]
        for n, x, z, t in (('scarecrow', 31.5, 59.6, 230), ('scarecrow', 33.8, 62.2, 210), ('scarecrow', 29.4, 63.6, 190)): put(n, x, z, t)
        for n, x, z, t, s in (('haystack_1', -25.8, 65.6, 40, .8), ('hayHeap', -21.8, 67.4, 10, 1.), ('hayRack', -4.2, 66.6, 90, 1.), ('hayHeap', -16.2, 58.9, 70, .7), ('hayHeap', -8.6, 59.2, 200, .6), ('sackPile', -3.2, 61.4, 30, 1.), ('woodpile', -20.4, 61.2, 90, 1.), ('charcoal', -18.6, 53.8, 40, 1.), ('grindstone', -17.6, 59.0, 60, 1.),
                              ('anvil', -18.4, 57.2, 200, 1.), ('dragonPost', -23.7, 50.3, 0, 1.), ('dragonPost', -15.7, 50.3, 0, 1.), ('elm_1', -10.4, 38.6, 40, .74), ('elm_2', 21.6, 8.2, 100, .5), ('bush_2', -29.4, 24.6, 0, .9), ('bush_1', -29.6, 36.4, 80, .8), ('wildHerbs_1', -29.0, 30.6, 20, 1.), ('flowerBed_1', -13.0, 44.4, 90, 1.), ('barrel', 9.0, 12.0, 0, 1.), ('barrel2', 2.0, 9.4, 40, 1.),
                              # along the holding wall, from the ramp to the smithy, and by the watch's house: what a yard is used for
                              ('barrel', 29.4, 45.9, 20, 1.), ('barrel2', 29.5, 44.9, 70, .95), ('woodpile', 25.5, 53.4, 0, 1.), ('choppingBlock', 26.4, 54.9, 30, 1.), ('barrel2', 27.7, 53.4, 0, 1.), ('bench', 14.6, 53.4, 0, 1.), ('barrel', 12.4, 53.4, 60, 1.),
                              ('sackPile', 6.4, 53.6, 170, 1.), ('trough', -9.6, 53.7, 0, 1.25), ('hayHeap', -12.6, 53.9, 30, .8), ('grindstone', -18.2, 53.9, 80, 1.), ('washLine_1', 16.6, 62.6, 90, 1.), ('bench', 9.8, 60.9, 180, 1.), ('basket', 17.5, 63.9, 40, 1.)): put(n, x, z, t, s)
        for x, z in ((19.9, 65.3), (-6.3, 34.6)): w.v['v_things'].append({'n': 'woodenWell', 'r': .95, 'x': x, 'z': z, 'a': .3, 'l': 0., 'p': p.i})          # somebody draws water at both wells
    ak.by_rule(lambda: ak.bridge(*city.OVER, 3.5, .12))
    ak.by_rule(lay)
    P = [('city_fireBasket_1', 60.9, 47.6, 0), ('city_fireBasket_1', -24.4, 48.8, 0), ('city_fireBasket_1', -15.0, 48.8, 40), ('city_plot_1', 13.4, 7.2, 0), ('city_plot_2', 17.8, 7.4, 0), ('city_plot_1', 13.6, 10.8, 180), ('city_henhouse_1', 24.6, 13.2, 250), ('city_oven_1', 9.4, 7.0, 0), ('city_tub_1', 3.2, 11.2, 0), ('city_well_1', -6.3, 34.6, .3),
         ('city_well_1', 19.9, 65.3, .3), ('city_trough_1', -13.8, 58.8, 0), ('city_wagon_1', -23.4, 64.9, 25), ('city_handcart_1', 25.2, 64.2, 200), ('city_benchStone_1', -11.6, 45.6, 0), ('city_benchStone_1', 25.2, 47.4, 270), ('city_benchStone_1', 14.4, 59.9, 180), ('city_lampPost_1', 17, 50.6, 180), ('city_lampPost_1', 23, 60.8, 0),
         ('city_lampPost_1', -9.2, 47.4, 180), ('city_lampPost_1', 30.2, 53.4, 180), ('city_lampPost_1', -3.0, 55.0, 180), ('city_casks_1', 1.2, 60.0, 0), ('city_crates_1', 35.6, 65.0, 60), ('city_woodStack_1', 0.6, 5.0, 0), ('city_bales_1', -5.6, 55.2, 10), ('city_cages_1', 21.4, 10.5, 30),
         ('city_spearRack_1', 23.2, 54.8, 90), ('city_butt_1', 40.0, 60.6, 270), ('city_butt_1', 28.2, 67.0, 180), ('city_saddleRail_1', -15.4, 53.8, 0), ('city_casks_2', 10.2, 53.7, 0), ('city_crates_1', 8.0, 53.6, 90), ('city_tub_1', 20.8, 67.8, 0), ('city_bales_2', -2.6, 53.7, 80), ('city_staves_1', 1.6, 53.9, 0)]
    if 'treeBench_1' in w.stock.shapes: P.append(('treeBench_1', -10.4, 38.6, 0))
    for n, x, z, t in P: later(w, n, x, z, None, np.radians(t), p)
    # the rock: nothing of it on a street, in a house or before the town's wall
    R = Taken(-75, -40, 95, 125)
    for L in streets: R.add(Line([tuple(q) for q in L[:, :2]], 6.4))
    for q in houses: R.add(Box(q['x'], q['z'], q['w'], q['d'], np.degrees(q['a'])))
    R.add(Line([(39, 42), (56, 42)], 7.5)).add((54.3, 42.6, 8.)).add((54.6, 75.8, 6.2))
    out = {}
    ak.by_rule(lambda: out.update(n=rock.dress(w, ak, R.clear, p)))
    print('the castle:', len(S), 'sheds and stairs by its walls', [k for k, *_ in S], ',', out['n'], 'faces of rock')


# ---------------------------------------------------------------- who lives there

POOL = {k: list(NAMES['pool']['south'][k]) for k in ('men', 'women', 'watch')}      # each name of the lore's is given once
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
        if q['k'] == 'length' and not (q['step'] and P[0]['k'] == 'cgate'): run_.append(q)          # (the castle's own steps are higher than one walks on without looking)
        else:
            if len(run_) >= long: out.append(run_)
            run_ = []
    return out


def walker(p, run_, walk=None, torch=False):
    import south_wall as rampart
    L = [[round(float(q['x']), 2), round(float(q['z']), 2), round(float(np.arctan2(np.sin(rampart.yaw(q)), np.cos(rampart.yaw(q)))), 3)] for q in run_]
    p.folk(POOL['watch'].pop(0), 'guard', look=dict(RED), holds={'shieldBack': any_('roundShield_1', 'roundShield_2')}, beat=L, y=round(float(run_[0]['y'] + (walk or rampart.WALK)), 2), pace=1.05, **({'torch': 1} if torch else {}))


def left(): return {k: len(v) for k, v in POOL.items()}


def people(w, quay, lower, upper, top, west, east, castle):
    """Those game/text/waters.json names by their names, each in his quarter, and others by the lore's names for the south, so that every quarter has its own by day; the guard at the gates and on the walls.
    The marks are what chapter 2's quests ask for (ch2.gd: seen:steinborg)."""
    import south_wall as rampart
    inn, palne, church = ((q[1], q[2], q[4]) for q in (next(q for q in p.lots if q[6].get('name') == n) for p, n in ((quay, 'inn'), (quay, 'palne'), (upper, 'church'))))
    at = lambda h, u, v, way: [round(float(h[0] + spun(u, v, h[2])[0]), 2), round(float(h[1] + spun(u, v, h[2])[1]), 2), round(float(h[2] + np.radians(way)), 3)]
    rich = lambda dye, **o: {'body': 'tunicB', 'dye': dye, **o}
    quay.folk('gyda', home='inn', late=1, at=at(inn, -1.2, 4.0, 0), look={'body': 'dress', 'dye': '7d8a58', 'apron': True, 'head': 'head_f2'}).folk('palne', home='palne', at=at(palne, -1.2, 4.0, 0), look=rich('4c5a68')).folk('aage', home='aage').folk('tove', home='tove').folk('alfric', home='alfric', at=[-9.5, 374.6, face(20)], look={'head': 'head_m3', 'body': 'tunicA', 'dye': '8a7a66', 'cloak': '6a5c4c'})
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
    top.folk('onund', home='hall', at=at(hall, 0, -12.3, 0), look={'body': 'tunicB', 'dye': '8c2f2a', 'cloak': '2f3440', 'head': 'head_m1', 'tall': 1.03}).folk('eadgyth', home='hall', at=at(hall, 1.9, -11.5, -20), look={'body': 'dress', 'dye': '4a5a72', 'cloak': '6a2f34', 'head': 'head_f3'}).folk('toste', home='guards', at=at(hall, -2.3, -10.2, 15), look=dict(RED, head='head_m2'))
    for k in range(3): some(top, 'guard', home='guards', look=dict(RED, head=('head_m1', 'head_m2', 'head_m3')[k]))      # at practice in the yard
    for p in w.outside:                                                 # and before the walls
        for k, f in ((('fisher', True), ('weaver', True)) if p.name == 'ropers' else (('smith', False), ('farmer', True))): some(p, k, f)
    some(top, 'smith', home='castlesmith'); some(top, 'weaver', True, home='hall'); some(top, 'farmer', home='guards')
    some(top, 'farmer', True, home='hall')          # at the well, the trough or the chopping block by day (the last of the lore's sixteen women for the south)
    for x, t in ((-6.4, 0), (6.4, 30)): later(w, 'city_fireBasket_1', x, 360.8, None, np.radians(t), lower)      # fire in iron on both sides of the south gate
    # two go through the town with a torch, up the great street and down again: one below, one above
    S = city.street('long')
    for p, a, b in ((lower, 336., 214.), (upper, 208., 92.)):
        i, j = (next(k for k, q in enumerate(S) if q[1] < e) for e in (a, b))
        L = S[i:j:3]
        if len(L) > 4: p.folk(POOL['watch'].pop(0), 'guard', look=dict(RED), holds={'shieldBack': 'roundShield_2'}, beat=[[round(float(q[0]), 2), round(float(q[1]), 2), 3.14] for q in L], pace=1.1, torch=1)
    # the guard: at the great gate and the side gates, at the castle's gate and the hall's door, and to and fro on the walls
    guard(lower, -3.6, 361.6, -8)
    for P, p in ((west, lower), (east, lower), (castle, top)):
        q = next(q for q in P if q['k'] in ('saddle', 'cgate'))
        a = rampart.yaw(q)
        m = spun(2.1, 4.4, a)
        guard(p, q['x'] + m[0], q['z'] + m[1], np.degrees(a))
    guard(top, -15.8, 50.0, 0)
    for P, p, n in ((west, lower, (0, 1, 3)), (east, lower, (0, 1)), (castle, top, (0, 1))):
        B = beats(P)
        for k in n:
            if k < len(B): walker(p, B[k], 10. if P[0]['k'] == 'cgate' else None, k == n[0])
    # what goes about between their feet
    for p, L in ((quay, [['hen', -66, 380, 3, 5.], ['goat', -96, 384, 1, 4.]]), (lower, [['hen', -30, 305, 3, 6.], ['hen', 60, 300, 4, 6.], ['goat', -60, 262, 2, 5.], ['hen', -48, 250, 3, 5.], ['sheep', -92, 280, 3, 6.]]), (upper, [['hen', 40, 150, 3, 5.], ['goat', 70, 160, 2, 5.], ['hen', -60, 214, 3, 5.]]), (top, [['hen', 14, 12.4, 4, 4.], ['cow', -25.4, 61.6, 1, 3.], ['hen', -8, 57.6, 3, 4.], ['hen', 24.6, 61.0, 4, 3.]])): p.stock = L
    w.mark('steinborg', 0, 356, 20).mark('inn', inn[0], inn[1], 9).mark('church', city.CHURCH['x'], city.CHURCH['z'], 18)

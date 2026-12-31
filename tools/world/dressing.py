"""What hangs on a town's houses and across its lanes, by rule (Floyd, 2026-12-31; Angus, GD: "a vine at one house in six, herbs at one door in three", no blind wall over four metres beside a street). Any town of the city's houses (assets/models/city_buildings.json) can be dressed
by it: `dress` takes the lots as water.py keeps them and looks for itself where there is room. The pieces are tools/sculpt/city_dress.py's."""
import numpy as np
from water import spun, yaw_row
import south_kit as kit

SILL = ('city_flowerBox_1', 'city_flowerBox_2', 'city_flowerBox_3')
CLIMB = ('city_climb_rose', 'city_climb_vine', 'city_climb_hop')


class House:
    """A lot with its walls as one looks at them from outside: side 0 the front, 90 its right hand, 180 the yard, 270 its left."""
    def __init__(s, lot):
        s.lot, (B, s.x, s.z, s.y, s.a, s.p, s.o) = lot, lot
        s.q = kit.ROWS[s.o['kit']]
        f = s.q['foot']
        s.hw, s.f0, s.f1 = f['x1'] - .1, f['z0'] + .1, f['z1'] - .1
        s.eave = s.q['eave']

    def at(s, side, u, out=0.):
        """A place before that wall: u to the right as one looks at it, so far out. Gives x, z and the yaw of what hangs there."""
        c = (s.f0 + s.f1) / 2
        p, t = {0: ((u, s.f1 + out), 0.), 90: ((s.hw + out, c - u), 90.), 180: ((-u, s.f0 - out), 180.), 270: ((-s.hw - out, c + u), -90.)}[side]
        m = spun(*p, s.a)
        return float(s.x + m[0]), float(s.z + m[1]), float(s.a + np.radians(t))

    def long(s, side): return s.hw if side % 180 == 0 else (s.f1 - s.f0) / 2

    def holes(s, side, z0, z1):
        """What opens in that wall between two heights: from, to along it."""
        c, out = (s.f0 + s.f1) / 2, []
        for k in ('doors', 'windows'):
            for r in s.q.get(k, []):
                if int(round(r['yaw'])) % 360 != side: continue
                y = r['y'] if k == 'windows' else r['y'] + r['h'] / 2
                if y - r['h'] / 2 > z1 or y + r['h'] / 2 < z0: continue
                u = {0: r['x'], 90: c - r['z'], 180: -r['x'], 270: r['z'] - c}[side]
                w = r['w'] / 2 + (.12 if k == 'doors' else r['w'] * .5 + .06)          # its shutters lie open beside it
                out.append((u - w, u + w))
        return out

    def rooms(s, side, z0, z1, least, taken=()):
        """Stretches of bare wall there, the longest first: (middle, how long)."""
        L, e, out = sorted([*s.holes(side, z0, z1), *taken]), -s.long(side) + .18, []
        for a, b in [*L, (s.long(side) - .18, 99.)]:
            if a - e > least: out.append(((a + e) / 2, a - e))
            e = max(e, b)
        return sorted(out, key=lambda q: -q[1])

OVER = {'city_over_1': 1.75, 'city_over_2': 1.6, 'city_over_3': 1.85}          # half as deep as they are along the lane
CLEAR = 3.42                                          # their floors, over the ground (tools/sculpt/city_dress.py, OVER_)


def over(w, isle, H, streets, in_door, rng, n=3, apart=38.):
    """Rooms over lanes, from one house to the one across: where two fronts look at each other near enough, high enough to bear one, and the way under it is all but level. The best of them, far from one another. Gives the houses they lean on."""
    if 'city_over_1' not in w.stock.shapes: return []
    can = []
    for k, (P, b) in streets.items():
        P = np.asarray(P, float)
        if b > 4.6: continue
        near = [h for h in H if h.o.get('street') == k]
        for i in range(5, len(P) - 5):
            t = P[i + 2, :2] - P[i - 2, :2]
            t = t / np.hypot(*t)
            fall = abs(P[i + 2, 2] - P[i - 2, 2]) / 4
            if fall > .19: continue
            v, ends = np.array([-t[1], t[0]]), []
            for s in (1, -1):
                best = None
                for h in near:
                    if np.hypot(h.x - P[i, 0], h.z - P[i, 1]) > 12: continue
                    m = spun(P[i, 0] - h.x, P[i, 1] - h.z, -h.a)
                    e = spun(0., 1., h.a)
                    if (e[0] * v[0] + e[1] * v[1]) * -s < .985 or abs(m[0]) > h.hw - 1.1: continue
                    up = max([h.f1] + [q['z'] for q in h.q.get('windows', []) if int(round(q['yaw'])) % 360 == 0 and 3. < q['y'] < h.eave])
                    if 1.2 < m[1] - up < 3.9 and (best is None or m[1] - up < best[0]): best = m[1] - up, abs(m[0]), h
                if best: ends.append(best)
            if len(ends) < 2: continue
            g = ends[0][0] + ends[1][0]
            if not 3.9 < g < 6.3 or min(e[2].q['ridge'] for e in ends) < 7.0 or max(e[2].eave for e in ends) < 4.4: continue
            can.append((min(5.8, min(e[2].eave for e in ends)) * 1.2 + min(5.8, max(e[2].eave for e in ends)) * .5 - ends[0][1] * .8 - ends[1][1] * .8 - fall * 9 - abs(g - 4.9) * .5, k, i, v, t, ends, g, P))
    out = []
    for q in sorted(can, key=lambda q: -q[0]):
        _, k, i, v, t, ends, g, P = q
        c = P[i, :2] + v * (ends[0][0] - ends[1][0]) / 2
        if len(out) >= n: break
        if any(np.hypot(*(c - o[0])) < (apart if o[1] != k else apart * 1.6) for o in out): continue
        L = sorted(OVER, key=lambda _: rng.random())
        for s in L:
            if any(o[2] == s for o in out): continue
            half, sx = OVER[s], (g + .10) / 5.
            corners = [c + v * a * 2.36 * sx + t * b_ * (half - .1) for a in (1, -1) for b_ in (1, -1)]
            if any(in_door(p, p, .34) for p in corners): continue
            a = float(np.arctan2(t[0], t[1]))
            y = float(max(isle.y(*(c + t * d)) for d in (-half, 0, half)))
            w.row(s, yaw_row(a, sx), (c[0], y, c[1]))
            for p in corners: w.walls.append([round(p[0] - .01, 3), round(p[1], 3), round(p[0] + .01, 3), round(p[1], 3), .12, round(y + CLEAR, 3), round(y - 1., 3), 0.])
            for u in (-1.12, 1.12):
                for b_ in (1, -1):
                    m = spun(u * sx, b_ * (half + .01), a)
                    w.v['lit'].append({'x': round(c[0] + m[0], 3), 'y': round(y + CLEAR + 1.14, 3), 'z': round(c[1] + m[1], 3), 'a': round(a + (0. if b_ > 0 else np.pi), 3), 'w': .66, 'h': .84})
            w.v['lamps'].append({'x': round(c[0], 3), 'y': round(y + CLEAR - .72, 3), 'z': round(c[1], 3), 'l': float(isle.i), **kit.BURNS.get('lamp', {})})
            out.append((c, k, s, ends[0][2], ends[1][2]))
            break
    print('over the lanes:', ', '.join(f'{o[1]} at {o[0][0]:.0f} {o[0][1]:.0f}' for o in out), 'of', len(can), 'places')
    return out


WORKS = ('inn', 'smithy', 'baker', 'cooper', 'potter', 'dyer', 'weaver', 'comber', 'shoemaker', 'bath')


def dusk(w, lots, rng):
    """Which windows are lit first of an evening, house by house (early, 0 to 1: lights.gd): where people work and drink before the sun is down, the lanterns with them; the others one after another, the upper rooms last."""
    at = np.array([q[1:3] for q in lots], float).reshape(-1, 2)
    works = [any(k in str(q[6].get('kit') or q[0].get('n')) for k in WORKS) or bool(q[6].get('shop')) for q in lots]
    own = rng.random(len(lots)) ** np.array([.2 if q[6].get('street') in ('gateway', 'long', 'square market', 'square cloth', 'great', 'market', 'high') else .8 for q in lots])          # those who live on the great street and the market have oil to spare: two houses of three there are lit before the sun is down
    n = 0
    for k in ('lit', 'panes'):
        for d in w.v[k]:
            r = np.hypot(*(at - (d['x'], d['z'])).T) if len(lots) else np.array([99.])
            i = int(r.argmin())
            if r[i] > 12: continue
            low = d['y'] - lots[i][3] < 2.6
            e = (1. if low else .9) if works[i] else own[i] * (1. if low else .85)
            if d.get('w', 1.) < .2: e = .9
            d['early'] = round(float(e), 2)
            n += e > .8
    for d in w.v['lamps']:
        if d.get('night'): d['early'] = .9
    print('lit before the sun is down:', n, 'of', len(w.v['lit']), 'windows')


def smokes(w, middles, rng):
    """In a town every house has its fire and few of them smoke at once: from above some twenty thick columns stood over one (Angus, GD, 2026-12-31). middles: [(x, z, how far about, one in how many)]. What is left is thinner, no two alike (much: village.gd)."""
    out, last = [], []
    for q in w.v['smokes']:
        t = next((m for m in middles if np.hypot(q['x'] - m[0], q['z'] - m[1]) < m[2]), None)
        if t is not None:
            if rng.random() > 1.6 / t[3] or any(np.hypot(q['x'] - a, q['z'] - b) < 16. for a, b in last): continue
            last.append((q['x'], q['z']))
            if t[3] > 3: q = {**q, 'much': round(float(rng.uniform(.35, .7)), 2)}
        out.append(q)
    print('smoke over the town:', len(last), 'of', len(w.v['smokes']) - len(out) + len(last))
    w.v['smokes'] = out


def dress(w, isle, lots, streets, main, in_door, rng, some=1.):
    """w, isle: the water and its island; lots: the town's houses; streets: {name: (points x, z, y a metre apart, how broad)}, main: those with lanterns; in_door(a, b, r): whether that would stand in a doorway; some: how much of it all."""
    H = [House(q) for q in lots if q[6].get('kit') in kit.ROWS and kit.ROWS[q[6]['kit']].get('foot')]
    C = np.array([[h.x, h.z] for h in H])
    L = np.concatenate([np.c_[np.asarray(P)[:, :2], np.full(len(P), b / 2)] for P, b in streets.values()])
    def free(p, r, own):
        """No house and no street within r of that place."""
        for i in np.nonzero(np.hypot(*(C - p).T) < 14)[0]:
            h = H[i]
            if h is own: continue
            u, v = spun(p[0] - h.x, p[1] - h.z, -h.a)
            if abs(u) < h.hw + r and h.f0 - r < v < h.f1 + r: return False
        return bool((np.hypot(*(L[:, :2] - p).T) - L[:, 2]).min() > r - .25)
    count = {}
    def hang(n, x, y, z, a, k=(1., 1., 1.), tint=(1, 1, 1)):
        c, s_ = np.cos(a), np.sin(a)
        w.row(n, (c * k[0], 0, -s_ * k[0], 0, k[1], 0, s_ * k[2], 0, c * k[2]), (x, y, z), tint)
        count[n] = count.get(n, 0) + 1
    spans = over(w, isle, H, streets, in_door, np.random.default_rng(5203)) if some >= 1. else []
    bears = {id(h) for o in spans for h in o[3:]}
    for h in H:
        r = np.random.default_rng([7, int((h.x + 4000) * 10), int((h.z + 4000) * 10)])
        taken = {k: [] for k in (0, 90, 180, 270)}
        great = h.o.get('street') in main
        if id(h) in bears: taken[0].append((-9., 9.))
        for q in h.q.get('awnings', []): taken[0].append((q['x'] - 1.2, q['x'] + 1.2))
        # --- boxes of flowers under the windows of an upper floor: a whole row or none
        up = [q for q in h.q.get('windows', []) if int(round(q['yaw'])) % 360 == 0 and 3. < q['y'] < h.eave and not q.get('shop')]
        if up and r.random() < (.42 if great else .22) * some and id(h) not in bears:
            n = SILL[int(r.integers(3))]
            for q in up:
                m = spun(q['x'], q['z'] + .10, h.a)
                hang(n, h.x + m[0], h.y + q['y'] - q['h'] / 2 - .02, h.z + m[1], h.a, (max(.8, (q['w'] + .16) / .86), 1., 1.))
        # --- something green up a wall: at the front where it has the room, else on a side that can be seen
        if r.random() < .30 * some:
            for side in (0, 90, 270):
                got = False
                for u, room in h.rooms(side, .3, 2.5, .95, taken[side]):
                    wide = min(1.7, room - .1)
                    x, z, a = h.at(side, u, .02)
                    o = h.at(side, u, .8)[:2]
                    if side and not free(np.array(o), .3, h) or in_door(o, o, .9): continue
                    y = isle.y(*h.at(side, u, .3)[:2]) - .05
                    if y < h.y - 1.3 or abs(isle.y(*h.at(side, u - wide / 2, .3)[:2]) - isle.y(*h.at(side, u + wide / 2, .3)[:2])) > .3: continue
                    tall = min((2.55 if h.eave > 4. and side == 0 else h.eave - .25) + h.y - y, 3.9)
                    if tall < 1.8: continue
                    hang(CLIMB[int(r.integers(3))], x, y, z, a, (wide / 1.6, tall / 2.75, 1.))
                    taken[side].append((u - wide / 2, u + wide / 2)); got = True
                    break
                if got: break
        # --- a small roof along a side: wood under it, or a bench
        for side in (90, 270):
            if r.random() > .55 * some: continue
            k = 1 if r.random() < .68 else 2
            for u, room in h.rooms(side, .3, 2.4, 2.7, taken[side]):
                x, z, a = h.at(side, u, .04)
                p, e = [np.array(h.at(side, u + t, .75)[:2]) for t in (-1.3, 1.3)], h.at(side, u, 1.6)[:2]
                g = [isle.y(*q) for q in (*p, h.at(side, u, .3)[:2])]
                if max(g) - min(g) > .35 or max(g) > h.y + .25 or min(g) < h.y - 1.2 or not all(free(q, .5, h) for q in p) or not free(np.array(e), .2, h) or in_door(p[0], p[1], 1.): continue
                kit.piece(w, isle, f'city_pent_{k}', x, z, min(g) + .02, a, h.p)
                count['pent'] = count.get('pent', 0) + 1
                taken[side].append((u - 1.4, u + 1.4))
                break
        # --- by the door: herbs on a shelf, or two tubs
        if r.random() < .36 * some:
            k = 'city_herbs_1' if r.random() < .5 else 'city_tubs_1'
            d = [q for q in h.q.get('doors', []) if int(round(q['yaw'])) % 360 == 0 and q['y'] < 1.]
            for u, room in sorted(h.rooms(0, .3, 1.5, 1.2, taken[0]), key=lambda q: abs(q[0] - (d[0]['x'] if d else 0.))):
                x, z, a = h.at(0, u, .03)
                o = h.at(0, u, .4)[:2]
                y = isle.y(*o)
                if in_door(o, o, .8) or abs(y - h.y) > .45: continue
                if k == 'city_tubs_1': kit.piece(w, isle, k, x, z, y, a, h.p)
                else: hang(k, x, max(y, h.y - .1), z, a)
                count['door'] = count.get('door', 0) + 1
                break
    # --- lanterns on their arms along the great street, one side and then the other: "lights in the evening along the main street while the lanes stay dark"
    lamps, hung = 0, []
    for k in main:
        if k not in streets: continue
        P, b = np.asarray(streets[k][0]), streets[k][1]
        i, s = 8, 1
        while i < len(P) - 4:
            t = P[min(i + 1, len(P) - 1), :2] - P[i - 1, :2]
            v = np.array([-t[1], t[0]]) / np.hypot(*t) * s
            best = None
            for h in H:
                if np.hypot(h.x - P[i, 0], h.z - P[i, 1]) > 13 or h.o.get('street') != k or id(h) in bears: continue
                for u, room in h.rooms(0, 2.0, 2.6, .3):
                    x, z, a = h.at(0, u, .0)
                    e = np.array([x, z]) - P[i, :2]
                    if e @ v > 0 and np.hypot(*e) < b / 2 + 3.2 and (best is None or np.hypot(*e) < best[0]): best = np.hypot(*e), x, z, a, h
            if best:
                _, x, z, a, h = best
                kit.piece(w, isle, 'city_lantern_1', x, z, h.y + 2.52, a, h.p)
                hung.append((x, z))
                lamps, s = lamps + 1, -s
                i += 17
            else: i += 3
    # and one at every shop and the inn, for those who come of an evening (Angus, GD, 2026-12-31: "the evening is the finest hour there")
    shops = 0
    for h in H:
        if not (h.o.get('shop') or h.o.get('set') or any(k in str(h.o.get('kit')) for k in ('inn', 'merchant', 'comber', 'shoemaker', 'baker'))) or id(h) in bears: continue
        for u, room in h.rooms(0, 2.0, 2.6, .3):
            x, z, a = h.at(0, u, .0)
            if any(np.hypot(x - p, z - q) < 6. for p, q in hung) or not free(np.array(h.at(0, u, .9)[:2]), .05, h) and not h.o.get('street'): continue
            kit.piece(w, isle, 'city_lantern_1', x, z, h.y + 2.52, a, h.p)
            hung.append((x, z))
            shops += 1
            break
    # --- washing from house to house over the lanes, where it hangs high enough to walk under
    lines = 0
    for k, (P, b) in streets.items():
        if k in main or b > 4.3: continue
        P = np.asarray(P)
        i = int(rng.integers(6, 14))
        while i < len(P) - 5:
            if any(np.hypot(*(P[i, :2] - o[0])) < 7 for o in spans):
                i += 1
                continue
            t = P[i + 1, :2] - P[i - 1, :2]
            t = t / np.hypot(*t)
            v, y, ends = np.array([-t[1], t[0]]), P[i, 2] + 4.45, []
            for s in (1, -1):
                hit = None
                for h in H:
                    if np.hypot(h.x - P[i, 0], h.z - P[i, 1]) > 13: continue
                    for d in np.arange(b / 2, b / 2 + 2.6, .1):                      # out from the street's middle until a wall is met
                        m = spun(P[i, 0] + v[0] * s * d - h.x, P[i, 1] + v[1] * s * d - h.z, -h.a)
                        up_ = y - h.y
                        jut = max([h.f1] + [q['z'] for q in h.q.get('windows', []) if int(round(q['yaw'])) % 360 == 0 and 3. < q['y'] < h.eave]) if up_ > 3.1 else h.f1
                        half = h.hw if up_ < h.eave else h.hw * max(0., 1 - (up_ - h.eave) / max(.1, h.q['ridge'] - h.eave)) - .15
                        if abs(m[0]) < half and h.f0 < m[1] < jut:
                            if hit is None or d < hit: hit = d
                            break
                if hit: ends.append(hit)
            if len(ends) == 2 and 3.6 < sum(ends) < 7.2:
                n, long = ('city_laundry_1', 4.6) if sum(ends) < 5.5 else ('city_laundry_2', 6.2)
                c = P[i, :2] + v * (ends[0] - ends[1]) / 2
                hang(n, c[0], y, c[1], float(np.arctan2(-v[1], v[0])), (sum(ends) / long, 1., 1.))
                lines += 1
                i += int(rng.integers(13, 26))
            else: i += 2
    print('dressed:', count, lamps, 'lanterns on the street and', shops, 'at shops,', lines, 'lines of washing')

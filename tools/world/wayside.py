"""Where people are met in the wild (docs/state/wayside.md), chosen by rule from the land as the game has it:   python tools/world/wayside.py home|south|north|new7 [C:/picture.png]
Run after world.sh and water.sh, and after new.py. Writes wayside.json beside the water's other files: for each meeting of game/text/life.json (`wayside`) that this land has room for, one to three places, by turns, a day each.
Only reads the land. What a place has to be like is in KINDS; what may not be near any of them in KEEP. Who is there, when, and what they do is the game's (src/wayside.gd)."""
import json, math, os, sys
import numpy as np
from base import far_from
from heights import AT, DATA, Isle, Water, soft

# metres from each of these to any place
KEEP = {'village': 46,          # the box round a village's houses: the open ground beside it is where a player builds (at Brynjasmark one has)
        'cave': 70, 'mark': 24, 'high': 55, 'wreck': 90, 'lone': 60,
        'giant': 115, 'round': 70}      # the hill that is no hill (the north's thurs), and his way by night
APART = 230                     # between two that are always there: neither is seen from the other
CLOSE = 136                     # between one who comes by turns and one who is always there: nearer than 130 the game never deals both on one day (wayside.gd)
TURNS = 55                      # between the places of those who come by turns
STEP = 3                        # the land is looked at in squares of so many metres

# near: the village (or '' for any); box: how far outside it; pier: how far from its landing; path: how far from a trodden way; foot: how far from the foot of a mountain (under nought: up on it), where there is one; high: how high over the sea; shore: how far from the sea; room: how many metres free of whatever stands there; flat: the steepest it may be there;
# seen: from at least so great a part of the ways about it (8 to 45 m off); wood: trees within 24 m, at least and at most; open: at most so many within 11 m; flowers: at least so many within 13 m; n: how many places it has, by turns; like: what makes one better than another
KINDS = {
    # a poor family that has cleared a bit of the wood: well off the way, near enough that the smoke is seen from it
    'camp': {'near': 'Torstensdal', 'box': (50, 150), 'foot': (170, 999), 'shore': (45, 400), 'room': 4.2, 'flat': .16, 'wood': (8, 60), 'n': 1, 'like': lambda c: min(c.wood, 24) / 16 - 6 * c.slope - abs(c.box - 70) / 50},
    'charcoal': {'near': 'Brynjasmark', 'face': 1, 'open': 2, 'box': (50, 300), 'path': (12, 90), 'foot': (8, 200), 'shore': (45, 400), 'room': 5.6, 'flat': .17, 'wood': (10, 70), 'n': 1, 'like': lambda c: min(c.wood, 30) / 24 - abs(c.path - 34) / 12 - 6 * c.slope},
    # an old tree of its own, and room for it to fall
    'woodcutter': {'near': 'Torstensdal', 'box': (50, 230), 'shore': (40, 400), 'room': 1.6, 'flat': .2, 'wood': (7, 60), 'tree': 'oak', 'n': 1, 'like': lambda c: c.tree / 4 + min(c.wood, 20) / 24 - c.box / 140},
    # two who pick what grows, in the edge of the wood where it is lightest; where there is a mountain, under it
    'herbs': {'near': 'Brynjasmark', 'box': (50, 330), 'path': (9, 80), 'foot': (18, 130), 'shore': (40, 400), 'room': 1.2, 'flat': .3, 'wood': (4, 45), 'open': 5, 'n': 3, 'like': lambda c: min(c.flowers, 8) / 12 - abs(c.path - 22) / 22 - 2 * c.slope - c.open / 6},
    # on the first slopes, not far from the way up
    'goats': {'near': 'Dagnysnes', 'box': (66, 420), 'path': (7, 48), 'high': (7, 75), 'foot': (-60, 60), 'shore': (30, 400), 'room': 1.2, 'seen': .15, 'flat': .30, 'wood': (0, 24), 'open': 5, 'n': 2, 'like': lambda c: -c.wood / 14 + min(c.flowers, 10) / 14 - 2 * c.slope - c.path / 60},
    'boat': {'near': 'Dagnysnes', 'sea': (20, 30), 'pier': (55, 170), 'n': 2, 'like': lambda c: -abs(c.pier - 75) / 60},
    # on the ways themselves, to and fro from the one to the other, by whatever lies between
    'pedlar': {'near': 'Brynjasmark', 'way': ('Brynjasmark', 'Dagnysnes', 'Torstensdal'), 'n': 1},
    # the south
    'shepherd': {'near': 'humleby', 'box': (70, 330), 'path': (12, 70), 'shore': (40, 900), 'room': 1.4, 'flat': .3, 'wood': (0, 6), 'open': 1, 'n': 2, 'like': lambda c: c.high / 12 - c.wood / 6},
    'pilgrims': {'near': 'church', 'way': ('humleby', 'quay'), 'n': 1},
    'carter': {'near': 'torgnes', 'way': ('torgnes', 'epleton'), 'out': 8, 'n': 1},      # out: his cart stays so far outside the villages
    # on the bank of a brook or a pond, where it runs slow and the ground is mud
    'eels': {'near': 'sildevik', 'box': (46, 330), 'path': (6, 90), 'bank': (.9, 2.6), 'room': 1.3, 'flat': .6, 'n': 2, 'like': lambda c: -abs(c.box - 80) / 90 - c.path / 60 - 3 * c.slope - c.open / 5},
    'skald': {'near': 'epleton', 'box': (66, 320), 'path': (5, 15), 'shore': (30, 900), 'room': 1.6, 'flat': .2, 'wood': (1, 14), 'open': 3, 'tree': 'oak', 'n': 2, 'like': lambda c: c.tree / 3 + c.high / 20 - 4 * c.slope - c.open / 3 - c.path / 12},      # under an oak by the way
    # the north
    'herder': {'near': 'skuggaby', 'box': (80, 420), 'path': (6, 130), 'shore': (30, 900), 'room': 1.4, 'flat': .32, 'wood': (0, 14), 'open': 1, 'n': 2, 'like': lambda c: -c.wood / 5 - abs(c.path - 24) / 30},
    'icefisher': {'near': 'skuggaby', 'ice': (.72, 1.05), 'n': 2, 'like': lambda c: -abs(c.box - 90) / 90 - c.path / 60 - c.wood / 3},
    'sledge': {'near': 'skuggaby', 'way': ('skuggaby', ''), 'n': 1},
}
BERTH = 2.2      # how far off the middle of a jetty a boat lies, as Ketil's at Tangholm (company.gd)
STAYS = ('camp', 'charcoal', 'woodcutter')      # what stands there stands every day; the others come by turns, and the game deals no two within sight of each other
# what the words of each water call for; a new world has no words of its own: these are for any land, their lines that name a place of home's are left unsaid there (wayside.gd)
OF = {'home': ['camp', 'charcoal', 'woodcutter', 'goats', 'herbs', 'boat', 'pedlar'], 'south': ['shepherd', 'eels', 'skald', 'pilgrims', 'carter'], 'north': ['herder', 'icefisher', 'sledge'],
      'new': ['camp', 'charcoal', 'woodcutter', 'herbs', 'goats', 'boat', 'pedlar']}


class Spot: pass


def box_far(p, x, z):
    b = p['box']
    return np.hypot(np.maximum(np.maximum(b[0] - x, x - b[2]), 0), np.maximum(np.maximum(b[1] - z, z - b[3]), 0))


def count(P, x, z, r):
    """How many of the points P lie within r of each place."""
    n = np.zeros(len(x), int)
    if not len(P): return n
    for k in range(0, len(x), 4000): n[k:k + 4000] = (np.hypot(P[:, 0] - x[k:k + 4000, None], P[:, 1] - z[k:k + 4000, None]) < r).sum(1)
    return n


def trodden(q):
    """What is worn on the ground and hangs together over some length: a way, not a hearth, a pond's rim or a river's bank."""
    m = q.worn > .55
    for l in q.home['water']:
        for p in ([(l['x'], l['z'])] if l['k'] == 'lake' else l['pts']): m &= np.hypot(q.X - p[0], q.Z - p[1]) > (max(l.get('rs', [l['r']])) + 3 if l['k'] == 'lake' else 7)
    out, left = np.zeros_like(m), m.copy()
    for i, j in zip(*np.where(m)):
        if not left[i, j]: continue
        heap, L = [(i, j)], []
        left[i, j] = False
        while heap:
            a, b = heap.pop()
            L.append((a, b))
            for y in range(max(0, a - 2), min(q.h, a + 3)):
                for x in range(max(0, b - 2), min(q.wd, b + 3)):
                    if left[y, x]: left[y, x] = False; heap.append((y, x))
        A = np.array(L)
        if np.ptp(A, 0).max() * q.d > 45: out[A[:, 0], A[:, 1]] = True
    return out


class Land:
    """An island as this chooser sees it."""
    def __init__(s, w, i):
        s.w, s.i, s.isle = w, i, Isle(w, i)
        q = s.isle
        s.ways = trodden(q)
        s.way = far_from(s.ways, 120 / q.d) * q.d
        up = q.H > 30
        s.foot = np.where(up, -far_from(~up, 80 / q.d), far_from(up, 260 / q.d)) * q.d if up.sum() > 900 else None
        fresh = [l for l in q.home['water'] if l['k'] == 'lake']
        s.wet = lambda x, z: np.min([np.hypot(x - l['x'], z - l['z']) - max(l.get('rs', [l['r']])) for l in fresh] + [np.full(np.shape(x), 99.)], 0)
        s.rivers = np.array([p[:2] for l in q.home['water'] if l['k'] == 'river' for p in l['pts']]).reshape(-1, 2)

    def things(s, *names):
        o = []
        for n, (f, k) in s.w.home['things'].items():
            if n.startswith(names): o += [r for r in s.w.R[int(f):int(f + k)][:, [9, 11, 10]] if s.isle.near(r[0], r[1])]
        return np.array(o).reshape(-1, 3)

    def squares(s, sea=False, step=STEP):
        q = s.isle
        k = max(1, round(step / q.d))
        I, J = np.meshgrid(np.arange(k, q.h - k, k), np.arange(k, q.wd - k, k), indexing='ij')
        m = (q.C[I, J] < -3) if sea else (q.C[I, J] > .8) & q.go[I, J]
        return I[m], J[m]


def forbidden(w, l, x, z, village=KEEP['village']):
    """Where none may be, whatever it is."""
    bad = np.zeros(len(x), bool)
    for p in w.home['v_places']:
        if p['role'] == 'ruin' or int(p['l']) == l.i: bad |= box_far(p, x, z) < (40 if p['role'] == 'ruin' else village)
    if w.home.get('mouth'): bad |= np.hypot(x - w.home['mouth']['x'], z - w.home['mouth']['z']) < KEEP['cave']
    for m in w.home['marks']: bad |= np.hypot(x - m['x'], z - m['z']) < KEEP['mark']
    for m in w.high: bad |= np.hypot(x - m['x'], z - m['z']) < KEEP['high']
    if w.info.get('wreck'): bad |= np.hypot(x - w.info['wreck'][0], z - w.info['wreck'][1]) < KEEP['wreck']
    for i, m in enumerate(w.water.get('thurs', [])): bad |= np.hypot(x - m[0], z - m[1]) < KEEP['round' if i else 'giant']
    for r in w.home['rooms']: bad |= np.hypot(x - (r['x0'] + r['x1']) / 2, z - (r['z0'] + r['z1']) / 2) < KEEP['lone']      # a hut that stands by itself
    return bad


def the_village(w, near):
    if near == 'church': return next((p for p in w.home['v_places'] if p.get('key') == 'kirkholm'), None)
    L = [p for p in w.home['v_places'] if p['role'] != 'ruin' and near and near.lower() in (p['name'].lower(), p.get('key', ''))]
    return L[0] if L else None


def led(back, l, k):
    """From a square back to where the search began, as places."""
    L = [k]
    while back[divmod(L[-1], l.wd)] >= 0: L.append(int(back[divmod(L[-1], l.wd)]))
    return [(l.x0 + k % l.wd * l.d, l.z0 + k // l.wd * l.d) for k in L]


def cut(P, long):
    """So much of a way, from its beginning."""
    o, r = P[:1], 0.
    for a, b in zip(P, P[1:]):
        r += math.hypot(b[0] - a[0], b[1] - a[1])
        o.append(b)
        if r > long: break
    return o


def to_village(l, p, x, z, sea):
    """How they go home of an evening: the first 160 m of it, for by then nobody sees them. A boat goes round the points to the landing."""
    q = l.isle
    if not hasattr(l, 'homes'): l.homes = {}
    k = (p['name'], sea)
    if k not in l.homes:
        if sea:
            H, go, edge = q.H, q.go, q.edge
            off = far_from(q.C > -2, 60 / q.d) * q.d
            q.H, q.go, q.edge = np.zeros_like(q.H), off > 3.5, off < 12
            i, j = q.ij(p['pier']['x'], p['pier']['z'])
            d = np.where(q.go, np.hypot(q.X - p['pier']['x'], q.Z - p['pier']['z']), 1e9)
            l.homes[k] = q.spread([np.unravel_index(np.argmin(d), d.shape)])
            q.H, q.go, q.edge = H, go, edge
        else:
            at = [q.ij(p['focus'][0] + a, p['focus'][1] + b) for a in range(-6, 7, 3) for b in range(-6, 7, 3)]
            l.homes[k] = q.spread([c for c in at if q.go[c]])
    cost, back = l.homes[k]
    i, j = q.ij(x, z)
    if cost[i, j] > 1e8: return []
    return cut(soft(led(back, q, i * q.wd + j), 6, None if sea else q.free), 160)


def moored(w, l, p, way):
    """Where she lies at the jetty: on its free side, her bow to the land, a step from the boards. The way there with its end laid beside the jetty instead of under it, and the place: x, z, yaw, and across from her to where one stands on the boards, x, z."""
    e = p['pier']
    d, r = np.array([e['dx'], e['dz']]), np.array([e['dz'], -e['dx']])
    end = np.array([e['x'], e['z']])
    boats = [np.array([b['x'], b['z']]) for b in w.home.get('v_boats', [])]
    best = None
    for side in (-1, 1):
        for back in (3.4, 2.4, 4.4):
            at = end - d * back + r * side * BERTH
            deep = max(l.isle.at(l.isle.H, *(at + d * k + r * side * .5)) for k in (-2.3, 0, 2.3))
            room = min([np.hypot(*(b - at)) for b in boats] or [99])
            if deep < -.35 and room > 3.4 and (best is None or room > best[0] + 1): best = (room, side, at, back)
    if best is None: return way, None
    _, side, at, back = best
    out = end + d * 6.0 + r * side * (BERTH + .9)
    far = [q for q in way if math.hypot(q[0] - end[0], q[1] - end[1]) > 9.5 and (q[0] - end[0]) * d[0] + (q[1] - end[1]) * d[1] > 5.0]
    up = -r * side * (BERTH - .45)      # across from her to where one stands on the boards
    return far + [[round(float(c), 1) for c in out]], [round(float(at[0]), 2), round(float(at[1]), 2), round(math.atan2(-d[0], -d[1]), 3), round(float(up[0]), 2), round(float(up[1]), 2)]


def along(l, a, b):
    """The trodden way from one village to another."""
    q = l.isle
    go = q.go
    for wide in (4, 14, 999):      # on it, by its side, or wherever one can go
        q.go = go & (l.way < wide)
        s = np.where(q.go, np.hypot(q.X - a['focus'][0], q.Z - a['focus'][1]), 1e9)
        cost, back = q.spread([np.unravel_index(np.argmin(s), s.shape)])
        e = np.where(cost < 1e8, np.hypot(q.X - b['focus'][0], q.Z - b['focus'][1]), 1e9)
        k = int(np.argmin(e))
        if e.min() < 40: break
    q.go = go
    return soft(led(back, q, k)[::-1], 6, q.free) if e.min() < 40 else []


def on_way(w, isles, n, K):
    """Those who are met on the way itself: the whole of it, from village to village."""
    V = [the_village(w, v) for v in K['way']]
    V = [v for v in V if v]
    if len(V) < 2:      # nobody named lives here: the villages of an island, one after another
        for l in isles:
            L = [p for p in w.home['v_places'] if int(p['l']) == l.i and p['role'] not in ('ruin',)]
            if len(L) > 1: V = L[:3]; break
        else: return None
    l = next((l for l in isles if l.i == int(V[0]['l'])), None)
    if l is None or any(int(v['l']) != l.i for v in V): return None
    P = []
    for a, b in zip(V, V[1:]):
        q = along(l, a, b)
        if not q: return None
        P += q[1:] if P else q
    town = [v for v in V if v['role'] == 'town']      # to its gate, not into its lanes
    if town: P = [p for p in P if all(box_far(v, np.array([p[0]]), np.array([p[1]]))[0] > 16 for v in w.home['v_places'] if v['role'] == 'town')]
    if K.get('out'): P = [p for p in P if all(box_far(v, np.array([p[0]]), np.array([p[1]]))[0] > K['out'] for v in w.home['v_places'])]
    if len(P) < 2: return None
    return {'way': P, 'l': l.i, 'x': P[len(P) // 2][0], 'z': P[len(P) // 2][1], 'rests': resting(w, l, P)}


REST = (90, 3, 1.4, 14)      # metres from one place he rests at to the next, how many, how far from anything solid, how far outside a village: he takes no more of its ground than a stone to sit on


def resting(w, l, P):
    """Where he sits down by the way: beside it, in the open, away from any village: [x, z, which way it looks (over the way), metres from the beginning]."""
    q = l.isle
    P = np.array(P, float)
    d = np.hypot(*np.diff(P, axis=0).T)
    far = np.concatenate([[0], np.cumsum(d)])
    C = []
    solid = np.array([[t[0], t[1]] for t in q.solids]).reshape(-1, 2)
    for m in np.arange(20, far[-1] - 20, 3):
        i = min(len(d) - 1, int(np.searchsorted(far, m, 'right') - 1))
        u = (P[i + 1] - P[i]) / d[i]
        a = P[i] + u * (m - far[i])
        for side in (-1, 1):
            n = np.array([-u[1], u[0]]) * side
            c = a + n * 2.5
            x, z = np.array([c[0]]), np.array([c[1]])
            if forbidden(w, l, x, z, REST[3])[0] or l.wet(x, z)[0] < 4 or q.at(q.C, *c) < 8: continue
            if count(solid, x, z, REST[2])[0] or not q.at(q.go, *c): continue
            h = [q.at(q.H, *(c + np.array(o))) for o in ((0, 0), (1.5, 0), (-1.5, 0), (0, 1.5), (0, -1.5))] + [q.at(q.H, *a)]
            if max(h) - min(h) > .55: continue
            C.append((count(solid, x, z, 9)[0] / 6 - 3 * (max(h) - min(h)) - .5 * q.at(q.worn, *c), m, c, math.atan2(-n[0], -n[1])))
    out = []
    for k, m, c, yaw in sorted(C, key=lambda c: -c[0]):
        if len(out) < REST[1] and all(abs(m - o[3]) > REST[0] for o in out): out.append([round(float(c[0]), 1), round(float(c[1]), 1), round(yaw, 2), round(float(m), 1)])
    return sorted(out, key=lambda o: o[3])


def on_ice(w, l, p, K):
    """Places out on the lakes that freeze: where the water is so deep that one sees it is water, and so shallow that the ice there bears whoever comes (src/ice.gd)."""
    q = l.isle
    o = []
    for t in w.home['lands'][l.i].get('water', []):
        if t['k'] != 'lake' or t['r'] < 15: continue
        for a in np.arange(48) * math.pi / 24:
            for r in np.arange(t['r'] * 1.1, 3, -.5):
                x, z = t['x'] + math.cos(a) * r, t['z'] + math.sin(a) * r
                d = t['y'] - q.at(q.H, x, z)
                if d < K['ice'][0]: continue
                if d > K['ice'][1] + .3: break
                X, Z = np.array([x]), np.array([z])
                if forbidden(w, l, X, Z)[0]: break
                c = Spot()
                c.x, c.z, c.l, c.box = float(x), float(z), l.i, float(box_far(p, X, Z)[0]) if p else 0.
                c.path = float(q.at(l.way, x, z))
                c.yaw = math.atan2(math.cos(a), math.sin(a))      # toward the shore it is nearest to: from there one comes
                c.wood = int(count(q.trees[:, :2], np.array([x + math.sin(c.yaw) * 9]), np.array([z + math.cos(c.yaw) * 9]), 9)[0])      # what hides him from there
                c.score = K['like'](c)
                o.append(c)
                break
    return sorted(o, key=lambda c: -c.score)


def fresh(w, l):
    """The squares of brooks and ponds that are deep enough for an eel, and how high each square of the land near them lies over their water."""
    q = l.isle
    over = np.full(q.H.shape, 99.)
    deep = np.zeros(q.H.shape, bool)
    for t in w.home['lands'][l.i].get('water', []):
        P = [(t['x'], t['z'], t['y'], t['r'] * 1.2)] if t['k'] == 'lake' else [tuple(p[:3]) + ((p[3] if len(p) > 3 else t['w'] * 1.3),) for p in t['pts']]
        for x, z, y, r in P:
            m = np.hypot(q.X - x, q.Z - z) < r + 4
            over[m] = np.minimum(over[m], q.H[m] - y)
            deep |= m & (q.H < y - .22)
    return np.stack([q.X[deep], q.Z[deep]], 1), over


def candidates(w, l, p, K):
    """Every square of the island that is as KINDS says, with what is known of it."""
    if 'ice' in K: return on_ice(w, l, p, K)
    q = l.isle
    sea = K.get('sea')
    I, J = l.squares(bool(sea), 1 if 'bank' in K else STEP)
    x, z = q.X[I, J], q.Z[I, J]
    far = box_far(p, x, z) if p else np.zeros(len(x))
    m = np.ones(len(x), bool)
    if 'box' in K and p: m &= (far >= K['box'][0]) & (far <= K['box'][1])
    pier = np.hypot(x - p['pier']['x'], z - p['pier']['z']) if 'pier' in K and p and p.get('pier') else far
    if 'pier' in K: m &= (pier >= K['pier'][0]) & (pier <= K['pier'][1])
    if 'foot' in K and l.foot is not None: m &= (l.foot[I, J] >= K['foot'][0]) & (l.foot[I, J] <= K['foot'][1])
    if 'bank' in K:
        wet, h = fresh(w, l)
        d = np.concatenate([np.hypot(wet[:, 0] - x[k:k + 3000, None], wet[:, 1] - z[k:k + 3000, None]).min(1) for k in range(0, len(x), 3000)]) if len(wet) else np.full(len(x), 99.)
        m &= (d >= K['bank'][0]) & (d <= K['bank'][1]) & (h[I, J] > .04) & (h[I, J] < .8) & (q.C[I, J] > 12)
    m &= ~forbidden(w, l, x, z)
    C = q.C[I, J]
    if sea: m &= (-C >= sea[0] * .33)      # the shore's field ends some fifteen metres out: how far it is beyond that is measured below
    else:
        if 'shore' in K: m &= (C >= K['shore'][0] - .01) & ((C <= K['shore'][1]) | (C >= 44))
        way = l.way[I, J]
        if 'high' in K: m &= (q.H[I, J] >= K['high'][0]) & (q.H[I, J] <= K['high'][1])
        if 'path' in K: m &= (way >= K['path'][0]) & (way <= K['path'][1])
        if 'bank' not in K: m &= (l.wet(x, z) > (6 if K.get('room', 0) > 2 else 3)) if K.get('shore', [9])[0] > 4 else m
        if 'bank' not in K: m &= count(l.rivers, x, z, 5) == 0
    I, J, x, z, far, C, pier = (a[m] for a in (I, J, x, z, far, C, pier))
    if not len(x): return []
    if sea:
        land = np.column_stack([q.X[(q.C > 0) & (q.C < 1.6)], q.Z[(q.C > 0) & (q.C < 1.6)]])
        d = np.concatenate([np.hypot(land[:, 0] - x[k:k + 200, None], land[:, 1] - z[k:k + 200, None]).min(1) for k in range(0, len(x), 200)])
        m = (d >= sea[0]) & (d <= sea[1])
        x, z, far, C, pier = x[m], z[m], far[m], -d[m], pier[m]
        I, J = I[m], J[m]
    r = int(max(2, round(K.get('room', 1.5) / q.d)))
    H = q.H
    lo, hi = H[I, J].copy(), H[I, J].copy()
    for a in np.arange(12) * math.pi / 6:
        h = H[np.clip(I + int(round(math.cos(a) * r)), 0, q.h - 1), np.clip(J + int(round(math.sin(a) * r)), 0, q.wd - 1)]
        lo, hi = np.minimum(lo, h), np.maximum(hi, h)
    slope = (hi - lo) / (2 * r * q.d)
    solid = np.array([[t[0], t[1]] for t in q.solids]).reshape(-1, 2)
    wood, open_ = count(q.trees[:, :2], x, z, 24), count(q.trees[:, :2], x, z, 11)
    flowers = count(l.flowers[:, :2], x, z, 13)
    o = []
    free = count(solid, x, z, K['room']) == 0 if 'room' in K else np.ones(len(x), bool)
    for k in np.where((slope <= K.get('flat', 9)) & free & (wood >= K.get('wood', (0,))[0]) & (wood <= K.get('wood', (0, 999))[1]) & (open_ <= K.get('open', 999)) & (flowers >= K.get('flowers', 0)))[0]:
        c = Spot()
        c.x, c.z, c.l, c.box, c.slope, c.wood, c.open, c.flowers, c.high = float(x[k]), float(z[k]), l.i, float(far[k]), float(slope[k]), int(wood[k]), int(open_[k]), int(flowers[k]), float(H[I[k], J[k]])
        c.path, c.shore, c.pier = float(l.way[I[k], J[k]]), float(C[k]), float(pier[k])
        if K.get('tree'):      # the tree itself: the nearest of its kind, as tall as may be, with room round it
            T = [t for t in l.kinds(K['tree']) if math.hypot(t[0] - c.x, t[1] - c.z) < 5 and count(solid, np.array([t[0]]), np.array([t[1]]), 1.9)[0] == 1]
            if not T: continue
            t = max(T, key=lambda t: t[2])
            c.tree, c.at = t[2], t
        c.score = K['like'](c)
        o.append(c)
    return sorted(o, key=lambda c: -c.score)


def choose(w, isles, kinds):
    out = []
    for n in kinds:
        K = KINDS[n]
        if K.get('way'):
            o = on_way(w, isles, n, K)
            if o is None: print('! no way for', n); continue
            out.append({'id': n, 'at': [o]})
            print('%-11s a way of %.0f m, %d points, rests at %s' % (n, sum(math.hypot(b[0] - a[0], b[1] - a[1]) for a, b in zip(o['way'], o['way'][1:])), len(o['way']), o['rests']))
            continue
        p = the_village(w, K['near'])
        if p is None and w.name in ('home', 'south', 'north'): print('! no village for', n); continue
        L = isles if p is None else [l for l in isles if l.i == int(p['l'])]
        if p is None: near = lambda l, x, z: min((v for v in w.home['v_places'] if int(v['l']) == l and v['role'] != 'ruin'), key=lambda v: math.hypot(v['focus'][0] - x, v['focus'][1] - z), default=None)
        C = sorted((c for l in L for c in candidates(w, l, p, K)), key=lambda c: -c.score)
        if 'seen' in K:      # those that would do best are looked at from the way
            C = C[:90]
            for c in C: c.seen = seen(next(l for l in L if l.i == c.l), c)
            C = sorted((c for c in C if c.seen >= K['seen']), key=lambda c: -c.score - 1.6 * c.seen)
        mine = []
        for c in C:
            if len(mine) == K['n']: break
            if any(math.hypot(c.x - o['x'], c.z - o['z']) < (APART if n in STAYS and q['id'] in STAYS else CLOSE if q['id'] in STAYS else TURNS) for q in out for o in q['at'] if not o.get('way')): continue
            if any(math.hypot(c.x - o['x'], c.z - o['z']) < TURNS for o in mine): continue
            mine.append(place(w, next(l for l in L if l.i == c.l), n, c, p or near(c.l, c.x, c.z)))
        if len(mine) < K['n']: print('!', n, 'has', len(mine), 'of', K['n'], 'places, out of', len(C), 'squares that would do')
        if not mine: continue
        out.append({'id': n, 'at': mine})
        print('%-11s %s' % (n, '; '.join('%.0f, %.0f (%.0f m from the village, %.0f from a way)' % (a['x'], a['z'], a.get('box', 0), a.get('path', 0)) for a in mine)))
    return out


def seen(l, c):
    """From how great a part of the ways round it one sees who stands there, past the land and the spruces."""
    q = l.isle
    J, I = np.meshgrid(np.arange(q.wd), np.arange(q.h))
    r = np.hypot(q.X - c.x, q.Z - c.z)
    m = l.ways & (r > 8) & (r < 45)
    if not m.any(): return 0.
    i, j = I[m], J[m]
    ci, cj = (c.z - q.Z[0, 0]) / q.d, (c.x - q.X[0, 0]) / q.d
    top = q.H[int(round(ci)), int(round(cj))] + 1.2
    clear = np.ones(len(i), bool)
    for t in np.linspace(.06, .94, 30):
        a, b = np.round(i + (ci - i) * t).astype(int), np.round(j + (cj - j) * t).astype(int)
        clear &= q.H[a, b] < (q.H[i, j] + 1.6) * (1 - t) + top * t
    p = np.stack([q.X[i, j], q.Z[i, j]], 1)      # a spruce has its boughs down to the ground, the others are but a trunk
    v = np.array([c.x, c.z]) - p
    for t in l.kinds('pine') + l.kinds('oldPine'):
        w = np.array(t[:2]) - p
        if min(np.hypot(w[:, 0], w[:, 1])) > 45: continue
        k = np.clip((w * v).sum(1) / (v * v).sum(1), 0, 1)
        clear &= np.hypot(*(w - v * k[:, None]).T) > 2.1
    return float(clear.mean())


def place(w, l, n, c, p):
    """What the game is told of one: the place, which way it lies open (toward the nearest way, from where he comes), and what there is to go to."""
    q = l.isle
    o = {'x': round(c.x, 1), 'z': round(c.z, 1), 'l': c.l, 'box': round(c.box), 'path': round(c.path)}
    m = l.ways
    if n == 'boat': m = (q.C > .5) & (q.C < 2)
    d = np.where(m, np.hypot(q.X - c.x, q.Z - c.z), 1e9)
    i, j = np.unravel_index(np.argmin(d), d.shape)
    o['yaw'] = round(math.atan2(q.X[i, j] - c.x, q.Z[i, j] - c.z), 2)
    if n == 'eels':      # the land before her, the water at her back
        W = fresh(w, l)[0]
        W = W[np.hypot(W[:, 0] - c.x, W[:, 1] - c.z) < 4]
        o['yaw'] = round(math.atan2(c.x - W[:, 0].mean(), c.z - W[:, 1].mean()), 2)
    if hasattr(c, 'yaw'): o['yaw'] = round(c.yaw, 2)
    if KINDS[n].get('face'):      # it lies open to where there are fewest trees, on the side one comes from
        T = l.isle.trees
        full = lambda a: sum(max(0., 1 - abs(math.remainder(math.atan2(t[0] - c.x, t[1] - c.z) - a, 2 * math.pi)) / 1.0) * (1 if r < 9 else .4) for t in T for r in [math.hypot(t[0] - c.x, t[1] - c.z)] if r < 14)
        o['yaw'] = round(min((o['yaw'] + k * .26 for k in range(-6, 7)), key=lambda a: full(a) + .5 * abs(a - o['yaw'])), 2)
    if getattr(c, 'at', None) is not None:      # it is by the tree itself
        o['tree'] = [c.at[3], c.at[4], round(c.at[0], 2), round(c.at[1], 2)]
        o['x'], o['z'] = o['tree'][2:]
    if n == 'herbs':      # the flowers she goes from one to the next of, never two nearer than a step or two
        F = sorted((f for f in l.flowers if math.hypot(f[0] - c.x, f[1] - c.z) < 15), key=lambda f: math.hypot(f[0] - c.x, f[1] - c.z))
        P = []
        for f in F:
            if all(math.hypot(f[0] - g[0], f[1] - g[1]) > 1.7 for g in P): P.append([round(float(f[0]), 1), round(float(f[1]), 1)])
        o['flowers'] = P[:18]
    if p:
        ashore = (c.x, c.z)
        if n == 'icefisher': ashore = next(((c.x + math.sin(c.yaw) * k, c.z + math.cos(c.yaw) * k) for k in range(2, 40) if q.at(q.go, c.x + math.sin(c.yaw) * k, c.z + math.cos(c.yaw) * k)), ashore)
        h = to_village(l, p, *ashore, n == 'boat') if n != 'boat' or p.get('pier') else None
        if h and n == 'boat' and p.get('pier'):
            h, berth = moored(w, l, p, h)
            if berth: o['berth'] = berth
        if h: o['home'] = ([[round(ashore[0], 1), round(ashore[1], 1)]] if n == 'icefisher' else []) + h
    return o


def main():
    name = sys.argv[1]
    if name not in AT: AT[name] = (os.path.join(DATA, name),) * 2
    w = Water(name)
    from heights import rd
    w.R = np.frombuffer(rd(w.b + '/things.bin'), np.float32).reshape(-1, 16)
    try: w.high = json.load(open(os.path.join(w.a, 'heights.json')))['high']
    except FileNotFoundError: w.high = []
    try: w.water = json.load(open(os.path.join(w.a, 'water.json'), encoding='utf-8'))
    except FileNotFoundError: w.water = {}
    kinds = OF.get(name.rstrip('0123456789'), OF['new'])
    want = {int(p['l']) for k in kinds for p in [the_village(w, KINDS[k]['near'])] if p} or set(range(len(w.home['lands'])))
    isles = []
    for i in sorted(want):
        l = Land(w, i)
        l.flowers = l.things('flower_', 'wildHerbs')
        l.kinds = lambda k, l=l: [(t[0], t[1], t[3], t[5], int(t[6])) for t in l.isle.solids if len(t) > 6 and str(t[5]).startswith(k + '_')]
        isles.append(l)
    out = choose(w, isles, kinds)
    with open(os.path.join(w.a, 'wayside.json'), 'w', encoding='utf-8', newline='\n') as f: json.dump(out, f, separators=(',', ':'))
    if len(sys.argv) > 2: draw(w, isles, out, sys.argv[2])


def draw(w, isles, out, path):
    """The island from above with the places on it."""
    from base import look
    l = isles[0].isle
    marks = [(p['name'], [(p['box'][0], p['box'][1]), (p['box'][2], p['box'][1]), (p['box'][2], p['box'][3]), (p['box'][0], p['box'][3]), (p['box'][0], p['box'][1])], (120, 40, 30)) for p in w.home['v_places'] if int(p['l']) == l.i]
    marks += [(q['id'], [tuple(b) for b in a.get('way', a.get('home', []))], (40, 60, 160)) for q in out for a in q['at'] if a['l'] == l.i and (a.get('way') or a.get('home'))]
    marks += [(q['id'] + str(i), [(a['x'], a['z'])], (220, 30, 30)) for q in out for i, a in enumerate(q['at']) if a['l'] == l.i]
    H = l.H.copy()
    look(H, l.d, path, l.x0, l.z0, 5, 2 if l.wd < 900 else 1, marks)


if __name__ == '__main__': main()

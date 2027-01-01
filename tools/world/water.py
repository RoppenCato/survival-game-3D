"""A new water made from nothing: islands, houses, roads, woods, people, written as the game reads them (game/data/<water>/). How: docs/state/waters.md; the smallest whole example: trial.py.

    from water import *
    w = Water('south', way=[0, 1], next={'north': 'home'})
    i = w.island('akkerey', 'big', [(x, z), ...])         the outline of its shore; a name out of game/text/waters.json, or any other
    i.hill(x, z, 20, 90); i.terrace([(x, z), ...], 12)    the land, in the order it is written; it is there at once: i.y(x, z)
    p = i.place('humleby', 'village', x, z)               a village, with p.house(...), p.put(...), p.folk(...), p.road(...)
    i.wild('mixed')                                       woods and undergrowth wherever nothing else is
    w.save()

Metres; x east, z south. A turn is in degrees and says which way a thing looks: 0 south, 90 east, 180 north, 270 west.
Where something is, `where`: (x, z, r) a circle; [(x, z), ...] an outline, rounded at its corners; Box(x, z, wide, deep, turn); Line([(x, z), ...], wide); or a function of x and z that gives 0 to 1."""
import sys, time
from base import *
import buildings, wild

SEA = ((-300, -29.62), (-44, -29.6), (-38, -26.5), (-35.1, -23.5), (-27.7, -15.07), (-22.6, -10.5), (-19.7, -8.3), (-14.9, -5.07), (-9.8, -2.63), (-6.8, -1.57), (-4.2, -.87), (-2.1, -.46), (-.5, -.14), (0, 0))   # how deep it is so far from land
RISE = ((0, 1, 2, 3, 4, 6, 8, 12, 16, 20, 30, 46), (0, .2, .3, .41, .5, .68, .88, 1.3, 1.7, 2.05, 2.7, 3.2))      # how the land rises from the shore
MARGIN = 46.                # metres of its own sea round an island
FAR = 5                     # metres between the points of the coarse map of the whole water
KIND = {'earth': (0, 0), 'gravel': (0, 1), 'ash': (0, 2), 'moss': (0, 3), 'snow': (1, 0), 'heath': (1, 1), 'cobble': (1, 2), 'flags': (1, 3)}      # which picture, which of its four; planks are laid on earth
NAMES = json.load(open(os.path.join(ROOT, 'game/text/waters.json'), encoding='utf-8'))


# ---------------------------------------------------------------- where

class Box:
    def __init__(s, x, z, wide, deep, turn=0.): s.x, s.z, s.w, s.d, s.a = x, z, wide, deep, np.radians(turn)

class Line:
    def __init__(s, points, wide): s.P, s.wide = points, wide


def within(x, z, P):
    """Which points lie within an outline. Each edge is only asked about the points it could be beside, so that a long outline on a large island is quick."""
    P = np.asarray(P, float)
    m = np.zeros(np.shape(x), bool)
    i = (x >= P[:, 0].min()) & (x <= P[:, 0].max()) & (z >= P[:, 1].min()) & (z <= P[:, 1].max())
    X, Z = np.asarray(x)[i], np.asarray(z)[i]
    o = np.argsort(Z, kind='stable')
    X, Z, r = X[o], Z[o], np.zeros(len(o), bool)
    for a, b in zip(P, np.roll(P, -1, 0)):
        if a[1] == b[1]: continue
        j, k = np.searchsorted(Z, sorted((a[1], b[1])))
        r[j:k] ^= X[j:k] < (b[0] - a[0]) * (Z[j:k] - a[1]) / (b[1] - a[1]) + a[0]
    back = np.zeros(len(o), bool)
    back[o] = r
    m[i] = back
    return m


def ring(P, every=1.):
    """An outline as a closed line with a point every so many metres, its corners rounded."""
    P = np.asarray(P, float)
    Q = np.vstack([P[-1:], P, P[:2]])
    out = []
    for i in range(1, len(Q) - 2):
        a, b, c, d = Q[i - 1:i + 3]
        n = max(2, int(np.linalg.norm(c - b) / every))
        t = np.arange(n)[:, None] / n
        out.append(.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return np.vstack(out)


def near_line(x, z, L, reach):
    """Metres to the nearest point of a line (reach where further) and that point's number."""
    D, K = to_line(x, z, L, reach)
    return np.where(np.isfinite(D), D, reach), K


def deep_in(x, z, where, reach=30.):
    """Metres each point of a grid lies within a place, under nought outside it; no more than reach either way."""
    if callable(where): return (np.clip(where(x, z), 0, 1) - .5) * 2 * reach
    if isinstance(where, Box):
        dx, dz = x - where.x, z - where.z
        u, v = dx * np.cos(where.a) - dz * np.sin(where.a), dx * np.sin(where.a) + dz * np.cos(where.a)
        a, b = np.abs(u) - where.w / 2, np.abs(v) - where.d / 2
        return np.clip(-(np.hypot(np.maximum(a, 0), np.maximum(b, 0)) + np.minimum(np.maximum(a, b), 0)), -reach, reach)
    if isinstance(where, Line): return np.maximum(where.wide / 2 - near_line(x, z, along(where.P, .5), reach + where.wide / 2)[0], -reach)
    if isinstance(where, tuple) and len(where) == 3 and np.isscalar(where[0]): return np.clip(where[2] - np.hypot(x - where[0], z - where[1]), -reach, reach)
    P = ring(where, max(.5, (x[0, 1] - x[0, 0]) / 2))
    d, _ = near_line(x, z, P, reach)
    return np.where(within(x, z, P), d, -d)


def spun(x, z, a):
    """A step in a thing's own directions as one in the world's: a is its yaw."""
    return x * np.cos(a) + z * np.sin(a), z * np.cos(a) - x * np.sin(a)


def run(points, closed, long):
    """A line in pieces of about `long` metres: its joints. A closed one goes round with its inside on the right."""
    if closed:
        P = np.asarray(points, float)
        if (P[:, 0] * np.roll(P[:, 1], -1) - np.roll(P[:, 0], -1) * P[:, 1]).sum() < 0: P = P[::-1]
        L = ring(P, .1)
        L = np.vstack([L, L[:1]])
    else: L = along(np.array(points, float), .1)
    far = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(L, axis=0).T))])
    t = np.linspace(0, far[-1], max(1, int(round(far[-1] / long))) + 1)
    return np.stack([np.interp(t, far, L[:, 0]), np.interp(t, far, L[:, 1])], 1)


# ---------------------------------------------------------------- what there is to set down: taken from home water

# What lay so much over the board of its shelf, the lid of its barrel or its trestles in the houses kept (assets/world/houses.json.gz; at home indoors.gd sets it down itself): tests/footing.gd found it
LOW = {'toyShip': .10, 'cheeses': .10, 'leather': .10, 'sailcloth': .10, 'saltBag': .11, 'rope': .07}


class Stock:
    """Each kind of thing as it stands in home water, over and over: with its size and lean, what stops a man there, what is gathered of it and what is left of it, who works or sits at it."""
    def __init__(s, of=None):
        """of: home water while it is being made (home.json's own, info.json's, the rows of all things, [(an island's info, H, C)]); else as it lies in game/data."""
        R = lambda n: gzip.open(os.path.join(TO, n + '.gz')).read()
        s.shapes = json.load(open(os.path.join(TO, 'home/shapes.json')))
        if of: h, info, A, L = of
        else:
            h, info = json.loads(R('home/home.json')), json.loads(R('info.json'))
            A = np.frombuffer(R('home/things.bin'), np.float32).reshape(-1, 16).astype(float)
            L = []
            for q in info['lands']:
                a = np.frombuffer(R(f"land{q['id']}_h.bin"), np.float32).reshape(q['H'], q['W'], 2)
                L.append((q, a[..., 0], a[..., 1]))
        s.home, s.info = h, info
        own = h.get('yards')             # what yards.py has set out at home is not learnt from: a change there would shift every made water
        def ground(x, z):
            y, best = np.full(len(x), np.nan), np.full(len(x), -1e9)
            for q, H, C in L:
                u, v = (x - q['x0']) / q['step'], (z - q['z0']) / q['step']
                m = (u > 1) & (v > 1) & (u < q['W'] - 2) & (v < q['H'] - 2)
                c = np.where(m, bil(C, u, v), -1e9)
                k = c > best
                y[k], best[k] = bil(H, u, v)[k], c[k]
            return y
        solid = {(q[5], int(q[6])): q for q in h['solids'] if len(q) > 6}
        grow = {(d['q'][0], int(d['q'][1])): d for d in h['grow']}
        after = {(d['alt'][0], int(d['alt'][1])) for d in h['grow'] if d.get('alt')}
        rng = np.random.default_rng(5)
        s.kinds = {}
        for n, (f, k) in h['things'].items():
            f, k = int(f), int(k if own is None else own.get(n, 0))
            if not k: continue
            G = ground(A[f:f + k, 9], A[f:f + k, 11])
            pick = [i for i in range(k) if (n, i) not in after and A[f + i, 15] < .5 and np.isfinite(G[i])]
            if len(pick) > 60: pick = sorted(rng.choice(pick, 60, replace=False))
            out = []
            for i in pick:
                r = A[f + i]
                o = dict(row=r.copy(), size=float(np.linalg.norm(r[3:6])), off=float(np.clip(r[10] - G[i], -.6, .3)), yaw=float(np.arctan2(r[6], r[8])))
                q = solid.get((n, i))
                if q: o['solid'] = (q[0] - r[9], q[1] - r[11], q[2], q[3] - r[10], q[4] if q[4] < -90 else q[4] - r[10])
                d = grow.get((n, i))
                if d:
                    o['grow'] = {a: b for a, b in d.items() if a not in ('id', 'l', 'x', 'y', 'z', 'q', 'alt')}
                    if d.get('alt'):
                        e = A[int(h['things'][d['alt'][0]][0]) + int(d['alt'][1])]
                        o['alt'] = (d['alt'][0], e.copy(), float(e[10] - r[10]))
                out.append(o)
            if out: s.kinds[n] = out
        s.use = {}                       # who works or sits at a thing: read off the nearest of each
        rows = {n: A[int(f):int(f + (k if own is None else own.get(n, 0)))] for n, (f, k) in h['things'].items() if (k if own is None else own.get(n, 0)) and (n in buildings.WORK)}
        for key, what, reach in (('v_things', 'use', .5), ('v_seats', 'seats', .6)):
            for d in h[key]:
                best, m = None, reach
                for n, P in rows.items():
                    if what == 'seats' and n not in ('logSeat', 'bench', 'stool', 'elmBench'): continue
                    e = np.hypot(P[:, 9] - d['x'], P[:, 11] - d['z'])
                    if e.min() < m: m, best = float(e.min()), (n, P[int(e.argmin())])
                if best is None or (best[0], what) in s.use: continue
                r = best[1]
                a = float(np.arctan2(r[6], r[8]))
                u, v = spun(d['x'] - r[9], d['z'] - r[11], -a)
                s.use[best[0], what] = {**{q: b for q, b in d.items() if q not in ('x', 'z', 'l', 'a')}, 'dx': float(u), 'dz': float(v), 'da': float(d['a'] - a)}
        for n, (word, r) in buildings.WORK_TOO.items(): s.use.setdefault((n, 'use'), {'n': word, 'r': r, 'dx': 0., 'dz': 0., 'da': 0.})
        s.houses = json.loads(gzip.open(os.path.join(FROM, 'houses.json.gz')).read())
        for t in (t for o in s.houses if o['id'] in ('store', 'byre', 'smithy', 'boathouse', 'lean') for t in o['things']):
            t[11] -= .07 if t[0] == 'rowboat' and t[11] < 1. else LOW.get(t[0], 0.) if t[11] > 1.1 else 0.

    def box(s, n):
        """x0, x1, z0, z1, y0, y1 of a shape."""
        b = s.shapes[n].get('box', [[0, 0, 0], [0, 0, 0]])
        return b[0][0], b[1][0], -b[1][1], -b[0][1], b[0][2], b[1][2]


def yaw_row(a, sx=1., sy=1., sz=1.): return [np.cos(a) * sx, 0, -np.sin(a) * sx, 0, sy, 0, np.sin(a) * sz, 0, np.cos(a) * sz]


def named(name):
    """A place of game/text/waters.json by its key: its key and its name; else no key and the name as it is."""
    q = NAMES['places'].get(name)
    return (name, q['name']) if q else (None, name)


# ---------------------------------------------------------------- a water

class Water:
    def __init__(s, id, seed=1, **about):
        """about: what the water is like, in the words of waters.gd's IS (weather, light, beasts, wind, region, next ...); what is not said is as there."""
        s.id, s.about, s.t = id, about, time.time()
        s.rng = np.random.default_rng(seed)
        s.sown, s.by_rule = [0, 0], 0                      # how many things to gather have their number; by_rule: 1 while what was laid by rule is set down (Isle._late), whose numbers begin further up
        s.seed = seed * 1000
        s.stock = Stock()
        s.spare = ()                                        # what grows by no rule here, by how its name begins: only where somebody has sown it (flint is not on every island of home water)
        s.firm = False                                      # nothing grows or lies out over an edge (a new world: new.py). The waters that stand were laid before it: there the same dice are to give the same
        s.isles, s.places, s.rows = [], [], {}
        s.solids, s.grow, s.walls, s.rooms, s.slabs, s.roofs = [], [], [], [], [], []
        s.v = {k: [] for k in ('v_things', 'v_plots', 'v_fires', 'v_doors', 'v_wells', 'v_seats', 'v_boats', 'v_beds', 'lamps', 'shafts', 'smokes', 'benches', 'tables', 'beds', 'chests', 'marks', 'spots', 'panes', 'lit')}
        s.woke, s.mouth, s.gates, s.told = None, None, [], {}
        s.way, s.more, s.plain = [], {}, {}                 # the way from where he wakes; and what one water alone has, in the words of home.json and of info.json (home.py)
        s.apart = False                                     # each island has dice of its own for what grows and lies on it, so that a change on one moves nothing on another (home.py)

    def island(s, name, role, outline, **o):
        """An island by the outline of its shore. role: big, town, village, hamlet, farm, wild, skerry ... More: Isle."""
        s.isles.append(Isle(s, len(s.isles), name, role, outline, **o))
        return s.isles[-1]

    def wake(s, x, z, turn=0.):
        """Where one stands who has no bed here and no ship."""
        s.woke = [round(x, 2), round(z, 2), round(float(np.radians(turn)), 4)]
        return s

    def mark(s, key, x, z, near=14., cave=False):
        """A spot with a name that is no village (vrakey, rimfonn, redhall): he has been there when he has stood so near. cave: x and z are the cave's own."""
        s.told[key] = [round(x, 1), round(z, 1), near, 1 if cave else 0]
        return s

    def cave(s, x, z, turn=0., name=''):
        """Where the water's cave (cave.res) opens: its mouth, and which way one comes out of it."""
        a = float(np.radians(turn))
        s.mouth = {'x': x, 'z': z, 'out': {'x': round(x + np.sin(a) * 2.2, 2), 'z': round(z + np.cos(a) * 2.2, 2), 'yaw': a}, 'name': name}
        return s

    # ---- one thing

    def thing(s, n, x, y, z, a=0., size=1., solid=None, tint=None, isle=None, ghost=False):
        """Sets down one thing as it stands in home water, or bare as it was made if there is none there; gives its number. ghost: draws and counts as if it stood there, and sets nothing down, so that whatever comes after stands where it stood."""
        if n not in s.stock.shapes: raise SystemExit(f'there is no shape called {n}')
        src = s.stock.kinds.get(n)
        o = src[int(s.rng.integers(len(src)))] if src else None
        if o and 'grow' in o: s.sown[s.by_rule] += 1
        if ghost: return -1
        L = s.rows.setdefault(n, [])
        i = len(L)
        e = np.linalg.norm(o['row'][:9].reshape(3, 3), axis=1) * size if o else (size, size, size)      # its own proportions
        x, y, z = float(x), float(y), float(z)
        L.append(np.array(yaw_row(a, *e) + [x, y, z] + list(tint or (o['row'][12:15] if o else (1, 1, 1))) + [0.], float))
        if solid is not None:
            if solid[0] > 0: s.solids.append([round(x, 3), round(z, 3), round(solid[0], 3), round(y + solid[1], 3), solid[2] + y if len(solid) > 2 else -99., n, float(i)])
        elif o and 'solid' in o:
            q = o['solid']
            u, v = spun(q[0], q[1], a - o['yaw'])
            s.solids.append([round(x + u * size, 3), round(z + v * size, 3), round(q[2] * size, 3), round(y + q[3] * size, 3), -99. if q[4] < -90 else round(y + q[4] * size, 3), n, float(i)])
        if o and 'grow' in o:
            l = isle.i if isle else 0
            d = {'id': float(l * 100000 + 60000 * s.by_rule + s.sown[s.by_rule]), 'l': float(l), 'x': round(x, 3), 'y': round(y, 3), 'z': round(z, 3), 'q': [n, float(i)], **o['grow']}
            if 'r' in d: d['r'] = round(d['r'] * size, 3)
            if 'alt' in o:
                m, e, dy = o['alt']
                e = e.copy()
                e[:9] = yaw_row(a, *(np.linalg.norm(e[:9].reshape(3, 3), axis=1) * size))
                e[9:12] = [x, y + dy * size, z]
                s.rows.setdefault(m, []).append(e)
                d['alt'] = [m, float(len(s.rows[m]) - 1)]
            s.grow.append(d)
        return i

    def row(s, n, basis, at, tint=(1, 1, 1)):
        """One thing by its three axes and its place, nothing more to it: a piece of something."""
        s.rows.setdefault(n, []).append(np.array([*basis, *at, *tint, 0.], float))
        return len(s.rows[n]) - 1

    def any_of(s, names): return names if isinstance(names, str) else names[int(s.rng.integers(len(names)))]

    # ---- all of it written

    def save(s, show=None):
        """Lays out all that was asked for and writes it. show: a path without its ending, for a picture of each island from above."""
        os.makedirs(os.path.join(TO, s.id), exist_ok=True)
        for f in ('_finish', '_stand', '_late', '_paint'):
            if f == '_late': own = {n: len(L) for n, L in s.rows.items()}       # from which number on a thing was laid by rule (home.json's own word for it: yards)
            for l in s.isles:
                if s.apart: s.rng = np.random.default_rng([s.seed, l.i, *f.encode()])
                getattr(l, f)()
        for p in s.places: p._people()
        for f in getattr(s, 'last', []): f(s)      # what a water changes when all of it stands
        import south_kit
        south_kit.roofs_on(s.rows)
        F, far = s._far()
        lands = [l._write() for l in s.isles]
        out = lambda n, b: write(f'{s.id}/{n}', b)
        dump = lambda o: json.dumps(o, separators=(',', ':'), ensure_ascii=False, default=float).encode()
        out('far.bin', F.astype(np.float32).tobytes())
        info = {k: v for k, v in s.stock.info.items() if k not in ('lands', 'far', 'walls', 'wreck')}
        info.update(far=far, lands=[a for a, _, _ in lands], walls=[], wreck=[0, 0])
        info.update(s.plain)
        out('info.json', dump(info))
        json.dump([q for _, _, S in lands for q in S], open(os.path.join(TO, s.id, 'squares.json'), 'w'), separators=(',', ':'))
        if s.woke is None: s.woke = [round(s.isles[0].cx, 2), round(s.isles[0].cz, 2), 0.]
        lands[0][1]['wake'], lands[0][1]['way'] = s.woke, s.way
        h = {'things': {}, 'grow': s.grow, 'solids': s.solids, 'walls': s.walls, 'rooms': s.rooms, 'slabs': s.slabs, 'roofs': s.roofs, 'fire': None, 'deck': .78, 'mends': [], 'floors': 0, 'lore': {}, 'J': {'P': [1e5, 1e5], 'props': [], 'items': []},
             'KNOLL': {'x': 1e5, 'z': 1e5, 'r': 1, 'h': 0}, 'mouth': s.mouth or {}, 'rivers': 0, 'v_places': [p.data() for p in s.places], 'gates': s.gates, 'lands': [b for _, b, _ in lands], **s.v, **s.more}
        f, R = 0, []
        for n in sorted(s.rows):
            L = s.rows[n]
            h['things'][n] = [f, len(L)]
            f += len(L)
            R += L
        out('things.bin', np.array(R, np.float32).tobytes())
        if any(l.late for l in s.isles): h['yards'] = own
        out('home.json', dump(h))
        x0, z0, x1, z1 = s.edges
        wide = float(np.ceil(max(x1 - x0, z1 - z0) / 256) * 256)
        cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
        a = {'id': s.id, 'heart': [round(cx), round(cz)], 'reach': [round((x1 - x0) / 2), round((z1 - z0) / 2)], 'chart': [round(cx - wide / 2), round(cz - wide / 2), wide], 'eye': s.woke[:2], 'marks': s.told,
             'people': {str(p.i): p.who for p in s.places if p.who}}
        a.update(s.about)
        with open(os.path.join(TO, s.id, 'water.json'), 'w', encoding='utf-8', newline='\n') as o: json.dump(a, o, indent=1, ensure_ascii=False, default=float)
        size = sum(os.path.getsize(os.path.join(TO, s.id, n)) for n in os.listdir(os.path.join(TO, s.id))) / 1e6
        print(f"{s.id}: {len(s.isles)} islands, {len(s.places)} places, {len(s.rooms)} rooms, {f} things, {len(s.grow)} to gather, {len(s.solids)} solids, {len(s.walls)} walls, {sum(len(p.who) for p in s.places)} people; {size:.1f} MB, {time.time() - s.t:.0f} s")
        if show:
            for l in s.isles: l.show(f'{show}_{l.i}.png')

    def _far(s):
        m = 430
        x0, z0 = min(l.x0 for l in s.isles) - m, min(l.z0 for l in s.isles) - m
        x1, z1 = max(l.x1 for l in s.isles) + m, max(l.z1 for l in s.isles) + m
        s.edges = x0, z0, x1, z1
        W, D = int(np.ceil((x1 - x0) / FAR)) + 1, int(np.ceil((z1 - z0) / FAR)) + 1
        x, z = np.meshgrid(x0 + np.arange(W) * FAR, z0 + np.arange(D) * FAR)
        H, C = np.full(x.shape, -99.), np.full(x.shape, -300.)
        for l in s.isles:
            i = (x > l.x0 + 1) & (x < l.x1 - 1) & (z > l.z0 + 1) & (z < l.z1 - 1)
            h, c = l._at(blur(l.H, 1), x[i], z[i]), l._at(l.C, x[i], z[i])
            k = c > C[i]
            H[i], C[i] = np.where(k, h, H[i]), np.where(k, c, C[i])
        d = coast(H, FAR, 260, 47)
        sea = H < 0
        C = np.where(sea, np.maximum(C, d), C)
        H = np.where(sea & (C < -MARGIN + 6), np.interp(C, *zip(*SEA)), H)
        return np.stack([H, C], -1), {'w': W, 'h': D, 'x0': x0, 'z0': z0, 's': FAR}


# ---------------------------------------------------------------- an island

class Isle:
    EVEN = 1.                # its corner lies on a whole number of so many metres

    def __init__(s, w, i, name, role, outline, step=1., beach=1., rough=1., ragged=7., rise=RISE, slack=(0., 0.)):
        """step: metres between the points of its heights; .5 for a small island that is seen close. beach: how broad its shores are. rough: how much the ground swells by itself. ragged: metres by which the shore wanders off the outline.
        slack: its square is made up to whole pieces of 96 points; how much of what that adds lies west and north of it (0 to 1), where another island lies close on the other side."""
        s.w, s.i, s.role, s.step = w, i, role, step
        s.key, s.name = named(name)
        P = ring(outline, 2.)
        a, b = P.min(0) - MARGIN - ragged, P.max(0) + MARGIN + ragged
        s.x0, s.z0 = (float(np.floor(q / s.EVEN) * s.EVEN) for q in a)
        fit = 96 * step
        wide, deep = [int(np.ceil((b[k] - (s.x0, s.z0)[k]) / fit)) * fit for k in (0, 1)]
        s.x0, s.z0 = s.x0 - float(np.floor((wide - (b - a)[0]) * slack[0])), s.z0 - float(np.floor((deep - (b - a)[1]) * slack[1]))
        s.x1, s.z1 = s.x0 + wide, s.z0 + deep
        s.W, s.D = int(wide / step) + 1, int(deep / step) + 1
        s.x, s.z = np.meshgrid(s.x0 + np.arange(s.W) * step, s.z0 + np.arange(s.D) * step)
        s.cx, s.cz, s.r = float((a[0] + b[0]) / 2), float((a[1] + b[1]) / 2), float(np.hypot(*(b - a)) / 2 - MARGIN)
        if w.about.get('region') == 'home': s.cx, s.cz, s.r = float((P.min(0) + P.max(0))[0] / 2), float((P.min(0) + P.max(0))[1] / 2), float(np.ptp(P, 0).mean() / 2)      # the game goes by it for what lives there (ch1.gd): how far it reaches, as home water's islands have it, and not its square
        s.sd = w.seed + i * 100
        x, z, n = s.x, s.z, s.sd
        wx, wz = x + fbm(x, z, 34, n + 1) * ragged + noise(x, z, 9, n + 2) * ragged * .17, z + fbm(x, z, 34, n + 11) * ragged + noise(x, z, 9, n + 12) * ragged * .17
        C = coast(np.where(s._shore(within(wx, wz, P), wx, wz), 1., -1.), step, MARGIN, 47)
        C += noise(x, z, 12, n + 21) * 1.4 * ss(2, 8, np.abs(C))
        broad = C / beach * np.exp(noise(x, z, 58, n + 22) * .6 + noise(x, z, 23, n + 23) * .3)
        s.H = np.where(C > 0, np.interp(np.maximum(broad, 0), *rise), np.interp(C, *zip(*SEA)))
        s.H += ss(7, 30, C) * (fbm(x, z, 64, n + 31) * 1.1 + noise(x, z, 19, n + 32) * .22) * rough
        s.C = C
        s.kept = np.zeros(x.shape)               # 1: this ground is settled (a road, a house's plot); what comes after leaves it
        s.busy = np.zeros(x.shape, bool)         # nothing grows here
        s.n = 0                                  # so many shapings: each has noise of its own
        s.lakes, s.rivers, s.roads, s.lots, s.todo, s.fences, s.fields, s.plots = [], [], [], [], [], [], [], []
        s.woods, s.wilds, s.open_, s.paints, s.terraces, s.info = [], [], [], [], [], {}
        s.sparse = []                            # f(x, z), 0 to 1: how much of its trees the wild keeps there (the land round a town: grow_town.country)
        s.sown = []                              # (names, how many, where, metres clear, only there): what is sown by number (sow)
        s.late, s.ghosts, s.settled = [], [], None      # what stands last, and what gives way to it (_late)

    # ---- the land

    def _shore(s, m, wx, wz):
        """Which points are land, before its heights are made (m: those within its outline; wx, wz: where each lies to a shore that wanders). An island of a sort of its own says more (home_start.py)."""
        return m

    def _at(s, F, x, z): return bil(F, (np.asarray(x, float) - s.x0) / s.step, (np.asarray(z, float) - s.z0) / s.step)

    def y(s, x, z):
        """How high the ground is there now."""
        return float(s._at(s.H, np.array([x]), np.array([z]))[0])

    def _own(s):
        s.n += 1
        return s.sd * 7 + 40 + s.n * 13

    def _win(s, x, z, r):
        n = int(r / s.step) + 2
        i, j = int((x - s.x0) / s.step), int((z - s.z0) / s.step)
        return slice(max(0, j - n), max(0, j + n + 1)), slice(max(0, i - n), max(0, i + n + 1))

    def _lay(s, k, y):
        """The ground brought to the height y where k is 1; settled ground stays."""
        s.H = s.H + (y - s.H) * k * (1 - s.kept)
        return s

    def _add(s, up):
        s.H = s.H + up * (1 - s.kept)
        return s

    def hill(s, x, z, high, r, top=0., rough=.15):
        """A hill so high over the ground round it, r metres from its middle to its foot, flat for `top` metres on its top."""
        n = s._own()
        d = np.hypot(s.x - x + fbm(s.x, s.z, r * .5, n) * r * .16, s.z - z + fbm(s.x, s.z, r * .5, n + 5) * r * .16)
        k = ss(r, top, d) if top else np.maximum(0, np.exp(-(d / (r * .5)) ** 2) - np.exp(-4) * ss(r * .8, r * 1.1, d) * (d < r * 1.6) - 1. * (d >= r * 1.6))
        return s._add(high * k * (1 + rough * fbm(s.x, s.z, r * .3, n + 9) * ss(1, .6, k) * ss(0, .3, k)) * ss(0, 14, s.C))

    def ridge(s, points, wide, rock=0., ledge=6.):
        """A back of land along points (x, z, height over the ground), `wide` metres to each side. rock, 0 to 1: how much of it is walls with ledges between, a ledge for each so many metres of height."""
        n = s._own()
        x, z = s.x + fbm(s.x, s.z, wide * .7, n) * wide * .22, s.z + fbm(s.x, s.z, wide * .7, n + 3) * wide * .22
        M = np.zeros(x.shape)
        for px, pz, ph in along(np.array(points, float), max(2., wide / 12)):
            a = s._win(px, pz, wide * 1.7)
            d = np.hypot(x[a] - px, z[a] - pz) / wide
            M[a] = np.maximum(M[a], ph * (np.exp(-(d * 1.7) ** 2) * .75 + .25 * np.maximum(0, 1 - d)))
        if rock > 0:
            M *= 1 + rock * .30 * fbm(s.x, s.z, wide * .45, n + 6) * ss(4, 16, M)
            f0 = M / ledge + noise(s.x, s.z, 46, n + 8) * .8 + noise(s.x, s.z, 17, n + 9) * .25
            f = f0 - np.floor(f0)
            M += (np.floor(f0) + .30 * f + .70 * ss(.45, .9, f) - f0) * ledge * rock * ss(3, 9, M) * ss(-.35, .25, noise(s.x, s.z, 70, n + 10) + rock - .5)
        return s._add(M * ss(0, 14, s.C))

    def swell(s, high, size, where=None):
        """Rolling ground: so high up and down, its lumps `size` metres across."""
        k = ss(6, 34, s.C) * (1 if where is None else ss(-size * .3, size * .3, deep_in(s.x, s.z, where, size)))
        return s._add(fbm(s.x, s.z, size, s._own()) * high * k)

    def level(s, where, y=None, edge=8., keep=False):
        """Level ground: at the height y, or at what the ground is there on the whole; it runs out into the land round it over `edge` metres. keep: nothing after changes it."""
        d = deep_in(s.x, s.z, where, max(edge * 1.5, 12.))
        if y is None: y = float((s.H * (d > 0)).sum() / max(1, (d > 0).sum()))
        s._lay(ss(-edge, 0, d), y)
        if keep: s.kept = np.maximum(s.kept, (d > -.5) * 1.)
        return y

    def terrace(s, where, y=None, edge=1.4, face=None):
        """Level ground that ends at once: a step up from the ground below it, a cut into the slope above it. face: the stones its edge is faced with (buildings.FACES)."""
        y = s.level(where, y, edge)
        if face: s.terraces.append((where, y, face))
        return y

    def slope(s, a, b, wide, ya=None, yb=None, edge=3.):
        """An even slope from a to b (x, z), `wide` metres across: a ramp up to a terrace. Its heights are the ground's at its ends, or given."""
        a, b = np.array(a, float), np.array(b, float)
        ya, yb = s.y(*a) if ya is None else ya, s.y(*b) if yb is None else yb
        L = np.linalg.norm(b - a)
        e = (b - a) / L
        t = np.clip(((s.x - a[0]) * e[0] + (s.z - a[1]) * e[1]) / L, 0, 1)
        d = np.hypot(s.x - a[0] - e[0] * t * L, s.z - a[1] - e[1] * t * L)
        return s._lay(ss(wide / 2 + edge, wide / 2, d), ya + (yb - ya) * t)

    def bluff(s, where, high, back=30.):
        """The shore as a wall of rock: within `where` the land stands so high straight over the sea, and falls off again inland over `back` metres."""
        n = s._own()
        k = ss(-10, 10, deep_in(s.x, s.z, where, 20.))
        c = s.C + noise(s.x, s.z, 14, n) * 2.5
        up = high * (1 + .18 * fbm(s.x, s.z, 40, n + 1)) * ss(.5, 4.5, c) * (1 - .8 * ss(8, 8 + back, c))
        s.H = np.where(s.C > 0, np.maximum(s.H, up * k * (1 - s.kept)), s.H)
        return s

    def dig(s, where, y, edge=4.):
        """The bottom of a harbour or a ditch: no higher than y there."""
        k = ss(-edge, 0, deep_in(s.x, s.z, where, edge * 2 + 4))
        s.H = np.where(k > 0, np.minimum(s.H, s.H + (y - s.H) * k * (1 - s.kept)), s.H)
        return s

    def lake(s, x, z, r, y=None, deep=2.6):
        """Still water, r metres from its middle to its shore more or less. y: how high it stands; else a little under the lowest of its shore. Gives that height."""
        n = s._own()
        d = np.hypot(s.x - x, s.z - z) + fbm(s.x, s.z, r * .9, n) * r * .22
        if y is None: y = float(np.percentile(s.H[(d > r * .92) & (d < r * 1.12)], 8)) - .15
        s._lay(ss(r * 1.9, r * 1.15, d), np.maximum(y + .22 + .10 * noise(s.x, s.z, 7, n + 1), np.minimum(s.H, y + .3 + np.maximum(0, d - r) * .16)))      # its shores: never under the water, and low
        s.H = np.where(d < r * 1.02, np.minimum(s.H, y + .22 - (deep + .22) * ss(r * 1.02, r * .45, d) - .12 * ss(r * 1.02, r * .9, d)), s.H)
        s.lakes.append(dict(x=x, z=z, r=r, y=y))
        s.busy |= d < r
        return y

    def river(s, points, wide=3., deep=.9):
        """Running water through points (x, z), from its spring to its mouth; it never runs uphill. A road does not cross it: a bridge does."""
        P = along(np.array(points, float), 2.)
        y = s._at(s.H, P[:, 0], P[:, 1])
        y = np.maximum(np.minimum.accumulate(np.convolve(np.pad(y, 4, mode='edge'), np.ones(9) / 9, 'valid') - .45), .02)
        D, K = near_line(s.x, s.z, P, wide * 3 + 14)
        on = D < wide * 3 + 13
        e = D + noise(s.x, s.z, 9, s._own()) * .5
        s._lay(on * 1., np.minimum(s.H, y[K] + .30 + np.maximum(0, e - wide) * .55))
        s.H = np.where(on & (e < wide * 1.7), np.minimum(s.H, np.maximum(y[K] + .30, .0) - (deep + .3) * ss(wide * 1.5, wide * .4, e)), s.H)
        s.rivers.append(dict(w=float(wide), pts=[[round(float(p[0]), 2), round(float(p[1]), 2), round(float(h), 2)] for p, h in zip(P[::4], y[::4])]))
        s.busy |= on & (D < wide * 1.5)
        return s

    # ---- roads

    def road(s, points, wide=3., kind='earth', steep=.17, edge=2.5, keep=True, worn=1., ya=None, yb=None):
        """A road laid through points (x, z): level across, never steeper than `steep` along (if its ends allow it), cut into a slope or banked up. kind: earth, gravel, cobble, flags, planks (boards laid across it). It is laid at once: houses set after it stand off it.
        ya, yb: how high it begins and ends, if not at the ground's own height (a gate, a bridge's end)."""
        P = along(np.array(points, float), .5)
        y = s._at(s.H, P[:, 0], P[:, 1])
        a, b = y[0] if ya is None else ya, y[-1] if yb is None else yb
        n = len(y)
        k = min(n // 4, 18)
        for _ in range(3): y = np.convolve(np.pad(y, k, mode='edge'), np.ones(2 * k + 1) / (2 * k + 1), 'valid') if k else y
        g = steep * .5                                                # half a metre of road rises no more than this
        t = np.arange(n) * g
        lo = np.minimum(np.minimum.accumulate(y - t) + t, (np.minimum.accumulate((y - t[::-1])[::-1]))[::-1] + t[::-1])
        hi = np.maximum(np.maximum.accumulate(y + t) - t, (np.maximum.accumulate((y + t[::-1])[::-1]))[::-1] - t[::-1])
        y = (lo + hi) / 2                                             # between the highest line under it and the lowest over it that are nowhere steeper
        y = np.clip(y, np.maximum(a - t, b - t[::-1]), np.minimum(a + t, b + t[::-1])) if abs(b - a) <= t[-1] else a + (b - a) * np.arange(n) / max(1, n - 1)
        D, K = near_line(s.x, s.z, P, wide / 2 + edge + 8)
        reach = edge + np.minimum(5.4, np.abs(s.H - y[K]) * 1.2)       # a high bank needs room
        s._lay(ss(wide / 2 + reach, wide / 2 + .3, D) * (D < wide / 2 + edge + 7.9), y[K])
        if keep: s.kept = np.maximum(s.kept, (D < wide / 2 + .4) * 1.)
        s.roads.append((P, wide, kind, worn))
        s.busy |= D < wide / 2 + (.5 if wide > 2 else .2)
        return s

    def path(s, points, wide=1.1): return s.road(points, wide, 'earth', steep=.6, edge=1.5, keep=False, worn=.85)

    def paint(s, kind, where, edge=2., strength=1.):
        """The ground of a place: earth, gravel, ash, moss, snow, heath, cobble, flags (flagstones), and grass, which takes away what was laid there before."""
        s.paints.append((kind, where, edge, strength))
        return s

    def snow(s, over, edge=6.):
        """Snow that never goes on all that lies higher than `over` metres."""
        s.paints.append(('snow', float(over), edge, 1.))
        return s

    # ---- what grows

    def wood(s, where, mix='mixed', thick=1.):
        """A wood of its own there, thicker than the wild land's (buildings.MIX)."""
        s.woods.append((where, mix, thick))
        return s

    def wild(s, mix='mixed', thick=.55, where=None):
        """All land that nothing else has taken: groves with open ground between, undergrowth, stones, flowers (buildings.MIX)."""
        s.wilds.append((mix, thick, where))
        return s

    def sow(s, names, many, where='tree', r=1.2, there=None):
        """So many of them on the whole island, however large it is: where such a thing likes it, in the words of buildings.MIX, or by a function of x and z (0 to 1); there: only within that place. They have their ground before the woods and the wild."""
        s.sown.append((names, many, where, r, there))
        return s

    def clear(s, where, all_=False):
        """No trees there; all_: nothing at all."""
        s.open_.append((where, all_))
        return s

    # ---- what stands there

    def put(s, n, x, z, turn=0., size=1., y=None, solid=None, place=None, lean=False, **more):
        """One thing by the name of its shape. solid: (r, high) of what stops a man, 0 for nothing; else as home water's have it. Who works at a loom or sits on a log finds his way there by himself (buildings.WORK)."""
        if n not in s.w.stock.shapes: raise SystemExit(f'there is no shape called {n}')
        if solid is not None and np.isscalar(solid): solid = (solid, 1.2)
        s.todo.append(('set', n, x, z, float(np.radians(turn)), size, y, solid, place, lean, more))
        b = s.w.stock.box(n)
        r = max(b[1] - b[0], b[3] - b[2]) * size / 2 + .3
        a = s._win(x, z, r)
        s.busy[a] |= np.hypot(s.x[a] - x, s.z[a] - z) < r
        return s

    def place(s, name, role, x, z, **o):
        """A village, a town, a quarter of a town, a farm: where people live round a fire of their own. More: Place."""
        p = Place(s, len(s.w.places), name, role, x, z, **o)
        s.w.places.append(p)
        return p

    def fence(s, points, gaps=(), closed=True, ruin=False):
        """A rail fence; gaps: (x, z, wide). He jumps it, beasts do not."""
        s.fences.append((points, gaps, closed, ruin))
        return s

    def field(s, x, z, wide, deep, kind='plough', turn=0., fence=False):
        """A tilled field (plough) or a meadow that is mown (hay); its rows run the way it is turned."""
        a = float(np.radians(turn))
        s.fields.append([x, z, wide, deep, kind] + ([a] if a else []))
        d = deep_in(s.x, s.z, Box(x, z, wide + .6, deep + .6, turn), 12.)
        s._lay(ss(-6, 0, d) * .8, blur(s.H, 7 / s.step))               # smooth ground: what rolls in it is taken out, its slope stays
        s.kept = np.maximum(s.kept, (d > -.5) * 1.)
        s.busy |= d > -.2
        if fence:
            c = [spun(u * (wide / 2 + 1.6), v * (deep / 2 + 1.6), a) for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
            g = spun(0, deep / 2 + 1.6, a)
            s.fence([(x + u, z + v) for u, v in c], [(x + g[0], z + g[1], 3.)])
        return s

    def wall(s, points, kind='stone', closed=False, gates=(), stairs=(), towers=(), place=None):
        """A wall that follows a line, with a walk on its top. kind: a row of buildings.WALLS. gates: (x, z, wide) or (x, z, wide, name). stairs: (x, z) where one goes up, on the inner side (within a closed one; else the right of the line as it runs).
        towers: (x, z) or (x, z, a row of buildings.BUILDINGS). The ground under it is not touched: lay a terrace or a road first where it is to be level."""
        K = buildings.WALLS[kind]
        s.todo.append(('wall', points, K, closed, gates, stairs, towers, place))
        s.busy |= near_line(s.x, s.z, run(points, closed, 1.), K['thick'] + 3)[0] < K['thick'] / 2 + 1.2
        return s

    def jetty(s, x, z, turn, long=14., boats=(), place=None, wide=2., ashore=None):
        """Boards on posts out into the water from (x, z) on the beach, the way it is turned. boats: ('small' or 'big', side -1 or 1, metres out). ashore: how high a quay stands there, if it is not the ground."""
        a = float(np.radians(turn))
        dx, dz = float(np.sin(a)), float(np.cos(a))
        ex, ez = x + dx * long, z + dz * long
        s.dig((ex + dx * 4, ez + dz * 4, 9.), -2.6, 6.)
        for b in boats: s.dig(Box(x + dx * b[2] + dz * b[1] * 3.2, z + dz * b[2] - dx * b[1] * 3.2, 3.4, 8., turn), -1.5, 3.)
        s.todo.append(('jetty', x, z, a, long, boats, wide, place, ashore))
        if place:
            place.jet = {'root': [round(x, 2), round(z, 2)], 'dir': [round(dx, 3), round(dz, 3)], 'n': 4, 'boats': []}
            place.pier = {'x': round(ex - dx * 2, 2), 'z': round(ez - dz * 2, 2), 'dx': round(dx, 4), 'dz': round(dz, 4)}
        s.busy |= deep_in(s.x, s.z, Box(x + dx * long / 2, z + dz * long / 2, wide + 2, long + 5, turn), 4.) > 0
        return s

    def bridge(s, a, b, wide=2.4, up=.5, y=None):
        """Boards from a to b (x, z) over water or a gap, a little higher in the middle; its ends lie at the ground's height there."""
        s.todo.append(('bridge', a, b, wide, up, y))
        s.busy |= deep_in(s.x, s.z, Line([a, b], wide + 1.5), 4.) > 0
        return s

    # ---------------------------------------------------------------- the making

    def _finish(s):
        """The land is as it will be: how far from the shore, the lakes' outlines."""
        s.H = np.where((np.abs(s.C) < 1) & (np.abs(s.H) < .02), np.where(s.C > 0, .03, -.03), s.H)
        land = s.H
        if s.w.about.get('region') == 'home':                           # the bed of a lake that lies low is deeper than the sea is high, and no sea for that
            for q in s.lakes: land = np.where((np.hypot(s.x - q['x'], s.z - q['z']) < q['r'] * 1.3) & (s.H < q['y'] + .05), 1., land)
        s.C = coast(land, s.step, MARGIN, 47) + noise(s.x, s.z, 9, s.sd + 95) * .5
        # further out than some twenty metres the bed goes down to where the coarse map of the water has it (_far): a shelf of three metres that ended there was a line drawn across the sea, forty metres off every shore
        s.H = np.where(s.C < -20, s.H + (np.minimum(s.H, np.interp(s.C, *zip(*SEA))) - s.H) * ss(-20, -40, s.C), s.H)
        s.water = []
        for q in s.lakes:
            rs = []
            for k in range(48):
                t = np.arange(.25, q['r'] * 1.9, .25)
                a = 2 * np.pi * k / 48
                h = s._at(s.H, q['x'] + np.cos(a) * t, q['z'] + np.sin(a) * t)
                out = np.nonzero(h > q['y'] + .02)[0]
                rs.append(float(t[out[0]] if len(out) else t[-1]) + .5)
            s.water.append({'k': 'lake', 'x': q['x'], 'z': q['z'], 'r': round(max(rs), 2), 'y': round(q['y'], 3), 'rs': [round(v, 2) for v in rs]})
        s.water += [{'k': 'river', **q} for q in s.rivers]
        s.gz, s.gx = np.gradient(blur(s.H, 1), s.step)
        s.up = 1 / np.sqrt(1 + s.gx ** 2 + s.gz ** 2)
        s.put_ = []

    def _foot(s, n, x, z, a, size):
        """The ground's height in a thing's middle, and how far it sinks so that no side of its foot is over the ground."""
        b = [v * size * (1. if s.w.by_rule else .8) for v in s.w.stock.box(n)[:4]]      # what the rules set down (yards.py): to its very corners
        if n.startswith(buildings.TREES): b = [-.6 * size, .6 * size, -.6 * size, .6 * size]      # its trunk, not its crown
        X, Z = np.array([b[0], b[1], b[0], b[1], 0, 0, b[0], b[1]]), np.array([b[2], b[2], b[3], b[3], b[2], b[3], 0, 0])
        u, v = spun(X, Z, a)
        y = s.y(x, z)
        return y, min(0., float(np.min(s._at(s.H, x + u, z + v)) - y))

    def _sheer(s, n, x, z, a, size, y, lies):
        """How far some side of its foot would stand out over the ground where that falls away. lies: along the slope (_lie)."""
        b = [v * size for v in s.w.stock.box(n)[:4]]
        if n.startswith(buildings.TREES): b = [-.6 * size, .6 * size, -.6 * size, .6 * size]
        u, v = spun(np.array([b[0], b[1], b[0], b[1], 0, 0, b[0], b[1]]), np.array([b[2], b[2], b[3], b[3], b[2], b[3], 0, 0]), a)
        j, k = int((z - s.z0) / s.step), int((x - s.x0) / s.step)
        return float(np.max(y + (s.gx[j, k] * u + s.gz[j, k] * v if lies else 0.) - s._at(s.H, x + u, z + v)))

    def _stand(s):
        for q in s.lots: s._house(*q)
        gone = {id(q) for q in s.ghosts}
        for q in s.todo:
            if id(q) in gone: s.w.thing(q[1], 0., 0., 0., ghost=True)
            else: getattr(s, '_' + q[0])(*q[1:])
        for q in s.fences: s._fence(*q)
        for where, y, face in s.terraces: s._face(where, y, buildings.FACES[face])
        for P, wide, kind, worn in s.roads:
            if kind == 'planks': s._boards(P, wide)
        s._grow()

    def by_rule(s, lay, clear=()):
        """Has lay() set out what it will (yards.py) as something that stands last, when all islands have their wild: it takes no number from the water's stream, so nothing outside it moves, however often its rules change.
        Where it stands, and in the shapes of clear, the wild sets nothing down."""
        todo, busy, s.todo = s.todo, s.busy.copy(), []
        out = lay()
        s.late += s.todo
        m = s.busy & ~busy
        for q in s.todo:
            if q[0] == 'panel': m |= near_line(s.x, s.z, np.array([q[2], q[3]]), 3.)[0] < .9
            elif q[0] == 'piece': m |= np.hypot(s.x - q[2], s.z - q[3]) < max(np.abs(s.w.stock.box(q[1])[:4])) + .3
        for w in clear: m |= deep_in(s.x, s.z, w, 6.) > 0
        s.settled = m if s.settled is None else s.settled | m
        s.todo, s.busy = todo, busy
        return out

    def _late(s):
        w = s.w
        was, w.rng, w.by_rule = w.rng, np.random.default_rng(s.sd + 77), 1
        for q in s.late: getattr(s, '_' + q[0])(*q[1:])
        w.rng, w.by_rule = was, 0

    def _apart(s, L, drew):
        """One place's yard, laid with numbers of its own; the island's others go on in theirs as if it had drawn so many (drew: how many, and the half of one that was left over), as it did when they were laid: so it can be laid anew and no other changes a tuft.
        drew None: laid out of the island's, and says what it drew."""
        w, g = s.w, s.w.rng
        b = g.bit_generator
        was = b.state
        if drew: w.rng = np.random.default_rng([s.sd, 78])
        for q in L: getattr(s, '_' + q[0])(*q[1:])
        w.rng = g
        if drew:
            b.state = was
            b.advance(drew[0])
            b.state = {**b.state, 'has_uint32': drew[1], 'uinteger': drew[2]}
            return
        end, n = b.state, 0
        b.state = was
        while b.state['state'] != end['state']: b.advance(1); n += 1
        b.state = end
        print('drew', (n, end['has_uint32'], end['uinteger']))

    def _set(s, n, x, z, a, size, y, solid, place, lean, more):
        w = s.w
        src = w.stock.kinds.get(n)
        if y is None:
            y, low = s._foot(n, x, z, a, size)
            off = float(np.median([o['off'] for o in src])) if src else 0.
            if off > 0 and 'box' in w.stock.shapes[n]: off = min(off, max(0., -w.stock.box(n)[4] * size))      # in home water most of them stood on something
            y += off + (0 if lean else low)
        if w.firm and n.startswith(buildings.TREES) and s._sheer(n, x, z, a, size, y, False) > .9:
            w.thing(n, x, y, z, a, size, isle=s, ghost=True)          # (as in _sow)
            return
        i = w.thing(n, x, y, z, a, size, solid, isle=s)
        if lean: s._lie(n, i, x, z, a)
        s.put_.append((n, x, z, size))
        l, p = float(s.i), {'p': place.i} if place else {}
        for what, key in (('use', 'v_things'), ('seats', 'v_seats')):
            u = w.stock.use.get((n, what))
            if not u: continue
            q = spun(u['dx'], u['dz'], a)
            w.v[key].append({**{k: v for k, v in u.items() if k not in ('dx', 'dz', 'da')}, 'x': round(x + q[0], 3), 'z': round(z + q[1], 3), 'a': round(a + u['da'], 3), 'l': l, **p, **more})
        if n == 'well': w.v['v_wells'].append({'x': x, 'z': z, 'l': l, **p})
        if n == 'kitchenPlot':
            w.v['v_plots'].append({'x': x, 'z': z, 'l': l, **p})
            s.plots.append([x, z, 4.2, 4.2])
        if n == 'butcherTable':
            w.v['tables'].append({'x': x, 'y': round(y + .05, 3), 'z': z, 'a': a})
            if place: place.table = {'x': x, 'z': z, 'y': round(y + .05, 3), 'a': round(a, 3)}
        if n == 'altar' and place: place.altar = {'x': x, 'z': z, 'y': round(y, 3)}
        if n == 'workbench': w.v['benches'].append({'x': x, 'y': round(y, 3), 'z': z, 'a': round(a, 3)})
        if n in ('campfire_base', 'hearth_base'):
            big = n == 'campfire_base'
            w.v['v_fires'].append({'id': f'{w.id[0]}{len(w.v["v_fires"])}', 'x': round(x, 3), 'y': round(y + .1, 3), 'z': round(z, 3), 'k': size, 'size': size if big else .62, 'big': big, 'l': l, 'high': .1 if big else .34, **p})
        if n in ('cairn_1', 'cairn_2', 'varde'): w.v['marks'].append({'k': 'varde' if n == 'varde' else 'cairn', 'x': x, 'z': z, 'l': l, 'v': 0.})

    # ---- houses

    def _house(s, B, x, z, y, a, place, o):
        """A house out of home water (every piece of it) or a row of buildings.BUILDINGS, about its middle (x, z), the ground under it at y."""
        w, l = s.w, float(s.i)
        P = {'p': place.i} if place else {}
        T = {'a': a} if a else {}
        def at(u, v):
            q = spun(u, v, a)
            return round(float(x + q[0]), 4), round(float(z + q[1]), 4)
        def box(r):
            m = at((r['x0'] + r['x1']) / 2, (r['z0'] + r['z1']) / 2)
            hw, hd = (r['x1'] - r['x0']) / 2, (r['z1'] - r['z0']) / 2
            return {'x0': m[0] - hw, 'x1': m[0] + hw, 'z0': m[1] - hd, 'z1': m[1] + hd}
        up = lambda d: {k: (round(v + y, 4) if k in ('y', 'top', 'to') else v) for k, v in d.items()}
        def moved(d, turned=True):
            m = at(d['x'], d['z'])
            return {**up(d), 'x': m[0], 'z': m[1], **({'a': round(d.get('a', 0.) + a, 4)} if turned else {})}
        num = []
        for t in B['things']:
            b = np.array(t[1:10], float).reshape(3, 3)
            u, v = spun(b[:, 0], b[:, 2], a)
            q = at(t[10], t[12])
            i = w.row(t[0], np.stack([u, b[:, 1], v], 1).ravel(), (q[0], y + t[11], q[1]), t[13:16])
            w.rows[t[0]][i][15] = t[16]
            num.append((t[0], i))
        for q in B['solids']:
            m = at(q[0], q[1])
            w.solids.append([m[0], m[1], q[2], round(q[3] + y, 3), q[4] if q[4] < -90 else round(q[4] + y, 3)] + ([num[q[5]][0], float(num[q[5]][1])] if q[5] >= 0 else []))
        for q in B['walls']: w.walls.append([*at(q[0], q[1]), *at(q[2], q[3]), q[4], round(q[5] + y, 3), round(q[6] + y, 3), q[7]])
        lot = {'id': B['id'], 'x': x, 'z': z, 'w': B['w'], 'd': B['d'], 'y': round(y, 3), 'm': B['m'], 'big': B['big'], 'what': o.get('what', B['what']), 'ruin': 0., 'v': 0., 'win': [list(at(*q)) for q in B['win']], **T, **P}
        for k in ('name', 'open'):
            if k in o: lot[k] = o[k]
        if B.get('floor'): lot['floor'] = True
        first = None
        for d in B.get('doors') or [{**B['door'], 'leaf': B['leaf'], 'a': 0.}]:
            m = at(d['x'], d['z'])
            if first is None: first = {'x': m[0], 'y': round(y + d['y'], 3), 'z': m[1]}
            if d.get('leaf', -1) < 0: continue
            b = a + d.get('a', 0.)
            w.v['v_doors'].append({'x': m[0], 'z': m[1], 'y': round(y + d['y'], 3), 'l': l, 'lot': lot, 'q': [num[d['leaf']][0], float(num[d['leaf']][1])], **({'a': b} if b else {})})
        lot['door'] = first
        for r in B['rooms']:
            w.rooms.append({**box(r), 'l': l, 'y': round(y + r['y'], 3), **({'lot': lot} if B['id'] != 'lane' else {}), 'loft': {**box(r['loft']), 'y': round(y + r['loft']['y'], 3), **T} if r.get('loft') else None, 'ridge': round(y + r['ridge'], 3), 'eave': round(y + r['eave'], 3), 'along': r['along'], **T})
        for r in B['slabs']: w.slabs.append({**up(r), **box(r), **T, **({'a': a + r['a']} if r.get('a') else {})})
        for k, key in (('seats', 'v_seats'), ('beds', 'v_beds'), ('use', 'v_things')):
            for d in B[k]: w.v[key].append({**moved(d), 'l': l, **P})
        for k in ('lamps', 'shafts', 'smokes'):
            for d in B[k]: w.v[k].append({**moved(d, False), **({'l': l} if k == 'shafts' else {})})
        for k in ('panes', 'lit'):
            for d in B.get(k, []): w.v[k].append(moved(d))
        for d in B['fires']: w.v['v_fires'].append({'id': f'{w.id[0]}{len(w.v["v_fires"])}', **moved(d, False), 'l': l, **P})
        for k in ('benches', 'tables'):
            for d in B[k]: w.v[k].append(moved(d))
        for r in B['roofs']: w.roofs.append([*at(r[0], r[1]), r[2], r[3], r[4] + a])
        s._underpin(B, y, at)

    def _underpin(s, B, y, at):
        """Where the ground falls away under a house's own foot of stone, dry stone is laid beneath it down to the rock: its lower edge hung in the air over a slope."""
        w = s.w
        low = [w.stock.box(t[0])[4] for t in B['things'] if t[0].startswith('city_') and t[0] in w.stock.shapes and 'box' in w.stock.shapes[t[0]] and t[0].split('_')[1] not in ('plank',)]
        if not low or min(low) > -1.2 or min(low) < -2.2: return
        foot, hw, hd = y + min(low), B['w'] / 2 - .22, B['d'] / 2 - .22
        for p, q in (((-hw, -hd), (hw, -hd)), ((hw, -hd), (hw, hd)), ((hw, hd), (-hw, hd)), ((-hw, hd), (-hw, -hd))):
            p, q = np.array(at(*p)), np.array(at(*q))
            n = max(1, int(round(np.hypot(*(q - p)) / 1.9)))
            u = (q - p) / np.hypot(*(q - p))
            half = np.hypot(*(q - p)) / n / 2
            for i in range(n):
                m = p + (q - p) * (i + .5) / n
                g = min(s.y(*(m + u * half * k)) for k in (-1, -.5, 0, .5, 1))
                h = foot + .12
                while h > g + .05:
                    f = 1. if w.rng.random() < .5 else -1.
                    w.row(f'bStoneW_{w.rng.integers(1, 4)}', (u[0] * f * half * 1.04, 0, u[1] * f * half * 1.04, 0, 1.1, 0, -u[1] * 1.2 * f, 0, u[0] * 1.2 * f), (m[0], h - 1.05, m[1]), [.74 + .16 * w.rng.random()] * 3)
                    h -= 1.
                    w.under = getattr(w, 'under', 0) + 1

    # ---- fences, walls, jetties, bridges

    def _fence(s, points, gaps, closed, ruin):
        w = s.w
        P = run(points, closed, 1.95)
        for a, b in zip(P, P[1:]):
            m = (a + b) / 2
            if any(np.hypot(m[0] - g[0], m[1] - g[1]) < g[2] / 2 + .3 for g in gaps) or s._at(s.C, *m) < .5: continue
            if ruin and w.rng.random() < .35: continue
            ya, yb, e = s.y(*a), s.y(*b), b - a
            k = np.linalg.norm(e)
            u = e / k
            w.row(f'bFence_{w.rng.integers(1, 4)}', (u[0] * k / 2, (yb - ya) / 2, u[1] * k / 2, 0, 1, 0, -u[1], 0, u[0]), (m[0], (ya + yb) / 2, m[1]), (.95, .94, .92))
            w.walls.append([*np.round((*a, *b), 3), .08, round(max(ya, yb) + 1, 3), round(min(ya, yb) - 1, 3), 1.])
        s.info.setdefault('fences', []).append({'kind': 'rail', 'pts': np.round(P[:-1] if closed else P, 2).tolist(), 'gaps': [[g[0] - g[2] / 2, g[1], g[0] + g[2] / 2, g[1]] for g in gaps], 'ruin': float(ruin)})

    def _wall(s, points, K, closed, gates, stairs, towers, place):
        """In pieces of K.long; its top runs smoothly over the ground's ups and downs, and one walks on it."""
        w, T = s.w, K['thick'] / 2
        P = run(points, closed, K['long'])
        n = len(P) - 1
        E = np.diff(P, axis=0)
        L = np.hypot(*E.T)
        U = E / L[:, None]
        V = np.stack([U[:, 1], -U[:, 0]], 1)                           # out: the left of the way it runs
        t = np.linspace(0, 1, 5)[:, None, None]
        under = np.stack([s._at(s.H, *np.moveaxis(P[:-1] + E * t + V * o, -1, 0)) for o in (-T, 0, T)])     # the ground under each piece: three lines of five
        g, low = under.max((0, 1)), under.min((0, 1))
        top = np.array([max(g[(i - 1) % n if closed else max(0, i - 1)], g[i % n if closed else min(n - 1, i)]) for i in range(n + 1)]) + K['high']
        for _ in range(4):
            q = np.concatenate([top[-2:-1], top, top[1:2]]) if closed else np.pad(top, 1, mode='edge')
            top = np.maximum(np.convolve(q, (.25, .5, .25), 'valid'), top - .2)
        if closed: top[0] = top[-1] = max(top[0], top[-1])
        gap, doors = np.zeros(n, bool), []
        M = (P[:-1] + P[1:]) / 2
        for q in gates:                                                # a whole number of pieces is left out where a gate is
            i, c = int(np.argmin(np.hypot(M[:, 0] - q[0], M[:, 1] - q[1]))), max(1, int(round(q[2] / K['long'])))
            I = [(i - (c - 1) // 2 + j) % n for j in range(c)]
            gap[I] = True
            a, b = P[I[0]], P[I[-1] + 1]
            doors.append([round(float(v), 1) for v in (*a, *b)])
            e = b - a
            w.gates.append({'x': round(float(a[0] + b[0]) / 2, 2), 'z': round(float(a[1] + b[1]) / 2, 2), 'a': round(float(np.arctan2(e[1], -e[0])), 4), 'wide': round(float(np.hypot(*e)), 2), 'name': q[3] if len(q) > 3 else '', 'l': float(s.i), **({'p': place.i} if place else {})})
        rails = []
        for i in range(n):
            if gap[i] and not K.get('over'): continue
            a, b, u, v, mid = P[i], P[i + 1], U[i], V[i], M[i]
            ya, yb = float(top[i]), float(top[i + 1])
            y, k, foot = (ya + yb) / 2, L[i] / K['long'], float(low[i]) - .5
            tilt = (yb - ya) / L[i]
            def lay(names, al, high, out, size, tint, f=1.):
                p = mid + u * al * k + v * out
                w.row(w.any_of(names), (u[0] * size[0] * f * k, tilt * size[0] * f * k, u[1] * size[0] * f * k, 0, size[1], 0, v[0] * size[2] * -f, 0, v[1] * size[2] * -f), (p[0], y + high + tilt * al * k, p[1]), tint)
            for names, al, high, out, size, turn in (K['over'] if gap[i] else K['pieces']): lay(names, al, high, out, size, (1, 1, 1), -1. if turn else 1.)
            if K.get('course') and not gap[i]:                         # as many courses down as it takes to reach the ground
                names, size, step, outs = K['course']
                h = -K['sill']
                while y + h > low[i] - .3:
                    h -= step
                    for out in outs: lay(names, 0., h, out, size, [.86 + .14 * w.rng.random()] * 3, 1. if w.rng.random() < .5 else -1.)
            for o in (-1, 1):                                          # its two faces, and what keeps him from walking off its top
                q = [*np.round((*(a + v * o * T), *(b + v * o * T)), 3)]
                if not gap[i]: w.walls.append(q + [.1, round(min(ya, yb) - .12, 3), round(foot, 3), 0.])
                high = K.get('rail', (0, 0))[(o + 1) // 2]
                if high:
                    rails.append(q + [.1, round(max(ya, yb) + high, 3), round(min(ya, yb) - .3, 3), 0.])
                    if o < 0: rails[-1].append((mid - v * T, y))
            if K['thick'] > 1: w.slabs.append({'x0': mid[0] - T, 'x1': mid[0] + T, 'z0': mid[1] - L[i] / 2 - .05, 'z1': mid[1] + L[i] / 2 + .05, 'y': round(ya, 3), 'to': round(yb, 3), 'a': float(np.arctan2(u[0], u[1])), 'high': True, 'stone': True})
            if not gap[i]:                                             # its ends, at a gate or where it stops
                for j, p, h in (((i - 1) % n, a, ya), ((i + 1) % n, b, yb)):
                    if gap[j] or not closed and (p is a and i == 0 or p is b and i == n - 1): w.walls.append([*np.round((*(p - v * T), *(p + v * T)), 3), .1, round(h - .12, 3), round(foot, 3), 0.])
        for q in stairs:
            c = s._stairs(q, P, top, T)
            rails = [r for r in rails if len(r) < 9 or np.hypot(*(r[8][0] - c)) > K['long'] * .8]                # the edge is open where they come up
        w.walls += [r[:8] for r in rails]
        for q in towers:
            m = int(np.argmin(np.hypot(P[:, 0] - q[0], P[:, 1] - q[1])))
            j = min(m, n - 1)
            s._house(w.building(q[2] if len(q) > 2 else K['tower']), float(P[m][0]), float(P[m][1]), float(low[j]), float(np.arctan2(V[j][0], V[j][1])), place, {})
        s.info.setdefault('walls', []).append({'pts': np.round(P, 1).tolist(), 'thick': K['thick'], 'gaps': doors})

    def _stairs(s, q, P, top, T):
        """Steps of stone up the inner side of a wall, along it. Gives where on the inner edge they come up."""
        w = s.w
        i = int(np.argmin(np.hypot(P[:-1, 0] - q[0], P[:-1, 1] - q[1])))
        a, b = P[i], P[i + 1]
        u = (b - a) / np.linalg.norm(b - a)
        v = np.array([-u[1], u[0]])
        y1, side = float(top[i]), a + v * (T + .75)
        y0 = s.y(*side)
        for _ in range(4):
            long = max(1., (y1 - y0) / .72)
            y0 = s.y(*(side + u * long))
        n = max(2, int(round((y1 - y0) / .24)))
        for k in range(n):
            p = side + u * long * (1 - (k + .5) / n)
            h = y0 + (y1 - y0) * (k + 1) / n
            deep = max(1., h - y0 + .5)
            w.row(w.any_of(('bFound_1', 'bFound_2', 'bFound_3')), (u[0] * long / n * .52, 0, u[1] * long / n * .52, 0, deep, 0, v[0] * .75, 0, v[1] * .75), (p[0], h + .03 * deep, p[1]), (.92, .92, .9))
        m = side + u * long / 2
        w.slabs.append({'x0': m[0] - .75, 'x1': m[0] + .75, 'z0': m[1] - long / 2, 'z1': m[1] + long / 2 + .1, 'y': round(y0, 3), 'to': round(y1, 3), 'a': float(np.arctan2(-u[0], -u[1])), 'high': True, 'stone': True})
        o = side + v * .75
        for t0, t1 in ((0, .3), (.3, .6), (.6, .85)):                  # its outer side stops one who comes at it from there, up to where it is low enough to step on
            w.walls.append([*np.round((*(o + u * long * t0), *(o + u * long * t1)), 3), .06, round(y0 + (y1 - y0) * (1 - t1) - .1, 3), round(y0 - 1, 3), 0.])
        return a + v * T

    def _face(s, where, y, K):
        """The edge of a terrace faced with stones wherever the ground outside lies lower."""
        w = s.w
        if isinstance(where, Box):
            c = [np.array([where.x, where.z]) + np.array(spun(u * where.w / 2, v * where.d / 2, where.a)) for u, v in ((-1, 1), (1, 1), (1, -1), (-1, -1), (-1, 1))]      # its corners stay corners
            P = np.vstack([a + (b - a) * np.linspace(0, 1, max(1, int(round(np.linalg.norm(b - a) / K['long']))), endpoint=False)[:, None] for a, b in zip(c, c[1:])] + [c[:1]])
            if (P[:-1, 0] * P[1:, 1] - P[1:, 0] * P[:-1, 1]).sum() < 0: P = P[::-1]
        else: P = run(where if isinstance(where, list) else [(where[0] + np.cos(t) * where[2], where[1] + np.sin(t) * where[2]) for t in np.linspace(0, 2 * np.pi, 24, endpoint=False)], True, K['long'])
        road = lambda p: any(np.min(np.hypot(R[:, 0] - p[0], R[:, 1] - p[1])) < wide / 2 + .5 for R, wide, _, _ in s.roads)
        for a, b in zip(P, P[1:]):
            m, L = (a + b) / 2, float(np.linalg.norm(b - a))
            u = (b - a) / L
            v = np.array([u[1], -u[0]])                                 # out of the terrace
            below = min(s.y(*(m + v * d)) for d in (1.2, 2.2))
            yt = min(s.y(*(a - v)), s.y(*(b - v)))
            if yt - below < K['least'] or abs(yt - y) > .5 or road(m): continue
            h, k, g = yt + K['lip'], 0, K['size']
            while h > below - .35:
                q = m + v * (K['out'] + K['batter'] * k)
                h -= K['step']
                f = 1. if w.rng.random() < .5 else -1.
                w.row(w.any_of(K['shape']), (u[0] * g[0] * f * L / K['long'], 0, u[1] * g[0] * f * L / K['long'], 0, g[1], 0, -v[0] * g[2] * f, 0, -v[1] * g[2] * f), (q[0], h, q[1]), [.84 + .16 * w.rng.random()] * 3)
                k += 1
            if any(q[0] == 'jetty' and abs((m[0] - q[1]) * np.cos(q[3]) - (m[1] - q[2]) * np.sin(q[3])) < q[6] / 2 + .3 and -3 < (m[0] - q[1]) * np.sin(q[3]) + (m[1] - q[2]) * np.cos(q[3]) < 4 for q in s.todo): continue      # one comes ashore there
            w.walls.append([*np.round((*(a + v * K['out']), *(b + v * K['out'])), 3), .3, round(yt - .05, 3), round(below - 1, 3), 0.])

    def _boards(s, P, wide):
        """A street laid with boards across it, as in the old towns, a hand over the mud."""
        w = s.w
        Q = run(P[::4, :2], False, 2.)
        for a, b in zip(Q, Q[1:]):
            L = float(np.linalg.norm(b - a))
            u, m = (b - a) / L, (a + b) / 2
            v = np.array([u[1], -u[0]])
            ya, yb = s.y(*a) + .10, s.y(*b) + .10
            n = max(1, int(round(wide / 2.2)))
            for k in range(n):
                p = m + v * ((k + .5) / n - .5) * wide
                w.row(w.any_of(('bFloor_1', 'bFloor_2', 'bFloor_3')), (u[0] * L / 2, (yb - ya) / 2, u[1] * L / 2, 0, 1, 0, -v[0] * wide / n / 2, 0, -v[1] * wide / n / 2), (p[0], (ya + yb) / 2, p[1]), [.80 + .14 * w.rng.random()] * 3)
            w.slabs.append({'x0': m[0] - wide / 2, 'x1': m[0] + wide / 2, 'z0': m[1] - L / 2 - .02, 'z1': m[1] + L / 2 + .02, 'y': round(ya, 3), 'to': round(yb, 3), 'a': float(np.arctan2(u[0], u[1]))})

    def _jetty(s, x, z, a, long, boats, wide, place, ashore=None):
        w = s.w
        c, d = np.array([x, z]), np.array([np.sin(a), np.cos(a)])
        side = np.array([d[1], -d[0]])
        n = max(3, int(round((long + 2.5) / 2)))
        for i in range(n):
            p, f = c + d * (-1.5 + 2 * i), 1 if i % 2 else -1
            w.row('bPier_1', yaw_row(a, f * wide / 2, 1, f), (p[0], .78, p[1]), (.9, .88, .86))
        m, n_ = c + d * (-2.5 + n), n
        w.slabs.append({'x0': m[0] - wide / 2, 'x1': m[0] + wide / 2, 'z0': m[1] - n, 'z1': m[1] + n, 'y': .78, **({'a': a} if a else {})})
        for i in range(1, n - 1, 2):
            for o in (-1, 1):
                q = c + d * (.5 + 2 * (i - 1)) + side * o * (wide / 2 - .05)
                w.solids.append([round(float(q[0]), 3), round(float(q[1]), 3), .12, 1.38, -99.])
        up = s.y(*(c - d * .7)) if ashore is None else ashore
        if up > .95:                                                   # the shore stands higher than the boards: a slope of planks up to it
            L, m = 2.7, c + d * .55
            f = 'city_plank_2'                                         # worn grey boards like the jetty's own; bFloor_1 is new wood, and yellow
            b = w.stock.box(f)
            u, v = wide / (b[1] - b[0]), L / (b[3] - b[2])
            w.row(f, (side[0] * u, 0, side[1] * u, 0, 1, 0, -d[0] * v, (up - .78) / L * v, -d[1] * v), (m[0], (up + .78) / 2 - .06, m[1]), (.9, .88, .86))
            w.slabs.append({'x0': m[0] - wide / 2, 'x1': m[0] + wide / 2, 'z0': m[1] - L / 2, 'z1': m[1] + L / 2, 'y': round(up + .02, 3), 'to': .78, 'a': a})
        q = c + d * (2 * n_ - 2.5 + .10)                               # a net at its end, for who has fallen in: he swims against it and climbs
        w.row('bPierNet', yaw_row(a), (q[0], .78, q[1]), (.9, .88, .86))
        for i in range(5):
            r = .14 * (5 - i) + .06
            m = c + d * (2 * n_ - 2.5 + r / 2)
            w.slabs.append({'x0': round(float(m[0] - .8), 3), 'x1': round(float(m[0] + .8), 3), 'z0': round(float(m[1] - r / 2), 3), 'z1': round(float(m[1] + r / 2), 3), 'y': round(-1.02 + .36 * i, 3), 'high': 1., 'rung': 1., **({'a': a} if a else {})})
        for b in boats:
            q = c + d * b[2] + side * b[1] * (2.9 if b[0] == 'small' else 3.4)
            w.v['v_boats'].append({'x': round(float(q[0]), 2), 'z': round(float(q[1]), 2), 'yaw': round(a + .08, 3), 'big': b[0] == 'big', 'l': float(s.i)})
            if place: place.jet['boats'].append([round(float(q[0]), 2), round(float(q[1]), 2), 1.5, b[0]])

    def _bridge(s, a, b, wide, up, y):
        w = s.w
        a, b = np.array(a, float), np.array(b, float)
        ya, yb = (s.y(*a), s.y(*b)) if y is None else (y, y)
        L = float(np.linalg.norm(b - a))
        u = (b - a) / L
        yaw, n = float(np.arctan2(u[0], u[1])), max(2, int(round(L / 2)))
        k = L / n / 2
        h = lambda t: ya + (yb - ya) * t + up * 4 * t * (1 - t) + .06
        for i in range(n):
            t0, t1 = i / n, (i + 1) / n
            p, dy = a + (b - a) * (t0 + t1) / 2, h(t1) - h(t0)
            at = lambda q: (q[0], (h(t0) + h(t1)) / 2, q[1])
            w.row('bPier_1' if i % 2 and h((t0 + t1) / 2) - s.y(*p) > 1. else 'bFloor_1', (np.cos(yaw) * wide / 2, 0, -np.sin(yaw) * wide / 2, 0, 1, 0, u[0] * k, dy / 2, u[1] * k), at(p), (.9, .88, .86))
            w.slabs.append({'x0': p[0] - wide / 2, 'x1': p[0] + wide / 2, 'z0': p[1] - k - .02, 'z1': p[1] + k + .02, 'y': round(h(t0), 3), 'to': round(h(t1), 3), 'a': yaw})
            for o in (-1, 1):
                v = np.array([u[1], -u[0]]) * o * (wide / 2 - .1)
                w.row('bRail_1', (u[0] * k, dy / 2, u[1] * k, 0, 1, 0, -u[1], 0, u[0]), at(p + v), (.9, .88, .86))
                w.walls.append([*np.round((*(a + (b - a) * t0 + v), *(a + (b - a) * t1 + v)), 3), .06, round(max(h(t0), h(t1)) + 1, 3), round(min(h(t0), h(t1)) - .2, 3), 1.])

    # ---- what grows and lies about

    def _grow(s):
        if not (s.woods or s.wilds or s.sown): return
        w, x, z, H, C, n, up = s.w, s.x, s.z, s.H, s.C, s.sd, s.up
        S = Spread(w.rng, x, z)
        near_road = np.full(x.shape, 99.)
        for P, wide, kind, worn in s.roads: near_road = np.minimum(near_road, near_line(x, z, P[::2], 14)[0] - wide / 2)
        shut = s.busy.copy()
        for where, y, face in s.terraces: shut |= np.abs(deep_in(x, z, where, 8.)) < 3.5
        for q in s.water:
            if q['k'] == 'lake':
                a = np.mod(np.arctan2(z - q['z'], x - q['x']) / (2 * np.pi), 1) * 48
                shut |= np.hypot(x - q['x'], z - q['z']) < np.interp(a, np.arange(49), q['rs'] + q['rs'][:1]) + .3
        trees = np.ones(x.shape)
        for where, all_ in s.open_:
            d = deep_in(x, z, where, 8.)
            trees *= ss(3, -3, d)
            if all_: shut |= d > 0
        for f in s.sparse: trees *= f(x, z)
        for B, hx, hz, _, a, _, _ in s.lots:                           # nothing leans on a house, nothing stands before its door
            q = s._win(hx, hz, max(B['w'], B['d']) + 4)
            deg = np.degrees(a)
            shut[q] |= deep_in(x[q], z[q], Box(hx, hz, B['w'] + 2.2, B['d'] + 3, deg), 6.) > 0
            trees[q] *= deep_in(x[q], z[q], Box(hx, hz, B['w'] + 6, B['d'] + 8, deg), 6.) <= 0
        for k, where, edge, strength in s.paints:
            if k in ('cobble', 'flags'): shut |= deep_in(x, z, where, 6.) > 0
        K = wild.kept(s)
        if K is not None: return wild.sow(s, K, shut, trees)      # this water's wild is kept: it stands where it stood
        S.taken |= shut
        cold = np.zeros(x.shape)
        for k, where, edge, strength in s.paints:
            if k == 'snow': cold = np.maximum(cold, ss(where, where + edge, H) if np.isscalar(where) else ss(-edge, 0, deep_in(x, z, where, 12.)))
        flat, dry = ss(.80, .90, up), ss(4.5, 10, C) * (H > .5)
        g = noise(x, z, 44, n + 61) + .45 * noise(x, z, 17, n + 62)
        kind = noise(x, z, 60, n + 63) + .3 * noise(x, z, 20, n + 64)
        foot = np.clip((blur(H, 5) - H) / 2, 0, 1)
        jobs = [(buildings.MIX[mix], thick, ss(-7, 5, deep_in(x, z, where, 14.)), True) for where, mix, thick in s.woods] + [(buildings.MIX[mix], thick, np.ones(x.shape) if where is None else ss(-6, 6, deep_in(x, z, where, 12.)), False) for mix, thick, where in s.wilds]
        sown = {}
        for names, many, where, r, there in s.sown: sown.setdefault(id(there), (there, []))[1].append((names, where, r, many))
        jobs = [(rows, 0., np.ones(x.shape) if there is None else ss(-3, 2, deep_in(x, z, there, 8.)), there is not None) for there, rows in sown.values()] + jobs
        for rows, thick, there, wood in jobs:                          # what is sown by number, then the woods: they are what was asked for
            grove = np.maximum(ss(-.12, .28, g), .75) if wood else ss(-.12, .28, g)
            glade = ss(.2, -.12, g) * (1 - .7 * wood)
            t = dry * flat * trees
            like = {
                'tree': t * (.05 + grove), 'edge': t * (.08 + grove * .5 + glade * .4) * (1 - .8 * cold), 'needle': t * (.04 + grove) * (.2 + ss(-.2, .3, kind)), 'leaf': t * (.05 + grove) * (.2 + ss(.25, -.25, kind)) * (1 - .9 * cold),
                'open': dry * flat * (.2 + glade + ss(5, 2, near_road) * .4) * (1 - .8 * cold), 'heath': dry * ss(.72, .86, up) * (.25 + glade + .6 * ss(16, 6, C) * ss(0, .4, kind)),
                'stone': dry * ss(.6, .8, up) * (.14 + foot * 1.6 + ss(14, 6, C) * .5), 'big': dry * trees * ss(.6, .8, up) * (.10 + foot + ss(.86, .72, up)),
                'wall': ss(5, 9, C) * ss(.68, .55, up) * (near_road > 4), 'near': dry * ss(.7, .85, up) * (.12 + ss(8, 2.5, near_road) + foot), 'fern': dry * flat * (.04 + grove ** 1.4) * (1 - .9 * cold),
                'beach': (H > .03) * (H < .55) * ss(.8, .9, up) * (C < 9), 'reed': np.zeros(x.shape)}
            for q in s.water:
                if q['k'] == 'lake': like['reed'] = np.maximum(like['reed'], ss(4, 1, np.abs(np.hypot(x - q['x'], z - q['z']) - q['r'])) * flat)
            ha = lambda m: float(m.sum()) * s.step ** 2 / 1e4
            area = ha(there * (C > 6) * ~shut)
            for names, where, r, many in rows:
                if thick and names[0].startswith(w.spare): continue
                L = (like[where] if isinstance(where, str) else dry * flat * np.clip(where(x, z), 0, 1)) * there
                a = ha((L > .2) & ~shut) * (60 if where == 'beach' else 6) if where in ('beach', 'reed', 'wall') else area
                for _ in range(int(round(many * a * (thick if where in ('tree', 'edge', 'needle', 'leaf', 'fern') else min(1., .4 + thick * .6)))) if thick else int(many)):
                    at = S.place(L, r)
                    if at is None: break
                    s._sow(w.any_of(names), *at, where)

    def _sow(s, n, x, z, where):
        w = s.w
        a, size = float(w.rng.uniform(0, 2 * np.pi)), 1.
        src = w.stock.kinds.get(n)
        off = min(0., src[int(w.rng.integers(len(src)))]['off']) if src else 0.
        if n.startswith(('rock_', 'boulder', 'rockFormation', 'cairn')): size = float(w.rng.uniform(.8, 1.2))
        elif n.startswith(buildings.TREES): size = float(w.rng.uniform(.86, 1.14))
        y, low = s._foot(n, x, z, a, size)
        if where == 'wall':
            j, i = int((z - s.z0) / s.step), int((x - s.x0) / s.step)
            a, y0 = float(np.arctan2(-s.gx[j, i], -s.gz[j, i])), y
            size = float(w.rng.uniform(.8, 1.2))
            U, V = (np.array(q) * size for q in ((-1.9, 0, 1.9, -1.9, 0, 1.9, 0, -1.9, -1, 0, 1, 1.9), (0, 0, 0, 1.25, 1.25, 1.25, -1., .7, .7, .7, .7, .7)))
            u, v = spun(U, V, a)
            h = s._at(s.H, x + u, z + v) - y0
            if np.abs(h[:3]).max() > 1. or h[3:6].max() > -1.0 * size or h[6] < .5 or h[3:6].min() < -2.5 * size or h[7:].min() < -1.7 * size: return      # only a wall as wide and as deep as the rock itself, and no steeper
            y -= .47
        elif n.startswith(('rock', 'boulder', 'cairn')): y += off + low
        else: y += off + max(-.25, low * .6)
        if s.settled is not None and s.settled[int(round((z - s.z0) / s.step)), int(round((x - s.x0) / s.step))]:
            w.thing(n, x, y, z, a, size, isle=s, ghost=True)
            return
        lies = n.startswith(('fallenTree', 'driftwood', 'kelpHeap', 'branch', 'looseStone', 'flint', 'mushrooms'))
        if w.firm and where != 'wall' and not n.startswith(('rock', 'boulder', 'cairn')) and s._sheer(n, x, z, a, size, y, lies) > (.9 if n.startswith(buildings.TREES) else .25):          # a pine with half its root over the edge of a bluff, a felled tree out over a terrace: anybody sees it (a tree's foot bends a metre after the ground)
            w.thing(n, x, y, z, a, size, isle=s, ghost=True)
            return
        k = w.thing(n, x, y, z, a, size, isle=s)
        if lies: s._lie(n, k, x, z, a)
        s.put_.append((n, x, z, size))

    def _lie(s, n, i, x, z, a):
        """Along the slope it lies on."""
        r = s.w.rows[n][i]
        j, k = int((z - s.z0) / s.step), int((x - s.x0) / s.step)
        up = np.array([-s.gx[j, k], 1., -s.gz[j, k]])
        up /= np.linalg.norm(up)
        L = np.linalg.norm(r[:9].reshape(3, 3), axis=1)
        f = np.array([np.sin(a), 0, np.cos(a)])
        f = f - up * (f @ up)
        f /= np.linalg.norm(f)
        r[:9] = (np.array([np.cross(up, f), up, f]) * L[:, None]).ravel()

    # ---- the paint

    def _bits(s, x, z, r, bit):
        i, j, n = int((x - s.x0) / bit), int((z - s.z0) / bit), int(r / bit) + 1
        return slice(max(0, j - n), max(1, j + n + 1)), slice(max(0, i - n), max(1, i + n + 1))

    def _paint(s):
        wide, deep, n = s.x1 - s.x0, s.z1 - s.z0, s.sd
        k = 4 / 3 / s.step
        s.pw, s.ph, s.aw, s.ah = int(round(wide * k)), int(round(deep * k)), int(wide / s.step), int(deep / s.step)
        g = lambda w_, h_: np.meshgrid(s.x0 + (np.arange(w_) + .5) * wide / w_, s.z0 + (np.arange(h_) + .5) * deep / h_)
        x, z = g(s.pw, s.ph)
        C, H, bit = s._at(s.C, x, z), s._at(s.H, x, z), wide / s.pw
        S = np.zeros((2, 4, s.ph, s.pw))
        S[0, 3] = np.clip(.24 + .4 * noise(x, z, 44, n + 61) + .35 * noise(x, z, 13, n + 65), 0, 1) * ss(5, 12, C)
        for where, mix, thick in s.woods: S[0, 3] = np.maximum(S[0, 3], .75 * ss(-6, 8, deep_in(x, z, where, 14.)))
        e = noise(x, z, 2.7, n + 66) * .4 + noise(x, z, 8, n + 67) * .35
        def lay(kind, v, at=(slice(None), slice(None))):
            S[(slice(None), slice(None)) + at] *= 1 - v
            if kind != 'grass': S[KIND[kind] + at] += v
        for kind, where, edge, strength in s.paints:
            if np.isscalar(where): v = ss(where - edge / 2, where + edge / 2, H + e * edge * .6 + 5 * noise(x, z, 30, n + 68)) * ss(.55, .70, s._at(s.up, x, z))
            else: v = ss(-edge / 2, edge / 2, deep_in(x, z, where, 10.) + e * min(1.5, edge))
            lay(kind, v * strength)
        for B, hx, hz, _, a, place, o in s.lots:                        # before the doors, and round the walls, people have walked
            if o.get('still'): continue                                 # but for what has stood by itself all winter
            q = s._bits(hx, hz, max(B['w'], B['d']) + 8, bit)
            X, Z, u = x[q], z[q], np.zeros(x[q].shape)
            for d in B.get('doors') or [B['door']]:
                m = spun(d['x'], d['z'] + 1.3, a)
                u = np.maximum(u, ss(3.0, 1.2, np.hypot(X - hx - m[0], Z - hz - m[1]) + e[q] * 1.4))
            if place: u = np.maximum(u, .75 * place.trod * ss(-1.2, .3, deep_in(X, Z, Box(hx, hz, B['w'], B['d'], np.degrees(a)), 4.) + e[q] * .8))
            for stone in ('cobble', 'flags'): u = u * (1 - S[KIND[stone] + q])
            lay('earth', u * .86, q)
        for P, wd, kind, worn in s.roads:
            hard = kind in ('cobble', 'flags')
            if kind == 'planks': kind = 'earth'
            soft = .22 if hard else .45
            v = 1 - ss(wd / 2 - soft, wd / 2 + soft, near_line(x, z, P, wd / 2 + 3)[0] + e * (.35 if hard else 1.))
            lay(kind, v * (ss(-3, 1, C) if hard else ss(1, 5, C) * .86 * worn))
        for q in s.todo:
            if q[0] == 'set' and q[1] == 'campfire_base':
                b = s._bits(q[2], q[3], 6, bit)
                lay('earth', .9 * ss(3.6, 1.2, np.hypot(x[b] - q[2], z[b] - q[3]) + e[b] * 1.5) * (1 - S[KIND['cobble'] + b]), b)
        s.S = [np.clip(np.round(np.moveaxis(o, 0, -1) * 255), 0, 255).astype(np.uint8) for o in S]
        x, z = g(s.aw, s.ah)
        N = np.zeros(x.shape + (3,))
        for q in s.put_: mark(N, x, z, *q)
        if getattr(s, 'mown', None): import yards; yards.mown(N, x, z, s.mown)                   # cropped in the yards, tall along their fences
        N[..., 0] = np.maximum(N[..., 0], 255 * np.clip(s._at(sky_shut(blur(s.H, 2), s.step, (4, 10, 24, 48)), x, z) - .05, 0, .5))
        for B, hx, hz, _, a, _, _ in s.lots:                            # no grass up through a floor
            q = s._bits(hx, hz, max(B['w'], B['d']) + 3, s.step)
            N[q + (1,)] = np.maximum(N[q + (1,)], 255. * (deep_in(x[q], z[q], Box(hx, hz, B['w'] + .5, B['d'] + .5, np.degrees(a)), 3.) > 0))
        s.A = np.full((s.ah, s.aw, 4), 255, np.uint8)
        s.A[..., :3] = np.clip(np.round(N), 0, 255)

    def _write(s):
        t, i = s.w.id, s.i
        write(f'{t}/land{i}_h.bin', np.stack([np.round(s.H, 3), np.round(s.C, 2)], -1).astype(np.float32).tobytes())
        write(f'{t}/land{i}_s.bin', s.S[0].tobytes())
        write(f'{t}/land{i}_a.bin', s.A.tobytes())
        more = bool(s.S[1].any())                                      # the second picture only where there is something on it
        if more: write(f'{t}/land{i}_t.bin', s.S[1].tobytes())
        elif os.path.exists(os.path.join(TO, t, f'land{i}_t.bin.gz')): os.remove(os.path.join(TO, t, f'land{i}_t.bin.gz'))
        q = {'id': i, 'x0': s.x0, 'z0': s.z0, 'W': s.W, 'H': s.D, 'step': s.step, 'pw': s.pw, 'ph': s.ph, 'aw': s.aw, 'ah': s.ah, 'NB': [s.x0, s.z0, s.x1 - s.x0, s.z1 - s.z0], 'NS': [s.step, s.W, s.D], 'more': more}
        d = {'id': i, 'name': s.name, 'role': s.role, 'cx': s.cx, 'cz': s.cz, 'r': s.r, 'x0': s.x0, 'z0': s.z0, 'x1': s.x1, 'z1': s.z1, 'step': s.step, 'ramps': [], 'water': s.water, 'fences': [], 'walls': [], 'fields': s.fields, 'plots': s.plots,
             'vill': [p.data() for p in s.w.places if p.isle is s], **s.info, **({'key': s.key} if s.key else {})}
        sq = [[i, k, j, round(float(s.H[j:j + 65, k:k + 65].min()), 1), round(float(s.H[j:j + 65, k:k + 65].max()), 1)] for j in range(0, s.D - 1, 64) for k in range(0, s.W - 1, 64)]
        return q, d, sq

    def show(s, path):
        """The island from above, a dot for each metre, for the maker's own eyes."""
        c = lambda q: [(q[1] + spun(u, v, q[4])[0], q[2] + spun(u, v, q[4])[1]) for u, v in ((-q[0]['w'] / 2, -q[0]['d'] / 2), (q[0]['w'] / 2, -q[0]['d'] / 2), (q[0]['w'] / 2, q[0]['d'] / 2), (-q[0]['w'] / 2, q[0]['d'] / 2), (-q[0]['w'] / 2, -q[0]['d'] / 2))]
        marks = [('', P, (150, 90, 40)) for P, *_ in s.roads] + [('', c(q), (120, 20, 20)) for q in s.lots] + [('', q['pts'], (60, 60, 60)) for q in s.info.get('walls', [])]
        marks += [(p.name, [(p.x, p.z)], (0, 0, 0)) for p in s.w.places if p.isle is s] + [('', [(q['x'], q['z'])], (30, 90, 200)) for q in s.lakes]
        look(s.H, s.step, path, s.x0, s.z0, lines=5, scale=s.step * min(1.5, 1800 / max(s.x1 - s.x0, s.z1 - s.z0)), marks=marks)


# ---------------------------------------------------------------- where people live

class Place:
    def __init__(s, isle, i, name, role, x, z, r=60., green=(5., 4.), trod=.6, pic=None, rank=None, people=True):
        """name: a key of game/text/waters.json, whose people then live here, or any name. role: big, village, hamlet, farm, town, city, post, ruin (whose song it has, how it is drawn on the map). r: how far it reaches.
        trod: how worn its ground is round the houses. people: whether those that waters.json gives it come by themselves."""
        s.isle, s.w, s.i, s.role, s.x, s.z, s.r = isle, isle.w, i, role, x, z, r
        s.key, s.name = named(name)
        s.green, s.trod, s.pic, s.rank, s.own = green, trod, pic, rank, people
        s.who, s.lots, s.known = [], [], set()
        s.reach = None                                                 # [[x, z], ...]: where its people's ways go beyond its houses; their net (folk.gd) takes those in too
        s.focus, s.jet, s.pier, s.table, s.altar, s.market, s.stock = (x, z), None, None, None, None, None, None      # market: [[x, z, turn in radians], ...], where people stand about by day (folk.gd); stock: its beasts, [[kind, x, z, how many, how far about], ...]; else what every village has (Ch1._livestock)

    def data(s):
        B = [(q[1], q[2], max(q[0]['w'], q[0]['d']) / 2 + 4) for q in s.lots] or [(s.x, s.z, s.r)]
        d = {'i': s.i, 'name': s.name, 'role': s.role, 'x': s.x, 'z': s.z, 'focus': list(s.focus), 'green': [*s.focus, *s.green], 'l': s.isle.i, 'jetty': s.jet,
             'box': [round(min(b[0] - b[2] for b in B), 1), round(min(b[1] - b[2] for b in B), 1), round(max(b[0] + b[2] for b in B), 1), round(max(b[1] + b[2] for b in B), 1)]}
        for k in ('key', 'pier', 'table', 'altar', 'pic', 'rank', 'market', 'stock', 'reach'):
            if getattr(s, k) is not None: d[k] = getattr(s, k)
        return d

    def house(s, kind, x, z, turn=0., y=None, edge=4., like=None, **o):
        """A house with its door to the way it is turned; its plot is levelled and trodden. kind: one of home water's (longhouse, house, store, byre, smithy, boathouse, lean), a row of buildings.BUILDINGS, or a building of a kit (cold_home, cold_lane_1 ...: assets/models/*_buildings.json).
        like: which of home water's many, by number. o: what (whose craft: smith, weaver, fisher, farmer, merchant), name (so that somebody can live there), open (whether its door stands open by day). Gives how high it stands."""
        B, l, a = s.w.building(kind, like, o.get('what')), s.isle, float(np.radians(turn))
        d = deep_in(l.x, l.z, Box(x, z, B['w'] + 1.6, B['d'] + 1.6, turn), edge + 6)
        if y is None: y = float(l.H[d > .8].mean())
        l._lay(ss(-edge, 0, d), y)
        l.kept = np.maximum(l.kept, (d > .2) * 1.)
        l.busy |= d > -.2
        q = (B, x, z, round(y, 3), a, s, o)
        l.lots.append(q)
        s.lots.append(q)
        return y

    def instead(s, old, new, x, z, turn=0., y=None, like=None, aside=(0., 0.), **o):
        """A house of the villages' own kit (new, without its homes_) where one of another kind (old) has stood, looking the same way: its door is where that one's was, to a hand's breadth. Gives the old one's row, for whoever reckons by it: the loot and the guards
        of a raid (south_raids.py), the ways worn to a door; the beds in it are the new house's. aside: so many metres to its right and forward of there, for one that is larger."""
        A = s.w.building(old, like, o.get('what'))
        B = s.w.building('homes_' + new, like)
        door = lambda b: (b.get('doors') or [b['door']])[0]
        u, v = door(A)['x'] - door(B)['x'] + aside[0], door(A)['z'] - door(B)['z'] + aside[1]
        m = spun(u, v, float(np.radians(turn)))
        y = s.house('homes_' + new, float(x + m[0]), float(z + m[1]), turn, y=y, like=B['n'], **o)
        return ({**A, 'beds': [{**b, 'x': b['x'] + u, 'z': b['z'] + v} for b in B['beds']], 'new': (B, u, v)}, x, z, round(y, 3), float(np.radians(turn)), s, o)

    def free(s, kind, x, z, turn=0., gap=1.2, like=None, steep=2.4, dry=1.0):
        """Whether there is room for such a house: clear of the others, of roads and water, the ground under it no more than `steep` metres from one end to the other."""
        B, l = s.w.building(kind, like), s.isle
        a = l._win(x, z, max(B['w'], B['d']) + gap + 2)
        X, Z = l.x[a], l.z[a]
        if min(X.shape) < 2: return False
        m = deep_in(X, Z, Box(x, z, B['w'], B['d'], turn), 4.) > .1
        if not m.any() or l.busy[a][m].any() or l.H[a][m].min() < dry or l.C[a][m].min() < 3 or np.ptp(l.H[a][m]) > steep: return False
        b = Box(x, z, B['w'] + gap * 2, B['d'] + gap * 2, turn)
        return not any(_meet(b, Box(q[1], q[2], q[0]['w'], q[0]['d'], np.degrees(q[4]))) for q in l.lots)

    def street(s, points, kinds, wide=4., ground='cobble', gap=1.4, back=.7, sides=(-1, 1), steep=2.4, lay=True, most=999, slope=.17, **o):
        """A street with houses along it, their doors to the street: kinds, one after the other, over and over, wherever there is room. A kind may be a pair (kind, {what, name, open}). lay: whether the road is laid too. Gives how many were built."""
        if lay: s.isle.road(points, wide, ground, steep=slope)
        P = along(np.array(points, float), .5)[:, :2]
        far = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(P, axis=0).T))])
        on = lambda t: np.array([np.interp(t, far, P[:, 0]), np.interp(t, far, P[:, 1])])
        n = built = 0
        for side in sides:
            t = 1.
            while t < far[-1] and built < most:
                k = kinds[n % len(kinds)]
                k, own = k if isinstance(k, tuple) else (k, {})
                B = s.w.building(k, None, own.get('what'))
                m = t + B['w'] / 2
                if m > far[-1] + 1: break
                u = on(m + 1.5) - on(m - 1.5)
                u /= max(1e-6, np.linalg.norm(u))
                v = np.array([-u[1], u[0]]) * side
                c = on(m) + v * (wide / 2 + back + B['d'] / 2)
                turn = float(np.degrees(np.arctan2(-v[0], -v[1])))
                if s.free(k, *c, turn, gap=.5, like=B['n'], steep=steep):
                    s.house(k, float(c[0]), float(c[1]), turn, y=s.isle.y(*(on(m) + v * wide * .4)) + .05, like=B['n'], **{**o, **own})
                    built, n, t = built + 1, n + 1, t + B['w'] + gap
                else: t += 1.
        return built

    def folk(s, name, calling=None, woman=False, home=None, look=None, **more):
        """Somebody who lives here: farmer, fisher, weaver, smith, merchant, elder, godi ... By a key of waters.json's people alone he is as it says there. home: the name of a house; look: {head, body, dye, cloak, apron, tall} as folk.gd's SET has it."""
        q = next((p for k in ('people', 'trolls', 'fellows') for p in NAMES[k] if p['id'] == name), None)
        if q and calling is None:
            s.known.add(name)
            name, calling, woman, more = q['name'], q.get('calling', ''), bool(q.get('woman')), {'id': q['id'], **more}
        for k, v in (('home', home), ('look', look)):
            if v: more[k] = v
        s.who.append([name, calling, woman] + ([more] if more else []))
        return s

    def _people(s):
        if s.key and s.own:
            for q in NAMES['people']:
                if q['at'] == s.key and not any(q['id'] in p.known for p in s.w.places): s.folk(q['id'])

    def put(s, n, x, z, turn=0., size=1., **o):
        s.isle.put(n, x, z, turn, size, place=s, **o)
        return s

    def hearth(s, x, z, size=1.25, seats=6, r=2.1):
        """The fire they sit round of an evening, with logs about it: the heart of the place."""
        s.focus = (x, z)
        s.put('campfire_base', x, z, size=size)
        for k in range(seats):
            a = 2 * np.pi * (k + .5) / seats
            s.put('logSeat', round(float(x + np.sin(a) * r), 2), round(float(z + np.cos(a) * r), 2), float(np.degrees(a)) + 180)
        s.isle.clear((x, z, r + 3), True)
        return s

    def road(s, *a, **o): s.isle.road(*a, **o); return s
    def field(s, *a, **o): s.isle.field(*a, **o); return s
    def fence(s, *a, **o): s.isle.fence(*a, **o); return s
    def jetty(s, x, z, turn, long=14., boats=(), **o): s.isle.jetty(x, z, turn, long, boats, place=s, **o); return s

    def sound(s, what, x, z, wide=18., y=None):
        """A sound of its own there, by day and night as it goes (docs/state/sound-names.md, Ears.SPOTS): market, harbour, street, inn, church, smithy ..., heard so many metres off."""
        s.w.v['spots'].append([what, x, s.isle.y(x, z) + 1.5 if y is None else y, z, wide])
        return s


def _meet(a, b):
    """Whether two boxes lie over each other."""
    A, B = (np.array([np.array([q.x, q.z]) + np.array(spun(u * q.w / 2, v * q.d / 2, q.a)) for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))]) for q in (a, b))
    for q in (a, b):
        for t in (q.a, q.a + np.pi / 2):
            n = np.array([np.cos(t), -np.sin(t)])
            p, r = A @ n, B @ n
            if p.max() < r.min() or r.max() < p.min(): return False
    return True


def _building(w, kind, like=None, what=None):
    """The house of that kind: made from its row in buildings.BUILDINGS, out of a kit, or out of home water, those of its craft in turn."""
    if kind in buildings.BUILDINGS:
        k = w.__dict__.setdefault('_made', {})
        if kind not in k: k[kind] = {**buildings.make(buildings.BUILDINGS[kind], w.stock), 'id': buildings.BUILDINGS[kind].get('id', kind), 'n': 0}
        return k[kind]
    if '_kits' not in w.__dict__: w._kits = buildings.kits()
    K = w._kits
    if kind in K:
        k = w.__dict__.setdefault('_made', {})
        if kind.startswith('homes_') and K[kind].get('id') in buildings.FILLED: return buildings.filled(w, kind, K[kind], like)
        if kind not in k: k[kind] = {**buildings.of_kit(kind, K[kind], w.stock), 'n': 0, 'row': K[kind]}
        return k[kind]
    L = [{**q, 'n': n} for n, q in enumerate(w.stock.houses) if q['id'] == kind]
    if not L: raise SystemExit(f'there is no house called {kind}: home water has {sorted({q["id"] for q in w.stock.houses})}, the table {sorted(buildings.BUILDINGS)}, the kits {sorted(K)}')
    if like is not None: return next((q for q in L if q['n'] == like), L[like % len(L)])
    own = [q for q in L if q['what'] == what] or L
    k = w.__dict__.setdefault('_turns', {})
    k[kind] = k.get(kind, -1) + 1
    return own[k[kind] % len(own)]


Water.building = _building

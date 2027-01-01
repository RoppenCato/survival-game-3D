"""The highest spot of every island, reckoned from the land as the game has it (docs/state/world.md, "The high places"):   python tools/world/heights.py home|south|north|all|home7
Run after world.sh and water.sh (they do it themselves). Writes heights.json beside the water's other files: where one looks out from, what marks it, the way up from where a boat lands, a faint path where the ground leads there by itself,
and what draws the eye from there (SIGHTS). Only reads the land. Numbers of the choice are at the top; what is laid at each place is in MARKS."""
import gzip, heapq, json, math, os, sys
import numpy as np

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
DATA = os.path.join(ROOT, 'game/data')
AT = {'home': (DATA, os.path.join(DATA, 'home')), 'south': (os.path.join(DATA, 'south'),) * 2, 'north': (os.path.join(DATA, 'north'),) * 2}

EYE = 2.3            # metres over the ground: his own eye is behind him and a little over his head
STEEP = .95          # steeper than this from metre to metre is no way up (the hero manages 1.25)
SHEER = 1.1          # and where a step of it is steeper than this he goes only if there is no other way, in the worlds made out of a number
ROOM = 2.6           # so far from anything solid the place itself lies
TREE = 5.5           # and from a trunk
FLAT = .42           # the ground there, over three metres
CROWN = {'pine': 1.9, 'oldPine': 4.2, 'oak': 4.8, 'elm': 5.2, 'birch': 2.0}
WAYS = 120           # directions looked in
OPEN = .012          # so low (a slope) all must lie for him to see the sea's edge there
FELL = 6             # so many trees near the place may have been felled for the sight: their stumps stand there; never an elm or an old pine
FAR = {'home': 1050., 'south': 1500., 'north': 1000.}      # metres one sees through the air of a clear day (looked at in pictures)


def rd(p):
    with gzip.open(p + '.gz') as f: return f.read()


class Isle:
    def __init__(s, w, i):
        q = w.info['lands'][i]
        s.w, s.i, s.q, s.home = w, i, q, w.home['lands'][i]
        a = np.frombuffer(rd(f'{w.a}/land{q["id"]}_h.bin'), np.float32).reshape(q['H'], q['W'], 2)
        k = max(1, round(1 / q['step']))      # a grid of one metre
        s.H, s.C = a[::k, ::k, 0].astype(float), a[::k, ::k, 1].astype(float)
        s.sheer = np.zeros(s.H.shape, bool)
        if w.made:                            # between the grid's points too: a crag may be gentle from metre to metre and a wall in between
            g = np.hypot(*np.gradient(a[..., 0], q['step']))
            g = np.maximum.reduce([np.roll(g, (i, j), (0, 1)) for i in range(k) for j in range(k)])
            s.sheer = g[::k, ::k] > SHEER
        s.x0, s.z0, s.d = q['x0'], q['z0'], q['step'] * k
        s.h, s.wd = s.H.shape
        s.X, s.Z = np.meshgrid(s.x0 + np.arange(s.wd) * s.d, s.z0 + np.arange(s.h) * s.d)
        S = np.frombuffer(rd(f'{w.a}/land{q["id"]}_s.bin'), np.uint8).reshape(q['ph'], q['pw'], 4)
        nb = q['NB']
        u = np.clip(((s.X - nb[0]) / nb[2] * q['pw']).astype(int), 0, q['pw'] - 1)
        v = np.clip(((s.Z - nb[1]) / nb[3] * q['ph']).astype(int), 0, q['ph'] - 1)
        s.worn = S[v, u, :2].max(-1) / 255.
        s.near = lambda x, z, m=0: s.x0 - m <= x <= s.x0 + (s.wd - 1) * s.d + m and s.z0 - m <= z <= s.z0 + (s.h - 1) * s.d + m
        s.solids = [t for t in w.home['solids'] if s.near(t[0], t[1]) and s.at(s.C, t[0], t[1]) > -3]
        s.names = [str(t[5]) + ' ' + str(int(t[6])) for t in s.solids if len(t) > 5 and str(t[5]).split('_')[0] in CROWN]
        s.trees = np.array([[t[0], t[1], t[3], next(c for k, c in CROWN.items() if str(t[5]).startswith(k + '_'))] for t in s.solids if len(t) > 5 and str(t[5]).split('_')[0] in CROWN]).reshape(-1, 4)
        s._walk()

    def ij(s, x, z): return int(round((z - s.z0) / s.d)), int(round((x - s.x0) / s.d))

    def at(s, F, x, z):
        i, j = s.ij(x, z)
        return F[min(max(i, 0), s.h - 1), min(max(j, 0), s.wd - 1)]

    def stamp(s, m, x, z, r, v=True):
        i, j = s.ij(x, z)
        n = int(math.ceil(r / s.d)) + 1
        a, b, c, e = max(0, i - n), min(s.h, i + n + 1), max(0, j - n), min(s.wd, j + n + 1)
        if a >= b or c >= e: return
        m[a:b, c:e] |= np.hypot(s.X[a:b, c:e] - x, s.Z[a:b, c:e] - z) < r

    def box(s, m, x0, z0, x1, z1, turn, grow):
        cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
        r = math.hypot(x1 - x0, z1 - z0) / 2 + grow
        i, j = s.ij(cx, cz)
        n = int(r / s.d) + 2
        a, b, c, e = max(0, i - n), min(s.h, i + n + 1), max(0, j - n), min(s.wd, j + n + 1)
        if a >= b or c >= e: return
        X, Z = s.X[a:b, c:e] - cx, s.Z[a:b, c:e] - cz
        co, si = math.cos(turn), math.sin(turn)
        m[a:b, c:e] |= (np.abs(X * co - Z * si) < (x1 - x0) / 2 + grow) & (np.abs(X * si + Z * co) < (z1 - z0) / 2 + grow)

    def _walk(s):
        """Where one can go, and from which shore a place is soonest reached: s.cost, s.back (from where)."""
        stop, s.taken = np.zeros(s.H.shape, bool), np.zeros(s.H.shape, bool)
        for t in s.solids:
            s.stamp(stop, t[0], t[1], t[2] + .45)
            s.stamp(s.taken, t[0], t[1], t[2] + (TREE if len(t) > 5 and str(t[5]).split('_')[0] in CROWN else ROOM))
        for l in s.w.home['walls']:
            n = max(1, int(math.hypot(l[2] - l[0], l[3] - l[1]) / .5))
            if not s.near(l[0], l[1]): continue
            for k in range(n + 1):
                x, z = l[0] + (l[2] - l[0]) * k / n, l[1] + (l[3] - l[1]) * k / n
                s.stamp(stop, x, z, l[4] / 2 + .45)
                s.stamp(s.taken, x, z, 5)
        for x0, z0, x1, z1, r, top in s.w.cliffs:
            for k in range(7):
                x, z = x0 + (x1 - x0) * k / 6, z0 + (z1 - z0) * k / 6
                if not s.near(x, z): continue
                m = np.zeros(stop.shape, bool)
                s.stamp(m, x, z, r + .45)
                stop |= m & (s.H < top - .1)                # from above he walks out on it
        for r in s.w.home['rooms']: s.box(s.taken, r['x0'], r['z0'], r['x1'], r['z1'], r.get('a', 0), 9)
        for r in s.w.home['roofs']:
            if s.near(r[0], r[1]): s.box(s.taken, r[0] - r[2] / 2, r[1] - r[3] / 2, r[0] + r[2] / 2, r[1] + r[3] / 2, r[4] if len(r) > 4 else 0, 9)
        for r in s.home['fields'] + s.home['plots']: s.box(s.taken, r[0] - r[2] / 2, r[1] - r[3] / 2, r[0] + r[2] / 2, r[1] + r[3] / 2, r[5] if len(r) > 5 else 0, 4)
        for q in s.home['water']:
            if q['k'] == 'lake':
                s.stamp(stop, q['x'], q['z'], q['r'] * 1.05)
                s.stamp(s.taken, q['x'], q['z'], q['r'] * 1.2 + 3)
        s.go = (s.C > -.5) & ~stop
        s.edge = np.zeros(s.H.shape, bool)      # by a wall or a drop: he may go there, but no way is laid so close
        for i, j in ((0, 1), (1, 0), (1, 1), (1, -1)):
            H, g = np.roll(s.H, (i, j), (0, 1)), np.roll(s.go, (i, j), (0, 1))
            bad = (np.abs(H - s.H) / math.hypot(i, j) > (.85 if s.w.made else 1.2)) | ~g | ~s.go
            s.edge |= bad | np.roll(bad, (-i, -j), (0, 1))
        s.cost, s.back = s.spread(zip(*np.where(s.go & (s.C > .5) & (s.C < 2.5) & (s.H < 1.3))))

    def spread(s, starts, most=1e8):
        cost, back = np.full(s.H.shape, 1e9), np.full(s.H.shape, -1)
        heap = []
        for i, j in starts:
            cost[i, j] = 0
            heap.append((0., int(i) * s.wd + int(j)))
        heapq.heapify(heap)
        H, wd, go = s.H, s.wd, s.go
        N = [(a, b, math.hypot(a, b)) for a in (-1, 0, 1) for b in (-1, 0, 1) if a or b]
        while heap:
            c, k = heapq.heappop(heap)
            i, j = divmod(k, wd)
            if c > cost[i, j] or c > most: continue
            for a, b, l in N:
                y, x = i + a, j + b
                if not (0 <= y < s.h and 0 <= x < wd) or not go[y, x]: continue
                if a and b and not (go[i, x] and go[y, j]): continue      # no slipping through where two walls meet
                g = abs(H[y, x] - H[i, j]) / (l * s.d)
                if g > STEEP: continue
                e = c + l * s.d * (1 + 7 * g * g) * (.75 if s.worn[y, x] > .5 else 1) * (9. if s.sheer[y, x] else 2.2 if s.edge[y, x] else 1)
                if e < cost[y, x] - 1e-6:
                    cost[y, x], back[y, x] = e, k
                    heapq.heappush(heap, (e, y * wd + x))
        return cost, back

    def way(s, x, z):
        """From the shore up to a place, a point every few metres."""
        i, j = s.ij(x, z)
        L = [i * s.wd + j]
        while s.back[divmod(L[-1], s.wd)] >= 0: L.append(int(s.back[divmod(L[-1], s.wd)]))
        return [(s.x0 + k % s.wd * s.d, s.z0 + k // s.wd * s.d) for k in reversed(L)]

    def free(s, a, b):
        l = np.hypot(b[0] - a[0], b[1] - a[1])
        n = max(1, int(l / (s.d / 2)))
        P = [(a[0] + (b[0] - a[0]) * k / n, a[1] + (b[1] - a[1]) * k / n) for k in range(n + 1)]
        Y = [s.over(*q) for q in P]
        return all(s.at(s.go, *q) for q in P[1:]) and not any(s.at(s.sheer, *q) for q in P[1:]) and all(abs(q - p) <= (STEEP + .1) * l / n for p, q in zip(Y, Y[1:]))

    def over(s, x, z):
        """The ground between the grid's points."""
        u, v = min(max((x - s.x0) / s.d, 0), s.wd - 1.001), min(max((z - s.z0) / s.d, 0), s.h - 1.001)
        i, j = int(v), int(u)
        u, v = u - j, v - i
        return (s.H[i, j] * (1 - u) + s.H[i, j + 1] * u) * (1 - v) + (s.H[i + 1, j] * (1 - u) + s.H[i + 1, j + 1] * u) * v

    def level(s, i, j):
        n = max(1, round(1.5 / s.d))
        if i < n or j < n or i >= s.h - n or j >= s.wd - n: return 9
        return max(abs(s.H[i + n, j] - s.H[i - n, j]), abs(s.H[i, j + n] - s.H[i, j - n])) / (2 * n * s.d)

    def round_(s, x, z, y, fell=0):
        """How high the land and the woods stand round a place, by direction: the slope from his eye up to what hides the rest. fell: so many trees near by may go, those that hide most."""
        a = np.arange(WAYS) * 2 * np.pi / WAYS
        d = np.arange(4, 900, 3.)
        X, Z = x + np.outer(np.sin(a), d), z + np.outer(np.cos(a), d)
        v, u = np.round((Z - s.z0) / s.d).astype(int), np.round((X - s.x0) / s.d).astype(int)
        ok = (v >= 0) & (u >= 0) & (v < s.h) & (u < s.wd)
        h = np.where(ok, s.H[np.clip(v, 0, s.h - 1), np.clip(u, 0, s.wd - 1)], -99)
        up = ((h - y) / d).max(1)
        hid = []
        if len(s.trees):
            T = s.trees
            dx, dz = T[:, 0] - x, T[:, 1] - z
            r = np.hypot(dx, dz)
            for k in np.where((r > 1) & (r < 400) & (T[:, 2] - 1 - y > OPEN * r))[0]:
                off = np.abs((a - math.atan2(dx[k], dz[k]) + np.pi) % (2 * np.pi) - np.pi)
                m = off < math.atan2(T[k, 3] * .6, r[k]) + np.pi / WAYS
                if (up[m] < OPEN).any(): hid.append((k, m, (T[k, 2] - 1 - y) / r[k], r[k]))
        gone = []
        while len(gone) < fell and hid:      # the one that opens most when it goes, again and again
            n = sum(m.astype(int) for _, m, _, _ in hid)
            c = [(int((m & (n == 1) & (up < OPEN)).sum()) + .3 * int((m & (n == 2)).sum()) if r < 34 and s.names[k].split('_')[0] not in ('oldPine', 'elm') else -1) for k, m, _, r in hid]
            k = int(np.argmax(c))
            if c[k] < 2: break
            gone.append(hid.pop(k)[0])
        for _, m, t, _ in hid: up[m] = np.maximum(up[m], t)
        return up, gone

    def sees(s, up, x, z, y, q):
        """Whether something so high, so far away, stands over what hides the rest, here and on the islands between."""
        dx, dz = q['x'] - x, q['z'] - z
        r = math.hypot(dx, dz)
        k = int(round((math.atan2(dx, dz) % (2 * np.pi)) / (2 * np.pi) * WAYS)) % WAYS
        t = (q['y'] - y) / r
        if r > FAR[s.w.name] or t < up[k] + .004: return False
        d = np.arange(20, r - 60, 12.)
        return bool((s.w.over(x + dx / r * d, z + dz / r * d) < y + t * d).all())

    def road(s, x, z):
        """The nearest trodden way, over ground one can walk: the points from it up to the place."""
        i, j = s.ij(x, z)
        cost, back = s.spread([(i, j)], 260)
        m = (cost < 1e8) & (s.worn > .55) & (cost > 9)
        if not m.any(): return []
        k = int(np.argmin(np.where(m, cost, 1e9)))
        L = [k]
        while back[divmod(L[-1], s.wd)] >= 0: L.append(int(back[divmod(L[-1], s.wd)]))
        return [(s.x0 + k % s.wd * s.d, s.z0 + k // s.wd * s.d) for k in L]


def soft(L, step, free=None):
    """A line of little steps as a man would have gone it, a point every so many metres. free: a function that says whether one can go straight from one point to another; round a house's corner the line keeps to its steps."""
    if len(L) < 3: return [[round(float(v), 1) for v in p] for p in L]
    P = np.array(L, float)
    Q = np.array([P[max(0, i - 4):i + 5].mean(0) for i in range(len(P))])
    Q[0], Q[-1] = P[0], P[-1]
    out, last = [Q[0]], 0
    for i in range(1, len(Q)):
        if free and not free(out[-1], Q[i]):      # back to the last step that could be gone to
            for k in range(i - 1, last, -1):
                if free(out[-1], P[k]): out.append(P[k]); last = k; break
            else: out.append(P[last + 1]); last += 1
        elif i == len(Q) - 1 or np.hypot(*(Q[i] - out[-1])) >= step: out.append(Q[i]); last = i
    if np.hypot(*(out[-1] - Q[-1])) > .1: out.append(Q[-1])
    return [[round(float(v), 1) for v in p] for p in out]


class Water:
    def __init__(s, name):
        s.name = name
        s.a, s.b = AT[name]
        s.info, s.home = json.loads(rd(s.a + '/info.json')), json.loads(rd(s.b + '/home.json'))
        q = s.info['far']
        F = np.frombuffer(rd(s.a + '/far.bin'), np.float32).reshape(q['h'], q['w'], 2)
        s.F, s.f = F[..., 0] + np.where(F[..., 1] > 6, np.minimum(8, F[..., 1] * .3), 0), q      # the woods on it too

        s.made = name[4:].isdigit()             # home water out of a number; the waters that stand keep the ways they have
        s.cliffs = s._cliffs() if s.made else []

    def _cliffs(s):
        """The cliffs' faces, which stop him from below as Things._cliffs has them: from, to, half as thick, how high up."""
        with open(os.path.join(DATA, 'home/shapes.json')) as f: size = json.load(f)
        R = np.frombuffer(rd(s.b + '/things.bin'), np.float32).reshape(-1, 16).astype(float)
        out = []
        for n in ('cliff_1', 'cliff_2', 'cliff_3'):
            (x0, _, _), (x1, _, up) = size[n]['box']
            first, k = s.home['things'].get(n, (0, 0))
            for r in R[int(first):int(first + k)]:
                a, b = (r[9:12] + r[:3] * x * .85 + r[6:9] * .1 for x in (x0, x1))
                out.append((a[0], a[2], b[0], b[2], .375 * float(np.linalg.norm(r[3:6])), r[10] + up * float(np.linalg.norm(r[3:6])) * .85))
        return out

    def over(s, x, z):
        q = s.f
        return s.F[np.clip(np.round((z - q['z0']) / q['s']).astype(int), 0, q['h'] - 1), np.clip(np.round((x - q['x0']) / q['s']).astype(int), 0, q['w'] - 1)]


# ---------------------------------------------------------------- what draws the eye

def sights(w):
    """What is seen from far off, and is there when he comes to it: the smoke of every place where people live (k smoke; much: how thick), a house nobody lights a fire in (ruin), a town's towers (town), a mountain,
    and what EXTRA says beside. y: how high over the sea its top stands; l: its island."""
    S = []
    for p in w.home['v_places']:
        if p['role'] == 'ruin' or p.get('key') in ('undergate', 'overgate', 'silverhall'): continue      # one smoke for a city's many roofs is its harbour's
        x, z = p['focus'][:2]
        g = float(w.over(np.array([x]), np.array([z]))[0])
        S.append({'k': 'smoke', 'x': round(x, 1), 'z': round(z, 1), 'y': round(g + 40), 'l': int(p['l']), 'much': MUCH.get(p['name'], 1.), 'n': p['name']})
    return S + EXTRA[w.name]


def of_number(w):
    """Home water out of a number (home.py): what marks each high place by the part its island plays, and the sights where this world has them."""
    V = w.home['v_places']
    with open(os.path.join(w.a, 'spots.json'), encoding='utf-8') as f: at = json.load(f)['at']
    ground = lambda x, z: float(w.over(np.array([x]), np.array([z]))[0])
    FAR[w.name], MUCH[V[3]['name']] = FAR['home'], 1.35
    top = next((m for m in w.home['marks'] if m['k'] == 'varde' and int(m['l']) == 1), None)      # the great cairn on the mountain
    PLACES[w.name] = P = [{k: v for k, v in q.items() if k != 'at'} for q in PLACES['home']] + [{'mark': k} for k in ('cairn', 'seat', 'stone') * 4]
    if top: P[1]['at'] = (top['x'], top['z'], 1)
    else: P[1] = {'mark': 'cairn'}
    S = [dict(EXTRA['home'][0])]
    if top: S.append({'k': 'mountain', 'x': round(top['x'], 1), 'z': round(top['z'], 1), 'y': round(ground(top['x'], top['z'])), 'l': 1})
    S.append({'k': 'ruin', 'x': round(V[4]['x']), 'z': round(V[4]['z']), 'y': round(ground(V[4]['x'], V[4]['z']) + 6), 'l': int(V[4]['l'])})
    for k, l in (('clamp', 5), ('camp', 6)):
        if k in at: S.append({'k': k, 'x': at[k][0], 'z': at[k][1], 'y': round(ground(*at[k]) + 26), 'l': l})
    # two small boats that fish where more than one island sees them, off the ways of nobody: 110 to 190 m from the nearest shore
    ring = np.concatenate([np.stack([np.sin(q), np.cos(q)], 1) * d for q in [np.arange(20) * .314] for d in (0, 35, 70, 105)])
    L, R = w.home['lands'], np.random.default_rng([int(''.join(c for c in w.name if c.isdigit())), 5])
    for k in range(2):
        best = (-9, 0, 0)
        for _ in range(900):
            l = L[int(R.integers(2, len(L)))]
            a, d = R.uniform(0, 6.28), l['r'] + R.uniform(110, 190)
            x, z = l['cx'] + math.sin(a) * d, l['cz'] + math.cos(a) * d
            D = sorted(math.hypot(x - q['cx'], z - q['cz']) - q['r'] for q in L)
            if (w.over(x + ring[:, 0], z + ring[:, 1]) > -1).any() or any(math.hypot(x - q['x'], z - q['z']) < 420 for q in S if q['k'] == 'boat'): continue
            v = -max(0, D[1] - 200) / 100 - max(0, D[2] - 300) / 200 + R.uniform(0, .5)
            if v > best[0]: best = v, x, z
        if best[0] > -9: S.append({'k': 'boat', 'x': round(best[1]), 'z': round(best[2]), 'y': 6, 'l': -1})
    EXTRA[w.name] = S


MUCH = {'Saltvik': 1.35, "Snaefrid's Hut": .7}
# boat: a small boat that fishes there (sights.gd), somewhere from more than one island. clamp, camp: a charcoal burner's clamp and a fishing camp, on two islands where nothing else is to be seen from the sea. fire: one that burns there already, before the wreck on Vrakey.
EXTRA = {
    'home': [{'k': 'smoke', 'x': -11.8, 'z': 22.6, 'y': 45, 'l': 0, 'much': .8, 'n': 'the steading'}, {'k': 'mountain', 'x': 509.5, 'z': -131.7, 'y': 139, 'l': 1}, {'k': 'ruin', 'x': 712, 'z': -572, 'y': 14, 'l': 3}, {'k': 'clamp', 'x': 1154, 'z': 331, 'y': 30, 'l': 5}, {'k': 'camp', 'x': 151, 'z': 797.5, 'y': 30, 'l': 6},
             {'k': 'boat', 'x': 430, 'z': 690, 'y': 6, 'l': -1}, {'k': 'boat', 'x': -130, 'z': -330, 'y': 6, 'l': -1}],
    'south': [{'k': 'town', 'x': 0, 'z': 40, 'y': 100, 'l': 0}, {'k': 'boat', 'x': -420, 'z': 520, 'y': 6, 'l': -1}],
    'north': [{'k': 'mountain', 'x': 85, 'z': -209, 'y': 200, 'l': 0}, {'k': 'boat', 'x': 100, 'z': 480, 'y': 6, 'l': -1}, {'k': 'fire', 'x': 476, 'z': 511, 'y': 34, 'l': 2, 'much': .7}],
}

# ---------------------------------------------------------------- the choice

def choose(s, S):
    mine = PLACES[s.w.name][s.i]
    ok = (s.cost < 1e8) & (s.C > 3) & ~s.taken
    if 'at' in mine: ok &= np.hypot(s.X - mine['at'][0], s.Z - mine['at'][1]) < mine['at'][2]
    for p in s.w.home['v_places']:
        if p['role'] != 'ruin': ok &= np.hypot(s.X - p['x'], s.Z - p['z']) > 38
    if not ok.any(): return None
    low, high = np.percentile(s.H[s.C > 0], 20), s.H[ok].max()
    I, J = np.where(ok & (s.H > low + (high - low) * .5))
    k = np.argsort(-s.H[I, J])
    I, J = I[k], J[k]
    if len(I) > 900: k = np.unique(np.concatenate([np.arange(300), np.linspace(0, len(I) - 1, 600).astype(int)])); I, J = I[k], J[k]
    best = []
    for flat in (FLAT, FLAT * 1.7, FLAT * 3):      # a small steep island has nowhere so level: then the most level there is
        for i, j in zip(I, J):
            if s.level(i, j) <= flat: best.append(s.judge(i, j, S, low, high))
        if best: break
    return sorted(best, key=lambda q: -q['score'])


def judge(s, i, j, S, low, high):
    x, z, y = float(s.X[i, j]), float(s.Z[i, j]), float(s.H[i, j]) + EYE
    up, gone = s.round_(x, z, y, PLACES[s.w.name][s.i].get('fell', FELL))
    see = [n for n, q in enumerate(S) if q['l'] != s.i and s.sees(up, x, z, y, q)]
    open_ = float((up < OPEN).mean())
    return {'score': 1.4 * (y - EYE - low) / max(2., high - low) + open_ + .2 * min(3, len(see)) - .02 * len(gone), 'x': x, 'z': z, 'h': y - EYE, 'open': open_, 'see': see, 'fell': [s.names[k] for k in gone]}


Isle.judge = judge

# What marks each: mark one of heights.gd's (varde: the great cairn stands there already). at: only within so many metres of a point; fell: so many trees; cairns: small ones up the way there, so many metres apart; start: the way up is reckoned from there and not from the shore (a town's gate is too narrow for a grid of one metre); along: and goes by that street of ways.json.
PLACES = {
    'home': [{'mark': 'seat'}, {'mark': 'varde', 'at': (509.5, -131.7, 1)}, {'mark': 'pole'}, {'mark': 'beacon'}, {'mark': 'cairn', 'at': (143, 312, 9)}, {'mark': 'seat'}, {'mark': 'cairn'}, {'mark': 'stone'}, {'mark': 'seat'}, {'mark': 'cairn'}, {'mark': 'watch'}],
    'south': [{'mark': 'bench', 'at': (56.2, 75.8, 1.6), 'start': (-14, 148), 'along': 'street long'}, {'mark': 'cairn'}, {'mark': 'beacon'}, {'mark': 'varde', 'at': (806, 474, 1)}, {'mark': 'beacon'}, {'mark': 'watch'}],
    'north': [{'mark': 'great', 'cairns': 26, 'from': (176, -88)}, {'mark': 'cairn'}, {'mark': 'pole'}, {'mark': 'seat'}],
}
PATH = (9, 175)      # a trodden way near by leads on up to the place, faintly, when it is so far (cells); where nobody lives nobody has trodden one


def one(s, S):
    """Everything there is to say of an island's high place."""
    mine = PLACES[s.w.name][s.i]
    if 'start' in mine: s.cost, s.back = s.spread([s.ij(*mine['start'])])
    b = ({'x': mine['at'][0], 'z': mine['at'][1]} if mine['mark'] == 'varde' else (choose(s, S) or [None])[0])
    if b is None: return None
    if mine['mark'] == 'varde':      # he stands beside it
        x, z = b['x'], b['z']
        c = [(x + 2.2 * math.sin(a), z + 2.2 * math.cos(a)) for a in np.arange(12) * math.pi / 6]
        x, z = min(c, key=lambda q: s.at(s.cost, *q))
        i, j = s.ij(x, z)
        see = s.judge(i, j, S, 0, 1)
        b.update({k: see[k] for k in ('h', 'open', 'see', 'fell')}, stand=[round(x, 1), round(z, 1)])
    x, z = b.get('stand', (b['x'], b['z']))
    o = {'l': s.i, 'x': round(b['x'], 1), 'z': round(b['z'], 1), 'mark': mine['mark'], 'see': b['see'], 'fell': [[n.split(' ')[0], int(n.split(' ')[1])] for n in b['fell']], 'open': round(b['open'], 2)}
    o['way'] = soft(s.way(x, z), 5, s.free)
    if 'along' in mine:
        with open(os.path.join(s.w.a, 'ways.json')) as f: P = next(q[1] for q in json.load(f) if q[0] == mine['along'])
        a, b = (min(range(len(P)), key=lambda i: math.hypot(P[i][0] - q[0], P[i][1] - q[1])) for q in (mine['start'], (x, z)))
        o['way'], o['town'] = [[round(float(v), 1) for v in q] for q in P[a:b + 1]] + [[round(x, 1), round(z, 1)]], True          # its way begins in a street
    if 'from' in mine:
        cost, back = s.spread([s.ij(*mine['from'])])
        L = [s.ij(x, z)]
        while back[L[-1]] >= 0: L.append(divmod(int(back[L[-1]]), s.wd))
        P = soft([(s.x0 + j * s.d, s.z0 + i * s.d) for i, j in reversed(L)], 2)
        o['cairns'], run = [], 0
        for a, c in zip(P, P[1:]):
            run += math.hypot(c[0] - a[0], c[1] - a[1])
            if run > mine['cairns'] and math.hypot(c[0] - x, c[1] - z) > 14:
                run = 0
                l = math.hypot(c[0] - a[0], c[1] - a[1])
                o['cairns'].append([round(c[0] + (c[1] - a[1]) / l * 1.9, 1), round(c[1] - (c[0] - a[0]) / l * 1.9, 1)])
        o['up'] = P[::3] + [P[-1]]
    elif mine['mark'] != 'varde':
        r = s.road(x, z)
        if PATH[0] <= len(r) <= PATH[1]: o['path'] = soft(r, 3)
    return o


if __name__ == '__main__':
    if sys.argv[1][:4] == 'home' and sys.argv[1][4:].isdigit(): AT[sys.argv[1]] = (os.path.join(DATA, sys.argv[1]),) * 2
    for name in (list(AT) if sys.argv[1] == 'all' else [n for n in AT if n == sys.argv[1]]):      # another water (the trial) has none
        w = Water(name)
        if name not in EXTRA: of_number(w)
        S, out = sights(w), []
        for i, l in enumerate(w.home['lands']):
            s = Isle(w, i)
            o = one(s, S)
            if o is None: print('!', name, i, l['name'], 'has no place'); continue
            out.append(o)
            print('%s %d %-12s %-6s at %.0f, %.0f, %.1f m of %.1f, open %.2f, way %d m, path %d, felled %d, sees %s' % (name, i, l['name'], o['mark'], o['x'], o['z'], s.at(s.H, o['x'], o['z']), s.H.max(), o['open'],
                  sum(math.hypot(a[0] - b[0], a[1] - b[1]) for a, b in zip(o['way'], o['way'][1:])), len(o.get('path', [])), len(o['fell']), ', '.join(S[n].get('n', S[n]['k']) for n in o['see'])))
        with open(os.path.join(w.a, 'heights.json'), 'w', encoding='utf-8', newline='\n') as f: json.dump({'high': out, 'sights': [{k: v for k, v in q.items() if k != 'n'} for q in S]}, f, separators=(',', ':'))

"""What holds for every island, after start.py and mountain.py (make.py calls it):
beds: a lake is deep enough to swim in;
ponds: a hollow that lies under the sea's height but has no way out to it is a pond, with still water, grass to its edge and mud under it (the sea's breakers ran in there before);
paths: bare earth in the wild only where somebody walks (Robin, 2026-12-28: "There should be purpose to paths"): scraps of it are taken away, and trails that end in nothing;
       those in LAID find their own way round trees and rocks to what they lead to;
stones: enough loose stones by the wreck, along the way and round the farm for the first tools, before he has a pickaxe (Robin, the same day)."""
import heapq
from base import *
import aslak

LEVEL = .15                              # how high a pond by the sea stands
YARD = (-32, 12, -2, 47)                 # the steading's own ground, trodden all over: x from, to, z from, to
# trails of the world as exported that led to nothing: the island, along what line, how wide it is wiped
WIPE = [(1, [(371, 65), (357, 55), (352, 43)], 8), (1, [(388, 151), (404, 157), (421, 171)], 7), (1, [(425, 110), (425, 140), (425, 174)], 7), (2, [(44, -468), (30, -482), (4, -496), (-14, -508), (-16, -492)], 13)]
# trodden from, to, how broad, what for
LAID = [(0, (-2, 34), (15, 50), .35, 'down to the bay where the boat lies'), (0, (6, 33), (42.6, -35), .3, 'to the pond, for water'), (0, (-30, 28.5), (-46, -43), .3, 'up on the knoll, to look out'),
        (1, (511, 118), (505, 134), .5, "from the village up to the mountain's path"), (1, (521, 18), (504, -9), .1, "to the cave's mouth")]


def spread(m, n=1):
    for _ in range(n):
        s = m.copy()
        s[1:] |= m[:-1]; s[:-1] |= m[1:]; s[:, 1:] |= m[:, :-1]; s[:, :-1] |= m[:, 1:]
        m = s
    return m


def reached(m, k):
    """All of m that hangs together with k."""
    k, n = k & m, -1
    while k.sum() != n:
        n = k.sum()
        for _ in range(12): k = spread(k) & m
    return k


def hollows(l):
    low = l.H < LEVEL + .03
    rim = np.zeros_like(low)
    rim[0] = rim[-1] = rim[:, 0] = rim[:, -1] = True
    left = low & ~reached(low, rim)
    while (left & (l.H < 0)).any():
        one = np.zeros_like(low)
        one[tuple(np.argwhere(left & (l.H < 0))[0])] = True
        one = reached(left, one)
        left &= ~one
        if one.sum() * l.step ** 2 > 3: yield one


def ponds(l, w, rng):
    """Gives how much of the island it changed (0 to 1), or None."""
    x, z = l.grid()
    land = w.home['lands'][l.i]
    W = np.zeros(l.H.shape)
    fresh = [q for q in land['water'] if q['k'] == 'lake']
    for m in hollows(l):
        X, Z = x[m], z[m]
        if any(np.hypot(X - q['x'], Z - q['z']).min() < q['r'] for q in land['water'] if q['k'] == 'lake') or any(
                min(np.hypot(X - p[0], Z - p[1]).min() for p in along([p[:2] for p in q['pts']], 2.)) < 3 for q in land['water'] if q['k'] == 'river'): continue     # it has its water already
        cx, cz = float(X.mean()), float(Z.mean())
        a = np.arctan2(Z - cz, X - cx)
        rs = []
        for k in range(48):
            on = np.abs((a - k * np.pi / 24 + np.pi) % (2 * np.pi) - np.pi) < .16
            rs.append(float(np.hypot(X - cx, Z - cz)[on].max()) if on.any() else 0.)
        rs = np.max([np.roll(rs, k) for k in (-1, 0, 1)], 0) + l.step * 1.5
        land['water'].append({'k': 'lake', 'x': round(cx, 2), 'z': round(cz, 2), 'r': round(float(rs.max()), 2), 'y': LEVEL, 'rs': [round(float(q), 2) for q in rs]})
        fresh.append(land['water'][-1])
        d = np.minimum(far_from(m, 30 / l.step) * l.step, 30)
        near = ss(26, 12, d)
        l.C = l.C + (np.maximum(l.C, coast(np.where(m, 1., l.H), l.step)) - l.C) * near
        W = np.maximum(W, near)
        print('a pond on island %d at %.0f, %.0f: %.0f m2' % (l.i, cx, cz, m.sum() * l.step ** 2))
        # rushes at its edge, and leaves on it
        edge = np.argwhere(spread(m, 1) & ~m | m & (l.H > LEVEL - .22))
        H = lambda p: float(l.at(l.H, *p))
        for n, many in (('reeds_1', 3), ('reeds_2', 3), ('reeds_3', 2)):
            heart = edge[rng.integers(len(edge))]
            for _ in range(many):
                p = edge[np.argsort(np.hypot(*(edge - heart).T) + rng.uniform(0, 6, len(edge)))[0]]
                p = float(x[0, p[1]] + rng.uniform(-.4, .4)), float(z[p[0], 0] + rng.uniform(-.4, .4))
                w.move(n, w.twin(n, 0, l.i), p[0], H(p), p[1], float(rng.uniform(0, 6)))
                heart = edge[rng.integers(len(edge))] if rng.random() < .3 else heart
        deep = np.argwhere(m & (l.H < LEVEL - .3))
        for n in ('lilyPads_1', 'lilyPads_2', 'lilyPads_1') if len(deep) else ():
            p = deep[rng.integers(len(deep))]
            w.move(n, w.twin(n, 0, l.i), float(x[0, p[1]]), LEVEL, float(z[p[0], 0]), float(rng.uniform(0, 6)))
    # mud under still water, not grass
    x, z = l.grid_s()
    h, e = l.at(l.H, x, z), noise(x, z, 1.7, 611) * .05
    for q in fresh:
        d = np.hypot(x - q['x'], z - q['z'])
        k = ss(q['y'] + .04, q['y'] - .05, h + e) * (d < q['r'] + 2)
        l.S[..., 0] = np.maximum(l.S[..., 0], np.round(240 * k))
        l.S[..., 1] = np.round(l.S[..., 1] * (1 - k))
    return W


DEEP, SHELF, SLOPE = 2.4, .5, .72        # a lake's bed: how deep in the middle, how broad the shallow edge, how steep it falls from there


def beds(l, w):
    """A lake is deep enough to swim in (Robin, 2026-12-28: "when going into a lake i dont seem to be swimming, i just walk in it"): shallow at its edge, and falling from there."""
    x, z = l.grid()
    for q in w.home['lands'][l.i]['water']:
        if q['k'] != 'lake': continue
        m = (np.hypot(x - q['x'], z - q['z']) < q['r'] * 1.2 + 1) & (l.H < q['y'] - .02)
        if not m.any(): continue
        d = np.minimum(far_from(~m, 8 / l.step), 8 / l.step) * l.step
        deep = np.minimum(np.maximum(0, d - SHELF) * SLOPE, DEEP) * (1 + .10 * noise(x, z, 3.1, 733))
        l.H = np.where(m, np.minimum(l.H, q['y'] - deep), l.H)
        # reeds stand in the shallows: those over the deep go out to the nearest of it
        near = np.argwhere(m & (q['y'] - l.H < .34) & (q['y'] - l.H > .06))
        for n in ('reeds_1', 'reeds_2', 'reeds_3') if len(near) else ():
            for i, r in enumerate(w.rows[n]):
                if np.hypot(r[9] - q['x'], r[11] - q['z']) > q['r'] * 1.2 or q['y'] - float(l.at(l.H, r[9], r[11])) < .4: continue
                k = near[np.argsort(np.hypot(x[0, near[:, 1]] - r[9], z[near[:, 0], 0] - r[11]))[i % 5 % len(near)]]
                w.move(n, i, float(x[0, k[1]]), float(l.H[k[0], k[1]]), float(z[k[0], 0]))
        print('a lake on island %d at %.0f, %.0f: %.1f m deep, %.0f m2 to swim in' % (l.i, q['x'], q['z'], (q['y'] - l.H[m]).max(), ((q['y'] - l.H[m]) > 1.22).sum() * l.step ** 2))


def route(l, w, a, b):
    """The way a man would tread from a to b: round what stands there and not straight up what is steep. A point every half metre."""
    X0, X1, Z0, Z1 = min(a[0], b[0]) - 35, max(a[0], b[0]) + 35, min(a[1], b[1]) - 35, max(a[1], b[1]) + 35
    s = .5
    x, z = np.meshgrid(np.arange(X0, X1, s), np.arange(Z0, Z1, s))
    H = l.at(blur(l.H, .5 / l.step), x, z)
    shut = H < .3
    dear = 1 + .5 * (noise(x, z, 9, 621) + 1)
    for q in w.home['solids']:
        if X0 < q[0] < X1 and Z0 < q[1] < Z1 and q[2] > .12:
            d = np.hypot(x - q[0], z - q[1]) - q[2]
            shut |= d < .55
            dear += 2.5 * ss(1.6, .5, d)
    for q in w.home['walls']:
        if X0 < q[0] < X1 and Z0 < q[1] < Z1:
            t = np.clip(((x - q[0]) * (q[2] - q[0]) + (z - q[1]) * (q[3] - q[1])) / max(1e-6, (q[2] - q[0]) ** 2 + (q[3] - q[1]) ** 2), 0, 1)
            shut |= np.hypot(x - q[0] - (q[2] - q[0]) * t, z - q[1] - (q[3] - q[1]) * t) < .7
    cell = lambda p: (int(round((p[1] - Z0) / s)), int(round((p[0] - X0) / s)))
    A, B = cell(a), cell(b)
    for c in (A, B): shut[c[0] - 2:c[0] + 3, c[1] - 2:c[1] + 3] = False
    best, came, heap = {A: 0.}, {}, [(0., A)]
    while heap:
        f, c = heapq.heappop(heap)
        if c == B: break
        g = best[c]
        if f > g + np.hypot(c[0] - B[0], c[1] - B[1]) + 1e-6: continue
        for dj, di in ((0, 1), (1, 0), (0, -1), (-1, 0), (1, 1), (1, -1), (-1, 1), (-1, -1), (1, 2), (2, 1), (-1, 2), (2, -1), (1, -2), (-2, 1), (-1, -2), (-2, -1)):
            n = c[0] + dj, c[1] + di
            if not (0 <= n[0] < x.shape[0] and 0 <= n[1] < x.shape[1]) or shut[n]: continue
            L = np.hypot(dj, di)
            up = abs(H[n] - H[c]) / (L * s)
            t = g + L * (dear[n] + 14 * max(0, up - .12) ** 1.5 + (60 if up > .8 else 0))
            if t < best.get(n, 1e18):
                best[n], came[n] = t, c
                heapq.heappush(heap, (t + np.hypot(n[0] - B[0], n[1] - B[1]), n))
    P, c = [B], B
    while c != A: c = came[c]; P.append(c)
    P = np.array([(X0 + i * s, Z0 + j * s) for j, i in P[::-1]])
    k = np.ones(7) / 7
    Q = np.array([np.convolve(np.pad(P[:, c], 3, mode='edge'), k, 'valid') for c in (0, 1)]).T
    h = l.at(l.H, Q[:, 0], Q[:, 1])
    r = np.abs(np.diff(h)) / np.maximum(.1, np.hypot(*np.diff(Q, axis=0).T))
    print('   %d m, up %.1f m, steepest %.2f' % (np.hypot(*np.diff(Q, axis=0).T).sum(), h.max() - h[0], r.max() if len(r) else 0))
    return along(Q[::3], .4)


def cut(l, w, P):
    """Where the way is steeper than one treads by habit it is cut into the slope and banked up below; what stood there goes up or down with the ground."""
    h = l.at(blur(l.H, 1.2 / l.step), P[:, 0], P[:, 1])
    s = np.r_[0, np.cumsum(np.hypot(*np.diff(P, axis=0).T))]
    if np.abs(np.diff(h) / np.maximum(.05, np.diff(s))).max() < .5: return
    n = 24
    hp = h
    for _ in range(3): hp = np.convolve(np.pad(hp, n, mode='edge'), np.ones(2 * n + 1) / (2 * n + 1), 'valid')
    ends = np.minimum(ss(0, 8, s), ss(s[-1], s[-1] - 8, s))
    hp = h + (hp - h) * ends
    x, z = l.grid()
    D, K = to_line(x, z, P, 5)
    t = ss(.8, 3.6, D + noise(x, z, 5, 631) * .4)
    H = np.where(np.isfinite(D), hp[K] * (1 - t) + l.H * t, l.H)
    d = H - l.H
    l.H = H
    for q in w.inside(lambda X, Z: (np.abs(X - P[:, 0].mean()) < 60) & (np.abs(Z - P[:, 1].mean()) < 60)):
        r = w.rows[q[0]][q[1]]
        k = float(l.at(d, r[9], r[11]))
        if abs(k) > .01: w.move(*q, r[9], r[10] + k, r[11])
    print('   cut in: now %.2f at the steepest' % np.abs(np.diff(hp) / np.maximum(.05, np.diff(s))).max())


def near_line(x, z, L):
    d = np.full(x.shape, 99.)
    for a, b in zip(L, L[1:]):
        e = np.subtract(b, a)
        t = np.clip(((x - a[0]) * e[0] + (z - a[1]) * e[1]) / (e @ e), 0, 1)
        d = np.minimum(d, np.hypot(x - a[0] - e[0] * t, z - a[1] - e[1] * t))
    return d


def paths(l, w, keep=()):
    """keep: lines of paths that stay on the starter island."""
    x, z = l.grid_s()
    land = w.home['lands'][l.i]
    E = l.S[..., 0].astype(float)
    if l.i == 0:
        ok = ss(3, 0, np.maximum(np.maximum(YARD[0] - x, x - YARD[1]), np.maximum(YARD[2] - z, z - YARD[3])))
        for q in keep: ok = np.maximum(ok, ss(3.2, 2.2, np.minimum(to_line(x, z, along(q, .5), 5)[0], 99)))
    else:
        # what hangs together with a house or a field is a village's own
        m = spread(E > 60, 2)
        at = np.zeros_like(m)
        for q in land['fields']: at |= (np.abs(x - q[0]) < q[2] / 2 + 1) & (np.abs(z - q[1]) < q[3] / 2 + 1)
        for q in w.home['roofs']:
            if land['x0'] < q[0] < land['x1'] and land['z0'] < q[1] < land['z1']: at |= (np.abs(x - q[0]) < q[2] / 2 + 2) & (np.abs(z - q[1]) < q[3] / 2 + 2)
        for v in land['vill']: at |= np.hypot(x - v['focus'][0], z - v['focus'][1]) < 5
        for q in ([land['climb']] if land.get('climb') else []): at |= near_line(x, z, q[:3]) < 2
        ok = np.clip(blur(spread(reached(m, at), 1).astype(float), 1) * 1.6, 0, 1)
        for i, L, r in WIPE:
            if i == l.i: ok *= ss(r - 1.5, r, near_line(x, z, L))
    for q in land['water']:
        if q['k'] == 'lake': ok = np.maximum(ok, np.hypot(x - q['x'], z - q['z']) < q['r'] + 2)
    gone = (E * (1 - ok) > 60).sum() * (l.q['NB'][2] / l.q['pw']) ** 2
    if gone > 1: print('island %d: %.0f m2 of bare earth that led nowhere is grass again' % (l.i, gone))
    E *= ok
    e = noise(x, z, 2.7, 511) * .4 + noise(x, z, 8, 512) * .35
    for i, a, b, wide, what in LAID:
        if i != l.i: continue
        print('a path', what)
        P = route(l, w, a, b)
        cut(l, w, P)
        D, _ = to_line(x, z, P, 5)
        E = np.maximum(E, 215 * (1 - ss(.55, 1.45, np.minimum(D, 99) + e - wide + .3)))
        l.S[..., 3] = np.round(l.S[..., 3] * np.clip((np.minimum(D, 99) - .4) / 1.2, 0, 1))
    l.S[..., 0] = np.clip(np.round(E), 0, 255)


def stones(l, w, way, wreck, rng):
    """Loose stones where he goes first: they lie in twos and threes, not in rows."""
    x, z = l.grid()
    H = lambda X, Z: float(l.at(l.H, X, Z))
    way = along(way, 1.)
    spots = [(np.array(wreck) + rng.uniform(-1, 1, 2) * (15, 17), 2) for _ in range(6)]                       # on the beach where he wakes
    for k in np.linspace(14, len(way) - 10, 17).astype(int):                 # at the edge of the path in, where he sees them
        t = way[k + 2] - way[k - 2]; t /= np.linalg.norm(t)
        spots.append((way[k] + np.array((t[1], -t[0])) * rng.choice((-1, 1)) * rng.uniform(1., 1.7), 2 + int(rng.random() < .4)))
    spots += [(np.array((-10, 20)) + np.array((np.cos(t), np.sin(t))) * rng.uniform(20, 40), 2) for t in np.linspace(0, 6.28, 13)[:-1] + rng.uniform(-.2, .2, 12)]     # round the farm
    shut = [q for q in w.home['solids'] if -240 < q[0] < 80 and -80 < q[1] < 80]
    S = np.array([q[:3] for q in shut])
    walls = np.array([q[:4] for q in w.home['walls'] if -60 < q[0] < 60 and -20 < q[1] < 70])
    n, laid = 0, []
    for at, many in spots:
        for _ in range(many):
            for _ in range(30):
                p = at + rng.normal(0, .55, 2)
                h, c = H(*p), float(l.at(l.C, *p))
                flat = max(abs(H(p[0] + .5, p[1]) - h), abs(H(p[0], p[1] + .5) - h)) < .3
                if h < .25 or c < 2.5 or not flat or (np.hypot(S[:, 0] - p[0], S[:, 1] - p[1]) < S[:, 2] + .45).any(): continue
                if len(walls) and min(np.hypot(walls[:, 0] - p[0], walls[:, 1] - p[1]).min(), np.hypot(walls[:, 2] - p[0], walls[:, 3] - p[1]).min()) < 2: continue
                if np.hypot(p[0] - wreck[0], p[1] - wreck[1]) < 4 or any(np.hypot(*(p - o)) < .5 for o in laid): continue
                laid.append(p)
                i = w.twin('looseStone', int(rng.integers(20)), l.i)
                w.move('looseStone', i, float(p[0]), h - .02, float(p[1]), float(rng.uniform(0, 6)))
                n += 1
                break
    print('%d loose stones more' % n)


def shown(l, w):
    """What lies on the ground to be picked up was drowned in the grass: the stones are bigger, and no grass grows close to them or to a fallen branch."""
    x, z = l.grid_a()
    c = x[0, 1] - x[0, 0]
    for n, size in (('looseStone', 1.6), ('branch', 1.1)):
        for i, r in enumerate(w.rows[n]):
            if not (x[0, 0] < r[9] < x[0, -1] and z[0, 0] < r[11] < z[-1, 0]) or (n, i) in w.grow and w.grow[n, i]['l'] != l.i: continue
            w.move(n, i, r[9], r[10], r[11], size=size)
            dab(l.A[..., 1], x, z, r[9], r[11], [0, .3 + .3 * c, .6 + .3 * c, .8 + .6 * c], (255, 235, 120, 0))


# where the wreck's hull stands at the height of a man's legs, in quarters of a metre of her own shape (wreckedBoat, tools/sculpt/shore.py); a new shape needs new numbers
HULL = [(5, -6), (7, -6), (9, -6), (11, -5), (13, -5), (-11, -4), (2, -4), (4, -4), (6, -4), (8, -4), (-3, -3), (-1, -3), (10, -3), (-13, -2), (1, -2), (4, -2), (-11, -1), (-7, -1), (-3, -1), (6, -1), (-9, 0), (-5, 0),
        (-1, 0), (3, 0), (8, 0), (-7, 1), (-3, 1), (1, 1), (5, 1), (-9, 2), (-5, 2), (-1, 2), (3, 2), (7, 2), (9, 2), (14, 2), (-3, 3), (1, 3), (5, 3), (-1, 4), (3, 4), (1, 5), (5, 5), (3, 6)]


def hull(w):
    """The wreck stops him: he went straight through her."""
    r = w.rows['wreckedBoat'][0]
    for x, z in HULL:
        w.home['solids'].append([round(float(r[9] + (r[0] * x + r[6] * z) * .25), 3), round(float(r[11] + (r[2] * x + r[8] * z) * .25), 3), .32, round(float(r[10]) + 2.4, 3), -99.])


def boards(l, w):
    """A butcher's table on the green of every village that has none (Robin, 2026-12-28: "every village should have a slaughter table so you can use it"), standing to its fire as in the others."""
    first = next(p for p in w.home['v_places'] if p.get('table'))
    dx, dz, a = first['table']['x'] - first['focus'][0], first['table']['z'] - first['focus'][1], first['table']['a']
    like = min(range(len(w.rows['butcherTable'])), key=lambda i: abs(w.rows['butcherTable'][i][9] - first['table']['x']))
    for p in w.home['v_places']:
        if p.get('table') or p['role'] == 'ruin' or int(p['l']) != l.i: continue
        x, z = p['focus'][0] + dx, p['focus'][1] + dz
        y = float(l.at(l.H, x, z))
        w.move('butcherTable', w.twin('butcherTable', like, l.i), x, y, z)
        t = {'x': round(x, 3), 'z': round(z, 3), 'y': round(y, 3), 'a': a}
        p['table'] = t
        w.home['tables'].append(dict(t))
        w.home['walls'].append([round(x + .433, 3), round(z - .789, 3), round(x - .433, 3), round(z + .789, 3), .38, round(y + 1, 3), round(y - 1, 3), 0.])
        print('  a butcher\'s table in %s' % p['name'])


def all_lands(info, w, made, start):
    """Every island: those made anew come in `made` (number: Land), the others are read here. Gives [(the land, what of it changed)]."""
    hull(w)
    out, rng = [], np.random.default_rng(1228)
    for i in range(len(info['lands'])):
        l = made.get(i) or Land(info, i)
        W = ponds(l, w, rng)
        beds(l, w)
        if i == aslak.ISLE: W = np.maximum(W, aslak.ground(l, w))
        paths(l, w, [start.WAY] if i == 0 else ())
        if i == aslak.ISLE: aslak.trodden(l)
        if i == 0: stones(l, w, start.WAY, start.WRECK, rng)
        boards(l, w)
        shown(l, w)
        out.append((l, {'W': W}))
    return out

"""Walls round a town out of the city's kit (tools/sculpt/city_walls.py, Murray, AD): lengths of six metres that are straight, bend by fifteen or thirty degrees or go up a step, with towers and gates between them.
A wall is laid as a mason would: from its gate on, one length after another, each beginning where the last one ended and looking the way that one did, and at every length the one is taken that keeps nearest to the line
the wall is meant to follow. So nothing gapes and every walk goes on into the next. Vern, for Angus, GD, 2026-12-29.

    P = follow(line, marks, ground, side)      the pieces, for the plan
    build(w, isle, P)                          the same as things, walls, floors and stairs in a water (water.py)"""
import numpy as np
from water import along, spun, yaw_row

LONG, WALK, STEP = 6., 7., 1.5
SPAN = {'gate': 18., 'small': 6., 'saddle': 6., 'water': 12., 'drum': 7.0, 'cone': 7.0, 'half': 6.4, 'roofed': 6.4, 'cgate': 12., 'strong': 8.2, 'slim': 6.6, 'broad': 10.6, 'watch': 5.8, 'square': 8.6, 'open': 8.2}      # how much of the wall's line each takes
TOWERS = ('drum', 'cone', 'half', 'roofed', 'strong', 'slim', 'broad', 'watch', 'square', 'open')      # from the strong one on they and the cgate are the castle's own, whose walk lies three metres higher
DOORS = ('gate', 'small', 'saddle', 'water', 'cgate')


def _go(p, h, t, s, long=LONG):
    """Where a length that bends by t (radians, toward the town) ends: its end, its heading there, its middle, its heading in the middle. s: 1 if the town lies on the right."""
    c = long / t * 2 * np.sin(t / 2) if t else long
    g = h + s * t / 2
    m = _half(p, h, t / 2, s, long / 2)
    return p + c * np.array([np.cos(g), np.sin(g)]), h + s * t, m, g


def _half(p, h, t, s, long):
    c = long / t * 2 * np.sin(t / 2) if t else long
    g = h + s * t / 2
    return p + c * np.array([np.cos(g), np.sin(g)])


def follow(line, marks, ground, s, start='gate', y=None, stairs=(), closed=False, plain=3, seed=1, dress=None, bends=(0, 15, -15, 30)):
    """line: (x, z) points the wall's middle follows, beginning in the middle of what stands at its start; marks: (x, z, kind) towers and gates near that line, in order; ground(x, z): how high the land lies;
    s: 1 if the town is on the right as one goes, -1 if on the left; plain: so many straight, level lengths after a gate, where the stairs go up. Gives a list of pieces: dict(k, x, z, h: the way it runs, y: its foot, bend, step)."""
    rng = np.random.default_rng(seed)
    L = along(np.array(line, float), .25)[:, :2]
    n0 = len(L)
    L = np.vstack([L, L[1:200] if closed else L[-1] + (L[-1] - L[-9]) / 2. * np.arange(1, 120)[:, None] * .25 / .25 * .25])          # it goes on a little, for who looks ahead
    far = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(L, axis=0).T))])
    T = np.gradient(L, axis=0)
    way = np.unwrap(np.arctan2(T[:, 1], T[:, 0]))
    def near(p, a):                                                    # the nearest point of the line, not far from where one was
        i, j = np.searchsorted(far, [a - 3, a + 14])
        k = i + int(np.argmin(np.hypot(*(L[i:j + 1] - p).T)))
        return k
    end = far[n0 - 1]
    M = []
    for q in marks:
        k = int(np.argmin(np.hypot(*(L - np.array(q[:2])).T)))
        M.append((far[k], q[2]))
    M.sort(key=lambda q: q[0])
    p, h, a = L[0].copy(), way[0], 0.
    y = ground(*p) if y is None else y
    out = [dict(k=start, x=p[0], z=p[1], h=h, y=y, bend=0, step=0)] if start else []
    if start:
        p = p + SPAN[start] / 2 * np.array([np.cos(h), np.sin(h)])
        a = SPAN[start] / 2
    level = plain
    while a < end - (3.5 if not closed else 2.):
        if M and a + SPAN[M[0][1]] / 2 > M[0][0] - LONG / 2:           # a tower's or a gate's turn
            k = M.pop(0)[1]
            c = np.array([np.cos(h), np.sin(h)])
            out.append(dict(k=k, x=(p + c * SPAN[k] / 2)[0], z=(p + c * SPAN[k] / 2)[1], h=h, y=y, bend=0, step=0))
            p = p + c * SPAN[k]
            if k in DOORS: level = plain
            a = far[near(p, a + SPAN[k])]
            continue
        best = None
        for t in ((0,) if level > 0 else bends):
            q, g, m, gm = _go(p, h, np.radians(t), s)
            for t2 in bends[:3]:
                q2, g2, _, _ = _go(q, g, np.radians(t2), s)
                i, j = near(q, a + 6), near(q2, a + 12)
                off = np.hypot(*(q - L[i])), np.hypot(*(q2 - L[j]))
                cost = off[0] ** 2 + off[1] ** 2 + 30 * (np.sin(g2 - way[j])) ** 2 + (.4 if t < 0 else 0) + (.8 if t == 30 and 15 in bends else 0)
                if best is None or cost < best[0]: best = (cost, t, q, g, m, gm)
        _, t, q, g, m, gm = best
        up, foot = 0, y
        if t == 0 and level <= 0:
            d = ground(*(p + 9 * np.array([np.cos(h), np.sin(h)]))) - y
            up = 1 if d > STEP * .6 else -1 if d < -STEP * .6 else 0
        out.append(dict(k='length', x=m[0], z=m[1], h=gm, y=min(y, y + up * STEP), bend=t, step=up))
        y += up * STEP
        level -= 1
        p, h, a = q, g, far[near(q, a + 6)]
    if closed: _close(out, s)
    for q in out: q['s'] = s
    _dress(out, rng, dress or {})
    return out


def _chain(P, D, s):
    """The pieces laid one after the other once more, each tower turned by D[i][0] and stretched by D[i][1]."""
    p, h = None, None
    for q, d in zip(P, D):
        if p is None:
            h = q['h']
            c = np.array([np.cos(h), np.sin(h)])
            p = np.array([q['x'], q['z']]) + c * SPAN[q['k']] / 2
            continue
        if q['k'] == 'length':
            p, g, m, gm = _go(p, h, np.radians(q['bend']), s)
            q['x'], q['z'], q['h'] = m[0], m[1], gm
            h = g
        else:
            n = SPAN[q['k']] + d[1]
            q['h'] = h + d[0] / 2
            c = np.array([np.cos(q['h']), np.sin(q['h'])])
            q['x'], q['z'] = p + c * n / 2
            p, h = p + c * n, h + d[0]
    return p, h


def _close(P, s):
    """The last length meets the first: every tower takes up a little of what is left over."""
    a = P[0]
    want = np.array([a['x'], a['z']]) - SPAN[a['k']] / 2 * np.array([np.cos(a['h']), np.sin(a['h'])])
    turn = a['h'] + s * 2 * np.pi
    I = [i for i, q in enumerate(P) if q['k'] in TOWERS]
    D = np.zeros((len(P), 2))
    def miss():
        p, h = _chain(P, D, s)
        return np.array([p[0] - want[0], p[1] - want[1], (h - turn) * 20])
    for _ in range(12):
        r = miss()
        J = np.zeros((3, len(I) * 2))
        for n, i in enumerate(I):
            for k, e in ((0, .002), (1, .02)):
                D[i, k] += e
                J[:, n * 2 + k] = (miss() - r) / e * (.05 if k == 0 else .3)
                D[i, k] -= e
        v = -np.linalg.lstsq(J, r, rcond=None)[0]
        for n, i in enumerate(I): D[i] += v[n * 2] * .05, v[n * 2 + 1] * .3
    r = miss()
    P[0]['miss'] = (float(np.hypot(*r[:2])), float(np.degrees(np.abs(D[:, 0]).max())), float(np.abs(D[:, 1]).max()))


def levels(P, want, base):
    """Which straight lengths of a closed ring go up or down a step, so that every piece stands as near as may be to the height want(x, z) and the ring ends as high as it began (at base, where the first piece
    stands). The way it runs is settled before and is not changed by it. Gives the metres by which it misses, over all its pieces."""
    top, best = 9, {0: (0., [])}
    for q in P:
        goal, now = (want(q['x'], q['z']) - base) / STEP, {}
        for k, (c, L) in best.items():
            for d in ((-1, 0, 1) if q['k'] == 'length' and not q['bend'] else (0,)):
                e = c + abs(k + d / 2 - goal) + .15 * abs(d)
                if abs(k + d) <= top and (k + d not in now or e < now[k + d][0]): now[k + d] = (e, L + [d])
        best = now
    c, L = best[0]
    y = base
    for q, d in zip(P, L):
        q['y'], q['step'] = min(y, y + d * STEP), d
        if d: q['n'] = 'step'                                          # the length with the stairs in its walk
        y += d * STEP
    return c * STEP


def even(P):
    """A ring that ends higher or lower than it began: straight, level lengths near its end are made steps until it does not."""
    top = lambda q: q['y'] + (STEP if q['step'] > 0 else 0.)
    for _ in range(9):
        d = top(P[-1]) - P[0]['y']
        if abs(d) < STEP / 2: break
        i = next(i for i in range(len(P) - 2, 2, -1) if all(q['k'] == 'length' and not q['step'] for q in P[i:i + 2]) and not P[i]['bend'])
        P[i]['step'], P[i]['n'] = -int(np.sign(d)), 'step'
        if d > 0: P[i]['y'] -= STEP
        for q in P[i + 1:]: q['y'] -= STEP * np.sign(d)
    return P


def _dress(P, rng, dress):
    """Which of its kinds each piece is."""
    last, n, castle = None, 0, P[0]['k'] == 'cgate'
    for i, q in enumerate(P):
        k = q['k']
        if k == 'length':
            if castle: name = 'city_castleWall' + {0: '_1 _2 _3', 30: 'Out30_1 Out30_2', -30: 'In30_1'}[q['bend']].split()[int(rng.integers(9)) % {0: 3, 30: 2, -30: 1}[q['bend']]] if not q['step'] else 'step'
            elif q['step']: name = 'step'
            elif q['bend']: name = {15: ('city_wallOut15_1', 'city_wallOut15_2'), 30: ('city_wallOut30_1',), -15: ('city_wallIn15_1', 'city_wallIn15_2')}[q['bend']][int(rng.integers(9)) % (1 if q['bend'] == 30 else 2)]
            else:
                while True:
                    name = ('city_wall_1', 'city_wall_2', 'city_wall_3', 'city_wall_4', 'city_wall_5')[int(rng.choice(5, p=(.32, .20, .12, .14, .22)))]
                    if name != last: break
            last = name
            q['n'] = name
        else: q['n'] = {**{'cgate': 'city_castleGate_1', 'strong': 'city_castleTower_1', 'slim': 'city_castleTower_2', 'broad': 'city_castleTower_3', 'watch': 'city_castleTower_4', 'square': 'city_castleTower_5', 'open': 'city_castleTower_6', 'gate': 'city_gateGreat_1', 'small': 'city_gateSmall_1', 'saddle': 'city_gateSmall_2', 'water': 'city_gateWater_1', 'drum': 'city_towerDrum_1', 'cone': 'city_towerDrum_2', 'half': 'city_towerHalf_1', 'roofed': 'city_towerHalf_2'}, **dress}[k]


def ends(P):
    """The wall's middle line as points, for whoever wants to know what lies within."""
    return np.array([[q['x'], q['z']] for q in P])


def yaw(q):
    """How a piece is turned: its own x along the wall, its own z out of the town."""
    return -q['h'] if q['s'] < 0 else -q['h'] + np.pi


def shown(P, near):
    """Another shape over the piece that stands nearest to a spot: near is (x, z, its name) ... The shape has to stand on the same foot as the old one (tools/sculpt/city_vest.py): what stops a man and what he walks on up there does not change by it."""
    for x, z, n in near:
        q = min(P, key=lambda q: np.hypot(q['x'] - x, q['z'] - z))
        assert np.hypot(q['x'] - x, q['z'] - z) < 1.5 and not q['step'], (x, z, n)
        q['n'] = n


# ---------------------------------------------------------------- the same in a water

IN = {'gate': -1.25}                                                   # the great gate stands a little into the town, so that the walk runs through the middle of its two towers


def build(w, isle, P, place=None, up=(), shut=()):
    """Sets the pieces down, each with what stops him and what he walks on (south_kit.piece). up: (x, z) near which stairs go up on the inner side: the nearest three straight, level lengths are found for each. Gives where they begin."""
    import south_kit as kit
    feet = []
    for q in P:
        k, a = q['k'], yaw(q)
        at = lambda u, v: (q['x'] + spun(u, v, a)[0], q['z'] + spun(u, v, a)[1])
        n = q['n']
        if n == 'step': n = ('city_castleWallStepR_1' if q['step'] * -q['s'] > 0 else 'city_castleWallStepL_1') if P[0]['k'] == 'cgate' else 'city_wallStepR_1' if q['step'] * -q['s'] > 0 else 'city_wallStepL_1'
        x, z = at(0, IN.get(k, 0.))
        kit.piece(w, isle, n, x, z, q['y'], a, place)
        if k == 'cgate' and kit.there('city_lantern_1'):             # a lantern on each side of the arch, and one within: whoever kept that gate stood in the dark
            for u, v, t in ((-2.95, 3.06, 0), (2.95, 3.06, 0), (2.95, -3.06, np.pi)): kit.piece(w, isle, 'city_lantern_1', *at(u, v), q['y'] + 3.0, a + t, place)
        if k in DOORS:
            w.gates.append({'x': round(q['x'], 2), 'z': round(q['z'], 2), 'a': round(float(np.arctan2(np.sin(a), np.cos(a))), 4), 'wide': {'gate': 4.2, 'small': 2., 'saddle': 3., 'water': 5., 'cgate': 4.2}[k], 'name': q.get('name', ''), 'l': float(isle.i), **({'p': place.i} if place else {})})
    for x, z in up:
        best = None
        for i in range(1, len(P) - 1):
            if any(q['k'] != 'length' or q['bend'] or q['step'] for q in P[i - 1:i + 2]) or P[i].get('stairs'): continue
            d = np.hypot(P[i]['x'] - x, P[i]['z'] - z)
            if best is None or d < best[0]: best = (d, i)
        if best is None or best[0] > 40:
            print('no room for a stair near', x, z)
            continue
        q = P[best[1]]
        for j in (-1, 0, 1): P[best[1] + j]['stairs'] = True
        kit.piece(w, isle, 'city_castleStairs_1' if P[0]['k'] == 'cgate' else 'city_wallStairs_1', q['x'], q['z'], q['y'], yaw(q), place)
        e = spun(-6.2, -2.3, yaw(q))
        feet.append((q['x'] + e[0], q['z'] + e[1]))
    return feet


def runs(P):
    """The stretches of level wall between one tower or gate and the next: the numbers of their pieces."""
    o, r = [], []
    for i, q in enumerate(P + [{'k': ''}]):
        if q['k'] == 'length' and not q['step'] and q['bend'] in (0, 30, -30): r.append(i)
        else:
            if r: o.append(r)
            r = []
    return o


def timber(w, P, near, walk=None):
    """The boarded gallery and its roof hung on stretches of a wall that stands (tools/sculpt/city_hoard.py): on each stretch between two towers that comes nearest to one of `near` (x, z). Nothing of it stops anybody: he walks under its roof as he walked before."""
    walk = walk or (10. if P[0]['k'] == 'cgate' else WALK)
    R, done = runs(P), []
    for x, z in near:
        r = min(R, key=lambda r: min(np.hypot(P[i]['x'] - x, P[i]['z'] - z) for i in r))
        if r in done: continue
        done.append(r)
        for n, i in enumerate(r):
            q = P[i]
            a = yaw(q)
            k = {0: ('Hoard_1', 'Hoard_2')[n % 2], 30: 'HoardOut30_1', -30: 'HoardIn30_1'}[q['bend']]
            w.row('city_castleWall' + k, yaw_row(a), (q['x'], q['y'] + walk, q['z']))
            for m, u, end in ((-1, r[0], i == r[0]), (1, r[-1], i == r[-1])):          # boards over its two ends
                if not end: continue
                to = P[i + m] if 0 <= i + m < len(P) else P[(i + m) % len(P)]
                s = 1 if np.dot([np.cos(a), -np.sin(a)], [to['x'] - q['x'], to['z'] - q['z']]) > 0 else -1          # which of its own ends that is
                t = q['bend'] and np.radians(q['bend']) or 0.
                r_ = LONG / t if t else 0
                e = (s * LONG / 2, 0., 0.) if not t else (np.sin(s * t / 2) * r_, -(r_ - np.cos(s * t / 2) * r_), s * t / 2)          # the piece's own end: x, z and how much it has turned there
                c = spun(e[0], e[1], a)
                w.row('city_castleWallHoard' + ('R_1' if s > 0 else 'L_1'), yaw_row(a + e[2]), (q['x'] + c[0], q['y'] + walk, q['z'] + c[1]))
    return done


def over_water(w, q, walk=WALK):
    """The same gallery over a water gate, twelve metres long: from the sea a roof and shields over its arch. The men on its walk stand under it as before."""
    a = yaw(q)
    at = lambda u: (q['x'] + spun(u, 0, a)[0], q['y'] + walk, q['z'] + spun(u, 0, a)[1])
    for n, u in (('Hoard_1', -3.), ('Hoard_2', 3.), ('HoardL_1', -6.), ('HoardR_1', 6.)): w.row('city_castleWall' + n, yaw_row(a), at(u))


def rails(w, P, walk=10.):
    """A rail of poles on the inner edge of a castle's walk (tools/sculpt/city_ward.py), breast high: ten metres above the yard one goes round without looking at one's feet. Not where a stair comes up; one can leap it."""
    n = 0
    for q in P:
        a, t = yaw(q), np.radians(q['bend'])
        put = lambda n, u=0.: w.row(n, yaw_row(a), (q['x'] + spun(u, 0, a)[0], q['y'] + walk, q['z'] + spun(u, 0, a)[1]))
        def hold(u0, u1, up=0.):
            c, d = ((q['x'] + spun(u, -1.58, a)[0], q['z'] + spun(u, -1.58, a)[1]) for u in (u0, u1))
            w.walls.append([*np.round((*c, *d), 3), .06, round(q['y'] + walk + up + 1.05, 3), round(q['y'] + walk + up - .1, 3), 0.])
        if q['k'] == 'cgate':          # beside its rooms a bit of the walk goes with it
            for s in (-1, 1):
                put('city_walkRailEnd_1', s * 5.15)
                hold(s * 4.3, s * 6.)
            n += 1
        if q['k'] == 'length' and q['step'] and not q['bend']:          # and where the walk climbs a step
            s = 1 if q['step'] * -q['s'] > 0 else -1
            put('city_walkRailStep' + ('R_1' if s > 0 else 'L_1'))
            for u0, u1, up in ((-3., -1.7, 0.), (-1.7, -1.1, .25), (-1.1, -.55, .75), (-.55, 0., 1.25), (0., 3., 1.5)): hold(s * u0, s * u1, up)
            n += 1
        if q['k'] != 'length' or q['step'] or q['bend'] not in (0, 30, -30) or q.get('stairs'): continue
        w.row({0: ('city_walkRail_1', 'city_walkRail_2')[n % 2], 30: 'city_walkRailOut30_1', -30: 'city_walkRailIn30_1'}[q['bend']] if not q.get('up') else 'city_walkRailUpIn30_1' if t else 'city_walkRailUp_1', yaw_row(a), (q['x'], q['y'] + walk, q['z']))
        at = []
        for u in np.linspace(-LONG / 2, LONG / 2 if not q.get('up') else 1.64 if t else 1.68, 2 if not t else 4):
            e = (u, -1.58) if not t else (np.sin(u * t / LONG) * (LONG / t - 1.58), -(LONG / t - np.cos(u * t / LONG) * (LONG / t - 1.58)))
            e = spun(*e, a)
            at.append((q['x'] + e[0], q['z'] + e[1]))
        w.walls += [[*np.round((*c, *d), 3), .06, round(q['y'] + walk + 1.05, 3), round(q['y'] + walk - .1, 3), 0.] for c, d in zip(at, at[1:])]
        n += 1
    return n


def terrace(w, isle, line, y, place=None, gaps=(), seed=1):
    """The wall that holds up a higher yard (tools/sculpt/city_ward.py) along a line of points, the lower ground on the right as one goes; y: how high the yard lies. gaps: (x, z, how wide) where a stair comes up. Its lengths are stretched a little so that they
    fill each side, piers stand at its ends, its corners and on both sides of a stair. Gives the line's own lengths."""
    import south_kit as kit
    rng, L, piers = np.random.default_rng(seed), [np.array(p, float) for p in line], []
    for i, (a, b) in enumerate(zip(L, L[1:])):
        long = float(np.hypot(*(b - a)))
        u = (b - a) / long
        o = np.array([-u[1], u[0]])
        turn = float(np.arctan2(o[0], o[1]))
        cuts = sorted((float((np.array(g[:2]) - a) @ u), g[2] / 2) for g in gaps if abs((np.array(g[:2]) - a) @ o) < 1. and 0 < (np.array(g[:2]) - a) @ u < long)
        ends_ = [0.] + [v for t, h in cuts for v in (t - h, t + h)] + [long]
        piers += [(a + u * t, turn) for t in ends_[:-1]] + ([(b, turn)] if i == len(L) - 2 else [])
        for n, (s, e) in enumerate(zip(ends_, ends_[1:])):
            m = max(1, int(round((e - s) / 4.)))
            k = (e - s) / 4. / m
            for j in range(m):
                c = a + u * (s + (j + .5) * (e - s) / m)
                name = 'city_wardWalk_1' if n % 2 else ('city_wardWall_1', 'city_wardWall_2', 'city_wardWall_1', 'city_wardWall_3')[int(rng.choice(4, p=(.34, .30, .24, .12)))]
                w.row(name, yaw_row(turn, k), (c[0], y, c[1]))
                h = u * 2 * k
                if not n % 2: w.walls.append([*np.round((*(c - h + o * .09), *(c + h + o * .09)), 3), .21, round(y + .98, 3), round(y - 7.6, 3), 0.])
                f = c - o * .94
                w.slabs.append({'x0': f[0] - 2 * k, 'x1': f[0] + 2 * k, 'z0': f[1] - .84, 'z1': f[1] + .84, 'y': round(float(y), 3), 'a': turn, 'stone': True})
    for q, turn in piers: kit.piece(w, isle, 'city_wardPier_1', q[0], q[1], y, turn, place)
    return L


def sheds(w, isle, P, clear, place=None, seed=1, skip=()):
    """What leans on a ring's inner side by rule: along every length that lies level and has room before it a shed, no two alike side by side, and here and there an empty stretch; and stairs of wood up to the walk, one for every stretch of
    the ring at another height, where a length has the shape for it. clear(x, z, r): whether nothing stands so near; what is set down is told to it through isle.busy. Gives (kind, x, z, which way it looks, y) of each."""
    import south_kit as kit
    rng, out, last, stairs, feet = np.random.default_rng(seed), [], '', {}, []
    inner = lambda q, u, v: (q['x'] + spun(u, -v, yaw(q))[0], q['z'] + spun(u, -v, yaw(q))[1])
    room = lambda q, wide, deep: all(clear(*inner(q, u, v), .5) for u in np.linspace(-wide, wide, 7) for v in np.linspace(2.4, deep, 5)) and all(abs(isle.y(*inner(q, u, v)) - q['y']) < .7 for u in (-wide * .8, 0, wide * .8) for v in (2.6, deep - .4))
    level = [i for i, q in enumerate(P) if q['k'] == 'length' and not q['step'] and q['bend'] in (0, 30, -30)]
    for i in level:                                                    # the stairs first: they have the choice
        q = P[i]
        if q['bend'] == 30 or (q['x'], q['z']) in skip: continue
        if any(abs(y - q['y']) < .1 and np.hypot(x - q['x'], z - q['z']) < 45 for y, x, z in stairs.values()) or not room(q, 3.1 if not q['bend'] else 3.6, 4.4) or not clear(*inner(q, 4.7, 3.5), .7): continue
        feet.append(inner(q, 4.7, 3.5))          # one steps on to it from before the next length: no shed there
        stairs[i] = (q['y'], q['x'], q['z'])
        q['up'] = True
        kit.piece(w, isle, 'city_wardStairWood_1' if not q['bend'] else 'city_wardStairWoodIn30_1', q['x'], q['z'], q['y'], yaw(q), place)
        out.append(('stair', *inner(q, 2.6, 3.6), yaw(q) + np.pi, q['y']))
    for i in level:
        q = P[i]
        if i in stairs or rng.random() < .14 or not room(q, {0: 2.8, 30: 1.9, -30: 3.8}[q['bend']], 6.0) or any(np.hypot(*np.subtract(inner(q, u, 3.5), f)) < 1.3 for f in feet for u in np.linspace(-3, 3, 13)): continue
        name = {0: ('city_wardShed_1', 'city_wardShed_2', 'city_wardShed_3'), 30: ('city_wardShedOut30_1', 'city_wardShedOut30_2'), -30: ('city_wardShedIn30_1',)}[q['bend']]
        name = [n for n in name if n[-1] != last[-1:]] or list(name)
        last = name[int(rng.integers(len(name)))]
        kit.piece(w, isle, last, q['x'], q['z'], q['y'], yaw(q), place)
        out.append(({'1': 'open', '2': 'store', '3': 'work'}[last[-1]] if q['bend'] >= 0 else 'work', *inner(q, 0, 4.0), yaw(q) + np.pi, q['y']))
    return out


def seat(x, z, H, P, steep=2.4, down=.25):
    """The rock under a castle's ring: it reaches out under every foot that stands on its edge and falls from there as a cliff, so that wall and tower grow out of it. Gives the heights anew."""
    for q in P:
        top = q['y'] - down
        if q['k'] in REACH and q['k'] != 'square': d = np.hypot(x - q['x'], z - q['z']) - REACH[q['k']]
        else:
            c, s_ = np.cos(q['h']), np.sin(q['h'])
            u, v = (x - q['x']) * c + (z - q['z']) * s_, -(x - q['x']) * s_ + (z - q['z']) * c
            hu, hv = (6.1, 6.1) if q['k'] == 'square' else (SPAN.get(q['k'], LONG) / 2, 3.0)
            d = np.hypot(np.maximum(np.abs(u) - hu, 0), np.maximum(np.abs(v) - hv, 0))
        H = np.where(d < 14, np.maximum(H, top - np.maximum(d, 0) * steep), H)
    return H


REACH = {'broad': 7.6, 'strong': 6.4, 'open': 6.4, 'square': 7.0, 'slim': 5.6, 'watch': 5.0}          # how far out from its middle each tower's foot goes

"""Walls round a town out of the city's kit (tools/sculpt/city_walls.py, Murray, AD): lengths of six metres that are straight, bend by fifteen or thirty degrees or go up a step, with towers and gates between them.
A wall is laid as a mason would: from its gate on, one length after another, each beginning where the last one ended and looking the way that one did, and at every length the one is taken that keeps nearest to the line
the wall is meant to follow. So nothing gapes and every walk goes on into the next. Vern, for Angus, GD, 2026-12-29.

    P = follow(line, marks, ground, side)      the pieces, for the plan
    build(w, isle, P)                          the same as things, walls, floors and stairs in a water (water.py)"""
import numpy as np
from water import along, spun

LONG, WALK, STEP = 6., 7., 1.5
SPAN = {'gate': 18., 'small': 6., 'saddle': 6., 'water': 12., 'drum': 7.0, 'cone': 7.0, 'half': 6.4, 'roofed': 6.4, 'cgate': 12., 'strong': 8.2, 'slim': 6.6}      # how much of the wall's line each takes
TOWERS = ('drum', 'cone', 'half', 'roofed', 'strong', 'slim')      # the last two and the cgate are the castle's own, whose walk lies three metres higher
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
        else: q['n'] = {**{'cgate': 'city_castleGate_1', 'strong': 'city_castleTower_1', 'slim': 'city_castleTower_2', 'gate': 'city_gateGreat_1', 'small': 'city_gateSmall_1', 'saddle': 'city_gateSmall_2', 'water': 'city_gateWater_1', 'drum': 'city_towerDrum_1', 'cone': 'city_towerDrum_2', 'half': 'city_towerHalf_1', 'roofed': 'city_towerHalf_2'}, **dress}[k]


def ends(P):
    """The wall's middle line as points, for whoever wants to know what lies within."""
    return np.array([[q['x'], q['z']] for q in P])


def yaw(q):
    """How a piece is turned: its own x along the wall, its own z out of the town."""
    return -q['h'] if q['s'] < 0 else -q['h'] + np.pi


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

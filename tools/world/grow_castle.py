"""A castle by rule and seed, on whatever ground it gets (Lloyd, for Angus, GD, 2026-12-31): its ring of walls with towers of different kinds and a great gate, the rock or the bank it stands on, a keep of another form than its towers, the houses
of its yard with their doors to the open middle, sheds along the walls, the way down from its gate, and who keeps watch there. Made of the same pieces and rules as the great castle of the south (south_wall.py, crag.py, tools/sculpt/city_*.py).

    grow_castle.castle(isle, x, z, seed, size, place)          size: small, middle or great; gives what came of it: gate, road (where its way ends), keep, base (how high its yard lies)

The ground it needs (NEEDS): a level place or a low back of land so many metres across, dry, and free of water some way out: on a flat place it lays a bank of earth under itself, where the land falls away it stands on cliffs. All numbers are mine."""
import numpy as np
from water import Box, Line, deep_in, ss, spun, yaw_row
import footings, south_kit as kit, south_wall as rampart, south_town as town, crag

NEEDS = {'small': 68, 'middle': 78, 'great': 104}          # metres across, its bank or its rock included (the way to its gate comes on top: some 50 m on one side)
SIZES = {'small': dict(r=(24.5, 26.5), towers=(3, 4), rise=(0.,), keep=('city_keep_1',), houses=('stable', 'barracks')),
         'middle': dict(r=(29.5, 33.), towers=(5, 6), rise=(0., 3.), keep=('city_keep_1', 'city_keepGreat_1'), houses=('hall', 'stable', 'smithy', 'barracks')),
         'great': dict(r=(38., 42.), towers=(6, 8), rise=(4.5, 3.), keep=('city_keepGreat_1',), houses=('hall', 'chapel', 'barracks', 'stable', 'smithy'))}
CONES, FLAT = ('strong', 'broad', 'watch'), ('slim', 'open')          # the towers under a pointed roof, and those with an open top; the square one has a saddle roof


def outline(x, z, gate, r, rng):
    """A ring that is no circle: a point every three degrees, from the gate on, round with the town on the right."""
    t = gate + np.linspace(0, 2 * np.pi, 120, endpoint=False)
    k = 1 + rng.uniform(.03, .10) * np.cos(2 * t + rng.uniform(0, 6.28)) + rng.uniform(.0, .05) * np.sin(3 * t + rng.uniform(0, 6.28)) + rng.uniform(.0, .03) * np.sin(5 * t + rng.uniform(0, 6.28))
    return np.stack([x + np.cos(t) * k * r, z + np.sin(t) * k * r], 1)


def kinds(n, rng):
    """So many towers, no two alike side by side (the first and the last stand on both sides of the gate): at most two under pointed roofs, for the smaller keep has the third (three to a castle: Angus, GD), one look-out from the fourth tower on, one broad one and one saddle roof."""
    for _ in range(200):
        k = [str(rng.choice(FLAT if rng.random() < .58 else ('strong', 'broad', 'square'))) for _ in range(n)]
        if n > 3: k[int(rng.integers(1, n - 1))] = 'watch'
        if all(a != b for a, b in zip(k, k[1:] + k[:1])) and sum(q in CONES for q in k) <= 2 and any(q not in FLAT for q in k) and all(k.count(q) <= 1 for q in ('watch', 'broad', 'square')): return k
    return [FLAT[i % 2] for i in range(n - 1)] + ['square']


def inside(P, x, z, r):
    """What of the ground in a ring is taken by its towers and the way in, on a grid, and how far in from its feet each point lies."""
    T = crag.Taken(x - r - 12, z - r - 12, x + r + 12, z + r + 12)
    F = crag.feet(P)
    d = np.min([np.hypot(T.x - a, T.z - b) - e for a, b, _, e in F[::2]], 0)
    import south_city as city
    for q in P:
        if q['k'] != 'length': T.add((q['x'], q['z'], crag.REACH.get(q['k'], 5.4) - .6))
    return T, np.where(city.poly(T.x, T.z, rampart.ends(P)), np.abs(d), -9.)


def keeps_room(P, x, z, r, gate, before):
    """Whether the least of the keeps finds room behind a line across the yard, `before` metres from its middle toward the gate."""
    T, inner = inside(P, x, z, r)
    f, b = np.array([np.cos(gate), np.sin(gate)]), kit.ROWS['city_keep_1']['foot']
    s, W = np.array([-f[1], f[0]]), (max(b['x1'], -b['x0']) * 2 + .4, max(b['z1'], -b['z0']) * 2 + .4)
    for turn in (0, 90):
        wide, long = W if not turn else W[::-1]
        for v in np.arange(before - long / 2, before - long / 2 - 9, -1.):
            for u in (0, -2, 2, -4, 4, -6, 6):
                h = (x + f[0] * v + s[0] * u, z + f[1] * v + s[1] * u)
                k = deep_in(T.x, T.z, Box(*h, wide, long, np.degrees(np.arctan2(f[0], f[1]))), 3.) > 0
                if not (T.d[k] > 0).any() and inner[k].min() > .5: return True
    return False


def ring(x, z, gate, y, o, seed, want=None, before=None):
    """The ring laid as a mason would, over and over with other measures, until its end meets its beginning: the best of them. want(P): how far it misses the heights it should have; before: where the open yard ends and the keep's room begins."""
    best = None
    for t in range(70):
        rng = np.random.default_rng([seed, t])
        L = outline(x, z, gate, rng.uniform(*o['r']) + (t > 24) * 1.5, rng)
        n = int(rng.integers(o['towers'][0], o['towers'][1] + 1))
        a = 360 * (np.arange(n) + .5) / n + rng.uniform(-.16, .16, n) * 360 / n          # degrees on from the gate
        K = [(*L[int(round(d / 3)) % 120], k) for d, k in zip(a, kinds(n, rng))]
        P = rampart.follow(L, K, lambda *_: y, 1, 'cgate', y=y, closed=True, plain=0, seed=seed, bends=(0, 30, -30))
        gap, turn, stretch = P[0].get('miss', (9, 9, 9))
        if gap > .05: continue
        level = sum(q['k'] == 'length' and q['bend'] != 30 for q in P)          # where a stair can stand
        cost = max(0, turn - 1.5) + max(0, stretch - .2) * 6 + (3 if level < 2 else 0) + (want(P) if want else 0)
        if before is not None and (best is None or cost < best[0]) and not keeps_room(P, x, z, float(np.mean(o['r'])), gate, before): cost += 12
        if best is None or cost < best[0]: best = (cost, P, (turn, stretch))
        if cost < .4: break
    if best is None: raise RuntimeError('no ring closes here')
    return best[1], best[2]


def lie(isle, x, z, r):
    """What the ground is like about there: how high it lies within r metres, how high 16 metres further out all round, by heading."""
    d = np.hypot(isle.x - x, isle.z - z)
    a = np.arange(24) * np.pi / 12
    out = np.array([np.mean([isle.y(x + np.cos(q) * (r + e), z + np.sin(q) * (r + e)) for e in (8, 16, 24)]) for q in a])
    dry = np.array([min(isle.y(x + np.cos(q) * (r + e), z + np.sin(q) * (r + e)) for e in (12, 24, 36, 48)) > 1.2 for q in a])
    return float(np.percentile(isle.H[d < r], 60)), a, out, dry


def road_out(isle, g, o, y, rng):
    """The way down from the gate: straight out first, then with a bend to that side where it falls most gently, so that one sees the castle, loses it behind the bend and has it before one again. Its points, and where it ends."""
    best = None
    for side in (1, -1):
        v = np.array([-o[1], o[0]]) * side
        for far in (46, 34, 58):
            P = [g + o * 2, g + o * 13, g + o * 21 + v * 7, g + o * 25 + v * 18, g + o * 27 + v * 30, g + o * (27 + far * .3) + v * (30 + far * .55)]
            h = [isle.y(*p) for p in P]
            long = sum(np.hypot(*(b - a)) for a, b in zip(P, P[1:])) - 13
            cost = max(0, abs(y - h[-1]) / long - .13) * 60 + (50 if min(h[2:]) < 1.0 else 0) + abs(np.diff(h[2:])).max() * .3 + rng.uniform(0, .6)
            if best is None or cost < best[0]: best = (cost, P)
    return best[1]


def castle(isle, x, z, seed, size='small', place=None):
    o, rng, w = SIZES[size], np.random.default_rng([seed, 1]), isle.w
    r0 = float(np.mean(o['r']))
    base, a, out, dry = lie(isle, x, z, r0)
    # its gate looks where the land falls least and is dry, rather to the south than elsewhere, and toward the town if there is one
    to = np.arctan2(place.z - z, place.x - x) if place is not None and np.hypot(place.x - x, place.z - z) > r0 + 20 else np.pi / 2
    three = lambda v: (v + np.roll(v, 1) + np.roll(v, -1)) / 3
    gate = float(a[np.argmax(-np.abs(three(out) - base) * .35 - 6 * (three(~dry * 1.) > 0) + 1.4 * np.cos(a - to) + rng.uniform(0, .4, len(a)))])
    drop = base - np.percentile(out, 40)
    bank = drop < 4.5                                                  # flat land: it raises its own hill
    up = float(np.clip(4.6 - drop, .5, 4.6))
    y = round(base + up, 2)
    f = np.array([np.cos(gate), np.sin(gate)])                         # out of the gate
    side = np.array([-f[1], f[0]]) * (1 if rng.random() < .5 else -1)  # the side where the ramp is, if there are two yards
    c = np.array([float(x), float(z)])
    rise, chord = float(rng.choice(o['rise'])), r0 * (.24 if size == 'great' else .30)                # the higher yard lies behind a line across the ring
    P, fit = None, None
    for rise in dict.fromkeys((rise, 3. if rise else 0., 0.)):
        far = lambda px, pz: (np.asarray(px) - c[0]) * f[0] + (np.asarray(pz) - c[1]) * f[1]          # toward the gate
        across = lambda px, pz: (np.asarray(px) - c[0]) * side[0] + (np.asarray(pz) - c[1]) * side[1]
        strip = r0 - 11.                                               # beyond this across it the ramp goes up
        def want(px, pz):
            if not rise: return y
            v = float(far(px, pz))
            if across(px, pz) > strip: return y + rise * float(np.clip((chord + 4 - v) / 22, 0, 1))
            return y + (rise if v < chord - 3 else 0.)
        def mouth(Q):
            """Where one turns into the ramp: past the end of the higher yard's wall, half way to a tower if one stands there; and how much room there is."""
            K, m, gap = c + f * chord + side * strip, c + side * (strip + 2.8) + f * (chord + 7), 9.
            for q in Q:
                if q['k'] in ('length', 'cgate'): continue
                t, R = np.array([q['x'], q['z']]) - K, crag.REACH.get(q['k'], 5.4) - .8
                far_ = float(np.hypot(*t))
                if np.hypot(q['x'] - m[0], q['z'] - m[1]) < R + 1.2 and far_ - R < gap: gap, m = far_ - R, K + t / far_ * max(1., (far_ - R) / 2 + .4)
            return m, gap
        def inway(Q):
            """How far towers stand into where the ramp goes up."""
            return sum(crag.REACH.get(q['k'], 0) - 3.4 for q in Q if q['k'] not in ('length', 'cgate') and across(q['x'], q['z']) > strip + 1 and chord - 25 < far(q['x'], q['z']) < chord + 12)
        def miss(Q):
            if not rise: return 0.
            m = rampart.levels([dict(q) for q in Q], want, y) / len(Q)
            return m * 2.2 + inway(Q) * 4.
        got = []
        for side in (side, -side) if rise else (side,):                # the ramp on that side where no tower stands in it
            P, fit = ring(x, z, gate, y, o, seed, miss, chord - 3.4 if rise else r0 * .24 - 4.2)
            got.append((inway(P) + (0 if mouth(P)[1] > 3.6 else 9) if rise else 0., len(got), side, P, fit))
            if got[-1][0] < .5: break
        _, _, side, P, fit = min(got, key=lambda q: q[:2])
        if rise: rampart.levels(P, want, y)
        if not rise or max(abs(q['y'] - want(q['x'], q['z'])) for q in P) < 3.2: break
    # the ground: level within, and under it a rock or a bank
    rock = crag.Rock(P, seed, *((2 if drop < 10 else 3, (3.6, min(9., 2.5 + drop * .55)), (1.6, 3.6)) if not bank else (0, (3., 4.), (1., 2.))), slope=1.1 if not bank else .62)
    E = rampart.ends(P)
    d, foot = rock.off(isle.x, isle.z)
    import south_city as city
    within = city.poly(isle.x, isle.z, E)
    d = np.where(within, -np.abs(d), d)
    KEEPS = str(rng.choice(o['keep']))
    along = strip - 7.5 if strip > 14 else 0.                          # where on the line the stair is
    stair = c + f * chord + side * along
    def yard(px, pz):
        if not rise: return np.full(np.shape(px), y)
        v, u = far(px, pz), across(px, pz)
        ramp = y + rise * np.clip((chord + 4 - v) / 22, 0, 1)
        g = np.where((u > strip) & (v > chord - 20), ramp, np.where(v < chord - 1.1, y + rise, y))
        return np.where((np.abs(u - along) < 1.6) & (v > chord - 1.7) & (v < chord + 7.8), np.maximum(g, y + rise - 1. - np.maximum(0, v - chord) * .2 / .31), g)          # and ground under the stair (south_city.yard says why)
    H = rock.shape(isle.x, isle.z, isle.H, isle.kept > .5)
    flat = yard(isle.x, isle.z)
    near = ss(6., 2., -d) * (1 if not rise else ss(1.5, 4., np.abs(far(isle.x, isle.z) - chord)))
    isle.H = np.where(within & (d < -.6), flat + (np.clip(foot, y - .1, y + rise + .1) - flat) * near, H)          # a yard runs up or down to the feet of its walls where a step of theirs is a little early or late
    if bank:                                                           # and round the bank a dry ditch, as deep as a man
        n = (d > 7.5) & (d < 17)
        isle.H = np.where(n & (isle.kept < .5), isle.H - 1.5 * ss(8., 10.5, d) * ss(16.5, 14., d) * (isle.H > 3.), isle.H)
    gx = np.array([P[0]['x'], P[0]['z']])
    R = road_out(isle, gx, f, y, rng)
    isle.road([tuple(q) for q in R], 3.6, 'gravel', steep=.15, ya=y, edge=2.)
    isle.kept = np.maximum(isle.kept, (d < 1.) * 1.)
    isle.busy |= d < 3.
    p = isle.place('', 'castle', x, z, r=r0 + 8) if place is None else place
    lift = lambda px, pz: float(yard(np.array([float(px)]), np.array([float(pz)]))[0])          # as high as its floor lies
    # its houses: each where it has room, its door to the open middle, the keep farthest from the gate
    T = crag.Taken(x - r0 - 12, z - r0 - 12, x + r0 + 12, z + r0 + 12)
    inner = np.where(city.poly(T.x, T.z, E), np.abs(rock.off(T.x, T.z)[0]), -9.)          # metres in from the ring's foot
    for q in P:
        if q['k'] != 'length': T.add((q['x'], q['z'], crag.REACH.get(q['k'], 5.4) - .6))
    T.add(Line([tuple(gx), tuple(gx - f * 13)], 5.))
    if rise:
        ends = [c + f * chord - side * (r0 + 3), c + f * chord + side * strip, c + f * (chord - 17) + side * strip]
        ends[0] = next((c + f * chord - side * u for u in np.arange(r0 + 4, 5, -.5) if city.poly(*(np.array([v]) for v in c + f * chord - side * u), E)[0] and rock.off(*(np.array([v]) for v in c + f * chord - side * u))[0][0] > .1), ends[0])
        T.add(Line([tuple(q) for q in ends], 3.4)).add(Line([tuple(stair - f * 3.), tuple(stair + f * 10)], 5.6)).add(Line([tuple(c + side * (strip + 4) + f * (chord + 6)), tuple(c + side * (strip + 4) + f * (chord - 22))], 5.))
        T.add(Line([tuple(c + f * (chord + 9)), tuple(stair + f * 9.4), tuple(mouth(P)[0])], 3.4))          # from the gate to the stair's foot, and to the ramp's
    middle = c + f * (r0 * .24 if not rise else chord - 8.)
    T.add((*middle, 6.5 if size == 'great' else 5.0 if rise else 4.0))
    houses, ways, doors = {}, [], {}
    def set_(n, name, what, near, off, deep=1.2, high=None):
        """Finds where a house goes: near(px, pz): the lower the better; off: metres to its neighbours; deep: so far in from the ring."""
        q, best = kit.ROWS[n], None
        b, B = q['foot'], kit.building(w, n)
        wide, long, mx, mz = b['x1'] - b['x0'], b['z1'] - b['z0'], (b['x0'] + b['x1']) / 2, (b['z0'] + b['z1']) / 2          # as far as it really reaches: a porch is on one side only
        for turn in np.degrees(np.arctan2(f[0], f[1])) + np.array((0, 90, 180, 270)):
            for u in np.arange(-r0, r0 + .1, 1.5):
                for v in np.arange(-r0, r0 + .1, 1.5):
                    h = c + f * v + side * u
                    if np.hypot(*(h - c)) > r0 - min(wide, long) / 2: continue
                    face = np.array(spun(0, 1, np.radians(turn)))
                    mid = h + np.array(spun(mx, mz, np.radians(turn)))
                    m = middle if high is not False or not rise else c + f * (chord + 9)
                    see = float(face @ (m - h) / max(1., np.hypot(*(m - h))))          # whether its front looks at the middle
                    cost = near(h) - 7 * see
                    if best is not None and cost >= best[0]: continue
                    if see < .25: continue
                    if high is not None and rise and (far(*mid) + max(wide, long) / 2 > chord - 3 if high else far(*mid) - max(wide, long) / 2 < chord + 3): continue
                    k = deep_in(T.x, T.z, Box(*mid, wide + off, long + off, turn), 3.) > 0
                    if (T.d[k] > 0).any() or inner[k].min() < deep: continue
                    if any(T.d[deep_in(T.x, T.z, Box(*(h + np.array(spun(e['x'], e['z'], np.radians(turn))) + np.array(spun(0, 1.1, np.radians(turn + e['yaw'])))), 1.5, 1.8, turn + e['yaw']), 3.) > 0].max() > 0 for e in q.get('doors', []) if e['y'] < 1.): continue          # a metre and a half free before each door it has: the smithy of world 22 opened on the wall between the yards
                    best = (cost, h, float(turn))
        if best is None: return None
        _, h, turn = best
        p.house(B, float(h[0]), float(h[1]), turn, y=lift(*h), edge=1.6, what=what, name=name)
        T.add(Box(*(h + np.array(spun(mx, mz, np.radians(turn)))), wide + 1.2, long + 1.2, turn))
        door = h + np.array(spun(0, b['z1'] + 1.5, np.radians(turn)))
        ways.append([tuple(middle if high is not False or not rise else c + f * (chord + 9)), tuple(door)])
        T.add(Line(ways[-1], 2.6))
        for e in q.get('doors', []):                                   # and before every door it has: a stack of wood stood in the way of a stable's first stall
            at_, on = h + np.array(spun(e['x'], e['z'], np.radians(turn))), np.array(spun(0, 1, np.radians(turn + e['yaw'])))
            if e['y'] < 1.: T.add(Line([tuple(at_), tuple(at_ + on * 2.)], 2.2))
        houses[name] = (float(h[0]), float(h[1]), turn)
        doors[name] = (tuple(map(float, door)), bool(rise and far(*h) < chord))
        return h
    back = lambda k: lambda h: far(*h) * .5 * k + (abs(across(*h)) * .12 if not rise else -across(*h) * .3)          # in two yards on the ramp's side, so that the hall has the other
    for k, off, deep in ((KEEPS, 1.4, 1.6), ('city_keep_1', 1.2, 1.2), ('city_keep_1', .4, .3)):          # the keep before all else, closer to the wall if there is no other room
        if set_(k, 'keep', '', back(1), off, deep, True) is not None: break
    else: print('castle: no room for its keep')
    KEEPS = k
    rim = lambda h: float(np.interp(np.hypot(*(h - c)), (0, r0 - 8), (9, 0)))          # against the wall rather than out in the yard
    for n, what in (('hall', 'farmer'), ('chapel', ''), ('barracks', 'farmer'), ('stable', ''), ('smithy', 'smith')):
        if n not in o['houses']: continue
        for (off, deep, up_), k in [(t, k) for t in ((1.2, .8, True), (.5, .3, True), (.5, .3, None)) for k in ((1, 2) if size == 'great' else (2,)) if n == 'hall' or k == 1 or size != 'great'][:9 if n == 'hall' else 3]:          # the great hall, or the lesser one where that finds no room
            if set_(f'city_{n}_{k if n == "hall" else 1}', {'barracks': 'guards', 'smithy': 'castlesmith'}.get(n, n), what, (lambda h: rim(h) + far(*h) * .25) if n in ('hall', 'chapel') else (lambda h: rim(h) - far(*h) * .2), off, deep, {'hall': up_, 'chapel': up_}.get(n, False if size == 'great' else None)) is not None: break
    if 'hall' in o['houses'] and 'hall' not in houses: print('castle: no room for its hall')
    # what leans on the walls, the stair up to the walk, the wall of the higher yard
    S = rampart.sheds(w, isle, P, lambda px, pz, m: T.clear(px, pz, m), p, seed=seed)
    for k, sx, sz, *_ in S: T.add((sx, sz, 3.2))
    if not any(k == 'stair' for k, *_ in S): print('castle: no room for a stair to its walk')
    if rise:
        rampart.terrace(w, isle, [tuple(q) for q in ends], y + rise, p, gaps=[(*stair, 5.4)], seed=seed)
        kit.piece(w, isle, 'city_wardStair_1', *map(float, stair), y + rise, float(np.arctan2(f[0], f[1])), p)
    # the yard's ground, and what lies about in it
    ring_ = lambda X, Z: city.poly(X, Z, E) * 1.
    isle.paint('earth', ring_, .8)
    isle.paint('grass', lambda X, Z: ring_(X, Z) * (np.sin(X * .41 + seed) * np.sin(Z * .37 + 2 * seed) > .62), 1.2, .7)
    isle.paint('flags', Line([tuple(gx + f * 5), tuple(gx - f * 13), tuple(middle)], 3.6), .7)
    for q in ways: isle.paint('gravel', Line(q, 2.2), .7)
    isle.paint('flags', (*middle, 4.2), .7)
    later = []
    def free(m, near=None, tries=160):
        for _ in range(tries):
            t, e = rng.uniform(0, 6.28), r0 * np.sqrt(rng.random())
            q = c + e * np.array([np.cos(t), np.sin(t)]) if near is None else near + rng.uniform(-6, 6, 2)
            if T.clear(*q, m) and city.poly(np.array([q[0]]), np.array([q[1]]), E)[0] and rock.off(np.array([q[0]]), np.array([q[1]]))[0][0] > -99:
                T.add((*q, m))
                return float(q[0]), float(q[1])
    go = [(np.array(q[0], float), np.array(q[-1], float)) for q in ways] + ([(stair - f * 3, middle), (c + side * (strip - 3) + f * (chord - 21), middle), (stair + f * 9.4, np.array(mouth(P)[0])), (c + f * (chord + 9), stair + f * 7), (c + f * (chord + 9), gx)] if rise else [(gx, middle)])
    def off_ways(q):
        """Metres from there to the nearest way anybody goes over the yard."""
        return min(float(np.hypot(*(a + (b - a) * np.clip((q - a) @ (b - a) / max(1e-6, (b - a) @ (b - a)), 0, 1) - q))) for a, b in go)
    spots = []
    for _ in range(2):                                                 # the well and a tree by the yard's middle, where nobody has to go round them
        spots.append(max((middle + 3.6 * np.array([np.cos(t), np.sin(t)]) for t in np.arange(0, 6.28, .2)), key=lambda q: min(off_ways(q), *(np.hypot(*(q - o)) - 1. for o in spots), 9.)))
    later.append(('city_well_1', *spots[0]))
    if size != 'small': later.append(('city_fireBasket_1', *max((middle + 4.4 * np.array([np.cos(t), np.sin(t)]) for t in np.arange(0, 6.28, .2)), key=lambda q: min(off_ways(q), *(np.hypot(*(q - o)) - 1. for o in spots), 2.2))))          # light in the yard by night: fire in iron by its middle,
    for k in ('hall', 'keep'):                                         # and a lantern by the doors one goes to
        if k not in houses: continue
        on = np.array(spun(1, 0, np.radians(houses[k][2])))
        for u in (1.9, -1.9, 2.6, -2.6):
            q = np.array(doors[k][0]) + on * u
            if min(off_ways(q), 9.) > .8 and not any(np.hypot(*(q - o[1:3])) < 1.6 for o in later) and city.poly(np.array([q[0]]), np.array([q[1]]), E)[0]:
                later.append(('city_lampPost_1', *q))
                T.add((*q, .9))
                break
    p.put(str(rng.choice(('elm_1', 'elm_2'))), *map(float, spots[1]), float(rng.uniform(0, 360)), float(rng.uniform(.5, .66)))
    p.focus = tuple(map(float, middle))
    p.reach = [[round(min(q[k] for q in P) + 6, 1) for k in 'xz'], [round(max(q[k] for q in P) - 6, 1) for k in 'xz']]          # both yards and what joins them: the stair and the ramp may lie farther out than any house, and then nobody of the lower yard came home
    if rise:                                                           # what a yard is used for, along the wall that holds up the higher one
        along_wall = [u for u in np.arange(-r0 + 4, strip - 1, 3.4) if abs(u - along) > 5.4 and T.clear(*(c + f * (chord + 2.7) + side * u), .9) and off_ways(c + f * (chord + 1.) + side * u) > 2.2]
        for u, n in zip(rng.permutation(along_wall), ('city_spearRack_1', 'woodpile', 'city_saddleRail_1', 'city_casks_2', 'city_crates_1', 'bench', 'city_bales_2')):
            q, t = c + f * (chord + 1.05) + side * u, float(np.arctan2(f[0], f[1]))
            if n.startswith('city_'): later.append((n, float(q[0]), float(q[1]), t))
            else: p.put(n, float(q[0]), float(q[1]), np.degrees(t))
    q = next((q for q in (free(1.7) for _ in range(6)) if q and min(abs(lift(*q) - y), abs(lift(*q) - y - rise)) < .02), None)          # not on the ramp
    if q: later.append(('city_butt_1', *q, float(np.arctan2(middle[0] - q[0], middle[1] - q[1]))))
    for n, m in (('hayHeap', 1.6), ('city_wagon_1', 2.2), ('woodpile', 1.3), ('barrel', .8), ('crate', .8), ('city_woodStack_1', 1.5), ('sackPile', .9), ('city_trough_1', 1.4), ('barrel2', .8), ('scarecrow', 1.6), ('hideShield', 1.4), ('grindstone', 1.), ('city_plot_1', 2.4), ('bush_2', 1.2), ('wildHerbs_1', 1.)):
        q = free(m, np.array(houses['stable'][:2]) if n in ('hayHeap', 'city_trough_1', 'city_wagon_1') and 'stable' in houses else None)
        if not q: continue
        if n.startswith('city_'): later.append((n, *q))
        else: p.put(n, *q, float(rng.uniform(0, 360)))
    faces = 0
    if not bank:
        Q = crag.Taken(x - r0 - 45, z - r0 - 45, x + r0 + 45, z + r0 + 45)
        Q.add(Line([tuple(q) for q in R], 6.6))
        for B, hx, hz, _, t, _, _ in isle.lots: Q.add(Box(hx, hz, B['w'], B['d'], np.degrees(t)))
        faces = rock.dress(w, isle, lambda px, pz, m: Q.clear(px, pz, m) and isle.y(px, pz) > .6, p)
        crag.rooted(w)
    was = isle._stand
    def _stand():
        was()
        footings.cut(w, isle, p.lots)
        rampart.build(w, isle, P, p)
        rampart.rails(w, P)
        gw = [i for i, q in enumerate(P) if q['k'] == 'length']
        rampart.timber(w, P, [(P[i]['x'], P[i]['z']) for i in (gw[0], gw[-1])] if size != 'small' else [(P[gw[int(rng.integers(len(gw)))]]['x'], P[gw[0]]['z'])])
        for n, px, pz, *t in later:
            a = t[0] if t else float(rng.uniform(0, 6.28))
            kit.piece(w, isle, n, float(px), float(pz), None, a, p)
            kit.on_wheels(w, isle, n, float(px), float(pz), a)
        footings.lay(w, isle, p.lots)
        if 'keep' in houses and KEEPS == 'city_keepGreat_1':          # the lord's colours on it
            kx, kz, t = houses['keep']
            q = spun(0, 9.75, np.radians(t))
            w.row('city_keepBanner_1', yaw_row(np.radians(t)), (kx + q[0], lift(kx, kz) + 26.6, kz + q[1]))
    isle._stand = _stand
    # who is there
    t = rampart.yaw(P[0])
    m = spun(2.1, 4.4, t)
    if len(town.POOL['men']) > 3: town.guard(p, P[0]['x'] + m[0], P[0]['z'] + m[1], np.degrees(t))
    for k, b in enumerate(town.beats(P, 2)[:{'small': 1, 'middle': 2, 'great': 3}[size]]):
        if town.POOL['watch']: town.walker(p, b, 10., k == 0)
    for calling, woman, home in (('elder', False, 'keep'), ('farmer', True, 'hall'), ('smith', False, 'castlesmith'), ('farmer', False, 'guards'), ('weaver', True, 'keep')):
        if home in houses and len(town.POOL['women' if woman else 'men']) > 2: town.some(p, calling, woman, home=home)
    p.sound('castle', *map(float, middle), 40)
    isle.clear((x, z, r0 + 17))                                        # no tree so near the walls that somebody climbs in by it
    print(f'castle {size} {seed}: {len(P)} pieces, {[q["k"] for q in P if q["k"] != "length"]}, turned at most {fit[0]:.1f} degrees, {"a bank" if bank else str(faces) + " faces of rock"}, {y - base:+.1f} m, higher yard {rise}, {list(houses)}, {len(S)} at its walls')
    low = middle if not rise else c + f * (chord + 9)
    to_low = [tuple(map(float, q)) for q in (R[-1], *R[-2::-1], gx, gx - f * 12, low)]
    to_up = to_low if not rise else [*to_low, *(tuple(map(float, q)) for q in (stair + f * 9.4, stair + f * 6, stair - f * 2.6, middle))]
    walk = [[f'castle {name_}', [list(q) for q in [*(to_up if up_ else to_low), at]]] for name_, (at, up_) in doors.items()]
    if rise: walk.append(['castle ramp', [list(map(float, q)) for q in (low, *([stair + f * 9.4] if along > 0 else []), mouth(P)[0], c + side * (strip + 2.8) + f * (chord - 20), c + side * (strip - 3) + f * (chord - 21), middle)]])
    return dict(ways=walk, gate=tuple(map(float, gx)), road=tuple(map(float, R[-1])), keep=houses.get('keep'), base=y, ring=P, houses=houses)

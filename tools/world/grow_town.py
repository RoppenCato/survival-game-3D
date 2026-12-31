"""A town out of a number, on whatever ground there is (Floyd, for Angus, GD, 2026-12-31; Robin: "So that they can be generated well with new worlds also").
    import grow_town; p = grow_town.town(isle, x, z, seed, size)          size: middle (some forty houses within a palisade) or great (a stone wall, and a castle over it); the same number gives the same town. new.py calls it.
What it is like, as Steinborg is: a road comes along between low houses, a well and a carrier's wagon to the gate; the great street bends up from there to the market, so that one never sees all of it, and on to the upper gate; lanes go across the
slope, one lies along the wall; tall houses with signs stand on the market and the great street, low ones in the lanes; the castle stands uphill and looks down on it. Houses: suburb.houses; yards: yards.py; what hangs on the walls: dressing.py;
the wall: south_wall.py; the castle: grow_castle.py. It looks itself over at the end (whole): the ring closes, every door and gate can be walked to from the market. All numbers are mine. How: docs/state/south.md, "A town out of a number"."""
import numpy as np
from water import *
import footings, south_kit as kit, south_wall as rampart, south_town as town, suburb, dressing, grow, grow_castle, yards as farmyards

NEEDS = {'middle': 74, 'great': 104}          # metres from its middle that it takes, the houses before the gate not counted
SIZES = {'middle': dict(ring=(47., 52.), wall='pale', castle=None, market=(12.5, 9.5), stalls=5, rows=(-.46, .02, .48), wide=5., outside=9, folk=14, fields=(4, 6), least=30),
         'great': dict(ring=(57., 61.), wall='stone', castle='middle', market=(15., 11.5), stalls=8, rows=(-.60, -.24, .16, .54), wide=5.6, outside=13, folk=22, fields=(4, 6), least=44)}
TALL = ('city_tall_1', 'city_merchant_1', 'city_narrow_1', 'city_shoemaker_1', 'city_broad_1', 'city_baker_1', 'city_tall_1', 'city_narrow_4', 'city_comber_1', 'city_merchant_1', 'city_narrow_2', 'city_warehouse_1')      # two houses of three with an upper floor
LOW = ('city_narrow_2', 'city_poor_1', 'city_weaver_1', 'city_narrow_3', 'city_cooper_1', 'city_poor_2', 'city_narrow_1', 'city_tall_1', 'city_potter_1', 'city_broad_1', 'city_dyer_1', 'city_narrow_4', 'city_shed_1', 'city_bath_1', 'city_poor_1', 'city_broad_2')
unit = lambda t: np.array([np.cos(t), np.sin(t)])
turned = lambda d: float(np.degrees(np.arctan2(d[0], d[1])))          # how something is turned that looks along d


def lie(isle, x, z, r):
    """The land about there as a slope: how high its middle lies, how it rises (east, south), and how far it strays from that on the whole."""
    m = np.hypot(isle.x - x, isle.z - z) < r
    A = np.stack([np.ones(m.sum()), isle.x[m] - x, isle.z[m] - z], 1)
    c, *_ = np.linalg.lstsq(A, isle.H[m], rcond=None)
    return float(c[0]), c[1:], float(np.abs(A @ c - isle.H[m]).mean()), float(isle.H[m].min())


def ground(isle, x, z, S, r):
    """Where the town's middle goes, which way is uphill, and where the castle goes if there is one: they lie side by side about (x, z), the castle on the higher ground, both of them dry."""
    ring, C = float(np.mean(S['ring'])), S['castle']
    r0 = float(np.mean(grow_castle.SIZES[C]['r'])) if C else 0.
    apart = ring + r0 + 27. if C else 0.
    best = None
    _, up, _, _ = lie(isle, x, z, ring + r0)
    to = np.arctan2(up[1], up[0])
    for t in to + np.linspace(-np.pi, np.pi, 24, endpoint=False) * (1. if C else 0.):
        a = np.array([x, z]) - unit(t) * apart * .36
        b = a + unit(t) * apart
        y, g, off, low = lie(isle, *a, ring + 8)
        cost = off * 1.2 + 26 * max(0., np.hypot(*g) - .10) + 40 * (low < 1.6) + 6 * (isle.kept[np.hypot(isle.x - a[0], isle.z - a[1]) < ring] > .5).mean()
        if C:
            yc, _, _, lc = lie(isle, *b, r0 + 15)
            cost += 40 * (lc < 1.4) - .32 * np.clip(yc - y, -6, 14)
        cost += float(r.uniform(0, .5))
        if best is None or cost < best[0]: best = (cost, a, t, b)
        if not C: break
    return best[1:]


def taken(isle, by):
    """Where something stands or goes on that island, its roads and a stretch round every house (by: metres, both sides together)."""
    m = isle.busy | (isle.kept > .3)
    for P, wide, *_ in isle.roads: m |= near_line(isle.x, isle.z, np.asarray(P)[::2], 9.)[0] < wide / 2 + 1.6
    for B, x, z, _, a, *_ in isle.lots: m |= deep_in(isle.x, isle.z, Box(x, z, B['w'] + by, B['d'] + by, float(np.degrees(a))), 4.) > 0
    return m


def gardens(isle, c, R, r, down):
    """The kitchen gardens before the wall on the side the town comes in by: two to four side by side behind wattle, beds of kale, beans and peas in every one, the gate toward the town. [(corners from the gate's side round, [(bed, x, z, yaw)])]"""
    out, X, Z, shut = [], isle.x, isle.z, taken(isle, 5.)
    for _ in range(60):
        if len(out) >= 8: break
        h, d = r.uniform(-1.25, 1.25), r.uniform(R + 19, R + 34)
        o = np.array(spun(*unit(down), h))
        m, a = c + o * d, float(np.arctan2(-o[0], -o[1])) + float(r.normal() * .12)          # they look at the town
        W, k = [], int(r.integers(2, 5))
        for i in range(k): W.append(2 * 2.5 + 1.3 if r.random() < .6 else 3 * 2.5 + 1.8)
        while W:
            wide = sum(W)
            q = isle._win(*m, 24)
            on = deep_in(X[q], Z[q], Box(*map(float, m), wide + 2.4, 7.6, float(np.degrees(a))), 4.) > 0
            if on.any() and not shut[q][on].any() and np.ptp(isle.H[q][on]) < 2.2 and isle.H[q][on].min() > 1.5 and isle.C[q][on].min() > 6: break
            W.pop()
        if len(W) < 2: continue
        isle.busy[q] |= on
        shut[q] |= on
        at = lambda u, v: tuple(map(float, m + np.array(spun(u, v, a))))
        u = -wide / 2
        for b in W:
            deep = float(r.uniform(-.3, .3))
            isle.paint('earth', Box(*at(u + b / 2, 0), b - .9, 4.2, float(np.degrees(a))), 1., .6)
            L = [(str(r.choice(('city_plot_1', 'city_plot_2', 'city_plot_3', 'kitchenPlot'))), *at(u + .75 + 1.25 + i * 2.55, -.25 + float(r.uniform(-.15, .15))), a + np.pi * int(r.integers(2))) for i in range(int((b - 1.) / 2.5))]
            out.append(([at(u, 2.6), at(u + b, 2.6), at(u + b, -2.6 + deep), at(u, -2.6 + deep), at(u, 2.6)], L))
            u += b
    return out


def country(isle, c, R, r, many, seed):
    """The land a town lives of, between its wall and the woods: fields of two to four strips side by side along the slope, one of them often lying in hay, a hedgerow or a rail round some; single oaks, elms and birches let stand
    for their shade, in twos and threes farther out, thorn and hazel by them; and the woods come toward it with bays and tongues, never in a line. Only what lies nearer than 14 m to the wall is kept bare."""
    X, Z = isle.x, isle.z
    shut = taken(isle, 8.) | (np.hypot(X - c[0], Z - c[1]) < R + 11)
    gz, gx = np.gradient(blur(isle.H, 5 / isle.step), isle.step)
    cell = lambda x, z: (int((z - isle.z0) / isle.step), int((x - isle.x0) / isle.step))
    inland = lambda x, z, m: m * isle.step < z - isle.z0 < (X.shape[0] - m) * isle.step and m * isle.step < x - isle.x0 < (X.shape[1] - m) * isle.step
    fields = 0
    for n in range(int(r.integers(many[0], many[1] + 1))):
        k = int(r.choice((2, 3, 3, 4)))
        W, L = [float(r.uniform(7.5, 10.5)) for _ in range(k)], float(r.uniform(22, 32))
        for less in (1., .8, .62):
            best = None
            for _ in range(260):
                t, d = r.uniform(0, 2 * np.pi), r.uniform(R + 24, R + 72)
                x, z = c + unit(t) * d
                if not inland(x, z, 14): continue
                j, i = cell(x, z)
                if shut[j, i]: continue
                steep = float(np.hypot(gx[j, i], gz[j, i]))
                a = float(np.degrees(np.arctan2(gx[j, i], gz[j, i]))) + 90 if steep > .04 else float(np.degrees(np.arctan2(*(c - (x, z))))) + float(r.uniform(-20, 20))
                q = isle._win(x, z, 30)
                m = deep_in(X[q], Z[q], Box(x, z, sum(W) * less + 1.2 * k + 5, L * less + 5, a), 4.) > 0
                if not m.any() or shut[q][m].any() or isle.C[q][m].min() < 9 or isle.H[q][m].min() < 1.8: continue
                cost = steep * 40 + np.ptp(isle.H[q][m]) * .8 + (d - R) * .03 + float(r.uniform(0, 1.5))
                if best is None or cost < best[0]: best = (cost, x, z, a)
            if best: break
        if not best: continue
        _, x, z, a = best
        wide, u = sum(W) * less + 1.2 * (k - 1), -(sum(W) * less + 1.2 * (k - 1)) / 2
        hay = int(r.integers(k)) if r.random() < .75 else -1
        for i, b in enumerate(W):
            o = spun(u + b * less / 2, float(r.uniform(-1.4, 1.4)), np.radians(a))
            isle.field(float(x + o[0]), float(z + o[1]), round(b * less, 1), round(L * less, 1), 'hay' if i == hay else 'plough', a)
            u += b * less + 1.2
        q = isle._win(x, z, 34)
        shut[q] |= deep_in(X[q], Z[q], Box(x, z, wide + 6, L * less + 6, a), 5.) > 0
        fields += 1
        at = lambda u, v: tuple(np.add((x, z), spun(u, v, np.radians(a))))
        e, f = wide / 2 + 1.9, L * less / 2 + 2.2
        if n % 3 == 1: isle.fence([at(-e, -f), at(e, -f), at(e, f), at(-e, f)], gaps=[(*at(0, f), 3.4)])
        elif n % 3 == 0:                                                 # thorn and hazel shoulder to shoulder on the two sides away from the town, here and there a tree let grow
            s = max((-1, 1), key=lambda s: np.hypot(*(np.array(at(s * e, 0)) - c)))
            v = max((-1, 1), key=lambda v: np.hypot(*(np.array(at(0, v * f)) - c)))
            for hx, hz in along(np.array([at(-s * e * .5, v * f), at(s * e, v * f), at(s * e, -v * f)], float), 1.05)[:, :2]:
                hx, hz = hx + r.normal() * .22, hz + r.normal() * .22
                if not inland(hx, hz, 4) or isle.H[cell(hx, hz)] < 1. or r.random() < .08: continue
                tree = r.random() < .05
                isle.put(str(r.choice(('elm_1', 'oak_1', 'birch_2') if tree else ('bush_1', 'bush_2', 'bush_3'))), float(hx), float(hz), float(r.uniform(0, 360)), float(r.uniform(.6, .85) if tree else r.uniform(1.1, 1.55)))
    had, bushes = [], 0
    for _ in range(900):                                               # the trees by themselves, fewer near the wall
        if len(had) >= 26: break
        t, d = r.uniform(0, 2 * np.pi), R + 16 + 62 * np.sqrt(r.random())
        x, z = c + unit(t) * d
        if not inland(x, z, 6) or any(np.hypot(x - q[0], z - q[1]) < 13 for q in had): continue
        j, i = cell(x, z)
        if shut[isle._win(x, z, 2.5)].any() or isle.C[j, i] < 7 or isle.H[j, i] < 1.4 or np.hypot(gx[j, i], gz[j, i]) > .5: continue
        had.append((x, z))
        birch = r.random() < .4
        for m in range(int(r.integers(2, 4)) if birch else 1):
            b = np.array([x, z]) + (r.normal(size=2) * 1.9 if m else 0)
            if m and shut[isle._win(*b, 1.2)].any(): continue
            isle.put(str(r.choice(('birch_1', 'birch_2', 'birch_3') if birch else ('oak_1', 'oak_2', 'elm_1', 'elm_2', 'elm_3'))), float(b[0]), float(b[1]), float(r.uniform(0, 360)), float(r.uniform(.82, 1.12)))
        for _ in range(int(r.integers(0, 4))):
            b = np.array([x, z]) + unit(r.uniform(0, 6.28)) * r.uniform(2.2, 5.5)
            if shut[isle._win(*b, 1.)].any(): continue
            isle.put(str(r.choice(('bush_1', 'bush_2', 'bush_3'))), float(b[0]), float(b[1]), float(r.uniform(0, 360)), float(r.uniform(.9, 1.45)))
            bushes += 1
    isle.sparse.append(lambda x, z: .08 + .92 * ss(24, 74, np.hypot(x - c[0], z - c[1]) - R + 34 * noise(x, z, 46, seed * 7 + 5)))
    return f'{fields} fields, {len(had)} trees and {bushes} bushes by themselves'


def smooth(isle, c, R):
    """The ground a town stands on: the slope it had, no steeper than one goes with a cart, half of its humps gone; round the ring it runs out into the land."""
    y, g, _, _ = lie(isle, *c, R + 4)
    s = np.hypot(*g)
    g = g * min(1., .15 / max(1e-6, s))
    d = np.hypot(isle.x - c[0], isle.z - c[1])
    plane = np.maximum(y + g[0] * (isle.x - c[0]) + g[1] * (isle.z - c[1]), 2.4)
    H = plane + .35 * (blur(isle.H, max(1, 5 / isle.step)) - plane)
    isle.H = isle.H + (H - isle.H) * ss(R + 24, R + 3, d) * (1 - isle.kept)


# ---------------------------------------------------------------- the ring

def stone(isle, c, R, gate, others, seed):
    """A wall of stone round it, laid over and over with other measures until its end meets its beginning. others: headings of its lesser gates."""
    low, best = blur(isle.H, max(1, 6 / isle.step)), None
    at = lambda x, z: float(isle._at(low, np.array([x]), np.array([z]))[0])
    for t in range(90):
        rng = np.random.default_rng([seed, t])
        L = grow_castle.outline(*c, gate, R + rng.uniform(-1.5, 1.5) + (t > 40) * 1.5, rng)
        doors = [np.degrees((q - gate) % (2 * np.pi)) for q in others]
        a = np.arange(22, 350, 360 * 46. / (2 * np.pi * R)) + rng.uniform(-3, 3)
        a = [q for q in a if min(abs(q - e) for e in doors) > 15]
        K = [(*L[int(round(q / 3)) % 120], str(rng.choice(('drum', 'half', 'cone', 'half', 'roofed', 'drum')))) for q in a] + [(*L[int(round(q / 3)) % 120], 'saddle') for q in doors]
        try: P = rampart.even(rampart.follow(L, K, at, 1, 'gate', y=at(*L[0]), closed=True, plain=3, seed=seed + t))
        except (StopIteration, IndexError): continue
        gap, turn, stretch = P[0].get('miss', (9, 9, 9))
        top = P[-1]['y'] + rampart.STEP * max(0, P[-1]['step'])
        off = max(abs(q['y'] - at(q['x'], q['z'])) for q in P)
        cost = gap * 20 + max(0, turn - 2.) + max(0, stretch - .25) * 6 + abs(top - P[0]['y']) * 3 + max(0, off - 1.6) * 2 + 9 * (sum(q['k'] == 'saddle' for q in P) < len(others))
        if best is None or cost < best[0]: best = (cost, P, (gap, turn, stretch, off))
        if cost < .5: break
    return best[1], best[2]


def under(isle, P):
    """The ground under the wall is as high as its foot (as south_raids.vestrey does it)."""
    for q in P:
        half = rampart.SPAN.get(q['k'], 6.) / 2
        a = isle._win(q['x'], q['z'], half + 5)
        cs, sn = np.cos(q['h']), np.sin(q['h'])
        u, v = (isle.x[a] - q['x']) * cs + (isle.z[a] - q['z']) * sn, -(isle.x[a] - q['x']) * sn + (isle.z[a] - q['z']) * cs
        f = (np.abs(u) <= half + .3) & (np.abs(v) < (3.1 if q['k'] == 'length' else 5.2))
        y = q['y'] + (rampart.STEP * np.clip(q['step'] * u / 6 + .5, 0, 1) if q['step'] else 0.) - .1
        isle.H[a], isle.kept[a] = np.where(f, y, isle.H[a]), np.where(f, 1, isle.kept[a])
        isle.busy[a] |= f | ((np.abs(u) <= half + .3) & (np.abs(v) < 5.))


def pale(isle, c, R, gates, rng):
    """A palisade: its line, and its pieces in lengths of about three metres between one gate and the next: (shape, x, z, turn, how much longer, half its length)."""
    L = grow_castle.outline(*c, gates[0], R, rng)
    L = np.vstack([along(np.vstack([L, L[:1]]), .5)[:, :2]])
    far = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(L, axis=0).T))])
    on = lambda t: np.array([np.interp(t % far[-1], far, L[:, 0]), np.interp(t % far[-1], far, L[:, 1])])
    G = sorted(float(far[int(np.argmax((L - c) @ unit(g) / np.hypot(*(L - c).T)))]) for g in gates)
    out, doors = [], []
    for g, h in zip(G, G[1:] + [G[0] + far[-1]]):
        e = on(g + 2.8) - on(g - 2.8)
        o = np.array([e[1], -e[0]]) / np.hypot(*e)
        o = o if o @ (on(g) - c) > 0 else -o
        doors.append((on(g), o))
        a, b = g + 2.78, h - 2.78
        n = max(1, int(round((b - a) / 3.)))
        S = np.linspace(a, b, n + 1)
        for s, t in zip(S, S[1:]):
            p, q = on(s), on(t)
            v = np.array([(q - p)[1], -(q - p)[0]])
            v = v if v @ ((p + q) / 2 - c) > 0 else -v
            out.append((f'city_pale_{rng.integers(1, 4)}', *(p + q) / 2, float(np.arctan2(*v)), float(np.hypot(*(q - p)) / 3.), float(np.hypot(*(q - p)) / 2)))
    return L, out, doors


# ---------------------------------------------------------------- all of it

def castle_over(isle, c, C, size, seed, gate_to, place):
    """The castle uphill, its gate toward the town, and its way down led to the town's upper gate: straight out first, then in a bend (grow_castle.road_out goes where it falls most gently, which here was into the houses)."""
    way = []
    def road_out(isle_, g, o, y, rng):
        e = np.array(gate_to, float)
        v = (e - c) / np.hypot(*(e - c))
        side = np.array([-o[1], o[0]]) * (1 if rng.random() < .5 else -1)
        P = [g + o * 2, g + o * 9, (g + o * 9) * .62 + (e + v * 8) * .38 + side * 4, (g + o * 9) * .25 + (e + v * 8) * .75 + side * 2.5, e + v * 6]
        way.extend(P)
        return P
    was, grow_castle.road_out = grow_castle.road_out, road_out
    try: return grow_castle.castle(isle, *C, seed, size, place)
    finally: grow_castle.road_out = was


def town(isle, x, z, seed, size='middle', place=None):
    """Lets a town grow about (x, z). isle: an island whose land is shaped and has no wild yet. place: one that is there already, or None. Gives the place; place.told says what came of it."""
    S, w = SIZES[size], isle.w
    r = np.random.default_rng([int(seed), 977])
    g = grow.Ground(isle, x, z, NEEDS[size])
    c, t, C = ground(isle, x, z, S, r)
    R = float(r.uniform(*S['ring']))
    u = unit(t)                                                       # uphill
    v = np.array([-u[1], u[0]])
    p = place or isle.place(grow.name_of(w, r, g.sea), 'town', float(c[0]), float(c[1]), r=R + 16)
    down = t + np.pi                                                  # the great gate looks down the slope, toward the water if that is not uphill
    if g.sea:
        q = (np.arctan2(g.to[1], g.to[0]) - down + np.pi) % (2 * np.pi) - np.pi
        down += np.clip(q, -.7, .7)
    down += float(r.uniform(-.2, .2))
    side = t + (1 if r.random() < .5 else -1) * float(r.uniform(1.35, 1.7))
    up = t if S['castle'] else t + float(r.uniform(-.25, .25))
    smooth(isle, c, R)
    was, notes = isle._stand, []
    if S['castle']:                                                    # first of all: it needs its ground whole
        hold = isle.place('', 'castle', float(C[0]), float(C[1]), r=float(np.mean(grow_castle.SIZES[S['castle']]['r'])) + 8)
        keep_xz, hold.x, hold.z = (hold.x, hold.z), float(c[0]), float(c[1])          # (its gate looks where its place lies, if that is not where it stands)
        got = castle_over(isle, c, C, S['castle'], int(seed) * 7 + 3, c + unit(up) * R, hold)
        hold.x, hold.z = keep_xz
        notes.append('a castle over it')

    # ---- the ring
    if S['wall'] == 'stone':
        P, fit = stone(isle, c, R, down, [up, side], int(seed) * 13 + 5)
        under(isle, P)
        line = rampart.ends(P)
        gates = [(np.array([q['x'], q['z']]), np.array([np.sin(rampart.yaw(q)), np.cos(rampart.yaw(q))]), q['y'], 4.6 if q['k'] == 'gate' else 3.) for q in P if q['k'] in ('gate', 'saddle')]
        heads = np.array([np.arctan2(*(q[0] - c)[::-1]) for q in gates])
        near_ = lambda a: gates[int(np.argmin(np.abs(np.angle(np.exp(1j * (heads - a))))))]
        G, U, E = gates[0], near_(up), near_(side)
        ok_ring = fit[0] < .06
        notes.append(f'{len(P)} pieces of wall, it closes within {fit[0]:.2f} m, a tower turned {fit[1]:.1f} degrees at most')
    else:
        line, pales, doors = pale(isle, c, R, [down, side, up], r)
        near_ = lambda a: min(doors, key=lambda q: abs(np.angle(np.exp(1j * (np.arctan2(*(q[0] - c)[::-1]) - a)))))
        G, U, E = ((*q, isle.y(*q[0]), 3.4) for q in (near_(down), near_(up), near_(side)))
        isle.busy |= near_line(isle.x, isle.z, np.vstack([line, line[:1]]), 6.)[0] < 2.2
        ok_ring = True
        notes.append(f'{len(pales)} lengths of palisade')
    closed = np.vstack([line, line[:1]])

    # ---- the market and the streets
    a_, b_ = S['market']
    M = c + u * float(r.uniform(-1, 4)) + v * float(r.uniform(-.10, .10)) * R
    oval = np.array([M + v * np.cos(k) * a_ * (1 + .07 * np.sin(3 * k)) + u * np.sin(k) * b_ for k in np.linspace(0, 2 * np.pi, 40, endpoint=False)])
    square = lambda X, Z, e=0.: (((X - M[0]) * v[0] + (Z - M[1]) * v[1]) / (a_ + e)) ** 2 + (((X - M[0]) * u[0] + (Z - M[1]) * u[1]) / (b_ + e)) ** 2
    yM = isle.level(lambda X, Z: (square(X, Z, .8) < 1) * 1., None, 3., keep=True)
    isle.busy |= square(isle.x, isle.z) < 1
    isle.paint('cobble', lambda X, Z: (square(X, Z, .5) < 1) * 1., 1.4)
    p.focus = tuple(map(float, M))
    k = 1 if r.random() < .5 else -1
    streets, laid = {}, []
    def street(name, P, wide, kind, **o):
        isle.road([tuple(map(float, q)) for q in P], wide, kind, edge=1.6, **{'steep': .17, **o})
        streets[name] = (np.array(P, float), wide)
        laid.append(isle.roads[-1][0])
    inn = lambda q, m: q[0] - q[1] * m
    m1 = M - u * b_ * .2
    mid = (inn(G, 10) + M) / 2 + v * k * R * .17
    street('great', [inn(G, -7), inn(G, 0), inn(G, 9), mid, M - u * (b_ - 2) + v * k * 2, m1], S['wide'], 'cobble', ya=G[2])
    top = (inn(U, 9) + M) / 2 - v * k * R * .15
    street('high', [m1, M + u * (b_ - 2) - v * k * 2, top, inn(U, 9), inn(U, 0), inn(U, -7)], S['wide'] - .8, 'cobble', yb=U[2])
    def across(a0, name):
        """A lane across the slope, bent as the slope is, from the lane along the wall to that on the other side."""
        on = lambda b: c + u * (a0 * R - (b / R) ** 2 * 9.) + v * b
        half = [next(b for b in np.arange(8, R + 20, .5) if not within(*[np.array([o]) for o in on(k_ * b)], Q)[0]) for k_ in (-1, 1)]          # as far as the lane along the wall
        if abs(a0) < .1: return [[M + v * k_ * a_ * .5, M + v * k_ * (a_ + 6), on(k_ * b) + u * 2.] for k_, b in zip((-1, 1), half)]
        return [[on(b) + u * float(r.uniform(-.8, .8)) * (abs(b) > 9) for b in np.linspace(-half[0], half[1], 7)]]
    far = np.hypot(*(line - c).T)                                       # along the wall on its inside, so that whoever defends it gets there
    Q = c + (line - c) * ((far - (6.6 if S['wall'] == 'stone' else 4.2)) / far)[:, None]
    for _ in range(4): Q = (np.roll(Q, 1, 0) + Q * 2 + np.roll(Q, -1, 0)) / 4
    Q = Q[::max(1, len(Q) // 40)]
    street('wall', np.vstack([Q, Q[:1]]), 2.6, 'earth')
    for n, a0 in enumerate(S['rows']):
        for m, P_ in enumerate(across(a0, n)):
            if abs(a0) < .1 and unit(side) @ (P_[-1] - M) > 0: continue          # the side street goes there
            street(f'lane{n}{"ab"[m]}', P_, 3.4, 'gravel' if abs(a0) < .1 else 'earth')
    e = inn(E, 9)
    street('side', [inn(E, -7), inn(E, 0), e, e * .5 + (M + (e - M) / np.hypot(*(e - M)) * (a_ + 1)) * .5 + v * 2, M + (e - M) / np.hypot(*(e - M)) * (a_ - 2)], 3.6, 'gravel', ya=E[2])

    # ---- the houses: the great ones first
    def by_square(kind, name, what, zone='market', more=0., where=None):
        """One house on the market, its front to it, where there is room; where: the heading from the market it should lie in."""
        w_, d_ = kit.size(kind)
        best = None
        for h in np.linspace(0, 2 * np.pi, 48, endpoint=False) + r.uniform(0, .1):
            o = v * np.cos(h) + u * np.sin(h)
            q = M + v * np.cos(h) * (a_ + 1. + more) + u * np.sin(h) * (b_ + 1. + more) + o * d_ / 2
            n = kit.clad(w, kind, float(q[0]), float(q[1]), zone)
            cost = abs(np.angle(np.exp(1j * (h - (where if where is not None else h))))) + r.uniform(0, .6)
            if (best is None or cost < best[0]) and p.free(n, float(q[0]), float(q[1]), turned(M - q), gap=.4, steep=2.8, dry=1.4): best = (cost, n, q)
        if best is None: return None
        _, n, q = best
        p.house(n, float(q[0]), float(q[1]), turned(M - q) + float(r.uniform(-3, 3)), edge=2.6, name=name, what=what, kit=kind, street='market')
        return p.lots[-1]
    inn_ = by_square('city_inn_1', 'inn', 'merchant', where=-1.57) or by_square('city_broad_2', 'inn', 'merchant')
    church = by_square('city_oldChurch_1' if size == 'great' else 'city_chapel_1', 'church', '', zone='town', more=2., where=1.57) or by_square('city_chapel_1', 'church', '', zone='town', more=3.)
    rows = []
    way = lambda P: along(np.array(P, float), 1.)[:, :2]
    ring = np.vstack([oval, oval[:1]])
    rows += suburb.houses(p, ring, TALL, r, 'market', wide=1., sides=(1, -1), back=(.3, .9), gap=(.4, 1.2), yard=(1.5, 4.), start=0., zone='market', off=int(r.integers(12)), cls='merchant', step_=.35)
    for name, z_, back in (('great', 'market', (.4, 1.2)), ('high', 'castle' if S['castle'] else 'market', (.4, 1.2))):
        P_ = streets[name][0]
        rows += suburb.houses(p, P_[1:] if name == 'great' else P_[:-1], TALL, r, name, wide=streets[name][1], back=back, gap=(.4, 1.8), yard=(2.5, 5.), zone=z_, off=int(r.integers(12)), cls='merchant', step_=.45)
    for n in ('side', *(q for q in streets if q.startswith('lane'))): rows += suburb.houses(p, streets[n][0][2:] if n == 'side' else streets[n][0], LOW, r, n, wide=streets[n][1], back=(.4, 1.6), gap=(.6, 2.6), yard=(2.5, 6.), zone='town', off=int(r.integers(16)), cls='weaver', step_=.6)
    rows += suburb.houses(p, streets['wall'][0], LOW, r, 'wall', wide=2.6, back=(.4, 1.6), gap=(1., 3.), yard=(4., 8.), zone='wall', off=int(r.integers(16)), cls='fisher', step_=.7)
    rows += between(p, streets, c, R, r)

    # ---- the market's own things
    later, stalls = [], []
    clear_ = lambda q, m, K=(): min(np.hypot(*(way(streets[n][0]) - q).T).min() - streets[n][1] / 2 for n in ('great', 'high')) > m and all(np.hypot(*(np.array(q) - o[:2])) > o[2] + m for o in K)
    had = [(*(M + v * -k * 4.2 + u * 1.), 1.6)]
    later.append(('city_marketCross_1', *had[0][:2], float(r.uniform(0, 6))))
    for h in np.linspace(0, 2 * np.pi, 60, endpoint=False) + r.uniform(0, 1):
        if len(stalls) >= S['stalls']: break
        o = v * np.cos(h) * a_ + u * np.sin(h) * b_
        q = M + o * (.60 if len(stalls) % 2 else .66)
        if not clear_(q, 1.9, had): continue
        had.append((*q, 2.1))
        stalls.append((float(q[0]), float(q[1]), turned(M - q) + float(r.uniform(-14, 14))))
        later.append((f'city_stall_{1 + (len(stalls) * 5 + int(seed)) % 8}', *q, np.radians(stalls[-1][2] + 180)))
    for n, size_, room in (('city_well_1', 1.4, .9), ('elm_1', .8, 1.), ('city_benchStone_1', .7, .3), ('city_benchStone_1', .7, .3), ('city_wagon_1', 2.2, .4), ('city_crates_1', 1., .2), ('city_trough_1', 1., .2), ('sackPile', .9, .2)):
        for _ in range(60):
            h, f = r.uniform(0, 2 * np.pi), r.uniform(.2, .86)
            q = M + (v * np.cos(h) * a_ + u * np.sin(h) * b_) * f
            if not clear_(q, size_ + room, had): continue
            had.append((*q, size_))
            if n.startswith('city_'): later.append((n, *q, float(r.uniform(0, 6.28))))
            else: p.put(n, float(q[0]), float(q[1]), float(r.uniform(0, 360)), .7 if n == 'elm_1' else 1.)
            break
    p.market = town_before(stalls, r)
    p.sound('market', *map(float, M), 30)
    if inn_: p.sound('inn', inn_[1], inn_[2], 14)
    if church: p.sound('church', church[1], church[2], 26)

    # ---- before the gate
    out = np.array(G[1])
    far = 62. if size == 'middle' else 78.
    if g.sea and g.sea < NEEDS[size] + 70:                             # down to the shore, if that is near
        s = G[0] + out * 14
        near_sea = min((s + unit(h) * d for h in np.linspace(0, 2 * np.pi, 40, endpoint=False) for d in np.arange(20, 130, 4.) if isle.y(*(s + unit(h) * d)) < .5 and unit(h) @ out > .2), key=lambda q: np.hypot(*(q - s)), default=None)
    else: near_sea = None
    if near_sea is not None: Z = [G[0] + out * 7, G[0] + out * 16, (G[0] + out * 16) * .5 + near_sea * .5 + np.array([-out[1], out[0]]) * 5 * k, near_sea]
    else:
        best = None
        for h in np.linspace(-.8, .8, 9):
            o = np.array(spun(*out, h))
            Z = [G[0] + out * 7, G[0] + out * 17, G[0] + out * 20 + o * far * .35, G[0] + out * 14 + o * far]
            y = [isle.y(*q) for q in Z]
            cost = np.abs(np.diff(y)).max() + 30 * (min(y) < 1.3) + abs(h)
            if best is None or cost < best[0]: best = (cost, Z)
        Z = best[1]
    isle.road([tuple(map(float, q)) for q in Z], 3.6, 'gravel', steep=.17, ya=G[2], edge=2.)
    streets['road'] = (np.array(Z, float), 3.6)
    if near_sea is not None and len(Z) > 3: grow.shore_front(p, g, r, dict(role='village', boats=(2, 3)), [tuple(map(float, q)) for q in Z])
    for q in (U, E) if not S['castle'] else (E,):
        o = np.array(q[1])
        isle.road([tuple(map(float, q[0] + o * m)) for m in (6, 16, 34)], 2.6, 'earth', steep=.2, ya=q[2], keep=False, worn=.8)
    outer = suburb.houses(p, Z[1:], suburb.CARTERS, r, 'road', wide=3.6, back=(.8, 2.4), gap=(1.4, 4.), yard=(6., 11.), wall=closed, start=8., zone='wall', cls='farmer')[:]
    if S['wall'] == 'stone': suburb.ditch(isle, closed, [(*q[0], 9.) for q in (G, U, E)], side=1 if outside_left(closed, c) else -1, dry=1.1)
    sd = np.array([-out[1], out[0]])
    waits = [*(('city_fireBasket_1', *q) for q in (((11.4, 3.5), (11.4, -3.5)) if S['wall'] == 'stone' else ((5.4, 3.4),))),          # fire in iron before the great gate, as at Steinborg: beyond the ditch, a step off the road
             ('city_well_1', 14, 5.2), ('city_wagon_1', 19, -5.6), ('city_trough_1', 15, -4.4), ('hayHeap', 22, -7.4), ('city_handcart_1', 12, 4.4)]
    for n, a, b in waits:
        q = G[0] + out * a + sd * b * k
        if isle.y(*q) < 1.3 or n != 'city_fireBasket_1' and isle.busy[isle._win(*q, 1)].any(): continue
        isle.busy[isle._win(*q, 1)] = True
        if n.startswith('city_'): later.append((n, *q, float(r.uniform(0, 6.28))))
        else: p.put(n, float(q[0]), float(q[1]), float(r.uniform(0, 360)))
    beds = gardens(isle, c, R, r, down)
    notes.append(country(isle, c, R, r, S['fields'], int(seed)))

    lost = whole(isle, p, M, closed, [G, U, E], S, ok_ring)[1]           # a house nobody comes to, for the slope before its door, is taken away again before anybody lives there
    for q in lost:
        for L in (p.lots, isle.lots): L[:] = [o for o in L if o is not q]

    # ---- who lives there
    lots = [q for q in p.lots if q[6].get('street')]
    F = [[lots[i]] for i in sorted(r.choice(len(lots), min(S['folk'], len(lots)), replace=False))] if lots else []
    grow.people(p, r, F)
    watch(w, p, r, G, P if S['wall'] == 'stone' else None)

    # ---- when the ground lies as it will
    clear = lambda X, Z: (square(X, Z, 1.5) < 1) | (near_line(X, Z, closed, 9.)[0] < 3.6)
    farmyards.dress(p, seed=int(seed) * 31 + 9, south=bool(w.about.get('warm', .5) > .35), stall=False, off=clear)
    lanes = [q for q in isle.roads if any(q[0] is q_ for q_ in laid)]          # drawn from the poorest to the best, so that the stones lie whole; a lane ends at the market's edge
    isle.roads[:] = [q for q in isle.roads if not any(q is o for o in lanes)]
    for P_, wide, kind, worn in sorted(lanes, key=lambda q: ('earth', 'gravel', 'cobble').index(q[2])):
        for q in [P_] if kind == 'cobble' else np.split(P_, np.flatnonzero(np.diff(square(P_[:, 0], P_[:, 1], -1.) > 1)) + 1):
            if len(q) > 2 and (kind == 'cobble' or square(*q[len(q) // 2][:2], -1.) > 1): isle.roads.append((q, wide, kind, worn))
    before = isle._stand
    met = lambda P_: np.array([(a, b, isle.y(a, b)) for a, b in along(np.array(P_, float), 1.)[:, :2]])
    def _stand():
        before()
        footings.cut(w, isle, p.lots)
        if S['wall'] == 'stone': rampart.build(w, isle, P, p, up=[tuple(inn(q, 4)) for q in (G, E)])
        else:
            for n, px, pz, a, long, half in pales:
                y = isle.y(px, pz)
                w.row(n, yaw_row(a, long), (px, y, pz))
                e_ = np.array(spun(1, 0, a)) * half
                w.walls.append([*np.round((px - e_[0], pz - e_[1], px + e_[0], pz + e_[1]), 3), .2, round(y + 3., 3), round(y - .9, 3), 0.])
            for q, o in doors: kit.piece(w, isle, 'city_paleGate_1', float(q[0]), float(q[1]), isle.y(*q), float(np.arctan2(*o)), p)
        for n, px, pz, a in later:
            kit.piece(w, isle, n, float(px), float(pz), None, float(a), p)
            kit.on_wheels(w, isle, n, float(px), float(pz), float(a))
        for Q_, L in beds:
            town_hurdle(w, isle, Q_, (float(np.hypot(*np.subtract(Q_[1], Q_[0]))) / 2, 1.5))
            for n, px, pz, a in L: kit.piece(w, isle, n, px, pz, None, a, p)
        mine = [q for q in w.v['v_doors'] if any(q['lot'].get('x') == o[1] and q['lot'].get('z') == o[2] for o in p.lots)]
        rest, w.v['v_doors'] = [q for q in w.v['v_doors'] if not any(q is m for m in mine)], mine
        footings.lay(w, isle, p.lots)
        town_shut(w, isle)
        footings.hang(w, isle, p.lots)
        w.v['v_doors'] = rest + w.v['v_doors']
        own = [q for q in p.lots if q[6].get('street')]
        town_fronts(w, own)
        dressing.dress(w, isle, own, {n: (met(q), b) for n, (q, b) in streets.items() if n != 'wall'}, ('great', 'high', 'market'), lambda a, b, m: town_in_door(isle, a, b, m), np.random.default_rng([int(seed), 311]))
    isle._stand = _stand
    if not getattr(w, '_dusk', False):
        w._dusk = True
        w._towns = []
        w.last = [*getattr(w, 'last', []), lambda w: dressing.dusk(w, [q for i in w.isles for q in i.lots], np.random.default_rng(1960)), lambda w: dressing.smokes(w, w._towns, np.random.default_rng(1961))]
    w._towns.append((float(c[0]), float(c[1]), R + 30., 9))
    isle.clear((float(c[0]), float(c[1]), R + 14))
    for q in Z[1:]: isle.clear((float(q[0]), float(q[1]), 17.))
    p.told = whole(isle, p, M, closed, [G, U, E], S, ok_ring)[0]
    notes += [f'{len([q for q in p.lots if "street" in q[6]])} houses, {len(outer)} of them before the gate', f'{len(stalls)} stalls', f'{len(beds)} gardens']
    print(f'{p.name}: {size} town {seed}, ' + ', '.join(notes) + ('' if not g.sea else f', the water {g.sea:.0f} m off') + ('; NOT WHOLE: ' + '; '.join(p.told) if p.told else '; whole'))
    return p


town_shut, town_fronts, town_in_door, town_later, town_hurdle = (getattr(__import__('south_town'), k) for k in ('shut', 'fronts', 'in_door', 'later', 'hurdle'))          # (the module's own name is this file's too)


def town_before(stalls, r):
    """Where those stand who look at what is on the stalls."""
    out = []
    for x, z, t in stalls:
        a = np.radians(t)
        for u in (-.8, .75):
            m = spun(u, -1.6 - r.uniform(-.1, .4), a)
            out.append([round(float(x + m[0]), 2), round(float(z + m[1]), 2), round(float(a + r.uniform(-.25, .25)), 3)])
    return out


def outside_left(L, c):
    """Whether what lies outside a line round c is on the left as one goes along it, the way suburb.ditch means it."""
    e, m = L[1] - L[0], (L[0] + L[1]) / 2
    return bool(np.array([e[1], -e[0]]) @ (m - c) > 0)


def between(p, streets, c, R, r, most=26):
    """Small houses where the rows left room for one: its front to the nearest street, no more than a yard's length from it."""
    way = {n: along(np.array(q, float), 1.)[:, :2] for n, (q, _) in streets.items() if n != 'road'}
    out = []
    for i in range(3200):
        if len(out) >= most: break
        q = c + unit(r.uniform(-np.pi, np.pi)) * R * np.sqrt(r.uniform(0, .86))
        n, s, d = min(((n, L[k], e[k] - streets[n][1] / 2) for n, L in way.items() for e in (np.hypot(*(L - q).T),) for k in (int(e.argmin()),)), key=lambda o: o[2])
        k = LOW[(i * 7 + len(out)) % len(LOW)]
        wd, dp = kit.size(k)
        if not dp / 2 + .5 < d < dp / 2 + 5.: continue
        kind = kit.clad(p.w, k, float(q[0]), float(q[1]), 'wall' if n == 'wall' else 'town')
        a = turned(s - q) + float(r.uniform(-5, 5))
        if not p.free(kind, float(q[0]), float(q[1]), a, gap=.6, steep=2.2, dry=1.2): continue
        l = p.isle
        b = l._win(*q, 12)
        m = deep_in(l.x[b], l.z[b], Box(*q, wd, dp, a), 4.) > 0
        p.house(kind, float(q[0]), float(q[1]), a, float(np.clip(l.H[b][m].mean(), l.y(*s) - .7, l.y(*s) + .7)), edge=2.6, name=f'between{len(out)}', what=next((c_ for s_, c_ in suburb.WORK.items() if s_ in k), 'weaver'), kit=k, street=n)
        out.append(p.lots[-1])
    return out


def watch(w, p, r, G, P):
    """Two at the gate, and one who goes to and fro on the wall where two lengths of it or more lie level."""
    pool = NAMES['pool'].get(w.about.get('region', 'south')) or NAMES['pool']['south']
    had = {str(q[0]) for o in w.places for q in o.who}
    L = [n for n in pool['men'] if n not in had] or list(pool['men'])
    look = dict(look={'body': 'tunicB', 'dye': '7e2f2a', 'cloak': '35343c'}, holds={'shieldBack': 'roundShield_1'})
    o = np.array(G[1])
    s = np.array([-o[1], o[0]])
    for n, k in zip(L, (1, -1)):
        q = G[0] + o * 3.6 + s * (G[3] / 2 + .9) * k
        p.folk(n, 'guard', post=[round(float(q[0]), 2), round(float(q[1]), 2), round(float(np.arctan2(*o)), 3)], **look)
    if P and len(L) > 2:
        runs, one = [], []                                            # a stretch of walk that lies level: the watch goes at one height
        for q in P:
            if q['k'] == 'length' and not q['step'] and (not one or abs(q['y'] - one[0]['y']) < .1): one.append(q)
            else: runs, one = runs + [one], [q] if q['k'] == 'length' and not q['step'] else []
        run = max(runs + [one], key=len)
        if len(run) < 2: run = None
        if run: p.folk(L[2], 'guard', beat=[[round(float(q['x']), 2), round(float(q['z']), 2), round(float(rampart.yaw(q)), 3)] for q in run], y=round(float(run[0]['y'] + rampart.WALK), 2), pace=1.05, **look)


def whole(isle, p, M, line, gates, S, ok_ring):
    """Looks the town over: does its ring close, are there houses enough, and can one walk from the market to every door and out of every gate (on a grid half a metre fine: houses and wall stand in the way, a slope of more than a metre in a metre too)? Gives what is wrong, and the houses nobody comes to."""
    wrong = [] if ok_ring else ['the ring does not close']
    n = sum('street' in q[6] for q in p.lots)
    if n < S['least']: wrong.append(f'only {n} houses')
    lo, hi = line.min(0) - 30, line.max(0) + 30
    X, Z = np.meshgrid(np.arange(lo[0], hi[0], .5), np.arange(lo[1], hi[1], .5))
    H = isle._at(isle.H, X, Z)
    gz, gx = np.gradient(H, .5)
    free = (np.hypot(gx, gz) < 1.0) & (H > .8)
    D = near_line(X, Z, line, 6.)[0]
    shut = D < (1.6 if S['wall'] == 'stone' else .5)
    for q in gates: shut &= ~(np.hypot(X - q[0][0], Z - q[0][1]) < max(q[3] / 2, 1.5) + .4)
    free &= ~shut
    at = lambda q: (int(round((q[1] - lo[1]) / .5)), int(round((q[0] - lo[0]) / .5)))
    for B, x, z, y, a, _, o in p.lots: free &= deep_in(X, Z, Box(x, z, B['w'] + .5, B['d'] + .5, np.degrees(a)), 3.) <= 0
    seen = np.zeros(free.shape, bool)
    i, j = at(M)
    todo = [(i, j)]
    free[i - 2:i + 3, j - 2:j + 3] = True
    seen[i, j] = True
    while todo:
        i, j = todo.pop()
        for a, b in ((i + 1, j), (i - 1, j), (i, j + 1), (i, j - 1)):
            if 0 <= a < free.shape[0] and 0 <= b < free.shape[1] and free[a, b] and not seen[a, b]:
                seen[a, b] = True
                todo.append((a, b))
    for k, q in zip(('great', 'upper', 'side'), gates):
        i, j = at(q[0] + q[1] * 7)
        if not seen[max(0, i - 3):i + 4, max(0, j - 3):j + 4].any(): wrong.append(f'nobody gets out by the {k} gate')
    lost = []
    for lot in p.lots:
        B, x, z, y, a, _, o = lot
        got = inside_ = False
        for d in B.get('doors') or [B['door']]:                        # one of them is enough
            t_ = d.get('a', 0.)
            m = spun(d['x'] + 1.2 * np.sin(t_), d['z'] + 1.2 * np.cos(t_), a)
            i, j = at((x + m[0], z + m[1]))
            if 0 <= i < free.shape[0] and 0 <= j < free.shape[1]: inside_, got = True, got or bool(seen[max(0, i - 2):i + 3, max(0, j - 2):j + 3].any())
        if inside_ and not got: lost.append(lot)
    if lost: wrong.append(f'{len(lost)} doors nobody comes to: ' + ', '.join(f"{q[6].get('name', q[0]['id'])} at {q[1]:.0f},{q[2]:.0f}" for q in lost[:5]))
    return wrong, lost

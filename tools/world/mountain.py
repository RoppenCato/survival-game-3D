"""The big island's mountain (Robin, 2026-12-28: "the mountain didnt feel big", "yes, build all four"): 142 m instead of 80, on a foot that goes out into the sea to the north,
a wall to the west where home lies, and a path that winds up along it. Made here from a few ridges; the cave's mouth stays where it was."""
import numpy as np
from base import *

TOP = (516., -134., 142.)
RIDGES = [                                        # x, z, height: the mountain's bones
    [TOP, (540, -122, 124), (566, -112, 101), (594, -112, 88), (622, -100, 60), (650, -84, 33), (672, -74, 14)],
    [TOP, (506, -158, 122), (494, -186, 96), (484, -214, 66), (478, -240, 36), (474, -262, 10)],
    [TOP, (512, -112, 122), (504, -88, 98), (499, -66, 74), (503, -44, 52), (510, -28, 38)],
    [(566, -112, 101), (576, -140, 106), (580, -166, 92), (592, -196, 64), (606, -226, 36), (616, -250, 12)],
    [(504, -88, 98), (528, -70, 74), (546, -48, 50), (560, -26, 34), (570, -4, 20)],
]
MOUTH = (503.68, -16.36)
X0, X1, Z0, Z1 = 430, 700, -320, 98              # nothing outside this is touched


def bones(x, z):
    M = np.zeros(x.shape)
    for R in RIDGES:
        for px, pz, ph in along(R, 2.5):
            dx = x - px
            d = np.hypot(np.where(dx < 0, dx * 2.35, dx), z - pz)      # to the west it falls straight into the sea
            w = 1.02 * ph + 26
            M = np.maximum(M, ph * np.clip(1 - d / w, 0, 1) ** 1.42)
    return M


def raise_(l):
    a = slice(int(Z0 - l.z0), int(Z1 - l.z0)), slice(int(X0 - l.x0), int(X1 - l.x0))
    x, z = (g[a] for g in l.grid())
    old = l.H[a].copy()
    inside = (x > X0) & (x < X1) & (z > Z0) & (z < Z1)
    # the old mountain taken away: its terraces and their walls, down to the ground they stood on
    gone = (x > 462) & (x < 690) & (old > 5.5) & (blur((old > 13.5).astype(float), 9) > .02) | (x > 466) & (x < 516) & (z > 30) & (z < 92)
    gone = blur(gone.astype(float), 3) > .12
    base = np.where(gone, fill(np.minimum(old, 11), gone), old)
    base += (blur(base, 7) - base) * ss(.05, .6, blur(gone.astype(float), 5)) * (base > 1.5)
    # ridges, their line broken by noise at three sizes
    big = noise(x, z, 120, 7)
    wx = big * 26 + noise(x, z, 52, 8) * 13 * ss(530, 480, x) + fbm(x, z, 74, 11) * 15 + fbm(x, z, 23, 21, 2) * 4.5
    wz = fbm(x, z, 74, 31) * 15 + fbm(x, z, 23, 41, 2) * 4.5
    # the sea wall in the west is cut by gullies, with buttresses between
    wall = ss(512, 486, x + big * 12)
    cut = 1 - np.abs(noise(x * .3 + wz * .4, z, 40, 301)) * 2.2
    wx -= wall * (np.clip(cut, 0, 1) ** 1.6 * 11 + noise(x * .4, z, 15, 302) * 3 - 3)
    M = bones(x + wx, z + wz)
    M += np.clip(M / 40, 0, 1) * (fbm(x, z, 34, 51) * 5.5 + (1 - np.abs(noise(x, z, 19, 61))) ** 2 * 3.4 - 1.8)
    # ledges and the steps between them, not everywhere
    t = 15.0
    k = M / t + noise(x, z, 60, 71) * .55
    f = k - np.floor(k)
    step = (np.floor(k) + .30 * f + .70 * ss(.50, .92, f)) * t - noise(x, z, 60, 71) * .55 * t
    how = ss(-.35, .35, noise(x, z, 45, 81)) * ss(14, 34, M) * .85
    M = M + (step - M) * how
    H = np.maximum(base + np.maximum(M, 0) * ss(0, 6, M), base)
    rim = ss(0, 18, np.minimum.reduce([x - X0, X1 - x, z - Z0, Z1 - z]))
    out = l.H.copy()
    out[a] = old + (H - old) * rim
    return out


LEGS = [(-1, 4, .165), (1, 154, .165), (-1, 30, .175), (1, 150, .19), (-1, -60, .40)]      # which way round (1: sunwise, over the south to the west), until this bearing from the top (degrees: 0 east, 90 south, 180 west), how steeply


BOWS = []


def climb(l, H, x, z):
    """The path: from the foot it follows the mountain's side, always climbing about as steeply, and turns where the leg ends."""
    F = blur(H, 6)
    gz, gx = np.gradient(F, l.step)
    P = [(x, z)]
    for way, bearing, grade in LEGS:
        for n in range(700):
            u = np.array([float(l.at(gx, x, z)), float(l.at(gz, x, z))])
            s = max(1e-3, np.hypot(*u))
            u /= s
            t = np.array([u[1], -u[0]]) * way               # along the slope: with the top on the left hand, or on the right
            k = min(1., grade / s) if s > .06 else .25
            to = t * np.sqrt(1 - k * k) + u * k
            x, z = x + to[0], z + to[1]
            P.append((x, z))
            b = np.degrees(np.arctan2(z - TOP[1], x - TOP[0]))
            if np.hypot(x - TOP[0], z - TOP[1]) < 7: return np.array(P)
            if n > 25 and (b > bearing if way > 0 else b < bearing):
                # it turns in a bow, not on the spot, and there is room to stand and look
                u = np.array([float(l.at(gx, x, z)), float(l.at(gz, x, z))]); u /= np.hypot(*u)
                t = np.array([u[1], -u[0]]) * way
                for q in np.linspace(0, np.pi, 13)[1:]:
                    x, z = x + t[0] * np.cos(q) + u[0] * np.sin(q), z + t[1] * np.cos(q) + u[1] * np.sin(q)
                    P.append((x, z))
                BOWS.append(len(P) - 7)
                break
    return np.array(P)


def carve(l, H, P, hp, wide=1.6, soft=5.):
    """A level way along P, hp high: cut into the slope above it, banked up below."""
    x, z = l.grid()
    D, K = to_line(x, z, P, wide + soft + 2)
    bow = np.zeros(len(P))
    for k in BOWS: bow = np.maximum(bow, 1 - ss(3, 12, np.abs(np.arange(len(P)) - k)))
    e = wide + noise(x, z, 9, 5) * .5 + 1.5 * bow[K]
    t = ss(0, 1, (D - e) / (soft * (1 + .25 * noise(x, z, 13, 6))))
    return np.where(np.isfinite(D), hp[K] * (1 - t) + H * t, H), D


def shore(H, C):
    """A narrow beach under the walls."""
    k = np.maximum(C, 0)
    cap = .17 * k + np.maximum(0, k - 4.0) ** 1.5 * 1.1
    return np.where((C > 0) & (C < 26), np.minimum(H, cap + .05), H)


def make(info, w, out=None):
    """The mountain into land 1 and everything on it into the world w."""
    l = Land(info, 1)
    old, oldC = l.H.copy(), l.C.copy()
    x, z = l.grid()
    H = raise_(l)
    # before the cave's mouth all stays as it was
    d = np.hypot(x - MOUTH[0], z - (MOUTH[1] + 2))
    H = old + (H - old) * ss(9, 22, d)
    fan = 19.7 - .17 * np.maximum(0, d - 6) + noise(x, z, 9, 3) * .4 * ss(6, 14, d)       # and what has come down from it lies as a slope below
    H = np.where((z > MOUTH[1] - 1) & (d > 5), np.maximum(H, H + (fan - H) * ss(4, 9, d) * (1 - ss(24, 50, d + noise(x, z, 20, 4) * 6)) * ss(474, 492, x)), H)
    C = coast(H, l.step)
    moved = np.abs(H - old) > .25
    near = blur(moved.astype(float), 4) > .02
    H = np.where(near, shore(H, C + noise(x, z, 38, 91) * 4 + noise(x, z, 14, 92) * 2), H)
    P = climb(l, H, 520., 14.)
    top = P[-1]
    P = np.array([np.convolve(np.pad(P[:, k], 4, mode='edge'), np.ones(9) / 9, 'valid') for k in (0, 1)]).T
    hp = l.at(blur(H, 2), P[:, 0], P[:, 1])
    hp = np.convolve(np.pad(hp, 12, mode='edge'), np.ones(25) / 25, 'valid')
    hp = np.maximum.accumulate(hp)
    # the top itself: a level place for the cairn
    d = np.hypot(x - top[0], z - top[1])
    peak = float(H.max())
    H = np.where(d < 13, peak + (H - peak) * ss(4, 13, d), H)
    e = np.linspace(0, 1, 90)
    hp[-90:] = np.maximum(hp[-90:] * (1 - e) + (hp[-90] + (peak - hp[-90]) * e) * e, hp[-90] + (peak - hp[-90]) * e * .9)
    hp = np.maximum.accumulate(np.convolve(np.pad(np.minimum(hp, peak), 8, mode='edge'), np.ones(17) / 17, 'valid'))
    H, way = carve(l, H, P, hp)
    l.H = H
    # to the path from the village's road
    A = along([(511, 118), (509, 92), (516, 66), (523, 40), P[0]])
    C = coast(H, l.step)
    W = ss(.02, .5, blur((np.abs(H - old) > .25).astype(float), 7))
    l.C = oldC + (C - oldC) * W
    return l, dict(old=old, W=W, P=P, hp=hp, way=way, A=A, top=(float(top[0]), float(top[1])), peak=peak)


TREES = {'pine_1': 1, 'pine_2': 1, 'pine_3': 1, 'birch_1': 1, 'birch_2': 1, 'birch_3': 1, 'oak_1': .5, 'oak_2': .4, 'oak_3': .3}
STAY = ('caveMouth', 'fireRing', 'oldPine_1', 'oldPine_2')


def dress(l, m, w):
    """What stands on it: all that stood there finds a new place, by how high and how steep it is, and there is more of it."""
    rng = np.random.default_rng(142)
    a = slice(int(Z0 - l.z0), int(Z1 - l.z0)), slice(int(X0 - l.x0), int(X1 - l.x0))
    x, z = (g[a] for g in l.grid())
    H, C, W, way = l.H[a], l.C[a], m['W'][a], m['way'][a]
    F = blur(H, 1)
    gz, gx = np.gradient(F, l.step)
    up = 1 / np.sqrt(1 + gx ** 2 + gz ** 2)
    P, hp = m['P'], m['hp']
    road, _ = to_line(x, z, m['A'], 6)
    here = lambda X, Z: (X > X0) & (X < X1) & (Z > Z0) & (Z < Z1) & (l.at(m['W'], X, Z) > .25)
    all_ = w.inside(here)
    before = {q: w.rows[q[0]][q[1]][9:12].copy() for q in all_}
    s = Spread(rng, x, z)
    s.taken |= (W < .3) | (np.minimum(way, 99) < 2.4) | (road < 2.0) | (np.hypot(x - MOUTH[0], z - MOUTH[1] - 3) < 8) | (np.hypot(x - m['top'][0], z - m['top'][1]) < 7)
    for q in all_:                               # what is not moved keeps its place
        if q[0] in STAY: s.take(*before[q][[0, 2]], 3.)
    for q in w.inside(lambda X, Z: (X > X0 - 5) & (X < X1 + 5) & (Z > Z0 - 5) & (Z < Z1 + 5)):
        if q not in before and q in w.solid: s.take(*w.rows[q[0]][q[1]][[9, 11]], max(1., w.solid[q][2]) + .6)
    ground = lambda X, Z: float(l.at(l.H, X, Z))
    flat = ss(.80, .90, up)
    groves = ss(-.25, .25, noise(x, z, 46, 201) + .4 * noise(x, z, 17, 202))
    dry = ss(3, 9, C)
    rock = np.clip(1 - up, 0, 1)
    under = np.maximum(0, blur(F, 9) - F) / 4         # at the foot of a wall
    like = {
        'pine': dry * flat * groves * (1 - ss(46, 84, H)) + 1e-9,
        'birch': dry * flat * ss(-.3, .3, noise(x, z, 38, 203)) * (1 - ss(52, 92, H)) * .8,
        'oak': dry * flat * groves * (1 - ss(18, 34, H)),
        'small': dry * flat * ss(26, 48, H) * (1 - ss(98, 118, H)) * ss(-.3, .3, noise(x, z, 21, 204)),
        'heather': dry * ss(.70, .85, up) * ss(30, 58, H) * (1 - ss(108, 128, H)) * ss(-.25, .3, noise(x, z, 15, 205)),
        'wood': dry * flat * ss(-.4, .2, noise(x, z, 46, 201)) * (1 - ss(40, 78, H)),
        'open': dry * flat * ss(.3, -.2, noise(x, z, 46, 201)) * (1 - ss(60, 92, H)),
        'stone': dry * ss(.55, .75, up) * (.25 + ss(40, 110, H) + np.clip(under, 0, 2)) * ss(-.4, .3, noise(x, z, 17, 206)),
        'big': dry * ss(.6, .8, up) * (.15 + ss(24, 90, H)),
        'wall': ss(5, 9, C) * ss(.64, .50, up) * ss(6, 14, H) * (np.minimum(way, 99) > 5),
        'root': ss(.62, .8, up) * ss(66, 84, H) * (1 - ss(126, 134, H)) * (.25 + ss(16, 3, np.minimum(way, 99))),
        'loose': ss(.7, .85, up) * dry * (.1 + ss(7, 2.6, np.minimum(way, 99)) + np.clip(under, 0, 1)),
        'beach': (H > .02) * (H < .5) * ss(.8, .9, up) * 1.,
    }
    kinds = [('cliff_', 'wall', 2.6, 460), ('rockFormation', 'big', 3.2, 130), ('boulder', 'stone', 1.7, 620), ('oak_', 'oak', 3.2, 60), ('pine_', 'pine', 2.5, 330), ('birch_', 'birch', 2.3, 230),
             ('rock_', 'stone', 1.0, 620), ('dwarfBirch', 'small', 1.3, 380), ('juniper', 'small', 1.4, 330), ('heather', 'heather', .7, 1100), ('bush_', 'open', 1.2, 300), ('berryBush', 'open', 1.3, 150),
             ('roseroot', 'root', .7, 57), ('angelica', 'open', .7, 17), ('looseStone', 'loose', .6, 90), ('branch', 'wood', .6, 40), ('fallenTree', 'wood', 2.5, 5), ('fern', 'wood', .7, 420), ('mushrooms', 'wood', .6, 45),
             ('wildHerbs', 'open', .6, 170), ('tallGrass', 'open', .6, 230), ('flower_', 'open', .5, 160), ('driftwood', 'beach', 1.4, 8), ('kelpHeap', 'beach', 1.4, 12)]
    told, put = {}, []
    for word, where, r, many in kinds:
        L = [q for q in all_ if q[0].startswith(word)]
        if not L: continue
        have = len(L)
        while len(L) < many:
            n, i = L[rng.integers(have)]
            L.append((n, w.twin(n, i, 1)))
            before[L[-1]] = before[n, i]
        gone = 0
        for n, i in L:
            size = 1.
            at = s.place(like[where], r)
            if at is None:
                gone += 1
                w.rows[n][i][15] = 1.                  # no room for it: it is not there
                if (n, i) in w.grow: w.home['grow'].remove(w.grow.pop((n, i)))
                if (n, i) in w.solid: w.home['solids'].remove(w.solid.pop((n, i)))
                continue
            X, Z = at
            y = ground(X, Z)
            yaw, lean = rng.uniform(0, 2 * np.pi), None
            was = before[n, i]
            off = np.clip(was[1] - float(l.at(m['old'], was[0], was[2])), -.5, .1)
            if where == 'wall':
                j, k = int(Z - z[0, 0]), int(X - x[0, 0])
                yaw = np.arctan2(-gx[j, k], -gz[j, k])
                off = -.47
                size = float(np.clip(rng.uniform(.95, 1.45), .9, 1.5)) if have else 1.
                size = min(size, 2.4 / np.linalg.norm(w.rows[n][i][3:6]))
            elif n in TREES:                           # smaller and bent the higher they stand, the wind from the west
                hi = ss(30, 88, y)
                size = float(1 - .60 * hi * rng.uniform(.75, 1.1))
                lean = np.array([.34 * hi, .08 * hi]) * rng.uniform(.4, 1.2) + rng.normal(0, .02, 2)
            elif word in ('rock_', 'boulder', 'rockFormation'): size = float(rng.uniform(.8, 1.25))
            w.move(n, i, X, y + off, Z, yaw, size, lean)
            put.append((n, X, Z, size * (1.6 if where == 'wall' else 1)))
        told[word] = (have, len(L), gone)
    print(told)
    left = [q for q in all_ if not any(q[0].startswith(k[0]) for k in kinds) and q[0] not in STAY and not q[0].startswith('cairn') and q[0] != 'varde']
    print('left as they stood:', left)
    for n, i in left + [q for q in all_ if q[0] in STAY]:
        r = w.rows[n][i]
        w.move(n, i, r[9], ground(r[9], r[11]) + was_off(l, m, r), r[11])
    # cairns show the way: at its foot and at every turn; the great one stands on the top
    turns = [6]
    b = np.unwrap(np.arctan2(np.gradient(P[:, 1]), np.gradient(P[:, 0])))
    k = 10
    while k < len(P) - 30:
        if abs(b[min(len(b) - 1, k + 12)] - b[k - 6]) > 2.0:
            turns.append(k + 3)
            k += 40
        k += 1
    spots = turns + [k for k in np.linspace(60, len(P) - 60, 12).astype(int) if min(abs(k - q) for q in turns) > 35]
    for (n, i), k in zip([q for q in all_ if q[0].startswith('cairn')], spots):
        t = P[min(len(P) - 1, k + 2)] - P[k - 2]; t /= np.linalg.norm(t)
        X, Z = P[k] + np.array([t[1], -t[0]]) * (2.3 if ground(*(P[k] + np.array([t[1], -t[0]]) * 3)) <= ground(*(P[k] - np.array([t[1], -t[0]]) * 3)) + 9 else -2.3)
        was = before[n, i]
        w.move(n, i, X, ground(X, Z), Z, rng.uniform(0, 6))
        for q in w.home['marks']:
            if q['k'] == 'cairn' and np.hypot(q['x'] - was[0], q['z'] - was[2]) < .6: q['x'], q['z'] = round(float(X), 2), round(float(Z), 2)
    X, Z = m['top']
    for n, i in all_:
        if n == 'varde': w.move(n, i, X, m['peak'] - .05, Z)
    for q in w.home['marks']:
        if q['k'] == 'varde': q['x'], q['z'] = round(X, 2), round(Z, 2)
    L = w.home['lands'][1]
    L['look'] = [round(X, 2), round(Z, 2)]
    L['ramps'] = [r for r in L['ramps'] if r[0] < 460]
    L['climb'] = [[round(float(p[0]), 1), round(float(p[1]), 1)] for p in list(P[::6]) + [P[-1]]]
    # what stopped him at the old terraces' walls goes with them: here the slope itself does
    w.home['solids'] = [q for q in w.home['solids'] if len(q) > 6 or not (X0 < q[0] < X1 and Z0 < q[1] < Z1 and l.at(m['W'], q[0], q[1]) > .1)]
    paint(l, m, put)


def was_off(l, m, r): return float(np.clip(r[10] - l.at(m['old'], r[9], r[11]), -1.5, .3))


def paint(l, m, put):
    x, z = l.grid_s()
    W = ss(.05, .5, l.at(m['W'], x, z))
    h = l.at(l.H, x, z)
    D, _ = to_line(x, z, m['P'], 6)
    A, _ = to_line(x, z, m['A'], 6)
    e = noise(x, z, 3.1, 301) * .45 + noise(x, z, 9, 302) * .35
    path = 1 - ss(.9, 2.0, np.minimum(D, A) + e)
    high = ss(38, 62, h + noise(x, z, 12, 303) * 8)          # trodden earth below, stones above
    moss = 255 * np.clip(.34 + .5 * noise(x, z, 24, 304) + .3 * noise(x, z, 9, 305), 0, 1) * (1 - ss(60, 104, h))
    S = l.S.astype(float)
    for c, v in enumerate((235 * path * (1 - high), 235 * path * high, 0 * h, moss * (1 - path))): S[..., c] = S[..., c] * (1 - W) + v * W
    S[..., 0] = np.maximum(S[..., 0], 235 * path * (1 - high))
    l.S = np.clip(np.round(S), 0, 255).astype(np.uint8)
    x, z = l.grid_a()
    W = ss(.05, .5, l.at(m['W'], x, z))
    N = np.zeros(l.A.shape[:2] + (3,))
    a = slice(int(Z0 - l.z0), int(Z1 - l.z0)), slice(int(X0 - l.x0), int(X1 - l.x0))
    shut = np.zeros(l.H.shape)
    shut[a] = sky_shut(blur(l.H[a], 1), l.step)
    N[..., 0] = 255 * np.clip(l.at(shut, x, z) * 1.15 - .08, 0, .72)
    for n, X, Z, size in put: mark(N, x, z, n, X, Z, size)
    B = l.A.astype(float)
    B[..., :3] = B[..., :3] * (1 - W[..., None]) + N * W[..., None]
    l.A = np.clip(np.round(B), 0, 255).astype(np.uint8)


if __name__ == '__main__':
    import sys
    info = json.loads(read('info.json'))
    l, m = make(info, None)
    H, P = l.H, m['P']
    print('top', m['top'], m['peak'], H.max(), 'the path', len(P), 'm, steepest', np.abs(np.diff(m['hp'])).max().round(2))
    print([(round(float(p[0])), round(float(p[1])), round(float(h))) for p, h in zip(P[::60], m['hp'][::60])])
    a = slice(0, 440), slice(200, 520)
    look(H[a], 1, sys.argv[1], l.x0 + 200, l.z0, scale=2.4, marks=[('mouth', [MOUTH], (0, 0, 0)), ('', P, (200, 30, 30)), ('', m['A'], (200, 30, 30))])

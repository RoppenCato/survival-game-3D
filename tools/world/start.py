"""The starter island half as long again each way (Robin, 2026-12-28: "the starter island felt small ... You run from one end to the other in less than a min"; "yes, build all four").
The steading with its yard and its shore stay to the inch. Round them all is new: he wakes on the west shore, a wood on a low swell of ground between him and the farm, a bog in the north-west,
a bay that cuts in from the south to the steading. The island is flat (Robin, 2026-12-28: "too many hills ... It needs to be more flat"): one hill to look out from, the knoll, one crag by the bog, else open rolling ground. From the wreck he sees neither the farm nor the other shore. All shapes mine."""
import numpy as np
from base import *

X0, Z0, WIDE, DEEP = -243., -186., 384, 336            # metres; so many squares of 32 fit
CORE = ((-14., -6., 70., 62.), (-46., -44., 27., 27.))  # ellipses: the steading's ground, the knoll
OUT = [(30, -150), (62, -140), (88, -112), (82, -86), (104, -66), (112, -36), (98, -10), (106, 22), (96, 52), (105, 84), (84, 113), (58, 121), (41, 104), (35, 78), (27, 60),
       (6, 55), (-16, 53), (-33, 60), (-43, 84), (-37, 108), (-56, 130), (-88, 135), (-113, 117), (-127, 91), (-150, 82), (-172, 92), (-196, 77), (-209, 50), (-203, 28),
       (-206, 8), (-214, -14), (-224, -42), (-209, -67), (-186, -84), (-181, -112), (-153, -133), (-123, -127), (-100, -146), (-70, -162), (-36, -153), (-10, -133), (8, -134)]
ISLETS = [(122, -26, 5), (50, -164, 5), (-158, 112, 5), (-222, 30, 3), (-224, -3, 2.4), (-118, -158, 4), (120, 104, 5), (0, 118, 3.4), (-204, -118, 5)]
SWELL = [(-116, -78, 1.5), (-108, -50, 2.2), (-104, -34, 1.4), (-104, -14, 2.6), (-106, 16, 3.0), (-108, 44, 2.6), (-100, 70, 1.6)]      # what keeps the farm out of sight from the wreck, with the wood on it: broad and low
CRAG = [(-120, -86, 3), (-117, -72, 5.5), (-114, -62, 3)]                 # the one bare rock, over the bog
KNOLL = (-46., -44., .62, 4.)                                             # the hill: so much of its height over the ground round it (4 m) is left
FARM = (-8., 14., 33., 3.2, .4)                                           # the yard, a level round; outside it so much is left of what rises over it
HILLS = [[(-24, -116, 2.4), (0, -112, 1.8)], [(72, 40, 1.8), (76, 66, 2.4)], [(-172, 54, 1.8), (-158, 50, 2.0)], [(-68, 98, 1.8), (-72, 110, 1.5)]]
BOG = (-152., -56., 27.)
POOLS = [(-158, -62, 5.5), (-146, -50, 4.2), (-160, -47, 3.2), (-141, -63, 3.4)]
WRECK, WAS = (-203.5, 14.), (82.313, 1.219)              # where the wreck lies; where it lay, looking the other way
WAY = [(-196, 14), (-186, 25), (-166, 23), (-148, 6), (-138, -18), (-122, -36), (-104, -39), (-88, -26), (-72, -4), (-54, 13), (-34, 27), (-14, 33), (-2, 34)]
# open lanes through the woods: nothing stands in them, and nobody has trodden them
WAYS = [[(-14, 33), (-6, 42), (0, 51)], [(-30, 24), (-44, 4), (-44, -14), (-36, -30)], [(2, 34), (24, 34), (46, 26), (66, 8), (74, -18), (66, -44), (62, -66)], [(4, 4), (8, -22), (-2, -52), (-16, -86), (-14, -104)],
        [(-54, 13), (-68, 38), (-74, 66), (-70, 92)], [(-166, 23), (-176, 40), (-168, 62)], [(46, 26), (60, 50), (68, 78), (80, 98)]]
RISE = ((0, 1, 2, 3, 4, 6, 8, 12, 16, 20, 30, 46), (0, .2, .3, .41, .5, .68, .88, 1.3, 1.7, 2.05, 2.7, 3.2))
SINK = ((-16, -12, -8, -5, -2, 0), (-5.3, -3.2, -1.6, -.8, -.25, 0))


def core(x, z):
    """1 on the ground that stays as it was, 0 where all is new."""
    k = np.full(np.shape(x), 9.)
    for cx, cz, rx, rz in CORE: k = np.minimum(k, (np.hypot((x - cx) / rx, (z - cz) / rz) - 1) * min(rx, rz))
    return ss(8, -5, k)


def within(x, z, P):
    """Whether each point lies within the outline P."""
    m = np.zeros(x.shape, bool)
    for a, b in zip(P, np.roll(P, -1, 0)):
        c = (a[1] > z) != (b[1] > z)
        if a[1] != b[1]: m ^= c & (x < (b[0] - a[0]) * (z - a[1]) / (b[1] - a[1]) + a[0])
    return m


def bumps(x, z, L, wide):
    M = np.zeros(x.shape)
    for px, pz, ph in along(L, 2.):
        M = np.maximum(M, ph * np.exp(-((x - px) ** 2 + (z - pz) ** 2) / (2 * (wide + ph * .35) ** 2)))
    return M


def make(info, w):
    old = Land(info, 0)
    q = info['lands'][0]
    q.update({'x0': X0, 'z0': Z0, 'W': WIDE * 2 + 1, 'H': DEEP * 2 + 1, 'pw': WIDE * 8 // 3, 'ph': DEEP * 8 // 3, 'aw': WIDE * 2, 'ah': DEEP * 2, 'NB': [X0, Z0, WIDE, DEEP], 'NS': [.5, WIDE * 2 + 1, DEEP * 2 + 1]})
    l = object.__new__(Land)
    l.i, l.q = 0, q
    oq = dict(x0=-132., z0=-133.5)
    oldat = lambda F, x, z: bil(F, (np.asarray(x) - oq['x0']) / .5, (np.asarray(z) - oq['z0']) / .5)
    x, z = l.grid()
    K = core(x, z)
    # the outline: smooth between its points, then broken up; the old shore where the old ground is kept
    P = along(np.array(OUT + OUT[:3], float), 3.)[: -1]
    wx, wz = x + fbm(x, z, 34, 401) * 7 + noise(x, z, 9, 402) * 1.2, z + fbm(x, z, 34, 411) * 7 + noise(x, z, 9, 412) * 1.2
    m = within(wx, wz, P)
    for cx, cz, r in ISLETS: m |= np.hypot(wx - cx, wz - cz) < r
    H0 = np.where((x > -131) & (x < 137) & (z > -132.5) & (z < 135), oldat(old.H, x, z), -5.3)
    kx, kz, low, foot = KNOLL
    hill = ss(38, 26, np.hypot(x - kx, z - kz))
    fx, fz, fr, fy, left = FARM
    out = ss(fr, fr + 9, np.hypot(x - fx, z - fz))
    lower = np.where(H0 > fy, H0 - (H0 - fy) * (1 - left) * out, H0)
    H0 = lower + (np.where(H0 > foot, H0 - (H0 - foot) * (1 - low), H0) - lower) * hill
    m = np.where(K > .5, H0 > 0, m)
    C = coast(np.where(m, 1., -1.), .5, 17, 47)
    C += noise(x, z, 12, 421) * 1.4 * ss(2, 8, np.abs(C))
    wide = C * np.exp(noise(x, z, 58, 422) * .75 + noise(x, z, 23, 423) * .3)      # broad beaches here, a bank close to the water there
    H = np.where(C > 0, np.interp(wide, *RISE), np.interp(wide, *SINK))
    far = ss(7, 30, C)
    H += far * (fbm(x, z, 64, 431) * 1.1 + noise(x, z, 19, 432) * .22)
    sx, sz = x + fbm(x, z, 40, 441) * 8, z + fbm(x, z, 40, 451) * 8
    R = bumps(sx, sz, CRAG, 5.5)
    k = R / 3.4 + noise(x, z, 30, 462) * .4                       # walls of rock in it, with ledges between
    f = k - np.floor(k)
    ledge = (np.floor(k) + .35 * f + .65 * ss(.45, .9, f)) * 3.4 - noise(x, z, 30, 462) * .4 * 3.4
    R += (ledge - R) * ss(2, 4, R) * .9
    B = np.maximum(bumps(sx, sz, SWELL, 19.), sum(bumps(sx, sz, h, 20.) for h in HILLS))
    H += (R + B) * ss(4, 26, C)
    d = np.hypot(sx - BOG[0], sz - BOG[1])
    H += (.95 + noise(x, z, 6, 471) * .16 - H) * ss(BOG[2] + 16, BOG[2] - 5, d) * ss(4, 12, C)
    for px, pz, r in POOLS: H -= .92 * ss(r * 1.05, r * .45, np.hypot(x - px, z - pz) + noise(x, z, 5, 472) * .8)
    # the wreck's own shore, turned half round: it lies in the water as it lay
    tx, tz = WAS[0] - (x - WRECK[0]), WAS[1] - (z - WRECK[1])
    dw = np.hypot(x - WRECK[0], z - WRECK[1])
    H += (oldat(old.H, np.clip(tx, -131, 137), np.clip(tz, -132, 135)) - H) * ss(24, 13, dw)
    H = H0 * K + H * (1 - K)
    H = np.where(d < BOG[2] + 9, np.maximum(H, .07), H)              # a bog, not the sea
    # paths: a little levelled, across the ridge cut in
    way = along(WAY, .5)
    way = way[(core(way[:, 0], way[:, 1]) < .9) & (np.hypot(way[:, 0] - WRECK[0], way[:, 1] - WRECK[1]) > 9)]
    hp = l.at(blur(H, 5), way[:, 0], way[:, 1])
    hp = np.convolve(np.pad(hp, 20, mode='edge'), np.ones(41) / 41, 'valid')
    D, N = to_line(x, z, way, 7)
    on = np.isfinite(D)
    t = ss(1.0, 5.5, D + noise(x, z, 7, 481) * .5)
    H = np.where(on & (K < .5), hp[N] * (1 - t) + H * t, H)
    l.H = H
    C = coast(H, .5) + noise(x, z, 9, 491) * .5
    C0 = np.where((x > -131) & (x < 137) & (z > -132.5) & (z < 135), oldat(old.C, x, z), -15.)
    l.C = C0 * K + C * (1 - K)
    l.S, l.A = np.zeros((q['ph'], q['pw'], 4), np.uint8), np.zeros((q['ah'], q['aw'], 4), np.uint8)
    l.A[..., 3] = 255
    j, i = int(round((oq['z0'] - Z0) / .375)), int(round((oq['x0'] - X0) / .375))
    l.S[j:j + 720, i:i + 720] = old.S
    j, i = int(round((oq['z0'] - Z0) / .5)), int(round((oq['x0'] - X0) / .5))
    l.A[j:j + 540, i:i + 540] = old.A
    return l, dict(W=np.ones(H.shape), K=K, old=old, oldat=oldat)


KINDS = [('cliff_', 'wall', 2.4, 95), ('rockFormation', 'big', 3.0, 48), ('pine_', 'pine', 2.8, 400), ('birch_', 'birch', 2.1, 340), ('oak_', 'oak', 3.1, 165), ('boulder', 'stone', 1.6, 170), ('fallenTree', 'wood', 2.6, 7),
         ('juniper', 'heath', 1.3, 85), ('bush_', 'open', 1.2, 170), ('berryBush', 'open', 1.3, 80), ('rock_', 'stone', 1.0, 330), ('heather', 'heath', .8, 270), ('looseStone', 'near', .6, 95), ('branch', 'wood', .6, 190),
         ('fern', 'fern', .7, 1550), ('mushrooms', 'wood', .6, 130), ('tallGrass', 'reed', .7, 260), ('wildHerbs', 'open', .7, 120), ('flower_', 'open', .6, 210), ('driftwood', 'beach', 1.6, 42), ('kelpHeap', 'beach', 1.6, 40)]


def dress(l, m, w):
    rng = np.random.default_rng(1050)
    x, z = l.grid()
    a = slice(None, None, 2), slice(None, None, 2)                 # a metre is fine enough here
    x, z, H, C, K = x[a], z[a], l.H[a], l.C[a], m['K'][a]
    gz, gx = np.gradient(blur(H, 1), 1.)
    up = 1 / np.sqrt(1 + gx ** 2 + gz ** 2)
    way, _ = to_line(x, z, along(WAY, 1.), 12)
    way = np.minimum(way, 99)
    for q in WAYS: way = np.minimum(way, np.minimum(to_line(x, z, along(q, 1.), 12)[0], 99) + .4)
    ground = lambda X, Z: float(l.at(l.H, X, Z))
    all_ = w.inside(lambda X, Z: (X > -134) & (X < 140) & (Z > -135) & (Z < 140))
    before = {q: w.rows[q[0]][q[1]][9:12].copy() for q in all_}
    was = lambda q: float(np.clip(before[q][1] - m['oldat'](m['old'].H, before[q][0], before[q][2]), -.6, .15))
    stays = {q for q in all_ if core(before[q][0], before[q][2]) > .5 and not q[0].startswith('trailStone')}
    spot = lambda F, X, Z: float(bil(F, np.array([(X - x[0, 0])]), np.array([(Z - z[0, 0])]))[0])
    for q in sorted(stays):
        X, Y, Z = before[q]
        if any(q[0].startswith(k[0]) for k in KINDS) and spot(way, X, Z) < (1.9 if q[0][:4] in ('oak_', 'pine', 'birc', 'boul', 'rock') else 1.2): stays.discard(q)      # a path goes here now
        elif abs(ground(X, Z) - m['oldat'](m['old'].H, X, Z)) > .01: w.move(*q, X, ground(X, Z) + was(q), Z)
    # the wreck with all that lies round it, turned half round
    ours = {q for q in all_ if q not in stays and np.hypot(before[q][0] - WAS[0], before[q][2] - WAS[1]) < 19 and not q[0].startswith('trailStone')}
    s = Spread(rng, x, z)
    dB = np.hypot(x - BOG[0], z - BOG[1])
    pool = np.min([np.hypot(x - px, z - pz) - r for px, pz, r in POOLS], 0)
    s.taken |= (K > .45) | (way < 1.7) | (np.hypot(x - WRECK[0], z - WRECK[1]) < 11) | (pool < .8)
    put = []
    for n, i in ours:
        r = w.rows[n][i]
        X, Z = WRECK[0] - (r[9] - WAS[0]), WRECK[1] - (r[11] - WAS[1])
        for q in [r] + ([w.rows[w.grow[n, i]['alt'][0]][int(w.grow[n, i]['alt'][1])]] if (n, i) in w.grow and w.grow[n, i].get('alt') else []): q[[0, 2, 3, 5, 6, 8]] *= -1
        o = w.solid.get((n, i))
        if o: o[0], o[1] = 2 * r[9] - o[0], 2 * r[11] - o[1]
        w.move(n, i, X, ground(X, Z) + was((n, i)), Z)
        put.append((n, X, Z, 1.))
        s.take(X, Z, max(.8, o[2] + .5) if o else .8)
    for q in stays:
        if q in w.solid and core(before[q][0], before[q][2]) < 1: s.take(before[q][0], before[q][2], w.solid[q][2] + .8)
    flat, dry = ss(.80, .90, up), ss(4.5, 10, C)
    bog = ss(BOG[2] + 8, BOG[2] - 2, dB)
    dry = dry * (1 - bog)
    g = noise(x, z, 44, 501) + .45 * noise(x, z, 17, 502)
    # thickets where he would see too far, or run straight
    thick = np.max([np.exp(-((x - px) ** 2 + (z - pz) ** 2) / (2 * r * r)) for px, pz, r in
                    ((-182, 4, 9), (-172, 40, 8), (-156, -8, 8), (-134, 6, 9), (-127, -26, 8), (-88, -44, 9), (-84, 2, 10), (-72, 30, 8), (-84, -80, 13), (-58, 74, 11), (52, 44, 9), (78, 6, 11), (34, -84, 13), (84, -44, 9), (-24, -92, 10))], 0)
    grove = np.maximum(ss(-.12, .28, g), thick ** .7)
    glade = ss(.2, -.12, g) * (1 - thick)
    kind = noise(x, z, 60, 503) + .3 * noise(x, z, 20, 504)          # needles or leaves
    rough = ss(4.6, 8, H)
    foot = np.clip((blur(H, 5) - H) / 2, 0, 1)
    like = {
        'pine': dry * flat * (.04 + grove) * (.15 + ss(-.2, .3, kind + rough * .5)),
        'birch': (dry * flat * (.05 + grove) * (.15 + ss(.25, -.25, kind)) + .16 * bog * ss(8, 0, np.abs(dB - BOG[2]))) * (1 - .5 * rough),
        'oak': dry * flat * (.08 + grove) * ss(.1, -.2, kind) * (1 - rough) * ss(9, 15, C),
        'open': dry * flat * (.2 + glade + ss(5, 2, way) * .5),
        'heath': dry * ss(.72, .86, up) * (rough * 1.2 + .5 * ss(16, 6, C) * ss(0, .4, kind)) + .25 * bog,
        'stone': dry * ss(.6, .8, up) * (.14 + foot * 1.6 + rough * .6 + ss(14, 6, C) * .5),
        'big': dry * ss(.6, .8, up) * (.05 + rough + foot),
        'wall': ss(5, 9, C) * ss(.68, .55, up) * (way > 4),
        'near': dry * ss(.7, .85, up) * (.12 + ss(8, 2.5, way) + foot),
        'wood': dry * flat * (.03 + grove),
        'fern': (dry + .4 * bog) * flat * (.04 + grove ** 1.4),
        'reed': dry * flat * glade * .5 + bog * 1.6 * ss(6, 1, np.maximum(pool, 0)) + bog * .5,
        'beach': (H > .03) * (H < .55) * ss(.8, .9, up) * 1.,
    }
    told = {}
    for word, where, r, many in KINDS:
        L = [q for q in all_ if q[0].startswith(word) and q not in stays and q not in ours]
        src = L or [q for q in all_ if q[0].startswith(word)]
        have = len(L)
        while len(L) < many:
            n, i = src[rng.integers(len(src))]
            L.append((n, w.twin(n, i, 0)))
            before[L[-1]] = before[n, i]
        gone = 0
        for n, i in L:
            size = 1.
            at = s.place(like[where], r)
            if at is None:
                gone += 1
                w.rows[n][i][15] = 1.
                if (n, i) in w.grow: w.home['grow'].remove(w.grow.pop((n, i)))
                if (n, i) in w.solid: w.home['solids'].remove(w.solid.pop((n, i)))
                continue
            X, Z = at
            yaw, off = rng.uniform(0, 2 * np.pi), was((n, i))
            if where == 'wall':
                j, k = int(Z - z[0, 0]), int(X - x[0, 0])
                yaw, off = np.arctan2(-gx[j, k], -gz[j, k]), -.47
            elif word in ('rock_', 'boulder', 'rockFormation'): size = float(rng.uniform(.8, 1.2))
            elif word in ('pine_', 'birch_', 'oak_'): size = float(rng.uniform(.88, 1.12))
            w.move(n, i, X, ground(X, Z) + off, Z, yaw, size)
            put.append((n, X, Z, size))
        told[word] = (have, len(L), gone)
    print(told)
    # the trail stones lead from the wreck to the farm now
    T = along(WAY, 1.)
    T = T[core(T[:, 0], T[:, 1]) < .95]
    L = [q for q in all_ if q[0].startswith('trailStone')]
    while len(L) < 7: L.append((L[0][0], w.twin(*L[0], 0)))
    for (n, i), k in zip(L, np.linspace(26, len(T) - 8, len(L)).astype(int)):
        t = T[k + 2] - T[k - 2]; t /= np.linalg.norm(t)
        X, Z = T[k] + np.array([t[1], -t[0]]) * (1.7 if i % 2 else -1.7)
        w.move(n, i, X, ground(X, Z) - .05, Z, float(rng.uniform(0, 6)))
    left = [q for q in all_ if q not in stays and q not in ours and not any(q[0].startswith(k[0]) for k in KINDS) and not q[0].startswith('trailStone')]
    print('left as they stood:', left)
    w.home['solids'] = [q for q in w.home['solids'] if len(q) > 6 or not (-134 < q[0] < 140 and -135 < q[1] < 140 and core(q[0], q[1]) < .5)]
    h = w.home['lands'][0]
    h.update({'x0': X0, 'z0': Z0, 'x1': X0 + WIDE, 'z1': Z0 + DEEP, 'cx': -50., 'cz': -14., 'r': 150.,
              'water': [{'k': 'lake', 'x': px, 'z': pz, 'r': r, 'y': .74} for px, pz, r in POOLS],
              'wake': [round(WRECK[0] - (83.164 - WAS[0]), 2), round(WRECK[1] - (-1.658 - WAS[1]), 2), 3.1416],
              'way': [[round(float(p[0]), 1), round(float(p[1]), 1)] for p in along(WAY, 1.)[::8]]})
    w.home['J']['P'] = list(WRECK)
    paint(l, m, put, stays, w)


def paint(l, m, put, stays, w):
    x, z = l.grid_s()
    K = core(x, z)
    D = np.full(x.shape, 99.)
    e = noise(x, z, 2.7, 511) * .4 + noise(x, z, 8, 512) * .35
    D = np.minimum(D, np.minimum(to_line(x, z, along(WAY, .4), 5)[0], 99))      # the way from the wreck to the farm; the other paths are laid by tidy.py
    path = 1 - ss(.55, 1.45, D + e)
    C = l.at(l.C, x, z)
    path *= ss(2, 7, C)
    dB = np.hypot(x - BOG[0], z - BOG[1])
    moss = 255 * np.clip(.24 + .4 * noise(x, z, 44, 501) + .35 * noise(x, z, 13, 513) + .5 * ss(BOG[2] + 6, BOG[2] - 6, dB), 0, 1) * ss(5, 12, C)
    S = l.S.astype(float)
    S[..., 3] = S[..., 3] * K + moss * (1 - path) * (1 - K)
    for c in range(3): S[..., c] *= K
    S[..., 0] = np.maximum(S[..., 0], 215 * path)
    l.S = np.clip(np.round(S), 0, 255).astype(np.uint8)
    x, z = l.grid_a()
    K = core(x, z)[..., None]
    N = np.zeros(x.shape + (3,))
    for n, X, Z, size in put: mark(N, x, z, n, X, Z, size)
    N[..., 0] = np.maximum(N[..., 0], 255 * np.clip(l.at(sky_shut(blur(l.H, 2), l.step, (4, 10, 24, 48)), x, z) - .05, 0, .5))
    l.A[..., :3] = np.clip(np.round(np.maximum(l.A[..., :3] * K, N * (1 - K))), 0, 255).astype(np.uint8)


if __name__ == '__main__':
    import sys
    info = json.loads(read('info.json'))
    l, m = make(info, None)
    H = l.H
    land = H > 0
    x, z = l.grid()
    print('land', round(land.sum() / 4), 'm2; from', x[land].min(), 'to', x[land].max(), ',', z[land].min(), 'to', z[land].max(), 'highest', H.max().round(1))
    W = along(WAY, 1.)
    print('from the wreck to the steading', len(W), 'm')
    look(H, .5, sys.argv[1], X0, Z0, lines=4, scale=1.5, marks=[('wreck', [WRECK], (0, 0, 0)), ('steading', [(-8, 18)], (0, 0, 0)), ('knoll', [(-46, -44)], (0, 0, 0)), ('', W, (200, 30, 30))] + [('', along(q, 1.), (230, 120, 40)) for q in WAYS]
         + [('', [q], (30, 90, 200)) for q in [(p[0], p[1]) for p in POOLS]])

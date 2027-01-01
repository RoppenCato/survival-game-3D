"""The mountain of a home water out of a number: its bones are a few backs of land that run down from the top, one of them to the south, where the cave opens under it; ledges and walls; a path that winds up. As today's (mountain.py),
but on whatever ground there is. home_big.py calls it: raise_ before the villages have their ground, climb when the land round it is done."""
from water import *

ROCK = 15.            # metres from one ledge to the next
FRONT = 8., 12.       # the level ground before the cave: so far to either side, so far out


def _bones(x, z, R):
    M = np.zeros(x.shape)
    for r in R:
        for px, pz, ph in along(np.array(r, float), 3.):
            w = 1.02 * ph + 26
            M = np.maximum(M, ph * np.clip(1 - np.hypot(x - px, z - pz) / w, 0, 1) ** 1.42)
    return M


def raise_(l, q, d):
    """The mountain on the land l. q: the plan (home_big.plan): top, mouth. Gives {high, y: how high the cave's floor lies, side: on which side of it the path begins (1: east)}."""
    R, two = d.R, d.two
    (X, Z), (mx, mz) = q['top'], q['mouth']
    a = l._win(X, Z, 250)
    x, z, C, base = l.x[a], l.z[a], l.C[a], l.H[a].copy()
    high = two(124, 147)
    # the backs: one to over the cave; the others where there is land for them, or down into the sea
    u = np.array([mx - X, mz - Z])
    far = np.hypot(*u)
    u /= far
    v = np.array([-u[1], u[0]])
    bow = two(-9, 9)
    south = [(X, Z, high)] + [(*(np.array([X, Z]) + u * far * t + v * bow * np.sin(np.pi * t)), high * h) for t, h in ((.20, .86), (.41, .69), (.62, .52), (.80, .375), (.90, .275))]
    L = [south]
    had = [np.arctan2(u[1], u[0])]
    off = lambda p, q: abs((p - q + np.pi) % (2 * np.pi) - np.pi)
    for _ in range(int(R.integers(3, 5))):
        for _ in range(60):
            b = two(-np.pi, np.pi)
            if min(off(b, o) for o in had) > .85: break
        else: break
        had.append(b)
        r, bend, p = two(118, 168), two(-.5, .5), two(.85, 1.25)
        L.append([(X, Z, high)] + [(X + np.cos(b + bend * t) * r * t, Z + np.sin(b + bend * t) * r * t, high * (.97 * (1 - t) ** p * two(.94, 1.06) + .05)) for t in (.17, .35, .53, .72, .92)])
    k = south[2]                                                     # and one that goes off the southern one, past the cave
    b = np.arctan2(u[1], u[0]) + R.choice((-1, 1)) * two(.75, 1.0)
    L.append([k] + [(k[0] + np.cos(b) * r, k[1] + np.sin(b) * r, k[2] * h) for r, h in ((26, .74), (50, .48), (70, .24))])
    n = l._own()
    wx = noise(x, z, 120, n) * 20 + fbm(x, z, 74, n + 1) * 15 + fbm(x, z, 23, n + 2, 2) * 4.5
    wz = noise(x, z, 120, n + 3) * 20 + fbm(x, z, 74, n + 4) * 15 + fbm(x, z, 23, n + 5, 2) * 4.5
    still = ss(0, 46, np.hypot(x - X, z - Z)) * ss(6, 50, np.hypot(x - mx, z - mz))          # the top and the cave lie where they were planned
    M = _bones(x + wx * still, z + wz * still, L)
    M += np.clip(M / 40, 0, 1) * (fbm(x, z, 34, n + 6) * 5.5 + (1 - np.abs(noise(x, z, 19, n + 7))) ** 2 * 3.4 - 1.8)
    e = noise(x, z, 60, n + 8) * .55
    k = M / ROCK + e
    f = k - np.floor(k)
    step = (np.floor(k) + .30 * f + .70 * ss(.50, .92, f) - e) * ROCK
    M += (step - M) * ss(-.35, .35, noise(x, z, 45, n + 9)) * ss(14, 34, M) * .85
    c = C + noise(x, z, 26, n + 10) * 3
    M = np.maximum(M, 0) * ss(1.5, 17, c)                            # into the sea it goes down in walls, with a narrow beach under them
    M *= (high - float(np.median(base[C > 20]))) / M.max()
    H = np.maximum(base + M * ss(0, 6, M), base)
    # the cave: level ground before it, a wall behind
    dx, dz = x - mx, z - mz
    before = base[(np.hypot(dx, dz - 46) < 14)]
    y = float(np.clip(before.mean() + two(7.5, 10), 14.5, 22))
    out = np.hypot(np.maximum(0, np.abs(dx) - FRONT[0]), np.maximum(0, dz - FRONT[1]))
    rough = noise(x, z, 9, n + 11) * .4 * ss(1, 8, out)
    wing = ss(FRONT[0] + 2, FRONT[0] + 8, np.abs(dx))                # beside it the mountain's foot comes out to the front
    less = y + .62 * out + rough * 2 + 5 * wing * ss(8, 0, dz)
    H = np.where(dz > -1.5, H + (np.minimum(H, less) - H) * ss(44, 26, out), H)
    fan = y - .17 * np.maximum(0, out - 1) + rough                   # what has come down lies as a slope below it
    H = np.where(dz > -1.5, np.maximum(H, np.minimum(fan, H + np.maximum(0, fan - H) * ss(64, 30, np.hypot(dx, dz)))), H)
    back = ss(-1.4, -4.4, dz)
    wall = y + (10.6 + .42 * np.maximum(0, -dz - 4.4) + noise(x, z, 12, n + 12) * 1.2) * back
    H = np.maximum(H, H + (wall - H) * (wall > H) * ss(17, 9, np.abs(dx)) * ss(-40, -24, dz) * (dz < -1.4))
    bulge = (fbm(x, z, 13, n + 15, 2) * 3.4 + 1.2) * ss(5, 10, np.abs(dx))                  # no even wall: it comes forward and draws back beside the mouth
    lean = y + np.interp(bulge - dz, [1, 2, 3, 4, 5.2, 70], [0, 1.2, 5.2, 10, 12.4, 100]) + fbm(x, z, 9, n + 13, 2) * 2.2 * ss(3, 9, -dz)      # it leans back, so that the cave's own stones (caveMouth) stand out of it
    H = np.where(dz < -1, H + (np.minimum(H, lean) - H) * ss(21, 11, np.abs(dx) + noise(x, z, 14, n + 14) * 2), H)
    # the top: where it did come highest, and level there for the cairn
    r = np.hypot(x - X, z - Z)
    F = np.where(r < 60, blur(H, 2), 0)
    j = np.unravel_index(int(np.argmax(F)), F.shape)
    X, Z = float(x[j]), float(z[j])
    r = np.hypot(x - X, z - Z)
    peak = float(H[r < 6].mean()) + 1.2
    H = np.where(r < 120, np.minimum(H, peak - .9 * ss(5, 12, r) - .46 * np.maximum(0, r - 9)), H)
    H = np.where(r < 15, peak + (H - peak) * ss(4.5, 15, r), H)
    k = np.maximum(C, 0)                                             # a beach under the walls
    cap = .17 * k + np.maximum(0, k - 4.) ** 1.5 * 1.1 + .05
    H = np.where((C > 0) & (C < 26) & (H > base + .2), np.minimum(H, cap), H)
    l.H[a] = H
    return dict(high=peak, y=y, top=(X, Z), mouth=(mx, mz), u=u)


def climb(l, m, d):
    """The path up: from the foot by the cave it follows the mountain's side, always climbing about as steeply, and turns in a bow where the side falls into the sea or it has gone far enough. Lays it as a road.
    Gives its points, or None if there is no good one."""
    (X, Z), (mx, mz) = m['top'], m['mouth']
    a = l._win(X, Z, 230)
    x, z = l.x[a], l.z[a]
    r = np.hypot(x - X, z - Z)
    F = blur(l.H[a], 7 / l.step)
    F = F + .45 * (m['high'] * np.clip(1 - r / 190, 0, 1) - F) * ss(0, 30, F - 6)          # so that no hollow or knoll of its side leads it astray
    gz, gx = np.gradient(F, l.step)
    at = lambda G, px, pz: float(bil(G, (np.array([px]) - x[0, 0]) / l.step, (np.array([pz]) - z[0, 0]) / l.step)[0])
    rel = lambda px, pz: (np.degrees(np.arctan2(pz - Z, px - X)) - 90 + 180) % 360 - 180        # the bearing from the top: 0 south, under nought east
    # how far round it may go before the sea is under it
    def good(b):
        t = np.radians(b + 90)
        return min(float(l._at(l.C, np.array([X + np.cos(t) * q]), np.array([Z + np.sin(t) * q]))[0]) for q in (55, 75, 95)) > 11
    lo = next((b + 8 for b in range(0, -126, -4) if not good(b)), -124)
    hi = next((b - 8 for b in range(0, 126, 4) if not good(b)), 124)
    best, out = 1e9, None
    for n in range(26):
        side = 1 if d.R.random() < .5 else -1                        # where it begins: east of the cave, or west
        grade = d.two(.15, .25)
        px, pz = mx + side * 17, mz + 27
        P, way, leg, ends, ok = [(px, pz)], side if d.R.random() < .7 else -side, 0, [], False
        goal = (lo if way < 0 else hi) * d.two(.55, .95)
        while len(P) < 1500:
            h = np.hypot(px - X, pz - Z)
            if h < 6: ok = True; break
            g = np.array([at(gx, px, pz), at(gz, px, pz)])
            s = max(1e-3, np.hypot(*g))
            u = g / s
            if h < 34: u = u * .4 + .6 * np.array([X - px, Z - pz]) / h; u /= np.hypot(*u)
            t = np.array([u[1], -u[0]]) * -way                       # along its side: way under nought goes round to the east
            k = min(1., (grade if h > 30 else .42) / s) if s > .06 else .3
            to = t * np.sqrt(1 - k * k) + u * k
            px, pz = px + to[0], pz + to[1]
            P.append((px, pz))
            b = rel(px, pz)
            leg += 1
            if h > 26 and leg > 24 and (b < goal if way < 0 else b > goal):
                ends.append(len(P) + 6)
                for w in np.linspace(0, np.pi, 13)[1:]:
                    px, pz = px + t[0] * np.cos(w) + u[0] * np.sin(w), pz + t[1] * np.cos(w) + u[1] * np.sin(w)
                    P.append((px, pz))
                way, leg = -way, 0
                goal = (lo if way < 0 else hi) * d.two(.45, .95)
        if not ok: continue
        P = np.array(P + [(X, Z)])
        P = np.array([np.convolve(np.pad(P[:, k], 4, mode='edge'), np.ones(9) / 9, 'valid') for k in (0, 1)]).T
        if l._at(l.C, P[:, 0], P[:, 1]).min() < 7: continue
        y = np.convolve(np.pad(l._at(l.H, P[:, 0], P[:, 1]), 9, mode='edge'), np.ones(19) / 19, 'valid')
        steep = np.abs(y[8:] - y[:-8]) / 8
        L = P[::4]
        D = np.hypot(L[:, None, 0] - L[None, :, 0], L[:, None, 1] - L[None, :, 1]) + 99 * (np.abs(np.arange(len(L))[:, None] - np.arange(len(L))) < 9)
        for e in ends: D[max(0, e // 4 - 6):e // 4 + 7, max(0, e // 4 - 6):e // 4 + 7] = 99
        like = np.percentile(steep, 96) * 6 + max(0, 9 - D.min()) * .5 + abs(len(P) - 640) / 260 + .5 * abs(len(ends) - 3) + 9 * ss(17, 10, np.hypot(P[:, 0] - mx, P[:, 1] - mz - 3).min())
        if like < best: best, out = like, P
    return out


def side_of(l, P, k, far=2.3):
    """A place beside a path at its point k, on its lower side."""
    t = P[min(len(P) - 1, k + 2)] - P[max(0, k - 2)]
    t = t / max(1e-6, np.hypot(*t))
    a, b = P[k] + np.array([t[1], -t[0]]) * far, P[k] - np.array([t[1], -t[0]]) * far
    return a if l.y(*(P[k] + np.array([t[1], -t[0]]) * 3)) <= l.y(*(P[k] - np.array([t[1], -t[0]]) * 3)) else b

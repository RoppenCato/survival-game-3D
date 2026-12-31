"""Bare rock where the ground is too steep for grass, by rule and seed (Floyd, for Angus, GD, 2026-12-31): a slope between a road above and houses or a wall below stands in bands of cliff with ledges between them, and the same faces of stone
stand before every band as before a castle's rock (crag.py, whose Rock goes round a ring; this one takes any slope there is).

    F = cliffs.bands(isle, where, seed)           the ground broken into bands where it is steep, within `where` (0 to 1 on the island's grid); ground that is kept stays
    cliffs.faces(w, isle, F, clear, seed)         their faces, when the ground lies as it will; clear(x, z, r): whether nothing stands so near"""
import numpy as np
from base import ss, blur, noise, bil
from water import yaw_row
from crag import FACES

HIGH = 6.5          # how high a band and its ledge are together


def shoulder(isle, where, L, half, low=3., out=2.2, steep=4.):
    """Rock comes out under a road's edge before it falls: no more than `low` metres down for the first `out` metres, so that the wall that holds the road is a man and a half high and stands on something. L: the road's points (x, z, y); half: half its breadth."""
    L = np.asarray(L, float)
    m = np.asarray(where) & (np.abs(isle.x - L[:, 0].mean()) < np.ptp(L[:, 0]) / 2 + 24) & (np.abs(isle.z - L[:, 1].mean()) < np.ptp(L[:, 1]) / 2 + 24)
    X, Z = isle.x[m], isle.z[m]
    d, y = np.full(X.shape, 1e9), np.zeros(X.shape)
    for q in L:
        e = np.hypot(X - q[0], Z - q[1])
        d, y = np.where(e < d, e, d), np.where(e < d, q[2], y)
    up = y - low - steep * np.maximum(0, d - half - out)
    isle.H[m] = np.where((isle.kept[m] < .5) & (y - isle.H[m] > low + 1.) & (d < half + 16), np.maximum(isle.H[m], up), isle.H[m])


def bands(isle, where, seed=1, high=HIGH, least=.8, wide=5.):
    """least: how steep it must be (metres down in one along); wide: no smaller a patch than about so many metres across."""
    n = lambda m: max(1, int(round(m / isle.step)))
    H = blur(isle.H, n(1.5))
    steep = blur(np.hypot(*np.gradient(H, isle.step)), n(1.5))
    free = blur((isle.kept < .5) * 1., n(1.))
    how = ss(least, least + .3, steep) * (np.asarray(where) > .5) * ss(.75, 1., free)
    how = np.minimum(how, ss(.45, .75, blur((how > .5) * 1., n(wide / 2))))          # a patch, not a scrap between two houses
    k = H / high + noise(isle.x, isle.z, 26, seed) * .32 + noise(isle.x, isle.z, 9, seed + 1) * .07
    f = k - np.floor(k)
    up = (np.floor(k) + .26 * f + .74 * ss(.50, .86, f) - k) * high          # flat below, then the cliff, and at its top the next ledge
    isle.H = isle.H + up * how
    return dict(k=k, how=how, high=high, edge=.86, seed=seed)


def faces(w, isle, F, clear, seed=1, least=2.4):
    """Faces along every band's upper edge, one after the other. Gives how many."""
    rng, at = np.random.default_rng([seed, 5]), lambda G, p: float(bil(G, np.array([(p[0] - isle.x0) / isle.step]), np.array([(p[1] - isle.z0) / isle.step]))[0])
    gz, gx = np.gradient(F['k'], isle.step)
    f = F['k'] - np.floor(F['k'])
    J, I = np.nonzero((np.abs(f - F['edge']) < .10) & (F['how'] > .55))
    todo = np.stack([isle.x[J, I], isle.z[J, I]], 1)
    level = np.floor(F['k'][J, I])
    left, done, n = np.ones(len(todo), bool), [], 0
    def on(p, want):
        """Back on to the band's edge from close by."""
        for _ in range(6):
            g = np.array([at(gx, p), at(gz, p)])
            p = p - np.clip((at(F['k'], p) - want) / max(1e-4, g @ g), -3, 3) * g
        return p
    def set_(p, last):
        """One face before the edge at p. Gives its width, or nothing where there is no fall or no room."""
        nonlocal n
        o = -np.array([at(gx, p), at(gz, p)])
        o = o / max(1e-6, np.hypot(*o))
        e = np.array([-o[1], o[0]])
        name = str(rng.choice([q for q in FACES if q != last]))
        wide, high = FACES[name]
        sx = rng.uniform(.82, 1.05)
        top = isle.y(*(p - o * .6))
        drop = top - min(isle.y(*(p + o * g)) for g in (2.2, 3.4))
        if drop < least or not all(clear(*(p + o * 1.6 + e * u * wide * sx * .5), 1.) for u in (-.9, 0, .9)): return None
        sy = float(np.clip((drop + 1.8) / high, .5, 1.3))
        q, c = p + o * 1.15, .90 + .14 * rng.random()
        w.row(name, yaw_row(float(np.arctan2(o[0], o[1])), sx, sy, float(rng.uniform(.85, 1.1))), (q[0], top + .4 * sy, q[1]), [v * c for v in (.93, .96, 1.03)])
        g = q + o * .9
        w.walls.append([*np.round((*(g - e * wide * sx * .42), *(g + e * wide * sx * .42)), 3), 1.0, round(top - .7 * sy, 3), round(top + .4 * sy - high * sy, 3), 0.])
        n += 1
        return wide * sx, name
    while left.any():
        i = int(rng.choice(np.nonzero(left)[0]))
        want, start = level[i] + F['edge'], todo[i]
        for way in (1, -1):
            p, last, idle = on(start, want), None, 0
            if way < 0: p = on(p + first * -1, want) if first is not None else p
            first = None
            for _ in range(60):
                if at(F['how'], p) < .5 or any(np.hypot(*(p - q)) < r for q, r in done): break
                got = set_(p, last)
                step = got[0] * rng.uniform(.80, .94) if got else 2.2
                if got:
                    last = got[1]
                    done.append((p.copy(), got[0] * .42))
                g = np.array([at(gx, p), at(gz, p)])
                e = np.array([-g[1], g[0]]) / max(1e-6, np.hypot(*g)) * way * step
                if first is None: first = e.copy()
                near = np.hypot(*(todo - p).T) < 4.5
                left &= ~(near & (level == level[i]))
                p = on(p + e, want)
        left[i] = False
    return n

"""Before a town's walls, by rule and seed (Floyd, for Angus, GD, 2026-12-31): lanes of low timber houses along the roads that lead up to its gates, a dry ditch under the wall with the ground left uncut before each gate,
kale and barley in small fenced plots on the open side, and what waits before a gate: a carrier's wagon, a trough, a well, a stall under a tree. No house stands nearer the wall than BARE: an enemy finds no cover there.
What lies between the houses is laid by yards.dress, as in the villages. south.py builds Steinborg's with it, grow_town.py that of any town. Turns in degrees, 0 south, 90 east."""
import numpy as np
from water import *
import south_kit as kit

BARE = 15.                                            # so many metres of open ground before the wall
# who lives outside: those with fire, smoke, smells or beasts, and those who have no money for a plot within (the shares are mine)
FISHERS = ('city_poor_2', 'city_narrow_4', 'city_poor_1', 'city_broad_1', 'city_shed_1', 'city_narrow_2', 'city_potter_1', 'city_poor_2', 'city_cooper_1', 'city_narrow_1', 'city_bath_1', 'city_poor_1', 'city_broad_2', 'city_dyer_1')
CARTERS = ('city_smithy_1', 'city_poor_1', 'city_stable_1', 'city_narrow_1', 'city_broad_2', 'city_shed_2', 'city_poor_2', 'city_narrow_3', 'city_cooper_1', 'city_broad_1', 'city_poor_1', 'city_narrow_2', 'city_shed_1', 'city_weaver_1')
WORK = {'smithy': 'smith', 'potter': 'merchant', 'dyer': 'weaver', 'weaver': 'weaver', 'cooper': 'smith', 'stable': 'farmer', 'shed': 'thrall', 'bath': 'merchant'}


def far_(P):
    """A line of points half a metre apart, and how far along it one is."""
    P = along(np.array(P, float), .5)[:, :2]
    return P, np.concatenate([[0], np.cumsum(np.hypot(*np.diff(P, axis=0).T))])


def houses(p, way, kinds, rng, name, wide=4., sides=(1, -1), back=(.5, 2.0), gap=(1.0, 3.6), yard=(6., 10.), keep=(), wall=(), start=3., turn=4., steep=2.2, zone='wall', off=0, cls='fisher', step_=None):
    """Low houses on both sides of a way, close to one another as where land is dear: three or four with a hand's breadth or a cart's between them, then a yard's room. Each front steps a little before or behind the last one and stands a few degrees askew.
    keep: places nobody builds on (x, z, r); wall: the wall's line, from which they stay BARE away. step_: how far a doorstep may lie over or under the street before it, None for wherever the ground is. Gives the lots."""
    P, L = far_(way)
    on = lambda t: np.array([np.interp(t, L, P[:, 0]), np.interp(t, L, P[:, 1])])
    W = along(np.array(wall, float), 1.)[:, :2] if len(wall) else np.array([[1e6, 1e6]])
    out, n = [], off
    for side in sides:
        t, left, step = start + float(rng.uniform(0, 3)), int(rng.integers(2, 5)), float(rng.uniform(.2, .8))
        while t < L[-1] - 3:
            done = False
            for tries in range(3):                                      # a smaller one where the first has no room
                k = kinds[(n + tries * 3) % len(kinds)]
                w, d = kit.size(k)
                m = t + w / 2
                if m + w / 2 > L[-1] - 1: continue
                u = on(m + 1.5) - on(m - 1.5)
                u /= np.hypot(*u)
                v = np.array([-u[1], u[0]]) * side
                c = on(m) + v * (wide / 2 + .5 + back[0] + (back[1] - back[0]) * step + d / 2)
                a = float(np.degrees(np.arctan2(-v[0], -v[1])) + rng.uniform(-turn, turn))
                if np.hypot(*(W - c).T).min() < BARE + d / 2 or any(np.hypot(c[0] - q[0], c[1] - q[1]) < q[2] + max(w, d) / 2 for q in keep): continue
                kind = kit.clad(p.w, k, float(c[0]), float(c[1]), zone)
                if not p.free(kind, *c, a, gap=.35, steep=steep, dry=1.2): continue
                what = next((c_ for s, c_ in WORK.items() if s in k), cls)
                y = None
                if step_ is not None:
                    y0, l = p.isle.y(*on(m)), p.isle
                    q = deep_in(l.x[l._win(*c, 12)], l.z[l._win(*c, 12)], Box(*c, w, d, a), 4.) > 0
                    y = float(np.clip(l.H[l._win(*c, 12)][q].mean(), y0 - step_, y0 + step_))
                p.house(kind, float(c[0]), float(c[1]), a, y, edge=2.6, name=f'{name}{len(out)}', what=what, kit=k, street=name)
                out.append(p.lots[-1])
                n, done, left = n + 1, True, left - 1
                step = float(np.clip(step + rng.choice((-1., 1.)) * rng.uniform(.25, .6), 0, 1))
                t += w + float(rng.uniform(*(gap if left > 0 else yard)))
                if left <= 0: left = int(rng.integers(2, 5))
                break
            if not done: t += .8
    return out


def ditch(ak, wall, gates=(), out=7.4, wide=4.6, deep=1.5, side=1, ends=6., dry=None):
    """A dry ditch along the outside of a wall's line, grass in it; before each gate (x, z, how broad) the ground is left as it was, and one walks over. side: 1 outside to the left as one goes along the line, -1 to the right. dry: it is dug no deeper than so high over the sea, or water would stand in it."""
    P = along(np.array(wall, float), 1.)[:, :2]
    T = np.gradient(P, axis=0)
    T /= np.maximum(1e-9, np.hypot(*T.T))[:, None]
    for _ in range(6): T = np.vstack([T[:1], (T[:-2] + T[1:-1] * 2 + T[2:]) / 4, T[-1:]])          # round the corners
    Q = P + np.stack([T[:, 1], -T[:, 0]], 1) * side * out
    D, K = near_line(ak.x, ak.z, Q, wide / 2 + 3)
    k = ss(wide / 2, wide / 2 * .22, D)
    L = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(Q, axis=0).T))])
    k = k * ss(0, ends, L[K]) * ss(L[-1], L[-1] - ends, L[K])
    for x, z, r in gates: k = k * ss(r / 2, r / 2 + 2.6, np.hypot(ak.x - x, ak.z - z))
    bank = ss(1.7, .3, np.abs(D - wide / 2 - .7)) * (D > wide / 2 - .4) * (k < .05) * .28          # what was dug out lies along its edges
    for x, z, r in gates: bank = bank * ss(r / 2 + 1, r / 2 + 4, np.hypot(ak.x - x, ak.z - z))
    ak._add(-deep * k if dry is None else -np.minimum(deep, np.maximum(0, ak.H - dry)) * k)
    ak._add(bank * ss(0, ends, L[K]) * ss(L[-1], L[-1] - ends, L[K]))
    ak.busy |= k > .15
    return Q


def plots(p, spots, rng):
    """Small fenced plots of kale and barley: (x, z, wide, deep, turn, kind)."""
    n = 0
    for x, z, wd, dp, a, k in spots:
        l = p.isle
        m = deep_in(l.x, l.z, Box(x, z, wd + 1.2, dp + 1.2, a), 4.) > 0
        if l.busy[m].any() or np.ptp(l.H[m]) > 3.4: continue
        l.field(x, z, wd, dp, k, a, fence=True)
        n += 1
    return n


def waits(later, w, p, L):
    """What stands before a gate: (shape, x, z, turn); the city's own pieces as pieces, all else as things."""
    for n, x, z, t, *s in L:
        if n.startswith('city_'): later(w, n, x, z, None, np.radians(t), p)
        else: p.put(n, x, z, t, *s)
        p.isle.busy[p.isle._win(x, z, 1)] = True

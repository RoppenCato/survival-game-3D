"""The rock under a castle, by rule and seed (Lloyd, for Angus, GD, 2026-12-31): it falls from the ring's feet in bands of cliff with ledges between them, split by gullies, down to whatever ground there is; faces of limestone (tools/sculpt/city_crag.py)
stand before every band, fallen blocks lie at its foot, bushes and a pine or two on its ledges. Streets, houses and the way to the gate keep the ground they have.

    R = Rock(P, seed)                             P: the ring's pieces (south_wall.py)
    H = R.shape(x, z, H, kept)                    the heights with the rock in them; kept: where the ground must stay as it is
    R.dress(w, isle, clear)                       its faces, blocks and bushes, when the ground lies as it will; clear(x, z, r): whether nothing stands so near"""
import json
import os
import numpy as np
from base import ss
from water import deep_in, yaw_row

REACH = {'broad': 7.6, 'strong': 6.4, 'open': 6.4, 'square': 7.6, 'slim': 5.6, 'watch': 5.0, 'cgate': 5.4}          # how far out from its middle a piece's foot goes; a length of wall 2.9
FACES = {'city_crag_1': (9.0, 10.0), 'city_crag_2': (7.0, 8.0), 'city_crag_3': (10.0, 12.5), 'city_crag_4': (5.6, 7.0), 'city_crag_5': (12.6, 12.0), 'city_crag_6': (8.8, 9.0)}          # how wide and how high each is; the last two are one broad smooth sheet
BROAD = ('city_crag_5', 'city_crag_6')
TONES = ((1.14, 1.05, .90), (.62, .66, .74), (1.22, 1.06, .82), (.80, .86, .95), (1.28, 1.18, 1.0), (.68, .67, .66))          # the beds it was laid down in: warmer and paler, darker and cooler, one over the other
STEEP = 1.3          # so many metres out from edge to foot of a band


class Taken:
    """What ground is taken already, on a grid half a metre fine: add(where, more) in the ways of water.py, clear(x, z, r)."""
    def __init__(s, x0, z0, x1, z1):
        s.x0, s.z0 = x0, z0
        s.x, s.z = np.meshgrid(np.arange(x0, x1, .5), np.arange(z0, z1, .5))
        s.d = np.full(s.x.shape, -20.)

    def add(s, where, more=0.):
        s.d = np.maximum(s.d, deep_in(s.x, s.z, where, 8.) + more)
        return s

    def clear(s, x, z, r=0.):
        i, j = int(round((x - s.x0) / .5)), int(round((z - s.z0) / .5))
        return 0 <= j < s.d.shape[0] and 0 <= i < s.d.shape[1] and s.d[j, i] < -r


def feet(P):
    """The ring as points half a metre apart: x, z, how high its foot stands there, how far out it reaches."""
    import south_wall as rampart
    o = []
    for q in P:
        half = rampart.SPAN.get(q['k'], 6.) / 2
        c = np.array([np.cos(q['h']), np.sin(q['h'])])
        for u in np.linspace(-half, half, int(half * 4) + 1):
            y = q['y'] + (rampart.STEP * np.clip(q['step'] * u / 6 + .5, 0, 1) if q['step'] else 0.)
            if q['k'] in REACH and q['k'] != 'cgate': u = 0.
            o.append((q['x'] + c[0] * u, q['z'] + c[1] * u, y, REACH.get(q['k'], 2.9)))
    return np.array(o)


class Rock:
    def __init__(s, P, seed=1, n=3, bands=(6.0, 10.5), ledge=(1.6, 4.2), slope=1.25, inner=None):
        """bands: how high a cliff is, at least and at most; ledge: how broad what lies between two; n: how many bands there may be; slope: how steep it goes on below them; inner: the pieces of the ring alone, if P has more."""
        s.F, s.rng, s.n, s.slope = feet(P), np.random.default_rng(seed), n, slope
        s.c = s.F[:, :2].mean(0) if inner is None else feet(inner)[:, :2].mean(0)
        wave = lambda k: [(s.rng.uniform(.3, 1.) / np.sqrt(m), m, s.rng.uniform(0, 6.28)) for m in k]
        s.waves = [wave((2, 3, 5, 9)) for _ in range(2 * n + 1)]
        s.lim = [r for _ in range(n) for r in (bands, ledge)]
        s.gully = [(a + s.rng.uniform(-.2, .2), s.rng.uniform(1.6, 3.2), s.rng.uniform(.030, .055)) for a in np.arange(5) * 1.2566 + s.rng.uniform(0, 1.2)]

    def turn(s, x, z): return np.arctan2(np.asarray(z) - s.c[1], np.asarray(x) - s.c[0])

    def _w(s, i, a):
        v = sum(k * np.sin(m * a + f) for k, m, f in s.waves[i])
        return np.clip(.5 + v * .42, 0, 1)

    def steps(s, a):
        """What a band and a ledge measure at this turn: high, broad, high, broad ..."""
        return [lo + (hi - lo) * s._w(i, a) for i, (lo, hi) in enumerate(s.lim)]

    def edge(s, a):
        """How far out from the ring's feet the rock begins to fall."""
        a = np.asarray(a, float)
        e = .7 + 1.7 * s._w(-1, a)
        for g, d, w in s.gully: e = e - .5 * np.exp(-(np.angle(np.exp(1j * (a - g))) / w) ** 2)
        return e

    def off(s, x, z):
        """Metres out from the ring's feet, and how high they stand there."""
        x, z = np.asarray(x, float), np.asarray(z, float)
        d, y = np.full(x.shape, 1e9), np.zeros(x.shape)
        for fx, fz, fy, r in s.F:
            e = np.hypot(x - fx, z - fz) - r
            m = e < d
            d, y = np.where(m, e, d), np.where(m, fy, y)
        return d, y

    def fall(s, d, a):
        """How far below the ring's feet the rock lies d metres out from them."""
        e, y = s.edge(a), .25 + 0 * d
        for i, v in enumerate(s.steps(a)):
            if i % 2 == 0:
                y = y + v * ss(0, STEEP, d - e)
                e = e + STEEP
                for g, k, w in s.gully: e = e - k * .5 * np.exp(-(np.angle(np.exp(1j * (a - g))) / w) ** 2) * (i > 0)
            else:
                y = y + .16 * np.clip(d - e, 0, v)
                e = e + v
        return y + np.clip(d - e, 0, None) * s.slope

    def shape(s, x, z, H, kept):
        """The heights with the rock in them. The ring's own ground is level with its feet."""
        out = H.copy()
        near = (np.abs(x - s.c[0]) < np.ptp(s.F[:, 0]) / 2 + 40) & (np.abs(z - s.c[1]) < np.ptp(s.F[:, 1]) / 2 + 40)
        d, y = s.off(x[near], z[near])
        rock = y - s.fall(np.maximum(d, 0), s.turn(x[near], z[near]))
        h, k = H[near], kept[near]
        out[near] = np.where((d < .5) & ~k, y - .2, np.where(k, h, np.maximum(h, np.where(d < 34, rock, -1e9))))
        return out

    def line(s, k, n=720):
        """The upper edge of band k all round, as points a turn's part from each other: x, z, how high the ring stands there, how far down the edge lies."""
        a = np.linspace(-np.pi, np.pi, n, endpoint=False)
        r = np.arange(8, 90, .25)
        d, y = s.off(s.c[0] + np.cos(a)[:, None] * r, s.c[1] + np.sin(a)[:, None] * r)
        v = s.steps(a)
        e = s.edge(a) + sum(v[i] if i % 2 else STEEP for i in range(2 * k))
        i = np.array([np.nonzero(q <= f)[0].max() for q, f in zip(d, e)])
        return np.stack([s.c[0] + np.cos(a) * r[i], s.c[1] + np.sin(a) * r[i], y[np.arange(n), i], .25 + 0 * a + sum(v[i] * (.16 if i % 2 else 1.) for i in range(2 * k))], 1)

    first = 0
    def tone(s, p):
        """Its colour at a height: the beds dip a little to one side, so that no band has one colour all round."""
        v = (p[1] + 1.6 * np.sin(s.turn(p[0], p[2]) * 2 + s.first) + .06 * (p[0] - s.c[0])) / 5.2 + s.first
        a, b = np.array(TONES[int(np.floor(v)) % 6]), np.array(TONES[int(np.floor(v) + 1) % 6])
        return a + (b - a) * ss(.62, 1., v % 1)

    def dress(s, w, isle, clear, place=None):
        """Its faces of stone, a row before every band, where the ground falls away under them; what fell from them; what grows on the ledges. Gives how many faces."""
        rng, n, foot, first = s.rng, 0, [], int(s.rng.integers(6))
        tone, s.first = s.tone, first
        for k in range(s.n):
            L = s.line(k)
            far = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(np.vstack([L, L[:1]])[:, :2], axis=0).T))])
            t, last, broad = rng.uniform(0, 4), None, 0.
            while t < far[-1] - 2:
                # mostly blocks; after some twenty metres of them one broad smooth face, where the cliff is high enough to show it
                sheet = broad > 15. and rng.random() < .55
                kinds = [f for f in FACES if f != last and (f in BROAD) == sheet]
                name = kinds[int(rng.integers(len(kinds)))]
                wide, high = FACES[name]
                sx = rng.uniform(.88, 1.12)
                i = [int(np.searchsorted(far, (t + u * wide * sx) % far[-1])) % len(L) for u in (0., .25, .5, .75, 1.)]
                Q = L[i]
                p, e = Q[2, :2], Q[4, :2] - Q[0, :2]
                e = e / max(1e-6, np.hypot(*e))
                o = np.array([e[1], -e[0]])
                if o @ (p - s.c) < 0: o = -o
                top = (Q[:, 2] - Q[:, 3]).min()
                below = min(float(isle.y(*(p + o * g))) for g in (1.8, 2.8))
                drop = top - below
                if name in BROAD and drop < 5.: broad = 0.; continue
                out = .75 + .7 * max(0., float(((Q[:, :2] - p) @ o).max()))          # it stands before the slope, not in it: the ground under an edge comes out some two metres to its foot
                if drop < 2.2 or not all(clear(*(p + o * (1.0 + out) + e * u * wide * sx * .5), 1.3) for u in (-.9, 0, .9)):
                    t += 2.2
                    continue
                sy = np.clip((drop + 1.6) / high, .55, 1.35)
                a, c = float(np.arctan2(o[0], o[1])), .92 + .12 * rng.random()
                at = p + o * (out + rng.uniform(-.1, .45))
                up = top + rng.uniform(.1, .75) * sy
                w.row(name, yaw_row(a, sx, sy, rng.uniform(.9, 1.15)), (at[0], up, at[1]), [v * c for v in tone((at[0], up - drop * .4, at[1]))])
                f = at + o * .9
                w.walls.append([*np.round((*(f - e * wide * sx * .42), *(f + e * wide * sx * .42)), 3), 1.0, round(top - .7 * sy, 3), round(top + .55 * sy - high * sy, 3), 0.])
                if drop > 3.:
                    g = at + o * (2.0 + STEEP * .4)
                    if s.F is not None and float(isle.y(*g)) - float(isle.y(*(g + o * 3.))) < 2.4: foot.append((g, o, drop))
                for _ in range(2):          # the turf of the ledge leans out over it: from below, a line of green along the top of a band
                    if rng.random() > (.62 if name in BROAD else .5): continue
                    v = rng.uniform(-.36, .36) * wide * sx
                    q = at + e * v - o * rng.uniform(.15, .5)
                    w.row(f'city_cragSod_{rng.integers(1, 3)}', yaw_row(a + rng.uniform(-.12, .12), rng.uniform(.8, 1.25), rng.uniform(.7, 1.25), rng.uniform(1.0, 1.5)), (q[0], up - rng.uniform(.0, .3), q[1]), [.90 + .2 * rng.random()] * 3)
                if drop > 3.5 and rng.random() < .5:          # ivy hangs down from it
                    v = rng.uniform(-.34, .34) * wide * sx
                    q = at + e * v - o * .35
                    w.row(f'city_cragGreen_{rng.integers(1, 3)}', yaw_row(a, rng.uniform(.9, 1.35), rng.uniform(.8, 1.3), 1.), (q[0], up - rng.uniform(.0, .6), q[1]), [.92 + .16 * rng.random()] * 3)
                n, last = n + 1, name
                broad = 0. if name in BROAD else broad + wide * sx
                t += wide * sx * rng.uniform(.80, .97)
            # what found hold in the cracks and on the ledge over this band: seen from below it stands before the next face up
            t = rng.uniform(0, 3)
            while k and t < far[-1]:
                i = int(np.searchsorted(far, t)) % len(L)
                a = s.turn(*L[i, :2])
                q = L[i, :2] - np.array([np.cos(a), np.sin(a)]) * rng.uniform(-.1, .9)
                u = rng.random()
                kind, size = (f'bush_{rng.integers(1, 4)}', (.9, 1.6)) if u < .50 else (f'birch_{rng.integers(1, 4)}', (.30, .50)) if u < .62 else (f'pine_{rng.integers(1, 4)}', (.26, .42)) if u < .70 else (f'juniper_{rng.integers(1, 4)}', (.8, 1.3)) if u < .86 else (f'heather_{rng.integers(1, 4)}', (.9, 1.4)) if u < .92 else (f'fern_{rng.integers(1, 4)}', (.9, 1.3))
                if clear(*q, 1.4): isle.put(kind, *q, float(rng.uniform(0, 360)), float(rng.uniform(*size)))
                t += rng.uniform(1.4, 5.2) if np.sin(a * 5 + first + k) > -.3 else rng.uniform(4., 9.)          # thick in some places, bare in others
        # what fell from it: small stones in fans where a cliff meets the ground, larger ones farther out
        for q, o, drop in foot:
            if not clear(*q, 2.2): continue
            u = rng.random()
            if u < .62:
                e, g = np.array([o[1], -o[0]]), rng.uniform(.75, 1.15)
                z = lambda v: float(isle.y(*(q + v)))
                r = f'city_scree_{1 if drop > 5.5 and rng.random() < .7 else 2}'
                down, along = (z(o * 1.4) - z(-o * 1.4)) / 2.8, (z(e * 1.8) - z(-e * 1.8)) / 3.6
                if abs(down) > 1.1 or abs(along) > .8: continue
                w.row(r, (e[0] * g, along * g, e[1] * g, 0, g, 0, o[0] * g, down * g, o[1] * g), (q[0], z(q * 0) - .04, q[1]), [v * (.94 + .1 * rng.random()) for v in tone((q[0], z(q * 0) + drop * .4, q[1]))])
                isle.paint('gravel', (*q, 2.6 * g), 1.8, .75)
            elif u < .9:
                q = q + o * rng.uniform(.6, 3.5)
                if clear(*q, 1.8): isle.put(f'boulder_{rng.integers(1, 7)}' if u < .8 else f'rockFormation_{rng.integers(1, 7)}', *q, float(rng.uniform(0, 360)), float(rng.uniform(.6, 1.7)) if u < .8 else float(rng.uniform(.5, .9)))
        return n


class Same:
    """Hands what cliffs.faces sets on to the water, in the colours of this rock's beds and with turf and ivy over its edges, so that the slope below a castle is the same rock as the one it stands on: cliffs.faces(crag.Same(w, rock), ...)."""
    def __init__(s, w, rock, seed=7):
        s.w, s.rock, s.walls, s.rng = w, rock, w.walls, np.random.default_rng([seed, 41])

    def row(s, name, m, at, col):
        r, k = s.rng, .92 + .12 * s.rng.random()
        s.w.row(name, m, at, [v * k for v in s.rock.tone((at[0], at[1] - 2.5, at[2]))])
        m = np.array(m)
        x, z = m[[0, 2]] / np.hypot(*m[[0, 2]]), m[[6, 8]] / np.hypot(*m[[6, 8]])          # along the face, and out of it
        a, wide = float(np.arctan2(z[0], z[1])), FACES[name][0] * np.hypot(*m[[0, 2]])
        for n, share, up in ((f'city_cragSod_{r.integers(1, 3)}', .6, (.7, 1.25)), (f'city_cragGreen_{r.integers(1, 3)}', .4, (.8, 1.3))):
            if r.random() > share: continue
            q = np.array([at[0], at[2]]) + x * r.uniform(-.34, .34) * wide - z * r.uniform(.2, .45)
            s.w.row(n, yaw_row(a, r.uniform(.85, 1.3), r.uniform(*up), r.uniform(1., 1.4)), (q[0], at[1] - r.uniform(0, .4), q[1]), [.92 + .16 * r.random()] * 3)


DEEP = 1.0          # so far under the ground its lower edge goes


def rooted(w):
    """Asks for it once, when all of the water stands."""
    if getattr(w, '_rooted', False): return
    w._rooted = True
    def go(w):
        for i in w.isles:
            d, u = root(w, i)
            if d or u: print(f'{i.name}: {d} faces of rock drawn down into the ground, {u} with another before their foot')
            d, u = laid_down(w, i)
            if d or u: print(f'{i.name}: {d} turfs and trails of ivy laid down on the rock under them, {u} taken away that had none')
    w.last = [*getattr(w, 'last', []), go]


def root(w, isle):
    """Every face of rock on the island goes down into the ground under it, a metre deep (Angus, GD, 2026-12-31): the ground is not level under so broad a face, and some had their lower edge over it, by up to four metres. One that is
    a little short is drawn down; under one that would be stretched too far stands another, a step out from it, with turf on its ledge. Last of all, by where each stands: no dice are thrown and nothing else moves. Gives how many of each."""
    drawn = under = 0
    for name, (wide, high) in FACES.items():
        b = w.stock.box(name)
        for r in list(w.rows.get(name, [])):
            m = np.asarray(r[:9], float)
            sx, sy, sz = float(np.hypot(m[0], m[2])), float(m[4]), float(np.hypot(m[6], m[8]))
            x, z = m[[0, 2]] / sx, m[[6, 8]] / sz
            at = np.array([r[9], r[11]], float)
            if not (isle.x0 + 1 < at[0] < isle.x1 - 1 and isle.z0 + 1 < at[1] < isle.z1 - 1): continue
            low = min(float(isle.y(*(at + x * sx * u + z * sz * v))) for u in np.linspace(b[0] * .94, b[1] * .94, 7) for v in (0., .4, .8)) - DEEP          # (farther out is the next band's edge, which has faces of its own)
            need = (float(r[10]) - low) / -b[4]
            if need <= sy: continue
            foot = float(r[10]) + b[4] * sy
            if need <= sy * 1.25 or need <= .9:
                r[4] = need
                drawn += 1
            else:
                k = int(round(at[0] * 7 + at[1] * 13))          # its own turn of the dice: where it stands
                n = min((f for f in FACES if f != name and f not in BROAD), key=lambda f: abs(np.log(sx * wide / FACES[f][0])))
                c, up = w.stock.box(n), foot + 2.2
                p = at + z * .35 * sz
                sy2, sx2 = max(.55, (up - low) / -c[4]), sx * wide / FACES[n][0] * .96
                w.row(n, yaw_row(float(np.arctan2(z[0], z[1])), sx2, sy2, sz * 1.05), (p[0], up, p[1]), list(r[12:15]))
                q = p + x * ((k % 5) / 5 - .4) * wide * sx * .5
                w.row(f'city_cragSod_{k % 2 + 1}', yaw_row(float(np.arctan2(z[0], z[1])), 1.1, 1., 1.3), (q[0], up - .1, q[1]), (1., 1., 1.))
                under += 1
            f = at + z * .9                                     # what stops people goes as deep
            for e in w.walls:
                if e[4] == 1.0 and abs((e[0] + e[2]) / 2 - f[0]) < .05 and abs((e[1] + e[3]) / 2 - f[1]) < .05: e[6] = round(min(e[6], low), 3)
    return drawn, under


def laid_down(w, isle):
    """What lies on the rock's edge touches it: turf and ivy were set by the height a face has in its middle, and where its edge dips the turf hung in the air, some by a metre. How high each face is, square by square, and where turf and
    ivy touch, stands in crag_tops.json (crag_tops.gd measures it). A turf goes down until it does; ivy with nothing to hold by within half a metre is taken away."""
    T = json.load(open(os.path.join(os.path.dirname(__file__), 'crag_tops.json'), encoding='utf8'))
    rocks = []
    for n in FACES:
        t = T[n]
        g = np.array([np.nan if v is None else v for v in t['top']], float).reshape(t['nz'], t['nx'])
        for r in w.rows.get(n, []):
            m = np.asarray(r[:9], float).reshape(3, 3)
            rocks.append((float(r[9]), float(r[11]), float(r[10]), float(m[1, 1]), np.linalg.inv(m[[0, 2]][:, [0, 2]]), t, g))
    if not rocks: return 0, 0
    at = np.array([q[:2] for q in rocks])

    def under(P):
        """What is under those places: the ground, or the rock over it."""
        h = np.array([float(isle.y(*p)) for p in P])
        for k in np.nonzero(np.hypot(*(at - P.mean(0)).T) < 11.)[0]:
            x, z, y, sy, back, t, g = rocks[k]
            q = (P - (x, z)) @ back
            i, j = np.floor((q[:, 0] - t['x0']) * t['per']).astype(int), np.floor((q[:, 1] - t['z0']) * t['per']).astype(int)
            on = (i >= 0) & (j >= 0) & (i < t['nx']) & (j < t['nz'])
            v = np.full(len(P), -1e9)
            v[on] = np.nan_to_num(g[j[on], i[on]], nan=-1e9) * sy + y
            h = np.maximum(h, v)
        return h

    down = gone = 0
    for n in ('city_cragSod_1', 'city_cragSod_2', 'city_cragGreen_1', 'city_cragGreen_2'):
        S, keep = np.array(T[n], float), []
        for r in w.rows.get(n, []):
            if not (isle.x0 + 3 < r[9] < isle.x1 - 3 and isle.z0 + 3 < r[11] < isle.z1 - 3) or (float(r[9]), float(r[11])) in getattr(w, '_held', ()): keep.append(r); continue          # (a house's wall holds it)
            m = np.asarray(r[:9], float).reshape(3, 3)
            P = S[:, :2] @ m[[0, 2]][:, [0, 2]] + (r[9], r[11])
            air = float((S[:, 2] * m[1, 1] + r[10] - under(P)).min())
            if air > .5 and 'Green' in n: gone += 1; continue
            if air > .03: r[10] -= air + .04; down += 1
            keep.append(r)
        if n in w.rows: w.rows[n][:] = keep
    return down, gone

"""What the world's tools share: the land as it was exported (assets/world/), read, changed and written into game/data; noise, blurs, distances. Only numpy."""
import gzip, json, os
import numpy as np

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
FROM, TO = os.path.join(ROOT, 'assets/world'), os.path.join(ROOT, 'game/data')


def read(n):
    with gzip.open(os.path.join(FROM, n + '.gz')) as f: return f.read()


def write(n, b):
    with open(os.path.join(TO, n + '.gz'), 'wb') as f: f.write(gzip.compress(b, 9, mtime=0))


class Land:
    """One island: H its height and C the metres to its shore, on a grid; S what is painted on it (earth, gravel, ash, moss); A what darkens it (shade, bare of grass, fallen leaves)."""
    def __init__(s, info, i):
        s.i, s.q = i, info['lands'][i]
        q = s.q
        a = np.frombuffer(read(f'land{i}_h.bin'), np.float32).reshape(q['H'], q['W'], 2)
        s.H, s.C = a[..., 0].astype(float), a[..., 1].astype(float)
        s.S = np.frombuffer(read(f'land{i}_s.bin'), np.uint8).reshape(q['ph'], q['pw'], 4).copy()
        s.A = np.frombuffer(read(f'land{i}_a.bin'), np.uint8).reshape(q['ah'], q['aw'], 4).copy()

    x0 = property(lambda s: s.q['x0']); z0 = property(lambda s: s.q['z0']); step = property(lambda s: s.q['step'])

    def grid(s):
        """x and z of every point of the heights."""
        return np.meshgrid(s.x0 + np.arange(s.q['W']) * s.step, s.z0 + np.arange(s.q['H']) * s.step)

    def grid_s(s):
        b = s.q['NB']
        return np.meshgrid(b[0] + (np.arange(s.q['pw']) + .5) * b[2] / s.q['pw'], b[1] + (np.arange(s.q['ph']) + .5) * b[3] / s.q['ph'])

    def grid_a(s):
        b = s.q['NB']
        return np.meshgrid(b[0] + (np.arange(s.q['aw']) + .5) * b[2] / s.q['aw'], b[1] + (np.arange(s.q['ah']) + .5) * b[3] / s.q['ah'])

    def at(s, F, x, z): return bil(F, (np.asarray(x) - s.x0) / s.step, (np.asarray(z) - s.z0) / s.step)

    def save(s):
        write(f'land{s.i}_h.bin', np.stack([np.round(s.H, 3), np.round(s.C, 2)], -1).astype(np.float32).tobytes())
        write(f'land{s.i}_s.bin', s.S.tobytes())
        write(f'land{s.i}_a.bin', s.A.tobytes())

    def squares(s):
        """The squares of 64 cells it is drawn in, each with its lowest and highest point."""
        out, q = [], s.q
        for j in range(0, q['H'] - 1, 64):
            for i in range(0, q['W'] - 1, 64):
                b = s.H[j:j + 65, i:i + 65]
                out.append([s.i, i, j, round(float(b.min()), 1), round(float(b.max()), 1)])
        return out


def bil(F, u, v):
    h, w = F.shape[:2]
    u, v = np.clip(u, 0, w - 1.001), np.clip(v, 0, h - 1.001)
    i, j = u.astype(int), v.astype(int)
    u, v = u - i, v - j
    if F.ndim > 2: u, v = u[..., None], v[..., None]
    return (F[j, i] * (1 - u) + F[j, i + 1] * u) * (1 - v) + (F[j + 1, i] * (1 - u) + F[j + 1, i + 1] * u) * v


def ss(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def noise(x, z, size, seed):
    """Smooth noise from -1 to 1, its lumps `size` metres across."""
    r = np.random.default_rng(seed)
    n = 256
    T = r.uniform(0, 2 * np.pi, (n, n))
    gx, gz = np.cos(T), np.sin(T)
    u, v = np.asarray(x) / size + 1000.3, np.asarray(z) / size + 1000.7
    i, j = np.floor(u).astype(int), np.floor(v).astype(int)
    u, v = u - i, v - j
    f = lambda t: t * t * t * (t * (t * 6 - 15) + 10)
    d = lambda a, b: gx[(j + b) % n, (i + a) % n] * (u - a) + gz[(j + b) % n, (i + a) % n] * (v - b)
    U, V = f(u), f(v)
    return ((d(0, 0) * (1 - U) + d(1, 0) * U) * (1 - V) + (d(0, 1) * (1 - U) + d(1, 1) * U) * V) * 1.5


def fbm(x, z, size, seed, n=3): return sum(noise(x, z, size / 2 ** k, seed + k) * .5 ** k for k in range(n))


def blur(F, r):
    """Softened over r cells (three boxes, nearly a bell)."""
    r = max(1, int(round(r)))
    for _ in range(3):
        for ax in (0, 1):
            P = np.pad(F, [(r + 1, r) if k == ax else (0, 0) for k in range(F.ndim)], mode='edge')
            c = np.cumsum(P, ax)
            n = F.shape[ax]
            F = (np.take(c, np.arange(2 * r + 1, 2 * r + 1 + n), ax) - np.take(c, np.arange(0, n), ax)) / (2 * r + 1)
    return F


def far_from(m, most):
    """Cells from each point to the nearest that is set, up to `most`."""
    g = np.where(m, 0., 1e6)
    for r in range(1, len(g)): g[r] = np.minimum(g[r], g[r - 1] + 1)
    for r in range(len(g) - 2, -1, -1): g[r] = np.minimum(g[r], g[r + 1] + 1)
    g = np.minimum(g, 1e4) ** 2
    out = g.copy()
    for k in range(1, int(most) + 1):
        out[:, k:] = np.minimum(out[:, k:], g[:, :-k] + k * k)
        out[:, :-k] = np.minimum(out[:, :-k], g[:, k:] + k * k)
    return np.minimum(np.sqrt(out), most)


def coast(H, step, out=15.25, inn=45.):
    """Metres to the shore from the heights: over nought on land, under nought in the water."""
    m = H > 0
    return np.where(m, np.minimum(far_from(~m, inn / step + 1) * step - step / 2, inn), -np.minimum(far_from(m, out / step + 1) * step - step / 2, out))


def fill(H, m, n=60):
    """The ground under what is taken away (m): stretched over the hole from its rim, coarse first and then finer."""
    F = H.copy()
    a, b = H.shape
    if min(a, b) > 12:
        g = lambda A: A[:a // 2 * 2, :b // 2 * 2].reshape(a // 2, 2, b // 2, 2).sum((1, 3))
        k = g((~m).astype(float))
        c = fill(np.where(k > 0, g(np.where(m, 0, H)) / np.maximum(k, 1), 0), k == 0, n)
        j, i = np.mgrid[0:a, 0:b]
        F = np.where(m, bil(c, (i - .5) / 2, (j - .5) / 2), H)
    elif m.any(): F[m] = H[~m].mean() if (~m).any() else 0
    for _ in range(n):
        P = np.pad(F, 1, mode='edge')
        F = np.where(m, (P[:-2, 1:-1] + P[2:, 1:-1] + P[1:-1, :-2] + P[1:-1, 2:]) / 4, H)
    return F


def along(P, every=1.):
    """A smooth line through the points P (Catmull and Rom), a point about every so many metres."""
    P = np.asarray(P, float)
    Q = np.vstack([2 * P[0] - P[1], P, 2 * P[-1] - P[-2]])
    out = []
    for i in range(1, len(Q) - 2):
        a, b, c, d = Q[i - 1:i + 3]
        n = max(2, int(np.linalg.norm(c[:2] - b[:2]) / every))
        t = np.arange(n)[:, None] / n
        out.append(.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return np.vstack(out + [P[-1:]])


def to_line(x, z, L, reach):
    """For each point: how far to the line L (x, z, ...), and the number of its nearest point; those further than reach are left out (inf)."""
    D, K = np.full(x.shape, np.inf), np.zeros(x.shape, int)
    cs = x[0, 1] - x[0, 0]
    n = int(reach / cs) + 2
    for k, p in enumerate(L):
        i, j = int((p[0] - x[0, 0]) / cs), int((p[1] - z[0, 0]) / cs)
        a = slice(max(0, j - n), j + n + 1), slice(max(0, i - n), i + n + 1)
        d = np.hypot(x[a] - p[0], z[a] - p[1])
        m = d < D[a]
        D[a] = np.where(m, d, D[a])
        K[a] = np.where(m, k, K[a])
    D[D > reach] = np.inf
    return D, K


def look(H, step, path, x0=0, z0=0, lines=10, scale=2, marks=()):
    """The land from above, lit from the north-west, with a line for every so many metres of height."""
    from PIL import Image, ImageDraw
    gz, gx = np.gradient(H, step)
    n = 1 / np.sqrt(1 + gx ** 2 + gz ** 2)
    lit = np.clip((gx * .5 + gz * .5 + .7) * n / .95, .15, 1.25)
    c = np.zeros(H.shape + (3,)); c[:] = [104, 150, 74]
    c[n < .67] = [150, 145, 138]
    c[(H > 100) & (n >= .67)] = [165, 165, 150]
    c[H < .8] = [222, 200, 150]; c[H < 0] = [80, 140, 185]; c[H < -2.5] = [50, 100, 150]
    c *= np.where(H > 0, lit, 1)[..., None]
    k = np.floor(H / lines)
    e = ((k != np.roll(k, 1, 0)) | (k != np.roll(k, 1, 1))) & (H > 0)
    c[e] *= .72
    im = Image.fromarray(np.clip(c, 0, 255).astype(np.uint8)); im = im.resize((int(im.width * scale), int(im.height * scale)), Image.LANCZOS)
    d = ImageDraw.Draw(im)
    for m in marks:
        P = [((p[0] - x0) / step * scale, (p[1] - z0) / step * scale) for p in m[1]]
        if len(P) > 1: d.line(P, fill=m[2], width=2)
        else: d.ellipse((P[0][0] - 4, P[0][1] - 4, P[0][0] + 4, P[0][1] + 4), fill=m[2])
        d.text((P[0][0] + 5, P[0][1] - 6), m[0], fill=(0, 0, 0))
    im.save(path)


# ---------------------------------------------------------------- what stands there

class World:
    """home.json and things.bin: every thing by its name and number, with what stops a man there (solid), what can be gathered of it (grow) and what stands there after."""
    def __init__(s):
        s.home = json.loads(read('home.json'))
        R = np.frombuffer(read('things.bin'), np.float32).reshape(-1, 16).astype(float)
        s.rows = {n: [r for r in R[int(f):int(f + k)].copy()] for n, (f, k) in s.home['things'].items()}
        s.bare()
        s.solid, s.grow, s.after = {}, {}, {}
        for q in s.home['solids']:
            if len(q) > 6: s.solid[q[5], int(q[6])] = q
        for d in s.home['grow']:
            s.grow[d['q'][0], int(d['q'][1])] = d
            if d.get('alt'): s.after[d['alt'][0], int(d['alt'][1])] = d
        s.next = {}

    def bare(s):
        """What stands where the berries are picked is the same bush without them (berryBush_n_bare), not a bush of another kind (Robin, 2026-12-28)."""
        gone = {}
        for d in s.home['grow']:
            if d['k'] != 'berry' or not d.get('alt') or d['alt'][0].endswith('_bare'): continue
            n, i, b = d['alt'][0], int(d['alt'][1]), d['q'][0] + '_bare'
            r = s.rows[d['q'][0]][int(d['q'][1])].copy()
            r[15] = s.rows[n][i][15]                             # hidden until it is picked
            s.rows.setdefault(b, []).append(r)
            d['alt'] = [b, float(len(s.rows[b]) - 1)]
            gone.setdefault(n, set()).add(i)
        for n, g in gone.items():                                # the other bushes close up, and what names them by number follows
            to = np.cumsum([i not in g for i in range(len(s.rows[n]))]) - 1
            s.rows[n] = [r for i, r in enumerate(s.rows[n]) if i not in g]
            for d in s.home['grow']:
                for k in ('q', 'alt'):
                    if d.get(k) and d[k][0] == n: d[k][1] = float(to[int(d[k][1])])
            for q in s.home['solids']:
                if len(q) > 6 and q[5] == n: q[6] = float(to[int(q[6])])

    def inside(s, m):
        """Every thing (name, number) for which m(x, z) holds; stumps and what else stands there after go with their own."""
        out = []
        for n, L in s.rows.items():
            if not L: continue
            A = np.array(L)
            for i in np.nonzero(m(A[:, 9], A[:, 11]))[0]:
                if (n, int(i)) not in s.after: out.append((n, int(i)))
        return out

    def move(s, n, i, x, y, z, yaw=None, size=1., lean=None):
        """To a place: y the ground's height there; what it sat above or under its ground is not known here (settle.sh sees to that)."""
        r = s.rows[n][i]
        d = s.grow.get((n, i))
        was = r[9:12].copy()
        for q in [r] + ([s.rows[d['alt'][0]][int(d['alt'][1])]] if d and d.get('alt') else []):
            B = q[:9].reshape(3, 3) * size                       # its three axes, one a row
            if yaw is not None:
                L = np.linalg.norm(B, axis=1)
                c, k = np.cos(yaw), np.sin(yaw)
                B = np.array([[c, 0, -k], [0, 1, 0], [k, 0, c]]) * L[:, None]
            if lean is not None and q is r:
                L = np.linalg.norm(B, axis=1)
                up = np.array([lean[0], 1., lean[1]]); up /= np.linalg.norm(up)
                f = B[2] / L[2]; f = f - up * (f @ up); f /= np.linalg.norm(f)
                B = np.array([np.cross(up, f), up, f]) * L[:, None]
            q[:9] = B.ravel()
            q[9:12] = [x, y, z]
        o = s.solid.get((n, i))
        if o:
            o[0], o[1], o[2] = round(x + (o[0] - was[0]) * size, 3), round(z + (o[1] - was[2]) * size, 3), round(o[2] * size, 3)
            o[3] = round(y + (o[3] - was[1]) * size, 3)
            if o[4] > -90: o[4] = round(y + (o[4] - was[1]) * size, 3)
        if d:
            d['x'], d['y'], d['z'] = round(x, 3), round(y, 3), round(z, 3)
            if 'r' in d: d['r'] = round(d['r'] * size, 3)

    def twin(s, n, i, land):
        """One more of a thing, all that belongs to it with it. Its number."""
        j = len(s.rows[n])
        s.rows[n].append(s.rows[n][i].copy())
        o = s.solid.get((n, i))
        if o:
            o = o[:5] + [n, float(j)] + o[7:]
            s.solid[n, j] = o
            s.home['solids'].append(o)
        d = s.grow.get((n, i))
        if d:
            d = dict(d)
            s.next[land] = s.next.get(land, land * 100000 + 70000) + 1      # numbers no save knows yet
            d['id'], d['l'], d['q'] = float(s.next[land]), float(land), [n, float(j)]
            if d.get('alt'):
                a = d['alt'][0]
                s.rows[a].append(s.rows[a][int(d['alt'][1])].copy())
                d['alt'] = [a, float(len(s.rows[a]) - 1)]
                s.after[a, len(s.rows[a]) - 1] = d
            s.grow[n, j] = d
            s.home['grow'].append(d)
        return j

    def save(s):
        f, R = 0, []
        for n, L in s.rows.items():
            s.home['things'][n] = [float(f), float(len(L))]
            f += len(L)
            R += L
        os.makedirs(os.path.join(TO, 'home'), exist_ok=True)
        write('home/things.bin', np.array(R, np.float32).tobytes())
        write('home/home.json', json.dumps(s.home, separators=(',', ':'), ensure_ascii=False).encode())


class Spread:
    """Lays things out over a stretch of land: where they like it best, never into one another."""
    def __init__(s, rng, x, z):
        s.rng, s.x, s.z, s.cs = rng, x, z, x[0, 1] - x[0, 0]
        s.taken = np.zeros(x.shape, bool)

    def take(s, x, z, r):
        i, j, n = int(round((x - s.x[0, 0]) / s.cs)), int(round((z - s.z[0, 0]) / s.cs)), int(np.ceil(r / s.cs))
        a = slice(max(0, j - n), j + n + 1), slice(max(0, i - n), i + n + 1)
        s.taken[a] |= np.hypot(s.x[a] - x, s.z[a] - z) <= r

    def place(s, like, r):
        """A place by how well it likes each (0 to 1), r metres clear of the others; None if there is none."""
        f = like.ravel()
        c = getattr(s, '_c', None)
        if c is None or c[0] is not like:
            s._c = c = (like, np.cumsum(f))
        if c[1][-1] <= 0: return None
        for _ in range(60):
            k = int(np.searchsorted(c[1], s.rng.random() * c[1][-1]))
            j, i = divmod(min(k, f.size - 1), like.shape[1])
            if s.taken[j, i] or f[k if k < f.size else -1] <= 0: continue
            x, z = s.x[j, i] + (s.rng.random() - .5) * s.cs, s.z[j, i] + (s.rng.random() - .5) * s.cs
            s.take(x, z, r)
            return x, z
        return None


def dab(F, gx, gz, x, z, rs, vs):
    """Darkens the ground round a thing: at the distances rs by vs, never less than it was."""
    cs = gx[0, 1] - gx[0, 0]
    n = int(rs[-1] / cs) + 1
    i, j = int((x - gx[0, 0]) / cs), int((z - gz[0, 0]) / cs)
    a = slice(max(0, j - n), max(0, j + n + 1)), slice(max(0, i - n), max(0, i + n + 1))
    if gx[a].size: F[a] = np.maximum(F[a], np.interp(np.hypot(gx[a] - x, gz[a] - z), rs, vs, right=0))


# how a kind of thing darkens the ground, bares it and strews it with leaves, metres from its middle (measured on the exported islands)
MARKS = {'tree': ((0, 1, 2, 3, 4, 5.5), (165, 145, 95, 45, 20, 0), None, (218, 198, 150, 85, 45, 0)), 'formation': ((0, 1, 2, 3), (110, 75, 25, 0), None, None),
         'cliff': ((0, 1, 2, 3), (97, 84, 45, 0), (241, 184, 60, 0), None), 'bush': ((0, 1, 1.8), (77, 45, 0), None, None), 'boulder': ((0, .8, 1.6), (50, 40, 0), (60, 40, 0), None)}


def mark(A, gx, gz, n, x, z, size=1.):
    k = 'tree' if n[:-1] in ('pine_', 'oak_', 'birch_', 'elm_', 'oldPine_') else 'formation' if n.startswith('rockF') else 'cliff' if n.startswith('cliff_') else 'bush' if n.startswith(('bush_', 'berryBush_')) else \
        'boulder' if n.startswith('boulder') else None
    if k is None: return
    rs, *L = MARKS[k]
    rs = [r * size for r in rs]
    for c, v in enumerate(L):
        if v: dab(A[..., c], gx, gz, x, z, rs, v)


def sky_shut(H, step, reach=(3, 6, 12, 24, 48)):
    """How much of the sky the land round about hides, 0 to 1: valleys and the feet of walls."""
    out = np.zeros(H.shape)
    n = 12
    for k in range(n):
        a = 2 * np.pi * k / n
        t = np.zeros(H.shape)
        for r in reach:
            i, j = int(round(np.cos(a) * r / step)), int(round(np.sin(a) * r / step))
            P = np.pad(H, ((abs(j), abs(j)), (abs(i), abs(i))), mode='edge')
            Q = P[abs(j) + j:abs(j) + j + H.shape[0], abs(i) + i:abs(i) + i + H.shape[1]]
            t = np.maximum(t, (Q - H) / r)
        out += t * t / (1 + t * t)
    return out / n

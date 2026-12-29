"""What Skuggaby and the cold land are made with (Clarence, 2026-12-29): snow that lies deep and rounds every edge, icicles, tarred logs in bowed walls, turf roofs with
boards and rafters to look up into, panes of horn that shine, and the town's own carving: roots, moons, plaited bands and kind troll faces.
Metres, z up, a house's door toward -y. Every piece is made twice, near (far() is 0) and far (1): the same lines with fewer corners, so that nothing leaps at the switch.
A corner's w is how much it shines by itself (the game's material `lit`): a lit pane is 1, wood and snow 0."""
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from village_kit import *
import wood

TARRED = ['#7c5f4c', '#6f5545', '#876954', '#695040']       # logs outdoors: dark, but brown
SMOKED = ['#a87c57', '#9a704e', '#b4865e', '#a27753']       # the same logs indoors
PALE = ['#a8835a', '#9b784f', '#b18c62']                    # posts and what is carved
WORN = '#cda06a'                                            # where hands have gone over it
OLDGREY = ['#8b8074', '#7e7469', '#978b7d']
SNOW, SNOW2, SNOW3 = '#e7ecf3', '#d3deee', '#b7c8e2'
ICE, ICE2 = '#a9c8e4', '#dfeaf4'
TURF_, TURF2, STRAW_ = '#7d744f', '#5f573b', ['#b3a266', '#9a8c56', '#c3b277']
ROCKS = ['#8d8a86', '#7f7c7b', '#9a958e', '#878079']
MADDER, WOAD, WELD, MILK, WALNUT = '#9c4032', '#4d6785', '#c79a45', '#d9cfb8', '#6b4a35'
AMBER = ['#f09c3a', '#f5ab4c', '#e68c30', '#f2b45c']
PI2 = 2 * math.pi
_far = [0]


def far(): return _far[0]
def pick(near_, far_): return far_ if _far[0] else near_
def vary(c, R, k=.10): return np.clip(hx(c) * R.uniform(1 - k, 1 + k), 0, 1)


# ---------------------------------------------------------------- nets

def net(P, C, loop=False, flip=False, w=0.0, n=None):
    """a net of points [m, n, 3] skinned on one side; loop: the second way closes on itself"""
    P = np.asarray(P, float); m, k = P.shape[:2]
    i, j = np.meshgrid(np.arange(m - 1), np.arange(k if loop else k - 1), indexing='ij'); i, j = i.ravel(), j.ravel()
    a, b = i * k + j, i * k + (j + 1) % k
    f = np.concatenate([np.stack([a, b, b + k], 1), np.stack([a, b + k, a + k], 1)])
    s = Skin(P.reshape(-1, 3), f[:, ::-1] if flip else f)
    s.c = np.clip(np.broadcast_to(np.asarray(C, float), P.shape), 0, 1).reshape(-1, 3).copy()
    s.w = np.broadcast_to(np.asarray(w, float), P.shape[:2]).reshape(-1).copy()
    if n is None: s.normals()
    else: s.n = np.broadcast_to(np.asarray(n, float), P.shape).reshape(-1, 3).copy()
    return s


def up_net(P, C, **q):
    """the same, looking up on the whole"""
    s = net(P, C, **q); a, b, c = (s.p[s.f[:, i]] for i in range(3)); seen = np.cross(b - a, c - a)[:, 2].sum()      # by the area seen from above: a narrow sheet has more points curled in under its edge than on top
    if (seen < 0) != (s.n[:, 2].sum() < 0): FLIPPED[0] += 1
    if seen < 0: s.f = s.f[:, ::-1]; s.normals()
    return s
FLIPPED = [0]


def turn(s, a=0.0, t=(0, 0, 0), k=1.0):
    """a skin turned about z, moved and sized (a copy)"""
    R_ = rot(rz=a); r = Skin((s.p * k) @ R_.T + np.array(t, float), s.f.copy()); r.c, r.w = s.c.copy(), s.w.copy(); r.n = None if s.n is None else s.n @ R_.T; return r


def tilt(s, M, t=(0, 0, 0)):
    M = np.asarray(M, float); r = Skin(s.p @ M.T + np.array(t, float), s.f.copy()); r.c, r.w = s.c.copy(), s.w.copy(); r.n = None if s.n is None else s.n @ M.T; return r


def mirrored(s):
    r = Skin(s.p * V(-1, 1, 1), s.f[:, ::-1].copy()); r.c, r.w = s.c.copy(), s.w.copy(); r.n = None if s.n is None else s.n * V(-1, 1, 1); return r


# ---------------------------------------------------------------- a bag for one piece: snow is shaded blue, wood brown, what shines not at all

def flat_(L): return [q for x in L for q in flat_(x)] if isinstance(L, (list, tuple)) else [L]


class Bag:
    def __init__(b): b.wood, b.snow, b.light = [], [], []
    def __iadd__(b, L):
        b.wood += flat_(L); return b
    def white(b, L): b.snow += flat_(L); return b
    def shine(b, L): b.light += flat_(L); return b
    def put(b, o, a=0.0, t=(0, 0, 0), k=1.0):
        for q, r in ((b.wood, o.wood), (b.snow, o.snow), (b.light, o.light)): q += [turn(s, a, t, k) for s in r]
        return b


def hollow(all_, vox, ground):
    """how much stands round a spot: the soft dark where things meet (wood.ao, for several skins that share it)"""
    lo, hi = np.min([s.p.min(0) for s in all_], 0), np.max([s.p.max(0) for s in all_], 0); lo = lo - vox * 6; n = np.ceil((hi - lo) / vox).astype(int) + 7; G = np.zeros(n, F); R = np.random.RandomState(1)
    for s in all_:
        a, b, c = (s.p[s.f[:, i]] for i in range(3)); A = np.linalg.norm(np.cross(b - a, c - a), axis=1) / 2; m = np.minimum(np.ceil(A / vox ** 2 * 2.5).astype(int), 400); i = np.repeat(np.arange(len(A)), m); u, v = R.rand(len(i)), R.rand(len(i)); q = u + v > 1; u, v = np.where(q, 1 - u, u), np.where(q, 1 - v, v)
        P = a[i] + (b - a)[i] * u[:, None] + (c - a)[i] * v[:, None]; I = ((P - lo) / vox).astype(int); G[I[:, 0], I[:, 1], I[:, 2]] = 1
    if ground is not None: G[:, :, :max(0, int((ground - lo[2]) / vox))] = 1
    def blur(X, t):
        for _ in range(t):
            for ax in range(3): X = (np.roll(X, 1, ax) + X + np.roll(X, -1, ax)) / 3
        return X
    B1 = blur(G, 1); B2 = blur(B1, 4)
    def at(X, p):
        J = np.clip((p - lo) / vox - .5, 0, np.array(n) - 1.01); j = J.astype(int); f = J - j; o = 0
        for x in (0, 1):
            for y in (0, 1):
                for z in (0, 1): o = o + X[j[:, 0] + x, j[:, 1] + y, j[:, 2] + z] * (f[:, 0] if x else 1 - f[:, 0]) * (f[:, 1] if y else 1 - f[:, 1]) * (f[:, 2] if z else 1 - f[:, 2])
        return o
    return lambda s: np.clip((at(B1, s.p + s.n * vox * 2.0) - .06) + (at(B2, s.p + s.n * vox * 3.6) - .10) * 1.5, 0, 1)


DRY = 7.0          # a corner's w while a piece is built: indoors, where no snow lies (.03 in the game's colours)
def dry(L):
    for s in (L if isinstance(L, list) else [L]): s.w[:] = DRY
    return L


def finish_(b, vox=None, k=.60, ground=0.0):
    all_ = [s for s in b.wood + b.snow if len(s.p)]
    for s in all_ + b.light:
        if s.n is None: s.normals()
    for s in b.wood: s.w = np.where(s.w > 5, .034, 0.0)
    for s in b.snow: s.w = np.zeros(len(s.p))
    size = float((np.max([s.p.max(0) for s in all_], 0) - np.min([s.p.min(0) for s in all_], 0)).max()); vox = vox or max(.02, min(.13, size / 80)); dark = hollow(all_, vox, ground); out = []
    for L, tint, q in ((b.wood, (.30, .22, .26), k), (b.snow, (.50, .62, .86), k * .85)):
        if L: s = join(L); s.c = np.clip(s.c * (1 - q * dark(s)[:, None] * (1 - np.array(tint))), 0, 1); out.append(s)
    return join(out + b.light)


def count(b, most=9):
    """which parts of a piece cost the most: faces by the size of the skins they came in (COUNT=1)"""
    q = {}
    for kind, L in (('wood', b.wood), ('snow', b.snow), ('light', b.light)):
        for s in L: k = (kind, len(s.f)); q[k] = q.get(k, 0) + len(s.f)
    print('   ' + ', '.join('%s %d x %d = %d' % (k[0], v // k[1], k[1], v) for k, v in sorted(q.items(), key=lambda t: -t[1])[:most]))


def piece(name, make, vox=None, k=.60, ground=0.0, far_=True, cut=None, indoors=False, **q):
    """makes a piece near and far and lays it in the set. cut: the far one thinned to so many faces besides. One that fails says so and the rest go on"""
    if not want(name): return
    L = []
    try:
        for i in (0, 1) if far_ else (0,):
            _far[0] = i; wood._n[0] = 0; b = Bag(); make(b, **q); dry(b.wood) if indoors else 0; count(b) if os.environ.get('COUNT') and not i else 0; s = finish_(b, vox, k, ground)
            if i and cut and len(s.f) > cut: s = distant(s, cut)
            L.append(s)
        O.add(name, *L)
        if FLIPPED[0] and os.environ.get('COUNT'): print('   sheets that lay the wrong way up before:', FLIPPED[0])
        FLIPPED[0] = 0
    except Exception:
        import traceback; t = traceback.format_exc().strip().split('\n'); print('!! %s: %s | %s' % (name, t[-1], ' | '.join(x.strip() for x in t if x.strip().startswith('File'))[-330:]))
    _far[0] = 0


# ---------------------------------------------------------------- snow

def snowcol(p, n, seed=0):
    """white, blue in its hollows, never a clean flat colour"""
    a = fbm(p[..., 0] * .55 + seed, p[..., 1] * .55, p[..., 2] * .55); b = noise(p[..., 0] * 3.1 + seed, p[..., 1] * 3.1, p[..., 2] * 3.1)
    c = lerp(hx(SNOW), hx(SNOW2), np.clip(ss(.62, .30, a) * .9 + (b - .5) * .25, 0, 1)[..., None])
    return lerp(c, hx(SNOW3), (ss(.15, -.65, n[..., 2]) * .75)[..., None])


def paintsnow(s, seed=0):
    if s.n is None: s.normals()
    s.c = np.clip(snowcol(s.p, s.n, seed), 0, 1); s.w[:] = 0; return s


def edges(lo, hi, lip, under, r, step):
    """where the points lie across a sheet of snow and how high it stands there: it curls round under its own edge"""
    near_ = [(-under, -.10), (lip * .55, -.06), (lip * .93, .14), (lip, .40), (lip * .72, .72), (lip * .15, .92), (-r, 1.0)]; far_ = [(-under, -.06), (lip, .24), (lip * .5, .84), (-r, 1.0)]
    E = far_ if far() else near_; n = max(1, int(round((hi - lo - 2 * r) / (step * pick(1, 2.6)))))
    mid = [(lo + r + (hi - lo - 2 * r) * i / n, 1.0) for i in range(1, n)]
    a = [(lo - o, h) for o, h in E] + mid + [(hi + o, h) for o, h in E[::-1]]
    return np.array([q[0] for q in a]), np.array([q[1] for q in a])


def snowsheet(f, us, vs, depth, seed=0, lip=(.14, .14), droop=.16, r=.34, under=.24, lump=.30, step=.30, bare=None, corner=.42, thick=None, up=.55, scallop=.55):
    """deep snow lying on the surface f(u, v) between us and vs (metres both ways), hanging out over its edges by `lip`. bare(u, v): 0 to 1, where it has slid or melted off; thick(u, v): times as deep"""
    U, hu = edges(us[0], us[1], lip[0], under, r, step); W, hv = edges(vs[0], vs[1], lip[1], under, r, step); u, v = np.meshgrid(U, W, indexing='ij'); Hu, Hv = np.meshgrid(hu, hv, indexing='ij'); h = np.where((Hu > 0) & (Hv > 0), Hu * Hv, np.minimum(Hu, Hv))
    # its corners are round seen from above too
    cu, cv = np.clip(u, us[0] - lip[0] + corner, us[1] + lip[0] - corner), np.clip(v, vs[0] - lip[1] + corner, vs[1] + lip[1] - corner); du, dv = u - cu, v - cv; m = np.maximum(np.abs(du), np.abs(dv)); q = np.where(m > 0, m / (np.hypot(du, dv) + 1e-9), 1); u, v = cu + du * q, cv + dv * q
    # the edge itself wanders in and out
    ou, ov = np.maximum(us[0] - u, u - us[1]), np.maximum(vs[0] - v, v - vs[1]); wu, wv = 1 + scallop * 2 * (noise(v * .9 + seed, 3.3) - .5), 1 + scallop * 2 * (noise(u * .9 + seed, 7.7) - .5)
    u = np.where(ou > 0, np.clip(u, us[0], us[1]) + np.sign(u - (us[0] + us[1]) / 2) * ou * wu, u); v = np.where(ov > 0, np.clip(v, vs[0], vs[1]) + np.sign(v - (vs[0] + vs[1]) / 2) * ov * wv, v)
    P = f(u, v); e = .05; A, B = f(u + e, v) - f(u - e, v), f(u, v + e) - f(u, v - e); N = np.cross(A, B); N = N / (np.linalg.norm(N, axis=2, keepdims=True) + 1e-9); N = np.where(N[..., 2:] < 0, -N, N)
    d = depth * (1 + lump * 2 * (fbm(u * .34 + seed, v * .34 + 5) - .5) + lump * .55 * (noise(u * 1.15 + seed, v * 1.15) - .5))
    if thick is not None: d = d * thick(u, v)
    if bare is not None: b = np.clip(bare(u, v), 0, 1); h = np.where(h > 0, h * (1 - b) - .28 * b, h)
    D = N * (1 - up) + V(0, 0, 1) * up; P = P + D * (d * h)[..., None]
    out_ = np.maximum(np.maximum(ou, ov), 0); P[..., 2] -= droop * (out_ / max(lip[0], lip[1], .01)) ** 1.6 * (.55 + .9 * noise(u * .8 + seed, v * .8 + 2)) * (depth / .4)
    s = up_net(P, V(1, 1, 1)); return paintsnow(s, seed)


def cushion(c, rx, ry, h, seed=0, a=0.0, n=None, flat=.0, sag=.10):
    """a cap of snow on a post, a stump, a stone: round, higher than its half breadth, hanging out a little all round"""
    m, k = pick((8, 16), (4, 9)) if n is None else n; A = np.arange(k) / k * PI2; T = np.linspace(0, 1, m); P = np.zeros((m, k, 3)); R = np.random.RandomState(int(seed) + 9)
    for i, t in enumerate(T):
        ang = -.42 + (math.pi / 2 + .42) * t; rr = max(math.cos(ang), .0) if i < m - 1 else 0; w = 1 + .22 * (noise(np.cos(A) * 1.2 + seed, np.sin(A) * 1.2, t * 1.1) - .5) * 2; z = math.sin(ang) * h if ang > 0 else math.sin(ang) * h * .30 - sag * h * (1 - t)
        P[i] = np.stack([np.cos(A) * rr * rx * w, np.sin(A) * rr * ry * w, np.full(k, z) * (1 - flat * .3)], 1)
    s = net(P, V(1, 1, 1), loop=True); s = turn(s, a, c); s.normals(); return paintsnow(s, seed)


def drift(path, w, h, seed=0, lean=0.0, step=.35, taper=.5, ground=-.06):
    """a drift that lies along a line on the ground (against a wall, a fence), highest a little to one side of its middle. taper 0: it goes on in the next one, so its ends are always the same"""
    P = np.array(path, float); P = np.c_[P, np.zeros(len(P))] if P.shape[1] == 2 else P; seg = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P[:, :2], axis=0), axis=1))]; n = max(4, int(seg[-1] / (step * pick(1, 2.4)))); T = np.linspace(0, seg[-1], n + 1); Q = np.stack([np.interp(T, seg, P[:, i]) for i in range(3)], 1); D = np.gradient(Q[:, :2], axis=0); D /= np.linalg.norm(D, axis=1, keepdims=True) + 1e-9; S = np.stack([D[:, 1], -D[:, 0]], 1); X = np.array(pick([-1, -.8, -.55, -.3, -.05, .2, .45, .7, .88, 1], [-1, -.55, -.1, .4, 1])); out = np.zeros((n + 1, len(X), 3)); u = T / seg[-1]; e = ss(0, taper * .5, u) * ss(1, 1 - taper * .5, u) if taper else u * 0 + 1; g = 1 if taper else ss(0, .22, u) * ss(1, .78, u)
    if not taper: a = Q[-1, :2] - Q[0, :2]; S[0] = S[-1] = V(a[1], -a[0]) / np.linalg.norm(a)
    for i, x in enumerate(X):
        ww = w * (.62 + .38 * e) * (1 + .5 * (noise(T * .8 + seed, x + 3) - .5) * g); prof = max(0.0, 1 - abs((x - lean) / (1 - lean if x > lean else 1 + lean)) ** 1.7); hh = h * e * prof * (1 + .56 * (noise(T * .7 + seed, x * .7) - .5) * g); out[:, i, :2] = Q[:, :2] + S * (x * ww)[:, None]; out[:, i, 2] = Q[:, 2] + hh + ground * (abs(x) > .97)
    return paintsnow(up_net(out, V(1, 1, 1)), seed)


def icicles(P, seed=0, long_=.45, every=.10, most=1.0, r=.020, clump=1.7):
    """a row of them hung along a line; long and short by turns, in clusters"""
    P = np.array(P, float); seg = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]; R = np.random.RandomState(int(seed) + 77); every *= pick(1, 2.6); n = int(seg[-1] / every); T = (np.arange(n) + R.uniform(.1, .9, n)) * every; Q = np.stack([np.interp(T, seg, P[:, i]) for i in range(3)], 1); L = long_ * (.22 + 1.5 * np.clip(noise(T * clump + seed, 4.4) - .30, 0, 1) ** 1.2 * 1.6) * R.uniform(.45, 1.15, n); keep = (R.rand(n) < most) & (L > .07); Q, L = Q[keep], L[keep]; n = len(Q)
    if not n: return []
    k = pick(6, 3); rr = np.minimum(r * (1 + L * 1.6), .05) * pick(1, 1.7); A = np.arange(k) / k * PI2; ring = [(0.0, 1.15), (.06, .95), (.45, .58), (.80, .28), (1.0, .02)] if not far() else [(0, 1.1), (1, .04)]; m = len(ring); p = np.zeros((n, m, k, 3)); c = np.zeros((n, m, k, 3)); bend = R.uniform(-.03, .03, (n, 2))
    for i, (t, q) in enumerate(ring): p[:, i, :, 0] = Q[:, None, 0] + np.cos(A) * (rr * q)[:, None] + (bend[:, :1] * t * t * L[:, None]); p[:, i, :, 1] = Q[:, None, 1] + np.sin(A) * (rr * q)[:, None] + (bend[:, 1:] * t * t * L[:, None]); p[:, i, :, 2] = (Q[:, 2] + .03 - (L + .03) * t)[:, None]; c[:, i] = lerp(hx(SNOW2), hx(ICE), ss(0, .25, t)) * (1 - .10 * (np.sin(A) > .3))[:, None] if t < .7 else hx(ICE2)
    f = [];
    for i in range(m - 1):
        for j in range(k): a, b = i * k + j, i * k + (j + 1) % k; f += [(a, a + k, b + k), (a, b + k, b)]
    f = np.array(f); s = Skin(p.reshape(-1, 3), (np.arange(n)[:, None, None] * (m * k) + f[None]).reshape(-1, 3)); s.c = c.reshape(-1, 3); s.normals()
    if (s.n[:k, :2] * np.stack([np.cos(A), np.sin(A)], 1)).sum() < 0: s.f = s.f[:, ::-1]; s.normals()
    return [s]


# ---------------------------------------------------------------- wood

def line(pts):
    """a way along the ground by its length: at(s) gives the place and which way it goes"""
    P = np.array(pts, float); seg = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]
    d0, d1 = (P[1] - P[0]) / max(seg[1], 1e-9), (P[-1] - P[-2]) / max(seg[-1] - seg[-2], 1e-9)
    def at(s): s = np.asarray(s, float); return np.stack([np.interp(s, seg, P[:, i]) + np.minimum(s, 0) * d0[i] + np.maximum(s - seg[-1], 0) * d1[i] for i in range(2)], -1)          # and straight on past its ends
    def way(s): d = at(np.asarray(s) + .05) - at(np.asarray(s) - .05); return d / (np.linalg.norm(d, axis=-1, keepdims=True) + 1e-9)
    return at, way, seg[-1]


def bowed(a, b, bow, n=9):
    """from a to b, its middle pushed out by `bow` to the right of the way it goes"""
    a, b = np.array(a, float), np.array(b, float); d = b - a; o = np.array([d[1], -d[0]]) / np.linalg.norm(d); t = np.linspace(0, 1, n); return [a + d * u + o * bow * 4 * u * (1 - u) for u in t]


def logrow(at, way, s0, s1, z, r, inside, seed, sides, step, out_=TARRED, in_=SMOKED, ends=(True, True), wob=1.0):
    """one log of a wall, bent along it, dark without and brown within. inside: 1 if the room lies to the left of the way it goes"""
    R = np.random.RandomState(int(seed) % 100000); L = s1 - s0; n = max(1, int(round(L / step))); S = np.linspace(s0, s1, n + 1); c0 = at(S); d = way(np.clip(S, s0 + .06, s1 - .06)); left = np.stack([-d[:, 1], d[:, 0]], 1) * inside; A = np.arange(sides) / sides * PI2 + .3; ca, sa = np.cos(A), np.sin(A); big = np.linspace(1.05, .95, n + 1) if R.rand() < .5 else np.linspace(.95, 1.05, n + 1)
    q = noise(ca * 1.6 + seed, sa * 1.6, S[:, None] * .9); g = noise(ca * 4 + seed, sa * 4, S[:, None] * 2.4); rr = r * big[:, None] * (1 + wob * (.10 * (q - .5) + .035 * (g - .5))); P = np.zeros((n + 1, sides, 3)); P[..., :2] = c0[:, None] + left[:, None] * (ca[None] * rr)[..., None]; P[..., 2] = z + sa * rr + wob * .012 * (noise(S * .5 + seed, 1.1) - .5)[:, None] * 2
    co, ci = vary(out_[R.randint(len(out_))], R), vary(in_[R.randint(len(in_))], R); C = lerp(co, ci, ss(-.12, .12, ca)[None, :, None]) * (.80 + .42 * g)[..., None]; C = C * (1 + .10 * np.clip(sa, -1, 1))[None, :, None]; crack = (np.arange(sides) == R.randint(sides)) * ss(.55, .7, noise(S * 1.3 + seed, 8.8))[:, None]; C = C * (1 - .45 * crack)[..., None]
    out = [net(P, C, loop=True, flip=inside < 0, w=np.where(ca > -.05, DRY, 0)[None])]
    for e, (i, sg) in enumerate(((0, -1), (n, 1))):
        if ends[e]: out.append(cap(P[i], None, V(d[i][0] * sg, d[i][1] * sg, 0), hx('#a98a63') * R.uniform(.85, 1.1), .62, ((.72, .95), (.38, .80)) if not far() else ((.5, .95),), int(seed) % 9999 + e))
    if out[0].n is None: out[0].normals()
    return out


def logwall(pts, z0, z1, r=.15, inside=1, holes=(), seed=0, half=False, ext=.30, step=.7, moss=True, top=None, **q):
    """a wall of logs laid along the line pts. holes: (from, to, low, high) along it; half: its logs lie half a log higher (they cross those of the next wall); top(s): where a gable's logs end"""
    at, way, L = line(pts); d = 2 * r * .93; z = z0 + r * (1.93 if half else 1.0) - (.0 if not half else .07 * r); out = []; i = 0; sides = pick(10, 6); step = step * pick(1, 3.2)
    if half:
        s = -ext
        for c0, c1 in sorted((h_[0], h_[1]) for h_ in holes if h_[2] < z0) + [(L + ext, L + ext)]:
            if c0 - s > .1: out += logrow(at, way, s, c0, z0 + r * .42, r * .62, inside, seed * 7 + int(s * 9), sides, step, **q)
            s = c1
    while z + r * .4 < z1:
        a, b = -ext, L + ext
        if top is not None:
            S = np.linspace(0, L, 60); ok = S[np.array([top(s) for s in S]) > z + r * .9]
            if len(ok) < 3: break
            if ok[0] > .02: a = ok[0]
            if ok[-1] < L - .02: b = ok[-1]
        cuts = sorted((h[0], h[1]) for h in holes if h[2] < z + r * .35 and h[3] > z - r * .35); s = a
        for c0, c1 in cuts + [(b, b)]:
            if c0 - s > .10: out += logrow(at, way, s, min(c0, b), z, r, inside, seed * 131 + i * 17 + int(s * 7), sides, step, **q)
            s = max(s, c1)
        i += 1; z += d
    if moss:
        S = np.linspace(0, L, max(2, int(L / 1.2) + 1)); zt = z - d + r * .5
        for zz in np.arange(z0 + (r * 2.8 if half else r * 1.93), min(zt, z1) - r * .5, d):         # moss stuffed between the logs: a thin band both ways
            lim = [(0, L)]
            if top is not None:
                ok = np.linspace(0, L, 60); ok = ok[np.array([top(s) for s in ok]) > zz + r * .9]
                if len(ok) < 3: continue
                lim = [(ok[0], ok[-1])]
            for h in sorted(holes):
                if h[2] < zz and h[3] > zz: lim = [q_ for a, b in lim for q_ in ((a, min(b, h[0])), (max(a, h[1]), b)) if q_[1] - q_[0] > .05]
            for a, b in lim:
                S = np.linspace(a, b, max(2, int((b - a) / 1.2) + 1)); c = at(S); w_ = way(S); lf = np.stack([-w_[:, 1], w_[:, 0]], 1)
                for sg in (-1, 1): P = np.zeros((len(S), 2, 3)); P[:, 0, :2] = P[:, 1, :2] = c + lf * sg * r * .50; P[:, 0, 2], P[:, 1, 2] = zz - r * .30, zz + r * .30; out.append(net(P, hx('#4d4a30') * .9, flip=sg > 0))
    return out


def beam(a, b, w, t=None, c=PALE, up=(0, 0, 1), seed=None, ch=.02, seg=None):
    """a squared timber with its edges taken off, or in the distance a plain one"""
    t = t or w
    if not far(): return timber(a, b, w, t, up, c, ch, seed, seg)
    a, b = V(*a), V(*b); D, S, U = frame(a, b, up); q = [(-1, -1), (1, -1), (1, 1), (-1, 1)]; R = np.random.RandomState(0 if seed is None else int(seed)); cc = col(c, R) * .92; P = np.array([[e + S * x * w / 2 + U * y * t / 2 for x, y in q] for e in (a, b)]); L = []
    for i in range(4): j = (i + 1) % 4; L.append(net(np.array([[P[0, i], P[0, j]], [P[1, i], P[1, j]]]), cc * (1.05 if i == 2 else .95 if i % 2 else .8)))
    for e, sg in ((0, -1), (1, 1)): L.append(net(np.array([[P[e, 0], P[e, 1]], [P[e, 3], P[e, 2]]]), hx(END) * .9))
    s = join(L); m = (a + b) / 2
    for q_ in L:
        fc = q_.p[q_.f].mean(1); nn = np.cross(q_.p[q_.f[:, 1]] - q_.p[q_.f[:, 0]], q_.p[q_.f[:, 2]] - q_.p[q_.f[:, 0]]); axis = (fc - m) - np.outer((fc - m) @ D, D); ref = axis if np.linalg.norm(axis, axis=1).min() > 1e-6 else fc - m
        if (nn * ref).sum() < 0: q_.f = q_.f[:, ::-1]
        q_.normals()
    return join(L)


def pole(a, b, r, r2=None, c=SMOKED, seed=0, sides=None, seg=None, end=END, wob=.05):
    """a round timber"""
    return log(a, b, r, r2, c, 1 + int(seed), pick(sides or 9, 5), pick(seg or max(2, int(np.linalg.norm(V(*b) - V(*a)) / .7)), 1), wob, end, 0 if far() else 1)


def boards(P0, U_, V_, nu, seed, c=SMOKED, gap=.0, nv=1, both=False, seedk=1.0, rag=0.0):
    """a face of boards: from P0 along U_ (a vector: the boards' own way) and side by side along V_; each its own brown. nu: how many boards"""
    P0, U_, V_ = V(*P0), V(*U_), V(*V_); R = np.random.RandomState(int(seed) + 3); nu = max(2, nu if not far() else max(2, nu // 3)); e = np.sort(np.r_[0, 1, (np.arange(1, nu) + R.uniform(-.18, .18, nu - 1)) / nu]); L = []; m = pick(max(nv, 2), 1); N = unit(np.cross(U_, V_))
    for i in range(nu):
        a, b = e[i], e[i + 1]; t = np.linspace(0, 1, m + 1); w = (b - a) * np.linalg.norm(V_); g = min(.012 / max(np.linalg.norm(V_), .01), (b - a) * .1); xs = [a - g * .2, a + g * 1.2, b - g * 1.2, b + g * .2]; dz = [-.012, 0, 0, -.012]; lift = R.uniform(-.006, .010); l0, l1 = (R.uniform(-rag, rag), R.uniform(-rag, rag)) if rag else (0, 0); P = np.array([[P0 + U_ * (tt * (1 + l1 - l0) + l0) + V_ * x + N * (z + lift) for x, z in zip(xs, dz)] for tt in t]); cc = vary(c[R.randint(len(c))], R, .12); k = .86 + .28 * noise(np.linspace(0, 1, m + 1)[:, None] * 3 + i * 7.7 + seed, np.arange(4)[None] * 1.7 + i); C = cc * (k * np.array([.62, 1.0, 1.0, .62]))[..., None]; L.append(net(P, C)); L += [net(P - N * .03, C * .9, flip=True)] if both else []
    return L


def rib(P, N, w, h, c, edge=.62, seed=0, caps=False):
    """a raised band along points P on a face that looks along N: what is carved. w, h: numbers or one for each point"""
    P = np.array(P, float); n = len(P); N = np.broadcast_to(np.array(N, float), P.shape); D = np.gradient(P, axis=0); S = np.cross(D, N); S /= np.linalg.norm(S, axis=1, keepdims=True) + 1e-9; w, h = np.broadcast_to(np.asarray(w, float), n), np.broadcast_to(np.asarray(h, float), n); q = [(-.5, -.12), (-.40, .62), (0, 1.0), (.40, .62), (.5, -.12)] if not far() else [(-.5, 0), (0, 1), (.5, 0)]
    Q = np.stack([P + S * (w * x)[:, None] + N * (h * y)[:, None] for x, y in q], 1); cc = np.array(hx(c) if isinstance(c, str) else c); k = np.array([edge, .92, 1.10, .92, edge] if not far() else [edge, 1.05, edge]); g = .90 + .2 * noise(np.arange(n) * .37 + seed, 2.2); return net(Q, cc * (k[None] * g[:, None])[..., None], flip=False)


def plait(a, b, w, N, c=WORN, back=None, strands=3, turns=None, thick=.30, h=.030, seed=0):
    """a plaited band from a to b, w wide, on a face that looks along N; each strand goes over one and under the next"""
    a, b, N = V(*a), V(*b), unit(N); D = b - a; L = np.linalg.norm(D); D /= L; S = np.cross(D, N); turns = turns or max(1, round(L / (w * 2.1))); n = int(pick(11, 5) * turns) + 1; t = np.linspace(0, 1, n); out = []
    if back is not None: out.append(net(np.array([[a - S * w * .56, a + S * w * .56], [b - S * w * .56, b + S * w * .56]]) + N * .002, hx(back)))
    if out and (np.cross(out[0].p[1] - out[0].p[0], out[0].p[2] - out[0].p[0]) @ N) < 0: out[0].f = out[0].f[:, ::-1]; out[0].normals()
    for i in range(strands):
        ph = PI2 * i / strands; x = np.sin(PI2 * turns * t + ph) * w * .36; z = h * (.45 + .45 * np.cos(2 * (PI2 * turns * t + ph) + (0 if strands == 2 else 0))); P = a + D * (t * L)[:, None] + S * x[:, None] + N * z[:, None]; out.append(rib(P, N, w * thick, h * .9, hx(c) * (1 - .05 * i), seed=seed + i))
    return out


def curl(c, r0, r1, a0, a1, S, U, n=None):
    """a spiral's points about c in the plane of S and U"""
    n = n or pick(18, 8); t = np.linspace(0, 1, n); r = r0 + (r1 - r0) * t; a = a0 + (a1 - a0) * t; return V(*c) + np.outer(np.cos(a) * r, V(*S)) + np.outer(np.sin(a) * r, V(*U))


def roots(c, N, spread, down, seed=0, w=.07, h=.035, cc=WORN, n=4, side=(1, -1), S=None):
    """roots that run out from c to both sides on a face looking along N, fork, and end in a curl"""
    N = unit(N); S = unit(np.cross(V(0, 0, 1), N)) if S is None else unit(S); U = np.cross(N, S); R = np.random.RandomState(int(seed) + 5); out = []; c = V(*c)
    for sg in side:
        for i in range(n):
            u = (i + .5) / n; x1 = spread * (1 - .55 * u) * R.uniform(.9, 1.08); y1 = -down * (.12 + .88 * u) * R.uniform(.9, 1.1); K = np.array([(0, 0), (x1 * .22, .10 * down * (1 - u) + y1 * .10), (x1 * .55, y1 * .42 + .05 * R.uniform(-1, 1)), (x1 * .85, y1 * .80), (x1, y1)]); T = np.linspace(0, 1, pick(16, 6)); Q = np.array([spline(np.c_[K, np.zeros(5)], t) for t in T])[:, :2]; P = c + S * (sg * Q[:, :1]) + U * Q[:, 1:2]; k = w * (1.05 - .72 * T) * (1 - .10 * i); out.append(rib(P, N, k, h * (1.1 - .5 * T), cc, seed=i))
            if not far():
                e = P[-1]; d = P[-1] - P[-3]; a = math.atan2(d @ U, d @ (S * sg)); rr = w * 1.2; cen = e + (S * sg * math.cos(a - 1.57) + U * math.sin(a - 1.57)) * rr; Q2 = curl(cen, rr, rr * .25, a + 1.57, a + 1.57 - 5.2, S * sg, U, 14); out.append(rib(Q2, N, np.linspace(w * .36, w * .16, 14), h * .6, cc, seed=i + 9))
                b = P[7]; m = b + S * sg * x1 * .16 + U * (.12 * down + .02); out.append(rib(np.array([b, (b + m) / 2 + U * .03, m]), N, [w * .42, w * .28, w * .08], h * .6, cc, seed=i + 5))
    for s in out:
        if (s.n @ N).sum() < 0: s.f = s.f[:, ::-1]; s.normals()
    return out


def moon(c, r, N, phase=.35, cc=MILK, back=None, face=False, h=.03, side=1):
    """the moon on a gable: a crescent or whole, a rim round it"""
    N = unit(N); S = unit(np.cross(V(0, 0, 1), N)) * side; U = V(0, 0, 1); c = V(*c); k = pick(28, 12); A = np.linspace(-math.pi / 2, math.pi / 2, k // 2 + 1); out = []
    if back is not None: B = np.arange(k) / k * PI2; P = np.stack([c + np.outer(np.cos(B), S) * r * q + np.outer(np.sin(B), U) * r * q + N * .004 for q in (1.22, .01)]); s = net(P, hx(back), loop=True); out.append(s)
    o = np.stack([np.cos(A) * r, np.sin(A) * r], 1); i = np.stack([np.cos(A) * r * (1 - 2 * phase), np.sin(A) * r], 1); rows = [o * 1.0, o * .86 + i * .14, o * .30 + i * .70, i]; hh = [0, 1, .8, 0]; P = np.stack([c + np.outer(q[:, 0], S) + np.outer(q[:, 1], U) + N * (h * z + .004) for q, z in zip(rows, hh)]); s = net(P, hx(cc) * np.array([.72, 1.0, 1.0, .72])[:, None, None]); out.append(s)
    for s in out:
        if (s.n @ N).sum() < 0: s.f = s.f[:, ::-1]; s.normals()
    return out


_MASK = {}
def trollface(seed=0, base='#a57f56', tris=None, k=1.0):
    """a kind troll's face as they carve it over a door: heavy brow, a long nose that has seen some years, eyes shut in a smile, wide mouth, ears that hang, a beard of roots. Looks along -y, 1.5 m high, its middle at 0"""
    tris = tris or pick(5200 if k > .8 else 2600 if k > .5 else 1300, 420 if k > .8 else 200); key = (seed, far(), tris)
    if key in _MASK: return turn(_MASK[key])
    R = np.random.RandomState(100 + seed); f = Field((-.62, -.52, -.95), (.62, .22, .78), .016)
    f.ell((0, .06, .12), (.42, .20, .50), 0); f.ell((0, .00, -.10), (.37, .20, .34), .10)                         # skull, jaw
    f.limb((-.32, -.17, .27), (.0, -.22, .22), .070, .085, .07); f.limb((.32, -.17, .27), (.0, -.22, .22), .070, .085, .07)     # brow
    for s in (-1, 1):
        f.ell((s * .22, -.17, .02), (.125, .095, .10), .06); f.ell((s * .175, -.165, .145), (.085, .045, .050), .02)   # cheek, the lid over the eye
        f.ell((s * .47, .02, .12), (.085, .10, .24), .06, rot(ry=s * .30)); f.ell((s * .49, -.055, .10), (.040, .05, .16), .02, rot(ry=s * .30), cut=True)
        f.limb((s * .10, -.24, -.115), (s * .30, -.16, -.055), .034, .020, .03)                                    # the moustache lifts at its ends
    n = V(0, -.20, .20), V(0, -.33, .06), V(0, -.37, -.08), V(0, -.33, -.13); f.chain(n, [.060, .080, .100, .085], .04); f.ell((-.075, -.29, -.09), (.05, .06, .05), .03); f.ell((.075, -.29, -.09), (.05, .06, .05), .03)
    f.chain([V(-.23, -.19, -.13), V(-.12, -.25, -.205), V(0, -.27, -.22), V(.12, -.25, -.205), V(.23, -.19, -.13)], [.010, .020, .024, .020, .010], .012, cut=True)      # a smile
    for s in (-1, 1):       # the eyes, shut: two bows
        a = np.linspace(-1, 1, 7); f.chain([V(s * .175 + q * .085, -.212 + .030 * q * q, .125 + .032 * (1 - q * q)) for q in a], [.011] * 7, .006, cut=True)
        f.chain([V(s * (.11 + .22 * u), -.225 + .04 * u, .335 + .030 * math.sin(u * 3)) for u in np.linspace(0, 1, 5)], [.012] * 5, .008, cut=True)           # and the lines of his brow
    for i in range(9):      # his beard: roots
        x = (i - 4) / 4; l = .62 * (1 - .42 * abs(x)) * R.uniform(.9, 1.1); a = V(x * .27, -.13 + .06 * abs(x), -.27); f.chain([a, a + V(x * .05 + .03 * R.uniform(-1, 1), -.03, -l * .35), a + V(x * .02 + .05 * R.uniform(-1, 1), .01, -l * .72), a + V(x * .10, .05, -l)], [.066, .056, .038, .012], .03)
    for i in range(8):      # and his hair
        x = (i - 3.5) / 3.5; a = V(x * .30, -.05, .52 - .16 * x * x); f.chain([a, a + V(x * .10, -.02, .13), a + V(x * .24, .02, .15 - .06 * abs(x))], [.062, .046, .014], .03)
    f.push(lambda X, Y, Z: .010 * (noise(X * 9, Y * 9, Z * 3 + seed) - .5)); f.halve(1, .10, -1); s = f.mesh(tris)
    s.paint(hx(base)); s.normals(); g = noise(s.p[:, 0] * 14, s.p[:, 1] * 14, s.p[:, 2] * 2.4 + seed); s.c = s.c * (.84 + .30 * g)[:, None]; s.shade(f, .07, (.38, .30, .28), .10); s.c = lerp(s.c, np.clip(s.c * 1.35, 0, 1), (ss(-.24, -.36, s.p[:, 1]) * .8)[:, None]); _MASK[key] = s; return turn(s)


# ---------------------------------------------------------------- panes, lamps

def panes(c, w, h, N, nx=3, ny=3, seed=0, inner=True, bars=PALE, frame_=.07, deep=.03):
    """a window of small panes of horn and gut in a frame, looking along N, its middle at c: amber from without, the blue of the day from within. Gives (wood, light)"""
    N = unit(N); S = unit(np.cross(V(0, 0, 1), N)); U = V(0, 0, 1); c = V(*c); R = np.random.RandomState(int(seed) + 41); wood, light = [], []
    if far(): nx, ny = 1, 1
    for i in range(nx):
        for j in range(ny):
            x0, x1, y0, y1 = ((i / nx) - .5) * w, ((i + 1) / nx - .5) * w, (j / ny - .5) * h, ((j + 1) / ny - .5) * h; k = R.uniform(.72, 1.0) * (1.06 - .16 * (j + .5) / ny); cc = hx(AMBER[R.randint(4)]); m = 3 if not far() else 2; xs, ys = np.linspace(x0, x1, m), np.linspace(y0, y1, m); P = np.array([[c + S * x + U * y + N * (.012 if (0 < a < m - 1 and 0 < b < m - 1) else 0) for b, y in enumerate(ys)] for a, x in enumerate(xs)]); g = np.array([[(1.0 if (0 < a < m - 1 and 0 < b < m - 1) or far() else .80) for b in range(m)] for a in range(m)]) * k
            s = net(P, cc * g[..., None], w=np.minimum(1, g)); s = s if s.n[0] @ N > 0 else net(P, cc * g[..., None], w=np.minimum(1, g), flip=True); light.append(s)
            if inner: q = net(P - N * .006, lerp(hx('#33507e'), hx('#5d7fb4'), k * g[..., None]), w=.30 * g); q = q if q.n[0] @ N < 0 else net(P - N * .006, lerp(hx('#33507e'), hx('#5d7fb4'), k * g[..., None]), w=.30 * g, flip=True); light.append(q)
    t = frame_
    for sg in (-1, 1): wood += [beam(c + S * sg * (w / 2 + t / 2) - U * (h / 2 + t), c + S * sg * (w / 2 + t / 2) + U * (h / 2 + t), t, .13, bars, N), beam(c + U * sg * (h / 2 + t / 2) - S * (w / 2 + t * .4), c + U * sg * (h / 2 + t / 2) + S * (w / 2 + t * .4), t, .14, bars, N)]
    if not far():
        for i in range(1, nx): x = (i / nx - .5) * w; wood.append(beam(c + S * x - U * h / 2, c + S * x + U * h / 2, .022, .045, WALNUT, N, ch=.004))
        for j in range(1, ny): y = (j / ny - .5) * h; wood.append(beam(c + U * y - S * w / 2, c + U * y + S * w / 2, .022, .040, WALNUT, N, ch=.004))
    return wood, light


def lantern(c, s=1.0, seed=0, hang=.0, a=0.0):
    """a lantern of wood and horn, its middle at c: four posts, a little roof with a ring, warm panes. hang: so long a cord over it"""
    b = Bag(); w, h = .105, .15; R = np.random.RandomState(int(seed) + 11)
    for i in range(4):
        N = rot(rz=i * math.pi / 2) @ V(0, -1, 0); S = rot(rz=i * math.pi / 2) @ V(1, 0, 0); P = np.array([[N * w * .86 + S * x + V(0, 0, z) for z in (-h, 0, h)] for x in (-w * .8, 0, w * .8)]); g = np.array([[.72, .85, .66], [1.0, 1.0, .82], [.72, .85, .66]]); q = net(P, hx(AMBER[(i + seed) % 4]) * g[..., None], w=np.minimum(1, g + .1)); b.shine(q if q.n[0] @ N > 0 else net(P, hx(AMBER[(i + seed) % 4]) * g[..., None], w=np.minimum(1, g + .1), flip=True))
        k = N * w * .92 + S * w * .92; b += beam(k - V(0, 0, h * 1.12), k + V(0, 0, h * 1.12), .028, .028, WALNUT, N, ch=.004)
    b += lathe([(.001, -h - .055), (w * 1.0, -h - .05), (w * 1.42, -h - .025), (w * 1.42, -h), (.001, -h)], pick(10, 5), WALNUT); b += lathe([(w * 1.55, h - .005), (w * 1.55, h + .012), (w * .75, h + .085), (.03, h + .115), (.001, h + .12)], pick(10, 5), WALNUT)
    if not far(): b += ring((0, 0, h + .145), .030, .006, '#4a4c50', (0, 1, 0), 5, 10)
    if hang: b += cord([(0, 0, h + .17), (.004, 0, h + .17 + hang)], .008, '#7a6448') if not far() else beam((0, 0, h + .15), (0, 0, h + .17 + hang), .012, .012, WALNUT, (1, 0, 0))
    o = Bag(); o.put(b, a, c, s); return o


# ---------------------------------------------------------------- stone and turf

def footing(pts, z0, z1, w=.30, seed=0, out_side=1, cc=ROCKS, both=False, size=(.24, .40)):
    """a low wall of field stones under the logs, laid as they fit"""
    at, way, L = line(pts); R = np.random.RandomState(int(seed) + 21); out = []; z = z0; row = 0; big = pick(1, 2.1)
    while z < z1 - .05:
        h = min(R.uniform(.20, .30) * big, z1 - z); s = -R.uniform(0, .3)
        while s < L + .05:
            l = R.uniform(*size) * big; m = at(min(max(s + l / 2, 0), L)); d = way(min(max(s + l / 2, .06), L - .06)); a = math.atan2(d[1], d[0]); q = ashlar((0, 0, 0), (l * .54, w * R.uniform(.92, 1.12), h * .56), 50 + int(R.randint(9999)), cc, pick(2, 1), .0, 2, 5.0, .16); q = turn(q, a, (m[0], m[1], z + h / 2)); out.append(q); s += l * .97
        z += h * .96; row += 1
    return out


def tufts(P, N, seed, ln=.16, n=4, cols=STRAW_, w=.012):
    """dead grass standing out of a turf's edge at points P, out along N"""
    if far() or not len(P): return []
    R = np.random.RandomState(int(seed) + 31); P = np.repeat(np.array(P, float), n, 0); N = np.repeat(np.broadcast_to(np.array(N, float), (len(P) // n, 3)), n, 0); D = N + R.normal(0, .42, N.shape) + V(0, 0, .10); P = P + R.normal(0, .035, P.shape); return [straws(P, D, np.cross(D, R.normal(size=D.shape)), ln, w, seed, cols, (.6, 1.05))]


# ---------------------------------------------------------------- a roof: ridge along y

class Roof:
    """hw(y): half its breadth over the walls; eave(y), ridge(y): how high; out: how far it goes beyond the walls at the sides, over: at the gables. Its slope is steepest at the ridge and lies flatter towards the eaves"""
    def __init__(r, hw, eave, ridge, y0, y1, out=.65, over=.55, flare=1.18, soft=.22, sag=.0):
        c = lambda q: q if callable(q) else (lambda y: np.zeros_like(np.asarray(y, float)) + q)
        r.hw, r.eave, r._ridge, r.y0, r.y1, r.out, (r.o0, r.o1), r.flare, r.soft, r.sag = c(hw), c(eave), c(ridge), y0, y1, out, over if isinstance(over, tuple) else (over, over), flare, soft, sag
    def ridge(r, y): m, l = (r.y0 + r.y1) / 2, (r.y1 - r.y0) / 2; return r._ridge(y) - r.sag * (1 - ((np.asarray(y, float) - m) / l) ** 2)
    def z(r, x, y, soft=None):
        """the roof's own height (the turf's top) over a place"""
        soft = r.soft if soft is None else soft; w = r.hw(y); s = (np.sqrt(np.asarray(x, float) ** 2 + soft ** 2) - soft * .55) / w; e, t = r.eave(y), r.ridge(y); a = np.clip(1 - s, 0, 1) ** r.flare; k = 1.0 - (s - 1) * .0; return np.where(s <= 1, e + (t - e) * a, e - (s - 1) * w * .46 * (t - e) / w) * k
    def f(r, up=0.0): return lambda y, x: np.stack([x * r.hw(y) / r.hw((r.y0 + r.y1) / 2), y, r.z(x * r.hw(y) / r.hw((r.y0 + r.y1) / 2), y) + up], -1)
    @property
    def half(r): return float(r.hw((r.y0 + r.y1) / 2)) + r.out
    def under(r, x, y): return r.z(x, y, .02) - .34          # the boards' under side

    def build(r, b, seed=0, snow=.42, bare=None, rafters=1.15, boards_c=SMOKED, turf=.24, holes=(), purlins=True, ice=.5, raft=.075, front=True, back=True, tuft=1.0, thick=None, ends=True):
        """turf on birch bark on boards on rafters, snow over it all. holes: (y, radius) smoke holes in the ridge"""
        Y = np.linspace(r.y0 - r.o0, r.y1 + r.o1, max(2, int((r.y1 - r.y0) / pick(.8, 2.4))) + 1); H = r.half; X = np.r_[np.linspace(-1, -.04, pick(9, 4)), np.linspace(.04, 1, pick(9, 4))] * H; y, x = np.meshgrid(Y, X, indexing='ij'); T = r.f()(y, x); R = np.random.RandomState(int(seed) + 61)
        hole = lambda P, k=1.0: np.min([np.hypot(P[..., 0] / rr, (P[..., 1] - hy) / rr) for hy, rr in holes], 0) < k if holes else np.zeros(P.shape[:-1], bool)
        g = fbm(T[..., 0] * 1.4 + seed, T[..., 1] * 1.4); C = lerp(hx(TURF_), hx(TURF2), ss(.62, .36, g)[..., None]); top = up_net(T, C); b += top
        if holes: q = hole(top.p); top.f = top.f[~q[top.f].any(1)]
        for sg in (-1, 1):                                   # the turf's cut edge along the eaves, bark under it, a log that holds it
            E = r.f()(Y, np.full(len(Y), sg * H)); lo = E - V(0, 0, turf); n = V(sg, 0, 0); q = net(np.stack([E, (E + lo) / 2 + n * .02, lo], 1), np.stack([hx(TURF_) * .9, hx(TURF2), hx('#3f3527')])[None], n=None); b += q if (q.n @ n).sum() > 0 else net(np.stack([E, (E + lo) / 2 + n * .02, lo], 1), np.stack([hx(TURF_) * .9, hx(TURF2), hx('#3f3527')])[None], flip=True)
            bk = lo + n * .05 - V(0, 0, .01); q = up_net(np.stack([bk - n * .5 + V(0, 0, .5 * .5), bk], 1), hx('#cfc4b0')); b += q
            b += [pole(E[i] + n * .02 - V(0, 0, turf * .25), E[i + 1] + n * .02 - V(0, 0, turf * .25) + (E[i + 1] - E[i]) * .04, .058, .055, OLDGREY, seed + i, 8, 2) for i in range(0, len(Y) - 1)] if not far() else []
            if tuft: m = len(Y); t = R.uniform(0, 1, int((r.y1 - r.y0) * 5 * tuft)); yy = r.y0 - r.o0 + t * (r.y1 - r.y0 + r.o0 + r.o1); P = r.f()(yy, np.full(len(t), sg * H)) - np.c_[t * 0, t * 0, R.uniform(.02, turf, len(t))]; b += tufts(P, n - V(0, 0, .35), seed + sg, .17, 3)
        for gy, sg, on in ((r.y0 - r.o0, -1, front), (r.y1 + r.o1, 1, back)):         # and at the gables, behind the barge boards
            if not on: continue
            E = r.f()(np.full(len(X), gy), X); lo = E - V(0, 0, turf); q = net(np.stack([E, lo], 1), np.stack([hx(TURF_) * .85, hx('#4a4030')])[None]); b += q if (q.n[:, 1] * sg).sum() > 0 else net(np.stack([E, lo], 1), np.stack([hx(TURF_) * .85, hx('#4a4030')])[None], flip=True)
        # what is seen from beneath: boards along the house, on rafters
        nb = max(4, int(H / .30)); nb = pick(nb, max(2, nb // 3)); ny = pick(max(2, int((Y[-1] - Y[0]) / 1.6)), 1); YY = np.linspace(Y[0] + .01, Y[-1] - .01, ny + 1); k_ = r.hw((r.y0 + r.y1) / 2)
        for sg in (-1, 1):
            for i in range(nb):
                x0, x1 = sg * H * i / nb, sg * H * (i + 1) / nb; xs = np.array([x0 - sg * .002, x0 + sg * .018, x1 - sg * .018, x1 + sg * .002]); yy, xx = np.meshgrid(YY, xs, indexing='ij'); P = r.f(-turf - .02)(yy, xx); P[..., 2] = np.where(True, r.z(P[..., 0], P[..., 1], .02) - turf - .02, 0); P[:, [0, 3], 2] += .008; cc = vary(boards_c[R.randint(len(boards_c))], R, .12) * .88; C = cc * ((.84 + .3 * noise(yy * 1.1 + i * 5.1, xx * 6 + seed)) * np.array([.6, 1, 1, .6])[None])[..., None]; s = up_net(P, C, w=DRY); s.f = s.f[:, ::-1]; s.normals()
                if holes: q = hole(s.p); s.f = s.f[~q[s.f].any(1)]
                b += s
        n = max(2, int(round((r.y1 - r.y0) / (rafters * pick(1, 1.6))))); r.rafts = np.linspace(r.y0 + .12, r.y1 - .12, n + 1)
        for i, y_ in enumerate(r.rafts):
            for sg in (-1, 1):
                if holes and min(abs(y_ - hy) - rr for hy, rr in holes) < .02: continue
                w = r.hw(y_); xs = np.array([.02, .35, .7, 1.0]) * w; zs = r.z(xs, np.full(4, y_), .02) - turf - .03 - raft; P = np.stack([sg * xs, np.full(4, y_), zs], 1); xe = w + r.out - .10; P = np.r_[P, [[sg * xe, y_, r.z(xe, y_, .02) - turf - .03 - raft]]]; b += dry(tube(P, [raft * .92, raft], pick(8, 4), pick(8, 3), lambda t, a, p, i=i: hx(boards_c[i % len(boards_c)]) * (.80 + .35 * noise(np.cos(a) * 3 + i, np.sin(a) * 3, t * 9))[:, None], cap=True))
        if purlins:
            zr = lambda y_: float(r.z(0, y_, .02)) - turf - .06 - raft * 2.0
            segs = pick(max(1, int((r.y1 - r.y0) / 3)), 1); YP = np.linspace(r.y0 - r.o0 * .8, r.y1 + r.o1 * .8, segs * 2 + 1); b += dry(tube(np.array([(0, y_, zr(y_) - .08) for y_ in YP]), [.125, .12], pick(10, 5), len(YP) * pick(2, 1), lambda t, a, p: hx(boards_c[0]) * (.82 + .3 * noise(np.cos(a) * 3, np.sin(a) * 3, t * 14))[:, None], cap=True))
        if snow:
            def melt(y_, x_):
                q = np.zeros(np.broadcast(y_, x_).shape)
                if bare is not None: q = np.maximum(q, bare(y_, x_))
                for hy, rr in holes: q = np.maximum(q, ss(rr + .95, rr + .25, np.hypot(x_, y_ - hy) + .25 * (noise(x_ * 2 + seed, y_ * 2) - .5)))
                return q
            b.white(snowsheet(r.f(), (r.y0 - r.o0, r.y1 + r.o1), (-H, H), snow, seed, bare=melt if bare is not None or holes else None, thick=thick))
        if ice:
            for sg in (-1, 1): yy = np.linspace(r.y0 - r.o0 * .8, r.y1 + r.o1 * .8, 14); E = r.f()(yy, np.full(14, sg * (H + .05))) - V(0, 0, .16); b.white(icicles(E, seed + sg * 3, ice))
        return b


def barge(b, r, y, sg, w=.26, t=.07, c=PALE, seed=0, tail_=.35, horns=.7, plaited=True):
    """the boards that shut a gable: they follow the roof's line, end below in a curl like a root's, and cross over the ridge"""
    n = pick(13, 6); H = r.half; N = V(0, sg, 0)
    for side in (-1, 1):
        x = np.linspace(0, H + tail_ * .3, n); P = np.stack([side * x, np.full(n, y), r.z(x, np.full(n, y), .02) - .10], 1); D = np.gradient(P, axis=0); D /= np.linalg.norm(D, axis=1, keepdims=True); U = np.cross(D, N) * -side * sg; U = np.where(U[:, 2:] < 0, -U, U); ww = np.linspace(w, w * .86, n); f_ = lambda q, dy: P + U * (ww * q)[:, None] + V(0, dy, 0); R = np.random.RandomState(seed + side); cc = vary(c[R.randint(len(c))], R); g = .84 + .32 * noise(x * 3 + seed, side)
        for face_, dy in ((1, sg * t / 2), (-1, -sg * t / 2)):
            Q = np.stack([f_(-.5, dy), f_(-.40, dy + face_ * sg * .012), f_(.40, dy + face_ * sg * .012), f_(.5, dy)], 1); s = net(Q, cc * (g[:, None] * np.array([.70, 1, 1, .70]))[..., None]); b += s if (s.n[:, 1] * face_ * sg).sum() > 0 else net(Q, cc * (g[:, None] * np.array([.70, 1, 1, .70]))[..., None], flip=True)
        for q, sgn in ((.5, 1), (-.5, -1)): Q = np.stack([f_(q, -t / 2), f_(q, t / 2)], 1); s = net(Q, cc * .9); b += s if (s.n[:, 2] * sgn).sum() > 0 else net(Q, cc * .9, flip=True)
        e = P[-1]; d = D[-1]; a0 = math.atan2(d[2], d[0] * side); rr = w * .62; S = V(side, 0, 0); cen = e + S * math.cos(a0 + 1.57) * rr + V(0, 0, 1) * math.sin(a0 + 1.57) * rr; k = curl(cen, rr, rr * .22, a0 - 1.57, a0 - 1.57 + 4.9, S, V(0, 0, 1), pick(20, 8)); m = len(k)
        for face_ in (1, -1): s = rib(k + V(0, face_ * sg * t * .30, 0), (0, face_ * sg, 0), np.linspace(w * .9, w * .22, m), t * .55, cc); s = s if (s.n[:, 1] * face_ * sg).sum() > 0 else rib(k[::-1] + V(0, face_ * sg * t * .30, 0), (0, face_ * sg, 0), np.linspace(w * .22, w * .9, m), t * .55, cc); b += s
        if plaited and not far():
            for i in range(n - 1): b += plait(P[i] + N * (t / 2 + .010), P[i + 1] + N * (t / 2 + .010), w * .52, N, WORN, None, 2, max(1, round(np.linalg.norm(P[i + 1] - P[i]) / .30)), .30, .020, i)
        if horns:                                           # over the ridge they cross
            z0 = float(r.z(0, y, .02)); a = V(side * -.02, y + sg * .02 * side, z0 - .22); e_ = V(side * -.42 * horns, y + sg * .02 * side, z0 + .62 * horns); mid = (a + e_) / 2 + V(side * .02, 0, .05); K = np.array([a, mid, e_, e_ + V(side * -.02, 0, .16 * horns), e_ + V(side * .10, 0, .22 * horns)]); T = np.linspace(0, 1, pick(12, 5)); Q = np.array([spline(K, u) for u in T])
            for face_ in (1, -1): s = rib(Q + V(0, face_ * sg * .015, 0), (0, face_ * sg, 0), np.linspace(w * .85, w * .25, len(T)), t * .5, cc); s = s if (s.n[:, 1] * face_ * sg).sum() > 0 else rib(Q[::-1] + V(0, face_ * sg * .015, 0), (0, face_ * sg, 0), np.linspace(w * .25, w * .85, len(T)), t * .5, cc); b += s


def carvedpost(c, h, r=.17, seed=0, c_=PALE, band=(.85, 1.45), foot=True, head=True, square=.0, look=(0, -1, 0)):
    """a post as thick as a man's thigh: rings at its foot and head, a plaited band, and at the height of the hands worn slim and pale"""
    R = np.random.RandomState(int(seed) + 71); L = []; cc = vary(c_[R.randint(len(c_))], R); hand = lambda z: ss(band[0] - .18, band[0] + .08, z) * ss(band[1] + .18, band[1] - .08, z)
    prof = [(1.06, 0), (1.06, .16), (1.18, .19), (1.18, .26), (1.04, .30), (1.0, .42)] + [(1.0 - .13 * float(hand(z)), z) for z in np.linspace(.55, 1.85, pick(9, 4))] + [(1.02, 2.0), (1.14, 2.04), (1.14, 2.12), (1.0, 2.16), (.98, max(2.3, h - .62)), (1.02, h - .50), (1.20, h - .44), (1.20, h - .34), (1.04, h - .28), (1.12, h - .06), (1.12, h)]
    prof = [(r * q, z) for q, z in prof if z <= h]; sides = pick(16, 8)
    def paint(A, z, i): g = noise(np.cos(A) * 3 + seed, np.sin(A) * 3, z * 1.1); k = lerp(cc, hx(WORN), (hand(z) * .85)[:, None]) * (.82 + .34 * g)[:, None]; return k * (1 - .30 * ss(.25, .0, z))[:, None]
    L.append(lathe(prof if not far() else prof[::2] + prof[-1:], sides, paint, c))
    if not far():
        for z0, z1 in ((2.24, min(h - .60, 3.3)),):           # carved: strands that wind up round it, over and under
            if z1 - z0 < .3: continue
            for i in range(3):
                for dr in (1, -1): t = np.linspace(0, 1, 26); a = dr * (t * 3.6) + i * PI2 / 3; rr = r * (1.0 + .06 * np.cos(t * 3.6 * 3 + (0 if dr > 0 else math.pi))); P = np.stack([np.cos(a) * rr, np.sin(a) * rr, z0 + (z1 - z0) * t], 1); N = np.stack([np.cos(a), np.sin(a), a * 0], 1); s = rib(P + V(*c), N, r * .26, r * .13, WORN, seed=i); s = s if (s.n * N.repeat(5, 0)).sum() > 0 else rib(P[::-1] + V(*c), N[::-1], r * .26, r * .13, WORN, seed=i); L.append(s)
    if foot: L += [turn(ashlar((0, 0, 0), (r * 1.7, r * 1.6, .13), 30 + int(seed), ROCKS, pick(3, 1)), R.uniform(0, 6), (c[0], c[1], c[2] - .02))]
    return L


def knee(a, b, r=.09, bow=.16, c=PALE, seed=0, side=None):
    """a brace grown crooked: from the post at a up to the beam at b"""
    a, b = V(*a), V(*b); m = (a + b) / 2; d = unit(b - a); o = V(d[2], d[1], -d[0]) if side is None else V(*side); o = o / (np.linalg.norm(o) + 1e-9); P = [a, a + (m - a) * .9 + o * bow * .8, b + (m - b) * .5 + o * bow, b]; cc = c[seed % len(c)] if isinstance(c, list) else c; return tube(np.array(P), [r * 1.05, r * .92, r], pick(8, 4), pick(9, 3), lambda t, q, p: hx(cc) * (.84 + .32 * noise(np.cos(q) * 3 + seed, np.sin(q) * 3, t * 4))[:, None], cap=True)


# ---------------------------------------------------------------- what stands against a house

def stack(b, a, c, h, depth=.42, seed=0, r=.075, side=1):
    """firewood stacked from a to c against a wall, its ends outward (to the right of the way from a to c, or side -1 to the left); snow along its top"""
    a, c = V(a[0], a[1], 0), V(c[0], c[1], 0); D = unit(c - a); L = np.linalg.norm(c - a); N = V(D[1], -D[0], 0) * side; R = np.random.RandomState(int(seed) + 51); ph = lambda x: h * (.86 + .14 * noise(x * .9 + seed, 2.2))
    if far():
        P = np.array([[a + D * x + N * depth + V(0, 0, z) for z in (0, ph(x))] for x in np.linspace(0, L, 5)]); q = net(P, hx('#8d6f50')); b += q if (q.n @ N).sum() > 0 else net(P, hx('#8d6f50'), flip=True); P = np.array([[a + D * x + N * d + V(0, 0, ph(x)) for d in (0, depth)] for x in np.linspace(0, L, 5)]); b.white(paintsnow(up_net(P, V(1, 1, 1)), seed)); return
    z, row = r, 0
    while z < h:
        x = r * (1 + row % 2) + R.uniform(0, r)
        while x < L - r * .5:
            q = r * R.uniform(.78, 1.12)
            if z < ph(x):
                m = 3 + int(R.randint(4)); m = m if m > 3 else 7; A = np.arange(m) / m * PI2 + R.uniform(0, 6); cen = a + D * x + V(0, 0, z); o = depth + R.uniform(-.04, .05); k = q * (1.18 if m < 7 else 1.0); ring_ = np.stack([cen + D * math.cos(t) * k + V(0, 0, math.sin(t) * k) for t in A]); out_ = ring_ + N * o; cc = hx(['#c49a6b', '#b58a5c', '#d0a878', '#a87f56'][R.randint(4)]) * R.uniform(.85, 1.08); bark = hx(['#5b4736', '#6d5642', '#c9c1b3'][min(2, R.randint(8) // 3)]); s = net(np.stack([ring_ + N * (o - .16), out_]), bark, loop=True); s = s if ((s.p - s.p.mean(0)) * s.n).sum() > 0 else net(np.stack([ring_ + N * (o - .16), out_]), bark, loop=True, flip=True); b += s; b += cap(out_, None, N, cc, .72, ((.45, 1.0),), int(R.randint(999)))
            x += q * 2.02
        z += r * 1.72; row += 1
    P = np.array([[a + D * x + N * d + V(0, 0, ph(x) - .02) for d in (0, depth - .12)] for x in np.linspace(0, L, 6)]); b += up_net(P, hx('#5b4736'))
    e = a + (c - a) * .5; th = math.atan2(D[1], D[0]); s = snowsheet(lambda u, v: np.stack([u, v, ph(u + L / 2) - .02], -1), (-L / 2 + .02, L / 2 - .02), (.02, depth) if side < 0 else (-depth, -.02), .17, seed, (.04, .06), .04, .10, .05, step=.25, corner=.10); b.white(turn(s, th, tuple(e)))


def bracket(b, p, N, seed=0, reach=.55, hang=.12):
    """an arm from a wall or a post with a lantern on it; gives where the light is"""
    p, N = V(*p), unit(N); e = p + N * reach; S = np.cross(N, V(0, 0, 1)); b += beam(p, e + N * .06, .06, .07, WALNUT, V(0, 0, 1), seed); b += knee(p - V(0, 0, .30), p + N * reach * .62 - V(0, 0, .03), .024, .05, WALNUT, seed, -N); c = e - V(0, 0, .30 + hang); b.put(lantern((0, 0, 0), 1.15, seed, hang), math.atan2(S[1], S[0]), tuple(c)); b.white(cushion(tuple(c + V(0, 0, .30)), .15, .15, .09, seed, n=(4, 9) if not far() else (3, 6))); return c


def swag(b, a, c, sag, items, seed=0, every=.35, cord_='#8a7452'):
    """a line hung between a and c with things on it: items(b, place, i) hangs one"""
    a, c = V(*a), V(*c); L = np.linalg.norm(c - a); n = max(6, int(L / .35)); T = np.linspace(0, 1, n); P = np.array([a + (c - a) * t - V(0, 0, sag * 4 * t * (1 - t)) for t in T]); b += tube(P, [.009], pick(5, 3), pick(n, 5), hx(cord_)); m = max(1, int(L / every))
    for i in range(m): t = (i + .5) / m; items(b, a + (c - a) * t - V(0, 0, sag * 4 * t * (1 - t)), i)


# ---------------------------------------------------------------- the mountain's own stone

def crag(c, rr, seed, tris, vox, void=(), more=(), planes=16, rough=.30, bored=()):
    """a piece of the mountain as frost has split it: a lump cut off along slanting planes, stepped where the beds lie, hollow at `void` ((low corner, high corner), ..). more: (middle, radii) of lumps that grow out of it. bored: (middle, radii) of what water has hollowed out, rough within"""
    R = np.random.RandomState(int(seed) + 300); all_ = [(V(*c), V(*rr))] + [(V(*a), V(*q)) for a, q in more]; lo, hi = np.min([a - q for a, q in all_], 0) - .4, np.max([a + q for a, q in all_], 0) + .4; lo[2] = max(lo[2], -1.0); f = Field(lo, hi, vox); X, Y, Z = f.ax[0][:, None, None], f.ax[1][None, :, None], f.ax[2][None, None, :]; big = float(max(rr)); wx, wy, wz = (.34 * big * .3 * (fbm(X * 2.2 / big + seed + i * 9, Y * 2.2 / big, Z * 2.2 / big) - .5) * 2 for i in range(3)); d = np.full(f.n, 9.0, F)
    for a, q in all_:
        e = d_ell(X + wx, Y + wy, Z + wz, a, q)
        for i in range(planes):          # frost has taken slabs off it: planes that lean a little inward, steep ones and the beds' own slant
            t = (i + R.uniform(-.3, .3)) / planes * PI2 * 2.6; n = unit(V(math.cos(t), math.sin(t), R.choice([.12, .35, .7, 1.6]))); w = float(np.linalg.norm(n * q)) * R.uniform(.70, .90); e = np.maximum(e, (X - a[0] + wx) * n[0] + (Y - a[1] + wy) * n[1] + (Z - a[2] + wz) * n[2] - w)
        d = np.minimum(d, e)
    s1 = (Z + .32 * X + .14 * Y + wx * 1.5) / (big * .30); d = d - rough * big * .10 * (ss(.0, .16, s1 % 1.0) * ss(1.0, .80, s1 % 1.0) - .6) - rough * big * .16 * (fbm(X * 3.6 / big, Y * 3.6 / big, Z * 5.0 / big + seed) - .5); f.d[...] = np.clip(np.broadcast_to(d, f.d.shape), -f.far * 4, f.far * 4)
    for a, q in void: a, q = V(*a), V(*q); f.box(tuple((a + q) / 2), tuple((q - a) / 2), None, .22, .12, cut=True)
    for a, q in bored: f.ell(a, q, .55, cut=True)
    if len(bored):
        lo, hi = np.min([V(*a) - V(*q) for a, q in bored], 0) - .6, np.max([V(*a) + V(*q) for a, q in bored], 0) + .6; f.push(lambda X, Y, Z: .30 * (fbm(X * .8 + seed, Y * .8, Z * .9) - .5) * 2 + .14 * (ss(.0, .3, ((Z + .3 * Y + .2 * X) * .9) % 1.0) * ss(1.0, .7, ((Z + .3 * Y + .2 * X) * .9) % 1.0) - .5), lo, hi)
    return f.mesh(tris)


def rockpaint(s, seed=0, dryin=None, lichen=1.0):
    """grey, its beds lighter and darker, orange and yellow lichen where it has stood dry. dryin(points): what is indoors"""
    s.normals(); g = fbm(s.p[:, 0] * .8 + seed, s.p[:, 1] * .8, s.p[:, 2] * 1.6); st = noise(s.p[:, 0] * .5, s.p[:, 1] * .5, (s.p[:, 2] + .32 * s.p[:, 0]) * 4 + seed); s.c = lerp(hx('#75737a'), hx('#a59f98'), g[:, None]) * (.80 + .32 * st)[:, None]; q = noise(s.p[:, 0] * .7, s.p[:, 1] * .7, seed) > .45
    for k, c, a in ((2.4, '#b3a45a', .64), (3.4, '#b9773f', .70), (1.7, '#8f9a86', .60)): m = ss(a, a + .07, noise(s.p[:, 0] * k + seed, s.p[:, 1] * k, s.p[:, 2] * k)) * .75 * lichen * q; s.c = lerp(s.c, hx(c), m[:, None])
    s.w = np.where(dryin(s.p), DRY, 0.0) if dryin is not None else np.zeros(len(s.p)); return s


def rocksnow(b, s, depth=.30, seed=0, lim=.52, keep=None):
    """snow on what faces up of a stone: the same skin lifted, sunk where the stone is steep"""
    u = ss(lim - .16, lim + .16, s.n[:, 2] + .25 * (noise(s.p[:, 0] * 1.3 + seed, s.p[:, 1] * 1.3) - .5)) * (s.w < 5)
    if keep is not None: u = u * keep(s.p)
    _, same = np.unique(np.round(s.p, 4), axis=0, return_inverse=True); same = same.reshape(-1); f = same[s.f]; e = np.concatenate([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]]]); m = same.max() + 1; w = np.bincount(same, u, m) / np.bincount(same, minlength=m)      # its edge runs smoothly over the stone, or it ends in teeth
    for _ in range(5): w = .4 * w + .6 * (np.bincount(e[:, 0], w[e[:, 1]], m) + np.bincount(e[:, 1], w[e[:, 0]], m)) / np.maximum(np.bincount(e[:, 0], minlength=m) + np.bincount(e[:, 1], minlength=m), 1)
    u = ss(.18, .72, w[same])
    q = Skin(s.p + V(0, 0, 1) * (depth * u - .10 * (1 - u))[:, None] + s.n * (.05 * u - .06 * (1 - u))[:, None], s.f[(u[s.f] > .02).any(1)]); q.c = np.ones_like(q.p); q.w = np.zeros(len(q.p)); q.normals(); b.white(paintsnow(q, seed))

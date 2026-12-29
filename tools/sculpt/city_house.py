"""The builder of the city's houses (2026-12-29): walls of daub in a timber frame, of upright planks, lying boards, logs or stone; steep roofs of shingle, tile, thatch or turf; storeys that
jut out over the street; shutters, shop boards, doors; and what stands inside. A house is planned with its ridge along y and its gable toward the street (-y), the ground at 0, the middle of its
plot over 0,0; `turned` lays it with its long side to the street. Beside the shape it writes down what the game must know (`Row`), in the game's axes: x to the right, y up, z out to the street."""
import sys, os, json; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from city import *
PL_ = lambda y0, sg=1: (lambda a, b, h: np.stack(np.broadcast_arrays(sg * np.asarray(a, float), y0 - sg * np.asarray(h, float), np.asarray(b, float)), -1))
SD_ = lambda x0, sg=1: (lambda a, b, h: np.stack(np.broadcast_arrays(x0 + sg * np.asarray(h, float), sg * np.asarray(a, float), np.asarray(b, float)), -1))
UP_ = lambda z: (lambda a, b, h: np.stack(np.broadcast_arrays(np.asarray(a, float), np.asarray(b, float), z + np.asarray(h, float)), -1))
WASH = dict(cream=['#d9cba8', '#cbbb94'], white=['#e0d8c2', '#d3c9b0'], ochre=['#bd9c66', '#ab8a57'], rose=['#b58b72', '#a77e66'], straw=['#c9b686', '#b9a577'], blue=['#a9b4ae', '#9ca8a3'], mud=['#a68f6d', '#94805f'], clay=['#b99b70', '#a98b62'])
PAINT = dict(red='#7a3b2d', blue='#465a66', green='#535f40', ochre='#96733c', black='#38322d', white='#cfc5ab', bare=None)
TIMB = dict(tar=TARD, oak=OAKG, new=NEW, brown=['#6f563e', '#664e38', '#785e45', '#5f4833'], red=['#7a4236', '#703a2f', '#81493c', '#6b4238'], grey=['#8f887c', '#857e72', '#999286'], honey=['#a07c50', '#957248', '#ab885a', '#8b6a44'], dark=['#5d4a3a', '#554334', '#665241', '#4d3d30'])
TURF = ['#7b8b45', '#879650', '#6d7d3c', '#93a05a']
SOD = ['#6b7040', '#83844a', '#a3955a', '#b7a566']          # a roof's: two greens, two of straw
class Row(dict):
    """what the game is told about a house; the makers give it Blender's axes, it keeps the game's"""
    def __init__(s, name): super().__init__(name=name, doors=[], rooms=[], windows=[], lamps=[], beds=[], seats=[], walls=[], stands=[], things=[])
    def put(s, k, x, y, z, yaw=0, **o): s.setdefault(k, []).append(dict(x=rd(x), y=rd(z), z=rd(-y), yaw=rd(yaw), **o))
    def wall(s, x0, y0, x1, y1, half, z0, z1): s['walls'].append([rd(v) for v in (x0, -y0, x1, -y1, half, z0, z1)])
    def stand(s, P, z):
        """a floor, a walk or a ramp: its corners (Blender's x, y) and its height, one for all or one for each"""
        P = list(P); z = [z] * len(P) if np.isscalar(z) else list(z); s['stands'].append(dict(q=[[rd(x), rd(-y)] for x, y in P], y=[rd(v) for v in z]))
    def box(s, x0, x1, y0, y1, z): s.stand([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], z)
    def turn(s):          # a quarter turn, as `turned` gives the shape: what lay toward +x lies toward the street, x, z -> -z, x (tools/art/city_holds.py holds the two together)
        def go(o):
            if 'q' in o: o['q'] = [[rd(-z), rd(x)] for x, z in o['q']]
            if 'x' in o: o['x'], o['z'] = map(rd, (-o['z'], o['x'])); o['yaw'] = rd((o.get('yaw', 0) - 90 + 180) % 360 - 180)
            if 'x0' in o: a, b, c, d = o['x0'], o['x1'], o['z0'], o['z1']; o['x0'], o['x1'], o['z0'], o['z1'] = map(rd, (-d, -c, a, b))
        for k, v in s.items():
            if isinstance(v, dict): go(v)
            if isinstance(v, list):
                for o in v: go(o) if isinstance(o, dict) else None
        s['walls'] = [[rd(v) for v in (-w[1], w[0], -w[3], w[2], *w[4:])] for w in s['walls']]
rd = lambda v: round(float(v), 3) + 0.0
ROWS = os.path.join(HERE, '..', '..', 'assets', 'models', 'city_buildings.json')
def keep(row):
    """its row into the file, the others left as they are; one set at a time, for several are made side by side"""
    import time
    lock = ROWS + '.lock'; t = time.time()
    while True:
        try: os.close(os.open(lock, os.O_CREAT | os.O_EXCL)); break
        except (FileExistsError, PermissionError):
            if time.time() - t > 20: break          # whoever held it is gone
            time.sleep(.05)
    try:
        d = json.load(open(ROWS, encoding='utf8')) if os.path.exists(ROWS) else {}; d[row['name']] = {k: v for k, v in row.items() if k != 'name' and v not in ([], None)}
        with open(ROWS + '.new', 'w', encoding='utf8', newline='\n') as f: f.write('{\n' + ',\n'.join('%s: %s' % (json.dumps(k), json.dumps(d[k], separators=(',', ':'))) for k in sorted(d)) + '\n}\n')
        os.replace(ROWS + '.new', ROWS)
    finally:
        try: os.remove(lock)
        except OSError: pass
def turned(L):          # +x comes to face the street (-y)
    for q in L:
        if q.n is None: q.normals()
        for v in (q.p, q.n): v[:, [0, 1]] = np.stack([v[:, 1], -v[:, 0]], 1) * 1.0
    return L
def warped(L, seed, H, D, lean=.012, sag=.10, eave=3.0):
    """nothing old stands straight: the house leans a little, its ridge sinks in the middle, its plan is not square"""
    R = rs(seed + 3); lx, ly = R.normal(0, lean, 2); k = R.uniform(-.012, .012)
    for q in L:
        x, y, z = q.p.T; up = np.maximum(z, 0); t = ss(eave * .7, H, z); q.p = np.stack([x * (1 + k * y / 4) + lx * up + .03 * np.sin(y * .9 + seed) * ss(.5, eave, z), y + ly * up, z - sag * t * (1 - np.clip(2 * y / D, -1.1, 1.1) ** 2) - .02 * np.sin(x * 1.3 + y * .7 + seed) * ss(.5, eave, z)], 1)
    return L
# --- openings
class Op(Hole):
    """a square opening: k door, win, shop"""
    def __init__(s, k, u, w, z0, z1, **o): super().__init__(u, w, z0, z1, arch=False); s.k, s.z1, s.o = k, z1, o
    def flip(s): return Op(s.k, -s.u, s.r * 2, s.z0, s.z1, **s.o)
flat_top = lambda z: (lambda a: np.full(np.shape(a), z, float))
def tent(half, eave, rise, d=0.0): return lambda a: eave + rise * (1 - np.abs(np.asarray(a, float)) / half) - d
def nrm(at): v = at(np.array([0.]), np.array([0.]), np.array([1.]))[0] - at(np.array([0.]), np.array([0.]), np.array([0.]))[0]; return v / np.linalg.norm(v)
def panel(at, u0, u1, z0, z1, ops, top, h=0.0, step=.34, wash='cream', seed=0, inner=None, foul=1.0, bump=.012):
    """a skin of limewashed clay between the timbers, worn at its foot, dark under the eaves; inner: how thick the wall is, for the same skin seen from within"""
    A = lambda a, b, q: at(a, np.minimum(b, top(a)), q + (bump * (noise(np.asarray(a) * 1.7 + seed, np.asarray(b) * 1.7) - .5) * 2 if not far_() else 0)); s = net(A, u0, u1, z0, z1, step if not far_() else 1.3, ops, h=h, fine=not far_()); N = nrm(at); s.n = np.tile(N, (len(s.p), 1)); v = np.cross(s.p[s.f[:, 1]] - s.p[s.f[:, 0]], s.p[s.f[:, 2]] - s.p[s.f[:, 0]]); s.f = s.f[np.linalg.norm(v, axis=1) > 1e-6]
    a, b = s.a, np.minimum(s.b, top(s.a)); w = WASH[wash]; n1, n2 = noise(a * .7 + seed, b * .7), noise(a * 3.1 + seed, b * 3.1); c = hx(w[0]) * (.90 + .16 * n1 + .05 * (n2 - .5))[:, None]; c = lerp(c, hx(w[1]) * .92, ss(.5, .75, n2 * .5 + n1 * .5)[:, None]); g = np.maximum(ss(.75, .05, b - z0 + .5 * (n1 - .5)), .0) * foul; c = lerp(c, hx('#8f7c5e'), (g * .55)[:, None]); e = ss(.55, .0, top(a) - b) * .22; c = c * (1 - e)[:, None]; c = c * (1 + .10 * (noise(a * .9 + seed, b * 7.0) - .5) * 2)[:, None]; s.c = np.clip(c, 0, 1); L = [s] + ([cracks(at, u0, u1, z0, ops, top, seed, w[1])] if not far_() and foul > 0 else [])
    if inner: q = Skin(s.p - N * (inner + 0 * h), s.f[:, ::-1].copy()); q.n = -s.n; soot = ss(1.4, 3.4, b) * .28; q.c = np.clip(lerp(hx('#e2d6ba') * (.88 + .18 * n1)[:, None], hx('#8a7355'), soot[:, None]), 0, 1); L.append(q)
    return join([q for q in L if q is not None])
def hexed(c): return '#%02x%02x%02x' % tuple(int(np.clip(v, 0, 1) * 255) for v in c)
def cracks(at, u0, u1, z0, ops, top, seed, c):
    """thin dry cracks in the clay, and the strokes of the hand that laid it"""
    R = rs(seed + 17); L = []; n = int((u1 - u0) * 1.1)
    for i in range(n):
        u = R.uniform(u0 + .2, u1 - .2); z = R.uniform(z0 + .3, max(z0 + .5, float(top(u)) - .4)); d = R.choice([1.5, 1.7, .1, 3.0]) + R.normal(0, .3); ln = R.uniform(.12, .5); P = [(u, z)]
        for k in range(7): d += R.normal(0, .55); P.append((P[-1][0] + math.cos(d) * ln / 7, P[-1][1] + math.sin(d) * ln / 7))
        P = np.array(P)
        if any((o.deep(P[:, 0], P[:, 1]) > -.12).any() for o in ops) or (P[:, 1] > top(P[:, 0]) - .1).any() or P[:, 0].min() < u0 or P[:, 0].max() > u1 or P[:, 1].min() < z0: continue
        L.append(ribbon(at(P[:, 0], P[:, 1], P[:, 0] * 0 + .014), .003, np.array([.0004, .0016, .0026, .0030, .0026, .0020, .0012, .0004]), hexed(hx(c) * R.uniform(.62, .78)), nrm(at)))
    return join(L) if L else None
def walllamp(p, n, d):
    """an iron dish of oil on an arm from the wall: p is where its flame burns, n the way to the wall, d how far off that is"""
    if far_(): return None
    p, n = np.array(p, float), np.array(n, float); c = '#4b4744'; s = lathe([(.010, -.064), (.050, -.058), (.080, -.030), (.088, -.002), (.078, -.002), (.066, -.022), (.002, -.026)], 12, hx(c)); s.c[len(s.c) * 4 // 7:] *= .62; s.p = s.p + p; k = V(0, 0, -.074)
    return join([s, bar(p + k - n * .03, p + k + n * d, .026, .020, Z_, [c], 3, 2, grain=0), bar(p + k + n * d * .97 + V(0, 0, -.20), p + k + n * d * .30, .020, .018, Z_, [c], 4, 2, grain=0), bar(p + n * (d - .008) + V(0, 0, -.32), p + n * (d - .008) + V(0, 0, .02), .050, .016, n, [c], 5, 2, grain=0), bar(p + V(0, 0, -.03), p + V(.004, .006, -.002), .012, .012, V(0, 1, 0), ['#2b2420'], 6, 1, grain=0)])
def bald(at, u, z, r, seed, wash):
    """a place where the clay has come off and the woven rods show: a ragged rim of thick clay, the rods in a dark hollow"""
    if far_(): return None
    R = rs(seed); n = 22; t = np.arange(n) / n * 6.2832; k = r * (1 + .20 * np.sin(t * 2 + seed) + .10 * np.sin(t * 5 + seed * 3) + R.uniform(-.07, .07, n)); a, b = np.cos(t) * k * 1.2, np.sin(t) * k; L = []; W0 = hx(WASH[wash][1])
    def ring(s0, h0, s1, h1, c0, c1): P = np.concatenate([at(u + a * s_, z + b * s_, a * 0 + h) for s_, h in ((s0, h0), (s1, h1))]); i = np.arange(n); j = (i + 1) % n; s = Skin(P, np.concatenate([np.stack([i, j, n + j], 1), np.stack([i, n + j, n + i], 1)])); s.n = np.tile(nrm(at), (2 * n, 1)); s.c = np.clip(np.concatenate([np.tile(c0, (n, 1)), np.tile(c1, (n, 1))]) * R.uniform(.94, 1.06, (2 * n, 1)), 0, 1); return s
    L += [ring(1.22, .012, 1.05, .030, W0 * .98, W0 * .90), ring(1.05, .030, .97, .010, hx('#8d7858'), hx('#4b3d2d'))]; P = np.concatenate([at(u + a, z + b, a * 0 + .008), at(np.array([u]), np.array([z]), np.array([.008]))]); s = Skin(P, [(n, i, (i + 1) % n) for i in range(n)]); s.n = np.tile(nrm(at), (n + 1, 1)); s.c = np.tile(hx('#4b3d2d'), (n + 1, 1)); L.append(s)
    A, B = [], []
    for i, y in enumerate(np.arange(-r * 1.3, r * 1.3, .045)):          # each rod from rim to rim
        x = [a[j] + (a[(j + 1) % n] - a[j]) * (y - b[j]) / (b[(j + 1) % n] - b[j]) for j in range(n) if (b[j] > y) != (b[(j + 1) % n] > y)]
        if len(x) > 1 and max(x) - min(x) > .06: A.append(at(u + min(x) * .98, z + y, .014 + .008 * (i % 2))); B.append(at(u + max(x) * .98, z + y, .022 - .008 * (i % 2)))
    if A: L.append(bars(A, B, .036, .020, nrm(at), HAZEL, seed, 4, wob=.008, grain=0))
    return join(L)
def spans(lo, hi, ops, u, pad=0.0):
    """what is left of an upright line at u from lo to hi when the openings are taken out"""
    S = [(lo, hi)]
    for o in ops:
        if abs(u - o.u) < o.r + pad: S = [q for a, b in S for q in ((a, min(b, o.z0)), (max(a, o.z1), b)) if q[1] - q[0] > .04]
    return S
def frame(at, u0, u1, z0, z1, ops, top, seed, wood='tar', posts=None, rails=(), braces=True, inner=.16, w=.18, gable=None, step=1.25, foot_=True):
    """the timbers of a wall: sill, posts, rails, plate, braces, and the studs of a gable over them"""
    N = nrm(at); c = TIMB[wood]; hc = -.075; T = .21; R = rs(seed); n = max(1, int(round((u1 - u0) / step))); P = list(np.linspace(u0 + w / 2, u1 - w / 2, n + 1)) if posts is None else list(posts); P = [p for p in P if not any(abs(p - o.u) < o.r + w * .5 for o in ops)]; A, B, W = [], [], []
    for o in ops: P += [q for q in (o.u - o.r - w / 2, o.u + o.r + w / 2) if u0 < q < u1 and o.k != 'win']
    for p in P:
        for a, b in spans(z0, float(min(z1, top(p)) - .02), [o for o in ops if o.k != 'win'], p): A.append(at(p, a, hc)); B.append(at(p, b, hc)); W.append(w)
    L = [bars(A, B, np.array(W), T, N, c, seed, 4, grain=2)]
    def rail(z, h=.17, t=.18, wide_=None):
        S = [(u0, u1)] if wide_ is None else [wide_]
        for o in ops:
            if o.z0 - .05 < z < o.z1 + .05: S = [q for a, b in S for q in ((a, min(b, o.u - o.r)), (max(a, o.u + o.r), b)) if q[1] - q[0] > .08]
        return [bar(at(a, z, hc), at(b, z, hc), h, t, N, c, seed + int(z * 31) + int(a * 7), 5, grain=2) for a, b in S]
    for z in rails: L += rail(z)
    if foot_: L += rail(z0 + .09, .20, .23)
    L += rail(z1 - .09, .20, .23) if gable is None else rail(z1 - .09, .20, .23)
    if braces and not (far_() and False):
        zr = min([r for r in rails if r > z0 + .3] or [z1]); d = min(.95, (u1 - u0) * .28)
        for s, u in ((1, u0 + w), (-1, u1 - w)):
            a, b = (u, zr - .12), (u + s * d, z0 + .22)
            if not any(o.u - o.r - .1 < x < o.u + o.r + .1 for o in ops for x in np.linspace(a[0], b[0], 5)): L.append(bar(at(*a, hc + .005), at(*b, hc + .005), .14, .17, N, c, seed + 50 + s, 4, grain=2))
    if gable:          # over the plate: a king post, two studs, a collar
        half, eave, rise = gable; q = tent(half, eave, rise, .10)
        U = [u for u in np.linspace(-half * .62, half * .62, 4 if half > 2.4 else 3) if not any(abs(u - o.u) < o.r + .12 and o.z1 > eave for o in ops)]; L.append(bars([at(u, eave + .02, hc) for u in U], [at(u, float(q(u)) - w * .5 * rise / half, hc) for u in U], w * .9, T * .9, N, c, seed + 60, 3, grain=2)); zc = eave + rise * .46; e = half * (1 - .46) - .12; L += rail(zc, .15, .17, (-e, e))
    return join(L)
def upright(at, u0, u1, z0, top, ops, seed, pal, w=.25, th=.05, h=0.0, batten=False):
    """standing planks, each with its own breadth and length"""
    if far_(): return panel(at, u0, u1, z0, float(np.max(top(np.linspace(u0, u1, 9)))), ops, top, h + .02, wash='cream', seed=seed), 'far'
    R = rs(seed); e = [u0]
    while e[-1] < u1 - .001: e.append(min(u1, e[-1] + w * R.uniform(.72, 1.28)))
    if e[-1] - e[-2] < .09: e.pop(-2)
    A, B, W = [], [], []
    for a, b in zip(e[:-1], e[1:]):
        u = (a + b) / 2; t = float(max(top(a + .01), top(b - .01), top(u)))
        for p, q in spans(z0, t - .01, ops, u): j = R.uniform(-.007, .009); A.append(at(u, p, h - th / 2 + j)); B.append(at(u, q, h - th / 2 + j)); W.append(b - a - .010)
    L = [bars(A, B, np.array(W), th, nrm(at), pal, seed, 3, wob=.006, grain=4)]
    A0, D0 = at(np.array([0.]), np.array([0.]), np.array([0.]))[0], unit(at(np.array([1.]), np.array([0.]), np.array([0.]))[0] - at(np.array([0.]), np.array([0.]), np.array([0.]))[0]); q = L[0]; q.p[:, 2] = np.minimum(q.p[:, 2], top((q.p - A0) @ D0) - .01)          # sawn off along the roof
    if batten: X = e[1:-1]; Q = [(u, p, q) for u in X for p, q in spans(z0, float(top(u)) - .03, ops, u, .03)]; L.append(bars([at(u, p, h + .018) for u, p, q in Q], [at(u, q, h + .018) for u, p, q in Q], .065, .03, nrm(at), pal, seed + 9, 3, grain=1))
    return join(L)
def planks(at, u0, u1, z0, top, ops, seed, wood='grey', **k):
    """the same, near and far"""
    q = upright(at, u0, u1, z0, top, ops, seed, TIMB[wood], **k)
    if isinstance(q, tuple): s = q[0]; m = np.mean([hx(c) for c in TIMB[wood]], 0); s.c = np.clip(m * (.86 + .24 * noise(s.p[:, 0] * 2 + seed, s.p[:, 1] * 2, s.p[:, 2] * .5))[:, None], 0, 1); a = np.arange(u0 + .4, u1, .8); S = [(u, p, r) for u in a for p, r in spans(z0, float(top(u)) - .05, ops, u, .05)]; return join([s] + [thinline(at, u, p, r, m * .62) for u, p, r in S])
    return q
def thinline(at, u, p, r, c): s = Skin(at(np.array([u - .02, u + .02, u + .02, u - .02]), np.array([p, p, r, r]), np.zeros(4) + .035), [(0, 1, 2), (0, 2, 3)]); s.n = np.tile(nrm(at), (4, 1)); s.c = np.tile(c, (4, 1)); return s
def courses(at, u0, u1, z0, z1, ops, seed, wide=None, wood='brown', kind='board', w=.24, inner=False):
    """lying boards that overlap, or round logs; wide(z): from where to where the wall reaches at that height"""
    N = nrm(at); R = rs(seed); n = max(1, int(round((z1 - z0) / w))); A, B = [], []; hh = 0 if kind == 'board' else -.10
    for i in range(n):
        z = z0 + (i + .5) * (z1 - z0) / n; a, b = (u0, u1) if wide is None else wide(z + (.3 if kind == 'board' else .1) * w); S = [(a, b)] if b - a > .1 else []
        for o in ops:
            if o.z0 - .02 < z < o.z1 + .02: S = [q for a, b in S for q in ((a, min(b, o.u - o.r)), (max(a, o.u + o.r), b)) if q[1] - q[0] > .06]
        for a, b in S:
            m = max(1, int(round((b - a) / 4.5))) if kind == 'board' else 1; e = np.linspace(a, b, m + 1)
            for p, q in zip(e[:-1], e[1:]): A.append(at(p, z, hh)); B.append(at(q, z, hh))
    if kind == 'board': return bars(A, B, (z1 - z0) / n * 1.16, .035, N + V(0, 0, -.16), TIMB[wood], seed, 5, wob=.005, grain=3)
    return bars(A, B, (z1 - z0) / n * 1.02, .27, N, TIMB[wood], seed, 5, ch=.085, wob=.010, grain=2, end='#a98a60')
# --- windows, shutters, doors
def shutter(at, u, z0, z1, w, seed, paint, side, ajar=0.0, ledges=True):
    """one leaf, hung at u and laid open to its side (1: to the right), a little off the wall"""
    n = 2 if w < .42 else 3; N = nrm(at); c = [paint] if paint else OAKG; f = lambda x, z, h: at(u + side * x * math.cos(ajar), z, .05 + h + x * math.sin(ajar)); X = (np.arange(n) + .5) * w / n; L = [bars([f(x, z0, 0) for x in X], [f(x, z1, 0) for x in X], w / n - .006, .028, N, c, seed, 3, grain=3, tone=(.9, 1.08))]
    if not far_() and ledges: L.append(bars([f(.01, z, .024) for z in (z0 + .16, z1 - .16)], [f(w - .01, z, .024) for z in (z0 + .16, z1 - .16)], .085, .022, N, c, seed + 2, 2, grain=1, tone=(.8, .95)))
    return join(L)
def window_(at, o, seed, wood='tar', paint=None, open_=False, d=.15):
    """a framed window: posts, sill, head, two bars within, shutters laid back; dark behind when nobody can go in"""
    N = nrm(at); c = TIMB[wood]; u0, u1, z0, z1 = o.u - o.r, o.u + o.r, o.z0, o.z1; b = .09; L = [bars([at(u0 - .02, z0 - .10, -.05), at(u1 + .02, z0 - .10, -.05)], [at(u0 - .02, z1 + .10, -.05), at(u1 + .02, z1 + .10, -.05)], b, .22, N, c, seed, 3, grain=1), bar(at(u0 - .16, z0 - .04, -.02), at(u1 + .16, z0 - .04, -.02), .08, .30, N, c, seed + 1, 3), bar(at(u0 - .12, z1 + .05, -.04), at(u1 + .12, z1 + .05, -.04), .11, .24, N, c, seed + 2, 3)]
    if not open_: L.append(dark(at, u0, u1, z0, z1, -.11 if not far_() else -.02, '#2b2521'))
    m = 1 if o.r < .34 else 2; X = [u0 + (i + 1) * o.r * 2 / (m + 1) for i in range(m)]
    if not far_(): L.append(bars([at(x, z0, -.06) for x in X], [at(x, z1, -.06) for x in X], .045, .045, N, c, seed + 3, 2, grain=0))
    s = o.o.get('shut', 2); r = rs(seed)
    if s: L += [shutter(at, o.u + sd * (o.r + .07), z0 - .03, z1 + .03, o.r - .01, seed + 5 + sd, paint, sd, r.uniform(.04, .22)) for sd in ((1, -1) if s == 2 else (1,))]
    return join(L)
def doorframe(at, o, seed, wood='tar', carved=False):
    N = nrm(at); c = TIMB[wood]; u0, u1, z0, z1 = o.u - o.r, o.u + o.r, o.z0, o.z1; L = [bars([at(u0 - .07, z0 - .12, -.05), at(u1 + .07, z0 - .12, -.05)], [at(u0 - .07, z1 + .16, -.05), at(u1 + .07, z1 + .16, -.05)], .15, .30, N, c, seed, 4), bar(at(u0 - .22, z1 + .08, -.04), at(u1 + .22, z1 + .08, -.04), .18, .33, N, c, seed + 1, 3), bar(at(u0, z0 - .05, -.05), at(u1, z0 - .05, -.05), .12, .30, N, OAKG, seed + 2, 3)]
    if carved and not far_():          # a cut band winding up the posts, in light paint
        for x in (u0 - .07, u1 + .07): z = np.linspace(z0 + .15, z1 - .1, 26); L.append(ribbon(at(x + .035 * np.sin(z * 9), z, z * 0 + .103), .022, np.full(26, .006), '#cbb27e', N))
    return join(L)
def doorleaf(at, u0, w, z0, z1, seed, paint=None, side=1, h=-.06):
    """planks, two ledges behind, two straps, a ring"""
    N = nrm(at); n = max(3, int(round(w / .24))); X = u0 + (np.arange(n) + .5) * w / n; c = [paint] if paint else OAKG; L = [bars([at(x, z0, h) for x in X], [at(x, z1, h) for x in X], w / n - .006, .05, N, c, seed, 4, grain=3, tone=(.9, 1.08))]; zz = (z0 + .32, z1 - .32); hx_ = u0 if side > 0 else u0 + w
    L.append(bars([at(u0 + .03, z, h - .045) for z in zz], [at(u0 + w - .03, z, h - .045) for z in zz], .14, .04, -N, OAKG, seed + 1, 3)); L.append(bars([at(hx_, z, h + .032) for z in zz], [at(hx_ + side * w * .82, z, h + .032) for z in zz], .055, .010, N, ['#46484c'], seed + 2, 3, grain=0))
    if not far_(): x = u0 + (w - .12 if side > 0 else .12); q = at(x, (z0 + z1) / 2 - .05, h + .045); L += [ring(q, .055, .008, '#55585c', N), stud(at(x, (z0 + z1) / 2, h + .03), N, .02, .02, '#55585c')] + [stud(at(hx_ + side * w * k, z, h + .038), N, .012, .010, '#6a6c70') for z in zz for k in (.12, .4, .68)]
    return join(L)
def shopfront(at, o, seed, wood='tar', paint='#9c3d2c', open_=True):
    """a wide opening with a board let down to sell over and another held up on props to keep the sun off"""
    N = nrm(at); c = TIMB[wood]; u0, u1, z0, z1 = o.u - o.r, o.u + o.r, o.z0, o.z1; L = [bars([at(u0 - .06, z0 - .1, -.05), at(u1 + .06, z0 - .1, -.05)], [at(u0 - .06, z1 + .1, -.05), at(u1 + .06, z1 + .1, -.05)], .14, .28, N, c, seed, 3), bar(at(u0 - .16, z1 + .07, -.04), at(u1 + .16, z1 + .07, -.04), .16, .30, N, c, seed + 1, 4), bar(at(u0 - .10, z0 - .05, -.04), at(u1 + .10, z0 - .05, -.04), .10, .30, N, c, seed + 6, 4)]; M = 3; dn = V(0, 0, 1)
    L.append(bars([at(u0, z0 + .005, .16 + i * .19) for i in range(M)], [at(u1, z0 + .005, .16 + i * .19) for i in range(M)], .185, .045, dn, OAKG, seed + 2, 5)); L.append(bars([at(u, z0 - .55, .02) for u in (u0 + .15, u1 - .15)], [at(u, z0 - .03, .50) for u in (u0 + .15, u1 - .15)], .06, .07, dn, c, seed + 3, 2))
    k = .62; up = lambda x: (z1 + .10 + .02 - x * .30, .05 + x * .95); n = 4; A, B = [], []
    for i in range(n): z, h = up((i + .5) * .26); A.append(at(u0 - .08, z, h)); B.append(at(u1 + .08, z, h))
    L.append(bars(A, B, .262, .035, N * .30 + V(0, 0, .95), [paint] if paint else OAKG, seed + 4, 5, tone=(.9, 1.08))); z, h = up(.95); L.append(bars([at(u, z0 + .02, .50) for u in (u0 + .06, u1 - .06)], [at(u, z - .02, h) for u in (u0 + .06, u1 - .06)], .05, .05, N, OAKG, seed + 5, 3, grain=1))
    if not open_: L += [dark(at, u0, u1, z0, z1, -.02, '#4a3d30')] if far_() else niche(at, u0, u1, z0, z1, seed + 7)
    return join(L)
def niche(at, u0, u1, z0, z1, seed, deep=.95):
    """the shop behind the opening of a house one cannot enter: boarded round, shelves at its back, wares on them"""
    R = rs(seed); N = nrm(at); T = unit(at(1., 0., 0.) - at(0., 0., 0.)); a, b, lo, hi = u0 - .12, u1 + .12, z0 - .12, z1 + .16; n = int((b - a) / .24); X = a + (np.arange(n) + .5) * (b - a) / n; k = int(deep / .24); H = -(np.arange(k) + .5) * deep / k - .02; q = dict(rings=2, grain=1, tone=(.62, .80))
    L = [bars([at(x, lo, -deep) for x in X], [at(x, hi, -deep) for x in X], (b - a) / n, .03, N, OAKG, seed, **q), bars([at(x, lo, h) for x in (a, b) for h in H], [at(x, hi, h) for x in (a, b) for h in H], deep / k, .03, T, OAKG, seed + 1, **q), bars([at(a, z, h) for z in (lo, hi) for h in H], [at(b, z, h) for z in (lo, hi) for h in H], deep / k, .03, Z_, OAKG, seed + 2, **q)]; Z = (z0 + .52, z0 + .96); L.append(bars([at(a, z, -deep + h) for z in Z for h in (.12, .30)], [at(b, z, -deep + h) for z in Z for h in (.12, .30)], .175, .035, Z_, OAKG, seed + 3, 3, grain=1, tone=(.8, 1.0)))
    for z in (z0 - .10,) + Z:
        u = a + .22
        while u < b - .2:
            w = R.uniform(.07, .12)
            if R.rand() < .3: cs = ('#a8452f', '#4b7296', '#d2a944', '#6c8350', '#e6dcc2'); L += [log(at(u - .04, z + .08 + j * .11, -deep + .34), at(u + .30, z + .08 + j * .11, -deep + .34), .055, .055, cs[R.randint(5)], seed + j, 8, 1, end='#e6dcc2') for j in range(2)]; u += .46; continue
            h = w * R.uniform(1.6, 2.5); s = lathe([(w * .5, 0), (w * .95, h * .3), (w, h * .5), (w * .7, h * .82), (w * .56, h * .9), (w * .7, h), (w * .5, h * .96), (.001, h * .86)], 10, hx(('#a86c47', '#8d7a62', '#bb8a5c', '#6e6257', '#caa36e')[R.randint(5)]) * .9); s.p = s.p + at(u, z + .02, -deep + .22); L.append(s); u += w * 2 + R.uniform(.05, .22)
    return L
def roundleaf(at, o, seed, paint=None, h=-.24):          # a door under an arch, shut
    s = doorleaf(at, o.u - o.r, o.r * 2, o.z0, o.top, seed, paint, 1, h); c = at(o.u, 0., 0.); du = (s.p - c) @ unit(at(o.u + 1., 0., 0.) - c); s.p[:, 2] = np.minimum(s.p[:, 2], o.zs + np.sqrt(np.maximum(0, o.r ** 2 - du ** 2))); return s
# --- roofs
def slope_at(half, y0, y1, eave, rise, over, s):
    """a slope of a roof with its ridge along y: t across from 0 to 1, b up it from the eave's edge, h out"""
    S = math.hypot(half, rise); C, K = half / S, rise / S; b0 = -over
    def at(t, b, h): t = np.asarray(t, float); b = np.asarray(b, float) + b0; h = np.asarray(h, float); yy = lerp(y0, y1, t) if s > 0 else lerp(y1, y0, t); return np.stack(np.broadcast_arrays(s * (half - b * C + h * K), yy, eave + b * K + h * C), -1)
    return at, S + over
def roof(half, y0, y1, eave, rise, seed, kind='shake', over=.45, wood='tar', inside=False, moss=None, horns=True, barge=True, pal=None, cut=None, heads=None, size=.85):
    """two slopes, their under side, rafters, ridge and the boards that close the gables"""
    L = []; W = y1 - y0; S = math.hypot(half, rise); C, K = half / S, rise / S; th = dict(shake=.06, tile=.06, thatch=.30, turf=.20, board=.05)[kind]
    for s in (1, -1):
        at, ln = slope_at(half, y0, y1, eave, rise, over, s); wd = lambda b: W
        if kind == 'shake': L.append(shakes(at, 0, ln, wd, seed + s, pal or SHAKE, moss=.45 if moss is None else moss))
        elif kind == 'tile': L.append(tiles(at, 0, ln - .04, wd, seed + s, pal or TILE, moss=.22 if moss is None else moss))
        elif kind == 'thatch': L.append(thatch(at, 0, ln + .10, wd, seed + s, moss=.35 if moss is None else moss, tuft=.55)); L += [gable_edge(at, t, ln, .30, seed) for t in (0, 1)]
        elif kind == 'turf': L += turf(at, ln, W, seed + s)
        else: n = max(1, int(W / .30)); T = (np.arange(n) + .5) / n; L.append(bars([at(t, 0, .035 + .022 * (i % 2)) for i, t in enumerate(T)], [at(t, ln, .035 + .022 * (i % 2)) for i, t in enumerate(T)], W / n * 1.12, .035, at(.5, 1, 1.) - at(.5, 1, 0.), TIMB['grey'], seed + s, 5, grain=4))
        u = net(lambda a, b, h: at(a / W, b, h - .045), 0, W, 0.02, ln, .9 if inside else 1.6, c='#54463a'); L.append(both_ways(u)); m = int(W / .95) + 1; T = np.linspace(.03, .97, m); out = at(np.array([.5]), np.array([1.]), np.array([1.]))[0] - at(np.array([.5]), np.array([1.]), np.array([0.]))[0]
        if inside and not far_(): L.append(bars([at(t, .06, -.11) for t in T], [at(t, ln - .06, -.11) for t in T], .11, .15, out, TIMB[wood], seed + 3 + s, 3, grain=1)); q = np.arange(.5, ln, .8); L.append(bars([at(0.01, b, -.045) for b in q], [at(.99, b, -.045) for b in q], .07, .035, out, OAKG, seed + 5 + s, 3, grain=0))
        elif not far_(): L.append(bars([at(t, .06, -.10) for t in T], [at(t, over + .5, -.10) for t in T], .11, .14, out, TIMB[wood], seed + 3 + s, 1, grain=0))
        if barge:
            for t, sg in ((0, -1 if s > 0 else 1), (1, 1 if s > 0 else -1)): e = .30 if horns else .02; o = V(0, sg, 0); p0, p1 = at(t, -.06, th * .35 - .06) + o * .03, at(t, ln + e, th * .35 - .06) + o * .03; L.append(bar(p0, p1, .24 + th * .5, .045, o, TIMB[wood], seed + 7 + sg, 5, grain=3))
    if cut and not far_():          # a band winding along the gable's boards toward the street
        for s in (1, -1): at, ln = slope_at(half, y0, y1, eave, rise, over, s); b = np.linspace(.1, ln - .15, int(ln * 9)); q = 0 if s > 0 else 1; P = [at(b * 0 + q, b, b * 0 + th * .35 - .06 + sg * .055 * np.sin(b * 7)) + V(0, -.058, 0) for sg in (1, -1)]; L += [ribbon(p, .026, np.full(len(b), .006), k, (0, -1, 0)) for p, k in zip(P, cut)]
    if heads:
        for s in (1, -1): L.append(head(V(s * .02, y0 - .06, eave + rise + th - .02), s, size, heads, TIMB[wood][0], seed, C, K))
    zr = eave + rise + th / max(C, .3)
    if kind in ('shake', 'board'): L += [bar((s * .10, y0 - .03, zr + .0), (s * .10, y1 + .03, zr), .24, .035, (s * K, 0, C), TIMB[wood], seed + 9 + s, 6) for s in (1, -1)]
    elif kind == 'tile': L.append(ridgetiles(y0 - .02, y1 + .02, zr + .02, seed, pal or TILE))
    elif kind == 'thatch': L += thatchridge(y0, y1, eave + rise + .30 / C, S, C, K, seed, wood)
    elif kind == 'turf': L += [log((0, y0, zr + .02), (0, y1, zr + .02), .09, .09, '#6b5a45', seed, 7, 3)]
    return [q for q in L if q is not None]
DRAGON = [(-.02, -.30), (.17, -.30), (.17, .10), (.12, .28), (.13, .42), (.20, .50), (.32, .50), (.46, .45), (.60, .44), (.67, .49), (.60, .53), (.46, .56), (.38, .60), (.50, .63), (.66, .61), (.78, .66), (.80, .75), (.72, .78), (.62, .76), (.54, .82), (.44, .88), (.36, .98), (.33, 1.14), (.25, 1.02), (.12, .98), (.02, .86), (-.05, .66), (-.06, .40), (-.03, .10)]
HORSE = [(-.02, -.30), (.17, -.30), (.17, .12), (.16, .34), (.22, .46), (.36, .42), (.52, .32), (.62, .33), (.66, .42), (.58, .54), (.46, .66), (.38, .80), (.34, .98), (.27, .86), (.16, .86), (.05, .74), (-.04, .52), (-.06, .24)]
CURL = [(-.02, -.30), (.15, -.30), (.15, .20), (.18, .48), (.28, .62), (.42, .64), (.50, .54), (.46, .43), (.36, .42), (.34, .50), (.40, .52), (.36, .57), (.27, .52), (.26, .40), (.36, .32), (.52, .34), (.62, .48), (.60, .68), (.46, .80), (.26, .78), (.08, .64), (-.03, .38), (-.05, .10)]
def head(p, s, size, kind, c, seed, C, K):
    """what the gable's boards end in: a beast's head sawn out of the plank, looking out to its side (s)"""
    P2 = np.array(dict(dragon=DRAGON, horse=HORSE, curl=CURL)[kind]); a = -(math.pi / 2 - math.atan2(K, C)) * .62; n = len(P2); x, z = P2.T * size; X, Z = (x * math.cos(a) - z * math.sin(a), x * math.sin(a) + z * math.cos(a)); t = .055; F = [(int(i), int(j), int(k)) for i, j, k in tessellate_polygon([[Vector((u, v, 0)) for u, v in zip(X, Z)]])]; L = []
    f = np.stack([p[0] + s * X, np.full(n, p[1] - t / 2), p[2] + Z], 1); b = f + V(0, t, 0)
    for q, N in ((f, V(0, -1, 0)), (b, V(0, 1, 0))): k = Skin(q, F); k.n = np.tile(N, (n, 1)); m = np.cross(k.p[k.f[:, 1]] - k.p[k.f[:, 0]], k.p[k.f[:, 2]] - k.p[k.f[:, 0]]) @ N < 0; k.f = np.where(m[:, None], k.f[:, ::-1], k.f); k.c = np.clip(np.tile(hx(c), (n, 1)) * (1.0 + .18 * (P2[:, 1] - .3))[:, None], 0, 1); L.append(k)
    i = np.arange(n); j = (i + 1) % n; e = Skin(np.concatenate([f, b]), np.concatenate([np.stack([i, j, j + n], 1), np.stack([i, j + n, i + n], 1)])); L.append(both_ways(paintd(e, c, c, n)))
    if not far_():
        at = lambda u, v: V(p[0] + s * (u * math.cos(a) - v * math.sin(a)) * size, p[1] - t / 2 - .006, p[2] + (u * math.sin(a) + v * math.cos(a)) * size); Q = [at(*q) for q in ((.06, -.1), (.05, .2), (.03, .45), (.10, .68), (.22, .80), (.32, .84))]; L.append(ribbon(Q, .030 * size, np.full(6, .006), '#b99a5e', (0, -1, 0)))
        if kind == 'dragon': L += [stud(at(.36, .76), (0, -1, 0), .035 * size, .015, '#c9b27a'), ribbon([at(*q) for q in ((.40, .585), (.52, .585), (.66, .575))], .030 * size, np.full(3, .006), '#8e3b2a', (0, -1, 0))]
        if kind == 'horse': L.append(stud(at(.28, .68), (0, -1, 0), .030 * size, .015, '#c9b27a'))
    return join(L)
def gable_edge(at, t, ln, th, seed):          # the cut end of the reed at a gable
    n = 12 if not far_() else 2; e = t; b = np.concatenate([[0, .07, .15, .22], np.linspace(.30, ln + .28, n + 1)]) if not far_() else np.concatenate([[0, .15], np.linspace(.30, ln + .28, n + 1)]); n = len(b) - 1; P = np.concatenate([at(b * 0 + e, b, b * 0 - .03), at(b * 0 + e, b, th - .10 * ss(.30, 0, b))]); m = n + 1; i = np.arange(n); f = np.concatenate([np.stack([i, i + 1, i + 1 + m], 1), np.stack([i, i + 1 + m, i + m], 1)]); s = Skin(P, f); return both_ways(paintd(s, '#8a7448', '#a68e5a', m))
def paintd(s, a, b, m): s.normals(); s.c = np.concatenate([np.tile(hx(a), (m, 1)), np.tile(hx(b), (m, 1))]); return s
def ridgetiles(y0, y1, z, seed, pal):
    n = max(1, int((y1 - y0) / .36)); L = []; R = rs(seed); t = np.linspace(-1.25, 1.25, 6 if not far_() else 4)
    if far_(): n = max(1, n // 4)
    e = np.linspace(y0, y1, n + 1)
    for i in range(n): k = len(t); r0, r1 = .165, .145; P = np.concatenate([np.stack([np.sin(t) * r, t * 0 + y, z - .13 + np.cos(t) * r], 1) for y, r in ((e[i] - .02, r0), (e[i + 1], r1))]); j = np.arange(k - 1); s = Skin(P, np.concatenate([np.stack([j, j + 1, j + 1 + k], 1), np.stack([j, j + 1 + k, j + k], 1)])); s.normals(); s.c = np.tile(hx(pal[R.randint(len(pal))]) * R.uniform(.82, 1.05), (2 * k, 1)); s.c[:k] *= .8; L.append(s); L[-1] = s if (s.n[2] @ V(0, 0, 1)) > 0 else flipped(s)
    return join(L)
def flipped(s): s.f = s.f[:, ::-1]; s.n = -s.n; return s
def thatchridge(y0, y1, z, S, C, K, seed, wood):
    """the reed's cap along the ridge, held by crossed sticks"""
    n = max(2, int((y1 - y0) / (.16 if not far_() else 1.5))); y = np.linspace(y0 - .04, y1 + .04, n + 1); q = np.array([-.62, -.30, 0, .30, .62]); P = np.stack([np.stack([np.full(n + 1, np.sign(k) * abs(k) * C), y, z + .07 - abs(k) * K - .03 * (abs(k) > .5) + .02 * noise(y * 3 + seed, y * 0 + k)], 1) for k in q], 1); m = 5; i, j = np.meshgrid(np.arange(n), np.arange(4), indexing='ij'); a = (i * m + j).ravel(); s = Skin(P.reshape(-1, 3), np.concatenate([np.stack([a, a + 1, a + m + 1], 1), np.stack([a, a + m + 1, a + m], 1)])); s.normals(); s = s if s.n[2, 2] > 0 else flipped(s); s.c = hx('#a08a56') * (.78 + .4 * noise(s.p[:, 1] * 9, s.p[:, 0] * 2, seed))[:, None]; L = [s]
    k = np.arange(y0 + .35, y1 - .2, .75); A, B = [], []
    for v in k:
        for sg in (1, -1): A.append((sg * .58 * C, v, z + .12 - .58 * K)); B.append((-sg * .14, v + .10 * sg, z + .12 + .16))
    L.append(bars(A, B, .055, .055, (0, 1, 0), TIMB[wood], seed, 2, grain=0)); return L
def turf(at, ln, W, seed):
    """sods on birch bark: a thick soft edge, grass and last year's straw over it. Patches and streaks of straw lie in the sod's own colour and the far shape is cut fine enough to keep them: before (2026-12-29) both were one flat green, the far one brightest."""
    nu, nb = (int(W / .22), int(ln / .22)) if not far_() else (max(4, int(W / .5)), max(3, int(ln / .55))); t, b = np.meshgrid(np.linspace(0, 1, nu + 1), np.linspace(-.02, ln + .06, nb + 1), indexing='ij'); u = t * W; g, q, v = noise(u * .9 + seed, b * .9), noise(u * 3 + seed, b * 3) if not far_() else u * 0 + .5, noise(u * 2.3 + seed + 5, b * .75)          # v: streaks down the slope
    h = .18 + .05 * (q - .5) + .06 * (g - .5); P = at(t, b, h); c = lerp(hx(SOD[0])[None, None] * (.9 + .2 * q)[..., None], hx(SOD[1]), ss(.35, .7, g)[..., None]); c = lerp(c, hx(SOD[2]), (ss(.38, .72, v * .75 + q * .25) * .8)[..., None]); c = lerp(c, hx(SOD[3]), (ss(.58, .8, v * .6 + g * .4) * .7)[..., None])
    i, k = np.meshgrid(np.arange(nu), np.arange(nb), indexing='ij'); a = (i * (nb + 1) + k).ravel(); s = Skin(P.reshape(-1, 3), np.concatenate([np.stack([a, a + nb + 1, a + nb + 2], 1), np.stack([a, a + nb + 2, a + 1], 1)])); s.normals(); s.c = np.clip(c.reshape(-1, 3), 0, 1); L = [s]
    for bb, tt in ((np.zeros(nu + 1) - .02, np.linspace(0, 1, nu + 1)),): Q = np.concatenate([at(tt, bb, bb * 0 - .02), at(tt, bb, bb * 0 + .18)]); m = nu + 1; i = np.arange(nu); z = Skin(Q, np.concatenate([np.stack([i, i + 1, i + 1 + m], 1), np.stack([i, i + 1 + m, i + m], 1)])); z.normals(); z.c = np.concatenate([np.tile(hx('#5a452f'), (m, 1)), np.tile(hx(SOD[1]), (m, 1))]); L.append(z)
    for e in (0, 1): b1 = np.linspace(0, ln, 8); Q = np.concatenate([at(b1 * 0 + e, b1, b1 * 0 - .03), at(b1 * 0 + e, b1, b1 * 0 + .18)]); i = np.arange(7); z = Skin(Q, np.concatenate([np.stack([i, i + 1, i + 9], 1), np.stack([i, i + 9, i + 8], 1)])); L.append(both_ways(paintd(z, '#5a452f', SOD[1], 8)))
    if not far_():          # the grass stands out of the sod, green where it is green and straw where that lies
        R = rs(seed); n = int(W * ln * 58); tt, bb = R.uniform(0, 1, n), R.uniform(0, ln, n); w = noise(tt * W * 2.3 + seed + 5, bb * .75) + R.normal(0, .12, n) > .52; o = at(tt, bb, tt * 0 + 1) - at(tt, bb, tt * 0)
        for k, cs in ((w, SOD[2:] + ['#c4b374']), (~w, SOD[:2] + ['#8f8f52'])):
            m = int(k.sum()); f = straws(at(tt[k], bb[k], bb[k] * 0 + .185), o[k] + V(0, 0, .35) + R.normal(0, .42, (m, 3)), R.normal(0, 1, (m, 3)), R.uniform(.09, .24, m), .019, seed + int(k[0]), cs, (.9, 1.16)); f.n = np.tile(unit(o.mean(0)), (len(f.p), 1)); L.append(f)          # lit as the roof they stand on, or half of them are dark slivers
    return L
def louver(y, z, seed, wood='tar'):
    """a little roof over the hole the smoke goes out by"""
    L = [bars([(sx * .26, y + sy * .42, z - .25) for sx in (1, -1) for sy in (1, -1)], [(sx * .26, y + sy * .42, z + .34) for sx in (1, -1) for sy in (1, -1)], .07, .07, (0, 1, 0), TIMB[wood], seed, 1, grain=0)]; return L + [bars([(s * .52 - s * k * .17, y - .66, z + .30 + k * .11) for k in range(3)], [(s * .52 - s * k * .17, y + .66, z + .30 + k * .11) for k in range(3)], .19, .03, (s * .5, 0, .85), OAKG, seed + s, 3) for s in (1, -1)]
def chimney(x, y, w, d, z0, z1, seed):
    L = [mason(f, a0, a1, z0, z1, seed + i, big=.95, warp=0, tone=(.88, 1.05), step=1.2, pal=LIME, nick=0) for i, (f, a0, a1) in enumerate(((PL_(y - d / 2), x - w / 2, x + w / 2), (PL_(y + d / 2, -1), -x - w / 2, -x + w / 2), (SD_(x + w / 2), y - d / 2, y + d / 2), (SD_(x - w / 2, -1), -y - d / 2, -y + d / 2)))]
    W = lambda u, z, h: np.stack(np.broadcast_arrays(np.asarray(u, float) + x, y - np.asarray(h, float), np.asarray(z, float)), -1); return L + [cope(W, -w / 2 - .06, w / 2 + .06, -d / 2 - .02, d / 2 + .02, z1 - .02, seed + 7, .10, .05, 1), dark(UP_(z1 + .09), x - w * .3, x + w * .3, y - d * .3, y + d * .3, .012)]
def plinth(x0, x1, y0, y1, z, seed, deep=-1.6, ops=(), out_=.10):
    """the row of field stones a house stands on, going down as far as a slope may fall away"""
    q = dict(pal=FIELD, big=1.35, warp=.02, cut=.34, nick=0, farstep=2.5, step=1.2, weather=worn(-.1, None, .5, 0, seed), sink=-.8); o = out_; dr = [Hole(p.u, p.r * 2 + .1, -.02, z + .5, arch=False) for p in ops if p.k == 'door' and False]; return [mason(PL_(y0 - o), x0 - o, x1 + o, deep, z, seed, dr, **q), mason(PL_(y1 + o, -1), -x1 - o, -x0 + o, deep, z, seed + 1, **q), mason(SD_(x1 + o), y0 - o, y1 + o, deep, z, seed + 2, **q), mason(SD_(x0 - o, -1), -y1 - o, -y0 + o, deep, z, seed + 3, **q), *[cope(lambda u, zz, h, s=s: np.stack(np.broadcast_arrays(np.asarray(u, float), (y0 if s else y1) - (1 if s else -1) * np.asarray(h, float), np.asarray(zz, float)), -1), x0 - o, x1 + o, -.12, o, z - .05, seed + 5, .05, 0, 6) for s in (1, 0)]]
def floorboards(x0, x1, y0, y1, z, seed, along='x', pal=OAKG, w=.26, th=.05, hatch=None):
    if far_(): return None
    n = int(round(((y1 - y0) if along == 'x' else (x1 - x0)) / w)); e = (np.arange(n) + .5) / n; A, B = [], []
    for k in e:
        if along == 'x': y = lerp(y0, y1, k); S = [(x0, x1)] if not hatch or not hatch[2] < y < hatch[3] else [(x0, hatch[0]), (hatch[1], x1)]; A += [(a, y, z - th / 2) for a, b in S if b - a > .05]; B += [(b, y, z - th / 2) for a, b in S if b - a > .05]
        else: x = lerp(x0, x1, k); A.append((x, y0, z - th / 2)); B.append((x, y1, z - th / 2))
    return bars(A, B, ((y1 - y0) if along == 'x' else (x1 - x0)) / n - .006, th, (0, 0, 1), pal, seed, 4, grain=2)
def joists(x0, x1, y0, y1, z, seed, wood='tar', gap=.75, h=.18, along='x'):
    if far_(): return None
    n = max(1, int(round(((y1 - y0) if along == 'x' else (x1 - x0)) / gap))); e = np.linspace(.04, .96, n + 1); return bars([(x0, lerp(y0, y1, k), z) if along == 'x' else (lerp(x0, x1, k), y0, z) for k in e], [(x1, lerp(y0, y1, k), z) if along == 'x' else (lerp(x0, x1, k), y1, z) for k in e], .15, h, (0, 0, 1), TIMB[wood], seed, 3, grain=1)
def clayfloor(x0, x1, y0, y1, z, seed): 
    if far_(): return None
    s = net(UP_(z), x0, x1, y0, y1, .4); s.c = hx('#8f7a5c') * (.84 + .3 * noise(s.p[:, 0] * 1.4 + seed, s.p[:, 1] * 1.4))[:, None]; return s
def arcade(at, u0, u1, z0, z1, n, seed, wood='brown', back=.95, trim='#b99a5e', door=True):
    """the open gallery of a loft house: a boarded breast, posts, round arches sawn out of planks, the room's own wall in the shade behind"""
    N = nrm(at); c = TIMB[wood]; w = (u1 - u0) / n; zr = z0 + .98; r_ = (w - .20) / 2; zs = z1 - .16 - r_ * .82; L = []; H = [Hole(u0 + (i + .5) * w, w - .20, zr, zs) for i in range(n)]
    for o in H: o.top = zs + r_
    q = at_ = lambda a, b, h: at(a, np.minimum(b, z1), h); s = panel(at, u0, u1, zr, z1, H, flat_top(z1), .01, step=.16 if not far_() else .5, seed=seed, foul=0, bump=0, inner=.05); m = np.mean([hx(k) for k in c], 0); s.c = np.clip(m * (.84 + .30 * noise(s.p[:, 0] * 6 + seed, s.p[:, 1] * 6, s.p[:, 2] * .7))[:, None], 0, 1); L.append(s)
    A = np.linspace(u0, u1, max(4, int((u1 - u0) / .19)) + 1); L.append(bars([at((a + b) / 2, z0, -.03) for a, b in zip(A[:-1], A[1:])], [at((a + b) / 2, zr, -.03) for a, b in zip(A[:-1], A[1:])], A[1] - A[0] - .008, .04, N, c, seed, 3, grain=3)); L.append(bars([at(u0, z, h) for z, h in ((zr + .02, .02), (z0 + .08, .03), (z1 - .06, .03))], [at(u1, z, h) for z, h in ((zr + .02, .02), (z0 + .08, .03), (z1 - .06, .03))], .13, .16, N, TIMB['dark'], seed + 1, 6))
    X = [u0 + i * w for i in range(n + 1)]; X[0] += .06; X[-1] -= .06; L.append(bars([at(x, zr + .06, .0) for x in X], [at(x, z1 - .10, .0) for x in X], .13, .15, N, TIMB['dark'], seed + 2, 4)); L.append(bars([at(x - .13, zs - .02, .02) for x in X], [at(x + .13, zs - .02, .02) for x in X], .08, .20, N, TIMB['dark'], seed + 3, 1, grain=0))
    if not far_():
        for o in H: t = np.linspace(0, math.pi, 15); L.append(ribbon(at(o.u + np.cos(t) * (r_ + .045), zs + np.sin(t) * (r_ + .045), t * 0 + .028), .030, np.full(15, .008), trim, N))
        for a, b in zip(A[1:-1:2], A[2::2]): u = (a + b) / 2 - .095; L.append(dark(at, u - .022, u + .022, z0 + .42, z0 + .70, .006 + .005))
    D = Op('door', (u0 + u1) / 2, .95, z0, z0 + 2.0); B = lambda a, b, h: at(a, b, h - back); L.append(planks(B, u0, u1, z0, flat_top(z1), [D] if door else [], seed + 5, 'dark')); L.append(quad4(at, u0, u1, z0 + .01, -back, 1, '#7d6c56')); L.append(quad4(at, u0, u1, z1 - .02, -back, -1, '#4a3d31'))
    if door: L += [doorframe(B, D, seed + 6, 'dark'), doorleaf(B, D.u - D.r, D.r * 2, D.z0, D.z1, seed + 7, PAINT['red'])]
    return join([k for k in L if k is not None])
def quad4(at, u0, u1, z, back, up, c): p = at(np.array([u0, u1, u1, u0]), np.full(4, z), np.array([0, 0, back, back], float)); s = Skin(p, [(0, 1, 2), (0, 2, 3)] if up > 0 else [(0, 2, 1), (0, 3, 2)]); s.n = np.tile(Z_ * up, (4, 1)); s.c = np.tile(hx(c), (4, 1)); return s
def rakes(half, ys, z1, seed, wood='brown', out_=.75):
    """posts that lean against the long walls from without and take the roof's thrust, as at Hedeby and Trelleborg"""
    return bars([(s * (half + out_), y, -.5) for y in ys for s in (1, -1)], [(s * (half + .02), y, z1 - .25) for y in ys for s in (1, -1)], .15, .15, (0, 1, 0), TIMB[wood], seed, 3, ch=.04, grain=2)
def freeleaf(w, h, seed, paint=None, round_=False):
    """a door's leaf by itself, hung at 0,0, reaching to x = w, its outer side toward the street"""
    at = PL_(0.); s = doorleaf(at, 0, w, 0.02, h, seed, paint, 1, h=-.03)
    if round_: r_ = w / 2; zs = h - r_; s.p[:, 2] = np.minimum(s.p[:, 2], zs + np.sqrt(np.maximum(0, r_ ** 2 - (s.p[:, 0] - r_) ** 2)))
    return [s]
def bayposts(u0, u1, bays): return np.linspace(u0 + .11, u1 - .11, bays + 1)
def openwall(at, u0, u1, z0, z1, bays, counter, seed, wood='dark', paint=None, top=None, flap=True, prop=1.15):
    """a front that stands open by day: posts and a beam, its boards let down to work and sell over (counter: which bays), others held out above to keep the sun off"""
    N = nrm(at); c = TIMB[wood]; X = bayposts(u0, u1, bays); L = [bars([at(x, z0 - .1, -.09) for x in X], [at(x, z1 - .05, -.09) for x in X], .20, .20, N, c, seed, 4, ch=.03), bar(at(u0, z1 - .10, -.08), at(u1, z1 - .10, -.08), .26, .24, N, c, seed + 1, 6)]
    L.append(bars([at(x, z1 - .75, -.09) for x in X[:-1]] + [at(x, z1 - .75, -.09) for x in X[1:]], [at(x + .5, z1 - .2, -.09) for x in X[:-1]] + [at(x - .5, z1 - .2, -.09) for x in X[1:]], .12, .13, N, c, seed + 2, 2))
    for i in counter: a, b = X[i] + .1, X[i + 1] - .1; L += [planks(at, a, b, z0 - .06, flat_top(z0 + .84), [], seed + 10 + i, 'oak', h=-.06, w=.2), bars([at(a - .04, z0 + .89, h) for h in (-.24, -.02, .20)], [at(b + .04, z0 + .89, h) for h in (-.24, -.02, .20)], .21, .05, Z_, OAKG, seed + 20 + i, 4)]
    if flap:
        for i, (a, b) in enumerate(zip(X[:-1], X[1:])): e = (np.arange(5) + .5) / 5 * prop; L.append(bars([at(a + .05, z1 - .24 - h * .30, h + .04) for h in e], [at(b - .05, z1 - .24 - h * .30, h + .04) for h in e], prop / 5 - .006, .035, N * .29 + Z_ * .95, [paint] if paint and i % 2 == 0 else ['#c0ad86'] if paint else OAKG, seed + 30 + i, 5, tone=(.88, 1.08)))
        L.append(bars([at(x, z1 - 1.05, .0) for x in X], [at(x, z1 - .30 - prop * .28, prop * .92) for x in X], .06, .06, N, c, seed + 40, 2, grain=0))
    if top is not None: L.append(planks(at, u0, u1, z1, top, [], seed + 50, wood, batten=True))
    return join([q for q in L if q is not None])
# --- small things of a street
def plate(P2, th, c, o, seed=0, two=None, edge=None):
    """a thing sawn or cut out of a board: its outline in x, z, its thickness along y"""
    n = len(P2); F = [(int(i), int(j), int(k)) for i, j, k in tessellate_polygon([[Vector((float(u), float(v), 0)) for u, v in P2]])]; f = np.stack([P2[:, 0], np.full(n, -th / 2), P2[:, 1]], 1) + o; b = f + V(0, th, 0); L = []
    for q, N in ((f, V(0, -1, 0)), (b, V(0, 1, 0))): k = Skin(q, F); k.n = np.tile(N, (n, 1)); m = np.cross(k.p[k.f[:, 1]] - k.p[k.f[:, 0]], k.p[k.f[:, 2]] - k.p[k.f[:, 0]]) @ N < 0; k.f = np.where(m[:, None], k.f[:, ::-1], k.f); k.c = np.clip(np.tile(hx(c), (n, 1)) * (.9 + .2 * noise(q[:, 0] * 5 + seed, q[:, 2] * 5))[:, None], 0, 1); L.append(k)
    i = np.arange(n); j = (i + 1) % n; e = Skin(np.concatenate([f, b]), np.concatenate([np.stack([i, j, j + n], 1), np.stack([i, j + n, i + n], 1)])); L.append(both_ways(paintd(e, edge or c, edge or c, n))); return L
def lt_(p, c): s = lathe(p, 14 if not far_() else 7, hx(c)); s.c = np.clip(s.c * (.78 + .42 * noise(s.p[:, 0] * 7, s.p[:, 1] * 7, s.p[:, 2] * 5))[:, None], 0, 1); return s
def shift(L, d):
    for q in L: q.p = q.p + d
    return L
# --- a whole house
def quadz(x0, x1, y0, y1, z, c): s = Skin([V(x0, y0, z), V(x1, y0, z), V(x1, y1, z), V(x0, y1, z)], [(0, 2, 1), (0, 3, 2)]); s.n = np.tile(-Z_, (4, 1)); s.c = np.tile(hx(c), (4, 1)); return s
def flight_(x0, x1, y, z0, z1, wide, seed):
    n = max(3, int(round((z1 - z0) / .24))); d = np.sign(x1 - x0); e = np.arange(1, n) / n; X, Z = lerp(x0, x1, e), lerp(z0, z1, e); k = math.hypot(x1 - x0, z1 - z0); U = V(-(z1 - z0) * d / k, 0, abs(x1 - x0) / k); return [bars([(x0, y + s * wide / 2, z0) for s in (1, -1)], [(x1, y + s * wide / 2, z1) for s in (1, -1)], .06, .22, U, OAKG, seed, 4), bars(np.stack([X, X * 0 + y - wide / 2 + .02, Z], 1), np.stack([X, X * 0 + y + wide / 2 - .02, Z], 1), .24, .045, (0, 0, 1), OAKG, seed + 2, 2, grain=2)]
W_ = lambda u, z, w=.62, h=.80, **o: Op('win', u, w, z, z + h, **o)
D_ = lambda u, w=1.10, h=2.05, z=.22, **o: Op('door', u, w, z, z + h, **o)
GOLD = ('#b99a5e', '#8e3b2a'); PALE = ('#c4ab74', '#c4ab74')
def hoist(y, z, seed, wood='dark'):
    return lambda L: [bar((0, y + .8, z), (0, y - .95, z), .16, .20, (0, 0, 1), TIMB[wood], seed, 3), bar((0, y - .1, z - .75), (0, y - .7, z - .08), .11, .12, (0, 1, 0), TIMB[wood], seed + 1, 2)] + ([cord([V(0, y - .82, z - .08), V(.01, y - .82, z - 1.2), V(0, y - .82, z - 2.2)], .018), tube([V(0, y - .82, z - 2.2), V(.0, y - .82, z - 2.32), V(.05, y - .82, z - 2.40), V(.09, y - .82, z - 2.33)], [.014, .016, .014, .008], 6, 4, hx(IR)), lathe([(.02, 0), (.10, .0), (.10, .05), (.02, .05)], 10, hx('#6a5a48'))] if not far_() else [])
SIDES = ('front', 'back', 'right', 'left')
def house(name, kind, half, y0, y1, st, cover, rise, seed, enter=True, hearth=None, walls_in=(), over=.45, eaves=.40, turn=False, extra=None, wood='tar', deep=-1.6, vent=True, horns=True, chim=None, floor='board', base=.22, stair=None, moss=None, pal=None, sag=.10, back_over=.22, carve=None, heads=None, size=.85, rake=0, bow=0.0, things=(), lamps=(), beds=(), seats=(), fill=None):
    """st: its storeys from the ground up, each a dict: z0, z1, jut (how far it stands out over the street), wall, wash, wood, rails, ops {side: [openings]}"""
    if not want(name): return
    row = Row(name); row['kind'] = kind; H = st[-1]['z1'] + rise; top_y0 = y0 - st[-1].get('jut', 0); R = rs(seed); IN = .16
    def faces(yf): return dict(front=(PL_(yf), -half, half), back=(PL_(y1, -1), -half, half), right=(SD_(half), yf, y1), left=(SD_(-half, -1), -y1, -yf))
    def build():
        L = []; far = far_()
        L += plinth(-half, half, y0, y1, base - .02, seed, deep)
        for i, s in enumerate(st):
            yf = y0 - s.get('jut', 0); z0, z1 = s['z0'], s['z1']; last = i == len(st) - 1; F = faces(yf); op = s.get('ops', {}); en = enter and i == 0; wd_ = s.get('wood', wood)
            for k in SIDES:
                at, u0, u1 = F[k]; ops = op.get(k, []); g = last and k in ('front', 'back'); top = tent(half, z1, rise, .0) if g else flat_top(z1); zt = z1 + rise if g else z1; w = s.get('wall_' + k, s['wall']); sd = seed + i * 40 + SIDES.index(k) * 9
                if w == 'daub':
                    L.append(panel(at, u0, u1, z0, zt, ops, top, 0, wash=s.get('wash_' + k, s.get('wash', 'cream')), seed=sd, inner=IN if en or (last and enter and len(st) == 1) else None, foul=1 if i == 0 else .35)); L.append(frame(at, u0, u1, z0, z1, ops, top, sd, wd_, rails=s.get('rails', ()), gable=(half, z1, rise) if g else None, step=s.get('step', 1.1), braces=s.get('braces', False)))
                    for q in range(s.get('bald', 1) if k != 'back' else 0): m = max(1, int(round((u1 - u0) / s.get('step', 1.1)))); u, z = u0 + (R.randint(m) + .5) * (u1 - u0) / m, z0 + R.uniform(.45, 1.5); L.append(bald(at, u, z, min(R.uniform(.17, .30), (u1 - u0) / m * .27), sd + q, s.get('wash', 'cream'))) if not any(abs(u - o.u) < o.r + .5 for o in ops) else None
                elif w == 'arcade': L.append(arcade(at, u0, u1, z0, z1, s.get('bays', 4), sd, s.get('plank', 'brown'))); L.append(planks(at, u0, u1, z1, top, [o for o in ops if o.z0 > z1], sd + 1, s.get('plank', 'brown'))) if g else None
                elif w == 'open': L.append(openwall(at, u0, u1, z0, z1, s.get('bays', 3), s.get('counter', ()), sd, wd_, PAINT[s.get('flap', 'bare')], top if g else None))
                elif w == 'plank': L.append(planks(at, u0, u1, z0, top, ops, sd, s.get('plank', 'grey'), batten=s.get('batten', False))); L.append(frame(at, u0, u1, z0, z1, ops, flat_top(z1), sd, wd_, posts=(u0 + .1, u1 - .1), rails=(), braces=False, gable=None))
                elif w in ('board', 'log'):
                    if w == 'log': wide = (lambda z: (-half * (1 - max(0, z - z1) / rise), half * (1 - max(0, z - z1) / rise))) if g else None; L.append(courses(at, u0 - (.22 if w == 'log' else 0), u1 + .22, z0, z1, ops, sd, wood=s.get('plank', 'brown'), kind='log', w=.25)); L.append(courses(at, u0, u1, z1, zt - .1, ops, sd + 1, wide, s.get('plank', 'brown'), 'log', .25)) if g else None
                    else: wide = (lambda z: (-half * min(1, 1 - (z - z1) / rise), half * min(1, 1 - (z - z1) / rise))) if g else None; q = panel(at, u0, u1, z0, zt, ops, top, -.03, wash='mud', seed=sd, inner=IN - .03 if en else None); L.append(q); L.append(courses(at, u0, u1, z0, zt - .08, ops, sd, wide, s.get('plank', 'brown'), 'board')); L.append(frame(at, u0, u1, z0, z1, ops, top, sd, wd_, posts=(u0 + .09, u1 - .09), braces=False, foot_=True))
                elif w == 'stone':
                    q = dict(pal=s.get('pal', LIME), weather=worn(0, zt, .4, .4, sd), farstep=2.5, step=.7, big=s.get('big', 1.4)); L.append(mason(at, u0, u1, z0 - .3, zt, sd, ops, keep=(lambda a, b: b < top(a) - .12) if g else None, back=not g, **q))
                    if g: L.append(panel(at, u0, u1, z0 - .3, zt, ops, top, 0, wash='mud', seed=sd, step=.8, foul=0))
                    if en: L.append(mason(lambda a, b, h, at=at: at(-np.asarray(a, float), b, -.42 - np.asarray(h, float)), -u1 + .42, -u0 - .42, z0, z1, sd + 4, [o.flip() if isinstance(o, Op) else Hole(-o.u, o.r * 2, o.z0, o.zs) for o in ops], big=1.9, warp=0, nick=0, step=.9)) if not far else None
                for j, o in enumerate(ops):
                    if not isinstance(o, Op): L += [arch(at, o, sd + j, .26, out_=(.06, .09)), tunnel(at, o, 0, .45 if en else .30, sd + j, big=1.2, plain=True, nick=0) if not far else dark(at, o.u - o.r, o.u + o.r, o.z0, o.top - .06, .012, '#2b2521' if en else '#6f5a42')] + ([roundleaf(at, o, sd + j)] if not en and not far else []); continue
                    if w == 'arcade' and o.z0 < z1: continue
                    if w == 'stone' and en and not far and o.k != 'shop': L.append(tunnel(at, o, .12, .46, sd + 60 + j, big=1.3, plain=True, nick=0)); L.append(bar(at(o.u - o.r - .02, o.z0 - .025, -.27), at(o.u + o.r + .02, o.z0 - .025, -.27), .42, .07, Z_, FLAG, sd + 70 + j, 1, grain=0))          # through the thick of the wall
                    if o.k == 'win': L.append(window_(at, o, sd + j, wd_, PAINT[o.o.get('paint')] if o.o.get('paint') else None, en and o.o.get('open', True)))
                    if o.k == 'shop': L.append(shopfront(at, o, sd + j, wd_, PAINT[o.o.get('paint', 'red')], en))
                    if o.k == 'door':
                        L.append(doorframe(at, o, sd + j, wd_, o.o.get('carved', False)))
                        if not en: L.append(doorleaf(at, o.u - o.r, o.r * 2, o.z0, o.z1, sd + j, PAINT[o.o.get('paint')] if o.o.get('paint') else None, 1 if j % 2 else -1))
                        if not far and i == 0: q = at(o.u, .0, .33); a, b = (1.25, .46) if k in ('front', 'back') else (.46, 1.25); L.append(block(lambda u, z, h, q=q: np.stack(np.broadcast_arrays(q[0] + np.asarray(u, float), q[1] - np.asarray(h, float), np.asarray(z, float)), -1), -a / 2, a / 2, -b / 2, b / 2, -.3, .13, sd + 3, 'fblrt', pal=FIELD, big=2.6, warp=0, nick=.3))
                        if o.o.get('hood') and not far:          # a small roof over the door
                            N = nrm(at); z = o.z1 + .34; A = [at(o.u - o.r - .30, z + .34 - b * .55 * .5, .02 + b * .5) for b in (.25, .75, 1.25)]; B = [at(o.u + o.r + .30, z + .34 - b * .55 * .5, .02 + b * .5) for b in (.25, .75, 1.25)]; L.append(bars(A, B, .56, .035, N * .5 + V(0, 0, 1), OAKG, sd + 5, 4)); L.append(bars([at(o.u + q * (o.r + .16), z - .42, .03) for q in (1, -1)], [at(o.u + q * (o.r + .16), z + .06, .62) for q in (1, -1)], .07, .08, N, TIMB[wd_], sd + 6, 2))
            if i:          # the plate the upper storey stands on, all round
                zz = (st[i - 1]['z1'] + z0) / 2; h = z0 - st[i - 1]['z1'] + .24; P = [(half - .06, y0, y1), (-half + .06, y0, y1)]; L.append(bars([(x, a, zz) for x, a, b in P], [(x, b, zz) for x, a, b in P], h, .27, (1, 0, 0), TIMB[wd_], seed + 74, 6)); L.append(bar((-half, y1 - .06, zz), (half, y1 - .06, zz), h, .27, (0, 1, 0), TIMB[wd_], seed + 75, 5)); L.append(bar((-half, y0 + .06, zz), (half, y0 + .06, zz), h, .27, (0, 1, 0), TIMB[wd_], seed + 76, 5))
            if s['wall'] == 'stone':          # dressed corner stones, long and short by turns
                n = int(round((z1 - base) / .33)); e = np.linspace(base - .02, z1 - .02, n + 1); A, B, up = [], [], []
                for sx, sy, cy in ((1, -1, yf), (-1, -1, yf), (1, 1, y1), (-1, 1, y1)):
                    for q in range(n): a, b = (.62, .32) if q % 2 else (.32, .62); z = (e[q] + e[q + 1]) / 2; A.append((sx * (half + .035), cy + sy * (.035 - b / 2), z)); B.append((sx * (half + .035 - a), cy + sy * (.035 - b / 2), z)); up.append(b)
                L.append(bars(A, B, (z1 - base) / n - .014, np.array(up), (0, 1, 0), LIME, seed + 78, 2, ch=.035, wob=.008, grain=0, tone=(.96, 1.10)))
            if i and s.get('jut', 0):          # what carries the storey that juts out: beam ends, a cut sill, knees
                j = s['jut']; n = int(round(2 * half / .62)); X = np.linspace(-half + .12, half - .12, n + 1); N = V(0, -1, 0); L.append(bars([(x, y0 + .5, z0 - .14) for x in X], [(x, yf - .10, z0 - .14) for x in X], .15, .20, (0, 0, 1), TIMB[wd_], seed + 70, 3, grain=1, end='#8d7658')); L.append(bar((-half - .04, yf + .02, z0 + .05), (half + .04, yf + .02, z0 + .05), .22, .24, N, TIMB[wd_], seed + 71, 6)); q = floorboards(-half, half, yf, y0 + .3, z0 - .02, seed + 72); L.append(q if q is not None else quadz(-half, half, yf, y0 + .2, z0 - .05, '#4d4034'))
                L.append(bars([(x, y0 - .02, z0 - .85) for x in (-half + .12, half - .12)], [(x, yf + .10, z0 - .24) for x in (-half + .12, half - .12)], .13, .16, N, TIMB[wd_], seed + 73, 3))
                if s.get('frieze') and not far: x = np.linspace(-half + .1, half - .1, 60); L.append(ribbon(np.stack([x, x * 0 + yf - .125, z0 + .05 + .045 * np.sin(x * 9)], 1), .028, np.full(60, .008), PAINT[s['frieze']], N)); L.append(ribbon(np.stack([x, x * 0 + yf - .125, z0 + .05 - .045 * np.sin(x * 9)], 1), .028, np.full(60, .008), '#cbb27e', N))
        z1 = st[-1]['z1']; L += roof(half, top_y0 - over, y1 + back_over, z1, rise, seed + 90, cover, eaves, wood, inside=enter and len(st) == 1, horns=horns and not heads, moss=moss, pal=pal, cut=carve, heads=heads, size=size); L.append(rakes(half, np.arange(y0 + .9, y1 - .5, (y1 - y0 - 1.8) / rake), st[0]['z1'], seed + 93, wood)) if rake else None
        if vent and cover != 'tile': L += louver(hearth[1] if hearth else (y0 + y1) / 2, H + .1, seed + 95, wood)
        if chim: L += chimney(*chim, seed + 97)
        if enter and not far:
            x0, x1, a0, a1 = -half + IN, half - IN if st[0].get('wall_right') != 'open' else half - .02, y0 + IN if st[0].get('wall_front') != 'open' else y0 + .02, y1 - IN; L.append(floorboards(x0, x1, a0, a1, base, seed + 100) if floor == 'board' else clayfloor(x0, x1, a0, a1, base, seed + 100))
            if len(st) > 1: zc = st[1]['z0']; L += [joists(x0, x1, a0, a1, zc - .14, seed + 101, wood), floorboards(x0, x1, a0, a1, zc, seed + 102, 'y')]
            else: ys = np.arange(y0 + 1.6, y1 - 1.0, 2.3); L.append(bars([(-half, y, z1 - .02) for y in ys], [(half, y, z1 - .02) for y in ys], .17, .19, (0, 0, 1), TIMB[wood], seed + 103, 4, grain=1))
            for y, u, w, zz in walls_in:
                o = [Op('door', u, w, base, base + 2.0)]; tz = tent(half, z1, rise, .3) if zz == 'gable' else flat_top(zz); s_ = net(PL_(y + .022), x0, x1, base, float(tz(np.array([0.]))[0]), .5 if not far else 2, o); s_.p[:, 2] = np.minimum(s_.p[:, 2], tz(s_.p[:, 0])); s_.c = np.tile(hx('#4c3f31'), (len(s_.p), 1)); L.append(both_ways(s_)); L += [upright(PL_(y), x0, x1, base, tent(half, z1, rise, .3) if zz == 'gable' else flat_top(zz), o, seed + 105, OAKG, th=.05), bars([(u + q * (w / 2 + .05), y + .025, base) for q in (1, -1)], [(u + q * (w / 2 + .05), y + .025, base + 2.06) for q in (1, -1)], .10, .12, (0, 1, 0), TIMB[wood], seed + 106, 3), bar((u - w / 2 - .12, y + .025, base + 2.10), (u + w / 2 + .12, y + .025, base + 2.10), .13, .13, (0, 1, 0), TIMB[wood], seed + 107)]
            if stair: L += flight_(*stair, seed + 110)
            for x, y, z in lamps: d, n = min(((half - abs(x), V(math.copysign(1, x), 0, 0)), (y - y0, V(0, -1, 0)), (y1 - y, V(0, 1, 0))), key=lambda q: q[0]); L.append(walllamp((x, y, base + z), n, max(.08, d - (.42 if st[0]['wall'] == 'stone' else IN))))
        if extra: L += extra(L)
        L = [q for q in L if q is not None]
        if bow:          # the long walls bulge a little and the ridge with them, like a ship turned over
            for q in L: q.p[:, 0] *= 1 + bow * (1 - np.clip(2 * (q.p[:, 1] - (y0 + y1) / 2) / (y1 - y0), -1.15, 1.15) ** 2)
        return warped(L, seed, H, y1 - y0, sag=sag, eave=st[0]['z1'])
    # --- what the game is told
    row['foot'] = dict(x0=rd(-half - .1), x1=rd(half + .1), z0=rd(-y1 - .1), z1=rd(-y0 + .1)); row['over'] = dict(x0=rd(-half - eaves), x1=rd(half + eaves), z0=rd(-y1 - back_over), z1=rd(-top_y0 + over)); row['eave'], row['ridge'], row['floor'] = rd(st[-1]['z1']), rd(H), rd(base); row['enter'] = bool(enter); row['cover'] = cover
    YAW = dict(front=0, back=180, right=90, left=-90); s0 = st[0]; th = .42 if s0['wall'] == 'stone' else IN
    for i, s in enumerate(st):
        F = faces(y0 - s.get('jut', 0))
        for k in SIDES:
            at, u0, u1 = F[k]; ops = sorted(s.get('ops', {}).get(k, []), key=lambda o: o.u); cut = []
            for o in ops:
                p = at(o.u, o.z0, 0.0); t = getattr(o, 'k', 'door'); zt = o.z1 if isinstance(o, Op) else o.top
                if t == 'door': row.put('doors', p[0], p[1], o.z0, YAW[k], w=rd(o.r * 2), h=rd(zt - o.z0), open=bool(enter and i == 0), leaf='city_doorRound_1' if not isinstance(o, Op) else 'city_door_' + (o.o.get('paint') or 'bare'), hinge=-1); cut.append((o.u - o.r, o.u + o.r)) if i == 0 else None
                if t == 'win': row.put('windows', p[0], p[1], (o.z0 + zt) / 2, YAW[k], w=rd(o.r * 2), h=rd(zt - o.z0), open=bool(enter and i == 0))
                if t == 'shop': row.put('windows', p[0], p[1], (o.z0 + zt) / 2, YAW[k], w=rd(o.r * 2), h=rd(zt - o.z0), open=bool(enter and i == 0), shop=True)
            if i: continue
            if s.get('wall_' + k, s['wall']) == 'open':
                X = bayposts(u0, u1, s.get('bays', 3)); pt = lambda u: at(np.array([u]), np.array([0.]), np.array([-.09]))[0][:2]
                for x in X: row.wall(*pt(x - .01), *pt(x + .01), .11, deep, H)
                for j in s.get('counter', ()): row.wall(*pt(X[j] + .1), *pt(X[j + 1] - .1), .24, deep, base + .92)
                continue
            e = [u0] + [v for c in cut for v in c] + [u1]
            for a, b in zip(e[0::2], e[1::2]): m = at(np.array([a, b]), np.array([0., 0.]), np.array([-th / 2] * 2)); row.wall(*m[0][:2], *m[1][:2], th / 2, deep, H if len(st) == 1 else st[-1]['z1'])
    # where a sign and an awning may hang on the street's side: beside the door, clear of what opens there; over the shop's opening
    if y0 < y1:
        ops = s0.get('ops', {}).get('front', []); zh = min(2.92, s0['z1'] + .02) if len(st) > 1 else min(2.75, s0['z1'] - .10); fy = float(faces(y0)['front'][0](0., 1., .0)[1]); free = lambda u, r_: abs(u) < half - r_ and all(abs(u - o.u) > o.r + r_ for o in ops if (o.z1 if isinstance(o, Op) else o.top) > zh - .85)
        door = next((o.u for o in ops if getattr(o, 'k', 'door') == 'door'), 0.); u = [v for v in sorted(np.arange(-half + .15, half - .1, .05), key=lambda v: abs(v - door)) if free(v, .10)]
        if s0.get('wall_front', s0['wall']) == 'open': u = [-half + .12]
        if turn and len(st) > 1:          # its long side is the street's: the sign goes there
            R_ = s0.get('ops', {}).get('right', []); door = next((o.u for o in R_ if getattr(o, 'k', 'door') == 'door'), 0.); u = [v for v in sorted(np.arange(y0 + .3, y1 - .2, .05), key=lambda v: abs(v - door)) if all(abs(v - o.u) > o.r + .10 for o in R_ if (o.z1 if isinstance(o, Op) else o.top) > zh - .85)]
            if u: row.put('signs', half, u[0], zh, 90); u = []
        if u: row.put('signs', u[0], fy, zh, 0)
        w = [o for o in ops if getattr(o, 'k', '') == 'shop'] or [o for o in ops if getattr(o, 'k', '') == 'win' and o.r > .28]
        if w and s0.get('wall_front', s0['wall']) != 'open': row.put('awnings', w[0].u, fy - .02, 2.72, 0)
    if enter:
        zc = st[1]['z0'] - .3 if len(st) > 1 else st[0]['z1']; ys = [y0 + th] + [w[0] for w in walls_in] + [y1 - th]
        for a, b in zip(ys[:-1], ys[1:]): row['rooms'].append(dict(x0=rd(-half + th), x1=rd(half - th), z0=rd(-b), z1=rd(-a), y=rd(base), ceil=rd(zc), top=rd(H if len(st) == 1 else zc)))
        for y, u, w, zz in walls_in: row.wall(-half + th, y, u - w / 2, y, .05, base, base + 2.4); row.wall(u + w / 2, y, half - th, y, .05, base, base + 2.4)
        row.box(-half, half, y0, y1, base)
    for d in row['doors']:          # the stone before a door
        if d['open']: a = math.radians(d['yaw']); cx, cy = d['x'] + math.sin(a) * .33, -(d['z'] + math.cos(a) * .33); u, v = (.62, .3) if abs(math.cos(a)) > .5 else (.3, .62); row.box(cx - u, cx + u, cy - v, cy + v, .13)
    if hearth: row['hearth'] = dict(x=rd(hearth[0]), y=rd(base), z=rd(-hearth[1]), yaw=0.0, size=hearth[2] if len(hearth) > 2 else .6); row['smoke'] = dict(x=rd(chim[0]) if chim else 0.0, y=rd(chim[5] + .2 if chim else H + .5), z=rd(-(chim[1] if chim else hearth[1])))
    for x, y, z in lamps: row.put('lamps', x, y, base + z)
    for x, y, a in beds: row.put('beds', x, y, base, a)
    for x, y, a in seats: row.put('seats', x, y, base, a)
    for n, x, y, z, a in things: row.put('things', x, y, base + z, a, n=n)
    if fill: fill(row)
    if turn: row.turn()
    keep(row); both(name, lambda: turned(build()) if turn else build(), .12, None)

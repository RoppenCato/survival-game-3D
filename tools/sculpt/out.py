"""Writes sculpted pieces in the page's own packed form (as tools/export_props.py): <stem>.bin and .json, near and far."""
from kit import *
import struct
class Out:
    lines = True          # the grain and the joints of what is named in lined.py
    def __init__(s, stem): s.stem, s.o, s.b = os.path.abspath(stem), {}, bytearray()
    def add(s, name, *lods):
        if s.lines: from lined import lined; lods = (lined(name, lods[0]), *lods[1:])
        near = lods[0]; L = []
        for q in lods:
            if q.n is None: q.normals()
            v = np.zeros((len(q.p), 16), np.uint8); mx = float(np.abs(q.p).max()); k = 32000 / mx; v[:, 0:6] = np.frombuffer((q.p * k).astype('<i2').tobytes(), np.uint8).reshape(-1, 6); v[:, 8:11] = np.frombuffer(np.clip(q.n * 127, -127, 127).astype('i1').tobytes(), np.uint8).reshape(-1, 3); v[:, 12:15] = np.clip(q.c * 255 + .5, 0, 255).astype(np.uint8); v[:, 15] = np.clip(q.w * 255, 0, 255).astype(np.uint8)
            if q.uv is not None: v[:, 6:8] = np.clip(q.uv * 255 + .5, 0, 255).astype(np.uint8)
            d = {'v': len(q.p), 't': len(q.f), 'vo': len(s.b), 'q': 1 / k}; s.b += v.tobytes(); d['io'] = len(s.b); s.b += q.f.astype('<u4').tobytes(); L.append(d)
        s.o[name] = {'box': [np.round(near.p.min(0), 3).tolist(), np.round(near.p.max(0), 3).tolist()], 'lods': L}; print('PIECE', name, '/'.join(str(d['t']) for d in L), s.o[name]['box'], flush=True)
    def save(s): open(s.stem + '.bin', 'wb').write(s.b); json.dump(s.o, open(s.stem + '.json', 'w')); print('SAVED', s.stem, len(s.b))
def tube(P, r, sides=8, seg=None, col=None, bump=None, cap=False, sway=0.0):
    """a bent round thing: points, a radius at each; col(t, a, p) and bump(t, a) by the way along and round"""
    P = np.array(P, float); seg = seg or len(P) - 1; T = np.linspace(0, 1, seg + 1); Q = np.array([spline(P, u) for u in T]); R = np.interp(T, np.linspace(0, 1, len(r)), r); D = np.gradient(Q, axis=0); D /= np.linalg.norm(D, axis=1, keepdims=True) + 1e-9; u = np.cross(D[0], V(.13, .98, .17)); u /= np.linalg.norm(u); p, tt, aa = [], [], []
    for i in range(seg + 1):
        u = u - D[i] * (u @ D[i]); u /= np.linalg.norm(u) + 1e-9; w = np.cross(D[i], u); a = np.arange(sides) / sides * 2 * math.pi; rr = R[i] * (1 + (bump(T[i], a) if bump else 0)); p.append(Q[i] + (u[None] * np.cos(a)[:, None] + w[None] * np.sin(a)[:, None]) * np.broadcast_to(rr, a.shape)[:, None]); tt.append(np.full(sides, T[i])); aa.append(a)
    p = np.concatenate(p); i, k = np.meshgrid(np.arange(seg), np.arange(sides), indexing='ij'); a, b = (i * sides + k).ravel(), (i * sides + (k + 1) % sides).ravel(); f = np.concatenate([np.stack([a, b, b + sides], 1), np.stack([a, b + sides, a + sides], 1)])
    if cap: n = len(p); p = np.concatenate([p, Q[:1], Q[-1:]]); k = np.arange(sides); k2 = (k + 1) % sides; f = np.concatenate([f, np.stack([k2, k, k * 0 + n], 1), np.stack([k + seg * sides, k2 + seg * sides, k * 0 + n + 1], 1)]); tt.append(np.array([0, 1.])); aa.append(np.zeros(2))
    s = Skin(p, f); s.normals(); s.c = np.broadcast_to(col(np.concatenate(tt), np.concatenate(aa), p) if callable(col) else np.array(col if col is not None else (.5, .5, .5)), p.shape).astype(float).copy(); s.w = np.full(len(p), float(sway)); return s
def tail(q, cut=None, tip=.0015, k=.74, n=25, P=None, top=None):
    """the radii of a limb P that ends in nothing: k of its thickness while the grown bark covers it, flush with the bark where that leaves off (at the thickness `cut`, or above the height `top`), and from there down to the tip"""
    T = np.linspace(0, 1, n); r = np.interp(T, np.linspace(0, 1, len(q)), q); z = np.array([spline(np.array(P, float), u)[2] for u in T]) if top else r * 0; kk = k + (1.05 - k) * ss(top - .55, top - .12, z) if top else k + r * 0
    u0 = T[np.argmax(r < cut)] if cut and (r < cut).any() and not (top and z[np.argmax(r < cut)] > top) else .80; r0 = np.interp(u0, T, r) * (1.0 if cut else np.interp(u0, T, kk))
    return np.where(T < u0 - .06, r * kk, np.where(T < u0, np.maximum(r0, r * kk), tip + (r0 - tip) * np.clip((1 - T) / max(1e-6, 1 - u0), 0, 1) ** .8))
def twigged(R, P, D, l, r, col, sway=.2, n=2, sides=4, tips=None):
    """a branch's last joint: a bent stem that tapers to nothing and n thin twigs off it, to one side and the other. tips, if given, gets (where, which way) of every end, for a leaf"""
    D = np.array(D, float); D /= np.linalg.norm(D); s = np.cross(D, rnd(R, 1)[0]); s /= np.linalg.norm(s) + 1e-9; o = np.cross(D, s); z = V(0, 0, 1); q = [r, r * .60, r * .34, .0010]
    Q = np.array([P, P + D * l * .34 + s * l * .05, P + D * l * .68 - s * l * .03 + z * l * .03, P + D * l + s * l * .07 + z * l * .07]); L = [tube(Q, q, sides, 5, col=col, sway=sway)]; E = [(Q[-1], Q[-1] - Q[-2])]
    for j in range(n):
        u = .34 + .34 * j / max(1, n - 1) + R.uniform(-.05, .05); b = spline(Q, u); a = 2.6 * j + R.uniform(-.5, .5); d = D * .80 + (s * math.cos(a) + o * math.sin(a)) * .68 + z * .10; m = l * (.52 - .12 * j) * R.uniform(.85, 1.2); r1 = np.interp(u, np.linspace(0, 1, 4), q) * .66; K = np.array([b, b + d * m * .52, b + d * m * .86 + D * m * .20]); L.append(tube(K, [r1, r1 * .55, .0008], 3, 3, col=col, sway=sway)); E.append((K[-1], K[-1] - K[-2]))
    if tips is not None: tips += E
    return L
REC = []       # every leaf laid since it was last emptied: (P, D, N, width, length, colour, how much of width x length it covers); far.py makes a tree's far shape of them
def noted(P, D, N, wid, ln, col, k): n = len(P); REC.append([np.asarray(q, float).reshape(-1, 3) for q in (P, D, N)] + [np.broadcast_to(np.asarray(q, float), (n,)) for q in (wid, ln)] + [np.broadcast_to(np.asarray(col, float), (n, 3)), k])
def cards(P, D, N, wid, ln, col, sway=1.0, fold=.25, tip=None):
    """many leaves at once: at P, pointing along D, facing N, each a folded lozenge of two faces; col one colour a leaf"""
    noted(P, D, N, wid, ln, col, .5)
    P, D, N = (np.asarray(q, float) for q in (P, D, N)); n = len(P); D = D / (np.linalg.norm(D, axis=1, keepdims=True) + 1e-9); S = np.cross(D, N); S /= np.linalg.norm(S, axis=1, keepdims=True) + 1e-9; U = np.cross(S, D); wid, ln = (np.broadcast_to(np.asarray(q, float), (n,))[:, None] for q in (wid, ln)); mid = P + D * ln * .45
    p = np.stack([P, mid + S * wid / 2 + U * wid * fold, P + D * ln, mid - S * wid / 2 + U * wid * fold], 1).reshape(-1, 3); b = np.arange(n)[:, None] * 4; f = np.concatenate([b + [0, 1, 2], b + [0, 2, 3]]); s = Skin(p, f); s.n = np.repeat(N / (np.linalg.norm(N, axis=1, keepdims=True) + 1e-9), 4, 0); c = np.repeat(np.asarray(col, float), 4, 0); s.c = c
    if tip is not None: s.c[2::4] = np.clip(s.c[2::4] * tip, 0, 1)
    s.w = np.full(len(p), float(sway)); return s
def combs(P, D, N, wid, ln, col, sway=1.0, m=3, droop=.10, tip=1.25):
    """sprays of needles: a stem with m teeth a side and one at the end, each tooth one thin face"""
    noted(P, D, N, wid, ln, col, .4 / m * sum(1 - .88 * abs(j / m - .25) for j in range(m)) + .038)
    P, D, N = (np.asarray(q, float) for q in (P, D, N)); n = len(P); D = D / (np.linalg.norm(D, axis=1, keepdims=True) + 1e-9); S = np.cross(D, N); S /= np.linalg.norm(S, axis=1, keepdims=True) + 1e-9; U = np.cross(S, D); wid, ln = (np.broadcast_to(np.asarray(q, float), (n,))[:, None] for q in (wid, ln)); p, bright = [], []
    for j in range(m):
        u = .02 + .74 * j / m; w = 1 - .55 * abs(j / m - .25) * 1.6
        for sd in (-1, 1): a = P + D * ln * u; p += [a, a + D * ln * (.80 / m), a + D * ln * (.34 + .08 * (sd > 0)) + S * sd * wid * .5 * w - U * wid * droop]; bright += [0, 0, 1]
    p += [P + D * ln * .62 - S * wid * .10, P + D * ln * .62 + S * wid * .10, P + D * ln]; bright += [0, 0, 1]; k = len(p); s = Skin(np.stack(p, 1).reshape(-1, 3), np.arange(n * k).reshape(-1, 3)); s.n = np.repeat(N / (np.linalg.norm(N, axis=1, keepdims=True) + 1e-9), k, 0); s.c = np.clip(np.repeat(np.asarray(col, float), k, 0) * np.where(np.tile(bright, n) == 1, tip, .88)[:, None], 0, 1); s.w = np.full(len(s.p), float(sway)); return s
def sprigs(P, D, N, ln, wid, col, droop=.25, sway=1.0):
    """spruce twigs, each a narrow card that bends down along its way; uv: how far along it (never 0) and from side to side. The game's shader cuts the needles out of it (NEEDLE), so that they are
    fine a metre off and close to a whole twig further away; a surface without uv is left as it is"""
    n = len(P); ln, wid = (np.broadcast_to(np.asarray(q, float), (n,)) for q in (ln, wid)); noted(P, D, N, wid, ln, col, .62); P, D, N = (np.asarray(q, float) for q in (P, D, N)); D = D / (np.linalg.norm(D, axis=1, keepdims=True) + 1e-9); S = np.cross(D, N); S /= np.linalg.norm(S, axis=1, keepdims=True) + 1e-9; ln, wid = ln[:, None], wid[:, None]; p, uv, b = [], [], []
    for u in (.01, .5, 1):
        for s in (0, 1): p.append(P + D * ln * u - V(0, 0, 1) * droop * ln * u * u + S * (s - .5) * wid); uv.append((u, s)); b.append((.86, 1.0, 1.22)[int(u * 2)])
    f = np.array([(0, 1, 3), (0, 3, 2), (2, 3, 5), (2, 5, 4)]); s = Skin(np.stack(p, 1).reshape(-1, 3), (np.arange(n)[:, None, None] * 6 + f[None]).reshape(-1, 3)); s.uv = np.tile(np.array(uv, float), (n, 1)); s.n = np.repeat(N / (np.linalg.norm(N, axis=1, keepdims=True) + 1e-9), 6, 0); s.c = np.clip(np.repeat(np.broadcast_to(np.asarray(col, float), (n, 3)), 6, 0) * np.tile(b, n)[:, None], 0, 1); s.w = np.full(len(s.p), float(sway)); return s
def lobed(P, D, N, wid, ln, col, sway=1.0, fold=.18, tip=None):
    """oak sprigs: a leaf with a lobe to each side and one ahead"""
    noted(P, D, N, wid, ln, col, .532)
    P, D, N = (np.asarray(q, float) for q in (P, D, N)); n = len(P); D = D / (np.linalg.norm(D, axis=1, keepdims=True) + 1e-9); S = np.cross(D, N); S /= np.linalg.norm(S, axis=1, keepdims=True) + 1e-9; U = np.cross(S, D); wid, ln = (np.broadcast_to(np.asarray(q, float), (n,))[:, None] for q in (wid, ln))
    p = np.stack([P + D * ln * u + S * wid * v + U * wid * abs(v) * fold for u, v in ((0, 0), (.30, .42), (.46, .26), (.74, .40), (1.02, 0), (.74, -.40), (.46, -.26), (.30, -.42))], 1).reshape(-1, 3); b = np.arange(n)[:, None] * 8; s = Skin(p, np.concatenate([b + [0, i, i + 1] for i in range(1, 7)])); s.n = np.repeat(N / (np.linalg.norm(N, axis=1, keepdims=True) + 1e-9), 8, 0); s.c = np.repeat(np.asarray(col, float), 8, 0)
    if tip is not None: s.c[4::8] = np.clip(s.c[4::8] * tip, 0, 1)
    s.w = np.full(len(p), float(sway)); return s
def rnd(R, n): v = R.normal(size=(n, 3)); return v / np.linalg.norm(v, axis=1, keepdims=True)
def ball(c, r, seed, col, sides=10, rows=6, rough=.18, w=.6):
    c, r = np.array(c, float), np.broadcast_to(np.array(r, float), 3); p = [V(0, 0, 1)]
    for i in range(1, rows): t = i / rows * math.pi; p += [V(math.sin(t) * math.cos(a), math.sin(t) * math.sin(a), math.cos(t)) for a in np.arange(sides) / sides * 2 * math.pi + i * .3]
    p.append(V(0, 0, -1)); p = np.array(p); f = [(0, 1 + k, 1 + (k + 1) % sides) for k in range(sides)]; L = len(p) - 1
    for i in range(rows - 2):
        for k in range(sides): a, b = 1 + i * sides + k, 1 + i * sides + (k + 1) % sides; f += [(a, a + sides, b + sides), (a, b + sides, b)]
    f += [(L, 1 + (rows - 2) * sides + (k + 1) % sides, 1 + (rows - 2) * sides + k) for k in range(sides)]; q = p * (1 + (noise(p[:, 0] * 2 + seed, p[:, 1] * 2, p[:, 2] * 2) - .5) * 2 * rough)[:, None]; s = Skin(q * r + c, f); s.normals(); s.paint(np.array(col)); s.w[:] = w; return s

"""What he and other men wear in chapter 2 (Robin, 2026-12-29: "Make new armor and weapons"): helms, hoods, coats of quilt, hide, mail and fur, bindings, boots, cloaks. On the hero's bones and without
clips; game/src/fig.gd binds each mesh to whoever wears it by the bones' names, so the villagers, guards and raiders wear them too. Cloth that can be dyed is a pale mesh of its own, what is not is <name>_trim.
blender -b --factory-startup -P tools/sculpt/armoury.py -- rig | part <mesh ..> | join <out.glb>        (PEOPLE_CACHE: a folder of its own, neither the people's nor the wardrobe's)
Then `python tools/sculpt/mend.py lap game/models/armoury.glb` with the coats named in COATS here (`join` does it).
The fourth part of a corner's colour tells the figures' shader what it is made of: 1 paint, QUILT channels and MAIL rings drawn by where the corner lies, IRON and GILT with a soft gleam."""
import sys, os; HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import man; man.NEW = True
import people, people_kit
from people import *
people_kit.TUFT[:] = [.33, .40]
QUILT, MAIL, IRON, GILT = .92, .80, .62, .44
COATS = []      # skirts to the knees, that sink into the lap of one who sits (filled below)
STEEL, STEEL_D, STEEL_L = hx('#67665f'), hx('#37332e'), hx('#8f8f86'); GOLD, GOLD_D, GOLD_L = hx('#b0833a'), hx('#64421c'), hx('#cfa75a'); BRONZE = hx('#94682f'); LEATHER, LEATHER_D = hx('#5a3b26'), hx('#352217')
unit = lambda v: np.asarray(v, float) / (np.linalg.norm(v, axis=-1, keepdims=True) + 1e-12)
PIECES = {}
def piece(f): PIECES[f.__name__] = f; return f
def on_head(L, k=.0101):
    """centimetres of a head to metres on the neck; the facings stay"""
    for t in L: t[0].n is None and t[0].normals(); t[0].p = t[0].p * k + V(0, .012, 1.5735)
    return L
# ---------------------------------------------------------------- sheets of metal
def shell(P, th, col, inner=.45):
    """a closed bowl or tube from a net of points (rows from the rim up, columns all the way round), as thick as th, its rims turned"""
    r, c = P.shape[:2]; du = np.roll(P, -1, 1) - np.roll(P, 1, 1); dv = np.gradient(P, axis=0); N = unit(np.cross(du, dv)); mid = P.reshape(-1, 3).mean(0)
    if ((P - mid) * N).sum() < 0: N = -N
    if np.linalg.norm(P[-1] - P[-1].mean(0)) < 1e-6: N[-1] = unit(N[-2].mean(0))
    Q = np.concatenate([P.reshape(-1, 3), (P - N * th).reshape(-1, 3)]); I = np.arange(r * c).reshape(r, c); J = np.roll(I, -1, 1); a, b, d, e = I[:-1].ravel(), J[:-1].ravel(), J[1:].ravel(), I[1:].ravel(); f = np.concatenate([np.stack([a, b, d], 1), np.stack([a, d, e], 1)]); n = r * c
    t = f[0]; g = np.cross(Q[f[:, 1]] - Q[f[:, 0]], Q[f[:, 2]] - Q[f[:, 0]]); f = f if (g * N.reshape(-1, 3)[f[:, 0]]).sum() > 0 else f[:, ::-1]
    m = np.arange(c); k = (m + 1) % c; rim = np.concatenate([np.stack([m, m + n, k], 1), np.stack([k, m + n, k + n], 1)]); s = Skin(Q, np.concatenate([f, f[:, ::-1] + n, rim])); s.n = np.concatenate([N, -N]).reshape(-1, 3)
    C = np.broadcast_to(col, (n, 3)) if np.ndim(col) < 3 else col.reshape(-1, 3); s.c = np.concatenate([C, C * inner]); s.outer = np.arange(2 * n) < n; return s
class Over:
    """a net as a surface one can lay things on: at(a, s) is where, `up` which way is out; a goes round (0 the front, + his left), s 0 the rim, 1 the crown"""
    def __init__(o, P): o.P = P; du = np.roll(P, -1, 1) - np.roll(P, 1, 1); N = unit(np.cross(du, np.gradient(P, axis=0))); N = -N if ((P - P.reshape(-1, 3).mean(0)) * N).sum() < 0 else N; N[-1] = V(0, 0, 1); o.N = N
    def _get(o, X, a, s):
        r, c = X.shape[:2]; a, s = np.broadcast_arrays(np.asarray(a, float), np.asarray(s, float)); u = (a / (2 * np.pi) % 1) * c; v = np.clip(s, 0, 1) * (r - 1); i, j = np.floor(u).astype(int), np.minimum(np.floor(v).astype(int), r - 2); fu, fv = (u - i)[..., None], (v - j)[..., None]; i %= c; k = (i + 1) % c
        return lerp(lerp(X[j, i], X[j, k], fu), lerp(X[j + 1, i], X[j + 1, k], fu), fv)
    def at(o, a, s, off=0.0): return o._get(o.P, a, s) + unit(o._get(o.N, a, s)) * off
    def up(o, a, s): return unit(o._get(o.N, a, s))
def strap(P, O, w, th, col, prof=((-1, -.6), (-.95, .5), (-.80, .85), (.80, .85), (.95, .5), (1, -.6)), W=None, shades=None, caps=True):
    """a flat bar along P, facing O, half as wide as w (a number or one for each point): its section a list of (across, out); shades: how light each of these is"""
    P = np.array(P, float); n = len(P); O = unit(np.broadcast_to(np.asarray(O, float), P.shape)); D = unit(np.gradient(P, axis=0)); W = unit(np.cross(D, O)) if W is None else unit(W); w = np.broadcast_to(w, n)[:, None]; m = len(prof); G = np.stack([P + W * w * a + O * th * b for a, b in prof]); N = np.cross(np.gradient(G, axis=0), np.gradient(G, axis=1)); N = unit(N); N = N * np.sign((N * O[None]).sum(-1, keepdims=True) + 1e-9)
    N[0] = unit(-W + O * .35); N[-1] = unit(W + O * .35); I = np.arange(m * n).reshape(m, n); a, b, d, e = I[:-1, :-1].ravel(), I[:-1, 1:].ravel(), I[1:, 1:].ravel(), I[1:, :-1].ravel(); f = np.concatenate([np.stack([a, b, d], 1), np.stack([a, d, e], 1)]); Q = G.reshape(-1, 3); g = np.cross(Q[f[:, 1]] - Q[f[:, 0]], Q[f[:, 2]] - Q[f[:, 0]]); f = f if (g * N.reshape(-1, 3)[f[:, 0]]).sum() > 0 else f[:, ::-1]
    if caps: L_ = [f]; [L_.append(np.array([(I[0, j], I[i, j], I[i + 1, j]) for i in range(1, m - 1)] + [(I[0, j], I[i + 1, j], I[i, j]) for i in range(1, m - 1)])) for j in (0, n - 1)]; f = np.concatenate(L_)
    s = Skin(Q, f); s.n = N.reshape(-1, 3); sh = np.ones(m) if shades is None else np.array(shades, float); C = np.broadcast_to(np.asarray(col, float), (n, 3)); s.c = np.clip((C[None] * sh[:, None, None]) * (.90 + .20 * noise(Q[:, 0] * 1.7 + Q[:, 2], Q[:, 1] * 1.7, Q[:, 2] * 1.7)).reshape(m, n, 1), 0, 1).reshape(-1, 3); return s
EDGED = dict(prof=((-1, -.6), (-.96, .7), (-.78, 1.0), (-.72, .62), (-.62, .62), (-.56, .9), (.56, .9), (.62, .62), (.72, .62), (.78, 1.0), (.96, .7), (1, -.6)), shades=(.5, 1.0, 1.12, .5, .5, 1.0, 1.0, .5, .5, 1.12, 1.0, .5))       # a line cut along each edge
def studs(P, O, r, col, high=.55, sides=6):
    """the heads of rivets at P, facing O"""
    P, O = np.atleast_2d(P), unit(np.atleast_2d(O)); L = []
    for p, o in zip(P, np.broadcast_to(O, P.shape)):
        u = unit(np.cross(o, V(.31, .17, .93))); w = np.cross(o, u); a = np.arange(sides) / sides * 2 * np.pi; R = u * np.cos(a)[:, None] + w * np.sin(a)[:, None]; Q = np.concatenate([p + R * r - o * r * .3, p + R * r * .72 + o * r * high * .75, [p + o * r * high]]); k = np.arange(sides); k2 = (k + 1) % sides
        s = Skin(Q, np.concatenate([np.stack([k, k2, k2 + sides], 1), np.stack([k, k2 + sides, k + sides], 1), np.stack([k + sides, k2 + sides, k * 0 + 2 * sides], 1)])); s.n = np.concatenate([unit(R + o * .3), unit(R * .5 + o), [o]]); s.c = np.concatenate([np.tile(np.array(col) * .55, (sides, 1)), np.tile(np.array(col), (sides, 1)), [np.array(col) * 1.2]]); L.append(s)
    return join(L)
def iron(p, base=STEEL, dark=STEEL_D, light=STEEL_L, scale=.62, rust=.35):
    """beaten iron: dark in the hollows of the hammer, here and there brown"""
    n = fbm(p[..., 0] * scale, p[..., 1] * scale, p[..., 2] * scale); h = noise(p[..., 0] * scale * 4.2, p[..., 1] * scale * 4.2, p[..., 2] * scale * 4.2); c = lerp(np.broadcast_to(base, p.shape), light, (ss(.52, .80, n) * .32)[..., None]); c = lerp(c, dark, (ss(.50, .24, n) * .45)[..., None]); c = lerp(c, hx('#5b4030'), (ss(.62, .85, fbm(p[..., 0] * scale * 2 + 9, p[..., 1] * scale * 2, p[..., 2] * scale * 2)) * rust)[..., None]); return np.clip(c * (.93 + .14 * h)[..., None], 0, 1)
def beaten(s, k=.10, f=.75):
    """the light on it a little uneven, as hammered iron is"""
    p = s.p; s.n = unit(s.n + k * np.stack([noise(p[:, 0] * f + i * 7.3, p[:, 1] * f, p[:, 2] * f) - .5 for i in range(3)], 1) * 2); return s
def mailnet(P, th=.0035, base=None, brass=None):
    """a hanging of mail from a net of points; its rings are drawn by the shader, so the net may be wide"""
    k = slab(P, th, STEEL); p = k.p; n = fbm(p[:, 0] * .5 if abs(p).max() > 5 else p[:, 0] * 14, p[:, 1] * (.5 if abs(p).max() > 5 else 14), p[:, 2] * (.5 if abs(p).max() > 5 else 14)); k.c = np.clip(np.where(k.outer[:, None], STEEL * 1.12, STEEL * .40) * (.80 + .45 * n)[:, None], 0, 1); return k
# ---------------------------------------------------------------- helms (a head's centimetres: the chin at nought, the crown at 27, his face toward -y)
RIM = lambda front, ear, back: (lambda a: (lambda q: front + (ear - front) * ss(.35, 1.25, q) + (back - ear) * ss(1.7, 2.75, q))(np.abs((np.asarray(a) + np.pi) % (2 * np.pi) - np.pi)))
def bowl(rim, top=30.6, r=(10.75, 13.0), c=(0, 2.25, 18.2), point=0.0, cols=48, rows=15, dent=0.0):
    """the net of a helm's skull: a straight wall from its rim, then a round (point: how far it draws up into a peak), as wide as his hair needs"""
    A = np.arange(cols) / cols * 2 * np.pi; lo = rim(A); P = np.zeros((rows + 1, cols, 3)); H = top - c[2]
    for i in range(rows + 1):
        if i < 4: v = i / 4; z = lerp(lo, c[2] * 1.0, v); q = 1 - .010 * (1 - v)
        else: ph = (i - 4) / (rows - 4) * np.pi / 2; q = np.cos(ph) ** (1 + .35 * point); z = np.full(cols, c[2] + H * (np.sin(ph) * (1 - point * .30) + point * .30 * (ph / (np.pi / 2)) ** 2.2))
        P[i] = np.stack([c[0] + r[0] * q * np.sin(A), c[1] - r[1] * q * np.cos(A), z], 1)
    return P
def skull(P, th=.32, ribs=(), seat=.16, **k):
    """the iron itself; ribs: where bands go over it (round), beside which it is dark, as it is above the brow's band (seat)"""
    C = iron(P, **k); r, c = P.shape[:2]; A = np.arange(c) / c * 2 * np.pi; s_ = np.arange(r) / (r - 1); d = np.ones(c) * 9
    for a in ribs: d = np.minimum(d, np.abs((A - a + np.pi) % (2 * np.pi) - np.pi))
    k_ = 1 - .42 * np.exp(-(d[None] * np.cos(np.clip(s_ - .25, 0, 1) * np.pi / 2)[:, None] / .19) ** 2) * (s_ > .1)[:, None]; k_ = k_ * (1 - .45 * np.exp(-((s_ - seat) / .09) ** 2))[:, None]; s = shell(P, th, np.clip(C * k_[..., None], 0, 1)); s.c[~s.outer] = np.clip(hx('#4a3527') * .8, 0, 1); return beaten(s)
def across(o, a, w, th, col, n=9, s0=0.0, s1=1.0, off=0.0, edged=False, **k):
    """a band from the rim over the crown and down on the other side"""
    s = np.linspace(s0, s1, n); A = np.concatenate([np.full(n, a), np.full(n - 1, a + np.pi)]); s = np.concatenate([s, s[::-1][1:]]); return strap(o.at(A, s, off), o.up(A, s), w, th, col, **(EDGED if edged else {}), **k)
def round_(o, s, w, th, col, n=49, off=0.0, a0=0.0, a1=2 * np.pi, edged=False, **k): A = np.linspace(a0, a1, n); S = s(A) if callable(s) else np.full(n, s); return strap(o.at(A, S, off), o.up(A, S), w, th, col, caps=a1 - a0 < 6.2, **(EDGED if edged else {}), **k)
def curtain(o, a0, long, wide=1.10, n=40, rows=8, rim=None, waves=5, dag=1.4, s=.05):
    """mail hung from inside a helm's rim, from a0 on one side round behind to the other: long(a) centimetres"""
    A = np.linspace(a0, 2 * np.pi - a0, n); T = o.at(A, np.full(n, s), -.42); P = np.zeros((rows, n, 3)); back = np.abs(np.abs(A - np.pi) / (np.pi - a0)); L = long(back)
    for i in range(rows): v = i / (rows - 1); f = .38 * np.sin(A * waves) * v; k = lerp(1.0, wide, v ** 1.4); P[i] = np.stack([T[:, 0] * k + np.sin(A) * f, 2.25 + (T[:, 1] - 2.25) * lerp(1, .5 * (1 + wide), v) - np.cos(A) * f, T[:, 2] - v * L + (dag * (np.abs(((A * 5.2) % 1) - .5) * 2 - .5) * (v > .99))], 1)
    q = mailnet(P, .12); q.normals(); out = q.n[:, 0] * q.p[:, 0] + q.n[:, 1] * (q.p[:, 1] - 2.25) > -.2; q.c = np.clip(np.where(out[:, None], STEEL * 1.12, STEEL * .5) * (.85 + .3 * fbm(q.p[:, 0] * .5, q.p[:, 1] * .5, q.p[:, 2] * .5))[:, None], 0, 1); return (q, blend((1.60, 'Head'), (1.45, 'Neck')), MAIL)
def specs(col, w=.95, th=.42, gold=False):
    """the guard about the eyes: a ring for each, joined over the nose"""
    L = []
    for s in (-1, 1):
        K = [(.35, -13.1, 15.3), (2.0, -13.0, 16.5), (4.4, -12.1, 16.7), (6.9, -10.1, 16.1), (8.5, -7.9, 14.2), (8.0, -8.4, 11.9), (6.2, -10.4, 10.2), (3.9, -12.0, 9.7), (1.9, -13.2, 10.7), (1.15, -13.7, 12.6)]; Q = np.array([spline(np.array([V(x * s, y, z) for x, y, z in K]), t) for t in np.linspace(0, 1, 25)]); L.append(strap(Q, np.stack([Q[:, 0] * .9, Q[:, 1] - 1.0, Q[:, 2] * 0 - .6 + (Q[:, 2] - 13) * .25], 1), w, th, col, **(EDGED if gold else {})))
    Q = np.array([spline(np.array([V(0, -12.9, 17.6), V(0, -13.6, 15.0), V(0, -14.3, 12.2), V(0, -14.9, 9.9)]), t) for t in np.linspace(0, 1, 8)]); L.append(strap(Q, V(0, -1, .18), np.interp(np.linspace(0, 1, 8), [0, .4, 1], [.95, .80, 1.35]), th * 1.1, col, W=np.broadcast_to(V(1, 0, 0), (8, 3)), prof=((-1, -.6), (-.9, .4), (0, 1.35), (.9, .4), (1, -.6)))); return L
@piece
def ironCap():
    """four plates of iron under crossed bands, a band about the brow"""
    P = bowl(RIM(16.9, 15.2, 12.6), 30.2); o = Over(P); B = iron(np.zeros((1, 3)) + 5, STEEL * 1.06)[0]; Q4 = np.arange(4) * np.pi / 2; L = [(skull(P, ribs=Q4, rust=.5), 'Head', IRON)]
    for a in (0, np.pi / 2): q = across(o, a, 1.35, .30, B * .92, 11); L.append((q, 'Head', IRON)); s = np.linspace(.17, .80, 5); [L.append((studs(o.at(a + d, s, .28), o.up(a + d, s), .34, STEEL_L), 'Head', IRON)) for d in (0, np.pi)]
    L.append((round_(o, .085, 1.55, .36, B * .98), 'Head', IRON)); A = np.arange(20) / 20 * 2 * np.pi + .157; L.append((studs(o.at(A, np.full(20, .085), .33), o.up(A, np.full(20, .085)), .34, STEEL_L), 'Head', IRON)); L.append((studs([o.at(0, 1.0, .25)], [(0, 0, 1)], 1.5, STEEL_L, .4, 10), 'Head', IRON)); return on_head(L)
@piece
def nasalHelm():
    """beaten out of one piece to a peak, a guard down the nose, a band of bronze about the brow"""
    P = bowl(RIM(16.9, 14.6, 11.4), 33.2, point=1.0); o = Over(P); q = skull(P, rust=.25, ribs=(0, np.pi)); L = [(q, 'Head', IRON)]; s = np.linspace(.16, 1, 14); L.append((strap(o.at(0, s, .02), o.up(0, s), np.linspace(.75, .25, 14), .34, STEEL_L * .86, prof=((-1, -.3), (0, 1), (1, -.3))), 'Head', IRON)); L.append((strap(o.at(np.pi, s, .02), o.up(np.pi, s), np.linspace(.75, .25, 14), .34, STEEL_L * .80, prof=((-1, -.3), (0, 1), (1, -.3))), 'Head', IRON))
    L.append((round_(o, .09, 1.45, .34, BRONZE, edged=True), 'Head', GILT)); A = np.arange(28) / 28 * 2 * np.pi + .112; L.append((studs(o.at(A, np.full(28, .09), .30), o.up(A, np.full(28, .09)), .26, GOLD_L), 'Head', GILT))
    K = np.array([V(0, -11.15, 18.6), V(0, -12.0, 16.4), V(0, -13.7, 13.4), V(0, -14.7, 10.9), V(0, -15.0, 9.6)]); Q = np.array([spline(K, t) for t in np.linspace(0, 1, 10)]); L.append((strap(Q, V(0, -1, .24), np.interp(np.linspace(0, 1, 10), [0, .15, .5, .85, 1], [1.7, 1.15, .95, 1.55, 1.25]), .42, STEEL * 1.02, W=np.broadcast_to(V(1, 0, 0), (10, 3)), prof=((-1, -.6), (-.92, .35), (0, 1.0), (.92, .35), (1, -.6))), 'Head', IRON)); L.append((studs([(0, -11.75, 17.9), (0, -11.35, 19.4)], [(0, -1, .3)], .34, STEEL_L), 'Head', IRON)); return on_head(L)
@piece
def spectacleHelm():
    """a round cap of four plates with a spike, rings of iron about the eyes, mail behind"""
    P = bowl(RIM(17.0, 15.0, 12.6), 30.0); o = Over(P); q = skull(P, base=STEEL * .92, rust=.35, ribs=np.arange(4) * np.pi / 2); L = [(q, 'Head', IRON)]; D = STEEL * .74
    for a in (0, np.pi / 2): L.append((across(o, a, 1.15, .34, D, 11, prof=((-1, -.6), (-.95, .5), (0, 1.05), (.95, .5), (1, -.6))), 'Head', IRON)); s = np.array([.24, .44, .64]); [L.append((studs(o.at(a + d + e, s, .10), o.up(a + d, s), .30, STEEL_L), 'Head', IRON)) for d in (0, np.pi) for e in (-.17, .17)]
    L.append((round_(o, .10, 1.50, .38, D * 1.12), 'Head', IRON)); A = np.arange(24) / 24 * 2 * np.pi + .13; L.append((studs(o.at(A, np.full(24, .10), .34), o.up(A, np.full(24, .10)), .30, STEEL_L), 'Head', IRON)); L.append((tube([V(0, 2.25, 30.1), V(0, 2.25, 30.9), V(0, 2.25, 32.8)], [1.35, .62, .10], 8, 5, STEEL_L * .82), 'Head', IRON)); L += [(q, 'Head', IRON) for q in specs(STEEL * .98)]; L.append(curtain(o, 1.02, lambda b: lerp(13.5, 9.0, b ** 2))); return on_head(L)
@piece
def crestedHelm():
    """in the manner of Vendel: a crest of bronze from the brow to the neck, a beast's head on it, brows of gilt with garnets, pressed plates on its sides, mail about the cheeks and the neck"""
    P = bowl(RIM(17.2, 15.4, 13.2), 30.0); o = Over(P); q = skull(P, base=hx('#5a4a33'), light=hx('#7d6440'), dark=hx('#30271d'), rust=.1, ribs=(0, np.pi), seat=.18); L = [(q, 'Head', IRON)]
    s_ = lambda a: .115 + 0 * a; L.append((round_(o, .115, 1.35, .40, GOLD * .95, edged=True), 'Head', GILT)); L.append((round_(o, .505, .85, .34, GOLD * .85, edged=True, a0=.12, a1=np.pi - .12, n=25), 'Head', GILT)); L.append((round_(o, .505, .85, .34, GOLD * .85, edged=True, a0=np.pi + .12, a1=2 * np.pi - .12, n=25), 'Head', GILT))
    for a in (.62, 1.22, 1.84, 2.48): [L.append((strap(o.at(d * a, np.linspace(.16, .90, 9), .02), o.up(d * a, np.linspace(.16, .90, 9)), np.linspace(.62, .40, 9), .30, GOLD * .82), 'Head', GILT)) for d in (-1, 1)]
    B_ = lambda q: (q, 'Head', GILT); FIG = GOLD_L * .78
    for n_, (a0, a1) in enumerate(((.17, .53), (.71, 1.13), (1.31, 1.75), (1.93, 2.39), (2.57, 2.97))):       # the pressed plates: below a man with spear and shield, above a worm in a knot
        for d in (-1, 1):
            m = (a0 + a1) / 2; w_ = (a1 - a0) / 2; pt = lambda u, s: o.at(d * (m + w_ * np.asarray(u, float)), np.broadcast_to(np.asarray(s, float), np.shape(u)), .06); up = lambda u, s: o.up(d * (m + w_ * np.asarray(u, float)), np.broadcast_to(np.asarray(s, float), np.shape(u))); R3 = ((-1, -.3), (0, 1), (1, -.3))
            def line(U, S, w, th=.30): U, S = np.array(U, float), np.array(S, float); t = np.linspace(0, 1, max(len(U), 5) if len(U) < 5 else len(U)); t0 = np.linspace(0, 1, len(U)); U, S = np.interp(t, t0, U), np.interp(t, t0, S); L.append(B_(strap(pt(U, S), up(U, S), np.interp(t, np.linspace(0, 1, len(w)), w), th, FIG, prof=R3)))
            line((-.05, .0, .02), (.215, .31, .375), (.95, .55, .75)); L.append(B_(studs([pt([.02], [.418])[0]], [up([.02], [.418])[0]], .42, FIG, .7, 7))); line((-.10, .14, .34), (.435, .465, .440), (.10, .26, .08)); line((-.05, -.26), (.24, .185), (.28, .24)); line((.03, .20), (.24, .185), (.28, .24)); line((-.62, -.60), (.19, .465), (.13, .10)); L.append(B_(studs([pt([.40], [.315])[0]], [up([.40], [.315])[0]], .80, FIG * .92, .5, 9))); line((-.02, -.58), (.345, .32), (.26, .18))
            t = np.linspace(0, 1, 17); line(.62 * np.sin(t * 9.2) * (1 - .25 * t), .565 + .235 * t, (.18, .30, .30, .26, .42)) if n_ % 2 else line(.55 * np.cos(t * 9.0 + .6), .60 + .17 * t + .045 * np.sin(t * 18), (.42, .28, .28, .12))
    # the crest
    s = np.linspace(.12, 1, 13); A = np.concatenate([s * 0, s[:-1] * 0 + np.pi]); S = np.concatenate([s, s[::-1][1:]]); C = o.at(A, S, .25); U = o.up(A, S); t = np.linspace(0, 1, len(C)); hgt = 1.0 + .55 * np.sin(t * np.pi) ** .6; m_ = 8; G = []; W = np.broadcast_to(V(1, 0, 0), C.shape)
    q = strap(C, U, .95 * hgt ** .4, 1.0, GOLD, W=W, prof=((-1, -.2), (-.98, .35), (-.70, 1.15), (-.25, 1.75), (.25, 1.75), (.70, 1.15), (.98, .35), (1, -.2)), shades=(.5, .8, 1.0, 1.15, 1.15, 1.0, .8, .5)); ring_ = .5 + .5 * np.cos(t * 46 * np.pi / 2); q.c = np.clip(q.c * np.tile(lerp(.72, 1.06, ss(.12, .5, ring_)), 8)[:, None], 0, 1); L.append((q, 'Head', GILT))
    # the beast's head at the brow, its snout down the nose
    K = np.array([V(0, -10.6, 22.6), V(0, -12.4, 20.4), V(0, -13.6, 17.8), V(0, -14.4, 15.2)]); Q = np.array([spline(K, t) for t in np.linspace(0, 1, 9)]); L.append((strap(Q, V(0, -1, .55), np.interp(np.linspace(0, 1, 9), [0, .35, .7, 1], [1.25, 1.75, 1.15, .95]), 1.0, GOLD * 1.04, W=np.broadcast_to(V(1, 0, 0), (9, 3)), prof=((-1, -.4), (-.85, .5), (-.3, 1.1), (.3, 1.1), (.85, .5), (1, -.4))), 'Head', GILT)); L.append((studs([(d * .95, -13.75, 19.7) for d in (-1, 1)], [(d * .6, -1, .5) for d in (-1, 1)], .50, hx('#7e1f1c'), .8, 7), 'Head', GILT)); [L.append((tube([V(d * .9, -11.7, 21.6), V(d * 1.5, -11.4, 23.0), V(d * 1.2, -10.6, 24.2)], [.55, .42, .08], 6, 5, GOLD_L * .9), 'Head', GILT)) for d in (-1, 1)]
    for d in (-1, 1):       # the brows, each running out to a boar's head, and their garnets
        K = np.array([V(d * .9, -13.7, 16.7), V(d * 3.0, -13.0, 17.9), V(d * 5.9, -11.2, 17.6), V(d * 8.5, -8.3, 16.0), V(d * 9.9, -6.0, 14.6)]); Q = np.array([spline(K, t) for t in np.linspace(0, 1, 15)]); O = np.stack([Q[:, 0] * .8, Q[:, 1] * 1.0, Q[:, 2] * 0 + 4.0], 1); L.append((strap(Q, O, np.interp(np.linspace(0, 1, 15), [0, .5, .85, 1], [.85, 1.05, .85, 1.15]), .62, GOLD * 1.02, edged_ := EDGED['prof'], shades=EDGED['shades']), 'Head', GILT)); i = np.arange(2, 13, 2); L.append((studs(Q[i] + unit(O[i]) * .50, O[i], .36, hx('#8c2420'), .5, 6), 'Head', GILT))
    L += [(q, 'Head', GILT if i < 2 else GILT) for i, q in enumerate(specs(GOLD * .92, .80, .40, True)[:2])]; L.append(curtain(o, .74, lambda b: lerp(14.5, 13.0, b), 1.07, 48, 9)); return on_head(L)
@piece
def jarlHelm():
    """the jarl's: dark plates between gilt ribs, a gilt band about the brow set with red and blue glass, gilt plates down the cheeks"""
    P = bowl(RIM(16.9, 15.2, 12.0), 32.2, point=.75); o = Over(P); q = skull(P, base=hx('#4d5257'), light=hx('#767b7c'), dark=hx('#2b2d2f'), rust=.05, ribs=np.arange(8) * np.pi / 4, seat=.19); L = [(q, 'Head', IRON)]
    for i in range(8): a = i * np.pi / 4; s = np.linspace(.13, .97, 12); wd = np.interp(s, [.13, .32, .97], [1.75, .72, .50]); L.append((strap(o.at(a, s, .03), o.up(a, s), wd, .34, GOLD, **EDGED), 'Head', GILT)); L.append((studs(o.at(a, np.array([.40, .60, .78]), .32), o.up(a, np.array([.40, .60, .78])), .26, GOLD_L), 'Head', GILT))
    L.append((round_(o, .10, 1.85, .44, GOLD * 1.02, edged=True), 'Head', GILT)); A = np.arange(16) / 16 * 2 * np.pi; [L.append((studs(o.at(A[i::2], np.full(8, .10), .36), o.up(A[i::2], np.full(8, .10)), .68, hx(c), .55, 8), 'Head', GILT)) for i, c in ((0, '#8f2420'), (1, '#2c4f73'))]; A = A + np.pi / 16; L.append((studs(o.at(A, np.full(16, .10), .34), o.up(A, np.full(16, .10)), .24, GOLD_L), 'Head', GILT))
    L.append((tube([V(0, 2.25, 32.0), V(0, 2.25, 32.9), V(0, 2.25, 34.0), V(0, 2.25, 34.9)], [1.5, .75, .95, .20], 9, 7, GOLD_L * .92), 'Head', GILT))
    K = np.array([V(0, -11.3, 18.8), V(0, -12.2, 16.4), V(0, -13.9, 13.4), V(0, -14.9, 10.7)]); Q = np.array([spline(K, t) for t in np.linspace(0, 1, 9)]); L.append((strap(Q, V(0, -1, .24), np.interp(np.linspace(0, 1, 9), [0, .2, .6, 1], [1.5, 1.0, .85, 1.35]), .44, GOLD, W=np.broadcast_to(V(1, 0, 0), (9, 3)), prof=((-1, -.6), (-.92, .35), (0, 1.0), (.92, .35), (1, -.6))), 'Head', GILT))
    for d in (-1, 1):       # the cheeks' plates, on a hinge
        Z = np.linspace(15.6, 3.2, 9); y0, y1 = np.interp(Z, [3.2, 6, 10, 15.6], [-6.2, -8.4, -7.2, -6.4]), np.interp(Z, [3.2, 6, 10, 15.6], [-4.9, -2.6, -1.0, -.6]); X = np.interp(Z, [3.2, 7, 11, 15.6], [8.9, 9.9, 10.5, 10.75]); c_ = 5; G = np.zeros((9, c_, 3))
        for j in range(c_): v = j / (c_ - 1); G[:, j] = np.stack([d * (X - 1.7 * (1 - v) ** 1.5 * ss(16, 6, Z)), lerp(y0, y1, v), Z], 1)
        q = slab(G, .34, STEEL); 
        if ((q.p - V(0, 1, 9)) * q.n)[q.outer].sum() < 0: q = slab(G, .34, STEEL, flip=True)
        q.c = iron(q.p, base=hx('#565d66'), light=hx('#8d959c')); L.append((q, 'Head', IRON)); E = np.concatenate([G[:, 0], G[-1, 1:], G[::-1, -1][1:]]); O_ = np.stack([np.full(len(E), d * 1.0), E[:, 1] * .06, E[:, 0] * 0], 1); L.append((strap(E + unit(O_) * .1, O_, .45, .30, GOLD), 'Head', GILT)); c = G[4, 2] + V(d * .3, 0, 0); L.append((studs([c], [(d, -.4, 0)], .85, hx('#8f2420'), .5, 8), 'Head', GILT))
    return on_head(L)
# ---------------------------------------------------------------- cloth and hide over the body (metres; cut with the arms out)
WOOLS, PALE = CLOTH, (hx('#cdbf9f'), hx('#8a7b62'), hx('#ebe0c6')); TAN = (hx('#6b4a2f'), hx('#3a2618'), hx('#8f6844')); FRONT = lambda q: V(q[0], q[1] - .012, 0)
def dyed(k, f, dirt=None, cols=WOOLS): return wool(k, f, dirt, cols=cols)
def slit(f, top, wide, lo, back=False):
    """a coat cut open from the hem up, before and, if back, behind, so that one can stride in it"""
    X, Y, Z = f.grid()[1:]; w = .004 + wide * ss(top, lo, Z); s_ = np.where((Y < .01) | back, np.minimum(w - np.abs(X), top - Z), -1); f.d = np.maximum(f.d, s_).astype(F)
def shirt(off, hem, sleeve=.715, vis=None, tris=7600, bands=None, pl=(11, .007), r=(.066, .058, .046)):
    """the wool tunic under it, cloth to dye; vis(p): what of it is seen; bands: a woven pattern for hem and cuffs"""
    k, f = tailored(man_body, off, hem, tris * 2 if vis else tris, sleeve=sleeve, r=r, pleats=pl); T = []
    if vis is not None: k = trim(k, vis)
    k = fewer(k, tris); dyed(k, f, DUST(hem, hem + .16)); T += cuffs(f, .700, .024 if bands else .018, bands or weave('plain', ['#a89a80']))
    if bands: T.append((band(around(f, hem + .024, 84, .0035), (0, 0, .034), FRONT, bands), garment()))
    return k, f, T
def rings(k, f, reach=.03, brass=None):
    """a mail's own colour: grey-brown iron, dark in its folds; brass(p): how much of it is rings of brass"""
    k.normals(); p = k.p; n = fbm(p[:, 0] * 8, p[:, 1] * 8, p[:, 2] * 6); c = lerp(np.broadcast_to(STEEL * .92, p.shape), STEEL_L * .95, (ss(.50, .80, n) * .4)[:, None]); c = lerp(c, STEEL_D, (ss(.50, .25, n) * .45)[:, None])
    if brass is not None: c = lerp(c, GOLD * 1.02, brass(p)[:, None])
    k.c = np.clip(c, 0, 1); return k.shade(f, reach, (.42, .40, .40), .10)
def mailed(off, hem, sleeve, tris, wide=.012, cut=None, amp=.0055, dag=.014, r=(.080, .080, .080), brass=None, neck=(.076, .083), waves=.006):
    """a mail coat from a field: heavy, so its folds are few and round; its hem in tongues"""
    lo, hi = (-sleeve - .07, -.36, hem - .06), (sleeve + .07, .38, 1.64); f = Field(lo, hi, .0062); man_body(f, off, hem, sleeve, r, flare=wide); folds(f, amp, 1.03, True); X, Y, Z = f.grid()[1:]; an = np.arctan2(X, -(Y - .012)); f.push(lambda X, Y, Z: waves * np.sin(an * 8 + 3.0 * noise(an * 1.6 + 5, 1.0)) * ss(.97, hem, Z) + .006 * np.exp(-((Z - 1.075) / .030) ** 2)); f.chain([(0, .018, 1.70), (0, .012, 1.535)], list(neck), .008, cut=True)
    g = Field(lo, hi, .0062); man_body(g, off - .017, hem - .1, sleeve + .06, tuple(q - .012 for q in r), flare=wide)
    f.d = np.maximum(f.d, np.where(np.abs(X) < .30, hem + dag * np.abs(((an * 3.2) % 1) - .5) * 2 - Z, np.abs(X) - sleeve + .012 * np.abs(((np.arctan2(Y - .02, Z - 1.42) * 1.6) % 1) - .5) * 2)); f.d = np.maximum(f.d, np.where((Z < .93) | (np.abs(X) > .27) | (Z > 1.44), -g.d, -1)).astype(F)
    if cut: slit(f, *cut)
    k = whole(f.mesh(0)); k = fewer(k, tris, lambda p: np.where(g.at(p) < .006, .04, .45), 2.5); return rings(k, f, brass=brass), f
def laced(f, zs, w=.034, col='#5a4231', knob='#d8c9a4', off=.006):
    """loops over toggles of horn, down the breast"""
    T = []
    for z in zs: a, b_ = (rays(f, V(x, .012, z)[None], V(0, -1, 0)[None], off, .02)[0] for x in (-w, w)); q = lock([a, (a + b_) / 2 + V(0, -.005, 0), b_], [.0050] * 2, [.0045] * 2, (0, -1, 0), 4, 0, 5); q.paint(hx(col)); T.append((q, None)); m = (a + b_) / 2 + V(.004, -.010, 0); q = lock([m + V(-.020, 0, .003), m, m + V(.020, 0, -.003)], [.0045, .0080, .0045], [.0045, .0075, .0045], (0, -1, 0), 4, 0, 6); q.paint(hx(knob)); T.append((q, None))
    return T
def mounts(P, z0, n, r, col, wt=('Hips', 'Spine', 'Spine1')):
    """plates of bronze along a belt"""
    i = np.linspace(2, len(P) - 3, n).astype(int); i = i[P[i][:, 1] < .085]; return (studs(P[i] + unit(P[i] - V(0, .012, 0)) * V(1, 1, 0) * .006, unit((P[i] - V(0, .012, 0)) * V(1, 1, 0)), r, col, .5, 8), wt, GILT)
@piece
def paddedCoat():
    """a coat of linen stuffed with wool and sewn in channels: a standing collar, toggles of horn, open below for a stride"""
    f_ = lambda f, X, Y, Z, an: (quilt(f, X, Y, Z, an), slit(f, .93, .034, .56, True)); k, f = tailored(man_body, .028, .560, 17000, r=(.072, .064, .052), amp=.0028, pleats=(4, .002), more=f_, wall=.028, neck=((0, .018, 1.70), (0, .012, 1.535), .072, .080)); dyed(k, f, DUST(.56, .78, .3), PALE)
    p = k.p; an = np.arctan2(p[:, 0], -(p[:, 1] - .012)); b = ss(.24, .20, np.abs(p[:, 0])); a2 = np.arctan2(p[:, 1] - .02, p[:, 2] - 1.43); g = np.where(b > .5, np.abs(np.sin(an * 11)), np.abs(np.sin(a2 * 5))); k.c = np.clip(k.c * (1.04 - .20 * ss(.42, .02, g))[:, None], 0, 1); T = []
    B = around(f, 1.03, 56, .005); T += belt(B, .025, '#3d291d', tail=.20) + knife(B, 47); T.append((rimof(f, .092, col=hx('#5a4231'), th=(.010, .008), sides=6), None)); P = around(f, .578, 84, .004, a0=.13, a1=math.pi - .13); [T.append((band(q, (0, 0, .030), FRONT, weave('plain', ['#5a4231']), 2), garment())) for q in (P, around(f, .578, 84, .004, a0=math.pi + .13, a1=2 * math.pi - .13))]
    z = np.linspace(1.475, 1.07, 16); Q = rays(f, np.stack([z * 0, z * 0 + .012, z], 1), V(0, -1, 0)[None], .004, .02); T.append((band(Q, (.052, 0, 0), lambda q: V(0, -1, .1), weave('plain', ['#5a4231']), 2), None)); T += laced(f, (1.44, 1.37, 1.30, 1.23, 1.16, 1.09), .032, '#a08a66'); T += cuffs(f, .696, .030, weave('plain', ['#5a4231'])); return {'': [(k, garment(), QUILT)], '_trim': T}
def plates(f, zs, wide, high, cols, R, mark, out0=.004, out1=.013, gap=None, a0=0.0, a1=2 * math.pi, wt=None, lace=None, start=1.33):
    """rows of small plates laced over one another round a body: each a thing by itself, rounded below"""
    L, lc = [], []
    for r, z in enumerate(zs):
        ring_ = around(f, z, 72, 0.0, a0=a0, a1=a1); c_ = np.linalg.norm(np.diff(ring_, axis=0), axis=1).sum(); n = max(6, int(round(c_ / (wide * 1.72)))); A = a0 + (np.arange(n) + .5) / n * (a1 - a0); top = around(f, z, n, out0, a0=A[0], a1=A[-1])[: n] if n > 1 else None; t_ = np.linspace(A[0], A[-1], n); T_ = rays(f, np.stack([t_ * 0, t_ * 0 + .012, t_ * 0 + z], 1), np.stack([np.sin(t_), -np.cos(t_), t_ * 0], 1), out0, .04, .42); B_ = rays(f, np.stack([t_ * 0, t_ * 0 + .012, t_ * 0 + z - high], 1), np.stack([np.sin(t_), -np.cos(t_), t_ * 0], 1), out1, .04, .42)
        for j in range(n):
            if gap and gap(t_[j], z): continue
            d = B_[j] - T_[j]; o = V(math.sin(t_[j]), -math.cos(t_[j]), 0); s = unit(np.cross(d, o)); o = unit(np.cross(s, d)); L.append((T_[j], d, s, o, r, j)); 
        if lace is not None:
            m = [j for j in range(n) if not (gap and gap(t_[j], z))]
            for j in m: u = lerp(T_[j], B_[j], .30); o = unit(V(math.sin(t_[j]), -math.cos(t_[j]), .1)); s = V(math.cos(t_[j]), math.sin(t_[j]), 0); lc.append(strap([u - s * wide * .62 + o * .004, u + o * .0065, u + s * wide * .62 + o * .004], o, .0032, .0022, lace, prof=((-1, 0), (0, 1), (1, 0)), caps=False))
    U = np.array([(-1, 0), (1, 0), (1, .70), (.72, .93), (0, 1.0), (-.72, .93), (-1, .70)]); m = len(U); p, nn, c, f_ = [], [], [], []
    for i, (t, d, s, o, r, j) in enumerate(L):
        e = t + s * (U[:, 0:1] * wide) + d * U[:, 1:2]; q = np.concatenate([e, e - o * .0045, [t + d * .55 + o * .0055]]); p.append(q); nn.append(np.concatenate([unit(o + s * U[:, 0:1] * .42 + unit(d) * (U[:, 1:2] - .5) * .35), unit(s * U[:, 0:1] + unit(d) * (U[:, 1:2] - .3)), [o]])); base = cols(r, j, R); c.append(np.concatenate([base * np.array([.55, .55, .95, 1.06, 1.10, 1.06, .95])[:, None], np.tile(base * .34, (m, 1)), [base * 1.0]])); k = np.arange(m); k2 = (k + 1) % m; b = i * (2 * m + 1); f_.append(np.concatenate([np.stack([k, k2, k * 0 + 2 * m], 1), np.stack([k, k + m, k2], 1), np.stack([k2, k + m, k2 + m], 1)]) + b)
    q = Skin(np.concatenate(p), np.concatenate(f_)); q.n = np.concatenate(nn); q.c = np.clip(np.concatenate(c), 0, 1); a = q.f[0]
    if np.cross(q.p[a[1]] - q.p[a[0]], q.p[a[2]] - q.p[a[0]]) @ q.n[a[2]] < 0: q.f = q.f[:, ::-1]
    return [(q, wt, mark)] + ([(join(lc), wt)] if lc else [])
def armplates(f, xs, wide, high, cols, R, mark, out0=.005, out1=.014, span=1.75, lace=None):
    """the same down the upper arm, open under it"""
    P_, T = [], []
    for s in (-1, 1):
        for r, x in enumerate(xs):
            n = int(round(2 * span * .088 / (wide * 1.72))); a = np.linspace(-span, span, n); O = np.stack([a * 0 + s * x, a * 0 + .018, a * 0 + 1.440], 1); D = np.stack([a * 0, np.sin(a), np.cos(a)], 1); t0 = rays(f, O, D, out0, .03, .20); O2 = O + V(s * high, 0, -.006); t1 = rays(f, O2, D, out1, .03, .20)
            for j in range(n): P_.append((t0[j], t1[j] - t0[j], D[j], r, j))
    U = np.array([(-1, 0), (1, 0), (1, .70), (.72, .93), (0, 1.0), (-.72, .93), (-1, .70)]); m = len(U); p, nn, c, f_ = [], [], [], []
    for i, (t, d, o, r, j) in enumerate(P_):
        s = unit(np.cross(d, o)); o = unit(np.cross(s, d)); e = t + s * (U[:, 0:1] * wide) + d * U[:, 1:2]; p.append(np.concatenate([e, e - o * .0045, [t + d * .55 + o * .0055]])); nn.append(np.concatenate([unit(o + s * U[:, 0:1] * .42 + unit(d) * (U[:, 1:2] - .5) * .35), unit(s * U[:, 0:1] + unit(d) * (U[:, 1:2] - .3)), [o]])); base = cols(r, j, R); c.append(np.concatenate([base * np.array([.55, .55, .95, 1.06, 1.10, 1.06, .95])[:, None], np.tile(base * .34, (m, 1)), [base]])); k = np.arange(m); k2 = (k + 1) % m; f_.append(np.concatenate([np.stack([k, k2, k * 0 + 2 * m], 1), np.stack([k, k + m, k2], 1), np.stack([k2, k + m, k2 + m], 1)]) + i * (2 * m + 1))
    q = Skin(np.concatenate(p), np.concatenate(f_)); q.n = np.concatenate(nn); q.c = np.clip(np.concatenate(c), 0, 1); a = q.f[0]
    if np.cross(q.p[a[1]] - q.p[a[0]], q.p[a[2]] - q.p[a[0]]) @ q.n[a[2]] < 0: q.f = q.f[:, ::-1]
    return [(q, None, mark)]
def vest(off, low, tris=4200, cols=TAN, wide=.215, neck=(.088, .096)):
    """the leather the plates are laced to"""
    lo, hi = (-.34, -.34, low - .05), (.34, .36, 1.62); f = Field(lo, hi, .0062); man_body(f, off, low - .02, 0); X, Y, Z = f.grid()[1:]; f.chain([(0, .018, 1.70), (0, .012, 1.535)], list(neck), .008, cut=True); f.d = np.maximum(f.d, np.maximum(low - Z, np.abs(X) - wide - .02 * ss(1.40, 1.30, Z))); g = Field(lo, hi, .0062); man_body(g, off - .017, low - .1, 0); f.d = np.maximum(f.d, -g.d).astype(F)
    k = whole(f.mesh(0)); k = fewer(k, tris, lambda p: np.where(g.at(p) < .004, .04, .45), 2.5); cloth_paint(k, f, *cols, weave=.03); return k, f
def solid(off, low=.40, flare=0.0):
    """the whole body as a field, to lay plates on"""
    f = Field((-.62, -.36, low), (.62, .38, 1.64), .0068); man_body(f, off, low + .06, .60, (.078, .074, .070), flare=flare); return f
@piece
def lamellarCoat():
    """small plates of horn and hard hide laced in rows over leather, to the thigh, with more of them down the upper arms; wool under it"""
    R = np.random.RandomState(4); k, f, T = shirt(.012, .500, vis=lambda p: (p[:, 2] < .76) | (np.abs(p[:, 0]) > .23), tris=5600); H = [hx(q) for q in ('#7d5531', '#94683d', '#a87d4b', '#8a5c38', '#b8905c')]; cols = lambda r, j, R: H[R.randint(5)] * R.uniform(.86, 1.10); v, _ = vest(.022, .70); s = solid(.026)
    gap = lambda a, z: (z > 1.365 and abs(math.sin(a)) > .60) or z < .99 and min(abs(((a - q + np.pi) % (2 * np.pi)) - np.pi) for q in (0, np.pi / 2, np.pi, 3 * np.pi / 2)) < .055 + .16 * ss(.99, .70, z); zs = np.arange(1.352 + 2 * .0465, .735, -.0465); T.append((v, garment(1.03))); T += plates(s, zs, .0205, .064, cols, R, 1.0, gap=gap, wt=garment(1.03), lace=hx('#7d3426')); T += armplates(s, (.205, .247, .289, .331), .0205, .062, cols, R, 1.0)
    B = around(s, 1.035, 56, .017); T += belt(B, .024, '#33221a', tail=.18) + knife(B, 47); T.append((rimof(_, .098, col=hx('#4a3222'), th=(.012, .007)), None)); return {'': [(k, garment())], '_trim': T}
@piece
def mailShirt():
    """a short mail shirt over a wool tunic, a belt that takes its weight"""
    m, g = mailed(.026, .735, .385, 9000, cut=None); k, f, T = shirt(.012, .515, vis=lambda p: (p[:, 2] < .82) | (np.abs(p[:, 0]) > .33), tris=5600); T.append((m, garment(), MAIL)); B = around(g, 1.03, 56, .004); T += belt(B, .024, '#3a271c', tail=.18) + knife(B, 47); T.append((rimof(g, .090, col=hx('#6b4c33'), th=(.010, .008)), None)); return {'': [(k, garment())], '_trim': T}
@piece
def mailCoat():
    """long mail to the knee, open before and behind, sleeves to the elbow, a broad belt with bronze plates; under it a tunic with woven bands"""
    Z1 = weave('zig', ['#5b2a24', '#d8c08a', '#c9a35a'], .034); m, g = mailed(.028, .500, .500, 12500, wide=.020, cut=(.92, .040, .50, True)); k, f, T = shirt(.012, .415, vis=lambda p: (p[:, 2] < .66) | (np.abs(p[:, 0]) > .44) | ((np.abs(p[:, 0]) < .09) & (p[:, 2] < .95)), tris=6400, bands=Z1, pl=(12, .008)); T.append((m, garment(), MAIL))
    B = around(g, 1.03, 56, .005); T += belt(B, .029, '#2f2019', tail=.24) + knife(B, 47); T.append(mounts(B, 1.03, 13, .0125, BRONZE)); T.append((rimof(g, .090, col=hx('#4a3222'), th=(.012, .009)), None)); T.append((pouch(B[42] + V(-.026, .004, -.030), '#5d3b26', 1.05), ('Hips', 'Spine'))); return {'': [(k, garment())], '_trim': T}
@piece
def jarlCoat():
    """the jarl's own: fine mail with rings of brass at its edges over red wool worked with gold, and on it a breast of blackened and gilt plates"""
    R = np.random.RandomState(9); RED_ = (hx('#7d2a22'), hx('#4a1613'), hx('#a34334')); GD = weave('dia', ['#5a1a18', '#d9b566', '#b98f45'], .036); k, f = tailored(man_body, .012, .400, 14000, r=(.066, .058, .046), pleats=(12, .008)); k = fewer(trim(k, lambda p: (p[:, 2] < .64) | (np.abs(p[:, 0]) > .44) | ((np.abs(p[:, 0]) < .09) & (p[:, 2] < .95))), 6400); dyed(k, f, DUST(.40, .52, .15), RED_); T = [(k, garment())]; T += cuffs(f, .690, .044, GD); T.append((band(around(f, .430, 96, .0035), (0, 0, .050), FRONT, GD), garment()))
    br = lambda p: np.maximum(ss(.565, .555, p[:, 2] - .012 * np.sin(np.arctan2(p[:, 0], -p[:, 1]) * 20)) * (np.abs(p[:, 0]) < .3), ss(.445, .455, np.abs(p[:, 0]))); m, g = mailed(.026, .500, .500, 12500, wide=.018, cut=(.92, .036, .50, True), brass=br); T.append((m, garment(), MAIL)); s = solid(.034); v, h = vest(.028, .965, cols=(hx('#4a2019'), hx('#2a120f'), hx('#6d3327'))); T.append((v, None)); DK, GL = hx('#4b4f52'), GOLD * 1.02
    zs = np.arange(1.352 + 2 * .0400, 1.03, -.0400); gp = lambda a, z: z > 1.365 and abs(math.sin(a)) > .60; cols = lambda r, j, R: (GL if r % 3 == 1 else DK) * R.uniform(.90, 1.10); T += plates(s, zs[[i for i in range(len(zs)) if i % 3 != 1]], .0175, .056, lambda r, j, R: DK * R.uniform(.88, 1.14), R, IRON, gap=gp, lace=hx('#8a2f26')); T += plates(s, zs[[i for i in range(len(zs)) if i % 3 == 1]], .0175, .056, lambda r, j, R: GL * R.uniform(.92, 1.10), R, GILT, gap=gp, lace=hx('#8a2f26')); T += armplates(s, (.205, .245, .285), .0175, .056, lambda r, j, R: (GL if r == 2 else DK) * R.uniform(.9, 1.1), R, IRON)
    B = around(s, 1.018, 56, .016); T += belt(B, .032, '#3a1713', bronze='#d9b566', tail=.24); T.append(mounts(B, 1.03, 15, .0150, GOLD_L)); T.append((rimof(h, .100, col=GOLD, th=(.013, .008)), None, GILT)); return T
def hairy(s, n, ln, wid, cols, R, D, w, where=None, lift=.35, stripe=None, k=.92):
    q, i = furred(s, n, ln, wid, cols, R, D, where, lift, stripe); q.c = q.c * k; return q, rooted(i, {a: v[i] for a, v in wt_of(w, s.p).items()})
DEER = (hx('#6f5d4a'), hx('#9d8a70'), hx('#d9cab0')); PALEF = (hx('#a99b86'), hx('#d8ccb8'), hx('#f4eee2')); WOLFR = (hx('#4a443d'), hx('#9a9080'), hx('#e2d8c4'))
def rooted(i, d): return {k: np.repeat(np.asarray(v), 6) for k, v in d.items()}
@piece
def reindeerCoat():
    """the north's coat of reindeer, the hair outward: grey-brown, white at the breast and the hem, woven bands of red, blue and yellow, a woven belt"""
    R = np.random.RandomState(12); k, f = tailored(man_body, .028, .600, 9000, r=(.076, .070, .060), amp=.004, pleats=(5, .006), wall=.024, flare=.012, neck=((0, .018, 1.70), (0, .012, 1.535), .078, .086)); white = lambda p: np.maximum(ss(.82, .72, p[:, 2]) * (np.abs(p[:, 0]) < .32), np.exp(-(p[:, 0] / .105) ** 4) * ss(1.05, 1.16, p[:, 2]) * (p[:, 1] < 0)); k.normals(); t = np.clip(.45 + .9 * (fbm(k.p[:, 0] * 10, k.p[:, 1] * 10, k.p[:, 2] * 7) - .5), 0, 1)[:, None]; k.c = lerp(lerp(DEER[0], DEER[1], t), PALEF[0] * .95, white(k.p)[:, None]); k.shade(f, .03, (.55, .50, .48), .08); L = [(k, garment())]; o = Skin(k.p, k.f); o.n, o.c = k.n, k.c
    out = lambda p: ss(-.004, .001, f.at(p) + .002) * np.where(np.abs(p[:, 2] - .70) < .022, .02, 1) * np.where((np.abs(np.abs(p[:, 0]) - .655) < .018), .02, 1); down = lambda P, N: np.where((np.abs(P[:, 0]) > .24)[:, None], np.stack([np.sign(P[:, 0]), P[:, 0] * 0, P[:, 0] * 0 - .35], 1), np.array([0, 0, -1.0])); g = garment()
    q, i = furred(o, 6000, .030, .0125, DEER, R, down, out, .15); w = white(o.p[i]); c2 = np.repeat(w, 6)[:, None]; lum = q.c.mean(1, keepdims=True); q.c = np.clip(lerp(q.c, PALEF[1] * (.62 + .75 * lum), c2), 0, 1); W0 = wt_of(g, o.p); L.append((q, rooted(i, {a: v[i] for a, v in W0.items()}))); BD = weave('zig', ['#8c2f26', '#e3c063', '#2f4a72'], .040); BD2 = weave('dia', ['#2f4a72', '#e3c063', '#8c2f26'], .036)
    L.append((band(around(f, .700, 84, .009), (0, 0, .040), FRONT, BD, 3, .006), g)); L += cuffs(f, .655, .034, BD, 22, .008); z = np.linspace(1.47, 1.09, 14); Q = rays(f, np.stack([z * 0, z * 0 + .012, z], 1), V(0, -1, 0)[None], .009, .02); L.append((band(Q, (.046, 0, 0), lambda q: V(0, -1, .1), BD2, 3, .006), None)); L += laced(f, (1.43, 1.33, 1.23, 1.13), .030, '#5a3b26', '#e6dcc4', .012)
    B = around(f, 1.035, 60, .010); L.append((band(B, (0, 0, .050), FRONT, BD2, 3, .008), ('Hips', 'Spine', 'Spine1'))); L += knife(B, 49); c = B[2] + V(0, -.008, 0)
    for d, l in ((.012, .24), (-.016, .19)): q = lock([c, c + V(d, -.012, -l * .5), c + V(d * 1.6, -.004, -l)], [.014, .015, .015], [.0035] * 3, (0, -1, 0), 6, 0, 4); q.paint(hx('#2f4a72')); L.append((q, hanging())); L.append((lock([c + V(d * 1.6, -.004, -l + .004), c + V(d * 1.7, -.004, -l - .045)], [.012, .018], [.006, .004], (0, -1, 0), 2, .3, 5), hanging())); L[-1][0].paint(hx('#8c2f26'))
    hem = around(f, .612, 70, .002); r = lock(hem, [.026, .026], [.011, .011], FRONT, 70, .2, 6); r.paint(PALEF[1] * .85); L.append((r, g)); L.append(hairy(r, 520, .040, .014, PALEF, R, (0, 0, -1), g, None, .35)); P = []
    for a in np.linspace(.22, 6.283 - .22, 40): d = V(math.sin(a), -math.cos(a), 0); q = V(0, .015, 0) + d * .098; zs = np.arange(1.62, 1.30, -.002); v = f.at(np.stack([zs * 0 + q[0], zs * 0 + q[1], zs], 1)); j = np.nonzero(v < 0)[0]; len(j) and P.append(V(q[0], q[1], zs[j[0]] + .004))
    r = lock(np.array(P), [.022, .036, .036, .022], [.013, .016, .016, .013], lambda p: V(p[0], p[1] - .015, .10), 56, .2, 6); r.paint(PALEF[1] * .8); L.append((r, None)); L.append(hairy(r, 380, .040, .016, PALEF, R, lambda P, N: np.stack([P[:, 0], P[:, 1] - .014, P[:, 0] * 0 - .06], 1), None, None, .35)); return L
@piece
def trollCoat():
    """hide off a troll: thick as a thumb, grey and green as a stone in the wood, warts and lichen on it, its mane left over the shoulders and down the back, sewn with sinew, shut with the troll's own teeth; its tail at the belt"""
    R = np.random.RandomState(31); H, HD, HL = hx('#6a6753'), hx('#35332a'), hx('#96917a'); MANE = (hx('#241e19'), hx('#4a3d2f'), hx('#7d6b52')); pts = np.stack([R.uniform(-np.pi, np.pi, 130), R.uniform(.68, 1.40, 130), R.uniform(.012, .034, 130)], 1)
    def lumps(f, X, Y, Z, an): f.push(lambda X, Y, Z: .016 * (fbm(X * 10 + 3, Y * 10, Z * 8) - .5) + .009 * (noise(X * 30, Y * 30, Z * 30) - .5) - .006 * np.exp(-((noise(X * 6 + 2, Y * 6, Z * 12) - .5) / .05) ** 2)); slit(f, .92, .045, .62, True); f.d = np.maximum(f.d, np.where(np.abs(X) < .30, .625 + .022 * np.sin(an * 5 + 1) + .016 * np.sin(an * 13) - Z, -1)).astype(F)
    k, f = tailored(man_body, .032, .600, 13000, sleeve=.560, r=(.082, .080, .076), amp=.006, pleats=(5, .007), wall=.030, more=lumps, neck=((0, .018, 1.70), (0, .012, 1.535), .082, .092)); k.normals(); p = k.p; n = fbm(p[:, 0] * 7, p[:, 1] * 7, p[:, 2] * 5); c = lerp(np.broadcast_to(H, p.shape), HD, (ss(.56, .20, n) * .55)[:, None]); c = lerp(c, HL, (ss(.50, .85, n) * .40)[:, None]); li = ss(.60, .68, fbm(p[:, 0] * 17 + 5, p[:, 1] * 17, p[:, 2] * 15)); c = lerp(c, hx('#a7a87e'), (li * .65)[:, None]); mo = ss(.56, .66, fbm(p[:, 0] * 9 + 11, p[:, 1] * 9 + 4, p[:, 2] * 9)) * ss(1.15, 1.40, p[:, 2]); c = lerp(c, hx('#5f6a42'), (mo * .5)[:, None]); k.c = np.clip(c, 0, 1); k.shade(f, .035, (.46, .44, .44), .10); g = garment(); L = [(k, g)]
    W = []       # the warts
    for a, z, r in pts: q = rays(f, V(0, .012, z)[None], V(math.sin(a), -math.cos(a), 0)[None], -.002, .04)[0]; W.append((q, V(math.sin(a), -math.cos(a), 0), r * .55))
    for r_ in sorted({round(w[2], 3) for w in W}): m = [w for w in W if round(w[2], 3) == r_]; L.append((studs([w[0] for w in m], [w[1] for w in m], r_, H * .86, .62, 7), g))
    o = Skin(k.p, k.f); o.n, o.c = k.n, k.c; sh = lambda p: np.clip(ss(1.33, 1.44, p[:, 2]) + 1.2 * np.exp(-(p[:, 0] / .055) ** 2) * (p[:, 1] > .05) * ss(.80, 1.0, p[:, 2]), 0, 1) * (np.abs(p[:, 0]) < .30) * np.where((p[:, 1] < -.02) & (np.abs(p[:, 0]) < .05), 0, 1); way = lambda P, N: np.stack([P[:, 0] * 2.2, (P[:, 1] - .01) * 3.0, -np.ones(len(P)) * .85], 1); L.append(hairy(o, 1900, .120, .019, MANE, R, way, g, sh, .16, None, 1.0)); L.append(hairy(o, 900, .075, .015, MANE, R, way, g, sh, .24, None, 1.0))
    SW = hx('#c9b78e')       # sewn: over the shoulders, down the sides
    for s in (-1, 1):
        for z in np.arange(.98, 1.27, .034): a = s * 1.50; q = [rays(f, V(0, .012, z + dz)[None], V(math.sin(a + da), -math.cos(a + da), 0)[None], .003, .04)[0] for da, dz in ((-.11, .008), (0, 0), (.11, -.008))]; t = lock([q[0], q[1] + V(s * .004, 0, 0), q[2]], [.0042] * 2, [.0040] * 2, (s, 0, 0), 4, 0, 5); t.paint(SW * R.uniform(.8, 1.0)); L.append((t, g))
    for z in (1.36, 1.26, 1.16):      # the teeth it is shut with
        a, b_ = (rays(f, V(x, .012, z)[None], V(0, -1, 0)[None], .007, .02)[0] for x in (-.040, .040)); L += [(q, None) for q in rope([a, (a + b_) / 2 + V(0, -.006, 0), b_], .0062, 4)]; m = (a + b_) / 2 + V(0, -.016, 0); t = tube([m + V(-.040, .004, .010), m + V(-.008, -.004, -.002), m + V(.026, .002, .004), m + V(.046, .006, .020)], [.0085, .0110, .0078, .0010], 7, 8, hx('#ddd0ac')); L.append((t, None))
    B = around(f, 1.03, 60, .008); [L.append((q, ('Hips', 'Spine', 'Spine1'))) for dz in (-.012, .012) for q in rope(B + V(0, 0, dz), .0105, 34)]; e = B[14] + V(.012, .004, -.01); Q = [e, e + V(.014, .012, -.12), e + V(.006, .022, -.26), e + V(.016, .020, -.36)]; t = lock(Q, [.016, .013, .010, .008], [.015, .012, .009, .008], (1, 0, 0), 10, .1, 7); t.paint(H * .8); L.append((t, hanging())); c_ = lock([Q[3] + V(0, 0, .02), Q[3] + V(0, 0, -.05), Q[3] + V(.004, .004, -.12)], [.012, .024, .004], [.012, .022, .004], (1, 0, 0), 5, .3, 7); c_.paint(MANE[1]); L.append((c_, hanging())); L.append(hairy(c_, 90, .070, .016, MANE, R, (0, 0, -1), hanging(), None, .30, None, 1.0)); r = rimof(f, .102, col=HD, th=(.014, .010)); L.append((r, None)); return L
# ---------------------------------------------------------------- legs, feet, hands
@piece
def boundLegs():
    """wool trousers bound below the knee with long strips"""
    k, w = people.M['trousers']()[0]; a = trim(k, lambda p: p[:, 2] > .425); b = trim(k, lambda p: p[:, 2] < .445); b.c = np.clip(b.c * V(.86, .80, .68), 0, 1); T = [(b, w)]
    for s in (-1, 1): c = V(s * .100, .010, 0); P = [c + V(.062 * math.sin(t), -.066 * math.cos(t), .432 + .006 * math.sin(t * 2)) for t in np.linspace(0, 6.283, 17)]; T.append((band(np.array(P), (0, 0, .016), lambda q, c=c: V(q[0] - c[0], q[1] - c[1], 0), weave('dia', ['#7d3426', '#d9c79a', '#7d3426'], .030), 2, .005), ('UpLeg', 'Leg')))
    return {'': [(a, w)], '_trim': T}
def bootfield(top, r=(.064, .058, .053), toe=0.0):
    f = Field((-.04, -.27, -.01), (.23, .18, top + .06), .0046); zs = np.linspace(top + .02, .075, 6); f.chain([(np.interp(z, [.075, .20, .40], [.090, .092, .097]), np.interp(z, [.075, .20, .40], [.012, .018, .016]), z) for z in zs], [np.interp(z, [.075, .15, .28, .42], [.051, .053, .062, .068]) for z in zs], .02); f.ell((.092, .036, .042), (.044, .050, .044), .02); f.chain([(.092, -.005, .066), (.104, -.075, .052), (.117, -.145, .036)], [.048, .047, .041], .025); f.ell((.119, -.156, .033), (.054, .051, .034), .02, rot(0, 0, .2))
    if toe: f.chain([(.119, -.185, .034), (.121, -.212, .046), (.121, -.222, .070)], [.026, .017, .009], .018)
    f.push(lambda X, Y, Z: .0036 * np.sin(Z * 70 + Y * 22 + 3 * noise(X * 20, Y * 20)) * ss(.05, .11, Z)); f.ell((.105, -.062, -.006), (.066, .170, .016), .004, rot(0, 0, .16)); f.d = np.maximum(f.d, -f.grid()[3]).astype(F); X, Y, Z = f.grid()[1:]; f.d = np.maximum(f.d, Z - top - .010 * np.sin(np.arctan2(X - .095, Y) * 2)).astype(F); g = Field((-.04, -.27, -.01), (.23, .18, top + .06), .0046); g.chain([(.097, .016, top + .06), (.092, .018, .20), (.090, .014, .13)], [.060, .050, .040]); f.d = np.maximum(f.d, -g.d).astype(F); return f, g
def pair(TT, w=('Leg', 'Foot', 'ToeBase')):
    o = []
    for t in TT: q = t; q.n is None and q.normals(); m = Skin(q.p * V(-1, 1, 1), q.f[:, ::-1]); m.c = q.c.copy(); m.n = q.n * V(-1, 1, 1); o += [(q, w), (m, w)]
    return o
@piece
def highBoots():
    """boots of oiled hide to the middle of the calf, laced up the front, their tops turned down"""
    BT, BD, BL = hx('#6a4629'), hx('#331f14'), hx('#97704a'); f, g = bootfield(.345); k = f.mesh(0); k = fewer(k, 3400, lambda p: np.where(g.at(p) < .006, .03, .5), 3.0); cloth_paint(k, f, BT, BD, BL, (hx('#6b5a47'), lambda p: ss(.10, .01, p[:, 2]) * .5), weave=.02); z = k.p[:, 2]; k.c = lerp(k.c, BD * .6, (ss(.022, .010, z) * .85)[:, None]); sm = np.exp(-((k.p[:, 1] - .040) / .004) ** 2) * ss(.05, .09, z); k.c = lerp(k.c, BD, (sm * .7)[:, None]); k.normals(); TT = [k]
    P = np.array([rays(f, V(.096, .016, .328)[None], V(math.sin(a), -math.cos(a), 0)[None], .003, .01, .14)[0] for a in np.linspace(0, 6.283, 21)]); q = strap(P, np.stack([P[:, 0] - .096, P[:, 1] - .016, P[:, 2] * 0], 1), .024, .010, BL * .92, prof=((-1, -.5), (-.9, .6), (0, 1), (.9, .6), (1, -.5)), caps=False); TT.append(q)
    for i, z in enumerate(np.arange(.115, .295, .030)):
        A, B = (rays(f, V(.095, .016, zz)[None], unit(V(dx, -1, 0))[None], .003, .01, .16)[0] for zz, dx in ((z, -.42), (z + .024, .42))); C, D = (rays(f, V(.095, .016, zz)[None], unit(V(dx, -1, 0))[None], .003, .01, .16)[0] for zz, dx in ((z, .42), (z + .024, -.42)))
        for a, b in ((A, B), (C, D)): t = tube([a, (a + b) / 2 + V(0, -.007, 0), b], [.0030, .0030], 5, 4, hx('#cbb78c') * .95); TT.append(t)
    return pair(TT)
@piece
def furBoots():
    """reindeer shoes with a turned-up toe, stuffed with hay, the hair outward, a long woven band round the ankle"""
    R = np.random.RandomState(6); f, g = bootfield(.300, toe=1.0); k = f.mesh(0); k = fewer(k, 2600, lambda p: np.where(g.at(p) < .006, .03, .5), 3.0); k.normals(); t = np.clip(.5 + .9 * (fbm(k.p[:, 0] * 16, k.p[:, 1] * 16, k.p[:, 2] * 12) - .5), 0, 1)[:, None]; k.c = lerp(DEER[0], DEER[1], t); k.c = lerp(k.c, HIDE_ := hx('#5a4231'), (ss(.030, .016, k.p[:, 2]))[:, None]); k.shade(f, .02, (.55, .5, .48), .08); o = Skin(k.p, k.f); o.n, o.c = k.n, k.c
    fu, _ = furred(o, 1100, .030, .0125, DEER, R, lambda P, N: np.stack([P[:, 0] * 0, -ss(.12, .05, P[:, 2]) * 1.4, -ss(.05, .12, P[:, 2]) - .05], 1), lambda p: ss(.022, .04, p[:, 2]) * (g.at(p) > .008) * np.where(np.abs(p[:, 2] - .165) < .030, .03, 1), .26); TT = [k, fu]; BD = weave('zig', ['#8c2f26', '#e3c063', '#2f4a72'], .034)
    for j, z in enumerate((.146, .166, .186)): P = np.array([rays(f, V(.0915, .016, z + .010 * math.sin(a + j))[None], V(math.sin(a), -math.cos(a), 0)[None], .006 + .0008 * j, .01, .14)[0] for a in np.linspace(0, 6.283, 21)]); TT.append(band(P, (0, 0, .021), lambda q: V(q[0] - .0915, q[1] - .016, 0), BD, 2, .005))
    P = np.array([rays(f, V(.095, .016, .296)[None], V(math.sin(a), -math.cos(a), 0)[None], .0, .01, .14)[0] for a in np.linspace(0, 6.283, 21)]); r = lock(P, [.014, .014], [.009, .009], lambda q: V(q[0] - .095, q[1] - .016, 0), 20, .2, 6); r.paint(PALEF[1] * .8); TT.append(r); q, _ = furred(r, 130, .030, .013, PALEF, R, (0, 0, -1), None, .35); TT.append(q); return pair(TT)
def forearm(x0, x1, r0, r1, th, col, cols=22, rows=9, bulge=.004):
    """a sleeve of hide round each forearm"""
    o = []
    for s in (-1, 1):
        A = np.arange(cols) / cols * 2 * np.pi; P = np.zeros((rows, cols, 3))
        for i in range(rows): v = i / (rows - 1); r = lerp(r0, r1, v) + bulge * math.sin(v * math.pi); P[i] = np.stack([np.full(cols, s * lerp(x0, x1, v)), .020 + r * np.sin(A) * 1.0, 1.4175 + r * np.cos(A)], 1)
        q = shell(P, th, col(P)); 
        if ((q.p - V(s * (x0 + x1) / 2, .02, 1.4175)) * V(0, 1, 1) * q.n)[q.outer].sum() < 0: q.f = q.f[:, ::-1]; q.n = -q.n
        o.append((q, P))
    return o
@piece
def bracers():
    """guards of boiled hide on the forearms, tooled with lines, laced beneath"""
    L = []; n_ = lambda P: np.clip(lerp(hx('#6d4327'), hx('#8f623c'), ss(.45, .7, fbm(P[..., 0] * 22, P[..., 1] * 22, P[..., 2] * 22))[..., None]) * (1 - .45 * np.exp(-((np.abs(np.abs(P[..., 0]) - .625) - .062) / .0045) ** 2) - .35 * np.exp(-((np.abs(np.abs(P[..., 0]) - .625) - .052) / .003) ** 2))[..., None], 0, 1)
    for (q, P), s in zip(forearm(.545, .705, .0705, .0595, .004, n_, rows=17), (-1, 1)):
        L.append((q, 'LeftForeArm' if s > 0 else 'RightForeArm'))
        for x in (.552, .698): r = np.interp(x, [.545, .705], [.0715, .0605]); C = np.array([V(s * x, .02 + r * math.sin(a), 1.4175 + r * math.cos(a)) for a in np.linspace(0, 6.283, 23)]); L.append((strap(C, C - V(s * x, .02, 1.4175), .0065, .0045, hx('#452a1a'), caps=False), 'LeftForeArm' if s > 0 else 'RightForeArm'))
        for x in (.585, .625, .665): r = np.interp(x, [.545, .705], [.0715, .0605]) + .004; a = [V(s * (x + dx), .02 + r * math.sin(t), 1.4175 + r * math.cos(t)) for dx, t in ((-.012, 2.75), (0, 3.14), (.012, 3.53))]; L.append((tube(a, [.0028, .0028], 5, 4, hx('#cbb78c')), 'LeftForeArm' if s > 0 else 'RightForeArm'))
        c = V(s * .625, 0, 0); L.append((studs([V(s * x, .02 - np.interp(x, [.545, .705], [.0745, .0635]), 1.4175) for x in (.575, .625, .675)], V(0, -1, 0), .0065, BRONZE, .5, 7), 'LeftForeArm' if s > 0 else 'RightForeArm', GILT))
    return L
@piece
def furCuffs():
    """the turned-out fur of a pair of gloves"""
    R = np.random.RandomState(15); L = []
    for s, b in ((1, 'Left'), (-1, 'Right')):
        for x, r in ((.690, .066), (.716, .060)): C = np.array([V(s * x, .02 + r * math.sin(a), 1.4175 + r * math.cos(a)) for a in np.linspace(0, 6.283, 19)]); k = lock(C, [.018, .018], [.012, .012], lambda q, s=s: V(0, q[1] - .02, q[2] - 1.4175), 18, .2, 6); k.paint(WOLFR[1] * .7); w = {b + 'ForeArm': 1}; L.append((k, (b + 'ForeArm',) if False else ('ForeArm', 'Hand'))); L.append(hairy(k, 130, .036, .015, WOLFR, R, (-s * .8, 0, -.2), ('ForeArm', 'Hand'), None, .5))
    return L
# ---------------------------------------------------------------- hoods and cloaks
HC = V(0, .012, 1.5735); hcm = lambda x, y, z: V(x, y, z) * .0101 + HC
def headroom(f, o, U, reach=.158, floor=1.42, wave=.018, wide=1.22):
    """his head, hair, knot and braid with room, and the shoulders under it, out to `reach` and down to `floor`"""
    f.ell(hcm(0, 1.7, 17.2), V(.1050, .122, .1050) + o); f.ell(hcm(0, 9.6, 18.4), V(.068, .072, .060) + o, .05); f.chain([hcm(0, 5.6, 10), hcm(0, 6.2, 2), hcm(0, 5.8, -5)], [.090 + o, .087 + o, .096 + o], .05, flat=1.20, up=(1, 0, 0)); f.chain([hcm(0, 12.6, 12), hcm(0, 12.2, 3), hcm(0, 12.6, -5)], [.040 + o] * 3, .04)
    G = np.stack(np.broadcast_arrays(*f.grid()[1:]), -1); s = U.at(G.reshape(-1, 3)).reshape(G.shape[:3]) + .006 - o; r = np.sqrt((G[..., 0] / wide) ** 2 + (G[..., 1] - .025) ** 2); s = np.maximum(s, np.maximum(r - reach - wave * np.sin(np.arctan2(G[..., 0], G[..., 1]) * 6 + 1), floor - G[..., 2])); f.d = smin(f.d, s.astype(F), .035).astype(F); return f
def hoodgoes(p):
    z = p[:, 2]; e = ss(.075, .125, np.abs(p[:, 0]) + .3 * np.maximum(0, 1.48 - z)) * ss(1.590, 1.545, z); h = ss(1.500, 1.585, z) * (1 - e); lo_ = 1 - h; nk = lo_ * ss(1.455, 1.520, z) * .55 * (1 - e); n_, W_ = weights(p - V(0, 0, .030)); o = {a: W_[i] * (lo_ - nk) * e for i, a in enumerate(n_)}
    for a, w in (('Head', h), ('Neck', nk), ('Spine2', (lo_ - nk) * (1 - e))): o['mixamorig:' + a] = o.get('mixamorig:' + a, 0) + w
    return o
EDGE_Z = [-14, -8, 0, 6, 12, 17, 20.0, 22]; EDGE_Y = [-1.5, -2.6, -4.0, -4.6, -5.4, -7.2, -9.0, -16]
def hooded(oo, oi, reach, floor, wave, tris, wide=1.22, more=None, top=21.4):
    U = fields((man_body, .046, dict(r=(.094, .090, .076)))); lo, hi = (-.33, -.25, floor - .06), (.33, .31, 1.93); vx = .0068; f = headroom(Field(lo, hi, vx), oo, U, reach, floor, wave, wide); g = headroom(Field(lo, hi, vx), oi, U, reach + .05, floor - .1, 0, wide); X, Y, Z = f.grid()[1:]
    if more: more(f, X, Y, Z)
    f.d = np.maximum(f.d, -g.d); zz = ((Z - HC[2]) / .0101); edge = np.interp(zz.ravel(), EDGE_Z, EDGE_Y).reshape(Z.shape) * .0101 + HC[1]; wd = np.interp(zz.ravel(), [-14, -8, -2, 6, 16, 20, 22], [2.0, 5.5, 9.6, 11.5, 11.5, 9.5, 7]).reshape(Z.shape) * .0101
    f.d = np.maximum(f.d, -np.maximum(np.maximum(Y - edge, np.abs(X) - wd), np.maximum(Z - (HC[2] + .0101 * (top - .035 * (np.abs(X) / .0101) ** 2)), HC[2] - .0101 * 9 - Z))).astype(F); k = whole(f.mesh(0)); inside = lambda p: g.at(p) < .0060; k = fewer(k, tris, lambda p: np.where(inside(p), .06, .5), 2.5); k.normals(); return k, f, g, inside(k.p)
def lip(f, n=15, off=-.004):
    """points round a hood's opening"""
    ring_ = []
    for s in (1, -1): Zc = np.linspace(-7.0, 18.5, n); y = np.interp(Zc, EDGE_Z, EDGE_Y); ring_.append([rays(f, V(0, HC[1] + yy * .0101 + .008, HC[2] + zz * .0101)[None], V(s, 0, 0)[None], off, .03, .25)[0] for zz, yy in zip(Zc, y)])
    top = [rays(f, V(x, -.02, HC[2] + .0101 * 16)[None], V(0, -.80, .60)[None], off, .02, .25)[0] for x in np.linspace(.055, -.055, 7)]; E = np.array(ring_[0] + top + ring_[1][::-1])
    for _ in range(2): E = np.stack([np.convolve(np.pad(E[:, a], 1, 'edge'), [.25, .5, .25], 'valid') for a in range(3)], 1)
    return E
def down(p):
    """how a hood goes that lies on his shoulders: its cape with them, the folds and what hangs behind with his back, a little with the neck, and never with the head"""
    x, y, z = np.abs(p[:, 0]), p[:, 1], p[:, 2]; e = ss(.100, .155, x + .3 * np.maximum(0, 1.46 - z)) * (1 - ss(.08, .13, y) * ss(.130, .090, x)); nk = ss(1.530, 1.600, z) * .30 * (1 - e); n_, W_ = weights(p - V(0, 0, .030)); o = {a: W_[i] * e for i, a in enumerate(n_)}
    for a, w in (('Neck', nk), ('Spine2', 1 - e - nk)): o['mixamorig:' + a] = o.get('mixamorig:' + a, 0) + w
    return o
@piece
def woolHood():
    """a plain hood of wool worn down (Robin, 2026-12-29: "more discreet and basic. And be down so you can see his head/hair"): two soft folds round the neck, the hood itself fallen open behind, short, with a blunt end.
    _cape is its narrow cape over the shoulders, a mesh of its own: under a cloak it is not seen and not drawn"""
    U = fields((man_body, .022, dict(r=(.074, .072, .062)))); lo, hi = (-.27, -.20, 1.26), (.27, .27, 1.68); vx = .0050; zs = np.arange(1.70, 1.25, -.002)
    def lie(x, y): v = U.at(np.stack([zs * 0 + x, zs * 0 + y, zs], 1)); return zs[np.argmax(v < 0)]      # how high his shoulders are there
    f = Field(lo, hi, vx); A = np.linspace(0, 2 * np.pi, 41)
    for i, (x, y0, y1, r, up, k) in enumerate(((.106, -.084, .104, (.017, .024, .031), .45, 0), (.079, -.060, .080, (.016, .018, .021), 1.1, .010))):       # two soft rolls, the inner on the outer
        C = (1 - np.cos(A)) / 2; R_ = np.interp(C, [0, .5, 1], r); X_, Y_ = x * (1 + .04 * np.sin(3 * A + 2 * i)) * np.sin(A), lerp(y0, y1, C); Z_ = np.array([lie(a, b) for a, b in zip(X_, Y_)]) + R_ * up
        for _ in range(3): Z_[1:-1] = (Z_[:-2] + 2 * Z_[1:-1] + Z_[2:]) / 4
        g = Field(lo, hi, vx); g.chain(list(np.stack([X_, Y_, Z_], 1)), list(R_), .004); f.d = smin(f.d, g.d, k).astype(F) if i else g.d
    f.chain([(0, .104, 1.540), (.003, .138, 1.482), (.007, .156, 1.424), (.010, .160, 1.386)], [.036, .034, .029, .019], .030, flat=2.75, up=(1, 0, 0))
    f.ell((0, .076, 1.602), (.070, .054, .066), .012, cut=True)
    bh = lambda Y: ss(.085, .135, Y); f.push(lambda X, Y, Z: bh(Y) * ss(.105, .050, np.abs(X)) * (.0050 * np.sin((Z - 5.5 * X * X + .25 * X) * 118 + 3.2 * noise(X * 7, Y * 5, Z * 5)) + .0022 * np.sin((Z - 4 * X * X - .5 * X) * 210 + 3 * noise(X * 11 + 3, Y * 7, Z * 8))) * ss(1.365, 1.40, Z) * ss(1.600, 1.560, Z))
    f.push(lambda X, Y, Z: (1 - bh(Y)) * .0036 * np.sin(np.arctan2(X, Y - .02) * 8 + Z * 70 + 4 * noise(X * 7, Y * 7, Z * 6))); f.smooth(1)
    G = np.stack(np.broadcast_arrays(*f.grid()[1:]), -1); u = U.at(G.reshape(-1, 3)).reshape(G.shape[:3]).astype(F); f.d = np.maximum(f.d, -(u - .002)).astype(F)
    k = whole(f.mesh(0)); k = fewer(k, 5200, lambda p: .5 - .4 * (U.at(p) < .006), 2.0); dyed(k, f, None); x, y, z = k.p.T; k.c = k.c * (1 - .42 * ss(.050, .018, np.hypot(x / 1.7, (y - .104))) * ss(1.60, 1.575, z))[:, None]
    # the cape: a hand's breadth over the shoulders, its hem turned and sewn
    X, Y, Z = G[..., 0], G[..., 1], G[..., 2]; w = .0042 * np.sin(np.arctan2(X, Y - .02) * 11 + 4 * noise(X * 6, Y * 6)) * ss(1.52, 1.44, Z); q = Field(lo, hi, vx)
    hem = lambda X, Y, Z: np.sqrt((X / 1.12) ** 2 + (Y - .012) ** 2 + (Z - 1.560) ** 2) - .184 - .008 * ss(0, .1, Y) - .004 * np.sin(np.arctan2(X, Y - .02) * 5 + 1)
    q.d = np.maximum(np.maximum(u - .012 - .004 * ss(0, -.08, Y) - w, -(u - .002)), np.maximum(hem(X, Y, Z), np.maximum(Z - 1.62, .082 - np.sqrt(X * X + (Y - .014) ** 2)))).astype(F); q.smooth(1); c = whole(q.mesh(0)); c = fewer(c, 3400, lambda p: .5 - .4 * (U.at(p) < .006), 2.0); dyed(c, q, None); c.c = c.c * (1 - .30 * np.exp(-((hem(*c.p.T) + .012) / .0035) ** 2))[:, None]
    return {'': [(k, down)], '_cape': [(c, down)]}
def lowered(M, body, off, arm, k=.055):
    """his shoulders and his breast with the arms down (M from drape.arms_down()): what a hood's cape lies on. arm: how thick the sleeve is at the shoulder, the elbow and the wrist"""
    u = Field((-.44, -.34, 1.04), (.44, .38, 1.66), .0068); body(u, off, .42, 0)
    for s, n in ((1, 'Left'), (-1, 'Right')): j = [(M[n + b] @ np.append(mir(J[q], s), 1))[:3] for b, q in (('Arm', 'sh'), ('Arm', 'el'), ('ForeArm', 'wr'))]; u.chain(j, list(arm), k)
    return u
def leans(M, name, file='people'):
    """how cloth goes that lies on a garment with the arms down: every point with what is under it there, evened out over a hand's breadth, so that a cape lifts with an arm and does not break at it"""
    import mend, drape; g = mend.Figure(os.path.join(HERE, '../../game/models/%s.glb' % file)); A, N = mend.arrays(g, name); P = A['POSITION'].astype(float); P = np.stack([P[:, 0], -P[:, 2], P[:, 1]], 1); w = A['WEIGHTS_0'].astype(float); w /= w.sum(1, keepdims=True); W = {}
    for k in range(4):
        for q in np.unique(A['JOINTS_0'][:, k]): m = A['JOINTS_0'][:, k] == q; W.setdefault(N[q], np.zeros(len(P)))[m] += w[m, k]
    X = drape.posed(P, W, M); up = X[:, 2] > 1.10; X = X[up]; names = [n for n in W if n.replace('mixamorig:', '') in ('Spine2', 'Neck', 'LeftShoulder', 'RightShoulder', 'LeftArm', 'RightArm')]; V_ = np.stack([W[n][up] for n in names], 1); V_[V_.sum(1) < .3, 0] += 1e-6
    def f(p, soft=.034):
        o = np.zeros((len(p), len(names)))
        for a in range(0, len(p), 400): d = ((p[a:a + 400, None] - X[None]) ** 2).sum(2); d -= d.min(1, keepdims=True); o[a:a + 400] = np.exp(-d / (2 * soft * soft)) @ V_
        return dict(zip(['mixamorig:' + n.replace('mixamorig:', '') for n in names], (o / o.sum(1, keepdims=True)).T))
    return f
def gugel(body, off, arm, on, reach, chin, tris, lay=lambda r: .012 + .010 * ss(.17, .11, r), over=(), wide=1.20, brow=21.0, deep=1.0, back=.014):
    """a hood with its cape, drawn up. Cut as it is worn, over arms that hang (cut over arms held out its cape stood off the shoulders like a board, with a hole over each arm, and its corners stuck out: Norman's
    women in the rain, 2026-12-31), then taken back to where the bones expect it. reach: how long the cape is from the neck; chin: how far under the face it is closed, centimetres; lay: how high it lies over
    the body, by how far from the neck; over: what lies under it besides (brooches), (place, half sizes); deep: how deep its folds are; back: so much more room behind the shoulders, where a sleeve came through as the arms go back under a yoke or swing"""
    import drape; M = drape.arms_down(); U = lowered(M, body, off, arm); vx = .0066; lo, hi = (-.43, -.31, 1.10), (.43, .35, 1.93); C = V(0, .012, 1.530)
    for c, r in over: U.ell(V(*c), r, .075)
    far = lambda X, Y, Z: np.sqrt((X / wide) ** 2 + (Y - .012) ** 2 + (Z - C[2]) ** 2)
    hem = lambda X, Y, Z: far(X, Y, Z) - reach - .010 * ss(0, .12, Y) - .006 * np.sin(np.arctan2(X, Y - .012) * 5 + 1.3)
    def pleats(X, Y, Z):      # 0 in the bottom of a fold, 1 on its back: they run out from the neck, none like the next
        a = np.arctan2(X / wide, Y - .012); a = a + .10 * np.sin(a * 3 + .8) + .22 * noise(X * 4 + 3, Y * 4, Z * 2.5); return np.clip(.68 * np.abs(np.sin(a * 6 + .6)) ** .8 + .32 * np.abs(np.sin(a * 9 + 2.1)) ** .8, 0, 1)
    lies_ = lambda X, Y, Z: ss(.12, reach * .85, far(X, Y, Z)) * ss(1.54, 1.46, Z)
    def fold(X, Y, Z): free = ss(.24, .12, np.abs(X)); return (pleats(X, Y, Z) * (.010 + .008 * free) * lies_(X, Y, Z) + .0036 * np.sin(Z * 78 + 6 * noise(X * 8, Y * 8, Z * 4)) * ss(1.635, 1.57, Z) * ss(1.42, 1.49, Z)) * deep      # deeper toward the hem, most where it hangs free before and behind; and a few lie round the neck
    def shell(o, inner):
        f = Field(lo, hi, vx); f.ell(hcm(0, 1.7, 17.2), V(.1050, .118, .1050) + o); f.ell(hcm(0, 9.0, 18.0), V(.066, .068, .060) + o, .05); f.chain([hcm(0, 5.2, 10), hcm(0, 5.4, 2), hcm(0, 4.6, -5)], [.088 + o, .080 + o, .086 + o], .05, flat=1.16, up=(1, 0, 0)); f.chain([hcm(0, 11.4, 12), hcm(0, 10.6, 3), hcm(0, 10.8, -5)], [.036 + o] * 3, .045)
        if not inner: f.chain([hcm(0, 10.6, 24.0), hcm(0, 16.4, 20.6), hcm(0, 19.0, 12), hcm(0, 19.0, 1), hcm(0, 17.6, -9)], [.046 + o * .5, .032 + o * .4, .022 + o * .3, .017 + o * .3, .012 + o * .3], .045)      # its long tail, and no hollow in that: it tore
        G = np.stack(np.broadcast_arrays(*f.grid()[1:]), -1); X, Y, Z = G[..., 0], G[..., 1], G[..., 2]; r = far(X, Y, Z); q = U.at(G.reshape(-1, 3)).reshape(G.shape[:3]) - lay(r) - back * ss(-.02, .05, Y) * ss(.09, .17, np.abs(X)) * ss(1.485, 1.43, Z)
        if inner: q = np.maximum(q + .017 + .010 * ss(reach - .015, reach - .07, r), hem(X, Y, Z) - .06)      # thin at the hem, and well inside where nobody sees it
        else: q = np.maximum(q, hem(X, Y, Z))
        f.d = smin(f.d, np.maximum(q, Z - 1.60).astype(F), .040).astype(F); f.push(fold); return f
    f = shell(.017, False); g = shell(-.001, True); f.smooth(1); X, Y, Z = f.grid()[1:]; f.d = np.maximum(f.d, -g.d)
    zz = (Z - HC[2]) / .0101; edge = np.interp(zz.ravel(), EDGE_Z, EDGE_Y).reshape(Z.shape) * .0101 + HC[1]; mid = (brow - chin) / 2; r = (brow + chin) / 2; face = (np.sqrt((np.abs(X) / (.0101 * 11.2)) ** 2.4 + (np.abs(zz - mid) / r) ** 2.4 + 1e-9) ** (1 / 1.2) - 1) * .09      # round the face: no square corner anywhere
    gone = np.maximum(Y - np.maximum(edge, HC[1] - .050 * ss(-4, -9, zz)), face); f.d = np.maximum(f.d, -gone).astype(F); k = whole(f.mesh(0)); k = fewer(k, tris, lambda p: np.where(g.at(p) < .005, .05, .5), 2.5); k.normals(); inn = g.at(k.p) < .005; dyed(k, f, None)
    k.c = k.c * np.where(inn, .55, 1)[:, None] * (1 - .28 * np.exp(-((hem(*k.p.T) + .011) / .0035) ** 2) * (k.p[:, 2] < 1.50))[:, None] * (1 - .34 * min(deep, 1) * lies_(*k.p.T) * (1 - ss(.10, .62, pleats(*k.p.T))))[:, None]
    # the hem round the face, one band all the way: through the corners the opening left
    q = Field(lo, hi, vx); q.d = np.broadcast_to(gone, q.d.shape).astype(F).copy(); near_ = k.p[(np.abs(q.at(k.p)) < .0045) & (k.p[:, 1] < .02)]; a = np.arctan2(near_[:, 0], (near_[:, 2] - HC[2]) - mid * .0101); n = 56; E = []
    for i in range(n): d = np.abs((a - (i / n * 2 * np.pi - np.pi) + np.pi) % (2 * np.pi) - np.pi); w = np.exp(-(d / .07) ** 2); E.append((near_ * w[:, None]).sum(0) / w.sum())
    E = np.array(E)
    for _ in range(3): E = (np.roll(E, 1, 0) + 2 * E + np.roll(E, -1, 0)) / 4
    E = np.concatenate([E, E[:2]]); t = lock(E + V(0, -.0015, 0), [.0095] * 3, [.0078] * 3, lambda p: V(p[0], -.06, .02), 60, .1, 6); t.paint(hx('#6b4a32'))
    lies = leans(M, *on)
    def goes(p):
        z = p[:, 2]; by = ss(.165, .100, np.abs(p[:, 0])); h = ss(1.500, 1.590, z) * np.maximum(by, ss(1.585, 1.62, z)); nk = (1 - h) * ss(1.440, 1.525, z) * .55 * by; o = {a: w * (1 - h - nk) for a, w in lies(p).items()}
        ribs = .9 * ss(.210, .150, np.abs(p[:, 0])) * ss(1.47, 1.38, z)      # what hangs before and behind his ribs stays there as the arm swings
        for a in [n for n in o if n.endswith('Arm')]: o['mixamorig:Spine2'] = o['mixamorig:Spine2'] + o[a] * ribs; o[a] = o[a] * (1 - ribs)
        for a, w in (('Head', h), ('Neck', nk)): o['mixamorig:' + a] = o.get('mixamorig:' + a, 0) + w
        n_ = list(o); W = np.stack([o[a] for a in n_], 1); W[W < np.sort(W, 1)[:, -4:-3]] = 0; W /= W.sum(1, keepdims=True); return dict(zip(n_, W.T))      # four bones to a corner, as in the file: else it would not come back to where it was cut
    o = []
    for m in (k, t): W = goes(m.p); m.p = drape.unposed(m.p, W, M); m.normals(); o.append((m, W))
    return {'': [o[0]], '_trim': [o[1]]}
@piece
def woolHoodUp():
    """the same worn up, with a long tail and its cape over the shoulders: those who stand watch in the night, the north's people in the snow, the villages' men in the rain; over a thick coat the game swells it. Open below the chin, where a beard goes"""
    return gugel(man_body, .031, (.081, .071, .069), ('gambeson',), .300, 7.0, 8000)
@piece
def woolHoodUpF():
    """and cut closer, for a woman's shoulders and an old man's gown; closed under the chin, and it goes over her brooches"""
    return gugel(woman_body, .026, (.066, .058, .055), ('dress_shift',), .285, 4.6, 7600, over=[((0, -.070, 1.340), (.170, .062, .105))])
@piece
def woolHoodUpC():
    """and for who wears a cloak: that is pinned over it, so its cape is short and lies close, and all one sees is what stands up out of the cloak's neck"""
    return gugel(man_body, .040, (.090, .080, .078), ('tunicA',), .175, 6.0, 6400, lay=lambda r: .002 - .015 * ss(.105, .150, r), deep=.25, back=0)
@piece
def reindeerHood():
    """a deep hood of reindeer, a ruff of wolf round the face"""
    R = np.random.RandomState(17); k, f, g, inn = hooded(.020, .004, .172, 1.390, .012, 6600, 1.20); n = np.clip(.5 + .9 * (fbm(k.p[:, 0] * 11, k.p[:, 1] * 11, k.p[:, 2] * 9) - .5), 0, 1)[:, None]; k.c = np.where(inn[:, None], hx('#80654b') * .75, lerp(DEER[0], DEER[1], n)); k.shade(f, .03, (.52, .48, .48), .08); L = [(k, hoodgoes)]; o = Skin(k.p, k.f[~inn[k.f].any(1)]); o.n, o.c = k.n, k.c
    way = lambda P, N: np.stack([P[:, 0] * 1.2, np.where(P[:, 2] > 1.68, .8, (P[:, 1] - .03) * 3), np.where(P[:, 2] > 1.68, .1 - 1.1 * ss(0, .13, P[:, 1]), -1)], 1); L.append(hairy(o, 2100, .040, .0145, DEER, R, way, hoodgoes, lambda p: ss(-.100, -.080, p[:, 1]) + .4, .26)); E = lip(f, off=.004); O_ = lambda p: V(p[0], -.07, .02); r = lock(E, [.024, .030, .024], [.018, .022, .018], O_, 52, .2, 6); r.paint(WOLFR[1] * .7); L.append((r, hoodgoes)); out = lambda P, N: np.stack([P[:, 0] * 1.35, np.full(len(P), -.030), (P[:, 2] - 1.70) * 1.25], 1); rim_ = lambda p: (np.einsum('ij,ij->i', p - E[np.argmin(((p[:, None] - E[None]) ** 2).sum(2), 1)], p * V(1, 0, 1) - V(0, 0, 1.70)) > -.0002) * 1.0; L.append(hairy(r, 760, .062, .016, WOLFR, R, out, hoodgoes, rim_, .22, None, 1.0)); return L
@piece
def woolCloak():
    """the wool cloak, cut wide enough for a coat of mail"""
    people.under = lambda: fields((man_body, .050, dict(r=(.096, .092, .078)))); people.armed = armed2; r = people.M['cloak'](); return r
def armed2(M):
    u = Field((-.62, -.36, .40), (.62, .40, 1.64), .0075); man_body(u, .050, .42, 0)
    for s, n in ((1, 'Left'), (-1, 'Right')): j = [(M[n + b] @ np.append(mir(J[q], s), 1))[:3] for b, q in (('Arm', 'sh'), ('Arm', 'el'), ('ForeArm', 'wr'))]; u.chain(j, [.092, .088, .084], .05)
    return u
@piece
def jarlCloak():
    """the jarl's: heavy wool dyed blue-black, bands of gold, a collar of marten, a great brooch"""
    R = np.random.RandomState(27); r = woolCloak(); L = []
    for q, w in r['']: q.c = np.clip(q.c[:, :3] * hx('#3c4a63') * 1.12, 0, 1); L.append((q, w))
    for q, w in r['_trim']: L.append((q, w))
    U = fields((man_body, .066, dict(r=(.096, .092, .078)))); P = []
    for a in np.linspace(.30, 6.283 - .30, 46): fr = ss(1.1, .25, min(a, 6.283 - a)); d = V(math.sin(a), -math.cos(a), 0) * V(lerp(1.25, .85, fr), 1, 0); q = V(0, .016, 0) + d * lerp(.108, .100, fr); zs = np.arange(1.62, 1.18, -.002); v = U.at(np.stack([zs * 0 + q[0], zs * 0 + q[1], zs], 1)); j = np.nonzero(v < 0)[0]; P.append(V(q[0], q[1], zs[j[0]] + .008 if len(j) else 1.42))
    P = np.array(P); P[:, 2] = np.convolve(np.pad(P[:, 2], 2, 'edge'), [.1, .2, .4, .2, .1], 'valid'); MT = (hx('#2a1a12'), hx('#5b3a24'), hx('#9a6b43')); c = lock(P, [.040, .062, .062, .040], [.022, .028, .028, .022], lambda p: V(p[0], p[1] - .016, .11), 60, .2, 7); c.paint(MT[1] * .7); w = lambda p: people.chained(p); L.append((c, w)); L.append(hairy(c, 900, .052, .018, MT, R, lambda P, N: np.stack([P[:, 0], P[:, 1] - .016, P[:, 0] * 0 - .07], 1), w, None, .32, None, 1.0)); return L
# ---------------------------------------------------------------- what lies over one who sleeps
LAIN = ('Hips', 'Spine', 'Spine1', 'Spine2', 'Neck', 'Head', 'Shoulder', 'Arm', 'ForeArm', 'Hand', 'UpLeg', 'Leg', 'Foot', 'ToeBase'); COVER_HEM = 1.335      # game/src/bedclothes.gd knows the hem too
def abed(p):
    """a cover goes with his hips and his chest and with no limb: so it is the longer or the shorter as he is (a child's bones are of other lengths), it lifts as he breathes, and never bends with a knee"""
    z = p[:, 2]; a, b, c = ss(1.00, 1.10, z), ss(1.10, 1.22, z), ss(1.24, 1.36, z); return {'mixamorig:Hips': 1 - a, 'mixamorig:Spine': a * (1 - b), 'mixamorig:Spine1': a * b * (1 - c), 'mixamorig:Spine2': a * b * c}
def lain(name, M):
    """a garment of the people's as one has it who lies (the movement `lie`): across him, along him, how high over his back"""
    import mend; g = mend.Figure(os.path.join(HERE, '../../game/models/people.glb')); A, J = mend.arrays(g, name); P = A['POSITION'].astype(float); P = np.stack([P[:, 0], -P[:, 2], P[:, 1]], 1); w = A['WEIGHTS_0'].astype(float); w /= w.sum(1, keepdims=True); W = {}
    for k in range(4):
        for j in np.unique(A['JOINTS_0'][:, k]): m = A['JOINTS_0'][:, k] == j; W.setdefault(J[j], np.zeros(len(P)))[m] += w[m, k]
    import drape; X = drape.posed(P, W, M); return np.stack([X[:, 0], X[:, 2], -X[:, 1]], 1)
class Lies:
    """how high a cloth lies over him, on a net of a centimetre: it rests on what is highest (his hand on his belly, his knees, his feet) and hangs from one to the next. loose: how far over his body; slack: how much it sinks between"""
    def __init__(o, loose, slack, half=.332, foot=-.075, seed=3, folds=.010):
        import drape; o.M = drape.arms_down(clip='lie', only=LAIN); h = .01; o.h, o.x, o.y = h, np.arange(-.40, .401, h), np.arange(-.13, 1.421, h); U = np.full((len(o.y), len(o.x)), -.12); o.half, o.foot = half, foot
        for n, low in (('trousers', -1), ('boots', -1), ('arms', -1), ('tunicA', .90)):
            q = lain(n, o.M); q = q[q[:, 1] > low]; i, j = np.round((q[:, 1] - o.y[0]) / h).astype(int), np.round((q[:, 0] - o.x[0]) / h).astype(int); k = (i >= 0) & (i < len(o.y)) & (j >= 0) & (j < len(o.x)); np.maximum.at(U, (i[k], j[k]), q[k, 2])
        X, Y = np.meshgrid(o.x, o.y); U = np.maximum(U, .150 * np.exp(-(((np.abs(X) - .105) / .060) ** 2 + ((Y - .045) / .075) ** 2) ** 1.5) - .03)      # his feet stand up under it
        for r in range(3): U = np.maximum(U, .25 * (np.roll(U, 1, 0) + np.roll(U, -1, 0) + np.roll(U, 1, 1) + np.roll(U, -1, 1)))
        U = U + loose; Z = np.maximum(U, .10); edge = (np.abs(X) > half - .012) | (Y < foot + .012); low = -.035 + .02 * noise(Y * 5 + seed, X * 5)
        for r in range(1500): Z = np.maximum(U, .25 * (np.roll(Z, 1, 0) + np.roll(Z, -1, 0) + np.roll(Z, 1, 1) + np.roll(Z, -1, 1)) - slack * h * h); Z = np.where(edge, low, Z); Z[-1] = Z[-2]
        for r in range(2): Z = .5 * Z + .125 * (np.roll(Z, 1, 0) + np.roll(Z, -1, 0) + np.roll(Z, 1, 1) + np.roll(Z, -1, 1))
        # folds: they run from what holds the cloth up down to the bed, and across where it was drawn over him
        a = np.arctan2(X, .30 + np.abs(Y - .60) * .4); f = noise(Y * 9 + 1.6 * X + seed, a * 1.5, 2) - .5 + .6 * (noise(X * 4 + 5, Y * 15 + 2 * np.abs(X), seed) - .5); Z = Z + folds * 1.6 * f * ss(.0, .16, np.abs(X)) * ss(COVER_HEM + .02, COVER_HEM - .20, Y) + folds * .5 * (noise(X * 7, Y * 5, seed + 4) - .5); o.Z = Z
    def at(o, x, y): return o._get(o.Z, x, y)
    def _get(o, Z, x, y):
        u, v = np.clip((np.asarray(x) - o.x[0]) / o.h, 0, len(o.x) - 1.001), np.clip((np.asarray(y) - o.y[0]) / o.h, 0, len(o.y) - 1.001); i, j = v.astype(int), u.astype(int); a, b = v - i, u - j; return lerp(lerp(Z[i, j], Z[i, j + 1], b), lerp(Z[i + 1, j], Z[i + 1, j + 1], b), a)
    def net(o, rows, cols, fall=.215, low=-.235, seed=1, wavy=.012, hem=None):
        """the cloth itself: laid over him, and down over the sides and the foot of what he lies on"""
        S, T = np.linspace(-1, 1, cols), np.linspace(0, 1, rows); s = np.sign(S) * (.55 * np.abs(S) + .45 * np.abs(S) ** 1.0) * (o.half + fall); top = hem or (lambda x: COVER_HEM - .035 * (np.abs(x) / o.half) ** 2 + .010 * (noise(x * 9, seed) - .5)); t = lerp(o.foot - fall, 1.0, T); X, Q = np.meshgrid(s, t); Y = np.where(Q > .5, lerp(.5, top(np.clip(X, -o.half, o.half)), (Q - .5) / .5), Q)
        ex, ey = np.maximum(0, np.abs(X) - o.half), np.maximum(0, o.foot - Y); d = np.maximum(ex, ey); x, y = np.clip(X, -o.half, o.half), np.maximum(Y, o.foot); z = o.at(x, y); k = np.clip(d / fall, 0, 1); way = noise(Y * 11 + seed, X * 11, 7) - .5
        z = lerp(z, low + .05 * (noise(X * 5, Y * 5, seed) - .5) + .035 * ss(1.15, 1.32, Y), k); out = .088 * np.sin(np.minimum(k * 1.7, 1) * np.pi / 2) + wavy * 2.4 * way * k; x = x + np.sign(X) * np.where(ex > 0, out, 0) + np.sign(X) * .22 * np.minimum(ex, ey); y = y - np.where(ey > 0, out, 0) - .22 * np.minimum(ex, ey); return np.stack([x, -z, y], 2), X, Y
    def rest(o, s): import drape; s.p = drape.unposed(s.p, abed(s.p), o.M); return s
WOVEN, UNDYED, HAIRY = .985, .965, .945      # a coarse wool, its threads drawn by the shader where the eye is near
def cloth(P, th, C):
    N = np.cross(np.gradient(P, axis=1), np.gradient(P, axis=0)); N /= np.linalg.norm(N, axis=2, keepdims=True) + 1e-12; k = slab(P, th, C.reshape(-1, 3), N=N * np.sign((N * V(0, -1, 0)).sum() or 1)); inn = ~k.outer; k.f = k.f[~(inn[k.f].all(1) & (k.p[k.f][:, :, 2].max(1) < 1.13))]; return k      # nobody sees its under side but at the hem
@piece
def coverWool():
    """a blanket of wool that lies over whoever sleeps with nothing over him (Angus, GD, 2027-01-01): from his chest over his feet, turned down at the top, down over the sides of the bed. Pale, for the game dyes it (Cover in game/src/bedclothes.gd)"""
    o = Lies(.016, .9, seed=3, folds=.011); P, X, Y = o.net(52, 38, seed=1); base, pale = hx('#efe8da'), hx('#d8ccb2')
    C = np.broadcast_to(base, P.shape).copy()
    C = C * (.86 + .22 * fbm(P[..., 0] * 9, P[..., 2] * 9, P[..., 1] * 6))[..., None]; k = cloth(P, .010, C); L = [(o.rest(k), abed, WOVEN)]
    # the edge turned back over itself: its other side is paler
    T, S = np.linspace(0, 1, 9), np.linspace(-1, 1, 40); x = S * (o.half + .020); top = lambda x: COVER_HEM - .035 * (np.abs(x) / o.half) ** 2 + .010 * (noise(x * 9, 1) - .5); wide = .085 + .018 * noise(x * 6, 4); R = np.zeros((9, 40, 3))
    for i, t in enumerate(T):
        y = top(x) + .012 * math.sin(min(t / .25, 1) * math.pi) - wide * max(0, (t - .12) / .88); z = o.at(x, np.minimum(y, top(x))) + lerp(-.012, .017, ss(0, .25, t)) + .005 * (noise(x * 14, t * 3 + 2) - .5) - .055 * ss(.90, 1, np.abs(S)); R[i] = np.stack([x, -z, y], 1)
    C = np.broadcast_to(pale, R.shape) * (.90 + .16 * fbm(R[..., 0] * 9, R[..., 2] * 9, 3.0))[..., None]; C[-2:] *= .80; b = cloth(R, .009, C); L.append((o.rest(b), abed, UNDYED)); return L
@piece
def coverFell():
    """the same of skins sewn together, the hair outward and down toward his feet. Pale, for the game gives it the colour of a sheep, a wolf or a bear"""
    G = np.random.RandomState(41); o = Lies(.018, .8, seed=8, folds=.006); hem = lambda x: COVER_HEM - .030 * (np.abs(x) / o.half) ** 2 + .035 * (noise(x * 5, 9) - .5); P, X, Y = o.net(46, 36, seed=5, wavy=.008, hem=hem); C = np.broadcast_to(hx('#a59a88'), P.shape) * (.70 + .30 * fbm(P[..., 0] * 8, P[..., 2] * 8, 1.0))[..., None]; k = cloth(P, .012, C)
    outer = k.outer; s = Skin(k.p, k.f[outer[k.f].all(1)]); s.n = k.n; s.c = k.c; TW = (hx('#a0968a'), hx('#c9bfae'), hx('#f1e9da')); way = lambda p, n: np.stack([p[:, 0] * .9 + .25 * (noise(p[:, 0] * 4, p[:, 2] * 4, 3) - .5), n[:, 1] * 0 + .35 * (np.abs(p[:, 0]) > o.half), np.full(len(p), -1.0)], 1); q, i = furred(s, 1700, .078, .021, TW, G, way, None, .17); w = abed(k.p); L = [(o.rest(k), abed, HAIRY)]; import drape; W = rooted(i, {a: v[i] for a, v in w.items()}); q.p = drape.unposed(q.p, W, o.M); L.append((q, W)); return L
COATS[:] = [n + t for n in ('paddedCoat', 'lamellarCoat', 'mailShirt', 'mailCoat', 'jarlCoat', 'reindeerCoat', 'trollCoat') for t in ('',)]
if __name__ == '__main__':
    A_ = sys.argv[sys.argv.index('--') + 1:]; people_kit.CACHE = CACHE; os.makedirs(CACHE, exist_ok=True)
    if A_[0] == 'rig': do_rig()
    elif A_[0] == 'part':
        import time
        for n in A_[1:]:
            t0 = time.time(); r = PIECES[n]()
            for k, L in (r.items() if isinstance(r, dict) else [('', r)]):
                o = []
                for t in L:
                    q = t[0]; q.n is None and q.normals(); q.c = np.hstack([q.c[:, :3], np.full((len(q.c), 1), t[2] if len(t) > 2 else 1.0)]); o.append((q, t[1]))
                keepon(n + k, o)
            print(n, round(time.time() - t0, 1), 's', flush=True)
    elif A_[0] == 'join':
        do_join(A_[1], A_[2:] or list(PIECES), False); import mend; mend.COATS[:] = COATS; g = mend.Figure(A_[1]); mend.lap(g); g.save()

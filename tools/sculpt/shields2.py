"""blender -b --factory-startup -P tools/sculpt/shields2.py -- <work>/shields2 : painted round shields in ten patterns (Robin, 2026-12-29: "Make new armor and weapons"), the iron that is bound round one (`shieldIron`, laid
over any of them), and the north's, of reindeer hide. The boards, the boss and the back are ch1gear.py's; a pattern is painted on in flat fields with clean edges that follow the boards and are worn with them.
Face toward +z, the hand at 0 (z up here is out of the shield)."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ch1kit as KIT
from ch1kit import *
from mathutils.geometry import delaunay_2d_cdt
from mathutils import Vector as Vc
G = borrow('ch1gear', KIT, ['H', 'peg', 'haft', 'lash', 'grip', 'CORD', 'nz', 'lathed', 'HIDE', 'iron', 'rs', 'RD', 'nrm2', 'DET', 'shield', 'painted', 'ring', 'tuft'])
O = Set(sys.argv[sys.argv.index('--') + 1]); RD, iron, lathed = G.RD, G.iron, G.lathed; TAU = 6.283185
RED, CREAM, BLUE, YEL, BLK, GREEN, RUST_, GREY = (hx(c) for c in ('#a13a2c', '#e6dabf', '#33607f', '#d39c3a', '#302c2c', '#5b7440', '#8a4a30', '#9aa0a0'))
XS = np.linspace(-RD, RD, 9); FAR = False
def clip(poly, i):
    """the part of a field that lies on board i"""
    a, b = XS[i] + .0024, XS[i + 1] - .0024
    for lim, sg in ((a, 1), (b, -1)):
        o = []; n = len(poly)
        for k in range(n):
            p, q = poly[k], poly[(k + 1) % n]; u, v = sg * (p[0] - lim), sg * (q[0] - lim)
            if u >= 0: o.append(p)
            if (u >= 0) != (v >= 0): t = u / (u - v); o.append(p + (q - p) * t)
        poly = o
        if len(poly) < 3: return None
    return np.array(poly)
def inside(P, poly):
    x, y = P[:, 0], P[:, 1]; o = np.zeros(len(P), bool); a, b = poly, np.roll(poly, -1, 0)
    for p, q in zip(a, b): c = ((p[1] > y) != (q[1] > y)) & (x < (q[0] - p[0]) * (y - p[1]) / (q[1] - p[1] + 1e-12) + p[0]); o ^= c
    return o
def field(poly, c, z=.0386, seed=1, wear=1.0):
    """a flat field of paint, cut where the boards meet, with points inside it for the wear to show"""
    poly = np.array(poly, float); r = np.hypot(poly[:, 0], poly[:, 1]); lim = RD - .012; poly = np.where((r > lim)[:, None], poly / np.maximum(r, 1e-9)[:, None] * lim, poly); L = []
    for i in range(8):
        q = clip(poly, i)
        if q is None: continue
        area = abs(np.sum(q[:, 0] * np.roll(q[:, 1], -1) - np.roll(q[:, 0], -1) * q[:, 1])) / 2
        if area < 4e-5: continue
        st = .045 if FAR else .017; gx, gy = np.meshgrid(np.arange(q[:, 0].min() + st / 2, q[:, 0].max(), st), np.arange(q[:, 1].min() + st / 2, q[:, 1].max(), st)); g = np.stack([gx.ravel(), gy.ravel()], 1); g = g[inside(g, q)] if len(g) else g
        if len(g): d = np.min(np.linalg.norm(g[:, None] - q[None], axis=2), 1); g = g[d > st * .30]
        n = len(q); pts = [Vc(p) for p in q] + [Vc(p) for p in g]; v, _, f, *_ = delaunay_2d_cdt(pts, [(k, (k + 1) % n) for k in range(n)], [], 0, 1e-7); v = np.array([tuple(p) for p in v]); f = np.array([t for t in f if len(t) == 3], int)
        if not len(f): continue
        m = v[f].mean(1); f = f[inside(m, q)]; e1, e2 = v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]]; cr = e1[:, 0] * e2[:, 1] - e1[:, 1] * e2[:, 0]; f = np.where((cr < 0)[:, None], f[:, ::-1], f)[np.abs(cr) > 1e-9]
        if not len(f): continue
        s = Skin(np.concatenate([v, np.full((len(v), 1), z)], 1), f); s.n = np.tile(Z_, (len(v), 1)); X, Y = v.T; rr = np.hypot(X, Y); w = ss(.68, .84, .62 * noise(X * 34 + i * 4, Y * 7 + seed, 5) + .38 * noise(X * 95 + i * 4, Y * 21 + seed, 2) + .22 * ss(.84, 1, rr / RD)) * wear
        k = (.88 + .20 * noise(X * 60 + i * 3, Y * 7, 2)) * (.95 + .10 * ((i * 37) % 10) / 10); s.c = np.clip(lerp(c * k[:, None], hx('#8f6440') * (.86 + .22 * noise(X * 40, Y * 3 + i))[:, None], w[:, None] * .85), 0, 1); L.append(s)
    return L
def arc(r, a0, a1, n=None): return [V(math.cos(a) * r, math.sin(a) * r) for a in np.linspace(a0, a1, n or max(3, int(abs(a1 - a0) * 9 * (.5 if FAR else 1)) + 2))]
def bow(r0, r1, a0, a1, n=None): return arc(r0, a0, a1, n) + arc(r1, a1, a0, n)      # a piece of a ring
def band(r, w, c, z=.0389): return field_ring(r - w, r + w, c, z)
def field_ring(r0, r1, c, z=.0386, k=16): return [q for i in range(k) for q in field(bow(r0, r1, i / k * TAU, (i + 1) / k * TAU, 5), c, z)]
def stroke(P, w, c, z=.0389):
    """a line with a breadth, drawn as a field so that the boards cut it as they do the rest"""
    P = np.array(P, float); n = max(6, int(len(P) * (3 if FAR else 7))); T = np.linspace(0, 1, n); Q = np.array([spline(P, t) for t in T]); D = np.gradient(Q, axis=0); D /= np.linalg.norm(D, axis=1, keepdims=True) + 1e-9; N = np.stack([-D[:, 1], D[:, 0]], 1); w = np.interp(T, np.linspace(0, 1, len(w)), w)[:, None]; A, B = Q + N * w, Q - N * w; L = []
    for i in range(0, n - 1, 3): j = min(i + 4, n); L += field(np.concatenate([A[i:j], B[i:j][::-1]]), c, z)
    return L
BOSS = .100
def whirl():      # eight arms that go round with the sun
    L = []; f = lambda a, r: a + 1.05 * ((r - BOSS) / (RD - BOSS)) ** .9
    for k in range(8): R_ = np.linspace(BOSS, RD, 9); a0, a1 = k / 8 * TAU, (k + .5) / 8 * TAU; L += field([V(math.cos(f(a0, r)) * r, math.sin(f(a0, r)) * r) for r in R_] + arc(RD, f(a0, RD), f(a1, RD), 6)[1:-1] + [V(math.cos(f(a1, r)) * r, math.sin(f(a1, r)) * r) for r in R_[::-1]], CREAM)
    return RED, L + field_ring(BOSS, .128, BLK, .0389)
def spokes():     # wedges, black and yellow, as on the ship from Gokstad's row of shields, with a red rim to them
    L = []
    for k in range(6): L += field(arc(BOSS, k / 6 * TAU, (k + .5) / 6 * TAU, 4) + arc(RD, (k + .5) / 6 * TAU, k / 6 * TAU, 8), YEL)
    return BLK, L + field_ring(.372, .398, RED, .0389)
def halves():     # split aslant, a moon on each side
    L = field(arc(RD, .55, .55 + TAU / 2, 26), CREAM)
    for s, c in ((1, BLK), (-1, CREAM)):
        d = .55 + math.pi / 2; o = V(math.cos(d), math.sin(d)) * s * .245; u = lambda r, a, q=0: o + V(math.cos(a + d + (0 if s > 0 else math.pi)) * r + 0, math.sin(a + d + (0 if s > 0 else math.pi)) * r); A = np.linspace(-1.95, 1.95, 17); sh = V(math.cos(d), math.sin(d)) * -s * .034; L += field([u(.088, a) for a in A] + [u(.066, a) + sh for a in A[::-1]], c, .0389)
    return BLK, L + stroke([V(math.cos(.55) * x, math.sin(.55) * x) for x in (-RD, -.2, -.1)], [.009, .009, .009], RED, .0391) + stroke([V(math.cos(.55) * x, math.sin(.55) * x) for x in (.1, .2, RD)], [.009, .009, .009], RED, .0391)
def waves():      # three seas run round the boss
    L = field_ring(.380, RD, CREAM)
    for r, h, n, c in ((.300, .030, 12, CREAM), (.185, .024, 9, YEL)):
        for k in range(n):       # each wave a crest that falls over
            q = lambda u, v: (lambda a, rr: V(math.cos(a) * rr, math.sin(a) * rr))((k + u) / n * TAU, r + h * v); L += field([q(u, v) for u, v in ((0, -.9), (.25, -.75), (.5, -.1), (.66, .75), (.84, 1.25), (1.02, 1.2), (1.13, .75), (1.08, .30), (.98, .55), (.86, .52), (.82, .05), (.92, -.45), (1.0, -.62), (1.0, -1.25), (.5, -1.35), (0, -1.25))], c)
    return BLUE, L
def cross():      # the south's: a cross with splayed arms, studs between them
    L = []
    for k in range(4): a = k * TAU / 4; L += field([V(math.cos(a + s * t) * r, math.sin(a + s * t) * r) for r, t, s in ((BOSS, .30, -1), (.20, .16, -1), (.30, .19, -1), (RD, .36, -1), (RD, .18, -1), (RD, 0, 1), (RD, .18, 1), (RD, .36, 1), (.30, .19, 1), (.20, .16, 1), (BOSS, .30, 1))], CREAM)
    for k in range(4): a = (k + .5) * TAU / 4; o = V(math.cos(a), math.sin(a)) * .275; L += field([o + V(math.cos(b), math.sin(b)) * .046 for b in np.linspace(0, TAU, 13)[:-1]], YEL)
    return RED, L + field_ring(BOSS, .120, BLK, .0389)
def star():       # two squares laid over one another into a star
    L = []
    for o in (0, math.pi / 4):
        for k in range(4):
            a, b = o + k * TAU / 4, o + (k + 1) * TAU / 4; p, q = V(math.cos(a), math.sin(a)) * .372, V(math.cos(b), math.sin(b)) * .372; d = unit(q - p); m = V(d[1], -d[0]) * -1; L += field([p, q, q - d * .040 + m * .040 * 1, p + d * .040 + m * .040], CREAM if o == 0 else YEL, .0386 if o == 0 else .0389)
    return GREEN, L + field_ring(BOSS, .126, CREAM, .0389)
def raven():      # one raven over the whole of it, wings spread, the boss for its breast
    W = [(.052, .080), (.098, .150), (.168, .205), (.250, .236), (.330, .226), (.312, .196), (.376, .150), (.338, .128), (.388, .062), (.340, .058), (.374, -.022), (.322, -.014), (.336, -.088), (.284, -.066), (.280, -.140), (.232, -.106), (.212, -.170), (.170, -.128), (.140, -.150), (.084, -.074)]; L = field(W, BLK, wear=.7) + field([(-x, y) for x, y in W][::-1], BLK, wear=.7)
    L += field([(-.052, .072), (-.056, .150), (-.046, .210), (-.052, .262), (-.030, .304), (.006, .318), (.040, .306), (.062, .288), (.128, .262), (.066, .256), (.052, .232), (.050, .200), (.060, .150), (.052, .072)][::-1], BLK, wear=.6) + field([(-.050, -.074), (-.056, -.160), (-.112, -.330), (-.074, -.322), (-.060, -.372), (-.028, -.340), (0, -.384), (.028, -.340), (.060, -.372), (.074, -.322), (.112, -.330), (.056, -.160), (.050, -.074)], BLK, wear=.7)
    for s in (-1, 1):
        L += [q for P in ([(.110, .122), (.190, .168), (.290, .182)], [(.108, .078), (.200, .108), (.318, .094)], [(.108, .034), (.200, .044), (.314, .014)], [(.106, -.012), (.190, -.018), (.276, -.058)]) for q in stroke([V(s * x, y) for x, y in P], [.0035, .0055, .0020], CREAM, .0390)] + stroke([V(s * .046, -.120), V(s * .052, -.200), V(s * .078, -.296)], [.0025, .0045, .0020], CREAM, .0390)
    return YEL * .55 + CREAM * .45, L + field([V(.012, .278) + V(math.cos(b), math.sin(b)) * .0100 for b in np.linspace(0, TAU, 9)[:-1]], RED, .0392) + field_ring(.398, .410, RED, .0389)
def knot():       # one band that crosses itself in four loops
    n = 97; T = np.linspace(0, TAU, n); r = .235 + .115 * np.cos(4 * T); a = T + .34 * np.sin(4 * T); P = [V(math.cos(x) * q, math.sin(x) * q) for x, q in zip(a, r)]; L = []
    for w, c, z in ((.030, BLK, .0387), (.0215, YEL, .0390)): L += stroke(P[1::3] + [P[1], P[4]], [w, w], c, z)
    L += stroke([V(math.cos(x), math.sin(x)) * .205 for x in np.linspace(0, TAU, 25)], [.017, .017], BLK, .0392) + stroke([V(math.cos(x), math.sin(x)) * .205 for x in np.linspace(0, TAU, 25)], [.0105, .0105], CREAM, .0394)
    for k in range(4): x = k * TAU / 4 + TAU / 8 * 0; L += stroke([V(math.cos(x + d) , math.sin(x + d)) * q for d, q in ((-.10, .165), (0, .205), (.08, .250))], [.0215, .0215], YEL, .0396) if False else []
    return RED * .82, L
def serpents():   # two beasts that bite each other's tails
    L = []
    for k in (0, math.pi):
        A = np.linspace(-.25, 2.75, 22) + k; P = [V(math.cos(a), math.sin(a)) * (.255 + .040 * math.sin((a - k) * 5)) for a in A]; h = P[-1]; d = unit(h - P[-2]); m = V(-d[1], d[0]); L += stroke(P, [.003, .014, .022, .026, .026, .024, .020], CREAM, .0388) + field([h - d * .012 + m * .026, h + d * .040 + m * .032, h + d * .100 + m * .010, h + d * .058 + m * .001, h + d * .112 - m * .022, h + d * .030 - m * .030, h - d * .012 - m * .022], CREAM, .0390) + field([h + d * .034 + m * .014 + V(math.cos(b), math.sin(b)) * .0065 for b in np.linspace(0, TAU, 8)[:-1]], BLK, .0393)
        for i in range(3, 19, 3): L += stroke([P[i] - unit(np.array([-P[i][1], P[i][0]])) * .001 + unit(P[i]) * s for s in (-.017, 0, .017)], [.0035, .0045, .0035], RED, .0392)
    return BLUE * .72, L + field_ring(.376, .396, RED, .0389)
def rays():       # a sun: long and short rays out of the boss
    L = []
    for k in range(12): a = k / 12 * TAU; r = .385 if k % 2 == 0 else .270; w = .165 if k % 2 == 0 else .13; L += field([V(math.cos(a - w), math.sin(a - w)) * BOSS] + [V(math.cos(a - w * .45), math.sin(a - w * .45)) * lerp(BOSS, r, .5)] + [V(math.cos(a), math.sin(a)) * r] + [V(math.cos(a + w * .45), math.sin(a + w * .45)) * lerp(BOSS, r, .5)] + [V(math.cos(a + w), math.sin(a + w)) * BOSS], RED if k % 2 == 0 else YEL)
    return CREAM * .96, L + field_ring(.392, RD, RUST_, .0389)
KINDS = {'whirl': whirl, 'spokes': spokes, 'halves': halves, 'waves': waves, 'cross': cross, 'star': star, 'raven': raven, 'knot': knot, 'serpents': serpents, 'rays': rays}
def made(f, seed):
    base, L = f(); return G.shield(lambda X, Y, i: np.clip(base, 0, 1) + 0 * X[..., None], seed) + L
for i, (k, f) in enumerate(KINDS.items()):
    n = 'paint_' + k
    if not want(n): continue
    a = join(made(f, 71 + i)); a.w[:] = 0; FAR = True; G.shield.__globals__['DET'] = .3; b = join(made(f, 71 + i)); b.w[:] = 0; FAR = False; G.shield.__globals__['DET'] = 1; O.put(n, a, b, k=.40, ground=None)
def bound(det):
    """iron round the rim in four lengths, with clamps where they meet, a broader collar to the boss and four straps between"""
    L = [iron(lathe([(RD - .024, .0400), (RD - .022, .0440), (RD + .006, .0452), (RD + .0185, .0400), (RD + .0195, .0290), (RD + .0185, .0190), (RD + .004, .0150), (RD - .012, .0165)], 64 if det else 24, '#6c7076'), 5, lambda p: ss(RD + .012, RD + .019, np.hypot(p[:, 0], p[:, 1])) * .55, '#50555b', '#868c92', 22)]
    for k in range(4 if det else 0):
        a = k * TAU / 4 + TAU / 8; d, t = V(math.cos(a), math.sin(a), 0), V(-math.sin(a), math.cos(a), 0); s = board(d * .094 + Z_ * .0425, d * (RD - .016) + Z_ * .0425, .030, .0040, (0, 0, 1), '#6c7076', 3 + k, 5, wear=0); L.append(iron(s, 9 + k, None, '#4d5258', '#81878d')); L += [lathed([(.0068, 0), (.0056, .0040), (.001, .0056)], 7, '#a3a8ab', None, tuple(d * r + Z_ * .0445)) for r in (.150, .225, .300, .370)]
        L.append(iron(board(d * (RD + .004) - t * .030 + Z_ * .0305, d * (RD + .004) + t * .030 + Z_ * .0305, .034, .0350, (0, 0, 1), '#6c7076', 7 + k, 3, wear=0), 3 + k, None, '#565b61', '#9298a0'))
    for i in range(28 if det else 0): a = (i + .5) / 28 * TAU; L.append(lathed([(.0050, 0), (.0040, .0028), (.001, .0040)], 6, '#a3a8ab', None, (math.cos(a) * (RD - .008), math.sin(a) * (RD - .008), .0444)))
    return L
if want('shieldIron'):
    a, b = join(bound(True)), join(bound(False)); a.w[:] = b.w[:] = 0; O.put('shieldIron', a, b, k=.35, ground=None)
def hideshield(det):
    """the north's: reindeer hide drawn wet over a hoop and laced behind it, the hair left on, white at the belly and grey-brown along the back; a boss of antler sewn on; tufts at the rim"""
    R = np.random.RandomState(5); n, m = (56, 15) if det else (26, 7); RR = .415; dome = lambda r: .034 + .040 * (1 - (r / RR) ** 2) - .010 * (r / RR) ** 8; rad = np.linspace(0, 1, m) ** .85 * RR; A = np.arange(n) / n * TAU; P = np.array([[V(math.cos(a) * r * (1 + .012 * math.sin(a * 5 + 1) * (r / RR)), math.sin(a) * r * (1 + .012 * math.sin(a * 5 + 1) * (r / RR)), dome(r) + .0025 * (noise(math.cos(a) * r * 22, math.sin(a) * r * 22) - .5)) for a in A] for r in rad])
    def colour(x, y): b = ss(.17, .02, np.abs(x + .03 * np.sin(y * 9))) ; q = fbm(x * 9, y * 9, 2); c = lerp(hx('#d9cfbd'), hx('#8d7a66'), np.clip(b * 1.1 + (q - .5) * .9, 0, 1)[..., None]); return lerp(c, hx('#5b4a3d'), (ss(.05, 0, np.abs(x + .03 * np.sin(y * 9))) * .8)[..., None])
    i, k = np.meshgrid(np.arange(m - 1), np.arange(n), indexing='ij'); a, b = (i * n + k).ravel(), (i * n + (k + 1) % n).ravel(); f = np.concatenate([np.stack([a, a + n, b + n], 1), np.stack([a, b + n, b], 1)]); Q = P.reshape(-1, 3); s = Skin(Q, f); s.normals()
    if s.n[:, 2].mean() < 0: s.f = s.f[:, ::-1]; s.normals()
    s.c = np.clip(colour(Q[:, 0], Q[:, 1]) * (.86 + .22 * noise(Q[:, 0] * 60, Q[:, 1] * 16))[:, None], 0, 1); back = Skin(Q - Z_ * .006, s.f[:, ::-1]); back.normals(); back.c = np.clip(hx('#b08d68') * (.75 + .4 * fbm(Q[:, 0] * 14, Q[:, 1] * 14, 3))[:, None], 0, 1); L = [s, back]
    L.append(tube([V(math.cos(a) * RR, math.sin(a) * RR, .026) for a in np.linspace(0, TAU, 41)], [.0135], 7 if det else 5, 60 if det else 26, hx('#7d5a3c')))
    N = 520 if det else 120
    for j in range(N): a = (j + R.rand()) / N * TAU; d = V(math.cos(a), math.sin(a), 0); p = d * (RR - R.uniform(.0, .055)) + Z_ * .035; c = colour(np.array([p[0]]), np.array([p[1]]))[0]; L.append(G.tuft(p, d * .8 + V(-d[1], d[0], 0) * (.75 + R.uniform(-.35, .35)), Z_ * .7 + d * .3, R.uniform(.045, .075), .0085 if det else .016, c * .84, lerp(c, hx('#e6dcc8'), .30), .12))
    for j in range(20 if det else 0): a = (j + .5) / 20 * TAU; d = V(math.cos(a), math.sin(a), 0); L.append(cord([d * (RR + .006) + Z_ * .024, d * (RR - .02) + Z_ * .012, d * (RR - .075) + Z_ * .020], .0032, '#d6c39c'))
    bo = lathe([(.092, dome(.09) - .004), (.090, dome(.09) + .010), (.074, dome(.07) + .022), (.046, dome(.05) + .040), (.018, dome(0) + .050), (.001, dome(0) + .052)], 22 if det else 10, '#d9c7a0'); bo.normals(); q = bo.p; g = noise(np.arctan2(q[:, 1], q[:, 0]) * 9, q[:, 2] * 40); bo.c = np.clip(lerp(hx('#a98d63'), hx('#e8dabb'), g[:, None]), 0, 1); L.append(bo); zz = dome(.09) + .012
    for j in range(8 if det else 0): a = j / 8 * TAU; d = V(math.cos(a), math.sin(a), 0); L.append(cord([d * .078 + Z_ * (zz + .010), d * .098 + Z_ * zz, d * .112 + Z_ * (dome(.11) + .001)], .0042, '#5a3a26'))
    if det:      # two hides sewn together down the back, the stitches of sinew
        for j in range(-11, 12):
            y = j * .034
            if abs(y) < .10: continue
            x = -.03 * math.sin(y * 9); zz = dome(abs(y)) + .002; L.append(cord([V(x - .016, y - .006, zz), V(x, y, zz + .004), V(x + .016, y + .006, zz)], .0026, '#e0d0ac'))
    if det: L += [board((-RR * .92, 0, .010), (RR * .92, 0, .010), .034, .022, (0, 0, 1), '#7c5a3c', 4, 7)] + [board((0, s * .10, .014), (0, s * RR * .92, .014), .026, .014, (0, 0, 1), '#7c5a3c', 5, 5) for s in (-1, 1)]
    else: L.append(board((-RR * .92, 0, .010), (RR * .92, 0, .010), .034, .022, (0, 0, 1), '#7c5a3c', 4, 2))
    return L
if want('hideShield'):
    a, b = join(hideshield(True)), join(hideshield(False)); a.w[:] = b.w[:] = 0; O.put('hideShield', a, b, k=.45, ground=None)
O.save()

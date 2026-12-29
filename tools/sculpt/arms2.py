"""blender -b --factory-startup -P tools/sculpt/arms2.py -- <work>/arms2 : chapter 2's weapons of copper and iron (Robin, 2026-12-29: "Make new armor and weapons"). They lie as in hand.py:
the right hand's grip at 0,0,0, the haft or the blade up z, the edge toward +x. ONLY=a,b makes only those. Each has a shape of its own from afar and a kind of ornament of its own from near."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ch1kit as KIT
from ch1kit import *
G = borrow('ch1gear', KIT, ['H', 'peg', 'haft', 'lash', 'grip', 'CORD', 'nz', 'lathed', 'HIDE', 'iron', 'axehead', 'arrow', 'shaft'])
A1 = borrow('arms', KIT, ['aimed'])
peg, haft, lash, grip, iron, lathed, axehead, arrow, shaft, HIDE, aimed = G.peg, G.haft, G.lash, G.grip, G.iron, G.lathed, G.axehead, G.arrow, G.shaft, G.HIDE, A1.aimed
O = Set(sys.argv[sys.argv.index('--') + 1]); BRASS, SILVER, GILT, COPPER = '#b48d49', '#d8dad6', '#c79a45', '#a5654a'
def add(name, make, far=.24):
    if want(name): s = join(make()); s.w[:] = 0; O.put(name, s, max(180, int(len(s.f) * far)), k=.55, ground=None)
def nrm(L): return [q for q in L if q is not None]
# ---------------------------------------------------------------- swords
RING = [(1, 0), (.80, .42), (.44, .92), (.33, .66), (.16, .47), (0, .42), (-.16, .47), (-.33, .66), (-.44, .92), (-.80, .42)]
RING = np.array(RING + [(-x, -y) for x, y in RING]); FULL = [3, 4, 5, 6, 7, 13, 14, 15, 16, 17]
FLAT = np.array([1, 1.02, 1.04, 1.02, 1, -1, -1.02, -1.04, -1.02, -1]) * .96
TONE = [hx(c) for c in ('#e4e9eb', '#c6cdd1', '#b2b9be', '#7b8289', '#70777e', '#6a7178', '#70777e', '#7b8289', '#b2b9be', '#c6cdd1')] * 2
def blade(L0, L1, w0, w1, h0, h1, full=.70, n=40, inlay=None, point=.10, dense=None):
    """two-edged, a fuller down its middle to `full` of its length; inlay(u across the fuller -1..1, z, side) gives the fuller's colour and how much of it, for iron of two kinds twisted together or letters let in"""
    T = np.linspace(0, 1, n); T = np.unique(np.concatenate([T, np.linspace(*dense)])) if dense else T; n = len(T); P, C = np.zeros((n, 20, 3)), np.zeros((n, 20, 3)); e = 1 - point
    for i, t in enumerate(T):
        w = lerp(w0, w1, t) * (math.sqrt(max(0, 1 - ((t - e) / (point * 1.004)) ** 2)) if t > e else 1); h = lerp(h0, h1, t) * (1 if t < .92 else lerp(1, .4, (t - .92) / .08)); q = RING.copy(); k = ss(full, full + .10, t); q[FULL, 1] = lerp(q[FULL, 1], FLAT, k); z = lerp(L0, L1, t); P[i] = np.stack([q[:, 0] * w, q[:, 1] * h, np.full(20, z)], 1)
        c = np.array(TONE) * (.92 + .13 * noise(np.arange(20) * .9, t * 17))[:, None]; c[FULL] = lerp(c[FULL], hx('#a2a9ae'), k)
        if inlay:
            for j in FULL: v, a = inlay(RING[j, 0] / .33, z, j < 10); c[j] = lerp(c[j], v, a * (1 - k))
        C[i] = c
    return loft(P, C, -Z_, Z_, hx('#8b9197'))
def bar(z, w, h, bend, seed, c='#565b61', inlay=None, every=4, deep=1.25, flare=.0, n=57):
    """a guard: a rounded bar across the blade, wires of another metal let into it"""
    T = np.linspace(-1, 1, n); A = np.arange(12) / 12 * 6.283; sg = lambda v, p: np.sign(v) * np.abs(v) ** p; P, C = [], []
    for i, t in enumerate(T):
        k = math.sqrt(max(.08, 1 - abs(t) ** 9)) * (1 + flare * abs(t) ** 2.4); P.append(np.stack([np.full(12, t * w), sg(np.cos(A), .8) * h * deep * k, z + bend * t * t + sg(np.sin(A), .7) * h * k], 1)); on = inlay and i % every == 1 and 1 < i < n - 2
        C.append(np.tile(hx(inlay) * 1.05 if on else hx(c) * (.88 + .26 * noise(i * .6, seed)), (12, 1)) * (1 + .10 * np.sin(A))[:, None])
    return loft(np.array(P), np.array(C), -X_, X_, hx(c))
def lobes(L, th, c, seed, vox=.0021, n=1500):
    """a pommel run together out of rounds: (x, z, how wide, how high)"""
    x = max(abs(q[0]) + q[2] for q in L) + .008; z0, z1 = min(q[1] - q[3] for q in L) - .008, max(q[1] + q[3] for q in L) + .008; f = Field((-x, -th - .008, z0), (x, th + .008, z1), vox); [f.ell((a, 0, b), (r, th, h), .002) for a, b, r, h in L]; m = f.mesh(n); m.normals(); q = m.p; c = hx(c); m.c = np.clip(lerp(c * .70, c * 1.14, ss(.30, .64, fbm(q[:, 0] * 60 + seed, q[:, 1] * 60, q[:, 2] * 60))[:, None]), 0, 1); return m
def wound(z0, z1, r, c0, c1, sq=.74, turns=22, belly=.0012):
    """a grip wound close with wire: each turn a rounded rib"""
    n = turns * 3 + 1; P, C = np.zeros((n, 12, 3)), np.zeros((n, 12, 3)); A = np.arange(12) / 12 * 6.283
    for i in range(n): t = i / (n - 1); k = .5 - .5 * math.cos(i / 3 * 6.283); rr = r + belly * math.sin(t * math.pi) + .0011 * k; P[i] = np.stack([np.cos(A) * rr, np.sin(A) * rr * sq, np.full(12, lerp(z0, z1, t))], 1); C[i] = lerp(hx(c0), hx(c1), k) * (.88 + .22 * noise(A, i * .7))[:, None]
    return loft(P, C, -Z_, Z_, hx(c0))
def leathered(z0, z1, r, c, sq=.76): return [log((0, 0, z0), (0, 0, z1), r, r * .97, c, 6, 10, 5, .01, squeeze=sq)]

def plainsword():
    """a smith's first: a broad plain blade, straight bars of bare iron, a pommel like a hat; the hammer's marks left in it"""
    pm = lobes([(0, -.0885, .0300, .0082), (0, -.0975, .0190, .0130)], .0122, '#6b7076', 5); return [blade(.056, .835, .0290, .0205, .0060, .0036, .78), bar(.050, .0500, .0082, 0, 3, '#5a5f64'), bar(-.076, .0350, .0070, 0, 4, '#5a5f64'), pm] + leathered(-.071, .045, .0146, '#4b3324') + [grip(-1, 1, -.066, .040, .0160, 0)]
add('plainSword', plainsword)

def twist(u, z, front):
    """iron of two kinds twisted and laid side by side: chevrons that change their way every hand's breadth"""
    way = 1 if int(z / .115) % 2 else -1; v = .5 + .5 * math.sin(z * 340 + way * abs(u) * 2.3 + (0 if front else 1.5)); return lerp(hx('#565e67'), hx('#cbd2d6'), v ** 1.2), 1.0
def wavesword():
    """the pattern-welded one: the twisted iron shows in the fuller like water, bronze and silver wires in guard and pommel, a grip wound with silver"""
    z = -.0800; L = [(-.0300, z - .0125, .0104, .0110), (-.0155, z - .0185, .0106, .0158), (0, z - .0225, .0118, .0212), (.0155, z - .0185, .0106, .0158), (.0300, z - .0125, .0104, .0110)]; pm = lobes(L, .0128, '#8d6a37', 5); w = []
    for s in (-1, 1):
        for x, dz in ((s * .0083, .0330), (s * .0232, .0225)): w.append(cord([(x + s * .0002, .0112 * math.cos(q), z - .006 - dz * max(0, math.sin(q))) for q in np.linspace(-.05, 3.19, 11)], .0015, SILVER))
    return [blade(.060, .865, .0300, .0195, .0058, .0034, .80, 230, twist), bar(.052, .0610, .0108, .007, 3, '#7d5f33', SILVER, 3, flare=.10), bar(-.076, .0440, .0098, -.004, 4, '#7d5f33', SILVER, 3, flare=.08), pm, wound(-.066, .042, .0140, '#6f7478', '#e2e4df')] + w
add('waveSword', wavesword)

def letters(u, z, front):
    """marks of latten let into the fuller: crosses, staves and hooks on the one side, a lattice on the other"""
    s = (z - .125) / .0215
    if not 0 <= s < 13: return hx('#6f767d'), 0.
    i, r = int(s), s - int(s); g = lerp(hx('#c79a45'), hx('#efd68a'), .5 + .5 * math.sin(z * 900 + u * 3)); mid = abs(r - .45) < .13; stem = abs(u) < .3
    if r > .86: return g, 0.
    if front: on = [stem or mid, abs(u) > .8 or r < .20, mid or r < .16 or r > .70, abs(u) > .8, stem, mid or r > .70 or u < -.8, stem or mid][min(i, 12 - i)]
    else: on = abs(abs(((s * .75) % 1) * 2 - 1) * 2 - 1 - u) < .36
    return g, 1. if on else 0.
def jarlsword():
    """the jarl's: guards that bend away from the hand and a round-lobed pommel, gilt, with plates of silver cut with leaves and blackened; a ring of oath hangs in it; red leather, gold wire"""
    z = -.0880; N, S = hx('#1f1b1c'), hx(SILVER); pm = lobes([(-.0215, z - .0110, .0130, .0125), (.0215, z - .0110, .0130, .0125), (0, z - .0175, .0170, .0210)], .0140, GILT, 5, n=1700); L = []
    def plate(x, zc, w, h, y):      # a small leaf of silver on the bar's face
        for s in (-1, 1): q = lock([V(x - w, s * y, zc), V(x, s * (y + .0016), zc), V(x + w, s * y, zc)], [h * .7, h, h * .7], [.0014, .0018, .0014], V(0, s, 0), 6, 0, 6); rr = np.maximum(np.abs(q.p[:, 0] - x) / w, np.abs(q.p[:, 2] - zc) / h); q.c = lerp(S, N, ss(.80, .98, rr)[:, None]); L.append(q)
    for x in (-.044, -.0235, .0235, .044): plate(x, .052 + .016 * (x / .062) ** 2, .0078, .0062, .0128)
    for x in (-.0185, .0185): plate(x, -.079 - .010 * (x / .043) ** 2, .0070, .0052, .0118)
    plate(0, z - .0205, .0060, .0100, .0128); plate(-.0215, z - .0125, .0048, .0066, .0128); plate(.0215, z - .0125, .0048, .0066, .0128); ringed = tube([V(.0335 + math.cos(q) * .0100, math.sin(q) * .0100, z - .016) for q in np.linspace(0, 6.283, 19)], [.0026], 6, 18, lambda t, a, p: hx(GILT) * (.75 + .5 * (np.sin(t * 60 + a * 2) > 0))[:, None])
    return [blade(.066, .905, .0305, .0200, .0060, .0035, .82, 40, letters, dense=(.066, .420, 150)), bar(.054, .0640, .0112, .017, 3, GILT, flare=.16), bar(-.078, .0450, .0098, -.012, 4, GILT, flare=.12), pm, ringed] + leathered(-.069, .043, .0143, '#8f2f28') + [cord([(math.cos(q) * .0152, math.sin(q) * .0116, lerp(-.066, .040, q / 50.3)) for q in np.linspace(0, 50.3, 97)], .0011, '#e2bb5c')] + L
add('jarlSword', jarlsword)

# ---------------------------------------------------------------- one edge: the short seax for the belt (the long one is in arms.py)
def shortseax():
    n, L0, L1 = 34, .046, .262; T = np.linspace(0, 1, n); P, C = np.zeros((n, 14, 3)), np.zeros((n, 14, 3)); u = np.array([0, .10, .34, .40, .58, .64, .93, 1.0]); tone = [hx(c) for c in ('#666c73', '#747a81', '#747a81', '#565b62', '#565b62', '#949ba1', '#c9d0d3', '#e6ecee')]
    for i, t in enumerate(T):
        back = -.0125 if t < .56 else lerp(-.0125, .0145, ((t - .56) / .44) ** 1.15); edge = .0150 + .0022 * math.sin(t * 2.6) - .0030 * ss(.84, 1, t); w = max(edge - back, .0008); h = .0034 * (1 if t < .66 else lerp(1, .30, (t - .66) / .34)); y = np.array([.72, 1, 1, .92, .74, .68, .16, 0]) * h; x = back + u * w; c = np.array(tone) * (.90 + .18 * noise(np.arange(8) * .8, t * 13))[:, None]
        P[i] = np.stack([np.concatenate([x, x[1:7][::-1]]), np.concatenate([y, -y[1:7][::-1]]), np.full(14, lerp(L0, L1, t))], 1); C[i] = np.concatenate([c, c[1:7][::-1]])
    hd = lathe([(.0120, -.070), (.0162, -.066), (.0158, -.050), (.0132, -.020), (.0136, .012), (.0146, .038)], 14, '#6a4027', sq=(1.12, .78)); hd.normals(); hd.c = lerp(hx('#4c2d1d'), hx('#8c5836'), ss(.3, .66, fbm(hd.p[:, 0] * 90, hd.p[:, 1] * 90, hd.p[:, 2] * 26))[:, None])
    return [loft(P, C, -Z_, Z_, hx('#8b9197')), hd, lathe([(.0146, .034), (.0164, .036), (.0164, .046), (.0125, .049)], 14, BRASS, sq=(1.12, .72)), lathe([(.0118, -.074), (.0170, -.071), (.0170, -.064), (.0140, -.062)], 14, BRASS, sq=(1.12, .78))] + [lathed([(.0026, 0), (.0042, .0008), (.001, .0016)], 8, BRASS, aimed(V(0, s, 0)), (0, s * .0105, z)) for s in (-1, 1) for z in (-.040, -.012, .016)]
add('shortSeax', shortseax, .5)

def butcherknife():
    """what lies on every butcher's table: a broad plain blade, ground thin, the back straight and the edge bellied, in a handle of birch gone dark from hands; no brass, no guard"""
    n, L0, L1 = 30, .052, .258; T = np.linspace(0, 1, n); P, C = np.zeros((n, 14, 3)), np.zeros((n, 14, 3)); u = np.array([0, .10, .34, .40, .58, .64, .93, 1.0]); tone = [hx(c) for c in ('#5e6369', '#6d7278', '#70757b', '#555a60', '#5c6167', '#989ea3', '#ccd2d4', '#eaeff0')]
    for i, t in enumerate(T):
        back = -.0150 + .0030 * ss(.70, 1, t) + .0170 * ss(.90, 1.02, t); edge = lerp(.0150, .0270, ss(0, .16, t)) + .0040 * math.sin(t * 3.0) - .0230 * ss(.72, 1.02, t) ** 1.6; w = max(edge - back, .0008); h = .0026 * (1 if t < .60 else lerp(1, .35, (t - .60) / .40))
        y = np.array([.72, 1, 1, .92, .74, .68, .16, 0]) * h; x = back + u * w; c = np.array(tone) * (.84 + .28 * noise(np.arange(8) * .9 + 3, t * 11))[:, None]
        P[i] = np.stack([np.concatenate([x, x[1:7][::-1]]), np.concatenate([y, -y[1:7][::-1]]), np.full(14, lerp(L0, L1, t))], 1); C[i] = np.concatenate([c, c[1:7][::-1]])
    hd = lathe([(.0095, -.078), (.0150, -.075), (.0166, -.062), (.0146, -.036), (.0138, -.008), (.0148, .020), (.0132, .040), (.0098, .045)], 14, '#9a7448', sq=(1.18, .80)); hd.normals(); hd.c = lerp(hx('#6d4a2a'), hx('#b48a58'), ss(.28, .70, fbm(hd.p[:, 0] * 80, hd.p[:, 1] * 80, hd.p[:, 2] * 20))[:, None])
    return [loft(P, C, -Z_, Z_, hx('#8b9197')), hd] + [lathed([(.0024, 0), (.0036, .0007), (.001, .0013)], 8, '#6d7278', aimed(V(0, s, 0)), (0, s * .0108, z)) for s in (-1, 1) for z in (-.046, .012)]
add('butcherKnife', butcherknife, .5)

# ---------------------------------------------------------------- axes and picks
def line(P, c, r=.0011): return cord(P, r, c)
def beardedaxe():
    """a hooking axe: a narrow neck and a beard drawn far down along the haft, made to catch the rim of a shield; silver let into its cheek"""
    zc = .580; arc = lambda Z: .128 - 2.6 * (Z - .520) ** 2
    def prof(X): t = np.clip((X - .020) / .108, 0, 1); return zc - .016 - .006 * t - .176 * ss(.50, .74, t), zc + .018 + .024 * t ** 1.8
    f, m = axehead(prof, .0135, zc, 3, box=(-.028, .142, .37, .635), vox=.0030); f.d = np.maximum(f.d, (lambda X, Y, Z: X - arc(Z))(*f.grid()[1:])).astype(F); m = f.mesh(2300); m = iron(m, 8, lambda p: ss(.026, .007, arc(p[:, 2]) - p[:, 0]), '#4d5258', '#858b91')
    ln = [line([(x, s * .0128 * (1 - .55 * max(0, x - .03) / .10), zc + dz * (1 + 4 * (x - .03))) for x in np.linspace(.030, .086, 6)], SILVER) for s in (-1, 1) for dz in (-.009, .009)] + [line([(.104 + .003 * math.sin(k), s * .0052, z) for k, z in enumerate(np.linspace(.440, .598, 9))], SILVER, .0010) for s in (-1, 1)]
    return haft(-.245, .640, .0160, ['#a07a50'], 33, .014) + [m, log((0, 0, .632), (0, 0, .650), .0122, .0112, '#c3a37a', 3, 8, 1, 0), lathe([(.0165, .542), (.0186, .545), (.0186, .553), (.0165, .556)], 12, BRASS), grip(-.245, .640, -.125, .070, .0188, .014), lash((.004, 0, .30), Z_, .0182, 4, .022, '#2f5d7c')] + ln
add('beardedAxe', beardedaxe)
def cast(m, seed, c='#a5654a', bright=None):
    """copper as it wears: warm, darker in its hollows, a breath of green where no hand comes"""
    m.normals(); p = m.p; q = fbm(p[:, 0] * 30 + seed, p[:, 1] * 30, p[:, 2] * 30); m.c = lerp(hx(c) * .68, hx(c) * 1.16, ss(.30, .64, q)[:, None]); m.c = lerp(m.c, hx('#6f8f7a'), (ss(.62, .80, fbm(p[:, 0] * 44, p[:, 1] * 44, p[:, 2] * 44 + seed)) * .42)[:, None])
    if bright is not None: m.c = lerp(m.c, hx('#dba585'), np.clip(bright(p), 0, 1)[:, None])
    m.c = np.clip(m.c, 0, 1); return m
def copperaxe():
    zc = .520; arc = lambda Z: .118 - 6.0 * (Z - zc + .006) ** 2
    def prof(X): t = np.clip((X - .020) / .10, 0, 1); return zc - .026 - .034 * t ** 1.6, zc + .026 + .026 * t ** 1.8
    f, m = axehead(prof, .0170, zc, 3, box=(-.040, .125, .44, .60)); f.d = np.maximum(f.d, (lambda X, Y, Z: X - arc(Z))(*f.grid()[1:])).astype(F); m = cast(f.mesh(1500), 4, bright=lambda p: ss(.026, .007, arc(p[:, 2]) - p[:, 0]))
    return haft(-.21, .575, .0168, ['#9a7650'], 31, .014) + [m, log((0, 0, .567), (0, 0, .584), .0130, .0120, '#c3a37a', 3, 8, 1, 0), grip(-.21, .575, -.11, .07, .0196, .014), lash((.004, 0, .455), Z_, .0196, 4, .024, G.CORD)]
add('copperAxe', copperaxe)
def pick(metal, seed):
    zc = .500; f = Field((-.215, -.045, .40), (.245, .045, .58), .0042); f.chain([(-.170, 0, .466), (-.085, 0, .496), (0, 0, .505), (.10, 0, .494), (.215, 0, .440)], [.0075, .0175, .0245, .0185, .0050], .016, flat=.88, up=(0, 1, 0)); f.box((0, 0, zc), (.030, .0265, .030), rd=.010, k=.010); f.smooth(1); m = f.mesh(1500); br = lambda p: ss(.150, .212, p[:, 0]) * .8
    m = cast(m, seed, bright=br) if metal == 'copper' else iron(m, seed, br, '#4a4d52', '#80858b'); return haft(-.20, .555, .0172, ['#8f6b48' if metal == 'copper' else '#a5804f'], seed, .012) + [m, log((0, 0, .545), (0, 0, .562), .0135, .0125, '#c3a37a', 3, 8, 1, 0), grip(-.20, .555, -.11, .07, .0200, .012), lash((.003, 0, .440), Z_, .0200, 4, .024, HIDE)]
add('copperPick', lambda: pick('copper', 23)); add('ironPick', lambda: pick('iron', 27))

# ---------------------------------------------------------------- spears
def leaf(z0, L, w, keys, r0=.0085, r1=.0022, c=('#dce2e4', '#969da3', '#bcc3c7', '#7a8087'), n=34, inlay=None):
    """a spear's blade with a ridge down its middle: keys (how far along, how wide of w)"""
    P, C = np.zeros((n, 8, 3)), np.zeros((n, 8, 3)); K = np.array(keys); T = np.linspace(0, 1, n); tt = np.linspace(0, 1, 200); ww = np.interp(tt, K[:, 0], K[:, 1]); ww[1:-1] = np.convolve(np.pad(ww, 4, 'edge'), np.ones(9) / 9, 'valid')[1:-1]
    for i, u in enumerate(T):
        a = np.interp(u, tt, ww) * w + .0006; r = lerp(r0, r1, u); P[i] = [(x * a, y * r, z0 + u * L) for x, y in ((1, 0), (.42, .42), (0, 1), (-.42, .42), (-1, 0), (-.42, -.42), (0, -1), (.42, -.42))]; C[i] = np.array([hx(q) for q in c] * 2) * (.88 + .20 * noise(np.arange(8) * 1.3, u * 11))[:, None]
        if inlay and inlay(u): C[i][[1, 2, 3, 5, 6, 7]] = lerp(C[i][[1, 2, 3, 5, 6, 7]], hx(SILVER) * 1.04, .8)
    return loft(P, C, -Z_, Z_, hx('#8b9197'))
def socket(z0, z1, r0, r1, seed, inlay=None):
    s = iron(lathe([(r0 * .94, z0), (r0 * 1.16, z0 + .003), (r0 * 1.18, z0 + .014), (r0 * 1.02, z0 + .019), (lerp(r0, r1, .45), lerp(z0, z1, .55)), (r1, z1)], 12, '#6c7076'), seed); return [s] + ([lathe([(r, z), (r + .0018, z + .002), (r + .0018, z + .008), (r, z + .010)], 12, inlay) for z, r in ((lerp(z0, z1, .22), lerp(r0, r1, .20) * 1.0), (lerp(z0, z1, .34), lerp(r0, r1, .30)))] if inlay else [])
def butt(z, r): return iron(lathe([(r, z + .035), (r * 1.10, z + .020), (r * .90, z - .010), (r * .30, z - .045), (.0005, z - .047)], 10, '#6c7076'), 8)
def broadspear():
    """the hewing spear: a blade as long as a forearm and a hand broad, wings under it, silver bands on its socket: it cuts as well as it thrusts"""
    wg = [lock([V(s * .012, 0, .870), V(s * .046, 0, .884), V(s * .072, 0, .912)], [.012, .010, .003], [.0050, .0044, .002], Y_, 5, 0, 6) for s in (-1, 1)]; [iron(q, 7) for q in wg]
    return shaft(-.880, .840, .0168, ['#7a5a3f'], 27) + [leaf(.955, .420, .0440, [(0, .26), (.05, .55), (.16, .98), (.24, 1), (.55, .74), (.85, .34), (1, 0)], .0095, .0022, inlay=None)] + socket(.800, .985, .0158, .0096, 6, SILVER) + wg + [peg((0, s * .0165, .860), (0, s, 0), .004, .004, SILVER) for s in (-1, 1)] + [butt(-.860, .0165), grip(-.88, .84, -.11, .09, .0194, .008), lash((.002, 0, .30), Z_, .0180, 5, .030, '#8f3a2a'), lash((.002, 0, .62), Z_, .0176, 5, .030, '#8f3a2a')]
add('broadSpear', broadspear)
def longspear():
    """twice a man's reach: a slender head on a long ash shaft; held with both hands from behind other men's shields"""
    return shaft(-1.020, 1.560, .0162, ['#b08f63'], 29) + [leaf(1.640, .300, .0225, [(0, .42), (.10, .86), (.22, 1), (.60, .66), (1, 0)], .0080, .0020)] + socket(1.500, 1.668, .0148, .0086, 6, BRASS) + [peg((0, s * .0150, 1.55), (0, s, 0), .0038, .004, '#3a3b3e') for s in (-1, 1)] + [butt(-1.000, .0160), grip(-1.02, 1.56, -.12, .10, .0186, .008), grip(-1.02, 1.56, .44, .66, .0182, .008), lash((.002, 0, 1.20), Z_, .0162, 5, .030, '#2f5d7c')]
add('longSpear', longspear)
def javelin():
    """thrown: a thin shaft, a long neck of iron and a barbed point no longer than a finger, a rag of red wool behind it so that he finds it again"""
    bb = [lock([V(s * .004, 0, .700), V(s * .013, 0, .672), V(s * .021, 0, .640)], [.0065, .0052, .001], [.0032, .0028, .001], Y_, 4, 0, 6) for s in (-1, 1)]; [iron(q, 7, lambda p: np.full(len(p), .5)) for q in bb]; neck = iron(tube([V(0, 0, .400), V(0, 0, .520), V(0, 0, .660)], [.0088, .0058, .0050], 8, 8, hx('#6c7076')), 3)
    return shaft(-.520, .440, .0112, ['#c8a873'], 21) + [neck, leaf(.650, .110, .0130, [(0, .30), (.22, 1), (.5, .74), (1, 0)], .0052, .0014, n=16)] + bb + socket(.390, .470, .0112, .0078, 5) + [grip(-.52, .44, -.07, .06, .0134, .008), lash((.001, 0, .300), Z_, .0118, 7, .030, '#a5372a')] + [sheet(np.array([[V(.010, .002 * s, .296 - .030 * k), V(.026 + .010 * k, .010 * s * k, .290 - .034 * k)] for k in range(4)]), np.tile(hx('#a5372a') * (.8 + .1 * s), (4, 2, 1)), .0018) for s in (-1, 1)]
add('javelin', javelin, .5)

# ---------------------------------------------------------------- the one-handed mace
def ironmace():
    """a warrior's mace: a cube of iron with four great studs and eight small ones, brass poured round its neck, on a short dark haft with a loop for the wrist"""
    zc = .445; f = Field((-.066, -.066, zc - .072), (.066, .066, zc + .072), .0028); f.box((0, 0, zc), (.0285, .0285, .0330), rd=.010)
    for i in range(4): a = i * 1.5708; d = V(math.cos(a), math.sin(a), 0); f.limb(V(0, 0, zc) + d * .022, V(0, 0, zc) + d * .0545, .0200, .0030, .004)
    for i in range(4):
        for s in (-1, 1): a = i * 1.5708 + .7854; d = unit(V(math.cos(a), math.sin(a), s * .95)); f.limb(V(0, 0, zc) + d * .026, V(0, 0, zc) + d * .0560, .0115, .0026, .003)
    m = iron(f.mesh(2300), 21, lambda p: ss(.036, .054, np.linalg.norm(p - V(0, 0, zc), axis=1)) * .55, '#4a4e54', '#858b91')
    return haft(-.165, .402, .0165, ['#5e4230'], 19, .006) + [m, lathe([(.0160, zc - .072), (.0212, zc - .066), (.0200, zc - .050), (.0228, zc - .040), (.0205, zc - .030)], 16, BRASS), lathe([(.0190, zc + .030), (.0170, zc + .044), (.0090, zc + .051), (.001, zc + .053)], 14, BRASS), lathe([(.0165, -.168), (.0205, -.164), (.0205, -.148), (.0170, -.144)], 12, BRASS), grip(-.165, .402, -.110, .060, .0190, .006), cord([(0, .012, -.158), (.030, .010, -.200), (.026, -.004, -.262), (-.012, -.008, -.268), (-.020, .004, -.210), (0, .012, -.158)], .0036, HIDE)]
add('ironMace', ironmace)

# ---------------------------------------------------------------- the bow with horn at its tips, and arrows of iron
def hornbow():
    """longer than the plain elm bow and bent back at its ends, where horn is let on for the string; sinew laid along its back, bound with red and gold"""
    n = 61; T = np.linspace(-1, 1, n); P, C = np.zeros((n, 8, 3)), np.zeros((n, 8, 3)); A = np.arange(8) / 8 * 6.283 + .39; xs = lambda t: -.176 * np.abs(t) ** 2.0 + .044 * ss(.80, 1, np.abs(t)) ** 1.5
    for i, t in enumerate(T):
        a = abs(t); r = lerp(.0152, .0062, a ** 1.3); wd = r * (1.60 if a > .1 else lerp(1.05, 1.60, a / .1)) * lerp(1, .78, a); P[i] = np.stack([xs(t) + np.cos(A) * r * .80, np.sin(A) * wd, np.full(8, t * .83)], 1); g = .80 + .40 * noise(A, np.full(8, t * 9 + 3)); back = ss(.15, .75, np.cos(A)); c = lerp(hx('#5f3a26'), hx('#a06c41'), ss(-.6, .2, np.cos(A))[:, None]) * g[:, None]
        c = lerp(c, hx('#d9c8a2') * (.86 + .22 * noise(A * 2, t * 30))[:, None], back[:, None]); u = ss(.865, .885, a); hn = lerp(hx('#d8c79c'), hx('#2c2522'), ss(.92, .99, a + .02 * noise(A, t * 20))[:, None]); C[i] = lerp(c, hn, u)
    L = [loft(P, C, -Z_, Z_, hx('#2f2723')), grip(-1, 1, -.062, .062, .0172, 0)]
    for s in (-1, 1): L += [lash((xs(u), 0, s * .83 * u), (0, 0, 1), rr, k, w * s, q) for u, rr, k, w, q in ((.115, .0175, 5, .020, '#a5372a'), (.150, .0172, 2, .007, '#c79a45'), (.40, .0150, 4, .016, '#a5372a'), (.62, .0128, 4, .016, '#a5372a'), (.845, .0092, 5, .018, '#a5372a'), (.868, .0088, 2, .006, '#c79a45'))]; L.append(tube([(xs(.955), 0, s * .83 * .955), (xs(.985) + .002, 0, s * .83 * .985), (xs(1) + .016, 0, s * .846)], [.0082, .0074, .0024], 7, 5, hx('#2c2522')))
    return L
add('hornBow', hornbow)
def ironarrow(): return arrow(-.42, .30, 2, '#c9c2b2') + [leaf(.312, .058, .0108, [(0, .34), (.20, 1), (.5, .72), (1, 0)], .0030, .0010, n=11), iron(lathe([(.0048, .286), (.0056, .288), (.0050, .300), (.0030, .318)], 8, '#6c7076'), 3)]
def bodkinarrow(): return arrow(-.42, .30, 5, '#8f3a2a') + [iron(lathe([(.0052, .288), (.0064, .300), (.0050, .322), (.0036, .350), (.0004, .388)], 4, '#8b9197'), 5, lambda p: ss(.33, .385, p[:, 2]) * .8), iron(lathe([(.0048, .280), (.0058, .282), (.0054, .292)], 8, '#6c7076'), 3)]
add('ironArrow', ironarrow, .6); add('bodkinArrow', bodkinarrow, .6)
O.save()

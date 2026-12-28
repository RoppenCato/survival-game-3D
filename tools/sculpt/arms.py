"""blender -b --factory-startup -P tools/sculpt/arms.py -- <work>/arms : the weapons of 2026-12-28 (Robin: a "Simple Throwing Axe" of stone and wood, and
"like 2handed mace, axe, sword, crossbow, morning star etc" for the arena). They lie as in hand.py: the right hand's grip at 0,0,0, the haft up z, the edge toward +x.
The crossbow points up z, is made with its upper side toward -x and turned at the end as the fist holds it (`turned`), and has no string: game/src/crossbow.gd spans it (its tips and its nut are written there)."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ch1kit as KIT
from ch1kit import *
G = borrow('ch1gear', KIT, ['H', 'peg', 'haft', 'lash', 'grip', 'CORD', 'nz', 'lathed', 'HIDE', 'iron', 'axehead'])
H = borrow('hand', LG, ['Z_', 'knapped', 'peg', 'haft', 'lash', 'grip', 'CORD'])
peg, haft, lash, grip, iron, lathed, axehead, knapped, HIDE = G.peg, G.haft, G.lash, G.grip, G.iron, G.lathed, G.axehead, H.knapped, G.HIDE
O = Set(sys.argv[sys.argv.index('--') + 1]); BRASS = '#b48d49'; STEEL = [hx('#dfe5e7'), hx('#c2c9cd'), hx('#aab1b6'), hx('#747b82'), hx('#676e75'), hx('#747b82'), hx('#aab1b6'), hx('#c2c9cd')] * 2
def add(name, make, far=.26):
    if want(name): s = join(make()); s.w[:] = 0; O.put(name, s, max(180, int(len(s.f) * far)), k=.55, ground=None)

# --- the throwing axe: a small ground greenstone in a cleft stick, lashed crosswise; a beginner's thing, no longer than his forearm
def throwaxe():
    zc = .222; f = Field((-.075, -.035, zc - .075), (.115, .035, zc + .075), .0030); X, Y, Z = f.grid()[1:]; t = np.clip((X + .045) / .125, 0, 1)
    f.d = np.maximum(np.maximum(np.abs(Y) - lerp(.0165, .0022, t ** 1.5), np.abs(Z - zc + .004 * t) - lerp(.0165, .0385, t ** 1.5)), np.maximum(X - .086 + 7 * (Z - zc + .004) ** 2, -X - .048)).astype(F)
    hd = knapped(f, 5, '#7f8c83', '#c5ccc0', 1300, lambda p: ss(.058, .080, p[:, 0] + 7 * (p[:, 2] - zc) ** 2) * .85)
    return haft(-.115, .278, .0135, ['#96724e'], 11, .008) + [hd, grip(-.115, .278, -.070, .045, .0160, .008), lash((.0, 0, zc - .030), (.12, .05, 1), .0185, 3, .020), lash((.0, 0, zc + .030), (-.12, .05, 1), .0180, 3, .018)] \
        + [cord([(-.026, s * .019, zc - .026 * q), (.004, s * .0215, zc), (.030, s * .0165, zc + .026 * q)], .0042, H.CORD) for s in (-1, 1) for q in (-1, 1)]
add('throwAxe', throwaxe)

# --- the dane axe: a broad thin blade on a long ash haft, held with both hands; a brass collar under the head, as one found in the Thames has
def daneaxe():
    zc = .800; arc = lambda Z: .196 - 2.9 * (Z - zc + .012) ** 2
    def prof(X): t = np.clip((X - .022) / .165, 0, 1); return zc - .021 - .104 * ss(.10, 1.05, t) ** 1.25, zc + .021 + .076 * ss(.16, 1.05, t) ** 1.35
    f, m = axehead(prof, .0125, zc, 3, box=(-.028, .205, zc - .135, zc + .110), vox=.0034); f.d = np.maximum(f.d, (lambda X, Y, Z: X - arc(Z))(*f.grid()[1:])).astype(F); m = f.mesh(2600); m = iron(m, 14, lambda p: ss(.034, .010, arc(p[:, 2]) - p[:, 0]), '#565b61', '#8b9197')
    ln = [cord([(x, s * (.0135 - .055 * (x - .03)), zc + dz * (1 + 5 * (x - .03))) for x in np.linspace(.034, .100, 7)], .0011, '#cfd3d2') for s in (-1, 1) for dz in (-.013, 0, .013)]      # silver laid in beside the eye
    return haft(-.500, .860, .0172, ['#a9835a'], 41, .012) + [m, iron(lathe([(.0168, -.500), (.0205, -.496), (.0212, -.470), (.0178, -.462)], 12, '#6c7076'), 3), lathe([(.0170, zc - .090), (.0196, zc - .086), (.0186, zc - .070), (.0196, zc - .040), (.0180, zc - .030)], 14, BRASS), lathe([(.0165, .842), (.0125, .864), (.001, .868)], 10, '#c3a37a')] \
        + ln + [grip(-.500, .860, -.055, .075, .0196, .012), grip(-.500, .860, -.400, -.270, .0196, .012), lash((.004, 0, .165), Z_, .0185, 4, .022, '#8f3a2a'), lash((.002, 0, -.180), Z_, .0185, 4, .022, '#8f3a2a')]
add('daneAxe', daneaxe)

# --- the great mace: an iron head set with blunt knobs in three rings, as the small bronze ones of the east have, on a haft as thick as a wrist
def maul():
    zc = .705; f = Field((-.095, -.095, zc - .115), (.095, .095, zc + .115), .0040); f.chain([(0, 0, zc - .088), (0, 0, zc - .045), (0, 0, zc + .045), (0, 0, zc + .088)], [.030, .047, .047, .032], .012)
    for j, z in enumerate((-.050, 0, .050)):
        for i in range(8 if j == 1 else 7): a = i / (8 if j == 1 else 7) * 6.2832 + j * .42; d = V(math.cos(a), math.sin(a), z * 3.2); f.limb(V(0, 0, zc + z) + unit(d) * .034, V(0, 0, zc + z) + unit(d) * (.076 if j == 1 else .070), .021, .0085, .006)
    m = iron(f.mesh(3400), 21, lambda p: ss(.066, .080, np.hypot(p[:, 0], p[:, 1])) * .38, '#474a4f', '#7f848a')
    lg = [board((s * .0245, 0, .470), (s * .0245, 0, .640), .020, .0045, (s, 0, 0), '#5b5f65', 3, 3, wear=0) for s in (-1, 1)]; [iron(b, 5) for b in lg]
    return [log((0, 0, -.480), (0, 0, .640), .0205, .0215, ['#6f4f36'], 17, 11, 14, .03, bend=.010, up=(1, 0, 0), knots=2), m, lathe([(.030, zc - .098), (.0345, zc - .094), (.0345, zc - .080), (.031, zc - .076)], 16, BRASS), iron(lathe([(.031, zc + .080), (.029, zc + .094), (.014, zc + .106), (.001, zc + .110)], 14, '#6c7076'), 9),
        iron(lathe([(.0205, -.485), (.0250, -.480), (.0255, -.452), (.0212, -.446)], 12, '#6c7076'), 3)] + lg + [peg((s * .027, 0, z), (s, 0, 0), .0045, .004, '#8b9197') for s in (-1, 1) for z in (.500, .560, .610)] + [iron(lathe([(.0225, z), (.0262, z + .003), (.0262, z + .015), (.0225, z + .018)], 14, '#6c7076'), 6) for z in (.468, .575)] \
        + [grip(-.480, .640, -.060, .080, .0232, .010), grip(-.480, .640, -.395, -.265, .0232, .010)]
add('maul', maul)

# --- the two-handed sword: a warrior's sword grown long, the same fuller, guard and lobed pommel, with room for both hands
def blade(L0, L1, w0, w1, h0, h1, full, n=40):
    T = np.linspace(0, 1, n); A = np.array([(1, 0), (.80, .42), (.44, .92), (.30, .55), (0, .42), (-.30, .55), (-.44, .92), (-.80, .42), (-1, 0), (-.80, -.42), (-.44, -.92), (-.30, -.55), (0, -.42), (.30, -.55), (.44, -.92), (.80, -.42)]); P, C = np.zeros((n, 16, 3)), np.zeros((n, 16, 3)); J = [3, 4, 5, 11, 12, 13]
    for i, t in enumerate(T): w = lerp(w0, w1, t) * (math.sqrt(max(0, 1 - ((t - .90) / .1005) ** 2)) if t > .90 else 1); h = lerp(h0, h1, t) * (1 if t < .92 else lerp(1, .4, (t - .92) / .08)); q = A.copy(); k = ss(full, full + .10, t); q[J, 1] = lerp(q[J, 1], np.array([1, 1.04, 1, -1, -1.04, -1]) * .98, k); P[i] = np.stack([q[:, 0] * w, q[:, 1] * h, np.full(16, lerp(L0, L1, t))], 1); c = np.array(STEEL) * (.90 + .16 * noise(np.arange(16) * .9, t * 17))[:, None]; c[J] = lerp(c[J], hx('#9aa1a6'), k); C[i] = c
    return loft(P, C, -Z_, Z_, hx('#8b9197'))
def bar(z, w, h, bend, seed):      # a guard: a rounded bar with brass let in
    T = np.linspace(-1, 1, 53); A = np.arange(10) / 10 * 6.283; P = np.array([np.stack([np.full(10, t * w), np.sign(np.cos(A)) * np.abs(np.cos(A)) ** .8 * h * 1.25 * math.sqrt(max(.10, 1 - abs(t) ** 7)) * (1 + .30 * abs(t) ** 3), z + bend * t * t + np.sign(np.sin(A)) * np.abs(np.sin(A)) ** .7 * h * math.sqrt(max(.10, 1 - abs(t) ** 7)) * (1 + .30 * abs(t) ** 3)], 1) for t in T]); C = np.array([np.tile(hx(BRASS) if i % 5 == 1 and 3 < i < 49 else hx('#54585e') * (.85 + .3 * noise(i * .7, seed)), (10, 1)) for i in range(53)]); return loft(P, C, -X_, X_, hx('#54585e'))
def longsword():
    z = -.262; f = Field((-.055, -.028, z - .070), (.055, .028, z + .006), .0023); [f.ell((x, 0, z + q), (r, .0155, h), .002) for x, q, r, h in ((-.0345, -.0200, .0118, .0125), (-.0182, -.0270, .0120, .0180), (0, -.0315, .0130, .0235), (.0182, -.0270, .0120, .0180), (.0345, -.0200, .0118, .0125))]; pm = iron(f.mesh(1500), 5)
    return [blade(.062, 1.060, .0315, .0205, .0066, .0036, .66), bar(.052, .112, .0118, .016, 3), bar(z - .004, .048, .0100, -.004, 4), pm, log((0, 0, z), (0, 0, .046), .0165, .0160, '#5a3d2a', 6, 10, 8, .01, squeeze=.78), grip(-1, 1, -.120, .040, .0172, 0), grip(-1, 1, -.252, -.140, .0168, 0),
        lathe([(.0150, -.139), (.0192, -.136), (.0198, -.130), (.0192, -.124), (.0150, -.121)], 14, BRASS)] + [cord([(x + s * .0002, .0120 * math.cos(q), z - .011 - dz * max(0, math.sin(q))) for q in np.linspace(-.05, 3.19, 9)], .0017, BRASS) for s in (-1, 1) for x, dz in ((s * .0100, .0340), (s * .0268, .0230))]
add('longSword', longsword)

# --- the morning star: a ball of iron set with spikes, on a short stout haft bound under it
def aimed(d): d = unit(d); u = unit(np.cross(d, V(.31, .87, .13))); return np.stack([u, np.cross(d, u), d], 1)
def morningstar():
    c = V(0, 0, .462); R = .0455; b = lathe([(.012, -.0445), (.026, -.0375), (.0385, -.0245), (.0450, -.0080), (.0450, .0080), (.0385, .0245), (.026, .0375), (.012, .0445), (.001, .0460)], 22, '#6c7076', tuple(c)); L = [iron(b, 31, None, '#44474c', '#7d8288')]; D = [V(0, 0, 1)]
    for z, n, o in ((.60, 5, 0), (.02, 7, .3), (-.52, 5, .5)): D += [V(math.cos(a) * math.sqrt(1 - z * z), math.sin(a) * math.sqrt(1 - z * z), z) for a in np.arange(n) / n * 6.2832 + o]
    for i, d in enumerate(D): l = .052 if i == 0 else .037; s = lathed([(.0105, -.004), (.0098, .002), (.0062, l * .45), (.0008, l)], 7, '#8b9197', aimed(d), tuple(c + d * (R - .002))); L.append(iron(s, i, lambda p, d=d: ss(R + .014, R + .034, (p - c) @ d) * .8, '#5b5f65', '#92989d')); L.append(lathed([(.0135, -.003), (.0128, .0015), (.0095, .0030)], 9, '#5b5f65', aimed(d), tuple(c + d * (R - .001))))
    return haft(-.200, .425, .0178, ['#7a573b'], 19, .008) + L + [iron(lathe([(.0180, .330), (.0208, .334), (.0200, .372), (.0215, .404), (.0180, .420)], 14, '#6c7076'), 8), lathe([(.0205, .404), (.0238, .407), (.0238, .414), (.0205, .417)], 14, BRASS), iron(lathe([(.0180, -.204), (.0222, -.199), (.0222, -.180), (.0185, -.175)], 12, '#6c7076'), 5)] + [peg((s * .0195, 0, .352), (s, 0, 0), .004, .0035, '#8b9197') for s in (-1, 1)] + [grip(-.200, .425, -.100, .060, .0205, .008), lash((0, 0, .305), Z_, .0195, 4, .024, HIDE)]
add('morningStar', morningstar)

# --- the seax: one edge, a thick back that breaks down to the point, a twisted band in the iron; a handle of antler and no guard
def seax():
    n, L0, L1 = 46, .052, .525; T = np.linspace(0, 1, n); P, C = np.zeros((n, 14, 3)), np.zeros((n, 14, 3))
    for i, t in enumerate(T):
        back = -.0185 if t < .66 else lerp(-.0185, .0205, ((t - .66) / .34) ** 1.08); edge = .0225 + .0030 * math.sin(t * 2.6) - (.0045 * ss(.86, 1, t)); w = max(edge - back, .0008); h = .0040 * (1 if t < .70 else lerp(1, .30, (t - .70) / .30)); u = np.array([0, .10, .34, .40, .58, .64, .93, 1.0]); y = np.array([.72, 1, 1, .96, .74, .68, .16, 0]) * h; x = back + u * w; z = np.full(14, lerp(L0, L1, t))
        P[i] = np.stack([np.concatenate([x, x[1:7][::-1]]), np.concatenate([y, -y[1:7][::-1]]), z], 1); g = .90 + .18 * noise(np.arange(8) * .8, t * 15); tw = .5 + .5 * math.sin(t * 95); c = np.array([hx('#6d737a'), hx('#7b8188'), hx('#7b8188'), lerp(hx('#4b4f55'), hx('#a9b0b4'), tw), lerp(hx('#4b4f55'), hx('#a9b0b4'), 1 - tw), hx('#949ba1'), hx('#c9d0d3'), hx('#e2e8ea')]) * g[:, None]; C[i] = np.concatenate([c, c[1:7][::-1]])
    q = lambda z: 1 + .10 * math.sin((z + .10) * 34); hd = lathe([(.0150, -.112), (.0195, -.106), (.0180, -.088), (.0155, -.055), (.0158, -.010), (.0168, .030), (.0172, .040)], 16, '#d3bd92', sq=(1.12, .78)); hd.normals(); g = fbm(hd.p[:, 0] * 60, hd.p[:, 1] * 60, hd.p[:, 2] * 14); hd.c = lerp(hx('#b0935f'), hx('#ead9b4'), ss(.3, .66, g)[:, None]); rings = [cord([(math.cos(a) * r * 1.14, math.sin(a) * r * .80, z) for a in np.linspace(0, 6.3, 15)], .0012, '#5a4227') for z, r in ((-.080, .0174), (-.074, .0170), (.018, .0166), (.024, .0168))]
    return [loft(P, C, -Z_, Z_, hx('#8b9197')), hd, lathe([(.0172, .038), (.0192, .040), (.0192, .052), (.0150, .056)], 16, BRASS, sq=(1.12, .72)), lathe([(.0145, -.116), (.0200, -.112), (.0200, -.105), (.0170, -.102)], 16, BRASS, sq=(1.12, .78)), peg((0, 0, -.115), -Z_, .0045, .004, '#8b9197')] + rings
add('seax', seax)

# --- the crossbow: an elm bow across a stock of ash, a nut of antler, a long iron trigger under it and a stirrup for his foot
def crossbow():
    K = np.array([(-.330, -.024, .029, .0180), (-.290, -.025, .028, .0185), (-.200, -.025, .022, .0165), (-.110, -.023, .017, .0150), (0, -.022, .016, .0148), (.055, -.024, .022, .0165), (.095, -.026, .030, .0215), (.165, -.026, .030, .0215), (.225, -.025, .022, .0175), (.340, -.024, .020, .0165), (.400, -.026, .024, .0195), (.436, -.024, .020, .0180)]); n = 40; T = np.linspace(-.330, .436, n); P, C = np.zeros((n, 12, 3)), np.zeros((n, 12, 3)); A = np.arange(12) / 12 * 6.2832 + .26
    for i, z in enumerate(T):
        a, b, w = [np.interp(z, K[:, 0], K[:, j]) for j in (1, 2, 3)]; sg = lambda v, p: np.sign(v) * np.abs(v) ** p; P[i] = np.stack([(a + b) / 2 + sg(np.cos(A), .62) * (b - a) / 2, sg(np.sin(A), .62) * w, np.full(12, z)], 1); g = noise(A * 1.7, np.full(12, z * 7), 3); C[i] = lerp(hx('#6f4c31'), hx('#a97d52'), ss(.25, .75, g)[:, None]) * (.88 + .2 * noise(A * 5, z * 40))[:, None]
    L = [loft(P, C, -Z_, Z_, hx('#a98358'))]; m = 47; T = np.linspace(-1, 1, m); A = np.arange(8) / 8 * 6.283 + .39; P, C = np.zeros((m, 8, 3)), np.zeros((m, 8, 3))
    for i, t in enumerate(T): a = abs(t); r = lerp(.0145, .0070, a ** 1.2); P[i] = np.stack([-.006 + np.sin(A) * r * 1.35, np.full(8, t * .365), .405 - .078 * a ** 1.7 + .020 * ss(.88, 1, a) + np.cos(A) * r * .85], 1); g = .82 + .36 * noise(A, np.full(8, t * 9 + 3)); C[i] = lerp(lerp(hx('#7b4d2f'), hx('#d9b480'), ss(-.15, .55, np.cos(A))[:, None]) * g[:, None], hx('#2f2723'), ss(.93, .945, a))
    L.append(loft(P, C, -Y_, Y_, hx('#2f2723'))); tips = lambda u: .405 - .078 * u ** 1.7
    L += [lash((-.006, s * .365 * u, tips(u)), (0, 1, -.35 * s * u), r, 4, .018, '#8f3a2a') for s in (-1, 1) for u, r in ((.42, .0165), (.80, .0125))]
    for s in (-1, 1): L += [cord([(-.034, s * .010, .372), (-.030, s * .030, .400), (-.010, s * .034, .428), (.018, s * .024, .436), (.030, s * .006, .400), (.026, -s * .020, .372)], .0052, H.CORD), cord([(-.033, -s * .004, .436), (-.030, s * .024, .420), (-.010, s * .036, .392), (.020, s * .026, .372), (.029, 0, .392)], .0052, H.CORD)]
    L.append(lathed([(.0005, -.0105), (.0125, -.0105), (.0135, 0), (.0125, .0105), (.0005, .0105)], 14, '#e6d7b4', np.array([[1, 0, 0], [0, 0, 1], [0, -1, 0]], float), (-.0235, 0, .125))); L.append(lathe([(.0005, 0)] * 2, 3, '#000000') if 0 else peg((0, .0205, .125), Y_, .0050, .004, '#8b9197')); L.append(peg((0, -.0205, .125), -Y_, .0050, .004, '#8b9197'))
    L += [board((-.0262, 0, .150), (-.0262, 0, .434), .0085, .0022, (-1, 0, 0), '#3a291d', 5, 3, wear=0), iron(tube([(.024, 0, .128), (.038, 0, .112), (.046, 0, .070), (.049, 0, .010), (.054, 0, -.060), (.050, 0, -.105)], [.0052, .0056, .0052, .0050, .0050, .0060], 7, 14, hx('#6c7076')), 4)]
    L.append(iron(tube([(0, s * y, z) for s, y, z in ((-1, .017, .405), (-1, .024, .438), (-1, .052, .462), (-1, .058, .500), (-1, .040, .524), (1, 0, .530), (1, .040, .524), (1, .058, .500), (1, .052, .462), (1, .024, .438), (1, .017, .405))], [.0056], 7, 44, hx('#6c7076')), 7)); L += [iron(lathed([(.0010, 0), (.0245, .0005), (.0245, .0030), (.0010, .0036)], 14, '#6c7076', np.array([[0, 0, 1], [1, 0, 0], [0, 1, 0]], float) * np.array([[1], [1], [1]]), (0, s * .0210, .125)), 6) for s in ()]
    return L + [lash((-.002, 0, -.150), Z_, .0225, 3, .014, HIDE), lash((.000, 0, .245), Z_, .0250, 3, .016, HIDE), iron(lathe([(.0005, 0), (.0230, .001), (.0215, .010)], 12, "#6c7076", (.002, 0, -.334), sq=(1.32, .90)), 2)]
def turned(L, a=math.radians(-110)):      # as the fist holds it, with the forearm coming from below on the right: its upper side to (.34, .94)
    R = np.array([[math.cos(a), -math.sin(a), 0], [math.sin(a), math.cos(a), 0], [0, 0, 1]])
    for q in L: q.p = q.p @ R.T
    return L
add('crossbow', lambda: turned(crossbow()))
add('crossbowPic', lambda: crossbow() + [cord([(-.006, s * .357, .345), (-.026, s * .012, .128)], .0036, '#d9c9a0') for s in (-1, 1)])      # drawn, for the bag's picture alone
def bolt():
    a = [log((0, 0, -.185), (0, 0, .152), .0062, .0056, '#c9a878', 5, 7, 4, .02)]
    for s in (-1, 1): d = V(0, s, 0); P = np.array([[d * .005 + Z_ * -.172, d * .021 + Z_ * -.180], [d * .005 + Z_ * -.120, d * .020 + Z_ * -.125], [d * .005 + Z_ * -.062, d * .006 + Z_ * -.064]]); a.append(sheet(P, np.repeat(hx('#9c5a3a')[None, None], 3, 0).repeat(2, 1) * np.array([.85, 1.12])[None, :, None], .0018))
    return a + [lash((0, 0, -.176), Z_, .0066, 2, .010, '#4d3325'), lash((0, 0, -.062), Z_, .0064, 2, .008, '#4d3325'), iron(lathe([(.0062, .140), (.0082, .142), (.0076, .160)], 9, '#6c7076'), 3), iron(lathe([(.0070, .158), (.0112, .172), (.0088, .188), (.0005, .222)], 4, '#8b9197'), 5, lambda p: ss(.180, .215, p[:, 2]) * .8)]
add('bolt', bolt, .6)
add('bowstring', lambda: [cord([(0, 0, 0), (0, 0, .5), (0, 0, 1)], .0030, '#d9c9a0')], 1)      # one strand, a metre long, drawn out to where it goes
O.save()

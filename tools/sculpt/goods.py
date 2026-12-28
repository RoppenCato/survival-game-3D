"""blender -b --factory-startup -P tools/sculpt/goods.py -- data/goods : what the bag holds and nothing showed until now (Murray, AD, 2026-12-28): hide, sinew, antler,
berries (red, as on the bush), a rack of venison, roast meat, split elm, a loom's parts, blood in a horn, and what one eats with. A piece is named after the thing in goods.js and play.js.
Goods lie on the ground, z 0, their middle over 0. What is held (spoon, cup, bowl) has the hand's middle at 0,0,0, as in hand.py."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ch1kit import *
H = borrow('hand', LG, ['Z_', 'CORD', 'lash', 'meat']); lash, CORD = H.lash, H.CORD
O = Set(sys.argv[sys.argv.index('--') + 1]); rs = np.random.RandomState; TAU = 2 * math.pi
def add(name, make, vox=None, k=.5, ground=0, far=.28):
    if not want(name): return
    s = join(make()); s.normals() if s.n is None else None; O.put(name, s, int(len(s.f) * far), vox, k, ground); print('GOODS', name, len(s.f), s.p.min(0).round(3), s.p.max(0).round(3))
def n3(p, k, o=0): return noise(p[:, 0] * k + o, p[:, 1] * k, p[:, 2] * k)
# ---- a hide, rolled with the hair inside and tied twice: the roll is one long strip wound up, its outer end ragged
def hide():
    nt, nx = 70, 22; T = np.linspace(0, 1, nt); X = np.linspace(-1, 1, nx); P, C = np.zeros((nt, nx, 3)), np.zeros((nt, nx, 3)); r = rs(4)
    for i, t in enumerate(T):
        a = -TAU * 3.15 * t + .5; q = lerp(.062, .017, t)
        for j, x in enumerate(X):
            w = .165 * (1 + .10 * (noise(t * 9, j * 0 + (x > 0) * 7, 3) - .5) + .03 * math.sin(t * 40 + x)); tie = 1 - .13 * sum(math.exp(-((x * w - o) / .020) ** 2) for o in (-.075, .080)); rr = q * tie * (1 + .10 * (noise(math.cos(a) * 1.4 + 5, math.sin(a) * 1.4, x * 2) - .5)); end = ss(.05, 0, t); P[i, j] = (x * w, math.cos(a) * rr * 1.10 + end * .010, math.sin(a) * rr * .92 + end * .012 * noise(x * 6, 1, 2))
            g = noise(x * 5 + 2, t * 26, 1); C[i, j] = lerp(hx('#7d5233'), hx('#a87646'), g) * (.86 + .2 * noise(x * 26, t * 90, 4)); C[i, j] = lerp(C[i, j], hx('#d3b083'), ss(.90, 1, abs(x)) * .75)
    s = sheet(P, C, .0050); s.p[:, 2] -= s.p[:, 2].min(); z = .056
    L = [s] + [tube([V(o + .004 * math.sin(k * .7), math.cos(k / 16 * TAU) * .0640, z + math.sin(k / 16 * TAU) * .0545) for k in range(33)], [.0046], 5, 36, hx(CORD)) for o in (-.075, .080)]
    return L + [tube([V(o, .012 * s_, .108), V(o + .012, .030 * s_, .118), V(o + .016 * s_, .054 * s_, .098)], [.0040, .0030], 5, 8, hx(CORD)) for o in (-.075, .080) for s_ in (-1, 1)]
# ---- sinew: long pale strands from along the back, dried, twisted into a hank and bound at its middle
def sinew():
    r = rs(7); L = []
    for i in range(26):
        a, q = r.uniform(0, TAU), math.sqrt(r.rand()); y, z = math.cos(a) * q, math.sin(a) * q; ph = r.uniform(0, TAU); n = 11; U = np.linspace(-1, 1, n); w = .160 * r.uniform(.82, 1.06)
        P = [V(u * w, (y * .006 + .026 * y * abs(u) ** 1.2) + .004 * math.sin(u * 7 + ph) * abs(u), max(.004, .017 + z * .006 + .014 * z * abs(u) ** 1.2 - .012 * abs(u) ** 2)) for u in U]; c = lerp(hx('#e9dcba'), hx('#c39f6c'), r.rand() ** 1.5)
        s = lock(P, [.0052, .0064, .0060, .0062, .0010], [.0022, .0026, .0022], V(0, y, z + .3), 12, .2, 5); s.c = np.clip(c * (.80 + .4 * n3(s.p, 60, i))[:, None], 0, 1); L.append(s)
    return L + [tube([V(-.016 + .032 * k / 60, math.cos(k / 12 * TAU) * .0125, .017 + math.sin(k / 12 * TAU) * .0125) for k in range(61)], [.0030], 5, 62, hx('#a8834f'))]
# ---- an antler cast or cut: the burr, the beam's curve, four tines; brown in its furrows, rubbed pale at the points
def antler():
    f = Field((-.30, -.17, -.03), (.32, .20, .13), .0050); beam = [(-.265, -.035, .030), (-.18, -.075, .034), (-.05, -.080, .044), (.09, -.035, .056), (.19, .040, .058), (.262, .120, .046)]; f.chain([tuple(spline(np.array(beam), u)) for u in np.linspace(0, 1, 14)], [.0215, .0185, .0165, .0165, .0160, .0155, .0150, .0145, .0140, .0135, .0120, .0100, .0072, .0035], .006)
    for a, b, c, r0 in (((-.225, -.058, .034), (-.215, .015, .066), (-.150, .085, .092), .0125), ((-.13, -.080, .038), (-.095, -.010, .070), (-.025, .050, .088), .0108), ((.075, -.040, .056), (.110, .030, .088), (.090, .100, .106), .0112), ((.185, .036, .058), (.235, .020, .078), (.292, .032, .092), .0100)): f.chain([tuple(spline(np.array([a, b, c]), u)) for u in np.linspace(0, 1, 8)], [r0, r0 * .95, r0 * .88, r0 * .80, r0 * .70, r0 * .55, r0 * .36, .0022], .010)
    f.ell((-.268, -.034, .030), (.0125, .0300, .0290), .006); f.push(lambda X, Y, Z: .0026 * (noise(X * 14, Y * 95, Z * 95) - .5) + .0016 * (noise(X * 90, Y * 90, Z * 90) - .5)); m = f.mesh(3600); m.normals(); p = m.p
    tip = np.zeros(len(p))
    for t in ((.262, .120, .046), (-.150, .085, .092), (-.025, .050, .088), (.090, .100, .106), (.292, .032, .092)): tip = np.maximum(tip, ss(.085, .008, np.linalg.norm(p - V(*t), axis=1)))
    g = noise(p[:, 0] * 14, p[:, 1] * 95, p[:, 2] * 95); m.c = lerp(hx('#5b422d'), hx('#a5835a'), ss(.25, .75, g)[:, None]); m.c = lerp(m.c, hx('#efe2c4'), (tip * .9)[:, None]); m.c = lerp(m.c, hx('#dccbaa'), (ss(-.272, -.279, p[:, 0]))[:, None]); return [m]
# ---- a handful of berries on a folded bit of birch bark, a leaf or two among them
def berries():
    n, k = 25, 7; A = np.linspace(0, TAU, n); P, C = np.zeros((n, k, 3)), np.zeros((n, k, 3)); fold = lambda a: 1 + .16 * math.cos(2 * a) + .04 * math.sin(3 * a + 1)
    for i, a in enumerate(A):
        for j, u in enumerate(np.linspace(0, 1, k)): r = lerp(.018, .078, u) * fold(a); P[i, j] = (math.cos(a) * r, math.sin(a) * r * .86, .004 + .046 * u ** 1.7 * (1 + .22 * math.cos(2 * a))); g = noise(a * 1.2, u * 24, 2); C[i, j] = lerp(hx('#c98e5c'), hx('#a56a40'), g)
    bark = sheet(P, C, .0034); bark.normals(); out = (bark.n * np.concatenate([bark.p[:, :2], bark.p[:, 2:] * 0], 1)).sum(1) > 0; w = n3(bark.p, 55, 4); bark.c = np.where(out[:, None], lerp(hx('#e8e2d3'), hx('#4a4038'), (ss(.70, .78, w) * .8)[:, None]), bark.c)
    r = rs(3); L = [bark]; put = []
    for _ in range(900):
        a, q = r.uniform(0, TAU), .066 * math.sqrt(r.rand()); x, y = math.cos(a) * q, math.sin(a) * q * .86; b = r.uniform(.0088, .0112); z = .018 + .4 * q * q / .066 + .024 * (1 - (q / .066) ** 2)
        near = [(o, g) for o, g in put if math.hypot(x - o[0], y - o[1]) < (b + g) * .84]
        if near: continue
        put.append((V(x, y, z), b)); c = lerp(hx('#96191a'), hx('#cb3a2b'), r.rand()); s = ball((x, y, z), (b, b, b * .94), r.randint(1, 999), c, 11, 8, .03, 0); d = unit(V(r.normal(0, .5), r.normal(0, .5), 1)); h = ((s.p - V(x, y, z)) @ d) / b; s.c = np.clip(c[None] * (.80 + .30 * (h[:, None] * .5 + .5)), 0, 1); s.c = np.where((h > .84)[:, None], hx('#4a1512'), s.c); L.append(s)
        if len(put) > 46: break
    for a, l in ((.5, .036), (2.7, .032), (4.4, .030)):
        d = V(math.cos(a), math.sin(a), 0); o = d * .036 + V(0, 0, .050); s = lock([o - d * .012, o + d * l * .4 + Z_ * .008, o + d * l + Z_ * .002], [.003, .013, .012, .002], [.0012, .0012], Z_, 8, .25, 6); s.c = np.clip(hx('#6f8f3c') * (.85 + .3 * n3(s.p, 80))[:, None], 0, 1); L.append(s)
    return L
# ---- a rack of venison: the ribs' ends bare, lean dark meat under them, a thin cap of fat; roasted brown and crisp
def rack(done):
    f = Field((-.15, -.10, -.01), (.15, .10, .10), .0046); [f.ell((x, .012 + .004 * math.sin(x * 40), .040), (.032, .050, .037), .030) for x in np.linspace(-.105, .105, 7)]; g = lambda X, Y, Z: noise(X * 60, Y * 14 + 4, Z * 50) - .5; f.push(lambda X, Y, Z: .0050 * g(X, Y, Z) + (.0044 if done else .0016) * (noise(X * 48, Y * 48, Z * 48) - .5)); m = f.mesh(2600); m.normals(); p = m.p; st = g(p[:, 0], p[:, 1], p[:, 2]) + .5; n1 = fbm(p[:, 0] * 12 + 8, p[:, 1] * 12, p[:, 2] * 12); fat = ss(.55, .9, m.n[:, 2] + .9 * (n1 - .5)) * ss(.055, .02, p[:, 1])
    if done: c = lerp(hx('#55311f'), hx('#86532f'), n1[:, None]) * (.75 + .5 * st)[:, None]; c = lerp(c, hx('#b58146'), (fat * .7)[:, None]); c = lerp(c, hx('#2f170e'), (ss(.55, .74, fbm(p[:, 0] * 20 + 5, p[:, 1] * 20, p[:, 2] * 20)) * .75)[:, None])
    else: c = lerp(hx('#561a20'), hx('#7d2c2e'), st[:, None]) * (.85 + .28 * n1)[:, None]; c = lerp(c, hx('#dfcdb0') * (.88 + .18 * st)[:, None], (fat * .85)[:, None])
    m.c = c; L = [m]; b = hx('#d6bd93' if done else '#efe5cf')
    for i, x in enumerate(np.linspace(-.100, .100, 7)):
        q = .004 * math.sin(i * 2.3); s = tube([V(x, .030, .040), V(x + q, .068, .058), V(x + q * 2, .104, .072 + .004 * math.sin(i * 3.1)), V(x + q * 2.4, .124 + q, .072)], [.0070, .0062, .0066, .0054], 8, 12, b, cap=True); s.c = np.clip(s.c * lerp(.62, 1, ss(.060, .085, s.p[:, 1]))[:, None], 0, 1); L.append(s)
    return L
def lay(L, dz=0):    # on the ground, its middle over 0
    s = join(L); s.p = s.p - V(*( (s.p.min(0) + s.p.max(0)) / 2)[:2], s.p[:, 2].min() - dz); s.normals(); return [s]
# ---- split elm: a round riven in three, the heartwood red brown, held together by two withies as one carries it
def elm():
    L = []; c0 = V(0, 0, .078)
    for a, sd, dx in ((-1.45, 5, 0), (.62, 9, .016), (2.68, 14, -.012)): o = c0 + V(0, math.cos(a), math.sin(a)) * .009; s = riven(tuple(o + V(-.21 + dx, 0, 0)), tuple(o + V(.21 + dx, 0, 0)), .066, a, 1.85, 'oak', sd); c = s.c.mean(1, keepdims=True); s.c = np.clip(lerp(s.c, c * np.array([[1.20, .93, .72]]), .55), 0, 1); L.append(s)
    for o in (-.105, .110): L += [tube([c0 + V(o + .006 * (k / 24 - .5) + d, math.cos(k / 24 * TAU) * .0785, math.sin(k / 24 * TAU) * .0785) for k in range(25)], [.0050], 6, 26, hx('#6f5a3a')) for d in (0, .010)]; L.append(tube([c0 + V(o + .004, .030, .072), c0 + V(o + .016, .008, .088), c0 + V(o + .030, -.030, .084)], [.0048, .0030], 6, 8, hx('#6f5a3a')))
    return L
# ---- what a loom needs besides its frame: the heddle rod with its loops of thread, the sword beater, a shuttle, four ringed weights of burnt clay
def loom_parts():
    L = [log((-.30, -.045, .016), (.30, -.040, .016), .0115, .0100, '#a07a4c', 5, 9, 10, .04), board((-.27, .012, .010), (.21, .022, .010), .046, .010, (0, 0, 1), '#8d6642', 8, 8, end='#b98f5f'), log((-.36, .016, .012), (-.25, .013, .011), .0110, .0120, '#8d6642', 6, 8, 4, .02)]
    for i in range(26): x = -.235 + i * .0185; a = .5 * math.sin(i * 1.9); L.append(tube([V(x + .002 * a + math.sin(k / 8 * TAU) * .0022, -.045 + math.cos(k / 8 * TAU) * .0145 - (.018 + .008 * a if k in (4,) else 0), max(.003, .016 + math.sin(k / 8 * TAU) * .0135)) for k in range(9)], [.0022], 4, 12, hx('#d9cba6')))
    for i, (x, y, z, q) in enumerate(((-.12, .085, .016, 0), (-.02, .100, .016, .3), (.085, .088, .016, -.2), (.030, .076, .044, .35))):
        A = np.linspace(0, TAU, 25); s = tube([V(x + math.cos(a) * .031, y + math.sin(a) * .031, z + q * .012 * math.sin(a)) for a in A], [.0165], 9, 24, hx('#a8674a')); s.c = np.clip(lerp(hx('#8f553c'), hx('#bd7f5c'), n3(s.p, 34, i)[:, None]) * (.86 + .24 * n3(s.p, 110, i))[:, None], 0, 1); s.p = s.p + (s.p - V(x, y, z)) * (.06 * (n3(s.p, 40, i + 3) - .5))[:, None]; s.normals(); L.append(s)
    return L
# ---- the wolf's blood, kept in a small horn with a wooden stopper, the thong to hang it by; a smear at its mouth says what is in it
def blood():
    ax = np.array([(.075, .012, .027), (.030, -.016, .026), (-.025, -.018, .022), (-.072, .006, .015), (-.098, .040, .009)]); T = np.linspace(0, 1, 26); Q = [V(*spline(ax, t)) for t in T]; R = np.interp(T, [0, .3, .65, .9, 1], [.0265, .0235, .0165, .0085, .0040]); s = tube(Q, list(R), 14, 40, hx('#8a7456'), cap=True); u = (s.p[:, 0] + .098) / .173; g = noise(s.p[:, 0] * 9, s.p[:, 1] * 70, s.p[:, 2] * 70); s.c = lerp(lerp(hx('#c9b48a'), hx('#8c6c45'), g[:, None]), hx('#2c231c'), (ss(.55, .05, u + .2 * (g - .5)) * .92)[:, None]); s.c = lerp(s.c, hx('#6e1717'), (ss(.86, .99, u + .22 * (n3(s.p, 60, 2) - .5)) * .8)[:, None]); d = unit(Q[0] - Q[1])
    L = [s, tube([Q[0] - d * .004, Q[0] + d * .010, Q[0] + d * .017, Q[0] + d * .030], [.0225, .0205, .0130, .0120], 12, 10, hx('#a97c4e'), cap=True)]; at = lambda t: (V(*spline(ax, t)), float(np.interp(t, T, R)))
    for t in (.10, .74): q, r = at(t); e = unit(V(*spline(ax, t + .02)) - q); a_, b_ = unit(np.cross(e, Z_)), Z_; L.append(tube([q + e * .004 * (k / 20 - 1) + (a_ * math.cos(k / 10 * TAU) + b_ * math.sin(k / 10 * TAU)) * (r + .0018) for k in range(41)], [.0024], 5, 42, hx('#4b3322')))
    q0, r0 = at(.10); q1, r1 = at(.74); return L + [tube([q0 + V(0, -r0, 0), q0 + V(.010, -.052, -.020), V(-.010, -.078, .004), q1 + V(-.012, -.055, -.008), q1 + V(0, -r1, 0)], [.0024], 5, 40, hx('#4b3322'))]
# ---- eating: a turned bowl of stew (the hand's middle under its foot), a wooden spoon and a turned cup, held as in hand.py
def spoon():
    P = [V(0, 0, -.060), V(.001, 0, .010), V(0, 0, .070), V(-.004, 0, .092)]; h = lock(P, [.0072, .0058, .0056, .0070], [.0046, .0042, .0044, .0050], X_, 14, .1, 8); n, k = 17, 6; A = np.linspace(0, TAU, n); Pb = np.array([[V(-.006 - .0125 * math.sqrt(max(0, 1 - u * u)), math.sin(a) * .0205 * u, .114 + math.cos(a) * .0270 * u) for u in np.linspace(.02, 1, k)] for a in A]); b = sheet(Pb, np.broadcast_to(hx('#c39360'), Pb.shape).copy(), .0036); L = [h, b, ball((-.001, 0, -.063), (.0068, .0085, .0070), 2, hx('#b98a55'), 9, 6, .05, 0)]
    for s in L: s.normals(); s.c = np.clip(lerp(hx('#a5754a'), hx('#d3a871'), noise(s.p[:, 0] * 60 + 3, s.p[:, 1] * 60, s.p[:, 2] * 22)[:, None]), 0, 1)
    return L
def wood_c(a, b, k=26): return lambda A, z, i: lerp(hx(a), hx(b), noise(np.cos(A) * 1.6 + z * 34, np.sin(A) * 1.6, z * k)[:, None])
def bowl():
    prof = [(.001, 0), (.034, 0), (.037, .003), (.037, .009), (.056, .017), (.074, .036), (.081, .056), (.0815, .062), (.077, .062), (.075, .055), (.069, .040)]; b = lathe(prof, 28, wood_c('#8a5f3a', '#c19360')); r = rs(8); S = [b, lathe([(.0755, .0500), (.050, .0520), (.022, .0528), (.001, .0528)], 24, lambda A, z, i: lerp(hx('#7a4824'), hx('#ab7038'), noise(np.cos(A) * (4 - i), np.sin(A) * (4 - i), 4)[:, None]))]; pl = []
    for c, q, h, n in (('#7c4a2c', .014, .010, 4), ('#e6d9b0', .011, .007, 4), ('#6d3a5c', .009, .006, 3), ('#7f9a45', .0045, .003, 9)):
        for i in range(n):
            for _ in range(40):
                a, d = r.uniform(0, TAU), .060 * math.sqrt(r.rand()); p = V(math.cos(a) * d, math.sin(a) * d, .0528)
                if all(math.hypot(*(p - o)[:2]) > (q + g) * .85 for o, g in pl): pl.append((p, q)); S.append(ball(p, (q, q * r.uniform(.7, 1), h), i + 1, hx(c) * r.uniform(.9, 1.1), 8, 5, .22, 0)); break
    return S
def cup():
    L = [lathe([(.001, -.048), (.026, -.048), (.0285, -.044), (.0290, -.036), (.0335, -.020), (.0350, .010), (.0345, .042), (.0325, .046), (.0305, .042), (.0300, .020)], 22, wood_c('#7d5535', '#b58655')), lathe([(.0302, .024), (.015, .024), (.001, .024)], 18, lambda A, z, i: np.tile(hx('#b98a3c'), (len(A), 1)))]
    return L + [lathe([(.0352 - .0012 * (z < -.02) * 3, z - .002), (.0366 - .0012 * (z < -.02) * 3, z), (.0352 - .0012 * (z < -.02) * 3, z + .002)], 22, wood_c('#5d3d26', '#79522f')) for z in (.030, .036)]
add('leather', hide); add('sinew', sinew); add('antler', antler); add('berries', berries, k=.35, far=.35); add('venison', lambda: lay(rack(False))); add('roastVenison', lambda: lay(rack(True))); add('boarMeat', lambda: lay(H.meat(False))); add('roastBoar', lambda: lay(H.meat(True)))
add('elmWood', elm); add('loomParts', loom_parts); add('wolfBlood', blood); add('spoon', spoon, ground=None, k=.3); add('bowl', bowl, ground=None, k=.4, far=.4); add('cup', cup, ground=None, k=.4, far=.5)
O.save()

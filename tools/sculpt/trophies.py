"""blender -b --factory-startup -P tools/sculpt/trophies.py -- <work>/trophies : the rare things a beast can give, and what is made of them (Robin, 2026-12-30: "Boar should have a chance to give a tusk. Tusk can make a dagger").
A boar's lower tusk, a wolf's long tooth, the little cross of bone out of a stag's heart; the tusk as a dagger, three teeth on a cord for the neck. All at their true size.
What lies on the ground has it at z 0 and its middle over 0. The dagger lies as in hand.py: the right hand's grip at 0,0,0, the blade up z, its edge toward +x; what it is worn in is `sheathTusk` in scabbards.py,
which follows the same bow (`bow`). ONLY=a,b makes only those. Into the game: sh tools/sculpt/one.sh trophies <work>; the pictures: tools/art/icon.py, then tools/ui/lit.py."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ch1kit as KIT
from ch1kit import *
H = borrow('hand', LG, ['lash', 'CORD']); A1 = borrow('arms', KIT, ['aimed']); lash, aimed = H.lash, A1.aimed
O = Set(sys.argv[sys.argv.index('--') + 1]); SINEW, LEATHER = '#dccba2', '#6b4227'
def add(name, make, far=.24, ground=None, k=.55):
    if want(name): s = join(make()); s.w[:] = 0; O.put(name, s, max(160, int(len(s.f) * far)), k=k, ground=ground)

def grown(P, wide, thick, out, section, paint, back=None, end=None):
    """a tooth: along the points P, half as wide as `wide` toward out(i) and half as thick as `thick` across it; section(t) gives its outline there as corners (u, v) in -1..1; paint(t, u, v, p) its colours.
    back: rings laid inside its root first, each (which ring, how large, how far in, colour), so that it is hollow"""
    n = len(P); D = np.gradient(P, axis=0); D /= np.linalg.norm(D, axis=1, keepdims=True); R, C = [], []
    for i, t in enumerate(np.linspace(0, 1, n)):
        U = out(i); U = unit(U - D[i] * (U @ D[i])); N = np.cross(D[i], U); q = section(t); r = P[i] + U * (q[:, :1] * wide(t)) + N * (q[:, 1:] * thick(t))
        if i == 0:
            for size, deep, c in back or []: R.append(P[0] + (r - P[0]) * size + D[0] * deep); C.append(np.tile(hx(c), (len(q), 1)))
        R.append(r); C.append(paint(t, q[:, 0], q[:, 1], r))
    return loft(np.array(R), np.array(C), -D[0], D[-1], C[0][0] if not back else hx(back[0][2]), caps=True)
def fibres(p, u, seed, f=260): return noise(u * 5 + seed, p[:, 0] * 22 + p[:, 1] * 22, p[:, 2] * 22) * .6 + .4 * noise(u * f / 20 + seed, p[:, 0] * 60, p[:, 2] * 60 + p[:, 1] * 60)

# ---------------------------------------------------------------- a boar's tusk
A20 = np.arange(20) / 20 * 6.2832
def three(t):
    """three-sided with round corners as a lower tusk is, and rounder toward its root"""
    k = 1 + lerp(.07, .15, t) * np.cos(3 * A20); return np.stack([np.cos(A20) * k, np.sin(A20) * k], 1)
def tusk():
    n = 44; T = np.linspace(0, 1, n); a = np.radians(-28 + 208 * T); R = lerp(.0600, .0520, T); P = np.stack([np.cos(a) * R, np.sin(a) * R, .0118 - .0010 * T + .0130 * ss(.45, 1, T)], 1)
    w = lambda t: lerp(.0128, .0118, t) if t < .55 else .0118 * (1 - ((t - .55) / .47) ** 1.9)
    def paint(t, u, v, p):
        q = fibres(p, u, 3); c = lerp(hx('#a07a42'), hx('#d9bf86'), ss(.02, .24, t + (q - .5) * .10)[:, None]); c = lerp(c, hx('#f1e8cd'), ss(.24, .52, t + (q - .5) * .16)[:, None])
        c = lerp(c, hx('#6e4d28'), (np.exp(-((t - .300 - .03 * (q - .5)) / .014) ** 2) * .65)[:, None])      # where the gum was
        c = lerp(c, hx('#a98a58'), (ss(.62, .74, noise(u * 7 + 3, v * 7, t * 3)) * .35)[:, None])               # stained along it
        worn = ss(.70, .80, t) * ss(-.30, -.62, u); c = lerp(c, hx('#fbf6e6'), worn[:, None])                   # ground against the upper one: pale and flat
        return np.clip(c * (.92 + .16 * q)[:, None], 0, 1)
    def sect(t):
        q = three(t); q[:, 0] = np.maximum(q[:, 0], -1 + .62 * ss(.68, .86, t)); return q
    s = grown(P, w, lambda t: w(t) * .86, lambda i: V(math.cos(a[i]), math.sin(a[i]), 0), sect, paint, [(.60, .030, '#2c1e12'), (.74, .004, '#4a3520'), (.92, -.0004, '#8b6a3a')])
    s.p[:, 2] -= s.p[:, 2].min(); m = (s.p.min(0) + s.p.max(0)) / 2; s.p[:, :2] -= m[:2]; return [s]
add('tusk', tusk, .30, 0.0)

# ---------------------------------------------------------------- the tusk as a dagger: ground to an edge along its outer side, let into a grip of split wood, bound with sinew, leather wound about it
A0, A1_, R_, Z0 = .192, -.576, .254, .048      # the bow it lies along: from which way it leaves the grip to which way it points, its radius, where it leaves (scabbards.py has the same)
def bow(t): a = lerp(A0, A1_, t); return V(R_ * (math.cos(a) - math.cos(A0)), 0, Z0 + R_ * (math.sin(A0) - math.sin(a)))
A24 = np.arange(24) / 24 * 6.2832
def edged(t):
    """near the grip nearly the tusk it was; further out a stout back, flat sides and an edge"""
    u = np.cos(A24); s = np.sign(np.sin(A24)); r = np.sqrt(np.maximum(0, 1 - u * u)); b = np.minimum(1, np.sqrt(np.maximum(0, (u + 1) * 2.4))) * np.clip((1 - u) / 1.25, 0, 1) ** .85
    return np.stack([u, s * lerp(r, b, ss(.04, .22, t))], 1)
def tuskdagger():
    n = 40; T = np.linspace(-.10, 1, n); P = np.array([bow(t) for t in T]); f = lambda q: lerp(-.10, 1, q)
    w = lambda q: lerp(.0132, .0112, ss(0, .7, f(q))) * (1 - max(0, (f(q) - .52) / .485) ** 2.1); h = lambda q: lerp(.0088, .0050, ss(-.05, .55, f(q))) * (1 - .55 * ss(.6, 1, f(q)))
    def paint(q, u, v, p):
        t = f(q); g = fibres(p, u, 5); c = lerp(hx('#c39d5c'), hx('#efe4c4'), ss(.0, .30, t + (g - .5) * .16 + .10 * u)[:, None]); c = lerp(c, hx('#cdb07a'), (ss(-.35, -.95, u) * .55)[:, None])
        c = lerp(c, hx('#fdf9ec'), (ss(.34, .62, u) * ss(.08, .22, t))[:, None]); c = lerp(c, hx('#9c7a47'), (np.exp(-((u - .33) / .07) ** 2) * ss(.08, .22, t) * .42)[:, None])      # the ground edge, and where it begins
        return np.clip(c * (.93 + .14 * g)[:, None], 0, 1)
    L = [grown(P, w, h, lambda i: V(1, 0, 0), edged, paint)]
    for t in (.155, .245, .335):      # rings with a dot in them, as they are cut in combs and handles of bone
        c = bow(t); q = (t + .10) / 1.10; y = h(q) * .97
        for s in (-1, 1):
            at = c + V(-.0022, s * y, 0); r = lerp(.0041, .0033, (t - .155) / .18)
            L.append(tube([at + V(math.cos(a) * r, 0, math.sin(a) * r) for a in np.linspace(0, 6.2832, 17)], [.00062], 5, 16, lambda t_, a_, p: hx('#5c3f22'))); L.append(lathe([(.0011, -.0004), (.0010, .0003), (.0001, .0005)], 7, '#5c3f22').move(aimed(V(0, s, 0)), at))
    # the grip: a piece of birch, thicker at its end, with a cap of the same tusk's root pegged to it
    wood = lathe([(.0092, -.0690), (.0148, -.0672), (.0162, -.0590), (.0142, -.0440), (.0128, -.0150), (.0132, .0150), (.0142, .0400), (.0146, .0520), (.0128, .0580), (.0060, .0586)], 16, '#8c6238', sq=(1.10, .80)); wood.normals()
    p = wood.p; wood.c = lerp(hx('#6a4526'), hx('#b58a58'), ss(.28, .70, fbm(p[:, 0] * 80, p[:, 1] * 80, p[:, 2] * 16))[:, None]); L.append(wood)
    L.append(lathe([(.0001, -.0735), (.0085, -.0728), (.0128, -.0700), (.0130, -.0680), (.0090, -.0672)], 14, '#e4d2a4', sq=(1.10, .80)))
    def turns(z0, z1, r, th, c, sq=.80, per=14):      # a thong wound close, lying on the wood
        m = int((z1 - z0) / (th * 1.75)); Q = [V(math.cos(k / per * 6.2832) * r(z) * 1.10, math.sin(k / per * 6.2832) * r(z) * sq, z) for k in range(m * per + 1) for z in [lerp(z0, z1, k / (m * per))]]
        return tube(Q, [th], 5, m * per, lambda t_, a_, p: hx(c) * (.74 + .34 * np.clip(np.sin(a_), 0, 1) + .22 * noise(t_ * 60, a_))[:, None], cap=True)
    rad = lambda z: float(np.interp(z, [-.0590, -.0440, -.0150, .0150, .0400, .0520, .0600], [.0162, .0142, .0128, .0132, .0142, .0146, .0140]))
    L += [turns(-.0400, .0330, lambda z: rad(z) + .0012, .0026, LEATHER), turns(.0370, .0640, lambda z: rad(z) + .0008, .0014, SINEW), turns(-.0560, -.0470, lambda z: rad(z) + .0006, .0013, SINEW)]
    L += [cord([(.0100, .0098, .0385), (.0030, .0122, .0480), (-.0060, .0112, .0600), (.0010, .0095, .0690)], .0013, SINEW), cord([(-.0100, -.0098, .0385), (-.0030, -.0122, .0480), (.0060, -.0112, .0600), (.0010, -.0095, .0690)], .0013, SINEW)]
    L += [cord([(.0060, .0100, -.0510), (.0120, .0110, -.0600), (.0140, .0085, -.0740), (.0110, .0040, -.0860)], .0012, SINEW)]      # its end hangs loose
    return L
add('tuskDagger', tuskdagger, .45)

# ---------------------------------------------------------------- a wolf's long tooth: more of it root than tooth
def fang(k=1.0, n=34, seed=2):
    """lying in x and y, its root toward -x, its point bent toward -y; 6 cm"""
    T = np.linspace(0, 1, n); P = np.stack([lerp(-.031, .029, T), .0070 * np.sin(T * 3.0) - .0145 * T ** 2.6, 0 * T], 1) * k
    w = lambda t: k * (lerp(.0036, .0074, ss(0, .38, t)) if t < .45 else .0074 * (1 - max(0, (t - .45) / .555) ** 1.75))
    def paint(t, u, v, p):
        g = fibres(p / k, u, seed); c = lerp(hx('#4b3018'), hx('#94693a'), ss(.0, .34, t + (g - .5) * .16)[:, None]); c = lerp(c, hx('#c9a565'), ss(.30, .52, t + (g - .5) * .10)[:, None])
        c = lerp(c, hx('#f4ebcf'), ss(.515, .575, t + (g - .5) * .05 + .02 * u)[:, None]); c = lerp(c, hx('#5e3f20'), (np.exp(-((t - .525 + .02 * u) / .013) ** 2) * .6)[:, None]); c = lerp(c, hx('#fffaf0'), ss(.82, .98, t) * .7)
        return np.clip(c * (.90 + .20 * g)[:, None], 0, 1)
    sect = lambda t: np.stack([np.cos(A16), np.sin(A16)], 1)
    return grown(P, w, lambda t: w(t) * lerp(.66, .78, ss(.4, .7, t)), lambda i: V(0, 1, 0), sect, paint, [(.45, .006 * k, '#22150b'), (.60, .001 * k, '#3a2613')])
A16 = np.arange(16) / 16 * 6.2832
def wolffang():
    s = fang(); s.p[:, 2] -= s.p[:, 2].min(); return [s]
add('wolfFang', wolffang, .40, 0.0)

# ---------------------------------------------------------------- the cross out of a stag's heart: a bone that does lie there, by the great vessel; kept against fear
def heartbone():
    f = Field((-.036, -.030, -.012), (.036, .030, .012), .00075)
    f.chain([(-.0225, .0016, 0), (-.0130, -.0006, .0010), (-.0010, .0004, .0004), (.0120, -.0008, -.0006), (.0255, .0012, .0006)], [.0036, .0024, .0040, .0026, .0038], k=.0022)
    f.chain([(.0004, 0, 0), (.0002, .0085, .0008), (.0024, .0180, .0014)], [.0036, .0021, .0031], k=.0022); f.chain([(-.0004, 0, 0), (.0008, -.0080, -.0004), (-.0012, -.0165, .0002)], [.0034, .0022, .0034], k=.0022)
    for c, r in (((-.0244, .0042, .0010), .0026), ((-.0240, -.0014, -.0010), .0022), ((.0272, -.0020, .0014), .0029), ((.0262, .0046, -.0006), .0021), ((.0046, .0192, .0006), .0024), ((-.0002, .0196, .0012), .0018), ((-.0038, -.0178, .0010), .0022), ((.0012, -.0188, .0004), .0025), ((-.0072, .0022, .0018), .0021), ((.0058, -.0030, .0016), .0022), ((.0150, .0012, .0014), .0017), ((-.0010, .0100, .0016), .0016)): f.ell(c, (r, r, r * .85), k=.0014)      # its knobs
    for c, r in (((.0010, .0010, .0052), .0013), ((-.0170, .0006, .0034), .0010), ((.0215, .0008, .0044), .0011), ((.0016, .0150, .0046), .0009), ((-.0012, -.0140, .0040), .0010)): f.ell(c, (r, r, r * 1.3), k=.0008, cut=True)      # and where vessels went in
    f.push(lambda X, Y, Z: .0014 * (noise(X * 260 + 5, Y * 260, Z * 260) - .5)); s = f.mesh(3400); s.normals(); p = s.p; g = noise(p[:, 0] * 260 + 5, p[:, 1] * 260, p[:, 2] * 260); q = fbm(p[:, 0] * 90, p[:, 1] * 90, p[:, 2] * 90)
    c = lerp(hx('#f1e8d2'), hx('#c9b48c'), ss(.50, .74, g)[:, None]); c = lerp(c, hx('#a98a5e'), (ss(.60, .78, q) * .55)[:, None]); s.c = np.clip(c, 0, 1); s.p[:, 2] = (s.p[:, 2] - s.p[:, 2].min()) * .95; return [s]
add('heartBone', heartbone, .30, 0.0)

# ---------------------------------------------------------------- three teeth on a cord of sinew, beads of dark wood, bone and amber between; it hangs as `necklace` in bags.py does, its face toward -y
def fangnecklace(big=1.0):
    """big: for the bag's picture the same thing on a cord drawn in, or its teeth are too small to be seen (PIC=1 makes that one, `fangNecklacePic`; it is not in the game)"""
    at = lambda a: V(math.sin(a) * .098, 0, .150 - math.cos(a) * .118 * (1 if abs(a) < 1.6 else .92)) / big; T = np.linspace(-2.75, 2.75, 60); L = [cord([at(a) for a in T], .0021, '#cbb585')]
    bead = lambda a, r, c, sq=.86: lathe([(.0012, -r * sq)] + [(r * math.sin(q), -r * sq * math.cos(q)) for q in np.linspace(.45, 2.69, 6)] + [(.0012, r * sq)], 12, c, (0, 0, 0)).move(aimed(at(a + .01) - at(a - .01)), at(a))
    for a, r, c in ((.150, .0060, '#3d2817'), (.262, .0078, '#d98f2e'), (.374, .0060, '#3d2817'), (.660, .0056, '#e6d9b8'), (.760, .0064, '#3d2817'), (.860, .0056, '#e6d9b8')):
        a = a if big == 1.0 else a * 1.45; L += [bead(s * a, r, c) for s in (-1, 1)]
    for i, (a, k) in enumerate(((-.515, .98), (0, 1.12), (.515, 1.0))):
        a = a if big == 1.0 else a * 1.45      # each bored through its root and bound there
        c = at(a); way = V(math.sin(a) * .42, 0, -math.cos(a * .5)); way = unit(way); x = way; y = unit(np.cross(V(0, -1, 0), x)) * (1 if a <= 0 else -1); z = np.cross(x, y); q = fang(k, 30, i + 2); M = np.stack([x, y, z], 1); t = c + way * .0270 * k + V(0, -.0010, 0); q = q.move(M, t); L.append(q)
        for j in range(4): b = c + way * (.0034 + .0022 * j); L.append(tube([b + (y * math.cos(g) * .0058 + z * math.sin(g) * .0044) * k * (1 + .06 * j) for g in np.linspace(0, 6.2832, 15)], [.00125], 5, 14, lambda t_, a_, p: hx(SINEW) * (.80 + .3 * (np.sin(a_) > 0))[:, None]))
        L.append(tube([c + V(0, math.cos(g) * .0036, 0) + way * (math.sin(g) * .0036) for g in np.linspace(0, 6.2832, 13)], [.0015], 5, 12, lambda t_, a_, p: hx(SINEW) * .95))
    return L
add('fangNecklace', fangnecklace, .40)
if os.environ.get('PIC'): add('fangNecklacePic', lambda: fangnecklace(1.7), .40)
O.save()

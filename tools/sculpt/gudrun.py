"""blender -b --factory-startup -P tools/sculpt/gudrun.py -- <work>/gudrun : what is left of Long Gudrun (game/src/gudrun.gd) and what hung in her lip.
  gudrunHead: a pike's head as they hang by a door, dried with the jaws set wide, on a board; y nought the wall's face, z nought its middle, outside toward -y (as faces.py). Her head is 40 cm long.
  hookNotch, hookTwist: two old hooks of iron, one with a notch cut in its shank, one whose shank is twisted twice; true to size (7 cm), lying on the ground.
ONLY=a,b makes only those. Into the game: sh tools/sculpt/one.sh gudrun <work>; the pictures: tools/art/icon.py, then tools/ui/lit.py."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ch1kit as KIT
from ch1kit import *
O = Set(sys.argv[sys.argv.index('--') + 1])
def add(name, make, far=.24, ground=None, k=.55):
    if want(name): s = join(make()); s.w[:] = 0; O.put(name, s, max(160, int(len(s.f) * far)), k=k, ground=ground)
def bow(P, u): return spline(np.array(P, float), u)

# ---------------------------------------------------------------- the head
UP_ = [(0, -.010, .000), (0, -.090, .012), (0, -.170, .030), (0, -.250, .050), (0, -.330, .078), (0, -.400, .098)]      # the upper jaw, from the neck out
UW, UH = [.066, .064, .058, .048, .047, .034], [.070, .064, .049, .032, .021, .013]
LO_ = [(0, -.040, -.040), (0, -.110, -.068), (0, -.190, -.106), (0, -.280, -.136), (0, -.365, -.146), (0, -.418, -.136)]      # and the lower, which reaches farther
LW, LH = [.052, .052, .046, .038, .034, .020], [.040, .034, .026, .021, .017, .012]
def half(P, W, H, n=26):
    for u in np.linspace(0, 1, n): yield bow(P, u), float(np.interp(u, np.linspace(0, 1, len(W)), W)), float(np.interp(u, np.linspace(0, 1, len(H)), H)), u
def head():
    f = Field((-.12, -.46, -.20), (.12, .03, .18), .0030); T_ = lambda a: np.array([[1, 0, 0], [0, math.cos(a), -math.sin(a)], [0, math.sin(a), math.cos(a)]])
    for P, W, H in ((UP_, UW, UH), (LO_, LW, LH)):
        for p, w, h, u in half(P, W, H):
            d = bow(P, min(1, u + .02)) - bow(P, max(0, u - .02)); f.ell(p, (w, .026, h), k=.010, R=T_(math.atan2(-d[2], -d[1]) * -1))
    for s in (-1, 1):      # cheeks and gill covers, spread as it dried
        f.ell((s * .052, -.060, -.012), (.030, .075, .070), k=.020); f.ell((s * .064, -.012, -.010), (.022, .040, .078), k=.010)
        f.ell((s * .036, -.168, .074), (.022, .034, .016), k=.012)      # the brow over the eye
        f.ell((s * .058, -.176, .046), (.018, .021, .019), k=.003, cut=True)      # and the eye's hollow
        f.ell((s * .018, -.345, .098), (.0045, .007, .006), k=.002, cut=True)
    f.chain([(0, -.075, -.020), (0, -.170, -.040), (0, -.270, -.044), (0, -.400, -.018)], [.030, .032, .038, .056], k=.012, cut=True)      # the gape
    f.chain([(0, -.235, .020), (0, -.375, .066)], [.020, .017], k=.008, cut=True)      # the roof of the mouth is hollow
    f.halve(1, -.012, -1)      # cut off at the board
    f.push(lambda X, Y, Z: .0011 * (fbm(X * 90, Y * 60, Z * 90) - .5) + .0009 * np.sin(Y * 190 + 3 * noise(X * 40, Y * 30, Z * 40)) * (Z < -.05))
    s = f.mesh(5200); s.normals(); p, n = s.p, s.n; x, y, z = p[:, 0], p[:, 1], p[:, 2]
    top = ss(-.075, .075, z - np.interp(-y, [0, .17, .40], [0, .02, .09]) + .05 * n[:, 2]); g = fbm(x * 40, y * 40, z * 40); c = lerp(hx('#c9b487'), hx('#7c7440'), ss(.12, .52, top + (g - .5) * .3)[:, None]); c = lerp(c, hx('#3f4124'), ss(.50, .95, top + (g - .5) * .3)[:, None])
    spots = noise(x * 62 + 4, y * 44, z * 62); c = lerp(c, hx('#d8c88c'), (ss(.70, .80, spots) * ss(.05, .3, top) * .8)[:, None])      # her pale flecks
    inside = np.zeros(len(p))      # what looks into the gape
    for i, q in enumerate(p):
        u = np.clip((-q[1] - .09) / .32, 0, 1); a, b = bow(UP_, .22 + .78 * u), bow(LO_, .12 + .88 * u); inside[i] = (q[2] < a[2] - .002) and (q[2] > b[2] + .002) and abs(q[0]) < .047 and q[1] < -.075 and (n[i][2] * (1 if q[2] < (a[2] + b[2]) / 2 else -1) > -.25 or q[1] > -.12)
    c = lerp(c, lerp(hx('#a4614a'), hx('#5a2c22'), ss(-.24, -.10, y)[:, None]), (inside * .92)[:, None]); s.c = np.clip(c * (.86 + .28 * g)[:, None], 0, 1); L = [s]
    for s_ in (-1, 1):
        e = np.array([s_ * .0515, -.176, .046]); L.append(ball(e, (.0135, .0165, .0165), 3, hx('#93702b'), 12, 9, .10, 0)); L.append(ball(e + V(s_ * .0085, -.002, .001), (.0070, .0092, .0100), 3, hx('#14110d'), 10, 7, 0, 0))
    r = np.random.RandomState(5)
    def tooth(a, d, l, w): return tube([a - d * .004, a + d * l * .5, a + d * l + V(0, .006, 0) * l * 20], [w, w * .72, w * .06], 6, 5, lambda t, A, q: lerp(hx('#cdbd90'), hx('#f6efd8'), ss(0, .5, t)[:, None]), cap=True)
    for s_ in (-1, 1):
        for i, u in enumerate(np.linspace(.40, .95, 12)):      # below few and long, above many and small
            a = bow(LO_, u); w = float(np.interp(u, np.linspace(0, 1, 6), LW)); h = float(np.interp(u, np.linspace(0, 1, 6), LH)); L.append(tooth(a + V(s_ * w * .80, 0, h * .45), unit(V(s_ * .10, .10, 1)), (.026 if i % 3 == 1 else .013) * r.uniform(.85, 1.15), .0030 if i % 3 == 1 else .0021))
        for u in np.linspace(.50, .97, 15): a = bow(UP_, u); w = float(np.interp(u, np.linspace(0, 1, 6), UW)); h = float(np.interp(u, np.linspace(0, 1, 6), UH)); L.append(tooth(a + V(s_ * w * .80, 0, -h * .55), unit(V(0, .30, -1)), .010 * r.uniform(.7, 1.3), .0018))
    w = lambda z: np.interp(z, [-.245, -.19, -.08, .06, .150, .185], [.022, .085, .124, .128, .100, .040]); wood = lambda q, k: lerp(hx('#5d4128'), hx('#8a6540'), noise(q[:, 0] * 60 + k * 9, q[:, 1] * 30, q[:, 2] * 5 + k)[:, None])
    for i in range(3):      # the board: three staves cut to a shield, two pegs
        x0, x1 = -.128 + i * .0853, -.128 + (i + 1) * .0853; Z = np.linspace(-.245, .185, 15); a, b = np.clip(x0 + .0008, -w(Z), w(Z)), np.clip(x1 - .0008, -w(Z), w(Z)); R = np.stack([np.stack([q, 0 * Z + y0, Z], 1) for q, y0 in ((a, -.002), (a, -.026), (a + .004, -.030), (b - .004, -.030), (b, -.026), (b, -.002))], 1)
        q = loft(R, np.stack([wood(R[k], i + 1) for k in range(len(R))]), V(0, 0, -1), V(0, 0, 1), hx('#8a6540'), caps=True); L.append(q)
    for z_ in (.135, -.185): L.append(ball((0, -.030, z_), (.009, .007, .009), 3, hx('#3a2817'), 9, 6, .1, 0))
    return L
add('gudrunHead', head, .22)

# ---------------------------------------------------------------- the hooks
def rust(t, A, p): g = fbm(p[:, 0] * 420, p[:, 1] * 420, p[:, 2] * 420); return lerp(lerp(hx('#4a2c1c'), hx('#8f4f27'), ss(.30, .62, g)[:, None]), hx('#b9743a'), (ss(.62, .80, g) * .8)[:, None])
def shape(r0=.0021):
    P = [V(-.0100, .036, 0), V(-.0100, .020, 0), V(-.0100, .002, 0), V(-.0095, -.014, 0)] + [V(math.cos(a) * .0135 + .0040, math.sin(a) * .0150 - .0160, 0) for a in np.radians([198, 230, 262, 295, 328, 0])] + [V(.0168, -.006, .0004), V(.0158, .004, .0010)]
    T = np.linspace(0, 1, 60); Q = np.array([bow(P, t) for t in T]); R = [r0 * (1.0 - .16 * math.sin(t * 17) * .3) * (1 if t < .86 else max(.12, (1 - t) / .14)) for t in T]; return Q, R
def barb(): return tube([V(.0166, -.0045, 0), V(.0120, -.0062, 0), V(.0092, -.0098, 0)], [.0016, .0011, .0002], 6, 5, rust, cap=True)
def eye():      # beaten flat at its end, a bit of an old line still on it
    return [ball((-.0100, .0375, 0), (.0048, .0052, .0011), 3, hx('#7a4526'), 10, 6, .2, 0)] + [tube([V(-.0100 + math.cos(a) * .0030, .0325 - .0011 * j + math.sin(a) * .0004, math.sin(a) * .0030) for a in np.linspace(0, 6.2832, 13)], [.00062], 5, 12, lambda t, A, p: hx('#8b7a56') * .9) for j in range(4)]
def hook(which):
    Q, R = shape(); sides = 9
    if which == 'notch':
        R = [r * (.46 if abs(q[1] - .0150) < .0011 and q[0] < 0 else 1.10 if abs(q[1] - .0150) < .0024 and q[0] < 0 else 1) for q, r in zip(Q, R)]
        Q2 = np.linspace(0, 1, 150); q = np.array([Q[int(round(t * 59))] * 0 + spline(Q, t) for t in Q2]); R = [np.interp(t, np.linspace(0, 1, 60), R) for t in Q2]; Q = q
        L = [tube(list(Q), list(R), sides, len(Q) - 1, rust, cap=True)]
    else:      # its shank was square, and somebody turned it twice while it was hot
        L = [tube(list(Q), list(R), sides, len(Q) - 1, rust, cap=True)]; n = 46; Z = np.linspace(.0270, -.0040, n); C = np.array([[1, 1], [.2, 1.05], [-1, 1], [-1.05, .2], [-1, -1], [-.2, -1.05], [1, -1], [1.05, -.2]]) * .00235; rows = []
        for i, y in enumerate(Z): a = i / (n - 1) * 4 * math.pi; k = math.sin(min(1, i / 4, (n - 1 - i) / 4) * math.pi / 2) * .35 + .65; rows.append(np.stack([-.0100 + k * (C[:, 0] * math.cos(a) - C[:, 1] * math.sin(a)), np.full(8, y), k * (C[:, 0] * math.sin(a) + C[:, 1] * math.cos(a))], 1))
        rows = np.array(rows); L.append(loft(rows, np.stack([rust(0, 0, q) for q in rows]), V(0, 1, 0), V(0, -1, 0), hx('#7a4526'), caps=True))
    s = join(L + [barb()] + eye()); s.p[:, 2] -= s.p[:, 2].min(); return [s]
add('hookNotch', lambda: hook('notch'), .35, 0.0)
add('hookTwist', lambda: hook('twist'), .35, 0.0)
O.save()

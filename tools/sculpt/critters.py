"""ONLY=critter_mouse blender -b --factory-startup -P tools/sculpt/critters.py -- <work>/critters        (whole: sh tools/world/cave_shapes.sh critters [critter_mouse])
The small beasts of the open land (Robin, 2026-12-29: "some more wildlife to the open world ... mice/insects in the wild. Crabs by the ocean"), true to life; src/critters.gd draws them somewhat
larger than they are, or he would never see them from the eye behind him. Real ones of Scandinavia: the wood mouse, the hedgehog, the red squirrel, the shore crab, the meadow grasshopper, the bumblebee.
No bones: game/shaders/critter.gdshaderinc moves them by the colour's alpha. 0 does not move; .05 to .45 a leg (which one says when it steps); .5 to 1 a tail or a wing, further out the more.
All look towards -y here, +z in the game; their feet at nought (the bee: its middle)."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from wood import *
O = Out(sys.argv[sys.argv.index('--') + 1]); ONLY = os.environ.get('ONLY')
UP = V(0, 0, 1); rng = np.random.default_rng(5)


def want(n): return not ONLY or any(n.startswith(q) for q in ONLY.split(','))
def set_w(s, w): s.w[:] = w; return s
def spot(c, r, col_, sides=8, rows=6, w=0.0): return set_w(ball(c, r, 1, hx(col_), sides, rows, 0), w)
def leg(P, r, col_, w, sides=5, rows=6): return set_w(tube([V(*p) for p in P], r, sides, rows, hx(col_)), w)


def coat(s, dark, light, belly, low, high, k=150):
    s.normals(); x, y, z = s.p.T; g = noise(x * k, y * k * .45, z * k)
    s.c = lerp(hx(dark), hx(light), ss(.25, .8, g)[:, None]) * (.80 + .3 * ss(-.6, .9, s.n[:, 2]))[:, None]; s.c = np.clip(lerp(s.c, hx(belly), ss(high, low, z + s.n[:, 2] * (high - low) * .8)[:, None]), 0, 1); s.w[:] = 0; return s


def mouse(far):
    """the wood mouse: sand-brown, white beneath, great ears and black eyes, its tail as long as itself"""
    f = Field((-.035, -.08, -.005), (.035, .06, .06), .0062 if far else .0030)
    f.ell((0, .022, .022), (.0175, .026, .0195)); f.ell((0, -.012, .022), (.0140, .024, .0160), .014); f.limb((0, -.026, .026), (0, -.058, .019), .0110, .0036, .010)
    s = coat(f.mesh(260 if far else 1000), '#6d4a2c', '#a8784a', '#e6dcc8', .008, .018); L = [s]
    for k in (-1, 1):
        L += [spot((k * .0095, -.030, .041), (.0075, .0022, .0085), '#b98a72'), spot((k * .0075, -.042, .0270), (.0030, .0030, .0030), '#0b0908', 6, 5)]
        L += [leg([(k * .010, -.018, .014), (k * .013, -.020, .006), (k * .012, -.027, .0012)], [.0040, .0026, .0014], '#c9a58c', .10 + .08 * (k > 0)), leg([(k * .012, .028, .016), (k * .017, .036, .007), (k * .015, .022, .0012)], [.0062, .0036, .0016], '#c9a58c', .26 + .08 * (k > 0))]
    L.append(spot((0, -.0605, .0185), (.0022, .0022, .0020), '#a06a62', 6, 5)); T = tube([V(0, .044, .018), V(0, .070, .009), V(.003, .104, .006), V(0, .148, .008)], [.0034, .0025, .0018, .0006], 5, 6 if far else 14, hx('#8a6650')); T.w[:] = np.clip(.5 + (T.p[:, 1] - .044) / .104 * .5, .5, 1); L.append(T)
    return join(L)


def spines(P, N, n, r, dark, pale):
    """each a little pyramid laid back along the body, dark with a pale band"""
    L = []
    for p, u in zip(P, N):
        u = u / np.linalg.norm(u); a = np.cross(u, V(1, .2, 0)); a /= np.linalg.norm(a) + 1e-9; b = np.cross(u, a); q = [p - u * .004 + (a * math.cos(t) + b * math.sin(t)) * r for t in (0, 2.094, 4.189)]; s = Skin(np.array(q + [p + u * n]), [(0, 1, 3), (1, 2, 3), (2, 0, 3)]); s.c[:] = hx(dark); s.c[3] = hx(pale); s.normals(); s.w[:] = 0; L.append(s)
    return L


def hedgehog(far):
    """a low dome of spines over a pale furry skirt, a pointed snout that is never still"""
    f = Field((-.10, -.16, -.01), (.10, .13, .14), .013 if far else .0065)
    f.ell((0, .025, .060), (.066, .092, .056)); f.ell((0, -.066, .045), (.036, .040, .034), .03); f.limb((0, -.090, .040), (0, -.138, .030), .020, .0060, .016)
    s = f.mesh(260 if far else 900); s.normals(); x, y, z = s.p.T; g = noise(x * 90, y * 60, z * 90); s.c = lerp(hx('#6f5a42'), hx('#a88f6c'), ss(.25, .8, g)[:, None]) * (.75 + .3 * ss(0, .06, z))[:, None]; s.c = lerp(s.c, hx('#4a3a2a'), (ss(-.105, -.130, y) * .8)[:, None]); back = ss(.034, .058, z + (y > .0) * .012) * ss(-.080, -.050, y); s.c = lerp(s.c, hx('#33281e'), back[:, None]); s.c = np.clip(s.c, 0, 1); s.w[:] = 0; L = [s]
    n = 90 if far else 420; i = np.arange(n) + .5; a = i * 2.39996; e = np.sqrt(i / n) * 1.62; d = np.stack([np.sin(e) * np.cos(a), np.sin(e) * np.sin(a), np.cos(e)], 1); P = V(0, .025, .056) + d * np.array([.064, .092, .058]); keep = (P[:, 2] > .036) & (P[:, 1] > -.066); d, P = d[keep], P[keep]; N = d + V(0, .55, .10) + rng.normal(0, .16, d.shape); L += spines(P, N, .030, .0062 if far else .0030, '#3b2d20', '#d8c39b')
    for k in (-1, 1):
        L += [spot((k * .0165, -.103, .046), (.0052, .0052, .0056), '#0d0b0a', 7, 6), spot((k * .026, -.074, .066), (.0110, .0045, .0110), '#7a604a', 7, 5)]
        L += [leg([(k * .034, -.045, .028), (k * .038, -.050, .012), (k * .037, -.060, .002)], [.012, .009, .005], '#4d3c2c', .10 + .08 * (k > 0)), leg([(k * .038, .070, .028), (k * .042, .074, .012), (k * .040, .062, .002)], [.013, .010, .005], '#4d3c2c', .26 + .08 * (k > 0))]
    L.append(spot((0, -.140, .031), (.0070, .0060, .0058), '#14100e', 7, 6)); return join(L)


def rolled(far):
    """the same, rolled up: nothing but spines"""
    n = 120 if far else 520; i = np.arange(n) + .5; z = 1 - 2 * i / n; a = i * 2.39996; r = np.sqrt(1 - z * z); d = np.stack([r * np.cos(a), r * np.sin(a), z], 1); R = V(.076, .080, .066); keep = z > -.72; P = V(0, 0, .062) + d * R
    core = spot((0, 0, .062), (.074, .078, .064), '#3a2c20', 10 if far else 16, 7 if far else 11); s = join([core] + spines(P[keep], (d + rng.normal(0, .30, d.shape))[keep], .027, .0060 if far else .0030, '#3b2d20', '#d8c39b')); s.w[:] = 0; return s


def brush(P, r, far, a='#8a3c16', b='#c9682a', start=.5):
    """the squirrel's tail: tufts laid along a line, thick in the middle"""
    n = 60 if far else 210; T = np.linspace(.03, 1, n); Q = np.array(P, float); seg = T * (len(Q) - 1); j = np.minimum(seg.astype(int), len(Q) - 2); u = (seg - j)[:, None]; c = Q[j] * (1 - u) + Q[j + 1] * u; w = (Q[j + 1] - Q[j]); w /= np.linalg.norm(w, axis=1)[:, None]; g = np.arange(n) * 2.39996; side = np.cross(w, V(1, 0, 0)); side /= np.linalg.norm(side, axis=1)[:, None]; o = side * np.sin(g)[:, None] + V(1, 0, 0) * np.cos(g)[:, None] * .85; L = []; core = tube([V(*p) for p in P], [r * .35] + [r * .5] * (len(P) - 2) + [r * .15], 6, 10, hx(a)); core.w[:] = 0; L.append(core); th = np.sin(np.clip(T * 1.0 + .12, 0, 1) * math.pi) ** .5
    for i in range(n):
        tip = c[i] + o[i] * r * th[i] + w[i] * r * 1.1; q = np.cross(o[i], w[i]) * r * (.55 if far else .30); s = Skin(np.array([c[i] - q, c[i] + q, tip]), [(0, 1, 2), (2, 1, 0)]); col_ = lerp(hx(a), hx(b), rng.random()); s.c[:] = col_; s.c[2] = np.clip(col_ * 1.25, 0, 1); s.n = np.repeat((o[i] * .9 + V(0, 0, .3))[None], 3, 0); L.append(s)
    s = join(L); d = np.linalg.norm(s.p - Q[0], axis=1); s.w[:] = np.clip(start + d / d.max() * .5, .5, 1); return s


def squirrel(far, sits=False):
    """the red squirrel: fox-red, white beneath, tufts on its ears, the tail as large as the rest of it"""
    f = Field((-.06, -.15, -.01), (.06, .11, .22), .011 if far else .0056)
    if sits:
        f.ell((0, .030, .044), (.036, .042, .042)); f.ell((0, .006, .092), (.027, .031, .048), .03); f.ell((0, -.018, .150), (.0215, .026, .0215), .016); f.limb((0, -.030, .148), (0, -.052, .141), .0135, .0060, .008)
        for k in (-1, 1): f.ell((k * .030, .012, .032), (.017, .033, .027), .012); f.chain([V(k * .022, -.012, .106), V(k * .022, -.034, .092), V(k * .008, -.050, .106)], [.0095, .0070, .0050], .008); f.chain([V(k * .030, -.010, .010), V(k * .028, -.044, .005)], [.010, .0055], .008)
        head = V(0, -.018, .150)
    else:
        f.ell((0, .050, .050), (.032, .048, .034)); f.ell((0, -.020, .048), (.026, .046, .029), .03); f.ell((0, -.084, .064), (.0205, .026, .0205), .016); f.limb((0, -.096, .062), (0, -.120, .055), .0130, .0055, .008); head = V(0, -.084, .064)
    s = coat(f.mesh(300 if far else 1500), '#8a3c16', '#c46428', '#efe6d4', .020, .036, 120)
    if sits: s.c = lerp(s.c, hx('#efe6d4'), (ss(.012, -.010, s.p[:, 1] + .3 * (s.p[:, 2] - .10)) * ss(.024, .012, np.abs(s.p[:, 0])) * ss(.135, .120, s.p[:, 2]) * .9)[:, None])
    L = [s]
    for k in (-1, 1):
        L += [spot(head + V(k * .0165, -.010, .006), (.0044, .0052, .0056), '#0c0908', 7, 6), spot(head + V(k * .0120, .006, .022), (.0062, .0034, .0105), '#8a3c16', 6, 5), set_w(tube([head + V(k * .0125, .007, .030), head + V(k * .0160, .012, .050)], [.0040, .0006], 4, 3, hx('#5a2510')), 0)]
        if not sits: L += [leg([(k * .022, -.040, .036), (k * .027, -.050, .018), (k * .025, -.066, .003)], [.0110, .0075, .0045], '#a04c1c', .10 + .08 * (k > 0)), leg([(k * .024, .062, .042), (k * .034, .074, .020), (k * .031, .046, .003)], [.0170, .0100, .0050], '#a04c1c', .26 + .08 * (k > 0))]
    L.append(spot(head + V(0, -.036, -.008 if not sits else -.009), (.0034, .0030, .0028), '#2a1512', 6, 5))
    if sits: L += [spot((0, -.056, .108), (.0085, .0085, .0125), '#7a5a34', 7, 6), brush([(0, .066, .028), (0, .096, .070), (0, .086, .130), (0, .070, .176), (0, .096, .206)], .036, far)]
    else: L.append(brush([(0, .092, .052), (0, .140, .066), (0, .200, .072), (0, .262, .066)], .034, far))
    return join(L)


def crab(far):
    """the shore crab: green and brown, broader than long; it goes sideways, so its legs step along x"""
    n, m = (9, 4) if far else (18, 7); L = []; A = np.arange(n) / n * 6.283
    for top in (True, False):
        T = np.linspace(0, 1, m); w = .036 * (1 + .10 * np.cos(2 * A)); l = .027 * (1 + .10 * np.sin(A)); q = [V(0, 0, .021 if top else .007)]; F = []
        for j in range(1, m):
            t = T[j]; q += [V(w[i] * t * math.cos(A[i]), l[i] * t * math.sin(A[i]), (.0135 + .0075 * (1 - t ** 2.4)) if top else (.0135 - .0065 * (1 - t ** 3))) for i in range(n)]
        for i in range(n): F.append((0, 1 + i, 1 + (i + 1) % n))
        for j in range(m - 2):
            for i in range(n): a, b = 1 + j * n + i, 1 + j * n + (i + 1) % n; F += [(a, a + n, b), (b, a + n, b + n)]
        F = F if top else [f[::-1] for f in F]; s = Skin(np.array(q), F); s.normals(); x, y, z = s.p.T; g = noise(x * 190, y * 190, z * 50); s.c = lerp(hx('#3f4526'), hx('#7d7a45'), ss(.3, .75, g)[:, None]) if top else np.broadcast_to(hx('#c9b98c'), s.p.shape).copy(); s.c = lerp(s.c, hx('#8a5a30'), (ss(.026, .036, np.hypot(x, y * 1.3)) * .6)[:, None]) if top else s.c; s.w[:] = 0; L.append(s)
    for k in (-1, 1):
        for j, a in enumerate((-.35, .10, .50, .95)): d = V(k * math.cos(a), math.sin(a), 0); o = V(k * .028, -.008 + .010 * j, .013); r = .040 - .003 * abs(j - 1); L.append(leg([o, o + d * r * .50 + UP * .013, o + d * r * .92 + UP * .003, o + d * r * 1.12 - UP * .0125], [.0046, .0038, .0026, .0008], '#6d6838', .10 + .08 * ((j + (k > 0)) % 4), 5, 5))
        o = V(k * .024, -.018, .013); L.append(set_w(tube([o, o + V(k * .020, -.012, .004), o + V(k * .012, -.026, .003)], [.0048, .0052, .0056], 6, 5, hx('#76713c')), 0)); c = o + V(k * .009, -.031, .003); L += [spot(c, (.0075, .0100, .0062), '#7f7a40', 8, 6), set_w(tube([c + V(k * .003, -.005, 0), c + V(k * .001, -.017, 0)], [.0034, .0006], 5, 3, hx('#a89a5c')), 0), set_w(tube([c + V(-k * .004, -.005, 0), c + V(-k * .005, -.016, 0)], [.0028, .0006], 5, 3, hx('#a89a5c')), 0)]
        L += [set_w(tube([V(k * .008, -.025, .015), V(k * .009, -.029, .021)], [.0014, .0012], 4, 2, hx('#5a5a34')), 0), spot((k * .009, -.0292, .0222), (.0022, .0022, .0022), '#120f0c', 6, 5)]
    return join(L)


def hopper(far):
    """the meadow grasshopper: green, brown along its back, the thighs folded high"""
    L = [set_w(tube([V(0, -.013, .0070), V(0, -.008, .0078), V(0, .0, .0070), V(0, .012, .0060), V(0, .019, .0055)], [.0026, .0033, .0031, .0024, .0008], 7, 9, hx('#6f8a34'), cap=True), 0), set_w(tube([V(0, -.006, .0104), V(0, .008, .0092), V(0, .021, .0066)], [.0016, .0018, .0005], 4, 4, hx('#7a6238')), 0)]
    for k in (-1, 1):
        L += [spot((k * .0021, -.0128, .0084), (.0010, .0012, .0014), '#2a1c10', 5, 4), leg([(k * .0028, .0015, .0060), (k * .0052, .0100, .0150), (k * .0055, .0125, .0140)], [.0021, .0014, .0010], '#7f9a3c', .10, 5, 5), leg([(k * .0055, .0125, .0145), (k * .0062, .0070, .0060), (k * .0066, .0040, .0004)], [.0009, .0007, .0004], '#a88a4c', .10, 4, 4), leg([(k * .0022, -.0060, .0058), (k * .0070, -.0085, .0070), (k * .0082, -.0095, .0003)], [.0009, .0007, .0003], '#8a8a40', .18, 4, 4), leg([(k * .0022, -.0010, .0055), (k * .0072, -.0010, .0068), (k * .0085, .0000, .0003)], [.0009, .0007, .0003], '#8a8a40', .26, 4, 4)]
        L.append(set_w(tube([V(k * .0008, -.0150, .0088), V(k * .0040, -.0240, .0130)], [.0004, .0002], 3, 3, hx('#6b5a34')), 0))
    return join(L)


def bee(far):
    """the buff-tailed bumblebee: black, two bands of yellow, a pale tail; wings that are only a shimmer"""
    f = Field((-.012, -.016, -.012), (.012, .018, .012), .0020 if far else .0012); f.ell((0, .0045, -.0005), (.0062, .0085, .0060)); f.ell((0, -.0055, .0006), (.0052, .0052, .0050), .002); f.ell((0, -.0110, -.0006), (.0032, .0028, .0030), .001)
    s = f.mesh(200 if far else 500); s.normals(); y = s.p[:, 1]; c = np.broadcast_to(hx('#1a1512'), s.p.shape).copy(); band = np.exp(-((y + .0072) / .0016) ** 2) + np.exp(-((y - .0015) / .0018) ** 2); c = lerp(c, hx('#e0a92e'), np.clip(band, 0, 1)[:, None]); c = lerp(c, hx('#e8dcc4'), ss(.0085, .0110, y)[:, None]); s.c = c; s.w[:] = 0; L = [s]
    for k in (-1, 1):
        P = np.array([(k * .003, -.006, .0050), (k * .0135, -.0060, .0055), (k * .0165, -.0010, .0055), (k * .0110, .0030, .0052), (k * .0040, .0005, .0050)]); w = Skin(np.concatenate([P, P]), [(0, 1, 2), (0, 2, 3), (0, 3, 4), (7, 6, 5), (8, 7, 5), (9, 8, 5)]); w.c[:] = hx('#c9c4b8'); w.normals(); w.w[:] = np.clip(.5 + np.abs(w.p[:, 0]) / .0165 * .5, .5, 1); L.append(w)
    return join(L)


for k, f in {'critter_mouse': mouse, 'critter_hedgehog': hedgehog, 'critter_rolled': rolled, 'critter_squirrel': squirrel, 'critter_squirrel_sit': lambda far: squirrel(far, True), 'critter_crab': crab, 'critter_hopper': hopper, 'critter_bee': bee}.items():
    if want(k): O.add(k, f(False), f(True))
O.save()

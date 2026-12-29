"""ONLY=cave_rat blender -b --factory-startup -P tools/sculpt/cave_life.py -- <work>/life
The small beasts of the old cave (Robin, 2026-12-28: "Maybe some critters too"), true to life and to their size or a little over it. Then tools/world/cave_shapes.sh packs them.
They have no bones: game/shaders/cave_crawl.gdshader moves them by the colour's alpha. 0 does not move; .05 to .45 a leg (which one says when it steps); .5 to 1 a tail, a fin or a wing, further out the more.
All look towards -y here, +z in the game; what stands has its feet at nought, what flies or swims its middle, the bat its toes."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from wood import *
O = Out(sys.argv[sys.argv.index('--') + 1]); ONLY = os.environ.get('ONLY')
UP = V(0, 0, 1)


def want(n): return not ONLY or any(n.startswith(q) for q in ONLY.split(','))
def set_w(s, w): s.w[:] = w; return s
def spot(c, r, col_, sides=8, rows=6, w=0.0): return set_w(ball(c, r, 1, hx(col_), sides, rows, 0), w)


def rat(far):
    """grey-brown, long in the back, its nose down and its tail as long as itself"""
    f = Field((-.06, -.16, -.01), (.06, .14, .12), .011 if far else .0052)
    f.ell((0, .045, .048), (.034, .052, .038)); f.ell((0, -.015, .045), (.027, .050, .031), .03); f.limb((0, -.05, .050), (0, -.115, .040), .021, .007, .02)
    for s in (-1, 1): f.ell((s * .026, .060, .034), (.016, .030, .026), .015)
    s = f.mesh(300 if far else 1500); s.normals(); x, y, z = s.p.T
    g = noise(x * 160, y * 60, z * 160)
    s.c = np.clip(lerp(hx('#3c332b'), hx('#7a6650'), ss(.25, .8, g)[:, None]) * (.75 + .4 * ss(.0, .08, z))[:, None], 0, 1); s.c = lerp(s.c, hx('#8f7f6c'), (ss(.030, .012, z) * .6)[:, None]); s.w[:] = 0; L = [s]
    for k in (-1, 1):
        L += [spot((k * .017, -.062, .073), (.011, .004, .012), '#a27f70'), spot((k * .012, -.088, .056), (.0040, .0040, .0040), '#0d0b0a', 6, 5)]
        for j, (yy, h) in enumerate(((-.030, .030), (.062, .034))):
            w = .10 + .08 * ((j * 2 + (k > 0)) if j else (k > 0)); P = [V(k * .020, yy, h), V(k * .030, yy + (.010 if j else -.004), h * .45), V(k * .028, yy - .008, .004), V(k * .029, yy - .024, .003)]; L.append(set_w(tube(P, [.011 if j else .008, .007, .004, .003], 5, 6, hx('#8c6d5e')), w))
    L.append(spot((0, -.118, .040), (.0045, .0045, .004), '#8f6660', 6, 5)); T = tube([V(0, .092, .040), V(.0, .14, .022), V(.004, .20, .012), V(0, .30, .010)], [.0085, .006, .0042, .0012], 6, 6 if far else 16, hx('#8a6a5e')); T.w[:] = np.clip(.5 + (T.p[:, 1] - .092) / .21 * .5, .5, 1); L.append(T)
    if not far:
        for k in (-1, 1):
            for i in range(4): L.append(tube([V(k * .006, -.112, .040), V(k * (.030 + i * .003), -.118 + .012 * i, .044 - .007 * i)], [.0006, .0002], 3, 2, hx('#c9bfae')))
    return join(L)


def frog(far, leap=False):
    """the common frog: brown, a dark patch behind the eye, bars on its thighs"""
    f = Field((-.07, -.09, -.01), (.07, .13, .08), .010 if far else .0045); lift = .5 if leap else 1.0
    f.ell((0, .010, .030), (.026, .036, .020), R=rot(.10 if leap else .42)); f.ell((0, -.028, .040 if not leap else .034), (.022, .024, .015), .02)
    for s in (-1, 1): f.ell((s * .013, -.034, .053 if not leap else .046), (.0065, .0070, .0065), .005)
    if leap:
        for s in (-1, 1): f.chain([V(s * .018, .035, .026), V(s * .030, .062, .024), V(s * .020, .090, .020), V(s * .024, .118, .016)], [.013, .009, .006, .004], .012); f.chain([V(s * .020, -.010, .024), V(s * .030, .008, .016), V(s * .030, .024, .012)], [.007, .005, .004], .008)
    else:
        for s in (-1, 1): f.chain([V(s * .020, .036, .020), V(s * .042, .006, .026), V(s * .040, .040, .010), V(s * .046, .008, .004), V(s * .050, -.012, .003)], [.012, .012, .007, .005, .004], .010); f.chain([V(s * .020, -.012, .028), V(s * .034, -.006, .014), V(s * .031, -.024, .003)], [.007, .005, .0045], .008)
    s = f.mesh(260 if far else 1500); s.normals(); x, y, z = s.p.T
    c = lerp(hx('#5a4527'), hx('#9a7c48'), ss(.3, .7, noise(x * 60, y * 60, z * 60))[:, None]); c = lerp(c, hx('#2a1f14'), (ss(.62, .70, noise(x * 75 + 4, y * 75, z * 40)) * .9)[:, None]); c = lerp(c, hx('#cbbd8f'), ss(.016, .004, z - .3 * np.abs(y))[:, None] * .7); c = lerp(c, hx('#241a12'), (np.exp(-((np.abs(x) - .019) / .004) ** 2 - ((y + .020) / .010) ** 2) * .9)[:, None]); s.c = np.clip(c, 0, 1); s.w[:] = 0
    return join([s] + [spot((k * .0165, -.0365, .0555 if not leap else .0485), (.0042, .0046, .0042), '#1a130c', 7, 6) for k in (-1, 1)])


def fish(far):
    """a char that has lived its life without light: pale, almost white, its fins like wet paper"""
    n, m = (7, 9) if far else (14, 24); A = np.arange(n) / n * 6.283; T = np.linspace(0, 1, m); y = -.14 + .27 * T; h = .030 * np.sin(np.clip(T * 1.12 + .03, 0, 1) * math.pi) ** .75 * (1 - .35 * T) + .004; w = h * .58
    P = np.stack([np.cos(A)[None] * w[:, None], np.repeat(y[:, None], n, 1), np.sin(A)[None] * h[:, None]], 2); C = lerp(hx('#e9d6c8'), hx('#bfa9a0'), ss(-.2, .9, np.sin(A))[None, :, None]) * (.9 + .16 * noise(P[..., 0] * 200, P[..., 1] * 200, P[..., 2] * 200))[..., None]; s = loft(P, C, V(0, -1, 0), V(0, 1, 0), hx('#d9c3b8'), 2); s.w[:] = np.clip(.5 + (s.p[:, 1] + .02) / .15 * .36, 0, .86) * (s.p[:, 1] > -.02); L = [s]
    def fin(P, c='#e3cfc6'): P = np.array(P, float); q = Skin(P, [(0, i, i + 1) for i in range(1, len(P) - 1)]); q.c[:] = hx(c); q.normals(); q.w[:] = np.where(P[:, 1] > -.02, np.clip(.5 + (P[:, 1] + .02) / .15 * .36, .5, 1), 0); b = Skin(q.p.copy(), q.f[:, ::-1].copy()); b.c, b.w, b.n = q.c * .9, q.w, -q.n; return [q, b]
    L += fin([(0, .115, 0), (0, .145, .034), (0, .178, .046), (0, .162, .0), (0, .176, -.040), (0, .145, -.030)]) + fin([(0, -.020, .026), (0, .0, .056), (0, .035, .046), (0, .040, .024)]) + fin([(0, .050, -.018), (0, .070, -.044), (0, .085, -.012)])
    for k in (-1, 1): L += fin([(k * .014, -.075, -.010), (k * .050, -.050, -.022), (k * .044, -.035, -.020), (k * .015, -.058, -.012)]); L.append(spot((k * .0125, -.112, .006), (.003, .0045, .0045), '#5b3b3d', 6, 5))
    return join(L)


def beetle(far):
    """black, with a blue shine at its rims"""
    L = [spot((0, .006, .0085), (.0085, .0140, .0070), '#17171c', 9, 7), spot((0, -.011, .0075), (.0062, .0050, .0050), '#1d1c22', 8, 6), spot((0, -.0175, .0065), (.0036, .0036, .0032), '#121216', 6, 5)]
    for k in (-1, 1):
        L.append(tube([V(k * .002, -.020, .007), V(k * .008, -.029, .010), V(k * .011, -.035, .008)], [.0006, .0005, .0003], 3, 3, hx('#2a2420')))
        for j, yy in enumerate((-.010, .001, .010)): L.append(set_w(tube([V(k * .005, yy, .006), V(k * .013, yy + (j - 1) * .004, .010), V(k * .019, yy + (j - 1) * .009, .0005)], [.0014, .0011, .0006], 4, 4, hx('#1b1716')), .10 + .08 * ((j + (k > 0)) % 2)))
    return join(L)


def moth(far):
    """the herald moth, that sleeps the winter in caves: rust and grey, its edges ragged"""
    L = [set_w(tube([V(0, -.014, 0), V(0, 0, .001), V(0, .018, -.001)], [.0028, .0042, .0012], 6, 7, hx('#6d5642'), cap=True), 0)]
    for k in (-1, 1):
        P = np.array([(k * .002, -.007, .001), (k * .016, -.017, .002), (k * .030, -.014, .002), (k * .027, -.004, .002), (k * .029, .004, .002), (k * .018, .006, .001), (k * .021, .016, .0), (k * .011, .018, .0), (k * .002, .006, .001)]); s = Skin(np.concatenate([P, [P.mean(0)]]), [(9, i, (i + 1) % 9) for i in range(9)]); C = np.array([hx(c) for c in ('#8a6a4c', '#a1643a', '#c08a58', '#7b5f4b', '#a98a68', '#8f7a64', '#b09a80', '#9a8468', '#7d624a', '#b4552c')]); s.c = C; s.normals(); s.n[:] = (0, 0, 1); s.w = np.clip(.5 + np.abs(s.p[:, 0]) / .030 * .5, .5, 1); b = Skin(s.p.copy(), s.f[:, ::-1].copy()); b.c, b.w, b.n = s.c * .85, s.w, -s.n; L += [s, b]
    return join(L)


def spider(far):
    """the cave's own, darker and stouter than it is, to be seen at all from the eye behind him: brown and shining, a round body, long legs held far out"""
    L = [spot((0, .012, .010), (.0105, .0135, .0100), '#35221a', 10, 8), spot((0, -.006, .009), (.0062, .0072, .0048), '#4a2f20', 8, 6)]
    for k in (-1, 1):
        for j, a in enumerate((-1.15, -.45, .35, 1.05)): d = V(k * math.cos(a), math.sin(a), 0); l = (.050, .040, .034, .046)[j]; L.append(set_w(tube([V(0, -.005, .009) + d * .004, V(0, -.005, .009) + d * l * .42 + UP * .016, V(0, -.005, .009) + d * l * .78 + UP * .006, V(0, -.005, 0) + d * l * 1.05], [.0024, .0021, .0015, .0007], 4, 7, lambda t, a_, p: np.where((np.abs((t * 5) % 1 - .5) < .22)[:, None], hx('#1f1410'), hx('#6d4830'))), .10 + .08 * ((j + (k > 0)) % 2)))
    return join(L)


def centipede(far):
    """the stone centipede: flat, chestnut and shining, a plate and a pair of legs, a plate and a pair of legs; the last pair trails, the feelers are never still"""
    N = 9 if far else 15; L = [spot((0, -.062, .0050), (.0052, .0056, .0030), '#8a3f1c', 9, 6)]
    for j in range(N):
        t = (j + .5) / N; y = -.056 + .112 * t; w = .0052 * (1 - .30 * abs(t - .45) ** 1.5 * 2); L.append(spot((0, y, .0048), (w, .0046 * 15 / N, .0026), '#7a3a1b' if j % 2 else '#99532a', 8, 5))
        for k in (-1, 1): r = .0125 + .004 * t; L.append(set_w(tube([V(k * w * .7, y, .0050), V(k * r * .62, y + .003 + .004 * t, .0082), V(k * r, y + .006 + .008 * t, .0004)], [.0009, .0007, .0003], 3, 3, hx('#c98a4a')), .10 + .08 * ((j * .5 + (k > 0)) % 4)))
    for k in (-1, 1):
        L.append(tube([V(k * .002, -.066, .0050), V(k * .010, -.080, .0085), V(k * .017, -.094, .0040)], [.0008, .0006, .0003], 3, 4, hx('#a8602f')))
        L.append(tube([V(k * .003, .055, .0045), V(k * .008, .070, .0060), V(k * .011, .086, .0015)], [.0011, .0008, .0004], 3, 4, hx('#b87038')))
    return join(L)


def roost(far):
    """a bat asleep: head down, the wings folded round it like a leaf"""
    n, m = (6, 7) if far else (12, 16); A = np.arange(n) / n * 6.283; T = np.linspace(0, 1, m); r = np.interp(T, [0, .12, .35, .62, .82, 1], [.004, .012, .026, .024, .014, .004]); z = -.012 - .105 * T
    P = np.stack([np.cos(A)[None] * r[:, None] * 1.05, np.sin(A)[None] * r[:, None] * .75, np.repeat(z[:, None], n, 1)], 2); g = noise(P[..., 0] * 90, P[..., 1] * 90, P[..., 2] * 50); C = lerp(hx('#2a211c'), hx('#5b4636'), ss(.3, .75, g)[..., None]) * (1 - .45 * np.exp(-(np.sin(A) + .85) ** 2 / .05)[None, :, None]); s = loft(P, C, UP, -UP, hx('#3a2c22'), 2); s.w[:] = 0; L = [s, spot((0, -.004, -.118), (.0105, .0115, .0110), '#6a4f3a', 8, 6), spot((0, -.0125, -.121), (.005, .006, .005), '#3a2a20', 6, 5)]
    for k in (-1, 1): L += [spot((k * .0085, .001, -.126), (.0050, .0022, .0085), '#4a372b', 6, 5), tube([V(k * .005, 0, .004), V(k * .006, 0, -.018)], [.0022, .0028], 4, 2, hx('#2b211c'))]
    s = join(L); s.w[:] = 0; return s


for k, f in {'cave_rat': rat, 'cave_frog': frog, 'cave_frog_leap': lambda far: frog(far, True), 'cave_fish': fish, 'cave_beetle': beetle, 'cave_moth': moth, 'cave_spider': spider, 'cave_centipede': centipede, 'cave_roost': roost}.items():
    if want(k): O.add(k, f(False), f(True))
O.save()

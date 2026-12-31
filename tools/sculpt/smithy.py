"""blender -b --factory-startup -P tools/sculpt/smithy.py -- <work>/smithy : the metals and what they are worked with (chapter 2, Robin, 2026-12-29). What lies in the bag stands on the ground, z 0, its middle over 0:
copperOre, copperBar, ironBar, charcoal, silver, smithTongs. What he builds: furnace, anvil, smithHearth (with its bellows), charClamp; their front toward -y. smithHammer lies in the hand as all that is held."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ch1kit as KIT
from ch1kit import *
G = borrow('ch1gear', KIT, ['H', 'peg', 'haft', 'lash', 'grip', 'CORD', 'nz', 'lathed', 'HIDE', 'iron', 'rs']); iron, lathed, haft, lash, grip, peg, HIDE = G.iron, G.lathed, G.haft, G.lash, G.grip, G.peg, G.HIDE
O = Set(sys.argv[sys.argv.index('--') + 1]); TAU = 6.283185; CLAY = ['#a88463', '#93704f', '#b8926c']; STONES = ['#8a847c', '#7a756f', '#968e83', '#6f6b66']
GLOWS = 242 / 255      # the weight of what glows by itself, which the game's shader reads (game/shaders/thing.gdshaderinc, MARKED): how hot, its colour says
def add(name, make, far=.24, vox=None, k=.6, ground=0.0):
    if want(name): s = make(); s = join(s) if isinstance(s, list) else s; s.w = np.where(s.w == GLOWS, GLOWS, 0.); O.put(name, s, max(160, int(len(s.f) * far)), vox=vox, k=k, ground=ground)
def lumpy(c, r, seed, tris, col, amp=.30, vox=None, flat=None):
    """a broken lump: an egg with its sides struck off"""
    R = np.random.RandomState(seed); r = np.array(r, float); vox = vox or r.max() / 11; f = Field(-r * 1.4, r * 1.4, vox); f.ell((0, 0, 0), r)
    for i in range(11): d = unit(R.normal(size=3)); X, Y, Z = f.grid()[1:]; q = R.uniform(.62, .92) * np.linalg.norm(r * d); f.d = np.maximum(f.d, X * d[0] + Y * d[1] + Z * d[2] - q).astype(F)
    if flat is not None: f.d = np.maximum(f.d, -flat - f.grid()[3]).astype(F)
    m = f.mesh(tris); m.normals(); m.c = np.clip(col(m.p, m.n), 0, 1); m.p = m.p + np.array(c, float); return m
def ore():
    """copper as the north's rock gives it: grey stone shot through with green, a bright seam where it broke"""
    def col(p, n):
        q, g, b = fbm(p[:, 0] * 26, p[:, 1] * 26, p[:, 2] * 26), fbm(p[:, 0] * 20 + 9, p[:, 1] * 20, p[:, 2] * 20 + 4), noise(p[:, 0] * 34, p[:, 1] * 20 + 5, p[:, 2] * 34); c = lerp(hx('#5f5a57'), hx('#8f8880'), ss(.3, .7, q)[:, None]); c = lerp(c, lerp(hx('#3f7f69'), hx('#79b79a'), ss(.4, .7, b)[:, None]), (ss(.50, .60, g) * .95)[:, None]); return lerp(c, hx('#c98256'), (ss(.66, .72, b) * ss(.56, .46, g))[:, None])
    return [lumpy(c, r, s, n, col, flat=r[2] * .70) for c, r, s, n in (((-.055, .012, .046), (.078, .062, .062), 3, 900), ((.062, -.022, .038), (.062, .052, .050), 8, 700), ((.012, .078, .028), (.045, .040, .038), 12, 500), ((.014, -.080, .020), (.036, .030, .028), 17, 360))]
add('copperOre', ore, .3)
def copper(m, seed, bright=None):
    m.normals() if m.n is None else 0; p = m.p; q = fbm(p[:, 0] * 30 + seed, p[:, 1] * 30, p[:, 2] * 30); m.c = lerp(hx('#a5654a') * .68, hx('#a5654a') * 1.18, ss(.30, .64, q)[:, None]); m.c = np.clip(lerp(m.c, hx('#dba585'), (ss(.55, .9, m.n[:, 2]) * .25 + (np.clip(bright(p), 0, 1) if bright else 0))[:, None]), 0, 1); return m
def ingot(c, a, L, w, h, seed):
    f = Field((-L / 2 - .02, -w / 2 - .02, -.01), (L / 2 + .02, w / 2 + .02, h + .02), .0046); X, Y, Z = f.grid()[1:]; t = np.clip(Z / h, 0, 1); f.d = np.maximum(np.maximum(np.abs(X) - L / 2 + .016 * t + .006 * np.sin(Y * 90 + seed), np.abs(Y) - w / 2 + .012 * t), np.maximum(Z - h - .004 * (noise(X * 30 + seed, Y * 30) - .5), -Z)).astype(F); f.smooth(1); m = f.mesh(420); m.normals(); M = rot(0, 0, a); copper(m, seed); m.p = m.p @ M.T + np.array(c, float); m.normals(); return m
def copperbar(): return [ingot((0, -.034, 0), .06, .230, .062, .030, 1), ingot((.008, .036, 0), -.05, .226, .062, .030, 5), ingot((.002, .002, .030), .34, .222, .060, .030, 9)] + [cord([V(.05 + .003 * math.sin(k), math.cos(k / 12 * TAU) * .078, .033 + math.sin(k / 12 * TAU) * .036) for k in range(13)], .0042, G.CORD)] * 0
add('copperBar', copperbar, .35)
def ironbar():
    """bars as they are paid with: long, a hand's end hammered flat like a spade; five tied together"""
    L = []; R = np.random.RandomState(4)
    for i in range(5):
        y, z = ((i - 1) * .040, .013) if i < 3 else ((i - 3.5) * .040, .036); a = R.uniform(-.03, .03); n = 16; P, C = np.zeros((n, 8, 3)), np.zeros((n, 8, 3)); A = np.arange(8) / 8 * TAU + .39
        for k, t in enumerate(np.linspace(0, 1, n)): w = lerp(.0135, .0175, ss(.55, .80, t)) * (1 - .35 * ss(.92, 1, t)) + .014 * ss(.72, .86, t) * (1 - ss(.94, 1.02, t)); h = lerp(.0110, .0036, ss(.60, .92, t)); x = lerp(-.21, .21, t); P[k] = np.stack([np.full(8, x + R.uniform(-.001, .001)), y + a * x + np.sign(np.cos(A)) * np.abs(np.cos(A)) ** .6 * w, z + np.sign(np.sin(A)) * np.abs(np.sin(A)) ** .6 * h + (.011 - h) * 0], 1)
        q = loft(P, C, -X_, X_, hx('#8b9197')); L.append(iron(q, i, lambda p: ss(.13, .21, p[:, 0]) * .35, '#4a4d52', '#868c92', 34))
    for x in (-.095, .055): L.append(cord([V(x + .004 * math.sin(k), .001 + math.cos(k / 14 * TAU) * .066, .024 + math.sin(k / 14 * TAU) * .030) for k in range(15)], .0045, G.CORD))
    return L
add('ironBar', ironbar, .3)
def coals(R, n, rx, ry, h, z0=0., r=(.016, .034), hot=None):
    L = []
    for i in range(n):
        a, d = R.uniform(0, TAU), math.sqrt(R.rand()) * .95; x, y = math.cos(a) * d * rx, math.sin(a) * d * ry; q = cobble((x, y, z0 + h * (1 - d * d) + R.uniform(0, .012) + .012), (R.uniform(*r), R.uniform(*r) * .8, R.uniform(*r) * .7), int(R.randint(9999)), CH, 6, 4, 5); L.append(q)
        if hot: k = hot(d) * ss(.75, .35, noise(q.p[:, 0] * 60 + i, q.p[:, 1] * 60, q.p[:, 2] * 60)); q.c = np.clip(lerp(q.c, lerp(hx('#b5381a'), hx('#ffb347'), noise(q.p[:, 0] * 40, q.p[:, 1] * 40)[:, None]), k[:, None]), 0, 1); q.w[:] = GLOWS if k.max() > .12 else 0
    return L
def glede(rx, ry, h, z0, seed, at=(0, 0)):
    """the bed of embers between the coals: brightest where the wind of the bellows goes, dull red toward its edge"""
    a, d = np.meshgrid(np.linspace(0, TAU, 25), np.linspace(1, .04, 8), indexing='ij'); x, y = np.cos(a) * d * rx, np.sin(a) * d * ry; q = noise(x * 26 + seed, y * 26); k = np.clip(ss(1.05, .35, d) * (.35 + .9 * q), 0, 1)[..., None]
    c = np.where(k < .5, lerp(hx('#5a1c0c'), hx('#d4501a'), k * 2), lerp(hx('#d4501a'), hx('#ffb950'), k * 2 - 1)); i, j = np.meshgrid(np.arange(24), np.arange(7), indexing='ij'); i = (i * 8 + j).ravel()
    s = Skin(np.stack([x + at[0], y + at[1], z0 + h * .62 * (1 - d * d) + .012 * q], 2).reshape(-1, 3), np.concatenate([np.stack([i, i + 8, i + 9], 1), np.stack([i, i + 9, i + 1], 1)])); s.c = np.clip(c, 0, 1).reshape(-1, 3); s.normals()
    if s.n[:, 2].mean() < 0: s.f = s.f[:, ::-1]; s.normals()
    s.w[:] = GLOWS; return s
def charcoal():
    R = np.random.RandomState(6); L = coals(R, 34, .11, .10, .055, 0, (.018, .032))
    for i in range(7): a = R.uniform(0, TAU); c = V(R.uniform(-.06, .06), R.uniform(-.05, .05), .045 + .022 * (i % 3)); d = V(math.cos(a), math.sin(a), R.uniform(-.25, .25)) * R.uniform(.05, .075); q = log(c - d, c + d, .0165, .0150, ['#2c2826', '#35302d'], 90 + i, 9, 5, .10, end='#4a4643', char=False); L.append(q)
    return L
add('charcoal', charcoal, .3)
def silver():
    """silver by weight: coins, a ring cut through, a twisted arm ring, bits hacked off, a small bar"""
    R = np.random.RandomState(9); S0, S1 = hx('#8d9094'), hx('#e6e9e6'); L = []
    def shine(q, seed): q.normals() if q.n is None else 0; p = q.p; g = fbm(p[:, 0] * 90 + seed, p[:, 1] * 90, p[:, 2] * 90); q.c = np.clip(lerp(S0, S1, np.clip(.25 + .55 * np.clip(q.n[:, 2], 0, 1) + (g - .5) * .9, 0, 1)[:, None]), 0, 1); return q
    for i in range(11): a, d = R.uniform(0, TAU), math.sqrt(R.rand()) * .062; q = lathe([(.0005, 0), (.0125, 0), (.0130, .0010), (.0112, .0019), (.0095, .0014), (.0005, .0019)], 12, '#d8dad6'); q.p = q.p @ rot(R.uniform(-.4, .4), R.uniform(-.4, .4), 0).T + V(math.cos(a) * d, math.sin(a) * d, .003 + .0065 * (i // 3)); q.normals(); L.append(shine(q, i))
    T = np.linspace(.45, TAU - .15, 34); L.append(shine(tube([V(math.cos(t) * .040 + .012, math.sin(t) * .038 + .006, .020 + .008 * math.sin(t)) for t in T], [.0058, .0066, .0058], 8, 66, S1, lambda t, a: .16 * np.sin(a * 3 + t * 95)), 3))
    for c, r, s in (((-.050, -.030, .010), (.016, .009, .008), 4), ((.052, .036, .009), (.013, .010, .007), 6), ((-.030, .048, .008), (.012, .008, .007), 8)): L.append(shine(lumpy(c, r, s, 120, lambda p, n: p * 0 + S1), s))
    q = board((-.066, .006, .010), (-.018, .040, .012), .016, .010, (0, 0, 1), '#d8dad6', 3, 3, wear=0); L.append(shine(q, 2)); return L
add('silver', silver, .4)
def hammer():
    f = Field((-.075, -.035, .255), (.085, .035, .325), .0030); f.box((.004, 0, .290), (.050, .0195, .0195), rd=.006); f.box((.050, 0, .290), (.012, .0225, .0225), rd=.005, k=.004); X, Y, Z = f.grid()[1:]; f.d = np.where(X < -.012, np.maximum(f.d, np.abs(Z - .290) - lerp(.004, .020, np.clip((X + .050) / .038, 0, 1))), f.d).astype(F); m = iron(f.mesh(700), 4, lambda p: ss(.052, .062, p[:, 0]) * .7 + ss(-.036, -.046, p[:, 0]) * .6, '#4a4d52', '#7f858b')
    return haft(-.10, .318, .0135, ['#b08a5c'], 5, .004) + [m]
add('smithHammer', hammer, .4, ground=None)
def tongs(): return [iron(tube([V(-.23, s * .028, .010), V(-.05, s * .016, .010), V(.02, -s * .004, .010 + .006 * s), V(.09, -s * .018, .010), V(.135, -s * .006, .010)], [.0062, .0070, .0080, .0072, .0060], 7, 16, hx('#6c7076')), 3 + s, None, '#4a4d52', '#7f858b') for s in (-1, 1)] + [peg((.02, 0, .014), Z_, .0075, .010, '#8b9197')]
add('smithTongs', tongs, .5)

def apples():
    """three red apples off an old tree, no two alike, a leaf on one"""
    L = []
    for i, (x, y, z, r, tl) in enumerate(((-.036, .008, .030, .036, .25), (.040, -.004, .029, .034, -.4), (.004, -.050, .026, .031, .5))):
        P = [(.0005, -r * .78), (r * .30, -r * .86), (r * .72, -r * .62), (r * .98, -r * .05), (r * .94, r * .42), (r * .60, r * .80), (r * .28, r * .82), (r * .06, r * .62), (.0005, r * .58)]; q = lathe([(a, b) for a, b in P[::-1]] if False else P, 16, '#a92f24'); q.normals()
        if (q.n * q.p).sum(1).mean() < 0: q.f = q.f[:, ::-1]; q.normals()
        n = noise(q.p[:, 0] * 50 + i * 5, q.p[:, 1] * 50, q.p[:, 2] * 18); sun = ss(-.4, .8, (q.p @ unit(np.array([.6, -.5, .5]))) / r); q.c = np.clip(lerp(hx('#c9a83e'), lerp(hx('#c0392a'), hx('#8a211e'), n[:, None]), np.clip(.35 + sun * .9 + (n - .5) * .5, 0, 1)[:, None]), 0, 1); q.c = lerp(q.c, hx('#8a7a3a'), ss(r * .30, r * .08, np.hypot(q.p[:, 0], q.p[:, 1]))[:, None] * .8)
        st = tube([V(0, 0, r * .55), V(.002, .001, r * .95), V(.007, .002, r * 1.30)], [.0020, .0016, .0022], 5, 4, hx('#4d3626')); M = rot(tl, tl * .6, i * 2.0); g = [q, st]
        if i == 0: g.append(sheet(np.array([[V(.004 + u * .034, (v - .5) * .020 * math.sin(math.pi * min(1, u * .9 + .08)), r * 1.12 + .010 * u - .012 * u * u + .004 * abs(v - .5)) for v in (0, .5, 1)] for u in np.linspace(0, 1, 6)]), hx('#6f8a38') * np.ones((6, 3, 1)), .0008))
        for k in g: k.p = k.p @ M.T + V(x, y, z); k.normals(); L.append(k)
    return L
add('apple', apples, .4)
def keys():
    """the house's keys on an iron ring: long shanks, broad bits with their teeth cut in, a scrap of the red band she wore them by"""
    L = [iron(tube([V(math.cos(a) * .040, math.sin(a) * .040, .008) for a in np.linspace(0, TAU, 25)], [.0036], 7, 34, hx('#6c7076')), 2, None, '#4a4d52', '#868c92')]
    for i, (a, ln, br) in enumerate(((-1.95, .125, 3), (-1.45, .150, 2), (-.95, .112, 4))):
        g = [tube([V(0, 0, 0), V(ln, 0, 0)], [.0044, .0038], 7, 4, hx('#6c7076'), cap=True), tube([V(math.cos(t) * .0115 - .010, math.sin(t) * .0115, 0) for t in np.linspace(0, TAU, 15)], [.0030], 6, 18, hx('#6c7076'))]
        for k in range(br): g.append(board((ln - .006 - k * .013, .003, 0), (ln - .006 - k * .013, .030 - .004 * (k % 2), 0), .0075, .0040, (0, 0, 1), '#6c7076', 3 + k, 2, wear=0))
        g.append(board((ln - .006 - (br - 1) * .013, .0045, 0), (ln - .002, .0045, 0), .006, .0040, (0, 0, 1), '#6c7076', 9, 2, wear=0)); q = join([iron(k_, i, lambda p: ss(ln * .7, ln, p[:, 0]) * .5, '#4a4d52', '#868c92') for k_ in g]); q.p = q.p @ rot(0, 0, a).T + V(math.cos(a) * .042, math.sin(a) * .042, .008 + .007 * (i % 2)); q.normals(); L.append(q)
    return L + [cord([V(.028, .026, .010), V(.052, .044, .013), V(.076, .036, .006), V(.098, .050, .005)], .0052, '#a13a2c'), cord([V(.030, .030, .012), V(.044, .062, .010), V(.066, .078, .005)], .0046, '#8d3226')]
add('thorgunnaKeys', keys, .5)
def bell():
    """a small church bell as the south's priests ring it by hand: forged of iron sheet, folded and riveted, washed with copper; a loop to hold it by"""
    P = [(.079, 0), (.074, .012), (.068, .05), (.061, .10), (.053, .135), (.036, .152), (.0005, .156)]; q = lathe(P, 24, '#a5764a', sq=(1, .74)); q.normals(); p = q.p; g = fbm(p[:, 0] * 24, p[:, 1] * 24, p[:, 2] * 24); q.c = np.clip(lerp(hx('#7b5a3a'), hx('#c79a5a'), ss(.32, .66, g)[:, None]), 0, 1); q.c = lerp(q.c, hx('#5c6f5a'), (ss(.60, .70, noise(p[:, 0] * 40 + 4, p[:, 1] * 40, p[:, 2] * 30)) * .55)[:, None]); q.c = lerp(q.c, hx('#e0bd80'), (ss(.012, 0, p[:, 2]) * .8)[:, None])
    inn = Skin(q.p * V(.93, .93, .96), q.f[:, ::-1]); inn.normals(); inn.c = np.tile(hx('#4a3a2c'), (len(q.p), 1)); L = [q, inn]
    for s in (-1, 1): L += [board((s * .078, 0, .008), (s * .056, 0, .132), .016, .005, (0, 1, 0), '#8f6a42', 5, 4, wear=0)] + [peg((s * (.079 - .021 * k / 3), -.004, .018 + k * .034), (0, -1, 0), .0042, .003, '#d2a766') for k in range(4)]
    L += [tube([V(-.024, 0, .148), V(-.027, 0, .176), V(-.014, 0, .200), V(.014, 0, .200), V(.027, 0, .176), V(.024, 0, .148)], [.0058], 7, 18, hx('#6b5b4c')), tube([V(0, 0, .14), V(.004, 0, .05), V(.010, 0, .004)], [.004, .005, .011], 7, 6, hx('#55585c'), cap=True)]; return L
add('bell', bell, .4)

# ---------------------------------------------------------------- what he builds
def ring_of(n, rx, ry, z, r, seed, cc=STONES, gap=None, lean=0.):
    R = np.random.RandomState(seed); L = []
    for i in range(n):
        a = (i + R.uniform(-.12, .12)) / n * TAU
        if gap and abs(math.remainder(a - gap[0], TAU)) < gap[1]: continue
        L.append(cobble((math.cos(a) * rx, math.sin(a) * ry, z), (r[0] * R.uniform(.85, 1.15), r[1] * R.uniform(.85, 1.1), r[2] * R.uniform(.85, 1.15)), int(R.randint(9999)), cc[R.randint(len(cc))], 10, 7, 3.4)); q = L[-1]; M = rot(0, 0, a + math.pi / 2); c = V(math.cos(a) * rx, math.sin(a) * ry, z); q.p = (q.p - c) @ M.T + c; q.n = q.n @ M.T
    return L
def furnace():
    """a shaft furnace of clay and stones, as tall as his chest: it takes ore and charcoal in at the top, the mouth at its foot is broken open for what has run together; reddened by the fire, cracked, mended with fresh clay"""
    H = 1.16; f = Field((-.56, -.56, -.05), (.56, .56, H + .10), .0165); X, Y, Z = f.grid()[1:]; r = np.sqrt(X ** 2 + Y ** 2); t = np.clip(Z / H, 0, 1); th = np.arctan2(Y, X); R_ = np.interp(t, [0, .12, .5, .85, .97, 1], [.455, .400, .315, .262, .275, .262]) + .012 * np.sin(th * 3 + 1 + Z * 4) + .016 * (noise(np.cos(th) * 2.4, np.sin(th) * 2.4, Z * 5) - .5); f.d = np.maximum(r - R_, np.maximum(-Z, Z - H - .02 * np.sin(th * 2 + .6))).astype(F)
    f.chain([(0, 0, .30), (0, 0, H + .2)], [.150, .165], .02, cut=True); f.put(lambda X, Y, Z: np.maximum(np.sqrt((X / .150) ** 2 + (np.maximum(Z - .10, 0) / .165) ** 2) * .15 - .15, np.maximum(Y + .05, -.6 - Y)), V(-.2, -.6, -.05), V(.2, -.05, .32), .02, cut=True); f.smooth(1)
    m = f.mesh(5200); m.normals(); p = m.p; q = fbm(p[:, 0] * 7, p[:, 1] * 7, p[:, 2] * 7); m.c = lerp(hx(CLAY[1]), hx(CLAY[2]), ss(.3, .7, q)[:, None]); a = np.arctan2(p[:, 0], -p[:, 1]); mouth = np.exp(-(a / .55) ** 2 - ((p[:, 2] - .20) / .22) ** 2); top = ss(H - .16, H, p[:, 2]); m.c = lerp(m.c, hx('#a4553a'), np.clip(mouth * .9 + ss(.55, .75, fbm(p[:, 0] * 4 + 3, p[:, 1] * 4, p[:, 2] * 3)) * .5, 0, 1)[:, None]); m.c = lerp(m.c, hx('#332a27'), np.clip(top * .75 + mouth ** 4 * .7, 0, 1)[:, None])
    e, w = cells(a * 3.4, p[:, 2] * 6.5, 5); m.c = lerp(m.c, hx('#4a3429'), (ss(.075, .015, e) * .75 * (np.hypot(p[:, 0], p[:, 1]) > .2))[:, None]); inn = np.hypot(p[:, 0], p[:, 1]) < .19; m.c = np.where(inn[:, None], hx('#2b2422') * (.8 + .5 * q[:, None]), m.c); L = [m]
    L += ring_of(13, .455, .455, .07, (.115, .085, .095), 7, gap=(-math.pi / 2, .50)) + [cobble((s * .205, -.415, .09), (.075, .085, .115), 40 + s, STONES[1], 10, 7, 3.4) for s in (-1, 1)] + [cobble((0, -.375, .315), (.205, .070, .062), 44, STONES[0], 12, 7, 3.4)]
    R = np.random.RandomState(8); g = coals(R, 26, .13, .10, .06, .02, (.02, .036), lambda d: .9 * ss(1.0, .3, d))
    g.append(glede(.125, .095, .06, .020, 9))
    for q_ in g: q_.p[:, 1] -= .28
    sl = [lumpy((.24 * math.cos(a_), -.62 + .16 * math.sin(a_), .02), (R.uniform(.03, .055), R.uniform(.03, .05), .028), 60 + i, 130, lambda p, n: np.tile(hx('#3b3836'), (len(p), 1)) * (.8 + .7 * noise(p[:, 0] * 60, p[:, 1] * 60, p[:, 2] * 60))[:, None]) for i, a_ in enumerate((.3, 1.5, 2.6, 4.4))]
    ty = tube([V(.62, .10, .30), V(.40, .06, .24), V(.26, .04, .20)], [.045, .036, .030], 9, 6, hx('#8a5a41'), cap=True); return L + g + sl + [ty]
add('furnace', furnace, .22, .03)
def anvil():
    """a block of iron with one horn, let into a stump bound with iron; his tongs lie by it (the hammer is in his hand while he works)"""
    L = trunk('oak', (0, 0, 0), (0, 0, .56), .245, .232, 44, 44, 9) + [iron(lathe([(.246, z), (.254, z + .004), (.253, z + .036), (.244, z + .040)], 28, '#6c7076'), 3) for z in (.44,)]
    f = Field((-.30, -.12, -.02), (.34, .12, .26), .0085); f.box((0, 0, .03), (.085, .070, .035), rd=.010); f.box((0, 0, .090), (.058, .047, .052), rd=.010, k=.02); f.box((-.015, 0, .168), (.145, .062, .046), rd=.006, k=.02); f.limb((.11, 0, .172), (.31, 0, .196), .050, .010, .02); f.d = np.maximum(f.d, f.grid()[3] - .212).astype(F); s = iron(f.mesh(1700), 8, lambda p: ss(.200, .212, p[:, 2]) * .75, '#4a4d52', '#7f858b', 16); s.p = s.p + V(0, 0, .555); s.normals(); L.append(s)
    t = join(tongs()); t.p = t.p @ rot(0, 0, -.35).T + V(-.10, -.165, .565); t.normals(); return L + [t]
add('anvil', anvil, .22, .03)
def hearthsmith():
    """a raised hearth of stones filled with sand, coals in a hollow, a low wall behind it and the bellows at its side: two leaves of board with a hide folded between them, on a trestle"""
    R = np.random.RandomState(17); L = []; hxx, hy, H = .56, .44, .70; cc = STONES
    for side in range(4):
        half = hxx if side % 2 == 0 else hy; n = 4 if side % 2 == 0 else 3
        for row, z in enumerate((.09, .26, .43, .59)):
            m_ = n + (row % 2); w = 2 * half / m_
            for i in range(m_):
                u = -half + (i + .5) * w; c = [(u, -hy + .06, z), (hxx - .06, u, z), (u, hy - .06, z), (-hxx + .06, u, z)][side]; r = (w / 2 * 1.03, .10, .092) if side % 2 == 0 else (.10, w / 2 * 1.03, .092); L.append(cobble(c, r, int(R.randint(9999)), cc[R.randint(4)], 11, 7, 4.2))
    L.append(board((-hxx + .06, 0, H - .05), (hxx - .06, 0, H - .05), hy * 1.8, .03, (0, 0, 1), '#5a5048', 3, 2, wear=0))
    for i in range(15): a = i / 15 * TAU; L.append(cobble((np.clip(math.cos(a) * .66, -hxx + .07, hxx - .07), np.clip(math.sin(a) * .52, -hy + .07, hy - .07), H), (.115, .100, .070), 500 + i, cc[i % 4], 10, 6, 3.6))
    for k, z in enumerate((.84, .98, 1.11)): L += [cobble((x, hy - .06, z), (.125, .090, .082), int(R.randint(9999)), cc[R.randint(4)], 11, 7, 4.0) for x in np.linspace(-.40, .40, 5 if k % 2 == 0 else 4)[: 5 - k]]
    bed = lathe([(.40, H - .04), (.30, H + .015), (.16, H + .02), (.05, H - .01), (.001, H - .015)], 22, '#3a3532', sq=(1.05, .80)); bed.c = np.clip(bed.c * (.7 + .6 * noise(bed.p[:, 0] * 30, bed.p[:, 1] * 30))[:, None], 0, 1); L.append(bed); L += [glede(.27, .20, .070, H - .002, 5)] + coals(R, 92, .30, .215, .070, H - .005, (.020, .038), lambda d: .95 * ss(1.02, .40, d))
    # the bellows
    B = []; lf = lambda t: np.interp(t, [0, .15, .55, .9, 1], [.05, .11, .21, .17, .06])
    for k, tilt in ((0, 0), (1, .22)): q = board((0, 0, 0), (.74, 0, 0), .43, .026, (0, 0, 1), PL, 220 + k, 12); t = np.clip(q.p[:, 0] / .74, 0, 1); q.p[:, 1] = np.clip(q.p[:, 1] / .215, -1, 1) * lf(t); q.p[:, 2] += t * tilt * .74; q.normals(); B.append(q)
    rows, s_ = 7, np.linspace(0, 1, 31); Pp = np.zeros((rows, 31, 3))
    for j in range(rows):
        v = j / (rows - 1)
        for i, q in enumerate(s_): t = 1 - abs(q * 2 - 1); sd = -1 if q < .5 else 1; tt = .04 + .92 * t; Pp[j, i] = (tt * .74, sd * float(lf(tt)) * (.97 - .16 * (j % 2)) * (1 if tt < .95 else .8), v * tt * .74 * .22 + .012)
    B.append(sheet(Pp, np.where((np.arange(rows) % 2)[:, None, None], hx('#4f3626'), hx('#8a6040')) * (.85 + .3 * noise(s_ * 40, 0 * s_)[None, :, None]) * np.ones((rows, 31, 1)), .008)); B += [log((.72, 0, .165), (.95, 0, .215), .017, .015, DARK, None, 7, 2, .02), tube([V(.04, 0, .015), V(-.12, 0, 0), V(-.36, 0, -.05)], [.034, .024, .018], 9, 5, hx('#55585c'), cap=True)]
    b = join(B); b.p = b.p + V(.80, .02, H + .10); L.append(b); L += [log((x, y, 0), (x - .03, y * .8, H + .08), .034, .030, DARK, None, 8, 4, .05) for x in (.96, 1.42) for y in (-.20, .24)] + [board((x, -.24, H + .075), (x, .28, H + .075), .07, .045, (0, 0, 1), DARK) for x in (.94, 1.40)]
    return L
add('smithHearth', hearthsmith, .20, .035)
def clamp():
    """a charcoal clamp: billets stacked on end round a pole, covered with moss and earth, a hole at its top and small ones round its foot; one side left open so that one sees what it is"""
    R = np.random.RandomState(12); f = Field((-1.05, -1.05, -.05), (1.05, 1.05, 1.02), .028); X, Y, Z = f.grid()[1:]; r = np.sqrt(X ** 2 + Y ** 2); th = np.arctan2(Y, X); H = .92; pr = H * (1 - np.clip(r / .97, 0, 1.2) ** 2.3) ; pr = pr + .07 * (noise(X * 2.6, Y * 2.6) - .5) + .035 * (noise(X * 7, Y * 7) - .5); f.d = np.maximum((Z - pr) * .62, -.03 - Z).astype(F); f.ell((0, 0, H + .02), (.12, .12, .18), .03, cut=True); f.put(lambda X, Y, Z: np.maximum(np.abs(X) - .36 * np.clip(1 - Z / .62, .0, 1) ** .7, np.maximum(Y + .30, Z - .60)), V(-.4, -1.05, -.05), V(.4, -.30, .62), .05, cut=True)
    m = f.mesh(5200); m.normals(); p = m.p; q = fbm(p[:, 0] * 5, p[:, 1] * 5, p[:, 2] * 5); m.c = lerp(hx('#4d3b2c'), hx('#806247'), ss(.3, .7, q)[:, None]); m.c = lerp(m.c, hx('#6d7f33') * (.75 + .5 * q)[:, None], (ss(.48, .62, noise(p[:, 0] * 3 + 4, p[:, 1] * 3, 1)) * ss(.1, .5, m.n[:, 2]) * .85)[:, None]); m.c = lerp(m.c, hx('#241f1d'), np.clip(np.exp(-((np.hypot(p[:, 0], p[:, 1]) / .20) ** 2)) * ss(.6, .8, p[:, 2]) + ss(.10, -.02, np.abs(p[:, 0]) - .34) * ss(-.30, -.40, p[:, 1]) * ss(.62, .5, p[:, 2]) * .5, 0, 1)[:, None]); L = [m]
    for i in range(17): u = lerp(-.33, .33, (i + .5) / 17); d = (i % 2) * .05; h = .56 * (1 - (abs(u) / .42) ** 2) ** .5 + .02; L.append(log((u * 1.03 + R.uniform(-.01, .01), -.56 - d + abs(u) * .30, 0), (u * .82, -.40 - d * .5 + abs(u) * .22, h), .026, .022, ['#4d4038', '#5f4b3c', '#3a322e'], 60 + i, 8, 4, .06, end='#a98a66', char=False))
    L += [cobble((math.cos(a) * .99, math.sin(a) * .99, .04), (.10, .08, .065), 90 + i, STONES[i % 4], 9, 6, 3.2, moss=.3) for i, a in enumerate(np.arange(14) / 14 * TAU + .2) if abs(math.remainder(a + math.pi / 2, TAU)) > .42]
    L += [log((-.95, -.72, .05), (-.36, -.98, .05), .052, .046, ['#7a6250'], 7, 10, 5, .06), log((-.90, -.86, .05), (-.40, -1.07, .05), .046, .044, ['#6f5a49'], 8, 10, 5, .06), log((-.90, -.78, .14), (-.42, -1.02, .13), .046, .042, ['#80685a'], 9, 10, 5, .06)]; return L
add('charClamp', clamp, .20, .05)
O.save()

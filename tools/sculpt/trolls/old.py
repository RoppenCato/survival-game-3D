"""The very old one, whom Skuggaby calls the Neighbour: thirty metres of him, made here at a ninth (BIG). He has stood so long that he is ground: ledges, scree and moss, a wood on his shoulders, a cairn somebody built on
one of them, roots for a beard; one eye has grown over, the other is open. Arms to his ankles, for he leans on them. blender -b --factory-startup -P old.py -- <out.glb> [quick]"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from parts import *
ARG = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else ['old.glb']; QUICK = 'quick' in ARG; BIG = 9.0
C, G, M = Clay(), Rig(), Marks()
SPINE = [V(0, 1.34, -.14), V(0, 1.66, -.18), V(0, 1.98, -.16), V(0, 2.28, .00), V(.02, 2.40, .52), V(.04, 2.30, .92)]
for n, p, q, s in zip(['hips', 'spine1', 'spine2', 'chest', 'neck', 'head'], [None, 'hips', 'spine1', 'spine2', 'chest', 'neck'], SPINE, [.14, .14, .14, .14, .10, .06]): G.add(n, p, q, s)
SH, EL, WR = V(.98, 2.40, .14), V(1.34, 1.52, .02), V(1.30, .66, .34); HP, KN, AN = V(.44, 1.28, -.08), V(.54, .72, .12), V(.54, .19, -.06)
for s, sd in SIDES:
    G.add('cla' + s, 'chest', mir((.26, 2.44, .10), sd), .12).add('arm' + s, 'cla' + s, mir(SH, sd), .13).add('fore' + s, 'arm' + s, mir(EL, sd), .08).add('hand' + s, 'fore' + s, mir(WR, sd), .06)
    G.add('thi' + s, 'hips', mir(HP, sd), .11).add('shi' + s, 'thi' + s, mir(KN, sd), .07).add('foot' + s, 'shi' + s, mir(AN, sd), .05)

# ---------------------------------------------------------------- the trunk: a mountain that leans forward, its summit over his left shoulder
C.ell('hips', (0, 1.32, -.12), (.56, .32, .44)); C.ell('spine1', (0, 1.62, -.10), (.60, .42, .52), .16); C.ell('spine1', (.05, 1.56, .22), (.48, .34, .28), .12); C.ell('spine2', (0, 1.98, -.10), (.80, .50, .60), .20); C.ell('chest', (0, 2.26, .02), (.96, .46, .62), .22)
C.ell('chest', (.34, 2.62, -.18), (.66, .52, .52), .16); C.ell('chest', (.52, 2.98, -.22), (.36, .36, .32), .12); C.ell('chest', (.44, 3.22, -.26), (.17, .20, .17), .08); C.ell('chest', (-.42, 2.56, -.20), (.60, .40, .50), .16); C.ell('chest', (-.66, 2.76, -.24), (.26, .20, .26), .08)
C.ell('spine2', (.08, 2.12, -.56), (.66, .60, .34), .18); C.ell('chest', (-.08, 2.72, -.52), (.34, .24, .24), .09); C.ell('spine1', (-.20, 1.70, -.52), (.36, .34, .24), .12)
C.chain('neck', [(0, 2.34, .16), (.02, 2.42, .48), (.04, 2.36, .74)], [.48, .40, .34], .16); C.ell('neck', (.02, 2.08, .62), (.30, .22, .24), .12)
for s, sd in SIDES:
    a, f, t, c = 'arm' + s, 'fore' + s, 'thi' + s, 'shi' + s; q = lambda x, y, z: mir((x, y, z), sd); k = 1.06 if sd < 0 else 1.0
    C.chain('cla' + s, [q(.20, 2.44, .22), q(.62, 2.58, .10), q(.94, 2.48, .08)], [.30, .36, .36], .16); C.ell(a, q(1.06, 2.34, .10), (.36 * k, .40, .38), .14); C.ell(a, q(1.16, 2.52, .02), (.24, .18, .26), .08)
    C.chain(a, [mir(SH, sd), q(1.22, 1.96, .02), mir(EL, sd)], [.31 * k, .27 * k, .225], .12); C.ell(a, q(1.34, 1.94, -.08), (.16, .30, .20), .08); C.ell(f, mir(EL, sd) + V(sd * .03, .04, -.10), (.19, .20, .18), .07)
    C.chain(f, [mir(EL, sd), q(1.38, 1.18, .10), q(1.36, .90, .22), mir(WR, sd)], [.225, .30 * k, .26 * k, .185], .10); C.ell(f, q(1.50, 1.16, .06), (.16, .34, .20), .08)
    C.ell(t, q(.36, 1.18, -.06), (.32, .34, .36), .12); C.chain(t, [mir(HP, sd), q(.50, 1.00, .06), mir(KN, sd)], [.34, .31, .26], .12); C.ell(c, mir(KN, sd) + V(0, .02, .10), (.21, .19, .15), .06)
    C.chain(c, [mir(KN, sd), q(.55, .46, .04), mir(AN, sd)], [.26, .27, .22], .10); C.ell(c, q(.62, .44, -.10), (.20, .26, .20), .08)
NAILS, HANDS = [], {}
for s, sd in SIDES:
    H, n = hand(C, G, sd, mir(WR, sd), mir((.02, -1, .16), sd), mir((.94, .06, .12), sd), {'palm': (.50, .46, .23), 'thumbx': -1 if sd > 0 else 1, 'curl': 12, 'nail': .85, 'fingers': [([.25, .19, .14], .104, -.98 * sd, -12 * sd), ([.27, .21, .15], .110, -.34 * sd, -3 * sd), ([.26, .19, .14], .104, .33 * sd, 5 * sd), ([.20, .15, .12], .090, .98 * sd, 15 * sd)], 'thumb': {'l': [.23, .17], 'r': .112}}, M)
    HANDS[s] = H; NAILS += n; B, n = foot(C, G, sd, mir(AN, sd), 14, {'long': .60, 'wide': .44, 'toes': [(.13, .098, -.72 * sd), (.11, .084, -.14 * sd), (.10, .076, .38 * sd), (.08, .066, .84 * sd)]}, M); NAILS += n

# ---------------------------------------------------------------- the head: a cliff that has been looked at for so long that it looks back
H = At(C, rx(14) @ ry(6) @ rz(5), G['head'], 1.32); HC = H.p((0, 0, .1)); HS = 1.32
H.ell('head', (0, .09, .00), (.24, .20, .27), .10); H.ell('head', (.05, .20, -.06), (.17, .11, .20), .07); H.ell('head', (0, -.02, .12), (.235, .19, .17), .08)
H.chain('head', [(-.275, .010, .12), (-.215, .100, .250), (-.095, .098, .340), (0, .050, .335), (.090, .094, .345), (.205, .110, .260), (.280, .030, .13)], [.048, .072, .078, .050, .074, .070, .046], .030, seg=2)      # the ledge over his eyes
H.ell('head', (.190, -.095, .175), (.085, .110, .095), .05, rz(-10)); H.ell('head', (-.192, -.100, .175), (.085, .110, .095), .05, rz(10))
H.chain('head', [(.004, .070, .300), (.012, .000, .350), (-.006, -.080, .385), (-.026, -.170, .402), (-.022, -.226, .385)], [.050, .066, .082, .096, .086], .034, seg=3); H.ell('head', (-.004, -.10, .290), (.105, .150, .100), .05)      # a nose like a step in the rock
H.ell('head', (.074, -.190, .355), (.058, .050, .060), .022); H.ell('head', (-.118, -.196, .348), (.060, .052, .060), .022); H.ell(None, (.040, -.256, .372), (.024, .030, .032), .010, mode='cut'); H.ell(None, (-.082, -.260, .368), (.026, .030, .032), .010, mode='cut')
MW = .205; mouth = lambda x: -.312 - .060 * np.abs(x / .20) ** 1.8 + .012 * np.sin(x * 13 + 1); H.ell('head', (0, -.20, .18), (.21, .12, .15), .05)
H.chain('head', [(x, mouth(x) + .032, .322 - 2.0 * x * x) for x in np.linspace(-.195, .195, 9)], [.026, .034, .040, .042, .042, .040, .040, .034, .026], .022)
H.chain('jaw', [(-.240, -.12, .00), (-.236, -.33, .07), (-.150, -.470, .20), (0, -.505, .280), (.150, -.465, .20), (.236, -.33, .07), (.240, -.12, .00)], [.070, .095, .100, .105, .100, .095, .070], .06, seg=2)
H.ell('jaw', (0, -.40, .18), (.20, .11, .17), .06); H.chain('jaw', [(x, mouth(x) - .042, .350 - 2.1 * x * x) for x in np.linspace(-.195, .195, 9)], [.026, .036, .043, .046, .042, .047, .043, .036, .026], .022)
H.ell('neck', (0, -.30, -.14), (.24, .20, .22), .10); G.add('jaw', 'head', H.p((0, -.06, -.01)), .04)
def slit(X, Y, Z): return np.maximum(np.maximum(np.abs(Y - mouth(X)) - .008, np.abs(X) - MW + .4 * np.maximum(0, .18 - Z)), .08 - Z)
H.put(None, slit, (-.24, -.46, .08), (.24, -.24, .44), .010, 'cut'); H.ell(None, (0, -.335, .190), (.150, .050, .130), .014, mode='cut')
EYES = [(-1, (-.114, -.022, .283), .0520), (1, (.112, -.014, .285), .0420)]
eye(H, G, -1, EYES[0][1], .0520, (15, -22), tilt=-10, k=.010, sock=1.8); eye(H, G, 1, EYES[1][1], .0420, (-3, -5), tilt=-6, k=.010, sock=1.8)
ear(H, G, 1, (.240, .010, -.03), (.90, -.35, -.35), (.40, -.10, .85), .30, .19, torn=1.0, thick=.026); ear(H, G, -1, (-.240, .000, -.03), (-.92, -.10, -.42), (-.42, -.12, .85), .36, .21, torn=.6, thick=.026)
for sd in (1, -1):
    x = lambda a, b, c: (a * sd, b, c)
    M.line(H.p([x(.085, -.060, .40), x(.155, -.140, .32), x(.220, -.270, .22), x(.238, -.400, .16)]), .020, .034, .8); M.line(H.p([x(.170, -.010, .28), x(.225, -.090, .22), x(.262, -.200, .12), x(.272, -.300, .06)]), .016, .024, .6)
    for i in range(3): M.line(H.p([x(.060 + .02 * i, -.030 - .026 * i, .34), x(.116, -.056 - .030 * i, .315), x(.180 + .01 * i, -.046 - .032 * i, .25)]), .010, .015, .7)
    for i in range(4): M.line(H.p([x(.175, .040 - .032 * i, .275), x(.225, .024 - .050 * i, .215), x(.268, .012 - .076 * i, .13)]), .009, .013, .6)
for i in range(3): M.line(H.p([(-.19 + .02 * i, .180 + .032 * i, .240 - .034 * i), (-.05, .160 + .034 * i, .295 - .036 * i), (.05, .168 + .036 * i, .295 - .038 * i), (.20 - .02 * i, .186 + .032 * i, .235 - .036 * i)]), .012, .016, .7)

# ---------------------------------------------------------------- pressed in and painted: rock in layers, frost-split, grown over
ROCK, ASH, BROWN, DEEP, MOSS, MOSS2, LICH = hx('66645d'), hx('8b887d'), hx('6a5b4a'), hx('26241f'), hx('45562c'), hx('6c7a3a'), hx('b1ad8c'); M.settle(C); WHOLE = C.field((-2.2, -.1, -1.4), (2.2, 3.8, 1.9), .025)
def finish(name, q, g):
    P, N = q.p, q.n; x, y, z = P.T; sd = np.sign(x); ax = np.abs(x); head = np.exp(-(np.linalg.norm(P - HC, axis=1) / .52) ** 6); d = np.zeros(len(P)); dark = np.zeros(len(P)); hands = sum(np.exp(-(np.linalg.norm(P - HANDS[q_].p((0, .28, 0)), axis=1) / .48) ** 8) for q_ in 'LR'); bod = np.clip(1 - .8 * head - .75 * hands, 0, 1)
    lay = y + .16 * x + .10 * z + .10 * fbm(x * 1.6, y * 1.6, z * 1.6); u = lay * 7.5; st = u - np.floor(u); step_ = ss(.0, .16, st) * ss(1.0, .55, st); rough = ss(.38, .6, fbm(x * 1.3 + 4, y * 1.3, z * 1.3)); flat = bod * (1 - .75 * (ax > .82) * (y < 2.3) - .75 * (y < 1.15) * (ax <= .82)); d += (.070 * (step_ - .5) * rough) * flat; dark = np.maximum(dark, .55 * (1 - ss(0, .12, st)) * rough * flat)      # it lies in layers, and stands out in ledges
    limb = np.clip(ss(.82, 1.02, ax) * ss(2.35, 2.1, y) + ss(1.25, 1.05, y), 0, 1); PL = P * np.stack([1 + 0 * y, 1 - .62 * limb, 1 + 0 * y], 1); ck, who = cracks(PL, .36, .045, .6); ck2, w2 = cracks(PL, .13, .07, .55, 5); d += bod * (.085 * (hash1(who) - .5) - .030 * ck) + (.25 + .75 * bod) * (.026 * (hash1(w2) - .5) - .012 * ck2)      # in blocks; on arms and legs they stand on end, like pillars of it
    dark = np.maximum(dark, np.maximum(bod * ck, .55 * ck2 * (.5 + .5 * bod)))
    ck3, w3 = cracks(P, .060, .14, .4, 9); d += .0035 * (hash1(w3) - .5) - .0045 * ck3; dark = np.maximum(dark, .35 * ck3); d += .018 * (fbm(x * 6, y * 6, z * 6) - .5) + .006 * (noise(x * 22, y * 22, z * 22) - .5)
    for J, r in ((EL, .24), (KN, .24), (WR, .20), (AN, .20)):
        w = np.exp(-(np.linalg.norm(P * np.stack([sd, sd * 0 + 1, sd * 0 + 1], 1) - J, axis=1) / r) ** 2); f = furrows(y, x * 2 + z * 2, 18, seed=J[1]); d -= .012 * f * w; dark = np.maximum(dark, .8 * f * w)
    dd, k = M.press(P); d += dd; dark = np.maximum(dark, k); q.p = P + N * d[:, None]; q.normals(); inn = H.inv(P)
    n1, n2, n3 = fbm(x * 1.7, y * 1.7, z * 1.7), fbm(x * 5 + 4, y * 5, z * 5), noise(x * 24, y * 24, z * 24); c = lerp(ROCK, ASH, ss(.38, .66, n1)[:, None]); c = lerp(c, BROWN, (.6 * ss(.45, .7, fbm(x * 1.4 + 7, y * 2.6, z * 1.4)))[:, None]); c = c * (.80 + .30 * hash1(who + 3) * bod + .15 * (1 - bod))[:, None]
    drip = ss(.55, .8, noise(np.arctan2(x, z) * 11, y * .6, 3)) * ss(3.2, 1.6, y); c = c * (1 - .24 * drip)[:, None] * (.80 + .36 * n2)[:, None] * (.93 + .14 * n3)[:, None]; lich = ss(.60, .72, noise(x * 9, y * 9, z * 9 + 4)) * ss(.5, .62, n2); c = lerp(c, LICH, (.45 * lich)[:, None])
    op = q.smooth_field(ao(g, P, N, (.05, .15, .4), whole=WHOLE), 4); q.c = np.clip(c, 0, 1) * (1 - .66 * np.clip(dark, 0, 1))[:, None] * lerp(V(.32, .34, .38), V(1, 1, 1), op[:, None])
    up = q.n[:, 1] + .7 * (n2 - .5) + .25 * (n3 - .5); ms = np.clip(ss(.30, .62, up) * (ss(1.2, 2.2, y) * (1 - .55 * head) + .45 + .3 * (y < .4)) + .55 * np.clip(dark, 0, 1) * ss(1.4, 2.2, y) * (1 - head) + .8 * np.exp(-(np.linalg.norm((inn - V(.115, -.01, .30)) / V(.085, .070, .09), axis=1)) ** 4) * head, 0, 1)      # and moss over the eye he does not use
    ms = ms * (1 - .75 * hands); q.p += q.n * (q.smooth_field(ms, 6) * (.004 + .014 * n1) * (1 - hands))[:, None]; q.c = lerp(q.c, lerp(MOSS, MOSS2, ss(.4, .7, noise(x * 4, y * 4, z * 4))[:, None]) * (.70 + .5 * n2)[:, None] * lerp(V(.45, .5, .45), V(1, 1, 1), op[:, None]), (.92 * ms)[:, None])
    q.a = q.smooth_field(ao(g, P, N, (.15, .4), (.5, .4), WHOLE), 5); q.m = np.clip(1.0 - .7 * ms, 0, 1); lip = (np.abs(inn[:, 1] - mouth(inn[:, 0])) < .05) * (inn[:, 2] > .02) * (np.abs(inn[:, 0]) < .21) * head * ss(.045, .012, np.abs(inn[:, 1] - mouth(inn[:, 0]))); q.c = lerp(q.c, hx('3a2d2a') * (.6 + .5 * n2[:, None]), (lip * .7)[:, None])
    deep = (head > .3) & (g.at(P) < .02) & (inn[:, 2] < .30) & (inn[:, 2] > .06) & (np.abs(inn[:, 1] + .335) < .07) & (np.abs(inn[:, 0]) < .16); q.c[deep] = hx('150d0e'); q.normals(); q.n = unit(q.smooth_field(q.n, 1))
h0 = H.p((0, -.08, .08)); vox = 2.0 if QUICK else 1.0
regs = [('head', h0 - V(.62, .74, .60), h0 + V(.62, .58, .80), .0070 * vox, 36000)]
for s, sd in SIDES: w = HANDS[s].p((0, .36, -.02)); regs.append(('hand' + s, w - V(.56, .90, .60), w + V(.56, .46, .64), .0080 * vox, 24000))
for s, sd in SIDES: w = mir((.58, .16, .10), sd); regs.append(('foot' + s, w - V(.44, .20, .50), w + V(.44, .12, .60), .0120 * vox, 5000))
regs.append(('body', (-1.9, -.05, -1.2), (1.9, 3.65, 1.3), .0140 * vox, 62000))
SK = join(skin(C, regs, finish)); weigh(SK, C, G); EY = [eyeball(H, G, sd, e, r * .99, (sd * .06, -.10, 1), 1.10, .26, ('8a8568', 'a08a4a', '0a0806')) for sd, e, r in EYES[:1]]; bits = nails_of(NAILS, G, hx('5a5243'), seed=2)
for b_ in bits: b_.m = np.full(len(b_.p), .9)      # horn gone grey as slate, no polish left on it
BONE, ROOT = hx('9c9478'), hx('4a4032')
for bone, x, z, way, l, r, chip in [('jaw', .140, .286, (.16, 1, .16), .150, .036, .5), ('jaw', -.150, .280, (-.22, 1, .16), .200, .040, .2), ('jaw', -.050, .312, (.1, 1, .1), .080, .030, .6), ('jaw', .056, .314, (-.1, 1, .1), .070, .028, .9), ('head', -.095, .300, (.05, -1, .08), .080, .030, .5)]:
    t = tooth(H.p((x, mouth(x) - (.055 if bone == 'jaw' else -.050), z - .046)), H.d(way), H.d((.1 * x, 0, -.08)), l * HS, r * HS, ROOT, BONE, chip=chip); t.w = G.one(bone, len(t.p)); bits.append(t)

# ---------------------------------------------------------------- what grows on him, and what lies there
GEAR, HAIR = [], []; R0 = np.random.RandomState(9); P, N = SK.p, SK.n; x, y, z = P.T; ax = np.abs(x); inn = H.inv(P); hd = np.exp(-(np.linalg.norm(P - HC, axis=1) / .58) ** 6)
FAR = type('Far', (), {'at': lambda s, p: np.full(len(p), 9.0), 'grad': lambda s, p: np.tile(V(0, 1, 0), (len(p), 1))})()
def seat(px, pz, top=3.8):      # the highest of him at a place
    q = V(px, top, pz)
    for _ in range(400):
        h = WHOLE.at(q[None])[0]
        if h < .012: break
        q[1] -= max(.008, h * .7)
    return q
def spruce(px, pz, h, bone, seed):
    b = seat(px, pz) - V(0, .02, 0); R = np.random.RandomState(seed); lean = V((R.rand() - .5) * .16, 1, (R.rand() - .5) * .16); lean /= np.linalg.norm(lean)
    t = tube([b - lean * .04, b + lean * h * .5, b + lean * h], np.array([.034, .022, .004]) * h, 6, 5, hx('4a3c30'), m=.35); t.w = G.one(bone, len(t.p)); GEAR.append(t); PP, WW, L_, W_ = [], [], [], []
    n = max(9, int(18 * h / .8))
    for i in range(n):
        u = (i + .6) / n; r = h * .33 * (1 - u) ** .8 + .03 * h; m = 9 if u < .6 else 6
        for j in range(m):
            a = (j + R.rand() * .6) / m * 6.28 + i; d = V(math.cos(a), -.42 + .5 * u, math.sin(a)); PP.append(b + lean * h * (.07 + .93 * u)); WW.append(d); L_.append(r * (.8 + .4 * R.rand())); W_.append(r * .85 + .02 * h)
    PP, WW = np.array(PP), np.array(WW); q = hang_hair(PP, np.tile(V(0, 1, 0), (len(PP), 1)) + WW * .2, WW, FAR, np.array(L_), np.array(W_), lerp(hx('24382a'), hx('46603a'), R.rand(len(PP))[:, None]), seed=seed, seg=3, lift=.15, fall=.22, curl=.05, off=0.0, stiff=.6); q.w = G.one(bone, len(q.p)); HAIR.append(q)
for i, (px, pz, h, b) in enumerate([(.62, -.10, .74, 'chest'), (.78, -.34, .60, 'chest'), (.30, -.42, .52, 'chest'), (.52, -.50, .66, 'chest'), (.16, -.20, .40, 'chest'), (1.10, -.02, .56, 'claL'), (1.24, .12, .38, 'claL'), (.94, .16, .44, 'claL'), (-.36, -.40, .58, 'chest'), (-.58, -.52, .44, 'chest'), (-.20, -.62, .50, 'chest'), (-.88, -.10, .62, 'claR'), (-1.10, .06, .46, 'claR'), (-.98, -.26, .36, 'claR'), (.02, -.74, .42, 'spine2'), (.36, -.76, .46, 'spine2')]): spruce(px, pz, h, b, 50 + i)
for i, (px, pz, r, b) in enumerate([(-.62, .04, .085, 'claR'), (-.78, .10, .050, 'claR'), (.12, .10, .070, 'chest'), (.86, .26, .060, 'claL'), (-.10, -.30, .080, 'chest'), (-.30, .02, .055, 'chest')]):
    s_ = seat(px, pz); q = ball(s_ + V(0, r * .4, 0), V(1.1, .8, 1.0) * r, ASH * (.75 + .3 * R0.rand()), 14, ry(R0.rand() * 180)); q.p += q.n * (.35 * r * (fbm(q.p[:, 0] * 9, q.p[:, 1] * 9, q.p[:, 2] * 9 + i) - .5))[:, None]; q.normals(); q.w = G.one(b, len(q.p)); GEAR.append(q)
c0 = seat(-.80, .26); yy = 0.0      # the cairn
for i, r in enumerate([.062, .054, .046, .036, .026]): q = ball(c0 + V((R0.rand() - .5) * .02, yy + r * .45, (R0.rand() - .5) * .02), V(1.15, .56, 1.0) * r, lerp(ASH, LICH, .3 * R0.rand()) * (.8 + .3 * R0.rand()), 12, ry(R0.rand() * 180) @ rz((R0.rand() - .5) * 14)); yy += r * .98; q.w = G.one('claR', len(q.p)); GEAR.append(q)
def fur(dens, gap, way, long, wide, col, seed, tip=.35, **o):
    p, n, i = sow(SK, np.where(dens < .22, 0, np.clip(dens, 0, 1)), gap, seed)
    if not len(p): return
    f = lambda v: v(p, n) if callable(v) else v; h = hang_hair(p, n, unit(f(way)), WHOLE, f(long), f(wide), f(col), seed=seed, **o); hair_goes(h, SK, C, G, tip); HAIR.append(h); return h
GREY = hx('6d7053'); hue = lambda p, n: lerp(lerp(MOSS, MOSS2, ss(.35, .65, fbm(p[:, 0] * 3, p[:, 1] * 3, p[:, 2] * 3)[:, None])), GREY, .8 * ss(.45, .65, fbm(p[:, 0] * 4 + 3, p[:, 1] * 2, p[:, 2] * 4))[:, None]) * (.7 + .4 * hash1((p[:, 0] * 911 + p[:, 2] * 517).astype(int)))[:, None]
out = lambda k, d, f: (lambda p, n: np.stack([np.sign(p[:, 0]) * k, p[:, 1] * 0 - d, p[:, 0] * 0 + f], 1)); lo = lambda a, b: (lambda p, n: a + b * hash1((p[:, 0] * 911 + p[:, 1] * 517).astype(int)))
fur(ss(.62, .82, N[:, 1]) * ss(2.2, 2.5, y) * (1 - hd), .040, (0, 1, 0), lo(.040, .035), .030, hue, 21, 0, fall=.2, off=.0, lift=1.0, curl=.5, seg=2, stiff=1)      # grass on his heights
fur(ss(1.55, 1.75, y) * ss(2.4, 2.2, y) * ss(.80, 1.0, ax) * ss(.2, -.4, N[:, 1]), .10, out(.1, 1, 0), lo(.22, .30), .055, hue, 22, .2, fall=1.4, off=.014, lift=.15, curl=.10, seg=5, clump=.16)      # moss from under his arms
fur(ss(1.20, 1.35, y) * ss(1.85, 1.65, y) * ss(1.30, 1.42, ax), .075, out(.05, 1, -.1), lo(.20, .24), .050, hue, 23, .2, fall=1.4, off=.012, lift=.15, curl=.10, seg=5, clump=.14); fur(ss(1.25, 1.40, y) * ss(1.8, 1.6, y) * ss(.70, .55, ax) * ss(-.1, -.5, N[:, 1]), .08, (0, -1, .02), lo(.26, .30), .060, hue, 24, .2, fall=1.4, off=.012, lift=.15, seg=5, clump=.16)
ax_ = np.abs(inn[:, 0]); chin = ss(-.42, -.47, inn[:, 1]) * ss(.02, .12, inn[:, 2]) + np.exp(-((ax_ - .225) / .06) ** 2) * ss(-.08, -.20, inn[:, 1]) * ss(-.10, .02, inn[:, 2]) * ss(.26, .16, inn[:, 2]); pale = lambda p, n: lerp(hue(p, n), hx('8a8a6c'), .55)
fur(np.clip(chin, 0, 1) * hd, .028, out(.10, 1, .05), lo(.30, .55), .044, pale, 25, .08, fall=1.5, off=.014, lift=.10, curl=.26, seg=8, clump=.045); brow = np.exp(-((inn[:, 1] - .095) / .035) ** 2) * ss(.27, .22, ax_) * (inn[:, 2] > .20); fur(brow, .026, out(.4, 1, .5), lo(.035, .06), .028, pale, 26, 0, fall=.9, off=.008, lift=.5, curl=.2, seg=4, clump=.05)
fur(hd * ss(.10, .18, inn[:, 1]) * ss(.0, -.12, inn[:, 2]) + hd * ss(.19, .23, ax_) * ss(.08, -.02, inn[:, 2]) * ss(-.2, -.05, inn[:, 1]), .042, out(.6, .7, -.3), lo(.18, .24), .046, hue, 27, .15, fall=1.3, off=.014, lift=.15, curl=.26, seg=6, clump=.05)
for i in range(18):      # roots for a beard, among the moss
    u = R0.rand() * 2 - 1; at = H.p((.17 * u, -.50 + .05 * u * u, .27 - .14 * abs(u))); l = .35 + .75 * R0.rand() * (1 - .4 * abs(u)); w = .010 + .014 * R0.rand(); wob = (R0.rand(3) - .5) * .20; q = tube([at + V(0, .03, -.03), at + V(wob[0] * .4, -l * .35, .02), at + V(wob[1], -l * .7, .03 + wob[2] * .5), at + V(wob[1] * .6 + wob[0] * .5, -l, .02)], [w * 1.3, w, w * .7, w * .2], 6, 12, lerp(hx('3d3026'), hx('6b5a44'), R0.rand()), m=.35); q.w = G.one('jaw', len(q.p)); GEAR.append(q)

G.at = [p * BIG for p in G.at]; meshes = {'skin': join([SK] + bits), 'eyes': join(EY), 'hair': join(HAIR), 'gear': join(GEAR)}
for q in meshes.values(): q.p = q.p * BIG
save(ARG[0], G, meshes)

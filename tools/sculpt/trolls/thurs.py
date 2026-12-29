"""The rime-thurs: ten metres of him, made here at a third of it (BIG). A back like a snowed hill, a coat like a musk ox's to the elbows, a beard that is ice; long legs one can run between; very old, and in no hurry.
blender -b --factory-startup -P thurs.py -- <out.glb> [quick]"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from parts import *
ARG = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else ['thurs.glb']; QUICK = 'quick' in ARG; BIG = 3.0
C, G, M = Clay(), Rig(), Marks()
SPINE = [V(0, 1.70, -.12), V(0, 2.00, -.14), V(0, 2.30, -.12), V(0, 2.60, -.02), V(0, 2.78, .36), V(.02, 2.74, .66)]
for n, p, q, s in zip(['hips', 'spine1', 'spine2', 'chest', 'neck', 'head'], [None, 'hips', 'spine1', 'spine2', 'chest', 'neck'], SPINE, [.12, .12, .12, .12, .09, .05]): G.add(n, p, q, s)
SH, EL, WR = V(.66, 2.72, .06), V(.96, 1.98, -.08), V(1.00, 1.18, .16); HP, KN, AN = V(.32, 1.62, -.08), V(.43, .93, .08), V(.44, .21, -.10)
for s, sd in SIDES:
    G.add('cla' + s, 'chest', mir((.18, 2.74, .08), sd), .10).add('arm' + s, 'cla' + s, mir(SH, sd), .10).add('fore' + s, 'arm' + s, mir(EL, sd), .06).add('hand' + s, 'fore' + s, mir(WR, sd), .045)
    G.add('thi' + s, 'hips', mir(HP, sd), .09).add('shi' + s, 'thi' + s, mir(KN, sd), .055).add('foot' + s, 'shi' + s, mir(AN, sd), .04)

# ---------------------------------------------------------------- the trunk: a cage like an upturned boat, slack hide under it, the hump over all
C.ell('hips', (0, 1.70, -.12), (.40, .26, .32)); C.ell('hips', (.18, 1.62, -.30), (.22, .22, .20), .08); C.ell('hips', (-.18, 1.62, -.30), (.22, .22, .20), .08)
C.ell('spine1', (.02, 1.96, -.06), (.42, .34, .36), .16); C.ell('spine1', (.02, 1.84, .16), (.38, .26, .24), .10); C.ell('spine2', (0, 2.24, -.06), (.54, .40, .46), .18); C.ell('chest', (0, 2.52, -.04), (.62, .42, .50), .20)
C.ell('chest', (.12, 2.86, -.34), (.60, .46, .50), .18); C.ell('chest', (-.30, 2.80, -.34), (.46, .40, .42), .12); C.ell('spine2', (.04, 2.42, -.44), (.52, .56, .32), .16); C.ell('chest', (.02, 3.08, -.22), (.34, .26, .34), .14)
C.ell('chest', (.26, 2.40, .32), (.27, .20, .16), .09, rx(20)); C.ell('chest', (-.27, 2.37, .32), (.27, .21, .16), .09, rx(22))
for i in range(4):
    for sd in (1, -1): C.chain('spine2', [(sd * .53, 2.44 - .12 * i, -.05), (sd * .46, 2.30 - .12 * i, .22), (sd * .24, 2.20 - .11 * i, .37)], [.032, .036, .026], .035, seg=2)      # ribs, for he has not eaten this winter
C.chain('neck', [(0, 2.66, .06), (.01, 2.76, .34), (.02, 2.74, .54)], [.34, .27, .22], .14)
for s, sd in SIDES:
    a, f, t, c = 'arm' + s, 'fore' + s, 'thi' + s, 'shi' + s; q = lambda x, y, z: mir((x, y, z), sd); k = 1.05 if sd < 0 else 1.0
    C.chain('cla' + s, [q(.14, 2.76, .14), q(.42, 2.86, .06), q(.64, 2.80, .04)], [.20, .24, .25], .14); C.ell(a, q(.74, 2.64, .06), (.25 * k, .30, .27), .11); C.ell(a, q(.78, 2.52, .20), (.15, .22, .13), .08)
    C.chain(a, [mir(SH, sd), q(.86, 2.34, -.02), mir(EL, sd)], [.22 * k, .195 * k, .150], .10); C.ell(a, q(.88, 2.36, .09), (.12, .24, .12), .06); C.ell(a, q(.92, 2.26, -.14), (.12, .26, .12), .06)
    C.ell(f, mir(EL, sd) + V(0, .02, -.06), (.125, .13, .115), .05); C.chain(f, [mir(EL, sd), q(1.00, 1.70, -.01), q(1.00, 1.42, .08), mir(WR, sd)], [.150, .195 * k, .160 * k, .115], .08); C.ell(f, q(1.08, 1.68, .0), (.11, .24, .12), .06); C.ell(f, q(.92, 1.64, .07), (.11, .22, .11), .06)
    C.ell(t, q(.27, 1.50, -.04), (.23, .28, .27), .10); C.chain(t, [mir(HP, sd), q(.38, 1.28, .04), mir(KN, sd)], [.23, .205, .155], .10); C.ell(t, q(.34, 1.26, .13), (.14, .26, .12), .06)
    C.ell(c, mir(KN, sd) + V(0, 0, .06), (.135, .13, .10), .05); C.chain(c, [mir(KN, sd), q(.44, .58, .0), mir(AN, sd)], [.150, .155, .118], .07); C.ell(c, q(.45, .62, -.10), (.11, .20, .11), .05)
NAILS, HANDS = [], {}
for s, sd in SIDES:
    H, n = hand(C, G, sd, mir(WR, sd), mir((.06, -1, .22), sd), mir((.92, .12, .10), sd), {'palm': (.28, .27, .125), 'thumbx': -1 if sd > 0 else 1, 'curl': 18, 'nail': 2.0, 'fingers': [([.17, .13, .10], .056, -.95 * sd, -11 * sd), ([.19, .15, .11], .059, -.32 * sd, -2 * sd), ([.18, .14, .10], .056, .32 * sd, 4 * sd), ([.14, .11, .08], .049, .95 * sd, 14 * sd)], 'thumb': {'l': [.15, .12], 'r': .060}}, M)
    HANDS[s] = H; NAILS += n
    if s == 'R': grip = H.p((0, .22, -.10)); G.add('prop', 'handR', grip, .05)
    B, n = foot(C, G, sd, mir(AN, sd), 16, {'long': .52, 'wide': .31, 'toes': [(.14, .070, -.72 * sd), (.12, .058, -.14 * sd), (.11, .053, .38 * sd), (.09, .046, .84 * sd)]}, M); NAILS += n

# ---------------------------------------------------------------- the head: a crag with ice on it
H = At(C, rx(12) @ ry(-5) @ rz(-4), G['head'], 1.0); HC = H.p((0, 0, .1))
H.ell('head', (0, .10, .00), (.22, .20, .26), .10); H.ell('head', (-.03, .20, -.08), (.15, .12, .19), .08); H.ell('head', (0, .00, .12), (.21, .18, .17), .08)
H.chain('head', [(-.250, .030, .13), (-.190, .120, .255), (-.085, .098, .345), (0, .060, .345), (.085, .078, .350), (.195, .098, .265), (.262, .020, .14)], [.045, .066, .068, .046, .068, .066, .046], .032, seg=2)      # the ledge
H.ell('head', (.170, -.080, .185), (.082, .120, .095), .05, rz(-10)); H.ell('head', (-.172, -.085, .185), (.082, .120, .095), .05, rz(10))
H.chain('head', [(-.004, .080, .305), (-.014, .020, .385), (.010, -.060, .452), (.034, -.160, .482), (.018, -.262, .492), (.010, -.330, .474)], [.038, .048, .056, .058, .070, .064], .030, seg=3)      # a nose once broken, longer than his chin
H.ell('head', (.074, -.262, .440), (.038, .040, .048), .018); H.ell('head', (-.050, -.268, .442), (.040, .042, .050), .018); H.ell('head', (-.020, .008, .425), (.030, .028, .028), .014)
H.ell(None, (.052, -.318, .432), (.018, .030, .028), .008, mode='cut'); H.ell(None, (-.030, -.322, .434), (.020, .030, .028), .008, mode='cut'); H.ell('head', (0, -.18, .19), (.18, .12, .14), .05)
MW = .175; mouth = lambda x: -.270 - .120 * np.abs(x / .17) ** 1.8 + .010 * np.sin(x * 15 + 2)
H.chain('head', [(x, mouth(x) + .028, .318 - 2.7 * x * x) for x in np.linspace(-.165, .165, 9)], [.024, .030, .034, .035, .035, .034, .034, .030, .024], .020)
H.chain('jaw', [(-.215, -.12, .00), (-.205, -.32, .07), (-.125, -.440, .20), (0, -.480, .270), (.125, -.445, .20), (.205, -.32, .07), (.215, -.12, .00)], [.065, .085, .085, .085, .088, .088, .065], .06, seg=2)
H.ell('jaw', (0, -.38, .17), (.16, .10, .16), .06); H.chain('jaw', [(x, mouth(x) - .036, .345 - 2.8 * x * x) for x in np.linspace(-.165, .165, 9)], [.022, .030, .036, .040, .036, .041, .037, .032, .022], .020)
H.ell('neck', (0, -.36, -.06), (.18, .15, .20), .08); G.add('jaw', 'head', H.p((0, -.06, -.01)), .032)
def slit(X, Y, Z): return np.maximum(np.maximum(np.abs(Y - mouth(X)) - .006, np.abs(X) - MW + .5 * np.maximum(0, .20 - Z)), .08 - Z)
H.put(None, slit, (-.20, -.46, .08), (.20, -.22, .44), .008, 'cut'); H.ell(None, (0, -.300, .180), (.120, .050, .120), .012, mode='cut')
EYES = [(1, (.094, -.006, .294), .0350), (-1, (-.092, .002, .292), .0365)]
for sd, e, r in EYES: eye(H, G, sd, e, r, (9, -24) if sd > 0 else (12, -22), tilt=-14, k=.009, sock=1.85)
ear(H, G, 1, (.215, .030, -.03), (.80, -.50, -.45), (.50, -.10, .80), .40, .17, torn=.7); ear(H, G, -1, (-.215, .020, -.03), (-.88, -.30, -.50), (-.45, -.15, .80), .36, .18, torn=.25)
for sd in (1, -1):
    x = lambda a, b, c: (a * sd, b, c)
    M.line(H.p([x(.062, -.050, .40), x(.125, -.130, .33), x(.180, -.260, .24), x(.200, -.390, .18)]), .013, .022, .8); M.line(H.p([x(.150, .000, .29), x(.200, -.080, .24), x(.235, -.190, .14), x(.245, -.290, .08)]), .011, .016, .6)
    for i in range(4): M.line(H.p([x(.050 + .018 * i, -.010 - .020 * i, .35), x(.100, -.034 - .024 * i, .325), x(.158 + .01 * i, -.026 - .026 * i, .27)]), .007, .010, .7)
    for i in range(4): M.line(H.p([x(.155, .040 - .028 * i, .285), x(.200, .026 - .045 * i, .23), x(.240, .016 - .070 * i, .15)]), .006, .008, .6)
    for i in range(4): M.line(H.p([x(.042 + .036 * i, .160, .40), x(.046 + .037 * i, .112, .42), x(.056 + .037 * i, .058, .40)]), .006, .008, .5)
for i in range(2): M.line(H.p([(-.17 + .02 * i, .182 + .030 * i, .245 - .030 * i), (-.05, .158 + .032 * i, .300 - .032 * i), (.05, .170 + .034 * i, .300 - .034 * i), (.18 - .02 * i, .180 + .030 * i, .240 - .032 * i)]), .008, .010, .7)
for i in range(6): M.line(H.p([(-.050, .054 - .040 * i, .37 + .022 * i), (.004, .040 - .042 * i, .43 + .018 * i), (.062, .054 - .040 * i, .38 + .020 * i)]), .007, .009, .7)

# ---------------------------------------------------------------- pressed in and painted: rock under frost
SLATE, ASH, BLUE, RAW, DEEP, SNOW = hx('6c7276'), hx('8c8f8c'), hx('5a6f80'), hx('7c5a66'), hx('272c33'), hx('e6edf0'); NOSE = H.p((.012, -.30, .48))
M.settle(C); WHOLE = C.field((-1.7, -.1, -1.2), (1.7, 3.7, 1.4), .02)
def finish(name, q, g):
    P, N = q.p, q.n; x, y, z = P.T; sd = np.sign(x); ax = np.abs(x); head = np.exp(-(np.linalg.norm(P - HC, axis=1) / .40) ** 6); back = ss(.05, -.30, z + .10 * noise(x * 4, y * 4)) * ss(1.6, 2.3, y) * (1 - head); outer = ss(.70, .95, ax) * ss(-.2, .5, N[:, 0] * sd - N[:, 2] * .7); d = np.zeros(len(P)); dark = np.zeros(len(P))
    plate = np.clip(back + .8 * outer * ss(.9, 1.5, y) + .6 * ss(2.7, 3.0, y) * (1 - head) + .45 * ss(1.2, .8, y) * ss(.3, .9, y), 0, 1); ck, who = cracks(P, .24, .20, .45); ck2, w2 = cracks(P, .085, .22, .4, 5); d += plate * (.024 * (hash1(who) - .35) - .030 * ck) - .008 * ck2 * plate; dark = np.maximum(dark, plate * np.maximum(ck, .6 * ck2))
    wa = warts(P, .070, .010, .020, .20, 8) * (1 - plate); d += .011 * wa; hands = sum(np.exp(-(np.linalg.norm(P - HANDS[q_].p((0, .18, 0)), axis=1) / .32) ** 8) for q_ in 'LR'); bod = np.clip(1 - head - hands - ss(.24, .14, y), 0, 1)
    for J, r in ((EL, .18), (KN, .17), (WR, .15), (AN, .15)):
        w = np.exp(-(np.linalg.norm(P * np.stack([sd, sd * 0 + 1, sd * 0 + 1], 1) - J, axis=1) / r) ** 2); f = furrows(y, x * 2 + z * 2, 26, seed=J[1]); d -= .014 * f * w; dark = np.maximum(dark, .8 * f * w)
    f = furrows(np.arctan2(x, z + .1) * .35, y * .9, 16, seed=4) * bod; d -= .010 * f; dark = np.maximum(dark, .4 * f); d += (.020 * (fbm(x * 5, y * 5, z * 5) - .5) + .008 * (noise(x * 13, y * 13, z * 13) - .5)) * bod + .004 * (fbm(x * 18, y * 18, z * 18) - .5) * (1 - bod)
    dd, k = M.press(P); d += dd; dark = np.maximum(dark, k); q.p = P + N * d[:, None]; q.normals(); inn = H.inv(P)
    n1, n2, n3 = fbm(x * 2.1, y * 2.1, z * 2.1), fbm(x * 6 + 4, y * 6, z * 6), noise(x * 26, y * 26, z * 26); c = lerp(SLATE, ASH, ss(.38, .66, n1)[:, None]); c = lerp(c, BLUE, (.65 * ss(.45, .7, fbm(x * 1.6 + 7, y * 1.1, z * 1.6)))[:, None]); drip = ss(.55, .8, noise(np.arctan2(x, z) * 10, y * .7, 3)) * ss(3.0, 1.4, y); c = c * (1 - .20 * drip)[:, None] * (.84 + .32 * n2)[:, None] * (.95 + .10 * n3)[:, None]
    red = np.exp(-(np.linalg.norm(P - NOSE, axis=1) / .12) ** 2) * .75 + head * ss(.20, .30, np.abs(inn[:, 0])) * .4 + .35 * hands + .3 * ss(.22, .1, y); c = lerp(c, RAW * (.8 + .4 * n2[:, None]), np.clip(red, 0, .8)[:, None])
    op = q.smooth_field(ao(g, P, N, whole=WHOLE), 5); q.c = np.clip(c, 0, 1) * (1 - .62 * np.clip(dark, 0, 1))[:, None] * lerp(V(.36, .38, .46), V(1, 1, 1), op[:, None])
    up = q.n[:, 1] + .55 * (n2 - .5) + .2 * (n3 - .5); sn = np.clip(ss(.42, .60, up) * (ss(2.35, 2.75, y) * (1 - head) + head * ss(.10, .16, inn[:, 1]) + .8 * outer * ss(1.4, 1.9, y) + ss(.30, .20, y) * .9) + .5 * np.clip(dark, 0, 1) * plate * ss(2.0, 2.6, y), 0, 1); q.p += q.n * (sn * (.010 + .026 * n1))[:, None]; q.c = lerp(q.c, SNOW * (.86 + .16 * n2)[:, None] * lerp(V(.70, .78, .92), V(1, 1, 1), op[:, None]), sn[:, None])      # it has lain on him so long that it is his
    q.a = q.smooth_field(ao(g, P, N, (.08, .2), (.5, .4), WHOLE), 6); q.m = np.clip(.78 + .22 * plate, 0, 1) * (1 - .85 * sn); wet = (np.abs(inn[:, 1] - mouth(inn[:, 0])) < .05) * (inn[:, 2] > .02) * (np.abs(inn[:, 0]) < .18) * head; lip = wet * ss(.040, .010, np.abs(inn[:, 1] - mouth(inn[:, 0]))); q.c = lerp(q.c, hx('43303a') * (.55 + .6 * n2[:, None]), (lip * .7)[:, None])
    deep = (wet > 0) & (g.at(P) < .02) & (inn[:, 2] < .29) & (inn[:, 2] > .06) & (np.abs(inn[:, 1] + .30) < .07) & (np.abs(inn[:, 0]) < .13); q.c[deep] = hx('1c1016'); q.m = np.where(lip > .5, 3.0, q.m); q.normals(); q.n = unit(q.smooth_field(q.n, 1))
h0 = H.p((0, -.05, .08)); vox = 2.0 if QUICK else 1.0
regs = [('head', h0 - V(.52, .62, .44), h0 + V(.52, .44, .62), .0050 * vox, 42000)]
for s, sd in SIDES: w = HANDS[s].p((0, .30, -.02)); regs.append(('hand' + s, w - V(.32, .42, .36), w + V(.32, .28, .38), .0062 * vox, 9000))
for s, sd in SIDES: w = mir((.48, .14, .08), sd); regs.append(('foot' + s, w - V(.34, .18, .40), w + V(.34, .12, .52), .0080 * vox, 5500))
regs.append(('body', (-1.4, -.05, -1.1), (1.4, 3.55, 1.1), .0120 * vox, 30000))
SK = join(skin(C, regs, finish)); weigh(SK, C, G)
EY = []; bits = nails_of(NAILS, G, hx('2e3238'), seed=2)
for sd, e, r in EYES: EY.append(eyeball(H, G, sd, e, r * .99, (sd * .10, -.16, 1), 1.10, .22, ('626a6d', '8f9da0', '05070a')))
BONE, ROOT = hx('b9b096'), hx('5a4a3a')
for bone, x, z, way, l, r, chip in [('jaw', .120, .300, (.20, 1, .20), .125, .024, .5), ('jaw', -.118, .300, (-.22, 1, .20), .170, .026, 0), ('jaw', -.060, .320, (.1, 1, .1), .050, .017, .4), ('jaw', .050, .322, (-.1, 1, .1), .044, .016, .8)]: t = tooth(H.p((x, mouth(x) - .062, z - .052)), H.d(way), H.d((.1 * x, 0, -.08)), l, r, ROOT, BONE, chip=chip); t.w = G.one(bone, len(t.p)); bits.append(t)

# ---------------------------------------------------------------- ice: it hangs where his breath and the thaw have run
GEAR = []; R0 = np.random.RandomState(6); ICE, ICE2 = hx('9fc0d2'), hx('e4f0f4')
def icicle(at, l, r, on, way=(0, -1, 0)):
    way = unit(V(*way) + .05 * (R0.rand(3) - .5)); n = 5; P_ = np.array([np.asarray(at) - way * r * .8] + [np.asarray(at) + way * l * u + V(.35, 0, .35) * r * math.sin(u * 9) for u in (.2, .45, .75, 1)]); q = tube(P_, r * np.array([1.05, 1.0, .72, .42, .06]), 7, 8, lambda t, a: lerp(ICE, ICE2, (.35 + .65 * t)[..., None] if np.ndim(t) else .35 + .65 * t), m=3); q.w = G.one(on, len(q.p)); GEAR.append(q)
def under(P0, n, seed, on, l0, l1, r0): 
    for i in range(n): u = i / max(1, n - 1); p = spline(np.array(P0), u); icicle(p + (R0.rand(3) - .5) * r0, l0 + (l1 - l0) * R0.rand() ** 1.5, r0 * (.5 + .7 * R0.rand()), on)
under(H.p([(-.17, -.42, .20), (-.10, -.47, .28), (0, -.50, .32), (.10, -.47, .28), (.17, -.42, .20)]), 13, 1, 'jaw', .22, .62, .030); under(H.p([(-.12, -.49, .16), (0, -.53, .22), (.12, -.49, .16)]), 8, 2, 'jaw', .30, .75, .034)
icicle(H.p((.010, -.385, .485)), .10, .014, 'head')
for s, sd in SIDES: under([mir((.86, 1.92, -.16), sd), mir((1.0, 1.88, -.14), sd), mir((1.10, 1.96, -.06), sd)], 5, 5, 'fore' + s, .10, .26, .024)

# ---------------------------------------------------------------- the coat
OLD, GREY, WHITE = hx('4a4c4e'), hx('74797a'), hx('b9c0c0'); P, N = SK.p, SK.n; x, y, z = P.T; ax = np.abs(x); inn = H.inv(P); hd = np.exp(-(np.linalg.norm(P - HC, axis=1) / .46) ** 6); HAIR = []
def fur(dens, gap, way, long, wide, col, seed, tip=.35, **o):
    p, n, i = sow(SK, np.where(dens < .22, 0, np.clip(dens, 0, 1)), gap, seed)
    if not len(p): return
    f = lambda v: v(p, n) if callable(v) else v; h = hang_hair(p, n, unit(f(way)), WHOLE, f(long), f(wide), f(col), seed=seed, **o); hair_goes(h, SK, C, G, tip); HAIR.append(h); return h
def hue(p, n): a = fbm(p[:, 0] * 3, p[:, 1] * 3, p[:, 2] * 3)[:, None]; return lerp(lerp(OLD, GREY, ss(.35, .65, a)), WHITE, .85 * ss(.52, .72, fbm(p[:, 0] * 4 + 3, p[:, 1] * 2, p[:, 2] * 4))[:, None])
out = lambda k, d, f: (lambda p, n: np.stack([np.sign(p[:, 0]) * k, p[:, 1] * 0 - d, p[:, 0] * 0 + f], 1)); lo = lambda a, b: (lambda p, n: a + b * hash1((p[:, 0] * 911 + p[:, 1] * 517).astype(int)))
sno = ss(.55, .85, N[:, 1]) * ss(2.6, 2.9, y)      # where the snow lies there is no hair to be seen
T1 = fur(ss(2.30, 2.60, y) * ss(.30, .52, ax) * (1 - hd) * (1 - sno), .085, out(.55, .8, -.05), lo(.62, .34), .13, hue, 11, .3, fall=1.1, off=.022, lift=.30, curl=.16, seg=9, clump=.24)      # from the shoulders down over the arms
T2 = fur(ss(1.75, 2.1, y) * ss(-.05, -.25, z) * (1 - hd) * (1 - sno) * .9, .105, out(.15, 1, -.10), lo(.55, .30), .14, hue, 12, .3, fall=1.1, off=.020, lift=.25, curl=.16, seg=8, clump=.28)      # the back
T3 = fur(ss(.80, .92, ax) * ss(1.30, 1.45, y) * ss(2.45, 2.2, y) * ss(-.7, .2, N[:, 0] * np.sign(x) - N[:, 2] * .6), .062, out(.10, 1, -.25), lo(.42, .30), .11, hue, 13, .25, fall=1.1, off=.018, lift=.28, curl=.14, seg=8, clump=.19)      # arms like a musk ox's flanks
fur(ss(1.45, 1.62, y) * ss(1.95, 1.75, y) * ss(.60, .5, ax), .075, out(.05, 1, .02), lo(.42, .22), .12, hue, 14, .3, fall=1.2, off=.020, lift=.25, seg=7, clump=.20)      # and from his hips, for decency
fur(ss(.34, .46, y) * ss(1.02, .82, y) * ss(.75, .65, ax), .060, out(.08, 1, -.05), lo(.30, .18), .10, hue, 15, .2, fall=1.2, off=.014, lift=.30, seg=7, clump=.15)      # shanks: over his feet
face = (ax_ := np.abs(inn[:, 0])) < .235; face = face * (inn[:, 2] > .06 - .10 * (inn[:, 1] > .10)) * (inn[:, 1] < .230)
T4 = fur(hd * (1 - face) * (inn[:, 1] > -.16), .048, out(.75, .5, -.20), lo(.50, .36), .090, hue, 16, .2, fall=1.2, off=.016, lift=.35, curl=.16, seg=9, clump=.13)
beard = np.exp(-((ax_ - .215) / .06) ** 2) * ss(-.04, -.16, inn[:, 1]) * ss(-.14, .02, inn[:, 2]) * ss(.28, .18, inn[:, 2]) + ss(-.40, -.46, inn[:, 1]) * ss(.0, .10, inn[:, 2]) + .7 * ss(.060, .030, np.abs(inn[:, 1] - mouth(inn[:, 0]) - .035)) * (inn[:, 2] > .15) * ss(.085, .115, ax_); nose = np.exp(-(np.linalg.norm((inn - V(.01, -.22, .47)) / V(.12, .20, .13), axis=1)) ** 6)
pale = lambda p, n: lerp(hue(p, n), WHITE * 1.08, .7); T5 = fur(np.clip(beard, 0, 1) * hd * (1 - nose), .030, out(.22, 1, .10), lo(.60, .50), .070, pale, 17, .10, fall=1.5, off=.014, lift=.22, curl=.12, seg=9, clump=.085)
brow = np.exp(-((inn[:, 1] - .110) / .032) ** 2) * ss(.24, .20, ax_) * ss(.030, .050, ax_) * (inn[:, 2] > .22); fur(brow, .019, out(1.0, .15, .75), lo(.09, .05), .030, pale, 18, 0, fall=.5, off=.006, lift=.7, curl=.2)
fur(ss(2.15, 2.3, y) * ss(2.62, 2.5, y) * ss(.42, .30, ax) * ss(.22, .34, z) * (1 - hd) * (inn[:, 2] < .10), .050, (0, -1, .1), lo(.40, .20), .08, hue, 19, .3, fall=1.2, off=.014, lift=.2)

under_ = lambda p, n: hue(p, n) * .72
fur(ss(2.30, 2.60, y) * ss(.30, .52, ax) * (1 - hd) * (1 - sno), .105, out(.45, .9, -.05), lo(.40, .16), .15, under_, 41, .3, fall=1.2, off=.012, lift=.22, curl=.10, seg=5)
fur(ss(1.62, 1.95, y) * ss(-.02, -.20, z) * (1 - hd) * (1 - sno), .115, out(.12, 1, -.10), lo(.42, .16), .16, under_, 42, .3, fall=1.2, off=.011, lift=.20, curl=.10, seg=5)
fur(ss(.80, .92, ax) * ss(1.30, 1.45, y) * ss(2.45, 2.2, y) * ss(-.7, .2, N[:, 0] * np.sign(x) - N[:, 2] * .6), .082, out(.10, 1, -.25), lo(.28, .12), .12, under_, 43, .25, fall=1.2, off=.010, lift=.22, seg=4)
# what has caught in it and what has frozen there: beads of ice down a tuft and on its end, twigs across it
def caught(h, ice, sticks, big=1.0):
    n = h.line.shape[1]; T = [t for t in R0.permutation(h.tufts) if h.line[t, -1, 1] < h.line[t, 0, 1] - .15]
    for j, t in enumerate(T[:ice + sticks]):
        L = h.line[t]; k = int(n * (.45 + .45 * R0.rand())); w = h.w[t * n * 3 + k * 3 + 1]; at = L[k]; way = unit(L[k] - L[k - 1])
        if j < ice:
            b = big * (.0060 + .0055 * R0.rand()); q = None      # a string of small beads, grown together
            for z in range(2 + int(3 * R0.rand())): e = at + way * b * (1.7 * z) + (R0.rand(3) - .5) * b * .5; a = ball(e, V(.9, 1.35, .9) * b * (1 - .13 * z) * (.8 + .4 * R0.rand()), lerp(ICE * .72, ICE2 * .86, R0.rand()), 7, R=frame(way, unit(R0.rand(3) - V(.5, .5, -.3)))); a.m[:] = 3; q = a if q is None else join([q, a])
        else:
            u = unit(np.cross(way, unit(R0.rand(3) - .5)) * .7 + way * .7); l = big * (.05 + .07 * R0.rand()); bend = (R0.rand(3) - .5) * l * .7; e = at + u * l; q = tube(np.array([at - u * l, at + bend * .5, e]), .0052 * big * np.array([1, .8, .35]), 5, 6, hx('3b2f27'), m=1); q = join([q, tube(np.array([at + bend * .4, at + u * l * .5 + bend + V(0, -.3, 0) * l]), .0036 * big * np.array([1, .3]), 4, 2, hx('3b2f27'), m=1)])
        q.w = np.repeat(w[None], len(q.p), 0); GEAR.append(q)
caught(T1, 26, 6, 1.5); caught(T2, 16, 6, 1.5); caught(T3, 24, 3, 1.3); caught(T4, 14, 3, 1.1); caught(T5, 34, 1, 1.1)

# ---------------------------------------------------------------- his staff: a whole pine, stripped by the walking, its top still green
K = Clay(); HR = HANDS['R']; ax0 = unit(V(.10, .06, 1)); up0 = unit(np.cross(np.cross(ax0, V(0, 1, 0)), ax0)); B_ = At(K, frame(ax0, up0), grip); R1 = np.random.RandomState(12)
B_.chain('prop', [(0, -1.45, .02), (.015, -.8, 0), (0, 0, 0), (-.02, .7, .02), (.015, 1.4, 0), (0, 2.1, .01), (.01, 2.55, 0)], [.088, .078, .068, .060, .048, .032, .014], .02, seg=3)
stubs = []
for i in range(26):
    y0 = .45 + 2.0 * i / 26 + .05 * R1.rand(); a = i * 2.4; l = (.10 + .10 * R1.rand()) if i < 9 else .55 * (1.15 - (y0 - .45) / 2.2) * (.7 + .5 * R1.rand()); d = V(math.cos(a), .15 - .45 * (i >= 9), math.sin(a)); p0 = V(0, y0, 0); p1 = p0 + d * l * .55; p2 = p0 + d * l + V(0, .05 * l, 0); B_.chain('prop', [p0, p1, p2], [.017, .012, .006], .012, seg=2)
    if i >= 9: stubs.append((p0, p1, p2, l))
for i in range(6): a = i * 1.05; d = V(math.cos(a), -.35, math.sin(a)); B_.limb('prop', V(0, -1.40, 0), V(0, -1.40, 0) + d * (.12 + .06 * R1.rand()), .040, .014, .03)
box = B_.p([(a, b, c) for a in (-.62, .62) for b in (-1.62, 2.62) for c in (-.62, .62)]); kg = K.field(box.min(0), box.max(0), .0125 * min(vox, 1.3)); kn = kg.mesh(); kn.normals(); q = B_.inv(kn.p); an = np.arctan2(q[:, 0], q[:, 2]); bark = furrows(an * .9 + .25 * noise(q[:, 1] * 6, an, 1), q[:, 1] * 2.2, 5.5, seed=3); kn.p = kn.p - kn.n * (.010 * bark)[:, None]; kn.normals(); worn = np.exp(-(q[:, 1] / .22) ** 2)
kn.c = lerp(hx('4c4038'), hx('8a7a66'), np.clip(worn + .5 * ss(.5, .7, fbm(q[:, 0] * 5, q[:, 1] * 2, q[:, 2] * 5)), 0, 1)[:, None]) * (.75 + .5 * noise(*(q * 30).T))[:, None] * (1 - .55 * bark)[:, None]; sn = ss(.35, .7, B_.d(V(0, 1, 0))[0] * kn.n[:, 0] + kn.n @ up0 + .4 * (noise(*(q * 9).T) - .5)) * ss(.5, 1.0, q[:, 1]); kn.c = lerp(kn.c, SNOW, (sn * .8)[:, None]); kn = kn.thin(9000); kn.w = G.one('prop', len(kn.p)); kn.m[:] = .35; kn.a = np.ones(len(kn.p)); GEAR.append(kn)
PP, NN, WW = [], [], []
for p0, p1, p2, l in stubs:
    for u in np.linspace(.25, 1, max(4, int(l * 16))):
        c_ = p0 * (1 - u) + p2 * u
        for sg in (1, -1, 0): d = unit(p2 - p0); PP.append(c_); NN.append(unit(np.cross(d, V(0, 1, 0)) * sg + V(0, .3, 0))); WW.append(unit(np.cross(d, V(0, 1, 0)) * sg * .9 + d * .9 + V(0, -.35, 0)))
PP, NN, WW = B_.p(np.array(PP)), B_.d(np.array(NN)), B_.d(np.array(WW)); far = type('Far', (), {'at': lambda s, p: np.full(len(p), 9.0), 'grad': lambda s, p: np.tile(V(0, 1, 0), (len(p), 1))})()
ne = hang_hair(PP, NN, WW, far, .15, .085, lerp(hx('2f4a30'), hx('4c6a44'), np.random.RandomState(3).rand(len(PP))[:, None]), seed=31, seg=3, lift=.1, fall=.05, curl=.12, off=.0, stiff=1); ne.w = G.one('prop', len(ne.p)); HAIR.append(ne)

for s_ in ('at',): G.at = [p * BIG for p in G.at]
meshes = {'skin': join([SK] + bits), 'eyes': join(EY), 'hair': join(HAIR), 'gear': join(GEAR)}
for q in meshes.values(): q.p = q.p * BIG
save(ARG[0], G, meshes)

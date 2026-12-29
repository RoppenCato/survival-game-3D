"""The lean one: four metres and a half, and no thicker than the dripstone he stands among; hands like bundles of twigs; a face that has understood something. The water has run over him so long that he is the colour of the cave.
blender -b --factory-startup -P jutul.py -- <out.glb> [quick]"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from parts import *
ARG = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else ['jutul.glb']; QUICK = 'quick' in ARG
C, G, M = Clay(), Rig(), Marks()
SPINE = [V(0, 2.16, -.10), V(.01, 2.56, -.20), V(-.01, 2.98, -.26), V(0, 3.40, -.16), V(0, 3.72, .16), V(.01, 3.86, .56)]
for n, p, q, s in zip(['hips', 'spine1', 'spine2', 'chest', 'neck', 'head'], [None, 'hips', 'spine1', 'spine2', 'chest', 'neck'], SPINE, [.09, .09, .09, .08, .05, .035]): G.add(n, p, q, s)
SH, EL, WR = V(.40, 3.58, .04), V(.60, 2.52, -.10), V(.56, 1.42, .20); HP, KN, AN = V(.17, 2.08, -.08), V(.25, 1.12, .12), V(.24, .13, -.08)
for s, sd in SIDES:
    G.add('cla' + s, 'chest', mir((.10, 3.60, .06), sd), .07).add('arm' + s, 'cla' + s, mir(SH, sd), .06).add('fore' + s, 'arm' + s, mir(EL, sd), .035).add('hand' + s, 'fore' + s, mir(WR, sd), .025)
    G.add('thi' + s, 'hips', mir(HP, sd), .06).add('shi' + s, 'thi' + s, mir(KN, sd), .035).add('foot' + s, 'shi' + s, mir(AN, sd), .025)

# ---------------------------------------------------------------- the trunk: a long bent post
C.ell('hips', (0, 2.18, -.10), (.215, .17, .165), .07); C.ell('hips', (.13, 2.27, -.06), (.075, .10, .13), .05, rz(-18)); C.ell('hips', (-.13, 2.27, -.06), (.075, .10, .13), .05, rz(18)); C.ell('hips', (.09, 2.08, -.20), (.095, .11, .10), .05); C.ell('hips', (-.09, 2.08, -.20), (.095, .11, .10), .05)
C.chain('spine1', [(0, 2.28, -.12), (.01, 2.52, -.17), (0, 2.76, -.21)], [.150, .132, .150], .08, seg=3); C.ell('spine1', (.01, 2.40, -.02), (.145, .16, .11), .07)      # a small old belly on nothing
C.ell('spine2', (0, 3.00, -.19), (.225, .27, .185), .10); C.ell('chest', (0, 3.32, -.13), (.265, .27, .215), .11); C.ell('chest', (.02, 3.52, -.24), (.24, .20, .20), .10)
for i in range(7):
    y = 3.40 - .095 * i; w = (.255, .262, .256, .245, .230, .212, .190)[i]
    for sd in (1, -1): C.chain('chest' if i < 3 else 'spine2', [(sd * .06, y + .10, -.36 + .012 * i), (sd * w * .92, y + .05, -.24), (sd * w, y - .02, -.10), (sd * w * .66, y - .07, .045), (sd * w * .16, y - .06 + .03 * (i > 4), .085 - .01 * i)], [.017, .021, .020, .018, .014], .020, seg=3)
def back(u): return spline(np.array(SPINE), u)
for i in range(24):
    u = .03 + .78 * i / 23; p = back(u); d = unit(back(min(1, u + .02)) - back(max(0, u - .02))); up = np.cross(d, V(1, 0, 0)); up = up if up[2] < 0 else -up; h = C.at(p + up * np.linspace(0, .42, 85)[:, None]); T_ = np.linspace(0, .42, 85); top = T_[np.argmax(h > 0)] if (h > 0).any() else .1; r = .9 + .15 * math.sin(i * 1.7); b = ['hips', 'spine1', 'spine2', 'chest', 'neck'][min(4, int(u * 5))]; e = V(.010 * math.sin(i * 2.3), 0, 0); C.limb(b, p + up * (top - .028) + e, p + up * (top + .014 * r) + e * 1.5, .030 * r, .019 * r, .018)
C.chain('neck', [(0, 3.52, -.06), (.004, 3.68, .14), (.012, 3.78, .34), (.012, 3.86, .47)], [.150, .110, .090, .088], .07, seg=3)
for sd in (1, -1): C.chain('neck', [(sd * .085, 3.50, .08), (sd * .078, 3.60, .26), (sd * .070, 3.74, .44)], [.022, .019, .017], .022, seg=2)
C.chain('neck', [(0, 3.56, .16), (.004, 3.63, .28), (.01, 3.72, .42)], [.030, .036, .028], .028, seg=2)
for s, sd in SIDES:
    a, f, t, c, cl = 'arm' + s, 'fore' + s, 'thi' + s, 'shi' + s, 'cla' + s; q = lambda x, y, z: mir((x, y, z), sd)
    C.chain(cl, [q(.03, 3.52, .13), q(.18, 3.60, .13), q(.36, 3.65, .06)], [.024, .021, .028], .022, seg=2); C.ell(cl, q(.21, 3.44, -.33), (.115, .165, .030), .035, ry(20 * sd) @ rz(8 * sd)); C.ell(cl, q(.33, 3.58, .0), (.12, .095, .105), .07)
    C.ell(a, mir(SH, sd) + V(.02 * sd, .0, 0), (.095, .11, .095), .05); C.chain(a, [mir(SH, sd), q(.50, 3.12, -.02), mir(EL, sd)], [.082, .066, .050], .045); C.ell(a, q(.49, 3.16, .035), (.045, .20, .045), .035, rz(-8 * sd)); C.ell(a, q(.53, 3.00, -.075), (.040, .22, .040), .035, rz(-8 * sd))
    C.ell(a, mir(EL, sd) + V(.018 * sd, .02, -.025), (.050, .052, .048), .022); C.chain(f, [mir(EL, sd), q(.61, 2.20, -.04), q(.585, 1.80, .08), mir(WR, sd)], [.052, .062, .046, .036], .035); C.ell(f, q(.635, 2.22, -.04), (.034, .22, .042), .03); C.ell(f, mir(WR, sd) + V(.028 * sd, .04, -.012), (.022, .028, .022), .012)
    C.chain(t, [mir(HP, sd), q(.22, 1.62, .04), mir(KN, sd)], [.105, .083, .062], .05); C.ell(t, q(.23, 1.62, .09), (.055, .26, .05), .04); C.ell(c, mir(KN, sd) + V(0, .0, .035), (.060, .068, .048), .025); C.chain(c, [mir(KN, sd), q(.25, .72, .02), mir(AN, sd)], [.060, .062, .042], .04); C.ell(c, q(.255, .80, -.05), (.045, .17, .050), .035); C.chain(c, [q(.24, 1.02, .165), q(.24, .60, .085), q(.235, .24, -.01)], [.016, .015, .014], .014, seg=2)
NAILS, HANDS = [], {}
for s, sd in SIDES:
    H, n = hand(C, G, sd, mir(WR, sd), mir((.02, -1, .16), sd), mir((.92, .06, .10), sd), {'palm': (.145, .185, .060), 'thumbx': -1 if sd > 0 else 1, 'curl': 13, 'nail': 3.2, 'fingers': [([.215, .165, .115], .0205, -.95 * sd, -9 * sd), ([.250, .190, .130], .0215, -.32 * sd, -2 * sd), ([.240, .180, .125], .0210, .32 * sd, 4 * sd), ([.190, .145, .100], .0185, .95 * sd, 13 * sd)], 'thumb': {'l': [.135, .110], 'r': .0225, 'out': .9}}, M)
    HANDS[s] = H; NAILS += n
    B, n = foot(C, G, sd, mir(AN, sd), 10, {'long': .47, 'wide': .165, 'nail': 2.4, 'toes': [(.130, .029, -.78 * sd), (.115, .024, -.20 * sd), (.105, .022, .32 * sd), (.090, .020, .84 * sd)]}, M); NAILS += n

# ---------------------------------------------------------------- the head: long, narrow, and it has thought of something
H = At(C, rx(4) @ ry(4) @ rz(6), G['head'], 1.0); HC = H.p((0, 0, .06))
H.ell('head', (0, .110, -.030), (.130, .125, .165), .05); H.ell('head', (.012, .185, -.050), (.095, .070, .115), .04); H.ell('head', (0, .035, .060), (.115, .110, .110), .05)
for sd in (1, -1): H.ell(None, (sd * .136, .080, .055), (.034, .064, .066), .04, mode='cut')
H.chain('head', [(-.122, .020, .075), (-.096, .068, .135), (-.044, .062, .172), (0, .034, .176), (.044, .048, .175), (.096, .056, .137), (.124, .014, .078)], [.019, .024, .024, .018, .024, .024, .019], .016, seg=2)      # the brows: his right one is lifted
for sd in (1, -1):
    H.chain('head', [(sd * .132, -.010, .005), (sd * .122, -.036, .070), (sd * .088, -.056, .118), (sd * .050, -.060, .135)], [.014, .020, .020, .012], .018, seg=2); H.ell(None, (sd * .106, -.120, .078), (.040, .062, .066), .036, mode='cut')
H.ell('head', (0, -.085, .090), (.078, .075, .070), .04)
H.chain('head', [(0, .036, .158), (.003, .000, .198), (.006, -.045, .236), (.010, -.095, .262), (.016, -.140, .262), (.026, -.186, .236)], [.015, .019, .020, .024, .022, .011], .014, seg=3)      # a nose like a hooked thorn
for sd in (1, -1): H.ell('head', (.012 + sd * .022, -.126, .226), (.015, .017, .024), .009); H.ell(None, (.013 + sd * .013, -.150, .226), (.007, .012, .012), .004, mode='cut')
MW = .074; mouth = lambda x: -.204 - .024 * np.abs(x / .086) ** 2 + .16 * x * (x > 0) * (x < .2) + .002 * np.sin(x * 50)
H.chain('head', [(x, mouth(x) + .013, .172 - 5.2 * x * x) for x in np.linspace(-.078, .078, 9)], [.005, .007, .008, .009, .009, .009, .008, .007, .005], .008)
H.chain('jaw', [(-.112, -.060, .010), (-.098, -.175, .030), (-.052, -.278, .100), (0, -.322, .150), (.050, -.278, .100), (.098, -.175, .030), (.112, -.060, .010)], [.024, .026, .026, .030, .026, .026, .024], .03, seg=2)
H.chain('jaw', [(x, mouth(x) - .015, .170 - 5.2 * x * x) for x in np.linspace(-.078, .078, 9)], [.005, .007, .009, .011, .011, .011, .009, .007, .005], .008); H.ell('jaw', (0, -.240, .100), (.070, .050, .072), .03); H.ell('jaw', (.006, -.335, .178), (.026, .044, .026), .020, rx(-20))
H.ell('neck', (0, -.120, -.070), (.088, .090, .090), .05); G.add('jaw', 'head', H.p((0, -.040, -.015)), .018)
def slit(X, Y, Z): return np.maximum(np.maximum(np.abs(Y - mouth(X)) - .0024, np.abs(X) - MW), .040 - Z)
H.put(None, slit, (-.10, -.25, .04), (.10, -.16, .24), .003, 'cut'); H.ell(None, (0, -.205, .085), (.060, .024, .062), .006, mode='cut')
EYES = [(1, (.048, -.002, .1385), .0185), (-1, (-.047, .002, .1385), .0190)]
for sd, e, r in EYES: eye(H, G, sd, e, r, (6, -10) if sd > 0 else (13, -12), tilt=9, k=.005, sock=1.75)
ear(H, G, 1, (.122, .030, -.020), (.62, .42, -.80), (.62, .10, .60), .270, .095, torn=.20, thick=.007, k=.010); ear(H, G, -1, (-.122, .030, -.020), (-.66, .30, -.80), (-.62, .10, .60), .250, .095, torn=.60, thick=.007, k=.010)
for sd in (1, -1):
    x = lambda a, b, c: (a * sd, b, c)
    M.line(H.p([x(.032, -.090, .205), x(.062, -.135, .165), x(.080, -.200, .135), x(.074, -.262, .115)]), .0048, .0070, .8); M.line(H.p([x(.075, -.050, .15), x(.108, -.100, .10), x(.116, -.170, .06)]), .0048, .006, .6); M.line(H.p([x(.070, -.215, .15), x(.078, -.236, .135), x(.078, -.262, .12)]), .0034, .005, .6)      # the corners go down
    for i in range(5): M.line(H.p([x(.026 + .006 * i, -.026 - .010 * i, .165), x(.050, -.034 - .011 * i, .155), x(.080 + .005 * i, -.022 - .014 * i, .125)]), .0026, .0032, .7)
    for i in range(5): M.line(H.p([x(.074, .012 - .010 * i, .145), x(.098, .012 - .019 * i, .115), x(.118, .012 - .030 * i, .075)]), .0026, .0032, .6)
    for i in range(3): M.line(H.p([x(.014 + .010 * i, .072, .20), x(.013 + .010 * i, .044, .205), x(.016 + .012 * i, .020, .20)]), .0030, .0036, .6)
for i in (0, 1, 3, 4): M.line(H.p([(-.105 + .006 * i, .094 + .018 * i, .120 - .015 * i), (-.05, .096 + .019 * i, .158 - .014 * i), (.02, .078 + .020 * i, .160 - .014 * i), (.105 - .006 * i, .088 + .018 * i, .115 - .015 * i)]), .0036, .0042, .75)
for i in range(8): u = (i - 3.5) * .021; M.line(H.p([(u, mouth(u) + .004, .175 - 5 * u * u), (u * 1.05, mouth(u) + .032, .165 - 5 * u * u)]), .0022, .0028, .5); M.line(H.p([(u, mouth(u) - .004, .175 - 5 * u * u), (u * 1.05, mouth(u) - .036, .165 - 5 * u * u)]), .0022, .0028, .5)

# ---------------------------------------------------------------- pressed in and painted: dripstone
LIME, GREY, OCHRE, WET, DIRT, RAW = hx('a79f8c'), hx('7d7b75'), hx('8d7350'), hx('5f625f'), hx('463d33'), hx('80625a')
M.settle(C); WHOLE = C.field((-1.05, -.06, -.95), (1.05, 4.45, 1.15), .016)
def near(P, L, r): return sum(np.exp(-(np.linalg.norm(P - p, axis=1) / r) ** 2) for p in L)
JT = [mir(j, sd) for j in (EL, KN, WR, AN) for _, sd in SIDES]
def finish(name, q, g):
    P, N = q.p, q.n; x, y, z = P.T; ax = np.abs(x); inn = H.inv(P); head = np.exp(-(np.linalg.norm(P - HC, axis=1) / .34) ** 8); d = np.zeros(len(P)); dark = np.zeros(len(P)); hands = sum(np.exp(-(np.linalg.norm(P - HANDS[k].p((0, .22, 0)), axis=1) / .30) ** 8) for k in 'LR'); bod = np.clip(1 - head - hands - ss(.20, .12, y), 0, 1); joint = np.clip(near(P, JT, .11), 0, 1)
    run = furrows(np.arctan2(x - .55 * np.sign(x) * ss(.36, .42, ax) * (y > 1.3), z + .1) * .5 + .05 * noise(x * 3, y * 1.5, z * 3), y * .55, 16, seed=3); d -= .0075 * run * bod; dark = np.maximum(dark, .5 * run * bod)      # the water has worn its ways down him
    drops = warts(P * V(1, .45, 1), .075, .010, .022, .35, 5) * bod; d += .009 * drops; f = furrows(y, x * 3 + z * 3, 34, seed=5); d -= .0075 * f * joint; dark = np.maximum(dark, .7 * f * joint)
    d += .008 * (fbm(x * 9, y * 5, z * 9) - .5) * (.4 + .6 * bod) + .0022 * (noise(x * 40, y * 40, z * 40) - .5); dd, k = M.press(P); d += dd; dark = np.maximum(dark, k); q.p = P + N * d[:, None]; q.normals()
    n1, n2, n3 = fbm(x * 3, y * 1.4, z * 3), fbm(x * 9 + 4, y * 5, z * 9), noise(x * 38, y * 38, z * 38); op = ao(g, P, N, (.03, .09, .2), (.45, .35, .25), WHOLE); c = lerp(LIME, GREY, ss(.36, .62, n1)[:, None]); st = ss(.55, .74, noise(np.arctan2(x, z) * 13 + 9 * (x > 0), y * .8, 7 + ax * 4)); c = lerp(c, OCHRE, (st * .55)[:, None]); st2 = ss(.58, .76, noise(np.arctan2(x, z) * 17 + 3, y * .6, ax * 6)); c = lerp(c, WET, (st2 * .60)[:, None]); c = c * (.86 + .28 * n2)[:, None] * (.95 + .1 * n3)[:, None]
    c = lerp(c, RAW, np.clip(.35 * joint + .55 * np.exp(-(np.linalg.norm(inn - V(.014, -.130, .250), axis=1) / .045) ** 2) * head + .4 * head * ss(.118, .160, np.abs(inn[:, 0])), 0, 1)[:, None]); c = lerp(c, DIRT, (np.clip(ss(.55, .05, y + .3 * (n1 - .5)) + .8 * hands * ss(1.45, 1.0, y), 0, 1) * .80)[:, None])
    crust = np.clip(ss(.10, .22, inn[:, 1]) * ss(.42, .60, fbm(x * 11, y * 5, z * 11)) + ss(.50, .66, noise(np.arctan2(inn[:, 0], inn[:, 2]) * 7 + 3, inn[:, 1] * 2.2, 5)) * ss(-.02, .16, inn[:, 1]), 0, 1) * head; c = lerp(c, hx('bdb7a6') * (.82 + .3 * n3)[:, None], (.75 * crust)[:, None]); q.p += q.n * (crust * (.0015 + .0035 * n2))[:, None]      # lime has set on his crown and run down his brow
    ey = np.maximum(*[np.exp(-(np.linalg.norm(inn - V(*e), axis=1) / (r * 2.2)) ** 3) for _, e, r in EYES]) * head; c = lerp(c, hx('3a2f30'), (.6 * ey)[:, None]); my = np.abs(inn[:, 1] - mouth(inn[:, 0])); mz = (np.abs(inn[:, 0]) < .092) * (inn[:, 2] > .05) * head; c = lerp(c, hx('5b3a38'), (mz * ss(.020, .004, my) * .75)[:, None])
    q.c = np.clip(c, 0, 1) * (1 - .60 * np.clip(dark, 0, 1))[:, None] * lerp(V(.40, .37, .42), V(1, 1, 1), op[:, None]); q.a = ao(g, P, N, (.03, .09), (.5, .4), WHOLE); q.m = np.clip(.55 + .25 * joint + .2 * bod, 0, 1); q.m = np.where(mz * ss(.012, .004, my) > .5, 3.0, q.m); deep = (mz > 0) & (g.at(P) < .004) & (my < .024) & (inn[:, 2] < .150 - 5 * inn[:, 0] ** 2) & (np.abs(inn[:, 0]) < .066); q.c[deep] = hx('1c0c0c'); q.normals(); q.n = unit(q.smooth_field(q.n, 1))
vox = 2.0 if QUICK else 1.0; h0 = H.p((0, -.04, .05)); regs = [('head', h0 - V(.42, .38, .36), h0 + V(.42, .34, .34), .0034 * vox, 32000)]
for s, sd in SIDES: w = HANDS[s].p((0, .30, 0)); regs.append(('hand' + s, w - V(.24, .46, .34), w + V(.24, .32, .36), .0042 * vox, 10000))
for s, sd in SIDES: w = mir((.27, .10, .10), sd); regs.append(('foot' + s, w - V(.20, .13, .34), w + V(.20, .10, .42), .0046 * vox, 5000))
regs.append(('body', (-.90, -.05, -.80), (.90, 4.35, 1.00), .0088 * vox, 42000)); SK = join(skin(C, regs, finish)); weigh(SK, C, G)
EY = []; bits = nails_of(NAILS, G, hx('2f2822'), seed=5)
for sd, e, r in EYES: EY.append(eyeball(H, G, sd, e, r * .985, (sd * .06, -.03, 1), 1.0, .30, ('8f8871', '5f6048', '050504')))
BONE, ROOT = hx('a8976e'), hx('4a3424'); R0 = np.random.RandomState(8)
for bone, up, n in (('head', 1, 8), ('jaw', -1, 8)):
    for i in range(n):
        if R0.rand() < .2: continue
        u = ((i + .5) / n * 2 - 1) * .062; t = tooth(H.p((u, mouth(u) + up * .010, .150 - 5.2 * u * u)), H.d((.1 * (R0.rand() - .5), -up, 0)), H.d((0, 0, -.1)), .020 + .012 * R0.rand(), .0048, ROOT, BONE * (.8 + .3 * R0.rand()), chip=.6 * R0.rand()); t.w = G.one(bone, len(t.p)); bits.append(t)

# ---------------------------------------------------------------- hair that hangs as straight as water runs, and a few rags of moss
ASHY, DUN = hx('8a8678'), hx('57503f'); P, N = SK.p, SK.n; x, y, z = P.T; ax = np.abs(x); inn = H.inv(P); hd = np.exp(-(np.linalg.norm(P - HC, axis=1) / .32) ** 8); HAIR = []
def fur(dens, gap, way, long, wide, col, seed, tip=.35, **o):
    p, n, i = sow(SK, np.where(dens < .22, 0, np.clip(dens, 0, 1)), gap, seed)
    if not len(p): return
    f = lambda v: v(p, n) if callable(v) else v; h = hang_hair(p, n, unit(f(way)), WHOLE, f(long), f(wide), f(col), seed=seed, **o); hair_goes(h, SK, C, G, tip); HAIR.append(h)
hue = lambda p, n: lerp(DUN, ASHY, ss(.3, .7, fbm(p[:, 0] * 7, p[:, 1] * 3, p[:, 2] * 7))[:, None]); out = lambda k, d, f: (lambda p, n: np.stack([np.sign(p[:, 0] + .003) * k, p[:, 1] * 0 - d, p[:, 0] * 0 + f], 1)); lo = lambda a, b: (lambda p, n: a + b * hash1((p[:, 0] * 9111 + p[:, 1] * 517).astype(int)))
scalp = hd * (inn[:, 1] > .035) * ((inn[:, 2] < .045) + (np.abs(inn[:, 0]) > .100) * (inn[:, 2] < .06) > 0) * ss(.215, .190, inn[:, 1]); fur(scalp, .0200, out(.55, .8, -.12), lo(.62, .70), .034, hue, 11, .22, fall=2.2, off=.008, lift=.12, curl=.06, seg=10)      # bald on top; the rest to his ribs
chin = hd * ss(-.27, -.30, inn[:, 1]) * ss(.09, .13, inn[:, 2]); fur(chin, .0125, (0, -1, .05), lo(.55, .55), .026, hue, 12, .10, fall=2.5, off=.007, lift=.12, curl=.06, seg=9)
brow = np.exp(-((inn[:, 1] - .060) / .016) ** 2) * ss(.115, .095, np.abs(inn[:, 0])) * ss(.014, .024, np.abs(inn[:, 0])) * (inn[:, 2] > .11); fur(brow, .0085, out(.9, .1, .7), lo(.05, .05), .012, hue, 13, 0, fall=.7, off=.003, lift=.6, curl=.25)
fur(ss(3.40, 3.55, y) * ss(-.05, -.18, z) * (1 - hd) * .6, .045, out(.3, 1, -.1), lo(.30, .30), .045, hue, 14, .3, fall=1.6, off=.010, lift=.15, curl=.08, seg=7)
for s, sd in SIDES: w = mir((.61, 2.10, -.05), sd); fur(np.exp(-(((P - w) / V(.09, .30, .09)) ** 2).sum(1)) * (z < .02) * .8, .042, (0, -1, -.12), lo(.22, .18), .030, hue, 15, .2, fall=1.8, off=.007, lift=.15, curl=.08, seg=6)
rag = ss(2.18, 2.26, y) * ss(2.36, 2.30, y) * ss(.42, .36, ax); fur(rag, .036, (0, -1, .02), lo(.42, .28), .060, lambda p, n: lerp(hx('4a4a30'), hx('6a5a40'), fbm(p[:, 0] * 9, p[:, 1] * 3, p[:, 2] * 9)[:, None]), 16, .3, fall=2.0, off=.014, lift=.15, curl=.08, seg=7)
meshes = {'skin': join([SK] + bits), 'eyes': join(EY), 'hair': join(HAIR)}
save(ARG[0], G, meshes)

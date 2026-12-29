"""The crawler: what lives where no light has been. A very old man's body drawn out too long: on all fours, elbows and knees higher than its back, every bone of the back to be seen, the skin thin and pale as tallow; a mouth from
ear to ear with teeth like fish bones, eyes far back in pits too big for them, hardly a nose. Sculpted as it crawls. blender -b --factory-startup -P crawler.py -- <out.glb> [quick]"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from parts import *
ARG = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else ['crawler.glb']; QUICK = 'quick' in ARG
C, G, M = Clay(), Rig(), Marks()

# ---------------------------------------------------------------- bones of the body
SPINE = [V(0, 1.04, -.66), V(0, 1.13, -.42), V(.012, 1.17, -.12), V(-.01, 1.10, .20), V(0, 1.03, .50), V(.01, 1.12, .84)]
for n, p, q, s in zip(['hips', 'spine1', 'spine2', 'chest', 'neck', 'head'], [None, 'hips', 'spine1', 'spine2', 'chest', 'neck'], SPINE, [.06, .06, .06, .06, .035, .025]): G.add(n, p, q, s)
SH, EL, WR = V(.250, 1.04, .36), V(.700, 1.36, .20), V(.560, .085, .66); HP, KN, AN = V(.130, 1.00, -.68), V(.560, 1.38, -.62), V(.520, .105, -.98)
for s, sd in SIDES:
    G.add('cla' + s, 'chest', mir((.07, 1.08, .40), sd), .05).add('arm' + s, 'cla' + s, mir(SH, sd), .035).add('fore' + s, 'arm' + s, mir(EL, sd), .025).add('hand' + s, 'fore' + s, mir(WR, sd), .018)
    G.add('thi' + s, 'hips', mir(HP, sd), .045).add('shi' + s, 'thi' + s, mir(KN, sd), .028).add('foot' + s, 'shi' + s, mir(AN, sd), .018)

# ---------------------------------------------------------------- the trunk: a cage of ribs, nothing where a belly should be, a pelvis like a bowl
C.ell('hips', (0, 1.02, -.70), (.155, .105, .125), .05); C.ell('hips', (.095, 1.085, -.60), (.055, .040, .095), .035, rx(-20) @ rz(-20)); C.ell('hips', (-.095, 1.080, -.60), (.055, .040, .095), .035, rx(-20) @ rz(20))      # the crests of the hips
C.ell('hips', (.075, .965, -.79), (.062, .075, .085), .05); C.ell('hips', (-.075, .960, -.79), (.062, .072, .085), .05)
C.chain('spine1', [(0, 1.055, -.62), (0, 1.095, -.42), (.01, 1.105, -.22)], [.098, .078, .096], .06, seg=3); C.ell('spine1', (0, 1.00, -.36), (.075, .060, .15), .06)
C.ell('spine2', (.012, 1.045, -.05), (.158, .125, .185), .07); C.ell('chest', (-.005, 1.005, .17), (.188, .158, .215), .08); C.ell('chest', (0, .99, .33), (.165, .135, .13), .08)
C.chain('chest', [(0, .875, .02), (0, .845, .18), (0, .880, .36)], [.022, .026, .030], .035, seg=2)      # the breastbone stands out like a keel
for i in range(8):      # ribs
    z = -.17 + .070 * i; w = (.150, .165, .180, .190, .192, .185, .172, .150)[i]; h = (.100, .122, .140, .152, .158, .155, .140, .120)[i]; y0 = 1.052 - .010 * i
    for sd in (1, -1): C.chain('spine2' if i < 4 else 'chest', [(sd * .030, y0 + h * .98 + .010, z - .045), (sd * w * .74, y0 + h * .70, z - .022), (sd * w * 1.03, y0 - .02, z + .012), (sd * w * .84, y0 - h * .80, z + .058), (sd * w * .30, y0 - h * 1.14, z + .088 + .004 * i)], [.013, .016, .016, .015, .012], .014, seg=3)
def back(u): return spline(np.array(SPINE), u)
C.chain('neck', [(0, 1.01, .42), (.004, 1.015, .54), (.012, 1.050, .66), (.01, 1.095, .76)], [.092, .072, .062, .064], .05, seg=3)
T_ = np.linspace(0, .26, 53)
for i in range(24):      # every joint of the spine
    u = .02 + .80 * i / 23; p = back(u); r = .85 + .14 * math.sin(i * 1.7) + .35 * math.exp(-((u - .55) / .2) ** 2); d = unit(back(min(1, u + .02)) - back(u - .02)); up = np.cross(V(-1, 0, 0), d); up = up if up[1] > 0 else -up; h = C.at(p + up * T_[:, None]); top = T_[np.argmax(h > 0)] if (h > 0).any() else .08
    b = ['hips', 'spine1', 'spine2', 'chest', 'neck'][min(4, int(u * 5))]; e = V(.008 * math.sin(i * 2.3), 0, 0); C.limb(b, p + up * (top - .020) + e, p + up * (top + .010 * r) - d * .010 + e * 1.4, .0215 * r, .0125 * r, .012)
for sd in (1, -1): C.chain('neck', [(sd * .060, .965, .50), (sd * .070, .990, .62), (sd * .066, 1.060, .74)], [.016, .015, .013], .018, seg=2)      # the strings of the neck
C.chain('neck', [(0, .940, .52), (.006, .965, .62), (.010, 1.020, .73)], [.022, .024, .020], .025, seg=2)      # the gullet
for s, sd in SIDES:
    a, f, t, c, cl = 'arm' + s, 'fore' + s, 'thi' + s, 'shi' + s, 'cla' + s; q = lambda x, y, z: mir((x, y, z), sd)
    C.ell(cl, q(.150, 1.175, .22), (.080, .020, .125), .022, rz(-24 * sd) @ ry(-14 * sd)); C.chain(cl, [q(.075, 1.215, .30), q(.150, 1.180, .335), q(.235, 1.105, .355)], [.013, .017, .024], .016, seg=2); C.chain(cl, [q(.070, 1.205, .29), q(.095, 1.215, .18), q(.135, 1.170, .10)], [.012, .014, .012], .014, seg=2)      # blades that lift the skin
    C.chain(cl, [q(.020, .925, .47), q(.120, .965, .475), q(.225, 1.035, .40)], [.017, .015, .020], .016, seg=2); C.ell(cl, q(.225, 1.045, .36), (.062, .066, .064), .035)
    C.chain(a, [mir(SH, sd), q(.40, 1.165, .315), q(.56, 1.285, .245), mir(EL, sd)], [.048, .041, .032, .036], .030); C.ell(a, q(.41, 1.145, .335), (.105, .030, .028), .025, rz(38 * sd) @ ry(15 * sd)); C.ell(a, q(.47, 1.245, .255), (.095, .026, .026), .020, rz(38 * sd) @ ry(15 * sd))
    C.ell(a, mir(EL, sd) + V(.014 * sd, .012, -.012), (.040, .040, .038), .018); C.ell(f, mir(EL, sd) + V(.012 * sd, -.010, -.024), (.030, .042, .030), .014)      # the elbow, a bare knob
    C.chain(f, [mir(EL, sd), q(.672, 1.06, .34), q(.620, .60, .50), mir(WR, sd)], [.034, .040, .026, .024], .025); C.chain(f, [q(.705, 1.27, .235), q(.690, .98, .40), q(.628, .56, .540)], [.016, .020, .013], .014, seg=2); C.ell(f, mir(WR, sd) + V(.020 * sd, .030, -.006), (.018, .020, .018), .010)
    C.ell(t, mir(HP, sd) + V(.03 * sd, .0, 0), (.080, .085, .080), .04); C.chain(t, [mir(HP, sd), q(.30, 1.170, -.665), q(.44, 1.285, -.64), mir(KN, sd)], [.075, .058, .043, .040], .035); C.ell(t, q(.30, 1.115, -.675), (.120, .036, .040), .03, rz(41 * sd)); C.ell(t, q(.33, 1.215, -.655), (.115, .030, .034), .025, rz(41 * sd))
    C.ell(t, mir(KN, sd) + V(.018 * sd, .016, .010), (.044, .042, .044), .018); C.ell(c, mir(KN, sd) + V(.024 * sd, -.022, .014), (.032, .040, .032), .014)
    C.chain(c, [mir(KN, sd), q(.575, 1.02, -.72), q(.548, .56, -.86), mir(AN, sd)], [.038, .042, .026, .026], .025); C.ell(c, q(.556, 1.05, -.755), (.032, .130, .034), .025, rx(18)); C.chain(c, [q(.585, 1.24, -.632), q(.572, .80, -.755), q(.545, .32, -.905)], [.013, .012, .012], .010, seg=2)
    for dz in (-1, 1): C.ell(c, mir(AN, sd) + V(dz * .024, .012, 0), (.014, .017, .016), .009)

# ---------------------------------------------------------------- hands that stand on their fingertips, and long feet
NAILS, HANDS = [], {}
for s, sd in SIDES:
    H, n = hand(C, G, sd, mir(WR, sd), mir((.16, .20, 1), sd), (0, 1, -.20), {'palm': (.125, .165, .050), 'thumbx': -1 if frame(mir((.16, .20, 1), sd), V(0, 1, -.2))[0, 0] * sd > 0 else 1, 'curl': 27, 'nail': 3.3, 'fingers': [([.150, .120, .080], .0170, -.95, -15), ([.175, .140, .090], .0178, -.32, -4), ([.170, .135, .088], .0172, .34, 6), ([.140, .108, .074], .0155, .96, 17)], 'thumb': {'l': [.085, .070], 'r': .0190, 'out': .95}}, M)
    HANDS[s] = H; NAILS += n
    B, n = foot(C, G, sd, mir(AN, sd), 14, {'long': .37, 'wide': .125, 'nail': 2.6, 'toes': [(.120, .0190, -.85 * sd), (.115, .0165, -.28 * sd), (.105, .0155, .28 * sd), (.090, .0145, .86 * sd)]}, M); NAILS += n

# ---------------------------------------------------------------- the head: more skull than face
H = At(C, rx(6) @ ry(-4) @ rz(7), G['head'], 1.30); HC = H.p((0, -.02, .02))
H.ell('head', (0, .066, -.050), (.082, .084, .130), .03); H.ell('head', (.020, .110, -.055), (.050, .036, .070), .03); H.ell('head', (0, .058, .034), (.068, .056, .062), .03); H.ell('head', (0, .000, .020), (.066, .060, .066), .03)
for sd in (1, -1): H.ell(None, (sd * .092, .046, .024), (.020, .036, .042), .022, mode='cut')      # sunken temples
H.chain('head', [(-.084, .024, .030), (-.066, .040, .066), (-.030, .028, .094), (0, .016, .098), (.030, .030, .095), (.068, .046, .066), (.085, .028, .028)], [.010, .013, .013, .010, .013, .013, .010], .010, seg=2)      # a bare ridge of bone over the eyes
for sd in (1, -1):
    H.chain('head', [(sd * .088, .000, -.020), (sd * .088, -.010, .022), (sd * .068, -.024, .058), (sd * .036, -.030, .078)], [.009, .014, .015, .010], .010, seg=2)      # the cheekbones
    H.ell(None, (sd * .040, .004, .088), (.0335, .0275, .034), .009, rz(-8 * sd), mode='cut')      # pits, far bigger than what looks out of them
    H.ell(None, (sd * .086, -.056, .020), (.026, .026, .040), .018, mode='cut')      # and nothing under the cheekbones
H.ell('head', (0, -.052, .044), (.054, .036, .050), .025)
H.chain('head', [(0, .016, .096), (0, -.008, .1035), (.001, -.024, .101)], [.0085, .0070, .0055], .008, seg=2)      # what is left of a nose
for sd in (1, -1): H.ell('head', (sd * .0125, -.034, .092), (.0060, .013, .010), .006); H.ell(None, (sd * .0068, -.036, .100), (.0042, .0150, .016), .0025, rz(14 * sd), mode='cut')
mouth = lambda x: -.085 - .016 * np.abs(x / .1) ** 2 + .0026 * np.sin(x * 47 + 1); TH = np.radians(np.linspace(-98, 98, 15)); arc = lambda t, r=0.0: ((.094 + r) * np.sin(t), -.012 + (.104 + r) * np.cos(t))      # it goes on until it is under his ears
H.chain('head', [(arc(t)[0], mouth(arc(t)[0]) + .010, arc(t, -.004)[1]) for t in TH], [.0075] * 15, .010)
H.chain('jaw', [(-.086, -.036, -.030), (-.088, -.098, -.016), (-.068, -.146, .038), (0, -.172, .080), (.070, -.144, .038), (.088, -.096, -.016), (.086, -.036, -.030)], [.013, .016, .016, .019, .016, .016, .013], .014, seg=2)
H.chain('jaw', [(arc(t)[0], mouth(arc(t)[0]) - .012, arc(t, -.004)[1]) for t in TH], [.0080] * 15, .010); H.ell('jaw', (0, -.128, .040), (.056, .026, .052), .02); H.ell('jaw', (.008, -.180, .084), (.013, .014, .012), .010)
for sd in (1, -1): H.ell(None, (sd * .072, -.128, .020), (.022, .014, .030), .012, mode='cut')
H.ell('neck', (0, -.070, -.080), (.050, .060, .055), .03)
H.chain('jaw', [(arc(t)[0] * .93, mouth(arc(t)[0]) - .030, arc(t, -.012)[1]) for t in TH], [.0125] * 15, .016); H.chain('jaw', [(arc(t)[0] * .86, mouth(arc(t)[0]) - .050, arc(t, -.020)[1]) for t in TH[1:-1]], [.0140] * 13, .016)      # the hide over the lower teeth, whole down to the bone
H.chain('head', [(arc(t)[0] * .96, mouth(arc(t)[0]) + .026, arc(t, -.012)[1]) for t in TH], [.0105] * 15, .014)
G.add('jaw', 'head', H.p((0, -.030, -.034)), .010)
gap = .0030
def slit(X, Y, Z): return np.maximum(np.abs(Y - mouth(X)) - gap, -.012 - Z)
H.put(None, slit, (-.125, -.125, -.014), (.125, -.070, .125), .0025, 'cut'); H.ell(None, (0, -.095, .030), (.072, .026, .066), .006, mode='cut')
EYES = [(1, (.0410, .0040, .0640), .0205), (-1, (-.0405, -.0005, .0645), .0195)]
for sd, e, r in EYES: eye(H, G, sd, e, r, (34, -36), tilt=-6, k=.004, sock=1.08)
ear(H, G, 1, (.084, .012, -.050), (.50, .30, -.95), (.75, .10, .45), .150, .062, torn=.55, thick=.0045, k=.007); ear(H, G, -1, (-.084, .008, -.050), (-.52, .10, -.95), (-.72, .15, .45), .125, .058, torn=.85, thick=.0045, k=.007)

# lines
for sd in (1, -1):
    x = lambda a, b, c: (a * sd, b, c)
    for i in range(7): M.line(H.p([x(.018 + .0095 * i, -.046 - .001 * i, .105 - .008 * i), x(.020 + .0105 * i, -.066, .108 - .011 * i), x(.021 + .011 * i, -.080, .105 - .012 * i)]), .0017, .0026, .5)      # drawn tight over the teeth
    for i in range(7): M.line(H.p([x(.010 + .011 * i, -.100, .106 - .010 * i), x(.010 + .0105 * i, -.118, .100 - .010 * i), x(.008 + .009 * i, -.140, .090 - .008 * i)]), .0017, .0026, .5)
    for i in range(3): M.line(H.p([x(.012, -.004 - .008 * i, .11), x(.034, -.026 - .007 * i, .095), x(.064, -.020 - .010 * i, .065)]), .0020, .0026, .7)
    for i in range(4): M.line(H.p([x(.070, -.014 - .016 * i, .06), x(.084, -.022 - .019 * i, .03), x(.092, -.024 - .021 * i, -.01)]), .0020, .0028, .6)
for i in range(4): M.line(H.p([(-.066 + .008 * i, .058 + .013 * i, .080 - .010 * i), (-.02, .050 + .014 * i, .105 - .008 * i), (.03, .060 + .014 * i, .100 - .008 * i), (.070 - .008 * i, .066 + .013 * i, .074 - .010 * i)]), .0020, .0020, .7)
for i in range(3): M.line(H.p([(.004 * (i - 1), .044, .105), (.0035 * (i - 1), .026, .112), (.003 * (i - 1), .008, .112)]), .0020, .0026, .6)

# ---------------------------------------------------------------- what is pressed in and painted
TALLOW, ASH, BLUE, RAW, GRIME, VEIN = hx('bdb49e'), hx('9a988c'), hx('8b9296'), hx('a0665a'), hx('40372f'), hx('6f7880')
M.settle(C); WHOLE = C.field((-1.05, -.06, -1.35), (1.05, 1.75, 1.35), .0125)
EB, KB = [mir(EL, sd) for _, sd in SIDES], [mir(KN, sd) for _, sd in SIDES]
def near(P, L, r): return sum(np.exp(-(np.linalg.norm(P - p, axis=1) / r) ** 2) for p in L)
def finish(name, q, g):
    P, N = q.p, q.n; x, y, z = P.T; ax = np.abs(x); inn = H.inv(P); head = np.exp(-(np.linalg.norm(P - HC, axis=1) / .24) ** 8); d = np.zeros(len(P)); dark = np.zeros(len(P)); trunk = ss(.30, .20, ax) * (1 - head)
    limb = (1 - trunk) * (1 - head); joint = np.clip(near(P, EB, .10) + near(P, KB, .10) + near(P, [mir(WR, sd) for _, sd in SIDES], .07) + near(P, [mir(AN, sd) for _, sd in SIDES], .08), 0, 1)
    f = furrows(z * 1.0 + .2 * noise(x * 6, y * 6), x * 2 + y, 26, seed=2); w = trunk * ss(.20, .45, np.abs(z + .32) * -1 + .62) * ss(1.12, 1.0, y); d -= .0035 * f * w; dark = np.maximum(dark, .5 * f * w)      # slack skin across a belly that is not there
    f = furrows(y * 1.0 + .3 * z, x * 3, 40, seed=5); d -= .0045 * f * joint; dark = np.maximum(dark, .65 * f * joint)
    f = furrows(np.arctan2(x, z) * .3 + ax * .5, (y + z) * 2.0, 34, seed=7); d -= .0030 * f * limb; dark = np.maximum(dark, .38 * f * limb)      # strings under the skin
    d += .0040 * (fbm(x * 16, y * 16, z * 16) - .5) + .0016 * (noise(x * 60, y * 60, z * 60) - .5); wa = warts(P, .030, .003, .007, .10, 8); d += .0030 * wa
    dd, k = M.press(P); d += dd; dark = np.maximum(dark, k); q.p = P + N * d[:, None]; q.normals()
    n1, n2, n3 = fbm(x * 4, y * 4, z * 4), fbm(x * 13 + 4, y * 13, z * 13), noise(x * 50, y * 50, z * 50); op = ao(g, P, N, (.02, .06, .14), (.45, .35, .25), WHOLE)
    c = lerp(TALLOW, ASH, ss(.38, .66, n1)[:, None]); c = lerp(c, BLUE, (.60 * ss(.50, .72, fbm(x * 7 + 9, y * 7, z * 7)))[:, None]); c = c * (.88 + .24 * n2)[:, None]
    ve = 1 - np.abs(noise(x * 11 + 2 * n1, y * 11, z * 11) - .5) * 2; ve = ss(.93, .985, ve) * ss(.35, .6, fbm(x * 3 + 3, y * 3, z * 3)); c = lerp(c, VEIN, (ve * .55 * (1 - .5 * head))[:, None])      # veins
    c = lerp(c, RAW, (np.clip(.50 * joint + .35 * near(P, [HP, HP * V(-1, 1, 1)], .1), 0, 1) * (.6 + .5 * n2))[:, None])
    ridge = trunk * ss(.045, .010, ax) * ss(1.10, 1.16, y); c = lerp(c, RAW * .85, (.45 * ridge)[:, None])      # the back is rubbed raw
    dirt = np.clip(ss(.95, .15, y + .30 * (n1 - .5)) * (.55 + .6 * n2), 0, 1); c = lerp(c, GRIME, (dirt * .92)[:, None]); c = lerp(c, GRIME * 1.3, (.55 * ss(.60, .78, n1) * (1 - head))[:, None])
    if True:
        ey = np.maximum(*[np.exp(-(np.linalg.norm((inn - V(*e)) * V(.85, 1, 1), axis=1) / (r * 1.80)) ** 4) for _, e, r in EYES]) * head; c = lerp(c, hx('2e1c20'), (.92 * ey)[:, None])      # round the eyes like bruises
        no = np.exp(-(np.linalg.norm(inn - V(0, -.034, .100), axis=1) / .022) ** 2) * head; c = lerp(c, RAW * .9, (.75 * no)[:, None]); er = head * ss(.092, .125, np.abs(inn[:, 0])); c = lerp(c, RAW, (.55 * er)[:, None])
        my = np.abs(inn[:, 1] - mouth(inn[:, 0])); mz = (np.abs(inn[:, 0]) < .112) * (inn[:, 2] > -.02) * head; c = lerp(c, hx('5d1f1e'), (mz * ss(.020, .004, my) * .85)[:, None]); c = lerp(c, hx('6e3b35'), (mz * ss(.055, .015, my) * .35 * (.4 + n2))[:, None])
    q.c = np.clip(c, 0, 1) * (1 - .58 * np.clip(dark, 0, 1))[:, None] * lerp(V(.36, .30, .36), V(1, 1, 1), op[:, None]); q.a = ao(g, P, N, (.02, .06), (.5, .4), WHOLE); q.m = np.clip(.42 + .20 * joint, 0, 1); lip = mz * ss(.012, .004, my); q.m = np.where(lip > .5, 3.0, q.m)
    deep = (mz > 0) & (my < .034) & (np.hypot(inn[:, 0] / .089, (inn[:, 2] + .012) / .097) < 1); q.c[deep] = hx('260a0c'); q.m[deep] = 3.0
    q.normals(); q.n = unit(q.smooth_field(q.n, 1))

vox = 2.0 if QUICK else 1.0; h0 = H.p((0, -.03, .03))
regs = [('head', h0 - V(.27, .25, .24), h0 + V(.27, .23, .25), .0026 * vox, 32000)]
for s, sd in SIDES: w = HANDS[s].p((0, .24, 0)); regs.append(('hand' + s, w - V(.24, .14, .27), w + V(.24, .12, .30), .0030 * vox, 9000))
for s, sd in SIDES: w = mir((.555, .08, -.83), sd); regs.append(('foot' + s, w - V(.15, .12, .27), w + V(.15, .10, .29), .0034 * vox, 5000))
regs.append(('body', (-.95, -.05, -1.25), (.95, 1.70, 1.25), .0062 * vox, 40000))
SK = join(skin(C, regs, finish)); weigh(SK, C, G)

# ---------------------------------------------------------------- teeth like fish bones, nails, eyes
EY = []; bits = nails_of(NAILS, G, hx('2b2420'), seed=5)
for sd, e, r in EYES: EY.append(eyeball(H, G, sd, e, r * .985, (sd * .10, .0, 1), 1.0, .40, ('a9a48c', '8f9a86', '060504')))
BONE, ROOT = hx('b7a57a'), hx('4a2a20'); R0 = np.random.RandomState(3)
for bone, up, n in (('head', 1, 27), ('jaw', -1, 25)):
    for i in range(n):
        if R0.rand() < .12: continue
        t0 = math.radians(((i + .5 + .3 * (R0.rand() - .5)) / n * 2 - 1) * 84); x, z = arc(t0, -.0035 + .003 * R0.rand()); out_ = V(math.sin(t0), 0, math.cos(t0)); l = (.020 + .014 * R0.rand()) * (1.45 if R0.rand() < .22 else 1) * (1 - .25 * abs(t0))
        t = tooth(H.p((x, mouth(x) + up * .0095, z)), H.d(V(.35 * (R0.rand() - .5), -up, 0) + out_ * (.10 + .12 * R0.rand())), H.d(-out_ * .30 + V(.3 * (R0.rand() - .5), 0, 0)), l * H.s, (.0024 + .0011 * R0.rand()) * H.s, ROOT, BONE * (.75 + .35 * R0.rand()), chip=.5 * R0.rand() ** 2); t.w = G.one(bone, len(t.p)); bits.append(t)
tg = tube(H.p([(0, -.100, -.020), (.002, -.101, .015), (.004, -.099, .045), (.006, -.101, .068)]), np.array([.022, .021, .015, .006]) * H.s, 10, 12, lambda t, a: np.array(hx('6a2c2e'))[None] * (.7 + .4 * np.cos(a * 2))[:, None], flat=.45, m=3); tg.w = G.one('jaw', len(tg.p)); bits.append(tg)

# ---------------------------------------------------------------- the hair that is left
WHITE, YEL = hx('57514a'), hx('2f2a26'); P, N = SK.p, SK.n; x, y, z = P.T; inn = H.inv(P); hd = np.exp(-(np.linalg.norm(P - HC, axis=1) / .24) ** 8); HAIR = []
def fur(dens, gap, way, long, wide, col, seed, tip=.35, **o):
    p, n, i = sow(SK, np.where(dens < .22, 0, np.clip(dens, 0, 1)), gap, seed)
    if not len(p): return
    f = lambda v: v(p, n) if callable(v) else v; h = hang_hair(p, n, unit(f(way)), WHOLE, f(long), f(wide), f(col), seed=seed, **o); hair_goes(h, SK, C, G, tip); HAIR.append(h)
hue = lambda p, n: lerp(WHITE, YEL, fbm(p[:, 0] * 9, p[:, 1] * 9, p[:, 2] * 9)[:, None])
patch = ss(.36, .50, fbm(inn[:, 0] * 13 + 2, inn[:, 1] * 13, inn[:, 2] * 13)); scalp = hd * patch * (inn[:, 1] > .045) * (inn[:, 2] < .070) * (np.abs(inn[:, 0]) < .096)
fur(scalp, .0145, lambda p, n: np.stack([np.sign(H.inv(p)[:, 0] + .014) * .75, p[:, 1] * 0 - .5, p[:, 0] * 0 + .25], 1), lambda p, n: .30 + .34 * hash1((p[:, 0] * 9111).astype(int)), .016, hue, 11, .10, fall=3.4, off=.005, lift=.10, curl=.07, seg=10)      # what hair there is hangs before the face, wet
fur(ss(.10, .04, np.abs(x)) * ss(1.08, 1.16, y) * ss(.35, .15, z) * (1 - hd) * ss(-.65, -.45, z) * .55, .030, lambda p, n: np.stack([p[:, 0] * 3, p[:, 1] * 0 + .2, p[:, 0] * 0 - 1], 1), .10, .012, hue, 13, .2, fall=.5, off=.004, lift=.5, curl=.25)
for sd, a, b in ((1, .15, -.06), (-1, -.15, -.07)): fur(np.exp(-(np.linalg.norm(inn - V(a * .70, .02, b - .03), axis=1) / .030) ** 2) * hd, .012, lambda p, n: np.stack([np.sign(p[:, 0]) * .8, p[:, 1] * 0 - .3, p[:, 0] * 0 + .4], 1), .075, .009, hue, 20 + sd, 0, fall=.6, off=.003, lift=.8)
meshes = {'skin': join([SK] + bits), 'eyes': join(EY), 'hair': join(HAIR)}
save(ARG[0], G, meshes)

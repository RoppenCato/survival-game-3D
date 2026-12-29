"""The brute of the caves: 3.6 m, as wide as a door and as thick. A moraine boulder that got up: the back is the highest part of him, the head hangs before it, sunk between the shoulders; the arms are
heavier than the legs and reach the ground; short bowed legs; a face with a nose like a burl and an underjaw that shuts outside the upper one. blender -b --factory-startup -P brute.py -- <out.glb> [quick]"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from parts import *
ARG = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else ['brute.glb']; QUICK = 'quick' in ARG
C, G, M = Clay(), Rig(), Marks()

# ---------------------------------------------------------------- bones of the body
G.add('hips', None, (0, 1.40, -.08), .14).add('spine1', 'hips', (0, 1.66, -.16), .14).add('spine2', 'spine1', (0, 1.98, -.22), .14).add('chest', 'spine2', (0, 2.30, -.18), .14).add('neck', 'chest', (.02, 2.70, .22), .10).add('head', 'neck', (.03, 2.66, .60), .06)
SH, EL, WR = V(.88, 2.56, .06), V(1.30, 1.74, -.10), V(1.42, .86, .22); HP, KN, AN = V(.36, 1.30, -.02), V(.50, .74, .16), V(.54, .19, -.02)
for s, sd in SIDES:
    G.add('cla' + s, 'chest', mir((.30, 2.62, .02), sd), .12).add('arm' + s, 'cla' + s, mir(SH, sd), .10).add('fore' + s, 'arm' + s, mir(EL, sd), .075).add('hand' + s, 'fore' + s, mir(WR, sd), .045)
    G.add('thi' + s, 'hips', mir(HP, sd), .10).add('shi' + s, 'thi' + s, mir(KN, sd), .06).add('foot' + s, 'shi' + s, mir(AN, sd), .045)

# ---------------------------------------------------------------- the trunk
C.ell('hips', (0, 1.36, -.06), (.54, .36, .44)); C.ell('hips', (.24, 1.26, -.34), (.30, .30, .26), .10); C.ell('hips', (-.24, 1.25, -.34), (.30, .30, .26), .10)
C.ell('spine1', (0, 1.70, .02), (.64, .46, .52), .20); C.ell('spine1', (.03, 1.58, .30), (.62, .44, .46), .14)      # the paunch
C.ell('spine2', (-.02, 1.98, .06), (.70, .46, .58), .22); C.ell('chest', (0, 2.30, -.04), (.80, .50, .58), .22)
C.ell('chest', (.10, 2.70, -.36), (.74, .50, .52), .20); C.ell('chest', (-.34, 2.62, -.40), (.56, .42, .44), .12); C.ell('spine2', (.05, 2.20, -.48), (.62, .60, .34), .18)      # the hump: two boulders of unlike size
C.ell('chest', (.36, 2.22, .40), (.35, .24, .20), .10, rx(24)); C.ell('chest', (-.34, 2.19, .41), (.36, .25, .20), .10, rx(26))      # slack breasts
C.ell('spine2', (.44, 1.86, .30), (.30, .20, .30), .12); C.ell('spine2', (-.45, 1.83, .30), (.30, .20, .30), .12)      # folds over the paunch
C.chain('neck', [(0, 2.56, .06), (.02, 2.66, .36), (.03, 2.68, .56)], [.40, .35, .30], .16)
for s, sd in SIDES:
    a, f, t, c = 'arm' + s, 'fore' + s, 'thi' + s, 'shi' + s; q = lambda x, y, z: mir((x, y, z), sd); k = 1.06 if sd < 0 else 1.0      # his right arm is the heavier
    C.chain('cla' + s, [q(.16, 2.72, .20), q(.50, 2.82, .06), q(.80, 2.74, .02)], [.26, .30, .30], .16)
    C.ell(a, q(.92, 2.54, .04), (.34 * k, .38, .36), .14); C.ell(a, q(.98, 2.38, .22), (.20, .30, .18), .10)      # the shoulder, in two bellies
    C.chain(a, [mir(SH, sd), q(1.10, 2.16, -.02), mir(EL, sd)], [.30 * k, .27 * k, .205], .12); C.ell(a, q(1.12, 2.16, .12), (.17, .30, .16), .08); C.ell(a, q(1.16, 2.06, -.16), (.16, .30, .15), .08)
    C.ell(f, mir(EL, sd) + V(0, .02, -.08), (.165, .17, .15), .06); C.chain(f, [mir(EL, sd), q(1.36, 1.50, .02), q(1.40, 1.16, .14), mir(WR, sd)], [.20, .27 * k, .22 * k, .155], .09)
    C.ell(f, q(1.46, 1.46, .02), (.15, .30, .17), .07); C.ell(f, q(1.28, 1.42, .12), (.15, .28, .16), .07); C.ell(f, q(1.50, .96, .18), (.07, .06, .07), .05)
    C.ell(t, q(.36, 1.12, .04), (.32, .36, .36), .12); C.chain(t, [mir(HP, sd), q(.46, 1.00, .10), mir(KN, sd)], [.32, .28, .20], .12)
    C.ell(c, mir(KN, sd) + V(0, .0, .08), (.17, .15, .12), .06); C.chain(c, [mir(KN, sd), q(.54, .50, .04), mir(AN, sd)], [.19, .205, .15], .08); C.ell(c, q(.56, .52, -.08), (.15, .22, .15), .06)

# ---------------------------------------------------------------- hands and feet
NAILS, HANDS = [], {}
for s, sd in SIDES:
    H, n = hand(C, G, sd, mir(WR, sd), mir((.10, -1, .20), sd), mir((.92, .12, .10), sd), {'palm': (.36, .32, .17), 'thumbx': -1 if sd > 0 else 1, 'curl': 17, 'nail': 1.9, 'fingers': [([.18, .14, .11], .080, -.86 * sd, -10 * sd), ([.20, .15, .12], .084, 0, 0), ([.17, .13, .10], .074, .86 * sd, 12 * sd)], 'thumb': {'l': [.17, .14], 'r': .082}}, M)
    HANDS[s] = H; NAILS += n
    B, n = foot(C, G, sd, mir(AN, sd), 24, {'long': .58, 'wide': .36, 'toes': [(.17, .085, -.70 * sd), (.14, .070, -.06 * sd), (.12, .062, .46 * sd), (.09, .052, .88 * sd)]}, M); NAILS += n

# ---------------------------------------------------------------- the head: hung forward, looking up from under its brow
H = At(C, rx(10) @ ry(4) @ rz(3), G['head'], 1.12)
H.ell('head', (0, .10, .02), (.25, .22, .27), .10); H.ell('head', (.02, .20, -.06), (.18, .14, .20), .08); H.ell('head', (-.01, .02, .12), (.24, .18, .18), .08)
H.chain('head', [(-.255, .055, .16), (-.17, .130, .285), (-.05, .115, .335), (.06, .118, .338), (.175, .145, .285), (.26, .075, .16)], [.045, .062, .052, .054, .068, .046], .030)      # the shelf of the brow, higher on his left
H.ell('head', (.20, -.02, .20), (.085, .060, .085), .035, rz(-20)); H.ell('head', (-.20, -.03, .20), (.090, .062, .085), .035, rz(20))      # cheekbones
H.chain('head', [(.005, .10, .30), (.010, .00, .395), (.018, -.10, .455), (.030, -.180, .455)], [.050, .062, .088, .104], .040, seg=3)      # the nose
H.ell('head', (.055, -.20, .485), (.052, .046, .046), .020); H.ell('head', (.105, -.150, .390), (.052, .046, .058), .018); H.ell('head', (-.052, -.155, .392), (.056, .050, .060), .018)
H.ell(None, (.082, -.222, .405), (.024, .030, .034), .010, mode='cut'); H.ell(None, (-.020, -.226, .410), (.026, .030, .034), .010, mode='cut')
H.ell('head', (0, -.14, .20), (.20, .11, .15), .05)
mouth = lambda x: -.205 - .055 * np.abs(x / .2) ** 2.2 + .012 * np.sin(x * 14 + 1)      # its corners are drawn down
H.chain('head', [(x, mouth(x) + .024, .315 - 1.9 * x * x) for x in np.linspace(-.17, .17, 9)], [.022, .028, .032, .034, .036, .034, .032, .028, .022], .018)      # the upper lip
H.chain('jaw', [(-.235, -.06, .00), (-.205, -.24, .10), (-.115, -.335, .24), (0, -.350, .285), (.115, -.340, .24), (.205, -.24, .10), (.235, -.06, .00)], [.085, .095, .092, .095, .095, .098, .085], .06, seg=2)
H.ell('jaw', (0, -.29, .19), (.17, .09, .17), .06); H.ell('jaw', (.05, -.375, .30), (.055, .045, .050), .022); H.ell('jaw', (-.055, -.372, .302), (.050, .042, .048), .022)
H.chain('jaw', [(x, mouth(x) - .036, .352 - 2.1 * x * x) for x in np.linspace(-.18, .18, 9)], [.024, .034, .040, .043, .042, .044, .040, .034, .024], .020)      # the lower lip, outside the upper
H.ell('jaw', (.16, -.335, .06), (.10, .09, .13), .05); H.ell('jaw', (-.16, -.340, .06), (.11, .10, .13), .05); H.ell('neck', (0, -.33, -.02), (.20, .13, .22), .08)      # jowls and wattle
G.add('jaw', 'head', H.p((0, -.05, -.01)), .035)
gap = .006
def slit(X, Y, Z): return np.maximum(np.maximum(np.abs(Y - mouth(X)) - gap, np.abs(X) - .185 + .5 * np.maximum(0, .22 - Z)), .10 - Z)
H.put(None, slit, (-.20, -.32, .10), (.20, -.16, .48), .008, 'cut'); H.ell(None, (0, -.225, .19), (.135, .050, .125), .012, mode='cut')      # the slit, and the hollow behind it
EYES = [(1, (.108, .070, .298), .036), (-1, (-.100, .052, .296), .034)]
for sd, e, r in EYES: eye(H, G, sd, e, r, (12, -24) if sd > 0 else (6, -22), tilt=-12, k=.010, sock=1.55)
ear(H, G, 1, (.235, .055, -.02), (.90, .10, -.55), (.45, -.25, .80), .34, .21, torn=.55); ear(H, G, -1, (-.235, .045, -.02), (-.88, -.22, -.50), (-.45, -.20, .80), .30, .20, torn=.15)

# lines a life has drawn in it
for sd in (1, -1):
    x = lambda a, b, c: (a * sd, b, c)
    M.line(H.p([x(.150, .040, .32), x(.185, -.060, .30), x(.215, -.160, .24), x(.215, -.245, .18)]), .012, .016, .6); M.line(H.p([x(.060, -.09, .42), x(.120, -.135, .355), x(.185, -.215, .27), x(.205, -.29, .21)]), .014, .020, .7)      # from the nose past the mouth
    for i in range(3): M.line(H.p([x(.060 + .02 * i, .030 - .020 * i, .34), x(.110, .010 - .022 * i, .335), x(.170 + .01 * i, .015 - .018 * i, .28)]), .007, .008, .7)      # bags under the eyes
    for i in range(3): M.line(H.p([x(.165, .075 - .028 * i, .285), x(.205, .080 - .045 * i, .235), x(.245, .095 - .070 * i, .16)]), .007, .008, .6)
for i in range(4): M.line(H.p([(-.17 + .02 * i, .190 + .034 * i, .255 - .030 * i), (-.05, .172 + .036 * i, .300 - .032 * i), (.06, .180 + .038 * i, .300 - .034 * i), (.18 - .02 * i, .205 + .034 * i, .250 - .032 * i)]), .010, .011, .8)
for i in range(4): M.line(H.p([(-.050, .070 - .034 * i, .37 + .020 * i), (.008, .058 - .036 * i, .42 + .022 * i), (.066, .072 - .034 * i, .37 + .020 * i)]), .007, .008, .7)      # over the bridge
M.line(H.p([(-.012, .165, .34), (-.006, .125, .36), (.0, .085, .36)]), .010, .013, .6); M.line(H.p([(.024, .160, .34), (.020, .125, .36), (.014, .085, .36)]), .010, .013, .6)
for i in range(7): M.line(H.p([((i - 3) * .040, -.262 + .004 * abs(i - 3), .37 - .003 * (i - 3) ** 2), ((i - 3) * .044, -.300, .355 - .006 * (i - 3) ** 2)]), .006, .006, .5)
M.line([(-.62, 1.68, .55), (-.30, 1.64, .74), (.05, 1.62, .78), (.36, 1.66, .74), (.64, 1.72, .53)], .030, .035, .8); M.line([(-.60, 2.03, .44), (-.34, 1.98, .60), (-.08, 2.02, .60)], .022, .026, .7); M.line([(.60, 2.05, .44), (.36, 2.00, .60), (.10, 2.04, .60)], .022, .026, .7)

# ---------------------------------------------------------------- what is pressed in and painted
STONE, EARTH, PALE, RED, DARK = hx('77756c'), hx('6a5a48'), hx('9a9078'), hx('8a5044'), hx('2a211d'); MOSS, MOSS2, LICH, LICH2 = hx('5d6b2c'), hx('7f8a3c'), hx('a9ab8c'), hx('b07c3a')
NOSE = H.p((.03, -.16, .47)); HC = H.p((0, 0, .1))
def finish(name, q, g):
    P, N = q.p, q.n; x, y, z = P.T; sd = np.sign(x); ax = np.abs(x); head = np.exp(-(np.linalg.norm(P - HC, axis=1) / .42) ** 6); back = ss(.05, -.35, z + .10 * noise(x * 4, y * 4)) * ss(1.5, 2.2, y) * (1 - head); outer = ss(.80, 1.10, ax) * ss(-.2, .5, N[:, 0] * sd - N[:, 2] * .7); d = np.zeros(len(P)); dark = np.zeros(len(P))
    plate = np.clip(back + .75 * outer * ss(1.0, 1.6, y) + .55 * ss(2.6, 2.95, y) * (1 - head), 0, 1); ck, who = cracks(P, .30, .20, .45); ck2, w2 = cracks(P, .105, .22, .4, 5); d += plate * (.030 * (hash1(who) - .35) - .034 * ck) - .008 * ck2 * plate; dark = np.maximum(dark, plate * np.maximum(ck, .6 * ck2))      # the back cracks like a boulder
    knob = warts(P, .17, .03, .065, .35, 3); d += .030 * knob * plate; wa = warts(P, .075, .010, .022, .22, 8) * (1 - plate); d += .012 * wa
    if name == 'body':
        arm = ss(.85, 1.05, ax); lo = np.where(ax > .9, 1, 0); f = furrows(y * 1.0, x * 3 + z * 3, 11, seed=2) * (.5 + .5 * noise(x * 3, y * 3, z * 3)); belly = ss(.15, .40, z) * ss(1.25, 1.5, y) * ss(2.45, 2.2, y) * (1 - arm); d -= .012 * f * belly; dark = np.maximum(dark, .55 * f * belly)
        for J, r in ((EL, .24), (KN, .22), (WR, .20), (AN, .20)):
            w = np.exp(-(np.linalg.norm(P * V(1, 1, 1) * np.stack([sd, sd * 0 + 1, sd * 0 + 1], 1) - J, axis=1) / r) ** 2); f = furrows(y, x * 2 + z * 2, 24, seed=J[1]); d -= .016 * f * w; dark = np.maximum(dark, .8 * f * w)
        a = furrows(np.arctan2(z - .05, ax - 1.3) * .5, y * 1.3, 10, seed=4); w = arm * ss(.95, 1.2, y) * .8; d -= .009 * a * w; dark = np.maximum(dark, .35 * a * w); d += .018 * (fbm(x * 5, y * 5, z * 5) - .5)
    else: d += .004 * (fbm(x * 18, y * 18, z * 18) - .5)
    dd, k = M.press(P, g); d += dd; dark = np.maximum(dark, k); fine = furrows(y * 1.0 + .3 * noise(x * 9, z * 9), x * 8 + z * 8, 46, seed=1) * .5; d -= .003 * fine * (name != 'body'); q.p = P + N * d[:, None]; q.normals()
    # paint
    n1, n2, n3 = fbm(x * 2.1, y * 2.1, z * 2.1), fbm(x * 6 + 4, y * 6, z * 6), noise(x * 22, y * 22, z * 22); c = lerp(STONE, EARTH, ss(.35, .65, n1)[:, None]); c = lerp(c, PALE, (ss(.1, .6, z) * ss(1.2, 1.7, y) * ss(2.6, 2.3, y) * ss(.9, .6, ax) * .55)[:, None]); c = lerp(c, EARTH * .72, (ss(1.2, .55, y) * .55)[:, None]); c = c * (.86 + .28 * n2)[:, None] * (.95 + .10 * n3)[:, None]
    red = np.exp(-(np.linalg.norm(P - NOSE, axis=1) / .13) ** 2) * .85 + head * ss(.22, .32, np.abs((P - HC) @ H.R[:, 0])) * .45; red = np.maximum(red, .35 * ss(.62, .35, y) * ss(.9, 1.2, ax)); c = lerp(c, RED * (.8 + .4 * n2[:, None]), np.clip(red, 0, 1)[:, None])
    up = ss(.25, .75, N[:, 1] + .5 * (n2 - .5)); spot, sw = cells(P + .02 * n3[:, None], .16, 4)[0:3:2]; li = (spot < .035 + .05 * hash1(sw + 3)) * (hash1(sw) < .55); ring = li * ss(.02, .05, spot); c = lerp(c, np.where((hash1(sw + 9) < .3)[:, None], LICH2, LICH) * (.8 + .35 * ring)[:, None], (li * np.clip(plate + .25 * (y > 2.2) * (1 - head), 0, 1) * .85)[:, None])
    mo = np.clip(ss(.42, .62, n1 + .30 * (n2 - .5) + .10 * (dark > .3)) * up * ss(1.9, 2.5, y) * (1 - .9 * head) * ss(.35, .0, z), 0, 1); c = lerp(c, lerp(MOSS, MOSS2, ss(.35, .7, n3)[:, None]) * (.75 + .5 * n2)[:, None], mo[:, None]); q.p += q.n * (mo * (.006 + .012 * n3))[:, None]
    q.c = np.clip(c, 0, 1) * (1 - .62 * np.clip(dark, 0, 1))[:, None] * lerp(V(.46, .42, .46), V(1, 1, 1), ao(g, P, N)[:, None]); q.a = ao(g, P, N, (.08, .2), (.5, .4)); q.m = np.clip(.75 + .25 * plate - .5 * mo, 0, 1)
    inn = ((P - H.t) @ H.R)/H.s; wet = (np.abs(inn[:, 1] - mouth(inn[:, 0])) < .05) * (inn[:, 2] > .02) * (np.abs(inn[:, 0]) < .19) * head; lip = wet * ss(.045, .012, np.abs(inn[:, 1] - mouth(inn[:, 0]))); q.c = lerp(q.c, hx('5a2f2c') * (.55 + .6 * n2[:, None]), (lip * .7)[:, None]); deep = (wet > 0) & (g.at(P) < .02) & (inn[:, 2] < .30) & (inn[:, 2] > .06) & (np.abs(inn[:, 1] + .225) < .06) & (np.abs(inn[:, 0]) < .15); q.c[deep] = hx('2c0f10'); q.m = np.where(lip > .5, 3.0, q.m)
    q.normals(); q.n = unit(q.smooth_field(q.n, 1))
    return np.clip(.25 + 1.2 * np.clip(dark, 0, 1) + (.5 if name != 'body' else .15 * plate), 0, 1)

h0 = H.p((0, -.03, .08)); vox = 2.0 if QUICK else 1.0
regs = [('head', h0 - V(.50, .46, .46), h0 + V(.50, .46, .60), .0055 * vox, 46000)]
for s, sd in SIDES: w = HANDS[s].p((0, .36, -.02)); regs.append(('hand' + s, w - V(.36, .46, .42), w + V(.36, .34, .42), .0070 * vox, 11000))
for s, sd in SIDES: w = mir((.60, .16, .16), sd); regs.append(('foot' + s, w - V(.42, .20, .42), w + V(.42, .14, .56), .0085 * vox, 7000))
regs.append(('body', (-1.9, -.05, -1.2), (1.9, 3.4, 1.2), .0125 * vox, 52000))
SK = join(skin(C, regs, finish)); weigh(SK, C, G)

# ---------------------------------------------------------------- teeth, nails, eyes
EY = []; bits = nails_of(NAILS, G, hx('3a322c'), seed=2)
for sd, e, r in EYES: EY.append(eyeball(H, G, sd, e, r * .99, (sd * .10, -.10, 1), .60, .24, ('a08a5a', '8a5a18', '0c0806')))
BONE, ROOT = hx('c8b48a'), hx('6a4a2c')
for bone, at, way, bend, l, r, chip in [('jaw', (.118, -.262, .315), (.10, 1, .22), (.10, 0, -.10), .165, .024, 0), ('jaw', (-.122, -.262, .312), (-.22, 1, .25), (-.1, 0, 0), .085, .025, 1), ('jaw', (.060, -.252, .338), (.05, 1, .1), (0, 0, 0), .050, .017, .3), ('jaw', (-.045, -.252, .340), (-.1, 1, .1), (0, 0, 0), .058, .018, .5), ('jaw', (-.082, -.256, .330), (.2, 1, .1), (0, 0, 0), .045, .015, 0), ('head', (.085, -.190, .275), (.1, -1, .1), (0, 0, 0), .050, .015, .2), ('head', (-.070, -.188, .280), (-.1, -1, .05), (0, 0, 0), .045, .016, .6), ('head', (.015, -.185, .292), (0, -1, .05), (0, 0, 0), .042, .017, .8)]:
    t = tooth(H.p(at), H.d(way), H.d(bend), l * H.s, r * H.s, ROOT, BONE, chip=chip); t.w = G.one(bone, len(t.p)); bits.append(t)
meshes = {'skin': join([SK] + bits), 'eyes': join(EY)}
save(ARG[0], G, meshes)

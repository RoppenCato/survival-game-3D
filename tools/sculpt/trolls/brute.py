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
    if s == 'R': grip = H.p((0, .30, -.13)); G.add('prop', 'handR', grip, .05)      # what he holds
    B, n = foot(C, G, sd, mir(AN, sd), 24, {'long': .58, 'wide': .36, 'toes': [(.17, .085, -.70 * sd), (.14, .070, -.06 * sd), (.12, .062, .46 * sd), (.09, .052, .88 * sd)]}, M); NAILS += n

# ---------------------------------------------------------------- the head: hung forward, looking up from under its brow; everything in the face hangs
H = At(C, rx(10) @ ry(5) @ rz(3), G['head'], 1.16)
H.ell('head', (0, .10, .00), (.24, .20, .27), .10); H.ell('head', (.02, .19, -.08), (.17, .12, .20), .08); H.ell('head', (-.01, .00, .12), (.23, .18, .18), .08)
H.chain('head', [(-.255, .040, .13), (-.190, .112, .250), (-.080, .080, .338), (0, .056, .350), (.080, .086, .342), (.195, .138, .255), (.260, .060, .13)], [.045, .062, .060, .046, .062, .070, .046], .034, seg=2)      # the shelf of the brow, higher on his left
H.ell('head', (.105, .135, .270), (.085, .045, .060), .03, rz(10)); H.ell('head', (-.120, .118, .270), (.080, .042, .060), .03, rz(-12))
H.ell('head', (.178, -.085, .185), (.092, .125, .105), .055, rz(-10)); H.ell('head', (-.184, -.095, .185), (.098, .130, .105), .055, rz(10))      # cheeks that have slid down the bone
H.chain('head', [(.004, .080, .300), (.008, .015, .372), (.016, -.070, .440), (.030, -.150, .482), (.036, -.212, .474)], [.040, .046, .054, .076, .086], .034, seg=3)      # the nose: a root over the bridge, a burl at its end
H.ell('head', (.070, -.236, .490), (.042, .038, .040), .020); H.ell('head', (.108, -.176, .415), (.046, .048, .058), .020); H.ell('head', (-.044, -.182, .418), (.050, .052, .060), .020); H.ell('head', (.000, -.105, .482), (.032, .030, .030), .016); H.ell('head', (.040, -.060, .452), (.022, .020, .022), .012)
H.ell(None, (.092, -.240, .415), (.022, .034, .032), .010, mode='cut'); H.ell(None, (-.020, -.246, .420), (.025, .034, .032), .010, mode='cut')
H.ell('head', (0, -.17, .19), (.20, .13, .15), .05)
MW = .205; mouth = lambda x: -.268 - .135 * np.abs(x / .2) ** 1.7 + .010 * np.sin(x * 14 + 1) - .10 * np.maximum(x, 0) * 0      # its corners are drawn far down
H.chain('head', [(x, mouth(x) + .030, .325 - 2.5 * x * x) for x in np.linspace(-.19, .19, 9)], [.026, .032, .037, .038, .038, .037, .036, .032, .026], .022)      # the upper lip hangs
H.chain('jaw', [(-.235, -.12, .00), (-.225, -.32, .07), (-.140, -.445, .20), (0, -.475, .265), (.140, -.450, .20), (.225, -.32, .07), (.235, -.12, .00)], [.075, .100, .098, .092, .100, .104, .075], .07, seg=2)
H.ell('jaw', (0, -.39, .17), (.18, .11, .17), .06); H.ell('jaw', (.050, -.510, .290), (.052, .044, .046), .026); H.ell('jaw', (-.060, -.498, .295), (.046, .042, .044), .026)
H.chain('jaw', [(x, mouth(x) - .040, .362 - 2.6 * x * x) for x in np.linspace(-.19, .19, 9)], [.024, .034, .040, .046, .038, .047, .041, .036, .024], .022)      # the lower lip, outside the upper
for sd in (1, -1): H.ell('jaw', (sd * .218, -.395, .125), (.070, .115, .085), .045, rz(sd * 8)); H.ell('jaw', (sd * .17, -.46, .02), (.11, .11, .13), .05)      # jowls: they hang past the corners of the mouth
H.ell('neck', (0, -.42, -.05), (.21, .15, .22), .08)
G.add('jaw', 'head', H.p((0, -.06, -.01)), .035)
gap = .006
def slit(X, Y, Z): return np.maximum(np.maximum(np.abs(Y - mouth(X)) - gap, np.abs(X) - MW + .5 * np.maximum(0, .20 - Z)), .08 - Z)
H.put(None, slit, (-.23, -.46, .08), (.23, -.22, .44), .008, 'cut'); H.ell(None, (0, -.300, .185), (.140, .055, .130), .012, mode='cut')      # the slit, and the hollow behind it
EYES = [(1, (.094, .012, .274), .030), (-1, (-.088, -.002, .276), .028)]
for sd, e, r in EYES: eye(H, G, sd, e, r, (3, -20) if sd > 0 else (-2, -18), tilt=-22, k=.010, sock=1.75)
ear(H, G, 1, (.235, .035, -.03), (.90, -.12, -.55), (.45, -.25, .80), .36, .20, torn=.55); ear(H, G, -1, (-.235, .025, -.03), (-.86, -.36, -.50), (-.45, -.20, .80), .32, .19, torn=.15)

# lines a life has drawn in it
for sd in (1, -1):
    x = lambda a, b, c: (a * sd, b, c)
    M.line(H.p([x(.066, -.060, .40), x(.130, -.130, .345), x(.200, -.260, .25), x(.225, -.400, .19), x(.205, -.480, .16)]), .013, .022, .8)      # from the nose down outside the mouth: nothing in him turns up
    M.line(H.p([x(.150, .010, .30), x(.205, -.070, .26), x(.250, -.180, .15), x(.262, -.290, .08)]), .011, .015, .6)
    for i in range(3): M.line(H.p([x(.055 + .02 * i, .008 - .020 * i, .34), x(.105, -.022 - .024 * i, .335), x(.165 + .01 * i, -.016 - .026 * i, .28)]), .007, .008, .7)      # bags under the eyes
    for i in range(3): M.line(H.p([x(.160, .050 - .028 * i, .285), x(.205, .040 - .045 * i, .235), x(.245, .030 - .070 * i, .16)]), .006, .007, .6)
    for i in range(4): M.line(H.p([x(.045 + .035 * i, .150 - .008 * abs(i - 1), .40), x(.050 + .036 * i, .105, .42), x(.060 + .036 * i, .062, .40)]), .006, .006, .5)      # down over the brow
for i in range(4): M.line(H.p([(-.17 + .02 * i, .182 + .034 * i, .245 - .030 * i), (-.05, .150 + .036 * i, .300 - .032 * i), (.05, .176 + .038 * i, .300 - .034 * i), (.18 - .02 * i, .197 + .034 * i, .240 - .032 * i)]), .008, .008, .7)
for i in range(4): M.line(H.p([(-.050, .062 - .034 * i, .37 + .020 * i), (.008, .050 - .036 * i, .42 + .022 * i), (.066, .064 - .034 * i, .37 + .020 * i)]), .007, .008, .7)      # over the bridge
M.line(H.p([(-.012, .165, .34), (-.006, .125, .36), (.0, .075, .36)]), .010, .014, .6); M.line(H.p([(.026, .160, .34), (.022, .125, .36), (.014, .075, .36)]), .010, .014, .6)
for i in range(9): x = (i - 4) * .042; M.line(H.p([(x, mouth(x) - .012, .40 - 2.4 * x * x), (x * 1.06, mouth(x) - .070, .37 - 2.4 * x * x)]), .005, .006, .5)      # a mouth that has been shut for long
for i in range(5): x = (i - 2) * .060; M.line(H.p([(x - .02, -.43 - .02 * abs(i - 2), .34), (x, -.455, .345), (x + .025, -.44 + .01 * i, .33)]), .007, .007, .5)
for sd, y0, l in ((1, 1.70, .62), (-1, 1.64, .58)): M.line([(sd * l, y0 + .10, .50), (sd * .42, y0 + .02, .70), (sd * .14, y0 - .035 * (sd > 0), .78)], .030, .030, .6, .7)
M.line([(-.62, 2.06, .42), (-.40, 1.99, .58), (-.16, 2.05, .62)], .024, .026, .6, .7); M.line([(.60, 2.02, .44), (.36, 1.95, .60), (.12, 2.02, .62)], .024, .026, .6, .7); M.line([(.02, 2.36, .56), (-.02, 2.10, .60), (.03, 1.90, .68)], .030, .020, .4, .5)
SCARS = [[(.18, 2.36, .60), (.34, 2.18, .62), (.40, 1.96, .60)], [(.27, 2.37, .60), (.43, 2.20, .60), (.50, 2.02, .56)], [(-1.36, 1.62, .26), (-1.30, 1.42, .32), (-1.38, 1.24, .32)]]      # a bear's, and older ones
for L in SCARS: M.line(L, .013, .010, 1.4, .25)

# ---------------------------------------------------------------- what is pressed in and painted
STONE, EARTH, PALE, RED, DARK = hx('77756c'), hx('6a5a48'), hx('9a9078'), hx('8a5044'), hx('2a211d'); MOSS, MOSS2, LICH, LICH2 = hx('5d6b2c'), hx('7f8a3c'), hx('a9ab8c'), hx('b07c3a')
NOSE = H.p((.03, -.20, .47)); HC = H.p((0, 0, .1))
M.settle(C); WHOLE = C.field((-2.1, -.1, -1.4), (2.1, 3.6, 1.4), .02)
def finish(name, q, g):
    P, N = q.p, q.n; x, y, z = P.T; sd = np.sign(x); ax = np.abs(x); head = np.exp(-(np.linalg.norm(P - HC, axis=1) / .42) ** 6); back = ss(.05, -.35, z + .10 * noise(x * 4, y * 4)) * ss(1.5, 2.2, y) * (1 - head); outer = ss(.80, 1.10, ax) * ss(-.2, .5, N[:, 0] * sd - N[:, 2] * .7); d = np.zeros(len(P)); dark = np.zeros(len(P))
    plate = np.clip(back + .75 * outer * ss(1.0, 1.6, y) + .55 * ss(2.6, 2.95, y) * (1 - head), 0, 1); ck, who = cracks(P, .30, .20, .45); ck2, w2 = cracks(P, .105, .22, .4, 5); d += plate * (.030 * (hash1(who) - .35) - .034 * ck) - .008 * ck2 * plate; dark = np.maximum(dark, plate * np.maximum(ck, .6 * ck2))      # the back cracks like a boulder
    knob = warts(P, .17, .03, .065, .35, 3); d += .030 * knob * plate; wa = warts(P, .075, .010, .022, .22, 8) * (1 - plate); d += .012 * wa
    hands = sum(np.exp(-(np.linalg.norm(P - HANDS[q_].p((0, .20, 0)), axis=1) / .36) ** 8) for q_ in 'LR'); bod = np.clip(1 - head - hands - ss(.26, .16, y), 0, 1)      # how much a place is of the body: the same in every region, so no seam shows
    if True:
        arm = ss(.85, 1.05, ax); lo = np.where(ax > .9, 1, 0); f = furrows(y * 1.0, x * 3 + z * 3, 9, seed=2) * (.3 + .7 * noise(x * 3, y * 3, z * 3)); belly = ss(.15, .40, z) * ss(1.25, 1.5, y) * ss(2.45, 2.2, y) * (1 - arm); d -= .010 * f * belly * bod; dark = np.maximum(dark, .4 * f * belly * bod)
        for J, r in ((EL, .24), (KN, .22), (WR, .20), (AN, .20)):
            w = np.exp(-(np.linalg.norm(P * V(1, 1, 1) * np.stack([sd, sd * 0 + 1, sd * 0 + 1], 1) - J, axis=1) / r) ** 2); f = furrows(y, x * 2 + z * 2, 24, seed=J[1]); d -= .016 * f * w; dark = np.maximum(dark, .8 * f * w)
        a = furrows(np.arctan2(z - .05, ax - 1.3) * .5, y * 1.3, 10, seed=4); w = arm * ss(.95, 1.2, y) * .8 * bod; d -= .009 * a * w; dark = np.maximum(dark, .35 * a * w); d += (.022 * (fbm(x * 5, y * 5, z * 5) - .5) + .010 * (noise(x * 11, y * 11, z * 11) - .5)) * bod + .004 * (fbm(x * 18, y * 18, z * 18) - .5) * (1 - bod)
    dd, k = M.press(P); d += dd; dark = np.maximum(dark, k); fine = furrows(y * 1.0 + .3 * noise(x * 9, z * 9), x * 8 + z * 8, 46, seed=1) * .5; d -= .003 * fine * (1 - bod); q.p = P + N * d[:, None]; q.normals()
    # paint
    n1, n2, n3 = fbm(x * 2.1, y * 2.1, z * 2.1), fbm(x * 6 + 4, y * 6, z * 6), noise(x * 22, y * 22, z * 22); c = lerp(STONE, EARTH, ss(.35, .65, n1)[:, None]); c = lerp(c, PALE, (ss(.1, .6, z) * ss(1.2, 1.7, y) * ss(2.6, 2.3, y) * ss(.9, .6, ax) * .55)[:, None]); c = lerp(c, EARTH * .72, (ss(1.2, .55, y) * .55)[:, None]); wash = ss(.5, .75, fbm(x * 1.3 + 9, y * .7, z * 1.3)); c = lerp(c, hx('4f4a40'), (wash * .5 * (1 - head))[:, None]); drip = ss(.55, .8, noise(np.arctan2(x, z) * 9, y * .8, 3)) * ss(2.9, 1.6, y); c = c * (1 - .16 * drip)[:, None]; c = c * (.86 + .28 * n2)[:, None] * (.95 + .10 * n3)[:, None]
    red = np.exp(-(np.linalg.norm(P - NOSE, axis=1) / .13) ** 2) * .85 + head * ss(.22, .32, np.abs((P - HC) @ H.R[:, 0])) * .45; red = np.maximum(red, .35 * ss(.62, .35, y) * ss(.9, 1.2, ax)); c = lerp(c, RED * (.8 + .4 * n2[:, None]), np.clip(red, 0, 1)[:, None])
    up = ss(.25, .75, N[:, 1] + .5 * (n2 - .5)); spot, sw = cells(P + .02 * n3[:, None], .16, 4)[0:3:2]; li = (spot < .035 + .05 * hash1(sw + 3)) * (hash1(sw) < .55); ring = li * ss(.02, .05, spot); c = lerp(c, np.where((hash1(sw + 9) < .3)[:, None], LICH2, LICH) * (.8 + .35 * ring)[:, None], (li * np.clip(plate + .25 * (y > 2.2) * (1 - head), 0, 1) * .85)[:, None])
    mo = np.clip(ss(.42, .62, n1 + .30 * (n2 - .5) + .10 * (dark > .3)) * up * ss(1.9, 2.5, y) * (1 - .9 * head) * ss(.35, .0, z), 0, 1); c = lerp(c, lerp(MOSS, MOSS2, ss(.35, .7, n3)[:, None]) * (.75 + .5 * n2)[:, None], mo[:, None]); q.p += q.n * (mo * (.006 + .012 * n3))[:, None]
    q.c = np.clip(c, 0, 1) * (1 - .62 * np.clip(dark, 0, 1))[:, None] * lerp(V(.46, .42, .46), V(1, 1, 1), ao(g, P, N, whole=WHOLE)[:, None]); q.a = ao(g, P, N, (.08, .2), (.5, .4), WHOLE); q.m = np.clip(.75 + .25 * plate - .5 * mo, 0, 1)
    inn = ((P - H.t) @ H.R)/H.s; wet = (np.abs(inn[:, 1] - mouth(inn[:, 0])) < .05) * (inn[:, 2] > .02) * (np.abs(inn[:, 0]) < .21) * head; lip = wet * ss(.045, .012, np.abs(inn[:, 1] - mouth(inn[:, 0]))); q.c = lerp(q.c, hx('5a2f2c') * (.55 + .6 * n2[:, None]), (lip * .7)[:, None]); deep = (wet > 0) & (g.at(P) < .02) & (inn[:, 2] < .30) & (inn[:, 2] > .06) & (np.abs(inn[:, 1] + .30) < .075) & (np.abs(inn[:, 0]) < .15); q.c[deep] = hx('2c0f10'); q.m = np.where(lip > .5, 3.0, q.m)
    q.normals(); q.n = unit(q.smooth_field(q.n, 1))

h0 = H.p((0, -.03, .08)); vox = 2.0 if QUICK else 1.0
regs = [('head', h0 - V(.50, .62, .46), h0 + V(.50, .44, .60), .0055 * vox, 34000)]
for s, sd in SIDES: w = HANDS[s].p((0, .36, -.02)); regs.append(('hand' + s, w - V(.36, .46, .42), w + V(.36, .34, .42), .0070 * vox, 9000))
for s, sd in SIDES: w = mir((.60, .16, .16), sd); regs.append(('foot' + s, w - V(.42, .20, .42), w + V(.42, .14, .56), .0085 * vox, 5500))
regs.append(('body', (-1.9, -.05, -1.2), (1.9, 3.4, 1.2), .0125 * vox, 46000))
SK = join(skin(C, regs, finish)); weigh(SK, C, G)

# ---------------------------------------------------------------- teeth, nails, eyes
EY = []; bits = nails_of(NAILS, G, hx('3a322c'), seed=2)
for sd, e, r in EYES: EY.append(eyeball(H, G, sd, e, r * .99, (sd * .10, -.10, 1), 1.15, .30, ('8a7448', '7a5a22', '0a0605')))
BONE, ROOT = hx('bfa97c'), hx('5f4126')
my = lambda x, up: mouth(x) - .012 + up
for bone, x, z, way, bend, l, r, chip in [('jaw', .150, .300, (.16, 1, .20), (.12, 0, -.10), .190, .026, 0), ('jaw', -.150, .298, (-.26, 1, .22), (-.1, 0, 0), .105, .028, 1), ('jaw', .098, .330, (.05, 1, .1), (0, 0, 0), .055, .018, .3), ('jaw', -.105, .325, (-.1, 1, .1), (0, 0, 0), .062, .019, .5), ('jaw', -.060, .335, (.2, 1, .1), (0, 0, 0), .040, .016, .1), ('jaw', .030, .340, (-.1, 1, .1), (0, 0, 0), .045, .017, .9)]:
    t = tooth(H.p((x, my(x, 0), z)), H.d(way), H.d(bend), l * H.s, r * H.s, ROOT, BONE, chip=chip); t.w = G.one(bone, len(t.p)); bits.append(t)
for x, z, l, r, chip in [(.120, .285, .050, .016, .2), (-.110, .285, .045, .017, .6), (.055, .305, .040, .018, .8), (-.020, .308, .046, .017, .3)]:
    t = tooth(H.p((x, mouth(x) + .016, z)), H.d((.1 * x, -1, .06)), H.d((0, 0, 0)), l * H.s, r * H.s, ROOT, BONE, chip=chip); t.w = G.one('head', len(t.p)); bits.append(t)

# ---------------------------------------------------------------- what he has about him: a rope of roots, raw hides, bones he liked
R0 = np.random.RandomState(4); belt = round_him(WHOLE, 1.475, 22, out=.022); belt[:, 1] += -.13 * unit(belt * V(1, 0, 1))[:, 2] + .012 * np.sin(np.arange(22) * 2.1)
GEAR = []; HIDE1, HIDE2, HIDE3, ROPE = hx('4a3524'), hx('6d5338'), hx('3b332b'), hx('6b5a3c')
def lay(a0, a1, n, long, col, seed, out=.03, fur=None, rag=.35):
    A = np.linspace(a0, a1, n) / 360 * 22; top = np.stack([np.interp(A, np.arange(-22, 45), np.tile(belt[:, j], 4)[:67]) for j in range(3)], 1); q = hanging(WHOLE, top, long, 13, out, rag, seed, .05, col, thick=.012); ang = np.sin(np.arctan2(q.p[:, 0], q.p[:, 2])); w = G.one('hips', len(q.p)); k = q.u * .55
    for s, sd in SIDES: t = k * ss(-.15, .5, ang * sd); w[:, G.i('thi' + s)] += t; w[:, G.i('hips')] -= t
    q.w = w; GEAR.append(q); return q
apron = lay(-38, 40, 15, .74, HIDE1, 3); back_ = lay(112, 252, 21, .92, HIDE3, 7); side1 = lay(28, 112, 13, .44, HIDE2, 5, .045); side2 = lay(-108, -26, 13, .52, HIDE3 * 1.15, 9, .045)
for k in range(2): r = rope(belt + V(0, .028 * k - .01, 0) + (unit(belt * V(1, 0, 1)) * .026), .021, ROPE * (.9 + .2 * k), 30, 6); r.w = G.one('hips', len(r.p)); GEAR.append(r)
def bone_(at, way, l, r, on):
    way = unit(way); q = [tube([at, at + way * l * .5 + V(.01, 0, .01), at + way * l], [r, r * .7, r], 7, 6, BONE * .92, m=3)]
    for e, k in ((at, -1), (at + way * l, 1)):
        for h in (-1, 1): q.append(ball(e + np.cross(way, V(0, 0, 1)) * r * .9 * h + way * k * r * .4, r * 1.35, BONE, 7))
    for x in q: x.m[:] = 3; x.w = G.one(on, len(x.p))
    GEAR.extend(q)
def skull(at, look, s, on, long=1.0):
    """a beast's skull: brain case, muzzle, sockets, a few teeth"""
    c = Clay(); a = At(c, frame(unit(np.cross(look, np.cross(V(0, 1, 0), look))), look), at, s); a.ell('x', (0, .1, -.1), (.42, .36, .5), .1); a.ell('x', (0, -.05, .55 * long), (.22, .20, .60 * long), .15); a.ell('x', (.32, .02, .15), (.16, .08, .22), .08); a.ell('x', (-.32, .02, .15), (.16, .08, .22), .08)
    for sd in (1, -1): a.ell(None, (.25 * sd, .12, .28), (.13, .13, .16), .03, mode='cut')
    a.ell(None, (0, .05, 1.1 * long), (.10, .10, .2), .03, mode='cut'); g = c.field(np.array(at) - 1.4 * s * long, np.array(at) + 1.4 * s * long, s * .075); q = g.mesh(); q.normals(); d = ao(g, q.p, q.n, (.12 * s, .3 * s, .6 * s)); q = q.thin(900); q.c = BONE * (.45 + .6 * ao(g, q.p, q.n, (.12 * s, .3 * s, .6 * s)))[:, None]; q.m[:] = 3; q.w = G.one(on, len(q.p)); GEAR.append(q)
fr = belt + unit(belt * V(1, 0, 1)) * .06
skull(fr[2] - V(0, .16, 0), unit(V(.5, -.25, 1)), .105, 'hips', 1.0); skull(fr[20] - V(0, .13, -.01), unit(V(-.5, -.3, 1)), .078, 'hips', 1.3)
for i, l in ((3, .30), (4, .22), (19, .27), (21, .20), (1, .16)): bone_(fr[i] - V(0, .02, 0), V(.05 * (i % 3 - 1), -1, .02), l, .019 + .004 * (i % 3), 'hips')

# ---------------------------------------------------------------- hair: a mane that hides the neck, forearms like a bear's shanks, moss in it
OLD, FOX, GREY = hx('3a2f27'), hx('674d36'), hx('857d69'); P, N = SK.p, SK.n; x, y, z = P.T; inn = H.inv(P); hd = np.exp(-(np.linalg.norm(P - HC, axis=1) / .50) ** 6); HAIR = []
def fur(dens, gap, way, long, wide, col, seed, tip=.35, **o):
    p, n, i = sow(SK, np.where(dens < .22, 0, np.clip(dens, 0, 1)), gap, seed)
    if not len(p): return
    f = lambda v: v(p, n) if callable(v) else v; h = hang_hair(p, n, unit(f(way)), WHOLE, f(long), f(wide), f(col), seed=seed, **o); hair_goes(h, SK, C, G, tip); HAIR.append(h)
hue = lambda p, n: lerp(lerp(OLD, FOX, ss(.35, .7, fbm(p[:, 0] * 3, p[:, 1] * 3, p[:, 2] * 3))[:, None]), GREY, (.75 * ss(.55, .8, fbm(p[:, 0] * 5 + 3, p[:, 1] * 2, p[:, 2] * 5)))[:, None])
face = (np.abs(inn[:, 0]) < .245) * (inn[:, 2] > .06 - .10 * (inn[:, 1] > .10)) * (inn[:, 1] < .235)
crown = hd * (1 - face) * (inn[:, 1] > -.10) * (g_ := 1.0); nape = ss(2.45, 2.70, y) * ss(.85, .55, np.abs(x)) * ss(.55, .35, z) * (1 - hd) * ss(-.75, -.45, z)
fur(crown, .050, lambda p, n: np.stack([np.sign(p[:, 0]) * .75, p[:, 1] * 0 - .35, p[:, 0] * 0 - .30], 1), lambda p, n: .46 + .22 * hash1((p[:, 0] * 911).astype(int)), .085, hue, 11, .25, fall=.8, off=.016, lift=.5, curl=.16, seg=7)
fur(nape, .075, lambda p, n: np.stack([np.sign(p[:, 0]) * .8, p[:, 1] * 0 - .5, .35 - .5 * (p[:, 2] < 0)], 1), .52, .10, hue, 12, .3, fall=.7, off=.018, lift=.40, curl=.16, seg=7)
fur(ss(2.1, 2.5, y) * ss(-.15, -.4, z) * (1 - hd) * .55, .095, lambda p, n: np.stack([p[:, 0] * .5, p[:, 1] * 0 - 1, p[:, 0] * 0 - .2], 1), .36, .10, hue, 13, .3, fall=.8, off=.014, curl=.16)
fur(ss(.95, 1.1, np.abs(x)) * ss(.78, 1.0, y) * ss(1.9, 1.6, y) * ss(-.45, .25, N[:, 0] * np.sign(x) - N[:, 2] * .8), .058, lambda p, n: np.stack([np.sign(p[:, 0]) * .15, p[:, 1] * 0 - 1, p[:, 0] * 0 - .35], 1), .34, .080, hue, 14, .25, fall=.7, off=.012, lift=.30)
fur(ss(.70, .95, np.abs(x)) * ss(1.7, 2.0, y) * ss(-.2, .4, N[:, 0] * np.sign(x) - N[:, 2] * .5) * .8, .085, lambda p, n: np.stack([np.sign(p[:, 0]) * .2, p[:, 1] * 0 - 1, p[:, 0] * 0 - .15], 1), .34, .09, hue, 15, .3, fall=.7, off=.012, lift=.3)
fur(ss(.95, .75, y) * ss(.24, .36, y) * ss(.9, .8, np.abs(x)) * ss(-.5, .4, -N[:, 2] + .6 * N[:, 0] * np.sign(x)) , .060, lambda p, n: np.stack([np.sign(p[:, 0]) * .1, p[:, 1] * 0 - 1, p[:, 0] * 0 - .2], 1), .24, .07, hue, 16, .2, fall=.8, off=.01)
chest_ = np.exp(-((x / .30) ** 2 + ((y - 2.22) / .24) ** 2)) * ss(.2, .4, z) * (1 - hd) * ss(2.36, 2.30, y); fur(chest_, .042, (0, -1, .15), .17, .035, hue, 17, .3, fall=.8, off=.01); fur(np.exp(-((x / .10) ** 2 + ((y - 1.72) / .25) ** 2)) * ss(.3, .5, z), .045, (0, -1, .1), .12, .03, hue, 18, .3, fall=.8, off=.008)
beard = np.exp(-((np.abs(inn[:, 0]) - .235) / .055) ** 2) * ss(-.02, -.14, inn[:, 1]) * ss(-.14, .02, inn[:, 2]) * ss(.27, .17, inn[:, 2]); chin = ss(-.44, -.50, inn[:, 1]) * ss(.0, .10, inn[:, 2]) * hd; nose = np.exp(-(np.linalg.norm((inn - V(.03, -.17, .47)) / V(.15, .16, .17), axis=1)) ** 6); beard = beard * (1 - nose); chin = chin * (1 - nose)
fur(beard * hd, .040, lambda p, n: np.stack([np.sign(p[:, 0]) * .35, p[:, 1] * 0 - 1, p[:, 0] * 0 + .05], 1), .36, .07, hue, 19, .2, fall=.8, off=.012, lift=.35, seg=7); fur(chin, .030, (0, -1, .1), .26, .040, hue, 20, .1, fall=.8, off=.012, lift=.3)
brow = np.exp(-((inn[:, 1] - .115 - .02 * (inn[:, 0] > 0)) / .030) ** 2) * ss(.24, .20, np.abs(inn[:, 0])) * ss(.035, .055, np.abs(inn[:, 0])) * (inn[:, 2] > .22); fur(brow, .021, lambda p, n: np.stack([np.sign(p[:, 0]) * .7, p[:, 1] * 0 - .25, p[:, 0] * 0 + .75], 1), .125, .030, lambda p, n: hue(p, n) * .8, 21, 0, fall=.8, off=.006, lift=.7, curl=.22)
fur(np.exp(-(np.linalg.norm(P - (H.p((.30, .03, -.06))), axis=1) / .10) ** 2) + np.exp(-(np.linalg.norm(P - (H.p((-.30, .02, -.06))), axis=1) / .10) ** 2), .035, lambda p, n: np.stack([np.sign(p[:, 0]) * .8, p[:, 1] * 0 - .5, p[:, 0] * 0 + .5], 1), .14, .035, hue, 22, 0, fall=.6, off=.006, lift=.8)
wool = sow(Net_ := join([apron, back_, side1, side2]), np.ones(sum(len(q.p) for q in (apron, back_, side1, side2))), .085, 23); hl = Net(np.zeros((0, 3)), np.zeros((0, 3), int))
out_ = (wool[1] * unit(wool[0] * V(1, 0, 1))).sum(1) > .2; hh = hang_hair(wool[0][out_], wool[1][out_], (0, -1, 0), WHOLE, .15, .085, Net_.c[wool[2][out_]] * 1.15, seed=23, seg=4, fall=.8, off=.05, lift=.25, curl=.2); r_ = Net(hh.root, np.zeros((0, 3), int)); borrow(r_, Net_); hh.w = r_.w; HAIR.append(hh)
hair = join(HAIR)
w_ = weigh  # (the weights of the hair are its own)

# ---------------------------------------------------------------- the club: a young pine torn up with its root, stones still held in it. It lies in his right hand (the bone `prop`)
K = Clay(); HR = HANDS['R']; ax_ = unit(V(.10, .06, 1)); up_ = unit(np.cross(np.cross(ax_, V(0, 1, 0)), ax_)); B_ = At(K, frame(ax_, up_), grip)      # y runs out along the club, to the front
B_.chain('prop', [(0, -.62, .03), (.01, -.25, 0), (0, .10, .0), (.02, .60, -.02), (0, 1.05, .02), (.03, 1.45, 0)], [.070, .066, .070, .088, .115, .150], .03, seg=3); B_.ell('prop', (.02, 1.66, 0), (.235, .27, .225), .08); B_.ell('prop', (.13, 1.50, .10), (.13, .15, .12), .05); B_.ell('prop', (-.12, 1.72, -.10), (.15, .15, .15), .05)
R1 = np.random.RandomState(9)
for i in range(11):
    a = i * 2.4 + R1.rand(); d = V(math.cos(a), .25 + .7 * R1.rand(), math.sin(a)); p0 = V(.02, 1.55 + .22 * R1.rand(), 0) + unit(d * V(1, 0, 1)) * .13; l = .16 + .24 * R1.rand(); q1 = p0 + unit(d) * l * .5; q2 = q1 + unit(d + V(R1.rand() - .5, R1.rand() - .3, R1.rand() - .5) * 1.4) * l * .6; B_.chain('prop', [p0, q1, q2], [.062, .040, .014], .03, seg=2)
for a, y0, l in ((.4, .75, .15), (2.6, 1.02, .20), (4.4, .45, .10)): d = V(math.cos(a), .55, math.sin(a)); B_.limb('prop', (0, y0, 0), d * l + V(0, y0, 0), .036, .018, .02)
lo, hi = B_.p([(x_, y_, z_) for x_ in (-.55, .55) for y_ in (-.75, 2.15) for z_ in (-.55, .55)]).min(0), B_.p([(x_, y_, z_) for x_ in (-.55, .55) for y_ in (-.75, 2.15) for z_ in (-.55, .55)]).max(0); kg = K.field(lo, hi, .012 * min(vox, 1.4)); kn = kg.mesh(); kn.normals(); q = B_.inv(kn.p); an = np.arctan2(q[:, 0], q[:, 2]); bark = furrows(an * .9 + .25 * noise(q[:, 1] * 6, an, 1), q[:, 1] * 2.2, 5.5, seed=3); kd_ = ao(kg, kn.p, kn.n, (.03, .08, .16)); kn.p = kn.p + kn.n * (.010 * (fbm(*(q * 14).T) - .5) - .016 * bark)[:, None]; kn.normals(); bare = ss(.45, .6, fbm(q[:, 0] * 4, q[:, 1] * 2.5, q[:, 2] * 4 + 3)) * ss(1.5, .2, q[:, 1]) + ss(.25, .0, np.abs(q[:, 1])); kn.c = lerp(hx('4a3a2c'), hx('9a7a52'), np.clip(bare, 0, 1)[:, None] * .7) * (.75 + .5 * noise(*(q * 30).T))[:, None] * (1 - .65 * bark)[:, None] * (.35 + .65 * kd_)[:, None]; earth = ss(1.45, 1.65, q[:, 1]) * ss(.4, .6, fbm(*(q * 7).T)); kn.c = lerp(kn.c, hx('3c2f24'), earth[:, None] * .8); kn.m[:] = .5; kn.a = kd_; kn = kn.thin(6500); kn.w = G.one('prop', len(kn.p)); GEAR.append(kn)
for i in range(5):
    a = i * 1.9; c_ = B_.p((math.cos(a) * .20, 1.60 + .14 * (i % 3 - 1), math.sin(a) * .20)); st = ball(c_, V(.075, .060, .068) * (.8 + .5 * R1.rand()), hx('7d7c76') * (.8 + .3 * R1.rand()), 8, R=frame(R1.rand(3) - .5, R1.rand(3) - .5)); st.p += st.n * (.014 * (noise(*(st.p * 22).T) - .5))[:, None]; st.normals(); st.m[:] = .4; st.w = G.one('prop', len(st.p)); GEAR.append(st)

meshes = {'skin': join([SK] + bits), 'eyes': join(EY), 'hair': hair, 'gear': join(GEAR)}
save(ARG[0], G, meshes)

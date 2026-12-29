"""The tussar, the friendly family under the mountain: heavy noses, big ears, cows' tails; clothes of their own wool with wooden clasps, copper they have hammered themselves. Shy, tidy, dignified. One body told five ways:
stokk (the father, 2.3 m), mosa (the mother, the least one asleep on her hip), kvist (the young one, all arms and legs), grastein (the old one, who has sat so long that moss grows on him), harung (a troll child).
blender -b --factory-startup -P tussar.py -- <out.glb> <who> [quick]"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from parts import *
ARG = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else ['tussar.glb', 'stokk']; QUICK = 'quick' in ARG; WHO = ARG[1]
O = dict(big=1.0, thick=1.0, belly=1.0, bent=0.0, head=.86, hands=1.0, hem=.50, nose=(1.0, 1.0), brow=1.0, chin=1.0, cheek=1.0, eyes=.0215, open=(13, -14), smile=.006, old=0.0, wool='6f5842', wool2='54432f', band='8e4032', skin=('927d69', 'ab957d', 'a9634f'), hair=('5a3c26', '8a5a34'), beard=0, tusk=1, cloth=0, moss=0, sleeve=.62, iris=('8a5a2a', '6a4018'))
O.update(dict(
    stokk=dict(belly=1.08, beard=1),
    mosa=dict(big=.93, thick=.92, belly=1.0, head=.86, hem=.13, nose=(.86, .90), brow=.7, chin=.85, cheek=1.12, eyes=.0230, open=(15, -13), wool='7f4a38', wool2='5d3428', band='c0a368', skin=('9a8471', 'b59d85', 'b06c58'), hair=('6b4526', 'a5713c'), tusk=0, cloth=1, sleeve=.80, iris=('7a6a34', '4a4420')),
    kvist=dict(big=.78, thick=.70, belly=.72, head=1.02, hands=1.08, hem=.66, nose=(.92, .84), brow=.6, chin=.8, cheek=.8, eyes=.0260, open=(21, -17), smile=.010, wool='6d7350', wool2='4c5238', band='b08a4a', skin=('9c8a75', 'b8a58c', 'b2705a'), hair=('8a5a2c', 'c08a48'), tusk=1, sleeve=.50, iris=('7f8a4a', '4c5a2a')),
    grastein=dict(big=.95, thick=.96, belly=1.0, bent=1.0, head=.94, hands=1.10, hem=.20, nose=(1.22, 1.14), brow=1.6, chin=1.15, cheek=.9, eyes=.0200, open=(5, -8), smile=.004, old=1.0, wool='6d6a5c', wool2='4e4c42', band='6a6d4a', skin=('807b70', '9a9486', '94675a'), hair=('8d8b7c', 'c4c1b0'), beard=2, tusk=0, moss=1, sleeve=.80, iris=('8a8a78', '5a5a4a')),
    harung=dict(big=.50, thick=.80, belly=1.15, head=1.30, hands=1.05, hem=.62, nose=(.70, .84), brow=.35, chin=.7, cheek=1.2, eyes=.0290, open=(24, -18), smile=.008, wool='8a7a5c', wool2='6a5c42', band='8e4032', skin=('a08d78', 'bba991', 'ba7862'), hair=('a87a44', 'd0a86a'), tusk=0, sleeve=.60, iris=('6a5a2a', '3f3416')))[WHO])
o = type('O', (), O); T, B0 = o.thick, o.bent
C, G, M, W = Clay(), Rig(), Marks(), Clay()      # W: his clothes
SPINE = [V(0, 1.02, -.03), V(0, 1.21, -.05 - .04 * B0), V(0, 1.42 - .03 * B0, -.07 - .04 * B0), V(0, 1.62 - .10 * B0, -.04 + .05 * B0), V(0, 1.80 - .19 * B0, .07 + .17 * B0), V(0, 1.86 - .22 * B0, .19 + .24 * B0)]
for n, p, q, s in zip(['hips', 'spine1', 'spine2', 'chest', 'neck', 'head'], [None, 'hips', 'spine1', 'spine2', 'chest', 'neck'], SPINE, [.08, .08, .08, .07, .05, .035]): G.add(n, p, q, s)
ch = SPINE[3]; SH, EL, WR = ch + V(.30 * (.5 + .5 * T), .08, .03), ch + V(.44 * (.45 + .55 * T), -.38, -.03), ch + V(.47 * (.45 + .55 * T), -.82, .16); HP, KN, AN = V(.145, .96, -.02), V(.185, .53, .05), V(.19, .10, -.05)
for s, sd in SIDES:
    G.add('cla' + s, 'chest', mir(ch + V(.08, .10, .04), sd), .06).add('arm' + s, 'cla' + s, mir(SH, sd), .05).add('fore' + s, 'arm' + s, mir(EL, sd), .035).add('hand' + s, 'fore' + s, mir(WR, sd), .025)
    G.add('thi' + s, 'hips', mir(HP, sd), .06).add('shi' + s, 'thi' + s, mir(KN, sd), .035).add('foot' + s, 'shi' + s, mir(AN, sd), .025)
TAIL = [V(0, 1.02, -.20 * T), V(0, .74, -.36), V(.03, .46, -.46), V(.10, .27, -.60), V(.19, .24, -.76)]
for i in range(3): G.add('tail%d' % (i + 1), 'hips' if i == 0 else 'tail%d' % i, TAIL[i], .03)

# ---------------------------------------------------------------- the body: a barrel on short legs
be = o.belly * (.4 + .6 * T); q3 = lambda i, x, y, z: SPINE[i] + V(x, y, z)
C.ell('hips', q3(0, 0, .02, -.02), (.24 * T, .17, .20 * T), .07); C.ell('hips', q3(0, .09, -.02, -.12), (.12 * T, .12, .11 * T), .06); C.ell('hips', q3(0, -.09, -.02, -.12), (.12 * T, .12, .11 * T), .06)
C.ell('spine1', q3(1, .01, .0, .08), (.255 * be, .21, .235 * be), .10); C.ell('spine2', q3(2, 0, .0, .04), (.25 * T, .20, .22 * be), .10); C.ell('chest', q3(3, 0, .0, .0), (.27 * T, .19, .205 * T), .10); C.ell('chest', q3(3, 0, .08, -.10), (.23 * T, .15, .15 * T), .10)
if WHO == 'mosa':
    for sd in (1, -1): C.ell('chest', q3(3, .11 * sd, -.10, .16), (.115, .125, .100), .06)
C.chain('neck', [q3(3, 0, .10, .0), q3(4, 0, .02, .0), q3(5, 0, .02, -.04)], [.15 * T, .125 * (.4 + .6 * T), .115 * (.4 + .6 * T)], .06, seg=2)
for s, sd in SIDES:
    a, f, t, c, cl = 'arm' + s, 'fore' + s, 'thi' + s, 'shi' + s, 'cla' + s; m = lambda p: mir(p, sd)
    C.ell(cl, m(SH - V(.08, -.02, .02)), (.13 * T, .10, .11 * T), .07); C.ell(a, m(SH), (.105 * T, .115, .105 * T), .05); C.chain(a, [m(SH), m((SH + EL) / 2 + V(.01, 0, 0)), m(EL)], [.088 * T, .080 * T, .066 * T], .05)
    C.ell(f, m(EL), (.066 * T, .068, .066 * T), .03); C.chain(f, [m(EL), m(EL * .62 + WR * .38 + V(.012, 0, -.01)), m(WR)], [.070 * T, .088 * T, .054 * T], .04)
    C.chain(t, [m(HP), m((HP + KN) / 2), m(KN)], [.125 * T, .110 * T, .078 * T], .05); C.ell(c, m(KN + V(0, 0, .015)), (.074 * T, .080, .068 * T), .03); C.chain(c, [m(KN), m(KN * .6 + AN * .4 + V(.008, 0, -.018)), m(AN)], [.076 * T, .080 * T, .056 * T], .04)
C.chain(['tail1', 'tail2', 'tail3', 'tail3'], TAIL, [.036, .026, .021, .017, .014], .02, seg=3)
NAILS, HANDS, hs = [], {}, o.hands * (.25 + .75 * T)
for s, sd in SIDES:
    al = unit(WR - EL) * V(sd, 1, 1) + V(-.10 * sd, -.35, .10)
    H_, n = hand(C, G, sd, mir(WR, sd), unit(al), mir((.94, .10, .12), sd), {'palm': (.140 * hs, .135 * hs, .064 * hs), 'thumbx': -1 if sd > 0 else 1, 'curl': 15, 'nail': 1.25, 'fingers': [([.070 * hs, .052 * hs, .040 * hs], .0270 * hs, -.85 * sd, -7 * sd), ([.078 * hs, .058 * hs, .043 * hs], .0285 * hs, -.05 * sd, 0), ([.068 * hs, .050 * hs, .038 * hs], .0265 * hs, .78 * sd, 8 * sd)], 'thumb': {'l': [.062 * hs, .048 * hs], 'r': .0310 * hs, 'out': .85}}, M)
    HANDS[s] = H_; NAILS += n
    F_, n = foot(C, G, sd, mir(AN, sd), 12, {'long': .34 * (.4 + .6 * T), 'wide': .165 * (.3 + .7 * T), 'nail': 1.1, 'toes': [(.075, .034 * (.3 + .7 * T), -.74 * sd), (.066, .028 * (.3 + .7 * T), -.12 * sd), (.058, .025 * (.3 + .7 * T), .40 * sd), (.050, .022 * (.3 + .7 * T), .86 * sd)]}, M); NAILS += n

# ---------------------------------------------------------------- the head: nose first, and behind it somebody kind
H = At(C, rx(2 + 6 * B0), G['head'], o.head); HC = H.p((0, 0, .06)); nl, nw = o.nose; bw, ck = o.brow, o.cheek; od = o.old
H.ell('head', (0, .115, -.035), (.172, .150, .190), .06); H.ell('head', (0, .02, .05), (.158, .165, .150), .06)
H.chain('head', [(-.140, .040, .100), (-.078, .066, .168), (0, .056, .182), (.078, .068, .168), (.140, .042, .100)], [.018 + .008 * bw, .022 + .012 * bw, .020 + .008 * bw, .022 + .012 * bw, .018 + .008 * bw], .026, seg=2)
for sd in (1, -1): H.ell('head', (sd * .098, -.078, .118), (.066 * ck, .062 * ck, .058 * ck), .035); H.ell('head', (sd * .070, -.150, .125), (.055, .050, .050), .035)
H.chain('head', [(0, .046, .160), (.002, -.010, .212), (.004, -.070 * nl, .252 + .02 * (nl - 1)), (.004, -.128 * nl, .268 + .03 * (nl - 1)), (.002, -.172 * nl, .252 + .02 * (nl - 1))], [.027 * nw, .036 * nw, .046 * nw, .058 * nw, .046 * nw], .026, seg=3)      # hangs like a pear
for sd in (1, -1): H.ell('head', (sd * .046 * nw, -.142 * nl, .222), (.027 * nw, .027, .032), .014); H.ell(None, (sd * .026 * nw, -.186 * nl, .240), (.013 * nw, .016, .020), .006, mode='cut')
my0 = -.228 - .018 * (nl - 1); mouth = lambda x: my0 + o.smile * (np.abs(x) / .09) ** 2 - .010 * np.exp(-(x / .03) ** 2)
MX = np.linspace(-.098, .098, 9); H.ell('head', (0, my0 + .028, .110), (.115, .055, .085), .04)
H.chain('head', [(x, mouth(x) + .014, .192 - 4.6 * x * x) for x in MX], [.010, .014, .016, .017, .017, .017, .016, .014, .010], .012)
H.chain('jaw', [(-.142, -.070, .020), (-.136, -.205, .040), (-.085, -.292, .110), (0, -.312, .148), (.085, -.292, .110), (.136, -.205, .040), (.142, -.070, .020)], [.040, .050, .052, .054 * o.chin, .052, .050, .040], .045, seg=2)
H.chain('jaw', [(x, mouth(x) - .017, .194 - 4.6 * x * x) for x in MX], [.010, .015, .018, .021, .021, .021, .018, .015, .010], .012); H.ell('jaw', (0, -.262, .105), (.095, .055, .080), .035); H.ell('jaw', (0, -.312 - .01 * od, .168 + .02 * od), (.050 * o.chin, .040 * o.chin, .036), .030)
H.ell('neck', (0, -.200, -.040), (.120, .110, .130), .06); G.add('jaw', 'head', H.p((0, -.055, -.005)), .022)
def slit(X, Y, Z): return np.maximum(np.maximum(np.abs(Y - mouth(X)) - .0026, np.abs(X) - .104), .05 - Z)
H.put(None, slit, (-.12, my0 - .05, .05), (.12, my0 + .05, .26), .004, 'cut'); H.ell(None, (0, my0 - .012, .098), (.070, .026, .070), .008, mode='cut')
EYES = [(1, (.066, .010, .1560), o.eyes), (-1, (-.065, .013, .1555), o.eyes * 1.02)]
for sd, e, r in EYES: eye(H, G, sd, e, r, (o.open[0], o.open[1]) if sd > 0 else (o.open[0] + 2, o.open[1]), tilt=7 + 4 * od, k=.0065, sock=1.55)
el = 1.0 if WHO != 'harung' else 1.12
ear(H, G, 1, (.166, .040, -.030), (.90, -.22 - .2 * od, -.30), (.34, .10, .94), .275 * el, .150 * el, torn=.0 if WHO != 'grastein' else .5, thick=.011, k=.014); ear(H, G, -1, (-.166, .036, -.030), (-.90, -.34 - .2 * od, -.24), (-.34, .06, .94), .270 * el, .150 * el, torn=.35 if WHO in ('stokk', 'kvist') else .0, thick=.011, k=.014)
wr = .55 + .75 * od - (.42 if WHO in ('harung', 'kvist') else 0)
for sd in (1, -1):
    x = lambda a, b, c: (a * sd, b, c)
    M.line(H.p([x(.052 * nw, -.085, .215), x(.094, -.140, .190), x(.122, -.205, .140), x(.124, -.262, .110)]), .0075, .0095 * (.6 + .4 * wr), .7)      # from the wing of the nose
    for i in range(3 + int(2 * od)): M.line(H.p([x(.032 + .008 * i, -.024 - .012 * i, .182), x(.068, -.034 - .013 * i, .184), x(.108, -.020 - .017 * i, .150)]), .0036, .0040 * wr, .5)
    for i in range(4): M.line(H.p([x(.098, .020 - .012 * i, .158), x(.126, .022 - .026 * i, .130), x(.150, .024 - .042 * i, .085)]), .0036, .0042 * wr, .5)      # he has laughed, some time
    M.line(H.p([x(.102, mouth(.10) + .012, .148), x(.112, mouth(.10) - .010, .138), x(.110, mouth(.10) - .040, .130)]), .0050, .0050 * wr, .5)
for i in range(1 if WHO in ('harung', 'kvist') else 4): M.line(H.p([(-.115 + .012 * i, .112 + .020 * i, .150 - .012 * i), (-.04, .102 + .022 * i, .185 - .012 * i), (.04, .106 + .022 * i, .185 - .012 * i), (.115 - .012 * i, .112 + .020 * i, .150 - .012 * i)]), .0045, .0050 * wr, .5)
for i in range(6): u = (i - 2.5) * .030; M.line(H.p([(u, mouth(u) - .006, .200 - 4.6 * u * u), (u * 1.04, mouth(u) - .034, .200 - 4.6 * u * u)]), .0030, .0028 * wr, .4)

# ---------------------------------------------------------------- the least one, asleep on her hip
if WHO == 'mosa':
    G.add('baby', 'chest', (.335, 1.22, .120), .03).add('babyhead', 'baby', (.300, 1.395, .165), .02); W.ell('baby', (.335, 1.235, .105), (.105, .150, .105), .04, rz(12)); W.ell('baby', (.355, 1.10, .125), (.095, .085, .095), .05)
    b = At(C, ry(-38) @ rz(26) @ rx(14), (.295, 1.440, .170), .50); b.ell('babyhead', (0, .09, -.02), (.170, .160, .180), .05); b.ell('babyhead', (0, .0, .05), (.150, .130, .130), .05); b.ell('babyhead', (.085, -.055, .110), (.070, .065, .060), .04); b.ell('babyhead', (-.085, -.055, .110), (.070, .065, .060), .04); b.ell('babyhead', (0, -.030, .190), (.042, .046, .050), .03); b.ell('babyhead', (0, -.115, .100), (.070, .050, .060), .04)
    for sd in (1, -1):
        c0 = V(.160 * sd, .02, -.02); b.ell('babyhead', c0 + V(.085 * sd, -.01, .0), (.105, .075, .022), .02, rz(-14 * sd) @ ry(24 * sd)); b.ell(None, c0 + V(.095 * sd, -.01, .022), (.075, .050, .016), .012, rz(-14 * sd) @ ry(24 * sd), mode='cut'); M.line(b.p([(.030 * sd, .020, .182), (.062 * sd, .006, .172), (.098 * sd, .018, .140)]), .0040, .0055, .5)
    M.line(b.p([(-.045, -.088, .165), (0, -.096, .172), (.045, -.088, .165)]), .0035, .0050, .4)
    C.chain('baby', [(.30, 1.315, .165), (.215, 1.330, .215), (.150, 1.350, .225)], [.032, .028, .024], .02, seg=2); C.ell('baby', (.140, 1.352, .226), (.030, .026, .024), .012)      # a hand that has hold of her
    C.chain('baby', [(.36, 1.06, .16), (.345, .97, .235), (.340, .87, .225)], [.045, .036, .028], .02, seg=2); C.ell('baby', (.340, .845, .250), (.030, .024, .048), .015)

# ---------------------------------------------------------------- his clothes: a kirtle of thick wool
WA = 1.10; rx0, rz0 = .262 * be + .035, .245 * be + .035; hemx, hemz = max(rx0 * 1.18, .30 * T + .06), max(rz0 * 1.20, .27 * T + .06)
grow = lambda c, r, t=.030: (c, np.array(r, float) + t)
W.ell('spine1', *grow(q3(1, .01, .0, .08), (.255 * be, .20, .235 * be)), .09); W.ell('spine2', *grow(q3(2, 0, .0, .04), (.25 * T, .20, .22 * be)), .10); W.ell('chest', *grow(q3(3, 0, .0, .0), (.27 * T, .185, .205 * T)), .10); W.ell('chest', *grow(q3(3, 0, .07, -.10), (.23 * T, .14, .15 * T)), .10); W.ell('hips', *grow(q3(0, 0, .06, -.02), (.24 * T, .13, .20 * T)), .08)
if WHO == 'mosa':
    for sd in (1, -1): W.ell('chest', *grow(q3(3, .11 * sd, -.10, .16), (.112, .120, .098), .026), .07)
def skirt(X, Y, Z):
    u = np.clip((WA - Y) / (WA - o.hem), 0, 1); th = np.arctan2(X, Z); a = rx0 + (hemx - rx0) * u ** .8; b_ = rz0 + (hemz - rz0) * u ** .8; f = 1 + u * (.045 * np.sin(th * 7 + .6 + 1.3 * np.sin(th * 2)) + .028 * np.sin(th * 13 + 2)); zz = Z - (.035 - .055 * u); d = (np.sqrt((X / (a * f)) ** 2 + (zz / (b_ * f)) ** 2) - 1) * np.minimum(a, b_); hem = o.hem + .014 * np.sin(th * 5) + .010 * np.sin(th * 11 + 1)
    return np.maximum(np.maximum(np.abs(d) - .013, Y - WA - .03), hem - Y)
W.put('hips', skirt, (-hemx * 1.2, o.hem - .05, -hemz * 1.2), (hemx * 1.2, WA + .06, hemz * 1.2 + .05), .035)
for s, sd in SIDES:
    m = lambda p: mir(p, sd); e = EL + (WR - EL) * o.sleeve; W.ell('cla' + s, m(SH - V(.08, -.02, .02)), V(.13 * T, .10, .11 * T) + .028, .07); W.chain(['arm' + s, 'fore' + s], [m(SH), m(EL), m(e)], [.118 * T + .018, .092 * T + .024, .092 * T + .022], .06, seg=4)
    ax = unit(WR - EL); W.limb('fore' + s, m(e - ax * .012), m(e + ax * .022), .098 * T + .024, .098 * T + .024, .012); W.limb(None, m(e + ax * .030), m(e + ax * .16), .076 * T + .012, .11 * T, .008, mode='cut')      # the sleeve rolled up over it
W.ell(None, q3(4, 0, .035, .02), (.150 * (.35 + .65 * T), .085, .150 * (.35 + .65 * T)), .03, mode='cut'); W.ell(None, q3(4, 0, -.05, .15), (.040, .115, .09), .02, mode='cut')      # its neck, slit down before
if o.cloth:
    HW = At(W, H.R, H.t, H.s); HW.ell('head', (0, .118, -.045), (.200, .176, .220), .04); HW.ell('head', (0, -.05, -.120), (.165, .160, .130), .06); HW.ell('head', (.0, -.135, -.235), (.085, .110, .050), .04, rx(-14)); HW.ell(None, (0, -.045, .190), (.155, .190, .190), .03, mode='cut'); HW.ell(None, (0, .02, .02), (.178, .158, .196), .0, mode='cut')
    for sd in (1, -1): HW.ell(None, (sd * .235, .015, -.02), (.080, .090, .080), .03, mode='cut')
M.settle(C); LO, HI = V(-.95, -.05, -.95), V(.95, 2.45, .95); WHOLE = C.field(LO, HI, .0125); WG = W.field(LO, HI, .0125)
BOTH = Grid(WHOLE.lo, WHOLE.vox, np.minimum(WHOLE.d, WG.d), WHOLE.far)

# ---------------------------------------------------------------- pressed in and painted
S1, S2, RAW = [hx(c) for c in o.skin]; MOSS, MOSS2, LICH = hx('5d6b32'), hx('8a9440'), hx('b3b494'); NOSE = H.p((0, -.140 * nl, .27)); JT = [mir(j, sd) for j in (EL, KN, WR, AN) for _, sd in SIDES]
def finish(name, q, g):
    P, N = q.p, q.n; x, y, z = P.T; inn = H.inv(P); head = np.exp(-(np.linalg.norm(P - HC, axis=1) / (.40 * o.head)) ** 8); d = np.zeros(len(P)); dark = np.zeros(len(P)); hands = sum(np.exp(-(np.linalg.norm(P - HANDS[k].p((0, .12, 0)), axis=1) / .20) ** 8) for k in 'LR')
    joint = np.clip(sum(np.exp(-(np.linalg.norm(P - p, axis=1) / .085) ** 2) for p in JT), 0, 1); f = furrows(y, x * 3 + z * 3, 38, seed=5); d -= .0055 * f * joint; dark = np.maximum(dark, .6 * f * joint); wa = warts(P, .055, .004, .009, .16 + .10 * od, 8) * (1 - .5 * hands); d += .0050 * wa; d += .0045 * (fbm(x * 14, y * 14, z * 14) - .5) + .0016 * (noise(x * 46, y * 46, z * 46) - .5)
    dd, k = M.press(P); d += dd; dark = np.maximum(dark, k); q.p = P + N * d[:, None]; q.normals(); n1, n2, n3 = fbm(x * 4, y * 4, z * 4), fbm(x * 11 + 4, y * 11, z * 11), noise(x * 44, y * 44, z * 44)
    c = lerp(S1, S2, ss(.35, .65, n1)[:, None]); c = c * (.88 + .24 * n2)[:, None] * (.95 + .1 * n3)[:, None]; inear = head * ss(.17, .22, np.abs(inn[:, 0])); cheek = head * np.exp(-(((np.abs(inn[:, 0]) - .105) / .05) ** 2 + ((inn[:, 1] + .085) / .05) ** 2)) * (inn[:, 2] > .08)
    red = np.exp(-(np.linalg.norm(P - NOSE, axis=1) / .075) ** 2) * .85 + .55 * inear + .55 * cheek + .30 * hands + .25 * joint; c = lerp(c, RAW * (.85 + .3 * n2[:, None]), np.clip(red, 0, .9)[:, None]); c = lerp(c, S1 * .62, (.7 * ss(.16, .04, y) + .35 * hands * n1)[:, None])
    ey = np.maximum(*[np.exp(-(np.linalg.norm(inn - V(*e), axis=1) / (r * 2.0)) ** 3) for _, e, r in EYES]) * head; c = lerp(c, RAW * .62, (.50 * ey)[:, None])
    if o.moss: up = N[:, 1] + .5 * (n2 - .5); mo = np.clip(ss(.30, .60, up) * ss(.38, .62, n1 + .25 * (n2 - .5)) * (1 - .55 * head * (inn[:, 2] > .05)), 0, 1); c = lerp(c, lerp(MOSS, MOSS2, ss(.35, .7, n3)[:, None]) * (.75 + .5 * n2)[:, None], mo[:, None]); q.p += q.n * (mo * (.003 + .006 * n3))[:, None]
    my = np.abs(inn[:, 1] - mouth(inn[:, 0])); mz = (np.abs(inn[:, 0]) < .110) * (inn[:, 2] > .06) * head; c = lerp(c, RAW * .72, (mz * ss(.026, .006, my) * .8)[:, None]); op = ao(g, P, N, (.03, .08, .18), (.40, .33, .25), WHOLE)
    q.c = np.clip(c, 0, 1) * (1 - .55 * np.clip(dark, 0, 1))[:, None] * lerp(V(.48, .40, .40), V(1, 1, 1), op[:, None]); q.a = ao(g, P, N, (.03, .09), (.5, .4), BOTH); q.m = np.clip(.42 + .2 * joint + .18 * od, 0, .66); q.m = np.where(mz * ss(.012, .004, my) > .5, 3.0, q.m); deep = (mz > 0) & (g.at(P) < .004) & (my < .026) & (inn[:, 2] < .165 - 4.6 * inn[:, 0] ** 2) & (np.abs(inn[:, 0]) < .078); q.c[deep] = hx('2c1212'); q.normals(); q.n = unit(q.smooth_field(q.n, 1))
vox = 1.8 if QUICK else 1.0; hk = o.head; h0 = H.p((0, -.05, .05)); regs = [('head', h0 - V(.50, .36, .34) * hk, h0 + V(.50, .38, .36) * hk, .0042 * vox * hk, 30000)]
for s, sd in SIDES: w = HANDS[s].p((0, .15 * hs, 0)); regs.append(('hand' + s, w - V(.17, .20, .17), w + V(.17, .17, .17), .0040 * vox, 8000))
for s, sd in SIDES: w = mir((.21, .09, .06), sd); regs.append(('foot' + s, w - V(.16, .11, .24), w + V(.16, .08, .28), .0046 * vox, 4000))
regs.append(('body', LO, HI, .0085 * vox, 26000)); SK = join(skin(C, regs, finish)); weigh(SK, C, G)
def out_of_sight(q, deep=-.010): keep = WG.at(q.p) > deep; thigh = (q.p[:, 1] > o.hem + .10) & (q.p[:, 1] < WA) & (np.abs(q.p[:, 0]) < hemx * 1.05) & (np.abs(q.p[:, 2]) < hemz * 1.05) & (np.maximum(np.maximum(q.w[:, G.i('thiL')], q.w[:, G.i('thiR')]), q.w[:, G.i('hips')]) > .3); return keep & ~thigh
kp = out_of_sight(SK); SK = SK.keep(kp[SK.f].any(1)) or SK

# ---------------------------------------------------------------- the wool: painted as it is woven and worn
WOOL, WOOL2, BAND, LINEN = hx(o.wool), hx(o.wool2), hx(o.band), hx('c9bda2')
ck_ = W.field(LO, HI, .0090 * vox); CL = ck_.mesh(); CL.normals(); P, N = CL.p, CL.n; x, y, z = P.T; th = np.arctan2(x, z); n1, n2 = fbm(x * 5, y * 5, z * 5), fbm(x * 16, y * 16, z * 16); u = np.clip((WA - y) / (WA - o.hem), 0, 1); hang = (y < WA + .02) & (np.abs(x) < hemx * 1.15) & (np.abs(WG.at(P)) < .05)
crease = furrows(th * .9 + y * .3, y * .5, 7, seed=2) * (1 - u) * .5 + furrows(y, x * 2 + z, 10, seed=6) * ss(.20, .34, np.abs(x)) * (y > 1.1); CL.p = P + N * (.006 * (n1 - .5) - .009 * crease + .0022 * (n2 - .5))[:, None]; CL.normals(); op = ao(ck_, CL.p, CL.n, (.03, .09, .2), (.42, .35, .25), BOTH)
c = lerp(WOOL, WOOL2, ss(.35, .70, n1 + .15 * (n2 - .5))[:, None]) * (.86 + .28 * n2)[:, None]; tw = .5 + .5 * np.sin((th * .33 + y) * 520); c = c * (.93 + .14 * tw)[:, None]; bandy = (y < o.hem + .075) & (y > o.hem + .018) & (y < WA); tri = np.abs(((th * 9.0) % 1.0) - .5) * 2; c = np.where(bandy[:, None], lerp(BAND, LINEN, (.8 * (np.abs((y - o.hem - .046) / .028) < tri * .9))[:, None]) * (.85 + .3 * n2)[:, None], c)
for s, sd in SIDES: e = mir(EL + (WR - EL) * o.sleeve, sd); c = lerp(c, LINEN * .82 * (.85 + .3 * n2)[:, None], (np.exp(-(np.linalg.norm(P - e, axis=1) / (.105 * T + .02)) ** 8) * (1.0 if WHO != 'kvist' else 0))[:, None])
if o.cloth: c = lerp(c, LINEN * (.92 + .16 * n2)[:, None], ss(.0, .03, y - q3(4, 0, 0, 0)[1] - .02)[:, None])
if WHO == 'mosa': bb = np.exp(-(np.linalg.norm(P - V(.340, 1.19, .11), axis=1) / .165) ** 10) * (x > .235); c = lerp(c, hx('b9a883') * (.85 + .3 * n2)[:, None] * (.92 + .14 * tw)[:, None], bb[:, None]); ap = (np.abs(x) < .17) * (z > .05) * (y < 1.10) * (y > .20); c = lerp(c, hx('b3a07c') * (.86 + .26 * n2)[:, None], (ap * ss(.17, .155, np.abs(x)))[:, None])
if WHO in ('kvist', 'stokk', 'grastein'):      # a patch, sewn on with care
    for pc, r_, col in [((.20, o.hem + .22, .25), .062, WOOL2 * 1.5), ((-.13, 1.36, .22), .050, BAND * .9)]: k = np.maximum(np.abs(x - pc[0]), np.abs(y - pc[1])) * (1 + .1 * n1); inp = (z > 0) & (k < r_); c[inp] = col * (.85 + .3 * n2[inp])[:, None]; st = (z > 0) & (np.abs(k - r_) < .006) & (np.sin((x + y) * 420) > 0); c[st] = LINEN * .8
if o.moss: mo = np.clip(ss(.25, .55, CL.n[:, 1] + .5 * (n2 - .5)) * ss(.36, .58, n1), 0, 1); c = lerp(c, lerp(MOSS, MOSS2, ss(.35, .7, n2)[:, None]) * (.75 + .5 * n2)[:, None], mo[:, None]); CL.p += CL.n * (mo * (.004 + .010 * n2))[:, None]
CL.c = np.clip(c, 0, 1) * (1 - .30 * np.clip(crease, 0, 1))[:, None] * lerp(V(.44, .40, .44), V(1, 1, 1), op[:, None]); CL.a = ao(ck_, P, N, (.04, .12), (.5, .4), BOTH); CL.m[:] = .30; CL.normals(); CL = CL.thin(24000); weigh(CL, W, G); y, x, z = CL.p[:, 1], CL.p[:, 0], CL.p[:, 2]
sk_ = ss(WA + .01, WA - .22, y) * (np.abs(x) < hemx * 1.2) * (np.maximum(CL.w[:, G.i('hips')], CL.w[:, G.i('spine1')]) > .4); front = ss(-.25, .10, z); side = ss(-.10, .10, x); sh_ = ss(.50, .25, y) * .75; w = np.zeros_like(CL.w)
for s, k in (('L', side), ('R', 1 - side)): kk = k * (.62 + .33 * front); w[:, G.i('thi' + s)] += kk * (1 - sh_); w[:, G.i('shi' + s)] += kk * sh_
w[:, G.i('hips')] = 1 - w.sum(1); CL.w = CL.w * (1 - sk_)[:, None] + w * sk_[:, None]

# ---------------------------------------------------------------- eyes, nails, a tooth; what is wood and what is copper
EY = []; bits = nails_of(NAILS, G, hx('4a3a2c'), seed=2)
for sd, e, r in EYES: EY.append(eyeball(H, G, sd, e, r * .985, (sd * .03, -.04, 1), .95, .40, ('cfc4a8', o.iris[0], '0a0705')))
BONE, ROOT, WOOD, COPPER, LEATHER = hx('c9b88c'), hx('6a4a2c'), hx('8a6a44'), hx('b8683a'), hx('4a3423'); GEAR = [CL]
if o.tusk: t = tooth(H.p((.056 if WHO == 'stokk' else -.050, mouth(.05) - .010, .178)), H.d((.10, 1, .10)), H.d((0, 0, -.05)), .040 * hk, .0105 * hk, ROOT, BONE); t.w = G.one('jaw', len(t.p)); bits.append(t)
by = WA + .015; belt = round_him(WG, by, 26, out=.010, mid=(0, .02))
o_ = V(0, 0, .02); q_ = belt - o_; r_ = np.hypot(q_[:, 0], q_[:, 2]); a_ = np.arctan2(q_[:, 0], q_[:, 2]); fr = np.where(np.cos(a_) > 0, r_[0], r_[13]); dg = np.abs(np.sin(a_)) < .72      # where an arm lies against him the way round is his own shape's, not the sleeve's
half = lambda front: np.median([np.abs(np.sin(a_[i])) * r_[i] * fr[i] / np.sqrt(max(1e-6, fr[i] ** 2 - (r_[i] * np.cos(a_[i])) ** 2)) for i in range(26) if dg[i] and np.abs(np.sin(a_[i])) > .42 and (np.cos(a_[i]) > 0) == front and fr[i] > r_[i] * np.abs(np.cos(a_[i])) * 1.02] or [r_.max()])
sd_ = max(half(True), half(False)); el_ = fr * sd_ / np.sqrt((fr * np.sin(a_)) ** 2 + (sd_ * np.cos(a_)) ** 2); k_ = np.minimum(1, el_ * 1.06 / r_); belt[:, 0] = q_[:, 0] * k_; belt[:, 2] = .02 + q_[:, 2] * k_; belt[:, 1] += -.03 * unit(belt * V(1, 0, 1))[:, 2]
def goes(q, on='hips'): q.w = G.one(on, len(q.p)); GEAR.append(q); return q
goes(tube(np.concatenate([belt, belt[:1]]), [.015] * 27, 8, 78, lambda t, a: (LEATHER if WHO not in ('mosa', 'harung') else BAND)[None] * (.75 + .4 * np.clip(np.cos(a), 0, 1))[:, None], cap=False, flat=1.0, m=.35), 'spine1' if WHO == 'grastein' else 'hips')
def disc(at, look, r, col, on, thick=.28, m=.2): q = ball(at, V(1, 1, thick) * r, col, 14, R=frame(unit(np.cross(look, np.cross(V(0, 1, 0), look))), look)); q.m[:] = m; return goes(q, on)
f0 = belt[0]; goes(tube([f0 + V(-.050, -.004, .016), f0 + V(0, .004, .026), f0 + V(.050, -.002, .016)], [.010, .016, .010], 8, 8, WOOD, m=.5)); disc(f0 + V(0, .002, .034), V(0, 0, 1), .017, COPPER, 'hips')      # a peg of wood through a ring
tail_ = goes(tube([belt[2] + V(0, 0, .014), belt[2] + V(.012, -.10, .030), belt[2] + V(.006, -.20, .034)], [.012, .011, .008], 6, 10, LEATHER, m=.35))
if WHO == 'mosa':
    L = []
    for sd in (1, -1): p = q3(3, .118 * sd, -.015, .0); g_ = WG; r_ = V(0, 0, 1); a = p + r_ * np.linspace(.1, .45, 71)[:, None]; hh = WG.at(a); a = a[np.argmax(hh > .004)]; L.append(a); disc(a, V(.12 * sd, .10, 1), .040, COPPER, 'chest', .42); disc(a + V(0, 0, .012), V(.12 * sd, .10, 1), .018, COPPER * 1.25, 'chest', .6)
    for row in range(2):
        for i in range(1, 13): u = i / 13; p = L[1] * (1 - u) + L[0] * u + V(0, -(.05 + .045 * row) * math.sin(u * math.pi), .10); a = p - V(0, 0, 1) * np.linspace(0, .2, 41)[:, None]; hh = WG.at(a); a = a[np.argmax(hh < .008)]; q = ball(a, .0095 + .003 * (i % 3 == 0), [hx('b8683a'), hx('d8b45c'), hx('6f8f98'), hx('d9cfb8')][(i + row) % 4], 7); q.m[:] = .2; goes(q, 'chest')
else:
    n0 = q3(4, 0, -.12, .0); a = n0 + V(0, 0, 1) * np.linspace(.05, .42, 75)[:, None]; hh = WG.at(a); i_ = np.argmax(hh > .006); a = a[i_]; goes(tube([a + V(-.036, 0, .004), a + V(0, 0, .014), a + V(.036, .004, .004)], [.007, .011, .007], 7, 8, WOOD, m=.5), 'chest')
if WHO == 'stokk':
    kn_ = belt[6] + V(.018, -.02, .0); goes(tube([kn_, kn_ + V(.008, -.12, .004)], [.015, .013], 8, 6, WOOD, m=.5)); goes(tube([kn_ + V(.008, -.12, .004), kn_ + V(.014, -.25, .006)], [.019, .010], 8, 6, LEATHER, m=.35)); disc(kn_ + V(.008, -.118, .004), V(0, 1, 0), .020, COPPER, 'hips', .5)
    for s in 'LR':
        if s == 'L': w0 = mir(WR, 1); goes(rope(w0 + np.array([(math.cos(a) * .064, .03 + .006 * math.sin(a * 3), math.sin(a) * .064) for a in np.linspace(0, 6.28, 14, endpoint=False)]), .009, COPPER, 9, 6), 'foreL')

# ---------------------------------------------------------------- hair, beards, tails, moss
H1, H2 = hx(o.hair[0]), hx(o.hair[1]); P, N = SK.p, SK.n; x, y, z = P.T; ax = np.abs(x); inn = H.inv(P); hd = np.exp(-(np.linalg.norm(P - HC, axis=1) / (.36 * hk)) ** 8); HAIR = []
if WHO == 'mosa': hd = hd * (np.linalg.norm(P - V(.29, 1.45, .17), axis=1) > .14)
def fur(dens, gap, way, long, wide, col, seed, tip=.35, net=None, **k):
    p, n, i = sow(net or SK, np.where(dens < .22, 0, np.clip(dens, 0, 1)), gap, seed)
    if not len(p): return
    f = lambda v: v(p, n) if callable(v) else v; h = hang_hair(p, n, unit(f(way)), BOTH, f(long), f(wide), f(col), seed=seed, **k); hair_goes(h, net or SK, C, G, tip); HAIR.append(h); return h
hue = lambda p, n: lerp(H1, H2, ss(.3, .7, fbm(p[:, 0] * 9, p[:, 1] * 5, p[:, 2] * 9))[:, None]); out = lambda k, d, f: (lambda p, n: np.stack([np.sign(p[:, 0] + .003) * k, p[:, 1] * 0 - d, p[:, 0] * 0 + f], 1)); lo = lambda a, b: (lambda p, n: a + b * hash1((p[:, 0] * 9111 + p[:, 1] * 517).astype(int)))
face = (np.abs(inn[:, 0]) < .150) * (inn[:, 2] > .04 - .05 * (inn[:, 1] > .08)) * (inn[:, 1] < .165); scalp = hd * (1 - face) * (inn[:, 1] > -.10) * (np.abs(inn[:, 0]) < .170)
if WHO == 'stokk': fur(scalp, .022, out(.35, .6, -.55), lo(.24, .12), .048, hue, 11, .2, fall=1.4, off=.008, lift=.30, curl=.10, seg=7, clump=.05)
if WHO == 'kvist': fur(scalp, .021, out(.50, -.30, .10), lo(.20, .16), .046, hue, 11, .1, fall=.7, off=.008, lift=.9, curl=.22, seg=7, clump=.06)
if WHO == 'harung': fur(scalp, .021, out(.25, -.7, -.05), lo(.13, .10), .040, hue, 11, .1, fall=.5, off=.007, lift=.9, curl=.22, seg=6, clump=.07)
if WHO == 'grastein': fur(scalp, .022, out(.45, .8, -.30), lo(.36, .20), .046, hue, 11, .2, fall=1.8, off=.008, lift=.25, curl=.10, seg=8, clump=.05)
if WHO == 'mosa':
    fur(scalp * (inn[:, 1] < .10) * (inn[:, 2] > -.06), .018, out(.30, 1, -.05), lo(.10, .06), .036, hue, 11, .1, fall=1.2, off=.006, lift=.25, curl=.10, seg=5)
    for sd in (1, -1):      # two plaits over her shoulders
        a = [H.p((sd * .150, -.10, -.06)), H.p((sd * .175, -.24, .00)), q3(3, sd * .165, .06, .16), q3(3, sd * .150, -.12, .275), q3(3, sd * .120, -.30, .30)]; a = np.array(a); a[2:, 2] += .02; q = tube(a, [.030, .030, .029, .025, .016], 9, 46, lambda t, k: lerp(H1, H2, (.5 + .5 * np.sin(t * 60 + k * 2))[:, None]) * .92, lambda t, k: .24 * np.sin(t * 60 + k * 2), m=.4); r_ = np.clip(q.t * 2.2, 0, 1)[:, None]; q.w = G.one('head', len(q.p)) * (1 - r_) + G.one('chest', len(q.p)) * r_; GEAR.append(q)
        goes(rope(a[-1] + np.array([(math.cos(b_) * .020, .02, math.sin(b_) * .020) for b_ in np.linspace(0, 6.28, 9, endpoint=False)]), .006, COPPER, 5, 5), 'chest')
brow = np.exp(-((inn[:, 1] - .064) / .018) ** 2) * ss(.135, .115, np.abs(inn[:, 0])) * ss(.012, .024, np.abs(inn[:, 0])) * (inn[:, 2] > .12) * hd; fur(brow, .0095, out(.9, .15 + .5 * od, .55), lo(.030 + .055 * od, .020 + .04 * od) if WHO not in ('mosa', 'harung') else lo(.018, .010), .0155, lambda p, n: hue(p, n) * .9, 18, 0, fall=.6 + .8 * od, off=.0035, lift=.55, curl=.2, seg=5)
fur(np.exp(-(np.linalg.norm(np.stack([np.abs(inn[:, 0]) - .180, inn[:, 1] - .02, inn[:, 2] + .005], 1), axis=1) / .045) ** 2) * hd, .015, out(.8, .1, .5), lo(.045, .03), .016, hue, 19, 0, fall=.6, off=.004, lift=.7, curl=.2, seg=4)      # ears want warmth
if o.beard:
    nose = np.exp(-(np.linalg.norm((inn - V(0, -.13 * nl, .26)) / V(.085, .10, .08), axis=1)) ** 6); mo_ = ss(.034, .018, np.abs(inn[:, 1] - mouth(inn[:, 0]) - .030)) * (inn[:, 2] > .09) * ss(.022, .040, np.abs(inn[:, 0])); jaw = ss(my0 - .028, my0 - .050, inn[:, 1]) * ss(-.02, .05, inn[:, 2]) + np.exp(-((np.abs(inn[:, 0]) - .135) / .035) ** 2) * ss(-.06, -.12, inn[:, 1]) * ss(-.08, .0, inn[:, 2]) * ss(.19, .13, inn[:, 2])
    k = 1.0 if o.beard == 1 else 2.0; fur(np.clip(jaw, 0, 1) * hd * (1 - nose), .0155, out(.10, 1, .12), lo(.22 * k, .12 * k), .040, hue, 20, .05, fall=1.8, off=.008, lift=.20, curl=.10, seg=8, clump=.045); fur(mo_ * hd * (1 - nose), .0115, out(.75, .75, .25), lo(.10 * (.6 + .4 * k), .05), .024, hue, 21, .1, fall=1.1, off=.006, lift=.30, curl=.14, seg=6, clump=.03)
bare = (WG.at(P) > .008); fur(ss(.35, .5, ax) * bare * (y > WR[1] + .02) * ss(ch[1] - .30, ch[1] - .42, y) * ss(-.4, .3, N[:, 0] * np.sign(x) - N[:, 2] * .5), .024, out(.1, 1, -.2), lo(.060, .035), .028, hue, 14, .2, fall=.8, off=.005, lift=.3, seg=4)
fur(ss(.13, .18, y) * ss(o.hem + .06, o.hem - .06, y) * ss(.36, .30, ax) * (z > -.22) * bare, .026, out(.05, 1, -.1), lo(.070, .04), .030, hue, 15, .2, fall=.9, off=.005, lift=.3, seg=4)
fur((np.linalg.norm(P - TAIL[4], axis=1) < .15) * 1.0, .0125, unit(TAIL[4] - TAIL[3]) + V(0, -.25, 0), lo(.17, .09), .030, hue, 16, .0, fall=.9, off=.004, lift=.35, curl=.18, seg=6, clump=.05)      # the tassel of a cow's tail
fur((np.linalg.norm(P - (H.p((0, .16, -.17))), axis=1) < 0) * 1.0, .02, (0, -1, 0), .1, .02, hue, 17)
if WHO == 'mosa': q_ = np.linalg.norm(P - b.p((0, .20, -.04)), axis=1); fur((q_ < .075) * 1.0, .012, out(0, -.6, .1), lo(.045, .03), .022, hue, 22, 0, fall=.4, off=.003, lift=.9, curl=.25, seg=4, clump=.04)
if o.moss:      # what has come to live on him
    R0 = np.random.RandomState(5); X = join([SK, CL]); up = ss(.45, .75, X.n[:, 1]) * (fbm(X.p[:, 0] * 6, X.p[:, 1] * 6, X.p[:, 2] * 6) > .47) * ((X.p[:, 1] > 1.35)); fur(up * (H.inv(X.p)[:, 2] < .10), .022, lambda p, n: n + V(0, .3, 0), lo(.018, .022), .020, lambda p, n: lerp(MOSS, MOSS2, hash1((p[:, 0] * 7777).astype(int))[:, None]), 25, 0, net=X, fall=.2, off=.002, lift=.9, curl=.3, seg=3)
    at = q3(3, -.19, .24, -.06)
    for i in range(4): u = unit(V(.35 * math.sin(i * 2.1), 1, .3 * math.cos(i * 1.7))); l = .10 + .05 * R0.rand(); st = tube([at + V(.02 * i - .03, -.02, .015 * (i % 2)), at + u * l * .6 + V(.02 * i - .03, 0, 0), at + u * l + V(.028 * i - .04, 0, 0)], [.0035, .0028, .002], 5, 6, hx('5a6a34'), m=.4); goes(st, 'chest'); [goes(ball(at + u * l * (.6 + .2 * j) + V(.028 * i - .04 + .016 * (-1) ** j, 0, .010), V(.016, .004, .012), hx('7d9440') * (.85 + .3 * R0.rand()), 7, R=frame(unit(R0.rand(3) - V(.5, -.4, .5)), V(0, 0, 1))), 'chest') for j in range(3)]      # a cowberry has taken root
hair = join(HAIR); G.at = [p * o.big for p in G.at]; meshes = {'skin': join([SK] + bits), 'eyes': join(EY), 'hair': hair, 'gear': join(GEAR)}
for q in meshes.values(): q.p = q.p * o.big
save(ARG[0], G, meshes)

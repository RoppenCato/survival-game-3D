"""blender -b --factory-startup -P tools/sculpt/pets.py -- <dog|cat> <out.glb> : the village's dogs and cats (Robin, 2026-12-29: "Cats and Dogs that people own"), on quad.py's rig.
The dog is the old spitz of the north (the farm dog and the elk hound: pricked ears, a thick coat, the tail curled over the back), the cat the northern long-haired one. One body each and three coats, each a
mesh of its own with the same bones: <kind>_<coat>. Clips: idle, walk, run, sit, sleep (curled up), pat (stroked), graze (the nose to the ground), and the dog's trot and bark."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from quad import *
from man import trim
KIND, OUT = sys.argv[sys.argv.index('--') + 1:][:2]; R = np.random.RandomState(5); DOG = KIND == 'dog'; ONE = os.environ.get('ONE')
if DOG:
    RIG = dict(body=(0, .40), hips=(.09, .41), chest=(-.05, .41), trunk=((-.20, .39), (.22, .41)), neck=[(-.205, .455), (-.290, .570)], head=[(-.290, .570), (-.480, .517)], jaw=[(-.335, .538), (-.445, .495)], tail=[(.245, .445), (.290, .530), (.205, .588)],
               hind=[(.205, .405), (.145, .275), (.270, .155), (.242, .030), (.195, .014)], hx=.060, front=[(-.145, .42), (-.120, .275), (-.135, .125), (-.155, .030), (-.195, .014)], fx=.056, ear=((.036, -.300, .625), (.050, -.292, .700)), eye=((.0245, -.372, .572), (.0245, -.392, .572)))
    TRUNK = [((0, -.105, .370), (.084, .150, .122)), ((0, .045, .386), (.076, .160, .094)), ((0, .165, .404), (.070, .105, .086)), ((0, -.120, .452), (.046, .120, .046)), ((0, -.200, .385), (.062, .062, .092))]
    PAIR = [((.052, -.140, .365), (.034, .064, .098)), ((.052, .185, .365), (.040, .078, .098))]
    NECK = [((0, -.150, .425), .088), ((0, -.215, .485), .083), ((0, -.260, .535), .070), ((0, -.292, .568), .052)]
    TAIL = [((0, .235, .440), .026), ((0, .288, .490), .034), ((0, .296, .555), .040), ((0, .252, .605), .040), ((0, .200, .605), .032), ((0, .172, .575), .014)]
    HR, FR, PAW = [.050, .037, .0205, .0160, .0175], [.036, .025, .0185, .0165, .0180], (.050, .064, .012)
    BOX, VOX, TRIS = ((-.16, -.42, -.01), (.16, .36, .70), .0046), 0, 5200
    TAIL = [((0, .235, .440), .028), ((0, .283, .492), .034), ((0, .272, .562), .040), ((0, .205, .588), .040), ((0, .150, .556), .032), ((0, .138, .515), .014)]
    LZ = lambda z: z * .86 if z < .36 else z - .0504      # shorter legs
    lo_ = lambda p: (p[0] * .93, LZ(p[1])); lo3 = lambda q: (q[0], q[1] * .93, LZ(q[2]))
    RIG = {k: (v if k in ('hx', 'fx') else lo_(v) if isinstance(v[0], float) or v[0] == 0 else tuple(lo3(q) for q in v) if k in ('ear', 'eye') else [lo_(q) for q in v]) for k, v in RIG.items()}
    TRUNK, PAIR = [[(lo3(c), r_) for c, r_ in L] for L in (TRUNK, PAIR)]; NECK, TAIL = [[(lo3(c), r_) for c, r_ in L] for L in (NECK, TAIL)]
else:
    RIG = dict(body=(0, .215), hips=(.06, .220), chest=(-.04, .220), trunk=((-.13, .205), (.15, .220)), neck=[(-.135, .243), (-.190, .294)], head=[(-.190, .294), (-.285, .270)], jaw=[(-.213, .278), (-.270, .258)], tail=[(.170, .243), (.275, .250), (.420, .315)],
               hind=[(.140, .218), (.095, .145), (.172, .085), (.158, .016), (.134, .007)], hx=.036, front=[(-.105, .222), (-.085, .145), (-.095, .065), (-.106, .016), (-.128, .007)], fx=.032, ear=((.024, -.204, .325), (.033, -.198, .372)), eye=((.0168, -.243, .291), (.0168, -.263, .291)))
    TRUNK = [((0, -.070, .200), (.048, .100, .066)), ((0, .045, .200), (.053, .115, .064)), ((0, .120, .218), (.048, .070, .056)), ((0, -.120, .215), (.040, .045, .054))]
    PAIR = [((.030, -.098, .198), (.020, .038, .052)), ((.030, .125, .195), (.026, .050, .058))]
    NECK = [((0, -.105, .225), .050), ((0, -.150, .256), .045), ((0, -.177, .280), .038), ((0, -.191, .294), .030)]
    TAIL = [((0, .160, .238), .019), ((0, .230, .240), .023), ((0, .300, .255), .026), ((0, .370, .285), .026), ((0, .425, .320), .020), ((0, .450, .345), .008)]
    HR, FR, PAW = [.033, .024, .0128, .0110, .0120], [.022, .0155, .0118, .0112, .0125], (.031, .036, .007)
    BOX, VOX, TRIS = ((-.09, -.27, -.006), (.09, .50, .40), .0028), 0, 4600
HK = 1.20 if DOG else 1.16      # the head larger than life, as a young one's
EYE = ((2.05, -6.75, 1.45), .82) if DOG else ((1.50, -4.72, .90), .78); a, b = RIG['head']; HM, HT = rot(math.atan2(a[1] - b[1], a[0] - b[0])), V(0, *a)
eye_at = lambda s: HT + HM @ (V(s * (EYE[0][0] - .10 * EYE[1]), EYE[0][1] + .1 * EYE[1], EYE[0][2]) * .01 * HK)
RIG['eye'] = (tuple(eye_at(1)), tuple(eye_at(1) + V(0, -.02, 0)))      # the lids turn about the middle of the eye
class Pet(Quad):
    def pose(s, f, P):      # lids: how far down, degrees
        super().pose(f, P); [s.turn('eye.' + d, RX(P.get('lids', 0.) * 1.32 - 30), f) for d in 'LR']
        if 'tail_roll' in P: s.turn('tail', RZ(P['wag']) @ RY(P['tail_roll']) @ RX(P['tail']), f)      # the curl laid on its side
G = Pet(RIG); f = Field(*BOX); H = f.ell; k_ = 1.0 if DOG else .6
for i, (c, r) in enumerate(TRUNK): H(c, r, .05 * k_ if i else 0)
f.chain([p for p, _ in NECK], [r for _, r in NECK], .05 * k_, flat=.92, up=(1, 0, 0)); f.chain([p for p, _ in TAIL], [r for _, r in TAIL], .018 * k_)
for s in (-1, 1):
    for c, r in PAIR: H((s * c[0], c[1], c[2]), r, .04 * k_)
    for P, x, rr in ((RIG['hind'], RIG['hx'], HR), (RIG['front'], RIG['fx'], FR)):
        y, z = [p[0] for p in P], [p[1] for p in P]; f.chain([(s * x, y[0], z[0] - .02 * k_), (s * x, y[1], z[1]), (s * x, y[2], z[2]), (s * x, (y[2] + y[3]) / 2, (z[2] + z[3]) / 2), (s * x, y[3], z[3])], [rr[0], rr[1], rr[2], (rr[2] + rr[3]) / 2.1, rr[4]], .028 * k_)
        w, l, zz = PAW; paw(f, s * x, y[3] - l * .14, zz, w, l, None, k=.006 * k_)
f.halve(2, 0, 1); f.push(lambda X, Y, Z: .006 * k_ * (noise(X * 38 / k_, Y * 16 / k_, Z * 24 / k_) - .5) * ss(.20 * k_, .32 * k_, Z))
k = whole(f.mesh(TRIS, keep=lambda p: ss(.12, .03, p[:, 2]) * .3)); k.normals()
# ---- the head, in centimetres from where it sits on the neck, its nose toward -y
if DOG:
    h = Field((-7, -17, -6), (7, 6, 10.5), .19); E = h.ell; E((0, -2.6, .9), (4.5, 4.7, 3.9)); h.chain([(0, -5.2, .0), (0, -8.6, -.45), (0, -12.0, -.75)], [2.9, 2.15, 1.60], 1.3); E((0, -13.0, -.35), (1.05, .85, .85), .35)
    for s in (-1, 1):
        E((s * 2.5, -3.2, -1.3), (2.1, 3.2, 2.5), 1.2); h.limb((s * .9, -6.6, 2.0), (s * 2.6, -4.8, 2.9), .7, .8, .8); E((s * 2.6, -6.9, 1.35), (1.25, 1.05, .75), .4, cut=True); E((s * 2.05, -6.35, 1.30), (1.0, .95, .95), .25)
        A_, B_ = V(s * 2.7, -.9, 3.0), V(s * 3.9, -.6, 8.6); h.chain([A_, lerp(A_, B_, .4), lerp(A_, B_, .75), B_], [2.0, 1.75, 1.05, .25], .8, flat=.42, up=(s * .35, 1, 0)); h.chain([A_ + V(s * .2, -.95, .7), lerp(A_, B_, .45) + V(s * .25, -.95, 0), lerp(A_, B_, .8) + V(0, -.6, 0)], [1.2, 1.05, .35], .25, flat=.5, up=(s * .35, 1, 0), cut=True)
        E((s * .5, -13.75, -.3), (.24, .35, .22), .1, cut=True)
    NOSE, TH = -12.55, 3000; J = Field((-3, -13, -5), (3, 0, 1), .16); J.chain([(0, -2.5, -2.2), (0, -7.0, -2.25), (0, -11.0, -1.95)], [1.75, 1.35, .95], .5, flat=.8, up=(0, 0, 1)); tg = Field((-2, -13, -3), (2, -2, 1), .14); tg.chain([(0, -4.5, -1.35), (0, -8.5, -1.25), (0, -11.2, -1.2)], [.95, .95, .8], .3, flat=.35, up=(0, 0, 1))
else:
    h = Field((-5, -8, -4.5), (5, 4, 7.6), .13); E = h.ell; E((0, -2.0, .6), (3.65, 3.5, 3.0)); E((0, -5.0, -.55), (1.75, 1.35, 1.15), .7); E((0, -5.95, .05), (.42, .35, .30), .18)
    for s in (-1, 1):
        E((s * 1.9, -3.2, -.6), (1.7, 1.9, 1.7), .7); E((s * .72, -5.5, -.75), (.80, .75, .62), .35); E((s * 1.75, -4.75, .85), (.95, .7, .72), .25, cut=True); E((s * 1.45, -4.35, .85), (.85, .85, .85), .2)
        A_, B_ = V(s * 2.05, -1.2, 2.3), V(s * 3.0, -.8, 6.4); h.chain([A_, lerp(A_, B_, .45), lerp(A_, B_, .8), B_], [1.55, 1.2, .62, .15], .5, flat=.40, up=(s * .3, 1, 0)); h.chain([A_ + V(s * .15, -.7, .5), lerp(A_, B_, .45) + V(s * .2, -.65, 0), lerp(A_, B_, .8) + V(0, -.35, 0)], [.95, .75, .25], .2, flat=.5, up=(s * .3, 1, 0), cut=True)
    NOSE, TH = -5.75, 2600; J = Field((-2, -6, -3.5), (2, 0, 1), .11); J.chain([(0, -1.8, -1.6), (0, -4.6, -1.65)], [1.1, .72], .3, flat=.75, up=(0, 0, 1)); tg = None
q = whole(h.mesh(TH)); q.normals(); jw = whole(J.mesh(420)); jw.normals()
put = lambda s: place(s, HM, HT, .01 * HK)
# ---- whose hair is thick where
RAD = dict(trunk=.085 * (1 if DOG else .62), neck=(.080, .055) if DOG else (.046, .032), head=.045 if DOG else .030, tail=.030 if DOG else .021, tail2=.036 if DOG else .024)
for s in ('L', 'R'): RAD.update({'h' + s + '_up': HR[0] * .85, 'h' + s + '_lo': HR[1] * .8, 'h' + s + '_ft': HR[3], 'h' + s + '_to': PAW[0] * .45, 'f' + s + '_up': FR[0], 'f' + s + '_lo': FR[1], 'f' + s + '_ft': FR[3], 'f' + s + '_to': PAW[0] * .45})
W = smooth_w(k, weigh(G, k.p, RAD, .016 * (1 if DOG else .7)), 6); A = [b_.name for b_ in G.arm.data.bones]
L_ = q.p.copy(); WH = solo(G, 'head', q.p); bk = ss(-1.5, 3.5, L_[:, 1]) * ss(5, 3.5, L_[:, 2]) * .7; WH[A.index('neck')] = bk; WH[A.index('head')] = 1 - bk; e0, e1 = (4.2, 6.2) if DOG else (3.0, 4.4)
for s, nm in ((1, 'ear.L'), (-1, 'ear.R')): e = ss(e0, e1, L_[:, 2]) * (np.sign(L_[:, 0]) == s); WH *= 1 - e; WH[A.index(nm)] += e
up_ = np.maximum(0, L_[:, 2] - e0); q.p[:, 2] -= up_ * (.20 if DOG else .36); q.p[:, 0] += np.sign(L_[:, 0]) * up_ * (.04 if DOG else .10)      # lower ears
JL = jw.p.copy(); put(q); q.normals(); put(jw); jw.normals()
if tg: t_ = tg.mesh(160); t_.normals(); t_.c[:] = hx('#b5595a'); put(t_); t_.normals()
loc = lambda P: (P - HT) @ HM / (.01 * HK)
COATS = {'dog': dict(grey=('#8d8579', '#3b3632', '#d8cdb8', '#a08a6c', .85, 0), red=('#b07a45', '#6e4526', '#ecdcbf', '#c28f58', .35, 0), pied=('#2d2926', '#1f1c1b', '#e9e1d2', '#3a322c', 0, 1)),
         'cat': dict(tabby=('#8a7860', '#3a2f27', '#d9cbb2', '#a08763', 1.0, 0), red=('#c4803f', '#8a4c20', '#efdcbb', '#d2985a', .8, 0), pied=('#2b2725', '#1e1b1a', '#ece5d8', '#37302b', 0, 1))}[KIND]
S_ = 1.0 if DOG else .56
def paint(p, n, C, head=None):
    BODY, DARK, PALE, WARM, mark, pied = [hx(c) if isinstance(c, str) else c for c in C]; x, y, z = np.abs(p[:, 0]) / S_, p[:, 1] / S_, p[:, 2] / S_; g, st = fbm(p[:, 0] * 9 / S_ + 5, p[:, 1] * 8 / S_, p[:, 2] * 9 / S_), noise(p[:, 0] * 55 / S_, p[:, 1] * 12 / S_, p[:, 2] * 42 / S_)
    c = lerp(np.broadcast_to(BODY, p.shape), WARM, (ss(.40, .70, g) * .6)[:, None]); c = lerp(c, PALE, (ss(.55, .85, st) * .25)[:, None])
    if head is None:
        if DOG: c = lerp(c, DARK, (ss(.40, .47, z + .05 * (g - .5)) * ss(.70, .60, z) * ss(-.40, -.20, y) * mark * .8)[:, None])       # the saddle
        else: c = lerp(c, DARK, (ss(.35, .75, np.sin(y * 46 + 5 * (g - .5) + 2.0 * np.sin(z * 14)) * .5 + .5) * ss(.12, .22, z) * mark * .62 + ss(.030, .010, x) * ss(.38, .42, z) * mark * .5)[:, None].clip(0, 1))      # its stripes
        und = ss(-.1, -.75, n[:, 2]) * ss(.42 if DOG else .38, .30, z) * .9 + ss(-.23, -.32, y) * ss(.52, .42, z) * .9 * (n[:, 1] < .2); c = lerp(c, PALE, und.clip(0, 1)[:, None]); c = lerp(c, PALE, (ss(.15, .06, z) * (.55 if not pied else 1))[:, None])
        if pied: c = lerp(c, PALE, (ss(.50, .56, fbm(p[:, 0] * 5 / S_ + 3, p[:, 1] * 4 / S_, p[:, 2] * 5 / S_) + .25 * ss(-.12, -.24, y) + .2 * ss(.30, .20, z)) * .97)[:, None])
        if DOG: tl = ss(.24, .28, y) * ss(.44, .50, z) + ss(.54, .58, z) * ss(.10, .15, y); c = lerp(c, PALE, (tl.clip(0, 1) * ss(.0, .6, n[:, 1]) * .7)[:, None])
        else: tl = ss(.30, .36, y); c = lerp(c, DARK, (tl * ss(.4, .7, np.sin(y * 38) * .5 + .5) * mark * .6 + ss(.72, .80, y) * .8 * (1 - pied)).clip(0, 1)[:, None]); c = lerp(c, PALE, (pied * ss(.70, .76, y))[:, None])
        c = c * (.90 + .2 * st)[:, None]
    else:
        X, Y, Z = np.abs(head[:, 0]), head[:, 1], head[:, 2]
        if DOG: c = lerp(c, DARK, (ss(1.6, 3.2, Z) * ss(-7.5, -5, Y) * mark * .6)[:, None]); c = lerp(c, PALE, (ss(.3, -1.0, Z + .05 * (Y + 8)) * .9 + ss(1.4, .5, X) * ss(-7, -10, Y) * .3)[:, None].clip(0, 1)); c = lerp(c, DARK, (ss(5.2, 7.5, Z) * .55 * (1 - pied))[:, None]); c = lerp(c, DARK * .8, (ss(-9.0, -11.5, Y) * ss(-1.2, .2, Z) * (.6 * mark))[:, None])
        else: c = lerp(c, DARK, (ss(.3, .7, np.sin(head[:, 0] * 4.2) * .5 + .5) * ss(1.4, 2.6, Z) * ss(-.5, -3, Y) * mark * .7 + np.exp(-((Z - .2 + .4 * (X - 2.4)) / .28) ** 2) * ss(2.2, 2.8, X) * mark * .7)[:, None].clip(0, 1)); c = lerp(c, PALE, (ss(-3.6, -4.8, Y) * ss(.5, -.4, Z) * .95 + ss(-1.2, -2.2, Z) * .8)[:, None].clip(0, 1))
        if pied: c = lerp(c, PALE, (ss(1.3 if DOG else .9, .5, X - .10 * np.maximum(0, -Y - 5)) * ss(-1, -4, Y) * .97 + ss(-1, -2.2, Z)).clip(0, 1)[:, None])
        ear = ss(e0, e1, Z) * ss(-.1, -.6, n[:, 1]); c = lerp(c, hx('#c99a86'), (ear * .7)[:, None]); ec = np.sqrt(((X - EYE[0][0]) / 1.0) ** 2 + ((Y - EYE[0][1]) / 1.3) ** 2 + ((Z - EYE[0][2]) / .9) ** 2) / EYE[1]; c = lerp(c, hx('#1a1310'), (ss(1.55, 1.10, ec) * .92)[:, None]); c = lerp(c, hx('#1b1513') if DOG else hx('#b06d62'), ss(NOSE + (.05 if DOG else .0), NOSE - (.25 if DOG else .12), Y)[:, None] * ss(-1.15 if DOG else -.35, -.8 if DOG else -.15, Z)[:, None])
        c = lerp(c, hx('#2a1d19'), (np.exp(-((Z + (1.95 if DOG else 1.10) - .03 * (Y + 8)) / (.16 if DOG else .10)) ** 2) * ss(-4.5 if DOG else -3.6, -6 if DOG else -4.4, Y) * .8)[:, None])
    return np.clip(c, 0, 1)
def flow(P, N):
    d = np.zeros_like(P); z = P[:, 2] / S_; y = P[:, 1] / S_; d[:, 1] = 1; d[:, 2] = -.35 - .5 * ss(.40, .28, z); fr = ss(-.17, -.24, y) * ss(-.3, -.8, N[:, 1]); d[:, 1] = lerp(d[:, 1], .1, fr); d[:, 2] = lerp(d[:, 2], -1, fr)
    if DOG: tl = ss(.24, .28, y) * ss(.46, .50, z) + ss(.56, .60, z) * ss(.08, .14, y); tl = tl.clip(0, 1); d[:, 1] = lerp(d[:, 1], -.4 + 1.2 * ss(.58, .50, z), tl); d[:, 2] = lerp(d[:, 2], .9 - 1.4 * ss(.26, .20, y), tl)
    return d
def skins(C):
    parts = []; R.seed(5); kk = Skin(k.p.copy(), k.f.copy()); kk.normals(); kk.c = paint(kk.p, kk.n, C); kk.shade(f, .03 * k_, (.52, .48, .54), .12); parts.append((kk, W)); qq = Skin(q.p.copy(), q.f.copy()); qq.normals(); qq.c = paint(qq.p, qq.n, C, L_); parts.append((qq, WH)); jj = Skin(jw.p.copy(), jw.f.copy()); jj.normals(); jj.c = lerp(np.broadcast_to(hx(C[2]), jj.p.shape), hx('#4a2a26'), (ss(.2, .7, jj.n[:, 2]) * ss(-3.5, -5, JL[:, 1]) * .8)[:, None]); parts.append((jj, solo(G, 'jaw', jj.p)))
    if tg: parts.append((t_, solo(G, 'jaw', t_.p)))
    c, r = EYE
    for s in (-1, 1):
        for e in beye((s * (c[0] - .10 * r), c[1] + .1 * r, c[2]), r, (s * (1.0 if DOG else .55), -1.0, .10), '#5a3a1e' if DOG else '#9aa23c', .52 if DOG else .34, 6, 12): put(e); e.normals() if e.n is None else 0; parts.append((e, solo(G, 'head', e.p)))
        E_ = 'eye.' + ('L' if s > 0 else 'R'); O_ = eye_at(s); ld = ball(O_, r * 1.20 * .01 * HK, 1, (1, 1, 1), 14, 10, 0, 0); ld.normals(); u_ = (ld.p - O_) / (r * 1.20 * .01 * HK); ld = trim(ld, lambda p: ((p - O_) @ V(0, .10, .995)) / (r * 1.20 * .01 * HK) > .10); ld.normals(); u_ = (ld.p - O_) / (r * 1.20 * .01 * HK); ld.c = lerp(np.broadcast_to(hx(C[1] if C[5] else C[0]) * .62, ld.p.shape), hx('#1a1310'), ss(.34, .16, u_ @ V(0, .10, .995))[:, None]); parts.append((ld, solo(G, E_, ld.p)))
        if not DOG:
            for i in range(4): a = V(s * 1.1, -5.5, -.7 + .12 * i); w = tube([a, a + V(s * 2.2, .1, .25 * (i - 1.5) + .1), a + V(s * 4.0, .7, .45 * (i - 1.5))], [.035, .025, .008], 3, 4, hx('#efe8da')); put(w); w.normals(); parts.append((w, solo(G, 'head', w.p)))
    D = hx(C[1]); add = lambda *a, **o: parts.append(coat(kk, W, R, *a, tap=1, **o)); tip = lambda a, b=1.12: lambda P, N, c: lerp(c * b, D, (R.uniform(0, 1, len(P)) < a * C[4] * .35)[:, None] * .45)
    if DOG:
        add(330, lambda p, n: ss(.27, .34, p[:, 2]) * ss(-.17, -.10, p[:, 1]) * ss(.27, .22, p[:, 1]), flow, .052, .021, tip(.35), lift=.20, soft=.85)
        add(300, lambda p, n: ss(-.12, -.19, p[:, 1]) * ss(.27, .33, p[:, 2]) * ss(.60, .57, p[:, 2]), flow, lambda P: .060 + .02 * ss(.45, .55, P[:, 2]), .021, tip(.3), lift=.30, mids=2, soft=.8)        # the ruff
        add(90, lambda p, n: ss(.18, .23, p[:, 1]) * ss(.24, .30, p[:, 2]) * ss(.43, .39, p[:, 2]) * ss(-.1, .4, n[:, 1]), lambda P, N: np.stack([P[:, 0] * 0, P[:, 0] * 0 + .5, P[:, 0] * 0 - 1], 1), .062, .021, lambda P, N, c: lerp(c * 1.1, hx(C[2]), .35), lift=.30)      # his breeches
        add(210, lambda p, n: (ss(.24, .28, p[:, 1]) * ss(.47, .51, p[:, 2]) + ss(.55, .59, p[:, 2]) * ss(.10, .15, p[:, 1])).clip(0, 1), flow, .066, .021, tip(.3, 1.08), lift=.36, mids=2, soft=.75)     # the tail like a plume
    else:
        add(240, lambda p, n: ss(.13, .17, p[:, 2]) * ss(-.13, -.08, p[:, 1]) * ss(.165, .14, p[:, 1]), flow, .030, .0125, tip(.3), lift=.18, soft=.85)
        add(190, lambda p, n: ss(-.08, -.12, p[:, 1]) * ss(.15, .19, p[:, 2]) * ss(.310, .29, p[:, 2]), flow, .034, .0125, tip(.2), lift=.28, soft=.8)
        add(230, lambda p, n: ss(.17, .20, p[:, 1]) * ss(.225, .235, p[:, 2]), lambda P, N: np.stack([P[:, 0] * 0, P[:, 0] * 0 + 1, P[:, 0] * 0 + .25], 1), .040, .0135, tip(.4, 1.06), lift=.36, mids=2, soft=.75)
    hf = lambda P, N: np.stack([np.sign(P[:, 0]) * .45, P[:, 0] * 0 + 1, -.35 + P[:, 0] * 0], 1) @ HM.T; u = 1 if DOG else .62
    parts.append(coat(qq, WH, R, 90, lambda p, n: (lambda l: ss(2.6 * u, 3.4 * u, np.abs(l[:, 0])) * ss(3.0 * u, 1.8 * u, l[:, 2]) * ss(-5.5 * u, -3.5 * u, l[:, 1]))(loc(p)), hf, .030 * u, .0125 * u, tip(.2), lift=.30, sink=.004 * u, tap=1))
    return parts
al = W_ = None
for nm, C in COATS.items():
    if ONE and nm != ONE: continue
    al, A_n, W_ = bind(G, skins(C), KIND + '_' + nm)
# ---- the ways of going
Lg = lambda n: G.legs[n]['J'][3]; m = 1.0 if DOG else .56; PH = (('hL', 0), ('fL', .25), ('hR', .5), ('fR', .75)); DIAG = (('hL', 0), ('fR', .03), ('hR', .5), ('fL', .53)); GAL = (('hL', 0), ('hR', .11), ('fL', .47), ('fR', .60))
N_ = dict(walk=22 if DOG else 24, trot=14, run=11 if DOG else 10); V_ = dict(walk=.95 if DOG else .55, trot=2.2, run=5.0 if DOG else 3.6)      # metres a second these were made for: PACE in src/pets.gd
GW, GT, GR = [dict(S=V_[c] * be * N_[c] / 30, beta=be, h=hh_ * m, hh=.8, **o) for c, be, hh_, o in (('walk', .62, .045, {}), ('trot', .46, .070, {}), ('run', .30, .105, dict(hc=(24, -34, 60), fc=(16, -40, 80))))]
n0 = 0; S = math.sin; breath = lambda p, n: .5 - .5 * math.cos(TWO * n * p)
def tail_(p, up=0, k=1.0): return {'wag': 7 * k * S(TWO * p), 'tail': up + 3 * S(TWO * 2 * p), 'tail2': up * .6 + 5 * S(TWO * 2 * p - 1)}
def walk(p): w = TWO * p; return {'loc': (.004 * m * S(w), 0, (-.012 - .006 * math.cos(2 * w)) * m), 'pitch': 1.0 * S(2 * w), 'roll': 2.4 * S(w), 'hips_yaw': 4 * S(w), 'chest_yaw': -4 * S(w), 'neck': 6 + 3 * S(2 * w + .6), 'head': -4 - 3 * S(2 * w + .6), 'jaw': 5 if DOG else 0, **(tail_(p, 0) if DOG else {'wag': 9 * S(w), 'wag2': 14 * S(w - 1), 'tail': 38, 'tail2': 18}), 'legs': {n: G.step(n, p + o, GW) for n, o in PH}}
def trot(p): w = TWO * p; return {'loc': (0, 0, (-.014 + .012 * S(2 * w + .5)) * m), 'pitch': 1 * S(2 * w), 'hips_yaw': 3 * S(w), 'chest_yaw': -3 * S(w), 'neck': 3 + 3 * S(2 * w), 'head': -2 - 3 * S(2 * w), 'jaw': 9 + 2 * S(2 * w), **tail_(p, 4), 'legs': {n: G.step(n, p + o, GT) for n, o in DIAG}}
def run(p): w = TWO * p; fl = math.cos(w - TWO * .92); return {'loc': (0, 0, (-.022 + .030 * S(w - TWO * .30)) * m), 'pitch': 6 * S(w - TWO * .55), 'hips': (-13 if DOG else -20) * fl - 2, 'chest': (8 if DOG else 13) * fl, 'neck': 14 - 8 * fl, 'head': -10 + 4 * fl, 'jaw': 10 if DOG else 0, 'ears': 26, 'tail': -26 if DOG else 20 + 8 * S(w), 'tail2': -30 if DOG else -10 + 10 * S(w - 1.2), 'wag': 4 * S(w), 'legs': {n: G.step(n, p + o, GR, (.04 if n[0] == 'h' else -.04) * m) for n, o in GAL}}
def idle(p):
    w = TWO * p; b = breath(p, 4 if not DOG else 6); look = ss(.30, .36, p) * ss(.62, .55, p); o = {'loc': (0, 0, -.002 * b * m), 'chest': .8 * b, 'neck': 2 * S(w) - 5 * look, 'neck_yaw': 6 * S(w) + 20 * look, 'head_yaw': 16 * look, 'head_roll': 7 * look * S(w), 'head': 1.5 * S(2 * w), 'lids': 88 * max(math.exp(-((p - .22) / .016) ** 2), math.exp(-((p - .71) / .016) ** 2)), 'jaw': (11 + 5 * S(TWO * 14 * p)) * (1 - look) if DOG else 0, 'ears': 16 * max(0, S(2 * w + 1)) ** 8}
    o.update(tail_(p, 0, 2.2) if DOG else {'wag': 16 * S(w), 'wag2': 26 * S(2 * w - 1), 'tail': 8 + 5 * S(w), 'tail2': 14 + 8 * S(2 * w)}); return o
def sit_legs(k=1.0): return {**{n: ('w', lerp(Lg(n)[0], (.150 if DOG else .098), k), Lg(n)[1], 74 * k, 0) for n in ('hL', 'hR')}, **{n: ('w', Lg(n)[0] + (.066 if DOG else .040) * k, Lg(n)[1], -4 * k, 0) for n in ('fL', 'fR')}}
SITP = (-41, -.104, .022) if DOG else (-40, -.058, .012)
def sit(p):
    w = TWO * p; b = breath(p, 5); look = ss(.40, .46, p) * ss(.80, .72, p); o = {'loc': (0, SITP[2], SITP[1] - .001 * b), 'pitch': SITP[0], 'chest': 6 + .8 * b, 'neck': 10 + 2 * S(w), 'lids': 88 * max(math.exp(-((p - .22) / .016) ** 2), math.exp(-((p - .71) / .016) ** 2)), 'neck_yaw': 8 * S(w) - 18 * look, 'head': 20 + 2 * S(2 * w), 'head_yaw': -20 * look, 'ears': 16 * max(0, S(3 * w + 1)) ** 8, 'legs': sit_legs(), 'splay': {'hL': (14, 9), 'hR': (14, 9)}}
    o.update({'jaw': 10 + 5 * S(TWO * 13 * p), 'wag': 16 * S(TWO * 5 * p), 'tail': -44, 'tail2': -10} if DOG else {'wag': 52 + 2 * S(w), 'wag2': 84 + 9 * S(2 * w), 'tail': -34, 'tail2': -14}); return o
def sleep(p):      # curled up on its side of the fire, the nose at the hocks, the tail over it
    w = TWO * p; b = breath(p, 3); ff = {n: ('fk', *G.fold(n, -28, 92, 84), 0) for n in ('fL', 'fR')}; fh = {n: ('fk', *G.fold(n, 78, -58, 92), 0) for n in ('hL', 'hR')}
    return {'lids': 98, 'loc': (0, 0, -.20 * m), 'roll': 12, 'hips_yaw': 44, 'hips_roll': 10, 'chest_yaw': -42, 'chest': 8 + .9 * b, 'neck': 62 if DOG else 66, 'neck_yaw': -62, 'head': -8, 'head_yaw': -44, 'head_roll': -10, 'ears': 12 + 24 * max(0, S(2 * w)) ** 20, **({'wag': 52, 'wag2': 8, 'tail': -126, 'tail2': 0, 'tail_roll': -82} if DOG else {'wag': 66, 'wag2': 92 + 4 * max(0, S(3 * w)) ** 6, 'tail': -34, 'tail2': -12}), 'legs': {**ff, **fh}, 'splay': {'hL': (6, 14), 'hR': (6, 4)}}
def pat(p):      # stroked: the dog leans into it, eyes up, the whole hind end wagging; the cat puts up its back and its tail and rubs its cheek along
    w = TWO * p
    if DOG: g_ = S(TWO * 4 * p); return {'loc': (.006 * g_, .006, -.012), 'pitch': 2, 'hips_yaw': 7 * g_, 'chest_yaw': -3 * g_, 'neck': -10 + 3 * S(w), 'neck_yaw': 6 * S(w), 'head': -8, 'head_roll': 9 * S(w), 'jaw': 13 + 4 * S(TWO * 7 * p), 'ears': 38, 'wag': 34 * g_, 'wag2': 26 * S(TWO * 4 * p - .8), 'tail': -4}
    return {'lids': 58, 'loc': (0, 0, .010 + .008 * S(w)), 'pitch': -3 * S(w), 'hips': 13 + 5 * S(w), 'chest': -11 - 5 * S(w), 'neck': -6 + 6 * S(w), 'neck_yaw': 12 * S(w), 'head': 4 - 8 * S(w), 'head_roll': 20 * S(w), 'head_yaw': 8 * S(w), 'ears': 20, 'tail': 62, 'tail2': 22 + 10 * S(2 * w), 'wag': 5 * S(2 * w), 'wag2': 18 * S(2 * w - 1), 'legs': {}}
def graze(p): w = TWO * p; n_ = S(TWO * 7 * p); return {'loc': (0, -.01 * m, -.025 * m), 'pitch': 9, 'chest': 8, 'neck': (58 if DOG else 50) + 2 * n_, 'neck_yaw': 15 * S(w), 'head': -30 + 3 * n_, 'head_yaw': 10 * S(w + .7), **(tail_(p, 0, 2.0) if DOG else {'tail': -8, 'tail2': 20, 'wag': 10 * S(w)}), 'legs': {'fL': ('w', Lg('fL')[0] - .03 * m, Lg('fL')[1], 6, 0), 'fR': ('w', Lg('fR')[0] + .02 * m, Lg('fR')[1], -4, 0)}}
def bark(p):      # twice, the forefeet almost off the ground, the head thrown up
    v = sum(math.exp(-((p - t) / .10) ** 2) for t in (.24, .70)); return {'loc': (0, .012 * v, .006 * v - .008), 'pitch': -5 * v, 'neck': -14 * v + 2, 'head': -6 * v, 'jaw': 30 * v, 'ears': 12 * v, 'tail': -6, 'wag': 6 * S(TWO * 3 * p), 'legs': {n: ('w', Lg(n)[0] - .006 * v, Lg(n)[1] + .012 * v, -8 * v, 6 * v) for n in ('fL', 'fR')}}
CLIPS = [('idle', 180, idle, True), ('walk', N_['walk'], walk, True), ('run', N_['run'], run, True), ('sit', 180, sit, True), ('sleep', 150, sleep, True), ('pat', 60, pat, True), ('graze', 90, graze, True)] + ([('trot', N_['trot'], trot, True), ('bark', 26, bark, False)] if DOG else [])
for nm, n_, fn, lp in CLIPS: G.clip(nm, n_, fn, lp)
G.settle('sleep', al.p, A_n, W_, at=-.006 * m); G.check(al.p, A_n, W_, None); export(G, OUT)

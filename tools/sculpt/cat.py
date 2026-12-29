"""blender -b --factory-startup -P tools/sculpt/cat.py -- cat <out.glb> : the villages' cat, the long-haired one of the north (2026-12-29; until then it was the dog of pets.py with other numbers, and Robin
said it "looks a bit weird" and "walks weird"). 27 cm at the shoulder. One body and three coats, each a mesh of its own on the same bones: cat_tabby, cat_red, cat_pied.
On quad.py's rig, with what a cat has besides: shoulder blades that rise in turn (bladeL, bladeR), a tail of five joints, legs that swing in under the body so that the feet go nearly in one line, and a
head that keeps its bearing whatever the back does. Clips: idle, walk, run, sit, sleep, pat, and leap and drop (up on a crate, down from it). Metres, z up, the nose toward -y.
ONE=tabby makes one coat only, quicker to look at."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from quad import *
from man import trim
OUT = sys.argv[sys.argv.index('--') + 1:][1]; R = np.random.RandomState(5); ONE = os.environ.get('ONE')
S, C = math.sin, math.cos

# ---------------------------------------------------------------- the bones

HEAD = [(-.182, .281), (-.264, .259)]
RIG = dict(body=(0, .212), hips=(.065, .214), chest=(-.030, .214), trunk=((-.125, .200), (.150, .212)), neck=[(-.118, .232), HEAD[0]], head=HEAD, tail=[(.176, .236), (.236, .232), (.296, .230)],
           hind=[(.138, .216), (.076, .148), (.170, .082), (.147, .014), (.118, .007)], hx=.034, front=[(-.108, .216), (-.078, .143), (-.092, .053), (-.106, .014), (-.132, .007)], fx=.029)
TAIL = [(.176, .236), (.236, .232), (.296, .230), (.356, .230), (.416, .231), (.470, .233)]      # as it is made: straight out behind
BLADE = ((.021, -.086, .214), (.021, -.080, .256))

HK = 1.13                                              # the head a little larger than life, or nobody would see its face
HM, HT = rot(math.atan2(HEAD[0][1] - HEAD[1][1], HEAD[1][0] * -1 + HEAD[0][0])), V(0, *HEAD[0])
out_of_head = lambda q: HT + HM @ (V(*q) * .01 * HK)
into_head = lambda P: (P - HT) @ HM / (.01 * HK)
put = lambda s: place(s, HM, HT, .01 * HK)
EYE, ER = V(1.72, -4.50, .95), .98                     # in the head's own centimetres, as all of the head is
EAR = (V(2.20, -1.35, 2.5), V(3.35, -1.0, 5.80))
RIG['ear'] = (tuple(out_of_head(EAR[0] - V(0, 0, .3))), tuple(out_of_head(EAR[1])))
RIG['eye'] = (tuple(out_of_head(EYE)), tuple(out_of_head(EYE + V(0, -1, 0))))

class Cat(Quad):
    def __init__(s, spec):
        super().__init__(spec); bpy.ops.object.mode_set(mode='EDIT'); a = s.arm.data; E = a.edit_bones
        def bone(n, h, t, par): b = E.new(n); b.head = Vector(h); b.tail = Vector(t); b.parent = E[par]
        for i in range(2, 5): bone('tail%d' % (i + 1), (0, *TAIL[i]), (0, *TAIL[i + 1]), 'tail2' if i == 2 else 'tail%d' % i)
        for d, sx in (('L', 1), ('R', -1)): bone('blade.' + d, (BLADE[0][0] * sx, *BLADE[0][1:]), (BLADE[1][0] * sx, *BLADE[1][1:]), 'chest')
        bpy.ops.object.mode_set(mode='OBJECT'); s.rest = {b.name: b.matrix_local.to_3x3() for b in a.bones}; s.JB = {b.name: (np.array(b.head_local), np.array(b.tail_local)) for b in a.bones}; s.short = {}
        for pb in s.arm.pose.bones: pb.rotation_mode = 'QUATERNION'
    def pose(s, f, P):
        """P: loc, pitch, yaw, roll of the body; hips, chest (_yaw, _roll); neck (_yaw); gaze (pitch, yaw, roll of the head in the world); tail: five (lift, to its left) in degrees, each from the one before it; or laid: the same against the ground (0 straight behind it, 90 to its left, 180 forward);
        blade {L, R: metres it stands up}; glide {fL, fR: metres the shoulder has slid along the ribs, back over nought}; ears; lids; legs {n: ('w', x, y, z of the ball in the world, cannon off its rest, the toes' pitch), ('l', the same by the body), ('fk', three bones, toes, swung out, hung out)}"""
        g = P.get; loc = Vector(g('loc', (0, 0, 0))); Rb = RZ(g('yaw', 0.)) @ RY(g('roll', 0.)) @ RX(g('pitch', 0.)); pb = s.arm.pose.bones['body']; pb.location = s.rest['body'].inverted() @ loc; pb.keyframe_insert('location', frame=f); s.turn('body', Rb, f)
        about = lambda p, M, l=Vector((0, 0, 0)): Matrix.Translation(l) @ Matrix.Translation(p) @ M.to_4x4() @ Matrix.Translation(-p); Mb = about(s.piv['body'], Rb, loc); M, W = {}, {}
        for n in ('hips', 'chest'): q = RZ(g(n + '_yaw', 0.)) @ RY(g(n + '_roll', 0.)) @ RX(g(n, 0.)); s.turn(n, q, f); M[n] = Mb @ about(s.piv[n], q); W[n] = Rb @ q
        nk = RZ(g('neck_yaw', 0.)) @ RX(g('neck', 0.)); s.turn('neck', nk, f); p_, y_, r_ = g('gaze', (0, 0, 0)); s.turn('head', (W['chest'] @ nk).inverted() @ RZ(y_) @ RY(r_) @ RX(p_), f)
        e = g('ears', 0.); e = e if isinstance(e, tuple) else (e, e)
        for d, sx, k in (('L', 1, 0), ('R', -1, 1)):
            s.turn('ear.' + d, RX(-e[k]) @ RY(sx * e[k] * .45), f); s.turn('eye.' + d, RX(g('lids', 0.) * .88 - 58), f)
            b = s.arm.pose.bones['blade.' + d]; h = g('blade', {}).get(d, 0.); b.location = s.rest['blade.' + d].inverted() @ Vector((0, g('glide', {}).get('f' + d, 0.) * .8, h)); b.keyframe_insert('location', frame=f); s.turn('blade.' + d, RX(-600 * h), f)
        at = W['hips']
        for i, (up, side) in enumerate(g('laid') or g('tail', [(0, 0)] * 5)): q = at.inverted() @ RZ(-side) @ RX(up) if 'laid' in P else RZ(-side) @ RX(up); at = at @ q; s.turn('tail' if i == 0 else 'tail%d' % (i + 1), q, f)
        for n, L in s.legs.items():
            q = g('legs', {}).get(n) or ('w', L['x'], L['J'][3][0], L['J'][3][1], 0, 0); pr = L['parent']; bend = 1 if L['kind'] == 'h' else -1; sx = 1 if L['x'] > 0 else -1
            if q[0] == 'fk': D = q[1:4]; Up = RZ(sx * q[5]) @ RY(-sx * q[6]); s.turn(n + '_up', Up @ RX(-D[0]), f); toe = RX(q[4])
            else:
                t = Vector(q[1:4]); t = M[pr].inverted() @ t if q[0] == 'w' else t; gl = g('glide', {}).get(n, 0.); t.y -= gl; J0 = L['J'][0]; dx, dz = t.x - L['x'], t.z - J0[1]; can = L['rest'][2] + math.radians(q[4] + (g('pitch', 0.) + g(pr, 0.) if q[0] == 'w' else 0))
                w = (t.y, J0[1] - math.hypot(dx, dz)); Up = RY(math.degrees(math.atan2(-dx, -dz))); D = s.solve(L, w, can, bend)
                l3 = L['len'][2]; s.short[n] = max(s.short.get(n, (0, 0)), (round(1000 * (math.hypot(w[0] + S(can) * l3 - J0[0], w[1] + C(can) * l3 - J0[1]) - sum(L['len'][:2]) * .998), 1), f))
                s.turn(n + '_up', Up @ RX(-D[0]), f); toe = ((W[pr] if q[0] == 'w' else Matrix.Identity(3)) @ Up @ RX(-sum(D))).inverted() @ RX(q[5])
            if n[0] == 'f': b = s.arm.pose.bones[n + '_up']; b.location = s.rest[n + '_up'].inverted() @ Vector((0, g('glide', {}).get(n, 0.), 0)); b.keyframe_insert('location', frame=f)
            s.turn(n + '_lo', RX(-D[1]), f); s.turn(n + '_ft', RX(-D[2]), f); s.turn(n + '_to', toe, f)
G = Cat(RIG)

# ---------------------------------------------------------------- the body: a long narrow one, high behind, in long fur

f = Field((-.10, -.26, -.006), (.10, .53, .34), .0026); H = f.ell
for i, (c, r) in enumerate([((0, -.078, .188), (.044, .090, .060)), ((0, .030, .192), (.044, .110, .050)), ((0, .116, .206), (.042, .074, .050)), ((0, -.080, .224), (.026, .058, .029)), ((0, .122, .224), (.030, .056, .031)), ((0, .026, .214), (.030, .110, .036))]): H(c, r, .028 if i else 0)
for s in (-1, 1): H((s * .028, -.098, .192), (.022, .042, .055), .024); H((s * .029, .120, .186), (.027, .056, .060), .024); H((s * .020, -.082, .243), (.011, .036, .017), .014)      # shoulder, haunch, the blade's edge
f.chain([(0, -.095, .222), (0, -.140, .252), (0, -.168, .275), (0, -.186, .289)], [.041, .034, .029, .027], .026, flat=.94, up=(1, 0, 0))
H((0, -.142, .208), (.034, .034, .046), .028); H((0, -.146, .238), (.046, .030, .036), .026); H((0, -.112, .164), (.029, .040, .034), .026)      # the ruff: a bib before him, a collar round
H((0, .005, .154), (.028, .100, .024), .028)      # the long fur under him
f.chain([(0, *p) for p in [(.165, .232), *TAIL[1:]]], [.017, .022, .026, .027, .023, .011], .018)
HR, FR = [.034, .0255, .0135, .0112, .0118], [.024, .0185, .0122, .0112, .0122]
for s in (-1, 1):
    for J, x, rr in ((RIG['hind'], RIG['hx'], HR), (RIG['front'], RIG['fx'], FR)):
        P = [(s * x, J[0][0], J[0][1] - .012), (s * x, *J[1]), (s * x, *J[2]), (s * x, (J[2][0] + J[3][0]) / 2, (J[2][1] + J[3][1]) / 2), (s * x, *J[3])]; f.chain(P, [rr[0], rr[1], rr[2], rr[3], rr[4]], .016)
        paw(f, s * x, J[3][0] - .006, .0068, .029, .034, None, k=.0035)
    H((s * .034, .158, .168), (.017, .030, .046), .022); H((s * .029, -.070, .146), (.014, .020, .024), .014)      # its breeches, the fur at the elbow
f.halve(2, 0, 1)
f.push(lambda X, Y, Z: .0042 * (noise(X * 62, Y * 20, Z * 34 + Y * 18) - .5) * ss(.10, .16, Z))
k = whole(f.mesh(12500, keep=lambda p: ss(.07, .02, p[:, 2]) * .4)); k.normals()

# ---------------------------------------------------------------- the head, in centimetres from where it sits on the neck: round, a short broad muzzle, large ears, eyes like almonds

h = Field((-5.8, -8.6, -4.4), (5.8, 3.4, 7.4), .10); E = h.ell
E((0, -2.4, .95), (3.35, 3.35, 2.75)); h.limb((0, -4.6, 1.70), (0, -6.62, .22), 1.05, .62, .9, flat=.85, up=(0, -.6, 1)); E((0, -5.75, -1.30), (.85, .85, .55), .45)      # skull, bridge, chin
def eye_frame(s):
    """the way it looks, and in its own plane outward along the almond and up"""
    A = V(s * .40, -1, .10); A /= np.linalg.norm(A); U = np.cross(V(0, 0, 1), A) * -1; U = U * np.sign(U[0]) * s; U /= np.linalg.norm(U); Wv = np.cross(A, U); Wv *= np.sign(Wv[2]); t = math.radians(13); return A, U * C(t) + Wv * S(t), Wv * C(t) - U * S(t)
for s in (-1, 1):
    E((s * 2.15, -2.9, -.50), (1.75, 2.1, 1.75), .9); E((s * .86, -6.12, -.62), (1.06, 1.00, .80), .35); E((s * 1.75, -4.15, 1.05), (1.30, 1.10, 1.15), .5)      # cheek, whisker pad, round the eye
    A_, U_, W_ = eye_frame(s); c = EYE * V(s, 1, 1); E(c + A_ * .92, (.98, .70, 1.05), .10, R=np.stack([U_, W_, A_], 1), cut=True)
    a, b = EAR[0] * V(s, 1, 1), EAR[1] * V(s, 1, 1); up = (s * .55, 1, 0); T = (0, .35, .7, 1)
    h.chain([lerp(a, b, t) for t in T], [2.05, 1.62, .92, .18], .7, flat=.36, up=up); fw = V(s * .42, -.80, 0); h.chain([lerp(a, b, t) + fw * q for t, q in zip((.12, .42, .74, .90), (.95, .85, .60, .35))], [1.50, 1.18, .62, .14], .15, flat=.62, up=up, cut=True)
E((0, -7.22, -.02), (.50, .34, .30), .16); E((0, -7.25, -.62), (.07, .5, .5), .12, cut=True)      # nose, the cleft under it
q = whole(h.mesh(6000, keep=lambda p: ss(-3.0, -5.0, p[:, 1]) * .5)); q.normals()

# ---------------------------------------------------------------- which corner goes with which bone

RAD = dict(trunk=.052, neck=(.044, .034), head=.030, tail=.019, tail2=.024, tail3=.026, tail4=.025, tail5=.018)
for s in 'LR': RAD.update({'h%s_up' % s: HR[0] * .9, 'h%s_lo' % s: HR[1] * .75, 'h%s_ft' % s: HR[3], 'h%s_to' % s: .012, 'f%s_up' % s: FR[0], 'f%s_lo' % s: FR[1] * .9, 'f%s_ft' % s: FR[3], 'f%s_to' % s: .012})
A = [b.name for b in G.arm.data.bones]; W = weigh(G, k.p, RAD, .011); ch = W[A.index('chest')]
for n, sx in (('blade.L', 1), ('blade.R', -1)): m = ch * ss(.222, .244, k.p[:, 2]) * ss(-.150, -.110, k.p[:, 1]) * ss(-.020, -.050, k.p[:, 1]) * ss(-.004, .012, k.p[:, 0] * sx); W[A.index(n)] += m; W[A.index('chest')] -= m
W = smooth_w(k, W, 5)
L_ = q.p.copy(); WH = solo(G, 'head', q.p); bk = ss(-1.2, 1.2, L_[:, 1]) * ss(4, 2, L_[:, 2]) * .6; WH[A.index('neck')] = bk; WH[A.index('head')] = 1 - bk
for sx, n in ((1, 'ear.L'), (-1, 'ear.R')): e = ss(2.9, 4.3, L_[:, 2]) * (np.sign(L_[:, 0]) == sx) * ss(1.0, 1.8, np.abs(L_[:, 0])); WH *= 1 - e; WH[A.index(n)] += e
put(q); q.normals()

# ---------------------------------------------------------------- the coats

COATS = dict(      # body, stripes, pale, warm; how much there is of the stripes; pied; the iris
    tabby=('#8b775c', '#362b23', '#dccfb6', '#a5855d', 1.0, 0, '#a7a049'),
    red=('#bf8048', '#7c3f1b', '#eddcbe', '#cc9054', 1.0, 0, '#c08f3a'),
    pied=('#2c2623', '#1d1917', '#ebe4d6', '#3d322b', 0, 1, '#a3a650'))
def grain(p): return fbm(p[:, 0] * 22 + 5, p[:, 1] * 16, p[:, 2] * 22), noise(p[:, 0] * 120, p[:, 1] * 30, p[:, 2] * 90 + p[:, 1] * 40)
def paint(p, K):
    """the body, from where a point lies"""
    BODY, DARK, PALE, WARM = [hx(c) for c in K[:4]]; mark, pied = K[4:6]; x, y, z = np.abs(p[:, 0]), p[:, 1], p[:, 2]; g, st = grain(p); mix = lambda c, d, w: lerp(c, d, np.clip(w, 0, 1)[:, None])
    c = mix(np.broadcast_to(BODY, p.shape), WARM, ss(.40, .70, g) * .35); c = mix(c, BODY * .72, ss(.215, .262, z) * ss(.17, .15, y) * .55 * (mark > 0)); tail = ss(.175, .200, y) * ss(.17, .19, z)
    leg = ss(.150, .125, z); wave = y * 27 + .55 * np.sin(z * 24 + y * 7) + .8 * (g - .5)      # its ribs: dark lines down the flanks, broken here and there
    rib = ss(.50, .82, .5 + .5 * np.sin(TWO * wave)) * ss(.140, .170, z) * (1 - tail) * ss(.16, .40, noise(p[:, 0] * 10 + 9, y * 16, z * 22) + .12); back = ss(.016, .006, x) * ss(.225, .240, z) * (1 - tail) * ss(-.150, -.120, y)
    ring = ss(.45, .85, .5 + .5 * np.sin(TWO * (z * 42 + 1.2 * (g - .5)))) * leg * ss(.034, .050, z) * .75; tring = ss(.45, .80, .5 + .5 * np.sin(TWO * (y * 19 + .2))) * tail * .85 + ss(.435, .455, y)
    c = mix(c, DARK, np.maximum.reduce([rib * .80, back * .85, ring, np.minimum(tring, .95)]) * mark)
    low = ss(.170, .140, z + .10 * np.maximum(0, y - .05)) * (1 - leg * (.70 + .30 * ss(.02, .03, x))) * ss(.045, .020, x) + ss(-.128, -.158, y) * ss(.285, .250, z) * ss(.055, .030, x) + ss(.044, .022, z); c = mix(c, PALE, low.clip(0, 1) * (.88 if not pied else 0) * (1 - tail))
    if pied: line = .176 + .10 * (fbm(p[:, 0] * 11 + 3, y * 9, z * 9) - .5) + .040 * ss(-.05, -.13, y) - .045 * ss(.06, .14, y); c = mix(c, PALE, ss(.004, -.006, z - line) * (1 - tail) + ss(-.125, -.150, y + .02 * (g - .5)) * ss(.300, .280, z) + ss(.448, .458, y + .012 * (g - .5)))
    return np.clip(c * (.91 + .18 * st)[:, None], 0, 1)
def face(p, n, l, K):
    """the head; l: the same points in its own centimetres"""
    BODY, DARK, PALE, WARM = [hx(c) for c in K[:4]]; mark, pied = K[4:6]; X, Y, Z = np.abs(l[:, 0]), l[:, 1], l[:, 2]; g, st = grain(p); mix = lambda c, d, w: lerp(c, d, np.clip(w, 0, 1)[:, None])
    c = mix(np.broadcast_to(BODY, p.shape), WARM, ss(.40, .70, g) * .5); ear = ss(3.1, 4.2, Z)
    em = ss(.55, .85, .5 + .5 * np.cos(TWO * l[:, 0] * .72)) * ss(1.7, 2.5, Z) * (1 - ear) * ss(1.5, -.5, Y); cheek = np.exp(-((Z - .35 + .30 * (X - 2.6)) / .24) ** 2) * ss(2.5, 2.9, X) + np.exp(-((Z + .75 + .25 * (X - 2.6)) / .22) ** 2) * ss(2.3, 2.8, X); c = mix(c, DARK, (em * .75 + cheek * .8) * mark)      # the M on its brow, the lines from its eyes
    if pied: c = mix(c, PALE, ss(.35, .0, X - .55 - .42 * np.maximum(0, -Z + .9) - .25 * (g - .5)) * ss(-2.2, -3.4, Y) * ss(3.0, 2.2, Z) + ss(-.9, -1.5, Z) * ss(1.5, 0, Y))      # a blaze that widens over the muzzle
    else: c = mix(c, PALE, ss(-4.9, -5.6, Y) * ss(.55, -.15, Z) * .95 + ss(-1.0, -1.9, Z) * ss(1.5, -.5, Y) * .85)
    d = np.sqrt(((X - EYE[0]) / 1.55) ** 2 + ((Z - EYE[2] - .12) / 1.20) ** 2); c = mix(c, PALE if not pied else c, ss(1.12, .85, d) * ss(-3.4, -4.2, Y) * .60 * (1 - pied))      # paler round the eye
    f_ = ss(.0, -.45, n @ HM[:, 1]); inner = ss(3.0, 3.8, Z) * f_; c = mix(c, DARK * 1.25 if not pied else DARK, ear * (1 - f_) * .45); c = mix(c, hx('#c49080'), inner * .75)
    c = mix(c, hx('#a8655a') if not pied else hx('#8c5a52'), ss(.52, .40, X) * ss(-7.10, -7.25, Y) * ss(-.34, -.22, Z)); return np.clip(c * (.93 + .14 * st)[:, None], 0, 1)

def flow(P, N):
    """which way the fur lies: back along the body and down it, down the bib, along the tail"""
    y, z = P[:, 1], P[:, 2]; d = np.zeros_like(P); d[:, 1] = 1; d[:, 2] = -.30 - .75 * ss(.20, .15, z); bib = ss(-.10, -.15, y) * ss(-.1, -.7, N[:, 1]); d[:, 1] = lerp(d[:, 1], .15, bib); d[:, 2] = lerp(d[:, 2], -1, bib)
    t = ss(.170, .195, y) * ss(.18, .20, z); d[:, 1] = lerp(d[:, 1], 1, t); d[:, 2] = lerp(d[:, 2], 0, t); return d
hair = lambda P, N: np.stack([np.sign(P[:, 0]) * .40, P[:, 0] * 0 + 1, P[:, 0] * 0 - .45], 1) @ HM.T

def an_eye(s, iris):
    """a ball with a standing pupil, its lids an almond drawn dark round it"""
    A_, U_, W_ = eye_frame(s); c = EYE * V(s, 1, 1); I = hx(iris); r = ER; out = []; m = 20; p, col, fa = [], [], []
    pe = lambda g: .62 / math.hypot(C(g) / .38, S(g) / .86)      # where the pupil ends, in radians from the middle of the ball
    ring = [(lambda g: .001, '#0f0b09'), (pe, '#0f0b09'), (lambda g: pe(g) + .02, I * .82), (lambda g: .74, I * 1.12), (lambda g: .98, I * .66), (lambda g: 1.03, '#17100c'), (lambda g: 1.75, '#17100c')]
    for t, k_ in ring:
        for j in range(m): g = j / m * TWO; a = t(g); p.append(c + r * (A_ * C(a) + (U_ * C(g) + W_ * S(g)) * S(a))); col.append((hx(k_) if isinstance(k_, str) else k_) * (1 - .22 * max(0, S(g)) if not isinstance(k_, str) else 1))
    for i in range(len(ring) - 1): fa += [(i * m + j, i * m + (j + 1) % m, (i + 1) * m + (j + 1) % m, (i + 1) * m + j) for j in range(m)]
    e = Skin.of(np.array(p), fa); e.c = np.clip(np.array(col), 0, 1); out.append(e); g_ = ball(c + (A_ * .85 + W_ * .33 + V(.18, 0, 0)) * r, r * .14, 1, (1, 1, 1), 6, 4, 0, 0); g_.c[:] = 1; out.append(g_)
    rim = lambda u, w: c + r * 1.03 * (U_ * u + W_ * w + A_ * math.sqrt(max(.02, 1 - u * u - w * w))); T = np.linspace(-.90, .90, 9); dk = lambda t, a, P: np.broadcast_to(hx('#1d1410'), P.shape)
    out.append(tube([rim(u, .60 * (1 - (u / .90) ** 2) ** .75) for u in T], [.05, .10, .13, .14, .15, .15, .15, .13, .06], 5, 12, dk)); out.append(tube([rim(u, -.46 * (1 - (u / .90) ** 2) ** .75) for u in T], [.05, .08, .09, .09, .09, .09, .09, .09, .06], 5, 12, dk)); return out

def skins(K):
    """all that one coat is made of: (skin, its bones)"""
    parts = []; R.seed(5); kk = Skin(k.p.copy(), k.f.copy()); kk.normals(); kk.c = paint(kk.p, K); kk.shade(f, .022, (.55, .50, .54), .10); parts.append((kk, W)); qq = Skin(q.p.copy(), q.f.copy()); qq.normals(); qq.c = face(qq.p, qq.n, L_, K); parts.append((qq, WH))
    dark = lambda t, a, P: np.broadcast_to(hx('#33211c'), P.shape); fixed = lambda t: (put(t), t.normals(), parts.append((t, solo(G, 'head', t.p))))
    for s in (-1, 1):
        for e in an_eye(s, K[6]): fixed(e)
        fixed(tube([V(0, -7.22, -.32), V(s * .03, -7.16, -.74), V(s * .44, -7.02, -1.08), V(s * 1.00, -6.60, -1.10), V(s * 1.45, -5.95, -.92)], [.05, .06, .06, .05, .02], 4, 9, dark))      # its mouth
        for i in range(4): a = V(s * 1.20, -6.65, -.62 + .20 * i); fixed(tube([a, a + V(s * 2.0, -.15, .16 * (i - 1.5) + .10), a + V(s * 4.4, .55, .42 * (i - 1.5) - .25)], [.030, .024, .006], 3, 5, hx('#efe8da')))
        # the lid: a cap that lies up under the brow until it blinks
        c = out_of_head(EYE * V(s, 1, 1)); r_ = ER * 1.13 * .01 * HK; ld = ball(c, r_, 1, (1, 1, 1), 24, 20, 0, 0); ld = trim(ld, lambda p: (p[:, 2] - c[2]) / r_ > -.02); ld.normals(); ld.c = lerp(np.broadcast_to(hx(K[0]) if K[5] else lerp(hx(K[0]), hx(K[2]), .55), ld.p.shape), hx('#1d1410'), ss(.20, .13, (ld.p[:, 2] - c[2]) / r_)[:, None]); parts.append((ld, solo(G, 'eye.' + ('L' if s > 0 else 'R'), ld.p)))
    # locks: their ends have the colour of the place they reach to, so that the stripes stay sharp
    def add(n, where, ln, wd, way=flow, on=(kk, W), reach=.40, by=None, **o):
        L = ln if callable(ln) else (lambda P: np.full(len(P), ln))
        def tip(P, N, c): d = way(P, N); d = d / (np.linalg.norm(d, axis=1, keepdims=True) + 1e-9); Q = P + d * (L(P) * reach)[:, None]; return lerp(c, by(Q, N) if by else paint(Q, K), .7) * 1.05
        parts.append(coat(*on, R, n, where, way, ln, wd, tip, tap=1, **o))
    tail = lambda p: ss(.170, .190, p[:, 1]) * ss(.185, .200, p[:, 2])
    add(760, lambda p, n: ss(.135, .160, p[:, 2]) * ss(-.150, -.100, p[:, 1]) * (1 - tail(p)) * ss(.275, .262, p[:, 2]), .027, .0130, lift=.13, sink=.0012, soft=.96, stray=.14, thick=.20)      # what lies close along it
    add(300, lambda p, n: ss(-.075, -.115, p[:, 1]) * ss(.150, .175, p[:, 2]) * ss(.300, .285, p[:, 2]), lambda P: .034 + .014 * ss(.26, .20, P[:, 2]), .0125, lift=.20, sink=.003, mids=2, soft=.90, stray=.16, thick=.25)      # the ruff
    add(150, lambda p, n: ss(.165, .150, p[:, 2]) * ss(.120, .130, p[:, 2]) * ss(-.12, -.09, p[:, 1]) * ss(.120, .100, p[:, 1]) * ss(.045, .03, np.abs(p[:, 0])), .030, .0115, lift=.22, sink=.003, soft=.9, stray=.18, thick=.25)      # under its belly
    add(130, lambda p, n: ss(.130, .150, p[:, 1]) * ss(.105, .125, p[:, 2]) * ss(.215, .190, p[:, 2]) * ss(-.2, .4, n[:, 1]), .040, .0125, way=lambda P, N: np.stack([P[:, 0] * 0, P[:, 0] * 0 + .55, P[:, 0] * 0 - 1], 1), lift=.24, sink=.003, mids=2, soft=.9, stray=.16, thick=.25)      # breeches
    add(420, lambda p, n: tail(p) * ss(.176, .200, p[:, 1]), lambda P: .032 + .014 * ss(.20, .32, P[:, 1]) - .016 * ss(.40, .47, P[:, 1]), .0120, lift=.17, sink=.002, mids=2, soft=.92, stray=.14, thick=.25)      # its plume
    fc = lambda Q, N: face(Q, N, into_head(Q), K); lo = lambda p: into_head(p)
    add(120, lambda p, n: ss(2.3, 2.9, np.abs(lo(p)[:, 0])) * ss(2.2, 1.2, lo(p)[:, 2]) * ss(-4.6, -3.6, lo(p)[:, 1]) * ss(1.2, .2, lo(p)[:, 1]), .021, .0095, way=hair, on=(qq, WH), by=fc, lift=.20, sink=.002, soft=.9, thick=.25)      # its cheeks
    add(90, lambda p, n: ss(2.6, 1.6, lo(p)[:, 2]) * ss(-1.6, -.8, lo(p)[:, 1]) + ss(-1.0, -1.7, lo(p)[:, 2]) * ss(-4.2, -3.4, lo(p)[:, 1]), .022, .0100, way=hair, on=(qq, WH), by=fc, lift=.14, sink=.0015, soft=.94, thick=.2)      # over the seam with the neck
    for s in (-1, 1):      # tufts: on the ears' tips and before their openings
        a, b = EAR[0] * V(s, 1, 1), EAR[1] * V(s, 1, 1); E_ = 'ear.' + ('L' if s > 0 else 'R'); c0 = hx(K[1]) * 1.1; pale = lerp(hx(K[2]), hx('#c49080'), .55)
        for P, w, col in [([b - V(s * .10, 0, .7), b + V(s * .06, .05, .05), b + V(s * .24, .30, .62)], .14, c0)] + [([a + V(s * (-.75 + .30 * i), -.55 + .05 * i, .6 - .06 * i), a + V(s * (-.45 + .33 * i), -.85, 1.25), a + V(s * (.10 + .36 * i), -.62, 2.25 - .20 * i)], .115, lerp(pale, hx('#c49080'), .12 * abs(i - 2))) for i in range(5)]:
            t = lock([V(*p) for p in P], [w, w, .02], [.06, .06, .01], V(0, -1, .1), 4, .35, 4); t.c = np.broadcast_to(col, t.p.shape).copy(); put(t); t.normals(); parts.append((t, solo(G, E_, t.p)))
    return parts
al = W_all = names = None
for nm, K_ in COATS.items():
    if ONE and nm != ONE: continue
    al, names, W_all = bind(G, skins(K_), 'cat_' + nm)

# ---------------------------------------------------------------- how it goes

X0 = {n: L['x'] for n, L in G.legs.items()}; Y0 = {n: L['J'][3][0] for n, L in G.legs.items()}; Z0 = .014; side = lambda n: 1 if X0[n] > 0 else -1
WALK = dict(N=19, v=.60, beta=.64)       # poses a round, metres a second it is made for (CAT.walk in src/pets.gd), how much of the round a foot stands
RUN = dict(N=20, v=1.85, beta=.21)        # half as fast as it runs: the game plays it twice as quick, and has twice as many poses to go by
for g_ in (WALK, RUN): g_['S'] = g_['v'] * g_['beta'] * g_['N'] / 30
# when each foot comes down: left hind, left fore, right hind, right fore, a quarter of a round between them. The hind foot comes into the mark the fore foot of its side has just left
DOWN = dict(hL=0., fL=.25, hR=.5, fR=.75); GALLOP = dict(hL=0., hR=.09, fL=.44, fR=.56)
def foot(n, u, g, ahead, near, high, cans, toes, late=1.0):
    """a foot's round, u from when it comes down: it stands and is carried back under him, then lifted, swung ahead a little outward, and set down softly, already on its way back"""
    u %= 1; b, s_ = g['beta'], g['S']; sw = 1 - b; y0 = Y0[n] + ahead; can = per(cans)(u); toe = np.interp(u, *zip(*toes))
    a = math.radians(max(0, toe)); dy, dz = -.028 + .028 * C(a) - .014 * S(a), .028 * S(a) + .014 * C(a) - .014      # it rolls over its toes and leaves them where they stand
    if u < b: return ('w', side(n) * near, y0 - s_ / 2 + s_ * u / b + dy, Z0 + dz, can, toe)
    v = (u - b) / sw; m = s_ / b * sw; y = (2 * v ** 3 - 3 * v * v + 1) * s_ / 2 + (v ** 3 - 2 * v * v + v) * m + (3 * v * v - 2 * v ** 3) * -s_ / 2 + (v ** 3 - v * v) * m; q = max(0, 1 - v / .45) ** 1.3; return ('w', side(n) * (near + .008 * S(math.pi * v)), y0 + y + dy * q, Z0 + dz * q + high * S(math.pi * v ** late) ** 1.25, can, toe)
def walking(n, p):
    b, sw = WALK['beta'], 1 - WALK['beta']; u = p - DOWN[n]
    if n[0] == 'h': return foot(n, u, WALK, .008, .011, .021, [(0, 9), (b * .5, 0), (b * .85, -22), (b, -40), (b + sw * .35, -46), (b + sw * .8, 4)], [(0, 0), (b * .86, 0), (b, 22), (b + sw * .3, 46), (b + sw * .75, 8), (1, 0)], .85)
    return foot(n, u, WALK, -.014, .010, .030, [(0, 10), (b * .5, -4), (b * .85, -24), (b, -44), (b + sw * .38, -86), (b + sw * .72, -30), (b + sw * .92, 8)], [(0, 0), (b * .86, 0), (b, 24), (b + sw * .35, 78), (b + sw * .75, 20), (1, 0)], .78)
def running(n, p):
    b, sw = RUN['beta'], 1 - RUN['beta']; u = p - GALLOP[n]
    if n[0] == 'h': return foot(n, u, RUN, .000, .020, .055, [(0, 22), (b * .5, 0), (b, -40), (b + sw * .35, -50), (b + sw * .8, 22)], [(0, 0), (b * .8, 0), (b, 26), (b + sw * .3, 60), (b + sw * .75, 10), (1, 0)], .85)
    return foot(n, u, RUN, .024, .018, .062, [(0, 14), (b * .5, -8), (b, -46), (b + sw * .4, -92), (b + sw * .75, -28), (b + sw * .92, 12)], [(0, 0), (b * .8, 0), (b, 26), (b + sw * .35, 84), (b + sw * .75, 24), (1, 0)], .80)
glide = lambda n, q, k: k * (q[2] - Y0[n])
def curve(up, wag=(0,) * 5): return list(zip(up, wag))
def sway(p, k, late=.75, n=1, bow=(.5, .8, 1.0, 1.2, 1.3)): return [k * b_ * S(TWO * n * p - late * i) for i, b_ in enumerate(bow)]
blink = lambda p, *at: 100 * max(math.exp(-((p - a) / .014) ** 2) for a in at)
flick = lambda p, at: 26 * math.exp(-((p - at) / .010) ** 2)
def walk(p):
    w = TWO * p; bl = lambda n: .0065 * C(w - TWO * (DOWN[n] + .36)) + .001; hp, cp = .8 * S(2 * w), -.6 * S(2 * w + .5)
    return dict(loc=(.0035 * S(w - TWO * .10), 0, -.0075 - .0018 * C(2 * w - .6)), pitch=1.0, hips=hp, chest=3 + cp, hips_yaw=-6.5 * C(w), chest_yaw=-5.0 * S(w), hips_roll=3.2 * C(w - TWO * .82), chest_roll=2.4 * C(w - TWO * .07), neck=17, neck_yaw=3.2 * S(w), gaze=(4 + .8 * S(2 * w + 1), 0, 0),
                blade=dict(L=bl('fL'), R=bl('fR')), tail=curve((36, 27, 14, -20, -34), sway(p, 3.0)), glide={n: glide(n, walking(n, p), .30) for n in ('fL', 'fR')}, legs={n: walking(n, p) for n in DOWN})
def run(p):
    w = TWO * p; fl = C(w - TWO * .90)      # 1: gathered, the hind feet far under it; -1: stretched out
    return dict(loc=(0, 0, -.022 + .015 * S(w - TWO * .62)), pitch=5.5 * S(w - TWO * .62), hips=-5 - 23 * fl, chest=3 + 14 * fl, neck=22 - 6 * fl, gaze=(3, 0, 0), ears=22, blade=dict(L=.004 * C(w - TWO * .55), R=.004 * C(w - TWO * .66)), tail=curve((8 + 12 * fl, -6 + 6 * fl, -4 - 5 * S(w), 3 - 8 * S(w - .8), 8 - 8 * S(w - 1.6)), sway(p, 1.5)), glide={n: glide(n, running(n, p), .50) for n in ('fL', 'fR')}, legs={n: running(n, p) for n in GALLOP})
HANG = (-44, -14, 14, 30, 34)      # the tail of one who stands and has nothing in mind
def idle(p):
    w = TWO * p; b = .5 - .5 * C(4 * w); lk = ss(.30, .34, p) * ss(.62, .57, p); lk2 = ss(.74, .78, p) * ss(.96, .92, p); tl = [a + d for a, d in zip(HANG, (2 * S(w), 3 * S(w - .6), 5 * S(2 * w - 1), 9 * S(2 * w - 1.7), 12 * S(2 * w - 2.4)))]
    st = {n: ('w', X0[n] * .86, Y0[n] + d, Z0, a, 0) for n, d, a in (('hL', .010, -4), ('hR', -.016, 5), ('fL', -.004, 0), ('fR', .008, -5))}
    return dict(loc=(.002 * S(w), 0, -.003 - .0012 * b), chest=.8 * b, neck=2 + 2 * S(w), neck_yaw=22 * lk - 14 * lk2, gaze=(2 + 5 * lk2, 40 * lk - 26 * lk2, 5 * lk), lids=blink(p, .22, .66), ears=(flick(p, .47), flick(p, .50) + flick(p, .87)), tail=curve(tl, [12 * S(w), 14 * S(w - .5), 16 * S(w - 1.0), 18 * S(w - 1.5), 18 * S(w - 2.0)]), legs=st)
def seat(k_=1.0): return {**{n: ('w', side(n) * .040, .070, Z0, 70 * k_, 0) for n in ('hL', 'hR')}, **{n: ('w', side(n) * .014, -.108 - (.004 if n == 'fL' else 0), Z0, -8 * k_, 0) for n in ('fL', 'fR')}}
def sit(p):      # upright on its haunches, the forefeet together before it, the tail laid round them
    w = TWO * p; b = .5 - .5 * C(5 * w); lk = ss(.36, .40, p) * ss(.68, .63, p); drowsy = 30 * ss(.80, .86, p) * ss(1.0, .95, p)
    return dict(loc=(0, -.012, -.040 - .0008 * b), pitch=-25, hips=-20, chest=-2 + .9 * b, neck=12 + 1.5 * S(w), neck_yaw=6 * S(w) - 16 * lk, gaze=(3 + 2 * S(2 * w), 8 * S(w) - 36 * lk, 0), lids=np.maximum(drowsy, blink(p, .22, .60)), ears=(flick(p, .30), flick(p, .55) + flick(p, .58)),
                laid=curve((-22, -10, 0, 2, 5 + 9 * max(0, S(3 * w))), (66, 122, 162, 180, 194 + 8 * S(3 * w))), legs=seat())
def sleep(p):      # curled up on its folded legs, the head laid down by its hind feet and the tail round before its nose
    w = TWO * p; b = .5 - .5 * C(3 * w); legs = {**{n: ('w', side(n) * .018 - .030, .062, .008, 80, 0) for n in ('hL', 'hR')}, **{n: ('w', side(n) * .013 - .056, -.066 - (.012 if n == 'fL' else 0), .006, 80, 0) for n in ('fL', 'fR')}}
    return dict(loc=(0, 0, -.146 - .0014 * b), roll=0, hips=-2, hips_yaw=44, chest_yaw=-42, chest=15 + 1.4 * b, neck=34 - 1.2 * b, neck_yaw=-62, gaze=(8, -124, 14), lids=100, ears=(8, 10 + flick(p, .4)), laid=curve((-10, -2, 0, 0, 2), (-92, -146, -172, -188, -202 - 6 * max(0, S(2 * w)))), legs=legs)
def pat(p):      # stroked: it puts up its back and its tail, and rubs its cheek along
    w = TWO * p; return dict(lids=52, loc=(0, 0, -.008 + .003 * S(w)), pitch=2 - 2 * S(w), hips=8 + 3 * S(w), chest=-4 - 2 * S(w), neck=-2 + 5 * S(w), neck_yaw=12 * S(w), gaze=(-6 - 6 * S(w), 16 * S(w), 18 * S(w)), ears=12, blade=dict(L=.002, R=.002), tail=curve((60, 26, 6, -10 - 6 * S(2 * w), -30 - 10 * S(2 * w)), sway(p, 7)), legs={n: ('w', X0[n] * .80, Y0[n], Z0, 0, 0) for n in X0})
def air(p, keys):
    """one who leaps: each number along the leap"""
    return {k_: K(p, *v) for k_, v in keys.items()}
def leaping(p, up):
    a = air(p, dict(pitch=[(0, -24), (.35, -36), (.8, -4), (1, 0)] if up else [(0, 12), (.35, 24), (.8, 26), (1, 4)], bend=[(0, 14), (.25, -18 if up else -8), (.6, 16), (1, 12)], low=[(0, -.045), (.2, 0), (.8, 0), (1, -.040)], hy=[(0, .02), (.3, .115), (.62, -.01), (1, -.02)], hz=[(0, .000), (.3, -.030), (.62, .055), (1, .000)], fy=[(0, .01), (.3, -.050), (.7, -.045), (1, -.012)], fz=[(0, .02), (.3, .060), (.72, .030), (1, 0)], hc=[(0, 20), (.3, -46), (.62, 10), (1, 18)], fc=[(0, -10), (.3, -50), (.75, 12), (1, 6)]))
    on = ss(.0, .12, p) * ss(1, .9, p); leg = lambda n: ('l', X0[n] * .7, Y0[n] + a[n[0] + 'y'], Z0 + a[n[0] + 'z'] - a['low'], a[n[0] + 'c'], 34 * on)
    return dict(loc=(0, 0, a['low']), pitch=a['pitch'], hips=-a['bend'], chest=a['bend'] * .6, neck=10 - a['pitch'] * .4, gaze=((-14 if up else 24) * ss(1.05, .7, p), 0, 0), ears=10, tail=curve((10 - a['pitch'] * .5, 4, 2, 4, 6), (0, 0, 0, 0, 0)), legs={n: leg(n) for n in X0})
CLIPS = [('idle', 210, idle, True), ('walk', WALK['N'], walk, True), ('run', RUN['N'], run, True), ('sit', 210, sit, True), ('sleep', 150, sleep, True), ('pat', 60, pat, True), ('leap', 16, lambda p: leaping(p, True), False), ('drop', 16, lambda p: leaping(p, False), False)]
for nm, n_, fn, lp in CLIPS: G.short = {}; G.clip(nm, n_, fn, lp); print('REACH %-6s millimetres a leg is too short, and in which pose: %s' % (nm, {n: v for n, v in G.short.items() if v[0] > 0}), flush=True)
G.settle('leap', al.p, names, W_all, both=False)
G.check(al.p, names, W_all, None); export(G, OUT)

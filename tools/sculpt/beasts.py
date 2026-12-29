"""blender -b --factory-startup -P tools/sculpt/beasts.py -- <deer|reindeer|boar> <out.glb> : the red stag and the wild boar, sculpted over the
studio's skeletons, so that their clips (idle, walk, run) still play."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from man import *
from out import tube, ball
KIND, OUT = sys.argv[sys.argv.index('--') + 1:][:2]
SRC = {'reindeer': 'deer'}.get(KIND, KIND); MORE = []      # MORE: what is a mesh of its own
bpy.ops.wm.open_mainfile(filepath='C:/dev/SG/Art Director/work/%s/source/%s.blend' % (SRC, SRC)); arm = next(o for o in bpy.data.objects if o.type == 'ARMATURE')
if arm.animation_data: arm.animation_data.action = None
for b in arm.pose.bones: b.matrix_basis = Matrix()
EARS = {'deer': ((.040, -.815, 1.520), (.110, -.785, 1.565)), 'reindeer': ((.050, -.812, 1.498), (.112, -.782, 1.545)), 'boar': ((.070, -.560, .655), (.106, -.540, .74))}[KIND]      # each ear a bone of its own: it listens
bpy.context.view_layer.objects.active = arm; bpy.ops.object.mode_set(mode='EDIT'); IM = arm.matrix_world.inverted()
for n, s in (('ear.L', 1), ('ear.R', -1)): b = arm.data.edit_bones.new(n); b.head, b.tail = (IM @ Vector((q[0] * s, q[1], q[2])) for q in EARS); b.parent = arm.data.edit_bones['head']
if KIND == 'reindeer':      # it carries its neck low: the joint of the neck and that of the head are bent once for all, and every movement goes on from there
    for at, a, L in ((V(0, -.56, 1.06), 23, ('neck', 'head', 'ear.L', 'ear.R')), (None, 15 - 23, ('head', 'ear.L', 'ear.R'))):
        at = Vector(at) if at is not None else arm.matrix_world @ arm.data.edit_bones['head'].head; M = Matrix.Translation(at) @ Matrix.Rotation(math.radians(a), 4, 'X') @ Matrix.Translation(-at)
        for n in L: arm.data.edit_bones[n].transform(IM @ M @ arm.matrix_world)
bpy.ops.object.mode_set(mode='OBJECT')
JB = {b.name: (np.array(arm.matrix_world @ b.head_local), np.array(arm.matrix_world @ b.tail_local)) for b in arm.data.bones}; R = np.random.RandomState(5)
def w4(rad, tau):
    """each corner goes with the bones it lies nearest to; a leg only with its own side"""
    def f(p):
        N, D = [], []
        for n, r in rad.items():
            a, b = JB[n]; b = JB[n][1] if n not in EXT else V(*EXT[n]); d = b - a; u = np.clip(((p - a) @ d) / (d @ d), 0, 1); k = np.linalg.norm((p - a - u[:, None] * d) * V(.7, 1, 1), axis=1) - r
            if n[1:3] in ('L_', 'R_'): k = k + np.maximum(0, -np.sign(a[0]) * p[:, 0] + .01) * 5
            N.append(n); D.append(np.maximum(k, -.02))
        D = np.array(D); W = np.exp(-(D - D.min(0)) / tau); W[W < .03] = 0; W /= W.sum(0); o = dict(zip(N, W)); a, b = {'deer': (-.795, -.855), 'reindeer': (-.785, -.850), 'boar': (-.53, -.64)}[KIND]; m = ss(a, b, HI(p)[:, 1] if KIND == 'reindeer' else p[:, 1])      # the skull goes with the head alone, or the eyes and the antlers leave it when the neck stretches
        for n in ('neck', 'chest'): o['head'] = o['head'] + o[n] * m; o[n] = o[n] * (1 - m)
        return o
    return f
def only(b): return lambda p: {b: np.ones(len(p))}
def rooted(q, W):
    """a long tuft goes whole with the skin it grows from; corner by corner it was torn to shards where the neck bends"""
    r = np.repeat(q.roots, len(q.p) // len(q.roots), 0); return lambda p: W(r)
def fur(k, n, where, flow, ln, wd, col, lift=.35, seg=3, mix=.35, soft=0):
    """tufts laid over the skin, all lying the way the coat grows; soft: how far they take the light as the skin under them does, or each glints for itself"""
    k.normals(); w = where(k.p, k.n); i = R.choice(len(k.p), n, True, w / w.sum()); L = []
    for j in i:
        p, m = k.p[j], k.n[j]; d = flow(p); d = d - m * (d @ m); d /= np.linalg.norm(d) + 1e-9; l = ln(p) * R.uniform(.7, 1.25); s = np.cross(m, d) * R.uniform(-.25, .25); lf = lift(p) if callable(lift) else lift; wh = wd(p) if callable(wd) else wd; c = lerp(k.c[j], col(p, m), mix(p) if callable(mix) else mix) * R.uniform(.86, 1.14); q = lock([p - m * .014 - d * l * .25, p + (d + s) * l * .35 + m * l * lf * .40, p + (d + s * 2) * l + m * l * lf * .45], [wh * .25, wh * .62, wh * .03], [wh * .10, wh * .18, wh * .02], tuple(m), seg, .3, 4); t = np.repeat(np.linspace(.94, 1.14, seg + 1), 4)[:, None]; q.c = np.clip(c * t, 0, 1); L.append(q)
        if soft: q.normals(); q.n = lerp(q.n, m, soft); q.n /= np.linalg.norm(q.n, axis=1, keepdims=True) + 1e-9
    o = join(L); o.roots = k.p[i]; return o
def hoof(f, x, y, s, k=1.0):
    for q in (-1, 1): f.ell((s * x + q * .0165 * k, y, .026 * k), (.0165 * k, .040 * k, .034 * k), .004)
    f.ell((s * x, y + .046 * k, .062 * k), (.016 * k, .012 * k, .014 * k), .008)
def ear(P, w, up, c, inner):
    L = []
    for sd, cc, o in ((1, c, 0), (-1, inner, .004)): q = lock([V(*p) + V(*up) * -o * sd for p in P], [w * .35, w * .95, w, w * .62, .003], [.007, .008, .007, .005, .002], V(*up) * sd, 9, 0, 8); q.c = np.broadcast_to(cc, q.p.shape).copy(); L.append(q)
    a = join(L); a.normals(); u = V(*up) / np.linalg.norm(up); m = ss(.0, .5, a.n @ -u if False else -(a.n @ u)); a.c = lerp(np.broadcast_to(c, a.p.shape), inner, m[:, None]); return a
def eye(c, r, s, lid):
    q = ball(c, r, 1, hx('#1c1410'), 12, 8, 0, 0); q.c = np.broadcast_to(hx('#1c1410'), q.p.shape).copy(); h = ball(V(*c) + V(s * r * .72, -r * .35, r * .55), r * .22, 1, hx('#ffffff'), 6, 4, 0, 0); h.c[:] = 1; return [q, h]
if KIND == 'reindeer': exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'reindeer.py'), encoding='utf8').read())
elif KIND == 'deer':
    # Anew 2026-12-28 (Murray, AD; before, the body was a tube on knotty legs), after photographs of red stags: a deep chest with the blade lying on it, the flank drawn up, a round haunch that narrows to a sharp hock,
    # lean cannons with a small fetlock, cloven hooves; the back red, neck and legs grey-brown, the rump cream with a dark edge
    EXT = {'chest': (0, -.55, 1.02), 'hips': (0, .68, .98), 'head': (0, -1.16, 1.36), 'neck': (0, -.80, 1.46), 'body': (0, .051, 1.0), 'tail': (0, .83, .84)}
    W_ = w4({'body': .20, 'chest': .19, 'hips': .19, 'neck': .125, 'head': .055, 'tail': .02, **{s + t: r for s in ('fL_', 'fR_') for t, r in (('up', .056), ('lo', .028), ('ft', .020))}, **{s + t: r for s in ('hL_', 'hR_') for t, r in (('up', .075), ('lo', .040), ('ft', .022))}}, .026)
    def W(p):      # the neck bends over a hand's length and more, not at one line: with its muzzle in the grass the skin beside the joint folded through itself
        o = W_(p); q = o['neck'] + o['chest']; t = (p - V(0, -.56, 1.06)) @ V(0, -.515, .857); s = ss(-.17, .20, t); o['neck'], o['chest'] = q * s, q * (1 - s)
        for l, sd in (('hL_up', 1), ('hR_up', -1)): m = o['hips'] * ss(1.02, .74, p[:, 2]) * ss(.24, .42, p[:, 1]) * ss(.005, .065, p[:, 0] * sd); o[l] = o[l] + m; o['hips'] = o['hips'] - m      # the ham goes with its thigh, or it hangs behind the leg like a bag when he runs
        return o
    f = Field((-.25, -1.22, -.01), (.25, .84, 1.62), .0052)
    def limb(P, rs, k, n=44, thin=1.0):
        """one limb along a smooth line, its thickness running evenly: no lump where two pieces meet"""
        P, u = np.array(P, float), np.linspace(0, 1, n + 1); Q = np.array([spline(P, t) for t in u]); r = np.array([float(spline(np.array(rs, float)[:, None], t)[0]) for t in u]); m = r.max()
        def d(X, Y, Z):
            o = 9.0
            for i in range(n): o = np.minimum(o, d_cone(Q[0, 0] + (X - Q[0, 0]) / thin, Y, Z, Q[i], Q[i + 1], r[i], r[i + 1]))
            return o
        f.put(d, Q.min(0) - m, Q.max(0) + m, k)
    def toe(cx, cy, k=.004):
        """one half of a hoof: flat under, sloping up its front, narrowing to the point"""
        def d(X, Y, Z): t = np.clip(Z / .054, 0, 1); ry = .038 - .015 * t; yc = cy + .024 * t; v = (Y - yc) / ry; rx = (.0158 - .0025 * t) * (1 - .42 * ss(-.1, -1.05, v)); return np.maximum((np.sqrt(((X - cx) / rx) ** 2 + v * v) - 1) * .012, np.maximum(Z - .058, -Z))
        f.put(d, (cx - .02, cy - .045, 0), (cx + .02, cy + .055, .06), k)
    # the trunk: ribs, brisket, withers, belly, loin, croup
    f.ell((0, -.17, .928), (.162, .36, .268)); f.ell((0, .10, .945), (.156, .30, .222), .08); f.ell((0, -.435, .895), (.098, .150, .170), .08); f.ell((0, -.33, 1.146), (.054, .20, .098), .07); f.ell((0, .30, 1.034), (.112, .27, .140), .08); f.ell((0, .50, 1.046), (.112, .23, .140), .06); f.ell((0, .655, 1.000), (.078, .100, .130), .06)
    f.chain([(0, -.40, 1.00), (0, -.565, 1.165), (0, -.700, 1.345), (0, -.785, 1.455)], [.185, .150, .108, .077], .09, flat=.76, up=(1, 0, 0))
    # the head: a brow, a straight bridge, a deep muzzle, the jaw with its cheek
    f.ell((0, -.848, 1.486), (.058, .085, .066), .03); f.ell((0, -.895, 1.517), (.040, .055, .026), .025); f.chain([(0, -.900, 1.474), (0, -1.030, 1.421), (0, -1.135, 1.380)], [.055, .0455, .0385], .02); f.chain([(0, -.845, 1.424), (0, -.965, 1.384), (0, -1.096, 1.3595)], [.045, .036, .0245], .02); f.ell((0, -1.150, 1.378), (.0375, .024, .030), .010)
    for s in (-1, 1):
        f.ell((s * .037, -.868, 1.428), (.0275, .060, .043), .018); f.ell((s * .045, -.918, 1.492), (.020, .030, .013), .010); f.ell((s * .047, -.985, 1.425), (.010, .050, .020), .02, cut=True); f.ell((s * .0545, -.928, 1.472), (.010, .0175, .0115), .005, cut=True); f.ell((s * .021, -1.172, 1.386), (.0075, .009, .0065), .003, cut=True)
        # the forehand: the blade down from the withers, the point of the shoulder, the arm back to the elbow, the forearm, a flat knee, the cannon
        f.limb((s * .070, -.285, 1.130), (s * .112, -.475, .905), .058, .070, .045); f.limb((s * .112, -.470, .900), (s * .106, -.352, .690), .068, .054, .045); f.ell((s * .112, -.318, .800), (.052, .095, .115), .04)
        limb([(s * .104, -.350, .700), (s * .101, -.358, .580), (s * .100, -.368, .460), (s * .100, -.378, .350), (s * .100, -.383, .270), (s * .100, -.388, .185), (s * .100, -.393, .105), (s * .100, -.413, .050)], [.058, .0425, .0290, .0245, .0172, .0150, .0188, .0160], .03, thin=.90); f.ell((s * .100, -.394, .350), (.0195, .014, .034), .014)
        # behind: the haunch, the ham behind it, the stifle forward, the second thigh, the string to the point of the hock, the cannon
        f.ell((s * .080, .485, .935), (.074, .200, .235), .05); limb([(s * .070, .660, .960), (s * .088, .630, .800), (s * .104, .585, .660), (s * .108, .580, .560)], [.066, .062, .042, .024], .05); f.ell((s * .106, .405, .760), (.052, .090, .125), .06); f.ell((s * .104, .500, .690), (.040, .085, .100), .05)
        limb([(s * .108, .430, .700), (s * .110, .487, .580), (s * .110, .548, .470), (s * .110, .588, .385), (s * .110, .591, .300), (s * .110, .586, .200), (s * .110, .578, .105), (s * .110, .560, .050)], [.066, .048, .0305, .0265, .0195, .0162, .0195, .0166], .04, thin=.90)
        limb([(s * .108, .575, .620), (s * .110, .606, .510), (s * .110, .621, .415)], [.020, .0125, .0165], .02, 16); f.limb((s * .109, .530, .640), (s * .110, .592, .455), .034, .018, .02, flat=.42, up=(1, 0, 0))
        for hx_, hy in ((.100, -.432), (.110, .541)):      # two toes, each a wedge to its point, and the two small claws behind
            for q in (-1, 1): toe(s * hx_ + q * .0158, hy); f.ell((s * hx_ + q * .0115, hy + .052, .083), (.0068, .0085, .0125), .008)
    f.halve(2, 0, 1)
    def form(X, Y, Z):      # what lies under the skin: a furrow behind the blade, one along its spine, the hollow of the flank, the seam between ham and thigh
        o = ss(.05, .10, np.abs(X)); g_ = lambda d, w: np.exp(-(d / w) ** 2)
        return o * (-.013 * g_(Y + .205 - .16 * (Z - .90), .034) * ss(.68, .78, Z) * ss(1.14, 1.02, Z) - .006 * g_(Y + .375 - .80 * (Z - 1.02), .016) * ss(.90, .97, Z) * ss(1.13, 1.06, Z) - .020 * g_(Y - .262, .060) * ss(.80, .93, Z) * ss(1.13, 1.03, Z) - .009 * g_(Y - .590 + .28 * (Z - .80), .022) * ss(.62, .72, Z) * ss(.98, .86, Z) - .007 * g_(Y + .425 - .55 * (Z - .80), .018) * ss(.70, .76, Z) * ss(.90, .84, Z))
    f.push(form, (-.25, -.62, .55), (.25, .76, 1.2)); k = whole(f.mesh(34000, keep=lambda p: ss(-.78, -.88, p[:, 1]) + ss(.62, .45, p[:, 2]) * .85)); k.normals()
    k.p += k.n * (.005 * (fbm(k.p[:, 0] * 7, k.p[:, 1] * 5, k.p[:, 2] * 7) - .5) * ss(.6, .8, k.p[:, 2]) * ss(-.75, -.6, k.p[:, 1]))[:, None]; k.normals(); p, n = k.p, k.n; x, y, z = np.abs(p[:, 0]), p[:, 1], p[:, 2]; ins = -n[:, 0] * np.sign(p[:, 0])      # ins: how far a spot looks inward
    RED, DK, SIDE, NECK, GREY, GD, CR, CB = (hx(q) for q in ('#a9683a', '#5e3b26', '#94694a', '#7c5a40', '#7b6554', '#4c3b30', '#dcc7a2', '#ddbf92'))      # CB the rump: straw, not white
    g = fbm(p[:, 0] * 6, y * 5, z * 6); st = noise(p[:, 0] * 30, y * 7, z * 30 + y * 12); mix = lambda c, q, w: lerp(c, q, np.clip(w, 0, 1)[:, None]); body = ss(-.62, -.45, y)
    c = np.broadcast_to(RED, p.shape).copy(); c = mix(c, SIDE, ss(1.06, .84, z) * .75); c = mix(c, hx('#c98a55'), ss(.5, .74, g) * .26 + ss(.58, .82, st) * .16); c = mix(c, DK, ss(.46, .26, g) * .14 + ss(.42, .2, st) * .14)
    c = mix(c, DK, ss(.050, .010, x) * ss(.4, .8, n[:, 2]) * ss(1.05, 1.13, z) * .52 * body)                                                  # the dark line down the back
    c = mix(c, GD * 1.25, ss(-.35, -.85, n[:, 2]) * ss(.90, .74, z) * ss(.55, .66, z) * ss(.12, -.15, y) * .60 * body); c = mix(c, CR, ss(-.10, -.7, n[:, 2]) * ss(.98, .84, z) * ss(.60, .70, z) * ss(-.05, .20, y) * .72)      # under the chest dark, at the groin pale
    nk = ss(-.38, -.60, y) * ss(.74, .98, z); c = mix(c, NECK, nk * .80); c = mix(c, GD, nk * ss(.1, -.7, n[:, 2]) * .45 + nk * ss(.03, .0, x) * ss(.2, .8, n[:, 2]) * .5)
    lg = ss(.74, .46, z); c = mix(c, GREY, lg * .88); c = mix(c, GD, ss(.50, .28, z) * ss(.0, .8, -n[:, 1]) * .55 + ss(.13, .08, z) * .5); c = mix(c, CR * .92, ss(.35, .85, ins) * ss(.80, .60, z) * ss(.10, .26, z) * .50)
    low = .30 * np.maximum(0, .84 - z); rr = np.sqrt(((x + low) / .108) ** 2 + (np.maximum(0, z - .93) / .175) ** 2 + (np.maximum(0, .80 - z) / .20) ** 2); bk = ss(.57, .65, y)      # the rump patch: a heart round the tail, running out down the inside of the hams
    c = mix(c, CB * .95, ss(.25, .7, ins) * ss(.46, .60, y) * ss(.56, .70, z) * ss(.95, .85, z) * .8); c = mix(c, GD, bk * np.exp(-((rr - 1.10) / .13) ** 2) * ss(.66, .80, z) * .62); c = mix(c, CB, bk * ss(1.08, .90, rr) * .95); c = mix(c, hx('#241b17'), ss(.060, .050, z))
    hd = ss(-.79, -.86, y); c = mix(c, hx('#86654a'), hd * .85); c = mix(c, GD, hd * ss(.2, .8, n[:, 2]) * ss(-1.10, -.98, y) * .62); c = mix(c, hx('#b39475'), hd * ss(-1.0, -1.08, y) * ss(.0, .5, np.abs(n[:, 0])) * .55); c = mix(c, CR * .9, hd * ss(-.35, -.8, n[:, 2]) * .50); lipz = 1.3575 - .10 * (y + 1.10)
    c = mix(c, hx('#a58c72'), ss(-1.060, -1.110, y) * ss(lipz + .010, lipz - .002, z) * .85); c = mix(c, hx('#2a1f1c'), np.exp(-((z - lipz) / .0042) ** 2) * ss(-1.035, -1.060, y) * .85); c = mix(c, hx('#211917'), ss(-1.146, -1.156, y) * ss(1.366, 1.373, z) * ss(.036, .028, x + .5 * np.maximum(0, 1.385 - z)))
    ed = np.linalg.norm((np.stack([x, y, z], 1) - V(.052, -.928, 1.4715)) * V(1, .8, 1.1), axis=1); c = mix(c, CR * .92, np.exp(-((ed - .029) / .008) ** 2) * ss(1.462, 1.478, z) * .60); c = mix(c, hx('#241a17'), ss(.022, .015, ed)); c = mix(c, hx('#2f231e'), np.exp(-(((y + .957) / .013) ** 2 + ((z - 1.458 - .3 * (y + .957)) / .0045) ** 2)) * ss(.02, .03, x) * .85)
    k.c = c; k.shade(f, .06, (.54, .47, .52), .10); parts = [(k, W)]
    # the coat stands out only where its edge is seen: the mane, the back, the belly, the breeches
    ed_ = lambda p: float(ss(-.36, -.60, p[1]) * ss(.78, 1.00, p[2]))
    mane = fur(k, 1300, lambda p, n: ss(.80, .96, p[:, 2] + .10 * ss(-.50, -.62, p[:, 1])) * ss(-.42, -.58, p[:, 1]) * ss(-.815, -.77, p[:, 1]) * (.34 + .8 * ss(.6, -.5, n[:, 2]) * ss(.25, -.5, n[:, 1]) + .75 * ss(.3, .9, n[:, 2]) * ss(-.52, -.62, p[:, 1])), lambda p: V(0, .75 if p[2] > 1.15 else .45, -1.0), lambda p: lerp(.060, .096 if p[2] < 1.3 else .060, ed_(p)), lambda p: lerp(.0085, .0145, ed_(p)), lambda p, m: lerp(NECK, lerp(GD, hx('#9a7350'), R.uniform(0, 1)), .35 + .65 * ed_(p)), lambda p: .02 + .22 * ed_(p), mix=lambda p: .42 * ed_(p)); parts.append((mane, W))
    parts.append((fur(k, 160, lambda p, n: ss(-.42, -.30, p[:, 1]) * ss(.40, .30, p[:, 1]) * ss(-.80, -.97, n[:, 2]) * ss(.95, .85, p[:, 2]) * ss(.62, .68, p[:, 2]), lambda p: V(0, 1, -.25), lambda p: .036, .009, lambda p, m: RED, .08, mix=0), W))
    for i in range(16): a = R.uniform(-1, 1); q = lock([V(a * .014, .725, 1.045), V(a * .030, .790, .985), V(a * .020, .800, .875 + R.uniform(0, .035))], [.012, .017, .002], [.008, .010, .002], (0, 1, .4), 5, .2, 5); q.paint(lerp(hx('#b5793f'), CB, .7 * (i % 4 == 0)) * R.uniform(.88, 1.1)); parts.append((q, only('tail')))
    for s in (-1, 1):
        E_ = eye((s * .0485, -.928, 1.4715), .0140, s, None); o_ = E_[1].p.mean(0); E_[1].p = o_ + (E_[1].p - o_) * .62; E_[1].c[:] = hx('#cdd0cf'); parts += [(q, only('head')) for q in E_]
        EP = [(s * .038, -.818, 1.512), (s * .072, -.800, 1.552), (s * .110, -.786, 1.598), (s * .146, -.776, 1.644), (s * .176, -.770, 1.684)]; e = ear(EP, .036, (s * .28, .88, .10), hx('#7a5a42'), hx('#c6ab8d'))
        u_ = V(*EP[-1]) - V(*EP[0]); L_ = np.linalg.norm(u_); u_ /= L_; q_ = e.p - V(*EP[0]); t_ = q_ @ u_ / L_; r_ = np.linalg.norm(q_ - np.outer(q_ @ u_, u_), axis=1); e.c = lerp(e.c, hx('#6b5243'), (ss(.020, .004, r_) * ss(.95, .35, t_) * .60 + ss(.78, 1.0, t_) * .55)[:, None]); parts.append((e, only('ear.L' if s > 0 else 'ear.R')))      # pale hair at the rim, dark in the depth and at the tip
        BN = lambda t, a, q: lerp(hx('#4b382a'), hx('#c4ad86'), (ss(.55, 1.0, t) * .80 + .28 * noise(a * 2, t * 9))[:, None]); bm = lambda t, a: .20 * (noise(np.cos(a) * 3, np.sin(a) * 3, t * 16) - .5)
        A = [V(*q) for q in ((s * .034, -.848, 1.530), (s * .078, -.798, 1.635), (s * .182, -.722, 1.765), (s * .256, -.690, 1.935), (s * .254, -.722, 2.100), (s * .214, -.772, 2.215))]; T = [tube(A, [.0265, .0225, .0205, .0190, .0155, .0050], 10, 24, BN, bm), tube([A[0] - V(s * .006, 0, .034), A[0] - V(0, 0, .008), A[0] + V(s * .004, .003, .006), A[0] + V(s * .010, .006, .020)], [.022, .026, .0345, .0265], 12, 6, hx('#5a4634'))]
        for at, d1, d2, r in ((.055, (.02, -.13, .04), (.035, -.240, .155), .0160), (.15, (.05, -.09, .05), (.085, -.175, .165), .0130), (.45, (.05, -.07, .05), (.095, -.155, .180), .0145), (.74, (.05, .02, .08), (.090, .055, .190), .0140), (.80, (-.01, .06, .07), (-.01, .115, .170), .0130), (.86, (-.05, -.03, .06), (-.085, -.055, .150), .0115)): b0 = spline(np.array(A), at); T.append(tube([b0, b0 + V(s * d1[0], d1[1], d1[2]), b0 + V(s * d2[0], d2[1], d2[2])], [r, r * .8, .0032], 8, 10, lambda t, a, q: lerp(hx('#5a4530'), hx('#dccba6'), ss(.2, 1, t)[:, None]), None))
        parts += [(q, only('head')) for q in T]
else:
    EXT = {'chest': (0, -.44, .62), 'hips': (0, .60, .58), 'neck': (0, -.60, .53), 'head': (0, -.98, .37), 'body': (0, .051, .62), 'tail': (0, .77, .38)}
    W = w4({'body': .19, 'chest': .19, 'hips': .18, 'neck': .15, 'head': .08, 'tail': .015, **{s + t: r for s in ('fL_', 'fR_') for t, r in (('up', .055), ('lo', .036), ('ft', .028))}, **{s + t: r for s in ('hL_', 'hR_') for t, r in (('up', .07), ('lo', .045), ('ft', .028))}}, .024)
    f = Field((-.27, -1.05, -.01), (.27, .72, .96), .0068)
    f.ell((0, -.18, .595), (.160, .32, .225)); f.ell((0, .12, .565), (.152, .32, .178), .08); f.ell((0, .38, .575), (.140, .21, .180), .08); f.ell((0, -.22, .755), (.082, .27, .095), .09); f.ell((0, .15, .70), (.06, .32, .055), .08); f.ell((0, .52, .59), (.09, .08, .12), .05)
    f.chain([(0, -.36, .635), (0, -.54, .575), (0, -.70, .490), (0, -.84, .418), (0, -.955, .368)], [.182, .140, .088, .056, .044], .07, flat=.84, up=(1, 0, 0)); f.chain([(0, -.56, .465), (0, -.76, .392), (0, -.90, .336)], [.080, .048, .030], .03); f.ell((0, -.972, .362), (.044, .014, .040), .010, rot(.42, 0, 0))
    for s in (-1, 1):
        f.ell((s * .062, -.63, .475), (.046, .095, .066), .04); f.ell((s * .060, -.735, .520), (.022, .036, .016), .015); f.ell((s * .066, -.745, .498), (.011, .017, .010), .006, cut=True); f.ell((s * .017, -.990, .362), (.009, .014, .011), .003, cut=True); f.ell((s * .040, -.862, .366), (.016, .030, .018), .014)
        f.ell((s * .118, -.27, .52), (.060, .125, .165), .06); f.chain([(s * .135, -.29, .43), (s * .148, -.252, .31), (s * .150, -.268, .215), (s * .150, -.280, .140), (s * .150, -.290, .062)], [.070, .050, .036, .029, .027], .05); f.ell((s * .110, .37, .49), (.068, .150, .170), .06); f.chain([(s * .125, .34, .41), (s * .130, .365, .315), (s * .130, .425, .235), (s * .130, .472, .172), (s * .130, .458, .062)], [.085, .060, .040, .032, .027], .05); f.ell((s * .130, .490, .180), (.022, .024, .036), .015); hoof(f, .150, -.306, s, .92); hoof(f, .130, .440, s, .92)
    f.halve(2, 0, 1); f.push(lambda X, Y, Z: .010 * (fbm(X * 8, Y * 6, Z * 8) - .5) * ss(.25, .45, Z) + .005 * (noise(X * 50, Y * 11, Z * 34) - .5) * ss(.25, .4, Z)); k = whole(f.mesh(15000, keep=lambda p: ss(-.6, -.75, p[:, 1]) + ss(.12, .04, p[:, 2]) * .5)); k.normals(); p, n = k.p, k.n; x, y, z = np.abs(p[:, 0]), p[:, 1], p[:, 2]
    COAT, DK, LT, GR = hx('#6d543f'), hx('#33271f'), hx('#9c8264'), hx('#8c7a68'); g = fbm(p[:, 0] * 7, y * 5, z * 7); st = noise(p[:, 0] * 46, y * 8, z * 36 + y * 14)
    c = lerp(np.broadcast_to(COAT, p.shape), LT, (ss(.5, .72, g) * .35 + ss(.55, .8, st) * .25)[:, None]); c = lerp(c, DK, (ss(.48, .28, g) * .35 + ss(.45, .2, st) * .25)[:, None]); c = lerp(c, DK, (ss(.07, .02, x) * ss(.4, .8, n[:, 2]) * ss(-.80, -.6, y) * .75)[:, None]); c = lerp(c, DK * .8, (ss(.40, .22, z) * ss(-.55, -.4, y) * .85)[:, None]); c = lerp(c, hx('#1f1815'), ss(.062, .046, z)[:, None])
    hd = ss(-.60, -.74, y); c = lerp(c, GR, (hd * .40)[:, None]); c = lerp(c, LT * 1.08, (ss(-.62, -.72, y) * ss(-.90, -.80, y) * ss(.030, .050, x) * ss(.50, .42, z) * .55)[:, None]); c = lerp(c, DK, (ss(-.86, -.93, y) * .75)[:, None]); c = lerp(c, hx('#a67a6c'), (ss(-.970, -.982, y) * .9)[:, None]); ed = np.linalg.norm(np.stack([x, y, z], 1) - V(.066, -.745, .499), axis=1); c = lerp(c, hx('#1f1815'), ss(.026, .014, ed)[:, None]); no = np.linalg.norm(np.stack([x, y, z], 1) - V(.017, -.990, .362), axis=1); c = lerp(c, hx('#2a1a17'), ss(.016, .010, no)[:, None]); k.c = c; k.shade(f, .05, (.55, .49, .54), .10); parts = [(k, W)]
    coat = lambda p, m: lerp(lerp(COAT, DK, R.uniform(0, .75)), LT, R.uniform(0, .5) * (m[2] > -.2)); parts.append((fur(k, 2300, lambda p, n: ss(.30, .42, p[:, 2]) * ss(-.70, -.55, p[:, 1]) * ss(-.95, -.4, n[:, 2]), lambda p: V(0, 1, -.42 - .5 * (abs(p[0]) > .10)), lambda p: .095 if p[1] < .1 else .075, .0135, coat, .16), W))
    parts.append((fur(k, 260, lambda p, n: ss(-.52, -.58, p[:, 1]) * ss(-.76, -.70, p[:, 1]) * ss(.03, .06, np.abs(p[:, 0])) * ss(.05, .08, np.linalg.norm(np.stack([np.abs(p[:, 0]), p[:, 1], p[:, 2]], 1) - V(.066, -.745, .499), axis=1)), lambda p: V(0, 1, -.55), lambda p: .055, .011, lambda p, m: lerp(GR, DK, R.uniform(0, .7)), .10), W))
    for i in range(110):     # the crest along his back
        yy = lerp(-.60, .30, i / 109) + R.uniform(-.026, .026); q = np.arange(.98, .5, -.003); v = f.at(np.stack([q * 0, q * 0 + yy, q], 1)); zz = q[np.nonzero(v < 0)[0][0]]; h = .095 * math.sin(math.pi * min(1, .15 + .85 * (1 - i / 109))) ** .6 * R.uniform(.45, 1.35); xx = R.uniform(-.026, .026); a = V(xx, yy, zz - .012); s_ = lock([a, a + V(xx * .5, h * .35, h * .62), a + V(xx * 1.2, h * 1.05, h * .92)], [.013, .011, .001], [.008, .006, .001], (0, -1, .5), 4, .2, 5); s_.c = np.clip(lerp(DK * .85, COAT, R.uniform(0, .5)) * np.repeat(np.linspace(.8, 1.35, 5), 5)[:, None], 0, 1); parts.append((s_, W))
    parts.append((tube([(0, .575, .625), (0, .640, .600), (0, .672, .520), (0, .668, .440)], [.020, .013, .010, .008], 7, 9, lerp(COAT, DK, .5)), only('tail')))
    for i in range(12): a = R.uniform(-1, 1); q = lock([V(a * .005, .668, .455), V(a * .022, .678, .400), V(a * .016, .672, .335 + R.uniform(0, .02))], [.006, .009, .001], [.005, .006, .001], (0, 1, 0), 4, .2, 4); q.paint(DK * R.uniform(.8, 1.2)); parts.append((q, only('tail')))
    for s in (-1, 1):
        parts += [(q, only('head')) for q in eye((s * .0660, -.746, .4990), .0125, s, None)]
        parts.append((ear([(s * .066, -.558, .650), (s * .096, -.556, .690), (s * .116, -.549, .728), (s * .122, -.541, .762), (s * .116, -.532, .792)], .052, (s * -.40, .80, .1), DK * 1.25, hx('#7d6250')), only('ear.L' if s > 0 else 'ear.R')))
        parts.append((fur(parts[-1][0], 26, lambda p, n: np.ones(len(p)), lambda p: V(s * .2, .25, 1), lambda p: .030, .006, lambda p, m: lerp(COAT, DK, R.uniform(0, .8)), .25), only('ear.L' if s > 0 else 'ear.R')))
        parts += [(tube([(s * .038, -.862, .352), (s * .066, -.880, .372), (s * .078, -.876, .412), (s * .070, -.856, .448)], [.0125, .0115, .0085, .0015], 8, 12, lambda t, a, q: lerp(hx('#b9a47c'), hx('#f0e6cc'), ss(.1, .6, t)[:, None])), only('head')), (tube([(s * .034, -.905, .372), (s * .052, -.918, .392), (s * .052, -.905, .418)], [.0100, .0085, .002], 7, 8, hx('#e3d5b2')), only('head'))]
for q, _ in parts + [q for _, L in MORE for q in L]:
    if q.n is None: q.normals()
o = dress(arm, parts); more = [dress(arm, L, n) for n, L in MORE]
for a in list(bpy.data.actions):
    if a.name not in ('idle', 'walk', 'run', 'attack', 'windup', 'hit', 'death'): bpy.data.actions.remove(a)
for q in list(bpy.data.objects):
    if q not in (o, arm, arm.parent, *more): bpy.data.objects.remove(q, do_unlink=True)
for q in bpy.data.objects: q.hide_set(False); q.hide_viewport = False; q.hide_render = False; q.select_set(True)
bpy.context.scene.render.fps = 30; bpy.ops.export_scene.gltf(filepath=os.path.abspath(OUT), export_format='GLB', use_selection=True, export_animations=True, export_animation_mode='ACTIONS', export_force_sampling=True, export_optimize_animation_size=True, export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_apply=False, export_yup=True, export_skins=True, export_def_bones=False); print('FIGURE', OUT, os.path.getsize(OUT), [a.name for a in bpy.data.actions])

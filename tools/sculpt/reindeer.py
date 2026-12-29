# The reindeer (Murray, AD, 2026-12-29): run by beasts.py (`-- reindeer out.glb`), whose helpers it uses, on the stag's bones, so that the stag's movements go on it.
# After photographs of mountain reindeer in their winter coat: a long deep barrel on short furred legs, the back nearly level, the neck carried low and forward under a pale mane that hangs from throat to breast,
# a blunt furred muzzle, small ears, hooves broad and round as saucers with the small claws low behind them; grey-brown, a pale line along the flank, cream at neck, belly, rump and just over the hooves.
# Three meshes: the beast, and the antlers of a bull and of a cow, of which the game puts on one (`Beasts._reindeer`).
NK, HD, TN, TH = V(0, -.56, 1.06), V(0, -.80, 1.46), math.radians(23), math.radians(15)      # the neck's joint and the head's, how far each is bent down from the stag's
RN, RH = rot(TN, 0, 0), rot(TH, 0, 0); HN = NK + RN @ (HD - NK)
H = lambda *p: HN + RH @ (V(*p) - HD)      # a place on the stag's head, where it is now
HI = lambda p: (p - HN) @ RH + HD          # and back
EXT = {'chest': (0, -.55, .98), 'hips': (0, .68, .96), 'head': tuple(H(0, -1.13, 1.37)), 'neck': tuple(HN), 'body': (0, .051, .96), 'tail': (0, .83, .84)}
W_ = w4({'body': .22, 'chest': .21, 'hips': .20, 'neck': .15, 'head': .06, 'tail': .02, **{s + t: r for s in ('fL_', 'fR_') for t, r in (('up', .060), ('lo', .036), ('ft', .026))}, **{s + t: r for s in ('hL_', 'hR_') for t, r in (('up', .080), ('lo', .046), ('ft', .028))}}, .026)
def W(p):
    o = W_(p); q = o['neck'] + o['chest']; t = (p - NK) @ (RN @ V(0, -.515, .857)); s = ss(-.17, .20, t); o['neck'], o['chest'] = q * s, q * (1 - s)
    for l, sd in (('hL_up', 1), ('hR_up', -1)): m = o['hips'] * ss(1.00, .72, p[:, 2]) * ss(.24, .42, p[:, 1]) * ss(.005, .065, p[:, 0] * sd); o[l] = o[l] + m; o['hips'] = o['hips'] - m
    low = 1 - ss(.045, .095, np.abs(p[:, 0])) * ss(-.24, -.31, p[:, 1])      # the breast hangs down between the forelegs: it is not theirs, or a leg set forward pulls a bag of it along
    for l in ('fL_up', 'fR_up', 'fL_lo', 'fR_lo'): m = o[l] * ss(.53, .59, p[:, 2]) * ss(.12, .02, p[:, 1]) * low; o['chest'] = o['chest'] + m; o[l] = o[l] - m
    return o
f = Field((-.27, -1.36, -.01), (.27, .84, 1.50), .0056)
def limb(P, rs, k, n=44, thin=1.0):
    P, u = np.array(P, float), np.linspace(0, 1, n + 1); Q = np.array([spline(P, t) for t in u]); r = np.array([float(spline(np.array(rs, float)[:, None], t)[0]) for t in u]); m = r.max()
    def d(X, Y, Z):
        o = 9.0
        for i in range(n): o = np.minimum(o, d_cone(Q[0, 0] + (X - Q[0, 0]) / thin, Y, Z, Q[i], Q[i + 1], r[i], r[i + 1]))
        return o
    f.put(d, Q.min(0) - m, Q.max(0) + m, k)
def toe(cx, cy, q, k=.004):
    """one half of a hoof: broad and round, bent in toward its fellow like a half moon"""
    def d(X, Y, Z): t = np.clip(Z / .056, 0, 1); ry = .055 - .018 * t; yc = cy + .026 * t; v = (Y - yc) / ry; rx = (.0300 - .0095 * t) * (1 - .30 * ss(-.2, -1.05, v)); x = X - cx + q * .012 * ss(0, -1, v); return np.maximum((np.sqrt((x / rx) ** 2 + v * v) - 1) * .016, np.maximum(Z - .060, -Z))
    f.put(d, (cx - .036, cy - .068, 0), (cx + .036, cy + .080, .062), k)
# the trunk
f.ell((0, -.17, .882), (.182, .37, .298)); f.ell((0, .12, .876), (.186, .34, .268), .08); f.ell((0, -.435, .855), (.122, .17, .215), .08); f.ell((0, -.33, 1.115), (.068, .22, .100), .07); f.ell((0, .30, 1.000), (.132, .28, .150), .08); f.ell((0, .50, 1.000), (.126, .23, .150), .06); f.ell((0, .655, .965), (.086, .105, .140), .06)
# the neck, nearly level with the back, and the throat's mane under it
f.chain([(0, -.38, .985), (0, -.575, 1.095), H(0, -.665, 1.330), H(0, -.790, 1.448)], [.198, .165, .124, .086], .09, flat=.78, up=(1, 0, 0))
f.chain([(0, -.47, .800), (0, -.64, .885), (0, -.775, 1.020), H(0, -.775, 1.375)], [.100, .092, .078, .058], .07, flat=.66, up=(1, 0, 0))
# the head: short and deep, the muzzle blunt
f.ell(H(0, -.848, 1.480), (.066, .088, .070), .03, RH); f.ell(H(0, -.895, 1.512), (.047, .055, .026), .025, RH); f.chain([H(0, -.900, 1.470), H(0, -1.005, 1.424), H(0, -1.095, 1.388)], [.061, .0530, .0475], .02); f.chain([H(0, -.845, 1.410), H(0, -.955, 1.374), H(0, -1.065, 1.352)], [.050, .042, .0315], .02); f.ell(H(0, -1.108, 1.378), (.0475, .032, .038), .012, RH)
for s in (-1, 1):
    f.ell(H(s * .042, -.868, 1.422), (.031, .062, .046), .018, RH); f.ell(H(s * .051, -.918, 1.488), (.022, .032, .014), .010, RH); f.ell(H(s * .0605, -.926, 1.468), (.010, .0175, .0115), .005, RH, cut=True); f.ell(H(s * .0245, -1.137, 1.388), (.0085, .010, .0085), .003, RH, cut=True)
    # the forehand; the legs short-looking for the deep chest over them and the hair on them
    f.limb((s * .078, -.285, 1.100), (s * .122, -.475, .885), .062, .078, .05); f.limb((s * .120, -.470, .880), (s * .112, -.352, .680), .076, .062, .05); f.ell((s * .120, -.318, .790), (.058, .100, .120), .04)
    limb([(s * .110, -.350, .690), (s * .105, -.358, .580), (s * .102, -.368, .460), (s * .101, -.378, .350), (s * .101, -.383, .270), (s * .101, -.388, .185), (s * .102, -.393, .110), (s * .102, -.410, .056)], [.064, .0500, .0370, .0315, .0245, .0225, .0275, .0260], .03, thin=.92); f.ell((s * .101, -.396, .350), (.0245, .016, .038), .014)
    # behind
    f.ell((s * .088, .485, .905), (.082, .205, .235), .05); limb([(s * .076, .660, .930), (s * .094, .635, .780), (s * .108, .588, .650), (s * .110, .582, .560)], [.070, .066, .047, .030], .05); f.ell((s * .110, .405, .745), (.058, .095, .130), .06); f.ell((s * .107, .500, .680), (.045, .088, .100), .05)
    limb([(s * .110, .430, .690), (s * .111, .487, .580), (s * .110, .548, .470), (s * .110, .586, .385), (s * .110, .590, .300), (s * .110, .586, .200), (s * .111, .578, .110), (s * .111, .561, .056)], [.070, .054, .0375, .0330, .0268, .0238, .0285, .0265], .04, thin=.92)
    limb([(s * .110, .575, .620), (s * .110, .606, .510), (s * .110, .620, .415)], [.024, .0165, .0200], .02, 16); f.limb((s * .110, .530, .640), (s * .110, .592, .455), .038, .023, .02, flat=.46, up=(1, 0, 0))
    for hx_, hy in ((.102, -.440), (.111, .533)):      # two broad halves, and the small claws low behind: they too bear it on snow
        for q in (-1, 1): toe(s * hx_ + q * .0275, hy, q); f.ell((s * hx_ + q * .0195, hy + .074, .064), (.0105, .0130, .0220), .008, rot(-.45, 0, 0))
f.halve(2, 0, 1)
def form(X, Y, Z):
    o = ss(.05, .10, np.abs(X)); g_ = lambda d, w: np.exp(-(d / w) ** 2)
    return o * (-.010 * g_(Y + .195 - .16 * (Z - .90), .038) * ss(.68, .78, Z) * ss(1.10, 1.0, Z) - .013 * g_(Y - .272, .060) * ss(.78, .90, Z) * ss(1.10, 1.02, Z) - .008 * g_(Y - .590 + .28 * (Z - .80), .022) * ss(.62, .72, Z) * ss(.96, .86, Z) - .006 * g_(Y + .425 - .55 * (Z - .80), .018) * ss(.70, .76, Z) * ss(.90, .84, Z))
f.push(form, (-.27, -.62, .55), (.27, .76, 1.2)); hy_ = lambda p: HI(p)[:, 1]
k = whole(f.mesh(33000, keep=lambda p: ss(-.78, -.88, hy_(p)) + ss(.62, .45, p[:, 2]) * .85)); k.normals()
k.p += k.n * (.008 * (fbm(k.p[:, 0] * 8, k.p[:, 1] * 6, k.p[:, 2] * 8) - .5) * ss(.5, .7, k.p[:, 2]) * ss(-.80, -.70, hy_(k.p)))[:, None]; k.normals(); p, n = k.p, k.n; x, y, z = np.abs(p[:, 0]), p[:, 1], p[:, 2]; ins = -n[:, 0] * np.sign(p[:, 0]); P2, N2 = HI(p), n @ RH; ya, za = P2[:, 1], P2[:, 2]
COAT, DK, LT, CRM, LEG, FACE = (hx(q) for q in ('#8b7663', '#5d4c40', '#b3a28d', '#e9e1d0', '#5a493d', '#6f5c4c'))
g = fbm(p[:, 0] * 6, y * 5, z * 6); st = noise(p[:, 0] * 30, y * 7, z * 30 + y * 12); mix = lambda c, q, w: lerp(c, q, np.clip(w, 0, 1)[:, None]); wob = .06 * (g - .5)
c = np.broadcast_to(COAT, p.shape).copy(); c = mix(c, DK, ss(.98, 1.14, z) * .42 + ss(.46, .26, g) * .16 + ss(.42, .2, st) * .16); c = mix(c, LT, ss(.55, .8, g) * .24 + ss(.58, .82, st) * .20)
side = ss(-.34, -.20, y) * ss(.56, .40, y); c = mix(c, LT, side * np.exp(-((z + wob - .905 - .04 * y) / .058) ** 2) * .85); c = mix(c, DK, side * np.exp(-((z + wob - .775) / .052) ** 2) * .62); c = mix(c, CRM * .97, ss(-.20, .10, y) * ss(.735, .665, z + wob) * ss(.52, .60, z) * .85)      # along the flank a pale line, a dark one under it, the belly pale
# the neck pale from the ears to the breast, running out over the shoulder in a ragged edge
nk = ss(-.40, -.60, y + .22 * (z - .95) + 2.2 * wob); c = mix(c, CRM, nk * .93); c = mix(c, LT * .92, nk * ss(.55, .85, n[:, 2]) * ss(.035, .0, x) * .55 + nk * ss(.52, .30, st) * .28)
lg = ss(.70, .50, z); c = mix(c, LEG, lg * .92); c = mix(c, DK * .85, ss(.50, .28, z) * ss(.0, .8, -n[:, 1]) * .40); c = mix(c, CRM * .92, ss(.35, .85, ins) * ss(.78, .62, z) * ss(.16, .34, z) * .50); c = mix(c, CRM * .96, ss(.150, .125, z + .25 * wob) * ss(.058, .066, z) * .86)      # a white sock over the hoof
rr = np.sqrt((x / .120) ** 2 + (np.maximum(0, z - .90) / .165) ** 2 + (np.maximum(0, .80 - z) / .22) ** 2); c = mix(c, CRM, ss(.55, .64, y) * ss(1.10, .85, rr + wob) * .95); c = mix(c, CRM * .97, ss(.25, .7, ins) * ss(.46, .60, y) * ss(.54, .70, z) * ss(.92, .82, z) * .8); c = mix(c, hx('#2a221d'), ss(.062, .052, z))
hd = ss(-.775, -.875, ya + .5 * wob); c = mix(c, FACE, hd * .92); c = mix(c, DK * .92, hd * ss(.2, .8, N2[:, 2]) * ss(-1.10, -.95, ya) * .70); c = mix(c, CRM * .92, hd * ss(-.25, -.8, N2[:, 2]) * ss(-1.06, -.98, ya) * .55); lipz = 1.352 - .10 * (ya + 1.10)
c = mix(c, hx('#cfc3b0'), ss(-1.060, -1.105, ya + .3 * wob) * .88); c = mix(c, hx('#54453b'), np.exp(-(((x - .0245) / .015) ** 2 + ((ya + 1.137) / .016) ** 2 + ((za - 1.388) / .013) ** 2)) * .95); c = mix(c, hx('#2a1f1c'), np.exp(-((za - lipz) / .0042) ** 2) * ss(-1.030, -1.055, ya) * .80)      # the muzzle furred to its very tip and pale
ed = np.linalg.norm((np.stack([x, ya, za], 1) - V(.058, -.926, 1.4675)) * V(1, .8, 1.1), axis=1); c = mix(c, CRM * .90, np.exp(-((ed - .029) / .008) ** 2) * .42); c = mix(c, hx('#241a17'), ss(.022, .015, ed)); c = mix(c, hx('#2f231e'), np.exp(-(((ya + .957) / .013) ** 2 + ((za - 1.454 - .3 * (ya + .957)) / .0045) ** 2)) * ss(.02, .03, x) * .85)
k.c = c; k.shade(f, .06, (.58, .53, .56), .10); parts = [(k, W)]
# the coat: long at the throat and the breast, short tufts over the back and the sides' edges, hair about the hooves
def way(p): u = float(ss(-.45, -.75, p[1])); return V(0, lerp(.55, .30, u), -1.0)
thr = lambda p, n: ss(.50, .60, p[:, 2]) * ss(-.44, -.56, p[:, 1]) * ss(-.835, -.775, hy_(p)) * (.16 + 1.2 * ss(.10, -.60, n[:, 2]) * ss(.65, .2, np.abs(n[:, 0])) + .35 * ss(.5, .95, n[:, 2]))
und = lambda p: float(ss(.115, .045, abs(p[0])) * ss(1.24, 1.0, p[2]))      # how far under the throat: there it hangs, at the sides it lies close
q = fur(k, 1700, thr, way, lambda p: lerp(.075, .165, und(p)), lambda p: lerp(.0150, .0190, und(p)), lambda p, m: lerp(CRM * .94, hx('#efe8da'), R.uniform(0, 1)), lambda p: .015 + .10 * und(p), mix=lambda p: .35 + .25 * und(p), soft=.72); parts.append((q, rooted(q, W)))
q = fur(k, 620, lambda p, n: ss(-.46, -.36, p[:, 1]) * ss(.70, .60, p[:, 1]) * ss(.66, .74, p[:, 2]) * (.18 + ss(.35, .9, n[:, 2]) + .8 * ss(-.2, -.8, n[:, 2]) * ss(.9, .8, p[:, 2])), lambda p: V(0, 1, -.30), lambda p: .056, .0135, lambda p, m: lerp(DK, LT, R.uniform(.1, .8)), .06, mix=.13, soft=.72); parts.append((q, rooted(q, W)))
q = fur(k, 240, lambda p, n: ss(.52, .60, p[:, 1]) * ss(.60, .70, p[:, 2]) * ss(1.0, .92, p[:, 2]), lambda p: V(0, .35, -1), lambda p: .060, .0130, lambda p, m: CRM, .08, mix=.06, soft=.72); parts.append((q, rooted(q, W)))
q = fur(k, 360, lambda p, n: ss(.092, .100, p[:, 2]) * ss(.150, .130, p[:, 2]) * ss(-.3, .2, n[:, 2] + .6), lambda p: V(0, 0, -1), lambda p: .030, .0085, lambda p, m: CRM * .96, .10, mix=.4, soft=.72); parts.append((q, rooted(q, W)))
parts.append((fur(k, 150, lambda p, n: ss(-.80, -.84, hy_(p)) * ss(-.90, -.86, hy_(p)) * ss(.45, .85, (n @ RH)[:, 2]), lambda p: RH @ V(0, -1, .15), lambda p: .038, .0085, lambda p, m: lerp(DK, FACE, R.uniform(0, 1)), .30, mix=.6), only('head')))      # a tuft on the brow, between the antlers
for i in range(22): a = R.uniform(-1, 1); q = lock([V(a * .018, .728, 1.000), V(a * .042, .800, .950), V(a * .030, .812, .840 + R.uniform(0, .035))], [.015, .021, .002], [.010, .012, .002], (0, 1, .4), 5, .2, 5); q.paint(lerp(CRM, hx('#f6f1e6'), R.uniform()) * R.uniform(.90, 1.05)); parts.append((q, only('tail')))
big, small = [], []
for s in (-1, 1):
    E_ = eye(H(s * .0540, -.926, 1.4675), .0145, s, None); o_ = E_[1].p.mean(0); E_[1].p = o_ + (E_[1].p - o_) * .62; E_[1].c[:] = hx('#cdd0cf'); parts += [(q, only('head')) for q in E_]
    EP = [H(s * a, b, d) for a, b, d in ((.050, -.812, 1.498), (.082, -.795, 1.520), (.112, -.782, 1.545), (.138, -.772, 1.572), (.156, -.768, 1.598))]; e = ear(EP, .032, tuple(RH @ V(s * .30, .88, .10)), FACE, hx('#d8ccb8')); parts.append((e, only('ear.L' if s > 0 else 'ear.R')))
    parts.append((fur(e, 46, lambda p, n: np.ones(len(p)), lambda p: V(s * .8, .2, .6), lambda p: .026, .0060, lambda p, m: lerp(FACE, CRM, R.uniform(.2, .9)), .25), only('ear.L' if s > 0 else 'ear.R')))
    BN = lambda t, a, q: lerp(hx('#5d4a39'), hx('#cdb893'), (ss(.35, 1.0, t) * .72 + .26 * noise(a * 2, t * 9))[:, None]); bm = lambda t, a: .16 * (noise(np.cos(a) * 3, np.sin(a) * 3, t * 16) - .5); TI = lambda t, a, q: lerp(hx('#7a634b'), hx('#e2d3b2'), ss(.1, 1, t)[:, None])
    def tine(L, b0, d, l, r, bow=(0, 0, 0)): d = V(*d) / np.linalg.norm(d); d = V(d[0] * s, d[1], d[2]); o = V(bow[0] * s, bow[1], bow[2]); L.append(tube([b0, b0 + d * l * .5 + o, b0 + d * l + o * .6], [r, r * .82, .0030], 8, 10, TI, None))
    def palm(L, P, w, th, up): q = lock(P, w, th, up, 12, .10, 10); q.normals(); t = np.repeat(np.linspace(0, 1, 13), 10); q.c = lerp(hx('#7d664e'), hx('#c9b48f'), (t * .8 + .2 * noise(q.p[:, 0] * 40, q.p[:, 1] * 40, q.p[:, 2] * 40))[:, None]); L.append(q)
    B = H(s * .040, -.848, 1.520); at_ = lambda L: [B + V(s * a, b, d) for a, b, d in L]
    # the bull's: far back and out, then up and forward over him in one long bow; a palm at the top, a branch over the brow, and on his left side alone the flat shovel down before the face
    A = at_([(0, 0, -.010), (.050, .095, .070), (.140, .245, .180), (.215, .325, .350), (.240, .285, .540), (.210, .150, .690), (.165, .030, .765)]); C = lambda u: spline(np.array(A), u); up_ = lambda p: V(s * .85, .1, -.35)
    big += [tube(A, [.0270, .0225, .0200, .0185, .0175, .0160, .0060], 10, 34, BN, bm), tube([A[0] - V(0, 0, .022), A[0], A[0] + V(s * .006, .010, .016), A[0] + V(s * .012, .020, .030)], [.024, .029, .0345, .0265], 12, 6, hx('#5a4634'))]
    b0 = C(.10); D_ = [b0, b0 + V(s * .035, -.110, .050), b0 + V(s * .050, -.215, .120), b0 + V(s * .045, -.290, .200)]; big.append(tube(D_, [.0165, .0140, .0125, .0090], 8, 14, BN, None)); palm(big, D_[2:] + [b0 + V(s * .035, -.335, .275)], [.012, .030, .020], [.010, .008, .004], (s * .9, .2, 0))
    for d, l in (((.15, -1, .25), .110), ((.05, -.75, .70), .120), ((-.05, -.25, 1), .110)): tine(big, D_[3] + V(0, -.02, .03), d, l, .0095, (0, 0, .008))
    tine(big, C(.52), (.10, 1, .42), .125, .0120, (0, 0, .012))
    palm(big, [C(.74), C(.86), C(.97)], [.014, .040, .022], [.012, .009, .004], up_)
    for u, d, l in ((.70, (.10, .75, .75), .150), (.80, (.05, .42, 1), .185), (.88, (-.05, .10, 1), .175), (.96, (-.15, -.55, .85), .130)): tine(big, C(u), d, l, .0115, (0, -.012, 0))
    if s > 0: Q_ = [H(.030, -.875, 1.530), H(.020, -.965, 1.575), H(.010, -1.055, 1.580)]; palm(big, [Q_[0], Q_[1], Q_[2]], [.012, .036, .046], [.012, .009, .005], (1, 0, 0)); [tine(big, H(.012, -1.020 - .030 * (i > 0), 1.560 + .022 * i), tuple(RH @ V(0, -1, (-.25, .20, .75)[i])), .075, .0085) for i in range(3)]
    # the cow's: thin, a hand and a half high, a prong before and a fork
    A = at_([(0, 0, -.010), (.034, .070, .060), (.080, .150, .170), (.105, .160, .300), (.090, .095, .410)]); small += [tube(A, [.0165, .0130, .0115, .0100, .0030], 8, 20, BN, bm), tube([A[0] - V(0, 0, .015), A[0] + V(0, 0, .004), A[0] + V(s * .006, .010, .018)], [.016, .021, .0155], 10, 5, hx('#5a4634'))]
    for u, d, l in ((.10, (.15, -1, .75), .120), (.55, (.05, .9, .7), .090), (.78, (0, .55, 1), .085)): tine(small, spline(np.array(A), u), d, l, .0085)
MORE = [('antlersBull', [(q, only('head')) for q in big]), ('antlersCow', [(q, only('head')) for q in small])]

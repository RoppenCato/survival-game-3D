"""The butcher (read by people.py; Bruce, 2027-01-01): a broad, friendly man of about fifty. Four pieces of his own, each a mesh in game/models/people.glb:
shirtBroad, a linen shirt cut for a big belly, its sleeves rolled over the elbow; forearms, the bare arms that come out of it; apronHide, a hide apron over that belly, a steel and a knife at its string;
head_butcher, bald on the crown with a fringe round it, a great moustache and a shaven chin. Nobody else in the game goes without a beard but with that under his nose."""
def broad(f, off, hem, sleeve, **k):
    man_body(f, off, hem, sleeve, belly=.055, **k)
    f.ell((0, -.048, 1.085), (.162 + off, .126 + off, .150), .07); f.ell((0, .0, .965), (.150 + off, .122 + off, .10), .06)
    f.ell((0, .072, 1.400), (.090, .040 + off, .100), .04)      # no hollow between the shoulder blades: the shirt came out through
    for s in (-1, 1): f.ell((s * .185, .020, 1.425), (.085, .066 + off * .5, .066 + off * .5), .05)
    return f
ROLL = .425      # how far out the rolled sleeve ends
@mesh
def shirtBroad():
    k, f = tailored(broad, .018, .665, 8200, sleeve=ROLL, r=(.076, .068, .058), pleats=(12, .008), waist=1.0); wool(k, f, DUST(.66, .80, .2)); T = [(rimof(f, .088, col=hx('#d8d0be')), None)]
    for s in (-1, 1):
        for i, (x, out, r) in enumerate(((ROLL + .004, .003, .0125), (ROLL - .015, .006, .0135), (ROLL - .034, .003, .0115))):      # the cloth rolled on itself, three turns
            P = cuffline(f, s * min(x, ROLL - .006), 26, out); P[:, 0] = s * (x + .004 * np.sin(np.linspace(0, 6.283, 27) * 2 + i * 2)); q = tube(P, [r, r * 1.12, r * .92, r], 7, 30, lambda t, a, p: np.clip(CLOTH[0] * (.86 + .26 * noise(p[:, 0] * 60, p[:, 1] * 30, p[:, 2] * 30))[:, None], 0, 1)); T.append((q, ('Arm', 'ForeArm')))
    return {'': [(k, garment(top=1.0))], '_trim': T}
@mesh
def forearms():
    """his bare arms from over the elbow to the fingers' ends, thick, the hair on them dark"""
    o = []
    for q in limbs_skin(False)[:2]:
        q = fewer(trim(q, lambda p: np.abs(p[:, 0]) > .375), 3600, lambda p: .25 + .75 * ss(.70, .76, np.abs(p[:, 0])), 3.0); x = np.abs(q.p[:, 0]); k = lerp(1.17, 1.10, ss(.62, .76, x)); q.p[:, 1] = .02 + (q.p[:, 1] - .02) * k; q.p[:, 2] = 1.418 + (q.p[:, 2] - 1.418) * k
        x, y, z = q.p.T; x = np.abs(x); h = ss(.50, .56, x) * ss(.73, .66, x) * ss(-.01, .03, y) * ss(.42, .62, noise(x * 30, y * 130, z * 130)); q.c = np.clip(lerp(lerp(q.c, hx('#d08a68'), .30), hx('#8a6244'), (h * .42)[:, None]), 0, 1); q.n = None; q.normals(); o.append((q, None))
    return o
@mesh
def apronHide():
    """the apron as people have it, laid over his own body, of hide: dark, worn pale where he leans on the table, sewn round its edge"""
    G = globals(); was = G['fields']; G['fields'] = lambda *a: was((broad, .024, dict(r=(.076, .068, .058))))
    try: o = apron()
    finally: G['fields'] = was
    k, W = o[''][0]; p = k.p; n = fbm(p[:, 0] * 9 + 2, p[:, 1] * 6, p[:, 2] * 7); g = noise(p[:, 0] * 120, p[:, 1] * 90, p[:, 2] * 120); c = lerp(hx('#3d291c'), hx('#694a33'), ss(.28, .72, n)[:, None]) * (.90 + .2 * g)[:, None]
    worn = np.exp(-((p[:, 2] - 1.00) / .055) ** 2) * ss(.17, .05, np.abs(p[:, 0])) * ss(.35, .6, n); c = lerp(c, hx('#a07f5d'), (worn * .6)[:, None]); k.c = c
    lo, hi = p[:, 2].min(), p[:, 2].max(); e = np.minimum(p[:, 2] - lo, hi - p[:, 2]); k.c = lerp(k.c, hx('#21150c'), (np.exp(-((e - .016) / .006) ** 2) * .6)[:, None])
    T = []
    for q, w in o['_trim']: q.c = np.clip(q.c * (hx('#33231a') / hx('#a08a66')), 0, 1); T.append((q, w))
    U = was((broad, .024, dict(r=(.076, .068, .058)))); B = around(U, 1.040, 48, .021); T += knife(B, 9)
    a = B[39]; d = V(a[0], a[1] - .012, 0); d /= np.linalg.norm(d); a = a + d * .010; t = V(.02, -.02, -1); t /= np.linalg.norm(t)      # his steel: a ring, a grip of horn, a round file of iron
    T += [(tube([a + t * (.010 + .013 * math.cos(u)) + V(-d[1], d[0], 0) * .013 * math.sin(u) for u in np.linspace(0, 6.283, 11)], [.003, .003], 5, 12, hx('#c0a05c')), ('Hips', 'Spine')), (tube([a + t * .024, a + t * .07, a + t * .125], [.010, .0125, .0105], 9, 6, hx('#3a2a20'), cap=True), ('Hips', 'Spine')),
          (tube([a + t * .122, a + t * .132], [.014, .014], 9, 2, hx('#c0a05c'), cap=True), ('Hips', 'Spine')), (tube([a + t * .130, a + t * .25, a + t * .385], [.0068, .0062, .0030], 8, 8, hx('#9aa1a6'), cap=True), ('Hips', 'Spine'))]
    return {'': [(k, W)], '_trim': T}
@mesh
def head_butcher():
    """broad and ruddy, round in the cheek, lines of laughter at his eyes; a moustache one could hang a ham on"""
    line = curve([(0, 28), (.5, 27.5), (.9, 24.0), (1.12, 19.0), (1.34, 15.8), (1.46, 11.5), (1.56, 11.5), (1.68, 14.0), (1.95, 11), (2.2, 5.5), (3.2, 5.0)]); cols = ('#3b2a1e', '#6a5140', '#a08a74')
    h = Head(47, skin='#dc9f7e', deep='#ac6c52', red='#cc6450', iris='#5f7f96', brow=('#3b2a1e', '#6a5140'), jw=1.13, jr=1.06, chin=1.06, cb=1.28, br=.98, nb=1.34, nl=-.12, nz=.22, lf=1.0, lw=1.10, mc=.70, eo=.50, et=-.10, ck=.90, pit=.25, bag=.45, age=.75, browth=1.35, browup=.75, browin=1.15, neck=1.14, line=line, scalp='#b98e74', tris=4600, stubble='#7d6656', stub=.34, rosy=.34, w=1.06, wj=1.07); D = h.cols = tuple(hx(q) for q in cols); R = h.R
    h.hair(cols, (0, .25, .97), lambda a, Z: .85 + .5 * ss(18, 12, Z), line, 1200, 9, .9, edge=.8)
    for i in range(17):      # the fringe, short, standing out a little over the ears
        u = lerp(-1, 1, i / 16); a_ = math.pi + u * 1.62; o = V(math.sin(a_), -math.cos(a_), 0); a = h.touch(V(8 * o[0], 1.6 + 9 * o[1], 14.6 - 1.2 * abs(u) + R.uniform(-.8, .8)), .8); ln = R.uniform(5.0, 6.8) * (1 - .25 * abs(u))
        h.strand([a + V(0, 0, 1.2), a + o * .7 + V(0, 0, -ln * .3), a + o * .5 + V(0, 0, -ln * .7), a + o * R.uniform(-.2, .5) + V(0, 0, -ln)], [.6, 1.4, 1.2, .08], [.3, .55, .45, .05], o, 6, 4, some(h, .30))
    moustache(h, D, 1.38, .70, 1.24, .30)
    return out_h(h, [chestskin(h.a['skin'])])

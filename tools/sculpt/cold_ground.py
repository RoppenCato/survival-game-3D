"""What lies and stands on the cold land's ground and in its ice (read by cold_nature.py)."""
ICES = ('#e2f0f5', '#a9cddd', '#6f9fbd', '#3e6d90')
BONE_ = ('#d9cfb8', '#b7aa90', '#8b8069')


def lump(c, r, seed, scale, sides, rows, rough, col): return OUT.ball(c, np.array(scale, float) * r, seed or 1, hx(col), sides, rows, rough, 0.0)


def iced(s, seed=0, deep=.0, top=1.0):
    """ice: pale where it is worn white, blue where one looks into it"""
    s.normals(); g = fbm(s.p[:, 0] * .9 + seed, s.p[:, 1] * .9, s.p[:, 2] * 1.4); up = ss(.2, .8, s.n[:, 2]); c = lerp(hx(ICES[2]), hx(ICES[1]), ss(.30, .62, g)[:, None]); c = lerp(c, hx(ICES[0]), np.clip(ss(.52, .72, g) * .7 + up * .45 * top, 0, 1)[:, None]); c = lerp(c, hx(ICES[3]), (ss(.0, -.5, s.p[:, 2]) * .8 + deep * ss(.5, .3, g))[:, None].clip(0, 1)); s.c = np.clip(c, 0, 1); s.w = np.zeros(len(s.p)); return s


def lee(b, r, seed, h=.4, a0=.4):
    """the drift that lies in the shelter of a thing of radius r"""
    A = np.linspace(a0, a0 + 2.7, 8); b.white(drift([(math.cos(a) * r * .92, math.sin(a) * r * .92) for a in A], .32 + r * .34, h, seed, lean=.25))


# --- stones
def boulder(seed, r, planes=11, deep=.34, big=False):
    def make(b):
        c = (0, 0, r[2] * .34); s = crag(c, r, seed, pick(9000 if big else 4200, 900 if big else 420), max(r) / (30 if not far() else 17), planes=planes, rough=.24); rockpaint(s, seed); b += s; rocksnow(b, s, deep, seed, .55); lee(b, max(r[0], r[1]) * .95, seed, deep * 1.1, seed % 6)
    return make


for i_, r_ in enumerate([(.62, .50, .52), (1.05, .82, .84), (1.5, 1.2, 1.3), (1.9, 1.35, 1.0)]): piece('cold_boulder_%d' % (i_ + 1), boulder(801 + i_, r_, deep=.16 + .10 * r_[2]))
for i_, r_ in enumerate([(3.4, 2.3, 3.0), (2.6, 2.4, 4.6), (4.6, 2.6, 2.2)]): piece('cold_rock_%d' % (i_ + 1), boulder(821 + i_, r_, planes=15, deep=.40, big=True))


# --- snow by itself
def drifted(seed, path, w, h): return lambda b: b.white(drift(path, w, h, seed, lean=.3, step=.28))
piece('cold_drift_1', drifted(831, [(-2.6, .2), (-1, -.15), (.8, .1), (2.6, -.25)], 1.25, .55)); piece('cold_drift_2', drifted(832, [(-4.2, -.6), (-2, .3), (.5, .5), (3, -.1), (4.4, -.9)], 1.8, .95)); piece('cold_drift_3', drifted(833, [(-1.3, 0), (0, .2), (1.3, -.1)], .85, .34))


def cornice(seed, ln=4.0):
    """a snow edge the wind has built out over a drop: 4 m of it, along x, the drop toward -y; the ends meet each other"""
    def make(b):
        X = np.linspace(-ln / 2, ln / 2, pick(19, 7)); prof = [(2.6, .0), (1.9, .18), (1.1, .40), (.4, .58), (-.12, .66), (-.50, .60), (-.70, .42), (-.68, .24), (-.46, .14), (-.20, .02), (-.10, -.30), (-.16, -.9), (-.10, -1.7)] if not far() else [(2.6, 0), (1.1, .4), (-.1, .66), (-.66, .40), (-.25, .05), (-.12, -.8), (-.10, -1.7)]
        P = np.array([[(x, y * (1 + (.55 if y < 0 else .1) * e * (noise(x * .9 + seed, k * .25) - .5) * 2), z + (.30 * e * (noise(x * .7 + seed, 3.3) - .5) + .05 * e * noise(x * 3 + seed, k * .8)) * (z > .1)) for k, (y, z) in enumerate(prof)] for x in X for e in (ss(ln / 2, ln / 2 - .8, abs(x)),)]); b.white(paintsnow(up_net(P[:, ::-1], V(1, 1, 1)), seed)); s = b.snow[-1]
        if (s.n[:, 2] * (s.p[:, 2] > .3)).sum() < 0: s.f = s.f[:, ::-1]; paintsnow(s, seed)
        E = P[:, [i for i, q in enumerate(prof) if q[1] in (.42, .40) and q[0] < 0][0]]; b.white(icicles(E + V(0, .10, -.10), seed, .5, .13, .8))
    return make
piece('cold_edge_1', cornice(841)); piece('cold_edge_2', cornice(846))


# --- ice
def plate(b, seed, rx, ry, thick, n=22, sink=.0, snow=.6, low=None):
    """a flat piece of ice with a broken outline, cracks white in it, snow blown over part of it"""
    R = np.random.RandomState(seed); n = pick(n, 9); A = (np.arange(n) + R.uniform(-.28, .28, n)) / n * PI2; q = R.uniform(.80, 1.10, n) * (1 + .22 * (noise(np.cos(A) * 1.4 + seed, np.sin(A) * 1.4) - .5) * 2); O_ = np.stack([np.cos(A) * rx * q, np.sin(A) * ry * q], 1); rings = [(1.0, -.01), (.97, .0), (.7, 0), (.42, 0), (.16, 0), (.0, 0)] if not far() else [(1.0, 0), (.5, 0), (0, 0)]
    top = np.array([np.c_[O_ * k, np.full(n, sink + z + .012 * noise(O_[:, 0] * k * 2, O_[:, 1] * k * 2))] for k, z in rings]); s = net(top[::-1], V(1, 1, 1), loop=True); s.normals()
    if s.n[:, 2].mean() < 0: s.f = s.f[:, ::-1]
    b += iced(s, seed, .55, .25); low = thick if low is None else low; side = np.array([np.c_[O_ * k, np.full(n, sink + z)] for k, z in ((1.0, -.01), (1.02, -thick * .35), (.99, -thick), (.90, -thick - low * .5))]); s = net(side, V(1, 1, 1), loop=True); s.normals()
    if (s.n[:, :2] * s.p[:, :2]).sum() < 0: s.f = s.f[:, ::-1]
    s = iced(s, seed + 1, .2, .2); s.c = lerp(s.c, hx(ICES[0]), (ss(-thick * .5, 0, s.p[:, 2] - sink) * .7)[:, None]); b += s
    if not far():              # cracks: white threads that fork
        for i in range(5):
            a = R.uniform(0, PI2); p = V(math.cos(a) * rx * .85, math.sin(a) * ry * .85, 0); d = -unit(p + V(*R.uniform(-.4, .4, 2) * rx, 0)); w = .012 + .010 * R.rand(); Q = [p]
            while len(Q) < 9: d = unit(d + V(*R.uniform(-.5, .5, 2), 0)); Q.append(Q[-1] + d * min(rx, ry) * R.uniform(.10, .24))
            Q = np.array(Q) + V(0, 0, sink + .016); G = np.gradient(Q, axis=0); S = np.stack([G[:, 1], -G[:, 0], G[:, 0] * 0], 1); S /= np.linalg.norm(S, axis=1, keepdims=True) + 1e-9; t = np.linspace(1, .15, len(Q))[:, None]; b += up_net(np.stack([Q - S * w * t, Q + S * w * t], 1), hx('#f2fafc'))
    if snow:
        for i in range(pick(4, 2)): a = R.uniform(0, PI2); k = R.uniform(.15, .62); rr = R.uniform(.24, .46) * snow; b.white(cushion((math.cos(a) * rx * k, math.sin(a) * ry * k, sink - .01), rx * rr * 1.3, ry * rr, .06 + .16 * thick, seed + i, R.uniform(0, 3), sag=0))
    return O_


piece('cold_ice_1', lambda b: plate(b, 851, 2.6, 2.1, .10)); piece('cold_ice_2', lambda b: plate(b, 852, 4.2, 3.0, .12)); piece('cold_ice_3', lambda b: plate(b, 853, 1.5, 1.2, .08))
# floes lie in the water: 0 is its surface
piece('cold_floe_1', lambda b: plate(b, 861, 1.9, 1.5, .55, sink=.24, snow=1.0, low=.7)); piece('cold_floe_2', lambda b: plate(b, 862, 3.4, 2.4, .70, sink=.30, snow=1.0, low=.9)); piece('cold_floe_3', lambda b: plate(b, 863, .9, .75, .40, sink=.15, snow=.9, low=.4))


def hummock(seed, n, ln):
    """pressed ice: slabs shoved up over each other where two sheets have met"""
    def make(b):
        R = np.random.RandomState(seed)
        for i in range(pick(n, n // 2)):
            t = R.uniform(-.5, .5); sz = (R.uniform(.5, 1.05), R.uniform(.35, .8), R.uniform(.10, .19)); s = iced(ashlar((0, 0, 0), sz, seed + i, ['#ffffff'], pick(4, 1), .0, 3, 9.0, .10), seed + i, .1); a, e = R.uniform(-.5, .5) + (0 if R.rand() < .7 else 1.6), R.uniform(.25, 1.0) * R.choice([-1, 1]); M = np.array([[math.cos(e), 0, math.sin(e)], [0, 1, 0], [-math.sin(e), 0, math.cos(e)]]); s = turn(tilt(s, M), a + math.pi / 2, (t * ln, R.uniform(-.55, .55) * (1 - abs(t)), .05 + R.uniform(0, .75) * (1 - 1.6 * abs(t)))); b += s
        b.white(drift([(-ln / 2, .3), (0, .65), (ln / 2, .2)], .75, .42, seed, lean=-.2)); b.white(drift([(-ln * .4, -.4), (ln * .1, -.6), (ln * .45, -.3)], .6, .30, seed + 1, lean=.2))
    return make
piece('cold_hummock_1', hummock(871, 17, 5.0)); piece('cold_hummock_2', hummock(875, 11, 3.0))


def curtain(seed, w, long_, thick=.22):
    """a hanging curtain of ice: its upper edge at 0, along x, the wall behind it at y 0"""
    def make(b):
        n = pick(int(w / .11), int(w / .30)); R = np.random.RandomState(seed); xs = (np.arange(n) + R.uniform(.2, .8, n)) / n * w - w / 2; k = pick(7, 4)
        for i, x in enumerate(xs):
            e = min(1, (w / 2 - abs(x)) / (w * .22) + .22); l = long_ * e * (.30 + .95 * noise(x * 1.7 + seed, 1.1)) * R.uniform(.7, 1.15); r = min(.17, .035 + .055 * l) * R.uniform(.8, 1.3) * pick(1, 1.7); y = -r * .7 - thick * R.uniform(0, .5)
            Q = [V(x, y + .05, .10), V(x + R.uniform(-.02, .02), y - .03, -l * .22), V(x + R.uniform(-.04, .04), y, -l * .6), V(x + R.uniform(-.05, .05), y + .02, -l)]; s = tube(Q, [r * 1.25, r * 1.1, r * .62, .004], k, pick(6, 2)); b += iced(s, seed + i, .15, .1); t = np.clip(-s.p[:, 2] / l, 0, 1); s.c = lerp(s.c, hx(ICES[0]), (ss(.35, .0, t) * .6)[:, None])
        X = np.linspace(-w / 2 - .1, w / 2 + .1, pick(int(w * 5), int(w * 1.6))); P = np.array([[(x, .06, .22 * q), (x, -thick * .7 * q, .20 * q + .04), (x, -thick * 1.35 * q, .06), (x, -thick * 1.1 * q, -.16 * q), (x, .02, -.24 * q)] for x in X for q in (.45 + .85 * min(1, (w / 2 + .1 - abs(x)) / .5) * (.55 + .7 * noise(x * 2 + seed, 5)),)]); s = net(P, V(1, 1, 1)); s.normals()
        if (s.n @ V(0, -1, .5)).sum() < 0: s.f = s.f[:, ::-1]
        b += iced(s, seed, .1, .3); b.white(snowsheet(lambda u, v: np.stack([u, v - thick * .4, u * 0 + .17], -1), (-w / 2 + .1, w / 2 - .1), (-thick * .3, thick * .35), .16, seed, (.05, .05), .03, .10, .05, step=.25, corner=.10))
    return make
piece('cold_icicles_1', curtain(881, 1.8, 1.0)); piece('cold_icicles_2', curtain(882, 3.6, 1.9, .30)); piece('cold_icicles_3', curtain(883, 5.0, 3.2, .42))


def icefall(seed, w, h, shelves, tris):
    """a waterfall that has stopped: columns and curtains grown together over ledges in the rock, along x, falling toward -y; its lip is h high"""
    def make(b):
        R = np.random.RandomState(seed); vox = pick(.085, .17) * h / 9; f = Field((-w / 2 - 1.2, -3.4 * h / 9 - .6, -.5), (w / 2 + 1.2, 1.7, h + .7), vox); Zs = [h] + list(shelves) + [0.0]; out = lambda z: -2.0 * (1 - z / h) ** .9 * h / 9
        lip = lambda i, x: Zs[i] + (0 if i in (0, len(Zs) - 1) else (noise(x * .55 + seed + i * 7, 2.2) - .5) * h * .34)      # no ledge lies level all the way across
        for i in range(len(Zs) - 1):
            n = int(w * (1.0 + .22 * i) / .46); ww = w * (.74 + .13 * i)
            for j in range(n):
                x = ((j + .5) / n - .5) * ww + R.uniform(-.15, .15); z1, z0 = lip(i, x), lip(i + 1, x); r = R.uniform(.13, .42) * (h / 9) ** .5 * (1.2 - .5 * abs(x) / ww); y1, y0 = out(z1) + R.uniform(-.2, .2), out(z1) - .35 + R.uniform(-.35, .15); q = R.rand()
                if q < .30 and i < len(Zs) - 2: z0 = lip(i + 2, x); y0 = out(z0) + .1             # some columns pass the ledge and go on down
                end = z0 - .1 if q < .72 or i == len(Zs) - 2 and abs(x) < ww * .3 else lerp(z1, z0, R.uniform(.35, .8))
                f.chain([V(x, y1 + .5, z1 + .05), V(x, y1 - .10, z1 - .12), V(x + R.uniform(-.1, .1), y0, lerp(z1, z0, .5)), V(x + R.uniform(-.1, .1), y0 + R.uniform(-.1, .2), end)], [r * .9, r * 1.12, r * .95, r * (1.35 if end < z0 else .30)], .16)
            for x in np.linspace(-.42, .42, 4 + i) * ww: x = x + R.uniform(-.3, .3); z0 = lip(i + 1, x); f.ell((x, out(z0) + .1 + R.uniform(-.25, .25), z0 - .18), (ww * R.uniform(.12, .22), R.uniform(.7, 1.15) * (h / 9) ** .5 + .15, R.uniform(.35, .6)), .45)
        f.box((0, .95, h * .5), (w * .40, .6, h * .5), None, .3, .4); f.push(lambda X, Y, Z: .05 * (fbm(X * 3.4 + seed, Y * 3.4, Z * .8) - .5) * 2); s = iced(f.mesh(pick(tris, tris // 7)), seed, .45, .5); q = noise(s.p[:, 0] * 5.5 + seed, s.p[:, 1] * 5.5, s.p[:, 2] * .35); s.c = np.clip(lerp(s.c, hx(ICES[0]), (ss(.60, .78, q) * .75)[:, None]) * (.86 + .22 * noise(s.p[:, 0] * 3, s.p[:, 1] * 3, s.p[:, 2] * .5))[:, None], 0, 1); b += s; rocksnow(b, s, .20, seed, .72)
        for z in Zs[:-1]:
            for q in (-1, 1): b.white(icicles([(q * w * .20 - w * .16, out(z) - .42, z - .30), (q * w * .20 + w * .16, out(z) - .42, z - .30)], seed + int(z * 3), .9 * h / 9 + .3, .16, .8, .03))
        b.white(drift([(-w * .55, out(0) - .5), (0, out(0) - 1.0), (w * .55, out(0) - .4)], .9, .45, seed))
    return make
piece('cold_icefall_1', icefall(891, 5.2, 9.0, (6.1, 3.0), 26000)); piece('cold_icefall_2', icefall(895, 2.6, 4.2, (2.0,), 11000))


# --- what peeps out of the snow
def leaf_(P, D, N, wid, ln, col):
    """small leaves seen from both sides: a leaf is two faces and their backs"""
    P, D, N = (np.asarray(q, float) for q in (P, D, N)); D = D / np.linalg.norm(D, axis=1, keepdims=True); S = np.cross(D, N); S /= np.linalg.norm(S, axis=1, keepdims=True) + 1e-9; n = len(P); p = np.stack([P, P + D * ln * .5 + S * wid / 2, P + D * ln, P + D * ln * .5 - S * wid / 2], 1).reshape(-1, 3); g = np.arange(n)[:, None] * 4; f = np.concatenate([g + [0, 1, 2], g + [0, 2, 3]]); k = len(p); s = Skin(np.r_[p, p], np.r_[f, f[:, ::-1] + k]); m = np.repeat(N / np.linalg.norm(N, axis=1, keepdims=True), 4, 0); s.n = np.r_[m, m * .4 + V(0, 0, .3)]; s.n /= np.linalg.norm(s.n, axis=1, keepdims=True); s.c = np.tile(np.repeat(np.clip(col, 0, 1), 4, 0), (2, 1)); s.w = np.zeros(k * 2); return s


def peeping(kind, seed, rx, ry, n):
    def make(b):
        R = np.random.RandomState(seed); n_ = pick(n, max(4, n // 3)); b.white(cushion((0, 0, -.05), rx * 1.15, ry * 1.15, .13, seed, sag=0)); Z_ = b.snow[-1].p; snowz = lambda x, y: Z_[np.argmin((Z_[:, 0] - x) ** 2 + (Z_[:, 1] - y) ** 2), 2]; P, D, N, W_, L_, C = [], [], [], [], [], []
        for i in range(n_):
            a = R.uniform(0, PI2); k = math.sqrt(R.rand()) * .92; x, y = math.cos(a) * rx * k, math.sin(a) * ry * k; z = snowz(x, y) - .03; o = unit(V(x * .9, y * .9, .9) + V(*R.uniform(-.35, .35, 3)))
            if kind == 'dwarf':
                h = R.uniform(.28, .74); Q = [V(x, y, z), V(x, y, z) + o * h * .5 + V(0, 0, .04), V(x, y, z) + o * h]; b += tube(Q, [.010, .007, .003], pick(4, 3), pick(4, 2), col=hx('#4a3532')); b.white(snowline(Q, [.010, .007, .003], seed + i, .03, 0, .08)) if i % 2 else 0
                for v in np.linspace(.35, .95, pick(5, 2)):
                    q = spline(np.array(Q), v); g = unit(o + V(*R.uniform(-.9, .9, 3))); b += tube([q, q + g * .09, q + g * .17], [.005, .004, .002], 3, 2, col=hx('#54403c'))
                    if R.rand() < .7: P.append(q + g * .12); D.append(g + V(0, 0, -.4)); N.append(V(*R.uniform(-1, 1, 2), 1)); W_.append(.045); L_.append(.05); C.append(lerp(hx('#8d3f23'), hx('#b8702d'), R.rand()))
            elif kind == 'heather':
                for j in range(pick(5, 2)):
                    g = unit(o + V(*R.uniform(-.5, .5, 3))); h = R.uniform(.14, .30); q = V(x, y, z) + V(*R.uniform(-.05, .05, 2), 0); b += tube([q, q + g * h], [.006, .003], 3, 1, col=hx('#5b4038'))
                    for v in np.linspace(.25, 1.0, pick(8, 3)): e = R.uniform(0, PI2); P.append(q + g * h * v); D.append(g * .7 + V(math.cos(e), math.sin(e), .1) * .8); N.append(V(math.cos(e), math.sin(e), 1)); W_.append(pick(.022, .05)); L_.append(pick(.042, .08)); C.append(lerp(hx('#54603a'), hx('#8a5a66'), ss(.45, .8, v) * R.uniform(.5, 1)))
            else:           # lingon: dark leaves that keep all winter, and the last red berries
                for j in range(pick(8, 3)): e = R.uniform(0, PI2); q = V(x, y, z + .02) + V(math.cos(e), math.sin(e), 0) * R.uniform(.01, .07) + V(0, 0, R.uniform(.02, .13)); P.append(q); D.append(V(math.cos(e), math.sin(e), .35)); N.append(V(math.cos(e) * .4, math.sin(e) * .4, 1)); W_.append(pick(.034, .06)); L_.append(pick(.055, .10)); C.append(lerp(hx('#2b4a2c'), hx('#4f7436'), R.rand()))
                if i % 2 == 0:
                    for j in range(3): b += lump(V(x, y, z) + V(*R.uniform(-.05, .05, 2), R.uniform(.05, .13)), .017, None, (1, 1, 1), pick(6, 4), pick(4, 3), 0, '#b02a26') if True else 0
        b += leaf_(P, D, N, np.array(W_)[:, None], np.array(L_)[:, None], np.array(C))
    return make
piece('cold_dwarfBirch_1', peeping('dwarf', 901, .55, .45, 13)); piece('cold_dwarfBirch_2', peeping('dwarf', 902, .8, .5, 18)); piece('cold_heather_1', peeping('heather', 903, .50, .42, 22)); piece('cold_heather_2', peeping('heather', 904, .75, .48, 32)); piece('cold_lingon_1', peeping('lingon', 905, .45, .38, 26)); piece('cold_lingon_2', peeping('lingon', 906, .62, .40, 34))


def loaf(Q, rr, seed, high, wide=1.15):
    """snow lying round and soft along a thick trunk, thinner here and there, gone where it has slid"""
    Q = np.array(Q, float); ln = np.linalg.norm(np.diff(Q, axis=0), axis=1).sum(); n = pick(max(8, int(ln / .13)), max(5, int(ln / .5))); T = np.linspace(0, 1, n + 1); P = np.array([spline(Q, u) for u in T]); D = np.gradient(P, axis=0); D /= np.linalg.norm(D, axis=1, keepdims=True); S = np.cross(D, V(0, 0, 1)); S /= np.linalg.norm(S, axis=1, keepdims=True); N = np.cross(S, D); r = np.interp(T, np.linspace(0, 1, len(rr)), rr)
    ends = np.sqrt(np.clip(np.minimum(T, 1 - T) * ln / .35, 0, 1)); lie = ends * lerp(.45, 1.0, noise(T * ln * .55 + seed, 1.3)) * ss(.16, .40, noise(T * ln * .42 + seed, 8.8)); rows = []
    for a in np.linspace(-wide, wide, pick(11, 5)):
        k = max(0.0, 1 - (abs(a) / wide) ** 2.6); w = wide * (1 + .22 * (noise(T * ln * 1.1 + seed, 4 + np.sign(a)) - .5) * 2) * (a / wide); h = lie * high * k * (.8 + .4 * noise(T * ln * 1.3 + seed, a + 5)) + (.012 if k > .1 else -.02) * ss(.02, .25, lie) - .10 * r * ss(.12, .0, lie)
        rows.append(P + S * (np.sin(w) * r)[:, None] + N * (np.cos(w) * r)[:, None] + (S * np.sin(w)[:, None] * .35 + V(0, 0, 1)) * h[:, None])
    return paintsnow(up_net(np.stack(rows, 1), V(1, 1, 1)), seed)


def rootplate(b, seed, at_, r, k=1.0):
    """the plate of earth and roots a wind has torn up with the tree: flat, on edge, the great roots flowing out of the trunk and over its rim"""
    R = np.random.RandomState(seed); c = V(at_[0] - .16, at_[1], at_[2] + .16 * k); lo, hi = c - V(.62, 1.35, 1.0) * k, c + V(.95, 1.35, 1.35) * k; vox = pick(.030, .055); earth, wood_ = Field(lo, hi, vox), Field(lo, hi, vox)
    earth.ell(c, V(.15, .74, .70) * k); [earth.ell(c + V(R.uniform(-.10, .04), math.cos(a) * .50, math.sin(a) * .48) * k, V(.15, R.uniform(.22, .34), R.uniform(.20, .32)) * k, .10) for a in R.uniform(0, PI2, 7)]
    earth.push(lambda X, Y, Z: .16 * (fbm(X * 2.4 + seed, Y * 2.4, Z * 2.4) - .5) + .07 * (noise(X * 9, Y * 9 + seed, Z * 9) - .5)); tips = []; n = 10
    for i in range(n):
        a = (i + R.uniform(-.28, .28)) / n * PI2; long_ = R.uniform(.82, 1.12) * k; out = lambda q, t, x: at_ + V(x, math.cos(a + t) * q, math.sin(a + t) * q + .16 * k * min(1, q / .5)); t1, t2 = R.uniform(-.16, .16, 2)
        P = [out(r * .55, 0, .85 * k), out(r * .98, 0, .34 * k), out(r * 1.35, t1 * .4, .06 * k), out(long_ * .62, t1, -.06 * k), out(long_ * .85, t1 + t2, -.12 * k), out(long_, t1 + t2 * 2, R.uniform(-.24, .02) * k)]; g = R.uniform(.8, 1.25); rr = [r * .22, r * .34 * g, r * .33 * g, r * .22 * g, r * .13 * g, r * .07]
        wood_.chain(P, rr, .05); tips.append((P[-1], unit(P[-1] - P[-2]), r * .075))
        if i % 2 == 0: a2 = R.choice([-1, 1]) * .5; Q2 = [P[3], out(long_ * .80, t1 + a2 * .5, -.02 * k), out(long_ * .98, t1 + a2, -.10 * k)]; wood_.chain(Q2, [r * .15, r * .10, r * .055], .03); tips.append((Q2[-1], unit(Q2[-1] - Q2[-2]), r * .06))
    wood_.push(lambda X, Y, Z: .022 * (noise(X * 11 + seed, Y * 11, Z * 11) - .5) * 2); earth.d = smin(earth.d, wood_.d, .04); s = earth.mesh(pick(5200, 700)); s.normals(); d = wood_.at(s.p); g = fbm(s.p[:, 0] * 3, s.p[:, 1] * 3 + seed, s.p[:, 2] * 3); f = noise(s.p[:, 0] * 14, s.p[:, 1] * 14, s.p[:, 2] * 14)
    soil = lerp(hx('#3b2c22'), hx('#6a5140'), g[:, None]) * (.80 + .4 * f)[:, None]; root = lerp(hx('#6e5443'), hx('#a08468'), g[:, None]) * (.78 + .36 * f)[:, None]; s.c = np.clip(lerp(root, soil, ss(.006, .045, d)[:, None]), 0, 1); s.w[:] = 0; b += s; rocksnow(b, s, .13, seed, .60)
    for p, D, t_ in tips:          # and the fine ends, that hang
        for m in range(pick(2, 0)): e = unit(D + V(*R.uniform(-.5, .5, 3))); l = R.uniform(.22, .50) * k; b += tube([p - D * .05, p + e * l * .35, p + e * l * .7 + V(*R.uniform(-.06, .06, 3)) - V(0, 0, l * .14), p + e * l * .9 - V(0, 0, l * .42)], [t_ * .8, t_ * .55, t_ * .32, .003], 5, 6, col=hx('#6b5040') * R.uniform(.8, 1.2))


def fallen_(seed, birch=False):
    """a trunk that came down some winters ago, the snow deep along it, its root plate standing"""
    def make(b):
        R = np.random.RandomState(seed); r = .19 if birch else .27; Q = [V(-3.2, 0, r * 1.9), V(-1.4, .10, r * 1.35), V(.8, -.05, r * .95), V(3.0, .12, r * .7)]; rr = [r * 1.12, r, r * .78, r * .42]; B = {} if birch else bark(hx('#6d594a'), hx('#483b33'), hx('#93806f'), 9, .12, seed, .3); s = tube(Q, rr, pick(16, 7), pick(34, 8), cap=True, **({'col': lambda t, a, p: white(np.c_[p[:, 1], p[:, 2], p[:, 0] + 3.4], np.broadcast_to(hx('#5b4c42'), p.shape), seed, 14.0)} if birch else B)); b += s; b.white(loaf(Q, rr, seed, .19 if birch else .24)); rootplate(b, seed, Q[0], r, .78 if birch else 1.0)
        for i in range(pick(12, 5)):          # what is left of its branches: broken short below, longer to the sides, bent by the snow
            u = .30 + .66 * (i + R.uniform(.1, .9)) / 12; c = spline(np.array(Q), u); w = np.interp(u, np.linspace(0, 1, 4), rr); sg = 1 if i % 2 else -1; d = unit(V(R.uniform(.25, .8), sg * R.uniform(.7, 1), R.uniform(-.15, .55))); l = R.uniform(.14, .34) if i % 3 else R.uniform(.7, 1.25); t_ = R.uniform(.022, .036) * (1.25 if l < .4 else 1)
            q = [c + d * w * .5, c + d * (w + l * .5), c + d * (w + l) + V(0, 0, -.18 * l)]; q = [V(p[0], p[1], max(.05, p[2])) for p in q]; b += tube(q, [t_ * 1.25, t_ * .85, t_ * .62 if l < .4 else .006], pick(7, 3), pick(5, 2), col=(hx('#85796b') if not birch else hx('#6f5a4c')) * R.uniform(.85, 1.1), cap=l < .4)
            if l > .4: [b.__iadd__(tube([spline(np.array(q), v), spline(np.array(q), v) + unit(d + V(*R.uniform(-.8, .8, 3))) * l * .3], [t_ * .4, .003], 4, 2, col=hx('#7a6d60'))) for v in (.55, .75, .9)] if not far() else 0
        b.white(cushion((3.0, .12, -.04), .62, .46, .34, seed, sag=0)); b.white(drift([(-2.9, .62), (-1, .66), (1.5, .45), (3.2, .35)], .72, r * 1.7, seed, lean=-.35)); b.white(drift([(-2.8, -.5), (0, -.52), (2.6, -.30)], .5, r * 1.0, seed + 1, lean=.3)); b.white(drift([(-3.75, -.8), (-3.7, 0), (-3.75, .8)], .5, .26, seed + 2, lean=.2))
    return make
piece('cold_fallen_1', fallen_(911)); piece('cold_fallen_2', fallen_(912, True))


# --- marks people have left
def cairn_(seed, h, r0, pole_=False):
    def make(b):
        R = np.random.RandomState(seed); z = 0.0; i = 0
        while z < h:
            t = z / h; rr = r0 * (1 - t) ** .75 + .16; hh = lerp(.17, .11, t) * R.uniform(.9, 1.15); n = max(1, int(PI2 * rr * .8 / .30)) if rr > .20 else 1; a0 = R.uniform(0, 6)
            for j in range(n): a = a0 + j / n * PI2; k = max(0, rr - .15) if n > 1 else 0; s = ashlar((0, 0, 0), (.21 * R.uniform(.85, 1.2) * (1 if n > 1 else 1.25), .17 * R.uniform(.85, 1.2), hh * .56), seed * 7 + i, ROCKS, pick(4, 1), .0, 3, 4.0, .18); b += turn(s, a + math.pi / 2, (math.cos(a) * k, math.sin(a) * k, z + hh * .5)); i += 1
            if n > 5 and not far(): b += lump((0, 0, z), rr - .12, seed, (1, 1, .4), 9, 6, 0, ROCKS[1])
            z += hh
        b.white(cushion((0, 0, z - .03), .25, .22, .20, seed, sag=.1))
        for j in range(pick(9, 4)): a = j / pick(9, 4) * PI2; t = R.uniform(.1, .7); k = r0 * (1 - t) ** .75 + .10; b.white(cushion((math.cos(a) * k, math.sin(a) * k, h * t), .16, .11, .08, seed + j, a + 1.57, sag=.1))
        if pole_: b += pole((.05, 0, z - .5), (.16, .05, z + 1.5), .040, .028, OLDGREY, 3, pick(9, 4), 3); T_ = [unit(V(R.uniform(-.5, .5), R.uniform(-.5, .5), 1)) for _ in range(pick(26, 9))]; b += [tube([(.15, .05, z + 1.22), V(.155, .05, z + 1.42) + d * .10, V(.16, .05, z + 1.42) + d * R.uniform(.38, .62)], [.010, .008, .003], pick(4, 3), 3, col=hx('#4d3a35')) for d in T_]; b.white(cushion((.16, .05, z + 1.74), .17, .16, .15, 5, sag=.3)); b += lathe([(.05, z + 1.20), (.062, z + 1.23), (.062, z + 1.31), (.05, z + 1.34)], pick(10, 5), MADDER, (.15, .05, 0))       # a birch besom: the mark of a winter road
        lee(b, r0 + .15, seed, .34, .8)
    return make
piece('cold_cairn_1', cairn_(921, 1.25, .52)); piece('cold_cairn_2', cairn_(922, 1.9, .70, True))


def rune_(which, k, cap):
    def make(b):
        if 'c1' not in CACHE: CACHE['c1'] = borrow('ch1nature', CK1, ['RU', 'runestone', 'slab1', 'slab2', 'SHIP', 'PLAIT'])
        N1 = CACHE['c1']
        if which not in CACHE: CACHE[which] = N1.runestone(501, N1.slab1, [([(-.335, .22), (-.345, .70), (-.335, 1.20), (-.27, 1.52), (-.08, 1.68), (.13, 1.58), (.25, 1.32), (.285, .90), (.265, .46), (.255, .22)], .070, 'k u r a : t i l : m a n a : s i n : u l f : r a i s t')], [([(-.02, .20), (.09, .34), (-.02, .50), (-.13, .66), (-.02, .82), (.09, .98), (.0, 1.13), (-.10, 1.20), (-.14, 1.11), (-.08, 1.05)], .017), ([(-.02, .20), (-.13, .34), (-.02, .50), (.09, .66), (-.02, .82), (-.13, .98), (-.10, 1.05)], .013)]) if which == 1 else N1.runestone(506, N1.slab2, [([(-.225, .20), (-.235, .60), (-.225, 1.05), (-.20, 1.34)], .075, 'i s : u k : s n a u r'), ([(.215, 1.34), (.235, 1.05), (.235, .60), (.215, .20)], .075, 't r u l : f a s t : a')], N1.SHIP + N1.PLAIT, moss=.1)
        s = turn(CACHE[which][far()], 0.0, (0, 0, -.05), k); b += s; q = s.p[s.p[:, 2] > s.p[:, 2].max() - .5 * k]; x0, x1 = q[:, 0].min(), q[:, 0].max()
        X = np.linspace(x0 * .94, x1 * .94, pick(13, 6)); tz = np.array([s.p[np.abs(s.p[:, 0] - x) < .06 * k][:, 2].max() for x in X]); ty = .0; H_ = .20 * np.sqrt(np.clip(1 - ((X - X.mean()) / (X[-1] - X[0]) * 2) ** 2, .02, 1)); P = np.array([[(x, ty + y * k, z + h * dz - .05) for y, dz in ((-.22, 0), (-.23, .5), (-.12, .95), (.06, 1), (.17, .5), (.16, 0))] for x, z, h in zip(X, tz, H_)]); b.white(paintsnow(up_net(P, V(1, 1, 1)), 3)); lee(b, .62 * k, 7 + which, .38, .2); b.white(drift([(-.55 * k, -.32), (0, -.44), (.55 * k, -.30)], .34, .20, 5))
    return make
CACHE = {}
import ch1kit as CK1
CK1.ST = __import__('stones') if 'ST' not in vars(CK1) else CK1.ST
piece('cold_runestone_1', rune_(1, 1.30, True)); piece('cold_runestone_2', rune_(2, 1.22, True))


# --- bones and antlers
def bony(P, r, seed, sides=10, seg=20): return tube(P, r, pick(sides, 5), pick(seg, 6), col=lambda t, a, p: lerp(lerp(hx(BONE_[0]), hx(BONE_[1]), ss(.4, .7, noise(p[:, 0] * 2.4 + seed, p[:, 1] * 2.4, p[:, 2] * 1.6))[:, None]), hx(BONE_[2]), (ss(.62, .80, noise(p[:, 0] * 7 + seed, p[:, 1] * 7, p[:, 2] * 3)) * .7)[:, None]))


def whale(b):
    """the great ribs of a whale the sea laid up long ago, half gone into the snow"""
    R = np.random.RandomState(931); n = 8
    for i in range(n):
        x = (i - (n - 1) / 2) * .78; k = math.sin((i + 1.1) / (n + 1.0) * math.pi) ** .6; h, w = 3.05 * k, 1.55 * k
        for sg in (-1, 1):
            if (i, sg) in ((6, 1),): Q = [V(x, sg * .22, .34), V(x + .05, sg * .8, .75), V(x + .1, sg * 1.15, .95)]; b += bony(Q, [.085, .095, .07], i)      # one broken off
            else:
                Q = [V(x, sg * .14, .30), V(x - .02, sg * w * .72, .62), V(x - .10, sg * w * 1.10, h * .42), V(x - .24, sg * w * .98, h * .76), V(x - .42, sg * w * .52, h)]; b += bony(Q, [.080, .115, .110, .085, .035], i * 2 + sg); u = np.linspace(.55, 1, 6); b.white(snowline([spline(np.array(Q), v) for v in u], np.interp(u, np.linspace(0, 1, 5), [.080, .115, .110, .085, .035]), i + sg, .10, 0, .14))
        b += lump((x, 0, .22), .24, i, (.95, .85, .75), pick(12, 6), pick(8, 4), .3, BONE_[0]); b += bony([V(x, 0, .3), V(x + .10, 0, .72 * k + .15)], [.09, .04], i, 6, 4); b.white(cushion((x, 0, .37), .20, .18, .11, i, sag=0))
    for sg in (-1, 1): b.white(drift([(-3.4, sg * .5), (0, sg * .9), (3.3, sg * .6)], .85, .40, 40 + sg, lean=.2 * sg))
piece('cold_whale_1', whale)


def jawgate(b):
    """two jawbones of a whale set up over the way to the harbour, bound together at the top"""
    for sg in (-1, 1):
        Q = [V(sg * 2.35, 0, -.4), V(sg * 2.45, 0, 1.2), V(sg * 2.05, 0, 3.0), V(sg * 1.05, 0, 4.7), V(sg * -.16, 0, 5.45)]; rr = [.24, .21, .19, .15, .07]; b += bony(Q, rr, sg + 3, 14, 34); b.white(snowline(Q, rr, sg + 5, .15, 0, .15)); b += [turn(ashlar((0, 0, 0), (.30, .25, .22), 940 + i + sg * 9, ROCKS, pick(4, 1), .1, 4, 3.4, .2), i * 1.1, (sg * 2.4 + math.cos(i * 1.26) * .42, math.sin(i * 1.26) * .40, .10)) for i in range(5)]; b.white(cushion((sg * 2.4, 0, .26), .50, .46, .16, sg + 7, sag=0))
        if not far(): b += cord([(sg * 1.55, 0, 3.98), (sg * 1.55, 0, 3.55)], .012, '#8a7452'); b.put(lantern((0, 0, 0), 1.35, sg + 2, .1), 0, (sg * 1.55, 0, 3.15))
    b += [tube([(-.34 + i * .13, -.17, 5.12 + i * .02), (-.30 + i * .13, -.05, 5.42), (-.24 + i * .13, .17, 5.16)], [.022] * 3, pick(6, 3), pick(6, 2), col=hx('#8a7452')) for i in range(5)]
piece('cold_whale_gate', jawgate)


def antler(k=1.0, seed=0):
    """a reindeer's antler: the long beam back and up and forward again, the palm at its end, the shovel over the brow. Its root at 0, the beast looking toward -y"""
    P = [V(0, 0, 0), V(.10, .22, .16), V(.20, .40, .46), V(.17, .30, .82), V(.09, .08, 1.02)]; L = [bony([p * k for p in P], [.024 * k, .021 * k, .020 * k, .017 * k, .006], seed, 7, 14)]
    for u, d, l in ((.06, (.02, -1, .55), .30), (.22, (.05, -1, .70), .36), (.50, (.2, 1, .5), .14), (.74, (0, -.2, 1), .26), (.84, (.2, .5, 1), .24), (.92, (-.1, -.7, .7), .22)):
        o = spline(np.array(P), u) * k; d = unit(V(*d)); L.append(bony([o, o + d * l * .5 * k + V(0, 0, .02), o + d * l * k + V(0, 0, .06) * k], [.016 * k, .014 * k, .004], seed + int(u * 9), 6, 6))
    return join(L)


def antlers(n, seed):
    def make(b):
        R = np.random.RandomState(seed)
        for i in range(n): s = antler(R.uniform(.85, 1.1), i); s = mirrored(s) if i % 2 else s; a = R.uniform(0, PI2) if n > 1 else .4; s = tilt(s, np.array([[0, 0, 1], [0, 1, 0], [-1, 0, 0]], float) if i % 2 else np.array([[0, 0, -1], [0, 1, 0], [1, 0, 0]], float)); s = turn(s, a, (R.uniform(-.25, .25) * (n > 1), R.uniform(-.25, .25) * (n > 1), .10 + .045 * i)); s.p[:, 2] = np.maximum(s.p[:, 2], .0); b += s
        b.white(cushion((0, .1, -.05), .55, .40, .12, seed, sag=0))
    return make
piece('cold_antlers_1', antlers(1, 951)); piece('cold_antlers_2', antlers(7, 952))


def skullpost(b):
    """a reindeer's skull with its antlers on a carved post, turned to the way in: here one is among friends of the herd"""
    b += carvedpost((0, 0, -.2), 2.1, .10, 5, band=(.9, 1.4)); s = join([lump((0, -.10, 0), .11, 3, (.72, 1.1, .70), pick(12, 6), pick(8, 4), .2, BONE_[0]), bony([V(0, -.08, -.02), V(0, -.26, -.10), V(0, -.42, -.17)], [.085, .060, .040], 5, 9, 8)] + [lump((sg * .068, -.15, .005), .026, 1, (1, 1, 1), 7, 5, 0, '#3a312a') for sg in (-1, 1)] + [turn(antler(1.0, 3) if sg > 0 else mirrored(antler(1.0, 3)), 0, (sg * .05, -.02, .06)) for sg in (-1, 1)]); b += turn(s, 0, (0, -.14, 1.98), 1.5); b.white(cushion((0, .02, 1.95), .14, .13, .10, 4)); lee(b, .22, 3, .22)
    b += [tube([(0, -.12, 1.62 - i * .03), (sg * .16, -.12, 1.50 - i * .06), (sg * .10, -.13, 1.28 - i * .05)], [.010, .010, .008], pick(5, 3), 5, col=hx(MADDER)) for i in range(2) for sg in (-1, 1)]
piece('cold_skull_post', skullpost)
def hornpost(b): skullpost(b); b.snow.clear()          # as he sets it up in his own yard (Decor, skullP): without the north's snow
piece('cold_horn_post', hornpost)


# --- the ship the ice has taken
def wrecked(b):
    """a karve the ice closed round one autumn: she lies on her side, held to the rail, planks sprung and ribs bare, her mast down over it, the sail frozen stiff"""
    R = np.random.RandomState(961); Ln, Be, De = 13.0, 1.75, 1.55; M = lambda t: 1 - abs(t) ** 2.5; sheer = lambda t: De + 1.15 * abs(t) ** 2.6; keel = lambda t: .05 + 1.05 * abs(t) ** 4.5
    def hull(t, u):          # t -1 .. 1 from stern to stem, u 0 keel .. 1 rail
        a = u * 1.62; w = Be * max(M(t), .02) ** .75 * (math.sin(min(a, 1.45)) + .10 * max(0, u - .85)) ; z = keel(t) + (sheer(t) - keel(t)) * (1 - math.cos(min(a, 1.57))) ** .82; return V(t * Ln / 2 * (1 + .062 * abs(t) ** 8 * min(1, u * 1.1)), w, z)
    c_, s_ = math.cos(.42), math.sin(.42); pc, ps = math.cos(.10), math.sin(.10); lay = np.array([[pc, 0, -ps], [0, 1, 0], [ps, 0, pc]]) @ np.array([[1, 0, 0], [0, c_, -s_], [0, s_, c_]]); put = lambda s: tilt(s, lay, (0, .10, -.72)); at = lambda p: lay @ np.asarray(p, float) + V(0, .10, -.72)
    TARS = ('#4a382c', '#5d4737', '#6d5542', '#54433a'); NS = 9
    for sg in (-1, 1):
        for i in range(NS):
            u0, u1 = i / NS, (i + 1.12) / NS; cuts = [(-.985, .985)]
            if sg < 0 and i in (5, 6, 7): cuts = [(-.985, [.10, .22, .02][i - 5]), ([.52, .60, .66][i - 5], .985)]           # stove in by the ice
            if sg > 0 and i == 8: cuts = [(-.985, -.30), (.05, .985)]
            for a, c in cuts:
                T = np.linspace(a, c, max(3, pick(int((c - a) * 17), int((c - a) * 5)))); col = vary(TARS[(i + (sg > 0)) % 4], R, .10); spring = lambda t: .16 * ss(.16, 0, min(abs(t - a) if a > -.9 else 9, abs(t - c) if c < .9 else 9)); rows = []
                for t in T:
                    p0, p1 = hull(t, u0), hull(t, min(u1, 1.03)); e = unit(np.cross(p1 - p0, V(1, 0, 0))); e = e if e[1] > 0 else -e; o = .030 * (i % 1 + 1); k = spring(t); rows.append([p0 + e * (.012 + k), p0 + e * (.036 + k), p1 + e * (.036 + k), p1 + e * (.010 + k)])
                P = np.array(rows) * V(1, sg, 1); g = .84 + .28 * noise(P[..., 0] * 1.3 + i, P[..., 2] * 9 + i); C = np.clip(col * g[..., None] * np.array([.62, 1, 1.06, .8])[None, :, None], 0, 1); b += put(net(P, C, loop=True, flip=sg > 0))
    for i in range(pick(17, 9)):          # ribs
        t = lerp(-.80, .80, i / (pick(17, 9) - 1)); T = np.linspace(-1, 1, pick(17, 7)); Q = np.array([hull(t, abs(q) * .97) * V(1, np.sign(q) if q else 1, 1) * V(1, .975, 1) + V(0, 0, .035) for q in T]); b += put(tube(Q, [.055, .062, .055], pick(6, 4), pick(16, 6), col=hx('#7a6350') * R.uniform(.85, 1.1), cap=True))
        if i % 3 == 1: w = hull(t, .72)[1]; z = hull(t, .72)[2]; b += put(beam((t * Ln / 2, -w, z), (t * Ln / 2, w, z), .22, .06, OLDGREY, V(0, 0, 1), i))
    T = np.linspace(-1.0, 1.0, pick(41, 13)); b += put(tube([V(t * Ln / 2 * (1 + .02 * abs(t)), 0, keel(t) - .06) for t in T], [.085], pick(8, 5), pick(40, 12), col=hx('#5a4637')))
    for e, h_ in ((1, 1.7), (-1, 1.25)):           # stem and stern, the stem's curl still on her
        x = e * Ln / 2; Q = [V(x * .985, 0, keel(1) - .1), V(x * 1.035, 0, sheer(1) * .82), V(x * 1.05, 0, sheer(1) + h_ * .5), V(x * 1.0, 0, sheer(1) + h_)]; b += put(tube(Q, [.11, .10, .085, .05], pick(9, 5), pick(16, 5), col=hx('#6b5340')))
        if e > 0: b += put(tube(curl((x - .30, 0, sheer(1) + h_ - .02), .30, .05, 0, PI2 * 1.2, (1, 0, 0), (0, 0, 1)), [.055, .035], pick(8, 4), pick(22, 9), col=hx('#6b5340'), cap=True))
    for sg in (-1, 1):
        for a, c in (((-.95, .95),) if sg > 0 else ((-.95, .0), (.62, .95))): TT = np.linspace(a, c, pick(26, 9)); q = [at(hull(t, 1.0) * V(1, sg, 1) + V(0, 0, .03)) for t in TT]; b += tube(q, [.055], pick(6, 4), pick(26, 8), col=hx('#7a6350')); b.white(snowline(q, [.06, .06], 3 + sg, .15, 0, .2))
    # the mast is down, over the low side; the yard with what is left of the sail
    m0, m1 = at((.2, .1, .5)), V(1.3, -6.4, .36); b += tube([m0, lerp(m0, m1, .45) + V(0, 0, .35), m1], [.13, .12, .075], pick(12, 6), pick(20, 6), col=lambda t, a, p: lerp(hx('#7b6650'), hx('#a08a70'), noise(p[:, 0] * 9, p[:, 1] * 1.2, p[:, 2] * 9)[:, None]), cap=True); b.white(snowline([m0, lerp(m0, m1, .45) + V(0, 0, .35), m1], [.13, .12, .075], 4, .15, 0, .2))
    U = np.linspace(0, 1, pick(26, 9)); Y = np.linspace(0, 1, pick(18, 6)); P = np.array([[(-2.1 + 4.6 * u + .3 * math.sin(v * 5), -5.7 + 3.3 * v + .25 * math.sin(u * 7), max(.03, .62 * (1 - v) ** 1.6 * (.55 + .5 * math.sin(u * 9 + 1) * .5) + .10 * noise(u * 9, v * 9) + .05)) for v in Y] for u in U]); C = np.array([[lerp(hx('#c9bfa8'), hx('#93473a'), 1.0 if int(u * 9) % 2 else 0.0) * (.78 + .3 * noise(u * 14, v * 9)) for v in Y] for u in U]); s = up_net(P, C); k = noise(s.p[:, 0] * 1.5, s.p[:, 1] * 1.5) + .7 * ss(-3.0, -2.5, s.p[:, 1]) < .98; s.f = s.f[k[s.f].all(1)]; t_ = Skin(s.p - V(0, 0, .02), s.f[:, ::-1]); t_.c, t_.w = s.c * .7, s.w; t_.normals(); b += [s, t_]
    b += pole((-2.5, -5.75, .52), (2.7, -5.62, .66), .070, .055, OLDGREY, 4, pick(9, 5), 8); b.white(snowline([V(-2.5, -5.75, .52), V(.1, -5.7, .60), V(2.7, -5.62, .66)], [.07, .06], 6, .13, 0, .2)); b.white(cushion((.6, -4.2, .12), 1.5, .9, .20, 8, .3, sag=0)); b.white(cushion((-1.3, -3.6, .06), .9, .7, .16, 9, 0, sag=0))
    # snow in her, ice pressed up round her
    for x, r_, h_ in ((-3.3, 1.5, .55), (-.9, 1.7, .62), (2.2, 1.6, .60)): p = at((x, .55, .62)); b.white(cushion(p, r_, 1.05, h_, int(x * 3) + 20, .1, sag=0))
    for i in range(pick(30, 13)):
        a = i / pick(30, 13) * PI2; x, y = math.cos(a) * 6.9, math.sin(a) * 2.25 + .1; sz = (R.uniform(.45, .95), R.uniform(.3, .6), R.uniform(.10, .18)); e = R.uniform(.2, .75); s = iced(ashlar((0, 0, 0), sz, 970 + i, ['#ffffff'], pick(3, 1), .0, 3, 9.0, .1), i, .1); b += turn(tilt(s, np.array([[1, 0, 0], [0, math.cos(e), -math.sin(e)], [0, math.sin(e), math.cos(e)]])), a - math.pi / 2 + R.uniform(-.4, .4), (x, y, R.uniform(0, .28)))
    b.white(drift([(-6.6, 1.5), (-3, 2.5), (1, 2.6), (5, 1.9), (7.2, .6)], 1.15, .95, 12, lean=-.3)); b.white(drift([(-6.8, -1.2), (-4, -2.1), (-2.2, -2.3)], .8, .5, 13, lean=.2)); b.white(icicles([at(hull(t, .98) * V(1, 1, 1)) for t in np.linspace(-.7, .7, 12)], 14, .5, .16, .7))
piece('cold_wreck', wrecked)

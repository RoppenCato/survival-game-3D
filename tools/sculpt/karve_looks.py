"""blender -b --factory-startup -P tools/sculpt/karve_looks.py -- <work>/looks [names] : what the small karve can be dressed in (2026-12-28), on top of karve.py's
hull and sail. Everything the player gives a colour is made white here and tinted in the game (src/ship.gd), a mesh for each of its two colours.
Stem heads: stemCurl, stemSnake, stemBear (the dragon is cut from the hull by tools/art/karve_parts.gd), the hull's origin.
Shields along the rail: railShields (wood, rim, boss), railPaintA, railPaintB, the hull's origin.
The sail: sailRopes and, for each pattern, sail<Pattern>A and B; furled: furlRopes, furlA, furlB; the mast's foot their origin."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from village_kit import *
from village_kit import _head
exec(_head('karve.py', 'LN, NS', '# ====').replace('def want', 'def _want'))
exec(_head('karve.py', 'YZ, YW', "if want('karveMast')")); exec(_head('karve.py', 'def sailp', "if want('karveSail')"))
top = V(0, -abs(hull(TA, 1.0)[1]) - .045, float(hull(TA, 1.0)[2])); GOLD = '#c9a063'; WHITE = V(1, 1, 1)
def carved(f, tris, keep=None, seed=3): s = f.mesh(tris, keep=keep); woodskin(s, '#8d6846', '#4c3524', f, .05, seed); return s

# ================================================================ stem heads
if want('stemCurl'):          # the stern's curl, turned round for the bow and leaning out, clear of the stay
    f = Field(top + V(-.14, -.56, -.12), top + V(.14, .50, 1.12), .0165); C = top + V(0, -.05, .72)
    sp = [C + V(0, -math.cos(a) * .265 * math.exp(-.20 * a), math.sin(a) * .265 * math.exp(-.20 * a)) for a in np.linspace(-.35, 8.6, 30)]
    f.chain([top + V(0, .02, -.05), top + V(0, -.11, .20), top + V(0, -.235, .42)] + sp, [.082, .088, .086] + list(np.linspace(.082, .034, 30)), .02, flat=.75, up=(1, 0, 0))
    s = carved(f, 4200, seed=4); sf = Surf(s); L = [s]
    for k in (-1, 1): L += [mark(sf, np.array([V(k * .4, *p[1:]) for p in sp[1:26]]), .013, GOLD, (-k, 0, 0), .0022, .03)]
    add('stemCurl', L, .03, ground=None)
if want('stemSnake'):         # a snake that has risen: a slender neck in a bow, a long flat head, the tongue out
    f = Field(top + V(-.20, -.72, -.12), top + V(.20, .30, 1.22), .0145)
    N = [top + V(0, *q) for q in ((.02, -.05), (-.09, .16), (-.115, .34), (-.04, .53), (.055, .70), (.035, .87), (-.07, .965), (-.18, .985))]; NR = [.076, .090, .088, .080, .074, .068, .064, .068]
    f.chain(N, NR, .035, flat=.82, up=(1, 0, 0)); H = top + V(0, -.25, .985); q = lambda x, y, z: H + V(x, -y, z)
    f.ell(q(0, .02, .010), (.098, .150, .062), .035); f.ell(q(0, .165, -.002), (.062, .125, .036), .03); f.ell(q(0, .12, -.052), (.066, .165, .024), .012)      # skull, snout, lower jaw
    f.ell(q(0, .235, -.036), (.075, .115, .0085), .003, cut=True); [f.ell(q(k * .100, .12, -.034), (.040, .11, .0065), .003, cut=True) for k in (-1, 1)]          # the mouth
    for k in (-1, 1):
        f.chain([q(k * .030, .150, .034), q(k * .068, .090, .056), q(k * .080, .0, .058), q(k * .060, -.08, .050)], [.010, .018, .018, .008], .010)                    # the ridge over the eye
        f.ell(q(k * .083, .072, .026), (.022, .026, .020), .004, cut=True); f.ell(q(k * .018, .280, .006), (.007, .010, .006), .002, cut=True)
    s = carved(f, 7600, keep=lambda p: ss(H[1] + .18, H[1] + .04, p[:, 1]) * .8); sf = Surf(s); L = [s]
    for k in (-1, 1):
        L += [ball(q(k * .076, .074, .026), .0185, 3, hx('#b8862f'), 12, 8, 0, 0), lock([q(k * .0935, .074, .026) + Z_ * z for z in (-.013, 0, .013)], [.001, .0055, .001], [.003] * 2, (k, 0, 0), 4, 0, 4).paint(hx('#120d0a'))]
        for i in range(9):    # its scales, a row of cut lozenges down each side
            t = .10 + i * .098; p = np.array([spline(N, t + d) for d in (-.040, 0, .040)]); d = unit(p[2] - p[0]); n = unit(np.cross(d, X_)); w = .043
            for a, b in ((p[0], p[1] + n * w), (p[1] + n * w, p[2]), (p[2], p[1] - n * w), (p[1] - n * w, p[0])): L += cutline(sf, [V(k * .4, *a[1:]), V(k * .4, *b[1:])], .009, (-k, 0, 0), '#332317', None)
        L += [mark(sf, [q(k * .4, .02, -.036), q(k * .4, .12, -.036), q(k * .4, .22, -.034)], .010, '#5a2219', (-k, 0, 0), .0018, .02)]
    L += [lock([q(0, .20, -.034), q(0, .30, -.030), q(0, .355, -.022)], [.011, .009, .007], [.004] * 3, Z_, 6, 0, 5).paint(hx('#8e2f23'))]
    L += [lock([q(0, .350, -.022), q(k * .016, .385, -.014), q(k * .040, .420, -.002)], [.007, .005, .001], [.003] * 3, Z_, 5, 0, 5).paint(hx('#8e2f23')) for k in (-1, 1)]
    add('stemSnake', L, .03, ground=None)
if want('stemBear'):          # a bear: a heavy neck with its mane in knife cuts, round ears, a short broad muzzle, the jaws a little open
    f = Field(top + V(-.30, -.74, -.12), top + V(.30, .36, 1.06), .0155); H = top + V(0, -.19, .70); q = lambda x, y, z: H + V(x, -y, z)
    f.chain([top + V(0, .02, -.05), top + V(0, -.06, .18), top + V(0, -.06, .40), top + V(0, -.06, .60)], [.068, .108, .136, .140], .06, flat=.82, up=(1, 0, 0)); f.ell(top + V(0, .055, .50), (.095, .115, .20), .07)
    f.ell(q(0, .0, .035), (.148, .165, .135), .06); f.chain([q(0, .12, .010), q(0, .23, .004), q(0, .305, .002)], [.098, .080, .066], .045, flat=.88, up=(0, 0, 1)); f.chain([q(0, .06, -.080), q(0, .20, -.092), q(0, .272, -.088)], [.070, .048, .036], .02)      # skull, muzzle, jaw
    f.ell(q(0, .27, -.056), (.090, .125, .014), .004, cut=True); f.ell(q(0, .358, .036), (.036, .024, .026), .010)
    for k in (-1, 1):
        f.ell(q(k * .115, -.045, .150), (.052, .030, .056), .018); f.ell(q(k * .118, -.016, .156), (.030, .020, .034), .006, cut=True)
        f.chain([q(k * .030, .150, .092), q(k * .078, .115, .112), q(k * .118, .050, .108)], [.016, .026, .016], .014); f.ell(q(k * .080, .148, .068), (.024, .026, .020), .005, cut=True); f.ell(q(k * .118, .02, -.020), (.050, .090, .070), .04)
    s = carved(f, 8200, keep=lambda p: ss(H[1] + .10, H[1] - .10, p[:, 1]) * .8); sf = Surf(s); L = [s]
    m = (np.abs(s.p[:, 2] - (H[2] - .056)) < .030) & (s.p[:, 1] < H[1] - .16) & (np.abs(s.p[:, 0]) < .058); s.c[m] = lerp(s.c[m], hx('#6a261c'), .75); m = s.p[:, 1] < H[1] - .345; s.c[m] = hx('#2b1d16')
    for k in (-1, 1):
        L += [ball(q(k * .072, .146, .068), .0190, 3, hx('#a87a2f'), 12, 8, 0, 0), lock([q(k * .080, .1625, .068) + Z_ * z for z in (-.011, 0, .011)], [.001, .0055, .001], [.003] * 2, (k * .6, -.8, 0), 4, 0, 4).paint(hx('#120d0a'))]
        for y, big in ((.300, 1.9), (.262, 1), (.228, 1)):
            for sg, z in ((-1, -.044), (1, -.070)): t = lock([q(k * .040, y, z - sg * .010), q(k * .041, y, z + sg * .010 * big), q(k * .040, y - .003, z + sg * .022 * big)], [.0085, .006, .001], [.0085, .006, .001], (1, .2, 0), 3, 0, 5); t.c = np.tile(hx('#ded2b2'), (len(t.p), 1)); L.append(t)
        for i in range(6):    # the mane
            for j in range(3): z = top[2] + .10 + i * .083 + (j % 2) * .04; y = top[1] + .045 - j * .070 - .02 * (i / 5); L += cutline(sf, [(k * .4, y, z + .060), (k * .4, y + .012, z + .020), (k * .4, y - .004, z - .018)], .011, (-k, 0, 0), '#332317', None)
    add('stemBear', L, .03, ground=None)

# ================================================================ the shields along the rail
RS, AT = .36, np.linspace(-2.36, 2.02, 8)
def shield(c, out, up, n, L, paint):
    """a round shield hung at c, its face to `out`"""
    Z = unit(out); X = unit(np.cross(up, Z)); Y = np.cross(Z, X); M = np.stack([X, Y, Z], 1); R = np.random.RandomState(n * 7 + 3); put = lambda s: (setattr(s, 'n', (s.n if s.n is not None else s.normals()) @ M.T), setattr(s, 'p', s.p @ M.T + c), s)[-1]
    xs = np.linspace(-RS, RS, 8)
    for i in range(7):
        a, b = xs[i] + .0015, xs[i + 1] - .0015; U, W = np.meshgrid([a, a + .005, b - .005, b], np.linspace(-1, 1, 9)); h = np.sqrt(np.maximum(RS ** 2 - U ** 2, 1e-6)); Q = np.stack([U, W * h, .036 - .003 * np.array([1, 0, 0, 1])[None] + R.uniform(-.001, .001) + 0 * W], 2); k = (np.arange(8)[:, None] * 4 + np.arange(3)[None]).ravel()
        s = Skin(Q.reshape(-1, 3), np.concatenate([np.stack([k, k + 1, k + 5], 1), np.stack([k, k + 5, k + 4], 1)])); s.n = np.tile(Z_, (len(s.p), 1)).astype(float); g = noise(U * 60 + i * 3 + n, W * 3, n); wear = ss(.60, .85, noise(U * 34 + i * 4, W * 3 + n, 5) + .30 * ss(.80, 1, np.hypot(U, W * h) / RS)); s.c = np.repeat((R.uniform(.88, .98) * (.80 + .26 * g) * (1 - .30 * wear) * np.array([.70, 1, 1, .70])[None]).reshape(-1, 1), 3, 1); paint.append(put(s))
        U, W = np.meshgrid([xs[i], xs[i] + .003, xs[i + 1] - .003, xs[i + 1]], np.linspace(-1, 1, 6)); h = np.sqrt(np.maximum(RS ** 2 - U ** 2, 0)); Q = np.stack([U, W * h, .020 + 0 * W], 2); k = (np.arange(5)[:, None] * 4 + np.arange(3)[None]).ravel()
        s = Skin(Q.reshape(-1, 3), np.concatenate([np.stack([k, k + 5, k + 1], 1), np.stack([k, k + 4, k + 5], 1)])); s.n = np.tile(-Z_, (len(s.p), 1)).astype(float); s.c = np.clip(hx(['#a9794c', '#97683f', '#b5865a'][i % 3]) * ((.72 + .4 * noise(U * 50, W * 4, i)) * np.array([.4, 1, 1, .4])[None]).reshape(-1, 1), 0, 1); L.append(put(s))
    r = lock([V(math.cos(a) * RS, math.sin(a) * RS, .028) for a in np.linspace(0, 6.2832, 33)], [.0145] * 2, [.013] * 2, lambda p: V(p[0], p[1], 0), 30, 0, 5); r.c = np.clip(hx('#b59672') * (.72 + .5 * noise(r.p[:, 0] * 40, r.p[:, 1] * 40))[:, None], 0, 1); r.normals(); L.append(put(r))
    bo = lathe([(.092, .036), (.091, .042), (.069, .045), (.062, .062), (.046, .092), (.020, .106), (.001, .109)], 14, '#7c8084'); bo.normals(); bo.c = np.clip(hx('#6a6f74') * (.75 + .5 * ss(.05, .11, bo.p[:, 2]))[:, None], 0, 1); L.append(put(bo)); g = board((0, -RS * .93, .012), (0, RS * .93, .012), .034, .018, c=['#7a5a3b'], seg=2); g.normals(); L.append(put(g))
if want('railShields'):
    L, A, B = [], [], []
    for s in (-1, 1):
        for i, y in enumerate(AT):
            t = -y / LN; p, d, u = (hull(t, 1.0, .0), hull(t + .01, 1.0, .0) - hull(t - .01, 1.0, .0), hull(t, 1.0, .0) - hull(t, .72, .0)); p[0], d[0], u[0] = p[0] * s, d[0] * s, u[0] * s; d, u = unit(d), unit(u + V(0, 0, .25)); o = np.cross(d, u); o = unit(o * (1 if o[0] * s > 0 else -1)); fwd = d * (1 if d[1] < 0 else -1)
            shield(p + o * .062 + V(0, 0, -.045), unit(o + fwd * .10), u, i + (9 if s > 0 else 0), L, (A, B)[i % 2])
            L += [cord([p + o * .03 + V(0, 0, .05) + fwd * k, p + V(-.03 * s, 0, .055) + fwd * k, p + V(-.045 * s, 0, -.03) + fwd * k], .007, '#b29a6e') for k in (-.03, .03)]
    j = join(L + A + B); ao(j, .035, .5, None); n = np.cumsum([0, len(join(L).p), len(join(A).p), len(join(B).p)])
    for k, name in enumerate(('railShields', 'railPaintA', 'railPaintB')): m = np.zeros(len(j.p), bool); m[n[k]:n[k + 1]] = True; add(name, sub(j, m), .035, shadow=False)

# ================================================================ the sail, a pattern at a time
def subf(s, k): u, i = np.unique(s.f[k], return_inverse=True); r = Skin(s.p[u], i.reshape(-1, 3)); r.c, r.w, r.n = s.c[u], s.w[u], s.n[u]; return r
def cloth(nu, nv, su, sv, first, lean=None):
    """the sail as nu by nv fields, each su by sv bits; first(x, y) (in fields) whether a bit is of the first colour; lean(i, j): a field whose bits are halved the other way. Gives its two halves"""
    m, k = nu * su, nv * sv; u, v = np.meshgrid(np.linspace(-1, 1, m + 1), np.linspace(0, 1, k + 1), indexing='ij'); P = sailp(u, v); du = sailp(u + .002, v) - sailp(u - .002, v); dv = sailp(u, v + .002) - sailp(u, np.maximum(v - .002, 0)); N = np.cross(du, dv); N /= np.linalg.norm(N, axis=-1, keepdims=True); N = np.where(N[..., 1:2] > 0, -N, N)
    g = noise(P[..., 0] * 3, P[..., 2] * 3) * .6 + .4 * noise(P[..., 0] * 22, P[..., 2] * 5); seam = np.abs(((u + 1) * 4.5 + .5) % 1 - .5) * 2 / 9; C = (.80 + .20 * g) * (1 - .22 * ss(.030, .0, seam)) * (1 - .16 * ss(.88, 1, v)); I, J = np.meshgrid(np.arange(m), np.arange(k), indexing='ij'); a = I * (k + 1) + J; b = a + k + 1
    other = np.zeros_like(I, bool) if lean is None else lean(I // su, J // sv); T0 = np.where(other[..., None], np.stack([a, b, a + 1], -1), np.stack([a, b, b + 1], -1)); T1 = np.where(other[..., None], np.stack([b, b + 1, a + 1], -1), np.stack([a, b + 1, a + 1], -1)); F_ = np.concatenate([T0.reshape(-1, 3), T1.reshape(-1, 3)]); X, Y = ((u + 1) / 2 * nu).ravel(), (v * nv).ravel(); one = first(X[F_].mean(1), Y[F_].mean(1)); out = []
    for which in (one, ~one):
        L = []
        for sg in (1, -1):
            s = Skin((P + N * .004 * sg).reshape(-1, 3), F_.copy()); s.normals(); s.f = s.f[:, ::-1] if ((s.n * (N * sg).reshape(-1, 3)).sum(1)).mean() < 0 else s.f; s.n = (N * sg).reshape(-1, 3); s.c = np.repeat(np.clip(C.reshape(-1, 1) * (1 if sg > 0 else .90), 0, 1), 3, 1); s.w = sway(v).ravel(); L.append(subf(s, which))
        out.append(join(L))
    return out
def ropes():
    """karveSail's own: its edges, two rows of reef points, the lashings to the yard, the sheets"""
    src = open(os.path.join(HERE, 'karve.py'), encoding='utf8').read().replace('\r\n', '\n'); a, b = src.index('    def edge(us'), src.index("    add('karveSail',"); L = []; ns = dict(globals(), L=L); exec('\n'.join(l[4:] for l in src[a:b].split('\n')), ns); return ns['L']
def sun(r, arm): return ((r > 2.15) & (r < 2.80)) | ((arm < .30) & (r < 2.5))
PATTERN = {'Stripes': (9, 8, 4, 3, lambda x, y: np.floor(x) % 2 == 0, None), 'Checks': (9, 8, 4, 3, lambda x, y: (np.floor(x) + np.floor(y)) % 2 == 0, None), 'Border': (9, 8, 4, 3, lambda x, y: (x > 1) & (x < 8) & (y > 1) & (y < 7), None), 'Lozenge': (10, 8, 4, 4, lambda x, y: (np.floor((x + y) / 2) + np.floor((x - y) / 2)) % 2 == 0, lambda i, j: (i + j) % 2 == 1),
    'Sun': (9, 8, 8, 6, lambda x, y: ~sun(np.hypot(x - 4.5, y - 3.8), np.minimum(np.abs(x - 4.5), np.abs(y - 3.8))), None)}          # the wheel of the sun, what three waters give (src/feats.gd)
if want('sailRopes'):
    R_ = join(ropes())
    for k, q in enumerate(PATTERN.items()):
        A, B = cloth(*q[1]); j = join([A, B, R_]); ao(j, .06, .5, None); n = np.cumsum([0, len(A.p), len(B.p), len(R_.p)])
        for i, name in enumerate(['sail%sA' % q[0], 'sail%sB' % q[0]] + (['sailRopes'] if k == 0 else [])): m = np.zeros(len(j.p), bool); m[n[i]:n[i + 1]] = True; add(name, sub(j, m), .06, shadow=False, sway=True)
if want('furlRopes'):
    src = open(os.path.join(HERE, 'karve.py'), encoding='utf8').read().replace('\r\n', '\n'); a, b = src.index("if want('karveSailFurled'):"), src.index("    add('karveSailFurled',"); body = '\n'.join(l[4:] for l in src[a:b].split('\n')[1:]).replace('np.where(st[..., None] == 0, hx(RED), hx(BONE))', 'np.ones(3)'); ns = dict(globals()); exec(body, ns); L = ns['L']; roll, rest = L[0], join(L[1:])
    j = join([roll, rest]); ao(j, .045, .62, None); m = np.arange(len(j.p)) < len(roll.p); roll, rest = sub(j, m), sub(j, ~m); st = np.floor((np.clip(roll.p[roll.f].mean(1)[:, 0] / 2.42, -.999, .999) + 1) * 4.5) % 2 == 0
    add('furlRopes', rest, .045, shadow=False); add('furlA', subf(roll, st), .045, shadow=False); add('furlB', subf(roll, ~st), .045, shadow=False)
O.save()

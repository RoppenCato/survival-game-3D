"""blender -b --factory-startup -P tools/sculpt/city_dress.py -- <work>/city_dress [names] : what a town's walls and lanes are given, piece by piece, so that two houses of one shape are never quite alike (Floyd, 2026-12-31).
tools/world/dressing.py hangs them. What belongs to a wall has the wall's plane at y = 0 and looks to -y: flower boxes (their sill at z 0), what climbs (from the ground, a wall 1.5 by 2.7), small roofs with wood or a bench under them, a lantern on its arm, a shelf of herbs, tubs."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from city_volumes import *
from lines import slivers
F0 = PL_(0.)
def rowed(name, kind, f): r = Row(name); r['kind'] = kind; f(r); keep(r)
# --- on a sill
for i, B in enumerate((('#c8574a', '#d9785f', '#ead9c0'), ('#e0a24c', '#ead9c0', '#d9b04f'), ('#8a78ad', '#ead9c0', '#c98ba0'))): both('city_flowerBox_%d' % (i + 1), lambda: [flowerbox(F0, 0, 0, .86, 5101 + i, B)], .04, None)
# --- what climbs
for n, k, bl, m in (('rose', 'rose', '#c9606a', 620), ('vine', 'vine', None, 460), ('hop', 'hop', '#c4c98a', 560)): both('city_climb_%s' % n, lambda: [climber(F0, 0, 0, 2.7, 1.5, 5111 + ord(n[0]), k, bl, m)], .04, None)
# --- small roofs along a wall, with what is kept dry under them
def cut(x0, x1, z0, z1, y0, y1, seed):
    """split wood, its ends to the lane"""
    if far_(): return [block(lambda a, b, h: np.stack(np.broadcast_arrays(np.asarray(a, float), y0 - np.asarray(h, float), np.asarray(b, float)), -1), x0, x1, z0, z1, -.02, .02, seed, 'ft', pal=['#8f7353'], big=2, warp=0, nick=0)]
    R = rs(seed); A, B, w, t = [], [], [], []; z = z0
    while z < z1:
        x = x0 + R.uniform(0, .04); h = R.uniform(.09, .13)
        while x < x1: d = R.uniform(.09, .16); A.append((x + d / 2, y0 + R.uniform(-.03, .05), z + h / 2)); B.append((x + d / 2, y1, z + h / 2)); w.append(d * .94); t.append(h * .94); x += d
        z += h
    return [bars(A, B, np.array(w), np.array(t), Z_, ['#7a5c42', '#6c5139', '#89694b', '#5f4733'], seed + 1, 1, ch=.02, wob=.01, grain=0, end='#c39f72')]
def pent(w, out, z, drop, seed, what):
    c = TIMB['brown']; h = w / 2; L = [q for q in pentroof(-h, h, z, out, drop, seed, ROOFS['shake']['brown'], c, hold='') if q is not None] + cheeks(w - .1, out - .06, z - drop - .02, drop + .04, seed, 'brown')
    X = [(s * (h - .10), -out + .20) for s in (1, -1)]; L.append(bars([(x, y, -.25) for x, y in X], [(x, y, z - drop - .02) for x, y in X], .13, .13, (0, -1, 0), c, seed + 9, 4, grain=2)); L.append(bars([(x, y, z - drop - .10) for x, y in X], [(x, .0, z - drop - .10) for x, y in X], .10, .12, Z_, c, seed + 10, 2, grain=1))
    if what == 'wood': L += cut(-h + .20, h - .20, .10, z - drop - .42, -out + .26, -.05, seed + 20) + [bars([(-h + .1, y, .05) for y in (-out + .36, -.18)], [(h - .1, y, .05) for y in (-out + .36, -.18)], .10, .10, Z_, c, seed + 21, 3, grain=1)]
    else:
        L += [bar((-h + .28, -.34, .46), (h - .28, -.34, .46), .38, .06, Z_, OAKG, seed + 22, 5, grain=2), bars([(s * (h - .5), -.34, -.1) for s in (1, -1)], [(s * (h - .5), -.34, .44) for s in (1, -1)], .30, .08, (0, 1, 0), OAKG, seed + 23, 2, grain=1)]
    return L
both('city_pent_1', lambda: pent(2.6, 1.05, 2.45, .62, 5131, 'wood'), .06, None); both('city_pent_2', lambda: pent(2.4, 1.10, 2.65, .60, 5141, 'bench'), .06, None)
rowed('city_pent_1', 'pent', lambda r: r.wall(-1.05, -.52, 1.05, -.52, .40, -.2, 1.5)); rowed('city_pent_2', 'pent', lambda r: (r.wall(-.85, -.34, .85, -.34, .18, -.2, .48), r.wall(-1.10, -.90, -1.09, -.90, .08, -.2, 2.), r.wall(1.09, -.90, 1.10, -.90, .08, -.2, 2.), r.put('seats', -.4, -.40, .49, 0), r.put('seats', .5, -.40, .49, 0)))
# --- a lantern on an arm of iron: horn panes, a roof of its own
def lantern_():
    ir = '#3d3937'; c = V(0, -.60, 0); q = [lathe([(.10, 0), (.115, .02), (.09, .035)], 6, hx(ir)), lathe([(.082, .03), (.092, .14), (.082, .25)], 6, hx('#ecca7c')), lathe([(.135, .25), (.07, .33), (.022, .37), (.001, .39)], 6, hx(ir))]; t = np.arange(6) / 6 * 6.2832
    L = shift(q, c + V(0, 0, -.20)) + [bars([c + V(math.cos(a) * .096, math.sin(a) * .096, -.18) for a in t], [c + V(math.cos(a) * .096, math.sin(a) * .096, .06) for a in t], .014, .014, (0, 1, 0), [ir], 5151, 1, grain=0)] if not far_() else shift(q, c + V(0, 0, -.20))
    s = np.linspace(0, 1, 12); L += [tube(np.stack([s * 0, -.02 - s * .62, .30 + .10 * np.sin(s * 3.1)], 1), np.full(12, .017), 5, col=hx(ir)), tube(np.stack([s * 0, -.02 - .40 * s, .02 + .32 * s ** .7], 1), np.full(12, .013), 5, col=hx(ir)), bar((0, -.01, -.06), (0, -.01, .40), .06, .03, (0, -1, 0), [ir], 5152, 1, grain=0), cord([V(0, -.60, .31), V(0, -.60, .18)], .007)]
    a = np.linspace(0, 5.2, 14); r = .085 * (1 - a / 7); L.append(tube(np.stack([a * 0, -.64 - r * np.sin(a) * .9, .30 + .06 - r * np.cos(a)], 1), np.full(14, .010), 4, col=hx(ir))); return L
both('city_lantern_1', lantern_, .03, None); rowed('city_lantern_1', 'lamp', lambda r: r.put('lamps', 0, -.60, -.08, 0))
# --- by a door: a shelf of herbs in pots; two tubs, a tall one and a low one
def pot(x, y, z, r, seed, kind, k=1.):
    n = 26 if not far_() else 5; R = rs(seed); L = [*shift([lathe([(.001, .01), (r * .72, 0), (r * .95, r * 1.0), (r * 1.06, r * 1.35), (r * .92, r * 1.36), (r * .85, r * 1.2), (.001, r * 1.2)], 12 if not far_() else 6, hx(('#a5644a', '#96583f', '#b07052')[seed % 3]))], V(x, y, z))]
    a = R.uniform(0, 6.28, n); e = R.uniform(.2, 1., n); p = np.stack([x + np.cos(a) * r * .55 * e, y + np.sin(a) * r * .55 * e, np.full(n, z + r * 1.2)], 1); d = np.stack([np.cos(a) * e * .7, np.sin(a) * e * .7, np.ones(n)], 1); m = np.stack([np.cos(a), np.sin(a), np.full(n, .6)], 1); q = 1. if not far_() else 2.2
    c = np.array([hx(v) for v in LEAF[kind]])[R.randint(4, size=n)] * R.uniform(.85, 1.15, n)[:, None]; L.append(flip_right((lobed if not far_() else cards)(p, unit_(d), unit_(m), R.uniform(.03, .055, n) * q * k, r * R.uniform(1.0, 2.1, n) * k, c, 0, .1))); return L
def shelf_(): c = OAKG; L = [bars([(-.55, -.17, z) for z in (.62, 1.16)], [(.55, -.17, z) for z in (.62, 1.16)], .28, .04, Z_, c, 5161, 3, grain=2), bars([(s * .48, -.03, .30) for s in (1, -1)], [(s * .48, -.03, 1.45) for s in (1, -1)], .07, .05, (0, -1, 0), TIMB['brown'], 5162, 2)]; return L + [q for i, (x, z) in enumerate(((-.38, .64), (-.08, .64), (.30, .64), (-.30, 1.18), (.10, 1.18), (.40, 1.18))) for q in pot(x, -.17, z, (.085, .10, .075)[i % 3], 5163 + i, ('rose', 'hop', 'vine')[i % 3])]
both('city_herbs_1', shelf_, .03, None)
def tub_(x, y, r, h, seed):
    n = 14 if not far_() else 8; a = np.arange(n) / n * 6.2832; P = [(x + math.cos(t) * r * .92, y + math.sin(t) * r * .92, 0) for t in a]; Q = [(x + math.cos(t) * r, y + math.sin(t) * r, h) for t in a]; L = [bars(P, Q, 6.2832 * r / n * .99, .03, np.array([(math.cos(t), math.sin(t), 0) for t in a]), OAKG, seed, 1, grain=0)]
    L += [q for z in (.22, .74) for q in (tube(np.stack([x + np.cos(np.linspace(0, 6.2832, 17)) * (r * (.92 + .08 * z) + .018), y + np.sin(np.linspace(0, 6.2832, 17)) * (r * (.92 + .08 * z) + .018), np.full(17, h * z)], 1), np.full(17, .013), 4, col=hx('#54483c')),)]; L += shift([lathe([(.001, 0), (r * .95, .0)], 10, hx('#4b3b2d'))], V(x, y, h - .05)); return L
def bush_(x, y, z, r, seed, kind, bloom):
    R = rs(seed); n = 210 if not far_() else 34; u = unit_(R.normal(0, 1, (n, 3))); u[:, 2] = np.abs(u[:, 2]) * 1.15 - .15; p = V(x, y, z) + u * r * R.uniform(.7, 1.05, n)[:, None]; k = 1. if not far_() else 2.4; c = np.array([hx(v) for v in LEAF[kind]])[R.randint(4, size=n)] * (R.uniform(.8, 1.1, n) * (.72 + .4 * np.clip(u[:, 2], 0, 1)))[:, None]; L = [flip_right((lobed if not far_() else cards)(p, unit_(u + V(0, 0, .4)), unit_(u + R.normal(0, .3, (n, 3))), .055 * k * np.ones(n), .13 * k ** .6 * np.ones(n), c, 0, .1))]
    m = n // 7; q = u[:m] * r * 1.12 + V(x, y, z); f = lathe([(.001, .02), (.045 * k ** .5, .0)], 6, hx(bloom)); L += [q_ for i in range(m) for q_ in shift([Skin(f.p.copy(), f.f.copy())], q[i])] if False else [bars(q, q + u[:m] * .02, .07 * k ** .5, .07 * k ** .5, np.tile(V(.3, .2, 1.), (m, 1)), [bloom], seed + 3, 1, grain=0)]; return L
both('city_tubs_1', lambda: tub_(-.32, -.34, .27, .42, 5171) + bush_(-.32, -.34, .55, .30, 5172, 'rose', '#d8c9a4') + tub_(.34, -.28, .20, .30, 5173) + bush_(.34, -.28, .38, .20, 5174, 'hop', '#b06a86'), .04, None)
rowed('city_tubs_1', 'tub', lambda r: (r.wall(-.33, -.34, -.31, -.34, .27, -.2, .9), r.wall(.33, -.28, .35, -.28, .20, -.2, .6)))
# --- a room over a lane, from house to house: on four posts against their walls, 3.3 m free under it, its ridge along the way it spans; shaped 5 m long, tools/world/dressing.py draws it to the gap there is
OVER_ = 3.42
def over_(seed, half, wall, cover, shade, paint, frieze):
    s2, z1, c = 2.5, OVER_ + 2.25, TIMB['dark']; far = far_(); L = []
    for sg in (1, -1):
        at = SD_(sg * half, sg); ops = [W_(u, OVER_ + .72, .66, .84, paint=paint, shut=2) for u in (-1.12, 1.12)]
        if wall == 'plank': L.append(planks(at, -s2, s2, OVER_ - .06, flat_top(z1), ops, seed + sg, 'brown', batten=True))
        else: L += [panel(at, -s2, s2, OVER_, z1, ops, flat_top(z1), 0, wash=wall, seed=seed + sg, foul=.3), frame(at, -s2, s2, OVER_, z1, ops, flat_top(z1), seed + 4 + sg, 'dark', step=1.25)]
        for j, o in enumerate(ops): L.append(window_(at, o, seed + 10 + j + 3 * sg, 'dark', PAINT[paint], False))
        N = nrm(at); L.append(bar(at(-s2, OVER_ - .16, -.10), at(s2, OVER_ - .16, -.10), .26, .24, N, c, seed + 20 + sg, 6, grain=2))          # what it lies on
        X = (-s2 + .14, s2 - .14); L.append(bars([at(x, -1.0, -.10) for x in X], [at(x, OVER_ - .28, -.10) for x in X], .22, .22, N, c, seed + 22 + sg, 5, ch=.03))
        L.append(bars([at(x, OVER_ - 1.10, -.10) for x in X], [at(x * .66, OVER_ - .26, -.10) for x in X], .15, .16, N, c, seed + 24 + sg, 3))
        if frieze and not far: L.append(bar(at(-s2, OVER_ - .16, .045), at(s2, OVER_ - .16, .045), .13, .03, N, [PAINT[frieze]], seed + 26 + sg, 4, grain=0))
    for e, sg in ((-s2 + .04, 1), (s2 - .04, -1)): L.append(planks(PL_(e, sg), -half + .06, half - .06, OVER_ - .06, tent(half, z1, half * 1.02, .16), [], seed + 50 + sg, 'brown'))          # its ends, which mostly nobody sees: there the houses stand
    L.append(quadz(-half + .02, half - .02, -s2, s2, OVER_ - .10, '#6b513d')); L.append(joists(-half + .05, half - .05, -s2 + .2, s2 - .2, OVER_ - .19, seed + 30, 'dark', gap=.62, h=.17))
    L += roofed(half, -s2, s2, z1, half * 1.02, seed + 40, cover, over=.42, wood='dark', horns=False, shade=shade, plait=False, w0=-s2, w1=s2, verge_=False)
    ir = '#3d3937'; q = shift([lathe([(.10, 0), (.115, .02), (.09, .035)], 6, hx(ir)), lathe([(.082, .03), (.092, .14), (.082, .25)], 6, hx('#ecca7c')), lathe([(.135, .25), (.07, .33), (.022, .37), (.001, .39)], 6, hx(ir))], V(0, 0, OVER_ - .84))
    return turned(q + ([cord([V(0, 0, OVER_ - .45), V(0, 0, OVER_ - .12)], .007)] if not far else []) + [k for k in L if k is not None])
for i, (h, wall, cv, sh, pt, fr) in enumerate(((1.75, 'plank', 'shake', None, 'red', 'ochre'), (1.6, 'rose', 'tile', None, 'blue', None), (1.85, 'cream', 'shake', None, 'green', 'red'))):
    n = 'city_over_%d' % (i + 1); both(n, lambda: over_(5201 + i * 60, h, wall, cv, sh, pt, fr), .06, None)
    rowed(n, 'over', lambda r: ([r.wall(x - .01, y, x + .01, y, .11, -1., OVER_) for x in (-2.36, 2.36) for y in (h - .1, -h + .1)], [r.put('windows', u, -y, OVER_ + 1.14, 0 if y > 0 else 180, w=.66, h=.84) for u in (-1.12, 1.12) for y in (h, -h)], r.put('lamps', 0, 0, OVER_ - .72, 0)))
# --- a harbour's own: a roof on posts that keeps the goods dry, open all round; goods under a sail, lashed down
def quayroof(w, d, z, rise, seed, shade=None):
    c = TIMB['dark']; h, e = w / 2, d / 2; Y = np.linspace(-h, h, 4); P = [(x, y) for y in Y for x in (-e, e)]          # made along y, turned at the end
    L = [bars([(x, y, -1.) for x, y in P], [(x, y, z - .06) for x, y in P], .19, .19, (0, 1, 0), c, seed, 5, ch=.03, grain=2), bars([(x, -h - .3, z + .02) for x in (-e, e)], [(x, h + .3, z + .02) for x in (-e, e)], .20, .22, Z_, c, seed + 1, 6, grain=2), bars([(-e - .1, y, z - .14) for y in Y], [(e + .1, y, z - .14) for y in Y], .15, .17, Z_, c, seed + 2, 4, grain=1)]
    A, B = [], []
    for x, y in P:
        for t in (-1, 1):
            if abs(y + t * .55) < h: A.append((x, y, z - .72)); B.append((x, y + t * .55, z - .06))
        A.append((x, y, z - .72)); B.append((x - math.copysign(.55, x), y, z - .2))
    L += [bars(A, B, .11, .12, Z_, c, seed + 3, 2, grain=0), bars([(0, y, z - .14) for y in Y], [(0, y, z + rise - .16) for y in Y], .13, .14, (1, 0, 0), c, seed + 4, 2, grain=0)]
    L += roofed(e, -h, h, z + .08, rise, seed + 10, 'shake', over=.45, wood='dark', horns=False, shade=shade, plait=False, w0=-h, w1=h)
    return turned([k for k in L if k is not None])
def covered(hx_, hy, tops, seed, col, cords):
    n = (46, 34) if not far_() else (12, 9); m = 1.42; a = np.linspace(-m, m, n[0]); b = np.linspace(-m, m, n[1]); U, V_ = np.meshgrid(a, b, indexing='ij'); R = rs(seed); x, y = np.clip(U, -1, 1) * hx_, np.clip(V_, -1, 1) * hy; H = np.zeros_like(x)
    for x0, y0, w, d, t in tops: H = np.maximum(H, t * ss(w / 2 + .22, w / 2 - .04, np.abs(x - x0)) * ss(d / 2 + .22, d / 2 - .04, np.abs(y - y0)))
    low = min(q[4] for q in tops); H = np.maximum(H, low * .80) + .018 * noise(x * 3 + seed, y * 3); o = np.hypot(np.maximum(0, np.abs(U) - 1), np.maximum(0, np.abs(V_) - 1)) / (m - 1); f = np.clip(o, 0, 1); wv = np.sin((U + V_) * 15 + seed) * .5 + np.sin((U - V_) * 9 + seed * 2) * .5; k = (.10 * f ** .6 + .055 * wv * f)
    X = x + np.sign(U) * (np.abs(U) > 1) * k; Y = y + np.sign(V_) * (np.abs(V_) > 1) * k; Z = H * (1 - f ** 1.15) + .03 * f + .02 * np.maximum(0, wv) * f
    C = hx(col) * (.80 + .16 * noise(U * 22 + seed, V_ * 22) + .12 * noise(U * 2 + seed, V_ * 2) + .10 * wv * f)[..., None] * (1 - .28 * (f > .86))[..., None] * (1 - .10 * (np.abs((U * 2.1) % 1 - .5) < .035))[..., None]; L = [sheet(np.stack([X, Y, Z], -1), np.clip(C, 0, 1).reshape(-1, 3), .012)]
    if not far_():
        for q in cords: i = int(round((q + m) / (2 * m) * (n[0] - 1))); L.append(cord([V(X[i, j], Y[i, j], Z[i, j] + .020) for j in range(0, n[1])], .013))
        j = n[1] // 2; L.append(cord([V(X[i, j], Y[i, j], Z[i, j] + .020) for i in range(0, n[0])], .013)); L += [slivers(L[0], int(170 * hx_), lambda p, N: V(0, 0, -1) + np.stack([p[:, 0], p[:, 1], p[:, 2] * 0], 1) * .3, (.12, .42), (.006, .016), (.72, .88), seed, light=.4), slivers(L[0], int(70 * hx_), lambda p, N: np.cross(N, Z_) + V(.01, 0, 0), (.08, .26), (.005, .010), (.70, .86), seed + 1)]          # the folds and the weave
    return L
both('city_quayRoof_1', lambda: quayroof(7.6, 3.6, 2.75, 1.75, 5301), .06, None)
rowed('city_quayRoof_1', 'roof', lambda r: [r.wall(x - .01, y, x + .01, y, .11, -1., 2.8) for x in np.linspace(-3.8, 3.8, 4) for y in (-1.8, 1.8)])
both('city_covered_1', lambda: covered(1.25, .80, [(-.62, .05, 1.1, 1.2, .92), (.35, -.1, .9, 1.1, 1.28), (.9, .3, .6, .7, .70)], 5321, '#cdb893', (-.55, .45)), .04, None)
both('city_covered_2', lambda: covered(1.7, .72, [(-1.0, 0, 1.2, 1.1, .74), (.1, .08, 1.0, 1.0, 1.05), (1.15, -.05, .9, 1.1, .66)], 5331, '#a9895f', (-.7, .0, .7)), .04, None)
rowed('city_covered_1', 'goods', lambda r: r.wall(-.55, 0, .55, 0, .82, -.2, 1.1)); rowed('city_covered_2', 'goods', lambda r: r.wall(-1.0, 0, 1.0, 0, .74, -.2, .9))
O.save()

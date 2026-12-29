"""blender -b --factory-startup -P tools/sculpt/city_market.py -- <work>/city_market [names] : what fills the southern town's streets and its market: stalls under cloths of many colours, awnings, carts,
bales, cages, jars, signs that hang out over the doors, washing on lines, troughs, lamp posts (Angus, GD's order E2, 2026-12-29). Signs and awnings hang on a wall that lies at y = 0, the street
toward -y, their fastening at z = 0; washing hangs from z = 0 along x."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from city_house import *
RED, YEL, BLU, WHT, GRN, RUS, PLM, OCH = '#a8452f', '#d2a944', '#4b7296', '#e6dcc2', '#6c8350', '#b9703f', '#7a5268', '#c08f45'
def told(name, kind, f, **o):
    if want(name): r = Row(name); r.update(kind=kind, **o); f(r); keep(r)
def cloth(P, cs, seed, stripes=8, along=0, th=.010, at=None):
    """a stretched cloth: a net of points, its colours in stripes; the shade of its folds"""
    m, n = P.shape[:2]; k = np.floor(np.minimum((np.linspace(0, 1, (m, n)[along]) if at is None else at) * stripes + 1e-6, stripes - 1)).astype(int) % len(cs); C = np.array([hx(c) for c in cs])[k]; C = np.repeat(C[:, None], n, 1) if along == 0 else np.repeat(C[None], m, 0); C = C * (.90 + .20 * noise(P[..., 0] * 3 + seed, P[..., 1] * 3, P[..., 2] * 3))[..., None]; return sheet(P, np.clip(C, 0, 1).reshape(-1, 3), th)
def stripe_(k, e=.0012):          # where a striped cloth has its points: two close together at every border, so that a stripe ends sharp
    i = np.arange(k); return np.sort(np.concatenate([(i + a) / k for a in ((0, .25, .5, .75) if not far_() else (0,))] + [(i + 1) / k - e / 2 * (i < k - 1)])) + 0.0
def canopy(x0, x1, y0, z0, y1, z1, cs, seed, stripes=8, sag=.10, drop=.26):
    """from a higher edge at y0 down to a lower one at y1, with a hanging border cut in tongues"""
    w = stripe_(stripes); m = 9 if not far_() else 3; u, v = np.meshgrid(w, np.linspace(0, 1, m), indexing='ij'); P = np.stack([lerp(x0, x1, u), lerp(y0, y1, v), lerp(z0, z1, v) - sag * np.sin(v * math.pi) - .05 * np.sin(u * math.pi) ** 2 * v], -1); L = [cloth(P, cs, seed, stripes, at=w)]
    k = np.linspace(0, 1, 5 if not far_() else 2); edge = .62 + .38 * np.abs(np.sin(w * stripes * math.pi)) ** .6; Q = np.stack([np.repeat(lerp(x0, x1, w)[:, None], len(k), 1), y1 + (y1 - y0) / abs(y1 - y0) * (.03 + .02 * np.sin(w * 40))[:, None] * k[None], P[:, -1, 2][:, None] - drop * edge[:, None] * k[None]], -1); L.append(cloth(Q, cs, seed + 1, stripes, at=w)); return L
def boards(x0, x1, y0, y1, z, seed, pal=OAKG): n = max(2, int(round(abs(y1 - y0) / .2))); e = lerp(y0, y1, (np.arange(n) + .5) / n); return bars([(x0, y, z) for y in e], [(x1, y, z) for y in e], abs(y1 - y0) / n - .008, .04, Z_, pal, seed, 4, grain=3)
def heap(c, r_, n, size, cs, seed, squash=.85):
    R = rs(seed); L = []
    for i in range(n if not far_() else max(3, n // 6)): q = R.uniform(0, 1) ** .5; a = R.uniform(0, 6.28); h = (1 - q) * r_[2]; k = size * R.uniform(.85, 1.15) * (1 if not far_() else 2.2); s = ball((c[0] + math.cos(a) * q * r_[0], c[1] + math.sin(a) * q * r_[1], c[2] + h + k * .5), k, squash, hx(cs[R.randint(len(cs))]), 7 if not far_() else 4, 5 if not far_() else 3); L.append(s)
    return L
def basket(x, y, z, r_, h, seed): s = lathe([(r_ * .74, 0), (r_ * .90, h * .35), (r_ * .98, h * .84), (r_ * 1.05, h * .87), (r_ * 1.07, h * .95), (r_ * 1.02, h), (r_ * .93, h * .97), (r_ * .72, .03), (.001, .03)], 20 if not far_() else 7, hx('#a98a5a')); s.c = np.clip(s.c * (.78 + .30 * np.sin(np.arctan2(s.p[:, 1], s.p[:, 0]) * 9) * np.sin(s.p[:, 2] * 60) + .12 * noise(s.p[:, 0] * 20, s.p[:, 2] * 20))[:, None], 0, 1); s.p = s.p + V(x, y, z); return s
def roll(x, y, z, r_, w, c, seed): s = log((x - w / 2, y, z), (x + w / 2, y, z), r_, r_, c, seed, 9, 2, end='#e6dcc2'); return s
def goods(kind, seed):
    """what lies on a stall's board, 2.3 by .8, over 0,0"""
    R = rs(seed); L = []
    if kind == 'cloth':
        cs = (RED, BLU, YEL, GRN, WHT, RUS, PLM)
        for i in range(12): L.append(roll(-.72 + (i % 4) * .48, -.16 + (i // 4) * .19, .075 + (i // 8) * .13, .07, .44, cs[(i * 3) % 7], seed + i))
        u, v = np.meshgrid(np.linspace(-.28, .28, 9), np.linspace(0, 1, 7), indexing='ij'); L.append(cloth(np.stack([.85 + u, np.where(v < .3, -.12 - v, -.42 - .02 * np.sin(u * 20)), np.where(v < .3, .03, .03 - (v - .3) * .9)], -1), (BLU, YEL), seed, 5, 1))
    if kind == 'veg': L += [k for i, (c, sz, n) in enumerate(((('#7f9a4e', '#93ab62'), .10, 12), (('#c98a3c', '#b8742e'), .045, 40), (('#a23f34', '#b8523f', '#c98a4a'), .045, 40), (('#d8cfa8', '#cbbd8a'), .05, 34))) for k in [basket(-.86 + i * .57, .02, .0, .25, .16, i)] + heap((-.86 + i * .57, .02, .10), (.21, .21, .16), n, sz, c, seed + i)]
    if kind == 'fish':
        L.append(bars([(-1.05, y, .035) for y in (-.36, .36)], [(1.05, y, .035) for y in (-.36, .36)], .05, .07, Z_, OAKG, seed, 2))
        for i in range(9 if not far_() else 0): x = -.93 + i * .235; u = np.linspace(0, 1, 5); w = .055 * np.sin(math.pi * np.clip(u * .9 + .1, 0, 1)); y0, k = -.325 + .02 * R.uniform(-1, 1), R.uniform(-.05, .05); L.append(sheet(np.stack([np.stack([x + k * u + q * w, y0 + .60 * u, .034 + .006 * np.sin(u * 7 + i) + .004 * abs(q)], -1) for q in (-1, 0, 1)], 1), np.tile(hx(('#5f7a38', '#6f8a42', '#54702f')[i % 3]), (15, 1)) * np.tile([.85, 1.15, .85], 5)[:, None], .003))      # laid on dock leaves
        for i in range(22 if not far_() else 8): n = 11 if not far_() else 4; L.append(fish_(V(-.96 + (i % n) * (.128 if not far_() else .37) + R.uniform(-.012, .012), -.21 + (i // n) * .31 + R.uniform(-.015, .015), .058), R.normal(0, .10), .285 * R.uniform(.92, 1.08), 'herring', seed + i, 1 if R.rand() < .8 else -1))
        for i in range(3): L.append(fish_(V(.60 + i * .165, -.03 + R.uniform(-.03, .03), .070), R.normal(0, .06), .60 * R.uniform(.92, 1.05), 'cod', seed + 40 + i, 1))
    if kind == 'pots':
        for i in range(16): w = R.uniform(.07, .13); h = w * R.uniform(1.6, 2.6); s = lathe([(w * .5, 0), (w * .95, h * .3), (w, h * .5), (w * .7, h * .82), (w * .56, h * .9), (w * .7, h), (w * .54, h * .96), (w * .48, h * .86), (.001, h * .84)], 11 if not far_() else 6, hx(('#a86c47', '#8d7a62', '#bb8a5c', '#6e6257', '#caa36e')[R.randint(5)])); s.p = s.p + V(-.98 + (i % 8) * .28, -.17 + (i // 8) * .34, 0); L.append(s)
    if kind == 'fur':
        for i in range(6): c = ('#7d6a58', '#a58a68', '#5b4a3c', '#c9bca4')[i % 4]; u, v = np.meshgrid(np.linspace(-1, 1, 9), np.linspace(-1, 1, 7), indexing='ij'); w = .21 * (1 - .25 * v ** 2); L.append(sheet(np.stack([-.82 + (i % 3) * .56 + u * w + .04 * (i // 3), -.05 + v * .32 + .06 * (i // 3), .02 + .05 * (i // 3) + .03 * (1 - u ** 2) + .012 * R.rand(9, 7)], -1), np.clip(hx(c) * R.uniform(.8, 1.15, (9 * 7, 1)), 0, 1), .02))
        L += [log((.75 + .1 * i, -.25, .04), (.8 + .1 * i, .3, .06), .025, .008, '#cbb68e', i, 6, 4) for i in range(4)]
    if kind == 'bread': L += [loaf_(-.95 + (i % 7) * .30, -.22 + (i // 7) * .24, .0 + (.09 if i > 13 else 0), .125, seed + i, ('#b9803f', '#a8713a', '#c8944f')[i % 3]) for i in range(19)] + [basket(.85, .1, .0, .2, .22, 5)]
    if kind == 'honey':
        L += [q for i in range(10) for q in (lathe([(.085, 0), (.10, .10), (.09, .19), (.06, .22)], 11 if not far_() else 6, hx('#c2a274'), (-.95 + (i % 5) * .26, -.15 + (i // 5) * .3, 0)), lathe([(.098, .185), (.088, .20), (.074, .205), (.070, .228), (.04, .24), (.001, .242)], 11 if not far_() else 6, hx((YEL, WHT, RED)[i % 3]), (-.95 + (i % 5) * .26, -.15 + (i // 5) * .3, 0)))] + [bar((.5 + .18 * i, -.1, .06), (.5 + .18 * i, .16, .06), .13, .11, Z_, ['#dcb760', '#c99c42'], i) for i in range(4)]
    if kind == 'amber':
        L.append(boards(-1.0, 1.0, -.3, .3, .03, 5, ['#7a3e33'])); L += heap((-.6, 0, .05), (.22, .16, .06), 34, .022, ('#d98f2c', '#e2a848', '#b86a1e'), seed) + heap((0, 0, .05), (.2, .16, .05), 40, .018, (BLU, RED, YEL, WHT, GRN), seed + 1) + [tube([V(.45 + math.cos(a) * .11 + (i % 3) * .2, math.sin(a) * .10 - .1 + .2 * (i // 3), .06) for a in np.linspace(0, 6.28, 13)], np.full(13, .011), 5, col=hx(('#b9bcc0', '#c79b4a')[i % 2])) for i in range(6)] + [bar((-.95 + .1 * i, -.24, .06), (-.95 + .1 * i, -.08, .06), .035, .012, Z_, ['#d9c9a2'], i, 1, grain=0) for i in range(3)]
    return [q for q in L if q is not None]
FISH = dict(herring=(('#dfe6e6', '#c2ced3', '#2f4a58'), .118, .068, '#7f9097'), cod=(('#d9ccad', '#9b9361', '#55532f'), .125, .085, '#7a7347'))
def fish_(p, a, long, kind, seed, side=1):
    """a fish on its side, its middle at p, the head toward -y turned by a, its back toward +x (side 1): deep and thin, eye, gill, a fin on its back, a forked tail"""
    (cb, cs, ck), dp, th, cf = FISH[kind]; m, k = (11, 8) if not far_() else (5, 6); T = np.linspace(0, 1, m); A = np.arange(k) / k * 2 * math.pi; H = np.interp(T, [0, .05, .16, .36, .55, .75, .90, 1], [.14, .42, .74, 1, .92, .58, .26, .24]) * dp * long; W = np.interp(T, [0, .05, .16, .36, .60, .90, 1], [.16, .5, .85, 1, .8, .22, .10]) * th * long; P, C = np.zeros((m, k, 3)), np.zeros((m, k, 3)); bend = R_ = rs(seed); bend = R_.uniform(-.05, .05) * long
    mid = lambda t: bend * math.sin(math.pi * t)
    for i, t in enumerate(T):
        v = np.cos(A); P[i] = np.stack([v * H[i] + mid(t), np.full(k, (t - .46) * long * .86), np.sin(A) * W[i]], 1); c = lerp(hx(cb), hx(cs), ss(-.75, -.1, v)[:, None]); c = lerp(c, hx(ck), ss(.22, .72, v)[:, None]); c = c * (.90 + .18 * noise(t * 40 + seed, v * 9))[:, None]
        if kind == 'herring': c = lerp(c, hx('#f3f7f7'), (np.exp(-((v - .02) / .22) ** 2) * (t > .2) * .75)[:, None])
        C[i] = c * (.62 if abs(t - .19) < .035 and not far_() else 1)
    L = [loft(P, C, -Y_, Y_, hx(cs) * .9)]; q = (T[-1] - .46) * long * .86; h = dp * long; U = np.linspace(-1, 1, 5); tl = np.array([[V(u * H[-1] + mid(1), q - .004, 0), V(u * h * 1.05, q + long * (.045 + .105 * abs(u)), .004 * math.sin(u * 5))] for u in U]); L.append(sheet(tl, np.array([[hx(cf) * .8, hx(cf) * 1.12]] * 5).reshape(-1, 3), .0022))
    if not far_():
        t0, t1 = (.42, .60) if kind == 'herring' else (.28, .74); F_ = np.linspace(0, 1, 5); at = lambda t: float(np.interp(t, T, H)) + mid(t); L.append(sheet(np.array([[V(at(lerp(t0, t1, u)) - .003, (lerp(t0, t1, u) - .46) * long * .86, 0), V(at(lerp(t0, t1, u)) + h * (.34 if kind == 'herring' else .42) * math.sin(math.pi * (u * .8 + .15)), (lerp(t0, t1, u) - .43) * long * .86, .002)] for u in F_]), np.array([[hx(cf) * .85, hx(cf) * 1.1]] * 5).reshape(-1, 3), .0020))
        e = V(H[1] * .30 + mid(.08), (.075 - .46) * long * .86, float(np.interp(.075, T, W)) * .90); r = .021 * long; L += [ball(tuple(e), (r, r, r * .45), 1, hx('#e8dfb8'), 7, 4, 0, 0), ball(tuple(e + V(0, 0, r * .30)), (r * .58, r * .58, r * .34), 1, hx('#14130f'), 6, 3, 0, 0)]
    s = join(L); s.p = s.p * V(side, 1, 1); s.f = s.f if side > 0 else s.f[:, ::-1]; c, e = math.cos(a), math.sin(a); s.p = np.stack([s.p[:, 0] * c - s.p[:, 1] * e, s.p[:, 0] * e + s.p[:, 1] * c, s.p[:, 2]], 1) + p; s.normals(); return s
def loaf_(x, y, z, r_, seed, c): s = lathe([(r_ * .9, 0), (r_, r_ * .25), (r_ * .8, r_ * .55), (r_ * .4, r_ * .70), (.002, r_ * .72)], 11 if not far_() else 5, hx(c)); s.c = np.clip(lerp(s.c * .8, hx('#dcb173'), (ss(.3, .8, noise(s.p[:, 0] * 30 + seed, s.p[:, 1] * 30)) * .6)[:, None]), 0, 1); s.p = s.p + V(x, y, z); return s
# --- stalls: 2.6 along the street, 1.9 deep; the seller stands behind
def stall(seed, cs, kind, form=0, stripes=8):
    w, c = 1.3, TIMB[('oak', 'brown', 'honey')[seed % 3]]; hb, hf = (2.65, 2.15) if form == 0 else (2.2, 2.2); L = [bars([(s * w, y, -.15) for s in (1, -1) for y in (-.75, .75)], [(s * w, y, hf if y < 0 else hb) for s in (1, -1) for y in (-.75, .75)], .09, .09, (0, 1, 0), c, seed, 3), bars([(-w, -.75, hf - .03), (-w, .75, hb - .03)], [(w, -.75, hf - .03), (w, .75, hb - .03)], .07, .08, Z_, c, seed + 1, 3), bars([(s * w, -.75, .86) for s in (1, -1)] + [(s * w, -.75, .3) for s in (1, -1)], [(s * w, .30, .86) for s in (1, -1)] + [(s * w, .75, .3) for s in (1, -1)], .06, .08, (1, 0, 0), c, seed + 2, 2), boards(-w - .04, w + .04, -.85, .12, .92, seed + 3)]
    if form == 0: L += canopy(-w - .22, w + .22, .85, hb + .04, -1.25, hf - .12, cs, seed + 4, stripes)
    else:          # a ridge along the street, the cloth down on both sides
        zr = 3.0; L += [bar((-w - .15, 0, zr - .04), (w + .15, 0, zr - .04), .07, .08, Z_, c, seed + 8, 3), bars([(s * w, y, hf) for s in (1, -1) for y in (-.75, .75)], [(s * w, 0, zr - .06) for s in (1, -1) for y in (-.75, .75)], .06, .07, (1, 0, 0), c, seed + 9, 2)]; L += canopy(-w - .2, w + .2, 0, zr + .02, -1.1, hf - .15, cs, seed + 4, stripes, .05) + canopy(-w - .2, w + .2, 0, zr + .02, 1.1, hf - .15, cs, seed + 6, stripes, .05)
    if kind in ('cloth', 'fur', 'fish', 'veg', 'pots'): u, v = np.meshgrid(np.linspace(-1, 1, 25 if not far_() else 5), np.linspace(0, 1, 4 if not far_() else 2), indexing='ij'); L.append(cloth(np.stack([u * (w - .02), -.86 - .02 * np.sin(u * 26) * v, .90 - v * .62], -1), (cs[0],) if kind != 'fish' else ('#8a7a60',), seed + 5, 1))
    L += shift(goods(kind, seed + 20), V(0, -.38, .945)); R = rs(seed); L += bale(-.62, .52, 0, .06, seed + 30, .62, .44, .40) + [basket(.3, .55, 0, .22, .34, seed), basket(.85, .5, 0, .2, .30, seed + 1)]; return [q for q in L if q is not None]
ST = [((RED, WHT), 'veg', 0), ((BLU, WHT), 'fish', 0), ((YEL, RUS), 'cloth', 1), ((GRN, WHT), 'pots', 0), ((PLM, OCH), 'fur', 1), ((WHT, YEL), 'bread', 0), ((BLU, YEL), 'amber', 1), ((RED, YEL), 'honey', 0)]
def bale(x, y, z, a, seed, w=.95, d=.55, h=.48): D = V(math.cos(a), math.sin(a), 0); p = V(x, y, z + h / 2); L = [bar(p - D * w / 2, p + D * w / 2, d, h, Z_, [('#bda67c', '#a98f66', '#c7b48d', '#9d8a6b')[seed % 4]], seed, 4, ch=.10, wob=.03, grain=0)]; return L + ([bar(p + D * k - Z_ * 0, p + D * (k + .03), d + .025, h + .025, Z_, ['#6d5941'], seed, 1, ch=.10, grain=0) for k in (-.28, .02, .27)] if not far_() else [])
for i, (cs, k, f) in enumerate(ST): both('city_stall_%d' % (i + 1), lambda: stall(4001 + i * 13, cs, k, f, 9 if i % 2 else 8), .07, None); told('city_stall_%d' % (i + 1), 'stall', lambda r: (r.wall(-1.3, -.38, 1.3, -.38, .48, 0, 1.0), [r.wall(s * 1.3, .75, s * 1.3, .76, .07, 0, 2.2) for s in (1, -1)], r.put('seats', .1, .75, 0, 0)), foot=dict(x0=-1.4, x1=1.4, z0=-1.1, z1=1.2), goods=k)
# --- awnings on a house wall: fastened at z = 0 (hang them 2.7 m up), 1.5 m out on two poles that reach 2.6 m down
def awning(seed, cs, wide): L = canopy(-wide / 2, wide / 2, -.03, .0, -1.55, -.55, cs, seed, 8, .06); return L + [bar((-wide / 2 - .06, -.05, .0), (wide / 2 + .06, -.05, .0), .07, .07, (0, -1, 0), OAKG, seed, 3), *[log((s * (wide / 2 - .05), -1.52, -.58), (s * (wide / 2 - .02), -1.56, -2.75), .032, .038, '#8a7455', seed + s, 7, 4) for s in (1, -1)], log((-wide / 2, -1.53, -.57), (wide / 2, -1.53, -.57), .028, .028, '#8a7455', seed + 4, 6, 3)]
for i, (cs, w) in enumerate((((RED, WHT), 2.8), ((BLU, WHT), 2.8), ((YEL, WHT), 2.4), ((GRN, YEL), 3.2), ((RUS, OCH), 2.6))): both('city_awning_%d' % (i + 1), lambda: awning(4201 + i * 7, cs, w), .07, None)
# --- signs: an iron arm .95 m out from the wall, the board hanging under it, painted on both sides, seen from along the street
def arm(L_): return [tube([V(0, 0, 0), V(0, -.5, .02), V(0, -.98, .0)], [.022, .02, .016], 6, col=hx('#3f3b38')), tube([V(0, 0, -.34), V(0, -.22, -.24), V(0, -.42, -.02)], [.016, .014, .012], 5, col=hx('#3f3b38')), tube([V(0, -.98, 0), V(0, -1.05, .04), V(0, -1.03, .10), V(0, -.97, .08)], [.014, .012, .010, .006], 5, col=hx('#3f3b38')), bar((0, -.01, -.42), (0, -.01, .10), .07, .03, (0, -1, 0), ['#4a4542'], 3)] + L_
def side(L): return turned(L)          # what was drawn in x, z is turned to be seen along the street
def ring(r_, n=22, w=0.0): a = np.linspace(0, 6.2832, n + 1)[:-1]; return np.stack([np.cos(a) * r_, np.sin(a) * r_], 1)
def board(P, c, seed, on=()):
    """the hanging board, and what is painted or nailed on both its sides: [(outline, colour)]"""
    o = V(0, 0, 0); L = plate(np.asarray(P, float), .035, c, o, seed, edge='#6b543c')
    for j, (q, k) in enumerate(on): L += [s for s in plate(np.asarray(q, float), .062 + .008 * j, k, o, seed + j)]
    return L
E = lambda x, y, rx, ry, n=14: np.stack([x + np.cos(np.linspace(0, 6.2832, n + 1)[:-1]) * rx, y + np.sin(np.linspace(0, 6.2832, n + 1)[:-1]) * ry], 1)
Bx = lambda x0, x1, y0, y1: [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]
SH = [(-.34, .22), (.34, .22), (.34, -.08), (.22, -.27), (0, -.36), (-.22, -.27), (-.34, -.08)]          # the shield's outline
SIGN = dict(
    shoe=(ring(.33), WHT, [([(-.20, .14), (-.06, .16), (-.03, .02), (.12, -.04), (.21, -.10), (.20, -.17), (-.21, -.17), (-.22, -.02)], '#7a4a30')]),
    jug=(SH, YEL, [([(-.09, -.22), (.09, -.22), (.15, -.06), (.10, .08), (.07, .12), (.09, .17), (-.09, .17), (-.07, .12), (-.10, .08), (-.15, -.06)], '#8c4a30'), (E(.17, .02, .05, .07), '#8c4a30')]),
    comb=(Bx(-.36, .36, -.22, .20), GRN, [([(-.24, .02), (.24, .02), (.20, .12), (0, .15), (-.20, .12)], '#e5d8b4')] + [(Bx(-.23 + i * .066, -.195 + i * .066, -.15, .04), '#e5d8b4') for i in range(7)]),
    hammer=(ring(.34, 8), '#5a4a40', [(Bx(-.03, .03, -.24, .10), '#b89a6a'), ([(-.17, .06), (.13, .06), (.18, .10), (.13, .19), (-.17, .19)], '#b7bcc0')]),
    fish=([(-.40, .0), (-.22, .15), (.05, .19), (.24, .08), (.40, .20), (.36, 0), (.40, -.20), (.24, -.08), (.05, -.19), (-.22, -.15)], BLU, [([(-.30, .0), (-.18, .09), (.04, .11), (.18, .03), (.18, -.03), (.04, -.11), (-.18, -.09)], '#c4d2d4'), (E(-.25, .025, .025, .025, 8), '#2e2824')]),
    bread=(ring(.32), RED, [(E(0, 0, .22, .14), '#d9a65a'), (Bx(-.10, -.06, -.08, .08), '#8f5f2c'), (Bx(.0, .04, -.08, .08), '#8f5f2c'), (Bx(.10, .14, -.07, .07), '#8f5f2c')]),
    horn=(SH, RED, [([(-.22, .10), (-.12, .02), (.0, -.02), (.12, .02), (.20, .16), (.24, .15), (.20, -.04), (.08, -.16), (-.06, -.17), (-.20, -.06), (-.27, .06)], '#e2c98f'), ([(-.29, .05), (-.21, .12), (-.18, .09), (-.26, .02)], '#c79b4a')]),
    barrel=(Bx(-.30, .30, -.30, .24), OCH, [([(-.13, -.22), (.13, -.22), (.18, -.02), (.13, .17), (-.13, .17), (-.18, -.02)], '#6f4c30'), (Bx(-.165, .165, -.13, -.09), '#2f2a27'), (Bx(-.165, .165, .05, .09), '#2f2a27')]),
    skein=(ring(.33), WHT, [(E(-.12, 0, .07, .20), RED), (E(.0, 0, .07, .20), BLU), (E(.12, 0, .07, .20), YEL), (Bx(-.2, .2, -.03, .03), '#6b543c')]),
    anchor=(SH, BLU, [(Bx(-.025, .025, -.22, .10), WHT), (E(0, .13, .045, .045, 10), WHT), (Bx(-.10, .10, .03, .07), WHT), ([(-.18, -.10), (-.15, -.08), (-.08, -.18), (.08, -.18), (.15, -.08), (.18, -.10), (.10, -.24), (-.10, -.24)], WHT)]),
    key=(ring(.32, 6), '#6c4636', [(E(0, .10, .09, .09), '#d2a944'), (Bx(-.022, .022, -.22, .03), '#d2a944'), (Bx(.0, .10, -.21, -.16), '#d2a944'), (Bx(.0, .08, -.12, -.08), '#d2a944')]))
def sign(k, seed): P, c, on = SIGN[k]; top = float(np.asarray(P)[:, 1].max()); return arm(shift(side(board(P, c, seed, on)), V(0, -.55, -.14 - top)) + [log((0, y, 0), (0, y, -.16), .008, .008, '#3f3b38', 3, 5, 1) for y in (-.38, -.72)])
for i, k in enumerate(SIGN): both('city_sign_' + k, lambda: sign(k, 4301 + i), .04, None)
# --- the five he can trade with (Skjalm, Estrid, Bodil, Eadric, Palne): one family, larger than a craftsman's sign and unlike it: a beam of oak out from the wall, a little roof on it, and a big board with a gilded rim (Vern, 2026-12-29)
OX = lambda P, k: [(x * k, y * k) for x, y in P]
DOME = [(math.cos(a) * .23, .02 + math.sin(a) * .25) for a in np.linspace(0, math.pi, 13)]
SHOP = dict(
    arms=('#7d3328', [(DOME + [(-.23, -.04), (.23, -.04)], '#aeb4b8'), (Bx(-.25, .25, -.07, .03), '#c79b4a'), (Bx(-.028, .028, .0, .27), '#c79b4a'), (Bx(-.035, .035, -.24, -.04), '#c79b4a'), ([(-.25, -.07), (-.13, -.07), (-.16, -.25), (-.22, -.22)], '#8b9195'), ([(.13, -.07), (.25, -.07), (.22, -.22), (.16, -.25)], '#8b9195')]),
    cloth=('#d8c79c', [([(-.02, -.02), (.25, -.02), (.25, -.27), (.16, -.24), (.07, -.27), (-.02, -.24)], '#35597a'), (Bx(-.02, .25, -.13, -.10), '#d2a944'), (Bx(-.02, .25, -.19, -.16), '#d2a944'), (Bx(-.20, .25, -.04, .20), '#3f688c'), (E(-.20, .08, .075, .12), '#27435e'), (E(-.20, .08, .045, .075), '#d8c79c'), (E(-.20, .08, .02, .035, 8), '#27435e')]),
    pot=('#d9cda8', [([(-.16, -.27), (-.09, -.18), (-.03, -.27), (.02, -.17), (.08, -.27), (.17, -.25), (.11, -.12), (-.11, -.12)], '#c4552c'), (E(0, .0, .21, .16, 18), '#2f2b29'), (Bx(-.23, .23, .09, .14), '#46413e'), ([(-.11, .27), (-.06, .23), (-.09, .19), (-.05, .15), (-.02, .19), (-.03, .24), (-.06, .29)], '#8c8674'), ([(.05, .27), (.10, .23), (.07, .19), (.11, .15), (.14, .19), (.13, .24), (.10, .29)], '#8c8674')]),
    anvil=('#b9893d', [([(-.30, .10), (-.14, .02), (-.09, -.06), (-.12, -.16), (-.18, -.22), (.18, -.22), (.12, -.16), (.09, -.06), (.24, .0), (.24, .10)], '#33302f'), (Bx(-.12, .22, .10, .15), '#d8703a'), (Bx(-.03, .02, .15, .27), '#a07c50'), (Bx(-.10, .12, .17, .26), '#8b9195')]),
    ship=('#35597a', [([(-.31, .02), (-.27, -.10), (-.14, -.18), (.14, -.18), (.27, -.10), (.31, .02), (.24, -.05), (-.24, -.05)], '#8a6238'), (Bx(-.015, .015, -.06, .29), '#6b543c'), ([(-.18, -.01), (.18, -.01), (.20, .24), (-.20, .24)], '#e2d8bc'), ([(-.115, -.01), (-.055, -.01), (-.06, .24), (-.125, .24)], '#a5392c'), ([(.055, -.01), (.115, -.01), (.125, .24), (.06, .24)], '#a5392c')]))
def shopsign(k, seed):
    c, on = SHOP[k]; q = 1.36; y = -.80; F = SH if k in ('arms', 'ship') else ring(.355, 26) if k in ('pot', 'cloth') else ring(.37, 8); P = np.asarray(F, float) * q; top = float(P[:, 1].max()); z = -.26 - top
    L = shift(side(board(P, '#c79b4a', seed, [(OX(F, q * .91), c)] + [(OX(o, q), h) for o, h in on])), V(0, y, z))
    L += [bar((0, .02, 0), (0, -1.40, .03), .11, .11, (1, 0, 0), OAKG, seed + 1, 5, ch=.02), bar((0, .0, -.62), (0, -.58, -.02), .07, .08, (1, 0, 0), OAKG, seed + 2, 3, ch=.012), bar((0, .01, -.74), (0, .01, .20), .16, .05, (0, -1, 0), OAKG, seed + 3, 3, ch=.012), log((0, -1.40, .03), (0, -1.50, .09), .05, .022, '#8a7455', seed + 4, 8, 2)]
    L += [log((0, y + d, .0), (0, y + d, -.27), .012, .012, '#3f3b38', 3, 5, 1) for d in (-.24, .24)]
    return L + [bars([(s * .115, -.26, .125), (s * .235, -.26, .055)], [(s * .115, -1.36, .125), (s * .235, -1.36, .055)], .15, .028, (s * .5, 0, .86), OAKG, seed + 5 + s, 4) for s in (1, -1)]
for i, k in enumerate(SHOP): both('city_shopsign_' + k, lambda: shopsign(k, 4351 + i * 7), .04, None)
# --- washing on a line across a lane: the line sags from 0 to 0 along x
def shirt(x, z, k, c, seed): P = np.array([(-.30, 0), (-.10, 0), (0, -.05), (.10, 0), (.30, 0), (.56, -.30), (.46, -.40), (.25, -.22), (.30, -.85), (-.30, -.85), (-.25, -.22), (-.46, -.40), (-.56, -.30)]) * k; q = plate(P, .03, c, V(x, 0, z), seed); return wave_(q, seed)
def wave_(L, seed):
    for s in L: s.p[:, 1] += .045 * np.sin(s.p[:, 0] * 9 + seed) * np.clip(-(s.p[:, 2] - s.p[:, 2].max()) * 2, 0, 1)
    return L
def pane(x0, x1, z, drop, c, seed, stripe=None):
    n, m = (13, 6) if not far_() else (3, 2); u, v = np.meshgrid(np.linspace(0, 1, n), np.linspace(0, 1, m), indexing='ij'); P = np.stack([lerp(x0, x1, u), .05 * np.sin(u * 11 + seed) * (.3 + v) + .06 * v, z(lerp(x0, x1, u)) - drop * v], -1); C = np.tile(hx(c), (n, m, 1)) * (.86 + .24 * (.5 + .5 * np.cos(u * 11 + seed)))[..., None]
    if stripe and m > 3: C[:, -2] = hx(stripe)
    return sheet(P, np.clip(C, 0, 1).reshape(-1, 3), .010)
def laundry(seed, wide):
    z = lambda x: -.22 * (1 - (np.asarray(x) / (wide / 2)) ** 2); t = np.linspace(-wide / 2, wide / 2, 13); L = [tube([V(x, 0, float(z(x))) for x in t], np.full(13, .012), 4, col=hx('#b7a27a'))]; R = rs(seed); x = -wide / 2 + .5; i = seed
    while x < wide / 2 - .7:
        k = i % 4; c = (WHT, '#cdbf9e', BLU, '#d9cfb4', RUS, WHT, '#a9b59a')[(i * 3) % 7]
        if k in (0, 2): L += shirt(x + .42, float(z(x + .42)) + .01, R.uniform(.72, .95), c, i); x += 1.05
        else: w = R.uniform(.55, .95); L.append(pane(x, x + w, z, R.uniform(.7, 1.15), c, i, (RED, BLU)[i % 2])); x += w + .12
        i += 1
    return L
both('city_laundry_1', lambda: laundry(4401, 4.6), .05, None); both('city_laundry_2', lambda: laundry(4406, 6.2), .05, None)
# --- carts and goods
def wheel(x, y, r_, seed, turn=0.0):
    n = 16 if not far_() else 9; e = np.linspace(0, 6.2832, n + 1); p = lambda a, r: (x, y + math.cos(a) * r, r_ + math.sin(a) * r); return [bars([p(a, r_ - .05) for a in e[:-1]], [p(b, r_ - .05) for b in e[1:]], .10, .07, (1, 0, 0), OAKG, seed, 1, grain=0), bars([p(a, .05) for a in e[:-1:2]], [p(a, r_ - .06) for a in e[:-1:2]], .05, .045, (1, 0, 0), OAKG, seed + 1, 1, grain=0), log((x - .11, y, r_), (x + .11, y, r_), .085, .085, '#6d5a44', seed, 9, 1)]
def wagon(seed):
    L = [q for x in (-.82, .82) for y in (-1.05, 1.05) for q in wheel(x, y, .48, seed + int(y * 3 + x))] + [log((-.95, y, .48), (.95, y, .48), .055, .055, '#6d5a44', seed, 8, 2) for y in (-1.05, 1.05)]; L += [boards(-.62, .62, -1.6, 1.6, .74, seed + 1), bars([(s * .55, -1.7, .62) for s in (1, -1)], [(s * .55, 1.7, .62) for s in (1, -1)], .12, .12, Z_, OAKG, seed + 2, 4)] + [bars([(s * .68, -1.62, z) for z in (.88, 1.10)], [(s * .68, 1.62, z) for z in (.88, 1.10)], .19, .04, (1, 0, 0), OAKG, seed + 3 + s, 5) for s in (1, -1)] + [bars([(s * .70, y, .7) for s in (1, -1) for y in (-1.4, 0, 1.4)], [(s * .76, y, 1.28) for s in (1, -1) for y in (-1.4, 0, 1.4)], .07, .07, (1, 0, 0), OAKG, seed + 5, 2), bar((0, -1.6, .60), (0, -4.0, .75), .10, .10, Z_, OAKG, seed + 6, 6)]
    L += [q for y in (-1.15, -.45) for q in bale(0, y, .76, .03, seed + int(y * 9), .95, .56, .44)] + [log((x, .5, .78), (x, .5, 1.5), .27, .24, '#8c7352', seed, 12, 2) for x in (-.28, .30)] + [basket(0, 1.2, .76, .3, .42, seed)] + heap((0, 1.2, 1.08), (.24, .24, .14), 26, .06, ('#a23f34', '#c98a4a', '#7f9a4e'), seed); return L
both('city_wagon_1', lambda: wagon(4501), .07, None); told('city_wagon_1', 'cart', lambda r: r.wall(0, -1.5, 0, 1.5, .85, 0, 1.4))
both('city_handcart_1', lambda: [*wheel(-.52, 0, .36, 4511), *wheel(.52, 0, .36, 4513), log((-.6, 0, .36), (.6, 0, .36), .04, .04, '#6d5a44', 3, 7, 1), boards(-.42, .42, -.75, .75, .52, 5), bars([(s * .44, -.75, .46) for s in (1, -1)], [(s * .40, 1.65, .72) for s in (1, -1)], .07, .07, Z_, OAKG, 7, 4), bars([(s * .44, -.75, .66) for s in (1, -1)], [(s * .44, .75, .66) for s in (1, -1)], .20, .035, (1, 0, 0), OAKG, 8, 3), bars([(s * .4, .9, 0) for s in (1, -1)], [(s * .4, .85, .55) for s in (1, -1)], .06, .06, (1, 0, 0), OAKG, 9, 2), basket(0, -.35, .54, .28, .34, 3), *heap((0, -.35, .82), (.22, .22, .13), 24, .055, ('#7f9a4e', '#93ab62'), 5), basket(0, .32, .54, .26, .28, 4)], .06, None)
both('city_bales_1', lambda: [q for i, (x, y, z, a) in enumerate(((-.55, 0, 0, .05), (.52, .05, 0, -.08), (-.05, -.62, 0, .12), (0, .02, .48, .5))) for q in bale(x, y, z, a, 4521 + i)], .06, None); both('city_bales_2', lambda: [q for i, (x, y, z, a) in enumerate(((0, 0, 0, 1.4), (.72, .1, 0, 1.7), (.35, .05, .48, 0))) for q in bale(x, y, z, a, 4531 + i)], .06, None)
def cask(p, a, r_, h, seed):          # a barrel lying (a: which way) or standing (None)
    n = 14 if not far_() else 8; s = lathe([(.01, .03), (r_ * .80, .03), (r_ * .82, 0), (r_ * .97, h * .28), (r_, h * .5), (r_ * .97, h * .72), (r_ * .82, h), (r_ * .80, h - .03), (.01, h - .03)], n, hx('#94774f')); head_ = np.hypot(s.p[:, 0], s.p[:, 1]) < r_ * .81; s.c = np.clip(s.c * np.where(head_, .97, .80 + .36 * noise(np.arctan2(s.p[:, 1], s.p[:, 0]) * 4 + seed, s.p[:, 2] * .6))[:, None], 0, 1); L = [s]
    for z in (.12, .30, .70, .88): k = r_ * (1 - .18 * abs(z - .5) ** 1.6 * 3.0); L.append(lathe([(k * 1.0, h * z - .025), (k * 1.035, h * z - .02), (k * 1.035, h * z + .02), (k * 1.0, h * z + .025)], n, hx('#57493a')))
    if a is not None:
        c, e = math.cos(a), math.sin(a)
        for q in L: x, y, z = q.p[:, 0].copy(), q.p[:, 1].copy(), q.p[:, 2] - h / 2; q.p = np.stack([z * c - y * e, z * e + y * c, -x], 1) * 1.0; q.normals()
    return shift(L, V(*p))
both('city_casks_1', lambda: [q for i, (x, z) in enumerate(((-.62, .33), (.06, .33), (.74, .33), (-.28, .90), (.40, .90), (.06, 1.47))) for q in cask((x, 0, z), 1.57, .33, .86, 4541 + i)] + [bar((-1.0, y, .04), (1.12, y, .04), .10, .08, Z_, OAKG, 3) for y in (-.25, .25)], .06, None)
both('city_casks_2', lambda: [q for i, (x, y) in enumerate(((0, 0), (.72, .1), (.34, .66))) for q in cask((x, y, 0), None, .34, .88, 4551 + i)], .06, None)
def cage(x, y, z, seed, bird=True):
    w, d, h = .72, .5, .46; L = [bars([(x - w / 2, y + s * d / 2, z + k) for s in (1, -1) for k in (.03, h)] + [(x + s * w / 2, y - d / 2, z + k) for s in (1, -1) for k in (.03, h)], [(x + w / 2, y + s * d / 2, z + k) for s in (1, -1) for k in (.03, h)] + [(x + s * w / 2, y + d / 2, z + k) for s in (1, -1) for k in (.03, h)], .035, .035, Z_, OAKG, seed, 1, grain=0)]; X = np.linspace(-w / 2, w / 2, 8 if not far_() else 4); Y = np.linspace(-d / 2, d / 2, 6 if not far_() else 3); P = [(x + u, y + s * d / 2) for u in X for s in (1, -1)] + [(x + s * w / 2, y + v) for v in Y for s in (1, -1)]; L += [bars([(a, b, z) for a, b in P], [(a, b, z + h) for a, b in P], .018, .018, (0, 1, 0), ['#a18a62'], seed + 1, 1, grain=0), bars([(x + u, y - d / 2, z + h) for u in X], [(x + u, y + d / 2, z + h) for u in X], .018, .018, Z_, ['#a18a62'], seed + 2, 1, grain=0), boards(x - w / 2, x + w / 2, y - d / 2, y + d / 2, z + .03, seed)]
    if bird:
        for i, (u, c) in enumerate(((-.17, '#a8683a'), (.15, '#e4dccb'))): b = ball((0, 0, 0), .13, 1, hx(c), 9, 6); b.p = b.p * V(1.15, .72, .85) + V(x + u, y, z + .17); n = ball((x + u + .11, y, z + .29), .055, 1, hx(c), 7, 5); t = lathe([(.05, 0), (.03, .09), (.005, .15)], 6, hx(c)); t.p = t.p @ np.array([[.6, 0, -.8], [0, 1, 0], [.8, 0, .6]]) + V(x + u - .10, y, z + .20); k = ball((x + u + .12, y, z + .345), .022, 1, hx('#b03a2c'), 5, 4); q = lathe([(.014, 0), (.001, .045)], 5, hx('#d2a044')); q.p = q.p[:, [2, 1, 0]] + V(x + u + .155, y, z + .285); [k_.normals() for k_ in (b, n, t, q)]; L += [b, n, t, k, q]
    return L
both('city_cages_1', lambda: cage(-.38, 0, 0, 4561) + cage(.38, .04, 0, 4562) + cage(.02, 0, .48, 4563), .05, None)
def jar(x, y, h, w, seed, c): s = lathe([(w * .35, 0), (w * .8, h * .22), (w, h * .5), (w * .85, h * .74), (w * .42, h * .88), (w * .40, h * .94), (w * .52, h), (w * .38, h * .98), (w * .32, h * .88), (.001, h * .86)], 14 if not far_() else 7, hx(c)); s.c = np.clip(s.c * (.8 + .4 * noise(s.p[:, 0] * 8 + seed, s.p[:, 1] * 8, s.p[:, 2] * 5))[:, None], 0, 1); s.p = s.p + V(x, y, 0); return s
both('city_jars_1', lambda: [jar(x, y, h, w, i, c) for i, (x, y, h, w, c) in enumerate(((0, 0, .92, .27, '#a9714b'), (.58, .06, .80, .24, '#bb8b5e'), (.28, -.48, .62, .21, '#8f7b63'), (-.46, -.22, .52, .19, '#b0774c'), (-.40, .30, .72, .22, '#9b6a48')))], .05, None)
def crate(x, y, z, a, k, seed):
    c, e = math.cos(a), math.sin(a); w, d, h = .78 * k, .56 * k, .54 * k; T = lambda P: [(x + u * c - v * e, y + u * e + v * c, z + q) for u, v, q in P]; L = [bars(T([(-w / 2, s * d / 2, h * q) for s in (1, -1) for q in (.17, .5, .83)]), T([(w / 2, s * d / 2, h * q) for s in (1, -1) for q in (.17, .5, .83)]), h / 3 - .012, .03, V(-e, c, 0), OAKG, seed, 2, grain=2), bars(T([(s * w / 2, -d / 2, h * q) for s in (1, -1) for q in (.17, .5, .83)]), T([(s * w / 2, d / 2, h * q) for s in (1, -1) for q in (.17, .5, .83)]), h / 3 - .012, .03, V(c, e, 0), OAKG, seed + 1, 2, grain=2), bars(T([(-w / 2, d * (q - .5), h) for q in (.17, .5, .83)]), T([(w / 2, d * (q - .5), h) for q in (.17, .5, .83)]), d / 3 - .012, .03, Z_, OAKG, seed + 2, 2, grain=2), bars(T([(sx * (w / 2 - .03), sy * (d / 2 + .02), 0) for sx in (1, -1) for sy in (1, -1)]), T([(sx * (w / 2 - .03), sy * (d / 2 + .02), h + .015) for sx in (1, -1) for sy in (1, -1)]), .07, .03, V(-e, c, 0), OAKG, seed + 3, 1, grain=0)]; return L
both('city_crates_1', lambda: [q for i, (x, y, z, a, k) in enumerate(((-.42, 0, 0, 0, 1), (.45, .03, 0, .08, 1), (-.02, .02, .55, .3, .92), (.2, -.72, 0, .5, .8))) for q in crate(x, y, z, a, k, 4571 + i)], .06, None)
# --- a trough of stone with water, a lamp post, a bench of stone, a hitching rail
def trough(seed): W = lambda u, z, h: np.stack(np.broadcast_arrays(np.asarray(u, float), -np.asarray(h, float), np.asarray(z, float)), -1); L = [block(W, -1.1, 1.1, -.42, .42, -.1, .56, seed, 'fblr', big=2.0, warp=0, nick=.4, weather=worn(-.1, .6, .6, .5, seed))] + [cope(W, -1.12, 1.12, s * .35 - .08, s * .35 + .08, .55, seed + s, .07, .015, 3) for s in (1, -1)] + [cope(W, s * 1.03 - .09, s * 1.03 + .09, -.42, .42, .55, seed + 4 + s, .07, .015, 1) for s in (1, -1)]; q = net(UP_(.53), -.96, .96, -.29, .29, .16 if not far_() else 1); q.c = hx('#5f8a90') * (.85 + .35 * noise(q.p[:, 0] * 5, q.p[:, 1] * 5))[:, None]; return L + [q]
both('city_trough_1', lambda: trough(4601), .07, None); told('city_trough_1', 'trough', lambda r: r.wall(-1.1, 0, 1.1, 0, .44, 0, .64))
both('city_lampPost_1', lambda: [bar((0, 0, -.5), (0, 0, 2.7), .13, .13, (0, 1, 0), OAKG, 4611, 5, ch=.03), bar((0, .1, 2.55), (0, -.62, 2.62), .08, .08, Z_, OAKG, 4612, 3), bar((0, 0, 2.15), (0, -.36, 2.56), .06, .06, (1, 0, 0), OAKG, 4613, 2), cord([V(0, -.52, 2.58), V(0, -.52, 2.42)], .008), *shift([lathe([(.10, 0), (.11, .02), (.09, .03)], 8, hx('#4b4643')), lathe([(.085, .03), (.09, .13), (.085, .22)], 8, hx('#e8c878')), lathe([(.12, .22), (.06, .30), (.02, .33), (.001, .34)], 8, hx('#4b4643'))], V(0, -.52, 2.08))], .05, None); told('city_lampPost_1', 'lamp', lambda r: (r.wall(-.01, 0, .01, 0, .09, 0, 2.7), r.put('lamps', 0, -.52, 2.2, 0)))
both('city_benchStone_1', lambda: (lambda W: [cope(W, -.95, .95, -.22, .22, .38, 4621, .10, .02, 1), *[block(W, x - .11, x + .11, -.19, .19, -.15, .39, 4622 + i, 'fblr', big=1.4, warp=0, nick=.2) for i, x in enumerate((-.62, .62))]])(lambda u, z, h: np.stack(np.broadcast_arrays(np.asarray(u, float), -np.asarray(h, float), np.asarray(z, float)), -1)), .05, None); told('city_benchStone_1', 'bench', lambda r: (r.put('seats', -.4, 0, 0, 0), r.put('seats', .4, 0, 0, 0), r.wall(-.9, 0, .9, 0, .2, 0, .48)))
both('city_rail_1', lambda: [bars([(x, 0, -.4) for x in (-1.2, 1.2)], [(x, 0, 1.02) for x in (-1.2, 1.2)], .13, .13, (0, 1, 0), OAKG, 4631, 3), log((-1.4, 0, 1.0), (1.4, 0, 1.0), .055, .05, '#84705a', 4632, 8, 5)], .05, None)
O.save()

"""blender -b --factory-startup -P tools/sculpt/city_yard.py -- <work>/city_yard [names] : what stands in the town's workshops and yards: a kiln, vats, cloths drying, pots, an oven; wattle and board
fences with their gates, kitchen plots, wood stacks. Fences run along x, 4 m from -2 to 2, and hang on each other's posts."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from city_house import *
OAKG = ['#8d7f6c', '#7f7261', '#998b77', '#736757']          # what stands out in a yard is grey with weather; city_house.py's own OAKG is a house's brown
from lines import *
RED, YEL, BLU, WHT, GRN = '#a34a35', '#cfa647', '#4a6f92', '#e2d8bd', '#6d7f4a'
def leaves(R, n, c, r_, size, col, slim=.72, droop=.15, inner=.55):
    """a small plant: leaves turned out from its middle, darker within"""
    d = unit(R.normal(0, 1, (n, 3))); d[:, 2] = np.abs(d[:, 2]) * 1.15 - .22; q = np.array(c, float) + d * np.array(r_) * R.uniform(inner, 1.06, (n, 1)); N = unit(d * V(1, 1, .7) + V(0, 0, .55)); D = unit(np.cross(d, unit(R.normal(0, 1, (n, 3)))) * .8 + d * .7 + V(0, 0, -droop)); k = size * R.uniform(.7, 1.25, n); return cards(q, D, N, k * slim, k * 1.25, np.clip(hx(col) * (.62 + .5 * np.clip(N[:, 2:], 0, 1)) * R.uniform(.9, 1.1, (n, 1)), 0, 1), .3, .2, 1.08)
def lt(prof, n, c, at_=(0, 0, 0), rough=.0, seed=0, tone=.25):
    s = lathe(prof, n if not far_() else max(6, n // 2), hx(c)); k = noise(s.p[:, 0] * 5 + seed, s.p[:, 1] * 5, s.p[:, 2] * 5); s.p[:, :2] *= (1 + rough * (k - .5))[:, None]; s.normals(); s.c = np.clip(s.c * (1 - tone / 2 + tone * k)[:, None], 0, 1); s.p = s.p + np.array(at_, float); return s
def lid(x, y, z, r_, c, n=14): t = np.arange(n) / n * 6.2832; s = Skin(np.concatenate([[(x, y, z)], np.stack([x + np.cos(t) * r_, y + np.sin(t) * r_, t * 0 + z], 1)]), [(0, i + 1, (i + 1) % n + 1) for i in range(n)]); s.n = np.tile(Z_, (n + 1, 1)); s.c = np.concatenate([[hx(c) * 1.1], np.tile(hx(c) * .9, (n, 1))]); return s
def tub(x, y, r_, h, c, seed, full=.86, wood='#8c7352', hoops=2):
    n = max(10, int(r_ * 26)) if not far_() else max(8, int(r_ * 14)); w = [wood, '#7d6547', '#9a7f5a']; L = shift([staved([(r_ * 1.05, 0), (r_ * 1.0, h)], n, w, seed, inside=[(r_ * .90, h), (r_ * .92, .06)], joints=not far_()), lt([(r_ * 1.0, h), (r_ * .90, h)], n, wood), lid(0, 0, .06, r_ * .93, '#5e4c36')], V(x, y, 0))
    if not far_(): L += [q for q in (slivers(L[0], int(60 * r_ * h) + 20, lambda p, N: Z_, (.06, .22), (.003, .006), seed=seed),) if q is not None]
    for i in range(hoops): z = h * (.22 + .56 * i / max(1, hoops - 1)); L.append(lt([(r_ * 1.04, z - .03), (r_ * 1.07, z - .02), (r_ * 1.065, z + .02), (r_ * 1.03, z + .03)] if not far_() else [(r_ * 1.075, z - .035), (r_ * 1.07, z + .035)], n if not far_() else 32, '#5c4a38', (x, y, 0)))
    if c: L.append(lid(x, y, h * full, r_ * .93, c))
    return L
def pot(x, y, z, h, w, seed, c='#a06a48'): return lt([(w * .5, 0), (w * .92, h * .28), (w, h * .5), (w * .72, h * .8), (w * .56, h * .88), (w * .68, h), (w * .55, h * .97), (w * .45, h * .85)], 11, c, (x, y, z), .02, seed)
def clayed(s, n, seed): return [q for q in (slivers(s, n, lambda p, N: np.cross(Z_, N) + V(0, 0, .25), (.10, .34), (.005, .014), (.74, .88), seed, light=.45), slivers(s, n // 5, lambda p, N: np.cross(Z_, N) * .3 + Z_, (.14, .40), (.004, .008), (.42, .58), seed + 1)) if q is not None] if not far_() else []          # the strokes of the hand that laid the clay, and where it dried apart
def kiln(seed):
    m = lambda a, z: .10 * (noise(np.cos(a) * 2 + 3, np.sin(a) * 2, z * 2) - .5); s = lathe([(.98, -.1), (.97, .3), (.90, .7), (.74, 1.1), (.50, 1.42), (.30, 1.55), (.24, 1.62), (.20, 1.55), (.18, 1.3)], 26 if not far_() else 9, hx('#a57e59'), bump=m); k = noise(s.p[:, 0] * 4, s.p[:, 1] * 4, s.p[:, 2] * 4); s.c = np.clip(s.c * (.75 + .5 * k)[:, None] * (1 - .55 * ss(1.35, 1.62, s.p[:, 2]))[:, None], 0, 1); L = [s] + clayed(s, 260, seed)
    F = PL_(-.80); o = Hole(0, .5, .02, .26); L.append(block(lambda u, z, h: np.stack(np.broadcast_arrays(np.asarray(u, float), -.70 - np.asarray(h, float), np.asarray(z, float)), -1), -.46, .46, 0, .42, -.1, .72, seed, 'flrt', holes=(o,), big=.7, warp=0)); L.append(dark(PL_(-1.12), -.25, .25, 0, .50, .012, '#1f1714')); L.append(lid(0, -1.45, .02, .42, '#3b332c'))
    if not far_(): R = rs(seed); L += [cobble((math.cos(a) * 1.08, math.sin(a) * 1.08, .04), .16) for a in np.arange(14) * .449 if abs(a - 4.71) > .5]; L += [pot(1.35, -.4 + i * .42, 0, .34, .15, i, ('#a06a48', '#8f7d66', '#b1805a')[i]) for i in range(3)]
    return L
both('city_kiln_1', lambda: kiln(1801), .06, None)
def potshelf(seed, n):
    R = rs(seed); L = [bars([(x, y, 0) for x in (-.95, .95) for y in (-.2, .2)], [(x, y, 1.75) for x in (-.95, .95) for y in (-.2, .2)], .07, .07, (1, 0, 0), OAKG, seed, 2, grain=0), bars([(-1.0, y, z) for z in (.35, .85, 1.35) for y in (-.12, .12)], [(1.0, y, z) for z in (.35, .85, 1.35) for y in (-.12, .12)], .235, .04, Z_, OAKG, seed + 1, 3)]
    for z in (.37, .87, 1.37):
        x = -.82
        while x < .85: w = R.uniform(.07, .14); h = w * R.uniform(1.6, 3.0); L.append(pot(x + w, R.uniform(-.06, .06), z, min(h, .36), w, int(R.randint(999)), ('#a06a48', '#8d7a62', '#b98a5e', '#6e6257', '#c49a6a')[R.randint(5)])); x += w * 2 + R.uniform(.02, .08)
    return L
both('city_pots_1', lambda: potshelf(1811, 1), .05, None); both('city_pots_2', lambda: potshelf(1823, 2), .05, None)
both('city_wheel_1', lambda: [lt([(.42, .08), (.42, .16), (.05, .17)], 18, '#7d6a52'), lt([(.05, .1), (.05, .62)], 8, '#6b5843'), lt([(.20, .60), (.24, .62), (.24, .66), (.02, .67)], 16, '#8c7657'), pot(0, 0, .67, .24, .12, 5, '#8a7663'), bars([(-.5, .30, 0), (.5, .30, 0)], [(-.5, .30, .45), (.5, .30, .45)], .08, .10, (0, 1, 0), OAKG, 3, 2), bar((-.6, .32, .47), (.6, .32, .47), .30, .05, Z_, OAKG, 4)], .05, None)
both('city_vats_1', lambda: tub(-1.05, 0, .58, .82, '#8e3326', 1831) + tub(.25, .15, .62, .80, '#2f5474', 1832) + tub(1.45, -.1, .52, .84, '#c39a35', 1833) + [bar((-1.3, -.2, 1.0), (-.7, .3, .70), .05, .05, Z_, OAKG, 3), log((.1, -.2, 1.35), (.45, .4, .5), .025, .025, '#7a664d', 5, 6, 2)], .06, None)
both('city_tub_1', lambda: tub(0, 0, .78, .74, '#7fa3a6', 1841, .82, '#9a8059'), .06, None)
def skeins(seed):
    L = [bars([(-.9, 0, 0), (.9, 0, 0)], [(-.9, 0, 1.75), (.9, 0, 1.75)], .08, .08, (0, 1, 0), OAKG, seed, 2), bars([(-1.0, 0, 1.70), (-1.0, 0, 1.0)], [(1.0, 0, 1.70), (1.0, 0, 1.0)], .06, .06, Z_, OAKG, seed + 1, 3), bars([(x, -.3, .03) for x in (-.9, .9)], [(x, .3, .03) for x in (-.9, .9)], .08, .06, Z_, OAKG, seed + 2, 1)]
    for j, z in enumerate((1.70, 1.0)):
        for i, x in enumerate(np.linspace(-.72, .72, 7)): c = (RED, YEL, BLU, WHT, GRN, '#b9703f', '#74556b')[(i * 3 + j * 2) % 7]; t = np.linspace(0, 1, 7); s = tube([V(x, -.045, z + .02)] + [V(x + .02 * math.sin(q * 5 + i), -.05 - .02 * math.sin(q * 3), z - .56 * q) for q in t[1:]], .05 * np.array([1, 1, 1.05, 1.1, 1.15, 1.1, .5]), 7); s.normals(); s.c = np.clip(np.tile(hx(c), (len(s.p), 1)) * (.7 + .55 * noise(s.p[:, 0] * 50, s.p[:, 1] * 50, s.p[:, 2] * 3))[:, None], 0, 1); L.append(s)
    return L
both('city_skeins_1', lambda: skeins(1851), .05, None)
def hung(x0, x1, z, drop, c, seed, y=0.0, stripe=None, fold=None):
    """a cloth laid over a line or a pole, hanging in soft folds: woven, so its threads are seen, unevenly dyed, with a border whose edges are sharp (two rows of points close together at each) and a seam at its foot. fold: the two halves of one cloth fall in the same folds, or the one comes through the other"""
    e = .0014; B = [(.775, .850), (.872, .888)] if stripe else []; W = x1 - x0; near = not far_(); rows = [(v, None) for v in np.linspace(0, 1, max(8, int(drop * 9)) if near else 2)]; rows = [q for q in rows if not any(a - .012 < q[0] < b + .012 for a, b in B)]
    for a, b in B if near else B[:1]: rows += [(a - e, 0), (a + e, 1), (b - e, 1), (b + e, 0)]
    if near: rows = [q for q in rows if not .955 < q[0] < 1] + [(.970 - e, 0), (.970 + e, 2), (.978 - e, 2), (.978 + e, 0)]
    rows.sort(); V_ = np.array([q[0] for q in rows]); K = np.array([q[1] or 0 for q in rows]); n = max(7, int(W * 15)) if near else 3; u, v = np.meshgrid(np.linspace(0, 1, n), V_, indexing='ij'); f = rs(fold or seed).uniform(0, 6, 5)
    X = lerp(x0, x1, u) + .03 * np.sin(v * 3 + f[0]) * v; a = u * W * 7 + f[1] + v * .8; b = u * W * 17 + f[3] + 1.3 * np.sin(v * 2 + f[4]); Y = y + .055 * np.sin(a) * (.25 + v) + .016 * np.sin(b) * (.15 + v) * near + .05 * v * np.sin(f[2] + u * 3); P = np.stack([X, Y, z - drop * v * (1 + .03 * np.sin(u * 9 + f[0])) + .03], -1)
    C = np.where((K == 1)[None, :, None], hx(stripe or c), hx(c)) * np.where(K == 2, .66, 1.0)[None, :, None]; C = C * (.86 + .15 * (.5 + .5 * np.cos(a)) + .09 * np.cos(b) * v + .16 * (noise(X * 5 + seed, v * drop * 5) - .5) + .10 * (noise(X * 60 + seed, v * drop * 3) - .5))[..., None] * (1.05 - .12 * v)[..., None]; s = sheet(P, np.clip(C, 0, 1).reshape(-1, 3), .008)
    if not near: return s
    k = W * drop * 2; return join([s] + [q for q in (slivers(s, int(k * 95), lambda p, N: V(1, 0, 0) + N * 0, (.05, .20), (.0026, .0050), (.80, .92), seed + 1, light=.45, lift=.0022, bright=(1.06, 1.18)), slivers(s, int(k * 65), lambda p, N: V(0, 0, 1) + N * 0, (.06, .26), (.0026, .0048), (.80, .92), seed + 2, (lambda p, N: (lambda v: (v < .775 - .14 / drop) | (v > .888 + .14 / drop))((z + .03 - p[:, 2]) / drop)) if stripe else None, light=.45, lift=.0022, bright=(1.06, 1.18))) if q is not None])
def cloths(seed, cs, wide=4.2):
    X = (-wide / 2, wide / 2); L = [bars([(x, 0, -.3) for x in X], [(x, 0, 2.35) for x in X], .11, .11, (0, 1, 0), OAKG, seed, 3), log((-wide / 2 - .25, 0, 2.38), (wide / 2 + .25, 0, 2.36), .045, .04, '#8a7558', seed, 7, 5), bars([(x, y, -.1) for x in X for y in (-.55, .55)], [(x, y * .05, 1.5) for x in X for y in (-.55, .55)], .08, .08, (1, 0, 0), OAKG, seed + 1, 2)]; w = (wide - .3) / len(cs)
    for i, c in enumerate(cs): a = -wide / 2 + .15 + i * w; d = 1.65 + .22 * math.sin(seed + i * 2.2); L += [hung(a + .05, a + w - .05, 2.40, d, c, seed + i, -.06, None if i % 2 else WHT, seed + i), hung(a + .05, a + w - .05, 2.40, d * .72, c, seed + 40 + i, .06, fold=seed + i)]
    return L
both('city_cloths_1', lambda: cloths(1861, (RED, YEL, BLU)), .06, None); both('city_cloths_2', lambda: cloths(1867, (BLU, WHT, '#b9703f', GRN), 4.6), .06, None)
def staves(seed):
    R = rs(seed); n = 18; t = (np.arange(n) + .5) / n * 6.2832; A = [(.9 + math.cos(a) * .27, math.sin(a) * .27, .02) for a in t]; B = [(.9 + math.cos(a) * .40, math.sin(a) * .40, .88) for a in t]; L = [bars([a], [b], .10, .022, unit(V(a[0] - .9, a[1], 0)), ['#b0936a'], seed + i, 2, grain=0) for i, (a, b) in enumerate(zip(A, B))]; L.append(lt([(.31, .24), (.33, .25), (.33, .30), (.31, .31)], 18, '#5c4a38', (.9, 0, 0)))
    L += [bar((-.95, 0, .52), (.35, 0, .46), .26, .07, Z_, OAKG, seed), bars([(-.8, y, 0) for y in (-.2, .2)] + [(.2, y, 0) for y in (-.2, .2)], [(-.8, y * .4, .5) for y in (-.2, .2)] + [(.2, y * .4, .46) for y in (-.2, .2)], .06, .06, (1, 0, 0), OAKG, seed + 1, 1, grain=0), bar((-.75, 0, .64), (-.15, 0, .80), .16, .03, Z_, ['#b0936a'], seed + 2)]          # his shaving horse
    L += [bars([(R.uniform(-.9, .2), .55 + R.uniform(0, .5), .03 + .03 * (i % 4))], [(R.uniform(.2, .6), .55 + R.uniform(0, .5), .03 + .03 * (i % 4))], .10, .025, Z_, ['#b0936a', '#a5875e'], seed + 9 + i, 2, grain=0) for i in range(12)]; m = 90; L.append(straws(np.stack([R.normal(-.3, .4, m), R.normal(0, .35, m), np.full(m, .015)], 1), np.stack([R.normal(0, 1, m), R.normal(0, 1, m), R.uniform(0, .5, m)], 1), R.normal(0, 1, (m, 3)) + V(0, 0, 2), R.uniform(.05, .12, m), .022, seed, ['#c9b184'], (.85, 1.15))) if not far_() else None; return L
both('city_staves_1', lambda: staves(1871), .05, None)
def benchof(seed, stuff): return [bars([(-.8, y, .80) for y in (-.14, .14)], [(.8, y, .80) for y in (-.14, .14)], .27, .06, Z_, OAKG, seed, 4), bars([(x, y, 0) for x in (-.65, .65) for y in (-.22, .22)], [(x, y * .7, .78) for x in (-.65, .65) for y in (-.22, .22)], .08, .08, (1, 0, 0), OAKG, seed + 1, 2)] + stuff
def shoe(x, y, z, a, c): s = ball((0, 0, 0), .5, 2, hx(c), 9, 6); s = lt([(.001, 0), (.045, .0), (.047, .03), (.038, .07), (.040, .11), (.030, .108), (.02, .05)], 9, c); s.p[:, 0] = s.p[:, 0] * 1.0 - .11 * ss(.09, .0, s.p[:, 2]) * (s.p[:, 0] < 0) - .04; s.normals(); M = np.array([[math.cos(a), math.sin(a), 0], [-math.sin(a), math.cos(a), 0], [0, 0, 1.0]]); s.p = s.p @ M + V(x, y, z); s.n = s.n @ M; return s
both('city_shoes_1', lambda: benchof(1881, [shoe(-.62 + i * .24, -.05 + .1 * (i % 2), .83, 1.4 + .2 * i, ('#7a4a30', '#8f5f3c', '#5a3b2a', '#9a6b3f', '#6d4330')[i % 5]) for i in range(6)] + [bar((-.9, .24, 1.75), (.9, .24, 1.75), .05, .05, Z_, OAKG, 7), bars([(-.75, .24, 0), (.75, .24, 0)], [(-.75, .24, 1.8), (.75, .24, 1.8)], .06, .06, (0, 1, 0), OAKG, 8, 2)] + [hung(x, x + .42, 1.76, .75, c, 5 + i, .24) for i, (x, c) in enumerate(((-.7, '#8a5a3a'), (-.2, '#a67a4e'), (.3, '#6b4530')))]), .04, None)
def comb(x, y, z, a): c, s_ = math.cos(a), math.sin(a); return bar((x - .07 * c, y - .07 * s_, z), (x + .07 * c, y + .07 * s_, z), .05, .012, Z_, ['#d9c9a2'], 3, 2, grain=0)
both('city_combs_1', lambda: benchof(1891, [comb(-.6 + i * .19, -.10 + .13 * (i % 2), .845, i * 1.1) for i in range(7)] + [log((.2, .16, .86), (.65, .1, .90), .022, .008, '#b9a27c', 3, 6, 5), log((.3, .2, .86), (.5, -.12, .95), .018, .006, '#b9a27c', 5, 6, 5), log((.0, .15, .86), (.3, .2, .87), .03, .03, '#8c7355', 9, 7, 2), lt([(.1, .83), (.13, .84), (.14, .92), (.12, .90), (.02, .85)], 12, '#8c7355', (-.35, .16, 0))]), .04, None)
def oven(seed):
    L = [block(lambda u, z, h: np.stack(np.broadcast_arrays(np.asarray(u, float), -np.asarray(h, float), np.asarray(z, float)), -1), -.95, .95, -.9, .9, -.1, .78, seed, 'fblrt', big=1.0, warp=0, nick=.2)]; m = lambda a, z: .06 * (noise(np.cos(a) * 2 + 3, np.sin(a) * 2, z * 2) - .5); s = lathe([(.86, .78), (.85, 1.0), (.74, 1.3), (.48, 1.52), (.02, 1.6)], 24 if not far_() else 9, hx('#c1a37a'), bump=m); s.c = np.clip(s.c * (.8 + .35 * noise(s.p[:, 0] * 4, s.p[:, 1] * 4, s.p[:, 2] * 4))[:, None], 0, 1); L += [s] + clayed(s, 190, seed)
    o = Hole(0, .52, .80, .98); F = PL_(-.80); L += [arch(F, o, seed + 1, .16, out_=(.04, .07)), dark(F, -.26, .26, .80, 1.22, .015, '#251a14'), bar((.7, -1.2, .0), (.85, -1.0, 1.9), .04, .04, (0, 1, 0), OAKG, seed)]; L.append(bar((.85, -1.0, 1.7), (.88, -.96, 2.1), .22, .02, (0, 1, 0), OAKG, seed + 2)); return L
both('city_oven_1', lambda: oven(1901), .05, None)
def loaf(x, y, z, r_, seed, c='#b9803f'): s = lathe([(r_ * .9, 0), (r_, r_ * .22), (r_ * .8, r_ * .5), (r_ * .4, r_ * .64), (.002, r_ * .66)], 12 if not far_() else 6, hx(c)); s.c = np.clip(lerp(s.c * .8, hx('#dcb173'), (ss(.3, .8, noise(s.p[:, 0] * 30 + seed, s.p[:, 1] * 30)) * .6)[:, None]), 0, 1); s.p = s.p + V(x, y, z); return s
both('city_loaves_1', lambda: [loaf(-.8 + i * .27 + .05 * (j % 2), -.12 + j * .23, 0, .115 + .012 * ((i + j) % 3), i * 3 + j) for i in range(7) for j in range(2)] + [loaf(-.65 + i * .27, 0, .07, .11, 40 + i, '#a8713a') for i in range(5)], .04, None)
def woodstack(seed, wide=2.6, high=1.35):
    R = rs(seed); L = [bars([(x, 0, -.2) for x in (-wide / 2 - .06, wide / 2 + .06)], [(x, 0, high + .25) for x in (-wide / 2 - .06, wide / 2 + .06)], .10, .10, (0, 1, 0), OAKG, seed, 2)]; r_ = .075 if not far_() else .16; nx = int(wide / (r_ * 2.05)); k = 0
    for j in range(int(high / (r_ * 1.8))):
        for i in range(nx - j % 2): x = -wide / 2 + r_ + (i + .5 * (j % 2)) * r_ * 2.05; q = r_ * R.uniform(.82, 1.05); d = R.uniform(-.03, .03); L.append(log((x, -.24 + d, r_ + j * r_ * 1.78), (x + R.uniform(-.01, .01), .24 + d, r_ + j * r_ * 1.78), q, q, ('#7d6549', '#8c7252', '#a5947c')[R.randint(3)], int(R.randint(9999)), 6, 1)); k += 1
    return L
both('city_woodStack_1', lambda: woodstack(1911), .05, None)
# --- fences
def wattle(seed, wide=4.0, high=1.25):
    R = rs(seed); n = int(wide / .42); X = np.linspace(-wide / 2, wide / 2, n + 1); L = [log((x, 0, -.35), (x + R.uniform(-.03, .03), R.uniform(-.03, .03), high + R.uniform(.02, .16)), .036, .028, ('#7b6448', '#6e5a42')[i % 2], seed + i, 6, 3) for i, x in enumerate(X)]; rows = int(high / (.055 if not far_() else .16)); w = wide / n
    for j in range(rows):
        z = .05 + (j + .5) * (high - .06) / rows; m = n * (4 if not far_() else 2) + 1; t = np.linspace(-wide / 2, wide / 2, m); a = (t + wide / 2) / w * math.pi; y = .045 * np.cos(a) * (1 if j % 2 else -1) + R.normal(0, .003, m); s = tube(np.stack([t, y, z + R.normal(0, .006, m) + .012 * np.sin(t * 2 + j)], 1), np.full(m, .022 if not far_() else .05) * R.uniform(.8, 1.15), 5 if not far_() else 3); s.normals(); s.c = np.clip(np.tile(hx(('#8d7552', '#9b8460', '#7f6a4b', '#a48c66')[R.randint(4)]), (len(s.p), 1)) * (.8 + .4 * noise(s.p[:, 0] * 3 + j, s.p[:, 2] * 9))[:, None], 0, 1); L.append(s)
    return L
both('city_wattle_1', lambda: wattle(1921), .06, None); both('city_wattle_2', lambda: wattle(1927, 4.0, 1.5), .06, None); both('city_wattleHalf_1', lambda: wattle(1931, 2.0), .06, None)
def palings(seed, wide=4.0, high=1.75, wood='brown'):
    R = rs(seed); n = int(wide / .19); A = -wide / 2 + (np.arange(n) + .5) * wide / n; L = [bars([(x, .09, -.4) for x in (-wide / 2, 0, wide / 2)], [(x, .09, high - .1) for x in (-wide / 2, 0, wide / 2)], .13, .13, (0, -1, 0), TIMB[wood], seed, 3), bars([(-wide / 2, .03, z) for z in (.4, high - .4)], [(wide / 2, .03, z) for z in (.4, high - .4)], .11, .07, (0, -1, 0), TIMB[wood], seed + 1, 5), bars([(x, -.02, -.05) for x in A], [(x, -.02, high + .1 * math.sin(i * 2.4) * .5) for i, x in enumerate(A)], wide / n - .012, .035, (0, -1, 0), TIMB[wood], seed + 2, 3, grain=3)]; return L
both('city_palings_1', lambda: palings(1941), .07, None); both('city_palings_2', lambda: palings(1943, wood='red', high=1.65), .07, None); both('city_palingsHalf_1', lambda: palings(1947, 2.0), .07, None)
def yardgate(seed):          # a gate into a yard under its own small roof, wide enough for a cart, its leaves open
    L = [bars([(s * 1.65, y, -.4) for s in (1, -1) for y in (-.35, .35)], [(s * 1.65, y, 2.95) for s in (1, -1) for y in (-.35, .35)], .22, .22, (0, -1, 0), TIMB['dark'], seed, 5, ch=.04), bars([(-1.9, y, 2.95) for y in (-.35, .35)], [(1.9, y, 2.95) for y in (-.35, .35)], .24, .24, (0, -1, 0), TIMB['dark'], seed + 1, 6), bars([(s * 1.65, -.35, 2.2) for s in (1, -1)], [(s * 1.05, -.35, 2.85) for s in (1, -1)], .13, .14, (0, -1, 0), TIMB['dark'], seed + 2, 2)]
    L += [q for q in turned([k for k in roof(.72, -2.1, 2.1, 3.05, .78, seed + 3, 'shake', .32, 'dark', inside=True, heads='horse', size=.6, horns=False, moss=.5) if k is not None])]
    for s in (1, -1): q = freeleaf(1.5, 2.3, seed + 5 + s, PAINT['red'])[0]; M = np.array([[math.cos(1.25), math.sin(1.25), 0], [-math.sin(1.25), math.cos(1.25), 0], [0, 0, 1.0]]) if s < 0 else None; a = 1.25; q.normals() if q.n is None else 0; x, y = q.p[:, 0].copy(), q.p[:, 1].copy(); nx, ny = q.n[:, 0].copy(), q.n[:, 1].copy(); c, e = math.cos(a), math.sin(a); q.p[:, 0], q.p[:, 1] = -1.55 + x * c - y * e, .25 + x * e + y * c; q.n[:, 0], q.n[:, 1] = nx * c - ny * e, nx * e + ny * c; L.append(q if s < 0 else mirrored(q))
    return L
def mirrored(q): q.p[:, 0] *= -1; q.n[:, 0] *= -1; q.f = q.f[:, ::-1]; return q
both('city_yardGate_1', lambda: yardgate(1951), .08, None)
if want('city_yardGate_1'): r = Row('city_yardGate_1'); r.update(kind='yardgate', foot=dict(x0=-1.9, x1=1.9, z0=-.6, z1=.6), way=dict(w=3.1, h=2.8)); [r.wall(s * 1.65, -.42, s * 1.65, .42, .13, -.4, 3.0) for s in (1, -1)]; [r.wall(s * 1.55, .25, s * 1.08, 1.68, .05, 0, 2.3) for s in (1, -1)]; keep(r)
# --- kitchen plots, 2.4 by 3.6: earth raised between boards, rows of what is eaten
def plot(seed, kind):
    R = rs(seed); a, b = 1.2, 1.8; L = [bars([(-a, s * b, .06) for s in (1, -1)] + [(s * a, -b, .06) for s in (1, -1)], [(a, s * b, .06) for s in (1, -1)] + [(s * a, b, .06) for s in (1, -1)], .24, .05, (0, 0, 1) if False else np.array([0, 1, 0.]), OAKG, seed, 3)] if False else [bar((-a, s * b, .06), (a, s * b, .06), .24, .05, (0, 1, 0), OAKG, seed + s, 3) for s in (1, -1)] + [bar((s * a, -b, .06), (s * a, b, .06), .24, .05, (1, 0, 0), OAKG, seed + 4 + s, 4) for s in (1, -1)]
    q = net(UP_(.10), -a, a, -b, b, .10 if not far_() else .6); x, y = q.p[:, 0], q.p[:, 1]; q.p[:, 2] += .05 * np.cos((x / .4) * math.pi) ** 2 + .02 * noise(x * 9, y * 9); q.normals(); q.c = hx('#6a5038') * (.7 + .55 * noise(x * 7, y * 7) + .15 * np.cos((x / .4) * math.pi))[:, None]; L.append(q); cols = (-.8, -.4, 0, .4, .8)
    for i, x in enumerate(cols):
        k = ('cabbage', 'onion', 'bean', 'herb')[(kind + (i // 2)) % 4]
        if k == 'bean': L += [log((x + d, y, .1), (x + d * .1, y, 1.55), .014, .010, '#8a7455', seed, 5, 2) for y in np.arange(-1.5, 1.6, .5) for d in (-.12, .12)] if not far_() else []
        for y in np.arange(-1.55, 1.6, dict(cabbage=.42, onion=.20, bean=.34, herb=.3)[k] * (1 if not far_() else 2)):
            y = y + R.uniform(-.04, .04); z = .15
            if k == 'cabbage': L.append(leaves(R, 20 if not far_() else 6, (x, y, z + .06), (.17, .17, .13), .13 if not far_() else .2, '#a3ba7a', slim=.95)); L.append(ball((x, y, z + .06), .075, 1, hx('#b3c48a'), 7, 5) if not far_() else None)
            if k == 'onion' and not far_(): m = 5; L.append(straws(np.tile((x, y, z), (m, 1)), np.stack([R.normal(0, .3, m), R.normal(0, .3, m), np.ones(m)], 1), R.normal(0, 1, (m, 3)), R.uniform(.20, .34, m), .016, int(R.randint(999)), ['#7f9b52'], (.85, 1.2)))
            if k == 'bean': L.append(leaves(R, 26 if not far_() else 6, (x, y, .75), (.14, .16, .62), .10 if not far_() else .26, '#7f9f4f'))
            if k == 'herb': L.append(leaves(R, 24 if not far_() else 6, (x, y, z + .08), (.13, .14, .14), .06 if not far_() else .2, '#8dab60'))
    return [k for k in L if k is not None]
for i in range(3): both('city_plot_%d' % (i + 1), lambda: plot(1961 + i * 7, i), .06, None)
O.save()

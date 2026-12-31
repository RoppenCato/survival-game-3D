"""blender -b --factory-startup -P tools/sculpt/city_crag.py -- <work>/city_crag [names] : the rock under a castle (Lloyd, for Angus, GD, 2026-12-31). Faces of warm limestone, in beds, split from top to bottom, with a ledge or two; they face -y,
their nought is the rock's upper edge, and they go down as far as they are high. tools/world/crag.py sets them in bands round a castle, one row under another; the ground behind them is as steep, so that nothing shows between."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
_a = sys.argv; _i = _a.index('--') + 1; NAMES = set(','.join(_a[_i + 1:]).split(',')) - {''}
import stones; from stones import *
stones.GREY, stones.PALE, stones.DEEP = hx('#9a968f'), hx('#c4bfb4'), hx('#65625f')          # between the grey of the ground's rock and the castle's stone, which was broken here
def behind(f, hw, high, y):
    """rock behind the rock: where two pillars or two pieces part low down one looked through to the green of the slope"""
    X, Y, Z = f.grid()[1:]; f.d = np.minimum(f.d, np.maximum(np.maximum(np.abs(X) - hw * .985, y + .5 * noise(X / 1.5, 3.0, Z / 2.1) - Y), np.maximum(np.maximum(Y - 2.5, Z + 1.9), -high - Z))).astype(F)
def weathered(q):
    """no moss and no soot in its colours: beds, blocks, sun and turf are laid on it as it is drawn (CRAG in game/shaders/thing.gdshaderinc), far off as near; here only what is shaded"""
    q.normals(); g = q.c.mean(1); g = np.clip(g / np.median(g), .62, 1.18)[:, None]; b = fbm(q.p[:, 0] / 3.1, q.p[:, 1] / 3.1, q.p[:, 2] / 4.4)[:, None]; c = lerp(hx('#a39d92'), hx('#b3a994'), ss(.42, .60, b)) * lerp(g, 1.0, ss(.45, .75, q.n[:, 2:3])); q.c = np.clip(c, 0, 1)
def rooted(q, high):
    """its foot drawn down into the slope: a pillar that ends in a round foot over the grass hangs in the air"""
    z = q.p[:, 2]; q.p[:, 2] = z - 2.0 * ss(-high + 1.7, -high + .3, z)
def face(seed, wide, high, bands, spur=0.0, cleft=None):
    """split from top to bottom: pillars side by side, some before the others, their heads broken off at all heights. bands: at which depths (0 to 1) the rock steps out to a ledge and is split anew; spur: how much its middle stands
    out before its ends; cleft: where along it (-1 to 1) a gully goes in"""
    def f_(f):
        X, Y, Z = f.grid()[1:]; R = np.random.RandomState(seed); hw = wide / 2; f.d[...] = np.maximum(np.maximum(np.abs(X) - hw + .7, np.abs(Y - 2.6) - 1.5), np.maximum(Z + 1.3, -high - Z)).astype(F); B = [0.0, *bands, 1.0]; out = 0.0
        for k, (a, b) in enumerate(zip(B[:-1], B[1:])):
            z1, z0 = -a * high, -min(1.0, b + .12) * high; x = -hw + R.uniform(-.1, .2)
            while x < hw - .5:
                w = min(R.choice([.9, 1.4, 2.0, 2.9], p=[.2, .3, .3, .2]) * R.uniform(.85, 1.2), hw - x + .15); u = (x + w / 2) / hw; top = z1 + (R.uniform(-1.5, -.1) if k == 0 else R.uniform(-1.3, .5)); t_ = top - z0; yy = -out + R.uniform(-.62, .50) - spur * (1 - u * u) + 1.3 * abs(u) ** 5
                if cleft is not None and abs(u - cleft) < .13: yy += 1.9; top -= .8
                M = rot(R.uniform(.02, .13), R.uniform(-.07, .07), R.uniform(-.42, .42)); o = V(x + w / 2, yy + 1.6, z0 + t_ / 2); p = [(X - o[0]) * M[0, a_] + (Y - o[1]) * M[1, a_] + (Z - o[2]) * M[2, a_] for a_ in range(3)]; d = smax(smax(np.abs(p[0]) - w * .58, np.abs(p[1]) - 1.6, .12), np.abs(p[2]) - t_ / 2, .12)
                for j in range(3): n = unit([R.uniform(-1.4, 1.4), -1.0, R.uniform(-.12, .22)]); d = smax(d, n[0] * p[0] + n[1] * p[1] + n[2] * p[2] - (abs(n[0]) * w * .5 + abs(n[1]) * 1.6 + abs(n[2]) * t_ * .5) * R.uniform(.80, .94), .07)          # its edges broken away the whole way down
                for j in range(2): n = unit([R.uniform(-.8, .8), -R.uniform(.5, 1.1), R.uniform(.7, 1.3)]); d = smax(d, n[0] * p[0] + n[1] * p[1] + n[2] * p[2] - (abs(n[0]) * w * .5 + abs(n[1]) * 1.6 + abs(n[2]) * t_ * .5) * R.uniform(.82, .97), .07)          # and its head
                z = -t_ / 2 + R.uniform(.8, 2.2)
                while z < t_ / 2 - .6: q = np.abs(p[2] - z - p[0] * R.uniform(-.12, .12)); d = d + (.13 * ss(.17, .0, q)); z += R.uniform(1.1, 3.0)          # the beds it was laid down in
                f.d = np.minimum(f.d, d).astype(F); x += w * .97
            behind(f, hw if k == 0 else hw - .2, high if k == len(B) - 2 else high * min(1.0, b + .12), .55 - out); out += R.uniform(.9, 1.4)
    return f_
def broad(seed, wide, high, lean=.0, cut=()):
    """one great sheet the rock has parted along, smooth from top to foot and a little hollow or swollen, with a thinner one before it, two or three long cracks and some blocks at one side. cut: (where at the top, where at the foot) from -1 to 1 for each crack"""
    def f_(f):
        X, Y, Z = f.grid()[1:]; R = np.random.RandomState(seed); hw = wide / 2; t = np.clip(-Z / high, 0, 1); u = X / hw
        swell = .55 * np.exp(-((u - .25) / .55) ** 2) * np.sin(np.clip(t * 1.1 + .1, 0, 1) * 3.14) + .10 * np.exp(-((u + .5) / .35) ** 2) + .5 * (fbm(X / 4.2 + seed, Z / 6.5, seed * .1) - .5)
        d = smax(smax(-(Y + swell + lean * (1 - t) - .15), Y - 2.6, .1), np.maximum(np.abs(X) - hw * (1.0 - .10 * t) + .55 * fbm(Z / 2.2 + seed, seed, 0 * Z), np.maximum(Z + .25 + 1.1 * fbm(X / 2.6, seed, 0 * X) + .5 * np.abs(u) ** 3, -high - Z)), .16)
        s = np.maximum(np.abs(u - .30 - .2 * t) - .44 + .10 * noise(Z / 1.7, seed, 0 * Z), t - 1.3) * hw; d2 = smax(-(Y + swell + lean * (1 - t) + .38), smax(s, Y - 1.5, .1), .10); d = np.minimum(d, d2)          # the sheet that has not fallen yet, down into the slope like the rest
        for a, b in cut: q = np.abs(X - hw * (a + (b - a) * t) - .35 * (noise(Z / 1.9 + seed, a * 9, 0 * Z) - .5)); d = d + .26 * ss(.20, .0, q)
        x = -hw * .98
        while x < -hw * .42:          # and at one side it has gone to pieces
            w = R.uniform(1.0, 1.9); h = high * R.uniform(.28, .62); M = rot(R.uniform(.02, .12), R.uniform(-.08, .08), R.uniform(-.5, .5)); o = V(x + w / 2, 1.0 - R.uniform(.7, 1.3), -high + h / 2); p = [(X - o[0]) * M[0, a_] + (Y - o[1]) * M[1, a_] + (Z - o[2]) * M[2, a_] for a_ in range(3)]
            q = smax(smax(np.abs(p[0]) - w * .56, np.abs(p[1]) - 1.5, .12), np.abs(p[2]) - h / 2, .12); n = unit([R.uniform(-.8, .8), -.8, 1.0]); q = smax(q, n[0] * p[0] + n[1] * p[1] + n[2] * p[2] - (abs(n[0]) * w * .5 + abs(n[1]) * 1.5 + abs(n[2]) * h * .5) * .86, .08); d = np.minimum(d, q); x += w * .95
        f.d[...] = d.astype(F); behind(f, hw * .945, high, .75)
    return f_
def scree(seed, wide, deep, n):
    """what has come down and lies at a cliff's foot: small above, larger the farther it rolled"""
    def f_(f):
        X, Y, Z = f.grid()[1:]; R = np.random.RandomState(seed); f.d[...] = f.far
        for i in range(n):
            t = R.uniform(0, 1) ** .8; x = R.normal(0, .30) * wide * (.45 + .55 * t); y = deep * (.5 - t); r = R.uniform(.20, .38) + .34 * t * R.uniform(.2, 1); M = rot(*R.uniform(-.8, .8, 3)); c = (x, y, R.uniform(-.05, .3) * r); g = np.abs(X - c[0]) < 1.2; p = [(X - c[0]) * M[0, a] + (Y - c[1]) * M[1, a] + (Z - c[2]) * M[2, a] for a in range(3)]
            b = r * R.uniform(.6, 1.0, 3); d = smax(smax(np.abs(p[0]) - b[0], np.abs(p[1]) - b[1], .06), np.abs(p[2]) - b[2], .06)
            for _ in range(3): m = unit(R.normal(size=3)); d = smax(d, m[0] * p[0] + m[1] * p[1] + m[2] * p[2] - r * R.uniform(.55, .8), .05)
            f.d = np.minimum(f.d, d).astype(F)
    return f_
O = Out(_a[_i])
def back_off(q):          # its back lies in the hill: nobody sees it
    a = q.p[q.f].mean(1); k = a[:, 1] < 1.5; q.f = q.f[k]; m = np.unique(q.f); r = np.zeros(len(q.p), int); r[m] = np.arange(len(m)); q.f = r[q.f]; q.p, q.n, q.c = q.p[m], q.n[m], q.c[m]; q.w = q.w[m] if q.w is not None else None
for i, (w, h, l, c) in enumerate([(13.0, 12.0, .25, ((-.35, -.05), (.62, .30))), (9.0, 9.0, -.10, ((.05, .45),))]):
    n = 'city_crag_%d' % (i + 5)
    if NAMES and n not in NAMES: continue
    S = max(w / 2 * .86, h / 2 * .80); L = rock('', 6451 + i * 7, (w / 2 * .86, 2.6, h / 2 * .80), c=(0, -.2, -h / 2), vox=.165 / S, planes=0, rough=.016, strata=.003, moss=0, lichen=1.5, fis=0, far=3.2, extra=broad(6451 + i * 7, w, h, l, c))
    for q in L: back_off(q); rooted(q, h); weathered(q)
    O.add(n, *L)
for i, (w, y, k) in enumerate([(7.5, 5.0, 64), (5.0, 4.0, 40)]):
    n = 'city_scree_%d' % (i + 1)
    if NAMES and n not in NAMES: continue
    L = rock('', 6481 + i * 7, (w / 2, y / 2, .8), c=(0, 0, .1), vox=.085 / (w / 2), planes=0, rough=.006, strata=0, moss=.35, lichen=1.2, fis=0, far=3.0, extra=scree(6481 + i * 7, w * .8, y * .86, k))
    for q in L:          # nor what lies under the ground
        a = q.p[q.f].mean(1); g = a[:, 2] > -.16; q.f = q.f[g]; m = np.unique(q.f); r = np.zeros(len(q.p), int); r[m] = np.arange(len(m)); q.f = r[q.f]; q.p, q.n, q.c = q.p[m], q.n[m], q.c[m]; q.w = q.w[m] if q.w is not None else None
    O.add(n, *L)
for i, (w, h, l, s, c) in enumerate([(9.0, 10.0, (.45,), .3, None), (7.0, 8.0, (.60,), 1.1, None), (10.0, 12.5, (.34, .68), .4, -.3), (5.6, 7.0, (), 1.5, None)]):
    n = 'city_crag_%d' % (i + 1)
    if NAMES and n not in NAMES: continue
    S = max(w / 2 * .86, h / 2 * .80); L = rock('', 6401 + i * 7, (w / 2 * .86, 2.6, h / 2 * .80), c=(0, -.2, -h / 2), vox=.155 / S, planes=0, rough=.022, strata=.004, moss=0, lichen=1.2, fis=0, far=3.2, extra=face(6401 + i * 7, w, h, l, s, c))
    for q in L: back_off(q); rooted(q, h); weathered(q)
    O.add(n, *L)
O.save()

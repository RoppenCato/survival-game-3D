"""KEEP=1 blender -b --factory-startup -P tools/sculpt/faces.py -- <work>/faces : what stands and hangs on the face of a wall he builds (Robin, 2026-12-30: "What if we had pieces that go well with the walls, floors etc that add depth
to them?", and "its important we have it rather "simple" and dont cause too much bloat"): three pieces, laid out by game/src/faces.gd.
  hoodA thatch, hoodB boards, hoodC a small gable, hoodD turf: a roof over a door (..0) or a window (..1), whose brackets stand clear of the door's leaf and of the shutters. y nought is the wall's middle line, z nought its foot.
  propStone, propFork: the flat stone a leaning prop stands on and the grown fork that takes the beam's end; the rest of it is a round timber (roundwood.py).
  hungPeg, hungAntlers, hungNet, hungFish: y nought is the wall's face, z nought the middle of the thing. The shields are shields2.py's.
x along the wall, z up, the outside toward -y. Brought in by tools/sculpt/one.sh."""
import sys, os, math; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
_a = sys.argv[sys.argv.index('--') + 1:]; sys.argv = ['x', '--', _a[0], 'none']
import build as B
from build import *
ONE = set(_a[1].split(',')) if len(_a) > 1 else None; _out = B.out; B.out = lambda name, *a, **k: _out(name, *a, **k) if ONE is None or name in ONE else None      # only the named ones (one.sh's third argument)
HALF = .84; Y0, Z0 = .05, 2.42; TH = math.atan(.51); CA, SA = math.cos(TH), math.sin(TH); LONG = .80 / CA      # the slope of the two that lean on the wall
q = lambda x, u, n: np.stack(np.broadcast_arrays(np.asarray(x, float), -(Y0 + CA * np.asarray(u, float) + SA * np.asarray(n, float)), Z0 - SA * np.asarray(u, float) + CA * np.asarray(n, float)), -1)
OUT, UP = V(0, -SA, CA), V(0, 0, 1); BX = (.665, .49)

def bracket(x, head):
    """a post against the wall, a rafter out from its head, a grown knee between them. head(y): how high the rafter's underside is"""
    a, b = V(x, -.075, 1.64), V(x, -.075, head(.10) + .03); L = [timber(a, b, .085, .11, (0, -1, 0), c=OAK, ch=.014, seg=4)]
    P = [V(x, -.12 - .47 * t ** 1.35, lerp(1.72, head(.58) - .015, t ** .80)) for t in np.linspace(0, 1, 7)]
    for i in range(6): D = unit(P[i + 1] - P[i]); L.append(timber(P[i] - D * .012, P[i + 1] + D * .012, .066, .070, V(1, 0, 0), c=OAK, ch=.012, seg=2, caps=i in (0, 5)))
    return L + [stud((x, -.158, 1.80), (0, -1, 0), .011, .012, '#c9a878'), stud((x, -.129, 1.69), (0, -1, 0), .011, .012, '#c9a878')]

def lean(which, v):
    """a slope that leans on the wall: rafters, a pole along its foot, and what lies on it"""
    under = lambda y: Z0 - .51 * (y - Y0) - .075 / CA; L = []; r = np.random.RandomState(40 + v)
    for s in (-1, 1): L += bracket(s * BX[v], under) + [timber(q(s * BX[v], -.02, -.040), q(s * BX[v], LONG - .02, -.040), .070, .075, OUT, c=OAK, ch=.012, seg=4)]
    if which == 'A':
        L += [log(q(-HALF + .02, u, .012), q(HALF - .02, u, .012), .024, .022, ['#8d7252', '#80664a'], 11 + i, 8, 6, .05, end=ENDW, knots=1) for i, u in enumerate((.12, .45, LONG - .10))]
        h0 = .145; E = LONG + .06; X = np.linspace(-HALF, HALF, 34); e = lambda x: ss(HALF, HALF - .06, np.abs(x)); x, u = np.meshgrid(np.linspace(-HALF + .01, HALF - .01, 18), np.linspace(.0, E - .02, 6), indexing='ij'); L.append(facing(B.skin(q(x, u, .040 + .008 * noise(x * 14, u * 5)), hx('#bb9d62') * (.62 + .5 * noise(x * 30, u * 4))[..., None]), -OUT))
        lip = (E * .52, E)
        for i in range(2):
            u0 = -.03 if i == 0 else lip[0] - .08; u1 = lip[i]; t = np.linspace(0, 1, 6); x, t = np.meshgrid(X, t, indexing='ij'); rag = (.045 * (noise(X * 7 + i * 9, i) - .5) + .035 * (noise(X * 23, i) - .5)) * e(X) * (1 if i == 0 else .5); uu = u0 + t * (u1 + rag[:, None] - u0)
            nn = h0 + (.020 if i == 0 else .030) * t ** 1.5 - (.040 if i else 0) * (1 - t) ** 2 + (.018 * (noise(x * 4 + i * 5, uu * 3) - .5) + .010 * (noise(x * 14, uu * 2) - .5)) * e(x) - .030 * ss(HALF - .05, HALF, np.abs(x)); fine = noise(x * 27 + i * 3, uu * 1.6); bro = noise(x * 2.4, uu * 1.9 + i)
            L.append(facing(B.skin(q(x, uu, nn), lerp(np.broadcast_to(hx('#c6a55d'), x.shape + (3,)), hx('#94773c'), ss(.35, .75, fine * .7 + bro * .4)[..., None] * .8) * (.88 + .16 * t)[..., None]), OUT))
            bot = .035 if i else h0 - .03; xx, s = np.meshgrid(X, np.linspace(0, 1, 4 if i else 2), indexing='ij'); L.append(facing(B.skin(q(xx, uu[:, -1:] - s * .03, nn[:, -1:] + (bot - nn[:, -1:]) * s), hx('#cba161') * ((1.0 - .38 * s) * (.72 + .5 * noise(xx * 46, s * 3)))[..., None]), (0, -CA, -SA)))
            k = 46; xs = r.uniform(-HALF + .03, HALF - .03, k); ue = np.interp(xs, X, uu[:, -1]); ne = np.interp(xs, X, nn[:, -1]) - r.uniform(.005, .035 if i == 0 else .10, k); L.append(straws(q(xs, ue - .04, ne), q(xs + r.normal(0, .02, k), ue + .05, ne - .004) - q(xs, ue, ne), np.tile(OUT, (k, 1)), .11, .013, 9 + i, ['#d3b56d', '#b89a55', '#9c7f43']))
        def lid(u): t0, t1 = np.clip((u + .03) / (lip[0] + .03), 0, 1.2), np.clip((u - lip[0] + .08) / (E - lip[0] + .08), 0, 1); return np.maximum(np.where(u < lip[0], h0 + .020 * t0 ** 1.5, 0), np.where(u > lip[0] - .08, h0 + .030 * t1 ** 1.5 - .040 * (1 - t1) ** 2, 0)) - .028      # the straw seen from the side, as high as what lies over it
        for s in (-1, 1): u, t = np.meshgrid(np.linspace(-.02, E - .025, 26), np.linspace(0, 1, 4), indexing='ij'); L.append(facing(B.skin(q(np.full(u.shape, s * (HALF - .004)), u, .035 + t * (lid(u) - .035)), hx('#ab8c49') * (.55 + .7 * noise(t * 9, u * 26))[..., None]), (s, 0, 0)))
        for j, uo in enumerate((.20, .36)): L.append(tube([q(a, E - uo, h0 + .040 - .016 * j) for a in np.linspace(-HALF + .02, HALF - .02, 8)], [.0105], 5, 9, hx(HAZEL[j]) * 1.1))      # hazel rods along it, pinned with crossed spars
        for k in range(5): a = -HALF + (k + .5) * HALF * .4; L += [tube([q(a - .09 * s, E - .37, h0 + .032), q(a, E - .28, h0 + .046), q(a + .09 * s, E - .19, h0 + .046)], [.0078], 4, 4, hx(HAZEL[(k + s) % 3])) for s in (-1, 1)]
    elif which == 'D':      # sod on birch bark over boards, held by a log on two wooden hooks, as the turf roofs of build.py
        E = LONG + .05; h0 = .175; n = 3; w = E / n; e = lambda x: ss(HALF, HALF - .08, np.abs(x)); X = np.linspace(-HALF, HALF, 26); hue = lambda *c: np.array([hx(z) for z in c])
        L += [plank(q(-HALF, (i + .5) * w, .014), q(HALF, (i + .5) * w, .014), w - .012, .022, OUT, c=PINE, knots=1, seg=4) for i in range(n)]
        for k in range(4): wd = .46; x = -HALF + (k + .5) * HALF / 2; u, t = np.meshgrid(np.linspace(E - .34, E + .055 + r.uniform(0, .03), 4), np.linspace(-.5, .5, 5), indexing='ij'); P = q(np.clip(x + t * wd, -HALF, HALF), u, .036 + .010 * (k % 2)); L.append(sheet(P, lerp(np.broadcast_to(hx('#a98b62'), P.shape), hx('#5f4a38'), (ss(.60, .72, noise(P[..., 0] * 5 + k, u * 22)) * .85)[..., None]), .010))
        x, t = np.meshgrid(X, np.linspace(0, 1, 12), indexing='ij'); uu = -.02 + t * (E - .02) + (t == 1) * .024 * (noise(x * 6 + v, 1) - .5) * e(x); nn = h0 + (.050 * (noise(x * 2.6 + v, uu * 2.4) - .5) + .028 * (noise(x * 7 + v, uu * 7) - .5)) * e(x) - .035 * ss(.90, 1, t) - .030 * ss(HALF - .06, HALF, np.abs(x)); b_ = noise(x * 3 + v, uu * 3)
        c = lerp(np.broadcast_to(hx('#6f8240'), x.shape + (3,)), hx('#828a47'), ss(.5, .8, noise(x * 5 + v, uu * 5))[..., None]); c = lerp(c, hx('#566c34'), ss(.45, .2, b_)[..., None]); c = lerp(c, hx('#9a9550'), ss(.62, .80, noise(x * 9 + 3, uu * 9 + v))[..., None] * .8) * (.70 + .60 * noise(x * 17, uu * 17 + v))[..., None]; L.append(facing(B.skin(q(x, uu, nn), c), OUT))
        earth = lambda s_, a_: lerp(np.broadcast_to(hx('#5b6a34'), s_.shape + (3,)), hx('#4a3627'), ss(.05, .35, s_)[..., None]) * (.7 + .6 * noise(a_ * 20, s_ * 9))[..., None]
        xx, t = np.meshgrid(X, np.linspace(0, 1, 5), indexing='ij'); L.append(facing(B.skin(q(xx, uu[:, -1:] - .02 * t + .014 * (noise(xx * 12, t * 5 + v) - .5) * e(xx), nn[:, -1:] + (.050 - nn[:, -1:]) * t), earth(t, xx)), (0, -CA, -SA)))
        for s in (-1, 1): u, t = np.meshgrid(np.linspace(-.02, E - .04, 10), np.linspace(0, 1, 5), indexing='ij'); L.append(facing(B.skin(q(np.full(u.shape, s * (HALF - .003)), u, (h0 - .03) + (.040 - (h0 - .03)) * t), earth(t, u)), (s, 0, 0)))
        L += [log(q(-HALF + .01, E + .012, .110), q(HALF - .01, E + .012, .110), .052, .050, ['#8a6a48'], 31 + v, 9, 6, .05, end=ENDW, knots=1)] + [tube([q(a, E - .10, .000), q(a, E + .06, .030), q(a, E + .080, .110), q(a, E + .045, .185)], [.020, .019, .014], 6, 8, hx(OAK[0])) for a in (-.52, .52)]
        k = 620; xs, us = r.uniform(-HALF + .03, HALF - .03, k), r.uniform(.03, E - .05, k); cl = noise(xs * 3 + v, us * 3); keep = r.rand(k) < 1.6 * ss(.30, .75, cl) + .34; xs, us, cl = xs[keep], us[keep], cl[keep]; k = len(xs); D = np.stack([r.normal(0, .35, k), r.normal(-.15, .3, k), np.ones(k)], 1); gc = hue('#758a42', '#8a9450', '#5f7638', '#a09a58')[r.randint(4, size=k)] * r.uniform(.8, 1.15, (k, 1))
        g_ = cards(q(xs, us, np.full(k, h0 - .025)), D, np.tile(OUT, (k, 1)), r.uniform(.012, .022, k), r.uniform(.07, .15, k) * (.7 + .8 * cl), gc, 0, .1, 1.18); b2 = Skin(g_.p.copy(), g_.f[:, ::-1].copy()); b2.c, b2.w, b2.n = g_.c * .9, g_.w, g_.n; L += [g_, b2]
        for j in range(5): p_ = q(r.uniform(-.7, .7), r.uniform(.15, E - .15), h0 + .07); L += [ball(p_ + V(0, 0, .02), (.018, .018, .010), j, hx(('#e6e0cf', '#d9b23f', '#a884a0')[r.randint(3)]), 6, 3, .1, 0), ball(p_ + V(0, 0, .028), .007, j, hx('#c99b34'), 5, 3, 0, 0)]
    else:
        n = 4; w = (LONG + .06) / n; L += [timber(q(s * (HALF - .035), -.01, .004), q(s * (HALF - .035), LONG + .035, .004), .06, .045, OUT, c=OAK, ch=.010, seg=3) for s in (-1, 1)]
        for i in range(n): u = i * w; a, b = q(-HALF, u + w * .5 + .01, .046 + .012 * (i % 2)), q(HALF, u + w * .5 + .01, .046 + .012 * (i % 2)); d = CA * .017; s = plank(a, b, w + .055, .024, OUT, c=PINE, knots=2, seg=6); t = ((s.p - q(0, u, 0)) @ V(0, -CA, -SA)) / w; s.p = s.p + OUT * ((t - .5) * .030)[:, None]; L.append(s)
        L += [stud(q(s * x, (i + .82) * w, .078 + .012 * (i % 2)), OUT, .0095, .009, '#4a4a4c') for i in range(n) for s in (-1, 1) for x in (BX[v], .20)]
    L += [log(q(-HALF + .06, LONG - .02, -.012), q(HALF - .06, LONG - .02, -.012), .040, .037, ['#8d7252', '#80664a', '#9a7f5c'], 21 + v, 9, 7, .05, end=ENDW, knots=2)] if which in 'AD' else [timber(q(-HALF - .01, LONG + .045, .022), q(HALF + .01, LONG + .045, .022), .095, .030, (0, -CA, -SA), c=['#94754d'], ch=.010, seg=6)] + knot(q(-HALF + .03, LONG + .062, .022), q(HALF - .03, LONG + .062, .022), .060, (0, -CA, -SA), '#bd9a68', .20, 8)
    return L

def gable(v):
    """a small gable: two slopes of split shingles from a ridge that stands out from the wall, borne by two brackets; carved boards before it, crossed at the top"""
    G = .72; W = HALF; T = math.atan(.60); c, s_ = math.cos(T), math.sin(T); top = 2.47; L = []; slope = lambda s: (lambda y, u, n: V(s * (c * u + s_ * n), -y, top - s_ * u + c * n)); long = W / c; at = lambda x: top - math.tan(T) * abs(x)
    for s in (-1, 1):
        x = s * BX[v]; z = at(x) - .115; a = V(x, -.075, 1.64); L += [timber(a, (x, -.075, z + .03), .085, .11, (0, -1, 0), c=OAK, ch=.014, seg=4), timber((x, -.02, z), (x, -G + .03, z), .075, .085, (0, 0, 1), c=OAK, ch=.012, seg=3), stud((x, -.129, 1.69), (0, -1, 0), .011, .012, '#c9a878')]
        P = [V(x, -.12 - .42 * t ** 1.35, lerp(1.72, z - .045, t ** .80)) for t in np.linspace(0, 1, 7)]
        for i in range(6): D = unit(P[i + 1] - P[i]); L.append(timber(P[i] - D * .012, P[i + 1] + D * .012, .066, .070, V(1, 0, 0), c=OAK, ch=.012, seg=2, caps=i in (0, 5)))
        f = slope(s); N = V(s * s_, 0, c); L += [timber(f(y, .0, -.040), f(y, long - .02, -.040), .070, .070, N, c=OAK, ch=.012, seg=3) for y in (.10, G - .06)]
        n = 5; w = (long + .05) / n
        for i in range(n):      # shingles, row over row
            r = np.random.RandomState(60 + i + (s > 0) * 9)
            for j, (y0, y1) in enumerate(widths(.0, G + .03, 5, 70 + i * 3 + (s > 0))): u = i * w; k = plank(f((y0 + y1) / 2, max(u - .03, .0), .012 + .010 * (j % 2)), f((y0 + y1) / 2, u + w + .02 + r.uniform(-.012, .012), .036 + .010 * (j % 2)), y1 - y0 + .010, .020, N, c=['#8f7a58', '#a18a64', '#7f6b4c', '#97805a'], knots=0, seg=2); L.append(k)
        a, b = f(G + .045, -.12, .005), f(G + .045, long + .06, .005); L.append(timber(a, b, .150, .034, (0, -1, 0), c=['#94754d'], ch=.010, seg=7)); L += knot(f(G + .0625, .04, .005), f(G + .0625, long - .02, .005), .078, (0, -1, 0), '#bd9a68', .20, 8)
        L.append(tube([f(G + .045, -.10, .01), f(G + .045, -.20, .02), f(G + .045, -.27, .06), f(G + .045, -.27, .12), f(G + .045, -.21, .145)], [.050, .040, .030, .022, .010], 7, 9, lambda t, A, p: np.array([hx('#94754d')]) * (.8 + .4 * noise(t * 9, A))[:, None], cap=True))
    L += [log((0, -.02, top + .030), (0, -G - .02, top + .030), .046, .044, ['#8d7252', '#80664a'], 31, 9, 5, .05, end=ENDW, knots=1), timber((-BX[v] - .05, -G + .06, at(BX[v]) - .100), (BX[v] + .05, -G + .06, at(BX[v]) - .100), .085, .065, (0, 0, 1), c=OAK, ch=.012, seg=5)]
    return L

for v in range(2):
    B.out('hoodA%d' % v, lean('A', v), .03, .5, None); B.out('hoodB%d' % v, lean('B', v), .03, .5, None); B.out('hoodC%d' % v, gable(v), .03, .5, None); B.out('hoodD%d' % v, lean('D', v), .03, .5, None)

B.pitch(1, 1); B.turf(1, 290, 'piece.roofS.2'); B.turf(1, 297, 'piece.roofS.3')      # the short roof of sod, a look of the short roof

# ---- the leaning prop
for v in range(2):      # its flat stone, the top at nought
    s = cobble((0, 0, -.085), (.25 - .02 * v, .21 + .02 * v, .085), 300 + v * 7, ROCK, 13, 8, 4.2, .75, moss=.35); s.p[:, 2] = np.minimum(s.p[:, 2], .003 * noise(s.p[:, 0] * 9, s.p[:, 1] * 9)); s.normals(); B.out('propStone%d' % v, [s], .03, .5, None)
def fork():
    """a stem that grew in two: the beam's end lies between. z nought where the round timber ends, the beam's underside at .25"""
    c = lambda t, A, p: np.array([hx('#a5845c')]) * (.78 + .22 * noise(np.cos(A) * 4, np.sin(A) * 4, t * 3) + .16 * noise(np.cos(A) * 9, np.sin(A) * 9, t * 2))[:, None]; L = [tube([V(0, 0, -.06), V(0, 0, .0), V(0, 0, .10), V(0, 0, .20)], [.101, .102, .110, .100], 16, 6, c)]
    for s in (-1, 1): L.append(tube([V(s * .020, 0, .02), V(s * .050, 0, .12), V(s * .098, 0, .22), V(s * .130, 0, .33), V(s * .138, 0, .43)], [.074, .076, .064, .054, .046], 13, 9, c)); L.append(disc(V(s * .1385, 0, .4305), V(s * .07, 0, 1), .0455, 5, ENDW, 13))
    return L
B.out('propFork', fork(), .025, .5, None)

# ---- what hangs there: its middle at nought, the wall's face at y nought
def peg(x, z, l=.115, r=.0125): return log((x, .02, z - .012), (x, -l, z + .010), r, r * .92, ['#7f6344'], None, 7, 2, .04, end=ENDW)
B.out('hungPeg', [peg(0, .475, .10, .014), tube([V(-.075, -.030, .37), V(-.034, -.045, .45), V(0, -.052, .490), V(.034, -.045, .45), V(.075, -.030, .37)], [.0075], 5, 14, hx('#6b4a30'))], .02, .4, None)
def antlers():
    """a stag's, on the bone of its brow, on a board cut to a shield"""
    bone = lambda t, A, p: lerp(hx('#6d5138'), hx('#ab8a61'), ss(.25, .75, noise(np.cos(A) * 3, np.sin(A) * 3, p[:, 2] * 9 + p[:, 0] * 7))[:, None]); L = []
    r = np.random.RandomState(4); w = lambda z: np.interp(z, [-.31, -.24, -.12, .0, .045], [.030, .088, .112, .112, .086])      # one board, its edges cut to a shield
    for i in range(3): x0, x1 = -.112 + i * .0747, -.112 + (i + 1) * .0747; b_ = plank(((x0 + x1) / 2, -.017, .045), ((x0 + x1) / 2, -.017, -.31), x1 - x0 + .001, .030, (0, -1, 0), c=['#6f5236'], knots=0, seg=12); b_.p[:, 0] = np.clip(b_.p[:, 0], -w(b_.p[:, 2]), w(b_.p[:, 2])); b_.normals(); L.append(b_)
    L += [ball((0, -.050, -.035), (.056, .040, .052), 3, hx('#d9c9a4'), 12, 8, .10, 0), ball((0, -.052, -.105), (.036, .030, .070), 4, hx('#cfbd95'), 10, 8, .10, 0)] + [stud((0, -.030, z), (0, -1, 0), .010, .010, '#3f4144') for z in (.012, -.255)]
    for s in (-1, 1):
        M = [V(s * .040, -.066, -.005), V(s * .075, -.085, .055), V(s * .185, -.130, .155), V(s * .300, -.170, .295), V(s * .345, -.165, .440), V(s * .320, -.135, .560)]; L.append(tube(M, [.0215, .0200, .0180, .0165, .0150, .0110, .0050], 9, 22, bone, lambda t, A: .10 * (noise(np.cos(A) * 4 + s, np.sin(A) * 4, t * 9) - .5), cap=True)); L.append(ball(M[0] + V(s * .006, -.004, .010), (.030, .026, .016), 5, hx('#8a6b48'), 11, 6, .22, 0))
        for u, d, l, r in ((.05, V(s * .30, -1.0, .45), .20, .0135), (.17, V(s * .10, -1.0, .75), .17, .0115), (.50, V(-s * .15, -.95, .80), .19, .0120), (.80, V(-s * .75, -.40, .80), .17, .0110), (.90, V(s * .80, -.10, .75), .15, .0100)):
            o = spline(np.array(M), u); d = unit(d); k = unit(d + V(0, 0, .75)); L.append(tube([o, o + d * l * .45, o + d * l * .70 + k * l * .22, o + d * l * .78 + k * l * .50], [r, r * .88, r * .62, .0030], 7, 9, lambda t, A, p: lerp(bone(t, A, p), hx('#eadcbc'), (ss(.45, 1, t) * .9)[:, None]), cap=True))
    return L
B.out('hungAntlers', antlers(), .025, .45, None)
def net():
    """a herring net hung up to dry from three pegs: floats of bark along its head, small stones in its foot"""
    L = []; R = np.random.RandomState(9); W, H, top = .74, .80, .40; X = (-W, .06, W)
    hang = lambda x: np.interp(x, X, [0, 0, 0]) - .105 * np.sin(np.pi * np.clip(np.where(x < X[1], (x - X[0]) / (X[1] - X[0]), (x - X[1]) / (X[2] - X[1])), 0, 1)) ** 1.1
    def d_(x, d): x = np.asarray(x, float); d = np.asarray(d, float); g = 1 - .16 * ss(.1, H, d); return np.stack(np.broadcast_arrays(x * g, -.045 - .022 * np.sin(x * 9 + d * 2) * ss(0, .4, d) - .016 * np.sin(x * 21 + 1) * ss(0, .3, d), top + hang(x) - d * (1 + .10 * np.sin(x * 3.1 + .6))), -1)
    m = .088; cc = hx('#a08c68')
    for fam in (1, -1):
        for i in range(int((2 * W + H) / m) + 1):
            x0 = (-W - H if fam > 0 else -W) + i * m; t = np.linspace(0, H, 12); x = x0 + t if fam > 0 else x0 + H - t; k = np.nonzero((x >= -W) & (x <= W))[0]
            if len(k) > 2: L.append(tube(d_(x[k], t[k]), [.0036], 3, len(k) - 1, cc * R.uniform(.80, 1.12)))
    for d in (0, H): x = np.linspace(-W, W, 34); L.append(cord(d_(x, np.full(34, d)), .0095, '#8f7850'))
    for i in range(9): x = -W + .10 + i * (2 * W - .20) / 8; p = d_(x, 0.); L.append(board(p + V(-.042, -.012, .0), p + V(.042, -.012, .006 * (-1) ** i), .064, .030, (0, -1, .15), ['#c9ae84', '#b0916a', '#bd9f77'], None, 1)); p = d_(x, H); L.append(cobble(p + V(0, -.006, -.016), (.032, .024, .027), None, ['#8c867e', '#78736c'], 8, 6))
    return L + [peg(x, top + .012, .10) for x in X]
B.out('hungNet', net(), .025, .4, None)
def codfish(H, seed, s=1):
    a = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'village.py'), encoding='utf8').read().replace('\r\n', '\n'); a = a[a.index('def codfish'):a.index('def ground(')]; g = dict(globals()); g['Z_'] = V(0, 0, 1); exec(a, g); return g['codfish'](H, seed, s)
def fish():
    """split cod on a rod, two and two by the tail"""
    L = [log((-.70, -.105, .245), (.70, -.105, .250), .019, .016, ['#8d7252'], 5, 8, 8, .06, end=ENDW, knots=2)]; R = np.random.RandomState(4)
    for s in (-1, 1): L += [log((s * .52, .02, .222), (s * .52, -.155, .228), .017, .015, ['#7f6344'], None, 7, 2, .04, end=ENDW), log((s * .52, -.150, .222), (s * .52, -.158, .280), .014, .010, ['#7f6344'], None, 6, 1, .04, end=ENDW)]
    for i, x in enumerate(np.linspace(-.40, .40, 5)):
        x += R.uniform(-.015, .015)
        for s in (-1, 1): h = R.uniform(.42, .54); f = codfish(h, int(R.randint(9999)), s); f.move(rot(s * .045, 0, R.uniform(-.30, .30)), (x + s * .014, -.105 + s * .036, .232)); f.normals(); L.append(f)
        L.append(cord([(x - .012, -.105 - .040, .200), (x, -.105, .272), (x + .012, -.105 + .040, .200)], .0058))
    return L
B.out('hungFish', fish(), .025, .45, None)
O.save()

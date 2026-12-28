"""blender -b --factory-startup -P tools/sculpt/trees.py -- data/trees : spruce (the game's `pine`), oak and birch, three of each, at
their true size (spruce to 13 m, oak 10, birch 12). A trunk that grew, limbs that carry, and leaves laid as leaves."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from out import *
import timber as TM
from far import far, above
O = Out(sys.argv[sys.argv.index('--') + 1]); ONLY = os.environ.get('ONLY', ''); want = lambda n: not ONLY or n in ONLY.split(',')      # ONLY=pine_1,oak_2: those alone
def bark(base, dark, light, ridges=9, amp=.10, seed=0, mossy=.0):
    def bump(t, a): return amp * (noise(np.cos(a) * ridges / 3 + seed, np.sin(a) * ridges / 3, t * 5) - .5) * 2
    def col(t, a, p):
        n = noise(np.cos(a) * ridges / 2 + seed, np.sin(a) * ridges / 2, p[:, 2] * 1.1); c = lerp(np.broadcast_to(base, p.shape), dark, ss(.52, .32, n)[:, None] * .75); c = lerp(c, light, ss(.60, .8, n)[:, None] * .6)
        fu = noise(a * ridges / 2.4 + seed + 1.5 * noise(p[:, 2] * 1.7, a), p[:, 2] * .9 + seed); c = lerp(c, dark * .75, (ss(.44, .34, fu) * .8)[:, None]); c = lerp(c, light * 1.05, (ss(.60, .72, fu) * .55)[:, None])
        if mossy: m = ss(1.7, .1, p[:, 2]) * ss(-.3, .7, np.sin(a + 1)) * (.35 + .8 * noise(p[:, 0] * 5, p[:, 1] * 5, p[:, 2] * 3)); c = lerp(c, hx('#6d7a35'), np.clip(m * mossy, 0, 1)[:, None])
        return c * (.80 + .2 * ss(0, .6, p[:, 2]))[:, None]
    return dict(bump=bump, col=col)
def roots(R, r, B, n=6, reach=1.0):
    L = []; R = np.random.RandomState(int(r * 1e4))
    for i in range(n):
        a = i / n * 6.283 + R.uniform(-.3, .3); d = V(math.cos(a), math.sin(a), 0); L.append(tube([d * r * .52 + V(0, 0, 1.15 * reach + r * .5), d * r * .78 + V(0, 0, .55 * reach), d * r * 1.22 + V(0, 0, .16 * reach), d * r * (2.0 + R.uniform(0, .5)) + V(0, 0, -.02), d * r * (3.0 + R.uniform(0, .9)) + V(0, 0, -.20)], [r * .20, r * .40, r * .42, r * .24, r * .06], 8, 9, **B))
    return L
# --- spruce
def spruce(seed, H, W, lean):
    R = np.random.RandomState(seed); L = []; B = bark(hx('#7d6653'), hx('#554539'), hx('#a28d78'), 11, .12, seed, .5); top = V(lean[0], lean[1], H - .25); ax = [V(0, 0, -.15), V(lean[0] * .05, 0, H * .3), V(lean[0] * .4, lean[1] * .5, H * .65), top]; rb = .021 * H
    W_ = [tube(ax, [rb * 1.20, rb * .72, rb * .42, .012], 5, 9, **B)]; L.append(above(tube(ax, [rb * .66, rb * .72, rb * .42, .012], 12, 40, **B), 2.7)); L.append(TM.tree('pine', [spline(ax, 1.35 / (H * .3) / 3)] + ax[1:], [TM.KIND['pine']['r'] * 1.02, rb * .80, rb * .46, .02], top=3.3)); W_ = [above(W_[0], 2.4), (L[-1], 700)]; L.append(TM.butt('pine'))
    z0 = .19 * H; z = z0; G0, G1, G2 = hx('#24492f'), hx('#3d6e3a'), hx('#7d9d4d'); k = 0; T = {True: [], False: []}      # the twigs: where, which way, facing, how long, colour; the near ones and those high up
    def hang(q, d2, w, e, u, br, t, near_, d):
        """twigs along one side stem: to both sides by turns, and one ahead"""
        gap = .112 if near_ else .165; n = max(2 if near_ else 1, int(w / gap)); g = lerp(G0, G1, min(1, u * 1.1)) if u < .75 else lerp(G1, G2, (u - .75) * 1.5); s1 = np.cross(d2, V(0, 0, 1)); s1 /= np.linalg.norm(s1) + 1e-9; sag = .30 * w
        if near_: L.append(tube([q, q + d2 * w * .5 - V(0, 0, sag * .25), q + d2 * w * .96 - V(0, 0, sag * .92)], [.0065, .0045, .0015], 1, 3, col=hx('#54443a'), sway=.6))
        for i in range(n):
            v = (i + .6) / n; p = q + d2 * w * v - V(0, 0, sag * v * v); s = 1 if i % 2 else -1; a = 0 if i == n - 1 else 1; dd = d2 * (.70 if a else 1) + s1 * s * a * .74 + V(0, 0, (-.10 - .50 * R.rand() ** 1.6) * (1.25 - t)); ln = ((.24 + .13 * (1 - v)) if near_ else (.40 + .14 * (1 - v)) * lerp(1.05, .62, t)) * R.uniform(.8, 1.2) * min(1, .55 + w * 1.4); T[near_].append((p, dd, V(0, 0, 1.0) + d * .55 + s1 * s * a * .30, ln, g * br * R.uniform(.82, 1.16) * lerp(.86, 1.10, t) * lerp(.86, 1.14, v)))
    while z < H - .32:
        t = (z - z0) / (H - z0); LL = min(W * (1 - t) ** .82 * (.62 + .38 * min(1, t * 6 + .4)) + .10, .04 + .25 * (H - z)); n = max(4, int(round(lerp(8.4, 5, t)))); c0 = spline(np.array(ax), min(1, max(0, z / (H - .25))))
        for i in range(n):
            a = (i + (k % 2) * .5) / n * 6.283 + R.uniform(-.28, .28); l = LL * R.uniform(.74, 1.24); d = V(math.cos(a), math.sin(a), 0); drop = lerp(.46, -.95, t ** 1.15) + R.uniform(-.12, .12); lift = R.uniform(-.10, .10) * (1 - t); c1 = c0 + V(0, 0, lift); Q = [c1, c1 + d * l * .35 + V(0, 0, -.12 * l * drop * 1.2 + .03), c1 + d * l * .72 + V(0, 0, -.42 * l * drop), c1 + d * l + V(0, 0, -.50 * l * drop + .05 * l)]
            low_ = c0[2] < 5.4; L.append(tube(Q, [.0155 * l + .007, .008 * l + .005, .003] if low_ else [.018 * l + .007, .009 * l + .005, .003], 7 if low_ else 4, 5 if low_ else 3, col=hx('#54443a'), sway=.35))
            if t < .42: W_.append(tube(Q, [.020 * l + .008, .010 * l + .006, .004], 3, 2, col=hx('#54443a'), sway=.35))
            br = R.uniform(.84, 1.16); near_ = c0[2] < 5.4; m = max(3, int(round(l / (.27 if near_ else .34))))      # near_: where an eye may come close
            for j in range(m):      # side stems out from the bough, each hung with twigs; on a spruce they droop
                u = lerp(.20, .98, (j + .5) / m); q = spline(np.array(Q), u); e = spline(np.array(Q), min(1, u + .08)) - spline(np.array(Q), u - .06); e /= np.linalg.norm(e); s0 = np.cross(e, V(0, 0, 1)); s0 /= np.linalg.norm(s0); w = (l * (.40 * math.sin(min(1, u * 1.15) * 2.75) + .10) + .08) * R.uniform(.8, 1.2)
                for s in (-1, 1):
                    d2 = e * .66 + s0 * s * .80 + V(0, 0, -.16 - .30 * R.rand()); d2 /= np.linalg.norm(d2); hang(q, d2, w, e, u, br, t, near_, d)
            hang(spline(np.array(Q), .55), e, l * .5, e, .9, br, t, near_, d)
        z += min(lerp(.62, .27, t), max(.17, (H - z) * .22)) * R.uniform(.72, 1.30); k += 1
    for near_, wide in ((True, .46), (False, .44)):
        P, D, Nn, Ln, C = (np.array(q) for q in zip(*T[near_])); L.append(sprigs(P, D, Nn, Ln, Ln * wide + .02, np.clip(C, 0, 1), .28, .8)); print('  twigs', near_, len(P), 'corners', len(L[-1].p), flush=True)
    a = np.arange(15) * 2.4; zz = np.repeat([.42, .18, -.04], 5); L.append(combs(top + np.outer(zz, V(0, 0, 1)), np.stack([np.cos(a), np.sin(a), a * 0 + .75], 1), np.stack([np.cos(a) * .5, np.sin(a) * .5, a * 0 + 1], 1), .045, np.repeat([.11, .17, .25], 5), np.repeat(G2[None], 15, 0), .8, 2)); L.append(tube([top - V(0, 0, .5), top + V(0, 0, .75)], [.020, .005], 4, 2, col=lerp(G1, G2, .4), sway=.8))
    W_.append(L[-1])
    for i in range(9): z = R.uniform(.9, z0 + .5); a = R.uniform(0, 6.28); d = V(math.cos(a), math.sin(a), R.uniform(-.25, .1)); l = R.uniform(.3, .9); L.append(tube([d * rb * .5 + V(0, 0, z), d * (rb + l * .5) + V(0, 0, z), d * (rb + l) + V(R.uniform(-.15, .15), R.uniform(-.15, .15), z - .08)], [.018, .012, .003], 4, 3, col=hx('#6d5a4a')))
    return join(L), far(W_, 13900, four=True, blunt=1.0, sway=.8, tip=1.05, cut=1.35)
# --- leaf trees
def clump(R, c, r, n, col, size, crown, core=True, droop=0.0, far=False, lob=False):
    """a cushion of leaves round a branch's end: a dark heart and leaves standing off it, lit as one soft mass"""
    L = []; r = np.array(r, float); dark, mid, light = col; R = np.random.RandomState(int(abs(c[0] * 911 + c[1] * 577 + c[2] * 131) * 10) % 99991)
    if core: L.append(ball(c, r * (core if core is not True else .78), R.uniform(0, 50), lerp(dark, mid, .85) if far else dark * .95, 7 if far else 9, 4 if far else 6, .22, .5))
    d = rnd(R, n); q = c + d * r * (R.uniform(.84 if core else .40, 1.03, n) * (1 + .22 * (noise(d[:, 0] * 2.2 + c[0], d[:, 1] * 2.2 + c[1], d[:, 2] * 2.2 + c[2]) - .5) * 2))[:, None]; out = d * V(1, 1, .85); gc = q - crown; gc /= np.linalg.norm(gc, axis=1, keepdims=True) + 1e-9; N = out * .75 + gc * .55 + V(0, 0, .28); N /= np.linalg.norm(N, axis=1, keepdims=True); tan = np.cross(out, rnd(R, n)); D = tan * .85 + out * .35 + V(0, 0, -.22 - droop); s = size * R.uniform(.7, 1.3, n); hi = np.clip(N[:, 2] * .55 + .42 + R.uniform(-.24, .24, n), 0, 1); C = lerp(lerp(dark, mid, np.clip(hi * 2, 0, 1)[:, None]), light, (ss(.62, 1.05, hi) * .8)[:, None]); L.append((lobed if lob else cards)(q - N * .03, D, N, s * .74, s * 1.25, np.clip(C * R.uniform(.93, 1.07, (n, 1)), 0, 1), 1.0, .22, 1.08)); return L
def oak(seed, H, W):
    """a broad dome, wider than it is tall, of leaf masses each carried by its own limb"""
    R = np.random.RandomState(seed); B = bark(hx('#83735c'), hx('#574d41'), hx('#a89880'), 13, .18, seed, .75); r = .042 * H; fork = H * R.uniform(.22, .26); tw = np.array([V(0, 0, -.15), V(R.uniform(-.1, .1), R.uniform(-.1, .1), fork * .55), V(R.uniform(-.2, .2), R.uniform(-.2, .2), fork * 1.15), V(R.uniform(-.5, .5), R.uniform(-.5, .5), H * .46), V(R.uniform(-.7, .7), R.uniform(-.7, .7), H * .66)]); T, W_, TIP = [], [], []; ST = []; T.append(above(tube(tw[2:], tail([r * .90, r * .50, .03], P=tw[2:], top=5.8), 8, 12, **B), 4.6)); T += twigged(np.random.RandomState(seed), spline(tw, .97), tw[-1] - tw[-2], 1.0, .022, hx('#5d5244'), n=3, tips=TIP); W_.append(above(tube(tw[2:], [r * .66, r * .36, .012], 5, 4, **B), 5.5)); crown = V(0, 0, H * .50); C, main = [], []; n = 15
    for i in range(n):
        q = (i + .55) / n; rho = W * .80 * math.sqrt(q) * R.uniform(.90, 1.08); a = i * 2.39996 + R.uniform(-.2, .2); cr = lerp(1.62, 1.22, q) * W / 5.2 * R.uniform(.88, 1.14); z = H * .40 + (H * .60 - cr * .82) * (1 - (rho / (W * .92)) ** 2.3) + R.uniform(-.4, .4); C.append((V(math.cos(a) * rho, math.sin(a) * rho, z), cr))
    for i in range(4): a = i / 4 * 6.283 + R.uniform(-.4, .4); C.append((V(math.cos(a) * W * .46, math.sin(a) * W * .46, H * .50), 1.3 * W / 5.2))
    for i, (c, cr) in enumerate(C):
        big = 8 <= i < 15; h0 = lerp(.42, .72, R.uniform()) if big else lerp(.60, .95, R.uniform()); st = spline(tw, h0) - V(0, 0, .1); o = c - st; h = V(o[0], o[1], 0); mid = st + h * .48 + V(0, 0, max(.25, o[2] * (.30 if big else .6))) + rnd(R, 1)[0] * V(.16, .16, .08); r0 = r * (.44 if big else .24); E = c + V(0, 0, -.10 * cr); Q = [st, lerp(st, mid, .5) + V(0, 0, .16 if big else .05), mid, lerp(mid, E, .5) + rnd(R, 1)[0] * .12, E]; q = np.array([r0 * 1.25, r0 * .84, r0 * .62, r0 * .40, .03]); qt = tail(q, .05, P=Q, top=5.8); T.append(tube(Q, qt, 7, 15, sway=0, **B)); W_.append(above(tube(Q, q * .74, 4, 4, sway=0, **B), 5.3)); ST.append((Q, q)); K = np.random.RandomState(seed * 100 + i)
        for k in range(4): d = rnd(R, 1)[0] * V(1, 1, .7); u = .74 + .07 * k; b = spline(Q, u); T += twigged(K, b, (E + d * cr * .85 - b), np.linalg.norm(E + d * cr * .85 - b), min(.026, np.interp(u, np.linspace(0, 1, 25), qt) * .72), hx('#5d5244'), tips=TIP)
    T.append(TM.tree('oak', tw[1:], [min(r, .42), r * .90, r * .50, .03], ST)); W_.append((T[-1], 3400)); T.append(TM.butt('oak'))
    col = (hx('#2c4a2a'), hx('#55802f'), hx('#9ab146')); L = T
    for c, cr in C: q = R.uniform(.93, 1.07, 3); L += clump(R, c, (cr * 1.12, cr * 1.12, cr * .84), 560, [m * q[i] for i, m in enumerate(col)], .20, crown, core=0, lob=True); L += clump(R, c + V(0, 0, .01), (cr * .72, cr * .72, cr * .55), 130, [col[0] * .92, col[0] * 1.15, col[1]], .40, crown, core=0, lob=True)
    P, D = (np.array(x) for x in zip(*TIP)); n = len(P); K = np.random.RandomState(seed); L.append(lobed(P - D / np.linalg.norm(D, axis=1, keepdims=True) * .05, D + V(0, 0, -.1), rnd(K, n) * .5 + V(0, 0, 1), .15 * K.uniform(.8, 1.2, n), .25 * K.uniform(.8, 1.2, n), np.clip(lerp(col[0], col[1], K.uniform(.3, 1, (n, 1))), 0, 1), 1.0, .22, 1.08)); REC.pop(); print('  ends', n)      # a leaf on every tip
    return join(L), far(W_, 20000)
split = lambda z: ss(1.15, .45, z)
def white(p, c, seed, h=12.0):
    s = lerp(lerp(np.broadcast_to(hx('#e8e4d8'), p.shape), hx('#a9b4bd'), (ss(.50, .66, noise(p[:, 0] * 14, p[:, 1] * 14, p[:, 2] * 1.4 + seed)) * .8)[:, None]), hx('#8a7360'), ss(.72 * h, .95 * h, p[:, 2])[:, None]); return lerp(c, s, ss(.42, .58, p[:, 2] * .62 + .62 * (noise(p[:, 0] * 17 + seed, p[:, 1] * 17, p[:, 2] * 1.7) - .5) + .10)[:, None])
def birch(seed, H, W, two=False):
    R = np.random.RandomState(seed); L, ends, W_ = [], [], []; crown = V(0, 0, H * .62)
    for st in range(2 if two else 1):
        lean = V(R.uniform(-.5, .5), R.uniform(-.4, .4), 0) + (V(.8, .3, 0) * (1 if st else -1) if two else 0); h = H * (1 if not st else .84); r = .0135 * h; b0 = V(.22 * (1 if st else -1), 0, 0) if two else V(0, 0, 0); ax = np.array([b0 + V(0, 0, -.15), b0 + lean * .16 + V(0, 0, h * .3), b0 + lean * .55 + V(R.uniform(-.2, .2), R.uniform(-.2, .2), h * .65), b0 + lean + V(0, 0, h * .97)])
        # white above, and a dark cracked foot that climbs it in tongues
        L.append(TM.tree('birch', [b0 + lean * .05 + V(0, 0, 1.25)] + list(ax[1:]), [r * 1.13, r * .86, r * .52, .014], at=b0[:2], k=r * 1.13 / .177 if two else 1, reach=.60 if two else None, top=99, rough=split, over=lambda p, c: lerp(white(p, c, TM.KIND['birch']['bark'], h), white(p, c, seed, h), ss(.45, .85, p[:, 2])[:, None]))); W_.append((L[-1], 800)); L += [] if st else [TM.butt('birch')]
        L += twigged(np.random.RandomState(seed + st + 900), spline(ax, .955), ax[-1] - ax[-2], .035 * h + .45, .0165, hx('#6f5a4c'), .3, 3, 5)      # the leader
        M = np.random.RandomState(seed + st)
        for i in range(64):       # the dark marks across the bark
            t = M.uniform(.08, .80) ** 1.15; c = spline(ax, t); rr = np.interp(t, [0, 1 / 3, 2 / 3, 1], [r * 1.25, r * .86, r * .52, .014]) * 1.045 + .004; a0 = M.uniform(0, 6.28); w = M.uniform(.35, 1.25); hh = (M.uniform(.05, .10) if i % 7 == 0 else M.uniform(.008, .022)); m = 5; p, f = [], []
            for j in range(m + 1): a = a0 + (j / m - .5) * w; k = math.sin(max(.06, min(.94, j / m)) * math.pi); p += [c + V(math.cos(a) * rr, math.sin(a) * rr, hh * k), c + V(math.cos(a) * rr, math.sin(a) * rr, -hh * k * .8)]
            for j in range(m): f += [(2 * j, 2 * j + 1, 2 * j + 3, 2 * j + 2)]
            s = Skin(np.array(p), [q for g in f for q in ((g[0], g[1], g[2]), (g[0], g[2], g[3]))]); s.n = np.array(p) - c; s.n[:, 2] = 0; s.n /= np.linalg.norm(s.n, axis=1, keepdims=True); s.paint(hx('#2e2824') if i % 3 else hx('#5a4a3e')); L.append(s)
            if i % 7 == 0: W_.append(s)
        for i in range(20):
            t = lerp(.30, .985, (i + .5) / 20); c = spline(ax, t); a = i * 2.4 + R.uniform(-.3, .3); u = 1 - (t - .32) / .68; l = W * (.42 + .75 * math.sin(min(1, u * 1.15) * 1.9)) * .60; d = V(math.cos(a), math.sin(a), .95); d /= np.linalg.norm(d); e = c + d * l; Q = [c, c + d * l * .55 + V(0, 0, .12 * l), e, e + V(d[0] * .18, d[1] * .18, -.42) * l]; K = np.random.RandomState(seed * 100 + i + 50 * st); L.append(tube(Q, [.030 * u + .012, .018, .010, .0012], 5, 6, col=hx('#6f5a4c'), sway=.3)); L += [w for v in (.55, .78) for w in twigged(K, spline(np.array(Q), v), d * V(1, 1, .5) + rnd(K, 1)[0] * .8, l * .42, .0075, hx('#6f5a4c'), .5, 1, 3)]; W_.append(tube(Q, [.030 * u + .012, .018, .010, .004], 3, 2, col=hx('#6f5a4c'), sway=.3)); ends.append((spline(np.array(Q), .72), l, d))
    col = (hx('#4d7030'), hx('#86a83f'), hx('#c3cf62')); n = 340
    for p, l, d in ends: q = R.uniform(.92, 1.08, 3); rad = .30 + l * .30; L += clump(R, p + V(0, 0, -.16 * rad), (rad * 1.05, rad * 1.05, rad * 1.30), n, [c * q[i] for i, c in enumerate(col)], .155, crown, core=0, droop=.7)
    for i in range(26):       # the weeping twigs
        p, l, d = ends[R.randint(len(ends))]; a = R.uniform(0, 6.28); rad = .30 + l * .30; q = p + V(math.cos(a) * rad * .8, math.sin(a) * rad * .8, -.2 * rad); h = R.uniform(.6, 1.0); Q = np.array([q, q + V(math.cos(a) * .10, math.sin(a) * .10, -h * .5), q + V(math.cos(a) * .12, math.sin(a) * .12, -h)]); L.append(tube(Q, [.006, .004, .002], 3, 3, col=hx('#5a463c'), sway=1)); m = 12; T = np.array([spline(Q, u) for u in np.linspace(.12, 1, m)]); g = np.arange(m) * 2.4 + a; D = np.stack([np.cos(g) * .7, np.sin(g) * .7, g * 0 - .8], 1); L.append(cards(T, D, D * V(1, 1, 0) + V(0, 0, .5), .085, .14, lerp(col[1], col[2], R.uniform(0, .7, (m, 1))), 1, .2, 1.08))
    return join(L), far(W_, 20400 if two else 10600)
for i, (H, W, lean) in enumerate([(12.2, 2.6, (.1, .05)), (13.4, 2.45, (-.15, .1)), (11.4, 2.35, (.2, -.1))]): want('pine_%d' % (i + 1)) and O.add('pine_%d' % (i + 1), *spruce(11 + i, H, W, lean))
for i, (H, W) in enumerate([(9.8, 5.2), (9.2, 5.0), (10.6, 5.7)]): want('oak_%d' % (i + 1)) and O.add('oak_%d' % (i + 1), *oak(31 + i, H, W))
for i, (H, W, two) in enumerate([(11.6, 2.4, False), (12.4, 2.3, True), (10.8, 2.5, False)]): want('birch_%d' % (i + 1)) and O.add('birch_%d' % (i + 1), *birch(51 + i, H, W, two))
for kind, k in (('pine', 1.10), ('oak', 1.10), ('birch', .85)): want('stump_' + kind) and O.add('stump_' + kind, *TM.stump(kind, k, rough=split if kind == 'birch' else None, over=(lambda p, c: white(p, c, TM.KIND['birch']['bark'])) if kind == 'birch' else None))      # as much larger as the game lays them out than the trees
O.save()

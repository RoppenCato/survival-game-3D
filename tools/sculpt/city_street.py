"""blender -b --factory-startup -P tools/sculpt/city_street.py -- <work>/city_street [names] : what one walks on in the southern town (Angus, GD's order E2, 2026-12-29): plank streets as Novgorod's,
cobbles and flags, wide stairs, terrace walls, gutters, bridges, the quays and their crane, the market cross. What stands against a slope or the water (terraces, quays, stairs) has its TOP at 0 and
reaches down into the ground, so that one piece serves every height; what lies on the ground lies at 0. Long things run along x with their face to -y."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import city_stone as S
from city_house import *
def bent(deg, long):
    """a length's own measures: u along it, z up, h out of its face; bend in degrees, over nought: it goes round what is behind it"""
    t = math.radians(deg); R_ = long / t if t else 0
    def W(u, z, h):
        u, z, h = np.broadcast_arrays(np.asarray(u, float), np.asarray(z, float), np.asarray(h, float))
        if not t: return np.stack([u, -h, z], -1)
        a = u / R_; return np.stack([np.sin(a) * (R_ + h), R_ - np.cos(a) * (R_ + h), z], -1)
    return W
def flat2(W, u, h): return W(np.array([float(u)]), np.array([0.]), np.array([float(h)]))[0][:2]
def told(name, kind, f, **o):
    if want(name): r = Row(name); r.update(kind=kind, **o); f(r); keep(r)
def seg(r, W, u0, u1, h, half, z0, z1, n=4):
    e = np.linspace(u0, u1, n + 1)
    for a, b in zip(e[:-1], e[1:]): r.wall(*flat2(W, a, h), *flat2(W, b, h), half, z0, z1)
def strip(r, W, u0, u1, h0, h1, z, n=4):
    e = np.linspace(u0, u1, n + 1); [r.stand([flat2(W, a, h1), flat2(W, b, h1), flat2(W, b, h0), flat2(W, a, h0)], z) for a, b in zip(e[:-1], e[1:])]
# --- streets of plank: split logs laid close over three beams, 4 m along y, so that a street is laid by setting them one after another
def plankstreet(seed, wide, long=4.0, n=None):
    R = rs(seed); n = n or int(long / .245); L = [log((x, -long / 2 - .12, -.10), (x, long / 2 + .12, -.10), .12, .12, '#5d4d3b', seed + i, 6, 2) for i, x in enumerate(np.linspace(-wide / 2 + .35, wide / 2 - .35, 3))]; y = -long / 2 + (np.arange(n) + .5) * long / n; a, b = wide / 2 + R.uniform(-.13, .13, n), wide / 2 + R.uniform(-.13, .13, n); z = .045 + R.uniform(-.012, .012, n)
    L.append(bars(np.stack([-a, y + R.uniform(-.03, .03, n), z], 1), np.stack([b, y + R.uniform(-.03, .03, n), z + R.uniform(-.015, .015, n)], 1), long / n - .012, .09, Z_, ['#8f8371', '#857865', '#998c78', '#7b6e5c', '#8a7a62'], seed + 9, 6, ch=.02, wob=.010, grain=5, tone=(.84, 1.12))); return L
for i, w in ((1, 3.0), (2, 3.0), (3, 4.4)): both('city_plank_%d' % i, lambda: plankstreet(3001 + i * 7, w), .07, None)
def fan(seed):          # the same going round a corner of thirty degrees, about a point 4.2 m to its right
    R = rs(seed); n = 11; L = []; e = (np.arange(n) + .5) / n - .5; r0, r1 = 2.7, 5.7; c = 4.2
    for k in (.35, 1.5, 2.65): t = np.linspace(-.29, .29, 7); L += [log((c - math.cos(a) * (r0 + k), math.sin(a) * (r0 + k), -.10), (c - math.cos(b) * (r0 + k), math.sin(b) * (r0 + k), -.10), .12, .12, '#5d4d3b', seed + int(k * 9), 6, 1) for a, b in zip(t[:-1:2], t[2::2])]
    for i, q in enumerate(e): a = q * .5236; o = .06 * (i % 2); A = V(c - math.cos(a) * (r1 + R.uniform(-.12, .12)), math.sin(a) * r1, .045 + R.uniform(-.01, .01)); B = V(c - math.cos(a) * (r0 + R.uniform(-.1, .1)), math.sin(a) * r0, .045 + R.uniform(-.01, .01)); L.append(taper(A, B, .5236 * r1 / n - .012, .5236 * r0 / n - .010, .09, ['#8f8371', '#857865', '#998c78', '#7b6e5c'][R.randint(4)], seed + i))
    return L
def taper(A, B, wa, wb, th, c, seed):
    D = unit(B - A); N = np.cross(Z_, D); P = [A - N * wa / 2, B - N * wb / 2, B + N * wb / 2, A + N * wa / 2]; q = np.array([p + V(0, 0, z) for z in (-th / 2, th / 2) for p in P]); s = Skin.of(q, [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)]); return facets(s, np.clip(np.tile(hx(c), (8, 1)) * (.85 + .3 * noise(q[:, 0] * 2 + seed, q[:, 1] * 2))[:, None], 0, 1))
both('city_plankBend_1', lambda: fan(3031), .07, None)
# --- cobbles and flags: patches with ragged edges, to be laid over ground painted with the same stone
def wave(s, seed):          # the courses run crooked, as they were laid
    for q in (s if isinstance(s, list) else [s]): x, y = q.p[:, 0].copy(), q.p[:, 1].copy(); q.p[:, 1] += .16 * np.sin(x * 1.5 + seed) + .07 * np.sin(x * 3.7 + seed * 2); q.p[:, 0] += .12 * np.sin(y * 1.9 + seed * 3)
    return s
def patch(seed, a, b, flags=False):
    k = lambda x, y: (np.abs(x / a) ** 5 + np.abs(y / b) ** 5) < .92 + .5 * (noise(x * 1.3 + seed, y * 1.3) - .5)
    return [wave(S.cobbles(-a, a, -b, b, .02, seed, big=.92, keep=k), seed)] if not flags else [mason(UP_(.02), -a, a, -b, b, seed, pal=FLAG + ['#b0a48e', '#a3988a'], big=2.3, long=(1.0, 1.9), cut=.10, proud=(.006, .028), tilt=.03, warp=0, plain=True, keep=k, trim=True, step=.3, farstep=.5, nick=.35, dirt=.7)]
for i in range(3): both('city_cobble_%d' % (i + 1), lambda: patch(3101 + i * 13, 2.3, 2.3), .07, None)
for i in range(2): both('city_flags_%d' % (i + 1), lambda: patch(3151 + i * 13, 2.4, 2.4, True), .07, None)
# --- wide stairs in a street: their top step at 0, their foot at -rise; they go down toward -y; low walls at their sides with a slab to sit on
def streetstairs(seed, wide, n, r_=.165, t=.42, land=None, deep=None):
    L = []; y = 0.0; z = 0.0; hw = wide / 2; Y = [(0.0, 0.0)]
    for i in range(n):
        d = t if i != land else 1.7; W = lambda u, z_, h, y=y: np.stack(np.broadcast_arrays(np.asarray(u, float), y - np.asarray(h, float), np.asarray(z_, float)), -1); L.append(cope(W, -hw, hw, -.10, d + .03, z - .15, seed + i, .15, .015, 5 if not far_() else 4, pal=FLAG)); L.append(bar((-hw, y - d + .02, z - r_ / 2 - .08), (hw, y - d + .02, z - r_ / 2 - .08), r_, .02, (0, -1, 0), ['#8d8373'], i, 1, grain=0)); y -= d; z -= r_; Y.append((y, z))
    P = np.array(Y); f = lambda y_: np.interp(-np.asarray(y_, float), -P[:, 0], P[:, 1])
    for s in (1, -1):
        U = lambda u, z_, h, s=s: np.stack(np.broadcast_arrays(s * (hw + .2) + np.asarray(h, float) * s, np.asarray(u, float) * 1.0, np.asarray(z_, float) + f(u)), -1)
        for sg in (1, -1): at = (lambda a, b, h, s=s, sg=sg: U(a * sg * s, b, .2 * sg + sg * np.asarray(h, float))); u0, u1 = sorted((sg * s * (y - .25), sg * s * .25)); L.append(mason(at, u0, u1, -1.6 if sg > 0 else -.35, .42, seed + 40 + s + sg, big=1.2, warp=0, weather=worn(-3, 9, .5, .3, seed), farstep=1.2, plain=sg < 0, sink=-99))
        if deep: L.append(mason(lambda a, b, h, s=s: np.stack(np.broadcast_arrays(s * (hw + .33 + np.asarray(h, float)), np.asarray(a, float) * s, np.asarray(b, float)), -1), *sorted((s * (y - .2), s * .25)), -deep, -.9, seed + 80 + s, big=1.4, warp=0, weather=worn(-deep, .2, .5, .7, seed, .5, 1.0), keep=lambda a, b, s=s: b < f(a * s) - 1.15, trim=True, step=.3, farstep=.9, sink=-99))          # down to the yard it stands in
        L.append(cope(U, y - .28, .28, -.2, .2, .41, seed + 50 + s, .12, .05)); L += [pillar(s * (hw + .2), q, float(f(q)) + (-1.4 if q < -1 else -1.0), float(f(q)) + .86, .27, seed + 60 + s) for q in (.1, y - .1)]
    return L
def pillar(x, y, z0, z1, h, seed, cap=True): W = lambda u, z, q: np.stack(np.broadcast_arrays(x + np.asarray(u, float), y - np.asarray(q, float), np.asarray(z, float)), -1); return join([block(W, -h, h, -h, h, z0, z1, seed, 'fblr', big=1.3, warp=0, nick=.2, sink=-99), cope(W, -h - .02, h + .02, -h - .02, h + .02, z1 - .01, seed + 1, .16, .05, 1, ridge=.10)])
def stairs_row(r, wide, n, r_=.165, t=.42, land=None, deep=None):
    y = z = 0.0; hw = wide / 2
    for i in range(n): d = t if i != land else 1.7; r.box(-hw, hw, y - d, y + (.1 if i == 0 else 0), z); y -= d; z -= r_
    e = np.linspace(y - .25, .25, 7)
    for s in (1, -1): [r.wall(s * (hw + .2), a, s * (hw + .2), b, .2, -deep if deep else float((a + b) / 2 / y * z) - 1.6, float(b / y * z) + .55) for a, b in zip(e[:-1], e[1:])]
    r['rise'], r['run'], r['wide'] = rd(-z), rd(-y), wide; r['foot'] = dict(x0=rd(-hw - .5), x1=rd(hw + .5), z0=-.4, z1=rd(-y + .4))
for i, (w, n, l) in enumerate(((4.4, 12, None), (4.4, 24, 12), (3.0, 12, None))): both('city_streetStairs_%d' % (i + 1), lambda: streetstairs(3201 + i * 11, w, n, land=l), .10, None); told('city_streetStairs_%d' % (i + 1), 'stairs', lambda r: stairs_row(r, w, n, land=l))
both('city_wardStair_1', lambda: streetstairs(3271, 4.2, 25, .20, .31, deep=5.4), .10, None); told('city_wardStair_1', 'stairs', lambda r: stairs_row(r, 4.2, 25, .20, .31, deep=5.4))          # steeper: from a castle's lower yard up to its higher one
# --- terrace walls, 10 m from -5 to 5: dressed stone leaning back a little, a breast wall on top; the ground above meets them at 0. Two depths: 5.5 and 10.5 m
def terrace(seed, deep, bend=0.0, long=10.0, ivy_=(), drain=True):
    W = bent(bend, long); lean = lambda z: .07 * -np.minimum(z, 0); F = lambda a, b, h: W(a, b, lean(np.asarray(b, float)) + h); a, b = -long / 2, long / 2; L = [mason(F, a, b, -deep, .02, seed, big=1.55, weather=worn(-deep, .1, .5, .75, seed, .4, 1.0), sink=-99, farstep=2.0)]; B = lambda u, z, h: W(u, z, np.asarray(h, float) - .42)
    L.append(cope(W, a, b, -.30, .07, .0, seed + 3, .17, .05)); L += [block(B, a, b, 0, .42, .16, .92, seed + 4, 'fb', big=1.0, warp=0, nick=.4), cope(B, a, b, 0, .42, .91, seed + 5, .13, .06)]
    if drain:
        for u in (a + 2.1, b - 2.4): p = F(np.array([u]), np.array([-.62]), np.array([0.]))[0]; q = F(np.array([u]), np.array([-.66]), np.array([.42]))[0]; L.append(bar(p, q, .20, .14, Z_, FLAG, seed + 6, 1, grain=0)); L.append(dark(F, u - .05, u + .05, -.68, -.58, .425, '#2c2a26')); s = net(F, u - .22, u + .22, -deep, -.75, .3 if not far_() else 1.2, h=.066); s.c = hx('#5e6340') * (.8 + .5 * noise(s.p[:, 0] * 6 + s.p[:, 1] * 6, s.p[:, 2] * 1.5))[:, None]; L.append(streak(s))
    for u, w, h in ivy_: L.append(ivy(F, u, -deep, h, w, seed + 70, int(h * w * 130)))
    return L
def streak(s):          # the wet below a spout: narrow, ragged, laid close over the stones
    k = noise(s.a * 9, s.b * .8); m = np.abs(s.a - s.a.mean()); i = (k[s.f].mean(1) - m[s.f].mean(1) * 2.0) > .22; s.f = s.f[i]; return s if len(s.f) else None
def drain(seed, cover):
    W = lambda u, z, h: np.stack(np.broadcast_arrays(np.asarray(h, float), np.asarray(u, float), np.asarray(z, float)), -1); L = [cope(W, -2, 2, s * .30 - .13, s * .30 + .13, -.10, seed + s, .15, .01, 7 if not far_() else 1) for s in (1, -1)]; q = net(UP_(-.09), -.20, .20, -2, 2, .2 if not far_() else 1); q.c = hx('#4f5a58') * (.8 + .4 * noise(q.p[:, 1] * 4, q.p[:, 0] * 4))[:, None]; L.append(q); return L + [cope(W, y - .42, y + .42, -.42, .42, .03, seed + 9 + i, .08, .0, 1, pal=FLAG) for i, y in enumerate(cover)]
for nm, d in (('5', 5.5), ('10', 10.5)):
    for i, (suf, b) in enumerate((('_1', 0), ('_2', 0), ('Out30_1', 30), ('In30_1', -30))): both('city_terrace%s%s' % (nm, suf), lambda: terrace(3301 + i * 17 + int(d * 9), d, b, 10.0, ((-2.6, 1.7, d * .62),) if i in (1, 2) else ()), .15, None); told('city_terrace%s%s' % (nm, suf), 'terrace', lambda r: (seg(r, bent(b, 10.0), -5, 5, -.21, .21, -d, 1.04, 1 if not b else 6), seg(r, bent(b, 10.0), -5, 5, -.3, .5, -d, -.02, 1 if not b else 6)), len=10.0, bend=float(b), deep=d)
both('city_terracePier_1', lambda: [pillar(0, .1, -10.5, 1.15, .55, 3401)], .12, None); told('city_terracePier_1', 'terrace', lambda r: r.wall(-.02, .1, .02, .1, .55, -10.5, 1.3), deep=10.5)
# --- a gutter down the middle or the side of a street, 4 m along y, slabs over some of it
both('city_drain_1', lambda: drain(3411, ()), .06, None); both('city_drain_2', lambda: drain(3413, (-1.2, .9)), .06, None)
# --- bridges: a stone arch 11 m long over 5 m of water, its way at 0 in the middle and .55 lower at its ends; a foot bridge of planks 6 m long. Along y
def bridge(seed):
    hw, a, b = 2.05, -5.5, 5.5; up = lambda y: -.55 * (np.abs(np.asarray(y, float)) / 5.5) ** 1.7; o = Hole(0, 5.0, -4.5, -3.1); L = []
    for s in (1, -1):
        F = SD_(s * hw, s); oo = Hole(0, 5.0, -4.5, -3.05); L.append(mason(F, a, b, -4.4, .0, seed + s, [oo], big=1.3, warp=0, keep=lambda x, z: z < up(x) - .06, weather=worn(-4, .3, .5, .5, seed), back=False)); q = net(lambda x, z, h, F=F: F(x, np.minimum(z, up(x) + .02), h), a, b, -4.4, .02, .5, [oo], fine=True); q.c = q.c * .82; L += [q, arch(F, oo, seed + 3 + s, .46, out_=(.06, .10), jambs=False)]
        U = lambda u, z, h, s=s: np.stack(np.broadcast_arrays(s * (hw - .36) + s * np.asarray(h, float), np.asarray(u, float), np.asarray(z, float) + up(u)), -1); n = 11
        for sg in (1, -1): at = (lambda x, z, h, U=U, sg=sg, s=s: U(x * sg * s, z, (.36 if sg > 0 else 0) + sg * np.asarray(h, float))); L.append(mason(at, a, b, -.05, .86, seed + 11 + s + sg, big=1.0, warp=0, weather=worn(-4, .9, .4, .3, seed), sink=-99))
        L.append(cope(U, a, b, 0, .36, .85, seed + 21 + s, .14, .06)); L += [pillar(s * (hw - .18), y, -1.2, float(up(y)) + 1.12, .30, seed + 30 + s) for y in (a, b)]
    if not far_(): L.append(tunnel(SD_(hw), Hole(0, 5.0, -4.5, -3.05), 0, 2 * hw, seed + 40, big=1.6, plain=True, nick=0))
    f = lambda x, y, h: np.stack(np.broadcast_arrays(np.asarray(x, float), np.asarray(y, float), up(y) + np.asarray(h, float)), -1); L.append(mason(f, -hw + .34, hw - .34, a - .02, b + .02, seed + 41, pal=['#a29b8f', '#948e84', '#aea596', '#8a857d'], big=1.2, long=(.9, 1.5), cut=.3, proud=(.004, .026), tilt=.04, warp=0, nick=0, dirt=.62, plain=True, step=.6)); return L
both('city_bridge_1', lambda: bridge(3421), .14, None)
def bridge_row(r):
    up = lambda y: -.55 * (abs(y) / 5.5) ** 1.7; e = np.linspace(-5.5, 5.5, 9); [r.stand([(-1.75, a), (1.75, a), (1.75, b), (-1.75, b)], [up(a), up(a), up(b), up(b)]) for a, b in zip(e[:-1], e[1:])]; [r.wall(s * 1.87, a, s * 1.87, b, .19, -1.2, 1.0) for s in (1, -1) for a, b in zip(e[:-1], e[1:])]; [r.wall(-2.05, y, 2.05, y, 1.4, -4.5, -.7) for y in (-4.0, 4.0)]
told('city_bridge_1', 'bridge', bridge_row, len=11.0, wide=3.4, span=5.0)
def footbridge(seed): R = rs(seed); n = 24; y = -3 + (np.arange(n) + .5) * .25; z = lambda q: .28 * (1 - (np.asarray(q) / 3) ** 2) - .28; e = np.linspace(-3, 3, 7); return [bars([(s * .62, a, float(z(a)) - .20) for s in (1, -1) for a in e[:-1]], [(s * .62, b, float(z(b)) - .20) for s in (1, -1) for b in e[1:]], .22, .24, Z_, TIMB['dark'], seed, 2), bars([(-.92 + R.uniform(-.04, .04), q, float(z(q)) - .035) for q in y], [(.92 + R.uniform(-.04, .04), q, float(z(q)) - .035) for q in y], .235, .06, Z_, OAKG, seed + 1, 4), bars([(s * .84, q, -.35) for s in (1, -1) for q in (-2.7, -.9, .9, 2.7)], [(s * .88, q, float(z(q)) + .98) for s in (1, -1) for q in (-2.7, -.9, .9, 2.7)], .11, .11, (1, 0, 0), TIMB['dark'], seed + 2, 3), *[log((s * .88, a, float(z(a)) + .95), (s * .88, b, float(z(b)) + .95), .045, .045, '#7d6a50', seed + 3, 7, 3) for s in (1, -1) for a, b in zip(e[:-1], e[1:])]]
both('city_footbridge_1', lambda: footbridge(3433), .07, None); told('city_footbridge_1', 'bridge', lambda r: ([r.stand([(-.9, a), (.9, a), (.9, b), (-.9, b)], [float(.28 * (1 - (q / 3) ** 2) - .28) for q in (a, a, b, b)]) for a, b in ((-3, -1.5), (-1.5, 0), (0, 1.5), (1.5, 3))], [r.wall(s * .88, -3, s * .88, 3, .06, -.4, 1.0) for s in (1, -1)]), len=6.0, wide=1.7)
# --- the quays: their flags at 0, their face to -y going 5 m down into the water; the land comes to meet them 3.2 m in
PAVE = dict(pal=FLAG + ['#a3988a'], big=2.0, proud=(.004, .020), tilt=.02, warp=0, plain=True, nick=.3, step=.5, dirt=.68)
def quay(seed, bend=0.0, long=10.0, rings=True):
    W = bent(bend, long); a, b = -long / 2, long / 2; F = lambda u, z, h: W(u, z, .06 * -np.minimum(np.asarray(z, float), 0) + np.asarray(h, float)); w = worn(-1.6, .1, .8, .6, seed, .2, 1.1); L = [mason(F, a, b, -5.0, -.02, seed, big=1.9, weather=w, sink=-3.0)]; L.append(cope(W, a, b, -.78, .06, -.24, seed + 1, .24, .03, 9 if not far_() else 3)); G = lambda x, y, h: W(np.asarray(x, float), np.asarray(h, float) - .015, -np.asarray(y, float)); L.append(mason(G, a, b, .76, 3.2, seed + 2, **PAVE))
    if rings and not far_():
        for u in (a + 2.5, b - 2.5): p = F(np.array([u]), np.array([-.85]), np.array([.05]))[0]; t = np.linspace(0, 6.2832, 15); L.append(tube([p + V(math.cos(q) * .13, -.05, -.10 + math.sin(q) * .13) for q in t], np.full(15, .018), 6, col=hx('#4b4744')))
    return L
for suf, bd in (('_1', 0), ('_2', 0), ('Out30_1', 30), ('In30_1', -30)): both('city_quay' + suf, lambda: quay(3441 + bd + len(suf) * 3 + int(suf[-1]) * 11, bd), .14, None); told('city_quay' + suf, 'quay', lambda r: (seg(r, bent(bd, 10.), -5, 5, -.3, .3, -5, -.05, 1 if not bd else 6), strip(r, bent(bd, 10.), -5, 5, -3.2, .06, 0, 1 if not bd else 5)), len=10.0, bend=float(bd), deep=5.0)
def quaysteps(seed):          # a stair let into the quay's edge, down to the boats: 10 m of quay, the steps along it
    L = []; W = bent(0, 10.); w = worn(-1.6, .1, .8, .6, seed, .2, 1.1); n = 11; x0, t, r_, x1 = -2.4, .40, .20, 4.3; line = lambda x: np.where((x < x0) | (x > x1), 0, np.where(x > x0 + n * t, -n * r_, -np.ceil((x - x0) / t + 1e-6) * r_)); F = lambda u, z, h: W(u, z, .06 * -np.minimum(np.asarray(z, float), 0) + np.asarray(h, float)); L.append(mason(F, -5, 5, -5, -.02, seed, big=1.7, weather=w, sink=-99, keep=lambda a, b: b < line(a) - .03 - .17 * ((a > x0 - .05) & (a < x1 + .05)), back=False)); D_ = [(-5, 5)] if not far_() else [(-5, x0)] + [(x0 + i * t, x0 + (i + 1) * t) for i in range(n)] + [(x0 + n * t, x1), (x1, 5)]
    for a, b in D_:          # from afar a stretch for every step, or its edge ran slanting between two far points and one saw through
        q = net(F, a, b, -5, 0, .2 if not far_() else 2, h=-.02); q.p[:, 2] = np.minimum(q.p[:, 2], line(np.clip(q.a, a + .01, b - .01) if far_() else q.a) - .03); q.c = q.c * (.62 if far_() else 1); w(q) if far_() else None; L.append(q)
    B = lambda a, b, h: W(a, b, -1.35 + np.asarray(h, float)); L.append(mason(B, -5, 5, -5, -.02, seed + 1, big=1.7, weather=w, sink=-3.0))
    L += [cope(W, x0 + i * t - .01, x0 + (i + 1) * t + .02, -1.36, .03 + .06 * (i + 1) * r_, -(i + 1) * r_ - .20, seed + 10 + i, .20, .02, 1) for i in range(n)]; L.append(cope(W, x0 + n * t - .01, x1 + .02, -1.36, .03 + .06 * n * r_, -n * r_ - .20, seed + 30, .20, .02, 2)); L.append(mason(SD_(x1, -1), -1.36, .02, -5, -.02, seed + 31, big=1.6, weather=w)); L.append(mason(SD_(x0, 1), -.02, 1.36, -1.2, -.02, seed + 32, big=1.6)); L.append(cope(W, -5, x0, -.78, .06, -.24, seed + 2, .24, .03, 3)); L.append(cope(W, x1, 5, -.78, .06, -.24, seed + 2, .24, .03, 1)); L.append(cope(W, x0 - .02, x1 + .02, -2.0, -1.33, -.24, seed + 3, .24, .02, 7)); G = lambda x, y, h: W(np.asarray(x, float), np.asarray(h, float) - .015, -np.asarray(y, float)); return L + [mason(G, -5, x0, .76, 2.0, seed + 4, **PAVE), mason(G, x1, 5, .76, 2.0, seed + 6, **PAVE), mason(G, -5, 5, 1.98, 3.2, seed + 5, **PAVE)]
both('city_quayStairs_1', lambda: [k for k in quaysteps(3461) if k is not None], .14, None)
def qs_row(r): r.box(-5, 5, 1.33, 3.2, 0); r.box(-5, -2.4, -.06, 1.34, 0); r.box(4.3, 5, -.06, 1.34, 0); [r.box(-2.4 + i * .4, -2.4 + (i + 1) * .4 + (0 if i < 10 else 2.3), 0, 1.34, -(i + 1) * .2) for i in range(11)]; r.wall(-5, .3, -2.7, .3, .3, -5, -.05); r.wall(4.6, .3, 5, .3, .3, -5, -.05); r.wall(-5, 1.65, 5, 1.65, .3, -5, -.05)
told('city_quayStairs_1', 'quay', qs_row, len=10.0, bend=0.0, deep=5.0)
def woodquay(seed, wide=4.0):          # a quay of timber on piles, 8 m along x, standing out from the land
    R = rs(seed); n = 32; x = -4 + (np.arange(n) + .5) * .25; P = [(u, v) for u in (-3.6, -1.2, 1.2, 3.6) for v in (-wide / 2 + .15, wide / 2 - .3)]; L = [log((u + R.uniform(-.05, .05), v, -5.0), (u, v, .55 if v < 0 and i % 4 != 2 else -.1), .17, .155, ('#6b5a45', '#5f4f3d')[i % 2], seed + i, 9, 6) for i, (u, v) in enumerate(P)]
    L += [bars([(u, -wide / 2 - .05, -.22) for u in (-3.6, -1.2, 1.2, 3.6)], [(u, wide / 2, -.22) for u in (-3.6, -1.2, 1.2, 3.6)], .22, .24, (1, 0, 0), TIMB['dark'], seed + 20, 4), bars([(-4.05, v, -.04 - .0) for v in (-wide / 2 + .5, .3, wide / 2 - .5)], [(4.05, v, -.04) for v in (-wide / 2 + .5, .3, wide / 2 - .5)], .16, .10, Z_, TIMB['dark'], seed + 21, 5), bars(np.stack([x, np.full(n, -wide / 2) + R.uniform(-.06, .04, n), np.full(n, -.03)], 1), np.stack([x, np.full(n, wide / 2.), np.full(n, -.03)], 1), .238, .06, Z_, OAKG, seed + 22, 6, wob=.006, tone=(.84, 1.1)), bars([(u, -wide / 2 + .15, -2.6) for u in (-3.6, 1.2)], [(u + 2.4, -wide / 2 + .15, -.4) for u in (-3.6, 1.2)], .14, .12, (0, -1, 0), TIMB['dark'], seed + 23, 3)]; return L
both('city_quayWood_1', lambda: woodquay(3471), .09, None); told('city_quayWood_1', 'quay', lambda r: (r.box(-4, 4, -2, 2, 0), [r.wall(u - .01, -1.85, u + .01, -1.85, .17, -5, .55) for u in (-3.6, -1.2, 3.6)]), len=8.0, wide=4.0, deep=5.0)
def rope(r_, z): t = np.linspace(0, 6.2832 * 3.2, 48 if not far_() else 14); return tube([V(math.cos(a) * r_ * 1.10, math.sin(a) * r_ * 1.10, z + a * .0085) for a in t], np.full(len(t), .022), 5 if not far_() else 3, col=hx('#b09a72'))
both('city_bollard_1', lambda: [lt_([(.17, -.5), (.17, .10), (.14, .45), (.20, .52), (.21, .60), (.12, .66), (.01, .67)], '#8f877a'), rope(.17, .22)], .05, None); both('city_bollard_2', lambda: [log((0, 0, -.6), (0, 0, .72), .15, .14, '#6b5a45', 5, 9, 4), rope(.165, .30)], .05, None)
# --- the crane on the quay: a post that turns, its arm out over the water, a wheel one treads
def crane(seed):
    c = TIMB['dark']; L = [block(lambda u, z, h: np.stack(np.broadcast_arrays(np.asarray(u, float), -np.asarray(h, float), np.asarray(z, float)), -1), -1.9, 1.9, -1.9, 1.9, -1.0, .32, seed, 'fblrt', big=1.6, warp=0, nick=.2), log((0, 0, .3), (0, 0, 7.0), .24, .20, '#5d4a3a', seed, 12, 10)]
    L += [bars([(sx * 1.55, sy * 1.55, .36) for sx in (1, -1) for sy in (1, -1)], [(0, 0, 3.4)] * 4, .19, .19, (0, 0, 1), c, seed + 1, 5), bars([(-1.7, 0, .42), (0, -1.7, .42)], [(1.7, 0, .42), (0, 1.7, .42)], .24, .22, Z_, c, seed + 2, 4)]
    L += [bar((0, 2.9, 4.6), (0, -4.6, 8.0), .30, .26, (1, 0, 0), c, seed + 3, 9), bar((0, .1, 3.5), (0, -2.7, 7.05), .20, .20, (1, 0, 0), c, seed + 4, 5), bar((0, -.1, 6.9), (0, 2.5, 4.9), .18, .18, (1, 0, 0), c, seed + 5, 4)]
    # its tread wheel
    r_ = 1.75; y0, z0 = 2.35, 3.0; n = 20 if not far_() else 9; e = np.linspace(0, 6.2832, n + 1); p = lambda a, x, r=r_: (x, y0 + math.cos(a) * r, z0 + math.sin(a) * r)
    for x in (-.55, .55): L += [bars([p(a, x) for a in e[:-1]], [p(b, x) for b in e[1:]], .20, .07, (1, 0, 0), OAKG, seed + 6, 1, grain=0), bars([p(a, x, .1) for a in e[:-1:max(1, n // 8)]], [p(a, x) for a in e[:-1:max(1, n // 8)]], .10, .08, (1, 0, 0), OAKG, seed + 7, 2, grain=0)]
    m = 48 if not far_() else 0; q = np.linspace(0, 6.2832, m + 1)[:-1] if m else []; L.append(bars([p(a, -.55, r_ - .02) for a in q], [p(a, .55, r_ - .02) for a in q], .20, .035, Z_, OAKG, seed + 8, 1, grain=0)) if m else None
    L += [log((-.95, y0, z0), (.95, y0, z0), .10, .10, '#6b5645', 3, 8, 2), bars([(s * .82, y0 - .1, z0 + .0) for s in (1, -1)], [(s * .30, .2, 4.4) for s in (1, -1)], .15, .15, (1, 0, 0), c, seed + 9, 3), bars([(s * .82, y0, z0 - .25) for s in (1, -1)], [(s * .82, y0 + .15, z0 + 2.1) for s in (1, -1)], .15, .15, (1, 0, 0), c, seed + 10, 3)]
    L += [cord([V(.0, -4.45, 7.85), V(0, -4.47, 5.4), V(0, -4.45, 3.1)], .028), cord([V(.0, -4.3, 8.02), V(0, -1.0, 6.75), V(.25, y0 - .1, z0 + .1)], .025), lt2(V(0, -4.45, 7.9), .16)]; b = [bar((-.45, -4.45, 2.35), (.45, -4.45, 2.35), .55, .5, Z_, ['#b7a077'], seed + 11, 2, ch=.10), cord([V(-.35, -4.45, 2.6), V(0, -4.45, 3.1), V(.35, -4.45, 2.6)], .018), bar((-.2, -4.45, 2.35), (-.2, -4.45, 2.36), .58, .53, (0, -1, 0), ['#8a7450'], 4)]; L += b[:2]
    L += [q for q in shift(turned([k for k in roof(1.15, -1.4, 1.4, 0, .85, seed + 12, 'board', .25, 'dark', inside=True, horns=False) if k is not None]), V(0, y0 + .1, z0 + 2.05))]; return [k for k in L if k is not None]
def lt2(p, r_): s = lathe([(r_ * .3, -.05), (r_, -.05), (r_ * .8, 0), (r_, .05), (r_ * .3, .05)], 12, hx('#5a4a3a')); s.p = np.stack([s.p[:, 2], s.p[:, 0], s.p[:, 1]], 1) + p; s.n = np.stack([s.n[:, 2], s.n[:, 0], s.n[:, 1]], 1); return s
both('city_crane_1', lambda: crane(3481), .12, None); told('city_crane_1', 'crane', lambda r: (r.wall(-1.9, 0, 1.9, 0, 1.9, -1, .33), r.wall(-.02, 0, .02, 0, .24, 0, 7), [r.wall(sx * 1.4, sy * 1.4, sx * .5, sy * .5, .12, .3, 2.6) for sx in (1, -1) for sy in (1, -1)], r.wall(0, .65, 0, 4.1, .65, 1.2, 5)), foot=dict(x0=-1.9, x1=1.9, z0=-4.2, z1=1.9), over=dict(x0=-1.9, x1=1.9, z0=-4.2, z1=4.8))
# --- the market's cross: a stone with beasts cut in it, on three round steps
def mcross(seed):
    L = []
    for i, (r_, z) in enumerate(((1.9, .24), (1.4, .48), (.92, .74))): t = np.arange(12 if not far_() else 8); n = len(t); a = t / n * 6.2832; L += [mason(lambda u, b, h, r_=r_: np.stack(np.broadcast_arrays(np.sin(np.asarray(u, float) / r_) * (r_ + h), -np.cos(np.asarray(u, float) / r_) * (r_ + h), np.asarray(b, float)), -1), -math.pi * r_, math.pi * r_, z - .30 - (.3 if i == 0 else 0), z - .08, seed + i, big=1.3, warp=0, plain=True), cope(lambda u, zz, h, r_=r_: np.stack(np.broadcast_arrays(np.sin(np.asarray(u, float)) * (r_ + np.asarray(h, float)), -np.cos(np.asarray(u, float)) * (r_ + np.asarray(h, float)), np.asarray(zz, float)), -1), 0, 6.2832, -.62, .03, z - .10, seed + 5 + i, .10, .02, n)]
    L.append(lt_([(.9, .70), (.6, .745), (.01, .75)], '#a39a88')); P = np.array([(-.22, 0), (.22, 0), (.17, 2.05), (.62, 2.0), (.66, 2.45), (.20, 2.42), (.24, 3.0), (0, 3.12), (-.24, 3.0), (-.20, 2.42), (-.66, 2.45), (-.62, 2.0), (-.17, 2.05)]); L += plate(P, .24, '#b3a994', V(0, 0, .74), seed)
    if not far_():
        t = np.linspace(0, 2.0, 70)
        for s in (1, -1):
            for ph, c in ((0, '#8c3f2d'), (math.pi, '#3a3430')): x = .10 * np.sin(t * 7.5 + ph); L.append(ribbon(np.stack([x, np.full(70, -.123 * s), .84 + t], 1), .036, np.full(70, .008), c, V(0, -s, 0)))
            a = np.linspace(0, 6.2832, 30); L.append(ribbon(np.stack([np.cos(a) * .34, np.full(30, -.123 * s), 2.97 + np.sin(a) * .34], 1), .04, np.full(30, .010), '#8c3f2d', V(0, -s, 0)))
    r_ = np.linspace(0, 6.2832, 25); L.append(bars([(math.cos(a) * .52, 0, 2.97 + math.sin(a) * .52) for a in r_[:-1]], [(math.cos(a) * .52, 0, 2.97 + math.sin(a) * .52) for a in r_[1:]], .10, .15, (0, 1, 0), ['#ada38f'], seed, 1, grain=0)); return L
both('city_marketCross_1', lambda: mcross(3491), .09, None); told('city_marketCross_1', 'cross', lambda r: ([r.box(-k * .92, k * .92, -k * .92, k * .92, z) for k, z in ((1.9, .24), (1.4, .48))], r.wall(-.3, 0, .3, 0, .3, 0, 3.9)), foot=dict(x0=-1.95, x1=1.95, z0=-1.95, z1=1.95))
O.save()

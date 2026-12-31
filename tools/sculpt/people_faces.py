"""The faces of the villages (Robin, 2026-12-28: "Start with faces"): a head for each villager who shared one with others until then, made after
that person's first portrait (tools/art/portraits/faces.js, in git until 2026-12-28; the portraits are made from these heads now), so that the figure and the picture beside the talk are the same person. Read by people.py,
which knows `Head`, `mesh`, `swept` and the rest; the meshes are head_<name> and head_<name>_hair, and head_m1 to head_f3 stay for everybody else.

A person is one row in FOLK: seed, measures (those of FACE in people_kit.py), hair and beard. Lengths in centimetres, the chin at 0, the crown at 27,
x to the left of the one it is, y backwards. If a portrait is changed the row must follow, and the other way round."""
# ---------------------------------------------------------------- colours: the portraits' own, dark, middle and light
FAIR_S = dict(skin='#e0ad8a', deep='#b27a64', red='#d07f68'); WIND_S = dict(skin='#cf9672', deep='#a06a50', red='#bf7056'); PALE_S = dict(skin='#e8bb9c', deep='#bd8a76', red='#d98c78'); TAN_S = dict(skin='#c48660', deep='#935840', red='#bb6248')
GREYS = ('#77716a', '#a8a198', '#cfc9be')
# ---------------------------------------------------------------- hair
def manline(z0, side=10.0, nape=6.0, back=0.0, peak=.6):
    """a man's hairline by the angle from his nose; back: how far it has gone back over the temples"""
    return curve([(0, z0 - peak * .5 + back * .35), (.18, z0 + back * .5), (.45, z0 + peak + back), (.66, z0 + peak + back), (.84, z0 - 1.6 + back * .6), (1.02, 16.6 + back * .3), (1.30, 15.2), (1.42, side + 1.5), (1.56, side + 1.5), (1.66, 14.5), (1.92, 12.2), (2.1, nape + 2), (2.5, nape), (3.2, nape)])
def some(h, k, cols=None):
    """now and then a lock going grey: half its own colour, half grey"""
    return tuple(lerp(a, hx(q), .55) for a, q in zip(cols if cols is not None else h.cols, GREYS)) if k and h.R.rand() < k else cols
def combed(h, n=11, start=1.02, lift=2.1, grey=0.0, knot=None, close=.7):
    """locks laid back over the skull, to the nape or into a knot; close: how near the skull they end"""
    for i in range(n):
        t0 = lerp(-1.08, 1.08, i / (n - 1)) + h.R.uniform(-.06, .06); a = h.on(t0, start - .10 * abs(t0), .4)
        Q = [a, h.touch(a + V(t0 * .8, 3.0, 3.4), lift), h.touch(a + V(t0 * 2.2, 8.0, 4.4), lift), h.touch(a + V(t0 * 3.6, 13.5, .5), lift * .9), h.touch(a + V(t0 * 3.0, 17.5, -5.5 - 3 * (close < .5)), lift * close)] if knot is None else [a, h.touch(lerp(a, knot, .3) + V(0, 0, 4), lift * .75), h.touch(lerp(a, knot, .65) + V(0, 0, 4), lift * .8), knot]
        h.strand(Q, [.25, .85, 1.0, .85, .10] if knot is None else [.3, .85, .95, .5], [.12, .34, .42, .34, .05] if knot is None else [.12, .30, .36, .3], lambda p: p - C0, 8, cols=some(h, grey))
def nape(h, n=13, ln=8.0, grey=0.0, spread=1.52, wave=.3, up=.95):
    """what hangs at the ears and the nape, short"""
    for i in range(n):
        u = lerp(-1, 1, i / (n - 1)); a_ = math.pi + u * spread; a = h.on(a_, 1.68 - .22 * abs(u), up); o = V(math.sin(a_), -math.cos(a_), 0); l = ln * h.R.uniform(.86, 1.14) * (1 - .25 * abs(u))
        h.strand([a, a + o * .5 + V(0, 0, -l * .35), a + o * .25 * (1 - abs(u)) + V(0, 0, -l * .7), a - o * (.5 + h.R.uniform(-wave, wave)) + V(0, 0, -l)], [1.0, 1.45, 1.25, .08], [.4, .55, .45, .05], o, 6, cols=some(h, grey))
def mane(h, n=17, ln=18.0, grey=0.0, spread=1.62, wave=.8):
    """long hair, loose down to the shoulders, in two layers"""
    for row in (0, 1):
        for i in range(n):
            u = lerp(-1, 1, (i + .5 * row) / (n - .5)); a_ = math.pi + u * spread; o = V(math.sin(a_), -math.cos(a_), 0); a = h.touch(V(8 * o[0], 1.6 + 9 * o[1], 16.2 - 1.4 * abs(u) + h.R.uniform(-.8, .8)), .8 + .5 * row); l = ln * h.R.uniform(.88, 1.10) - 2.2 * row * h.R.rand(); w = h.R.uniform(-wave, wave)
            h.strand([a + V(0, 0, 1.6), a + o * .6 + V(w * .3, 0, -l * .25), a + o * (.35 + .4 * abs(u)) + V(w * .6, 0, -l * .58), a + o * (.9 + .5 * row) + V(-w * .8, -1.2 * (abs(u) > .8), -l)], [.7, 1.4, 1.3, .08], [.3, .5, .42, .05], o, 7, cols=some(h, grey))
def tail(h, ln=9.0, r=1.0, tie='#7a5a3a'):
    """tied behind: the knot, and what hangs from it. Its place is the knot of `combed`"""
    kn = V(0, 12.5, 17.0); g = lock([kn + V(0, -.2, .5), kn + V(0, 1.4, -.9)], [1.4 * r, 1.3 * r], [1.3 * r, 1.2 * r], (0, 0, 1), 2, 0, 8); g.paint(hx(tie)); h.H.append(g)
    for i in range(7): a = i / 7 * 6.283; h.strand([kn + V(0, 1.0, -.4), kn + V(math.cos(a) * 1.1 * r, 2.0 + math.sin(a) * .7, -.27 * ln), kn + V(math.cos(a) * 1.3 * r, 1.4 + math.sin(a) * .7, -.62 * ln), kn + V(math.cos(a) * .7 * r, .6, -ln + h.R.uniform(-1.2, 1.2))], [.8 * r, 1.1 * r, .95 * r, .06], [.7 * r, .9 * r, .7 * r, .05], (0, 1, .2), 6)
def sideplaits(h, r=.85, ln=16.0, tie='#a5392f'):
    """a thin plait from each temple, before the shoulder"""
    for q in (-1, 1): h.braid([h.on(q * .95, 1.12, 1.3), h.on(q * 1.36, 1.34, 1.7), V(q * 9.7, .6, 10.5), V(q * 9.9, .0, 5.0), V(q * 9.6, -1.6, 12.5 - ln)], r, 15, up=lambda p, q=q: V(q * 3, -.6, 0), tie=tie, taper=.25, seg=3)
def headband(h, cols, width=1.9, front=1.12, fall=.30, lift=.30, fields=()):
    """a woven band round the head, over the hair"""
    P = [h.touch(C0 + V(math.sin(a) * math.sin(f), -math.cos(a) * math.sin(f), math.cos(f)) * 12, lift + .30 * ss(.7, 1.6, abs(a)), fields) for a in np.linspace(-math.pi, math.pi, 41) for f in (front + fall * (1 - math.cos(a)) / 2,)]
    P[-1] = P[0]; g = band(P, V(0, 0, width), lambda p: V(p[0], p[1] - 1.6, .25 * (p[2] - 17)), weave('zig', cols, 2.4), th=.42); h.L.append(g)
def parted(h, line, cols, thick=1.35, amp=.85, n=10):
    """a woman's hair parted in the middle and drawn back over the ears to the nape"""
    h.cols = tuple(hx(q) for q in cols); h.hair(cols, (0, .80, -.62), lambda a, Z: thick, line, 2000, n, amp, part=.8, edge=.3); h.hg = h.g
    for q in (-1, 1):
        for i in range(7):      # from the parting along the brow, down over the temple and back to the nape
            t = i / 7; a = h.on(q * lerp(.05, .16, t), lerp(1.17, .45, t), .35 + .2 * t); b = h.on(q * lerp(.62, .95, t), lerp(1.17, .66, t), thick * .8 + .35 - .55 * t); c = h.on(q * lerp(1.18, 1.45, t), lerp(1.30, .98, t), thick + .35)
            h.strand([a, b, c, h.touch(V(q * lerp(8.8, 8.0, t), lerp(4.0, 8.0, t), lerp(12.0, 15.5, t)), thick + .3), h.touch(V(q * 5.2, 11, lerp(8.6, 12.0, t)), thick), V(q * .8, 11.4, 8.4)], [.18, .85, 1.05, 1.0, .85, .5], [.08, .26, .34, .36, .34, .3], lambda p: p - C0, 10)
def loose(h, k=1.0):
    """what the wind took, before the ears"""
    for q, u in ((1, 1.0), (-1, .8)): h.strand([h.on(q * .78, 1.16, .5), h.touch(V(q * 8.6, -3.6, 15.4), 1.0), h.touch(V(q * 8.5, -3.4, 12.2), 1.15), h.touch(V(q * 8.2, -4.4, 9.6 - 1.2 * k * u), .85), h.touch(V(q * 7.4, -4.6, 8.2 - 2.6 * k * u), .95)], [.10, .30, .34, .26, .03], [.08, .18, .18, .13, .02], (q, -.8, .1), 9)
def onbreast(L):
    w = blend((1.60, 'Head'), (1.50, 'Spine2'), (1.30, 'Spine2'))
    for g in L: g.wt = w
def plait(h, q=1, r=2.3, ln=33.0, n=21, tie='#a2402f'):
    """one plait from the nape over a shoulder (q 1: the left) down the breast"""
    k = ln / 33.0; P = [V(0, 11.6, 9.0), V(q * 3.6, 10.6, 4.4), V(q * 8.0, 5.5, -.8), V(q * 9.4, -3.2, -5.4), V(q * 8.8, -11.6, -12.5), V(q * 8.0, -15.2, lerp(-14, -22.0, k)), V(q * 7.0, -14.4, -ln)]; onbreast(h.braid(P, r, n, up=lambda p: V(p[0] * .35, p[1] - 2, 6 if p[2] > -8 and p[1] > -8 else 0), tie=tie, seg=5))
def plaits(h, r=1.75, ln=29.0, n=19, tie='#c0a05c'):
    """two, from behind the ears down the breast"""
    for q in (-1, 1): l = ln + (1.5 if q > 0 else 0); P = [h.touch(V(q * 8, 4.6, 13.5), 1.0), V(q * 9.4, 4.0, 8.0), V(q * 9.4, .5, 1.5), V(q * 9.0, -5.0, -5.0), V(q * 8.2, -12.0, -12.0), V(q * 7.6, -15.6, -20), V(q * 7.0, -15.4, -l)]; onbreast(h.braid(P, r, n, up=lambda p, q=q: V(q * 3, p[1] - 2, 3 if p[1] > -8 else 0), tie=tie, seg=5))
def crownplait(h, r=1.35):
    """a plait laid round the head"""
    h.braid([h.on(a, .98 + .10 * math.cos(a), 1.75) for a in np.linspace(-math.pi, math.pi, 19)], r, 26, up=lambda p: p - C0, tie=None, taper=0, seg=3)
def templeplaits(h, r=.78):
    """a thin one on each side of the parting, back over the ear"""
    for q in (-1, 1): h.braid([h.on(q * .16, .92, 1.75), h.on(q * .62, 1.02, 1.95), h.on(q * 1.12, 1.16, 2.0), h.on(q * 1.62, 1.28, 2.0), h.on(q * 2.2, 1.46, 1.9), V(q * 2.0, 11.6, 10.6)], r, 15, up=lambda p: p - C0, tie=None, taper=.1, seg=3)
def scarf(h, line, cols, low=0.0, lin=('#a49a86', '#d9d1bd', '#f1ecdd'), ends=(13, 10.5), phase=7.7, deep=.42):
    """a linen cloth over the hair, tied at the nape; low: how far down the brow it sits"""
    h.cols = tuple(hx(q) for q in cols); h.hair(cols, (0, .80, -.62), lambda a, Z: .55, line, 900, 10, .5, part=.3, edge=.5); hr = h.H; h.H = []; h.L += hr
    LD, LM, LL = (hx(q) for q in lin); cb = comb((0, .93, -.42)); ed = curve([(0, 22.6 - low), (.5, 22.0 - low), (.9, 19.8 - low * .7), (1.2, 16.6 - low * .3), (1.5, 12.6), (1.75, 9.0), (2.1, 6.0), (3.2, 4.6)])
    def fold(X, Y, Z): psi, th = cb(X, Y, Z); return deep * (np.abs(np.sin(psi * 5.0 + 3.2 * noise(psi * 1.6, th * 1.2, phase))) ** .8 - .5) * ss(.10, .7, th) * (.35 + .65 * ss(2.4, 1.0, th))
    def t(X, Y, Z): a = az(X, Y); e = Z - ed(a); return (1.05 + .5 * ss(0, 4, e)) * ss(-.5, .5, e) - 2.8 * ss(.1, -.7, e) + .34 * np.exp(-((e - .55) / .5) ** 2) + fold(X, Y, Z) * ss(0, 1.5, e) + 1.3 * np.exp(-((X / 6) ** 2 + ((Y - 11.5) / 4) ** 2 + ((Z - 12) / 5) ** 2))
    def col(q): v = fold(*q.p.T); n = noise(*(q.p.T * .4)); return lerp(lerp(LD, LM, np.clip(.75 + v * 1.6, 0, 1)[:, None]), LL, (ss(.5, .8, n) * .6)[:, None])
    h.shell(t, 2400, col, dest=h.H, bury=1.2); kn = h.touch(V(0, 12, 7.0), .7, (h.g,)); g = Field(kn - 4, kn + 4, .25); g.ell(kn, (1.9, 1.3, 1.5)); g.ell(kn + V(1.7, .1, .5), (1.5, .9, 1.1), .5); g.ell(kn + V(-1.6, .1, .3), (1.4, .9, 1.0), .5); g.push(lambda X, Y, Z: .18 * np.sin(np.arctan2(Z - kn[2], X) * 7)); q = g.mesh(300); q.paint(LM); q.shade(g, .9, (.6, .56, .55), .1); h.H.append(q)
    for s_, ln in ((1, ends[0]), (-1, ends[1])): g = lock([kn + V(s_ * .4, .6, -.4), kn + V(s_ * 2.0, 1.3, -ln * .4), kn + V(s_ * 2.6, .8, -ln * .75), kn + V(s_ * 3.0, 1.3, -ln)], [.9, 1.9, 2.3, 2.6], [.5, .5, .4, .2], (0, 1, .2), 6, .5, 6); g.c = lerp(LD, LM, np.clip(.55 + .7 * noise(g.p[:, 0] * 1.4, g.p[:, 2] * .3), 0, 1)[:, None]); h.H.append(g)
# ---------------------------------------------------------------- beards
def moustache(h, D, tw=1.0, dr=1.0, k=1.0, curl=0.0):
    """tw: how wide, dr: how far it hangs, k: how thick, curl: how far its ends turn up"""
    for q in (-1, 1):
        for i, (x0, zz) in enumerate([(.15, 7.9), (.8, 8.1), (.4, 7.3)]): h.strand([h.touch(V(q * x0, -11.0, zz), .30 + .10 * i), h.touch(V(q * (x0 + 1.5 * tw), -11, zz - .7), .75 * k), h.touch(V(q * (x0 + 3.0 * tw), -10.4, zz - 2.6 * dr), .85 * k), h.touch(V(q * (x0 + 3.6 * tw), -9.6, zz - 5.2 * dr + 3.4 * curl), .75 * k + .5 * curl)], [.45 * k, .90 * k, .75 * k, .07], [.38 * k, .60 * k, .48 * k, .05], (q * .3, -1, .15), 6, 4, D, h.L)
def full(h, cols, ln=8.8, wide=1.0, point=0.0, fork=0.0, thick=.75, grow=.9, grey=0.0, tw=1.0, dr=1.0, curl=0.0, tk=1.0, plaited=0.0):
    """a beard that hangs ln below the chin; wide at its foot or drawn to one point or two; plaited: so much of it more in a plait"""
    D = tuple(hx(q) for q in cols); R = h.R; h.beardshell(cols, thick, 1000, grow); s = (ln / 8.8) ** .6; b = Field((-14, -17, -ln - 3), (14, 4, 13), .32); hang = blend((1.545, 'Head'), (1.40, 'Spine2')) if ln + plaited > 11 else None; N0 = len(h.L)
    b.ell((0, -8.0, .8), (5.6 * min(wide, 1.12), 4.0, 4.2)); rz = max(2.6, ln * .5); zc = -ln * .78 + rz
    for x in ((-2.3, 2.3) if fork else (0,)): b.ell((x, -9.2, zc), ((4.2 * wide * (1 - .42 * point)) if not fork else 2.3, 2.7, rz), 2.0)
    if fork: b.ell((0, -9.0, 0.6), (4.2 * wide, 3.0, 3.4), 2.0)
    for q in (-1, 1): b.chain([(q * 8.0 * lerp(1, h.a['jw'], .6), -1.0, 9.0), (q * 7.4 * lerp(1, h.a['jw'], .8), -1.8, 5.0), (q * 5.0 * wide, -5.6, 2.4)], [.9, 2.1 * min(wide, 1.15), 2.8 * min(wide, 1.15)], 1.4)
    b.ell((0, -12.0, 5.9), (2.3, 1.9, .95), .5, cut=True); gr = lambda X, Y, Z: .55 * (np.abs(np.sin(np.arctan2(X, -(Y - 3)) * 11 + 2.0 * noise(X * .4, Z * .28, 2.0))) ** .6 - .6); b.push(gr); q = b.mesh(1400); q.normals(); g = gr(q.p[:, 0], q.p[:, 1], q.p[:, 2]); q.c = np.clip(lerp(D[0], D[1], np.clip(.6 + g * 1.4, 0, 1)[:, None]), 0, 1); q.shade(b, 1.5, (.55, .5, .5), .05); h.L.append(q)
    for row, (n, z0, l0) in enumerate([(11, 5.6, 6.2 * s), (10, 2.6, 6.6 * s)]):
        for i in range(n):
            u = lerp(-1, 1, (i + .5 * (row % 2)) / (n - 1)) + R.uniform(-.04, .04); au = min(1, abs(u)); o = V(math.sin(u * 1.45), -math.cos(u * 1.45), 0); a = V(7.9 * lerp(1, wide, .7) * math.sin(u * 1.45), -11.3 + 11.0 * au ** 1.8 + row * .2, z0 + 3.7 * au ** 1.6 - (1.9 * max(0, 1 - au / .42) if row == 0 else 0)); l = l0 * (1 - .35 * au); into = 1.9 * (1 + 1.5 * point) - 2.6 * (wide - 1) - (1.6 if fork and au < .5 else 0)
            h.strand([a - o * 1.0 + V(0, 0, .8), a + o * .35 + V(0, 0, -.2 * l), a + o * .4 + V(-u * .3 * into, -.3, -.6 * l), a - o * .1 + V(-u * into, -.7, -1.05 * l)], [.2, 1.2, 1.15, .08], [.08, .52, .45, .05], o, 6, 4, some(h, grey, D), h.L)
    for i in range(6 if fork else 5):
        u = (i - 2.5) / 2.5 if fork else (i - 2) / 2; e = (math.copysign(2.9, u) + u * .5) if fork else u * lerp(.8, .1, point) * wide * 1.6
        h.strand([V(u * 2.0 * wide, -11.0, .6), V(u * 1.9 * wide, -12.3 + .4 * abs(u), -.27 * ln), V(lerp(u * 1.4 * wide, e, .6), -11.6, -.70 * ln), V(e + R.uniform(-.3, .3), -10.6, -ln + (abs(u) * 1.6 if not fork else R.uniform(0, 1)))], [.7, 1.0, .8, .08], [.4, .7, .6, .06], (0, -1, 0), 6, 4, some(h, grey, D), h.L)
    if plaited: h.braid([V(0, -11.6, -.55 * ln), V(0, -12.4, -ln - .15 * plaited), V(.3, -12.2, -ln - .6 * plaited), V(.2, -11.8, -ln - plaited)], 1.7, 9, cols=D, dest=h.L, tie='#a5392f', up=lambda p: V(0, -1, .1))
    moustache(h, D, tw, dr, tk, curl)
    if hang:
        for g in h.L[N0:]: g.wt = hang
def trimmed(h, cols, thick=.42, grow=.35, tw=.8, dr=.45, tk=.62):
    """a beard kept short: nothing that hangs"""
    D = tuple(hx(q) for q in cols); h.beardshell(cols, thick, 1200, grow); moustache(h, D, tw, dr, tk)
# ---------------------------------------------------------------- what a life leaves on a skin
def freckles(h, n=40, col='#a0603f', wide=5.6):
    R = np.random.RandomState(77 + n); c = lerp(hx(h.a['skin']), hx(col), .80)
    for i in range(n): x = R.uniform(-wide, wide); z = 10.4 + R.normal(0, .75) - .05 * abs(x); r = R.uniform(.10, .18); p = h.touch(V(x, -9 + .10 * x * x, z), .03); g = lock([p - V(r, 0, 0), p + V(r, 0, 0)], [r, r], [.03, .03], (x * .12, -1, .1), 1, 0, 4); g.paint(c); h.L.append(g)
def smudge(h, spots, col='#4a3b33'):
    """soot or earth: (x, z, wide, high, how much)"""
    k = h.face; x, y, z = k.p.T; f = ss(-3, -5, y)
    for cx, cz, a, b, m in spots: k.c = lerp(k.c, hx(col), np.clip(np.exp(-((x - cx) / a) ** 2 - ((z - cz) / b) ** 2) * f * m * (.55 + .9 * noise(x * 1.7, y * 1.7, z * 1.7)), 0, 1)[:, None])
# ---------------------------------------------------------------- who they are
DARK, ASHEN, SABLE, HAZEL = ('#23160f', '#46301f', '#6e4d33'), ('#2e231b', '#54402f', '#7c6148'), ('#1d1410', '#3a291d', '#5e4534'), ('#4b3321', '#7c5633', '#b08a55')
RUSSET, SANDY, GRIZZLE, UMBER = ('#55321b', '#8a5829', '#bf8544'), ('#573a20', '#8a6036', '#b98d52'), ('#40352e', '#6f5f52', '#a49586'), ('#2b1d15', '#4c3728', '#75593f')
def brows(c, k=.75): return '#%02x%02x%02x' % tuple(int(255 * k * v) for v in hx(c[0])), c[1]
def man_(seed, cols, line, skin, hair, beard, more=None, **k):
    def f():
        h = Head(seed, **{**dict(line=line, brow=brows(cols), soft=2, tris=3900, stubble=cols[0], stub=.6), **skin, **k}); h.cols = tuple(hx(q) for q in cols); hair(h, cols, line); h.hg = h.g; beard(h, cols); more and more(h); return out_h(h, [chestskin(h.a['skin'])])
    return f
def woman_(seed, cols, line, skin, hair, more=None, **k):
    def f(): h = Head(seed, **dict(FEM, brow=brows(cols, 1.0), line=line, tris=4000, **{**skin, **k})); hair(h, cols, line); more and more(h); return out_h(h, [chestskin(h.a['skin'], .10)])
    return f
def crop(start=1.02, n=11, ln=4.0, grey=0.0, thick=1.15): return lambda h, c, line: (h.hair(c, (0, .75, -.30), lambda a, Z: thick + .4 * ss(20, 25, Z), line, 1400, 8.5, .95), combed(h, n, start, 1.65, grey, None, .45), nape(h, 11, ln, grey, 1.12, .3, .45))
def neck(start=1.02, ln=8.5, grey=0.0, full_=1.55): return lambda h, c, line: (h.hair(c, (0, .75, -.30), lambda a, Z: full_ + .5 * ss(20, 25, Z), line, 1500, 7.5, 1.15), combed(h, 11, start, 2.3, grey), nape(h, 13, ln, grey))
def long(start=1.02, ln=18.0, grey=0.0, full_=1.6): return lambda h, c, line: (h.hair(c, (0, .75, -.30), lambda a, Z: full_ + .5 * ss(20, 25, Z), line, 1500, 7.5, 1.15), combed(h, 11, start, 2.3, grey), mane(h, 15, ln, grey))
def tied(start=.95, ln=8.0, r=.9): return lambda h, c, line: (h.hair(c, (0, .93, .05), lambda a, Z: .95, line, 1300, 9, .8), combed(h, 9, start, 2.0, 0, V(0, 12.5, 17.3)), tail(h, ln, r))
def also(*F): return lambda *a: [f(*a) for f in F]
FOLK = {
    # Gorm, a farmer: the broadest of them, cropped, a beard like a spade
    'gorm': man_(31, DARK, manline(20.4, 12, 7.5, .3, 1.0), WIND_S, crop(1.02, 11, 3.6), lambda h, c: full(h, c, 10.5, 1.30, tw=1.15, dr=1.1, tk=1.1), iris='#4d3524', jw=1.15, jr=1.18, chin=1.2, cb=1.12, br=1.35, nb=1.34, nl=-.15, hump=.35, w=1.06, wj=1.07, lf=.95, eo=.46, et=-.03, browth=1.5, browup=-.25, browin=.05, neck=1.14, age=.6, bag=.4, rosy=.14),
    # Eyvind, a weaver: narrow and pale, the hair gone back at the temples and tied, a thin pointed beard, brows that worry
    'eyvind': man_(32, ASHEN, manline(21.0, 11, 7, 1.7, .4), PALE_S, tied(.88, 8.5, .85), lambda h, c: full(h, c, 7.0, .74, 1.0, thick=.45, grow=.5, tw=.8, dr=.9, tk=.7), iris='#6d5a3a', jw=.87, jr=.84, chin=.84, br=.95, nb=.86, nl=.70, nz=-.55, hump=.35, lf=.9, eo=.60, sunk=.55, neck=.88, browth=.85, browup=.15, browin=.85, age=.35, w=.965, wj=.95),
    # Arnfinn, a smith: a neck like an ox, a leather band against the sweat, a short thick beard, soot
    'arnfinn': man_(33, SABLE, manline(20.8, 12, 7.5, .4), WIND_S, crop(.96, 11, 3.8), lambda h, c: full(h, c, 4.4, 1.12, thick=.85, tw=1.0, dr=.8, tk=1.05), lambda h: (headband(h, ('#6a4630', '#b98a5a', '#4a3226'), 1.9, 1.10, .34, .30, (h.hg,)), smudge(h, [(-4.6, 9.6, 1.9, .9, .75), (2.0, 18.6, 2.4, .7, .5)])), iris='#3f3428', jw=1.13, jr=1.15, chin=1.16, br=1.5, nb=1.2, nl=.30, eo=.50, et=-.05, browth=1.5, browup=-.2, browin=-.15, neck=1.17, age=.3, w=1.03, wj=1.05),
    # Ketil, a fisher past fifty: burnt by the wind, grey in his long hair, the beard plaited and tied with red
    'ketil': man_(34, UMBER, manline(20.2, 11, 6, .8), TAN_S, long(1.0, 17.5, .26), lambda h, c: full(h, c, 5.2, .92, .7, grey=.3, tw=.95, dr=1.35, plaited=9.5), iris='#6f93ab', jw=1.0, cb=1.18, br=1.22, nb=1.08, nl=.85, nz=-.45, hump=.55, lf=.8, eo=.42, et=.02, hood=.5, bag=.7, age=.95, sunk=.30, browth=1.15, browin=.35, neck=1.0),
    # Thorir, who trades: round and ruddy, a laugh in his eyes, a wide moustache that turns up over a beard cut close
    'thorir': man_(35, RUSSET, manline(20.0, 11, 7, .2), dict(FAIR_S, red='#cf6f58'), crop(1.04, 11, 4.2, 0, 1.35), lambda h, c: full(h, c, 3.0, 1.18, thick=.60, grow=.6, tw=1.35, dr=.42, tk=1.15, curl=.45), iris='#6f8450', jw=1.09, jr=1.18, chin=1.02, cb=1.3, ck=.60, br=.9, nb=1.25, nl=-.25, nz=.30, lf=1.0, mc=.35, eo=.50, et=-.02, browth=1.05, browup=.35, browin=.65, neck=1.09, age=.3, w=1.05, wj=1.05, rosy=.30),
    # Mundi, a young fisher: sandy hair loose on his shoulders, freckles, hardly a beard yet
    'mundi': man_(36, SANDY, manline(20.0, 10, 5.5), WIND_S, long(1.04, 19.0, 0, 1.75), lambda h, c: trimmed(h, c, .26, .15, .7, .4, .5), lambda h: freckles(h, 42, '#8e5132'), iris='#5f8a9a', jw=.94, jr=.94, chin=.92, br=.85, nb=.95, nl=.05, nz=.1, lf=1.1, mc=.12, eo=.66, browth=.80, browup=.1, browin=.45, neck=.92, stub=.32),
    # Ingolf, a farmer grown grey: a high brow, heavy eyebrows, the beard parted in two
    'ingolf': man_(37, GRIZZLE, manline(21.4, 11, 6, 2.6, .2), FAIR_S, neck(.80, 8.0, .25, 1.15), lambda h, c: full(h, c, 9.0, 1.0, fork=1.0, grey=.25, tw=1.0, dr=1.2), iris='#6a5236', jw=1.04, cb=1.10, br=1.25, nb=1.18, nl=.35, nz=-.30, hump=.2, lf=.85, eo=.48, et=.05, hood=.35, bag=.65, age=1.1, browth=1.5, browup=-.05, browin=.60, neck=1.0, scalp='#8d7c6c'),
    # Hakon, a young fisher: black-haired, a thin plait at each temple, straight brows, a short beard drawn to a point
    'hakon': man_(38, SABLE, manline(19.8, 10, 5.5, 0, .9), WIND_S, long(1.04, 17.0, 0, 1.6), lambda h, c: full(h, c, 4.6, .80, 1.0, thick=.50, grow=.45, tw=.85, dr=.8, tk=.75), lambda h: sideplaits(h), iris='#5f8a9a', jw=1.0, jr=.98, chin=1.05, cb=1.1, br=1.15, nb=.96, nl=.35, lf=1.0, eo=.56, browth=1.2, browup=-.1, browin=.05, neck=.99),
    # Eadric the copper-man, out of the south: combed and trimmed closer than the custom here, a long straight nose, an easy smile
    'eadric': man_(39, HAZEL, manline(20.4, 10, 5.5, .5), FAIR_S, neck(1.0, 6.2, 0, 1.75), lambda h, c: trimmed(h, c, .42, .25, .8, .35, .6), iris='#6f8450', jw=.97, jr=.95, chin=.95, br=1.0, nb=.92, nl=.55, nz=-.35, hump=.25, lf=1.0, mc=.22, eo=.55, browth=.90, browup=.2, browin=.30, neck=.98, age=.2),
}
WL = lambda z0=20.6: swept(z0, 13, 6.0, .2); GOLD, HONEY, FLAX, ASHF, SUN, STRAW = ('#8f6028', '#d09a4a', '#f0ca7c'), ('#855a26', '#c48c44', '#e6b76c'), ('#a07a42', '#dcb570', '#f6dfa6'), ('#857048', '#bca06a', '#e2cf9e'), ('#8a642e', '#c89c56', '#efd592'), ('#8a6230', '#bf934f', '#e3c07e')
BROWN, CHEST, BLACKB, FADED = ('#4e2c18', '#7d4a28', '#a96f41'), ('#5c2f18', '#8f5029', '#bd7a44'), ('#36211a', '#5c3a28', '#855a3e'), ('#544338', '#7f6a58', '#aa9784')
FOLK.update({
    # Dagny, a weaver, the young one: freckles, big eyes, a thin plait over each ear and a thick one on her breast
    'dagny': woman_(41, FLAX, WL(20.6), PALE_S, lambda h, c, l: (parted(h, l, c), templeplaits(h), loose(h, .7), plait(h, 1, 2.3, 32)), lambda h: freckles(h, 42, '#b0683f'), iris='#5b93b0', jw=.76, nb=.70, nl=-.90, nz=.22, ck=.42, eo=.80, es=1.13, mc=.30, browup=.40, browin=.62),
    # Bera, a weaver and nobody's fool: the plait laid round her head, a firm mouth
    'bera': woman_(42, STRAW, WL(20.8), FAIR_S, lambda h, c, l: (parted(h, l, c, 1.15), crownplait(h, 1.45), plait(h, 1, 1.9, 28, 19)), iris='#6a8c94', jw=.90, jr=.82, chin=.80, cb=1.08, nb=.88, nl=-.30, hump=.15, eo=.58, lf=1.05, mc=-.12, browth=.82, browup=.12, browin=.12, neck=.85, age=.42, bag=.3, br=.35),
    # Halla, who trades: a woven band over hair like gold, a look that has weighed you
    'halla': woman_(43, GOLD, WL(20.6), FAIR_S, lambda h, c, l: (parted(h, l, c), loose(h), plait(h, 1, 2.2, 34)), lambda h: headband(h, ('#6d2f3a', '#e0c070', '#d9ad5a'), 1.7, 1.02, .42, .25, (h.hg,)), iris='#5d8f7c', jw=.80, cb=1.12, nb=.74, nl=.10, nz=-.22, hump=.15, eo=.58, et=-.20, lf=1.2, mc=.14, browth=.72, browup=.35, browin=.20, age=.12),
    # Liv, who trades and laughs: round cheeks, a snub nose, her hair the colour of honey
    'liv': woman_(44, HONEY, WL(20.2), dict(FAIR_S, red='#dc7c66'), lambda h, c, l: (parted(h, l, c, 1.5), loose(h, 1.2), plait(h, 1, 2.5, 30, 19)), iris='#5b93b0', jw=.88, jr=.82, chin=.70, cx=1.0, ck=.95, nb=.86, nl=-.75, nz=.38, eo=.64, es=1.10, mc=.85, lw=1.04, lf=1.25, browup=.45, browin=.70, neck=.82, rosy=.32, w=1.02),
    # Sigrun, a weaver who says little: thin, ash-fair, nothing out of its place
    'sigrun': woman_(45, ASHF, WL(21.2), PALE_S, lambda h, c, l: (parted(h, l, c, 1.0, .6), plait(h, 1, 1.75, 35, 25, '#6d7a86')), iris='#7d96a8', jw=.71, jr=.68, chin=.62, cb=1.12, sunk=.42, nb=.68, nl=-.05, nz=-.38, eo=.66, et=-.10, lf=1.05, lw=.78, mc=-.10, browth=.58, browup=.25, browin=.40, neck=.73, w=.965),
    # Vigdis, a farmer: brown from the fields, bleached by the sun, two plaits
    'vigdis': woman_(46, SUN, WL(20.4), dict(WIND_S, skin='#cd9570'), lambda h, c, l: (parted(h, l, c), loose(h, .8), plaits(h, 1.8, 28, 18, '#8c3a30')), lambda h: freckles(h, 42, '#84492c'), iris='#5d8f7c', jw=.94, jr=.86, chin=.82, cb=1.08, nb=.88, nl=-.35, eo=.62, lf=1.15, mc=.10, browth=.88, browup=.15, browin=.20, neck=.87, br=.35),
    # Gunnhild, a farmer: broad and brown, a cloth well down on her brow
    'gunnhild': woman_(47, BROWN, WL(20.0), WIND_S, lambda h, c, l: scarf(h, l, c, 1.0, ('#9a8c72', '#cfc2a4', '#ebe2ca'), (12, 10), 3.1), iris='#5a4a30', jw=.93, jr=.86, chin=.82, cb=1.08, ck=.85, cx=1.0, nb=.94, nl=-.50, eo=.60, lf=1.25, mc=.24, browth=.95, browup=.10, browin=.50, neck=.88, age=.22, bag=.2, rosy=.28, w=1.04, br=.35),
    # Frida, a fisher: lean and weathered, freckled, her eyes narrowed at the glitter
    'frida': woman_(48, BLACKB, WL(20.4), dict(TAN_S, skin='#c98d66'), lambda h, c, l: scarf(h, l, c, .2, ('#8f9490', '#c3c8c0', '#e6e8de'), (15, 11), 12.4, .5), lambda h: freckles(h, 40, '#84492c'), iris='#6f93ab', jw=.82, jr=.76, chin=.74, cb=1.15, sunk=.22, nb=.80, nl=-.05, nz=-.20, hump=.12, eo=.50, et=-.08, hood=.2, bag=.3, lf=1.0, mc=.12, browth=.80, browup=.05, browin=.30, neck=.80, age=.45, br=.35),
    # Nanna, a weaver and the youngest: brown eyes too big for her face, hair that will not stay under the cloth
    'nanna': woman_(49, CHEST, WL(20.0), PALE_S, lambda h, c, l: (scarf(h, l, c, -1.0, ('#a49a86', '#ddd5c2', '#f4efe2'), (11, 9), 21.0), loose(h, 1.0)), iris='#7a5a34', jw=.75, chin=.62, nb=.70, nl=-.95, nz=.28, ck=.55, eo=.84, es=1.15, mc=.16, browth=.55, browup=.48, browin=.72, neck=.75, rosy=.22),
    # Jorunn, the salt-wife: broad and red, a shrewd half smile
    'jorunn': woman_(50, BROWN, WL(20.2), dict(FAIR_S, skin='#dfa582', red='#d2705a'), lambda h, c, l: scarf(h, l, c, .4), iris='#6e4a2c', jw=.94, jr=.90, chin=.80, cb=1.15, ck=.70, cx=.98, nb=.94, nl=-.55, nz=.10, eo=.56, lf=1.15, lw=1.0, mc=.50, browth=.82, browup=.25, browin=.42, neck=.89, age=.2, rosy=.36, w=1.035),
    # Asa, a weaver, the eldest but for Hallveig: hollow-cheeked, grey at the temples, kind
    'asa': woman_(51, FADED, WL(20.8), dict(FAIR_S, skin='#dca888'), lambda h, c, l: scarf(h, l, c, .5, ('#8d8478', '#bdb3a4', '#ded6c8'), (14, 12), 30.5, .55), iris='#5f7a5a', jw=.77, jr=.72, chin=.70, cb=1.18, sunk=.50, nb=.80, nl=.15, nz=-.42, hump=.2, eo=.52, et=.02, hood=.35, bag=.6, lf=.85, mc=.08, browth=.66, browup=.20, browin=.85, neck=.78, age=.8, lip='#a8655a'),
})
# ---------------------------------------------------------------- the children's (src/young.gd): a round skull over a small face, eyes large and low in it, a nose hardly begun, no neck to speak of
KID = dict(FEM, jw=.80, jr=1.02, chin=1.05, cb=.80, cx=1.00, ck=.50, br=.05, nb=.68, nl=-1.25, nz=.42, hump=-.1, lf=1.15, lw=.78, mc=.22, eo=.92, es=1.26, et=-.10, neck=.86, browth=.42, browup=.70, browin=.95, rosy=.30, lash=False, soft=14, lip='#c06a5c', tris=2600)
def low_face(L, k=.86):
    """a child's face is short: what lies under the eyes drawn up toward them"""
    for g in L:
        z = g.p[:, 2]; g.p[:, 2] = np.where(z < 13, 13 - (13 - np.maximum(z, -1)) * k + np.minimum(z + 1, 0) * 1.0, z)
def rested(h):
    """none of the shade round a grown one's eyes, but for the line of the lids"""
    k = h.face; x, y, z = np.abs(k.p[:, 0]), k.p[:, 1], k.p[:, 2]; eo = h.a['eo']; near = np.exp(-((x - 3.6) / 3.0) ** 2 - ((z - 12.9) / 2.6) ** 2) * ss(-4, -7, y); lid = ss(1.75, 1.25, np.abs(z - 12.84) / eo) * ss(2.6, 2.1, np.abs(x - 3.65))
    light = hx(h.a['skin']) * .97; k.c = lerp(k.c, np.maximum(k.c, light), np.clip(near * 1.25 * (1 - lid), 0, .85)[:, None])
def child_(seed, cols, line, skin, hair, more=None, **k):
    def f(): h = Head(seed, **{**KID, **dict(brow=brows(cols, 1.0), line=line), **skin, **k}); rested(h); hair(h, cols, line); more and more(h); low_face(h.L); return out_h(h, [chestskin(h.a['skin'], .10)])
    return f
def bowl(ln=5.0, thick=1.7, fringe=5): return lambda h, c, line: (h.hair(c, (0, .30, .20), lambda a, Z: thick + .3 * ss(20, 25, Z), line, 1100, 8.5, 1.0), nape(h, 11, ln, 0, 1.35, .3, .6), [h.strand([h.on(u * .9, .55, thick + .3), h.on(u * 1.0, .85, thick + .4), h.on(u * 1.02, 1.12, 1.1), h.on(u * 1.0, 1.24 + .03 * math.sin(u * 9), .7)], [.5, 1.3, 1.25, .25], [.2, .4, .3, .06], lambda p: p - C0, 6) for u in np.linspace(-.8, .8, fringe)])
def tousled(): return lambda h, c, line: (h.hair(c, (0, .75, -.30), lambda a, Z: 1.5 + .5 * ss(20, 25, Z), line, 1100, 7.0, 1.3), combed(h, 9, 1.02, 2.6, 0, None, .8), nape(h, 11, 5.5, 0, 1.3, .7, .8), [h.strand([h.on(t, .85, 1.5), h.on(t + .1, 1.02, 2.0), h.on(t + .22, 1.18, 1.0)], [.6, .8, .08], [.25, .3, .05], lambda p: p - C0, 5) for t in (-.55, -.1, .30)])
FOLK.update({
    'girl_1': child_(61, SUN, WL(20.2), PALE_S, lambda h, c, l: (parted(h, l, c, 1.2, .8, 8), plaits(h, 1.35, 19, 13, '#a5392f'), loose(h, .8)), lambda h: freckles(h, 24, '#b0683f'), iris='#5b93b0'),
    'girl_2': child_(62, CHEST, WL(20.0), FAIR_S, lambda h, c, l: (h.hair(c, (0, .80, -.62), lambda a, Z: 1.4, l, 1300, 8, .9, part=.8, edge=.3), nape(h, 13, 12.0, 0, 1.55, .5, 1.0), combed(h, 9, 1.02, 2.0), loose(h, .8)), iris='#6a5236', ck=.60),
    'boy_1': child_(63, SANDY, manline(19.8, 11, 6), WIND_S, tousled(), lambda h: freckles(h, 30, '#8e5132'), iris='#5f8a9a', jw=.84, jr=1.06),
    'boy_2': child_(64, UMBER, manline(19.6, 11, 6.5), FAIR_S, bowl(), iris='#6f8450', jw=.83, chin=1.10, eo=.86),
})
for n_, f_ in FOLK.items(): M['head_' + n_] = f_

# What a house of Skuggaby has within that belongs to its walls: floor, hearth, loft, stairs, benches, beds, shelves (read by cold_town.py). What stands loose is the game's own things, named in the house's data.
BOARD = ['#b08a62', '#a27d58', '#bb966c', '#977451']


def floor_(b, h, z=.10, seed=0, hearth=None, c=BOARD):
    """boards from gable to gable, worn pale down the middle where all walk"""
    x0, x1, y0, y1 = -h.w / 2 - h.bow, h.w / 2 + h.bow, h.y0 + .02, h.y1 - .02; R = np.random.RandomState(seed + 3); n = int((x1 - x0) / .27); e = np.linspace(x0, x1, n + 1); ys = np.linspace(y0, y1, 9)
    for i in range(n):
        m = (e[i] + e[i + 1]) / 2; s0, s1 = y0, y1
        if h.bow: k = math.sqrt(max(0, 1 - max(0, abs(m) - h.w / 2 + .1) / (h.bow + .1))); s0, s1 = y0 * k, y1 * k
        cut = R.uniform(-.6, .6) * (y1 - y0) / 2; cc = [vary(c[R.randint(4)], R, .10) for _ in range(2)]
        for (a, d), q in zip(((s0, cut), (cut, s1)), cc):
            if d - a < .1: continue
            Y = np.linspace(a, d, max(2, int((d - a) / 1.0)) + 1); P = np.array([[(e[i] + .001, y, z - .010), (e[i] + .014, y, z), (e[i + 1] - .014, y, z), (e[i + 1] - .001, y, z - .010)] for y in Y]) + np.array([0, 0, R.uniform(-.004, .006)]); worn = np.exp(-(np.clip(np.abs(m) - .3, 0, 9) / .9) ** 2) * .16; g = .86 + .26 * noise(Y * 1.5 + i * 3.1, seed + i); C = q * ((g + worn)[:, None] * np.array([.50, 1, 1, .50]))[..., None]; b += up_net(P, C)


def hearth_(b, h, x, y, rx=.95, ry=.70, z=.10, seed=0, size=.75, e=3.0, hang=None):
    """a hearth in the floor: stones on edge round it, ash and brands within; the smoke goes out at the ridge"""
    n = max(10, int((rx + ry) * 7.5)); R = np.random.RandomState(seed + 9)
    for i in range(n):
        a = i / n * PI2; q = V(math.cos(a) * rx, math.sin(a) * ry); d = math.atan2(q[1] / ry, q[0] / rx) + math.pi / 2; w = PI2 * math.hypot(rx, ry) / math.sqrt(2) / n; b += turn(ashlar((0, 0, 0), (w * .56, .15 * R.uniform(.9, 1.15), .15 * R.uniform(.85, 1.2)), 200 + i + seed, ROCKS, 2, .0, 2, 5.0, .16), d, (x + q[0], y + q[1], z + .05))
    A = np.arange(20) / 20 * PI2; P = np.stack([np.stack([x + np.cos(A) * rx * k, y + np.sin(A) * ry * k, np.full(20, z + dz)], 1) for k, dz in ((1.0, .02), (.6, .06), (.25, .09), (.01, .10))]); g = noise(P[..., 0] * 9, P[..., 1] * 9)
    b += up_net(P, lerp(hx('#3a3431'), hx('#8d8680'), np.clip(g * 1.5 - .3, 0, 1)[..., None]), loop=True)
    for i in range(5): a = R.uniform(0, PI2); l = min(rx, ry) * R.uniform(.62, .85); c = V(x, y, z + .13 + .035 * i); d = V(math.cos(a) * l, math.sin(a) * l, .05); b += log(c - d, c + d, .055, .045, ['#2b2320', '#4a3427'], 90 + i + seed, 7, 3, .10, '#6b4630')
    if not far(): h.d['fires'].append(dict(at=g3((x, y, z + .12)), size=size, e=e, reach=round(5 + e * 2.6, 1))); h.d['smokes'].append(g3((x, y, float(h.roof.z(0, y)) + .1)))
    if hang:                       # a kettle on an iron chain from the beam
        zt = hang; b += [cord([(x, y, z + 1.28), (x, y, zt)], .013, '#4a4c50')]; b += lathe([(.001, z + .72), (.20, z + .73), (.285, z + .82), (.30, z + .95), (.265, z + 1.05), (.29, z + 1.08), (.275, z + 1.08), (.245, z + 1.04), (.26, z + .95), (.001, z + .98)], 18, lambda A, zz, i: hx('#77503a') * (.8 + .4 * noise(np.cos(A) * 3, np.sin(A) * 3, zz * 6))[:, None], (x, y, 0)); b += ring((x, y, z + 1.17), .235, .010, '#4a4c50', (0, 1, 0), 6, 18)


def loft_(b, h, y0, y1, z=2.95, seed=0, rail=True, ladder=1.0, side=1):
    """a loft across the house on beams a troll can walk under, a carved rail before it and a steep stair up; ladder: where the stair stands (x)"""
    w = h.w / 2 - .12; ys = np.linspace(y0 + .10, y1 - .12, max(2, int((y1 - y0) / 1.3) + 1))
    for i, y in enumerate(ys): b += beam((-w, y, z - .15), (w, y, z - .15), .20, .22, SMOKED, V(0, 0, 1), seed + i, seg=4)
    b += plait((-w + .1, y0 - .005, z - .15), (w - .1, y0 - .005, z - .15), .15, (0, -1, 0), WORN, None, 3, 14, .30, .022, seed)
    R = np.random.RandomState(seed + 2); n = int((y1 - y0) / .26); e = np.linspace(y0, y1, n + 1)
    for i in range(n):
        for up in (1, 0):
            q = vary(BOARD[R.randint(4)] if up else SMOKED[R.randint(4)], R, .1); zz = z if up else z - .04; P = np.array([[(x, e[i] + .001, zz - .008 * up), (x, e[i] + .013, zz), (x, e[i + 1] - .013, zz), (x, e[i + 1] - .001, zz - .008 * up)] for x in np.linspace(-w, w, 5)]); C = q * (np.array([.5, 1, 1, .5])[None] * (.88 + .24 * noise(np.linspace(-w, w, 5) * 1.3, i + seed))[:, None])[..., None]; s = up_net(P, C)
            if not up: s.f = s.f[:, ::-1]; s.normals()
            b += s
    b += beam((-w, y0, z - .02), (w, y0, z - .02), .05, .10, PALE, V(0, 0, 1), seed)
    if rail:
        gap = (ladder - .48, ladder + .48)
        for a, d in ((-w, gap[0]), (gap[1], w)):
            if d - a < .25: continue
            b += beam((a, y0 + .06, z + .95), (d, y0 + .06, z + .95), .075, .07, PALE, V(0, 0, 1), seed); m = max(1, int((d - a) / .21))
            for i in range(m + 1): x = a + (d - a) * i / m; k = i % 3; b += lathe([(.034, 0), (.034, .10), (.020, .16), (.030, .30 + .06 * k), (.040, .42), (.022, .56), (.030, .72), (.034, .80), (.034, .95)], 8, PALE[i % 3], (x, y0 + .06, z))
    x = ladder; L = 1.25; a, t = V(x, y0 - L, .10), V(x, y0 + .04, z)        # a steep stair of half logs
    for s in (-1, 1): b += beam(a + V(s * .40, 0, 0), t + V(s * .40, 0, .02), .055, .20, SMOKED, V(0, -1, .4), seed + s)
    n = 11
    for i in range(1, n): p = a + (t - a) * i / n; b += beam(p + V(-.38, 0, 0), p + V(.38, 0, 0), .20, .045, BOARD, V(0, 0, 1), seed + i)
    h.d['slabs'].append(dict(x0=round(-w, 2), x1=round(w, 2), z0=round(-y1, 2), z1=round(-y0, 2), y=z)); h.d['rooms'][0]['loft'] = dict(x0=round(-w, 2), x1=round(w, 2), z0=round(-y1, 2), z1=round(-y0, 2), y=z)
    for i in range(1, n): p = a + (t - a) * i / n; h.d['slabs'].append(dict(x0=round(x - .4, 2), x1=round(x + .4, 2), z0=round(-p[1] - .10, 2), z1=round(-p[1] + .12, 2), y=round(float(p[2]), 2)))


FURS = [('#b9ab95', '#8d7d68'), ('#6d5846', '#4c3b2e'), ('#d8d0c2', '#a99d8b'), ('#8f7355', '#5f4a36'), ('#a9563f', '#6d3428')]
def furry(b, c, rx, ry, seed=0, a=0.0, thick=.05, hang=0.0):
    """a hide laid over something, with a ragged edge; hang: how far it falls at the front (-y)"""
    k, m = 26, 6; A = np.arange(k) / k * PI2; R = np.random.RandomState(seed + 13); two = FURS[seed % len(FURS)]; w = 1 + .16 * np.sin(A * 4 + seed) * .8 + R.uniform(-.09, .09, k); P = []
    for i in range(m): t = i / (m - 1); r = (1 - t) ** .8; x, y = np.cos(A) * rx * r * w, np.sin(A) * ry * r * w; z = thick * (np.sin(np.clip(t * 2.2, 0, 1) * math.pi / 2)) + .012 * noise(x * 14, y * 14, seed); over = np.maximum(0, -y - ry * .55) * (1 if hang else 0); y = np.where(over > 0, -ry * .55 - over * .25, y); z = z - over * (hang / (ry * .45 + 1e-6)); P.append(np.stack([x, y, z], 1))
    P = np.array(P); g = noise(P[..., 0] * 11 + seed, P[..., 1] * 4); q = np.linspace(0, 1, m)[:, None]; C = lerp(hx(two[0]), hx(two[1]), np.clip(q * 1.1 - .15 + (g - .5) * .8, 0, 1)[..., None]); s = up_net(P, C, loop=True); b += turn(s, a, c); T = turn(Skin(P[0], np.array([[0, 1, 2]])), a, c).p; D = np.stack([np.cos(A + a), np.sin(A + a), A * 0 - .2], 1)
    b += [straws(np.repeat(T, 4, 0) + R.normal(0, .018, (k * 4, 3)) * V(1, 1, .3), np.repeat(D, 4, 0) + R.normal(0, .5, (k * 4, 3)), np.tile(V(0, 0, 1), (k * 4, 1)), .055, .010, seed, [two[0], two[1]], (.6, 1.1))]


def bench_(b, h, a, c, depth=.55, high=.46, seed=0, furs=2, side=1, seat=True, back=False):
    """a bench built along a wall from a to c, the room on its `side`: boards on posts, hides over it. Trolls sit on it too"""
    a, c = V(a[0], a[1], .10), V(c[0], c[1], .10); D = unit(c - a); S = V(-D[1], D[0], 0) * side; L = np.linalg.norm(c - a); R = np.random.RandomState(seed + 4)
    for i in range(3): o = S * depth * (i + .5) / 3 + V(0, 0, high - .03); b += beam(a + o, c + o, depth / 3 - .008, .055, BOARD, V(0, 0, 1), seed + i, ch=.010, seg=4)
    b += beam(a + S * (depth - .03) + V(0, 0, high - .13), c + S * (depth - .03) + V(0, 0, high - .13), .05, .14, PALE, S, seed + 7); b += plait(a + S * depth * .998 + D * .06 + V(0, 0, high - .13), c + S * depth * .998 - D * .06 + V(0, 0, high - .13), .09, S, WORN, None, 2, max(2, int(L * 3)), .30, .015, seed)
    for i in range(max(2, int(L / 1.3)) + 1): p = a + D * (.08 + (L - .16) * i / max(2, int(L / 1.3))) + S * (depth - .10); b += beam(p, p + V(0, 0, high - .20), .10, .10, PALE, S, seed + i)
    th = math.atan2(D[1], D[0])
    for i in range(furs): u = (i + .5) / furs; p = a + D * L * u + S * depth * .52 + V(0, 0, high); furry(b, tuple(p), min(.62, L / furs * .50), depth * .56, seed + i, th + (0 if side < 0 else math.pi), .05, .16)
    if seat:
        for i in range(max(1, int(L / .95))): u = (i + .5) / max(1, int(L / .95)); p = a + D * L * u + S * depth * .6; h.d['seats'].append(dict(at=g3(p + V(0, 0, high)), yaw=yaw_of(S)))
    q = a + S * depth; h.d['solids_box'] = h.d.get('solids_box', []) + [[round(float(v), 2) for v in (a[0], -a[1], c[0], -c[1])]]
    for u in np.arange(.25, L, .5): p = a + D * u + S * depth * .5; h.d['solids'].append([round(float(p[0]), 2), round(float(-p[1]), 2), .27, round(high + .10, 2)])


def bunk(b, h, x0, x1, y0, y1, head=1, seed=0, high=.50, cloth_=(MADDER, MILK), side=-1, tent=True):
    """a bed built into a corner: a carved side board, straw, hides and a striped blanket; head: its pillow end (+1: far end in y). side: which long side is open (-1: toward -x)"""
    xo = x0 if side < 0 else x1; z = .10; b += beam((xo, y0, z + high * .55), (xo, y1, z + high * .55), .06, high * .95, PALE, V(side, 0, 0), seed, ch=.012); b += plait((xo + side * .032, y0 + .1, z + high * .66), (xo + side * .032, y1 - .1, z + high * .66), .20, (side, 0, 0), WORN, None, 3, 7, .30, .025, seed)
    for y in (y0, y1): b += beam((xo, y, z), (xo, y, z + (1.35 if tent else .85)), .11, .11, PALE, V(side, 0, 0), seed + 3); b += ball((xo, y, z + (1.40 if tent else .90)), .075, seed, hx(PALE[0]), 12, 8, .05, 0)
    for y in (y0, y1): b += beam((x0, y, z + high * .6), (x1, y, z + high * .6), .05, high * 1.1, SMOKED, V(0, 1, 0), seed)
    m = (x0 + x1) / 2; ym = (y0 + y1) / 2; n, k = 12, 9; Y, X = np.meshgrid(np.linspace(y0 + .03, y1 - .03, n), np.linspace(x0 + .03, x1 - .03, k), indexing='ij'); dome = (1 - np.abs((X - m) / (x1 - x0) * 2) ** 4) * (1 - np.abs((Y - ym) / (y1 - y0) * 2) ** 8); Z = z + high * .80 + .16 * dome + .03 * noise(X * 5, Y * 5, seed); t = (Y - y0) / (y1 - y0); t = t if head > 0 else 1 - t; st = (np.floor(t * 9) % 2)[..., None]; C = np.where(t[..., None] < .72, lerp(hx(cloth_[0]), hx(cloth_[1]), st), hx('#cbbd9f')); C = C * (.85 + .3 * noise(X * 22, Y * 7))[..., None]; b += up_net(np.stack([X, Y, Z], -1), C)
    yy = y1 - .30 if head > 0 else y0 + .30; furry(b, (m, y0 + (.55 if head > 0 else y1 - y0 - .55), z + high * .80 + .15), (x1 - x0) * .52, .52, seed + 1, 0 if head > 0 else math.pi, .06)
    A = np.arange(16) / 16 * PI2; T = np.linspace(-1, 1, 7); P = np.array([[(m + q * (x1 - x0) * .38, yy + math.cos(a_) * .17 * (1 - abs(q) ** 5) ** .5, z + high * .80 + .20 + math.sin(a_) * .085 * (1 - abs(q) ** 5) ** .5) for a_ in A] for q in T]); s = net(P, hx(MILK) * (.86 + .2 * noise(P[..., 0] * 9, P[..., 1] * 9))[..., None], loop=True); s = s if ((s.p - s.p.mean(0)) * s.n).sum() > 0 else net(P, hx(MILK) * (.86 + .2 * noise(P[..., 0] * 9, P[..., 1] * 9))[..., None], loop=True, flip=True); b += s
    # yaw: the way his feet point as he lies, and the side he gets up on (Folk._in_bed)
    two = 1.2 <= x1 - x0 < 1.6          # a bed for two; the troll's is his own
    for k in (-.24, .24) if two else (0,): h.d['beds'].append(dict(at=g3((m + k * (x1 - x0), ym, z + high * .80 + .14)), yaw=0.0 if head > 0 else round(math.pi, 4), l=round(y1 - y0, 2), w=round((x1 - x0) / (2 if two else 1), 2)))
    for y in np.arange(y0 + .35, y1, .6): h.d['solids'].append([round(m, 2), round(-y, 2), round((x1 - x0) / 2, 2), round(z + high + .15, 2)])


def bunk_along(b, h, x0, x1, y0, y1, seed=0, **q):
    """the same with its long side to the wall at the back, its pillow to the left, open toward -y"""
    class Own: d = dict(beds=[], solids=[], seats=[], slabs=[])
    o = Bag(); Own.d = {k: [] for k in ('beds', 'solids', 'seats', 'slabs')}; bunk(o, Own, 0, y1 - y0, 0, x1 - x0, 1, seed, side=-1, **q); b.put(o, math.pi / 2, (x1, y0, 0))
    if far(): return
    turned = lambda x, z: (round(x1 + z, 3), round(-y0 - x, 3))          # game axes: z is -y
    for e in Own.d['beds']: x, z = turned(e['at'][0], e['at'][2]); h.d['beds'].append({**e, 'at': [x, e['at'][1], z], 'yaw': round(math.pi / 2, 4)})
    for e in Own.d['solids']: h.d['solids'].append([*turned(e[0], e[1]), *e[2:]])


def shelf_(b, p, D, N, L=1.3, seed=0, rows=1):
    """a shelf on the wall with pots, bowls and bundles on it"""
    p, D, N = V(*p), V(*D), V(*N); R = np.random.RandomState(seed + 17)
    for j in range(rows):
        q = p + V(0, 0, .42 * j); b += beam(q - D * L / 2 + N * .13, q + D * L / 2 + N * .13, .26, .035, BOARD, V(0, 0, 1), seed + j)
        for s in (-1, 1): b += knee(q + D * s * L * .36 + N * .01 - V(0, 0, .24), q + D * s * L * .36 + N * .22 - V(0, 0, .02), .022, .04, SMOKED, seed, -N)
        x = -L / 2 + .10
        while x < L / 2 - .08:
            k = R.randint(4); r = R.uniform(.055, .095); c = q + D * (x + r) + N * .13 + V(0, 0, .018); cc = ['#8a5a40', '#a77a4e', '#6d6560', '#b8a68a', WOAD][R.randint(5)]
            if k == 0: b += lathe([(.001, 0), (r * .7, 0), (r, r * .8), (r * .92, r * 1.6), (r * .55, r * 2.0), (r * .66, r * 2.3), (r * .52, r * 2.3), (.001, r * 2.0)], 12, cc, tuple(c))
            elif k == 1: b += [lathe([(.001, .02 * i), (r * .5, .02 * i), (r * 1.1, .05 + .02 * i), (r * 1.0, .05 + .02 * i), (.001, .03 + .02 * i)], 12, cc, tuple(c)) for i in range(3)]
            elif k == 2: b += lathe([(.001, 0), (r * .8, 0), (r * .8, r * 2.4), (r * .7, r * 2.4), (.001, r * 2.2)], 12, '#a1835d', tuple(c)) if R.rand() < .7 else []
            else: b += ball(tuple(c + V(0, 0, r * .8)), r, seed + j, hx(cc), 10, 7, .1, .5)
            x += r * 2 + R.uniform(.02, .10)


def paneled(b, h, y, sg, x0, x1, z0, z1, seed=0, c=SMOKED):
    """standing boards against a wall within, a band along the top"""
    b += boards((x0, y, z0), (0, 0, z1 - z0), (x1 - x0, 0, 0), int((x1 - x0) / .2), seed, c, nv=3, both=True); b += beam((x0, y - sg * .03, z1), (x1, y - sg * .03, z1), .06, .08, PALE, V(0, 0, 1), seed)


def hang(h, *L):
    """cloths against a wall: (name, side, along, z of its top[, size]); side 1 the right, 2 the back, 3 the left; along: y, or x at the back. Just inside the logs and turned as the wall bows, never half in them"""
    for q in L:
        s, u = q[1], q[2]; e = .05; m = 0 if s == 2 else float(h.hw(u + e) - h.hw(u - e)) / (2 * e); N = V(0, 1, 0) if s == 2 else V(1 if s == 1 else -1, -m, 0) / math.hypot(1, m)
        p = (V(u, h.y1, 0) if s == 2 else V((1 if s == 1 else -1) * float(h.hw(u)), u, 0)) - N * (h.r + .03); props(h, (q[0], p[0], p[1], q[3], -math.degrees(math.atan2(N[0], N[1])), *q[4:]))


def props(h, *L):
    """loose things: (name, x, y, z, yaw in degrees[, size]); yaw 0 looks toward the door"""
    for q in L: h.d['things'].append([q[0], round(q[1], 2), round(q[3], 2), round(-q[2], 2), round(math.radians(q[4]), 3)] + ([q[5]] if len(q) > 5 else []))

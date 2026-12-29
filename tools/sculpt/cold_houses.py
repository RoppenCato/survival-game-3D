# Skuggaby's houses (read by cold_town.py). Each has its door toward -y, the lane before it; x to the right as one stands in the lane looking at it.

def face(b, h, y, z, k, seed=0, sg=-1):
    """a troll's kind face on a gable"""
    b += turn(tilt(trollface(seed, k=k), np.eye(3) * k), 0 if sg < 0 else math.pi, (0, y + sg * .14, z))


def rowhouse(b, name='cold_rowhouse_1', seed=1, w=5.6, l=8.6, top=7.7, door=1.75, paint=None, gable='face', wx=4.15):
    """a narrow house in the row, its gable to the lane: a door, a window, and a loft that looks out over the lane's roof"""
    h = House(name, w, l, 3.25, top, .15, 0.0, .34, .55, (.42, .75), 1.12, seed=seed)
    h.door(b, 0, door, style=seed - 1, seed=seed); h.window(b, 0, wx, 1.25, .95, .75, 3, 2, seed, paint=paint); h.window(b, 0, w / 2, 4.75, .85, .75, 3, 3, seed + 1, paint=paint); h.window(b, 1, l * .64, 1.35, .7, .55, 2, 2, seed + 2); h.window(b, 3, l * .30, 1.35, .7, .55, 2, 2, seed + 3)
    h.walls(b); h.roof.build(b, seed, .60, None, 1.05, holes=((.6, .36),)); curb_roof(b, h, .6, .40); barge(b, h.roof, h.y0 - .45, -1, seed=seed); barge(b, h.roof, h.y1 + .78, 1, seed=seed + 1, plaited=False); m = door + (-1.12 if door < w / 2 else 1.12); h.lantern(b, 0, m if .3 < m < w - .3 else door + (1.12 if door < w / 2 else -1.12), 2.3, seed)
    if gable == 'face': face(b, h, h.y0, 6.42, .95, seed)
    if gable == 'moon': b += moon((0, h.y0 - .20, 6.35), .46, (0, -1, 0), .30, MILK, h=.05) + roots((0, h.y0 - .17, 5.95), (0, -1, 0), 1.15, .42, seed, .09, .04, n=3)
    h.wood(b, 1, .5, 4.6, 1.7, seed); h.drifts(b, 3, .3, l - .3, .75, .6, seed); h.drifts(b, 2, .2, w - .2, .8, .7, seed + 1); h.drifts(b, 1, l - 3.4, l - .1, .7, .5, seed + 2)
    return h


def curb_roof(b, h, y, r, up=.62):
    """the wooden frame of a smoke hole in the ridge, a loose lid leaning beside it"""
    z = float(h.roof.z(0, y)); n = 4
    for i in range(n): a = i * math.pi / 2 + math.pi / 4; c = a + math.pi / 2; k = r * 1.45; p, q = V(math.cos(a) * k, y + math.sin(a) * k, 0), V(math.cos(c) * k, y + math.sin(c) * k, 0); m = (p + q) / 2; b += beam(p + V(0, 0, z + .08), q + V(0, 0, z + .08), .055, up + .35, SMOKED, unit((m - V(0, y, 0)) * V(1, 1, 0)), 3 + i)
    if not far(): b.white(turn(snowsheet(lambda u, v: np.stack([u, v, u * 0], -1), (-r * 1.1, r * 1.1), (-.07, .07), .13, 3, (.02, .03), .03, .08, .05, step=.2, corner=.05), 0, (0, y - r * 1.03, z + up * .5 + .20)))


def rowhouse_in(b, h, seed=1, flip=1):
    f = flip; w, X = h.w / 2 - .18, (lambda x: x * f); floor_(b, h, seed=seed); hearth_(b, h, 0, -.9, .85, .62, seed=seed, hang=4.6); b += beam((-w, -.9, 4.62), (w, -.9, 4.62), .18, .20, SMOKED, V(0, 0, 1), 5, seg=4); y1 = h.y1 - .15
    loft_(b, h, 1.0, y1, 2.95, seed, ladder=X(-1.75)); bench_(b, h, (X(w), -3.3), (X(w), .5), .58, .46, seed, 3, side=f); bx = sorted((X(w - 1.28), X(w))); bunk(b, h, bx[0], bx[1], 1.75, y1 - .05, 1, seed, side=-f, cloth_=[(MADDER, MILK), (WOAD, MILK), (WELD, WALNUT)][seed % 3]); shelf_(b, (X(-1.1), y1, 1.45), (1, 0, 0), (0, -1, 0), 1.6, seed, 2)
    props(h, ('table', X(-w + .62), -2.7, .10, 90 * f), ('chair', X(-w + 1.35), -2.7, .10, 90 * f), ('chest', X(.45), y1 - .4, .10, 0), ('barrel', X(-w + .4), y1 - .4, .10, 0), ('basket', X(-1.5), y1 - .35, .10, 20), ('iLamp', X(-.2), 1.9, 2.72, 0), ('iFood_1', X(.6), 1.0, 2.70, 0), ('iBand_1', -1.4, y1 - .02, 2.6, 0), ('iBand_2', 1.3, y1 - .02, 2.6, 0),
          ('iBand_3', X(-w + .02), -2.6, 2.75, 90 * f), ('rug', 0, .55, .105, 90), ('iFurs_1', X(.9), 3.0, 2.97, 0), ('chest', X(-1.0), y1 - .4, 2.96, 0), ('cradle', X(.75), 1.45, .10, 30), ('iFurs_3', X(-.6), 3.4, 2.97, 10), ('stool', X(-1.05), -.6, .10, 0), ('firewood', X(.95), -1.6, .10, 40), ('firewood', X(1.02), -1.45, .16, 70))
    h.d['lamps'].append(dict(at=g3((X(-.2), 1.9, 1.75)), warm=True, under=True, e=.7, reach=6))


def longhouse(b):
    """the great longhouse: bowed like a hull, banked with turf to a man's chest, its roof the back of a sleeping beast"""
    h = House('cold_longhouse', 7.0, 18.6, 3.15, 7.6, .16, .75, .36, .75, (.75, .75), 1.16, sag=-.35, seed=11, soft=.35); h.door(b, 0, 3.5, w=1.9, hh=2.85, style=1, seed=3); h.window(b, 0, 1.25, 1.35, .85, .7, 3, 2, 5, paint=MADDER); h.window(b, 0, 5.75, 1.35, .85, .7, 3, 2, 6, paint=MADDER); h.window(b, 0, 3.5, 4.85, 1.15, .8, 4, 3, 7, paint=MADDER)
    for s in (5.2, 13.4): h.window(b, 1, s, 1.95, .8, .55, 3, 2, int(s), shutters=False); h.window(b, 3, s, 1.95, .8, .55, 3, 2, int(s) + 1, shutters=False)
    h.walls(b); h.roof.build(b, 11, .68, lambda y, x: .9 * ss(1.0, .4, np.hypot((y - 4.6) / 1.5, (x - 2.7) / .9) + .5 * (noise(x * 2, y * 2) - .5)), 1.15, holes=((-3.2, .42), (3.4, .42))); curb_roof(b, h, -3.2, .46); curb_roof(b, h, 3.4, .46)
    barge(b, h.roof, h.y0 - .80, -1, .32, .08, seed=3, horns=1.1); barge(b, h.roof, h.y1 + .80, 1, .32, .08, seed=4, horns=1.1, plaited=False); face(b, h, h.y0, 6.35, 1.05, 2); b += roots((0, h.y0 - .17, 5.95), (0, -1, 0), 2.0, .5, 3, .10, .045, n=3); h.lantern(b, 0, 2.25, 2.45, 3, 1.4); h.lantern(b, 0, 4.75, 2.45, 4, 1.4)
    for side, sg in ((1, 1), (3, -1)):                      # the turf banks, snow over them
        at, way, L = line(h.sides[side]); T = np.linspace(.25, L - .25, pick(26, 9)); c, d = at(T), way(T); o = np.stack([d[:, 1], -d[:, 0]], 1); prof = [(.10, 1.72), (.45, 1.62), (.72, 1.30), (1.0, .70), (1.25, .1), (1.35, -.2)]; P = np.stack([np.c_[c + o * u, np.full(len(T), z) + .10 * (noise(T * 1.1, u * 3) - .5) * (z > 0)] for u, z in prof], 1); g = noise(P[..., 0] * 3, P[..., 1] * 3, P[..., 2] * 5); s = up_net(P, lerp(hx(TURF_), hx(TURF2), g[..., None])); b += s
        f = lambda u, v: np.stack([np.interp(u, T, c[:, 0]) + np.interp(u, T, o[:, 0]) * v, np.interp(u, T, c[:, 1]) + np.interp(u, T, o[:, 1]) * v, np.interp(v, [.1, .45, .72, 1.0], [1.72, 1.62, 1.30, .72])], -1); b.white(snowsheet(f, (.35, L - .35), (.12, .92), .30, 5 + side, (.05, .10), .12, .18, .10, step=.4, corner=.2)); h.drifts(b, side, .5, L - .5, 1.55, .55, side)
        for u in np.arange(.6, L, .9): q = at(u) + (d[0] * 0 + np.stack([way(u)[1], -way(u)[0]])) * .62; h.d['solids'].append([round(float(q[0]), 2), round(float(-q[1]), 2), .72, 1.6])
    h.drifts(b, 2, .2, 6.8, 1.0, .85, 9); return h


def longhouse_in(b, h):
    floor_(b, h, seed=11); hearth_(b, h, 0, -3.2, .75, 1.55, seed=1, size=.85, hang=4.8); hearth_(b, h, 0, 3.4, .75, 1.3, seed=2, size=.75, e=2.6)
    ys = [-6.6, -3.3, 0, 3.3, 6.6]
    for y in ys:                                                                                        # two rows of posts carry the roof
        zt = float(h.roof.z(1.95, y, .02)) - .62
        for sg in (-1, 1): b += carvedpost((sg * 1.95, y, .10), zt - .10, .15, int(y * 3) + sg, foot=False); h.d['solids'].append([sg * 1.95, round(-y, 2), .22, 4.0]); b += knee((sg * 1.95, y, 3.0), (sg * .95, y, zt + .02), .07, .14, PALE, 3, (sg * .5, 0, .5))
        b += beam((-2.35, y, zt + .06), (2.35, y, zt + .06), .20, .22, PALE, V(0, 0, 1), 5, seg=5); b += [plait((-1.7, y + k * .11, zt + .06), (1.7, y + k * .11, zt + .06), .13, (0, k, 0), WORN, None, 3, 9, .30, .022, 3) for k in (-1, 1)]
    for sg in (-1, 1): b += pole((sg * 1.95, h.y0 + .2, float(h.roof.z(1.95, 0, .02)) - .46), (sg * 1.95, h.y1 - .2, float(h.roof.z(1.95, 0, .02)) - .46), .12, .12, SMOKED, sg + 5, 10, 8)
    for sg in (-1, 1): bench_(b, h, (sg * 3.72, -6.6), (sg * 4.02, -.3), .95, .46, 3 + sg, 6, side=sg); bench_(b, h, (sg * 4.02, .3), (sg * 3.72, 6.3), .95, .46, 7 + sg, 6, side=sg)
    b += beam((-.95, 7.55, .28), (.95, 7.55, .28), 1.5, .36, PALE, V(0, 0, 1), 9, seg=3)                 # the high seat at the far end
    for sg in (-1, 1): b += carvedpost((sg * .85, 8.1, .46), 2.4, .10, 77 + sg, foot=False, band=(.2, .3)); b += turn(tilt(trollface(2 + (sg > 0), k=.30), np.eye(3) * .30), 0, (sg * .85, 8.0, 2.45))
    b += [beam((-.85, 8.15, 1.05), (.85, 8.15, 1.05), .07, .55, PALE, V(0, -1, 0), 4), beam((-.78, 7.75, .98), (.78, 7.75, .98), .62, .10, PALE, V(0, 0, 1), 4)]; furry(b, (0, 7.72, 1.03), .72, .40, 0, 0, .06, .25); h.d['seats'].append(dict(at=g3((0, 7.75, 1.05)), yaw=0.0))
    props(h, ('table', 1.25, 5.6, .10, 90), ('table', -1.25, 5.6, .10, 90), ('barrel2', 3.0, 8.4, .10, 0), ('barrel', 2.2, 8.6, .10, 40), ('barrel', -2.9, 8.5, .10, 80), ('chest', -2.0, 8.6, .10, 0), ('iBand_1', 3.3, 0, 2.75, -90, 1.3), ('iBand_2', -3.3, 0, 2.75, 90, 1.3), ('iBand_3', 0, 9.1, 3.3, 0, 1.6), ('iHide_1', 0, .3, .11, 20), ('iHide_2', .3, -6.6, .11, 80), ('iFood_1', 0, -.2, 4.3, 0), ('iFood_2', -1.2, 3.3, 4.2, 0), ('iFood_3', 1.2, 3.3, 4.2, 0), ('iLamp', 0, -6.6, 4.0, 0, 1.3), ('iLamp', 0, 6.6, 4.0, 0, 1.3), ('stool', 1.2, -1.2, .10, 0), ('stool', -1.25, -1.5, .10, 0), ('bearRug', 0, 6.3, .10, 0), ('iTools', 3.3, -8.9, 2.2, 0), ('firewood', 1.1, -4.4, .10, 20), ('firewood', 1.2, -4.3, .17, 70), ('iPlay', -1.15, 1.7, .10, 90))
    for y in (-6.6, 6.6): h.d['lamps'].append(dict(at=g3((0, y, 2.8)), warm=True, under=True, e=1.0, reach=8))


def rockbody(name, rx, ry, rz, c, void, seed, tris, vox=.09, lichen=True, floor=None):
    """a piece of the mountain, hollow where the house goes in: slabs and ledges, as frost splits them"""
    f = Field((c[0] - rx - .3, c[1] - ry - .3, -.9), (c[0] + rx + .3, c[1] + ry + .3, c[2] + rz + .3), vox)
    f.ell((c[0], c[1], c[2]), (rx * .92, ry * .92, rz * .94), 0); f.ell((c[0] - rx * .42, c[1] + ry * .1, c[2] - rz * .1), (rx * .56, ry * .8, rz * .72), .5); f.ell((c[0] + rx * .45, c[1], c[2] - rz * .2), (rx * .52, ry * .82, rz * .66), .5)
    f.push(lambda X, Y, Z: .34 * (fbm(X * .55 + seed, Y * .55, Z * .9) - .5) * 2 + .10 * (np.abs(((Z * 1.15 + .35 * fbm(X * .4 + seed, Y * .4) * 2 + .12 * X) % 1.0) - .5) - .25) * 2)
    for lo, hi in void: f.box(tuple((np.array(lo) + np.array(hi)) / 2), tuple((np.array(hi) - np.array(lo)) / 2), None, .30, .2, cut=True)
    return f, f.mesh(tris)


def rockpaint(s, seed=0, dryin=None):
    s.normals(); g = fbm(s.p[:, 0] * .8 + seed, s.p[:, 1] * .8, s.p[:, 2] * 1.6); st = noise(s.p[:, 0] * .5, s.p[:, 1] * .5, s.p[:, 2] * 5 + seed); s.c = lerp(hx('#7d7a7c'), hx('#a29c95'), g[:, None]) * (.84 + .28 * st)[:, None]; li = ss(.62, .72, noise(s.p[:, 0] * 2.2 + seed, s.p[:, 1] * 2.2, s.p[:, 2] * 2.2)) * .7; s.c = lerp(s.c, hx('#b3a867'), (li * (noise(s.p[:, 0] * .7, s.p[:, 1] * .7) > .5))[:, None])
    if dryin is not None: s.w = np.where(dryin(s.p), DRY, 0.0)
    return s


def rocksnow(b, s, depth=.30, seed=0, lim=.52):
    """snow on what faces up of a rock: the same skin, lifted, sunk where the rock is steep"""
    u = ss(lim - .16, lim + .16, s.n[:, 2] + .25 * (noise(s.p[:, 0] * 1.3 + seed, s.p[:, 1] * 1.3) - .5)); q = Skin(s.p + V(0, 0, 1) * (depth * u - .10 * (1 - u))[:, None] + s.n * (.05 * u - .06 * (1 - u))[:, None], s.f[(u[s.f] > .02).any(1)]); q.c = np.ones_like(q.p); q.w = np.zeros(len(q.p)); q.normals(); q = q if q.n[:, 2].mean() > 0 else q; b.white(paintsnow(q, seed))


def rockhouse(b):
    """a house half in the rock: its front of logs, its back a chamber in the mountain, a snowy crag over both"""
    h = House('cold_rockhouse', 5.8, 6.4, 3.2, 6.9, .15, 0.0, .34, .55, (.6, .0), 1.12, seed=21); h.door(b, 0, 1.85, style=2, seed=6); h.window(b, 0, 4.25, 1.25, .95, .75, 3, 2, 8, paint=WOAD); h.window(b, 0, 2.9, 4.45, .8, .7, 3, 3, 9, paint=WOAD); h.walls(b, back=False); h.roof.build(b, 21, .60, None, 1.05, holes=((-.8, .36),), back=False); curb_roof(b, h, -.8, .40); barge(b, h.roof, h.y0 - .63, -1, seed=7); b += moon((0, h.y0 - .20, 5.75), .38, (0, -1, 0), .5, MILK, h=.05) + roots((0, h.y0 - .17, 5.5), (0, -1, 0), 1.0, .30, 5, .08, .04, n=2); h.lantern(b, 0, 3.0, 2.3, 8)
    f, s = rockbody('r', 6.2, 4.6, 6.6, (.4, 5.2, 1.6), [((-2.75, -4, -.8), (2.75, 7.0, 2.9)), ((-2.1, -4, 2.0), (2.1, 5.6, 4.2))], 5, pick(15000, 1500), .11 if not far() else .2); inner = lambda p: (np.abs(p[:, 0]) < 3.0) & (p[:, 1] < 7.3) & (p[:, 2] < 4.3) & (p[:, 1] > .8); rockpaint(s, 3, inner); keep = ~(inner(s.p)[s.f].all(1) & (s.p[s.f][:, :, 1].min(1) < 3.0)); s.f = s.f[keep]; b += s; rocksnow(b, s, .42, 3); h.wood(b, 1, .3, 2.6, 1.5, 6)
    for q in ([[-2.9, -3.2, -2.9, -7.1], [-2.9, -7.1, 2.9, -7.1], [2.9, -7.1, 2.9, -3.2]]): h.d['walls'].append(q + [.2, 3.2, -1.0]) if not far() else 0
    if not far(): h.d['walls'] += [[-6.3, -4.6, -4.6, -8.8, .3, 5.0, -1.0], [-4.6, -8.8, 5.2, -9.4, .3, 5.0, -1.0], [5.2, -9.4, 6.6, -4.6, .3, 5.0, -1.0], [-6.3, -4.6, -2.9, -2.0, .3, 5.0, -1.0], [6.6, -4.6, 2.9, -2.0, .3, 5.0, -1.0]]; h.d['rooms'].append(dict(x0=-2.8, x1=2.8, z0=-7.0, z1=-3.2, y=.10, eave=3.0, ridge=4.2, along=0))
    return h


def rockhouse_in(b, h):
    floor_(b, h, seed=21); A = np.linspace(3.1, 7.2, 6); X = np.linspace(-2.95, 2.95, 9); P = np.array([[(x, y, .10 + .02 * noise(x * 2, y * 2)) for x in X] for y in A]); b += up_net(P, lerp(hx('#6d6664'), hx('#8b827a'), noise(P[..., 0] * 1.7, P[..., 1] * 1.7)[..., None])); hearth_(b, h, 0, -.8, .8, .62, seed=5, hang=4.4); b += beam((-2.7, -.8, 4.42), (2.7, -.8, 4.42), .18, .20, SMOKED, V(0, 0, 1), 5, seg=4)
    bunk(b, h, -2.65, -1.35, 4.2, 6.7, 1, 5, side=1, cloth_=(WOAD, MILK)); bunk(b, h, 1.35, 2.65, 4.2, 6.7, 1, 6, side=-1, cloth_=(MADDER, WELD)); bench_(b, h, (2.72, -2.9), (2.72, .9), .55, .46, 4, 3, side=1); shelf_(b, (0, 6.85, 1.3), (1, 0, 0), (0, -1, 0), 1.7, 4, 2); b += [carvedpost((sg * 1.25, 3.2, .10), 3.4, .13, 5 + sg, foot=False) for sg in (-1, 1)][0]; b += carvedpost((1.25, 3.2, .10), 3.4, .13, 9, foot=False); b += beam((-2.7, 3.2, 3.55), (2.7, 3.2, 3.55), .22, .24, PALE, V(0, 0, 1), 6, seg=4); b += plait((-1.0, 3.08, 3.55), (1.0, 3.08, 3.55), .15, (0, -1, 0), WORN, None, 3, 6, .3, .025, 3)
    h.d['solids'] += [[-1.25, -3.2, .2, 3], [1.25, -3.2, .2, 3]]; props(h, ('table', -2.2, -1.2, .10, 90), ('chair', -1.5, -1.2, .10, 90), ('iCurtain_2', 0, 3.35, .75, 0, 1.3), ('rug', 0, 4.9, .115, 0), ('barrel', -2.35, 1.9, .10, 0), ('barrel', -2.3, 1.1, .10, 50), ('chest', 0, 6.4, .10, 0), ('basket', 2.3, 3.6, .10, 0), ('iFood_2', 0, 3.05, 3.4, 0), ('iBand_2', -2.68, -1.4, 2.7, 90), ('iLamp', 0, 5.4, 3.4, 0), ('iFurs_3', .3, 2.0, .10, 10), ('stool', 1.1, -.4, .10, 0), ('iTools', -1.2, 2.2, 3.1, 90))
    h.d['lamps'].append(dict(at=g3((0, 5.4, 2.3)), warm=True, under=True, e=1.1, reach=7))


def store(b):
    """the storehouse on its posts, wider above than below, where nothing with teeth gets in"""
    h = House('cold_store', 4.3, 4.6, 5.0, 7.7, .13, 0.0, 1.10, .55, (.75, .6), 1.12, seed=31, base=1.2); F_ = 1.34; h.d['floor'] = F_
    for x in (-1.75, 1.75):
        for y in (-1.9, 1.9):
            b += carvedpost((x, y, 0), .95, .20, 3) if not far() else pole((x, y, 0), (x, y, 1), .2, .2, PALE, 3); b += lathe([(.001, .93), (.42, .93), (.46, .97), (.42, 1.02), (.001, 1.03)], pick(14, 7), ROCKS[0], (x, y, 0)); h.d['solids'].append([x, -y, .3, 1.0]) if not far() else 0
    for y in (-1.9, 0, 1.9): b += beam((-2.4, y, 1.13), (2.4, y, 1.13), .22, .22, PALE, V(0, 0, 1), 4, seg=3)
    h.foot = 1.28; h.door(b, 0, 2.15, 1.25, 2.5, F_, 'cold_leaf', 1, 5, step=False); h.walls_only = True; r = h.r
    for i, S in enumerate(h.sides): b += logwall(S, 1.24, 3.95 if i in (1, 3) else 4.1, r, 1, h.holes[i], 31 + i, i in (0, 2))
    out = .42; w2, l2 = h.w / 2 + out, h.l / 2 + out; Z = 4.0                                    # the upper floor hangs out over the lower, boarded and carved
    for i, S in enumerate([[(-w2, -l2), (w2, -l2)], [(w2, -l2), (w2, l2)], [(w2, l2), (-w2, l2)], [(-w2, l2), (-w2, -l2)]]):
        a, c = V(*S[0], 0), V(*S[1], 0); D = unit(c - a); N = V(D[1], -D[0], 0); L = np.linalg.norm(c - a); b += boards(a + V(0, 0, Z), (0, 0, 1.12), c - a, int(L / .22), 40 + i, TARRED, nv=2, both=True); b += beam(a + V(0, 0, Z), c + V(0, 0, Z), .20, .22, PALE, V(0, 0, 1), i, seg=3); b += plait(a + N * .11 + V(0, 0, Z), c + N * .11 + V(0, 0, Z), .15, N, WORN, None, 3, 10, .3, .025, i) if not far() else []
        for u in (.02, .5, .98): b += beam(a + D * L * u + N * .02 + V(0, 0, Z), a + D * L * u + N * .02 + V(0, 0, 5.1), .16, .14, PALE, N, 3)
        b += beam(a + V(0, 0, Z - .13), c + V(0, 0, Z - .13), .9, .06, SMOKED, V(0, 0, 1), i)
    q = Roof(lambda y: w2 + 0 * np.asarray(y, float), 5.35, 7.9, -l2, l2, .50, (.62, .5), 1.12); h.roof = q; h.gable(b, -l2, -1, 5.05, [], 7) if False else None
    for y, sg in ((-l2, -1), (l2, 1)):
        n = pick(18, 7); e = np.linspace(-w2, w2, n + 1); N = V(0, sg, 0)
        for i in range(n):
            x0, x1 = e[i], e[i + 1]; cc = vary(TARRED[i % 4], np.random.RandomState(i)); P = np.array([[(x, y + sg * .03 * (i % 2), 5.0), (x, y + sg * .03 * (i % 2), float(q.z(x, y, .02)) - .12)] for x in (x0, x0 + .02, x1 - .02, x1)]); C = cc * np.array([.6, 1, 1, .6])[:, None, None]; s = net(P, C); b += s if s.n[0] @ N > 0 else net(P, C, flip=True)
    q.build(b, 31, .62, None, 1.1, ice=.5); barge(b, q, -l2 - .66, -1, .24, seed=5, horns=.9); barge(b, q, l2 + .54, 1, .24, seed=6, plaited=False); face(b, h, -l2, 6.35, .62, 3)
    for i in range(5): z = F_ - .06 - i * .25; b += beam((-.75, -h.l / 2 - .52 - i * .28, z), (.75, -h.l / 2 - .52 - i * .28, z), .30, .07, BOARD, V(0, 0, 1), i); h.d['slabs'].append(dict(x0=-.8, x1=.8, z0=round(h.l / 2 + .36 + i * .28, 2), z1=round(h.l / 2 + .70 + i * .28, 2), y=round(z + .03, 2))) if not far() else 0
    for sg in (-1, 1): b += beam((sg * .72, -h.l / 2 - .25, F_ - .10), (sg * .72, -h.l / 2 - 1.85, .0), .07, .22, SMOKED, V(0, -.6, .8), 5)
    b.white(drift([(-1.8, -.5), (-1.6, 1.9), (0, 2.2), (1.7, 1.9), (1.9, -.4)], .9, .45, 4)); h.collide(); 
    if not far(): h.d['slabs'].append(dict(x0=-2.0, x1=2.0, z0=-2.2, z1=2.5, y=F_)); h.d['rooms'] = [dict(x0=-2.15, x1=2.15, z0=-2.3, z1=2.3, y=F_, eave=3.9, ridge=4.0, along=0)]; h.d['lamps'].append(dict(at=g3((1.35, -h.l / 2 - .7, 3.0)), warm=True, under=False, e=1.0, reach=7))
    c = V(1.35, -h.l / 2 - .70, 3.0); b += beam((1.35, -l2, 3.72), (1.35, -h.l / 2 - .78, 3.72), .06, .07, WALNUT, V(0, 0, 1), 4); b.put(lantern((0, 0, 0), 1.2, 3, .3), 0, tuple(c)); return h


def store_in(b, h):
    floor_(b, h, 1.34, 31); 
    for i, x in enumerate((-1.75, 1.75)):
        for z in (2.0, 2.75, 3.4): b += beam((x, -1.6, z), (x, 2.0, z), .62, .05, BOARD, V(0, 0, 1), i, seg=3)
        for y in (-1.6, .2, 2.0): b += beam((x - np.sign(x) * .28, y, 1.34), (x - np.sign(x) * .28, y, 3.9), .08, .08, PALE, V(0, 1, 0), 3)
    b += beam((-2, .8, 3.82), (2, .8, 3.82), .14, .16, SMOKED); props(h, ('barrel', -1.0, 1.7, 1.34, 0), ('barrel2', .9, 1.65, 1.34, 0), ('crate', -.2, 1.85, 1.34, 0), ('cheeses', -1.72, .9, 2.03, 90), ('cheeses', -1.72, -.6, 2.03, 90), ('basket', 1.72, 1.2, 2.03, 20), ('basket', 1.72, .4, 2.03, 60), ('sack', 1.70, -.9, 1.34, 10), ('sack', 1.60, -.35, 1.34, 80), ('iFurs_3', 1.7, -.6, 2.03, 90, .7), ('iFood_1', 0, .8, 3.7, 0), ('iFood_2', -1.0, .8, 3.7, 0, .8), ('iFood_3', 1.0, .8, 3.7, 0), ('bucket', -1.72, .3, 2.78, 0), ('fishDried', -1.7, 1.5, 2.78, 0), ('fishDried', -1.7, 1.2, 2.80, 40), ('cheeses', 1.72, .9, 2.78, 90)); h.d['lamps'].append(dict(at=g3((0, -.2, 3.1)), warm=True, under=True, e=.8, reach=5))


def smithy(b):
    """the smithy: stone to the breast, open to the lane under a wide roof, the forge within"""
    h = House('cold_smithy', 6.6, 6.0, 3.25, 6.6, .15, 0.0, .3, .6, (1.5, .6), 1.14, seed=41); h.holes[0] = [(.45, 6.15, -1, 9)]
    for i in (1, 2, 3): at, way, L = line(h.sides[i]); b += footing([tuple(at(t)) for t in np.linspace(0, L, 8)], -.5, 1.35, .42, 60 + i, size=(.28, .5)); b += logwall(h.sides[i], 1.28, 3.23 if i != 2 else 3.35, .15, 1, [], 41 + i, i == 2)
    for x in (-3.25, 3.25): b += carvedpost((x, h.y0 - 1.0, 0), 2.95, .19, 5); b += carvedpost((x, h.y0, 0), 3.1, .17, 7); h.d['solids'] += [[x, round(1.0 - h.y0, 2), .26, 4], [x, round(-h.y0, 2), .24, 4]] if not far() else []; b += knee((x * .97, h.y0 - 1.0, 2.0), (x * .70, h.y0 - 1.0, 2.92), .10, .15, PALE, 3, (x * .2, 0, .5)); b += beam((x, h.y0 - 1.6, 3.22), (x, h.y0 + .4, 3.22), .20, .22, PALE, V(0, 0, 1), 3)
    b += beam((-3.6, h.y0 - 1.0, 3.05), (3.6, h.y0 - 1.0, 3.05), .26, .28, PALE, V(0, 0, 1), 9, seg=5); b += plait((-3.0, h.y0 - 1.14, 3.05), (3.0, h.y0 - 1.14, 3.05), .18, (0, -1, 0), WORN, None, 3, 12, .3, .03, 4); h.gable(b, h.y1, 1, 3.3, [], 44); h.gable(b, h.y0 - .9, -1, 3.18, [], 45)
    h.roof.build(b, 41, .55, None, 1.05, holes=((.7, .62),)); curb_roof(b, h, .7, .66, .8); barge(b, h.roof, h.y0 - 1.53, -1, seed=9); barge(b, h.roof, h.y1 + .63, 1, seed=3, plaited=False); face(b, h, h.y0 - .95, 5.1, .85, 1); h.drifts(b, 1, 1, 5.8, .75, .6, 4); h.drifts(b, 2, .3, 6.3, .8, .7, 5); h.drifts(b, 3, .2, 5, .75, .5, 6); h.collide(); return h


def smithy_in(b, h):
    P = np.array([[(x, y, .04 + .02 * noise(x * 2, y * 2)) for x in np.linspace(-3.2, 3.2, 14)] for y in np.linspace(-4.1, 2.9, 14)]); b += up_net(P, lerp(hx('#4d4139'), hx('#7a6654'), noise(P[..., 0] * 1.3, P[..., 1] * 1.3)[..., None])); b += log((.2, -.9, .04), (.2, -.9, .62), .24, .23, SMOKED, 5, 14, 3); b += [beam((.2, -1.16, .74), (.2, -.60, .74), .17, .20, '#5c5f66', V(0, 0, 1), 3), beam((.2, -.62, .77), (.2, -.36, .80), .09, .10, '#5c5f66', V(0, 0, 1), 4)]; shelf_(b, (-1.7, 2.62, 1.7), (1, 0, 0), (0, -1, 0), 1.7, 8, 2); h.d['solids'].append([.2, .9, .34, .85])
    props(h, ('forge', .7, 1.75, .05, 0), ('iTools', -1.9, 2.72, 1.75, 0), ('toolRail', 3.1, -.9, 2.0, -90), ('ironBars', -2.6, .2, .06, 80), ('barrel', -2.75, 1.9, .05, 0), ('bucket', -1.0, -.7, .05, 0), ('crate', -2.7, -1.4, .05, 90), ('firewood', 2.7, .2, .06, 10), ('firewood', 2.72, .35, .06, 15), ('firewood', 2.70, .28, .16, 5), ('shieldPainted', 3.08, .8, 1.9, -90), ('stool', -1.6, -1.6, .05, 0), ('raidAxe', -2.6, -1.4, .72, 40)); h.d['fires'].append(dict(at=[.7, .95, -1.75], size=.6, e=2.8, reach=11)); h.d['smokes'].append([0, 6.7, -.7])


def bath(b):
    """the bath house: low, stone and log, steam at every crack; a tub outside and a hole in the ice is never far"""
    h = House('cold_bath', 5.0, 6.0, 3.15, 5.7, .17, 0.0, .55, .65, (.95, .6), 1.18, seed=51); h.door(b, 0, 2.5, 1.3, 2.6, style=0, seed=8); h.window(b, 1, 3.0, 1.55, .6, .42, 2, 1, 5, shutters=False); h.window(b, 3, 3.0, 1.55, .6, .42, 2, 1, 6, shutters=False); h.walls(b, gable='logs'); h.roof.build(b, 51, .62, lambda y, x: .95 * ss(1.1, .4, np.hypot((y - 1.2) / 1.5, (x + .3) / 1.4) + .4 * (noise(x * 2, y * 2) - .5)), 1.0, holes=((1.2, .34),)); curb_roof(b, h, 1.2, .38); barge(b, h.roof, h.y0 - .98, -1, seed=12, horns=.6); barge(b, h.roof, h.y1 + .63, 1, seed=13, horns=.6, plaited=False); h.lantern(b, 0, 1.25, 2.3, 9); face(b, h, h.y0 - .05, 4.62, .55, 3)
    for sg in (-1, 1): b += carvedpost((sg * 2.35, h.y0 - .75, 0), 2.95, .15, 5 + sg); h.d['solids'].append([sg * 2.35, round(.75 - h.y0, 2), .22, 3]) if not far() else 0
    b += beam((-2.7, h.y0 - .75, 3.02), (2.7, h.y0 - .75, 3.02), .20, .20, PALE, V(0, 0, 1), 5, seg=4); b += [beam((-2.2, h.y0 - .55, .44), (-1.0, h.y0 - .55, .44), .42, .06, BOARD, V(0, 0, 1), 3), beam((-1.6, h.y0 - .55, 0), (-1.6, h.y0 - .55, .42), .8, .1, PALE, V(0, 1, 0), 3)]; h.wood(b, 1, .4, 2.3, 1.5, 7); h.wood(b, 1, 3.7, 5.7, 1.5, 8); h.drifts(b, 3, .2, 5.8, .75, .6, 4); h.drifts(b, 2, .2, 4.8, .75, .7, 5); h.d['smokes'] += [[.2, 2.7, 3.1], [-.3, 2.6, 3.2]] if not far() else []; return h


def bath_in(b, h):
    floor_(b, h, seed=51); R = np.random.RandomState(4)
    for j in range(3):
        for i in range(9): a = i / 9 * PI2 + j * .3; b += turn(ashlar((0, 0, 0), (.26, .22, .20), 300 + i + j * 9, ROCKS, 2, .0, 2, 5.0, .2), a, (1.45 + math.cos(a) * (.62 - j * .12), 1.9 + math.sin(a) * (.55 - j * .10), .28 + j * .34)) if not (j == 0 and i in (5, 6)) else []
    for i in range(16): b += cobble((1.45 + R.uniform(-.38, .38), 1.9 + R.uniform(-.33, .33), 1.12 + R.uniform(0, .10)), .13, 400 + i, ROCKS, 9, 6, 3.0, moss=0)
    for k, (d, z) in enumerate(((.60, .50), (1.18, .98), (1.75, 1.46))): b += [beam((-2.28 + (.29 if k == 2 else 0) + 0, 2.76 - d + .29 + i * .145 - .22, z), (.55, 2.76 - d + .29 + i * .145 - .22, z), .135, .05, BOARD, V(0, 0, 1), k * 5 + i, seg=3) for i in range(4)] if False else [beam((-2.28 + d - .02 - .56 + i * .145 + .07, -1.7, z if False else 1.94 - z), (-2.28 + d - .02 - .56 + i * .145 + .07, 2.7, 1.94 - z), .135, .05, BOARD, V(0, 0, 1), k * 5 + i, seg=4) for i in range(4)]; [b.__iadd__(beam((-2.28 + d - .30, y, .10), (-2.28 + d - .30, y, 1.90 - z), .42, .07, PALE, V(0, 1, 0), 3)) for y in (-1.6, .5, 2.6)]
    h.d['slabs'] += [dict(x0=-2.3, x1=-1.7, z0=-2.7, z1=1.7, y=1.47), dict(x0=-1.7, x1=-1.12, z0=-2.7, z1=1.7, y=.99), dict(x0=-1.12, x1=-.55, z0=-2.7, z1=1.7, y=.51)]; h.d['solids'].append([1.45, -1.9, .85, 1.3]); h.d['seats'] += [dict(at=[-1.4, 1.0, z], yaw=1.571) for z in (-1.8, -.4, 1.0)]; h.d['fires'].append(dict(at=[1.35, .22, -1.35], size=.45, e=2.4, reach=9)); h.d['lamps'].append(dict(at=[0, 2.6, .8], warm=True, under=True, e=.7, reach=6)); props(h, ('bucket', .5, 1.1, .10, 0), ('bucket', .95, .7, .10, 50), ('barrel', 1.9, .2, .10, 0), ('stool', 1.3, -.9, .10, 0), ('iLamp', 0, -.8, 3.55, 0), ('iHide_2', .5, -1.7, .11, 40)); furry(b, (-1.98, .6, 1.50), .28, .5, 0, 0, .05); b += lathe([(.001, .05), (.72, .05), (.80, .85), (.75, .85), (.68, .55), (.001, .55)], 22, lambda A, z, i: hx(PALE[0]) * (.72 + .4 * (np.floor(A * 3.5) % 2) * .25 + .2 * noise(np.cos(A) * 4, np.sin(A) * 4, z))[:, None], (1.35, -2.0, .05)); h.d['solids'].append([1.35, 2.0, .85, .9])


def weaver(b):
    """the weaver's: more window than wall toward the lane, skeins of dyed wool hung to dry under the eaves"""
    h = House('cold_weaver', 6.4, 8.4, 3.25, 7.3, .15, 0.0, .34, .60, (.8, .75), 1.12, seed=61); h.door(b, 0, 1.35, style=2, seed=9); h.window(b, 0, 4.15, 1.1, 2.3, 1.15, 6, 3, 9, paint=WELD); h.window(b, 0, 3.2, 4.65, 1.3, .85, 4, 3, 10, paint=WELD); h.window(b, 1, 2.6, 1.2, 1.3, .9, 4, 3, 11, paint=WELD); h.window(b, 3, 3.0, 1.3, .8, .7, 3, 2, 12); h.walls(b); h.roof.build(b, 61, .60, None, 1.05, holes=((1.2, .36),)); curb_roof(b, h, 1.2, .40); barge(b, h.roof, h.y0 - .83, -1, seed=15); barge(b, h.roof, h.y1 + .78, 1, seed=16, plaited=False); h.lantern(b, 0, 2.5, 2.3, 2)
    b += plait((-1.5, h.y0 - .17, 6.0), (1.5, h.y0 - .17, 6.0), .34, (0, -1, 0), WORN, None, 3, 4, .3, .05, 3) + moon((0, h.y0 - .18, 6.55), .24, (0, -1, 0), 0.0, MILK, h=.04)
    for i in range(pick(9, 4)):
        x = (-.4 + i * .39) if not far() else -.2 + i * .9; cc = hx([MADDER, WOAD, WELD, MILK, '#7a4a5e', '#5f7a4a', '#c9703a'][i % 7]); z = 3.18; T = np.linspace(-math.pi / 2, math.pi / 2, 7); b += [tube(np.array([(x + math.sin(t) * .085 * k, h.y0 - .62, z - .24 + math.cos(t * 2 if False else t) * .0 - (.30 * (1 - math.cos(t * 1.0)) * 0) - .34 * (math.cos(t)) + .22) for t in T]), [.035], pick(6, 3), pick(8, 4), cc * (1 - .1 * k)) for k in (1.0, .55)]
    b += pole((-1.0, h.y0 - .62, 3.18), (3.3, h.y0 - .62, 3.18), .035, .035, PALE, 5); b += [beam((x, h.y0 - .1, 3.20), (x, h.y0 - .68, 3.20), .06, .06, WALNUT, V(0, 0, 1)) for x in (-.95, 3.1)]; h.wood(b, 1, 4.2, 7.6, 1.6, 9); h.drifts(b, 3, .3, 8.1, .75, .6, 7); h.drifts(b, 2, .3, 6.1, .8, .7, 8); return h


def weaver_in(b, h):
    floor_(b, h, seed=61); hearth_(b, h, 0, 1.2, .8, .62, seed=6, hang=4.5); b += beam((-3.0, 1.2, 4.52), (3.0, 1.2, 4.52), .18, .20, SMOKED, V(0, 0, 1), 5, seg=4); b += beam((-3.0, -1.6, 3.35), (3.0, -1.6, 3.35), .20, .22, SMOKED, V(0, 0, 1), 6, seg=4); bench_(b, h, (.4, -3.98), (3.0, -3.98), .55, .46, 6, 2, side=1); bunk(b, h, 1.7, 3.0, 1.6, 4.0, 1, 7, side=-1, cloth_=(WELD, MADDER)); shelf_(b, (-1.3, 4.05, 1.4), (1, 0, 0), (0, -1, 0), 2.4, 9, 3)
    R = np.random.RandomState(6)
    for i in range(14): x = -2.7 + i * .42; cc = hx([MADDER, WOAD, WELD, MILK, '#7a4a5e', '#5f7a4a', '#c9703a'][R.randint(7)]); l = R.uniform(.4, .7); b += [tube(np.array([(x + k, -1.6, 3.28), (x + k * 1.3, -1.6, 3.28 - l * .6), (x + k * .3, -1.6, 3.28 - l)]), [.04], 6, 5, cc * R.uniform(.85, 1.05)) for k in (-.06, .06)]
    for i in range(9): cc = hx([MADDER, WOAD, WELD, MILK, '#c9703a'][i % 5]); b += ball((-2.55 + (i % 3) * .17, .1 + (i // 3) * .17, .52 + .02 * (i % 2)), .09, i, cc, 10, 7, .06, 0)
    b += lathe([(.001, .10), (.28, .10), (.36, .48), (.33, .48), (.26, .42), (.001, .42)], 16, '#8a6b47', (-2.4, .27, 0)); props(h, ('loom', -1.9, -2.2, .10, 25), ('loom', 2.0, -.6, .10, -80), ('stool', -1.6, -1.1, .10, 0), ('stool', 1.1, -.7, .10, 0), ('iBand_1', -3.02, 1.7, 2.75, 90), ('iBand_2', -3.02, 3.4, 2.75, 90, .8), ('iBand_3', 0, 4.02, 2.95, 0), ('basket', -2.7, 2.2, .10, 0), ('basket', -2.75, 2.7, .10, 70), ('chest', -.4, 3.75, .10, 0), ('rug', 0, -.4, .105, 90), ('sack', -2.7, 3.7, .10, 0), ('iLamp', -.9, -1.6, 3.2, 0), ('barrel', .8, 3.7, .10, 0), ('iFurs_3', -1.0, 2.6, .10, 40)); h.d['lamps'].append(dict(at=g3((-.9, -1.6, 2.2)), warm=True, under=True, e=1.0, reach=7))


def home(b):
    """the smallest of them: one room, and the warmest"""
    h = House('cold_home', 4.8, 5.4, 3.12, 6.5, .14, .12, .34, .50, (.6, .55), 1.12, seed=71); h.door(b, 0, 1.4, 1.4, 2.62, style=0, seed=4); h.window(b, 0, 3.5, 1.25, .85, .7, 3, 2, 4, paint=MADDER); h.window(b, 0, 2.4, 4.4, .55, .5, 2, 2, 5, shutters=False); h.window(b, 1, 3.4, 1.35, .7, .55, 2, 2, 7); h.walls(b); h.roof.build(b, 71, .62, None, 1.0, holes=((.3, .32),)); curb_roof(b, h, .3, .36); barge(b, h.roof, h.y0 - .63, -1, .22, seed=17, horns=.8); barge(b, h.roof, h.y1 + .58, 1, .22, seed=18, horns=.8, plaited=False); face(b, h, h.y0, 5.45, .62, 2); h.lantern(b, 0, 2.45, 2.25, 5); h.wood(b, 3, .4, 3.4, 1.8, 4); h.drifts(b, 1, .2, 5.2, .7, .55, 3); h.drifts(b, 2, .2, 4.6, .75, .7, 2); return h


def home_in(b, h):
    floor_(b, h, seed=71); hearth_(b, h, .1, .3, .62, .52, seed=8, size=.6, e=2.6, hang=3.9); b += beam((-2.3, .3, 3.92), (2.3, .3, 3.92), .15, .17, SMOKED, V(0, 0, 1), 5, seg=3); bunk(b, h, -2.28, -.95, 1.15, 2.6 + 0, 1, 9, side=1, cloth_=(MADDER, MILK)) if False else bunk(b, h, -2.30, .10, 1.45, 2.58, 1, 9, side=1, cloth_=(MADDER, MILK), tent=True); bench_(b, h, (2.33, -2.3), (2.33, 1.0), .52, .46, 9, 3, side=1); shelf_(b, (1.35, 2.56, 1.4), (1, 0, 0), (0, -1, 0), 1.3, 3, 2); shelf_(b, (-2.28, -.6, 1.7), (0, 1, 0), (1, 0, 0), 1.2, 5, 1)
    props(h, ('table', -1.9, -.7, .10, 90, .9), ('chair', -1.25, -.75, .10, 90, .95), ('chest', 1.3, 2.25, .10, 0, .9), ('iFood_2', .9, .3, 3.8, 0, .8), ('rug', .2, -1.3, .105, 90, .85), ('iBand_3', 0, 2.62, 2.65, 0), ('iBand_2', 2.36, -.6, 2.6, -90, .9), ('basket', 1.9, 1.5, .10, 0), ('stool', -.75, .9, .10, 0), ('toyShip', -1.9, -.55, .92, 40), ('barrel', -2.0, -2.2, .10, 0, .85), ('firewood', .85, -.35, .10, 20))


def trollhome(b):
    """a house of trolls: everything half as big again, the logs whole trees"""
    h = House('cold_trollhome', 8.0, 9.4, 4.2, 9.6, .23, .25, .46, .75, (.8, .8), 1.14, seed=81); h.door(b, 0, 4.0, 2.1, 3.5, leaf='cold_leaf', style=0, seed=12); h.window(b, 0, 1.45, 1.75, 1.15, .95, 3, 2, 8, paint=WOAD); h.window(b, 0, 6.55, 1.75, 1.15, .95, 3, 2, 9, paint=WOAD); h.window(b, 0, 4.0, 5.9, 1.3, 1.0, 4, 3, 10, paint=WOAD); h.window(b, 1, 5.0, 1.8, 1.0, .8, 3, 2, 11); h.window(b, 3, 4.6, 1.8, 1.0, .8, 3, 2, 12); h.walls(b); h.roof.build(b, 81, .78, None, 1.25, raft=.11, holes=((.4, .5),)); curb_roof(b, h, .4, .54, .8); barge(b, h.roof, h.y0 - .84, -1, .38, .10, seed=21, horns=1.4); barge(b, h.roof, h.y1 + .84, 1, .38, .10, seed=22, horns=1.4, plaited=False); face(b, h, h.y0 - .05, 7.95, 1.35, 1); b += roots((0, h.y0 - .24, 7.45), (0, -1, 0), 2.2, .55, 4, .13, .06, n=3); h.lantern(b, 0, 2.55, 3.0, 4, 1.6); h.wood(b, 1, .4, 4.0, 2.4, 6); h.wood(b, 3, 5.6, 9.0, 2.2, 7); h.drifts(b, 3, .3, 5.2, .9, .8, 3); h.drifts(b, 2, .3, 7.7, 1.0, .9, 4); return h


def trollhome_in(b, h):
    floor_(b, h, seed=81); hearth_(b, h, 0, .4, 1.15, .9, seed=9, size=1.0, e=3.6, hang=5.6); b += beam((-3.8, .4, 5.62), (3.8, .4, 5.62), .28, .30, SMOKED, V(0, 0, 1), 5, seg=5); bunk(b, h, 1.9, 3.75, 1.3, 4.4, 1, 11, high=.72, side=-1, cloth_=(WOAD, WELD)); bench_(b, h, (3.72, -4.2), (3.72, .6), .85, .68, 11, 4, side=1); shelf_(b, (-1.6, 4.42, 2.0), (1, 0, 0), (0, -1, 0), 2.6, 11, 2)
    for x, y, a, k, s in ((-2.6, -1.0, 90, 1.0, 3), (-1.9, 1.9, 150, .9, 4)): trollchair(b, (x, y, .10), math.radians(a) + math.pi, k, s); h.d['solids'].append([x, -y, .5, .9]); h.d['seats'].append(dict(at=[x, .75, -y], yaw=round(math.radians(a), 3), big=True))
    b += [beam((-3.1, -3.6 + i * .30, 1.02), (-1.2, -3.6 + i * .30, 1.02), .29, .09, BOARD, V(0, 0, 1), i, seg=3) for i in range(4)]; b += [log((x, y, .10), (x, y, .98), .10, .09, PALE, 5, 9, 3) for x in (-2.9, -1.4) for y in (-3.5, -2.8)]; h.d['solids'] += [[-2.7, 3.15, .55, 1.1], [-1.7, 3.15, .55, 1.1]]
    props(h, ('chair', -2.15, -4.2, .10, 180), ('iBand_1', -3.76, .4, 3.4, 90, 1.5), ('iBand_2', 0, 4.45, 3.7, 0, 1.6), ('iHide_1', .2, -1.9, .11, 0, 1.3), ('bearRug', 0, 2.6, .10, 160, 1.1), ('barrel2', -3.2, 3.8, .10, 0, 1.2), ('barrel2', -2.3, 4.0, .10, 60, 1.1), ('chest', .2, 4.0, .10, 0, 1.4), ('iFood_1', -1.6, .4, 5.45, 0, 1.5), ('iFood_3', 1.7, .4, 5.45, 0, 1.5), ('cheeses', -2.5, -3.3, 1.08, 20), ('bucket', -1.6, -3.0, 1.08, 0), ('iLamp', -2.2, -3.1, 4.4, 0, 1.5), ('iFurs_2', 3.0, 3.9, .95, 0), ('iPlay', 1.4, -3.6, .10, 0), ('basket', 3.2, -3.9, .80, 0)); h.d['lamps'].append(dict(at=g3((-2.2, -3.1, 2.8)), warm=True, under=True, e=1.0, reach=8))


def trollchair(b, at, a=0.0, k=1.0, seed=0):
    """a chair for one of 2.3 m, its seat a riven log, its back a slab with a moon cut through it"""
    o = Bag(); R = np.random.RandomState(seed)
    for x in (-.36, .36):
        for y in (-.30, .30): o += log((x, y, 0), (x * .94, y * .92, .60), .085, .075, PALE, seed + 3, 9, 3)
    o += [beam((-.46, -.36 + i * .24, .64), (.46, -.36 + i * .24, .64), .235, .10, BOARD, V(0, 0, 1), i + seed) for i in range(4)]; o += [beam((x, .36, .66), (x * 1.05, .52, 1.75), .24, .07, BOARD, V(0, -1, 0), 7 + seed) for x in (-.26, 0, .26)]; o += beam((-.46, .52, 1.70), (.46, .52, 1.70), .16, .10, PALE, V(0, -1, 0), 3); o += moon((0, .425, 1.35), .15, (0, -1, 0), .3, WORN, h=.03); o += [beam((x, -.34, .98), (x, .46, 1.02), .11, .08, PALE, V(0, 0, 1), 4) for x in (-.50, .50)]; o += [log((x, -.30, .62), (x, -.30, .98), .05, .05, PALE, 5, 8, 2) for x in (-.48, .48)]; furry(o, (0, .0, .69), .42, .38, 1 + seed, 0, .06, .20); b.put(o, a, at, k)


def hall(b):
    """the Trollvinir's great hall: its front of whole trees stands in the cave's mouth, its back is open to the mountain (no wall at +y; the cave begins there)"""
    h = House('cold_hall', 11.6, 20.0, 5.2, 12.4, .27, .45, .60, 1.0, (1.3, 0.0), 1.18, sag=-.35, seed=91, soft=.45); h.door(b, 0, 5.8, 2.7, 4.0, leaf='cold_leaf', style=0, seed=15)
    for s in (2.0, 9.6): h.window(b, 0, s, 2.0, 1.5, 1.2, 4, 3, int(s), paint=MADDER)
    h.window(b, 0, 5.8, 6.9, 2.4, 1.3, 6, 3, 14, paint=MADDER)
    for s in (5.0, 12.0): h.window(b, 1, s, 2.6, 1.1, .8, 3, 2, int(s) + 20, shutters=False); h.window(b, 3, 20 - s, 2.6, 1.1, .8, 3, 2, int(s) + 30, shutters=False)
    h.walls(b, back=False); h.roof.build(b, 91, .90, None, 1.55, raft=.13, holes=((-4.5, .62), (4.0, .62)), back=False); curb_roof(b, h, -4.5, .66, .9); curb_roof(b, h, 4.0, .66, .9); barge(b, h.roof, h.y0 - 1.34, -1, .48, .12, seed=31, horns=2.0); b += turn(tilt(trollface(1, k=2.5), np.eye(3) * 2.5), 0, (0, h.y0 - .22, 10.1)); b += roots((0, h.y0 - .28, 9.1), (0, -1, 0), 3.4, .8, 5, .18, .08, n=4)
    for sg in (-1, 1):
        b += carvedpost((sg * 5.0, h.y0 - 1.05, 0), 5.0, .36, 13 + sg); b += carvedpost((sg * 2.1, h.y0 - 1.05, 0), 5.0, .32, 17 + sg); h.lantern(b, 0, 5.8 + sg * 2.05, 3.1, 5 + sg, 2.0)
        for x, r_ in ((5.0, .39), (2.1, .35)):
            for z in (2.2, 3.9): b += lathe([(r_, 0), (r_ + .02, .02), (r_ + .02, .13), (r_, .15)], pick(20, 9), '#b4673c', (sg * x, h.y0 - 1.05, z))
            h.d['solids'].append([sg * x, round(1.05 - h.y0, 2), .45, 5]) if not far() else 0
    b += beam((-5.9, h.y0 - 1.05, 5.15), (5.9, h.y0 - 1.05, 5.15), .42, .44, PALE, V(0, 0, 1), 6, ch=.05, seg=8); b += plait((-5.2, h.y0 - 1.28, 5.15), (5.2, h.y0 - 1.28, 5.15), .32, (0, -1, 0), WORN, None, 3, 14, .3, .04, 6); h.wood(b, 1, .6, 4.0, 2.6, 6); h.wood(b, 3, 16.0, 19.4, 2.6, 7); h.drifts(b, 1, 6.6, 19, 1.0, .9, 3); h.drifts(b, 3, 1, 15, 1.0, .9, 4); 
    if not far(): h.d['door_big'] = True
    return h


def hall_in(b, h):
    floor_(b, h, seed=91); hearth_(b, h, 0, -4.5, 1.25, 2.6, seed=11, size=1.25, e=4.2, hang=7.6); hearth_(b, h, 0, 4.0, 1.25, 2.4, seed=12, size=1.15, e=4.0); ys = [-7.6, -3.8, 0, 3.8, 7.6, 9.8]
    for i, y in enumerate(ys):
        zt = float(h.roof.z(3.2, y, .02)) - .72
        for sg in (-1, 1): b += carvedpost((sg * 3.2, y, .10), zt - .10, .27, i * 3 + sg, foot=False); h.d['solids'].append([sg * 3.2, round(-y, 2), .36, 5]); b += knee((sg * 3.2, y, 4.6), (sg * 1.6, y, zt + .04), .11, .22, PALE, 3, (sg * .5, 0, .5)); b += turn(tilt(trollface((i + (sg > 0)) % 5), np.eye(3) * .5), 0 if sg < 0 else 0, (sg * 3.2, y - .27, 3.55))
        b += beam((-3.8, y, zt + .10), (3.8, y, zt + .10), .32, .34, PALE, V(0, 0, 1), 5, ch=.04, seg=6); b += plait((-2.8, y - .17, zt + .10), (2.8, y - .17, zt + .10), .22, (0, -1, 0), WORN, None, 3, 10, .30, .03, 3)
        if i in (1, 3): c = V(0, y, 3.9); z = 4.0; b += tube(np.array([(math.cos(a) * 1.25, y + math.sin(a) * 1.25, z) for a in np.linspace(0, PI2, 21)]), [.07], 8, 24, hx(PALE[0])); b += [beam((-1.25, y, z), (1.25, y, z), .09, .09, PALE), beam((0, y - 1.25, z), (0, y + 1.25, z), .09, .09, PALE, V(0, 0, 1))]; [b.put(lantern((0, 0, 0), 1.4, j, .12), j, (math.cos(a) * 1.25, y + math.sin(a) * 1.25, z - .42)) for j, a in enumerate(np.arange(6) / 6 * PI2)]; b += [cord([(math.cos(a) * 1.25, y + math.sin(a) * 1.25, z), (0, y, zt)], .016, '#6d5a42') for a in np.arange(6) / 6 * PI2]; h.d['lamps'].append(dict(at=g3((0, y, 3.4)), warm=True, under=True, e=2.6, reach=13))
    for sg in (-1, 1): b += pole((sg * 3.2, h.y0 + .3, float(h.roof.z(3.2, 0, .02)) - .56), (sg * 3.2, h.y1, float(h.roof.z(3.2, 0, .02)) - .56), .18, .18, SMOKED, sg + 5, 11, 9)
    bench_(b, h, (5.42, -9.0), (5.5, 9.0), 1.0, .68, 21, 12, side=1); bench_(b, h, (-5.5, 9.0), (-5.42, -9.0), .95, .47, 22, 12, side=1)          # the trolls' side, and the folk's
    for sg, zt, w_ in ((1, 1.05, 1.0), (-1, .80, .85)):
        for y in (-6.2, -1.2, 5.6): x = sg * 4.0; b += [beam((x - w_ / 2 + (i + .5) * w_ / 4, y - 1.4, zt), (x - w_ / 2 + (i + .5) * w_ / 4, y + 1.4, zt), w_ / 4 - .006, .08, BOARD, V(0, 0, 1), i, seg=4) for i in range(4)]; b += [beam((x, y + q, .10), (x, y + q, zt - .05), .7, .12, PALE, V(0, 1, 0), 3) for q in (-1.1, 1.1)]; h.d['solids'] += [[x, round(-y + q, 2), .52, zt + .1] for q in (-1.0, 0, 1.0)]
    props(h, *[('iBand_%d' % (1 + i % 3), sg * 5.45, y, 4.1, -90 * sg, 1.7) for i, y in enumerate((-7.5, -2.4, 2.4, 7.4)) for sg in (-1, 1)], ('barrel2', 4.8, -9.3, .10, 0, 1.3), ('barrel2', -4.9, -9.2, .10, 0, 1.2), ('barrel', -4.0, -9.3, .10, 40), ('iHide_1', 0, 0, .11, 0, 1.4), ('bearRug', 0, 8.0, .10, 180, 1.3), ('iFood_1', 1.6, -3.8, 6.6, 0, 1.6), ('iFood_2', -1.6, 3.8, 6.6, 0, 1.6), ('cheeses', -4.0, -6.0, .86, 10), ('bucket', 4.0, -1.6, 1.10, 0, 1.2), ('basket', -4.0, -1.0, .85, 0), ('basket', 4.0, 5.2, 1.1, 30, 1.2), ('firewood', 1.9, -6.2, .1, 20, 1.5), ('firewood', 1.95, -6.0, .24, 60, 1.5)); trollchair(b, (0, 7.2, .10), 0, 1.5, 3); h.d['seats'].append(dict(at=[0, 1.05, -7.2], yaw=0.0, big=True)); h.d['solids'].append([0, -7.2, .75, 1.6])


house('cold_rowhouse_1', rowhouse, rowhouse_in)
house('cold_rowhouse_2', lambda b: rowhouse(b, 'cold_rowhouse_2', 2, 5.0, 9.2, 8.3, 3.35, WOAD, 'moon', 1.15), lambda b, h: rowhouse_in(b, h, 2, -1))
house('cold_rowhouse_3', lambda b: rowhouse(b, 'cold_rowhouse_3', 3, 6.2, 8.0, 7.2, 1.6, MADDER, 'face', 4.5), lambda b, h: rowhouse_in(b, h, 3, 1))
house('cold_home', home, home_in)
house('cold_longhouse', longhouse, longhouse_in)
house('cold_rockhouse', rockhouse, rockhouse_in)
house('cold_store', store, store_in)
house('cold_smithy', smithy, smithy_in)
house('cold_bath', bath, bath_in)
house('cold_weaver', weaver, weaver_in)
house('cold_trollhome', trollhome, trollhome_in)
house('cold_hall', hall, hall_in)


def leaf(b, seed=0):
    """a door 1.5 by 2.75 hung at its left edge (x 0), looking out along -y: broad boards, iron straps that end in curls, a ring, a carved moon to look out by"""
    w, hh, t = DW - .04, DH - .03, .07
    for i in range(5): b += beam((w * (i + .5) / 5, 0, .01), (w * (i + .5) / 5, 0, hh), w / 5 - .004, t, PALE if i % 2 else BOARD, (0, -1, 0), seed + i, ch=.012, seg=5)
    for z in (.42, 2.18):
        b += rib(np.array([(x, -t / 2 - .002, z) for x in np.linspace(0, w * .80, 9)]), (0, -1, 0), np.linspace(.11, .05, 9), .016, '#56585c'); b += [rib(curl((w * .80, -t / 2 - .002, z + s * .085), .085, .02, -s * 1.57, s * 3.3, (1, 0, 0), (0, 0, 1), 12), (0, -1, 0), np.linspace(.045, .02, 12), .014, '#56585c') for s in (-1, 1)]
        for x in (.12, .5, .9): b += ball((x, -t / 2 - .016, z), .018, 3, hx('#6d6f74'), 8, 5, .05, 0)
        b += beam((.05, t / 2 + .02, z), (w - .05, t / 2 + .02, z), .13, .04, SMOKED, (0, 1, 0), seed + 9)
    b += ring((w - .16, -t / 2 - .03, 1.12), .075, .013, '#56585c', (0, 1, 0), 7, 18); b += ball((w - .16, -t / 2 - .02, 1.20), .030, 3, hx('#6d6f74'), 9, 6, .05, 0); b += moon((w * .5, -t / 2 - .001, 1.62), .20, (0, -1, 0), .32, WORN, h=.028)
    for s_ in b.wood:
        if len(s_.f) and (s_.n is None): s_.normals()


piece('cold_leaf', lambda b: leaf(b), k=.5)

# The roofs over the lanes, laid end to end (read by cold_town.py). A straight one is 4 m of lane, running along y; its posts stand 2.45 m from the middle, one pair to a piece, at its middle, so that where
# two pieces meet nothing doubles. Under the tie beam 3.7 m are free, under the eaves 3.5. Lanes meet in three ways: a side lane runs into the flank of another, its first piece starting 3.3 m from that one's
# middle with a cold_lane_join on top; or they come together in a round (eight sides, each a lane may come in by), or in the market's great roof. A lane's end in the open is a cold_lane_mouth.
LW, LL, LE, LR = 2.45, 4.0, 4.25, 6.35
HANG = LE - .52            # the under side of the tie beam


def ld(name, ln=LL, **q):
    """what the game needs to know of a piece of lane: the room under it, its posts"""
    d = note(name, shapes=[name], size=[6.6, ln], floor=0.0, rooms=[dict(x0=-3.7, x1=3.7, z0=-ln / 2, z1=ln / 2, y=0.0, eave=4.1, ridge=6.35, along=0)], roof=dict(half=3.3, z0=-ln / 2, z1=ln / 2, eave=3.8, ridge=6.35, snow=.46), solids=[], lamps=[], seats=[], shafts=[], smokes=[], fires=[], things=[]); return d


def laneroof(y0=-LL / 2, y1=LL / 2, out=.85): return Roof(LW, LE, LR, y0, y1, out, 0.0, 1.12, .30)


def laneframe(b, y, seed, posts=(1, 1), carved=True, tie=True, lamp=0, d=None):
    """a pair of posts with their beam, the crooked braces under it, and a post up to the ridge"""
    for sg, on in zip((-1, 1), posts):
        if not on: continue
        b += carvedpost((sg * LW, y, 0), LE - .42, .165, seed + sg); b += knee((sg * (LW - .10), y, 2.45), (sg * (LW - 1.05), y, LE - .50), .085, .14, PALE, seed, (sg * .5, 0, .5)); b += [knee((sg * LW, y + k * .10, 2.75), (sg * LW, y + k * .95, LE - .30), .075, .12, PALE, seed + k, (0, k * .5, .5)) for k in (-1, 1)]
        if not far(): b += lathe([(.182, 0), (.190, .01), (.190, .05), (.182, .06)], 16, '#b4673c', (sg * LW, y, 2.17)); d and d['solids'].append([sg * LW, round(-y, 2), .22, 4.0])
    if tie:
        b += beam((-LW - .35, y, LE - .40), (LW + .35, y, LE - .40), .24, .24, PALE, V(0, 0, 1), seed, ch=.03, seg=5); b += beam((0, y, LE - .30), (0, y, LR - .62), .16, .16, PALE, V(0, 1, 0), seed + 1)
        for sg in (-1, 1): b += knee((0, y, LE + .30), (sg * .95, y, LE + .80), .055, .06, SMOKED, seed, (-sg * .3, 0, 1))
        if carved:
            for N in (V(0, -1, 0), V(0, 1, 0)): b += plait(V(-1.9, y, LE - .40) + N * .13, V(1.9, y, LE - .40) + N * .13, .15, N, WORN, None, 3 if seed % 2 else 2, 11, .30, .026, seed)
    if lamp:
        c = V(lamp * (LW - .62), y, 2.62); b += beam((lamp * (LW - .10), y, 3.02), (lamp * (LW - .74), y, 3.02), .055, .06, WALNUT, V(0, 0, 1), seed); b.put(lantern((0, 0, 0), 1.2, seed, .14), 0, tuple(c)); d and d['lamps'].append(dict(at=g3(c), warm=True, under=True, e=1.5, reach=9))


def laneplates(b, y0, y1, seed):
    for sg in (-1, 1): b += pole((sg * LW, y0 - .02, LE - .20), (sg * LW, y1 + .02, LE - .20), .115, .115, PALE, seed + sg, 10, 4)


def lane(b, d, seed=0, holes=(), bare=None, y0=-LL / 2, y1=LL / 2, frames=(0.0,), carved=True, snow=.50, lamp=0, thick=None):
    r = laneroof(y0, y1); laneplates(b, y0, y1, seed); [laneframe(b, y, seed + i, carved=carved, lamp=lamp, d=None if far() else d) for i, y in enumerate(frames)]; r.build(b, seed, snow, bare, 1.0, holes=holes, front=False, back=False, ice=.45, thick=thick); return r


def lanebench(b, d, sg, y0, y1, seed=0):
    """a bench along the lane's side, between the posts' feet and the walls"""
    x = sg * (LW + .10)
    for k in (-1, 0, 1): b += beam((x + k * .155, y0, .47), (x + k * .155, y1, .47), .15, .06, PALE, V(0, 0, 1), seed + k, ch=.012, seg=4)
    for y in (y0 + .25, y1 - .25): b += beam((x, y, 0), (x, y, .44), .34, .10, PALE, V(0, 1, 0), seed + 5)
    if not far():
        for y in (y0 * .5 + y1 * .5 - .5, y0 * .5 + y1 * .5 + .5): d['seats'].append(dict(at=g3((x, y, .50)), yaw=yaw_of((-sg, 0, 0))))
        for y in np.arange(y0 + .2, y1, .5): d['solids'].append([round(x, 2), round(-y, 2), .27, .55])


def lane_1(b): lane(b, ld('cold_lane_1'), 1, lamp=1)
def lane_2(b):
    """under a hole in the ridge: a curb of boards round it, the blue day falls in and lies on a heap of snow"""
    d = ld('cold_lane_2'); lane(b, d, 2, holes=((1.0, .62),)); R = .66
    for i in range(8): a, c = i / 8 * PI2, (i + 1) / 8 * PI2; p = lambda t: V(math.cos(t) * R, 1.0 + math.sin(t) * R, 0); m = (p(a) + p(c)) / 2; z = LR - abs(m[0]) * .85; b += dry(beam(p(a) + V(0, 0, z), p(c) + V(0, 0, z), .06, .62, SMOKED, unit(m - V(0, 1.0, 0)), 3 + i))
    b.white(cushion((.1, 1.05, .0), .82, .60, .17, 4, sag=.0)); b.white(cushion((.55, .60, .0), .42, .34, .11, 6, sag=0)); b.white(cushion((-.5, .75, .0), .30, .26, .09, 8, sag=0))
    if not far(): d['shafts'].append(g3((0, 1.0, .2)) + [round(LR + .2, 2)]); d['lamps'].append(dict(at=g3((0, 1.0, 3.9)), warm=False, under=True, e=1.1, reach=8))
def lane_3(b):
    """with a bench on either side, hides on one, and a place where the snow has slid from the turf"""
    d = ld('cold_lane_3'); lane(b, d, 3, bare=lambda y, x: .95 * ss(.95, .45, np.hypot((y + .2) / 1.15, (x - 1.75) / .8) + .5 * (noise(x * 2.1, y * 2.1) - .5)), lamp=-1); lanebench(b, d, 1, .35, 1.9, 3); lanebench(b, d, -1, -1.9, -.35, 5); furry(b, (-LW - .1, -1.1, .50), .5, .26, 2, math.pi / 2, .05, .10)


def curved(b0, angle, ln):
    """a straight piece laid round a bend that goes to its left (+y turns toward -x): R = ln / angle"""
    R = ln / angle
    def f(p): t = p[:, 1] / R; o = R + p[:, 0]; return np.stack([o * np.cos(t) - R, o * np.sin(t), p[:, 2]], 1)
    for L in (b0.wood, b0.snow, b0.light):
        for s in L: s.p = f(s.p); s.n = None
def lane_bend(b):
    ln, a = 3.93, math.pi / 8; d = ld('cold_lane_bend', ln); lane(b, d, 5, y0=-ln / 2, y1=ln / 2, lamp=1); curved(b, a, ln); d['turn'] = 22.5
    e = lambda y: [round(10 * math.cos(y / 10) - 10, 2), round(-10 * math.sin(y / 10), 2)]; d['ends'] = [e(-ln / 2) + [round(-a / 2, 4)], e(ln / 2) + [round(a / 2, 4)]]


def pediment(b, y, sg, seed=0, face=True):
    """boards that close a lane's end between its beam and its roof, a troll's face or a moon among roots on them"""
    under = lambda x: LR - .55 - abs(x) * .80; n = pick(20, 8); e = np.linspace(-LW - .3, LW + .3, n + 1); N = V(0, sg, 0)
    for i in range(n):
        x0, x1 = e[i], e[i + 1]; R = np.random.RandomState(seed + i); cc = vary(TARRED[R.randint(4)], R); ci = vary(SMOKED[R.randint(4)], R)
        for o, q in ((.03, cc), (-.03, ci)):
            P = np.array([[(x, y + sg * (o + (.02 if i % 2 else 0)), LE - .30), (x, y + sg * (o + (.02 if i % 2 else 0)), max(LE - .28, under(x)))] for x in (x0, x0 + .02, x1 - .02, x1)]); C = q * np.array([.6, 1, 1, .6])[:, None, None]; s = net(P, C); b += s if s.n[0] @ N * o > 0 else net(P, C, flip=True)
    if face: b += turn(tilt(trollface(2, k=.85), np.eye(3) * .85), 0 if sg < 0 else math.pi, (0, y + sg * .12, LE + .78))
    if not far(): b += roots((0, y + sg * .06, LE + .15), N, 1.9, .32, seed, .08, .035, n=2)


def lane_join(b):
    """a lane's roof run on into the round's or the market's: turf and snow cut off along the line where they go in under the great roof's own, and a carved gable at y 0 to look up at from the lane (which comes from -y and ends there)"""
    note('cold_lane_join', shapes=['cold_lane_join'], solids=[]); r = Roof(LW, LE, LR, 0, 2.6, .85, 0.0, 1.12, .30); o = Bag(); r.build(o, 7, .50, None, 9, front=False, back=False, purlins=False, ice=0, tuft=0)
    for L, to in ((o.wood, b.wood), (o.snow, b.snow)):
        for s in L:
            if s.n is None: s.normals()
            if L is o.wood and s.n[:, 2].mean() < .2: continue          # boards and rafters: nobody sees them here
            k = s.p[:, 2] > 4.30 + .84 * s.p[:, 1]; s.f = s.f[k[s.f].any(1)]
            if len(s.f): to.append(s)
    pediment(b, .02, -1, 3)


def across(name, arms, seed=0, snow=.50, lamp=True):
    """where lanes meet at right angles: eight metres square, one roof growing out of the other with valleys between. arms: which sides are open, of 'n' (+y), 's', 'e' (+x), 'w'"""
    def make(b):
        A = LL; d = note(name, shapes=[name], size=[8.0, 8.0], floor=0.0, rooms=[], solids=[], lamps=[], seats=[], shafts=[], smokes=[], fires=[], things=[], arms=arms, roof=dict(half=3.3, eave=3.8, ridge=6.35, snow=.46)); H = LW + .85; base = Roof(LW, LE, LR, -1, 1, .85, 0.0, 1.12, .30); cs = 'n' in arms and 's' in arms or 'n' in arms or 's' in arms
        X0, X1 = -A if 'w' in arms else -H, A if 'e' in arms else H; Y0, Y1 = -A if 's' in arms else -H, A if 'n' in arms else H
        # each arm's own roof runs to the middle and as far beyond as there is one across from it; a corner's end is hipped
        def z(x, y, soft=.30):          # (never times the sign of x or y: on the middle line that is nought, and a slit as high as the ridge stood open in the closed side)
            ns = np.where(y >= 0, 1.0 if 'n' in arms else 0.0, 1.0 if 's' in arms else 0.0); ew = np.where(x >= 0, 1.0 if 'e' in arms else 0.0, 1.0 if 'w' in arms else 0.0); a = base.z(np.where(ns > 0, x, np.maximum(np.abs(x), np.abs(y))), 0, soft); c = base.z(np.where(ew > 0, y, np.maximum(np.abs(x), np.abs(y))), 0, soft); return np.maximum(a, c)
        def inside(x, y):             # how far within the edge (negative: outside)
            v = []
            if 'n' in arms or 's' in arms: v.append(np.minimum.reduce([H - np.abs(x), (Y1 - y) if 'n' not in arms else 9 + 0 * y, (y - Y0) if 's' not in arms else 9 + 0 * y]))
            if 'e' in arms or 'w' in arms: v.append(np.minimum.reduce([H - np.abs(y), (X1 - x) if 'e' not in arms else 9 + 0 * x, (x - X0) if 'w' not in arms else 9 + 0 * x]))
            return np.maximum.reduce(v)
        ends = pick([.03, .09, .20, .36], [.10, .36]); st = pick(.33, .9); fine = pick([-.14, -.10, 0, .10, .24], [-.10, 0]); L_ = lambda a, c: np.unique(np.round(np.r_[np.linspace(a, c, int((c - a) / st) + 1), [s_ * (H - f_) for s_ in (-1, 1) for f_ in fine], [0], [s_ * (A - f_) for s_ in (-1, 1) for f_ in ends if a < s_ * (A - f_) < c]], 3)); xs, ys = L_(X0 - (.14 if 'w' not in arms else 0), X1 + (.14 if 'e' not in arms else 0)), L_(Y0 - (.14 if 's' not in arms else 0), Y1 + (.14 if 'n' not in arms else 0)); X, Y = np.meshgrid(xs, ys, indexing='ij'); In = inside(X, Y)
        def cut(s, lim): k = In.reshape(-1) >= lim; s.f = s.f[k[s.f].all(1)]; return s
        Z = z(X, Y); g = fbm(X, Y); b.__iadd__(cut(up_net(np.stack([X, Y, Z], -1), lerp(hx(TURF_), hx(TURF2), g[..., None])), -.001))
        Zu = z(X, Y, .05) - .26; way = np.where(base.z(X, 0) >= base.z(Y, 0), np.abs(X), np.abs(Y)); q = np.floor(way / .30); C = np.array([hx(c) for c in SMOKED])[(q.astype(int)) % 4] * (.80 + .25 * noise(X * 1.2, Y * 1.2))[..., None]; s = up_net(np.stack([X, Y, Zu], -1), C, w=DRY); s.f = s.f[:, ::-1]; s.normals(); b.__iadd__(cut(s, -.001))
        # where the next piece comes its snow rounds off and lies down on the turf, as a straight piece's does: left as it was cut, one saw in under a thin sheet wherever the next roof lies lower (a stair's, a step in the lane)
        off = np.minimum.reduce([9 + 0 * X] + [A - q for a, q in (('n', Y), ('s', -Y), ('e', X), ('w', -X)) if a in arms]); over = np.sqrt(np.clip(1 - (1 - np.clip(off / .36, 0, 1)) ** 2, 0, 1))
        dd = snow * (1 + .6 * (fbm(X * .34 + seed, Y * .34) - .5) + .35 * (noise(X * 1.15 + seed, Y * 1.15) - .5)) * np.clip(.18 + ss(-.14, .30, In) * .82, 0, 1) * over - .02 * (1 - over); b.white(paintsnow(cut(up_net(np.stack([X, Y, Z + dd - .10 * ss(.05, -.14, In)], -1), V(1, 1, 1)), -.141), seed))
        # the edges: turf's cut side, a log along it, icicles; two runs at each outer corner
        E = []
        for sx in (-1, 1):
            for sy in (-1, 1):
                ew, ns = ('e' if sx > 0 else 'w') in arms, ('n' if sy > 0 else 's') in arms
                if ns: E.append(((sx * H, sy * (H if ew else 0)), (sx * H, sy * A), (sx, 0)))
                elif not ns: E.append(((0, sy * H), (sx * H, sy * H), (0, sy))) if not ew else E.append(((0, sy * H), (sx * A, sy * H), (0, sy)))
                if ew and ns: E.append(((sx * H, sy * H), (sx * A, sy * H), (0, sy)))
                if not ew: E.append(((sx * H, 0), (sx * H, sy * H), (sx, 0))) if not ns else None
        for a, c, n in E:
            if n[0] and ('e' if n[0] > 0 else 'w') in arms and abs(a[1]) < H - .01: continue
            T = np.linspace(0, 1, pick(9, 3)); x, y = a[0] + (c[0] - a[0]) * T, a[1] + (c[1] - a[1]) * T; e = np.stack([x, y, z(x, y)], 1); N = V(n[0], n[1], 0); P = np.stack([e, e - V(0, 0, .13) + N * .02, e - V(0, 0, .26)], 1); C = np.stack([hx(TURF_) * .9, hx(TURF2), hx('#3f3527')])[None]; s = net(P, C); b += s if (s.n @ N).sum() > 0 else net(P, C, flip=True); b.white(icicles(e + N * .06 - V(0, 0, .16), seed + int(a[0] * 3), .45)); b += [pole(e[i] + N * .03 - V(0, 0, .06), e[i + 1] + N * .03 - V(0, 0, .06), .058, .055, OLDGREY, i, 8, 1) for i in range(len(T) - 1)] if not far() else []
        for a in arms:                                                            # and the turf's cut end there
            D = dict(n=V(0, 1, 0), s=V(0, -1, 0), e=V(1, 0, 0), w=V(-1, 0, 0))[a]; S = V(D[1], -D[0], 0); e = np.array([S * u + D * A for u in np.linspace(-H, H, pick(17, 9))]); e[:, 2] = z(e[:, 0], e[:, 1]); P = np.stack([e, e - V(0, 0, .13), e - V(0, 0, .26)], 1); C = np.stack([hx(TURF_) * .9, hx(TURF2), hx('#3f3527')])[None]; s = net(P, C); b += s if (s.n @ D).sum() > 0 else net(P, C, flip=True)
        for sx in (-1, 1):                                                        # four posts at the crossing, beams between them, braces, hip and ridge timbers
            for sy in (-1, 1):
                b += carvedpost((sx * LW, sy * LW, 0), LE - .42, .19, seed + sx + sy * 3); d['solids'].append([sx * LW, -sy * LW, .24, 4.0]) if not far() else 0; b += [knee((sx * (LW - .1), sy * LW, 2.6), (sx * (LW - 1.1), sy * LW, LE - .50), .085, .14, PALE, seed, (sx * .5, 0, .5)), knee((sx * LW, sy * (LW - .1), 2.6), (sx * LW, sy * (LW - 1.1), LE - .50), .085, .14, PALE, seed, (0, sy * .5, .5))]
                b += dry(tube(np.array([(sx * u, sy * u, float(z(sx * u, sy * u, .05)) - .38) for u in (.02, .8, 1.6, 2.45, H - .1)]), [.09, .10], pick(8, 4), pick(8, 4), hx(SMOKED[1]), cap=True)); b += lathe([(.205, 0), (.215, .01), (.215, .06), (.205, .07)], 16, '#b4673c', (sx * LW, sy * LW, 2.17)) if not far() else []
        for sg in (-1, 1):
            b += [beam((-LW - .35, sg * LW, LE - .40), (LW + .35, sg * LW, LE - .40), .24, .24, PALE, V(0, 0, 1), seed, ch=.03, seg=5), beam((sg * LW, -LW - .35, LE - .36), (sg * LW, LW + .35, LE - .36), .22, .22, PALE, V(0, 0, 1), seed + 1, ch=.03, seg=5)]
            if not far():
                for k in (-1, 1): b += [plait((-1.9, sg * LW + k * .13, LE - .40), (1.9, sg * LW + k * .13, LE - .40), .15, (0, k, 0), WORN, None, 3, 11, .30, .026, seed), plait((sg * LW + k * .12, -1.9, LE - .36), (sg * LW + k * .12, 1.9, LE - .36), .14, (k, 0, 0), WORN, None, 2, 11, .30, .026, seed)]
        for a in arms:
            D = dict(n=V(0, 1, 0), s=V(0, -1, 0), e=V(1, 0, 0), w=V(-1, 0, 0))[a]; S = V(D[1], -D[0], 0)
            for sg in (-1, 1): b += pole(tuple(S * sg * LW + D * (LW + .1) + V(0, 0, LE - .20)), tuple(S * sg * LW + D * (A + .02) + V(0, 0, LE - .20)), .115, .115, PALE, seed + sg, 10, 2); b += [dry(beam(tuple(D * u + V(0, 0, LR - .44)), tuple(D * u + S * sg * H * .97 + V(0, 0, float(base.z(H * .97, 0)) - .36)), .10, .10, SMOKED, V(0, 0, 1), int(u * 7), seg=2)) for u in ((2.9, 3.7) if not far() else ())]
            b += dry(beam((0, 0, LR - .52), tuple(D * A + V(0, 0, LR - .52)), .16, .18, SMOKED, V(0, 0, 1), 3))
            for sg in (-1, 1): d['rooms'] = d['rooms']
        nsr = dict(x0=-3.7, x1=3.7, z0=-(A if 'n' in arms else 3.7), z1=A if 's' in arms else 3.7, y=0.0, eave=4.1, ridge=6.35, along=0); ewr = dict(x0=-(A if 'w' in arms else 3.7), x1=A if 'e' in arms else 3.7, z0=-3.7, z1=3.7, y=0.0, eave=4.1, ridge=6.35, along=1); d['rooms'] = ([nsr] if 'n' in arms or 's' in arms else []) + ([ewr] if 'e' in arms or 'w' in arms else [])
        if lamp:
            b += cord([(0, 0, LR - .6), (0, 0, 3.4)], .014, '#6d5a42'); b.put(lantern((0, 0, 0), 1.9, seed, .1), .4, (0, 0, 2.98)); d['lamps'].append(dict(at=[0, 2.95, 0], warm=True, under=True, e=2.0, reach=11)) if not far() else 0
    piece(name, make)


def lane_mouth(b):
    """a lane's end in the open: two great posts, a troll who looks out from under the ridge, a lantern, the roof drawn out over it all; looks toward -y, its other end at y 1 joins the lane"""
    y0, y1 = -1.4, 1.0; d = ld('cold_lane_mouth', 2.4); d['rooms'][0].update(z0=-1.0, z1=1.4); r = Roof(LW, LE, lambda y: LR + .55 * ss(.8, -1.4, y), y0, y1, .85, (.55, 0.0), 1.12, .30); laneplates(b, y0 - .3, y1, 9); r.build(b, 9, .56, None, 1.0, front=True, back=False, ice=.6); barge(b, r, y0 - .58, -1, .30, .08, seed=4, horns=1.0)
    for sg in (-1, 1):
        p = (sg * (LW - .05), y0 + .25, 0); b += carvedpost(p, LE - .36, .27, 11 + sg); b += knee((sg * (LW - .25), y0 + .25, 2.55), (sg * (LW - 1.25), y0 + .25, LE - .46), .11, .16, PALE, 3, (sg * .5, 0, .5))
        for z in (2.17, 3.42): b += lathe([(.29, 0), (.305, .015), (.305, .085), (.29, .10)], pick(18, 9), '#b4673c', (p[0], p[1], z))
        b += turn(tilt(trollface(3 + (sg > 0), k=.36), np.eye(3) * .36), 0, (p[0], p[1] - .27, 1.55 + .8)) if not far() else []
        b.white(drift([(sg * 2.75, y0 - .2), (sg * 3.0, y0 + .9), (sg * 3.0, y1)], .55, .42, 5 + sg, 0))
        if not far(): d['solids'].append([p[0], -p[1], .34, 4.0])
    b += beam((-LW - .55, y0 + .25, LE - .36), (LW + .55, y0 + .25, LE - .36), .34, .36, PALE, V(0, 0, 1), 5, ch=.04, seg=6); N = V(0, -1, 0)
    if not far(): b += plait((-LW, y0 + .06, LE - .36), (LW, y0 + .06, LE - .36), .26, N, WORN, None, 3, 9, .30, .035, 5)
    b += turn(tilt(trollface(1, k=1.45), np.eye(3) * 1.45), 0, (0, y0 + .02, LE + 1.05))
    for sg in (-1, 1): b += roots((sg * .55, y0 + .10, LE + .55), N, 1.5, .5, 5 + sg, .11, .05, n=2, side=(sg,))
    c = V(1.45, y0 - .15, 3.02); b.put(lantern((0, 0, 0), 1.5, 3, .30), 0, tuple(c)); b += beam((1.45, y0 + .2, 3.70), (1.45, y0 - .25, 3.70), .06, .07, WALNUT, V(0, 0, 1), 4)
    if not far(): d['lamps'].append(dict(at=g3(c), warm=True, under=False, e=1.9, reach=11))


def lane_side(b, seed=0, window=True):
    """four metres of wall for a lane's side where no house stands: logs below, a hurdle of withies or a pane above, snow on its outer foot. Stands on x 0, the lane on its left (-x)"""
    n = 'cold_lane_side' if window else 'cold_lane_rail'; d = note(n, shapes=[n], walls=[[0, -2.0, 0, 2.0, .16, 3.4 if window else 1.1, -1.0]], panes=[], solids=[]); P = [(0, -2), (0, 2)]; holes = [(1.45, 2.65, 1.30, 2.10)] if window else []
    b += footing(P, -.4, .26, .34, 3); b += logwall(P, .22, 3.35 if window else 1.0, .135, 1, holes, 4 + seed, ext=0)
    if window:
        c = V(0, .05, 1.70); w_, l = panes(c + V(.05, 0, 0), 1.06, .66, (1, 0, 0), 3, 2, 3); b += w_; b.shine(l)
        for s in (-1, 1): b += beam((0, .05 + s * .56, 1.28), (0, .05 + s * .56, 2.12), .07, .30, PALE, (1, 0, 0)); b += beam((0, -.55, 1.70 + s * .37), (0, .65, 1.70 + s * .37), .07, .30, PALE, (1, 0, 0))
        b.white(turn(snowsheet(lambda u, v: np.stack([u, v, u * 0], -1), (-.6, .6), (-.08, .08), .12, 3, (.03, .03), .02, .08, .05, step=.2, corner=.05), math.pi / 2, (.20, .05, 1.36)))
    else: b.white(snowsheet(lambda u, v: np.stack([v, u, u * 0 + 1.02], -1), (-2, 2), (-.11, .11), .20, 4, (.0, .04), .03, .12, .05, step=.3, corner=.05))
    b.white(drift([(.32, -2), (.36, 0), (.32, 2)], .75, .62, 3, -.5, taper=.45))


def underboards(b, A, RR, zf, s0, s1, seed):
    """the boards one looks up into: eight fields of them, each board from one hip to the next"""
    n = pick(int((s1 - s0) * A / .32), 3); e = np.linspace(s0, s1, n + 1); R = np.random.RandomState(seed + 4)
    for i in range(8):
        t, t2 = (i - .5) * math.pi / 4, (i + .5) * math.pi / 4; a, c = V(math.cos(t), math.sin(t), 0) * RR, V(math.cos(t2), math.sin(t2), 0) * RR
        for j in range(n):
            g = e[j + 1] - e[j]; row = [(e[j], .0), (e[j] + g * .06, -.012), (e[j + 1] - g * .06, -.012), (e[j + 1], .0)]; U = np.linspace(0, 1, pick(4, 2)); P = np.array([[(a + (c - a) * u) * s + V(0, 0, float(zf(s)) - .24 + dz) for s, dz in row] for u in U]); cc = vary(SMOKED[R.randint(4)], R, .12); s = up_net(P, cc * (np.array([.55, 1, 1, .55])[None] * (.86 + .26 * noise(U * 2.2 + j, i * 3.3))[:, None])[..., None], w=DRY); s.f = s.f[:, ::-1]; s.normals(); b += s


def octagon(b, name, A, eave, ridge, y=0.0, inner=None, hole=.7, seed=0, snow=.52, out=.85, posts=.21):
    """a roof with eight sides, each A from the middle and as wide as A * .83: lanes come in by any of them"""
    d = ld(name); d['size'] = [2 * A + 1.7] * 2; q = A * .925; d['rooms'] = [dict(x0=-q, x1=q, z0=-q, z1=q, y=0.0, eave=eave, ridge=ridge, along=0)]; d['sides'] = [round(i * math.pi / 4, 4) for i in range(8)]; d['joins_at'] = round(A + .90, 2); RR = A / math.cos(math.pi / 8)
    zf = lambda s: eave + (ridge - eave) * np.where(s < 1, np.clip(1 - s, 0, 1) ** 1.10, -(s - 1) * 1.05); n8, per = 8, pick(5, 1); k = n8 * per; TH = np.arange(k) / k * PI2 + math.pi / 8
    def rad(t): m = np.mod(t - math.pi / 8, math.pi / 4) - math.pi / 8; return A / np.cos(m)          # how far out the eight-sided edge lies that way (corners at odd eighths)
    s_in = hole / A; S = np.r_[s_in, np.linspace(s_in, 1 + out / A, pick(11, 5))[1:]]
    def sheet_(up, rev, C, w=0.0): P = np.array([[(math.cos(t) * rad(t) * s, math.sin(t) * rad(t) * s, float(zf(s)) + up) for t in TH] for s in S]); q_ = up_net(P, C(P), loop=True, w=w); (setattr(q_, 'f', q_.f[:, ::-1]), q_.normals()) if rev else 0; return q_
    b += sheet_(0, False, lambda P: lerp(hx(TURF_), hx(TURF2), fbm(P[..., 0], P[..., 1])[..., None])); underboards(b, A, RR, zf, s_in, 1 + out / A, seed)
    e = 1 + out / A; E = np.array([(math.cos(t) * rad(t) * e, math.sin(t) * rad(t) * e, float(zf(e))) for t in TH]); q_ = net(np.stack([E, E - V(0, 0, .24)]), hx(TURF2), loop=True); b += q_ if ((q_.p * V(1, 1, 0)) * q_.n).sum() > 0 else net(np.stack([E, E - V(0, 0, .24)]), hx(TURF2), loop=True, flip=True)
    hip = lambda t, s, dz: V(math.cos(t) * RR * s, math.sin(t) * RR * s, float(zf(s)) + dz)
    for i in range(8):
        t, t2 = (i + .5) * math.pi / 4, (i + 1.5) * math.pi / 4; b += dry(tube(np.array([hip(t, s, -.36) for s in (s_in, .35, .7, 1.0, e - .03)]), [.10, .12], pick(9, 4), pick(9, 4), lambda u, a, p: hx(SMOKED[i % 4]) * (.82 + .3 * noise(np.cos(a) * 3, np.sin(a) * 3, u * 9))[:, None], cap=True))
        for s in ((.5, .8) if A > 6 else (.62,)): b += dry(beam(hip(t, s, -.42), hip(t2, s, -.42), .15, .15, SMOKED, V(0, 0, 1), i, seg=3))
        a, c = hip(t, 1, 0), hip(t2, 1, 0); a[2] = c[2] = eave - .20; b += pole(a, c, .13, .13, PALE, i, 10, 4); m = (a + c) / 2; N = -unit(m * V(1, 1, 0))
        b += carvedpost((a[0], a[1], 0), eave - .30, posts, seed + i); b += [knee((a[0] + D[0] * .14, a[1] + D[1] * .14, 2.75), tuple(a + D * 1.15 + V(0, 0, .02)), .085, .14, PALE, i, tuple(-D * .5 + V(0, 0, .5))) for D in (unit(c - a), unit(hip(t - math.pi / 4, 1, 0) * V(1, 1, 0) - a * V(1, 1, 0)))]
        b += plait(a + (c - a) * .12 + N * .13, a + (c - a) * .88 + N * .13, .15, N, WORN, None, 2 + i % 2, 9, .30, .026, i) if not far() else []
        if not far(): d['solids'].append([round(a[0], 2), round(-a[1], 2), posts + .06, 4.0])
        b.white(icicles([E[(i * per + j) % k] - V(0, 0, .14) for j in range(per + 1)], i, .5))
    sn = np.r_[S[:1] * 1.35, S[1:-1], e, e + .02, e + .012, e - .04, e - .10]; hh = np.r_[.15, np.full(len(S) - 2, 1.0), .85, .55, .25, -.02, -.12]; T2 = np.arange(k * pick(2, 1)) / (k * pick(2, 1)) * PI2 + math.pi / 8
    P = []
    for s, h_ in zip(sn, hh):
        x, y_ = np.cos(T2) * rad(T2) * s, np.sin(T2) * rad(T2) * s; dd = snow * (1 + .6 * (fbm(x * .4 + seed, y_ * .4) - .5) + .3 * (noise(x * 1.2, y_ * 1.2) - .5)); lp = max(0, s - e) * A; P.append(np.stack([x * (1 + .012 * (noise(x, y_) - .5)), y_ * (1 + .012 * (noise(x + 5, y_) - .5)), zf(min(s, e)) + dd * h_ - .10 * (s >= e)], 1))
    b.white(paintsnow(up_net(np.array(P), V(1, 1, 1), loop=True), seed)); d['roof'] = dict(half=round(A + out, 2), eave=eave, ridge=ridge); return d, zf


def curb(b, r, z, h_, n=8, w=.07):
    """the frame round a smoke hole"""
    for i in range(n): a, c = (i / n + .5 / n) * PI2, ((i + 1) / n + .5 / n) * PI2; p, q = V(math.cos(a) * r, math.sin(a) * r, z), V(math.cos(c) * r, math.sin(c) * r, z); b += beam(p, q, w, h_, SMOKED, unit((p + q) * V(1, 1, 0)), i); 


def lane_round(b):
    """where lanes meet: a hanging wheel of lanterns over the crossing"""
    d, zf = octagon(b, 'cold_lane_round', 4.6, LE + .55, 8.8, seed=3, hole=.75); curb(b, .80, float(zf(.16)) + .15, .75); z = 3.75; b += tube(np.array([(math.cos(a) * 1.05, math.sin(a) * 1.05, z) for a in np.linspace(0, PI2, 21)]), [.05], pick(7, 4), 20, hx(PALE[0])); b += [beam((-1.05, 0, z), (1.05, 0, z), .07, .07, PALE), beam((0, -1.05, z), (0, 1.05, z), .07, .07, PALE, V(0, 0, 1))]
    for i in range(4): a = (i + .5) * math.pi / 2; p = V(math.cos(a) * 1.05, math.sin(a) * 1.05, z); b.put(lantern((0, 0, 0), 1.2, i, .10), a, tuple(p - V(0, 0, .38))); b += cord([p, (0, 0, z + 1.9)], .012, '#6d5a42')
    b += cord([(0, 0, z + 1.9), (0, 0, float(zf(.17)) - .3)], .016, '#6d5a42'); b += dry(beam((-1.6, 0, float(zf(.30)) - .45), (1.6, 0, float(zf(.30)) - .45), .14, .16, SMOKED, V(0, 0, 1)))
    if not far(): d['lamps'].append(dict(at=(0, 3.2, 0), warm=True, under=True, e=2.6, reach=13)); d['shafts'].append([0, .1, 0, 8.5])


def market(b):
    """the market place's great roof: eight posts within, a fire in the middle and the smoke's way out over it"""
    d, zf = octagon(b, 'cold_market', 9.5, LE + .55, 12.7, seed=8, hole=1.25, snow=.60, posts=.24); curb(b, 1.32, float(zf(.14)) + .15, 1.1, 8, .09); RI = 5.0; pts = [V(math.cos((i + .5) * math.pi / 4) * RI, math.sin((i + .5) * math.pi / 4) * RI, 0) for i in range(8)]; zt = float(zf(RI / 9.5)) - .62
    for i, p in enumerate(pts):
        q = pts[(i + 1) % 8]; b += carvedpost(tuple(p), zt, .27, 40 + i); b += beam(p + V(0, 0, zt), q + V(0, 0, zt), .24, .26, PALE, V(0, 0, 1), i, seg=4); m = unit(q - p); b += [knee(tuple(p + m * .2 + V(0, 0, zt - 1.5)), tuple(p + m * 1.35 + V(0, 0, zt - .10)), .11, .18, PALE, i, tuple(-m * .5 + V(0, 0, .5))), knee(tuple(q - m * .2 + V(0, 0, zt - 1.5)), tuple(q - m * 1.35 + V(0, 0, zt - .10)), .11, .18, PALE, i, tuple(m * .5 + V(0, 0, .5)))]
        if not far():
            N = -unit(p); b += turn(tilt(trollface(i % 4, k=.42), np.eye(3) * .42), math.atan2(N[1], N[0]) + math.pi / 2, tuple(p + N * .27 + V(0, 0, 3.05))); d['solids'].append([round(p[0], 2), round(-p[1], 2), .34, 4.0])
        c = p - unit(p) * .75 + V(0, 0, 2.75); b += beam(p + V(0, 0, 3.28), p - unit(p) * .85 + V(0, 0, 3.28), .06, .07, WALNUT, V(0, 0, 1)); b.put(lantern((0, 0, 0), 1.3, i, .22), i * .8, tuple(c)); (i % 2 == 0 and not far()) and d['lamps'].append(dict(at=g3(c), warm=True, under=True, e=1.5, reach=9))
    if not far():          # lanterns on lines across it, high up
        for i in range(4): swag(b, pts[i] + V(0, 0, 4.7), pts[i + 4] + V(0, 0, 4.7), .55, lambda bb, p, j: bb.put(lantern((0, 0, 0), .8, j, .12), j, tuple(p - V(0, 0, .30))) if j % 2 == 0 and np.hypot(p[0], p[1]) > 1.6 else None, i, 1.1)
        # the fire in the middle under the great kettle (cold_things.py), and four benches turned to it
        d['things'].append(['cold_kettle', 0, .03, 0, 0]); d['fires'].append(dict(at=[0, .17, 0], size=.62, e=2.8, reach=14)); d['smokes'].append([0, 2.2, 0]); d['solids'].append([0, 0, .70, 1.1])
        for i in range(4):
            a = i * math.pi / 2; x, z = math.sin(a) * 2.9, math.cos(a) * 2.9; back = a + math.pi; d['things'].append(['cold_bench', round(x, 2), .05, round(z, 2), round(back, 3)])
            for k in (-.6, .3): d['seats'].append(dict(at=[round(x + math.cos(back) * k + math.sin(back) * .02, 2), .55, round(z - math.sin(back) * k + math.cos(back) * .02, 2)], yaw=round(back, 3)))
            d['solids'] += [[round(x + math.cos(back) * k, 2), round(z - math.sin(back) * k, 2), .28, .55] for k in (-.8, 0, .8)]
    d['shafts'].append([0, .3, 0, 11.5])


def planks(b, y0, y1, wd=3.7, seed=0, bend=None):
    """the way under foot: halved logs laid across, worn, the snow trodden down along both sides"""
    R = np.random.RandomState(seed + 5); y = y0; k = pick(1, 3)
    while y < y1 - .05:
        w = min(R.uniform(.17, .26) * k, y1 - y); l = wd / 2 * R.uniform(.92, 1.04); r_ = wd / 2 * R.uniform(.92, 1.04); cc = vary(OLDGREY[R.randint(3)] if R.rand() < .6 else BOARD[R.randint(4)], R, .1); X = np.linspace(-l, r_, 6); z = .055 + R.uniform(-.008, .010); prof = [(.0, -.05), (.012, -.012), (.05, 0), (w - .05, 0), (w - .012, -.012), (w, -.05)] if not far() else [(0, -.02), (w, -.02)]; P = np.array([[(x, y + u, z + dz + .006 * noise(x * 3, y)) for u, dz in prof] for x in X]); worn = np.exp(-(X / 1.0) ** 2) * .20; C = cc * ((.80 + .3 * noise(X * 1.7, y * 3) + worn)[:, None] * (np.array([.45, .8, 1, 1, .8, .45]) if not far() else np.ones(2)))[..., None]; b += up_net(P, C); y += w
    for sg in (-1, 1): b.white(drift([(sg * (wd / 2 + .30), y0), (sg * (wd / 2 + .36), (y0 + y1) / 2), (sg * (wd / 2 + .30), y1)], .52, .15, seed + sg, 0, .4, 0.0))


piece('cold_lane_1', lane_1); piece('cold_lane_2', lane_2); piece('cold_lane_3', lane_3); piece('cold_lane_bend', lane_bend); across('cold_lane_cross', 'nsew', 3); across('cold_lane_tee', 'nse', 5); across('cold_lane_corner', 'se', 7); piece('cold_lane_join', lane_join); piece('cold_lane_mouth', lane_mouth); piece('cold_lane_side', lane_side); piece('cold_lane_rail', lambda b: lane_side(b, 5, False)); piece('cold_lane_round', lane_round); piece('cold_market', market)
piece('cold_way_1', lambda b: planks(b, -2, 2, seed=1)); piece('cold_way_2', lambda b: planks(b, -2, 2, seed=2))
def bent(b): planks(b, -1.965, 1.965, seed=3); curved(b, math.pi / 8, 3.93)
piece('cold_way_bend', bent)


def flags(b, A, seed=0, keep=None):
    """a round place's floor: flat stones laid ring by ring, worn smooth, a little snow left in the joints at the rim"""
    R = np.random.RandomState(seed + 8); r_ = .45; j = 0; k = pick(1, 2.2)
    P = np.array([[(math.cos(t) * q, math.sin(t) * q, z) for t in np.arange(16) / 16 * PI2 + math.pi / 8] for q, z in ((.02, .0), (A * .7, .0), (A * 1.02, .0), (A * 1.10, -.06))]); b += up_net(P, hx('#5d5a5c'), loop=True)
    while r_ < A * .98:
        w = R.uniform(.55, .85) * k; n = max(5, int(PI2 * (r_ + w / 2) / (R.uniform(.7, 1.0) * k)))
        for i in range(n):
            if keep is not None and r_ < keep: continue
            a0, a1 = (i + .03 + (j % 2) * .5) / n * PI2, (i + .97 + (j % 2) * .5) / n * PI2; cc = hx(ROCKS[R.randint(4)]) * R.uniform(.82, 1.08); z = .035 + R.uniform(-.008, .012); m = V(math.cos((a0 + a1) / 2), math.sin((a0 + a1) / 2), 0) * (r_ + w / 2); c = np.array([V(math.cos(a) * q, math.sin(a) * q, 0) for q, a in ((r_ + .02, a0), (r_ + .02, (a0 + a1) / 2), (r_ + .02, a1), (r_ + w * .5, a1), (r_ + w - .02, a1), (r_ + w - .02, (a0 + a1) / 2), (r_ + w - .02, a0), (r_ + w * .5, a0))]) + R.normal(0, .02, (8, 3)) * V(1, 1, 0); L = np.stack([m + (c - m) * f_ + V(0, 0, z + dz) for f_, dz in ((1, -.05), (.93, 0), (.02, .006))] if not far() else [m + (c - m) * f_ + V(0, 0, z) for f_ in (1, .02)]); q_ = up_net(L, cc * (np.array([.45, 1, 1.06]) if not far() else np.ones(2))[:, None, None], loop=True); b += q_
        r_ += w; j += 1


piece('cold_way_round', lambda b: flags(b, 5.1, 1)); piece('cold_way_market', lambda b: flags(b, 10.2, 2, .9))

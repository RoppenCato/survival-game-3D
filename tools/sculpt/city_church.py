"""blender -b --factory-startup -P tools/sculpt/city_church.py -- <work>/city_church [names] : the town's stone church with its west tower and bell, and the small chapel of the castle (Angus, GD's order E2,
2026-12-29). As the first stone churches of Scania and Gotland: thick walls, small round windows high up, a nave, a narrower choir, a round end; limewashed and painted within. The door looks to the street (-y)."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import city_stone as S
from city_house import *
FL = .30; TW = .85          # the floor over the ground; how thick the walls are
RD, OC, BL, GN = '#94452f', '#c08f45', '#55708a', '#6f7d4c'
def wallof(at, u0, u1, z1, holes, seed, top=None, inside=True, big=1.35, band=True, w=None):
    """a wall of the church: stones without, white lime within, with a painted border"""
    zt = z1 if top is None else float(np.max(top(np.linspace(u0, u1, 41)))); k = None if top is None else (lambda a, b: b < top(a) - .24); q = dict(big=big, weather=w or worn(0, zt, .5, .45, seed), farstep=2.2, step=.7); L = [mason(at, u0, u1, S.DEEP + 1.2, zt, seed, holes, keep=k, back=top is None, **q)]
    if top is not None: L.append(panel(at, u0, u1, S.DEEP + 1.2, zt, holes, top, 0, wash='mud', seed=seed, step=.8, foul=0))
    for i, o in enumerate(holes): L += [arch(at, o, seed + 10 + i, .30 if o.r < .5 else .42, out_=(.05, .09))] + ([tunnel(at, o, 0, TW + .02, seed + 20 + i, big=1.6, nick=0, plain=True)] if not far_() else [dark(at, o.u - o.r, o.u + o.r, o.z0, o.top - .06, .012, '#2b2622')])
    if inside and not far_(): L += lime(lambda a, b, h: at(-np.asarray(a, float), b, -TW - np.asarray(h, float)), -u1, -u0, z1, [Hole(-o.u, o.r * 2, o.z0, o.zs) for o in holes], seed + 30, top, band)
    return L
def lime(inn, u0, u1, z1, holes, seed, top=None, band=True, z0=FL - .05):
    zt = z1 if top is None else float(np.max(top(np.linspace(u0, u1, 41)))) - .1; L = [panel(inn, u0, u1, z0, zt, holes, top or flat_top(z1 + 9), 0, wash='white', seed=seed, step=.4, foul=0)]
    if band:
        n = max(9, int((u1 - u0) / .06)); x = np.linspace(u0 + .02, u1 - .02, n); N = nrm(inn); free = lambda z: np.array([not any(abs(u - o.u) < o.r + .06 and o.z0 - .1 < z < o.top + .1 for o in holes) for u in x])
        for z, w, c in ((FL + 1.10, .10, RD), (FL + 1.24, .035, OC), (z1 - .60, .05, RD), (z1 - .22, .05, RD)):
            f = free(z); [L.append(ribbon(inn(x[a:b], np.full(b - a, z), np.full(b - a, .012)), w, np.full(b - a, .004), c, N)) for a, b in runs(f)]
        f = free(z1 - .4); [L.append(ribbon(inn(x[a:b], z1 - .41 + .10 * np.sin(x[a:b] * 6 + p), np.full(b - a, .013 + .002 * p)), .045, np.full(b - a, .004), c, N)) for a, b in runs(f) for p, c in ((0, BL), (math.pi, OC))]          # a plait under the beams
        for o in holes: t = np.linspace(0, math.pi, 17); L.append(ribbon(inn(o.u + np.cos(t) * (o.r + .12), o.zs + np.sin(t) * (o.r + .12), t * 0 + .013), .10, np.full(17, .004), RD, N))
    return L
def runs(f):
    e = np.flatnonzero(np.diff(np.concatenate([[0], f.astype(int), [0]]))); return [(a, b) for a, b in zip(e[0::2], e[1::2]) if b - a > 2]
def trusses(half, ys, z1, rise, seed):
    if far_(): return []
    L = [bars([(-half, y, z1 - .02) for y in ys], [(half, y, z1 - .02) for y in ys], .24, .26, (0, 0, 1), TIMB['dark'], seed, 6, grain=1), bars([(s * half * .5, y, z1) for y in ys for s in (1, -1)], [(-s * half * .10, y, z1 + rise * .82) for y in ys for s in (1, -1)], .13, .15, (0, 1, 0), TIMB['dark'], seed + 1, 3, grain=0)]
    for y in ys: f = lambda a, b, h, y=y: np.stack(np.broadcast_arrays(np.asarray(a, float), y - .125 - np.asarray(h, float), np.asarray(b, float)), -1); x = np.linspace(-half + .9, half - .9, 60); L += [ribbon(f(x, z1 - .02 + .07 * np.sin(x * 5 + p), x * 0 + .008), .035, np.full(60, .006), c, V(0, -1, 0)) for p, c in ((0, OC), (math.pi, RD))]
    return L
def cross(x, y, z, k, seed, c='#8a6f4a', d=.10): return [bar((x, y, z), (x, y, z + k), .13 * k, d, (0, -1, 0), [c], seed), bar((x - k * .30, y, z + k * .66), (x + k * .30, y, z + k * .66), .13 * k, d, (0, -1, 0), [c], seed + 1)]
def church(name, seed, half, y0, y1, wall, rise, choir, apse, tower=None, cover='tile', win=(), cot=False):
    """half, y0, y1: the nave; choir: (half breadth, length, wall, rise); apse: its radius and wall; tower: (half breadth, belfry floor, eaves, spire)"""
    if not want(name): return
    ch, cl, cw, cr = choir; y2 = y1 + cl; ar, aw = apse; ty = y0 - 2 * tower[0] + .3 if tower else y0; DR = Hole(0, 1.5 if tower else 1.25, FL, FL + (1.75 if tower else 1.55)); SD = Hole(y0 + 2.6, 1.15, FL, FL + 1.55); W = lambda y: Hole(y, .55, wall - 1.95, wall - .95); CA = Hole(0, ch * 1.12, FL, cw - 1.5)
    KF = [FL, 4.0, 7.6, tower[1]] if tower else []; TA = tower[0] - TW if tower else 0
    def build():
        L = []; far = far_(); F, B, R_, L_ = PL_(y0), PL_(y1, -1), SD_(half), SD_(-half, -1); T = tent(half + .05, wall, rise)
        L += wallof(F, -half, half, wall, [DR] if not tower else [Hole(0, 1.5, FL, FL + 1.75)], seed, T); L += wallof(B, -half, half, wall, [CA], seed + 50, T)
        L += wallof(R_, y0, y1, wall, [SD] + [W(y) for y in win], seed + 100); L += wallof(L_, -y1, -y0, wall, [W(-y) for y in win], seed + 150)
        for x, y in ((half, y0), (-half, y0), (half, y1), (-half, y1)): L.append(quoins(x, y, wall, seed + int(x * 3 + y), 1 if y == y1 else -1))
        # the choir and its round end
        q = [Hole(y1 + cl * .5, .5, cw - 1.7, cw - .85)]; L += wallof(SD_(ch), y1, y2, cw, q, seed + 200); L += wallof(SD_(-ch, -1), -y2, -y1, cw, [Hole(-o.u, o.r * 2, o.z0, o.zs) for o in q], seed + 230); L += wallof(PL_(y2, -1), -ch, ch, cw, [Hole(0, (ar - TW) * 2 - .1, FL, aw - ar + .35)], seed + 260, tent(ch + .05, cw, cr)); [L.append(quoins(x, y2, cw, seed + 9 + int(x))) for x in (ch, -ch)]
        A_ = lambda a, b, h: np.stack(np.broadcast_arrays(np.cos(np.asarray(a) / ar) * (ar + h), y2 + np.sin(np.asarray(a) / ar) * (ar + h), np.asarray(b, float)), -1); h = [Hole(ar * math.pi * t, .42, aw - 1.75, aw - 1.0) for t in (.25, .5, .75)]; L.append(mason(A_, 0, ar * math.pi, S.DEEP + 1.2, aw, seed + 300, h, big=1.05, weather=worn(0, aw, .5, .4, seed), farstep=.9, step=.5))
        for i, o in enumerate(h): L += [arch(A_, o, seed + 310 + i, .24, out_=(.05, .08)), tunnel(A_, o, 0, TW, seed + 320 + i, plain=True, nick=0, big=1.4) if not far else dark(A_, o.u - o.r, o.u + o.r, o.z0, o.top - .06, .012, '#2b2622')]
        ai = ar - TW; I_ = lambda a, b, h: np.stack(np.broadcast_arrays(np.cos(math.pi - np.asarray(a) / ai) * (ai - h), y2 + np.sin(math.pi - np.asarray(a) / ai) * (ai - h), np.asarray(b, float)), -1)
        if not far:
            s = net(I_, 0, ai * math.pi, FL - .05, aw - ai * .62, .22, [Hole(ai * math.pi * t, .42, aw - 1.75, aw - 1.0) for t in (.25, .5, .75)]); s.normals(); s.n = -unit(s.p - V(0, y2, 0)) * V(1, 1, 0); s.n = unit(s.n + V(0, 0, 1e-6)); s.c = np.tile(hx('#e3dbc5'), (len(s.p), 1)) * (.93 + .10 * noise(s.p[:, 0] * 2, s.p[:, 2] * 2))[:, None]; band = np.abs(s.p[:, 2] - FL - 1.15) < .12; s.c[band] = hx(RD); L.append(both_ways(s))
            m, n = 13, 9; a, e = np.meshgrid(np.linspace(0, math.pi, m), np.linspace(0, math.pi / 2, n), indexing='ij'); P = np.stack([np.cos(a) * np.cos(e) * ai, y2 + np.sin(a) * np.cos(e) * ai, aw - ai * .62 + np.sin(e) * ai * .95], -1).reshape(-1, 3); i, j = np.meshgrid(np.arange(m - 1), np.arange(n - 1), indexing='ij'); k = (i * n + j).ravel(); d = Skin(P, np.concatenate([np.stack([k, k + 1, k + n + 1], 1), np.stack([k, k + n + 1, k + n], 1)])); d.n = -unit(P - V(0, y2, aw - ai * .62)); e = np.arcsin(np.clip((P[:, 2] - aw + ai * .62) / (ai * .95), 0, 1)); d.c = lerp(np.tile(hx('#4f6f8c'), (len(P), 1)), hx('#3f5a78'), ss(.2, 1.2, e)[:, None]); d.c[e < .1] = hx(OC); L.append(both_ways(d)); R = rs(seed + 5)
            for _ in range(44): t, e = R.uniform(.1, math.pi - .1), R.uniform(.15, 1.35); c = V(math.cos(t) * math.cos(e), math.sin(t) * math.cos(e), math.sin(e) * .95) * ai * .985 + V(0, y2, aw - ai * .62); q = ball(c, .035, 1, hx('#e3c77a'), 4, 3); L.append(q)          # a painted heaven with stars over the altar
        # roofs
        nr = roof(half + .05, y0 - (.02 if tower else .35), y1 + .30, wall, rise, seed + 400, cover, .42, 'dark', inside=True, horns=False); L += nr; L += roof(ch + .05, y1 + .1, y2 + .30, cw, cr, seed + 420, cover, .36, 'dark', inside=True, horns=False); L += conehalf(ar + .30, aw, min(cr * .82, 2.6), y2, seed + 440, cover)
        L += trusses(half, [y for y in np.arange(y0 + 2.2, y1 - .5, 2.6)], wall, rise, seed + 450); L += trusses(ch, [y1 + cl * .55], cw, cr, seed + 460)
        L += cross(0, y1 + .3, wall + rise + .05, .95, seed) + (cross(0, y0 - .3, wall + rise + .05, .95, seed) if not tower else [])
        if not far:
            fl = lambda x0, x1, a, b, sd: mason(UP_(FL), x0, x1, a, b, sd, pal=FLAG, big=2.0, warp=0, proud=(.004, .016), tilt=.02, nick=.1, plain=True); hi = ch * .56; L += [fl(-half + TW, half - TW, y0 + TW - .02, y1 - TW + .02, seed + 500), fl(-ch + TW, ch - TW, y1, y2 - TW + .02, seed + 501), fl(-hi, hi, y1 - TW, y1 + .02, seed + 503), fl(-ai, ai, y2 - TW, y2 + ai * .72, seed + 502), fl(-DR.r, DR.r, y0, y0 + TW, seed + 504)]; L.append(block(lambda u, z, h: np.stack(np.broadcast_arrays(np.asarray(u, float), y2 - .1 - np.asarray(h, float), np.asarray(z, float)), -1), -.95, .95, -.75, .15, FL, FL + 1.0, seed + 505, 'fblr', big=1.4, warp=0, nick=0)); L.append(bar((-1.08, y2 + .20, FL + 1.06), (1.08, y2 + .20, FL + 1.06), 1.05, .12, Z_, FLAG, seed + 506, 3, grain=0))
            c = np.array([[[u, y2 - .27 - .0 * v, FL + 1.135 - .0 * v] if v == 0 else [u, y2 - .36, FL + 1.135 - v] for v in (0, .02, .3, .6)] for u in np.linspace(-1.0, 1.0, 12)]); col = np.tile(hx('#e8e0cc'), (12, 4, 1)); col[:, 3] = hx(RD); L.append(sheet(c, col.reshape(-1, 3), .012)); L += cross(0, y2 + .45, FL + 1.12, .85, seed + 507, '#c9a44e', .06); L += [k for x in (-.7, .7) for k in (lathe([(.09, FL + 1.12), (.03, FL + 1.16), (.03, FL + 1.38), (.07, FL + 1.41), (.025, FL + 1.42), (.025, FL + 1.62), (.002, FL + 1.63)], 9, hx('#c9b27a'), (x, y2 + .35, 0)),)]
            font = lathe([(.34, 0), (.34, .10), (.18, .16), (.16, .50), (.42, .66), (.46, .96), (.36, .96), (.32, .80), (.01, .74)], 18, hx('#a39b8c'), (half - TW - 1.1, y0 + TW + 1.4, FL)); font.c = font.c * (.85 + .3 * noise(font.p[:, 0] * 9, font.p[:, 1] * 9, font.p[:, 2] * 9))[:, None]; L += [font, lid_(half - TW - 1.1, y0 + TW + 1.4, FL + .86, .36)]
            L += [q for s_ in (1, -1) for q in (bar((s_ * (half - TW - .24), y0 + 4.4 if s_ > 0 else y0 + TW + .3, FL + .44), (s_ * (half - TW - .24), y1 - TW - .3, FL + .44), .42, .07, Z_, OAKG, seed + 510 + s_, 8), bars([(s_ * (half - TW - .24), y, FL) for y in np.linspace(y0 + 4.6, y1 - TW - .5, 6)], [(s_ * (half - TW - .24), y, FL + .42) for y in np.linspace(y0 + 4.6, y1 - TW - .5, 6)], .34, .07, (0, 1, 0), OAKG, seed + 512, 1, grain=0))]          # benches along the walls: one stood in a church
        L += [walllamp((s_ * (half - TW - .28), y, FL + 1.9), V(s_, 0, 0), .28) for s_ in (1, -1) for y in ((y0 + 5.2, y1 - 1.6) if y1 - y0 > 9 else (y1 - 1.5,))] + ([walllamp((0, y0 + TW + .28, FL + 2.9), V(0, -1, 0), .28)] if tower else []) if not far else []
        if tower: L += westtower(seed + 600, ty, KF, far)
        if cot: L += [bars([(x, y0 + .3, wall + rise - .5) for x in (-.55, .55)], [(x, y0 + .3, wall + rise + 1.35) for x in (-.55, .55)], .15, .15, (0, 1, 0), TIMB['dark'], seed + 700, 3)] + turned([k for k in roof(.42, -.8, .8, 0, .55, seed + 701, 'shake', .2, 'dark', inside=True, horns=False) if k is not None and (setattr(k, 'p', k.p + V(-y0 - .3, 0, wall + rise + 1.32)) or True)]) + [shift_(q, V(0, y0 + .3, wall + rise + .30)) for q in bell_(.62)]
        for i, o in enumerate(([DR] if not tower else []) + [SD]): at = F if o is DR else R_; L.append(block(lambda u, z, h, at=at, o=o: at(o.u + np.asarray(u, float), z, np.asarray(h, float)), -.85, .85, 0, .42, -.4, FL - .14, seed + 720 + i, 'flrt', pal=FLAG, big=2, warp=0, nick=.2))
        return [k for k in L if k is not None]
    def shift_(q, d): q.p = q.p + d; return q
    def westtower(sd, ty, KF, far):
        th, bf, te, sp = tower; cy = (ty + y0 + .3) / 2 - .15; L = []; mv = lambda at: at; F, B, R_, L_ = PL_(ty), PL_(ty + 2 * th, -1), SD_(th), SD_(-th, -1); door = Hole(0, 1.5, FL, FL + 1.75); snd = [Hole(u, .78, bf + 1.0, bf + 2.35) for u in (-.52, .52)]; mid = ty + th
        for at, u, h in ((F, 0, [door, Hole(0, .5, 5.4, 6.1)]), (B, 0, []), (R_, mid, [Hole(mid, .4, 8.8, 9.6)]), (L_, -mid, [Hole(-mid, .4, 5.0, 5.8)])):
            H = h + [Hole(u + o.u, o.r * 2, o.z0, o.zs) for o in snd]; L += wallof(at, u - th, u + th, te, H if at is not B else H + [door], sd + int(u) + len(h) * 7, inside=False, big=1.45); inn = lambda a, b, q, at=at: at(-np.asarray(a, float), b, -TW - np.asarray(q, float)); L.append(mason(inn, -u - th + TW, -u + th - TW, FL - .1, te, sd + 40 + len(h), [Hole(-o.u, o.r * 2, o.z0, o.zs) for o in (H if at is not B else H + [door])], big=2.0, warp=0, nick=0, step=.8) if not far else None)
            L.append(bars([at(u, bf + .95, .02)], [at(u, bf + 2.45, .02)], .16, .22, nrm(at), LIME, sd + 41, 2, grain=0)); L.append(bar(at(u - th - .04, bf + .55, .04), at(u + th + .04, bf + .55, .04), .22, .16, nrm(at), LIME, sd + 42, 7, grain=0))
        [L.append(quoins(x, y, te, sd + 43 + int(x) + int(y), 1 if y > mid else -1)) for x in (th, -th) for y in (ty, ty + 2 * th)]
        q = S.spire(4, th + .45, te - .05, sp, sd + 50, w=.24, show=.36); L += S.moved(q, 0, mid); L += cross(0, mid, te + sp - .1, 1.3, sd + 51, '#5b5147', .07)
        FF = S.flights(TA, KF)
        for i, z in enumerate(KF):
            if far: continue
            if i: a, b, y, w, h = FF[i]; L += S.moved(S.flight(a, b, y, KF[i - 1] + .02, z, w, sd + i * 9) + S.disc(TA + .03, z, sd + 60 + i, h, wide=lambda y: TA + .03), 0, mid, 0, math.pi / 2)      # along the sides: the first flight went slantwise across both doors
            else: L.append(mason(UP_(FL), -TA, TA, ty + TW - .02, ty + 2 * th - TW + .02, sd + 70, pal=FLAG, big=1.9, warp=0, proud=(.004, .016), tilt=.02, plain=True)); L += [mason(UP_(FL), -.75, .75, a, b, sd + 71, pal=FLAG, big=1.9, warp=0, proud=(.004, .016), tilt=.02, plain=True) for a, b in ((ty - .02, ty + TW), (ty + 2 * th - TW, y0 + .02))]
        L += [bar((-TA, mid, bf + 2.75), (TA, mid, bf + 2.75), .26, .28, Z_, TIMB['dark'], sd + 80, 3)]; L += [shift_(q, V(0, mid, bf + 1.55)) for q in bell_(1.0)]
        for i in range(2): L.append(block(lambda u, z, h, i=i: np.stack(np.broadcast_arrays(np.asarray(u, float), ty - .0 - i * .4 - np.asarray(h, float), np.asarray(z, float)), -1), -1.35, 1.35, 0, .42, -.4, FL - .15 - i * .13, sd + 90 + i, 'flrt', pal=FLAG, big=2, warp=0, nick=.2))
        return L
    row = Row(name); row.update(kind='church' if tower else 'chapel', foot=dict(x0=rd(-half - .2), x1=rd(half + .2), z0=rd(-(y2 + ar)), z1=rd(-ty + (.9 if tower else .5))), over=dict(x0=rd(-half - .6), x1=rd(half + .6), z0=rd(-(y2 + ar + .4)), z1=rd(-ty + .9)), eave=wall, ridge=rd(wall + rise), floor=FL, enter=True, cover=cover)
    r = row; m = TW / 2; top = wall + rise
    for y, H in ((y0 + m, [DR]), (y1 - m, [CA])): o = H[0]; r.wall(-half, y, -o.r, y, m, -2, top); r.wall(o.r, y, half, y, m, -2, top); r.wall(-o.r, y, o.r, y, m, o.top, top)
    r.wall(half - m, y0, half - m, SD.u - SD.r, m, -2, wall); r.wall(half - m, SD.u + SD.r, half - m, y1, m, -2, wall); r.wall(half - m, SD.u - SD.r, half - m, SD.u + SD.r, m, SD.top, wall); r.wall(-half + m, y0, -half + m, y1, m, -2, wall)
    for s in (1, -1): r.wall(s * (ch - m), y1, s * (ch - m), y2, m, -2, cw); r.wall(s * (ar - TW), y2 - m, s * ch, y2 - m, m, -2, cw)
    e = np.linspace(0, math.pi, 9); C = [(math.cos(a) * (ar - m), y2 + math.sin(a) * (ar - m)) for a in e]; [r.wall(*p, *q, m, -2, aw) for p, q in zip(C[:-1], C[1:])]
    r.box(-half + TW, half - TW, y0, y1, FL); r.box(-ch + TW, ch - TW, y1 - TW, y2 + (ar - TW) * .7, FL); r.box(half - TW, half, SD.u - SD.r, SD.u + SD.r, FL); r.box(half, half + .42, SD.u - .85, SD.u + .85, FL - .14); r.wall(-.95, y2 + .2, .95, y2 + .2, .5, FL, FL + 1.1); r.wall(half - TW - 1.1, y0 + TW + 1.39, half - TW - 1.1, y0 + TW + 1.41, .42, FL, FL + 1)
    r.put('doors', half, SD.u, FL, 90, w=1.15, h=rd(SD.top - FL), open=True, round=True, leaf='city_doorRound_1', hinge=-1)
    if tower:
        th = tower[0]; mid = ty + th; tz = tower[2]
        for y in (ty + m, ty + 2 * th - m): r.wall(-th, y, -.75, y, m, -2, tz); r.wall(.75, y, th, y, m, -2, tz); r.wall(-.75, y, .75, y, m, DR.top, tz)
        for s in (1, -1): r.wall(s * (th - m), ty, s * (th - m), ty + 2 * th, m, -2, tz)
        FF = S.flights(TA, KF)
        for i, z in enumerate(KF):
            if i: a, b, y, w, h = FF[i]; r.stand([(-y + w / 2, mid + a), (-y - w / 2, mid + a), (-y - w / 2, mid + b), (-y + w / 2, mid + b)], [KF[i - 1], KF[i - 1], z, z])
            h = FF[i][4] if i else None; S.floor_row(r, lambda y: TA + .02, -TA - .02, TA + .02, (-h[3], -h[2], h[0], h[1]) if h else None, z, 0, mid)
        r.box(-.75, .75, ty, y0 + .2, FL); [r.box(-1.35, 1.35, ty - .42 - i * .4, ty - i * .4, FL - .15 - i * .13) for i in range(2)]; r.put('doors', 0, ty, FL, 0, w=1.5, h=rd(DR.top - FL), open=True, round=True, leaf='city_doorRound_1', hinge=-1); r['bell'] = dict(x=0.0, y=rd(tower[1] + 1.6), z=rd(-mid)); r['top'] = tower[1]
        r.put('lamps', 0, y0 + TW + .28, FL + 2.9, 180)
    else: r.put('doors', 0, y0, FL, 0, w=1.25, h=rd(DR.top - FL), open=True, round=True, leaf='city_doorRound_1', hinge=-1); r.box(-.85, .85, y0 - .42, y0, FL - .14); r['bell'] = dict(x=0.0, y=rd(top + .4), z=rd(-y0 - .3))
    for s in (1, -1):
        for y in ((y0 + 5.2, y1 - 1.6) if y1 - y0 > 9 else (y1 - 1.5,)): r.put('lamps', s * (half - TW - .28), y, FL + 1.9, -90 * s)
        for y in win: r.put('windows', s * half, y, wall - 1.2, 90 * s, w=.55, h=1.25, open=False)
        r.put('seats', s * (half - TW - .25), (y0 + y1) / 2 + 1, FL, -90 * s)
    r['rooms'] += [dict(x0=rd(-half + TW), x1=rd(half - TW), z0=rd(-y1 + TW), z1=rd(-y0 - TW), y=FL, ceil=wall, top=rd(top)), dict(x0=rd(-ch + TW), x1=rd(ch - TW), z0=rd(-y2 - ar + TW), z1=rd(-y1 + TW), y=FL, ceil=cw, top=rd(cw + cr))]; r['altar'] = dict(x=0.0, y=rd(FL + 1.12), z=rd(-y2 - .2)); r['stand_priest'] = dict(x=0.0, y=FL, z=rd(-y2 + 1.0), yaw=0.0)
    keep(r); both(name, build, .16, None)
def lid_(x, y, z, r_, c='#6f8f96', n=16): t = np.arange(n) / n * 6.2832; s = Skin(np.concatenate([[(x, y, z)], np.stack([x + np.cos(t) * r_, y + np.sin(t) * r_, t * 0 + z], 1)]), [(0, i + 1, (i + 1) % n + 1) for i in range(n)]); s.n = np.tile(Z_, (n + 1, 1)); s.c = np.tile(hx(c), (n + 1, 1)); return s
def quoins(x, y, z1, seed, sy=1):
    """dressed stones up a corner, long and short by turns, standing a little proud of both faces; sy: which way is out along y"""
    A, B, W = [], [], []; sx = 1 if x > 0 else -1; n = int(z1 / .42); h = z1 / n
    for i in range(n): a, b = (.72, .40) if i % 2 else (.40, .72); q = y + sy * (.04 - b / 2); A.append((x + sx * .04, q, (i + .5) * h)); B.append((x + sx * (.04 - a), q, (i + .5) * h)); W.append(b)
    return bars(A, B, h - .016, np.array(W), (0, 1, 0), LIME, seed, 1, ch=.03, wob=.006, grain=0, tone=(.98, 1.10))
def bell_(k):
    s = lathe([(.40, 0), (.42, .03), (.36, .14), (.29, .34), (.26, .58), (.22, .70), (.10, .77), (.02, .79), (.02, .74), (.2, .66), (.24, .5), (.33, .1), (.38, .0)], 20 if not far_() else 8, hx('#a5793d')); s.p = s.p * k; s.c = np.clip(s.c * (.7 + .55 * noise(s.p[:, 0] * 6, s.p[:, 1] * 6, s.p[:, 2] * 3))[:, None], 0, 1); return [s, bar((-.30 * k, 0, .86 * k), (.30 * k, 0, .86 * k), .14 * k, .16 * k, Z_, TIMB['dark'], 3), log((0, 0, .66 * k), (0, 0, .02), .02 * k, .055 * k, '#4d4a48', 3, 6, 2)]
def conehalf(r_, z, high, y2, seed, cover):
    """half a pointed roof over the round end"""
    S_ = math.hypot(r_, high); C, K = r_ / S_, high / S_; n = 7; L = []
    for i in range(n):
        q = (i + .5) * math.pi / n; N, U = V(math.cos(q), math.sin(q), 0), V(-math.sin(q), math.cos(q), 0); T_ = math.tan(math.pi / n / 2)
        def at(t, b, h, N=N, U=U): t, b, h = np.broadcast_arrays(np.asarray(t, float), np.asarray(b, float), np.asarray(h, float)); d = r_ - b * C; return N * (d + h * K)[..., None] + U * ((t * 2 - 1) * np.maximum(d, .01) * T_)[..., None] + V(0, y2, 0) + V(0, 0, 1) * (z + b * K + h * C)[..., None]
        L.append(shakes(at, 0, S_ - .1, lambda b: 2 * T_ * max(.02, r_ - b * C), seed + i, ['#a5492f', '#b3563a', '#97412b', '#ad5f43'] if cover == 'tile' else SHAKE, w=.2, show=.28)); P = np.stack([N * r_ - U * r_ * T_, N * r_ + U * r_ * T_, V(0, 0, high - .03)]) + V(0, y2, z - .03); u = Skin(P, [(0, 1, 2)]); u.normals(); u.c = np.tile(hx('#4d4136'), (3, 1)); L.append(both_ways(u))
    return L
church('city_church_1', 2001, 5.0, -7.5, 8.0, 6.2, 5.0, (3.6, 5.2, 4.7, 3.8), (2.9, 4.0), (3.35, 11.4, 15.4, 7.2), 'tile', (-3.2, .6, 4.4)); church('city_chapel_1', 2101, 3.3, -4.6, 3.6, 4.4, 3.5, (2.5, 3.2, 3.6, 2.6), (2.0, 3.1), None, 'shake', (0.8,), cot=True)
both('city_bell_1', lambda: bell_(1.0), .05, None)
O.save()

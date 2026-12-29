"""blender -b --factory-startup -P tools/sculpt/city_houses.py -- <work>/city_houses [names] : the houses of the southern city (Angus, GD's order E2, 2026-12-29), and a row of data for each in
assets/models/city_buildings.json. How a house is built: city_house.py. Gable to the street unless it is `turned`; the street is at -y (in the game +z), the middle of the plot over 0,0."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from city_house import *
SIDES = ('front', 'back', 'right', 'left')
def house(name, kind, half, y0, y1, st, cover, rise, seed, enter=True, hearth=None, walls_in=(), over=.45, eaves=.40, turn=False, extra=None, wood='tar', deep=-1.6, vent=True, horns=True, chim=None, floor='board', base=.22, stair=None, moss=None, pal=None, sag=.10, back_over=.22, carve=None, heads=None, size=.85, rake=0, bow=0.0, things=(), lamps=(), beds=(), seats=(), fill=None):
    """st: its storeys from the ground up, each a dict: z0, z1, jut (how far it stands out over the street), wall, wash, wood, rails, ops {side: [openings]}"""
    if not want(name): return
    row = Row(name); row['kind'] = kind; H = st[-1]['z1'] + rise; top_y0 = y0 - st[-1].get('jut', 0); R = rs(seed); IN = .16
    def faces(yf): return dict(front=(PL_(yf), -half, half), back=(PL_(y1, -1), -half, half), right=(SD_(half), yf, y1), left=(SD_(-half, -1), -y1, -yf))
    def build():
        L = []; far = far_()
        L += plinth(-half, half, y0, y1, base - .02, seed, deep)
        for i, s in enumerate(st):
            yf = y0 - s.get('jut', 0); z0, z1 = s['z0'], s['z1']; last = i == len(st) - 1; F = faces(yf); op = s.get('ops', {}); en = enter and i == 0; wd_ = s.get('wood', wood)
            for k in SIDES:
                at, u0, u1 = F[k]; ops = op.get(k, []); g = last and k in ('front', 'back'); top = tent(half, z1, rise, .0) if g else flat_top(z1); zt = z1 + rise if g else z1; w = s.get('wall_' + k, s['wall']); sd = seed + i * 40 + SIDES.index(k) * 9
                if w == 'daub':
                    L.append(panel(at, u0, u1, z0, zt, ops, top, 0, wash=s.get('wash_' + k, s.get('wash', 'cream')), seed=sd, inner=IN if en or (last and enter and len(st) == 1) else None, foul=1 if i == 0 else .35)); L.append(frame(at, u0, u1, z0, z1, ops, top, sd, wd_, rails=s.get('rails', ()), gable=(half, z1, rise) if g else None, step=s.get('step', 1.1), braces=s.get('braces', False)))
                    for q in range(s.get('bald', 1) if k != 'back' else 0): u, z = R.uniform(u0 + .8, u1 - .8), z0 + R.uniform(.5, 2.0); L.append(bald(at, u, z, R.uniform(.16, .30), sd + q, s.get('wash', 'cream'))) if not any(abs(u - o.u) < o.r + .5 for o in ops) else None
                elif w == 'arcade': L.append(arcade(at, u0, u1, z0, z1, s.get('bays', 4), sd, s.get('plank', 'brown'))); L.append(planks(at, u0, u1, z1, top, [o for o in ops if o.z0 > z1], sd + 1, s.get('plank', 'brown'))) if g else None
                elif w == 'plank': L.append(planks(at, u0, u1, z0, top, ops, sd, s.get('plank', 'grey'), batten=s.get('batten', False))); L.append(frame(at, u0, u1, z0, z1, ops, flat_top(z1), sd, wd_, posts=(u0 + .1, u1 - .1), rails=(), braces=False, gable=None))
                elif w in ('board', 'log'):
                    if w == 'log': wide = (lambda z: (-half * (1 - max(0, z - z1) / rise), half * (1 - max(0, z - z1) / rise))) if g else None; L.append(courses(at, u0 - (.22 if w == 'log' else 0), u1 + .22, z0, z1, ops, sd, wood=s.get('plank', 'brown'), kind='log', w=.25)); L.append(courses(at, u0, u1, z1, zt - .1, ops, sd + 1, wide, s.get('plank', 'brown'), 'log', .25)) if g else None
                    else: wide = (lambda z: (-half * min(1, 1 - (z - z1) / rise), half * min(1, 1 - (z - z1) / rise))) if g else None; q = panel(at, u0, u1, z0, zt, ops, top, -.03, wash='mud', seed=sd, inner=IN - .03 if en else None); L.append(q); L.append(courses(at, u0, u1, z0, zt - .08, ops, sd, wide, s.get('plank', 'brown'), 'board')); L.append(frame(at, u0, u1, z0, z1, ops, top, sd, wd_, posts=(u0 + .09, u1 - .09), braces=False, foot_=True))
                elif w == 'stone':
                    q = dict(pal=s.get('pal', LIME), weather=worn(0, zt, .4, .4, sd), farstep=2.5, step=.7, big=s.get('big', 1.4)); L.append(mason(at, u0, u1, z0 - .3, zt, sd, ops, keep=(lambda a, b: b < top(a) - .12) if g else None, back=not g, **q))
                    if g: L.append(panel(at, u0, u1, z0 - .3, zt, ops, top, 0, wash='mud', seed=sd, step=.8, foul=0))
                    if en: L.append(mason(lambda a, b, h, at=at: at(-np.asarray(a, float), b, -.42 - np.asarray(h, float)), -u1 + .42, -u0 - .42, z0, z1, sd + 4, [o.flip() if isinstance(o, Op) else Hole(-o.u, o.r * 2, o.z0, o.zs) for o in ops], big=1.9, warp=0, nick=0, step=.9)) if not far else None
                for j, o in enumerate(ops):
                    if not isinstance(o, Op): L += [arch(at, o, sd + j, .26, out_=(.06, .09)), tunnel(at, o, 0, .45, sd + j, big=1.2, plain=True, nick=0) if en and not far else dark(at, o.u - o.r, o.u + o.r, o.z0, o.top - .06, .012, '#2b2521')]; continue
                    if w == 'arcade' and o.z0 < z1: continue
                    if o.k == 'win': L.append(window_(at, o, sd + j, wd_, PAINT[o.o.get('paint')] if o.o.get('paint') else None, en and o.o.get('open', True)))
                    if o.k == 'shop': L.append(shopfront(at, o, sd + j, wd_, PAINT[o.o.get('paint', 'red')], en))
                    if o.k == 'door':
                        L.append(doorframe(at, o, sd + j, wd_, o.o.get('carved', False)))
                        if not en: L.append(doorleaf(at, o.u - o.r, o.r * 2, o.z0, o.z1, sd + j, PAINT[o.o.get('paint')] if o.o.get('paint') else None, 1 if j % 2 else -1))
                        if not far and i == 0: q = at(o.u, .0, .33); a, b = (1.25, .46) if k in ('front', 'back') else (.46, 1.25); L.append(block(lambda u, z, h, q=q: np.stack(np.broadcast_arrays(q[0] + np.asarray(u, float), q[1] - np.asarray(h, float), np.asarray(z, float)), -1), -a / 2, a / 2, -b / 2, b / 2, -.3, .13, sd + 3, 'fblrt', pal=FIELD, big=2.6, warp=0, nick=.3))
                        if o.o.get('hood') and not far:          # a small roof over the door
                            N = nrm(at); z = o.z1 + .34; A = [at(o.u - o.r - .30, z + .34 - b * .55 * .5, .02 + b * .5) for b in (.25, .75, 1.25)]; B = [at(o.u + o.r + .30, z + .34 - b * .55 * .5, .02 + b * .5) for b in (.25, .75, 1.25)]; L.append(bars(A, B, .56, .035, N * .5 + V(0, 0, 1), OAKG, sd + 5, 4)); L.append(bars([at(o.u + q * (o.r + .16), z - .42, .03) for q in (1, -1)], [at(o.u + q * (o.r + .16), z + .06, .62) for q in (1, -1)], .07, .08, N, TIMB[wd_], sd + 6, 2))
            if i:          # the plate the upper storey stands on, all round
                zz = (st[i - 1]['z1'] + z0) / 2; h = z0 - st[i - 1]['z1'] + .24; P = [(half - .06, y0, y1), (-half + .06, y0, y1)]; L.append(bars([(x, a, zz) for x, a, b in P], [(x, b, zz) for x, a, b in P], h, .20, (1, 0, 0), TIMB[wd_], seed + 74, 6)); L.append(bar((-half, y1 - .06, zz), (half, y1 - .06, zz), h, .20, (0, 1, 0), TIMB[wd_], seed + 75, 5)); L.append(bar((-half, y0 + .06, zz), (half, y0 + .06, zz), h, .20, (0, 1, 0), TIMB[wd_], seed + 76, 5))
            if s['wall'] == 'stone':          # dressed corner stones, long and short by turns
                n = int(round((z1 - base) / .33)); e = np.linspace(base - .02, z1 - .02, n + 1); A, B, up = [], [], []
                for sx, sy, cy in ((1, -1, yf), (-1, -1, yf), (1, 1, y1), (-1, 1, y1)):
                    for q in range(n): a, b = (.62, .32) if q % 2 else (.32, .62); z = (e[q] + e[q + 1]) / 2; A.append((sx * (half + .035), cy + sy * (.035 - b / 2), z)); B.append((sx * (half + .035 - a), cy + sy * (.035 - b / 2), z)); up.append(b)
                L.append(bars(A, B, (z1 - base) / n - .014, np.array(up), (0, 1, 0), LIME, seed + 78, 2, ch=.035, wob=.008, grain=0, tone=(.96, 1.10)))
            if i and s.get('jut', 0):          # what carries the storey that juts out: beam ends, a cut sill, knees
                j = s['jut']; n = int(round(2 * half / .62)); X = np.linspace(-half + .12, half - .12, n + 1); N = V(0, -1, 0); L.append(bars([(x, y0 + .5, z0 - .14) for x in X], [(x, yf - .10, z0 - .14) for x in X], .15, .20, (0, 0, 1), TIMB[wd_], seed + 70, 3, grain=1, end='#8d7658')); L.append(bar((-half - .04, yf + .02, z0 + .05), (half + .04, yf + .02, z0 + .05), .22, .24, N, TIMB[wd_], seed + 71, 6)); q = floorboards(-half, half, yf, y0 + .3, z0 - .02, seed + 72); L.append(q if q is not None else quadz(-half, half, yf, y0 + .2, z0 - .05, '#4d4034'))
                L.append(bars([(x, y0 - .02, z0 - .85) for x in (-half + .12, half - .12)], [(x, yf + .10, z0 - .24) for x in (-half + .12, half - .12)], .13, .16, N, TIMB[wd_], seed + 73, 3))
                if s.get('frieze') and not far: x = np.linspace(-half + .1, half - .1, 60); L.append(ribbon(np.stack([x, x * 0 + yf - .125, z0 + .05 + .045 * np.sin(x * 9)], 1), .028, np.full(60, .008), PAINT[s['frieze']], N)); L.append(ribbon(np.stack([x, x * 0 + yf - .125, z0 + .05 - .045 * np.sin(x * 9)], 1), .028, np.full(60, .008), '#cbb27e', N))
        z1 = st[-1]['z1']; L += roof(half, top_y0 - over, y1 + back_over, z1, rise, seed + 90, cover, eaves, wood, inside=enter and len(st) == 1, horns=horns and not heads, moss=moss, pal=pal, cut=carve, heads=heads, size=size); L.append(rakes(half, np.arange(y0 + .9, y1 - .5, (y1 - y0 - 1.8) / rake), st[0]['z1'], seed + 93, wood)) if rake else None
        if vent and cover != 'tile': L += louver(hearth[1] if hearth else (y0 + y1) / 2, H + .1, seed + 95, wood)
        if chim: L += chimney(*chim, seed + 97)
        if enter and not far:
            x0, x1, a0, a1 = -half + IN, half - IN, y0 + IN, y1 - IN; L.append(floorboards(x0, x1, a0, a1, base, seed + 100) if floor == 'board' else clayfloor(x0, x1, a0, a1, base, seed + 100))
            if len(st) > 1: zc = st[1]['z0']; L += [joists(x0, x1, a0, a1, zc - .14, seed + 101, wood), floorboards(x0, x1, a0, a1, zc, seed + 102, 'y')]
            else: ys = np.arange(y0 + 1.6, y1 - 1.0, 2.3); L.append(bars([(-half, y, z1 - .02) for y in ys], [(half, y, z1 - .02) for y in ys], .17, .19, (0, 0, 1), TIMB[wood], seed + 103, 4, grain=1))
            for y, u, w, zz in walls_in: o = [Op('door', u, w, base, base + 2.0)]; L += [upright(PL_(y), x0, x1, base, tent(half, z1, rise, .3) if zz == 'gable' else flat_top(zz), o, seed + 105, OAKG, th=.05), bars([(u + q * (w / 2 + .05), y + .025, base) for q in (1, -1)], [(u + q * (w / 2 + .05), y + .025, base + 2.06) for q in (1, -1)], .10, .12, (0, 1, 0), TIMB[wood], seed + 106, 3), bar((u - w / 2 - .12, y + .025, base + 2.10), (u + w / 2 + .12, y + .025, base + 2.10), .13, .13, (0, 1, 0), TIMB[wood], seed + 107)]
            if stair: L += flight_(*stair, seed + 110)
        if extra: L += extra(L)
        L = [q for q in L if q is not None]
        if bow:          # the long walls bulge a little and the ridge with them, like a ship turned over
            for q in L: q.p[:, 0] *= 1 + bow * (1 - np.clip(2 * (q.p[:, 1] - (y0 + y1) / 2) / (y1 - y0), -1.15, 1.15) ** 2)
        return warped(L, seed, H, y1 - y0, sag=sag, eave=st[0]['z1'])
    # --- what the game is told
    row['foot'] = dict(x0=rd(-half - .1), x1=rd(half + .1), z0=rd(-y1 - .1), z1=rd(-y0 + .1)); row['over'] = dict(x0=rd(-half - eaves), x1=rd(half + eaves), z0=rd(-y1 - back_over), z1=rd(-top_y0 + over)); row['eave'], row['ridge'], row['floor'] = rd(st[-1]['z1']), rd(H), rd(base); row['enter'] = bool(enter); row['cover'] = cover
    YAW = dict(front=0, back=180, right=90, left=-90); s0 = st[0]; th = .42 if s0['wall'] == 'stone' else IN
    for i, s in enumerate(st):
        F = faces(y0 - s.get('jut', 0))
        for k in SIDES:
            at, u0, u1 = F[k]; ops = sorted(s.get('ops', {}).get(k, []), key=lambda o: o.u); cut = []
            for o in ops:
                p = at(o.u, o.z0, 0.0); t = getattr(o, 'k', 'door'); zt = o.z1 if isinstance(o, Op) else o.top
                if t == 'door': row.put('doors', p[0], p[1], o.z0, YAW[k], w=rd(o.r * 2), h=rd(zt - o.z0), open=bool(enter and i == 0), leaf='city_doorRound_1' if not isinstance(o, Op) else 'city_door_' + (o.o.get('paint') or 'bare'), hinge=-1); cut.append((o.u - o.r, o.u + o.r)) if i == 0 else None
                if t == 'win': row.put('windows', p[0], p[1], (o.z0 + zt) / 2, YAW[k], w=rd(o.r * 2), h=rd(zt - o.z0), open=bool(enter and i == 0))
                if t == 'shop': row.put('windows', p[0], p[1], (o.z0 + zt) / 2, YAW[k], w=rd(o.r * 2), h=rd(zt - o.z0), open=bool(enter and i == 0), shop=True)
            if i: continue
            e = [u0] + [v for c in cut for v in c] + [u1]
            for a, b in zip(e[0::2], e[1::2]): m = at(np.array([a, b]), np.array([0., 0.]), np.array([-th / 2] * 2)); row.wall(*m[0][:2], *m[1][:2], th / 2, deep, H if len(st) == 1 else st[-1]['z1'])
    if enter:
        zc = st[1]['z0'] - .3 if len(st) > 1 else st[0]['z1']; ys = [y0 + th] + [w[0] for w in walls_in] + [y1 - th]
        for a, b in zip(ys[:-1], ys[1:]): row['rooms'].append(dict(x0=rd(-half + th), x1=rd(half - th), z0=rd(-b), z1=rd(-a), y=rd(base), ceil=rd(zc), top=rd(H if len(st) == 1 else zc)))
        for y, u, w, zz in walls_in: row.wall(-half + th, y, u - w / 2, y, .05, base, base + 2.4); row.wall(u + w / 2, y, half - th, y, .05, base, base + 2.4)
        row.box(-half, half, y0, y1, base)
    for d in row['doors']:          # the stone before a door
        if d['open']: a = math.radians(d['yaw']); cx, cy = d['x'] + math.sin(a) * .33, -(d['z'] + math.cos(a) * .33); u, v = (.62, .3) if abs(math.cos(a)) > .5 else (.3, .62); row.box(cx - u, cx + u, cy - v, cy + v, .13)
    if hearth: row['hearth'] = dict(x=rd(hearth[0]), y=rd(base), z=rd(-hearth[1]), yaw=0.0, size=hearth[2] if len(hearth) > 2 else .6); row['smoke'] = dict(x=rd(chim[0]) if chim else 0.0, y=rd(chim[5] + .2 if chim else H + .5), z=rd(-(chim[1] if chim else hearth[1])))
    for x, y, z in lamps: row.put('lamps', x, y, base + z)
    for x, y, a in beds: row.put('beds', x, y, base, a)
    for x, y, a in seats: row.put('seats', x, y, base, a)
    for n, x, y, z, a in things: row.put('things', x, y, base + z, a, n=n)
    if fill: fill(row)
    if turn: row.turn()
    keep(row); both(name, lambda: turned(build()) if turn else build(), .12, None)
def quadz(x0, x1, y0, y1, z, c): s = Skin([V(x0, y0, z), V(x1, y0, z), V(x1, y1, z), V(x0, y1, z)], [(0, 2, 1), (0, 3, 2)]); s.n = np.tile(-Z_, (4, 1)); s.c = np.tile(hx(c), (4, 1)); return s
def flight_(x0, x1, y, z0, z1, wide, seed):
    n = max(3, int(round((z1 - z0) / .24))); d = np.sign(x1 - x0); e = np.arange(1, n) / n; X, Z = lerp(x0, x1, e), lerp(z0, z1, e); k = math.hypot(x1 - x0, z1 - z0); U = V(-(z1 - z0) * d / k, 0, abs(x1 - x0) / k); return [bars([(x0, y + s * wide / 2, z0) for s in (1, -1)], [(x1, y + s * wide / 2, z1) for s in (1, -1)], .06, .22, U, OAKG, seed, 4), bars(np.stack([X, X * 0 + y - wide / 2 + .02, Z], 1), np.stack([X, X * 0 + y + wide / 2 - .02, Z], 1), .24, .045, (0, 0, 1), OAKG, seed + 2, 2, grain=2)]
W_ = lambda u, z, w=.62, h=.80, **o: Op('win', u, w, z, z + h, **o)
D_ = lambda u, w=1.10, h=2.05, z=.22, **o: Op('door', u, w, z, z + h, **o)
GOLD = ('#b99a5e', '#8e3b2a'); PALE = ('#c4ab74', '#c4ab74')
# --- 1: the narrow house, one storey, its gable to the lane: clay between posts as at Hedeby; standing planks; logs under turf
def narrow(n, seed, half, D, cover, paint, wood='brown', enter=True, du=-.9, st=None, floor='board', **k):
    a, b = -D / 2, D / 2; e = 2.85; ops = dict(front=[D_(du, carved=True, paint=paint), W_(-du * 1.1, 1.15, .60, .66, paint=paint, shut=1), W_(0, e + .80, .46, .62, paint=paint, open=False, shut=0)], right=[W_(1.2, 1.35, .46, .5, paint=paint, shut=1)], back=[D_(.6, .95, 1.95)] if n % 2 else [])
    house('city_narrow_%d' % n, 'narrow', half, a, b, [dict(z0=.18, z1=e, ops=ops, **st)], cover, half * 1.30, seed, enter, hearth=(0, .2, .6), walls_in=[(b - 2.6, .5, .95, 2.6)], wood=wood, floor=floor,
        lamps=[(-half + .3, -1.5, 1.7), (half - .3, 1.0, 1.7)], beds=[(-half + .85, b - 1.2, 180), (half - .85, b - 1.2, 180)], seats=[(half - .55, -1.2, -90), (-half + .55, .6, 90)],
        things=[('table', half - 1.05, -1.6, 0, 90), ('stool', half - 1.9, -1.2, 0, 0), ('bench', -half + .45, .6, 0, 90), ('chest', half - .55, b - 3.2, 0, -90), ('shelf', -half + .30, -2.4, 0, 90), ('barrel', half - .5, a + .7, 0, 0), ('basket', -half + .6, b - 3.1, 0, 20), ('iTools', half - .22, .3, 1.2, -90), ('hHerb_1', -.9, -1.0, 2.4, 0)], **k)
narrow(1, 601, 2.7, 9.0, 'thatch', 'red', st=dict(wall='daub', wash='cream', step=.95), rake=5, floor='clay', eaves=.55); narrow(2, 613, 2.6, 8.6, 'shake', 'ochre', 'dark', du=.85, st=dict(wall='plank', plank='dark', batten=True), carve=GOLD, heads='dragon'); narrow(3, 627, 2.7, 8.8, 'turf', 'green', 'grey', du=-.95, st=dict(wall='log', plank='honey'), heads='curl', size=.7)
narrow(4, 631, 2.5, 9.4, 'shake', 'blue', 'brown', du=.8, st=dict(wall='daub', wash='ochre', step=1.2), carve=PALE, heads='horse', size=.75)
# --- 2: two storeys: a loft house with its gallery over the street; planks painted with ochre and iron red; stone below and tarred planks above
def tall(n, seed, half, D, low, up, cover, paint, wood='dark', enter=False, du=.95, jut=.6, frieze='red', **k):
    a, b = -D / 2, D / 2; e1, e2 = 2.95, 5.65; arc = up.get('wall_front') == 'arcade'; f = [D_(du, 1.15, 2.1, carved=True, paint=paint), W_(-du * 1.1, 1.15, .74, .72, paint=paint)]; u = [] if arc else [W_(x, e1 + 1.15, .60, .85, paint=paint) for x in ((-half * .5, half * .5) if half < 3 else (-half * .6, 0, half * .6))]; q = [W_(0, e2 + .95, .55, .75, paint=paint, shut=0)]
    house('city_tall_%d' % n, 'tall', half, a, b, [dict(z0=.18, z1=e1, ops=dict(front=f, right=[W_(-1.4, 1.4, .46, .5, shut=1, paint=paint)], left=[W_(1.6, 1.4, .46, .5, shut=1, paint=paint)], back=[D_(-.6, .95, 1.95)]), **low), dict(z0=e1 + .1, z1=e2, jut=jut, frieze=frieze, ops=dict(front=u + q, right=[W_(-1.2, e1 + 1.15, .5, .66, paint=paint, shut=1), W_(2.0, e1 + 1.15, .5, .66, paint=paint, shut=1)], left=[W_(.4, e1 + 1.15, .5, .66, paint=paint, shut=1)], back=[W_(0, e1 + 1.15, .5, .7, paint=paint, shut=1)]), **up)], cover, half * 1.36, seed, enter, hearth=(-half + 1.0, .6, .6) if enter else None, chim=(-half + .55, .6, .8, .8, 2.7, e2 + half * 1.36 + .7) if enter else None, vent=not enter, walls_in=[(b - 2.8, -.6, .95, 2.75)] if enter else (), wood=wood, stair=(half - 2.9, half - .5, b - 3.4, .22, 2.7, .8) if enter else None,
        lamps=[(-half + .3, -2.4, 1.7), (half - .3, -.4, 1.7)] if enter else (), beds=[(half - .9, b - 1.3, 180)] if enter else (), seats=[(half - .6, -1.8, -90), (half - .6, -1.0, -90)] if enter else (), things=[('table', half - 1.5, -1.4, 0, 90), ('bench', half - .55, -1.4, 0, -90), ('chair', half - 2.4, -1.5, 0, 90), ('chest', -half + .5, -2.3, 0, 90), ('shelf', -half + .30, -3.5, 0, 90), ('loom', -half + .6, b - 1.4, 0, 90), ('barrel2', half - .5, a + .7, 0, 0), ('wallHanging_1', half - .19, -1.4, 1.2, -90), ('rug', 0, -1.2, .01, 0)] if enter else (), **k)
tall(1, 641, 2.8, 10.0, dict(wall='log', plank='honey'), dict(wall='plank', plank='honey', wall_front='arcade', bays=4), 'shake', 'red', enter=True, jut=1.0, carve=GOLD, heads='dragon', size=1.0); tall(2, 653, 2.6, 9.2, dict(wall='daub', wash='straw'), dict(wall='plank', plank='red', batten=True), 'shake', 'blue', 'dark', du=-.85, frieze='ochre', heads='curl')
tall(3, 667, 3.0, 10.4, dict(wall='stone'), dict(wall='plank', plank='dark', batten=True), 'shake', 'green', 'dark', du=1.0, frieze='ochre', carve=PALE, heads='horse')
# --- 3: the broad house, its long side to the street: bowed walls under thatch with raking posts; lying boards under shingle
def broad(n, seed, half, D, cover, paint, st, wood='brown', enter=True, **k):
    a, b = -D / 2, D / 2; e = 2.75; ops = dict(right=[W_(a + 1.7, 1.15, .6, .66, paint=paint, shut=1), D_(-.5, 1.2, 2.1, carved=True, paint=paint, hood=cover != 'thatch'), W_(1.5, 1.15, .6, .66, paint=paint, shut=1), W_(b - 1.5, 1.15, .6, .66, paint=paint, shut=1)], front=[W_(0, 1.2, .55, .6, paint=paint, shut=1), W_(0, e + .9, .46, .6, paint=paint, open=False, shut=0)], back=[W_(0, e + .9, .46, .6, paint=paint, open=False, shut=0)], left=[D_(1.6, 1.0, 1.95)])
    house('city_broad_%d' % n, 'broad', half, a, b, [dict(z0=.18, z1=e, ops=ops, **st)], cover, half * 1.2, seed, enter, hearth=(-.2, .1, .75), walls_in=[(a + 3.0, -.7, .95, 2.6), (b - 3.0, -.7, .95, 2.6)], wood=wood, turn=True, over=.45, back_over=.45, eaves=.55 if cover == 'thatch' else .45, floor='clay' if cover == 'thatch' else 'board',
        lamps=[(-half + .3, -1.2, 1.7), (half - .3, .9, 1.7)], beds=[(-half + .9, a + .9, 0), (half - 1.0, a + .9, 0)], seats=[(-half + .55, -.6, 90), (-half + .55, .6, 90)],
        things=[('bench', -half + .45, 0, 0, 90), ('table', -half + 1.25, 0, 0, 90), ('stool', -half + 2.0, 1.1, 0, 0), ('chest', half - .55, b - 3.6, 0, -90), ('loom', half - .7, b - 1.4, 0, -90), ('grainBin', -half + .7, b - .8, 0, 90), ('shelf', -half + .30, b - 2.2, 0, 90), ('barrel', half - .55, a + 3.6, 0, 0), ('sackPile', -half + .7, a + 3.6, 0, 0), ('cradle', half - 1.0, a + 2.3, 0, 90)], **k)
broad(1, 683, 3.1, 11.0, 'thatch', 'blue', dict(wall='daub', wash='cream', step=1.1), bow=.05, sag=-.22, rake=6); broad(2, 691, 3.3, 11.6, 'shake', 'red', dict(wall='board', plank='red'), 'dark', heads='horse', size=.8, sag=-.08)
# --- 4: the merchant's: stone below with a shop, timber above, red tiles, a beam to hoist goods by
def hoist(y, z, seed, wood='dark'):
    return lambda L: [bar((0, y + .8, z), (0, y - .95, z), .16, .20, (0, 0, 1), TIMB[wood], seed, 3), bar((0, y - .1, z - .75), (0, y - .7, z - .08), .11, .12, (0, 1, 0), TIMB[wood], seed + 1, 2)] + ([cord([V(0, y - .82, z - .08), V(.01, y - .82, z - 1.2), V(0, y - .82, z - 2.2)], .018), tube([V(0, y - .82, z - 2.2), V(.0, y - .82, z - 2.32), V(.05, y - .82, z - 2.40), V(.09, y - .82, z - 2.33)], [.014, .016, .014, .008], 6, 4, hx(IR)), lathe([(.02, 0), (.10, .0), (.10, .05), (.02, .05)], 10, c=hx('#6a5a48'))] if not far_() else [])
def merchant(n, seed, half, D, up, paint, enter=True, su=-1.2, jut=.6, frieze='red', wood='dark', **k):
    a, b = -D / 2, D / 2; e1, e2 = 3.25, 6.05; ds = -su * 1.55; arc = up.get('wall_front') == 'arcade'; f = [Hole(ds, 1.25, .22, 1.75), Op('shop', su, 2.5, 1.0, 2.35, paint=paint)]; X = np.linspace(-half * .62, half * .62, 3); u = [] if arc else [W_(x, e1 + 1.15, .64, .9, paint=paint) for x in X]; q = [D_(0, 1.1, 1.6, z=e2 + .30, paint=paint)]
    house('city_merchant_%d' % n, 'merchant', half, a, b, [dict(z0=.18, z1=e1, wall='stone', ops=dict(front=f, right=[W_(1.0, 1.6, .5, .7, shut=0)], left=[W_(-1.0, 1.6, .5, .7, shut=0)], back=[D_(1.2, 1.1, 2.05, paint=paint)])), dict(z0=e1 + .1, z1=e2, jut=jut, frieze=frieze, ops=dict(front=u + q, right=[W_(y, e1 + 1.15, .5, .7, paint=paint, shut=1) for y in (-3.2, 0, 3.2)], left=[W_(y, e1 + 1.15, .5, .7, paint=paint, shut=1) for y in (-3.2, 0, 3.2)], back=[W_(x, e1 + 1.15, .5, .7, paint=paint, shut=1) for x in (-1.6, 1.6)]), **up)], 'tile', half * 1.28, seed, enter, hearth=(half - 1.0, 2.2, .6) if enter else None, chim=(half - .55, 2.2, .85, .85, 2.9, e2 + half * 1.28 + .8), vent=False, walls_in=[(0.3, -.8 if su < 0 else .8, 1.05, 3.05)] if enter else (), wood=wood, over=.5, stair=(-half + .6, -half + 3.1, b - .95, .22, 3.0, .85) if enter else None, extra=hoist(a - jut, e2 + 2.45, seed + 200, wood),
        lamps=[(-half + .55, -2.4, 1.8), (half - .55, .9, 1.8), (-half + .55, 3.0, 1.8)] if enter else (), beds=(), seats=[(half - .8, -1.6, -90), (-1.0, 3.2, 180)] if enter else (), things=[('shelf', -half + .55, -1.8, 0, 90), ('shelf', -half + .55, -3.0, 0, 90), ('chest', half - .9, -.4, 0, -90), ('table', su, a + 1.35, 0, 0), ('crate', half - .9, -2.4, 0, 10), ('sackPile', half - 1.0, -3.6, 0, 0), ('table', -.8, 2.6, 0, 0), ('bench', -.8, 3.4, 0, 180), ('chair', -.8, 1.8, 0, 0), ('barrel', -half + .9, 1.0, 0, 0), ('barrel2', -half + 1.6, .8, 0, 0), ('wallHanging_2', -half + .45, 2.8, 1.3, 90), ('ivory', half - .9, -.4, .5, 0)] if enter else (), **k)
merchant(1, 709, 3.7, 12.6, dict(wall='plank', plank='brown', batten=True, wall_front='arcade', bays=5), 'red', jut=1.0, carve=GOLD, heads='dragon', size=1.1); merchant(2, 727, 3.4, 11.8, dict(wall='daub', wash='ochre', step=1.3), 'blue', enter=False, su=1.05, frieze='blue', wood='brown', carve=PALE, heads='curl')
# --- 5: the poor man's: woven walls, a deep thatch
def poor(n, seed, half, D, wash, cover, enter=True, du=.3, **k):
    a, b = -D / 2, D / 2; e = 2.35; house('city_poor_%d' % n, 'poor', half, a, b, [dict(z0=.10, z1=e, wall='daub', wash=wash, bald=2, rails=(), braces=False, step=1.1, ops=dict(front=[D_(du, .95, 1.9, z=.14), W_(-1.35 if du > 0 else 1.3, 1.1, .42, .5, shut=1)], left=[W_(0, 1.1, .42, .5, shut=1)]))], cover, half * 1.25, seed, enter, hearth=(0, .4, .5), wood='brown', floor='clay', base=.14, eaves=.62, over=.38, horns=False, moss=.7, sag=.16, lamps=[(-half + .3, 0, 1.5)], beds=[(-half + .8, b - 1.2, 180)], seats=[(half - .5, .4, -90)],
        things=[('strawBed', -half + .8, b - 1.2, 0, 0), ('stool', half - 1.0, 1.1, 0, 0), ('bucket', half - .45, a + .6, 0, 0), ('basket', -half + .5, -.6, 0, 0), ('iFood_1', 0, 0, 2.0, 0)], **k)
poor(1, 743, 2.3, 5.8, 'mud', 'thatch'); poor(2, 751, 2.15, 6.4, 'clay', 'turf', du=-.35)
# --- doors by themselves, 1.10 by 2.05 (the library stretches them to the opening), and the merchant's round one, 1.25 by 2.37
for i, c in enumerate(('red', 'blue', 'green', 'ochre', 'bare')): both('city_door_' + c, lambda: freeleaf(1.10, 2.05, 801 + i, PAINT[c]), .06, None)
both('city_doorRound_1', lambda: freeleaf(1.25, 2.365, 811, None, True), .06, None)
O.save()

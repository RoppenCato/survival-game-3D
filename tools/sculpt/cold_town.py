"""blender -b --factory-startup -P tools/sculpt/cold_town.py -- <work>/coldtown [names]      (KEEP=1: the others in the set are kept)
Skuggaby's houses, each with its inside, and the roofs over its lanes (Clarence, 2026-12-29). Trolls of 2.3 m go in and out here beside people: doors 2.75 m high and 1.5 wide.
What the game needs to know of each (doors, hearth, panes, beds, walls ...) is written to <work>/coldtown_data.json, in the game's axes: x right, y up, z toward the one who stands before its door."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cold_kit import *
import village_kit as vk
DATA = {}
DW, DH = 1.5, 2.75          # a door


def g3(p): return [round(float(p[0]), 3), round(float(p[2]), 3), round(float(-p[1]), 3)]
def note(name, **q): return q if far() else DATA.setdefault(name, q)          # the far shape says nothing of its own
if vk.NAMES: vk.NAMES |= {n + '_in' for n in vk.NAMES}
def yaw_of(N): return round(math.atan2(N[0], -N[1]), 4)      # the way a thing looks, as the game counts it: (sin, cos) of x and z


class House:
    """a house with its ridge along y, its gable and as a rule its door toward -y; w and l are measured from the middle of one wall to the middle of the other"""
    open_back = False          # its back gives on something else: a chamber in the rock, the cave

    def __init__(h, name, w, l, eave, ridge, r=.15, bow=0.0, foot=.34, out=.60, over=.60, flare=1.18, sag=.0, seed=1, base=-.5, soft=.22):
        h.name, h.w, h.l, h.eave, h.top, h.r, h.bow, h.foot, h.seed, h.base = name, w, l, eave, ridge, r, bow, foot, seed, base; h.y0, h.y1 = -l / 2, l / 2; hw = lambda y: w / 2 + bow * (1 - (2 * np.asarray(y, float) / l) ** 2); h.hw = hw; h.roof = Roof(hw, eave + .34, ridge, h.y0, h.y1, out, over, flare, soft, sag); h.holes = {0: [], 1: [], 2: [], 3: []}
        x = w / 2; h.sides = [[(-x, h.y0), (x, h.y0)], bowed((x, h.y0), (x, h.y1), bow), [(x, h.y1), (-x, h.y1)], bowed((-x, h.y1), (-x, h.y0), bow)]          # front, right, back, left: the room on the left hand
        h.d = note(name, shapes=[name, name + '_in'], size=[round(w + 2 * r + 2 * bow, 2), round(l + 2 * r, 2)], floor=.10, doors=[], fires=[], smokes=[], shafts=[], panes=[], lamps=[], beds=[], seats=[], walls=[], solids=[], slabs=[], things=[])
        n = 5 if bow > .3 else 1; e = np.linspace(-l / 2, l / 2, n + 1); lap = .52          # a bowed house is several rooms that run into each other: one straight box left what hangs on its walls out in the snow
        h.d['rooms'] = [dict(x0=round(-x_, 2), x1=round(x_, 2), z0=round(p - lap * (i > 0), 2), z1=round(q + lap * (i < n - 1), 2), y=.10, eave=round(float(h.roof.z(x_, 0)), 2), ridge=round(ridge - .05, 2), along=0) for i, (p, q) in enumerate(zip(e[:-1], e[1:])) for x_ in [w / 2 if n == 1 else float(hw((p + q) / 2))]]
        h.d['roof'] = dict(half=round(h.roof.half, 2), z0=round(h.y0 - h.roof.o0, 2), z1=round(h.y1 + h.roof.o1, 2), eave=round(float(h.roof.z(h.roof.half, 0)), 2), ridge=round(ridge, 2), snow=.42)

    def place(h, side, s):
        """a point s metres along a side, and the way that side looks out"""
        at, way, L = line(h.sides[side]); s = np.clip(s, 0, L); p, d = at(s), way(min(max(float(s), .06), L - .06)); return V(p[0], p[1], 0), V(d[0], d[1], 0), V(d[1], -d[0], 0), L

    def door(h, b, side, s, w=DW, hh=DH, z=.10, leaf='cold_leaf', style=0, seed=0, step=True, open_=1, posts=True):
        """a door in a side, its middle s along it: carved jambs, a lintel, a threshold, a flat stone before it"""
        p, D, N, _ = h.place(side, s); h.holes[side].append((s - w / 2 - .06, s + w / 2 + .06, -1, z + hh + .10)); r = h.r; t = .20
        for sg in (-1, 1):
            q = p + D * sg * (w / 2 + t / 2); b += beam(q + V(0, 0, -.2), q + V(0, 0, z + hh + .04), t, r * 2 + .16, PALE, N, 60 + seed + sg)
            if not far() and posts: b += plait(q + N * (r + .085) + V(0, 0, z + .25), q + N * (r + .085) + V(0, 0, z + hh - .15), t * .74, N, WORN, None, 2 + style % 2, 6, .32, .026, seed)
        q = p + V(0, 0, z + hh + .17); b += beam(q - D * (w / 2 + t + .22), q + D * (w / 2 + t + .22), .30, r * 2 + .24, PALE, N, 62 + seed, ch=.03)
        if style % 3 == 0: b += roots(q + N * (r + .125) + V(0, 0, .10), N, w * .66, .20, seed, .085, .040, n=3)
        if style % 3 == 1: b += plait(q + N * (r + .125) - D * w * .62, q + N * (r + .125) + D * w * .62, .22, N, WORN, None, 3, 6, .30, .026, seed)
        if style % 3 == 2: b += moon(q + N * (r + .12), .11, N, .30) + [s_ for k in (-1, 1) for s_ in moon(q + N * (r + .12) + D * k * .42, .08, N, .5, h=.02)]
        b += beam(p - D * (w / 2 + .1) + V(0, 0, z - .06), p + D * (w / 2 + .1) + V(0, 0, z - .06), .12, r * 2 + .2, OLDGREY, V(0, 0, 1), 70 + seed)
        if step: b += turn(ashlar((0, 0, 0), (w * .56, .40, .12), 80 + seed, ROCKS, pick(4, 1)), math.atan2(D[1], D[0]), tuple(p + N * (r + .42) + V(0, 0, .0)))
        b.white(paintsnow(turn(join([snowsheet(lambda u, v: np.stack([u, v, u * 0], -1), (-w / 2 - .30, w / 2 + .30), (-.20, .13), .20, seed, (.03, .06), .04, .12, .04, step=.2, corner=.10)]), math.atan2(D[1], D[0]), tuple(q + N * (r + .10) + V(0, 0, .15))), seed)) if not far() else 0
        if not far(): h.d['doors'].append(dict(at=g3(p + V(0, 0, z)), yaw=yaw_of(N), w=w, h=hh, leaf=leaf, hinge=g3(p - D * (w / 2 - .01) + V(0, 0, z))))

    def window(h, b, side, s, z, w=.8, hh=.62, nx=3, ny=2, seed=0, shutters=True, warm=True, sill=True, paint=None):
        p, D, N, _ = h.place(side, s); r = h.r; c = p + V(0, 0, z + hh / 2); h.holes[side].append((s - w / 2 - .07, s + w / 2 + .07, z - .07, z + hh + .07)); a, l = panes(c + N * (r * .55), w, hh, N, nx, ny, seed); b += a; b.shine(l); th = math.atan2(D[1], D[0])
        for sg in (-1, 1): b += beam(c + D * sg * (w / 2 + .035) - V(0, 0, hh / 2 + .05), c + D * sg * (w / 2 + .035) + V(0, 0, hh / 2 + .05), .07, r * 2 + .04, PALE, N)          # through the wall
        for sg in (-1, 1): b += beam(c + V(0, 0, sg * (hh / 2 + .035)) - D * (w / 2 + .07), c + V(0, 0, sg * (hh / 2 + .035)) + D * (w / 2 + .07), .07, r * 2 + .04, PALE, N)
        if not far() and z + hh < h.eave - .2: h.chink(b, side, s, z, w, hh, seed)
        if sill:
            q = c + N * (r + .12) - V(0, 0, hh / 2 + .10); b += beam(q - D * (w / 2 + .16), q + D * (w / 2 + .16), .06, .24, PALE, V(0, 0, 1) if False else N, 90 + seed)
            b.white(turn(snowsheet(lambda u, v: np.stack([u, v, u * 0], -1), (-w / 2 - .14, w / 2 + .14), (-.07, .07), .11, seed, (.02, .03), .02, .07, .05, step=.2, corner=.05), th, tuple(q + V(0, 0, .03))))
        if shutters:
            for sg in (-1, 1):
                q = c + D * sg * (w / 2 + .10 + w * .26) + N * (r + .09); b += beam(q - V(0, 0, hh / 2 + .06), q + V(0, 0, hh / 2 + .06), w * .50, .035, paint or (SMOKED if seed % 2 else PALE), N, 95 + seed + sg)
                if not far():
                    for dz in (-.30, .30): b += beam(q + N * .025 + V(0, 0, dz * hh) - D * w * .23, q + N * .025 + V(0, 0, dz * hh) + D * w * .23, .06, .025, PALE, N, 3)
                    b += moon(q + N * .02, w * .11, N, .32, h=.014, side=sg)
        if not far() and warm: h.d['panes'].append(dict(at=g3(c + N * r), yaw=yaw_of(N), w=w, h=hh))

    def chink(h, b, side, s, z, w, hh, seed=0):
        """split logs over and under a window, where the rows of the wall (logwall) leave daylight between its frame and the next whole log: up to a hand and a half of it"""
        p, D, N, _ = h.place(side, s); r = h.r; row = h.foot - .03 + r * (1.86 if side in (0, 2) else 1.) + np.arange(60) * 2 * r * .93; lo, hi = z - .07, z + hh + .07
        for a, c in ((hi, row[row - r * .35 >= hi][0] - r), (row[row + r * .35 <= lo][-1] + r, lo)):
            if c - a < .012: continue
            a, c = (a - .02, c + r * .42) if a == hi else (a - r * .42, c + .02)
            q = p + V(0, 0, (a + c) / 2); t = beam(q - D * (w / 2 + .09), q + D * (w / 2 + .09), c - a, r * 1.5, SMOKED, N, 97 + seed); t.w[(t.p - q) @ N < 0] = DRY; b += t          # its inner half indoors

    def walls(h, b, gable='boards', moss=True, ends=(True, True), wall_c=TARRED, front=True, back=True):
        """the four walls, the footing under them, the gables up to the roof"""
        h.open_back = not back
        w, r, z0 = h.w, h.r, h.foot; under = lambda x, y: float(h.roof.z(x, y, .02)) - .32
        for i, S in enumerate(h.sides):
            at, way, L = line(S); cut = [q for q in h.holes[i] if q[2] < 0]; gaps = sorted((q[0], q[1]) for q in cut); s = 0.0
            for a, c in gaps + [(L, L)]:
                if a - s > .2: T = np.linspace(s, a, 8); b += footing([tuple(at(t)) for t in T], h.base, z0 + .05 if back or i != 2 else .06, r * 1.18, h.seed + i)          # where the back is open one walks out over it
                s = c
            wall_top = h.eave - .02 if i in (1, 3) else h.eave + .10
            if i == 0 and not front or i == 2 and not back: continue
            top = None
            if i in (0, 2) and gable == 'logs': top = (lambda sgn, y: lambda s_: under((s_ - w / 2) * sgn, y))(1 if i == 0 else -1, h.y0 if i == 0 else h.y1); wall_top = 99
            b += logwall(S, z0 - .03, wall_top, r, 1, h.holes[i], h.seed + i, i in (0, 2), out_=wall_c, top=top, moss=moss)
        if gable == 'boards':
            for i, y, sg in ((0, h.y0, -1), (2, h.y1, 1)):
                if i == 0 and not front or i == 2 and not back: continue
                h.gable(b, y, sg, h.eave + .10, [q for q in h.holes[i] if q[2] > h.eave - .2], h.seed + i)
        h.collide()

    def gable(h, b, y, sg, z0, holes, seed, c=TARRED, t=.05, jut=.10, wd=.27):
        """a gable of standing boards, tarred without and smoked within, each over the edges of its neighbours"""
        under = lambda x: float(h.roof.z(x, y, .02)) - .30; w = h.w; R = np.random.RandomState(seed + 5); n = int(w / wd / pick(1, 2.2)); e = np.linspace(-w / 2 - .02, w / 2 + .02, n + 1) + np.r_[0, R.uniform(-.03, .03, n - 1), 0]
        b += beam((-w / 2 - .22, y + sg * jut * .8, z0), (w / 2 + .22, y + sg * jut * .8, z0), .22, .30, PALE, V(0, 0, 1), seed)
        row = h.foot - .03 + h.r * 1.86 + np.arange(60) * 2 * h.r * .93; top = row[row + h.r * .4 < h.eave + .10][-1] + h.r          # a split log where the last whole one (logwall) leaves daylight under the beam
        if z0 - .11 - top > .012: low = beam((-w / 2, y, (top + z0 - .11) / 2 - h.r * .1), (w / 2, y, (top + z0 - .11) / 2 - h.r * .1), z0 - .11 - top + h.r * .45, h.r * 1.5, SMOKED, V(0, sg, 0), seed + 9); low.w[(low.p[:, 1] - y) * sg < 0] = DRY; b += low
        for i in range(n):
            x0, x1 = e[i], e[i + 1]; t0, t1 = under(x0) + .20, under(x1) + .20; top = max(t0, t1); sp = [(z0, top)]
            for a, d, l, u in holes:
                xa, xb = ((a - w / 2), (d - w / 2)) if sg < 0 else ((w / 2 - d), (w / 2 - a))
                if x1 > xa + .02 and x0 < xb - .02: sp = [q for z_, zz in sp for q in ((z_, min(zz, l)), (max(z_, u), zz)) if q[1] - q[0] > .05]
            for a, d in sp:
                if d - a < .06: continue
                yy = y + sg * (jut * .6 + (.030 if i % 2 else 0)); cc = vary(c[R.randint(4)], R, .10); ci = vary(SMOKED[R.randint(4)], R, .10); g = R.uniform(.86, 1.08); zs = np.linspace(a, d, pick(4, 2)); P = lambda o, ins: np.array([[(x0 - .015 + ins, yy + o * .8, min(z_, t0)), (x0 + .012 + ins, yy + o, min(z_, t0)), (x1 - .012 - ins, yy + o, min(z_, t1)), (x1 + .015 - ins, yy + o * .8, min(z_, t1))] for z_ in zs]); k = np.array([.62, 1, 1, .62]) * (g * (.86 + .28 * noise(zs * 1.3 + i * 3.3, seed)))[:, None]
                for o, cq in ((sg * t / 2, cc), (-sg * t / 2, ci)): w_ = DRY if o * sg < 0 else 0; s = net(P(o, 0), cq * k[..., None], w=w_); b += s if s.n[0][1] * o > 0 else net(P(o, 0), cq * k[..., None], flip=True, w=w_)

    def lantern(h, b, side, s, z=2.35, seed=0, e=1.1):
        p, D, N, _ = h.place(side, s); c = bracket(b, p + N * (h.r + .02) + V(0, 0, z + .36), N, seed)
        if not far(): h.d['lamps'].append(dict(at=g3(c), warm=True, under=False, e=e, reach=8))

    def wood(h, b, side, s0, s1, top, seed=0):
        p, D, N, _ = h.place(side, s0); q = h.place(side, s1)[0]; o = N * (h.r + .02); stack(b, p + o, q + o, top, seed=seed)
        if not far():
            for u in np.arange(s0 + .25, s1, .45): c = h.place(side, u)[0] + N * (h.r + .24); h.d['solids'].append([round(float(c[0]), 2), round(float(-c[1]), 2), .28, round(top, 2)])

    def drifts(h, b, side, s0, s1, w=.7, hh=.55, seed=0):
        """snow blown up against a wall"""
        P = []
        for u in np.linspace(s0, s1, 7): p, D, N, _ = h.place(side, u); P.append(tuple((p + N * (h.r + w * .93))[:2]))      # its inner foot lies against the wall, not in the room behind it
        b.white(drift(P, w, hh, seed, -.55, .4))

    def collide(h, th=.17):
        """what stops a man: each side cut where the doors are"""
        if far(): return
        W = []
        for i, S in enumerate(h.sides):
            if i == 2 and h.open_back: continue
            at, way, L = line(S); gaps = sorted((q[0] + .04, q[1] - .04) for q in h.holes[i] if q[2] < 0); s = 0.0
            for a, c in gaps + [(L, L)]:
                n = 1 if h.bow == 0 or i in (0, 2) else 5; T = np.linspace(s, a, n + 1); Q = at(T)
                W += [[round(float(Q[k][0]), 2), round(float(-Q[k][1]), 2), round(float(Q[k + 1][0]), 2), round(float(-Q[k + 1][1]), 2), th, round(h.eave, 2), -1.0] for k in range(n) if a - s > .1]; s = c
        h.d['walls'] = W


def house(name, out_, in_=None, **q):
    """a house and what is within it, two shapes: the inside is only drawn near by"""
    if not want(name): return
    keep = []
    def make(b):
        h = out_(b); keep.append(h)
        for s in b.wood:                 # no snow on what stands within its walls: the inner side of the footing, of posts and door frames
            s.w[(np.abs(s.p[:, 0]) < h.w / 2 - .01) & (s.p[:, 1] > h.y0 + .01) & (s.p[:, 1] < h.y1 - .01) & (s.p[:, 2] < 3.4)] = DRY
    piece(name, make, **q)
    if not keep: return
    if in_: piece(name + '_in', lambda b: in_(b, keep[0]), far_=False, indoors=True)
    else: DATA[name]['shapes'] = [name]


exec(open(os.path.join(HERE, 'cold_inside.py'), encoding='utf8').read())
exec(open(os.path.join(HERE, 'cold_lanes.py'), encoding='utf8').read())
exec(open(os.path.join(HERE, 'cold_houses.py'), encoding='utf8').read())
exec(open(os.path.join(HERE, 'cold_things.py'), encoding='utf8').read())
O.save()
for d_ in DATA.values(): d_.pop('solids_box', None)
f_ = STEM + '_data.json'; old_ = json.load(open(f_)) if os.path.exists(f_) else {}; old_.update(DATA); json.dump(old_, open(f_, 'w'), indent=0)

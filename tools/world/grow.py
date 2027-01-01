"""A village out of a number, on whatever ground there is (Howard, for Angus, GD, 2026-12-31; Robin: "So that they can be generated well with new worlds also").
    import grow; p = grow.village(isle, x, z, seed, size)          size: farm, hamlet, village, large; the same number gives the same village. new.py calls it for the villages of a new world.
What it is like: farms, not scattered houses. Within a farm the houses stand 1 to 3 m apart round a yard, the dwelling to the north, store and byre as its wings; from farm to farm there is open ground.
A lane comes in from the land, bends through the middle and goes down to the shore, where the boathouses stand in a row. What lies between and round the houses is yards.py's. How: docs/state/villages.md, "A village out of a number"."""
import functools
import numpy as np
from water import *
from yards import far_from
import buildings, yards as farmyards

# how many farms, how far out they may stand, how many boathouses and fields, whether there is a smith
SIZES = {'farm': dict(farms=(1, 1), out=24, boats=(0, 1), fields=(1, 2), smith=0., role='farm', stall=False),
         'hamlet': dict(farms=(3, 3), out=40, boats=(1, 2), fields=(2, 3), smith=.35, role='hamlet', stall=False),
         'village': dict(farms=(5, 6), out=56, boats=(2, 3), fields=(3, 4), smith=1., role='village', stall=True),
         'large': dict(farms=(8, 9), out=84, boats=(3, 4), fields=(4, 6), smith=1., role='village', stall=True)}
APART = 15.                                     # from one farm's houses to the next one's, wall to wall, at the least; 25 to 40 m where there is room
# LORE? names of places till the lore has its own: a first and a last part
FIRST = ('Aske', 'Birke', 'Ulv', 'Orme', 'Hassel', 'Lind', 'Ravne', 'Sten', 'Torre', 'Egge', 'Alme', 'Gass', 'Hest', 'Kalve', 'Brunn', 'Sand', 'Skog', 'Humle', 'Grane', 'Svale')
LAST = {True: ('vik', 'nes', 'sund', 'hamn', 'strand'), False: ('by', 'torp', 'stad', 'lunda', 'rud', 'gard', 'boda')}


def name_of(w, r, sea):
    """A name no place here has."""
    for _ in range(60):
        n = str(r.choice(FIRST)) + str(r.choice(LAST[bool(sea)]))
        if all(p.name != n for p in w.places): return n
    return n


def kinds(w):
    """Which houses there are: the villages' own kit (assets/models/home_buildings.json) where it has any of a sort, else home water's. role: [(kind, craft, rank), ...]."""
    if '_grown' in w.__dict__: return w._grown
    out = {'long': [], 'house': [], 'store': [], 'byre': [], 'smithy': [], 'boathouse': [], 'hall': []}
    for n, q in buildings.kits().items():
        if not n.startswith('homes_'): continue
        k = 'hall' if q.get('what') == 'jarl' else {'longhouse': 'long'}.get(q.get('id'), q.get('id'))
        if k in out: out[k].append((n, q.get('what', ''), q.get('rank', 1)))
    for k, old in (('long', 'longhouse'), ('house', 'house'), ('store', 'store'), ('byre', 'byre'), ('smithy', 'smithy'), ('boathouse', 'boathouse')):
        if len(out[k]) < 2 and any(q['id'] == old for q in w.stock.houses): out[k] += [(old, '', 1)] * (2 if k in ('long', 'house') and out[k] else 1)
    w._grown = out
    return out


def pick(w, r, role, craft='', rank=None):
    """A house of that sort, of its craft if there is one, and not the same as the last."""
    L = kinds(w)[role]
    last = w.__dict__.setdefault('_last', {})
    s = [(q[1] == craft) * 1.5 - (0 if rank is None else abs(q[2] - rank) * .7) - 1.2 * (last.get(role) == q[0]) + r.uniform(0, 1) for q in L]
    k = L[int(np.argmax(s))][0]
    last[role] = k
    return k


# ---------------------------------------------------------------- the ground

class Ground:
    """What the village has to know of its island: how far to the shore and which way, how steep it is, and its lane."""
    def __init__(s, isle, x, z, out):
        s.i, s.x, s.z = isle, x, z
        n = max(1, int(2 / isle.step))
        X, Z, C = isle.x[::n, ::n], isle.z[::n, ::n], isle.C[::n, ::n]
        far = np.hypot(X - x, Z - z)
        near = np.where((C < 1.5) & (C > -3) & (isle.H[::n, ::n] < 1.4), far, 1e9)
        j = np.unravel_index(np.argmin(near), near.shape)
        s.sea = float(near[j])
        s.to = np.array((X[j] - x, Z[j] - z)) / max(1., s.sea)          # which way the water is
        if s.sea > 130 + out: s.sea = None

    def slope(s, P):
        """How steep it is along a line, at its steepest and on the whole."""
        P = along(np.array(P, float), 2.)[:, :2]
        y = s.i._at(s.i.H, P[:, 0], P[:, 1])
        g = np.abs(np.diff(y)) / 2.
        return float(g.max()), float(g.mean()), float(y.min())


def lane(g, r, out):
    """The lane: from the land, bent through the middle, down to the shore if that is near. (its points from outside to the middle, those from there to the shore or on)."""
    to = np.arctan2(g.to[0], g.to[1]) if g.sea else r.uniform(-np.pi, np.pi)
    best, P = 1e9, None
    for k in range(26):                                                # the way in: not from the sea, and where it is gentle
        a = to + np.pi + r.uniform(-1.5, 1.5)
        L, b = out + r.uniform(16, 30), r.uniform(-.55, .55)
        Q = [(g.x + np.sin(a + b * t ** 1.4) * L * t, g.z + np.cos(a + b * t ** 1.4) * L * t) for t in (1., .72, .45, .2, 0.)]
        try: s = g.slope(Q)
        except IndexError: continue
        k = s[0] * 1.5 + s[1] * 6 + 9 * (s[2] < 1.6) + .25 * abs(((a - to + np.pi) % (2 * np.pi)) - np.pi - np.pi) / np.pi
        if k < best: best, P = k, Q
    inn = P
    if g.sea and g.sea < out + 60:
        L, b = g.sea, r.uniform(-.35, .35)
        side = np.array((g.to[1], -g.to[0]))
        down = [tuple(np.array((g.x, g.z)) + g.to * L * t + side * L * b * np.sin(np.pi * t) * .5) for t in (0., .3, .6, .85, 1.)]
    else:                                                              # nothing to go to: it goes on a little, to the fields
        a = np.arctan2(g.x - P[-2][0], g.z - P[-2][1]) + r.uniform(-.6, .6)
        L = out + 6
        down = [(g.x + np.sin(a) * L * t, g.z + np.cos(a) * L * t) for t in (0., .3, .65, 1.)]
        if g.slope(down)[2] < 1.5 or g.slope(down)[0] > .5: down = None
    return inn, down


# ---------------------------------------------------------------- a farm

def looks(p, x, z, lane_, r):
    """The way a dwelling there looks: south, unless the middle or the lane lies elsewhere; then as far round as it must, and it never turns its back to it."""
    d = np.array((p.focus[0] - x, p.focus[1] - z))
    Q = np.array(lane_)
    q = Q[np.argmin(np.hypot(*(Q - (x, z)).T))] - (x, z)
    d = d if np.hypot(*d) < np.hypot(*q) + 14 else q
    a = np.degrees(np.arctan2(d[0], d[1]))
    return float(np.clip(a, -78, 78) * (.75 if abs(a) < 110 else 1.) + r.normal(0, 4))


def farm(w, r, craft, rank, big, great=False):
    """The houses of a farm in its own axes, the dwelling's middle at nought, its door the way of +v: [(kind, u, v, how it is turned to the dwelling, what, which), ...]. They stand 1 to 3 m from one another round a yard:
    wings before the dwelling's corners, a store beside it in a row, or the byre across from it. great: the first farm of a large village, whose dwelling is the hall."""
    home = pick(w, r, 'hall' if great and kinds(w)['hall'] else 'long' if big or r.random() < .35 else 'house', craft, rank)
    B = w.building(home, None, craft)
    W, D = B['w'], B['d']
    out = [(home, 0., 0., 0., craft, B['n'])]
    wings = {'smith': ['smithy', 'store'], 'farmer': ['byre', 'store'], 'fisher': ['store'], 'weaver': ['store', 'byre'], 'merchant': ['store', 'store'], '': ['store']}[craft]
    if rank == 0: wings = wings[:1]
    lie = 'wings' if big else str(r.choice(('wings', 'wings', 'row', 'row', 'across')))
    side = -1 if r.random() < .5 else 1
    for n, k in enumerate(wings):
        kind = pick(w, r, k, craft if k == 'smithy' else '')
        b = w.building(kind)
        gap = float(r.uniform(1.2, 2.6))
        if lie == 'across' and n == 0 and len(wings) > 1:              # its long side to the dwelling, the yard between them
            u, v, t = side * W * .12 + r.uniform(-1, 1), D / 2 + r.uniform(8.4, 9.6) + b['d'] / 2, 180 + r.uniform(-5, 5)
        elif lie == 'row' and n == 0: u, v, t = side * (W / 2 + gap + b['w'] / 2), (D - b['d']) / 2 + r.uniform(-.6, .6), r.uniform(-5, 5)      # beside it, their fronts in one line
        else:                                                          # a wing: its gable to the lane, its door to the yard, a step before the dwelling's corner
            u = side * (W / 2 + b['d'] / 2 - r.uniform(-.6, 1.6))
            v = D / 2 + gap + b['w'] / 2
            t = -side * 90 + r.uniform(-7, 7)
        out.append((kind, float(u), float(v), float(t), 'smith' if k == 'smithy' else craft, b['n']))
        side = -side
    if big and r.random() < .6 and len(kinds(w)['house']) > 1:         # the old folk's house beside the great one
        kind = pick(w, r, 'house', craft)
        b = w.building(kind)
        back = r.uniform(3.4, 4.6) if len(wings) > 1 else r.uniform(.5, 1.5)      # with a wing before it, it stands so far back that one gets out of its door
        out.append((kind, side * (W / 2 + 1.8 + b['w'] / 2), float(-back), float(r.uniform(-6, 6)), craft, b['n']))
    return out


def stands(p, F, x, z, a, steep, least):
    """The houses of a farm where it stands, or None if there is no room for them: (kind, x, z, turn, what, which)."""
    out = []
    for kind, u, v, t, what, n in F:
        q = spun(u, v, np.radians(a))
        if not p.free(kind, x + q[0], z + q[1], a + t, gap=.4, like=n, steep=steep, dry=1.6):
            if not out: return None
            continue
        new = (kind, x + q[0], z + q[1], a + t, what, n)
        if out and any(before(p.isle.w, g, h) for o in out for g, h in ((o, new), (new, o))): continue
        out.append(new)
    return out if len(out) >= min(least, len(F)) else None             # a farm with one house less is still a farm


def before(w, g, h, wide=1.6, deep=3.):
    """Whether the house h stands before a door of the house g, so near that one hardly gets out."""
    b, c = w.building(g[0], g[5]), w.building(h[0], h[5])
    A, B = np.radians(g[3]), np.radians(h[3])
    for d in b.get('doors') or [b['door']]:
        t = A + (d.get('a') or 0.)
        for u in (-wide / 2, 0, wide / 2):
            for v in (.3, deep / 2, deep):
                q = np.add(g[1:3], spun(d['x'], d['z'], A)) + spun(u, v, t)
                k = spun(q[0] - h[1], q[1] - h[2], -B)
                if abs(k[0]) < c['w'] / 2 + .2 and abs(k[1]) < c['d'] / 2 + .2: return True
    return False


def round_(w, H):
    """Points along the walls of some houses, three metres apart at the most."""
    out = []
    for kind, x, z, a, _, n in H:
        b = w.building(kind, n)
        W, D, a = b['w'] / 2, b['d'] / 2, np.radians(a)
        for u, v in [(k * W, e * D) for k in (-1, -.33, .33, 1) for e in (-1, 1)] + [(k * W, 0) for k in (-1, 1)]: out.append(np.add((x, z), spun(u, v, a)))
    return np.array(out)


def farms(p, g, r, S, lane_):
    """Sets the farms: the first three about the middle with their fronts to it, the first where it is highest; the rest along the lane. From one farm's walls to the next one's 22 to 30 m of open ground; where the island is small they stand closer, and steeper."""
    w, l = p.w, p.isle
    many = int(r.integers(S['farms'][0], S['farms'][1] + 1))
    crafts = ['farmer', 'fisher' if g.sea else 'farmer', 'smith' if r.random() < S['smith'] else 'weaver', 'weaver', 'merchant' if many > 6 else 'farmer', 'farmer', 'fisher' if g.sea else '', '', 'farmer']
    crafts = S.get('crafts') or crafts                                  # (a village whose people are known: home_rest.py)
    Q, done, out = np.array(lane_), [], []
    for n in range(many):
        craft = crafts[n]
        rank = 2 if n == 0 else int(r.choice((0, 1, 1, 2))) if n < 4 else int(r.choice((0, 0, 1, 1)))
        F = farm(w, r, craft, rank, n == 0, n == 0 and many > 6 and S.get('hall', True))
        W, D = (w.building(F[0][0], F[0][5])[k] for k in 'wd')
        yard = [(u * W, D / 2 + v) for u in (-.35, 0, .35) for v in (3, 6)]
        best, at = -1e9, None
        for apart, steep, wider, least in ((APART + 3, 2., 0, 9), (APART, 2.4, 6, 9), (APART - 4, 3., 14, 2), (APART - 7, 3.4, 26, 1)):
            for _ in range(320 if n else 420):
                if n < 3 or r.random() < .3:                           # about the middle
                    far, b = r.uniform(15, 25) if many == 1 else r.uniform(17, 32 + wider) if n < 3 else r.uniform(26, S['out'] + wider), r.uniform(-np.pi, np.pi)
                    x, z = p.focus[0] + np.sin(b) * far, p.focus[1] + np.cos(b) * far
                else:                                                  # along the lane
                    k = int(r.integers(1, len(Q) - 1))
                    e = Q[k + 1] - Q[k - 1]
                    x, z = Q[k] + np.array((-e[1], e[0])) / max(.1, np.hypot(*e)) * r.choice((-1, 1)) * r.uniform(11, 24 + wider)
                    far = float(np.hypot(x - p.focus[0], z - p.focus[1]))
                if far > S['out'] + wider: continue
                a = looks(p, x, z, lane_, r)
                H = stands(p, F, x, z, a, steep, least)
                if not H: continue
                P = round_(w, H)
                near = min([float(np.hypot(*(P[:, None] - q[None]).reshape(-1, 2).T).min()) for q in done] or [99.])
                if near < apart: continue
                y, t = l.y(x, z), np.radians(a)
                Y = np.add((x, z), np.array([spun(*q, t) for q in yard]))
                j, i = ((Y[:, 1] - l.z0) / l.step).astype(int), ((Y[:, 0] - l.x0) / l.step).astype(int)
                fall = np.abs(l._at(l.H, Y[:, 0], Y[:, 1]) - y).mean() / 8
                k = len(H) * 1.2 - fall * 9 - .8 * (abs(a) > 60) - .5 * l.busy[j, i].sum()      # the lane does not run through its yard
                if done: k -= .03 * abs(min(near, 60.) - 26)
                m = float(np.hypot(*(P - p.focus).T).min())
                if n < 3:
                    k -= .10 * abs(m - 13.5)
                    d = np.subtract(p.focus, (x, z)) / max(1., far)
                    k += .8 * float(d @ (np.sin(t), np.cos(t)))
                else: k -= .05 * abs(float(np.hypot(*(P[:, None] - Q[None]).reshape(-1, 2).T).min()) - 8) + .012 * far
                if n == 0: k += .12 * (y - l.y(*p.focus)) - .5 * (z - p.focus[1]) / max(1., far)
                if craft == 'fisher' and g.sea: k += .03 * float(np.array((x - g.x, z - g.z)) @ g.to)
                if k > best: best, at = k, (x, z, a, H, P)
            if at: break
        if not at: continue
        x, z, a, H, P = at
        i0 = len(p.lots)
        for q in H: p.house(q[0], *q[1:4], like=q[5], what=q[4])
        done.append(P)
        out.append(dict(lots=p.lots[i0:], first=i0, craft=craft, x=x, z=z, a=a, w=W, d=D, walls=P))
    return out


# ---------------------------------------------------------------- the shore and the fields

def shore_front(p, g, r, S, down):
    """Where the lane ends: a jetty with boats, beside it the boathouses in a row, their gables to the water, racks and nets behind."""
    l, w = p.isle, p.w
    to = np.array((down[-1][0] - down[-2][0], down[-1][1] - down[-2][1]))
    to /= max(.1, np.hypot(*to))
    side = np.array((to[1], -to[0]))
    def edge(q):                                                       # where the beach meets the water, from q on
        q = np.array(q, float) - to * 14
        for _ in range(90):
            if l.y(*q) < .72: return q
            q = q + to * .5
        return None
    e = edge(down[-1])
    if e is None: return
    turn = float(np.degrees(np.arctan2(*to)))
    long = 16. if S['role'] == 'village' else 13.
    p.jetty(float(e[0]), float(e[1]), turn, long, boats=[('small', 1, 7), ('small', -1, 9)][:1 + (S['role'] != 'farm')])
    p.sound('harbour', float(e[0] + to[0] * 3), float(e[1] + to[1] * 3), 30)
    n, s0 = int(r.integers(S['boats'][0], S['boats'][1] + 1)), 1 if r.random() < .5 else -1
    kind = kinds(w)['boathouse']
    if not kind: return
    set_, u = 0, 8.
    while set_ < n and u < 60:
        k = pick(w, r, 'boathouse')
        B = w.building(k)
        c = e + side * s0 * (u + B['w'] / 2)
        q = edge(c)
        if q is not None:
            m = q - to * (B['d'] / 2 + r.uniform(2., 3.4))
            a = turn + float(r.normal(0, 3))
            if p.free(k, *m, a, gap=.3, like=B['n'], steep=2.6, dry=.5):
                p.house(k, float(m[0]), float(m[1]), a, like=B['n'], what='fisher')
                set_, u = set_ + 1, u + B['w'] + r.uniform(1., 2.2)
                continue
        u += 1.5
    for t, back in (('fishRack', 9), ('netRack', 6.5), ('fishRack', 12)):
        q = edge(e - side * s0 * r.uniform(6, 13))
        if q is None: continue
        q = q - to * (back + r.uniform(-1, 1))
        j, i = int((q[1] - l.z0) / l.step), int((q[0] - l.x0) / l.step)
        if 0 <= j < l.busy.shape[0] and 0 <= i < l.busy.shape[1] and not l.busy[max(0, j - 2):j + 3, max(0, i - 2):i + 3].any() and l.y(*q) > .9: p.put(t, float(q[0]), float(q[1]), turn + 90 + float(r.uniform(-12, 12)))


def land(p, g, r, S, F):
    """The fields, each by the farm it belongs to, their rows along the slope or as the farm's house stands: strips of barley and ploughed earth within a fence, meadows of hay beyond. Gives them: what they are, whose, whether they are fenced."""
    l, out = p.isle, []
    if not F: return out
    gz, gx = np.gradient(blur(l.H, 5 / l.step), l.step)
    no = l.busy.copy()                                                 # the yards stay yards
    for f in F: no |= deep_in(l.x, l.z, Box(*np.add((f['x'], f['z']), spun(0, 6., np.radians(f['a']))), f['w'] + 9, f['d'] + 13, f['a']), 4.) > 0
    walls = np.vstack([f['walls'] for f in F])
    order = sorted(range(len(F)), key=lambda k: ({'farmer': 0, '': 1, 'weaver': 1}.get(F[k]['craft'], 2), r.random()))
    for n in range(int(r.integers(S['fields'][0], S['fields'][1] + 1))):
        k = order[n % len(order)]
        f, hay = F[k], n % 3 == 2 or n >= len(order)
        for wd, dp in ([(two_(r, 17, 23), two_(r, 11, 15)), (15., 11.)] if hay else [(two_(r, 13, 18), two_(r, 9.5, 13)), (12., 9.), (9.5, 7.5)]):
            best, at = -1e9, None
            for _ in range(320):
                b, far = r.uniform(-np.pi, np.pi), r.uniform(14, 44 if hay else 36)
                x, z = f['x'] + np.sin(b) * far, f['z'] + np.cos(b) * far
                j, i = int((z - l.z0) / l.step), int((x - l.x0) / l.step)
                if not (12 < j < l.H.shape[0] - 12 and 12 < i < l.H.shape[1] - 12): continue
                steep = float(np.hypot(gx[j, i], gz[j, i]))
                a = float(np.degrees(np.arctan2(gx[j, i], gz[j, i]))) if steep > .07 else f['a'] + float(r.choice((0, 90))) + float(r.uniform(-7, 7))
                a = (a + 90) % 180 - 90
                c = l._win(x, z, 20)
                if min(l.x[c].shape) < 8: continue
                m = deep_in(l.x[c], l.z[c], Box(x, z, wd + 4.4, dp + 4.4, a), 4.) > 0
                if not m.any() or no[c][m].any() or l.C[c][m].min() < 8 or l.H[c][m].min() < 1.7: continue
                near = float(np.hypot(*(f['walls'] - (x, z)).T).min())
                s = -steep * 14 - np.ptp(l.H[c][m]) * .5 - .07 * near - .03 * float(np.hypot(x - p.focus[0], z - p.focus[1]) < 24) * 20
                if s > best: best, at = s, (x, z, a)
            if at and best > -7: break
        if not at or best < -7: continue
        x, z, a = at
        l.field(x, z, wd, dp, 'hay' if hay else 'plough', a)
        no |= deep_in(l.x, l.z, Box(x, z, wd + 8, dp + 8, a), 4.) > 0
        out.append(dict(x=x, z=z, w=wd, d=dp, a=float(np.radians(a)), hay=hay, of=f['first'], fenced=not hay))
    if out: p.sound('field', out[0]['x'], out[0]['z'], 34)
    return out


def two_(r, a, b): return round(float(r.uniform(a, b)), 1)


# ---------------------------------------------------------------- what lies round the houses

class Grown(farmyards.Yards):
    """The rules of yards.py for a village that has no ground of its own yet: what stands round a yard is its houses, and a fence closes the gaps between them, the garden, the pen and the fields; none runs over open grass."""
    def __init__(s, *a, fields=(), **o):
        s.fields, s.pens, s.pen_of = fields, [], {}
        super().__init__(*a, **o)

    def all(s, roads=True, stall=False):
        super().all(roads, stall)
        return s

    # ---- how people walk

    def ways(s, roads=True):
        was = s.shut.copy()
        for f in s.fields: s.stands(f['x'], f['z'], f['w'] + 4.2, f['d'] + 4.2, f['a'])
        super().ways(roads)
        at, spread, back, shut, dear, _, _ = s.walker()                # and from each farm to its field
        dear[s.way[1::2, 1::2]] *= .4
        for f in s.fields:
            d = s.lots[f['of']].doors[0]
            c = {}                                                     # its gates to choose from: a step outside the fence, and the field's edge within
            for k in (-.25, .1, .3):
                for e in (-1, 1):
                    for u, v in ((k * f['w'], e * (f['d'] / 2 + 3.)), (e * (f['w'] / 2 + 3.), k * f['d'])):
                        g = np.add((f['x'], f['z']), spun(u, v, f['a']))
                        if not shut[at(*g)]: c[at(*g)] = g, np.add((f['x'], f['z']), spun(u * .85, v * .85, f['a']))
            best, came = spread([at(d[0] + np.sin(d[2]) * 1.5, d[1] + np.cos(d[2]) * 1.5)], list(c), 420.)
            c = {k: v for k, v in c.items() if k in came}
            if not c: s.said.append('no way to a field'); continue
            k = min(c, key=lambda k: best[k])
            m, e = c[k]
            P = np.vstack([[e], [m], back(k, came)])                   # from the field's edge out through its gate
            s.paths.append((P, 'yard'))
            f['gate'] = m
        s.shut = was
        for f in s.fields: s.stands(f['x'], f['z'], f['w'] + .8, f['d'] + .8, f['a'])
        for P, kind in s.paths[-len(s.fields):] if s.fields else (): s.way |= s.close(P) < .75

    def home_to(s, D, out, start, spread, back, dear):
        """The dwellings' ways first, those nearest the middle before the others; all else goes to a way that is there, so that no two run side by side."""
        far = lambda d: np.hypot(d[0] - s.focus[0], d[1] - s.focus[1])
        homes = sorted([d for i, d in D if s.lots[i].role in ('home', 'hall') and d is s.lots[i].doors[0]], key=far)
        rest = [d for _, d in D if all(d is not e for e in homes)]
        k = (len(homes) + 1) // 2
        all_, S = {}, set(start)
        for L in (homes[:k], homes[k:], rest):
            if not L: continue
            _, came = spread(start, [out(d) for d in L])
            for d in L:
                c = out(d)
                while c in came and c not in all_ and c not in S:
                    all_[c] = came[c]
                    dear[c] = min(dear[c], .45)
                    c = came[c]
        return all_

    # ---- the yard

    def wants(s, q, box, front, broad):
        ahead = box[front] > (q.d if front % 2 == 0 else q.w) / 2 + 3     # houses stand before it: the yard lies between them
        return [float(s.r.uniform(2.4, 3.8) if k == front and ahead else s.r.uniform(6., 7.4) if k == front else s.r.uniform(1., 1.5)) for k in range(4)]

    def rails(s, h):
        """The pen, and the yard's front: from the wing's corner, or the dwelling's, forward, round the corner and a length or two towards the gate."""
        q, r = s.lots[h], s.r
        s.rail[h] = []
        L = s.of[h]
        if q.role in ('home', 'hall') and (any(s.lots[i].role == 'byre' for i in L) or q.what == 'farmer' or r.random() < .25): s.pen(h)
        P = np.array(s.rim[h][0])
        if q.role in ('church', 'none', 'boats') or q.rich < .3: return
        turned = lambda x, z: np.array(spun(x - q.x, z - q.z, -s.side[h]))      # in the yard's own directions: +v is the front
        C_ = np.array([turned(*s.lots[i].at(a * s.lots[i].w / 2, b * s.lots[i].d / 2)) for i in L if i == h or float(q.off(s.lots[i].x, s.lots[i].z)) < 14 for a in (-1, 1) for b in (-1, 1)])
        V = np.array([turned(*c) for c in P])
        v1, lo, hi = V[:, 1].max() - .2, C_[:, 0].min(), C_[:, 0].max()
        mid, wide = (lo + hi) / 2, hi - lo
        kind = ('stone' if q.rich > .5 and r.random() < .5 else 'wattle') if s.south else ('rail' if r.random() < .55 else 'wattle')
        out = lambda u, v: np.array((q.x, q.z)) + np.array(spun(u, v, s.side[h]))
        both = r.random() < .75
        one = r.choice((-1, 1))
        for e in (-1, 1):
            if not both and e != one: continue
            K = C_[(C_[:, 0] - mid) * e > wide * .2]                       # the houses on that side
            u, v0 = (hi if e > 0 else lo) + e * float(r.uniform(.15, .5)), float(K[:, 1].max()) - .3
            u0 = float(K[np.argmax(K[:, 1]), 0])
            if v1 - v0 < 1.4: continue
            back_ = min(2. * int(r.integers(1, 3)), wide * .28)
            A = [out(u0 if abs(u0 - u) < 2.5 else u, v0 + .45), out(u, v1 + float(r.uniform(-.5, .3))), out(u - e * back_, v1 + float(r.uniform(-.4, .4)))]
            if len(s.fence(kind, A, own=h, least=2, dry=True)) >= 2: s.rail[h] = s.rail[h] + s.fence(kind, A, own=h, least=2)

    def pen(s, h):
        """A pen for the farm's beasts, against the byre if there is one: rails on three sides, a trough by the gate, hay in the corner."""
        q, r = s.lots[h], s.r
        homes = [i for i in s.of[h] if s.lots[i].role == 'byre'] or [i for i in s.of[h] if i != h] + [h]
        for W, D in ((10.5, 8.5), (9., 7.5), (8., 6.6), (7., 6.)):
            best, at = -1e9, None
            for i in homes:
                o = s.lots[i]
                for side, m, a, long in o.sides():
                    if any(abs((a - e[2] + np.pi) % (2 * np.pi) - np.pi) < .8 for e in o.doors): continue
                    e = np.array(spun(1, 0, a)), np.array(spun(0, 1, a))
                    lim = max(0., abs(W - long) / 2 + 1.)
                    t = np.arange(-lim, lim + .01, .5)
                    P = m + t[:, None] * e[0] + (.3 + D / 2) * e[1]
                    ok = s.fits(P[:, 0], P[:, 1], np.full(len(t), a), W, D, .6, 0., .34)
                    if not ok.any(): continue
                    like = r.uniform(0, .5, len(t)) - .03 * np.hypot(P[:, 0] - q.x, P[:, 1] - q.z) + .02 * np.minimum(40, np.hypot(*(P - s.focus).T)) - .15 * np.abs(np.abs(t) - abs(W - long) / 2)      # its corner at the house's
                    like[~ok] = -1e9
                    n = int(np.argmax(like))
                    if like[n] > best: best, at = like[n], (P[n], a, i)
            if at: break
        else: return
        m, a, i = at
        w = lambda u, v: np.array(m) + np.array(spun(u, v, a))
        j = lambda k: float(r.uniform(-k, k))
        far = np.array(s.lots[i].doors[0][:2] if s.lots[i].doors else (q.x, q.z))
        G = [w(-W / 2, -D * .2), w(W / 2, -D * .2), w(-W * .25, D / 2), w(W * .25, D / 2)]
        g = min(G, key=lambda p: np.hypot(*(p - far)))                 # its gate, on the byre door's side
        L = [w(-W / 2 + j(.1), -D / 2 - .1), w(-W / 2 + j(.3), D / 2 + j(.5)), w(W / 2 + j(.3), D / 2 + j(.5)), w(W / 2 + j(.1), -D / 2 - .1)]
        if r.random() < .5:                                            # a corner cut off
            k = 1 + int(r.integers(2))
            A, B = L[k - 1] - L[k], L[k + 1] - L[k]
            L = L[:k] + [L[k] + A / np.hypot(*A) * two_(r, 1.6, 2.6), L[k] + B / np.hypot(*B) * two_(r, 1.8, 3.)] + L[k + 1:]
        f = s.fence('rail', L, [(*g, 1.9)], False, least=1)
        s.rail[h] = s.rail[h] + f
        e = (m - g) / max(.1, np.hypot(*(m - g)))
        s.way |= s.close(np.array([g - e * 1.2, g + e * 1.4])) < .7
        # what stands in it
        for n, size, W1, D1, spots in (('trough', 1.15, 1.4, .6, [(W * .3, D / 2 - .8, 180), (-W * .3, D / 2 - .8, 180), (0, D / 2 - .8, 180)]), ('haystack_1', .8, 2.4, 2.4, [(-W / 2 + 1.7, D / 2 - 1.7, 0), (W / 2 - 1.7, D / 2 - 1.7, 0)])):
            if n == 'haystack_1' and (r.random() < .35 or D < 7): continue
            for u, v, t in sorted(spots, key=lambda q: -np.hypot(*(w(q[0], q[1]) - g))):
                p = w(u, v)
                if s.fits([p[0]], [p[1]], [a], W1, D1, .1)[0] and within(np.array([p[0]]), np.array([p[1]]), np.array(L))[0]:
                    s.thing(n, *p, a + np.radians(t), size)
                    break
        s.isle.paint('earth', Box(*m, W - 1.2, D - 1.2, float(np.degrees(a))), 2.6, .42)
        s.isle.paint('earth', (float(g[0]), float(g[1]), 1.6), 1.8, .8)
        kind = 'sheep' if r.random() < .5 else 'goat' if r.random() < .6 else 'cow'
        s.pens.append([kind, round(float(m[0]), 1), round(float(m[1]), 1), {'cow': 2, 'goat': 3, 'sheep': 4}[kind] - (W < 9), round(min(W, D) / 2 - 1.2, 1)])
        s.stands(*m, W, D, a, .1)
        s.laid.append(('pen', *m, a, W, D))

    # ---- the fields

    def yard(s, h):
        super().yard(h)
        for f in s.fields:
            if f['of'] == h: s.field(f)

    def field(s, f):
        r = s.r
        w = lambda u, v: np.add((f['x'], f['z']), spun(u, v, f['a']))
        if f['fenced']:                                                # four sides, none quite square to the next, never a ring
            j = lambda: float(r.uniform(1.35, 2.1))
            L = [w(-f['w'] / 2 - j(), -f['d'] / 2 - j()), w(f['w'] / 2 + j(), -f['d'] / 2 - j()), w(f['w'] / 2 + j(), f['d'] / 2 + j()), w(-f['w'] / 2 - j(), f['d'] / 2 + j())]
            kind = str(r.choice(('rail', 'rail', 'wattle', 'stone') if s.south else ('rail', 'rail', 'wattle')))
            s.laned += s.fence(kind, L, closed=True, least=2)
            p = w(float(r.uniform(-.3, .3)) * f['w'], float(r.uniform(-.2, .2)) * f['d'])
            if r.random() < .5 and s.isle.there('scarecrow'): s.thing('scarecrow', *p, f['a'] + float(r.uniform(-.4, .4)))
            return
        n = 1 + (f['w'] > 16)                                          # the hay on its racks in a row, a stack or two
        for k in range(n):
            u = (k - (n - 1) / 2) * 7.6 + float(r.uniform(-.6, .6))
            s.thing('hayRack', *w(u, -f['d'] * .22), f['a'] + float(r.uniform(-.06, .06)))
        for k in range(int(r.integers(1, 4))):
            p = w((k - 1) * f['w'] * .28 + float(r.uniform(-1, 1)), f['d'] * float(r.uniform(.12, .32)))
            s.thing('haystack_1', *p, float(r.uniform(0, 6)), float(r.uniform(.8, 1.05)))
            s.isle.paint('earth', (float(p[0]), float(p[1]), 1.7), 1.6, .5)

    def grass(s):
        super().grass()
        M = np.zeros(s.X.shape)
        for f in s.fields:
            if f['hay']: M = np.maximum(M, ss(-1.5, 1.5, deep_in(s.X, s.Z, Box(f['x'], f['z'], f['w'], f['d'], float(np.degrees(f['a']))), 4.)))
        s.isle.mow(s.X, s.Z, M * .62, M * 0)

    def open_(s, lo, hi):
        """The widest open grass so far from the middle: where the flock grazes."""
        d = np.minimum(far_from(s.shut | s.way | ~s.may, 60) * .25, 9.)[::4, ::4]
        m = np.hypot(s.X - s.focus[0], s.Z - s.focus[1])[::4, ::4]
        d = np.where((m > lo) & (m < hi), d, 0) - .03 * m + s.r.uniform(0, .5, d.shape)
        j = np.unravel_index(np.argmax(d), d.shape)
        return float(s.X[::4, ::4][j]), float(s.Z[::4, ::4][j]), float(d[j])


# ---------------------------------------------------------------- who lives there

def people(p, r, F):
    """One or two for each dwelling, of its craft."""
    pool = NAMES['pool'].get(p.w.about.get('region', 'south')) or NAMES['pool']['south']
    had = {str(q[0]) for o in p.w.places for q in o.who}
    def someone(woman):          # a name nobody in the water has; else one of the other pool; else one that nobody in this place has
        k = 'women' if woman else 'men'
        here = {str(q[0]) for q in p.who}
        both = pool[k] + [n for o in NAMES['pool'].values() if o is not pool for n in o[k]]
        L = [n for n in pool[k] if n not in had] or [n for n in both if n not in had] or [n for n in both if n not in here] or both
        n = str(r.choice(L))
        had.add(n)
        return n
    for H in F:
        what = H[0][6].get('what') or 'farmer'
        woman = bool(what == 'weaver' or r.random() < .3)
        p.folk(someone(woman), what, woman)
        if len(H) > 1 and r.random() < .75: p.folk(someone(not woman), 'farmer' if r.random() < .6 else 'fisher' if p.jet else 'weaver', not woman)


# ---------------------------------------------------------------- all of it

def village(isle, x, z, seed, size='village', place=None, down=None, first=None):
    """Lets a village grow about (x, z). isle: an island whose land is shaped and has no wild yet. place: one that is there already (its name, who lives there), or None. Gives the place.
    size: a row of SIZES by its name, or a row of one's own. down: where its lane goes from the middle, if not to the nearest shore: then it has no jetty. first(place, its lane): sets down what is to have its ground before the farms."""
    S = SIZES[size] if isinstance(size, str) else size
    r = np.random.default_rng(int(seed) * 10007 + 71)
    w = isle.w
    g = Ground(isle, x, z, S['out'])
    p = place or isle.place(name_of(w, r, g.sea), S['role'], x, z, r=S['out'] + 14)
    p.focus = (x, z)
    n0 = len(isle.todo)
    p.hearth(x, z, seats=4 if size == 'farm' else 6)
    given = down is not None
    if given: g.to = np.subtract(down[-1], (x, z)) / max(1., float(np.hypot(*np.subtract(down[-1], (x, z)))))
    inn, to = lane(g, r, S['out'])
    down = down or to
    wide = 2.0 if size == 'farm' else 2.6
    if down is None: isle.road(inn, wide, 'earth', steep=.2, keep=False)
    else: isle.road(inn + down[1:], wide, 'earth', steep=.22, keep=False)
    L = along(np.array(inn + (down[1:] if down else []), float), 3.)[:, :2]
    isle.busy |= np.hypot(isle.x - x, isle.z - z) < (6.5 if size == 'farm' else 9.5)      # the middle stays open
    p.lane = L
    if first: first(p, L)
    if down and not given and g.sea and g.sea < S['out'] + 60: shore_front(p, g, r, S, down)
    F = farms(p, g, r, S, L)
    fields = land(p, g, r, S, F)
    if size != 'farm' and not S.get('table'): p.put('butcherTable', x + float(r.uniform(4.2, 5)), z + float(r.uniform(2.6, 3.6)), 210 + float(r.uniform(-20, 20)))
    people(p, r, [f['lots'] for f in F])
    p.sound('orchard' if not g.sea else 'field', x, z, 36)
    if p.lots:
        Y = farmyards.dress(p, seed=int(seed) * 31 + 5, south=not w.id.startswith('home') and bool(w.about.get('warm', .5) > .35), stall=S['stall'], maker=functools.partial(Grown, fields=fields))
        p.stock = Y.pens + [['hen', round(x + 5, 1), round(z + 4, 1), int(r.integers(2, 6)), 5.]]
        q = Y.open_(18, S['out'] + 12)
        if q[2] > 4: p.stock.append([str(r.choice(('sheep', 'sheep', 'cow'))), round(q[0], 1), round(q[1], 1), int(r.integers(2, 5)), 8.])
    p.farms = len(F)
    print(f'{p.name}: {size if isinstance(size, str) else S["role"]}, {len(F)} farms, {len(p.lots)} houses' + ('' if not g.sea else f', the water {g.sea:.0f} m off'))
    return p


def reached(p, C=.25, broad=.36):
    """Whether every door of a place can be walked to from its middle, when the water stands (after w.save): how many doors, and those that cannot, as (house, x, z). Fences count as shut, though one may leap over them."""
    w, l = p.w, p.isle
    D = [(q[0]['id'], q[1] + spun(d['x'], d['z'], q[4])[0], q[2] + spun(d['x'], d['z'], q[4])[1], q[4] + (d.get('a') or 0.)) for q in p.lots for d in (q[0].get('doors') or [q[0]['door']])[:1]]
    x0, x1, z0, z1 = min([d[1] for d in D] + [p.x]) - 16, max([d[1] for d in D] + [p.x]) + 16, min([d[2] for d in D] + [p.z]) - 16, max([d[2] for d in D] + [p.z]) + 16
    X, Z = np.meshgrid(np.arange(x0, x1, C), np.arange(z0, z1, C))
    H = l._at(l.H, X, Z)
    gz, gx = np.gradient(blur(H, 2), C)
    shut = (H < .35) | (np.hypot(gx, gz) > 1.1)
    def near(ax, az, bx, bz, r):
        j0, j1, i0, i1 = int((min(az, bz) - r - z0) / C), int((max(az, bz) + r - z0) / C) + 2, int((min(ax, bx) - r - x0) / C), int((max(ax, bx) + r - x0) / C) + 2
        if j1 < 0 or i1 < 0 or j0 > X.shape[0] or i0 > X.shape[1]: return
        q = slice(max(0, j0), max(0, j1)), slice(max(0, i0), max(0, i1))
        e = bx - ax, bz - az
        t = np.clip(((X[q] - ax) * e[0] + (Z[q] - az) * e[1]) / max(1e-9, e[0] ** 2 + e[1] ** 2), 0, 1)
        shut[q] |= np.hypot(X[q] - ax - e[0] * t, Z[q] - az - e[1] * t) < r
    for q in w.walls:                                                  # (from, to, thick, top, bottom): not a lintel, nor what lies under the ground
        g = float(l.y((q[0] + q[2]) / 2, (q[1] + q[3]) / 2))
        if q[5] > g + .35 and q[6] < g + 1.6: near(*q[:4], q[4] + min(broad, .30))          # (q[4] is half of how thick it is, as in net.gd, _bar: a stack two metres thick counted as one)
    for q in w.solids:
        g = float(l.y(q[0], q[1]))
        if q[3] > g + .35 and q[4] < g + 1.6: near(q[0], q[1], q[0], q[1], q[2] + broad)
    at = lambda x, z: (int((z - z0) / C), int((x - x0) / C))
    seen = np.zeros(X.shape, bool)
    Y = [at(p.focus[0] + np.sin(a) * 3.4, p.focus[1] + np.cos(a) * 3.4) for a in np.linspace(0, 6.28, 24)]
    Y = [c for c in Y if not shut[c]]
    for c in Y: seen[c] = True
    while Y:
        j, i = Y.pop()
        for c in ((j, i + 1), (j + 1, i), (j, i - 1), (j - 1, i)):
            if 0 <= c[0] < X.shape[0] and 0 <= c[1] < X.shape[1] and not shut[c] and not seen[c]:
                seen[c] = True
                Y.append(c)
    out = []
    for n, x, z, a in D:                                               # a step before the door
        if not any(seen[at(x + np.sin(a) * t, z + np.cos(a) * t)] for t in (.7, .9, 1.1, 1.3, 1.5)): out.append((n, x, z))
    p.seen = X, Z, shut, seen
    return len(D), out

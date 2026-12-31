"""A village out of a number, on whatever ground there is (Howard, for Angus, GD, 2026-12-31; Robin: "So that they can be generated well with new worlds also").
    import grow; p = grow.village(isle, x, z, seed, size)          size: farm, hamlet, village, large; the same number gives the same village. new.py calls it for the villages of a new world.
What it is like: farms, not scattered houses. Within a farm the houses stand 1 to 3 m apart round a yard, the dwelling to the north, store and byre as its wings; from farm to farm there is open ground.
A lane comes in from the land, bends through the middle and goes down to the shore, where the boathouses stand in a row. What lies between and round the houses is yards.py's. How: docs/state/villages.md, "A village out of a number"."""
import numpy as np
from water import *
import buildings, yards as farmyards

# how many farms, how far out they may stand, how many boathouses and fields, whether there is a smith
SIZES = {'farm': dict(farms=(1, 1), out=8, boats=(0, 1), fields=(1, 2), smith=0., role='farm', stall=False),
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
    out = {'long': [], 'house': [], 'store': [], 'byre': [], 'smithy': [], 'boathouse': []}
    for n, q in buildings.kits().items():
        if not n.startswith('homes_'): continue
        k = {'longhouse': 'long'}.get(q.get('id'), q.get('id'))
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


def farm(w, r, craft, rank, big):
    """The houses of a farm in its own axes, the dwelling's middle at nought, its door the way of +v: [(kind, u, v, how it is turned to the dwelling, what), ...]."""
    home = pick(w, r, 'long' if big or r.random() < .35 else 'house', craft, rank)
    B = w.building(home, None, craft)
    W, D = B['w'], B['d']
    out = [(home, 0., 0., 0., craft, B['n'])]
    wings = {'smith': ['smithy', 'store'], 'farmer': ['byre', 'store'], 'fisher': ['store'], 'weaver': ['store', 'byre'], 'merchant': ['store', 'store'], '': ['store']}[craft]
    if rank == 0: wings = wings[:1]
    if big and len(wings) < 3 and r.random() < .6: wings = wings + ['house']
    sides = [-1, 1] if r.random() < .5 else [1, -1]
    for n, k in enumerate(wings):
        kind = pick(w, r, k, craft if k == 'smithy' else '')
        b = w.building(kind)
        side = sides[n % 2]
        gap = r.uniform(1.1, 2.6)
        if n < 2:                                                      # a wing: its gable to the lane, its door to the yard, a step before the dwelling's corner
            u = side * (W / 2 + b['d'] / 2 - r.uniform(-.6, 1.6))
            v = D / 2 + gap + b['w'] / 2
            t = -side * 90 + r.uniform(-7, 7)
        else: u, v, t = side * (W / 2 + gap + b['w'] / 2), r.uniform(-1.5, 1.), r.uniform(-8, 8)      # beside it, in a row
        out.append((kind, u, v, t, 'smith' if k == 'smithy' else craft, b['n']))
    return out


def stands(p, F, x, z, a, steep):
    """The houses of a farm where it stands, or None if one of them has no room: (kind, x, z, turn, what, which)."""
    out = []
    for kind, u, v, t, what, n in F:
        q = spun(u, v, np.radians(a))
        if not p.free(kind, x + q[0], z + q[1], a + t, gap=.4, like=n, steep=steep, dry=1.6):
            if not out: return None
            continue                                                   # a farm with one house less is still a farm
        out.append((kind, x + q[0], z + q[1], a + t, what, n))
    return out


def farms(p, g, r, S, lane_):
    """Sets the farms: the first of them where it is highest by the middle, each next one where it is level, not too near another, its yard to the middle or the lane."""
    w, l = p.w, p.isle
    many = int(r.integers(S['farms'][0], S['farms'][1] + 1))
    crafts = ['farmer', 'fisher' if g.sea else 'farmer', 'smith' if r.random() < S['smith'] else 'weaver', 'weaver', 'merchant' if many > 6 else 'farmer', 'farmer', 'fisher' if g.sea else '', '', 'farmer']
    done, out = [], []
    for n in range(many):
        craft = crafts[n]
        rank = 2 if n == 0 else int(r.choice((0, 1, 1, 2))) if n < 4 else int(r.choice((0, 0, 1, 1)))
        F = farm(w, r, craft, rank, n == 0)
        W = max(abs(q[1]) for q in F) + 6
        best, at = -1e9, None
        for _ in range(420):
            far = r.uniform(15, 25) if many == 1 else r.uniform(19, 30) if n == 0 else r.uniform(20, S['out'])
            b = r.uniform(-np.pi, np.pi)
            x, z = p.focus[0] + np.sin(b) * far, p.focus[1] + np.cos(b) * far
            if any(np.hypot(x - q[0], z - q[1]) < W + q[2] + APART for q in done): continue
            a = looks(p, x, z, lane_, r)
            H = stands(p, F, x, z, a, 2.2)
            if not H: continue
            y = l.y(x, z)
            fall = abs(l.y(*(np.array((x, z)) + spun(0, 12, np.radians(a)))) - y) / 12 + abs(l.y(*(np.array((x, z)) + spun(9, 0, np.radians(a)))) - y) / 9
            Q = np.array(lane_)
            k = len(H) * 1.2 - fall * 9 - .05 * far - .8 * (abs(a) > 60) + (.12 * (y - l.y(*p.focus)) - .5 * np.cos(b) if n == 0 else 0) - .02 * abs(np.min(np.hypot(*(Q - (x, z)).T)) - 17)
            if done: k -= .025 * abs(min(np.hypot(x - q[0], z - q[1]) - W - q[2] for q in done) - 26)      # 25 to 40 m of open ground between them, if there is room
            if craft == 'fisher' and g.sea: k += .03 * float(np.array((x - g.x, z - g.z)) @ g.to)
            if k > best: best, at = k, (x, z, H)
        if not at: continue
        x, z, H = at
        for q in H: p.house(q[0], *q[1:4], like=q[5], what=q[4])
        # its yard is nobody else's, and is smoothed a little
        c = np.array([(q[1], q[2]) for q in H]).mean(0)
        done.append((float(c[0]), float(c[1]), max(np.hypot(q[1] - c[0], q[2] - c[1]) for q in H) + 5))
        out.append([p.lots[-len(H) + i] for i in range(len(H))])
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


def land(p, g, r, S, done):
    """The fields, outside the houses, their rows along the slope; the beasts that graze beside them."""
    l = p.isle
    k = max(1, int(2 / l.step))
    gz, gx = np.gradient(blur(l.H, 5 / l.step), l.step)
    n, made = int(r.integers(S['fields'][0], S['fields'][1] + 1)), []
    for f in range(n):
        wd, dp = (float(r.uniform(18, 28)), float(r.uniform(13, 18)))
        best, at = -1e9, None
        for _ in range(260):
            b, far = r.uniform(-np.pi, np.pi), r.uniform(26, S['out'] + 34)
            x, z = p.focus[0] + np.sin(b) * far, p.focus[1] + np.cos(b) * far
            j, i = int((z - l.z0) / l.step), int((x - l.x0) / l.step)
            if not (8 < j < l.H.shape[0] - 8 and 8 < i < l.H.shape[1] - 8): continue
            steep = float(np.hypot(gx[j, i], gz[j, i]))
            a = float(np.degrees(np.arctan2(gx[j, i], gz[j, i]))) if steep > .03 else float(r.uniform(-20, 20))
            a = (a + 90) % 180 - 90
            c = l._win(x, z, 20)
            if min(l.x[c].shape) < 8: continue
            m = deep_in(l.x[c], l.z[c], Box(x, z, wd + 3, dp + 3, a), 4.) > 0
            if not m.any() or l.busy[c][m].any() or l.C[c][m].min() < 9 or l.H[c][m].min() < 1.8: continue
            s = -steep * 16 - np.ptp(l.H[c][m]) * .5 - .02 * far - (.6 if any(np.hypot(x - q[0], z - q[1]) > 44 for q in made) and made else 0)
            if s > best: best, at = s, (x, z, a)
        if not at or best < -6: continue
        x, z, a = at
        l.field(x, z, wd, dp, 'hay' if f and r.random() < .4 else 'plough', a, fence=f == 0 or r.random() < .4)
        made.append(at)
    if made:
        x, z, a = made[-1]
        p.stock = [['sheep', round(x + 14, 1), round(z + 9, 1), int(r.integers(2, 5)), 7.], ['hen', round(p.focus[0] + 5, 1), round(p.focus[1] + 4, 1), int(r.integers(2, 5)), 5.]] + ([['goat', round(p.focus[0] - 9, 1), round(p.focus[1] + 8, 1), 2, 5.]] if r.random() < .6 else [])
        p.sound('field', x, z, 34)


# ---------------------------------------------------------------- who lives there

def people(p, r, F):
    """One or two for each dwelling, of its craft."""
    pool = NAMES['pool'].get(p.w.about.get('region', 'south')) or NAMES['pool']['south']
    had = {str(q[0]) for o in p.w.places for q in o.who}
    def someone(woman):
        L = [n for n in pool['women' if woman else 'men'] if n not in had] or pool['women' if woman else 'men']
        n = str(r.choice(L))
        had.add(n)
        return n
    for H in F:
        what = H[0][6].get('what') or 'farmer'
        woman = bool(what == 'weaver' or r.random() < .3)
        p.folk(someone(woman), what, woman)
        if len(H) > 1 and r.random() < .75: p.folk(someone(not woman), 'farmer' if r.random() < .6 else 'fisher' if p.jet else 'weaver', not woman)


# ---------------------------------------------------------------- all of it

def village(isle, x, z, seed, size='village', place=None):
    """Lets a village grow about (x, z). isle: an island whose land is shaped and has no wild yet. place: one that is there already (its name, who lives there), or None. Gives the place."""
    S = SIZES[size]
    r = np.random.default_rng(int(seed) * 10007 + 71)
    w = isle.w
    g = Ground(isle, x, z, S['out'])
    p = place or isle.place(name_of(w, r, g.sea), S['role'], x, z, r=S['out'] + 14)
    p.focus = (x, z)
    n0 = len(isle.todo)
    p.hearth(x, z, seats=4 if size == 'farm' else 6)
    inn, down = lane(g, r, S['out'] if size != 'farm' else 24)
    wide = 2.0 if size == 'farm' else 2.6
    if down is None: isle.road(inn, wide, 'earth', steep=.2, keep=False)
    else: isle.road(inn + down[1:], wide, 'earth', steep=.22, keep=False)
    L = along(np.array(inn + (down[1:] if down else []), float), 3.)[:, :2]
    isle.busy |= np.hypot(isle.x - x, isle.z - z) < (6.5 if size == 'farm' else 9.5)      # the middle stays open
    if down and g.sea and g.sea < S['out'] + 60: shore_front(p, g, r, S, down)
    F = farms(p, g, r, S, L)
    land(p, g, r, S, F)
    if size != 'farm': p.put('butcherTable', x + float(r.uniform(4.2, 5)), z + float(r.uniform(2.6, 3.6)), 210 + float(r.uniform(-20, 20)))
    people(p, r, F)
    p.sound('orchard' if not g.sea else 'field', x, z, 36)
    if p.lots: farmyards.dress(p, seed=int(seed) * 31 + 5, south=bool(w.about.get('warm', .5) > .35), stall=S['stall'])
    print(f'{p.name}: {size}, {len(F)} farms, {len(p.lots)} houses' + ('' if not g.sea else f', the water {g.sea:.0f} m off'))
    return p

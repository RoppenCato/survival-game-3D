"""The islands round the big one out of a number: the hamlet that boils salt, the ruin in its flax, the elms, the old pines, the small ones, the fisherman's; the skerries (docs/generated-home.md; Neil, for Angus, GD, 2027-01-01).
    python tools/world/home.py 7 [C:/folder/seen from above] --only=rest          these alone, and bare ground for the two first
Where each lies and how large it is, home.py says (Home.where); what it is like is thrown here, for each island with dice of its own, so that one of them can be changed and the others stay. The shapes of land are a new world's (new.py), the
houses a village's out of a number (grow.py), and what must be there in a certain number is sown by number (Isle.sow). What is missing in the end, told() says to Home.lacks."""
import heapq
from water import *
from yards import far_from
import buildings, grow, new

GAP = 75.                                       # of open water between two islands, at the least
# what each has to gather, in about the numbers of the world that has always stood; what the country's own mix gives (buildings.MIX) comes on top, but never flint, elms or old pines (Water.spare)
SOWN = {2: dict(berry=62, angelica=18, drift=22), 3: dict(flint=56, berry=170, angelica=33, drift=22), 4: dict(flint=50, elm=226, berry=120, angelica=32, drift=20), 5: dict(flint=40, oldPine=63, berry=18, angelica=12, drift=12),
        10: dict(flint=19, berry=12, angelica=11, drift=8)}
SMALL = dict(flint=12, berry=7, angelica=8, drift=5)
WHAT = {'berry': (('berryBush_1', 'berryBush_2', 'berryBush_3'), 'open', 1.4), 'angelica': (('angelica_1', 'angelica_2'), 'open', 1.2), 'drift': (('driftwood',), 'beach', 2.2), 'flint': (('flint_1', 'flint_2', 'flint_3'), 'beach', 3.),
        'elm': (('elm_1', 'elm_2', 'elm_3'), 'tree', 3.2), 'oldPine': (('oldPine_1', 'oldPine_2'), 'tree', 3.6)}
FLAX = 192                                      # on the ruin's island, and nowhere else in the water

def lay(s):
    """s: the Home (home.py)."""
    s.shores = {n: shore_of(s.w.isles[n]) for n in (0, 1)}
    s.kinds = deal(s)
    for n in sorted(s.where):
        if n > 1: {2: hamlet, 3: ruin, 4: elms, 5: pines, 10: fisher}.get(n, little)(s, n, s.dicer(f'island {n}'))
    skerries(s)
    s.w.last = getattr(s.w, 'last', []) + [lambda w: told(s)]


def crag(s, n, G, i, Q):
    """One or two of the larger islands of every world are high ones: a back of rock that is seen from far off, where nobody has his house."""
    R = s.dice('high ones')
    if n not in R.permutation([2, 3, 4, 4, 3])[:1 + int(R.random() < .4)]: return
    (x, z), r = i.at, i.r0
    far = lambda a: min([np.hypot(x + np.cos(a) * r * .42 - u, z + np.sin(a) * r * .42 - v) for _, u, v in Q] or [99.])
    a = max((G.two(0, 6.28) for _ in range(6)), key=far)
    u, v, high = np.cos(a), np.sin(a), G.two(22, 34) * (.7 if n == 2 else 1.)
    keep = np.min([ss(44, 90, np.hypot(i.x - q[1], i.z - q[2])) for q in Q], 0) if Q else 1.
    was = i.H.copy()
    i.ridge([(x + u * r * .42 - v * r * t, z + v * r * .42 + u * r * t, high * h) for t, h in ((-.5, .2), (-.25, .7), (0., 1.), (.22, .8), (.45, .25))], r * G.two(.26, .34), rock=G.two(.5, .9), ledge=G.two(4.5, 7))
    i.H = was + (i.H - was) * keep


def deal(s):
    """Of what kind each of the small islands is: as its name says, where it says it; else no two alike as long as there are kinds left."""
    R, out = s.dice('small ones'), {}
    small = [n for n in sorted(s.where) if n > 5 and n != 10]
    for n in small:
        q = s.called[n].lower()
        k = 'rock' if q.endswith('skjer') else 'pond' if q.startswith(('and', 'svan', 'gas', 'lom', 'hegr')) else 'drift' if q.startswith('skjel') else 'pine' if q.endswith('berg') else None
        if k and k not in out.values(): out[n] = k
    left = [k for k in R.permutation(list(KINDS)) if k not in out.values()]
    for n in small:
        if n not in out: out[n] = str(left.pop(0) if left else R.choice(list(KINDS)))
    return out


# ---------------------------------------------------------------- an island where the plan has it

def shore_of(i):
    """Points along the shore of an island that is laid, a few metres apart."""
    m = np.abs(i.C) < i.step
    P = np.stack([i.x[m], i.z[m]], 1)
    return P[::max(1, len(P) // 400)]


def room(s, n, P, step, ragged):
    """How much open water there is between such an outline and the nearest other island, far under nought if either lies on the square of the other's own ground (Isle.x0 ...), where the sea's bed is its own; and to which side its square is best made up."""
    t = np.linspace(0, 2 * np.pi, 60, endpoint=False)
    shores = {m: s.shores.get(m, np.stack([x + np.cos(t) * r * 1.2, z + np.sin(t) * r * 1.2], 1)) for m, (x, z, r) in s.where.items() if m != n}
    k = min(float(np.hypot(P[:, None, 0] - L[None, :, 0], P[:, None, 1] - L[None, :, 1]).min()) for L in shores.values())
    for m in shores:
        i = s.w.isles[m] if m in s.shores else None
        if i and ((P > (i.x0 - 8, i.z0 - 8)) & (P < (i.x1 + 8, i.z1 + 8))).all(1).any(): k -= 300
    a, b = P.min(0) - MARGIN - ragged - 1, P.max(0) + MARGIN + ragged + 1
    more = np.ceil((b - a) / (96 * step)) * 96 * step - (b - a)
    best = -1e9, (0., 0.)
    for u, v in ((0., 0.), (1., 0.), (0., 1.), (1., 1.), (.5, .5)):
        c = a - more * (u, v)
        q = k - 300 * sum(bool(((L > c - 6) & (L < c + (b - a) + more + 6)).all(1).any()) for L in shores.values())
        if q > best[0]: best = q, (u, v)
    return best


def island(s, n, G, role, long=(1.1, 1.6), bays=1., far=1.5, form=None, fits=None, tries=70, **o):
    """Island n where the plan has it: the widest clear of the others among some outlines, each so far to its shore on the whole as the plan says, none of it further than `far` times that. form: an outline of its own kind; fits(P): what it must have
    room for (the land grows a little until it has). Gives it, and what fits gave."""
    x, z, r = s.where[n]
    o = {'step': .5 if r < 70 else 1., 'ragged': 7., **o}
    best = (-1e9,)
    for k in range(tries):
        P = form(G) if form else G.outline(1., G.two(*long), G.two(0, 3.14), bays)
        P = P / np.hypot(*P.T).mean()
        if np.hypot(*P.T).max() > far: continue
        P = P * r * (1 + .004 * max(0, k - 20)) + (x, z)
        q = fits(P) if fits else True
        if not q: continue
        free, slack = room(s, n, P, o['step'], o['ragged'])
        if free > best[0]: best = free, P, q, slack
        if free > GAP * 1.6 or free > GAP and k > 30: break
    if len(best) < 2: raise SystemExit(f'island {n}: no room on it for what it must have')
    if best[0] < GAP: s.lacks.append(f'island {n} lies {best[0]:.0f} m from the next')
    i = s.w.island(s.called[n], role, [tuple(map(float, p)) for p in best[1]], slack=best[3], **o)
    i.r0, i.at = r, (x, z)
    i.far = np.repeat(np.repeat(far_from(i.C[::3, ::3] < 0, 200 / 3 / i.step) * 3 * i.step, 3, 0), 3, 1)[:i.C.shape[0], :i.C.shape[1]]          # (Isle.C counts no further than 45 m)
    s.shores[n] = shore_of(i)
    return i, best[2]


def sow(i, n, **more):
    for k, many in {**SOWN.get(n, SMALL), **more}.items():
        if many: i.sow(WHAT[k][0], many, *WHAT[k][1:])


def trail(i, a, goal, most=260.):
    """The way one walks from a to the nearest ground where `goal` is set: over nothing that is taken, and no steeper than a man goes. Its points, or None."""
    n = max(1, int(round(1.5 / i.step)))
    H, C, no, g = i.H[::n, ::n], i.C[::n, ::n], i.busy[::n, ::n] & ~goal[::n, ::n], goal[::n, ::n]
    d = n * i.step
    at = int(round((a[1] - i.z0) / d)), int(round((a[0] - i.x0) / d))
    cost, back, heap = {at: 0.}, {}, [(0., at)]
    while heap:
        c, p = heapq.heappop(heap)
        if c > cost[p]: continue
        if g[p]:
            L = [p]
            while L[-1] in back: L.append(back[L[-1]])
            P = np.array([(i.x0 + u * d, i.z0 + v * d) for v, u in reversed(L)])
            P = np.array([P[max(0, k - 2):k + 3].mean(0) for k in range(len(P))])
            return [tuple(map(float, q)) for q in np.vstack([P[:-1:3], P[-1:]])]
        for v, u in ((-1, 0), (1, 0), (0, -1), (0, 1), (-1, -1), (-1, 1), (1, -1), (1, 1)):
            q = p[0] + v, p[1] + u
            if not (0 <= q[0] < H.shape[0] and 0 <= q[1] < H.shape[1]) or C[q] < 1. or no[q] and c > 6: continue
            l = np.hypot(v, u) * d
            k = abs(H[q] - H[p]) / l
            if k > .7: continue
            e = c + l * (1 + 10 * k * k)
            if e < cost.get(q, most): cost[q], back[q] = e, p; heapq.heappush(heap, (e, q))
    return None


def on_ways(i):
    """Where a road or a path runs."""
    m = np.zeros(i.x.shape, bool)
    for P, wide, *_ in i.roads: m |= near_line(i.x, i.z, P[:, :2][::2], 3.)[0] < max(wide / 2, i.step)
    return m


def free(i, where, least=1.2, steep=1.4, dry=.6):
    """Whether nothing stands on such a piece of ground, and it is dry and no steeper than that from end to end."""
    a = i._win(where.x, where.z, max(where.w, where.d))
    m = deep_in(i.x[a], i.z[a], where, 4.) > 0
    return bool(m.any() and not i.busy[a][m].any() and i.H[a][m].min() > dry and np.ptp(i.H[a][m]) < steep and i.C[a][m].min() > least)


def outward(i, x, z):
    """Which way the sea is from there, as a step of one metre."""
    F = i.__dict__.setdefault('_soft', blur(i.C, 9 / i.step))
    g = np.array([float(i._at(F, np.array([x + 3 * u]), np.array([z + 3 * v]))[0] - i._at(F, np.array([x - 3 * u]), np.array([z - 3 * v]))[0]) for u, v in ((1, 0), (0, 1))])
    return -g / max(1e-6, np.hypot(*g))


def beaches(i, low=.45, high=1.3):
    """Every place on its shore so high over the water: (x, z), in no order."""
    m = (i.C > 1) & (i.H > low) & (i.H < high) & (i.C < 12)
    return np.stack([i.x[m], i.z[m]], 1)


# ---------------------------------------------------------------- 2: the hamlet that boils salt

grow.SIZES['salt'] = dict(farms=(4, 4), out=46, boats=(1, 1), fields=(1, 2), smith=0., role='hamlet', stall=False, crafts=['farmer', 'weaver', 'fisher', 'merchant'])


def hamlet(s, n, G):
    """Four farms of Jorunn's people round a green by the water, a jetty, and along the beach from it two pans over their fires."""
    k0, l0, said = len(s.w.places), len(s.w.isles), len(s.lacks)
    for turn in range(6):
        del s.w.places[k0:], s.w.isles[l0:], s.lacks[said:]
        s.shores.pop(n, None)
        x, z, r = s.where[n]
        i, Q = island(s, n, G, 'hamlet', fits=lambda P: G.seats(P - (x, z), ['hamlet']), beach=G.two(1., 1.7), ragged=G.two(7, 11))
        Q = [(k, x + u, z + v) for k, u, v in Q]
        i.swell(G.two(.9, 1.6), G.two(60, 100))
        G.relief(i, 5, Q)
        crag(s, n, G, i, Q)
        p = i.place(s.called[2], 'hamlet', *Q[0][1:], r=54., people=False)
        p.key = 'saltvik'
        grow.village(i, *Q[0][1:], s.n * 100 + 30 + s.turn * 7 + turn, 'salt', p)
        p.who = []                                                     # its people are the story's (Folk.WHO, households.json)
        if p.farms == 4 and p.jet and pans(s, i, p, G): break
    else: s.lacks.append('the hamlet has no room for its pans')
    p.lots[0][6]['what'] = 'merchant'                                  # the great house by the green, its byre with two cows: Jorunn's
    for q in p.stock:
        if q[0] in ('sheep', 'goat', 'cow'): q[0], q[3] = 'cow', 2; break
    grounds(i, G, Q, str(G.R.choice(('mixed', 'birch', 'leaf'))), 2)
    i.clear((*Q[0][1:], new.ABOUT['hamlet'] * .9))
    sow(i, n)


def pans(s, i, p, G):
    """Two pans on the beach not far from the jetty, each with its fire under it, a tub of brine between them and baskets of salt; behind them the hut where it is kept dry, wood for the fires, and the way up to the houses."""
    root, L = np.array(p.jet['root']), beaches(i)
    d = np.hypot(*(L - root).T)
    L, d = L[(d > 15) & (d < 85)], d[(d > 15) & (d < 85)]
    k = np.argsort(d + G.R.uniform(0, 14, len(d)))[:900:3]
    for q in L[k]:
        o = outward(i, *q)
        a = float(np.degrees(np.arctan2(*o)))
        side = np.array((o[1], -o[0]))
        m = q - o * 3.4
        if not free(i, Box(*m, 13., 6.4, a), least=1.5) or float(np.hypot(*(m - root))) < 15: continue
        hut = m - o * 8.2 + side * G.two(-3, 3)
        if not p.free('homes_lean1', *hut, a, gap=.4, steep=1.8, dry=.9): continue
        ways = on_ways(i)
        P = trail(i, hut - o * 4, ways)
        if P is None: continue
        y = float(np.clip(i.y(*m), .85, 1.5))
        i.level(Box(*m, 12., 5., a), y, edge=3.5, keep=True)
        w = lambda u, v: tuple(map(float, m + side * u + o * v))
        i.clear(Box(*m, 14., 6., a), True)
        for u, v, kind in ((-3.5, G.two(-.5, .5), 'crust'), (3.3, G.two(-.5, .5), 'boil')):
            c = w(u, v)
            p.put('saltPan', *c, a + G.two(-8, 8))
            i.paint('ash', (*c, 1.9), 1.2, .9)
            s.marks = getattr(s, 'marks', []) + [(i, 'saltPan_' + kind, *c, 1. + (kind == 'boil'))]
        p.put('brineTub', *w(-.2, .6), a + 20)
        p.put('saltBaskets', *w(-6.1, -1.6), a + 70)
        p.put('woodshed', *w(6.6, -2.4), a + G.two(-12, 12))
        p.house('homes_lean1', *map(float, hut), a + G.two(-4, 4))
        i.paint('earth', Box(*m, 11., 4.5, a), 2.5, .75)
        i.path([tuple(map(float, m - o * 1.5)), tuple(map(float, (m + hut) / 2 + side * 3.1))] + P, 1.3)
        for u in (11., -11., 14., -14., 17.):                          # a boat drawn up beside them
            c = np.array(w(u, 1.))
            if free(i, Box(*c, 3., 5., a)): p.put('beachedBoat', *c, a + G.two(-25, 25)); break
        return True
    return False


def grounds(i, G, Q, mix, woods, thick=.75):
    """The wild of a larger island: its own kind of country, and some woods with a name of their own, off the houses."""
    i.wild(mix, thick)
    Q = list(Q)
    for _ in range(woods):
        q = G.open_(i, Q, 26, 22)
        if not q: return
        i.wood((*q, G.two(28, 52)), str(G.R.choice(['mixed', 'leaf', 'needle', 'birch'])), G.two(.85, 1.15))
        Q.append(('wood', *q))


def pond(s, i, G, Q, r, shore=24.):
    """Still water on open ground, with lilies on it. Where it lies, or None."""
    q = G.open_(i, Q, r * 1.7, max(shore, r * 1.9))
    if not q: return None
    y = i.lake(*q, r, deep=min(2.4, .8 + r * .13))
    for _ in range(int(G.R.integers(4, 9) * min(1.6, r / 9))):
        a, d = G.two(0, 6.28), r * G.two(.35, .68)
        i.put(f'lilyPads_{G.R.integers(1, 3)}', float(q[0] + np.cos(a) * d), float(q[1] + np.sin(a) * d), G.two(0, 360), G.two(.8, 1.25), y=y + .02)
    Q.append(('lake', *q))
    return q


# ---------------------------------------------------------------- 3: the ruin in its flax

TINT = ((.47, .44, .44), (.27, .25, .25))       # scorched, and burnt black


def ruin(s, n, G):
    """A hamlet that burnt: four or five houses of which some walls stand, a dead fire, a well, a rune stone, and outside their broken fences the old fields, blue with flax."""
    x, z, r = s.where[n]
    i, Q = island(s, n, G, 'ruin', fits=lambda P: G.seats(P - (x, z), ['village']), beach=G.two(.9, 1.6), ragged=G.two(8, 13))
    Q = [(k, x + u, z + v) for k, u, v in Q]
    i.swell(G.two(1., 1.8), G.two(60, 110))
    G.relief(i, 5, Q)
    crag(s, n, G, i, Q)
    if G.R.random() < .75: pond(s, i, G, Q, G.two(9, 17), 34.)
    x, z = Q[0][1:]
    p = i.place(s.called[3], 'ruin', x, z, r=46., people=False)
    p.key = 'ulfarstad'
    R = np.random.default_rng([s.n, s.turn, 31])
    g = grow.Ground(i, x, z, 44)
    inn, down = grow.lane(g, R, 44)
    lane = inn + (down[1:] if down else [])
    i.road(lane, 2., 'earth', steep=.24, keep=False, worn=.5)          # nobody has gone it for some years
    i.busy |= np.hypot(i.x - x, i.z - z) < 7.5
    L = along(np.array(lane, float), 3.)[:, :2]
    stood = []
    for k, (W, D) in enumerate([(16, 8), (12, 8), (10, 8), (6, 6), (6, 6)][:int(R.integers(4, 6))]):
        best = (-1e9,)
        for _ in range(700):
            a, far = R.uniform(0, 6.28), R.uniform(13, 32)
            u, v = x + np.sin(a) * far, z + np.cos(a) * far
            t = grow.looks(p, u, v, L, R)
            if not free(i, Box(u, v, W + 3, D + 3, t), 8., 2.6, 1.6): continue
            near = min([float(np.hypot(u - q[0], v - q[1]) - (q[3] + W) / 2) for q in stood] or [9.])
            if near < 2.5: continue
            b = -abs(near - 7) * .05 - far * .03 - .02 * abs(t) + (.3 if k > 2 and near < 9 else 0)
            if b > best[0]: best = b, float(u), float(v), float(t)
        if len(best) < 2: continue
        _, u, v, t = best
        i.level(Box(u, v, W + 1.6, D + 1.6, t), edge=4., keep=True)
        i.busy |= deep_in(i.x, i.z, Box(u, v, W + 1., D + 1., t), 4.) > 0
        i.todo.append(('burnt', u, v, t, W, D, int(R.integers(1 << 30))))
        i.paint('ash', Box(u, v, W - 1., D - 1., t), 1.6, .85)
        stood.append((u, v, t, W, D))
    i._burnt = lambda *a: burnt(i, *a)
    i._dead = lambda n, u, v, a, size: s.w.thing(n, u, i.y(u, v) - .02, v, a, size, isle=i)          # a fire that is out: nobody lights it, and it is in no list of fires
    i.todo.append(('dead', 'campfire_base', x, z, 0., 1.1))
    i.paint('ash', (x, z, 1.5), 1.4, .8)
    if len(stood) < 4: s.lacks.append(f'the ruin has {len(stood)} houses')
    about(i, p, R, stood, (('well', 11, 20, 1.6), ('runestone_1', 7, 13, .9), ('cart', 12, 24, 1.8), ('choppingBlock', 9, 24, .8), ('barrel2', 9, 22, .7), ('burntHeap_1', 9, 26, 1.), ('burntHeap_1', 10, 28, 1.), ('crate2', 9, 24, .7)))
    if down and g.sea: landing(i, p, R, down)
    fields(s, i, p, R, G, stood)
    grounds(i, G, Q, str(G.R.choice(('mixed', 'leaf', 'mixed'))), int(G.R.integers(3, 6)), .75)
    i.clear((x, z, 42.))
    sow(i, n)


def about(i, p, R, stood, what):
    """Each of these things somewhere between the houses, where nothing stands."""
    for n, a, b, r in what:
        for _ in range(200):
            t, d = R.uniform(0, 6.28), R.uniform(a, b)
            u, v = float(p.x + np.sin(t) * d), float(p.z + np.cos(t) * d)
            if free(i, Box(u, v, r * 2, r * 2), 4., 1.2): break
        else: continue
        p.put(n, u, v, float(R.uniform(-20, 20) if n.startswith('rune') else R.uniform(0, 360)))
        if n.startswith('rune'): i.info.setdefault('stones', []).append((u, v))


def landing(i, p, R, down):
    """What is left of its jetty: black posts in the shallows, and a boat with a hole in her on the beach."""
    a, b = np.array(down[-2], float), np.array(down[-1], float)
    o = (b - a) / max(.1, np.hypot(*(b - a)))
    q = b - o * 14
    for _ in range(90):
        if i.y(*q) < .6: break
        q = q + o * .5
    i._stumps = lambda *a: stumps(i, *a)
    i.todo.append(('stumps', q, o, int(R.integers(1 << 30))))
    side = np.array((o[1], -o[0])) * (1 if R.random() < .5 else -1)
    for d in np.arange(5, 30, 1.5):
        c = q + side * d - o * 3.5
        if free(i, Box(*c, 3., 5.), dry=.5): p.put('rowboatBroken', *map(float, c), float(R.uniform(0, 360))); break


def stumps(i, q, o, seed):
    R, w = np.random.default_rng(seed), i.w
    side = np.array((o[1], -o[0]))
    for k in range(7):
        for e in (-1, 1):
            if R.random() < .2: continue
            c = q + o * (.6 + k * 1.95) + side * e * 1.
            high = float(R.uniform(.35, 1.2))
            y = i.y(*c)
            n = (high - y) / 2.8
            if n <= .05: continue
            t = float(R.uniform(0, 6))
            lean = R.uniform(-.09, .09, 2)
            w.row('bPost_1', (np.cos(t), 0, -np.sin(t), lean[0] * n, n, lean[1] * n, np.sin(t), 0, np.cos(t)), (c[0], y, c[1]), TINT[1])
            w.solids.append([round(float(c[0]), 3), round(float(c[1]), 3), .14, round(high, 3), -99.])
        if k < 3 and R.random() < .7:                                  # a length of boards that held
            c = q + o * (1.6 + k * 1.95)
            w.row('bPier_1', yaw_row(float(np.arctan2(*o)) + R.uniform(-.05, .05)), (c[0], .74, c[1]), TINT[0])
            w.slabs.append({'x0': c[0] - 1, 'x1': c[0] + 1, 'z0': c[1] - 1, 'z1': c[1] + 1, 'y': .74, 'a': float(np.arctan2(*o))})


def burnt(i, x, z, turn, W, D, seed):
    """What fire leaves of a house: its boards burnt down as it took them from one side, whole at the other and there perhaps a gable with them, each burnt off at a height of its own; black posts, the sill, rafters that lean into it, heaps of what the
    roof was, a cold hearth."""
    R, w, a, y = np.random.default_rng(seed), i.w, float(np.radians(turn)), i.y(x, z)
    at = lambda u, v: (x + spun(u, v, a)[0], z + spun(u, v, a)[1])
    black = lambda: tuple(np.array(TINT[int(R.random() < .6)]) * R.uniform(.75, 1.05))
    S = []                                                             # its walls in lengths of two metres, all the way round: middle, which way its face looks, along it
    for k in range(W // 2): S.append((-W / 2 + 1 + 2 * k, D / 2, 0., (1, 0)))
    for k in range(D // 2): S.append((W / 2, D / 2 - 1 - 2 * k, np.pi / 2, (0, -1)))
    for k in range(W // 2): S.append((W / 2 - 1 - 2 * k, -D / 2, np.pi, (-1, 0)))
    for k in range(D // 2): S.append((-W / 2, -D / 2 + 1 + 2 * k, -np.pi / 2, (0, 1)))
    n, worst = len(S), R.uniform(0, 6.28)                              # worst: where the fire was hottest
    door = int(R.integers(1, max(2, W // 2 - 1)))
    wave = [R.uniform(0, 6.28) for _ in range(3)]
    def stands(k):
        """How high the boards stand at a point of the round, 0 to 1 of a wall."""
        t = k / n * 6.2832
        return float(np.clip(.55 - .85 * np.cos(t - worst) + .22 * np.cos(2 * t + wave[0]) + .2 * np.cos(5 * t + wave[1]) + .12 * np.cos(9 * t + wave[2]), 0, 1))
    gable = [k for k in range(n) if abs(S[k][0]) == W / 2 and stands(k + .5) > .8]
    gable = gable and S[gable[0]][0]
    for k, (u, v, b, e) in enumerate(S):
        up = [stands(k + f) for f in (0, .5, 1)]
        if k == door:
            q = at(u, v)
            w.row(f'bDoor_{R.integers(1, 3)}', yaw_row(a + b), (q[0], y, q[1]), TINT[0])
            for f, g in ((-1, -.55), (.55, 1)): w.walls.append([*np.round((*at(u + e[0] * f, v + e[1] * f), *at(u + e[0] * g, v + e[1] * g)), 3).tolist(), .12, round(y + 2.8, 3), round(y - 1, 3), 0.])
            continue
        q = at(u - e[0], v - e[1])
        w.row('hChar_%d' % R.integers(1, 4), yaw_row(a + b, 1.36, 1., 1.), (q[0], y + .06, q[1]), black())                    # the sill
        if up[1] < .1: continue
        for m in range(8):
            f = (m + .5) / 8
            if R.random() < .05: continue
            high = (up[0] + (up[2] - up[0]) * f) * 2.75 + R.normal(0, .16)
            if gable and u == gable and high > 2.1: high += 2.1 * (1 - abs(v + e[1] * (2 * f - 1)) / (D / 2)) * min(1., (high - 2.1) / .4) + R.normal(0, .12)
            if high < .22: continue
            p = at(u + e[0] * (2 * f - 1), v + e[1] * (2 * f - 1))
            w.row(f'hBoard_{R.integers(1, 6)}', yaw_row(a + b + R.normal(0, .02), 1.0, min(high, 2.8 + 2 * (u == gable)) / 2.4, 1.3), (p[0], y - .03, p[1]), black())
        if up[1] > .2: w.walls.append([*np.round((*at(u - e[0], v - e[1]), *at(u + e[0], v + e[1])), 3).tolist(), .12, round(y + up[1] * 2.75, 3), round(y - 1, 3), 0.])
    full = [stands(k + .5) > .84 for k in range(n)]
    for k, (u, v, b, e) in enumerate(S):                               # a post at every other joint and at the corners, charred to what was left of it
        corner = abs(u - e[0]) == W / 2 and abs(v - e[1]) == D / 2
        if not corner and (k % 2 or R.random() < .25): continue
        high = float(np.clip(stands(k) + R.uniform(.02, .3), .2, 1.06))
        q = at(u - e[0], v - e[1])
        w.row('bPost_1', yaw_row(a, 1.1, high, 1.1), (q[0], y, q[1]), TINT[1])
        w.solids.append([round(float(q[0]), 3), round(float(q[1]), 3), .14, round(y + 2.8 * high, 3), -99.])
        m = (k + 1) % n
        if full[k] and full[m] and S[k][2] == S[m][2] and R.random() < .8: w.row('hChar_1', yaw_row(a + b, 2.6, .8, .8), (q[0], y + 2.66, q[1]), TINT[1])      # the plate along two lengths that stand
    def beam(p0, h0, p1, h1, thick=.85):
        """A rafter from one point and height to another."""
        A, B = np.array([at(*p0)[0], y + h0, at(*p0)[1]]), np.array([at(*p1)[0], y + h1, at(*p1)[1]])
        f = B - A
        l = np.linalg.norm(f)
        f = f / l
        g = np.cross(f, (0, 1., 0)); g /= max(1e-6, np.linalg.norm(g))
        w.row('hChar_%d' % R.integers(1, 3), (*(f * l / 1.5), *(np.cross(g, f) * thick), *(g * thick)), A, TINT[int(R.random() < .7)])
    for k in [k for k in R.permutation(n) if full[k]][:max(2, n // 5)]:          # rafters that lean from a wall into the house
        u, v, b, _ = S[k]
        f = spun(0, -1, b)
        far, o = float(R.uniform(1.8, min(3.2, D / 2 + .6))), float(R.uniform(-.8, .8))
        beam((u, v), 2.72, (u + f[0] * far + f[1] * o, v + f[1] * far + f[0] * o), .08)
    T = []
    def lies(name, r, turned=None, size=1., tint=None):
        for _ in range(60):
            u, v = R.uniform(-W / 2 + r + .3, W / 2 - r - .3), R.uniform(-D / 2 + r + .3, D / 2 - r - .3)
            if any(np.hypot(u - q[0], v - q[1]) < r + q[2] for q in T): continue
            if abs(u - S[door][0]) < .9 and v > D / 2 - 2.2: continue   # one gets in at the door
            T.append((u, v, r))
            q = at(u, v)
            return w.thing(name, q[0], y - (.02 if turned is None else 0), q[1], float(R.uniform(0, 6.28)) if turned is None else a + turned, size, tint=tint, isle=i)
    big = W > 8
    lies('hearth_base', .8, 0.)
    if big: lies('roofTree', 1.3)
    for name, many in (('burntHeap_1', 2 if big else 1), ('charPile', 1), (str(R.choice(('charBeamA', 'charBeamB', 'charBeamC'))), 1), ('ashHeap', 1)):
        for _ in range(many): lies(name, .7)
    for _ in range(4 if big else 2): lies(f'charredBeam_{R.integers(1, 4)}', .6, tint=TINT[0])
    if big and R.random() < .6: lies(str(R.choice(('table', 'quern', 'barrel2'))), .6, 0.)
    u, v, *_ = S[door]
    q = at(u + R.uniform(-.8, .8), v + R.uniform(1.6, 2.6))
    if R.random() < .5: w.thing('brokenDoor', q[0], i.y(*q), q[1], float(R.uniform(0, 6)), isle=i)
    for _ in range(int(W * .7)):                                       # grass has come up along the walls
        k = int(R.integers(n))
        u, v, b, e = S[k]
        f = spun(R.uniform(-.9, .9), R.choice((-1, 1)) * R.uniform(.35, .8), b)
        q = at(u + f[0], v + f[1])
        w.thing(f'tallGrass_{R.integers(1, 4)}', q[0], i.y(*q) - .03, q[1], float(R.uniform(0, 6)), float(R.uniform(.55, 1.)), isle=i)


def fields(s, i, p, R, G, stood):
    """The old strips round the ruin, each within what is left of its fence: there the flax stands thick; some has gone wild between them and further off."""
    F = []
    for k in range(int(R.integers(4, 7))):
        W, D = R.uniform(16, 24), R.uniform(11, 15)
        for _ in range(400):
            a, d = R.uniform(0, 6.28), R.uniform(38, 92)
            b = Box(float(p.x + np.sin(a) * d), float(p.z + np.cos(a) * d), W, D, float(R.uniform(-90, 90)))
            if free(i, Box(b.x, b.z, W + 5, D + 5, np.degrees(b.a)), 9., 4.2, 1.6) and all(np.hypot(b.x - q.x, b.z - q.z) > (W + q.w) / 2 + 3 for q in F): break
        else: continue
        F.append(b)
        t = float(np.degrees(b.a))
        d = deep_in(i.x, i.z, b, 14.)
        i._lay(ss(-7, 1, d) * .75, blur(i.H, 7 / i.step))
        i.paint('earth', Box(b.x, b.z, W - 3, D - 3, t), 4., .28)
        c = [tuple(np.add((b.x, b.z), spun(u * (W / 2 + 1.6), v * (D / 2 + 1.6), b.a))) for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        if R.random() < .75: i.fence(c[int(R.integers(2)):][:3], ruin=True, closed=False)
        i.clear(Box(b.x, b.z, W + 4, D + 4, t))
    if len(F) < 3: s.lacks.append('no fields for the flax')
    def like(x, z):
        m = np.zeros(x.shape)
        for b in F: m = np.maximum(m, ss(-2.5, 1.5, deep_in(x, z, b, 8.)) * ss(-.35, .25, noise(x, z, 7, int(abs(b.x)) + 5)))
        d = np.hypot(x - p.x, z - p.z)
        return np.maximum(m, .014 * ss(118, 80, d) * ss(18, 34, d))
    i.sow(('wildFlax_1', 'wildFlax_2', 'wildFlax_3'), FLAX, like, .9)
    p.reach = None
    return F


# ---------------------------------------------------------------- 4 and 5: the elms, the old pines

def elms(s, n, G):
    """Groves of elms with glades between them, and a lake or two."""
    i, _ = island(s, n, G, 'elm', long=(1.1, 1.7), beach=G.two(.9, 1.7), ragged=G.two(8, 13))
    i.swell(G.two(1.1, 2.), G.two(50, 100))
    Q = []
    G.relief(i, 5, Q)
    crag(s, n, G, i, Q)
    for k, (a, b) in enumerate(((11, 19), (4.5, 8.5))[:1 + int(G.R.random() < .6)]):
        if not pond(s, i, G, Q, G.two(a, b), 30.) and k == 0 and not pond(s, i, G, Q, G.two(6, 9)): s.lacks.append('no lake among the elms')
    g = [(float(x), float(z), G.two(30, 48)) for x, z in (q[1:] for q in woods(i, G, Q, 5, 30.))]
    seed = int(G.R.integers(1, 9999))
    i.sow(WHAT['elm'][0], SOWN[n]['elm'], lambda x, z: np.maximum(.16 * ss(-.2, .3, noise(x, z, 40, seed)), np.max([ss(r, r * .5, np.hypot(x - u, z - v)) for u, v, r in g], 0) if g else 0.), 3.)
    grounds(i, G, Q, 'mixed', 3, .85)
    sow(i, n, elm=0)


def woods(i, G, Q, many, r):
    out, Q = [], list(Q)
    for _ in range(many):
        q = G.open_(i, Q, r, 16)
        if not q: break
        out.append(('wood', *q)); Q.append(out[-1])
    return out


def pines(s, n, G):
    """A small island far out, its back of rock under pines that were old when the first ships came by; one open place by the water, where somebody has burnt charcoal."""
    i, _ = island(s, n, G, 'home', long=(1.1, 1.5), beach=G.two(.7, 1.2), ragged=5.)
    x, z = i.at
    a = G.two(0, 3.14)
    i.ridge([(x + np.cos(a) * i.r0 * t, z + np.sin(a) * i.r0 * t, h * G.two(6, 11)) for t, h in ((-.6, .25), (-.25, .8), (.1, 1.), (.5, .35))], i.r0 * .5, rock=G.two(.35, .7), ledge=3.5)
    i.swell(.8, 24)
    s.at['clamp'] = pad(i, G, 5., 9., 30.)
    i.wild('birch', .45)
    sow(i, n)


def pad(i, G, r, least, most, steep=3.2):
    """A piece of level ground that is kept bare, so far from the shore: its middle."""
    k = max(1, int(round(2 / i.step)))
    x, z, C = i.x[::k, ::k], i.z[::k, ::k], i.C[::k, ::k]
    L = [(float(u), float(v)) for u, v in zip(x[(C > least) & (C < most)], z[(C > least) & (C < most)])]
    G.R.shuffle(L)
    def rough(q):
        a = i._win(*q, r)
        m = np.hypot(i.x[a] - q[0], i.z[a] - q[1]) < r
        return float(np.ptp(i.H[a][m])) + 9 * float(i.busy[a][m].any())
    q = min(L[:160], key=rough)
    i.level((*q, r), edge=min(6., 2.5 + rough(q) * 1.4), keep=True)
    i.busy |= np.hypot(i.x - q[0], i.z - q[1]) < r + .6
    return [round(q[0], 1), round(q[1], 1)]


# ---------------------------------------------------------------- the small ones: each of a kind of its own

def tongue(G):
    """An outline that runs out into one long bent point."""
    P = G.outline(1., 1.2, G.two(0, 3.14), .7)
    r, t = np.hypot(*P.T), np.arctan2(P[:, 1], P[:, 0])
    b = G.two(-3.14, 3.14)
    r = r * .76 + G.two(1.15, 1.5) * np.exp(-(((t - b + np.pi) % (2 * np.pi) - np.pi) / .2) ** 2)
    t = t + G.two(.3, .5) * (1 if G.R.random() < .5 else -1) * np.maximum(0, r - 1)
    return np.stack([r * np.cos(t), r * np.sin(t)], 1)


def waist(G):
    """Two heads of land and a low neck between them."""
    t, b = np.linspace(0, 2 * np.pi, 120, endpoint=False), G.two(0, 3.14)
    r = .46 + .78 * np.abs(np.cos(t - b)) ** G.two(1.3, 1.9) * (1 + .22 * np.cos(t - b)) + .06 * np.cos(5 * t + G.two(0, 6))
    return np.stack([r * np.cos(t), r * np.sin(t)], 1)


def crescent(G):
    """A broad bay within two arms."""
    P = G.outline(1., 1.15, 0., .5)
    r, t = np.hypot(*P.T), np.arctan2(P[:, 1], P[:, 0])
    b = G.two(-3.14, 3.14)
    off = (t - b + np.pi) % (2 * np.pi) - np.pi
    r = r * (1 - .62 * np.exp(-(off / .5) ** 2) + .22 * np.exp(-((np.abs(off) - .95) / .3) ** 2))
    return np.stack([r * np.cos(t), r * np.sin(t)], 1)


def rock(s, n, G, i):
    """Bare rock in steps, heather in its hollows, a few pines the wind has bent."""
    x, z = i.at
    a, high = G.two(0, 3.14), G.two(8, 15)
    i.ridge([(x + np.cos(a) * i.r0 * t, z + np.sin(a) * i.r0 * t, h * high) for t, h in ((-.7, .3), (-.3, 1.), (.1, .75), (.5, .9), (.8, .25))], i.r0 * .55, rock=.9, ledge=2.6)
    i.wild('heath', .9).wild('bare', 1.)
    i.sow(('pine_1', 'pine_2', 'pine_3'), int(G.R.integers(4, 8)), 'tree', 3.)
    i.sow(tuple(f'rockFormation_{k}' for k in range(1, 7)), 7, 'big', 2.6)


def birch(s, n, G, i):
    """Light under birches, and flowers."""
    i.hill(*i.at, G.two(3, 5.5), i.r0 * .8)
    i.wild('birch', 1.25).wild('meadow', .7)
    i.sow(('birch_1', 'birch_2', 'birch_3'), 14, 'tree', 2.2)


def drift(s, n, G, i):
    """Sand within two arms of land where all that the sea lets go of comes ashore: driftwood in heaps, half a boat."""
    x, z = i.at
    i.hill(x, z, G.two(2.5, 4.5), i.r0 * .7)
    i.wild('meadow', .8).wild('birch', .35)
    i.sow(WHAT['drift'][0], 15, 'beach', 1.7).sow(('kelpHeap',), 7, 'beach', 2.)
    L = beaches(i, .35, 1.)
    for q in G.R.permutation(L)[:60]:
        if free(i, Box(*q, 7., 7.), .5, 1.6, .2): i.put('wreckedBoat' if G.R.random() < .5 else 'rowboatBroken', *map(float, q), G.two(0, 360)); break


def mere(s, n, G, i):
    """A rim of low land round still water: reeds, lilies, a duck's place."""
    x, z = i.at
    i.swell(1.2, 20)
    i.hill(x, z, 2.2, i.r0 * .9, top=i.r0 * .4)
    if not pond(s, i, G, [], i.r0 * G.two(.22, .30), 12.): s.lacks.append(f'island {n} has no pond')
    i.wild('leaf', .9).wild('birch', .5)


def spit(s, n, G, i):
    """A wooded head, and a long low point of sand and stones out from it."""
    i.hill(*i.at, G.two(3.5, 6), i.r0 * .6)
    i.wild('mixed', 1.1)
    i.sow(tuple(f'boulder_{k}' for k in range(1, 7)), 12, 'beach', 2.4)


def twin(s, n, G, i):
    """Two heads, the one wooded, the other bare, and sand between."""
    x, z = i.at
    k = np.argmax(np.hypot(*(s.shores[n] - (x, z)).T))
    a = s.shores[n][k] - (x, z)
    for e, high in ((.55, G.two(4.5, 7)), (-.55, G.two(3, 5))): i.hill(float(x + a[0] * e), float(z + a[1] * e), high, i.r0 * .62, rough=.3)
    c = (float(x + a[0] * .55), float(z + a[1] * .55), i.r0 * .75)
    i.wood(c, str(G.R.choice(('mixed', 'needle'))), 1.3).wild('heath', .6)


def dark(s, n, G, i):
    """Spruce and pine close together up a steep round back, ferns and moss under them."""
    i.hill(*i.at, G.two(8, 14), i.r0 * .95, rough=.35)
    i.wood((*i.at, i.r0 * .85), 'needle', 1.15).wild('needle', .7)
    i.paint('moss', (*i.at, i.r0 * .7), 9., .8)


KINDS = {'rock': (rock, dict(long=(1.2, 1.7), beach=.5, ragged=4.)), 'birch': (birch, dict(long=(1.1, 1.6), beach=1.1, ragged=5.)), 'drift': (drift, dict(form=crescent, far=1.7, beach=2., ragged=4.)),
         'pond': (mere, dict(long=(1., 1.2), bays=.5, beach=.9, ragged=4.)), 'spit': (spit, dict(form=tongue, far=2.6, beach=1.2, ragged=3.)), 'twin': (twin, dict(form=waist, far=1.75, beach=1.1, ragged=3.5)),
         'pine': (dark, dict(long=(1., 1.3), beach=.7, ragged=4.))}


def little(s, n, G):
    make, o = KINDS[s.kinds[n]]
    i, _ = island(s, n, G, 'home', rough=.8, **{'far': 1.6, **o})
    make(s, n, G, i)
    if n == 6: s.at['camp'] = pad(i, G, 4.6, 6., 14.)                   # where fishermen have a camp (sights.gd)
    sow(i, n)


# ---------------------------------------------------------------- 10: the fisherman's

# what stands about his house, from the jetty's end: what, x, z, turn (as it has stood, at 857.25, 736.75)
HIS = (('netTangle', -7.55, -46.55, -6), ('netTangle', -9.25, -44.95, -17), ('netTangle', -.45, -52.75, 46), ('dryingRack', -4.25, -42.85, 0), ('dryingRack', 1.25, -42.55, 0), ('dryingRack', -3.85, -63.15, 1), ('butcherTable', 3.75, -44.65, -119),
       ('choppingBlock', 3.15, -51.45, -7), ('beeSkeps', 1.45, -58.45, 91), ('woodshed', 2.65, -50.25, 0), ('midden', 1.55, -63.95, 15), ('runestone_1', -11.95, -62.45, -13), ('fishRack', 4.35, -47.05, 0), ('bench', -.65, -41.15, -172),
       ('bench', 1.25, -55.45, 92), ('crate2', -.95, -62.15, -179), ('basket', 1.35, -56.65, 134), ('netRack', 2.95, -57.95, -89))


def fisher(s, n, G):
    """Gamli's house, his fire, his jetty: by the contract's measures from the jetty's end, moved and never turned; the land is shaped to them, and the rest of the island is the number's."""
    x, z, r = s.where[n]
    jx, jz = round(x + G.two(-.22, .22) * r, 2), round(z + G.two(.74, .86) * r, 2)
    def cove(P):
        """The shore runs in behind the jetty's boards: its beach lies to the south there."""
        k = ss(30, 11, np.abs(P[:, 0] - jx)) * (P[:, 1] > z)
        P[:, 1] += (jz - 13. + .012 * (P[:, 0] - jx) ** 2 - P[:, 1]) * k
        return bool(((P[:, 1] < jz - 66) & (np.abs(P[:, 0] - jx) < 14)).any()) and bool(within(np.array([jx - 15., jx + 13.]), np.array([jz - 50.] * 2), P).all())
    i, _ = island(s, n, G, 'fisher', long=(1.05, 1.4), bays=.8, fits=cove, beach=G.two(.9, 1.4), ragged=3.)
    at = lambda u, v: (round(jx + u, 2), round(jz + v, 2))
    Q = [('farm', *at(-1, -50))]
    i.swell(G.two(.9, 1.5), 40)
    i.r0 = r * .9
    G.relief(i, 5, Q)
    y = float(np.clip(i.H[deep_in(i.x, i.z, Box(*at(-1.5, -52), 26, 26), 4.) > 0].mean(), 3.1, 4.6))
    i.level(Box(*at(-1.5, -52), 25, 27), y, edge=11.)
    i.slope(at(0, -37), at(0, -14.4), 6., ya=y, yb=.74, edge=7.)       # down to the boards
    i.level(Box(*at(0, -14.6), 9., 2.4), .74, edge=3.)
    i.dig(Box(*at(3, -1.8), 23., 17.), -1.75, 3.)                     # deep enough to lie here with a boat, and for a line
    p = i.place(s.called[10], 'fisher', *at(-.75, -49.75), r=24., people=False)
    p.key = 'tangholm'
    p.focus = at(-1.5, -47.5)
    p.house('homes_veranda1', *at(-2.25, -57.25), 0., what='fisher')
    p.house('homes_lean1', *at(-7.5, -58.75), 0.)
    p.put('campfire_base', *at(-1.8, -47.2), size=.95)
    for k, u, v, t in HIS: p.put(k, *at(u, v), t)
    i.info.setdefault('stones', []).append(at(-11.95, -62.45))
    p.jetty(*at(0, -13.5), 0., 13.5, boats=[('big', 1, 8.)])
    p.jet.update(root=list(at(0, -13)), n=6)
    p.pier = {'x': jx, 'z': jz, 'dx': 0., 'dz': 1.}
    i.path([at(-2.25, -53.), at(-.4, -49.5), at(.2, -40), at(0, -33), at(0, -22), at(0, -15.6)], 1.3)
    p.sound('harbour', *at(0, -9), 26)
    for d in (9., 11., 13., 15.):                                      # his old boat on the beach
        c = at(-d, -18.)
        if free(i, Box(*c, 3.2, 5.)): p.put('beachedBoat', *c, G.two(-30, 30)); break
    s.at['jetty'] = [jx, jz]
    i.clear(Box(*at(-1.5, -42), 25, 54))
    i.wild(str(G.R.choice(('mixed', 'birch', 'mixed'))), G.two(.6, .8))
    sow(i, n)


# ---------------------------------------------------------------- the sea between them

def deep(s, P):
    """How high the ground stands at each of these points of the sea: the bed's depth, or an island."""
    out = np.full(len(P), -9.)
    for i in s.w.isles:
        m = (P[:, 0] > i.x0) & (P[:, 0] < i.x1) & (P[:, 1] > i.z0) & (P[:, 1] < i.z1)
        if m.any(): out[m] = np.maximum(out[m], i._at(i.H, P[m, 0], P[m, 1]))
    return out


def ways(s):
    """Every straight way over open water from an island or a jetty to another (as tests/sealife.gd has them): {(from, to): (a, b)}; a jetty is its village's number and 100."""
    def side(a, b):
        """The shore of island a on the side of b."""
        c = np.array((s.w.isles[a].cx, s.w.isles[a].cz))
        u = (np.array(b, float) - c) / max(1., np.hypot(*np.subtract(b, c)))
        t = np.arange(0, s.w.isles[a].r + 120, 2.)
        h = np.nonzero(deep(s, c + t[:, None] * u) > 0)[0]
        return c + u * (t[h[-1]] + 6 if len(h) else 6.)
    mid = lambda n: (s.w.isles[n].cx, s.w.isles[n].cz)
    N, J = range(len(s.w.isles)), {100 + p.i: (p.pier['x'], p.pier['z']) for p in s.w.places if p.pier}
    J[99] = tuple(side(1, mid(0)))                                     # where he first lands on the big island
    of = {100 + p.i: p.isle.i for p in s.w.places} | {99: 1}
    W = {(a, b): (side(a, mid(b)), side(b, mid(a))) for a in N for b in N if a < b}
    W |= {(a, j): (side(a, q), np.array(q)) for a in N for j, q in J.items() if of[j] != a}
    W |= {(j, k): (np.array(J[j]), np.array(J[k])) for j in J for k in J if j < k}
    def open_(a, b):
        t = np.arange(4., np.hypot(*(b - a)) - 4, 4.)
        return len(t) > 0 and deep(s, a + t[:, None] * (b - a) / np.hypot(*(b - a))).max() < -.3
    return {k: q for k, q in W.items() if open_(*q)}


def off(c, a, b):
    t = np.clip((c - a) @ (b - a) / max(1e-6, (b - a) @ (b - a)), 0, 1)
    return float(np.hypot(*(c - a - (b - a) * t)))


def skerries(s, many=5):
    """Low rocks by the long rows (skerry.gd): each 65 to 100 m beside a way a man rows, in sight of it, and clear of every way there is."""
    R, W = s.dice('skerries'), ways(s)
    s.ways = W
    L = [(k, a, b) for k, (a, b) in W.items() if 190 < np.hypot(*(b - a)) < 900]
    out = []
    for go in range(9000):
        if len(out) == many or not L: break
        k, a, b = L[int(R.integers(len(L)))]
        if any(q[1] == k for q in out) and go < 5000: continue
        u = (b - a) / np.hypot(*(b - a))
        c = a + (b - a) * R.uniform(.2, .8) + np.array((-u[1], u[0])) * R.choice((-1, 1)) * R.uniform(64, 100)
        if min(off(c, *q) for q in W.values()) < 47 or any(np.hypot(*(c - q[0])) < (260 if go < 5000 else 190) for q in out): continue
        if any(i.x0 - 40 < c[0] < i.x1 + 40 and i.z0 - 40 < c[1] < i.z1 + 40 for i in s.w.isles): continue
        out.append((c, k))
    s.skerries = [[round(float(c[0]), 1), round(float(c[1]), 1), int(R.integers(11, 99)), round(float(R.uniform(.9, 1.12)), 2), round(float(R.uniform(.05, .42)), 2)] for c, _ in out]
    if len(out) < 4: s.lacks.append(f'{len(out)} skerries')


# ---------------------------------------------------------------- is it all there?

NEED = {3: {'flax': 180, 'flint': 30}, 4: {'elm': 205, 'flint': 30}, 5: {'oldPine': 56, 'flint': 25}}


def told(s):
    """When all stands: the marks the game reads, and what an island lacks: too few of what it must have, or some of it where nobody gets to on foot; a door that cannot be walked to; a shore no boat can land on."""
    w = s.w
    for i, k, x, z, v in getattr(s, 'marks', []): w.v['marks'].append({'k': k, 'x': round(x, 2), 'z': round(z, 2), 'l': float(i.i), 'v': v})
    for i in w.isles:
        for x, z in i.info.pop('stones', []): w.v['marks'].append({'k': 'runestone', 'x': round(x, 2), 'z': round(z, 2), 'l': float(i.i), 'v': 0.})
    for n in sorted(s.where):
        if n < 2: continue
        i = w.isles[n]
        go, shore = on_foot(i)
        if shore < 14: s.lacks.append(f'island {n}: {shore} m of beach')
        L = [(d.get('sp') if d['k'] == 'tree' else d['k'], d['x'], d['z']) for d in w.grow if int(d['l']) == n]
        for k, many in {**{'flint': 8 if n != 2 else 0}, **NEED.get(n, {})}.items():
            P = np.array([q[1:] for q in L if q[0] == k]).reshape(-1, 2)
            if len(P) < many: s.lacks.append(f'island {n}: {len(P)} {k}'); continue
            if not len(P): continue
            no = [not go[i._win(x, z, 1.7)].any() for x, z in P]
            if np.mean(no) > .04: s.lacks.append(f'island {n}: {sum(no)} {k} of {len(P)} cannot be reached')
        if n == 2 and any(q[0] == 'flint' for q in L): s.lacks.append('flint in the hamlet')
    p = next(q for q in w.places if q.i == 3)
    if p.lots:
        many, out = grow.reached(p)
        if out: s.lacks.append(f'{p.name}: {len(out)} doors of {many} cannot be walked to')
        beds = sum(len(q[0].get('beds', [])) for q in p.lots)
        if beds < 9: s.lacks.append(f'{p.name}: {beds} beds')
        for k in ('byre', 'lean'):
            if not any(q[0]['id'] == k for q in p.lots): s.lacks.append(f'{p.name}: no {k}')
        if not any(t[0] == 'loom' for q in p.lots for t in q[0]['things']): s.lacks.append(f'{p.name}: no loom')


def on_foot(i):
    """Where one gets to on foot from any beach a boat lands on, and how many metres of such beach there are."""
    n = max(1, int(round(1 / i.step)))
    stop = np.zeros(i.H.shape, bool)
    for q in i.w.solids:
        if i.x0 < q[0] < i.x1 and i.z0 < q[1] < i.z1 and q[3] > i.y(q[0], q[1]) + .5:
            a = i._win(q[0], q[1], q[2] + .4)
            stop[a] |= np.hypot(i.x[a] - q[0], i.z[a] - q[1]) < q[2] + .35
    H = blur(i.H, 1)
    gz, gx = np.gradient(H, i.step)
    can = (i.C > .2) & ~stop & (np.hypot(gx, gz) < 1.1)
    land = (i.C > .5) & (i.C < 2) & (i.H < 1.1) & (far_from(i.H < -.75, 12 / i.step) * i.step < 9)      # low, and water under a keel not far out
    go = can & land
    shore = int(land.sum() * i.step ** 2 / 1.5)
    while True:
        m = go.copy()
        m[1:] |= go[:-1]; m[:-1] |= go[1:]; m[:, 1:] |= go[:, :-1]; m[:, :-1] |= go[:, 1:]
        m &= can
        if m.sum() == go.sum(): return go, shore
        go = m

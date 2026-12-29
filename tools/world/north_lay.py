"""Lays the north in the game out of its plan (north.py the land, north_town.py the town), with the maker of waters (water.py): python tools/world/north_lay.py [C:/folder/picture from above]
What the town is made of is in assets/models/cold_buildings.json (Clarence's pieces)."""
import gzip, os, sys
from water import *
import north, north_hall, north_town as town
from north_town import at, LANES, EDGE, WAYS, MARKET



G = lambda n: [(('rock_1', 'rock_2', 'rock_3', 'rock_4', 'rock_5', 'rock_6'), 'stone', 1.0, 26 * n), (('boulder_1', 'boulder_2', 'boulder_3', 'boulder_4', 'boulder_5', 'boulder_6'), 'stone', 1.6, 14 * n), (('looseStone',), 'near', .6, 12),
               (tuple(f'rockFormation_{i}' for i in range(1, 7)), 'big', 3.0, 5 * n), (('driftwood',), 'beach', 1.6, 1.5), (('kelpHeap',), 'beach', 1.6, 1.)]
buildings.MIX.update({                                                # what grows up here: spruce and nearly nothing else in the woods; crooked dwarf birch, juniper and a lone spruce on the high ground
    'spruce': [(('pine_1', 'pine_2', 'pine_3'), 'tree', 2.6, 165), (('birch_1', 'birch_2', 'birch_3'), 'edge', 2.1, 3), (('fallenTree_1',), 'tree', 2.6, 1.2), (('branch',), 'tree', .6, 22), (('juniper_1', 'juniper_2', 'juniper_3'), 'edge', 1.3, 10)] + G(1),
    'cold': [(('pine_1', 'pine_2', 'pine_3'), 'needle', 3.2, 15), (('dwarfBirch_1', 'dwarfBirch_2'), 'heath', 1.2, 60), (('juniper_1', 'juniper_2', 'juniper_3'), 'heath', 1.3, 16), (('branch',), 'tree', .6, 8)] + G(1.2),
    'bare': [(('dwarfBirch_1', 'dwarfBirch_2'), 'heath', 1.2, 10)] + G(1.5)})


def lane(n, long, tall=1., wide=1.):
    """A piece of the roof over a lane, made so much longer than it is, so much higher and wider."""
    B = w.building(n)
    if tall != 1. or wide != 1.:
        B = {**B, 'things': [[r[0], *(np.array(r[1:4]) * (wide if i == 0 else 1.)), *(np.array(r[4:7]) * (tall if i == 0 else 1.)), *r[7:10], r[10] * wide, r[11] * tall, *r[12:]] for i, r in enumerate(B['things'])]}
        B['walls'] = [[r[0] * wide, r[1], r[2] * wide, *r[3:]] for r in B['walls']]
        B['solids'] = [[r[0] * wide, *r[1:]] for r in B['solids']]
        for key in ('lamps', 'seats', 'panes'): B[key] = [{**r, 'x': r['x'] * wide, 'y': r['y'] * tall} for r in B[key]]
        B['rooms'] = [{**r, 'x0': r['x0'] * wide, 'x1': r['x1'] * wide} for r in B['rooms']]
    if abs(long - 1) < .02: return B
    q = {**B, 'things': [[r[0], *r[1:7], *(np.array(r[7:10]) * (long if i == 0 else 1.)), *r[10:12], r[12] * long, *r[13:]] for i, r in enumerate(B['things'])]}
    q['walls'] = [[r[0], r[1] * long, r[2], r[3] * long, *r[4:]] for r in B['walls']]
    q['solids'] = [[r[0], r[1] * long, *r[2:]] for r in B['solids']]
    for key in ('lamps', 'seats', 'panes'): q[key] = [{**r, 'z': r['z'] * long} for r in B[key]]
    q['rooms'] = [{**r, 'z0': r['z0'] * long, 'z1': r['z1'] * long} for r in B['rooms']]
    return q


w = Water('north', seed=11, way=[0, -1], next={'south': 'home'}, season='winter', sun=.12, sun_turn=35., deep=[.62, .80], fair=0., smoke=.42, blue=.9, warm=0., snow=1., sea_ice=False, wind=.55, fells=40., region='north',
          weather={'winter': [['clear', .30], ['fair', .22], ['grey', .10], ['snow', .38]]}, packs=[0], beasts={'deer': [[0, 16]]})      # reindeer on the heath and the snow; wolves hunt by night on Kaldey, and nowhere near the town (ch1.gd)
k = w.island('kaldey', 'big', north.OUT, ragged=0., rough=0.)
K = north.kaldey(k.x, k.z)
k.H, k.C = K['H'], K['C']
for x, z, r, y in north.LAKES:
    k.lakes.append(dict(x=x, z=z, r=r, y=y))
    k.busy |= np.hypot(k.x - x, k.z - z) < r

p = k.place('skuggaby', 'town', 10., -40., r=100., trod=.9)
p.focus = at(LANES['B'][0], MARKET[1])

# ---- the houses, each on ground that is there already
for n, x, z, a, y, name in town.houses(): p.house(n, float(x), float(z), float(np.degrees(a)), y=y, edge=.6 if y else 3., **({'name': name} if name else {}))
# ---- the roofs over the lanes, the boards under them
tall = 1.
for i, (n, x, z, a, y, long) in enumerate(town.lanes()):
    if i % 3 == 0: tall = float(w.rng.choice([.95, 1., 1.05, 1.11]))      # built by many hands over many winters: the roofs go up and down along a lane
    k.lots.append((lane(n, float(long), tall if n[-1] in '123' else 1.), float(x), float(z), round(float(y), 3), float(a), None, {}))
T, Tm = K['town'], K['town'] > 0
k.busy |= Tm


def board(n, x, z, a, y, long=1.):
    """A stretch of boards, four metres of them, and what bears him on it."""
    w.row(n, (np.cos(a), 0, -np.sin(a), 0, 1, 0, np.sin(a) * long, 0, np.cos(a) * long), (x, y - .03, z))
    w.slabs.append({'x0': x - 2.6, 'x1': x + 2.6, 'z0': z - 2. * long, 'z1': z + 2. * long, 'y': round(y + .10, 3), 'a': float(a)})


for n, x, z, a, y, long in town.lanes(bare=True):
    if n == 'cold_market': w.row('cold_way_market', yaw_row(a), (x, y - .01, z)); continue
    if n[-1] in '123' and not any(abs((np.degrees(a) - t + 180) % 360 - 180) < .5 for _, _, t in WAYS): board(f'cold_way_{1 + int(w.rng.integers(2))}', x, z, a, y, long)
    elif n[-1] not in '123' and 'mouth' not in n: board('cold_way_1', x, z, float(a), y, 2.)


def steps(th, r0, y0, r1, y1, wide=4.6):
    """Broad steps of stone up from (r0, y0) to (r1, y1), each in three pieces, and an even slope over them for his feet."""
    n = max(2, int(round((y1 - y0) / .22)))
    a = np.radians(th)
    u, v = np.array([np.cos(a), -np.sin(a)]), np.array([np.sin(a), np.cos(a)])
    for i in range(n):
        r, h = r0 + (r1 - r0) * (i + .5) / n, y0 + (y1 - y0) * (i + 1) / n
        c, deep = np.array(at(r, th)), (r0 - r1) / n
        for j in range(3):
            q = c + u * ((j - 1) * wide / 3 + w.rng.uniform(-.05, .05)) + v * w.rng.uniform(-.03, .03)
            s, t = wide / 6 * w.rng.uniform(.97, 1.04), deep * w.rng.uniform(.62, .70)
            w.row(f'bFound_{w.rng.integers(1, 4)}', (u[0] * s, 0, u[1] * s, 0, .5, 0, v[0] * t, 0, v[1] * t), (q[0], h + .015 + w.rng.uniform(-.015, .015), q[1]), [.80 + .12 * w.rng.random()] * 3)
    m = np.array(at((r0 + r1) / 2, th))
    L = r0 - r1
    w.slabs.append({'x0': m[0] - wide / 2, 'x1': m[0] + wide / 2, 'z0': m[1] - L / 2, 'z1': m[1] + L / 2, 'y': round(y1, 3), 'to': round(y0 + .1, 3), 'a': float(a)})
    k.busy |= deep_in(k.x, k.z, Box(*m, wide + 1, L + 1, th), 4.) > 0


for a, b, th in WAYS: steps(th, *town.ends_of(a, b))
steps(0., town.HALL[0] + 6., LANES['A'][1], town.HALL[0] + 1.6, town.HALL[1] + .02, 8.)


# ---- where a terrace ends: stone laid against the rock, and a rail along the lane over it
def edge(n):
    """The outer edge of a lane's terrace as points a metre apart, the market's bulge with it: x, z, th."""
    R = LANES[n][0]
    a, b = town.ENDS[n]
    out = []
    for th in np.arange(a - .4, b + .4, .5):
        r = R + 4.05 + float(town.lip(n, th)[0])
        if n == MARKET[0]:
            d = np.radians(th - MARKET[1])
            s = R * np.sin(d)
            if abs(s) < 11.7: r = max(r, R * np.cos(d) + np.sqrt(11.7 ** 2 - s ** 2))
        out.append((*at(r, th), th, r))
    return np.array(out)


def face(L, below, y, down_th, n):
    P = run([tuple(q[:2]) for q in L], False, 2.)
    for a, b in zip(P, P[1:]):
        m, long = (a + b) / 2, float(np.linalg.norm(b - a))
        u = (b - a) / long
        v = np.array([-u[1], u[0]])
        if v @ (m - np.array(town.C0)) < 0: v = -v
        r, th = town.polar(*m)
        if any(abs(r * np.sin(np.radians(th - t))) < 3.0 for t in down_th): continue      # the steps come up here
        _, down, bare = town.lip(n, th)
        top = y - float(down)
        foot = float(k.y(*(m + v * 1.3))) - .4
        if bare:                                                           # the rock itself, great stones lying on it
            if w.rng.random() < .62: k.put(f'boulder_{w.rng.integers(1, 7)}', *(m + v * w.rng.uniform(.6, 1.9)), float(w.rng.uniform(0, 360)), float(w.rng.uniform(1.2, 2.1)))
            continue
        if n == 'C' and w.rng.random() < .13: k.put(f'boulder_{w.rng.integers(1, 7)}', *(m + v * w.rng.uniform(1.6, 2.6)), float(w.rng.uniform(0, 360)), float(w.rng.uniform(.8, 1.5)))
        h, c = top + .10, 0
        while h > foot:
            q = m + v * (.12 + .17 * c + w.rng.uniform(-.04, .04))           # it leans in as it rises, as such walls do: upright, the snow stood in teeth through it (the ground is drawn in squares a metre wide)
            f = 1. if w.rng.random() < .5 else -1.
            w.row(f'bStoneW_{w.rng.integers(1, 4)}', (u[0] * f * long / 2 * 1.02, 0, u[1] * f * long / 2 * 1.02, 0, 1.12, 0, -v[0] * 1.5 * f, 0, -v[1] * 1.5 * f), (q[0], h - 1.0, q[1]), [.62 + .16 * w.rng.random()] * 3)
            h -= 1.0
            c += 1
        o = v * (.35 + .17 * max(0, c - 2))
        w.walls.append([*np.round((*(a + o), *(b + o)), 3), .28, round(top - .05, 3), round(foot - 1, 3), 0.])


for n, under in (('C', 'L'), ('B', 'C'), ('A', 'B')):
    down_th = [t for a, b, t in WAYS if b == n]
    face(edge(n), under, LANES[n][1], down_th, n)
    R, y = LANES[n]
for n, x, z, a, y, long in town.lanes(bare=True):                     # the rail, or here and there a wall against the wind, on the lane's open side
    if n[-1] not in '123' or any(abs((np.degrees(a) - t + 180) % 360 - 180) < .5 for _, _, t in WAYS): continue
    o = np.array([np.sin(a - np.pi / 2), np.cos(a - np.pi / 2)]) * 2.45
    B = lane('cold_lane_side' if w.rng.random() < .16 else 'cold_lane_rail', long)
    k.lots.append((B, x + o[0], z + o[1], y, float(a), None, {}))

# ---- the landing: jetties, boats, what lies about where people fish and mend and burn wood all winter
k.dig(Box(7.4, 7.5, 6.6, 21, 0), -1.7, 3.)                                   # his berth: the whole west side of the long jetty lies free, deep and broad enough for a knarr (15.2 by 4.8 m, 0.8 deep; Wayne, QA: both sides were taken, he ran her up the beach)
p.jetty(12, -3, 0, 17, boats=[('small', 1, 7)])
p.jetty(44, 14, 335, 13, boats=[('small', -1, 8)])
p.jetty(-33, 17, 40, 13, boats=[('small', 1, 8), ('big', -1, 9)])
w.wake(11, -8, 180)
for x, z, a, big, many in town.NAUSTS:                                           # a boat drawn up under each, its stem to the water
    y, r = k.level(Box(x, z, 7 * big, 3 + 4 * many, a), edge=3), np.radians(a)
    for j, n in enumerate(('cold_lane_mouth', 'cold_lane_2', 'cold_lane_1', 'cold_lane_3')[:many + 1]):
        d = 2. * many + .6 if j == 0 else 2. * many - 2. - 4 * (j - 1)
        k.lots.append((lane(n, 1., big, big), x + np.sin(r) * d, z + np.cos(r) * d, round(y, 3), float(r), None, {}))
        for side in (-1, 1) if j else ():
            q = lane('cold_lane_side', 1., big)
            k.lots.append((q, x + np.sin(r) * d + side * 2.45 * big * np.cos(r), z + np.cos(r) * d - side * 2.45 * big * np.sin(r), round(y, 3), float(r), None, {}))
    p.put('beachedBoat', x + np.sin(r) * 1.2, z + np.cos(r) * 1.2, a + 90).put('barrel', x - 1.7, z - 4.6).put('netTangle', x + 1.5, z - 4.4).put('oar', x + 1.9, z + 2, a, y=y + .1)
    k.busy |= deep_in(k.x, k.z, Box(x, z, 9, 16, a), 4.) > 0


def lamp(x, z, turn=0.):
    """A lantern on a post: where a way comes in, at the jetty, by the hall's door (Colin, AD: every light has a source)."""
    y = k.y(x, z)
    w.row('bPost_1', yaw_row(np.radians(turn), .55), (x, y - .10, z), [.72, .62, .55])
    a = np.radians(turn)
    q = (x + .30 * np.sin(a), y + 1.52, z + .30 * np.cos(a))
    w.row('lanternWall', yaw_row(a, 1.), q)                                    # its flame and its light come by themselves (village.gd, lights.gd)
    k.busy |= np.hypot(k.x - x, k.z - z) < 1.2


LAND = [('fishRack', -20, 2, 95), ('fishRack', -23.6, 4.6, 100), ('dryingRack', 27, 3, 70), ('netRack', 4.6, -4.6, 10), ('woodshed', 63, -19, 300), ('woodpile', -56, -18, 70), ('woodpile', 72, 12, 300), ('butcherTable', 34, -5, 20),
        ('hideFrame', 82.6, 13, 290), ('hideFrame', 81, 17, 280), ('workbench', -23, -9.6, 0), ('barrel', 16.2, -4.6, 0), ('barrel2', 17.3, -4.1, 40), ('crate', 15.4, -6.1, 15), ('sackPile', 17.6, -6.0, 80), ('choppingBlock', 62, -14.6, 0),
        ('firewood', 60.4, -13.4, 70), ('cart', 74, -26, 250), ('copperOre', 87.4, -29.6, 0), ('barrel', 93.6, -30, 0), ('brineTub', -19, 7.4, 0), ('basket', -21.5, 7.6, 30)]
for n, x, z, t in LAND: p.put(n, x, z, t)
for x, z, t in ((9.7, -5.0, 180), (-55.5, -29.5, 60), (81.5, -27, 300), (4.2, -58.5, 0), (15.8, -58.5, 0), (42, 10.5, 150), (-31, 13.5, 220), (-70, 0, 90)): lamp(x, z, t)
mx, mz = at(LANES['B'][0], MARKET[1])
p.put('campfire_base', mx, mz, size=1.05, y=LANES['B'][1] + .06)
p.put('stall_1', -1.3, -16.95, 175.7, y=LANES['C'][1] + .06)                # Oddny's stall over against her door, its back to the rail; beside it a piece of floor is left free for what she sells (mark oddny.floor)
w.mark('oddny.floor', 2.3, -17.1, 0)
p.sound('harbour', 12, 2, 34).sound('skuggaby', mx, mz, 40).sound('smithy', 90, -36, 22).sound('fjord', 20, 70, 60).sound('snowfield', 262, -110, 90)

# ---- who lives here: those the lore names, each in his house, and some more so that the lanes are not empty (LORE? their names)
for who, home in (('grima', 'hall'), ('olvir', 'olvir'), ('snaefrid', 'snaefrid'), ('skeggi', 'skeggi'), ('bard', 'bard'), ('ulfhild', 'ulfhild'), ('bergljot', 'cookhouse'), ('asgerd', 'asgerd'), ('eilif', 'eilif'), ('oddny', 'oddny')): p.folk(who, home=home)
U = lambda x, z, a: [north_hall.AT[0] + x, north_hall.AT[2] + z, a]      # the tussar, in the Warm Hall by the fire: Grastein in the old one's seat, Stokk on his log, Mosa at her pot, Kvist to and fro between what is his
p.folk('grastein', troll='grastein', at=U(-4.12, 30.98, 1.66), sits=True).folk('stokk', troll='stokk', at=U(1.4, 25.6, .05), sits=True).folk('mosa', troll='mosa', at=U(-1.6, 36.4, 3.14), does='tend')
p.folk('kvist', troll='kvist', beat=[U(5.6, 35.4, 3.9), U(3.4, 36.6, 3.4), U(-4.6, 37.6, 2.2)], pace=1.1)
for name, calling, woman in (('Torgrim', 'fisher', False), ('Alfhild', 'weaver', True), ('Ketil', 'woodcutter', False), ('Yrsa', 'fisher', True), ('Hallbjorn', 'elder', False), ('Signy', 'weaver', True), ('Orm the Quiet', 'farmer', False), ('Dagny', 'farmer', True)): p.folk(name, calling, woman)

for L in ([(54, -67), (62, -71.5), (72, -71), (82, -67), (88, -57), (91.5, -45), (88, -30)], [(-36, -66.5), (-46, -64), (-55, -52), (-59, -41), (-56, -33)]): k.path(L, 2.)       # along the houses up on the slopes
for x, z, s_ in ((-14.5, -76, 1.), (34.5, -75, 1.1), (42, -83, .9), (-24, -79, 1.15), (-31, -10, .8), (25, -12.5, .75), (66, -88, 1.), (92, -70, 1.1), (-57, -66, 1.), (-66, -24, .9), (60, -30, .8), (99, -22, 1.)): k.put(f'pine_{w.rng.integers(1, 4)}', x, z, float(w.rng.uniform(0, 360)), s_)
p.put('campfire_base', -27, 8.5).put('logSeat', -28.8, 9.6, 60).put('logSeat', -25.4, 9.9, 300).put('logSeat', -27, 6.4, 0)       # where those sit who mend nets

# ---- the ways out of it
for n, L in K['ways'].items(): k.roads.append((L, 2.4, 'earth', .8)); k.busy |= near_line(k.x, k.z, L, 4.)[0] < 1.6
for n, x, z, near in (('hetta', *north.TOP[:2], 40.), ('rimfonn', 262, -120, 95.), ('skuggafjord', 40, 190, 70.)): w.mark(n, x, z, near)


def cairns(L, gap, side=2.3):
    """Small cairns beside a way, so that it is found in snow (Colin, AD's board: a way up, cairn by cairn)."""
    P = np.array(run([tuple(q[:2]) for q in L], False, gap))
    fine = np.array(run([tuple(q[:2]) for q in L], False, .5))
    for i, q in enumerate(P[1:-1]):
        u = P[i + 2] - P[i]
        u = u / np.linalg.norm(u)
        s = side if i % 2 else -side
        spot = [(q[0] - u[1] * t, q[1] + u[0] * t) for t in (s, -s)]
        spot = [p for p in spot if min(np.hypot(p[0] - v[0], p[1] - v[1]) for v in fine) > side * .85]
        if not spot: continue                                                # inside a bend it would stand in the way itself
        x, z = spot[0]
        if np.hypot(x - 10, z + 45) < 105: continue                          # not in the town: nobody looks for the way there, and folk walked into them
        k.put(f'cairn_{1 + i % 2}', float(x), float(z), float(w.rng.uniform(0, 360)), float(w.rng.uniform(.55, .8)))


for L in K['ways'].values(): cairns(L, 15.)

# ---- Rimfonn: poles over the snow to the hut, a red rag on each; the hut; bare rock standing out of it; the place where the hill lies is left alone
k.snow(70)
def pole(isle, x, z, a, high=2.4):
    """A pole in the snow with a red rag tied to it."""
    y, k_ = isle.y(x, z), (high + .5) / 2.8
    w.row('bPost_1', [.42 * np.cos(a), 0, -.42 * np.sin(a), .03, k_, .02, .42 * np.sin(a), 0, .42 * np.cos(a)], (x, y - .5, z), [.62, .50, .42])
    for l, u, t in ((.30, .17, 0.), (.21, .15, .10)):                           # two strips of cloth, a frayed board's shape turned upside down and pressed flat
        w.row(f'hRag_{1 + int(w.rng.integers(3))}', [-1.3 * np.cos(a + t), 0, 1.3 * np.sin(a + t), .10, -l, .04, .35 * np.sin(a + t), 0, .35 * np.cos(a + t)], (x + u * np.cos(a) + .03 * k_, y + high - .15, z - u * np.sin(a) + .02 * k_ + t * .2), [2.3, .46, .38])
for x, z in run(north.POLES, False, 11.): pole(k, x, z, w.rng.uniform(0, 6.28))
hx, hz = north.HUT
h = k.place('hut', 'post', hx, hz, r=22, trod=.4)          # Snaefrid's Hut: she sets the poles that lead there (Lorne, LD)
h.house('cold_rockhouse', hx, hz, 215, edge=5, name='hut')
h.put('woodpile', hx - 6, hz - 1, 120).put('cairn_1', hx + 6, hz + 5)
lamp(hx - 3.5, hz + 6.5, 215)
for x, z, s in ((196, -186, 1.2), (330, -210, 1.5), (356, -110, 1.3), (214, -58, 1.1), (308, -50, 1.4), (240, -196, .9)):
    if np.hypot(x - hx, z - hz) > 16: k.put(f'rockFormation_{w.rng.integers(1, 7)}', x, z, float(w.rng.uniform(0, 360)), s)

w.mark('thurs', *north.HILL, 0)                                              # where the hill lies by day. How near: 0, or a mark by itself would count him as seen (ch2.gd), and he must be met awake

# ---- what grows: dark spruce along the fjord and round the lakes, dwarf birch and heath on the high ground, nothing on Rimfonn
k.paint('heath', lambda x, z: ss(20, 34, k._at(k.H, x, z)) * .8)
k.wood([(-70, 40), (-44, 70), (-52, 130), (-20, 180), (0, 260), (-60, 280), (-150, 230), (-190, 170), (-110, 110), (-96, 50)], 'spruce', 1.5)
k.wood([(80, 60), (60, 110), (90, 170), (130, 220), (190, 210), (230, 150), (180, 60), (130, 30)], 'spruce', 1.4)
k.wood([(-240, -90), (-160, -110), (-110, -60), (-130, 10), (-230, 0)], 'spruce', .9)
k.wild('cold', .5)
k.clear(north.FIELD, True)
k.clear((0, -20, 60))

# ---- the small islands
o = w.island('kobbey', 'small', [(-392, 470), (-352, 446), (-300, 452), (-268, 484), (-282, 520), (-330, 536), (-380, 518)], rough=1.2, ragged=7, rise=((0, 9, 24, 60), (0, 1.2, 2.2, 3.)))
o.hill(-326, 488, 7, 46)
o.level((-287.5, 498, 6.5), 2.1, edge=6)
o.level((-277.6, 498.4, 4.2), 1.25, edge=4)
o.snow(1.2, 2)
o.wild('bare', .5)
o.clear((-284, 498, 12), True)
# the one thing on it: a sealers' camp under the ribs of a whale, left as such huts are left up here, wood stacked and the chest open to whoever comes next (LORE? the words are mine). On the shore toward the fjord's mouth, seals on the skerry before it
WHALE = (-277.6, 498.4, np.radians(82))
wy = o.y(*WHALE[:2]) - .42                                                    # sunk so far that one walks in under the ribs on the snow, not over her backbone
w.thing('cold_whale_1', WHALE[0], wy, WHALE[1], WHALE[2])
for i in range(8):
    b_ = 1.55 * np.sin((i + 1.1) / 9 * np.pi) ** .6                           # as tools/sculpt/cold_ground.py bends them
    for sg in (-1, 1):
        dx, dz = spun((i - 3.5) * .78 - .06, -sg * b_ * 1.02, WHALE[2])
        w.solids.append([round(WHALE[0] + float(dx), 3), round(WHALE[1] + float(dz), 3), .15, round(wy + (.95 if (i, sg) == (6, 1) else 2.3), 3), -99., 'cold_whale_1', 0.])
for n, x, z, t in (('cold_boat', -291.4, 498.2, 90), ('cold_hiderack', -286.4, 505.0, 12), ('cold_sledge_3', -283.4, 492.4, 40)): o.lots.append((w.building(n), x, z, round(o.y(x, z), 3), float(np.radians(t)), None, {'still': True}))
w.thing('campfire_base', -286.6, o.y(-286.6, 498.4), 498.4, .7)              # burnt out
for n, x, z, t in (('logSeat', -284.9, 499.9, 130), ('logSeat', -286.0, 495.9, 10), ('woodpile', -291.6, 494.2, 90), ('barrel2', -289.6, 494.0, 0), ('chest', -289.2, 502.0, 118), ('oar', -289.0, 496.2, 80), ('netTangle', -281.8, 503.0, 0)): o.put(n, x, z, t)
w.v['chests'].append({'x': -289.2, 'z': 502., 'y': round(o.y(-289.2, 502.), 3), 'a': round(float(np.radians(118)), 3), 'name': 'chest', 'in': {'javelin': 3, 'furGloves': 1, 'rope': 2, 'smokedFish': 4}})      # what one hunts seals with, and what one needs who has lost his way
pole(o, -282.6, 505.6, 1.2, 4.2)                                             # to be seen from the water
w.mark('kobbey', -286.6, 498.4, 17)

v = w.island('vrakey', 'small', [(380, 440), (440, 420), (500, 440), (524, 490), (498, 540), (440, 556), (420, 520), (438, 498), (424, 474), (384, 486)], rough=1., ragged=6, rise=((0, 8, 24, 60), (0, 1.3, 3., 5.)))
v.hill(490, 466, 17, 40).hill(474, 540, 9, 26)
ICE = v.lake(463, 501, 19, deep=2.2)                                        # the head of the cove, where the ice never goes
v.snow(1.4, 2)
v.wild('cold', .4)
w.mark('vrakey', 452, 500, 34)
WRECK = (461., 501.2, np.radians(64))                                       # one of Alfric's three: a knarr, upright in the ice to over her water line, her mast standing, her yard come down
wx, wz, wa = WRECK
lean = np.array(yaw_row(wa)).reshape(3, 3) @ np.array([[1, 0, 0], [0, np.cos(.055), np.sin(.055)], [0, -np.sin(.055), np.cos(.055)]])
heel = np.array([[np.cos(.10), np.sin(.10), 0], [-np.sin(.10), np.cos(.10), 0], [0, 0, 1]])
B = heel @ np.array(yaw_row(wa)).reshape(3, 3)
grey = (.70, .72, .76)
for n in ('ship_knarrHull', 'ship_knarrMast'): w.row(n, list(B.reshape(9)), (wx, ICE - .42, wz), grey)
c, s_ = np.cos(wa), np.sin(wa)
w.row('ship_knarrYard', list((np.array([[np.cos(.32), np.sin(.32), 0], [-np.sin(.32), np.cos(.32), 0], [0, 0, 1]]) @ np.array(yaw_row(wa + .5)).reshape(3, 3)).reshape(9)), (wx + s_ * .6, ICE + 1.75, wz + c * .6), grey)
for t in np.arange(-6., 6.1, 1.5): w.solids.append([round(wx + s_ * t, 3), round(wz + c * t, 3), round(1.75 - .035 * t * t, 3), round(ICE + 1.4, 3), -99., 'ship_knarrHull', 0.])
for x, z, t, n in ((468, 509, 20, 'crate'), (469.5, 510, 60, 'barrel2'), (455, 510.6, 10, 'oar')): v.put(n, x, z, t)
v.put('campfire_base', 476, 511).put('logSeat', 477.7, 512.4, 128).put('firewood', 474.2, 512.6, 30).put('hideFrame', 480.4, 510.2, 300).put('hideFrame', 481, 512.0, 285).put('fishRack', 474, 516, 70).put('bucket', 477.9, 510.2).put('rug', 479.2, 511.4, 300)
w.v['v_fires'].append({'id': f'n{len(w.v["v_fires"])}', 'x': 476., 'y': round(float(v.y(476, 511)) + .1, 3), 'z': 511., 'k': 1., 'size': .9, 'big': True, 'l': float(v.i), 'high': .1})      # where Hrafn sits: a fire, a log, two skins against the wind
# w.about['hrafn'] = [477.6, 512.2, 308.]                                      # x, z, which way he looks (game/src/cold.gd)
w.about['wreck'] = [wx, wz, ICE]

r = w.island('vardey', 'small', [(640, 80), (690, 58), (742, 78), (752, 128), (712, 166), (656, 152), (626, 118)], rough=2.4, ragged=9, rise=((0, 3, 10, 24, 60), (0, 1.6, 6.5, 8.5, 10.)))      # steep out of the sea all round, one way up in the south-west
r.ridge([(660, 134, 16), (676, 118, 25), (692, 112, 31), (712, 100, 26), (734, 92, 17)], 26, rock=.8, ledge=5.)
r.slope((640, 150), (664, 130), 9)
r.level((692, 112, 6), edge=6)
r.snow(9, 4)
r.wild('bare', .35)
r.clear((692, 112, 9), True)
r.put('cairn_2', 692, 112, 0, 1.4)                                           # 1.7 m: he reaches its top stone with his hands, and no pole stands through it (Angus, GD); mark vardey.cairn
for x, z, t, n, k_ in ((733, 126, 70, 'cliff_1', 2.2), (712, 146, 20, 'cliff_2', 2.0), (700, 74, 190, 'cliff_1', 2.1), (660, 92, 250, 'cliff_2', 1.9), (722, 116, 40, 'rockFormation_2', 1.5), (678, 92, 200, 'rockFormation_4', 1.4), (684, 136, 0, 'rockFormation_1', 1.3)): r.put(n, x, z, t, k_)
w.mark('vardey', 692, 112, 24)
w.mark('vardey.cairn', 692, 112, 4)                                         # a rune lies in it: what happens there is Norm's
w.about['skerries'] = [[-244., 518., 15, 1.05, .35], [-420., 458., 23, .95, .10], [-330., 568., 37, 1.1, .22], [262., 478., 58, 1., .4], [-296., 432., 71, .8, 1.2]]      # x, z, what it is drawn from by chance, how large, which way it lies: washed rock, with seals on it (skerry.gd)


# ---- the great shade: over every place, how high the sun begins, for each of forty hours of the day (game/src/cold.gd, inSun in the shaders). The engine's own shadows end 120 metres from the eye
# ---- the Stair: its mouth behind Grima's hall, which stands open to it; the Warm Hall furnished
MOUTH = (10., -88.6)
k.put('caveMouth', *MOUTH, 0, y=town.HALL[1])
w.cave(*MOUTH, 0, 'The Stair')
w.about['cave_high'] = north_hall.AT[1]
w.about['thurs'] = [list(north.HILL), [228, -52], [204, -110], [246, -146], [292, -96], list(north.HILL)]      # where the Hill lies, and his round by night over open snow
w.about['lamps'] = .85                                                    # how much of a lamp's light there is by day
north_hall.furnish(w)
for n, x, z, near in (('stair', 0, 8, 9), ('warmhall', -1.2, 27.6, 11), ('redhall', 36, 61, 11), ('icehall', 65, 88, 12), ('thirdstair', -28.6, 46, 9), ('tussar', -2.6, 30.4, 5)): w.mark(n, north_hall.AT[0] + x, z, near, cave=True)      # warmhall: before a man's log by the great fire; tussar: among Mosa's family

def chairs(w):
    """No chair stands before a door inside: whoever came in ran against it. It is set at another side of its table, turned as it was, or taken away where there is no room."""
    KIN = ('table', 'bench', 'stool', 'chair', 'chest', 'crate', 'barrel', 'basket', 'quern', 'loom', 'bedV', 'strawBed', 'cradle', 'highSeat', 'sack', 'firewood', 'woodpile', 'shelf', 'bucket')
    things = [(k, r) for k, L in w.rows.items() if k.startswith(KIN) for r in L]
    doors = [(d['x'], d['z'], d['y'], np.sin(d.get('a', 0.)), np.cos(d.get('a', 0.))) for d in w.v['v_doors']]

    def lane(x, y, z, far, wide):
        for dx, dz, dy, u, v in doors:
            if abs(y - dy) > 1: continue
            a, b = -((x - dx) * u + (z - dz) * v), (x - dx) * v - (z - dz) * u
            if .1 < a < far and abs(b) < wide: return True
        return False

    def room(x, y, z, edge):
        for r in w.rooms:
            if not -.3 < y - r['y'] < 1: continue
            u, v = spun(x - (r['x0'] + r['x1']) / 2, z - (r['z0'] + r['z1']) / 2, -r.get('a', 0.))
            if abs(u) < (r['x1'] - r['x0']) / 2 - edge and abs(v) < (r['z1'] - r['z0']) / 2 - edge: return True
        return False

    moved = away = 0
    for k, r in things:
        x, y, z = r[9:12]
        if k not in ('chair', 'stool') or not lane(x, y, z, 2.3, .72): continue
        T = [t for n, t in things if n.startswith('table') and np.hypot(t[9] - x, t[11] - z) < 1.7 and abs(t[10] - y) < .5]
        best = None
        if T:
            t = min(T, key=lambda t: np.hypot(t[9] - x, t[11] - z))
            far = np.hypot(x - t[9], z - t[11])
            was = np.arctan2(x - t[9], z - t[11])
            for turn in np.arange(.4, 6., .2):
                for out in (far, far + .15, far + .3):
                    p = (t[9] + np.sin(was + turn) * out, t[11] + np.cos(was + turn) * out)
                    if lane(p[0], y, p[1], 2.4, .8) or not room(p[0], y, p[1], .42): continue
                    if any(q is not r and q is not t and abs(q[10] - y) < .9 and np.hypot(q[9] - p[0], q[11] - p[1]) < .68 for _, q in things): continue
                    if any(abs(q['y'] - y) < 1 and np.hypot(q['x'] - p[0], q['z'] - p[1]) < 1. for q in w.v['v_fires']): continue
                    if any(.05 < q['y'] - y < 1.6 and np.hypot((q['x0'] + q['x1']) / 2 - p[0], (q['z0'] + q['z1']) / 2 - p[1]) < .75 for q in w.slabs): continue
                    n = min(turn, 6.283 - turn) + (out - far)
                    if best is None or n < best[0]: best = (n, p, turn)
        if best is None:
            r[10] = -60.
            away += 1
            continue
        for j in (0, 3, 6): r[j], r[j + 2] = spun(r[j], r[j + 2], best[2])
        r[9], r[11] = best[1]
        moved += 1
    print('chairs out of the way of the door:', moved, 'moved,', away, 'taken away')


def floes(w):
    """Drift ice: loose plates in shallow and sheltered water, thick by the wreck and in the fjord's mouth, a few far up it, none before the landing (game/src/floes.gd). [x, z, which, turn, size]"""
    R = np.random.default_rng(77)
    high = lambda x, z: max((float(l._at(l.H, np.array([x]), np.array([z]))[0]) for l in w.isles if l.x0 + 2 < x < l.x0 + 2 + l.H.shape[1] * l.step - 4 and l.z0 + 2 < z < l.z0 - 2 + l.H.shape[0] * l.step), default=-9.)
    L = []
    for (cx, cz, wide, many) in ((452, 478, 60, 26), (420, 560, 55, 12), (-330, 440, 70, 14), (-240, 545, 60, 9), (120, 330, 70, 16), (0, 330, 60, 12), (60, 420, 110, 18), (45, 180, 60, 9), (30, 110, 40, 5), (640, 190, 60, 10), (-420, 200, 110, 14), (420, 200, 110, 14)):
        n = tries = 0
        mids = [(cx + R.normal() * wide * .6, cz + R.normal() * wide * .6) for _ in range(max(2, many // 5))]      # they lie in flocks, as wind and stream have brought them together
        while n < many and tries < 4000:
            tries += 1
            m = mids[int(R.integers(len(mids)))]
            x, z = m[0] + R.normal() * 11, m[1] + R.normal() * 11
            k = int(R.choice([1, 1, 2, 3, 3, 3]))
            r = (0, 1.9, 3.4, .9)[k]
            if np.hypot(x + 5, z - 14) < 80 or any(high(x + a * (r + 1.6), z + b * (r + 1.6)) > -1.7 for a, b in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1))): continue
            if any(np.hypot(x - q[0], z - q[1]) < r + (0, 1.9, 3.4, .9)[q[2]] + .5 for q in L): continue
            L.append([round(x, 2), round(z, 2), k, round(float(R.uniform(0, 6.28)), 2), round(float(R.uniform(.8, 1.25)), 2)])
            n += 1
    w.about['floes'] = L
    print('floes', len(L))


def thin(w):
    """Not every hearth smokes at the same time: they stood like a row of pillars."""
    w.v['smokes'] = [q for i, q in enumerate(w.v['smokes']) if (i * 7) % 20 < 9 or np.hypot(q['x'] - 10, q['z'] + 40) > 130]


w.last = [thin, floes, chairs]


def shade(cell=4, n=40, rise=5.6, sets=21.):
    """What sky.gd's sun_at does with sun and sun_turn, and the heights of the land it goes behind."""
    m, c = 60, cell
    H = np.pad(np.where(k.H > 0, k.H, 0), m, constant_values=0.)[::c, ::c].astype(np.float32)
    h, b = H.shape
    J, I = np.mgrid[0:h, 0:b].astype(np.float32)

    def look(j, i):
        j0, i0 = np.floor(j).astype(int), np.floor(i).astype(int)
        ok = (j0 >= 0) & (i0 >= 0) & (j0 < h - 1) & (i0 < b - 1)
        A, B, fj, fi = np.clip(j0, 0, h - 2), np.clip(i0, 0, b - 2), j - j0, i - i0
        return np.where(ok, (H[A, B] * (1 - fi) + H[A, B + 1] * fi) * (1 - fj) + (H[A + 1, B] * (1 - fi) + H[A + 1, B + 1] * fi) * fj, -20.)
    out = []
    for t in np.linspace(rise, sets, n):
        a = np.pi * (t - rise) / (sets - rise)
        d = np.array([np.cos(a) * .95, np.sin(a) * .8 * w.about['sun'], -.30 + .85 * np.sin(a)])
        q = np.radians(w.about['sun_turn'])
        x, z = d[0] * np.cos(q) - d[2] * np.sin(q), d[0] * np.sin(q) + d[2] * np.cos(q)
        f = np.hypot(x, z)
        up = max(d[1] / f, .035)
        S, s = np.full(H.shape, -20., np.float32), 1.5
        while s * c * up < 206: S = np.maximum(S, look(J + z / f * s, I + x / f * s) - s * c * up); s += max(1., s * .04)
        out.append(S)
    with gzip.open(os.path.join(TO, w.id, 'fell.bin.gz'), 'wb') as o: o.write(np.array(out, np.float16).tobytes())
    w.about['fell'] = dict(at=[float(k.x[0, 0] - m), float(k.z[0, 0] - m), b * c, h * c], size=[b, h, n], hours=[rise, sets])


if __name__ == '__main__':
    shade()
    w.save(show=sys.argv[1] if len(sys.argv) > 1 else None)
    ways = [['path ' + n, [[round(float(v), 1) for v in q[:2]] for q in run([tuple(q[:2]) for q in L], False, 3.)]] for n, L in K['ways'].items()]
    json.dump(ways, open(os.path.join(TO, 'north', 'ways.json'), 'w'), separators=(',', ':'))      # for him who walks them all (game/tests/qa_north.gd)

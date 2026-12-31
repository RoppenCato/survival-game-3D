"""What the maker of waters (water.py) can set down, in tables: a new house, a new kind of wall, another mix of wood is a new row here and nothing else.

A house that is one shape (or a few) out of game/shapes is a row in BUILDINGS; its door looks south when it is not turned, and all is measured from its middle, x east, z south, y from its floor's ground:
  shape   its name, or a list of (name, x, y, z, turn, size)
  size    (wide, deep) from wall to wall, without the eaves
  floor   how high its own floor lies over the ground; left out, it has trodden earth, which the game lays
  eave, ridge, along     how high its walls and its roof go; along 1: the ridge runs east and west, 0: north and south
  thick   of its walls (.24)
  doors   [(x, z, turn, wide, tall)], each on a wall; turn: which way one goes out by it (0). leaf: the shape of the door itself, or None for an open doorway
  hearths [(x, z)], smoke [(x, y, z)] where it comes out, beds [(x, z, turn)], seats [(x, z, turn)], lamps [(x, y, z)], windows [(x, z)]
  inside  [(name, x, z, turn, size, y)] what stands within; what one works at (WORK) is known by its name
  walls   [(ax, az, bx, bz)] more walls within; solids [(x, z, r, high)] posts; slabs [dict(x0, x1, z0, z1, y, to)] lofts, stairs, benches
  rooms   [(x0, x1, z0, z1)] if it has not one room that fills it; what: whose craft it is (smith, weaver ...); shut: nobody goes in, it has no room
  id      what kind of house it is for the game: longhouse, house, smithy, byre (their doors stand open by day), store, boathouse"""
import numpy as np

SWING = 1.75                 # village.gd: a door's leaf is kept as it stands open
TREES = ('pine_', 'oak_', 'birch_', 'elm_', 'oldPine_')

# the shapes at which somebody works, sits or sleeps: what they are for the game is read off home water's own (water.Stock)
WORK = {'bedV', 'table', 'elmTable', 'bench', 'elmBench', 'chest', 'loom', 'quern', 'chair', 'lanternWall', 'wallHanging_1', 'wallHanging_2', 'wallHanging_3', 'stool', 'rug', 'cradle', 'dryingRack', 'stall_1', 'stall_2',
        'trough', 'haystack_1', 'hayRack', 'shelf', 'foodTable', 'forge', 'workbench', 'well', 'logSeat', 'barrel', 'barrel2', 'crate2'}
# those home water has not, or has without a record: what the game calls it (Folk.WORK), and how wide it is
WORK_TOO = {'choppingBlock': ('choppingBlock', .4), 'stall_1': ('stall', 1.2), 'stall_2': ('stall', 1.2), 'workbench': ('workbench', .8), 'loom': ('loom', .3), 'quern': ('quern', .38), 'scarecrow': ('practice', .5), **{f'city_stall_{k}': ('stall', 1.2) for k in range(1, 9)}}

BUILDINGS = {
    # 'city_house_1': dict(shape='city_house_1', id='house', size=(7, 9), floor=.25, eave=3.1, ridge=7.2, along=0, doors=[(0, 4.5, 0, 1.1, 2.2)], hearths=[(0, 0)], smoke=[(0, 7.4, 0)], beds=[(-2.5, -3.4, 90)]),
}

# A wall in pieces of `long` metres that follow a line. pieces: (names, along, over its top, out, (size x, y, z), turn); course: (names, size, how high a course is, how far out each face lies), laid down to the ground,
# sill: how far under the top the uppermost begins. rail: how high the edge of the walk is within and without, 0 for none. over: what goes over a gate. tower: a row of BUILDINGS for towers.
_stones = ('bStoneW_1', 'bStoneW_2', 'bStoneW_3')
_boards = ('bFloor_1', 'bFloor_2', 'bFloor_3')
WALLS = {
    'stone': dict(long=4., high=5., thick=2.5, sill=.16, course=(_stones, (2., 1.9, 1.9), 1.70, (-.73, .73)), rail=(0, 1.1),
                  pieces=[(_boards, -1., 0., 0., (1., 1., 1.22), 0), (_boards, 1., 0., 0., (1., 1., 1.22), 0), (_stones, 0., .02, 1.02, (2., 1.1, .8), 0)],
                  over=[(_boards, -1., 0., 0., (1., 1., 1.22), 0), (_boards, 1., 0., 0., (1., 1., 1.22), 0), (_stones, 0., .02, 1.02, (2., 1.1, .8), 0), (('hBeam_1',), 0., -.42, -1.0, (1.4, 1.5, 1.5), 0), (('hBeam_1',), 0., -.42, 1.0, (1.4, 1.5, 1.5), 0)]),
    'low': dict(long=2., high=1.1, thick=.55, sill=0., course=(_stones, (1., 1.15, 1.), 1.05, (0.,)), pieces=[]),
}

# The edge of a terrace. least: how high a step must be to be faced; batter: how far each course stands out before the one over it.
FACES = {'stone': dict(shape=_stones, long=2., size=(1., 1.05, 1.1), step=.95, out=.12, lip=.10, batter=.07, least=.45)}

# What grows and lies in a kind of country: (names, where it likes it, metres clear of the others, how many to a hectare)
_ground = [(('rock_1', 'rock_2', 'rock_3', 'rock_4', 'rock_5', 'rock_6'), 'stone', 1.0, 40), (('boulder_1', 'boulder_2', 'boulder_3', 'boulder_4', 'boulder_5', 'boulder_6'), 'stone', 1.6, 18), (('looseStone',), 'near', .6, 13),
           (tuple(f'rockFormation_{i}' for i in range(1, 7)), 'big', 3.0, 6), (('cliff_1', 'cliff_2', 'cliff_3'), 'wall', 2.4, 60), (('driftwood',), 'beach', 1.6, 1.), (('kelpHeap',), 'beach', 1.6, 1.),
           (('flint_1', 'flint_2', 'flint_3'), 'beach', 1.2, .8), (('reeds_1', 'reeds_2', 'reeds_3'), 'reed', .9, 160)]
_low = [(('bush_1', 'bush_2', 'bush_3'), 'open', 1.2, 24), (('berryBush_1', 'berryBush_2', 'berryBush_3'), 'open', 1.3, 10), (('tallGrass_1', 'tallGrass_2', 'tallGrass_3'), 'open', .7, 30), (('wildHerbs_1', 'wildHerbs_2', 'wildHerbs_3'), 'open', .7, 17),
        (('flower_0', 'flower_1', 'flower_2'), 'open', .6, 34), (('branch',), 'tree', .6, 24), (('mushrooms_1', 'mushrooms_2', 'mushrooms_3'), 'tree', .6, 14)]
_fern = lambda n: [(('fern_1', 'fern_2', 'fern_3'), 'fern', .7, n)]
_heath = lambda n: [(('heather_1', 'heather_2', 'heather_3'), 'heath', .8, n), (('juniper_1', 'juniper_2', 'juniper_3'), 'heath', 1.3, n * .3)]
_P, _B, _O, _E = ('pine_1', 'pine_2', 'pine_3'), ('birch_1', 'birch_2', 'birch_3'), ('oak_1', 'oak_2', 'oak_3'), ('elm_1', 'elm_2', 'elm_3')
MIX = {
    'mixed': [(_P, 'needle', 2.8, 58), (_B, 'leaf', 2.1, 48), (_O, 'leaf', 3.1, 24), (('fallenTree_1',), 'tree', 2.6, 1)] + _low + _fern(220) + _heath(38) + _ground,
    'leaf': [(_O, 'tree', 3.2, 62), (_E, 'tree', 3.2, 26), (_B, 'edge', 2.1, 26), (('fallenTree_1',), 'tree', 2.6, 1)] + _low + _fern(230) + _ground,
    'needle': [(_P, 'tree', 2.7, 150), (_B, 'edge', 2.1, 14), (('fallenTree_1',), 'tree', 2.6, 1)] + _low[3:] + _fern(180) + _heath(30) + _ground,
    'birch': [(_B, 'tree', 2.1, 120), (_P, 'needle', 2.8, 12)] + _low + _fern(120) + _heath(50) + _ground,
    'meadow': [(_O, 'tree', 3.4, 4), (_B, 'edge', 2.1, 5), (('flower_0', 'flower_1', 'flower_2'), 'open', .5, 160), (('tallGrass_1', 'tallGrass_2', 'tallGrass_3'), 'open', .6, 120)] + _low[:2] + _ground,
    'heath': [(_B, 'edge', 2.1, 6), (('dwarfBirch_1', 'dwarfBirch_2'), 'heath', 1.2, 50)] + _heath(190) + _low[5:] + _ground,
    'north': [(_P, 'needle', 2.8, 46), (_B, 'leaf', 2.1, 22), (('dwarfBirch_1', 'dwarfBirch_2'), 'heath', 1.2, 34), (('branch',), 'tree', .6, 14)] + _heath(60) + _ground,
    'bare': [(('dwarfBirch_1', 'dwarfBirch_2'), 'heath', 1.2, 10)] + _heath(16) + _ground,
    'ground': _ground,
}


def _spun(x, z, a): return x * np.cos(a) + z * np.sin(a), z * np.cos(a) - x * np.sin(a)
def _row(n, x, y, z, turn=0., s=1., tint=(1, 1, 1)):
    a = np.radians(turn)
    return [n, np.cos(a) * s, 0, -np.sin(a) * s, 0, s, 0, np.sin(a) * s, 0, np.cos(a) * s, x, y, z, *tint, 0.]


def make(q, stock):
    """A row of BUILDINGS as the houses of home water are kept (assets/world/houses.json.gz)."""
    w, d = q['size']
    y0, thick = q.get('floor', 0.), q.get('thick', .24)
    eave, ridge = q.get('eave', 2.9), q.get('ridge', q.get('eave', 2.9) + 2.5)
    o = {k: [] for k in ('things', 'walls', 'solids', 'rooms', 'slabs', 'seats', 'beds', 'lamps', 'shafts', 'smokes', 'fires', 'benches', 'tables', 'chests', 'use')}
    o.update(w=float(w), d=float(d), m=float(q.get('m', 1)), big=float(w * d > 100), what=q.get('what', ''), win=[list(p) for p in q.get('windows', [])], floor='floor' in q, doors=[], roofs=[[0., 0., w + .8, d + .8, 0.]])
    shapes = q['shape'] if isinstance(q['shape'], list) else [(q['shape'], 0, 0, 0)]
    for s in shapes:
        s = tuple(s) + (0., 0., 0., 0., 1.)[len(s) - 1:]
        o['things'].append(_row(s[0], s[1], s[2], s[3], s[4], s[5]))
    wall = lambda ax, az, bx, bz, top=eave, low=-1.: o['walls'].append([ax, az, bx, bz, thick / 2, top, low, 0.])
    doors = [tuple(p) + (0., 0., 0., 1.1, 2.2)[len(p):] for p in q.get('doors', [])]
    for ax, az, bx, bz in ((-w / 2, d / 2, w / 2, d / 2), (-w / 2, -d / 2, w / 2, -d / 2), (-w / 2, -d / 2, -w / 2, d / 2), (w / 2, -d / 2, w / 2, d / 2)):       # its four walls, open where a door is
        along = 'x' if az == bz else 'z'
        lo, hi, at = (ax, bx, az) if along == 'x' else (az, bz, ax)
        gaps = sorted((p[0] if along == 'x' else p[1], p[3]) for p in doors if abs((p[1] if along == 'x' else p[0]) - at) < .6)
        for c, wide in gaps + [(hi + 1e3, 0)]:
            e = min(hi, c - wide / 2)
            if e - lo > .05: wall(*((lo, at, e, at) if along == 'x' else (at, lo, at, e)))
            lo = c + wide / 2
            if lo >= hi: break
    for p in q.get('walls', []): wall(*p)
    leaf = q.get('leaf', 'bLeaf_1')
    for x, z, turn, wide, tall in doors:
        a = np.radians(turn)
        e = dict(x=x, z=z, y=y0, a=float(a), leaf=-1)
        if leaf:
            s = wide / 1.1
            u, v = _spun(-.51 * s, -.03, a)
            b = a + SWING                                              # it stands open in the row; the game shuts it
            e['leaf'] = len(o['things'])
            o['things'].append([leaf, np.cos(b) * s, 0, -np.sin(b) * s, 0, tall / 2.24, 0, np.sin(b), 0, np.cos(b), x + u, y0, z + v, 1, 1, 1, 0.])
        o['doors'].append(e)
    if not q.get('shut'):
        for r in q.get('rooms', [(-w / 2, w / 2, -d / 2, d / 2)]):
            o['rooms'].append(dict(x0=r[0], x1=r[1], z0=r[2], z1=r[3], y=y0 + .02, eave=eave, ridge=ridge, along=float(q.get('along', 0)), loft=None))
        if y0 > 0: o['slabs'].append(dict(x0=-w / 2, x1=w / 2, z0=-d / 2, z1=d / 2, y=y0))
    o['slabs'] += [dict(p) for p in q.get('slabs', [])]
    for x, z in q.get('hearths', []):
        o['things'].append(_row('hearth_base', x, y0, z))
        o['solids'].append([x, z, .38, y0 + .45, -99., len(o['things']) - 1])
        o['fires'].append(dict(x=x, y=y0 + .1, z=z, k=1., size=.62, big=False, high=.34))
        o['shafts'].append(dict(x=x, y=y0 + .1, z=z, top=ridge - .3))
    for x, y, z in q.get('smoke', []): o['smokes'].append(dict(x=x, y=y, z=z))
    for x, z, turn in q.get('beds', []):
        a = float(np.radians(turn))
        if q.get('bed', 'bedV'):
            o['things'].append(_row(q.get('bed', 'bedV'), x, y0 + .02, z, turn))
            o['solids'].append([x, z, .62, y0 + .6, -99., len(o['things']) - 1])
        o['beds'].append(dict(x=x, y=y0 + .1, z=z, a=a))
    for x, z, turn in q.get('seats', []): o['seats'].append(dict(x=x, z=z, a=float(np.radians(turn))))
    for x, y, z in q.get('lamps', []): o['lamps'].append(dict(x=x, y=y, z=z))
    for x, z, r, high in q.get('solids', []): o['solids'].append([x, z, r, high, -99., -1])
    for p in q.get('inside', []):
        n, x, z, turn, s, y = tuple(p) + (0., 0., 0., 0., 1., 0.)[len(p):]
        o['things'].append(_row(n, x, y0 + y + .02, z, turn, s))
        src = stock.kinds.get(n)
        if src and 'solid' in src[0]:
            g = src[0]['solid']
            u, v = _spun(g[0], g[1], np.radians(turn) - src[0]['yaw'])
            o['solids'].append([x + u, z + v, g[2] * s, y0 + y + g[3] * s, -99., len(o['things']) - 1])
        for key, to in (('use', 'use'), ('seats', 'seats')):
            e = stock.use.get((n, key))
            if e:
                u, v = _spun(e['dx'], e['dz'], np.radians(turn))
                o[to].append({**{a: b for a, b in e.items() if a not in ('dx', 'dz', 'da')}, 'x': x + u, 'z': z + v, 'a': float(np.radians(turn) + e['da'])})
    if not o['doors']: o['door'], o['leaf'] = dict(x=0., z=d / 2, y=y0), -1
    return o


# ---------------------------------------------------------------- the kits: houses that come with their own plain data (assets/models/<kit>_buildings.json)

ID = {'hall': 'longhouse', 'longhouse': 'longhouse', 'smithy': 'smithy', 'store': 'store', 'market': 'lane', 'lane': 'lane', 'way': 'lane'}
WHAT = {'smithy': 'smith', 'weaver': 'weaver'}

def kits():
    """Every building of the kits by its name. A kit's file says of each: shapes, size, floor, doors, fires, smokes, shafts, panes, lamps, beds, seats, walls, solids, slabs, things, rooms, roof
    (tools/sculpt/cold_town.py writes them so); all measured from its middle, its first door to the south."""
    import glob, json, os
    here = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../assets/models')
    out = {}
    for f in sorted(glob.glob(here + '/*_buildings.json')): out.update({n: q for n, q in json.load(open(f, encoding='utf8')).items() if q.get('shapes')})      # the city's are written another way (south_kit.py)
    return out


FILLED = ('store', 'byre', 'smithy', 'boathouse', 'lean')      # the villages' own kit has these as shells: what stands in them comes from home water's, which are as large within (homes.py, KEPT)


def filled(w, kind, q, like=None):
    """A store, byre, smithy or boathouse of the villages' own kit with what stands in one of home water's as large, its door in the same place: that by number (like), else each in turn."""
    made, turns = w.__dict__.setdefault('_made', {}), w.__dict__.setdefault('_turns', {})
    door = q['doors'][0]['at']
    L = [n for n, o in enumerate(w.stock.houses) if o['id'] == q['id'] and (o['w'], o['d']) == tuple(q['size'])]
    L = [n for n in L if abs(w.stock.houses[n]['door']['x'] - door[0]) < .3] or L
    if like not in L:
        turns[kind] = turns.get(kind, -1) + 1
        like = L[turns[kind] % len(L)] if L else None
    if (kind, like) in made: return made[kind, like]
    B = made[kind, like] = {**of_kit(kind, q, w.stock), 'n': like if like is not None else 0, 'row': q}
    if like is None: return B
    old = w.stock.houses[like]
    up, hw, hd = q['floor'] - .1, old['w'] / 2 - .1, old['d'] / 2 - .1      # (what stands in the old one stands on trodden earth ten centimetres high)
    within = lambda x, z: abs(x) < hw and abs(z) < hd
    for t in old['things']:
        if t[16] < .5 and within(t[10], t[12]) and (t[0].startswith('bBeam') or not (t[0][0] in 'bh' and t[0][1].isupper())):
            B['things'].append([*t[:11], t[11] + up, *t[12:]])
    B['solids'] += [[*p[:3], p[3] + up, *p[4:5], -1] for p in old['solids'] if within(p[0], p[1])]
    B['walls'] += [[*p[:5], *[v + up for v in p[5:7]], *p[7:]] for p in old['walls'] if max(abs(p[0]), abs(p[2])) < hw - .2 and max(abs(p[1]), abs(p[3])) < hd - .2]
    for k in ('fires', 'smokes', 'shafts', 'benches', 'use', 'chests'): B[k] += [{**p, **({'y': p['y'] + up} if 'y' in p else {})} for p in old.get(k, []) if within(p['x'], p['z'])]
    return B


def of_kit(name, q, stock):
    """A building of a kit as the houses of home water are kept."""
    o = {k: [] for k in ('things', 'walls', 'solids', 'rooms', 'slabs', 'seats', 'beds', 'lamps', 'shafts', 'smokes', 'fires', 'benches', 'tables', 'chests', 'use', 'panes', 'doors', 'roofs')}
    words = name.split('_')[1:]
    w, d = q.get('size') or (1., 1.)
    y0 = q.get('floor') or 0.
    o.update(id=q.get('id') or next((ID[k] for k in words if k in ID), 'house'), what=q.get('what') or next((WHAT[k] for k in words if k in WHAT), ''), w=float(w), d=float(d), m=1., big=float(w * d > 100), floor=y0 > 0, win=[[p['at'][0], p['at'][2]] for p in q.get('panes', [])])
    for n in q['shapes']: o['things'].append(_row(n, 0, 0, 0))
    for p in q.get('doors', []):
        x, y, z = p['at']
        e = dict(x=x, z=z, y=y, a=p['yaw'], leaf=-1)
        if p.get('leaf'):
            long, tall = (stock.box(p['leaf'])[k] for k in (1, 5))
            b, s, high = p['yaw'] + SWING, *(((p['w'] + .06) / long, (p['h'] + .06) / tall) if 'w' in p else (1., 1.))
            e['leaf'] = len(o['things'])
            o['things'].append([p['leaf'], np.cos(b) * s, 0, -np.sin(b) * s, 0, high, 0, np.sin(b), 0, np.cos(b), *p['hinge'], *p.get('tint', (1, 1, 1)), 0.])
        o['doors'].append(e)
    for p in q.get('fires', []):
        x, y, z = p['at']
        o['fires'].append(dict(x=x, y=y, z=z, k=1., size=p['size'], big=False, high=p.get('high', .24), e=p.get('e', 1.5), reach=p.get('reach', 9.5), **({'forge': 1} if 'smithy' in name else {})))
    for k in ('smokes', 'shafts'):
        for p in q.get(k, []): o[k].append(dict(zip(('x', 'y', 'z', 'top'), p)) if isinstance(p, list) else {'x': p['at'][0], 'y': p['at'][1], 'z': p['at'][2], 'top': p.get('top', p['at'][1] + 4)})
    for p in q.get('panes', []): o['panes'].append(dict(x=p['at'][0], y=p['at'][1], z=p['at'][2], a=p['yaw']))
    for p in q.get('lamps', []): o['lamps'].append(dict(x=p['at'][0], y=p['at'][1], z=p['at'][2], **{k: p[k] for k in ('e', 'reach', 'warm', 'under') if k in p}))
    for p in q.get('beds', []): o['beds'].append(dict(x=p['at'][0], y=p['at'][1] - .42, z=p['at'][2], a=p['yaw']))
    for p in q.get('seats', []): o['seats'].append(dict(x=p['at'][0], y=p['at'][1], z=p['at'][2], a=p['yaw']))
    for p in q.get('walls', []): o['walls'].append([*p[:7], 0.])
    for p in q.get('solids', []): o['solids'].append([*p[:4], p[4] if len(p) > 4 else -99., -1])
    o['slabs'] = [{**p, **({'high': True} if p['y'] > y0 + .3 else {})} for p in q.get('slabs', [])]      # lofts, their stairs, benches: he goes up there, those who live there do not
    for r in q.get('rooms', []): o['rooms'].append({**r, 'y': r['y'] + .02, 'along': float(r.get('along', 0)), 'loft': None})
    if y0 > 0 and not any(abs(s['y'] - y0) < .02 for s in o['slabs']): o['slabs'].append(dict(x0=-w / 2 + .2, x1=w / 2 - .2, z0=-d / 2 + .2, z1=d / 2 - .1, y=y0))
    for p in q.get('things', []):
        n, x, y, z, a, s, flat = tuple(p) + (0., 1., 0)[len(p) - 4:]
        o['things'].append(_row(n, x, y, z, np.degrees(a), s))
        if flat: o['things'][-1][4:10] = [np.sin(a) * s, 0, np.cos(a) * s, 0, -s, 0]      # a shield is made lying: on a wall its face looks along a
        for key in ('use', 'seats'):
            e = stock.use.get((n, key))
            if e and not (key == 'seats' and o['seats']):
                u, v = _spun(e['dx'], e['dz'], a)
                o[key].append({**{m: b for m, b in e.items() if m not in ('dx', 'dz', 'da')}, 'x': x + u, 'z': z + v, 'a': a + e['da']})
    o['lit'] = [dict(p) for p in q.get('lit', [])]
    for r in q.get('roofs', []): o['roofs'].append(list(r))
    r = q.get('roof')
    if r: o['roofs'].append([0., (r.get('z0', -r['half']) + r.get('z1', r['half'])) / 2, r['half'] * 2, r.get('z1', r['half']) - r.get('z0', -r['half']), 0.])
    if not o['doors']: o['door'], o['leaf'] = dict(x=0., z=d / 2, y=y0), -1
    return o

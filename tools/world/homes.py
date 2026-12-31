"""The villages' new houses (game/tests/homes_make.gd lays them of the player's own pieces and writes them to assets/models/home_buildings.json) set down in home water, on the lots of the old ones: make.py calls `set_down`, last of all.
    python tools/world/homes.py shapes      puts their shapes among the game's (assets/models/shapes/new.json, then game/shapes); run it after homes_make.gd has written them
In the other waters they are asked for by name, p.house('homes_long1', x, z) (water.py). docs/state/world.md, "The villages' houses"."""
import gzip, json, os, subprocess, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
MODELS = os.path.join(HERE, '../../assets/models')
FROM = os.path.join(HERE, '../../assets/world')

# which old house (its number in assets/world/houses.json.gz, which is its room's number too: indoors.gd) gives way to which new one
LOTS = {
    0: 'house1', 1: 'store1', 2: 'long1', 3: 'store2', 4: 'byre1',                                                              # Brynjasmark
    5: 'long2', 6: 'veranda2', 7: 'store4', 8: 'byre2', 9: 'smithy1', 10: 'loft1', 11: 'store5', 12: 'turf1', 13: 'store3',     # Dagnysnes
    14: 'cross1', 15: 'store2', 16: 'house2', 17: 'store6', 18: 'boathouse1',
    19: 'long3', 20: 'store3',                                                                                                  # Torstensdal
    21: 'long4', 22: 'store5', 23: 'byre2t', 24: 'veranda3', 25: 'store2', 26: 'boathouse1t',                                   # Saltvik
    27: 'veranda1', 28: 'lean1'}                                                                                                # Tangholm
MOVED = [('haystack_1', 490.8, 152.8, 513.8, 135.), ('woodshed', 859.1, 684.9, 859.9, 686.5)]      # what stood against an old house and would stand before the new one's porch: what, where, whither
KEPT = ('store', 'byre', 'smithy', 'boathouse', 'lean')      # what stands in these stays: the new ones are as large within, and the game fills them by their number (indoors.gd)


class Hand:
    """What water.py's _house needs of a water, over home's own data: so a house is set down here by the same lines as everywhere else."""
    def __init__(s, w):
        s.w, s.i = s, 0
        s.rows, s.id = w.rows, 'home'
        s.solids, s.walls, s.rooms, s.slabs, s.roofs, s.v = [], [], [], [], [], {k: [] for k in ('v_doors', 'v_seats', 'v_beds', 'v_things', 'lamps', 'shafts', 'smokes', 'panes', 'lit', 'v_fires', 'benches', 'tables')}

    def row(s, n, basis, at, tint=(1, 1, 1)):
        s.rows.setdefault(n, []).append(np.array([*basis, *at, *tint, 0.], float))
        return len(s.rows[n]) - 1

    def _underpin(s, B, y, at): pass


def floored(l, x0, x1, z0, z1):
    """Under a floor the ground is bare earth and no grass grows up through it (as Land.floored); before it, half a metre of it is trodden."""
    x, z = l.grid_s()
    out = np.hypot(np.maximum(np.maximum(x0 - x, x - x1), 0), np.maximum(np.maximum(z0 - z, z - z1), 0))
    k = np.clip(1.25 - out / .7, 0, 1)[..., None]
    l.S[:] = np.round(l.S * (1 - k) + np.array([255, 0, 0, 0]) * k).astype(np.uint8)
    x, z = l.grid_a()
    l.A[..., 1][(x > x0) & (x < x1) & (z > z0) & (z < z1)] = 255


def grown(l, x0, x1, z0, z1):
    """Where a house stood and the new one does not reach there is grass again, up to a ragged edge: no earth, no shade, nothing that keeps it short."""
    wild = lambda x, z: .35 * (np.sin(x * 2.1 + np.sin(z * 1.7) * 1.3) + np.sin(z * 2.6 + np.sin(x * 1.3) * 1.7)) / 2
    def k(x, z): return np.clip((np.minimum(np.minimum(x - x0, x1 - x), np.minimum(z - z0, z1 - z)) + .30 + wild(x, z)) / .7, 0, 1)
    x, z = l.grid_s()
    l.S[..., 0] = np.round(l.S[..., 0] * (1 - k(x, z))).astype(np.uint8)
    x, z = l.grid_a()
    for c in (0, 1): l.A[..., c] = np.round(l.A[..., c] * (1 - k(x, z))).astype(np.uint8)


def set_down(w, lands):
    import buildings, water
    h = w.home
    old = json.loads(gzip.open(os.path.join(FROM, 'houses.json.gz')).read())
    kit = buildings.kits()
    stock = water.Stock()
    for k, name in LOTS.items():
        name = 'homes_' + name
        if name not in kit: continue
        keep = old[k]['id'] in KEPT
        room = h['rooms'][k]
        lot, was = room['lot'], old[k]
        q = kit[name]
        B = buildings.of_kit(name, q, stock)
        X, Z, y = lot['x'], lot['z'], lot['y']
        hw, hd = was['w'] / 2, was['d'] / 2
        r = q['reach']
        within = lambda x, z, m=.3: abs(x - X) < hw + m and abs(z - Z) < hd + m
        roofed = q['slabs'] + [dict(zip(('x0', 'z0', 'x1', 'z1'), p)) for p in q.get('covers', [])]
        under = lambda x, z: any(X + a['x0'] - .5 < x < X + a['x1'] + .5 and Z + a['z0'] - .5 < z < Z + a['z1'] + .5 for a in roofed)       # on the new house's floors, or under a low roof of its
        inside = lambda x, z: keep and abs(x - X) < hw - .1 and abs(z - Z) < hd - .1
        up = q['floor'] - .1 if keep else 0.                    # how much higher its floor lies than the old one's
        gone = set()
        for t in was['things']:
            at = np.array([X + t[10], y + t[11], Z + t[12]])
            L = w.rows.get(t[0], [])
            if not L: continue
            A = np.array(L)
            d = np.abs(A[:, 9:12] - at)
            i = int(np.argmin(d.sum(1) + A[:, 15] * 9))
            built = t[0][0] in 'bh' and t[0][1].isupper()          # of the house itself; what stood about it stays, if the new one leaves it room
            if d[i].max() > .4 or not (built or within(at[0], at[2], .2) or under(at[0], at[2])): continue
            if not built and inside(at[0], at[2]):
                if up > .05: L[i][10] += up
                continue
            L[i][15] = 1.
            gone.add((t[0], i))
        def left(p, x, z, m=.25): return inside(x, z) or (len(p) > 6 and (p[5], int(p[6])) not in gone) if isinstance(p, list) and len(p) > 6 else not within(x, z, m)
        h['solids'] = [p for p in h['solids'] if left(p, p[0], p[1])]
        h['walls'] = [p for p in h['walls'] if not (within(p[0], p[1]) and within(p[2], p[3])) or inside(p[0], p[1]) and inside(p[2], p[3])]
        h['slabs'] = [p for p in h['slabs'] if not within((p['x0'] + p['x1']) / 2, (p['z0'] + p['z1']) / 2)]
        h['roofs'] = [p for p in h['roofs'] if abs(p[0] - X) + abs(p[1] - Z) > .1]
        for key in ('v_fires', 'shafts', 'smokes', 'v_beds', 'lamps', 'v_seats', 'v_things', 'benches', 'tables', 'chests'): h[key] = [p for p in h[key] if inside(p['x'], p['z']) or not (within(p['x'], p['z'], .6) or under(p['x'], p['z']))]
        h['v_doors'] = [p for p in h['v_doors'] if p['lot']['x'] != X or p['lot']['z'] != Z]
        s = Hand(w)
        s.i = int(room['l'])
        water.Isle._house(s, B, X, Z, y, 0., None, {})
        new = s.rooms[0]['lot']
        lot = {**lot, 'w': new['w'], 'd': new['d'], 'door': new['door'], 'win': new['win'], 'm': 1., 'floor': True}
        lot.pop('earth', None)
        for p in s.rooms + s.v['v_doors']: p['lot'] = lot
        h['rooms'][k] = s.rooms[0]
        h['rooms'] += s.rooms[1:]
        grown(lands[int(room['l'])], X - hw, X + hw, Z - hd, Z + hd)
        for p in s.slabs:
            if p['y'] < y + .6: floored(lands[int(room['l'])], p['x0'], p['x1'], p['z0'], p['z1'])
        h['solids'] += s.solids
        h['walls'] += s.walls
        h['slabs'] += s.slabs
        h['roofs'] += s.roofs
        for key, L in s.v.items():
            if key == 'v_fires': L = [{**p, 'id': 'v%d,%d' % (round(p['x']), round(p['z']))} for p in L]
            h.setdefault(key, []).extend(L)
        print(f'  {name} at {X:.0f}, {Z:.0f} for the old {was["id"]}: {len(gone)} things gone, {len(B["things"])} set down, {len(B["beds"])} beds for {len(was["beds"])}')
    for n, x, z, tx, tz in MOVED:
        for i, r in enumerate(w.rows.get(n, [])):
            if r[15] > .5 or np.hypot(r[9] - x, r[11] - z) > .5: continue
            l = next(l for l in lands.values() if l.x0 < x < l.x0 + l.q['W'] * l.step and l.z0 < z < l.z0 + l.q['H'] * l.step)
            w.move(n, i, tx, r[10] + l.at(l.H, tx, tz) - l.at(l.H, x, z), tz)
            print(f'  {n} at {x:.0f}, {z:.0f} gives the porch room')
    ways_clear(w, kit)


LOOSE = ('beeSkeps', 'fishRack', 'dryingRack', 'netRack', 'flowerBed', 'haystack', 'bench', 'barrel', 'crate', 'basket', 'woodpile', 'choppingBlock', 'logSeat', 'cart')      # what somebody can have put somewhere else


def ways_clear(w, kit):
    """Nobody has a rack of fish across his door (five stores had, since the world was made): what stands before one goes along the wall to the side where there is less in its way, its solid with it."""
    h = w.home
    size = json.load(open(os.path.join(MODELS, 'shapes/new.json'), encoding='utf8'))
    size = {**json.load(open(os.path.join(HERE, '../../game/data/home/shapes.json'), encoding='utf8')), **size}

    def box(n, r):
        (x0, _, z0), (x1, _, z1) = size[n]['box']
        M = np.abs(r[:9].reshape(3, 3))
        return M[0, 0] * (x1 - x0) / 2 + M[2, 0] * (z1 - z0) / 2, M[0, 2] * (x1 - x0) / 2 + M[2, 2] * (z1 - z0) / 2      # half its width and half its depth, as it stands
    stands = [(n, i, L[i]) for n, L in w.rows.items() if n.startswith(LOOSE) and n in size for i in range(len(L)) if L[i][15] < .5]
    for k, name in LOTS.items():
        q, lot = kit.get('homes_' + name), h['rooms'][k]['lot']
        if not q: continue
        X, Z = lot['x'], lot['z']
        near = [t for t in stands if abs(t[2][9] - X) < 16 and abs(t[2][11] - Z) < 14]
        for d in q['doors']:
            if d['at'][1] > 1.5 or abs(np.sin(d['yaw'])) > .1 or np.cos(d['yaw']) < 0: continue      # the ones to the south
            x, z = X + d['at'][0], Z + d['at'][2]
            for n, i, r in sorted(near, key=lambda t: -box(t[0], t[2])[0]):      # the broad ones first
                a, b = box(n, r)
                if not (abs(r[9] - x) < a + .65 and z - .1 < r[11] + b and r[11] - b < z + 1.7 and abs(r[10] - lot['y']) < 1.2) or r[11] < z: continue
                way = []
                for side in (-1, 1, -2, 2, -3, 3):
                    at = x + np.sign(side) * (a + .80 + 1.2 * (abs(side) - 1))
                    zz = max(r[11], z + b + .15)
                    way.append((sum(1 for m, j, o in near if (m, j) != (n, i) and abs(o[9] - at) < a + box(m, o)[0] - .1 and abs(o[11] - zz) < b + box(m, o)[1] - .1), abs(at - r[9]), at, zz))
                _, _, at, zz = min(way)
                for p in h['solids']:
                    if (p[5] == n and int(p[6]) == i) if len(p) > 6 else abs(p[0] - r[9]) + abs(p[1] - r[11]) < .12: p[0], p[1] = p[0] + at - r[9], p[1] + zz - r[11]
                print(f'  {n} stood before the door of {name} at {x:.0f}, {z:.0f}: {at - r[9]:+.1f} m along the wall')
                r[9], r[11] = at, zz


def shapes():
    """The list and the files: what homes_make.gd wrote goes in, what no house uses any more goes out."""
    f, own = os.path.join(MODELS, 'shapes'), json.load(open(os.path.join(MODELS, 'home_shapes.json')))
    lst = os.path.join(f, 'new.json')
    raw = open(lst, encoding='utf8').read()
    new = json.loads(raw)
    mine = lambda n: n.startswith(('home_', 'homes_'))
    old = {n for n in new if mine(n)} - set(own)
    if len(old) > 8: raise SystemExit(f'home_shapes.json lacks {len(old)} houses that are in the game: something went wrong as they were written, and nothing is taken away')
    new = {**{n: q for n, q in new.items() if not mine(n)}, **own}
    json.dump(new, open(lst, 'w', encoding='utf8', newline='\n'), ensure_ascii=False, **(dict(indent=0) if '\n' in raw.strip() else dict(separators=(',', ':'))))
    game = os.path.join(HERE, '../../game')
    for d in (f, os.path.join(game, 'shapes')):
        for n in os.listdir(d):
            if mine(n) and n.split('.')[0] not in own: os.remove(os.path.join(d, n))
    g = os.path.join(game, 'data/home/shapes.json')
    if old:
        L = json.load(open(g, encoding='utf8'))
        for n in old: L.pop(n, None)
        json.dump(L, open(g, 'w', encoding='utf8', newline='\n'), ensure_ascii=False, separators=(',', ':'))
    subprocess.run([sys.executable, os.path.join(HERE, '../shapes.py'), ','.join(own)], check=True, stdout=subprocess.DEVNULL)
    print(len(own), 'shapes of the houses in the list,', len(old), 'old ones gone')


if __name__ == '__main__' and sys.argv[1:] == ['shapes']: shapes()

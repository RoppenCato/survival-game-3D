"""Makes the southern water: Akkerey with the walled city Steinborg, its villages and roads, and the smaller islands round it (Vern, for Angus, GD, 2026-12-29; what Robin asked for and how it hangs together: docs/state/south.md).
    python tools/world/south.py [C:/folder/seen from above]
south_land.py: the land; south_city.py: streets, squares, plots; south_wall.py: walls; south_kit.py: which house is which; water.py lays it out for the game."""
import sys, time, hashlib
import water
from water import *
import south_wares as wares, south_land as land, south_city as city, south_kit as kit, south_wall as rampart, south_town as town, south_country as country, south_raids as raids, yards as farmyards

w = Water('south', seed=1187, name='Eikesund', under='The oak shores', way=[0, 1], next={'north': 'home'}, landfall=[-90, 590, 2.7], warm=.55, haze=.55, wind=.8, smoke=.6, region='south', sea_ice=False,
          weather={'spring': [['clear', .62], ['shower', .33], ['mist', .05]], 'summer': [['clear', .88], ['shower', .10], ['mist', .02]], 'autumn': [['clear', .42], ['overcast', .15], ['rain', .28], ['storm', .05], ['mist', .10]], 'winter': [['clear', .50], ['overcast', .20], ['rain', .20], ['snow', .10]]},
          beasts={'deer': [[0, 5], [4, 2], [5, 3]], 'boar': [[0, 2], [5, 2]]},
          skerries=[[-255, 575, 19, 1, 0.3], [250, 585, 43, 0.9, 0.15], [-800, 10, 61, 1.05, 0.4], [-770, -235, 29, 0.9, 0.05], [-520, -765, 83, 1.1, 0.22], [-110, -605, 47, 0.95, 0.35], [300, -560, 97, 1, 0.1], [660, -545, 13, 1.1, 0.28]])      # low rocks with seals, 150 m off the shore, by the ways to Skarvey, home and Kirkey (Wayne, QA: five minutes of sea with nothing in it); as north_lay.py has them


def island(k, role, step=1.):
    """An island of south_land's, its heights and all (kept in build/ until south_land.py changes: they take a while)."""
    P = np.array([p for S in land.ISLES[k]['strokes'] for p in S])
    a, b = (P[:, :2] - P[:, 2:]).min(0) - 8, (P[:, :2] + P[:, 2:]).max(0) + 8
    was = water.within, water.fbm, water.noise, water.coast            # its land is not made here: that would be a minute for nothing
    water.within = lambda x, z, P: np.zeros(x.shape, bool)
    water.fbm = water.noise = lambda x, z, *o: np.zeros(x.shape)
    water.coast = lambda H, *o: H
    i = w.island(k, role, [(a[0], a[1]), (b[0], a[1]), (b[0], b[1]), (a[0], b[1])], ragged=0., step=step)
    water.within, water.fbm, water.noise, water.coast = was
    at = os.path.join(ROOT, 'build', f"south_{k}_{step}_{hashlib.md5(open(land.__file__, 'rb').read()).hexdigest()[:10]}.npz")
    if os.path.exists(at): i.H, i.C = (v.astype(float) for v in np.load(at).values())
    else:
        i.H, d = land.bare(k, i.x, i.z)
        i.C = np.clip(d, -60, None)
        os.makedirs(os.path.dirname(at), exist_ok=True)
        np.savez_compressed(at, H=i.H.astype(np.float32), C=i.C.astype(np.float32))
    return i


ak = island('akkerey', 'big')

# ---------------------------------------------------------------- the city
g = lambda x, z: float(bil(ak.H, np.array([(x - ak.x0) / ak.step]), np.array([(z - ak.z0) / ak.step]))[0])
G0 = ak.H.copy()
low = blur(G0, 5)
west, east, castle = city.walls(lambda x, z: float(bil(low, np.array([(x - ak.x0) / ak.step]), np.array([(z - ak.z0) / ak.step]))[0]), 'city_castleWall_1' in w.stock.shapes)
kinds = {n: (*np.add(kit.size(n), (.15, .1)), *s) for n, s in city.KINDS.items()}
houses, yards, backs, free, _ = city.lots(west, east, castle, kinds)
wares.open_shops(houses, kinds)
ak.H, pave, firm = city.lay(ak.x, ak.z, ak.H, houses, west, east, castle)
ak.kept = np.maximum(ak.kept, firm * 1.)
masks = {k: (lambda x, z, m=blur(m, .6): bil(m, (np.asarray(x) - ak.x0) / ak.step, (np.asarray(z) - ak.z0) / ak.step)) for k, m in pave.items()}
# where so many people go there is trodden earth beside the paving and round the houses, and grass only where it is steep or out of the way
tread = blur(np.maximum.reduce([pave[k] for k in pave] + [firm * (city.rock_d(ak.x, ak.z) < -14) * 1.]), 2.)
c = city.CHURCH
tread *= ss(.92, 1.08, city.oval(ak.x, ak.z, (c['x'], c['z'], c['a'], c['b'], c['turn']), 2.4))          # the churchyard is grass
for q in backs:
    i = np.abs(ak.x - q['x']) + np.abs(ak.z - q['z']) < 14
    tread[i] *= .3 + .7 * ss(.7, 1.1, city.in_box(ak.x[i], ak.z[i], (q['x'], q['z'], q['w'] / 2, q['d'] / 2, q['a'])))
steep = np.hypot(*np.gradient(ak.H))
masks['tread'] = lambda x, z, m=np.clip(tread * 1.7, 0, 1) * ss(.75, .45, blur(steep, 1)) * city.poly(ak.x, ak.z, city.town(west, east)): bil(m, (np.asarray(x) - ak.x0) / ak.step, (np.asarray(z) - ak.z0) / ak.step)
ak.paint('earth', masks['tread'], 3., .82)
for k in ('earth', 'gravel', 'flags', 'cobble'): ak.paint(k, masks[k], 1.2)
ak.busy |= np.maximum.reduce(list(pave.values())) > .3
for q in west + east: ak.busy |= np.hypot(ak.x - q['x'], ak.z - q['z']) < 6
ak.busy |= land.rock_d(ak.x, ak.z) > -9
inside = city.poly(ak.x, ak.z, city.town(west, east))
ak.clear(lambda x, z: bil(blur(inside * 1., 2), (np.asarray(x) - ak.x0) / ak.step, (np.asarray(z) - ak.z0) / ak.step))
print(f'city: {len(houses)} houses, {len(yards)} yards, {len(west) + len(east)} pieces of wall, {len(castle)} round the castle, its ring closes within', castle[0]['miss'], f'{time.time() - w.t:.0f} s')

quay = ak.place('quay', 'town', 0, 378, r=60, people=False)
lower = ak.place('undergate', 'town', 6, 293, r=70, people=False)
upper = ak.place('overgate', 'town', 14, 163, r=70, people=False)
top = ak.place('silverhall', 'town', 4, 42, r=45, people=False)
for q in houses:
    n = kit.house(w, q['k'], wares=q.get('set'))
    p = lower if q['low'] else upper
    lot = (w.building(n), q['x'], q['z'], round(q['y'] + .02, 3), q['a'], p, {'street': q['street'], 'kit': q['k'], **{k: q[k] for k in ('name', 'set', 'shop', 'was') if q.get(k)}})
    ak.lots.append(lot)
    p.lots.append(lot)

town.church(w, ak, upper)
w._castle = castle
town.castle(w, ak, top)
town.harbour(w, ak, quay)
town.market(w, ak, lower)
town.small(w, ak, lower, upper)
town.edges(w, ak)

# ---------------------------------------------------------------- the country
def way(P):
    """Where the way out of a side gate begins: its place and height, and which way it goes."""
    q = next(q for q in P if q['k'] == 'saddle')
    o = float(np.sin(rampart.yaw(q))), float(np.cos(rampart.yaw(q)))
    return (q['x'] + o[0] * 7, q['z'] + o[1] * 7, q['y']), o


R = country.roads(ak, way(west), way(east))
farms = country.villages(w, ak, R)
raids.torgnes(w, ak)
country.signs(ak)
country.growth(ak)
GROUND = farmyards.kept('south')
for q in farms: farmyards.dress(q, ground=GROUND.get(q.name))                                          # what lies round the houses of the countryside, by rule and seed
ak.by_rule(lambda: None, [(-35.8, 372.9, 1.2)])                       # a boulder stood in the way along the Long Quay: people brushed it as they went by
isles = {k: island(k, r) for k, r in (('skarvey', 'hamlet'), ('lammey', 'farm'), ('kirkey', 'farm'), ('havrey', 'village'), ('vestrey', 'town'))}
later = [f for f in (getattr(raids, k)(w, i) for k, i in isles.items()) if f]      # what is built of the walls' pieces when the ground lies as it will
raids.yards(GROUND)                                                    # and what lies round the houses of the guarded places

grid = np.meshgrid(np.arange(city.BOX[0], city.BOX[2], .5), np.arange(city.BOX[1], city.BOX[3], .5))
room = {r: blur(free * 1., max(1, r * 2)) for r in (.7, .8, 1., 1.2, 1.4, 1.6)}
gone = lambda x, z, r: not bil(room[r], np.array([(x - city.BOX[0]) / .5]), np.array([(z - city.BOX[1]) / .5]))[0] > .93
fences = town.yards(w, ak, yards, lower, upper, gone), town.behind(w, ak, backs, lower, upper)
town.by_doors(ak, lower.lots + upper.lots)
for q in ak.todo:                                                      # what stands there now has no tree over it
    if q[0] == 'set':
        i, j = int((q[2] - city.BOX[0]) / .5), int((q[3] - city.BOX[1]) / .5)
        if 3 < j < free.shape[0] - 3 and 3 < i < free.shape[1] - 3: free[j - 3:j + 4, i - 3:i + 4] = False
town.trees(lower, free, *grid, ak.H)

if __name__ == '__main__':
    w.wake(4, 386, 180)
    town.people(w, quay, lower, upper, top, west, east, castle)
    print('names of the lore\'s left:', town.left())
    stand = ak._stand
    def _stand():
        stand()
        rampart.build(w, ak, west, lower, up=[(-22, 353), (-124, 246)])
        rampart.build(w, ak, east, lower, up=[(22, 353), (128, 242)])
        rampart.build(w, ak, castle, top, up=[(-28, 66)] if castle[0]['k'] == 'cgate' else [])
        for P, gap in fences[0]: town.hurdle(w, ak, P, gap)
        for P in fences[1]: town.hurdle(w, ak, P)
        for x, z, a in town.LINES: w.row(town.any_('city_laundry_1', 'city_laundry_1'), yaw_row(a), (x, ak.y(x, z) + 1.42, z))
        town.paving(w, ak)
        town.fronts(w, ak.lots)
        for q in town.CROSSES: town.cross(w, *q)
        def runs_out(q):
            """Whether a sty's pen, which reaches 4.4 m out before it, would stand out over a slope: one hung three metres over the yard, against the next house."""
            return q[0] == 'city_sty_1' and max(abs(ak.y(q[1] + u, q[2] + v) - ak.y(q[1], q[2])) for u, v in (water.spun(u, v, q[4]) for u in (-1.6, 1.6) for v in (1.2, 4.4))) > .7
        for q in w.__dict__.get('_later', []): kit.piece(w, ak, *(('city_henhouse_1', *q[1:]) if runs_out(q) else q))
        town.shut(w, ak)
        town.clear(w, ak)
        smoke = np.random.default_rng(5)                               # a fire in every house, but not all of them smoke at once
        w.v['smokes'] = [q for q in w.v['smokes'] if smoke.random() < (.2 if abs(q['x']) < 135 and -40 < q['z'] < 372 else .75)]
    ak._stand = _stand
    sunk = {'vestrey': raids.wreck(w, isles['vestrey'], -1236, -262, 172, 62, 1.2, 16, 'alfric2'), 'lammey': raids.wreck(w, isles['lammey'], -738, 330, 90, 205, 1.05, -22, 'alfric3', True)}
    for k, f in [*sunk.items(), *(('vestrey', f) for f in later)]:
        isles[k]._stand = lambda f=f, was=isles[k]._stand: (was(), f())
    show = [a for a in sys.argv[1:] if not a.startswith('--')]
    w.save(show[0] if show else None)
    farmyards.told_game('south', GROUND, [q.name for q in farms] + [G.id.title() for G in raids.ALL if G.id != 'vesterborg'])
    # every way there is, for him who walks them all (game/tests/qa_south.gd)
    ways = [['street ' + k, [[round(float(v), 1) for v in q[:2]] for q in city.street(k)[::3]]] for k in city.STREETS] + [['road ' + k, [[round(float(v), 1) for v in q] for q in water.along(np.array(P, float), 3.)[:, :2]]] for k, P in R.items()]
    for x in town.JETTIES:
        e = 395.2 - 2.5 + 2 * max(3, round(((26 if x else 30) + 2.5) / 2))
        ways += [[f'ashore jetty {x:.0f}', [[x, e - 2], [x, 398], [x, 393], [x, 385]]], [f'ashore net {x:.0f}', [[x, e + 4], [x, e - .5], [x, e - 4]]]]
    g = next(q for q in castle if q['k'] in ('saddle', 'cgate'))
    ways.append(['castle hall', [[g['x'] + 6, g['z'] + 2], [g['x'], g['z']], [16, 50], [4, 51], [-5, 57], [-14, 58], [-14, 51], [-14, 46], [-14, 42.6], [-10.9, 40.6], [-10.9, 21], [-14, 18.4]]])
    ways.append(['castle keep', [[4, 51], [2, 36], [2, 29], [5, 28.6], [7.2, 28.6], [12.4, 28.6], [14, 28.6], [14, 26], [14, 22.4]]])
    ways.append(['castle chapel', [[17, 49.4], [24, 44], [27, 40], [27, 38.4], [27, 36], [27, 31]]])
    for x, z, to in town.LANDINGS: ways.append([f'ashore steps {x:.0f}', [[x + 9, z + 2.5], [x + 5.4, z - .3], [x + 4, z - .75], [x - .6, z - .75], [x - 1.4, z - 3], [x - 1.4, z - 8]]])
    ways += wares.ways([(x, z, a, o) for _, x, z, _, a, _, o in ak.lots if o.get('set')])
    json.dump(ways, open(os.path.join(TO, 'south', 'ways.json'), 'w'), separators=(',', ':'))

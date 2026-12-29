"""Makes the southern water: Akkerey with the walled city Steinborg, its villages and roads, and the smaller islands round it (Vern, for Angus, GD, 2026-12-29; what Robin asked for and how it hangs together: docs/state/south.md).
    python tools/world/south.py [C:/folder/seen from above]
south_land.py: the land; south_city.py: streets, squares, plots; south_wall.py: walls; south_kit.py: which house is which; water.py lays it out for the game."""
import sys, time, hashlib
import water
from water import *
import south_land as land, south_city as city, south_kit as kit, south_wall as rampart

QUICK = '--city' in sys.argv                                           # only the great island's city, for trying things out
w = Water('south', seed=1187, name='Eikesund', under='The oak shores', way=[0, 1], next={'north': 'home'}, warm=.55, wind=.8, region='south')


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
west, east, castle = city.walls(lambda x, z: float(bil(low, np.array([(x - ak.x0) / ak.step]), np.array([(z - ak.z0) / ak.step]))[0]))
kinds = {n: (*np.add(kit.size(n), (.15, .1)), *s) for n, s in city.KINDS.items()}
houses, yards, free, _ = city.lots(west, east, castle, kinds)
ak.H, pave, firm = city.lay(ak.x, ak.z, ak.H, houses, west, east, castle)
ak.kept = np.maximum(ak.kept, firm * 1.)
masks = {k: (lambda x, z, m=blur(m, .6): bil(m, (np.asarray(x) - ak.x0) / ak.step, (np.asarray(z) - ak.z0) / ak.step)) for k, m in pave.items()}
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
    n = kit.house(w, q['k'])
    p = lower if q['low'] else upper
    lot = (w.building(n), q['x'], q['z'], round(q['y'] + .02, 3), q['a'], p, {})
    ak.lots.append(lot)
    p.lots.append(lot)

if __name__ == '__main__':
    w.wake(0, 370, 180)
    ak.wild('meadow', .4)
    save, w0 = w._write if hasattr(w, '_write') else None, None
    stand = ak._stand
    def _stand():
        stand()
        rampart.build(w, ak, west, lower, up=[(-22, 353), (-124, 246), (-112, 220)])
        rampart.build(w, ak, east, lower, up=[(22, 353), (128, 242), (118, 212)])
        rampart.build(w, ak, castle, top, up=[(40, 60), (-30, 40)])
    ak._stand = _stand
    show = [a for a in sys.argv[1:] if not a.startswith('--')]
    w.save(show[0] if show else None)

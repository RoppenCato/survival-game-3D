"""What lies and stands on a quay, by rule (Floyd, 2026-12-31; Angus, GD: "the harbour with stacks of goods, nets, cranes, ships being loaded"). Goods lie together as they were landed, one kind to a stack, with clear stone between the stacks and
before every jetty and landing; what must not get wet lies under a roof on posts or under a sail lashed down. later: the town's own way to set down a piece (south_town.later)."""
import numpy as np
from water import *

# one landing's worth: (shape, along the quay, towards the water, turn)
STACKS = {'wine': [('city_casks_1', 0, 0, 0), ('city_casks_2', 1.75, .3, 20), ('city_jars_1', -1.8, .1, 0)], 'wool': [('city_bales_1', -.2, 0, 4), ('city_bales_2', 1.5, .1, -8), ('city_bales_1', -2.5, .1, 176)],
          'chests': [('city_crates_1', 0, .1, 0), ('crate', 1.6, .1, 14), ('crate2', 1.5, -.75, 80), ('chest', -1.7, .2, -8)], 'corn': [('sackPile', 0, 0, 10), ('sackPile', 1.35, .15, 200), ('grainBin', -1.6, -.1, 0)],
          'fish': [('brineTub', 0, 0, 10), ('barrel2', 1.5, .1, 0), ('barrel2', 2.1, -.5, 60), ('basket', -1.0, .4, 0)], 'jars': [('city_jars_1', 0, 0, 40), ('city_jars_1', 1.7, .1, 190), ('city_cages_1', -1.9, 0, 4)],
          'sail': [('city_covered_1', 0, 0, 0), ('barrel', 1.95, .3, 0), ('barrel2', 2.0, -.45, 30)], 'long': [('city_covered_2', 0, 0, 0), ('crate', 2.35, .1, 10)], 'logs': [('bigLog', 0, -.5, 0), ('bigLog', .2, .35, 181), ('timber', -.4, 1.2, 4), ('timber', .8, 1.25, -5)]}


def stack(later, w, p, what, x, z, turn=0., wide=1.):
    """One stack, its long way across the way it is turned."""
    have = w.stock.shapes
    for n, u, v, t in STACKS[what]:
        if n not in have: continue
        q = spun(u * wide, v, np.radians(turn))
        if n.startswith('city_'): later(w, n, x + q[0], z + q[1], None, np.radians(turn + t), p)
        else: p.put(n, round(float(x + q[0]), 2), round(float(z + q[1]), 2), turn + t)
    p.isle.busy[p.isle._win(x, z, 2.6)] = True


def lodge(later, w, p, whats, x, z, turn=0.):
    """A roof on posts, open to the water, and what is kept dry under it: two stacks along its back."""
    later(w, 'city_quayRoof_1', x, z, None, np.radians(turn), p)
    for k, what in enumerate(whats):
        q = spun((k - (len(whats) - 1) / 2) * 3.7, -.55, np.radians(turn))
        for n, u, v, t in STACKS[what][:2 if len(whats) > 1 else 3]:
            e = spun((u - .8) * .92, v * .5, np.radians(turn))
            if n.startswith('city_'): later(w, n, x + q[0] + e[0], z + q[1] + e[1], None, np.radians(turn + t), p)
            else: p.put(n, round(float(x + q[0] + e[0]), 2), round(float(z + q[1] + e[1]), 2), turn + t)
    p.isle.busy[p.isle._win(x, z, 4.4)] = True


def aboard(p, x, z, side, y, L):
    """What stands on a jetty waiting to be taken aboard, along one edge, so that two men still pass: (shape, metres out, turn)."""
    for n, out, t in L: p.put(n, round(x + side * 1.02, 2), round(z + out, 2), t, y=y)


def boathouses(p, xs, w, r, z0, to=1., kind='boathouse'):
    """Boathouses in a row over the beach, their gables to the water (z grows seaward for to = 1), a boat drawn up before each."""
    l, n = p.isle, 0
    for x in xs:
        z = z0
        while l.y(x, z) > .74 and abs(z - z0) < 34: z += .5 * to
        B = w.building(kind, None)
        for back in (2.6, 3.4, 4.4, 5.6, 7.0):
            m = z - to * (B['d'] / 2 + back)
            if p.free(kind, x, m, 0. if to > 0 else 180., gap=.3, steep=2.6, dry=.5):
                p.house(kind, x, m, (0. if to > 0 else 180.) + float(r.normal(0, 3)), what='fisher')
                off = -np.sign(spun((B.get('doors') or [B['door']])[0]['x'], 0, 0. if to > 0 else np.pi)[0]) * abs(float(r.uniform(-.5, .5)))      # to the other side than the door is on: he goes in past her
                p.put('beachedBoat', x + off, z - to * .4, float(r.uniform(-9, 9)) + (0 if to > 0 else 180))
                n += 1
                break
    return n

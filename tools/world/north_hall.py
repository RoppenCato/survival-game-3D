"""The Warm Hall (Roy, 2026-12-29; laid by north_lay.py): the first hall of the Stair, where Mosa, Stokk, Kvist and Grastein live. Everything in it stands there twice, a troll's and a man's, side by side. All places are the cave's own metres (z in from its mouth);
its floor was taken from the carved cave (assets/world/cave_north_floor.npz: x0, z0, s, h in fiftieths of a metre; written anew when the cave is, see docs/state/north.md)."""
import os
import numpy as np
from water import yaw_row

AT = (2700., 62., 0.)
HERE = os.path.dirname(os.path.abspath(__file__))
F = np.load(os.path.join(HERE, '../../assets/world/cave_north_floor.npz'))
MANS, TROLLS = 1., 1.85          # how large a man's thing is, and a troll's


def floor(x, z):
    u, v = (x - float(F['x0'])) / float(F['s']), (z - float(F['z0'])) / float(F['s'])
    i, j = int(u), int(v)
    a, b, h = u - i, v - j, F['h'].astype(float) / 50
    return (h[j, i] * (1 - a) + h[j, i + 1] * a) * (1 - b) + (h[j + 1, i] * (1 - a) + h[j + 1, i + 1] * a) * b


# what, x, z, turn in degrees, how large, how high over the floor
THINGS = [
    # about the fire: a troll's two logs, a man's two, the old one's seat
    ('logSeat', 1.4, 25.6, 2, TROLLS), ('logSeat', 6.6, 30.6, 92, TROLLS), ('logSeat', -2.2, 27.0, 130, MANS), ('logSeat', 1.2, 33.9, 185, MANS), ('stool', 3.6, 33.8, 20, MANS), ('stool', 4.6, 33.0, 60, MANS),
    ('highSeat', -4.4, 31.0, 95, 1.3), ('bearRug', -3.0, 31.2, 95, 1.5, .02),
    ('firewood', 4.6, 26.8, 40, 1.5), ('cauldron', -1.7, 34.6, 0, TROLLS), ('bucket', -3.0, 34.9, 0, TROLLS), ('bucket', -3.9, 34.3, 50, MANS),
    # the long table by the western wall, and the short one put to its end
    ('table', -10.4, 36.0, 62, TROLLS), ('bench', -11.9, 36.9, 62, TROLLS), ('bench', -9.0, 35.1, 62, TROLLS), ('table', -7.6, 39.6, 62, MANS), ('bench', -8.4, 40.0, 62, MANS), ('stool', -6.6, 39.0, 0, MANS), ('stool', -6.9, 40.4, 0, MANS),
    ('shelf', -13.2, 33.4, 70, TROLLS), ('shelf', -13.6, 30.6, 85, MANS), ('barrel', -11.0, 41.2, 0, TROLLS), ('barrel', -9.3, 42.2, 20, MANS), ('crate', -8.0, 42.8, 15, MANS), ('sackPile', -5.6, 43.8, 0, TROLLS), ('sackPile', -2.8, 44.4, 30, MANS),
    ('quern', -1.0, 43.4, 0, TROLLS), ('cheeses', 1.4, 44.6, 0, TROLLS), ('fishDried', 3.6, 44.2, 10, TROLLS), ('brineTub', 5.6, 43.6, 0, 1.6),
    # where they sleep, under the eastern wall: two great beds, a small one for guests, and Kvist's old cradle, that a calf could lie in
    ('bedV', 13.6, 33.0, 268, TROLLS), ('bedV', 13.4, 28.4, 272, TROLLS), ('bedV', 12.4, 24.6, 290, MANS), ('chest', 11.0, 30.7, 268, TROLLS), ('chest', 10.6, 26.3, 275, MANS), ('cradle', 9.2, 34.6, 300, 2.3), ('toyShip', 7.8, 36.6, 40, 2.2), ('toyShip', 8.7, 37.3, 110, 1.),
    ('bearRug', 10.6, 33.2, 80, 1.6, .02), ('rug', 10.4, 28.6, 88, 2.2, .02), ('rug', 10.0, 24.9, 20, 1., .02), ('stool', 9.0, 31.9, 0, TROLLS), ('stool', 9.2, 26.6, 0, MANS),
    # the mother's loom, the father's wood: laid up by size, for he is tidy
    ('loom', 9.2, 19.6, 218, 1.7), ('basket', 7.2, 18.8, 0, TROLLS), ('basket', 6.4, 19.8, 0, MANS), ('stool', 7.7, 21.4, 0, TROLLS),
    ('woodpile', -9.4, 20.4, 128, 1.7), ('woodpile', -11.8, 22.6, 118, 1.), ('choppingBlock', -7.2, 22.6, 0, TROLLS), ('choppingBlock', -6.0, 21.0, 0, MANS), ('firewood', -6.4, 23.8, 70, 1.3),
    # what they dig: copper in heaps by the way down
    ('copperOre', 8.6, 40.6, 0, 2.6), ('copperOre', 9.9, 41.5, 80, 2.0), ('copperOre', 8.0, 42.2, 200, 1.5), ('copperOre', 10.6, 39.6, 130, 1.3), ('basket', 6.9, 41.0, 0, TROLLS), ('cart', 5.2, 40.4, 235, 1.35), ('maul', 11.2, 38.4, 30, 2.0),
    # by the way in: carved posts, and where wet things are hung
    ('dragonPost', -4.3, 15.4, 0, 1.25), ('dragonPost', 5.2, 15.6, 0, 1.25), ('barrel2', -3.0, 9.2, 0, MANS), ('fishRack', 2.9, 9.6, 90, MANS), ('oar', -3.4, 7.4, 0, MANS),
]
LAMPS = [(-3.4, 11.4, 90, 1.), (3.5, 12.0, 270, TROLLS), (-9.4, 30.0, 90, TROLLS), (15.0, 30.7, 270, TROLLS), (-5.8, 41.6, 160, 1.), (11.4, 21.6, 230, TROLLS), (-7.4, 18.0, 40, 1.), (5.7, 17.0, 340, 1.), (-14.6, 29.4, 90, 1.)]      # two by the way out into the snow, none by the way down
UP = [(24.7, 53.6, 60, TROLLS), (55.0, 76.3, 43, TROLLS), (50.6, 107.9, 302, TROLLS)]      # and below, in the Red Hall, the Ice Hall and the lodger's: the tussar have hung one by every way that goes up, so that they find home; the ways down lie dark (Wayne, QA: he took the wrong one)
FIRE = (1.6, 29.8)
# what lies on the tables: about a table's middle, along and across, how high its board is at size one
BOARD = [('bowlStew', -.5, .1, 2.0), ('bowl', .35, -.12, 2.1), ('spoon', .1, .2, 2.0), ('cup', .6, .16, 2.1), ('cheeses', -.05, -.2, .9)]


def furnish(w):
    X = lambda x, z: (AT[0] + x, AT[1] + floor(x, z), AT[2] + z)

    def put(n, x, z, a=0., size=1., up=0.):
        x_, y, z_ = X(x, z)
        return w.thing(n, x_, y + up, z_, float(np.radians(a)), size)
    for q in THINGS: put(*q)
    for n, x, z, a, size in [('table', -10.4, 36.0, 62, TROLLS), ('table', -7.6, 39.6, 62, MANS)]:
        b = w.stock.box(n)
        c, s = np.cos(np.radians(a)), np.sin(np.radians(a))
        long = max(b[1] - b[0], b[3] - b[2]) / 2 * size
        for m, u, v, k in BOARD:
            u, v = (u * long, v * size) if b[1] - b[0] > b[3] - b[2] else (v * size, u * long)
            x_, y, z_ = X(x, z)
            w.row(m, yaw_row(np.radians(a) + u, k * size / TROLLS), (x_ + u * c + v * s, y + b[5] * size * w_scale(w, n), z_ - u * s + v * c))
    x, y, z = X(*FIRE)
    big = 1.9
    w.thing('campfire_base', x, y, z, .4, big)
    w.v['v_fires'].append({'id': f'n{len(w.v["v_fires"])}', 'x': x, 'y': round(y + .1, 3), 'z': z, 'k': big, 'size': 1.5, 'big': True, 'l': 0., 'high': .1})
    x_, y_, z_ = X(-1.7, 34.6)                                                  # the pot's own fire
    w.v['v_fires'].append({'id': f'n{len(w.v["v_fires"])}', 'x': x_, 'y': round(y_ + .15, 3), 'z': z_, 'k': 1.2, 'size': .8, 'big': False, 'l': 0., 'high': .15, 'e': 2.2, 'reach': 13.})
    for x, z, a, size in LAMPS + UP:
        a = np.radians(a)
        x_, y, z_ = X(x, z)
        w.row('bPost_1', yaw_row(a, .55 * (1 if size == 1 else 1.5), .92 if size == 1 else 1.45, .55 * (1 if size == 1 else 1.5)), (x_, y - .1, z_), [.72, .62, .55])
        h = 1.52 if size == 1 else 2.62
        q = (x_ + .26 * (1 if size == 1 else 1.5) * np.sin(a), y + h, z_ + .26 * (1 if size == 1 else 1.5) * np.cos(a))
        w.row('lanternWall', yaw_row(a, *[1.3 if size > 1 else 1.] * 3), q)
        w.solids.append([round(x_, 3), round(z_, 3), .16, round(y + 2, 3), -99., 'bPost_1', 0.])
    w.v['spots'].append(['warm', AT[0] + 1, round(AT[1] - 1, 2), AT[2] + 30, 20])
    for what, x, z, wide in (('trollcave', 37, 62, 18), ('trollcave', 38, 116, 26), ('trollcave', -30, 40, 40)): w.v['spots'].append([what, AT[0] + x, round(AT[1] + floor(x, z) + 1.5, 2), AT[2] + z, wide])

    veins(w)


def veins(w):
    """Great stones with copper in them, half in the wall of the Red Hall all round: what is broken gives copper (gather.gd: every boulder in the north's cave). None before a way in or out."""
    g, W = np.random.default_rng(12), F['w'].astype(float) / 20
    k = 0
    for i in range(16):
        a = 2 * np.pi * i / 16 + g.uniform(-.1, .1)
        d = np.arange(5., 22., .15)
        x, z = 37 + np.sin(a) * d, 62 + np.cos(a) * d
        way = W[np.clip(((z - float(F['z0'])) / float(F['s'])).astype(int), 0, W.shape[0] - 1), np.clip(((x - float(F['x0'])) / float(F['s'])).astype(int), 0, W.shape[1] - 1)]
        end = np.argmax(way < .35)
        if not end or d[end] > 19 or any(np.hypot(x[end] - p, z[end] - q) < 5.2 for p, q in ((25, 52), (47, 70), (28, 54), (45, 68))): continue
        if g.random() < .2: continue
        x, z = float(x[end]), float(z[end])
        w.thing(f'boulder_{int(g.integers(1, 7))}', AT[0] + x, AT[1] + floor(37 + np.sin(a) * (d[end] - .8), 62 + np.cos(a) * (d[end] - .8)) - .25, AT[2] + z, float(g.uniform(0, 6.28)), float(g.uniform(.95, 1.45)), tint=(.92, .80, .72))
        k += 1
    print(k, 'veins of copper')


def w_scale(w, n):
    """How much larger than it was made a thing stands in home water."""
    L = w.stock.kinds.get(n)
    return float(np.median([np.linalg.norm(o['row'][3:6]) for o in L])) if L else 1.

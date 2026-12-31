"""blender -b --factory-startup -P tools/sculpt/city_hoard.py -- <work>/city_hoard [names] : what carpenters and dyers hang on a wall that stands (Lloyd, for Angus, GD, 2026-12-31).
Every piece has its nought at the walk's height in the middle of the wall, so the same one fits the town's wall and the castle's; south_wall.py lays them over the lengths. The makers: city_timber.py."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from city_timber import *
POSTS = [-3.0, -1.5, 0.0, 1.5, 3.0]
def gallery(bend, seed, pal=SILVER, shields=False):
    W = S.course(bend); return hoard(W, POSTS, seed, ends=(False, False), shields=shields) + walkroof(W, -3.0, 3.0, POSTS[:-1], seed + 200, pal, ends=(False, False))
def gable(side, seed):
    """the end of such a gallery: boards from sill to roof, the painted board under its edge"""
    W = S.course(0); s = side; f = lambda a, b, h: W(s * h, b, s * np.asarray(a, float)); L = []; o0, o1 = 1.72, OUT + .06; a = sorted((s * o0, s * o1)); k = (RIDGE[1] - EAVE[1]) / (EAVE[0] - RIDGE[0]); ki = (RIDGE[1] - INNER[1]) / (RIDGE[0] - INNER[0])
    top = lambda x: np.where(np.asarray(x) * s > RIDGE[0], RIDGE[1] - (np.asarray(x) * s - RIDGE[0]) * k, RIDGE[1] - (RIDGE[0] - np.asarray(x) * s) * ki) - .12
    L.append(planks(f, *a, SILL - .04, top, [], seed, 'hoard', w=.22)); L.append(planks(f, *sorted((-s * 1.30, s * o0)), 2.62, top, [], seed + 1, 'hoard', w=.22)); N = nrm(f); L.append(fringe(f, *a, SILL - .04, seed + 2))
    L += [bar(f(a[0], SILL + .05, .03), f(a[1], SILL + .05, .03), .20, .13, N, FRAME, seed + 3, 3), bar(f(-1.36 * s, 2.64, .03), f(o1 * s, 2.64, .03), .18, .13, N, FRAME, seed + 4, 3), bar(f(o0 * s, SILL, .03), f(o0 * s, 2.7, .03), .17, .15, N, FRAME, seed + 5, 3), bar(f(o1 * s, SILL, .03), f(o1 * s, 1.9, .03), .17, .15, N, FRAME, seed + 6, 3)]
    for lo in (EAVE, INNER): e = V(*f(s * lo[0], lo[1], .12)); r_ = V(*f(s * RIDGE[0], RIDGE[1], .12)); u = unit(e - r_); L.append(bar(r_ - u * .02 + V(0, 0, .04), e + u * .10 + V(0, 0, .04), .28, .055, N, [MADDER], seed + 7, 5, tone=(.86, 1.04)))
    return L + shield(f, s * (o0 + o1) / 2, .62, .44, MADDER, CHALK, seed, 1, .07)
for n, b, s in (('city_castleWallHoard_1', 0, 2003), ('city_castleWallHoard_2', 0, 2011), ('city_castleWallHoardOut30_1', 30, 2017), ('city_castleWallHoardIn30_1', -30, 2029)): both(n, lambda: gallery(b, s, shields=n.endswith('Hoard_1')), .12, -99)
for n, d, s in (('city_castleWallHoardL_1', -1, 2041), ('city_castleWallHoardR_1', 1, 2053)): both(n, lambda: gable(d, s), .10, -99)
both('city_castleWallBanner_1', lambda: longbanner(2069), .08, -99); both('city_castleWallBanner_2', lambda: longbanner(2081, 1.3, 5.2, (MADDER, GILT)), .08, -99)
O.save()

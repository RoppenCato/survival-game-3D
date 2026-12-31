"""blender -b --factory-startup -P tools/sculpt/city_cellar.py -- <work>/city_cellar [names] : what makes sense of a high stone foot under a house on a slope (Floyd, for Angus, GD, 2026-12-31; laid by tools/world/footings.py):
a cellar door in a porch of stone, a low arch with firewood in it, a hatch of boards that slopes against the wall, a barred light, an arch walled up long ago, a buttress; and a gallery of boards for a door that looks out over the fall (its floor at 0). They stand before the wall's courses: the wall's face at y 0, the
open side toward -y, the ground at 0 (the light has its sill there, the buttress the wall's top). Nothing opens: they are looks."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from city_timber import *
from city_volumes import gallery
ROCKS_ = FIELD + ['#8f8a82', '#827d77', '#9d968a']          # the terrace walls' own grey among the city's field stones
out = lambda u, z, h: np.stack(np.broadcast_arrays(np.asarray(u, float), -np.asarray(h, float), np.asarray(z, float)), -1)
DOWN = -1.1          # so far they go into the ground, which falls a little before them
def porch(hw, deep, high, rise, o, seed, ring=.24):
    """a body of field stone out from the wall with a round opening in it, slabs over it that throw the rain off"""
    F = lambda a, b, h: out(a, b, deep + np.asarray(h, float)); w = worn(-.05, high, .45, .35, seed)
    L = [block(out, -hw, hw, -.30, deep, DOWN, high, seed, 'flr', pal=ROCKS_, big=1.15, holes=[o], weather=w), S.slope(out, hw, deep, high, rise, seed + 3), arch(F, o, seed + 5, ring, out_=(.03, .06), pal=LIME), reveal(F, o, deep - .07, '#8d8678')]
    return L, F
def cellardoor(seed, paint=None):
    o = Hole(0, 1.10, -.14, 1.38); L, F = porch(1.0, .44, 2.16, .34, o, seed); h = -.33
    L.append(doorleaf(F, -.60, 1.20, -.02, 1.98, seed + 11, paint, 1, h=h)); L.append(cope(out, -.62, .62, .04, .60, -.13, seed + 13, .15, .0, 2))          # the leaf far in, a worn sill before it
    return L
def woodarch(seed):
    o = Hole(0, 1.64, -.14, .50); L, F = porch(1.24, .50, 1.62, .32, o, seed); R = rs(seed + 7); L.append(arched(F, o, -.40, '#2b2521')); r_ = .080 if not far_() else .15; j = 0; z = -.06 + r_
    while z < 1.02:          # split and round wood, laid as it fits under the arch, a hollow left at the top
        x1 = min(.78, math.sqrt(max(.0, .80 ** 2 - max(0., z - .50) ** 2)) - .05); x = -x1 + r_ + (r_ if j % 2 else 0)
        while x < x1 - r_ * .6:
            q = r_ * R.uniform(.80, 1.06); e = R.uniform(-.04, .05); L.append(log((x, -.44 - e, z), (x + R.uniform(-.01, .01), -.06, z), q, q, ('#7d6549', '#8c7252', '#a5947c', '#6f5a42')[R.randint(4)], int(R.randint(9999)), 6, 1)); x += r_ * 2.05
        z += r_ * 1.80; j += 1
    return L
def hatch(seed, paint=None):
    """two leaves of boards on cheeks of stone, sloping from the wall down to a low front"""
    D, hi, lo, hw = 1.02, .98, .36, .62; sh = lambda h: 1 - (1 - lo / hi) * np.clip(np.asarray(h, float), 0, D) / D; W = lambda u, z, h: out(u, np.where(np.asarray(z, float) > 0, np.asarray(z, float) * sh(h), z), h); L = []; w = worn(-.05, hi, .4, .3, seed)
    for s in (1, -1): a, b = sorted((s * hw, s * (hw + .27))); L += [block(W, a, b, -.25, D, DOWN, hi - .06, seed + 3 * s, 'flr', pal=ROCKS_, big=.95, warp=0, weather=w), *[cope(W, a, b, h0, h1, hi - .07, seed + 9 + s, .09, .03, 1) for h0, h1 in ((-.02, .50), (.51, D))]]
    L.append(block(out, -hw, hw, D - .26, D, DOWN, lo - .03, seed + 20, 'ft', pal=ROCKS_, big=.95, weather=w))
    t = V(0, D, hi - lo); ln = float(np.linalg.norm(t)); t = t / ln; n = V(0, -t[2], t[1])
    at = lambda a, b, h: np.stack(np.broadcast_arrays(np.asarray(a, float), -D + t[1] * np.asarray(b, float) + n[1] * np.asarray(h, float), lo + t[2] * np.asarray(b, float) + n[2] * np.asarray(h, float)), -1)
    for s in (1, -1): a, b = sorted((s * .012, s * hw)); L.append(doorleaf(at, a, b - a, .0, ln - .02, seed + 30 + s, paint, -s, h=.045))
    L.append(bar(at(-hw, ln - .03, .06), at(hw, ln - .03, .06), .13, .07, n, OAKG, seed + 40, 3)); return L
def light(seed):
    """a barred opening for air, no wider than a cat: its sill, its jambs and its lintel dressed"""
    F = lambda a, b, h: out(a, b, h); L = [cuboids(F, [(-.50, .50, -.16, .0, .15), (-.46, -.27, .0, .24, .11), (-.44, -.27, .24, .50, .10), (.27, .45, .0, .29, .10), (.27, .46, .29, .50, .11), (-.52, .52, .50, .72, .13)], seed, LIME, .05), dark(F, -.28, .28, -.01, .51, .035)]
    L.append(bars([F(x, -.01, .08) for x in (-.14, 0, .14)], [F(x, .51, .08) for x in (-.14, 0, .14)], .028, .028, (0, -1, 0), ['#4a4c50'], seed + 1, 1, grain=0)); L.append(bar(F(-.28, .25, .085), F(.28, .25, .085), .026, .026, (0, -1, 0), ['#4a4c50'], seed + 2, 1, grain=0)); return L
def walledup(seed):
    """a wide arch of dressed stones, filled with smaller ones when the cellar behind it was given up: it stands out from the wall by no more than a hand, so it has room anywhere"""
    F = lambda a, b, h: out(a, b, h); o = Hole(0, 1.90, -1.7, .92); w = worn(-.05, None, .5, .55, seed); R = rs(seed)
    fill = mason(F, -.98, .98, -1.7, 1.90, seed + 2, pal=['#7d776d', '#858074', '#746f67', '#8b8477'], big=.80, tooth=False, weather=w, keep=lambda a, b: o.deep(np.asarray(a, float), np.asarray(b, float)) > -.03, trim=True, proud=(.015, .05), farstep=1.0)
    return [fill, arch(F, o, seed + 4, .30, out_=(.13, .17), pal=LIME), dark(F, -.10, .10, 1.28, 1.44, .062)]
def rib(seed):
    """a buttress that holds the wall: broader toward its foot, a slab on its shoulder"""
    W = lambda u, z, h: out(u, z, np.where(np.asarray(h, float) > .1, np.asarray(h, float) - .055 * np.minimum(np.asarray(z, float), 0), h)); return [block(W, -.38, .38, -.25, .32, -8.0, -.95, seed, 'flr', pal=ROCKS_, big=1.2, weather=worn(-6, -.9, .5, .5, seed)), S.slope(W, .38, .32, -.95, .55, seed + 3)]
both('city_cellarArch_1', lambda: walledup(6173), .07, None)
both('city_cellarRib_1', lambda: rib(6199), .10, None)
both('city_cellarDoor_1', lambda: cellardoor(6103), .07, 0.0)
both('city_cellarDoor_2', lambda: cellardoor(6121, PAINT['red']), .07, 0.0)
both('city_cellarWood_1', lambda: woodarch(6133), .07, 0.0)
both('city_cellarHatch_1', lambda: hatch(6151), .06, 0.0)
both('city_cellarLight_1', lambda: light(6163), .05, None)
for i, w in ((1, 'brown'), (2, 'dark')): both('city_backGallery_%d' % i, lambda: gallery(2.05, .95, 0., 6211 + i, w, drop=.85), .07, None)
O.save()

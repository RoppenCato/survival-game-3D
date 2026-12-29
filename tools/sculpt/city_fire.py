"""blender -b --factory-startup -P tools/sculpt/city_fire.py -- <work>/city_fire : the iron basket a fire burns in by a gate at night (Vern, for Angus, GD, 2026-12-29): three legs, a pole, a basket of forged bars with charred billets in it.
Its row in the lists (assets/models/shapes/new.json) is mat "thing"; the flame and its light are the game's (v_fires: town.basket in tools/world/south_town.py puts them there)."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from city_house import *
IR_ = ['#3a3634', '#45403d', '#322f2e']


def ring(r_, z, t, n=20):
    k = n if not far_() else 8; a = np.arange(k + 1) / k * 2 * math.pi
    P = [(math.cos(x) * r_, math.sin(x) * r_, z) for x in a]
    return bars(P[:-1], P[1:], t, t, (0, 0, 1), IR_, 7101, 2, grain=0, ch=.003, wob=.001)


def fire_basket():
    L = [bar((0, 0, .22), (0, 0, 1.02), .045, .045, (0, 1, 0), IR_, 7100, 3, grain=0, ch=.006, wob=.002)]
    n = 10 if not far_() else 6
    for i in range(3):          # its feet
        a = i / 3 * 2 * math.pi + .5; c, s = math.cos(a), math.sin(a)
        L.append(bars([(0, 0, .42), (c * .20, s * .20, .24)], [(c * .20, s * .20, .24), (c * .40, s * .40, -.04)], .035, .035, (0, 0, 1), IR_, 7110 + i, 2, grain=0, ch=.004, wob=.001))
    for i in range(n):          # the basket's bars, out and up
        a = i / n * 2 * math.pi; c, s = math.cos(a), math.sin(a)
        L.append(bars([(c * .05, s * .05, 1.00), (c * .20, s * .20, 1.08), (c * .27, s * .27, 1.28)], [(c * .20, s * .20, 1.08), (c * .27, s * .27, 1.28), (c * .33, s * .33, 1.50)], .022, .022, (0, 0, 1), IR_, 7120 + i, 2, grain=0, ch=.003, wob=.001))
    L += [ring(.205, 1.09, .024), ring(.272, 1.28, .024), ring(.325, 1.48, .030)]
    R = rs(7140)
    for i in range(7 if not far_() else 3):          # charred billets, crossed
        a = R.uniform(0, 6.28); d = R.uniform(.16, .24); z = 1.13 + .035 * i; c, s = math.cos(a) * d, math.sin(a) * d
        L.append(log((-c, -s, z - .03), (c, s, z + .07), .042, .036, ('#2b2320', '#4a352a', '#37291f')[i % 3], 7150 + i, 8, 3, end='#5b3b28'))
    return L


both('city_fireBasket_1', fire_basket, .03, None)
O.save()

"""What the city's shops sell, and which house is whose (Vern, 2026-12-29; Terry, QA: "alike inside and bare"; Wayne, QA: nothing outside told which door was a shop).
Two shells are shops in many streets: the comb-maker's and the shoemaker's (`S`: one room open to the street, a counter to the right, the way in to the left, a door to the bedroom behind) and the merchant's
house (`M`). Each stands with one of the SETS below, so that neighbours differ. The five he can trade with have a house of their own by their stall (SHOPS), with their own wares and a great sign over the street.
A thing: (shape, x, how high over the floor, z, turned, tilted): tilted 90 lays what stands or hangs what lies, 180 turns it over."""
import numpy as np

C, T = .88, .77          # how high the counter's top is over the floor, and a table's
IN = [('stool', -.5, 0, .5, 0)]
BY = [('table', -1.75, 0, .5, 90)]

S = {
    'cloth': IN + BY + [('city_skeins_1', 1.9, 0, 1.4, 270), ('city_bales_2', 1.2, 0, -.62, 0), ('wallHanging_1', 1.2, 2.3, -1.23, 0), ('wallHanging_3', -2.16, 2.3, -.78, 90),
                        ('sailcloth', -1.75, T, .02, 90), ('sailcloth', -1.72, T, .48, 96), ('sailcloth', -1.76, T + .17, .25, 84), ('leather', -1.7, T, .95, 90),
                        ('sailcloth', .55, C, 3.36, 0), ('sailcloth', 1.75, C, 3.36, 6), ('leather', 1.15, C, 3.36, 0), ('flaxSheaf', -1.8, 0, 1.75, 90), ('basket', -1.95, 0, 2.55, 0)],
    'pots': IN + [('city_pots_1', 1.94, 0, 1.55, 270), ('city_pots_2', 1.2, 0, -1.03, 0), ('city_jars_1', -1.62, 0, .55, 0), ('tarPot', -2.0, 0, -.85, 0), ('tarPot', -1.68, 0, -1.05, 60), ('basket', -1.95, 0, 2.5, 0),
                  ('bowl', .35, C, 3.36, 0), ('bowl', .58, C, 3.42, 40), ('cup', .85, C + .05, 3.32, 0), ('cup', 1.0, C + .05, 3.42, 0), ('tarPot', 1.45, C, 3.38, 20), ('bowl', 1.8, C, 3.36, 0), ('cup', 2.02, C + .05, 3.34, 0)],
    'food': IN + [('foodTable', 1.78, 0, 1.5, 270), ('sackPile', 1.3, 0, -.6, 0), ('barrel', -1.85, 0, -.88, 0), ('brineTub', -1.68, 0, .55, 90), ('iFood_1', .55, 2.42, .75, 0), ('iFood_2', .5, 2.42, 1.95, 8), ('hHerb_1', -.5, 2.3, 1.9, 0), ('hHerb_2', -.9, 2.3, 1.95, 70),
                  ('cheeses', .72, C, 3.36, 0), ('eggs', 1.42, C + .03, 3.38, 0), ('apple', 1.8, C, 3.32, 0), ('apple', 1.93, C, 3.42, 70), ('apple', 2.03, C, 3.3, 200), ('basket', -1.95, 0, 2.5, 0), ('saltBag', -1.98, 0, 1.75, 30)],
    'leather': IN + BY + [('hideFrame', 1.25, 0, -1.12, 0), ('chest', 1.85, 0, .1, 270), ('toolRail', 2.18, 1.7, 1.35, 270), ('bench', 1.85, 0, 1.9, 270), ('wolfPelt', 1.85, .42, 1.65, 0), ('bearPelt', 1.85, .42, 2.2, 90), ('iHide_2', -.1, .02, 1.95, 12),
                          ('leather', -1.75, T, .05, 90), ('leather', -1.72, T, .4, 80), ('leather', -1.75, T, .8, 95), ('leather', .5, C, 3.36, 0), ('wolfPelt', 1.15, C + .04, 3.42, 0), ('leather', 1.8, C, 3.36, 8), ('basket', -1.95, 0, 2.5, 0)],
    'arms': IN + BY + [('roundShield_1', 2.16, 1.62, .35, 270, 90), ('roundShield_2', 2.16, 1.62, 1.35, 270, 90), ('roundShield_3', 2.16, 1.62, 2.35, 270, 90), ('roundShield_3', 1.9, 1.62, -1.2, 0, 90)] + [('raidSpear', .3 + k * .24, .97, -1.17, k * 9) for k in range(5)]
            + [('ironSword', -2.16, 1.95, -1.0, 90, 180), ('ironSword', -2.16, 1.95, -.7, 90, 180), ('ironSword', -2.16, 1.95, -.4, 90, 180), ('ironSword', -1.95, T + .02, .2, 78, 90), ('raidAxe', -1.85, T + .04, .62, 100, 90), ('seax', -1.8, T + .02, .95, 90, 90),
               ('chest', 1.85, 0, .6, 270), ('grindstone', 1.75, .0, 2.1, 90), ('seax', .4, C + .02, 3.3, 20, 90), ('seax', .75, C + .02, 3.3, -12, 90), ('raidAxe', 1.2, C + .04, 3.32, 88, 90), ('roundShield_1', 1.9, C, 3.4, 30)],
    'gear': IN + BY + [('toolRail', 1.2, 1.8, -1.21, 0), ('workbench', 1.9, 0, 1.4, 270), ('smithHammer', 1.95, .95, 1.75, 270, 90), ('smithHammer', 1.8, .95, 1.5, 250, 90), ('mallet', 1.9, .99, 1.15, 80, 90), ('smithTongs', 1.85, .94, .95, 40), ('anvil', .95, 0, .1, 30), ('grindstone', 1.75, 0, 2.3, 90), ('ironBars', 1.15, 0, -.75, 0), ('ironBars', 1.95, 0, -.7, 80), ('ironBars', 1.95, .11, -.7, 70),
                       ('ironBar', -1.8, T, .0, 90), ('ironBar', -1.62, T, .05, 84), ('ironBar', -1.72, T + .06, .02, 95), ('copperBar', -1.8, T, .5, 90), ('copperBar', -1.62, T, .55, 80), ('copperBar', -1.72, T + .06, .52, 100), ('smithTongs', -1.7, T, .95, 90),
                       ('copperAxe', 2.18, 1.5, .55, 270), ('copperAxe', 2.18, 1.5, .25, 270), ('copperPick', 2.18, 1.5, -.1, 270), ('ironPick', 2.18, 1.5, -.55, 270), ('copperBar', .4, C, 3.36, 0), ('copperBar', .65, C, 3.4, 20), ('ironBar', 1.1, C, 3.36, 8), ('rivets', 1.6, C, 3.36, 0),
                       ('basket', -1.95, 0, 2.5, 0), ('charcoal', -1.95, .24, 2.5, 0), ('basket', -1.95, 0, 2.0, 0), ('charcoal', -1.95, .24, 2.0, 50)],

    'combs': IN + [('city_combs_1', -1.55, 0, .55, 90), ('bench', 1.9, 0, 1.6, 270), ('bench', 1.9, 0, .1, 270), ('ivory', 1.9, .47, 1.3, 80), ('ivory', 1.9, .47, 1.9, 100), ('horn', 1.95, .47, .5, 20), ('horn', 1.8, .47, .3, 60), ('horn', 1.95, .47, .1, 10), ('horn', 1.85, .47, -.2, 300),
                   ('antler', .75, 1.75, -1.2, 0, 60), ('antler', 1.4, 1.75, -1.2, 180, -60), ('antler', 1.08, 2.05, -1.2, 0, 60), ('iHide_2', 2.18, 1.75, .8, 270, 90), ('antler', 1.1, 0, -.75, 30), ('antler', 1.35, 0, -.9, 80), ('antler', .95, .09, -.95, 140), ('antler', 1.5, 0, -.6, 200), 
                   ('ivory', .5, C, 3.36, 60), ('ivory', 1.1, C, 3.36, 10), ('bowl', 1.6, C, 3.36, 0), ('leather', 1.95, C, 3.36, 4), ('basket', -1.95, 0, 2.5, 0), ('basket', -1.95, 0, 1.9, 40), ('toolRail', -2.18, 1.7, -.75, 90)],
    'shoes': IN + [('city_shoes_1', -1.55, 0, .6, 90), ('hideFrame', 1.25, 0, -1.12, 0), ('iHide_1', 2.18, 1.65, .2, 270, 90), ('bench', 1.9, 0, 1.75, 270), ('leather', 1.9, .46, 1.4, 90), ('leather', 1.9, .46, 1.75, 84), ('leather', 1.9, .46, 2.1, 95), ('leather', 1.9, .58, 1.58, 90), ('iHide_2', 0., .02, 1.7, 10), ('leather', .5, C, 3.4, 0), ('leather', .95, C, 3.4, 8), ('leather', .72, C + .12, 3.4, 3), ('leather', 1.7, C, 3.4, 0),
                   ('toolRail', -2.18, 1.7, -.75, 90), ('basket', -1.95, 0, 2.5, 0), ('basket', 1.85, 0, .75, 0)]}

BED = [('bedV', 2.35, 0, -4.4, 0)]
M = {
    'cloth': [('rug', .1, .01, 2.6, 0), ('city_skeins_1', -2.95, 0, 1.6, 90), ('city_skeins_1', -2.95, 0, 3.75, 90), ('city_bales_2', 2.1, 0, 3.4, 0), ('city_bales_2', 2.1, 0, 2.1, 0), ('wallHanging_1', 1.5, 2.45, -.22, 0), ('sailcloth', -1.6, T, 4.95, 0), ('sailcloth', -.85, T, 4.95, 8), ('leather', -1.22, T, 4.9, 0)],
    'pots': [('city_pots_1', -3.0, 0, 1.6, 90), ('city_pots_2', -3.0, 0, 3.75, 90), ('city_jars_1', 2.35, 0, 3.5, 0), ('city_jars_1', 2.3, 0, 2.0, 90), ('bowl', -1.65, T, 4.95, 0), ('bowl', -1.4, T, 5.05, 0), ('cup', -1.1, T + .05, 4.9, 0), ('tarPot', -.75, T, 4.95, 0)],
    'food': [('foodTable', -2.8, 0, 2.3, 90), ('barrel', -2.85, 0, 4.2, 0), ('sackPile', 2.4, 0, 3.4, 90), ('city_casks_2', 2.0, 0, 1.6, 0), ('basket', 2.9, 0, .9, 0), ('cheeses', 2.36, .88, 1.6, 0), ('iFood_1', .4, 2.75, 1.4, 0), ('iFood_2', .4, 2.75, 3.0, 6), ('hHerb_1', -1.0, 2.7, 2.2, 0), ('hHerb_3', -1.0, 2.7, 2.7, 0), ('cheeses', -1.4, T, 4.95, 0), ('eggs', -.75, T + .03, 4.95, 0)],
    'leather': [('hideFrame', -2.95, 0, 1.6, 90), ('hideFrame', -2.95, 0, 3.4, 90), ('city_bales_2', 2.1, 0, 3.4, 0), ('iHide_1', 3.24, 1.9, .9, 270, 90), ('bench', 2.95, 0, 1.6, 270), ('bearPelt', 2.95, .42, 1.6, 0), ('toolRail', 3.2, 1.9, 2.4, 270), ('bearRug', .2, .01, 2.4, 0), ('leather', -1.6, T, 4.95, 0), ('leather', -1.2, T, 4.95, 10), ('wolfPelt', -.75, T + .04, 5.0, 0)],
    'ship': [('rope', -3.2, 1.5 + .35 * (k % 2), .9 + .5 * k, 90, 90) for k in range(4)] + [('oar', -3.12, .14, 3.2 + .16 * k, 90) for k in range(5)] + [('sailcloth', -2.8 + .06 * (k % 2), .17 * (k // 2), 1.2 + .5 * (k % 2), 90) for k in range(6)] + [('table', -2.75, 0, 2.6, 90), ('rivets', -2.75, T, 2.3, 90), ('rope', -2.75, T, 2.85, 0)]
            + [('timber', 2.55 + .19 * (k % 3), .16 * (k // 3), 3.2, 90) for k in range(6)] + [('barrel', 2.85, 0, 4.6, 0), ('barrel', 2.85, 0, 1.5, 0), ('tarPot', 2.3, 0, 1.3, 0), ('tarPot', 2.4, 0, 1.7, 40), ('tarPot', 2.25, 0, 2.05, 80), ('netTangle', .2, .01, 1.2, 20), ('ironBars', -1.5, T, 4.95, 0), ('rivets', -.8, T, 4.95, 20)]}

# from the street in past the wares and through to the room behind, for game/tests/qa_south.gd
WAY = {'S': [(-1.1, 6.2), (-1.1, 3.4), (-.75, 1.6), (-.5, -.3), (-.5, -1.9), (-.2, -2.5)], 'M': [(1.86, 8.4), (1.86, 5.2), (.6, 2.8), (-.8, .5), (-.8, -1.1)]}

SHELL = {'city_comber_1': S, 'city_shoemaker_1': S, 'city_merchant_1': M}
KEEP = {'city_comber_1': ('strawBed', 'chest'), 'city_shoemaker_1': ('strawBed', 'chest'), 'city_merchant_1': ('chest', 'table', 'bench', 'chair', 'barrel', 'barrel2', 'wallHanging_2')}          # what stays of the row's own: the bedroom's, and what stands behind
# what a house may have: its own craft first
MAY = {'city_comber_1': ('combs', 'pots', 'cloth', 'food', 'leather'), 'city_shoemaker_1': ('shoes', 'food', 'pots', 'cloth'), 'city_merchant_1': ('cloth', 'food', 'pots', 'leather')}
SIGN = {'combs': 'comb', 'shoes': 'shoe', 'cloth': 'skein', 'pots': 'jug', 'food': 'bread', 'leather': 'shoe'}
# (the great signs' beam goes out from the corner of the house, BEAM degrees askew, over the way in: seen along the street and from straight before it as well)
BEAM = 40.
# who can be traded with (game/src/trade.gd): where his house should be (x, z), by his stall, the shell that stands there, his wares, his sign
SHOPS = {'skjalm': ((26.1, 309.0), 'city_shoemaker_1', 'arms', 'arms'), 'eadric': ((13.5, 312.0), 'city_comber_1', 'gear', 'anvil'), 'bodil': ((3.1, 273.7), 'city_comber_1', 'food', 'pot'), 'estrid': ((9.4, 178.3), 'city_comber_1', 'cloth', 'cloth')}
PALNE = ('city_merchant_1', 'ship', 'ship')          # his house is on the quay (south_town.SHEDS)


def open_shops(houses, kinds):
    """Names the merchants' houses, puts their shells there with the front where the old one was, and gives every other shop its wares: of what it may have, that which is farthest from the next one like it."""
    for name, ((x, z), k, s, sign) in SHOPS.items():
        q = min((q for q in houses if 'name' not in q and q['w'] > kinds[k][0] - .12 and q['d'] > kinds[k][1] - .12), key=lambda q: np.hypot(q['x'] - x, q['z'] - z))      # the nearest that is large enough
        assert np.hypot(q['x'] - x, q['z'] - z) < 14., f'{name} has no house near {x}, {z}: the plots have changed, choose another place (south_wares.SHOPS)'
        on = (q['d'] - kinds[k][1]) / 2
        q.update(was=q['k'], k=k, w=kinds[k][0], d=kinds[k][1], x=q['x'] + np.sin(q['a']) * on, z=q['z'] + np.cos(q['a']) * on, name=name, set=s, shop=sign)
    has = [(q['x'], q['z'], q['set']) for q in houses if 'set' in q]
    for q in sorted((q for q in houses if q['k'] in MAY and 'set' not in q), key=lambda q: -q['z']):
        far = lambda s: min([99.] + [float(np.hypot(q['x'] - x, q['z'] - z)) for x, z, t in has if t == s]) - 6. * sum(t == s for _, _, t in has)
        q['set'] = max(MAY[q['k']], key=far)
        has.append((q['x'], q['z'], q['set']))
    print('shops:', len(has), {k: sum(t == k for _, _, t in has) for k in {t for _, _, t in has}})


def ways(lots):
    """Every shop as a way to be walked: lots (x, z, a, o), o with its kit and set."""
    out = []
    for x, z, a, o in lots:
        c, s = np.cos(a), np.sin(a)
        out.append([f"shop {o['set']} {o.get('name') or ''} at {x:.0f}, {z:.0f}", [[round(float(x + u * c + v * s), 2), round(float(z - u * s + v * c), 2)] for u, v in WAY['M' if SHELL[o['kit']] is M else 'S']]])
    return out

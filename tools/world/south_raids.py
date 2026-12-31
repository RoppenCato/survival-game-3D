"""The south's guarded places, as they stand in the world: Skarvik and the hut on Skarvey, Alderholt on Lammey, Kirkholm on Kirkey, Havrestad on Havrey, Torgnes on Akkerey's east arm, and the walled town Vesterborg on Vestrey (Vern, for Angus, GD,
2026-12-29). What the rumours promise of them (game/text/lines.json, rumour.*) is true here. Beside the houses each has a row in the form of Dale's RaidPlaces (docs/raid-3d.md), in metres from its middle, written to water.json under "raids":
who guards it by day and by night, how he lands, what there is to take. `at`: its middle in the world. Its houses stand already, so there is no `houses` in it. Turns in degrees: 0 looks south, 90 east."""
import numpy as np
from water import *
import buildings
import south_kit as kit, south_wall as rampart, yards as farmyards
from south_town import beside, heap, any_, GOODS
from south_country import farmyard, houses, hedge, orchard

rng = np.random.default_rng(909)


class Guarded:
    """A place to be raided: its houses set down, its row filled in as one goes."""
    def __init__(s, w, isle, id, role, at, rung, r=60., name=None, **row):
        s.w, s.isle, s.id, s.at, s.lots = w, isle, id, at, {}
        s.p = isle.place(id if name is None else name, role, *at, r=r)
        s.row = {'rung': rung, 'at': [round(float(at[0]), 2), round(float(at[1]), 2)], 'seed': rung * 7, 'chests': [], 'great': [], 'men': [], 'night': [], 'folk': [], 'folk_night': [], 'bars': [], 'refuge': [], **row}
        w.about.setdefault('raids', {})[id] = s.row
        ALL.append(s)

    def to(s, x, z): return [round(float(x - s.at[0]), 2), round(float(z - s.at[1]), 2)]

    def house(s, name, kind, x, z, turn, **o):
        if kind.startswith('city_'): kit.building(s.w, kind)
        o.setdefault('what', 'farmer')
        s.p.house(kind, x, z, turn + float(rng.uniform(-4, 4)), **o)
        s.lots[name] = s.p.lots[-1]
        return s

    def inn(s, name, u, v):
        """A spot in a house: u to the right as one looks out of its door, v toward the door."""
        q = s.lots[name]
        m = spun(u, v, q[4])
        return float(q[1] + m[0]), float(q[2] + m[1])

    def door(s, name, out=1.2, which=0):
        q = s.lots[name]
        d = (q[0].get('doors') or [{**q[0]['door'], 'a': 0.}])[which]
        m = spun(d['x'] + np.sin(d.get('a', 0.)) * out, d['z'] + np.cos(d.get('a', 0.)) * out, q[4])
        return float(q[1] + m[0]), float(q[2] + m[1])

    def bed(s, name, n):
        b = s.lots[name][0]['beds']
        b = b[n % len(b)]
        return s.inn(name, b['x'], b['z'])

    def man(s, k, x, z, face=0., round_=None, night=False, day=True, **o):
        r = s.to(x, z)
        q = {'k': k, 'x': r[0], 'z': r[1], 'face': round(float(np.radians(face)), 2), **o}
        if round_: q['round'] = [s.to(*p) for p in [(x, z)] + round_]
        if day: s.row['men'].append(q)
        if night: s.row['night'].append(dict(q))
        return s

    def sleeper(s, k, house, n):
        x, z = s.bed(house, n)
        return s.man(k, x, z, 0, night=True, day=False, asleep=True)

    def folk(s, x, z, woman=False, temper='home', work=None, round_=None, bed=None):
        r = s.to(x, z)
        q = {'x': r[0], 'z': r[1], 'temper': temper, **({'woman': True} if woman else {}), **({'work': work} if work else {})}
        if round_: q['round'] = [s.to(*p) for p in [(x, z)] + round_]
        s.row['folk'].append(q)
        if bed:
            r = s.to(*s.bed(*bed))
            s.row['folk_night'].append({'x': r[0], 'z': r[1], 'asleep': True, 'temper': temper, **({'woman': True} if woman else {})})
        return s

    def chest(s, house, u, v, label, hidden=False, **within):
        r = s.to(*(s.inn(house, u, v) if house else (u, v)))
        s.row['chests'].append({'x': r[0], 'z': r[1], 'label': label, 'in': within, **({'hidden': True} if hidden else {})})
        return s

    def great(s, k, house, u, v, turn=0.):
        r = s.to(*(s.inn(house, u, v) if house else (u, v)))
        s.row['great'].append([k, *r, round(float(np.radians(turn)), 2)])
        return s

    def bar(s, house, how='bar', night=False, which=0):
        r = s.to(*s.door(house, 0., which))
        s.row['bars'].append([*r, how] + (['night'] if night else []))
        return s

    def ways(s, land, back, refuge, gather=None):
        """land: where his ship lies and which way he looks as he steps out of her; back: how he comes by land; refuge: where the people run."""
        s.row['land'], s.row['back'] = [*s.to(*land[:2]), round(float(np.radians(land[2])), 2)], [*s.to(*back[:2]), round(float(np.radians(back[2])), 2)]
        s.row['refuge'] = [s.to(*q) for q in refuge]
        if gather: s.row['gather'] = s.to(*gather)
        return s

    def props(s, *L):
        for n, x, z, t in L: s.p.put(n, x, z, t)
        return s


ALL = []


class Raided(farmyards.Yards):
    """What lies round the houses of a guarded place: cover to go from to, and room to fight in. A fence there is short and stands by a garden or a pen; no yard is shut in, for the men come from all sides and he goes where he likes."""
    fenced_in, climbs = True, .75

    def rails(s, h):
        if s.fenced_in: return super().rails(h)
        s.rail[h] = [f for f in s.fenced if s.own[s.cell(*f.mean(0))] == h and s.near[s.cell(*f.mean(0))] < 9]

    def lanes(s):
        if s.fenced_in: super().lanes()


class Within(Raided):
    """Within a palisade there is no room for fences."""
    fenced_in = False


def between(G, ground=None):
    """What lies round the houses, by rule and seed (yards.py), when all else of the place is said and the wild has grown. Nothing comes to stand where one of its men or its people stands or goes his round, where he lands, where they gather and hold
    their line, where they run to, before a door or a chest, nor within two steps of a palisade.
    ground: what was the place's own before (yards.kept); nothing is set down outside it."""
    row, o = G.row, np.array(G.at)
    at = lambda q: (o[0] + q[0], o[1] + q[1])
    clear, blocks, inside = [], [], None
    def line(P, r):
        if len(P) > 1: clear.extend((float(x), float(z), r) for x, z in along(np.array(P, float), .9)[:, :2])
    for q in row['men'] + row['night'] + row['folk'] + row['folk_night']:
        clear.append((*at((q['x'], q['z'])), 1.5))
        if q.get('round'): line([at(p) for p in q['round']] + [at(q['round'][0])], .95)
    for q in row['chests']: clear.append((*at((q['x'], q['z'])), 1.2))
    for q in row['great']: clear.append((*at(q[1:3]), 1.2))
    for q in row['bars']: clear.append((*at(q[:2]), 2.))
    for k, r in (('land', 4.), ('back', 3.), ('gather', 5.5), ('line', 6.5)):
        if k in row: clear.append((*at(row[k][:2]), r))
    clear += [(*at(q), 3.) for q in row['refuge']]
    for q in row.get('gates', []): clear.append((*at((q['x'], q['z'])), 6.))
    for q in row.get('towers', []): clear.append((*at(q[:2]), 3.2))
    for q in row.get('walls', []):
        P = [at(p) for p in q['pts']]
        inside = [tuple(map(float, p)) for p in P]
        line(P, 2.3)
    return farmyards.dress(G.p, ground=ground, maker=Within if inside else Raided, clear=clear, blocks=blocks, inside=inside)


def yards(ground):
    """Every guarded place but Vesterborg, whose lanes are a town's (south_town.py)."""
    for G in ALL:
        if G.id != 'vesterborg': between(G, ground.get(G.id.title()))


def beach(isle, x, z, way):
    """From a place inland to the sea, the way it is turned: where the water is a hand deep."""
    a = np.radians(way)
    while isle.y(x, z) > .15: x, z = x + np.sin(a) * .5, z + np.cos(a) * .5
    return float(x), float(z)


# ---------------------------------------------------------------- Skarvey

def skarvey(w, i):
    G = Guarded(w, i, 'skarvey', 'farm', (-634, -512), 1, r=26., plan='hunt', wealth=12, fits=0)
    G.house('hut', 'house', -638, -516, 70, like=27, what='fisher').house('store', 'store', -629, -522, 20)
    G.props(('netRack', -628, -510, 40), ('beachedBoat', -646.5, -500, 200), ('woodpile', -641.5, -510.6, 70), ('fishRack', -631, -503, 10))
    G.chest('hut', 1.6, -2.6, 'Open the chest', silver=3, leather=2).great('barrel', 'store', .6, -.6)
    x, z = G.door('hut', 2.5)
    G.man('axeman', x, z, 60, [(x + 9, z + 8), (-630, -517)]).man('axeman', *G.door('hut', 1.6), 70, night=True, day=False)
    G.ways((*beach(i, -640, -500, 250), 90), (-610, -528, 250), [(-606, -540)])

    # eight houses and an eel barrel; one silver spoon between them
    S = Guarded(w, i, 'skarvik', 'hamlet', (-560, -522), 2, r=54., plan='hunt', wealth=35, fits=0)
    S.house('tyge', 'house', -572, -533, 12, like=6, what='fisher').house('gro', 'city_narrow_2', -553, -537, -14, what='fisher').house('mid', 'city_poor_1', -566, -508, 150, what='fisher').house('west', 'house', -588, -520, 76, like=16, what='fisher')
    S.house('smoke', 'store', -561, -541, -4, like=1).house('nets', 'store', -536, -519, 262, like=3).house('byre', 'byre', -538, -541, 215, like=8).house('boats', 'boathouse', -548, -492, 178)
    S.p.hearth(-557, -519, seats=5)
    S.props(('fishRack', -574, -503, 20), ('fishRack', -577, -506, 24), ('netRack', -569.5, -494, 80), ('netRack', -559.6, -494, 96), ('brineTub', -546, -528, 0), ('well', -548, -512, 120), ('beachedBoat', -572, -487, 12), ('beachedBoat', -579, -488, -20), ('chest', -536.9, -521.6, 262))
    farmyard(S.p, list(S.lots.values()), .7, gone=True)
    for z in (-552, -560): i.field(-575 + (z + 552), z, 15, 7, 'plough', 6)
    S.chest('nets', -.9, -.7, 'Feel in the eel barrel', True, silver=9).chest('tyge', 2.6, -3.6, 'Open the chest', silver=4, salt=1)
    S.great('barrel', 'smoke', .5, -.7).great('sack', 'byre', 1., -1.4, 60).great('barrel', None, -546.6, -520.4, 110)
    S.man('farmer', -556, -515, 180, [(-568, -521), (-580, -512), (-552, -505)], night=True).man('axeman', *S.door('gro', 1.8), 0).man('spearman', -555, -487, 0)
    S.sleeper('axeman', 'west', 0).sleeper('spearman', 'tyge', 1)
    S.folk(-545, -526, True, 'home', 'interact', bed=('tyge', 0)).folk(-569, -524, False, 'fork', 'chop', bed=('west', 1)).folk(-562, -500, True, 'away', round_=[(-551, -504)], bed=('west', 2))
    S.bar('byre', 'lock').bar('tyge', 'bar', True)
    S.ways((*beach(i, -572, -482, 0), 180), (-618, -536, 90), [(-600, -556), (-532, -556), (-600, -498)])
    i.road([(-566, -482), (-562, -500), (-560, -514), (-566, -522), (-584, -512), (-610, -508), (-628, -505)], 1.8, 'earth', steep=.3, keep=False)
    i.path([(-556, -522), (-548, -532), (-540, -534)])
    hedge(i, [(-586, -546), (-566, -552), (-548, -552)], trees=.02)
    i.wood([(-660, -560), (-620, -585), (-600, -560), (-630, -540)], 'birch', .7)
    i.wild('heath', .5)


# ---------------------------------------------------------------- Lammey

def lammey(w, i):
    """She keeps her silver under the dogs. The smokehouse stands by itself, with its back to the wood."""
    i.level((-797, 380, 30.), edge=16.)
    A = Guarded(w, i, 'alderholt', 'farm', (-797, 380), 3, r=64., plan='hall', wealth=55, fits=2)
    A.house('hall', 'longhouse', -800, 366, 4, like=5).house('men', 'city_broad_1', -775, 377, 278).house('byre', 'byre', -820, 384, 96, like=4).house('barn', 'byre', -817, 396, 80, like=8).house('store', 'store', -780, 393, 215)
    A.house('smokehouse', 'city_poor_2', -846, 402, 60, y=None)
    A.house('dogs', 'lean', -787.5, 372.5, 20)
    A.p.hearth(-798, 379, seats=5)
    A.props(('well', -792, 388, 60), ('haystack_1', -826, 390, 0), ('haystack_1', -827.5, 394, 60), ('hayRack', -806, 398, 10), ('trough', -789.4, 376.2, 10), ('woodpile', -842, 397, 60), ('woodpile', -840.6, 398.6, 60), ('fishRack', -838, 407, 150), ('cart', -783, 386, 30), ('grindstone', -781, 371, 0))
    farmyard(A.p, [A.lots[k] for k in ('hall', 'men')], .8, gone=True)
    pen = [(-812, 402), (-786, 404), (-784, 424), (-810, 424)]
    i.fence(pen, [(-799, 403, 3.)])
    A.p.put('trough', -806, 410, 0)
    i.fence([(-835, 352), (-812, 348), (-806, 330), (-836, 326), (-850, 340)], [(-812, 348, 3.)])
    A.chest('dogs', .2, -.6, 'Feel under the dogs\' straw', True, silver=16).chest('hall', 9.0, -2.6, 'Open the chest', silver=6, leather=4)
    A.great('barrel', 'smokehouse', -1., -1.2).great('sack', 'smokehouse', 1., -1.6, 30).great('barrel', 'smokehouse', .9, .8).great('sack', 'store', .5, -.6).great('chest', 'hall', 9.6, .6, 270)
    A.man('axeman', *A.door('hall', 2.), 0, night=True).man('farmer', -806, 392, 40, [(-790, 398), (-778, 386), (-795, 384)]).man('spearman', -836, 392, 100, [(-826, 380), (-812, 378), (-838, 398)], night=True).man('farmer', *A.door('men', 2.), 280)
    A.sleeper('farmer', 'hall', 1).sleeper('farmer', 'men', 0)
    A.folk(-791, 390, True, 'home', 'interact', bed=('hall', 0)).folk(-803, 406, False, 'fork', None, [(-794, 410)], bed=('men', 1)).folk(-786, 380, True, 'away', bed=('hall', 2))
    A.bar('store', 'lock').bar('hall', 'bar', True)
    A.ways((*beach(i, -815, 440, 0), 180), (-868, 408, 90), [(-760, 350), (-870, 420), (-808, 318)], gather=A.door('hall', 4.5))
    i.road([beach(i, -815, 440, 0), (-815, 440), (-820, 414), (-808, 390), (-799, 384)], 2.4, 'earth', steep=.25, keep=False)
    i.road([(-799, 384), (-776, 398), (-748, 404), (-732, 396)], 2.2, 'earth', steep=.25, keep=False)
    i.path([(-808, 390), (-828, 398), (-840, 404)])
    i.field(-764, 408, 26, 18, 'plough', 10); i.field(-752, 376, 24, 22, 'hay', -20); i.field(-850, 372, 26, 20, 'hay', 30)
    hedge(i, [(-782, 420), (-760, 424), (-742, 418)]); hedge(i, [(-770, 358), (-742, 356)]); hedge(i, [(-866, 366), (-862, 386)])
    i.wood([(-880, 400), (-862, 440), (-846, 430), (-852, 412), (-866, 396)], 'leaf', .9)
    i.wood([(-900, 330), (-870, 310), (-850, 330), (-880, 356)], 'leaf', .6)
    i.wild('meadow', .8)


# ---------------------------------------------------------------- Kirkey

def kirkey(w, i):
    """One church, one path, and the sea all round. It is never locked; the cellar is behind it, dug into the hill. The church is older and poorer than the town's and lies as churches do, its altar to the east;
    folk go in on the south side."""
    y = i.level((738, 492, 21.), edge=12.)
    K = Guarded(w, i, 'kirkholm', 'farm', (738, 494), 4, r=54., plan='hunt', wealth=80, fits=3)
    kit.special(w, K.p, 'oldchurch', 738.2, 489.6, 270, y=y, name='church', what='priest')
    K.lots['church'] = K.p.lots[-1]
    K.house('priests', 'city_broad_2', 716, 503, 60, what='priest').house('guest', 'city_narrow_4', 762, 505, 285, what='farmer')
    i.level(Box(742, 470, 7, 7, 0), y - 2.2, edge=2.)
    K.house('cellar', 'store', 742, 470, 180, y=y - 2.2)
    K.props(('runestone_2', 733, 504, 0), ('bench', 740.6, 494.6, 0), ('well', 728, 510, 200), ('kitchenPlot', 707, 498, 60), ('kitchenPlot', 708.6, 494.6, 60), ('beeSkeps', 713, 492, 30))
    for u, v, t in ((752, 502, 5), (755, 498, -8), (749.5, 505, 12), (757, 503.5, 0), (746, 507, 8), (753, 507.6, -5)): i.put(any_('graveMound_1', 'graveMound_2'), u, v, t, .6)
    i.wall([(724, 512), (745, 514), (764, 512)], 'low'); i.wall([(768, 498), (766, 480), (754, 474)], 'low')
    K.chest('church', .46, -8.92, 'Take the silver from the altar', silver=26).chest('cellar', -.8, -.8, 'Feel behind the casks', True, silver=14).chest('priests', 2.4, -1.6, 'Open the chest', silver=4, leather=2)
    K.row['chests'][0]['shape'] = 'chalice'          # it stands on the altar and is seen (raid_dress.gd); the cross beside it is in raid_places.gd
    K.great('chest', 'church', 1.5, -6.9, 180).great('barrel', 'cellar', .7, -.7).great('barrel', 'cellar', .7, .5).great('crate', 'church', 2.75, 4.45, 180)
    x, z = K.door('church', 2.4)
    K.man('spearman', x, z, 0, [(752, 494), (762, 496), (744, 504)], night=True)
    K.row['hill'] = {'after': 180, 'at': K.to(676, 476), 'men': ['axeman', 'spearman', 'axeman', 'farmer', 'farmer']}      # those who come from over the hill when they have heard the bell
    K.folk(x + 3, z + 1.6, False, 'pray', None, bed=('priests', 0)).folk(712, 497, False, 'home', 'interact', bed=('priests', 1)).folk(735, 509, False, 'away', None, [(745, 509)], bed=('guest', 0))
    K.ways((*beach(i, 752, 455, 180), 0), (690, 505, 90), [(690, 470), (800, 470)])
    i.road([beach(i, 752, 455, 180), (752, 455), (757, 474), (758, 492), (748, 498), (738, 498), (734.8, 495.6)], 2., 'gravel', steep=.35, keep=False)
    i.path([(738, 499), (729, 496), (730.6, 489.6)])
    i.path([(738, 500), (722, 508), (700, 498), (676, 480), (664, 474)])
    i.field(698, 474, 22, 14, 'plough', -8)
    hedge(i, [(684, 484), (710, 486)], trees=.03)
    i.put('varde', 806, 474, 0)
    i.wood([(772, 520), (790, 506), (786, 486), (772, 500)], 'leaf', .7); i.wood([(676, 456), (700, 452), (694, 462)], 'birch', .8)
    i.wild('meadow', .6)


# ---------------------------------------------------------------- Havrey

def havrey(w, i):
    """Oats to the edge of the cliffs; two men and a horn; all the tribute they never sent is in the storehouse."""
    H = Guarded(w, i, 'havrestad', 'village', (806, -240), 5, r=84., plan='hall', wealth=95, fits=4)
    i.level((806, -246, 26.), edge=22.)
    H.house('hall', 'longhouse', 806, -264, 3, like=5).house('tribute', 'city_merchant_1', 834, -250, 286, what='merchant').house('asser', 'city_broad_1', 780, -254, 60).house('tola', 'city_narrow_1', 828, -224, 240)
    H.house('north', 'city_narrow_3', 782, -276, 40).house('smith', 'smithy', 786, -232, 100, like=9, what='smith').house('byre', 'byre', 830, -270, 210, like=4).house('low', 'city_poor_1', 800, -214, 190).house('store', 'store', 838, -236, 270).house('west', 'city_broad_2', 764, -238, 84)
    H.p.hearth(806, -245, size=1.35, seats=7)
    H.props(('well', 816, -236, 40), ('stall_1', 796, -238, 100), ('dragonPost', 799, -257, 0), ('dragonPost', 813, -257, 0), ('haystack_1', 838, -276, 0), ('haystack_1', 841, -272, 0), ('cart', 822, -254, 70), ('woodshed', 776, -266, 60), ('hayRack', 822, -280, 10), ('scarecrow', 868, -262, 0))
    farmyard(H.p, [H.lots[k] for k in ('hall', 'asser', 'tola', 'north', 'low', 'west')], .8, gone=True)
    H.chest('hall', 9., -2.6, 'Open the chest', silver=12, leather=3).chest('tribute', 2.8, .4, 'Open the tribute chest', silver=22, copperBar=2).chest('asser', -4.6, -1.8, 'Feel under the rug', True, silver=8)
    H.great('chest', 'tribute', -1., -3.4).great('crate', 'tribute', 1.4, -4.6, 20).great('sack', 'tribute', -2.3, 1.2).great('sack', 'tribute', 2.4, 3.4, 80).great('barrel', 'store', .6, -.6).great('chest', 'hall', 9.4, .8, 270)
    H.man('sword', *H.door('tribute', 2.2), 286, night=True).man('spearman', 794, -224, 200, [(808, -226), (822, -232), (812, -244)], night=True).man('axeman', *H.door('hall', 2.4), 0).man('farmer', 776, -244, 200, [(788, -262), (770, -262)])
    H.man('farmer', 846, -258, 90, [(842, -278), (858, -262)]).man('archer', 799, -252, 0).man('captain', 811, -252, 180)
    for k, h, n in (('captain', 'hall', 0), ('axeman', 'hall', 1), ('archer', 'hall', 2), ('farmer', 'asser', 0), ('farmer', 'north', 0)): H.sleeper(k, h, n)
    H.folk(800, -236, True, 'home', 'interact', bed=('asser', 1)).folk(818, -233, True, 'home', None, [(812, -230)], bed=('tola', 0)).folk(858, -250, False, 'fork', None, [(866, -244)], bed=('west', 0)).folk(788, -238, False, 'fork', 'hammer', bed=('north', 1)).folk(772, -248, True, 'away', bed=('west', 1)).folk(804, -220, False, 'away', bed=('low', 0))
    H.bar('tribute', 'lock').bar('hall', 'bar', True).bar('store', 'lock')
    x, z = beach(i, 772, -206, 235)
    H.ways((x, z, 60), (872, -300, 240), [(870, -210), (760, -300), (880, -290)], gather=H.door('hall', 5.))
    i.road([(x, z), (772, -206), (784, -220), (800, -230), (806, -241)], 2.6, 'earth', steep=.22, keep=False)
    i.road([(806, -241), (826, -240), (846, -244), (880, -232), (912, -196), (930, -160)], 2.4, 'earth', steep=.22, keep=False)
    i.road([(800, -240), (770, -246), (740, -272), (728, -300)], 2.2, 'earth', steep=.22, keep=False)
    for x, z, a, wd, dp in ((868, -262, 80, 30, 22), (882, -214, 30, 30, 20), (846, -206, 35, 26, 18), (858, -300, 80, 26, 20), (752, -292, 40, 28, 18), (900, -170, 40, 26, 20)): i.field(x, z, wd, dp, 'plough', a)
    hedge(i, [(850, -230), (866, -222), (872, -204)]); hedge(i, [(846, -284), (848, -306)]); hedge(i, [(770, -290), (776, -306), (758, -314)]); hedge(i, [(886, -188), (912, -176)])
    i.wood([(730, -326), (780, -338), (800, -316), (770, -320), (736, -308)], 'birch', .8); i.wood([(930, -140), (960, -120), (940, -110), (900, -120), (880, -140)], 'leaf', .7)
    i.put('varde', 926, -330, 0)
    i.wild('meadow', .6)


# ---------------------------------------------------------------- Torgnes, on Akkerey's east arm

def torgnes(w, i):
    """A trading post behind pointed logs. Its gate is shut at dusk; the fence only goes nearly round: at the back, to the north-east, a stretch has fallen. Frode keeps the jarl's tenth in his own cellar, dug into the bank behind his house."""
    cx, cz = 466, -104
    y = i.level((cx, cz, 30.), edge=14.)
    T = Guarded(w, i, 'torgnes', 'post', (cx, cz), 6, r=60., plan='gate', wealth=140, fits=6)
    T.house('frode', 'city_merchant_1', cx - 2, cz - 17, 4, what='merchant').house('hall', 'city_broad_2', cx + 18, cz - 4, 285, what='merchant').house('ware', 'city_merchant_2', cx - 18, cz - 6, 82, what='merchant').house('store', 'store', cx - 16, cz + 9, 110, like=11).house('store2', 'store', cx + 14, cz + 13, 230, like=15).house('smith', 'smithy', cx + 16, cz - 18, 220, like=9, what='smith')
    T.house('cellar', 'store', cx + 7, cz - 21, 268, y=y - .9)
    T.p.hearth(cx, cz + 1, seats=5)
    T.props(('stall_1', cx - 7, cz + 8, 160), ('stall_2', cx + 6, cz + 7, 200), ('stall_1', cx - 9, cz - 1, 90), ('well', cx + 8, cz + 1, 20), ('cart', cx - 5, cz + 15, 10), ('lantern', cx + 4.4, cz + 27, 180), ('lantern', cx - 4.4, cz + 27, 180), ('trough', cx + 11, cz + 18, 40))
    heap(T.p, cx - 12, cz + 14, GOODS, 1.8, 6); heap(T.p, cx + 11, cz - 10, GOODS, 1.5, 5); heap(T.p, cx - 11, cz - 12, GOODS, 1.4, 4)
    L = [(3, 28), (14, 26.5), (25, 17), (29, 3), (27, -12), (17, -25), (4, -30.5), (-10, -29), (-22, -21), (-29, -7), (-27, 10), (-16, 23), (-3, 28)]
    T.row['walls'] = [{'pts': [list(map(float, q)) for q in L], 'low': [4, .30, .72]}]      # its fifth leg, north-east: the fallen stretch
    T.row['gates'], T.row['towers'] = [{'x': 0., 'z': 28., 'w': 4.6, 'open': True}], [[-9.5, 20.5, 180.], [18.5, -17., 40.]]
    i.busy |= near_line(i.x, i.z, run([(cx + q[0], cz + q[1]) for q in L], False, 1.), 4)[0] < 1.6
    T.chest('cellar', -.8, -.7, 'Feel behind the casks: the jarl\'s tenth', True, silver=30, copperBar=3).chest('frode', 2.8, .4, 'Open the chest', silver=14, copperBar=1).chest('ware', -2., -3.6, 'Open the chest', silver=8, salt=4).chest('hall', 4.4, -1.8, 'Open the chest', silver=6, leather=4)
    T.great('chest', 'frode', -1.2, -3.4).great('crate', 'frode', 1.4, -4.6, 15).great('sack', 'store', .5, -.6).great('barrel', 'store', -.6, .4).great('crate', 'store2', .4, -.5).great('barrel', 'store2', -.7, .5).great('barrel', None, cx + 11, cz - 8, 0).great('sack', None, cx - 14, cz + 12, 50)
    T.man('spearman', cx - 2.6, cz + 30, 0, night=True).man('spearman', cx + 2.6, cz + 30, 0).man('archer', cx - 9.5, cz + 20.5, 0, night=True).man('archer', cx + 18.5, cz - 17, 40).man('sword', *T.door('frode', 2.4), 0, night=True).man('axeman', cx - 8, cz + 4, 90, [(cx + 6, cz + 12), (cx + 10, cz - 6), (cx - 10, cz - 8)], night=True)
    T.man('axeman', cx + 12, cz + 6, 180).man('spearman', cx - 14, cz + 2, 90, [(cx - 14, cz - 16), (cx - 4, cz - 25), (cx + 8, cz - 26)]).man('captain', cx + 3, cz - 6, 0).man('axeman', cx - 3, cz + 10, 0).man('sword', cx + 9, cz + 12, 200)
    for k, h, n in (('captain', 'frode', 0), ('axeman', 'hall', 0), ('axeman', 'hall', 1), ('spearman', 'hall', 2), ('spearman', 'ware', 0), ('archer', 'ware', 1), ('sword', 'frode', 1)):
        if T.lots[h][0]['beds']: T.sleeper(k, h, n)
        else: T.man(k, *T.inn(h, rng.uniform(-1.5, 1.5), rng.uniform(-2, 2)), 0, night=True, day=False)
    T.folk(cx - 7, cz + 6.6, False, 'home', 'interact').folk(cx + 6, cz + 5.6, True, 'home', 'interact').folk(cx - 10.4, cz - 1, True, 'away', 'interact').folk(cx - 5, cz + 13, False, 'fork').folk(cx + 9, cz - 1, True, 'home').folk(cx + 2, cz + 9, False, 'away', None, [(cx - 4, cz + 4)])
    T.bar('store', 'lock').bar('store2', 'lock').bar('frode', 'bar', True).bar('cellar', 'lock').bar('ware', 'lock', True)
    # the jetty in the west, where the bay is still
    x, z = 420., -92.
    while i.y(x, z) > .75: x -= .5
    T.p.jetty(x + 1.5, z, 270, 18, boats=[('small', 1, 8), ('big', -1, 11)])
    T.row['line'] = [0., 26.5, 0., 5]
    T.ways((x - 2, z + 24, 90), (496, -138, 215), [(500, -60), (440, -140), (500, -150)], gather=(cx, cz + 22))
    i.road([(470, -70), (467, -74)], 3., 'gravel', keep=False)
    i.road([(467, -73), (446, -72), (430, -84), (x + 1.5, z)], 2.4, 'gravel', steep=.2, keep=False)
    return T


# ---------------------------------------------------------------- Vestrey: a town with a wall of its own

RING = [(-1196, 62), (-1222, 60), (-1250, 48), (-1264, 26), (-1262, 0), (-1248, -26), (-1222, -42), (-1192, -46), (-1162, -38), (-1140, -18), (-1130, 8), (-1136, 34), (-1158, 54), (-1180, 61)]
RING_ON = [(-1226, 58, 'half'), (-1256, 38, 'water'), (-1264, 8, 'drum'), (-1244, -31, 'cone'), (-1206, -46, 'half'), (-1168, -41, 'roofed'), (-1140, -18, 'drum'), (-1130, 8, 'saddle'), (-1140, 40, 'half'), (-1170, 59, 'cone')]


def rise(x, z):
    """How high the town lies: at its water gate a man's height over the sea, and up from there to the hall in the north-east."""
    d = np.hypot(np.asarray(x) + 1256, np.asarray(z) - 40)
    return 2.7 + 5.6 * ss(14, 112, d)


def vestrey(w, i):
    """Hemming's men are paid by the month, and it has been two. The fish go in by the water gate."""
    c = (-1196, 6)
    d = deep_in(i.x, i.z, RING, 30.)
    i._lay(ss(-20, 3, d), rise(i.x, i.z))
    P = rampart.even(rampart.follow([(-1196, 62)] + RING[1:], RING_ON, lambda x, z: float(rise(x, z)), 1, 'saddle', y=float(rise(-1196, 62)), closed=True, plain=3, seed=9))
    print('Vesterborg: %d pieces of wall, its ring closes within %.3f m, a tower turned %.1f degrees at most; it ends %.1f m from the height it began at' % (len(P), *P[0]['miss'][:2], abs(P[-1]['y'] + rampart.STEP * max(0, P[-1]['step']) - P[0]['y'])))
    # the ground under the wall is as high as its foot
    for q in P:
        half = rampart.SPAN.get(q['k'], 6.) / 2
        a = i._win(q['x'], q['z'], half + 5)
        cs, sn = np.cos(q['h']), np.sin(q['h'])
        u, v = (i.x[a] - q['x']) * cs + (i.z[a] - q['z']) * sn, -(i.x[a] - q['x']) * sn + (i.z[a] - q['z']) * cs
        f = (np.abs(u) <= half + .3) & (np.abs(v) < (3.1 if q['k'] == 'length' else 5.2))
        y = q['y'] + (rampart.STEP * np.clip(q['step'] * u / 6 + .5, 0, 1) if q['step'] else 0.) - .1
        i.H[a], i.kept[a] = np.where(f, y, i.H[a]), np.where(f, 1, i.kept[a])
        i.busy[a] |= f
    g = next(q for q in P if q['k'] == 'water')
    ax = rampart.yaw(g)
    out = np.array([np.sin(ax), np.cos(ax)])
    m = np.array([g['x'], g['z']])
    sea = m + out * 8
    while i.y(*sea) > -1.2 and np.hypot(*(sea - m)) < 70: sea = sea + out
    canal, pool = Line([tuple(m - out * 12), tuple(m), tuple(sea)], 5.4), (*(m - out * 17), 9.)
    i.kept[deep_in(i.x, i.z, canal, 8.) > -1.2] = 0
    i.dig(canal, -2., 1.4); i.dig(pool, -2., 2.)
    i.kept[(deep_in(i.x, i.z, canal, 8.) > -1.5) | (deep_in(i.x, i.z, pool, 8.) > -1.5)] = 1
    i.busy |= (deep_in(i.x, i.z, canal, 8.) > -1.5) | (deep_in(i.x, i.z, pool, 8.) > -1.5)

    V = Guarded(w, i, 'vesterborg', 'town', c, 7, r=92., plan='gate', wealth=250, fits=10)
    s, e = P[0], next(q for q in P if q['k'] == 'saddle' and q is not P[0])
    way = lambda q, k: tuple(np.array([q['x'], q['z']]) + k * np.array([np.sin(rampart.yaw(q)), np.cos(rampart.yaw(q))]))
    main = [way(s, 7), way(s, 0), way(s, -6), (-1198, 40), (-1202, 24), (-1194, 8), (-1184, -8), (-1180, -18)]
    lane = [(-1194, 8), (-1172, 6), (-1152, 8), way(e, -6), way(e, 0), way(e, 7)]
    fish = [(-1202, 24), (-1222, 22), (-1234, 14), (-1236, -4), (-1222, -20), (-1200, -26), (-1180, -20)]
    for r, q, k in ((main, 4., 'cobble'), (lane, 3.6, 'cobble'), (fish, 3.4, 'earth')): i.road(r, q, k, steep=.24, edge=2.)
    i.paint('cobble', (-1194, 8, 9.), 1.5)
    V.house('hall', 'longhouse', -1180, -28, 2, like=5).house('guards', 'city_broad_1', -1158, -20, 300).house('church', 'house', -1204, -10, 100, like=10, what='merchant')
    V.p.hearth(-1188, 4, seats=4, size=1.1)
    L = []
    for line, side, K in ((main[2:], 1, ('city_narrow_1', 'city_tall_1', 'city_merchant_1')), (main[2:], -1, ('city_poor_1', 'city_narrow_3', 'city_tall_2')), (lane[:4], 1, ('city_broad_2', 'city_narrow_2', 'store')), (lane[:4], -1, ('city_merchant_2', 'city_poor_2', 'city_narrow_4')),
                          (fish, -1, ('store', 'city_narrow_2', 'city_poor_1', 'city_narrow_1', 'city_tall_3', 'store')), (fish, 1, ('city_poor_2', 'city_narrow_4', 'byre'))):
        L += houses(V.p, line, K, side, back=(.4, 1.6), gap=(1.4, 4.), start=1.5, turn=5., what=('merchant', 'fisher', 'smith', 'weaver'))
    for k, q in enumerate(L): V.lots[f'h{k}'] = q
    farmyard(V.p, L, .35)
    V.props(('well', -1199, 14, 40), ('stall_1', -1194.6, .4, 14), ('stall_2', -1199, 2, 60), ('stall_1', -1201, 7, 95), ('dragonPost', -1184, -21, 0), ('dragonPost', -1176, -21, 0), ('netRack', -1236, 34, 30), ('fishRack', -1228, 38, 100), ('cart', -1186, 17, 80), ('brineTub', -1230, 32, 0))
    heap(V.p, -1226, 32, GOODS, 1.6, 5)
    rich = [k for k, q in V.lots.items() if k[0] == 'h' and q[0]['rooms'] and any(t[0].startswith('city_') for t in q[0]['things'][:1])]
    V.chest('hall', 9.2, -2.6, "Open Hemming's chest", silver=34, copperBar=4, ironBar=2).chest('guards', 4., -1.8, 'Feel under the straw: their pay', True, silver=18)
    for k, (h, n) in enumerate(zip(rich, (12, 9, 8, 7, 6, 5))): V.chest(h, float(rng.uniform(-1.2, 1.2)), -float(V.lots[h][0]['d'] * .30), 'Open the chest', silver=n, **({'copperBar': 1} if k < 2 else {'salt': 1}))
    V.great('chest', 'hall', 9.6, .6, 270).great('chest', 'hall', -9.4, -1.8, 90).great('crate', 'guards', -4, -1.6)
    for h in rich[:5]: V.great(any_('sack', 'barrel', 'crate'), h, float(rng.uniform(-1.2, 1.2)), float(rng.uniform(-1.5, .5)), 0)
    gx, gz = way(s, 9)
    V.man('spearman', gx - 2.2, gz, 0, night=True).man('spearman', gx + 2.2, gz, 0, night=True).man('sword', *way(s, -8), 0).man('spearman', *(np.array(way(e, 9)) + (0, 2)), 90, night=True).man('spearman', *(np.array(way(e, 9)) - (0, 2)), 90)
    V.man('captain', *V.door('hall', 3.), 0).man('sword', *V.door('hall', 2., 0), 0, night=True).man('sword', -1174, -20, 0).man('axeman', *V.door('guards', 2.), 300, night=True).man('axeman', -1160, -8, 200)
    V.man('axeman', -1200, 18, 0, [(-1194, 8), (-1184, -10), (-1172, 6), (-1156, 8)], night=True).man('spearman', -1222, 20, 270, [(-1235, 12), (-1236, -4), (-1222, -19), (-1202, -25)], night=True).man('archer', -1190, 6, 180).man('archer', *V.door('hall', 5.), 0).man('axeman', -1230, 30, 250, night=True)
    for k in range(9): V.man(('axeman', 'spearman', 'farmer', 'archer', 'sword')[k % 5], -1194 + 12 * np.cos(k * .7), 6 + 9 * np.sin(k * .7), float(rng.uniform(0, 360)))
    beds = [(h, n) for h in ('hall', 'guards') for n in range(len(V.lots[h][0]['beds']))]
    for (h, n), k in zip(beds, ('captain', 'sword', 'sword', 'archer', 'axeman', 'spearman', 'archer', 'axeman')): V.sleeper(k, h, n)
    free = [(h, n) for h in V.lots if h[0] == 'h' for n in range(len(V.lots[h][0]['beds']))]
    for k in range(12):
        a = rng.uniform(0, 2 * np.pi)
        b = free[k % len(free)] if free else None
        V.folk(-1196 + 14 * np.cos(a), 8 + 11 * np.sin(a), k % 2 == 0, ('home', 'away', 'fork', 'home')[k % 4], 'interact' if k < 3 else None, [(-1196 + rng.uniform(-14, 14), 8 + rng.uniform(-10, 14))] if k > 4 else None, bed=b)
    V.bar('hall', 'bar', True).bar('guards', 'bar', True)
    x, z = beach(i, *way(s, 10), 0)
    V.row['line'] = [*V.to(*way(s, -4)), 0., 6]
    V.ways((x + 14, beach(i, x + 14, z - 12, 0)[1], 180), (-1100, 30, 270), [(-1150, -60), (-1230, -60), (-1110, -20)], gather=way(s, -9))
    i.road([way(s, 6), way(s, 12), (x, z)], 3.6, 'gravel', steep=.25, keep=False)
    i.road([way(e, 6), way(e, 16), (-1108, 14), (-1100, 24)], 3., 'gravel', steep=.25, keep=False)
    i.road([way(e, 14), (-1116, -20), (-1140, -56), (-1190, -80), (-1240, -110), (-1262, -180), (-1250, -240)], 2.4, 'earth', steep=.22, keep=False)
    for x, z, a, wd, dp, k in ((-1170, -76, 15, 30, 18, 'plough'), (-1210, -118, 20, 32, 22, 'hay'), (-1286, -150, 70, 30, 20, 'plough'), (-1150, -110, 40, 26, 18, 'plough')): i.field(x, z, wd, dp, k, a)
    hedge(i, [(-1150, -72), (-1186, -92), (-1236, -120)]); hedge(i, [(-1274, -140), (-1272, -180)])
    orchard(i, -1300, -40, 10, 4, 5)
    i.wood([(-1310, -110), (-1350, -90), (-1370, -150), (-1330, -230), (-1290, -220), (-1300, -160)], 'leaf', .8); i.wood([(-1320, 10), (-1350, 40), (-1330, 70), (-1300, 50), (-1296, 14)], 'leaf', .8); i.wood([(-1210, -240), (-1230, -200), (-1190, -180), (-1160, -190)], 'birch', .8)
    i.wild('meadow', .6)
    def stand():
        rampart.build(w, i, P, V.p, up=[(-1196 - 12, 60), (-1132, 18)])
    return stand


# ---------------------------------------------------------------- Alfric's other two ships (quest.alfric)

def wreck(w, i, x, z, way, turn, size, heel, key, small=False):
    """An old ship on a lonely shore, half in the sand and half in the sea: her ribs up, sand and weed in her. From inland (x, z) to the sea, the way it is turned; turn: how she lies; heel: how far over, in degrees. The mark is where a chest would lie, a step from her side on the dry."""
    a, o = np.radians(way), np.array([np.sin(np.radians(way)), np.cos(np.radians(way))])
    p = np.array([x, z], float)
    while i.y(*p) > -.42: p = p + o * .25
    t, h, d = np.radians(turn), np.radians(heel), np.radians(4. if small else -5.)
    X, Y, Z = np.array([np.cos(t), 0, -np.sin(t)]), np.array([0, 1., 0]), np.array([np.sin(t), 0, np.cos(t)])
    Z, Y = Z * np.cos(d) + Y * np.sin(d), Y * np.cos(d) - Z * np.sin(d)          # her stem up, her stern down
    X, Y = X * np.cos(h) + Y * np.sin(h), Y * np.cos(h) - X * np.sin(h)          # and over on one side
    def later():
        y = i.y(*p) - .42 * size
        w.row('karve_ribs' if not small else 'karve_keel', [*(X * size), *(Y * size), *(Z * size)], (p[0], y, p[1]), (.72, .70, .66))
        for k in np.linspace(-3.6, 3.4, 6): w.solids.append([round(float(p[0] + Z[0] * k * size), 3), round(float(p[1] + Z[2] * k * size), 3), .55 * size, round(y + .9 * size, 3), -99., 'boat', -1.])
    at = lambda u, v: (float(p[0] + np.cos(t) * u + np.sin(t) * v), float(p[1] - np.sin(t) * u + np.cos(t) * v))
    for n, u, v, r, s in (('kelpHeap', .3, -1.6, 20, 1.3), ('kelpHeap', -.5, 1.8, 130, 1.1), ('kelpHeap', 2.6 * size, .6, 250, 1.5), ('driftwood', -2.9 * size, 2.2, 70, 1.2), ('driftwood', 2.4 * size, -3.6, 160, 1.), ('barrel2', -2.6 * size, -2.4, 40, .95), ('looseStone', 1.8, 4.2, 0, 1.2)):
        i.put(n, *at(u, v), r + turn, s)
    q = p.copy()
    while i.y(*q) < .12: q = q - o * .25
    q = q + np.array([o[1], -o[0]]) * 1.5
    w.mark(key, float(q[0]), float(q[1]), 6)
    i.clear((float(p[0]), float(p[1]), 9.))
    return later

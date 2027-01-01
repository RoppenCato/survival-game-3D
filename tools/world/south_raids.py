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
        s.w, s.isle, s.id, s.at, s.lots, s.now = w, isle, id, at, {}, {}          # (now: what stands in a house's place since anew)
        s.zone = 'village'                                             # which roofs its houses have (south_kit.COVERS)
        s.p = isle.place(id if name is None else name, role, *at, r=r)
        s.row = {'rung': rung, 'at': [round(float(at[0]), 2), round(float(at[1]), 2)], 'seed': rung * 7, 'chests': [], 'great': [], 'men': [], 'night': [], 'folk': [], 'folk_night': [], 'bars': [], 'refuge': [], **row}
        w.about.setdefault('raids', {})[id] = s.row
        ALL.append(s)

    def to(s, x, z): return [round(float(x - s.at[0]), 2), round(float(z - s.at[1]), 2)]

    def house(s, name, kind, x, z, turn, new=None, **o):
        """new: a house of the villages' own kit in its place (tools/world/homes.py). Its size, its doors, its floor and its beds are that one's within a metre, and all that is said of the place in the house's own metres (inn, door, bed, chest, bar) is reckoned
        from the old one, so that what there is to take and who guards it stand to a hand where they stood: the raids are balanced on it."""
        if kind.startswith('city_'): kind = kit.clad(s.w, kind, x, z, s.zone)
        o.setdefault('what', 'farmer')
        turn += float(rng.uniform(-4, 4))
        if new: s.lots[name] = s.p.instead(kind, new, x, z, turn, **o)
        else:
            s.p.house(kind, x, z, turn, **o)
            s.lots[name] = s.p.lots[-1]
        return s

    def before(s): return [g.copy() for g in (s.isle.H, s.isle.kept, s.isle.busy)], len(s.isle.lots), len(s.p.lots)

    def anew(s, was, other):
        """Other houses in the places of those that stand, their doors where those had theirs. was: how it lay before any house was set down (before()). other: name: (its kind, {new: a house of the villages' own kit, or zone: its roofs, or nothing}).
        The row is still reckoned by the old ones, their beds too, for this raid is weighed to the last man; in the game each lies down in the nearest bed there is (raid_men.gd, _to_bed), a metre from there."""
        i = s.isle
        i.H, i.kept, i.busy = was[0]
        del i.lots[was[1]:], s.p.lots[was[2]:]
        for name, (B, x, z, _, a, _, o) in s.lots.items():
            kind, q = other[name]
            kind, t = kit.clad(s.w, kind, x, z, q.get('zone', s.zone)) if kind.startswith('city_') else kind, float(np.degrees(a))
            if 'new' in q: s.now[name] = s.p.instead(kind, q['new'], x, z, t, like=B['n'], **{k: v for k, v in o.items() if k != 'like'})
            else: s.p.house(kind, x, z, t, like=B['n'], **{k: v for k, v in o.items() if k != 'like'})
        return s

    def inn(s, name, u, v):
        """A spot in a house: u to the right as one looks out of its door, v toward the door."""
        q = s.lots[name]
        m = spun(u, v, q[4])
        return float(q[1] + m[0]), float(q[2] + m[1])

    def spot(s, name, u, v, r, now=False):
        """The nearest spot to there on a new house's floor, in the same room, where something so broad stands free: the beds and tables are not where the old one's were. now: also in one of those that stand there anew (anew)."""
        q = (s.now.get(name) if now else None) or s.lots.get(name)
        if not name or 'new' not in q[0]: return u, v
        B, du, dv = q[0]['new']
        own, L = set(B['row']['shapes']), []
        for t in B['things']:
            if t[0] in own or t[0] == 'home_leaf' or t[16] > .5: continue
            m, b = np.array(t[1:10], float).reshape(3, 3), s.w.stock.box(t[0])
            k = np.linalg.norm(m, axis=1)
            if t[11] + b[4] * k[1] > .95 + B['row']['floor'] or t[11] + b[5] * k[1] < .14 + B['row']['floor']: continue      # what hangs, and what lies flat
            L.append((np.array([t[10], t[12]]), m[0, [0, 2]] / k[0], m[2, [0, 2]] / k[2], np.array(b[:4]) * [k[0], k[0], k[2], k[2]]))
        W = [(np.array(w[:2], float), np.array(w[2:4], float), w[4] / 2) for w in B['walls'] if w[5] > B['row']['floor'] + .4 and w[6] < B['row']['floor'] + .9]
        D = [np.array([d['x'], d['z']]) for d in B.get('doors') or [B['door']]]
        w, d = B['w'] / 2, B['d'] / 2
        def room(p):
            o = min([9.] + [np.hypot(max(b[0] - (p - at) @ e, 0., (p - at) @ e - b[1]), max(b[2] - (p - at) @ f, 0., (p - at) @ f - b[3])) for at, e, f, b in L])
            for a, c, t in W:
                n = np.clip((p - a) @ (c - a) / max((c - a) @ (c - a), 1e-6), 0, 1)
                o = min(o, np.hypot(*(a + n * (c - a) - p)) - t)
            return min(o, w - abs(p[0]), d - abs(p[1]), min(np.hypot(*(p - q)) - .75 for q in D))
        at = np.array([u - du, v - dv])
        P = [at + [i * .1, j * .1] for i in range(-25, 26) for j in range(-25, 26)]
        def through(p):          # whether a wall lies between there and here
            for a, c, _ in W:
                e, g = c - a, p - at
                k = e[0] * g[1] - e[1] * g[0]
                if abs(k) > 1e-9 and 0 <= ((at - a)[0] * g[1] - (at - a)[1] * g[0]) / k <= 1 and 0 <= ((at - a)[0] * e[1] - (at - a)[1] * e[0]) / k <= 1: return True
            return False
        free = [p for p in P if room(p) >= r and not (now and through(p))]
        if not free: raise SystemExit(f'{s.id}, {name}: nothing {2 * r} m broad stands free within 2.5 m of {u}, {v}')
        p = min(free, key=lambda p: np.hypot(*(p - at)))
        if np.hypot(*(p - at)) > .05: print(f'   {s.id}, {name}: what lay at {u:.1f}, {v:.1f} lies {np.hypot(*(p - at)):.1f} m off')
        return (u, v) if room(at) >= r else (float(p[0] + du), float(p[1] + dv))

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
        if not hidden: u, v = s.spot(house, u, v, .42)
        r = s.to(*(s.inn(house, u, v) if house else (u, v)))
        s.row['chests'].append({'x': r[0], 'z': r[1], 'label': label, 'in': within, **({'hidden': True} if hidden else {})})
        return s

    def great(s, k, house, u, v, turn=0., now=False):
        u, v = s.spot(house, u, v, .45 if k == 'chest' else .36, now)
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
    tidy = False            # the wild's boulders and trees stay: they are cover to go to and bend the ways, and the places are weighed with them
    through = True          # every fence is of rails, which one sees through: a wall of stones or wattle hides who goes bent, and these places are weighed without that (raid_cover.gd)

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


def reached():
    """Nobody and nothing to take may stand in a house one cannot enter (Torgnes' storehouse was one: its chest, its lock and two of its night men, and the raider ran at its door 95 times; Norman, 2026-12-31)."""
    wrong = []
    for G in ALL:
        L = [(f"a chest ({q['label']})", q['x'], q['z']) for q in G.row['chests']] + [(f'a {q[0]} to carry', *q[1:3]) for q in G.row['great']] + [(q.get('k', 'one of the folk'), q['x'], q['z']) for k in ('men', 'night', 'folk', 'folk_night') for q in G.row[k]]
        for B, x, z, _, a, *_ in G.isle.lots:
            if not B.get('closed'): continue
            for what, u, v in L:
                p = spun(G.at[0] + u - x, G.at[1] + v - z, -a)
                if abs(p[0]) < B['w'] / 2 - .2 and abs(p[1]) < B['d'] / 2 - .2: wrong.append(f"{G.id}: {what} stands in {B['things'][0][0]} at {x:.0f}, {z:.0f}, which is closed")
            for q in G.row['bars']:
                p = spun(G.at[0] + q[0] - x, G.at[1] + q[1] - z, -a)
                if abs(p[0]) < B['w'] / 2 + .3 and abs(p[1]) < B['d'] / 2 + .3: wrong.append(f"{G.id}: a {q[2]} on the door of {B['things'][0][0]} at {x:.0f}, {z:.0f}, which is closed")
    if wrong: raise SystemExit('south_raids.py, reached:\n   ' + '\n   '.join(wrong))


APART = {'torgnes': (69, 0, 2304913786)}      # whose yard was laid anew after the others stood: how much it drew from the island's numbers before (water.py, _apart)


def yards(ground):
    """Every guarded place but Vesterborg, whose lanes are a town's (south_town.py). They took 1,988 m2 more once (Angus, GD, 2026-12-31; assets/world/their_ground_south.json.gz) and lie within that since.
    What is kept free there for its men and their rounds (TheirGround.HELD) is the place's own ground: a fence may cross it wherever none of them stands or goes (between)."""
    for G in ALL:
        if G.id == 'vesterborg': continue
        g = ground.get(G.id.title())
        l = G.p.isle
        n = len(l.late)
        between(G, {**g, 'code': np.where(g['code'] == 6, 1, g['code'])} if g else None)
        if G.id in APART: l.late[n:] = [('apart', l.late[n:], APART[G.id])]


def beach(isle, x, z, way):
    """From a place inland to the sea, the way it is turned: where the water is a hand deep."""
    a = np.radians(way)
    while isle.y(x, z) > .15: x, z = x + np.sin(a) * .5, z + np.cos(a) * .5
    return float(x), float(z)


# ---------------------------------------------------------------- Skarvey

def skarvey(w, i):
    G = Guarded(w, i, 'skarvey', 'farm', (-634, -512), 1, r=26., plan='hunt', wealth=12, fits=0)
    G.house('hut', 'house', -638, -516, 70, like=27, what='fisher', new='hut1').house('store', 'store', -629, -522, 20, new='store3')
    G.props(('netRack', -628, -510, 40), ('beachedBoat', -646.5, -500, 200), ('woodpile', -641.5, -510.6, 70), ('fishRack', -631, -503, 10))
    G.chest('hut', 1.6, -2.6, 'Open the chest', silver=3, leather=2).great('barrel', 'store', .6, -.6)
    x, z = G.door('hut', 2.5)
    G.man('axeman', x, z, 60, [(x + 9, z + 8), (-630, -517)]).man('axeman', *G.door('hut', 1.6), 70, night=True, day=False)
    G.ways((*beach(i, -640, -500, 250), 90), (-610, -528, 250), [(-606, -540)])

    # eight houses and an eel barrel; one silver spoon between them
    S = Guarded(w, i, 'skarvik', 'hamlet', (-560, -522), 2, r=54., plan='hunt', wealth=35, fits=0)
    S.house('tyge', 'house', -572, -533, 12, like=6, what='fisher', new='fish1').house('gro', 'city_narrow_2', -553, -537, -14, what='fisher', new='gable2').house('mid', 'city_poor_1', -566, -508, 150, what='fisher', new='cot1').house('west', 'house', -588, -520, 76, like=16, what='fisher', new='fish2')
    S.house('smoke', 'store', -561, -541, -4, like=1, new='store5').house('nets', 'store', -536, -519, 262, like=3, new='store2').house('byre', 'byre', -538, -541, 215, like=8, new='byre2').house('boats', 'boathouse', -548, -492, 178, new='boathouse1t')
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
    A.house('hall', 'longhouse', -800, 366, 4, like=5, new='farm2').house('men', 'city_broad_1', -775, 377, 278, new='broad2').house('byre', 'byre', -820, 384, 96, like=4, new='byre1').house('barn', 'byre', -817, 396, 80, like=8, new='byre2').house('store', 'store', -780, 393, 215, new='store2')
    A.house('smokehouse', 'city_poor_2', -846, 402, 60, y=None, new='cot2')
    A.house('dogs', 'lean', -787.5, 372.5, 20, new='lean1')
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
    K.house('priests', 'city_broad_2', 716, 503, 60, what='priest', new='broad1').house('guest', 'city_narrow_4', 762, 505, 285, what='farmer', new='gable4')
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
    H.house('hall', 'longhouse', 806, -264, 3, like=5, new='farm1').house('tribute', 'city_merchant_1', 834, -250, 286, what='merchant').house('asser', 'city_broad_1', 780, -254, 60, new='broad2').house('tola', 'city_narrow_1', 828, -224, 240, new='gable1')
    H.house('north', 'city_narrow_3', 782, -276, 40, new='gable4').house('smith', 'smithy', 786, -232, 100, like=9, what='smith', new='smithy1').house('byre', 'byre', 830, -270, 210, like=4, new='byre1').house('low', 'city_poor_1', 800, -214, 190, new='cot1').house('store', 'store', 838, -236, 270, new='store5').house('west', 'city_broad_2', 764, -238, 84, new='broad1')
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
    T.house('frode', 'city_merchant_1', cx - 2, cz - 17, 4, what='merchant').house('hall', 'city_broad_2', cx + 18, cz - 4, 285, what='merchant', new='broad1').house('ware', 'city_merchant_2', cx - 18, cz - 6, 82, what='merchant', new='gable4').house('store', 'store', cx - 16, cz + 9, 110, like=11, new='store2').house('store2', 'store', cx + 14, cz + 13, 230, like=15, new='store3').house('smith', 'smithy', cx + 16, cz - 18, 220, like=9, what='smith', new='smithy1')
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
        o = (rng.uniform(-1.5, 1.5), rng.uniform(-2, 2)) if h != 'hall' else None      # (drawn for the storehouse too, though they have beds there now: whatever is laid after them lies as it did)
        if T.lots[h][0]['beds']: T.sleeper(k, h, n)
        else: T.man(k, *T.inn(h, *o), 0, night=True, day=False)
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

# which shape stands over which piece of its ring (tools/sculpt/city_vest.py): the gatehouse and beside it the high tower, seen before all else from where one lands; the red spire toward the sea; the broad one with its gallery by the small gate;
# two of the four half towers with a room of boards; the breach of last summer, mended.
# Every one has the old one's foot, doors and floors: the raid is balanced on them.
VEST = [(-1196, 62, 'city_gateSmallVest_1'), (-1183.5, 62.9, 'city_towerVest_1'), (-1272.7, 4.3, 'city_towerVest_3'), (-1238.8, -28.7, 'city_towerDrum_1'), (-1138.9, -7, 'city_towerVest_2'),
        (-1226.1, 59.7, 'city_towerVestHalf_1'), (-1199.1, -41.6, 'city_towerVestHalf_1'), (-1142.3, 55.1, 'city_towerVestHalf_2'), (-1164.2, -32.9, 'city_towerVestHalf_2'),
        (-1213.9, 60.7, 'city_wallVest_2'), (-1202, 61.6, 'city_wallVest_1'), (-1246.9, 48.3, 'city_wallVest_1'), (-1263, 30.6, 'city_wallVest_1'), (-1133.9, 16.6, 'city_wallVest_1'), (-1133.9, 28.6, 'city_wallVest_1')]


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
    rampart.shown(P, VEST)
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
    # and falls from there as a bank does, where it ended a man's height up in the air; far steeper where the land falls away so that nobody throws a rope there (hook.gd, `_before`): a gentle bank gave him a ninth way up
    def sheer(q): return q['k'] == 'length' and q['y'] - .1 - i.y(q['x'] + 4.2 * np.sin(rampart.yaw(q)), q['z'] + 4.2 * np.cos(rampart.yaw(q))) > 1.6
    steep = [k for k, q in enumerate(P) if sheer(q)]
    for k, q in enumerate(P):
        if q['k'] == 'water': continue
        a = i._win(q['x'], q['z'], 14.)
        dx, dz = i.x[a] - q['x'], i.z[a] - q['z']
        u, v = dx * np.cos(q['h']) + dz * np.sin(q['h']), dx * np.sin(rampart.yaw(q)) + dz * np.cos(rampart.yaw(q))
        off = np.hypot(dx, dz) - 5.6 if q['k'] in ('drum', 'cone', 'half', 'roofed') else np.hypot(np.maximum(0., v - 3.4), np.maximum(0., np.abs(u) - rampart.SPAN.get(q['k'], 6.) / 2))
        bank = q['y'] + (rampart.STEP * np.clip(q['step'] * u / 6 + .5, 0, 1) if q['step'] else 0.) - .1 - (2.2 if k in steep else .48) * np.maximum(0., off)
        up = (v > 0) & (bank > i.H[a]) & (i.H[a] > .4)
        i.H[a] = np.where(up, bank, i.H[a])
        i.kept[a] = np.where(up, 1, i.kept[a])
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
    # the old town is laid out first, for all in the row is reckoned by it, and then Earl's houses stand in its places. By quarter: along the great street the merchants' tall houses under tiles, down by the water gate the fishers'
    # under sod and grey boards. Not all of them: one of Earl's is drawn with about twice the triangles of the town's own (south_kit), and thirty men fight here
    was = V.before()
    V.house('hall', 'longhouse', -1180, -28, 2, like=5).house('guards', 'city_broad_1', -1158, -20, 300).house('church', 'house', -1204, -10, 100, like=10, what='merchant')
    V.p.hearth(-1188, 4, seats=4, size=1.1)
    new, T, F = lambda n: {'new': n}, {'zone': 'market'}, {'zone': 'harbour'}
    L, other = [], {'hall': ('longhouse', new('farm2')), 'guards': ('city_broad_1', new('broad2')), 'church': ('house', new('loft1'))}
    for line, side, K in ((main[2:], 1, (('city_narrow_1', new('gable1')), ('city_tall_1', T), ('city_merchant_1', T))), (main[2:], -1, (('city_poor_1', new('cot1')), ('city_narrow_3', new('gable4')), ('city_tall_2', T))),
                          (lane[:4], 1, (('city_broad_2', T), ('city_narrow_2', F), ('store', new('store2')))), (lane[:4], -1, (('city_merchant_2', T), ('city_poor_2', new('cot2')), ('city_narrow_4', new('gable2')))),
                          (fish, -1, (('store', new('store5')), ('city_narrow_2', new('hut1')), ('city_poor_1', new('cot3')), ('city_narrow_1', F), ('city_tall_3', F), ('store', new('store3')))),
                          (fish, 1, (('city_poor_2', new('cot2')), ('city_narrow_4', F), ('byre', new('byre2'))))):
        l = houses(V.p, line, [k for k, _ in K], side, back=(.4, 1.6), gap=(1.4, 4.), start=1.5, turn=5., what=('merchant', 'fisher', 'smith', 'weaver'))
        assert len(l) == len(K), 'a house of Vesterborg has no room any more'
        other.update({f'h{len(L) + k}': q for k, q in enumerate(K)})
        L += l
    for k, q in enumerate(L): V.lots[f'h{k}'] = q
    V.anew(was, other)
    farmyard(V.p, L, .35)
    V.props(('well', -1199, 14, 40), ('stall_1', -1194.6, .4, 14), ('stall_2', -1199, 2, 60), ('stall_1', -1201, 7, 95), ('dragonPost', -1184, -21, 0), ('dragonPost', -1176, -21, 0), ('netRack', -1236, 34, 30), ('fishRack', -1228, 38, 100), ('cart', -1186, 17, 80), ('brineTub', -1230, 32, 0))
    heap(V.p, -1226, 32, GOODS, 1.6, 5)
    rich = [k for k, q in V.lots.items() if k[0] == 'h' and q[0]['rooms'] and any(t[0].startswith('city_') for t in q[0]['things'][:1])]
    V.chest('hall', 9.2, -2.6, "Open Hemming's chest", silver=34, copperBar=4, ironBar=2).chest('guards', 4., -1.8, 'Feel under the straw: their pay', True, silver=18)
    for k, (h, n) in enumerate(zip(rich, (12, 9, 8, 7, 6, 5))): V.chest(h, float(rng.uniform(-1.2, 1.2)), -float(V.lots[h][0]['d'] * .30), 'Open the chest', silver=n, **({'copperBar': 1} if k < 2 else {'salt': 1}))
    V.great('chest', 'hall', 9.6, .6, 270).great('chest', 'hall', -9.4, -1.8, 90).great('crate', 'guards', -4, -1.6, now=True)          # (it stood in a bed of the new house: to free floor beside it)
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
    # within the walls no meadow stands: geese, goats and feet keep the grass short, shortest about the square, the houses and where the watch goes round. Beds of leeks and cabbage in the sun. Flat, all of it, for thirty men fight here; and less than
    # half of it is bare, for a trodden way is one the men go sooner (net.gd), and they shall go as they went
    round_ = [None if q['k'] == 'water' else way(q, -4.3) for q in P]
    cut = next(k for k, q in enumerate(round_) if q is None)
    walk = Line((round_[cut + 1:] + round_[:cut])[1:-1], 1.7)
    i.paint('earth', walk, 1.5, .46)
    beds = []
    for x, z, t, L in ((-1163, 35, 8, ((0, 0, 1), (3.4, .3, 2), (6.7, 0, 3), (.1, 4.9, 3), (3.5, 5.1, 1), (6.8, 4.8, 2))), (-1217, -31, -12, ((0, 0, 2), (3.3, .2, 1), (6.6, -.1, 3))), (-1171, 43, 8, ((0, 0, 2), (3.4, .2, 1)))):
        for u, v, n in L:
            m = spun(u, v, np.radians(t))
            beds.append((f'city_plot_{n}', float(x + m[0]), float(z + m[1]), float(np.radians(t))))
            i.busy |= deep_in(i.x, i.z, Box(*beds[-1][1:3], 2.6, 3.8, t), 6.) > -.2
        m = spun(3.3, 2.4, np.radians(t))
        i.paint('earth', (x + m[0], z + m[1], 3.4), 2.6, .46)
    a = i._win(*c, 96.)
    X, Z = i.x[a], i.z[a]
    much = np.maximum.reduce([.95 * ss(-5, 1, deep_in(X, Z, walk, 12.)), .92 * ss(-9, 3, deep_in(X, Z, (-1194, 6, 14.), 20.))] + [.92 * ss(-4.5, 0, deep_in(X, Z, Box(q[1], q[2], q[0]['w'], q[0]['d'], float(np.degrees(q[4]))), 8.)) for q in V.p.lots])
    i.mow(X, Z, np.maximum(much, .72 + .12 * noise(X, Z, 9., 77)) * ss(2., 4., deep_in(X, Z, RING, 12.)), np.zeros(X.shape))
    def stand():
        feet = rampart.build(w, i, P, V.p, up=[(-1196 - 12, 60), (-1132, 18)])
        rampart.over_water(w, g)
        had = len(w.walls), len(w.solids)
        for n, x, z, t in beds: farmyards.bed(w, i, n, x, z, t, V.p)
        del w.walls[had[0]:], w.solids[had[1]:]                         # one runs through the cabbage
        ready(w, i, V, s, e, g, feet)
    return stand


def ready(w, i, V, great, small, water, feet):
    """What a town does that was raided last summer and waits for this one (tools/sculpt/city_vest.py). Looks only: nothing stands in a way, within four metres of the line in to a beam of hook.gd, or where a man of theirs has his place; the ground before the walls stays clear.
    great, small, water: its three gates, feet: where its two stairs begin."""
    def by(q, u, k):          # u to the right as one looks out of a gate, k out of it (under nought: within)
        a = rampart.yaw(q)
        m = spun(u, k, a)
        return q['x'] + m[0], q['z'] + m[1], a
    def put(n, x, z, a, y=None): kit.piece(w, i, n, x, z, y, a, V.p)
    # logs with stakes through them, on both sides of the two roads: they are carried in when the horn blows
    for q, L in ((great, ((-8.2, 13.5, 14), (8.0, 14.2, -10), (-9.4, 17.6, -8))), (small, ((-7.0, 12.4, -12), (7.2, 11.6, 10)))):
        for u, k, t in L:
            x, z, a = by(q, u, k)
            put('city_vestStakes_1', x, z, a + np.radians(t))
    # iron baskets with fire by night, beside both gates and within the water gate
    for q, L in ((great, ((-3.7, 3.4), (3.7, 3.4))), (small, ((-3.7, 3.2), (3.7, 3.2))), (water, ((-7.4, -4.6),))):
        for u, k in L: put('city_fireBasket_1', *by(q, u, k)[:2], 0.)
    # stones to throw, by the stairs and within the gates; spears, where one runs past with empty hands
    for q, L in ((great, (('city_vestStones_1', 5.0, -3.0, 0), ('city_spearRack_1', 8.0, -2.7, 180), ('city_vestStones_1', -20.0, -3.0, 40))), (small, (('city_vestStones_1', -4.6, -3.0, 0), ('city_spearRack_1', -7.6, -2.7, 180))), (water, (('city_spearRack_1', 9.6, -2.7, 180),))):
        for n, u, k, t in L:
            x, z, a = by(q, u, k)
            put(n, x, z, a + np.radians(t))
    # stakes in the shallows on both sides of the canal, a boat's breadth and more from it; the ship's own landing lies round the point
    out = np.array(by(water, 0, 1)[:2]) - np.array(by(water, 0, 0)[:2])
    for u, n in ((-17., 1), (-24.5, 2), (16., 2), (22.5, 1), (30., 2)):
        x, z, a = by(water, u, 4.)
        for _ in range(140):
            if i.y(x, z) < -.75: break
            x, z = x + out[0] * .5, z + out[1] * .5
        else: continue
        put(f'city_vestPiles_{n}', x, z, a + np.radians(6. * np.sin(u)), 0.)
    # the windows toward the great gate are barred, and no light comes out of them (a shop has a flap of its own)
    x0, z0, _ = by(great, 0, 0)
    L = w.v['lit']
    n = 0
    for q in list(L):
        d = np.hypot(q['x'] - x0, q['z'] - z0)
        if d > 34 or q['y'] - i.y(q['x'], q['z']) > 2.6 or not .4 < q['w'] < 1.2 or int(q['x'] * 31 + q['z'] * 17) % 3 == 0: continue
        L.remove(q)
        w.v['panes'][:] = [r for r in w.v['panes'] if np.hypot(r['x'] - q['x'], r['z'] - q['z']) > .5]
        o = np.array([np.sin(q['a']), np.cos(q['a'])]) * .10
        w.row('city_vestShut_1', yaw_row(q['a'], q['w'] + .10, q['h'] + .10), (q['x'] + o[0], q['y'] - q['h'] / 2 - .05, q['z'] + o[1]))
        n += 1
    print('Vesterborg: %d windows barred' % n)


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

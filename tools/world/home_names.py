"""What the places of a home water out of a number are called (home.py; docs/generated-home.md). When all its land is laid, each is named as people name places: a first part (whose it was, the beasts and trees about it, what the ground is)
and a last that says what lies there (Robin, 2027-01-01: "by combining words, also with the help of whats around or how the place looks. Like Bjornby, Eriksdal, torshavn"). LORE? until Lorne, LD has looked at the lists.
No two alike, and none that the south or the north has. Vigdis's Torstein and the burnt man's Ulfar are spoken of: their places begin with their names in every world.
    python tools/world/home_names.py [7]        what is found at the places of a made world is printed by home.py as it makes it; this prints names for made-up places"""
import json, os
import numpy as np

_text = lambda f: json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../game/text', f), encoding='utf-8'))
TAKEN = {q['name'].lower() for q in _text('waters.json')['places'].values()} | {'thorgunnastad', 'thorgunnasmark'}
LIVING = json.dumps([_text('households.json'), _text('life.json')])
# whose land it was once. None who lives in any of the waters now is among them (LIVING), nor Ormr, Hogni or the old pike Gudrun
MEN = '''Arne Asgeir Asmunder Audun Birger Bjarne Bjorn Dag Egil Einar Endre Erik Eystein Finn Geir Gunnar Guttorm Halvard Hauk Havard Helge Ingvar Ivar Jostein Kare Kjell Kjartan Leif Lodin Magne Narve Njal Olav Ottar Ragnar Reidar Roald
Rolf Sigbjorn Sigmund Sigurd Skjold Steinar Sturla Styrkar Svein Sverre Tjodolf Tor Torbjorn Tore Torfinn Torgeir Torvald Trygve Vebjorn Vemund Yngve Frey Aslak Haldor Hroald Rune Skarde Torleif Arnvid Brand Bersi Gaut Gisle Illuge Kolbein Mar Orm
Sigfast Torolv Ragnvald Hergeir Eldar'''.split()
WOMEN = 'Alvhild Ashild Astrid Borghild Brynja Eivor Gudrid Helga Ingrid Jorid Ragna Ragnhild Runa Sigrid Solveig Thora Torhild Turid Vilborg Yrsa Randi Gunnvor Hallbera Ingvild Solrun Svana Arnhild'.split()
WHOSE = [n + 's' for n in MEN + WOMEN if f'"{n}"' not in LIVING and n not in ('Orm', 'Aslak', 'Asmunder')]
BEASTS = 'Bjorn Rev Hjort Elg Bever Orn Falk Hauke Trane Hest Ukse Gjeit Bukke Hare Sau Grevling Gas Oter Mar Lerke'.split()
LAY = 'Nord Sor Ost Vest Stor Lang Brei Sol Ytre Indre Djup Gammel Ny Hog'.split()                       # how it lies
TREES = {'leaf': ['Eike', 'Linde', 'Hassel', 'Aske'], 'birch': ['Bjorke', 'Selje', 'Rogn', 'Older'], 'needle': ['Gran', 'Furu', 'Eine', 'Bar'], 'mixed': ['Aske', 'Rogn', 'Bjorke', 'Gran', 'Hassel']}
GROUND = {'rock': ['Stein', 'Berg', 'Hall', 'Hamar', 'Gra'], 'low': ['Sand', 'Mose', 'Siv', 'Star', 'Eng'], 'river': ['Elve', 'Bekke', 'Sil', 'Laks', 'Aure'], 'fields': ['Korn', 'Bygg', 'Rug', 'Lin', 'Hamp', 'Kvern'], 'heath': ['Lyng', 'Rype', 'Mose', 'Vind']}
# what the last part may be for what lies there, and how readily
LAST = {'harbour': dict(havn=4, naust=1), 'bay': dict(vik=4, vag=1.5, botn=.7), 'head': dict(nes=4, odde=2, tange=1), 'shore': dict(strand=2.5, sand=1, bakke=.6), 'river': dict(dal=3, vad=1.2, mo=.8, fors=.5), 'hill': dict(haug=2, berg=2, lid=1, bakke=1),
        'grove': dict(lund=1.6, skog=.7, holt=1), 'fields': dict(by=2, stad=1.6, torp=1.6, tun=1.2, mark=1, vang=.9, rud=1, voll=.8, heim=1), 'sound': dict(sund=3.5)}
# islands: by size, and what the small ones are like (home_rest.KINDS)
KINDS = {'rock': (['Tjeld', 'Alke', 'Mase', 'Terne', 'Hval', 'Nise', 'Tofte', 'Gra'], dict(skjer=3, holm=1)), 'birch': (['Bjorke', 'Rype', 'Lauv', 'Lerke', 'Rogn', 'Hare'], dict(ey=2, holm=2)), 'drift': (['Skjell', 'Vrak', 'Sand', 'Rav', 'Sel'], dict(ey=2, holm=2)),
         'pond': (['Svane', 'Ande', 'Lom', 'Gas', 'Hegre', 'Tjern'], dict(ey=2, holm=2)), 'spit': (['Lang', 'Smal', 'Spyd', 'Tange', 'Terne'], dict(ey=2, holm=1, rev=.8)), 'twin': (['Tve', 'Sel', 'Oter', 'Side', 'Par'], dict(ey=2, holm=2)),
         'pine': (['Ravn', 'Korpe', 'Furu', 'Orne', 'Mork'], dict(ey=2, holm=2))}
OWN = {2: ['Salt', 'Salt', 'Salte', 'Brim', 'Panne', 'Syde', 'Koke'], 3: ['Ulfar'], 4: ['Alm', 'Alme', 'Elme', 'Lauv', 'Bast', 'Almar'], 5: ['Furu', 'Fure', 'Tjore', 'Mast', 'Tall', 'Kjerne', 'Gamle'], 10: ['Tang', 'Garn', 'Torsk', 'Lyse', 'Lodde', 'Mas', 'Not', 'Krok', 'Fiske', 'Line', 'Flyndre']}
KEYS = 'thorgunnastad', 'brynjasmark', 'saltvik', 'ulfarstad', 'almey', 'torsey', 'hvalsey', 'ravnsey', 'selsholm', 'svanesey', 'tangholm'           # of the lands by their numbers; the big island has its first village's


def joined(a, b):
    """Two parts as one word: Thora-s-strand has one s, Svane-ey no e before the y."""
    if b == 'ey' and a[-1] in 'eau': a = a[:-1]
    elif a[-1] == b[0]: b = b[1:]
    return a + b


class Names:
    def __init__(s, r): s.r, s.had, s.roots, s.lasts = r, set(TAKEN), set(), {}

    def any_(s, d):
        k = list(d)
        p = np.array([d[q] for q in k], float)
        return k[int(s.r.choice(len(k), p=p / p.sum()))]

    def one(s, firsts, lasts):
        """firsts: {a first part: how readily}, lasts the same. One that is not there yet; no root twice, and the same last part seldom."""
        for k in range(400):
            a, b = s.any_(firsts), s.any_(lasts)
            n, root = joined(a, b), a.lower()[:4]
            if n.lower() in s.had or (len(firsts) > 3 and root in s.roots and k < 200): continue
            if s.lasts.get(b, 0) >= (3 if b in ('ey', 'holm') else 1) and len(lasts) > 1 and k < 120: continue
            if a.lower().rstrip('es') in b or a[-2:].lower() == b[-2:]: continue                       # no Berg-berg
            s.had.add(n.lower()); s.roots.add(root); s.lasts[b] = s.lasts.get(b, 0) + 1
            return n
        raise SystemExit('no names left')


def lies(s, l, x, z, jetty=False):
    """What lies about a place: {harbour, bay, head, shore, river, hill, grove, fields, sound: how much of it}, and of which kind the wood is."""
    far = lambda X, Z: np.hypot(X - x, Z - z)
    a = np.linspace(0, 2 * np.pi, 48, endpoint=False)
    sea = lambda X, Z: (l._at(l.C, X, Z) < 0) | (X < l.x0) | (X > l.x1) | (Z < l.z0) | (Z > l.z1)
    o, wood = {'fields': .8}, None
    shore = (np.abs(l.C) < 1.5) & (far(l.x, l.z) < 95)
    if shore.any():
        k = np.argmin(np.where(shore, far(l.x, l.z), 1e9))
        q = float(l.x.flat[k]), float(l.z.flat[k])
        near = ss_(95, 45, float(far(*map(np.array, q))))
        wet = float(np.mean([sea(q[0] + np.cos(a) * r, q[1] + np.sin(a) * r).mean() for r in (45, 75, 105)]))          # of a round about the nearest shore, how much is sea
        o.update(bay=near * ss_(.52, .36, wet) * 1.6, head=near * ss_(.56, .70, wet) * 1.8, shore=near * .5)
        if jetty: o['harbour'] = near * (.6 + ss_(.58, .42, wet))
        for m in s.w.isles:
            if m is not l:
                e = m.C > 0
                if e.any() and np.hypot(m.x[e][::9] - q[0], m.z[e][::9] - q[1]).min() < 175: o['sound'] = 1.2
    if l.i == 1 and np.hypot(s.big['line'][:, 0] - x, s.big['line'][:, 1] - z).min() < 60: o['river'] = 1.6
    top = float(l.H[far(l.x, l.z) < 120].max()) - l.y(x, z)
    o['hill'] = ss_(9, 26, top) * 1.1
    for where, mix, _ in l.woods:
        if isinstance(where, tuple) and np.isscalar(where[0]) and far(where[0], where[1]) < where[2] + 60: o['grove'], wood = .7, mix
    return o, wood


def ss_(a, b, v):
    t = min(1., max(0., (v - a) / (b - a)))
    return t * t * (3 - 2 * t)


def lasts(o): return {k: v * w / sum(LAST[what].values()) for what, w in o.items() if w > .05 for k, v in LAST[what].items()}          # (a long list weighs no more than a short one)


def firsts(o, wood, rocky=0.):
    """People's names most often; else what is there."""
    F = {n: 1. for n in WHOSE}
    def more(L, of): F.update({n: of * len(WHOSE) / len(L) for n in L})
    more(BEASTS, .30); more(LAY, .12)
    if wood: more(TREES.get(wood, TREES['mixed']), .28)
    if o.get('river'): more(GROUND['river'], .25)
    if o.get('hill', 0) > .6 or rocky: more(GROUND['rock'], .22)
    more(GROUND['fields'], .14)
    return F


def christen(s):
    """Names for everything in a home water that is laid and not yet saved."""
    W, N = s.w, Names(s.dice('what they are called'))
    P, E = W.places, {}
    def village(k, key, first=None, jetty=False):
        p = P[k]
        o, wood = lies(s, p.isle, *map(float, p.focus[:2]), jetty)
        return N.one({n: 1. for n in first} if first else firsts(o, wood), lasts(o))
    E['torstensdal'] = village(2, 'torstensdal', ['Torstens'])
    if len(P) > 4: E['ulfarstad'] = village(4, 'ulfarstad', OWN[3])
    E['brynjasmark'] = village(0, 'brynjasmark', jetty=True)
    E['dagnysnes'] = village(1, 'dagnysnes', jetty=True)
    if len(P) > 3: E['saltvik'] = village(3, 'saltvik', OWN[2], True)
    called = {0: 'Thorgunnastad', 1: E['brynjasmark']}
    for l in W.isles[2:]:
        n = l.i
        if n in (2, 3): called[n] = E[KEYS[n]]; continue
        r = float(np.sqrt((l.C > 0).sum() * l.step ** 2 / np.pi))
        size = dict(ey=3, holm=1, land=1.5, lund=1.) if r > 80 else dict(ey=2, holm=2)
        if float(l.H.max()) > 20: size['berg'] = 1.5
        if n in OWN: F = {q: 1. for q in OWN[n]}
        else:
            L, size = KINDS[s.kinds[n]]
            F = {q: 1. for q in L} | {q: .05 for q in BEASTS + LAY} | {q: .012 for q in WHOSE}
        called[n] = N.one(F, size)
    for l in W.isles: l.name = called[l.i]
    for n, l in called.items():
        if n < len(KEYS): E[KEYS[n]] = l
    for p, k in zip(P, ('brynjasmark', 'dagnysnes', 'torstensdal', 'saltvik', 'ulfarstad', 'tangholm')): p.name = E[k]
    s.called, s.names = called, {k: E.get(k, v) for k, v in s.names.items()}
    print('names: ' + ', '.join(f'{v} ({k})' if k not in KEYS[:1] else v for k, v in s.names.items()) + ''.join(f', {called[n]}' for n in called if n > 10))


def names(r, more=0):
    """What they go by while they are made ({key: name}, [of so many islands more]): a word for each, and no more; christen() gives them their names."""
    return {'thorgunnastad': 'Thorgunnastad', **{k: f'({k})' for k in ('brynjasmark', 'dagnysnes', 'torstensdal', *KEYS[2:])}}, [f'(islet {k + 1})' for k in range(more)]


if __name__ == '__main__':
    print(len(WHOSE), 'names of people')
    for n in range(1, 13):
        N = Names(np.random.default_rng(n))
        print(n, N.one({'Torstens': 1}, lasts({'river': 1.6, 'fields': 1, 'grove': .7})), *(N.one(firsts(o, 'leaf'), lasts(o)) for o in ({'bay': 1.6, 'harbour': 1.5, 'fields': 1}, {'head': 1.5, 'harbour': .8, 'fields': 1, 'hill': 1}, {'river': 1.6, 'fields': 1})),
              *(N.one({q: 1. for q in KINDS[k][0]}, KINDS[k][1]) for k in KINDS))

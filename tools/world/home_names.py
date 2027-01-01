"""What the places of a home water out of a number are called (home.py; docs/generated-home.md): a first part and a last that says what it is, Old Norse in sound. LORE? until Lorne, LD has looked at the lists.
No two alike, and none that the south, the north or one of the villagers has. Vigdis's Torstein and the burnt man's Ulfar are spoken of: their places begin with their names in every world."""
import json, os

WATERS = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../game/text/waters.json'), encoding='utf-8'))
# whose land it was once: none who lives in home water now, and no god
WHOSE = ('Brynjas', 'Yrsas', 'Alvhilds', 'Ragnas', 'Ingas', 'Hildas', 'Thoras', 'Svanhilds', 'Aslaugs', 'Gros', 'Solveigs', 'Helgas', 'Haralds', 'Sigurds', 'Hallvards', 'Steinars', 'Egils', 'Ottars', 'Ivars', 'Frodes', 'Kares', 'Eiriks', 'Toralvs', 'Gudmunds')
LAND = ('Aske', 'Birke', 'Hassel', 'Linde', 'Eike', 'Ramn', 'Hjorte', 'Korn', 'Lin', 'Humle', 'Eng', 'Solv', 'Sten', 'Hest')
# key: [(first parts), (last parts)], and how often rather a man's or a woman's name
OF = {
    'brynjasmark': (WHOSE + LAND, ('mark', 'vang', 'vik', 'strand', 'hamn', 'stad', 'rud', 'voll')),                # by the landing, its fields round it
    'dagnysnes': (WHOSE + LAND, ('nes', 'sund', 'hamn', 'odde', 'strand', 'vik', 'berg')),                          # by the sea, toward the mountain
    'torstensdal': (('Torstens',), ('dal', 'vad', 'lund', 'eng', 'moen', 'haug', 'tun')),                           # by its river
    'saltvik': (('Salt', 'Salt', 'Salte', 'Brim', 'Panne', 'Syde'), ('vik', 'nes', 'sund', 'strand', 'holm', 'bu')),
    'ulfarstad': (('Ulfar',), ('stad', 'by', 'torp', 'tun', 'vang', 'rud', 'heim')),
    'tangholm': (('Tang', 'Garn', 'Torsk', 'Lyse', 'Lodde', 'Mas', 'Not'), ('holm', 'ey', 'skjer', 'nes')),
    'almey': (('Alm', 'Alme', 'Elme', 'Lauv', 'Bast'), ('ey', 'holt', 'land', 'holm', 'lund')),
    'torsey': (('Furu', 'Fure', 'Tjore', 'Mast', 'Tall', 'Kjerne'), ('holm', 'ey', 'nes', 'berg')),
    'hvalsey': (('Hvals', 'Nise', 'Kval', 'Hegre', 'Aerfugl'), ('ey', 'holm', 'skjer')),
    'ravnsey': (('Ravns', 'Ravne', 'Haug', 'Korpe', 'Orne'), ('ey', 'holm', 'berg')),
    'selsholm': (('Sels', 'Kobbe', 'Otter', 'Tjeld', 'Alke'), ('holm', 'skjer', 'ey')),
    'svanesey': (('Svanes', 'Gase', 'Lom', 'Terne', 'And'), ('ey', 'holm', 'skjer')),
}
MORE = ('Mas', 'Lyng', 'Rype', 'Eine', 'Grane', 'Gjeit', 'Bukke', 'Skjell', 'Hare', 'Rogn'), ('ey', 'holm', 'skjer')
TAKEN = {q['name'].lower() for q in WATERS['places'].values()} | {'thorgunnastad', 'thorgunnasmark'}


def names(r, more=0):
    """({key: name}, [the names of so many islands more]). r: a numpy Generator."""
    had, firsts, lasts, out = set(TAKEN), set(), [], {}
    def one(first, last):
        for k in range(200):
            a, b = str(r.choice(first)), str(r.choice(last))
            n = (a[:-1] if a[-1] in 'eu' and b == 'ey' else a) + (b[1:] if a[-1] == b[0] and b != 'ey' else b)          # (Solveigs-sund: one letter of two)
            root = a.rstrip('es')[:4].lower()
            if n.lower() in had or (len(set(first)) > 1 and root in firsts) or (b in lasts[-2:] and len(last) > 3 and k < 60): continue
            had.add(n.lower()); firsts.add(root); lasts.append(b)
            return n
        raise SystemExit('no names left')
    for k, q in OF.items(): out[k] = one(*q)
    return {'thorgunnastad': 'Thorgunnastad', **out}, [one(*MORE) for _ in range(more)]


if __name__ == '__main__':
    import numpy as np
    for n in range(1, 13): print(n, *names(np.random.default_rng(n), 1))

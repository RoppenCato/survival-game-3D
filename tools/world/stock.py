"""The worlds a new game can be given (docs/generated-home.md): makes them smaller, looks at each once more and writes the list the game reads.
    python tools/world/stock.py small 10 8       heights and things in steps of 4 and 1 mm, a quarter less on the disk; before they are played by script (tools/world/try.sh), for what is tried is what shall lie in the game
    python tools/world/stock.py mix 10 8         (small does it too) no wood of spruce alone so thick that the picture gets slow there: the spruces too many change places with birches nearby
    python tools/world/stock.py list 10 8 ...    these, and no others, are in the stock (game/data/stock.json), if each is whole and has the book's pictures (sh tools/ui/places.sh world=10)
How one is brought in, step by step: docs/state/waters.md, "Which home water a game has".
A world in the stock is never made again under the same number, and home.py refuses it: somebody's save stands in it. A newer maker gives another world for the same number; take a number nobody has had."""
import glob, gzip, json, os, sys
import numpy as np

D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'game', 'data')
LIST = os.path.join(D, 'stock.json')


def have(): return json.load(open(LIST, encoding='utf-8')) if os.path.exists(LIST) else []


THICK = 38         # spruces within 22 m of one: a spruce costs the picture several times what a birch does, and the first world has 36 where it is thickest


def mix(n):
    """Where spruces stand thicker than THICK, one after another changes places with a birch at the edge of such a wood, on the same island and outside the villages. Nothing else changes: as many of each, each its number."""
    if n in have(): raise SystemExit(f'{n} is in the stock already and stays as it is')
    F = os.path.join(D, f'home{n}')
    d = json.loads(gzip.open(os.path.join(F, 'home.json.gz')).read())
    b = np.frombuffer(gzip.open(os.path.join(F, 'things.bin.gz')).read(), np.float32).copy().reshape(-1, 16)
    at = lambda q: d['things'][q[0]][0] + int(q[1])
    solid = {(q[5], int(q[6])): q for q in d['solids'] if len(q) > 6}
    named, green = json.dumps(d.get('yards', '')), [v['focus'] for v in d['v_places']]
    far = lambda q: all(np.hypot(q['x'] - f[0], q['z'] - f[1]) > 70 for f in green) and f'"{q["q"][0]}", {int(q["q"][1])}' not in named
    G = [q for q in d['grow'] if q['k'] == 'tree' and q['sp'] in ('pine', 'birch')]
    P = np.array([(q['x'], q['z']) for q in G])
    near = ((P[:, None] - P[None]) ** 2).sum(-1) < 22 * 22
    pine, ok, isle = np.array([q['sp'] == 'pine' for q in G]), np.array([far(q) for q in G]), np.array([q['l'] for q in G])
    rng, done = np.random.default_rng(n), 0
    while True:
        c = near @ pine.astype(int)
        i = int(np.argmax(np.where(pine & ok, c, 0)))
        if c[i] <= THICK: break
        to = np.flatnonzero(~pine & ok & (isle == isle[i]) & (c >= 3) & (c < THICK - 12) & ~near[i])
        if not len(to): break
        to = to[np.argsort(((P[to] - P[i]) ** 2).sum(-1))[:40]]       # one of those nearest
        j = int(to[rng.integers(len(to))])
        p, q = G[i], G[j]
        up = q['y'] - p['y']
        for a, e, sign in ((p, q, 1), (q, p, -1)):       # the spruce to the birch's place, the birch to the spruce's
            for w in (a['q'], a['alt']):
                r = b[at(w)]
                r[9], r[10], r[11] = e['x'], r[10] + sign * up, e['z']
            s = solid.get((a['q'][0], int(a['q'][1])))
            if s: s[0], s[1], s[3] = e['x'], e['z'], round(s[3] + sign * up, 3)
        for k in 'xyz': p[k], q[k] = q[k], p[k]
        G[i], G[j] = q, p
        pine[i], pine[j] = False, True
        done += 1
    c = near @ pine.astype(int)
    with open(os.path.join(F, 'home.json.gz'), 'wb') as o: o.write(gzip.compress(json.dumps(d, separators=(',', ':'), ensure_ascii=False).encode(), 9, mtime=0))
    with open(os.path.join(F, 'things.bin.gz'), 'wb') as o: o.write(gzip.compress(b.tobytes(), 9, mtime=0))
    print(f'{n}: {done} spruces have changed places with birches; now at most {c[pine].max()} spruces within 22 m of one')


def small(n):
    if n in have(): raise SystemExit(f'{n} is in the stock already and stays as it is')
    mix(n)
    F, was, now = os.path.join(D, f'home{n}'), 0, 0
    def again(f, steps):
        nonlocal was, now
        was += os.path.getsize(f)
        a = np.frombuffer(gzip.open(f).read(), np.float32).copy()
        for i, q in enumerate(steps): a[i::len(steps)] = np.round(a[i::len(steps)] * q) / q      # steps of a half's halves: the last bits are noughts, and those pack well
        with open(f, 'wb') as o: o.write(gzip.compress(a.tobytes(), 9, mtime=0))
        now += os.path.getsize(f)
    for f in glob.glob(os.path.join(F, 'land*_h.bin.gz')): again(f, (256, 32))       # height, and how far the shore is
    again(os.path.join(F, 'things.bin.gz'), (1024,))
    print(f'{n}: {was / 1e6:.1f} MB became {now / 1e6:.1f}')


def whole(n):
    import home_judge
    F = os.path.join(D, f'home{n}')
    out = list(home_judge.judge(f'home{n}'))
    if not glob.glob(os.path.join(F, 'place', '*.webp')): out.append('no pictures for the book')
    return out


if __name__ == '__main__':
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    N = [int(a) for a in sys.argv[2:]]
    if sys.argv[1] == 'small':
        for n in N: small(n)
    elif sys.argv[1] == 'mix':
        for n in N: mix(n)
    else:
        left = [n for n in have() if n not in N]
        if left: raise SystemExit(f'{left} are in the stock and are not named: a save may stand in them')
        bad = {n: w for n in N if (w := whole(n))}
        for n, w in bad.items(): print(n, 'is not whole:', '; '.join(w))
        if bad: sys.exit(1)
        with open(LIST, 'w', encoding='utf-8', newline='\n') as o: o.write(json.dumps(sorted(N)) + '\n')
        print('the stock:', sorted(N))

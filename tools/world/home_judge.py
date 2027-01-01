"""Whether a home water out of a number is whole (docs/generated-home.md, "When a world is whole"), read from its files as the game reads them:   python tools/world/home_judge.py 7
home.py asks it after every throw of the dice. judge(name) gives what is lacking, in words; nothing when all is as it should be."""
import json, os, sys
import numpy as np
import heights
from base import blur, far_from

# what must grow on each land, about half of what the world that has always stood has of it; (land, the thing's name, how many)
GROWS = [(0, 'branch', 40), (0, 'tallGrass', 40), (0, 'looseStone', 60), (0, 'berryBush', 15), (1, 'roseroot', 40), (1, 'angelica', 30), (1, 'branch', 200), (1, 'looseStone', 150), (1, 'berryBush', 350), (1, 'tallGrass', 500), (1, 'pine', 500), (1, 'birch', 400),
         (1, 'oak', 200), (1, 'rock', 120), (3, 'wildFlax', 120), (4, 'elm', 130), (5, 'oldPine', 40)] + [(l, 'flint', 8) for l in range(3, 11)]
NOT = [(0, 'flint'), (1, 'flint'), (1, 'oldPine'), (0, 'wildFlax'), (1, 'wildFlax')]
MANY = 12                # places on the big island, 60 m from one another, where a house of sixteen metres can stand


def judge(name):
    heights.AT.setdefault(name, (os.path.join(heights.DATA, name),) * 2)
    w = heights.Water(name)
    with open(os.path.join(w.a, 'spots.json'), encoding='utf-8') as f: told = json.load(f)
    V, L, at, out = w.home['v_places'], w.home['lands'], told['at'], []
    def bad(*o): out.append(' '.join(str(q) for q in o))
    # names, and that nothing is left unsaid
    for k, n in (('brynjasmark', V[0]['name']), ('dagnysnes', V[1]['name']), ('torstensdal', V[2]['name'])) + ((('saltvik', V[3]['name']), ('ulfarstad', V[4]['name']), ('tangholm', V[5]['name'])) if len(V) > 5 else ()):
        if told['names'].get(k) != n: bad('the village', n, 'is called', told['names'].get(k), 'in spots.json')
    for k in ('yard', 'reeds', 'reeds_from', 'guest', 'second') + (('jetty',) if len(V) > 5 else ()):
        if k not in at: bad('no', k)
    if 'altar' not in V[0] or not V[0]['altar']: bad('no altar')
    for v in V[:4]:
        if not v.get('table'): bad('no butcher\'s table at', v['name'])
    if not V[1].get('jetty'): bad(V[1]['name'], 'has no jetty')
    # what grows
    n = {}
    for d in w.home['grow']: n[int(d['l']), str(d['q'][0]).split('_')[0]] = n.get((int(d['l']), str(d['q'][0]).split('_')[0]), 0) + 1
    there = {i for i, l in enumerate(L) if i < 2 or len(L) > 9}
    for l, k, m in GROWS:
        if l in there and n.get((l, k), 0) < m: bad(n.get((l, k), 0), k, 'on', L[l].get('name', l), 'and not', m)
    for l, k in NOT:
        if n.get((l, k)): bad(k, 'on', L[l].get('name', l))
    # on foot
    I = [heights.Isle(w, i) for i in range(len(L))]
    big = I[1]
    free = lambda q, x, z, r: next(((i, j) for d in np.arange(0, r, .7) for a in np.linspace(0, 6.28, 12) for i, j in [q.ij(x + np.sin(a) * d, z + np.cos(a) * d)] if 0 <= i < q.h and 0 <= j < q.wd and q.go[i, j]), None)
    cost = big.spread([free(big, *V[0]['focus'], 12)])[0]
    m, look = w.home['mouth'], L[1].get('look')
    want = {V[1]['name']: V[1]['focus'], V[2]['name']: V[2]['focus'], "the cave's mouth": (m['x'], m['z'] + 2.5), 'the landing': (at['yard'][0] + 19, at['yard'][1] - 13.5), "where chapter 2's home is": at.get('second')}
    if look: want['the top'] = look
    else: bad('no cairn on a top')
    if 'reeds_from' in at: want['the reeds'] = at['reeds_from']
    for k, p in want.items():
        if not p: continue
        c = free(big, p[0], p[1], 6)
        if c is None or cost[c] > 1e8: bad('no way on foot from', V[0]['name'], 'to', k)
    # where a boat can land: enough of its shore from which one comes to most of the land
    for i, q in enumerate(I):
        beach = q.go & (q.C > .5) & (q.C < 2.5) & (q.H < 1.3)
        land = q.go & (q.C > 2.5)
        up = (q.cost < 1e8) & land
        if beach.sum() * q.d < 40: bad('too little shore to land on at', L[i].get('name', i))
        if up.sum() < .6 * land.sum(): bad('only %d%% of %s can be come to from its shore' % (100 * up.sum() / max(1, land.sum()), L[i].get('name', i)))
    for v in V[3:]:
        q = I[int(v['l'])]
        c = free(q, *v['focus'], 9)
        if c is None or q.cost[c] > 1e8: bad('no way from the shore to', v['name'])
    # water between them: no two nearer than boats and bridges of his own can make of it, and no skerry in the way of whoever rows from one landing to another
    S = [np.stack([q.X[::4, ::4][k], q.Z[::4, ::4][k]], 1) for q in I for k in [(q.C[::4, ::4] > 0) & (q.C[::4, ::4] < 8)]]
    for i in range(len(S)):
        for j in range(i):
            d = min(float(np.hypot(S[i][k:k + 400, None, 0] - S[j][None, :, 0], S[i][k:k + 400, None, 1] - S[j][None, :, 1]).min()) for k in range(0, len(S[i]), 400))
            if d < 90: bad('only %d m of water between %s and %s' % (d, L[j].get('name', j), L[i].get('name', i)))
    # where chapter 2's home stands
    if 'second' in at:
        x, z = at['second'][:2]
        h = lambda a, b: float(big.over(a, b))
        R = [h(x + np.sin(a) * r, z + np.cos(a) * r) for a in np.linspace(0, 6.28, 20) for r in (3, 7, 10, 12.5)]
        if max(R) - min(R) > 1.15: bad('the ground of the second home slopes %.1f m' % (max(R) - min(R)))
        D = [(d, h(x, z + d)) for d in np.arange(10, 92, 1.)]
        sea = next((d for d, y in D if y < 0), 999)
        if not 18 <= sea <= 60: bad('the beach of the second home is %d m off' % sea)
        if min(y for _, y in D) > -1.7: bad('no deep water before the second home')
    if 'reeds' in at:
        y = float(big.over(*at['reeds']))
        if not -2.0 < y < -1.2: bad('the old pike stands %.1f m deep' % -y)
    # no fence or wall runs into a doorway, and nothing stands in one (as tests/world.gd asks it)
    W, O = np.array([q[:7] for q in w.home['walls']], float), np.array([q[:5] for q in w.home['solids']], float)
    for q in w.home['v_doors']:
        a = q.get('a', 0.)
        for k in (0., .4, .8, 1.2):
            b = np.array((q['x'] + np.sin(a) * k, q['z'] + np.cos(a) * k))
            by = W[np.hypot(W[:, 0] - b[0], W[:, 1] - b[1]) < 24]
            e = by[:, 2:4] - by[:, :2]
            u = np.clip(((b - by[:, :2]) * e).sum(1) / np.maximum(1e-6, (e ** 2).sum(1)), 0, 1)
            if ((np.hypot(*(by[:, :2] + e * u[:, None] - b).T) < by[:, 4] + .25) & (by[:, 5] > q['y'] + .5) & (by[:, 6] < q['y'] + 1.2)).any() or \
                    ((np.hypot(O[:, 0] - b[0], O[:, 1] - b[1]) < O[:, 2] + .28) & (O[:, 3] > q['y'] + .5) & (O[:, 4] < q['y'] + 1.2)).any():
                bad('something stands before the door of', q['lot']['id'], 'at %.0f, %.0f' % (q['x'], q['z']))
                break
    # level ground to build on, in many places
    flat = far_from(~((np.hypot(*np.gradient(blur(big.H, 2), big.d)) < .17) & big.go & (big.H > 1.2) & ~big.edge), 12) * big.d > 7.5
    for v in V[:3]: flat &= ~((big.X > v['box'][0] - 6) & (big.X < v['box'][2] + 6) & (big.Z > v['box'][1] - 6) & (big.Z < v['box'][3] + 6))
    flat &= cost < 1e8
    sites, P = [], np.argwhere(flat)
    while len(P):
        c = P[0]
        sites.append(c)
        P = P[np.hypot(*(P - c).T) * big.d > 60]
    if len(sites) < MANY: bad('level ground to build on in only', len(sites), 'places')
    judge.told = {'sites': len(sites), 'beds': [sum(1 for b in w.home['v_beds'] if b.get('p') == v['i']) for v in V], 'grows': {k: v for k, v in sorted(n.items()) if k[0] == 1}}
    return out


if __name__ == '__main__':
    o = judge('home' + sys.argv[1].replace('0', '', sys.argv[1] == '0'))
    print('\n'.join(o) or 'whole', judge.told)

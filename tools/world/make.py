"""The world as the game has it, from the world as it was exported (assets/world/):   python tools/world/make.py ; then   sh tools/export/settle.sh
Here the starter island grew (start.py), the big island got its mountain (mountain.py), what holds for every island is seen to (tidy.py: ponds, paths, loose stones), the rivers get their valleys (rivers.py) and the villages their houses (homes.py). Run after tools/export/pack.js and pack_home.js, whose land it replaces."""
import sys, time
from base import *
import homes, mountain, rivers, south_kit, start, tidy, yards


def coarse(info, lands):
    """The coarse map of all home water, where a land has changed; the shore is nearer than it was in the sea round it."""
    q = info['far']
    F = np.frombuffer(read('far.bin'), np.float32).reshape(q['h'], q['w'], 2).copy()
    x, z = np.meshgrid(q['x0'] + np.arange(q['w']) * q['s'], q['z0'] + np.arange(q['h']) * q['s'])
    sea = F[..., 1] < -1
    b = np.digitize(F[..., 1][sea], np.arange(-260, 0, 4))
    deep = [(k * 4 - 262., float(F[..., 0][sea][b == k].mean())) for k in np.unique(b)]
    for l, m in lands:
        i = (x > l.x0 + 6) & (x < l.x0 + (l.q['W'] - 1) * l.step - 6) & (z > l.z0 + 6) & (z < l.z0 + (l.q['H'] - 1) * l.step - 6)
        h, c = np.full(x.shape, -99.), np.full(x.shape, -99.)
        h[i], c[i] = l.at(blur(l.H, 1), x[i], z[i]), l.at(l.C, x[i], z[i])
        i &= (bil(m['W'], (x - l.x0) / l.step, (z - l.z0) / l.step) > .02) & (c > -14)
        F[i] = np.stack([h[i], c[i]], -1)
    d = coast(F[..., 0], q['s'], 260, 47)
    nearer = (F[..., 0] < 0) & (d > F[..., 1] + 6)
    F[nearer] = np.stack([np.interp(d[nearer], *zip(*deep)), d[nearer]], -1)
    return F


def rules(home):
    """What the pieces he builds with are like: the same in every water, so in a file of its own (Data.rules)."""
    write('rules.json', json.dumps({k: home[k] for k in ('pieces', 'piece_list', 'piece_vars', 'bones')}, separators=(',', ':'), ensure_ascii=False).encode())


if __name__ == '__main__':
    t = time.time()
    info, w = json.loads(read('info.json')), World()
    lands = []
    for part in (start, mountain):
        lands.append(part.make(info, w))
        part.dress(*lands[-1], w)
    made = {l.i: l for l, _ in lands}
    tidied = rivers.home(info, w, tidy.all_lands(info, w, made, start))
    homes.set_down(w, {l.i: l for l, _ in tidied})      # after all other rooms: a house's rooms beyond its first come after the others in the row
    yards.home(info, w, tidied)      # and last what lies round the houses
    south_kit.roofs_on(w.rows)       # a henhouse's roof is a shape of its own
    info['wreck'] = list(start.WRECK)
    sq = json.load(open(os.path.join(FROM, 'squares.json')))
    done = {l.i: l.squares() for l, _ in tidied}
    first = {i: next(k for k, q in enumerate(sq) if q[0] == i) for i in done}
    out = []
    for k, q in enumerate(sq):
        if q[0] in done:
            if first[q[0]] == k: out += done[q[0]]
        else: out.append(q)
    json.dump(out, open(os.path.join(TO, 'squares.json'), 'w'), separators=(',', ':'))
    for l, _ in tidied: l.save()
    write('far.bin', coarse(info, lands + tidied).tobytes())
    write('info.json', json.dumps(info, separators=(',', ':'), ensure_ascii=False).encode())
    index = json.load(open(os.path.join(TO, 'index.json')))
    for n in ['info.json', 'far.bin'] + [f'land{l.i}_{c}.bin' for l, _ in tidied for c in 'hsa']:
        index[n] = len(gzip.open(os.path.join(TO, n + '.gz')).read())
    json.dump(index, open(os.path.join(TO, 'index.json'), 'w'), separators=(',', ':'))
    w.save()
    rules(w.home)
    print('%.0f s' % (time.time() - t))

"""The world as the game has it, from the world as it was exported (assets/world/):   python tools/world/make.py ; then   sh tools/export/settle.sh
Here the big island got its mountain (mountain.py). Run after tools/export/pack.js and pack_home.js, whose land it replaces."""
import sys, time
from base import *
import mountain


def coarse(info, lands):
    """The coarse map of all home water, where a land has changed."""
    q = info['far']
    F = np.frombuffer(read('far.bin'), np.float32).reshape(q['h'], q['w'], 2).copy()
    x, z = np.meshgrid(q['x0'] + np.arange(q['w']) * q['s'], q['z0'] + np.arange(q['h']) * q['s'])
    for l, m in lands:
        i = (x > l.x0 + 8) & (x < l.x0 + (l.q['W'] - 1) * l.step - 8) & (z > l.z0 + 8) & (z < l.z0 + (l.q['H'] - 1) * l.step - 8)
        i &= bil(m['W'], (x - l.x0) / l.step, (z - l.z0) / l.step) > .02
        F[i] = np.stack([l.at(blur(l.H, 1), x[i], z[i]), l.at(l.C, x[i], z[i])], -1)
    return F


if __name__ == '__main__':
    t = time.time()
    info, w = json.loads(read('info.json')), World()
    lands = [mountain.make(info, w)]
    for l, m in lands: mountain.dress(l, m, w)
    sq = json.load(open(os.path.join(FROM, 'squares.json')))
    done = {l.i: l.squares() for l, _ in lands}
    first = {i: next(k for k, q in enumerate(sq) if q[0] == i) for i in done}
    out = []
    for k, q in enumerate(sq):
        if q[0] in done:
            if first[q[0]] == k: out += done[q[0]]
        else: out.append(q)
    json.dump(out, open(os.path.join(TO, 'squares.json'), 'w'), separators=(',', ':'))
    for l, _ in lands: l.save()
    write('far.bin', coarse(info, lands).tobytes())
    write('info.json', json.dumps(info, separators=(',', ':'), ensure_ascii=False).encode())
    index = json.load(open(os.path.join(TO, 'index.json')))
    for n in ['info.json', 'far.bin'] + [f'land{l.i}_{c}.bin' for l, _ in lands for c in 'hsa']:
        index[n] = len(gzip.open(os.path.join(TO, n + '.gz')).read())
    json.dump(index, open(os.path.join(TO, 'index.json'), 'w'), separators=(',', ':'))
    w.save()
    print('%.0f s' % (time.time() - t))

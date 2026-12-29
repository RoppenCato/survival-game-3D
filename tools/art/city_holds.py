"""python tools/art/city_holds.py <folder with the .glb> [name ...] : do the data of the city's buildings (assets/models/city_buildings.json) lie where their shapes do?
An open door must be a hole in the shape, a wall that stops him must be seen, a lamp must have its dish. (`city_walk.py` looks at the data alone, so a house whose data were turned the other way passed it.)"""
import json, os, sys, math, struct
import numpy as np
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'); D = json.load(open(os.path.join(ROOT, 'assets/models/city_buildings.json'), encoding='utf8'))
KIND = {5121: 'u1', 5123: 'u2', 5125: 'u4', 5126: 'f4'}
def near(path):
    """the corners of the near shape's faces, n x 3 x 3"""
    b = open(path, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20 + n]); B = b[28 + n:]; T = []
    def acc(i): a = j['accessors'][i]; v = j['bufferViews'][a['bufferView']]; w = {'SCALAR': 1, 'VEC3': 3}[a['type']]; o = v.get('byteOffset', 0) + a.get('byteOffset', 0); return np.frombuffer(B, KIND[a['componentType']], a['count'] * w, o).reshape(-1, w)
    for q in j['meshes'][0]['primitives']: T.append(acc(q['attributes']['POSITION'])[acc(q['indices'])[:, 0].astype(int)].reshape(-1, 3, 3))
    return np.concatenate(T).astype(float)
def hits(T, a, b):
    """how many faces the line from a to b goes through"""
    a, b = np.array(a, float), np.array(b, float); lo, hi = np.minimum(a, b) - .01, np.maximum(a, b) + .01; T = T[((T.min(1) <= hi) & (T.max(1) >= lo)).all(1)]
    if not len(T): return 0
    d = b - a; e, f = T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]; p = np.cross(d, f); k = (e * p).sum(1); k = np.where(np.abs(k) < 1e-12, 1e-12, k); s = a - T[:, 0]; u = (s * p).sum(1) / k; q = np.cross(s, e); v = (q @ d) / k; t = (f * q).sum(1) / k
    return int(((u >= 0) & (v >= 0) & (u + v <= 1) & (t >= 0) & (t <= 1)).sum())
def holds(q):
        name, path = q; r = D[name]; T = near(path); told = []
        for o in r.get('doors', []):
            if not o.get('open'): continue
            a = math.radians(o['yaw']); s, c = math.sin(a), math.cos(a); y = o['y'] + o['h'] * .6; k = [hits(T, (o['x'] + c * u + s * .7, y, o['z'] - s * u + c * .7), (o['x'] + c * u - s * .3, y, o['z'] - s * u - c * .3)) for u in (-o['w'] * .25, 0, o['w'] * .25)]
            if min(k) > 0: told.append('no hole at the door %.2f, %.2f' % (o['x'], o['z']))
        for w in r.get('walls', []):
            x0, z0, x1, z1, h, lo, hi = w[:7]; L = math.hypot(x1 - x0, z1 - z0)
            if L < .6 or hi - lo < 1.5: continue
            s, c = (z1 - z0) / L, -(x1 - x0) / L; e = h + .6; seen = 0
            for t in (.2, .5, .8):
                for y in (min(max(lo, r.get('floor', 0)) + .35, hi - .2), min(max(lo, r.get('floor', 0)) + 1.1, hi - .5), (lo + hi) / 2): x, z = x0 + (x1 - x0) * t, z0 + (z1 - z0) * t; seen += hits(T, (x + s * e, y, z + c * e), (x - s * e, y, z - c * e)) > 0
            if not seen: told.append('nothing seen of the wall %s' % w)
        for o in r.get('lamps', []):
            if np.abs(T[:, 0] - (o['x'], o['y'], o['z'])).max(1).min() > .1: told.append('no dish under the lamp %.2f, %.2f, %.2f' % (o['x'], o['y'], o['z']))
        return name, told
if __name__ == '__main__':
    from multiprocessing import Pool
    G, want = sys.argv[1], sys.argv[2:]; L = [(k, os.path.join(G, k + '.glb')) for k in D if not want or k in want]; n = bad = 0
    with Pool(6) as p:
        for name, told in p.imap(holds, [q for q in L if os.path.exists(q[1])]):
            n += 1; bad += bool(told)
            for t in told[:6]: print('%-22s %s' % (name, t))
    print('CITY HOLDS: %d of %d with data that do not lie on their shape' % (bad, n))

"""Reads a troll's .glb back: what lies where and which bones it goes with. python peek.py file.glb x0,x1 y0,y1 z0,z1"""
import sys, json, struct, numpy as np
b = open(sys.argv[1], 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20 + n]); B = b[28 + n:]
def acc(i):
    a = j['accessors'][i]; v = j['bufferViews'][a['bufferView']]; t = {5126: '<f4', 5123: '<u2', 5121: 'u1', 5125: '<u4'}[a['componentType']]; w = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}[a['type']]; return np.frombuffer(B, t, a['count'] * w, v['byteOffset']).reshape(-1, w)
names = [q['name'] for q in j['nodes']]; R = [tuple(map(float, q.split(','))) for q in sys.argv[2:5]]
for m in j['meshes']:
    p = m['primitives'][0]; P = acc(p['attributes']['POSITION']); J = acc(p['attributes']['JOINTS_0']); W = acc(p['attributes']['WEIGHTS_0']); s = np.ones(len(P), bool)
    for k in range(3): s &= (P[:, k] > R[k][0]) & (P[:, k] < R[k][1])
    t = np.zeros(len(j['skins'][0]['joints']))
    for k in range(4): np.add.at(t, J[s, k], W[s, k])
    o = np.argsort(-t)[:8]; f = acc(p['indices']).reshape(-1, 3); print(m['name'], s.sum(), 'corners', s[f].all(1).sum(), 'faces', [(names[i], round(t[i] / max(s.sum(), 1), 2)) for i in o if t[i] > 0])

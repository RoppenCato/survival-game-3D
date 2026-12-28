"""Small repairs straight in a figure's .glb, without Blender: meshes put in from another file of the same bones, a colour changed, a skin moved.
  python tools/sculpt/mend.py graft game/models/people.glb parts.glb [mesh ..]      every mesh of parts.glb (or those named) takes the place of its namesake
Everything else in the file stays as it is. As functions: graft, arrays (a mesh's own numbers, to be changed), put_back."""
import os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from moves import Figure, CT, NC
KIND = {1: 'SCALAR', 2: 'VEC2', 3: 'VEC3', 4: 'VEC4', 16: 'MAT4'}; CODE = {np.dtype(v): k for k, v in CT.items()}
def raw(g, i):
    """an accessor's own numbers, of their own kind"""
    a = g.j['accessors'][i]; v = g.j['bufferViews'][a['bufferView']]; t = np.dtype(CT[a['componentType']]); n = NC[a['type']]; o = v.get('byteOffset', 0) + a.get('byteOffset', 0); st = v.get('byteStride') or t.itemsize * n
    return np.ndarray((a['count'], n), t, bytes(g.bin), o, (st, t.itemsize)).copy()
def node(g, name): return next((q for q in g.j['nodes'] if q.get('name') == name and 'mesh' in q), None)
def arrays(g, name):
    """{POSITION, NORMAL, COLOR_0, JOINTS_0, WEIGHTS_0, indices} of a mesh of one piece, and the names its joints count"""
    q = node(g, name); p = g.j['meshes'][q['mesh']]['primitives'][0]; return {**{k: raw(g, i) for k, i in p['attributes'].items()}, 'indices': raw(g, p['indices'])}, [g.names[k] for k in g.j['skins'][q['skin']]['joints']]
def add(g, x, norm=False, bounds=False):
    b = bytearray(g.bin); b += b'\0' * (-len(b) % 4); j = g.j; j['bufferViews'].append({'buffer': 0, 'byteOffset': len(b), 'byteLength': x.nbytes}); b += x.tobytes(); g.bin = bytes(b); a = {'bufferView': len(j['bufferViews']) - 1, 'componentType': CODE[x.dtype], 'count': len(x), 'type': KIND[x.shape[1]]}
    if norm: a['normalized'] = True
    if bounds: a['min'] = [float(v) for v in x.min(0)]; a['max'] = [float(v) for v in x.max(0)]
    j['accessors'].append(a); return len(j['accessors']) - 1
def put_back(g, name, A, joints=None):
    """the numbers into the mesh of that name, or a new mesh beside the others; joints: the names A's JOINTS_0 counts, when they come from another file"""
    q = node(g, name)
    if q is None:
        like = next(k for k in g.j['nodes'] if 'mesh' in k and 'skin' in k); i = len(g.j['nodes']); m = g.j['meshes'][like['mesh']]; g.j['meshes'].append({'name': name, 'primitives': [{**{k: v for k, v in m['primitives'][0].items() if k != 'targets'}, 'attributes': {}}]}); q = {'name': name, 'mesh': len(g.j['meshes']) - 1, 'skin': like['skin']}; g.j['nodes'].append(q); g.names.append(name)
        up = next((k for k in g.j['nodes'] if g.j['nodes'].index(like) in k.get('children', [])), None); (up['children'] if up else g.j['scenes'][0]['nodes']).append(i)
    if joints:
        J = [g.names[k] for k in g.j['skins'][q['skin']]['joints']]; A = dict(A); A['JOINTS_0'] = np.array([J.index(n) for n in joints], A['JOINTS_0'].dtype)[A['JOINTS_0']]
    p = g.j['meshes'][q['mesh']]['primitives'][0]; p['attributes'] = {k: add(g, v, k.startswith('COLOR'), k == 'POSITION') for k, v in A.items() if k != 'indices'}; p['indices'] = add(g, A['indices'])
def bones(dst, src, joints):
    """bones of src's skin that dst lacks (what hangs: a cape's chains), put where they hang there, with how they rest; no movement knows them"""
    for n in joints:
        k = dst.j['skins'][0]['joints']
        if n in [dst.names[i] for i in k]: continue
        i = src.names.index(n); sk = src.j['skins'][0]; up = src.names[next(m for m, q in enumerate(src.j['nodes']) if i in q.get('children', []))]; at = next(m for m in k if dst.names[m] == up); q = {a: v for a, v in src.j['nodes'][i].items() if a != 'children'}; dst.j['nodes'].append(q); dst.names.append(n); m = len(dst.j['nodes']) - 1; dst.j['nodes'][at].setdefault('children', []).append(m); k.append(m)
        b = dst.j['skins'][0]['inverseBindMatrices']; dst.j['skins'][0]['inverseBindMatrices'] = add(dst, np.concatenate([raw(dst, b), raw(src, sk['inverseBindMatrices'])[sk['joints'].index(i)][None]]).astype('<f4')); print('BONE', n, 'on', up)
def graft(dst, src, names=None):
    bones(dst, src, [src.names[i] for i in src.j['skins'][0]['joints']])
    for q in src.j['nodes']:
        n = q.get('name')
        if 'mesh' not in q or names and n not in names: continue
        A, J = arrays(src, n); put_back(dst, n, A, J); print('GRAFT', n, len(A['POSITION']), 'corners')
if __name__ == '__main__':
    if sys.argv[1] == 'graft': d = Figure(sys.argv[2]); graft(d, Figure(sys.argv[3]), sys.argv[4:] or None); d.save()

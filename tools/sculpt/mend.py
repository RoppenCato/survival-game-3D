"""Small repairs straight in a figure's .glb, without Blender: meshes put in from another file of the same bones, a colour changed, a skin moved.
  python tools/sculpt/mend.py graft game/models/people.glb parts.glb [mesh ..]      every mesh of parts.glb (or those named) takes the place of its namesake
  python tools/sculpt/mend.py lap game/models/people.glb                            the skirts of the coats made ready to sit in (LAP); after every graft of one of them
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
    for q in list(src.j['nodes']):
        n = q.get('name')
        if 'mesh' not in q or names and n not in names: continue
        A, J = arrays(src, n); on = A['WEIGHTS_0'] > 0; used = np.unique(A['JOINTS_0'][on]); at = np.zeros(len(J), A['JOINTS_0'].dtype); at[used] = np.arange(len(used)); A['JOINTS_0'] = np.where(on, at[A['JOINTS_0']], 0).astype(at.dtype); J = [J[i] for i in used]      # only the bones it hangs on: the others may be of another rig
        bones(dst, src, J); put_back(dst, n, A, J); print('GRAFT', n, len(A['POSITION']), 'corners')
def grow(path, k):
    """the whole figure k times larger, in place: skin, bones and movements. Its speeds grow with it"""
    g = Figure(path); b = bytearray(g.bin); j = g.j; done = set()
    def times(i, pick=None):
        if i in done: return
        done.add(i); a = j['accessors'][i]; v = j['bufferViews'][a['bufferView']]; n = NC[a['type']]; o = v.get('byteOffset', 0) + a.get('byteOffset', 0); q = np.ndarray((a['count'], n), '<f4', b, o, (v.get('byteStride') or 4 * n, 4))
        if pick is None: q *= k; a.update({m: [x * k for x in a[m]] for m in ('min', 'max') if m in a})
        else: q[:, pick] *= k
    for m in j['meshes']: [times(p['attributes']['POSITION']) for p in m['primitives']]
    for q in j['skins']: times(q['inverseBindMatrices'], [12, 13, 14])
    for a in j['animations']: [times(a['samplers'][c['sampler']]['output']) for c in a['channels'] if c['target']['path'] == 'translation']
    for q in j['nodes']:
        if 'translation' in q: q['translation'] = [x * k for x in q['translation']]
    import json, struct
    t = json.dumps(j, separators=(',', ':')).encode(); t += b' ' * (-len(t) % 4); b += b'\0' * (-len(b) % 4)
    open(path, 'wb').write(struct.pack('<III', 0x46546C67, 2, 28 + len(t) + len(b)) + struct.pack('<II', len(t), 0x4E4F534A) + t + struct.pack('<II', len(b), 0x004E4942) + bytes(b)); print('GROWN', path, k)
COATS = ['tunicA', 'tunicB', 'gambeson', 'mail', 'mail_under', 'apron', 'shirtBroad', 'apronHide']      # and each one's _trim. The dress and the robe are long, fall over the knees and sit well as they are
def lap(g):
    """A skirt to the knees goes with the thighs, so on a bench it stood out over them like an open bucket. Four bones lie on the thighs, one before and one behind on each, and do nothing until
    he sits; then the game (game/src/fig.gd, _lap; tools/art/studio.gd has the same) lets the cloth between his legs sink (lap) and draws what he sits on up flat under him (tail).
    Here that cloth is given to them, out of what the thigh and the shin held of it. A coat done already has nothing more to give: it can be run again."""
    sk = g.j['skins'][0]; ss = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
    for s, up in (('L', 'LeftUpLeg'), ('R', 'RightUpLeg')):
        for n in ('lap' + s, 'tail' + s):
            if n in g.names: continue
            at = g.names.index(up); m = len(g.j['nodes']); g.j['nodes'].append({'name': n}); g.names.append(n); g.j['nodes'][at].setdefault('children', []).append(m); b = raw(g, sk['inverseBindMatrices']); sk['inverseBindMatrices'] = add(g, np.concatenate([b, b[sk['joints'].index(at)][None]]).astype('<f4')); sk['joints'].append(m); print('BONE', n, 'on', up)
    for n in [c + t for c in COATS for t in ('', '_trim')]:
        if node(g, n) is None: continue
        A, J = arrays(g, n); I = J.index; P = A['POSITION'].astype(float); x, y, f = P[:, 0], P[:, 1], P[:, 2] + .012; K = A['WEIGHTS_0'].dtype; w = A['WEIGHTS_0'] / (1. if K.kind == 'f' else np.iinfo(K).max); D = np.zeros((len(P), len(J)))
        for k in range(4): np.add.at(D, (np.arange(len(P)), A['JOINTS_0'][:, k].astype(int)), w[:, k])
        near = np.abs(x) < .40      # not the hands, that hang beside it as the coat was made
        tail = ss(.02, -.07, f) * ss(.86, .66, y) * near; front = np.exp(-(np.abs(x) / .05) ** 3) * ss(-.03, .05, f) * ss(.97, .84, y) * near
        for s, legs in (('L', ('LeftUpLeg', 'LeftLeg')), ('R', ('RightUpLeg', 'RightLeg'))):
            for to, a in (('tail' + s, tail), ('lap' + s, front)):
                if D[:, I(to)].any(): continue
                for q in legs: v = D[:, I(q)] * a; D[:, I(q)] -= v; D[:, I(to)] += v
        o = np.argsort(-D, 1, kind='stable')[:, :4]; w = np.take_along_axis(D, o, 1); w /= w.sum(1, keepdims=True)
        A['JOINTS_0'] = o.astype(A['JOINTS_0'].dtype); A['WEIGHTS_0'] = w.astype('<f4') if K.kind == 'f' else np.round(w * np.iinfo(K).max).astype(K); put_back(g, n, A); print('LAP', n)
if __name__ == '__main__':
    if sys.argv[1] == 'grow': grow(sys.argv[2], float(sys.argv[3]))
    if sys.argv[1] == 'lap': d = Figure(sys.argv[2]); lap(d); d.save(*sys.argv[3:4])
    if sys.argv[1] == 'graft': d = Figure(sys.argv[2]); graft(d, Figure(sys.argv[3]), sys.argv[4:] or None); d.save()

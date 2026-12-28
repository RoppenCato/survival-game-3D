"""Set pieces from the sculpts' own packed form (out.py: <stem>.bin and .json) to one .glb a piece, as the game's lead takes them:
  python tools/sculpt/pieces_glb.py <stem> assets/models/pieces [name ..]
In each .glb a mesh `<name>.0` (near) and, when there is one, `<name>.1` (far). COLOR_0 is linear, its alpha how much the wind takes a corner. y is up, metres."""
import json, os, struct, sys
import numpy as np
def lin(c): return np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)
def write(path, name, lods, tags=(0, 1)):
    """lods: [(points, normals, colours 0..1 as seen, sway, faces)], z up; tags: what each is called after the name"""
    b = bytearray(); V_, A, M, N = [], [], [], []
    def put(x, kind, ct, norm=False, box=False, target=34962):
        b.extend(b'\0' * (-len(b) % 4)); V_.append({'buffer': 0, 'byteOffset': len(b), 'byteLength': x.nbytes, 'target': target}); b.extend(x.tobytes()); a = {'bufferView': len(V_) - 1, 'componentType': ct, 'count': len(x), 'type': kind}
        if norm: a['normalized'] = True
        if box: a['min'], a['max'] = x.min(0).tolist(), x.max(0).tolist()
        A.append(a); return len(A) - 1
    up = lambda q: np.stack([q[:, 0], q[:, 2], -q[:, 1]], 1).astype('<f4')
    for i, (p, n, c, w, f, *uv) in enumerate(lods):
        n = n / (np.linalg.norm(n, axis=1, keepdims=True) + 1e-9); C = np.round(np.concatenate([lin(np.clip(c, 0, 1)), np.clip(w, 0, 1)[:, None]], 1) * 65535).astype('<u2'); at = {'POSITION': put(up(p), 'VEC3', 5126, box=True), 'NORMAL': put(up(n), 'VEC3', 5126), 'COLOR_0': put(C, 'VEC4', 5123, True)}
        if uv: at['TEXCOORD_0'] = put(uv[0].astype('<f4'), 'VEC2', 5126)
        M.append({'name': '%s.%s' % (name, tags[i]), 'primitives': [{'attributes': at, 'indices': put(np.asarray(f).astype('<u4').reshape(-1, 1), 'SCALAR', 5125, target=34963), 'material': 0}]}); N.append({'name': '%s.%s' % (name, tags[i]), 'mesh': i})
    j = json.dumps({'asset': {'version': '2.0', 'generator': 'tools/sculpt/pieces_glb.py'}, 'scene': 0, 'scenes': [{'nodes': list(range(len(N)))}], 'nodes': N, 'meshes': M, 'materials': [{'name': 'painted', 'doubleSided': True, 'pbrMetallicRoughness': {'metallicFactor': 0, 'roughnessFactor': 1}}], 'accessors': A, 'bufferViews': V_, 'buffers': [{'byteLength': len(b)}]}).encode(); j += b' ' * (-len(j) % 4); b.extend(b'\0' * (-len(b) % 4)); os.makedirs(os.path.dirname(os.path.abspath(path)), exist_ok=True)
    open(path, 'wb').write(struct.pack('<III', 0x46546C67, 2, 28 + len(j) + len(b)) + struct.pack('<II', len(j), 0x4E4F534A) + j + struct.pack('<II', len(b), 0x004E4942) + bytes(b))
def read(stem):
    J, B = json.load(open(stem + '.json')), open(stem + '.bin', 'rb').read(); o = {}
    for k, d in J.items():
        L = []
        for l in d['lods']: v = np.frombuffer(B, np.uint8, l['v'] * 16, l['vo']).reshape(-1, 16); p = v[:, 0:6].copy().view('<i2') * l['q']; n = v[:, 8:11].copy().view('i1') / 127.0; L.append((p, n, v[:, 12:15] / 255.0, v[:, 15] / 255.0, np.frombuffer(B, '<u4', l['t'] * 3, l['io']).reshape(-1, 3)) + ((v[:, 6:8] / 255.0,) if v[:, 6:8].any() else ()))
        o[k] = L
    return o
if __name__ == '__main__':
    P = read(sys.argv[1])
    for k in sys.argv[3:] or P: write(os.path.join(sys.argv[2], k + '.glb'), k, P[k]); print('PIECE', k, [(len(l[0]), len(l[4])) for l in P[k]])

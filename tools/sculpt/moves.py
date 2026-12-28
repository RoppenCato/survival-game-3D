"""Movements written by hand, as poses in metres and degrees, straight into a figure's .glb (no Blender): what Blender's scripts here make is the body and the
clips it was born with, and this gives it the ones that were missing or poor. moves_people.py and moves_beasts.py hold the poses themselves.

A person's measure is his own: x to his LEFT, y up, z the way he faces, the hips at rest (0, .955, -.012). A pose is a dict; what a key leaves out stays as in the key before:
  h   the hips, off their place at rest [x, y, z]            hr  how they are turned [yaw, pitch (forward), roll (to his right)]
  c   the chest's turn against the world, not the hips; the back bends evenly between them      hd  the head's, the same way (pitch: down)
  sh  the shoulders [left up, left forward, right up, right forward] in degrees
  R L a hand: p where its grip is, f where the fingers point, m where the palm looks, e where the elbow points, s 1 = all of this goes with the chest, w 0 = the wrist
      just follows the arm (f and m not used)
  fR fL a foot: p where its ball is ([x, height over the sole's rest, z]), r [yaw, pitch (heel up), roll], k where the knee points, t the toes' bend back (as the heel's when left out)
Between keys every number goes along a smooth curve through them (Catmull-Rom); a clip that goes round passes from its last key into its first."""
import json, math, os, struct, sys
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'art'))
from measure import Glb, CT, NC
V = lambda *a: np.array(a, float)
D = math.pi / 180
def unit(v): return v / max(1e-9, np.linalg.norm(v))
def rx(a): c, s = math.cos(a * D), math.sin(a * D); return np.array([[1, 0, 0], [0, c, -s], [0, s, c]])
def ry(a): c, s = math.cos(a * D), math.sin(a * D); return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])
def rz(a): c, s = math.cos(a * D), math.sin(a * D); return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])
def ypr(a): return ry(a[0]) @ rx(a[1]) @ rz(a[2])
def frame(a, b):
    """the turn whose first axis is a and whose second is as near b as it can be"""
    a = unit(a); b = unit(b - a * (a @ b)); return np.stack([a, b, np.cross(a, b)], 1)
def quat(m):
    t = np.trace(m)
    if t > 0: s = math.sqrt(t + 1) * 2; q = V((m[2, 1] - m[1, 2]) / s, (m[0, 2] - m[2, 0]) / s, (m[1, 0] - m[0, 1]) / s, s / 4)
    else:
        i = int(np.argmax(np.diag(m))); j, k = (i + 1) % 3, (i + 2) % 3; s = math.sqrt(max(1e-12, 1 + m[i, i] - m[j, j] - m[k, k])) * 2; q = np.zeros(4); q[i] = s / 4; q[j] = (m[j, i] + m[i, j]) / s; q[k] = (m[k, i] + m[i, k]) / s; q[3] = (m[k, j] - m[j, k]) / s
    return q / np.linalg.norm(q)
def mat(q): x, y, z, w = q; return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)], [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)], [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])
def slerp(a, b, u):
    p, q = quat(a), quat(b); d = p @ q
    if d < 0: q = -q; d = -d
    if d > .9995: return mat(unit(p + (q - p) * u))
    t = math.acos(d); return mat((math.sin((1 - u) * t) * p + math.sin(u * t) * q) / math.sin(t))
def twist_of(m, ax):
    """how far m turns round the axis ax, in degrees"""
    q = quat(m); a = 2 * math.atan2(q[:3] @ ax, q[3]) / D; return (a + 180) % 360 - 180
def spin(ax, a):
    x, y, z = ax; c, s = math.cos(a * D), math.sin(a * D); k = np.array([[0, -z, y], [z, 0, -x], [-y, x, 0]]); return np.eye(3) + s * k + (1 - c) * k @ k
# ---------------------------------------------------------------- the file
class Figure(Glb):
    """a .glb whose movements can be read, changed and written; meshes and skins stay as they are, byte for byte"""
    def __init__(s, path):
        super().__init__(path); s.path = path; s.ix = {**{n: i for i, n in enumerate(s.names)}, **{s.names[i]: i for k in s.j.get('skins', []) for i in k['joints']}}; s.G0 = s.rest()[0]; s.R0 = {n: s.G0[i, :3, :3] / np.linalg.norm(s.G0[i, :3, :3], axis=0) for n, i in s.ix.items()}; s.P0 = {n: s.G0[i, :3, 3].copy() for n, i in s.ix.items()}; s.clips = {}
        for a in s.j.get('animations', []): s.clips[a['name']] = s._read(a)
    def _read(s, a):
        """{node: (rotations [n, 4] or None, places [n, 3] or None)}, thirty a second from nought"""
        A = s.j['accessors']; t0 = min(A[q['input']]['min'][0] for q in a['samplers']); t1 = max(A[q['input']]['max'][0] for q in a['samplers']); n = int(round((t1 - t0) * 30)) + 1; ts = t0 + np.arange(n) / 30; o = {}
        for c in a['channels']:
            q = a['samplers'][c['sampler']]; x, y = s.acc(q['input'])[:, 0], s.acc(q['output']).copy(); p = c['target']['path']
            if p == 'scale': continue
            if p == 'rotation':
                for k in range(1, len(y)):
                    if y[k] @ y[k - 1] < 0: y[k] = -y[k]
            v = np.stack([np.interp(ts, x, y[:, k]) for k in range(y.shape[1])], 1)
            if p == 'rotation': v /= np.linalg.norm(v, axis=1, keepdims=True)
            o.setdefault(c['target']['node'], [None, None])[0 if p == 'rotation' else 1] = v
        return {'n': n, 'tr': o}
    def put(s, name, frames, bones):
        """frames: for each picture ({bone: turn against its rest, in the figure's measure}, {bone: place in the figure's measure}); bones: those that are written"""
        tr = {}
        for b in bones: tr[s.ix[b]] = [np.zeros((len(frames), 4)), None]
        for f, (T, P) in enumerate(frames):
            for b in bones:
                i = s.ix[b]; g = T[b] @ s.R0[b]; pr = s.par[i]; pn = s.names[pr] if pr >= 0 else None; up = (T[pn] @ s.R0[pn]) if pn in T else (s.R0[pn] if pn else np.eye(3)); q = quat(up.T @ g); o = tr[i][0]
                if f and q @ o[f - 1] < 0: q = -q
                o[f] = q
            for b, p in P.items():
                i = s.ix[b]
                if tr[i][1] is None: tr[i][1] = np.zeros((len(frames), 3))
                pr = s.par[i]; pn = s.names[pr] if pr >= 0 else None
                tr[i][1][f] = p if pn is None else (np.linalg.inv(s.G0[pr]) @ np.append(p, 1))[:3] if pn not in T else (T[pn] @ s.R0[pn]).T @ (p - s.now[f][pn])
        s.clips[name] = {'n': len(frames), 'tr': tr}
    def save(s, path=None):
        """the meshes' and the skins' bytes as they were, the movements after them"""
        j = s.j; keep = set()
        for m in j.get('meshes', []):
            for p in m['primitives']:
                keep |= set(p['attributes'].values()); keep |= {p['indices']} if 'indices' in p else set()
                for t in p.get('targets', []): keep |= set(t.values())
        for k in j.get('skins', []): keep.add(k['inverseBindMatrices'])
        keep = sorted(keep); out = bytearray(); views, accs, new, vnew = [], [], {}, {}
        for i in keep:
            a = dict(j['accessors'][i]); v = a.get('bufferView')
            if v is None or 'sparse' in a:       # a face's key, kept as the few corners that move: written out whole, which every reader takes
                x = s.acc(i).astype('<f4') if v is not None else np.zeros((a['count'], NC[a['type']]), '<f4'); q = a.pop('sparse', None)
                if q: iv = j['bufferViews'][q['indices']['bufferView']]; vv = j['bufferViews'][q['values']['bufferView']]; n = q['count']; ii = np.frombuffer(s.bin, CT[q['indices']['componentType']], n, iv.get('byteOffset', 0) + q['indices'].get('byteOffset', 0)); x[ii] = np.frombuffer(s.bin, '<f4', n * x.shape[1], vv.get('byteOffset', 0) + q['values'].get('byteOffset', 0)).reshape(n, -1)
                out += b'\0' * (-len(out) % 4); a.update(bufferView=len(views), byteOffset=0, componentType=5126); views.append({'buffer': 0, 'byteOffset': len(out), 'byteLength': x.nbytes}); out += x.tobytes(); new[i] = len(accs); accs.append(a); continue
            if v not in vnew:
                q = dict(j['bufferViews'][v]); o = q.get('byteOffset', 0); out += b'\0' * (-len(out) % 4); q['byteOffset'] = len(out); out += s.bin[o:o + q['byteLength']]; vnew[v] = len(views); views.append(q)
            a['bufferView'] = vnew[v]; new[i] = len(accs); accs.append(a)
        for m in j.get('meshes', []):
            for p in m['primitives']:
                p['attributes'] = {k: new[q] for k, q in p['attributes'].items()}
                if 'indices' in p: p['indices'] = new[p['indices']]
                if 'targets' in p: p['targets'] = [{k: new[q] for k, q in t.items()} for t in p['targets']]
        for k in j.get('skins', []): k['inverseBindMatrices'] = new[k['inverseBindMatrices']]
        def add(x, kind, bounds=False):
            nonlocal out
            x = np.asarray(x, '<f4'); out += b'\0' * (-len(out) % 4); views.append({'buffer': 0, 'byteOffset': len(out), 'byteLength': x.nbytes}); out += x.tobytes(); a = {'bufferView': len(views) - 1, 'componentType': 5126, 'count': len(x), 'type': kind}
            if bounds: a['min'] = [float(x.min())]; a['max'] = [float(x.max())]
            accs.append(a); return len(accs) - 1
        times, an = {}, []
        for name in sorted(s.clips):
            c = s.clips[name]; ch, sa = [], []; seen = 0
            for i, (r, t) in sorted(c['tr'].items()):
                for v, way, kind in ((r, 'rotation', 'VEC4'), (t, 'translation', 'VEC3')):
                    if v is None: continue
                    if len(v) > 1 and np.abs(v - v[0]).max() < 1e-5: v = v[:1]       # what does not move is written once
                    seen = max(seen, len(v))
                    if len(v) not in times: times[len(v)] = add(np.arange(len(v)) / 30, 'SCALAR', True)
                    sa.append({'input': times[len(v)], 'output': add(v, kind), 'interpolation': 'LINEAR'}); ch.append({'sampler': len(sa) - 1, 'target': {'node': i, 'path': way}})
            if seen < c['n']:       # a still pose keeps its length
                q = next(iter(c['tr'])); r = c['tr'][q][0]; times.setdefault(c['n'], add(np.arange(c['n']) / 30, 'SCALAR', True)); k = next(k for k in ch if k['target'] == {'node': q, 'path': 'rotation'}); sa[k['sampler']] = {'input': times[c['n']], 'output': add(r, 'VEC4'), 'interpolation': 'LINEAR'}
            an.append({'name': name, 'channels': ch, 'samplers': sa})
        j['animations'] = an; j['accessors'] = accs; j['bufferViews'] = views; out += b'\0' * (-len(out) % 4); j['buffers'] = [{'byteLength': len(out)}]
        t = json.dumps(j, separators=(',', ':')).encode(); t += b' ' * (-len(t) % 4); path = path or s.path
        open(path, 'wb').write(struct.pack('<4sII', b'glTF', 2, 28 + len(t) + len(out)) + struct.pack('<I4s', len(t), b'JSON') + t + struct.pack('<I4s', len(out), b'BIN\0') + bytes(out)); print('FIGURE', path, os.path.getsize(path), 'clips', len(s.clips))
# ---------------------------------------------------------------- curves
def curve(keys, t, loop=None):
    """keys [(time, vector)], the vector at t; loop: how long a round is"""
    K = keys; n = len(K)
    if n == 1: return K[0][1].copy()
    if loop:
        t = t % loop; K = [(K[-2][0] - loop, K[-2][1]), (K[-1][0] - loop, K[-1][1])] + K + [(K[0][0] + loop, K[0][1]), (K[1][0] + loop, K[1][1])] if n > 1 else K; n = len(K)
    if t <= K[0][0]: return K[0][1].copy()
    if t >= K[-1][0]: return K[-1][1].copy()
    i = next(i for i in range(n - 1) if K[i + 1][0] > t); (tb, b), (tc, c) = K[i], K[i + 1]; w = tc - tb; u = (t - tb) / w
    ta, a = K[i - 1] if i else (tb, b); td, d = K[i + 2] if i + 2 < n else (tc, c)
    m0 = np.zeros_like(b) if i == 0 else (c - a) / (tc - ta); m1 = np.zeros_like(b) if i + 2 >= n else (d - b) / (td - tb)
    # no swinging past a key that is a turning point or a hold
    s1 = (c - b) / w; s0 = (b - a) / max(1e-6, tb - ta) if i else s1; s2 = (d - c) / max(1e-6, td - tc) if i + 2 < n else s1
    m0 = np.where(s0 * s1 <= 0, 0, np.sign(m0) * np.minimum(np.abs(m0), 3 * np.minimum(np.abs(s0), np.abs(s1)))); m1 = np.where(s1 * s2 <= 0, 0, np.sign(m1) * np.minimum(np.abs(m1), 3 * np.minimum(np.abs(s1), np.abs(s2))))
    return (2 * u ** 3 - 3 * u * u + 1) * b + (u ** 3 - 2 * u * u + u) * w * m0 + (3 * u * u - 2 * u ** 3) * c + (u ** 3 - u * u) * w * m1
# ---------------------------------------------------------------- a person
BONES = ['Hips', 'Spine', 'Spine1', 'Spine2', 'Neck', 'Head', 'LeftShoulder', 'LeftArm', 'LeftForeArm', 'LeftHand', 'RightShoulder', 'RightArm', 'RightForeArm', 'RightHand', 'LeftUpLeg', 'LeftLeg', 'LeftFoot', 'LeftToeBase', 'RightUpLeg', 'RightLeg', 'RightFoot', 'RightToeBase']
HANG = {'p': [.245, .80, .03], 'f': [.05, -1, .22], 'm': [-1, -.05, 0], 'e': [.45, -.2, -1], 's': 1, 'w': 1}      # a left hand that hangs; the right one is its mirror
def mirror(d): return {k: ([-v[0], *v[1:]] if k in 'pfme' else v) for k, v in d.items()}
def stand(x=.115, z=0, yaw=0): return {'p': [x, 0, z + .11], 'r': [yaw, 0, 0], 'k': [.10, 0, 1]}
def mfoot(d): return {'p': [-d['p'][0], *d['p'][1:]], 'r': [-d['r'][0], d['r'][1], -d['r'][2]], 'k': [-d['k'][0], *d['k'][1:]], **({'t': d['t']} if 't' in d else {})}
BASE = {'h': [0, 0, 0], 'hr': [0, 0, 0], 'c': [0, 0, 0], 'hd': [0, 0, 0], 'sh': [0, 0, 0, 0], 'L': HANG, 'R': mirror(HANG), 'fL': stand(), 'fR': mfoot(stand())}
KEYS = [('h', 3), ('hr', 3), ('c', 3), ('hd', 3), ('sh', 4)]; HK = [('p', 3), ('f', 3), ('m', 3), ('e', 3), ('s', 1), ('w', 1)]; FK_ = [('p', 3), ('r', 3), ('k', 3), ('t', 1)]
AT = {}
def _layout():
    n = 0
    for k, m in KEYS: AT[k] = slice(n, n + m); n += m
    for s in 'LR':
        for k, m in HK: AT[s + k] = slice(n, n + m); n += m
        for k, m in FK_: AT['f' + s + k] = slice(n, n + m); n += m
    return n
SIZE = _layout()
def flat(p):
    o = np.zeros(SIZE)
    for k, _ in KEYS: o[AT[k]] = p[k]
    for s in 'LR':
        for k, _ in HK: v = np.array(p[s][k], float); o[AT[s + k]] = unit(v) if k in 'fme' else v
        q = p['f' + s]
        for k, _ in FK_: o[AT['f' + s + k]] = q[k] if k in q else q['r'][1]
    return o
def poses(keys, base=None):
    """keys [(time, {..})] -> [(time, vector)], each key standing on the one before it"""
    was = {k: (dict(v) if isinstance(v, dict) else list(v)) for k, v in {**BASE, **(base or {})}.items()}; o = []
    for t, k in keys:
        for n, v in k.items(): was[n] = {**was[n], **v} if isinstance(v, dict) else list(v)
        o.append((t, flat(was)))
    return o
class Person:
    def __init__(s, fig): s.f = fig; s.P0 = fig.P0; s.short = {}; s.t = 0
    def solve(s, v):
        """({bone: turn}, {bone: place}) of a pose vector"""
        g = lambda k: v[AT[k]]; P0 = s.P0; T, P = {}, {}; T['Hips'] = ypr(g('hr')); P['Hips'] = P0['Hips'] + g('h'); C = ypr(g('c')); H = ypr(g('hd'))
        def child(b, p): P[b] = P[p] + T[p] @ (P0[b] - P0[p])
        for b, p, u in (('Spine', 'Hips', .34), ('Spine1', 'Spine', .68), ('Spine2', 'Spine1', 1)): child(b, p); T[b] = slerp(T['Hips'], C, u)
        child('Neck', 'Spine2'); T['Neck'] = slerp(C, H, .5); child('Head', 'Neck'); T['Head'] = H
        for sd, S, sg, o in (('L', 'Left', 1, 0), ('R', 'Right', -1, 2)):
            sh = S + 'Shoulder'; ar, fo, ha = S + 'Arm', S + 'ForeArm', S + 'Hand'; u, fw = v[AT['sh']][o:o + 2]; child(sh, 'Spine2'); k = float(np.clip(g(sd + 's')[0], 0, 1)); w = float(np.clip(g(sd + 'w')[0], 0, 1))
            pt = P0['Spine2']; go = lambda p: (P['Spine2'] + C @ (p - pt)) * k + p * (1 - k) ; tn = lambda d: unit((C @ d) * k + d * (1 - k))
            p = go(g(sd + 'p')); f = tn(unit(g(sd + 'f'))); m = tn(unit(g(sd + 'm'))); e = tn(unit(g(sd + 'e')))
            HR = frame(f, m) @ frame(V(sg, 0, 0), V(0, -1, 0)).T; gp = V(sg * .836, 1.386, -.008) - P0[ha]
            def arm(w3):
                a, E, W = P[ar], *joint(P[ar], w3, np.linalg.norm(P0[fo] - P0[ar]), np.linalg.norm(P0[ha] - P0[fo]), e); ax = np.cross(E - a, W - E); return E, W, unit(ax)
            # the shoulder gives a little toward a hand far off or high up
            T[sh] = C @ rz(sg * u) @ ry(-sg * fw); child(ar, sh); wr = p - HR @ gp if w > .5 else p - unit(p - P[ar]) * .10; far = np.linalg.norm(wr - P[ar]); up = max(0, wr[1] - P[ar][1]); T[sh] = C @ rz(sg * (u + 34 * up)) @ ry(-sg * (fw + 40 * max(0, far - .47) * max(0, unit(wr - P[ar]) @ C[:, 2]))); child(ar, sh)
            E, W, ax = arm(wr); u0 = unit(P0[fo] - P0[ar]); a0 = V(0, -sg, 0); d0 = unit(P0[ha] - P0[fo]); full = frame(E - P[ar], ax) @ frame(u0, a0).T; d = unit(E - P[ar]); base = T[sh]; c = base @ u0; ang = math.acos(np.clip(c @ d, -1, 1)); n = np.cross(c, d); short = (spin(unit(n), ang / D) if np.linalg.norm(n) > 1e-6 else np.eye(3)) @ base; tw = twist_of(full @ short.T, d); T[ar] = spin(d, tw * .72) @ short; P[fo] = E
            T[fo] = frame(W - E, ax) @ frame(d0, a0).T; P[ha] = W; d = unit(W - E)
            if w > .001:
                tw = twist_of(HR @ T[fo].T, d); T[ha] = slerp(T[fo], HR, w) if w < .999 else HR; T[fo] = spin(d, np.clip(tw, -110, 110) * .5 * w) @ T[fo]
            else: T[ha] = T[fo]
            ul, ll, ft, to = S + 'UpLeg', S + 'Leg', S + 'Foot', S + 'ToeBase'; child(ul, 'Hips'); F = ypr(g('f' + sd + 'r')); ball = V(0, P0[to][1], 0) + g('f' + sd + 'p'); an = ball + F @ (P0[ft] - P0[to]); E, W = joint(P[ul], an, np.linalg.norm(P0[ll] - P0[ul]), np.linalg.norm(P0[ft] - P0[ll]), unit(g('f' + sd + 'k'))); ax = unit(np.cross(E - P[ul], W - E)); a0 = V(1, 0, 0)
            T[ul] = frame(E - P[ul], ax) @ frame(P0[ll] - P0[ul], a0).T; P[ll] = E; T[ll] = frame(W - E, ax) @ frame(P0[ft] - P0[ll], a0).T; P[ft] = W; T[ft] = F; child(to, ft); T[to] = F @ rx(-g('f' + sd + 't')[0])
            for n, q in ((sd + ' foot', float(np.linalg.norm(an - W))), (sd + ' hand', float(np.linalg.norm(wr - P[ha])) if w > .5 else 0)): s.short[n] = max(s.short.get(n, (0, 0)), (q, s.t))
        return T, P
    def straight(s, v, k):
        """the hips as high as the legs let them, the longer one stretched to the part k of its length"""
        P0 = s.P0; hy = []; R = ypr(v[AT['hr']])
        for sd, S in (('L', 'Left'), ('R', 'Right')):
            j = P0['Hips'] + v[AT['h']] + R @ (P0[S + 'UpLeg'] - P0['Hips']); F = ypr(v[AT['f' + sd + 'r']]); an = V(0, P0[S + 'ToeBase'][1], 0) + v[AT['f' + sd + 'p']] + F @ (P0[S + 'Foot'] - P0[S + 'ToeBase']); L = k * (np.linalg.norm(P0[S + 'Leg'] - P0[S + 'UpLeg']) + np.linalg.norm(P0[S + 'Foot'] - P0[S + 'Leg'])); hy.append(an[1] + math.sqrt(max(.01, L * L - (j[0] - an[0]) ** 2 - (j[2] - an[2]) ** 2)) - j[1])
        v[AT['h']][1] += -.02 * math.log(math.exp(-hy[0] / .02) + math.exp(-hy[1] / .02)) + .0
    def clip(s, name, secs, keys, loop=True, base=None, more=None, lag=None, tall=None):
        """writes a movement: keys by poses(); more(t, u, vector) lays life on top; lag {channel: seconds} lets the head and the hands come after"""
        K = poses(keys, base); n = max(1, int(round(secs * 30))) + (0 if loop else 1); fr = []; s.f.now = []; s.short = {}
        for f in range(n):
            t = f / 30; v = curve(K, t, secs if loop else None)
            for k, d in (lag or {}).items():
                w = curve(K, t - d, secs if loop else None)
                for a, sl in AT.items():
                    if a == k or a[0] == k and len(k) == 1 and a[1:] in 'pfme' and len(a) == 2 and k in 'LR': v[sl] = w[sl]
            if tall: s.straight(v, tall)
            if more: more(t, t / secs, v)
            s.t = t; T, P = s.solve(v); fr.append((T, {'Hips': P['Hips']})); s.f.now.append(P)
        s.f.put(name, fr, BONES); print('%-12s %4d poses%s' % (name, n, ''.join('   %s %.0f cm short at %.2f' % (k, q[0] * 100, q[1]) for k, q in s.short.items() if q[0] > .012)))
def joint(a, t, l1, l2, pole):
    """where the knee or the elbow is and where the end really gets to"""
    d = t - a; L = np.linalg.norm(d); m = l1 + l2; r = min(L, m * .9985); r = max(r, abs(l1 - l2) + .03); n = d / max(L, 1e-9); x = (l1 * l1 - l2 * l2 + r * r) / (2 * r); h = math.sqrt(max(1e-10, l1 * l1 - x * x)); q = pole - n * (pole @ n); q = unit(q) if np.linalg.norm(q) > 1e-6 else unit(np.cross(n, V(1, 0, 0))); return a + n * x + q * h, a + n * r
def breath(amount=1.0, every=3.6, hands=1.0):
    """he breathes: the chest opens, the shoulders rise; the hands that hang go with the chest by themselves"""
    def f(t, u, v, secs=None):
        b = math.sin(2 * math.pi * t / every); v[AT['c']][1] -= 1.1 * amount * b; v[AT['sh']][0] += 1.6 * amount * b; v[AT['sh']][2] += 1.6 * amount * b; v[AT['h']][1] += .0015 * amount * b; v[AT['hd']][1] -= .35 * amount * b
    return f
# ---------------------------------------------------------------- a beast on four legs
"""A beast's measure: x to its LEFT, y up, z the way it looks. A pose:
  b   the whole trunk, off its place [x, y, z]              br  turned round the point between its hips [yaw, pitch (nose down), roll (to its right)]
  c   the shoulders' own turn against the trunk             hp  the hips' own
  m   where the muzzle is, off its place at rest; ms 1 = it goes with the shoulders, 0 = it is a place over the ground     hd  the head's turn (ms: against the shoulders)
      The neck finds its way by itself and may stretch a little: a grazing neck does.
  t   the tail [yaw, up] and its tip's                      e   the ears [left forward (laid back: minus), left out, right forward, right out]      j  the jaw's opening
  fL fR hL hR a foot: p off its place at rest [x, height, z], r the shank's lean (the hoof's end forward: plus), t the toes' bend back"""
BK = [('b', 3), ('br', 3), ('c', 3), ('hp', 3), ('m', 3), ('ms', 1), ('hd', 3), ('t', 4), ('e', 4), ('j', 1)]; LEGS = ('fL', 'fR', 'hL', 'hR')
BB = {**{k: [0] * n for k, n in BK}, 'ms': [1], **{l: {'p': [0, 0, 0], 'r': 0, 't': 0} for l in LEGS}}; BA = {}
def _lay():
    n = 0
    for k, m in BK: BA[k] = slice(n, n + m); n += m
    for l in LEGS: BA[l] = slice(n, n + 5); n += 5
    return n
BSIZE = _lay()
def bposes(keys, base=None):
    was = {k: (dict(v) if isinstance(v, dict) else list(v)) for k, v in {**BB, **(base or {})}.items()}; o = []
    for t, k in keys:
        for n, v in k.items(): was[n] = {**was[n], **v} if isinstance(v, dict) else (list(v) if isinstance(v, (list, tuple)) else [v])
        x = np.zeros(BSIZE)
        for n, _ in BK: x[BA[n]] = was[n]
        for l in LEGS: x[BA[l]] = [*was[l]['p'], was[l]['r'], was[l]['t']]
        o.append((t, x))
    return o
def least(a, b):
    """the smallest turn that brings a over b"""
    a, b = unit(a), unit(b); n = np.cross(a, b); s = np.linalg.norm(n); return np.eye(3) if s < 1e-9 else spin(n / s, math.atan2(s, a @ b) / D)
class Beast:
    def __init__(s, fig, muzzle, stretch=1.22):
        s.f = fig; s.P0 = fig.P0; s.M0 = V(*muzzle); s.st = stretch; s.short = {}; s.has = lambda b: b in fig.ix; s.t = 0
        s.bones = [b for b in ('body', 'hips', 'chest', 'neck', 'head', 'jaw', 'ear.L', 'ear.R', 'tail', 'tail2') if s.has(b)] + [l + q for l in LEGS for q in ('_up', '_lo', '_ft', '_to') if s.has(l + q)]
        s.pv = (fig.P0['hL_up'] + fig.P0['hR_up']) / 2; s.end = {l: (fig.P0[l + '_to'] if s.has(l + '_to') else V(fig.P0[l + '_ft'][0], 0, fig.P0[l + '_ft'][2] + .03)) for l in LEGS}
        s.H = fig.P0['fL_up'][1]
    def solve(s, v):
        g = lambda k: v[BA[k]]; P0 = s.P0; T, P = {}, {}; B = ypr(g('br')); T['body'] = B; P['body'] = s.pv + g('b') + B @ (P0['body'] - s.pv)
        def child(b, p): P[b] = P[p] + T[p] @ (P0[b] - P0[p])
        child('hips', 'body'); T['hips'] = B @ ypr(g('hp')); child('chest', 'body'); C = T['chest'] = B @ ypr(g('c')); child('neck', 'chest')
        k = float(np.clip(g('ms')[0], 0, 1)); mz = s.M0 + g('m'); mz = (P['chest'] + C @ (mz - P0['chest'])) * k + mz * (1 - k); h = ypr(g('hd')); H = slerp(h, C @ h, k); T['head'] = H
        hp = mz - H @ (s.M0 - P0['head']); d = hp - P['neck']; L0 = np.linalg.norm(P0['head'] - P0['neck']); L = np.linalg.norm(d); l = min(max(L, L0 * .92), L0 * s.st); s.miss('muzzle', abs(L - l)); T['neck'] = least(C @ (P0['head'] - P0['neck']), d) @ C; P['head'] = P['neck'] + unit(d) * l
        for b, t in (('jaw', rx(g('j')[0])), ('ear.L', ypr([g('e')[1], g('e')[0], 0])), ('ear.R', ypr([-g('e')[3], g('e')[2], 0]))):
            if s.has(b): child(b, 'head'); T[b] = H @ t
        if s.has('tail'): child('tail', 'hips'); a = g('t'); T['tail'] = T['hips'] @ ry(a[0]) @ rx(a[1])
        if s.has('tail2'): child('tail2', 'tail'); T['tail2'] = T['tail'] @ ry(a[2]) @ rx(a[3])
        for l in LEGS:
            q = v[BA[l]]; u, lo, ft, to = (l + z for z in ('_up', '_lo', '_ft', '_to')); child(u, 'chest' if l[0] == 'f' else 'hips'); E = s.end[l] + q[:3]; run = (E[2] - P[u][2]) - (s.end[l][2] - P0[u][2]); hi = max(.05, P[u][1] - E[1])
            lean = math.atan2(run, hi) / D * (.95 if l[0] == 'f' else .55) + q[3]; F = rx(-lean); an = E + F @ (P0[ft] - s.end[l]); a0 = V(1, 0, 0); pole = V(0, 0, -1 if l[0] == 'f' else 1)
            K, W = joint(P[u], an, np.linalg.norm(P0[lo] - P0[u]), np.linalg.norm(P0[ft] - P0[lo]), pole); ax = unit(np.cross(P0[lo] - P0[u], P0[ft] - P0[lo])); a1 = unit(np.cross(K - P[u], W - K)); a1 = a1 if a1 @ ax > 0 else -a1
            T[u] = frame(K - P[u], a1) @ frame(P0[lo] - P0[u], ax).T; P[lo] = K; T[lo] = frame(W - K, a1) @ frame(P0[ft] - P0[lo], ax).T; P[ft] = W; T[ft] = F; s.miss(l, np.linalg.norm(an - W))
            if s.has(to): child(to, ft); T[to] = rx(q[4])
        return T, P
    def miss(s, n, d): s.short[n] = max(s.short.get(n, (0, 0)), (float(d), s.t))
    def clip(s, name, secs, keys, loop=True, base=None, more=None, lag=None):
        K = bposes(keys, base); n = max(1, int(round(secs * 30))) + (0 if loop else 1); fr = []; s.f.now = []; s.short = {}
        for f in range(n):
            t = f / 30; v = curve(K, t, secs if loop else None)
            for k, d in (lag or {}).items(): v[BA[k]] = curve(K, t - d, secs if loop else None)[BA[k]]
            if more: more(t, t / secs, v)
            s.t = t; T, P = s.solve(v); fr.append((T, {'body': P['body'], 'head': P['head']})); s.f.now.append(P)
        s.f.put(name, fr, s.bones); print('  %-8s %3d poses%s' % (name, n, ''.join('   %s %.0f cm short at %.2f' % (k, q[0] * 100, q[1]) for k, q in s.short.items() if q[0] > .012)))

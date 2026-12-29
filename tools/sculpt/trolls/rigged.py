"""Moves the trolls: poses set down in the measure of a body (arm's lengths, leg's lengths, degrees), solved for the bones it has and written into its .glb as movements, thirty a second.
Plain Python (numpy). The bones have no turn of their own at rest (clay.py, Rig), so the turn of a bone against the world carries what was sculpted straight to where it goes.

A pose is a dict; what a key leaves out stays as in the key before:
  h    the hips off their rest, in leg's lengths [x to his left, y, z forward]         hr  how they turn [yaw to his left, pitch forward, roll to his right]
  c    the chest's turn against the world                                               n, hd   the neck's and the head's, against the chest
  aL aR   where the wrist is, in arm's lengths from the shoulder at rest [out, up, forward]; aLs 1: from the shoulder as it stands now, turning with the chest
  eL eR   where the elbow points [out, up, forward]                                     kL kR   the shoulder blade [up, forward] in degrees
  gL gR   the hand's turn against the forearm [yaw, pitch, roll]; gLw 1: against the world instead (0 to 1)      fL fR   the fingers: 0 as made, 1 shut, below 0 spread open
  pL pR   the ankle off its rest, in leg's lengths [out, up, forward]                   oL oR   the foot's turn [yaw out, pitch (heel up), roll]      tL tR   the toes' bend up
  qL qR   where the knee points [out, up, forward]
  ta   the tail [yaw, pitch, roll], each joint a little more than the one before
  j jaw, l the upper lids (1 shut, below 0 wide open), er ears [fold back, droop], w the thing he holds, turned against the hand [yaw, pitch, roll]; W: the same against the world, as far as Ww (0 to 1) says: at rest it points straight ahead, pitch
  90 is down, -90 up, -150 back over his head, and the hand goes half way with it; two: how far his other hand is on it as well
Between keys every number runs along a smooth curve that never shoots over; `fast`: 2 or so makes the way to that key gather speed (a blow), .5 makes it start fast and settle."""
import json, struct, math, sys, os
import numpy as np
D = math.pi / 180
def V(*a): return np.array(a, float)
def unit(v): return v / (np.linalg.norm(v) + 1e-12)
def rx(a): c, s = math.cos(a * D), math.sin(a * D); return np.array([[1, 0, 0], [0, c, -s], [0, s, c]])
def ry(a): c, s = math.cos(a * D), math.sin(a * D); return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])
def rz(a): c, s = math.cos(a * D), math.sin(a * D); return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])
def ypr(a): return ry(a[0]) @ rx(a[1]) @ rz(-a[2])
def fr(a, b): a = unit(a); b = unit(b - a * (a @ b)); return np.stack([a, b, np.cross(a, b)], 1)
def quat(m):
    t = np.trace(m)
    if t > 0: s = math.sqrt(t + 1) * 2; q = V((m[2, 1] - m[1, 2]) / s, (m[0, 2] - m[2, 0]) / s, (m[1, 0] - m[0, 1]) / s, s / 4)
    else:
        i = int(np.argmax(np.diag(m))); j, k = (i + 1) % 3, (i + 2) % 3; s = math.sqrt(max(1e-12, 1 + m[i, i] - m[j, j] - m[k, k])) * 2; q = np.zeros(4); q[i] = s / 4; q[j] = (m[j, i] + m[i, j]) / s; q[k] = (m[k, i] + m[i, k]) / s; q[3] = (m[k, j] - m[j, k]) / s
    return q / np.linalg.norm(q)
def mat(q): x, y, z, w = q; return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)], [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)], [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])
def mixrot(a, b, u):
    p, q = quat(a), quat(b)
    if p @ q < 0: q = -q
    return mat(unit(p + (q - p) * u))
def ss(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)

ZERO = dict(h=[0, 0, 0], hr=[0, 0, 0], c=[0, 0, 0], n=[0, 0, 0], hd=[0, 0, 0], j=[0], l=[0], er=[0, 0], w=[0, 0, 0], W=[0, 0, 0], Ww=[0], two=[0], ta=[0, 0, 0])
for s_ in 'LR': ZERO.update({'a' + s_: None, 'a' + s_ + 's': [0], 'e' + s_: [.35, -.3, -1], 'k' + s_: [0, 0], 'g' + s_: [0, 0, 0], 'g' + s_ + 'w': [0], 'f' + s_: [0], 'p' + s_: [0, 0, 0], 'o' + s_: [0, 0, 0], 't' + s_: [0], 'q' + s_: [.18, .1, 1]})

class Body:
    def __init__(s, path):
        b = open(path, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; s.path = path; s.j = json.loads(b[20:20 + n]); s.bin = b[28 + n:]; nodes = s.j['nodes']; J = s.j['skins'][0]['joints']; s.names = [nodes[i]['name'] for i in J]; s.par = [-1] * len(J); s.at = np.zeros((len(J), 3))
        for i in J:
            for c in nodes[i].get('children', []): s.par[c] = i
        for i in J: s.at[i] = np.array(nodes[i]['translation']) + (s.at[s.par[i]] if s.par[i] >= 0 else 0)
        s.i = {n: i for i, n in enumerate(s.names)}; P = lambda n: s.at[s.i[n]]; s.leg = np.linalg.norm(P('thiL') - P('shiL')) + np.linalg.norm(P('shiL') - P('footL')); s.arm = np.linalg.norm(P('armL') - P('foreL')) + np.linalg.norm(P('foreL') - P('handL')); s.clips = []; s.rest = {}
        for k in 'LR': s.rest['a' + k] = [abs(P('hand' + k)[0] - P('arm' + k)[0]) / s.arm * (1 if (P('hand' + k)[0] - P('arm' + k)[0]) * P('arm' + k)[0] > 0 else -1), (P('hand' + k)[1] - P('arm' + k)[1]) / s.arm, (P('hand' + k)[2] - P('arm' + k)[2]) / s.arm]
        s.bend = s.elbow(); s.lags = {}
    def elbow(s):
        o = {}
        for k in 'LR':
            for a, b, c in (('arm', 'fore', 'hand'), ('thi', 'shi', 'foot')): A, B, C = (s.at[s.i[q + k]] for q in (a, b, c)); u = unit(C - A); o[a + k] = unit((B - A) - u * ((B - A) @ u))
        return o
    def full(s, p): q = {**ZERO, **s.rest}; q.update(p); return {k: np.atleast_1d(np.array(v, float)) for k, v in q.items()}
    def two(s, A, T, a, b, c, way):
        """a limb of two bones from A to T, its joint toward `way`: the turns of both"""
        P = lambda n: s.at[s.i[n]]; ba, bb = P(b) - P(a), P(c) - P(b); la, lb = np.linalg.norm(ba), np.linalg.norm(bb); v = T - A; d = np.clip(np.linalg.norm(v), abs(la - lb) * 1.02 + 1e-4, (la + lb) * .9995); u = unit(v); w = way - u * (way @ u); w = unit(w) if np.linalg.norm(w) > 1e-4 else unit(np.cross(u, V(1, 0, 0))); x = (la * la - lb * lb + d * d) / (2 * d); h = math.sqrt(max(la * la - x * x, 0)); E = A + u * x + w * h; T2 = A + u * d
        n0 = np.cross(unit(P(c) - P(a)), s.bend[a]); n1 = np.cross(u, w); return fr(E - A, n1) @ fr(ba, n0).T, fr(T2 - E, n1) @ fr(bb, n0).T, E, T2
    def solve(s, p):
        """the turn of every bone against the world, and where the hips are"""
        N = len(s.names); R = [None] * N; P = np.zeros((N, 3)); I = s.i; side = {'L': 1, 'R': -1}
        def put(n, r): i = I[n]; pr = s.par[i]; R[i] = r; P[i] = s.at[i] + p['h'] * s.leg if pr < 0 else P[pr] + R[pr] @ (s.at[i] - s.at[pr])
        def off(v, k): return V(v[0] * side[k], v[1], v[2])
        H = ypr(p['hr']); X = ypr(p['c']); put('hips', H); sp = [n for n in ('spine1', 'spine2', 'spine3', 'chest') if n in I]
        for i, n in enumerate(sp): put(n, mixrot(H, X, (i + 1) / len(sp)))
        put('neck', X @ ypr(p['n'])); put('head', R[I['neck']] @ ypr(p['hd'])); Hd = R[I['head']]; put('jaw', Hd @ rx(p['j'][0]))
        for k in 'RL':      # what he holds hangs in his right hand; his left may be on it too
            if 'lid' + k in I: put('lid' + k, Hd @ rx(float(np.clip(p['l'][0], -1, 1)) * s.lid))
            if 'ear' + k in I: put('ear' + k, Hd @ ry(p['er'][0] * side[k]) @ rz(-p['er'][1] * side[k]))
            put('cla' + k, X @ rz(p['k' + k][0] * side[k]) @ ry(-p['k' + k][1] * side[k])); a, f, h = 'arm' + k, 'fore' + k, 'hand' + k; i = I[a]; S = P[s.par[i]] + R[s.par[i]] @ (s.at[i] - s.at[s.par[i]]); sw = float(p['a' + k + 's'][0]); v = off(p['a' + k], k) * s.arm; T = (s.at[i] + v) * (1 - sw) + (S + X @ v) * sw; e = off(p['e' + k], k); e = e * (1 - sw) + (X @ e) * sw
            tw = float(p['two'][0]) if k == 'L' and 'prop' in I else 0
            if tw: i0 = I['prop']; g0 = s.at[i0] - s.at[I['handR']]; T = T * (1 - tw) + tw * (P[i0] + R[i0] @ (s.club * .46 - g0 * V(-1, 1, 1)))
            Ra, Rf, E, T2 = s.two(S, T, a, f, h, e); put(a, Ra); put(f, Rf); w = float(p['g' + k + 'w'][0]); g = ypr(V(p['g' + k][0] * side[k], p['g' + k][1], p['g' + k][2] * side[k])); hr = mixrot(Rf @ g, g, w); ww = float(p['Ww'][0]) if 'prop' in I else 0; wr = ypr(p['W'])
            if ww and (k == 'R' or tw): hr = mixrot(hr, wr, ww * (.72 if k == 'R' else .85 * tw))
            put(h, hr)
            if k == 'R' and 'prop' in I: put('prop', mixrot(hr @ ypr(p['w']), wr, ww))
            c = float(p['f' + k][0]); B = R[I[h]]; ax = s.curl[k]
            for q in range(6):
                for z in range(4):
                    n = 'f%d%d%s' % (q, z, k)
                    if n in I: put(n, R[s.par[I[n]]] @ s.about(ax, (c * (62 if z else 50) if c > 0 else c * (26 if z == 0 else 12)) * (1 - .06 * q)))
            for z in range(3):
                n = 'th%d%s' % (z, k)
                if n in I: put(n, R[s.par[I[n]]] @ s.about(s.thumb[k], (34 if c > 0 else 20) * c))
            t, q, o = 'thi' + k, 'shi' + k, 'foot' + k; i = I[t]; S = P[s.par[i]] + R[s.par[i]] @ (s.at[i] - s.at[s.par[i]]); T = s.at[I[o]] + off(p['p' + k], k) * s.leg; Ra, Rf, E, T2 = s.two(S, T, t, q, o, off(p['q' + k], k)); put(t, Ra); put(q, Rf); put(o, ypr(V(p['o' + k][0] * side[k], p['o' + k][1], p['o' + k][2] * side[k]))); put('toe' + k, R[I[o]] @ rx(-p['t' + k][0]))
        for z in range(1, 6):      # a cow's tail
            if 'tail%d' % z in I: put('tail%d' % z, R[s.par[I['tail%d' % z]]] @ ypr(p['ta'] * (.6 + .3 * z)))
        for i in range(N):
            if R[i] is None: put(s.names[i], R[s.par[i]])
        return R, P
    def about(s, ax, a): x, y, z = ax; c, q = math.cos(a * D), math.sin(a * D); k = np.array([[0, -z, y], [z, 0, -x], [-y, x, 0]]); return np.eye(3) + q * k + (1 - c) * k @ k
    lid = 26.0; club = V(.08, .05, 1)
    def hands(s):
        """round which axis the fingers shut, found on the hand as it was made: from its fingers' way and where its thumb is"""
        s.curl, s.thumb = {}, {}
        for k in 'LR':
            P = lambda n: s.at[s.i[n]]; al = unit(P('f10' + k) - P('hand' + k)); ac = P('f00' + k) - P('f20' + k) if 'f20' + k in s.i else P('f00' + k) - P('f10' + k); ac = unit(ac - al * (ac @ al)); nn = np.cross(ac, al); tip = P('f11' + k) - P('f10' + k); tip2 = P('f12' + k) - P('f11' + k) if 'f12' + k in s.i else tip; ax = np.cross(unit(tip), unit(tip2)); s.curl[k] = ac if ac @ ax > 0 else -ac
            t0, t1 = P('th0' + k), P('th1' + k); s.thumb[k] = unit(np.cross(t1 - t0, (P('f10' + k) - t0)))
    # ------------------------------------------------------------------------------------------------- movements
    def keyed(s, name, keys, loop=False, after=None, delay=None):
        """keys: [(second, pose)]. delay: {what: seconds it comes late}"""
        T = np.array([k[0] for k in keys], float); poses = []; cur = {}
        for _, p in keys: cur = {**cur, **{k: v for k, v in p.items() if k != 'fast'}}; poses.append(s.full(cur))
        fast = [k[1].get('fast', 1.0) for k in keys]; n = int(round(T[-1] * 30)); tt = np.arange(n if loop else n + 1) / 30; L = T[-1]; delay = {**{'hd': .05, 'n': .03, 'er': .08, 'fL': .04, 'fR': .04}, **(delay or {})}; ch = {}
        for k in poses[0]:
            Y = np.array([p[k] for p in poses]); t = tt - (delay.get(k, 0) if (loop or True) else 0); t = np.mod(t, L) if loop else np.clip(t, 0, L); ch[k] = curve(T, Y, t, loop, fast)
        s.bake(name, [{k: ch[k][f] for k in ch} for f in range(len(tt))], loop, after)
    def flow(s, name, secs, f, after=None):
        """a movement that goes round, given as a function of 0 to 1"""
        n = int(round(secs * 30)); s.bake(name, [s.full(f(i / n)) for i in range(n)], True, after)
    def bake(s, name, frames, loop, after=None):
        if after: frames = after(frames)
        n = len(frames); Q = np.zeros((n, len(s.names), 4)); T = np.zeros((n, 3)); s.track = getattr(s, 'track', {}); keep = {b: [] for b in ('footL', 'footR', 'handL', 'handR', 'head', 'prop') if b in s.i}
        for f, p in enumerate(frames):
            R, P = s.solve(p); T[f] = P[0]
            for i in range(len(s.names)):
                q = quat(R[i] if s.par[i] < 0 else R[s.par[i]].T @ R[i])
                if f and q @ Q[f - 1, i] < 0: q = -q
                Q[f, i] = q
            for b in keep: keep[b].append(P[s.i[b]].copy())
        s.track[name] = {b: np.array(v) for b, v in keep.items()}; s.clips.append((name, Q, T, loop))
    def save(s, path=None):
        """the movements go behind the meshes; those it had are left out"""
        j = json.loads(json.dumps(s.j)); used = 0; mesh_acc = set()
        for m in j['meshes']:
            for p in m['primitives']: mesh_acc |= set(p['attributes'].values()) | {p['indices']}
        mesh_acc.add(j['skins'][0]['inverseBindMatrices']); keep = max(mesh_acc) + 1; j['accessors'] = j['accessors'][:keep]; nv = max(a['bufferView'] for a in j['accessors']) + 1; j['bufferViews'] = j['bufferViews'][:nv]; end = max(v['byteOffset'] + v['byteLength'] for v in j['bufferViews']); b = bytearray(s.bin[:end]); j['animations'] = []
        def put(x, kind, mm=False):
            while len(b) % 4: b.append(0)
            j['bufferViews'].append({'buffer': 0, 'byteOffset': len(b), 'byteLength': x.nbytes}); b.extend(x.tobytes()); d = {'bufferView': len(j['bufferViews']) - 1, 'componentType': 5126, 'count': len(x), 'type': kind}
            if mm: d['min'], d['max'] = [float(x.min())], [float(x.max())]
            j['accessors'].append(d); return len(j['accessors']) - 1
        for name, Q, T, loop in s.clips:
            n = len(Q); t = put((np.arange(n) / 30).astype('<f4'), 'SCALAR', True); S, C = [], []
            for i in range(len(s.names)):
                if np.abs(Q[:, i] - V(0, 0, 0, 1)).max() < 1e-5: continue
                S.append({'input': t, 'output': put(Q[:, i].astype('<f4'), 'VEC4'), 'interpolation': 'LINEAR'}); C.append({'sampler': len(S) - 1, 'target': {'node': i, 'path': 'rotation'}})
            S.append({'input': t, 'output': put(T.astype('<f4'), 'VEC3'), 'interpolation': 'LINEAR'}); C.append({'sampler': len(S) - 1, 'target': {'node': 0, 'path': 'translation'}}); j['animations'].append({'name': name, 'samplers': S, 'channels': C})
        while len(b) % 4: b.append(0)
        j['buffers'][0]['byteLength'] = len(b); t = json.dumps(j).encode(); t += b' ' * (-len(t) % 4); open(path or s.path, 'wb').write(struct.pack('<III', 0x46546C67, 2, 28 + len(t) + len(b)) + struct.pack('<II', len(t), 0x4E4F534A) + t + struct.pack('<II', len(b), 0x004E4942) + b); print('MOVES', len(s.clips), 'movements,', round(len(b) / 1e6, 1), 'MB')

def curve(T, Y, t, loop, fast):
    """a smooth way through the keys that never shoots over them"""
    n = len(T); h = np.diff(T); d = np.diff(Y, axis=0) / h[:, None]; m = np.zeros_like(Y)
    def tan(a, b, ha, hb): w1, w2 = 2 * hb + ha, hb + 2 * ha; return np.where(a * b > 0, (w1 + w2) / (w1 / np.where(a == 0, 1, a) + w2 / np.where(b == 0, 1, b) + 1e-12), 0)
    for i in range(1, n - 1): m[i] = tan(d[i - 1], d[i], h[i - 1], h[i])
    if loop: m[0] = m[-1] = tan(d[-1], d[0], h[-1], h[0])
    i = np.clip(np.searchsorted(T, t, side='right') - 1, 0, n - 2); u = np.clip((t - T[i]) / h[i], 0, 1); g = np.array(fast)[i + 1]; warp = g != 1; u = np.where(g > 1, u ** g, np.where(g < 1, 1 - (1 - u) ** (1 / np.maximum(g, .1)), u)); m0, m1 = np.where(warp[:, None], d[i], m[i]), np.where(warp[:, None], d[i], m[i + 1]); H = h[i][:, None]; u = u[:, None]
    return Y[i] * (1 + 2 * u) * (1 - u) ** 2 + m0 * H * u * (1 - u) ** 2 + Y[i + 1] * u * u * (3 - 2 * u) + m1 * H * u * u * (u - 1)
def wave(u, off=0.0): return math.sin((u + off) * 2 * math.pi)
def step(u, duty):
    """one foot through a round: (where along its stride, 1 before and -1 behind; how high, 0 to 1; how far into the swing, 0 to 1 or None while it stands)"""
    u %= 1.0
    if u < duty: return 1 - 2 * u / duty, 0.0, None
    k = (u - duty) / (1 - duty); e = k * k * (3 - 2 * k); return -1 + 2 * (k + .55 * (e - k)), math.sin(math.pi * k ** .85) ** 1.1, k

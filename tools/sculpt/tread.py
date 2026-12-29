"""How a four-legged figure treads, straight from its .glb:   python tread.py wolf.glb [more.glb]                says it
                                                           python tread.py wolf.glb out.glb mend [only=walk] [gallop]   and mends it
For walk, trot and run: the pace the movement is made for (how fast a standing paw goes back; the game has to play it at its own speed / this), how long a paw stands, how deep one sinks, and in which order they
land, in parts of a round after the left hind. A walk is hL 0, fL .25, hR .5, fR .75 for every beast; a trot has the paws crosswise together (hL with fR); a gallop lands the hind pair, then the fore pair.
mend: a run of few poses is laid out anew in 40 or more, each sole on the ground while it stands (lay). gallop: the boar's, its run with a longer stride. A walk whose fore half goes with the wrong hind foot gets it later by what is missing (chest, neck, head and forelegs together); then every leg is bent anew so that its foot is where the movement had it, and no sole goes
under the ground. Meshes, bones and the other movements stay as they are. Why: the crosswise walk (hL fR hR fL) is a monkey's; on a cat, a dog or a cow it looks odd before one can say what is wrong."""
import os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from moves import Figure, mat, quat
LEGS = ('hL', 'fL', 'hR', 'fR'); GAITS = ('walk', 'trot', 'run', 'gallop'); WALK = .25; POSES = 40
unit = lambda v: v / max(1e-9, np.linalg.norm(v))
def tracks(f, name, late=0.0, only=None):
    """the places and turns of every bone against its parent, `late` poses further on for the bones in `only`"""
    c = f.clips[name]; n = c['n']; tr = np.array([q.get('translation', [0, 0, 0]) for q in f.nodes], float)[None].repeat(n, 0); ro = np.array([q.get('rotation', [0, 0, 0, 1]) for q in f.nodes], float)[None].repeat(n, 0)
    x = (np.arange(n) + late) % n; a = np.floor(x).astype(int) % n; b = (a + 1) % n; u = (x - np.floor(x))[:, None]
    for i, (r, t) in c['tr'].items():
        go = late and (only is None or i in only)
        if r is not None: ro[:, i] = (lambda p, q: (lambda m: m / np.linalg.norm(m, axis=1, keepdims=True))(p + (q * np.where((p * q).sum(1, keepdims=True) < 0, -1, 1) - p) * u))(r[a], r[b]) if go else r
        if t is not None: tr[:, i] = t[a] + (t[b] - t[a]) * u if go else t
    return tr, ro
def world(f, tr, ro): return f.world(tr, ro, np.array([q.get('scale', [1, 1, 1]) for q in f.nodes], float)[None].repeat(len(tr), 0))
def legs(f): return [l for l in LEGS if l + '_up' in f.ix]
def soles(f):
    """of each foot the corners of the skin that hang on it"""
    o = {}
    for sk in f.skins():
        for l in legs(f):
            on = np.isin(sk[2], [f.ix[l + q] for q in ('_ft', '_to') if l + q in f.ix]); k = (sk[3] * on).sum(1) > .7
            if l not in o and k.sum() > 8: o[l] = (sk[0], sk[1][k], sk[2][k], sk[3][k], sk[4], sk[5])
    return o
def low(f, G, so): return {l: np.array([f.skinned(g, s)[:, 1].min() for g in G]) for l, s in so.items()}
def tread(f, name, G=None, so=None):
    """{pace, stands, sinks, lands {leg: part of a round}, short}"""
    G = world(f, *tracks(f, name)) if G is None else G; so = soles(f) if so is None else so; L = legs(f); n = len(G); K = 20; x = np.arange(n * K) / K
    P = np.stack([G[:, f.ix[l + '_to'] if l + '_to' in f.ix else f.ix[l + '_ft']][:, :3, 3] for l in L], 1); Q = np.stack([np.stack([np.interp(x, np.arange(n + 1), np.r_[P[:, k, d], P[0, k, d]]) for d in (1, 2)], 1) for k in range(len(L))], 1)
    leg = np.mean([np.linalg.norm(f.P0[l + '_up'] - f.P0[l + '_ft']) for l in L]); h = Q[..., 0]; back = -(np.roll(Q[..., 1], -1, 0) - Q[..., 1]) * K * 30; at = h.min(0); v = np.median(back[(h < at + .012 * leg) & (back > 0)]); on = (h < at + .030 * leg) & (abs(back - v) < .3 * v); land = []
    for k in range(len(L)):
        r = np.r_[on[:, k], on[:, k]]; e = np.flatnonzero(np.diff(np.r_[0, r, 0])); land.append(max(zip(e[1::2] - e[::2], e[::2]))[1] % (n * K) / (n * K) if len(e) else 0)
    return dict(pace=v, secs=n / 30, stands=on.mean(), sinks=-min(0, min(q.min() for q in low(f, G, so).values())), lands={l: round((q - land[0]) % 1, 2) for l, q in zip(L, land)})
def say(f, name, t): L = sorted(t['lands'], key=lambda l: t['lands'][l]); print('  %-6s made for %5.2f m/s, a round %.2f s, a stride %.2f m, a paw stands %2.0f%%, sinks %4.1f mm, lands %s' % (name, t['pace'], t['secs'], t['pace'] * t['secs'], 100 * t['stands'], 1000 * t['sinks'], ' '.join('%s %.2f' % (l, t['lands'][l]) for l in L)))
def limb(G, f, l, k, to, turn):
    """the two upper bones of a leg bent so that its foot comes to a place, the foot turned as told; what is missing (m)"""
    i, j, e = (f.ix[l + q] for q in ('_up', '_lo', '_ft')); a = G[k, i, :3, 3]; u = G[k, j, :3, 3] - a; w = G[k, e, :3, 3] - G[k, j, :3, 3]; c = u + w; l1, l2 = np.linalg.norm(u), np.linalg.norm(w); n = to - a; far = np.linalg.norm(n); d = np.clip(far, abs(l1 - l2) + .003, l1 + l2 - .001); n = n / far
    def about(ax, an): x, y, z = ax; K = np.array([[0, -z, y], [z, 0, -x], [-y, x, 0]]); return np.eye(3) + np.sin(an) * K + (1 - np.cos(an)) * K @ K
    def between(p, q): ax = np.cross(p, q); s = np.linalg.norm(ax); return about(ax / s, np.arctan2(s, p @ q)) if s > 1e-9 else np.eye(3)
    ang = lambda p, q: np.arctan2(np.linalg.norm(np.cross(p, q)), p @ q); ax = unit(np.cross(c, u)); A = about(ax, np.arccos(np.clip((l1 * l1 + d * d - l2 * l2) / (2 * l1 * d), -1, 1)) - ang(c, u)); B = about(ax, np.arccos(np.clip((l1 * l1 + l2 * l2 - d * d) / (2 * l1 * l2), -1, 1)) - ang(-u, w)) @ A
    u, w = A @ u, B @ w; r = between(unit(u + w), n); G[k, i, :3, :3] = r @ A @ G[k, i, :3, :3]; G[k, j, :3, :3] = r @ B @ G[k, j, :3, :3]; G[k, j, :3, 3] = a + r @ u; G[k, e, :3, 3] = a + r @ (u + w); G[k, e, :3, :3] = turn; return abs(far - d)
def between(x, t):
    """numbers given at 0, 1, 2 ... that go round, along a smooth curve through them (Catmull-Rom), at the places t"""
    n = len(x); i = np.floor(t).astype(int); u = (t - i).reshape(-1, *[1] * (x.ndim - 1)); a, b, c, d = (x[(i + k) % n] for k in (-1, 0, 1, 2))
    return b + .5 * u * (c - a + u * (2 * a - 5 * b + 4 * c - d + u * (3 * (b - c) + d - a)))
def turns(q, t):
    """the same for turns [n, 4]"""
    q = q.copy()
    for k in range(1, len(q)):
        if q[k] @ q[k - 1] < 0: q[k] = -q[k]
    r = between(np.r_[q, -q] if q[-1] @ q[0] < 0 else q, t)      # some come round with their sign turned
    return r / np.linalg.norm(r, axis=1, keepdims=True)
ease = lambda x: (lambda u: u * u * (3 - 2 * u))(np.clip(x, 0, 1))
def bob(want, A, l1, l2, on, up, less):
    """how much higher the trunk has to go, place by place in a round, so that every standing leg reaches the ground and none is folded up under it: the smoothest small change of the height it had (up) that does it.
    want, A: where each foot is to be and where its leg hangs from [legs, N, 3]; on: when it stands"""
    N = len(up); w = 2 * np.pi * np.arange(N) / N; B = np.stack([np.ones(N)] + [q(k * w) for k in (1, 2, 3) for q in (np.cos, np.sin)], 1); flat = np.linalg.lstsq(B, (less - 1) * (up - up.mean()), rcond=None)[0]; c = flat.copy(); stiff = np.diag([.05, .3, .3, 1, 1, 2, 2]) * N * .02
    for _ in range(60):
        M = stiff.copy(); r = stiff @ (flat - c)
        for k in range(len(A)):
            n = A[k] + np.stack([0 * w, B @ c, 0 * w], 1) - want[k]; far = np.linalg.norm(n, axis=1); full = l1[k] + l2[k]; off = np.where(far > .925 * full, .915 * full - far, np.where(far < .70 * full, .71 * full - far, 0)) * on[k]; j = np.flatnonzero(off)
            if len(j): J = B[j] * (n[j, 1] / far[j])[:, None]; M += J.T @ J; r += J.T @ off[j]
        c = c + .6 * np.linalg.solve(M, r)
    return B @ c
FULL, OFF = .97, .94      # no beast runs on a leg quite straight: from there the hock would snap as the foot leaves the ground. So far a leg goes in the air, and so far when it lifts
BOB = .75      # they bobbed up and down more than any beast does: the deer by 30 cm in every bound
def lay(f, name, to=None, stands=None, reach=1.0, spine=1.0, cut=None):
    """a run laid out anew in many poses (they come out of Blender in 12, and between two of them a foot swung under the ground): the body along smooth curves, and every foot, while it stands, with its sole on the
    ground and going back as fast as the others. to: under a name of its own; stands: the part of a round a foot stands (less than it did: a longer stride); reach: how much further it goes back; spine: how much more the
    back bends. The clip lasts as much longer as it has more poses: the game goes by the length of a stride, not by its time. Gives back tread() of it and what a standing leg is too short (m).
    cut: how much sooner a foot has to come down or lift, for its leg does not reach so far (it finds that out itself)"""
    cut = cut or {}
    so = soles(f); n = f.clips[name]['n']; m = max(1, round(POSES / n + .4)); N = n * m; U = np.arange(N) / N; T = U * n; tr, ro = tracks(f, name); G0 = world(f, tr, ro); L = legs(f)
    TR = between(tr, T); RO = np.stack([turns(ro[:, i], T) for i in range(ro.shape[1])], 1)
    for b in ('body', 'hips', 'chest', 'neck', 'head') if spine != 1 else ():
        if b in f.ix: q = RO[:, f.ix[b]]; mid = unit(q.mean(0)); q = mid + (q - mid) * spine; RO[:, f.ix[b]] = q / np.linalg.norm(q, axis=1, keepdims=True)
    leg = np.mean([np.linalg.norm(f.P0[l + '_up'] - f.P0[l + '_ft']) for l in L]); size = np.linalg.norm(G0[0, f.ix[L[0] + '_ft'], :3, :3], axis=0)
    def hung(i, K): a = np.tile(np.eye(4), (len(K), 1, 1)); a[:, :3, :3] = [mat(q) for q in K]; a[:, :3, 3] = tr[0, i]; return a
    def feet(l, t):
        """where the foot of a leg is at the places t of its round, how it is turned, its toe, and how low its sole is"""
        e = f.ix[l + '_ft']; toe = f.ix.get(l + '_to'); P = between(G0[:, e, :3, 3], t); Q = turns(np.array([quat(g[:3, :3] / size) for g in G0[:, e]]), t); K = turns(ro[:, toe], t) if toe else None
        g = np.tile(np.eye(4), (len(t), 1, 1)); g[:, :3, :3] = np.array([mat(q) * size for q in Q]); g[:, :3, 3] = P; g = np.einsum('kab,bc,icd->kiad', g, np.linalg.inv(f.G0[e]), f.G0)      # the rest of the leg stiff behind it: some of the skin hangs on that too
        if toe: g[:, toe] = g[:, e] @ hung(toe, K)
        return P, Q, K, low(f, g, {l: so[l]})[l]
    seen = {}
    for l in L: P, _, _, h = feet(l, T); seen[l] = np.maximum(h, 0), -(np.roll(P[:, 2], -1) - np.roll(P[:, 2], 1)) * N / 2
    v = np.median(np.concatenate([b[(h < h.min() + .03 * leg) & (b > 0)] for h, b in seen.values()])); was = {}      # v: metres a round
    for l, (h, back) in seen.items():
        on = (h < h.min() + .07 * leg) & (back > .55 * v); r = np.r_[on, on]; e = np.flatnonzero(np.diff(np.r_[0, r, 0])); a, b = max(zip(e[::2], e[1::2]), key=lambda x: min(N, x[1] - x[0])); was[l] = a / N % 1, min(N, b - a) / N
    mid_ = lambda l: (np.arange(N) / N - was[l][0]) % 1; v = np.median([np.median(seen[l][1][(mid_(l) > .2 * was[l][1]) & (mid_(l) < .8 * was[l][1])]) for l in L])
    pace = v * np.mean([w for _, w in was.values()]) / stands * reach if stands else v; goal, lo_, hi_ = {}, {}, {}
    for l in L:
        a, w = was[l]; w2 = stands or w; mid = a + w / 2; x = (U - mid + .5) % 1 - .5; at_ = abs(x) <= w2 / 2; lo, hi = np.array([-w2, w2]) / 2 + cut.get(l, [0, 0]) * np.array([1, -1]); inn = (x >= lo) & (x <= hi)      # its own time: quicker through the stand, slower through the air
        P, Q, K, h = feet(l, (mid + np.where(at_, x * w / w2, np.sign(x) * (w / 2 + (abs(x) - w2 / 2) * (1 - w) / (1 - w2)))) % 1 * n); dz = P[np.argmin(abs(x)), 2] - pace * x - P[:, 2]
        def out(d, x=x, inn=inn, lo=lo, hi=hi):
            """what is put right while it stands goes out of it gently after, and comes into it before"""
            for o, k in ((x > hi, np.argmax(np.where(inn, x, -9))), (x < lo, np.argmin(np.where(inn, x, 9)))): d[o] = d[k] * (1 - ease(np.maximum(lo - x[o], x[o] - hi) / .16))
            return d
        P[:, 2] += out(dz); P[:, 1] += np.where(inn, -h, np.maximum(out(-h), -h)); goal[l] = P, Q, inn, out, x; lo_[l], hi_[l] = lo, hi
        if K is not None: RO[:, f.ix[l + '_to']] = K
    G = world(f, TR, RO); at = lambda s_: np.array([G[:, f.ix[l + s_], :3, 3] for l in L]); A, J, E = at('_up'), at('_lo'), at('_ft'); b = f.ix['body']
    s_ = bob(np.array([goal[l][0] for l in L]), A, np.linalg.norm(J - A, axis=2)[:, 0], np.linalg.norm(E - J, axis=2)[:, 0], np.array([goal[l][2] for l in L]), TR[:, b] @ G0[0, f.par[b], :3, :3][1], BOB if n < 30 else 1); TR[:, b] += s_[:, None] * np.linalg.inv(G0[0, f.par[b], :3, :3])[:, 1]; G = world(f, TR, RO); short = 0; more = {}
    for l in L:
        P, Q, inn, out, x = goal[l]; ii = [f.ix[l + s_] for s_ in ('_up', '_lo', '_ft')]
        for go in range(3):      # and once more by the sole as it came out
            a = G[:, ii[0], :3, 3]; n_ = P - a; far = np.linalg.norm(n_, axis=1); full = np.linalg.norm(G[0, ii[1], :3, 3] - a[0]) + np.linalg.norm(G[0, ii[2], :3, 3] - G[0, ii[1], :3, 3]); u = far / full; miss = np.maximum(0, far - OFF * full)
            soft = np.where(u > .88, .88 + (FULL - .88) * (1 - np.exp(-np.maximum(0, u - .88) / (FULL - .88))), u); air = ease(np.maximum(lo_[l] - x, x - hi_[l]) / .10); u = np.minimum(u, FULL) * (1 - air) + soft * air
            for k in range(N): limb(G, f, l, k, a[k] + n_[k] * u[k] * full / far[k], mat(Q[k]) * size)
            if l + '_to' in f.ix: G[:, f.ix[l + '_to']] = G[:, ii[2]] @ hung(f.ix[l + '_to'], RO[:, f.ix[l + '_to']])
            if go < 2: h = low(f, G, {l: so[l]})[l]; P[:, 1] += np.where(inn, -h, np.maximum(out(-h), -h))
        short = max(short, miss[inn].max())
        if miss[inn].max() > .003: k = np.argmax(np.where(inn, miss, 0)); more[l] = np.array(cut.get(l, [0, 0])) + ([0, 1 / N] if x[k] > 0 else [1 / N, 0])
        for k in range(N):
            for i in ii: p = G[k, f.par[i], :3, :3]; r = quat((p / np.linalg.norm(p, axis=0)).T @ (G[k, i, :3, :3] / np.linalg.norm(G[k, i, :3, :3], axis=0))); RO[k, i] = -r if k and r @ RO[k - 1, i] < 0 else r
    if more and sum(sum(c) for c in cut.values()) < .5: return lay(f, name, to, stands, reach, spine, {**cut, **more})
    new = {i: [RO[:, i].copy() if r is not None else None, TR[:, i].copy() if t is not None else None] for i, (r, t) in f.clips[name]['tr'].items()}
    for l in L:
        for i in [f.ix[l + s_] for s_ in ('_up', '_lo', '_ft', '_to') if l + s_ in f.ix]: new.setdefault(i, [None, None])[0] = RO[:, i].copy()
    new[b][1] = TR[:, b].copy(); f.clips[to or name] = {'n': N, 'tr': new}; return tread(f, to or name, so=so), short
def gallop(f):
    """a heavy beast at full speed: its run with a stride half as long again"""
    return lay(f, 'run', 'gallop', stands=.19, reach=1.06, spine=1.25)
def mend(f, name):
    """puts the movement right in the Figure f (f.save writes it)"""
    so = soles(f); was = tread(f, name, so=so); n = f.clips[name]['n']; late = 0.0
    if name == 'walk' and 'chest' in f.ix and abs(was['lands'].get('fL', WALK) - WALK) > .09: late = ((was['lands']['fL'] - WALK) % 1) * n
    front = {i for i in f.order if i == f.ix.get('chest')}
    for i in f.order:
        if f.par[i] in front: front.add(i)
    want = {l: world(f, *(tracks(f, name, late) if l[0] == 'f' and late else tracks(f, name))) for l in legs(f)}; tr, ro = tracks(f, name, late, front); G = world(f, tr, ro); short = 0
    for l in legs(f):
        e = f.ix[l + '_ft']; up = np.maximum(0, -low(f, want[l], {l: so[l]})[l]) if l in so else np.zeros(n)
        for k in range(n):
            short = max(short, limb(G, f, l, k, want[l][k, e, :3, 3] + [0, up[k], 0], want[l][k, e, :3, :3]))
            for i in (f.ix[l + '_up'], f.ix[l + '_lo'], e): p = G[k, f.par[i], :3, :3]; q = quat((p / np.linalg.norm(p, axis=0)).T @ (G[k, i, :3, :3] / np.linalg.norm(G[k, i, :3, :3], axis=0))); ro[k, i] = -q if k and q @ ro[k - 1, i] < 0 else q
    c = f.clips[name]['tr']
    for i in c: c[i] = [ro[:, i].copy() if c[i][0] is not None or i in front else None, tr[:, i].copy() if c[i][1] is not None else None]
    for l in legs(f):
        for q in ('_up', '_lo', '_ft'): c.setdefault(f.ix[l + q], [None, None])[0] = ro[:, f.ix[l + q]].copy()
    if name == 'run' and n < 30 and len(legs(f)) == 4: now, short = lay(f, name); return was, now, short
    return was, tread(f, name, so=so), short
if __name__ == '__main__':
    A = [a for a in sys.argv[1:] if '=' not in a and a not in ('mend', 'gallop')]; only = next((a[5:].split(',') for a in sys.argv if a.startswith('only=')), GAITS)
    if not A: sys.exit(__doc__)
    if 'mend' not in sys.argv:
        for p in A:
            f = Figure(p); print(os.path.basename(p)); so = soles(f)
            for g in GAITS:
                if g in f.clips and legs(f) and g in only: say(f, g, tread(f, g, so=so))
    else:
        f = Figure(A[0])
        for g in GAITS:
            if g in f.clips and g in only: a, b, short = mend(f, g); say(f, g, a); say(f, g, b); print('        a leg is at most %.1f mm too short' % (1000 * short))
        if 'gallop' in sys.argv: t, short = gallop(f); say(f, 'gallop', t); print('        a leg is at most %.1f mm too short' % (1000 * short))
        f.save(A[1])

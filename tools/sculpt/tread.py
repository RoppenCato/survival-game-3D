"""How a four-legged figure treads, straight from its .glb:   python tread.py wolf.glb [more.glb]                says it
                                                           python tread.py wolf.glb out.glb mend [only=walk]   and mends it
For walk, trot and run: the pace the movement is made for (how fast a standing paw goes back; the game has to play it at its own speed / this), how long a paw stands, how deep one sinks, and in which order they
land, in parts of a round after the left hind. A walk is hL 0, fL .25, hR .5, fR .75 for every beast; a trot has the paws crosswise together (hL with fR); a gallop lands the hind pair, then the fore pair.
mend: a walk whose fore half goes with the wrong hind foot gets it later by what is missing (chest, neck, head and forelegs together); then every leg is bent anew so that its foot is where the movement had it, and no sole goes
under the ground. Meshes, bones and the other movements stay as they are. Why: the crosswise walk (hL fR hR fL) is a monkey's; on a cat, a dog or a cow it looks odd before one can say what is wrong."""
import os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from moves import Figure, mat, quat
LEGS = ('hL', 'fL', 'hR', 'fR'); GAITS = ('walk', 'trot', 'run'); WALK = .25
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
def say(f, name, t): L = sorted(t['lands'], key=lambda l: t['lands'][l]); print('  %-5s made for %5.2f m/s, a round %.2f s, a paw stands %2.0f%%, sinks %4.1f mm, lands %s' % (name, t['pace'], t['secs'], 100 * t['stands'], 1000 * t['sinks'], ' '.join('%s %.2f' % (l, t['lands'][l]) for l in L)))
def limb(G, f, l, k, to, turn):
    """the two upper bones of a leg bent so that its foot comes to a place, the foot turned as told; what is missing (m)"""
    i, j, e = (f.ix[l + q] for q in ('_up', '_lo', '_ft')); a = G[k, i, :3, 3]; u = G[k, j, :3, 3] - a; w = G[k, e, :3, 3] - G[k, j, :3, 3]; c = u + w; l1, l2 = np.linalg.norm(u), np.linalg.norm(w); n = to - a; far = np.linalg.norm(n); d = np.clip(far, abs(l1 - l2) + .003, l1 + l2 - .001); n = n / far
    def about(ax, an): x, y, z = ax; K = np.array([[0, -z, y], [z, 0, -x], [-y, x, 0]]); return np.eye(3) + np.sin(an) * K + (1 - np.cos(an)) * K @ K
    def between(p, q): ax = np.cross(p, q); s = np.linalg.norm(ax); return about(ax / s, np.arctan2(s, p @ q)) if s > 1e-9 else np.eye(3)
    ang = lambda p, q: np.arctan2(np.linalg.norm(np.cross(p, q)), p @ q); ax = unit(np.cross(c, u)); A = about(ax, np.arccos(np.clip((l1 * l1 + d * d - l2 * l2) / (2 * l1 * d), -1, 1)) - ang(c, u)); B = about(ax, np.arccos(np.clip((l1 * l1 + l2 * l2 - d * d) / (2 * l1 * l2), -1, 1)) - ang(-u, w)) @ A
    u, w = A @ u, B @ w; r = between(unit(u + w), n); G[k, i, :3, :3] = r @ A @ G[k, i, :3, :3]; G[k, j, :3, :3] = r @ B @ G[k, j, :3, :3]; G[k, j, :3, 3] = a + r @ u; G[k, e, :3, 3] = a + r @ (u + w); G[k, e, :3, :3] = turn; return abs(far - d)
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
    return was, tread(f, name, so=so), short
if __name__ == '__main__':
    A = [a for a in sys.argv[1:] if '=' not in a and a != 'mend']; only = next((a[5:].split(',') for a in sys.argv if a.startswith('only=')), GAITS)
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
        f.save(A[1])

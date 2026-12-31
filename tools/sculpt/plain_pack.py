"""Lays the pictures of the plain far shapes (tools/sculpt/plain.py) on one sheet and writes the shapes for tools/art/plain_res.gd: python tools/sculpt/plain_pack.py <folder of .npz> <folder for .bin and sheet.png>      python tools/sculpt/plain_pack.py names <folder of bot=flat_dump> (which kinds are worth it: what stands often enough, over all waters)
python tools/sculpt/plain_pack.py old : which shapes have been made anew since (tools/shapes.py asks too)"""
import sys, os, json, gzip, glob, hashlib
WIDE, PAD = 4096, 4
def mark(n): f = next(f for f in ('game/shapes/%s.%d.res' % (n, i) for i in (1, 0)) if os.path.exists(f)); return hashlib.md5(open(f, 'rb').read()).hexdigest()[:10]
def old():
    f = 'game/shapes/plain.json'; return [n for n, m in json.load(open(f)).items() if mark(n) != m] if os.path.exists(f) else []

def names(src, least=9000):
    K = json.load(open(src + '/kinds.json')); n = {}
    for w in ('home', 'south', 'north'):
        for k, (_, c) in json.loads(gzip.open('game/data/%s/home.json.gz' % w).read())['things'].items(): n[k] = n.get(k, 0) + c
    out = []
    for k, c in n.items():
        q = K.get(k)
        if not q or q['tree'] or q['mat'] != 'thing' or q['end'] < 200 or k.startswith(('city_crag', 'haystack', 'hHerb', 'city_church')): continue          # (one church in all, and a dark line came over its roof)
        t = os.path.getsize('%s/%s.%d.bin' % (src, k, 1 if 1 in q['levels'] else 0)) / 80          # (near enough its triangles)
        if c * t >= least and t > 220: out.append((c * t, k))
    return [k for _, k in sorted(out, reverse=True)]

def spread(c, ok):
    """the colours beside a hole carried on into it, point by point, and the mean of all where nothing is near"""
    import numpy as np
    c = np.where(ok[..., None], c, c[ok].mean(0)); ok = ok.copy()
    for _ in range(10):
        s, n = np.zeros_like(c), np.zeros(ok.shape); p = np.pad(ok, 1); q = np.pad(c * ok[..., None], ((1, 1), (1, 1), (0, 0)))
        for a, b in ((0, 1), (2, 1), (1, 0), (1, 2)): s += q[a:a + ok.shape[0], b:b + ok.shape[1]]; n += p[a:a + ok.shape[0], b:b + ok.shape[1]]
        g = ~ok & (n > 0); c[g] = s[g] / n[g][:, None]; ok |= g
    return c

def pack(src, dst):
    import numpy as np
    from PIL import Image
    os.makedirs(dst, exist_ok=True); [os.remove(f) for f in glob.glob(dst + '/*.bin')]; D = {}; S = []
    for f in sorted(glob.glob(src + '/*.npz')):
        d = np.load(f); n = os.path.basename(f)[:-4]; D[n] = {k: d[k] for k in ('P', 'N', 'C', 'T', 'uv', 'sh')}; S += [(n, i, d['im%d' % i]) for i in range(int(d['n']))]
    S.sort(key=lambda q: (-q[2].shape[0], -q[2].shape[1])); at, x, y, row = {}, 0, 0, 0
    for n, i, im in S:          # on shelves, the highest first
        h, w = im.shape[0] + 2 * PAD, im.shape[1] + 2 * PAD
        if x + w > WIDE: x, y, row = 0, y + row, 0
        at[n, i] = (x, y); x += w; row = max(row, h)
    H = -(-(y + row) // 256) * 256; A = np.zeros((H, WIDE, 4), 'u1')
    for n, i, im in S:
        im = np.pad(im, ((PAD, PAD), (PAD, PAD), (0, 0)), mode='edge')
        if (im[..., 3] < 128).any() and (im[..., 3] >= 128).any(): im[..., :3] = spread(im[..., :3].astype(float), im[..., 3] >= 128)          # no dark rim about a hole
        x, y = at[n, i]; A[y:y + im.shape[0], x:x + im.shape[1]] = im
    Image.fromarray(A).save(dst + '/sheet.png'); tr = 0
    for n, d in D.items():
        uv = np.full((len(d['P']), 2), -1.); s = d['sh']
        for i in set(s[s >= 0]): k = s == i; uv[k] = (d['uv'][k] + PAD + at[n, i]) / (WIDE, H)
        C = np.clip(np.round(d['C'] * 255), 0, 255).astype('u1'); C[s >= 0, 3] = 0; tr += len(d['T'])
        with open('%s/%s.bin' % (dst, n), 'wb') as o: o.write(np.array([len(uv), len(d['T']) * 3], '<u4').tobytes()); [o.write(np.ascontiguousarray(q).tobytes()) for q in (d['P'].astype('<f4'), d['N'].astype('<f4'), uv.astype('<f4'), C, d['T'].astype('<i4'))]
    json.dump({n: mark(n) for n in sorted(D)}, open(dst + '/plain.json', 'w', newline='\n'), indent=0); print('PLAIN %d shapes, %d faces in all, %d pictures on a sheet of %d by %d (%.0f%% full)' % (len(D), tr, len(S), WIDE, H, 100 * sum(q[2].shape[0] * q[2].shape[1] for q in S) / (WIDE * H)))

if __name__ == '__main__':
    if sys.argv[1] == 'names': print('\n'.join(names(sys.argv[2])))
    elif sys.argv[1] == 'old': print(' '.join(old()))
    else: pack(*sys.argv[1:3])

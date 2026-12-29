"""The cave seen from above, to find a place for something by eye:   python tools/world/cave_map.py out.png [x0,z0,x1,z1 [pixels a metre]]     (after tools/world/cave.sh)
Grey: floor, lighter the higher the roof over it; red: the way through; what is laid is written with its first letters."""
import json, os, sys
import numpy as np
from PIL import Image, ImageDraw
R = __file__.replace('\\', '/').rsplit('/tools/', 1)[0]
C = os.environ.get('CAVE', 'cave'); J = json.load(open(R + f'/build/raw/{C}/cave.json')); B = open(R + f'/build/raw/{C}/cave.bin', 'rb').read(); W = json.load(open(R + f'/assets/world/{C}.json', encoding='utf8'))
F = J['floor']; w, h, s = F['w'], F['h'], F['s']
rd = lambda k, t: np.frombuffer(B, t, J[k][1] // np.dtype(t).itemsize, J[k][0]).reshape(h, w)
way, hi, cl = rd('way', '<f4'), rd('height', '<f4'), rd('clear', 'u1')
box = [float(v) for v in sys.argv[2].split(',')] if len(sys.argv) > 2 else [F['x'], F['z'], F['x'] + w * s, F['z'] + h * s]; k = float(sys.argv[3]) if len(sys.argv) > 3 else 8
nx, nz = int((box[2] - box[0]) * k), int((box[3] - box[1]) * k); ix = np.clip(((box[0] + (np.arange(nx) + .5) / k - F['x']) / s).astype(int), 0, w - 1); iz = np.clip(((box[1] + (np.arange(nz) + .5) / k - F['z']) / s).astype(int), 0, h - 1)
a = way[np.ix_(iz, ix)]; c = cl[np.ix_(iz, ix)] / 255.; y = hi[np.ix_(iz, ix)]; g = np.where(a > 0, 70 + 110 * c, 22)[..., None] * np.where((y < W['water'] + 22)[..., None], [.5, .6, 1.], [1, 1, 1])
im = Image.fromarray(g.clip(0, 255).astype('u1')); d = ImageDraw.Draw(im); P = lambda x, z: ((x - box[0]) * k, (z - box[1]) * k)
for L in [W['path']] + W['off']: d.line([P(*q) for q in L], fill=(220, 60, 50), width=2)
for x in range(int(box[0] // 10) * 10, int(box[2]), 10): d.line([P(x, box[1]), P(x, box[3])], fill=(60, 90, 60)); d.text(P(x, box[1]), str(x), fill=(140, 220, 140))
for z in range(int(box[1] // 10) * 10, int(box[3]), 10): d.line([P(box[0], z), P(box[2], z)], fill=(60, 90, 60)); d.text(P(box[0], z), str(z), fill=(140, 220, 140))
for q in J['holes']: x, z = P(q['x'], q['z']); r = min(9., q['r']) * k; d.ellipse([x - r, z - r, x + r, z + r], outline=(255, 240, 150))
for q in W['pillars']: x, z = P(q[0], q[1]); r = q[2] * k; d.ellipse([x - r, z - r, x + r, z + r], fill=(150, 120, 80))
for q in J['mushroom']: x, z = P(q[0], q[2]); d.ellipse([x - 2, z - 2, x + 2, z + 2], fill=(255, 200, 220))
for n in ('hogni', 'oak', 'bed'): d.text(P(J[n]['x'], J[n]['z']), n, fill=(255, 255, 0))
if 'lay' in J:
    for n, v in J['lay'].items():
        A = np.frombuffer(B, '<f4', v[1] // 4, v[0]).reshape(-1, 16); t = n.replace('cave_', '')[:5 if len(A) < 12 else 1]
        for q in A: d.text(P(q[3], q[11]), t, fill=(120, 230, 255) if len(A) < 12 else (90, 150, 190))
im.save(sys.argv[1]); print(im.size)

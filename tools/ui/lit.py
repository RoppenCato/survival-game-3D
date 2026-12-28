"""The item pictures as they lie on dark oak: python tools/ui/lit.py  (game/ui/icon -> game/ui/icon_lit)
Things of dark wood and hide are lifted in tone, thin ones (bow, rod, arrows) drawn a little stouter, and all get a fine pale edge. On vellum the pictures stay as they are."""
import glob, os
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
FROM, TO = os.path.join(HERE, '../../game/ui/icon'), os.path.join(HERE, '../../game/ui/icon_lit')
os.makedirs(TO, exist_ok=True)

def moved(a, dx, dy):
    o = np.zeros_like(a); h, w = a.shape[:2]
    o[max(0, dy):h + min(0, dy), max(0, dx):w + min(0, dx)] = a[max(0, -dy):h + min(0, -dy), max(0, -dx):w + min(0, -dx)]
    return o

def spread(p, r):
    """premultiplied: the picture laid under itself in a ring about it"""
    o = p.copy()
    for i in range(16):
        q = moved(p, round(r * np.cos(i * np.pi / 8)), round(r * np.sin(i * np.pi / 8)))
        o = o + q * (1 - o[..., 3:4])
    return o

for f in sorted(glob.glob(os.path.join(FROM, '*.png'))):
    a = np.asarray(Image.open(f).convert('RGBA')).astype(float) / 255
    m = a[..., 3:4]; c = a[..., :3]
    thin = m.mean()
    lum = float(((c @ np.array([.3, .59, .11])) * m[..., 0]).sum() / max(1, m.sum()))
    g = np.clip(np.log(.35) / np.log(max(.05, lum)), .70, 1.0)      # what power brings its middle tone to 0.35, never darker
    c = c ** g
    grey = (c @ np.array([.3, .59, .11]))[..., None]
    c = np.clip(grey + (c - grey) * (1 + (1 - g) * .55), 0, 1)       # lifting pales it: some of its colour back
    p = np.concatenate([c * m, m], -1)
    if thin < .13:      # its lit side carried outward, over the dark of its edge
        core = p * ((m > .5) & ((c @ np.array([.3, .59, .11]))[..., None] > .30))
        core = spread(core, 1)
        if thin < .07: core = spread(core, 1.5)
        p = core + p * (1 - core[..., 3:4])
    edge = spread(p, 2)[..., 3:4]
    pale = np.array([.95, .88, .74])
    e = edge * .46
    out = p + np.concatenate([pale * e, e], -1) * (1 - p[..., 3:4])
    al = out[..., 3:4]
    rgb = np.where(al > .004, out[..., :3] / np.maximum(al, .004), pale)
    Image.fromarray((np.clip(np.concatenate([rgb, al], -1), 0, 1) * 255 + .5).astype('uint8')).save(os.path.join(TO, os.path.basename(f)))
print(len(glob.glob(os.path.join(TO, '*.png'))), 'pictures')

"""The bag's pictures of what is worn, out of the game's own pictures of them (sh tools/figs.sh icons=1 out=C:/folder): cut to what is there, lit up a little, with the dark soft edge the others have.
  python tools/art/worn.py C:/folder [these,only]      then python tools/ui/lit.py
and `made`: cloth and hides out of pictures that are there already, in other colours."""
import glob, os, sys
import numpy as np
from PIL import Image, ImageFilter
HERE = os.path.dirname(os.path.abspath(__file__)); TO = os.path.join(HERE, '../../game/ui/icon')

def one(a):
    """the largest piece of it alone (one of two arm guards)"""
    m = Image.fromarray(((a[..., 3] > .3) * 255).astype('uint8')); s = m.resize((128, 128), Image.BOX); g = np.asarray(s) > 40; best = None; seen = np.zeros(g.shape, bool)
    for y, x in zip(*np.nonzero(g)):
        if seen[y, x]: continue
        q = [(y, x)]; seen[y, x] = True; part = []
        while q:
            i, j = q.pop(); part.append((i, j))
            for k, l in ((i + 1, j), (i - 1, j), (i, j + 1), (i, j - 1)):
                if 0 <= k < 128 and 0 <= l < 128 and g[k, l] and not seen[k, l]: seen[k, l] = True; q.append((k, l))
        if best is None or len(part) > len(best): best = part
    k = np.zeros((128, 128), 'uint8')
    for i, j in best: k[i, j] = 255
    k = np.asarray(Image.fromarray(k).filter(ImageFilter.MaxFilter(3)).resize((a.shape[1], a.shape[0]), Image.BILINEAR), float) / 255; a = a.copy(); a[..., 3] *= k > .3; return a

def picture(f, to, size=160, fill=.88, alone=False, roll=0):
    im = Image.open(f).convert('RGBA'); im = im.rotate(roll, Image.BICUBIC, expand=True) if roll else im; a = np.asarray(im, float) / 255
    if alone: a = one(a)
    y, x = np.nonzero(a[..., 3] > .4); y0, y1, x0, x1 = y.min(), y.max(), x.min(), x.max(); n = int(max(y1 - y0, x1 - x0) / fill); cy, cx = (y0 + y1) // 2, (x0 + x1) // 2
    b = np.zeros((n, n, 4)); oy, ox = cy - n // 2, cx - n // 2; sy, sx = max(0, oy), max(0, ox); ey, ex = min(a.shape[0], oy + n), min(a.shape[1], ox + n); b[sy - oy:ey - oy, sx - ox:ex - ox] = a[sy:ey, sx:ex]
    al = b[..., 3:]; c = np.clip(b[..., :3] / np.maximum(al, .02), 0, 1); c = np.clip((c - .04) * 1.16, 0, 1)
    p = Image.fromarray((np.dstack([c * al, al]) * 255 + .5).astype('uint8')).resize((size, size), Image.LANCZOS); p = np.asarray(p, float) / 255; al = p[..., 3:]
    e = Image.fromarray((b[..., 3] * 255).astype('uint8')).resize((size * 4, size * 4), Image.BILINEAR).filter(ImageFilter.MaxFilter(19)).filter(ImageFilter.GaussianBlur(3.2)).resize((size, size), Image.LANCZOS); e = np.asarray(e, float)[..., None] / 255 * .92; ink = np.array([.135, .090, .062])
    o = p[..., :3] + ink * e * (1 - al); oa = al + e * (1 - al); Image.fromarray((np.clip(np.dstack([np.where(oa > .004, o / np.maximum(oa, .004), ink), oa]), 0, 1) * 255 + .5).astype('uint8')).save(to)

def made():
    for new, old, dark, light in (('cloth', 'sailcloth', (.10, .16, .22), (.42, .58, .70)), ('reindeerHide', 'wolfPelt', (.20, .15, .10), (.86, .78, .64)), ('trollHide', 'bearPelt', (.10, .11, .08), (.62, .62, .48))):
        a = np.asarray(Image.open(f'{TO}/{old}.png').convert('RGBA'), float) / 255; l = (a[..., :3] @ [.3, .59, .11]); m = a[..., 3] > .5; lo, hi = np.percentile(l[m], [2, 99]); t = np.clip((l - lo) / (hi - lo), 0, 1)[..., None]
        c = np.array(dark) * (1 - t) + np.array(light) * t; edge = np.clip(l / .16, 0, 1)[..., None]; c = c * edge + a[..., :3] * (1 - edge); Image.fromarray((np.dstack([np.clip(c, 0, 1), a[..., 3]]) * 255 + .5).astype('uint8')).save(f'{TO}/{new}.png')

if __name__ == '__main__':
    if sys.argv[1] == 'made': made(); sys.exit()
    for f in sorted(glob.glob(sys.argv[1] + '/*.png')):
        n = os.path.basename(f)[:-4]
        if len(sys.argv) > 2 and n not in sys.argv[2].split(','): continue
        picture(f, f'{TO}/{n}.png', alone=n in ('bracers', 'furGloves')); print('ICON', n)

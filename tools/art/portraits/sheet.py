"""Portraits on a sheet, to be judged.  python tools/art/portraits/sheet.py <out.png> <folder> [name ..] [scale=1] [per=6] [cut=talk|book (as the talk board or the book shows them)] [before=<folder> (the old one to the left of each)]"""
import os, sys
from PIL import Image, ImageDraw, ImageFont
P = [a for a in sys.argv[1:] if '=' not in a]; kv = dict(a.split('=', 1) for a in sys.argv[1:] if '=' in a); names = P[2:] or sorted(f[:-4] for f in os.listdir(P[1]) if f.endswith('.png')); k = float(kv.get('scale', 1)); per = int(kv.get('per', 6))
def one(folder, n):
    im = Image.open('%s/%s.png' % (folder, n)).convert('RGBA'); w, h = im.size; cut = kv.get('cut')
    if cut == 'talk': im = im.crop((int(w * .08), 0, int(w * .08 + h * 142 / 236), h))
    if cut == 'book': im = im.crop((int(w * .16), int(h * .06), int(w * .84), int(h * .06 + w * .68 * 194 / 170)))
    im = im.resize((round(im.width * 480 / w * k), round(im.height * 480 / w * k)), Image.LANCZOS); b = Image.new('RGB', im.size, (222, 214, 190)); b.paste(im, (0, 0), im); return b
S = []
for n in names: L = ([one(kv['before'], n)] if 'before' in kv else []) + [one(P[1], n)]; b = Image.new('RGB', (sum(q.width for q in L) + 4 * (len(L) - 1), L[0].height + 24), (246, 242, 230)); x = 0; [(b.paste(q, (sum(r.width + 4 for r in L[:i]), 24))) for i, q in enumerate(L)]; ImageDraw.Draw(b).text((6, 3), n.capitalize(), (40, 30, 24), font=ImageFont.truetype('arialbd.ttf', 16)); S.append(b)
W, H = S[0].size; per = min(per, len(S)); O = Image.new('RGB', ((W + 10) * per, (H + 10) * -(-len(S) // per)), (246, 242, 230)); [O.paste(b, (5 + i % per * (W + 10), 5 + i // per * (H + 10))) for i, b in enumerate(S)]; O.save(P[0], quality=92); print('SHEET', P[0], O.size)

"""The villagers' heads beside their portraits, on one sheet, in the game's light (tools/art/sheet.py does the drawing).
  python tools/art/faces.py <file.glb> <out.png> gorm,eyvind,..  [views=three,front,side] [high=.44]
Each row: the portrait (game/ui/portrait), then the head from each side."""
import json, os, sys, tempfile
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from sheet import run, ROOT
from PIL import Image, ImageDraw
P = [a for a in sys.argv[1:] if '=' not in a]; kv = dict(a.split('=', 1) for a in sys.argv[1:] if '=' in a)
glb, out, names = os.path.abspath(P[0]).replace('\\', '/'), P[1], P[2].split(','); views = kv.get('views', 'three,front,side').split(','); C = int(kv.get('cell', 420)); per = int(kv.get('per', 1)); d = tempfile.mkdtemp()
J = [{'glb': glb, 'out': '%s/%s.png' % (d.replace('\\', '/'), n), 'wear': ['head_' + n, 'head_' + n + '_hair'], 'views': views, 'cell': [C, int(C * 1.2)], 'high': float(kv.get('high', .46)), 'mid': float(kv.get('mid', 1.655)), 'label': n, 'rest': 1} for n in names]
run(J, 110); w = C + C * len(views); H = int(C * 1.2); S = Image.new('RGB', (w * per, H * -(-len(names) // per)), (150, 160, 150))
for i, n in enumerate(names):
    x, y = i % per * w, i // per * H; p = Image.open('%s/game/ui/portrait/%s.png' % (ROOT, n)).convert('RGBA').resize((C, H), Image.LANCZOS); S.paste(p, (x, y), p)
    if os.path.exists('%s/%s.png' % (d, n)): S.paste(Image.open('%s/%s.png' % (d, n)).convert('RGB'), (x + C, y))
S.save(out); print('FACES', out, S.size)

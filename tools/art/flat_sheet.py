"""Lays the cut-out pictures of tests/flat_look.gd beside one another at their own size, with their names:   python tools/art/flat_sheet.py <folder> <out-> <kind,kind> [width=1900] [height=1500] [names from a file or a,b,c]"""
import glob, os, sys
from PIL import Image, ImageDraw, ImageFont
d, out, see = sys.argv[1], sys.argv[2], sys.argv[3].split(",")
W, H = int(sys.argv[4]) if len(sys.argv) > 4 else 1900, int(sys.argv[5]) if len(sys.argv) > 5 else 1500
MOST = int(os.environ.get("MOST", "9999"))      # no picture higher than this
names = None
if len(sys.argv) > 6: names = open(sys.argv[6]).read().split() if os.path.exists(sys.argv[6]) else sys.argv[6].split(",")
if names is None: names = sorted({os.path.basename(p).split(".")[0] for s in see for p in glob.glob(f"{d}/*.{s}.jpg")})
font = ImageFont.truetype("arial.ttf", 13)
cells = []
for n in names:
    L = [Image.open(f"{d}/{n}.{s}.jpg") for s in see if os.path.exists(f"{d}/{n}.{s}.jpg")]
    if not L: continue
    w = sum(i.width for i in L) + 3 * (len(L) - 1); h = max(i.height for i in L)
    k = min(1, (W - 4) / w, (H - 20) / h, MOST / h)
    c = Image.new("RGB", (max(int(w * k), 7 * len(n)), int(h * k) + 16), (24, 24, 24)); x = 0
    for i in L:
        c.paste(i.resize((max(1, int(i.width * k)), max(1, int(i.height * k)))), (int(x), 16)); x += i.width * k + 3
    ImageDraw.Draw(c).text((1, 0), n + ("" if k == 1 else "  %.2f" % k), fill=(255, 230, 120), font=font)
    cells.append(c)
cells.sort(key=lambda c: -c.height)
no = 0
while cells:
    S = Image.new("RGB", (W, H), (60, 60, 60)); y = 0
    while cells:
        row = next((c for c in cells if y + c.height <= H), None)
        if row is None: break
        x, h = 0, row.height
        for c in list(cells):
            if c.height <= h and x + c.width <= W:
                S.paste(c, (x, y)); x += c.width + 4; cells.remove(c)
        y += h + 4
    S.crop((0, 0, W, max(20, y))).save(f"{out}{no:02d}.jpg", quality=90); no += 1
print(no, "sheets")

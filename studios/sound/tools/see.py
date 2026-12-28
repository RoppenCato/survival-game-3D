"""Sounds as pictures: a spectrogram each (time across, pitch up from 60 Hz to 16 kHz, 80 dB deep), on one sheet.   python see.py OUT.png FILE ...   [cols=4]"""
import sys
from PIL import Image, ImageDraw
from lab import *
def spec(x, W=420, H=230):
    n = 2048
    x = np.concatenate([np.zeros(n // 2), x, np.zeros(n)])
    at = np.linspace(0, len(x) - n - 1, W).astype(int)
    w = np.hanning(n)
    F = np.abs(np.fft.rfft(np.stack([x[i:i + n] * w for i in at]), axis=1))
    f = np.fft.rfftfreq(n, 1 / SR)
    rows = np.geomspace(60, 16000, H)
    P = np.stack([np.interp(rows, f, r) for r in F])
    P = db(P); P -= P.max()
    v = np.clip(1 + P / 80, 0, 1).T[::-1]
    c = np.stack([v ** 0.8 * 255, v ** 1.6 * 230, (0.25 + 0.75 * v) * 120 * (v > 0)], -1).astype(np.uint8)
    im = Image.fromarray(c); d = ImageDraw.Draw(im)
    for q in (125, 250, 500, 1000, 2000, 4000, 8000):
        y = H - 1 - int(np.log(q / 60) / np.log(16000 / 60) * (H - 1)); d.line([(0, y), (4, y)], fill=(255, 255, 255)); d.text((7, y - 6), str(q), fill=(170, 200, 255))
    return im
if __name__ == "__main__":
    a = [q for q in sys.argv[2:] if not q.startswith("cols=")]; cols = int(([q[5:] for q in sys.argv if q.startswith("cols=")] or [4])[0])
    L = [(q, read(q)) for q in a]
    S = Image.new("RGB", (cols * 430, -(-len(L) // cols) * 252), (20, 20, 24)); d = ImageDraw.Draw(S)
    for i, (q, x) in enumerate(L):
        X, Y = i % cols * 430, i // cols * 252
        S.paste(spec(trim(x, -50) if len(x) > 2000 else x), (X, Y + 16)); d.text((X + 4, Y + 2), "%s  %.2fs" % (os.path.basename(q), len(x) / SR), fill=(255, 255, 255))
    S.save(sys.argv[1])

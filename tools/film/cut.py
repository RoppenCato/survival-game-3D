#!/usr/bin/env python3
"""Lays the pieces of film together into the trailer (Robin, 2026-12-30: "a 1 min video trailer of the game so far").
   python tools/film/cut.py <folder with the shots> <plan.json> <out.mp4> [--small] [size=960x540]
The plan: {"bars": seconds in a bar, "shots": [{"s": shot, "at": seconds after its FILM: from, "bars": how many, "speed": 1.0, "game": how loud the game's own sound}],
 "music": {"layer": [[bar, how loud], ...]}, "won": the bar the ending begins at, "words": [[bar, bars, "text", size, height 0 to 1]]}
Every cut falls on a bar of the raid's music (132 beats a minute, one key, ten layers that always run together): what changes is how loud each layer is."""
import json, os, re, shutil, subprocess, sys, tempfile
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
SND = os.path.join(HERE, '..', '..', 'game', 'sounds', 'new')
RATE, FPS = 48000, 60

def ff(*a, data=None):
    r = subprocess.run(['ffmpeg', '-hide_banner', '-loglevel', 'error', '-y', *map(str, a)], input=data, capture_output=True)
    if r.returncode: sys.exit(r.stderr.decode(errors='replace')[-1500:])
    return r.stdout

def sound(path, start=0.0, long=None):
    a = ['-ss', start] + (['-t', long] if long else []) + ['-i', path, '-vn', '-f', 'f32le', '-ac', 2, '-ar', RATE, '-']
    return np.frombuffer(ff(*a), np.float32).reshape(-1, 2).copy()

def began(folder, s):
    t = open(os.path.join(folder, s + '.txt'), encoding='utf8', errors='replace').read()
    return tuple(float(re.search(r'FILM: %s ([\d.]+)' % w, t).group(1)) for w in ('from', 'to'))

def words(folder, W, H, L, font):
    """Each line of lettering is a picture of its own with a soft dark edge, faded in and out."""
    out = []
    for i, (at, bars, text, size, y) in enumerate(L):
        im = Image.new('RGBA', (W, H), (0, 0, 0, 0))
        f = ImageFont.truetype(font, int(size * H / 1080))
        d = ImageDraw.Draw(im)
        w = d.textbbox((0, 0), text, font=f, anchor='mm')
        p = (W // 2, int(H * y))
        sh = Image.new('RGBA', (W, H), (0, 0, 0, 0))
        ImageDraw.Draw(sh).text(p, text, font=f, anchor='mm', fill=(12, 9, 6, 235), stroke_width=max(2, int(size / 18)), stroke_fill=(12, 9, 6, 235))
        im = Image.alpha_composite(sh.filter(ImageFilter.GaussianBlur(size / 9)), im)
        ImageDraw.Draw(im).text(p, text, font=f, anchor='mm', fill=(244, 232, 205, 255))
        n = os.path.join(folder, 'word%d.png' % i)
        im.save(n)
        out.append((n, at, bars))
    return out

def main():
    folder, plan, out = sys.argv[1:4]
    P = json.load(open(plan, encoding='utf8'))
    bar = P.get('bar', 240.0 / 132.0)
    W, H = P.get('size', [1920, 1080])
    for a in sys.argv[4:]:
        if a.startswith('size='): W, H = map(int, a[5:].split('x'))      # a quick look with small shots
    tmp = tempfile.mkdtemp(prefix='cut', dir=os.path.dirname(os.path.abspath(out)))
    total = sum(s['bars'] for s in P['shots']) * bar
    game = np.zeros((int(total * RATE) + RATE, 2), np.float32)
    parts, at, f0 = [], 0.0, 0
    for i, s in enumerate(P['shots']):
        a, b = began(folder, s['s'])
        long, k = s['bars'] * bar, s.get('speed', 1.0)
        start = a + s.get('at', 0.0)
        if start + long * k > b + 0.02: sys.exit('%s: only %.2f s from there, %.2f asked for' % (s['s'], b - start, long * k))
        f1 = round((at + long) * FPS)                 # whole frames, and never drifting from the bars
        clip = os.path.join(tmp, '%02d.mkv' % i)
        vf = 'setpts=(PTS-STARTPTS)/%s,fps=%d,scale=%d:%d:flags=lanczos' % (k, FPS, W, H) + (',' + s['vf'] if 'vf' in s else '')
        ff('-ss', '%.4f' % start, '-i', os.path.join(folder, s['s'] + '.avi'), '-an', '-vf', vf, '-frames:v', f1 - f0, '-c:v', 'libx264', '-preset', 'veryfast', '-crf', 12, '-pix_fmt', 'yuv420p', clip)
        parts.append(clip)
        if k == 1.0 and s.get('game', 0.5) > 0:
            x = sound(os.path.join(folder, s['s'] + '.avi'), max(0.0, start - 0.03), long + 0.06) * s.get('game', 0.5)
            n = int(0.03 * RATE)
            x[:n] *= np.linspace(0, 1, n)[:, None]
            x[-n:] *= np.linspace(1, 0, n)[:, None]
            q = max(0, int((at - 0.03) * RATE))
            game[q:q + len(x)] += x[:max(0, len(game) - q)]
        at += long
        f0 = f1
    music = np.zeros_like(game)
    t = np.arange(len(game)) / RATE / bar
    won = P.get('won')
    for n, L in P['music'].items():
        x = sound(os.path.join(SND, 'raid_%s.ogg' % n), P.get('skip', 0) * bar)
        x = np.pad(x, ((0, max(0, len(game) - len(x))), (0, 0)))[:len(game)]
        v = np.interp(t, [q[0] for q in L], [q[1] for q in L])
        if won is not None: v *= np.clip((won + 1.0 - t) / (1.5 if n == 'drone' else 0.05) + (1.0 if n == 'drone' else 0.0), 0, 1)
        music += x * v[:, None]
    if won is not None:                               # the ending's first bar leads over, then it is alone (Ears._raid_ends)
        x = sound(os.path.join(SND, 'raid_won.ogg'))
        q = int(won * bar * RATE)
        music[q:q + len(x)] += x[:len(music) - q] * P.get('won_loud', 1.0)
    mix = (music * P.get('music_loud', 0.8) + game)[:int(total * RATE)]
    n = int(P.get('fade', 1.2) * RATE)
    mix[-n:] *= (np.linspace(1, 0, n) ** 1.5)[:, None]
    wav = os.path.join(tmp, 'mix.wav')
    ff('-f', 'f32le', '-ar', RATE, '-ac', 2, '-i', '-', '-c:a', 'pcm_f32le', wav, data=mix.astype(np.float32).tobytes())
    lst = os.path.join(tmp, 'list.txt')
    open(lst, 'w').write(''.join("file '%s'\n" % p.replace('\\', '/') for p in parts))
    font = P.get('font') or os.path.join(HERE, '..', '..', 'game', 'data', 'alegreya-latin.woff2')
    L = words(tmp, W, H, P.get('words', []), font)
    a, ins, last = [], [], '[0:v]'
    a.append('[0:v]fade=t=in:d=%.2f,fade=t=out:st=%.2f:d=%.2f[v0]' % (P.get('fade_in', 0.8), total - P.get('fade', 1.2), P.get('fade', 1.2)))
    last = '[v0]'
    for i, (n, w0, wb) in enumerate(L):
        ins += ['-loop', 1, '-t', '%.3f' % (wb * bar), '-framerate', FPS, '-i', n]
        a.append('[%d:v]format=rgba,fade=t=in:d=0.5:alpha=1,fade=t=out:st=%.2f:d=0.4:alpha=1,setpts=PTS+%.3f/TB[w%d]' % (i + 2, wb * bar - 0.4, w0 * bar, i))
        a.append('%s[w%d]overlay=eof_action=pass[v%d]' % (last, i, i + 1))
        last = '[v%d]' % (i + 1)
    # one gain for the whole of it, so that what begins softly stays soft, and only the very tops are held
    r = subprocess.run(['ffmpeg', '-hide_banner', '-i', wav, '-af', 'ebur128=framelog=quiet', '-f', 'null', '-'], capture_output=True).stderr.decode(errors='replace')
    loud = float(re.findall(r'I:\s+(-?[\d.]+) LUFS', r)[-1])
    print('the mix is %.1f LUFS, lifted by %.1f dB' % (loud, P.get('lufs', -14.0) - loud))
    a.append('[1:a]volume=%.2fdB,alimiter=limit=0.87:attack=4:release=80:level=false,aresample=%d[a]' % (P.get('lufs', -14.0) - loud, RATE))
    small = '--small' in sys.argv
    if small:
        a.append('%sscale=1280:-2,fps=30[vs]' % last)
        last = '[vs]'
    ff('-f', 'concat', '-safe', 0, '-i', lst, '-i', wav, *ins, '-filter_complex', ';'.join(a), '-map', last, '-map', '[a]', '-c:v', 'libx264', '-preset', 'slow', '-crf', 25 if small else 20,
       '-maxrate', '2700k' if small else '10M', '-bufsize', '5400k' if small else '20M', '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-b:a', '160k' if small else '256k', '-movflags', '+faststart', '-map_metadata', -1, '-t', '%.3f' % total, out)
    shutil.rmtree(tmp)
    print('%s: %.1f s, %.1f MB' % (out, total, os.path.getsize(out) / 1e6))

main()

"""The pictures of the book's beasts (game/ui/beast/<name>.png, 960 by 600), its fish (game/ui/fish/<kind>.png), and the faces of the trolls one can talk to (game/ui/portrait/<name>.png, 480 by 576 like everybody's).
The figure is the game's own, posed and lit in its own shaders (plates.gd, in the studio) and drawn over: colour in patches, a warm line heavier on the shadow side, a washed piece of country behind it.
The signs in the achievements' medals (game/ui/feat/<name>.png) are made here too: "sign:boar", or "signs" for all.
  python tools/art/plates.py <work folder> [name ..] [paint=1 (only the drawing, over what the studio gave)] [to=game]      (to=game puts them in; then import once)"""
import json, os, subprocess, sys
import numpy as np
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(HERE + '/../..').replace('\\', '/')
sys.path.insert(0, HERE + '/portraits')
from paint import box, soft, step, cloud, patches, shift
GODOT = next(p for p in (ROOT + '/engine/Godot_v4.8-stable_win64_console.exe', 'C:/dev/SG 3D/engine/Godot_v4.8-stable_win64_console.exe') if os.path.exists(p))
INK = np.array([.150, .098, .075])
W, H = 1920, 1200
def rgb(h): return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)]) / 255.0

def it(kind, clip, at, high, mid, where, yaw=.7, foot=.86, **k): return dict(kind=kind, clip=clip, at=at, high=high, mid=mid, where=where, yaw=yaw, foot=foot, **k)
# high: metres the picture is high; mid: [aside, height] of its middle; foot: where the ground under him lies, down the picture; where: the country behind him
BEASTS = {
    'boar': it('boar', 'idle', .3, 1.62, [.12, .53], 'wood'),
    'deer': it('deer', 'alert', .5, 3.05, [.05, 1.33], 'glade', yaw=.85),
    'wolf': it('wolf', 'walk', .2, 1.45, [.05, .50], 'dusk'),
    'old-man': it('bear', 'walk', .3, 1.75, [.05, .60], 'flax'),
    'reindeer': it('reindeer', 'alert', .5, 2.95, [.05, 1.28], 'fell', yaw=.8),
    'brute': it('troll_brute', 'idle_look', 1.0, 4.5, [-.2, 1.72], 'cave', yaw=.45, brush=1),
    'crawler': it('troll_crawler', 'idle_look', .8, 2.5, [0, .85], 'cave', yaw=.75),
    'jutul': it('troll_jutul', 'walk', .35, 4.9, [0, 2.05], 'cave', yaw=.75),
    'thurs': it('troll_thurs', 'walk', .5, 14.0, [0, 5.2], 'snow', yaw=.45, brush=1),
    'old': it('troll_old', 'look', 1.0, 18.5, [0, 12.0], 'deep', yaw=.0, brush=1),
}
FACES = {
    'mosa': it('troll_mosa', 'idle', .5, .98, [.02, 1.56], None, brush=1, yaw=.45, cell=[960, 1152]),
    'stokk': it('troll_stokk', 'idle', .5, .98, [0, 1.70], None, brush=1, yaw=.40, cell=[960, 1152]),
    'kvist': it('troll_kvist', 'idle', .5, .90, [.03, 1.34], None, brush=1, yaw=.35, cell=[960, 1152]),
    'grastein': it('troll_grastein', 'idle', .5, 1.08, [-.12, 1.29], None, brush=1, yaw=.30, cell=[960, 1152]),
}

def head(kind, clip, at, high, mid, yaw=.7): return dict(kind=kind, clip=clip, at=at, high=high, mid=mid, yaw=yaw, cell=[576, 576], where=None, brush=1, size=176, far=5., round=1)
def thing(*shapes, yaw=.6, pitch=.35, **k): return dict(shapes=[list(s) if isinstance(s, tuple) else [s] for s in shapes], yaw=yaw, pitch=pitch, cell=[576, 576], where=None, brush=1, size=176, fit=.90, **k)
# the signs of the achievements (game/ui/feat/<name>.png): what lies in the medal
SIGNS = {
    'boar': head('boar', 'idle', .3, .80, [-.46, .52]), 'deer': head('deer', 'alert', .5, 1.35, [-.30, 1.80], .85), 'wolf': head('wolf', 'walk', .2, .74, [-.40, .74]), 'reindeer': head('reindeer', 'alert', .5, 1.40, [-.30, 1.72], .8),
    'base': thing('bDoor_1', yaw=.5), 'cook': thing('cauldron'), 'fish': thing('bigFish'), 'high': thing('varde', pitch=.15), 'land': thing('rowboat', yaw=.75, pitch=.5), 'parry': thing(('roundShield_1', 0, 0, 0, 0, 90, 0), yaw=.35, pitch=.1),
    'year': thing('riteBowl'), 'stow': thing('chest'), 'dark': thing('hornLantern', pitch=.2), 'pier': thing('bPier_1'), 'help': thing('horn'),
    'unseen': thing('quiver', yaw=.5, pitch=.2), 'ice': thing('way_icehole', pitch=.75), 'decor': thing('decoWreath'), 'waters': thing('karve', 'karveMast', 'karveSail', yaw=.75, pitch=.10), 'ships': thing('toyShip', yaw=.6, pitch=.25),
    'above': thing(('raidAxe', 0, 0, 0, 0, 0, 40), yaw=0, pitch=.1), 'hands': thing(('ironSword', -.18, 0, 0, 0, 0, -38), ('raidAxe', .20, 0, .05, 0, 0, 38), yaw=0, pitch=.1), 'ways': thing('hookTwist'), 'runes': thing('runestone_1', yaw=.3, pitch=.1),
    'gift_bedC': thing('bedC', yaw=.7, pitch=.35), 'gift_prowP': thing('dragonPost', yaw=.6, pitch=.1), 'gift_highS': thing('highSeat', yaw=.5, pitch=.2), 'gift_lampP': thing('lampPost', yaw=.5, pitch=.1), 'gift_taflB': thing('life_tafl', yaw=.5, pitch=.7), 'gift_skullP': thing('cold_horn_post', yaw=.4, pitch=.05), 'gift_runeT': thing('runestone_2', yaw=.35, pitch=.1),      # the pieces some of them give
}
# those of the book nobody meets: her stone, his adze, the ships he comes in
FACES |= {n: dict(q, cell=[960, 1152], size=0) for n, q in {'thorgunna': thing('graveThorgunna', yaw=.35, pitch=.12), 'hogni': thing(('adze', 0, 0, 0, 0, 0, 40), yaw=.5, pitch=.25), 'ormr': thing('karve', 'karveMast', 'karveSail', yaw=.75, pitch=.10)}.items()}

# the fish of the book (game/ui/fish/<kind>.png): each in its own water, as it stands there
def fish(kind, where, yaw=1.25, pitch=.10, fill=.74, **k): fill *= 1.26; return dict(shapes=[['fish:' + kind, 0, 0, 0, 0, k.pop('nose', 0), 0]], yaw=yaw, pitch=pitch, fill=fill, where=where, foot=.80, shade=.0, water=1, **k)
FISH = {
    'perch': fish('perch', 'reeds', fill=.62), 'herring': fish('herring', 'sea', fill=.60, many=9), 'pike': fish('pike', 'reeds', yaw=1.1), 'flounder': fish('flounder', 'sand', yaw=1.0, pitch=.72, fill=.70), 'cod': fish('cod', 'weed', fill=.70), 'garfish': fish('garfish', 'sea', fill=.80),
    'trout': fish('trout', 'river', fill=.68), 'eel': fish('eel', 'mud', yaw=1.15, pitch=.22, fill=.78, wind=.045), 'whitefish': fish('whitefish', 'lake', fill=.64, many=4), 'turbot': fish('turbot', 'bank', yaw=.95, pitch=1.02, fill=.72), 'salmon': fish('salmon', 'river', fill=.80),
    'char': fish('char', 'cold', fill=.68), 'burbot': fish('burbot', 'ice', fill=.74), 'ling': fish('ling', 'deep', fill=.82),
}

def studio(jobs, folder, secs=170):
    f = folder + '/jobs.json'; json.dump(jobs, open(f, 'w'))
    r = subprocess.run([GODOT, '--path', ROOT + '/game', '--resolution', '64x64', '--position', '60000,60000', '--audio-driver', 'Dummy', '--script', HERE.replace('\\', '/') + '/plates.gd', '--', 'quiet=1', 'jobs=' + f], capture_output=True, text=True, timeout=secs)
    print('\n'.join(l[:200] for l in (r.stdout + r.stderr).splitlines() if 'PLATE' in l or ('SCRIPT ERROR' in l and 'PackedFloat32Array' not in l) or 'Parse' in l))      # (a troll's own tables, harmless)

def cut(p):
    b, w = (np.asarray(Image.open(p + e).convert('RGB'), np.float32) / 255 for e in ('_b.png', '_w.png'))
    a = np.clip(1 - (w - b).mean(2), 0, 1); veil, own = np.median(a[:6, :6]), np.median(b[:6, :6].reshape(-1, 3), 0)      # the air has a colour of its own, also where there is nothing
    b = np.clip(b - own * (1 - a)[..., None], 0, 1); a = np.clip((a - veil) / (1 - veil), 0, 1); a = np.where(a > .985, 1, a)
    return np.clip(b / np.maximum(a, 1e-3)[..., None], 0, 1), a

def shift_(v, y, x):
    """The picture v looked up at other places, nought outside."""
    h, w = v.shape; out = (y < 0) | (x < 0) | (y > h - 1) | (x > w - 1); y0, x0 = np.floor(y).astype(int), np.floor(x).astype(int); fy, fx = y - y0, x - x0; v = np.pad(v, 1); y0, x0 = np.clip(y0 + 1, 0, h), np.clip(x0 + 1, 0, w)
    return np.where(out, 0, (v[y0, x0] * (1 - fx) + v[y0, x0 + 1] * fx) * (1 - fy) + (v[y0 + 1, x0] * (1 - fx) + v[y0 + 1, x0 + 1] * fx) * fy)

def mix(a, b, t): return a + (b - a) * (t[..., None] if isinstance(t, np.ndarray) else t)

# ---- the country behind ----

class Land:
    def __init__(s, h, w, seed, sky, low):
        s.h, s.w, s.r = h, w, np.random.default_rng(seed); s.y, s.x = np.mgrid[0:h, 0:w].astype(np.float32); s.seed = seed
        s.c = mix(rgb(sky), rgb(low), step(0, h * .62, s.y))
        s.wash(.10, 300, 90)
    def wash(s, k, a, b):
        """Colour that has run: lighter and darker where the water stood."""
        t = cloud((s.h, s.w), a, s.seed + 5) * .7 + cloud((s.h, s.w), b, s.seed + 6) * .3; s.c = np.clip(s.c * (1 + k * t)[..., None], 0, 1)
    def line(s, at, tall, wide, seed):
        """A height for each step across."""
        o = np.zeros(s.w, np.float32); a = 1.
        for k in range(4): n = cloud((4, s.w), max(4, wide / 2 ** k), seed + k)[1]; o += n * a; a *= .5
        return at - tall * o
    def ridge(s, at, tall, wide, seed, col, inked=.25, soft_=2.):
        r = s.line(at, tall, wide, seed)[None, :]; d = s.y - r; m = step(-soft_, soft_, d)
        s.c = mix(s.c, rgb(col) * (.95 + .08 * cloud((s.h, s.w), 120, seed + 9))[..., None], m); s.c = mix(s.c, INK, np.exp(-((d - 1) / 1.8) ** 2) * inked); return r[0]
    def spruce(s, px, foot, tall, col, a=1., inked=.4):
        x0, x1 = int(max(0, px - tall * .28)), int(min(s.w, px + tall * .28)); y0, y1 = int(max(0, foot - tall)), int(min(s.h, foot + 6))
        if x1 <= x0 or y1 <= y0: return
        x, y = s.x[y0:y1, x0:x1], s.y[y0:y1, x0:x1]; t = (y - (foot - tall)) / tall; n = 11; k = np.clip(t, 0, 1) * n
        wide = tall * .19 * (np.clip(t, 0, 1) * .9 + .04) * (.60 + .50 * (k - np.floor(k)) + .10 * np.sin(px + np.floor(k) * 2.4 * np.sign(x - px)))
        d = np.abs(x - px + 1.6 * np.sin(y * .31 + px)) - wide; q = (t > 0) & (t < .95); m = np.where(q, 1 - step(-1.4, 1.4, d), 0)
        m = np.maximum(m, (np.abs(x - px) < tall * .014 + 1) & (t > .9) & (t < 1)); shade = 1.06 - .20 * step(-.4, .8, (x - px) / np.maximum(wide, 1)) - .10 * (k - np.floor(k) < .2)
        c = s.c[y0:y1, x0:x1]; c = mix(c, rgb(col) * shade[..., None], m * a); s.c[y0:y1, x0:x1] = mix(c, INK, np.where(q, np.exp(-((d + 1) / 1.5) ** 2), 0) * inked * a)
    def birch(s, px, foot, tall, w, a=1.):
        d = np.abs(s.x - px - 10 * np.sin(s.y / 260 + px)) - w * (.8 + .4 * s.y / s.h); q = (s.y < foot) & (s.y > foot - tall); m = np.where(q, 1 - step(-1.4, 1.4, d), 0) * a
        bark = step(.35, .6, cloud((s.h, s.w), 13, s.seed + int(px))) * step(.1, .4, cloud((s.h, s.w), 60, s.seed + 1 + int(px)))
        s.c = mix(s.c, mix(rgb('#e9e4d2'), rgb('#6b6258'), bark * .7) * (1.02 - .22 * step(-.4, 1., (s.x - px) / w))[..., None], m); s.c = mix(s.c, INK, np.where(q, np.exp(-((d + 1) / 1.7) ** 2), 0) * .5 * a)
    def ground(s, at, col, dark, blades='#5f7038', k=.5, flowers=None):
        r = s.line(at, 14, 700, s.seed + 50)[None, :]; d = s.y - r; m = step(-3, 3, d); t = np.clip(d / (s.h - at), 0, 1)
        s.c = mix(s.c, mix(rgb(col), rgb(dark), t ** 1.4) * (1 + .07 * cloud((s.h, s.w), 170, s.seed + 60) + .04 * cloud((s.h, s.w), 30, s.seed + 61))[..., None], m)
        if k:
            for i in range(900):      # blades of grass, a stroke each, larger the nearer
                u = s.r.random() ** .6; y = at + u * (s.h - at); x = s.r.random() * s.w; L = 14 + 46 * u; lean = s.r.normal(0, .28)
                n = max(3, int(L)); v = np.linspace(0, 1, n); px = (x + lean * L * v ** 1.6).astype(int); py = (y - L * v).astype(int); g = (px > 1) & (px < s.w - 2) & (py > 0) & (py < s.h)
                q = k * (1 - v[g] * .4); col_ = rgb(blades) * s.r.uniform(.85, 1.25)
                for o in range(1 + int(u * 2)): s.c[py[g], px[g] + o] = s.c[py[g], px[g] + o] * (1 - q[:, None]) + col_ * q[:, None]
        if flowers:
            for i in range(flowers[1]):
                u = s.r.random() ** .7; y = at + 14 + u * (s.h - at - 14); x = s.r.random() * s.w; R = 2.5 + 5.5 * u; x0, x1, y0, y1 = int(max(0, x - R * 2)), int(min(s.w, x + R * 2 + 1)), int(max(0, y - R * 2)), int(min(s.h, y + R * 2 + 1))
                if x1 <= x0 or y1 <= y0: continue
                D = np.hypot(s.x[y0:y1, x0:x1] - x, (s.y[y0:y1, x0:x1] - y) * 1.25) - R; s.c[y0:y1, x0:x1] = mix(mix(s.c[y0:y1, x0:x1], rgb(flowers[0]) * s.r.uniform(.88, 1.1), 1 - step(-1, 1, D)), INK, np.exp(-(D / .9) ** 2) * .30)

def country(where, h, w, foot, seed):
    F = foot * h
    if where in ('wood', 'glade'):
        s = Land(h, w, seed, '#c9dbd2', '#efe6c6'); s.ridge(F - 250, 90, 520, seed + 1, '#bccbb9', .12); s.ridge(F - 190, 60, 420, seed + 2, '#a5bb9f', .16)
        for i in range(26): s.spruce(s.r.random() * w, F - 120 + s.r.normal(0, 12), s.r.uniform(190, 330), '#93ac8c', .75, .15)
        s.ridge(F - 116, 20, 500, seed + 3, '#b3bd80', .15)
        n = 9 if where == 'wood' else 6
        for i in range(n):
            px = (i + s.r.uniform(.1, .9)) / n * w
            if where == 'glade' and abs(px - w * .5) < w * .24: continue
            s.spruce(px, F - 62 + s.r.normal(0, 14), s.r.uniform(520, 760), ['#6f8f68', '#7d9a70', '#64855f'][i % 3], .92, .30)
        for px in ((130, 330, 1700) if where == 'wood' else (210, 1580, 1790)): s.birch(px, F - 36, 1300, 15)
        s.ground(F - 80, '#aeb970', '#7f8f4c', flowers=('#e8dfae', 40) if where == 'glade' else None)
    elif where == 'dusk':
        s = Land(h, w, seed, '#8fa9bb', '#e3cfae'); s.ridge(F - 270, 110, 600, seed + 1, '#94a5ac', .14)
        D = np.hypot(s.x - w * .80, s.y - h * .20) - 58; s.c = mix(s.c, rgb('#f3ead2'), 1 - step(-2, 2, D)); s.c = mix(s.c, rgb('#f0e4c8'), .30 * np.exp(-np.clip(D, 0, 999) / 60))
        for i in range(30): s.spruce(s.r.random() * w, F - 120 + s.r.normal(0, 10), s.r.uniform(210, 380), '#71868c', .8, .15)
        s.ridge(F - 110, 20, 500, seed + 3, '#7f8f7c', .15)
        for i in range(8): s.spruce((i + s.r.uniform(.1, .9)) / 8 * w, F - 60 + s.r.normal(0, 12), s.r.uniform(560, 860), ['#4d6668', '#58706c', '#466062'][i % 3], .94, .35)
        s.ground(F - 80, '#83916f', '#56654c', '#40503a', .55)
    elif where == 'flax':
        s = Land(h, w, seed, '#bcd3da', '#f0e6c8'); s.ridge(F - 260, 80, 620, seed + 1, '#b6c7c0', .14); s.ridge(F - 200, 50, 420, seed + 2, '#a3b896', .16)
        for i in range(12): s.spruce(s.r.choice([s.r.uniform(0, w * .28), s.r.uniform(w * .74, w)]), F - 140 + s.r.normal(0, 10), s.r.uniform(260, 460), '#7f9b78', .9, .25)
        s.ground(F - 150, '#b7bf7c', '#7d8c4c', '#6d7d40', .5, ('#7f9fc4', 900))
    elif where in ('fell', 'snow'):
        s = Land(h, w, seed, *(('#a9bccb', '#ece4d2') if where == 'fell' else ('#6f86a0', '#c6cdd2'))); hill = '#e8ebe6' if where == 'fell' else '#c9d6de'
        s.ridge(F - 330, 170, 760, seed + 1, '#b9c8d2' if where == 'fell' else '#8fa3b8', .22); s.ridge(F - 230, 90, 520, seed + 2, '#d3dde0' if where == 'fell' else '#a7bac9', .22)
        T = (150, 280) if where == 'fell' else (46, 96)
        for i in range(24): s.spruce(s.r.random() * w, F - 116 + s.r.normal(0, 16), s.r.uniform(*T), '#8a9c97' if where == 'fell' else '#5d7282', .85, .2)
        s.ground(F - 110, hill, '#c3cfd3' if where == 'fell' else '#94a9bb', k=0)
        t = cloud((h, w), 260, seed + 70) * .5 + cloud((h, w), 70, seed + 71) * .5; s.c = np.where((s.y > F - 100)[..., None], np.clip(s.c * (1 + .05 * step(.0, .1, t) - .03)[..., None], 0, 1), s.c)
        for i in range(260):
            x, y, R = s.r.random() * w, s.r.random() * h, s.r.uniform(1.6, 4.4); x0, y0 = int(max(0, x - 6)), int(max(0, y - 6)); q = np.hypot(s.x[y0:y0 + 13, x0:x0 + 13] - x, s.y[y0:y0 + 13, x0:x0 + 13] - y); s.c[y0:y0 + 13, x0:x0 + 13] = mix(s.c[y0:y0 + 13, x0:x0 + 13], np.array([.98, .98, .96]), (1 - step(R - 1, R + 1, q)) * .8)
    else:
        deep = where == 'deep'; s = Land(h, w, seed, '#5d5a55' if not deep else '#46474a', '#a58d68' if not deep else '#77756c')
        D = np.hypot((s.x - w * .5) / (w * .46), (s.y - h * .50) / (h * .56)); s.c = mix(s.c, rgb('#c9ab78' if not deep else '#8c9296'), .75 * (1 - step(.25, 1.1, D)))      # the light he holds
        for i, (col, at, a) in enumerate((('#8a785c', .22, .55), ('#63584a', .12, .85), ('#423a33', .04, 1.)) if not deep else (('#6c7074', .20, .6), ('#4b4e52', .12, .85), ('#2f3033', .05, 1.))):
            r = s.line(h * at, 60 + 30 * i, 210 - 40 * i, seed + 11 * i)[None, :]; teeth = np.maximum(0, cloud((4, w), 46 + 14 * i, seed + 40 + i)[1]) ** 2 * (190 - 30 * i); d = r + teeth[None, :] - s.y; m = step(-2, 2, d) * a; s.c = mix(s.c, rgb(col) * (.95 + .09 * cloud((h, w), 90, seed + i))[..., None], m); s.c = mix(s.c, INK, np.exp(-((d - 1) / 2.) ** 2) * .45 * a)
            for side in (0, 1):
                e = (s.x if side == 0 else w - s.x) - (w * (.16 - .055 * i) + 50 * cloud((h, 4), 150 - 30 * i, seed + 60 + i + 9 * side)[:, 1:2] + 16 * cloud((h, 4), 34, seed + 80 + i + side)[:, 1:2]); m = (1 - step(-2, 2, e)) * a; s.c = mix(s.c, rgb(col) * (.95 + .09 * cloud((h, w), 90, seed + i + 3))[..., None], m); s.c = mix(s.c, INK, np.exp(-((e + 1) / 2.) ** 2) * .45 * a)
        s.ground(F - 70, '#8b7a5e' if not deep else '#5b5c5a', '#4d443a' if not deep else '#303133', k=0)
        for i in range(46):      # loose stones
            u = s.r.random(); x, y = s.r.random() * w, F - 50 + u * (h - F + 50); R = 7 + 20 * u * s.r.random(); D = np.hypot((s.x - x) / 1.5, s.y - y) - R; x0, x1, y0, y1 = int(max(0, x - 60)), int(min(w, x + 60)), int(max(0, y - 40)), int(min(h, y + 40)); q = np.s_[y0:y1, x0:x1]
            if y1 > y0: s.c[q] = mix(mix(s.c[q], rgb('#7c6d57' if not deep else '#55575a') * (1.1 - .25 * step(-10, 10, s.x[q] - x))[..., None], 1 - step(-1, 1, D[q])), INK, np.exp(-(D[q] / 1.5) ** 2) * .5)
    s.wash(.05, 160, 40); return s.c

# where the fish stand: [the light above, the water below, the ground, what grows, how far down the ground lies]
WET = {
    'reeds': ('#dfe6c4', '#9db58c', '#8f8a5c', 'reeds', .84), 'lake': ('#dce7d6', '#93b3a6', '#87907a', 'far', .95), 'river': ('#e4ead2', '#a3bfae', '#9b9478', 'stones', .80), 'mud': ('#cfd3b0', '#8b9a74', '#6d6444', 'reeds', .72),
    'sea': ('#d8e8e4', '#86b0b2', '#7d9a98', 'far', .98), 'weed': ('#cfe0d8', '#7fa8a4', '#8c8767', 'weed', .82), 'sand': ('#dcebe0', '#9cc2b8', '#d2c294', 'ripple', .40), 'bank': ('#dcebe0', '#9cc2b8', '#d8cba2', 'ripple', .17), 'cold': ('#dbe6e8', '#8dabb4', '#8b9092', 'stones', .84),
    'ice': ('#e9f1f2', '#8aa5b0', '#74807c', 'ice', .86), 'deep': ('#a9c4c4', '#4f7480', '#4f6064', 'stones', .86),
}

def water(where, h, w, seed):
    """Under the surface: light that falls through it, what grows there, the bottom."""
    top, low, floor, grows, at = WET[where]; s = Land(h, w, seed, top, low); s.c = mix(rgb(top), rgb(low), step(-h * .10, h * .80, s.y + 60 * cloud((h, w), 420, seed + 3)))
    t = s.x + s.y * .42      # the light, in slanting panes
    ray = step(.05, .55, cloud((4, w * 2), 150, seed + 4)[1][np.clip(t, 0, w * 2 - 1).astype(int)]) * (1 - step(h * .30, h * .92, s.y)); s.c = mix(s.c, rgb('#f7f4dd'), .26 * ray)
    r = s.line(h * .055, 20, 300, seed + 6)[None, :]; d = s.y - r; s.c = mix(s.c, rgb('#f6f7ea'), .75 * (1 - step(-1, 14, d))); s.c = mix(s.c, rgb(low), .45 * np.exp(-((d - 20) / 9.) ** 2)); s.c = mix(s.c, INK, .16 * np.exp(-((d - 12) / 2.) ** 2))      # the surface from below
    F = at * h
    def stem(x, foot, tall, wide, lean, col, a, bow=1.7, inked=.25):
        n = int(max(8, tall)); v = np.linspace(0, 1, n)
        for i in range(n):
            y = int(foot - tall * v[i]); px = x + lean * tall * v[i] ** bow + 5 * np.sin(v[i] * 7 + x); q = wide * (1 - v[i] ** 2.4 * .92); x0, x1 = int(max(0, px - q - 3)), int(min(w, px + q + 4))
            if not 0 <= y < h or x1 <= x0: continue
            e = np.abs(np.arange(x0, x1) - px) - q; m = (1 - step(-1, 1, e)) * a; c = mix(s.c[y, x0:x1], rgb(col) * (1.05 - .16 * step(-.5, .8, (np.arange(x0, x1) - px) / max(q, .5)))[..., None], m); s.c[y, x0:x1] = mix(c, INK, np.exp(-((e + .6) / 1.2) ** 2) * inked * a)
    def stone(x, y, R, col, a=1., inked=.5):
        q = np.s_[int(max(0, y - R * 1.3)):int(min(h, y + R * 1.3)), int(max(0, x - R * 1.9)):int(min(w, x + R * 1.9))]; X, Y = s.x[q] - x, s.y[q] - y
        if X.size == 0: return
        D = np.hypot(X / 1.5, Y) * (1 + .10 * np.sin(np.arctan2(Y, X) * 3 + x)) - R; m = (1 - step(-1.5, 1.5, D)) * a; c = mix(s.c[q], rgb(col) * (1.16 - .34 * step(-R, R, Y * .8 + X * .4))[..., None], m); s.c[q] = mix(c, INK, np.exp(-((D + 1) / 2.) ** 2) * inked * a)
    if grows in ('reeds',):
        for i in range(34): stem(s.r.random() * w, F + 40, s.r.uniform(h * .75, h * 1.1), s.r.uniform(5, 9), s.r.normal(0, .05), '#a3b487', .5, inked=.10)
    if grows in ('stones', 'weed', 'ice'):
        for i in range(7): stone((i + s.r.random()) / 7 * w, F - 20 + s.r.normal(0, 18), s.r.uniform(70, 170), '#%02x%02x%02x' % tuple(int(255 * q) for q in mix(rgb(low), rgb(floor), .22)), 1., .12)
    r = s.line(F, 26, 620, seed + 50)[None, :]; d = s.y - r; m = step(-3, 3, d) * (.55 if grows == 'far' else 1); u = np.clip(d / (h - F + 1), 0, 1)      # the bottom
    c = mix(mix(rgb(floor), rgb(low), .30), rgb(floor) * .84, u) * (1 + .07 * cloud((h, w), 150, seed + 60) + .05 * cloud((h, w), 26, seed + 61))[..., None]
    if grows == 'ripple': c = c * (1 + .055 * np.sin((d * (1.6 - u) * .10 + 1.6 * cloud((h, w), 240, seed + 62))))[..., None]; c = c + (.10 * step(.35, .8, cloud((h, w), 60, seed + 63)) * step(.0, .5, cloud((h, w), 170, seed + 64)))[..., None]      # sand in ribs, and the sun's net on it
    s.c = mix(s.c, c, m); s.c = mix(s.c, INK, np.exp(-((d - 1) / 1.8) ** 2) * (.0 if grows == 'far' else .16))
    if grows == 'stones':
        for i in range(26): v = s.r.random() ** .7; stone(s.r.random() * w, F + 14 + v * (h - F), 16 + 70 * v * s.r.uniform(.5, 1), ['#a39d88', '#8f9187', '#b0a486'][i % 3] if where != 'deep' else ['#5f7074', '#53646a', '#6b7672'][i % 3])
    if grows == 'ripple':
        for i in range(16): v = s.r.random(); stone(s.r.random() * w, F + 30 + v * (h - F), 5 + 14 * v, ['#e9dfc4', '#8f8468', '#c9b892'][i % 3])
    if grows == 'weed':
        for i in range(9): v = s.r.random(); stone(s.r.random() * w, F + 20 + v * (h - F), 40 + 60 * v, ['#837f69', '#75776a'][i % 2])
        for i in range(60): v = s.r.random(); x = s.r.normal(.14 if i % 2 else .88, .10) * w; stem(x, F + 30 + v * (h - F), s.r.uniform(150, 420), s.r.uniform(8, 15), s.r.normal(.10, .16), ['#7d7a35', '#6a6a30', '#8f8440'][i % 3], .95)
    if grows == 'reeds':
        for i in range(17): x = s.r.choice([s.r.uniform(0, w * .20), s.r.uniform(w * .82, w)]); stem(x, F + 30 + 60 * s.r.random(), h * 1.1, s.r.uniform(9, 15), s.r.normal(0, .04), ['#869a50', '#9aa85c', '#74883f'][i % 3], .96, inked=.5)
        for i in range(30): stem(s.r.random() * w, F + 20 + s.r.random() * (h - F), s.r.uniform(60, 190), s.r.uniform(4, 8), s.r.normal(0, .3), ['#7f9150', '#8d9c58'][i % 2], .9)
    if grows == 'ice':      # the hole he fishes through, and the light in it
        r = s.line(h * .15, 26, 260, seed + 90)[None, :]; s.c = mix(s.c, rgb('#dfeaee') * (1 + .04 * cloud((h, w), 90, seed + 91))[..., None], (1 - step(-3, 3, s.y - r)) * .96); s.c = mix(s.c, INK, np.exp(-((s.y - r) / 2.2) ** 2) * .4)
        D = np.abs(s.x - w * .24 - s.y * .10) - 90 - s.y * .10; s.c = mix(s.c, rgb('#fbf8e6'), (1 - step(-40, 60, D)) * (.88 * (1 - step(h * .02, h * .75, s.y))))
    for i in range(16):
        x, y, R = s.r.random() * w, s.r.uniform(.16, .7) * h, s.r.uniform(3, 8); q = np.s_[int(y - 12):int(y + 12), int(max(0, x - 12)):int(min(w, x + 12))]; D = np.hypot(s.x[q] - x, s.y[q] - y) - R; s.c[q] = mix(s.c[q], rgb('#fbfbf0'), .55 * np.exp(-(D / 1.4) ** 2))
    s.wash(.05, 160, 40); return s.c

def shoal(b, p, a, n, seed, where):
    """Others of the same kind behind him, smaller and paler."""
    h, w = a.shape; r = np.random.default_rng(seed); low = rgb(WET[where][1])
    for i in range(n):
        k = r.uniform(.30, .52); sw, sh = int(w * k), int(h * k); f = lambda v: np.asarray(Image.fromarray((np.clip(v, 0, 1) * 255).astype('uint8')).resize((sw, sh), Image.LANCZOS), np.float32) / 255
        m, c = f(a), f(p); u = (i + .5) / n; x, y = int(w * (u * 1.25 - .12) - sw / 2 + r.normal(0, 40)), int(h * r.choice([r.uniform(.20, .34), r.uniform(.64, .76)]) - sh / 2); x0, x1, y0, y1 = max(0, x), min(w, x + sw), max(0, y), min(h, y + sh)
        if x1 <= x0 or y1 <= y0: continue
        q = np.s_[y0:y1, x0:x1]; v = np.s_[y0 - y:y1 - y, x0 - x:x1 - x]; e = np.clip(m[v], 0, 1); b[q] = mix(b[q], mix(c[v], low, .52), e * .85); b[q] = mix(b[q], INK, .35 * step(.2, .5, e) * (1 - step(.5, .9, e)))
    return b

# ---- drawn over ----

def draw(name, c, a, o, out):
    h, w = a.shape; seed = sum(map(ord, name)); k = 2.0
    inside = a > .5
    p = np.clip(patches(c, o.get('brush', 2), a), 0, 1); g = p.mean(2, keepdims=True); p = np.clip(g + (p - g) * 1.04, 0, 1)
    p = np.clip(p ** .93 * 1.05, 0, 1)      # paper is lighter than a summer's day
    # planes: the light a little firmer, the shadow cooler
    l = soft(p.mean(2), 5 * k); lo = 1 - step(.16, .34, l + cloud((h, w), 40, seed) * .04); p = p * (1 - .10 * lo)[..., None] + lo[..., None] * np.array([.006, .006, .024])
    # the line round him: a pen that swells where the light does not reach
    A = soft(a, 2.2 * k); gy, gx = np.gradient(A); n = np.hypot(gx, gy) + 1e-6; far = np.clip((-gx * .6 - gy * .55) / n, -1, 1)      # which way is out: right and down lie in shadow
    D = A - .5; swell = 1 + .30 * cloud((h, w), 34, seed + 2); wide = (1.1 + 1.25 * step(-.3, .8, far)) * swell * o.get('pen', 1.)
    d = D / np.maximum(n, .012); outer = (1 - step(wide * k * .5 - 1, wide * k * .5 + 1, np.abs(d + wide * k * .25))) * step(.02, .10, A) * step(.004, .02, n)
    lum = soft(p.mean(2), 1.0); dark = np.clip(soft(lum, 7) - lum - .035, 0, 1) * 5; p = p * (1 - .55 * np.clip(dark, 0, 1) * inside)[..., None]      # and what lies deep between hair and hide
    R = np.random.RandomState(seed); grain = soft(R.normal(0, 1, (h, w)), 1.2) * 2.0 + cloud((h, w), 6, seed + 5) * .5
    if o['where']:
        b = country(o['where'], h, w, o['foot'], seed) if not o.get('water') else shoal(water(o['where'], h, w, seed), p, a, o.get('many', 0), seed, o['where'])
        # what he throws on the ground: himself laid flat, away from the light
        F = int(np.argwhere(a.max(1) > .5).max()); sh = np.zeros((h, w), np.float32); ys = np.arange(h); up = (F - 4 - ys) / .20 if False else (F + 26 - ys) / .16; src = (F - up).astype(int); ok = (src >= 0) & (src <= F)
        for y in ys[ok]: s_ = src[y]; dx = int((F - s_) * .42); row = a[s_]; sh[y, dx:] = row[:w - dx] if dx else row
        sh = soft(sh, 5 * k) * o.get('shade', .42); below = soft(np.roll(a, 14, 0), 9 * k) * step(F - 130, F, np.mgrid[0:h, 0:w][0]) * .5; sh = np.maximum(sh, below * (1 - a)) if not o.get('water') else soft(np.roll(a, 26, 0), 10 * k) * (1 - a) * (.55 if o['where'] in ('sand', 'bank') else .0)
        b = b * (1 - sh[..., None] * np.array([.75, .72, .56]))
        q = b * (1 - a[..., None]) + p * a[..., None]; q = q * (1 - outer[..., None] * .92) + INK * outer[..., None] * .92
        y, x = np.mgrid[0:h, 0:w]; e = np.minimum(np.minimum(x, w - x), np.minimum(y, h - y)) + 26 * cloud((h, w), 60, seed + 8); q = mix(q, rgb('#ead9b0'), .34 * (1 - step(0, 150, e)))      # the wash thins out to the edges of the picture
        q = np.clip(q * (1 + .026 * grain)[..., None], 0, 1); im = Image.fromarray((q * 255 + .5).astype('uint8')).resize((960, 600), Image.LANCZOS)
    else:
        oa = np.maximum(a, outer)
        if o.get('fit'):      # as large as the round it lies in lets it be
            y, x = np.nonzero(oa > .3); cy, cx = (y.min() + y.max()) / 2, (x.min() + x.max()) / 2; k_ = np.hypot(y - cy, x - cx).max() / (min(h, w) / 2 * o['fit']); Y, X = np.mgrid[0:h, 0:w].astype(np.float32); at = lambda v: shift_(v, cy + (Y - h / 2) * k_, cx + (X - w / 2) * k_)
            p, outer, oa, grain = (np.dstack([at(p[..., i]) for i in range(3)]), at(outer), at(oa), grain)
        if o.get('round'): Y, X = np.mgrid[0:h, 0:w]; oa = oa * (1 - step(w / 2 - 16, w / 2 - 2, np.hypot(X - w / 2, Y - h / 2)))
        q = p * (1 - outer[..., None]) + INK * outer[..., None]; q = np.clip(q * (1 + .026 * grain)[..., None], 0, 1)
        im = np.dstack([q * oa[..., None], oa]); f = lambda v: np.asarray(Image.fromarray((np.clip(v, 0, 1) * 255 + .5).astype('uint8')).resize((o['size'],) * 2 if o.get('size') else (480, 576), Image.LANCZOS), float) / 255
        c_, a_ = f(im[..., :3]), f(oa); im = Image.fromarray((np.clip(np.dstack([np.where(a_[..., None] > .01, c_ / np.maximum(a_, .01)[..., None], INK), a_]), 0, 1) * 255 + .5).astype('uint8'))
    im.save(out); print('DRAWN', out)

if __name__ == '__main__':
    A = [a for a in sys.argv[1:] if '=' not in a]; kv = dict(a.split('=') for a in sys.argv[1:] if '=' in a); out = os.path.abspath(A[0]).replace('\\', '/'); os.makedirs(out + '/raw', exist_ok=True)
    ALL = {**BEASTS, **FISH, **FACES, **{'sign:' + k: v for k, v in SIGNS.items()}}; names = A[1:] or list(ALL); names = [q for n in names for q in ([k for k in ALL if k.startswith('sign:')] if n == 'signs' else [n])]
    if 'paint' not in kv: studio([dict(cell=[W, H], **{k: v for k, v in ALL[n].items() if k != 'cell'}, out=out + '/raw/' + n) if n in BEASTS or n in FISH else dict(ALL[n], out=out + '/raw/' + n.replace(':', '_')) for n in names], out)
    for n in names:
        kind = 'beast' if n in BEASTS else 'fish' if n in FISH else 'portrait' if n in FACES else 'feat'; f = n.replace(':', '_'); to = '%s/%s.png' % (out, f)
        if kv.get('to') == 'game': os.makedirs(ROOT + '/game/ui/' + kind, exist_ok=True); to = ROOT + '/game/ui/%s/%s.png' % (kind, n.split(':')[-1])
        draw(n, *cut(out + '/raw/' + f), ALL[n], to)

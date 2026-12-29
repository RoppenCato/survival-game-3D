"""What the tussar do of a day: stand, go, sit, speak, greet, hide, sleep. The same for all five, each in his own way (WAY). python tools/sculpt/trolls/moves_tussar.py game/models/troll_stokk.glb"""
from rigged import *
import math
WAY = dict(      # bend: how he stoops; slow; hold: what his left arm always does; arm: where his hands rest
    stokk=dict(bend=6, slow=1.0, aR=[.06, -.88, .30], aL=[.04, -.88, .32], f=.45, tail=1.0),
    mosa=dict(bend=1, slow=.95, aR=[.05, -.86, .30], aL=[.02, -.70, .34], f=.45, hold=1, tail=.8),
    kvist=dict(bend=8, slow=.82, aR=[.12, -.92, .16], aL=[.10, -.93, .14], f=.30, tail=1.5),
    grastein=dict(bend=16, slow=1.6, aR=[.02, -.80, .48], aL=[.00, -.80, .50], f=.55, tail=.5),
    harung=dict(bend=4, slow=.70, aR=[.16, -.84, .30], aL=[.16, -.84, .28], f=.25, tail=1.8))

def main(path, who):
    w = WAY[who]; B = Body(path); B.hands(); K, F = B.keyed, B.flow; b0 = w['bend']; sl = w['slow']; tk = w['tail']; young = who in ('kvist', 'harung')
    EL = dict(eR=[.8, -.2, -.6], eL=[.8, -.2, -.6])
    S = dict(h=[0, -.02, 0], hr=[0, 0, 0], c=[0, b0, 0], n=[0, -b0 * .2, 0], hd=[0, -b0 * .5, 0], aR=w['aR'], aL=w['aL'], fR=w['f'], fL=w['f'], pL=[.05, 0, .03], pR=[.05, 0, -.04], qL=[.30, .1, 1], qR=[.30, .1, 1], er=[0, 0], ta=[0, 0, 0], **EL)
    def kept(p):      # she never lets go of the least one
        if w.get('hold'): p = {**p, 'aL': [.02, -.66, .30], 'aLs': 1, 'eL': [.9, -.3, -.4], 'gL': [0, -20, 0], 'fL': .5, 'kL': [0, 0]}
        return p
    if w.get('hold'): F0, K0 = F, K; F = lambda n, t, f, **o: F0(n, t, lambda u: kept(f(u)), **o); K = lambda n, k, *a, **o: K0(n, [(t, kept(p)) for t, p in k], *a, **o)
    tail = lambda u, k=1.0: [16 * tk * k * wave(u), 5 * tk * k * wave(u * 2, .2), 0]
    def flick(u, at): d = (u - at) % 1.0; return 22 * math.exp(-(d / .02) ** 2) + 14 * math.exp(-((d - .06) / .02) ** 2)      # an ear that a fly has sat on
    def idle(u): b = wave(u * 2); s = wave(u); return dict(S, h=[.025 * s, -.02 - .006 * b, 0], hr=[0, 0, 2.0 * s], c=[2 * s, b0 - 1.6 * b, -1.6 * s], hd=[9 * wave(u, .12) * abs(wave(u, .12)), -b0 * .5 + 2 * wave(u * 2, .1), 3 * wave(u, .35)], kL=[2 * b, 0], kR=[2 * b, 0], aR=[S['aR'][0], S['aR'][1] + .010 * b, S['aR'][2]], aL=[S['aL'][0], S['aL'][1] + .010 * b, S['aL'][2]], ta=tail(u * 2), er=[flick(u, .62), 3 * b], l=.0)
    F('idle', 5.0 * (.6 + .4 * sl), idle)
    def stride(u, St, lift, low, fwd, sway, duty):
        y0, l0, k0 = step(u, duty); y1, l1, k1 = step(u + .5, duty); s = wave(u, .02); b = math.cos(4 * math.pi * (u - .06))
        def foot(y, l, k): return dict(p=[.02, l * lift, y * St], o=[8, 22 * ss(-.5, -1, y) if k is None else 40 * (1 - k) ** 1.2 * ss(0, .1, k) - 14 * ss(.6, .95, k) + 22 * ss(.1, 0, k), 0], t=[24 * ss(-.5, -1, y) if k is None else 0])
        A, Q = foot(y0, l0, k0), foot(y1, l1, k1); return dict(S, h=[.045 * s, low - .018 * b, 0], hr=[-6 * wave(u, .25), fwd * .3, 5 * s], c=[7 * wave(u, .24), b0 + fwd, -5 * s], hd=[-2 * wave(u, .24), -b0 * .5 - fwd * .7 - 2 * b, 2.5 * s], n=[-4 * wave(u, .24), -b0 * .2 - fwd * .2, 2 * s], pL=A['p'], oL=A['o'], tL=A['t'], pR=Q['p'], oR=Q['o'], tR=Q['t'], aR=[.14, -.92, .10 + sway * wave(u, .24)], aL=[.14, -.92, .10 - sway * wave(u, .24)], ta=[14 * tk * s, 8 * b, 0], er=[0, 4 * b])
    F('walk', 1.10 * sl, lambda u: stride(u, .42 if who != 'grastein' else .26, .12, -.05, 4, .24, .62))
    F('run', .58 * (.7 + .3 * sl), lambda u: dict(stride(u, .52, .26, -.10, 16, .42, .44), er=[26, 0], aR=[.22, -.74, .24 + .30 * wave(u, .24)], aL=[.22, -.74, .24 - .30 * wave(u, .24)], fR=.8, fL=.8))
    SIT = dict(S, h=[0, -.60, -.04], hr=[0, -8, 0], c=[0, 8 + b0 * .9, 0], n=[0, -2, 0], hd=[0, -6 - b0 * .4, 0], pL=[.08, 0, .52], pR=[.08, 0, .48], oL=[8, 0, 0], oR=[8, 0, 0], qL=[.30, .8, 1], qR=[.30, .8, 1], aR=[-.02, -1.11, .42], aL=[-.02, -1.11, .40], eR=[1, -.2, -.3], eL=[1, -.2, -.3], fR=.35, fL=.35, ta=[20, 10, 0])
    def sit(u): b = wave(u * 2); s = wave(u); return dict(SIT, c=[2 * s, 8 + b0 * .9 - 2 * b, 0], hd=[12 * wave(u, .12) * abs(wave(u, .12)), -6 - b0 * .4 + 2 * b, 2 * s], kL=[2 * b, 0], kR=[2 * b, 0], ta=[20 + 10 * wave(u * 2), 10, 0], er=[flick(u, .3), 3 * b])
    F('sit', 6.0 * (.6 + .4 * sl), sit)
    speak = lambda u: 3 + 8 * max(0, wave(u * 9)) * (.4 + .6 * max(0, wave(u * 2, .1))) + 4 * max(0, wave(u * 14, .3))
    def talk_(base, u): g = max(0, wave(u, .02)); g2 = max(0, wave(u, .52)); q = base(u); return dict(q, j=speak(u), c=[q['c'][0] + 5 * g - 4 * g2, q['c'][1] + 2 * g, q['c'][2]], hd=[6 * wave(u, .1), q['hd'][1] - 3 * wave(u * 3) * .8, 5 * wave(u * 2, .2)], aR=[.10 + .12 * g, (-.86 if base is idle else -1.08) + .40 * g + .03 * wave(u * 4), .34 + .22 * g], eR=[1, -.3, -.3], gR=[0, -24 * g, 0], fR=.35 - .35 * g, **({} if w.get('hold') else dict(aL=[.08 + .06 * g2, (-.86 if base is idle else -1.08) + .28 * g2, .34 + .16 * g2], fL=.35 - .2 * g2)))
    F('talk', 4.0 * (.7 + .3 * sl), lambda u: talk_(idle, u)); F('sit_talk', 4.0 * (.7 + .3 * sl), lambda u: talk_(sit, u))
    S0 = idle(0); D0 = sit(0)
    K('greet', [(0, S0), (.45 * sl, dict(c=[0, b0 + 26, 0], n=[0, 6, 0], hd=[0, 4, 0], aR=[-.12, -.52, .34], eR=[1, -.4, -.2], fR=.1, l=.7, er=[-6, 10], h=[0, -.05, -.03])), (.90 * sl, dict(c=[0, b0 + 28, 0])), (1.35 * sl, dict(c=[0, b0 + 2, 0], hd=[0, -b0 * .5 - 6, 6], n=[0, 0, 0], l=-.1, er=[0, 0])), (1.8 * sl, S0)])      # his hand on his breast, and a bow
    K('sit_greet', [(0, D0), (.45 * sl, dict(c=[0, 24 + b0 * .7, 0], hd=[0, 6, 0], aR=[-.12, -.86, .38], eR=[1, -.4, -.2], l=.7)), (1.0 * sl, dict(hd=[0, -8 - b0 * .4, 6], c=[0, 12 + b0 * .8, 0], l=-.1)), (1.7 * sl, D0)])
    def eat(u): g = ss(.10, .30, u) * ss(.62, .45, u); q = sit(u); return dict(q, c=[0, q['c'][1] + 4 * g, 0], hd=[0, q['hd'][1] + 8 * g, 0], aR=[-.12, -.96 + .38 * g, .42 - .02 * g], eR=[1, -.1, -.3], gR=[0, -20, 0], fR=.55, j=10 * g * ss(.28, .36, u) + 5 * max(0, wave(u * 6)) * ss(.55, .62, u) * ss(.98, .9, u), **({} if w.get('hold') else dict(aL=[-.10, -.98, .44], fL=.4)))
    F('eat', 4.2, eat)
    def tend(u): a = u * 2 * math.pi * 2; return dict(S, h=[0, -.10, .02], hr=[0, 10, 0], c=[4 * math.sin(a), b0 + 30, 0], hd=[0, -12, 0], aR=[-.02 + .10 * math.sin(a), -.72, .68 + .08 * math.cos(a)], eR=[1, .1, -.3], fR=.9, gR=[0, 20, 0], aL=[.10, -.78, .40], pL=[.06, 0, .12], pR=[.06, 0, -.10], ta=tail(u))
    F('tend', 3.2, tend)      # stirs a pot, kneads, sorts small things: bent over what stands before him
    SHY = dict(S, h=[0, -.06, -.05], hr=[24, 4, 3], c=[34, b0 + 16, 6], n=[-10, 8, 0], hd=[-14, 2, -10], aR=[-.24, -.26, .42], eR=[1, 0, -.1], gR=[0, -40, 0], fR=.15, er=[-20, 22], l=.25, ta=[-30, -14, 0])
    F('shy', 3.4, lambda u: dict(SHY, c=[34, b0 + 16 - 2 * wave(u * 2), 6], hd=[-14 - 8 * max(0, wave(u)) ** 2, 2, -10]))
    HIDE = dict(S, h=[0, -.62, -.08], hr=[0, 30, 0], c=[0, 62, 0], n=[0, 10, 0], hd=[0, 14, 0], pL=[.10, 0, .10], pR=[.10, 0, .06], qL=[.6, .5, 1], qR=[.6, .5, 1], aR=[-.10, -.70, .70], aL=[-.10, -.70, .70], eR=[1, .2, .2], eL=[1, .2, .2], fR=.1, fL=.1, l=1, er=[-24, 26], ta=[60, 20, 0])
    F('hide', 2.8, lambda u: dict(HIDE, c=[0, 62 - 2.5 * wave(u * 2), 0], l=1 if (u % 1) < .62 else .0, hd=[0, 14 - 26 * ss(.60, .68, u) * ss(.98, .90, u), 0]))      # if I do not see you ...
    F('peek', 3.6, lambda u: dict(S, h=[.10 * wave(u) * .5, -.14, 0], c=[0, b0 + 12, 14 * wave(u) * .8], hd=[0, -14, 16 * wave(u)], aR=[.16, -.30, .56], aL=[.16, -.30, .56], fR=.4, fL=.4, l=-.5, er=[10, -8], ta=tail(u * 3)))
    F('hit', .6, lambda u: dict(S, h=[0, -.05, -.05 * math.sin(math.pi * u)], c=[10 * math.sin(math.pi * u), b0 - 14 * math.sin(math.pi * u), 0], l=.8, er=[30, 0], j=12 * math.sin(math.pi * u)))
    def sleep(u): b = wave(u); return dict(SIT, c=[0, 26 + b0 * .7 - 2.5 * b, 3], n=[0, 12, 4], hd=[8, 18 + 1.5 * b, 10], l=1, j=4 + 3 * b, aR=[-.06, -1.10, .44], aL=[-.06, -1.10, .42], er=[0, 12])
    F('sleep', 5.0, sleep)      # they sleep sitting, as trolls do: it is how one of them became a stone with moss on it
    B.save(); return B
if __name__ == '__main__':
    import os
    who = sys.argv[2] if len(sys.argv) > 2 else os.path.basename(sys.argv[1]).replace('troll_', '').replace('.glb', ''); B = main(sys.argv[1], who); print('leg', B.leg, 'arm', B.arm)
    for n, t in B.track.items(): print(n, round(len(t['head']) / 30, 2), 'head', t['head'][:, 1].min().round(2), t['head'][:, 1].max().round(2), 'feet', t['footL'][:, 1].min().round(2), t['footR'][:, 1].min().round(2), 'hands', t['handL'][:, 1].min().round(2), t['handR'][:, 1].min().round(2))

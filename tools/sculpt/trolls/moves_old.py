"""What the very old one does. Two lives: afoot in the deep, so slow that one hears the step long before he is there; and by the ledge, where no more of him shows than head, shoulders and hands.
By the ledge the stone he leans on is LEDGE high, reckoned as he was made (src/troll_old.gd has the same number). python tools/sculpt/trolls/moves_old.py game/models/troll_old.glb"""
from rigged import *
import math
BIG, LEDGE, ARM, SHY, SHZ, SHX = 9.0, 1.72, 1.876, 2.40, .14, .98
def at(x, y, z): return [(x - SHX) / ARM, (y + LEDGE - SHY) / ARM, (z - SHZ) / ARM]      # the wrist over the ledge, in the kit's metres
FLAT = dict(gR=[-90, 0, -90], gL=[-90, 0, -90], gRw=[1], gLw=[1]); LOW = .18                    # palm down, the fingers from him
STAND = dict(h=[0, -.03, 0], hr=[0, 2, 0], c=[0, 8, 0], n=[0, 8, 0], hd=[0, 2, 0], aR=[.17, -.92, .16], aL=[.15, -.90, .20], eR=[1, .1, -.5], eL=[1, .1, -.5], fR=.25, fL=.2, pL=[.05, 0, .06], pR=[.05, 0, -.08], l=.32, j=1)
def idle(u): b = wave(u * 2); s = wave(u); return dict(STAND, h=[.02 * s, -.03 - .008 * b, 0], hr=[0, 2, 1.5 * s], c=[0, 8 - 2 * b, -1.5 * s], hd=[7 * wave(u, .1), 2 + 2 * wave(u * 2, .2), 2 * s], j=1 + 1.2 * max(0, b))
def walk(u):
    """a hill that has made up its mind: the weight goes wholly over before the other foot is let go"""
    y0, l0, k0 = step(u, .68); y1, l1, k1 = step(u + .5, .68); s = wave(u, .0); b = math.cos(4 * math.pi * (u - .04)); S = .36
    def foot(y, l, k): return dict(p=[.04, l * .15, y * S], o=[4, 16 * ss(-.5, -1, y) if k is None else 26 * (1 - k) ** 1.1 * ss(0, .1, k) - 8 * ss(.6, .95, k), 0], t=[16 * ss(-.5, -1, y) if k is None else 0])
    A, B = foot(y0, l0, k0), foot(y1, l1, k1)
    return dict(STAND, h=[.085 * wave(u, .09), -.07 - .022 * b, 0], hr=[-8 * wave(u, .25), 6, -4 * s], c=[7 * wave(u, .22), 15 + 2 * b, 5 * s], n=[-3 * wave(u, .22), 6, 0], hd=[-3 * wave(u, .2), -4 + 3 * wave(u * 2, .12), -3 * s], pL=A['p'], oL=A['o'], tL=A['t'], pR=B['p'], oR=B['o'], tR=B['t'],
        aL=[.16, -.88 + .05 * abs(s), .16 - .34 * wave(u, .24)], aR=[.18, -.88 + .05 * abs(s), .16 + .34 * wave(u, .24)], fL=.25, fR=.3)
HR, HL = at(1.12, LOW, 1.36), at(1.16, LOW, 1.30)
HOLD = dict(STAND, **FLAT, h=[0, 0, 0], hr=[0, 2, 0], c=[0, 6, 0], n=[0, 2, 0], hd=[0, -8, 0], aR=HR, aL=HL, eR=[1, .55, -.35], eL=[1, .55, -.35], fR=-.10, fL=-.05, l=.18, pL=[0, 0, 0], pR=[0, 0, 0])
def hold(u): b = wave(u * 2); s = wave(u); return dict(HOLD, h=[.02 * s, .012 * b, 0], c=[2 * s, 6 - 2 * b, 0], hd=[3 * wave(u, .2), -8 + 2 * wave(u * 2, .2), 5 * wave(u, .1)], j=2 + 2.5 * max(0, b), fR=-.10 + .22 * max(0, wave(u, .3)) ** 3, fL=-.05 + .22 * max(0, wave(u, .8)) ** 3)
def main(path):
    B = Body(path); B.hands(); K = B.keyed; S0 = idle(0); H0 = hold(0); lift = dict(pL=[0, -.0, 0], pR=[0, 0, 0])
    B.flow('idle', 9.0, idle); B.flow('walk', 9.0, walk); B.flow('hold', 8.0, hold)
    K('look', [(0, S0), (1.6, dict(h=[0, -.05, 0], c=[-10, 6, 0])), (4.2, dict(n=[-26, 2, 0], c=[-22, 2, 0], hd=[-34, -14, 8], l=-.2)), (5.0, dict(l=1)), (5.4, dict(l=-.3)), (8.0, dict(hd=[-36, -18, -8], j=5)), (9.2, dict(j=2)), (12.0, S0)])      # up to his right, where the path goes; and he looks for a long time
    dn = lambda y: dict(h=[0, y, -.16]); over = [-60, 40, -90]
    # out of the deep: one hand, and then the other; and then nothing; and then what they belong to
    K('up', [(0, dict(HOLD, **dn(-1.34), aR=at(1.12, -1.5, 1.05), aL=at(1.16, -1.5, 1.05), gR=[-90, -70, -90], gL=[-90, -70, -90], fR=.1, fL=.1, l=1, c=[0, 0, 0], hd=[0, 20, 0], hr=[0, 0, 0])), (1.1, dict(aR=at(1.12, .62, 1.10), gR=[-90, -34, -90], fR=-.8)), (1.75, dict(fast=1.8, aR=HR, gR=[-90, 0, -90], fR=-.5)), (2.1, dict(fR=-.1)),
        (3.1, dict(aL=at(1.16, .55, 1.08), gL=[-90, -34, -90], fL=-.8)), (3.7, dict(fast=1.8, aL=HL, gL=[-90, 0, -90], fL=-.5)), (4.1, dict(fL=.0)), (5.4, dict(**dn(-1.30), fR=.15, fL=.15)), (8.0, dict(h=[.06, -.50, -.10], c=[5, 12, 4], hr=[0, 6, 0], hd=[0, 10, 6], fR=0, fL=0)), (8.6, dict(h=[.04, -.46, -.08])), (10.4, dict(H0, h=[0, .02, 0], l=.9, hd=[0, 6, 0])), (11.2, dict(l=-.3, hd=[0, -6, 0])), (12.0, H0)])
    for k, o in (('R', 'L'), ('L', 'R')):      # each hand by itself; the other keeps its hold
        s = 1 if k == 'R' else -1; h0 = HR if k == 'R' else HL; a, g, f, e = 'a' + k, 'g' + k, 'f' + k, 'e' + k
        K('slam' + k, [(0, H0), (.7, {a: at(1.20, .75, .95), g: [-90, -26, -90], f: -.5, 'c': [-7 * s, 2, 4 * s], 'hd': [5 * s, 4, 0], 'h': [.03 * s, .02, -.02], 'l': -.2, 'j': 6}), (1.55, {a: at(1.10, 1.72, .72), g: [-90, -52, -90], f: -.7, e: [1, .1, -.2], 'c': [-13 * s, -5, 7 * s], 'hd': [11 * s, 12, 0], 'j': 12}), (1.90, {a: at(1.10, 1.80, .68)}),
            (2.14, {'fast': 2.2, a: at(1.05, LOW - .02, 1.42), g: [-90, 0, -90], f: -.35, e: [1, .55, -.35], 'c': [9 * s, 14, -4 * s], 'hd': [-7 * s, -2, 0], 'h': [-.03 * s, -.03, .04], 'l': .2, 'j': 16}), (2.30, {a: at(1.05, LOW + .03, 1.42), f: -.2}), (2.5, {a: at(1.05, LOW, 1.42), 'j': 6}), (4.9, {f: -.1, 'hd': [-7 * s, 2, 0], 'j': 2}), (5.6, {a: at(1.08, .30, 1.38), f: .1}), (6.2, H0)])
        K('sweep' + k, [(0, H0), (.8, {a: at(1.75, .40, .95), g: [-120, 0, -20], f: -.2, e: [1, .5, -.2], 'c': [-16 * s, 2, 5 * s], 'hd': [14 * s, 4, 0], 'h': [.05 * s, 0, -.02], 'j': 6, 'l': -.2}), (1.55, {a: at(2.30, .24, .86), g: [-150, 0, 0], f: .15, 'c': [-26 * s, 2, 7 * s], 'hd': [24 * s, 4, 0], 'j': 10}), (1.85, {}),      # the edge of the hand along the stone, as one sweeps crumbs from a table
            (2.95, {'fast': 1.25, a: at(-.25, .22, 1.50), g: [-78, 0, 0], f: .05, e: [1, .6, .1], 'c': [26 * s, 12, -5 * s], 'hd': [-22 * s, 0, 0], 'h': [-.05 * s, -.01, .03], 'j': 14}), (3.5, {a: at(-.10, .26, 1.40), 'j': 4}), (4.6, {a: at(.7, .60, 1.05), g: [-90, -18, -60], 'c': [8 * s, 8, 0], 'hd': [-6 * s, 6, 0]}), (5.4, H0)])
        K('hurt' + k, [(0, H0), (.30, {'fast': .5, a: at(.95, .85, .80), g: [-90, -50, -70], f: .8, 'c': [-12 * s, -6, 6 * s], 'hd': [16 * s, -14, 0], 'j': 30, 'l': .9, 'h': [.03 * s, .0, -.06]}), (1.1, {a: at(.45, .42, .62), g: [-60, -60, -50], 'hd': [14 * s, 18, 0], 'j': 12, 'l': .2}), (2.6, {'j': 4, 'hd': [12 * s, 22, 0]}), (3.3, {'hd': [0, 2, 0], 'l': -.3}), (4.3, {a: at(1.1, .55, 1.10), g: [-90, -20, -90], f: -.4}), (5.0, H0)])      # snatched to his chest, and looked at
    K('breath', [(0, H0), (1.4, dict(h=[0, .02, -.08], c=[0, -10, 0], n=[0, 0, 0], hd=[0, -10, 0], j=10, l=.5, kL=[8, 0], kR=[8, 0])), (2.1, dict(c=[0, -12, 0], j=8)), (2.7, dict(fast=1.4, h=[0, -.05, .06], c=[0, 14, 0], n=[0, 16, 0], hd=[0, 2, 0], j=26, l=0, kL=[0, 8], kR=[0, 8])), (4.3, dict(c=[0, 17, 0], j=22)), (5.4, H0)])
    K('roar', [(0, H0), (.8, dict(h=[0, -.06, -.03], c=[0, 14, 0], hd=[0, 16, 0], j=2, l=.6)), (1.4, dict(fast=1.5, h=[0, .03, 0], c=[0, -4, 0], n=[0, 2, 0], hd=[0, -16, 0], j=38, l=.4, fR=.3, fL=.3)), (1.9, dict(hd=[7, -14, 6], j=34)), (2.4, dict(hd=[-7, -14, -6], j=38)), (2.9, dict(hd=[5, -12, 4], j=34)), (3.6, dict(hd=[0, 0, 0], j=12)), (4.6, H0)])
    K('down', [(0, H0), (1.6, dict(aR=at(.60, .60, .85), gR=[-50, -40, -140], fR=.2, hd=[-14, 14, 0], n=[-8, 12, 0], c=[-4, 8, 0], l=.1, j=3)), (3.4, dict(hd=[-16, 18, -6])), (4.6, dict(hd=[0, 6, 0], n=[0, 12, 0], l=-.3)), (6.4, dict(l=.1, aR=HR, gR=[-90, 0, -90], fR=-.2)), (7.2, dict(l=1)),      # looks at his hand; then at him, for a long time; and has had enough
        (10.2, dict(h=[0, -.78, -.12], c=[0, 4, 0], hr=[0, 0, 0], hd=[0, 16, 0])), (11.2, dict(aR=at(1.12, .10, 1.00), gR=[-90, -50, -90], fR=.5, h=[0, -1.02, -.16])), (12.0, dict(aR=at(1.12, -1.4, .9))), (12.8, dict(aL=at(1.16, .10, .98), gL=[-90, -50, -90], fL=.55, h=[0, -1.20, -.2])), (13.9, dict(fast=1.6, aL=at(1.16, -1.5, .9), h=[0, -1.40, -.2]))])
    K('peer', [(0, H0), (1.6, dict(h=[0, -.06, .10], c=[0, 20, 0], n=[0, 22, 0], hd=[0, -8, 0], l=-.1)), (3.2, dict(hd=[0, -6, 16])), (4.6, dict(hd=[0, -6, -12], l=-.3)), (6.0, H0)])
    B.save(); return B
if __name__ == '__main__':
    B = main(sys.argv[1]); print('leg', B.leg, 'arm', B.arm)
    for n, t in B.track.items(): print(n, len(t['head']) / 30, 'head', t['head'][:, 1].min().round(2), t['head'][:, 1].max().round(2), 'hands', t['handL'][:, 1].min().round(2), t['handR'][:, 1].min().round(2), 'z', t['handR'][:, 2].min().round(1), t['handR'][:, 2].max().round(1))

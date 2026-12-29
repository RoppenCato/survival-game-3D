# The roofs over the lanes, laid end to end (read by cold_town.py). A straight one is 4 m of lane, running along y; its posts stand 2.45 m from the middle, one pair to a piece, at its middle, so that where
# two pieces meet nothing doubles. Under the tie beam 3.9 m are free, under the eaves 3.5.
LW, LL, LE, LR = 2.45, 4.0, 4.25, 6.35


def laneroof(y0=-LL / 2, y1=LL / 2, **q): return Roof(LW, LE, LR, y0, y1, q.get('out', .85), 0.0, 1.12, .30)


def laneframe(b, y, seed, posts=(1, 1), carved=True, tie=True, r=None):
    """a pair of posts with their beam, the crooked braces under it, and a post up to the ridge"""
    for sg, on in zip((-1, 1), posts):
        if not on: continue
        b += carvedpost((sg * LW, y, 0), LE - .42, .165, seed + sg); b += knee((sg * (LW - .10), y, 2.45), (sg * (LW - 1.05), y, LE - .50), .085, .14, PALE, seed, (sg * .5, 0, .5)); b += [knee((sg * LW, y + k * .10, 2.75), (sg * LW, y + k * .95, LE - .30), .075, .12, PALE, seed + k, (0, k * .5, .5)) for k in (-1, 1)]
    if tie:
        b += beam((-LW - .35, y, LE - .40), (LW + .35, y, LE - .40), .24, .24, PALE, V(0, 0, 1), seed, ch=.03, seg=5); b += beam((0, y, LE - .30), (0, y, LR - .62), .16, .16, PALE, V(0, 1, 0), seed + 1)
        for sg in (-1, 1): b += knee((0, y, LE + .30), (sg * .95, y, LE + .80), .055, .06, SMOKED, seed, (-sg * .3, 0, 1))
        if carved:
            for N in (V(0, -1, 0), V(0, 1, 0)): b += plait(V(-1.9, y, LE - .40) + N * .13, V(1.9, y, LE - .40) + N * .13, .15, N, WORN, None, 3 if seed % 2 else 2, 11, .30, .026, seed)


def laneplates(b, y0, y1, seed):
    for sg in (-1, 1): b += pole((sg * LW, y0 - .02, LE - .20), (sg * LW, y1 + .02, LE - .20), .115, .115, PALE, seed + sg, 10, 4)


def lane(b, seed=0, holes=(), bare=None, y0=-LL / 2, y1=LL / 2, frames=(0.0,), carved=True, snow=.46, **q):
    r = laneroof(y0, y1); laneplates(b, y0, y1, seed); [laneframe(b, y, seed + i, carved=carved) for i, y in enumerate(frames)]; r.build(b, seed, snow, bare, 1.0, holes=holes, front=False, back=False, ice=.45, **q); return r


if want('cold_lane_1', 'cold_lane_2', 'cold_lane_3'):
    piece('cold_lane_1', lambda b: lane(b, 1) and None)

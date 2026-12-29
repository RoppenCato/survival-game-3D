# Skuggaby's houses (read by cold_town.py)

def rowhouse(b, name='cold_rowhouse_1', seed=1):
    """a narrow house in the row, its gable to the lane: a door, a window with a bench under it, and a loft that looks out over the lane's roof"""
    h = House(name, 5.6, 8.6, 3.25, 7.7, .15, 0.0, .34, .55, .75, 1.12, seed=seed)
    h.door(b, 0, 1.75, style=0, seed=seed); h.window(b, 0, 4.15, 1.25, .95, .75, 3, 2, seed); h.window(b, 0, 2.8, 4.75, .85, .75, 3, 3, seed + 1); h.window(b, 1, 5.6, 1.35, .7, .55, 2, 2, seed + 2); h.window(b, 3, 2.6, 1.35, .7, .55, 2, 2, seed + 3)
    h.walls(b); hy = .6; h.roof.build(b, seed, .62, None, 1.05, holes=((hy, .36),)); barge(b, h.roof, h.y0 - .78, -1, seed=seed); barge(b, h.roof, h.y1 + .78, 1, seed=seed + 1, plaited=False)
    b += [turn(tilt(trollface(1), np.eye(3) * .95), 0, (0, h.y0 - .24, 6.42))]
    return h


def rowhouse_in(b, h, seed=1):
    floor_(b, h, seed=seed); hearth_(b, h, 0, -.9, .85, .62, seed=seed, hang=4.6); b += beam((-2.6, -.9, 4.62), (2.6, -.9, 4.62), .18, .20, SMOKED, V(0, 0, 1), 5, seg=4)
    loft_(b, h, 1.0, 4.15, 2.95, seed, ladder=-1.9); bench_(b, h, (2.62, -3.3), (2.62, .5), .58, .46, seed, 3, side=1); bunk(b, h, 1.35, 2.62, 1.75, 4.1, 1, seed, side=-1); shelf_(b, (-1.2, 4.12, 1.45), (1, 0, 0), (0, -1, 0), 1.6, seed, 2)
    props(h, ('table', -1.9, -2.7, .10, 90), ('chair', -1.15, -2.7, .10, 90), ('chest', .55, 3.75, .10, 0), ('barrel', -2.3, 3.75, .10, 0), ('basket', -1.65, 3.8, .10, 20), ('iLamp', -.2, 1.9, 2.72, 0), ('iFood_1', .6, 1.0, 2.70, 0), ('iBand_1', -1.6, 4.13, 2.6, 0), ('iBand_2', 1.6, 4.13, 2.6, 0),
          ('iBand_3', -2.62, -2.6, 2.75, 90), ('rug', 0, .75, .105, 90), ('iFurs_1', .9, 3.0, 2.97, 0), ('chest', -1.0, 3.8, 2.96, 0), ('cradle', 1.0, 1.5, .10, 30), ('iFurs_3', -.6, 3.4, 2.97, 10), ('stool', -1.0, -.6, .10, 0), ('firewood', .95, -1.6, .10, 40), ('firewood', 1.02, -1.45, .16, 70))
    h.d['lamps'].append(dict(at=g3((-.2, 1.9, 1.75)), warm=True, under=True, e=.7, reach=6))


house('cold_rowhouse_1', rowhouse, rowhouse_in)


def leaf(b, seed=0):
    """a door 1.5 by 2.75 hung at its left edge (x 0), looking out along -y: broad boards, iron straps that end in curls, a ring, a carved moon to look out by"""
    w, hh, t = DW - .04, DH - .03, .07
    for i in range(5): b += beam((w * (i + .5) / 5, 0, .01), (w * (i + .5) / 5, 0, hh), w / 5 - .004, t, PALE if i % 2 else BOARD, (0, -1, 0), seed + i, ch=.012, seg=5)
    for z in (.42, 2.18):
        b += rib(np.array([(x, -t / 2 - .002, z) for x in np.linspace(0, w * .80, 9)]), (0, -1, 0), np.linspace(.11, .05, 9), .016, '#56585c'); b += [rib(curl((w * .80, -t / 2 - .002, z + s * .085), .085, .02, -s * 1.57, s * 3.3, (1, 0, 0), (0, 0, 1), 12), (0, -1, 0), np.linspace(.045, .02, 12), .014, '#56585c') for s in (-1, 1)]
        for x in (.12, .5, .9): b += ball((x, -t / 2 - .016, z), .018, 3, hx('#6d6f74'), 8, 5, .05, 0)
        b += beam((.05, t / 2 + .02, z), (w - .05, t / 2 + .02, z), .13, .04, SMOKED, (0, 1, 0), seed + 9)
    b += ring((w - .16, -t / 2 - .03, 1.12), .075, .013, '#56585c', (0, 1, 0), 7, 18); b += ball((w - .16, -t / 2 - .02, 1.20), .030, 3, hx('#6d6f74'), 9, 6, .05, 0); b += moon((w * .5, -t / 2 - .001, 1.62), .20, (0, -1, 0), .32, WORN, h=.028)
    for s_ in b.wood:
        if len(s_.f) and (s_.n is None): s_.normals()


piece('cold_leaf', lambda b: leaf(b), k=.5)

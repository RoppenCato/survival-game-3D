# Skuggaby's houses (read by cold_town.py)

def rowhouse(b, name='cold_rowhouse_1', seed=1):
    """a narrow house in the row, its gable to the lane: a door, a window with a bench under it, and a loft that looks out over the lane's roof"""
    h = House(name, 5.6, 8.6, 3.25, 7.7, .15, 0.0, .34, .55, .75, 1.12, seed=seed)
    h.door(b, 0, 1.75, style=0, seed=seed); h.window(b, 0, 4.15, 1.25, .95, .75, 3, 2, seed); h.window(b, 0, 2.8, 4.75, .85, .75, 3, 3, seed + 1); h.window(b, 1, 5.6, 1.35, .7, .55, 2, 2, seed + 2); h.window(b, 3, 2.6, 1.35, .7, .55, 2, 2, seed + 3)
    h.walls(b); hy = .6; h.roof.build(b, seed, .46, None, 1.05, holes=((hy, .36),)); barge(b, h.roof, h.y0 - .78, -1, seed=seed); barge(b, h.roof, h.y1 + .78, 1, seed=seed + 1, plaited=False)
    b += [turn(tilt(trollface(1), np.eye(3) * .62), 0, (0, h.y0 - .28, 6.35))]
    return h


if want('cold_rowhouse_1'):
    piece('cold_rowhouse_1', lambda b: rowhouse(b) and None)

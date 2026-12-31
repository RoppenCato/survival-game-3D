"""KEEP=1 blender -b --factory-startup -P tools/sculpt/eaves.py -- <work>/eaves : what a roof he builds has where it ends (Robin, 2026-12-30: "It would be nice if the roofs automatically helped lean out a bit and to give it more
depth and volume"): the wind-boards at a gable with the purlins' ends under them, the boards' crossing at the top, the pole under the eaves with the beam ends that bear it, and the gables themselves without boards of their own.
Laid out by game/src/eaves.gd. x along the piece, z up, a roof's low edge toward -y, as in build.py. Brought in by tools/sculpt/one.sh."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
_a = sys.argv[sys.argv.index('--') + 1:]; sys.argv = ['x', '--', _a[0], 'none']
import build as B
from build import *
ONLY = _a[1].split(',') if len(_a) > 1 else None; _out = B.out
def out(name, L, *a, **k):
    if not ONLY or name in ONLY: _out(name, L, *a, **k)
B.out = out
WOOD = '#94754d'; BW = .30; MIDN = .135; PW = .275; PMID = .135; HORN = .74      # (the horns were a quarter larger until 2026-12-31: "swept up and large they look East Asian")

def boards(run, foot, plain=False):
    """one slope's wind-board, its face toward +x at nought; foot: down to the eaves, else as far as the next piece's top. plain: narrower and with nothing carved, for all but a house's great gable (three judges, 2026-12-31: "They stop meaning anything")"""
    q = roofp(run); E = B.LEN + (.47 if foot else .0); N = V(0, -B.SA, B.CA); L = []; X = V(1, 0, 0); t = .046
    if plain: L.append(timber(q(t / 2, .0, PMID), q(t / 2, E, PMID), PW, t, X, c=[WOOD], ch=.012, seg=14, caps=foot))
    else:
        L.append(timber(q(t / 2, .0, MIDN), q(t / 2, E, MIDN), BW, t, X, c=[WOOD], ch=.012, seg=14, caps=foot))
        L += carving(q, t, X, E, foot)
    L.append(timber(q(-.050, .0, -.020), q(-.050, E - (.20 if foot else 0), -.020), .115, .075, X, c=OAK, seg=8, caps=foot))      # the rafter it is nailed to
    for u in (.42, 1.72) if run == 2 else (.42,):      # the purlins, out from the gable: they begin in the middle of its boards, or their ends stand in the room
        r = .062; L.append(log(q(-.50, u, -.125), q(.085, u, -.125), r, r * .95, ['#8d7252', '#80664a'], None, 9, 4, .05, end=ENDW, knots=1))
    if plain: L += [stud(q(t + .001, u + s * .05, PMID - s * .05), (1, 0, 0), .013, .012, '#5a4630') for u in ((.18, 1.05, 1.95) if run == 2 else (.18, .95)) for s in (-1, 1)]      # and the nails that hold it
    return L

def carving(q, t, X, E, foot):
    L = knot(q(t + .0005, .03, MIDN + .03), q(t + .0005, E - (.10 if foot else .0), MIDN + .03), .150, X, '#bd9a68', .30, 8)
    if foot: L += [timber(q(t + .012, E - .055, MIDN - BW / 2 - .012), q(t + .012, E - .055, MIDN + BW / 2 + .012), .085, .03, X, c=OAK, seg=2)]      # its end bound across
    return L

def top(run, plain=False):
    """past the peak: one end crosses its fellow's, cut to a beast's neck that looks back; plain: the board goes a hand past the other"""
    q = roofp(run); X = V(1, 0, 0); t = .046; L = []
    if plain: return [timber(q(t / 2, .02, PMID), q(t / 2, -.26, PMID + .008), PW * .92, t, X, c=[WOOD], ch=.012, seg=3), stud(q(t + .001, -.10, PMID), (1, 0, 0), .016, .014, '#5a4630')]
    a, b = q(t / 2, .02, MIDN), q(t / 2, -.40, MIDN + .015)
    L.append(timber(a, b, BW * .80, t, X, c=[WOOD], ch=.012, seg=4))
    steep = B.SA > .6      # over a steep roof they look out over the gable's sides, over a low one up
    P = [(-.34, .015), (-.47, .02), (-.61, -.02), (-.715, -.10), (-.735, -.215), (-.665, -.295), (-.575, -.285)] if steep else [(-.34, .02), (-.47, .05), (-.60, .13), (-.66, .24), (-.62, .345), (-.52, .385), (-.44, .355)]
    P = [(P[0][0] + (u - P[0][0]) * HORN, P[0][1] + (n - P[0][1]) * HORN) for u, n in P]; e = (-.66, -.292) if steep else (-.515, .392); f = (-.34, .015) if steep else (-.34, .02); e = [f[i] + (e[i] - f[i]) * HORN for i in (0, 1)]
    L.append(tube([q(t / 2, u, MIDN + n) for u, n in P], [.105, .092, .068, .051, .043, .038, .017], 9, 18, lambda t_, A, p: np.array([hx(WOOD)]) * (.80 + .40 * noise(t_ * 9, A))[:, None], cap=True))
    for s in (-1, 1): L.append(stud(q(t / 2 + s * .033, e[0], MIDN + e[1]), (s, 0, 0), .011, .010, '#3a2a1c', 1.0))      # its eye
    return L

def bracket():
    """a beam's end out under the eaves, and the knee that bears it; y nought is the wall's face line, z nought its top"""
    L = [timber((0, .10, -.52), (0, -.40, -.52), .125, .135, (0, 0, 1), c=OAK, ch=.018, seg=3), timber((0, -.40, -.505), (0, -.445, -.485), .110, .085, (0, 0, 1), c=OAK, ch=.022, seg=2)]
    n = 7; T = np.linspace(0, 1, n); P = [V(0, -.075 - .245 * t ** 1.5, -1.00 + .425 * t ** .72) for t in T]
    for i in range(n - 1): D = unit(P[i + 1] - P[i]); L.append(timber(P[i] - D * .012, P[i + 1] + D * .012, .085, .082, V(1, 0, 0), c=OAK, ch=.014, seg=2, caps=i in (0, n - 2)))
    return L + [stud((s * .063, -.02, -.52), (s, 0, 0), .013, .014, '#c9a878') for s in (-1, 1)] + [stud((0, -.115, -.90), (0, -1, 0), .011, .012, '#c9a878')]

def pole():
    return [log((-1, 0, 0), (1, 0, 0), .056, .053, ['#8d7252', '#80664a', '#9a7f5c'], 41, 10, 9, .05, end=ENDW, knots=3)]

def gable(v, rise):
    """as build.py has it, but for its boards: those hang on the roof now"""
    n = (9, 8)[v]; L = []; k = rise / 2
    for i, (a, b) in enumerate(widths(-.88, 1.0, n, 90 + v)):
        x = (a + b) / 2; p = plank((x, (i % 2 - .5) * .022, 0), (x, (i % 2 - .5) * .022, 1), b - a + .02, .045, seg=5); p.p[:, 2] = .10 + p.p[:, 2] * np.maximum((1 - p.p[:, 0]) * k - (.10 if rise == 2 else .08), .01); p.normals(); L.append(p)
    L += ran((-1, 0, .075), (1, 0, .075), .15, .17)
    if rise == 2: L += [timber((-.93, 0, .02), (-.93, 0, 1.93), .14, .17), timber((-.86, 0, .80), (.16, 0, .80), .11, .12)] + pegs([(-.93, .80), (-.93, .075), (.7, .075)], -.088) + pegs([(-.93, .80)], .088)
    else: L += [timber((-.93, 0, .02), (-.93, 0, .93), .14, .17), timber((-.86, 0, .46), (.05, 0, .46), .10, .12)] + pegs([(-.93, .46), (-.93, .075), (.7, .075)], -.088) + pegs([(-.93, .46)], .088)
    D = unit(V(2, 0, -rise)); N = unit(V(rise, 0, 2)); L.append(timber(V(-1, 0, rise) + N * .055 + D * .01, V(1, 0, 0) + N * .055 + D * .10, .20, .215, (0, -1, 0), seg=6))
    return L

for rise, tag in ((2, ''), (1, 'L')):
    pitch(rise, 2)
    B.out('windFoot' + tag, boards(2, True), .03, .5, None); B.out('windUp' + tag, boards(2, False), .03, .5, None); B.out('windTop' + tag, top(2), .03, .5, None)
pitch(1, 1); B.out('windFootS', boards(1, True), .03, .5, None); B.out('windUpS', boards(1, False), .03, .5, None)
B.out('eaveArm', bracket(), .025, .5, None); B.out('eavePole', pole(), .03, .5, None)
B.out('gableA0', gable(0, 2), ground=None); B.out('gableA1', gable(1, 2), ground=None); B.out('gableLA0', gable(0, 1), ground=None)
for rise, tag in ((2, ''), (1, 'L')):
    pitch(rise, 2)
    B.out('plainFoot' + tag, boards(2, True, True), .03, .5, None); B.out('plainUp' + tag, boards(2, False, True), .03, .5, None); B.out('plainTop' + tag, top(2, True), .03, .5, None)
pitch(1, 1); B.out('plainFootS', boards(1, True, True), .03, .5, None); B.out('plainUpS', boards(1, False, True), .03, .5, None)
O.save()

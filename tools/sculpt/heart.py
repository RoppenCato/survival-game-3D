"""blender -b --factory-startup -P tools/sculpt/heart.py -- <work>/heart : the heart of a bear, cut out to be laid on an altar (Norm, 2026-12-29). A man cannot carry a bear; its heart he can.
It lies on the ground, z 0, its middle over 0, on a piece of birch bark: a blunt cone of dark muscle, the furrow with fat across it, the stumps of the great vessels."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ch1kit import *
O = Set(sys.argv[sys.argv.index('--') + 1])
def heart():
    f = Field((-.10, -.08, -.02), (.13, .08, .13), .0042)
    f.chain([(-.060, .004, .040), (-.020, .006, .050), (.030, 0, .056), (.050, 0, .058)], [.017, .040, .046, .040], k=.02)      # the point, the belly, the broad end
    f.ell((.052, .034, .066), (.030, .026, .028), k=.018); f.ell((.056, -.032, .062), (.028, .026, .026), k=.018)               # its two ears
    f.limb((.056, .010, .080), (.094, .020, .112), .0165, .0150, k=.010); f.limb((.060, -.016, .078), (.104, -.030, .090), .0135, .0125, k=.010)
    f.limb((.080, .016, .100), (.112, .025, .127), .0105, .0105, cut=True); f.limb((.088, -.025, .086), (.122, -.035, .094), .0085, .0085, cut=True)      # they are open where the knife went
    q = f.mesh(1500); q.normals(); p = q.p
    n = fbm(p[:, 0] * 30, p[:, 1] * 30, p[:, 2] * 30); c = lerp(hx('#5d1713'), hx('#a4372b'), ss(.28, .70, n)[:, None])
    fat = ss(.011, .003, np.abs(p[:, 0] - .034 + .010 * np.sin(p[:, 1] * 60))) * ss(.35, .55, noise(p[:, 1] * 60 + 3, p[:, 2] * 60)) + ss(.006, .002, np.abs(p[:, 1] - .010 - .10 * (p[:, 0] + .02))) * ss(.034, .0, p[:, 0]) * ss(.05, .07, p[:, 2])
    c = lerp(c, hx('#dcbf93'), np.clip(fat, 0, 1)[:, None] * .85); c = lerp(c, hx('#b9665a'), (ss(.078, .096, p[:, 0]) * .8)[:, None]); q.c = np.clip(c, 0, 1)
    U, V_ = np.linspace(-1, 1, 11), np.linspace(-1, 1, 8); g = np.array([[V(u * .135 + .012, v * .085, .004 + .030 * abs(u) ** 3 + .006 * math.sin(u * 5 + v)) for v in V_] for u in U]); C = np.zeros((11, 8, 3)); C[:] = hx('#b98f63')
    for i in range(11): C[i] = C[i] * (1 + .10 * math.sin(i * 2.1)) if i % 3 else hx('#8d6540')
    return join([q, sheet(g, np.clip(C, 0, 1), .0035)])
s = heart(); s.w[:] = 0; O.put('bearHeart', s, 420, k=.6, ground=0.0)
O.save()

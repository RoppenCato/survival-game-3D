"""blender -b --factory-startup -P tools/sculpt/troll_tooth.py -- <work>/tooth [picture.png] : a troll's tooth as it lies on the ground (Stan, 2026-12-29): a tusk as long as a hand, bent, worn at its point, yellow where it stood in the jaw,
with the broken root still on it. z 0 is the ground, its middle over 0. With a second name also the picture for the bag (then tools/art/worn.py's `picture` and tools/ui/lit.py)."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ch1kit import *
A = sys.argv[sys.argv.index('--') + 1:]; O = Set(A[0])
def tooth(n_=1400):
    f = Field((-.12, -.09, -.02), (.12, .10, .07), .0022)
    T = np.linspace(0, 1, 34); g = -1.05 + 1.95 * T ** 1.15      # along a bow, thick for half of it and then to a blunt point
    P = [V(.098 * math.sin(a) - .004, .105 - .150 * math.cos(a), .022 - .010 * t ** 3) for a, t in zip(g, T)]; r = [.0178 + .0035 * math.sin(t * 3.4) if t < .45 else lerp(.0212, .0042, ((t - .45) / .55) ** 1.25) for t in T]
    f.chain(P, r, k=.004); e = P[0] - P[1]; e /= np.linalg.norm(e)
    f.ell(P[0] + e * .012, (.013, .012, .012), k=.005, cut=True)      # hollow where the nerve went in
    q = f.mesh(n_); q.normals(); p = q.p; M = np.array(P); d = np.linalg.norm(p[:, None] - M[None], axis=2); w = np.exp(-(d / .010) ** 2) + 1e-9; u = (w * T).sum(1) / w.sum(1)      # how far along it
    n = fbm(p[:, 0] * 70, p[:, 1] * 70, p[:, 2] * 70)
    c = lerp(hx('#80603a'), hx('#dccb9a'), ss(.16, .46, u + (n - .5) * .16)[:, None]); c = lerp(c, hx('#efe6c8'), (ss(.70, .97, u) * .8)[:, None]); c = lerp(c, hx('#4e3822'), (np.exp(-((u - .27 - .05 * (n - .5)) / .022) ** 2) * .75)[:, None])
    c = lerp(c, hx('#33251a'), (ss(.045, .0, u) * .9)[:, None]); q.c = np.clip(c * (.93 + .14 * n[:, None]), 0, 1); return q
s = tooth(); s.w[:] = 0; O.put('trollTooth', s, 260, k=.6, ground=0.0); O.save()
if len(A) > 1:
    [bpy.data.objects.remove(o) for o in list(bpy.data.objects)]; s = tooth(14000); ao(s, None, .6, 0.0)      # Blender's own cube and lamp first out of the way
    me = bpy.data.meshes.new('t'); me.from_pydata([tuple(v) for v in s.p], [], [tuple(int(i) for i in t) for t in s.f]); at = me.color_attributes.new('c', 'FLOAT_COLOR', 'POINT')
    lin = np.where(s.c <= .04045, s.c / 12.92, ((s.c + .055) / 1.055) ** 2.4); at.data.foreach_set('color', np.c_[lin, np.ones(len(lin))].ravel()); [setattr(t, 'use_smooth', True) for t in me.polygons]
    o = bpy.data.objects.new('t', me); bpy.context.collection.objects.link(o); m = bpy.data.materials.new('m'); m.use_nodes = True; N = m.node_tree; a = N.nodes.new('ShaderNodeVertexColor'); a.layer_name = 'c'
    N.links.new(a.outputs[0], N.nodes['Principled BSDF'].inputs['Base Color']); N.nodes['Principled BSDF'].inputs['Roughness'].default_value = .55; me.materials.append(m)
    for at_, e, size, col in (((-.3, -.35, .6), 5.5, .3, (1, .93, .82)), ((.5, .3, .25), 1.6, .5, (.7, .82, 1))):
        l = bpy.data.lights.new('l', 'AREA'); l.energy = e * 1.5; l.size = size; l.color = col; b = bpy.data.objects.new('l', l); b.location = at_; b.rotation_euler = (-Vector(at_)).to_track_quat('-Z', 'Y').to_euler(); bpy.context.collection.objects.link(b)
    k = bpy.data.cameras.new('k'); k.type = 'ORTHO'; k.ortho_scale = .23; c = bpy.data.objects.new('k', k); v = Vector((-.05, -.28, .55)); c.location = v; c.rotation_euler = (-v).to_track_quat('-Z', 'Y').to_euler(); bpy.context.collection.objects.link(c)
    R = bpy.context.scene; R.camera = c; R.render.engine = 'CYCLES'; R.cycles.samples = 48; R.render.film_transparent = True; R.render.image_settings.color_mode = 'RGBA'; R.render.resolution_x = R.render.resolution_y = 640; R.view_settings.view_transform = 'Standard'; R.render.filepath = os.path.abspath(A[1]); bpy.ops.render.render(write_still=True)

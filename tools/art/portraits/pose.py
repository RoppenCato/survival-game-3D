"""A villager's portrait, first half: the figure of the game, posed, turned and lit, laid out as flat maps which paint.py draws over.
  blender -b --factory-startup -P tools/art/portraits/pose.py -- <jobs.json>
A job: {name, glb (people; every job of a file the same), wear [meshes], tint {mesh: rrggbb}, out (folder), and how he is held: turn (the chest, degrees, + to the picture's right), look (the head on top of it), nod (+ down), tilt (+ the crown to the
picture's right), lean, arms (a clip of the game's and its frame), size, high (metres the picture holds), side, up (metres the eye is moved from where the head is well framed), light [azimuth, height]; face {smile, brow [inner, outer], lid}, woman, sink (metres the head comes down on the shoulders), age (0 a girl, 1 old: which lines the pen draws), pen}
Maps, all in <out>/<name>.npz (half floats, the top row first): col (the colour, its dye on it), nor (the normal as the eye sees it), lit (the sun and its shadows), ao (how open it lies), id (mesh, loose piece, depth)."""
import bpy, json, math, os, sys
import numpy as np
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree
J = json.load(open(sys.argv[sys.argv.index('--') + 1]))
GLB = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../../game/models/%s.glb' % J[0].get('glb', 'people'))
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=os.path.abspath(GLB)); S = bpy.context.scene
arm = next(o for o in bpy.data.objects if o.type == 'ARMATURE'); MX = 'mixamorig:'
S.render.engine = 'CYCLES'; S.cycles.device = 'CPU'; S.render.threads_mode = 'FIXED'; S.render.threads = 8; S.render.film_transparent = True; S.view_settings.view_transform = 'Raw'
S.render.image_settings.file_format = 'OPEN_EXR'; S.render.image_settings.color_depth = '16'; S.render.image_settings.color_mode = 'RGBA'; S.cycles.use_denoising = False; S.cycles.max_bounces = 0; S.render.use_persistent_data = True      # the figure is built once for its five maps
W = bpy.data.worlds.new('w'); S.world = W
cam = bpy.data.objects.new('cam', bpy.data.cameras.new('cam')); S.collection.objects.link(cam); S.camera = cam
sun = bpy.data.objects.new('sun', bpy.data.lights.new('sun', 'SUN')); sun.data.angle = .02; sun.data.energy = math.pi; S.collection.objects.link(sun)

def lin(h): return [((int(h[i:i + 2], 16) / 255 + .055) / 1.055) ** 2.4 if int(h[i:i + 2], 16) > 10 else int(h[i:i + 2], 16) / 255 / 12.92 for i in (0, 2, 4)]
def folds(T, cloth):
    """what a woollen coat does over a body: long soft ridges that hang from the shoulders, as a bump"""
    N = T.nodes.new; L = T.links.new; a = N('ShaderNodeAttribute'); a.attribute_name = 'rest'; m = N('ShaderNodeMapping'); L(a.outputs['Vector'], m.inputs[0]); m.inputs['Scale'].default_value = (1, .11, 1); H = None
    for scale, much, wide in ((6.5, 1., .17), (13., .22, .16)):      # where the noise passes its middle runs the crest of a fold, falling off to both sides
        t = N('ShaderNodeTexNoise'); t.inputs['Scale'].default_value = scale; t.inputs['Detail'].default_value = 0; t.inputs['Distortion'].default_value = .25; L(m.outputs[0], t.inputs['Vector'])
        d = N('ShaderNodeMath'); d.operation = 'COMPARE'; r = N('ShaderNodeMapRange'); r.interpolation_type = 'SMOOTHERSTEP'; q = N('ShaderNodeMath'); q.operation = 'SUBTRACT'; q.inputs[1].default_value = .5; L(t.outputs[0], q.inputs[0]); u = N('ShaderNodeMath'); u.operation = 'ABSOLUTE'; L(q.outputs[0], u.inputs[0]); T.nodes.remove(d)
        L(u.outputs[0], r.inputs[0]); r.inputs[1].default_value = 0; r.inputs[2].default_value = wide; r.inputs[3].default_value = much; r.inputs[4].default_value = 0; k = N('ShaderNodeMath'); k.operation = 'ADD'; L(r.outputs[0], k.inputs[0])
        if H: L(H.outputs[0], k.inputs[1])
        else: k.inputs[1].default_value = 0
        H = k
    b = N('ShaderNodeBump'); b.inputs['Strength'].default_value = 1.; b.inputs['Distance'].default_value = .017 * cloth; L(H.outputs[0], b.inputs['Height']); return b
def material(kind, tint=None, n=0, cloth=0.):
    m = bpy.data.materials.new(kind); m.use_nodes = True; T = m.node_tree; T.nodes.clear(); N = T.nodes.new; L = T.links.new; out = N('ShaderNodeOutputMaterial')
    if kind == 'lit': b = N('ShaderNodeBsdfDiffuse'); b.inputs[0].default_value = (1, 1, 1, 1); L(b.outputs[0], out.inputs[0])
    if kind == 'lit' and cloth: L(folds(T, cloth).outputs[0], b.inputs['Normal'])
    if kind == 'lit': return m
    e = N('ShaderNodeEmission'); L(e.outputs[0], out.inputs[0])
    if kind == 'col':
        a = N('ShaderNodeVertexColor'); a.layer_name = 'Color'; v = N('ShaderNodeVectorMath'); v.operation = 'MULTIPLY'; L(a.outputs[0], v.inputs[0]); v.inputs[1].default_value = tint; L(v.outputs[0], e.inputs[0])
    if kind == 'nor':
        g = N('ShaderNodeNewGeometry'); t = N('ShaderNodeVectorTransform'); t.vector_type = 'NORMAL'; t.convert_from = 'WORLD'; t.convert_to = 'CAMERA'; L((folds(T, cloth) if cloth else g).outputs['Normal'], t.inputs[0]); v = N('ShaderNodeVectorMath'); v.operation = 'MULTIPLY_ADD'; L(t.outputs[0], v.inputs[0]); v.inputs[1].default_value = (.5, .5, -.5); v.inputs[2].default_value = (.5, .5, .5); L(v.outputs[0], e.inputs[0])
    if kind == 'ao': a = N('ShaderNodeAmbientOcclusion'); a.samples = 8; a.inputs['Distance'].default_value = .10; L(a.outputs['AO'], e.inputs[0])
    if kind == 'id':
        g = N('ShaderNodeNewGeometry'); c = N('ShaderNodeCombineXYZ'); c.inputs[0].default_value = n; L(g.outputs['Random Per Island'], c.inputs[1]); d = N('ShaderNodeCameraData'); L(d.outputs['View Z Depth'], c.inputs[2]); L(c.outputs[0], e.inputs[0])
    return m

# ---------------------------------------------------------------- the face: its own measure is that of tools/sculpt/people_faces.py (cm, the chin at 0, the crown at 27, x to his left, y backwards)
def ss(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
SIZE = [.0101, 0.]      # a woman's head is smaller, and lower from the nose down (FEM in people.py: size, squash)
def low(z): return SIZE[1] * ss(12, 0, z) * ss(-26, -4, z)
def own(co):
    z = z0 = (co[:, 1] - 1.5735) / SIZE[0]
    for _ in range(12): z = z0 - low(z)
    return np.stack([co[:, 0] / SIZE[0], (-co[:, 2] - .012) / SIZE[0], z], 1)
def laid(p): return np.stack([p[:, 0] * SIZE[0], (p[:, 2] + low(p[:, 2])) * SIZE[0] + 1.5735, -(p[:, 1] * SIZE[0] + .012)], 1)
def pieces(me):
    n = len(me.vertices); up = np.arange(n); e = np.empty(len(me.edges) * 2, np.int32); me.edges.foreach_get('vertices', e); e = e.reshape(-1, 2)
    while True:
        m = np.minimum(up[e[:, 0]], up[e[:, 1]]); q = up.copy(); np.minimum.at(q, e[:, 0], m); np.minimum.at(q, e[:, 1], m); q = q[q]
        if (q == up).all(): return up
        up = q
def moved(p, x, still=False):
    """what his face does: smile, brows (inner, outer; + up), lid (+ wide open)"""
    X, Y, Z = np.abs(p[:, 0]), p[:, 1], p[:, 2]; sg = np.sign(p[:, 0]); fr = ss(-3, -6.5, Y) * ~np.broadcast_to(still, X.shape); g = lambda cx, cz, a, b: np.exp(-((X - cx) / a) ** 2 - ((Z - cz) / b) ** 2) * fr; d = np.zeros_like(p); s_ = x.get('smile', 0)
    c = g(2.9, 6.2, 1.5, 1.5); d[:, 2] += .50 * s_ * c; d[:, 0] += sg * .22 * s_ * c; d[:, 1] += .18 * max(0, s_) * c; c = g(4.6, 9.4, 2.0, 1.6); d[:, 1] -= .15 * max(0, s_) * c; d[:, 2] += .12 * max(0, s_) * c
    b = ss(13.9, 14.7, Z); i_, o_ = x.get('brow', [0, 0]); fem = SIZE[1] > 0; i_ += .30 * fem; d[:, 2] += b * (i_ * g(1.5, 15.2, 1.7, 2.0) + o_ * g(5.2, 15.0, 2.0, 2.0)); d[:, 2] += (x.get('lid', 0) + (1.0 if fem else .55)) * .45 * g(3.7, 13.65, 1.9, .42)
    if fem: c = ss(12.5, 3.5, Z) * ss(-7, -2, Z) * ss(5, 0, Y) * ~np.broadcast_to(still, X.shape); d[:, 0] -= p[:, 0] * .105 * c; d[:, 2] -= 1.1 * ss(8.4, 1.5, Z) * ss(-7, -2, Z) * ss(3, -3, Y); d[:, 1] -= .25 * ss(4.5, 2, Z) * ss(-3, 0, Z) * ss(-3, -6, Y)      # the game's heads are made short below, to look sweet from afar; near, she needs her chin
    return p + d
def express(o, x):
    me = o.data; v = np.empty(len(me.vertices) * 3, np.float32)
    if 'was' not in me.attributes: me.vertices.foreach_get('co', v); r = me.attributes.new('was', 'FLOAT_VECTOR', 'POINT'); r.data.foreach_set('vector', v)
    me.attributes['was'].data.foreach_get('vector', v); p = own(v.reshape(-1, 3).astype(np.float64)); up = pieces(me); still = np.zeros(len(p), bool)
    for i in np.unique(up):      # the eyes themselves stay
        q = p[up == i]
        if len(q) > 8 and np.hypot(abs(q[:, 0].mean()) - 3.6, q[:, 2].mean() - 13.05) < 1.0 and np.ptp(q[:, 0]) < 4.6 and np.ptp(q[:, 2]) < 4.6: still |= up == i
    me.vertices.foreach_set('co', laid(moved(p, x, still)).astype(np.float32).ravel()); me.update()
def marks(age, more=1., smile=0.):
    """what the pen puts into a face: [points, width, how black]"""
    L = []; A = lambda a: float(ss(a, a + .5, np.array(age)))
    for q in (-1, 1):
        f = lambda *P: [(q * x, y, z) for x, y, z in P]
        L += [[f((2.0, -9.3, 14.0), (3.6, -9.7, 14.42), (5.0, -9.0, 14.1), (5.9, -8.2, 13.3)), .8, .60], [f((2.05, -10.3, 10.1), (2.35, -10.2, 9.4), (1.75, -10.7, 8.7)), .9, .62], [f((2.6, -9.6, 6.25), (3.15, -9.1, 5.85 + .85 * smile)), 1.0, .62]]
        if age > .15: L += [[f((2.3, -10.0, 9.5), (3.3, -9.4, 8.0), (4.1, -8.6, 6.3), (4.2, -8.3, 5.2)), 1.0, .25 + .5 * A(.15)]]
        if age > .3: L += [[f((2.5, -9.5, 11.7), (3.8, -9.7, 11.2), (5.3, -8.7, 11.7)), .8, .22 + .45 * A(.3)], [f((6.2, -7.5, 13.0), (7.0, -6.2, 13.4), (7.7, -5.0, 14.0)), .7, .7 * A(.25)], [f((6.2, -7.4, 12.6), (7.2, -6.0, 12.5), (7.9, -4.7, 12.7)), .7, .7 * A(.25)]]
        if age > .6: L += [[f((6.0, -7.4, 12.1), (6.9, -6.4, 11.5), (7.5, -5.3, 11.2)), .7, .6 * A(.4)], [f((6.6, -5.6, 9.6), (6.0, -6.2, 7.9), (5.3, -6.6, 6.2)), .8, .5 * A(.6)], [f((.75, -9.8, 14.6), (.62, -9.9, 16.1)), .8, .6 * A(.5)], [f((1.2, -9.2, 4.2), (3.2, -8.0, 3.7)), .7, .4 * A(.7)]]
    if age > .45: L += [[[(x, -9.4 + .06 * x * x, z + .18 * np.sin(x * 1.3 + z)) for x in np.linspace(-w, w * .9, 9)], .75, .62 * A(.35)] for z, w in ((17.2, 3.6), (18.6, 4.4), (19.9, 3.2))[:2 + (age > .8)]]
    L += [[[(-2.6, -9.7, 6.2 + .3 * smile), (-1.2, -10.4, 6.05), (0, -10.7, 6.0), (1.2, -10.4, 6.05), (2.6, -9.7, 6.2 + .3 * smile)], .8, .55]]
    L += [[[(-1.2, -10.2, 4.75), (0, -10.5, 4.5), (1.2, -10.2, 4.75)], .8, .45]]
    if SIZE[1]: L = [[[(x * (.86 if z < 8 else 1), y, z) for x, y, z in P], w, k] for P, w, k in L]      # her mouth is narrower
    return [[P, w * more, min(1., k * more)] for P, w, k in L if k > .02]

def creases(seed):
    """the lines a pen puts on a coat: from the armpit over the breast, round the arm, down from the collar: [points (x, height, metres, as the figure stands in its file)], width, how black"""
    R = np.random.RandomState(seed); L = []
    for s in (-1, 1):
        for P, wide, k in (([(.168, 1.325), (.140, 1.365), (.112, 1.392)], 1.0, .62), ([(.160, 1.295), (.125, 1.318), (.092, 1.322)], .9, .52), ([(.152, 1.262), (.120, 1.262), (.096, 1.250)], .8, .42), ([(.190, 1.340), (.212, 1.385), (.222, 1.430)], 1.0, .58), ([(.228, 1.335), (.252, 1.372), (.262, 1.405)], .9, .5), ([(.290, 1.340), (.312, 1.385), (.318, 1.425)], .9, .5), ([(.345, 1.335), (.362, 1.375), (.366, 1.41)], .8, .42), ([(.074, 1.438), (.082, 1.395), (.080, 1.350)], .8, .45), ([(.045, 1.300), (.050, 1.245), (.046, 1.180)], .8, .36)):
            if R.rand() < .82: j = R.normal(0, .007, 2); L.append([[(s * (x + j[0]), y + j[1] + R.normal(0, .004)) for x, y in P], wide * R.uniform(.85, 1.2), k])
    return L
def turn(bone, yaw=0., nod=0., tilt=0.):
    """a joint turned in the figure's own measure: yaw to its left, nod forward, tilt the crown to its left (degrees); the figure looks along -y, z is up"""
    b = arm.pose.bones.get(MX + bone)
    if not b: return
    M = arm.matrix_world @ b.matrix; p = M.to_translation(); R = Matrix.Rotation(math.radians(yaw), 4, 'Z') @ Matrix.Rotation(math.radians(nod), 4, 'X') @ Matrix.Rotation(math.radians(tilt), 4, 'Y')
    b.matrix = arm.matrix_world.inverted() @ Matrix.Translation(p) @ R @ Matrix.Translation(-p) @ M; bpy.context.view_layer.update()

meshes = {o.name: o for o in bpy.data.objects if o.type == 'MESH'}
CLOTH = {'tunicA': 1., 'tunicB': 1., 'dress': .6, 'dress_shift': 1., 'robe': 1., 'robe_shift': .8, 'cloak': .9, 'apronF': .5}      # how deep it folds
for n, o in meshes.items():
    r = o.data.attributes.new('rest', 'FLOAT_VECTOR', 'POINT'); v = np.empty(len(o.data.vertices) * 3, np.float32); o.data.vertices.foreach_get('co', v); r.data.foreach_set('vector', v)
# her straps go with the shirt they lie on, or they stand off her shoulders
def lie(n, on, above=1.36):
    a, b = meshes[n], meshes[on]; T = KDTree(len(b.data.vertices)); [T.insert(v.co, v.index) for v in b.data.vertices]; T.balance(); names = {g.index: g.name for g in b.vertex_groups}
    for v in a.data.vertices:
        if v.co.y < above: continue
        i = T.find(v.co)[1]; [g.remove([v.index]) for g in a.vertex_groups]
        for q in b.data.vertices[i].groups: (a.vertex_groups.get(names[q.group]) or a.vertex_groups.new(name=names[q.group])).add([v.index], q.weight, 'REPLACE')
if 'dress' in meshes: lie('dress_trim', 'dress_shift'); lie('apronF_trim', 'dress_shift', 1.0); lie('apron', 'tunicA', 1.0); lie('apron_trim', 'tunicA', 1.0)
for j in J:
    face = next((n for n in j['wear'] if n.startswith('head') and 'hair' not in n), j['wear'][0]); own_head = face.startswith('head'); SIZE[:] = [.0098, 1.] if j.get('woman') else [.0101, 0.]      # Arnor is one piece, his head of another make
    if own_head: express(meshes[face], j.get('face', {}))
    w, h = j.get('size', [1440, 1728]); S.render.resolution_x, S.render.resolution_y = w, h; S.render.resolution_percentage = 100
    for o in meshes.values(): o.hide_render = o.name not in j['wear']; o.hide_viewport = o.hide_render
    act = bpy.data.actions[j.get('arms', ['idle', 0])[0]]; arm.animation_data_create(); arm.animation_data.action = act
    if hasattr(act, 'slots') and len(act.slots): arm.animation_data.action_slot = act.slots[0]
    S.frame_set(int(j.get('arms', ['idle', 0])[1])); bpy.context.view_layer.update(); keep = {b.name: b.matrix_basis.copy() for b in arm.pose.bones}; arm.animation_data.action = None
    for b in arm.pose.bones: b.matrix_basis = keep[b.name]
    bpy.context.view_layer.update()
    # the clip's own turn taken away, so that the numbers are what is seen
    def ahead(n): v = (arm.matrix_world @ arm.pose.bones[MX + n].matrix).to_3x3() @ (arm.matrix_world @ arm.data.bones[MX + n].matrix_local).to_3x3().inverted() @ Vector((0, -1, 0)); return v
    for n, y, nod, tilt in (('Spine2', 0, j.get('lean', 0), j.get('sag', 0)), ('Neck', j.get('look', 0) * .45, j.get('nod', 0) * .4, -j.get('tilt', 0) * .4), ('Head', j.get('look', 0), j.get('nod', 0), -j.get('tilt', 0))):
        v = ahead(n); a = math.degrees(math.atan2(v.x, -v.y)); p = math.degrees(math.asin(max(-1, min(1, -v.z)))); turn(n, y - a, 0, 0); turn(n, 0, nod - p, 0); turn(n, 0, 0, tilt)
    b = arm.pose.bones[MX + 'Neck']; b.matrix = Matrix.Translation(arm.matrix_world.to_3x3().inverted() @ Vector((0, 0, -j.get('sink', 0)))) @ b.matrix; bpy.context.view_layer.update()      # a long throat drawn shorter
    for n, yaw, nod, tilt in j.get('bones', []): turn(n, yaw, nod, tilt)
    head = (arm.matrix_world @ arm.pose.bones[MX + 'Head'].matrix).to_translation(); a = math.radians(j.get('turn', 30)); D = 2.6; high = j.get('high', .60)
    # the eye goes round him: + turn shows him looking to the picture's right
    # the talk board shows x 38 to 385 of 480, the book's page y 35 to 408 of 576 (hud.gd, book.gd): the crown stands at 44, the middle of the head at 214
    right = Vector((math.cos(a), -math.sin(a), 0)); bpy.context.view_layer.update(); dg = bpy.context.evaluated_depsgraph_get(); q = []; top = -9
    for n in j['wear']:
        if not (n.startswith('head') or n == face) or n not in meshes: continue
        o = meshes[n].evaluated_get(dg); v = np.empty(len(o.data.vertices) * 3, np.float32); o.data.vertices.foreach_get('co', v); v = v.reshape(-1, 3) @ np.array(o.matrix_world.to_3x3()).T + np.array(o.matrix_world.translation); top = max(top, v[:, 2].max())
        if n == face: v = v[v[:, 2] > head.z + .03]; q = v @ np.array(right)
    x = (q.min() + q.max()) / 2 - head @ right; mid = head + right * (x + (.5 - 214 / 480) * high * w / h + j.get('side', 0)); mid.z = top - (.5 - 44 / 576) * high + j.get('up', 0); eye = mid + Vector((-math.sin(a) * D, -math.cos(a) * D, j.get('eye', .03)))
    cam.location = eye; cam.rotation_euler = (mid - eye).to_track_quat('-Z', 'Y').to_euler(); cam.data.sensor_fit = 'VERTICAL'; cam.data.sensor_height = 24; cam.data.lens = 24 * D / high
    az, el = [math.radians(q) for q in j.get('light', [-30, 25] if j.get('woman') else [-24, 36])]; back = (eye - mid).normalized(); up = Vector((0, 0, 1)); rt = up.cross(back).normalized(); d = back * math.cos(el) * math.cos(az) + rt * math.cos(el) * math.sin(az) + up * math.sin(el)
    sun.rotation_euler = d.to_track_quat('Z', 'Y').to_euler()
    for i, n in enumerate(j['wear']):
        o = meshes.get(n)
        if not o: continue
        for m in [m for m in o.modifiers if m.type in ('SUBSURF', 'SMOOTH')]: o.modifiers.remove(m)
        q = o.modifiers.new('fine', 'SUBSURF'); q.render_levels = q.levels = j.get('fine', 1) + (1 if 'hair' in n else 0); q.boundary_smooth = 'PRESERVE_CORNERS'
        if n == face and own_head and MX + 'Neck' in o.vertex_groups: q = o.modifiers.new('throat', 'SMOOTH'); q.vertex_group = MX + 'Neck'; q.factor = .6; q.iterations = 24
    maps = {}
    for kind, spp in (('col', 4), ('nor', 4), ('lit', 8), ('ao', 4), ('id', 1)):
        for i, n in enumerate(j['wear']):
            o = meshes.get(n)
            if o: o.data.materials.clear(); o.data.materials.append(material(kind, lin(j['tint'].get(n, 'ffffff')), i + 1, CLOTH.get(n, 0.)))
        sun.hide_render = kind != 'lit'; S.cycles.samples = spp; S.cycles.pixel_filter_type = 'BOX' if kind == 'id' else 'BLACKMAN_HARRIS'; S.cycles.filter_width = .01 if kind == 'id' else 1.5
        f = '%s/%s_%s.exr' % (j['out'], j['name'], kind); S.render.filepath = f; bpy.ops.render.render(write_still=True)
        im = bpy.data.images.load(f); im.colorspace_settings.name = 'Non-Color'; a = np.empty(w * h * 4, np.float32); im.pixels.foreach_get(a); maps[kind] = a.reshape(h, w, 4)[::-1].astype(np.float32 if kind == 'id' else np.float16); bpy.data.images.remove(im); os.remove(f)
    # the pen's marks: laid on the skin, carried by the head to where they are in the picture (x, y, how far off)
    me = meshes[face].data; T = BVHTree.FromPolygons([v.co[:] for v in me.vertices], [p.vertices[:] for p in me.polygons]); B = arm.pose.bones[MX + 'Head']; M = arm.matrix_world @ B.matrix @ arm.data.bones[MX + 'Head'].matrix_local.inverted(); V_ = cam.matrix_world.inverted(); pen = []
    for P, wide, k in (marks(j.get('age', 0), j.get('pen', 1.), j.get('face', {}).get('smile', 0)) if own_head else []) + [[q[0], q[1], q[2]] for q in j.get('marks', [])]:
        P = np.array(P, float); t = np.linspace(0, len(P) - 1, 24); P = np.stack([np.interp(t, np.arange(len(P)), P[:, i]) for i in range(3)], 1); P = sum(np.pad(P, ((2, 2), (0, 0)), mode='edge')[i:i + 24] * f for i, f in enumerate((.1, .2, .4, .2, .1)))
        for i, q in enumerate(laid(moved(P, j.get('face', {})))): c = V_ @ (M @ (T.find_nearest(Vector(q))[0])); f = cam.data.lens / 24 * h / -c.z; pen.append((w / 2 + c.x * f, h / 2 - c.y * f, -c.z, wide * (.25 + math.sin(math.pi * i / 23) ** .7), k, len(pen) // 24))
    # the creases: found on the coat from in front, carried by the bones that carry the cloth there
    wear = [n for n in j['wear'] if n in meshes and n.startswith(('tunic', 'dress_shift', 'robe', 'body'))]
    for n in wear[:1]:
        me = meshes[n].data; T = BVHTree.FromPolygons([v.co[:] for v in me.vertices], [p.vertices[:] for p in me.polygons]); names = {g.index: g.name for g in meshes[n].vertex_groups}; bone = {b.name: arm.matrix_world @ b.matrix @ arm.data.bones[b.name].matrix_local.inverted() for b in arm.pose.bones}
        for P, wide, k in creases(sum(map(ord, j['name']))):
            P = np.array(P, float); t = np.linspace(0, 2, 24); P = np.stack([np.interp(t, np.arange(3), P[:, i]) for i in (0, 1)], 1); P = sum(np.pad(P, ((3, 3), (0, 0)), mode='edge')[i:i + 24] * f for i, f in enumerate((.1, .15, .15, .2, .15, .15, .1))); q = []
            for i, (x, y) in enumerate(P):
                h_, _, f_, _ = T.ray_cast(Vector((x, y, 1)), Vector((0, 0, -1)))
                if h_ is None: break
                v = min((me.vertices[u] for u in me.polygons[f_].vertices), key=lambda v: (v.co - h_).length); g_ = [(names[g.group], g.weight) for g in v.groups if names[g.group] in bone]; w_ = sum(b for _, b in g_) or 1; c = V_ @ sum(((bone[m_] @ h_) * (b / w_) for m_, b in g_), Vector()); f = cam.data.lens / 24 * h / -c.z
                q.append((w / 2 + c.x * f, h / 2 - c.y * f, -c.z, wide * (.15 + 1.1 * math.sin(math.pi * min(1, .25 + i / 23 * .75))), k, 1000 + j['wear'].index(n)))
            if len(q) == 24: pen += q
    c = V_ @ (M @ Vector(laid(moved(np.array([[0, -11.6, 9.0]]), j.get('face', {})))[0])); f = cam.data.lens / 24 * h / -c.z      # where her nose is, and how many points a centimetre takes there
    np.savez(j['out'] + '/' + j['name'] + '.npz', wear=np.array(j['wear']), pen=np.array(pen, np.float32), nose=np.array([w / 2 + c.x * f, h / 2 - c.y * f, .01 * f]), **maps)
    print('POSED', j['name'], flush=True)

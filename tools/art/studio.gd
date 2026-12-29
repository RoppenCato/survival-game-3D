extends SceneTree
## Murray, AD's studio: any .glb figure (or thing) in the game's own light, shaders and ink line, as sheets of pictures. Run through tools/art/sheet.py.
##   godot --path game --script C:/.../tools/art/studio.gd -- jobs=C:/jobs.json
## A job: {glb, out, views: ["side", "eye", ...], cell: [w, h], clip: "run", n: 10 (pictures along its time) or at: [seconds, ...],
##   wear: [mesh names; all when left out], tint: {mesh: "#rrggbb"}, hold: {"R" or "L": [a piece's name or its .glb, x, y, z, rx, ry, rz in degrees]} (in the fist as fig.gd holds it), hour: 11, high: metres the picture holds,
##   mid: height it looks at, label: text, lines: 1 (a mark on the ground each half metre), rest: 1 (the pose it is bound in), go: metres a second it walks over the ground}
## Or many pieces set out as they will stand in the world: see scene_job.
## Views: front, side, back, left, three (from before, aside), eye (the game's: behind and above, 5.6 m), and "yaw,pitch,distance,fov" by hand.

const VIEWS := {"front": [0.0, 0.05], "side": [-PI / 2, 0.05], "left": [PI / 2, 0.05], "back": [PI, 0.05], "three": [-0.75, 0.12], "threeback": [2.4, 0.18], "top": [0.0, 1.35], "low": [-0.9, -0.05]}

## Where a thing lies in the fist: the numbers of game/src/fig.gd, _hands.
const GRIP := {"R": ["RightHand", Vector3(-0.836, 1.386, -0.008), Vector3(-0.940, 0, -0.340), Vector3(-0.340, 0, 0.940)], "L": ["LeftHand", Vector3(0.836, 1.386, -0.008), Vector3(1, 0, 0), Vector3(0, 0, 1)]}

var vp := SubViewport.new()
var cam := Camera3D.new()
var sky: Node3D
var ink: Ink
var ground := MeshInstance3D.new()
var stand := Node3D.new()
var mat_cache := {}
var figs := {}
var tag := Label.new()
var shapes := {}
var info: Dictionary

func _initialize() -> void:
	go.call_deferred()

func arg(k: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(k + "="): return a.substr(k.length() + 1)
	return ""

func go() -> void:
	info = Data.info("info.json")
	var noise := Data.picture("tex_noise.bin", 256, 256, Image.FORMAT_RGBA8)
	var sheets := Data.sheets("tex_sheets.bin", 1024, 7)
	RenderingServer.global_shader_parameter_set("uN", noise)
	RenderingServer.global_shader_parameter_set("uSh", sheets)
	root.add_child(vp)
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.own_world_3d = true
	vp.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	sky = load("res://src/sky.gd").new()
	vp.add_child(sky)
	sky.start(info)
	sky.pace = 0.0
	ink = Ink.new()
	ink.noise = noise
	var comp := Compositor.new()
	comp.compositor_effects = [ink]
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.5, 0.62, 0.74)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var we := WorldEnvironment.new()
	we.environment = env
	we.compositor = comp
	vp.add_child(we)
	cam.near = 0.12
	cam.far = 2600.0
	vp.add_child(cam)
	cam.make_current()
	vp.add_child(stand)
	_floor()
	tag.position = Vector2(8, 4)
	tag.add_theme_font_size_override("font_size", 20)
	tag.add_theme_color_override("font_color", Color.BLACK)
	tag.add_theme_color_override("font_outline_color", Color(1, 1, 1, 0.8))
	tag.add_theme_constant_override("outline_size", 6)
	vp.add_child(tag)
	var jobs: Array = JSON.parse_string(FileAccess.get_file_as_string(arg("jobs")))
	for j: Dictionary in jobs:
		share = j.get("share", {})
		if j.has("scene"): await scene_job(j)
		elif j.has("pieces"): await pieces_job(j)
		else: await one_job(j)
	quit()

## Flat ground in the meadow's colour, with a mark each half metre so that a foot that slides is seen.
func _floor() -> void:
	var p := PlaneMesh.new()
	p.size = Vector2(60, 60)
	ground.mesh = p
	var s := Shader.new()
	s.code = """shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
#include "res://shaders/common.gdshaderinc"
uniform float lines = 1.; uniform float slip = 0.; varying vec3 vW;
void vertex(){ vW=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){ vec2 q=vW.xz+vec2(0.,slip); float g=texture(uN,q*.21).r; vec3 c=lin(mix(vec3(.50,.60,.30),vec3(.60,.68,.36),g)); vec2 f=abs(fract(q*2.+.5)-.5)*.5; float l=max(1.-smoothstep(.004,.010,f.x),1.-smoothstep(.004,.010,f.y)); c=mix(c,c*.72,l*lines); ALBEDO=c; EMISSION=skyLight(c,vec3(0.,1.,0.))*1.1; ROUGHNESS=1.; }
void light(){ DIFFUSE_LIGHT+=sunAt(vW.xz)*ATTENUATION/PI*toon(dot(NORMAL,LIGHT)); }"""
	var m := ShaderMaterial.new()
	m.shader = s
	ground.material_override = m
	vp.add_child(ground)

func paint(tint: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/fig.gdshader")
	return m

## The glb's meshes as the game's shader wants them: the painted colour in CUSTOM0, as it is seen (sRGB).
func recolour(mi: MeshInstance3D, tint: Color) -> void:
	var a := mi.mesh.surface_get_arrays(0)
	var col: PackedColorArray = a[Mesh.ARRAY_COLOR] if a[Mesh.ARRAY_COLOR] else PackedColorArray()
	var n: int = a[Mesh.ARRAY_VERTEX].size()
	var c := PackedByteArray()
	c.resize(n * 4)
	c.fill(200)
	var tl := tint.srgb_to_linear()
	for i in col.size():
		var q := (col[i] * tl).linear_to_srgb()
		c[i * 4] = clampi(int(q.r * 255.0 + 0.5), 0, 255)
		c[i * 4 + 1] = clampi(int(q.g * 255.0 + 0.5), 0, 255)
		c[i * 4 + 2] = clampi(int(q.b * 255.0 + 0.5), 0, 255)
	a[Mesh.ARRAY_CUSTOM0] = c
	a[Mesh.ARRAY_COLOR] = null
	a[Mesh.ARRAY_TANGENT] = null
	var flags := Data.COLOUR
	if a[Mesh.ARRAY_BONES] and a[Mesh.ARRAY_BONES].size() == n * 8: flags |= Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
	var m := ArrayMesh.new()
	var bs := []
	if mi.mesh.get_blend_shape_count():
		m.blend_shape_mode = (mi.mesh as ArrayMesh).blend_shape_mode
		for i in mi.mesh.get_blend_shape_count(): m.add_blend_shape(mi.mesh.get_blend_shape_name(i))
		for q in mi.mesh.surface_get_blend_shape_arrays(0):
			var d := []
			d.resize(Mesh.ARRAY_MAX)
			d[Mesh.ARRAY_VERTEX] = q[Mesh.ARRAY_VERTEX]
			d[Mesh.ARRAY_NORMAL] = q[Mesh.ARRAY_NORMAL]
			bs.append(d)
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, bs, {}, flags)
	m.custom_aabb = AABB(Vector3(-4, -3, -4), Vector3(8, 8, 8))
	mi.mesh = m
	mi.material_override = paint(tint)

func figure(j: Dictionary) -> Dictionary:
	var key: String = str(j.get("n", "")) + j.glb + JSON.stringify(j.get("wear", [])) + JSON.stringify(j.get("tint", {})) + JSON.stringify(j.get("also", "")) + JSON.stringify(j.get("hold", {}))
	if figs.has(key): return figs[key]
	var o := {}
	var scenes := [j.glb]
	if j.has("also"): scenes.append(j.also)
	var node := Node3D.new()
	var sk: Skeleton3D
	for g in scenes:
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		if doc.append_from_file(g, st) != OK:
			push_error("cannot read " + g)
			quit(1)
		var sc := doc.generate_scene(st, 60)
		if sk == null:
			node.add_child(sc)
			o.player = sc.find_child("AnimationPlayer", true, false)
			for s in sc.find_children("*", "Skeleton3D", true, false): sk = s
		for mi: MeshInstance3D in sc.find_children("*", "MeshInstance3D", true, false):
			var w: Array = j.get("wear", [])
			if w.size() and not mi.name in w and not mi.name.trim_suffix("_1") in w:
				mi.get_parent().remove_child(mi)
				continue
			var t: Dictionary = j.get("tint", {})
			recolour(mi, Color(t[mi.name]) if t.has(mi.name) else Color.WHITE)
			if g != j.glb:   # the wardrobe's pieces hang on the same bones, by their names
				var sk2: Skeleton3D = sc.find_children("*", "Skeleton3D", true, false)[0]
				var skin := mi.skin.duplicate()
				for i in skin.get_bind_count():
					var bn: String = skin.get_bind_name(i)
					if bn == "": bn = sk2.get_bone_name(skin.get_bind_bone(i))
					var at := sk.find_bone(bn)
					if at < 0: push_error("no bone " + bn)
					skin.set_bind_name(i, bn)
					skin.set_bind_bone(i, at)
				mi.get_parent().remove_child(mi)
				mi.owner = null
				sk.add_child(mi)
				mi.skin = skin
				mi.skeleton = NodePath("..")
	stand.add_child(node)
	o.node = node
	o.sk = sk
	for h: String in j.get("hold", {}):
		var v: Array = j.hold[h]
		var g: Array = GRIP[h]
		var y: Vector3 = g[3].normalized()
		var x: Vector3 = (g[2] - y * y.dot(g[2])).normalized()
		var at := BoneAttachment3D.new()
		sk.add_child(at)
		at.bone_name = sk.get_bone_name(bone(sk, g[0]))
		var hand := Node3D.new()
		hand.transform = (node.global_transform.affine_inverse() * sk.global_transform * sk.get_bone_global_rest(bone(sk, g[0]))).affine_inverse() * Transform3D(Basis(x, y, x.cross(y)), g[1])
		at.add_child(hand)
		var mi := MeshInstance3D.new()
		mi.mesh = piece_of(v[0]) if str(v[0]).ends_with(".glb") else Data.mesh(v[0], 0)
		mi.material_override = Data.shader("thing", "", ["GRAIN .25", "INK 1."])
		if v.size() > 1: mi.position = Vector3(v[1], v[2], v[3])
		if v.size() > 4: mi.rotation_degrees = Vector3(v[4], v[5], v[6])
		hand.add_child(mi)
	figs[key] = o
	return o

## A mesh of a piece's .glb (0 near, 1 far), painted as the game's shader wants it.
func piece_of(path: String, i := 0) -> ArrayMesh:
	var d := GLTFDocument.new()
	var st := GLTFState.new()
	d.append_from_file(path, st)
	var sc := d.generate_scene(st)
	var all := sc.find_children("*", "MeshInstance3D", true, false)
	var q: MeshInstance3D = all[mini(i, all.size() - 1)]
	recolour(q, Color.WHITE)
	var m: ArrayMesh = q.mesh
	m.custom_aabb = AABB()
	sc.free()
	return m

## A long tunic's skirt as he sits: the rule of game/src/fig.gd, _lap ("share" in a job tries other numbers).
const LAP := {"lap": 0.28, "wide": 0.92, "deep": 0.6}
var share := {}
func lap(sk: Skeleton3D) -> void:
	var L := [["L", bone(sk, "LeftUpLeg")], ["R", bone(sk, "RightUpLeg")]]
	if bone(sk, "lapL") < 0 or L[0][1] < 0: return
	var rest := func(l: Array) -> Quaternion: return sk.get_bone_rest(l[1]).basis.get_rotation_quaternion()
	var least := -1.0
	for l: Array in L: least = maxf(least, (sk.get_bone_pose_rotation(l[1]) * Vector3.UP).dot(rest.call(l) * Vector3.UP))
	var k := 1.0 - smoothstep(0.21, 0.5, least)
	var by := func(n: String) -> float: return float(share.get(n, LAP[n]))
	for l: Array in L:
		sk.set_bone_pose_rotation(bone(sk, "lap" + l[0]), Quaternion().slerp((sk.get_bone_pose_rotation(l[1]).inverse() * rest.call(l)).normalized(), k * by.call("lap")))
		sk.set_bone_pose_scale(bone(sk, "tail" + l[0]), Vector3.ONE.lerp(Vector3(by.call("wide"), 1.0, by.call("deep")), k))

static func bone(sk: Skeleton3D, n: String) -> int:
	for i in sk.get_bone_count():
		if sk.get_bone_name(i).trim_prefix("mixamorig:").trim_prefix("mixamorig_").trim_prefix("mixamorig") == n: return i
	return -1

func clip_name(p: AnimationPlayer, n: String) -> String:
	for a in p.get_animation_list():
		if a == n or a.get_slice("/", a.get_slice_count("/") - 1) == n: return a
	return ""

func aim(view: String, j: Dictionary, h: int, dy := 0.0) -> void:
	var mid := Vector3(0, float(j.get("mid", 0.95)), 0)
	var high := float(j.get("high", 2.1))
	if view == "eye" or view == "eyeside":   # as the game sees him: the same size as on Robin's screen, cut out round him
		var yaw := 0.0 if view == "eye" else 1.2
		var up := 0.16 if not j.has("pitch") else float(j.pitch)
		var o := Vector3(0, 1.62, 0)
		var d := Vector3(-sin(yaw) * cos(up), sin(up), -cos(yaw) * cos(up)) * float(j.get("dist", 5.6))
		var at := o + d
		cam.fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(31.0)) * h / 1440.0))
		cam.look_at_from_position(at, mid)
		return
	var v := [0.0, 0.1]
	if VIEWS.has(view): v = VIEWS[view]
	else:
		var s := view.split(",")
		v = [float(s[0]), float(s[1])]
	var far := high * 3.2
	cam.fov = rad_to_deg(2.0 * atan(high / 2.0 / far))
	var at := mid + Vector3(sin(v[0]) * cos(v[1]), sin(v[1]), cos(v[0]) * cos(v[1])) * far
	cam.look_at_from_position(at, mid, Vector3.UP if v[1] < 1.3 else Vector3.BACK)

## Many pieces set out on the ground as they will stand in the world, with a man among them, from any eye:
## {scene: [[a shape's name or its .glb, x, y, z, turned in degrees, size, "far" or "near"], ...], eyes: [[from x, y, z, to x, y, z, lens], ...], cell, hour, wide: metres of ground, men: [[glb, x, y, z, turned, clip, at], ...], out: a picture an eye (_1, _2 ..), cost: 1}
func scene_job(j: Dictionary) -> void:
	for f in figs.values(): f.node.visible = false
	var root_ := Node3D.new()
	stand.add_child(root_)
	var mat := Data.shader("thing", "", ["FADE", "GRAIN .25", "INK 1."])
	var got := {}
	var eye0 := Vector3(j.eyes[0][0], j.eyes[0][1], j.eyes[0][2])
	var tris := 0
	for q: Array in j.scene:
		var at := Vector3(q[1], q[2], q[3])
		var lod := 1 if (q[6] == "far" if q.size() > 6 else at.distance_to(eye0) > float(j.get("full", 40.0))) else 0
		var key := "%s.%d" % [q[0], lod]
		if not got.has(key): got[key] = piece_of(q[0], lod) if str(q[0]).ends_with(".glb") else Data.mesh(q[0], lod)
		var mi := MeshInstance3D.new()
		mi.mesh = got[key]
		tris += (mi.mesh.surface_get_array_index_len(0) as int) / 3
		mi.material_override = mat
		root_.add_child(mi)
		mi.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(float(q[4]) if q.size() > 4 else 0.0)).scaled(Vector3.ONE * (float(q[5]) if q.size() > 5 else 1.0)), at)
	print("SCENE ", j.scene.size(), " pieces, ", tris, " faces")
	for i in j.get("men", []).size():
		var q: Array = j.men[i]
		var o := figure({"n": i, "glb": q[0], "wear": q[7] if q.size() > 7 else []})
		o.node.visible = true
		o.node.position = Vector3(q[1], q[2], q[3])
		o.node.rotation_degrees = Vector3(0, q[4], 0)
		var c := clip_name(o.player, q[5]) if o.player else ""
		if c != "":
			o.player.play(c)
			o.player.seek(float(q[6]), true)
			o.player.pause()
	sky.hour = float(j.get("hour", 11))
	sky.tick(0.0, true)
	ground.visible = not j.has("noground")
	ground.scale = Vector3.ONE * float(j.get("wide", 400.0)) / 60.0
	ground.material_override.set_shader_parameter("lines", 0.0)
	ground.material_override.set_shader_parameter("slip", 0.0)
	tag.text = ""
	var cell: Array = j.get("cell", [1720, 720])
	vp.size = Vector2i(int(cell[0]), int(cell[1]))
	DirAccess.make_dir_recursive_absolute(j.out.get_base_dir())
	for i in j.eyes.size():
		var e: Array = j.eyes[i]
		cam.fov = float(e[6]) if e.size() > 6 else 54.0
		cam.look_at_from_position(Vector3(e[0], e[1], e[2]), Vector3(e[3], e[4], e[5]))
		RenderingServer.global_shader_parameter_set("uEye", cam.global_position)
		RenderingServer.global_shader_parameter_set("uHero", Vector3(j.men[0][1], j.men[0][2], j.men[0][3]) if j.get("men", []).size() else Vector3(e[3], -50, e[5]))
		sky.tick(0.0, true)
		ink.foc = 1.0 / tan(deg_to_rad(cam.fov) / 2.0)
		ink.sun_col = sky.now.sunCol
		ink.night = sky.now.night
		ink.sun = Vector3.ZERO
		for k in 3: await process_frame
		await RenderingServer.frame_post_draw
		var im := vp.get_texture().get_image()
		im.convert(Image.FORMAT_RGB8)
		im.save_png(j.out if j.eyes.size() == 1 else "%s_%d.png" % [j.out.get_basename(), i + 1])
	print("SHEET ", j.out)
	root_.queue_free()

func one_job(j: Dictionary) -> void:
	for f in figs.values(): f.node.visible = false
	var o := figure(j)
	o.node.visible = true
	sky.hour = float(j.get("hour", 11))
	sky.tick(0.0, true)
	ground.visible = not j.has("noground")
	ground.material_override.set_shader_parameter("lines", float(j.get("lines", 1)))
	var cell: Array = j.get("cell", [420, 620])
	var W := int(cell[0])
	var H := int(cell[1])
	vp.size = Vector2i(W, H)
	var views: Array = j.get("views", ["side"])
	var times := []
	var p: AnimationPlayer = o.player
	var cn := clip_name(p, j.get("clip", "")) if p else ""
	if p and cn == "" and j.has("clip"):
		print("no clip ", j.clip, " in ", j.glb)
		return
	var T := 0.0
	if cn != "":
		T = p.get_animation(cn).length
		if j.has("at"): times = j.at
		else:
			var n := int(j.get("n", 10))
			var a := float(j.get("from", 0.0)) * T
			var b := float(j.get("to", 1.0)) * T
			var open := j.has("loop")
			for i in n: times.append(a + (b - a) * i / float(n if open else maxi(1, n - 1)))
	else: times = [0.0]
	var cols := int(j.get("cols", times.size() if times.size() > 1 else views.size()))
	var rows_per := ceili(times.size() / float(cols)) if times.size() > 1 else 1
	var sheet := Image.create_empty(W * cols, H * (rows_per * views.size() if times.size() > 1 else ceili(views.size() / float(cols))), false, Image.FORMAT_RGBA8)
	for vi in views.size():
		for ti in times.size():
			if cn != "":
				p.play(cn)
				p.seek(minf(times[ti], T - 0.0005), true)
				p.pause()
			elif o.sk: o.sk.reset_bone_poses()
			if o.sk: lap(o.sk)
			for b: String in j.get("shapes", {}):
				for mi: MeshInstance3D in o.node.find_children("*", "MeshInstance3D", true, false):
					var i := mi.find_blend_shape_by_name(b)
					if i >= 0: mi.set_blend_shape_value(i, float(j.shapes[b]))
			var tip: Array = j.get("tip", [0, 0, 0])      # laid down: turned round x and z in degrees, and lifted
			o.node.rotation_degrees = Vector3(tip[0], 0, tip[1])
			o.node.position = Vector3(0, tip[2], 0) - o.node.basis * Vector3(0, 0.9 if j.has("tip") else 0.0, 0) * Vector3(1, 0, 1)
			ground.material_override.set_shader_parameter("slip", float(j.get("go", 0.0)) * times[ti])
			aim(views[vi], j, H)
			tag.text = ("%s %s" % [j.get("label", j.glb.get_file().get_basename()), views[vi]] if ti == 0 else "") + (" %s %.2f" % [cn, times[ti]] if cn != "" else "")
			RenderingServer.global_shader_parameter_set("uEye", cam.global_position)
			RenderingServer.global_shader_parameter_set("uHero", Vector3.ZERO)
			ink.foc = 1.0 / tan(deg_to_rad(cam.fov) / 2.0)
			ink.sun_col = sky.now.sunCol
			ink.night = sky.now.night
			ink.sun = Vector3.ZERO
			await process_frame
			await RenderingServer.frame_post_draw
			var im := vp.get_texture().get_image()
			im.convert(Image.FORMAT_RGBA8)
			var k := ti if times.size() > 1 else vi
			var y0 := vi * rows_per if times.size() > 1 else 0
			sheet.blit_rect(im, Rect2i(0, 0, W, H), Vector2i(k % cols * W, (y0 + k / cols) * H))
	DirAccess.make_dir_recursive_absolute(j.out.get_base_dir())
	sheet.convert(Image.FORMAT_RGB8)
	if j.out.ends_with(".jpg"): sheet.save_jpg(j.out, 0.9)
	else: sheet.save_png(j.out)
	print("SHEET ", j.out, " ", sheet.get_width(), "x", sheet.get_height())

## Set pieces out of game/shapes (or a .glb of one), each framed by its own size: {"pieces": [names], "out", "cell", "cols", "view": [yaw, pitch], "lod", "near": 1}
func pieces_job(j: Dictionary) -> void:
	for f in figs.values(): f.node.visible = false
	var mats := piece_mats()
	sky.hour = float(j.get("hour", 11))
	sky.tick(0.0, true)
	var cell: Array = j.get("cell", [420, 420])
	vp.size = Vector2i(cell[0], cell[1])
	ground.material_override.set_shader_parameter("lines", float(j.get("lines", 1)))
	var list: Array = j.pieces
	var cols := int(j.get("cols", 6))
	var sheet := Image.create_empty(int(cell[0]) * cols, int(cell[1]) * ceili(list.size() / float(cols)), false, Image.FORMAT_RGBA8)
	var mi := MeshInstance3D.new()
	stand.add_child(mi)
	for i in list.size():
		var n: String = list[i]
		var kind := "thing"
		if n.ends_with(".glb"):
			mi.mesh = piece_of(n)
			kind = str(j.get("mat", "thing"))
		else:
			mi.mesh = Data.mesh(n, int(j.get("lod", 0)))   # JSON gives 1.0, and "oak_1.1.0" is no shape: it fell back on the near one without a word
			kind = Data.shapes().get(n, {}).get("mat", "thing")
		if mi.mesh == null:
			print("no piece ", n)
			continue
		mi.material_override = mats.get(kind, mats.thing)
		var b := mi.mesh.get_aabb()
		var c := b.get_center()
		var r := maxf(0.05, b.size.length() / 2.0) / float(j.get("near", 1.0))
		mi.position = Vector3(-c.x, 0.0, -c.z)
		ground.position.y = float(j.get("floor", 0.0)) if j.has("floor") else minf(0.0, b.position.y) if b.position.y < -0.3 and kind == "thing" and not j.has("sunk") else 0.0
		var v: Array = j.get("view", [0.6, 0.35])
		var mid := Vector3(0, c.y + float(j.get("up", 0.0)) * r, 0)
		cam.fov = 26.0
		cam.near = clampf(r * 0.2, 0.01, 0.12)
		cam.look_at_from_position(mid + Vector3(sin(v[0]) * cos(v[1]), sin(v[1]), cos(v[0]) * cos(v[1])) * r / sin(deg_to_rad(13.0)), mid)
		tag.text = "%s  %.2f x %.2f x %.2f" % [n.get_file(), b.size.x, b.size.z, b.size.y]
		RenderingServer.global_shader_parameter_set("uEye", cam.global_position)
		RenderingServer.global_shader_parameter_set("uHero", Vector3(0, -50, 0))
		ink.foc = 1.0 / tan(deg_to_rad(cam.fov) / 2.0)
		ink.sun_col = sky.now.sunCol
		ink.night = sky.now.night
		ink.sun = Vector3.ZERO
		await process_frame
		await RenderingServer.frame_post_draw
		var im := vp.get_texture().get_image()
		im.convert(Image.FORMAT_RGBA8)
		sheet.blit_rect(im, Rect2i(0, 0, int(cell[0]), int(cell[1])), Vector2i(i % cols * int(cell[0]), i / cols * int(cell[1])))
	mi.queue_free()
	ground.position.y = 0.0
	cam.near = 0.12
	DirAccess.make_dir_recursive_absolute(j.out.get_base_dir())
	sheet.convert(Image.FORMAT_RGB8)
	sheet.save_png(j.out)
	print("SHEET ", j.out, " ", sheet.get_width(), "x", sheet.get_height())

var _mats := {}
func piece_mats() -> Dictionary:
	if _mats.is_empty():
		var cut := {"thing": [["GRAIN .25", "INK 1."], ""], "rock": [["ROCK", "GRAIN .12", "INK 1."], ""], "tree": [["LEAF", "SWAY .0", "GRAIN .20", "INK .5"], "cull_disabled"],
			"fir": [["LEAF", "SWAY .0", "GRAIN .20", "INK .5"], "cull_disabled"], "plant": [["LEAF", "SWAY .0", "GRAIN .12", "INK .3"], "cull_disabled"]}
		for k in cut: _mats[k] = Data.shader("thing", cut[k][1], cut[k][0])
	return _mats

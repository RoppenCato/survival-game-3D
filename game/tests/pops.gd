extends Bot
## What leaps into another shape before his eyes as he runs (pop-ins). At every two metres of a way the world stands still; a picture is taken, then every
## distance at which one shape gives way to another is moved by STEP metres, as if he had run so far, and a second picture: what differs is what jumps.
##   sh tools/pops.sh C:/folder       takes the pictures along three ways and counts (tools/pops.py)

const STEP := 0.1       # a frame of running at sixty a second
const GAP := 2.0
const KINDS := ["treeNear", "treeFar", "plantNear", "plantEnd", "restNear", "restEnd", "ground", "house"]
var _nodes: Array = []

func play() -> void:
	Play.chapter_one()
	main.free_eye = true
	for m: GeometryInstance3D in get_tree().root.find_children("*", "GeometryInstance3D", true, false):
		if m.visibility_range_end > 0.0 or m.visibility_range_begin > 0.0: _nodes.append([m, m.visibility_range_begin, m.visibility_range_end, m.get_instance_shader_parameter("melt")])
	var way: Array = []
	for q: String in (main.args.get("way", "78,8/-70,-20") as String).split("/"): way.append(Vector2(float(q.get_slice(",", 0)), float(q.get_slice(",", 1))))
	var n := 0
	for i in way.size() - 1:
		var a: Vector2 = way[i]
		var b: Vector2 = way[i + 1]
		var s := 0.0
		while s < a.distance_to(b):
			var p := a.lerp(b, s / a.distance_to(b))
			var y: float = maxf(Land.height(p.x, p.y), 0.0) + 2.6
			main.cam.global_transform = Transform3D(Basis.from_euler(Vector3(-0.04, atan2(b.x - a.x, b.y - a.y) + PI, 0)), Vector3(p.x, y, p.y))
			RenderingServer.global_shader_parameter_set("uHero", Vector3(p.x, y + 60.0, p.y))
			Land.tick(0.0, p.x, p.y)
			for j in 2: main.things.tick(main.cam.global_position, true)
			main.light_up()
			await _take("%04d_a" % n)
			for k: String in KINDS:
				_shift(k, STEP)
				await _take("%04d_%s" % [n, k])
				_shift(k, 0.0)
			n += 1
			s += GAP
	print("[] places ", n)

func _shift(c: String, d: float) -> void:
	var S := RenderingServer
	var near := c.ends_with("Near")
	for g: int in main.things.rids:
		var k: Variant = Things._list[Things.kind_of[g]]
		var L: Array = main.things.rids[g]
		if not c.begins_with("tree" if k.tree else "plant" if k.leafy else "rest"): continue
		for q in L.size():
			var m: Variant = S.instance_geometry_get_shader_parameter(L[q], "melt")
			if m == null or m == Vector4.ZERO: continue
			if near and k.lods > 1 and q == 0: m.z = k.full + d
			elif near and k.lods > 1 and q == 1: m.x = k.full + d
			elif not near and q == (1 if k.lods > 1 else 0): m.z = k.end + d
			elif not near and k.tree and q == L.size() - 1: m.x = k.end + d
			S.instance_geometry_set_shader_parameter(L[q], "melt", m)
	for q: Array in _nodes:
		if (q[3] != null) != (c == "house") or c != "house" and c != "ground": continue
		if q[3] != null:
			var m: Vector4 = q[3]
			q[0].set_instance_shader_parameter("melt", Vector4(m.x + d if m.x > 0.0 else 0.0, m.y, m.z + d if m.z > 0.0 else 0.0, m.w))
		else:
			q[0].visibility_range_begin = q[1] + d if q[1] > 0.0 else 0.0
			q[0].visibility_range_end = q[2] + d if q[2] > 0.0 else 0.0

func _take(n: String) -> void:
	for i in 2: await RenderingServer.frame_post_draw
	var m := get_viewport().get_texture().get_image()
	m.convert(Image.FORMAT_RGB8)
	m.save_png("%s/%s.png" % [main.args.out, n])

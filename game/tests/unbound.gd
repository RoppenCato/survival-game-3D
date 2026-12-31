extends Bot
## Whatever goes about with the eye and has no bounds is never left out of a picture, though none of it is in it (the grass was the great one, src/small.gd): this names all that stands so, in every weather, and what it hands the card.
##   W=3440 H=1440 T=200 L=400 sh tools/run.sh [water=north] bot=unbound most=190 [ms=6: the card with and without the dear ones, him looking at his feet]
const SKIES := [["summer", "clear", 11.0], ["summer", "clear", 23.5], ["summer", "storm", 13.0], ["autumn", "overcast", 13.0], ["autumn", "storm", 13.0], ["winter", "clear", 23.5], ["winter", "heavySnow", 13.0], ["winter", "blizzard", 13.0], ["spring", "mist", 7.0]]
const WIDE := 300.0      ## metres
const DEAR := 3000       ## triangles

func _tris(m: Mesh) -> int:
	var n := 0
	if m == null: return 0
	for i in m.get_surface_count():
		var k := RenderingServer.mesh_get_surface(m.get_rid(), i)
		n += int(k.get("index_count", 0) if k.get("index_count", 0) else k.get("vertex_count", 0)) / 3
	return n

func play() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var S := RenderingServer
	var vp := get_viewport().get_viewport_rid()
	S.viewport_set_measure_render_time(vp, true)
	if Waters.at_home(): Play.chapter_one()
	await step(30)
	for q: Array in SKIES:
		Sky3.set_season(q[0], true)
		Sky3.set_kind(q[1])
		main.sky.hour = q[2]
		Play.S.day.t = q[2]
		main.sky.tick(0.0, true)
		await step(60)
		var L := []
		for n: GeometryInstance3D in main.find_children("*", "GeometryInstance3D", true, false):
			if not n.is_visible_in_tree(): continue
			var box := n.custom_aabb
			var k := 0
			if n is MultiMeshInstance3D and n.multimesh:
				if not box.has_volume(): box = n.multimesh.custom_aabb if n.multimesh.custom_aabb.has_volume() else n.multimesh.get_aabb()
				k = _tris(n.multimesh.mesh) * (n.multimesh.visible_instance_count if n.multimesh.visible_instance_count >= 0 else n.multimesh.instance_count)
			elif n is MeshInstance3D:
				if not box.has_volume() and n.mesh: box = n.mesh.get_aabb()
				k = _tris(n.mesh)
			box = n.global_transform * box
			if maxf(box.size.x, box.size.z) < WIDE or not box.has_point(main.cam.global_position): continue
			var up: Node = n
			while up.get_script() == null and up.get_parent(): up = up.get_parent()
			L.append([n, k, "%s%s" % [(up.get_script() as Script).resource_path.get_file() if up.get_script() else up.name, " (%s)" % n.name if not String(n.name).begins_with("@") else ""], n.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, _file(n)])
		L.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
		say("%s, %s, at %.0f: %d without bounds, %d triangles" % [q[0], q[1], q[2], L.size(), L.reduce(func(m: int, a: Array) -> int: return m + a[1], 0)])
		for i in range(0, L.size(), 4): say("      " + ", ".join(L.slice(i, i + 4).map(func(a: Array) -> String: return "%s%s %d%s" % [a[2], a[4], a[1], " with a shadow" if a[3] else ""])))
		if not main.args.has("ms"): continue
		main.free_eye = true
		Engine.time_scale = 0.0
		main.cam.global_rotation = Vector3(-1.5, 0.3, 0)
		main.light_up()
		for a: Array in L.filter(func(a: Array) -> bool: return a[1] >= DEAR):
			var n: GeometryInstance3D = a[0]
			var g := [PackedFloat32Array(), PackedFloat32Array()]
			for i in int(main.args.ms) * 2:
				n.layers = 0 if i % 2 else 1
				for j in 3: await S.frame_post_draw
				for j in 10:
					await S.frame_post_draw
					g[i % 2].append(S.viewport_get_measured_render_time_gpu(vp))
			n.layers = 1
			for i in 2: g[i].sort()
			say("      %s%s: %.2f ms of the card, him looking at his feet" % [a[2], a[4], g[0][int(g[0].size() * 0.1)] - g[1][int(g[1].size() * 0.1)]])
		main.free_eye = false
		Engine.time_scale = 1.0

func _file(n: GeometryInstance3D) -> String:
	var m := n.material_override as ShaderMaterial
	if m == null or m.shader == null: return ""
	if m.shader.resource_path: return " " + m.shader.resource_path.get_file()
	var c := m.shader.code
	var i := c.rfind("res://shaders/")
	var d := c.find("#define ")
	return " %s %s" % [c.substr(i + 14).get_slice(".", 0), c.substr(d + 8).get_slice("\n", 0) if d >= 0 else ""]

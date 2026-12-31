extends Bot
## Every shape by itself on a plain floor by day, cut out of the picture as large as it is in play (T106). What is seen is the same lens, light and shader as in the game.
##   W=3440 H=1440 T=290 sh tools/run.sh bot=flat_look out=C:/folder [only=well,altar] [starts=city_,cold_] [part=0/4] [see=ten,near,far,three,6] [turn=3.14] [hour=11] [season=winter] most=280
## ten: the near shape from 10 m; near and far: the two where the one gives way to the other; three: the near shape from 3 m. Distances are to its nearest side. Sheets: python tools/art/flat_sheet.py

const MID := Vector3(-900, 60, 300)

func play() -> void:
	main.hud.visible = false
	main.free_eye = true
	Sky3.pace = 0.0
	Sky3.set_season(main.args.get("season", "summer"), true)
	Sky3.set_kind("clear")
	Sky3.to(float(main.args.get("hour", "11")), 1)
	main.hero.fixed = {"x": MID.x, "y": MID.y, "z": MID.z + 190.0, "yaw": 0.0, "clip": "idle"}
	main.hero.visible = false
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(400, 0.4, 400)
	m.mesh = b
	var g := StandardMaterial3D.new()
	g.albedo_color = Color("6f8a4e")
	m.material_override = g
	m.position = MID - Vector3(0, 0.2, 0)
	main.add_child(m)
	var see := str(main.args.get("see", "ten,near,far")).split(",")
	var L := _which()
	for n: String in L:
		var k: Things.Kind = Things._sort(n)
		for s: String in see:
			if s in ["near", "far"] and k.lods < 2: continue
			await _one(n, k, s)
	say("%d shapes" % L.size())

func _which() -> Array:
	var L: Array = Data.shapes().keys()
	if main.args.has("only"): L = Array(str(main.args.only).split(","))
	elif main.args.has("starts"):
		var st := Array(str(main.args.starts).split(","))
		L = L.filter(func(n: String) -> bool: return Things._is(n, st))
	if main.args.has("part"):
		var p := int(str(main.args.part).get_slice("/", 0))
		var of := int(str(main.args.part).get_slice("/", 1))
		var M := []
		for i in L.size(): if i % of == p: M.append(L[i])
		L = M
	return L

func _one(n: String, k: Things.Kind, s: String) -> void:
	if not Things.it.mats.has(k.mat): return      # a floor of the steading: the land draws it (src/land.gd)
	var q := Things.it.one(n, 1 if s == "far" else 0)
	if q.mesh == null: return
	var a: AABB = q.mesh.get_aabb()
	q.rotation.y = 0.45 + float(main.args.get("turn", "0"))
	var hang := maxf(0.0, -a.position.y) if not n.begins_with("stump_") and a.position.y < -0.02 and (k.mat != "rock" or n.begins_with("city_crag")) and not k.tree else 0.0      # what has its middle in the air is lifted onto the floor
	q.position = MID + Vector3(0, hang, 0) - Basis(Vector3.UP, q.rotation.y) * Vector3(a.get_center().x, 0, a.get_center().z)
	main.add_child(q)
	var w := 0.0      # how far it comes towards the eye
	for i in 8: w = maxf(w, (q.global_transform * a.get_endpoint(i)).z - MID.z)
	var far: float = (float(s) if s.is_valid_float() else {"ten": 10.0, "three": 3.0}.get(s, k.full)) + w
	var top := a.end.y + hang
	var eye := MID + Vector3(0, 2.2, far)
	var to := MID + Vector3(0, clampf(top * 0.5, 0.2, 3.5 if s in ["three", "3", "6"] else 9.0), 0)
	main.cam.fov = 54.0
	for i in 2:
		main.step(1.0 / 60.0)
		main.cam.look_at_from_position(eye, to)
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var im := get_viewport().get_texture().get_image()
	var r := Rect2(Vector2.ZERO, Vector2.ZERO)
	for i in 8:
		var c: Vector3 = q.global_transform * a.get_endpoint(i)
		if main.cam.is_position_behind(c): continue
		var p: Vector2 = main.cam.unproject_position(c) * Vector2(im.get_size()) / get_viewport().get_visible_rect().size
		r = Rect2(p, Vector2.ZERO) if r.size == Vector2.ZERO and r.position == Vector2.ZERO else r.expand(p)
	r = r.grow(14.0).intersection(Rect2(Vector2.ZERO, im.get_size()))
	if r.size.x > 4 and r.size.y > 4: im.get_region(Rect2i(r)).save_jpg("%s/%s.%s.jpg" % [out, n, s], 0.92)
	q.queue_free()

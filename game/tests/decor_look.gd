extends "res://tests/faces_look.gd"
## The decorations (decor.gd) looked at: a house with a yard round it and every form of them in its place (decor_plan.gd), from outside, from within and each of them close.
##   GODOT="--fixed-fps 60" W=3440 H=1440 T=170 sh tools/run.sh ground=build bot=decor_look out=C:/folder [view=around,yard,inside,each,board,lying,cost] [form=lampW,tubA (each: only these)] [clock=19.6] [why=1]

var plan: Variant

func play() -> void:
	if main.args.has("clock"): Yard.hour = float(main.args.clock)
	main.building(false)
	Build.clear()
	_stand("flat", 0.25)
	plan = load("res://tests/decor_plan.gd").new(self)
	plan.walls()
	plan.dress()
	for p: Build.Piece in Build.parts: if p.k == "pegs": Decor._holds(p, "flintAxe")
	for p in Build.parts: p.pop = 1.0
	await step(20)
	await secs(1.0)
	for v: String in str(main.args.get("view", "around,yard,inside")).split(","): await call("_on_" + v)

func _on_around() -> void:
	for q: Array in [["south", Vector3(5, 0, 15.5), Vector3(-0.5, 1.0, 4)], ["west", Vector3(-13, 0, 7), Vector3(-4, 1.2, 0)], ["east", Vector3(14, 0, 6), Vector3(4, 1.2, 0)]]:
		await tp(O.x + q[1].x, O.z + q[1].z, O.x + q[2].x, O.z + q[2].z)
		await secs(0.5)
		await pic("around_%s" % q[0], {"pitch": 0.08, "dist": 5.9})

func eye(name_: String, a: Vector3, to: Vector3) -> void:
	var e := O + a
	h().place(e + (e - O - to) * 1.5, 0.0)
	await from(name_, e, O + to)

func _on_yard() -> void:
	await eye("yard_door", Vector3(1.6, 1.4, 8.6), Vector3(-0.6, 1.2, 4))
	await eye("yard_garden", Vector3(-1.0, 1.9, 13.5), Vector3(1.6, 0.0, 7.0))
	await eye("yard_left", Vector3(-10.5, 1.6, 8.5), Vector3(-5.0, 0.6, 2.0))
	await eye("yard_right", Vector3(10.5, 1.6, 8.5), Vector3(5.0, 0.8, 1.0))
	await eye("yard_path", Vector3(-3.4, 1.5, 13.4), Vector3(-0.6, 0.8, 6.0))

func _on_inside() -> void:
	await eye("in_north", Vector3(0.6, 1.7, 3.2), Vector3(-0.4, 1.3, -4))
	await eye("in_west", Vector3(2.8, 1.7, 1.6), Vector3(-4, 1.3, -0.6))
	await eye("in_east", Vector3(-2.8, 1.7, -0.6), Vector3(4, 1.3, 1.0))
	await eye("in_south", Vector3(-0.8, 1.7, -3.0), Vector3(0.8, 1.4, 4))

## Each of them from near by, as large as it is.
func _on_each() -> void:
	var only := str(main.args.get("form", "")).split(",", false)
	var done := {}
	for p: Build.Piece in Build.parts.duplicate():
		if not (Decor.knows(p.k) or p.k in ["prop", "hood", "hung", "copperLamp", "lampP", "rug", "bearRug", "prowP"]): continue
		var name_ := "%s%d" % [p.k, p.v] if p.k in Faces.KINDS else p.k
		if done.has(name_) or only.size() and not p.k in only: continue
		done[name_] = true
		var m: AABB = (p.mesh if p.mesh != null else Build.mesh_of(p)).get_aabb()
		var c := p.X * m.get_center() if p.K.fam != "N" else p.X * (m.get_center() + Vector3(0, p.K.oy, p.K.oz))
		var far := clampf(maxf(m.size.x, m.size.y) * 1.15 + 0.55, 0.9, 5.0)
		var way := p.X.basis * Vector3(0.45, 0.22, 1.0).normalized()
		if Decor.how(p.k) == "under": way = Vector3(0.5, -0.25, -1.0).normalized()
		if p.k in ["rug", "mat", "bearRug"]: way = Vector3(0.3, 1.0, 0.8).normalized()
		var e := c + way * far
		h().place(e + way * 3.0 if Decor.how(p.k) != "under" else Vector3(e.x, O.y - 1.5, e.z), 0.0)      # what is between the eye and him is thinned
		await from("each_%s" % name_, e, c)

## He lies on each of the benches, and in a bed beside them for the measure.
func _on_lying() -> void:
	put("bed", 0.0, 0.0, 2.6)
	await step(4)
	for k: String in ["benchW", "benchB", "bed"]:
		for p: Build.Piece in Build.parts.duplicate():
			if p.k != k: continue
			var b: Dictionary = Build.pieces.filter(func(q: Dictionary) -> bool: return q.k == k and Vector2(q.x - p.x, q.z - p.z).length() < 0.1)[0]
			h().place(p.at + p.X.basis.z * 1.0, p.a + PI)
			await secs(0.4)
			Rest.rest(b)
			await secs(2.0)
			for q: Array in [["side", Vector3(0.6, 1.5, 2.1)], ["over", Vector3(0.05, 2.1, 0.7)]]: await from("lying_%s_%s" % [k, q[0]], p.X * q[1], p.X * Vector3(0, 0.5, 0))
			Rest.up()
			await secs(1.0)

## What they ask of the card: the same eye with them and without, in turn (nothing else may use the card meanwhile).
func _on_cost() -> void:
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	var L := Build.parts.filter(func(p: Build.Piece) -> bool: return Decor.tile_of(p.k) != p.k or Decor.has(p.k))
	for q: Array in [["south", Vector3(5, 0, 15.5), Vector3(-0.5, 1.0, 4)], ["inside", Vector3(0.6, 0.25, 3.0), Vector3(-0.4, 1.0, -4)]]:
		await tp(O.x + q[1].x, O.z + q[1].z, O.x + q[2].x, O.z + q[2].z)
		for round_ in 3:
			for on: bool in [true, false]:
				for p: Build.Piece in L: RenderingServer.instance_set_visible(p.rid, on)
				await secs(0.5)
				var t := 0.0
				for i in 60:
					await get_tree().process_frame
					t += RenderingServer.viewport_get_measured_render_time_gpu(vp)
				say("%s, %d decorations %s: the card %.2f ms" % [q[0], L.size(), "there" if on else "hidden", t / 60.0])

func _on_board() -> void:
	main.building(true, "hood")
	await secs(0.5)
	Builder.open_board()
	await secs(2.5)
	await pic("board")
	Decor.start()
	Decor.take("hood", 3)
	UI.dirty()
	await secs(0.5)
	await pic("board_new")
	main.building(false)

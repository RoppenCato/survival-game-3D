extends "res://tests/faces_look.gd"
## The decorations (decor.gd) looked at: a house with a yard round it and every form of them in its place (decor_plan.gd), from outside, from within and each of them close.
##   GODOT="--fixed-fps 60" W=3440 H=1440 T=170 sh tools/run.sh ground=build bot=decor_look out=C:/folder [view=around,yard,inside,each,board] [form=lampW,tubA (each: only these)] [clock=19.6] [why=1]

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

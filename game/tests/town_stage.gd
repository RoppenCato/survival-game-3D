extends Bot
## The town's pieces by themselves on the flat island, in the game's own light (Floyd, 2026-12-31), so that a house can be judged without making the whole water anew:
##   W=2400 H=1000 sh tools/run.sh ground=build bot=town_stage out=C:/folder one="city_merchant_1,city_tall_2@90" at="name:x,y,z:x,y,z[:lens];..." hour=11
## one: pieces side by side with their fronts to the south, name/covering@turned; with round=1 each of them from three sides as well. far=1: their far shapes. gap=1.5: how far apart. What a row says of doors, signs and lit windows is set up with it (assets/models/city_buildings.json).

var data := {}
var mid := Vector3.ZERO
var laid: Array = []

func play() -> void:
	main.hud.visible = false
	data = JSON.parse_string(FileAccess.get_file_as_string("res://../assets/models/city_buildings.json"))
	Play.S.day.t = float(main.args.get("hour", "11"))
	Yard.hour = Play.S.day.t      # the flat island keeps the hour he has chosen there
	main.free_eye = true
	h().visible = false
	await _wait(0.3)
	var x0: float = h().p.x
	var z0: float = h().p.z - 30.0
	mid = Vector3(x0, Land.height(x0, z0), z0)
	var x := 0.0
	for piece: String in str(main.args.get("one", "")).split(",", false):
		var n := piece.get_slice("@", 0).get_slice("/", 0)
		var cover := piece.get_slice("@", 0).get_slice("/", 1) if piece.contains("/") else ""
		var a := deg_to_rad(float(piece.get_slice("@", 1))) if piece.contains("@") else 0.0
		var b: Array = Data.shapes()[n].box      # across, deep (the street at the low end), high
		var c := absf(cos(a)) > 0.5
		var w: float = b[1][0] - b[0][0] if c else b[1][1] - b[0][1]
		var off: float = (b[1][0] + b[0][0]) / 2.0 if c else -(b[1][1] + b[0][1]) / 2.0 * signf(sin(a))
		laid.append([n, x + w / 2.0 - off, a, w, cover])
		x += w + float(main.args.get("gap", "1.5"))
	for q: Array in laid:
		q[1] -= x / 2.0
		_piece(q[0], Transform3D(Basis(Vector3.UP, q[2]), mid + Vector3(q[1], 0, 0)), q[4])
	await _wait(1.0)
	for one: String in str(main.args.get("at", "")).split(";", false):
		var q := one.strip_edges().split(":")
		var e := q[1].split_floats(",")
		var l := q[2].split_floats(",")
		await _shoot(q[0], mid + Vector3(e[0], e[1], e[2]), mid + Vector3(l[0], l[1], l[2]), float(q[3]) if q.size() > 3 else 54.0)
	if main.args.has("round"):
		for q: Array in laid:
			var b: Array = Data.shapes()[q[0]].box
			var t := Transform3D(Basis(Vector3.UP, q[2]), mid + Vector3(q[1], 0, 0))
			var r: float = maxf(b[1][2], b[1][1] - b[0][1])
			var c := Vector3(0, b[1][2] * 0.42, 0)
			await _shoot(q[0] + "_a", t * Vector3(-r * 0.75, 1.9, -b[0][1] + r * 0.8), t * c)
			await _shoot(q[0] + "_b", t * Vector3(r * 0.95, 1.9, -b[0][1] + r * 0.6), t * c)
			await _shoot(q[0] + "_c", t * Vector3(r * 0.9, b[1][2] * 1.2, -b[1][1] - r * 0.9), t * c)

func _piece(n: String, t: Transform3D, cover := "") -> void:
	var d: Dictionary = data.get(n, {})
	_put(n, t)
	var roofs: Dictionary = d.get("roofs", {})
	if not roofs.is_empty(): _put(roofs.get(cover, roofs.values()[0]), t)
	for q: Dictionary in d.get("doors", []):
		if not q.get("open", false) or not Data.shapes().has(q.leaf): continue
		var b: Array = Data.shapes()[q.leaf].box
		var a := deg_to_rad(q.yaw)
		var left: float = -(q.w - 0.06) / 2.0
		_put(q.leaf, t * Transform3D(Basis(Vector3.UP, a).scaled_local(Vector3((q.w - 0.06) / (b[1][0] - b[0][0]), (q.h - 0.04) / b[1][2], 1.0)), Vector3(q.x + left * cos(a) - 0.03 * sin(a), q.y, q.z - left * sin(a) - 0.03 * cos(a))))
	for k in ["signs", "awnings"]:
		for q: Dictionary in d.get(k, []): if main.args.has(k): _put(main.args[k], t * Transform3D(Basis(Vector3.UP, deg_to_rad(q.yaw)), Vector3(q.x, q.y, q.z)))

func _put(n: String, t: Transform3D) -> void:
	var far: bool = main.args.has("far") and Data.shapes()[n].n > 1
	var q := Things.it.one(n, 1) if far else Things.it.one(n)
	q.transform = t
	main.add_child(q)

func _shoot(n: String, from: Vector3, to: Vector3, wide := 54.0) -> void:
	h().p = from + (from - to).normalized() * 8.0      # he is behind the eye, or what stands between them is seen through
	main.cam.fov = wide
	main.cam.global_position = from
	main.cam.look_at(to)
	await _wait(0.8)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n])

func _wait(s: float) -> void:
	for i in int(s * 30.0):
		main.step(1.0 / 30.0)
		await get_tree().process_frame

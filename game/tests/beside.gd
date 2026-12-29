extends "res://tests/beasts_moves.gd"
## A beast beside him, for its size and its weight: in profile standing, close from before, from the player's eye, three steps of its run, and three coming at him (the first the largest).
##   W=1600 H=900 sh tools/run.sh bot=beside out=C:/folder [of=wolf] [lead=1.16 how much larger the first is]

var sheet: Image
var cells := 0
const WIDE := 1000
const HIGH := 640

func cell_(m: Image, cut := 1.0, y := 0.5) -> void:
	var w := int(m.get_width() * cut)
	var h := mini(int(w * HIGH / float(WIDE)), m.get_height())
	m = m.get_region(Rect2i((m.get_width() - w) / 2, int((m.get_height() - h) * y), w, h))
	m.resize(WIDE, HIGH, Image.INTERPOLATE_LANCZOS)
	if sheet == null: sheet = Image.create_empty(WIDE * 3, HIGH * 3, false, m.get_format())
	sheet.blit_rect(m, Rect2i(0, 0, WIDE, HIGH), Vector2i(cells % 3 * WIDE, cells / 3 * HIGH))
	cells += 1

func from_(from: Vector3, at: Vector3, fov: float) -> Image:
	main.free_eye = true
	main.cam.fov = fov
	main.cam.look_at_from_position(from, at)
	Fig.look_from(main.cam.global_transform)
	RenderingServer.global_shader_parameter_set("uHero", main.hero.p)
	for i in 2: await RenderingServer.frame_post_draw
	return get_viewport().get_texture().get_image()

func play() -> void:
	Fight.start()
	Beasts.tick(0.0)
	Arena.start()
	UI.shut()
	main.hud.visible = false
	Sky3.to(11.0)
	var kind := String(main.args.get("of", "wolf"))
	var lead := float(main.args.get("lead", "1.0"))
	var h: Hero = main.hero
	ticks(20)
	var o := h.p
	var gy: float = o.y
	h.fixed = {"x": o.x, "y": gy, "z": o.z, "yaw": 0.0, "clip": "idle"}
	var set_ := func(n: Foe, q: Vector3) -> void: n.p = Vector3(q.x, gy, q.z)
	b = one(kind, o + Vector3(0, 0, 2.1), PI * 0.5)
	b.size = lead
	b.rng.seed = 5
	set_.call(b, b.p)
	for i in 40:
		ticks(1)
		show(b, S)
	# in profile, he beside it
	set_.call(b, o + Vector3(0.0, 0, 1.25))
	b.yaw = 0.0
	for i in 30: show(b, S)
	cell_(await from_(o + Vector3(5.2, 1.15, 0.95), o + Vector3(0, 0.88, 0.95), 28.0))
	cell_(await from_(b.p + Vector3(0.75, 0.80, 2.3), b.p + Vector3(0.03, 0.62, 0.25), 36.0))
	cell_(await from_(b.p + Vector3(-1.6, 1.25, -2.4), b.p + Vector3(0, 0.55, 0.1), 36.0))
	# running past him
	b.v = Beasts.KIND[kind].run
	for i in 60:
		show(b, S)
		ticks(1)
	for j in 3:
		for i in 8: show(b, S)
		cell_(await from_(b.p + Vector3(4.6, 0.85, 0.15), b.p + Vector3(0, 0.62, 0.15), 28.0))
	# from the player's eye: one that stands before him, one that walks round him, three that come
	b.v = 0.0
	b.st = "close"
	set_.call(b, o + Vector3(-0.95, 0, 2.0))
	b.yaw = PI - 0.35
	for i in 50:
		show(b, S)
		ticks(1)
	var near := func(back: float, up_: float) -> Array: return [o + Vector3(-0.55, up_, -back), o + Vector3(-0.35, 0.80, 3.0)]
	var e: Array = near.call(4.2, 2.35)
	cell_(await from_(e[0], e[1], 40.0))
	b.v = Beasts.KIND[kind].pace[0]
	set_.call(b, o + Vector3(-0.2, 0, 2.6))
	b.yaw = -PI * 0.5
	for i in 40:
		show(b, S)
		ticks(1)
	cell_(await from_(e[0], e[1], 40.0))
	var pack := [b, one(kind, o, PI), one(kind, o, PI)]
	for i in 3:
		var n: Foe = pack[i]
		n.rng.seed = 7 + i * 3
		n.size = [lead, 0.97, 1.03][i]
		n.st = "close"
		n.yaw = PI
		set_.call(n, o + [Vector3(-1.05, 0, 6.8), Vector3(-2.4, 0, 8.4), Vector3(1.3, 0, 8.0)][i])
	for i in 34:
		for n: Foe in pack:
			n.v = Beasts.KIND[kind].run
			show(n, S)
		ticks(1)
	cell_(await from_(e[0], e[1], 40.0))
	sheet.save_png("%s/%s.png" % [out, main.args.get("name", "beside")])

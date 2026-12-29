extends "res://tests/fight_test.gd"
## The beasts as he meets them, in pictures: side by side by their waters, and strips of what they do (src/kin.gd, src/beasts.gd, src/foes.gd).
##   W=1720 H=720 GODOT="--fixed-fps 60" sh tools/run.sh bot=beast_look out=C:/folder [only=side,bay,hook,bite]

func play() -> void:
	rng.seed = 5
	Fight.start()
	Beasts.tick(0.0)
	Arena.O.wear = "leather"
	Arena.O.arms = ["flintSpear"]
	Arena.start()
	Main.it.sky.hour = 11.0
	Arena.O.hard = "game"
	for p: String in String(main.args.get("only", "side,bay,hook,bite")).split(","): await call("_" + p)

func shoot(n: String) -> void:
	for i in 2: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [out, n], 0.92)

## From there to there, in the picture.
func eye(from: Vector3, to: Vector3) -> void:
	main.cam.global_position = from
	main.cam.look_at(to)

func _side() -> void:
	for q: Array in [["boar", "", "south"], ["wolf", "", "north"], ["deer", "", "south"]]:
		Arena.clear()
		main.hero.place(Arena.at + Vector3(0, 0, 3.0), PI)
		var L: Array[Foe] = []
		for i in 2:
			Arena.there = q[i + 1]
			L.append(Beasts.make(q[0], Arena.at.x - 1.6 + 3.2 * i, Arena.at.z - 2.0, {"once": true, "den": [[Arena.at.x, Arena.at.z]]}))
		for b in L:
			b.dummy = true
			b.st = "rest"
			b.t = 99.0
			b.yaw = 0.9
		Arena.foes = L
		for k in 30:
			await beat()
			for b in L: b.t = 99.0
		eye(Arena.at + Vector3(0.0, 1.5, 3.4), Arena.at + Vector3(0, 0.6, -2.0))
		await shoot("side_" + q[0])
	Arena.there = ""

## So many moments of what one does, beside each other. from: the eye beside the middle between them.
func strip(n: String, b: Foe, moments: int, every: int, each := Callable()) -> void:
	var L: Array[Image] = []
	for i in moments * every:
		await beat()
		if each.is_valid(): each.call()
		if i % every: continue
		var c: Vector3 = (b.p + main.hero.p) * 0.5
		var u := Vector3(b.p.x - main.hero.p.x, 0, b.p.z - main.hero.p.z).normalized()
		eye(c + Vector3(-u.z, 0, u.x) * 4.6 + Vector3(0, 1.5, 0), c + Vector3(0, 0.7, 0))
		for k in 1: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		var w := img.get_width()
		var h_ := img.get_height()
		L.append(img.get_region(Rect2i(int(w * 0.24), int(h_ * 0.12), int(w * 0.52), int(h_ * 0.76))))
	var w0 := L[0].get_width()
	var h0 := L[0].get_height()
	var sheet := Image.create(w0 * 4, h0 * ceili(L.size() / 4.0), false, L[0].get_format())
	for i in L.size(): sheet.blit_rect(L[i], Rect2i(0, 0, w0, h0), Vector2i(i % 4 * w0, i / 4 * h0))
	sheet.save_jpg("%s/%s.jpg" % [out, n], 0.88)

func _alone(kind: String, d: float, more := func(_b): return true) -> Foe:
	Arena.clear()
	main.hero.place(Arena.at, PI)
	main.view.yaw = PI
	Play.S.hp = 100.0
	for i in 60:
		var b := Beasts.make(kind, Arena.at.x + i * 0.11, Arena.at.z - d, {"once": true, "see": 60.0, "leash": 80.0, "home": 3.0, "den": [[Arena.at.x, Arena.at.z]], "wk": 1.0})
		if more.call(b):
			Arena.foes = [b]
			b.yaw = 0.0
			return b
		Beasts.gone(b)
	return null

func _bay() -> void:
	var b := _alone("deer", 2.6, func(q): return q.K.has("bull"))
	b.hp *= 0.6
	b.st = "flee"
	b.t = 3.0
	b.v = 0.0
	b.rng.seed = 3
	for i in 40:
		if b.st == "bay": break
		b.pz = 0.0
		b.v = 0.0
		b.st = "flee"
		b.p.z = Arena.at.z - 2.6
		await beat()
	say("  the stag: %s" % b.st)
	await strip("bay", b, 16, 6)
	want(Play.S.hp < 100.0, "it has struck him: %.0f left" % Play.S.hp)

func _hook() -> void:
	var b := _alone("boar", 2.0)
	b.st = "turn"
	b.t = 0.0
	await strip("hook", b, 20, 6)

func _bite() -> void:
	var b := _alone("wolf", 3.0)
	b.st = "close"
	b.cd = -2.0
	await strip("bite", b, 20, 5)

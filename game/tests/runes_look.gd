extends "res://tests/runes_test.gd"
## The runes that need more than the ring to be seen, one moment after another on a sheet:   W=1600 H=900 GODOT="--fixed-fps 60" sh tools/run.sh bot=runes_look out=C:/folder [only=goat,seal,landing,sight,tracker,archer,unfallen,hare,moves] [age=0]
## only=moves rune=whirl,rain,pin: any of the blows and shots in the ring

func _ready() -> void:
	if not Main.it.args.has("only"): Main.it.args.only = "goat,seal,landing,sight,tracker,archer,unfallen,hare"
	super()

func _bare(id: String, arms: Array, shield := true) -> void:
	await step(2)
	with(id, int(main.args.get("age", "0")), arms, shield)
	Play.S.arrows = 40
	Play.S.gear.quiver = "quiver"
	main.sky.hour = 11.0

## n moments, `gap` frames between; `wide`: of the picture's middle, in points.
func film(name_: String, n: int, gap: int, wide := 700, high := 700, up_ := 0) -> void:
	var sheet: Image
	for i in n:
		for q in 2: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var m := get_viewport().get_texture().get_image()
		var c := Vector2i(m.get_width() / 2, m.get_height() / 2 - up_)
		m = m.get_region(Rect2i((c - Vector2i(wide, high) / 2).clamp(Vector2i.ZERO, m.get_size() - Vector2i(wide, high)), Vector2i(wide, high)))
		if sheet == null: sheet = Image.create_empty(wide * mini(n, 4), high * ceili(n / 4.0), false, m.get_format())
		sheet.blit_rect(m, Rect2i(0, 0, wide, high), Vector2i(i % 4 * wide, i / 4 * high))
		await step(gap)
	sheet.save_jpg("%s/look_%s.jpg" % [out, name_], 0.88)

func _goat() -> void:
	await _bare("goat", ["ironSword"])
	var at: Variant = _rock()
	print("the rock: ", at)
	main.hero.place(at.p, at.yaw)
	main.view.yaw = at.yaw + 0.7
	main.view.pitch = 0.05
	await step(20)
	main.hands.k.w = 0.0
	main.view.yaw = at.yaw
	main.hands.k.w = 1.0
	Fight.dash()
	await film("goat", 8, 8)
	main.hands.k.w = 0.0

func _seal() -> void:
	await _bare("seal", ["ironSword"])
	var w := _shore()
	main.hero.place(w, 0.0)
	main.view.yaw = _open(w)
	main.view.pitch = 0.12
	await step(60)
	Fight.dash()
	await film("seal", 8, 7)

## The way in which the water goes on.
func _open(p: Vector3) -> float:
	var best := 0.0
	var m := -1e9
	for i in 24:
		var a := i / 24.0 * TAU
		var k := 0.0
		for far: float in [5.0, 10.0, 15.0]:
			var c := Land.coast(p.x + sin(a) * far, p.z + cos(a) * far)
			k -= absf(c + 5.0)
		if k > m:
			m = k
			best = a
	return best

func _landing() -> void:
	await _bare("landing", ["ironSword"])
	var a := post("farmer", 1.8)
	more("farmer", 1.5, 1.0)
	await step(5)
	main.hero.p.y = Arena.at.y + 5.0
	main.hero.ground = false
	await step(30)
	await film("landing", 8, 4)
	want(a.alive, "he lands")

func _sight() -> void:
	await _bare("sight", ["ironSword"])
	Arena.clear()
	Arena.here = false
	await tp(0.0, 13.0, 0.0, 24.0)
	await step(180)
	await film("sight", 1, 1, 1400, 800)

func _tracker() -> void:
	await _bare("tracker", ["ironSword"])
	Arena.clear()
	Arena.here = false      # (in the ring there are no beasts to track)
	var d := Beasts.make("deer", 60.0, 90.0, {"once": true})
	await tp(60.0, 60.0, 60.0, 90.0)
	main.view.pitch = 0.45
	await step(60)
	var here_was: bool = RuneGifts._prints != null and RuneGifts._prints.visible
	want(here_was, "tracks lie before him (in the ring: %s)" % Arena.here)
	await film("tracker", 1, 1, 1400, 800)
	Beasts.gone(d)

func _archer() -> void:
	await _bare("archer", ["bow"], false)
	var a := post("farmer", 16.0)
	await step(5)
	_look_at(a)
	Fight.guard(true)
	await step(100)
	_look_at(a)
	await step(2)
	await film("archer", 1, 1, 1400, 800)
	Fight.guard(false)
	await _bare("archer", ["throwAxe"], false)
	a = post("farmer", 9.0)
	Fight.guard(true)
	await step(40)
	await film("archer2", 1, 1, 1400, 800)
	Fight.guard(false)

func _unfallen() -> void:
	await _bare("einherjar", ["ironSword"])
	var a := post("axeman", 1.6)
	more("farmer", 1.8, 0.6)
	await step(5)
	Play.S.hp = 2.0
	Fight.struck(60.0, a, {})
	await film("unfallen", 8, 5)

func _hare() -> void:
	await _bare("hare", ["ironSword"])
	post("farmer", 6.0)
	await step(5)
	main.hands.k.w = 1.0
	Fight.dash()
	await film("hare", 8, 7, 700, 700, 60)
	main.hands.k.w = 0.0

func _moves() -> void:
	for id: String in str(main.args.get("rune", "whirl,reaper,thor,rain,pin,homing")).split(","):
		var slot: String = Runes.DEF[id].slot
		var bow := slot == "shot" and id != "homing"
		await _bare(id, ["elmBow" if bow else "throwAxe" if slot == "shot" else "ironSword"], slot == "guard")
		var far := 9.0 if slot == "shot" else 6.0 if id in ["hook", "cast", "ram", "hawk"] else 1.8
		var a := post("farmer", far)
		more("farmer", 1.5, far + 0.4)
		more("farmer", -1.7, far + 1.2)
		await step(5)
		_look_at(a)
		main.view.pitch = 0.32
		if slot == "shot":
			Fight.guard(bow)
			await step(110 if bow else 2)
			_look_at(a)
			main.view.pitch += 0.02
			Fight.press(true)
			Fight.press(false)
			await step(22)
		elif slot == "heavy":
			Fight.press(true)
			await step(48)
			Fight.press(false)
			await step(4)
		else:
			Fight.guard(true)
			await step(12)
			Fight.press(true)
			Fight.press(false)
			await step(6)
		await film("move_" + id, 8, 5, 800, 700)
		Fight.guard(false)
		await step(60)

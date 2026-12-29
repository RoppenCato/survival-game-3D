extends "res://tests/runes_test.gd"
## Every rune looked at, one moment after another on a sheet:   W=3440 H=1440 GODOT="--fixed-fps 60" sh tools/run.sh bot=runes_look out=C:/folder [only=height,stoneBiter,stoneGuard,cry,pin,archer,bloodlust,seal,hare,raven,catFoot,keenEye,bar]

func _ready() -> void:
	if not Main.it.args.has("only"): Main.it.args.only = "height,stoneBiter,stoneGuard,cry,pin,archer,bloodlust,seal,hare,raven,catFoot,keenEye,bar"
	super()

## Sixty to the second, as the numbers here mean it.
func step(n := 1) -> void:
	for i in n:
		main.step(T)
		secs_played += T
		_n += 1
		if _n % 30 == 0: await get_tree().process_frame

func secs(s: float) -> void: await step(roundi(s / T))

func until(c: Callable, most := 10.0) -> bool:
	for i in int(most / T):
		if c.call(): return true
		await step()
	return c.call()

## The ring made ready for one of them, the eye so much to his side.
func _bare_ring(ids: Variant, arms: Array, shield := true, side := 0.6) -> void:
	await step(2)
	with(ids, arms, shield)
	main.sky.hour = 11.0
	Arena.clear()
	main.hero.place(Arena.at, PI)
	_side = side

var _side := 0.0

## n moments, `gap` frames between; `wide` and `high`: of the picture's middle, in points.
func film(name_: String, n: int, gap: int, wide := 1000, high := 900, up_ := 0, across := 4) -> void:
	var sheet: Image
	for i in n:
		for q in 2: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var m := get_viewport().get_texture().get_image()
		var c := Vector2i(m.get_width() / 2, m.get_height() / 2 - up_)
		m = m.get_region(Rect2i((c - Vector2i(wide, high) / 2).clamp(Vector2i.ZERO, m.get_size() - Vector2i(wide, high)), Vector2i(wide, high)))
		if sheet == null: sheet = Image.create_empty(wide * mini(n, across), high * ceili(n / float(across)), false, m.get_format())
		sheet.blit_rect(m, Rect2i(0, 0, wide, high), Vector2i(i % across * wide, i / across * high))
		await step(gap)
	sheet.save_jpg("%s/look_%s.jpg" % [out, name_], 0.88)

func _turned() -> void:
	main.view.yaw = PI + _side
	main.view.pitch = 0.14

func _press_heavy() -> void:
	Fight.press(true)
	await step(48)
	Fight.press(false)

func _height() -> void:
	await _bare_ring("height", ["ironSword"])
	var a := post("axeman", 2.6)
	_turned()
	await step(20)
	main.view.yaw = PI
	main.hands.jump = true
	await step(14)
	Fight.press(true)
	Fight.press(false)
	_awake(a)
	a.dummy = true
	await film("height", 8, 7)
	a.dummy = false
	await film("height2", 4, 16)

func _stoneBiter() -> void:
	await _bare_ring("stoneBiter", ["ironSword"])
	var a := post("sword", 1.6)
	up(a)
	await step(20)
	await _press_heavy()
	await film("stoneBiter", 8, 4)

func _stoneGuard() -> void:
	await _bare_ring("stoneGuard", ["ironSword"])
	var a := post("axeman", 1.5)
	more("axeman", 2.2, 1.2)
	more("farmer", -2.0, 1.0)
	await step(20)
	a.dummy = false
	var A: Dictionary = a.K.atk[0]
	Foes._begin(a, A, A.wind)
	await step(maxi(1, roundi((A.wind + A.dur * A.hit - 0.12) / T)))
	Fight.guard(true)
	await film("stoneGuard", 8, 4, 1400, 900)
	Fight.guard(false)

func _cry() -> void:
	await _bare_ring("cry", ["ironSword"])
	var a := post("axeman", 1.5)
	for b: Foe in [a, more("wolf", 2.5, 2.0), more("sword", -3.0, 2.0)]: _awake(b)
	Fight.guard(true)
	await step(14)
	Fight.press(true)
	Fight.press(false)
	await film("cry", 8, 12, 1400, 900)
	Fight.guard(false)

func _pin() -> void:
	await _bare_ring("pin", ["bow"], false)
	var a := post("wolf", 8.0)
	await step(5)
	_look_at(a)
	Fight.guard(true)
	await step(110)
	_look_at(a)
	Fight.press(true)
	Fight.press(false)
	await step(4)
	_awake(a)
	await film("pin", 8, 8, 1000, 900)
	Fight.guard(false)

func _archer() -> void:
	for q: Array in [["bow", 16.0], ["throwAxe", 9.0]]:
		await _bare_ring("archer", [q[0]], false)
		var a := post("farmer", q[1])
		await step(5)
		_look_at(a)
		Fight.guard(true)
		await step(100)
		_look_at(a)
		await step(2)
		await film("archer_" + q[0], 1, 1, 1800, 1200)
		Fight.guard(false)

func _bloodlust() -> void:
	await _bare_ring("bloodlust", ["ironSword"])
	var a := post("farmer", 1.5)
	a.hp = 1.0
	Play.S.hp = 40.0
	await step(10)
	Fight.press(true)
	Fight.press(false)
	await step(12)
	await film("bloodlust", 8, 5)

func _seal() -> void:
	for id: String in ["", "seal"]:
		await _bare_ring(id, ["ironSword"])
		main.view.yaw = PI
		main.hands.k.w = 1.0
		await step(12)
		Fight.dash()
		await film("slide_" + (id if id else "plain"), 8, 3)
		main.hands.k.w = 0.0
		await step(40)

func _hare() -> void:
	await _bare_ring("hare", ["ironSword"])
	main.view.yaw = PI
	main.hands.k.w = 1.0
	await step(20)
	main.hands.jump = true
	await step(18)
	main.hands.jump = true
	await film("hare", 8, 5, 1000, 1100, 60)
	main.hands.k.w = 0.0

func _raven() -> void:
	await _bare_ring("raven", ["ironSword"])
	main.view.yaw = 0.0
	main.view.pitch = 0.10
	main.hero.place(Arena.at, 0.0)
	main.hero.p.y += 9.0
	main.hero.ground = false
	main.hero.v = Vector3(0, 0, 4.0)
	main.hands.held = true
	await film("raven", 12, 16, 1300, 1100, 40)
	main.hands.held = false

func _catFoot() -> void:
	await _bare_ring("catFoot", ["ironSword"])
	main.view.yaw = PI + 0.9
	main.hands.sneak_on = true
	main.hands.k.w = 1.0
	await step(20)
	await film("catFoot", 8, 6)
	main.hands.k.w = 0.0
	main.hands.sneak_on = false

func _keenEye() -> void:
	await _bare_ring("keenEye", ["ironSword"])
	Arena.here = false
	await tp(60.0, 4.0, 60.0, 24.0)
	for q: Array in [["deer", 14.0, 9.0], ["boar", -20.0, 6.0], ["wolf", 24.0, 22.0]]: Beasts.make(q[0], h().p.x - q[1], h().p.z + q[2], {"once": true})
	await step(60)
	for q in 2: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var m := get_viewport().get_texture().get_image()
	m.get_region(Rect2i(m.get_width() - 620, 0, 620, 620)).save_png(out + "/look_keenEye.png")
	Arena.here = true

## The signs beside the bar of six: ready, just spent, half way round, and ready again.
func _bar() -> void:
	await _bare_ring(["height", "seal", "cry"], ["ironSword", "flintSpear", "flintAxe"])
	await step(40)
	var sheet: Image
	for i in 6:
		match i:
			1: Runes.spend("height")
			2: await step(60 * 4)
			3:
				Runes.spend("cry")
				await step(60 * 4)
			4: await until(func() -> bool: return Runes.left("height") <= 0.0, 12.0)
			5: await step(30)
		await step(2)
		for q in 2: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var m := get_viewport().get_texture().get_image()
		m = m.get_region(Rect2i(m.get_width() / 2 - 700, m.get_height() - 220, 1400, 220))
		if sheet == null: sheet = Image.create_empty(1400, 220 * 6, false, m.get_format())
		sheet.blit_rect(m, Rect2i(0, 0, 1400, 220), Vector2i(0, i * 220))
	sheet.save_png(out + "/look_bar.png")

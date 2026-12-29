extends "res://tests/runes_look.gd"
## The rune of the cairn on Vardey: the scene there, and the North Road itself.   W=1600 H=900 GODOT="--fixed-fps 60" sh tools/run.sh bot=runes_cairn out=C:/folder [only=cairn,road,film] [clock=23]
## At home the mark is set by hand on an open place by the sea, with a cairn as high as a man; with water=north it is Vardey's own.

func _ready() -> void:
	if not Main.it.args.has("only"): Main.it.args.only = "cairn,road,film"
	super()

var _k := Vector2.ZERO

func _raise() -> void:
	Play.S.did.erase("rune:world")
	Play.S.lib.erase("north")
	Play.S.did["talk:arnor:hello"] = 1
	var real: Array = Waters.it.get("marks", {}).get("vardey.cairn", [])
	if real:      # the north itself: water=north
		_k = Vector2(real[0], real[1])
		RuneCairn.start()
		return
	var at: Variant = null      # bare ground a little above the sea, with room about it
	for i in 4000:
		var x := -40.0 + 90.0 * sin(i * 2.4) * sqrt(i / 4000.0) * 2.6
		var z := 90.0 * cos(i * 2.4) * sqrt(i / 4000.0) * 2.6
		var g := Land.height(x, z)
		if g < 1.0 or Land.coast(x, z) < 4.0 or Land.coast(x, z) > 16.0 or Land.normal(x, z).y < 0.97: continue
		if Things.near(x, z).any(func(q: Array) -> bool: return Vector2(q[0] - x, q[1] - z).length() < q[2] + 6.0) or Village.place_at(x, z, 40) != null or Vector2(x + 9, z - 17).length() < 45.0: continue
		at = Vector2(x, z)
		break
	_k = at
	var m: MeshInstance3D = main.things.one("cairn_2")
	m.scale = Vector3.ONE * 1.4
	m.position = Vector3(_k.x, Land.height(_k.x, _k.y), _k.y)
	main.add_child(m)
	Things.solid([_k.x, _k.y, 0.55, m.position.y + 1.7, -1e9])
	Waters.it = Waters.it.duplicate()
	Waters.it.marks = {"vardey.cairn": [_k.x, _k.y, 4, 0]}
	RuneCairn.start()

func _cairn() -> void:
	await step(5)
	Arena.here = false
	_raise()
	Play.S.day.t = float(main.args.get("clock", "23.4"))
	main.sky.hour = Play.S.day.t
	var way := atan2(_k.x - 0.0, _k.y - 0.0)
	await tp(_k.x + sin(way + PI) * 5.0, _k.y + cos(way + PI) * 5.0, _k.x, _k.y)
	await secs(1.2)
	await shot("0")
	await go(_k.x, _k.y, 1.7)
	await secs(0.6)
	want(label() == "Lift the top stone", "he may lift the top stone: " + label())
	want(not Play.S.lib.has("north"), "the rune is not his yet")
	main.view.pitch = 0.10
	look(_k.x, _k.y)
	main.view.yaw += 0.5
	await use("Lift the top stone")
	for i in 8:
		await secs(0.4)
		await shot("1_%d" % i)
	await idle()
	await secs(0.4)
	want(label() == "Give it your blood", "the sign lies open: " + label())
	await shot("2")
	var hp := Fight.hp()
	await use("Give it your blood")
	for i in 14:
		await secs(0.55)
		await shot("3_%02d" % i)
	want(Fight.hp() < hp, "it cost him blood")
	want(Play.S.lib.has("north") and Runes.on("north"), "the rune is his, and awake as his dash")
	want(Play.S.did.has("rune:world"), "and the quest knows it")
	await secs(1.0)
	want(label() == "Lay the stone back", "the stone is to be laid back: " + label())
	await use("Lay the stone back")
	for i in 7:
		await secs(0.45)
		await shot("4_%d" % i)
	await idle()
	await secs(0.5)
	want(label() != "Lift the top stone" and RuneCairn._st == "", "and it is over: " + label())
	want(is_equal_approx(RuneCairn._m.transform.origin.y, RuneCairn._lies().origin.y), "the stone lies where it lay")
	RuneCairn.start()
	await secs(1.2)
	want(label() != "Lift the top stone", "nor the next time he comes")
	var given := {}
	for i in 300: for id: String in Runes.offer("bear"): given[id] = 1
	want(not given.has("north"), "no altar offers it")

func shot(n: String) -> void:
	for q in 2: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/cairn_%s.jpg" % [out, n], 0.85)

## Each age: how high and how far it bears him, and that he comes down unhurt.
func _road() -> void:
	for age: int in 3:
		await step(2)
		with("north", age, ["ironSword"])
		main.sky.hour = 11.0
		main.view.pitch = -0.1
		main.hero.place(Arena.at, PI)
		main.view.yaw = PI
		await step(10)
		var from: Vector3 = main.hero.p
		var hp := Fight.hp()
		main.hands.k.w = 1.0
		await step(10)
		Fight.dash()
		await step(3)
		want(RuneMoves.running("north"), "age %d: the road lies under him" % age)
		var top := 0.0
		var t := 0
		var feet := 0.0
		while RuneMoves.running("north") and t < 900:
			await step(1)
			t += 1
			top = maxf(top, main.hero.p.y - Land.height(main.hero.p.x, main.hero.p.z))
			feet = maxf(feet, absf(main.hero.p.y - RuneRoad.top()) if RuneRoad.on() and main.hero.ground else 0.0)
		var far := Vector2(main.hero.p.x - from.x, main.hero.p.z - from.z).length()
		want(top > [5.0, 9.0, 13.0][age] and absf(t * F - [4.0, 7.0, 10.0][age]) < 0.3, "it bore him %.1f s, %.0f m, %.1f m over the ground" % [t * F, far, top])
		want(feet < 0.12, "his feet are on it: %.3f m off at the most" % feet)
		main.hands.k.w = 0.0
		await until(func() -> bool: return main.hero.ground, 6.0)
		want(main.hero.ground and Fight.hp() >= hp, "and he comes down whole")
	# down when he looks down, let go with Q, caught in a fall, up out of the sea, a leap, a blow taken on it
	with("north", 2, ["ironSword"])
	main.hero.place(Arena.at, PI)
	await step(5)
	main.hero.p.y += 14.0
	main.hero.ground = false
	await step(20)
	main.view.yaw = 0.0
	main.view.pitch = 0.14
	main.hands.k.w = 1.0
	Fight.dash()
	await step(12)
	var y: float = main.hero.p.y
	want(main.hero.ground and y > Land.height(main.hero.p.x, main.hero.p.z) + 7.0, "it catches him in a fall")
	main.view.pitch = 0.7
	var was: Vector3 = main.hero.p
	await step(40)
	want(main.hero.p.y < y - 2.0, "down when he looks down: %.1f m in %.1f m" % [main.hero.p.y - y, Vector2(main.hero.p.x - was.x, main.hero.p.z - was.z).length()])
	main.view.pitch = 0.14
	y = main.hero.p.y
	main.hands.jump = true
	var high := 0.0
	for i in 60:
		await step(1)
		high = maxf(high, main.hero.p.y - RuneRoad.top())
	want(high > 1.9 and main.hero.ground, "he leaps %.1f m from it and lands on it" % high)
	Fight.dash()
	await step(3)
	want(not RuneMoves.running() and not main.hero.ground, "Q lets it go")
	main.hands.k.w = 0.0
	await until(func() -> bool: return main.hero.ground, 6.0)
	var w := _shore()
	with("north", 1, ["ironSword"])
	main.hero.place(w, 0.0)
	main.view.yaw = _open(w)
	await step(90)
	want(main.hero.swim, "he swims")
	main.hands.k.w = 1.0
	Fight.dash()
	await step(40)
	want(not main.hero.swim and main.hero.ground and main.hero.p.y > Sea.level(main.hero.p.x, main.hero.p.z), "and it lifts him out of the sea")
	await until(func() -> bool: return not RuneMoves.running(), 9.0)
	main.hands.k.w = 0.0
	want(Land.coast(main.hero.p.x, main.hero.p.z) > -14.0, "no further out than a swimmer goes: %.1f" % Land.coast(main.hero.p.x, main.hero.p.z))

func _film() -> void:
	for q: Array in [["day", 11.0], ["night", 23.5]]:
		await step(2)
		with("north", 1, ["ironSword"])
		Play.S.day.t = q[1]
		main.sky.hour = q[1]
		Arena.O.night = q[1] > 20.0
		main.hero.place(Arena.at, PI)
		main.view.yaw = PI
		main.view.pitch = 0.10
		main.hands.k.w = 1.0
		main.hands.k.shift = true
		await step(20)
		Fight.dash()
		await film("north_" + q[0], 8, 24, 1600, 900)
		main.hands.k.w = 0.0
		main.hands.k.shift = false
		await until(func() -> bool: return main.hero.ground and not RuneMoves.running(), 9.0)

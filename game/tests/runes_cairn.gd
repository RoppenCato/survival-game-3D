extends "res://tests/runes_look.gd"
## The rune of the cairn on Vardey, the Raven's Cloak: the scene there.   W=1600 H=900 GODOT="--fixed-fps 60" sh tools/run.sh bot=runes_cairn out=C:/folder [only=cairn,again] [clock=23]
## At home the mark is set by hand on an open place by the sea, with a cairn as high as a man; with water=north it is Vardey's own.

func _ready() -> void:
	if not Main.it.args.has("only"): Main.it.args.only = "cairn,again"
	super()

var _k := Vector2.ZERO

func _raise() -> void:
	Play.S.did.erase("rune:world")
	_bare()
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
	want(not Runes.has("raven"), "the rune is not his yet")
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
	want(Runes.on("raven"), "the rune is his, and active")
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
	want(not given.has("raven"), "no altar offers it")

func shot(n: String) -> void:
	for q in 2: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/cairn_%s.jpg" % [out, n], 0.85)

## One who had the cloak from before the cairn gave it: another lies there for him.
func _again() -> void:
	await step(5)
	Arena.here = false
	_raise()
	for id: String in ["height", "raven"]: Runes.learn(id)
	await tp(_k.x, _k.y + 1.5, _k.x, _k.y)
	await secs(1.0)
	await use("Lift the top stone")
	await secs(4.0)
	await idle()
	await use("Give it your blood")
	await until(func() -> bool: return Play.S.did.has("rune:world"), 14.0)
	want(Play.S.runes.size() == 3, "he gets another: %s" % [Play.S.runes.keys()])

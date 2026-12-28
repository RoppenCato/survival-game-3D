extends Bot
## What the cave costs the card, place by place along the way, a torch in his hand and the player's own eye going once round:
##   W=3440 H=1440 T=90 sh tools/run.sh bot=cave_cost most=85 out=C:/folder [only=fore,pool] [dress=1: also without what is laid in it] [rock=C:/old.gdshader: also with the rock's shader as it was]

const PLACES := {"in": [1, 12], "crack": [-10.5, 38], "fore": [2, 52], "down": [24, 61], "pool": [62, 47], "lair": [62, 29], "low": [69, 77], "deep": [50, 96], "west": [10, 96], "oak": [-32, 62]}

func play() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var id := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(id, true)
	await tp(Cave.MOUTH.out.x, Cave.MOUTH.out.z)
	await secs(2.5)
	Cave.enter()
	await secs(3.0)
	Play.S.torch_on = true
	Play.wear()
	var only: PackedStringArray = (main.args.get("only", "") as String).split(",", false)
	# what is held against what it was: without what is laid and the small beasts, and with the rock's shader of another day (rock=C:/file.gdshader)
	var ways := {"now": func(_on: bool) -> void: pass}
	if main.args.has("dress"): ways["bare"] = func(on: bool) -> void:
		Cave.it.dressed.visible = not on
	if main.args.has("rock"):
		var old := Shader.new()
		old.code = FileAccess.get_file_as_string(main.args.rock)
		var new_: Shader = Cave.it.rock_mat.shader
		ways["rock then"] = func(on: bool) -> void: Cave.it.rock_mat.shader = old if on else new_
		ways["all then"] = func(on: bool) -> void:
			Cave.it.rock_mat.shader = old if on else new_
			Cave.it.dressed.visible = not on
	var all := {}
	for k: String in PLACES:
		if only.size() and not k in only: continue
		await _round(id, PLACES[k], ways, k, all)
	for w: String in all: say("in the middle of all: %s %.2f ms" % [w, _mid(all[w])])

static func _mid(L: Array) -> float:
	var S := L.duplicate()
	S.sort()
	return S[S.size() / 2] if S.size() else 0.0

func _round(id: RID, p: Array, ways: Dictionary, name_: String, all: Dictionary) -> void:
	var x: float = Cave.AT.x + p[0]
	var z: float = Cave.AT.z + p[1]
	h().p = Vector3(x, Cave.height(x, z), z)
	h().v = Vector3.ZERO
	Play.S.hp = 100.0
	for b: Foe in Beasts.list: b.held = true
	main.view.yaw = 0.0
	main.view.pitch = 0.16
	for i in 20:
		main.step(0.016)
		await get_tree().process_frame
	var got := {}
	for w: String in ways: got[w] = []
	const PIECES := 16
	for i in PIECES:
		main.view.yaw = TAU * i / PIECES
		for turn in 3:                    # quickly after one another, so that whatever else the card is doing falls on all of them alike
			for w: String in ways:
				ways[w].call(true)
				for j in 4:
					main.step(0.004)
					await get_tree().process_frame
					if j > 1: got[w].append(RenderingServer.viewport_get_measured_render_time_gpu(id))
				ways[w].call(false)
	var t := "%-6s" % name_
	for w: String in ways:
		var L := []
		for i in PIECES: L.append(_mid(got[w].slice(i * 6, i * 6 + 6)))
		var sum := 0.0
		for v: float in L: sum += v
		t += "  %s %.2f (most %.2f)" % [w, sum / PIECES, L.max()]
		if w != "now":
			for i in PIECES: 
				if not all.has("now over " + w): all["now over " + w] = []
				all["now over " + w].append(_mid(got["now"].slice(i * 6, i * 6 + 6)) - L[i])
		else:
			if not all.has("now"): all["now"] = []
			all["now"].append_array(L)
	say(t)

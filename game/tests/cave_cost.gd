extends Bot
## What the cave costs the card, place by place along the way, a torch in his hand and the player's own eye going once round:
##   W=3440 H=1440 T=90 sh tools/run.sh bot=cave_cost most=85 out=C:/folder [only=fore,pool] [dress=1: each place also without what is laid in it]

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
	var dress: Node3D = Cave.it.get("dressed") if main.args.has("dress") else null
	var all := [0.0, 0.0]
	var n := 0
	for k: String in PLACES:
		if only.size() and not k in only: continue
		var p: Array = PLACES[k]
		var L := []
		for bare: bool in ([false, true] if dress else [false]):
			if dress: dress.visible = not bare
			L.append(await _round(id, p))
		if dress: dress.visible = true
		n += 1
		for i in L.size(): all[i] += L[i][0]
		say("%-6s card %.2f ms, most %.2f, %3.0f a second, code %.2f%s" % [k, L[0][0], L[0][1], L[0][2], L[0][3], "   bare %.2f, most %.2f" % [L[1][0], L[1][1]] if dress else ""])
	say("the middle of them: card %.2f ms%s" % [all[0] / n, "   bare %.2f" % (all[1] / n) if dress else ""])

func _round(id: RID, p: Array) -> Array:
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
	var g := 0.0
	var most := 0.0
	var code := 0.0
	const N := 180
	var t0 := Time.get_ticks_usec()
	for i in N:
		main.view.yaw = TAU * i / N
		var a := Time.get_ticks_usec()
		main.step(0.008)
		code += (Time.get_ticks_usec() - a) / 1000.0
		await get_tree().process_frame
		var c := RenderingServer.viewport_get_measured_render_time_gpu(id)
		g += c
		most = maxf(most, c)
	return [g / N, most, N * 1e6 / (Time.get_ticks_usec() - t0), code / N]

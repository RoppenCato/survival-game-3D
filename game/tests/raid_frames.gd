extends RaidBot
## The frame rate with a whole place awake and men at each other all round him, in real time, the eye going round:
##   W=3440 H=1440 T=160 sh tools/run.sh ground=raid place=vesterborg crew=12 hour=13 bot=raid_frames most=120 [out=C:/folder] [slow=1: tells of each slow frame]      (nobody else on the card)

func play() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	await secs(1.0)
	await _spell("asleep to him, by the ship", 4.0)
	# the whole crew within the walls, everyone awake
	var o := RaidSite._free(g + Vector2(0.0, 24.0), 8.0)      # in the open: the place itself may be a room
	for i in 60:
		if Houses.roof_over(o.x, o.y) == INF: break
		o = RaidSite._free(g + Vector2(randf_range(-12.0, 12.0), randf_range(12.0, 28.0)), 5.0)
	tp(o.x, o.y, g.x, g.y)
	for q: Fellow in Fellow.crew:
		var at := RaidSite._free(g + Vector2(randf_range(-9.0, 9.0), randf_range(14.0, 26.0)), 5.0)
		q.b.p = Vector3(at.x, Land.height(at.x, at.y), at.y)
	for m: RaidMen in Raid.fighters(): m.rouse_him(true)
	await _spell("the alarm", 4.0)
	await _spell("the fight", 9.0, true)
	await _spell("later", 6.0, true)
	say("standing: %d of theirs, %d of his" % [Raid.fighters().size(), Fellow.standing().size()])

func _spell(name_: String, s: float, shot := false) -> void:
	var L := PackedFloat32Array()
	var C := PackedFloat32Array()
	var card := 0.0
	var id := get_viewport().get_viewport_rid()
	var t0 := Time.get_ticks_usec()
	var t := t0
	var close := 0
	while t - t0 < s * 1e6:
		await get_tree().process_frame
		var u := Time.get_ticks_usec()
		var dt := (u - t) / 1e6
		t = u
		Play.S.hp = 100.0
		main.view.yaw += 0.7 * dt
		main.step(minf(dt, 0.05))
		L.append(dt * 1000.0)
		C.append((Time.get_ticks_usec() - u) / 1000.0)
		if main.args.has("slow") and dt > 0.025: say("    slow: %.0f ms at %.2f s of it; our code the frame before %.1f, this one %.1f; on the processor for drawing %.1f, setting up %.1f; sets of pipelines %s" % [dt * 1000.0, (u - t0) / 1e6, C[-2] if C.size() > 1 else 0.0, C[-1], RenderingServer.viewport_get_measured_render_time_cpu(id), RenderingServer.get_frame_setup_time_cpu(), [Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_MESH), Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SURFACE), Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_DRAW), Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SPECIALIZATION)]])
		card += RenderingServer.viewport_get_measured_render_time_gpu(id)
		close = maxi(close, Raid.fighters().filter(func(m: RaidMen) -> bool: return m.b.st in ["wind", "strike", "close"]).size())
	var n := L.size()
	L.sort()
	C.sort()
	say("%-28s %4.0f a second; middle %.1f ms, one in a hundred %.1f, worst %.1f, over 16 ms %d of %d; card %.1f, code %.1f (one in a hundred %.1f); %d of theirs in it at once" % [name_, n / s, L[n / 2], L[int(n * 0.99)], L[n - 1],
		Array(L).filter(func(x: float) -> bool: return x > 16.7).size(), n, card / n, C[n / 2], C[int(n * 0.99)], close])
	if shot and main.args.has("out"): await pic("frames_" + name_.replace(" ", "_"))

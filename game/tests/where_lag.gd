extends Bot
## Where a frame's time goes just now: the card, the drawing calls, the game's own code, the wait:   W=3440 H=1440 L=200 T=60 sh tools/run.sh bot=where_lag most=50 [scale=0.5]
func play() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	Play.chapter_one()
	if main.args.has("run"): 
		await _goes()
		return
	for s: float in [1.0, 0.67, 0.34]:
		get_viewport().scaling_3d_scale = s
		for q in [["steading", 0.0, 36.0], ["shore", -196.0, 10.0]]:
			await tp(q[1], q[2], 0.0, 0.0)
			for i in 20: await get_tree().process_frame
			var L := []
			var own := 0.0
			var cpu := 0.0
			var gpu := 0.0
			var t := Time.get_ticks_usec()
			while L.size() < 120:
				await get_tree().process_frame
				var u := Time.get_ticks_usec()
				L.append((u - t) / 1000.0)
				main.step(minf(0.05, (u - t) / 1e6))
				own += (Time.get_ticks_usec() - u) / 1000.0
				cpu += RenderingServer.viewport_get_measured_render_time_cpu(vp) + RenderingServer.get_frame_setup_time_cpu()
				gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp)
				t = u
			L.sort()
			say("at %.2f %-9s a frame %.1f ms (worst %.1f): card %.1f, drawing calls %.1f, the game's code %.1f" % [s, q[0], L[60], L[-1], gpu / 120.0, cpu / 120.0, own / 120.0])

## run=1: the game's own code and the drawing calls frame by frame while he sprints through the wood and turns about, the longest of them told with where it was
func _goes() -> void:
	var vp := get_viewport().get_viewport_rid()
	await tp(-190.0, 10.0, -100.0, 10.0)
	key(KEY_W)
	key(KEY_SHIFT)
	var L := []
	for i in 1500:
		await get_tree().process_frame
		var u := Time.get_ticks_usec()
		if i % 240 > 200: main.view.yaw += 0.04
		Play.S.st = 100.0
		main.step(1.0 / 60.0)
		L.append([(Time.get_ticks_usec() - u) / 1000.0, RenderingServer.viewport_get_measured_render_time_cpu(vp) + RenderingServer.get_frame_setup_time_cpu(), i, h().p.x, h().p.z])
	key(KEY_W, false)
	key(KEY_SHIFT, false)
	for q in [[0, "the game's code"], [1, "drawing calls"]]:
		L.sort_custom(func(a, b): return a[q[0]] > b[q[0]])
		say("%s: the middle %.1f ms, one in a hundred %.1f, the longest %s" % [q[1], L[750][q[0]], L[15][q[0]], ", ".join(L.slice(0, 5).map(func(r): return "%.1f (frame %d at %.0f, %.0f)" % [r[q[0]], r[2], r[3], r[4]]))])

extends Node
## Measures home water: the eye goes along a way at a given speed, two metres over the ground, and each stretch tells how even it went.
##   sh tools/run.sh tour="village:372,128>440,140;ford:0,0>600,55" speed=9 [clock=11]     a stretch: its name, then the places it goes by

var main: Node3D

func run(a: Dictionary) -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	main.sky.hour = float(a.get("clock", "11"))
	main.sky.pace = 0.0
	main.hud.visible = false
	main.free_eye = true
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	var speed := float(a.get("speed", "9"))
	for q in a.tour.split(";", false):
		var way: PackedVector2Array = []
		for p in q.split(":")[1].split(">"): way.append(Vector2(float(p.get_slice(",", 0)), float(p.get_slice(",", 1))))
		_eye(way[0], way[1] - way[0])
		var t0 := Time.get_ticks_usec()
		await get_tree().process_frame
		await get_tree().process_frame
		var land := (Time.get_ticks_usec() - t0) / 1000.0
		for i in 30: await get_tree().process_frame
		var T := []
		var making := 0.0
		var card := 0.0
		var had := Time.get_ticks_usec()
		for i in way.size() - 1:
			var l := way[i].distance_to(way[i + 1])
			var s := 0.0
			while s < l:
				_eye(way[i].lerp(way[i + 1], s / l), way[i + 1] - way[i])
				await get_tree().process_frame
				var now := Time.get_ticks_usec()
				T.append((now - had) / 1000.0)
				s += minf(0.1, (now - had) / 1e6) * speed
				had = now
				making = maxf(making, main.things.made_ms)
				card += RenderingServer.viewport_get_measured_render_time_gpu(vp)
		var n := T.size()
		card /= maxi(1, n)
		var slow := T.filter(func(t): return t > 16.0).size()
		T.sort()
		print("%s: %d fps, middle %.1f ms, one in a hundred %.1f, worst %.1f, over 16 ms: %d of %d; card %.1f; making at most %.1f; landing %.0f ms; %d things near, %.0f MB, card %.0f MB" % [q.split(":")[0],
			1000.0 / T[n / 2], T[n / 2], T[n * 99 / 100], T[-1], slow, n, card, making, land, main.things.rids.size(),
			OS.get_static_memory_usage() / 1e6, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1e6])

func _eye(p: Vector2, to: Vector2) -> void:
	var y := maxf(Land.height(p.x, p.y), 0.0) + 2.0
	main.cam.global_transform = Transform3D(Basis.from_euler(Vector3(-0.05, atan2(to.x, to.y) + PI, 0)), Vector3(p.x, y, p.y))
	RenderingServer.global_shader_parameter_set("uHero", Vector3(p.x, y - 2.0, p.y))

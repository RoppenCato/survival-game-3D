extends Bot
## The same picture drawn in each of the cheaper ways, for looking at side by side, and how long the frame of the change takes:   W=3440 H=1440 T=60 sh tools/run.sh bot=ab_look out=C:/folder [only=msaa2,scale77]
func play() -> void:
	var ab: Node = load("res://tests/ab.gd").new()
	ab.main = main
	Play.chapter_one()
	Play.S.day.t = 11.0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	await tp(0.0, 36.0, 0.0, 30.0)
	for i in 60:
		main.step(0.016)
		await get_tree().process_frame
	await _pic("full")
	for k in String(main.args.get("only", "scale85,scale77,scale67,msaa2,shadow2")).split(","):
		var L := []
		for on in [true, false, true]:
			var worst := 0.0
			ab._put(k, on)
			for i in 12:
				var t := Time.get_ticks_usec()
				main.step(0.0001)
				await get_tree().process_frame
				worst = maxf(worst, (Time.get_ticks_usec() - t) / 1000.0)
			L.append(worst)
		say("%s: the longest frame at each change %.1f, %.1f, %.1f ms" % [k, L[0], L[1], L[2]])
		await _pic(k)
		ab._put(k, false)
		for i in 5: await get_tree().process_frame
	ab.free()

func _pic(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [main.args.out, n])

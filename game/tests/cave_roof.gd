extends Bot
## The roof of the cave as he never sees it, with the dark taken away: pictures up ahead and up behind, every so many metres of the way and of what leads off it. For whatever hangs loose, gapes or is black.
##   W=1100 H=460 sh tools/run.sh bot=cave_roof out=C:/folder [every=9] [up=1.1] [part=0/2] most=50

func play() -> void:
	main.hud.visible = false
	main.free_eye = true
	await tp(Cave.MOUTH.out.x, Cave.MOUTH.out.z)
	await secs(1.0)
	Cave.enter()
	if not want(await until(func(): return Cave.inside() and UI.fading == null, 12.0), "he is in"): return
	for b: Foe in Beasts.list.duplicate(): Beasts.gone(b)
	Cave.it.wolves.clear()
	await secs(4.0)
	for k in 30: await get_tree().process_frame
	h().visible = false
	var every := float(main.args.get("every", 9.0))
	var up := float(main.args.get("up", 1.1))
	var part: PackedStringArray = str(main.args.get("part", "0/1")).split("/")
	var P: Array = Cave._plain.path.filter(func(q): return q[1] > 1.0)
	var spots := _along(P, every)
	spots.append_array(_along([[62, 45], [61, 38], [62, 31], [63, 24]], every))
	spots.append_array(_along([[29, 118], [33, 127], [38, 131.5], [47, 133.5], [58, 130], [66, 122], [69, 112], [62, 103]], every))
	for i in spots.size():
		if i % int(part[1]) != int(part[0]): continue
		var q: Array = spots[i]
		var x: float = Cave.AT.x + q[0].x
		var z: float = Cave.AT.z + q[0].y
		var y := Cave.height(x, z) + (0.9 if Cave.low(Vector3(x, 0, z), 0.0) else 1.6)
		h().p = Vector3(x, Cave.height(x, z), z)
		for back: int in 2:
			var d: Vector2 = q[1] * (-1.0 if back else 1.0)
			main.cam.global_position = Vector3(x, y, z)
			main.cam.look_at(Vector3(x + d.x, y + up, z + d.y))
			for k in 3:
				Cave.it.eye = -1.9      # what the eye makes out in the dark, some seventeen times over
				Cave.tick(0.016)
				main.light_up()
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%02d_%s_%d_%d.png" % [out, i, "b" if back else "a", roundi(q[0].x), roundi(q[0].y)])
	say("%d places looked up from" % spots.size())

func _along(P: Array, every: float) -> Array:
	var L := []
	var left := 0.0
	for i in range(1, P.size()):
		var a := Vector2(P[i - 1][0], P[i - 1][1])
		var b := Vector2(P[i][0], P[i][1])
		var long := a.distance_to(b)
		while left < long:
			L.append([a.lerp(b, left / long), (b - a).normalized()])
			left += every
		left -= long
	return L

extends Bot
## Pictures of a place at an hour, with its people about:   sh tools/run.sh bot=eyes out=C:/folder at="name:hour:x,z:look x,look z[:wait]; ..."
## or at="name:hour:@Dagny[/weave][:turn[:wait]]": before that person, whatever he is at (or at that work), the eye that far round him.

func play() -> void:
	main.hud.visible = false
	main.free_eye = true
	for one in main.args.at.split(";"):
		var q: PackedStringArray = one.strip_edges().split(":")
		Play.S.day.t = float(q[1])
		var wait := float(q[4]) if q.size() > 4 else 1.0
		var cam: Camera3D = main.cam
		if q[2].begins_with("@"):
			var who: Folk.Soul = Folk.by_name(q[2].substr(1).get_slice("/", 0))
			h().visible = false
			await tp(who.v.p.focus[0], who.v.p.focus[1])
			while not who.v.laid: await _pause()
			for s in who.v.who: Folk._stand_at(s, Folk._pick(s))
			if q[2].contains("/"):
				for s in who.v.spots:
					if s.work == q[2].get_slice("/", 1): Folk._stand_at(who, s)
			await _wait(wait)
			var a := who.yaw + (float(q[3]) if q.size() > 3 else 0.5)
			var c := Vector3(who.x, who.y, who.z)
			if who.spot and who.spot.bed: c = Vector3(who.spot.bed.x, who.y, who.spot.bed.z)
			cam.global_position = c + Vector3(sin(a) * 2.6, 1.75, cos(a) * 2.6)
			cam.look_at(c + Vector3(0, 0.6 if who.sits else 0.95, 0))
			say("%s %s: %s, sits %s, work %s, y %.2f" % [who.n, q[1], who.st, who.sits, who.spot.work if who.spot else "", who.y])
		else:
			var e := q[2].split_floats(",")
			var l := q[3].split_floats(",")
			await tp(e[0], e[1])
			var v = Village.place_at(e[0], e[1], 150)
			if v:
				for p in Folk._places:
					if p.i == int(v.i):
						while not p.laid: await _pause()
						for s in p.who: Folk._stand_at(s, Folk._pick(s))
			h().visible = false
			await _wait(wait)
			var y := maxf(Land.height(e[0], e[1]), Things.slab_at(e[0], e[1], h().p.y + 0.3))
			cam.global_position = Vector3(e[0], y + (e[2] if e.size() > 2 else 1.75), e[1])
			cam.look_at(Vector3(l[0], y + (l[2] if l.size() > 2 else 1.2), l[1]))
		main.sky.tick(0.0, true)
		main.light_up()
		for i in 6:
			Lights.tick(0.2)
			Folk.tick(0.05, h())
			main.things.tick(cam.global_position, true)
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out + "/" + q[0] + "_godot.png")

func _pause() -> void:
	await step(1)
	await get_tree().process_frame

func _wait(s: float) -> void:
	for i in int(s * 30.0): await step(1)

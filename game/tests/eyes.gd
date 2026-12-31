extends Bot
## Pictures of a place at an hour, with its people about:   sh tools/run.sh bot=eyes out=C:/folder at="name:hour:x,z:look x,look z[:wait]; ..."
## or at="name:hour:@Dagny[/weave][:turn[:wait]]": before that person, whatever he is at (or at that work), the eye that far round him.
## or at="name:hour:up,x,z,high:x,z,high": the eye and what it looks at so many metres over the ground (tools/looks.sh has the lists of views of the villages and towns).
## or at="name:hour:beside,cliff_1,19[,4]": one thing seen from below it, that many metres off; it says the "air,x,y,z:x,y,z" the same picture is had by after a change.

func play() -> void:
	main.hud.visible = false
	main.free_eye = true
	if main.args.has("season"):      # season=winter: the year turned, snow on the ground and the roofs; kind=snow for it falling as well
		Play.S.season = str(main.args.season)
		Sky3.set_season(str(main.args.season), true)
	if main.args.has("mended"):      # with mended=1 Arnor's house and the steading as they are when all is put right; mended=house only his own
		for m in Houses.mends:
			Houses.mended(m.i, true)
			if not Play.S.mend.has(m.i): Play.S.mend.append(m.i)
		for l in Build.lacks(): Build.place(l.k, l.x, l.y, l.z, l.get("a", 0.0))
		Houses.roofed(true)
		if main.args.mended != "house":
			Houses.it.mend_all(true)
			Play.S.seen.steading = 1
	for one in main.args.at.split(";"):
		var q: PackedStringArray = one.strip_edges().split(":")
		Play.S.day.t = float(q[1])
		var wait := float(q[4]) if q.size() > 4 else 1.0
		var cam: Camera3D = main.cam
		if q[2].begins_with("beside,"): q = _beside(q)
		if q[2].begins_with("his,"):
			await _his(q)
			continue
		if q[2].begins_with("up,"):      # "name:hour:up,x,z,high:x,z,high": both so high over the ground there
			var e := q[2].substr(3).split_floats(",")
			var l := q[3].split_floats(",")
			await tp(e[0], e[1])
			q[2] = "air,%f,%f,%f" % [e[0], maxf(0.0, Land.height(e[0], e[1])) + e[2], e[1]]
			q[3] = "%f,%f,%f" % [l[0], maxf(0.0, Land.height(l[0], l[1])) + l[2], l[1]]
		if q[2].begins_with("air,"):
			var from := q[2].substr(4).split_floats(",")
			var to := q[3].split_floats(",")
			await tp(from[0], from[2])
			h().visible = false
			await _wait(0.5)
			cam.global_position = Vector3(from[0], from[1], from[2])
			cam.look_at(Vector3(to[0], to[1], to[2]))
		elif q[2].begins_with("isle"):   # "name:hour:isle,3,90": on the beach of island 3 where one comes out walking that way from its middle, looking along it
			q = _beach(q)
		if q[2].begins_with("air,"): pass
		elif q[2].begins_with("@"):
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
			if q[2].begins_with("cave,"):   # in the cave: "name:hour:cave,x,z,height:x,z,height", in its own measure; with "torch" at the end he holds one
				await _in_cave(q)
				continue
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
		Land.tick(0.0, cam.global_position.x, cam.global_position.z)   # the grass reads the island the eye has come to
		main.sky.tick(0.0, true)
		main.light_up()
		for i in 6:
			Lights.tick(0.2)
			Folk.tick(0.05, h())
			main.things.tick(cam.global_position, true)
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out + "/" + q[0] + "_godot.png")
		if main.args.has("pace"): await _cost(q[0])

## "name:hour:his,x,z:look x,look z[:torch]": as the player sees it, he standing there, with his own eye behind him. In the cave "his,cave,x,z", all in its own measure.
func _his(q: PackedStringArray) -> void:
	var in_it := q[2].begins_with("his,cave,")
	var e := q[2].substr(9 if in_it else 4).split_floats(",")
	var l := q[3].split_floats(",")
	var by := Cave.AT if in_it else Vector3.ZERO
	if in_it and not Cave.inside():
		await tp(Cave.MOUTH.out.x, Cave.MOUTH.out.z)
		await _wait(2.5)
		Cave.enter()
		await _wait(3.0)
		Cave.it.eye = 1.0
	elif not in_it: await tp(e[0], e[1])
	Play.S.torch_on = q.size() > 4
	Play.wear()
	main.free_eye = false
	h().visible = true
	h().p = Vector3(by.x + e[0], Cave.height(by.x + e[0], by.z + e[1]) if in_it else Land.height(e[0], e[1]), by.z + e[1])
	h().yaw = atan2(l[0] - e[0], l[1] - e[1])
	main.view.yaw = h().yaw
	main.view.pitch = 0.16
	await _wait(2.0)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out + "/" + q[0] + "_godot.png")
	if main.args.has("pace"): await _cost(q[0])
	main.free_eye = true

func _beside(q: PackedStringArray) -> PackedStringArray:
	var v := q[2].split(",")
	var at := Things.thing(v[1], int(v[2])).at.origin
	var far := float(v[3]) if v.size() > 3 else 5.0
	var up := Land.normal(at.x, at.z)
	var away := Vector3(up.x, 0, up.z).normalized() if up.y < 0.995 else Vector3(0, 0, 1)
	var from := at + away.rotated(Vector3.UP, 0.5) * far + Vector3(0, far * 0.12, 0)
	from.y = maxf(from.y, maxf(Land.height(from.x, from.z), 0.0) + 1.0)
	var spec := "air,%.2f,%.2f,%.2f:%.2f,%.2f,%.2f" % [from.x, from.y, from.z, at.x, at.y, at.z]
	say("%s:%s:%s" % [q[0], q[1], spec])
	return PackedStringArray([q[0], q[1], spec.get_slice(":", 0), spec.get_slice(":", 1)])

func _pause() -> void:
	await step(1)
	await get_tree().process_frame

func _wait(s: float) -> void:
	for i in int(s * 30.0): await step(1)

## He stands a step aside of the eye, so that the light round him and his torch are there.
func _in_cave(q: PackedStringArray) -> void:
	if not Cave.inside():
		await tp(Cave.MOUTH.out.x, Cave.MOUTH.out.z)
		await _wait(2.5)
		Cave.enter()
		await _wait(3.0)
		Cave.it.eye = 1.0
	var e := q[2].substr(5).split_floats(",")
	var l := q[3].split_floats(",")
	var him := q[4].split_floats(",") if q.size() > 4 and q[4].contains(",") else e
	Play.S.torch_on = q.size() > 5
	h().p = Vector3(Cave.AT.x + him[0], Cave.height(Cave.AT.x + him[0], Cave.AT.z + him[1]), Cave.AT.z + him[1])
	h().yaw = atan2(l[0] - him[0], l[1] - him[1])
	h().visible = him != e
	Play.wear()
	await _wait(1.5)
	var cam: Camera3D = main.cam
	var y := Cave.height(Cave.AT.x + e[0], Cave.AT.z + e[1])
	cam.global_position = Vector3(Cave.AT.x + e[0], y + e[2], Cave.AT.z + e[1])
	cam.look_at(Vector3(Cave.AT.x + l[0], y + l[2], Cave.AT.z + l[1]))
	RenderingServer.global_shader_parameter_set("uHero", h().p)
	main.light_up()
	for i in 4:
		Cave.tick(0.016)
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out + "/" + q[0] + "_godot.png")
	if main.args.has("pace"): await _cost(q[0])

## With pace=1: three seconds of the game with the clock off its leash, seen from here, and what a frame took.
func _cost(name_: String) -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var L := PackedFloat32Array()
	var t0 := Time.get_ticks_usec()
	var t := t0
	while t - t0 < 3000000:
		main.step(0.008)
		await get_tree().process_frame
		var u := Time.get_ticks_usec()
		if t - t0 > 500000: L.append((u - t) / 1000.0)
		t = u
	L.sort()
	say("%s: %.0f a second, the quickest tenth %.1f ms (its own cost while others share the card), middle %.1f, one in a hundred %.1f, worst %.1f" % [name_, L.size() / 2.5, L[L.size() / 10], L[L.size() / 2], L[int(L.size() * 0.99)], L[-1]])

func _beach(q: PackedStringArray) -> PackedStringArray:
	var v := q[2].split(",")
	var l: Dictionary = Data.home().lands.filter(func(o): return int(o.id) == int(v[1]))[0]
	var a := deg_to_rad(float(v[2]))
	var out_ := Vector2(sin(a), cos(a))
	var at := Vector2(l.cx, l.cz)
	while Land.coast(at.x, at.y) > 5.0 or Vector2(at.x - l.cx, at.y - l.cz).length() < 4.0:
		at += out_ * 1.0
		if at.distance_to(Vector2(l.cx, l.cz)) > 700.0: break
	var to := at + out_.rotated(1.9) * 20.0
	say("%s: %s at %.0f %.0f" % [q[0], l.get("name", ""), at.x, at.y])
	return PackedStringArray([q[0], q[1], "%f,%f,2.2" % [at.x, at.y], "%f,%f,1.4" % [to.x, to.y]])

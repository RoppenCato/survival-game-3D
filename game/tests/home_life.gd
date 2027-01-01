extends Bot
## His people at his own home (src/hird_home.gd, src/home_life.gd, src/home_ground.gd): that they are about, that nobody stands in a door or in another, that they make room where he builds, come when they are
## called and take up their weapons when something hunts them, that nothing of his is moved or used, and what it costs.
##   T=900 L=600 LIGHT=1 GODOT="--headless --fixed-fps 60" sh tools/run.sh chapter=2 bot=home_life most=880                the start of chapter 2 with eight men
##   ... hird=0 (only Arnor), hird=3, save=C:/a/copy.save (a COPY of a save, laid among the trial saves), what=ground (what the home offers, and nothing more), what=cost
##   what=shots clock=12 out=C:/folder name=a      pictures of it at that hour (without --headless); eye="x,z,height,yaw,pitch,lens" from the stone, or near=gro one of them

static var _loaded := false
var s: Vector2

func _put_hird(n: int) -> void:
	for id: String in ["gro", "eskil", "sven", "hervor", "stig", "tola", "dunstan", "skuli", "signe", "hrafn", "vagn", "wilfred"].slice(0, n): Play.S.get_or_add("hird", {})[id] = {"n": 1, "day": 1}
	if n: Play.S.hird_home = 1

func play() -> void:
	if main.args.has("save") and not _loaded:
		_loaded = true
		Play.trial = true
		DirAccess.make_dir_recursive_absolute(Play.folder())
		var f := FileAccess.open(Play.path(74), FileAccess.WRITE)
		f.store_string(FileAccess.get_file_as_string(main.args.save))
		f.close()
		main.load_game(74)
		return
	s = HirdHome.stone()
	Weather.set_kind(main.args.get("sky", "clear"))
	_put_hird(int(main.args.get("hird", "8")))
	Play.S.day.t = float(main.args.get("clock", "8"))
	var h: Hero = main.hero
	var at := _beside(s, 9.0)
	h.place(Vector3(at.x, Land.height(at.x, at.y), at.y), 0.0)
	await secs(6.0)
	match main.args.get("what", "days"):
		"ground": _tells_ground()
		"shots": await _shots()
		"cost": await _cost()
		"acts": await _acts()
		_: await _days()

func _beside(p: Vector2, r: float) -> Vector2:
	for i in 24:
		var at := p + Vector2.from_angle(i * 2.4) * r
		if Land.height(at.x, at.y) > 0.6 and Things.near(at.x, at.y).is_empty() and Build.ceiling(at.x, at.y, Land.height(at.x, at.y) + 0.5) > 1e8: return at
	return p

func _tells_ground() -> void:
	var g := HirdHome.ground
	want(g != null, "his home is learnt")
	if g == null: return
	say("laid out by a worker in %.0f ms" % HomeGround.took)
	for k: String in g.has: say("%-8s %2d: %s" % [k, g.has[k].size(), ", ".join(g.has[k].slice(0, 7).map(func(p: Errand.Place) -> String: return "%.1f %.1f%s%s" % [p.x - s.x, p.z - s.y, "" if p.open else " in", (" " + p.thing.n) if p.thing else ""]))])
	if main.args.has("map"):      # map=4,-9: the squares one can stand on round there
		var m: PackedStringArray = main.args.map.split(",")
		say("doors %s" % str(g.net._doors.map(func(d: Vector3) -> Vector3: return d - Vector3(s.x, s.y, 0))))
		for j in range(-14, 15): print("".join(range(-16, 17).map(func(i: int) -> String: return "#" if not g.net.is_free(s.x + float(m[0]) + i * 0.5, s.y + float(m[1]) + j * 0.5) else ".")))
		var c := s + Vector2(float(m[0]), float(m[1]))      # and what stands close by its middle
		for w: Array in Things.walls_in(Rect2(c, Vector2.ZERO).grow(2.2)): say("wall %.1f %.1f to %.1f %.1f thick %.2f top %.1f foot %.1f" % [w[0] - s.x, w[1] - s.y, w[2] - s.x, w[3] - s.y, w[4], w[5], w[6]])
		for q: Array in Things.solids: if Vector2(q[0], q[1]).distance_to(c) < 2.5: say("solid %.1f %.1f, %.2f, %s" % [q[0] - s.x, q[1] - s.y, q[2], str(q.slice(3))])
		for q: Dictionary in Build.pieces: if Vector2(q.x, q.z).distance_to(c) < 2.5: say("piece %s %.1f %.1f y %.2f, land %.2f, a %.2f" % [q.k, q.x - s.x, q.z - s.y, q.y, Land.height(q.x, q.z), q.a])

func _who() -> String: return ", ".join(HirdHome.lives.values().map(func(l: HomeLife) -> String: return "%s %s %s%s" % [l.n, l.st, l.e.act if l.e.act else "lies" if l.lies else l.spot.is_ if l.spot else "-", (":" + l.shown()) if l.shown() else ""]))

## A day and a morning at twice the pace of the game's own (hours=26): every quarter of an hour what each is at, and every second whether anybody stands where nobody may.
func _days() -> void:
	_tells_ground()
	var g0 := str([Play.S.get("items"), Play.S.get("inv"),  Play.S.get("chests", {}), Build.pieces.size()])
	want(HirdHome.lives.has("arnor") == (main.smith.at in ["home", "forge"]), "Arnor lives here")
	want(HirdHome.lives.size() == Hird.all().size() + (1 if HirdHome.lives.has("arnor") else 0), "all of them are about: %s" % _who())
	var acts := {}
	var bad := {}
	var moved := {}
	var going := {}
	var stood := {}
	var steps_ := int(float(main.args.get("hours", "26")) * 96.0)
	for step_ in steps_:
		var was := {}
		for l: HomeLife in HirdHome.lives.values(): was[l.id] = l.here()
		Play.S.day.t += 0.5 / 95.0
		if Play.S.day.t >= 24.0:
			Play.S.day.t -= 24.0
			Play.S.day.n += 1
		await secs(0.5)
		var L: Array = HirdHome.lives.values()
		for l: HomeLife in L:
			var far: float = l.here().distance_to(was.get(l.id, l.here()))
			moved[l.id] = moved.get(l.id, 0.0) + far
			if far > 3.0 and l.f and not l.lies: bad.get_or_add("leapt %.1f m: %s %s" % [far, l.n, l.e.act], []).append(Play.S.day.t)
			if l.st == "stay" or l.here().distance_to(stood.get(l.id, Vector2.INF)) > 0.5:
				stood[l.id] = l.here()
				going[l.id] = 0.0
			going[l.id] += 0.5
			if going[l.id] == 8.0: bad.get_or_add("%s got no further for 8 s: %s, %s %s, from %.1f %.1f to %.1f %.1f, %.1f left; by him %s" % [l.n, l.st, l.e.act, l.spot.is_, l.x - s.x, l.z - s.y, l.spot.x - s.x, l.spot.z - s.y, l._left, L.filter(func(o: HomeLife) -> bool: return o != l and o.here().distance_to(l.here()) < 2.0).map(func(o: HomeLife) -> String: return "%s %s %.1f %.1f" % [o.n, o.e.act, o.x - s.x, o.z - s.y])], []).append(Play.S.day.t)
			if l.st == "stay" and l.e.act: acts.get_or_add(l.e.act, {})[l.n] = true
			if l.st != "stay" or l.lies: continue
			for o: HomeLife in L:
				if o != l and o.i < l.i and o.st == "stay" and not o.lies and o.here().distance_to(l.here()) < (0.42 if l.sits() else 0.55): bad.get_or_add("%s and %s stand in one another at %s, %s" % [l.n, o.n, l.e.act, o.e.act], []).append(Play.S.day.t)
			for d: Vector3 in HirdHome.ground.net._doors:
				var e := (l.here() - Vector2(d.x, d.y)).rotated(d.z)
				if absf(e.x) < 0.55 and absf(e.y) < 0.9: bad.get_or_add("%s stands in a door (%s, %s)" % [l.n, l.e.act, l.spot.is_ if l.spot else "-"], []).append(Play.S.day.t)
			if l.sits() and absf(l.y - l.lay - Land.height(l.x, l.z)) > 1.0: bad.get_or_add("%s sits %.2f over the land at %s" % [l.n, l.y - l.lay - Land.height(l.x, l.z), l.e.act], []).append(Play.S.day.t)
		if step_ % 48 == 0: say("%5.2f %s" % [Play.S.day.t, _who()])
	say("no way to: %s" % str(HirdHome.shut.map(func(q: Array) -> String: return "%s %.1f %.1f (%s)" % [q[0], q[1] - s.x, q[2] - s.y, q[3]])))
	for k: String in bad.keys(): if (" stand in one another" in k or " in a door" in k) and bad[k].size() < 3: bad.erase(k)      # they pass
	for k: String in bad: say("BAD %s (%d times, first at %.2f)" % [k, bad[k].size(), bad[k][0]])
	want(bad.is_empty(), "nobody stood where he should not, in %d half seconds" % steps_)
	say("errands: %s" % str(acts.keys().map(func(k: String) -> String: return "%s %s" % [k, "/".join(acts[k].keys())])))
	say("metres each has gone: %s" % moved)
	want(acts.size() >= mini(9, 5 + HirdHome.lives.size()), "%d different errands in that day" % acts.size())
	want(str([Play.S.get("items"), Play.S.get("inv"),  Play.S.get("chests", {}), Build.pieces.size()]) == g0, "nothing of his is gone or moved")
	await _makes_room()
	if Hird.all().size(): await _wanted()

func _makes_room() -> void:
	Play.S.day.n += 1
	Play.S.day.t = 10.0
	await secs(6.0)
	var L: Array = HirdHome.lives.values().filter(func(l: HomeLife) -> bool: return l.st == "stay")
	for i in 30:
		if L.size(): break
		await secs(1.0)
		L = HirdHome.lives.values().filter(func(l: HomeLife) -> bool: return l.st == "stay")
	if L.is_empty(): return want(false, "somebody stays anywhere")
	var l: HomeLife = L[0]
	var at := l.here()
	var act := l.e.act
	var n: int = HirdHome.ground.has.get("seat", []).size()
	Build.place("seat", at.x + 0.3, Land.height(at.x, at.y), at.y, 0.4)
	await secs(6.0)
	want(l.here().distance_to(at) > 1.2, "%s made room where a seat was set down (he was at %s): %.1f m off, %s %s" % [l.n, act, l.here().distance_to(at), l.st, l.spot.is_ if l.spot else "-"])
	want(HirdHome.ground.has.get("seat", []).size() > n, "and the seat is one of theirs now: %d, %d before" % [HirdHome.ground.has.get("seat", []).size(), n])
	var looks := false
	for i in 180:
		if looks: break
		await secs(0.5)
		looks = looks or HirdHome.lives.values().any(func(o: HomeLife) -> bool: return o.e.act == "h_new")
	want(looks or HirdHome.ground.wet or HirdHome.lives.size() < 3, "and somebody goes to look at it")

func _wanted() -> void:
	var h: Hero = main.hero
	Fellow.tell("with")
	await secs(1.0)
	want(Fellow.crew.all(func(f: Fellow) -> bool: return f.b.fig.held.values().all(func(n: Node3D) -> bool: return n.visible) and f.b.fig.held.size() == f.b.K.arms.size()), "called, each has his weapons in his hands again: %s" % str(Fellow.crew.map(func(f: Fellow) -> Array: return f.b.fig.held.keys())))
	await secs(8.0)
	want(Fellow.crew.filter(func(f: Fellow) -> bool: return f.b.d < 14.0).size() >= Fellow.crew.size() * 0.7, "and most of them are with him: %s" % str(Fellow.crew.map(func(f: Fellow) -> float: return snappedf(f.b.d, 0.1))))
	Fellow.tell("home")
	await secs(12.0)
	want(HirdHome.lives.values().all(func(l: HomeLife) -> bool: return not l.gone) and Fellow.crew.all(func(f: Fellow) -> bool: return f.b.fig.held.values().all(func(n: Node3D) -> bool: return not n.visible or HirdHome.lives[f.id].e.act != "")), "sent home, they go about again: %s" % _who())
	var f0: Fellow = Fellow.crew[0]
	var w := Beasts.make("wolf", f0.b.p.x + 7.0, f0.b.p.z + 2.0, {"once": true, "home": 0.0, "den": [[f0.b.p.x, f0.b.p.z]]})
	w.st = "close"
	var fought := false
	for i in 40:
		await secs(0.5)
		if not is_instance_valid(w) or not w.alive: break
		if w.st == "graze": w.st = "close"
		if Fellow.crew.any(func(f: Fellow) -> bool: return f.foe != null and f.b.fig.held.values().all(func(n: Node3D) -> bool: return n.visible)): fought = true
	want(fought, "a wolf on his ground: their weapons are out")
	if is_instance_valid(w): Beasts.gone(w)
	await secs(6.0)
	want(HirdHome.lives.values().all(func(l: HomeLife) -> bool: return not l.gone), "and afterwards they are at their own things: %s" % _who())
	# he goes away and comes home
	var from := h.p
	h.place(Vector3(s.x + 60.0, Land.height(s.x + 60.0, s.y), s.y), 0.0)
	await secs(28.0)
	for l: HomeLife in HirdHome.lives.values():      # he comes to where one of them is up and about
		if not l.lies: from = Vector3(l.x + 2.5, Land.height(l.x + 2.5, l.z), l.z)
	h.place(from, 0.0)
	await secs(1.2)
	want(HirdHome.lives.values().any(func(l: HomeLife) -> bool: return l.home_t > 0.0 or l.hailed), "he comes home, and somebody looks up")

func _cost() -> void:
	var frames := 0
	while HirdHome._felt >= 0 and frames < 9000:
		frames += 1
		await step(1)
	say("the ground was felt over in %d frames, a fifth of a millisecond each; %d squares" % [frames, HirdHome.ground.get_meta("feel").size()])
	await secs(5.0)
	var by := func(what: Callable, n: int) -> float:
		var sum := 0
		for i in n:
			var t0 := Time.get_ticks_usec()
			what.call()
			sum += Time.get_ticks_usec() - t0
			await get_tree().process_frame
		return sum / float(n) / 1000.0
	var dt := 1.0 / 60.0
	var bodies := func() -> void: for f: Fellow in Fellow.crew: f.b.tick(dt)
	say("HirdHome.tick with %d: %.3f ms a frame" % [HirdHome.lives.size(), await by.call(HirdHome.tick.bind(dt), 600)])
	for q: Array in [["doors", HirdHome._doors.bind(dt)], ["wanted", HirdHome._wanted], ["now", HirdHome._now.bind(dt, h())], ["talk", func() -> void: HomeTalk.tick(dt, HirdHome.lives.values())], ["arnor", HirdHome._arnor_goes.bind(dt)]]: say("  %s %.3f" % [q[0], await by.call(q[1], 200)])
	say("Arnor shown: %.3f" % await by.call(HirdHome.arnor_shown.bind(dt), 200))
	say("the bodies of %d at home, thought, moved and shown: %.3f ms a frame" % [Fellow.crew.size(), await by.call(bodies, 600)])
	Fellow.order = {"k": "with"}
	await secs(8.0)
	say("the same standing round him: %.3f" % await by.call(bodies, 600))

func _shots() -> void:
	main.free_eye = true
	main.hud.visible = main.args.has("hud")
	await secs(float(main.args.get("wait", "14")))
	for i in int(main.args.get("n", "1")):
		var near: String = main.args.get("near", "")
		if near:
			var l: HomeLife = HirdHome.lives.get(near)
			if l == null: return
			main.cam.fov = 40
			var a: float = l.yaw + float(main.args.get("turn", "0.7"))
			main.cam.global_position = Vector3(l.x + sin(a) * 3.6, l.y + 1.5, l.z + cos(a) * 3.6)
			main.cam.look_at(Vector3(l.x, l.y + 0.8, l.z))
		else:
			var e: PackedStringArray = main.args.get("eye", "18,16,7,225,-14,40").split(",")
			main.cam.fov = float(e[5])
			main.cam.global_position = Vector3(s.x + float(e[0]), Land.height(s.x, s.y) + float(e[2]), s.y + float(e[1]))
			main.cam.rotation = Vector3(deg_to_rad(float(e[4])), deg_to_rad(float(e[3]) - 180.0), 0.0)
		for j in 30: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var to := "%s/%s%s.png" % [out, main.args.get("name", "home"), "_%d" % i if main.args.has("n") else ""]
		get_viewport().get_texture().get_image().save_png(to)
		say("%s at %.1f: %s" % [to, Play.S.day.t, _who()])
		await secs(float(main.args.get("every", "10")))

## Each errand from near by, whoever it is: acts=h_spar,meal (all of what they may do here, if it does not say). Steps after the first are gone to at once: k=1.
func _acts() -> void:
	main.free_eye = true
	main.hud.visible = main.args.has("hud")
	var L: PackedStringArray = main.args.acts.split(",") if main.args.has("acts") else PackedStringArray(HomeHabits.MORE.keys())
	for n in L:
		for l: HomeLife in HirdHome.lives.values(): l.breaks()
		for l: HomeLife in HirdHome.lives.values(): l.t = 60.0
		if n == "h_new":
			var by := HirdHome.ground.net.place(HirdHome.ground.net.near(s.x - 7.0, s.y + 6.0, 6.0))
			var laid := Build.place("elmTable", by.x, Land.height(by.x, by.y), by.y, 0.3)
			await until(func() -> bool: return HirdHome.ground.has.has("new"), 20.0)
			say("new: %s, laid %s, places %d" % [HirdHome._new, laid != null, HirdHome.ground.has.get("new", []).size()])
			for l: HomeLife in HirdHome.lives.values(): l.breaks()
		var on: HomeLife = null
		for l: HomeLife in HirdHome.lives.values():
			if not n in l.e.can or main.args.has("who") and l.id != main.args.who: continue
			l.e.x = l.x
			l.e.z = l.z
			var p := Errand._begin(HirdHome.ground, l.e, n)
			for i in int(main.args.get("k", "0")):
				l.e.here = true
				p = Errand._go_on(HirdHome.ground, l.e, false)
			if p == null: continue
			l.spot = p
			l._moved(Vector2(p.x, p.z))
			if l.f: l.f.b.yaw = p.yaw
			else:
				l.a.yaw = p.yaw
				HirdHome._arnor_at = l.here()
			l._there()
			on = l
			break
		if on == null:
			say("nobody can: %s" % n)
			continue
		await secs(float(main.args.get("wait", "4")) if not n in HirdHome.PAIRS else 16.0)
		main.cam.fov = 34
		for i in int(main.args.get("n", "1")):
			var a: float = on.yaw + float(main.args.get("turn", "0.8"))
			var at := Vector3(on.x, on._level + 0.75, on.z)
			if on.e.mate: at = (at + Vector3(on.e.mate.who.x, on._level + 0.75, on.e.mate.who.z)) / 2.0
			main.cam.global_position = at + Vector3(sin(a) * 4.0, 1.1, cos(a) * 4.0)
			main.cam.look_at(at)
			for j in 4: await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/act_%s%s.png" % [out, n, "_%d" % i if i else ""])
			await secs(0.7)
		say("%s: %s, %s" % [n, on.n, on.shown()])

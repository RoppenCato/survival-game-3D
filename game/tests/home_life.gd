extends Bot
## His people at his own home (src/hird_home.gd, src/home_life.gd, src/home_ground.gd): that they are about, that nobody stands in a door or in another, that they make room where he builds, come when they are
## called and take up their weapons when something hunts them, that nothing of his is moved or used, and what it costs.
##   T=900 L=600 LIGHT=1 GODOT="--headless --fixed-fps 60" sh tools/run.sh chapter=2 bot=home_life most=880                the start of chapter 2 with eight men
##   ... hird=0 (only Arnor), hird=3, save=C:/a/copy.save (a COPY of a save, laid among the trial saves), what=ground (what the home offers, and nothing more), what=cost
##   ground=build houses=loft:-15:-9,farm:15:-12,cottage:2:16      a home of several houses, some of them with two storeys
##   what=shots clock=12 out=C:/folder name=a      pictures of it at that hour (without --headless); eye="x,z,height,yaw,pitch,lens" from the stone, or near=gro one of them

static var _loaded := false
var s: Vector2

func _put_hird(n: int) -> void:
	for id: String in ["gro", "eskil", "sven", "hervor", "stig", "tola", "dunstan", "skuli", "signe", "hrafn", "vagn", "wilfred"].slice(0, n): Play.S.get_or_add("hird", {})[id] = {"n": 1, "day": 1}
	if n: Play.S.hird_home = 1

## A home of several houses of those that stand built in tries_plans.gd, round a claim stone: houses=loft:-14:-10,farm:14:-12 (what, and how far east and south of it); with ground=build, the empty island.
func _put_houses() -> void:
	var o: Vector2 = Grounds.at if Grounds.on() else HirdHome.stone()
	if Ch1.land() == null: Build.place("claim3", o.x, Land.height(o.x, o.y), o.y, 0.0)
	for q: String in main.args.houses.split(","):
		var h := q.split(":")
		var T: Node = load("res://tests/tries_plans.gd").new()
		T.main = main
		T.call("_" + h[0])      # (it lays its rows round a middle of its own)
		T.O = Vector3(o.x + float(h[1]), 0.0, o.y + float(h[2]))
		T.O.y = Land.height(T.O.x, T.O.z) + 0.25
		T.stand_all()
		say("%s: %d pieces, %d not laid" % [h[0], T.rows.size(), T.lost])
		T.free()
	main.building(false)
	Grounds.part = null      # nobody lives on the building ground; as far as they know this is home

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
	if main.args.has("houses"): _put_houses()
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
		"night": await _night()
		"at": await _at()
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
	want(HirdHome.lives.size() == Hird.all().size() + HirdHome.MEN.filter(func(m: String) -> bool: return HirdHome.lives.has(m)).size(), "all of them are about: %s" % _who())
	var acts := {}
	var bad := {}
	var moved := {}
	var going := {}
	var stood := {}
	var level := {}
	var hangs := {}
	var beds := {}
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
			var y_: float = l.f.b.position.y if l.f else l.a.y
			if not l.lies and level.get(l.id, y_) - y_ > 0.9: bad.get_or_add("%s fell %.1f m at %.1f %.1f, %s %s" % [l.n, level[l.id] - y_, l.x - s.x, l.z - s.y, l.st, l.e.act], []).append(Play.S.day.t)
			if l.lies: level.erase(l.id)
			else: level[l.id] = y_
			var under := maxf(Land.height(l.x, l.z), Build.deck(l.x, l.z, y_ + 0.5))
			hangs[l.id] = hangs.get(l.id, 0) + 1 if not l.lies and not l.sits() and absf(y_ - under) > 0.3 else 0
			if hangs[l.id] == 4: bad.get_or_add("%s goes %.2f over what is under him at %.1f %.1f, %s" % [l.n, y_ - under, l.x - s.x, l.z - s.y, l.e.act], []).append(Play.S.day.t)
			if l.lies and l.t < 100.0 and is_instance_valid(l.fig):
				beds[l.n] = "%s%.1f %.1f" % ["a hide, " if l.spot.bed.get("hide") else "a bed, ", l.spot.bed.x - s.x, l.spot.bed.z - s.y]
				var no := _lies_ill(l)
				if no: bad.get_or_add("%s lies %s at %s" % [l.n, no, beds[l.n]], []).append(Play.S.day.t)
			if l.st == "stay" and l.e.act: acts.get_or_add(l.e.act, {})[l.n] = true
			if l.st != "stay" or l.lies: continue
			for o: HomeLife in L:
				if o != l and o.i < l.i and o.st == "stay" and not o.lies and o.here().distance_to(l.here()) < (0.42 if l.sits() else 0.55): bad.get_or_add("%s and %s stand in one another at %s, %s" % [l.n, o.n, l.e.act, o.e.act], []).append(Play.S.day.t)
			for d: Vector3 in HirdHome.ground.net._doors:
				var e := (l.here() - Vector2(d.x, d.y)).rotated(d.z)
				if absf(e.x) < 0.55 and absf(e.y) < 0.9: bad.get_or_add("%s stands in a door (%s, %s)" % [l.n, l.e.act, l.spot.is_ if l.spot else "-"], []).append(Play.S.day.t)
			if l.sits() and absf(l.y - l.lay - Land.height(l.x, l.z)) > 1.0: bad.get_or_add("%s sits %.2f over the land at %s" % [l.n, l.y - l.lay - Land.height(l.x, l.z), l.e.act], []).append(Play.S.day.t)
		if step_ % 48 == 0: say("%5.2f %s" % [Play.S.day.t, _who()])
	say("given up, somebody or something in the way: %s" % [HirdHome.missed])
	for k: String in HirdHome.missed: if HirdHome.missed[k] >= 4: bad["%s (of the whole world) was given up %d times: what stands there?" % [k, HirdHome.missed[k]]] = [Play.S.day.t]
	say("no way to: %s" % str(HirdHome.shut.map(func(q: Array) -> String: return "%s %.1f %.1f (%s)" % [q[0], q[1] - s.x, q[2] - s.y, q[3]])))
	for k: String in bad.keys(): if ("posed as one who stands" in k or "got no further" in k) and bad[k].size() < 2:      # once in a day he gives it up and goes elsewhere (ten men on hides round one fire leave little room)
		say("   for a moment: " + k)
		bad.erase(k)
	for k: String in bad.keys(): if (" stand in one another" in k or " in a door" in k) and bad[k].size() < 3: bad.erase(k)      # they pass
	for k: String in bad: say("BAD %s (%d times, first at %.2f)" % [k, bad[k].size(), bad[k][0]])
	want(bad.is_empty(), "nobody stood where he should not, in %d half seconds" % steps_)
	say("slept: %s" % beds)
	say("errands: %s" % str(acts.keys().map(func(k: String) -> String: return "%s %s" % [k, "/".join(acts[k].keys())])))
	say("metres each has gone: %s" % moved)
	want(acts.size() >= mini(9, 5 + HirdHome.lives.size()), "%d different errands in that day" % acts.size())
	want(str([Play.S.get("items"), Play.S.get("inv"),  Play.S.get("chests", {}), Build.pieces.size()]) == g0, "nothing of his is gone or moved")
	await _makes_room()
	if Hird.all().size(): await _wanted()

## What is round one point of his ground: the squares his people may stand on (., # shut), how high it is there, what walls and posts are laid, and one sent there. at=17.7,-11.1
func _at() -> void:
	var q: PackedStringArray = str(main.args.get("at", "0,0")).split(",")
	var m := s + Vector2(float(q[0]), float(q[1]))
	await secs(6.0)
	var net: Net = HirdHome.ground.net
	for j in range(-8, 9):
		var row := ""
		for i in range(-8, 9):
			var c := m + Vector2(i, j) * 0.25
			row += " %s%5.2f" % ["." if net.is_free(c.x, c.y) else "#", Build.deck(c.x, c.y, Land.height(c.x, c.y) + 1.0) - Land.height(m.x, m.y)]
		say("%6.2f |%s" % [m.y + j * 0.25 - s.y, row])
	for w: Array in Things.walls_in(Rect2(m - Vector2(1.5, 1.5), Vector2(3, 3))): say("   wall %.2f %.2f to %.2f %.2f, thick %.2f, %.2f to %.2f" % [w[0] - s.x, w[1] - s.y, w[2] - s.x, w[3] - s.y, w[4], w[5] - Land.height(m.x, m.y), w[6] - Land.height(m.x, m.y)])
	for b: Dictionary in Build.pieces: if Vector2(b.x, b.z).distance_to(m) < 2.0: say("   piece %s %.2f %.2f, %.2f up" % [b.k, b.x - s.x, b.z - s.y, b.y - Land.height(m.x, m.y)])
	for k: String in HirdHome.ground.has: for p: Errand.Place in HirdHome.ground.has[k]: if Vector2(p.x, p.z).distance_to(m) < 1.2: say("   post %s %.2f %.2f, from %s" % [k, p.x - s.x, p.z - s.y, p.from - s if p.from != Vector2.INF else "-"])
	var l: HomeLife = HirdHome.lives.values().filter(func(o: HomeLife) -> bool: return o.f != null)[0]
	l.breaks()
	var to := Errand.Place.new()
	to.x = m.x
	to.z = m.y
	to.is_ = "gate"
	to.more = {"t": 30.0}
	l.sets_out(to, null)
	for i in 240:
		await secs(0.25)
		if l.spot != to: break
		if l.here().distance_to(m) < 2.5 and i % 2 == 0: say("   %s %s at %.2f %.2f, %.2f up, held %.1f, to %.2f %.2f" % [l.n, l.st, l.x - s.x, l.z - s.y, l.f.b.p.y - Land.height(m.x, m.y), l._held, l._before(to).x - s.x, l._before(to).y - s.y])
		if l.st == "stay": break

## Only the going to bed: where each lies, and whether he lies well. clock=23.3 wait=50
func _night() -> void:
	await secs(float(main.args.get("wait", "50")))
	for l: HomeLife in HirdHome.lives.values(): say("%s %s: %s %s%s" % [l.n, "lies" if l.lies else l.st + " " + l.spot.is_ if l.spot else "", "a hide" if l.lies and l.spot.bed.get("hide") else l.spot.bed.k if l.lies else "", "%.1f %.1f, feet to %.2f" % [l.spot.bed.x - s.x, l.spot.bed.z - s.y, l.spot.bed.a] if l.lies else "", " BAD " + _lies_ill(l) if l.lies and _lies_ill(l) else ""])
	for l: HomeLife in HirdHome.lives.values(): if l.lies: say("   %s: feet %s, head %s" % [l.n, _lie_of(l).origin - Vector3(s.x, 0, s.y), _lie_of(l) * Vector3(0, 1.7, 0) - Vector3(s.x, 0, s.y)])

## Where his last pose has him, seen or not: one out of the picture is left where his feet stood until somebody looks (Foe._show_man).
func _lie_of(l: HomeLife) -> Transform3D:
	var m := Man.of(l.fig)
	return Transform3D(Basis.from_euler(Vector3(m.tilt, m.yaw, m.roll)), m.p)

## In a wall, in something, in the air or under the ground; "" if he lies as he should. A bed is measured from its top.
func _lies_ill(l: HomeLife) -> String:
	if Man.of(l.fig).clip != "lie": return "posed as one who stands"      # he has just lain down and nobody sees him: his next pose is up to a sixth of a second off
	var T := _lie_of(l)
	for i in 5:
		var p := T * Vector3(0, 0.1 + 0.4 * i, 0)
		var at := Vector2(p.x, p.z)
		for w: Array in Things.walls_in(Rect2(at, Vector2.ZERO).grow(1.5)):
			if w[5] > p.y + 0.12 and w[6] < p.y + 0.3 and at.distance_to(Geometry2D.get_closest_point_to_segment(at, Vector2(w[0], w[1]), Vector2(w[2], w[3]))) < w[4] + 0.12: return "with his %s in a wall %s" % [["feet", "shins", "thighs", "breast", "head"][i], str([w[0] - s.x, w[1] - s.y, w[2] - s.x, w[3] - s.y, w[4], w[5] - p.y, w[6] - p.y].map(func(v: float) -> float: return snappedf(v, 0.01)))]
		if not l.spot.bed.get("hide"): continue
		for q: Array in Things.near(at.x, at.y):
			if at.distance_to(Vector2(q[0], q[1])) < q[2] + 0.1 and q[3] > p.y + 0.15 and q[4] < p.y + 0.3 and not (q.size() > 5 and str(q[5]) in ["arnor", "folk"]): return "in something %s" % str(q)
		var over := p.y - maxf(Land.height(p.x, p.z), Build.deck(p.x, p.z, p.y + 0.35))
		if over < 0.0 or over > 0.32: return "%.2f over the ground" % over
	return ""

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
	for q: Array in [["doors", HirdHome._doors.bind(dt)], ["wanted", HirdHome._wanted], ["now", HirdHome._now.bind(dt, h())], ["talk", func() -> void: HomeTalk.tick(dt, HirdHome.lives.values())], ["arnor", HirdHome._man_goes.bind(HirdHome.ARNOR, dt)]]: say("  %s %.3f" % [q[0], await by.call(q[1], 200)])
	say("Arnor shown: %.3f" % await by.call(HirdHome.shown.bind(HirdHome.ARNOR, dt), 200))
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
			var those := HirdHome.lives.values().filter(func(o: HomeLife) -> bool: return o.load == "torch" if near == "watch" else o.lies and o.spot.bed.get("hide", false))      # near=watch: he who keeps awake; near=hide: each who lies on one, in turn
			if l == null and those.size(): l = those[i % those.size()]
			if l == null:
				say("nobody yet at %.1f: %s" % [Play.S.day.t, _who()])
				await secs(3.0)
				continue
			main.cam.fov = 40
			var a: float = l.yaw + float(main.args.get("turn", "0.7"))
			main.cam.global_position = Vector3(l.x + sin(a) * 3.6, l.y + 1.5, l.z + cos(a) * 3.6)
			main.cam.look_at(Vector3(l.x, l.y + (0.8 if near != "watch" else 1.1), l.z))
			if near == "hide":
				var a_: float = l.spot.bed.a + PI / 2.0 * (1.0 if i / those.size() % 2 == 0 else -1.0)
				main.cam.global_position = Vector3(l.spot.bed.x + sin(a_) * 3.0, l.spot.bed.y + 0.9, l.spot.bed.z + cos(a_) * 3.0)
				main.cam.look_at(Vector3(l.spot.bed.x, l.spot.bed.y + 0.15, l.spot.bed.z))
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
				HirdHome._put_at[HirdHome.ARNOR] = l.here()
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

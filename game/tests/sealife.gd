extends "res://tests/wayne1.gd"
## What he meets on the long rows (deep.gd, skerry.gd, rowers.gd): the skerry he lands on, the seals and cormorants there, the boat with men in it, what drifts.
##   sh tools/run.sh bot=sealife only=rock,beasts,rower,adrift,meter out=C:/folder [clock=11] [i=0]      which skerry
const OPEN := Vector3(1060.0, -120.0, -2.4)      ## open water, and the way that is clear
const ALL := ["rock", "beasts", "rower", "adrift"]

func play() -> void:
	frame = 1
	every = 0.0
	Play.trial = true
	for p in (main.args.get("only", ",".join(ALL)) as String).split(","):
		say("== " + p)
		await call("_" + p)

func _afloat(x: float, z: float, yaw: float) -> void:
	main.free_eye = false
	h().fixed = null
	Play.chapter_one()
	Play.S.day.t = float(main.args.get("clock", "11"))
	Play.S.seen.landed = 1
	Play.settle()
	for i in 600:      # open water nearest that place
		var q := Vector2(x, z) + Vector2(sin(i * 2.4), cos(i * 2.4)) * sqrt(i) * 3.0
		if Land.coast(q.x, q.y) < -7.0:
			x = q.x
			z = q.y
			break
	Play.S.boat = {"x": x, "z": z, "yaw": yaw}
	Boat.start_over()
	await tp(x, z)
	Boat.board()
	await secs(1.2)
	say("aboard %d, %.0f m off shore, %.1f deep" % [Play.S.aboard, -Land.coast(x, z), -Land.height(x, z)])

func _eye(at: Vector3, to: Vector3) -> void:
	main.free_eye = true
	main.cam.look_at_from_position(at, to)

func _snap(n: String) -> void:
	if out == "": return
	for i in 3: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n])

func _the() -> Dictionary: return Skerry.list[int(main.args.get("i", "0"))]

func _rock() -> void:
	var s := _the()
	await _afloat(s.x + 44.0, s.z + 8.0, -1.7)
	want(Land.height(s.x, s.z) > 0.8, "rock stands %.1f m out of the sea" % Land.height(s.x, s.z))
	want(Land.land_at(s.x, s.z) == Land.isles[Skerry.FIRST + int(s.i)], "it is an island of its own")
	key(KEY_W)
	var t := 0
	while t < 900 and label() == "(nothing)" and Boat.b.on < 0.004:
		t += 1
		key(KEY_A, wrapf(atan2(s.x - Boat.b.x, s.z - Boat.b.z) - Boat.b.yaw, -PI, PI) > 0.08)
		key(KEY_D, wrapf(atan2(s.x - Boat.b.x, s.z - Boat.b.z) - Boat.b.yaw, -PI, PI) < -0.08)
		await step()
	for k in [KEY_W, KEY_A, KEY_D]: key(k, false)
	await secs(1.5)
	say("she lies %.1f m from the shore, prompt '%s'" % [Land.coast(Boat.b.x, Boat.b.z), label()])
	await _snap("run_on")
	want(await use("Step ashore"), "he steps ashore")
	await secs(1.0)
	want(not Play.S.aboard and Skerry.under(h().p.x, h().p.z), "and stands on it at %.2f m" % h().p.y)
	var G := Things.grow.filter(func(g): return int(g.id) >= Skerry.IDS and int(g.l) == Skerry.FIRST + int(s.i))
	want(G.size() >= 2, "%d things washed ashore" % G.size())
	for g in G:
		await tp(g.x + 0.9, g.z + 0.5, g.x, g.z)
		await secs(0.4)
		var had: int = Play.count("wood") + Play.count("flint")
		if want(label() != "(nothing)", "over the %s it says '%s'" % [g.k, label()]):
			tap(KEY_E)
			await secs(1.2)
			want(Play.count("wood") + Play.count("flint") > had and Play.S.gone.has(g.id), "and it is his")
	await tp(s.x, s.z, s.x + 5.0, s.z)
	await secs(1.0)
	main.view.pitch = 0.3
	await _snap("on_it")

func _beasts() -> void:
	var s := _the()
	await _afloat(s.x + 42.0, s.z + 34.0, -2.3)
	await secs(4.0)
	say("%d seals, %d cormorants" % [s.seals.size(), s.shags.size()])
	want(s.seals.size() > 1 and s.shags.size() > 1, "they are there")
	await _snap("off")
	var q: Skerry.Seal = s.seals[0]
	for k in mini(3, s.seals.size()):
		q = s.seals[k]
		var o := Vector2(h().p.x - q.x, h().p.z - q.z).normalized().rotated(0.5) * 4.2
		_eye(Vector3(q.x + o.x, q.y + 1.1, q.z + o.y), Vector3(q.x, q.y + 0.35, q.z))
		await _snap("seal%d" % k)
	for k in mini(4, s.shags.size()):
		var b: Skerry.Shag = s.shags[k]
		var o := Vector2(sin(b.yaw + 0.7), cos(b.yaw + 0.7)) * 3.0
		_eye(Vector3(b.x + o.x, b.y + 0.9, b.z + o.y), Vector3(b.x, b.y + 0.5, b.z))
		await _snap("shag%d" % k)
	main.free_eye = false
	# in towards them
	q = s.seals[0]
	var gone := func() -> int: return s.seals.filter(func(e): return e.st != "lie").size()
	key(KEY_W)
	var n := 0
	for t in 1500:
		var d := wrapf(atan2(q.x - Boat.b.x, q.z - Boat.b.z) - Boat.b.yaw, -PI, PI)
		key(KEY_A, d > 0.08)
		key(KEY_D, d < -0.08)
		await step()
		if gone.call() > n:
			n = gone.call()
			var e: Skerry.Seal = s.seals.filter(func(w): return w.st != "lie")[n - 1]
			say("one goes at %.0f m, %.0f m off the rock" % [dist(e.x, e.z), -Land.coast(h().p.x, h().p.z)])
			if n == 1:
				for w in 5:
					await secs(0.8)
					var o := Vector2(h().p.x - e.x, h().p.z - e.z).normalized().rotated(1.1) * 5.0
					_eye(Vector3(e.x + o.x, maxf(e.y, 0.0) + 1.0, e.z + o.y), Vector3(e.x, maxf(e.y, 0.0) + 0.2, e.z))
					await _snap("goes%d" % w)
				main.free_eye = false
		if Boat.b.on > 0.004: break
	for k in [KEY_W, KEY_A, KEY_D]: key(k, false)
	await secs(1.0)
	want(s.seals.all(func(e): return e.st != "lie") or n > 0, "%d of %d have gone into the water" % [n, s.seals.size()])
	want(s.shags.any(func(b): return b.st != "sit"), "a cormorant has flown")
	await _snap("flown")
	if await until(func(): return s.seals.any(func(e): return e.st == "swim" and e.life > 2.0), 25.0):
		var e: Skerry.Seal = s.seals.filter(func(w): return w.st == "swim" and w.life > 2.0)[0]
		say("a head looks up %.0f m off" % dist(e.x, e.z))
		look(e.x, e.z)
		await _snap("head")
		var o := Vector2(h().p.x - e.x, h().p.z - e.z).normalized().rotated(0.4) * 4.0
		_eye(Vector3(e.x + o.x, 0.9, e.z + o.y), Vector3(e.x, 0.1, e.z))
		await _snap("head_near")
		main.free_eye = false
	else: say("!! no seal looked up")
	for k in 40:
		if s.shags.any(func(b): return b.st == "fly" and -b.t > 1.0): break
		await step(2)
	for b in s.shags:
		if b.st == "fly":
			var o := Vector2(sin(b.yaw + 1.3), cos(b.yaw + 1.3)) * 5.0
			_eye(Vector3(b.x + o.x, b.y + 0.5, b.z + o.y), Vector3(b.x, b.y, b.z))
			await _snap("flies")
			break
	main.free_eye = false

## Another boat comes by: how near, and whether they lift a hand.
func _rower() -> void:
	for fish in [false, true]:
		await _afloat(OPEN.x, OPEN.y, OPEN.z)
		var n := "fish" if fish else "row"
		var t0 := Time.get_ticks_usec()
		var there := Rowers.send(fish, 150.0)
		t0 = Time.get_ticks_usec() - t0
		if not want(there, "there is water for them, set out in %.1f ms" % (t0 / 1000.0)): continue
		var R := Rowers.it
		key(KEY_W)
		var least := 1e9
		var hand := false
		var shot := 0
		for t in 2400:
			await step()
			var d := Rowers.far()
			least = minf(least, d)
			if d < 40.0 and shot == 0:
				shot = 1
				look(R.b.x, R.b.z)
				await _snap(n + "_40")
			if R._up > 0.9 and not hand:
				hand = true
				say("a hand goes up at %.0f m" % d)
				look(R.b.x, R.b.z)
				await _snap(n + "_hail")
				var q := R.b.beside(3.0 * (1.0 if randf() < 0.5 else -1.0), 1.4)
				_eye(Vector3(q.x, 1.9, q.y), Vector3(R.b.x, 0.7, R.b.z))
				await _snap(n + "_near")
				q = R.b.beside(-2.4, -2.9)
				_eye(Vector3(q.x, 1.7, q.y), R.b.at() * Vector3(0, 0.7, -0.3))
				await _snap(n + "_stern")
				q = R.b.beside(1.0, 2.6)
				_eye(Vector3(q.x, 1.7, q.y), R.b.at() * Vector3(0, 0.8, -0.6))
				await _snap(n + "_bow")
				main.free_eye = false
			if Rowers.gone_by() and d > 60.0: break
		key(KEY_W, false)
		want(least > 3.5 and least < 22.0, "%s: they pass at %.1f m" % [n, least])
		want(hand, "and lift a hand")
		R._end()

## What drifts: each kind near and from the boat, and that it is his when he comes over it.
func _adrift() -> void:
	await _afloat(OPEN.x, OPEN.y, OPEN.z)
	for k in Deep.DRIFT.kinds.size():
		Deep.call_drift(k, 12.0)
		await secs(1.0)
		var f: Dictionary = Deep._drift[-1]
		await _snap("adrift%d_boat" % k)
		_eye(Vector3(f.x + 1.6, 1.5, f.z + 2.2), Vector3(f.x, 0.0, f.z))
		await _snap("adrift%d" % k)
		main.free_eye = false
		var had := {}
		for s in Play.S.slots: if s != null: had[s.it] = had.get(s.it, 0) + int(s.n)
		key(KEY_W)
		var n := Deep._drift.size()
		await until(func(): return Deep._drift.size() < n, 12.0)
		key(KEY_W, false)
		var got := []
		for s in Play.S.slots:
			if s != null and int(s.n) != had.get(s.it, 0): got.append("%s %d" % [s.it, int(s.n) - had.get(s.it, 0)])
		want(got.size() > 0, "%s gives %s" % [Deep.DRIFT.kinds[k].n, got])

## What it takes of the card and the processor, with it and without by turns:   only=card (never while others run)
func _card() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	var s := _the()
	await _afloat(OPEN.x, OPEN.y, OPEN.z)
	await _turns("nothing near", func(on): Skerry.it.visible = on)
	_times("nothing near")
	await _afloat(s.x + 30.0, s.z + 16.0, atan2(-30.0, -16.0))
	look(s.x, s.z)
	await secs(1.0)
	await _turns("a skerry 34 m off, before him", func(on):
		Skerry.it.visible = on
		Skerry._seals.mi.layers = 1 if on else 0
		Skerry._shags.mi.layers = 1 if on else 0)
	_times("a skerry")
	await _afloat(OPEN.x, OPEN.y, OPEN.z)
	if Rowers.send(false, 60.0):
		for t in 600:
			await step()
			if Rowers.far() < 16.0: break
		look(Rowers.x(), Rowers.z())
		await step(4)
		await _turns("a boat with two in it %.0f m off" % Rowers.far(), func(on): Rowers.it.visible = on)
		_times("the boat")

func _turns(what: String, set_: Callable) -> void:
	var vp := get_viewport().get_viewport_rid()
	var got := {true: [], false: []}
	for r in 24:
		var on := r % 2 == 0
		set_.call(on)
		for i in 5: await get_tree().process_frame
		for i in 12:
			await get_tree().process_frame
			got[on].append(RenderingServer.viewport_get_measured_render_time_gpu(vp))
	set_.call(true)
	for k in got: got[k].sort()
	var n: int = got[true].size()
	say("%s: the card %.2f ms with, %.2f without (the middle one of %d); the quickest tenth %.2f and %.2f" % [what, got[true][n / 2], got[false][n / 2], n, got[true][n / 10], got[false][n / 10]])

func _times(what: String) -> void:
	for q in [["Skerry", func(): Skerry.tick(0.0001)], ["Rowers", func(): Rowers.tick(0.0001)], ["Deep, all of it", func(): Deep.tick(0.0001)]]:
		var t := Time.get_ticks_usec()
		for i in 100: q[1].call()
		say("   %s: %s takes %.3f ms of the processor" % [what, q[0], (Time.get_ticks_usec() - t) / 100000.0])

## Winter: what lies frozen in, met on foot; and a skerry in the ice. By skerry 1 the ice is thin all round and nothing lies there, as it should be.   only=ice
func _ice() -> void:
	var s := _the()
	Play.S.aboard = 0      # out of the boat the part before left him in
	h().fixed = null
	Play.S.season = "winter"
	Sky3.own_season = ""
	Sky3.set_season("winter", true)
	await secs(1.0)
	Ice.settle()
	await tp(s.x + 34.0, s.z + 30.0, s.x, s.z)
	await secs(2.0)
	want(Ice.over(), "he stands on the ice, %.2f thick" % Ice.at(h().p.x, h().p.z))
	want(s.seals.is_empty(), "and nobody lies on the rock")
	await _snap("ice_rock")
	Deep._gone = 0.0
	Deep._next = 30.0
	var from: Vector3 = h().p
	look(h().p.x + 90.0, h().p.z + 20.0)
	var go := false
	for t in 120 * 30:      # as one who heeds it: he stands still when it creaks, and goes on when it is quiet
		if Deep._drift.size() or h().swim: break
		if go and Ice.strain > 0.5 or not go and Ice.strain < 0.15:
			go = not go
			key(KEY_W, go)
		await step()
	if s.i == 1 and Deep._drift.is_empty(): say("thin ice all round: nothing lies ahead after %.0f m" % from.distance_to(h().p))
	elif want(Deep._drift.size() > 0, "something lies ahead after %.0f m" % from.distance_to(h().p)):
		var f: Dictionary = Deep._drift[0]
		say("%s, %.0f m off" % [Deep.DRIFT.kinds[f.k].n, dist(f.x, f.z)])
		_stop_all()
		await tp(f.x + 5.0, f.z + 2.0, f.x, f.z)
		await secs(0.5)
		_eye(Vector3(f.x + 2.4, 1.9, f.z + 2.8), Vector3(f.x, 0.1, f.z))
		await _snap("ice_lies")
		main.free_eye = false
		key(KEY_W)
		await until(func(): return Deep._drift.is_empty() or h().swim, 6.0)
		want(not h().swim, "the ice carries him to it, %.2f thick" % Ice.at(f.x, f.z))
		want(Deep._drift.is_empty(), "he has it: %s" % [Play.S.slots.filter(func(q): return q != null).map(func(q): return "%s %d" % [q.it, int(q.n)])])
	_stop_all()

func _stop_all() -> void:
	for k in [KEY_W, KEY_A, KEY_D, KEY_SHIFT]: key(k, false)

## Whether a skerry lies in the way: straight from every island and jetty to every other, where nothing but water lies between.   only=ways
func _ways() -> void:
	var lands: Array = Data.home().lands
	var L := [Vector2(288, 90) if Waters.world == "" else _side(lands[1], lands[0])]      # the big island's beach, where he first lands
	for v: Dictionary in Village.places: if v.get("pier"): L.append(Vector2(v.pier.x, v.pier.z))
	var W := []
	for a in lands.size():
		for b in range(a + 1, lands.size()): W.append([_side(lands[a], lands[b]), _side(lands[b], lands[a])])
		for q: Vector2 in L: if Vector2(lands[a].cx, lands[a].cz).distance_to(q) > lands[a].r + 30.0: W.append([_side(lands[a], {"cx": q.x, "cz": q.y}), q])
	for a in L.size():
		for b in range(a + 1, L.size()): W.append([L[a], L[b]])
	W = W.filter(func(w): return _water(w[0], w[1]))
	want(W.size() > (15 if Waters.at_home() else 4), "%d straight ways over open water" % W.size())
	for s: Dictionary in Skerry.list:
		var c := Vector2(s.x, s.z)
		var near := INF
		for w in W: near = minf(near, c.distance_to(Geometry2D.get_closest_point_to_segment(c, w[0], w[1])) - float(s.r))
		want(near > 18.0, "skerry %d lies %.0f m clear of the nearest" % [s.i, near])

## The shore of one island on the side of another.
func _side(a: Dictionary, b: Dictionary) -> Vector2:
	var p := Vector2(a.cx, a.cz)
	var way := (Vector2(b.cx, b.cz) - p).normalized()
	for i in range(300 if Waters.world == "" else 460, 0, -2):
		var q := p + way * i
		if i < float(a.r) + 60.0 and Land.height(q.x, q.y) > 0.0: return p + way * (i + 6)
	return p

func _water(p: Vector2, q: Vector2) -> bool:
	var n := int(p.distance_to(q) / 4.0)
	for i in range(1, n):
		var e := p.lerp(q, float(i) / n)
		if Land.height(e.x, e.y) > -0.3 and not Skerry.under(e.x, e.y): return false
	return true

## What all of it adds to the loading (the last thing in a run: the islands are there twice after it).   only=load
func _load() -> void:
	var t := Time.get_ticks_usec()
	Skerry.raise()
	var u := Time.get_ticks_usec()
	Skerry.start()
	var v := Time.get_ticks_usec()
	Rowers.start()
	say("loading: the rocks raised %.0f ms, set out with their beasts %.0f, the boat and its people %.0f" % [(u - t) / 1000.0, (v - u) / 1000.0, (Time.get_ticks_usec() - v) / 1000.0])

## The map before he has seen a skerry and after he has lain by it.   only=chart
func _chart() -> void:
	var s := _the()
	if main.args.only == "chart": want(not UiChart.seen(s.x, s.z), "not on the map before he has been there")
	await _afloat(s.x + 80.0, s.z + 55.0, atan2(-1.0, 1.0))      # as far off as the row goes by
	await secs(4.0)
	want(UiChart.seen(s.x, s.z), "on the map when he has seen it")
	UI.open("map")
	await secs(1.5)
	await _snap("chart")
	UI.shut()
	await secs(0.5)

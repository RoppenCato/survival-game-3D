extends "res://tests/wayne1.gd"
## What he meets on the long rows (deep.gd, skerry.gd, rowers.gd): the skerry he lands on, the seals and cormorants there, the boat with men in it, what drifts.
##   sh tools/run.sh bot=sealife only=rock,beasts,rower,adrift,meter out=C:/folder [clock=11] [i=0]      which skerry
const ALL := ["rock", "beasts", "rower", "adrift", "meter"]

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
	Play.S.boat = {"x": x, "z": z, "yaw": yaw}
	Boat.start_over()
	await tp(x, z)
	Boat.board()
	await secs(1.2)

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

extends Bot
## The very old one under the Third Stair:   T=170 sh tools/run.sh water=north bot=neighbour_look most=160 out=C:/folder [only=edge,by,up]
## edge: where the ledge ends, measured. by: he goes by below and looks up. up: his hands come up before the hero, and what is there to stand on while they lie there.

func play() -> void:
	var only := Array((main.args.get("only", "by,up") as String).split(","))
	await until(func(): return not h().one.get("root", false), 20.0)
	await tp(Cave.MOUTH.x, Cave.MOUTH.z + 6.0, Cave.MOUTH.x, Cave.MOUTH.z)
	Cave.enter()
	await until(func(): return Cave.inside() and UI.fading == null, 6.0)
	Play.S.torch_on = true
	Play.wear()
	Cave.it.wolves.clear()
	for b: Foe in Beasts.list.duplicate(): Beasts.gone(b)
	if "edge" in only:
		for z in range(12, 60, 4):
			var L := []
			for i in 30:
				var x := -40.0 + i * 0.6
				L.append("%.0f" % (Cave.stands(Cave.AT.x + x, Cave.AT.z + z) - Cave.AT.y))
			say("z %d: x from -40 by .6: %s" % [z, " ".join(L)])
	if "child" in only:
		for a: Vector3 in [Neighbour.PLAYS] + Neighbour.HIDES:
			var x := Cave.AT.x + a.x
			var z := Cave.AT.z + a.z
			say("%.1f %.1f: floor %.2f, %.1f to the wall, %.1f to what stands there" % [a.x, a.z, Cave.stands(x, z) - Cave.AT.y, Cave._wide_at(x, z), Things.near(x, z).reduce(func(m: float, e: Array) -> float: return minf(m, Vector2(x - e[0], z - e[1]).length() - e[2]), 99.0)])
		_put(1.5, 38.0, 5.6, 37.8)
		Play.S.torch_on = false
		Play.wear()
		await secs(1.0)
		want(TrollChild.all.size() == 1, "the child is in the hall: %d" % TrollChild.all.size())
		var c := TrollChild.all[0]
		await pic("young_0", {"yaw": 0.35, "pitch": 0.1, "dist": 3.4})
		var L := {}
		for i in 80:
			await secs(1.0)
			var at := Vector2(snappedf(c.q.x - Cave.AT.x, 0.1), snappedf(c.q.z - Cave.AT.z, 0.1))
			if not L.has(c.st + str(c.brave)):
				L[c.st + str(c.brave)] = at
				_face(Vector3(c.q.x, 0, c.q.z))
				await pic("young_%s%d" % [c.st, c.brave], {"yaw": 0.35, "pitch": 0.1, "dist": 3.4})
			if Play.S.get("c2", {}).has("harung"): break
		say("%s" % [L])
		want(Play.S.get("c2", {}).has("harung"), "and gives him a tooth in the end")
		var lies: Variant = null
		for q: Dictionary in Lying._list(): if q.its.has("trollTooth"): lies = q
		if want(lies != null, "it lies on the floor"):
			_put(lies.x - Cave.AT.x - 1.3, lies.z - Cave.AT.z + 0.3, lies.x - Cave.AT.x, lies.z - Cave.AT.z)
			await secs(1.0)
			await pic("young_tooth", {"yaw": 0.7, "pitch": 0.45, "dist": 2.2})
	_put(-29.0, 55.0, -40.0, 40.0)
	if "by" in only:
		want(await until(func(): return Neighbour.he != null, 8.0), "somebody walks below")
		for i in 9:
			await secs(5.0)
			_face(Neighbour.he.p if is_instance_valid(Neighbour.he) else h().p)
			await pic("by_%d" % i, {"yaw": 0.0, "pitch": 0.42, "dist": 4.0})
			if is_instance_valid(Neighbour.he): say("%s at %s" % [Neighbour.he.st, Neighbour.he.p - Cave.AT])
	else: await secs(17.0)
	if not "up" in only: return
	_put(-29.0, 40.0, -30.0, 20.0)
	want(await until(func(): return is_instance_valid(Neighbour.he) and Neighbour.he.mode == "ledge", 25.0), "he comes up")
	var b := Neighbour.he
	b.dm = 0.0
	# by his own clock, from where the player's own eye is: hands, nothing, the brow, the face with its eye shut, and open
	for q: Array in [[2.4, "hand"], [5.2, "hands"], [8.4, "brow"], [10.4, "shut"], [11.4, "opens"], [11.9, "looks"]]:
		while b.st in ["hid", "rouse", "up"] and b.ct < q[0]: await secs(0.05)
		_face(b.base + Vector3(7, 17, 0))
		await pic("up_" + q[1], {"yaw": 0.0, "pitch": 0.0})
		say("%s at %.1f, his hand %s, hero %s d %.1f" % [q[1], b.ct, b.p - Cave.AT, h().p - Cave.AT, b.d])
	for i in 9:
		await secs(1.0)
		_face(b.base + Vector3(7, 17, 0))
		await pic("up_%d_%s" % [i, b.st], {"yaw": 0.0, "pitch": 0.0})

func _face(at: Vector3) -> void:
	h().yaw = atan2(at.x - h().p.x, at.z - h().p.z)

func _put(x: float, z: float, tx: float, tz: float) -> void:
	h().p = Vector3(Cave.AT.x + x, Cave.height(Cave.AT.x + x, Cave.AT.z + z), Cave.AT.z + z)
	h().v = Vector3.ZERO
	h().yaw = atan2(tx - x, tz - z)

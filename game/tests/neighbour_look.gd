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
	for i in 10:
		await secs(1.8)
		_face(b.base + Vector3(7, 17, 0))
		await pic("up_%d" % i, {"yaw": 0.0, "pitch": 0.06, "dist": 4.6})
		say("%s %.1f, his hand %s, hero %s d %.1f" % [b.st, b.ct, b.p - Cave.AT, h().p - Cave.AT, b.d])

func _face(at: Vector3) -> void:
	h().yaw = atan2(at.x - h().p.x, at.z - h().p.z)

func _put(x: float, z: float, tx: float, tz: float) -> void:
	h().p = Vector3(Cave.AT.x + x, Cave.height(Cave.AT.x + x, Cave.AT.z + z), Cave.AT.z + z)
	h().v = Vector3.ZERO
	h().yaw = atan2(tx - x, tz - z)

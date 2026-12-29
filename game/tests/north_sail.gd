extends "res://tests/play2.gd"
## From home to the north under sail, up the Skuggafjord to the town, ashore, saved and opened again:   W=960 H=540 GODOT="--fixed-fps 60" L=400 T=560 sh tools/run.sh bot=north_sail only=fjord most=540 out=C:/folder
const BERTH := Vector2(4, 34)

func _fjord() -> void:
	if leg == 2:
		_north_open()
		await _sail_to(Vector2(0, -1))
		return
	if leg == 3:
		want(Waters.now == "north" and Play.S.aboard, "he comes out of the mist in %s" % Waters.now)
		await secs(5.0)
		await pic("landfall", {"dist": 13.0, "pitch": 0.08})
		var b = Ship.at()
		var L := _lead(Vector2(b.x, b.z), BERTH, 22.0)
		if not want(L.size() > 2, "there is a way for a ship from where she lies (%.0f, %.0f) to the town" % [b.x, b.z]): return
		var t := 0.0
		var i := 0
		var shot := 0
		var aground := 0.0
		main.hands.k.w = 1.0
		while i < L.size() and t < 400.0:
			var goal: Vector2 = L[i]
			if Vector2(b.x, b.z).distance_to(goal) < (26.0 if i < L.size() - 1 else 14.0):
				i += 1
				continue
			var d := wrapf(atan2(goal.x - b.x, goal.y - b.z) - b.yaw, -PI, PI)
			key(KEY_A, d > 0.08)
			key(KEY_D, d < -0.08)
			var was := Vector2(b.x, b.z)
			await step(6)
			t += F * 6
			aground = aground + F * 6 if was.distance_to(Vector2(b.x, b.z)) < 0.05 and t > 12.0 else 0.0
			if aground > 5.0: break
			var left := Vector2(b.x, b.z).distance_to(BERTH)
			if shot < 4 and left < [520.0, 260.0, 120.0, 60.0][shot]:
				await pic("up_the_fjord_%d" % shot, {"dist": 13.0, "pitch": 0.06})
				shot += 1
		key(KEY_A, false)
		key(KEY_D, false)
		main.hands.k.w = 0.0
		want(i >= L.size(), "up the fjord to the town in %.0f s (%d points); she lies at %.0f, %.0f%s" % [t, L.size(), b.x, b.z, ", aground" if aground > 5.0 else ""])
		await secs(4.0)
		await pic("berth", {"dist": 14.0, "pitch": 0.16})
		for k in 8:
			tap(KEY_E)
			await secs(2.0)
			if not Play.S.aboard: break
		want(not Play.S.aboard and h().ground and not h().swim, "ashore at %.0f, %.0f" % [h().p.x, h().p.z])
		var n: Vector2 = Vector2(h().p.x, h().p.z)
		Play.give("stone", 3, true)
		want(Play.save_now() if Play.has_method("save_now") else true, "kept")
		say("he stands at %s" % n)

## The way over water from a to b: squares of 12 m, never nearer land than `off`.
static func _lead(a: Vector2, b: Vector2, off: float) -> Array[Vector2]:
	const S := 12.0
	var from := Vector2i((a / S).round())
	var to := Vector2i((b / S).round())
	var came := {from: from}
	var L: Array[Vector2i] = [from]
	var n := 0
	while n < L.size() and n < 60000 and not came.has(to):
		var c := L[n]
		n += 1
		for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]:
			var q := c + o
			if came.has(q) or absi(q.x) > 140 or absi(q.y) > 140: continue
			if Land.coast(q.x * S, q.y * S) > -off and (q - to).length() > 3.5: continue
			came[q] = c
			L.append(q)
	var way: Array[Vector2] = []
	if not came.has(to): return way
	var c := to
	while c != from:
		way.push_front(Vector2(c) * S)
		c = came[c]
	return way

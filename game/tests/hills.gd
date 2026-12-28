extends Bot
## Does he get up and down the hills? He is set down on slopes picked by lot, 0.15 to 1.1 steep over three metres and with nothing in the way, and runs up, down and across each:
## how much of his speed is left, where he stops, where he loses the ground.   sh tools/run.sh bot=hills out=C:/x [n=160] [isle=0] [show=8]

## hz=240: each step in as many small ones as a fast screen gives him.
func step(n := 1) -> void:
	var by := int(main.args.get("hz", "30")) / 30
	if by <= 1:
		await super(n)
		return
	for i in n:
		for j in by: main.step(F / by)
		secs_played += F
		_n += 1
		if _n % 10 == 0: await get_tree().process_frame

func _free(x: float, z: float, r: float) -> bool:
	for q in Things.near(x, z): if Vector2(q[0] - x, q[1] - z).length() < q[2] + r and q[3] > Land.height(x, z) + 0.3: return false
	for q in Things.walls_near(x, z):
		var a := Vector2(q[0], q[1])
		var b := Vector2(q[2], q[3])
		if Geometry2D.get_closest_point_to_segment(Vector2(x, z), a, b).distance_to(Vector2(x, z)) < q[4] + r: return false
	return true

func play() -> void:
	var isle: Land.Isle = Land.isles[int(main.args.get("isle", "0"))]
	var most := int(main.args.get("n", "160"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var sum := {}
	var worst := []
	var done := 0
	Play.S.season = "summer"
	await secs(12.0)      # he wakes and gets to his feet
	if main.args.has("free"):
		await _free_runs(isle, rng, int(main.args.free))
		return
	for tries in 60000:
		if done >= most: break
		var x := rng.randf_range(isle.x0 + 5, isle.x0 + isle.W * isle.step - 5)
		var z := rng.randf_range(isle.z0 + 5, isle.z0 + isle.N * isle.step - 5)
		if Land.coast(x, z) < 3.0: continue
		var g := Vector2(Land.height(x + 1.5, z) - Land.height(x - 1.5, z), Land.height(x, z + 1.5) - Land.height(x, z - 1.5)) / 3.0
		var steep := g.length()
		if steep < 0.15 or steep > 1.1: continue
		if rng.randf() > 0.25 + steep: continue
		var up := g.normalized()
		var ok := true
		for i in range(-7, 8):
			var q := Vector2(x, z) + up * i * 0.6
			if not _free(q.x, q.y, 0.5) or not _free(x + up.y * i * 0.6, z - up.x * i * 0.6, 0.5): ok = false
		if not ok: continue
		done += 1
		for way in ["up", "down", "across"]:
			var d: Vector2 = {"up": up, "down": -up, "across": Vector2(up.y, -up.x)}[way]
			var s := Vector2(x, z) - d * 2.4
			await tp(s.x, s.y)
			h().p.y = Land.height(s.x, s.y)
			look(x, z)
			await step(2)
			key(KEY_W)
			await step(6)
			var from := Vector2(h().p.x, h().p.z)
			var stuck := 0
			var air := 0
			var n := 24
			for i in n:
				var was := Vector2(h().p.x, h().p.z)
				await step(1)
				if (Vector2(h().p.x, h().p.z) - was).dot(d) < 0.45 * Hero.MOVE.run * F: stuck += 1
				if not h().ground: air += 1
			key(KEY_W, false)
			var part := (Vector2(h().p.x, h().p.z) - from).dot(d) / (Hero.MOVE.run * F * n)
			var k := "%s %.1f-%.1f" % [way, floorf(steep * 5.0) / 5.0, floorf(steep * 5.0) / 5.0 + 0.2]
			if not sum.has(k): sum[k] = [0, 0.0, 0, 0, 0]
			sum[k][0] += 1
			sum[k][1] += part
			if part < 0.7: sum[k][2] += 1
			sum[k][3] += stuck
			sum[k][4] += air
			if part < 0.7: worst.append([part, way, steep, x, z])
	var ks := sum.keys()
	ks.sort()
	for k in ks:
		var q: Array = sum[k]
		say("%s: %d runs, %.0f%% of his speed, held up in %d, %.1f%% of the time stuck, %.1f%% in the air" % [k, q[0], 100.0 * q[1] / q[0], q[2], 100.0 * q[3] / (q[0] * 24), 100.0 * q[4] / (q[0] * 24)])
	worst.sort_custom(func(a, b): return a[2] < b[2])
	for q in worst.slice(0, int(main.args.get("show", "8"))): say("held up: %s, steep %.2f at %.1f, %.1f (%.0f%%)" % [q[1], q[2], q[3], q[4], q[0] * 100.0])

## free=60: he runs six seconds from places picked by lot, any way, as one does who only wants to get on; what holds him up, and how often.
func _free_runs(isle: Land.Isle, rng: RandomNumberGenerator, most: int) -> void:
	var by := {}
	var ran := 0
	var i := 0
	while i < most:
		var x := rng.randf_range(isle.x0 + 5, isle.x0 + isle.W * isle.step - 5)
		var z := rng.randf_range(isle.z0 + 5, isle.z0 + isle.N * isle.step - 5)
		if Land.coast(x, z) < 6.0 or not _free(x, z, 0.6) or absf(Land.normal(x, z).y) < 0.7: continue
		i += 1
		await tp(x, z)
		var a := rng.randf() * TAU
		main.view.yaw = a
		var d := Vector2(sin(a), cos(a))
		key(KEY_W)
		await step(6)
		var held := 0
		for n in 180:
			var was: Vector3 = h().p
			await step(1)
			if Land.coast(h().p.x, h().p.z) < 1.0: break
			ran += 1
			var part := (Vector2(h().p.x - was.x, h().p.z - was.z)).dot(d) / (Hero.MOVE.run * F)
			held = held + 1 if part < 0.4 else 0
			if held == 6:
				var why := "steep"
				var p: Vector3 = h().p
				var at := Vector2(p.x, p.z) + d * 0.25
				for q in Things.near(at.x, at.y): if Vector2(q[0], q[1]).distance_to(at) < q[2] + 0.42 and p.y < q[3] - 0.35: why = "%s (%.2f over his feet)" % [q[5] if q.size() > 5 else "solid", q[3] - p.y]
				for q in Things.walls_near(at.x, at.y): if Geometry2D.get_closest_point_to_segment(at, Vector2(q[0], q[1]), Vector2(q[2], q[3])).distance_to(at) < q[4] + 0.42 and p.y < q[5] - 0.3: why = "wall"
				var s8 := (Land.height(p.x + d.x * 0.8, p.z + d.y * 0.8) - Land.height(p.x, p.z)) / 0.8
				var s20 := (Land.height(p.x + d.x * 2.0, p.z + d.y * 2.0) - Land.height(p.x, p.z)) / 2.0
				if why == "steep": why = "steep, %s over two metres" % ("under 0.8" if s20 < 0.8 else "0.8 to 1.2" if s20 < 1.2 else "1.2 to 1.6" if s20 < 1.6 else "over 1.6")
				else: why = why.get_slice("_", 0) if not why.contains("(") else why.get_slice("_", 0) + (" low" if float(why.get_slice("(", 1)) < 0.8 else " high")
				by[why] = by.get(why, 0) + 1
				if why.begins_with("steep") or why.ends_with("low"): say("held up by %s at %.1f, %.1f going %.2f (%.2f over 0.8 m)" % [why, p.x, p.z, a, s8])
				main.view.yaw += 0.9      # and on another way
				a += 0.9
				d = Vector2(sin(a), cos(a))
		key(KEY_W, false)
	say("free runs: %.0f s; held up: %s" % [ran * F, by])

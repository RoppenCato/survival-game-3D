extends Bot
## A swimmer is not held by a steep bottom that lies well under him: from spots all round the water he swims towards where the ground climbs, and gets as far as he would over a flat one (Angus, GD, 2026-12-31).
##   LIGHT=1 T=100 GODOT="--headless --fixed-fps 60" sh tools/run.sh bot=swim_steep [n=24] most=80
func play() -> void:
	await tp(62.0, 4.0)
	await secs(5.0)      # until he is awake and heeds the keys
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 5
	var held := []
	var done := 0
	for tries in 300000:
		if done >= int(main.args.get("n", "24")): break
		var x := rnd.randf_range(-250.0, 700.0)
		var z := rnd.randf_range(-600.0, 500.0)
		var g := Land.height(x, z)
		if Sea.over(x, z, g) - g < 2.6 or Land.coast(x, z) < -10.0: continue
		var q := Land.normal(x, z)
		var m := Vector2(q.x, q.z).length()
		if m / maxf(0.01, q.y) < 1.3: continue                             # steeper than he could walk up
		var way := -Vector2(q.x, q.z) / m
		if Sea.over(x + way.x, z + way.y, g) - Land.height(x + way.x * 1.0, z + way.y * 1.0) < 1.5: continue      # and still deep a metre on
		done += 1
		await tp(x, z)
		var a: Vector3 = h().p
		look(x + way.x * 5.0, z + way.y * 5.0)
		main.hands.k.w = 1.0
		await secs(0.9)
		main.hands.k.w = 0.0
		var far := Vector2(h().p.x - a.x, h().p.z - a.z).dot(way)
		if far < 0.8 and main.args.has("why"):
			var e: Vector3 = h().p
			say("%.1f,%.1f: y %.2f swim %s ground %s v %s slide %s jam %s on %s coast %.1f; ahead: %s; things %s; tops %s; bars %s" % [e.x, e.z, e.y, h().swim, h().ground, h().v, h().slide, h().jam, h().on, Land.coast(e.x, e.z), range(1, 6).map(func(i): return snappedf(Land.height(e.x + way.x * 0.2 * i, e.z + way.y * 0.2 * i), 0.01)), Things.near(e.x, e.z).filter(func(t): return Vector2(t[0] - e.x, t[1] - e.z).length() < t[2] + 1.0).map(func(t): return [snappedf(t[2], 0.1), snappedf(t[3], 0.1), snappedf(t[4], 0.1)]), Tops.aside(e.x + way.x * 0.1, e.z + way.y * 0.1, e.y, Tops.STEP, Vector2(e.x, e.z)) - Vector2(e.x + way.x * 0.1, e.z + way.y * 0.1), Build.bars(e.x + way.x * 0.2, e.z + way.y * 0.2, e.y)])
		if far < 0.8: held.append("%.0f,%.0f went %.2f m, %.1f m of water" % [x, z, far, Sea.over(x, z, g) - g])
	say("%d steep places swum over, held at %d: %s" % [done, held.size(), "; ".join(held)])
	want(done > 0 and held.is_empty(), "no steep bottom under him holds a swimmer")

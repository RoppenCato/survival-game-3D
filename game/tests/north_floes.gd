extends Bot
## The drift ice:   sh tools/run.sh water=north bot=north_floes out=C:/folder      He stands on a plate and it carries him; he climbs up out of the water; a hull goes through and none is left in her.

func play() -> void:
	await until(func(): return not h().one.get("root", false), 20.0)
	want(Floes.list.size() > 100, "%d floes lie there" % Floes.list.size())
	Play.S.day.t = 12.0
	var f: Floes.Floe = null
	for q in Floes.list: if q.r > 3.0 and (f == null or q.home.distance_to(Vector2(452, 440)) < f.home.distance_to(Vector2(452, 440))): f = q
	await tp(f.at.x, f.at.y, 461, 501)
	h().p = Vector3(f.at.x, 1.2, f.at.y)
	h().swim = false
	h().ground = false
	h().v = Vector3.ZERO
	await secs(3.0)
	want(absf(h().p.y - f.n.position.y - 0.4) < 0.35 and Tops.under == f.ride and f.ride != null, "he stands on one: he %.2f, it %.2f" % [h().p.y, f.n.position.y])
	await pic("floe_on")
	await pic("floe_low", {"pitch": 0.12, "dist": 9.0})
	var was: float = h().p.y
	await secs(4.0)
	want(absf(h().p.y - was) < 0.3, "and it carries him: %.2f, %.2f" % [was, h().p.y])
	# out of the water and up on it
	var side := (f.at - Vector2(452, 440)).normalized() * (f.r + 1.6)
	await tp(f.at.x + side.x, f.at.y + side.y, f.at.x, f.at.y)
	await secs(1.0)
	say("   in the water at %.2f, swims %s" % [h().p.y, h().get("swim")])
	key(KEY_W)
	var up := await until(func(): return h().p.y > 0.12, 6.0)
	key(KEY_W, false)
	want(up, "he comes up on it out of the water: %.2f" % h().p.y)
	# a ship's hull through the thick of them
	var b := Hull.new(Boat._kind(), 400.0, 470.0, PI / 2.0)
	b.K.half = Vector2(8.0, 2.2)
	b.v = 5.0
	var before := Floes.list.filter(func(q): return absf(q.at.y - 470.0) < 3.0 and q.at.x > 400.0 and q.at.x < 500.0).size()
	while b.x < 500.0:
		b.x += b.v / 60.0
		for q in Floes.list:
			Floes._give(q, b, 20.0)
			q.off += q.go / 60.0
			Floes._float(q, 1.0 / 60.0)
	var left := Floes.list.filter(func(q): return absf(q.at.y - 470.0) < 1.6 and q.at.x > 400.0 and q.at.x < 500.0).size()
	want(left == 0, "a hull goes through: %d lay in her way, %d are left there" % [before, left])
	await tp(438, 428, 452, 380)
	await pic("floes_wide", {"pitch": 0.10})
	Play.S.day.t = 22.0
	await secs(1.0)
	await pic("floes_night", {"pitch": 0.10})

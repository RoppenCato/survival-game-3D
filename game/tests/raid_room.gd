extends RaidBot
## His own men never hold him: with six behind him into every small house of a place, about, and out again, with empty hands and with a barrel; and through each gate both ways.
##   GODOT="--headless --fixed-fps 60" T=300 sh tools/run.sh ground=raid place=skarvik crew=6 hour=13 bot=raid_room most=260      (big=1: into the great ones too, the church on Kirkey)
func play() -> void:
	seed(3)
	await secs(1.0)
	for m: RaidMen in Raid.men.duplicate(): Beasts.gone(m.b)
	for q: Dictionary in WaysIn.bars.duplicate(): WaysIn.unbar(q)
	await secs(0.5)
	for q: Fellow in Fellow.crew: want(q.b.brain == q, "%s is there" % q.name_)
	var n := 0
	var worst := 0.0
	for d in Village.doors:
		var a: float = d.a
		var o := Vector2(sin(a), cos(a))
		var r: Variant = Houses.room_at(d.x - o.x * 0.9, d.z - o.y * 0.9)
		if r == null or Vector2(d.x, d.z).distance_to(g) > 95.0: continue
		var area: float = (r.x1 - r.x0) * (r.z1 - r.z0)
		if area > 60.0 and not main.args.has("big"): continue
		var small := not Fellow.roomy(r)
		# the furthest place in it one can stand
		var into := Vector2.INF
		var far := 0.0
		for k in 200:
			var p := Vector2(d.x, d.z) - o * (0.8 + 0.25 * (k % 20)) + Vector2(o.y, -o.x) * (-2.5 + 0.55 * (k / 20))
			if is_same(Houses.room_at(p.x, p.y), r) and Wits.net.is_free(p.x, p.y) and p.distance_to(Vector2(d.x, d.z)) > far:
				far = p.distance_to(Vector2(d.x, d.z))
				into = p
		if into == Vector2.INF or far < 1.2: continue
		n += 1
		var out_ := Vector2(d.x, d.z) + o * 6.0
		var ko: int = Wits.net.near(out_.x, out_.y, 4.0)
		if ko < 0: continue
		var P: PackedVector2Array = Wits.net.path(Wits.net.place(ko), into)
		var long := 0.0
		for i in P.size() - 1: long += P[i].distance_to(P[i + 1])
		if P.is_empty() or long > 25.0: continue      # its door looks on the town wall, and that place is outside it
		out_ = Wits.net.place(ko)
		var name_ := "house at %.0f, %.0f (%.0f m2)" % [d.x - g.x, d.z - g.y, area]
		for load_: bool in [false, true]:
			tp(out_.x, out_.y, d.x, d.z)
			for q: Fellow in Fellow.crew:
				var at := RaidSite._free(out_ + o * 2.0 + Vector2(o.y, -o.x) * (q.i % 3 - 1) * 1.2 + o * (q.i / 3) * 1.2, 4.0)
				q.b.p = Vector3(at.x, Land.height(at.x, at.y), at.y)
			var thing: Dictionary = {}
			if load_:
				thing = RaidLoot.lay("barrel", RaidSite._floor(into.x - g.x, into.y - g.y))
			await secs(0.6)
			_held = 0
			var inn := await trek(into, 1.3 if load_ else 0.5, 26.0 if load_ else 14.0)
			await secs(2.5)
			var inside := Fellow.crew.filter(func(q: Fellow) -> bool: return is_same(Houses.room_at(q.x, q.z), r)).size()
			if small and inside: for q: Fellow in Fellow.crew:
				if is_same(Houses.room_at(q.x, q.z), r): say("  %s at %.1f, %.1f goes to %.1f, %.1f; corner %d of %d, v %.1f, st %s, foe %s, still %.1f, waits %s, gave %s" % [q.name_, q.x - g.x, q.z - g.y, q.goal.x - g.x, q.goal.y - g.y, q._i, q._way.size(), q.b.v, q.b.st, q.foe != null, q._still, not Fellow._hut.is_empty(), q._gave])
			if small: want(inside == 0, "%s: nobody followed him in: %d" % [name_, inside])
			if load_:
				if label() != "" and not label().begins_with("Take"): RaidLoot.lift(thing)      # something else is nearer to his hand there
				else: want(await use("Take"), "%s: he takes the barrel: %s" % [name_, label()])
			if main.args.has("out") and n < 3 and not load_: await pic("room%d" % n)
			var t0 := Raid.clock
			var gone := await trek(out_, 1.0, 26.0 if load_ else 16.0)
			var t := Raid.clock - t0
			worst = maxf(worst, t)
			want(inn and gone and _held == 0, "%s%s: in, and out in %.1f s, held %d times, %.1f m to go" % [name_, " with a barrel" if load_ else "", t, _held, Vector2(h().p.x, h().p.z).distance_to(out_)])
			if load_:
				if RaidLoot.held() != null: await use("Set it down")
				RaidLoot.great.erase(thing)
				if is_instance_valid(thing.get("node")): thing.node.queue_free()
	for q: Dictionary in Raid.gates:
		var A := WaysIn.by(q, 0.0, 7.0)
		var B := WaysIn.by(q, 0.0, -7.0)
		tp(A.x, A.y, q.x, q.z)
		for f: Fellow in Fellow.crew:
			var at := RaidSite._free(WaysIn.by(q, f.i % 3 - 1.0, 9.0 + f.i / 3), 4.0)
			f.b.p = Vector3(at.x, Land.height(at.x, at.y), at.y)
		await secs(0.5)
		for k in 4:
			_held = 0
			var t0 := Raid.clock
			var ok := await trek([B, A][k % 2], 1.0, 14.0)
			want(ok and _held == 0, "gate at %.0f, %.0f, way %d: through in %.1f s, held %d" % [q.x - g.x, q.z - g.y, k, Raid.clock - t0, _held])
			if k == 1: await secs(3.0)
	say("%d houses, the slowest way out %.1f s" % [n, worst])

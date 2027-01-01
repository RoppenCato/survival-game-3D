extends "res://tests/cave_beasts.gd"
## Whether what hunts him gets to him, and what it does where it cannot:
##   GODOT="--headless --fixed-fps 60" L=900 T=300 sh tools/run.sh bot=hunt_test out=C:/folder [only=cave,shut] [grid=4: his places so far apart all over the cave, else along its way] [part=0/3] most=280
## cave: a wolf of the cave after him from every side of every place; shut: in the ring he stands behind a wall all round: it goes round, gives him up within ten seconds, leaves him alone, and
## comes again when it is struck and when the wall is gone and he goes elsewhere.

func play() -> void:
	seed(5)
	for q: String in String(main.args.get("only", "cave,shut")).split(","):
		say("== " + q)
		await call("_" + q)

func _cave() -> void:
	await tp(Cave.MOUTH.out.x, Cave.MOUTH.out.z)
	await secs(1.0)
	Cave.enter()
	await secs(2.0)
	hold()
	var A := Cave.AT
	var places := []
	if not main.args.has("grid"): for q in Cave.path(): places.append(Vector2(q.x - A.x, q.z - A.z))
	else:
		var g := float(main.args.grid)
		for j in int(Cave._fh * Cave._fs / g):
			for i in int(Cave._fw * Cave._fs / g):
				var q := Vector2(Cave._fx + i * g, Cave._fz + j * g)
				if q.y > 3.0 and Cave._wide_at(A.x + q.x, A.z + q.y) > 0.35 and Cave._read(Cave._high, A.x + q.x, A.z + q.y) > Cave.ABYSS: places.append(q)
	var who := String(main.args.get("who", "wolf"))      # or a troll under Skuggaby: brute
	var part := String(main.args.get("part", "0/1")).split("/")
	var n := 0
	var bad := 0
	for i in places.size():
		if i % int(part[1]) != int(part[0]): continue
		var c: Vector2 = places[i]
		for r: float in [4.5, 8.0, 11.0]:
			for k in 6:
				var w := c + Vector2.from_angle(k * TAU / 6.0 + r) * r
				if not Cave._firm(A.x + w.x, A.z + w.y, 0.6): continue
				var L: Array = Cave.it._grid.get_id_path(Cave.it._nearest(Vector2(A.x + w.x, A.z + w.y)), Cave.it._nearest(Vector2(A.x + c.x, A.z + c.y)))
				if L.is_empty() or L.size() * 2.0 * Cave._fs > r * 2.5: continue      # no way at all, or so far round that he is as good as elsewhere
				stand(c.x, c.y, w.x, w.y)
				var o := {"once": true, "home": 2.5, "leash": 30.0, "see": 9.0, "cave": true, "den": [[A.x + w.x, A.z + w.y]]}
				var b: Foe = Beasts.make(who, A.x + w.x, A.z + w.y, o) if who == "wolf" else Trolls.spawn(who, A.x + w.x, A.z + w.y, o)
				b.held = false
				b.st = "close"
				b.cd = 0.4
				var t := 0.0
				while t < 12.0 and not b.st in ["wind", "strike"] and b.d > (1.6 if who == "wolf" else 4.5):
					await step()
					t += F
				n += 1
				if t >= 12.0:
					bad += 1
					say("  he at %.1f, %.1f, %.1f high; it from %.1f, %.1f stands at %.2f, %.2f, %.1f high, %.1f m off, %s, %d steps of way" % [c.x, c.y, h().p.y - A.y, w.x, w.y, b.p.x - A.x, b.p.z - A.z, b.p.y - A.y, b.d, b.st, L.size()])
				Beasts.gone(b)
				h().down = false
				h().one = {}
	want(bad == 0, "%d of %d hunts in the cave never came to him, from %d places" % [bad, n, places.size()])

func _shut() -> void:
	if Cave.inside():
		Cave.it._go(false)
		await secs(0.5)
	Fight.start()
	Beasts.tick(0.0)
	Arena.start()
	await secs(0.5)
	for kind: String in ["wolf", "bear", "boar"]:
		for b: Foe in Beasts.list.duplicate(): if b.d < 90.0: Beasts.gone(b)
		var at := Vector3(Arena.at.x, h().p.y, Arena.at.z)
		h().p = at
		h().v = Vector3.ZERO
		h().down = false
		Play.S.hp = 100.0
		var ring := []
		for i in 8:
			var a := Vector2.from_angle(i * TAU / 8.0) * 3.4
			var e := Vector2.from_angle((i + 1) * TAU / 8.0) * 3.4
			ring.append([at.x + a.x, at.z + a.y, at.x + e.x, at.z + e.y, 0.1, at.y + 4.0, at.y - 1.0, false])
			Things.add_wall(ring[-1])
		var b := Beasts.make(kind, at.x, at.z - 12.0, {"once": true, "see": 60.0, "leash": 80.0, "home": 3.0, "den": [[at.x, at.z - 12.0]], "wk": 1.0})
		b.grudge = 1.0
		await until(func() -> bool: return not b.calm(), 5.0)
		want(not b.calm(), "%s: it is after him" % kind)
		var t0 := _secs()
		var turned := 0.0
		var from := atan2(b.p.x - at.x, b.p.z - at.z)
		while not b.calm() and _secs() - t0 < 40.0:
			await step()
			Play.S.hp = 100.0
			turned = maxf(turned, absf(angle_difference(from, atan2(b.p.x - at.x, b.p.z - at.z))))
		want(b.calm() and _secs() - t0 < 20.0, "  it gives him up after %.1f s, having gone %.0f degrees round, %.1f m off" % [_secs() - t0, rad_to_deg(turned), b.d])
		var calm := true
		for i in 60 * 10:
			await step()
			calm = calm and b.calm()
		want(calm and b.d > 7.0, "  ten seconds later it is on its way home, %.1f m off" % b.d)
		b.hurt(1.0, h().p, 0.2)
		await secs(1.5)
		want(not b.calm(), "  struck, it comes again")
		await until(func() -> bool: return b.calm(), 30.0)
		want(b.calm(), "  and gives him up again")
		for w: Array in ring: Things.drop_wall(w)
		h().p = Vector3(b.p.x + 2.0, h().p.y, b.p.z)
		await until(func() -> bool: return b.st in ["wind", "strike", "warn", "charge", "gore"], 25.0)
		want(b.st in ["wind", "strike", "warn", "charge", "gore"], "  the wall gone and he elsewhere, it comes at him: %s, %.1f m" % [b.st, b.d])

func _secs() -> float: return _n * F

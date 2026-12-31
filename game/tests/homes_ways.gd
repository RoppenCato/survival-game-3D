extends Bot
## Whether the people come to where they live: each house of the villages, its beds and its floor as the net of ways has them. What cannot be reached is drawn in letters:
## . free, w too near a wall, s a thing in the way, b a bench, - free but shut in, D by a door, B a bed, H a hearth.     sh tools/run.sh bot=homes_ways [all=1: draws every house] [water=south] [only=Humleby,Epleton]
func play() -> void:
	for p: Dictionary in Village.places:
		if main.args.has("only") and not p.name in str(main.args.only).split(","): continue
		await tp(p.focus[0] + 3.0, p.focus[1] + 4.0)
		var v: Folk.Place = null
		for q in Folk._places: if is_same(q.p, p): v = q
		if v == null: continue
		var t := 0
		while not v.laid and t < 2000:
			t += 1
			await step(1)
			await get_tree().process_frame
		if v.net == null: continue
		for o: Dictionary in Folk._lots(p):
			var lost := []
			var box := Houses.box({"x0": o.x - o.w / 2.0, "x1": o.x + o.w / 2.0, "z0": o.z - o.d / 2.0, "z1": o.z + o.d / 2.0, "a": o.get("a", 0.0)})
			var beds: Array = Village.beds.filter(func(b: Dictionary) -> bool: return box.has_point(Vector2(b.x, b.z)))
			var fires: Array = Village.fires.filter(func(b: Dictionary) -> bool: return box.has_point(Vector2(b.x, b.z)))
			for b: Dictionary in beds:
				var k := v.net.near(b.x + sin(b.a), b.z + cos(b.a), 2.0)
				if k < 0 or not box.has_point(v.net.place(k)): lost.append("the bed at %.1f, %.1f" % [b.x - o.x, b.z - o.z])
			for d: Village.Door in Village.doors: if is_same(d.lot, o) or d.lot.x == o.x and d.lot.z == o.z:
				if v.net.near(d.x, d.z, 1.0) < 0: lost.append("the door at %.1f, %.1f" % [d.x - o.x, d.z - o.z])
			var n := 0
			var free := 0
			for r: Dictionary in Houses.rooms: if r.get("lot") and r.lot.x == o.x and r.lot.z == o.z:
				var x: float = r.x0 + 0.25
				while x < r.x1:
					var z: float = r.z0 + 0.25
					while z < r.z1:
						n += 1
						free += int(v.net.is_free(x, z))
						z += 0.5
					x += 0.5
			want(lost.is_empty() and free > n * 0.12, "%s: %s at %.0f, %.0f: %d of %d squares of its floor walked on, %d beds%s" % [p.name, o.id, o.x, o.z, free, n, beds.size(), "" if lost.is_empty() else "; nobody comes to " + ", ".join(lost)])
			if lost.is_empty() and free > n * 0.12 and not main.args.has("all"): continue
			drawn(v.net, box.grow(1.6), beds, fires)

func drawn(N: Net, box: Rect2, beds: Array, fires: Array) -> void:
	var walls := Things.walls_in(box.grow(1.0))
	var y := Things.slab_at(box.get_center().x, box.get_center().y, Land.height(box.get_center().x, box.get_center().y) + 0.8)
	walls = walls.filter(func(q: Array) -> bool: return q[6] < y + 1.6)
	var slabs: Array = Data.home().slabs.filter(func(s: Dictionary) -> bool: return s.get("bench") and box.intersects(Houses.box(s)))
	var z: float = floorf(box.position.y * 2.0) / 2.0 + 0.25
	while z < box.end.y:
		var s := ""
		var x: float = floorf(box.position.x * 2.0) / 2.0 + 0.25
		while x < box.end.x:
			var at := Vector2(x, z)
			var c := "-"
			if N.is_free(x, z): c = "D" if N._doors.any(func(d: Vector3) -> bool: return Vector2(d.x, d.y).distance_to(at) < 0.8) else "."
			elif beds.any(func(b: Dictionary) -> bool: return absf(b.x - x) < 0.5 and absf(b.z - z) < 0.9 if absf(sin(b.a)) < 0.5 else absf(b.x - x) < 0.9 and absf(b.z - z) < 0.5): c = "B"
			elif fires.any(func(b: Dictionary) -> bool: return Vector2(b.x, b.z).distance_to(at) < 0.5): c = "H"
			elif walls.any(func(q: Array) -> bool: return Geometry2D.get_closest_point_to_segment(at, Vector2(q[0], q[1]), Vector2(q[2], q[3])).distance_to(at) < q[4] + 0.3): c = "w"
			elif Things.near(x, z).any(func(q: Array) -> bool: return Vector2(q[0], q[1]).distance_to(at) < q[2] + 0.3): c = "s"
			elif slabs.any(func(q: Dictionary) -> bool: return Houses.box(q).grow(0.1).has_point(at)): c = "b"
			s += c
			x += 0.5
		say("%7.1f %s" % [z - box.get_center().y, s])
		z += 0.5

extends RaidBot
## The walking net round some places, drawn in letters: . free, # not, D within a door's reach, @ the place, o where a way from there begins; and what stands there.
##   GODOT="--headless" sh tools/run.sh ground=raid place=havrestad bot=net_at at="-12.5,-7.8;-22.7,-9.4"
func play() -> void:
	await secs(0.3)
	var N: Net = Wits.net
	while RaidSite._felt < N.w * N.h: RaidSite._felt = N.feel(RaidSite._felt, 100000)
	for q: String in str(main.args.at).split(";"):
		var p := g + Vector2(float(q.split(",")[0]), float(q.split(",")[1]))
		var k := N.beside(p.x, p.y)
		var b := N.place(k) if k >= 0 else Vector2.INF
		say("== %s: land %.2f, floor %.2f; begins at %.2f, %.2f, part %d, the middle's %d" % [q, Land.height(p.x, p.y), Things.slab_at(p.x, p.y, Land.height(p.x, p.y) + 0.8), b.x - g.x, b.y - g.y, N.part(k), N.part(N.near(g.x, g.y, 6.0))])
		for j in range(-8, 9):
			var s := ""
			for i in range(-11, 12):
				var at := p + Vector2(i, j) * 0.5
				var n := N.at(at.x, at.y)
				var c := "." if N.free[n] else "#"
				if N.free[n] and N._doors.any(func(d: Vector3) -> bool: return Vector2(d.x, d.y).distance_to(at) < 1.3): c = "D"
				if n == k: c = "o"
				if i == 0 and j == 0: c = "@"
				s += c
			say("%7.1f %s" % [p.y - g.y + j * 0.5, s])
		for d: Vector3 in N._doors: if Vector2(d.x, d.y).distance_to(p) < 2.0: say("  opening at %.2f, %.2f turned %.0f" % [d.x - g.x, d.y - g.y, rad_to_deg(d.z)])
		for w: Array in Things.walls_near(p.x, p.y):
			var e := Geometry2D.get_closest_point_to_segment(p, Vector2(w[0], w[1]), Vector2(w[2], w[3])).distance_to(p)
			if e < 2.2: say("  wall %.1f, %.1f to %.1f, %.1f thick %.2f, foot %.1f top %.1f over the land, %.2f off, %d" % [w[0] - g.x, w[1] - g.y, w[2] - g.x, w[3] - g.y, w[4], w[6] - Land.height(p.x, p.y), w[5] - Land.height(p.x, p.y), e, w.size()])
		for s: Array in Things.near(p.x, p.y): if Vector2(s[0], s[1]).distance_to(p) < 2.0: say("  post %s at %.1f, %.1f r %.2f top %.1f" % [s[5] if s.size() > 5 else "", s[0] - g.x, s[1] - g.y, s[2], s[3] - Land.height(p.x, p.y)])
		for s: Tops.Stone in Tops.at(p.x, p.y): if Vector2(s.x, s.z).distance_to(p) < 2.5: say("  shape %s at %.1f, %.1f" % [s.name, s.x - g.x, s.z - g.y])
		for c: Dictionary in RaidLoot.chests: if Vector2(c.at.x, c.at.z).distance_to(p) < 2.0: say("  loot: %s %s at %.1f, %.1f, %.1f high" % [c.label, "hidden" if c.has("hidden") else "", c.at.x - g.x, c.at.z - g.y, c.at.y - Land.height(c.at.x, c.at.z)])

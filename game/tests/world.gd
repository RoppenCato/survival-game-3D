extends Bot
## Home water itself: what stands, what stops him, the ground of every island, water, paths, houses.   sh tools/run.sh bot=world [only=ground]

func play() -> void:
	var only: String = main.args.get("only", "")
	for part in ["things", "ground", "houses"]:
		if only == "" or only == part: await call(part)

func things() -> void:
	say("things")
	var T := Things.it
	want(Things.raw.size() / 16 > 47000, "%d things stand" % (Things.raw.size() / 16))
	var g: Dictionary = Things.grow.filter(func(d): return d.k == "tree" and d.l == 1)[0]
	var t: Things.Thing = Things.thing(g.q)
	want(t != null and t.solid.size() > 0 and t.at.origin.distance_to(Vector3(g.x, g.y, g.z)) < 0.5, "a tree on the big island is known by its name, and stops him")
	want(Things.near(g.x, g.z).any(func(q): return q[5] == g.q[0] and q[6] == g.q[1]), "it is among what stands near")
	Things.hide(g.q)
	want(not t.shown and not Things.near(g.x, g.z).any(func(q): return q[5] == g.q[0] and q[6] == g.q[1]), "hidden, it stops nobody")
	Things.hide(g.q, false)
	want(t.shown and Things.near(g.x, g.z).any(func(q): return q[5] == g.q[0] and q[6] == g.q[1]), "and it is back")
	var n := Things.put("barrel", 60, 4, {"r": 0.4, "top": 0.9})
	want(Things.thing("barrel", n.i) == n and Things.near(60, 4).any(func(q): return is_same(q, n.solid)), "a barrel set down in play is one of the barrels")
	Things.hide(n)
	want(Things.grow_near(g.x, g.z, 3.0).any(func(d): return is_same(d, g)), "what can be gathered is found by its place")
	for p in [Vector2(372, 128), Vector2(-9, 40)]:
		T.tick(Vector3(p.x, 5, p.y), true)
		want(T.rids.size() > 1000 and T._todo.is_empty(), "%d things made round %s at once" % [T.rids.size(), p])

func ground() -> void:
	say("ground")
	for l in Land.isles:
		var c := Vector2(l.info.cx, l.info.cz)
		var o := Land.land_at(c.x, c.y)
		want(o == l and Land.height(c.x, c.y) > 0.5, "island %d %s: %.1f m high in its middle, %.0f m to the shore" % [l.id, l.name, Land.height(c.x, c.y), Land.coast(c.x, c.y)])
	want(Land.land_at(-600, 900) == null and Land.height(-600, 900) < -3.0, "out at sea there is no land, and it is deep")
	var lake: Dictionary = Land.isles[1].info.water[2]
	want(Land.fresh(lake.x, lake.z) == lake.y and Land.height(lake.x, lake.z) < lake.y - 0.8, "a lake to swim in")
	var river: Dictionary = Land.isles[1].info.water[3]
	var dry := 0
	for i in range(0, river.pts.size() - 4):
		var y = Land.fresh(river.pts[i][0], river.pts[i][1])
		if (y == null and river.pts[i][2] > 0.15) or river.pts[i][2] - Land.height(river.pts[i][0], river.pts[i][1]) < 0.35: dry += 1
	want(dry == 0, "the river runs unbroken to the sea (%d dry places)" % dry)
	want(Land.fresh(372, 128) == null, "and there is none on dry land")
	var n := Land.paint(30, 30, 1.1, "gravel")
	want(n > 0 and Land.kind_at(30, 30) == "gravel", "a gravel path is laid (%d changes)" % n)
	var kept := Land.painted()
	Land.paint_back([])
	want(Land.kind_at(30, 30) != "gravel" and Land.painted().is_empty(), "given back as it was")
	Land.paint_back(kept)
	want(Land.kind_at(30, 30) == "gravel", "and as the save has it")
	Land.paint_back([])
	var p: Dictionary = Village.places[0] if Village.places.size() else Data.home().v_places[0]
	want(Land.worn(p.x, p.z) >= 0.0, "ways are trodden: %.2f" % Land.worn(378, 107))
	Land.trim([{"x": 30.0, "z": 30.0}], func(x, z): return absf(x - 30) < 1.0 and absf(z - 30) < 1.0)
	want(Land.isles[0].bare.size() > 0, "no grass under a floor (%d bits)" % Land.isles[0].bare.size())
	Land.trim([], func(_x, _z): return false)
	want(Land.isles[0].bare.is_empty(), "and it grows again")

func houses() -> void:
	say("houses")
	var m: Dictionary = Houses.mends[0]
	var there := func(): return Things.walls_near(m.x, m.z).any(func(w): return is_same(w, m.w[0]))
	want(Houses.mends.size() == 5 and not m.on and not there.call(), "five gaps in Arnor's house, open")
	Houses.mended(0, true)
	want(m.on and there.call(), "one is mended and stops him")
	Houses.mended(0, false)
	want(not there.call(), "and open again")
	want(Houses.roof_over(0, 24, 3.0) == INF, "no roof over Arnor's house")
	Houses.roofed(true)
	want(Houses.roof_over(0, 24, 3.0) > 8.0 and Houses.roof_over(0, 24, 3.0) < 11.0, "now there is, %.1f m up" % Houses.roof_over(0, 24, 3.0))
	Houses.roofed(false)
	want(Houses.rooms.size() >= 30, "%d rooms with a roof" % Houses.rooms.size())
	want(Houses.between(0, 24, 8, 24, 3.1) != Houses.between(0, 24, 1, 24, 3.1), "walls stand between")
	var d: Dictionary = Data.home().v_doors[5]
	want(Things.slab_at(d.lot.x, d.lot.z, d.y + 0.5) > Land.height(d.lot.x, d.lot.z), "a house's floor lies over the ground")

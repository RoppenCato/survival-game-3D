extends Bot
## Home water itself: what stands, what stops him, the ground of every island, water, paths, houses.   sh tools/run.sh bot=world [only=ground]

func play() -> void:
	var only: String = main.args.get("only", "")
	for part in ["things", "ground", "houses", "village", "light", "folk", "steading"]:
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

func village() -> void:
	say("village")
	var V: Node3D = Village.it
	want(Village.places.size() == 6 and Village.place_at(380, 110).name == "Brynjasmark" and Village.place_at(0, 0) == null, "six places, and which one he is in")
	want(Village.places[0].has("altar") and Village.fires.size() == 30 and Village.beds.size() == 38, "an altar at Brynjasmark, thirty fires, beds")
	var s = Village.free_spot(378, 107, 1.4, 3, 30)
	want(s != null and Things.near(s.x, s.z).all(func(q): return Vector2(q[0] - s.x, q[1] - s.z).length() > q[2] + 1.39), "a free spot by the fire: %s" % s)
	var d: Village.Door
	for q in Village.doors: if not q.home and Vector2(q.x - 380, q.z - 90).length() < 40.0: d = q
	for i in 60: V._swing(0.05, d.x + 9.0, d.z + 9.0)
	want(d.open == 0.0, "the door of a %s is shut while nobody comes" % d.lot.id)
	for i in 60: V._swing(0.05, d.x, d.z + 1.5)
	want(d.open == 1.0, "and opens for whoever does")
	var blocked := []
	for q in Village.doors:
		for k in 9:
			var z: float = q.z + 1.6 - k * 0.4
			for o in Things.near(q.x, z):
				if Vector2(o[0] - q.x, o[1] - z).length() < o[2] + 0.28 and o[3] > q.y + 0.5 and o[4] < q.y + 1.2: blocked.append([q.lot.id, q.n, snappedf(z - q.z, 0.1), o])
			for w in Things.walls_near(q.x, z):
				var c := Geometry2D.get_closest_point_to_segment(Vector2(q.x, z), Vector2(w[0], w[1]), Vector2(w[2], w[3]))
				if c.distance_to(Vector2(q.x, z)) < w[4] + 0.25 and w[5] > q.y + 0.5 and w[6] < q.y + 1.2: blocked.append([q.lot.id, q.n, snappedf(z - q.z, 0.1), w])
	want(blocked.is_empty(), "every door can be walked through %s" % [blocked])

func light() -> void:
	say("light")
	Main.it.free_eye = false
	var d: Village.Door
	for q in Village.doors: if q.lot.id == "longhouse": d = q; break
	d.open = 1.0
	Main.it.hero.p = Vector3(d.x, d.y, d.z - 2.0)
	Things.it.tick(Main.it.hero.p, true)
	for i in 200:
		Lights.tick(0.1)
		await get_tree().process_frame
		if Lights.it._task < 0 and i > 20: break
	var out := Lights.at(d.x, d.z + 2.5)
	var by := Lights.at(d.x, d.z - 1.0)
	var deep := Lights.at(d.lot.x - d.lot.w / 2.0 + 1.0, d.z - d.lot.d + 1.0)
	want(out == 1.0 and by < 1.0 and by > 0.3 and deep < by * 0.6, "daylight: out %.2f, inside the door %.2f, in the corner %.2f" % [out, by, deep])
	var n := Lights.it._lamps.filter(func(l): return l.s != null).size()
	want(n > 2, "%d fires near him have a lamp" % n)

## A whole day in each village: does everybody get where he is going, does nobody walk through a wall?
func folk() -> void:
	say("folk")
	want(Folk.list.size() == 23, "%d people" % Folk.list.size())
	for v in Folk._places:
		Play.S.day.t = 5.0
		await tp(v.p.focus[0] + 3.0, v.p.focus[1] + 4.0)
		var t0 := Time.get_ticks_msec()
		while not v.laid:
			await step(1)
			await get_tree().process_frame
		say("%s: its ground laid out in %d ms, %d places to be, %d by the fire, %d by the hearths" % [v.p.name, Time.get_ticks_msec() - t0, v.spots.size(), v.fire.size(), v.home.size()])
		want(v.who.all(func(q): return q.bed != null and q.home != null), "everybody has a house and a bed")
		var lost := []
		var c := Vector2(v.fire[0].x, v.fire[0].z) if v.fire else Vector2(v.spots[0].x, v.spots[0].z)
		for s in v.spots + v.home + v.fire + v.who.map(func(q): return q.bed): if s and v.net.path(c, Vector2(s.x, s.z)).is_empty(): lost.append([snappedf(s.x, 0.1), snappedf(s.z, 0.1), s.role, s.sit, s.bed != null])
		want(lost.is_empty(), "every place can be walked to %s" % [lost])
		var through := []
		var doing := {}
		var h: Hero = Main.it.hero
		var cost := 0
		var n := 0
		while Play.S.day.t < 23.4:
			var before := v.who.map(func(q): return Vector2(q.x, q.z))
			var from := Time.get_ticks_usec()
			Folk.tick(0.1, h)
			cost += Time.get_ticks_usec() - from
			n += 1
			Play.S.day.t += 0.1 / 50.0
			for q in v.who:
				var a: Vector2 = before[q.i]
				var b := Vector2(q.x, q.z)
				var k: String = q.st if q.st == "walk" else "bed" if q.spot and q.spot.bed != null else "sit" if q.sits else "talk" if q.mate else q.spot.work if q.spot and q.spot.work else "stand"
				doing[k] = doing.get(k, 0) + 1
				if a.distance_to(b) > 0.9 and not through.has(q.n): through.append(q.n + " jumped at %.1f" % Play.S.day.t)
				if n % 15 == 0 and a != b and _in_something(q) and through.size() < 9: through.append("%s, %s, %.1f, at %.1f, %.1f in %s" % [q.n, k, Play.S.day.t, b.x, b.y, _what])
		var all := 0
		for k in doing: all += doing[k]
		want(through.is_empty(), "nobody goes through anything %s" % [through])
		var words := []
		for k in doing: words.append("%s %d%%" % [k, roundi(100.0 * doing[k] / all)])
		say("their day: %s; %.2f ms a frame" % [", ".join(words), cost / 1000.0 / n])
		want(v.who.all(func(q): return q.spot and q.spot.bed != null), "and all are in bed at night %s" % [v.who.filter(func(q): return not (q.spot and q.spot.bed != null)).map(func(q): return q.n + " " + q.st)])

var _what := ""       ## the last thing somebody stood in

func _in_something(q: Folk.Soul) -> bool:
	for o in Things.near(q.x, q.z):
		if o.size() > 5 and o[5] != "folk" and o[3] > q.y + 0.4 and o[4] < q.y + 1.2 and Vector2(o[0] - q.x, o[1] - q.z).length() < o[2] + 0.05:
			_what = "%s of %.2f at %.1f, %.1f, %.2f away" % [o[5], o[2], o[0], o[1], Vector2(o[0] - q.x, o[1] - q.z).length()]
			return true
	for w in Things.walls_near(q.x, q.z):
		var far: float = Geometry2D.get_closest_point_to_segment(Vector2(q.x, q.z), Vector2(w[0], w[1]), Vector2(w[2], w[3])).distance_to(Vector2(q.x, q.z))
		if w[5] > q.y + 0.4 and w[6] < q.y + 1.2 and far < w[4] + 0.05:
			_what = "a wall from %.1f, %.1f to %.1f, %.1f, %.2f thick, %.2f away, spot %s" % [w[0], w[1], w[2], w[3], w[4], far, [q.spot.x, q.spot.z, q.spot.work] if q.spot else null]
			return true
	return false

## The steading's other houses, whole once he has been ashore elsewhere and does not see it.
func steading() -> void:
	say("steading")
	var H := Houses.it
	var hall := Vector2(-16.5, 12.75)
	await tp(-9, 22)
	Play.S.seen.landed = 1
	for i in 60: await step(1)
	want(not Houses.whole and Houses.room_at(hall.x, hall.y) == null, "not before his eyes")
	await tp(378, 112)
	h().yaw = 0.0
	main.view.yaw = 0.0
	for i in 90: await step(1)
	var n := Things.walls_in(Rect2(-28, 4, 36, 30)).size()
	want(Houses.whole and Play.S.seen.has("steading") and Houses.room_at(hall.x, hall.y) != null, "mended once he is on the big island")
	want(Houses.roof_over(hall.x, hall.y, 4.0) < 11.0 and Houses.roof_over(-23, hall.y, 4.0) < 11.0, "the hall has its roof")
	var charred := 0
	for k: String in Houses.CHARRED:
		for i in Things.count(k):
			var t := Things.thing(k, i)
			if t.shown and not H._steading.things.has(t) and Vector2(t.at.origin.x - hall.x, t.at.origin.z - hall.y).length() < 9.0: charred += 1
	want(charred == 0, "nothing charred lies there (%d)" % charred)
	want(Houses.between(-16.5, 6.0, -16.5, 11.0, 3.2) and Houses.between(-26, 13, -22, 13, 3.2) and Houses.between(-11, 13, -7, 13, 3.2), "its walls are whole")
	want(not Houses.between(-17.25, 19.0, -17.25, 15.0, 3.2), "its door stands open")
	await tp(-17.25, 20.5)
	await go(-17.25, 14.6, 0.6, 8.0)
	want(Houses.room_at(h().p.x, h().p.z) == H._steading.room, "he walks in by the door: at %.1f %.1f, %.2f high" % [h().p.x, h().p.z, h().p.y])
	want(absf(h().p.y - 3.2) < 0.1, "and stands on its boards")
	H.mend_all(false)
	want(Houses.room_at(hall.x, hall.y) == null and Things.walls_in(Rect2(-28, 4, 36, 30)).size() != n and not Houses.between(-17.25, 19.0, -17.25, 15.0, 3.2), "another save, and it is burnt again")
	H.mend_all(true)
	want(Things.walls_in(Rect2(-28, 4, 36, 30)).size() == n, "and whole again, wall for wall (%d)" % n)

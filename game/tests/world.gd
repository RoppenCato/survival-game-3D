extends Bot
## A water itself: what stands, what stops him, the ground of every island, water, paths, houses, its people for a day.   sh tools/run.sh bot=world [only=ground] [water=trial]
## What is known of home water by number is looked for only there.
## A day in every place of a great water takes long: `places=Humleby,Epleton` gives those a day and nothing else, `share=2/4` the second quarter of them, split so that the quarters take about as long
## (the first looks at the water itself as well). All shares side by side: sh tools/world4.sh south

func play() -> void:
	var only: String = main.args.get("only", "folk" if main.args.has("places") or main.args.has("share") and not main.args.share.begins_with("1/") else "")
	for part in ["things", "ground", "houses", "village", "light", "folk", "steading"]:
		if (only == "" or only == part) and (part != "steading" or Waters.at_home()): await call(part)

## The home water that has always stood, whose numbers and points are known; one made out of a number is asked as the other waters are.
static func _known() -> bool: return Waters.at_home() and Waters.world == ""

func things() -> void:
	say("things")
	var T := Things.it
	want(Things.raw.size() / 16 > (47000 if _known() else 36000 if Waters.at_home() else 500), "%d things stand" % (Things.raw.size() / 16))
	var g: Dictionary = Things.grow.filter(func(d): return d.k == "tree" and d.l == (1 if Waters.at_home() else d.l))[0]
	var t: Things.Thing = Things.thing(g.q)
	want(t != null and t.solid.size() > 0 and t.at.origin.distance_to(Vector3(g.x, g.y, g.z)) < 0.5, "a tree is known by its name, and stops him")
	want(Things.near(g.x, g.z).any(func(q): return q.size() > 6 and q[5] == g.q[0] and q[6] == g.q[1]), "it is among what stands near")
	Things.hide(g.q)
	want(not t.shown and not Things.near(g.x, g.z).any(func(q): return q.size() > 6 and q[5] == g.q[0] and q[6] == g.q[1]), "hidden, it stops nobody")
	Things.hide(g.q, false)
	want(t.shown and Things.near(g.x, g.z).any(func(q): return q.size() > 6 and q[5] == g.q[0] and q[6] == g.q[1]), "and it is back")
	var at := Vector2(60, 4) if _known() else _clearing()
	var n := Things.put("barrel", at.x, at.y, {"r": 0.4, "top": 0.9})
	want(Things.thing("barrel", n.i) == n and Things.near(at.x, at.y).any(func(q): return is_same(q, n.solid)), "a barrel set down in play is one of the barrels")
	Things.hide(n)
	want(Things.grow_near(g.x, g.z, 3.0).any(func(d): return is_same(d, g)), "what can be gathered is found by its place")
	for p in [Vector2(372, 128), Vector2(-9, 40)] if _known() else [Vector2(g.x, g.z)]:
		T.tick(Vector3(p.x, 5, p.y), true)
		want(T.rids.size() > 1000 and T._todo.is_empty(), "%d things made round %s at once" % [T.rids.size(), p])

func ground() -> void:
	say("ground")
	for l in Land.isles:
		if not l.info.has("x0"): continue                    # a skerry: drawn by rule (skerry.gd), and no ground of a water's own
		var c := Vector2(l.info.cx, l.info.cz)
		var o := Land.land_at(c.x, c.y)
		if not _known():                         # its middle may be a fjord: its highest ground will do
			c = _top(l)
			o = Land.land_at(c.x, c.y)
		want(o == l and Land.height(c.x, c.y) > 0.5, "island %d %s: %.1f m high in its middle, %.0f m to the shore" % [l.id, l.name, Land.height(c.x, c.y), Land.coast(c.x, c.y)])
	var sea := Vector2(-600, 900) if _known() else Vector2(Waters.it.heart[0] - Waters.it.reach[0] + 60.0, Waters.it.heart[1] - Waters.it.reach[1] + 60.0)
	want(Land.land_at(sea.x, sea.y) == null and Land.height(sea.x, sea.y) < -3.0, "out at sea there is no land, and it is deep")
	for l in Land.isles:
		for w: Dictionary in ([l.info.water[2], l.info.water[3]] if l.id == 1 else []) if _known() else l.info.water:
			if w.k == "lake":
				want(Land.fresh(w.x, w.z) == w.y and Land.height(w.x, w.z) < w.y - 0.8, "a lake to swim in at %.0f, %.0f" % [w.x, w.z])
				continue
			var dry := []
			for i in range(1, w.pts.size() - 4):      # its spring may well up out of the ground
				var y = Land.fresh(w.pts[i][0], w.pts[i][1])
				if (y == null and w.pts[i][2] > 0.15) or w.pts[i][2] - Land.height(w.pts[i][0], w.pts[i][1]) < 0.35: dry.append(w.pts[i] + [Land.height(w.pts[i][0], w.pts[i][1]), y])
			want(dry.is_empty(), "a river of %d points runs unbroken from %.0f, %.0f (dry places: %s)" % [w.pts.size(), w.pts[0][0], w.pts[0][1], dry])
	var on := Vector2(30, 30) if _known() else _clearing()
	want(Land.fresh(on.x, on.y) == null, "and there is none on dry land")
	var n := Land.paint(on.x, on.y, 1.1, "gravel")
	want(n > 0 and Land.kind_at(on.x, on.y) == "gravel", "a gravel path is laid (%d changes)" % n)
	var kept := Land.painted()
	Land.paint_back([])
	want(Land.kind_at(on.x, on.y) != "gravel" and Land.painted().is_empty(), "given back as it was")
	Land.paint_back(kept)
	want(Land.kind_at(on.x, on.y) == "gravel", "and as the save has it")
	Land.paint_back([])
	var p: Dictionary = Village.places[0] if Village.places.size() else Data.home().v_places[0]
	want(Land.worn(p.x, p.z) >= 0.0, "ways are trodden: %.2f" % Land.worn(p.x, p.z))
	Land.trim([{"x": on.x, "z": on.y}], func(x, z): return absf(x - on.x) < 1.0 and absf(z - on.y) < 1.0)
	var isle := Land.land_at(on.x, on.y)
	want(isle.bare.size() > 0, "no grass under a floor (%d bits)" % isle.bare.size())
	Land.trim([], func(_x, _z): return false)
	want(isle.bare.is_empty(), "and it grows again")

## Open level ground with nothing on it, by the first village or where one wakes.
func _clearing() -> Vector2:
	var p := Vector2(Village.places[0].x, Village.places[0].z) if Village.places.size() else Vector2(Waters.it.eye[0], Waters.it.eye[1])
	for k in 4000:
		var q := p + Vector2.from_angle(k * 2.4) * (4.0 + k * 0.1)
		if Land.height(q.x, q.y) > 1.0 and Land.coast(q.x, q.y) > 4.0 and Land.fresh(q.x, q.y) == null and Land.normal(q.x, q.y).y > 0.95 and Land.kind_at(q.x, q.y) == "" and Land.worn(q.x, q.y) < 0.1 and Things.near(q.x, q.y).all(func(o): return Vector2(o[0] - q.x, o[1] - q.y).length() > o[2] + 1.0) and Things.walls_near(q.x, q.y).is_empty() and Houses.room_at(q.x, q.y) == null: return q
	return p

func _top(l) -> Vector2:
	var best := Vector2(l.info.cx, l.info.cz)
	for x in range(int(l.info.x0), int(l.info.x1), 8):
		for z in range(int(l.info.z0), int(l.info.z1), 8):
			if Land.height(x, z) > Land.height(best.x, best.y): best = Vector2(x, z)
	return best

func houses() -> void:
	say("houses")
	if Waters.at_home(): _arnors()
	want(Houses.rooms.size() >= (30 if Waters.at_home() else 1), "%d rooms with a roof" % Houses.rooms.size())
	var low := []
	for d: Village.Door in Village.doors:      # a metre in from every door: the middle of a lot need not lie on a floor, where a house has a wing
		var at := Vector2(d.x - sin(d.a), d.z - cos(d.a))
		if d.lot.get("floor", true) and Things.slab_at(at.x, at.y, d.y + 0.5) < Land.height(at.x, at.y): low.append([d.lot.id, d.x, d.z])
	want(low.is_empty(), "every house's floor lies over the ground %s" % [low])

func _arnors() -> void:
	var m: Dictionary = Houses.mends[0]
	var there := func(): return Things.walls_near(m.x, m.z).any(func(w): return is_same(w, m.w[0]))
	want(Houses.mends.size() == 5 and not m.on and not there.call(), "the gap in Arnor's wall, open")
	Houses.mended(0, true)
	want(m.on and there.call(), "one is mended and stops him")
	Houses.mended(0, false)
	want(not there.call(), "and open again")
	want(Houses.roof_over(0, 24, 3.0) > 8.0 and Houses.roof_over(0, 24, 3.0) < 11.0, "a roof over Arnor's house, %.1f m up" % Houses.roof_over(0, 24, 3.0))
	Houses.roofed(false)
	want(Houses.between(0, 24, 8, 24, 3.1) != Houses.between(0, 24, 1, 24, 3.1), "walls stand between")

func village() -> void:
	say("village")
	var V: Node3D = Village.it
	if Village.places.is_empty(): return
	if _known(): want(Village.places.size() == 6 and Village.place_at(380, 110).name == "Brynjasmark" and Village.place_at(0, 0) == null, "six places, and which one he is in")
	if _known(): want(Village.places[0].has("altar") and Village.fires.size() == 31 and Village.beds.size() == 42, "an altar at Brynjasmark, %d fires with the camp of those out fishing and the one under Old Aslak's tar, %d beds" % [Village.fires.size(), Village.beds.size()])
	elif Waters.at_home(): want(Village.places.size() == 6 and Village.places[0].has("altar") and Village.fires.size() >= 18 and Village.beds.size() >= 42, "six places, an altar at %s, %d fires, %d beds" % [Village.places[0].name, Village.fires.size(), Village.beds.size()])
	var p: Dictionary = Village.places[0]
	var s = Village.free_spot(p.focus[0], p.focus[1], 1.4, 3, 30)
	want(s != null and Things.near(s.x, s.z).all(func(q): return Vector2(q[0] - s.x, q[1] - s.z).length() > q[2] + 1.39), "a free spot by the fire: %s" % s)
	var d: Village.Door
	for q in Village.doors: if not q.home and (d == null or Vector2(q.x - p.x, q.z - p.z).length() < Vector2(d.x - p.x, d.z - p.z).length()): d = q
	if not want(d != null, "there is a door near %s" % p.name): return
	for i in 60: V._swing(0.05, d.x + 9.0, d.z + 9.0)
	want(d.open == 0.0, "the door of a %s is shut while nobody comes" % d.lot.id)
	for i in 60: V._swing(0.05, d.x, d.z + 1.5)
	want(d.open == 1.0, "and opens for whoever does")
	var blocked := []
	for q in Village.doors:      # (1.6 m within a door a post of the hall may stand: he goes round it, as bot=doorways walks it)
		var out := Vector2(sin(q.a), cos(q.a))
		for k in 9:
			var b := Vector2(q.x, q.z) + out * (1.6 - k * 0.4)
			var x := b.x
			var z := b.y
			for o in Things.near(x, z):
				if k < 8 and Vector2(o[0] - x, o[1] - z).length() < o[2] + 0.28 and o[3] > q.y + 0.5 and o[4] < q.y + 1.2: blocked.append([q.lot.id, q.n, snappedf(1.6 - k * 0.4, 0.1), o])
			for w in Things.walls_near(x, z):
				var c := Geometry2D.get_closest_point_to_segment(b, Vector2(w[0], w[1]), Vector2(w[2], w[3]))
				if c.distance_to(b) < w[4] + 0.25 and w[5] > q.y + 0.5 and w[6] < q.y + 1.2: blocked.append([q.lot.id, q.n, snappedf(1.6 - k * 0.4, 0.1), w])
	want(blocked.is_empty(), "every door can be walked through %s" % [blocked])

func light() -> void:
	say("light")
	Main.it.free_eye = false
	var d: Village.Door
	for q in Village.doors: if q.lot.id == "longhouse": d = q; break
	if d == null: return
	var out_ := Vector2(sin(d.a), cos(d.a))
	d.open = 1.0
	Main.it.hero.p = Vector3(d.x - out_.x * 2.0, d.y, d.z - out_.y * 2.0)
	Things.it.tick(Main.it.hero.p, true)
	for i in 200:
		Lights.tick(0.1)
		await get_tree().process_frame
		if Lights.it._task < 0 and i > 20: break
	var side := Vector2(out_.y, -out_.x)
	var c: Vector2 = Vector2(d.lot.x, d.lot.z) - out_ * (d.lot.d / 2.0 - 1.0) - side * (d.lot.w / 2.0 - 1.0)
	var out := Lights.at(d.x + out_.x * 2.5, d.z + out_.y * 2.5)
	var by := 1.0
	for q: float in [1.0, 1.3, 1.6]:      # a metre in, or as far behind a porch as its hall begins: between them stands a wall, and over a wall lies no room
		by = Lights.at(d.x - out_.x * q, d.z - out_.y * q)
		if by < 1.0: break
	var deep := Lights.at(c.x, c.y)
	# under a lane's roof (the north) 0.00 to 0.33 of the day comes in at a door (bot=door_look all=1): those houses are lit by hearth and lamps, so no least is asked of the daylight there
	var roofed := not Waters.at_home() and out < 1.0
	want(roofed and by < 0.5 or out == 1.0 and by < 1.0 and by > (0.3 if d.a == 0.0 else 0.12) and deep < (by * 0.6 if _known() else 0.5), "daylight: out %.2f, inside the door %.2f, in the corner %.2f" % [out, by, deep])
	var n := Lights.it._lamps.filter(func(l): return l.s != null).size()
	want(n > 2, "%d fires near him have a lamp" % n)

## A whole day in each village: does everybody get where he is going, does nobody walk through a wall?
func folk() -> void:
	say("folk")
	want(Folk.list.size() == 55 or not Waters.at_home(), "%d people" % Folk.list.size())
	var L := _asked()
	say("%d of %d places: %s" % [L.size(), Folk._places.filter(_has_ways).size(), ", ".join(L.map(func(v: Folk.Place) -> String: return v.p.name))])
	for v: Folk.Place in L:
		Play.S.day.t = 5.0
		await tp(v.p.focus[0] + 3.0, v.p.focus[1] + 4.0)
		var t0 := Time.get_ticks_msec()
		while not v.laid:
			await step(1)
			await get_tree().process_frame
		say("%s: its ground laid out in %d ms, %d places to be, %d by the fire, %d by the hearths" % [v.p.name, Time.get_ticks_msec() - t0, v.spots.size(), v.fire.size(), v.home.size()])
		want(v.who.all(func(q): return _wakes(q) or q.bed != null and q.home != null), "everybody has a house and a bed %s" % [v.who.filter(func(q): return not _wakes(q) and (q.bed == null or q.home == null)).map(func(q): return [q.n, q.home != null])])
		var lost := []
		var c := Vector2(v.fire[0].x, v.fire[0].z) if v.fire else Vector2(v.spots[0].x, v.spots[0].z)
		for s in v.spots + v.home + v.fire + v.who.map(func(q): return q.bed): if s and v.net.path(c, Vector2(s.x, s.z)).is_empty(): lost.append([snappedf(s.x, 0.1), snappedf(s.z, 0.1), s.role, s.sit, s.bed != null])
		want(lost.is_empty(), "every place can be walked to %s" % [lost])
		var through := []
		var doing := {}
		var h: Hero = Main.it.hero
		var cost := 0
		var n := 0
		var clock := 5.0
		while clock < 25.2:      # some sit by the fire till towards midnight
			var before := {}      # by person: in a town some go over to the market's quarter and home again
			for q in v.who: before[q] = Vector2(q.x, q.z)
			var from := Time.get_ticks_usec()
			Folk.tick(0.1, h)
			cost += Time.get_ticks_usec() - from
			n += 1
			clock += 0.1 / 50.0
			Play.S.day.t = fposmod(clock, 24.0)
			for q in v.who:
				if not before.has(q): continue
				var a: Vector2 = before[q]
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
		for i in 25:      # who has the longest way home gets a little more of the night (who is stuck still stands there after it)
			if v.who.all(func(q): return _wakes(q) or q.spot and q.spot.bed != null): break
			await secs(1.0)
		var up: Array = v.who.filter(func(q): return not (_wakes(q) or q.spot and q.spot.bed != null)).map(func(q): return "%s %s at %.0f, %.0f%s" % [q.n, q.st, q.x, q.z, " to %.0f, %.0f" % [q.spot.x, q.spot.z] if q.spot else ""])
		want(up.size() <= ceili(v.who.size() / 3.0) if not Waters.at_home() else up.is_empty(), "and all are in bed at night, but for a few in a town who have far to go %s" % [up])

static func _has_ways(v: Folk.Place) -> bool: return v.i < 50      # they who live in the rock have none (qa_stair looks at them)

const ITSELF := 9      ## what the look at the water itself takes, counted in people

## The places this run gives a day.
func _asked() -> Array:
	var L := Folk._places.filter(_has_ways)
	if main.args.has("places"):
		var names: PackedStringArray = main.args.places.to_lower().replace("_", " ").split(",")
		var o := L.filter(func(v: Folk.Place) -> bool: return v.p.name.to_lower() in names)
		want(o.size() == names.size(), "every place asked for is there: %s" % [names])
		return o
	if not main.args.has("share"): return L
	var q: PackedStringArray = main.args.share.split("/")
	var shares := range(int(q[1])).map(func(_k: int) -> Array: return [])
	var takes := shares.map(func(_k: Array) -> int: return 0)
	takes[0] = ITSELF
	L.sort_custom(func(a: Folk.Place, b: Folk.Place) -> bool: return a.who.size() > b.who.size() or a.who.size() == b.who.size() and a.i < b.i)
	for v: Folk.Place in L:
		var k := takes.find(takes.min())
		shares[k].append(v)
		takes[k] += v.who.size()
	return shares[int(q[0]) - 1]

var _what := ""       ## the last thing somebody stood in

func _in_something(q: Folk.Soul) -> bool:
	for o in Things.near(q.x, q.z):
		if o.size() > 5 and o[5] == "stool" and q.v.home.any(func(t): return Vector2(t.x - o[0], t.z - o[1]).length() < 0.4): continue      # one sits down on it
		if o.size() > 5 and o[5] != "folk" and o[3] > q.y + 0.4 and o[4] < q.y + 1.2 and Vector2(o[0] - q.x, o[1] - q.z).length() < o[2] - 0.02:
			_what = "%s of %.2f at %.1f, %.1f, %.2f away" % [o[5], o[2], o[0], o[1], Vector2(o[0] - q.x, o[1] - q.z).length()]
			return true
	for w in Things.walls_near(q.x, q.z):
		if w[5] < q.y + 0.65 and (q.spot and q.spot.sit and Vector2(q.spot.x - q.x, q.spot.z - q.z).length() < 0.9 or q.st == "walk" and q.pi < 2 and q.path[0].distance_to(Vector2(q.x, q.z)) < 0.9): continue      # the bench he sits down on, or gets up from
		var far: float = Geometry2D.get_closest_point_to_segment(Vector2(q.x, q.z), Vector2(w[0], w[1]), Vector2(w[2], w[3])).distance_to(Vector2(q.x, q.z))
		var on := (Vector2(q.x, q.z) - Vector2(w[0], w[1])).dot((Vector2(w[2], w[3]) - Vector2(w[0], w[1])).normalized())
		if w[4] > 1.0 and (on < -0.1 or on > Vector2(w[0], w[1]).distance_to(Vector2(w[2], w[3])) + 0.1): continue      # a wall of stone or a stack two metres thick ends straight (net.gd, _bar): beyond its end he is not in it, whatever his shoulder brushes
		if w[5] > q.y + 0.4 and w[6] < q.y + 1.2 and far < w[4] - 0.02:      # his middle is in it: a shoulder that brushes a post is no wonder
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

## The guard at a gate and on a wall stands there by night too.
func _wakes(q: Folk.Soul) -> bool: return q.more.has("post") or q.more.has("beat")

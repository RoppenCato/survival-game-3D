extends "res://tests/decor_test.gd"
## What stands taken up and set down again (moved.gd, G), with the keys and the mouse: every piece of a house and its yard up and back, exactly as it was; that what others rest on stays; things set down elsewhere with their
## form, their turn, their number, what lies on them and in them, and nothing paid; Z; and every way it could be lost on: B, F, the board, another piece, a save, death, a boat, a bed.
##   T=200 L=900 LIGHT=1 GODOT="--fixed-fps 60 --headless" sh tools/run.sh ground=build bot=moved_test most=190 [part=back,rests,seen,set,walls,ends,tries]          part=own without ground=build

const MOVES := ["back", "rests", "seen", "set", "walls", "ends"]

func play() -> void:
	plan = load("res://tests/decor_plan.gd").new(self)
	for part: String in str(main.args.get("part", ",".join(MOVES))).split(","):
		say("== " + part)
		Build.clear()
		Builder._deeds = []
		Decor.start()
		main.building(false)
		await call("_do_" + part)

func rows() -> Array: return Build.save()

## The same as it was, piece by piece in the same order. (What a row says of a piece is all a save knows.)
func same(a: Array, b: Array) -> String:
	if a.size() != b.size(): return "%d pieces, there were %d" % [b.size(), a.size()]
	for i in a.size(): if str(a[i]) != str(b[i]): return "%s was %s" % [b[i], a[i]]
	return ""

## How each looks: its number, its shape (a log: how it lies, to the centimetre, for the older of the shapes laid out are let go again), how it ends, how thick and deep, what is drawn round it.
func looks_like() -> Array:      # (a shape by its size and its corners: in a keep the older ones are let go and laid out again)
	Build._see_openings(true)
	return Build.parts.map(func(p: Build.Piece) -> String: return "%d %s %d %s %.3f %d %s %s %s" % [p.id, p.k, p.v, p.ends, p.tone, p.eaves, null if p.k == "prop" else Array(p.lie).map(func(q: float) -> String: return "%.2f" % q) if p.lie.size() else shape_(p.mesh), p.walls.size(), round_(p)])

## What is drawn round it by itself: its eaves, the stones at its foot, the beam across its joists; a fire's own comes a frame or two later.
func round_(p: Build.Piece) -> String:
	if p.trim.is_empty() or p.K.thing != "": return "%s %d" % [p.crest.is_valid(), p.bends]
	var o := Array(p.lean.more).map(func(q: Array) -> String: return "%s at %s" % [shape_(q[0]), ((q[1] as Transform3D).origin * 100.0).round()])
	o.sort()
	return "%s %d %d: %s" % [p.crest.is_valid(), p.bends, o.size(), " ".join(o)]

func shape_(m: Mesh) -> String: return "none" if m == null else "%s %d" % [m.get_aabb().size.snapped(Vector3.ONE * 0.001), (m as ArrayMesh).surface_get_array_len(0)]

func piece(k: String) -> Build.Piece: return Build.parts.filter(func(p: Build.Piece) -> bool: return p.k == k)[0]

## He stands where he can see it and looks until it is what lies under the cross, and presses G. from: which way he stands from it, a few are tried.
func take(p: Build.Piece, far := 2.6) -> bool:
	var box := p.X * (p.mesh if p.mesh != null else Build.mesh_of(p)).get_aabb()
	var c := box.get_center()
	for i in 12:
		var a := (i / 2 if i % 2 == 0 else -(i + 1) / 2) * TAU / 12.0 + (p.a if p.K.fam in ["N", "W"] else atan2(O.x - c.x, O.z + 1.0 - c.z))
		var s := c + Vector3(sin(a), 0, cos(a)) * far
		h().place(Vector3(s.x, maxf(Build.deck(s.x, s.z, O.y + 0.3), Build.ground_at(s.x, s.z)), s.z), a + PI)
		main.view.y = NAN
		for q: Vector3 in [c, c + Vector3(0, box.size.y * 0.3, 0), c + Vector3(cos(a), 0, -sin(a)) * minf(box.size.x, box.size.z) * 0.3, c - Vector3(0, box.size.y * 0.3, 0)]:
			await see(q)
			if Builder._under_cross() != p: continue
			tap(KEY_G)
			await step(3)
			return Moved.on() and Moved.rows[0][0] == p.id
	return false

# ---- up and back again

func _do_back() -> void:
	await home()
	await _all_of("house and yard")

func _all_of(name_: String) -> void:
	main.building(true, "wall")
	var was := rows()
	var look_ := looks_like()
	var deep := Build.parts.map(func(p: Build.Piece) -> Array: return Array(p.deep))
	var up := 0
	var more := 0
	var stays := {}
	var bad := []
	for id: int in Build.parts.map(func(p: Build.Piece) -> int: return p.id):
		var p := Build.of({"id": id})
		var no := Moved.why_not(p)
		if no != "":
			stays[no] = stays.get(no, 0) + 1
			continue
		up += 1
		Moved.take_up(p)
		more += Moved.along.size()
		if Build.parts.size() + Moved.rows.size() != was.size() or not Build._falls.is_empty(): bad.append("%s: something fell" % p.k)
		var kept := same(was, rows())
		if kept != "": bad.append("%s in hand, and the save: %s" % [p.k, kept])
		if up % 7 == 0: await step(1)
		Builder._key(KEY_G)
		var no2 := same(was, rows())
		if no2 != "": bad.append("%s back: %s" % [p.k, no2])
		if Moved.on() or Builder.k != "wall": bad.append("%s: his hand holds %s" % [p.k, Builder.k])
	var undone := 0
	for id: int in Build.parts.filter(func(p: Build.Piece) -> bool: return p.K.fam == "R" and Moved.why_not(p) == "").map(func(p: Build.Piece) -> int: return p.id):      # set down where it was, and Z: what it had cut is as it was
		var p := Build.of({"id": id})
		Moved.take_up(p)
		if Moved.stood.is_empty():
			Moved.put_back()
			continue
		var g := Snap._ghost(p.k, p.at, p.a, 0.0)
		g.cut = p.K.cut
		g.v = p.v
		var no3 := Moved.set_down(g)
		if no3 != "":
			bad.append("%s set down: %s" % [p.k, no3])
			Moved.put_back()
			continue
		Builder.undo()
		undone += 1
		var no4 := same(was, rows())
		if no4 != "": bad.append("%s set down and Z: %s" % [p.k, no4])
	print("   %d roofs set down and undone" % undone)
	# taken down with F and all of it back with Z, what fell with it as well: every piece, and what had been cut by it is as it was
	var down := 0
	var fell := 0
	var ill := {}
	for id: int in Build.parts.map(func(p: Build.Piece) -> int: return p.id):
		var p := Build.of({"id": id})
		Builder._deeds.clear()
		Builder.take_away(p)
		if Build.of(p) != null: continue      # a chest his bag has no room for, and the like
		down += 1
		fell += was.size() - Build.parts.size() - 1
		Builder.undo()
		var no5 := same(was, rows())
		if no5 != "":
			if not ill.has(p.k): ill[p.k] = [0, no5]
			ill[p.k][0] += 1
		var no6 := same(look_, looks_like())
		if no5 == "" and no6 != "":
			if not ill.has(p.k + " to look at"): ill[p.k + " to look at"] = [0, no6]
			ill[p.k + " to look at"][0] += 1
	want(ill.is_empty(), "%s: %d taken down with F and back with Z, %d fell with them; %s" % [name_, down, fell, ill])
	await step(3)
	var now := looks_like()
	for i in now.size():
		if now[i] != look_[i]: bad.append("looks %s, was %s" % [now[i], look_[i]])
		for j in deep[i].size(): if absf(Build.parts[i].deep[j] - deep[i][j]) > 0.02: bad.append("%s: %s, was %s" % [now[i], Build.parts[i].deep, deep[i]])      # (a prop finds its foot anew: a centimetre)
	want(bad.is_empty(), "%s: %d of %d taken up and put back, %d along with them; %s stay; %s" % [name_, up, was.size(), more, stays, bad.slice(0, 6)])
	want(Build.parts.map(func(p: Build.Piece) -> int: return p.id) == Build.pieces.map(func(d: Dictionary) -> int: return d.id), "   the two lists are in step")

func _do_tries() -> void:
	var t: Variant = load("res://tests/tries_plans.gd").new()
	t.main = main
	for name_: String in str(main.args.get("only", "hut,cottage,smithy,loft,tower")).split(","):
		t.build(name_)
		t.stand_all()
		await step(4)
		await _all_of(name_)
		main.building(false)
	t.free()

# ---- what stays, and what is told

func _do_rests() -> void:
	await home()
	for q: Array in [["floorP", ""], ["wall", "Other things rest on it"], ["beam", "Other things rest on it"], ["table", ""], ["rug", ""], ["frame", ""], ["prop", ""], ["window", ""], ["whites", ""]]:
		var L := Build.parts.filter(func(p: Build.Piece) -> bool: return p.k == q[0])
		var says := L.map(func(p: Build.Piece) -> String: return Moved.why_not(p))
		want(says.has(q[1]), "%s: %d stay, %d do not" % [q[0], says.count("Other things rest on it"), says.count("")])
	Build.place("claim", O.x + 14.0, Land.height(O.x + 14.0, O.z), O.z)
	want(Moved.why_not(piece("claim")) != "", "a claim stone: " + Moved.why_not(piece("claim")))
	# by the keys
	hold("wall")
	var n := Build.parts.size()
	var on_it := Build.hung_on(piece("table")).map(func(p: Build.Piece) -> String: return p.k)
	want(await take(piece("table")) and Build.parts.size() == n - 1 - on_it.size() and Builder.k == "table", "G takes up the table with %s: %s" % [on_it, told()])
	want(Builder.label("table").contains("what is on it") and Builder.price("table").is_empty() and Builder.shows_keys(), "it says so and costs nothing: " + Builder.label("table"))
	tap(KEY_ESCAPE)
	await step(2)
	want(not Moved.on() and Builder.on and Builder.k == "wall" and Build.parts.size() == n, "Esc puts it back and he builds on")
	var bears := Build.parts.filter(func(p: Build.Piece) -> bool: return p.k == "wall" and Moved.why_not(p) != "")
	UI.noted = {}
	want(not await take(bears[0], 4.0) and Build.parts.size() == n and UI.noted.get("x", "") == "Other things rest on it", "a wall that bears the roof stays, and he is told: %s" % [UI.noted.get("x")])

## Every one of them can be taken up by looking at it.
func _do_seen() -> void:
	await home()
	hold("wall")
	var was := rows()
	var not_ := []
	var n := 0
	for id: int in decor().filter(func(p: Build.Piece) -> bool: return not main.args.has("only") or p.k in str(main.args.only).split(",")).map(func(p: Build.Piece) -> int: return p.id):
		var p := Build.of({"id": id})
		n += 1
		if not await take(p):
			not_.append("%s at %s, he sees %s" % [p.k, (p.at - O).snapped(Vector3.ONE * 0.01), Builder._under_cross().k if Builder._under_cross() else "nothing"])
			if not Moved.on(): continue
		tap(KEY_G)
		await step(1)
	want(not_.is_empty(), "%d of %d decorations come to hand when he looks at them: not %s" % [n - not_.size(), n, not_])
	want(same(was, rows()) == "", "and all is as it was: " + same(was, rows()))

# ---- set down elsewhere

## Taken up, carried to the first of those places where it can go ([where he stands, where he looks]), and set down with a click.
func _put(p: Build.Piece, at: Array, wheel_ := 0) -> bool:
	if not await take(p): return want(false, "%s not in hand: he looks at %s, %s" % [p.k, Builder._under_cross().k if Builder._under_cross() else "nothing", UI.noted.get("x")])
	var no := []
	for q: Array in at:
		stand_at(["", 0, q[0], q[1]])
		await see(O + q[1])
		await step(3)
		for i in wheel_: await wheel(1)
		await step(2)
		if Builder.state == "good": break
		no.append(told())
	var g := told()
	click()
	await step(4)
	if want(not Moved.on(), "set down: %s %s" % [g, no]): return true
	Moved.put_back()
	return false

func _do_set() -> void:
	await home()
	hold("floor")
	var n := Build.parts.size()
	var was := rows()
	var outside := [[Vector3(-7, 0, -1), Vector3(-4, 1.4, -1)], [Vector3(7, 0, -1.75), Vector3(4, 1.4, -1.75)], [Vector3(0, 0, -7.5), Vector3(1, 1.4, -4)], [Vector3(0, 0, -7.5), Vector3(-1, 1.4, -4)]]
	var under := [[Vector3(0, 0, 2.6), Vector3(0.3, 2.75, 1)], [Vector3(0, 0, 2.6), Vector3(-0.5, 2.75, 1)], [Vector3(-2.6, 0, 2.6), Vector3(-2.6, 2.75, 1)], [Vector3(2.8, 0, 2.6), Vector3(2.8, 2.75, 1)], [Vector3(-2.6, 0, 1.6), Vector3(-2.6, 2.75, -1)]]
	# each: its form, its turn and its number stay
	for q: Array in [["casks", [[Vector3(7, 0, 9), Vector3(8.0, -0.25, 6.0)]]], ["tubB", [[Vector3(-9, 0, 6), Vector3(-9, -0.25, 3.6)]]], ["lampW", outside], ["bannerA", outside], ["wreath", outside], ["hung", outside], ["hams", under], ["onions", under],
			["lampT", [[Vector3(-1.4, 0, 1.8), Vector3(-2.6, 0, 2.6)], [Vector3(0, 0, 2.6), Vector3(-1.6, 0, 0)]]], ["mat", [[Vector3(7, 0, 9), Vector3(8.0, -0.25, 8.0)]]], ["postH", [[Vector3(-9, 0, 9), Vector3(-9, -0.25, 6)]]]]:
		var p := piece(q[0])
		var id := p.id
		var a := p.a
		var v := p.v
		var on_ := p.at
		if not await _put(p, q[1]): continue
		p = Build.of({"id": id})
		want(Build.parts.size() == n and p != null and p.at.distance_to(on_) > 0.2 and p.v == v and p.k == q[0] and Builder.k == "floor", "   %s stands elsewhere under its own number (%s from %s), and he has the floor in hand again" % [q[0], p.at - O, on_ - O])
		if p != null and q[0] in ["casks", "tubB", "lampT", "mat", "postH"]: want(absf(angle_difference(p.a, a)) < 0.01, "   turned as it was")
	# the wheel turns what he has in hand, and another click lays no floor at once
	await _put(piece("casks"), [[Vector3(9, 0, 9), Vector3(10.0, -0.25, 6.0)]], 2)
	click()
	await step(3)
	want(Build.parts.size() == n, "a second click lays nothing")
	# the table with what is on it
	var t := piece("table")
	var on_it := Build.hung_on(t)
	var rel := on_it.map(func(p: Build.Piece) -> Vector3: return t.inv * p.at)
	var tid := t.id
	await _put(t, [[Vector3(-9, 0, 12.0), Vector3(-11, -0.25, 14.0)], [Vector3(9, 0, 12.0), Vector3(12, -0.25, 13.0)]], 3)
	t = Build.of({"id": tid})
	var now := on_it.map(func(p: Build.Piece) -> Vector3: return t.inv * Build.of({"id": p.id}).at if Build.of({"id": p.id}) != null else Vector3.INF)
	var off := 0.0
	for i in rel.size(): off = maxf(off, rel[i].distance_to(now[i]))
	want(rel.size() >= 1 and off < 0.01 and t.at.distance_to(O) > 6.0, "%d things on the table went with it (%.3f off)" % [rel.size(), off])
	# Z, one after another, until all is where it was
	var deeds := Builder._deeds.size()
	for i in deeds: tap(KEY_Z); await step(3)
	want(same(was, rows()) == "", "Z %d times and all is where it was: %s" % [deeds, same(was, rows())])
	tap(KEY_Z)
	await step(2)
	want(same(was, rows()) == "", "once more undoes nothing")

# ---- walls and floors nothing rests on

func _do_walls() -> void:
	_stand("flat", 0.25)
	floors("floorP", -2, 2, -2, 2)
	put("wall", -1.0, 0, 2.0)
	put("door", 1.0, 0, 2.0)
	await step(3)
	Decor.take("hung", 0)
	Build.place("hung", O.x - 1.0, O.y + 1.5, O.z + 2.0, 0.0, 0, null, 0)
	Build.place("frame", O.x + 1.0, O.y, O.z + 2.0, 0.0, 0, null, 0)
	await step(2)
	hold("bench")
	var n := Build.parts.size()
	var was := rows()
	await _put(piece("wall"), [[Vector3(-6, 0, -1), Vector3(-2.0, 0.1, -1)]])
	var w := Build.parts.filter(func(p: Build.Piece) -> bool: return p.k == "wall")
	want(w.size() == 1 and w[0].at.distance_to(O + Vector3(-2, 0, -1)) < 0.05 and Build.parts.size() == n, "a wall with its shield stands at the west side: %s" % [w.map(func(p: Build.Piece) -> Vector3: return (p.at - O).snapped(Vector3.ONE * 0.01))])
	want(floats(piece("hung")) == "", "the shield hangs on it: %s %s" % [(piece("hung").at - O).snapped(Vector3.ONE * 0.01), floats(piece("hung"))])
	await _put(piece("door"), [[Vector3(1.0, 0, -6), Vector3(1, 0.1, -2)]])
	want(piece("door").at.distance_to(O + Vector3(1, 0, -2)) < 0.05 and Faces.hangs(piece("frame"), piece("door")), "a door and its frame at the north side")
	for i in 2: tap(KEY_Z); await step(3)
	want(same(was, rows()) == "", "and back by Z: " + same(was, rows()))

# ---- every way it ends

func _do_ends() -> void:
	await home()
	var was := rows()
	var n := was.size()
	var ways := {"B": KEY_B, "Esc": KEY_ESCAPE, "G": KEY_G, "F": KEY_F, "Tab": KEY_TAB, "Z": KEY_Z, "V": KEY_V, "Del": KEY_DELETE, "3": KEY_3, "R, then G": KEY_R}
	for w: String in ways:
		Build.clear()
		Build.load_saved(was)
		Builder._deeds = []
		hold("wall")
		if not want(await take(piece("table")) and Build.parts.size() < n, "the table is up"): continue
		tap(ways[w])
		if w.begins_with("R"):
			await step(2)
			want(Moved.on(), "   R leaves it in his hand")
			tap(KEY_G)
		await step(3)
		want(not Moved.on() and same(was, rows()) == "", "%s: it is back %s" % [w, same(was, rows())])
		if Builder.is_open: tap(KEY_ESCAPE)
		main.building(false)
		await step(2)
	# the board by the right button, a bed, the end of the ground
	for w: String in ["right button", "a bed", "a boat's seat", "cleared"]:
		Build.clear()
		Build.load_saved(was)
		hold("wall")
		want(await take(piece("table")), "the table is up")
		match w:
			"right button": click(MOUSE_BUTTON_RIGHT)
			"a bed": Rest.rest(Build.pieces.filter(func(q: Dictionary) -> bool: return q.k == "benchW")[0])
			"a boat's seat": h().fixed = {"x": h().p.x, "y": h().p.y, "z": h().p.z, "yaw": 0.0, "clip": "idle"}
			"cleared": Builder.wipe()
		await step(4)
		if w == "cleared": tap(KEY_Z)
		await step(4)
		want(not Moved.on() and same(was, rows()) == "", "%s: it is back %s" % [w, same(was, rows())])
		if w == "a bed": Rest.up()
		h().fixed = null
		if Builder.is_open: tap(KEY_ESCAPE)
		main.building(false)
		await secs(0.5)

# ---- how it looks: W=3440 H=1440, out=C:/folder

func _do_glass() -> void:
	await home()
	if main.args.has("clock"): Yard.hour = float(main.args.clock)
	UI.choices.bars = str(main.args.get("bars", "belt"))
	hold("tubA")
	stand_at(["", 0, Vector3(6.5, 0, 9.5), Vector3(6.0, 0, 6.0)])
	await see(O + Vector3(6.6, -0.25, 6.4))
	await secs(1.0)
	await pic("row_ground")
	hold("hung")
	stand_at(["", 0, Vector3(-8.4, 0, -1), Vector3(-4, 1.4, -1)])
	await see(O + Vector3(-4, 1.4, -1.0))
	await secs(0.6)
	await pic("row_wall")
	hold("wall")
	await take(piece("table"))
	stand_at(["", 0, Vector3(-9, 0, 9.0), Vector3(-10, -0.25, 11.0)])
	await see(O + Vector3(-10, -0.25, 12.0))
	await secs(0.6)
	await pic("moved_table")
	tap(KEY_G)
	await step(4)
	# a wall of its own with a shield on it
	Build.clear()
	floors("floorP", -2, 2, -2, 2)
	put("logs", -1.0, 0, 2.0)
	Build.place("hung", O.x - 1.0, O.y + 1.5, O.z + 2.0, 0.0, 0, null, 0)
	for p in Build.parts: p.pop = 1.0
	await step(3)
	await take(piece("logs"), 4.0)
	stand_at(["", 0, Vector3(1.0, 0, 6.5), Vector3(1.0, 0.4, 2)])
	await see(O + Vector3(1.0, 0.3, 2))
	await secs(0.6)
	await pic("moved_wall")
	tap(KEY_G)
	await step(4)
	await home()
	hold("wall")
	await take(Build.parts.filter(func(p: Build.Piece) -> bool: return p.k == "wall" and Moved.why_not(p) != "")[0], 4.0)
	await secs(0.2)
	await pic("moved_no")

# ---- in his own game: what is in a chest, over a fire, on the pegs; the save and death

func _do_own() -> void:
	Play.S.held.wood = 1
	Play.S.did["rite"] = 1
	O = Vector3(40.0, 0, 40.0)
	for i in 200:      # open dry ground
		var c := Vector2(20.0 + (i % 20) * 6.0, -30.0 + (i / 20) * 9.0)
		if Land.height(c.x, c.y) > 0.8 and Things.near(c.x, c.y).is_empty() and Ch1.theirs(c.x, c.y) in [null, ""] and absf(Land.height(c.x + 3, c.y) - Land.height(c.x - 3, c.y)) < 0.4:
			O = Vector3(c.x, 0, c.y)
			break
	O.y = Land.height(O.x, O.z)
	say("at %s" % O)
	var chest := Build.place("chest", O.x, O.y, O.z, 0.4)
	Play.chest(Play.chest_id(chest.d))[2] = {"it": "wood", "n": 7}
	var fire := Build.place("hearth", O.x + 3.0, Land.height(O.x + 3.0, O.z), O.z)
	Play.S.cook[Build.fire_id(fire)] = {"q": [{"it": "roast", "of": 3, "n": 1, "got": 0, "c": {}}], "t": 2.0}
	var bed := Build.place("bed", O.x - 3.0, Land.height(O.x - 3.0, O.z), O.z)
	Play.S.bed = {"x": bed.x, "y": bed.y, "z": bed.z}
	await step(4)
	want(chest != null and fire != null and bed != null, "a chest, a fire and a bed")
	main.building(true, "bench")
	var bag := str(Play.S.slots)
	for q: Array in [[chest.id, Vector3(0, 0, 3.0)], [fire.id, Vector3(3.0, 0, 3.0)], [bed.id, Vector3(-3.0, 0, 3.4)]]:
		var p := Build.of({"id": q[0]})
		h().place(Vector3(p.x, Land.height(p.x, p.z + 3.0), p.z + 3.0), PI)
		main.view.y = NAN
		await see(p.at + Vector3(0, 0.25, 0))
		await step(3)
		tap(KEY_G)
		await step(3)
		if not want(Moved.on(), "he has the %s in hand" % p.k): continue
		# saved now, the save has it where it stood, and what is in it
		Play.pack()
		var file: Array = Play.S.built
		want(file.any(func(r: Array) -> bool: return r[0] == p.k and absf(r[1] - p.x) < 0.01 and absf(r[3] - p.z) < 0.01), "   a save now has it at its old place")
		h().place(Vector3(p.x, Land.height(p.x, p.z + 6.0), p.z + 6.0), PI)
		await see(Vector3(p.x + 0.4, Land.height(p.x, p.z + 3.0), p.z + 3.0))
		await step(4)
		var g := told()
		click()
		await step(4)
		var now := Build.of({"id": q[0]})
		want(now != null and not Moved.on() and now.at.distance_to(p.at) > 1.0, "   set down: " + g)
	var c := Build.of({"id": chest.id})
	want(Play.S.chest.size() >= 1 and Play.S.chest.has(Play.chest_id(c.d)) and Play.chest(Play.chest_id(c.d))[2] != null and int(Play.chest(Play.chest_id(c.d))[2].n) == 7, "the wood lies in the chest yet: %s" % [Play.S.chest])
	var f := Build.of({"id": fire.id})
	want(Play.S.cook.has(Build.fire_id(f)) and Play.S.cook.size() == 1, "the roast hangs over the fire yet: %s" % [Play.S.cook.keys()])
	var b := Build.of({"id": bed.id})
	want(Vector2(Play.S.bed.x - b.x, Play.S.bed.z - b.z).length() < 0.01, "and he wakes in his bed")
	want(str(Play.S.slots) == bag, "his bag is as it was")
	for i in 3: tap(KEY_Z); await step(3)
	want(Build.of({"id": chest.id}).at.distance_to(chest.at) < 0.01 and Play.S.chest.has(Play.chest_id(chest.d)) and int(Play.chest(Play.chest_id(chest.d))[2].n) == 7 and Play.S.cook.has(Build.fire_id(fire)) and absf(Play.S.bed.x - bed.x) < 0.01, "Z three times: all back, with all that was in it")
	# death with the chest in his hand
	h().place(Vector3(chest.x, Land.height(chest.x, chest.z + 3.0), chest.z + 3.0), PI)
	await see(chest.at + Vector3(0, 0.25, 0))
	await step(3)
	tap(KEY_G)
	await step(2)
	want(Moved.on(), "the chest in hand, and he dies")
	Play.die()
	await step(3)
	want(not Moved.on() and Build.of({"id": chest.id}) != null and int(Play.chest(Play.chest_id(chest.d))[2].n) == 7, "it stands where it was, with the wood in it")

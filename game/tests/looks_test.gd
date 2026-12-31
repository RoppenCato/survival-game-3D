extends Bot
## The wheel turns a wall round and goes through its looks where it is held by what stands, the choice holds along the row, V takes it, R and a save (Robin, 2026-12-29).
##   GODOT="--fixed-fps 60" sh tools/run.sh ground=build bot=looks_test out=C:/folder [k=wall,window]
##   part=row: the row of looks over the bar where several kinds of wall meet, on the ground and on a wall, and for a piece that lies loose; with out= pictures of it

func see(to: Vector3) -> void:
	for i in 12:
		var d := (to - main.cam.global_position).normalized()
		var w := -main.cam.global_basis.z
		main.view.yaw += angle_difference(atan2(w.x, w.z), atan2(d.x, d.z))
		main.view.pitch = clampf(main.view.pitch + asin(w.y) - asin(d.y), -1.2, 1.3)
		await step()
	await step(8)

func notch(up := true, alt := false) -> void:
	for on in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_WHEEL_UP if up else MOUSE_BUTTON_WHEEL_DOWN
		e.pressed = on
		e.alt_pressed = alt
		get_viewport().push_input(e)
	await step(4)

func lay() -> Build.Piece:
	var n := Build.parts.size()
	click()
	await secs(0.35)
	return Build.parts[-1] if Build.parts.size() > n else null

## [which, whether its face looks in to him], as it is seen: the row stands along z = c.z - 1 and he on its floor.
func shown() -> Array: return [Looks._first(Builder.ghost.k, Builder.ghost.v), 1 if cos(Builder.ghost.a) > 0.0 else 0]

## Which look it has: walls of stone have three lays of each, by the place.
func first_(p: Build.Piece) -> int: return Looks._first(p.k, p.v)

func play() -> void:
	var c := Grounds.spot(0.0, 26.0)
	if main.args.get("part", "") == "row":
		await _row(c)
		return
	for k: String in main.args.get("k", "wall,half,daub,elmW,window,door,rail,stoneT,stoneW").split(","):
		await _one(k, c)

func _one(k: String, c: Vector3) -> void:
	Build.clear()
	Looks.chosen = {}
	for x in 5: for z in 2: Build.place("floor", c.x + x * 2, c.y + 0.2, c.z + z * 2)
	for p in Build.parts: p.pop = 1.0
	var edge := func(x: int) -> Vector3: return Vector3(c.x + x * 2, c.y + 0.2, c.z - 0.98)
	await tp(c.x, c.z + 2.6, c.x, c.z)
	main.building(true, k)
	await see(edge.call(0))
	if not want(Builder.ghost != null and Builder.ghost.held and Builder.state != "bad", "%s: held by the floor's edge" % k): return
	var L := Looks.all(k)
	var all: int = Builder.looks[1].size()      # with the other kinds of its sort (sorts.gd)
	var two: Array = Looks.TWO_FACES.get(k, [])
	var first := shown()
	want(not first[0] in two or first[1] == 0, "%s: of itself its better face looks out" % k)
	var seen := {}
	var from: int = Builder.looks[0]
	want(UiPieces.row_up() and Builder.looks[1].filter(func(e: Array) -> bool: return e[0] == k).size() == L.size(), "%s: the row over the bar has its %d looks, of %d in all" % [k, L.size(), all])
	var told := []
	for i in all:
		var s := shown()
		if not row_true() or Builder.looks[0] != posmod(from - i, all): told.append([i, Builder.looks[0], s])
		if Builder.k == k: seen[s if s[0] in two else [s[0]]] = true
		if i and main.args.has("out") and i < 3 and k in ["wall", "window"]: await pic("%s_%d" % [k, i])
		await notch()
	want(told.is_empty(), "%s: and the one that is lit is the one in his hand: %s" % [k, told])
	want(seen.size() == L.size(), "%s: the wheel shows each of its %d looks: %s" % [k, L.size(), seen.keys()])
	want(shown() == first or not first[0] in two and shown()[0] == first[0], "%s: and comes round to the first" % k)
	await notch(false)
	await notch()
	want(shown()[0] == first[0], "%s: one back and one on is the same" % k)
	# its better face turned in to him, or only the next of its kind where both are alike
	for i in all:
		await notch()
		if Builder.k != k: continue
		if two.is_empty() or shown()[0] in two and shown()[1] == 1: break
	want(two.is_empty() or shown()[0] in two and shown()[1] == 1, "%s: its better face turned in: %s" % [k, shown()])
	var a := await lay()
	if not want(a != null, "%s: laid" % k): return
	for x in [1, 2]:
		await tp(c.x + x * 2, c.z + 2.6, c.x + x * 2, c.z)
		await see(edge.call(x))
		var b := await lay()
		want(b != null and first_(b) == first_(a) and (not a.v in two or cos(b.a - a.a) > 0.9), "%s: the next in the row has the same look" % k)
	tap(KEY_R)
	await tp(c.x + 6, c.z + 2.6, c.x + 6, c.z)
	await see(edge.call(3))
	want(not Looks.chosen.has(k), "%s: R forgets it" % k)
	var d := await lay()
	want(d != null and first_(d) == first_(a) and (not a.v in two or cos(d.a - a.a) > 0.9), "%s: and it still goes on as its neighbour does" % k)
	# another look by hand, and V on the first brings that one's back
	await notch()
	Builder.choose(k)
	Looks.chosen[k] = [(first_(a) + (3 if k in Joinery.STONES else 1)) % Build.KIND[k].vars, 0]
	await tp(c.x, c.z + 2.6, c.x, c.z)
	await see(Vector3(a.x + (0.62 if k == "door" else 0.75), a.y + (0.4 if k in ["rail", "half"] else 0.55), a.z))
	tap(KEY_V)
	await step(4)
	want(Looks.chosen.get(k, []) == [first_(a), 0 if two.is_empty() else 1], "%s: V takes its look too: %s" % [k, Looks.chosen.get(k)])
	await tp(c.x + 8, c.z + 2.6, c.x + 8, c.z)
	await see(edge.call(4))
	want(shown()[0] == first_(a) and (not a.v in two or cos(Builder.ghost.a - a.a) > 0.9), "%s: and the next is as that one" % k)
	var was := Builder.ghost.a
	await notch(true, true)
	want(absf(angle_difference(Builder.ghost.a, was)) > 0.3, "%s: Alt and the wheel turn it where it stands: %.2f" % [k, angle_difference(Builder.ghost.a, was)])
	await notch()
	want(Builder.looks[1].size() < 2 or absf(angle_difference(Builder.ghost.a, was)) > 0.3, "%s: and the wheel alone goes on through its looks" % k)
	Builder.choose(k)
	tap(KEY_R)
	var S := Build.save()
	var before: Array = Build.parts.map(func(p: Build.Piece) -> Array: return [p.k, p.v, snappedf(p.a, 0.01)])
	Build.clear()
	Build.load_saved(S)
	want(Build.parts.map(func(p: Build.Piece) -> Array: return [p.k, p.v, snappedf(p.a, 0.01)]) == before, "%s: saved and opened, all look as they did" % k)

## Whether the look that is lit in the row is what the piece in his hand is as it is drawn, and the side of it he sees.
func row_true() -> bool:
	var g := Builder.ghost
	var e: Array = Builder.looks[1][Builder.looks[0]]
	if not Looks.has(g.k): return e[0] == g.k
	var p := Build.make(g.k, g.x, g.y, g.z, g.a, g.cut)
	p.v = g.v
	p.rests = Build.rests_on_ground(p)
	Build.settle(p)
	var v := Opening.look(g.v) if Opening.knows(g.k) else g.v if not g.k in Joinery.STONES else Looks._first(g.k, g.v)
	var other: bool = v in Looks.TWO_FACES.get(g.k, []) and (p.inv * main.hero.p).z < 0.0
	if e[2] == p.skin and e[3] == other and (e[1] == v or Looks.PAIRS.has(g.k) and Looks.look(g.k, e[1]) == Looks.look(g.k, g.v)): return true
	say("   lit %s, in his hand %d %s %s" % [e, v, p.skin, other])
	return false

func _row(c: Vector3) -> void:
	# two kinds of wall in a line, on a floor of boards, and room between them; a wall of stone, and room on it
	for q: Array in [["daub", -4.0, 0], ["daub", -2.0, 0], ["stoneT", 2.0, 0], ["stoneT", 4.0, 0], ["stoneT", 6.0, 0], ["logs", -9.0, 0]]: Build.place(q[0], c.x + q[1], c.y, c.z, 0.0, 0, null, q[2])
	Build.place("stoneT", c.x + 8.0, c.y + 0.0, c.z, 0.0, 0, null, 3)
	for p in Build.parts: p.pop = 1.0
	for q: Array in [["stoneT", Vector3(10, 0.6, 0), 2, "of stone", ["High stone wall", "Limewashed wall"]], ["stoneW", Vector3(6, 3.0, 0), 4, "of stone, on a wall", ["Battlement", "Breastwork", "Limewashed battlement", "Limewashed breastwork"]], ["stoneW", Vector3(10, 0.3, 0), 4, "of stone, on the ground", ["Battlement", "Dry stone wall", "Limewashed battlement", "Limewashed breastwork"]], ["window", Vector3(0, 1.0, 0), 12, "between clay and stone", ["Arrow slit", "Hatch", "Window"]], ["door", Vector3(0, 1.0, 0), 8, "between clay and stone", ["Door"]],
			["gate", Vector3(11, 0.8, 0), 0, "beside white stone", ["Gate"]], ["wall", Vector3(-6, 0.8, 0), 5, "beside clay", ["Board wall", "Elm wall"]], ["daub", Vector3(-6, 0.8, 0), 4, "beside clay", ["Daub wall"]]]:
		Looks.chosen = {}
		var to: Vector3 = c + q[1]
		await tp(to.x, to.z + 5.0, to.x, to.z)
		main.building(true, q[0])
		await see(to)
		await step(20)
		if not want(Builder.ghost != null and Builder.ghost.held, "%s %s: held there" % [q[0], q[3]]): continue
		var L: Array = Builder.looks[1]
		var n := L.size()
		want(UiPieces.row_up() and (n == q[2] or q[2] == 0), "%s %s: %d looks: %s" % [q[0], q[3], n, L.map(func(e: Array) -> String: return "%d%s%s" % [e[1], " " + e[2] if e[2] else "", " its other face" if e[3] else ""])])
		var wrong := 0
		var at: int = Builder.looks[0]
		for i in n:
			if not row_true() or Builder.looks[0] != (at + i) % n: wrong += 1
			if i == 1 and main.args.has("out"):
				for j in n + 2: await get_tree().process_frame      # its pictures are made one each frame
				await pic("row_%s_%d" % [q[0], int(q[1].x)])
			await notch(false)
		want(wrong == 0 and Builder.looks[0] == at, "   the wheel goes through all of them, and lit is what he has in hand")
		var said := []
		for i in n:
			var name := Builder.label(Builder.k)
			if not name in said: said.append(name)
			await notch(false)
		said.sort()
		want(said == q[4], "   and over the bar stands %s" % [said])
	for p in Build.parts: if p.k == "stoneT" and Masonry.limed(p.k, p.v):      # what he would take down is called so too
		Builder._eyed = p
		want(Builder.goes().begins_with("Limewashed wall"), "to go: %s" % Builder.goes())
	Builder._eyed = null
	for k: String in Looks.NAME:      # one word or two, and every look of the table is there
		var L := Looks.all(k).map(func(e: Array) -> String: return Looks.name_of(k, e[0] * Looks.PAIRS.get(k, 1)))
		want(Looks.NAME[k].values().all(func(n: String) -> bool: return n in L and n.count(" ") < 2), "%s: %s" % [k, L])
	# loose on the open ground it is the same: the wheel goes through what there is of it, and Alt turns it (Robin, 2026-12-31: "It should be universal")
	await tp(c.x, c.z + 16.0, c.x, c.z + 22.0)
	main.building(true, "stoneT")
	await see(c + Vector3(0, 0, 20.0))
	await step(20)
	var a := Builder.ghost.a
	var at_: int = Builder.looks[0]
	want(UiPieces.row_up(), "loose: the row is there")
	await notch()
	want(absf(angle_difference(a, Builder.ghost.a)) < 0.1 and Builder.looks[0] != at_, "   and the wheel goes through it")
	await notch(true, true)
	want(absf(angle_difference(a, Builder.ghost.a)) > 0.1, "   and Alt and the wheel turn the wall")
	if main.args.has("out"): await pic("row_loose")
	# a piece put in one of the six is lit there for a while, and the game goes on meanwhile
	Builder.fresh_in[1] = Time.get_ticks_msec()
	UI.dirty()
	var t0 := Time.get_ticks_msec()
	for i in 3:
		await step()
		await get_tree().process_frame
	want(Time.get_ticks_msec() - t0 < 200, "a place of the six just filled: three frames in %d ms" % (Time.get_ticks_msec() - t0))
	# what it costs to see which looks there are
	for k: String in ["window", "gate", "stoneW", "wall"]:
		Looks.chosen = {}
		await tp(c.x, c.z + 4.0, c.x, c.z)
		main.building(true, k)
		await see(c + Vector3(0, 1.0, 0))
		await step(6)
		var t := Time.get_ticks_usec()
		for i in 50: Looks.row(Sorts.all(k, 0, -1, Builder.ghost, false), Builder.ghost, main.hero.p)
		say("%s: %.2f ms to see its looks" % [k, (Time.get_ticks_usec() - t) / 50000.0])

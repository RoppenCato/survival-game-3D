extends "res://tests/beams_look.gd"
## What a wall has round it by itself, and walls pushed out and in (dress.gd; Robin, 2026-12-30: "creating buildings with depth"): the rules, and pictures.
##   T=100 L=300 GODOT="--fixed-fps 60 --headless" LIGHT=1 sh tools/run.sh ground=build bot=dress_test only=rules most=80
## only=hands: with the wheel, Ctrl and Shift and the mouse, as he does it; only=cost his=C:/copy.json: what it costs in his own hall.
##   GODOT="--fixed-fps 60" W=1720 H=720 T=110 L=600 sh tools/run.sh ground=build bot=dress_test only=look out=C:/folder most=100

var oks := 0

func ok(yes: bool, what: String) -> void:
	if yes: oks += 1
	say(("ok: " if yes else "!! ") + what)

func play() -> void:
	main.building(false)
	O = Grounds.spot(0.0, 10.0) + Vector3(0, 0.25, 0)
	var only := str(main.args.get("only", "rules,look")).split(",")
	if "rules" in only: await _rules()
	if "look" in only: await _look()
	if "hands" in only: await _hands()
	if "door" in only: await _door()
	if "fuzz" in only: await _fuzz()
	if "show" in only: await _show()
	if "cost" in only: await _cost()
	if "card" in only: await _card()
	say("%d ok" % oks)

func wall_at(x: float, y: float, z: float) -> Build.Piece:
	var at := O + Vector3(x, y, z)
	for p in Build.near(at.x, at.z, 0.5): if p.K.fam == "W" and p.at.distance_to(at) < 0.1: return p
	return null

func names(p: Build.Piece) -> Array:
	return p.lean.more.map(func(q: Array) -> String: return _name(q[0]))

static var _known := {}
func _name(m: Mesh) -> String:
	if _known.is_empty():
		for n in ["footRow0", "footRow1", "footRow2", "footStep", "wallPost", "bayRoof3", "bayRoof6", "bayRim3", "bayRim6", "bayLid3", "bayLid6", "baySill3", "baySill6", "bayKnee3", "bayKnee6", "bayHead"]: _known[Shades.mesh(n)] = n.rstrip("0123456789")
	return "wallPost" if Dress.is_post(m) else _known.get(m, "bayCheek")

## Pushes one out (1) or in (-1), as seen from the middle of the house.
func push(p: Build.Piece, out: int) -> String:
	var side := 1 if (p.inv * (O + Vector3(0, p.y - O.y, 0))).z < 0.0 else -1
	var no := ""
	for i in absi(out):
		no = Build.push(p.d, signi(out) * side)
		if no != "": return no
	return no

func _look() -> void:
	for part: String in ["log", "plank", "loft"]:
		Build.clear()
		call("_" + part)
		if part == "log":
			push(wall_at(4, 0, 0), 2)
			for z: int in [-2, 0]: push(wall_at(-4, 0, z), 1)
			push(wall_at(1, 0, 5), -2)
			push(wall_at(-3, 0, 5), 1)
		elif part == "plank":
			push(wall_at(2, 0, 0), 1)
			push(wall_at(1, 0, 3), 2)
		else:
			for q in Build.parts.duplicate(): if q.K.fam == "W" and q.y > O.y + 1.0 and q.y < O.y + 4.0: push(q, 1)
		for p in Build.parts: p.pop = 1.0
		await step(12)
		var a: Array = {"log": [Vector3(9.5, 1.6, 8.5), Vector3(1, 1.4, 2)], "plank": [Vector3(6.0, 1.5, 7.5), Vector3(0.8, 1.3, 1.5)], "loft": [Vector3(6.5, 1.6, 8.5), Vector3(0, 2.8, 1)]}[part]
		h().place(O + Vector3(40, 0, 0), 0.0)
		await from(part + "_a", O + a[0], O + a[1])
		await from(part + "_b", O + a[0] * Vector3(-1, 1, 1), O + a[1] * Vector3(-1, 1, 1))
		await from(part + "_c", O + a[0] * Vector3(0.62, 1.0, 0.62), O + a[1] * Vector3(1.6, 1, 1.3))
		await from(part + "_in", O + Vector3(-1.4, 1.7, -2.0), O + Vector3(2.0, 1.2, 1.2))

## A house of two floors: the upper one stands out over the lower (the lofts of Telemark).
func _loft() -> void:
	floors("floorP", -2, 2, -3, 3)
	room("logs", -2, 2, -3, 3, {Vector2i(-1, 3): "door", Vector2i(2, 0): "window"})
	floors("floor", -2, 2, -3, 3, W)
	room("wall", -2, 2, -3, 3, {Vector2i(1, 3): "window", Vector2i(2, 0): "window"}, W)
	roof("roof", -2, 2, -3, 3, W * 2)
	for z: int in [-3, 3]: for s: int in [-1, 1]: put("gable", s, W * 2, z, 0.0 if s > 0 else PI)

func _rules() -> void:
	Build.clear()
	_log()
	await step(4)
	var side := wall_at(4, 0, -2)
	ok(Build.parts.all(func(p: Build.Piece) -> bool: return names(p).all(func(n: String) -> bool: return not n.begins_with("foot"))), "no stone lies at the foot of what he builds that he has not laid")
	Dress.by_rule = true      # as the villages' houses are made
	for p in Build.parts: if p.K.fam == "W": Build._dress(p)
	ok(side.K.fam == "W" and names(side).has("footRow"), "by rule a wall on the ground has stones at its foot")
	ok(names(wall_at(1, 0, 5)).has("footStep") and not names(wall_at(1, 0, 5)).has("footRow"), "a door has a flat stone")
	ok(not names(wall_at(1, W, 5)).has("footRow"), "a wall up in the gable has none")
	Dress.by_rule = false
	for p in Build.parts: if p.K.fam == "W": Build._dress(p)
	var n := 0
	for p in Build.parts: n += names(p).count("wallPost")
	ok(n == 6, "a side of five walls has posts at two joints, one of four at its middle: %d in all" % n)
	var p := wall_at(4, 0, 0)
	var was := p.X
	ok(push(p, 2) == "", "a window goes out two steps")
	ok(p.X == was and absf(Dress.out(p)) > 0.59, "it stays on its line")
	var L := names(p)
	ok(L.count("bayCheek") == 2 and L.has("bayLid") and L.has("bayHead") and L.has("baySill"), "cheeks, lid, head and sill close it: %s" % [L])
	ok(not L.has("bayRoof"), "under the eaves it needs no roof of its own")
	ok(p.K.box_half.size() >= 6 and p.bay.high < W - 0.5, "it ends under the thatch: %.2f" % p.bay.high)
	n = 0
	for q in Build.parts: n += names(q).count("wallPost")
	ok(n == 4, "no post at its joints: %d in all" % n)
	ok(Build.parts.all(func(q: Build.Piece) -> bool: return q.h > 0.0), "nothing lost its hold")
	var inside := p.X * Vector3(0, 0, Dress.out(p) * 0.6)
	ok(absf(Build.deck(inside.x, inside.z, p.y + 0.1) - p.y) < 0.05, "he can stand in it")
	var row := Build.save()
	Build.clear()
	Build.load_saved(row)
	await step(2)
	p = wall_at(4, 0, 0)
	ok(absi(p.out) == 2 and names(p).count("bayCheek") == 2, "a save keeps it")
	ok(Build.save() == row, "saved again it is the same")
	# two beside each other
	ok(push(wall_at(4, 0, 2), 2) == "", "its neighbour goes out as well")
	ok(names(wall_at(4, 0, 0)).count("bayCheek") == 1 and names(wall_at(4, 0, 2)).count("bayCheek") == 1, "between two there is no cheek")
	# a door
	ok(push(wall_at(1, 0, 5), 2) != "", "a door does not go so far out that he must stoop")
	push(wall_at(1, 0, 5), -1)
	ok(push(wall_at(1, 0, 5), -2) in ["", "No farther"] and names(wall_at(1, 0, 5)).has("bayLid") and not names(wall_at(1, 0, 5)).has("baySill"), "it goes in, with boards over it")
	# taken and laid
	Build.take(wall_at(4, 0, 2).d)
	await step(2)
	ok(names(wall_at(4, 0, 0)).count("bayCheek") == 2, "the neighbour gone, the cheek is back")
	var stood := Build.parts.size()
	ok(push(wall_at(4, 0, 0), -2) == "" and wall_at(4, 0, 0).out == 0 and names(wall_at(4, 0, 0)) == [], "back on its line it is as it was: %s" % [names(wall_at(4, 0, 0))])
	ok(Build.parts.size() == stood, "and all stands")
	# a gable end, no eaves over it
	push(wall_at(-3, 0, 5), 1)
	ok(names(wall_at(-3, 0, 5)).has("bayRoof") and names(wall_at(-3, 0, 5)).count("bayRim") == 2, "at a gable it has a roof of boards")
	# an upper floor that stands out
	Build.clear()
	_loft()
	await step(2)
	var up := wall_at(2, W, 0)
	ok(push(up, 1) == "" and names(up).count("bayKnee") == 2, "one that stands out in the air is borne by knees")
	for q in Build.parts.duplicate(): if q.K.fam == "W" and q.y > O.y + 1.0 and q.y < O.y + 4.0 and q.out == 0: push(q, 1)
	var posts := 0
	var cheeks := 0
	for q in Build.parts:
		if q.bay == null: continue
		posts += int(q.bay.post_left) + int(q.bay.post_right)
		cheeks += int(q.bay.left) + int(q.bay.right)
	ok(posts == 4 and cheeks == 0, "all round a floor they close at the corners: %d posts, %d cheeks" % [posts, cheeks])
	ok(push(wall_at(1, W, 3), -2) == "" and push(wall_at(2, W, 2), -2) != "", "two are not pushed into each other")
	Build.clear()
	await step(2)
	ok(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME) >= 0, "cleared")

func see(to: Vector3) -> void:
	for i in 12:
		var d := (to - main.cam.global_position).normalized()
		var w := -main.cam.global_basis.z
		main.view.yaw += angle_difference(atan2(w.x, w.z), atan2(d.x, d.z))
		main.view.pitch = clampf(main.view.pitch + asin(w.y) - asin(d.y), -1.2, 1.3)
		await step()
	await step(8)

func notch(up := true, shift := true) -> void:
	if shift: key(KEY_SHIFT)
	for on in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_WHEEL_UP if up else MOUSE_BUTTON_WHEEL_DOWN
		e.pressed = on
		e.shift_pressed = shift
		e.ctrl_pressed = shift
		get_viewport().push_input(e)
	await step(4)
	if shift: key(KEY_SHIFT, false)
	await step(4)

func lay() -> Build.Piece:
	var n := Build.parts.size()
	click()
	await secs(0.35)
	return Build.parts[-1] if Build.parts.size() > n else null

func _hands() -> void:
	Build.clear()
	var c := Grounds.spot(0.0, 26.0)
	for x in 5: for z in 3: Build.place("floor", c.x + x * 2, c.y + 0.2, c.z + z * 2)
	for p in Build.parts: p.pop = 1.0
	var edge := func(x: int) -> Vector3: return Vector3(c.x + x * 2, c.y + 0.2, c.z - 0.98)
	# he stands on the floor and looks at its far edge: away from him is out of the house
	await tp(c.x + 2, c.z + 3.0, c.x + 2, c.z)
	main.building(true, "window")
	await see(edge.call(1))
	ok(Builder.ghost.held and Builder.ghost.out == 0, "a window held by the floor's edge")
	await notch()
	await notch()
	ok(Builder.out == 2 and Builder.ghost.held and Builder.state == "good", "two notches with Ctrl and Shift push it out, and it keeps its place: %s %s" % [Builder.out, Builder.why])
	if main.args.has("out"): await pic("hand_out")
	var p := await lay()
	ok(p != null and absf(p.face().origin.z - (c.z - 1.0 - 0.6)) < 0.02, "laid, it stands out 60 cm")
	ok(Builder.out == 0, "the next stands on its line again")
	await tp(c.x + 4, c.z + 3.0, c.x + 4, c.z)
	await see(edge.call(2))
	var q := await lay()
	ok(q != null and q.out == 0, "and does")
	# one that stands, with a post in his hand
	main.building(true, "post")
	await see(Vector3(c.x + 4, c.y + 0.9, c.z - 1.0))
	await notch()
	ok(q.out != 0 and absf(q.face().origin.z - (c.z - 1.3)) < 0.02, "one that stands is pushed too, with something else in his hand")
	if main.args.has("out"): await pic("hand_two")
	tap(KEY_Z)
	await secs(0.4)
	ok(q.out == 0 and Build.of(q.d) == q, "Z takes that back")
	tap(KEY_Z)
	await secs(0.4)
	ok(Build.of(q.d) == null and Build.of(p.d) == p, "and again the wall itself")
	# V takes it as it is
	await see(p.face() * Vector3(0.75, 0.9, 0))
	tap(KEY_V)
	await step(4)
	ok(Builder.k == "window" and Builder.out == 2, "V takes it as far out as it is")
	tap(KEY_R)
	await step(4)
	ok(Builder.out == 0, "R lets it be")
	main.building(false)
	# he walks into it
	await go(c.x + 2, c.z - 1.1, 0.25, 3.0)
	ok(h().p.z < c.z - 0.9 and h().p.z > c.z - 1.6 and absf(h().p.y - (c.y + 0.2)) < 0.12, "he walks into the bay and no farther: %.2f, %.2f up" % [h().p.z - c.z, h().p.y - c.y])
	if main.args.has("out"):
		await pic("hand_in")
		await tp(c.x + 4.5, c.z - 5.5, c.x + 2, c.z)
		await pic("hand_from")

## A lamp goes along with its wall; he goes in and out by a door set back, and by one set out.
func _door() -> void:
	for way: int in [-1, 1]:
		Build.clear()
		_plank()
		await step(4)
		var d := wall_at(-1, 0, 3)
		var w := wall_at(-2, 0, 0)
		var side := 1.0 if (w.inv * O).z > 0.0 else -1.0
		var on := w.X * Vector3(0, 1.7, side * 0.1)
		var lamp := Build.place("copperLamp", on.x, on.y, on.z, w.a + (0.0 if side > 0.0 else PI))
		ok(lamp != null, "a lamp hangs on a wall")
		var no := [push(w, way), push(d, way)]
		ok(no == ["", ""], "that wall and the door go %s %s" % ["out" if way > 0 else "in", no])
		var l: Array = Build.parts.filter(func(q: Build.Piece) -> bool: return q.k == "copperLamp")
		ok(l.size() == 1 and absf((w.inv * l[0].at).z - side * 0.1 - Dress.out(w)) < 0.01, "the lamp has gone with it")
		await secs(1.0)
		ok(Build.parts.any(func(q: Build.Piece) -> bool: return q.k == "copperLamp"), "and hangs there still")
		await tp(O.x - 1.0, O.z + 6.0, O.x - 1.0, O.z)
		Build.swing(d.d)
		await secs(1.0)
		await go(O.x - 1.0, O.z + 1.0, 0.3, 5.0)
		ok(h().p.z < O.z + 1.6, "he goes in by the door: %.2f" % (h().p.z - O.z))
		await go(O.x - 1.0, O.z + 6.0, 0.3, 5.0)
		ok(h().p.z > O.z + 5.0, "and out again: %.2f" % (h().p.z - O.z))
		if main.args.has("out"):
			await tp(O.x - 3.5, O.z + 6.5, O.x, O.z + 1.0)
			await pic("door%d" % way)
		await tp(O.x - 1.0, O.z + 6.0, O.x - 1.0, O.z)
		Build.swing(d.d)
		await secs(1.0)
		key(KEY_W)
		await secs(2.0)
		key(KEY_W, false)
		ok(h().p.z > O.z + 2.6, "shut, it stops him: %.2f" % (h().p.z - O.z))

## Pushed, taken and laid at random: what stands is afterwards drawn and closed as it is when the same is read from a save.
func _fuzz() -> void:
	var dice := RandomNumberGenerator.new()
	for part: String in ["log", "two", "loft", "low"]:
		dice.seed = hash(part) + int(main.args.get("seed", "0"))
		Build.clear()
		call("_" + part)
		var gone: Array = []
		var did := {"pushed": 0, "refused": 0, "taken": 0, "laid": 0}
		for i in 300:
			var W := Build.parts.filter(func(q: Build.Piece) -> bool: return Dress.can(q.k))
			var r := dice.randf()
			if r < 0.6 and W:
				var p: Build.Piece = W[dice.randi() % W.size()]
				did["pushed" if Build.push(p.d, 1 if dice.randf() < 0.5 else -1) == "" else "refused"] += 1
			elif r < 0.8 and Build.parts.size() > 30:
				var p: Build.Piece = Build.parts[dice.randi() % Build.parts.size()]
				gone.append(Build.row(p))
				Build._drop(p)
				did.taken += 1
			elif gone:
				var q := Build._read(gone.pop_at(dice.randi() % gone.size()))
				if q.out and Dress.why(q, Build.near(q.x, q.z, 3.6)) != "": q.out = 0
				q.h = 60.0
				Build._put(q)
				did.laid += 1
			if i % 40 == 0: await step()
		var A := _all_of()
		var rows := Build.save()
		Build.clear()
		Build.load_saved(rows)
		var B := _all_of()
		var bad := 0
		for k: String in A:
			if A[k] == B.get(k, ""): continue
			bad += 1
			if bad <= 4: say("   %s\n     stood %s\n     read  %s" % [k, A[k], B.get(k, "nothing")])
		ok(bad == 0 and A.size() == B.size(), "%s, %s: %d pieces, %d not the same when read" % [part, did, A.size(), bad])

func _all_of() -> Dictionary:
	var o := {}
	for p in Build.parts:
		var L: Array = p.lean.more.map(func(q: Array) -> String: return "%s %s" % [_name(q[0]), (q[1] as Transform3D).origin.snapped(Vector3.ONE * 0.01)])
		L.sort()
		o["%s %d %d %d %d" % [p.k, roundi((p.x - O.x) * 50), roundi((p.y - O.y) * 50), roundi((p.z - O.z) * 50), roundi(p.a * 100)]] = "%s %s %s %d %s" % [p.bay.key() if p.bay != null else "-", p.ends, p.eaves, p.trim.size(), L]
	return o

func _cost() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(str(main.args.his)))
	var rows: Array = Yard.rows_here(d.built)
	for go_ in 3:
		var t := Time.get_ticks_usec()
		Build.load_saved(rows)
		say("%d pieces stand after %.0f ms" % [Build.parts.size(), (Time.get_ticks_usec() - t) / 1000.0])
	var trims := 0
	for p in Build.parts: trims += p.trim.size()
	say("%d shapes besides" % trims)
	var worst := 0.0
	var all := 0.0
	var n := 0
	for p: Build.Piece in Build.parts.duplicate():
		if p.K.fam != "W" or n >= 30: continue
		n += 1
		var row := Build.row(p)
		var t := Time.get_ticks_usec()
		Build._drop(p)
		var q := Build._read(row)
		q.h = 60.0
		Build._put(q)
		var ms := (Time.get_ticks_usec() - t) / 1000.0
		worst = maxf(worst, ms)
		all += ms
		await step()
	say("a wall taken and laid again: %.1f ms, the worst %.1f" % [all / n, worst])
	var T := {}
	for w: Build.Piece in Build.parts:
		if w.K.fam != "W": continue
		var R := Build.near(w.x, w.z, 3.6)
		for what: String in ["there", "eaves", "dress", "row", "spread", "covered", "under", "posts", "foot", "ends", "snap", "solid", "draw", "round", "which", "slot", "touch", "drop", "read", "put"]:
			var t := Time.get_ticks_usec()
			match what:
				"there": Build._round_there(w)
				"eaves": for q in R: if Eaves.knows(q.K): Build._eaves(q)
				"dress": for q in R: if q.K.fam == "W": Build._dress(q)
				"row": for s: float in [-1.0, 1.0]: Dress.row(w, s)
				"spread": Build._spread(w)
				"covered": Dress.outside(w, R)
				"under": Dress.under_eaves(w, 1.0, R)
				"posts": Dress._posts(Eaves.Look.new(), w, R)
				"foot": Dress._foot(Eaves.Look.new(), w, null, R)
				"ends": Build._ends(w)
				"snap":
					Snap.remove(w)
					Snap.add(w)
				"solid":
					Build._unsolid(w)
					Build._solid(w)
				"draw":
					Build._undraw(w)
					Build._draw(w)
				"round": Build._round(w)
				"slot": Build._slot(w)
				"touch": for q in R: Build.touches(w, q)
				"drop": Build._drop(w)
				"read":
					var row := Build.row(w)
					w = Build._read(row)
					w.h = 60.0
				"put": Build._put(w)
			T[what] = T.get(what, 0.0) + (Time.get_ticks_usec() - t) / 1000.0
		T["n"] = T.get("n", 0) + 1
		T["near"] = T.get("near", 0) + R.size()
		T["walls"] = T.get("walls", 0) + R.filter(func(q: Build.Piece) -> bool: return q.K.fam == "W").size()
	for k in T: say("  %s %.2f" % [k, T[k] / T.n])

## What the card pays for all that is drawn beside the pieces themselves, with it and without it in turns: his=C:/copy.json, no --fixed-fps.
func _card() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(str(main.args.his)))
	Build.load_saved(Yard.rows_here(d.built))
	for p in Build.parts: p.pop = 1.0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var id := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(id, true)
	var at := Vector3(Grounds.at.x, Grounds.spot(0, 0).y, Grounds.at.y)
	var mid := at + Vector3(-1.7, 0, 25.6)
	await tp(mid.x + 7.0, mid.z - 12.0, mid.x, mid.z)
	var S := [[0.0, 0, 0.0], [0.0, 0, 0.0]]
	var t := 0
	var last := Time.get_ticks_usec()
	for turn in 12:
		var on := turn % 2
		for p in Build.parts: for r in p.trim: RenderingServer.instance_set_visible(r, on == 1)
		for i in 60:
			await get_tree().process_frame
			main.step(1.0 / 90.0)
			var now := Time.get_ticks_usec()
			if i >= 12:
				S[on][0] += RenderingServer.viewport_get_measured_render_time_gpu(id)
				S[on][1] += 1
				S[on][2] += (now - last) / 1000.0
			last = now
			t += 1
	var n := 0
	for p in Build.parts: n += p.trim.size()
	for on in 2: say("%s: the card %.2f ms, a frame %.1f ms" % ["with %d shapes besides" % n if on else "without", S[on][0] / S[on][1], S[on][2] / S[on][1]])

## One house with a little of everything, as a sensible builder would have it.
func _show() -> void:
	Build.clear()
	floors("floorP", -4, 4, -5, 5)
	room("logs", -4, 4, -5, 5, {Vector2i(-1, 5): "door", Vector2i(-3, 5): "window", Vector2i(3, 5): "window", Vector2i(4, 2): "window", Vector2i(4, -2): "window"})
	roof("roof", -4, 4, -5, 5, W)
	for z: int in [-5, 5]: for x: int in [-3, 3]: put("gable", x, W, z, 0.0 if x > 0 else PI)
	for z: int in [-5, 5]: for x: int in [-1, 1]: put("wall", x, W, z)
	for z: int in [-5, 5]: for x: int in [-1, 1]: put("gable", x, W * 2 - 0.8, z, 0.0 if x > 0 else PI)
	timbers(-4, 4, -5, 5)
	push(wall_at(4, 0, 2), 2)
	push(wall_at(3, 0, 5), 1)
	push(wall_at(-1, 0, 5), -1)
	var d := wall_at(-1, 0, 5)
	var side := 1.0 if (d.inv * (O + Vector3(-1, 0, 20))).z > 0.0 else -1.0
	Build.place("hood", d.x, d.y, d.z, d.a + (0.0 if side > 0.0 else PI), 0, null, 2)
	for z: int in [-1, -3, -5]: Build.place("prop", O.x + 4.0, O.y, O.z + z, H, 0, null, 0)
	Build.place("hung", O.x + 1.0, O.y + 1.6, O.z + 5.0, 0.0, 0, null, 0)
	Build.place("hung", O.x + 4.0, O.y + 1.6, O.z + 0.0, H, 0, null, 2)
	for p in Build.parts: p.pop = 1.0
	await step(12)
	say("%d pieces: %s" % [Build.parts.size(), Build.parts.filter(func(q: Build.Piece) -> bool: return q.K.fam == "N").map(func(q: Build.Piece) -> String: return q.k)])
	h().place(O + Vector3(5.4, 0, 8.6), -2.6)
	await from("show_a", O + Vector3(10.0, 1.9, 11.5), O + Vector3(1.2, 2.5, 2.0))
	await from("show_b", O + Vector3(1.0, 1.9, 15.0), O + Vector3(0.6, 2.7, 4.0))
	await from("show_c", O + Vector3(12.0, 1.7, 3.5), O + Vector3(3.0, 2.0, -0.6))

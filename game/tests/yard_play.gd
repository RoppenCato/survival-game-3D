extends Bot
## Building with the mouse and the keys on the building ground:   T=170 sh tools/run.sh ground=build bot=yard_play out=C:/folder [only=rocks | high | points | back]
## rocks: a piece aimed at a rock, a stump or a table is set on it, and none stands in it, though a corner may go in; high: Ctrl and the wheel, for every kind; points: Q and its points; back: what is undone;
## still: the ghost keeps its place while his eye trembles or passes slowly over what stands, and what a look costs; thing: a chest on a table, in a chest, in a wall.

func play() -> void:
	var only: String = main.args.get("only", "")
	for part in ["rocks", "high", "points", "back", "still", "thing"]:
		if only != "" and only != part: continue
		say("== " + part)
		Build.clear()
		Builder._deeds = []
		if not main.hands.build: main.building(true, "floor")
		await call("_" + part)
		await step(4)

func at(x: float, z: float) -> Vector3: return Grounds.spot(x, z)

## The eye is brought to look straight at a point.
func see(to: Vector3) -> void:
	for i in 40:
		await step()
		var c: Vector3 = main.cam.global_position
		var d: Vector3 = -main.cam.global_basis.z
		var w := (to - c).normalized()
		var dy := wrapf(atan2(w.x, w.z) - atan2(d.x, d.z), -PI, PI)
		var dp := asin(w.y) - asin(d.y)
		main.view.yaw += dy * 0.8
		main.view.pitch = clampf(main.view.pitch - dp * 0.8, -1.05, 1.45)
		if absf(dy) < 0.003 and absf(dp) < 0.003: break
	await step(3)

func told() -> String:
	var g := Builder.ghost
	return "%s at %s turned %.2f held %s %s: %s" % [g.k, (g.at() - Vector3(Grounds.at.x, 0, Grounds.at.y)).snapped(Vector3.ONE * 0.01), g.a, g.held, Builder.state, Builder.why] if g else "nothing"

func wheel(n: int, ctrl := false) -> void:
	for i in absi(n):
		for on in [true, false]:
			var e := InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_WHEEL_UP if n > 0 else MOUSE_BUTTON_WHEEL_DOWN
			e.pressed = on
			e.ctrl_pressed = ctrl
			e.position = Vector2(main.get_viewport().get_visible_rect().size) / 2.0
			Input.parse_input_event(e)
			Input.flush_buffered_events()
		await step(4)
	await step(2)

func lay(k: String, to: Vector3) -> Build.Piece:
	if k != Builder.k: Builder.choose(k)
	await see(to)
	var n := Build.parts.size()
	click()
	await step(8)
	return Build.parts[-1] if Build.parts.size() > n else null

## How much of a piece is in rock, and how far its lowest point hangs over what is under it.
func inside(g: Snap.Ghost) -> Array:
	var p := Build.make(g.k, g.x, g.y, g.z, g.a, g.cut)
	var P := Bed._points(p.K)
	var n := 0
	for q in P:
		var w := p.X * q
		if w.y < Bed.top(w.x, w.z) - Bed.POKES: n += 1
	var over := 1e9
	for q in P: over = minf(over, (p.X * q).y - Build.bed_at((p.X * q).x, (p.X * q).z))
	return [float(n) / P.size(), over]

func _rocks() -> void:
	for s: Array in Yard.STONES + [["the pine", Yard.TREES[3][1], Yard.TREES[3][2]]]:
		var c := at(s[1], s[2])
		var top := Bed.top(c.x, c.z)
		var high := maxf(c.y, top)
		await tp(c.x + 0.5, c.z + 5.5, c.x, c.z)
		var line := ""
		for k: String in ["floor", "wall", "post", "chest", "hearth", "fence", "found", "floorP"]:
			Builder.choose(k)
			await see(Vector3(c.x, high - 0.05, c.z))
			var g := Builder.ghost
			var q := inside(g)
			line += "  %s %s y%+.2f in%.2f over%+.2f%s" % [k, Builder.state, g.y - high, q[0], q[1], " BLOCK " + (g.block.name if g.block is Bed.Lump else g.block.k) if g.block else ""]
			if Builder.state == "good" and q[0] > 0.45: say("!! %s stands in %s: %.2f" % [k, s[0], q[0]])
		say("%s r %.1f high %.2f:%s" % [s[0], Bed.bodies(c.x, c.z)[0].r if Bed.bodies(c.x, c.z) else 0.0, high - c.y, line])
	# seen: a floor on the big rock, a wall half in it, a chest on a stump
	var big := at(-40.0, -32.0)
	await tp(big.x + 1.0, big.z + 8.0, big.x, big.z)
	Builder.choose("floor")
	await see(Vector3(big.x, Bed.top(big.x, big.z), big.z))
	await pic("rock_floor")
	Builder.choose("wall")
	await see(Vector3(big.x + 1.0, big.y + 0.1, big.z + 4.0))
	await pic("rock_wall")
	Builder.choose("floor")
	await see(Vector3(big.x + 1.0, big.y + 0.05, big.z + 3.6))
	say("beside the big rock: " + told())
	await pic("rock_beside")
	# pressed down into it with the wheel: it will not, and what is in the way shows
	await see(Vector3(big.x, Bed.top(big.x, big.z), big.z))
	await wheel(-6, true)
	want(Builder.state == "bad" and Builder.ghost.block is Bed.Lump, "a floor lowered into the rock will not stand: " + told())
	await pic("rock_in")
	click()
	await step(4)
	want(Build.parts.is_empty(), "and pressing does not lay it")
	tap(KEY_R)
	# raised so high that nothing holds it
	var c := at(10.0, 10.0)
	await tp(c.x, c.z + 6.0, c.x, c.z)
	Builder.choose("wall")
	await see(c)
	await wheel(12, true)
	want(Builder.state == "bad", "a wall in the air will not stand: " + told())
	await pic("hangs")
	# he builds on a rock, and the rock is broken: what it alone bore comes down
	tap(KEY_R)
	var s: Array = Yard.STONES[2]
	c = at(s[1], s[2])
	await tp(c.x, c.z + 6.0, c.x, c.z)
	var f := await lay("floor", Vector3(c.x, Bed.top(c.x, c.z), c.z))
	if want(f != null and not f.rock.is_empty(), "a floor on the boulder: " + told()):
		Things.hide(f.rock)
		await secs(4.0)
		want(Build.of(f) == null, "the boulder broken, and the floor comes down")
		Things.hide([s[0], int(f.rock[1])], false)

## Every kind goes up and down with Ctrl and the wheel; a floor keeps its height for the next, the others find their own again.
func _high() -> void:
	var c := at(10.0, 10.0)
	await tp(c.x, c.z + 6.0, c.x, c.z)
	for k: String in Build.LIST:
		if k in ["slip"] or Skirts.knows(k) or Faces.knows(k) or not Builder.may(k): continue
		Build.clear()
		Builder.choose(k)
		await see(c)
		var g := Builder.ghost
		if g == null:
			say("!! no ghost of " + k)
			continue
		var y := g.y
		await wheel(3, true)
		var up := Builder.ghost.y - y
		var told_up := Builder.label(k)
		await wheel(-6, true)
		var down := Builder.ghost.y - y
		var level := Snap.levels(Build.KIND[k])
		if not (up > 0.28 and up < 0.62): say("!! %s: three notches up are %.2f m" % [k, up])
		if not (down < -0.05): say("!! %s: and six down %.2f" % [k, down])
		if not told_up.contains(" m up"): say("!! %s: the belt says %s" % [k, told_up])
		tap(KEY_R)
		await step(3)
		if absf(Builder.ghost.y - y) > 0.01: say("!! %s: R does not bring it back: %.2f" % [k, Builder.ghost.y - y])
		if k in ["floor", "wall", "roof", "chest", "stoneW"]: say("%s: up %.2f, down %.2f, %s, level %s" % [k, up, down, told_up, level])
	# a floor higher, and the next one level with it
	Builder.choose("floorP")
	await see(c)
	await wheel(8, true)
	var a := await lay("floorP", c)
	var b: Build.Piece = await lay("floorP", c + Vector3(2.0, a.y - c.y if a else 0.0, 0.0))
	want(a != null and b != null and absf(a.y - b.y) < 0.02, "the next floor lies level with the first (%s)" % told())
	await pic("high")
	# a wall raised, laid, and the next on the ground again
	Build.clear()
	Builder.choose("half")
	await see(c)
	await wheel(2, true)
	a = await lay("half", c)
	want(a != null and Snap.lift == 0.0, "a wall a little higher; the next finds its own height")

## Q: the points of the piece in his hand.
func _points() -> void:
	var c := at(10.0, 10.0)
	await tp(c.x, c.z + 6.0, c.x, c.z)
	var f := await lay("floor", c)
	if not want(f != null, "a floor to begin with: " + told()): return
	Builder.choose("wall")
	await see(f.X * Vector3(0, 0.0, -1))
	var g := Builder.ghost
	want(g.held and Points.pick < 0, "of itself the wall goes to the edge: " + told())
	var p: Vector3 = h().p
	tap(KEY_Q)
	await step(4)
	want(Points.pick >= 0 and Builder.ghost.at().distance_to(g.at()) < 0.03, "Q takes it by hand, and it stays where it is: point %d, %s" % [Points.pick, told()])
	want(h().p.distance_to(p) < 0.05, "Q leaves him where he is while he builds")
	await pic("points_first")
	var had := {}
	var words := []
	for i in Points.of(Build.KIND.wall).size():
		had[Points.pick] = 1
		words.append(Builder.label("wall").get_slice("by its ", 1))
		tap(KEY_Q)
		await step(3)
	want(had.size() == 8, "Q goes through all eight: %s" % [words])
	Input.parse_input_event(_shift(true))
	var was := Points.pick
	key(KEY_SHIFT)
	var e := InputEventKey.new()
	e.physical_keycode = KEY_Q
	e.shift_pressed = true
	e.pressed = true
	Input.parse_input_event(e)
	Input.flush_buffered_events()
	await step(2)
	key(KEY_SHIFT, false)
	Input.parse_input_event(_shift(false))
	want(Points.pick == posmod(was - 1, 8), "Shift and Q go back: %d from %d" % [Points.pick, was])
	# every kind and every point of it can be brought to a corner of the floor
	var corner := f.X * Vector3(1, 0, -1)
	for k: String in Build.LIST:
		if k == "slip" or k in Build.HUNG or Faces.knows(k) or Decor.has(k) or not Builder.may(k): continue      # decorations have no points: they lie where he looks
		Builder.choose(k)
		await see(corner)
		tap(KEY_Q)
		await step(2)
		var n := Points.of(Build.KIND[k]).size()
		var miss := 0
		for i in n:
			var X := Transform3D(Basis(Vector3.UP, Builder.ghost.a), Builder.ghost.at())
			if (X * Points.of(Build.KIND[k])[Points.pick]).distance_to(corner) > 0.03: miss += 1
			tap(KEY_Q)
			await step(2)
		if miss: say("!! %s: %d of its %d points do not go to the corner he looks at: %s" % [k, miss, n, told()])
	Builder.choose("beam")
	await see(corner)
	tap(KEY_Q)
	await step(2)
	wheel(1)
	await step(4)
	await pic("points_beam")
	Builder.choose("roof")
	await see(corner)
	tap(KEY_Q)
	await step(6)
	await pic("points_roof")
	tap(KEY_R)
	await step(3)
	want(Points.pick < 0, "R, and it finds its place by itself again")

func _shift(on: bool) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = KEY_SHIFT
	e.pressed = on
	return e

func rows() -> Array: return Build.save().map(func(q: Array) -> String: return str(q)).duplicate()

func same(a: Array, b: Array) -> bool:
	a.sort()
	b.sort()
	return a == b

## Z and what it brings back.
func _back() -> void:
	var c := at(10.0, 10.0)
	await tp(c.x - 6.0, c.z + 9.0, c.x, c.z)
	for q: Array in House.small(c.x, c.z): Build.place(q[0], q[1], q[2], q[3], q[4])
	await step(4)
	var whole := rows()
	var post: Build.Piece = null
	for p in Build.parts: if p.K.fam == "W" and (post == null or p.t.size() > post.t.size()): post = p
	var walls := Build.parts.filter(func(p: Build.Piece) -> bool: return p.K.fam == "W" or p.k == "post")
	for p: Build.Piece in walls: if Build.of(p) != null: Builder.take_away(p)
	var n := Build.parts.size()
	await step(3)
	want(n < whole.size() - walls.size(), "the walls away, and the roof comes down: %d of %d stand" % [n, whole.size()])
	for i in walls.size(): Builder.undo()
	await step(3)
	want(same(rows(), whole), "Z brings all of it back, what is still falling too: %d of %d" % [Build.parts.size(), whole.size()])
	for p: Build.Piece in walls.slice(0, 0): pass
	walls = Build.parts.filter(func(p: Build.Piece) -> bool: return p.K.fam == "W")
	for p: Build.Piece in walls: if Build.of(p) != null: Builder.take_away(p)
	await secs(6.0)
	for i in walls.size(): Builder.undo()
	await step(3)
	want(same(rows(), whole), "and what has come down and broken: %d of %d" % [Build.parts.size(), whole.size()])
	Builder.wipe()
	want(Build.parts.is_empty(), "all of it away at once")
	Builder.undo()
	want(same(rows(), whole), "and back at once")
	var f := await lay("floor", at(3.0, 16.0))
	n = Build.parts.size()
	if want(f != null, "one more: " + told()):
		tap(KEY_Z)
		await step(2)
		want(Build.parts.size() == n - 1 and Build.of(f) == null, "Z takes what he laid last")
	await pic("back")

## His eye goes slowly over a house and a rock: the ghost goes on, and never back and forth.
func _still() -> void:
	var c := at(10.0, 10.0)
	for q: Array in House.small(c.x, c.z).slice(0, 18): Build.place(q[0], q[1], q[2], q[3], q[4])
	var big := at(-40.0, -32.0)
	for q: Array in [["house", c, 8.0, ["floor", "wall", "roof", "post", "beam", "gable", "stair", "fence", "chest"]], ["rock", big, 9.0, ["floor", "wall", "chest", "post", "floorP"]]]:
		for k: String in q[3]:
			await tp(q[1].x + 1.0, q[1].z + q[2], q[1].x, q[1].z)
			Builder.choose(k)
			await see(q[1] + Vector3(-3.5, 1.2, 0))
			var L: Array[Vector3] = []
			var worst := 0
			var sum := 0
			for i in 240:
				main.view.yaw -= 0.0032
				main.view.pitch += 0.0009 * sin(i * 1.7)      # and trembles a little
				await step()
				if Builder.ghost: L.append(Builder.ghost.at())
				var t0 := Time.get_ticks_usec()
				Snap._last = []
				Builder.aim(1.0 / 60.0)
				var t := Time.get_ticks_usec() - t0
				worst = maxi(worst, t)
				sum += t
			var back := 0
			var leaps := 0
			for i in range(1, L.size() - 1):
				if L[i].distance_to(L[i - 1]) < 0.2: continue
				leaps += 1
				for j in range(i + 1, mini(i + 16, L.size())):
					if L[j].distance_to(L[i - 1]) < 0.03:
						back += 1
						break
			say("%s over the %s: %d leaps, %d of them back again; a look %.1f ms, at most %.1f" % [k, q[0], leaps, back, sum / 240000.0, worst / 1000.0])
			if back > 2: say("!! the ghost of %s flutters" % k)

## Things and what they may stand on, and in.
func _thing() -> void:
	var c := at(10.0, 10.0)
	await tp(c.x, c.z + 4.0, c.x, c.z)
	var t := await lay("table", c)
	if not want(t != null, "a table: " + told()): return
	var top := t.y + Build.top_of(t)
	Builder.choose("chest")
	await see(Vector3(t.x, top, t.z))
	want(Builder.state == "good" and absf(Builder.ghost.y - top) < 0.03, "a chest goes on the table: " + told())
	await pic("on_table")
	click()
	await step(8)
	want(Build.parts.size() == 2 and Build.parts[1].h > 0.0, "and stands there")
	await see(t.at + Vector3(0.9, 0.0, 0.2))
	say("beside it: " + told())
	Builder.take_away(t)
	await secs(3.0)
	want(Build.parts.is_empty(), "the table away, and the chest comes down: %d" % Build.parts.size())
	Builder.undo()
	want(Build.parts.size() == 2, "and both back with Z: %d" % Build.parts.size())
	Build.clear()
	var a := await lay("chest", c)
	await see(a.at + Vector3(0.15, 0.0, 0.0))
	say("a chest in a chest: " + told())
	Builder.choose("bed")
	await see(a.at + Vector3(0.5, 0.0, 0.1))
	want(Builder.state == "bad" and Builder.ghost.block is Build.Piece, "a bed does not go in a chest: " + told())
	await pic("in_chest")
	Build.clear()
	var w := await lay("wall", c)
	for k: String in ["chest", "bed", "table", "barrel"]:
		Builder.choose(k)
		for turned in [false, true]:
			if turned: await wheel(1)
			for off: float in [0.0, 0.3]:
				await see(w.X * Vector3(0.0, 0.05, off))
				var g := Builder.ghost
				var p := Build.make(g.k, g.x, g.y, g.z, g.a)
				var n := 0
				var P := Bed._points(p.K)
				for q in P: if Build.dist(w, p.X * q) < -0.02: n += 1
				if Builder.state == "good" and n > P.size() * 0.12: say("!! %s stands %.0f%% in the wall: %s" % [k, 100.0 * n / P.size(), told()])
	# a tree in the midst of a wall
	var pine := at(Yard.TREES[2][1], Yard.TREES[2][2])
	await tp(pine.x + 0.5, pine.z + 6.0, pine.x, pine.z)
	Builder.choose("wall")
	await see(pine + Vector3(0, 0.4, 0))
	say("at the pine: " + told())
	await pic("at_pine")
	Builder.choose("beam")
	await see(at(20.0, 20.0) + Vector3(0, 6.0, 0))
	await tp(at(10.0, 26.0).x, at(10.0, 26.0).z)
	Build.clear()
	a = await lay("post", at(10.0, 20.0))
	Builder.choose("floor")
	await see(a.X * Vector3(-5.0, 5.0, 0.0))
	say("far off in the air: " + told())
	await pic("in_the_air")

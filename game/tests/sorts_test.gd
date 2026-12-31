extends Bot
## One tile for all that is the same thing in another make or size, and one meaning for the wheel with every piece (sorts.gd; Robin, 2026-12-31): alone which of its sort it is, Shift its size (of a wall how deep it stands, and its size with Ctrl as well), Ctrl its height, Alt its turn,
## Ctrl and Shift a wall out or in; for the ground's brush which ground, and Ctrl how wide; and the free mode, X.
##   T=200 L=900 LIGHT=1 GODOT="--fixed-fps 60 --headless" sh tools/run.sh ground=build bot=sorts_test most=180 [part=table,wheel,size,brush,six,push,free,keys]
##   part=look out=C:/folder: pictures of the board, and of each tile in hand; part=small: every size of every piece laid beside each other

const PART := ["table", "wheel", "size", "brush", "six", "push", "free", "keys", "row"]

func see(to: Vector3) -> void:
	for i in 12:
		var d := (to - main.cam.global_position).normalized()
		var w := -main.cam.global_basis.z
		main.view.yaw += angle_difference(atan2(w.x, w.z), atan2(d.x, d.z))
		main.view.pitch = clampf(main.view.pitch + asin(w.y) - asin(d.y), -1.2, 1.3)
		await step()
	await step(8)

## by notches: over nought is toward him, as the hand turns it down.
func wheel(by: int, ctrl := false, alt := false, shift := false) -> void:
	for i in absi(by):
		for on in [true, false]:
			var e := InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_WHEEL_DOWN if by > 0 else MOUSE_BUTTON_WHEEL_UP
			e.pressed = on
			e.ctrl_pressed = ctrl
			e.alt_pressed = alt
			e.shift_pressed = shift
			get_viewport().push_input(e, true)
		await step(3)

func lay() -> Build.Piece:
	var n := Build.parts.size()
	click()
	await secs(0.35)
	return Build.parts[-1] if Build.parts.size() > n else null

func told() -> String:
	var g := Builder.ghost
	return "%s, %s %s%s" % [Builder.label(Builder.k), Builder.state, Builder.why, " held %.0f at %s" % [g.h, (g.at() - Vector3(Grounds.at.x, 0, Grounds.at.y)).snapped(Vector3.ONE * 0.01)] if g else ""]

func eyed() -> String:
	var s := Builder.sight
	return "%s, %s" % [(Vector3(s.x, s.y, s.z) - Vector3(Grounds.at.x, 0, Grounds.at.y)).snapped(Vector3.ONE * 0.01) if not s.air else "the air", s.p.k if s.p else "nothing of his"]

## A floor of boards five by three at c, and he before its far edge.
func ground(c: Vector3) -> void:
	Build.clear()
	Looks.chosen = {}
	for x in 5: for z in 3: Build.place("floor", c.x + x * 2, c.y + 0.2, c.z + z * 2)
	for p in Build.parts: p.pop = 1.0

func play() -> void:
	var c := Grounds.spot(0.0, 26.0)
	for q: String in str(main.args.get("part", ",".join(PART))).split(","):
		Builder.freely = false
		if q == "small": main.building(false)
		await call("_" + q, c)
		main.building(false)

# ---------------------------------------------------------------- the table

func _table(_c: Vector3) -> void:
	var on := []
	for g: Array in Builder.GROUPS: for t: String in g[1]:
		want(not t in on, "%s is on the board once" % t) if t in on else null
		on.append(t)
	say("%d tiles on the board" % on.size())
	want(on.size() <= 45, "no more than forty-five")
	for t: String in Sorts.TILES: want(t in on, "the tile %s is on the board" % t) if not t in on else null
	var lost := []
	for k: String in Build.LIST:
		if k in ["claim2", "claim3", "rakeL"]: continue      # (what a stone becomes, and what a roof makes of a beam)
		if not Sorts.tile_of(k) in on: lost.append(k)
	want(lost.is_empty(), "every piece there is has its tile: %s" % [lost])
	var bad := []
	for t: String in Sorts.TILES: for k: String in Sorts.TILES[t].of: if not Build.KIND.has(k) and not Builder.is_brush(k) or Sorts.tile_of(k) != t: bad.append(k)
	for t: String in Sorts.SIZES: for s: Array in Sorts.SIZES[t]: for e: Array in s[2]: if not Build.KIND.has(e[0]): bad.append(e[0])
	want(bad.is_empty(), "every name in the tables is a piece: %s" % [bad])

# ---------------------------------------------------------------- the wheel

func _wheel(c: Vector3) -> void:
	ground(c)
	await tp(c.x + 4, c.z + 4.6, c.x + 4, c.z)
	for g: Array in Builder.GROUPS: for t: String in g[1]:
		if Decor.has(t) or Builder.is_brush(t) or t == "slip": continue
		main.building(true, t)
		await see(Vector3(c.x + 4, c.y + 0.2, c.z - 0.9 if Build.KIND[t].thing == "" else c.z + 0.6))
		if not want(Builder.ghost != null, "%s: in hand" % t): continue
		var L: Array = Builder.looks[1]
		var kinds := []
		var names := []
		var at: int = Builder.looks[0]
		var wrong := 0
		var from := Builder.ghost.a
		for i in L.size():
			if not Builder.k in kinds: kinds.append(Builder.k)
			names.append(Builder.label(Builder.k))
			if Builder.looks[0] != (at + i) % L.size() or not Builder._in_hand(Builder.looks[1][Builder.looks[0]][0]) or not Builder._in_hand(Builder.ghost.k): wrong += 1
			await wheel(1)
		want(kinds.size() == Sorts.of(t).size() and wrong == 0, "%s: %d on the wheel: %s" % [t, L.size(), names])
		if L.size() < 2: want(absf(angle_difference(from, Builder.ghost.a)) > 0.1 or Skirts.knows(t), "   but one of it, and the wheel turns it")
		else:
			want(Builder.k == t or t in kinds and Builder.looks[0] == at, "   and it comes round to the first")
			if Skirts.knows(t): continue
			from = Builder.ghost.a
			var k := Builder.k
			await wheel(1, false, true)
			want(absf(angle_difference(from, Builder.ghost.a)) > 0.1 and Builder.k == k, "   Alt and the wheel turn it: %.2f" % angle_difference(from, Builder.ghost.a))
		Builder._anew()

func _size(c: Vector3) -> void:
	for t: String in Sorts.SIZES:
		ground(c)
		await tp(c.x + 4, c.z + 4.6, c.x + 4, c.z)
		main.building(true, t)
		await see(Vector3(c.x + 4, c.y + 0.2, c.z - 0.9))
		var ctrl := Dress.can(t)      # a wall's size is Ctrl and Shift's
		await wheel(-9, ctrl, false, true)
		var said := []
		var n: int = Sorts.sizes(Builder.k, Builder.part, Builder.look())[0].size()
		for i in n:
			var p: Build.Piece = await lay() if Builder.state == "good" else null
			said.append("%s, %s%s" % [Builder.label(Builder.k), Sorts.price(Build.KIND[Builder.k].c, Builder.part), "" if p != null else " (not laid: %s)" % Builder.why])
			if p != null:
				if Sorts.part_of(p.K0.cut) != Builder.part or p.k != Builder.ghost.k and p.k != Builder.k: want(false, "   laid %s, %s" % [p.k, Sorts.part_of(p.K0.cut)])
				Build.take(p)
				await step(3)
			if i < n - 1: await wheel(1, ctrl, false, true)
		want(said.size() == n and n > 1, "%s: %s" % [t, said])

func _brush(c: Vector3) -> void:
	Build.clear()
	await tp(c.x, c.z + 5.0, c.x, c.z)
	main.building(true, "earth")
	await see(c)
	var L := []
	for i in 5:
		L.append(Builder.k)
		await wheel(1, false, false, i % 2 == 1)
	want(L == ["earth", "gravel", "moss", "grass", "earth"], "the wheel, with Shift or without, goes through the grounds: %s" % [L])
	var r: float = Paint.size.r
	await wheel(-2, true)
	want(Paint.size.r > r * 1.2 and Builder.k == "gravel", "Ctrl and the wheel make it wider: %.2f to %.2f" % [r, Paint.size.r])

func _six(c: Vector3) -> void:
	ground(c)
	Play.S.belt = Builder.BELT.duplicate()
	Builder.start()
	await tp(c.x + 4, c.z + 4.6, c.x + 4, c.z)
	main.building(true, "wall")
	await see(Vector3(c.x + 4, c.y + 0.2, c.z - 0.9))
	want(Builder.slot == 1, "2 is the wall, and that is what he has in hand: %d" % Builder.slot)
	await wheel(3)
	want(Builder.k == "elmW" and Builder.belt[1] == "elmW", "the wheel to elm, and so is the second of his six: %s" % [Builder.belt])
	tap(KEY_1)
	await step(4)
	want(Builder.k == "floorP" and Builder.slot == 0, "1 takes the floor")
	await wheel(1, false, false, true)
	want(Builder.part == Sorts.HALF, "Shift and the wheel: %s" % Builder.label(Builder.k))
	tap(KEY_2)
	await step(4)
	want(Builder.k == "elmW" and Builder.part == 0, "2 takes the elm again")
	tap(KEY_1)
	await step(4)
	want(Builder.k == "floorP" and Builder.part == Sorts.HALF, "and 1 the floor in the size he had: %s" % Builder.label(Builder.k))
	main.building(false)
	await step(3)
	want(Play.S.belt[1] == "elmW", "and his game keeps it: %s" % [Play.S.belt])
	main.building(true)
	await step(4)
	want(Builder.belt[1] == "elmW" and Builder.k == "floorP" and Builder.slot == 0, "opened again: %s in hand, %s" % [Builder.k, Builder.belt])

func _push(c: Vector3) -> void:
	for k: String in Dress.CAN:
		ground(c)
		await tp(c.x + 4, c.z + 4.6, c.x + 4, c.z)
		main.building(true, k)
		await see(Vector3(c.x + 4, c.y + 0.2, c.z - 0.9))
		var was := [Builder.look(), Builder.part, Builder.k]
		var far_ := 2 if k != "door" else 1      # (out in the open a door two steps out is too low under its own small roof)
		await wheel(-far_, false, false, true)
		want(Builder.out == far_ and [Builder.look(), Builder.part, Builder.k] == was and absf(Snap.lift) < 0.01 and absf(Builder.ghost.out) == far_, "%s: Shift and the wheel push it out, and nothing else: %d" % [k, Builder.out])
		var p := await lay()
		want(p != null and absf(p.out) == far_, "   and so it stands: %s" % told())
	# where nothing holds it yet, in the open
	Build.clear()
	main.building(false)
	main.building(true, "wall")
	await see(c + Vector3(0, 0, -3))
	await wheel(2, false, false, true)
	want(not Builder.ghost.held and Builder.out == -2 and absf(Builder.ghost.out) == 2, "on the open ground too, toward him: %d" % Builder.out)
	var p := await lay()
	want(p != null and absf(p.out) == 2, "   and so it stands: %s" % told())
	# laid freely it has no line it could be pushed from
	tap(KEY_X)
	await see(c + Vector3(3, 0, -3))
	await wheel(-1, false, false, true)
	want(Builder.out == 0 and Builder.state == "good" and UI.noted.get("x", "") == Why.say("free"), "laid freely Shift does nothing, and he is told: \"%s\"" % UI.noted.get("x", ""))
	tap(KEY_X)
	# with something else in hand it is the wall he looks at
	for q: Array in [["chest", false], ["roof", true]]:
		main.building(true, q[0])
		await see(p.at + Vector3(0, 1.4, 0.1))
		var was := p.out
		await wheel(-1, q[1], false, true)
		want(p.out != was, "with a %s in hand %sShift and the wheel push the wall he looks at: %d to %d" % [q[0], "Ctrl and " if q[1] else "", was, p.out])

func _keys(c: Vector3) -> void:
	ground(c)
	await tp(c.x + 4, c.z + 4.6, c.x + 4, c.z)
	var say_ := func() -> String: return ", ".join(Builder.keys().map(func(q: Array) -> String: return "%s: %s%s" % [q[0], q[1], " (on)" if q[2] else ""]))
	for q: Array in [["wall", "Wheel: kind, Shift: depth, Ctrl+Shift: size, Ctrl: height, Alt: turn, X: free"], ["window", "Wheel: kind, Shift: depth, Ctrl: height, Alt: turn, X: free"], ["floorP", "Wheel: kind, Shift: size, Ctrl: height, Alt: turn, X: free"], ["stair", "Wheel: turn, Ctrl: height, X: free"], ["chest", "Wheel: kind, Ctrl: height, Alt: turn, X: free"], ["earth", "Wheel: ground, Ctrl: width"]]:
		main.building(true, q[0])
		await see(Vector3(c.x + 4, c.y + 0.2, c.z - 0.9))
		want(say_.call() == q[1], "%s: %s" % [q[0], say_.call()])
	main.building(true, "wall")
	await see(Vector3(c.x + 4, c.y + 0.2, c.z - 0.9))
	tap(KEY_X)
	await step(3)
	want(say_.call().ends_with("X: free (on)"), "X, and the word is lit: %s" % say_.call())
	tap(KEY_X)
	await step(3)
	want(say_.call().ends_with("X: free"), "and out again")

## His look goes from where it is to a place in so long, evenly, as a hand draws the mouse.
func glide(to: Vector3, secs_: float) -> void:
	var cam: Camera3D = main.cam
	var n := maxi(1, roundi(secs_ / F))
	for i in n:
		var d := (to - cam.global_position).normalized()
		var w := -cam.global_basis.z
		main.view.yaw += angle_difference(atan2(w.x, w.z), atan2(d.x, d.z)) / (n - i)
		main.view.pitch = clampf(main.view.pitch + (asin(w.y) - asin(d.y)) / (n - i), -1.2, 1.3)
		await step()

## The first is laid where he looks now, the button kept down.
func press() -> Build.Piece:
	var n := Build.parts.size()
	button(MOUSE_BUTTON_LEFT)
	await step(12)
	return Build.parts[-1] if Build.parts.size() > n else null

func let_go() -> void:
	button(MOUSE_BUTTON_LEFT, false)
	await step(4)

func arrows() -> Array: return Rows.arrows() if Builder._down else []

## Whether they lie in one line from the first on, each its own length on, at one height and turned alike.
func in_line(L: Array, way: Vector3) -> bool:
	for i in range(1, L.size()):
		if (L[i] as Build.Piece).at.distance_to(L[0].at + way * i) > 0.02 or absf(sin(L[i].a - L[0].a)) > 0.01: return false
	return true

## The button held (rows.gd): the arrows, the row by them, what ends it, and Z.
func _row(c: Vector3) -> void:
	# a click held long, and one with a restless hand, lay one; the arrows are there after a moment
	Build.clear()
	await tp(c.x, c.z + 5.0, c.x, c.z)
	main.building(true, "wall")
	await see(c)
	button(MOUSE_BUTTON_LEFT)
	await step(3)
	want(Build.parts.size() == 1 and arrows().is_empty(), "pressed: the wall stands at once, and no arrow yet")
	await step(12)
	want(arrows().size() == 3 and not Build.it.ghost.ghost.visible, "held: arrows left, right and over it, and no other wall in the air: %d" % arrows().size())
	await secs(1.0)
	for i in 12: await glide(Vector3(c.x + sin(i * 2.0) * 0.18, c.y + 1.0 + cos(i * 1.7) * 0.15, c.z), 0.08)
	want(Build.parts.size() == 1, "held two seconds by a restless hand: %d wall" % Build.parts.size())
	await let_go()
	want(arrows().is_empty() and not UiArrows.any(), "let go: no arrows")
	tap(KEY_Z)
	await step(4)
	# clicks as fast as he can, his look going on between them, are one wall each
	for i in 4:
		await glide(Vector3(c.x - 3.0 + i * 2.0, c.y + 1.0, c.z), 0.16)
		button(MOUSE_BUTTON_LEFT)
		await step(6)
		button(MOUSE_BUTTON_LEFT, false)
	await step(4)
	want(Build.parts.size() == 4, "four quick clicks: %d walls" % Build.parts.size())
	want(Builder._deeds.slice(-4).all(func(e: Dictionary) -> bool: return e.has("laid") and e.laid.size() == 1), "   and Z takes them one by one")
	# left and right, up; near other walls it would rather have gone to
	for q: Array in [["wall", Vector3(2, 0, 0), 5], ["wall", Vector3(-2, 0, 0), 5], ["wall", Vector3(0, 2.8, 0), 1], ["floor", Vector3(2, 0, 0), 4], ["floor", Vector3(-2, 0, 0), 4], ["floor", Vector3(0, 0, -2), 2], ["floor", Vector3(0, 0, 2), 2], ["floorP", Vector3(2, 0, 0), 4],
			["beam", Vector3(2, 0, 0), 4], ["post", Vector3(0, 2.8, 0), 1], ["roofL", Vector3(2, 0, 0), 3], ["rail", Vector3(2, 0, 0), 4], ["stoneT", Vector3(-2, 0, 0), 4], ["pier", Vector3(2, 0, 0), 3]]:
		Build.clear()
		Looks.chosen = {}
		main.building(false)
		main.building(true, q[0])
		var way: Vector3 = q[1]
		var K: Build.Kind = Build.KIND[q[0]]
		if K.fam == "R":      # over a row of walls
			for x in 5: Build.place("wall", c.x + x * 2, c.y, c.z)
		else:
			for x in 4: Build.place("half", c.x + 3.0 + x * 2, c.y + 0.5, c.z + 0.32, 0.03)      # a crooked row close by, half a metre higher
			for x in 4: Build.place("wall", c.x - 3.5 - x * 2, c.y, c.z - 0.4)
		for p in Build.parts: p.pop = 1.0
		var n := Build.parts.size()
		await tp(c.x, c.z + (6.5 if K.fam in ["F", "P", "R"] else 5.0), c.x, c.z)
		await see(c + (Vector3(0, 2.8, 0.5) if K.fam == "R" else Vector3(0, 0, 0)))
		if K.fam == "B": await wheel(-10, true)
		if Builder.state != "good" or absf(sin(Builder.ghost.a * 2.0 / K.alike if K.alike > 2 else Builder.ghost.a)) > 0.02 and K.fam != "P":
			tap(KEY_X)
			await step(3)
			while Builder.ghost != null and absf(sin(Builder.ghost.a)) > 0.03: await wheel(1, false, true)
		var one := await press()
		if not want(one != null, "%s: laid, %s" % [q[0], told()]): continue
		var seen_ := arrows().size()
		var mid := one.X * Vector3(0, 1.0 if K.fam == "W" else 0.5 if K.fam in ["E", "P"] else 0.0, 0)
		await glide(mid + way * (int(q[2]) + 0.2) if absf(way.y) < 0.1 else mid + way * 1.05, 0.25 * int(q[2]) + 0.4)
		await secs(0.3)
		await let_go()
		var L := Build.parts.slice(n)
		want(L.size() == int(q[2]) + 1 and in_line(L, one.X.basis * way if one.loose else way), "%s, %s: %d arrows, %d laid in one line%s: %s" % [q[0], way, seen_, L.size(), " (freely)" if one.loose else "", L.map(func(p: Build.Piece) -> Vector3: return (p.at - c).snapped(Vector3.ONE * 0.01)) if not in_line(L, way) else ""])
		tap(KEY_Z)
		await secs(0.4)
		want(Build.parts.size() == n, "   Z, once, and all of it is gone: %d" % (Build.parts.size() - n))
	# while he walks along it, his look before him
	Build.clear()
	main.building(false)
	main.building(true, "wall")
	await tp(c.x - 6, c.z + 4.0, c.x - 6, c.z)
	await see(Vector3(c.x - 6, c.y, c.z))
	await press()
	key(KEY_D)
	await secs(4.0)
	key(KEY_D, false)
	await let_go()
	want(Build.parts.size() >= 6 and in_line(Build.parts, Vector3(2, 0, 0)), "held while he goes to the right for four seconds: %d walls in one line" % Build.parts.size())
	# away from him, along his own look
	Build.clear()
	await tp(c.x - 0.9, c.z + 5.0, c.x, c.z)
	await see(c + Vector3(0, 0, 1))
	Builder.turned = PI / 2
	await step(3)
	var far_ := await press()
	await glide(c + Vector3(0, 1.6, -7), 1.2)
	await secs(0.4)
	var on := Rows.ways.map(func(w: Rows.Way) -> Array: return [w.i, w.free, (w.at - c).snapped(Vector3.ONE * 0.1), snappedf(w.far, 0.01)])
	await let_go()
	want(far_ != null and Build.parts.size() >= 4 and in_line(Build.parts, Vector3(0, 0, -2)), "straight away from him: %d, from %s; and on: %s" % [Build.parts.size(), (Build.parts[0].at - c).snapped(Vector3.ONE * 0.1), on])
	# pushed out: all of the row as its first
	Build.clear()
	tap(KEY_R)
	await tp(c.x, c.z + 5.0, c.x, c.z)
	await see(c)
	await wheel(-1, false, false, true)
	await press()
	await glide(c + Vector3(6.4, 1, 0), 0.9)
	await let_go()
	want(Build.parts.size() == 4 and Build.parts.all(func(p: Build.Piece) -> bool: return p.out == Build.parts[0].out and p.out != 0), "pushed out, and all the row with it: %s" % [Build.parts.map(func(p: Build.Piece) -> int: return p.out)])
	# what ends it: another wall in the row's place, a corner of the floor, the wood
	Build.clear()
	Build.place("wall", c.x + 6, c.y, c.z)
	UI.noted = {}
	await see(c)
	await press()
	await glide(c + Vector3(9, 1, 0), 1.0)
	await secs(0.3)
	want(Build.parts.size() == 4 and UI.noted.get("x", "") == Why.say("same"), "a wall stands there already: %d laid, \"%s\"" % [Build.parts.size() - 1, UI.noted.get("x", "")])
	want(not Builder._down and arrows().is_empty(), "   and there it ends, though he holds on")
	await let_go()
	ground(c)
	for p in Build.parts: p.pop = 1.0
	await tp(c.x + 4, c.z + 4.6, c.x + 4, c.z)
	await see(Vector3(c.x + 4, c.y + 0.2, c.z - 0.98))
	await press()
	UI.noted = {}
	await glide(Vector3(c.x + 11, c.y + 1.2, c.z - 1.0), 0.8)
	await secs(0.3)
	want(Build.parts.size() == 18 and UI.noted.is_empty(), "along a floor it ends at the corner, without a word: %d walls" % (Build.parts.size() - 15))
	await glide(Vector3(c.x - 4, c.y + 1.2, c.z - 1.0), 1.0)
	await let_go()
	want(Build.parts.size() == 20, "   and back past where it began to the other corner: %d" % (Build.parts.size() - 15))
	Build.clear()
	Play.S.seen.builds = 2
	Play.S.seen.meals = 1
	Grounds._gratis = false
	for i in Play.S.slots.size(): Play.S.slots[i] = null
	var cost: Dictionary = Builder.price("wall")
	for q: String in cost: Play.give(q, int(cost[q]) * 3)
	UI.noted = {}
	await tp(c.x, c.z + 5.0, c.x, c.z)
	await see(c)
	want(Builder.state == "good", "a wall costs %s, and he has it for three: %s" % [cost, told()])
	await press()
	await glide(c + Vector3(9, 1, 0), 1.0)
	await secs(0.3)
	want(Build.parts.size() == 3 and str(UI.noted.get("x", "")).begins_with("Not enough"), "   %d laid, and then: \"%s\"" % [Build.parts.size(), UI.noted.get("x", "")])
	await let_go()
	tap(KEY_Z)
	await step(4)
	want(Build.parts.is_empty() and Play.count("wood") == int(cost.get("wood", 0)) * 3, "   Z, and he has it all again: %d wood" % Play.count("wood"))
	Grounds._gratis = true
	# over uneven ground a fence follows it and bends where he goes, a wall stays level
	for q: Array in [["fence", 5], ["wall", 5]]:
		var o := Grounds.spot(SLOPE.x, SLOPE.y)
		Build.clear()
		main.building(false)
		main.building(true, q[0])
		await tp(o.x, o.z + 6.0, o.x, o.z)
		await see(o)
		await press()
		var seen_ := arrows().size()
		for i in 5: await glide(Grounds.spot(SLOPE.x + 2.0 + i * 1.8, SLOPE.y - i * 0.4 * int(q[0] == "fence")), 0.35)
		await let_go()
		var H := Build.parts.map(func(p: Build.Piece) -> float: return snappedf(p.y - Land.height(p.x, p.z), 0.01))
		if q[0] == "fence": want(Build.parts.size() >= 4 and H.all(func(y: float) -> bool: return absf(y) < 0.4), "a fence down a slope: %d arrows, %d laid, over the ground: %s" % [seen_, Build.parts.size(), H])
		else: want(Build.parts.size() >= 3 and Build.parts.all(func(p: Build.Piece) -> bool: return absf(p.y - Build.parts[0].y) < 0.01), "walls down it stand level: %d arrows, %d laid, over the ground: %s; %s" % [seen_, Build.parts.size(), H, UI.noted.get("x", "")])
	Build.clear()

const SLOPE := Vector2(-4.0, -40.0)      ## (as in panels_look.gd)

## Laid freely: every piece there is, exactly where he looks; turned and raised by a little; through what stands, untouched by it and leaving it as it was; held by what it touches, and falling with it; kept by a save.
func _free(c: Vector3) -> void:
	ground(c)
	await tp(c.x + 4, c.z + 4.6, c.x + 4, c.z)
	var on := Vector3(c.x + 3.37, c.y + 0.2, c.z + 0.63)
	var off := []
	var bad := []
	var n := 0
	for k: String in Build.LIST:
		var t := Decor.tile_of(k)
		if k in ["claim2", "claim3", "rakeL"] or t != k and not Decor.has(t) or not Snap.frees(k): continue
		n += 1
		main.building(false)
		main.building(true, t)
		await see(on)
		if not Builder.freely: tap(KEY_X)
		if Decor.has(t): Decor.latest[t] = [k, 0]
		await step(3)
		var g := Builder.ghost
		if g == null or not g.loose or g.k != k and k != "rake":
			off.append([k, g.k if g else "none"])
			continue
		var s := Builder.sight
		if Vector2(g.x - s.x, g.z - s.z).length() > 0.002: off.append([k, Vector2(g.x - s.x, g.z - s.z)])
		if Builder.state != "good":
			bad.append([k, Builder.why, snappedf(g.y - s.y, 0.01)])
			continue
		var a := g.a
		var y := g.y
		await wheel(1, false, true)
		var a5 := absf(angle_difference(a, Builder.ghost.a))
		await wheel(1, false, true, true)
		var a6 := absf(angle_difference(a, Builder.ghost.a))
		await wheel(-1, true)
		if absf(a5 - PI / 36.0) > 0.001 or absf(a6 - PI / 30.0) > 0.001 or absf(Builder.ghost.y - y - 0.05) > 0.001: off.append([k, "turned %.1f and %.1f, raised %.2f" % [rad_to_deg(a5), rad_to_deg(a6), Builder.ghost.y - y]])
		await wheel(1, true)
		var to := Builder.ghost.at()
		var p := await lay()
		if p == null or not p.loose or p.at.distance_to(to) > 0.002: bad.append([k, "not laid", Builder.why])
		if p != null:
			tap(KEY_Z)
			await step(2)
	want(off.is_empty(), "%d kinds of piece, each exactly where he looks, five degrees and one, five centimetres: %s" % [n, off])
	want(bad.is_empty(), "   and each may lie there: %s" % [bad])
	want(Build.parts.size() == 15, "   and Z has taken all of them again: %d" % Build.parts.size())
	# a wall right through another, at an angle nothing asks for
	main.building(false)
	main.building(true, "wall")
	Build.place("wall", c.x + 4, c.y + 0.2, c.z - 1.0)
	Build.place("wall", c.x + 2, c.y + 0.2, c.z - 1.0)
	Build.parts[-1].pop = 1.0
	Build.parts[-2].pop = 1.0
	var firm := Build.parts.map(Build.row)
	await see(Vector3(c.x + 4.3, c.y + 0.2, c.z - 0.42))
	tap(KEY_X)
	await step(3)
	await wheel(9, false, true)
	var w := await lay()
	want(w != null and w.loose and absf(sin(w.a)) > 0.3 and Build.parts.slice(0, 17).map(Build.row) == firm, "a wall through another, %.0f degrees aslant, and no other has changed" % (rad_to_deg(w.a) if w else 0.0))
	if w == null: return
	# one held to it alone, high up on it, and in the bare air
	main.building(true, "chest")
	var far_ := signf((w.X * Vector3(-0.7, 0, 0)).z - (w.X * Vector3(0.7, 0, 0)).z)      # the end of it that comes toward him, clear of the other
	await see(w.X * Vector3(-0.72 * far_, 0.6, 0.1))
	want(Builder.freely and Builder.ghost.loose and Builder.state == "good", "a chest against its face, a man's knee up: %s" % told())
	await lay()
	await see(Vector3(c.x + 1.0, c.y + 4.4, c.z - 0.5))
	want(Builder.state == "bad" and Builder.why == Why.say("holds"), "and in the bare air nothing holds it: %s, he looks at %s" % [told(), eyed()])
	# on it something else, by the ordinary way
	tap(KEY_X)
	await step(3)
	want(not Builder.freely and not Builder.ghost.loose, "X again, and it finds its place by itself")
	main.building(true, "hung")
	await see(w.X * Vector3(-0.1 * far_, 2.0, 0.1))
	want(Builder.state == "good" and Builder.ghost.held, "a shield finds its place on the slanting wall by itself: %s" % told())
	var shield := await lay()
	want(shield != null, "   and hangs there")
	# a save has it so
	var was := Build.parts.map(Build.row)
	Build.clear()
	Build.load_saved(JSON.parse_string(JSON.stringify(was)))
	await step(3)
	want(str(Build.parts.map(Build.row)) == str(was), "a save and back: all of it as it lay")
	want(Build.loosened == 2, "   two of them laid freely: %d" % Build.loosened)
	# taken up and set down it is laid freely still, and what was ordinary is
	var chest: Build.Piece = Build.parts.filter(func(p: Build.Piece) -> bool: return p.k == "chest")[0]
	main.building(false)
	main.building(true, "floor")
	await see(chest.at + Vector3(0, 0.3, 0))
	tap(KEY_G)
	await step(4)
	want(Moved.on() and Builder.ghost.loose and Builder.freely, "G takes up what lay freely as freely as it lay: %s" % told())
	await see(Vector3(c.x + 7.13, c.y + 0.2, c.z + 1.21))
	click()
	await secs(0.4)
	chest = Build.parts.filter(func(p: Build.Piece) -> bool: return p.k == "chest")[0]
	want(not Moved.on() and chest.loose and Vector2(chest.x - c.x - 7.13, chest.z - c.z - 1.21).length() < 0.05 and not Builder.freely and Builder.k == "floor", "   and sets it down exactly where he looks: %s, and has his floor again, to be laid the ordinary way" % (chest.at - c).snapped(Vector3.ONE * 0.01))
	tap(KEY_Z)
	await secs(0.4)
	want(Build.parts.map(Build.row).all(func(r: Array) -> bool: return str(r) in was.map(func(q: Array) -> String: return str(q))), "   Z, and it lies where it lay")
	w = Build.parts.filter(func(p: Build.Piece) -> bool: return p.loose and p.k == "wall")[0]
	want(Build.hung_on(w).size() == 2, "the chest and the shield would come down with it: %s" % [Build.hung_on(w).map(func(p: Build.Piece) -> String: return p.k)])
	Build.take(w)
	await secs(2.5)
	want(Build.parts.size() == 17 and Build.loosened == 0, "it is taken, and they do: %d" % Build.parts.size())
	# a roof laid freely over walls does not cut them
	for q: Array in [[4, 0], [2, 0]]: pass
	var before := Build.parts.map(Build.row)
	main.building(true, "roof")
	await see(Vector3(c.x + 3.2, c.y + 2.2, c.z - 0.95))
	if not Builder.freely: tap(KEY_X)
	await step(3)
	var r := await lay()
	await see(Vector3(r.x, r.y + 0.05, r.z)) if r else null
	want(Builder.state == "good", "and one more on the edge of its straw: %s, he looks at %s" % [told(), eyed()])
	want(r != null and r.loose and Build.parts.slice(0, 17).map(Build.row) == before, "a roof right through two walls cuts neither: %s, he looks at %s" % [told(), eyed()])
	# the ordinary way goes on beside it as if it were not there
	main.building(false)
	main.building(true, "wall")
	want(not Builder.freely, "the mallet away and taken again, he builds the ordinary way")
	await see(Vector3(c.x + 6, c.y + 0.2, c.z - 0.98))
	var q := await lay()
	want(q != null and not q.loose and q.K.cut == null and Build.row(r) == Build.row(Build.of(r.d)), "a wall beside them finds its place: %s" % told())
	Builder.undo()
	Builder.undo()
	await secs(0.4)
	want(Build.parts.map(Build.row) == before, "Z twice, and all is as it was")

# ---------------------------------------------------------------- to look at

func _look(c: Vector3) -> void:
	ground(c)
	await tp(c.x + 4, c.z + 4.6, c.x + 4, c.z)
	main.building(true, "wall")
	await secs(0.5)
	click(MOUSE_BUTTON_RIGHT)
	await secs(0.8)
	await pic("board")
	say("the floor's tile stands for %s of %s, took %s" % [Sorts.last("floorP"), Sorts.of("floorP"), Sorts._took])
	Builder.close_board()
	for t: String in str(main.args.get("k", "wall,floorP,roof,stoneT,earth,hung")).split(","):
		main.building(true, t)
		await see(Vector3(c.x + 4, c.y + 0.2, c.z - 0.9))
		for i in 14: await get_tree().process_frame
		await pic("hand_" + t)

## The arrows of a row, to be looked at: part=arrows [clock=23] [season=winter].
func _arrows(c: Vector3) -> void:
	var name_ := str(main.args.get("name", "day"))
	if main.args.has("clock"): Yard.hour = float(main.args.clock)
	if main.args.has("season"): Sky3.set_season(main.args.season, true)
	Build.clear()
	await tp(c.x, c.z + 5.0, c.x, c.z)
	main.building(true, "wall")
	await secs(1.0)
	await see(c + Vector3(0, 1.0, 0))
	await wheel(-1, false, false, true)
	await secs(0.3)
	await pic(name_ + "_depth")
	await wheel(1, false, false, true)
	await press()
	await secs(0.4)
	await pic(name_ + "_wall")
	await glide(Build.parts[-1].at + Vector3(0.62, 1.1, 0), 0.4)
	await secs(0.3)
	await pic(name_ + "_wall_lit")
	await glide(c + Vector3(7.4, 1.1, 0), 0.9)
	await secs(0.3)
	await pic(name_ + "_wall_row")
	await let_go()
	# floors laid on: the arrows before bright boards
	for x in range(-2, 5): for z in range(0, 3): Build.place("floorP", c.x + x * 2, c.y + 0.25, c.z - 7.0 + z * 2)
	for p in Build.parts: p.pop = 1.0
	main.building(true, "floorP")
	await tp(c.x + 9.0, c.z + 1.0, c.x + 9.0, c.z)
	await see(c + Vector3(9.0, 0, -3.5))
	await press()
	await secs(0.4)
	await pic(name_ + "_floor")
	await glide(Builder._row.at + Vector3(0, 0, -0.8), 0.4)
	await secs(0.3)
	await pic(name_ + "_floor_lit")
	await let_go()
	# a field half laid: along, one on, and back
	Build.clear()
	await tp(c.x + 3.0, c.z + 4.0, c.x + 3.0, c.z)
	Builder.turned = 0.0
	await see(c)
	var o := (await press()).at
	for q: Vector3 in [Vector3(6, 0, 0), Vector3(6, 0, -2), Vector3(0, 0, -2), Vector3(0, 0, -4), Vector3(2.6, 0, -4)]: await glide(o + q, 1.0)
	await secs(0.3)
	await pic(name_ + "_field")
	await let_go()
	main.building(true, "fence")
	await tp(c.x + 14.0, c.z + 5.0, c.x + 14.0, c.z)
	await see(c + Vector3(13.0, 0, 0))
	await press()
	await glide(c + Vector3(20.0, 0, 0.3), 0.9)
	await glide(c + Vector3(21.5, 0, 2.6), 0.5)
	await secs(0.3)
	await pic(name_ + "_fence")
	await let_go()

## Things laid freely, to be looked at.
func _loose(c: Vector3) -> void:
	ground(c)
	await tp(c.x + 4, c.z + 4.6, c.x + 4, c.z)
	for x in 4: Build.place("wall", c.x + x * 2, c.y + 0.2, c.z - 1.0)
	for p in Build.parts: p.pop = 1.0
	var put := func(k: String, form: Array, to: Vector3, turn_: int, up: int) -> void:
		main.building(true, k)
		if form: Decor.latest[k] = form
		await see(to)
		if not Builder.freely: tap(KEY_X)
		if form: Decor.latest[k] = form
		await step(3)
		await wheel(turn_, false, true)
		await wheel(-up, true)
		await step(2)
	await put.call("chest", [], Vector3(c.x + 5.2, c.y + 0.2, c.z - 0.2), 4, 0)
	await pic("free_chest")
	await lay()
	await put.call("beam", [], Vector3(c.x + 3.0, c.y + 2.0, c.z - 0.9), 9, 4)
	await pic("free_beam")
	await lay()
	await put.call("hung", ["hung", 0], Vector3(c.x + 1.3, c.y + 1.75, c.z - 0.9), 0, 0)
	await pic("free_shield")
	await lay()
	await put.call("roofL", [], Vector3(c.x + 6.0, c.y + 1.9, c.z - 0.9), 3, 6)
	await pic("free_roof")
	await lay()
	await put.call("floorP", [], Vector3(c.x + 9.5, c.y + 0.1, c.z + 1.0), 3, 12)
	await pic("free_floor")
	await lay()
	await put.call("wall", [], Vector3(c.x + 4.0, c.y + 4.0, c.z - 6.0), 3, 0)
	await pic("free_air")
	main.building(false)
	await secs(1.0)
	await pic("free_all", {"yaw": 0.6, "pitch": 0.25, "dist": 10.0})

func _small(c: Vector3) -> void:
	for t: String in Sorts.SIZES:
		if main.args.has("k") and not t in str(main.args.k).split(","): continue
		Build.clear()
		var x := 0.0
		var z := c.z
		for s: Array in Sorts.SIZES[t]:
			if t == "floorP" and x > 0.0:
				x = 0.0
				z -= 2.6
			for e: Array in s[2]:
				if not Build.KIND.has(e[0]): continue
				var p := Build.place(e[0], c.x + x, c.y + (0.6 if e[0] in ["floorP", "found"] else 0.2 if t != "post" else 0.0), z, 0.0, 0, Sorts.cut(e[1]) if e[1] else null, e[2] if e.size() > 2 else 0)
				if p == null: say("!! %s in the size %s does not lie" % [e[0], s[0]])
				x += 2.0 if e[1] else 2.8
		for p in Build.parts: p.pop = 1.0
		var mid := c.x + (x - 2.0) / 2.0
		await tp(mid + 0.5, c.z + 2.6 + x * 0.32, mid, c.z)
		await secs(0.8)
		await pic("small_" + t, {"pitch": 0.3, "dist": 4.0})

	# as he would use them: a house of three metres by three, its odd metre closed with halves
	Build.clear()
	for q: Array in [["floorP", 0.0, 0.0, 0], ["floorP", 1.5, 0.0, 1], ["floorP", 1.5, 1.5, 2]]: Build.place(q[0], c.x + q[1], c.y + 0.6, c.z + q[2], 0.0, 0, Sorts.cut(q[3]) if q[3] else null)
	Build.place("floorP", c.x, c.y + 0.6, c.z + 1.5, PI / 2, 0, Sorts.cut(1))
	for q: Array in [["wall", 0.0, 0, 0], ["wall", 1.5, 1, 1]]: Build.place(q[0], c.x + q[1], c.y + 0.6, c.z - 1.0, 0.0, 0, Sorts.cut(q[2]) if q[2] else null, q[3])
	Build.place("wall", c.x - 1.0, c.y + 0.6, c.z, PI / 2)
	Build.place("wall", c.x - 1.0, c.y + 0.6, c.z + 1.5, PI / 2, 0, Sorts.cut(1))
	for q: Array in [["roofL", 0.0, 0], ["roofL", 1.5, 1]]: Build.place(q[0], c.x + q[1], c.y + 0.6 + Build.WALL, c.z, PI, 0, Sorts.cut(q[2]) if q[2] else null)
	for p in Build.parts: p.pop = 1.0
	await tp(c.x + 1.2, c.z + 5.6, c.x + 0.5, c.z)
	await secs(1.0)
	await pic("small_house", {"pitch": 0.16, "dist": 4.0})
	await tp(c.x + 3.2, c.z - 5.2, c.x + 0.5, c.z)
	await secs(1.0)
	await pic("small_house2", {"pitch": 0.1, "dist": 4.0})

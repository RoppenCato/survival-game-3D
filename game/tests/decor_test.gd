extends "res://tests/faces_test.gd"
## The decorations (decor.gd), laid by looking and pressing as he would: a house and its yard with every form of every tile (decor_plan.gd), how many come right at the first look; what the wheel goes through at each kind of
## place, Alt and Ctrl; that each lies on something, falls with it and comes back with Z; the pegs and what hangs on them; nothing in a doorway; walls that are pushed; a save; what it takes to find a place.
##   T=170 L=900 LIGHT=1 GODOT="--fixed-fps 60 --headless" sh tools/run.sh ground=build bot=decor_test most=160 [part=laid,wheel,fall,kept,door,out,bed,rows,props,cost] [why=1]          part=own,pegs without ground=build: a game of his own

const PART := ["laid", "wheel", "fall", "kept", "door", "out", "bed", "rows", "props", "cost"]

var plan: Variant

func play() -> void:
	plan = load("res://tests/decor_plan.gd").new(self)
	for part: String in str(main.args.get("part", ",".join(PART))).split(","):
		say("== " + part)
		Build.clear()
		Builder._deeds = []
		Decor.start()
		main.building(false)
		await call("_is_" + part)

func home(dressed_ := true) -> void:
	Build.clear()
	_stand("flat", 0.25)
	plan.walls()
	if dressed_: plan.dress()
	for p in Build.parts: p.pop = 1.0
	await step(4)

func decor(k := "") -> Array: return Build.parts.filter(func(p: Build.Piece) -> bool: return Decor.tile_of(p.k) != p.k or Decor.has(p.k)).filter(func(p: Build.Piece) -> bool: return k == "" or p.k == k)

func stand_at(q: Array) -> void:
	var s: Vector3 = O + q[2]
	h().place(Vector3(s.x, maxf(Build.deck(s.x, s.z, O.y + 0.3), Land.height(s.x, s.z)), s.z), atan2(q[3].x - q[2].x, q[3].z - q[2].z))
	main.view.y = NAN

func hold(k: String) -> void:
	if not main.hands.build: main.building(true, k)
	Builder.choose(k)

func told() -> String:
	var g := Builder.ghost
	return "%s %d at %s turned %.2f, %s: %s" % [g.k, g.v, (g.at() - O).snapped(Vector3.ONE * 0.01), g.a, Builder.state, Builder.why] if g else "nothing"

# ---- laid by looking

func _is_laid() -> void:
	await home(false)
	var first := 0
	var seen := {}
	for q: Array in plan.HOME:
		hold(Decor.tile_of(q[0]))
		Decor.take(q[0], q[1])
		Builder.turned = q[4] if q.size() > 4 else null
		stand_at(q)
		await see(O + q[3])
		await step(3)
		var good: bool = Builder.ghost != null and Builder.ghost.k == q[0] and Builder.state == "good"
		first += int(good)
		if not good: say("   %s, looked for at %s: %s" % [q[0], q[3], told()])
		var n := Build.parts.size()
		click()
		await step(5)
		if Build.parts.size() == n + 1 and Build.parts[-1].k == q[0]: seen["%s %d" % [q[0], q[1]]] = true
		elif good: want(false, "a press lays %s: %s" % [q[0], told()])
	want(first >= plan.HOME.size() - 3, "%d of %d right at the first look" % [first, plan.HOME.size()])
	var none := []
	for t: String in Decor.TILES: for e: Array in Decor.TILES[t].of: if not t in ["prop", "hood", "hung"] and not seen.has("%s %d" % [e[0], e[1]]) and not e[0] in none: none.append(e[0])
	want(none.is_empty(), "every form of every tile was laid: not %s" % [none])
	_lies()

## Each lies on something: on its wall's face, under its beam, on the floor, the ground or a table.
func _lies() -> void:
	var bad := []
	for p: Build.Piece in decor():
		var no := ""
		if p.k in Faces.KINDS: no = floats(p) if p.k != "hood" else ""
		elif Decor.how(p.k) == "under":
			var t: float = Build.parts.filter(func(q: Build.Piece) -> bool: return q.K.fam in Decor.OVERS and Decor.under(p, q)).size()
			if t == 0.0: no = "it hangs under nothing"
		elif p.K.fam == "N":
			if Decor.how(p.k) == "wall":
				var e := Faces._under(p.X, p.k, p.v, Faces._plane(p.X, Build.near(p.x, p.z, 4.4)))
				if absf(e.y - p.K.oz) > 0.02 or e.y - e.x > Faces.EVEN + 0.01: no = "it hangs %.2f out, its wall is at %.2f to %.2f" % [p.K.oz, e.x, e.y]
			if not Build.parts.any(func(q: Build.Piece) -> bool: return Faces.hangs(p, q)): no = "no wall"
		elif p.K.thing != "":
			var y := maxf(maxf(Build.ground_at(p.x, p.z), Build.deck(p.x, p.z, p.y + 0.3)), Build.shelf(p.x, p.z, p.y + 0.3, p))
			if absf(p.y - y) > 0.06: no = "it stands %.2f over what is under it" % (p.y - y)
		if p.h <= 0.0: no = "nothing holds it"
		if no != "": bad.append("%s at %s: %s" % [p.k, (p.at - O).snapped(Vector3.ONE * 0.01), no])
	want(bad.is_empty() and decor().size() > 20, "each of %d lies on something: %s" % [decor().size(), bad])

# ---- the wheel

const AT := [["hung", "wall", Vector3(-2, 0, -1.4), Vector3(-2, 1.75, -4)], ["weave", "wall", Vector3(-2, 0, -1.4), Vector3(-2, 1.25, -4)], ["weave", "ground", Vector3(4, 0, 12), Vector3(5, -0.25, 9)], ["shelfP", "wall", Vector3(-2, 0, -1.4), Vector3(-2, 1.75, -4)],
	["shelfP", "table", Vector3(0, 0, 1.6), Vector3(0, 0.8, 0)], ["lampW", "wall", Vector3(-2, 0, -1.4), Vector3(-2, 1.75, -4)], ["lampW", "beam", Vector3(0, 0, 2.6), Vector3(0, 2.75, 1)], ["lampW", "table", Vector3(0, 0, 1.6), Vector3(0, 0.8, 0)],
	["lampW", "ground", Vector3(4, 0, 12), Vector3(5, -0.25, 9)], ["lampW", "floor", Vector3(-1, 0, 0.6), Vector3(-0.6, 0, -2.2)], ["onions", "beam", Vector3(0, 0, 2.6), Vector3(0, 2.75, 1)], ["mat", "floor", Vector3(-1, 0, 0.6), Vector3(-0.6, 0, -2.2)], ["mat", "ground", Vector3(4, 0, 12), Vector3(5, -0.25, 9)],
	["benchW", "wall", Vector3(-2, 0, -1.4), Vector3(-2, 0.7, -4)], ["tubA", "window", Vector3(3, 0, 7), Vector3(3, 1.0, 4)], ["tubA", "bare wall", Vector3(7, 0, 3), Vector3(4, 1.2, 3)], ["tubA", "ground", Vector3(4, 0, 12), Vector3(5, -0.25, 9)], ["tubA", "floor", Vector3(-1, 0, 0.6), Vector3(-0.6, 0, -2.2)],
	["stackA", "wall", Vector3(-7, 0, -1), Vector3(-4, 0.6, -1)], ["herbs", "ground", Vector3(4, 0, 12), Vector3(5, -0.25, 9)], ["dryF", "ground", Vector3(4, 0, 12), Vector3(5, -0.25, 9)], ["postH", "ground", Vector3(4, 0, 12), Vector3(5, -0.25, 9)], ["hood", "door", Vector3(-1, 0, 7), Vector3(-1, 1.4, 4)]]

func _is_wheel() -> void:
	await home(false)
	for q: Array in AT:
		Decor.start()
		hold(q[0])
		stand_at([q[0], 0, q[2], q[3]])
		await see(O + q[3])
		await step(4)
		var g := Builder.ghost
		var mode := g.mode
		var forms: Array = g.kinds.duplicate()
		var seen := []
		var bad := []
		for i in forms.size() + 1:
			g = Builder.ghost
			seen.append([g.k, g.v if g.k in Faces.KINDS else 0])
			if g.mode != mode or Builder.state != "good" and g.k != "taflB": bad.append(told())      # (the tafl board wants a table with nothing on it)
			await wheel(1)
		var names := forms.map(func(e: Array) -> String: return Decor.name_of(e[0], e[1]))
		if forms.size() > 1: want(seen.slice(0, forms.size()) == forms and seen[-1] == seen[0] and bad.is_empty(), "%s at a %s: %s %s" % [q[0], q[1], names, bad])
		else: want(bad.is_empty(), "%s at a %s: only %s %s" % [q[0], q[1], names, bad])
		g = Builder.ghost
		var a := g.a
		var y := g.y
		await with_key(KEY_ALT, 1)
		var turned_ := absf(wrapf(Builder.ghost.a - a, -PI, PI)) > 0.1
		await with_key(KEY_CTRL, 1)
		var raised := absf(Builder.ghost.y - y) > 0.04
		want(turned_ == Decor.turns_round(g) and raised == (mode == Decor.FLOOR), "   Alt %s it, Ctrl %s it" % ["turns" if turned_ else "does not turn", "raises" if raised else "does not raise"])

func with_key(c: int, n: int) -> void:
	for on: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_WHEEL_UP if n > 0 else MOUSE_BUTTON_WHEEL_DOWN
		e.pressed = on
		e.alt_pressed = c == KEY_ALT
		e.ctrl_pressed = c == KEY_CTRL
		e.position = get_viewport().get_visible_rect().size / 2.0
		get_viewport().push_input(e, true)
	await step(5)

# ---- what holds it

func rows_() -> Array:
	return decor().map(func(p: Build.Piece) -> Array: return [p.at, [p.k, p.v, roundi(cos(p.a) * 50.0), roundi(sin(p.a) * 50.0), p.holds, snappedf(p.K.oz, 0.02), snappedf(p.deep[0], 0.05) if Decor.how(p.k) == "under" else 0.0]])

func same_(a: Array, b: Array) -> int:
	return a.filter(func(r: Array) -> bool: return b.any(func(q: Array) -> bool: return q[0].distance_to(r[0]) < 0.02 and str(q[1]) == str(r[1]))).size()

func _is_fall() -> void:
	await home()
	var was := rows_()
	var all := Build.parts.size()
	for q: Array in [["table", Vector3(0, 0, 0), ["dishA", "lampT"]], ["chest", Vector3(3.3, 0, 0), ["dishB"]], ["beam", Vector3(-1, W, 1), ["herbsO"]], ["wall", Vector3(3, 0, -4), []], ["window", Vector3(3, 0, 4), ["boxA"]], ["wall", Vector3(4, 0, 3), ["woodbine"]], ["door", Vector3(-1, 0, 4), ["frame"]]]:
		var p: Build.Piece
		for w in Build.parts: if w.k == q[0] and w.at.distance_to(O + q[1]) < 0.3: p = w
		if p == null:
			want(false, "no %s at %s" % [q[0], q[1]])
			continue
		var on := decor().filter(func(d: Build.Piece) -> bool: return Faces.hangs(d, p) or (d.K.thing != "" and not d.rests and Build._stands_on(d, p) and d.y > p.y + 0.3))
		var said := Build.hung_on(p)
		main.building(true, "wall")
		Builder.take_away(p)
		await secs(1.4)
		var gone := on.filter(func(d: Build.Piece) -> bool: return Build.of(d) == null)
		var left := on.filter(func(d: Build.Piece) -> bool: return Build.of(d) != null)
		var none: Array = q[2].filter(func(k: String) -> bool: return not gone.any(func(d: Build.Piece) -> bool: return d.k == k))
		want(none.is_empty() and gone.all(func(d: Build.Piece) -> bool: return said.has(d)) and left.all(func(d: Build.Piece) -> bool: return Build.parts.any(func(w: Build.Piece) -> bool: return Faces.hangs(d, w))), "%s taken: with it go %s, said beforehand; these are held by another too: %s" % [q[0], gone.map(func(d: Build.Piece) -> String: return d.k), left.map(func(d: Build.Piece) -> String: return d.k)])
		tap(KEY_Z)
		await secs(0.3)
		want(Build.parts.size() == all and same_(was, rows_()) == was.size(), "   Z: %d of %d, %d of %d as they were" % [Build.parts.size(), all, same_(was, rows_()), was.size()])
	_lies()

func _is_kept() -> void:
	await home()
	for p: Build.Piece in decor("pegs"): Decor._holds(p, "flintAxe")
	var was := rows_()
	var n := Build.parts.size()
	for i in 2:
		var L: Array = JSON.parse_string(JSON.stringify(Build.save()))
		Build.clear()
		Build.load_saved(L)
		await step(4)
		want(Build.parts.size() == n and same_(was, rows_()) == was.size(), "after a save and a load %d of %d pieces, %d of %d of these as they were" % [Build.parts.size(), n, same_(was, rows_()), was.size()])
	_lies()

# ---- the pegs

func at_pegs(p: Build.Piece) -> Array:
	var o := []
	Decor.what(func(l: String, x: float, y: float, z: float, e: float, f: Callable) -> void: o.append([l, f]), h().p)
	return o

func _is_pegs() -> void:
	O = h().p + Vector3(0, 0.3, 0)
	floors("floorP", -2, 2, -2, 2)
	room("wall", -2, 2, -2, 2)
	var p := Build.place("pegs", O.x - 1.0, O.y + 1.25, O.z - 2.0, 0.0)
	h().place(p.at + p.X.basis.z * 1.2 - Vector3(0, p.y - O.y, 0), 0.0)
	await step(4)
	for it: String in ["flintAxe", "flintSpear", "shield", "paintShield", "bow"]:
		if not Play.ITEM.has(it): continue
		Play.S.gear.shield = null
		for i in Play.S.slots.size(): Play.S.slots[i] = null
		if Play.ITEM[it].get("gear") == "shield": Play.S.gear.shield = it
		else:
			Play.give(it, 1)
			await hand(it)
		var a := at_pegs(p)
		want(a.size() == 1 and a[0][0].begins_with("Hang up"), "%s: E says %s" % [it, a.map(func(q: Array) -> String: return q[0])])
		if a.is_empty(): continue
		a[0][1].call()
		await step(2)
		want(p.holds == it and Play.count(it) == 0 and Play.S.gear.get("shield") == null and p.mesh.get_aabb().size.y > 0.05, "   it hangs there and he has it no more")
		a = at_pegs(p)
		want(a.size() == 1 and a[0][0].begins_with("Take the"), "   then: %s" % [a.map(func(q: Array) -> String: return q[0])])
		a[0][1].call()
		want(p.holds == "" and Play.count(it) == 1, "   and he has it back")
	# the pegs taken down while something hangs there
	Play.give("flintAxe", 1)
	var n := Play.count("flintAxe")
	Play.spend("flintAxe", 1)
	Decor._holds(p, "flintAxe")
	main.building(true, "wall")
	Builder.take_away(p)
	await secs(0.5)
	want(Build.of(p) == null and Play.count("flintAxe") == n, "taken down, what hung on them is his: %d of %d" % [Play.count("flintAxe"), n])
	tap(KEY_Z)
	await step(6)
	var back: Array = decor("pegs")
	want(back.size() == 1 and back[0].holds == "" and Play.count("flintAxe") == n, "Z: they hang there again, empty, and nothing is there twice")

# ---- he goes about there

func _is_door() -> void:
	await home()
	var d: Build.Piece
	for p in Build.parts: if p.k == "door": d = p
	for q: Array in [["tubA", 0, Vector3(-1, 0, 7), Vector3(-1, -0.25, 4.6)], ["postH", 0, Vector3(-1, 0, 7), Vector3(-1, -0.25, 4.6)], ["benchW", 0, Vector3(-1, 0, 1), Vector3(-1, 0, 3.2)], ["casks", 0, Vector3(-1, 0, 1), Vector3(-1, 0, 3.2)]]:
		var g: Snap.Ghost = plan.ghost(q)
		want(g.h <= 0.0 and Decor.why(g, Decor.tile_of(q[0])) == "The door is in the way", "%s before the door: %s" % [q[0], Decor.why(g, Decor.tile_of(q[0]))])
	Build.swing(d)
	await secs(0.8)
	await walk(d.at + Vector3(0, 0, 5), d.at + Vector3(0, 0, -2.2), 2.4)
	want(h().p.z < d.z - 1.0 and h().p.y > O.y - 0.1, "in from the path, between the tubs, under the frame: %.2f past the door" % (d.z - h().p.z))

## What hangs on a wall goes with it when it is pushed, or the push is refused.
func _is_out() -> void:
	await home()
	var was := rows_()
	for n: int in [1, -1]:
		var went := {}
		var no_ := {}
		for q: Build.Piece in Build.parts.duplicate():
			if q.K.fam != "W" or q.y > O.y + 1.0 or not Dress.can(q.k): continue
			var on := decor().filter(func(p: Build.Piece) -> bool: return p.K.fam == "N" and Decor.how(p.k) != "under" and Faces.hangs(p, q))
			var no := Build.push(q.d, int(Faces.side_of(q, q.at)) * n)
			if no != "":
				no_[no] = no_.get(no, 0) + 1
				continue
			for p: Build.Piece in on:
				if not Build.parts.has(p): want(false, "%s is gone from a pushed wall" % p.k)
				elif p.k != "hood" and floats_(p) != "": want(false, "%s pushed %d, %s at %s: %s" % [q.k, n, p.k, (p.at - O).snapped(Vector3.ONE * 0.1), floats_(p)])
				else: went[p.k] = went.get(p.k, 0) + 1
			Build.push(q.d, -signi(q.out))
		want(not went.is_empty(), "pushed %d, these went with their walls: %s; refused: %s" % [n, went, no_])
	want(same_(was, rows_()) == was.size(), "and back again all of it is as it was: %d of %d" % [same_(was, rows_()), was.size()])

func floats_(p: Build.Piece) -> String:
	if Decor.how(p.k) != "wall": return ""
	var e := Faces._under(p.X, p.k, p.v, Faces._plane(p.X, Build.near(p.x, p.z, 4.4)))
	return "" if absf(e.y - p.K.oz) < 0.02 else "it hangs %.2f out, its wall is at %.2f to %.2f" % [p.K.oz, e.x, e.y]

# ---- a bench to sleep on, stones in a row

func _is_bed() -> void:
	await home(false)
	for k: String in ["benchW", "benchB"]:
		var p: Build.Piece = plan.lay([k, 0, Vector3(-2 if k == "benchW" else 2, 0, -1.4), Vector3(-2 if k == "benchW" else 2, 0.5, -4)])
		main.building(false)
		h().place(p.at + p.X.basis.z * 1.0, p.a + PI)
		await step(6)
		want(label().contains("Rest") or label().contains("Sleep") or label().contains("Lie"), "%s: E says %s" % [k, label()])
	# two side by side fill a wall and a half
	var a: Snap.Ghost = plan.ghost(["benchW", 0, Vector3(0.1, 0, -1.4), Vector3(0.1, 0.5, -4)])
	want(a.h > 0.0 and absf(a.x - O.x) < 0.02, "between them there is room for one more, at a joint: %.2f" % (a.x - O.x))

func _is_rows() -> void:
	Build.clear()
	_stand("slope", 0.25)
	var g := Grounds.spot(WHERE.slope.x, WHERE.slope.y)
	O = Vector3(g.x, Land.height(g.x, g.z), g.z)
	var last: Build.Piece
	for i in 4:
		var q := ["whites", 0, Vector3(i * 2.0, 0, 3), Vector3(i * 1.8, 0, 0)]
		q[3].y = Land.height(O.x + q[3].x, O.z) - O.y
		if i == 0: q.append(0.0)
		var p: Build.Piece = plan.lay(q)
		if last != null:
			var gap := minf((last.X * Vector3(1, 0, 0) - p.X * Vector3(-1, 0, 0)).length(), (last.X * Vector3(1, 0, 0) - p.X * Vector3(1, 0, 0)).length())
			want(Vector2(last.x, last.z).distance_to(Vector2(p.x, p.z)) < 2.01 and gap < 0.6, "a row goes on where the other ends: %.2f" % gap)
		var worst := 0.0
		var V: PackedVector3Array = p.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var low := {}
		for v in V:
			var c := int((v.x + 1.0) * 4.0)
			var w := p.X * v
			low[c] = minf(low.get(c, 1e9), w.y - Land.height(w.x, w.z))
		for c: int in low: worst = maxf(worst, low[c])
		want(worst < 0.02, "   none of its stones hangs in the air: %.2f" % worst)
		last = p

## Where no prop is ever offered: before a window or a door, before what hangs there, at a stone wall, at a house on legs, under a storey that leans out; and on a gable of 4 m there is room for antlers.
func _is_props() -> void:
	for q: Array in [["wall", {}, 0.0, ""], ["wall", {Vector2i(1, 3): "window"}, 0.0, "The window is"], ["wall", {Vector2i(1, 3): "door"}, 0.0, "The door is"], ["stoneT", {}, 0.0, "wall of wood"], ["wall", {}, 1.6, "Too far down"], ["wall", {}, -1.0, "What hangs there"], ["wall", {}, -2.0, "A wall is"]]:
		Build.clear()
		_stand("flat", 0.25)
		O.y += maxf(q[2], 0.0)
		floors("floorP", -2, 2, -3, 3)
		room(q[0], -2, 2, -3, 3, q[1])
		if q[2] == -1.0: Build.place("hung", O.x, O.y + 1.5, O.z + 3.0, 0.0, 0, null, 0)
		if q[2] == -2.0:
			floors("floor", -2, 2, -3, 3, W)
			room("wall", -2, 2, -3, 3, {}, W)
			for p: Build.Piece in Build.parts.duplicate(): if p.K.fam == "W" and p.y > O.y + 2.0 and absf(p.z - O.z - 3.0) < 0.1: Build.push(p.d, int(Faces.side_of(p, O + Vector3(0, W, 9))))
		await step(3)
		Faces.look_anew()
		var at: Vector3 = O + Vector3(0, 1.5, 3)
		h().place(Vector3(O.x + 0.2, Land.height(O.x, O.z + 6.5), O.z + 6.5), PI)
		hold("prop")
		await see(at + Vector3(0.05, 0, 0))
		await step(3)
		var g := Builder.ghost
		var here := g != null and Builder.state == "good" and absf(g.x - O.x) < 0.1 and absf(g.z - O.z - 3.0) < 0.1
		want(here == (q[3] == "") and (here or Builder.state == "good" or Builder.why.contains(q[3])), "a prop at the joint%s: %s" % [" (%s)" % q[3] if q[3] else "", told()])
		main.building(false)
	Build.clear()
	_stand("flat", 0.25)
	call("_plank")
	await step(3)
	hold("hung")
	Decor.take("hung", 1)
	h().place(Vector3(O.x, Land.height(O.x, O.z + 7.0), O.z + 7.0), PI)
	await see(O + Vector3(0.1, W + 0.7, 3))
	await step(3)
	want(Builder.state == "good" and Builder.ghost.v == 1 and Builder.ghost.y > O.y + W, "antlers on a gable of 4 m: " + told())

# ---- what it takes

func _is_cost() -> void:
	await home()
	for q: Array in AT:
		var o: Vector3 = O + q[2] + Vector3(0, 1.65, 0)
		var most := 0
		var all := 0
		for i in 60:
			var d: Vector3 = (O + q[3] + Vector3(sin(i * 0.7), cos(i * 1.1), sin(i * 0.4)) * 0.4 - o).normalized()
			var at := Build.look(o, d, O + q[2], 9.0)
			var t := Time.get_ticks_usec()
			Decor.aim(q[0], at, o, d, O + q[2], null, false, null, null)
			t = Time.get_ticks_usec() - t
			if i > 5:
				all += t
				most = maxi(most, t)
		want(all / 54.0 < 3000.0, "%s at a %s: %.2f ms to find its place, at most %.2f" % [q[0], q[1], all / 54000.0, most / 1000.0])

## A game of his own: what he knows of them, what each costs, and that it is given back.
func _is_own() -> void:
	Play.S.seen.builds = 2
	var before := {}
	for t: String in Decor.TILES: before[t] = Decor.TILES[t].of.filter(func(e: Array) -> bool: return Decor.may(e[0])).size()
	say("before he has held anything: %s" % [before])
	var need := {}
	for k: String in Decor.FORMS: for i: String in Decor.FORMS[k].get("need", []): need[i] = need.get(i, []) + [k]
	for i: String in need:
		var no: Array = need[i].filter(func(k: String) -> bool: return Decor.may(k))
		Play.give(i, 1)
		var yes: Array = need[i].filter(func(k: String) -> bool: return Decor.may(k))
		want(yes.size() == need[i].size(), "%s in his hand: he knows %s%s" % [i, need[i], "" if no.is_empty() else ", some of them before"])
		if not no.is_empty() and not Play.S.held.has(i): want(false, "known before it was held: %s" % [no])
	for k: String in Decor.FORMS:
		if Decor.how(k) != "": continue
		var c := Builder.price(k, 1, 0)
		for i: String in c: Play.give(i, c[i])
		var had := {}
		for i: String in c: had[i] = Play.count(i)
		Play.pay(c)
		var p := Build.place(k, h().p.x + 3.0, Land.height(h().p.x + 3.0, h().p.z), h().p.z, 0.0)
		if not want(p != null, "%s stands" % k): continue
		Builder.take_away(p)
		var bad := c.keys().filter(func(i: String) -> bool: return Play.count(i) != had[i])
		if not bad.is_empty(): want(false, "%s: not given back: %s" % [k, bad])
	for k: String in Decor.FORMS:
		for i: String in Decor.FORMS[k].c: if not Play.ITEM.has(i): want(false, "%s costs %s, which there is not" % [k, i])
	want(true, "each costs what it is made of and gives it back")
	var dear := {}
	for t: String in Decor.TILES:
		for e: Array in Decor.TILES[t].of:
			var n := 0
			var c := Builder.price(e[0], 1, e[1])
			for i: String in c: n += c[i]
			if n > 6: dear[e[0]] = c
	want(dear.keys().all(func(k: String) -> bool: return k in ["frame", "bearRug"]), "none costs more than a handful but these: %s" % [dear])
	Play.S.belt = ["wall", "rug", "bearRug", "hung", "copperLamp", "floorP"]
	Builder._own_belt()
	want(Builder.belt.size() == 6 and Builder.belt[1] == "mat" and Builder.belt[2] != "mat" and Builder.belt.all(func(b: String) -> bool: return Builder.belt.count(b) == 1), "the six from before: %s" % [Builder.belt])

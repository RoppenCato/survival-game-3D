extends Bot
## What he builds in stone, and windows, doors and the gate that take on the wall they stand in (Robin, 2026-12-31: "Do a big update on castle looks and castle towns"): each in each kind of wall, changed when the walls change, chosen with the wheel, saved and read;
## storeys of stone; the breastwork's gaps; the gate opened with E and gone through.
##   T=110 L=900 GODOT="--fixed-fps 60 --headless" LIGHT=1 sh tools/run.sh ground=build bot=castle_test most=100 [part=skins,wheel,saves,storeys,meets,bends,slope,arrows,doors,lamps,gate,hand,moved,odd]

const WALLS := [["wall", 0, ""], ["daub", 0, "daub.0"], ["daub", 1, "daub.1"], ["elmW", 0, "elmW.0"], ["logs", 0, "logs.0"], ["logBig", 0, "logBig.0"], ["stoneT", 0, "stone"], ["stoneT", 3, "lime"]]

var c := Vector3.ZERO

func lay(k: String, x: float, y := 0.0, z := 0.0, a := 0.0, v := -1) -> Build.Piece: return Build.place(k, c.x + x, c.y + y, c.z + z, a, 0, null, v)

func play() -> void:
	c = Grounds.spot(0.0, 26.0)
	await tp(c.x + 9.0, c.z + 9.0, c.x, c.z)
	for q: String in str(main.args.get("part", "skins,wheel,saves,storeys,meets,bends,slope,arrows,doors,lamps,gate,hand,moved,odd")).split(","):
		Build.clear()
		Looks.chosen = {}
		await call("_" + q)
		await step(4)

## Whether everything that stands is drawn, and nothing in a shape is out of bounds.
func whole(t: String) -> void:
	for p in Build.parts:
		if p.mesh == null or not want(p.mesh.get_surface_count() > 0, "%s: a %s is drawn" % [t, p.k]): continue
		var b := p.mesh.get_aabb()
		var half := maxf(absf(p.K0.s[0].x), absf(p.K0.s[1].x)) if p.K0.s.size() > 1 else 2.0
		want(b.position.is_finite() and b.size.is_finite() and b.position.x > -half - 0.8 and b.end.x < half + 0.8 and b.position.y > -0.8 and b.end.y < 3.6 and absf(b.get_center().z) < 0.6, "%s: a %s (%s, %d) lies within its bounds: %s" % [t, p.k, p.skin, p.v, b])

func _skins() -> void:
	for q: Array in WALLS:
		for k: String in ["window", "door"]:
			for v in 3 if k == "window" else 2:
				Build.clear()
				var o := lay(k, 0, 0, 0, 0.0, v)
				want(o.skin == ("" if v < 2 else "wall.0"), "%s %d alone is of boards: %s" % [k, v, o.skin])
				lay(q[0], -2, 0, 0, 0.0, q[1])
				var one := o.skin
				lay(q[0], 2, 0, 0, PI, q[1])
				var is_: String = q[2] if q[2] != "" or v < 2 else "wall.0"
				want(one == is_ and o.skin == is_, "%s %d beside and between %s: %s, %s" % [k, v, q[0], one, o.skin])
				want(absf(o.K.w[0][4] - maxf(Build.KIND[k].w[0][4], Build.KIND[q[0]].w[0][4])) < 0.001, "%s in %s is as thick as it" % [k, q[0]])
				want(o.h == 100.0 and Build.KIND[k].loss == o.K.loss, "and is held as before")
				whole("%s in %s" % [k, q[0]])
				# a second one past the first sees the walls beyond it
				Build.take(Build.parts[-1])
				var p := lay("door", 2, 0, 0, 0.0, 0)
				want(Opening.like(p) == (q[0] if q[0] != "wall" else "door") and o.skin == is_, "two side by side are of the one wall: %s, %s" % [p.skin, o.skin])
				Build.take(Build.parts.filter(func(w: Build.Piece) -> bool: return w.k == q[0])[0])
				want(o.skin == ("" if v < 2 else "wall.0") and p.skin == "", "%s: the wall gone, both are boards again: %s, %s" % [q[0], o.skin, p.skin])
	# between two kinds, and by the corner
	Build.clear()
	var w := lay("window", 0, 0, 0, 0.0, 0)
	lay("daub", -2, 0, 0, 0.0, 0)
	lay("stoneT", 2, 0, 0, 0.0, 0)
	want(w.skin == "", "between clay and stone it is boards: %s" % w.skin)
	want(Opening.choices(w) == [2, 6], "and the wheel has both: %s" % [Opening.choices(w)])
	Build.clear()
	w = lay("window", 0, 0, 0, 0.0, 0)
	lay("stoneT", 1, 0, -1, PI / 2, 0)
	want(w.skin == "stone", "with nothing in its line it goes by the wall round the corner: %s" % w.skin)

	Build.clear()      # two windows over a gate, a door round the corner on either side, stone beyond those: laid in any order, and the last wall taken away again
	for back in 2:
		Build.clear()
		var L := [["window", 0, 0, 0.0], ["window", 2, 0, 0.0], ["door", -1, -1, PI / 2], ["door", 3, -1, PI / 2], ["stoneT", -1, -3, PI / 2], ["stoneT", 3, -3, PI / 2]]
		if back: L.reverse()
		for q: Array in L: lay(q[0], q[1], 0, q[2], q[3], 0)
		for p in Build.parts: want(p.skin == ("" if p.k == "stoneT" else "stone"), "round the corner past a door: %s is of %s" % [p.k, p.skin])
		for p in Build.parts.filter(func(q: Build.Piece) -> bool: return q.k == "stoneT"): Build.take(p)
		for p in Build.parts: want(p.skin == "", "the stone gone, it is boards: %s, %s" % [p.k, p.skin])

## The wheel where two kinds meet, the ghost as what is laid.
func _wheel() -> void:
	lay("daub", -2, 0, 0, 0.0, 0)
	lay("stoneT", 2, 0, 0, 0.0, 0)
	var g := Snap.Ghost.new()
	g.k = "window"
	g.x = c.x
	g.y = c.y
	g.z = c.z
	g.v = 0
	var seen := {}
	g.inward = 0
	for i in 14:
		Looks.turn(g, 1)
		g.v = Looks.chosen.window[0]
		g.inward = Looks.chosen.window[1]
		var p := Build.make("window", g.x, g.y, g.z, 0.0)
		p.v = g.v
		Build.settle(p)
		seen["%d %s" % [Opening.look(p.v), p.skin]] = true
	want(seen.size() == 9, "three looks in boards, clay and stone: %s" % [seen.keys()])
	Build.clear()
	g.k = "gate"
	g.v = 0
	g.inward = 0
	seen = {}
	for i in 8:
		Looks.turn(g, 1)
		g.v = Looks.chosen.gate[0]
		g.inward = Looks.chosen.gate[1]
		var p := Build.make("gate", g.x, g.y, g.z, 0.0)
		p.v = g.v
		Build.settle(p)
		seen["%d %s" % [Opening.look(p.v), p.skin]] = true
	want(seen.size() == 6, "a gate by itself is of timber, stone or white stone, two of each: %s" % [seen.keys()])
	Looks.chosen = {}
	# a wall on a white wall is white, a breastwork too
	lay("stoneT", 0, 0, 0, 0.0, 4)
	want(Masonry.limed("stoneT", lay("stoneT", 2).v) and Masonry.limed("stoneT", lay("stoneT", 0, 2.8).v), "a wall beside a white one, and on it, is white")
	want(Masonry.limed("stoneW", lay("stoneW", 2, 2.8).v), "and the low one on it")

func _saves() -> void:
	var x := -14.0
	for q: Array in WALLS:
		lay(q[0], x, 0, 0, 0.0, q[1])
		lay("window", x + 2, 0, 0, 0.0, 2)
		lay("door", x + 2, 0, -4, 0.0, 1)
		lay(q[0], x, 0, -4, 0.0, q[1])
		x += 5.0
	lay("daub", 0, 0, 5, 0.0, 0)
	lay("window", 2, 0, 5, 0.0, 61)
	lay("stoneT", 4, 0, 5, 0.0, 0)
	lay("gate", 7, 0, 5)
	lay("stoneW", 4, 2.8, 5, 0.0, 4)
	lay("stoneW", 6, 2.8, 5, 0.0, 10)
	var see := func() -> Array: return Build.parts.map(func(p: Build.Piece) -> Array: return [p.k, p.v, p.skin, p.ends, p.K.box_half.size(), p.walls.size(), snappedf(p.h, 0.01)])
	var before: Array = see.call()
	want(Build.parts[-5].skin == "stone", "one set in stone by the wheel is: %s" % Build.parts[-5].skin)
	for i in 2:
		var S := Build.save()
		var t: Variant = JSON.parse_string(JSON.stringify(S))
		Build.clear()
		Build.load_saved(t)
		var now: Array = see.call()
		for j in before.size(): want(j < now.size() and now[j] == before[j], "read again: %s, it was %s" % [now[j], before[j]])
	whole("read again")
	# a save from before
	Build.clear()
	Build.load_saved([["daub", c.x, c.y, c.z, 0, 0], ["window", c.x + 2, c.y, c.z, 0, 0, 0, 1], ["stoneT", c.x, c.y, c.z + 6, 0, 0, 0, 2], ["door", c.x + 2, c.y, c.z + 6, 0, 1, 0, 0], ["stoneW", c.x, c.y, c.z + 9, 0, 0, 0, 2]])
	want(Build.parts[1].skin.begins_with("daub") and Build.parts[3].skin == "stone" and not Masonry.limed("stoneT", Build.parts[2].v) and not Masonry.gaps("stoneW", Build.parts[4].v), "what stood before is as it was, its windows in their walls: %s" % [see.call()])
	want(Build.parts[3].open == 1, "and the door stands open")

func _storeys() -> void:
	var n := 0
	while n < 8 and lay("stoneT", 0, n * 2.8) != null: n += 1
	want(n == 4, "so many storeys of stone stand on each other: %d" % n)
	want(lay("stoneW", 0, n * 2.8, 0, 0.0, 3) != null, "and a breastwork on the highest")
	Build.take(Build.parts[1])
	await secs(1.0)
	want(Build.parts.size() == 1, "the second gone, what stood on it comes down: %d left" % Build.parts.size())
	Build.clear()
	n = 0
	while n < 12 and lay("wall", 0, n * 2.8) != null: n += 1
	want(n == 9, "walls of wood hold as they did: %d" % n)

## How ends meet: they go on, turn a corner with stones of its own, or are closed.
func _meets() -> void:
	var a := lay("stoneT", 0)
	want(a.ends == Vector2i.ZERO, "alone both ends are closed")
	var alone: int = a.mesh.surface_get_array_len(0)
	var b := lay("stoneT", 2)
	want(a.ends.y & 3 == 3 and b.ends.x & 3 == 3 and a.mesh.surface_get_array_len(0) < alone, "side by side no stones close it: %s %s" % [a.ends, b.ends])
	var d := lay("stoneT", 3, 0, -1, PI / 2)
	want((b.ends.y & 16 != 0) != ((d.ends.x | d.ends.y) & 16 != 0) and b.ends.y & 32 != 0, "one of two at a corner has its stones: %s %s" % [b.ends, d.ends])
	lay("stoneT", 4)
	want((b.ends.y | d.ends.x | d.ends.y) & 48 == 0, "where a wall comes up against the middle of another there are none: %s %s" % [b.ends, d.ends])
	whole("walls of stone")
	Build.clear()
	for i in 4:      # corners of every hand, with a window, a door and a low wall in them
		for t in 2:
			for k: String in ["stoneT", "window", "door", "stoneW"]:
				Build.clear()
				var p := lay("stoneT", 0, 0, 0, PI * t)
				var s := -1.0 if i % 2 else 1.0
				var q := lay(k, s, 0, 1.0 if i < 2 else -1.0, PI / 2 * (1 if t else 3))
				var e := p.ends.x if (p.X * Vector3(-1, 0, 0)).distance_to(c + Vector3(s, 0, 0)) < 0.1 else p.ends.y
				want(e >> 2 & 3 == (1 if k == "stoneW" else 3) and e & 32 != 0, "a %s round the corner %d: %s" % [k, i, p.ends])
				want(not k in ["window", "door"] or q.skin == "stone" and e & 64 != 0, "and is of stone, the corner's stones short: %s" % q.skin)
				whole("corner %d" % i)
	for x: float in [0.5, 0.8, 1.2, 1.7]:      # what is cut to the room there is
		for k: String in ["stoneT", "stoneW"]:
			for v in Build.KIND[k].vars:
				Build.clear()
				var cut := Fit.Cut.new()
				cut.x1 = -1.0 + x
				var p := Build.place(k, c.x, c.y, c.z, 0.0, 0, cut, v)
				var bb := p.mesh.get_aabb()
				want(bb.position.x > -1.1 and bb.end.x < -1.0 + x + 0.1, "%s %d cut to %.1f m ends there: %s" % [k, v, x, bb])

## Walls that go on a little to the side, and a ring of eight.
func _bends() -> void:
	for k: String in ["stoneT", "stoneW"]:
		for turned: float in [0.0, 1.2, 2.9]:
			for deg: int in [-50, -45, -30, -15, 15, 30, 45, 50, 60, 90]:
				Build.clear()
				var b := deg_to_rad(deg)
				var A := Vector3(cos(turned), 0, -sin(turned))
				var B := Vector3(cos(turned + b), 0, -sin(turned + b))
				var p := lay(k, A.x, 0, A.z, turned, 0)
				var q := lay(k, A.x * 2.0 + B.x, 0, A.z * 2.0 + B.z, turned + b, 0)
				var e := p.ends.y
				var f := q.ends.x
				want((e & 3 > 0 and f & 3 > 0 and e >> 11 & 31 > 0 and (e | f) & 32 == 0) if absi(deg) <= 50 else (e & 32 > 0 and f & 32 > 0 and (e & 16) != (f & 16)), "%s turned by %d: %d, %d" % [k, deg, e, f])
				var over := 0.0      # the stones of the two reach as far as the joint and each other on both faces
				for side: float in [-1.0, 1.0]:
					var at := p.X * Vector3(1.0, 0, 0.2 * side)
					var near_ := 9.0
					for w: Build.Piece in [p, q]: for v in w.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]: near_ = minf(near_, Vector2((w.X * v).x - at.x, (w.X * v).z - at.z).length())
					over = maxf(over, near_)
				want(over < 0.13, "and there is no gap between them: %.2f" % over)
				whole("a bend")
	Build.clear()
	for i in 8:
		var t := TAU * i / 8.0
		lay("stoneT", sin(t) / tan(PI / 8.0), 0, cos(t) / tan(PI / 8.0), t, 0)
	want(Build.parts.all(func(p: Build.Piece) -> bool: return p.ends.x >> 11 & 31 > 0 and p.ends.y >> 11 & 31 > 0 and (p.ends.x | p.ends.y) & 32 == 0), "eight walls close a ring")

func _arrows() -> void:
	var from := func(x: float, y: float, z := 6.0) -> float: return Build.sight(c + Vector3(x, y, z), Vector3(0, 0, -1), 12.0, 0.02, true)
	for q: Array in WALLS:
		Build.clear()
		lay(q[0], -2, 0, 0, 0.0, q[1])
		lay("window", 0, 0, 0, 0.0, 2)
		lay(q[0], 2, 0, 0, 0.0, q[1])
		var mid := 1.63
		want(from.call(0.0, mid) == 12.0, "an arrow goes through the slit in %s: %.2f" % [q[0], from.call(0.0, mid)])
		want(from.call(0.5, mid) < 7.0 and from.call(0.0, 2.4) < 7.0 and from.call(0.0, 0.6) < 7.0, "and not beside it")
	Build.clear()
	for x in 3: lay("stoneT", x * 2 - 2)
	for x in 3: lay("stoneW", x * 2 - 2, 2.8, 0, 0.0, 3)
	want(from.call(0.0, 4.3) == 12.0 and from.call(1.0, 4.3) < 7.0 and from.call(0.0, 3.3) < 7.0, "over the gap, not through a merlon nor the breastwork: %.1f %.1f %.1f" % [from.call(0.0, 4.3), from.call(1.0, 4.3), from.call(0.0, 3.3)])
	want(Build.sight(c + Vector3(0, 3.3, 6), Vector3(0, 0, -1), 12.0) == 12.0, "the eye behind him goes past a low wall as before")
	Build.clear()      # and a true one from his bow's height through a window in stone
	lay("stoneT", -2)
	lay("window", 0, 0, 0, 0.0, 0)
	lay("stoneT", 2)
	var hit: Dictionary = Flight.hits(c + Vector3(0, 1.6, 4), c + Vector3(0, 1.6, -4))
	want(hit.is_empty() or not hit.get("built", false) and absf(hit.at.z - c.z) > 0.5, "through a window in stone: %s" % hit)

## A house of stone in two storeys, the upper one leaning out over a door with a lamp beside it: which windows shine.
func _lamps() -> void:
	for y: int in 2:
		for x: int in [-1, 1]:
			lay("door" if x < 0 and y == 0 else "window", x, 2.8 * y, 2)
			lay("stoneT", x, 2.8 * y, -2)
		for z: int in [-1, 1]: for x: int in [-2, 2]: lay("stoneT", x, 2.8 * y, z, PI / 2)
		for x: int in [-1, 1]: for z: int in [-1, 1]: lay("floor", x, 2.8 * (y + 1), z)
	for p in Build.parts.duplicate(): if p.k in ["window", "stoneT"] and p.y > c.y + 2.0 and absf(p.z - c.z - 2.0) < 0.1: Build.push(p, 2)
	var where_ := func() -> Array:
		Hearths.now()
		return Hearths.lit.map(func(t: Transform3D) -> Array: return [roundi((t.origin.y - c.y) / 2.8), "out" if t.basis.z.z > 0.5 else "in"])
	want(where_.call() == [], "no light, no window that shines")
	lay("lampW", 0.1, 1.75, 2)
	want(where_.call() == [], "a lamp without, under what leans out: none either: %s" % str(where_.call()))
	lay("lampO", 1, 2.8, -1)
	want(where_.call() == [[0, "out"]], "a lamp under the upper floor: the window below, and it looks out: %s" % str(where_.call()))
	lay("lampO", 1, 5.6, -1)
	want(where_.call() == [[0, "out"], [1, "out"], [1, "out"]], "and one in the upper storey: %s" % str(where_.call()))

## A door in every kind of wall, open: he comes through it straight and aslant, both ways.
func _doors() -> void:
	for q: Array in WALLS:
		Build.clear()
		for x: int in [-2, 2]: lay(q[0], x, 0, 0, 0.0, q[1])
		var d := lay("door", 0)
		Build.swing(d.d)
		await secs(0.7)
		var held := []
		for a: int in [0, 20, -20, 35, -35]:
			for s: int in [1, -1]:
				var way := Vector3(sin(deg_to_rad(a)), 0, -cos(deg_to_rad(a))) * s
				h().place(c - way * 1.3, atan2(way.x, way.z))
				main.view.y = NAN
				await step(2)
				var to := c + way * 1.3
				key(KEY_W)
				var ok := await until(func() -> bool:
					look(to.x, to.z)
					return (h().p - c).dot(way) > 0.8, 1.5)
				key(KEY_W, false)
				await step(3)
				if not ok: held.append("%d %s" % [a, "in" if s > 0 else "out"])
		held.erase("35 in")      # there the leaf stands
		want(held.is_empty(), "through an open door in %s, straight and aslant%s" % [q[0], "" if held.is_empty() else ": held at %s" % str(held)])

func _gate() -> void:
	lay("stoneT", -3)
	var g := lay("gate", 0)
	lay("stoneT", 3)
	want(g != null and g.skin == "stone" and g.K.box_half.size() == 4, "in a wall of stone it is of stone, its head up: %s" % (g.skin if g else "none"))
	want(Fit.at(Build.KIND.wall, c + Vector3(1, 0, 0), 0.0, Build.near(c.x, c.z, 4.0)) == Fit.NO, "no wall goes into it")
	want(Fit.at(Build.KIND.gate, c + Vector3(1, 0, 0), 0.0, Build.near(c.x, c.z, 4.0)) == Fit.NO and Fit.at(Build.KIND.gate, c + Vector3(6, 0, 0), 0.0, Build.near(c.x + 6, c.z, 4.0)) == null, "nor another gate, but beside the wall there is room")
	var t := lay("stoneW", -1, 2.8, 0, 0.0, 3)
	want(t != null and t.h > 0.0 and g.K.box_half.size() == 3, "a breastwork on it: its head comes down")
	Build.take(t)
	want(g.K.box_half.size() == 4, "and goes up again")
	whole("a gate")
	# he goes up to it, shut, then opens it
	await tp(c.x, c.z + 4.0, c.x, c.z)
	key(KEY_W)
	await secs(1.6)
	key(KEY_W, false)
	want(h().p.z > c.z, "shut it stops him: %.2f" % (h().p.z - c.z))
	want(label() == "Open", "it says Open: %s" % label())
	await step(10)
	tap(KEY_E)
	await secs(0.8)
	want(g.open == 1 and g.swung > 0.9, "E opens it: %.2f" % g.swung)
	key(KEY_W)
	await secs(1.6)
	key(KEY_W, false)
	want(h().p.z < c.z - 1.5, "and he goes through: %.2f" % (h().p.z - c.z))
	var S := Build.save()
	Build.clear()
	Build.load_saved(S)
	g = Build.parts[1]
	want(g.k == "gate" and g.open == 1 and g.skin == "stone" and g.walls.size() == 5, "saved open, read open")
	Build.swing(g.d)
	await secs(0.8)
	want(g.open == 0 and g.swung < 0.1, "and shut again")
	Build.clear()
	for k: String in ["wall", "daub", "logs"]:
		Build.clear()
		lay(k, -3)
		g = lay("gate", 0)
		want(g.skin == "", "in %s it is of timber" % k)
		whole("a gate of timber")
	Build.take(g)
	await secs(2.0)
	want(Build.parts.size() == 1, "taken away")

func see(to: Vector3) -> void:
	for i in 14:
		var d := (to - main.cam.global_position).normalized()
		var w := -main.cam.global_basis.z
		main.view.yaw += angle_difference(atan2(w.x, w.z), atan2(d.x, d.z))
		main.view.pitch = clampf(main.view.pitch + asin(w.y) - asin(d.y), -1.2, 1.3)
		await step()
	await step(8)

## The gate, a breastwork on it and a slit laid by looking and pressing.
func _hand() -> void:
	for q: Array in [["stoneT", "stone"], ["wall", ""]]:
		Build.clear()
		for x in 2: lay(q[0], -1.0 - 2.0 * x, 0, 0, 0.0, 0)
		await tp(c.x + 2.0, c.z + 5.0, c.x + 2.0, c.z)
		main.building(true, "gate")
		await see(c + Vector3(1.8, 0.3, 0.2))
		var g: Variant = Builder.ghost
		if not want(g != null and Builder.state != "bad", "a gate in his hand beside a wall of %s: %s" % [q[0], Builder.state]): continue
		want(Vector3(g.x, 0, g.z).distance_to(Vector3(c.x + 2.0, 0, c.z)) < 0.05 and absf(sin(g.a)) < 0.01, "it comes on in the wall's line: %s" % [Vector3(g.x, g.y, g.z) - c])
		var n := Build.parts.size()
		click()
		await secs(0.4)
		if want(Build.parts.size() == n + 1 and Build.parts[-1].k == "gate" and Build.parts[-1].skin == q[1], "laid, and of its wall"): pass
		if q[0] != "stoneT": continue
		main.building(true, "stoneT")
		await see(c + Vector3(4.9, 0.4, 0.0))
		n = Build.parts.size()
		click()
		await secs(0.4)
		want(Build.parts.size() == n + 1 and Build.parts[-1].at.distance_to(c + Vector3(5, 0, 0)) < 0.15, "and the wall goes on past it")
		main.building(true, "stoneW")
		Looks.chosen = {"stoneW": [3, 0]}
		await tp(c.x + 1.0, c.z + 7.0, c.x + 1.0, c.z)
		await see(c + Vector3(1.0, 2.9, 0.0))
		n = Build.parts.size()
		click()
		await secs(0.4)
		var b: Build.Piece = Build.parts[-1]
		want(Build.parts.size() == n + 1 and b.k == "stoneW" and absf(b.y - c.y - 2.8) < 0.06 and Masonry.gaps(b.k, b.v) and Build.parts[2].K.box_half.size() == 3, "a breastwork with gaps on it, its head gone: %s" % [b.at - c])
		main.building(false)
		Looks.chosen = {}
	main.building(false)

## G: the gate is taken up out of a wall of stone, put back, set down in one of clay, and brought back with Z; with a breastwork on it it stays (moved.gd).
func _moved() -> void:
	for q: Array in [["stoneT", -1.0, 0.0], ["stoneT", 5.0, 0.0], ["daub", -1.0, 6.0], ["daub", 5.0, 6.0]]: lay(q[0], q[1], 0, q[2], 0.0, 0)
	var g := lay("gate", 2, 0, 0, 0.0, 1)
	var id := g.id
	var was := JSON.stringify(Build.save())
	want(g.skin == "stone" and Moved.why_not(g) == "", "a gate can be taken up: %s" % Moved.why_not(g))
	await tp(c.x + 2.0, c.z + 3.4, c.x + 2.0, c.z)
	main.building(true, "bench")
	for by in 2:
		await see(c + Vector3(1.3, 1.2, 0.0))
		Builder._key(KEY_G)
		await secs(0.2)
		if not want(Moved.on() and Build.of({"id": id}) == null and Builder.k == "gate", "G takes it to hand: %s" % Builder.k): return
		want(JSON.stringify(Build.save()) == was, "in hand it is still in the save, where it stood")
		if by == 0:
			Builder._key(KEY_G)
			await secs(0.2)
			var p := Build.of({"id": id})
			want(not Moved.on() and p != null and p.skin == "stone" and p.v == 1 and JSON.stringify(Build.save()) == was, "G again: back as it was")
	await tp(c.x + 2.0, c.z + 11.0, c.x + 2.0, c.z + 6.0)
	main.building(true, "gate") if not Builder.on else null
	await see(c + Vector3(1.8, 0.3, 6.2))
	if want(Moved.on() and Builder.ghost != null and Builder.state == "good", "it has a place between the walls of clay: %s" % Builder.state):
		click()
		await secs(0.5)
		var p := Build.of({"id": id})
		want(p != null and not Moved.on() and p.at.distance_to(c + Vector3(2, 0, 6)) < 0.06 and p.skin == "" and p.v == 1, "set down there it has its frame of timber, the look he had chosen: %s" % (p.skin if p else "gone"))
		Builder.undo()
		await secs(0.3)
		p = Build.of({"id": id})
		want(p != null and p.at.distance_to(c + Vector3(2, 0, 0)) < 0.01 and p.skin == "stone" and JSON.stringify(Build.save()) == was, "Z: back in its wall of stone")
	# F and V find it by its leaves, shut or open
	for open in 2:
		await tp(c.x + 2.0, c.z + 3.4, c.x + 2.0, c.z)
		await see(c + (Vector3(1.6, 1.2, -0.1) if not open else Vector3(0.62, 1.2, -0.9)))
		var q := Builder._under_cross()
		want(q != null and q.k == "gate", "he looks at its leaf, %s: %s" % ["open" if open else "shut", q.k if q else "nothing"])
		if not open: Build.swing(Build.of({"id": id}).d)
		await secs(1.0)
	# what stands on it holds it there
	lay("stoneW", 2, 2.8, 0, 0.0, 3)
	want(Moved.why_not(Build.of({"id": id})) == "Other things rest on it", "with a breastwork on it: %s" % Moved.why_not(Build.of({"id": id})))
	main.building(false)

## A window and a door under a slope: they end under it and are of their wall all the same, whichever was there first, through a save, and whole again when the roof is gone (Fit.beneath, Opening.kind).
func _slope() -> void:
	var H := PI / 2
	for q: Array in WALLS:
		for k: String in ["window", "door"]:
			for first in [true, false]:
				Build.clear()
				var t := "%s in %s, %s the roof" % [k, q[2] if q[2] else "boards", "before" if first else "after"]
				for z: int in [-2, 2]: lay(q[0], 0, 0, z, H, q[1])
				if first: lay(k, 0, 0, 0, H, 0)
				for x: int in [-1, 1]: lay("roofL", x, 2.0, 0)
				if not first:
					var X := c
					var room: Variant = Fit.at(Build.KIND[k], X, H, Build.near(X.x, X.z, 3.2))
					if not want(room != Fit.NO and room != null, "%s: there is room for it: %s" % [t, room]): continue
					Build.place(k, X.x, X.y, X.z, H, 0, room, 0)
				for i in 2:
					var L := Build.parts.filter(func(p: Build.Piece) -> bool: return p.k == k)
					if not want(L.size() == 1, "%s stands" % t): break
					var o: Build.Piece = L[0]
					want(o.K.cut != null and o.K0.cut != null and Fit._high(o.K) < 2.98, "%s: it ends under the slope: %.2f" % [t, Fit._high(o.K)])
					want(o.skin == q[2], "%s: and is of its wall: %s" % [t, o.skin])
					want(absf(o.K.w[0][4] - maxf(Build.KIND[k].w[0][4], Build.KIND[q[0]].w[0][4])) < 0.001, "%s: as thick as that" % t)
					var over := 0.0
					for j in o.K.box_half.size(): over = maxf(over, (o.K.box_inv[j] as Transform3D).affine_inverse().origin.y + o.K.box_half[j].y)
					want(over < 2.98, "%s: nothing of it stops an arrow over the roof: %.2f" % [t, over])
					var S: Variant = JSON.parse_string(JSON.stringify(Build.save()))
					Build.clear()
					Build.load_saved(S)
				if not first: continue
				Build.clear()      # laid anew: what a wall was before its roof is not in a save
				for z: int in [-2, 2]: lay(q[0], 0, 0, z, H, q[1])
				lay(k, 0, 0, 0, H, 0)
				for x: int in [-1, 1]: lay("roofL", x, 2.0, 0)
				for p in Build.parts.duplicate(): if p.k == "roofL": Build.take(p)
				var o: Build.Piece = Build.parts.filter(func(p: Build.Piece) -> bool: return p.k == k)[0]
				want(o.K.cut == null and o.skin == q[2] and Fit._high(o.K) > 2.7, "%s: the roof gone, it is whole and still of its wall: %.2f %s" % [t, Fit._high(o.K), o.skin])
	# a gate is never cut: under a roof its head only comes down
	Build.clear()
	for x: int in [-3, 3]: lay("stoneT", x, 0, 0, 0.0, 0)
	var g := lay("gate", 0)
	for x: int in [-1, 1]: lay("roofL", x, 2.8, -1)
	want(g.K.cut == null and g.skin == "stone" and not g.inward, "a roof over a gate leaves it whole: %s" % g.skin)

## A hundred things laid and taken by chance: what each window is set in is what it would be if all were read anew.
func _odd() -> void:
	seed(7)
	for t in 6:
		Build.clear()
		for i in 60:
			if Build.parts.size() > 8 and randf() < 0.3:
				Build.take(Build.parts[randi() % Build.parts.size()])
				continue
			var k: String = ["wall", "daub", "logs", "stoneT", "stoneT", "window", "window", "door", "gate", "stoneW", "elmW", "logBig"][randi() % 12]
			var x := randi_range(-4, 4) * 2.0
			var z := randi_range(-2, 2) * 2.0
			var a := PI / 2 * (randi() % 4)
			var at := c + Vector3(x + absf(cos(a)), 2.8 * (randi() % 2), z + absf(sin(a)))
			if k == "gate": at += Vector3(absf(cos(a)), 0, absf(sin(a)))
			var cut := Fit.at(Build.KIND[k], at, a, Build.near(at.x, at.z, 4.4))
			if cut == Fit.NO or Snap.taken(Build.KIND[k], at, a, Build.near(at.x, at.z, 3.2)): continue
			Build.place(k, at.x, at.y, at.z, a, 0, cut)
		whole("by chance")
		var see := func() -> Array: return Build.parts.map(func(p: Build.Piece) -> Array: return [p.k, p.v, p.skin, p.ends, p.K.box_half.size()])
		var before: Array = see.call()
		var S := Build.save()
		Build.clear()
		Build.load_saved(S)
		var now: Array = see.call()
		for j in before.size(): want(j < now.size() and now[j] == before[j], "%d, piece %d: read again %s, it was %s" % [t, j, now[j] if j < now.size() else null, before[j]])
		await step(3)

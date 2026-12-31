extends Bot
## What he builds in stone, and windows, doors and the gate that take on the wall they stand in (Robin, 2026-12-31: "Do a big update on castle looks and castle towns"): each in each kind of wall, changed when the walls change, chosen with the wheel, saved and read;
## storeys of stone; the breastwork's gaps; the gate opened with E and gone through.
##   T=110 L=900 GODOT="--fixed-fps 60 --headless" LIGHT=1 sh tools/run.sh ground=build bot=castle_test most=100 [part=skins,wheel,saves,storeys,meets,bends,slope,arrows,doors,lamps,gate,hand,moved,joints,corners,foot,odd]

const WALLS := [["wall", 0, ""], ["daub", 0, "daub.0"], ["daub", 1, "daub.1"], ["elmW", 0, "elmW.0"], ["logs", 0, "logs.0"], ["logBig", 0, "logBig.0"], ["stoneT", 0, "stone"], ["stoneT", 3, "lime"]]

var c := Vector3.ZERO

func lay(k: String, x: float, y := 0.0, z := 0.0, a := 0.0, v := -1) -> Build.Piece: return Build.place(k, c.x + x, c.y + y, c.z + z, a, 0, null, v)

func play() -> void:
	c = Grounds.spot(0.0, 26.0)
	await tp(c.x + 9.0, c.z + 9.0, c.x, c.z)
	for q: String in str(main.args.get("part", "skins,wheel,saves,storeys,meets,bends,slope,arrows,doors,lamps,gate,hand,moved,joints,corners,foot,odd")).split(","):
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

## The look after the one the ghost has, as the wheel takes it.
func _next(g: Snap.Ghost) -> void:
	var L := Looks.all(g.k, g)
	var i := L.find([Looks._first(g.k, g.v), g.inward])
	Looks.chosen[g.k] = L[posmod(maxi(i, 0) + 1, L.size())]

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
		_next(g)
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
		_next(g)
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

## Logs that go on over the joints between pieces, and the uprights that clasp their ends (log_walls.gd).
func _joints() -> void:
	for k: String in LogWalls.HIGH:
		for j in LogWalls.AT.size() - 1: want(LogWalls.AT[j] != LogWalls.AT[j + 1], "no two courses on each other are butted at one joint")
		for h in 4:
			var H := h * PI / 2.0
			var d := Vector3(cos(H), 0, -sin(H))
			Build.clear()
			var L: Array[Build.Piece] = []
			for i in 5: L.append(lay(k, d.x * i * 2, 0, d.z * i * 2, H + PI * (i / 2 % 2), i % 2))      # some of them with their inner side out
			var seen := {}
			for i in 4:
				var at := (L[i].at + L[i + 1].at) / 2.0
				var n := [_code(L[i], at), _code(L[i + 1], at)]
				want(n[0] == n[1] and n[0] >= LogWalls.GOES_ON and n[0] < LogWalls.SQUARED, "%s, turned %d, joint %d: both say the same: %s" % [k, h, i, n])
				seen[n[0]] = true
				var apart := maxf(_apart(L[i], L[i + 1], at, d), _apart(L[i + 1], L[i], at, d))
				want(apart < 0.02, "%s, turned %d, joint %d: the round of every log is the same from both sides: %.3f off" % [k, h, i, apart])
			want(seen.size() == 4, "%s, turned %d: four joints on end are all different: %s" % [k, h, seen.keys()])
			want(_code(L[0], L[0].at - d) == LogWalls.AS_IT_IS and _code(L[4], L[4].at + d) == LogWalls.AS_IT_IS, "and its open ends are as they were made")
			for p in L: want(p.mesh.surface_get_array_index_len(0) / 3 < 14000, "%s: no more faces than before: %d" % [k, p.mesh.surface_get_array_index_len(0) / 3])
			var before := L.map(func(p: Build.Piece) -> Vector2i: return p.ends)
			var S: Variant = JSON.parse_string(JSON.stringify(Build.save()))
			Build.clear()
			Build.load_saved(S)
			want(Build.parts.map(func(p: Build.Piece) -> Vector2i: return p.ends) == before, "%s: read again the logs are butted where they were" % k)
			Build.take(Build.parts[2])
			want(_code(Build.parts[1], Build.parts[1].at + d) == LogWalls.AS_IT_IS, "%s: the next one taken away, its end is as it was made" % k)
		for q: Array in [["daub", LogWalls.SQUARED], ["wall", LogWalls.SQUARED], ["stoneT", LogWalls.STONE], ["post", LogWalls.ROUND], [k, LogWalls.AS_IT_IS]]:
			Build.clear()
			var p := lay(k, 0)
			if q[0] == "post": lay("post", 1)
			elif q[0] == k: lay(k, 1, 0, 1, PI / 2)
			else: lay(q[0], 2)
			want(_code(p, p.at + Vector3.RIGHT) == q[1], "%s that ends at %s: %d" % [k, q[0], _code(p, p.at + Vector3.RIGHT)])
			var most := 0.0
			for v: Vector3 in p.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]: most = maxf(most, v.x)
			if q[1] != LogWalls.AS_IT_IS: want(most < 1.05, "and no log goes past its end: %.2f" % most)
			Build.take(Build.parts[-1])
			want(_code(p, p.at + Vector3.RIGHT) == LogWalls.AS_IT_IS, "%s: %s taken away, it is as it was made" % [k, q[0]])
		whole("logs")

func _code(p: Build.Piece, at: Vector3) -> int: return (p.ends.x if (p.inv * at).x < 0.0 else p.ends.y) / Joinery.CLASPS

## How far the farthest corner of the logs of one lies from the nearest of the other, where they meet.
func _apart(p: Build.Piece, q: Build.Piece, at: Vector3, d: Vector3) -> float:
	var o := []
	for w in [p, q]:
		var L: Array[Vector3] = []
		var a: Array = w.mesh.surface_get_arrays(0)
		var drawn := {}
		for j: int in a[Mesh.ARRAY_INDEX]: drawn[j] = true
		for j: int in drawn:
			var v: Vector3 = a[Mesh.ARRAY_VERTEX][j]
			var between: float = absf(v.y - roundf(v.y / LogWalls.HIGH[w.k]) * LogWalls.HIGH[w.k])      # there lies the moss
			if absf((w.X * v - at).dot(d)) < 0.006 and between > 0.06: L.append(w.X * v)
		o.append(L)
	var most := 0.0
	for v: Vector3 in o[0]:
		var least := 9.0
		for w: Vector3 in o[1]: least = minf(least, v.distance_squared_to(w))
		most = maxf(most, sqrt(least))
	return most if o[0].size() > 20 and o[1].size() > 20 else 9.0

## The stone footing, and the stone foot under a floor: which sides are drawn, how they meet, how deep they go (footing.gd, skirts.gd).
func _foot() -> void:
	for h in 4:
		var H := h * PI / 2.0
		var B := Basis(Vector3.UP, H)
		Build.clear()
		var L := []      # three in a square, so that there is an inner corner
		for q: Vector2 in [Vector2(0, 0), Vector2(2, 0), Vector2(0, 2)]:
			var w := B * Vector3(q.x, 1.2, q.y)
			L.append(lay("found", w.x, w.y, w.z, PI / 2 * (L.size() % 4)))
		want(_side(L[0], B.x) == [] and _side(L[1], -B.x) == [] and _side(L[0], B.z) == [] and _side(L[2], -B.z) == [], "%d: where two lie together nothing is drawn" % h)
		want(_side(L[1], B.x) == [Footing.TURNS, Footing.TURNS, 0], "%d: the outer side goes round both its corners: %s" % [h, _side(L[1], B.x)])
		want(_side(L[1], B.z) == [Footing.ENDS, Footing.TURNS, 0], "%d: at the inner corner a side ends against the other: %s" % [h, _side(L[1], B.z)])
		want(_side(L[1], -B.z) == [Footing.TURNS, Footing.GOES_ON, 0], "%d: and in a row it goes on: %s" % [h, _side(L[1], -B.z)])
		for p: Build.Piece in L:
			var low := p.at.y + p.mesh.get_aabb().position.y
			want(low < Build.ground_at(p.x, p.z) - 0.15, "%d: it goes down into the ground: %.2f under it" % [h, Build.ground_at(p.x, p.z) - low])
			want(p.mesh.surface_get_array_index_len(0) / 3 < 18500, "%d: and has fewer faces than the block it was: %d" % [h, p.mesh.surface_get_array_index_len(0) / 3])
		for q: Array in [["stoneT", 3], ["logBig", 2], ["logs", 1], ["daub", 0]]:
			var e := B * Vector3(3, 1.2, 0)
			var w := lay(q[0], e.x, e.y, e.z, H + PI / 2)
			want(_side(L[1], B.x) == [Footing.TURNS, Footing.TURNS, q[1]], "%d: under %s on its edge it goes out so far: %s" % [h, q[0], _side(L[1], B.x)])
			Build.take(w)
			want(_side(L[1], B.x) == [Footing.TURNS, Footing.TURNS, 0], "%d: and back when that is gone" % h)
		var before := L.map(func(p: Build.Piece) -> Vector2i: return p.ends)
		var S: Variant = JSON.parse_string(JSON.stringify(Build.save()))
		Build.clear()
		Build.load_saved(S)
		want(Build.parts.map(func(p: Build.Piece) -> Vector2i: return p.ends) == before, "%d: read again it lies as it lay" % h)
		Build.take(Build.parts[2])
		want(_side(Build.parts[0], B.z) == [Footing.GOES_ON, Footing.TURNS, 0] or _side(Build.parts[0], B.z) == [Footing.TURNS, Footing.GOES_ON, 0], "%d: one taken away, the side of the next is there: %s" % [h, _side(Build.parts[0], B.z)])
	# a wall of stone below, up to its top, and one over that: nothing of that side is seen
	Build.clear()
	var f := lay("found", 0, 2.8)
	var up := lay("stoneT", 0, 2.8, 1)
	want(_side(f, Vector3.BACK)[2] == 3, "a wall over its edge: it goes out to it")
	var under := lay("stoneT", 0, 0, 1)
	want(_side(f, Vector3.BACK) == [], "and one under that wall: the side is behind it: %s" % [_side(f, Vector3.BACK)])
	Build.take(under)
	want(_side(f, Vector3.BACK).size() == 3, "taken away it is there again")
	Build.take(up)
	# one lower than the other: the higher shows its side
	Build.clear()
	var a := lay("found", 0, 1.2)
	var b := lay("found", 2, 0.8)
	want(_side(a, Vector3.RIGHT).size() == 3 and _side(b, Vector3.LEFT).size() == 3, "a step up shows the higher one's side")
	# under the edges of a floor on legs, two in a row and one round the corner
	Build.clear()
	for x: int in [0, 2]: lay("floorP", x, 1.4)
	var U := [lay("skirtS", 0, 1.4, 1), lay("skirtS", 2, 1.4, 1), lay("skirtS", 3, 1.4, 0, PI / 2)]
	want(U[0].ends == Vector2i(Skirts.FREE, Skirts.OWN) and U[1].ends.x == Skirts.OWN, "the stone foot goes on from one to the next: %s, %s" % [U[0].ends, U[1].ends])
	want([U[1].ends.y, U[2].ends.x] in [[Skirts.FIRST, Skirts.SECOND], [Skirts.SECOND, Skirts.FIRST]], "and is bonded at the corner by one of the two: %s, %s" % [U[1].ends, U[2].ends])
	for p: Build.Piece in U: want(absf(p.mesh.get_aabb().end.y - Footing.TOP) < 0.02 and p.mesh.get_aabb().position.y <= -p.deep[1], "its top under the floor, its foot in the ground: %s" % p.mesh.get_aabb())

## How a side of a footing that looks that way is drawn: [how its left ends, its right, how far out], or nothing.
func _side(p: Build.Piece, d: Vector3) -> Array:
	for e in 4: if (p.X.basis * Footing._turn(e)).z.dot(d) > 0.9:
		var how := p.ends.x >> (e * 7) & 127
		return [] if how == 0 else [((how & 31) - 1) % 4, ((how & 31) - 1) / 4, how >> 5]
	return [-1]

## Corners of stone, with either wall laid either way round: what bonds the corner is long in one course and short in the next, and the walls' own stones come up to it in both, on the outer face, neither under it nor far from it.
func _corners() -> void:
	for h in 4: for flip in 4:
		Build.clear()
		var B := Basis(Vector3.UP, h * PI / 2.0)
		for q: Array in [[0, 0, PI * (flip & 1)], [2, 0, 0.0], [-1, -1, PI / 2 + PI * (flip >> 1)], [-1, -3, PI / 2]]:
			var w := B * Vector3(q[0], 0, q[1])
			lay("stoneT", w.x, 0, w.z, q[2] + h * PI / 2.0, 0)
		var at := c + B * Vector3(-1, 0, 0)
		for way: Array in [[B * Vector3(1, 0, 0), B * Vector3(0, 0, 1)], [B * Vector3(0, 0, -1), B * Vector3(-1, 0, 0)]]:
			# how far out the wall stands along its middle line in every course, from the corner on
			var far := []
			for g in 10:
				var row := PackedFloat32Array()
				row.resize(60)
				far.append(row)
			for p in Build.parts:
				var a := p.mesh.surface_get_arrays(0)
				var V: PackedVector3Array = p.X * (a[Mesh.ARRAY_VERTEX] as PackedVector3Array)
				var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]
				var T := PackedVector3Array()      # (along, up, out)
				for w in V: T.append(Vector3((w - at).dot(way[0]), w.y - at.y, (w - at).dot(way[1])))
				for t in range(0, I.size(), 3):
					var x := T[I[t]]
					var y := T[I[t + 1]]
					var z := T[I[t + 2]]
					if maxf(x.z, maxf(y.z, z.z)) < 0.2 or minf(x.x, minf(y.x, z.x)) > 1.2 or maxf(x.x, maxf(y.x, z.x)) < 0.0: continue
					for g in 10:
						var mid: float = lerpf(Masonry.BANDS[g], Masonry.BANDS[g + 1], 0.3)      # not the middle: there are two thin ones on each other here and there
						if minf(x.y, minf(y.y, z.y)) > mid or maxf(x.y, maxf(y.y, z.y)) < mid: continue
						for n in range(maxi(0, floori(minf(x.x, minf(y.x, z.x)) / 0.02)), mini(59, ceili(maxf(x.x, maxf(y.x, z.x)) / 0.02)) + 1):
							var q := Vector2(n * 0.02, mid)
							var d := (y.x - x.x) * (z.y - x.y) - (z.x - x.x) * (y.y - x.y)
							if absf(d) < 1e-7: continue
							var u := ((q.x - x.x) * (z.y - x.y) - (z.x - x.x) * (q.y - x.y)) / d
							var v := ((y.x - x.x) * (q.y - x.y) - (q.x - x.x) * (y.y - x.y)) / d
							if u >= 0.0 and v >= 0.0 and u + v <= 1.0: far[g][n] = maxf(far[g][n], x.z + (y.z - x.z) * u + (z.z - x.z) * v)
			for g in 10:
				var hole := 0
				var most := 0
				for n in 60:
					hole = hole + 1 if far[g][n] < 0.24 else 0
					most = maxi(most, hole)
				want(most <= 5, "turned %d, %d, course %d: no hole between the corner's stone and the wall's own: %.2f" % [h, flip, g, most * 0.02])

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

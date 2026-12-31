extends SceneTree
## The rules of building tried without a picture: a house from floor to ridge, what holds and what falls, what he looks at and what he means, saving.
##   sh tools/test.sh build_test          (why: tells what spoke for each place where the wrong one was taken)
## What the browser version's tools/demo_house.js, test_build.js, test_corners.js, test_roof.js and test_snap.js tried, from the same places.

const W := 2.8
const H := PI / 2
var bad := 0
var good := 0
var eye := Vector3.ZERO
var him := Vector3.ZERO
var was: Snap.Ghost

func _initialize() -> void:
	run.call_deferred()

func ok(what: String, yes: bool, more := "") -> void:
	if yes: good += 1
	else:
		bad += 1
		print("  !! ", what, "  ", more)

func run() -> void:
	Land.start(Data.info("info.json"), Node3D.new())
	var main := Node3D.new()
	root.add_child(main)
	Build.start(main)
	holds()
	walks()
	saves()
	looking()
	corners(1)
	corners(0)
	rafters()
	fits()
	many()
	print("BUILD: %d right, %d wrong" % [good, bad])
	quit(1 if bad else 0)

# ---------------------------------------------------------------- a small house, all of it by its numbers

func house(X := 14.0, Z := 20.0) -> float:
	Build.clear()
	var L := House.small(X, Z)
	for q: Array in L: ok("the house: %s at %.1f %.1f" % [q[0], q[1] - X, q[3] - Z], Build.place(q[0], q[1], q[2], q[3], q[4]) != null)
	return L[0][2]

func at(x: float, y: float, z: float) -> Build.Piece:
	for p in Build.parts:
		if p.at.distance_to(Vector3(x, y, z)) < 0.05: return p
	return null

func count(k: String) -> int:
	var n := 0
	for p in Build.parts:
		if p.k == k: n += 1
	return n

func holds() -> void:
	var y := house()
	var firm := {}
	for p in Build.parts: firm[p.k] = roundi(p.h)
	print("  held: ", firm)
	ok("the ridge is less firm than the wall", firm.ridge < firm.daub, str(firm))
	var n := Build.parts.size()
	ok("the others see as many", Build.pieces.size() == n and Build.pieces[3].k == Build.parts[3].k)
	Build.take(at(12, y, 20))
	ok("one wall gone, the rest stands", Build.parts.size() == n - 1, "%d of %d" % [Build.parts.size(), n - 1])
	for p: Build.Piece in Build.parts.duplicate():
		if Build.of(p) != null and (p.K.fam == "W" or p.k == "post"): Build.take(p.d)
	ok("no wall, no roof", count("roof") + count("ridge") + count("gable") + count("beam") + count("postS") == 0, "%d roofs, %d ridges, %d gables" % [count("roof"), count("ridge"), count("gable")])
	ok("the floors stay", count("floor") == 6)
	ok("what stands on them stays", count("bed") == 1 and count("table") == 1)
	var falls := Build._falls.size()
	ok("what came down is falling", falls >= 15, str(falls))
	for i in 600: Build.tick(1.0 / 60.0)
	ok("and it is over in ten seconds", Build._falls.is_empty(), str(Build._falls.size()))
	Build.clear()
	var g := Land.height(-24.0, 36.0)
	for q in [[-1, -1], [1, -1], [1, 1], [-1, 1]]: Build.place("post", -24.0 + q[0], g, 36.0 + q[1])
	var f := Build.place("floor", -24, g + W, 36)
	ok("a floor stands on four posts", f != null)
	var bed := Build.place("bed", -24, g + W, 36)
	ok("a bed stands on it", bed != null)
	ok("nothing stands in the air", Build.place("floor", -24, g + W + 3, 36) == null)
	Build.take(f)
	ok("the bed falls with its floor", count("bed") == 0)
	var c := Build.place("claim", -24, g, 40)
	var d := Build.turn_into(c.d, "claim2")
	ok("a stone is carved where it stands", d.k == "claim2" and Build.pieces.has(d) and count("claim") == 0)

func walks() -> void:
	var y := house()
	ok("he stands on the floor", absf(Build.deck(14, 20, y) - y) < 0.1, str(Build.deck(14, 20, y) - y))
	ok("on the roof only from up there", Build.deck(13, 20, y) < y + 0.5 and Build.deck(13, 20, y + W + 1.2) > y + W, str(Build.deck(13, 20, y + W + 1.2) - y))
	var c := Build.ceiling(13, 20, y)
	ok("the roof is over his head", c > y + 2 and c < y + 5, str(c - y))
	ok("the sky is outside", Build.ceiling(8, 20, y) > 1e8)
	ok("a wall is a wall", Build.within(12, y + 1, 20.3))
	ok("and the room is not", not Build.within(13, y + 1.5, 20.3))
	var s := Build.sight(Vector3(13, y + 1.5, 20), Vector3(-1, 0, 0), 8)
	ok("the eye stops at the wall", s > 0.6 and s < 1.0, str(s))
	var d: Variant = Build.door(13, y, 23)
	ok("the door is found", d != null)
	var p := Build.of(d)
	var had := p.walls.size()
	Build.swing(d)
	for i in 120: Build.tick(1.0 / 60.0)
	ok("it swings open", d.open == 1 and p.swung == 1.0 and p.walls.size() == had, "%s %s" % [d.open, p.swung])
	ok("no grass under the floor", Build.covers(14, 20) and not Build.covers(14, 30))
	Build.clear()
	# a door taken down while it stands open takes its leaf with it, wherever it stood
	var stay := 0
	var stood := 0
	for i in 40:
		var x := 9.0 + (i % 8) * 0.7
		var z := 17.0 + (i / 8) * 0.8
		var q := Build.of(Build.place("gate" if i % 4 == 0 else "door", x, maxf(y, Land.height(x, z) + 0.1), z, i * PI / 4.0))
		if q == null: continue      # (no room there)
		stood += 1
		var rows := q.walls.duplicate()
		if i % 3: Build.swing(q)
		if i % 3 == 2: Build.swing(q)
		Build.take(q)
		for L: Array in Things._wall_cells.values():
			if L.any(func(w: Array) -> bool: return rows.any(func(o: Array) -> bool: return is_same(o, w))): stay += 1
	ok("an open door taken down leaves nothing in the way", stay == 0 and stood > 25, "%d places, %d doors stood" % [stay, stood])
	var g := Land.height(-24.0, 36.0) + 0.1
	Build.place("found", -24, g, 36)
	Build.place("stair", -24, g, 38)
	var up := 0.0
	for i in 20: up = maxf(up, Build.deck(-24, 39 - i * 0.1, g + i * W / 20.0))
	ok("the stair climbs", up > g + 1.5, str(up - g))

func saves() -> void:
	house()
	var n := Build.parts.size()
	var t: Array = JSON.parse_string(JSON.stringify(Build.save()))
	var firm := {}
	for p in Build.parts: firm["%s%.1f%.1f%.1f" % [p.k, p.x, p.y, p.z]] = p.h
	Build.load_saved(t)
	ok("all of it is read again", Build.parts.size() == n, "%d of %d" % [Build.parts.size(), n])
	var off := 0
	for p in Build.parts:
		if absf(firm.get("%s%.1f%.1f%.1f" % [p.k, p.x, p.y, p.z], -1.0) - p.h) > 0.1: off += 1
	ok("held as firmly as before", off == 0, "%d otherwise" % off)
	Build.load_saved(Build.arnors_roof())
	ok("Arnor's roof whole", Build.lacks().is_empty() and Build.parts.size() == 20 and Build.framed(Build.pieces[4]))

# ---------------------------------------------------------------- looking

## The eye behind him, a little above, as in play, turned so that the middle of the picture is at a place.
func look(x: float, y: float, z: float, back := 5.0) -> Snap.Sight:
	var to := Vector3(x, y, z)
	var head := him + Vector3(0, 1.62, 0)
	var d := (to - head).normalized()
	for i in 12:
		eye = head - d * back
		eye.y = maxf(eye.y, Land.height(eye.x, eye.z) + 0.55)
		d = (to - eye).normalized()
	return Build.look(eye, d, him, 8.0)

func stand(x: float, z: float) -> void:
	him = Vector3(x, Build.floor_at(x, z, Land.height(x, z)), z)

func ghost(k: String, to: Vector3, back := 5.0, a: Variant = null, row: Build.Piece = null) -> Snap.Ghost:
	var s := look(to.x, to.y, to.z, back)
	var d := (to - eye).normalized()
	was = Build.aim(k, s, eye, d, him, a, false, was, row)
	return was

func want(what: String, k: String, to: Vector3, ex: Vector3, a := NAN, two := false, back := 5.0) -> void:
	var g := ghost(k, to, back)
	var yes := g != null and g.h > 0.0 and g.at().distance_to(ex) < 0.25
	if yes and not is_nan(a): yes = absf(sin(g.a - a)) < 0.05 if two else absf(sin((g.a - a) / 2.0)) < 0.05
	ok(what, yes, "got %s a %.2f h %.0f held %s, wanted a %.2f" % [g.at() - ex, g.a, g.h, g.held, a] if g else "nothing")
	if not yes and OS.get_cmdline_user_args().has("why"): why(ex, a)
	var p := Build.place(k, ex.x, ex.y, ex.z, a if not is_nan(a) else g.a)
	ok(what + ": laid", p != null)

func why(ex: Vector3, a: float) -> void:
	for q: Snap.Place in Snap._pool.values():
		if q.seen == Snap._look_no and q.e < 2.5 and q.version == Build.version: print("      %s a %.2f e %.2f of it %.2f taken %s h %.0f%s" % [q.at - ex, q.a, q.e, q.good, q.taken, q.h, "   <- meant" if q.at.distance_to(ex) < 0.05 and absf(sin((q.a - a) / 2.0)) < 0.05 else ""])

## A house laid by looking, from outside: every piece must be the one he means.
func looking() -> void:
	Build.clear()
	was = null
	var X := -24.0
	var Z := 36.0
	stand(X, Z + 6)
	var g := ghost("floor", Vector3(X, Land.height(X, Z), Z))
	var p := Build.place(g.k, g.x, g.y, g.z, g.a)
	ok("the first floor lies where he looks", p != null and p.at.distance_to(Vector3(X, p.y, Z)) < 0.3)
	if p == null: return
	var a0 := p.a
	var o := p.at
	var A := func(x: float, y: float, z: float) -> Vector3: return o + Basis(Vector3.UP, a0) * Vector3(x, y, z)
	want("floor right, looking at the ground there", "floor", A.call(2, -.1, 0), A.call(2, 0, 0))
	want("floor behind", "floor", A.call(0, -.1, -2), A.call(0, 0, -2))
	want("floor behind right", "floor", A.call(2, -.1, -2), A.call(2, 0, -2))
	want("back wall, looking at the floor's edge", "wall", A.call(0, 0, -2.95), A.call(0, 0, -3), a0, true)
	want("back wall 2, looking where it will stand", "wall", A.call(2, 1.4, -3), A.call(2, 0, -3), a0, true)
	want("left wall, floor's edge", "wall", A.call(-.95, 0, -2), A.call(-1, 0, -2), a0 + H, true)
	want("left wall 2", "window", A.call(-1, 1, 0), A.call(-1, 0, 0), a0 + H, true)
	want("right wall", "wall", A.call(3, 1, -2), A.call(3, 0, -2), a0 + H, true)
	want("right wall 2", "wall", A.call(3, .4, 0), A.call(3, 0, 0), a0 + H, true)
	want("front door", "door", A.call(0, .02, .95), A.call(0, 0, 1), a0, true)
	want("front wall", "wall", A.call(2, .8, 1), A.call(2, 0, 1), a0, true)
	var q: Vector3 = A.call(1, 0, 8)
	stand(q.x, q.z)
	want("front gable left, looking over the wall", "gable", A.call(.2, W + .4, 1), A.call(0, W, 1))
	want("front gable right", "gable", A.call(1.8, W + .4, 1), A.call(2, W, 1))
	q = A.call(-6, 0, 0)
	stand(q.x, q.z)
	want("roof left front, looking at the wall's top", "roof", A.call(-1, W + .1, 0), A.call(0, W, 0), a0 - H)
	want("roof left back", "roof", A.call(-1, W + .2, -2), A.call(0, W, -2), a0 - H)
	q = A.call(8, 0, 0)
	stand(q.x, q.z)
	want("roof right front", "roof", A.call(3, W + .1, 0), A.call(2, W, 0), a0 + H)
	want("roof right back, looking at its middle", "roof", A.call(2, W + 1, -2), A.call(2, W, -2), a0 + H)
	want("ridge", "ridge", A.call(1, W + 2, 0), A.call(1, W + 2, 0), a0 + H, true)
	want("ridge 2", "ridge", A.call(1, W + 2, -2), A.call(1, W + 2, -2), a0 + H, true)
	q = A.call(0, 0, -9)
	stand(q.x, q.z)
	want("back gable", "gable", A.call(.2, W + .4, -3), A.call(0, W, -3))
	want("back gable 2", "gable", A.call(1.8, W + .4, -3), A.call(2, W, -3))
	# a fence goes on toward where he looks
	Build.clear()
	was = null
	stand(X, Z + 5)
	g = ghost("fence", Vector3(X, Land.height(X, Z) + 0.4, Z))
	p = Build.place("fence", g.x, g.y, g.z, g.a)
	ok("a fence stands in the open", p != null)
	var end := p.X * Vector3(1, 0, 0)
	var far := end + Vector3(1.4, 0, 1.4)
	far.y = Land.height(far.x, far.z)
	g = ghost("fence", far)
	ok("the next goes on from its end toward where he looks", g.held and g.h > 0 and Vector2(g.x - end.x, g.z - end.z).normalized().dot(Vector2(1, 1).normalized()) > 0.95, "%s h %.0f" % [g.at() - end, g.h])

## A house with an L in it, its roof with two hips and two valleys: from outside and from the floor within.
func corners(turf: int) -> void:
	Build.clear()
	was = null
	var X := -24.0
	var Z := 36.0
	var y0 := Land.height(X, Z) + 0.7
	var A := func(x: float, y: float, z: float) -> Vector3: return Vector3(X + x * 2, y0 + y, Z + z * 2)
	var put := func(k: String, x: float, z: float, a: float) -> void:
		var v: Vector3 = A.call(x, 0, z)
		ok("the L: %s at %.1f %.1f" % [k, x, z], Build.place(k, v.x, v.y, v.z, a) != null)
	Build.place("post", X - 1, y0 - 2.6, Z + 1)
	for q in [[0, 0], [1, 0], [0, -1], [1, -1], [0, -2], [1, -2], [0, -3], [1, -3], [2, -2], [3, -2], [2, -3], [3, -3]]: put.call("found", q[0], q[1], 0)
	put.call("door", 0, .5, 0)
	put.call("daub", 1, .5, 0)
	for z in [0, -1, -2, -3]: put.call("window" if z == -1 else "daub", -.5, z, H)
	for z in [0, -1]: put.call("daub", 1.5, z, H)
	put.call("window", 2, -1.5, 0)
	put.call("daub", 3, -1.5, 0)
	put.call("daub", 3.5, -2, H)
	put.call("daub", 3.5, -3, H)
	for x in [0, 1, 2, 3]: put.call("daub", x, -3.5, 0)
	var kind := {"roof": "roofT", "roofO": "roofTO", "roofI": "roofTI"}
	for q in [["roofO", 0, 0, -H, -2.5, 2.5], ["roofO", 1, 0, 0, 3.4, 2.5], ["roof", 0, -1, -H, -3.6, -1], ["roof", 1, -1, H, 4, -.2], ["roofI", 1, -2, 0, 3.2, 1], ["roof", 0, -2, -H, -3.6, -2],
			["roof", 0, -3, -H, -3.6, -3], ["roof", 2, -2, 0, 2, 1.6], ["roofO", 3, -2, 0, 6, .5], ["roofI", 1, -3, H, 1, -7.2], ["roof", 2, -3, PI, 2, -7], ["roofO", 3, -3, H, 6.4, -5.6]]:
		var from: Vector3 = A.call(q[4], 0, q[5])
		stand(from.x, from.z)
		var k: String = kind[q[0]] if turf else q[0]
		want("%s %s,%s" % [k, q[1], q[2]], k, A.call(q[1], W + 1, q[2]), A.call(q[1], W, q[2]), q[3])
	for q in [[.5, -1, H], [.5, -2, H], [.5, -3, H], [2, -2.5, 0]]:
		him = A.call(q[0] + (.35 if q[2] else 0.0), .05, q[1] + (0.0 if q[2] else .35))
		want("ridge %s,%s from the floor" % [q[0], q[1]], "ridge", A.call(q[0], W + 2, q[1]), A.call(q[0], W + 2, q[1]), q[2], true, 1.0)
	var q2: Vector3 = A.call(1, 0, -7)
	stand(q2.x, q2.z)
	want("gable", "gable", A.call(-.1, W + .4, -3.5), A.call(0, W, -3.5))
	want("gable 2", "gable", A.call(1.1, W + .4, -3.5), A.call(1, W, -3.5))

## Arnor's bare rafters: twenty places, each found from the yard.
func rafters() -> void:
	Build.clear()
	was = null
	ok("his roof lacks 20", Build.lacks().size() == 20, str(Build.lacks().size()))
	var i := 0
	for s in [-1, 1]:
		var L := Build.lacks().filter(func(f): return f.k == "roof" and f.s == s)
		L.sort_custom(func(a, b): return a.y < b.y - 0.1 or absf(a.y - b.y) < 0.1 and a.z < b.z)
		for f in L:
			stand(s * 8.5, f.z + (i % 3 - 1) * 1.2)
			i += 1
			var g := ghost("roof", Vector3(f.x + s * .2, f.y + 1, f.z))
			ok("his roof %d %d %.1f" % [s, f.i, f.y], g.held and g.at().distance_to(Vector3(f.x, f.y, f.z)) < 0.1 and cos(g.a - f.a) > 0.98, str(g.at() - Vector3(f.x, f.y, f.z)))
			Build.place("roof", f.x, f.y, f.z, f.a)
	ok("nothing lacks", Build.lacks().is_empty())
	Build.clear()
	ok("fill() lays it whole", Build.fill() == 20 and Build.lacks().is_empty())

## What is laid where there is less room than it needs is cut to fit; a roof closes over the top; a floor on posts stands level on a slope.
func fits() -> void:
	Build.clear()
	was = null
	var X := -24.0
	var Z := 36.0
	var y := House._over(X, Z, 6) + 0.16
	var put := func(k: String, x: float, h: float, z: float, a := 0.0) -> Build.Piece:
		var K: Build.Kind = Build.KIND[k]
		var at_ := Vector3(X + x, y + h, Z + z)
		var c := Fit.at(K, at_, a, Build.near(at_.x, at_.z, 3.2))
		return null if c == Fit.NO else Build.place(k, at_.x, at_.y, at_.z, a, 0, c)
	# a floor five metres wide, walls round it, a roof over it
	for z in [-1, 1]:
		for x in [-1.5, 0.5]: put.call("floor", x, 0, z)
	var f: Build.Piece = put.call("floor", 2.5, 0, 1)
	ok("a floor in the open is whole", f != null and f.K.cut == null)
	Build.take(f.d)
	for z in [-1, 1]: put.call("daub", 2.5, 0, z, H)
	put.call("found", 4.0, 0, 1)
	put.call("found", 4.0, 0, -1)
	f = put.call("floor", 2.5, 0, 1)
	ok("a floor fills what is left between two", f != null and f.K.cut != null and absf(f.K.dx - 0.75) < 0.01, str(f.K.cut.row() if f and f.K.cut else 0))
	ok("nothing more fits there", Fit.at(Build.KIND.floor, f.at + Vector3(0.1, 0, 0), 0.0, Build.near(f.x, f.z, 3.2)) == Fit.NO)
	Build.clear()
	y = House._over(X, Z, 6) + 0.16
	for z in [-1, 1]:
		for x in [-2, 0, 2]: put.call("floor", x, 0, z)
		for q in [-3, 3]: put.call("daub", q, 0, z, H)
		put.call("roof", 2, 2.8, z, H)
		put.call("roof", -2, 2.8, z, -H)
	var r: Build.Piece = put.call("roof", 0, 4.8, 1, H)
	ok("a roof between two closes both ways", r != null and r.K.corner == 3 and absf(r.K.up - 1.0) < 0.02 and r.h > 0.0, str(r.K.cut.row() if r and r.K.cut else 0))
	for x in [-2, 0, 2]:
		var w: Build.Piece = put.call("daub", x, 2.8, 2)
		ok("a wall goes up under the roof at %d" % x, w != null and w.K.cut != null, str(w.K.cut.row() if w and w.K.cut else 0))
		if w == null: continue
		for u: float in [-0.9, 0.0, 0.9]:
			var top: float = w.K.cut.high(u) if w.K.cut else 2.8
			var under := 3.0 - absf(x + u)
			ok("  as high as the roof at %.1f" % (x + u), absf(top - under) < 0.06, "%.2f, not %.2f" % [top, under])
	var had := Build.save()
	Build.load_saved(JSON.parse_string(JSON.stringify(had)))
	ok("a save keeps the cuts", JSON.stringify(Build.save()) == JSON.stringify(had) and had.any(func(q: Array) -> bool: return q.size() > 6))
	# a shed two metres wide: the two slopes meet halfway
	Build.clear()
	Build.place("post", X + 1, y - 2.6, Z + 1)
	put.call("floor", 0, 0, 0)
	for q in [-1, 1]: put.call("daub", q, 0, 0, H)
	put.call("roof", 0, 2.8, 0, H)
	var s2: Build.Piece = put.call("roof", 0, 2.8, 0, -H)
	ok("two slopes over one narrow shed meet halfway", s2 != null and s2.K.cut != null and absf(s2.K.s[2].y - 1.0) < 0.02 and Build.parts.filter(func(p: Build.Piece) -> bool: return p.k == "roof" and p.K.cut != null).size() == 2)
	# down a slope
	Build.clear()
	was = null
	var steep := Vector3.ZERO
	for i in 4000:
		var q := Vector2(-20, 20) + Vector2.from_angle(i * 2.4) * sqrt(i) * 2.0
		var rise := absf(Land.height(q.x + 2, q.y) - Land.height(q.x - 2, q.y))
		if Land.coast(q.x, q.y) > 5.0 and rise > 1.6 and rise < 3.0:
			steep = Vector3(q.x, 0, q.y)
			break
	ok("there is a slope", steep != Vector3.ZERO)
	var top := maxf(Land.height(steep.x - 2, steep.z), Land.height(steep.x + 2, steep.z)) + 0.4
	var L: Array[Build.Piece] = []
	for x in [-2, 0, 2]:
		var p := Build.place("floorP", steep.x + x, top, steep.z)
		ok("a floor on posts stands at %d" % x, p != null and p.h > 99.0)
		if p: L.append(p)
	var posts := 0
	for p in L: for q in p.deep: posts += 1 if q > 0.0 else 0
	ok("its corners share their posts", posts == 8, str(posts))
	for p in L: for i in 4:
		var w := p.X * Build.POSTS[i]
		ok("  a post reaches the ground", p.deep[i] == 0.0 or absf(w.y - p.deep[i] - Land.height(w.x, w.z)) < 0.14, "%.2f" % p.deep[i])
	Build.take(L[0].d)
	posts = 0
	for p in L.slice(1): for q in p.deep: posts += 1 if q > 0.0 else 0
	ok("the first gone, the next has its own", posts == 6, str(posts))

## Hundreds of pieces: how long the ghost takes among them, the laying, a piece taken from under it all.
func many() -> void:
	Build.clear()
	was = null
	var L := House.great(-24.0, 36.0)
	var X := -24.0
	var Z := 36.0
	var y: float = L[0][2]
	var t := Time.get_ticks_usec()
	var lost := {}
	for q: Array in L:
		if Build.place(q[0], q[1], q[2], q[3], q[4]) == null: lost[q[0]] = lost.get(q[0], 0) + 1
	print("  would not stand: ", lost)
	print("  %d pieces laid in %.0f ms" % [Build.parts.size(), (Time.get_ticks_usec() - t) / 1000.0])
	var sum := 0.0
	him = Vector3(X, y, Z)
	for k: String in ["wall", "floor", "roof", "roofO", "post", "beam"]:
		var most := 0.0
		var first := 0.0
		for i in 120:
			var a := i * 0.0525
			var d := Vector3(sin(a), -0.12, cos(a)).normalized()
			eye = him + Vector3(0, 1.62, 0) - d * 5.0
			var u := Time.get_ticks_usec()
			var s := Build.look(eye, d, him, 8.0)
			was = Build.aim(k, s, eye, d, him, null, false, was, null)
			var ms := (Time.get_ticks_usec() - u) / 1000.0
			if i == 0: first = ms
			else: most = maxf(most, ms)
			sum += ms / 720.0
		print("    ghost of %s: the first %.1f ms, then at most %.1f" % [k, first, most])
	print("    middle %.2f ms" % sum)
	t = Time.get_ticks_usec()
	for i in 1000: Build.deck(X + (i % 20) - 10, Z + (i / 50.0) - 10, y)
	print("    deck %.4f ms" % ((Time.get_ticks_usec() - t) / 1e6))
	t = Time.get_ticks_usec()
	for i in 200: Build.sight(him + Vector3(0, 1.6, 0), Vector3(sin(i), 0.1, cos(i)).normalized(), 6.0)
	print("    sight %.3f ms" % ((Time.get_ticks_usec() - t) / 2e5))
	t = Time.get_ticks_usec()
	Build.place("wall", X - 11, y + W * 3, Z - 12, 0)
	print("    one laid: %.2f ms" % ((Time.get_ticks_usec() - t) / 1000.0))
	t = Time.get_ticks_usec()
	Build.take(Build.parts[200])
	print("    one taken: %.2f ms" % ((Time.get_ticks_usec() - t) / 1000.0))
	ok("the ghost is found in time", sum < 4.0, "%.1f ms" % sum)

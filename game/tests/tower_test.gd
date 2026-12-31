extends Bot
## A round tower as he builds it (Robin, 2026-12-31: "Try to think what would improve castle builds"): eight walls round, laid by looking and pressing, each notch of the wheel and each press counted; the next storey, its floors, a roof over it;
## what is cut to eight sides kept by a save, walked on and stood under.
##   T=170 L=900 GODOT="--fixed-fps 60 --headless" LIGHT=1 sh tools/run.sh ground=build bot=tower_test most=160 [part=hand,...] [why=1]

const R8 := 2.41421356      ## from the middle of a tower with eight sides to its walls
const W := 2.8

var c := Vector3.ZERO
var looks := 0
var notches := 0
var presses := 0

func play() -> void:
	c = Grounds.spot(0.0, 20.0)
	for q: String in str(main.args.get("part", "hand")).split(","):
		Build.clear()
		Looks.chosen = {}
		await call("_" + q)
		await step(4)

func told() -> String:
	var g := Builder.ghost
	return "%s at %s turned %.0f, %s: %s" % [g.k, (g.at() - c).snapped(Vector3.ONE * 0.01), rad_to_deg(g.a), Builder.state, Builder.why] if g else "nothing"

func see(to: Vector3) -> void:
	for i in 40:
		await step()
		var o: Vector3 = main.cam.global_position
		var d: Vector3 = -main.cam.global_basis.z
		var w := (to - o).normalized()
		var dy := wrapf(atan2(w.x, w.z) - atan2(d.x, d.z), -PI, PI)
		var dp := asin(w.y) - asin(d.y)
		main.view.yaw += dy * 0.8
		main.view.pitch = clampf(main.view.pitch - dp * 0.8, -1.05, 1.45)
		if absf(dy) < 0.003 and absf(dp) < 0.003: break
	await step(3)

func turn(alt := true) -> void:
	for on in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_WHEEL_UP
		e.pressed = on
		e.alt_pressed = alt
		get_viewport().push_input(e, true)
	notches += 1
	await step(4)

func right(k: String, at: Vector3, a: float) -> bool:
	var g := Builder.ghost
	return g != null and Builder.state == "good" and g.at().distance_to(at) < 0.12 and absf(sin((g.a - a) * Build.KIND[k].alike / 2.0)) < 0.05

## He lays one piece: goes and looks (from: where he stands; none: some steps off from it, on the side away from the middle), turns it if it does not lie right by itself, presses. False: it never came.
func lay(k: String, at: Vector3, a: float, from: Variant = null, look_ : Variant = null) -> bool:
	if Builder.k != k: Builder.choose(k)
	var K: Build.Kind = Build.KIND[k]
	var X := Transform3D(Basis(Vector3.UP, a), at)
	var to: Vector3 = look_ if look_ != null else X * K.line_a.lerp(K.line_b, 0.4)
	var away := ((at - c) * Vector3(1, 0, 1)).normalized()
	for go in 4:
		var s: Vector3 = from if from != null else c + away.rotated(Vector3.UP, [0.0, 0.5, -0.5, 0.0][go]) * [6.5, 6.5, 6.5, 8.5][go]
		if from == null: s.y = Land.height(s.x, s.z)
		h().place(s, atan2(to.x - s.x, to.z - s.z))
		main.view.y = NAN
		await see(to)
		looks += 1
		if main.args.has("why"): say("     look %d for %s at %s turned %.0f: %s" % [go, k, (at - c).snapped(Vector3.ONE * 0.01), rad_to_deg(a), told()])
		for n in 5:
			if right(k, at, a): break
			if n < 4: await turn()
		if right(k, at, a): break
		if from != null: break
	if not right(k, at, a): return false
	click()
	presses += 1
	await step(6)
	return Build.parts.any(func(p: Build.Piece) -> bool: return p.k == k and p.at.distance_to(at) < 0.13)

func side(i: int, y := 0.0) -> Vector3: return c + Vector3(sin(TAU * i / 8.0) * R8, y, cos(TAU * i / 8.0) * R8)

func tell(what: String, n: int, of_: int) -> void:
	say("== %s: %d of %d laid; %d looks, %d notches of the wheel, %d presses" % [what, n, of_, looks, notches, presses])
	looks = 0
	notches = 0
	presses = 0

func _hand() -> void:
	c.y = Land.height(c.x, c.z)
	if not main.hands.build: main.building(true, "floor")
	for high in 3:
		var n := 0
		for i in 8:
			var at := side(i, W * high)
			if i == 0 and high == 0:      # the first, in the open: laid by its number, and the others go by it
				Build.place("stoneT", at.x, at.y, at.z, 0.0)
				c.y = Build.parts[0].y
				n += 1
				continue
			if await lay("stoneT", at, TAU * i / 8.0): n += 1
			elif Build.place("stoneT", at.x, at.y, at.z, TAU * i / 8.0) == null: say("!! it does not stand by its number: %d in storey %d" % [i, high])
		tell("storey %d" % (high + 1), n, 8)

## A tower stood up by its numbers: so many storeys, at a place; doors, windows: storey * 8 + side.
func tower(at: Vector3, high: int, k := "stoneT", v := 0, doors := [], windows := []) -> void:
	for y in high: for i in 8:
		var n: int = y * 8 + i
		var q := at + side(i, W * y) - c
		var kind := "door" if n in doors else "window" if n in windows else k
		if Build.place(kind, q.x, q.y, q.z, TAU * i / 8.0, 0, null, v if kind == k else 2 if kind == "window" and k == "stoneT" else 0) == null: say("!! the %s in storey %d, side %d does not stand" % [kind, y, i])

## A piece as the game itself would fit it there; null: there is no room.
func fitted(k: String, at: Vector3, a: float, v := -1) -> Build.Piece:
	var cut := Fit.at(Build.KIND[k], at, a, Build.near(at.x, at.z, 3.2))
	if cut == Fit.NO: return null
	return Build.place(k, at.x, at.y, at.z, a, 0, cut, v)

const TILES := [Vector2(0, 1), Vector2(-1, 1), Vector2(1, 1), Vector2(0, 0), Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(-1, -1), Vector2(1, -1)]

func boards(at: Vector3, y: float, k := "floor", but := []) -> float:
	var a := 0.0
	for t: Vector2 in TILES:
		if t in but: continue
		var p := fitted(k, at + Vector3(t.x * 2.0, y, R8 - 3.0 + t.y * 2.0), 0.0)
		if p == null: say("!! no room for the %s at %s, %.1f up" % [k, t, y])
		else: a += Askew._area(Askew.outline(p.K))
	return a

const WHOLE := 8.0 * R8      ## what eight sides of two metres lie round

func _floors() -> void:
	c.y = Land.height(c.x, c.z) + 0.2
	tower(c, 2)
	for y: float in [0.0, W, W * 2]:
		var a := boards(c, y)
		want(absf(a - WHOLE) < 0.05, "%.1f up: floors over all of it and no more: %.2f of %.2f m2" % [y, a, WHOLE])
		var n := 0
		for i in 400:
			var r := 2.35 * sqrt((i + 0.5) / 400.0)
			var w := c + Vector3(sin(i * 2.4) * r, 0, cos(i * 2.4) * r)
			if absf(Build.deck(w.x, w.z, c.y + y + 0.2) - c.y - y) > 0.02: n += 1
		want(n == 0, "and one stands on all of it: %d places of 400 are open" % n)
		for i in 16:
			var w := c + Vector3(sin(i * TAU / 16.0), 0, cos(i * TAU / 16.0)) * 2.75
			want(Build.deck(w.x, w.z, c.y + y + 0.2) < c.y + y - 0.1, "none of it sticks out past the wall at %d" % i)
	want(not Build.parts.any(func(p: Build.Piece) -> bool: return p.h <= 0.0), "and all of it is held: %d at the least" % Build.parts.reduce(func(m: float, p: Build.Piece) -> float: return minf(m, p.h), 100.0))
	var was: Array = JSON.parse_string(JSON.stringify(Build.save()))
	var L := Build.parts.map(func(p: Build.Piece) -> String: return "%s %s %s" % [p.k, p.at.snapped(Vector3.ONE * 0.01), p.K.cut.row() if p.K.cut != null else []])
	Build.load_saved(was)
	want(L == Build.parts.map(func(p: Build.Piece) -> String: return "%s %s %s" % [p.k, p.at.snapped(Vector3.ONE * 0.01), p.K.cut.row() if p.K.cut != null else []]), "a save keeps every cut")

func eye(name_: String, o: Vector3, to: Vector3) -> void:
	main.free_eye = true
	h().place(c + Vector3(0, 0, -40), 0.0)
	main.cam.look_at_from_position(c + o, c + to)
	await step(20)
	main.cam.look_at_from_position(c + o, c + to)
	RenderingServer.global_shader_parameter_set("uHero", c + Vector3(0, 90, 0))
	await pic(name_)
	main.free_eye = false

func _pics() -> void:
	main.building(false)
	main.hud.visible = false
	Yard.hour = float(main.args.get("clock", 11))
	c = Grounds.spot(0.0, 14.0)
	c.y = Land.height(c.x, c.z) + 0.2
	var was := c
	var L := [["roof", 0], ["roofT", 0], ["roofL", 0]]
	for i in 3:
		var at := was + Vector3(-9.0 + 9.0 * i, 0, 0)
		tower(at, 2, ["stoneT", "stoneT", "daub"][i], [0, 3, 0][i], [0], [8, 10, 12, 14, 9 + 4 * (i % 2)])
		boards(at, 0.0)
		boards(at, W)
		for j in 8:
			var q := at + Vector3(sin(TAU * j / 8.0) * (R8 - 1.0), W * 2, cos(TAU * j / 8.0) * (R8 - 1.0))
			if fitted(L[i][0], q, TAU * j / 8.0) == null: say("!! no room for the %s, side %d" % [L[i][0], j])
	for p in Build.parts: p.pop = 1.0
	c = was
	await eye("roofs", Vector3(1, 1.8, 17), Vector3(0, 4.2, 0))
	await eye("roofs_up", Vector3(4, 13, 12), Vector3(0, 5.0, 0))
	await eye("roof_near", Vector3(-6, 7.6, 6), Vector3(-9, 6.6, 0))
	await eye("roof_top", Vector3(-9, 10.6, 4), Vector3(-9, 7.6, 0))
	await eye("roof_in", Vector3(-9.6, W + 1.2, 1.6), Vector3(-8.6, W + 3.6, -1.6))
	await eye("floor_in", Vector3(-10.4, W + 1.7, 1.6), Vector3(-8.2, W, -1.4))
	await eye("under", Vector3(-10.2, 1.0, 1.4), Vector3(-8.4, W, -1.2))

## The rest of it by hand: a floor over the first storey from within, the next storey, a roof from the ground without, or a breastwork.
func _hand2() -> void:
	c.y = Land.height(c.x, c.z)
	if not main.hands.build: main.building(true, "floor")
	c.y -= 0.04
	tower(c, 1, "stoneT", 0, [0])
	for y: float in [0.09, W]: await _fill("floor", y, Vector3(0.3, 0, -0.3))
	var n := 0
	tower(c + Vector3(0, W, 0), 1)
	for i in 8:
		var a := TAU * i / 8.0
		var at := c + Vector3(sin(a) * (R8 - 1.0), W * 2, cos(a) * (R8 - 1.0))
		if await lay("roof", at, a): n += 1
		else:
			say("     never: the roof at %d: %s" % [i, told()])
			fitted("roof", at, a)
	tell("the roof, from the ground", n, 8)
	for p in Build.parts.duplicate(): if p.k == "roof": Build.take(p)
	for t: Vector2 in TILES: fitted("floor", c + Vector3(t.x * 2.0, W * 2, R8 - 3.0 + t.y * 2.0), 0.0)
	n = 0
	for i in 8:
		if await lay("stoneW", side(i, W * 2), TAU * i / 8.0, c + Vector3(0, W * 2, 0)): n += 1
		else:
			say("     never: the breastwork at %d: %s" % [i, told()])
			Build.place("stoneW", side(i).x, c.y + W * 2, side(i).z, TAU * i / 8.0)
	tell("the breastwork, from its top", n, 8)

## He looks at a hole in a floor and presses, until there is none: how many holes of a hundred places are left, and how much of it all is floored twice.
func _fill(k: String, y: float, from: Vector3) -> void:
	Builder.choose(k)
	var was := Build.parts.size()
	var spots := range(300).map(func(i: int) -> Vector3: return c + Vector3(sin(i * 2.4), 0, cos(i * 2.4)) * 2.2 * sqrt((i + 0.5) / 300.0))
	var open := func() -> Array: return spots.filter(func(w: Vector3) -> bool: return absf(Build.deck(w.x, w.z, c.y + y + 0.3) - c.y - y) > 0.1)
	for go in 20:
		var L: Array = open.call()
		if L.is_empty(): break
		if go == 0: L = [c + Vector3(0, 0, 1.4)]      # the first by a wall
		# the middle of the hole, or of the part of it where it is widest
		var to: Vector3 = L[go % L.size()]
		for i in 3:
			var by := L.filter(func(w: Vector3) -> bool: return Vector2(w.x - to.x, w.z - to.z).length() < 0.9)
			to = by.reduce(func(m: Vector3, w: Vector3) -> Vector3: return m + w, Vector3.ZERO) / by.size()
		to.y = c.y + y
		h().place(Vector3(c.x + from.x, Build.floor_at(c.x + from.x, c.z + from.z, c.y + 0.5), c.z + from.z), atan2(to.x - c.x - from.x, to.z - c.z - from.z))
		main.view.y = NAN
		await see(to)
		looks += 1
		if main.args.has("why"): say("     hole at %s: %s, %s" % [(to - c).snapped(Vector3.ONE * 0.01), told(), Builder.ghost.cut.row() if Builder.ghost and Builder.ghost.cut else ""])
		if Builder.state != "good" or absf(Builder.ghost.y - c.y - y) > 0.3: continue
		click()
		presses += 1
		await step(6)
	var a := 0.0
	for p in Build.parts.slice(was): a += Askew._area(Askew.outline(p.K))
	want(open.call().is_empty() and absf(a - WHOLE) < 0.1, "the floor %.1f up is whole and nowhere double: %d holes, %.2f of %.2f m2" % [y, open.call().size(), a, WHOLE])
	tell("a floor %.1f up, by its holes" % y, Build.parts.size() - was, Build.parts.size() - was)

## As _pics, near: the corners of the eaves, the turf's joints.
func _near() -> void:
	main.building(false)
	main.hud.visible = false
	c = Grounds.spot(0.0, 14.0)
	c.y = Land.height(c.x, c.z) + 0.2
	for i in 2:
		var at := c + Vector3(-4.0 + 8.0 * i, 0, 0)
		tower(at, 1)
		for j in 8: fitted(["roof", "roofT"][i], at + Vector3(sin(TAU * j / 8.0) * (R8 - 1.0), W, cos(TAU * j / 8.0) * (R8 - 1.0)), TAU * j / 8.0)
	for p in Build.parts: p.pop = 1.0
	await eye("near_thatch", Vector3(-1.6, 4.4, 4.6), Vector3(-3.2, 3.1, 2.2))
	await eye("near_turf", Vector3(6.6, 5.6, 4.6), Vector3(4.8, 3.6, 1.6))
	await eye("near_below", Vector3(-1.0, 1.6, 4.6), Vector3(-3.0, 3.0, 2.2))

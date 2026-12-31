extends Bot
## Houses built piece by piece as one who looks and presses builds them, on the building ground: for each piece of a plan he stands where he sees the place, looks there, and what the game would lay of itself is held against
## the plan. It tells how many came right at the first look, at a second a little aside, and which never did.
##   T=290 sh tools/run.sh ground=build bot=yard_house most=260 out=C:/folder [only=small,two,hall,ell,turf,uneven,rock,pier,pond] [why=1]

const W := 2.8
const H := PI / 2
var first := 0
var second := 0
var none := 0
var by_wheel := 0
var at_foot := false      ## last of all he looks at the very place it is to stand at, on the ground if that is near, and then he turns it there with the wheel (tries_hand)

func _foot(K: Build.Kind, at: Vector3) -> Vector3:
	var y: float = at.y + {"W": 0.04, "P": 0.04, "B": -0.3}.get(K.fam, 0.0)
	var bed := Build.bed_at(at.x, at.z)
	return Vector3(at.x, bed if K.fam in ["W", "P", "B"] and absf(y - bed) < 0.4 else y, at.z)

func play() -> void:
	var only: PackedStringArray = str(main.args.get("only", "small,two,hall,ell,turf,uneven,rock,pier,pond")).split(",")
	for part in only:
		Build.clear()
		Builder._deeds = []
		if not main.hands.build: main.building(true, "floor")
		first = 0
		second = 0
		none = 0
		await call("_" + part)
		say("== %s: %d at the first look, %d at a second, %d never" % [part, first, second, none])

func _small() -> void:
	var c := Grounds.spot(0.0, 10.0)
	await raise(House.small(c.x, c.z))
	await around("small", c, 9.0)

func _two() -> void:
	var c := Grounds.spot(0.0, 10.0)
	await raise(two(c.x, c.z))
	# in by the door, up the stair to the upper floor, and he stands there
	var s: Build.Piece = Build.parts.filter(func(p: Build.Piece) -> bool: return p.k == "stair")[0]
	main.building(false)
	var foot := s.X * Vector3(0, 0, 1.7)
	h().place(Vector3(foot.x, s.y, foot.z), s.a + PI)
	main.view.yaw = s.a + PI
	main.view.y = NAN
	await step(10)
	main.hands.k.w = 1.0
	await secs(1.6)
	main.hands.k.w = 0.0
	await step(20)
	want(h().p.y > s.y + W - 0.1, "up the stair to the upper floor: %.2f over the lower" % (h().p.y - s.y))
	await pic("two_up", {"pitch": 0.2, "dist": 3.0})
	main.building(true, "floor")
	await around("two", c, 11.0)

func _hall() -> void:
	var c := Grounds.spot(0.0, 6.0)
	await raise(hall(c.x, c.z))
	await around("hall", c, 14.0)

## A house of two storeys with a stair up through an open place in the upper floor.
static func two(X: float, Z: float) -> Array:
	var y: float = House.small(X, Z)[0][2]
	var L := []
	var P := func(k: String, x: float, h: float, z: float, a := 0.0): L.append([k, X + x, y + h, Z + z, a])
	for x in [-1, 1]: for z in [-2, 0, 2]: P.call("floor", x, 0, z)
	P.call("door", 1, 0, 3)
	P.call("wall", -1, 0, 3)
	for x in [-1, 1]: P.call("wall", x, 0, -3)
	for s in [-1, 1]: for z in [-2, 0, 2]: P.call("window" if z == 0 and s == 1 else "wall", 2 * s, 0, z, H)
	P.call("stair", -1.5, 0, 0.2)      # its head at the edge of the floor to come
	for q in [[1, 2], [1, 0], [1, -2], [-1, -2], [-1, 2]]: P.call("floor", q[0], W, q[1])
	for x in [-1, 1]: for z in [-3, 3]: P.call("window" if z == 3 else "logs", x, W, z)
	for s in [-1, 1]: for z in [-2, 0, 2]: P.call("logs", 2 * s, W, z, H)
	for z in [-3, 3]:
		P.call("gable", 1, 2 * W, z, 0)
		P.call("gable", -1, 2 * W, z, PI)
	for z in [2, 0, -2]:
		P.call("roofT", 1, 2 * W, z, H)
		P.call("roofT", -1, 2 * W, z, -H)
	P.call("rail", -1.0, W, 1.0)
	return L

## A long hall, eight metres wide and twelve long, its roof two pieces up each side.
static func hall(X: float, Z: float) -> Array:
	var y: float = House.small(X, Z)[0][2]
	var L := []
	var P := func(k: String, x: float, h: float, z: float, a := 0.0): L.append([k, X + x, y + h, Z + z, a])
	for z in [5, 3, 1, -1, -3, -5]: for x in [-3, -1, 1, 3]: P.call("floor", x, 0, z)
	for x in [-3, -1, 1, 3]:
		P.call("door" if x == 1 else "daub", x, 0, 6)
		P.call("daub", x, 0, -6)
	for z in [5, 3, 1, -1, -3, -5]: for s in [-1, 1]: P.call("window" if z == 1 else "daub", 4 * s, 0, z, H)
	for z in [4, 0, -4]: for x in [-2, 2]: P.call("post", x, 0, z)
	for z in [4, 0, -4]: for x in [-2, 2]: P.call("postS", x, W, z)
	for z in [5, 3, 1, -1, -3, -5]: for s in [-1, 1]: P.call("roof", 3 * s, W, z, H * s)
	for z in [5, 3, 1, -1, -3, -5]: for s in [-1, 1]: P.call("roof", 1 * s, W + 2, z, H * s)
	for z in [-6, 6]:
		P.call("gable", 3, W, z, 0)
		P.call("gable", -3, W, z, PI)
		for x in [-1, 1]: P.call("wall", x, W, z)      # the middle of the gable end: cut to the slope over it
	return L

func _uneven() -> void:
	var c := Grounds.spot(62.0, 6.0)
	await tp(c.x, c.z + 7.0, c.x, c.z)
	var f := await lay("floorP", c)
	if not want(f != null, "a floor on posts on uneven ground: " + told()): return
	var L := []
	for q in [[1, 0], [0, 1], [1, 1], [-1, 0], [-1, 1]]: L.append(["floorP", q[0] * 2.0, 0.0, q[1] * -2.0, 0.0])
	for x in [-1, 0, 1]:
		L.append(["wall", x * 2.0, 0.0, -3.0, 0.0])
		if x: L.append(["wall", x * 2.0, 0.0, 1.0, 0.0])
	for x in [-1.5, 1.5]: for z in [0, 1]: L.append(["wall", x * 2.0, 0.0, z * -2.0, H])
	await raise(L.map(func(q: Array) -> Array:
		var at := f.X * Vector3(q[1], q[2], q[3])
		return [q[0], at.x, at.y, at.z, f.a + q[4]]), f)
	await around("uneven", f.at, 9.0)

## A house on the big rock: its first floor set where he looks, and raised until all of it is free.
func _rock() -> void:
	var c := Grounds.spot(-40.0, -32.0)
	await tp(c.x, c.z + 9.0, c.x, c.z)
	var top := -1e9
	for i in range(-12, 13): for j in range(-12, 13): top = maxf(top, Bed.top(c.x + i * 0.25, c.z + j * 0.25))
	Builder.choose("floorP")
	await see(Vector3(c.x, Bed.top(c.x, c.z), c.z))
	say("the rock is %.2f high; the floor lies %.2f up: %s" % [top - c.y, Builder.ghost.y - c.y, told()])
	await wheel(ceili((top - Builder.ghost.y) / Builder.NOTCH) + 1)
	await pic("rock_begun")
	click()
	await step(8)
	if not want(Build.parts.size() == 1, "the first floor on the rock: " + told()): return
	var f: Build.Piece = Build.parts[0]
	var L := []
	for q in [[1, 0], [0, 1], [1, 1], [-1, 0], [-1, 1]]: L.append(["floorP", q[0] * 2.0, 0.0, q[1] * -2.0, 0.0])
	for x in [-1, 0, 1]: L.append(["wall", x * 2.0, 0.0, -3.0, 0.0])
	for z in [0, 1]: L.append(["wall", 3.0, 0.0, z * -2.0, H])
	await raise(L.map(func(q: Array) -> Array:
		var at := f.X * Vector3(q[1], q[2], q[3])
		return [q[0], at.x, at.y, at.z, f.a + q[4]]), f)
	await around("rock", f.at, 9.0)

## Out from the beach into the sea, one plank after another, standing on what he has laid.
func _pier() -> void:
	var z := 60.0
	while Land.height(Grounds.at.x, Grounds.at.y + z) > 0.35: z += 0.5
	var c := Grounds.spot(0.0, z)
	await tp(c.x, c.z - 4.0, c.x, c.z)
	var f := await lay("pier", c)
	if not want(f != null, "the first of a pier: " + told()): return
	var out_ := Vector3(0, 0, 1)
	var n := 1
	for i in 7:
		var at := f.at + out_ * 2.0 * (i + 1)
		var stand := f.at + out_ * (2.0 * i - 1.5)
		h().place(Vector3(stand.x, maxf(Build.floor_at(stand.x, stand.z, f.y + 1.0), Land.height(stand.x, stand.z)), stand.z), 0.0)
		main.view.y = NAN
		var p := await lay("pier", Vector3(at.x, f.y, at.z))
		if p != null and p.at.distance_to(at) < 0.1: n += 1
		else: say("   plank %d: %s, meant %s" % [i, told(), (at - Vector3(Grounds.at.x, 0, Grounds.at.y)).snapped(Vector3.ONE * 0.01)])
	first = n
	none = 8 - n
	await pic("pier", {"pitch": 0.35, "dist": 8.0})

## In the pond: a pier and a floor on posts lie clear of the water, a bridge's length over it.
func _pond() -> void:
	var c := Grounds.spot(Yard.POND.x, Yard.POND.y)
	for k: String in ["pier", "floorP"]:
		Build.clear()
		await tp(c.x, c.z + 12.0, c.x, c.z)
		var f := await lay(k, Vector3(c.x, Land.height(c.x, c.z + 8.0), c.z + 8.0))
		if not want(f != null, "%s in the pond: %s" % [k, told()]): continue
		var n := 1
		for i in 6:
			var at := f.at + Vector3(0, 0, -2.0 * (i + 1))
			var s := f.at + Vector3(0, 0, -2.0 * i + 1.0)
			h().place(Vector3(s.x, Build.floor_at(s.x, s.z, f.y + 1.0), s.z), PI)
			main.view.y = NAN
			var p := await lay(k, Vector3(at.x, f.y, at.z))
			if p != null and p.at.distance_to(at) < 0.1: n += 1
			else: say("   %s %d: %s" % [k, i, told()])
		want(n == 7, "%s: seven in a row over the water, %.2f over it: %d" % [k, f.y - Land.fresh(c.x, c.z), n])
		first += n
		await pic("pond_" + k, {"pitch": 0.3, "dist": 8.0})

# ---------------------------------------------------------------- how he builds

func told() -> String:
	var g := Builder.ghost
	return "%s at %s turned %.2f held %s %s: %s" % [g.k, (g.at() - Vector3(Grounds.at.x, 0, Grounds.at.y)).snapped(Vector3.ONE * 0.01), g.a, g.held, Builder.state, Builder.why] if g else "nothing"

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

func wheel(n: int) -> void:
	for i in absi(n):
		for on in [true, false]:
			var e := InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_WHEEL_UP if n > 0 else MOUSE_BUTTON_WHEEL_DOWN
			e.pressed = on
			e.ctrl_pressed = true
			get_viewport().push_input(e, true)
		await step(4)

func lay(k: String, to: Vector3) -> Build.Piece:
	if k != Builder.k: Builder.choose(k)
	await see(to)
	var n := Build.parts.size()
	click()
	await step(8)
	return Build.parts[-1] if Build.parts.size() > n else null

func right(q: Array) -> bool:
	var g := Builder.ghost
	if g == null or Builder.state != "good": return false
	return g.at().distance_to(Vector3(q[1], q[2], q[3])) < 0.12 and absf(sin((g.a - q[4]) * Build.KIND[q[0]].alike / 2.0)) < 0.05

## The places he might stand to see a point of a piece: round the house on the ground, and on a floor within.
func stands(at: Vector3) -> Array:
	var o := []
	for r: float in [5.0, 7.0, 3.0]:
		for i in 8:
			var x := at.x + sin(i * PI / 4.0 + 0.2) * r
			var z := at.z + cos(i * PI / 4.0 + 0.2) * r
			var ground := Land.height(x, z)
			o.append(Vector3(x, ground, z))
			var d := Build.deck(x, z, at.y + 0.6)
			if d > ground + 0.6 and d < at.y + 0.7: o.append(Vector3(x, d, z))
	var from: Vector3 = h().p      # the nearest to where he is first: nobody runs round the house for each piece
	o.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.distance_to(from) < b.distance_to(from))
	return o

## And close to it, for a stair within a tower: nobody lays one from outside, over its walls.
func close_by(at: Vector3) -> Array:
	var o := []
	for i in 8:
		var x := at.x + sin(i * PI / 4.0 + 0.2) * 1.7
		var z := at.z + cos(i * PI / 4.0 + 0.2) * 1.7
		var d := Build.deck(x, z, at.y + 0.6)
		o.append(Vector3(x, d if d > Land.height(x, z) + 0.1 and d < at.y + 0.7 else Land.height(x, z), z))
	return o

## What lay loose on the ground lies where the ground had it, a hand higher or lower than the plan says; it is set to the plan's number, or all that joins on to it would be off by as much and be counted as never come.
func to_plan(p: Build.Piece, q: Array) -> void:
	var v := p.v
	Build.take(p)
	var K: Build.Kind = Build.KIND[q[0]]
	var c := Fit.at(K, Vector3(q[1], q[2], q[3]), q[4], Build.near(q[1], q[3], 3.2))
	if Build.place(q[0], q[1], q[2], q[3], q[4], 0, null if c == Fit.NO else c, v) == null: say("!! %s does not stand by its number" % q[0])

func raise(plan: Array, begun: Build.Piece = null) -> void:
	var by := Vector3.ZERO
	var where_ := {}
	for i in plan.size():
		var q: Array = plan[i].duplicate()
		q[1] += by.x
		q[2] += by.y
		q[3] += by.z
		var K: Build.Kind = Build.KIND[q[0]]
		var X := Transform3D(Basis(Vector3.UP, q[4]), Vector3(q[1], q[2], q[3]))
		Builder.choose(q[0])
		if i == 0 and begun == null:
			h().place(Vector3(q[1], Land.height(q[1], q[3] + 6.0), q[3] + 6.0), PI)
			var p := await lay(q[0], Vector3(q[1], q[2], q[3]))
			tap(KEY_B)      # away and up again: he stays where he was in the building
			tap(KEY_B)
			if p == null:
				say("!! the first does not lie: " + told())
				return
			by = p.at - Vector3(q[1], q[2], q[3])
			first += 1
			continue
		if K.thing != "" or K.fam == "E":      # what stands by itself, anywhere: it is laid by its number
			if Build.place(q[0], q[1], q[2], q[3], q[4]) == null: say("!! %s does not stand" % q[0])
			continue
		var how := 0
		var seen := ""
		for t: float in ([0.35, 0.1, 0.8, -1.0] if at_foot else [0.35, 0.1, 0.8]):
			var look_ := X * K.line_a.lerp(K.line_b, t) if t >= 0.0 else _foot(K, X.origin)
			var tries := 0
			for s: Vector3 in stands(look_) + (close_by(look_) if at_foot and K.k == "stair" else []):
				if tries >= (2 if t == 0.35 else 1): break
				h().place(s, atan2(look_.x - s.x, look_.z - s.z))
				main.view.y = NAN
				await see(look_)
				# something stands between: he goes elsewhere
				var o: Vector3 = main.cam.global_position
				if Builder.sight == null or Builder.sight.p != null and Builder.sight.t < o.distance_to(look_) - 0.9: continue
				if h().p.distance_to(s) > 0.6 or Vector2(s.x - look_.x, s.z - look_.z).length() > 7.5: continue
				tries += 1
				how += 1
				if right(q): break
				if str(main.args.get("why", "")) == "2" and seen == "": why(X, K, q[4])
				if main.args.has("wheel"):      # it lies the other way than it offers itself: he turns the wheel
					for n in 7 if K.alike == 1 else 4:
						await notch()
						if str(main.args.get("why", "")) == "2": say("       a notch: %s" % told())
						if right(q): break
					if right(q): break
					tap(KEY_R)
					await step(4)
				if seen == "": seen = "from %s: %s" % [(s - Vector3(Grounds.at.x, 0, Grounds.at.y)).snapped(Vector3.ONE * 0.1), told()]
			if right(q): break
		var turned_ := false
		if at_foot and how > 0 and not right(q):      # and with the wheel, turned as he wants it
			Builder.turned = q[4]
			await step(4)
			turned_ = right(q)
			if not turned_:
				Builder.turned = null
				await step(2)
		if right(q):
			if turned_: by_wheel += 1
			elif how == 1: first += 1
			else:
				second += 1
				if main.args.has("why"): say("   %s at %s turned %.2f only at look %d; first %s" % [q[0], (X.origin - Vector3(Grounds.at.x, 0, Grounds.at.y)).snapped(Vector3.ONE * 0.01), q[4], how, seen])
			var n := Build.parts.size()
			click()
			await step(6)
			if at_foot and Build.parts.size() > n and absf(Build.parts[-1].y - q[2]) > 0.03 and K.fam != "P": to_plan(Build.parts[-1], q)
			if Build.parts.size() == n: say("!! pressed, and %s was not laid: %s; the ghost held by %s" % [q[0], told(), Builder.ghost.h if Builder.ghost else 0])
		else:
			none += 1
			if main.args.has("why"):
				why(X, K, q[4])
				if str(main.args.why) == "2": places()
			say("   never: %s at %s turned %.2f (%d looks); first %s" % [q[0], (X.origin - Vector3(Grounds.at.x, 0, Grounds.at.y)).snapped(Vector3.ONE * 0.01), q[4], how, seen])
			var c := Fit.at(K, X.origin, q[4], Build.near(q[1], q[3], 3.2))      # cut as his would be, or the next ones find no room
			if Build.place(q[0], q[1], q[2], q[3], q[4], 0, null if c == Fit.NO else c) == null: say("!! nor does it stand by its number")

var notches := 0

## One notch of the wheel: an eighth of a turn.
func notch() -> void:
	for on in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_WHEEL_UP
		e.pressed = on
		e.alt_pressed = Looks.has(Builder.k)      # what has looks of its own goes through them without
		get_viewport().push_input(e, true)
	notches += 1
	await step(4)

## Why he is offered that place and not the one he means.
func why(X: Transform3D, K: Build.Kind, a: float) -> void:
	var o: Vector3 = main.cam.global_position
	var d: Vector3 = -main.cam.global_basis.z
	var g := Builder.ghost
	if g == null: return
	for w: Array in [["meant", X.origin, a], ["took", g.at(), g.a]]:
		var pl := Snap._new_place(K, w[1], w[2])
		Snap._weigh(K, pl)
		say("     %s: %s turned %.2f, off %.2f, for it %.2f, held %.0f, taken %s, he looks %.1f m" % [w[0], ((w[1] as Vector3) - Vector3(Grounds.at.x, 0, Grounds.at.y)).snapped(Vector3.ONE * 0.01), w[2], Snap._off(K, o, d, Builder.sight.t, Builder.sight.t, pl), pl.good, pl.h, pl.taken, Builder.sight.t])

## The places his last look went over, the nearest first, each with how far off it is and what speaks for it.
func places(n := 8) -> void:
	var L := Snap._pool.values().filter(func(p: Snap.Place) -> bool: return p.seen == Snap._look_no)
	L.sort_custom(func(x: Snap.Place, y: Snap.Place) -> bool: return x.e < y.e)
	for p: Snap.Place in L.slice(0, n): say("       %s turned %.2f: %.2f, of it %.2f for the place, taken %s" % [(p.at - Vector3(Grounds.at.x, 0, Grounds.at.y)).snapped(Vector3.ONE * 0.01), p.a, p.e, p.good, p.taken])

## A house round a corner, its roof with outer and inner corners: of thatch, and of turf. What corners a house can have.
func _ell(turf := false) -> void:
	var c := Grounds.spot(20.0 if turf else -20.0, 30.0)
	var H := PI / 2.0
	var y := Land.height(c.x, c.z) + 0.16
	var L := []
	var put := func(k: String, x: float, up: float, z: float, a: float) -> void: L.append([k, c.x + x * 2.0, y + up, c.z + z * 2.0, a])
	for q in [[0, 0], [1, 0], [0, -1], [1, -1], [0, -2], [1, -2], [0, -3], [1, -3], [2, -2], [3, -2], [2, -3], [3, -3]]: put.call("floor", q[0], 0.0, q[1], 0.0)
	put.call("door", 0, 0.0, 0.5, 0.0)
	put.call("daub", 1, 0.0, 0.5, 0.0)
	for z in [0, -1, -2, -3]: put.call("window" if z == -1 else "daub", -0.5, 0.0, z, H)
	for z in [0, -1]: put.call("daub", 1.5, 0.0, z, H)
	put.call("window", 2, 0.0, -1.5, 0.0)
	put.call("daub", 3, 0.0, -1.5, 0.0)
	for z in [-2, -3]: put.call("daub", 3.5, 0.0, z, H)
	for x in [0, 1, 2, 3]: put.call("daub", x, 0.0, -3.5, 0.0)
	for q in [["O", 0, 0, -H], ["O", 1, 0, 0.0], ["", 0, -1, -H], ["", 1, -1, H], ["I", 1, -2, 0.0], ["", 0, -2, -H], ["", 0, -3, -H], ["", 2, -2, 0.0], ["O", 3, -2, 0.0], ["I", 1, -3, H], ["", 2, -3, PI], ["O", 3, -3, H]]:
		put.call(("roofT" if turf else "roof") + q[0], q[1], W, q[2], q[3])
	await raise(L)
	await around("ell_turf" if turf else "ell", c + Vector3(3.0, 0, -3.0), 12.0)

func _turf() -> void: await _ell(true)

## Seen from outside, from two sides.
func around(name_: String, c: Vector3, r: float) -> void:
	main.building(false)
	for i in 2:
		var a := 0.6 + i * 2.6
		await tp(c.x + sin(a) * r, c.z + cos(a) * r, c.x, c.z)
		await secs(0.5)
		await pic("%s_%d" % [name_, i], {"pitch": 0.16, "dist": 6.0})

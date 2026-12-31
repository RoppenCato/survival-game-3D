extends "res://tests/yard_house.gd"
## A house out of a save laid once more, by the keys and the mouse, in the order it was laid in: each piece taken from his six or from the board, gone to with the wheel, looked at and pressed; and counted what that asks of him.
## What the ordinary way never offers there he lays with X.
##   T=590 GODOT="--fixed-fps 60" sh tools/run.sh bot=again_test rows=C:/rows.json most=580 [from=0 to=60] [free=1: all of it with X] [out=C:/folder]      (rows.json: the pieces as a save has them, "built")
## part=field, without rows: floors, footings and roofs laid as fields in one hold of the button (rows.gd):  T=130 LIGHT=1 GODOT="--fixed-fps 60 --headless" sh tools/run.sh ground=build bot=again_test part=field most=120

var clicks := 0        ## on the board, or 1 to 6
var opened := 0        ## times he opened the board
var turned_on := 0     ## notches of the wheel to the kind, the size, or the form of a decoration: the shortest way, for the pieces that came
var for_kind := 0      ## of them, those to the kind and the size
var by_x := {}
var never := {}

func roll(n: int, ctrl := false, alt := false, shift := false) -> void:
	for i in absi(n):
		for on in [true, false]:
			var e := InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_WHEEL_DOWN if n > 0 else MOUSE_BUTTON_WHEEL_UP
			e.pressed = on
			e.ctrl_pressed = ctrl
			e.alt_pressed = alt
			e.shift_pressed = shift
			get_viewport().push_input(e, true)
		await step(2)

func take(k: String, v: int) -> bool:
	var form := -1
	if Skirts.knows(k):      # all panels are looks of one (Skirts.FORMS)
		form = Skirts.FORMS.find([k, (v % 4) / 2 * 2 + (v % 2 if v % 4 > 1 or k == "skirt" else 0)])
		k = Skirts.TILE
	var t := Sorts.tile_of(k)
	if Builder.tile() != t:
		var i := Builder.six().map(func(q: String) -> String: return Sorts.tile_of(q)).find(t)
		if i >= 0:
			tap(KEY_1 + i)
			clicks += 1
		else:
			click(MOUSE_BUTTON_RIGHT)
			await step(4)
			opened += 1
			clicks += 2
			var b: Control = UI.it.panels.build.get_node_or_null("piece_" + t)
			if b == null: return false
			var at := b.get_global_rect().get_center()
			var e := InputEventMouseMotion.new()
			e.position = at
			e.global_position = at
			get_viewport().push_input(e, true)
			await get_tree().process_frame
			button(MOUSE_BUTTON_LEFT, true, at)
			button(MOUSE_BUTTON_LEFT, false, at)
		await step(4)
	if Decor.has(t): return Builder.k == t
	# the shortest way there, as one who knows what he wants: the size first, then along the row over the bar
	for size in 4:
		if Builder.k == k and Builder.part == 0 and form < 0: return true
		var L := Sorts.all(Builder.k, Builder.part, Builder.look(), Builder.ghost, Builder.by_hand())
		var by := shortest(L, Builder._which(L), func(e: Array) -> bool: return e[0] == k and e[1] == 0 and (form < 0 or e[2] == form))
		if by != 99:
			await roll(by)
			turned_on += absi(by)
			for_kind += absi(by)
			return Builder.k == k
		await roll(1 if size < 2 else -1, Dress.can(Builder.k), false, true)
		turned_on += 1
		for_kind += 1
	return false

## So many notches, and which way round, from the i-th to the nearest that is right; 99: there is none.
func shortest(L: Array, i: int, right: Callable) -> int:
	var o := 99
	for j in L.size():
		if not right.call(L[j]): continue
		var d := posmod(j - i, L.size())
		if d * 2 > L.size(): d -= L.size()
		if absi(d) < absi(o): o = d
	return o

## His ghost is this row's piece where it belongs.
func fits(q: Array) -> bool:
	var g := Builder.ghost
	if g == null or Builder.state != "good" or not (g.k == q[0] or g.k == "rake" and q[0] == "beam"): return false
	var K: Build.Kind = Build.KIND[q[0]]
	return Vector2(g.x - q[1], g.z - q[3]).length() < 0.15 and absf(g.y - q[2]) < (0.35 if not g.held or K.fam in ["U", "P"] else 0.12) and absf(sin((g.a - q[4]) * K.alike / 2.0)) < 0.06

## Looked at from where he can see it, and the wheel turned where it has more than one form or lies another way. free: with X.
func come(q: Array, free: bool) -> bool:
	var K: Build.Kind = Build.KIND[q[0]]
	var X := Transform3D(Basis(Vector3.UP, q[4]), Vector3(q[1], q[2], q[3]))
	var L := [X.origin] if free or K.fam in ["U", "N"] else [X * K.line_a.lerp(K.line_b, 0.35), X * K.line_a.lerp(K.line_b, 0.75), _foot(K, X.origin)]
	if K.fam == "N":
		L = [X * Vector3(0, Faces.handle(q[0], int(q[7]), false), 0.12), X * Vector3(0, Faces.handle(q[0], int(q[7]), false), -0.12)]
	if free and K.fam != "N": L.append(Vector3(X.origin.x, Build.ground_at(X.origin.x, X.origin.z), X.origin.z))      # (what is to stand higher than the ground: he looks at its foot and lifts it with Ctrl)
	for look_: Vector3 in L:
		var tries := 0
		for s: Vector3 in stands(look_):
			if tries >= 3: break
			h().place(s, atan2(look_.x - s.x, look_.z - s.z))
			main.view.y = NAN
			await see(look_)
			if Builder.sight == null or not free and Builder.sight.p != null and Builder.sight.t < main.cam.global_position.distance_to(look_) - 0.9: continue
			if h().p.distance_to(s) > 0.6: continue
			tries += 1
			if fits(q): return true
			if free:
				var g := Builder.ghost
				if g == null or Vector2(g.x - q[1], g.z - q[3]).length() > 1.0: continue
				await roll(roundi(angle_difference(g.a, q[4]) / Builder.TURNS.free) * -1, false, true)
				if absf(angle_difference(Builder.ghost.a, q[4])) > absf(angle_difference(g.a, q[4])) + 0.01: await roll(roundi(angle_difference(Builder.ghost.a, q[4]) / Builder.TURNS.free), false, true)
				await roll(-roundi((q[2] - Builder.ghost.y) / 0.05), true)
				if fits(q): return true
				continue
			if Decor.has(Builder.k):
				var g := Builder.ghost
				if g == null or g.kinds.is_empty(): continue
				var i := g.kinds.find_custom(func(e: Array) -> bool: return e[0] == g.k and (e[1] == g.v or not g.k in Faces.KINDS))
				var by := shortest(g.kinds, maxi(i, 0), func(e: Array) -> bool: return e[0] == q[0] and (e[1] == int(q[7]) or not q[0] in Faces.KINDS))
				if by == 99: continue
				await roll(by)
				if fits(q):      # (looking at a place that was not right after all is the script's, not his)
					turned_on += absi(by)
					return true
			elif not Builder.ghost or not Builder.ghost.held or K.alike < 4:
				for n in 8:
					await roll(1, false, true)
					if fits(q): return true
				tap(KEY_R)
				await step(3)
	return false

## His look goes evenly from where it is to a place in so long.
func glide(to: Vector3, secs_: float) -> void:
	var cam: Camera3D = main.cam
	var n := maxi(1, roundi(secs_ / F))
	for i in n:
		var d := (to - cam.global_position).normalized()
		var w := -cam.global_basis.z
		main.view.yaw += angle_difference(atan2(w.x, w.z), atan2(d.x, d.z)) / (n - i)
		main.view.pitch = clampf(main.view.pitch + (asin(w.y) - asin(d.y)) / (n - i), -1.2, 1.3)
		await step()

func hold(k: String, from: Vector3, square := true) -> Build.Piece:
	if Builder.k != k:
		main.building(false)
		main.building(true, k)
	if square: Builder.turned = 0.0
	await see(from)
	var n := Build.parts.size()
	button(MOUSE_BUTTON_LEFT)
	await secs(0.3)
	return Build.parts[-1] if Build.parts.size() > n else null

func let_go() -> void:
	button(MOUSE_BUTTON_LEFT, false)
	await step(4)

## The cells of L on the grid of its first, by two steps of it, each once; "" if they all lie there, whole, or what is wrong.
func cells(L: Array, u: Vector3, v: Vector3, wide: int, deep: int) -> String:
	var had := {}
	for p: Build.Piece in L:
		var w := p.at - (L[0] as Build.Piece).at
		var c := Vector2i(roundi(w.dot(u) / u.length_squared()), roundi(w.dot(v) / v.length_squared()))
		if w.distance_to(u * c.x + v * c.y) > 0.02: return "%s lies off the grid at %s" % [p.k, w.snapped(Vector3.ONE * 0.01)]
		if had.has(c): return "two at %s" % c
		had[c] = true
	for x in wide: for y in deep: if not had.has(Vector2i(x, y)): return "none at %d, %d; %d, in turn: %s" % [x, y, L.size(), had.keys()]
	return "" if L.size() == wide * deep else "%d and not %d: %s" % [L.size(), wide * deep, had.keys()]

func _field() -> void:
	var c := Grounds.spot(0.0, 26.0)
	var R := Vector3(2, 0, 0)
	var A := Vector3(0, 0, -2)
	# four by four in one hold, back and forth: along the near row, one on, and back
	for q: Array in [["floor", 0.22, false], ["floorP", 0.22, false], ["found", 0.22, false], ["floor", 0.12, false], ["floor", 0.22, true]]:
		var k: String = q[0]
		Build.clear()
		await tp(c.x + 3.0, c.z + 4.0, c.x + 3.0, c.z)
		main.building(false)
		main.building(true, k)
		if q[2]:
			await see(c)
			tap(KEY_X)
			await step(3)
			while Builder.ghost != null and absf(sin(Builder.ghost.a * 2.0)) > 0.03: await wheel_free()
		var one := await hold(k, c)
		if not want(one != null, "%s: laid; %s" % [k, told()]): continue
		var o := one.at
		var t: float = q[1]
		for z in 4:
			for x in range(1, 4): await glide(o + R * (x if z % 2 == 0 else 3 - x) + A * z, t)
			if z < 3: await glide(o + R * (3 if z % 2 == 0 else 0) + A * (z + 1), t)
		await secs(0.2)
		await let_go()
		var wrong := cells(Build.parts, R, A, 4, 4)
		want(wrong == "", "%s%s, four by four in one hold, %.2f s a piece%s" % [k, " laid freely" if one.loose else "", t, "" if wrong == "" else ": " + wrong])
		# back over all of it, held from the first once more: nothing twice
		tap(KEY_Z)
		await secs(0.4)
		want(Build.parts.is_empty(), "   Z, once, and all of it is gone: %d" % Build.parts.size())
		if q[2]: tap(KEY_X)
	# over what lies already: none twice, and what is missing is filled
	Build.clear()
	for x in 4: for z in 3: if not (x == 2 and z == 1): Build.place("floor", c.x + x * 2, c.y + 0.2, c.z - z * 2)
	for p in Build.parts: p.pop = 1.0
	var n := Build.parts.size()
	await tp(c.x + 3.0, c.z + 4.0, c.x + 3.0, c.z)
	var one := await hold("floor", c + Vector3(-2, 0.2, 0))
	if want(one != null and one.at.distance_to(c + Vector3(-2, 0.2, 0)) < 0.05, "a floor with a hole in it, one more laid at its side; %s" % told()):
		for z in 3:
			for x in 4: await glide(c + R * (x if z % 2 == 0 else 3 - x) + A * z + Vector3(0, 0.2, 0), 0.15)
		await secs(0.2)
		await let_go()
		want(Build.parts.size() == n + 2 and cells(Build.parts.slice(0, n) + [Build.parts[-1]], R, A, 4, 3) == "", "   his look over all of it: the hole is filled and nothing laid twice; laid: %s" % [Build.parts.slice(n).map(func(p: Build.Piece) -> Vector3: return (p.at - c).snapped(Vector3.ONE * 0.1))])
		tap(KEY_Z)
		await secs(0.4)
		want(Build.parts.size() == n, "   Z takes those two and leaves what lay there: %d" % (Build.parts.size() - n))
	await let_go()
	# a slip of his look aside does not turn it
	Build.clear()
	one = await hold("floor", c)
	if want(one != null, "one more: %s" % told()):
		var o := one.at
		for x in range(1, 5):
			await glide(o + R * x, 0.25)
			await glide(o + R * x + A * (1.1 if x % 2 else -1.1), F)
			await glide(o + R * (x + 0.05), F)
		await secs(0.2)
		await let_go()
		var wrong := cells(Build.parts, R, A, 5, 1)
		want(wrong == "", "   four slips aside of a fifteenth of a second: it goes straight on%s" % ("" if wrong == "" else ": " + wrong))
	# a click held long by a restless hand lays one, near its edge too
	for by: Vector3 in [Vector3.ZERO, Vector3(0.8, 0, 0.5)]:
		Build.clear()
		one = await hold("floor", c)
		if not want(one != null, "one more: %s" % told()): continue
		await let_go()
		var o := one.at
		Build.clear()
		await see(o + by)
		button(MOUSE_BUTTON_LEFT)
		for i in 20: await glide(o + by + Vector3(sin(i * 2.0) * 0.18, 0, cos(i * 1.7) * 0.18), 0.08)
		await let_go()
		want(Build.parts.size() == 1, "   held 1.6 seconds by a restless hand, %s from its middle: %d" % [by, Build.parts.size()])
	# along the row, his hand not quite steady
	Build.clear()
	one = await hold("floor", c)
	if want(one != null, "one more: %s" % told()):
		var o := one.at
		for i in range(1, 25): await glide(o + R * i * 4.0 / 24.0 + A * 0.6 * sin(i * 0.8), 0.06)
		await secs(0.2)
		await let_go()
		var wrong := cells(Build.parts, R, A, 5, 1)
		want(wrong == "", "   his hand goes 1.2 m up and down on the way: it goes straight on%s" % ("" if wrong == "" else ": " + wrong))
	# within four walls: up to them, not through, and the hold does not end by them
	Build.clear()
	for i in 4:
		Build.place("wall", c.x + i * 2, c.y, c.z - 7.0)
		for s: float in [-1.0, 7.0]: Build.place("wall", c.x + s, c.y, c.z - i * 2, PI / 2)
	for p in Build.parts: p.pop = 1.0
	n = Build.parts.size()
	UI.noted = {}
	await tp(c.x + 3.0, c.z + 3.2, c.x + 3.0, c.z)
	one = await hold("floor", c + Vector3(0, 0, 0.1))
	if want(one != null, "in a room open to him: %s" % told()):
		var o := one.at
		for z in 4:
			for x in range(1, 4): await glide(o + R * (x if z % 2 == 0 else 3 - x) + A * z, 0.22)
			await glide(o + R * (3.7 if z % 2 == 0 else -0.7) + A * z + Vector3(0, 0.3, 0), 0.15)
			if z < 3: await glide(o + R * (3 if z % 2 == 0 else 0) + A * (z + 1), 0.22)
		await glide(o + A * 3.6 + Vector3(0, 1.0, 0), 0.2)
		await secs(0.2)
		var down := Builder._down
		await let_go()
		var wrong := cells(Build.parts.slice(n), R, A, 4, 4)
		want(wrong == "" and down, "   four by four up to the walls, his look going up on them%s; %s" % ["" if wrong == "" else ": " + wrong, UI.noted.get("x", "no word")])
	# a floor upstairs, from the near row of it that lies there: he stands on that
	Build.clear()
	for i in 4:
		for s: float in [1.0, -7.0]: Build.place("wall", c.x + i * 2, c.y, c.z + s)
		for s: float in [-1.0, 7.0]: Build.place("wall", c.x + s, c.y, c.z - i * 2, PI / 2)
	for i in 4: Build.place("floor", c.x + i * 2, c.y + 2.8, c.z)
	for p in Build.parts: p.pop = 1.0
	n = Build.parts.size()
	h().place(Vector3(c.x + 3.0, c.y + 2.85, c.z + 0.3), PI)
	await step(10)
	one = await hold("floor", Vector3(c.x, c.y + 2.8, c.z - 2.0), false)
	if want(one != null and h().p.y > c.y + 2.5, "upstairs, he stands at %.1f m: %s" % [h().p.y - c.y, told()]):
		var o := one.at
		for z in 3:
			for x in range(1, 4): await glide(o + R * (x if z % 2 == 0 else 3 - x) + A * z, 0.2)
			if z < 2: await glide(o + R * (3 if z % 2 == 0 else 0) + A * (z + 1), 0.2)
		await secs(0.2)
		await let_go()
		var wrong := cells(Build.parts.slice(n), R, A, 4, 3)
		want(wrong == "", "   the rest of it, four by three, in one hold%s" % ("" if wrong == "" else ": " + wrong))
	# a roof over a square room, a slope to a hold
	for k: String in ["roof", "roofT", "roofL"]:
		Build.clear()
		for i in 4:
			for s: float in [1.0, -7.0]: Build.place("wall", c.x + i * 2, c.y, c.z + s)
			for s: float in [-1.0, 7.0]: Build.place("wall", c.x + s, c.y, c.z - i * 2, PI / 2)
		for p in Build.parts: p.pop = 1.0
		n = Build.parts.size()
		for side: float in [1.0, -1.0]:
			var m := Build.parts.size()
			await tp(c.x + 3.0, c.z - 3.0 + side * 11.0, c.x + 3.0, c.z - 3.0)
			var from := Vector3(c.x + 3.0 - side * 3.0, c.y + 3.3, c.z - 3.0 + side * 3.5)
			one = await hold(k, from, false)
			if not want(one != null and one.K.fam == "R", "%s, over a room of eight metres: %s" % [k, told()]): continue
			var o := one.at
			var u := one.X.basis * Vector3(2, 0, 0)
			if u.x * side < 0.0: u = -u
			var v: Vector3 = one.X.basis * (one.K0.s[2] - one.K0.s[0])
			var mid := one.X * (one.K0.s[0] + one.K0.s[2]) / 2.0 + one.X.basis * Vector3(1, 0, 0)
			mid = o + one.X.basis * Vector3(0, one.K0.s[2].y / 2.0, 0)
			for x in range(1, 4): await glide(mid + u * x, 0.25)
			await glide(mid + u * 3 + v, 0.25)
			for x in range(1, 4): await glide(mid + u * (3 - x) + v, 0.25)
			await secs(0.2)
			await let_go()
			var wrong := cells(Build.parts.slice(m), u, v, 4, 2)
			want(wrong == "", "   the slope %s him in one hold%s" % ["toward" if side > 0 else "on the other side, toward", "" if wrong == "" else ": " + wrong])
		want(Build.parts.size() == n + 16, "   both: %d pieces of roof" % (Build.parts.size() - n))
		tap(KEY_Z)
		await secs(0.4)
		want(Build.parts.size() == n + 8, "   Z takes one slope: %d are left" % (Build.parts.size() - n))
	Build.clear()


func wheel_free() -> void: await roll(1, false, true)

func play() -> void:
	if main.args.get("part", "") == "field":
		await _field()
		return
	var rows: Array = JSON.parse_string(FileAccess.get_file_as_string(str(main.args.rows)))
	var a := int(main.args.get("from", "0"))
	var b := mini(int(main.args.get("to", "9999")), rows.size())
	Play.S.q = "free"
	Play.S.seen.builds = 1
	Build.clear()
	for i in a: Build.place(rows[i][0], rows[i][1], rows[i][2], rows[i][3], rows[i][4], 0, null, int(rows[i][7]))
	var mid := Vector3(rows[a][1], 0, rows[a][3])
	await tp(mid.x + 4.0, mid.z + 4.0, mid.x, mid.z)
	main.building(true)
	await step(20)
	var laid := 0
	for i in range(a, b):
		var q: Array = rows[i]
		var free := main.args.has("free")
		if q[0] == "claim3":      # the claim stone, carved and raised since: from then on it is his own land
			Build.place(q[0], q[1], q[2], q[3], q[4], 0, null, int(q[7]))
			continue
		if not await take(q[0], int(q[7])):
			say("!! he does not find %s: he has %s" % [q[0], Builder.k])
			continue
		for what: String in [Builder.k, q[0]]:
			var cost := Builder.price(what)
			for it: String in cost: if Play.count(it) < cost[it] * 2: Play.give(it, cost[it] * 3, true)
		if Builder.freely != free: tap(KEY_X)
		var ok := await come(q, free)
		if not ok and not free:
			tap(KEY_X)
			ok = await come(q, true)
			if ok: by_x[q[0]] = by_x.get(q[0], 0) + 1
		var n := Build.parts.size()
		if ok:
			click()
			await step(6)
		if Build.parts.size() > n: laid += 1
		else:
			never[q[0]] = never.get(q[0], 0) + 1
			say("   never: %s, %s; now %s" % [q, "" if ok else "not come", told()])
			Build.place(q[0], q[1], q[2], q[3], q[4], 0, null, int(q[7]))
	say("== %d rows: %d laid by hand (a claim stone he raised is only set there), of them with X %s; never %s" % [b - a, laid, by_x, never])
	say("== the board opened %d times, %d presses for pieces, %d notches of the wheel at the least: %d to the kind and the size, %d to the form of a decoration" % [opened, clicks, turned_on, for_kind, turned_on - for_kind])
	main.building(false)
	if main.args.has("out"):
		for p in Build.parts: p.pop = 1.0
		for v: Array in [["front", 341.5, 136.5], ["side", 337.0, 151.5], ["back", 316.0, 146.0]]:
			await tp(v[1], v[2], 329.0, 142.0)
			await secs(0.6)
			await pic("again_" + v[0], {"pitch": 0.06, "dist": 7.0})

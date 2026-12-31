extends "res://tests/beams_look.gd"
## The roofs that lean out by themselves (eaves.gd): where one ends and where it goes on, whatever is laid or taken beside it; that he can stand on what leans out and not past it; that a save has it too; that nothing drawn is left behind.
##   T=120 GODOT="--fixed-fps 60 --headless" LIGHT=1 sh tools/run.sh ground=build bot=eaves_test only=rules
## and looked at, the roof in his hand as well:  ... bot=eaves_test only=look out=C:/folder

func play() -> void:
	main.building(false)
	O = Grounds.spot(0.0, 10.0) + Vector3(0, 0.25, 0)
	if main.args.get("only", "rules") != "look":
		await _rules()
		await _joints()
		_covered()
	if main.args.get("only", "look") != "rules": await _look()

func out_of(p: Build.Piece) -> String:
	var L := PackedStringArray()
	for q: Array in [[Eaves.LEFT, "left"], [Eaves.RIGHT, "right"], [Eaves.LOW, "low"], [Eaves.LOW2, "low2"], [Eaves.TOP, "top"], [Eaves.ARM, "arm"], [Eaves.ARM_R, "armR"], [Eaves.ARM2, "arm2"], [Eaves.ARM2_R, "arm2R"]]: if p.eaves & q[0]: L.append(q[1])
	return " ".join(L)

func at(x: float, y: float, z: float) -> Build.Piece:
	for p in Build.parts: if p.K.fam in Eaves.FAMS and p.at.distance_to(O + Vector3(x, y, z)) < 0.05: return p
	return null

func _rules() -> void:
	Build.clear()
	_plank()
	await step(2)
	var a := at(1, W, 2)
	var b := at(1, W, 0)
	var c := at(1, W, -2)
	say("   the roof over the gable: " + out_of(a))
	want(a.eaves & (Eaves.LEFT | Eaves.RIGHT) in [Eaves.LEFT, Eaves.RIGHT] and a.eaves & Eaves.LOW and a.eaves & Eaves.TOP, "it leans out past the gable at one side, past the wall and is closed at the top")
	want(b.eaves & (Eaves.LEFT | Eaves.RIGHT) == 0 and b.eaves & Eaves.LOW, "the one between goes on at both sides: " + out_of(b))
	want(c.eaves & (Eaves.LEFT | Eaves.RIGHT) not in [0, a.eaves & (Eaves.LEFT | Eaves.RIGHT)], "the one at the other end leans out the other way: " + out_of(c))
	var arms := 0
	for p in Build.parts: for q: Array in p.lean.more: if q[0] == Shades.mesh("eaveArm"): arms += 1
	want(arms == 8, "a beam's end over every post of the two long sides: %d" % arms)
	# how far he can stand on it
	var g := O + Vector3(1, 0, 3)
	for q: Array in [[0.3, true], [0.45, true], [0.62, false]]:
		var h_ := Build.built(g.x, g.z + q[0], O.y + W + 2.5)
		want((h_ > O.y + W) == q[1], "%.2f m past the gable: %s" % [q[0], "%.2f" % h_ if h_ > -1e8 else "nothing"])
	var e := O + Vector3(2, 0, 1)
	var last := 1e9
	for d: float in [0.0, 0.2, 0.4, 0.75]:
		var h_ := Build.built(e.x + d, e.z, O.y + W + 1.0)
		if d < 0.6: want(h_ > O.y + W - 1.0 and h_ <= last + 0.01, "%.2f m past the wall: %.2f" % [d, h_ - O.y - W])
		else: want(h_ < O.y + W - 1.0, "%.2f m past it is air" % d)
		last = h_
	# laid on and taken
	var before := out_of(a)
	for s: int in [-1, 1]: put("roof", s, W, 4, H * s)
	want(a.eaves & (Eaves.LEFT | Eaves.RIGHT) == 0, "one more laid beyond: it goes on there: " + out_of(a))
	var n := at(1, W, 4)
	want(n != null and n.eaves & (Eaves.LEFT | Eaves.RIGHT) != 0, "and the new one leans out: " + (out_of(n) if n else ""))
	for s: int in [-1, 1]: Build.take(at(s, W, 4))
	want(out_of(a) == before, "taken again, as before: " + out_of(a))
	var other := at(-1, W, 2)
	Build.take(other)
	want(not a.eaves & Eaves.TOP, "the other slope gone, no horns: " + out_of(a))
	put("roof", -1, W, 2, -H)
	want(out_of(a) == before, "and laid again: " + out_of(a))
	# saved and opened
	var was := {}
	for p in Build.parts: if p.eaves > 0: was[p.at] = p.eaves
	var rows: Array = JSON.parse_string(JSON.stringify(Build.save()))
	Build.clear()
	Build.load_saved(rows)
	var same := 0
	for p in Build.parts: if was.get(p.at, 0) == p.eaves and p.eaves > 0: same += 1
	want(same == was.size() and same > 5, "a save opened has the same: %d of %d" % [same, was.size()])
	# every kind
	for k: String in ["roofT", "roofL"]:
		Build.clear()
		room("wall", -2, 2, -3, 3)
		roof(k, -2, 2, -3, 3, W, 1.0 if k == "roofL" else 2.0)
		want(at(1, W, 2).eaves & Eaves.LOW and at(1, W, 2).eaves & Eaves.TOP, k + ": " + out_of(at(1, W, 2)))
	Build.clear()
	room("wall", -2, 2, -2, 2)
	for i in 4:
		var t := i * H
		put("roofO", cos(t) + sin(t), W, cos(t) - sin(t), t)
	var hips := 0
	for p in Build.parts: if p.K.corner == 1 and p.eaves & Eaves.LOW: hips += 1
	want(hips == 4, "a hipped roof bends out all round: %d of 4" % hips)
	# a ridge that ends on a hip goes on down round it, his own ridge too, and does so no more when the hip is gone
	for k: String in ["roof", "roofT", "roofL"]:
		Build.clear()
		room("wall", -4, 4, -2, 2)
		var up := 1.0 if k == "roofL" else 2.0
		for x: int in [-1, 1]: for q: Array in [[1, 0.0], [-1, PI]]: put(k, x, W, q[0], q[1])
		for q: Array in [[-3, 1, -H], [3, 1, 0.0], [3, -1, H], [-3, -1, PI]]: put(k + "O", q[0], W, q[1], q[2])
		want(_hips() == Vector2i(1, 1), "%s: the ridge ends round the hip at both ends: %s" % [k, _hips()])
		if k == "roof":
			for x: int in [-1, 1]: put("ridge", x, W + up, 0)
			want(_hips() == Vector2i(1, 1), "his own ridge does as well: %s" % _hips())
		for z: int in [-1, 1]: Build.take(at(3, W, z))
		want(_hips() == Vector2i(1, 0), "the hips at one end gone, it ends in a gable there: %s" % _hips())
	# nothing of it stays
	Build.clear()
	await step(2)
	var t0 := Performance.get_monitor(Performance.OBJECT_COUNT)
	for i in 6:
		_plank()
		await step(1)
		Build.clear()
		await step(1)
	want(Performance.get_monitor(Performance.OBJECT_COUNT) - t0 < 60, "built and taken six times, nothing left behind: %d" % (Performance.get_monitor(Performance.OBJECT_COUNT) - t0))
	var T := Time.get_ticks_usec()
	_plank()
	say("   the plank house laid at once: %.1f ms" % ((Time.get_ticks_usec() - T) / 1000.0))

## How many ridges end round a hip at their left, and how many at their right, by what is drawn.
func _hips() -> Vector2i:
	var o := Vector2i.ZERO
	for p in Build.parts:
		for q: Array in p.lean.more:
			if not q[0] in [Fit.ridge_end(p.K, false), Fit.ridge_end(p.K, true)]: continue
			if (p.X * (q[1] as Transform3D)).basis.x.x < 0.0: o.x += 1
			else: o.y += 1
	return o

# ---------------------------------------------------------------- pieces laid freely in a row

## As X lays one: where he holds it, and cut to fit nothing.
func laid(k: String, x: float, y: float, z: float, a := 0.0, v := -1) -> Build.Piece:
	var p := Build.make(k, O.x + x, O.y + y, O.z + z, a)      # (nothing stands under these)
	if v >= 0: p.v = v
	p.h = 50.0
	Build._put(p)
	return p

## A row of a roof along x, each piece's middle where L says: [x, how much higher, how much farther out].
func row(k: String, L: Array, y: float, z: float, a := 0.0, v := -1) -> Array[Build.Piece]:
	var o: Array[Build.Piece] = []
	for q in L:
		var u: Array = q if q is Array else [q, 0.0, 0.0]
		o.append(laid(k, u[0], y + u[1], z + u[2] * (1.0 if a == 0.0 else -1.0), a, v))
	return o

## From where to where along x something of these pieces is drawn: "thatch", "ridge" or "pole"; the holes in it.
func holes(P: Array, what: String) -> Array:
	var L: Array[Vector2] = []
	for p: Build.Piece in P:
		var pitch := Fit._pitch(p.k)
		var add := func(X: Transform3D, a: float, b: float) -> void:
			var u := (X * Vector3(a, 0, 0)).x - O.x
			var w := (X * Vector3(b, 0, 0)).x - O.x
			L.append(Vector2(minf(u, w), maxf(u, w)))
		if what == "thatch" and p.K.corner == 1: L.append(Vector2(p.x - O.x - 1.0, p.x - O.x + 1.0))      # (however it is turned)
		elif what == "thatch" or what == "ridge" and p.K.fam == "I": add.call(p.X, p.K.ox - p.K.dx, p.K.ox + p.K.dx)
		if what == "ridge" and p.crest.is_valid(): add.call(p.X * Fit.crest(p.K), -1.0, 1.0)
		for q: Array in p.lean.more:
			var own: bool = q[0] == Build.shape_of(p.k, p.v) if p.K.corner in [0, 3] else q[0] == Build.shape_of(p.k.trim_suffix("O"))
			var top: bool = q[0] in [Fit.crest_shape(p.K, 0), Fit.crest_shape(p.K, 1), Fit.crest_shape(p.K, 0, true), Fit.crest_shape(p.K, 1, true)] or p.K.fam == "I" and own
			if what == "pole" and q[0] == Shades.mesh("eavePole"): add.call(p.X * (q[1] as Transform3D), -1.0, 1.0)
			elif what == "thatch" and own and p.K.fam != "I" or what == "ridge" and top: add.call(p.X * (q[1] as Transform3D), maxf(-1.0, q[3].x), minf(1.0, q[3].y))
	L.sort()
	var o := []
	for i in L.size():
		if i and L[i].x > L[0].y + 0.001: o.append("%.2f to %.2f" % [L[0].y, L[i].x])
		L[0].y = maxf(L[0].y, L[i].y)
	return o if L else ["nothing of it"]

## How many ends of these lean out with boards.
func ends(P: Array) -> int:
	var n := 0
	for p: Build.Piece in P: n += int(p.eaves & Eaves.LEFT != 0) + int(p.eaves & Eaves.RIGHT != 0)
	return n

func _joints() -> void:
	var rows := {"flush": [0, 2, 4], "a hair apart": [0, 2.03, 4.05], "a hand apart": [0, 2.1, 4.3], "two hands": [0, 2.45, 4.95], "over each other": [0, 1.9, 3.5, 4.4], "ends at one place": [0, 2, 2.0, 4],
		"one higher": [[0, 0, 0], [2.1, 0.15, 0], [4.2, -0.05, 0]], "one farther out": [[0, 0, 0], [2.2, -0.15, 0.15], [4.3, 0.1, -0.1]]}
	for q: Array in [["roof", 2.0, -1], ["roofT", 2.0, -1], ["roofL", 1.0, -1], ["roofS", 1.0, 0], ["roofS", 1.0, 2]]:
		var said := []
		var z: float = 0.5 if q[0] == "roofS" else 1.0
		for name_: String in rows:
			for order in 3:      # one after the other, from the other end, the middle last
				Build.clear()
				var L: Array = rows[name_].duplicate()
				if order == 1: L.reverse()
				if order == 2: L.append(L.pop_at(1))
				var a := row(q[0], L, W, z, 0.0, q[2])
				var b := row(q[0], L.map(func(u: Variant) -> Variant: return [u[0] + 0.3, u[1], u[2]] if u is Array else u + 0.3), W, -z, PI, q[2])      # the other side does not begin at the same place
				var bad := []
				for P: Array in [a, b]:
					if ends(P) != 2 and name_ != "ends at one place" or ends(P) < 2: bad.append("%d ends" % ends(P))
					for what: String in ["thatch", "pole"]: for h_: String in holes(P, what): bad.append("%s open %s" % [what, h_])
				for h_: String in holes(a + b, "ridge"): bad.append("ridge open " + h_)
				if bad: said.append("%s, order %d: %s" % [name_, order, bad])
		want(said.is_empty(), "%s %d: laid freely in a row it is one roof with an end at each side: %s" % [q[0], q[2], said])
	# a metre between: closed where the roof goes on over it, open between two houses
	Build.clear()
	row("roof", [0, 2, 4, 6], W + 1.0, -1.5)
	var low := row("roofS", [0, 3, 6], W, 0.0)
	want(ends(low) == 2 and holes(low, "thatch").is_empty() and holes(low, "pole").is_empty(), "three short roofs a metre apart under four broad ones are one: %d ends, %s" % [ends(low), holes(low, "thatch")])
	var mid := O + Vector3(1.5, 0, 0)
	want(Build.built(mid.x, mid.z, O.y + W + 1.0) > O.y + W, "and he can stand on what closes them")
	Build.take(low[1])
	want(ends([low[0], low[2]]) == 4, "the one between them taken, each has its ends: %d" % ends([low[0], low[2]]))
	Build.clear()
	var two := row("roof", [0, 2], W, 1.0) + row("roof", [0, 2], W, -1.0, PI) + row("roof", [5, 7], W, 1.0) + row("roof", [5, 7], W, -1.0, PI)
	want(ends(two) == 8, "two houses a metre apart have each their gables: %d ends" % ends(two))
	# his own ridge, a little askew of what it lies on
	for k: String in ["ridge", "ridgeL"]:
		Build.clear()
		var up := 1.0 if k == "ridgeL" else 2.0
		var r := "roofL" if k == "ridgeL" else "roof"
		var P := row(r, [0, 2, 4], W, 1.0) + row(r, [0, 2, 4], W, -1.0, PI)
		var I := row(k, [0.1, 2.4, 4.2], W + up, 0.0)
		want(holes(P + I, "ridge").is_empty() and ends(I) == 2, "%s laid freely: %d ends, open %s" % [k, ends(I), holes(P + I, "ridge")])
		var more := I.filter(func(p: Build.Piece) -> bool: return Eaves.fill(p.eaves, 0) + Eaves.fill(p.eaves, 1) > 0.0).size()
		want(more == 2, "and the two with a gap between them close it: %d" % more)
	# one narrower than the next, one higher: what closes a joint ends as high as what comes from the other side
	Build.clear()
	var N := [laid("roof", 0, W, 1), null, laid("roof", 3.1, W + 0.2, 1)]
	var c_ := Fit.Cut.new()
	c_.x0 = -0.3
	c_.x1 = 0.35
	N[1] = Build.make("roof", O.x + 1.5, O.y + W, O.z + 1, 0.0, c_)
	N[1].h = 50.0
	Build._put(N[1])
	want(ends(N) == 2 and holes(N, "thatch").is_empty(), "a narrow one between two broad ones: %d ends, open %s" % [ends(N), holes(N, "thatch")])
	want(absf(Eaves.rise(N[1].eaves, 1) - 0.1) < 0.011 and absf(Eaves.rise(N[2].eaves, 0) + 0.1) < 0.011, "20 cm higher on, both meet half way: %.2f and %.2f" % [Eaves.rise(N[1].eaves, 1), Eaves.rise(N[2].eaves, 0)])
	# up to a hip, and four corners that do not quite meet
	for k: String in ["roof", "roofT", "roofL"]:
		Build.clear()
		var up := 1.0 if k == "roofL" else 2.0
		var a := row(k, [0, 2.2], W, 1.0) + [laid(k + "O", 4.5, W, 1, 0.0), laid(k + "O", -2.1, W, 1, -H)]
		var b := row(k, [0, 2.2], W, -1.0, PI) + [laid(k + "O", 4.5, W, -1, H), laid(k + "O", -2.1, W, -1, PI)]
		want(ends(a + b) == 0 and _hips() == Vector2i(1, 1), "%s: a hipped roof with a hand between its pieces has no gable: %d, its ridge ends round both hips: %s" % [k, ends(a + b), _hips()])
		want(holes(a, "thatch").is_empty() and holes(b, "thatch").is_empty() and holes(a, "pole").is_empty() and holes(a + b, "ridge").is_empty(), "and no hole: %s %s %s" % [holes(a, "thatch"), holes(a, "pole"), holes(a + b, "ridge")])
		Build.clear()
		var c: Array[Build.Piece] = [laid(k + "O", 1.1, W, 1, 0.0), laid(k + "O", -1.1, W, 1, -H)]
		want(holes(c, "thatch").is_empty() and holes(c, "pole").is_empty(), "%s: two corners a hand apart: %s" % [k, holes(c, "thatch")])

func _look() -> void:
	main.building(true, "roof")
	h().place(O + Vector3(30, 0, 0), 0.0)
	# the roof in his hand
	Build.clear()
	_plank()
	for s: int in [-1, 1]: Build.take(at(s, W, 2))
	await _hold("roof", Vector3(1, W, 2), H, "hand")
	put("roof", 1, W, 2, H)
	await _hold("roof", Vector3(-1, W, 2), -H, "hand_other", Vector3(-6.5, 5.0, 8.0))
	Build.show_gone(at(1, W, 2), [])
	await from("gone", O + Vector3(6.5, 5.0, 8.0), O + Vector3(0.6, W + 0.6, 2.4))
	Build.show_gone(null)
	main.building(false)
	# hips and an inner corner
	Build.clear()
	room("wall", -2, 2, -2, 2, {Vector2i(1, 2): "door"})
	for i in 4:
		var t := i * H
		put("roofO", cos(t) + sin(t), W, cos(t) - sin(t), t)
	await _round("hips", Vector3.ZERO)
	Build.clear()
	_bent()
	await _round("inner", Vector3(1, 0, 1))
	if main.args.has("corners"): return
	# turf, against a higher wall, and closed over a gap
	Build.clear()
	room("logs", -2, 2, -3, 3, {Vector2i(-1, 3): "door"})
	roof("roofT", -2, 2, -3, 3, W)
	for z: int in [-3, 3]: for s: int in [-1, 1]: put("gable", s, W, z, 0.0 if s > 0 else PI)
	await _round("turf", Vector3.ZERO)
	Build.clear()
	for x: int in [-1, 1]: put("window" if x == 1 else "wall", x, 0, 3)
	for z: int in [-2, 0, 2]: for x: int in [-2, 2]: put("wall", x, 0, z, H)
	room("logs", -2, 2, -7, -3)
	room("logs", -2, 2, -7, -3, {}, W)
	roof("roof", -2, 2, -3, 3, W)
	roof("roof", -2, 2, -7, -3, W * 2)
	for s: int in [-1, 1]: for q: Array in [[3, W], [-3, W * 2], [-7, W * 2]]: put("gable", s, q[1], q[0], 0.0 if s > 0 else PI)
	await _round("tower", Vector3(0, 0, -1.5), 13.0)
	Build.clear()
	room("wall", -1, 1, -2, 2)
	for z: int in [-1, 1]: put("roof", 0, W, z, H)
	await _round("small", Vector3.ZERO, 7.0)

## An L of two wings, one roof round both corners.
func _bent() -> void:
	room("wall", -2, 2, -2, 6, {Vector2i(1, 6): "door"})
	for x in [3, 5]: for z: int in [-2, 2]: put("wall", x, 0, z)
	for z: int in [-1, 1]: put("wall", 6, 0, z, H)
	for z: int in [3, 5]: for s: int in [-1, 1]: put("roof", s, W, z, H * s)
	for x: int in [3, 5]: for s: int in [-1, 1]: put("roof", x, W, s, 0.0 if s > 0 else PI)
	put("roof", -1, W, 1, -H)
	put("roof", 1, W, -1, PI)
	put("roofO", -1, W, -1, PI)
	put("roofI", 1, W, 1, 0.0)

func _round(name_: String, mid: Vector3, far := 9.5) -> void:
	await step(6)
	for p in Build.parts: p.pop = 1.0
	for i in 3:
		var t: float = [0.62, -0.75, 2.6][i]
		await from("%s_%d" % [name_, i], O + mid + Vector3(sin(t) * far, 3.4 + far * 0.2, cos(t) * far), O + mid + Vector3(0, 2.4, 0))

func _hold(k: String, x: Vector3, t: float, name_: String, eye := Vector3(6.5, 5.0, 8.0)) -> void:
	var g := Snap.Ghost.new()
	g.k = k
	g.x = O.x + x.x
	g.y = O.y + x.y
	g.z = O.z + x.z
	g.a = t
	g.h = 80.0
	main.free_eye = true
	for i in 6:
		Build.it.ghost.show_at(g, "good", null)
		await step()
		main.cam.look_at_from_position(O + eye, O + x + Vector3(0, 0.6, 0.4))
	Build.it.ghost.show_at(g, "good", null)
	await pic(name_)
	main.free_eye = false

# ---------------------------------------------------------------- one roof over another

const Drawn := preload("res://tests/homes_bake.gd")
const FINE := 0.04

## How high what these draw of thatch and sod stands over each place of a net, as the card bends it: {place: height}.
func surface(P: Array) -> Dictionary:
	var o := {}
	for p: Build.Piece in P:
		var L := [[p.mesh, Fit.stretch(p.K), p.lean.own, Eaves.NO_CUT]]
		for q: Array in p.lean.more: if q[0] == p.mesh: L.append(q)      # its gable's strip, what closes a joint
		for q: Array in L:
			var X: Transform3D = p.X * (q[1] as Transform3D)
			for n: int in q[0].get_surface_count():
				var a: Array = q[0].surface_get_arrays(n)
				var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
				var B := PackedVector3Array()
				for v in V: B.append((X * Drawn.leant(v, q[2]) - O) / FINE + Vector3(0.5, 0, 0.5))      # (the net lies beside the seams, not on them)
				var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]
				for t in range(0, I.size(), 3):
					var m := (V[I[t]].x + V[I[t + 1]].x + V[I[t + 2]].x) / 3.0
					if m >= q[3].x and m <= q[3].y: _spread(o, B[I[t]], B[I[t + 1]], B[I[t + 2]])
	return o

func _spread(o: Dictionary, a: Vector3, b: Vector3, c: Vector3) -> void:
	var d := (b.x - a.x) * (c.z - a.z) - (c.x - a.x) * (b.z - a.z)
	if absf(d) < 1e-6: return
	for x in range(ceili(minf(a.x, minf(b.x, c.x))), floori(maxf(a.x, maxf(b.x, c.x))) + 1):
		for z in range(ceili(minf(a.z, minf(b.z, c.z))), floori(maxf(a.z, maxf(b.z, c.z))) + 1):
			var u := ((x - a.x) * (c.z - a.z) - (c.x - a.x) * (z - a.z)) / d
			var w := ((b.x - a.x) * (z - a.z) - (x - a.x) * (b.z - a.z)) / d
			if u < -0.001 or w < -0.001 or u + w > 1.001: continue
			var y := (a.y + u * (b.y - a.y) + w * (c.y - a.y)) * FINE
			if y > o.get(Vector2i(x, z), -1e9): o[Vector2i(x, z)] = y

## How much of what one roof covers comes up through it: [places of a hundred, by so many centimetres at the most]. least: only where the one above is so high (sod runs into sod farther down).
var worst: Vector3      ## where
func through(over: Array, under: Array, least := -99.0) -> Vector2:
	var A := surface(over)
	var B := surface(under)
	var n := 0
	var bad := 0
	var most := 0.0
	for k: Vector2i in A:
		if not B.has(k) or A[k] < least: continue
		if not (A.has(k + Vector2i(3, 0)) and A.has(k - Vector2i(3, 0)) and A.has(k + Vector2i(0, 3)) and A.has(k - Vector2i(0, 3))): continue      # its ragged edge
		n += 1
		if B[k] < A[k] + 0.004: continue
		bad += 1
		if B[k] - A[k] > most: worst = Vector3(k.x * FINE, A[k], k.y * FINE)
		most = maxf(most, B[k] - A[k])
	return Vector2(100.0 * bad / maxi(n, 1), most * 100.0) if n > 20 else Vector2(-1, 0)

## So high over the foot of the upper one the two are to have come apart; farther down sod grows into sod, and steep straw into low.
func _grown(u: Array, l: Array) -> float:
	var sod := func(q: Array) -> bool: return q[0] == "roofT" or q.size() > 1 and Looks.turf(q[0], q[1])
	return 0.12 if sod.call(u) and sod.call(l) else -0.04 if l[0] == "roofL" and u[0] != "roofL" and not sod.call(u) else -99.0

func _covered() -> void:
	var said := []
	var ways := 0
	var under := 0
	for u: Array in [["roof", 0], ["roof", 1], ["roof", 2], ["roofT", 0], ["roofL", 0], ["roofL", 1], ["roofS", 0], ["roofS", 1], ["roofS", 2], ["roofS", 3]]:
		for l: Array in [["roof", 0], ["roof", 2], ["roofT", 0], ["roofL", 0], ["roofS", 0], ["roofS", 1], ["roofS", 2], ["roofS", 3]]:
			Build.clear()
			var up: float = Build.KIND[l[0]].s[2].y
			var A := [laid(u[0], 0, W + up, -float(Build.KIND[u[0]].s[0].z), 0.0, u[1])]
			var B := [laid(l[0], 0, W, Build.KIND[l[0]].s[0].z, 0.0, l[1])]
			var t := through(A, B, W + up + _grown(u, l))
			ways += 1
			if t.x < 0.0 or t.x > 1.0: said.append("%s %d over %s %d: %.1f of 100, %.1f cm at %s" % [u[0], u[1], l[0], l[1], t.x, t.y, worst])
			under += int(Drawn.leant(Vector3(0.3, 0.0, 0.0), Vector4(0, B[0].lean.own.y, B[0].lean.own.z, 0)) != Vector3(0.3, 0.0, 0.0))
	want(said.is_empty(), "nothing of what lies under another roof comes up through it, %d ways: %s" % [ways, said])
	want(under == 0, "and its underside stays where it was: %d" % under)
	# laid freely: beside, a hand too high, too low, too far in or out
	said = []
	for k: String in ["roof", "roofS", "roofL"]: for q: Vector3 in [Vector3(0.7, 0, 0), Vector3(0, 0.08, 0), Vector3(0, -0.08, 0), Vector3(0, -0.15, 0.15), Vector3(0, 0.12, -0.12), Vector3(1.0, -0.3, 0.3)]:
		Build.clear()
		var up: float = Build.KIND[k].s[2].y
		if k == "roofL" and q.z != 0.0: q.y = -q.z * 0.5
		var t := through([laid("roof", q.x, W + up + q.y, -1.0 + q.z)], [laid(k, 0, W, Build.KIND[k].s[0].z)], W + up + q.y + _grown(["roof"], [k]))
		if t.x < 0.0 or t.x > 1.0: said.append("%s %s: %.1f of 100, %.1f cm at %s" % [k, q, t.x, t.y, worst])
	want(said.is_empty(), "laid freely it does not either: %s" % [said])
	# two rows round a hip and into a corner
	for k: String in ["roof", "roofT", "roofL"]:
		Build.clear()
		var up: float = Build.KIND[k + "O"].up
		var low := []
		var high := []
		for i in 4:
			var turn := Basis(Vector3.UP, i * H)
			var c: Vector3 = turn * Vector3(3, 0, 3)
			low.append(laid(k + "O", c.x, W, c.z, i * H))
			for x: float in [-1.0, 1.0]:
				var m: Vector3 = turn * Vector3(x, 0, 3)
				low.append(laid(k, m.x, W, m.z, i * H))
			c = turn * Vector3(1, 0, 1)
			high.append(laid(k + "O", c.x, W + up, c.z, i * H))
		var least := W + up + 0.12 if k == "roofT" else -99.0
		var t := through(high, low, least)
		want(t.x >= 0.0 and t.x < 1.0 and high.all(func(p: Build.Piece) -> bool: return p.unders.is_empty()), "%s: a hipped roof of two rows: %.1f of 100, %.1f cm" % [k, t.x, t.y])
		Build.clear()
		high = [laid(k + "I", 0, W + up, 0), laid(k, 2, W + up, 0), laid(k, 4, W + up, 0), laid(k, 0, W + up, 2, H), laid(k, 0, W + up, 4, H)]
		low = [laid(k + "I", 2, W, 2), laid(k, 4, W, 2), laid(k, 2, W, 4, H)]
		t = through(high, low, least)
		want(t.x >= 0.0 and t.x < 1.0, "%s: an inner corner of two rows: %.1f of 100, %.1f cm at %s" % [k, t.x, t.y, worst])
	Build.clear()
	var P := [laid("roof", 0, W, 1), laid("roof", 1.9, W + 0.2, 1), laid("roof", 0, W, -1, PI)]
	want(P.all(func(p: Build.Piece) -> bool: return p.unders.is_empty()), "what lies beside another, or meets it at the ridge, lies under nothing")
	Build.clear()
	room("wall", -2, 2, -4, 4)
	put("roof", 1, W, 3)
	var p := at(1, W, 3)
	want(p.unders.is_empty() and p.lean.own.z == 0.0, "a roof on its wall, nothing over it")
	put("roof", 1, W + 2, 1)
	want(at(1, W + 2, 1) != null and p.unders.size() == 5 and p.lean.own.z < 0.0, "one laid over it, and it goes down")
	Build.take(at(1, W + 2, 1))
	want(p.unders.is_empty() and p.lean.own.z == 0.0, "and up again when that is taken")

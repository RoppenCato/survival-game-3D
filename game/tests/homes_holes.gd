extends "res://tests/homes_make.gd"
## Whether one looks into a village's house anywhere but through a door, a window or the smoke hole: from all round it, at eye height, from low and from high, and from its porch, lines go to what stands within,
## through the shape as it is drawn (homes_<id>.0). Where one gets in, lines beside it say how wide the hole is. A fault names the house, the place in its own measure, how large, and from where one sees it.
## (Robin, 2026-12-31: "Looks weird with hole in the wall like that?": the aisle of long1 stood open to its porch.)
##   LIGHT=1 GODOT="--headless" T=300 sh tools/run.sh bot=homes_holes most=280 [only=long1,farm1] [far=1: the shape for afar] [chinks=1]
##   ... ground=build bot=homes_holes made=1       each laid and baked anew out of its plan first, nothing written: before a bake of them all
##   GODOT="--fixed-fps 60" T=300 sh tools/run.sh ground=build bot=homes_holes most=280 out=C:/folder       a picture of each, from where one sees it
const EYE := 1.65
const LEAST := 0.10        ## smaller than so across is a chink, and told only (mine: a hand's breadth)
const FINE := 0.025

var _m: TriangleMesh
var _open := []            ## [Transform3D of the opening's middle, half its width, half its height]
var _smokes := []

func play() -> void:
	var list: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://../assets/models/home_buildings.json"))
	var only := str(main.args.get("only", ""))
	var broken := []
	var boards := 0
	var bad := 0
	var seen := 0
	if out:
		main.building(false)
		main.hud.visible = false
		O = Grounds.spot(0.0, 0.0)
	for n: String in list:
		if only and not n.trim_prefix("homes_") in only.split(","): continue
		var o: Dictionary = list[n]
		var drawn: Mesh = Data.mesh(n, 1 if main.args.has("far") else 0)
		if main.args.has("made"):      # as it would come out of its plan today
			var q: Array = LIST.filter(func(p: Array) -> bool: return "homes_" + p[0] == n)[0]
			plan = Kinds.new()
			plan.make(q[0].rstrip("t") if q.size() > 4 else q[0], q[1], q[2], q[3], q[4] if q.size() > 4 else {})
			plan.id = q[0]
			await lay()
			var out_ := boards_out()
			boards += out_.size()
			for t: String in out_: say("%s: %s" % [n.trim_prefix("homes_"), t])
			bake()
			write(true)
			o = kit[n]
			drawn = Bake.mesh(whole if main.args.has("far") else near_)
			Build.clear()
		_m = drawn.generate_triangle_mesh()
		_opening(o)
		if n.begins_with("homes_boathouse"): _open.append([Transform3D(Basis(Vector3.UP, H), Vector3(5, 1.58, 0)), 3.05, 1.45])      # it stands open to the water at its east end, as such houses do
		var L := _looked(o)
		var large := L.filter(func(q: Dictionary) -> bool: return minf(q.w, q.h) >= LEAST)
		seen += 1
		bad += large.size()
		if large: broken.append(n.trim_prefix("homes_"))
		say("%s: %d holes in %d lines, and %d chinks" % [n.trim_prefix("homes_"), large.size(), _lines, L.size() - large.size()])
		for q: Dictionary in large + (L.filter(func(p: Dictionary) -> bool: return not p in large) if main.args.has("chinks") else []):
			say("   %.0f by %.0f cm at %.2f, %.2f, %.2f, seen %d times, from %.1f, %.1f, %.1f to %.1f, %.1f, %.1f" % [q.w * 100.0, q.h * 100.0, q.p.x, q.p.y, q.p.z, q.n, q.eye.x, q.eye.y, q.eye.z, q.to.x, q.to.y, q.to.z])
		await get_tree().process_frame
		if not out or large.is_empty(): continue
		_show_in(drawn, Transform3D.IDENTITY, Vector3.ONE, "home")
		for i in large.size():
			var q: Dictionary = large[i]
			var back: Vector3 = (q.eye - q.p).normalized()
			await from("%s_%d" % [n.trim_prefix("homes_"), i], O + q.p + back * minf(q.eye.distance_to(q.p), 4.5), O + q.p)
			await from("%s_%d_eye" % [n.trim_prefix("homes_"), i], O + q.eye, O + q.p)
		for m: Node in _shown: m.queue_free()
		_shown = []
	if main.args.has("made"): want(boards == 0, "no panel behind a wall's boards stands out through the thatch: %d do" % boards)
	want(broken.is_empty(), "%d houses, and one sees into each by its doors, its windows and its smoke hole alone: %d holes in %s" % [seen, bad, ", ".join(broken)])

## The panels laid behind a wall's boards (_backed) that stand out through the roof: from below they are what keeps the daylight out, above it a dark slit in the thatch by the gable.
func boards_out() -> PackedStringArray:
	var h := Bake.Heap.new()
	for p in Build.parts: for a: Array in all_of(p): if a[6] in ["roof", "turf", "crest"]: Bake.add(h, a, Transform3D(Basis.IDENTITY, -O) * (a[1] as Transform3D), 0.0)
	var F := PackedVector3Array()
	for i in h.i: F.append(h.v[i])
	var T := TriangleMesh.new()
	T.create_from_faces(F)
	var o := PackedStringArray()
	for p in Build.parts:
		if not p.k in ["wall", "gable", "gableL", "stoneT"]: continue
		var b := Bake.Heap.new()
		_backed(p, b, true)
		if b.i.is_empty(): continue
		var own := Bake.Heap.new()      # the wall before it: where that goes as high, one sees the wall
		for a: Array in all_of(p): Bake.add(own, a, Transform3D(Basis.IDENTITY, -O) * (a[1] as Transform3D), 0.0)
		F = PackedVector3Array()
		for i in own.i: F.append(own.v[i])
		var wall := TriangleMesh.new()
		wall.create_from_faces(F)
		var side := (p.X.basis.z).normalized()
		var worst := 0.0
		for t in range(0, b.i.size(), 3): for e in 3: for u: float in [0.1, 0.5, 0.9]:
			var v := b.v[b.i[t + e]].lerp(b.v[b.i[t + (e + 1) % 3]], u)
			var X := T.intersect_ray(v + Vector3(0, 6, 0), Vector3.DOWN)
			if not X or X.position.y < v.y - 1.0 or X.position.y > v.y - worst: continue
			if wall.intersect_ray(v + side * 0.4, -side) and wall.intersect_ray(v - side * 0.4, side): continue
			worst = v.y - X.position.y
		if worst > 0.02: o.append("the panel of a %s at %.1f, %.1f, %.1f stands %.2f m out through the thatch" % [p.k, p.x - O.x, p.y - O.y, p.z - O.z, worst])
	return o

func _opening(o: Dictionary) -> void:
	_open = []
	for d: Dictionary in o.doors: _open.append([Transform3D(Basis(Vector3.UP, d.yaw), Vector3(d.at[0], d.at[1] + 1.12, d.at[2])), 0.62, 1.22])
	for q: Dictionary in o.lit: _open.append([Transform3D(Basis(Vector3.UP, q.a), Vector3(q.x, q.y, q.z)), q.w / 2.0 + 0.12, q.h / 2.0 + 0.12])
	_smokes = o.smokes.map(func(q: Array) -> Vector3: return Vector3(q[0], q[1], q[2]))

## It goes in by an opening it is meant to go in by.
func _by_opening(a: Vector3, b: Vector3) -> bool:
	for q: Array in _open:
		var back := (q[0] as Transform3D).affine_inverse()
		var u := back * a
		var v := back * b
		if u.z * v.z > 0.0 and absf(u.z) > 0.15 and absf(v.z) > 0.15: continue
		var t := clampf(u.z / (u.z - v.z) if absf(u.z - v.z) > 0.001 else 0.0, 0.0, 1.0)
		var c := u.lerp(v, t)
		if absf(c.x) < q[1] and absf(c.y) < q[2]: return true
	for s: Vector3 in _smokes:      # the hole in the ridge and the hat over it
		var c := Geometry3D.get_closest_point_to_segment(s, a, b)
		if absf(c.y - s.y) < 1.2 and Vector2(c.x - s.x, c.z - s.z).length() < 0.9: return true
	return false

var _lines := 0

func _looked(o: Dictionary) -> Array:
	var rooms: Array = o.rooms
	var into := func(p: Vector3) -> bool: return rooms.any(func(r: Dictionary) -> bool: return p.x > r.x0 - 0.3 and p.x < r.x1 + 0.3 and p.z > r.z0 - 0.3 and p.z < r.z1 + 0.3 and p.y < r.ridge)
	var goals: Array[Vector3] = []
	for r: Dictionary in rooms:
		var nx := maxi(2, roundi((r.x1 - r.x0) / 1.5))
		var nz := maxi(2, roundi((r.z1 - r.z0) / 1.5))
		for i in nx: for k in nz: for y: float in [0.12, 1.0, 1.9]:
			goals.append(Vector3(lerpf(r.x0 + 0.15, r.x1 - 0.15, i / (nx - 1.0)), r.y + y, lerpf(r.z0 + 0.15, r.z1 - 0.15, k / (nz - 1.0))))
	var eyes: Array[Vector3] = []
	var b: Array = o.reach
	var mid := Vector3((b[0] + b[2]) / 2.0, 0, (b[1] + b[3]) / 2.0)
	for ring: Array in [[1.2, EYE], [1.2, 0.6], [4.0, EYE], [9.0, EYE], [5.0, 4.0], [7.0, 9.0], [3.0, 14.0]]:
		var hx: float = (b[2] - b[0]) / 2.0 + ring[0]
		var hz: float = (b[3] - b[1]) / 2.0 + ring[0]
		var n := ceili((hx + hz) * 4.0 / 2.0)
		for i in n:
			var a := i * TAU / n
			var d := Vector2(cos(a), sin(a))
			d /= maxf(absf(d.x), absf(d.y))
			eyes.append(mid + Vector3(d.x * hx, ring[1], d.y * hz))
	for x in range(floori(b[0]), ceili(b[2]) + 1): for z in range(floori(b[1]), ceili(b[3]) + 1):      # close to its walls, and in its porch
		var p := Vector3(x + 0.5, o.floor + EYE, z + 0.5)
		if not into.call(p): eyes.append(p)
	_lines = 0
	var found := []
	for e in eyes:
		for g in goals:
			if e.distance_to(g) > 24.0: continue
			_lines += 1
			if _m.intersect_segment(e, g): continue
			if _by_opening(e, g): continue
			var p := _goes_in(rooms, e, g)
			var known := found.filter(func(q: Dictionary) -> bool: return q.p.distance_to(p) < 0.6 or q.has("lo") and AABB(q.lo, q.hi - q.lo).grow(0.35).has_point(p))
			if known:
				known[0].n += 1
				known[0].lo = (known[0].lo as Vector3).min(p)
				known[0].hi = (known[0].hi as Vector3).max(p)
			else: found.append({"p": p, "n": 1, "eye": e, "to": g, "lo": p, "hi": p})
	for q: Dictionary in found:
		var s := _wide(q.eye, q.to, q.p)
		q.w = s.x
		q.h = s.y
	found.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return x.w * x.h > y.w * y.h)
	return found

## Where the line comes into the first of the rooms.
func _goes_in(rooms: Array, a: Vector3, b: Vector3) -> Vector3:
	var best := b
	for r: Dictionary in rooms:
		var hit: Variant = AABB(Vector3(r.x0 - 0.12, r.y - 0.1, r.z0 - 0.12), Vector3(r.x1 - r.x0 + 0.24, r.ridge - r.y + 0.1, r.z1 - r.z0 + 0.24)).intersects_segment(a, b)
		if hit is Vector3 and a.distance_to(hit) < a.distance_to(best): best = hit
	return best

## How wide and how high the hole is, by lines beside the one that came through.
func _wide(a: Vector3, b: Vector3, _p: Vector3) -> Vector2:
	var f := (b - a).normalized()
	var side := f.cross(Vector3.UP).normalized()
	if side.length() < 0.5: side = Vector3.RIGHT
	var up := side.cross(f)
	var far := func(way: Vector3) -> float:
		var n := 0
		while n < 80 and not _m.intersect_segment(a + way * FINE * (n + 1), b + way * FINE * (n + 1)): n += 1
		return n * FINE
	return Vector2(far.call(side) + far.call(-side) + FINE, far.call(up) + far.call(-up) + FINE)

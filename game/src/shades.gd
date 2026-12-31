class_name Shades
## The shades of what he builds (Robin, 2026-12-30: "Could it also help with accentuating the color of the roof or something? Im just thinking if we work with more shades of colors maybe it looks even better?"): the thatch, the timbers that bear,
## the boards or the clay between them, the carving, the logs and the stones each have a shade of their own, so that a house reads as roof, frame, wall and foot from afar. Nothing to choose and no piece more: the wood is as it is made, its shade is what is laid over it.
## Every group is moved as a whole from its mean (WAS) to the shade it is to have, so that the grain, the light plank beside the dark one and the inked edges stay.

const WAS := {"straw": "907648", "sod": "6f7a3c", "timber": "6a5239", "frame": "665039", "plank": "84684a", "clay": "b8a077", "log": "84674a", "end": "b1966e", "carve": "8c6d48", "foot": "7c6246", "case": "6e563c", "door": "84694a", "shutter": "84694a", "elm": "7e5e41", "moss": "55602f", "eave": "907648", "board": "8b704b", "stone": "5a5148", "floor": "927551"}

## timber: the round posts and beams; frame: the studs, rails and braces in a wall; case: what frames a door or a window; door and shutter: their leaves; elm: the boards of the elm wall; moss: between the logs; eave: the cut edge and the underside of the thatch; carve: wheels and plaits; board: the wind-boards; end: where a log is sawn off.
const IS := {"straw": "a8855a", "eave": "8e6245", "sod": "6f7a3c", "timber": "4a3423", "frame": "523a28", "case": "836544", "plank": "795739", "elm": "7b5a3c", "clay": "d2bc92", "log": "76563a", "end": "a98a5c", "moss": "565034", "door": "643b2b", "shutter": "846343", "board": "653727", "carve": "a18150", "foot": "5a4029", "stone": "6f6a61", "floor": "927551"}
## Out of six sets (2026-12-30): three judges who were not told which was which put the old one last or near it, and asked for the same mixture; three others put that mixture first, all of them.

static var _made := {}
static var _to := {}             ## group -> how much of its red, green and blue

static func _begin() -> void:
	for g: String in WAS:
		var a := Color(WAS[g])
		var b := Color(IS[g])
		_to[g] = Vector3(b.r / a.r, b.g / a.g, b.b / a.b)

const OF_ROLE := {Joinery.POST: "timber", Joinery.TONGUE: "frame", Joinery.PEG: "end", Joinery.SPAN: "frame", Joinery.OUTER: "frame", Joinery.PLANK: "plank", Joinery.BATTEN: "plank", Joinery.STUD: "frame", Joinery.BAY: "frame", Joinery.BRACE: "frame",
	Joinery.WHEEL: "carve", Joinery.POINT: "carve", Joinery.PLAIT: "carve", Joinery.LINE: "carve", Joinery.STUB: "log", Joinery.LONG: "log", Joinery.CLAMP: "stone", Joinery.BOARD: "floor", Joinery.JOIST: "timber", Joinery.PATCH: "clay", Joinery.HOLE: "frame"}

## The group of one part of a wall: by its role, and round doors and windows by where it lies (q: from x, to x, from y, to y, from z, to z).
static func _of_part(name_: String, role: int, q: PackedFloat32Array) -> String:
	var k := name_.get_slice(".", 1)
	if k in ["window", "door"] and role in [Joinery.KEEP, Joinery.OUTER]:
		var tall := q[3] - q[2]
		if q[5] < 0.06: return "plank"
		if tall < 0.045: return "end" if q[1] - q[0] < 0.05 else ""      # a peg; the irons stay as they are
		if q[4] > 0.08 or q[5] < -0.08: return "carve" if tall < 0.16 and q[5] - q[4] < 0.02 else "door" if k == "door" else "shutter"
		return "frame" if q[3] < 0.2 or q[2] > 2.6 else "case"
	if role == Joinery.SPAN:
		if k == "daub": return "clay"
		if k in Joinery.LOGS: return "log"
	if k in Joinery.STONES: return "stone"
	if k == "elmW" and role in [Joinery.PLANK, Joinery.BATTEN]: return "elm"
	return OF_ROLE.get(role, "")

## Which group a whole shape is of, straw and sod apart from the wood in it.
static func _of_shape(n: String) -> String:
	if n.begins_with("wind"): return "board"
	if n.begins_with("gable"): return "plank"
	if n.begins_with("piece.post") or n.begins_with("piece.beam") or n.begins_with("piece.rake") or n.begins_with("eave") or n.begins_with("log") or n in ["wallPost", "bayHead", "bayEdge", "bayKnee3", "bayKnee6"]: return "timber"
	if n.begins_with("foot"): return "floor"      # as they are
	if n.begins_with("bayRim"): return "case"
	if n.begins_with("bay"): return "plank"
	if n.begins_with("piece.floor"): return "floor"
	if n.begins_with("piece.found"): return "stone"
	if n.contains("leaf"): return "door"
	if n.begins_with("propStone"): return "stone"      # what is on a wall's face (faces.gd)
	if n.begins_with("hung") or n.begins_with("roundShield"): return ""      # as they are made (decor.py)
	return "timber"

## A shape of the building pieces in its shade.
static func mesh(n: String, lod: Variant = 0) -> ArrayMesh:
	var src := Data.mesh(n, lod)
	if src == null or Decor.raw(n): return src      # a decoration keeps its own colours
	if _to.is_empty(): _begin()
	var key := "%s.%s" % [n, lod]
	if _made.has(key): return _made[key]
	var a := src.surface_get_arrays(0)
	return _keep(key, src, a, _over(n, src, a))

static func _keep(key: String, src: ArrayMesh, a: Array, c: PackedByteArray) -> ArrayMesh:
	a[Mesh.ARRAY_CUSTOM0] = c
	a[Mesh.ARRAY_TANGENT] = null
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.COLOUR)
	for k in src.get_meta_list(): m.set_meta(k, src.get_meta(k))      # which corners are which part, and how far down a panel's go
	_made[key] = m
	return m

## The same reckoned beside the game (up to 11 ms for a roof): asked again until it says yes.
static var _job := -1
static var _work := []
static func beside(n: String) -> bool:
	if _job < 0:
		var src := Data.mesh(n)
		if src == null or Decor.raw(n) or src.get_surface_count() == 0 or _made.has(n + ".0"): return true
		if _to.is_empty(): _begin()
		_work = [n, src, src.surface_get_arrays(0), PackedByteArray()]
		_job = WorkerThreadPool.add_task(_reckon.bind(_work))
		return false
	if not WorkerThreadPool.is_task_completed(_job): return false
	WorkerThreadPool.wait_for_task_completion(_job)
	_job = -1
	if not _made.has(_work[0] + ".0"): _keep(_work[0] + ".0", _work[1], _work[2], _work[3])
	var yes: bool = _work[0] == n
	_work = []
	return yes

static func _reckon(w: Array) -> void: w[3] = _over(w[0], w[1], w[2])

static func _over(n: String, src: ArrayMesh, a: Array) -> PackedByteArray:
	var c: PackedByteArray = a[Mesh.ARRAY_CUSTOM0].duplicate()
	if n.contains("skirt"):      # what hides the legs of a floor
		_some(c, 0, c.size() / 4, _to["stone" if n.contains("skirtS") else "foot"])
		return c
	if src.has_meta("parts"):
		var P: PackedFloat32Array = src.get_meta("parts")
		for i in P.size() / 10:
			var g := _of_part(n, int(P[i * 10 + 2]), P.slice(i * 10 + 4, i * 10 + 10))
			if g in ["clay", "log"]:      # with rails in the clay, moss between the logs and their sawn ends
				_two(c, int(P[i * 10]), int(P[i * 10 + 1]), _to["frame" if g == "clay" else "log"], _to["clay" if g == "clay" else "end"])
				continue
			var f: Vector3 = _to.get(g, Vector3.ONE)
			if f != Vector3.ONE: _some(c, int(P[i * 10]), int(P[i * 10 + 1]), f)
		return c
	if n.begins_with("piece.roof") or n.begins_with("piece.ridge") or n.begins_with("hoodA") or n.begins_with("hoodD"):
		var straw: Vector3 = _to.straw
		var sod: Vector3 = _to.sod
		var wood: Vector3 = _to.timber
		var eave: Vector3 = _to.eave
		var up: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
		for i in range(0, c.size(), 4):
			var f := wood if c[i] > c[i + 1] * 1.27 else sod if c[i] < c[i + 1] * 1.04 else straw if up[i / 4].y > 0.3 else eave
			c[i] = mini(255, roundi(c[i] * f.x))
			c[i + 1] = mini(255, roundi(c[i + 1] * f.y))
			c[i + 2] = mini(255, roundi(c[i + 2] * f.z))
		return c
	if n.begins_with("hoodB") or n.begins_with("hoodC"):      # a small roof of boards: only what is carved is as the wind boards are
		var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		for i in V.size(): _some(c, i, i + 1, _to["board" if Faces.carved(n, V[i]) else "timber"])
		return c
	_some(c, 0, c.size() / 4, _to.get(_of_shape(n), Vector3.ONE))
	if n.begins_with("wind"):      # the carving stands out from the red
		var pale: PackedByteArray = a[Mesh.ARRAY_CUSTOM0]
		for i in range(0, c.size(), 4):
			var u := smoothstep(150.0, 185.0, pale[i]) * 0.30 + 1.0
			for j in 3: c[i + j] = mini(255, roundi(c[i + j] * u))
	return c

## What is brown in it goes one way, what is pale the other, and the moss its own.
static func _two(c: PackedByteArray, a: int, b: int, brown: Vector3, pale: Vector3) -> void:
	var moss: Vector3 = _to.moss
	for i in range(a * 4, b * 4, 4):
		var f := moss if c[i + 1] > c[i] * 0.98 else pale if c[i] < c[i + 1] * 1.2 else brown
		c[i] = mini(255, roundi(c[i] * f.x))
		c[i + 1] = mini(255, roundi(c[i + 1] * f.y))
		c[i + 2] = mini(255, roundi(c[i + 2] * f.z))

static func _some(c: PackedByteArray, a: int, b: int, f: Vector3) -> void:
	for i in range(a * 4, b * 4, 4):
		c[i] = mini(255, roundi(c[i] * f.x))
		c[i + 1] = mini(255, roundi(c[i + 1] * f.y))
		c[i + 2] = mini(255, roundi(c[i + 2] * f.z))

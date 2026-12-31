class_name Shades
## The shades of what he builds (Robin, 2026-12-30: "Could it also help with accentuating the color of the roof or something? Im just thinking if we work with more shades of colors maybe it looks even better?"): the thatch, the timbers that bear,
## the boards or the clay between them, the carving, the logs and the stones each have a shade of their own, so that a house reads as roof, frame, wall and foot from afar. Nothing to choose and no piece more: the wood is as it is made, its shade is what is laid over it.
## Every group is moved as a whole from its mean (WAS) to the shade it is to have, so that the grain, the light plank beside the dark one and the inked edges stay.

const WAS := {"straw": "907648", "sod": "6f7a3c", "timber": "6a5239", "frame": "665039", "plank": "84684a", "clay": "b8a077", "log": "84674a", "end": "b1966e", "carve": "8c6d48", "foot": "7c6246", "case": "6e563c", "door": "84694a", "shutter": "84694a", "elm": "7e5e41", "moss": "55602f", "eave": "907648", "within": "907648", "board": "8b704b", "stone": "5a5148", "floor": "927551", "stones": "7a7468"}

## timber: the round posts and beams; frame: the studs, rails and braces in a wall; case: what frames a door or a window; door and shutter: their leaves; elm: the boards of the elm wall; moss: between the logs; eave: the cut edge of the thatch; within: its underside, over his head; carve: wheels and plaits; board: the wind-boards; end: where a log is sawn off; stones: along a wall's foot (dress.gd); foot: the panels under a floor.
const IS := {"straw": "c69d70", "eave": "c78264", "within": "bd8a5e", "sod": "8a893e", "timber": "3a2a1e", "frame": "3f2e22", "case": "714e37", "plank": "947960", "elm": "8a644e", "clay": "e6c4a0", "log": "826650", "end": "b69872", "moss": "4c3a2a", "door": "66302a", "shutter": "836249", "board": "573729", "carve": "ac8a58", "foot": "715b49", "stone": "8a847b", "stones": "9a928a", "floor": "927551"}
## Out of six sets (2026-12-30): three judges who were not told which was which put the old one last or near it, and asked for the same mixture; three others put that mixture first, all of them.
## A further step the same way the day after ("Yeah this looks so much better", Robin): three judges of whole houses saw one brown, so the shades are pulled apart. Boards paler and greyer, the frame as if tarred, straw light and warm, clay warm in the shade too, the door a madder red, the strongest colour there is, turf yellower
## than the meadow. Chosen among six strengths by day and at evening; stronger ones looked like a later age's black and white.

## How much of a board's own difference from its fellows stays, and how much of the grain in it. Moss: only the grain.
const CALM := {"plank": Vector2(0.45, 0.8), "elm": Vector2(0.45, 0.8), "moss": Vector2(1.0, 0.4)}

static var _made := {}
static var _to := {}             ## group -> how much of its red, green and blue

static func _begin() -> void:
	for g: String in WAS:
		var a := Color(WAS[g])
		var b := Color(IS[g])
		_to[g] = Vector3(b.r / a.r, b.g / a.g, b.b / a.b)

## A corner's fourth number, for the card (thing.gdshaderinc): thatch, which keeps its warmth by night, and what lies dry under a roof of its own.
const THATCH := 232
const DRY := 250
const EMBER := 242           ## what glows by itself, as the shapes come (tools/sculpt/smithy.py)
const MARKED := ["smokeHole", "flueCollar", "flueHeadClay0"]
const STRAW := 128           ## and what is straw in a smoke hole, by its shape's own word: soot and shadow made wood of straw and straw of wood

const OF_ROLE := {Joinery.POST: "timber", Joinery.TONGUE: "frame", Joinery.PEG: "end", Joinery.SPAN: "frame", Joinery.OUTER: "frame", Joinery.PLANK: "plank", Joinery.BATTEN: "plank", Joinery.STUD: "frame", Joinery.BAY: "frame", Joinery.BRACE: "frame",
	Joinery.WHEEL: "carve", Joinery.POINT: "carve", Joinery.PLAIT: "carve", Joinery.LINE: "carve", Joinery.STUB: "log", Joinery.LONG: "log", Joinery.CLAMP: "stone", Joinery.BOARD: "floor", Joinery.JOIST: "timber", Joinery.PATCH: "clay", Joinery.HOLE: "log"}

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

## What keeps the colours it is made in: what is of stone, and what one lives with. Without this they were all as dark as the timbers, and the claim stone all but black.
const OWN := ["claim", "claim2", "claim3", "altarO", "hearth", "bed", "bedC", "table", "elmTable", "chest", "barrel", "bench", "elmBench", "seat", "highSeat", "loom", "torch", "lampPost", "butch", "pier", "yardSlip", "yardHead", "leanTo", "anvil", "smithHearth", "furnace", "charClamp", "dragonPost"]

## Which group a whole shape is of, straw and sod apart from the wood in it.
static func _of_shape(n: String) -> String:
	if n.begins_with("wind"): return "board"
	if n.begins_with("plain"): return "frame"
	if n.begins_with("gable"): return "plank"
	if n.trim_prefix("piece.").get_slice(".", 0) in OWN: return ""
	if n.begins_with("piece.post") or n.begins_with("piece.beam") or n.begins_with("piece.rake") or n.begins_with("eave") or n.begins_with("log") or n in ["wallPost", "bayHead", "bayEdge", "bayKnee3", "bayKnee6"]: return "timber"
	if n.begins_with("foot"): return "stones"
	if n.begins_with("bayRim") or n == "wellRim": return "case"
	if n.begins_with("bayLid") or n.begins_with("bayRoof"): return "frame"      # the boards that slope over a pushed wall: in the pale of the wall's own boards they were a raw yellow plank along the aisle and a white strip outside
	if n.begins_with("baySill"): return "floor"
	if n.begins_with("bay"): return "plank"
	if n.begins_with("piece.floor"): return "floor"
	if n.begins_with("piece.found"): return "stone"
	if n.contains("leaf"): return "door"
	if n.begins_with("propStone"): return "stone"      # what is on a wall's face (faces.gd)
	if n.begins_with("hung") or n.begins_with("roundShield"): return ""      # as they are made (decor.py)
	if n.begins_with("hearth"): return "stones"
	if n.begins_with("flue") or n.begins_with("fire"): return ""      # chimneys and hearths of his (flues.py): made in the shades they have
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

## A shape in its shade with sod where it has straw: what lies over the top of a turf roof (fit.gd, hearths.gd).
static func in_sod(n: String) -> ArrayMesh:
	if _made.has(n + ".sod"): return _made[n + ".sod"]
	var src := Data.mesh(n)
	if _to.is_empty(): _begin()
	var a := src.surface_get_arrays(0)
	var was: PackedByteArray = a[Mesh.ARRAY_CUSTOM0]
	var c := _over(n, src, a)
	var straw := Color(WAS.straw)
	var sod := Color(WAS.sod)
	var full: Vector3 = Vector3(sod.r8, sod.g8, sod.b8) * _to.sod / (straw.r8 + straw.g8)
	for i in range(0, c.size(), 4):
		if was[i + 3] < STRAW - 8 if n in MARKED else was[i] > was[i + 1] * 1.27 or was[i + 2] > was[i] * 0.585: continue      # wood is redder than straw, and its cut ends less yellow
		var q := full * (was[i] + was[i + 1])
		for j in 3: c[i + j] = mini(255, roundi(q[j]))
		if c[i + 3] == THATCH: c[i + 3] = 0
	return _keep(n + ".sod", src, a, c)

## A shape in the shade of another group than its own: the boards of a bay among logs (dress.gd).
static func like(n: String, g: String) -> ArrayMesh:
	var key := n + "." + g
	if _made.has(key): return _made[key]
	var src := Data.mesh(n)
	var a := src.surface_get_arrays(0)
	var c := (a[Mesh.ARRAY_CUSTOM0] as PackedByteArray).duplicate()
	var was := Color(WAS[_of_shape(n)])
	var to := Color(IS[g])
	_some(c, 0, c.size() / 4, Vector3(to.r / was.r, to.g / was.g, to.b / was.b))
	return _keep(key, src, a, c)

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
			if CALM.has(g): _calm(c, _run(int(P[i * 10]), int(P[i * 10 + 1])), g)
			elif f != Vector3.ONE: _some(c, int(P[i * 10]), int(P[i * 10 + 1]), f)
		return c
	if n.begins_with("piece.roof") or n.begins_with("piece.ridge") or n.begins_with("hoodA") or n.begins_with("hoodD") or n in ["smokeHole", "smokeHat"]:
		var straw: Vector3 = _to.straw
		var sod: Vector3 = _to.sod
		var wood: Vector3 = _to.timber
		var eave: Vector3 = _to.eave
		var within: Vector3 = _to.within
		var up: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
		for i in range(0, c.size(), 4):
			var N := up[i / 4]
			var f := (straw if N.y > 0.08 else eave) if n == "smokeHole" and c[i + 3] > STRAW - 8 else wood if n == "smokeHole" or c[i] > c[i + 1] * 1.27 else sod if c[i] < c[i + 1] * 1.04 else straw if N.y > 0.3 else within if N.y < -0.2 and N.x + N.z < -0.1 else eave
			c[i] = mini(255, roundi(c[i] * f.x))
			c[i + 1] = mini(255, roundi(c[i + 1] * f.y))
			c[i + 2] = mini(255, roundi(c[i + 2] * f.z))
			c[i + 3] = THATCH if f == straw or f == eave or f == within else 0
		if n in ["smokeHole", "smokeHat"]: _dry(c, a[Mesh.ARRAY_VERTEX])
		return c
	if n in MARKED:      # the rest of these is as it is made
		var up: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
		for i in range(0, c.size(), 4):
			if absi(c[i + 3] - STRAW) > 8: continue
			_some(c, i / 4, i / 4 + 1, _to.straw if up[i / 4].y > 0.08 else _to.eave)
			c[i + 3] = THATCH
		return c
	if n.begins_with("hoodB") or n.begins_with("hoodC"):      # a small roof of boards: only what is carved is as the wind boards are
		var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		for i in V.size(): _some(c, i, i + 1, _to["board" if Faces.carved(n, V[i]) else "timber"])
		return c
	if n.begins_with("gable"):      # its boards lie between its timbers
		for L in _lumps(a[Mesh.ARRAY_VERTEX], a[Mesh.ARRAY_INDEX]):
			if L[1] < 0.047: _calm(c, L[0], "plank")
			else: for i: int in L[0]: _some(c, i, i + 1, _to.frame)
		return c
	_some(c, 0, c.size() / 4, _to.get(_of_shape(n), Vector3.ONE))
	if n.begins_with("wind"):      # the carving stands out from the red
		var pale: PackedByteArray = a[Mesh.ARRAY_CUSTOM0]
		for i in range(0, c.size(), 4):
			var u := smoothstep(150.0, 185.0, pale[i]) * 0.30 + 1.0
			for j in 3: c[i + j] = mini(255, roundi(c[i + j] * u))
	return c

## Under the small roof of a smoke hole, where the smoke comes out: all there is up to its straw, but for the outer side of its boards and posts.
static func _dry(c: PackedByteArray, V: PackedVector3Array) -> void:
	for i in V.size(): if V[i].y > 0.40 and V[i].y < 0.82 and absf(V[i].z) < 0.36 and absf(V[i].x) < 0.57: c[i * 4 + 3] = DRY

## What is brown in it goes one way, what is pale the other, and the moss its own.
static func _two(c: PackedByteArray, a: int, b: int, brown: Vector3, pale: Vector3) -> void:
	var moss: Vector3 = _to.moss
	var was := Color(WAS.moss)
	var quiet: float = CALM.moss.y
	for i in range(a * 4, b * 4, 4):
		if c[i + 1] > c[i] * 0.98:
			c[i] = mini(255, roundi((was.r8 + (c[i] - was.r8) * quiet) * moss.x))
			c[i + 1] = mini(255, roundi((was.g8 + (c[i + 1] - was.g8) * quiet) * moss.y))
			c[i + 2] = mini(255, roundi((was.b8 + (c[i + 2] - was.b8) * quiet) * moss.z))
			continue
		var f := pale if c[i] < c[i + 1] * 1.2 else brown
		c[i] = mini(255, roundi(c[i] * f.x))
		c[i + 1] = mini(255, roundi(c[i + 1] * f.y))
		c[i + 2] = mini(255, roundi(c[i + 2] * f.z))

static func _run(a: int, b: int) -> PackedInt32Array:
	var o := PackedInt32Array()
	o.resize(b - a)
	for i in b - a: o[i] = a + i
	return o

## One board in its shade, and nearer to its fellows than it was made.
static func _calm(c: PackedByteArray, L: PackedInt32Array, g: String) -> void:
	var q: Vector2 = CALM[g]
	var f: Vector3 = _to[g]
	var was := Color(WAS[g])
	var all := Vector3(was.r8, was.g8, was.b8)
	var own := Vector3.ZERO
	for i in L: own += Vector3(c[i * 4], c[i * 4 + 1], c[i * 4 + 2])
	own /= maxi(1, L.size())
	var to := all + (own - all) * q.x
	for i in L:
		var v := (to + (Vector3(c[i * 4], c[i * 4 + 1], c[i * 4 + 2]) - own) * q.y) * f
		c[i * 4] = clampi(roundi(v.x), 0, 255)
		c[i * 4 + 1] = clampi(roundi(v.y), 0, 255)
		c[i * 4 + 2] = clampi(roundi(v.z), 0, 255)

## What hangs together in a shape: [its corners, how far it stands out from the middle].
static func _lumps(V: PackedVector3Array, I: PackedInt32Array) -> Array:
	var up := PackedInt32Array()
	up.resize(V.size())
	for i in V.size(): up[i] = i
	var by := {}
	for i in V.size():
		var k := (V[i] * 2000.0).round()
		if by.has(k): up[_root(up, i)] = _root(up, by[k])
		else: by[k] = i
	for t in range(0, I.size(), 3):
		up[_root(up, I[t + 1])] = _root(up, I[t])
		up[_root(up, I[t + 2])] = _root(up, I[t])
	var of := {}
	for i in V.size():
		var r := _root(up, i)
		if not of.has(r): of[r] = [PackedInt32Array(), 0.0]
		of[r][0].append(i)
		of[r][1] = maxf(of[r][1], absf(V[i].z))
	return of.values()

static func _root(up: PackedInt32Array, i: int) -> int:
	while up[i] != i: i = up[i]
	return i

static func _some(c: PackedByteArray, a: int, b: int, f: Vector3) -> void:
	for i in range(a * 4, b * 4, 4):
		c[i] = mini(255, roundi(c[i] * f.x))
		c[i + 1] = mini(255, roundi(c[i + 1] * f.y))
		c[i + 2] = mini(255, roundi(c[i + 2] * f.z))

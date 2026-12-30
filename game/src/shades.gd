class_name Shades
## The shades of what he builds (Robin, 2026-12-30: "Could it also help with accentuating the color of the roof or something? Im just thinking if we work with more shades of colors maybe it looks even better?"): the thatch, the timbers that bear,
## the boards or the clay between them, the carving, the logs and the stones each have a shade of their own, so that a house reads as roof, frame, wall and foot from afar. Nothing to choose and no piece more: the wood is as it is made, its shade is what is laid over it.
## Every group is moved as a whole from its mean (WAS) to the shade it is to have, so that the grain, the light plank beside the dark one and the inked edges stay.

const WAS := {"straw": "907648", "sod": "6f7a3c", "timber": "6a5239", "frame": "665039", "plank": "84684a", "clay": "b8a077", "log": "84674a", "end": "b1966e", "carve": "8c6d48", "foot": "7c6246", "case": "6e563c", "door": "84694a", "shutter": "84694a", "elm": "84684a", "moss": "55602f", "eave": "907648", "board": "8b704b", "stone": "5a5148", "floor": "927551"}

## timber: the round posts and beams; frame: the studs, rails and braces in a wall; case: what frames a door or a window; door and shutter: their leaves (a set that says only leaf means both); elm: the boards of the elm wall; moss: between the logs; eave: the cut edge and the underside of the thatch; carve: wheels and plaits; board: the wind-boards; end: where a log is sawn off.
const SETS := {
	"now": {},
	# old grey thatch over golden walls, dark timbers, a rusty red on the wind-boards (Fyrkat, Hedeby)
	"a": {"straw": "7f7663", "timber": "4a3827", "frame": "4e3c2a", "case": "4a3827", "plank": "9a7747", "clay": "d0a863", "log": "8f6f43", "end": "b8935f", "leaf": "80603a", "board": "713d2b", "carve": "b08a50", "foot": "5a4530", "stone": "68625a"},
	# thatch of this year over brown walls, dark timbers, pale boards, shutters and window frames (Skansen)
	"b": {"straw": "a68448", "timber": "47321f", "frame": "503826", "case": "a2885f", "plank": "77563a", "clay": "cdb88f", "log": "79583a", "end": "b08a58", "leaf": "967d57", "board": "a48c63", "carve": "b8955c", "foot": "5a4029", "stone": "757067"},
	# golden thatch over dark walls, the frame paler than they (Heierstad)
	"c": {"straw": "9f7f45", "timber": "8d6b44", "frame": "85633f", "case": "8d6b44", "plank": "5c412b", "clay": "a88c62", "log": "61442b", "end": "b0895a", "leaf": "8b6842", "board": "a58c62", "carve": "b89058", "foot": "553c28", "stone": "716b60"},
	# half-aged thatch over silvery oak, brown timbers, blue-grey doors and shutters (Trelleborg, Ribe)
	"d": {"straw": "927a4a", "timber": "54402e", "frame": "5a4634", "case": "54402e", "plank": "82776a", "clay": "d6cab4", "log": "83765f", "end": "a3947a", "leaf": "5c6b6b", "board": "644a34", "carve": "9c8a68", "foot": "5f5141", "stone": "66615a"},
	# honey thatch, warm mid-brown walls, dark tarred timbers, red-brown carved boards and doors (mine, out of the others)
	"e": {"straw": "a28247", "timber": "4c3725", "frame": "573f2a", "case": "4c3725", "plank": "896742", "clay": "d8c39a", "log": "856341", "end": "b8935f", "leaf": "784c34", "board": "693b2a", "carve": "bd9553", "foot": "5c422b", "stone": "6d675e"},
	# what three judges asked for who saw the six above without names: the walls and the clay of b, the frame and the red gable of e, a calmer straw whose shade is brown and not green, a deep red door, shutters of plain wood, duller moss
	"f": {"straw": "9f7b4b", "eave": "8e6245", "timber": "4a3423", "frame": "523a28", "case": "8a6b45", "plank": "80603f", "elm": "88674a", "clay": "d0bd96", "log": "7f5e3e", "end": "b0905f", "moss": "5a5236", "door": "643b2b", "shutter": "7c5b3b", "board": "653727", "carve": "ae8c56", "foot": "5a4029", "stone": "6f6a61"},
	# the same with the frames of doors and windows as dark as the timbers, and thatch a year older
	"g": {"straw": "967a57", "eave": "865f4c", "timber": "4a3423", "frame": "523a28", "case": "543c29", "plank": "896744", "elm": "8c6a4a", "clay": "d6c5a2", "log": "866544", "end": "b0905f", "moss": "5a5236", "door": "643b2b", "shutter": "7c5b3b", "board": "653727", "carve": "ae8c56", "foot": "5a4029", "stone": "6f6a61"},
}
static var now := ""
static var _made := {}
static var _to := {}             ## group -> how much of its red, green and blue

static func use(name_: String) -> void:
	now = name_
	_to = {}
	_made = {}
	for g: String in SETS.get(name_, {}):
		var a := Color(WAS[g] if g != "leaf" else WAS.door)
		var b := Color(SETS[name_][g])
		_to[g] = Vector3(b.r / a.r, b.g / a.g, b.b / a.b)
	for q in [["door", "leaf"], ["shutter", "leaf"], ["elm", "plank"], ["eave", "straw"]]: if not _to.has(q[0]) and _to.has(q[1]): _to[q[0]] = _to[q[1]]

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
	if n.begins_with("piece.post") or n.begins_with("piece.beam") or n.begins_with("piece.rake") or n.begins_with("eave") or n.begins_with("log"): return "timber"
	if n.begins_with("piece.floor"): return "floor"
	if n.begins_with("piece.found"): return "stone"
	if n.contains("leaf"): return "door"
	return "timber"

## A shape of the building pieces in its shade.
static func mesh(n: String, lod: Variant = 0) -> ArrayMesh:
	var src := Data.mesh(n, lod)
	if _to.is_empty() or src == null: return src
	var key := "%s.%s" % [n, lod]
	if _made.has(key): return _made[key]
	var a := src.surface_get_arrays(0)
	a[Mesh.ARRAY_CUSTOM0] = _over(n, src, a[Mesh.ARRAY_CUSTOM0])
	a[Mesh.ARRAY_TANGENT] = null
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.COLOUR)
	if src.has_meta("parts"): m.set_meta("parts", src.get_meta("parts"))
	_made[key] = m
	return m

static func _over(n: String, src: ArrayMesh, c: PackedByteArray) -> PackedByteArray:
	if n.contains("skirt"):      # what hides the legs of a floor
		_some(c, 0, c.size() / 4, _to.get("stone" if n.contains("skirtS") else "foot", Vector3.ONE))
		return c
	if src.has_meta("parts"):
		var P: PackedFloat32Array = src.get_meta("parts")
		for i in P.size() / 10:
			var g := _of_part(n, int(P[i * 10 + 2]), P.slice(i * 10 + 4, i * 10 + 10))
			if g in ["clay", "log"]:      # with rails in the clay, moss between the logs and their sawn ends
				_two(c, int(P[i * 10]), int(P[i * 10 + 1]), _to.get("frame" if g == "clay" else "log", Vector3.ONE), _to.get("clay" if g == "clay" else "end", Vector3.ONE))
				continue
			var f: Vector3 = _to.get(g, Vector3.ONE)
			if f != Vector3.ONE: _some(c, int(P[i * 10]), int(P[i * 10 + 1]), f)
		return c
	if n.begins_with("piece.roof") or n.begins_with("piece.ridge"):
		var straw: Vector3 = _to.get("straw", Vector3.ONE)
		var sod: Vector3 = _to.get("sod", Vector3.ONE)
		var wood: Vector3 = _to.get("timber", Vector3.ONE)
		var eave: Vector3 = _to.get("eave", Vector3.ONE)
		var up: PackedVector3Array = src.surface_get_arrays(0)[Mesh.ARRAY_NORMAL]
		for i in range(0, c.size(), 4):
			var f := wood if c[i] > c[i + 1] * 1.27 else sod if c[i] < c[i + 1] * 1.04 else straw if up[i / 4].y > 0.3 else eave
			c[i] = mini(255, roundi(c[i] * f.x))
			c[i + 1] = mini(255, roundi(c[i + 1] * f.y))
			c[i + 2] = mini(255, roundi(c[i + 2] * f.z))
		return c
	_some(c, 0, c.size() / 4, _to.get(_of_shape(n), Vector3.ONE))
	return c

## What is brown in it goes one way, what is pale the other, and the moss its own.
static func _two(c: PackedByteArray, a: int, b: int, brown: Vector3, pale: Vector3) -> void:
	var moss: Vector3 = _to.get("moss", Vector3.ONE)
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

class_name Shades
## The shades of what he builds (Robin, 2026-12-30: "Could it also help with accentuating the color of the roof or something? Im just thinking if we work with more shades of colors maybe it looks even better?"): the thatch, the timbers that bear,
## the boards or the clay between them, the carving, the logs and the stones each have a shade of their own, so that a house reads as roof, frame, wall and foot from afar. Nothing to choose and no piece more: the wood is as it is made, its shade is what is laid over it.
## Every group is moved as a whole from its mean (WAS) to the shade it is to have, so that the grain, the light plank beside the dark one and the inked edges stay.

const WAS := {"straw": "907648", "sod": "6f7a3c", "timber": "6a5239", "frame": "665039", "plank": "84684a", "clay": "9e8663", "log": "80683f", "end": "9d815d", "carve": "8c6d48", "foot": "7c6246", "case": "6e563c", "leaf": "84694a", "board": "8b704b", "stone": "5a5148", "floor": "927551"}

## timber: the round posts and beams; frame: the studs, rails and braces in a wall; case: what frames a door or a window; leaf: doors and shutters; carve: wheels and plaits; board: the wind-boards; end: where a log is sawn off.
const SETS := {
	"now": {},
	# old grey thatch over golden walls, dark timbers, a rusty red on the wind-boards (Fyrkat, Hedeby)
	"a": {"straw": "7f7663", "timber": "4a3827", "frame": "4e3c2a", "case": "4a3827", "plank": "9a7747", "clay": "b8935a", "log": "8f6f43", "end": "a9875a", "leaf": "80603a", "board": "713d2b", "carve": "b08a50", "foot": "5a4530", "stone": "68625a"},
	# thatch of this year over brown walls, dark timbers, pale boards, shutters and window frames (Skansen)
	"b": {"straw": "a68448", "timber": "47321f", "frame": "503826", "case": "a2885f", "plank": "77563a", "clay": "b39f7a", "log": "79583a", "end": "a07a4e", "leaf": "967d57", "board": "a48c63", "carve": "b8955c", "foot": "5a4029", "stone": "757067"},
	# golden thatch over dark walls, the frame paler than they (Heierstad)
	"c": {"straw": "9f7f45", "timber": "8d6b44", "frame": "85633f", "case": "8d6b44", "plank": "5c412b", "clay": "8e7350", "log": "61442b", "end": "a07a4c", "leaf": "8b6842", "board": "a58c62", "carve": "b89058", "foot": "553c28", "stone": "716b60"},
	# half-aged thatch over silvery oak, brown timbers, blue-grey doors and shutters (Trelleborg, Ribe)
	"d": {"straw": "927a4a", "timber": "54402e", "frame": "5a4634", "case": "54402e", "plank": "82776a", "clay": "bdb09a", "log": "83765f", "end": "94866c", "leaf": "5c6b6b", "board": "644a34", "carve": "9c8a68", "foot": "5f5141", "stone": "66615a"},
	# honey thatch, warm mid-brown walls, dark tarred timbers, red-brown carved boards and doors (mine, out of the others)
	"e": {"straw": "a28247", "timber": "4c3725", "frame": "573f2a", "case": "4c3725", "plank": "896742", "clay": "c2ab82", "log": "856341", "end": "a98556", "leaf": "784c34", "board": "693b2a", "carve": "bd9553", "foot": "5c422b", "stone": "6d675e"},
}
static var now := ""
static var _made := {}
static var _to := {}             ## group -> how much of its red, green and blue

static func use(name_: String) -> void:
	now = name_
	_to = {}
	_made = {}
	for g: String in SETS.get(name_, {}):
		var a := Color(WAS[g])
		var b := Color(SETS[name_][g])
		_to[g] = Vector3(b.r / a.r, b.g / a.g, b.b / a.b)

const OF_ROLE := {Joinery.POST: "timber", Joinery.TONGUE: "frame", Joinery.PEG: "end", Joinery.SPAN: "frame", Joinery.OUTER: "frame", Joinery.PLANK: "plank", Joinery.BATTEN: "plank", Joinery.STUD: "frame", Joinery.BAY: "frame", Joinery.BRACE: "frame",
	Joinery.WHEEL: "carve", Joinery.POINT: "carve", Joinery.PLAIT: "carve", Joinery.LINE: "carve", Joinery.STUB: "end", Joinery.LONG: "log", Joinery.CLAMP: "stone", Joinery.BOARD: "floor", Joinery.JOIST: "timber", Joinery.PATCH: "clay", Joinery.HOLE: "frame"}

## The group of one part of a wall: by its role, and round doors and windows by where it lies (q: from x, to x, from y, to y, from z, to z).
static func _of_part(name_: String, role: int, q: PackedFloat32Array) -> String:
	var k := name_.get_slice(".", 1)
	if k in ["window", "door"] and role in [Joinery.KEEP, Joinery.OUTER]:
		var tall := q[3] - q[2]
		if q[5] < 0.06: return "plank"
		if tall < 0.045: return "end" if q[1] - q[0] < 0.05 else ""      # a peg; the irons stay as they are
		if q[4] > 0.08 or q[5] < -0.08: return "carve" if tall < 0.16 and q[5] - q[4] < 0.02 else "leaf"
		return "frame" if q[3] < 0.2 or q[2] > 2.6 else "case"
	if role == Joinery.SPAN:
		if k == "daub": return "clay"
		if k in Joinery.LOGS: return "log"
	if k in Joinery.STONES: return "stone"
	return OF_ROLE.get(role, "")

## Which group a whole shape is of, straw and sod apart from the wood in it.
static func _of_shape(n: String) -> String:
	if n.begins_with("wind"): return "board"
	if n.begins_with("gable"): return "plank"
	if n.begins_with("piece.post") or n.begins_with("piece.beam") or n.begins_with("piece.rake") or n.begins_with("eave") or n.begins_with("log"): return "timber"
	if n.begins_with("piece.floor"): return "floor"
	if n.begins_with("piece.found"): return "stone"
	if n.contains("leaf"): return "leaf"
	if n.begins_with("propStone"): return "stone"      # what is on a wall's face (faces.gd)
	if n.begins_with("hood"): return "board"
	if n.begins_with("hung") or n.begins_with("roundShield"): return ""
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
			var f: Vector3 = _to.get(_of_part(n, int(P[i * 10 + 2]), P.slice(i * 10 + 4, i * 10 + 10)), Vector3.ONE)
			if f != Vector3.ONE: _some(c, int(P[i * 10]), int(P[i * 10 + 1]), f)
		return c
	if n.begins_with("piece.roof") or n.begins_with("piece.ridge") or n.begins_with("hoodA"):
		var straw: Vector3 = _to.get("straw", Vector3.ONE)
		var sod: Vector3 = _to.get("sod", Vector3.ONE)
		var wood: Vector3 = _to.get("timber", Vector3.ONE)
		for i in range(0, c.size(), 4):
			var f := wood if c[i] > c[i + 1] * 1.27 else straw if c[i] > c[i + 1] * 1.04 else sod
			c[i] = mini(255, roundi(c[i] * f.x))
			c[i + 1] = mini(255, roundi(c[i + 1] * f.y))
			c[i + 2] = mini(255, roundi(c[i + 2] * f.z))
		return c
	_some(c, 0, c.size() / 4, _to.get(_of_shape(n), Vector3.ONE))
	return c

static func _some(c: PackedByteArray, a: int, b: int, f: Vector3) -> void:
	for i in range(a * 4, b * 4, 4):
		c[i] = mini(255, roundi(c[i] * f.x))
		c[i + 1] = mini(255, roundi(c[i + 1] * f.y))
		c[i + 2] = mini(255, roundi(c[i + 2] * f.z))

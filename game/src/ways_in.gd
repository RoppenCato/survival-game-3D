class_name WaysIn
extends RefCounted
## The ways into a guarded place (docs/raid-3d.md, "Ways in"): doors barred from within, gates, and what opens them: an axe, a ram, a knife put through the crack to lift the bar, or somebody inside who
## comes out. Fire is raid_fire.gd's, the walls themselves are raid_wall.gd's. A door gives in stages, and every blow at it is heard far off.

const HOLDS := {"bar": 8.0, "lock": 10.0, "gate": 36.0}      ## a light axe's blows it stands
const BITE := {"axe": 1.0, "great": 1.6, "long": 0.6, "club": 0.7, "pick": 0.9, "sword": 0.35, "spear": 0.2, "fist": 0.12, "ram": 6.0}
const PRY := 3.2                  ## seconds to lift a bar with a blade through the crack

static var bars: Array = []       ## {k: "door", kind, d: the Village.Door or null, x, y, z, r, hp, max, wall, marks: [Node3D], leaves: [Node3D], room}
static var _pry := {}

static func start() -> void:
	bars = []
	_pry = {}

## The door nearest to a place is barred. kind: bar (within; lifted from there or with a blade), lock (nobody lifts it).
static func bar(x: float, z: float, kind := "bar") -> Variant:
	var d: Village.Door = null
	var m := 3.0
	for q in Village.doors:
		var l := Vector2(q.x - x, q.z - z).length()
		if l < m:
			m = l
			d = q
	if d == null: return null
	for b: Dictionary in bars: if is_same(b.d, d): return b
	if d.held == "gone": return null
	d.held = "bar"
	d.want = false
	d.open = 0.0
	Village.it._hang(d)
	var b := {"k": "door", "kind": kind, "d": d, "x": d.x, "y": d.y, "z": d.z, "r": 0.10, "hp": HOLDS[kind], "max": HOLDS[kind], "marks": [], "off": false,
		"wall": [d.x - 0.56, d.z, d.x + 0.56, d.z, 0.12, d.y + 2.6, d.y - 0.6, 0.0], "room": Houses.room_at(d.x, d.z - 0.9)}
	Things.add_wall(b.wall)
	bars.append(b)
	_shut(Vector2(d.x, d.z), true)
	return b

## The people of the place know that they cannot go through there, and when they can again.
static func _shut(at: Vector2, on: bool, half := 0.12) -> void:
	var net: Net = Wits.net
	if net == null: return
	var x := -half
	while x <= half + 0.01:
		for n in 5:
			var k := net.at(at.x + x, at.y - 0.4 + n * 0.2)
			if k < 0: continue
			net.free[k] = 0 if on else 1
			net.grid.set_point_solid(Vector2i(k % net.w, k / net.w), on)
		x += 0.24

## Lifted: it is a door like others from then on.
static func unbar(b: Dictionary) -> void:
	if b.off: return
	_away(b)
	if b.d: b.d.held = ""
	Snd.at("bar_door", Vector3(b.x, b.y + 1.0, b.z), 0.7, 1.1)

static func _away(b: Dictionary) -> void:
	b.off = true
	bars.erase(b)
	if b.wall: Things.drop_wall(b.wall)
	_shut(Vector2(b.x, b.z), false, 0.12 if b.d else 1.4)

## The bar whose room somebody stands in, or null: he can lift it, she can sit behind it.
static func of_room(x: float, z: float) -> Variant:
	var r: Variant = Houses.room_at(x, z)
	if r == null: return null
	for b: Dictionary in bars: if b.kind == "bar" and is_same(b.room, r): return b
	return null

# ---------------------------------------------------------------- struck

## What he stands before and could strike, for Fight._wood_or_stone.
static func before(h: Hero, yaw: float) -> Variant:
	for b: Dictionary in bars:
		var e := Vector2(b.x - h.p.x, b.z - h.p.z)
		if e.length() < (2.1 if b.kind != "gate" else 3.0) and absf(h.p.y - b.y) < 1.8 and absf(angle_difference(yaw, atan2(e.x, e.y))) < 1.0: return b
	return null

## His blow, or his shoulder or foot (Gather.strike, Fight.bash).
static func struck(b: Dictionary, tool: Variant, h: Hero) -> String:
	var k: float = BITE.get(Fight.hand_kind() if tool else "fist", 0.3) * (Play.ITEM[tool].get("pw", 1.0) if tool and Gather.is_axe(tool) else 1.0)
	Fight.hold(0.05)
	beat(b, k, h.p)
	return "wood"

static func beat(b: Dictionary, k: float, from: Vector3) -> void:
	if b.off: return
	var was: float = b.hp / b.max
	b.hp -= k
	var side := signf(from.z - b.z) if absf(from.z - b.z) > 0.05 else 1.0
	var at := Vector3(b.x + randf_range(-0.25, 0.25), b.y + randf_range(1.0, 1.5), b.z + side * 0.12)
	Snd.at("ram_hit" if k > 3.0 else "door_hit", at, 1.0 if k >= 0.6 else 0.7, randf_range(0.94, 1.06))
	Bits.burst("chip", at, int(5 + 9 * minf(k, 2.0)), 0.05, 1.0, Vector3(0, 0.6, side * 2.0))
	Raid.noise(at, "door" if k >= 0.6 else "clash")
	var now: float = b.hp / b.max
	if now <= 0.0: _gives(b, side)
	elif int(now * 3.0) < int(was * 3.0) or was == 1.0: _mark(b, side, 1.0 - now)

## A splintered gash in the boards, larger the worse it stands.
static func _mark(b: Dictionary, side: float, worn: float) -> void:
	var m := MeshInstance3D.new()
	m.mesh = _hole(b.marks.size(), 0.16 + 0.42 * worn)
	m.material_override = Main.it.things.mats.held
	Main.it.add_child(m)
	m.position = Vector3(b.x + [-0.05, 0.12, -0.16][b.marks.size() % 3], b.y + 1.22, b.z + side * (0.10 if b.d else 0.16))
	if side < 0.0: m.rotation.y = PI
	b.marks.append(m)

## A ragged hole along the grain with pale split wood round it.
static func _hole(i: int, big: float) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 40 + i
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var col := PackedByteArray()
	for ring: Array in [[1.0, Color("d9b179"), 0.0], [0.72, Color("1c120c"), 0.004]]:
		var rim := []
		for j in 14:
			var a := j / 14.0 * TAU
			var r: float = big * ring[0] * rng.randf_range(0.72, 1.15) * (1.0 + 0.5 * absf(sin(a)))
			rim.append(Vector3(cos(a) * r * 0.42, sin(a) * r, ring[2]))
		for j in 14:
			for p: Vector3 in [Vector3(0, 0, ring[2]), rim[j], rim[(j + 1) % 14]]:
				v.append(p)
				n.append(Vector3(0, 0, 1))
				col.append_array([ring[1].r8, ring[1].g8, ring[1].b8, 0])
	return shape(v, n, col)

static func shape(v: PackedVector3Array, n: PackedVector3Array, col: PackedByteArray) -> ArrayMesh:
	var o := []
	o.resize(Mesh.ARRAY_MAX)
	o[Mesh.ARRAY_VERTEX] = v
	o[Mesh.ARRAY_NORMAL] = n
	o[Mesh.ARRAY_CUSTOM0] = col
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, o, [], {}, Data.COLOUR)
	return m

static func _gives(b: Dictionary, side: float) -> void:
	for m: Node3D in b.marks: m.queue_free()
	b.marks = []
	_away(b)
	var at := Vector3(b.x, b.y + 1.0, b.z)
	Snd.at("gate_break" if b.kind == "gate" else "door_break", at, 1.2)
	Bits.burst("chip", at, 34, 0.5, 1.4, Vector3(0, 1.0, -side * 2.5))
	Bits.burst("dust", at, 10, 0.5, 1.0, Vector3(0, 0.2, -side))
	if b.d:
		var d: Village.Door = b.d
		d.held = "gone"
		d.open = 1.0
		# the leaf lies on the floor within, thrown the way of the blow
		var X: Transform3D = d.shut
		var flat := Basis(Vector3.RIGHT, -side * (PI / 2.0 - 0.05)) * X.basis
		Things.it.move_thing(["bLeaf_1", d.n], Transform3D(Basis(Vector3.UP, 0.22 * side) * flat, X.origin + Vector3(0.05, 0.07 - 0.0, -side * 0.35)))
	for l: Node3D in b.get("leaves", []): RaidWall.leaf_falls(l, side)
	Raid.broken(b)

# ---------------------------------------------------------------- a blade through the crack

static func what(add: Callable, p: Vector3) -> void:
	if not _pry.is_empty(): return
	for b: Dictionary in bars:
		var e := Vector2(b.x - p.x, b.z - p.z).length()
		if e > 1.7 or absf(p.y - b.y) > 1.5: continue
		if is_same(Houses.room_at(p.x, p.z), b.room) and b.room != null: add.call("Lift the bar", b.x, b.y + 1.3, b.z, e - 0.5, unbar.bind(b))
		elif b.kind == "bar" and Fight.hand_kind() in ["sword", "axe"]: add.call("Work the bar up", b.x, b.y + 1.3, b.z, e - 0.5, _pries.bind(b))

static func _pries(b: Dictionary) -> void:
	var h: Hero = Main.it.hero
	_pry = {"b": b, "t": PRY, "at": h.p}
	h.act("idle", {"track": "pick", "dur": PRY, "hit": 0.5, "root": true})

static func tick(dt: float) -> void:
	if _pry.is_empty(): return
	var h: Hero = Main.it.hero
	if h.down or h.p.distance_to(_pry.at) > 0.5 or _pry.b.off:
		_pry = {}
		return
	var was: float = _pry.t
	_pry.t -= dt
	if int(was / 0.9) != int(_pry.t / 0.9): Snd.at("creak", h.p, 0.3, 1.3)
	if _pry.t <= 0.0:
		unbar(_pry.b)
		Raid.noise(h.p, "bent")
		_pry = {}

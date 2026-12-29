class_name WaysIn
extends RefCounted
## The ways into a guarded place (docs/raid-3d.md, "Ways in"): doors barred from within, gates, and what opens them: an axe, a ram, a knife put through the crack to lift the bar, or somebody inside who
## comes out. Fire is raid_fire.gd's, the walls themselves are raid_wall.gd's. A door gives in stages, and every blow at it is heard far off.

const HOLDS := {"bar": 8.0, "lock": 10.0, "gate": 36.0, "small": 20.0}      ## a light axe's blows it stands
const BITE := {"axe": 1.0, "great": 1.6, "long": 0.6, "club": 0.7, "pick": 0.9, "sword": 0.35, "spear": 0.2, "fist": 0.12, "ram": 6.0}
const PRY := 3.2                  ## seconds to lift a bar with a blade through the crack
const PRY_GATE := 6.4             ## and the heavier one of a town's small gate
const BURNS := 42.0               ## seconds a gate stands with fire at its foot

static var bars: Array = []       ## {k: "door", kind, d: the Village.Door or null, x, y, z, r, hp, max, wall, marks: [Node3D], leaves: [Node3D], room}
static var _pry := {}
static var _his := {}             ## doors he has opened by force or craft: nobody bars them again under his hands

static func start() -> void:
	for b: Dictionary in bars: if b.has("burns"): _quench(b)
	bars = []
	_pry = {}
	_his = {}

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
	var o := Vector2(sin(d.a), cos(d.a))
	var s := Vector2(cos(d.a), -sin(d.a)) * 0.56
	var b := {"k": "door", "kind": kind, "d": d, "x": d.x, "y": d.y, "z": d.z, "a": d.a, "r": 0.10, "hp": HOLDS[kind], "max": HOLDS[kind], "marks": [], "off": false,
		"wall": [d.x - s.x, d.z - s.y, d.x + s.x, d.z + s.y, 0.12, d.y + 2.6, d.y - 0.6, 0.0], "room": Houses.room_at(d.x - o.x * 0.9, d.z - o.y * 0.9)}
	Things.add_wall(b.wall)
	bars.append(b)
	_shut(b, true)
	return b

## A place by a door or a gate as it lies turned: so far across it, so far out from it.
static func by(b: Dictionary, across: float, out: float) -> Vector2:
	var a: float = b.a
	return Vector2(b.x + cos(a) * across + sin(a) * out, b.z - sin(a) * across + cos(a) * out)
## How far out from it somebody stands; less than nought: within.
static func out_of(b: Dictionary, x: float, z: float) -> float: return (x - b.x) * sin(b.a) + (z - b.z) * cos(b.a)

## The people of the place know that they cannot go through there, and when they can again.
static func _shut(b: Dictionary, on: bool) -> void:
	var net: Net = Wits.net
	if net == null: return
	var half: float = 0.12 if b.d else b.w / 2.0
	var x := -half
	while x <= half + 0.01:
		for n in 5:
			var p := by(b, x, -0.4 + n * 0.2)
			var k := net.at(p.x, p.y)
			if k < 0: continue
			net.solid(k, on)
		x += 0.24

## Broken in some days ago, and nobody has mended it yet: the leaf stands leaned aside.
static func off_already(x: float, z: float) -> void:
	for d in Village.doors:
		if Vector2(d.x - x, d.z - z).length() > 0.5 or d.held == "gone": continue
		d.held = "gone"
		d.open = 1.0
		Village.it._hang(d)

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
	if b.has("burns"): _quench(b)
	_shut(b, false)

## The bar whose room somebody stands in, or null: he can lift it, she can sit behind it.
static func of_room(x: float, z: float) -> Variant:
	var r: Variant = Houses.room_at(x, z)
	if r == null: return null
	for b: Dictionary in bars: if b.kind == "bar" and is_same(b.room, r): return b
	return null

## The barred door that keeps somebody within from where he will go, in whichever room of the house he is, or null. Whoever is inside has the key as well: a ship's captain stood behind the lock of his own store
## and struck at its door from within (tests/raid_plays.gd, Vesterborg, 2026-12-29).
static func way_out(at: Vector2, to: Vector2) -> Variant:
	var net: Net = Wits.net
	if net == null: return of_room(at.x, at.y)
	var mine := net.part(net.beside(at.x, at.y))
	if mine < 0 or mine == net.part(net.beside(to.x, to.y)): return null
	var best: Variant = null
	var m := 1e9
	for b: Dictionary in bars:
		if b.kind == "gate": continue
		var i := by(b, 0.0, -0.75)
		var o := by(b, 0.0, 0.75)
		var d := at.distance_to(i) + o.distance_to(to)
		if d >= m or net.part(net.beside(i.x, i.y)) != mine or net.part(net.beside(o.x, o.y)) == mine: continue
		m = d
		best = b
	return best

static func his(d: Village.Door) -> bool: return _his.has(d)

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
	var side := 1.0 if out_of(b, from.x, from.z) >= 0.0 else -1.0
	var p := by(b, randf_range(-0.25, 0.25), side * 0.12)
	var way := by(b, 0.0, side) - Vector2(b.x, b.z)
	var at := Vector3(p.x, b.y + randf_range(1.0, 1.5), p.y)
	Snd.at("ram_hit" if k > 3.0 else "door_hit", at, 1.0 if k >= 0.6 else 0.7, randf_range(0.94, 1.06))
	Bits.burst("chip", at, int(5 + 9 * minf(k, 2.0)), 0.05, 1.0, Vector3(way.x * 2.0, 0.6, way.y * 2.0))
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
	var p := by(b, [-0.05, 0.12, -0.16][b.marks.size() % 3], side * (0.10 if b.d else 0.16))
	m.position = Vector3(p.x, b.y + 1.22, p.y)
	m.rotation.y = b.a + (PI if side < 0.0 else 0.0)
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
	var way := by(b, 0.0, -side) - Vector2(b.x, b.z)
	Bits.burst("chip", at, 34, 0.5, 1.4, Vector3(way.x * 2.5, 1.0, way.y * 2.5))
	Bits.burst("dust", at, 10, 0.5, 1.0, Vector3(way.x, 0.2, way.y))
	if b.d:
		var d: Village.Door = b.d
		d.held = "gone"
		d.open = 1.0
		# the leaf lies on the floor within, thrown the way of the blow
		var X: Transform3D = d.shut
		var flat := Basis(Vector3(cos(d.a), 0, -sin(d.a)), -side * (PI / 2.0 - 0.05)) * X.basis
		Things.it.move_thing(d.q, Transform3D(Basis(Vector3.UP, 0.22 * side) * flat, X.origin + Vector3(way.x * 0.35, 0.07, way.y * 0.35)))
	for l: Node3D in b.get("leaves", []): RaidWall.leaf_falls(l, side, b.a)
	Raid.broken(b)

# ---------------------------------------------------------------- a blade through the crack

static func what(add: Callable, p: Vector3) -> void:
	if not _pry.is_empty(): return
	for b: Dictionary in bars:
		var e := Vector2(b.x - p.x, b.z - p.z).length()
		if b.kind == "gate" and e < 2.6 and absf(p.y - b.y) < 1.5 and out_of(b, p.x, p.z) < 0.0: add.call("Open the gate", b.x, b.y + 1.4, b.z, e - 1.5, _throw_open.bind(b))      # from within: whoever got over the wall lets the others in
		if b.kind == "gate" and e < 2.6 and absf(p.y - b.y) < 1.5 and out_of(b, p.x, p.z) > 0.0 and Fight.torch_lit() and not b.has("burns") and Sky3.now.rain < 0.3:
			add.call("Set fire to the gate", b.x, b.y + 1.0, b.z, e - 0.2, _fires.bind(b))
		if e > 1.7 or absf(p.y - b.y) > 1.5: continue
		if is_same(Houses.room_at(p.x, p.z), b.room) and b.room != null: add.call("Lift the bar", b.x, b.y + 1.3, b.z, e - 0.5, unbar.bind(b))
		elif (b.kind == "bar" or b.get("small", false)) and out_of(b, p.x, p.z) > 0.0 and Fight.hand_kind() in ["sword", "axe"]: add.call("Work the bar up", b.x, b.y + 1.3, b.z, e - 0.5, _pries.bind(b))

static func _throw_open(b: Dictionary) -> void:
	for g: Dictionary in RaidWall.gates: if g.bar != null and is_same(g.bar, b): return RaidWall.throw_open(g)

static func _pries(b: Dictionary) -> void:
	var h: Hero = Main.it.hero
	var t := PRY_GATE if b.kind == "gate" else PRY
	_pry = {"b": b, "t": t, "at": h.p}
	h.act("idle", {"track": "pick", "dur": t, "hit": 0.5, "root": true})

## The torch laid at the foot of a gate: it burns till it gives, and whoever is near hears and sees it.
static func _fires(b: Dictionary) -> void:
	var h: Hero = Main.it.hero
	h.act("pickup", {"track": "pick", "dur": 0.9, "hit": 0.5, "root": true})
	Play.later(0.5, func() -> void:
		if b.off or b.has("burns"): return
		Play.pay({"torch": 1})
		Play.wear()
		b.burns = 0.0
		b.lit = []
		b.lamp = Lights.source(Vector3(b.x, b.y + 1.2, b.z), 0.0, 14.0, Color(1.0, 0.55, 0.24), 0.5)
		Snd.at("roof_catch", Vector3(b.x, b.y + 0.4, b.z), 0.8))

static func _burn(b: Dictionary, dt: float) -> void:
	var was: float = b.burns
	b.burns += dt
	var u: float = b.burns / BURNS
	if Sky3.now.rain > 0.5 or b.off: return _quench(b)
	for i in 5:      # it climbs from the middle outwards
		if b.lit.size() > i or u < i * 0.13: continue
		var f := Flame.make([0.9, 0.7, 0.75, 0.6, 0.65][i])
		var q := by(b, [0.0, -0.55, 0.6, -0.95, 1.0][i] * minf(1.0, b.w / 3.0), 0.16)
		f.position = Vector3(q.x, b.y + [0.05, 0.1, 0.35, 0.8, 1.1][i], q.y)
		Main.it.add_child(f)
		b.lit.append(f)
	b.lamp.e = 2.6 * smoothstep(0.0, 0.4, u) * (0.9 + 0.1 * sin(b.burns * 11.0))
	if int(was / 4.0) != int(b.burns / 4.0): Raid.noise(Vector3(b.x, b.y + 1.2, b.z), "door" if u > 0.25 else "clash")
	b.hp -= b.max * dt / BURNS
	if b.hp <= 0.0: _gives(b, 1.0)

static func _quench(b: Dictionary) -> void:
	for f: Node3D in b.get("lit", []): if is_instance_valid(f): f.queue_free()
	if b.has("lamp"): Lights.drop(b.lamp)
	for k: String in ["burns", "lit", "lamp"]: b.erase(k)

static func tick(dt: float) -> void:
	for b: Dictionary in bars.duplicate(): if b.has("burns"): _burn(b, dt)
	if _pry.is_empty(): return
	var h: Hero = Main.it.hero
	if h.down or h.p.distance_to(_pry.at) > 0.5 or _pry.b.off:
		_pry = {}
		return
	var was: float = _pry.t
	_pry.t -= dt
	if int(was / 0.9) != int(_pry.t / 0.9): Snd.at("pry", h.p, 0.4, randf_range(0.94, 1.06))
	if _pry.t <= 0.0:
		_his[_pry.b.d] = true
		if _pry.b.kind == "gate": _throw_open(_pry.b)
		else: unbar(_pry.b)
		Raid.noise(h.p, "bent")
		_pry = {}

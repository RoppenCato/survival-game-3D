class_name RaidWall
extends RefCounted
## What is raised round a guarded place: palisades of pointed logs along angled runs, on a bank of earth where the place is a town; gates of two leaves; watch towers one can climb; a stretch that has
## fallen down and never been mended; and a ladder that can be leaned on it (docs/raid-3d.md, "Ways in"). Made in code, one shape for each stretch.

const LOGS := ["7b6248", "6d573f", "86704f", "74604a"]
const HIGH := 3.2

static var gates: Array = []      ## {x, z, y, w, leaves, to: 1 open, now, bar: what bars it or null}
static var grates: Array = []     ## of the water gates: {node, down, now, x, z, a, wall}
static var lows: Array = []       ## where one gets over: {a, b: Vector2 (outside, inside), high}
static var runs: Array = []       ## [Vector2, Vector2, top, half its thickness]: the stretches a hook holds on (src/hook.gd)
static var _falling: Array = []

static func start() -> void:
	gates = []
	lows = []
	grates = []
	runs = []
	_falling = []
	Hook.new_world()

## Logs and boards laid into one shape. Colours as the things in his hands have them (Data.COLOUR).
class Wood:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedByteArray()
	var ix := PackedInt32Array()

	func log(a: Vector3, b: Vector3, r0: float, r1: float, col: Color, tip := 0.0, sides := 7) -> void:
		var u := (b - a).normalized()
		var s := u.cross(Vector3.UP if absf(u.y) < 0.9 else Vector3.RIGHT).normalized()
		var w := s.cross(u)
		var at := v.size()
		var pale := col.lightened(0.28)
		for i in sides + 1:
			var e := s * cos(i * TAU / sides) + w * sin(i * TAU / sides)
			_put(a + e * r0, e, col.darkened(0.18))
			_put(b + e * r1, e, col)
			_put(b + e * r1, (e + u * 0.5).normalized(), pale)
			_put(b + u * tip, u if tip <= 0.0 else (e + u * 0.5).normalized(), pale)
			if i == 0: continue
			var k := at + i * 4
			for q: int in [k - 4, k, k - 3, k - 3, k, k + 1, k - 2, k + 2, k - 1]: ix.append(q)
			if tip > 0.0: for q: int in [k + 2, k + 3, k - 1]: ix.append(q)

	## A board: its middle, half its measures, how it is turned.
	func board(at: Vector3, half: Vector3, B: Basis, col: Color) -> void:
		for f: Array in [[0, 1], [0, -1], [1, 1], [1, -1], [2, 1], [2, -1]]:
			var u := Vector3.ZERO
			u[f[0]] = f[1]
			var s := Vector3.ZERO
			s[(int(f[0]) + 1) % 3] = 1.0
			var w := u.cross(s)
			var k := v.size()
			for q: Array in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
				_put(at + B * ((u + s * q[0] + w * q[1]) * half), B * u, col)
			ix.append_array([k, k + 2, k + 1, k, k + 3, k + 2])

	func _put(p: Vector3, m: Vector3, col: Color) -> void:
		v.append(p)
		n.append(m)
		c.append_array([col.r8, col.g8, col.b8, 0])

	func mesh() -> ArrayMesh:
		var o := []
		o.resize(Mesh.ARRAY_MAX)
		o[Mesh.ARRAY_VERTEX] = v
		o[Mesh.ARRAY_NORMAL] = n
		o[Mesh.ARRAY_CUSTOM0] = c
		o[Mesh.ARRAY_INDEX] = ix
		var m := ArrayMesh.new()
		if v.size(): m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, o, [], {}, Data.COLOUR)
		return m

	func node(at := Vector3.ZERO) -> MeshInstance3D:
		var i := MeshInstance3D.new()
		i.mesh = mesh()
		i.material_override = Main.it.things.mats.held
		i.position = at
		Main.it.add_child(i)
		return i

static func tone(i: int) -> Color: return Color(LOGS[i % LOGS.size()])

# ---------------------------------------------------------------- laid out

## All a place has of this. at: the place's middle in the world.
static func build(P: Dictionary, at: Vector2) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(P.seed) * 31
	for r: Dictionary in P.get("walls", []): _run(r.pts.map(func(q: Array) -> Vector2: return at + Vector2(q[0], q[1])), r.get("high", HIGH), r.get("low", []), rng, 1.0)
	for l: Dictionary in lows:      # b is within
		if l.b.distance_to(at) > l.a.distance_to(at) and l.a.distance_to(at) < 110.0:
			var q: Vector2 = l.a
			l.a = l.b
			l.b = q
	if P.has("slip"): _slip(at + Vector2(P.slip[0], P.slip[1]), at + Vector2(P.slip[2], P.slip[3]))
	for g: Dictionary in P.get("gates", []): _gate(at + Vector2(g.x, g.z), g.get("w", 2.8), g.get("open", true), g.get("a", 0.0 if g.z > 0.0 else PI))
	for t: Array in P.get("towers", []): _tower(at + Vector2(t[0], t[1]), t[2] if t.size() > 2 else 0.0)
	var not_by: Array = P.get("gates", []).map(func(g: Dictionary) -> Array: return [at + Vector2(g.x, g.z), 6.0]) + P.get("towers", []).map(func(t: Array) -> Array: return [at + Vector2(t[0], t[1]), 4.6])
	for l: Dictionary in lows: not_by.append([(l.a + l.b) / 2.0, 7.0])
	for r: Dictionary in P.get("walls", []): Hook.palisade(r.pts.map(func(q: Array) -> Vector2: return at + Vector2(q[0], q[1])), r.get("high", HIGH), at, not_by)

## The gateways of a town of stone, which stand already (home.json, "gates"): the leaves in them are hung here, and go shut and are rammed like the others. box: the town.
static func hang(box: Rect2) -> void:
	for q: Array in Data.home().walls:
		if q[4] < 1.0 or not box.has_point(Vector2(q[0] + q[2], q[1] + q[3]) / 2.0): continue
		runs.append([Vector2(q[0], q[1]), Vector2(q[2], q[3]), q[5], q[4]])
	for g: Dictionary in Data.home().get("gates", []):
		if not box.has_point(Vector2(g.x, g.z)): continue
		if Land.height(g.x, g.z) < -0.6: _grate(Vector2(g.x, g.z), g.wide, g.a)
		else: _gate(Vector2(g.x, g.z), g.wide, true, g.a, false)

const TEETH := 0.75               ## so far over the water its grate comes down: no boat goes in, a swimmer does

## A water gate has no leaves. By day its grate hangs up in the arch, by night it is let down to just over the water, and nobody watches it ("The fish go in by it").
static func _grate(at: Vector2, wide: float, a: float) -> void:
	var W := Wood.new()
	var n := roundi(wide / 0.42)
	for i in n:
		var x := (i + 0.5) * wide / n - wide / 2.0
		W.board(Vector3(x, 1.9, 0), Vector3(0.055, 1.9, 0.05), Basis.IDENTITY, tone(i))
		W.board(Vector3(x, -0.06, 0), Vector3(0.03, 0.1, 0.03), Basis.IDENTITY, tone(1))
	for k in 6: W.board(Vector3(0, 0.3 + k * 0.62, 0.06), Vector3(wide / 2.0, 0.06, 0.03), Basis.IDENTITY, tone(k))
	var node := W.node(Vector3(at.x, TEETH + 0.16, at.y))
	node.rotation.y = a
	var s := Vector2(cos(a), -sin(a)) * wide / 2.0
	grates.append({"node": node, "down": false, "now": 0.0, "x": at.x, "z": at.y, "a": a, "wall": [at.x - s.x, at.y - s.y, at.x + s.x, at.y + s.y, 0.12, TEETH + 4.0, TEETH, 0.0]})
	_let(grates[-1])

static func _let(g: Dictionary) -> void:
	if not is_instance_valid(g.node): return
	g.node.visible = g.now > 0.02
	g.node.position.y = TEETH + 0.16 + 3.7 * (1.0 - g.now)

## A slip of boards out of the water, where the boats that go in by the water gate are unloaded. foot, top: its ends.
static func _slip(foot: Vector2, top: Vector2) -> void:
	var y0 := -1.0
	var y1 := Land.height(top.x, top.y) + 0.05
	var long := foot.distance_to(top)
	var a := atan2(top.x - foot.x, top.y - foot.y)
	var up := Vector3(0, y1 - y0, long).normalized()
	var lean := Basis(Vector3.RIGHT, -atan2(y1 - y0, long))
	var W := Wood.new()
	var n := roundi(long / 0.32)
	for i in n:
		var u := (i + 0.5) / n
		W.board(Vector3(0, lerpf(y0, y1, u) - 0.05, u * long), Vector3(1.25 + 0.04 * (i * 7 % 3), 0.045, 0.145), lean, tone(i))
		if i % 3 == 1: W.board(Vector3(0, lerpf(y0, y1, u) + 0.015, u * long), Vector3(0.95, 0.025, 0.035), lean, tone(1))
	for s: float in [-1.0, 1.0]:
		W.log(Vector3(s * 0.95, y0 - 0.2, 0) - up * 0.2, Vector3(s * 0.95, y1 - 0.2, long) - up * 0.2, 0.11, 0.11, tone(2))
		for u: float in [0.04, 0.5]:
			W.log(Vector3(s * 1.42, -2.6, u * long), Vector3(s * 1.42, maxf(0.9, lerpf(y0, y1, u) + 0.9), u * long), 0.10, 0.09, tone(3), 0.05)
	var node := W.node(Vector3(foot.x, 0.0, foot.y))
	node.rotation.y = a
	var m := (foot + top) / 2.0
	_slab({"x0": m.x - 1.25, "x1": m.x + 1.25, "z0": m.y - long / 2.0, "z1": m.y + long / 2.0, "y": y0, "to": y1, "a": a})

## Down for the night, or up again.
static func grate(g: Dictionary, down: bool, at_once := false) -> void:
	if g.down == down: return
	g.down = down
	if down: Things.add_wall(g.wall)
	else: Things.drop_wall(g.wall)
	if at_once:
		g.now = 1.0 if down else 0.0
		_let(g)

## One stretch. low: [which of its legs, from, to (parts of it)] that has fallen down.
static func _run(L: Array, high: float, low: Array, rng: RandomNumberGenerator, _south := 1.0) -> void:
	for i in L.size() - 1:
		var a: Vector2 = L[i]
		var b: Vector2 = L[i + 1]
		var l := a.distance_to(b)
		var W := Wood.new()
		var n := maxi(1, roundi(l / 0.27))
		var fallen: bool = low.size() > 0 and int(low[0]) == i
		for j in n + 1:
			var u := j / float(n)
			var p := a.lerp(b, u) + Vector2(rng.randf_range(-0.03, 0.03), rng.randf_range(-0.03, 0.03))
			var bed := Land.height(p.x, p.y)
			var y := maxf(bed, -0.35)      # in the water they stand out of it as piles do
			var h := high * (1.0 if bed > -0.2 else 0.72) + rng.randf_range(-0.14, 0.14)
			if fallen and u > low[1] and u < low[2]:
				if rng.randf() < 0.35: continue
				h = rng.randf_range(0.35, 0.8)
			var r := rng.randf_range(0.125, 0.155)
			W.log(Vector3(p.x, bed - 0.4, p.y), Vector3(p.x + rng.randf_range(-0.03, 0.03), y + h, p.y + rng.randf_range(-0.03, 0.03)), r, r * 0.88, tone(rng.randi()), 0.24 if h > 1.0 else 0.0)
		# two rails bind it on the inside
		var side := (b - a).normalized().orthogonal() * 0.17
		for up: float in [0.9, high - 0.7]:
			var step := maxi(1, roundi(l / 4.0))
			for j in step:
				var u0 := j / float(step)
				var u1 := (j + 1) / float(step)
				if fallen and u1 > low[1] and u0 < low[2]: continue
				var q0 := a.lerp(b, u0) + side
				var q1 := a.lerp(b, u1) + side
				W.log(Vector3(q0.x, maxf(-0.35, Land.height(q0.x, q0.y)) + up, q0.y), Vector3(q1.x, maxf(-0.35, Land.height(q1.x, q1.y)) + up, q1.y), 0.06, 0.06, tone(1), 0.0, 5)
		W.node()
		# what stops a man, in pieces that follow the ground
		var parts := maxi(1, ceili(l / 3.0))
		var cuts: Array = range(parts + 1).map(func(k: int) -> float: return k / float(parts))
		if fallen:
			cuts.append_array([low[1], low[2]])
			cuts.sort()
		for j in cuts.size() - 1:
			if cuts[j + 1] - cuts[j] < 0.001: continue
			var p := a.lerp(b, cuts[j])
			var q := a.lerp(b, cuts[j + 1])
			var y0 := minf(Land.height(p.x, p.y), Land.height(q.x, q.y))
			var y1 := maxf(Land.height(p.x, p.y), Land.height(q.x, q.y))
			var is_low: bool = fallen and cuts[j] >= low[1] - 0.001 and cuts[j + 1] <= low[2] + 0.001
			_wall([p.x, p.y, q.x, q.y, 0.16, (y0 + 0.75) if is_low else (y1 + high), y0 - 1.0, 1.0 if is_low else 0.0])
			if not is_low: runs.append([p, q, y1 + high, 0.16])
		if fallen:
			var mid := a.lerp(b, (float(low[1]) + float(low[2])) / 2.0)
			var out := (b - a).normalized().orthogonal()
			lows.append({"a": mid + out * 1.3, "b": mid - out * 1.3, "high": 0.9})

static func _wall(w: Array) -> void:
	Things.add_wall(w)

## a: which way it looks out, 0 to the south. posts: with its own two logs and the beam over them.
static func _gate(at: Vector2, wide: float, open: bool, a: float, posts := true) -> void:
	var y := Land.height(at.x, at.y)
	if posts:
		var W := Wood.new()
		for s: float in [-1.0, 1.0]:
			var x := s * (wide / 2.0 + 0.24)
			W.log(Vector3(x, -0.5, 0), Vector3(x, 4.5, 0), 0.24, 0.21, tone(1), 0.3, 9)
			var p := at + Vector2(cos(a), -sin(a)) * x
			_wall([p.x - 0.2 * cos(a), p.y + 0.2 * sin(a), p.x + 0.2 * cos(a), p.y - 0.2 * sin(a), 0.24, y + 4.5, y - 1.0, 0.0])
		for up: float in [3.55, 4.0]: W.log(Vector3(-wide / 2.0 - 0.8, up, 0), Vector3(wide / 2.0 + 0.8, up, 0), 0.13, 0.13, tone(3))
		W.node(Vector3(at.x, y, at.y)).rotation.y = a
	else: y = maxf(y, Things.slab_at(at.x, at.y, y + 1.0))
	var g := {"x": at.x, "z": at.y, "y": y, "w": wide, "leaves": [], "to": 1.0 if open else 0.0, "now": 1.0 if open else 0.0, "bar": null, "a": a}
	var out := 1.0
	for s: float in [-1.0, 1.0]:
		var L := Wood.new()
		var half := wide / 2.0
		for i in 5:
			var x := -s * (i + 0.5) * half / 5.0
			L.board(Vector3(x, 1.55, 0), Vector3(half / 10.0 - 0.008, 1.42 + 0.03 * (i % 2), 0.045), Basis.IDENTITY, tone(i))
		for up: float in [0.6, 2.4]: L.board(Vector3(-s * half / 2.0, up, -0.075 * out), Vector3(half / 2.0 - 0.03, 0.10, 0.035), Basis.IDENTITY, tone(1))
		L.board(Vector3(-s * half / 2.0, 1.5, -0.075 * out), Vector3(0.07, sqrt(0.81 + pow(half / 2.0, 2)), 0.03), Basis(Vector3(0, 0, 1), s * atan2(half, 1.8)), tone(1))
		var node := L.node(Vector3(at.x + s * half * cos(a), y + 0.02, at.y - s * half * sin(a)))
		node.set_meta("s", s)
		g.leaves.append(node)
	gates.append(g)
	_hang(g)

static func _hang(g: Dictionary) -> void:
	var k: float = g.now * g.now * (3.0 - 2.0 * g.now)
	for l: Node3D in g.leaves: if is_instance_valid(l): l.rotation.y = g.a - float(l.get_meta("s")) * 1.75 * k      # they swing inwards

## A gate goes shut and its bar down; or open. The gates that stand shut from the first are barred when the men know the ground (RaidGround.begin).
static func shut(g: Dictionary) -> void:
	if g.bar != null: return
	g.to = 0.0
	var s := Vector2(cos(g.a), -sin(g.a)) * float(g.w) / 2.0
	g.bar = {"k": "door", "kind": "gate", "d": null, "x": g.x, "y": g.y, "z": g.z, "a": g.a, "w": g.w, "r": 0.15, "hp": WaysIn.HOLDS["small" if g.get("small", false) else "gate"], "max": WaysIn.HOLDS["small" if g.get("small", false) else "gate"], "small": g.get("small", false), "marks": [], "off": false, "leaves": g.leaves, "room": null, "gate": g,
		"wall": [g.x - s.x, g.z - s.y, g.x + s.x, g.z + s.y, 0.14, g.y + 3.0, g.y - 1.0, 0.0]}
	Things.add_wall(g.bar.wall)
	WaysIn.bars.append(g.bar)
	WaysIn._shut(g.bar, true)
	Snd.at("bar_door", Vector3(g.x, g.y + 1.4, g.z), 1.2, 0.85)

static func throw_open(g: Dictionary) -> void:
	if g.bar == null: return
	WaysIn.unbar(g.bar)
	g.bar = null
	g.to = 1.0

## The gate one of the place ought to shut now: open, near, and nobody of the others in it.
static func to_shut(at: Vector2) -> Variant:
	for g: Dictionary in gates:
		if g.bar == null and g.to > 0.5 and not g.has("broken") and at.distance_to(Vector2(g.x, g.z)) < 24.0:
			var h: Hero = Main.it.hero
			if Vector2(h.p.x - g.x, h.p.z - g.z).length() > 5.0 and WaysIn.out_of(g, h.p.x, h.p.z) > 0.0: return g
	return null

## A leaf that has been broken loose falls the way of the blow.
static func leaf_falls(l: Node3D, side: float, a: float) -> void: _falling.append({"n": l, "t": 0.0, "side": side, "b": l.basis, "a": a})

static func tick(dt: float) -> void:
	for g: Dictionary in gates:
		if g.now != g.to:
			g.now = move_toward(g.now, g.to, dt * 1.6)
			_hang(g)
	for g: Dictionary in grates:
		if g.now != (1.0 if g.down else 0.0):
			g.now = move_toward(g.now, 1.0 if g.down else 0.0, dt * 0.4)
			_let(g)
	for q: Dictionary in _falling.duplicate():
		q.t += dt / 0.55
		var u := minf(1.0, q.t)
		if is_instance_valid(q.n): q.n.basis = Basis(Vector3(cos(q.a), 0, -sin(q.a)), -q.side * u * u * (PI / 2.0 - 0.06)) * (q.b as Basis)
		if u >= 1.0:
			if is_instance_valid(q.n): Bits.cloud(q.n.position + Vector3(-sin(q.a) * q.side * 1.4, 0.1, -cos(q.a) * q.side * 1.4), Vector3.ZERO, 1.2)
			_falling.erase(q)

# ---------------------------------------------------------------- towers and ladders

const UP := 3.4

## A watch tower: a floor on four logs, a rail, a roof of boards, and a ladder on the side that `yaw` looks away from.
static func _tower(at: Vector2, yaw: float) -> void:
	var y := Land.height(at.x, at.y)
	var W := Wood.new()
	var r := 1.15
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var p := at + s * r
		W.log(Vector3(p.x + s.x * 0.2, Land.height(p.x, p.y) - 0.4, p.y + s.y * 0.2), Vector3(p.x, y + UP + 2.15, p.y), 0.13, 0.10, tone(int(s.x + 1)))
		Things.solid([p.x + s.x * 0.15, p.y + s.y * 0.15, 0.16, y + UP - 0.4, y - 1.0])
	for i in 9: W.board(Vector3(at.x, y + UP - 0.04, at.y - r + (i + 0.5) * r * 2.0 / 9.0), Vector3(r + 0.18, 0.04, r / 9.0 - 0.01), Basis.IDENTITY, tone(i))
	for up: float in [0.55, 1.0]:
		for s: float in [-1.0, 1.0]:
			W.log(Vector3(at.x - r, y + UP + up, at.y + s * r) if s > 0.0 else Vector3(at.x - r, y + UP + up, at.y - r), Vector3(at.x + (r if s > 0.0 else -0.35), y + UP + up, at.y + s * r), 0.05, 0.05, tone(2), 0.0, 5)
			W.log(Vector3(at.x + s * r, y + UP + up, at.y - r), Vector3(at.x + s * r, y + UP + up, at.y + r), 0.05, 0.05, tone(3), 0.0, 5)
	for s: float in [-1.0, 1.0]:      # two slopes of boards
		for i in 6:
			W.board(Vector3(at.x - r - 0.1 + (i + 0.5) * (2.0 * r + 0.2) / 6.0, y + UP + 2.45, at.y + s * 0.72), Vector3(r / 6.0 - 0.0, 0.03, 0.86), Basis(Vector3.RIGHT, s * 0.52), tone(i + 1))
	W.node()
	_slab({"x0": at.x - r - 0.1, "x1": at.x + r + 0.1, "z0": at.y - r - 0.1, "z1": at.y + r + 0.1, "y": y + UP, "high": 1.0})
	ladder(Vector3(at.x + 0.35, y, at.y - r - 0.15), y + UP, -1.0)

static func _slab(s: Dictionary) -> void:
	Things.add_slab(s)
	Data.home().slabs.append(s)      # Build reads the rungs from there

## A ladder that leans on something to the north or the south of its foot. at: the place on top, its y the ground's; to: how high it goes; side: -1 its foot is to the north.
static func ladder(at: Vector3, to: float, side: float) -> void:
	var n := maxi(2, ceili((to - at.y) / 0.33))
	var out := n * 0.145
	var W := Wood.new()
	for s: float in [-0.26, 0.26]: W.log(Vector3(at.x + s, at.y - 0.1, at.z + side * (out + 0.1)), Vector3(at.x + s, to + 0.75, at.z - side * 0.15), 0.045, 0.04, tone(2), 0.0, 6)
	for i in n:
		var u := (i + 1) / float(n)
		var z := at.z + side * out * (1.0 - u)
		var y := lerpf(at.y, to, u) - 0.03
		W.log(Vector3(at.x - 0.27, y, z), Vector3(at.x + 0.27, y, z), 0.026, 0.026, tone(0), 0.0, 5)
		var far := at.z + side * (out * (1.0 - u) + 0.25)
		var s := {"x0": at.x - 0.42, "x1": at.x + 0.42, "z0": minf(far, at.z - side * 0.2), "z1": maxf(far, at.z - side * 0.2), "y": lerpf(at.y, to, u), "high": 1.0, "rung": 1.0}
		_slab(s)
		if not is_same(Build.slabs, Data.home().slabs): Build.slabs.append(s)
	W.node()

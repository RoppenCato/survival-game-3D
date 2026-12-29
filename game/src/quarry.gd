class_name Quarry
## Stone under the pick (Robin, 2026-12-29: "Some big rocks dont seem to be able to break, that feels weird"): every loose stone and boulder there is can be broken, the bigger the
## more blows and the more stone. Cracks run from where the pick bit, longer with every blow; then it goes to pieces that tumble, and the stone comes to him.
## What does not break (the mountain and its cliffs, a cairn, a carved stone, a grave) rings under the pick and throws a spark.

## blows: so many for each metre of its size (the edge of a cube as big as its box), at the least and at the most; stone: for each blow's worth.
const SIZES := {"rock": [4.0, 2, 3, 1.35], "crag": [3.4, 5, 14, 1.25], "boulder": [3.4, 3, 14, 1.25]}
const HARD := ["cliff", "varde", "cairn", "trailStone", "runestone", "grave", "bStoneW", "altar"]
const LET_BE := ["cairn", "trailStone", "runestone", "grave", "varde"]
const IDS := 2000000000                ## a stone the world had no number for is known by where it lies

static var _skins := {}                ## a shape's name: its triangles
static var _bits: Array = []           ## the pieces of what broke
static var _ink: StandardMaterial3D
static var _told := -99.0

static func start() -> void:
	_skins = {}
	_bits = []
	_told = -99.0

## The stones and boulders that no list names.
static func loose(named: Array) -> Array:
	var has := {}
	for g: Dictionary in named: if g.k in SIZES: has[Things._g(g.q)] = true
	var L := []
	for n: String in Things.kinds:
		if not n.begins_with("boulder_") and not n.begins_with("rock_"): continue
		var k: Things.Kind = Things.kinds[n]
		for i in k.n + k.more.size(): if not has.has(Things.index(n, i)): L.append(_as(n, i))
	return L

static func _as(n: String, i: int) -> Dictionary:
	var g := Things.index(n, i)
	var x := Things.raw[g * 16 + 9]
	var z := Things.raw[g * 16 + 11]
	return {"id": IDS + roundi((x + 4000.0) * 4.0) * 40000 + roundi((z + 4000.0) * 4.0), "k": "boulder" if n.begins_with("b") else "rock", "x": x, "y": Things.raw[g * 16 + 10], "z": z, "q": [n, i]}

## How big it is, and what follows from it.
static func measure(g: Dictionary) -> void:
	var b := Things.box(g.thing.name)
	var s: Vector3 = g.thing.at.basis.get_scale()
	var w: float = (b[1][0] - b[0][0]) * s.x
	var d: float = (b[1][1] - b[0][1]) * s.z
	g.size = pow(w * d * float(b[1][2]) * s.y, 1.0 / 3.0)
	if not g.has("r"): g.r = (w + d) / 4.4
	var S: Array = SIZES[g.k]
	g.hp = clampf(roundf(g.size * S[0]), S[1], S[2])
	g.stones = roundi(g.hp * S[3])

## How far its face is from its middle, on the side he stands.
static func face(g: Dictionary, h: Variant) -> float:
	var to := Vector2(h.p.x - g.x, h.p.z - g.z)
	var far := minf(to.length(), 5.0)
	to = to.normalized()
	while far > 0.05:
		var L := Tops.at(g.x + to.x * far, g.z + to.y * far)
		for s in L:
			if s.g != g.thing.g: continue
			var y := s.high(g.x + to.x * far, g.z + to.y * far, s.map.top)
			if y > h.p.y + 0.3: return far
		far -= 0.08
	return minf(g.r, to.length())

## Where the pick bites: [place, the way the face looks there].
static func bite(g: Dictionary, h: Variant) -> Array:
	var f := Vector3(sin(h.yaw), 0, cos(h.yaw))
	var to := Vector3(g.x - h.p.x, 0, g.z - h.p.z)
	if to.length() > 0.8: f = to.normalized()
	var eye: Vector3 = h.p + Vector3(0, 1.5, 0) + Vector3(f.z, 0, -f.x) * randf_range(-0.22, 0.22)
	var into: Transform3D = g.thing.at.affine_inverse()
	for down: float in [0.55, 0.9, 1.3, 1.9]:
		var way := (f * 1.25 + Vector3(0, -down + randf_range(-0.12, 0.12), 0)).normalized()
		var q := _ray(g.thing.name, into * eye, (into.basis * way).normalized())
		if not q.is_empty():
			var at: Vector3 = g.thing.at * q.position
			if at.distance_to(eye) < 4.0: return [at, (g.thing.at.basis * q.normal).normalized()]
	return [Vector3(g.x, g.y + minf(1.0, g.size * 0.5), g.z) - f * float(g.r) * 0.8, -f]

static func _skin(name: String) -> TriangleMesh:
	if not _skins.has(name): _skins[name] = Data.mesh(name, 0).generate_triangle_mesh()
	return _skins[name]

static func _ray(name: String, from: Vector3, way: Vector3) -> Dictionary:
	var s := _skin(name)
	if s == null: return {}
	var q := s.intersect_ray(from, way)
	if q.is_empty(): return q
	if q.normal.dot(way) > 0.0: q.normal = -q.normal
	return q

# ---- the cracks ----

## Two or three more from where it bit. Each is a walk over the stone's own face, in the ink of the drawn line; all of one stone are one shape.
static func crack(g: Dictionary, at: Vector3, n: Vector3, worn: float) -> void:
	if not g.has("cut"):
		g.cut = MeshInstance3D.new()
		g.cut.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.cut.material_override = _pen()
		g.cut.visibility_range_end = 45.0
		Gather.it.add_child(g.cut)
		g.cut.transform = g.thing.at
		g.cut_at = g.thing.at
		g.lines = PackedVector3Array()
	var into: Transform3D = g.thing.at.affine_inverse()
	var s: float = g.thing.at.basis.get_scale().x
	var long := lerpf(0.35, 1.0, worn) * clampf(g.size * 0.55, 0.3, 1.5) / s
	var side := n.cross(Vector3.UP if absf(n.y) < 0.9 else Vector3.RIGHT).normalized()
	var a0 := randf() * TAU
	for i in 3:
		var a := a0 + i * TAU / 3.0 + randf_range(-0.5, 0.5)
		_run(g, into * at, (into.basis * n).normalized(), (into.basis * (side * cos(a) + n.cross(side) * sin(a))).normalized(), long * randf_range(0.6, 1.1), 0.0125 * (0.8 + worn) / s, 1)
	var m := ArrayMesh.new()
	var A := []
	A.resize(Mesh.ARRAY_MAX)
	A[Mesh.ARRAY_VERTEX] = g.lines
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	g.cut.mesh = m

static func _run(g: Dictionary, p: Vector3, n: Vector3, d: Vector3, long: float, wide: float, forks: int) -> void:
	var step: float = 0.075 / g.thing.at.basis.get_scale().x
	var k := maxi(3, ceili(long / step))
	var was_a := Vector3.ZERO
	var was_b := Vector3.ZERO
	var lines: PackedVector3Array = g.lines
	var branch := []
	for i in k + 1:
		var w := wide * (1.0 - float(i) / k) * randf_range(0.7, 1.2)
		var o := d.cross(n).normalized() * w
		var up := n * step * 0.10
		var a := p + o + up
		var b := p - o + up
		if i: lines.append_array([was_a, was_b, a, a, was_b, b])
		was_a = a
		was_b = b
		if forks and i == k / 2: branch = [p, n, (d + d.cross(n) * (0.9 if randf() < 0.5 else -0.9)).normalized()]
		# on over the stone: a step to the side of straight, and down to its face again
		d = (d + d.cross(n) * randf_range(-0.55, 0.55)).normalized()
		var on := p + d * step
		var q := _ray(g.thing.name, on + n * step * 1.6, -n)
		if q.is_empty() or q.position.distance_to(p) > step * 3.0: break
		p = q.position
		n = q.normal
		d = (d - n * d.dot(n)).normalized()
	g.lines = lines
	if branch: _run(g, branch[0], branch[1], branch[2], long * 0.5, wide * 0.6, 0)

static func _pen() -> StandardMaterial3D:
	if _ink == null:
		_ink = StandardMaterial3D.new()
		_ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_ink.albedo_color = Color(0.075, 0.066, 0.060)
		_ink.cull_mode = BaseMaterial3D.CULL_DISABLED
	return _ink

# ---- it goes to pieces ----

static func burst(g: Dictionary, h: Variant, n: int) -> void:
	var big: float = g.size
	var mid := Vector3(g.x, g.y + big * 0.3, g.z)
	Snd.say("stone", 1.0, clampf(1.25 - big * 0.12, 0.75, 1.1))
	Snd.at("thud", mid, clampf(big * 0.4, 0.3, 1.2), 0.7)
	Bits.burst("stone", mid, int(22 + 10 * big), big * 0.8, 1.2)
	Bits.burst("dust", mid, int(8 + 4 * big), big)
	var many := clampi(roundi(big * 2.6), 2, 8)
	for i in many:
		var a := (i + randf() * 0.7) * TAU / many
		var m := Things.it.one("rock_%d" % (1 + i % 6))
		var s := big * randf_range(0.24, 0.42) / maxf(0.2, m.mesh.get_aabb().size.x)
		var out := Vector3(sin(a), 0, cos(a))
		Gather.it.add_child(m)
		_bits.append({"m": m, "at": mid + out * big * 0.24 + Vector3(0, randf_range(-0.1, 0.35) * big, 0), "v": out * randf_range(0.8, 1.9) * sqrt(big) + Vector3(0, randf_range(0.6, 2.2), 0), "s": s, "half": m.mesh.get_aabb().size.y * s * 0.42,
			"b": Basis(Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5).normalized(), randf() * TAU), "axis": out.cross(Vector3.UP).normalized(), "w": -randf_range(2.0, 5.5), "t": 0.0, "end": randf_range(0.75, 1.1), "n": n / many + (1 if i < n % many else 0), "hit": false, "pay": g.get("pay", "stone")})
		_lie(_bits[-1])

static func _lie(b: Dictionary) -> void:
	b.m.transform = Transform3D((b.b as Basis).scaled(Vector3.ONE * b.s), b.at)

static func tick(dt: float) -> void:
	for i in range(_bits.size() - 1, -1, -1):
		var b: Dictionary = _bits[i]
		b.t += dt
		b.v.y -= 15.0 * dt
		b.at += b.v * dt
		var g: float = maxf(Land.height(b.at.x, b.at.z), Build.deck(b.at.x, b.at.z, b.at.y + 0.3)) + b.half
		if b.at.y < g:
			b.at.y = g
			if not b.hit:
				b.hit = true
				Bits.burst("dust", b.at, 2, 0.2, 0.6)
			b.v = Vector3(b.v.x * 0.5, absf(b.v.y) * 0.22 if absf(b.v.y) > 1.0 else 0.0, b.v.z * 0.5)
			b.w *= 0.55
		b.b = (Basis(b.axis, b.w * dt) * b.b).orthonormalized()
		_lie(b)
		if b.t > b.end:
			b.m.queue_free()
			Bits.burst("stone", b.at, 5, b.half)
			Bits.burst("dust", b.at, 2, b.half)
			for k in int(b.n): Gather._stone(b.at + Vector3(0, 0.1, 0), k * 0.06, b.pay)
			_bits.remove_at(i)

static func busy() -> bool: return not _bits.is_empty()

# ---- what does not break ----

## What the pick would strike before him that no pick breaks: a wall of the mountain, a cliff, a carved stone. Null: there is only air.
static func hard(h: Variant, yaw: float) -> Variant:
	var f := Vector2(sin(yaw), cos(yaw))
	for d: float in [0.5, 0.8, 1.1, 1.4, 1.7]:
		var x: float = h.p.x + f.x * d
		var z: float = h.p.z + f.y * d
		for s in Tops.at(x, z):
			if s.high(x, z, s.map.top) < h.p.y + 0.35 or s.high(x, z, s.map.low) > h.p.y + 1.6: continue
			for n: String in HARD: if s.name.begins_with(n): return {"k": "hard", "id": -1, "x": x + f.x * 0.2, "y": h.p.y, "z": z + f.y * 0.2, "r": 0.2, "off": false, "name": n}
		if Land.height(x, z) > h.p.y + 0.55 + d * 0.5 and (h.p.x < 2000.0): return {"k": "hard", "id": -1, "x": x + f.x * 0.2, "y": h.p.y, "z": z + f.y * 0.2, "r": 0.2, "off": false, "name": "ground"}
	return null

static func ring(g: Dictionary, h: Variant) -> String:
	var s := Vector3(h.p.x - g.x, 0, h.p.z - g.z).normalized()
	var at := Vector3(g.x, h.p.y + 0.95, g.z) + s * 0.2
	Snd.say(Fight._either("pick_ring", "rock"), 1.0, 1.0 if Fight._either("pick_ring", "") else 1.55)
	Snd.say("block", 0.35, 1.5)
	Bits.burst("spark", at, 14, 0.0, 1.1, s * 1.6)
	Bits.burst("stone", at, 3, 0.05, 0.8, s * 1.2)
	Edge.strike(at, 0.0)
	Fight.hold(0.05)
	if Play.now - _told > 9.0:
		_told = Play.now
		UI.note("Let it stand" if g.name in LET_BE else "The mountain gives nothing" if g.name in ["cliff", "ground"] else "It holds")
	return "stone"

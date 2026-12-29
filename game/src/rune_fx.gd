class_name RuneFx
extends Node3D
## What is seen and heard of the runes: rock that breaks up out of the ground, wind off a blade, lines and flying shields, fires on the ground. Everything here lives a moment and takes itself away.
## Ink and paint, daylight colours: nothing glows but fire and lightning.

static var it: RuneFx
static var _live := []          ## {n: Node3D, t, life, step: Callable(n, u, dt)}
static var _shaders := {}

static func start() -> void:
	_live = []
	it = RuneFx.new()
	it.name = "RuneFx"
	Main.it.add_child(it)

## Something of the scene that lives so long and is moved by `step(node, how far on its way 0 to 1, dt)`.
static func add(n: Node3D, life: float, step := Callable()) -> Node3D:
	if n.get_parent() == null: it.add_child(n)
	_live.append({"n": n, "t": 0.0, "life": life, "step": step})
	if step.is_valid(): step.call(n, 0.0, 0.0)
	return n

static func tick(dt: float) -> void:
	for i in range(_live.size() - 1, -1, -1):
		if i >= _live.size(): continue
		var q: Dictionary = _live[i]
		if not is_instance_valid(q.n):
			_live.remove_at(i)
			continue
		q.t += dt
		if q.step.is_valid(): q.step.call(q.n, minf(1.0, q.t / q.life), dt)
		if q.t < q.life: continue
		if is_instance_valid(q.n): q.n.queue_free()
		_live.erase(q)

## Everything of it gone at once (the tests, between two runes).
static func clear() -> void:
	for q: Dictionary in _live: if is_instance_valid(q.n): q.n.queue_free()
	_live = []

## A rune's own sound (`rune.<id>`), or what stands in for it until the Sound Director has made it: [name, how loud, how high] ...
static func sound(id: String, at: Vector3, stand_in: Array) -> void:
	if Snd.it and Snd.it._entry("sounds", "rune." + id):
		Snd.at("rune." + id, at, 1.0)
		return
	for q: Array in stand_in: Snd.at(q[0], at, q[1], q[2] if q.size() > 2 else 1.0)

static func mat(shader: String, order := 8) -> ShaderMaterial:
	if not _shaders.has(shader): _shaders[shader] = load("res://shaders/%s.gdshader" % shader)
	var m := ShaderMaterial.new()
	m.shader = _shaders[shader]
	m.render_priority = order
	return m

static func _bare(mesh: Mesh, mat_: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat_
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m

static func _made(p: PackedVector3Array, uv: PackedVector2Array, ix: PackedInt32Array) -> ArrayMesh:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = p
	if uv.size(): a[Mesh.ARRAY_TEX_UV] = uv
	a[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m

# ---------------------------------------------------------------- the ground

static func ground(x: float, z: float, y := 0.0) -> float:
	if Cave.inside(): return Cave.stands(x, z)
	var d: Variant = Build.deck(x, z, y + 0.6) if y > 0.0 else null
	return maxf(Frost.bed(x, z), d if d != null else -1e9)

## One stone that breaks up out of the ground, leans the way the blow went, stands a while and sinks back. big: how high, m.
static func rock(at: Vector3, yaw: float, big: float, stands := 1.6) -> void:
	var n: String = ["trailStone_1", "trailStone_2", "caveRock_2", "trailStone_1"][randi() % 4]
	var m := Main.it.things.one(n) as MeshInstance3D
	var box: AABB = m.mesh.get_aabb()
	var k := big / maxf(0.01, box.end.y)
	var s := Vector3(k * randf_range(0.75, 1.05), k, k * randf_range(0.6, 0.9))
	if n == "caveRock_2": s = Vector3(k * 0.55, k, k * 0.5)
	var B := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, randf_range(0.25, 0.65)) * Basis(Vector3.FORWARD, randf_range(-0.35, 0.35)) * Basis(Vector3.UP, randf() * TAU) * Basis.from_scale(s)
	it.add_child(m)
	Bits.burst("clod", at + Vector3(0, 0.1, 0), 7, 0.35, 1.0)
	Bits.burst("stone", at + Vector3(0, 0.15, 0), 5, 0.3, 0.9)
	var life := stands + 0.6
	add(m, life, func(n_: Node3D, u: float, _dt: float) -> void:
		var t := u * life
		var up := 1.0 - pow(1.0 - minf(1.0, t / 0.09), 2.0) + 0.10 * sin(minf(1.0, t / 0.22) * PI)
		var down := smoothstep(stands, stands + 0.55, t)
		n_.global_transform = Transform3D(B, at + Vector3(0, big * (0.92 * (up - 1.0) - 1.05 * down) - 0.06, 0)))

## Earth thrown up all round a place.
static func quake(at: Vector3, r: float) -> void:
	for i in 14:
		var a := i / 14.0 * TAU
		var q := at + Vector3(sin(a), 0, cos(a)) * r * 0.55
		q.y = ground(q.x, q.z, at.y) + 0.06
		Bits.burst("clod" if Bits.under(q) == "" else "stone", q, 3, 0.2, 1.0, Vector3(sin(a), 0.2, cos(a)) * r * 0.9)
	for i in 5:
		var a := i / 5.0 * TAU + 0.4
		Dust.puff(at + Vector3(sin(a), 0, cos(a)) * r * 0.35, Vector3(sin(a), 0, cos(a)) * r * 1.3, 0.8 + r * 0.22, Bits.under(at) == "snow")

# ---------------------------------------------------------------- the wind off a blade

## A piece of a ring in the xz plane, from r0 (UV.y 0) to r1 (UV.y 1), through so many radians about +z.
static func arc(r0: float, r1: float, turn: float, n := 40) -> ArrayMesh:
	var p := PackedVector3Array()
	var uv := PackedVector2Array()
	var ix := PackedInt32Array()
	for i in n + 1:
		var u := i / float(n)
		var a := (u - 0.5) * turn
		for j in 2:
			var r := r1 if j else r0
			p.append(Vector3(sin(a) * r, 0, cos(a) * r))
			uv.append(Vector2(u, j))
		if i: ix.append_array([i * 2 - 2, i * 2 - 1, i * 2, i * 2 - 1, i * 2 + 1, i * 2])
	return _made(p, uv, ix)

## A stroke of wind that stands where it is set; whoever makes it moves it and sets how much of it is drawn (`draw`).
static func wind(r0: float, r1: float, turn: float) -> MeshInstance3D:
	var m := _bare(arc(r0, r1, turn), mat("rune_wind"))
	m.custom_aabb = AABB(Vector3(-r1, -1, -r1), Vector3(r1 * 2, 2, r1 * 2))
	(m.material_override as ShaderMaterial).set_shader_parameter("seed", randf() * 9.0)
	return m

static func draw(m: MeshInstance3D, head: float, tail: float, k: float) -> void:
	var q: ShaderMaterial = m.material_override
	q.set_shader_parameter("head", head)
	q.set_shader_parameter("tail", tail)
	q.set_shader_parameter("k", k)

## A ring that goes out from a place along the ground.
static func ring(at: Vector3, r: float, life := 0.45, y := 0.35) -> void:
	add(wind(0.80, 1.0, TAU), life, func(n: Node3D, u: float, _dt: float) -> void:
		var o := 1.0 - pow(1.0 - u, 2.2)
		n.global_transform = Transform3D(Basis.from_scale(Vector3.ONE * lerpf(0.4, r, o)), at + Vector3(0, y, 0))
		draw(n, 1.3, -0.3, 1.0 - smoothstep(0.45, 1.0, u)))

# ---------------------------------------------------------------- lines, lightning, fire

static var _strip: ArrayMesh
## air 1: not a rope but the stroke that something fast leaves behind it.
static func rope(air := 0.0) -> MeshInstance3D:
	if _strip == null:
		var p := PackedVector3Array()
		var uv := PackedVector2Array()
		var ix := PackedInt32Array()
		for i in 25:
			for j in 2:
				p.append(Vector3.ZERO)
				uv.append(Vector2(i / 24.0, j))
			if i: ix.append_array([i * 2 - 2, i * 2 - 1, i * 2, i * 2 - 1, i * 2 + 1, i * 2])
		_strip = _made(p, uv, ix)
	var m := _bare(_strip, mat("rune_rope", 0))
	(m.material_override as ShaderMaterial).set_shader_parameter("air", air)
	m.custom_aabb = AABB(Vector3.ONE * -1e4, Vector3.ONE * 2e4)
	it.add_child(m)
	return m

static func stretch(m: MeshInstance3D, a: Vector3, b: Vector3, sag := 0.0) -> void:
	var q: ShaderMaterial = m.material_override
	q.set_shader_parameter("a", a)
	q.set_shader_parameter("b", b)
	q.set_shader_parameter("sag", sag)
	q.set_shader_parameter("long", a.distance_to(b))

## Lightning that leaps a short way, from a blade or from one man to the next. (Out of the sky it is bolt.gd's.)
static func spark(from: Vector3, to: Vector3) -> void:
	for i in 2:      # twice, a little beside the first: white in a violet edge
		var a := _jag(from, to, i)
		for j in 2: add(_bare(a[j], _spark(j)), 0.26, func(n: Node3D, u: float, _dt: float) -> void: n.visible = u < 0.45 if i == 0 else u > 0.5 and u < 0.95)

static var _spark_mats := []
static func _spark(edge: int) -> StandardMaterial3D:
	if _spark_mats.is_empty():
		for c: Color in [Color(1.0, 1.0, 1.0), Color(0.50, 0.48, 0.95)]:
			var m := StandardMaterial3D.new()
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.albedo_color = c
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
			_spark_mats.append(m)
	return _spark_mats[edge]

## A jagged line of light with a twig or two off it: [its core, its edge], the edge a little further from the eye.
static func _jag(a: Vector3, b: Vector3, seed_: int) -> Array:
	var o := []
	var far := a.distance_to(b)
	var back: Vector3 = -Main.it.cam.global_basis.z * 0.03
	var r := randi()
	for edge in 2:
		seed(r + seed_)      # (the same way both times)
		var p := PackedVector3Array()
		var ix := PackedInt32Array()
		var w := 1.0 + 1.5 * edge
		var on := _branch(p, ix, a + back * edge, b + back * edge, 0.016 * w, clampi(int(far * 2.2), 6, 24), minf(0.45, far * 0.08))
		for i in clampi(int(far / 1.5), 1, 4):
			var q: Vector3 = on[randi_range(on.size() / 5, on.size() * 4 / 5)]
			var way := (b - a).normalized() + Vector3(randf_range(-0.9, 0.9), randf_range(-0.6, 0.6), randf_range(-0.9, 0.9))
			_branch(p, ix, q, q + way.normalized() * far * randf_range(0.15, 0.32), 0.008 * w, 6, minf(0.3, far * 0.04))
		o.append(_made(p, PackedVector2Array(), ix))
	randomize()
	return o

static func _branch(p: PackedVector3Array, ix: PackedInt32Array, a: Vector3, b: Vector3, w: float, n: int, off: float) -> Array:
	var u := (b - a).normalized()
	var side := u.cross(-Main.it.cam.global_basis.z).normalized()
	var over := side.cross(u)
	var on := []
	var o := p.size()
	for i in n + 1:
		var t := i / float(n)
		var q := a.lerp(b, t) + (side * randf_range(-1, 1) + over * randf_range(-1, 1)) * (0.0 if i == 0 or i == n else off)
		on.append(q)
		p.append(q - side * w * (1.0 - 0.6 * t))
		p.append(q + side * w * (1.0 - 0.6 * t))
		if i: ix.append_array([o + i * 2 - 2, o + i * 2 - 1, o + i * 2, o + i * 2 - 1, o + i * 2 + 1, o + i * 2])
	return on

## A fire on the ground that burns out: the flame, and its light.
static func fire(at: Vector3, high: float, secs: float) -> void:
	var f := Flame.make(high)
	it.add_child(f)
	var glow := Lights.source(at + Vector3(0, high * 0.8, 0), 0.9, 7.0)
	add(f, secs, func(n: Node3D, u: float, _dt: float) -> void:
		n.position = at
		n.scale = Vector3.ONE * maxf(0.02, minf(1.0, u * secs / 0.15) * (1.0 - smoothstep(0.72, 1.0, u)))
		glow.e = 0.9 * n.scale.x
		if u >= 1.0: Lights.drop(glow))

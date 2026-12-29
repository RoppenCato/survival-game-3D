class_name RuneFx
extends Node3D
## What is seen and heard of the runes: a ring of wind that goes out along the ground, earth thrown up round a place. Everything here lives a moment and takes itself away. Paint in daylight colours: nothing glows.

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

## A rune's own sound (`rune.<id>`), or what stands in for one Doug, SD has not made: [name, how loud, how high] ...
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

# ---------------------------------------------------------------- the wind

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

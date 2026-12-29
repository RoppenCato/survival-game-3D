class_name Dust
extends RefCounted
## A cloud of earth (or of snow) where something tears at the ground or strikes it: `Dust.puff(at, way, size)`. It lives a second and is looked after by its shader (shaders/dust.gdshader).

const AT_ONCE := 10          ## so many; then the oldest is taken again
const CARDS := 9

const THICK := 1.1           ## from this size on the ink of what stands behind it sinks in it

static var _pool: Array[MeshInstance3D] = []
static var _thick := []         ## the great ones in the air: [where, when, way, size]
static var _next := 0
static var lit := 0.0           ## how much of the light of fires round about falls on it (rite.gd)
static var _mesh: ArrayMesh
static var _mat: ShaderMaterial

## at: on the ground. way: how it is thrown, metres a second. size: 1 for a beast's foot.
static func puff(at: Vector3, way := Vector3.ZERO, size := 1.0, snow := false, stone := 0.0) -> void:
	if Main.it == null: return
	if _pool and not is_instance_valid(_pool[0]):      # they went with the game that was open before
		_pool.clear()
		_thick.clear()
		_next = 0
	var m: MeshInstance3D
	if _pool.size() < AT_ONCE:
		m = _made()
		_pool.append(m)
		Main.it.add_child(m)
	else:
		m = _pool[_next]
		_next = (_next + 1) % AT_ONCE
	m.position = at
	m.set_instance_shader_parameter("born", Main.it.sky.time)
	m.set_instance_shader_parameter("way", way)
	m.set_instance_shader_parameter("size", size)
	m.set_instance_shader_parameter("lit", lit)
	m.set_instance_shader_parameter("snow", 1.0 if snow else stone)
	if size >= THICK: _thick.append([at, Main.it.sky.time, way, size])

## The ink is drawn last, by what is solid: the great clouds are told to it, so that the lines behind them sink. Those that stand together count as one.
static func veil(ink: Ink, cam: Camera3D) -> void:
	ink.veiled = Vector3.ZERO
	if _thick.is_empty(): return
	var now: float = Main.it.sky.time
	_thick = _thick.filter(func(q: Array) -> bool: return now >= q[1] and now - q[1] < 1.4)
	var l := []      # [where, how broad, how thick]
	for q: Array in _thick:
		var t: float = (now - q[1]) / 1.08
		var go := (1.0 - exp(-t * 4.8)) / 4.5
		var at: Vector3 = q[0] + q[2] * go * 0.9 + Vector3(0, (0.06 + go * 0.62 + t * 0.06) * q[3], 0)
		var wide: float = (0.45 + go * 0.95 + 0.24 * sqrt(t)) * q[3]
		var much := smoothstep(0.0, 0.05, t) * (1.0 - smoothstep(0.45, 1.0, t))
		var with = null
		for o: Array in l: if with == null and at.distance_to(o[0]) < 1.6: with = o
		if with == null: l.append([at, wide, much])
		else:
			var d := at.distance_to(with[0])
			with[0] = (with[0] as Vector3).lerp(at, 0.5)
			with[1] = maxf(with[1], wide) + d * 0.5
			with[2] = maxf(with[2], much)
	var f := 0.5 / tan(deg_to_rad(cam.fov) / 2.0)
	var sz := cam.get_viewport().get_visible_rect().size
	var i := 0
	for o: Array in l:
		var c: Vector3 = cam.global_transform.affine_inverse() * (o[0] as Vector3)
		if i > 2 or c.z > -0.6: continue
		ink.veils[i] = Vector4(0.5 + c.x / -c.z * f * sz.y / sz.x, 0.5 - c.y / -c.z * f, o[1] / -c.z * f, -c.z)
		ink.veiled[i] = o[2]
		i += 1

static func _made() -> MeshInstance3D:
	if _mesh == null:
		var rnd := RandomNumberGenerator.new()
		rnd.seed = 3
		var own: Array[Color] = []
		for i in CARDS: own.append(Color((i + rnd.randf() * 0.6) / CARDS, rnd.randf(), rnd.randf(), rnd.randf()))
		_mesh = Flame.cards(own, -1.0, 1.0, -1.0, 1.0)
		_mat = ShaderMaterial.new()
		_mat.shader = load("res://shaders/dust.gdshader")
		_mat.render_priority = 5
	var m := MeshInstance3D.new()
	m.mesh = _mesh
	m.material_override = _mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.custom_aabb = AABB(Vector3(-2.5, -0.5, -2.5), Vector3(5, 3, 5))
	return m

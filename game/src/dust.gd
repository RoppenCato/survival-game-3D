class_name Dust
extends RefCounted
## A cloud of earth (or of snow) where something tears at the ground or strikes it: `Dust.puff(at, way, size)`. It lives a second and is looked after by its shader (shaders/dust.gdshader).

const AT_ONCE := 10          ## so many; then the oldest is taken again
const CARDS := 9

static var _pool: Array[MeshInstance3D] = []
static var _next := 0
static var lit := 0.0           ## how much of the light of fires round about falls on it (rite.gd)
static var _mesh: ArrayMesh
static var _mat: ShaderMaterial

## at: on the ground. way: how it is thrown, metres a second. size: 1 for a beast's foot.
static func puff(at: Vector3, way := Vector3.ZERO, size := 1.0, snow := false, stone := 0.0) -> void:
	if Main.it == null: return
	if _pool and not is_instance_valid(_pool[0]):      # they went with the game that was open before
		_pool.clear()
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

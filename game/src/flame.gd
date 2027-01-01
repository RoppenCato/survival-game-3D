class_name Flame
extends MeshInstance3D
## Fire as it is seen: a flame of a size, and the smoke of one. The light it throws is src/lights.gd's.

const PUFFS := 56

static var _fire_mesh: ArrayMesh
static var _smoke_mesh: ArrayMesh
static var _fire_mat: ShaderMaterial
static var _smoke_mat: ShaderMaterial

## A flame some size metres high, its foot where it is set. borne: a torch in somebody's hand.
static func make(size := 1.0, borne := false) -> MeshInstance3D:
	if _fire_mesh == null: _fire_made()
	var m := _instance(_fire_mesh, _fire_mat)
	m.set_instance_shader_parameter("size", size)
	m.set_instance_shader_parameter("turn", randf())
	if borne: m.set_instance_shader_parameter("borne", 1.0)      # (over higher ground his torch was out and its light went on)
	m.custom_aabb = AABB(Vector3(-1.4, -0.2, -1.4) * size, Vector3(2.8, 4.2, 2.8) * size)
	return m

## The smoke that goes up from a fire or out of a roof; much: how thick.
static func smoke(much := 1.0, over_fire := false) -> MeshInstance3D:
	if _smoke_mesh == null: _smoke_made()
	var m := _instance(_smoke_mesh, _smoke_mat)
	m.set_instance_shader_parameter("much", much)
	m.set_instance_shader_parameter("over_fire", 1.0 if over_fire else 0.0)
	m.set_instance_shader_parameter("turn", randf())
	m.custom_aabb = AABB(Vector3(-34, -1, -34), Vector3(68, 48, 68))
	return m

## The colour of the smoke follows the sky's, and how much of it there is the hour.
static func tick() -> void:
	var c: Variant = Main.it.sky.now.get("smoke")
	if c is Color: c *= lerpf(1.0, Waters.it.get("smoke", 1.0), Main.it.sky.now.night)      # over snow by night it is no lighter than the snow
	if _smoke_mat and c is Color: _smoke_mat.set_shader_parameter("smoke_col", Vector3(c.r, c.g, c.b))
	if _smoke_mat:
		for m: ShaderMaterial in [_smoke_mat, _smoke_mat.next_pass]: m.set_shader_parameter("busy", _busy(float(Play.S.day.t) if Play.S.has("day") else 12.0))

## How many of a village's hearths are kept up at an hour: most when the pots are on, in the morning and towards evening; fewest in the middle of the day and before dawn.
static func _busy(t: float) -> float:
	var at := func(h: float, wide: float) -> float: return exp(-pow(wrapf(t - h, -12.0, 12.0) / wide, 2.0))
	return clampf(0.42 + 0.62 * at.call(7.5, 2.0) + 0.70 * at.call(18.5, 3.0), 0.0, 1.0)

static func _instance(mesh: Mesh, mat: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m

static func _material(name_: String, order: int) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/%s.gdshader" % name_)
	m.render_priority = order
	return m

static func _fire_made() -> void:
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 5
	var own: Array[Color] = []
	own.append(Color(0, 0, 0.3, 4.0))          # the coals, under all of it
	own.append(Color(0, 0, 0.6, 5.0))          # its light in the air
	for i in 9:                                # three that stand high in the middle, the low ones round them, among the sticks
		var a := i * 2.4
		var r := 0.05 if i < 3 else 0.15 + 0.06 * rnd.randf()
		own.append(Color(cos(a) * r, sin(a) * r, i / 9.0 + rnd.randf() * 0.08, 1.10 - i * 0.16 if i < 3 else 0.34 + rnd.randf() * 0.30))
	for i in 12: own.append(Color(0, 0, i / 12.0, 3.0))
	_fire_mesh = cards(own, -0.5, 0.5, 0.0, 1.0)
	_fire_mat = _material("flame", 7)

static func _smoke_made() -> void:
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 8
	var own: Array[Color] = []
	for i in PUFFS: own.append(Color(float(i) / PUFFS, rnd.randf(), rnd.randf(), rnd.randf()))
	_smoke_mesh = cards(own, -1.0, 1.0, -1.0, 1.0)
	_smoke_mat = _material("smoke", 6)
	_smoke_mat.next_pass = _material("smoke_veil", 7)      # the lines of what it hides sink in it

## A mesh of square cards, each with four numbers of its own in CUSTOM0.
static func cards(own: Array[Color], x0: float, x1: float, y0: float, y1: float) -> ArrayMesh:
	var at := PackedVector3Array()
	var custom := PackedFloat32Array()
	var ix := PackedInt32Array()
	for c in own:
		var n := at.size()
		at.append_array([Vector3(x0, y0, 0), Vector3(x1, y0, 0), Vector3(x1, y1, 0), Vector3(x0, y1, 0)])
		for i in 4: custom.append_array([c.r, c.g, c.b, c.a])
		ix.append_array([n, n + 1, n + 2, n, n + 2, n + 3])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = at
	a[Mesh.ARRAY_CUSTOM0] = custom
	a[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	return m

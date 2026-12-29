class_name Sea
extends MeshInstance3D
## The water: rings about the eye, close together near it. Its height is Waves.level. And the lakes and rivers.

static var time: float:
	get: return Waves.time
	set(t): Waves.time = t

func start() -> void:
	Waves.start()
	no_hull()
	var rn := 220
	var sn := 256
	var p := PackedVector3Array([Vector3.ZERO])
	var ix := PackedInt32Array()
	for i in rn:
		var r := 0.45 * pow(5400.0, i / (rn - 1.0))
		for j in sn:
			var a := (j + (i & 1) * 0.5) / sn * TAU
			p.append(Vector3(cos(a) * r, 0, sin(a) * r))
	for j in sn: ix.append_array([0, 1 + j, 1 + (j + 1) % sn])
	for i in rn - 1:
		for j in sn:
			var a := 1 + i * sn + j
			var b := 1 + i * sn + (j + 1) % sn
			if i & 1: ix.append_array([a, b + sn, b, a, a + sn, b + sn])
			else: ix.append_array([a, a + sn, b, b, a + sn, b + sn])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = p
	arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	mesh = m
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/sea.gdshader")
	mat.set_shader_parameter("uF", Land.far)
	mat.set_shader_parameter("FA", Vector4(Land.FX, Land.FZ, Land.FW, Land.FN))
	mat.set_shader_parameter("FS", Land.FS)
	mat.render_priority = -50
	Clouds.mats.append(mat)
	material_override = mat
	custom_aabb = AABB(Vector3.ONE * -1e5, Vector3.ONE * 2e5)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_fresh()

## The lakes and the rivers are laid by land.gd; their water is this sea's sister (shaders/fresh.gdshader) and is told of the clouds and the glitter as this is.
func _fresh() -> void:
	for c in Main.it.get_children():
		var m := (c as MeshInstance3D).material_override as ShaderMaterial if c is MeshInstance3D else null
		if m and m.shader.resource_path.ends_with("fresh.gdshader") and not m in Clouds.mats: Clouds.mats.append(m)

## Which boat lies where: no water inside her, a wet line and a little white along her sides, a wake behind. at: where she lies and how she is turned (she looks along her own +z);
## speed in metres a second; half: half her length and half her breadth at the waterline.
static func hull(at: Transform3D, speed := 0.0, half := Vector2(2.25, 0.585), fine := 2.5) -> void:
	RenderingServer.global_shader_parameter_set("uBoat", Projection(at.affine_inverse()))
	RenderingServer.global_shader_parameter_set("uBoatV", Vector4(fine, maxf(0.0, speed), half.x, half.y))

static func no_hull() -> void: RenderingServer.global_shader_parameter_set("uBoatV", Vector4.ZERO)

static func surf_u(x: float, z: float, q: float) -> float: return Waves.surf_u(x, z, q)
static func level(x: float, z: float) -> float: return Waves.level(x, z) if x < Land.UNDER else 0.0      ## the black water under the mountain lies still

## The same, only where there is water over ground of the height g: a lake's or the river's however high up it lies, else the sea's; far below where it is dry.
static func over(x: float, z: float, g: float) -> float:
	var f = Land.fresh(x, z)
	return f if f != null else level(x, z) if g < 0.3 else -9.0

class_name Sea
extends MeshInstance3D
## The water: rings about the eye, close together near it. level() is the same sum as shaders/waves.gdshaderinc.

const SW := [[0.34742, 0.12566, 1.90404, 0.150, 0.0], [0.46076, -0.38297, 2.42280, 0.085, 1.3], [0.29920, 0.94746, 3.12784, 0.040, 4.1], [1.59496, -0.16111, 3.97538, 0.020, 2.2]]
static var time := 0.0

func start() -> void:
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
	material_override = mat
	custom_aabb = AABB(Vector3.ONE * -1e5, Vector3.ONE * 2e5)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func surf_u(x: float, z: float, q: float) -> float:
	var u := (maxf(q, 0.0) * 0.8976 + time * 1.3659 + 1.3 * sin(0.061 * x + 0.047 * z) + 0.9 * sin(-0.083 * x + 0.071 * z + 1.7)) / 6.28318
	return u - floorf(u)

static func level(x: float, z: float) -> float:
	var d := -Land.height(x, z)
	var q := -Land.coast(x, z)
	var h := 0.0
	var k := Sky3.ss(0.15, 3.2, d) * (1.0 + 0.7 * Sky3.ss(25.0, 110.0, q))
	if k > 0.001:
		for s in SW: h += k * s[3] * sin(x * s[0] + z * s[1] - time * s[2] + s[4])
	if q < 17.0:
		var u := surf_u(x, z, q)
		var s := Sky3.ss(0.0, 0.28, u) if u < 0.28 else 1.0 - Sky3.ss(0.28, 1.0, u)
		var a := 0.32 - 0.12 * Sky3.ss(0.0, 4.0, q) if q < 4.0 else 0.20 * (1.0 - Sky3.ss(4.0, 17.0, q))
		h += (0.76 + 0.24 * sin(time * 0.105 + x * 0.05 - z * 0.04)) * a * (s * sqrt(s) - 0.36) - maxf(0.0, -q - 3.0) * 0.2
	return h

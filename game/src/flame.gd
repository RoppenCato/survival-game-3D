class_name Flame
## A fire's flames: a few turned cards with a flame drawn on each by the shader (the browser version's world.js, flame).
##   var f := Flame.make(1.15); f.position = ...; add_child(f)

static var _mat: ShaderMaterial
static var _card: ArrayMesh

static func make(size := 1.0) -> MultiMeshInstance3D:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = ResourceLoader.load("res://shaders/flame.gdshader")
		_mat.render_priority = 7
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-0.5, 0, 0), Vector3(0.5, 0, 0), Vector3(0.5, 1, 0), Vector3(-0.5, 1, 0)])
		a[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
		_card = ArrayMesh.new()
		_card.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var r := RandomNumberGenerator.new()
	r.seed = 5
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = _card
	mm.instance_count = 6
	mm.custom_aabb = AABB(Vector3(-0.7, -0.1, -0.7) * size, Vector3(1.4, 1.5, 1.4) * size)
	for i in 6:
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(cos(i * 1.05) * 0.16, 0, sin(i * 1.05) * 0.14) * size))
		mm.set_instance_custom_data(i, Color(i / 6.0 + r.randf() * 0.12, (1.12 - i * 0.14 if i < 2 else 0.5 + r.randf() * 0.32) * size, 0, 0))
	var m := MultiMeshInstance3D.new()
	m.multimesh = mm
	m.material_override = _mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m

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

## The lakes and the rivers: still water with the sky in it, clear at the edge. UV: which way it runs, UV2.x: how deep it is.
func _fresh() -> void:
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/fresh.gdshader")
	mat.render_priority = -49
	Clouds.mats.append(mat)
	for q: Dictionary in Waves._water:
		var p := PackedVector3Array()
		var u := PackedVector2Array()
		var u2 := PackedVector2Array()
		var ix := PackedInt32Array()
		var deep := func(x: float, z: float, y: float) -> Vector2: return Vector2(maxf(0.0, y - Land.height(x, z)), 0.0)
		if q.k == "lake":
			p.append(Vector3(q.x, q.y, q.z))
			u.append(Vector2.ZERO)
			u2.append(deep.call(q.x, q.z, q.y))
			for r in range(1, 13):
				for a in 64:
					var an := a / 64.0 * TAU
					var d: float = q.r * 1.16 * r / 12.0
					var at := Vector3(q.x + cos(an) * d, q.y, q.z + sin(an) * d)
					p.append(at)
					u.append(Vector2.ZERO)
					u2.append(deep.call(at.x, at.z, q.y))
					var n := 1 + (r - 1) * 64
					var b := (a + 1) % 64
					if r == 1: ix.append_array([0, 1 + b, 1 + a])
					else: ix.append_array([n - 64 + a, n - 64 + b, n + a, n - 64 + b, n + b, n + a])
		else:
			var pts := []
			for i in q.pts.size() - 1:
				for k in 4: pts.append(Vector3(q.pts[i][0], q.pts[i][1], q.pts[i][2]).lerp(Vector3(q.pts[i + 1][0], q.pts[i + 1][1], q.pts[i + 1][2]), k / 4.0))
			pts.append(Vector3(q.pts[-1][0], q.pts[-1][1], q.pts[-1][2]))
			for i in pts.size():
				var a: Vector3 = pts[maxi(0, i - 2)]
				var b: Vector3 = pts[mini(pts.size() - 1, i + 2)]
				var d := Vector2(b.x - a.x, b.y - a.y)
				var l := maxf(1e-3, d.length())
				d /= l
				var sp := 0.5 + clampf((a.z - b.z) / l * 14.0, 0.0, 1.2)
				for c in 7:
					var o: float = (c / 6.0 - 0.5) * 2.0 * q.w * 1.55
					var at := Vector3(pts[i].x - d.y * o, pts[i].z, pts[i].y + d.x * o)
					p.append(at)
					u.append(d * sp)
					u2.append(deep.call(at.x, at.z, at.y))
					if i and c < 6:
						var v := i * 7 + c
						ix.append_array([v - 7, v - 6, v, v - 6, v + 1, v])
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = p
		arr[Mesh.ARRAY_TEX_UV] = u
		arr[Mesh.ARRAY_TEX_UV2] = u2
		arr[Mesh.ARRAY_INDEX] = ix
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var mi := MeshInstance3D.new()
		mi.mesh = m
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = 500.0
		add_child(mi)

## Which boat lies where: no water inside her, a wet line and a little white along her sides, a wake behind. at: where she lies and how she is turned (she looks along her own +z);
## speed in metres a second; half: half her length and half her breadth at the waterline.
static func hull(at: Transform3D, speed := 0.0, half := Vector2(2.25, 0.585)) -> void:
	RenderingServer.global_shader_parameter_set("uBoat", Projection(at.affine_inverse()))
	RenderingServer.global_shader_parameter_set("uBoatV", Vector4(1.0, maxf(0.0, speed), half.x, half.y))

static func no_hull() -> void: RenderingServer.global_shader_parameter_set("uBoatV", Vector4.ZERO)

static func surf_u(x: float, z: float, q: float) -> float: return Waves.surf_u(x, z, q)
static func level(x: float, z: float) -> float: return Waves.level(x, z)

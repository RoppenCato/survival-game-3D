class_name Small
extends Node3D
## The grass and the small things on the ground. They have no places of their own: the shader finds where each stands, on a square that goes with the eye.
## Every one of them is there from a distance of its own on: nothing comes or goes all along one ring round him (Robin, 2026-12-28; bot=grass).

static var spring: Node3D      ## the wood's spring flowers: Sky3 shows them

func start() -> void:
	var snow: bool = Waters.it.get("snow", 0.0) > 0.5      # where it always lies: a straw here and there through it, and neither flowers nor leaves, which are reckoned out for every place and never drawn
	_lay("grass", ["SPAN 54.", "THINS 11.", "GONE 26.4", "WAY 6.", "SEED 1u"], _tuft(1), 18000 if snow else 72000)
	_lay("grass", ["SPAN 104.", "THINS 33.", "GONE 51.", "WAY 8.", "SEED 2u"], _tuft(2), 9000 if snow else 46000)
	_lay("small", ["PEBBLES", "SPAN 38.", "INK .12", "SEED 9u"], _pebble(), 32000)
	if not snow: _lay("small", ["FLOWERS", "FLAT", "SPAN 56.", "INK 0.", "SEED 21u"], _flower(), 13000)
	_lay("small", ["FLOWERS", "WOODS", "FLAT", "SPAN 42.", "INK 0.", "SEED 25u"], _flower(), 1 if snow else 21000)
	spring = get_child(-1)
	spring.visible = false
	var m := Make.new()
	for i in 9: m.leaf(i * 2.4, 0.0, 0.62 + 0.38 * ((i * 7) % 5) / 4.0, 0.17, 0.16 + i * 0.035, 0.12, 0.0, 1.0 if i % 3 else 2.0)
	if not snow: _lay("small", ["LEAVES", "FLAT", "SPAN 46.", "INK 0.", "SEED 22u"], m.mesh(), 9000)
	m = Make.new()
	m.rod([Vector3(-0.5, 0.02, 0), Vector3(-0.1, 0.045, 0.05), Vector3(0.25, 0.03, 0.02), Vector3(0.55, 0.05, -0.07)], 0.024)
	m.rod([Vector3(0.02, 0.04, 0.05), Vector3(0.22, 0.06, 0.24)], 0.015)
	_lay("small", ["TWIGS", "SPAN 40.", "INK .3", "SEED 23u"], m.mesh(), 3600)
	_lay("small", ["CONES", "SPAN 34.", "INK .3", "SEED 24u"], _cone(), 1900)

func _lay(file: String, defs: Array, mesh: ArrayMesh, n: int) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = n
	mm.custom_aabb = AABB(Vector3.ONE * -1e5, Vector3.ONE * 2e5)
	var buf := PackedFloat32Array()
	buf.resize(n * 12)
	for i in n:
		buf[i * 12] = 1.0
		buf[i * 12 + 5] = 1.0
		buf[i * 12 + 10] = 1.0
	mm.buffer = buf
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = Data.shader(file, "cull_disabled", defs)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

class Make:
	var p := PackedVector3Array()
	var n := PackedVector3Array()
	var k := PackedVector2Array()
	var side := PackedVector2Array()     ## of grass: how far from the blade's own middle line
	var ix := PackedInt32Array()
	func v(at: Vector3, part: float, normal := Vector3.UP, which := 0.0, off := Vector2.ZERO) -> int:
		p.append(at)
		n.append(normal)
		k.append(Vector2(part, which))
		side.append(off)
		return p.size() - 1
	func f(a: Array) -> void:
		ix.append_array(a)
	func leaf(a: float, y0: float, l: float, w: float, up: float, dr: float, k1: float, k2: float) -> void:
		var c := cos(a)
		var s := sin(a)
		var A := v(Vector3(c * 0.02 * l, y0, s * 0.02 * l), k1)
		var B := v(Vector3(c * l * 0.55 - s * w, y0 + up, s * l * 0.55 + c * w), k2)
		var C := v(Vector3(c * l * 0.55 + s * w, y0 + up, s * l * 0.55 - c * w), k2)
		var D := v(Vector3(c * l, y0 + up - dr, s * l), k2)
		f([A, B, C, C, B, D])
	func rod(P: Array, r: float) -> void:
		var was := []
		for i in P.size():
			var q := r * (1.0 - 0.55 * i / (P.size() - 1.0))
			var row := []
			for j in 4:
				var a := j / 4.0 * TAU
				row.append(v(P[i] + Vector3(0, cos(a) * q, sin(a) * q), 0.0, Vector3(0, cos(a), sin(a))))
			if was:
				for j in 4:
					var e := (j + 1) % 4
					f([was[j], row[j], was[e], was[e], row[j], row[e]])
			was = row
	func mesh() -> ArrayMesh:
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = p
		a[Mesh.ARRAY_NORMAL] = n
		a[Mesh.ARRAY_TEX_UV] = k
		a[Mesh.ARRAY_TEX_UV2] = side
		a[Mesh.ARRAY_INDEX] = ix
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		return m

func _tuft(seed_: int) -> ArrayMesh:
	var R := RandomNumberGenerator.new()
	R.seed = seed_ * 7919
	var m := Make.new()
	for k in 7:
		var a := k / 7.0 * 6.283 + R.randf() * 0.8
		var d := R.randf() * 0.17
		var o := Vector2(cos(a * 1.7), sin(a * 1.7)) * d
		var w := 0.017 + R.randf() * 0.012
		var h := 0.55 + R.randf() * 0.45
		var lean := 0.10 + R.randf() * 0.2
		var dx := cos(a)
		var dz := sin(a)
		var i := m.p.size()
		for tw in [[0.0, 1.0], [0.5, 0.75], [1.0, 0.0]]:
			var t: float = tw[0]
			for s in ([-1.0, 1.0] if tw[1] > 0.0 else [0.0]):
				var off: Vector2 = Vector2(-dz, dx) * (w * tw[1] * s)
				m.v(Vector3(o.x + dx * lean * t * t + off.x, h * t, o.y + dz * lean * t * t + off.y), t, Vector3.UP, k / 7.0, off)
		m.f([i, i + 1, i + 2, i + 1, i + 3, i + 2, i + 2, i + 3, i + 4])
	return m.mesh()

func _pebble() -> ArrayMesh:
	var s := SphereMesh.new()
	s.radius = 1.0
	s.height = 2.0
	s.radial_segments = 7
	s.rings = 3
	var a := s.get_mesh_arrays()
	var p: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	for i in p.size():
		var q := p[i]
		var k := 1.0 + 0.09 * sin(q.x * 5.1 + q.y * 3.3 + q.z * 4.7)
		p[i] = Vector3(q.x * k, q.y * k * 0.62, q.z * k)
	var b := []
	b.resize(Mesh.ARRAY_MAX)
	b[Mesh.ARRAY_VERTEX] = p
	b[Mesh.ARRAY_NORMAL] = a[Mesh.ARRAY_NORMAL]
	b[Mesh.ARRAY_INDEX] = a[Mesh.ARRAY_INDEX]
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b)
	return m

func _flower() -> ArrayMesh:
	var m := Make.new()
	m.leaf(1.0, 0.0, 0.16, 0.02, 0.5, -0.5, 0.0, 0.0)
	m.leaf(1.6, 0.0, 0.10, 0.03, 0.45, -0.5, 0.0, 0.0)
	m.leaf(4.5, 0.0, 0.5, 0.07, 0.22, 0.05, 0.0, 0.0)
	for i in 7:
		var a := i / 7.0 * 6.283
		var P := []
		for dw in [[0.02, 0.0], [0.12, 0.052], [0.12, -0.052], [0.165, 0.028], [0.165, -0.028]]:
			P.append(m.v(Vector3(cos(a) * dw[0] - sin(a) * dw[1], 0.96 + (0.03 if P else 0.0), sin(a) * dw[0] + cos(a) * dw[1]), 1.0))
		m.f([P[0], P[1], P[2], P[2], P[1], P[3], P[2], P[3], P[4]])
	var c := m.v(Vector3(0, 1.03, 0), 2.0)
	var r := []
	for i in 6: r.append(m.v(Vector3(cos(i * 1.047) * 0.05, 1.0, sin(i * 1.047) * 0.05), 2.0))
	for i in 6: m.f([c, r[i], r[(i + 1) % 6]])
	return m.mesh()

func _cone() -> ArrayMesh:
	var m := Make.new()
	var was := []
	for j in 6:
		var t := j / 5.0
		var r := 0.42 * sin(pow(t, 0.75) * 2.7 + 0.25)
		var row := []
		for i in 6:
			var a := (i + j * 0.5) / 6.0 * TAU
			row.append(m.v(Vector3(t * 1.5 - 0.75, 0.36 + cos(a) * r, sin(a) * r), float((i + j) % 2), Vector3(0.2, cos(a), sin(a))))
		if was:
			for i in 6:
				var e := (i + 1) % 6
				m.f([was[i], row[i], was[e], was[e], row[i], row[e]])
		was = row
	return m.mesh()

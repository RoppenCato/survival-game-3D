class_name Edge
extends Node3D
## What is seen of a blow: the pale sweep the blade leaves in the air, and the mark where it strikes. Both short.

const N := 40
const LIFE := 0.13
static var it: Edge
var rib := MeshInstance3D.new()
var mat := ShaderMaterial.new()
var S := []            ## [near end, far end, age]
var stars := []
var was: Variant = null

func start() -> void:
	it = self
	mat.shader = load("res://shaders/ribbon.gdshader")
	mat.render_priority = 10
	# a strip of forty steps; the shader lays it along where the blade has been
	var v := PackedVector3Array()
	var ix := PackedInt32Array()
	for i in N:
		v.append(Vector3(i / (N - 1.0), 0, 0))
		v.append(Vector3(i / (N - 1.0), 1, 0))
		if i: ix.append_array([i * 2 - 2, i * 2 - 1, i * 2, i * 2, i * 2 - 1, i * 2 + 1])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_INDEX] = ix
	var m2 := ArrayMesh.new()
	m2.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	rib.mesh = m2
	rib.material_override = mat
	rib.visible = false
	rib.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rib.custom_aabb = AABB(Vector3.ONE * -1e4, Vector3.ONE * 2e4)
	add_child(rib)
	for i in 4:
		var m := MeshInstance3D.new()
		var q := QuadMesh.new()
		m.mesh = q
		var t := ShaderMaterial.new()
		t.shader = load("res://shaders/star.gdshader")
		t.render_priority = 11
		m.material_override = t
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.visible = false
		m.extra_cull_margin = 2.0
		add_child(m)
		stars.append({"m": m, "t": 9.0, "life": 0.12, "mat": t})

static func strike(at: Vector3, big := 0.0) -> void:
	var b: Dictionary = it.stars[0]
	for s in it.stars:
		if s.t > b.t: b = s
	b.t = 0.0
	b.life = 0.17 if big > 0.0 else 0.12
	b.m.position = at
	b.mat.set_shader_parameter("s", randf() * TAU)
	b.mat.set_shader_parameter("big", big)
	b.mat.set_shader_parameter("t", 0.0)
	b.m.visible = true

## on: the blow whose blade is cutting now, or null; g: the hand; near, far: the blade's two ends along it.
func tick(dt: float, real: float, on: Variant, g: Node3D, near: float, far: float) -> void:
	for s in stars:
		if s.m.visible:
			s.t += real
			s.mat.set_shader_parameter("t", s.t / s.life)
			if s.t > s.life: s.m.visible = false
	for s in S: s[2] += dt
	if on != null and dt > 0.0:
		var X := g.global_transform
		if not is_same(was, on): S.clear()
		was = on
		S.append([X * Vector3(0, near, 0), X * Vector3(0, far, 0), 0.0])
	while S.size() and S[0][2] > LIFE: S.pop_front()
	while S.size() > 40: S.pop_front()
	rib.visible = S.size() > 2
	if not rib.visible: return
	var A := PackedVector4Array()
	var B := PackedVector4Array()
	for q in S:
		A.append(Vector4(q[0].x, q[0].y, q[0].z, 1.0 - q[2] / LIFE))
		B.append(Vector4(q[1].x, q[1].y, q[1].z, 0))
	mat.set_shader_parameter("uA", A)
	mat.set_shader_parameter("uB", B)
	mat.set_shader_parameter("uC", S.size())

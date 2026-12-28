class_name Paint
extends Node3D
## Painting the ground with the mallet in hand: a trodden path, a gravel path, moss, and grass again. The ground itself is Land's (Land.paint); this is the brush.

const BRUSH := {"earth": {"n": "Trodden path", "c": "8a6238"}, "gravel": {"n": "Gravel path", "c": "a49c8c"}, "moss": {"n": "Moss", "c": "4d7a34"}, "grass": {"n": "Grass again", "c": "7fae4a"}}

static var it: Paint
static var size := {"r": 1.1, "min": 0.6, "max": 3.2}
var ring: MeshInstance3D
var mat: ShaderMaterial

static func start(scene: Node3D = null) -> void:
	size.r = 1.1
	it = Paint.new()
	(scene if scene else Main.it).add_child(it)

## A circle of short strokes that lies on the ground (the shader lifts it there).
func _ready() -> void:
	var p := PackedVector3Array()
	var ix := PackedInt32Array()
	for i in 73:
		for s in [-1.0, 1.0]: p.append(Vector3(i / 72.0, s, 0))
	for i in 72: ix.append_array([i * 2, i * 2 + 1, i * 2 + 2, i * 2 + 2, i * 2 + 1, i * 2 + 3])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = p
	a[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	m.custom_aabb = AABB(Vector3.ONE * -1e4, Vector3.ONE * 2e4)
	mat = ShaderMaterial.new()
	mat.shader = load("res://shaders/brush.gdshader")
	mat.render_priority = 18
	ring = MeshInstance3D.new()
	ring.mesh = m
	ring.material_override = mat
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ring.visible = false
	add_child(ring)

func _exit_tree() -> void:
	if it == self: it = null

## Where the brush is: at {x, z}; k: its kind; good: whether it can paint there. null: no brush.
static func show_brush(at: Variant, k := "earth", good := true) -> void:
	if it == null: return
	it.ring.visible = at != null
	if at == null: return
	it.mat.set_shader_parameter("at", Vector3(at.x, at.z, size.r))
	it.mat.set_shader_parameter("tone", (Color(BRUSH[k].c).lightened(0.35) if good else Color("ff5a3c")).srgb_to_linear())

static func wider(s: float) -> void:
	size.r = clampf(size.r * exp(s * 0.16), size.min, size.max)

## One touch of the brush; how much of the ground it changed.
static func dab(x: float, z: float, k: String) -> int:
	return Land.paint(x, z, size.r, k)

## From where the brush was (or null) to where it is. True if it changed anything.
static func stroke(from: Variant, to: Vector2, k: String) -> bool:
	if from == null: return dab(to.x, to.y, k) > 0
	var n := 0
	var many := maxi(1, ceili(to.distance_to(from) / (size.r * 0.3)))
	for i in range(1, many + 1):
		var p: Vector2 = from.lerp(to, float(i) / many)
		n += dab(p.x, p.y, k)
	return n > 0

static func kind_at(x: float, z: float) -> String:
	return Land.kind_at(x, z)

static func tick(_dt := 0.0) -> void: pass

static func save() -> Array: return Land.painted()
static func load_saved(l: Variant = null) -> void: Land.paint_back(l if l is Array else [])

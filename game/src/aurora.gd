class_name Aurora
extends MeshInstance3D
## The northern lights: only in the north, only on a clear night, about one in three, and never for the whole of it. Slow, green, soft (Robin: no glowing weird lights, so it is no stronger than the moonlit clouds). Mine.

const MOST := 1.5
static var it: Aurora
static var own := -1.0      ## held at this strength for pictures and tests; under nought: as the nights bring it
var _m: ShaderMaterial
var _on := 0.0

static func start(under: Node) -> void:
	it = Aurora.new()
	var s := SphereMesh.new()
	s.radius = 2250.0
	s.height = 4500.0
	s.radial_segments = 32
	s.rings = 20
	it.mesh = s
	it._m = ShaderMaterial.new()
	it._m.shader = load("res://shaders/aurora.gdshader")
	it._m.render_priority = -109      # after the sky, before the clouds
	it.material_override = it._m
	it.custom_aabb = AABB(Vector3.ONE * -1e5, Vector3.ONE * 2e5)
	it.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	it.visible = false
	under.add_child(it)

## How strong they would be in that night at that hour, were the sky clear: 0 to 1. A night is counted by the day it began in.
static func of(day: int, hour: float) -> float:
	var n := day if hour > 12.0 else day - 1
	var a := absf(sin(n * 12.9898 + 4.1) * 43758.5453)
	if a - floorf(a) > 0.36: return 0.0
	var b := absf(sin(n * 78.233 + 1.7) * 43758.5453)
	var h := fposmod(hour - 12.0, 24.0)                       # 12 at midnight
	var from := 10.6 + 1.6 * (b - floorf(b))
	return smoothstep(from, from + 0.8, h) * (1.0 - smoothstep(from + 2.8, from + 4.2, h))

static func tick(real: float) -> void:
	if it == null or not is_instance_valid(it): return
	var N := Sky3.now
	var want := own if own >= 0.0 else of(Sky3.day, Sky3.hour)
	want *= smoothstep(0.7, 1.0, N.night) * (1.0 - clampf(N.dim * 1.4 + N.snow * 2.0, 0.0, 1.0)) * (0.0 if Sky3.under else 1.0)
	it._on = want if real > 0.5 else move_toward(it._on, want, real * 0.05)
	it.visible = it._on > 0.004
	if it.visible: it._m.set_shader_parameter("uOn", it._on * MOST)

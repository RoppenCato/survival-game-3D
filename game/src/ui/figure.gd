class_name UiFigure
extends TextureRect
## He himself in the arched window of the bag, as he stands in the world and with what he wears, seen by an eye of its own before him.
## Only he is seen: his meshes are shown on a layer of their own too. Turned with the pointer, held and drawn aside.

const LAYER := 1 << 18

var view := SubViewport.new()
var eye := Camera3D.new()
var turn := 0.0
var _spin := 0.0
var _held := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	view.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	view.positional_shadow_atlas_size = 0
	add_child(view)
	eye.fov = 24.0
	eye.near = 0.3
	eye.far = 12.0
	eye.cull_mask = LAYER
	# nothing behind him, and none of what is laid over the world's own picture
	var bare := Environment.new()
	bare.background_mode = Environment.BG_CLEAR_COLOR
	bare.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	bare.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	eye.environment = bare
	eye.compositor = Compositor.new()
	view.add_child(eye)
	eye.current = true
	texture = view.get_texture()
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	var m := ShaderMaterial.new()
	m.shader = load("res://ui/shader/figure.gdshader")
	m.set_shader_parameter("arch", UiLook.pic("arch_mask"))
	material = m

func wake() -> void:
	turn = 0.42
	_spin = 0.0
	_fit()
	dress()
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_look()

func _fit() -> void:
	var k: float = get_window().content_scale_factor * minf(get_window().size.x / float(UI.WIDE), get_window().size.y / float(UI.HIGH))
	view.size = Vector2i(size * clampf(k, 0.8, 3.0)) if size.x > 1.0 else Vector2i(380, 660)

func sleep() -> void:
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED

func dress() -> void:
	if Main.it.hero: _layer(Main.it.hero)

func _layer(n: Node) -> void:
	if n is GeometryInstance3D: n.layers |= LAYER
	for c in n.get_children(): _layer(c)

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT: _held = e.pressed
	elif e is InputEventMouseMotion and _held:
		turn -= e.relative.x * 0.012
		_spin = -e.relative.x * 0.35

func tick(dt: float) -> void:
	if not _held:
		turn += _spin * dt
		_spin *= exp(-4.0 * dt)
	_look()

func _look() -> void:
	var h: Variant = Main.it.hero
	var a: float = h.yaw + turn
	var foot := Vector3(h.p.x, h.drawn, h.p.z)
	var from := foot + Vector3(sin(a) * 5.9, 1.30, cos(a) * 5.9)
	eye.look_at_from_position(from, foot + Vector3(0, 0.93, 0))

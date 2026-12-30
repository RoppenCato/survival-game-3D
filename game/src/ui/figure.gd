class_name UiFigure
extends TextureRect
## He himself in the arched window of the bag and of the arena's board, always a plain likeness of him (Robin, 2026-12-30: "not showing as he is right now, cause it looks weird when in a boat, carrying a wolf etc"):
## another than the one out there, in a small world of his own, upright and breathing, in what he wears, his shield, his quiver and his blade hung where they hang when his hands are empty; in the same light by day and
## night, in storm and cave. Turned with the pointer, held and drawn aside.

const LAYER := 1 << 18

var view: SubViewport
var eye: Camera3D
var plain: Plain
var turn := 0.0
var _spin := 0.0
var _held := false

## A window into the world with an eye that sees only what is on this layer: [the window, its eye]. (His own looks into another world; the arena's and the raids' men stand in this one.)
static func window() -> Array:
	var v := SubViewport.new()
	v.transparent_bg = true
	v.msaa_3d = Viewport.MSAA_4X
	v.render_target_update_mode = SubViewport.UPDATE_DISABLED
	v.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	v.positional_shadow_atlas_size = 0
	var e := Camera3D.new()
	e.fov = 24.0
	e.near = 0.3
	e.far = 12.0
	e.cull_mask = LAYER
	# nothing behind him, and none of what is laid over the world's own picture
	var bare := Environment.new()
	bare.background_mode = Environment.BG_CLEAR_COLOR
	bare.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	bare.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	e.environment = bare
	e.compositor = Compositor.new()
	v.add_child(e)
	return [v, e]

func _ready() -> void:
	var two := window()
	view = two[0]
	eye = two[1]
	view.own_world_3d = true
	eye.cull_mask = 1
	mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(view)
	plain = Plain.new()
	view.add_child(plain)
	plain.start(null, Vector3.ZERO)
	var sun := DirectionalLight3D.new()      # it goes with the eye: from the upper left whichever way he is turned
	eye.add_child(sun)
	sun.basis = Basis.looking_at(-FROM)
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 9.0
	sun.shadow_bias = 0.02
	sun.shadow_normal_bias = 0.6
	sun.shadow_blur = 1.4
	_look()
	dress()
	plain.give("arm", "shield")
	for i in 40: plain.tick(0.05)      # his hair comes to hang
	Plain._own_light(plain)
	# drawn once while nobody looks, with a thing on him, so that the bag opens without a hitch
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	texture = view.get_texture()
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	var m := ShaderMaterial.new()
	m.shader = load("res://ui/shader/figure.gdshader")
	m.set_shader_parameter("arch", UiLook.pic("window_mask"))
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
	view.size = Vector2i(size * clampf(k, 0.8, 3.0)) if size.x > 1.0 else Vector2i(380, 648)

func sleep() -> void:
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED

func dress() -> void:
	if Play.S.get("gear") is Dictionary: plain.put_on_him()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT: _held = e.pressed
	elif e is InputEventMouseMotion and _held:
		turn -= e.relative.x * 0.012
		_spin = -e.relative.x * 0.35

func tick(dt: float) -> void:
	if not _held:
		turn += _spin * dt
		_spin *= exp(-4.0 * dt)
	plain.tick(dt)
	_look()

func _look() -> void:
	eye.look_at_from_position(Vector3(sin(turn) * 5.9, 1.30, cos(turn) * 5.9), Vector3(0, 0.93, 0))

const FROM := Vector3(-0.50, 0.62, 0.60)      ## where the light comes from, seen from the eye
## The light he stands in, in the place of the world's (game/shaders/common.gdshaderinc has what each is): a clear forenoon in summer, no wind, no wet, no cave.
const LIGHT := {"uSunD": Vector3(-0.50, 0.62, 0.60), "uSunP": Vector3(-0.50, 0.62, 0.60), "uSunI": Vector3(2.45, 2.12, 1.66), "uSunC": Vector3(1, 0.88, 0.70), "uHemS": Vector3(0.72, 0.86, 1.08), "uHemG": Vector3(0.50, 0.49, 0.36), "uBounce": Vector3(0.16, 0.13, 0.06),
	"uTop": Vector3(0.07, 0.31, 0.60), "uHor": Vector3(0.77, 0.74, 0.65), "uNight": 0.0, "uGk": 0.0, "uFogD": 0.0, "uShade": 0.0, "uTime": 0.0, "uWind": Vector2.ZERO, "uCs": Vector2.ZERO, "uWx": Vector4.ZERO, "uMist": Vector2.ZERO, "uFlash": Vector4.ZERO,
	"uAutumn": 0.0, "uWinter": 0.0, "uSpring": 0.0, "uHero": Vector3.ZERO, "uEye": Vector3(0, 1.3, 5.9), "uCvK": Vector2(0, 1), "uFellT": -1.0, "uLeafB": Vector4(1e6, 1e6, 1, 1), "uRoomAt": Vector3(1e6, 1e6, 1), "uBare": Projection(Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO)}

## He who stands there: the hero's own figure, movements and clothes, and nothing of what the hero is about.
class Plain extends Hero:
	static var _mats := {}      ## a material of the world's: the same with a light of its own
	var idle := Hands.new()     ## hands that do nothing

	func start(_things_: Things, _at: Vector3) -> void:
		lamp.free()
		fig = Fig.person({"file": "hero"})
		fig.split()
		add_child(fig)
		for from: Fig.Src in [fig.S, Fig.src("wardrobe")]: for n: String in from.meshes: fig.put_on(n, from)
		for n: String in ["R", "L", "arm"]: fig.place(n)
		body = Body.new(fig)
		fig.body = body
		fig.over = true
		sling = Sling.new(fig)
		hang = Hang.new(fig)
		for l in hang.hair: _loose[l] = l.most
		for chain: Array in hang.capes: for l: Hang.Link in chain: _loose[l] = l.most
		_calm_hit()
		_archer()
		super.dress({})
		_own_light(self)

	## The ground is level, wherever the hero stands.
	func floor_at(_x: float, _z: float, _y := 0.0, _up := 0.0) -> float: return 0.0
	func _under(_x: float, _z: float) -> float: return 0.0
	func _light(_dt := 0.0) -> void: pass

	func tick(dt: float) -> void:
		real = dt
		_idle = 9.0      # he does not look about him
		_clips(dt, 1.0, 13.0, false, idle)

	## What he wears, and what hangs on him when he has nothing in his hands: as Play.wear has it.
	func put_on_him() -> void:
		var G: Dictionary = Play.S.gear
		give("arm", Goods.shape(G.shield) if G.get("shield") else null)
		give("back", "quiver" if G.get("quiver") else null)
		var arm: Variant = Play._last_arm if Play._last_arm and Play.count(Play._last_arm) else Play._first(["sword", "axe"])
		var blade: Variant = Play._last_blade if Play._last_blade and Play.count(Play._last_blade) else Play._sheathed()
		var axe: Variant = null
		if blade: axe = arm if arm and not SHEATH.has(arm) else Play._first(["axe"])
		give("hip", Play.ITEM[blade].model + "+" + SHEATH[blade] if blade else Play.ITEM[arm].model if arm else null)
		give("hipR", Play.ITEM[axe].model if axe else null)
		var w := {}
		for g: String in ["tunic", "trousers", "shoes", "hood", "cloak", "hands"]:
			w[g] = G.get(g)
			if Garb.can_dye(w[g]): w[g + "_dye"] = Garb.dyed(w[g])
		if w != wear: super.dress(w)
		_clips(0.0, 1.0, 13.0, false, idle)
		_own_light(self)

	## All that is on him takes its light from LIGHT and not from the sky out there: the same shader, its world's numbers made its own.
	static func _own_light(n: Node) -> void:
		if n is GeometryInstance3D and n.material_override is ShaderMaterial and not n.material_override.has_meta("plain"):
			var m: ShaderMaterial = n.material_override
			if not _mats.has(m):
				var c: ShaderMaterial = m.duplicate()
				c.shader = Shader.new()
				c.shader.code = "#define global\n" + m.shader.code
				for k: String in LIGHT: c.set_shader_parameter(k, LIGHT[k])
				c.set_shader_parameter("uN", Main.it.keep[0])
				c.set_meta("plain", true)
				_mats[m] = c
			n.material_override = _mats[m]
		for c in n.get_children(): _own_light(c)

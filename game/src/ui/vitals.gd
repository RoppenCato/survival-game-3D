class_name UiVitals
extends ColorRect
## His health and his breath low on the glass (Robin, 2026-12-30: "down in the middle left next to the character like many games does it nowadays? It needs to not be in the way tho", "Or maybe it should be in the bottom above
## the toolbar?", "Keep the old option if i dont like it"). UI.choices.bars says which: "side" two slim bows at his left side that go with him, "belt" two slim bars over the bar of six, "corner" the carved staves at the
## upper left (Hud._draw_bars), which stand there in any case while a board is open, beside what the bag says of him.
##
## Beside him they are seen only while they have something to say (mine): health when some is missing, when somebody is after him, and for a while after it changed; breath while it is not whole.

const ROUND := 0.98            ## metres from the middle of him to the bow: clear of a shield on his arm
const NEAR := 104.0            ## and never nearer or further than so on the glass
const FAR := 208.0
const LIFT := 30.0             ## over the bar of six: so much higher stands what stood right over it
const LINGER := 3.0

var _slate: UiSlate            ## the number at the bow's foot
var _hp_a := 0.0
var _st_a := 0.0
var _hp_t := 0.0               ## how long health is still shown though it is whole
var _st_t := 0.0
var _was := Vector2(-1, -1)
var _at := Vector2.ZERO        ## his middle on the glass, and how long a metre is there
var _one := 0.0
var _said := ""
var _foot := Vector2.ZERO

static func how() -> String: return UI.choices.bars
## In the corner, as before.
static func in_corner() -> bool: return how() == "corner" or UI.is_open() != ""
## How much higher what stands right over the bar of six has to stand.
static func lift() -> float: return LIFT if how() == "belt" and UI.is_open() == "" else 0.0

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://ui/shader/vitals.gdshader")
	material = m

func _ready() -> void: _slate = UiSlate.on(self, _number)

func tick(dt: float, hud: Hud) -> void:
	var there := not in_corner() and hud.back > 0.0 and UI.said.is_empty() and Main.it.view.shows == null
	var full := Vector2(Play.max_hp(), Play.max_st())
	var now := Vector2(hud.hp(), hud.st())
	if _was.x < 0.0: _was = now
	if absf(now.x - _was.x) > 0.05: _hp_t = LINGER
	if now.y < _was.y - 0.05 or now.y < full.y - 0.5: _st_t = 0.7
	_was = now
	_hp_t -= dt
	_st_t -= dt
	var beside := how() == "side"
	var hp_on := there and (not beside or now.x < full.x - 0.5 or _hp_t > 0.0 or Fight.hunted())
	var st_on := there and (not beside or _st_t > 0.0)
	_hp_a = move_toward(_hp_a, 1.0 if hp_on else 0.0, dt * (7.0 if hp_on else 1.6 if there else 9.0))
	_st_a = move_toward(_st_a, 1.0 if st_on else 0.0, dt * (9.0 if st_on else 2.4 if there else 9.0))
	visible = _hp_a > 0.0 or _st_a > 0.0
	if not visible:
		_one = 0.0
		return
	var m: ShaderMaterial = material
	if beside: _beside(dt, hud, m)
	else: _over_belt(hud, m)
	var part := now.x / full.x
	var beat := 0.0 if part > 0.27 or now.x <= 0.0 else 0.5 + 0.5 * sin(UI.clock * 5.0)
	m.set_shader_parameter("now", Vector4(hud._hp / full.x, hud._lost / full.x, hud._st / full.y, 1.0 if now.y < 22.0 else 0.0))
	m.set_shader_parameter("seen", Vector4(_hp_a, _st_a, beat, 0.0))
	var says := "%d %d %.2f %.2f" % [ceili(maxf(0.0, now.x)), roundi(maxf(0.0, now.y)), _hp_a, _st_a]
	if says != _said:
		_said = says
		_slate.queue_redraw()

## Bent round his left side, at the height of his trunk. It goes with him over the glass, softly; how near he is seen makes it larger or smaller, within reason.
func _beside(dt: float, hud: Hud, m: ShaderMaterial) -> void:
	var c: Camera3D = hud.cam
	var p: Vector3 = Main.it.hero.p + Vector3(0, 1.0, 0)
	var deep := -(c.global_transform.affine_inverse() * p).z
	var to := hud.size * Vector2(0.5, 0.55)
	var one := 150.0
	if deep > 0.8 and Main.it.hero.fig.visible:
		one = hud.size.y / 2.0 / tan(deg_to_rad(c.fov / 2.0)) / deep
		to = c.unproject_position(p)
	var k := 1.0 if _one == 0.0 else 1.0 - exp(-16.0 * dt)
	_at = _at.lerp(to, k)
	_one = lerpf(_one, one, k)
	var r := clampf(ROUND * _one, NEAR, FAR)
	var reach := clampf(r * 0.56, 66.0, 104.0)
	var tall := 2.0 * r * sin(minf(1.4, reach / r)) + 40.0
	var deep_in := r * (1.0 - cos(reach / r))
	var box := Vector2(deep_in + 46.0, tall)
	size = box
	position = Vector2(clampf(_at.x - r - 24.0, 14.0, hud.size.x - box.x), clampf(_at.y - tall / 2.0, 12.0, hud.size.y - 112.0 - tall))
	_foot = Vector2(r + 24.0 - r * cos(reach / r), tall / 2.0 + r * sin(reach / r))
	m.set_shader_parameter("box", box)
	m.set_shader_parameter("mid", Vector2(r + 24.0, tall / 2.0))
	m.set_shader_parameter("r", r)
	m.set_shader_parameter("reach", reach)
	m.set_shader_parameter("off", Vector4(5.0, 9.0, -7.5, 6.0))

## Two slim bars as long as the bar of six, right over it; over its words while he builds.
func _over_belt(hud: Hud, m: ShaderMaterial) -> void:
	var w := Hud.BELT * Hud.STEP - (Hud.STEP - Hud.CELL) + 2.0 * Hud.STRAP.x
	var box := Vector2(w, 34.0)
	size = box
	position = Vector2((hud.size.x - w) / 2.0, hud.belt_at(0).y - Hud.CELL / 2.0 - Hud.STRAP.y - 33.0 - (54.0 if Builder.on else 0.0))
	m.set_shader_parameter("box", box)
	m.set_shader_parameter("mid", Vector2(w / 2.0, 17.0))
	m.set_shader_parameter("r", 0.0)
	m.set_shader_parameter("reach", w / 2.0 - 8.0)
	m.set_shader_parameter("off", Vector4(-4.0, 11.0, 8.5, 6.0))

func _number(c: Control) -> void:
	var hud: Hud = Main.it.hud
	var a := _hp_a
	if a <= 0.0: return
	var n := str(ceili(maxf(0.0, hud.hp())))
	if how() == "side": UiLook.write(c, n, _foot + Vector2(2.0, 19.0), 17, Color(UiLook.BRIGHT, a), UiLook.bold, 0.5, 2.2)
	else: UiLook.write(c, n, Vector2(-6.0, 18.5), 18, Color(UiLook.BRIGHT, a), UiLook.bold, 1.0, 2.2)

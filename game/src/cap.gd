class_name Cap
extends MultiMeshInstance3D
## The cloud that some mornings lies round the big mountain's top, a ring of it below the bald rock: through it on the path, and out above it. On about half the
## mornings it is there until the sun has warmed the rocks; in rain, snow and mist all day.

const N := 64
static var it: Cap
static var how := 0.0
static var _mat: ShaderMaterial

static func start() -> void:
	it = null
	if not Waters.at_home(): return
	it = Cap.new()
	it.name = "Cap"
	Main.it.add_child(it)
	it._make()

func _make() -> void:
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 77
	var top := Ch1.LOOKOUT
	var quad := QuadMesh.new()
	quad.size = Vector2(2, 2)
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	multimesh.mesh = quad
	multimesh.instance_count = N
	for i in N:
		var high := 84.0 + 26.0 * rnd.randf()
		var a := TAU * (i + rnd.randf()) / N
		var p := _side(top, a, high)
		var to := _side(top, a - 0.55, high) - p      # with the west wind, round by the south
		var wide := rnd.randf_range(15.0, 27.0)
		multimesh.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(p.x, high, p.y)))
		multimesh.set_instance_custom_data(i, Color(to.x, to.y, rnd.randf(), wide))
	custom_aabb = AABB(Vector3(top.x - 170, 60, top.y - 170), Vector3(340, 80, 340))
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://shaders/cap.gdshader")
	_mat.render_priority = 4
	material_override = _mat
	visible = false

## Where the mountain's side is so high, that way from its top, and a little out from it.
static func _side(top: Vector2, a: float, high: float) -> Vector2:
	var d := Vector2(cos(a), sin(a))
	var r := 6.0
	while r < 150.0 and Land.height(top.x + d.x * r, top.y + d.y * r) > high: r += 2.0
	return top + d * (r + 5.0)

static func tick(dt: float, at_once := false) -> void:
	if it == null: return
	var day: Dictionary = Play.S.day
	var due := 0.0
	if Weather.Dice.new(Weather.SEED * 17 + int(day.n) * 6151 + 3).roll() < 0.5: due = smoothstep(3.0, 5.0, day.t) * smoothstep(10.6, 8.4, day.t)
	var now := Sky3.now
	due = clampf(maxf(due, maxf(now.mist, maxf(now.rain, now.snow) * 1.2)), 0.0, 1.0)
	if Main.it.args.has("cap"): due = float(Main.it.args.cap)      # for looking at it: cap=1
	how = due if at_once or Main.it.args.has("cap") else move_toward(how, due, dt / 40.0)
	it.visible = how > 0.01 and not Cave.inside()
	if it.visible: _mat.set_shader_parameter("how", how)

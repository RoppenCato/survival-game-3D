class_name Ghosts
extends Node3D
## The piece in his hand as it would stand (in its own colours, a little green; red where it would fall; pale where he lacks what it costs),
## and a breath of colour on the piece he looks at: how firmly it is held, green on the ground, through yellow, to red.

var ghost := MeshInstance3D.new()
var half := MeshInstance3D.new()       ## the other slope of a piece that closes a roof (fit.gd)
var hint := MeshInstance3D.new()
var mat: ShaderMaterial
var mat_cut: ShaderMaterial            ## the same for what is cut to fit or stands on posts
var hint_mat: ShaderMaterial
var to: Snap.Ghost
var state := "good"
var key := ""
var at := Vector3.ZERO
var a := 0.0
var no := 0.0
var time := 0.0

func _ready() -> void:
	mat = ShaderMaterial.new()
	mat.shader = ResourceLoader.load("res://shaders/ghost.gdshader")
	mat.render_priority = 20
	mat_cut = ShaderMaterial.new()
	mat_cut.shader = Shader.new()
	mat_cut.shader.code = mat.shader.code.replace("shadows_disabled;", "shadows_disabled;\n#define CUT")
	mat_cut.render_priority = 20
	hint_mat = ShaderMaterial.new()
	hint_mat.shader = ResourceLoader.load("res://shaders/hint.gdshader")
	hint_mat.render_priority = 19
	for q in [[ghost, mat], [half, mat_cut], [hint, hint_mat]]:
		q[0].material_override = q[1]
		q[0].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		q[0].visible = false
		if q[0] != half: add_child(q[0])
	ghost.add_child(half)

## How firmly a piece is held, as a colour.
static func hue(h: float) -> Color:
	if h <= 0.0: return Color("ff4a2c")
	return Color.from_ok_hsl(0.08 + 0.32 * h / 100.0, 0.75, 0.62)

func show_at(g: Snap.Ghost, how: String, sight: Snap.Sight) -> void:
	state = how
	var p: Build.Piece = sight.p if g != null and sight != null else null
	hint.visible = p != null
	if p != null:
		hint.mesh = Build.shape_of(p.k, p.v)
		hint.transform = p.X * Fit.stretch(p.K)
		_cut(hint, p.K.cut)
		hint.set_instance_shader_parameter("reach", Vector4(p.deep[0], p.deep[1], p.deep[2], p.deep[3]) if p.k == "floorP" else Vector4(-1, -1, -1, -1))
		hint_mat.set_shader_parameter("tone", hue(100.0 if p.K.thing != "" else p.h).srgb_to_linear())
	if g == null:
		to = null
		key = ""
		ghost.visible = false
		return
	var K: Build.Kind = Build.KIND[g.k] if g.cut == null else Fit.kind(g.k, g.cut)
	var v := Build.which(K, g.x, g.y, g.z)
	var name_ := "mend.%d.new" % int(g.gap.i) if g.gap != null else "piece.%s.%d" % [g.k, v]
	if g.gap == null and (to == null or key == "" or not key.begins_with("piece.%s." % g.k) or at.distance_to(g.at()) > 5.0):
		at = g.at()
		a = g.a
	if key != name_:
		key = name_
		ghost.mesh = Data.mesh(name_) if g.gap != null else Build.shape_of(g.k, v)
	to = g
	ghost.visible = true
	var c := hue(0.0 if how == "bad" else g.h)
	var much := 0.72 if how == "bad" else 0.0
	for m: ShaderMaterial in [mat, mat_cut]:
		m.set_shader_parameter("tone", c.srgb_to_linear())
		m.set_shader_parameter("much", much if much > 0.0 else 0.16)
		m.set_shader_parameter("pale", 1.0 if how == "dear" else 0.0)
	ghost.material_override = mat_cut if g.cut != null or g.k == "floorP" else mat
	_cut(ghost, g.cut)
	stretch = Fit.stretch(K)
	half.visible = K.corner == 3
	if half.visible:
		half.mesh = ghost.mesh
		half.transform = Fit.other_half(K)
		_cut(half, g.cut)
	if g.k == "floorP":
		var deep := Build.depths(Transform3D(Basis(Vector3.UP, g.a), g.at()), g.k)
		ghost.set_instance_shader_parameter("reach", Vector4(deep[0], deep[1], deep[2], deep[3]))

var stretch := Transform3D.IDENTITY

static func _cut(m: MeshInstance3D, c: Fit.Cut) -> void:
	m.set_instance_shader_parameter("cutBox", c.box() if c != null else Vector4(-99, 99, -99, 99))
	m.set_instance_shader_parameter("cutTop", c.top if c != null else Vector4(99, 0, 99, 0))

func shake() -> void:
	no = 0.22

func tick(dt: float) -> void:
	time += dt
	if to == null: return
	if to.gap != null:
		ghost.transform = Transform3D.IDENTITY
		return
	var k := 1.0 - exp(-dt * 60.0) if to.held else 1.0
	at = at.lerp(to.at(), k)
	a += angle_difference(a, to.a) * k
	no = maxf(0.0, no - dt)
	var aside := Vector3(sin(no * 70.0) * no * 0.22, 0, 0) if no > 0.0 else Vector3.ZERO
	var s := 1.0 + 0.004 * sin(time * 5.0)
	ghost.transform = Transform3D(Basis(Vector3.UP, a) * Basis.from_scale(Vector3(s, s, s)), at + Basis(Vector3.UP, a) * aside) * stretch

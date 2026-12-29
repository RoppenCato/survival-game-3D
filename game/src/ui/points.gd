class_name UiPoints
extends Control
## The points of the piece in his hand and of the piece it goes to, small on the glass while he holds it by hand (Q, src/points.gd): dots of vellum with a ring of ink, the one in use larger and golden.

const INK := Color(0.15, 0.09, 0.06, 0.9)
const MINE := Color(0.96, 0.90, 0.76, 0.95)
const THEIRS := Color(0.80, 0.74, 0.62, 0.70)
const NOW := Color(0.97, 0.76, 0.30, 1.0)

static var it: UiPoints
var _had := false

## Every frame he builds: `m` as Points.marks gives them.
static func show_marks(m: Dictionary) -> void:
	if m.is_empty() and (it == null or not is_instance_valid(it) or not it._had): return
	if it == null or not is_instance_valid(it) or not it.is_inside_tree():
		if UI.it == null: return
		it = UiPoints.new()
		it.mouse_filter = Control.MOUSE_FILTER_IGNORE
		it.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		UI.it.add_child(it)
		UI.it.move_child(it, 0)
	it._m = m
	it._had = not m.is_empty()
	it.queue_redraw()

var _m := {}

func _dot(cam: Camera3D, w: Vector3, r: float, c: Color) -> void:
	if cam.is_position_behind(w): return
	var at := cam.unproject_position(w)
	draw_circle(at, r + 1.6, Color(INK, INK.a * c.a), true, -1.0, true)
	draw_circle(at, r, c, true, -1.0, true)

func _draw() -> void:
	if _m.is_empty() or Main.it == null: return
	var cam := Main.it.cam
	for w: Vector3 in _m.theirs:
		if _m.goes == null or w.distance_squared_to(_m.goes) > 0.0004: _dot(cam, w, 2.4, THEIRS)
	for i in _m.mine.size(): if i != _m.now: _dot(cam, _m.mine[i], 3.0, MINE)
	_dot(cam, _m.mine[_m.now], 5.0, NOW)

class_name UiPoints
extends Control
## The point he holds the piece in his hand by (Q, src/points.gd), shown on the piece itself: a fine bright line runs out from it along the edges that meet there and fades, and that corner of it is a little
## lighter (Ghosts.light). The edges it goes to on what stands are drawn fainter. No dots (Robin, 2026-12-29: "highlight the corner somehow instead of those bullets").
## And the cross in the middle of the glass, exactly where his look goes: small while he builds, larger and red when he takes down (F; Robin, the same day: "There needs to be some crosshair for the F destruction").

const INK := Color(0.13, 0.08, 0.05)
const NOW := Color(1.0, 0.90, 0.60)
const THEIRS := Color(0.93, 0.88, 0.76)
const PARTS := 9

static var it: UiPoints

## Every frame he builds: `m` as Points.marks gives them; cross: 0 none, 1 he builds, 2 he takes down, 3 and there is something under it.
static func show_marks(m: Dictionary, cross := 0) -> void:
	if it == null or not is_instance_valid(it) or not it.is_inside_tree():
		if UI.it == null or m.is_empty() and cross == 0: return
		it = UiPoints.new()
		it.mouse_filter = Control.MOUSE_FILTER_IGNORE
		it.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		UI.it.add_child(it)
		UI.it.move_child(it, 0)
	if m.is_empty() and it._m.is_empty() and cross == it._cross: return
	it._m = m
	it._cross = cross
	it.queue_redraw()

var _cross := 0
var _m := {}

## A line along an edge from a point of the world, so many metres, fading toward its end.
func _edge(cam: Camera3D, from: Vector3, way: Vector3, w: float, c: Color) -> void:
	var L := PackedVector2Array()
	var C := PackedColorArray()
	var D := PackedColorArray()
	for i in PARTS + 1:
		var q := from + way * (Points.LONG * i / PARTS)
		if cam.is_position_behind(q): return
		L.append(cam.unproject_position(q))
		var a := 1.0 - smoothstep(0.45, 1.0, float(i) / PARTS)
		C.append(Color(c, c.a * a))
		D.append(Color(INK, c.a * a * 0.72))
	if L[0].distance_to(L[PARTS]) < 1.0: return
	draw_polyline_colors(L, D, w + 3.0, true)
	draw_polyline_colors(L, C, w, true)

const RED := Color(1.0, 0.50, 0.34)

## Four short strokes about an open middle, each pointed toward it as if cut with a knife.
func _aim() -> void:
	var c := size / 2.0
	var tear := _cross > 1
	var gap := 6.5 if tear else 4.5
	var long := 11.0 if tear else 6.0
	var wide := 2.3 if tear else 1.5
	var tone := (RED if tear else THEIRS)
	tone.a = 1.0 if _cross == 3 else 0.8 if tear else 0.72
	for i in 4:
		var d := Vector2.UP.rotated(i * PI / 2.0)
		var n := d.orthogonal()
		for q: Array in [[1.5, Color(INK, tone.a * 0.8)], [0.0, tone]]:
			var g: float = q[0]
			draw_colored_polygon(PackedVector2Array([c + d * (gap - g * 1.6), c + d * (gap + long * 0.6) + n * (wide + g), c + d * (gap + long + g), c + d * (gap + long * 0.6) - n * (wide + g)]), q[1])

func _draw() -> void:
	if _cross and Main.it: _aim()
	if _m.is_empty() or Main.it == null: return
	var cam := Main.it.cam
	var far: float = cam.global_position.distance_to(_m.at)
	var one := size.y / (2.0 * tan(deg_to_rad(cam.fov) / 2.0)) / maxf(far, 0.5)      # a metre there on the glass
	var w := clampf(one * 0.021, 2.2, 6.0)
	for q: Array in _m.theirs: _edge(cam, q[0], q[1] * 0.8, w * 0.7, Color(THEIRS, 0.55))
	for q: Array in _m.edges: _edge(cam, q[0], q[1], w, NOW)

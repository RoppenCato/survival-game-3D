class_name UiPurpose
extends Control
## What a bag hung on is for (Robin, 2026-12-29): the small board a press on its head in the second bag, or on its peg, opens. Seven kinds with their signs, as many ticked as he likes, or anything;
## what he ticks counts at once, for what he picks up from then on and for the next sorting (src/satchels.gd).

const WIDE := 236.0
const ROW := 33.0
const PAD := 15.0

var peg := -1
var _over := -1

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	z_index = 5
	size = Vector2(WIDE, PAD * 2.0 + ROW * (rows().size()) + 9.0)
	mouse_exited.connect(func():
		_over = -1
		queue_redraw())

## [the kind ("" anything, "off" taken off), its words]
static func rows() -> Array:
	var o := [["", "Anything"]]
	for k: String in Satchels.KINDS: o.append([k, Satchels.KINDS[k][0]])
	return o + [["off", "Take it off"]]

## Opened by what was pressed (by, on the same screen): over a peg, or beside it where there is no room; left of a head (aside), so that the heads of the other bags are free for the next press.
func about(k: int, by: Rect2, aside := false) -> void:
	if visible and peg == k: return shut()
	peg = k
	visible = true
	_over = -1
	var glass := (get_parent() as Control).size
	position = Vector2(clampf(by.position.x, 8.0, glass.x - size.x - 8.0), by.position.y - size.y - 6.0)
	if aside: position = Vector2(maxf(8.0, by.position.x - size.x - 10.0), clampf(by.position.y - 30.0, 8.0, glass.y - size.y - 8.0))
	elif position.y < 8.0: position = Vector2(by.position.x - size.x - 6.0 if by.position.x > size.x + 14.0 else by.end.x + 6.0, clampf(by.end.y - size.y, 8.0, glass.y - size.y - 8.0))
	Snd.say("tap", 0.5)
	queue_redraw()

func shut() -> void:
	visible = false
	peg = -1

func _row(i: int) -> Rect2:
	return Rect2(PAD - 5.0, PAD + i * ROW + (4.5 if i else 0.0) + (4.5 if i == rows().size() - 1 else 0.0), WIDE - 2.0 * PAD + 10.0, ROW)

func at(p: Vector2) -> int:
	for i in rows().size(): if _row(i).has_point(p): return i
	return -1

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		_over = at(e.position)
		queue_redraw()
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var i := at(e.position)
		if i < 0: return
		var k: String = rows()[i][0]
		if k == "off":
			var p := peg
			shut()
			Satchels.off(p)
		else:
			Satchels.mean(peg, k)
			Snd.say("tap", 0.5)
		queue_redraw()

func _draw() -> void:
	if peg < 0 or Play.S.bags[peg] == null: return
	UiLook.box_on(get_canvas_item(), Rect2(Vector2.ZERO, size), "wood", "board", true)
	var l := Satchels.meant(peg)
	var R := rows()
	for i in R.size():
		var r := _row(i)
		var k: String = R[i][0]
		var on: bool = l.is_empty() if k == "" else k in l
		if i == _over: UiLook.nine(self, "row_over", r)
		if i in [1, R.size() - 1]: draw_line(r.position + Vector2(4, -2.2), Vector2(r.end.x - 4.0, r.position.y - 2.2), Color(1.0, 0.88, 0.66, 0.2), 1.0)
		var y := r.get_center().y
		if k in Satchels.KINDS: UiLook.put(self, "for_" + k, Vector2(r.position.x + 18.0, y), 1.12, 0.0, Color.WHITE if on or i == _over else Color(1, 1, 1, 0.66))
		UiLook.write(self, R[i][1], Vector2(r.position.x + 37.0, y + 6.0), 19, UiLook.BRIGHT if on else UiLook.CREAM if i == _over else UiLook.DIM, UiLook.medium)
		if on: draw_polyline(PackedVector2Array([Vector2(r.end.x - 21.0, y), Vector2(r.end.x - 16.5, y + 5.0), Vector2(r.end.x - 7.0, y - 7.0)]), UiLook.GOLD, 2.6, true)

class_name UiTip
extends Control
## The small card by the pointer: what a thing is and does. Whoever wants one says so each frame the pointer is over it (show_for).

var _what: Variant = null
var _asked := false
var _t := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 20
	visible = false

## what: {name, sub, lines: [[text, colour]], c: cost}; key: tells whether it is still the same thing.
func show_for(what: Dictionary) -> void:
	_asked = true
	if _what == null or _what != what:
		if _what == null: _t = 0.0
		_what = what
		queue_redraw()

func hide_now() -> void:
	_what = null
	visible = false

func tick(dt: float) -> void:
	if not _asked:
		if visible: hide_now()
		_what = null
		return
	_asked = false
	_t += dt
	visible = _t > 0.10
	var s := _size()
	var m := get_parent_control().get_local_mouse_position()
	var room := get_parent_control().size
	position = Vector2(minf(m.x + 20.0, room.x - s.x - 8.0), clampf(m.y + 18.0, 8.0, room.y - s.y - 8.0))
	if m.x + 20.0 + s.x > room.x - 8.0: position.x = m.x - s.x - 14.0

const PAD := 14.0

func _size() -> Vector2:
	if _what == null: return Vector2.ZERO
	var w := UiLook.wide(_what.name, 22, UiLook.bold)
	var h := 32.0
	if _what.get("sub"):
		w = maxf(w, UiLook.wide(_what.sub, 17, UiLook.italic))
		h += 21.0
	for l in _what.get("lines", []):
		w = maxf(w, UiLook.wide(l[0], 18))
		h += 23.0
	return Vector2(w + PAD * 2.0, h + PAD + 2.0)

func _draw() -> void:
	if _what == null: return
	var r := Rect2(Vector2.ZERO, _size())
	UiLook.box_on(get_canvas_item(), r, "vellum", "card", true)
	var y := 32.0
	UiLook.write(self, _what.name, Vector2(PAD, y), 22, UiLook.INK, UiLook.bold)
	if _what.get("sub"):
		y += 21.0
		UiLook.write(self, _what.sub, Vector2(PAD, y), 17, UiLook.SOFT, UiLook.italic)
	for l in _what.get("lines", []):
		y += 23.0
		UiLook.write(self, l[0], Vector2(PAD, y), 18, l[1] if l.size() > 1 else UiLook.INK, UiLook.medium)

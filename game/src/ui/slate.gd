class_name UiSlate
extends Control
## A piece of the glass that something else draws on: paint(self) is called whenever it is to be drawn anew.

var paint: Callable

static func on(where: Node, how: Callable, r := Rect2()) -> UiSlate:
	var s := UiSlate.new()
	s.paint = how
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	where.add_child(s)
	if r.size == Vector2.ZERO: s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	else:
		s.position = r.position
		s.size = r.size
	return s

func _draw() -> void:
	paint.call(self)

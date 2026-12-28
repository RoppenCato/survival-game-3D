class_name UiRow
extends Button
## A line of a list with a picture before its words: a real button (its text is its name), red lozenge if it is new.

var it := ""                ## an item's picture
var fresh := false
var faint := false          ## he cannot have it now
var count := ""

static func make(where: Node, words: String, picture := "", kind := "Row") -> UiRow:
	var r := UiRow.new()
	r.text = words
	r.it = picture
	r.theme_type_variation = kind
	r.toggle_mode = true
	r.focus_mode = Control.FOCUS_NONE
	r.alignment = HORIZONTAL_ALIGNMENT_LEFT
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.clip_text = true
	where.add_child(r)
	return r

func set_faint(on: bool) -> void:
	faint = on
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		if on: add_theme_color_override(c, Color(UiLook.DIM, 0.78))
		else: remove_theme_color_override(c)
	queue_redraw()

func _draw() -> void:
	if it: UiLook.draw_icon(self, it, Vector2(25, size.y / 2.0), 33.0, Color(1, 1, 1, 0.5) if faint else Color.WHITE)
	if fresh: UiLook.put(self, "new", Vector2(size.x - 14.0, size.y / 2.0), 0.95)
	if count: UiLook.write(self, count, Vector2(size.x - 10.0, size.y / 2.0 + 6.0), 17, UiLook.DIM, UiLook.medium, 1.0)

class_name UiFold
extends Button
## The heading of a part of a list that is folded open or shut by a press. Its text is its name; how many lie under it stands at the right while it is shut.

var open := true
var count := 0
var fresh := false           ## something new lies under it
var ink := false             ## it stands on vellum

static func make(where: Node, words: String, is_open: bool, n: int, pressed_: Callable, on_vellum := false) -> UiFold:
	var f := UiFold.new()
	f.text = words
	f.open = is_open
	f.count = n
	f.ink = on_vellum
	f.focus_mode = Control.FOCUS_NONE
	f.alignment = HORIZONTAL_ALIGNMENT_LEFT
	f.clip_text = true
	f.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for s: String in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		var b := StyleBoxEmpty.new()
		b.content_margin_left = 25.0
		b.content_margin_right = 34.0
		b.content_margin_top = 5.0
		b.content_margin_bottom = 5.0
		f.add_theme_stylebox_override(s, b)
	f.add_theme_font_override("font", UiLook.bold)
	f.add_theme_font_size_override("font_size", 21 if on_vellum else 17)
	for c: String in ["font_color", "font_pressed_color"]: f.add_theme_color_override(c, UiLook.INK if on_vellum else UiLook.OCHRE)
	for c: String in ["font_hover_color", "font_hover_pressed_color"]: f.add_theme_color_override(c, UiLook.RUBRIC if on_vellum else UiLook.BRIGHT)
	if pressed_.is_valid(): f.pressed.connect(func() -> void:
		Snd.say("tap", 0.5)
		pressed_.call())
	else: f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	where.add_child(f)
	return f

func _draw() -> void:
	var m := Vector2(12.0, size.y / 2.0 + 1.0)
	var own: Color = get_theme_color("font_hover_color" if is_hovered() else "font_color")
	var p := PackedVector2Array([m + Vector2(-5.5, -3), m + Vector2(5.5, -3), m + Vector2(0, 4.5)]) if open else PackedVector2Array([m + Vector2(-3, -5.5), m + Vector2(4.5, 0), m + Vector2(-3, 5.5)])
	draw_colored_polygon(p, own)
	var at := 25.0 + UiLook.wide(text, get_theme_font_size("font_size"), UiLook.bold) + 10.0
	var end := size.x - (34.0 if count and not open else 8.0)
	if end - at > 12.0: draw_line(Vector2(at, m.y + 1.0), Vector2(end, m.y + 1.0), Color(own, 0.30), 1.1, true)
	if count and not open: UiLook.write(self, str(count), Vector2(size.x - 9.0, m.y + 5.0), 17, Color(own, 0.85), UiLook.medium, 1.0)
	if fresh and not open: UiLook.put(self, "new", Vector2(at - 1.0, m.y), 0.8)

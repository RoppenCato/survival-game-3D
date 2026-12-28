class_name UiTick
extends Button
## A small carved box with its words beside it: pressed, there is a cut across it.

var ink := false             ## it stands on vellum

static func make(where: Node, words: String, now: Callable, choose: Callable) -> UiTick:
	var t := UiTick.new()
	t.text = words
	t.toggle_mode = true
	t.focus_mode = Control.FOCUS_NONE
	t.alignment = HORIZONTAL_ALIGNMENT_LEFT
	for s: String in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		var b := StyleBoxEmpty.new()
		b.content_margin_left = 33.0
		t.add_theme_stylebox_override(s, b)
	t.add_theme_font_override("font", UiLook.medium)
	t.add_theme_font_size_override("font_size", 18)
	t.set_meta("now", now)
	t.toggled.connect(func(on: bool) -> void:
		Snd.say("tap", 0.5)
		choose.call(on))
	where.add_child(t)
	return t

func show_now() -> void: set_pressed_no_signal(get_meta("now").call())

func _draw() -> void:
	var r := Rect2(4.0, size.y / 2.0 - 10.0, 20.0, 20.0)
	draw_rect(r, Color("150d08"))
	draw_rect(r.grow(-0.5), UiLook.GOLD if is_hovered() else Color("a07a3e"), false, 1.4)
	draw_line(r.position + Vector2(2, 2.5), Vector2(r.end.x - 2.0, r.position.y + 2.5), Color(0, 0, 0, 0.6), 2.0)
	if button_pressed:
		for q: Array in [[Color("1d120b"), 6.0], [UiLook.GOLD, 3.0]]:
			draw_polyline(PackedVector2Array([r.position + Vector2(4, 10), r.position + Vector2(8.5, 15), r.position + Vector2(18, 1.5)]), q[0], q[1], true)

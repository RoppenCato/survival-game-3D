class_name UiReportMark
extends UiSlate
## High on the glass, over everything: that he is being recorded, how loud he is, and afterwards what was heard (src/report.gd). Nothing at all otherwise.

var _was := false

func _init() -> void:
	paint = _paint
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func step() -> void:
	var on: bool = not Report.now.is_empty() or not Report.told.is_empty()
	if on or _was: queue_redraw()
	_was = on

func _paint(c: Control) -> void:
	if Report.now:
		var q: Dictionary = Report.now
		var deaf: bool = q.t > 3.0 and q.loud < Report.DEAF
		var x := "%d:%02d" % [int(q.t) / 60, int(q.t) % 60]
		var more := "It hears nothing. Esc, Reports: choose another microphone" if deaf else "N ends it"
		var w := 92.0 + UiLook.wide(more, 19, UiLook.italic)
		var r := Rect2((c.size.x - w - 28.0) / 2.0, 14.0, w + 28.0, 38.0)
		_slip(c, r, 1.0)
		var at := r.position + Vector2(24.0, 19.0)
		var k := clampf(sqrt(Report.level) * 1.25, 0.0, 1.0)      # as the ear takes it
		c.draw_circle(at, 6.0 + 9.0 * k, Color(0.86, 0.23, 0.16, 0.30), true, -1.0, true)
		c.draw_circle(at, 6.0, Color(0.90, 0.26, 0.18), true, -1.0, true)
		UiLook.write(c, x, at + Vector2(20.0, 6.5), 19, UiLook.BRIGHT, UiLook.medium)
		UiLook.write(c, more, at + Vector2(66.0, 6.5), 19, UiLook.SHORT if deaf else UiLook.DIM, UiLook.italic)
	elif Report.told:
		var a := clampf(float(Report.told.t) * 2.0, 0.0, 1.0)
		var f := UiLook.italic
		var wide := minf(680.0, UiLook.wide(Report.told.x, 19, f))
		var h := f.get_multiline_string_size(Report.told.x, HORIZONTAL_ALIGNMENT_CENTER, wide + 2.0, 19).y
		var r := Rect2((c.size.x - wide - 40.0) / 2.0, 14.0, wide + 40.0, h + 16.0)
		_slip(c, r, a)
		c.draw_multiline_string(f, r.position + Vector2(19.0, 8.0 + f.get_ascent(19)), Report.told.x, HORIZONTAL_ALIGNMENT_CENTER, wide + 2.0, 19, -1, Color(UiLook.CREAM, a))

func _slip(c: Control, r: Rect2, a: float) -> void:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(UiLook.EDGE, 0.80 * a)
	s.set_corner_radius_all(9)
	s.border_color = Color(UiLook.OCHRE, 0.35 * a)
	s.set_border_width_all(1)
	c.draw_style_box(s, r)

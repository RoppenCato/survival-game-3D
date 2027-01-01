class_name UiTile
extends Button
## A picture with its name under it, in the book's lists: a face, a place, a beast, a fish; or a category of the achievements, or a line of them, with its medal. A real button: its text is its name.

const NAME := 25.0            ## how high the name stands under the picture

var kind := ""                ## people, places, beasts, fish, feats, cats
var id := ""
var page := ""                ## the page it opens
var fresh := false
var _map: TextureRect
var _over: UiSlate

static func make(where: Node, kind_: String, id_: String, words: String, size_: Vector2) -> UiTile:
	var t := UiTile.new()
	t.kind = kind_
	t.id = id_
	t.text = words
	t.toggle_mode = true
	t.focus_mode = Control.FOCUS_NONE
	t.clip_text = true
	t.custom_minimum_size = size_
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for s: String in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		var b := StyleBoxEmpty.new()
		b.content_margin_top = size_.y - NAME if not kind_ in ["feats", "cats"] else 0.0
		t.add_theme_stylebox_override(s, b)
	var none := kind_ in ["feats", "cats"]      # there the name is drawn with the rest
	t.add_theme_font_override("font", UiLook.medium)
	var big := 17
	while big > 12 and UiLook.wide(words, big, UiLook.medium) > size_.x + 2.0: big -= 1
	t.add_theme_font_size_override("font_size", big)
	for c: String in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		t.add_theme_color_override(c, Color.TRANSPARENT if none else UiLook.INK if c == "font_color" else UiLook.RUBRIC)
	where.add_child(t)
	if kind_ == "places": t._map = UiPlates.map(t, t._field())
	t._over = UiSlate.on(t, t._frame)
	t._over.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for s: Signal in [t.mouse_entered, t.mouse_exited, t.toggled]: s.connect(func(_a: Variant = null) -> void: t.anew())
	return t

func anew() -> void:
	if _map: UiPlates.lay(_map, id)
	queue_redraw()
	_over.queue_redraw()

func _field() -> Rect2: return Rect2(5, 5, custom_minimum_size.x - 10.0, custom_minimum_size.y - NAME - 9.0)

func _draw() -> void:
	var r := _field()
	if kind == "feats": return _line()
	if kind == "cats": return _category()
	var lit := Color(1.06, 1.06, 1.04) if is_hovered() else Color.WHITE
	if kind == "people":
		UiPlates.face(self, UiPlates.of("res://ui/portrait/%s.png" % id), r, 1.0 if id in UiPlates.WHOLE else 0.68, lit)
		return
	UiLook.tile_on(get_canvas_item(), "vellum", r, Color(0.93, 0.91, 0.85))
	if kind in ["beasts", "fish"]:
		var t := UiPlates.of("res://ui/%s/%s.png" % ["fish" if kind == "fish" else "beast", id])
		if t:
			var p := UiPlates.part(t, r.size)
			draw_texture_rect_region(t, r, p.grow_individual(-p.size.x * 0.15, -p.size.y * 0.15, -p.size.x * 0.15, -p.size.y * 0.15) if kind == "fish" else p, lit)      # so small, he is looked at from nearer

func _frame(c: Control) -> void:
	if kind in ["feats", "cats"]: return
	UiLook.nine(c, "tile_on" if button_pressed else "tile", _field().grow(5.0))
	if fresh: UiLook.put(c, "new", Vector2(size.x - 9.0, 9.0), 0.95)

func _under() -> void:
	if button_pressed or is_hovered(): draw_style_box(get_theme_stylebox("pressed" if button_pressed else "hover", "RowInk"), Rect2(Vector2.ZERO, size))

## An achievement's line: the medal, its name and what it asks, and how far it has come while it is under way. Pale until it is begun.
func _line() -> void:
	var q := Feats.one(id)
	var won := Feats.won(id)
	var begun := Feats.begun(id)
	_under()
	UiFeat.medal(self, id, Vector2(30.0, size.y / 2.0), 0.37, 1.0 if begun else 0.62)
	var x := 62.0
	var right := size.x - 12.0
	if begun and not won:
		UiLook.write(self, "%d of %d" % [Feats.have(id), Feats.need(id)], Vector2(right, 22.0), 17, UiLook.SOFT, UiLook.bold, 1.0)
		UiFeat.bar(self, Rect2(right - 82.0, 32.0, 82.0, 8.0), float(Feats.have(id)) / Feats.need(id))
	UiLook.write(self, q.name, Vector2(x, 22.0), 20, UiLook.RUBRIC if button_pressed or is_hovered() else UiLook.INK if begun else UiLook.SOFT, UiLook.bold)
	UiLook.write(self, q.ask, Vector2(x, 42.0), 17, UiLook.SOFT, UiLook.italic)
	if fresh: UiLook.put(self, "new", Vector2(x + UiLook.wide(q.name, 20, UiLook.bold) + 14.0, 16.0), 0.95)

## A category: its sign, its name, and how many of it are done.
func _category() -> void:
	var L := Feats.of(id)
	var won := L.filter(func(q: Dictionary) -> bool: return Feats.won(q.id)).size()
	_under()
	var mid := size.x / 2.0
	var g: Dictionary = Feats.groups().filter(func(q: Dictionary) -> bool: return q.id == id)[0]
	UiLook.put(self, "medal" if won == L.size() else "medal_wait", Vector2(mid, 34.0), 0.46)
	UiFeat.sign_on(self, g.icon, Vector2(mid, 34.0), 34.0)
	UiLook.write(self, g.short, Vector2(mid, 79.0), 18, UiLook.RUBRIC if button_pressed or is_hovered() else UiLook.INK, UiLook.bold, 0.5)
	UiLook.write(self, "%d of %d" % [won, L.size()], Vector2(mid, 97.0), 16, UiLook.SOFT, UiLook.italic, 0.5)
	if fresh: UiLook.put(self, "new", Vector2(size.x - 14.0, 12.0), 0.95)

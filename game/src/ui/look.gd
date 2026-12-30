class_name UiLook
extends RefCounted
## What everything on the glass is made of: the letters (Alegreya), the colours, the pictures of tools/ui/art.js and the ways they are laid down.
## All sizes are units of the interface: the picture is 900 of them high, whatever the window (UI.start). The pictures hold two points a unit.

const GOLD := Color("ead08a")
const OCHRE := Color("d9a845")
const CREAM := Color("f0e3c4")
const BRIGHT := Color("f8ecce")
const DIM := Color("bda784")
const INK := Color("3b2a1f")
const SOFT := Color("6d543c")
const RUBRIC := Color("9e3326")
const SHORT := Color("e86a52")
const EDGE := Color("1d120b")
const WELL := Color("150d08")

static var font: Font
static var medium: Font
static var bold: Font
static var italic: Font
static var bold_italic: Font
static var theme: Theme
static var _spec := {}
static var _pics := {}
static var _small := {}
static var _icons := {}
static var _shade: GradientTexture2D

static func start() -> void:
	if theme: return
	_spec = JSON.parse_string(FileAccess.get_file_as_string("res://ui/art/pieces.json"))
	_spec.merge(JSON.parse_string(FileAccess.get_file_as_string("res://ui/art/carved.json")))      # tools/ui/carve.py
	_spec.merge(JSON.parse_string(FileAccess.get_file_as_string("res://ui/art/runes.json")))       # tools/ui/runeart.py
	_spec.merge(JSON.parse_string(FileAccess.get_file_as_string("res://ui/art/chart.json")))       # tools/ui/chart.js
	_spec.merge(JSON.parse_string(FileAccess.get_file_as_string("res://ui/art/book.json")))        # tools/ui/bookart.py
	_spec.merge(JSON.parse_string(FileAccess.get_file_as_string("res://ui/art/asks.json")))        # tools/ui/asks.py
	var up := FontFile.new()
	up.data = FileAccess.get_file_as_bytes(Data.DIR + "alegreya-latin.woff2")
	var slant := FontFile.new()
	slant.data = FileAccess.get_file_as_bytes(Data.DIR + "alegreya-italic-latin.woff2")
	font = _weight(up, 480)
	medium = _weight(up, 600)
	bold = _weight(up, 760)
	italic = _weight(slant, 480)
	bold_italic = _weight(slant, 660)
	var g := Gradient.new()
	g.set_color(0, Color(1.0, 0.90, 0.72, 0.10))
	g.set_color(1, Color(0, 0, 0, 0.24))
	g.add_point(0.45, Color(0, 0, 0, 0.0))
	_shade = GradientTexture2D.new()
	_shade.gradient = g
	_shade.width = 4
	_shade.height = 128
	_shade.fill_to = Vector2(0, 1)
	_make_theme()

static func _weight(f: FontFile, w: int) -> FontVariation:
	var v := FontVariation.new()
	v.base_font = f
	v.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): w}
	return v

# ---- the pictures ----

static func pic(name: String) -> Texture2D:
	var t = _pics.get(name)
	if t == null:
		t = load("res://ui/art/%s.png" % name)
		var s: Dictionary = _spec[name]
		RenderingServer.texture_set_size_override(t.get_rid(), int(s.w), int(s.h))
		_pics[name] = t
	return t

static func spec(name: String) -> Dictionary: return _spec[name]

static func measure(name: String) -> Vector2:
	return Vector2(_spec[name].w, _spec[name].h)

## A picture as a texture that counts its size in units, for the places where Godot lays it down itself.
static func small(name: String) -> ImageTexture:
	if _small.has(name): return _small[name]
	var p := (load("res://ui/art/%s.png" % name) as Texture2D).get_image()
	p.generate_mipmaps()      # drawn small they would crawl
	var t := ImageTexture.create_from_image(p)
	t.set_size_override(Vector2i(measure(name)))
	_small[name] = t
	return t

## The picture of a thing he carries (game/ui/icon); a thing without one of its own shows what its data names, or wood.
static func icon(it: String) -> Texture2D: return _of("icon", it)
static func lit(it: String) -> Texture2D: return _of("icon_lit", it)

static func _of(kind: String, it: String) -> Texture2D:
	it = Goods.icon(it)
	var t = _icons.get(kind + it)
	if t: return t
	for k in [it, Play.ITEM.get(it, {}).get("icon", ""), Play.ITEM.get(it, {}).get("model", ""), "wood"]:      # one without a picture yet has that of the shape that stands in for it
		var path := "res://ui/%s/%s.png" % [kind, k]
		if not k or not ResourceLoader.exists(path): continue
		_icons[kind + it] = load(path)
		break
	return _icons[kind + it]

# ---- laying them down, from any _draw ----

static func lay(c: CanvasItem, name: String, r: Rect2, tint := Color.WHITE) -> void:
	RenderingServer.canvas_item_add_texture_rect(c.get_canvas_item(), r, pic(name).get_rid(), false, tint)

## A picture about its middle, turned and drawn larger or smaller.
static func put(c: CanvasItem, name: String, at: Vector2, k := 1.0, turn := 0.0, tint := Color.WHITE) -> void:
	var s := measure(name)
	if turn == 0.0:
		lay(c, name, Rect2(at - s * k / 2.0, s * k), tint)
		return
	c.draw_set_transform(at, turn, Vector2(k, k))
	lay(c, name, Rect2(-s / 2.0, s), tint)
	c.draw_set_transform(Vector2.ZERO)

## A thing's picture on dark oak (on vellum: picture(c, icon(it), ...)). The two sets are made by tools/ui/lit.py.
static func draw_icon(c: CanvasItem, it: String, at: Vector2, w: float, tint := Color.WHITE) -> void:
	picture(c, lit(it), at, w, tint)

## Any picture about its middle, w across at its longest.
static func picture(c: CanvasItem, t: Texture2D, at: Vector2, w: float, tint := Color.WHITE) -> void:
	var s := t.get_size()
	s *= w / maxf(s.x, s.y)
	c.draw_texture_rect(t, Rect2(at - s / 2.0, s), false, tint)

## A frame in nine pieces: its corners keep their size.
static func nine(c: CanvasItem, name: String, r: Rect2, tint := Color.WHITE) -> void:
	nine_on(c.get_canvas_item(), name, r, tint)

static func nine_on(item: RID, name: String, r: Rect2, tint := Color.WHITE, how := RenderingServer.NINE_PATCH_STRETCH) -> void:
	var s: Dictionary = _spec[name]
	var m = s.slice
	var a: Array = m if m is Array else [m, m, m, m]
	RenderingServer.canvas_item_add_nine_patch(item, r, Rect2(0, 0, s.w, s.h), pic(name).get_rid(), Vector2(a[0], a[1]), Vector2(a[2], a[3]), how, how, true, tint)

## The same with its sides laid again and again instead of drawn out: what has a measure of its own, stitches and plaits.
static func sewn(c: CanvasItem, name: String, r: Rect2, tint := Color.WHITE) -> void:
	nine_on(c.get_canvas_item(), name, r, tint, RenderingServer.NINE_PATCH_TILE_FIT)

static func tile_on(item: RID, name: String, r: Rect2, tint := Color.WHITE) -> void:
	RenderingServer.canvas_item_add_texture_rect(item, r, pic(name).get_rid(), true, tint)

static func shade_on(item: RID, r: Rect2, tint := Color.WHITE) -> void:
	RenderingServer.canvas_item_add_texture_rect(item, r, _shade.get_rid(), false, tint)

## An oak board with its frame, and its shadow under it.
static func board(c: CanvasItem, r: Rect2) -> void:
	box_on(c.get_canvas_item(), r, "wood", "board", true)

static func box_on(item: RID, r: Rect2, tile: String, frame: String, shadow: bool, tint := Color.WHITE) -> void:
	if shadow: nine_on(item, "shadow", r.grow(22.0), Color(1, 1, 1, tint.a))
	if tile: tile_on(item, tile, r, tint)
	if tile == "wood": shade_on(item, r, Color(1, 1, 1, tint.a))
	if frame: nine_on(item, frame, r, Color(1, 1, 1, tint.a))

# ---- letters ----

static func wide(s: String, size: int, f: Font = null) -> float:
	return (f if f else font).get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x

## One line of letters. align: 0 from the left, 0.5 about the middle, 1 to the right of the point. edge: a dark rim so that it reads over anything.
static func write(c: CanvasItem, s: String, at: Vector2, size: int, colour := CREAM, f: Font = null, align := 0.0, edge := 0.0, rim := EDGE) -> void:
	if f == null: f = font
	if align > 0.0: at.x -= wide(s, size, f) * align
	if edge > 0.0: c.draw_string_outline(f, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, int(edge * 2.0), Color(rim, rim.a * colour.a))
	c.draw_string(f, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, colour)

## Words broken into lines no wider than w, and as even as they come: never one word left alone on the last.
static func evenly(s: String, w: float, size: int, f: Font = null) -> Array:
	if s == "": return []
	if f == null: f = font
	var l: Array = UiMini._broken(s, w, size, f)
	if l.size() < 2: return l
	var most := l.size()
	var k := wide(s, size, f) / most
	while k < w:
		var o: Array = UiMini._broken(s, k, size, f)
		if o.size() <= most: return o
		k += 6.0
	return l

## Letters set apart, as on the map; gives how wide they are. soft: only their dark rim, that faint.
static func spaced(c: CanvasItem, s: String, at: Vector2, size: int, gap: float, colour: Color, f: Font = null, edge := 0.0, rim := EDGE, soft := -1.0) -> float:
	if f == null: f = bold
	var w := spaced_width(s, size, gap, f)
	var x := at.x - w / 2.0
	for pass_ in [0] if soft >= 0.0 else [0, 1] if edge > 0.0 else [1]:
		x = at.x - w / 2.0
		for ch in s:
			if pass_ == 0: c.draw_string_outline(f, Vector2(x, at.y), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size, int(edge * 2.0), Color(rim, soft if soft >= 0.0 else rim.a * colour.a))
			else: c.draw_string(f, Vector2(x, at.y), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size, colour)
			x += wide(ch, size, f) + gap
	return w

static func spaced_width(s: String, size: int, gap: float, f: Font = null) -> float:
	var w := -gap
	for ch in s: w += wide(ch, size, f if f else bold) + gap
	return w

## A key of the keyboard, or a button of the mouse, with its middle at the point; gives how wide it is.
static func key(c: CanvasItem, k: String, at: Vector2, a := 1.0, measure_only := false) -> float:
	var mouse: String = {"Left mouse": "mouse_left", "Right mouse": "mouse_right", "Wheel": "mouse_wheel"}.get(k, "")
	if mouse:
		if not measure_only: put(c, mouse, at, 0.9, 0.0, Color(1, 1, 1, a))
		return 24.0
	var w := maxf(27.0, wide(k, 16, bold) + 15.0)
	if not measure_only:
		nine(c, "key", Rect2(at.x - w / 2.0, at.y - 14.0, w, 28.0), Color(1, 1, 1, a))
		write(c, k, at + Vector2(0, 4.2), 16, Color(INK, a), bold, 0.5)
	return w

static func first_up(s: String) -> String:
	return s.substr(0, 1).to_upper() + s.substr(1)

# ---- the theme for everything Godot lays out itself ----

static func box(tile: String, frame: String, pad := Vector4(16, 12, 16, 12), shadow := false, tint := Color.WHITE) -> UiBox:
	var b := UiBox.new()
	b.tile = tile
	b.frame = frame
	b.shadow = shadow
	b.tint = tint
	b.content_margin_left = pad.x
	b.content_margin_top = pad.y
	b.content_margin_right = pad.z
	b.content_margin_bottom = pad.w
	return b

static func _make_theme() -> void:
	var t := Theme.new()
	theme = t
	t.default_font = font
	t.default_font_size = 19
	t.set_color("font_color", "Label", CREAM)
	# a button of oak
	_button(t, "Button", "button", "button_over", "button_down", "button_off", Vector4(20, 9, 20, 10))
	# one of several: a chip, red when it is the one in force
	t.set_type_variation("Chip", "Button")
	_button(t, "Chip", "chip", "chip_over", "chip_on", "chip", Vector4(15, 6, 15, 7))
	t.set_font_size("font_size", "Chip", 18)
	t.set_font("font", "Chip", medium)
	t.set_type_variation("Bare", "Button")
	for s in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]: t.set_stylebox(s, "Bare", StyleBoxEmpty.new())
	# a line of a list, on oak and on vellum
	for q in [["Row", "row_over", "row_on", CREAM, BRIGHT, 47.0, 4.0], ["RowInk", "row_ink", "row_ink", INK, RUBRIC, 12.0, 6.0]]:
		t.set_type_variation(q[0], "Button")
		var none := StyleBoxEmpty.new()
		none.content_margin_left = q[5]
		none.content_margin_right = 26.0
		none.content_margin_top = q[6]
		none.content_margin_bottom = q[6] + 1.0
		var pad := Vector4(q[5], q[6], 26, q[6] + 1.0)
		t.set_stylebox("normal", q[0], none)
		t.set_stylebox("disabled", q[0], none)
		t.set_stylebox("focus", q[0], StyleBoxEmpty.new())
		t.set_stylebox("hover", q[0], box("", q[1], pad))
		for s in ["pressed", "hover_pressed"]: t.set_stylebox(s, q[0], box("", q[2], pad))
		t.set_font("font", q[0], medium)
		t.set_font_size("font_size", q[0], 20)
		t.set_color("font_color", q[0], q[3])
		t.set_color("font_hover_color", q[0], q[4])
		t.set_color("font_pressed_color", q[0], q[4])
		t.set_color("font_hover_pressed_color", q[0], q[4])
	t.set_type_variation("Group", "Label")
	t.set_color("font_color", "Group", OCHRE)
	t.set_font("font", "Group", bold)
	t.set_font_size("font_size", "Group", 16)
	t.set_stylebox("panel", "PanelContainer", box("wood", "board", Vector4(26, 24, 26, 24), true))
	t.set_type_variation("Vellum", "PanelContainer")
	t.set_stylebox("panel", "Vellum", box("vellum", "card", Vector4(20, 16, 20, 16)))
	t.set_type_variation("Well", "PanelContainer")
	t.set_stylebox("panel", "Well", box("", "well", Vector4(10, 10, 10, 10)))
	# letters on vellum, and headings
	t.set_type_variation("Ink", "Label")
	t.set_color("font_color", "Ink", INK)
	t.set_type_variation("Head", "Label")
	t.set_color("font_color", "Head", GOLD)
	t.set_font("font", "Head", bold)
	t.set_font_size("font_size", "Head", 23)
	t.set_type_variation("Small", "Label")
	t.set_color("font_color", "Small", DIM)
	t.set_font("font", "Small", italic)
	t.set_font_size("font_size", "Small", 17)
	# a line to write a name on
	t.set_stylebox("normal", "LineEdit", box("", "field", Vector4(12, 5, 12, 6)))
	t.set_stylebox("focus", "LineEdit", StyleBoxEmpty.new())
	t.set_color("font_color", "LineEdit", INK)
	t.set_color("font_selected_color", "LineEdit", INK)
	t.set_color("caret_color", "LineEdit", RUBRIC)
	t.set_color("font_placeholder_color", "LineEdit", Color(SOFT, 0.6))
	t.set_color("selection_color", "LineEdit", Color(OCHRE, 0.45))
	t.set_font("font", "LineEdit", medium)
	t.set_font_size("font_size", "LineEdit", 26)
	# sliders and scroll bars
	var groove := box("", "groove", Vector4(0, 7, 0, 7))
	t.set_stylebox("slider", "HSlider", groove)
	t.set_stylebox("grabber_area", "HSlider", box("", "groove", Vector4(0, 7, 0, 7), false))
	t.set_stylebox("grabber_area_highlight", "HSlider", box("", "groove", Vector4(0, 7, 0, 7), false))
	for s in ["grabber", "grabber_highlight", "grabber_disabled"]: t.set_icon(s, "HSlider", small("knob"))
	t.set_stylebox("scroll", "VScrollBar", box("", "groove", Vector4(5, 4, 5, 4)))
	for s in ["grabber", "grabber_highlight", "grabber_pressed"]: t.set_stylebox(s, "VScrollBar", box("", "grip", Vector4(5, 12, 5, 12)))
	for s in ["increment", "decrement", "increment_highlight", "decrement_highlight", "increment_pressed", "decrement_pressed"]: t.set_icon(s, "VScrollBar", ImageTexture.new())
	t.set_stylebox("panel", "ScrollContainer", StyleBoxEmpty.new())

static func _button(t: Theme, kind: String, normal: String, over: String, down: String, off: String, pad: Vector4) -> void:
	t.set_stylebox("normal", kind, box("", normal, pad))
	t.set_stylebox("hover", kind, box("", over, pad))
	t.set_stylebox("pressed", kind, box("", down, pad))
	t.set_stylebox("hover_pressed", kind, box("", down, pad))
	t.set_stylebox("disabled", kind, box("", off, pad))
	t.set_stylebox("focus", kind, StyleBoxEmpty.new())
	t.set_font("font", kind, bold)
	t.set_font_size("font_size", kind, 20)
	t.set_color("font_color", kind, CREAM)
	for c in ["font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]: t.set_color(c, kind, BRIGHT)
	t.set_color("font_disabled_color", kind, Color(DIM, 0.55))

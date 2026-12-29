class_name UiRuneFlap
extends UiFlap
## The flap "Runes" of the Tab screen (Robin, 2026-12-29: "it should be the same kind of interface as Gear and Craft"; "you activate them there in the menu"). At the left the runes he has under their
## headings, combat, utility and gathering; the box at the end of a line puts one on or off with a click. On the card the one he looks at: its sign, what it does, the keys for it, how often. Under the
## card the three that are active, and the button. The frame is ui/flap.gd's. In the arena the same leaf stands on a board of its own (ui/rune_try.gd) with every rune there is.

const RED := Color("a8261c")
const CUT := Color(0.10, 0.075, 0.055)
const SHEET := Rect2(296, 28, 316, 384)      ## the card, shorter than Craft's: the three stand under it
const SEATS := Rect2(296, 422, 316, 78)

static var chosen := ""

var scroll: ScrollContainer
var list: VBoxContainer
var button: Button
var _face: UiSlate
var _seats: Array[Button] = []
var _rows := {}               ## id: UiRow
var _sig := ""
var _over := ""               ## the rune whose stone among the three the pointer is on
var _pop := {}                ## id: 1 as it is put on, dying away
var _full := 0.0              ## three were active and he wanted a fourth: the three show it a moment

static func there() -> bool: return not Runes.known().is_empty()

func build() -> void:
	card = false
	scroll = ScrollContainer.new()
	scroll.position = ROWS.position
	scroll.size = ROWS.size
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	list = VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 1)
	scroll.add_child(list)
	_face = UiSlate.on(self, _paint, Rect2(SHEET.position, SHEET.size + Vector2(0, SEATS.size.y + 10.0)))
	for i in Runes.MOST:
		var b := UiPanel.button(self, "", _press_seat.bind(i), "Bare")
		b.name = "active_%d" % (i + 1)
		b.position = _seat(i) - Vector2(33, 37)
		b.size = Vector2(66, 74)
		b.mouse_entered.connect(_face.queue_redraw)
		b.mouse_exited.connect(_face.queue_redraw)
		_seats.append(b)
	button = UiPanel.button(self, "", func() -> void: turn(chosen))
	button.name = "PutOn"
	button.position = FOOT.position
	button.size = FOOT.size
	button.add_theme_font_size_override("font_size", 24)

static func _seat(i: int) -> Vector2: return Vector2(SEATS.get_center().x + (i - (Runes.MOST - 1) / 2.0) * 84.0, SEATS.get_center().y)

func enter() -> void:
	# what is new comes before what he looked at last
	for id: String in Runes.known(): if _new(id): chosen = id
	refresh()

func leave() -> void: _full = 0.0

static func _new(id: String) -> bool: return not Arena.here and not Play.S.seen.has("b_rune." + id)

func refresh() -> void:
	var l := Runes.known()
	var sig := str(l)
	if sig != _sig:
		_sig = sig
		_fill(l)
	if not chosen in l: chosen = Play.S.rune_on[0] if Play.S.rune_on else l[0] if l else ""
	if chosen: Play.S.seen["b_rune." + chosen] = 1
	for id: String in _rows:
		var row: UiRow = _rows[id]
		row.set_pressed_no_signal(id == chosen)
		row.fresh = false
		row.queue_redraw()
	button.visible = chosen != ""
	button.text = "Put away" if Runes.on(chosen) else "Use this rune"
	_face.queue_redraw()

func _fill(l: Array) -> void:
	for c in list.get_children():
		list.remove_child(c)
		c.queue_free()
	_rows = {}
	for kind: String in Runes.KINDS:
		var of := l.filter(func(id: String) -> bool: return Runes.DEF[id].kind == kind)
		if of.is_empty(): continue
		if list.get_child_count(): UiPanel.gap(list, 0, 7)
		UiFold.make(list, Runes.KINDS[kind], true, 0, Callable())
		for id: String in of:
			var row := UiRow.make(list, Runes.called(id).trim_prefix("The "))
			row.name = "rune_" + id
			row.pressed.connect(choose.bind(id))
			row.draw.connect(_paint_row.bind(row, id))
			var box := UiPanel.button(row, "", turn.bind(id), "Bare")      # its box: on or off at once
			box.name = "box"
			box.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
			box.offset_left = -38.0
			box.draw.connect(_paint_box.bind(box, id))
			_rows[id] = row

func choose(id: String) -> void:
	if chosen != id: Snd.say("tap", 0.45)
	chosen = id
	refresh()

## Put on or off, by the box, the button or a press on one of the three.
func turn(id: String) -> void:
	chosen = id
	if Runes.on(id):
		Runes.put_off(id)
		Snd.say(Fight._either("rune_board", "stone"), 0.4, 0.85)
	elif Runes.put_on(id):
		_pop[id] = 1.0
		Snd.say(Fight._either("rune_board", "stone"), 0.7)
	else:
		_full = 1.0
		UI.note("Three at a time. Put one away first")
	if Arena.here: Arena.O.runes.on = Play.S.rune_on.duplicate()
	else: Play.save()
	refresh()

func _press_seat(i: int) -> void:
	if i >= Play.S.rune_on.size(): return
	var id: String = Play.S.rune_on[i]
	if chosen == id: turn(id)
	else: choose(id)

func step(dt: float) -> void:
	for id: String in _pop.keys():
		_pop[id] = maxf(0.0, _pop[id] - dt * 4.0)
		if _pop[id] <= 0.0: _pop.erase(id)
		_face.queue_redraw()
	if _full > 0.0:
		_full = maxf(0.0, _full - dt * 1.6)
		_face.queue_redraw()

## Up and down go through the list, Enter puts on or off.
func key(c: int) -> bool:
	var l := Runes.known()
	match c:
		KEY_UP, KEY_DOWN:
			choose(l[posmod(l.find(chosen) + (1 if c == KEY_DOWN else -1), l.size())])
			scroll.ensure_control_visible(_rows[chosen])
		KEY_ENTER, KEY_KP_ENTER: turn(chosen)
		_: return false
	return true

# ---- drawn ----

## A rune's stone about its middle, h high: its sign cut in it, red where it is active. The bar of six and the arena's board draw theirs with this too.
static func stone(c: CanvasItem, id: String, at: Vector2, h: float, red := 1.0, a := 1.0, light := 1.0) -> void:
	var k := h / 92.0
	UiLook.put(c, "stone_%d" % (1 + maxi(0, Runes.DEF.keys().find(id)) % 3), at, k, 0.0, Color(light, light, light, a))
	var t := Runes.sign(id)
	if t == null: return
	var s := h * 0.56 / 252.0
	var r := Rect2(at - Vector2(116, 152) * s + Vector2(0, h * 0.005), Vector2(232, 304) * s)
	c.draw_texture_rect(t, Rect2(r.position + Vector2(1.1, 1.3) * k, r.size), false, Color(1, 0.98, 0.9, 0.30 * a))
	c.draw_texture_rect(t, r, false, Color(CUT.lerp(RED, red), lerpf(0.80, 1.0, red) * a))

func _paint_row(row: UiRow, id: String) -> void:
	var on := Runes.on(id)
	stone(row, id, Vector2(25, row.size.y / 2.0), 36.0, 1.0 if on else 0.0, 1.0, 1.0 if on else 0.82)
	if _new(id): UiLook.put(row, "new", Vector2(row.size.x - 44.0, row.size.y / 2.0), 0.95)

func _paint_box(b: Button, id: String) -> void:
	var r := Rect2(b.size / 2.0 - Vector2(9, 9), Vector2(18, 18))
	var on := Runes.on(id)
	b.draw_rect(r, Color("150d08"))
	b.draw_rect(r.grow(-0.5), UiLook.GOLD if b.is_hovered() or on else Color("a07a3e", 1.0 if Play.S.rune_on.size() < Runes.MOST else 0.45), false, 1.4)
	if on: for q: Array in [[Color("1d120b"), 5.6], [UiLook.GOLD, 2.8]]: b.draw_polyline(PackedVector2Array([r.position + Vector2(3.6, 9), r.position + Vector2(7.6, 13.5), r.position + Vector2(16.2, 1.4)]), q[0], q[1], true)

func _paint(c: Control) -> void:
	var w := SHEET.size.x
	UiLook.box_on(c.get_canvas_item(), Rect2(Vector2.ZERO, SHEET.size), "vellum", "card", false)
	_paint_three(c)
	if chosen == "": return
	var D: Dictionary = Runes.DEF[chosen]
	var mid := w / 2.0
	var on := Runes.on(chosen)
	stone(c, chosen, Vector2(mid, 66.0), 98.0 * (1.0 + 0.12 * float(_pop.get(chosen, 0.0))), 1.0 if on else 0.0)
	UiLook.write(c, Runes.called(chosen), Vector2(mid, 142.0), 27, UiLook.INK, UiLook.bold, 0.5)
	var y := 155.0
	c.draw_line(Vector2(mid - 90, y), Vector2(mid - 9, y), Color(UiLook.INK, 0.45), 1.0, true)
	c.draw_line(Vector2(mid + 9, y), Vector2(mid + 90, y), Color(UiLook.INK, 0.45), 1.0, true)
	c.draw_colored_polygon([Vector2(mid, y - 5), Vector2(mid + 5, y), Vector2(mid, y + 5), Vector2(mid - 5, y)], UiLook.RUBRIC)
	y += 9.0
	for s: String in UiLook.evenly(D.x, w - 48.0, 20, UiLook.medium):
		y += 24.0
		UiLook.write(c, s, Vector2(mid, y - 3.0), 20, UiLook.INK, UiLook.medium, 0.5)
	if D.has("wait"):
		y += 25.0
		var every := "Every %d seconds" % int(D.wait)
		var half := UiLook.wide(every, 18, UiLook.bold) / 2.0
		clock(c, Vector2(mid - half - 6.0, y - 9.0), 8.0)
		UiLook.write(c, every, Vector2(mid + 9.0, y - 3.0), 18, UiLook.RUBRIC, UiLook.bold, 0.5)
	if D.has("but"):
		y += 22.0
		UiLook.write(c, D.but, Vector2(mid, y - 3.0), 17, UiLook.SOFT, UiLook.italic, 0.5)
	if D.has("key"):
		y += 31.0
		_keys(c, D.key, Vector2(mid, y))
		y += 10.0
	# what folk tell of it, at the foot, where there is room for it
	var told := UiLook.evenly(Runes.tale(chosen), w - 44.0, 16, UiLook.italic) if Runes.tale(chosen) else []
	var foot := SHEET.size.y - 20.0 - 20.0 * (told.size() - 1)
	if foot - 18.0 > y: for i in told.size(): UiLook.write(c, told[i], Vector2(mid, foot + 20.0 * i), 16, UiLook.SOFT, UiLook.italic, 0.5)

## The three that are active, in the oak under the card.
func _paint_three(c: Control) -> void:
	var o := SHEET.position
	for i in Runes.MOST:
		var at := _seat(i) - o
		var r := Rect2(at - Vector2(33, 37), Vector2(66, 74))
		var id: String = Play.S.rune_on[i] if i < Play.S.rune_on.size() else ""
		var hot: bool = id != "" and (_seats[i].is_hovered() or id == chosen)
		UiLook.nine(c, "slot_over" if hot else "slot", r)
		if _full > 0.0: c.draw_rect(r.grow(-2.0), Color(UiLook.GOLD, 0.75 * _full), false, 3.0)
		if id: stone(c, id, at, 60.0 * (1.0 + 0.3 * float(_pop.get(id, 0.0))))

## A small clock's face: it takes a while until it can again.
static func clock(c: CanvasItem, at: Vector2, r: float) -> void:
	c.draw_arc(at, r, 0.0, TAU, 28, UiLook.RUBRIC, 1.8, true)
	c.draw_line(at, at + Vector2(0, -r * 0.62), UiLook.RUBRIC, 1.8, true)
	c.draw_line(at, at + Vector2(r * 0.5, 0.0), UiLook.RUBRIC, 1.8, true)

static func _keys(c: Control, how: Array, mid: Vector2) -> void:
	var held: bool = how[-1] == "held"
	var l := how.slice(0, -1) if held else how
	var w := (UiLook.wide("held", 18, UiLook.italic) + 8.0 if held else 0.0) - 6.0
	for k: String in l: w += UiLook.key(c, k, Vector2.ZERO, 1.0, true) + 6.0
	var x := mid.x - w / 2.0
	for k: String in l:
		var q := UiLook.key(c, k, Vector2.ZERO, 1.0, true)
		UiLook.key(c, k, Vector2(x + q / 2.0, mid.y))
		x += q + 6.0
	if held: UiLook.write(c, "held", Vector2(x + 2.0, mid.y + 6.0), 18, UiLook.SOFT, UiLook.italic)

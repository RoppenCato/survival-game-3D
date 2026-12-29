class_name UiReports
extends VBoxContainer
## The page "Reports" among the settings: which microphone hears him, and what he has told of so far (src/report.gd). What is mended says so, and he says whether it is.

const SAYS := {"new": "Not read yet", "read": "On the list", "mended": "Mended: look again", "asked": "A question for you", "good": "Good now", "again": "Not right yet"}
const HUE := {"new": UiLook.DIM, "read": UiLook.OCHRE, "mended": Color("a9c46c"), "asked": UiLook.SHORT, "good": UiLook.DIM, "again": UiLook.OCHRE}

static var pages: Array = []

var _mics: Control
var _bar: UiSlate
var _list: VBoxContainer
var _try: Button

func _ready() -> void:
	add_theme_constant_override("separation", 10)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	add_child(h)
	var k := UiSlate.new()
	k.mouse_filter = Control.MOUSE_FILTER_IGNORE
	k.custom_minimum_size = Vector2(0, 30)
	k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	k.paint = func(c: Control):
		UiLook.key(c, "N", Vector2(16.0, 15.0))
		UiLook.write(c, "and tell what you see. N again when you have said it.", Vector2(40.0, 21.0), 19, UiLook.CREAM)
	h.add_child(k)
	_mics = VBoxContainer.new()
	add_child(_mics)
	var t := HBoxContainer.new()
	t.add_theme_constant_override("separation", 14)
	add_child(t)
	_try = UiPanel.button(t, "Try the microphone", func(): Report.try_it(), "Chip")
	_bar = UiSlate.new()
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.custom_minimum_size = Vector2(420, 30)
	_bar.paint = _draw_bar
	t.add_child(_bar)
	var well := PanelContainer.new()
	well.theme_type_variation = "Well"
	well.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(well)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	well.add_child(sc)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 12)
	sc.add_child(_list)
	visibility_changed.connect(func(): if is_visible_in_tree(): fill())

func _enter_tree() -> void: pages.append(self)
func _exit_tree() -> void: pages.erase(self)

static func anew() -> void:
	for p: UiReports in pages: if p.is_visible_in_tree(): p.fill()

static func step(_dt: float) -> void:
	for p: UiReports in pages: if p.is_visible_in_tree() and Report.trying > -1.0: p._bar.queue_redraw()

func _draw_bar(c: Control) -> void:
	var on := Report.trying > 0.0
	var r := Rect2(0, 9, 220, 12)
	c.draw_rect(r, Color(0, 0, 0, 0.45))
	var k := clampf(sqrt(Report.level) * 1.25, 0.0, 1.0) if on else 0.0
	c.draw_rect(Rect2(r.position, Vector2(r.size.x * k, r.size.y)), Color("a9c46c") if k > 0.12 else UiLook.OCHRE)
	c.draw_rect(r, Color(UiLook.OCHRE, 0.4), false, 1.0)
	UiLook.write(c, "Say something: the bar should move." if on else "", Vector2(234.0, 21.0), 18, UiLook.DIM, UiLook.italic)

func fill() -> void:
	for q: Node in _mics.get_children() + _list.get_children(): q.queue_free()
	var of := []
	for m: String in Report.mics(): of.append([m, "The one Windows has chosen" if m == "Default" else m if m.length() < 44 else m.left(42) + "…"])
	if of.size() < 2: UiPanel.label(_mics, "Windows knows of no microphone just now.")
	else: UiPanel.chips(_mics, of, func(): return UI.choices.mic if UI.choices.mic in Report.mics() else "Default", func(x: String):
		Report.choose(x)
		Report.try_it())
	var L := Report.all()
	if L.is_empty():
		UiPanel.label(_list, "Nothing told yet.", "Small")
		return
	for q: Dictionary in L.slice(0, 60): _one(q)

func _one(q: Dictionary) -> void:
	var d: Dictionary = q.d
	var state: String = d.get("state", "new")
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	_list.add_child(v)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	v.add_child(top)
	var a := UiPanel.label(top, SAYS.get(state, state), "Small", 18)
	a.add_theme_color_override("font_color", HUE.get(state, UiLook.DIM))
	var b := UiPanel.label(top, "  ".join([str(d.get("when", "")).left(16), str(d.get("isle", ""))]), "Small", 17)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if state in ["mended", "asked"]:
		_chip(top, "It is good", func(): _say(q.at, "good"))
		_chip(top, "Not yet", func(): _say(q.at, "again"))
	_chip(top, "Throw away", func():
		Report.throw_away(q.at)
		fill())
	var words: Variant = d.get("words")
	_text(v, "Being written out…" if words == null else words if words else "No words in it, only pictures.", UiLook.CREAM)
	if d.get("answer", ""): _text(v, "Angus: " + str(d.answer), UiLook.GOLD)

func _chip(where: Node, words: String, does: Callable) -> void:
	var b := UiPanel.button(where, words, does, "Chip")
	b.add_theme_font_size_override("font_size", 16)

func _text(where: Node, words: String, hue: Color) -> void:
	var l := UiPanel.label(where, words, "", 18)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color", hue)

func _say(at: String, state: String) -> void:
	Report.mark(at, state)
	fill()

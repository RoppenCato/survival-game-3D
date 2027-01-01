class_name UiSettings
extends Control
## The board of the Escape menu, on the start screen as well: at the left what whoever opens it puts there (`left`), at the right what he may set, in five leaves. Everything stands open as chips and sliders and takes hold at once.

const BOARD := Vector2(1250, 716)      ## tools/ui/carve.py, menu
const KEYS := [
	[["Going", [["W A S D", "run"], ["Shift", "sprint"], ["Space", "jump"], ["Q", "dodge"], ["C", "sneak"], ["X", "walk"], ["Wheel", "nearer and farther"]]],
	["In the bag", [["Right mouse", "use, eat, put on"], ["Shift + Left mouse", "over at once"], ["Ctrl + Left mouse", "take half"], ["1 to 6", "to that place in the bar"], ["Q", "sort"], ["Z   V", "into a chest, out of it"], ["Left mouse", "a bag's rim: what it is for"], ["Mouse beside it", "look round"]]]],
	[["Hands", [["E", "use, take, talk"], ["Left mouse", "strike, held: a heavy blow"], ["Right mouse", "guard, or draw the bow"], ["Right mouse + Left mouse", "kick, push, or throw"], ["1 to 6", "what you hold"], ["R", "weapon drawn or away"], ["T", "torch"], ["V", "other arrows"], ["G", "orders to your fellows"]]],
	["Boards", [["Tab", "yourself, craft, bags"], ["B", "build"], ["M", "map"], ["L", "book"], ["H", "a hint for the quest"], ["N", "a report: talk, N ends it"], ["Esc", "menu"]]]],
	[["Building", [["Left mouse", "lay it, held: a row by the arrows"], ["Right mouse", "all the pieces"], ["1 to 6", "one of your six pieces"], ["V", "the same as that one"], ["Wheel", "its next kind, or turn it"], ["Alt + Wheel", "turn it"], ["Ctrl + Wheel", "higher, lower"], ["Shift + Wheel", "a wall's depth, or a size"], ["Ctrl + Shift + Wheel", "a wall's size"], ["Q", "hold it by its next point"], ["Shift + Q", "by the one before"], ["R", "let it find its own place"], ["X", "lay it freely"],
		["F", "take down"], ["G", "move what stands"], ["Del", "take away that one"], ["Z", "undo"], ["B", "done"]]]],
]

var left: VBoxContainer
var who := ""                    ## his name, and what stands under it
var under := ""
var _show: UiSlate
var _right: Control
var _tabs: HBoxContainer
var _pages := {}
var _now := "Sound"
var _near: Control               ## the chips of the minimap's nearness: its keys may have moved it since
var _before: Control             ## what he chose out of the list of songs that is gone
var _mine: Control

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = BOARD
	_show = UiSlate.on(self, _paint)
	left = VBoxContainer.new()
	left.add_theme_constant_override("separation", 10)
	left.position = Vector2(34, 262)
	left.size = Vector2(200, 0)
	add_child(left)
	_right = Control.new()
	_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_right.position = Vector2(300, 36)
	_right.size = BOARD - Vector2(300 + 36, 36 + 34)
	add_child(_right)
	_tabs = HBoxContainer.new()
	_tabs.add_theme_constant_override("separation", 8)
	_right.add_child(_tabs)
	for q in ["Sound", "Picture", "Interface", "Minimap", "Mouse and keys", "Reports"]:
		var b := UiPanel.button(_tabs, q, show_page.bind(q), "Chip")
		b.toggle_mode = true
		b.custom_minimum_size = Vector2(128.0, 44.0)
		b.add_theme_font_size_override("font_size", 21)
	_pages["Sound"] = _sound()
	_pages["Picture"] = _picture()
	_pages["Interface"] = _glass()
	_pages["Minimap"] = _minimap()
	_pages["Mouse and keys"] = _keys()
	_pages["Reports"] = UiReports.new()
	for q in _pages:
		_right.add_child(_pages[q])
		_pages[q].position = Vector2(0, 62)
		_pages[q].size = _right.size - Vector2(0, 62)
	show_page(_now)

## In the middle of the glass, so much lower; smaller where there is no room for it.
func stand(glass: Vector2, lower := 0.0) -> void:
	var k := minf(1.0, minf((glass.x - 24.0) / BOARD.x, (glass.y - 24.0 - lower) / BOARD.y))
	scale = Vector2.ONE * k
	position = ((glass - BOARD * k) / 2.0 + Vector2(0, lower / 2.0)).round()

func _paint(c: Control) -> void:
	var r := Rect2(Vector2.ZERO, BOARD)
	UiLook.nine(c, "shadow", r.grow(22.0))
	UiLook.lay(c, "menu", r)
	var at := Vector2(134, 112)
	for i in 4: c.draw_circle(at + Vector2(0, 3), 63.0 - i * 1.4, Color(0, 0, 0, 0.12), true, -1.0, true)
	UiLook.picture(c, UiLook.icon("paint_" + str(Play.S.get("paint", "whirl"))), at, 118.0)
	if who: UiLook.write(c, who, Vector2(134, 210), 27, UiLook.GOLD, UiLook.bold, 0.5, 1.6)
	if under: UiLook.write(c, under, Vector2(134, 235), 19, UiLook.CREAM, UiLook.italic, 0.5, 1.4)

func show_page(q: String) -> void:
	_now = q
	for k in _pages: _pages[k].visible = k == q
	for b in _tabs.get_children(): b.set_pressed_no_signal(b.text == q)

func come() -> void:
	_before.visible = _chose()
	for q: Control in [_mine, _near]: q.get_meta("show").call()
	for q in get_tree().get_nodes_in_group("ui_value"):
		if is_ancestor_of(q): q.value = q.get_meta("read").call()
	_show.queue_redraw()

func done() -> void:
	Snd.hear("")
	Snd.save_settings()
	UI.save_settings()

## A group of rows on a dark ground, with its name over them; gap: between the rows, less where a page has many.
func _group(where: Node, words: String, gap := 12) -> VBoxContainer:
	var w := PanelContainer.new()
	w.theme_type_variation = "Well"
	where.add_child(w)
	var m := MarginContainer.new()
	for q: Array in [["left", 14], ["right", 10], ["top", 6], ["bottom", 10]]: m.add_theme_constant_override("margin_" + q[0], q[1])
	w.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", gap)
	m.add_child(v)
	UiPanel.label(v, words, "Group", 18)
	return v

func _page() -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	return v

func _line(where: Node, words: String, wide := 200.0) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	where.add_child(h)
	var l := UiPanel.label(h, words)
	l.custom_minimum_size.x = wide
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return h

## says: what stands beside it, out of the value.
func _slider(where: Node, words: String, from: float, to: float, read: Callable, write: Callable, says: Callable, wide := 200.0, long := 380.0) -> HBoxContainer:
	var h := _line(where, words, wide)
	var s := HSlider.new()
	s.min_value = from
	s.max_value = to
	s.step = (to - from) / 100.0
	s.custom_minimum_size = Vector2(long, 28)
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.focus_mode = Control.FOCUS_NONE
	s.scrollable = false
	s.set_meta("read", read)
	s.add_to_group("ui_value")
	h.add_child(s)
	s.value = read.call()
	var l := UiPanel.label(h, says.call(s.value))
	l.custom_minimum_size.x = 56.0
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.value_changed.connect(func(x: float) -> void:
		if absf(x - float(read.call())) > s.step * 0.51: write.call(x)
		l.text = says.call(x))
	return h

static func _hundred(x: float) -> String: return str(roundi(x * 100.0))

# ---- sound ----

func _sound() -> Control:
	var v := _page()
	var g := _group(v, "How loud")
	for q in [["Effects", "effects"], ["Wind, sea and birds", "world"], ["Music", "music"]]:
		_slider(g, q[0], 0.0, 1.0, func(): return Snd.vol[q[1]], func(x): Snd.volume(q[1], x), _hundred)
	# Robin, 2026-12-29: "I like how it is now, but it would be nice to have the option to have music more often, or always also". src/snd.gd goes by it.
	g = _group(v, "Music")
	UiPanel.chips(_line(g, "It comes"), [[0, "Now and then"], [1, "More often"], [2, "Always"]], func(): return UI.choices.music, func(x): UI.choices.music = x)
	# The list of old and new songs and sounds is gone (Robin, the same day). What he had chosen in it is still heard, and here he can let it go; whoever chose nothing never sees this.
	_before = _group(v, "Songs and sounds you chose before").get_parent().get_parent()
	_mine = UiPanel.chips(_line(_before.get_child(0).get_child(0), "Of those"), [[true, "Keep mine"], [false, "Take the game's own"]], _chose, func(x: bool):
		if x: return
		for k: String in Snd.pick.one.keys(): Snd.choose_one(k, "")
		Snd.choose("effects", "new")
		Snd.choose("music", "new"))
	return v

static func _chose() -> bool: return Snd.pick.effects != "new" or Snd.pick.music != "new" or not Snd.pick.one.is_empty()

# ---- the picture ----

func _picture() -> Control:
	var v := _page()
	var C := UI.choices
	var g := _group(v, "The picture", 7)
	UiPanel.chips(_line(g, "Shown"), [[true, "Full screen"], [false, "In a window"]], func(): return C.full, func(x):
		C.full = x
		UI.apply(true))
	UiPanel.chips(_line(g, "Drawn"), [[0, "By itself"], [1, "Finest"], [2, "Quicker"], [3, "Quickest"]], func(): return C.fine, func(x):
		C.fine = x
		Pace.chosen())
	_slider(g, "Field of view", 46.0, 80.0, func(): return C.lens, func(x):
		C.lens = x
		UI.apply(), func(x: float) -> String: return "%d\u00b0" % roundi(x))
	_slider(g, "Nights, dark to light", 0.0, 1.0, func(): return C.nights, func(x): C.nights = x, _hundred)
	return v

# ---- what stands on the glass while he plays: a page of its own since 2026-12-31, when the picture's had more rows than room ----

func _glass() -> Control:
	var v := _page()
	var C := UI.choices
	var g := _group(v, "Letters and boards", 8)
	UiPanel.chips(_line(g, "Size"), [[0.85, "Small"], [1.0, "Medium"], [1.15, "Large"]], func(): return C.size, func(x):
		C.size = x
		UI.fit())
	# Robin, 2026-12-30: "down in the middle left next to the character ... Or maybe it should be in the bottom above the toolbar?", "Keep the old option if i dont like it"
	UiPanel.chips(_line(g, "Health and breath"), [["side", "Beside you"], ["belt", "Over the toolbar"], ["corner", "As before, in the corner"]], func(): return C.bars, func(x):
		C.bars = x
		UI.dirty())
	# Robin, 2026-12-30: "I also want there to be numbers when doing damage, so you can see how much damage you do"
	UiPanel.chips(_line(g, "Damage numbers"), [["dealt", "What you deal"], ["both", "And what you take"], ["none", "None"]], func(): return C.numbers, func(x): C.numbers = x)
	UiPanel.chips(_line(g, "Names over people"), [["one", "Whom you look at"], ["near", "All near you"], ["none", "None"]], func(): return C.names, func(x): C.names = x)
	UiPanel.chips(_line(g, "What people say in passing"), [[true, "Shown"], [false, "Not"]], func(): return C.talks, func(x): C.talks = x)
	UiPanel.chips(_line(g, "Keys while building"), [[true, "Shown under the bar"], [false, "Put away"]], func(): return C.keys, func(x):
		C.keys = x
		UI.dirty())
	UiPanel.chips(_line(g, "Sitting at the water"), [[true, "The eye drifts out a little"], [false, "It stays where it is"]], func(): return C.glides, func(x): C.glides = x)
	UiPanel.chips(_line(g, "The bag"), [["right", "At the right, craft at the left"], ["left", "As before, at the left"]], func(): return C.bags, func(x): C.bags = x)
	return v

# ---- the minimap: a page of its own, for Robin looked for it and did not find it among the picture's rows (2026-12-28) ----

func _minimap() -> Control:
	var page := _page()
	var v := _group(page, "The minimap")
	var C := UI.choices
	UiPanel.chips(_line(v, "As you turn"), [[true, "It turns with you"], [false, "It stands still, north up"]], func(): return C.turning, func(x): C.turning = x)
	_near = UiPanel.chips(_line(v, "It shows"), [[0, "Farthest"], [1, "Far"], [2, "Middle"], [3, "Near"], [4, "Nearest"]], func(): return C.near, func(x): UiMini.set_near(x))
	var h := _line(v, "While you play")
	var keys := UiSlate.new()
	keys.mouse_filter = Control.MOUSE_FILTER_IGNORE
	keys.custom_minimum_size = Vector2(520, 34)
	keys.paint = func(c: Control):
		var x := 0.0
		for q: String in ["+", "-", "or", "Alt", "Wheel"]:
			if q == "or":
				UiLook.write(c, q, Vector2(x + 5.0, 23.0), 19, UiLook.DIM, UiLook.italic)
				x += 32.0
				continue
			var w := UiLook.key(c, q, Vector2.ZERO, 0.0, true)
			UiLook.key(c, q, Vector2(x + w / 2.0, 17.0))
			x += w + 6.0
		UiLook.write(c, "nearer and farther", Vector2(x + 6.0, 23.0), 19, UiLook.CREAM)
	h.add_child(keys)
	return page

# ---- the mouse and the keys ----

func _keys() -> Control:
	var v := _page()
	v.add_theme_constant_override("separation", 10)
	var C := UI.choices
	var g := PanelContainer.new()
	g.theme_type_variation = "Well"
	v.add_child(g)
	var h := _slider(g, "  Mouse speed", 0.3, 2.5, func(): return C.mouse, func(x): C.mouse = x, func(x: float) -> String: return "%.1f" % x, 124.0, 190.0)
	var up := UiPanel.label(h, "Pushed up")
	up.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	UiPanel.chips(h, [[false, "Looks up"], [true, "Looks down"]], func(): return C.invert, func(x): C.invert = x)
	var s := UiSlate.new()
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	s.paint = _paint_keys
	v.add_child(s)
	return v

func _paint_keys(c: Control) -> void:
	var w := (c.size.x - 20.0) / 3.0
	for i in KEYS.size():
		var x := i * (w + 10.0)
		UiLook.nine(c, "well", Rect2(x, 0, w, c.size.y))
		x += 16.0
		var y := 27.0
		for g: Array in KEYS[i]:
			UiLook.write(c, g[0], Vector2(x, y), 18, UiLook.OCHRE, UiLook.bold)
			y += 24.0
			for q: Array in g[1]:
				var at := x
				for k in str(q[0]).split(" + "):
					var kw := UiLook.key(c, k, Vector2.ZERO, 0.0, true) * 0.9
					UiLook.key(c, k, Vector2(at + kw / 2.0, y), 0.9)
					at += kw + 4.0
				UiLook.write(c, q[1], Vector2(maxf(x + 78.0, at + 6.0), y + 6.0), 17, UiLook.CREAM)
				y += 26.6
			y += 13.0

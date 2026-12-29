class_name UiSettings
extends Control
## What he may set, on the Escape menu and the start screen alike: sound and songs, the picture and the mouse, and the keys as they are.
## Everything stands open as chips and sliders and takes hold at once.

const KEYS := [
	["Going", [["W A S D", "run"], ["Shift", "sprint"], ["Space", "jump"], ["Q", "dodge"], ["C", "sneak"], ["X", "walk"], ["Wheel", "nearer and farther"]]],
	["Hands", [["E", "use, take, talk"], ["Left mouse", "strike, held: a heavy blow"], ["Right mouse", "guard, or draw the bow"], ["Right mouse + Left mouse", "kick, push, or throw"], ["1 to 6", "what you hold"], ["R", "weapon drawn or away"], ["T", "torch"], ["V", "other arrows"], ["G", "orders to your fellows"]]],
	["Boards", [["Tab", "yourself, making, bags"], ["B", "build"], ["M", "map"], ["L", "book"], ["H", "a hint for the quest"], ["N", "a report: talk, N ends it"], ["Esc", "menu"]]],
	["Minimap", [["+   -", "nearer and farther"], ["Alt + Wheel", "the same"]]],
	["In the bag", [["Right mouse", "use, eat, put on"], ["Shift + Left mouse", "over at once"], ["Ctrl + Left mouse", "take half"], ["1 to 6", "to that place in the bar"], ["Q", "sort"], ["Z   V", "into a chest, out of it"], ["Mouse beside the boards", "look round"]]],
]
## With the mallet in his hand (builder.gd): a page of their own.
const BUILDS := [
	["A piece", [["Left mouse", "lay it, held: a row"], ["Right mouse", "all the pieces"], ["1 to 6", "one of the six; on the board: put it there"], ["V", "the same as the one you look at"], ["Del", "take away what you look at"], ["Z", "undo"]]],
	["Its place", [["Wheel", "turn, or a wall's next look"], ["Alt + Wheel", "turn a wall"], ["Ctrl + Wheel", "higher, lower"], ["Q", "hold it by its next point"], ["Shift + Q", "by the one before"], ["R", "let it find its own place"], ["X", "without snapping"]]],
]

var _tabs: HBoxContainer
var _pages := {}
var _now := "Sound"
var _list: VBoxContainer
var _filled := false
var _near: Control               ## the chips of the minimap's nearness: its keys may have moved it since

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tabs = HBoxContainer.new()
	_tabs.add_theme_constant_override("separation", 8)
	add_child(_tabs)
	for q in ["Sound", "Picture", "Minimap", "Keys", "Building", "Reports"]:
		var b := UiPanel.button(_tabs, q, show_page.bind(q), "Chip")
		b.toggle_mode = true
		b.custom_minimum_size.x = 108.0
		b.add_theme_font_size_override("font_size", 21)
	_pages["Sound"] = _sound()
	_pages["Picture"] = _picture()
	_pages["Minimap"] = _minimap()
	_pages["Keys"] = _keys(KEYS, 2)
	_pages["Building"] = _keys(BUILDS, 1)
	_pages["Reports"] = UiReports.new()
	for q in _pages: add_child(_pages[q])
	resized.connect(_lay_out)
	show_page(_now)

func _lay_out() -> void:
	for q in _pages:
		_pages[q].position = Vector2(0, 58)
		_pages[q].size = size - Vector2(0, 58)

func show_page(q: String) -> void:
	_now = q
	for k in _pages: _pages[k].visible = k == q
	for b in _tabs.get_children(): b.set_pressed_no_signal(b.text == q)

func come() -> void:
	if not _filled: _fill_sounds()
	_filled = true
	_near.get_meta("show").call()
	for q in get_tree().get_nodes_in_group("ui_value"):
		if is_ancestor_of(q): q.set_value_no_signal(q.get_meta("read").call())

func done() -> void:
	Snd.hear("")
	Snd.save_settings()
	UI.save_settings()

func _line(where: Node, words: String, wide := 190.0) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	where.add_child(h)
	var l := UiPanel.label(h, words)
	l.custom_minimum_size.x = wide
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return h

func _slider(where: Node, words: String, from: float, to: float, read: Callable, write: Callable) -> void:
	var h := _line(where, words)
	var s := HSlider.new()
	s.min_value = from
	s.max_value = to
	s.step = (to - from) / 100.0
	s.custom_minimum_size = Vector2(300, 28)
	s.focus_mode = Control.FOCUS_NONE
	s.scrollable = false
	s.set_meta("read", read)
	s.add_to_group("ui_value")
	h.add_child(s)
	s.set_value_no_signal(read.call())
	s.value_changed.connect(write)

# ---- sound ----

func _sound() -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	for q in [["Effects", "effects"], ["Wind, sea and birds", "world"], ["Music", "music"]]:
		_slider(v, q[0], 0.0, 1.0, func(): return Snd.vol[q[1]], func(x): Snd.volume(q[1], x))
	for q in [["All sounds", "effects", [["new", "New"], ["old", "From the 2D game"]]], ["All songs", "music", [["new", "Comes and goes"], ["whole", "Whole songs"], ["old", "From the 2D game"]]]]:
		UiPanel.chips(_line(v, q[0]), q[2], func(): return Snd.pick[q[1]], func(x):
			Snd.choose(q[1], x)
			_fill_sounds())
	var well := PanelContainer.new()
	well.theme_type_variation = "Well"
	well.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(well)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	well.add_child(sc)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 5)
	sc.add_child(_list)
	return v

## Each song and each sound with its own choice: pressed it is heard at once, pressed again it goes with all the others.
func _fill_sounds() -> void:
	for c in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	var of := Snd.choices()
	var group := ""
	for s in of.songs + of.sounds:
		var song: bool = s.id.begins_with("song:")
		var g: String = "Songs" if song else s.group
		if s.of.is_empty(): continue
		if g != group:
			if group: UiPanel.gap(_list, 0, 6)
			UiPanel.label(_list, "  " + g, "Group")
			group = g
		var whole: String = Snd.pick.music if song else Snd.pick.effects
		var h := _line(_list, "  " + s.name, 236.0)
		var row := HFlowContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_theme_constant_override("h_separation", 6)
		row.add_theme_constant_override("v_separation", 5)
		h.add_child(row)
		var now: Array = [s.now]
		var show := func():
			for b in row.get_children(): b.set_pressed_no_signal(b.get_meta("v") == (now[0] if now[0] else whole))
		for q in s.of:
			var b := UiPanel.button(row, UiLook.first_up(str(q[1])), func():
				now[0] = "" if now[0] == q[0] else q[0]
				Snd.choose_one(s.id, now[0])
				Snd.hear(s.id, q[0])
				show.call(), "Chip")
			b.toggle_mode = true
			b.set_meta("v", q[0])
			b.add_theme_font_size_override("font_size", 16)
		show.call()

# ---- the picture and the mouse ----

func _picture() -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	var C := UI.choices
	_slider(v, "Mouse speed", 0.3, 2.5, func(): return C.mouse, func(x): C.mouse = x)
	UiPanel.chips(_line(v, "The mouse pushed up"), [[false, "Looks up"], [true, "Looks down"]], func(): return C.invert, func(x): C.invert = x)
	_slider(v, "Field of view", 46.0, 80.0, func(): return C.lens, func(x):
		C.lens = x
		UI.apply())
	_slider(v, "Nights, dark to light", 0.0, 1.0, func(): return C.nights, func(x): C.nights = x)
	UiPanel.chips(_line(v, "Picture"), [[true, "Full screen"], [false, "In a window"]], func(): return C.full, func(x):
		C.full = x
		UI.apply(true))
	UiPanel.chips(_line(v, "Drawn"), [[0, "By itself"], [1, "Finest"], [2, "Quicker"], [3, "Quickest"]], func(): return C.fine, func(x):
		C.fine = x
		Pace.chosen())
	UiPanel.chips(_line(v, "The bag"), [["right", "At the right, making at the left"], ["left", "As before, at the left"]], func(): return C.bags, func(x): C.bags = x)
	UiPanel.chips(_line(v, "Letters and boards"), [[0.85, "Small"], [1.0, "Medium"], [1.15, "Large"]], func(): return C.size, func(x):
		C.size = x
		UI.fit())
	return v

# ---- the minimap: a page of its own, for Robin looked for it and did not find it among the picture's rows (2026-12-28) ----

func _minimap() -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	var C := UI.choices
	UiPanel.chips(_line(v, "The minimap"), [[true, "Turns with you"], [false, "Stands still, north up"]], func(): return C.turning, func(x): C.turning = x)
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
	return v

# ---- the keys ----

## A page of keys, in two columns: the second begins with that heading.
func _keys(L: Array, second: int) -> Control:
	var s := UiSlate.new()
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s.paint = func(c: Control):
		var x := 4.0
		var y := 20.0
		for i in L.size():
			if i == second:
				x = c.size.x / 2.0 + 10.0
				y = 20.0
			UiLook.write(c, L[i][0], Vector2(x, y), 18, UiLook.OCHRE, UiLook.bold)
			y += 27.0
			for q in L[i][1]:
				var at := x
				for k in str(q[0]).split(" + "):
					var w := UiLook.key(c, k, Vector2.ZERO, 0.0, true)
					UiLook.key(c, k, Vector2(at + w / 2.0, y), 1.0)
					at += w + 5.0
				UiLook.write(c, q[1], Vector2(maxf(x + 92.0, at + 7.0), y + 6.0), 19, UiLook.CREAM)
				y += 30.5
			y += 11.0
	return s

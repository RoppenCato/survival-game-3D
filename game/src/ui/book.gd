class_name UiBook
extends UiPanel
## L: the book. An oak codex lying open: on the left what there is, on the right the one he looks at. First the quest log (src/ui/log.gd: its list, its page), its hints one at a time by a press;
## then people, places and beasts as he has come to know them, and his runes.

const W := 1176.0
const H := 768.0
const PAGE := Vector2(536, 684)       ## of a leaf
const TABS := [["quests", "Quests"], ["people", "People"], ["places", "Places"], ["beasts", "Beasts"], ["runes", "Runes"]]
const DRAWN := {"quests": "quests", "people": "people", "places": "places", "beasts": "creatures", "runes": "runes"}
const BODY := {"hand": "Hand", "foot": "Foot", "eye": "Eye", "heart": "Heart"}
const THUMB := Vector2(92, 96)
const DOWN := 106.0

var _tab := "quests"
var _on := {"quests": "", "people": "", "places": "", "beasts": "", "runes": ""}
var _thumbs: Array[Button] = []
var _list: VBoxContainer
var _scroll: ScrollContainer
var _hint: Button
var _follow: Button
var _drop: Button
var _sure := false            ## asked once whether he means to give it up
var _show: UiSlate
var _above: UiSlate
var _turning := 0.0
var _ahead := true

func build() -> void:
	dim = 0.36
	for t in TABS:
		var b := button(self, "", _go.bind(t[0]), "Bare")
		b.tooltip_text = ""
		b.set_meta("tab", t[0])
		_thumbs.append(b)
	_show = UiSlate.on(self, _paint)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 3)
	_scroll.add_child(_list)
	_hint = button(self, "A hint", func():
		if Quests.hint(_on.quests): Snd.say("page", 0.5, 1.2)
		refresh())
	_follow = button(self, "Follow on the map", func():
		Quests.follow(_on.quests)
		refresh(), "Chip")
	_drop = button(self, "Give up", _give_up, "Chip")
	_above = UiSlate.on(self, _paint_leaf)
	resized.connect(_lay_out)
	_lay_out()

func enter(_id: Variant) -> void:
	_lay_out()
	_turning = 0.0
	_sure = false
	if _id is String and _on.has(_id): _tab = _id
	_thumbs[4].visible = Runes.list().size() > 0
	if _tab == "runes" and not _thumbs[4].visible: _tab = "quests"
	var follows := Quests.followed()
	if follows and not Quests.open_list().any(func(q): return q.id == _on.quests): _on.quests = follows     # not left lying at one that is done
	_number()
	if follows == "":
		_on.quests = ""      # the last one done, see refresh
		if not _id is String and _tab == "quests": _newest()
	refresh()

## The pages in the order he came upon them: what is new since the book was last opened has the next number.
func _number() -> void:
	var of: Dictionary = Play.S.seen
	var last := 0
	for p in Quests.pages(): last = maxi(last, int(of.get("n_" + p.id, 0)))
	for p in Quests.pages(): if not of.has("n_" + p.id): of["n_" + p.id] = last + 1

## With nothing left to do it opens at the page he came upon last, one he has not read before any other.
func _newest() -> void:
	var best = null
	var most := 0
	for p in Quests.pages():
		var n := int(Play.S.seen["n_" + p.id]) + (0 if Play.S.seen.has("b_" + p.id) else 1000)
		if n >= most:
			most = n
			best = p
	if best == null: return
	_tab = best.tab
	_on[_tab] = best.id

func step(dt: float) -> void:
	if _turning > 0.0:
		_turning = maxf(0.0, _turning - dt / 0.30)
		_above.queue_redraw()

func _corner() -> Vector2: return ((size - Vector2(W, H)) / 2.0).round()
func _left() -> Rect2: return Rect2(_corner() + Vector2(W / 2.0 - PAGE.x, 42), PAGE)
func _right() -> Rect2: return Rect2(_corner() + Vector2(W / 2.0, 42), PAGE)

func _lay_out() -> void:
	if _show == null: return
	var o := _corner()
	for i in _thumbs.size():
		_thumbs[i].position = o + Vector2(W - 14.0, 56.0 + i * DOWN)
		_thumbs[i].size = THUMB
	var l := _left()
	_scroll.position = l.position + Vector2(26, 104)
	_scroll.size = Vector2(PAGE.x - 74.0, PAGE.y - 140.0)
	refresh()

func _go(t: String) -> void:
	if t == _tab: return
	var was := TABS.find_custom(func(q): return q[0] == _tab)
	_ahead = TABS.find_custom(func(q): return q[0] == t) > was
	_tab = t
	_turning = 1.0
	Snd.say("page", 0.8)
	refresh()

# ---- what there is ----

func _entries(tab: String) -> Array:
	if tab == "quests": return Quests.open_list() + Quests.done_list()
	if tab == "runes": return Runes.list()
	return Quests.pages().filter(func(p): return p.tab == tab)

func _entry(tab: String) -> Variant:
	if tab == "runes": return null
	for q in _entries(tab):
		if q.id == _on[tab]: return q
	return null

static func unread(tab: String) -> bool:
	if tab == "quests": return Quests.open_list().any(func(q): return not Play.S.seen.has("b_" + q.id))
	if tab == "runes": return Runes.list().any(func(r): return not Play.S.seen.has("b_rune." + r.n))
	return Quests.pages().any(func(p): return p.tab == tab and not Play.S.seen.has("b_" + p.id))

## A second press means it: what he had done of it is lost.
func _give_up() -> void:
	if not _sure:
		_sure = true
		refresh()
		return
	_sure = false
	if (Quests as Variant).has_method("give_up"): (Quests as Variant).callv("give_up", [_on.quests])
	_on.quests = ""
	refresh()

func _look_at(id: String) -> void:
	_sure = false
	_on[_tab] = id
	Play.S.seen["b_" + id] = 1
	refresh()

func refresh() -> void:
	if _list == null or not visible and _list.get_child_count(): return
	for c in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	var L := [] if _tab == "runes" else _entries(_tab)
	if _tab == "runes":
		for r in Runes.list(): Play.S.seen["b_rune." + r.n] = 1
	if not _entry(_tab): _on[_tab] = "" if L.is_empty() else L[-1].id if _tab == "quests" and Quests.open_list().is_empty() else L[0].id
	if _on[_tab]: Play.S.seen["b_" + _on[_tab]] = 1
	if _tab == "quests":
		for g: Array in UiLog.groups():
			if _list.get_child_count(): gap(_list, 0, 8)
			var f := UiFold.make(_list, g[0], not g[2], g[1].size(), _fold.bind(g[0]), true)
			f.fresh = g[0] != UiLog.DONE and g[1].any(func(id: String) -> bool: return not Play.S.seen.has("b_" + id))
			if not g[2]: for id: String in g[1]: _quest_row(id)
	else:
		for q in L: _row(q)
	var q = _entry(_tab)
	var p: Dictionary = UiLog.page(q.id) if _tab == "quests" and q != null else {}
	var open: bool = not p.is_empty() and not p.done
	_hint.visible = open and q.get("more_hints", false)
	_follow.visible = open
	_drop.visible = open and p.small
	_drop.text = "Give it up for good" if _sure else "Give up"
	_follow.toggle_mode = true
	if open: _follow.set_pressed_no_signal(Quests.followed() == q.id)
	_place_buttons()
	for s in [_show, _above]: s.queue_redraw()

func _fold(h: String) -> void:
	UiLog.fold(h)
	refresh()

## A line of the list by its words, or null: for the tests.
func _find_row(words: String) -> Control:
	for c: Node in _list.get_children(): if c is UiRow and c.text == words: return c
	return null

func _quest_row(id: String) -> void:
	var p := UiLog.page(id)
	var r := UiRow.make(_list, p.title, "", "RowInk")
	r.button_pressed = id == _on.quests
	r.fresh = not p.done and not Play.S.seen.has("b_" + id)
	r.add_theme_font_size_override("font_size", 21)
	for s: String in ["normal", "hover", "pressed", "hover_pressed"]:
		var b: StyleBox = r.get_theme_stylebox(s).duplicate()
		b.content_margin_left = 27.0
		b.content_margin_right = 78.0
		r.add_theme_stylebox_override(s, b)
	if p.done:
		r.add_theme_font_override("font", UiLook.italic)
		r.add_theme_color_override("font_color", UiLook.SOFT)
		r.draw.connect(func(): UiLook.put(r, "seal", Vector2(r.size.x - 22.0, r.size.y / 2.0), 0.72))
	else:
		var far := UiLog.how_far(p)
		if far: r.draw.connect(func(): UiLook.write(r, far, Vector2(r.size.x - 34.0, r.size.y / 2.0 + 6.5), 19, UiLook.RUBRIC if far == "ready" else UiLook.SOFT, UiLook.bold_italic if far == "ready" else UiLook.bold, 1.0))
		if Quests.followed() == id: r.draw.connect(func(): UiLook.put(r, "mark_flag", Vector2(r.size.x - 14.0, r.size.y / 2.0), 0.74))
	r.pressed.connect(func():
		Snd.say("tap", 0.6)
		_look_at(id))

func _row(q: Dictionary) -> void:
	var r := UiRow.make(_list, q.title, "", "RowInk")
	r.button_pressed = q.id == _on[_tab]
	r.fresh = not Play.S.seen.has("b_" + q.id)
	r.add_theme_font_size_override("font_size", 23)
	r.custom_minimum_size.y = 42.0
	r.pressed.connect(func():
		Snd.say("tap", 0.6)
		_look_at(q.id))

# ---- the page on the right ----

func _para(words: String, f: Font, big: int, w: float) -> TextParagraph:
	var p := TextParagraph.new()
	p.width = w
	p.add_string(words, f, big)
	p.line_spacing = 3.0
	return p

func _place_buttons() -> void:
	var r := _right()
	var y := r.end.y - 78.0
	var x := r.position.x + 48.0
	_hint.position = Vector2(x, y)
	_hint.size = Vector2(120, 46)
	if _hint.visible: x += 134.0
	_follow.position = Vector2(x, y + 2.0)
	_follow.size = Vector2(178, 42)
	_drop.size = Vector2(174 if _sure else 100, 42)
	_drop.position = Vector2(r.end.x - 42.0 - _drop.size.x, y + 2.0)

func _face(id: String) -> Texture2D:
	if not id.begins_with("person."): return null
	return UI.face(id.substr(7))

# ---- drawn ----

func _paint(c: Control) -> void:
	var o := _corner()
	var item := c.get_canvas_item()
	var b := Rect2(o, Vector2(W, H))
	# the covers, the ribbon of leather that shuts it
	UiLook.lay(c, "clasp", Rect2(o + Vector2(W - 22.0, H - 158.0), UiLook.measure("clasp")))
	for i in _thumbs.size():
		var t: String = _thumbs[i].get_meta("tab")
		var on := t == _tab
		if not _thumbs[i].visible: continue
		var r := Rect2(o + Vector2(W - 14.0 - (0.0 if on else 16.0), 56.0 + i * DOWN), THUMB)
		UiLook.nine(c, "thumb_on" if on else "thumb", r)
		var m := r.position + Vector2(46.0 if on else 54.0, 34.0)
		var a := 1.0 if on or _thumbs[i].is_hovered() else 0.8
		UiLook.put(c, "tab_" + DRAWN[t], m, 1.15, 0.0, Color(1, 1, 1, a))
		UiLook.write(c, TABS[i][1], m + Vector2(0, 38), 17, Color(UiLook.CREAM, a), UiLook.medium, 0.5, 2.0, Color(0, 0, 0, 0.35))
		if unread(t) and not on: UiLook.put(c, "new", r.position + Vector2(78, 16), 1.0)
	UiLook.shade_on(item, b)
	UiLook.tile_on(item, "wood", b.grow(-3.0))
	UiLook.nine(c, "cover_l", Rect2(o, Vector2(W / 2.0, H)))
	UiLook.nine(c, "cover_r", Rect2(o + Vector2(W / 2.0, 0), Vector2(W / 2.0, H)))
	UiLook.nine(c, "spine", Rect2(o + Vector2(W / 2.0 - 17.0, -7), Vector2(34, H + 14)))
	for q in [[Vector2.ZERO, 0.0], [Vector2(W, 0), PI / 2.0], [Vector2(W, H), PI], [Vector2(0, H), -PI / 2.0]]:
		c.draw_set_transform(o + q[0], q[1])
		UiLook.lay(c, "brass", Rect2(-1, -1, 46, 46))
	c.draw_set_transform(Vector2.ZERO)
	# the leaves
	var l := _left()
	var r := _right()
	UiLook.nine(c, "leaves_l", Rect2(l.position - Vector2(14, 0), l.size + Vector2(14, 12)))
	UiLook.nine(c, "leaves_r", Rect2(r.position, r.size + Vector2(14, 12)))
	UiLook.tile_on(item, "vellum", Rect2(l.position + Vector2(2, 2), Vector2(PAGE.x * 2.0 - 4.0, PAGE.y - 4.0)), Color(1.0, 0.985, 0.95))
	var y := l.position.y
	while y < l.end.y - 2.0:
		var h := minf(42.0, l.end.y - 2.0 - y)
		RenderingServer.canvas_item_add_texture_rect_region(item, Rect2(o.x + W / 2.0 - 60.0, y, 120, h), UiLook.pic("fold").get_rid(), Rect2(0, 0, 120, h))
		y += 42.0
	for e in [l.position.y - 7.0, l.end.y + 4.0]: UiLook.lay(c, "headband", Rect2(o.x + W / 2.0 - 12.5, e, 25, 7))
	_paint_left(c, l)
	_paint_right(c, r)

func _paint_left(c: Control, l: Rect2) -> void:
	var words: String = TABS[TABS.find_custom(func(q): return q[0] == _tab)][1]
	var at := l.position + Vector2(34, 32)
	UiLook.lay(c, "capital", Rect2(at, Vector2(46, 46)))
	UiLook.write(c, words[0], at + Vector2(23, 36), 40, UiLook.RUBRIC, UiLook.bold, 0.5)
	UiLook.write(c, words.substr(1), at + Vector2(54, 36), 32, UiLook.INK, UiLook.bold)
	if _tab != "runes": UiLook.put(c, "page_" + DRAWN[_tab], Vector2(l.end.x - 84.0, l.position.y + 54.0), 1.1)
	c.draw_line(l.position + Vector2(34, 92), Vector2(l.end.x - 44.0, l.position.y + 92.0), Color(UiLook.INK, 0.45), 1.3)
	if _tab == "runes": _paint_runes(c, l)
	elif _entries(_tab).is_empty(): UiLook.write(c, "Nothing yet", l.position + Vector2(38, 134), 21, UiLook.SOFT, UiLook.italic)

func _paint_right(c: Control, r: Rect2) -> void:
	var q = _entry(_tab)
	if q == null: return
	if _tab == "quests":
		UiLog.paint(c, r, q.id)
		return
	var x := r.position.x + 48.0
	var top := r.position.y + 78.0
	var f := _face(q.id)
	if f:      # an inked picture of him, let into the page
		var b := Rect2(x, r.position.y + 40.0, 176, 200)
		UiLook.tile_on(c.get_canvas_item(), "vellum", b, Color(0.84, 0.88, 0.80))
		var s := f.get_size()
		c.draw_texture_rect_region(f, b.grow(-3.0), Rect2(s.x * 0.16, s.y * 0.06, s.x * 0.68, s.x * 0.68 * (b.size.y - 6.0) / (b.size.x - 6.0)))
		c.draw_rect(b, UiLook.INK, false, 2.4)
		c.draw_rect(b.grow(4.0), Color(UiLook.INK, 0.5), false, 1.0)
		top = b.end.y + 58.0
	var big := 38
	while UiLook.wide(q.title, big, UiLook.bold) > PAGE.x - 110.0: big -= 2
	UiLook.write(c, q.title[0], Vector2(x, top), int(big * 1.34), UiLook.RUBRIC, UiLook.bold)
	UiLook.write(c, q.title.substr(1), Vector2(x + UiLook.wide(q.title[0], int(big * 1.34), UiLook.bold) + 1.0, top), big, UiLook.INK, UiLook.bold)
	var y := top + 28.0
	_para(q.text, UiLook.font, 24, PAGE.x - 104.0).draw(c.get_canvas_item(), Vector2(x, y), UiLook.INK)

## His runes, all of them over the two pages: the stone, its name, what it does and where in him it sits. Those that sleep are faint and not red.
func _paint_runes(c: Control, l: Rect2) -> void:
	var all := Runes.list()
	var where := BODY.keys()
	all.sort_custom(func(a, b):
		if (a.slot == "") != (b.slot == ""): return a.slot == ""
		if a.slot != b.slot: return where.find(a.slot) < where.find(b.slot)
		return a.on and not b.on)
	const HIGH := 112.0
	for i in all.size():
		var r: Dictionary = all[i]
		var right := i > 4
		var at := (_right().position + Vector2(48, 44 + (i - 5) * HIGH)) if right else l.position + Vector2(34, 108 + i * HIGH)
		var a := 1.0 if r.on else 0.48
		UiLook.lay(c, "rune_" + _rune(r.n) + ("" if r.on else "_off"), Rect2(at, Vector2(72, 92)), Color(1, 1, 1, a))
		var x := at.x + 90.0
		UiLook.write(c, r.n, Vector2(x, at.y + 26.0), 25, Color(UiLook.INK, a), UiLook.bold)
		if r.slot: UiLook.write(c, BODY[r.slot], Vector2(at.x + PAGE.x - 84.0, at.y + 25.0), 19, Color(UiLook.RUBRIC if r.on else UiLook.SOFT, 1.0 if r.on else 0.7), UiLook.italic, 1.0)
		_para(r.x, UiLook.font, 19, PAGE.x - 180.0).draw(c.get_canvas_item(), Vector2(x, at.y + 35.0), Color(UiLook.INK, a))

static func _rune(name: String) -> String:
	for k in Runes.DEF:
		if Runes.DEF[k].n == name: return k
	return "ar" if name == "Ár" else "strong"

## A leaf going over: it narrows to the back of the book on one side and comes up on the other.
func _paint_leaf(c: Control) -> void:
	if _turning <= 0.0: return
	var u := 1.0 - _turning
	var r := _right()
	var from := u < 0.5
	var w := PAGE.x * cos(u * PI) if from else -PAGE.x * cos(u * PI)
	w = absf(w)
	var on_right := from == _ahead
	var b := Rect2(r.position + Vector2(0 if on_right else -w, 2), Vector2(w, PAGE.y - 4.0))
	var lift := sin(u * PI) * 10.0
	UiLook.tile_on(c.get_canvas_item(), "vellum", b.grow_individual(0, lift, 0, lift), Color(0.95, 0.93, 0.88, 1.0 if u < 0.85 else (1.0 - u) / 0.15))
	c.draw_rect(b.grow_individual(0, lift, 0, lift), Color(UiLook.INK, 0.4 * minf(1.0, _turning * 5.0)), false, 1.2)

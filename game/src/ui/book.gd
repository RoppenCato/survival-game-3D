class_name UiBook
extends UiPanel
## L: the book (Robin, the night of 2026-12-29: "It can look a lot better. Update it."). A codex lying open, its covers of tooled leather like his bag (tools/ui/bookart.py): on the left what there is, on the right the one he
## looks at. First the quest log (src/ui/log.gd: its list, its page), its hints one at a time by a press; then people, places, beasts and fish as he has come to know them, each with its picture (src/pages.gd, src/ui/lore.gd),
## and his achievements (src/feats.gd). The runes are in his bag. Its pictures are read on another thread the first time (src/ui/plates.gd).

const W := 1176.0
const H := 768.0
const PAGE := Vector2(536, 684)       ## of a leaf
const TABS := [["quests", "Quests"], ["people", "People"], ["places", "Places"], ["beasts", "Beasts"], ["fish", "Fish"], ["feats", "Achievements"]]
const DRAWN := {"quests": "quests", "people": "people", "places": "places", "beasts": "creatures", "fish": "fish", "feats": "feats"}
const NONE := {"quests": "Nothing asked of you yet", "people": "Nobody yet", "places": "Nowhere yet", "beasts": "None yet", "fish": "None yet", "feats": ""}
const THUMB := Vector2(116, 88)      ## a tongue, as far as it shows
const DOWN := 95.0
const TILE := {"people": [4, Vector2(107, 144)], "places": [3, Vector2(144, 114)], "beasts": [3, Vector2(144, 114)], "fish": [3, Vector2(144, 114)]}      ## how many stand in a row, and how large
const ART := ["book", "leaves", "tab", "tab_on", "strap", "initial", "frame", "tile", "tile_on", "medal", "medal_wait"]

var _tab := "quests"
var _on := {"quests": "", "people": "", "places": "", "beasts": "", "fish": "", "feats": ""}
var _b: Control               ## the book itself: W by H, smaller where the glass is
var _thumbs: Array[Button] = []
var _list: VBoxContainer
var _tiles: Array[UiTile] = []
var _cats: Array[UiTile] = []      ## the categories of the achievements, over those of the one that is open
var _links: Control
var _map: TextureRect
var _laid := []               ## what the tiles were laid out for
var _new := {}                ## the tongues under which something is unread
var _scroll: ScrollContainer
var _hint: Button
var _follow: Button
var _track: Button
var _drop: Button
var _sure := false            ## asked once whether he means to give it up
var _show: UiSlate
var _rim: UiSlate
var _above: UiSlate
var _turning := 0.0
var _ahead := true

func build() -> void:
	dim = 0.36
	for n: String in ART: ResourceLoader.load_threaded_request("res://ui/art/%s.png" % n)      # there when he first opens it
	_b = Control.new()
	_b.size = Vector2(W, H)
	_b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_b)
	for t in TABS:
		var b := button(_b, "", _go.bind(t[0]), "Bare")
		b.tooltip_text = ""
		b.set_meta("tab", t[0])
		for s: Signal in [b.mouse_entered, b.mouse_exited]: s.connect(func() -> void: _show.queue_redraw())
		_thumbs.append(b)
	_show = UiSlate.on(_b, _paint)
	_show.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_b.add_child(_scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 3)
	_scroll.add_child(_list)
	var bar := _scroll.get_v_scroll_bar()      # drawn on the leaf, thin
	for s: Array in [["scroll", 0.14], ["grabber", 0.42], ["grabber_highlight", 0.62], ["grabber_pressed", 0.72]]:
		var f := StyleBoxFlat.new()
		f.bg_color = Color(UiLook.INK, s[1])
		f.set_corner_radius_all(3)
		f.set_content_margin_all(3)
		bar.add_theme_stylebox_override(s[0], f)
	_map = UiPlates.map(_b, UiLore.map_at(_right()))
	_rim = UiSlate.on(_b, _paint_rim)
	_rim.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_links = Control.new()
	_links.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_b.add_child(_links)
	_hint = button(_b, "A hint", func():
		if Quests.hint(_on.quests): Snd.say("page", 0.5, 1.2)
		refresh())
	_track = button(_b, "Track", func(): _track_it(_on.quests), "Chip")      # at the side of the screen and on both maps from now on (Robin, 2026-12-29)
	_follow = button(_b, "Show on the map", func(): UI.open("map", str(_on.quests)), "Chip")
	_drop = button(_b, "Give up", _give_up, "Chip")
	_above = UiSlate.on(_b, _paint_leaf)
	resized.connect(_lay_out)
	_lay_out()

## id: a tongue's name, or the id of a page.
func enter(_id: Variant) -> void:
	_turning = 0.0
	_sure = false
	if _id is String and _on.has(_id): _tab = _id
	elif _id is String and Pages.knows(_id):
		_tab = Pages.one(_id).tab
		_on[_tab] = _id
	var follows := Quests.followed()
	if follows and not Quests.open_list().any(func(q): return q.id == _on.quests): _on.quests = follows     # not left lying at one that is done
	_number()
	if follows == "":
		_on.quests = ""      # the last one done, see refresh
		if not _id is String and _tab == "quests": _newest()
	_laid = []
	_lay_out()
	_to_it.call_deferred()

## The list goes to the one he looks at.
func _to_it() -> void:
	_scroll.scroll_vertical = 0
	for c: Node in _tiles + _list.get_children(): if c is Button and c.button_pressed: return _scroll.ensure_control_visible(c)

## The pages in the order he came upon them: what is new since the book was last opened has the next number.
func _number() -> void:
	var of: Dictionary = Play.S.seen
	var last := 0
	var L := Pages.known()
	for p in L: last = maxi(last, int(of.get("n_" + p.id, 0)))
	for p in L: if not of.has("n_" + p.id): of["n_" + p.id] = last + 1

## With nothing left to do it opens at the page he came upon last, one he has not read before any other.
func _newest() -> void:
	var best = null
	var most := 0
	for p in Pages.known():
		var n := int(Play.S.seen["n_" + p.id]) + (0 if Play.S.seen.has("b_" + p.id) else 1000)
		if n >= most:
			most = n
			best = p
	if best == null: return
	_tab = best.tab
	_on[_tab] = best.id

func step(dt: float) -> void:
	if UiPlates.poll():
		for t: UiTile in _tiles + _cats: t.anew()
		for t: Node in _links.get_children(): t.anew()
		_lay_map()
		for s in [_show, _rim]: s.queue_redraw()
	if _turning > 0.0:
		_turning = maxf(0.0, _turning - dt / 0.30)
		_above.queue_redraw()

static func _left() -> Rect2: return Rect2(Vector2(W / 2.0 - PAGE.x, 42), PAGE)
static func _right() -> Rect2: return Rect2(Vector2(W / 2.0, 42), PAGE)

func _lay_out() -> void:
	if _show == null: return
	var k := minf(1.0, minf((size.x - 16.0) / (W + 122.0), (size.y - 14.0) / H))
	_b.scale = Vector2(k, k)
	_b.position = Vector2(minf((size.x - W * k) / 2.0, size.x - (W + 122.0) * k - 8.0), (size.y - H * k) / 2.0).round()
	for i in _thumbs.size():
		_thumbs[i].position = Vector2(W - 6.0, 58.0 + i * DOWN)
		_thumbs[i].size = THUMB
	var l := _left()
	_scroll.position = l.position + Vector2(38, 118)
	_scroll.size = Vector2(PAGE.x - 72.0, PAGE.y - 160.0)
	refresh()

func _go(t: String) -> void:
	if t == _tab: return
	var was := TABS.find_custom(func(q): return q[0] == _tab)
	_ahead = TABS.find_custom(func(q): return q[0] == t) > was
	_tab = t
	_turning = 1.0
	Snd.say("page", 0.8)
	refresh()
	_to_it.call_deferred()

## From a page to another: from somebody to where he lives, from a place to those who live there.
func _to(t: String, id: String) -> void:
	_on[t] = id
	Play.S.seen[_key(t, id)] = 1
	_go(t)

# ---- what there is ----

func _entries(tab: String) -> Array:
	if tab == "quests": return Quests.open_list() + Quests.done_list()
	if tab == "feats": return Feats.of(Feats.one(_on.feats).get("group", Feats.groups()[0].id))
	return Pages.known().filter(func(p): return p.tab == tab)

func _entry(tab: String) -> Variant:
	for q in _entries(tab):
		if q.id == _on[tab]: return q
	return null

## Under which word it is remembered that he has read a page. An achievement is new when he has won it, or a step of it; that there are some he has not begun is no news.
static func _key(tab: String, id: String) -> String: return "b_" + ("feat.%s%s" % [id, ".won" if Feats.won(id) else ".step%d" % Feats.at(id) if Feats.at(id) else ""] if tab == "feats" else id)

static func unread(tab: String) -> bool:
	if tab == "quests": return Quests.open_list().any(func(q): return not Play.S.seen.has("b_" + q.id))
	if tab == "feats": return _news() != ""
	return Pages.known().any(func(p): return p.tab == tab and not Play.S.seen.has("b_" + p.id))

## The first achievement of a category he has won something of and not looked at, or "".
static func _news(group := "") -> String:
	for q: Dictionary in Feats.of(group): if Feats.some(q.id) and not Play.S.seen.has(_key("feats", q.id)): return q.id
	return ""

static func _opens(group := "") -> String: return _news(group) if _news(group) else Feats.nearest(group)

## A second press means it: what he had done of it is lost.
func _give_up() -> void:
	if not _sure:
		_sure = true
		refresh()
		return
	_sure = false
	Quests.give_up(_on.quests)
	_on.quests = ""
	refresh()

func _track_it(id: String) -> void:
	Quests.track(id, not _tracked(id))
	Snd.say("tap", 0.6, 1.2 if _tracked(id) else 0.85)
	refresh()

func _tracked(id: String) -> bool: return Quests.tracked().has(id) or Crafts.tracked().has(id)

func _look_at(id: String) -> void:
	_sure = false
	_on[_tab] = id
	refresh()

func refresh() -> void:
	if _list == null or not visible and _list.get_child_count(): return
	if Play.S.is_empty(): return
	if _tab == "feats" and _on.feats == "": _on.feats = _opens()
	var L := _entries(_tab)
	if not L.any(func(q: Dictionary) -> bool: return q.id == _on[_tab]): _on[_tab] = "" if L.is_empty() else L[-1].id if _tab == "quests" and Quests.open_list().is_empty() else L[0].id
	if _on[_tab]: Play.S.seen[_key(_tab, _on[_tab])] = 1
	for t in TABS: _new[t[0]] = unread(t[0])
	if _tab == "quests": _lay_quests()
	else: _lay_tiles(L)
	var q = _entry(_tab)
	var p: Dictionary = UiLog.page(q.id) if _tab == "quests" and q != null else {}
	var open: bool = not p.is_empty() and not p.done
	_hint.visible = open and q.get("more_hints", false)
	_follow.visible = open and not (_sure and p.small)
	_track.visible = open
	if open: _track.text = "Untrack" if _tracked(q.id) else "Track"
	_drop.visible = open and p.small and not Crafts.is_(q.id)
	_drop.text = "Give it up for good" if _sure else "Give up"
	if open:
		_follow.disabled = Whither.of(q.id).is_empty()
		_follow.text = "No place of its own" if _follow.disabled else "Show on the map"
	_place_buttons()
	_lay_links(q)
	_lay_map()
	for s in [_show, _rim, _above]: s.queue_redraw()

func _empty_list() -> void:
	for c in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	_tiles.clear()
	_cats.clear()

func _lay_quests() -> void:
	_empty_list()
	_laid = []
	for g: Array in UiLog.groups():
		if _list.get_child_count(): gap(_list, 0, 8)
		var f := UiFold.make(_list, g[0], not g[2], g[1].size(), _fold.bind(g[0]), true)
		f.fresh = g[0] != UiLog.DONE and g[1].any(func(id: String) -> bool: return not Play.S.seen.has("b_" + id))
		if not g[2]: for id: String in g[1]: _quest_row(id)

## Pictures in rows, under the water they belong to; the achievements a line each, under the categories, of which one is open. Laid anew only when there is something else to lay: a press moves the red frame and nothing more.
func _lay_tiles(L: Array) -> void:
	var want := [_tab] + L.map(func(q: Dictionary) -> String: return q.id)
	if want != _laid:
		_laid = want
		_empty_list()
		var feats := _tab == "feats"
		if feats: _lay_cats()
		var under := {}
		for q: Dictionary in L: under.get_or_add(q.group if feats else q.of, []).append(q)
		var order: Array = Feats.groups().map(func(g: Dictionary) -> Array: return [g.id, g.name]) if feats else Pages.WET.keys().map(func(w: String) -> Array: return [w, Pages.WET[w]]) if _tab == "fish" else [Waters.HOME, "south", "north"].map(func(w: String) -> Array: return [w, Waters.title(w)])
		for g: Array in order:
			if not under.has(g[0]): continue
			_heading(g[1])
			var row: Container = _list
			if not feats:
				row = GridContainer.new()
				row.columns = TILE[_tab][0]
				row.add_theme_constant_override("h_separation", 5)
				row.add_theme_constant_override("v_separation", 5)
				_list.add_child(row)
			for q: Dictionary in under[g[0]]:
				var t := UiTile.make(row, _tab, q.id if feats else Pages.short(q), q.name if feats else q.title, Vector2(446, 51) if feats else TILE[_tab][1])
				t.page = q.id
				t.pressed.connect(func() -> void:
					Snd.say("tap", 0.6)
					_look_at(t.page))
				_tiles.append(t)
			if not feats: gap(_list, 0, 8)
	for t: UiTile in _tiles:
		t.set_pressed_no_signal(t.page == _on[_tab])
		t.fresh = not Play.S.seen.has(_key(_tab, t.page)) and (_tab != "feats" or Feats.some(t.page))
		t.anew()
	for t: UiTile in _cats:
		t.set_pressed_no_signal(L.size() > 0 and L[0].group == t.id)
		t.fresh = _news(t.id) != ""
		t.anew()

## All categories at once, a press opens one: at what is new in it, or what he is nearest to (as in World of Warcraft; Robin, 2027-01-01).
func _lay_cats() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	_list.add_child(row)
	for g: Dictionary in Feats.groups():
		var t := UiTile.make(row, "cats", g.id, g.short, Vector2(86, 102))
		t.pressed.connect(func() -> void:
			Snd.say("tap", 0.6)
			if Feats.one(_on.feats).group != t.id: _on.feats = _opens(t.id)
			refresh())
		_cats.append(t)

func _heading(words: String) -> void:
	var c := UiSlate.on(_list, func(s: Control) -> void:
		var w := UiLook.spaced_width(words.to_upper(), 15, 2.4)
		UiLook.spaced(s, words.to_upper(), Vector2(223, 20), 15, 2.4, UiLook.SOFT)
		for e: float in [-1.0, 1.0]:
			var a := 223.0 + e * (w / 2.0 + 14.0)
			s.draw_line(Vector2(a, 15), Vector2(4.0 if e < 0.0 else 442.0, 15), Color(UiLook.INK, 0.32), 1.1, true)
			s.draw_colored_polygon(PackedVector2Array([Vector2(a - 4, 15), Vector2(a, 11), Vector2(a + 4, 15), Vector2(a, 19)]), Color(UiLook.RUBRIC, 0.75)), Rect2(0, 0, 446, 32))
	c.custom_minimum_size = Vector2(446, 32)

func _lay_links(q: Variant) -> void:
	for c in _links.get_children():
		_links.remove_child(c)
		c.queue_free()
	if q == null or _tab == "quests": return
	for l: Array in UiLore.links(_right(), _tab, q):
		var t := UiTile.make(_links, l[2], l[3].get_slice(".", 1), l[1], l[0].size)
		t.toggle_mode = false
		t.position = l[0].position
		t.size = l[0].size
		t.pressed.connect(_to.bind(l[2], l[3]))
		t.anew()

func _lay_map() -> void:
	_map.visible = false
	if _tab == "places" and _on.places: UiPlates.lay(_map, _on.places.get_slice(".", 1))

func _fold(h: String) -> void:
	UiLog.fold(h)
	refresh()

## A line of the list by its words, or null: for the tests.
func _find_row(words: String) -> Control:
	for c: Node in _list.get_children(): if c is UiRow and c.text == words: return c
	for t: UiTile in _tiles: if t.text == words: return t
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
		var n := Quests.tracked().find(id) + 1
		if n: r.draw.connect(func(): UiAreas.boss(r, Vector2(r.size.x - 15.0, r.size.y / 2.0), n, false, 0.78))
	r.gui_input.connect(func(e: InputEvent):      # Shift and a press: tracked or no more, as in World of Warcraft
		if p.done or not (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed and e.shift_pressed): return
		r.accept_event()
		_on.quests = id
		_track_it.call_deferred(id))
	r.pressed.connect(func():
		Snd.say("tap", 0.6)
		_look_at(id))

func _place_buttons() -> void:
	var r := _right()
	var y := r.end.y - 82.0
	var x := r.position.x + 46.0
	_hint.position = Vector2(x, y)
	_hint.size = Vector2(100, 44)
	if _hint.visible: x += 110.0
	_track.position = Vector2(x, y + 1.0)
	_track.size = Vector2(94, 42)
	x += 104.0
	_follow.position = Vector2(x, y + 1.0)
	_follow.size = Vector2(172, 42)
	_drop.size = Vector2(174 if _sure else 96, 42)
	_drop.position = Vector2(r.end.x - 42.0 - _drop.size.x, y + 1.0)

# ---- drawn ----

func _paint(c: Control) -> void:
	UiLook.lay(c, "strap", Rect2(Vector2(W - 8.0, H - 134.0), UiLook.measure("strap")))
	for i in _thumbs.size():
		var t: String = _thumbs[i].get_meta("tab")
		var on := t == _tab
		var hot := _thumbs[i].is_hovered()
		var at := Vector2(W - (26.0 if on else 34.0 if hot else 40.0), 56.0 + i * DOWN)
		UiLook.lay(c, "tab_on" if on else "tab", Rect2(at, UiLook.measure("tab")))
		var m := at + Vector2(88.0, 35.0)
		var a := 1.0 if on or hot else 0.86
		UiLook.put(c, "tab_" + DRAWN[t], m, 1.12, 0.0, Color(1, 1, 1, a))
		UiLook.write(c, TABS[i][1], m + Vector2(0, 35), 16 if TABS[i][1].length() < 9 else 15, Color(UiLook.CREAM, a), UiLook.medium, 0.5, 2.0, Color(0, 0, 0, 0.35))
		if _new.get(t, false) and not on: UiLook.put(c, "new", at + Vector2(133, 14), 1.0)
	UiLook.shade_on(c.get_canvas_item(), Rect2(0, 0, W, H), Color(1, 1, 1, 0.0))
	UiLook.nine(c, "shadow", Rect2(0, 0, W, H).grow(20.0))
	UiLook.lay(c, "book", Rect2(0, 0, W, H))
	UiLook.lay(c, "leaves", Rect2(_left().position - Vector2(14, 0), UiLook.measure("leaves")))
	_paint_left(c, _left())
	_paint_right(c, _right())

func _paint_left(c: Control, l: Rect2) -> void:
	var words: String = TABS[TABS.find_custom(func(q): return q[0] == _tab)][1]
	var at := l.position + Vector2(38, 36)
	UiLook.lay(c, "initial", Rect2(at, Vector2(60, 60)))
	UiLook.write(c, words[0], at + Vector2(30, 46), 50, UiLook.BRIGHT, UiLook.bold, 0.5, 2.0, Color(0.20, 0.07, 0.05, 0.9))
	UiLook.write(c, words.substr(1), at + Vector2(68, 45), 38, UiLook.INK, UiLook.bold)
	var end := l.end.x - 40.0
	UiLook.put(c, "page_" + DRAWN[_tab], Vector2(end - 26.0, at.y + 28.0), 1.05)
	var n := ""
	if _tab == "quests" and Quests.open_list(): n = "%d open" % Quests.open_list().size()
	if _tab == "fish" and Play.S.fish: n = "%d kind%s" % [Play.S.fish.size(), "" if Play.S.fish.size() == 1 else "s"]
	if n: UiLook.write(c, n, Vector2(end - 62.0, at.y + 45.0), 19, UiLook.SOFT, UiLook.italic, 1.0)
	c.draw_line(Vector2(at.x + 70.0, at.y + 60.0), Vector2(end, at.y + 60.0), Color(UiLook.INK, 0.40), 1.2, true)

func _paint_right(c: Control, r: Rect2) -> void:
	var q = _entry(_tab)
	if q == null:      # a leaf nobody has written on yet
		UiLook.put(c, "page_" + DRAWN[_tab], r.get_center() - Vector2(0, 40), 3.0, 0.0, Color(1, 1, 1, 0.30))
		UiLook.write(c, NONE[_tab], r.get_center() + Vector2(0, 66), 24, UiLook.SOFT, UiLook.italic, 0.5)
		return
	if _tab == "quests": UiLog.paint(c, r, q.id)
	else: UiLore.paint(c, r, _tab, q)

## Over the place's picture: its frame, and the map's sign for what lies there.
func _paint_rim(c: Control) -> void:
	if _tab != "places" or _on.places == "": return
	var b := UiLore.map_at(_right())
	var a := UiPlates.where(_on.places.get_slice(".", 1))
	if a.size() > 4 and a[4] and _map.visible: UiLook.put(c, "sign_" + a[4], b.get_center(), 1.15)
	UiLore.framed(c, b)

## A leaf going over: it narrows to the back of the book on one side and comes up on the other.
func _paint_leaf(c: Control) -> void:
	if _turning <= 0.0: return
	var u := smoothstep(0.0, 1.0, 1.0 - _turning)
	var r := _right()
	var from := u < 0.5
	var w := absf(PAGE.x * cos(u * PI))
	var on_right := from == _ahead
	var lift := sin(u * PI) * 11.0
	var b := Rect2(r.position + Vector2(0.0 if on_right else -w, -lift), Vector2(w, PAGE.y + lift * 2.0))
	var a := 1.0 if u < 0.85 else (1.0 - u) / 0.15
	var dark := 1.0 - 0.24 * sin(u * PI)
	RenderingServer.canvas_item_add_texture_rect_region(c.get_canvas_item(), b, UiLook.pic("leaves").get_rid(), Rect2(14.0 + (PAGE.x if on_right else 0.0), 0, PAGE.x, PAGE.y), Color(dark, dark, dark * 0.98, a))
	c.draw_rect(b, Color(UiLook.INK, 0.5 * a), false, 1.3)

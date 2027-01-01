class_name UiTitle
extends UiPanel
## The start, over the shore as it is that hour: go on, begin anew (a name, one of three places, and where in the story), another game, what can be set.

const NAMES := ["Arne", "Asmund", "Bjarne", "Egil", "Einar", "Eirik", "Eyvind", "Finn", "Frode", "Geir", "Gunnar", "Hakon", "Halvard", "Harald", "Ivar", "Kjartan", "Kettil", "Leif", "Njal", "Olav",
	"Ragnvald", "Roald", "Rolf", "Sigurd", "Skjald", "Snorri", "Sten", "Svein", "Toke", "Torgils", "Torstein", "Trygve", "Ulf", "Vagn", "Yngvar"]
const STARTS := [[0, "Chapter 0", "Washed ashore by the wreck, with nothing"], [1, "Chapter 1", "Arnor's boat on the big island's shore"], [2, "Chapter 2", "Your own ship, and open water south and north"]]
const BOARD := Vector2(860, 500)

var _page := "first"
var _games: Array = []
var _slot := 1
var _anew := false                ## another world than the one he had last
var _worlds: Array[Button] = []
var _seeds: Array[Button] = []    ## of a new world: any, the first one, or one by its seed (Robin, 2027-01-01: "Arent worlds usually created with seeds?")
const ANY := "any"
var _seed := ANY
var _chapter := 0
var _sure := -1               ## the game he has been asked about before it is thrown away
var _first: VBoxContainer
var _new: Control
var _others: Control
var _name: LineEdit
var _begin: Button
var _tiles: Array[Button] = []
var _places: Array[Button] = []
var _cards: Array = []
var settings: UiSettings
var _show: UiSlate
var _t := 0.0

func build() -> void:
	dim = 0.0
	_show = UiSlate.on(self, _paint)
	_first = VBoxContainer.new()
	_first.add_theme_constant_override("separation", 11)
	add_child(_first)
	_new = _page_new()
	_others = _page_others()
	settings = UiSettings.new()
	add_child(settings)
	button(settings.left, "Back", _turn.bind("first")).custom_minimum_size = Vector2(200, 60)

func enter(_id: Variant) -> void:
	_games = Main.it.saves()
	_t = 0.0
	Main.it.free_eye = true
	_eye()
	_turn("first")

func leave() -> void:
	settings.done()
	Main.it.free_eye = false
	_name.release_focus()

func step(dt: float) -> void:
	_t += dt
	_eye()
	if _t < 3.0 or _page == "new": _show.queue_redraw()

## The eye drifts slowly along the shore by the wreck.
func _eye() -> void:
	var a := sin(_t * 0.045) * 0.08
	var e: Array = Waters.it.eye      # east, south, and how far the shore there is turned from the one it was first looked for on (tools/world/home_start.py)
	var at := Vector3(e[0], 0, e[1])
	if e.size() > 2: a += e[2]
	var c: Camera3D = Main.it.cam
	var y := maxf(1.0, Land.height(at.x, at.z)) + 1.9
	c.global_transform = Transform3D(Basis.from_euler(Vector3(0.05, PI - 0.88 + a, 0)), Vector3(at.x, y + sin(_t * 0.21) * 0.05, at.z))
	RenderingServer.global_shader_parameter_set("uHero", at)

func _turn(p: String) -> void:
	_page = p
	_sure = -1
	_first.visible = p == "first"
	_new.visible = p == "new"
	_others.visible = p == "others"
	settings.visible = p == "set"
	if p == "first": _fill_first()
	if p == "new": _fill_new()
	if p == "others": _fill_others()
	if p == "set": settings.come()
	else: settings.done()
	_lay_out()
	_show.queue_redraw()

func _notification(w: int) -> void:
	if w == NOTIFICATION_RESIZED and _show: _lay_out()

func _board() -> Rect2:
	return Rect2(((size - BOARD) / 2.0 + Vector2(0, 84.0)).round(), BOARD)

func _lay_out() -> void:
	if _show == null: return
	_first.reset_size()
	_first.position = Vector2(roundf((size.x - 330.0) / 2.0), minf(400.0, size.y - _first.get_combined_minimum_size().y - 36.0))      # higher up when there is more to choose from
	var b := _board()
	for q in [_new, _others]:
		q.position = b.position
		q.size = b.size
	settings.stand(size, 132.0)

# ---- the first page ----

func _last() -> Variant:
	var best = null
	for g in _games:
		if g and not g.lost and (best == null or g.when > best.when): best = g
	return best

func _fill_first() -> void:
	for c in _first.get_children():
		_first.remove_child(c)
		c.queue_free()
	var last = _last()
	var l := []
	if last: l.append(["Go on", _go_on])
	l.append(["New game", _turn.bind("new")])
	if _games.any(func(g): return g != null): l.append(["Saved games", _turn.bind("others")])
	l.append(["The arena", func(): UI.leave_for(func(): Main.it.arena())])
	l.append(["The raids", func(): UI.leave_for(func(): Main.it.ground("raid"))])
	l.append(["The building ground", func(): UI.leave_for(func(): Main.it.ground("build"))])
	l.append(["Settings", _turn.bind("set")])
	l.append(["Quit", func(): Main.it.get_tree().quit()])
	for q in l:
		var b := button(_first, q[0], q[1])
		b.custom_minimum_size = Vector2(330, 62 if q[0] == "Go on" else 52)
		if q[0] == "Go on": b.add_theme_font_size_override("font_size", 26)

func _go_on() -> void:
	var g = _last()
	if g and g.slot != Play.slot: UI.leave_for(func(): Main.it.load_game(g.slot))
	else: UI.fade(func(): Main.it.set_out(), 0.15)

# ---- a new game ----

func _page_new() -> Control:
	var p := Control.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(p)
	_name = LineEdit.new()
	_name.max_length = 18
	_name.placeholder_text = "Your name"
	_name.position = Vector2(215, 46)
	_name.size = Vector2(300, 50)
	_name.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.context_menu_enabled = false
	_name.text_changed.connect(func(_x): _fill_new())
	_name.text_submitted.connect(func(_x): if not _begin.disabled: _start())
	p.add_child(_name)
	var roll := button(p, "Another", func(): _name_him(true))
	roll.position = Vector2(525, 46)
	roll.size = Vector2(120, 50)
	for i in STARTS.size():
		var b := button(p, STARTS[i][1], func():
			_chapter = STARTS[i][0]
			_fill_new(), "Chip")
		b.toggle_mode = true
		b.position = Vector2(60 + i * 250, 130)
		b.size = Vector2(240, 50)
		b.add_theme_font_size_override("font_size", 22)
		_tiles.append(b)
	for i in 3:
		var b := button(p, "", func():
			_slot = i + 1
			_fill_new(), "Chip")
		b.toggle_mode = true
		b.position = Vector2(60 + i * 250, 262)
		b.size = Vector2(240, 72)
		_places.append(b)
	_begin = button(p, "Begin", _start)
	_begin.position = Vector2(300, 394)
	_begin.size = Vector2(260, 64)
	_begin.add_theme_font_size_override("font_size", 27)
	for i in 2:      # shown once there are worlds to choose from
		var b := button(p, ["The same world", "A new world"][i], func():
			_anew = i == 1
			_fill_new(), "Chip")
		b.toggle_mode = true
		b.position = Vector2(588, 384 + i * 44)
		b.size = Vector2(212, 38)
		b.add_theme_font_size_override("font_size", 18)
		_worlds.append(b)
	for w: String in [ANY] + Worlds.stock():
		var b := button(p, "Any" if w == ANY else Worlds.said(w), func():
			_seed = w
			_fill_new(), "Chip")
		b.toggle_mode = true
		b.set_meta("seed", w)
		b.add_theme_font_size_override("font_size", 17)
		_seeds.append(b)
	_lay_seeds()
	var back := button(p, "Back", _turn.bind("first"))
	back.position = Vector2(60, 402)
	back.size = Vector2(130, 48)
	return p

## In one row under the board, for as long as a new world is asked for.
func _lay_seeds() -> void:
	var gap := 4.0
	var wide := _seeds.map(func(b: Button) -> float: return maxf(b.get_combined_minimum_size().x, 70.0 if b.get_meta("seed") == ANY else 38.0))
	var x := 126.0
	var left: float = BOARD.x - 54.0 - x - wide.reduce(func(a: float, w: float) -> float: return a + w + gap, 0.0)      # what is over goes to them all
	if left > 0.0: wide = wide.map(func(w: float) -> float: return w + minf(left / wide.size(), 12.0))
	for i in _seeds.size():
		_seeds[i].position = Vector2(x, BOARD.y + 21)
		_seeds[i].size = Vector2(wide[i], 38)
		x += wide[i] + gap

func _name_him(new := false) -> void:
	if new or _name.text.strip_edges() == "":
		var was := _name.text
		while _name.text == was: _name.text = NAMES.pick_random()
	_fill_new()

func _fill_new() -> void:
	if not _name.has_focus() and _page == "new" and is_visible_in_tree():
		if _name.text == "":
			for i in 3:
				if _games[i] == null:
					_slot = i + 1
					break
			_name.text = NAMES.pick_random()
		_name.grab_focus()
		_name.select_all()
	for i in _tiles.size(): _tiles[i].set_pressed_no_signal(STARTS[i][0] == _chapter)
	for i in 3:
		var g = _games[i]
		_places[i].set_pressed_no_signal(i + 1 == _slot)
		_places[i].text = "Empty" if g == null else "%s, day %d" % [g.name if g.name else "Nameless", g.day]
	for i in 2:
		_worlds[i].visible = Worlds.stock().size() > 1
		_worlds[i].set_pressed_no_signal(_anew == (i == 1))
	for b in _seeds:
		b.visible = _anew and _worlds[1].visible
		b.set_pressed_no_signal(b.get_meta("seed") == _seed)
	_begin.disabled = _name.text.strip_edges() == ""
	_show.queue_redraw()

func _start() -> void:
	var n := _slot
	var who := _name.text.strip_edges()
	var c := _chapter
	var last = _last()
	var w: String = Worlds.draw(n, null if _seed == ANY else _seed) if _anew else last.world if last else Worlds.ALWAYS
	UI.leave_for(func(): Main.it.new_game(n, who, c, w))

# ---- the other games ----

func _page_others() -> Control:
	var p := Control.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(p)
	for i in 3:
		var go := button(p, "Go on", func():
			if i + 1 == Play.slot and _games[i]: UI.fade(func(): Main.it.set_out(), 0.15)
			else: UI.leave_for(func(): Main.it.load_game(i + 1)))
		go.position = Vector2(74 + i * 250, 300)
		go.size = Vector2(212, 50)
		var off := button(p, "Throw away", func():
			if _sure == i:
				Play.forget(i + 1)
				_games = Main.it.saves()
				_sure = -1
			else: _sure = i
			_fill_others(), "Chip")
		off.position = Vector2(100 + i * 250, 362)
		off.size = Vector2(160, 36)
		off.add_theme_font_size_override("font_size", 16)
		_cards.append([go, off])
	var back := button(p, "Back", _turn.bind("first"))
	back.position = Vector2(350, 434)
	back.size = Vector2(160, 48)
	return p

func _fill_others() -> void:
	for i in 3:
		_cards[i][0].visible = _games[i] != null and not _games[i].lost
		_cards[i][1].visible = _games[i] != null
		_cards[i][1].text = "For good?" if _sure == i else "Throw away"
	_show.queue_redraw()

# ---- drawn ----

func _paint(c: Control) -> void:
	var a := smoothstep(0.0, 1.0, clampf(_t / 1.6, 0.0, 1.0))
	var y := 250.0 if _page == "first" else 116.0
	var big := 124 if _page == "first" else 76
	var gap_ := 20.0 if _page == "first" else 12.0
	var mid := size.x / 2.0
	var k := clampf((_first.position.y - 14.0) / 380.0, 0.3, 1.0) if _page == "first" else 1.0      # smaller where the letters are large and the glass is low: the name stands over the buttons, never behind them
	c.draw_set_transform(Vector2(mid * (1.0 - k), 0), 0.0, Vector2(k, k))
	for e in [21.0, 17.0, 13.5, 10.5, 8.0, 5.5]: UiLook.spaced(c, "SKARGARD", Vector2(mid, y + 3.0), big, gap_, Color(1, 1, 1, 0), UiLook.bold, e, Color(0.13, 0.08, 0.045), 0.045 * a)
	var w := UiLook.spaced(c, "SKARGARD", Vector2(mid, y), big, gap_, Color("fbeecb", a), UiLook.bold, 3.0, Color("2a180c", 0.85))
	if _page == "first":
		var half := w * 0.36
		for l in [[5.0, Color(0.13, 0.08, 0.045, 0.45 * a)], [2.0, Color("fbeecb", a)]]:
			c.draw_line(Vector2(mid - half, y + 44), Vector2(mid - 20, y + 44), l[1], l[0], true)
			c.draw_line(Vector2(mid + 20, y + 44), Vector2(mid + half, y + 44), l[1], l[0], true)
		c.draw_colored_polygon([Vector2(mid, y + 34), Vector2(mid + 10, y + 44), Vector2(mid, y + 54), Vector2(mid - 10, y + 44)], Color("c84a34", a))
		var g = _last()
		if g: UiLook.write(c, "%s, day %d" % [g.name if g.name else "Nameless", g.day], Vector2(mid, y + 100), 26, Color("fbeecb", a), UiLook.italic, 0.5, 2.6, Color("2a180c", 0.8))
		c.draw_set_transform(Vector2.ZERO)
		return
	c.draw_set_transform(Vector2.ZERO)
	if _page == "set": return
	var b := _board()
	UiLook.nine(c, "shadow", b.grow(22.0))
	UiLook.lay(c, "start", b)
	var o := b.position
	if _page == "new":
		UiLook.box_on(c.get_canvas_item(), Rect2(o + Vector2(36, 26), Vector2(BOARD.x - 72, 338)), "vellum", "card", false)
		UiLook.write(c, STARTS[_chapter][2], Vector2(mid, o.y + 214), 21, UiLook.INK, UiLook.italic, 0.5)
		var g = _games[_slot - 1]
		if _anew and _worlds[1].visible:
			var r := Rect2(o + Vector2(36, BOARD.y + 8), Vector2(BOARD.x - 72, 64))
			UiLook.nine(c, "shadow", r.grow(16.0))
			UiLook.nine(c, "well", r)
			UiLook.write(c, "Seed", Vector2(r.position.x + 24, r.get_center().y + 7), 20, Color("fbeecb"), UiLook.medium)
		if g: UiLook.write(c, "%s's game is lost when this one begins" % (g.name if g.name else "That"), Vector2(mid, o.y + 352), 19, UiLook.RUBRIC, UiLook.medium, 0.5)
	elif _page == "others":
		for i in 3:
			var r := Rect2(o + Vector2(60 + i * 250, 36), Vector2(240, 380))
			var g = _games[i]
			if g == null:
				UiLook.nine(c, "well", r)
				UiLook.write(c, "Empty", r.get_center(), 22, UiLook.DIM, UiLook.italic, 0.5)
				continue
			UiLook.box_on(c.get_canvas_item(), r, "vellum", "card", false)
			var x := r.get_center().x
			UiLook.put(c, "sign_home" if g.chapter else "sign_wreck", Vector2(x, r.position.y + 78), 2.2)
			UiLook.write(c, g.name if g.name else "Nameless", Vector2(x, r.position.y + 166), 30, UiLook.INK, UiLook.bold, 0.5)
			UiLook.write(c, "Its world is not here" if g.lost else "Day %d%s" % [g.day, ", seed " + g.world if g.world else ""], Vector2(x, r.position.y + 198), 21, UiLook.SOFT, UiLook.italic, 0.5)
			var m := int(g.get("played", 0.0) / 60.0)
			UiLook.write(c, "%d h %02d min" % [m / 60, m % 60], Vector2(x, r.position.y + 226), 19, UiLook.SOFT, UiLook.italic, 0.5)

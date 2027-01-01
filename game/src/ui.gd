class_name UI
extends Control
## Everything on the glass: what is told to him (taken things, a word, talk, quests, places), the panels (bag, shop, map, book, menu, start), the fade.
## The other parts call the static functions here; Hud draws what is told while he plays, and each panel is a file of its own in src/ui/.
## All sizes are units: the picture is 900 of them high, whatever the window. Every timer runs in tick, so that a test may step time by hand.

const HIGH := 900
const WIDE := 1600
const DARK := 0.7               ## seconds a fade takes to close, and to open again
const CFG := "user://settings.cfg"

static var it: UI
static var fading: Variant = null       ## the fade while it closes and is held dark: {f, s, word, t}
static var clock := 0.0
static var toasts: Array = []           ## {it, n, label, row: what came at one go has the same, t: since it last grew, age}
const AT_ONCE := 0.45                   ## so long after the last one a thing still belongs to the same go
static var noted := {}                  ## {x or c, age, long}
static var said := {}                   ## {who, x, more, age}
static var told_keys := {}              ## {l: [[key, what it does]], t: seconds left, age}
static var quest_news: Array = []       ## {title, done, age, long}
static var made_news: Array = []
static var cards: Array = []
static var flashes := {}
static var moving := false              ## something among the news is on its way in or out
static var choices := {"mouse": 1.0, "invert": false, "turning": true, "near": 3, "only_now": false, "bags": "right", "bars": "side", "numbers": "dealt", "names": "one", "talks": true, "keys": true, "size": 1.0, "full": true, "lens": 54.0, "fine": 0, "nights": 0.5, "mic": "Default", "music": 0, "glides": true}      # lens: saved as "fov" before 2026-12-28, when 62 was the rule: an old 62 is not taken for his choice

static var at := Vector2.ZERO           ## where the pointer is on the glass, in units
static var shift := false               ## he holds it
static var _open := ""
static var _left_dark := false          ## the world is being set up anew behind a dark picture
static var _left_mist := {}             ## or behind the mist: {t, x}
static var _dirty := true
static var _faces := {}

var hud: Hud
var panels := {}                        ## name: UiPanel
var tip: UiTip
var cover: ColorRect
var mark: UiReportMark                  ## that he is being recorded (src/report.gd)
var _opening := 0.0                     ## the fade opening again
var _word: Label
var _mode := -1

# ---- setting up ----

static func start(glass: Variant = null, _r = null) -> void:
	fading = null
	clock = 0.0
	toasts = []
	noted = {}
	said = {}
	told_keys = {}
	quest_news = []
	made_news = []
	cards = []
	flashes = {}
	_open = ""
	_dirty = true
	for r in Play.known():
		if not Play.S.seen.has("r_" + r.it): Play.S.seen["r_" + r.it] = 2
	it = null
	if not glass is Node: return
	it = UI.new()
	Crafting.start()
	UiChart.start()
	UiPieces.start()
	var h = Main.it.get("hud")
	if h == null:
		h = Hud.new()
		glass.add_child(h)
	it.hud = h
	glass.add_child(it)
	if _left_dark: dawn()
	_left_dark = false

func _ready() -> void:
	UiLook.start()
	theme = UiLook.theme
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if not Main.it.args.has("quiet"): load_settings()
	fit()
	apply()
	for q in [["bag", UiBag], ["shop", UiShop], ["market", UiMarket], ["store", UiStore], ["craft", UiCraft], ["map", UiMap], ["book", UiBook], ["menu", UiMenu], ["title", UiTitle], ["end", UiEnd], ["build", UiBuild], ["ship", UiShip], ["arena", UiArena], ["yard", UiYard], ["raid", UiRaid], ["runes", UiRuneTry]]:
		var p: UiPanel = q[1].new()
		p.visible = false
		panels[q[0]] = p
		add_child(p)
	tip = UiTip.new()
	add_child(tip)
	cover = ColorRect.new()
	cover.color = Color(0.035, 0.028, 0.024, 0.0)
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cover)
	_word = Label.new()
	_word.add_theme_font_override("font", UiLook.italic)
	_word.add_theme_font_size_override("font_size", 40)
	_word.add_theme_color_override("font_color", UiLook.CREAM)
	_word.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_word.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cover.add_child(_word)
	cover.visible = false
	mark = UiReportMark.new()
	mark.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(mark)

## The window's size is the picture's, and the letters are cut anew for it, so that everything is as sharp as the screen.
static func fit() -> void:
	if it == null: return
	var w := it.get_window()
	w.content_scale_size = Vector2i(WIDE, HIGH)
	w.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	w.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	w.content_scale_factor = clampf(choices.size, 0.7, 1.3)

## How the eye turns for a movement of the mouse, as he has set it.
static func aimed(d: Vector2) -> Vector2:
	return Vector2(d.x, -d.y if choices.invert else d.y) * float(choices.mouse)

## What he has set of the picture; the window itself only when asked to.
static func apply(window := false) -> void:
	if Main.it and Main.it.cam: Main.it.cam.fov = clampf(choices.lens, 45.0, 90.0)
	if window and not Main.it.args.has("quiet"):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if choices.full else DisplayServer.WINDOW_MODE_WINDOWED)

static func load_settings() -> void:
	var c := ConfigFile.new()
	if c.load(CFG) != OK: return
	for k in choices:
		var v = c.get_value("game", k, choices[k])
		if typeof(v) == typeof(choices[k]): choices[k] = v

static func save_settings() -> void:
	if Main.it.args.has("quiet"): return
	var c := ConfigFile.new()
	c.load(CFG)
	for k in choices: c.set_value("game", k, choices[k])
	c.save(CFG)

# ---- what is told ----

## Something he carries has changed: everything that shows it is drawn anew before the next picture.
static func dirty() -> void: _dirty = true

static func now() -> void:
	_dirty = false
	if it == null: return
	it.hud.fresh()
	if _open: it.panels[_open].refresh()
	elif it.panels.build.visible: it.panels.build.refresh()

static func icon(k: Variant = null) -> Texture2D:
	return UiLook.icon(str(k))

## A thing taken: +3 Wood. The same thing again within a moment grows the first. With a label it says that instead (eaten, learnt).
static func toast(k: Variant, n: Variant = 1, label: Variant = null) -> void:
	var name: String = Play.ITEM[k].n
	for t in toasts:
		if label == null and t.n > 0 and t.it == k and t.t < 2.2:
			t.n += int(n)
			t.t = 0.0
			t.label = "+%d  %s" % [t.n, name]
			moving = true
			return
	var last: Dictionary = toasts[-1] if toasts else {}
	var row: int = last.row + (0 if last.age < AT_ONCE and last.n > 0 and label == null else 1) if last else 0
	toasts.append({"it": k, "n": 0 if label else int(n), "row": row, "t": 0.0, "age": 0.0, "label": "%s  %s" % [name, str(label).to_lower()] if label else "+%d  %s" % [int(n), name]})
	while toasts[-1].row - toasts[0].row > 4 or toasts.size() > 24: toasts.pop_front()
	moving = true

static func note(x: Variant = null) -> void:
	noted = {"x": str(x), "age": 0.0, "long": 1.9 + str(x).length() * 0.02}
	moving = true

## What it takes and he is short of.
static func lack(c: Variant = null) -> void:
	noted = {"c": c, "age": 0.0, "long": 2.4}
	moving = true
	Snd.say("block", 0.25)

static func quest(title: Variant, done: Variant = false, gifts: Array = []) -> void:
	quest_news.append({"title": str(title), "done": bool(done), "gifts": gifts, "age": 0.0, "long": 3.6 + 1.2 * mini(gifts.size(), 2)})
	moving = true

## Recipes known since the last look: told once, together, and marked in the bag until he has looked at them.
static func fresh() -> void:
	var l := []
	for r in Play.known():
		if Play.S.seen.has("r_" + r.it): continue
		Play.S.seen["r_" + r.it] = 1
		l.append(r.it)
	if l.is_empty(): return
	if made_news and made_news[-1].age == 0.0 and not made_news[-1].has("feat"): l = made_news.pop_back().of + l       # not told yet: told together
	# three at most, first what a quest waits for; the rest are marked in the bag
	var open_ := Quests.open_list().map(func(q): return q.id)
	var waits := JSON.stringify(Quests.all().filter(func(q): return q.id in open_).map(func(q): return q.get("done")))
	var first := l.filter(func(k): return waits.contains("made:%s\"" % k))
	first.append_array(l.filter(func(k): return not k in first))
	var told := first.slice(0, 3)
	made_news.append({"title": ", ".join(told.map(func(k): return Play.ITEM[k].n)), "over": _where_made(told), "its": told, "of": l, "done": false, "age": 0.0, "long": 4.6 + 0.5 * (told.size() - 1)})
	moving = true
	if not Play.S.seen.has("keyTab"):
		Play.S.seen.keyTab = 1
		keys([["Tab", "your bag, and what you can craft"]])
	dirty()

## Over the news of what he can make: where, if it is one place for all of it.
static func _where_made(l: Array) -> String:
	var at := {}
	for r: Dictionary in Play.known(): if r.it in l: at[r.it] = str(r.at) if r.get("at") else ""
	var places := {}
	for k: String in at: places[at[k]] = 1
	if places.size() != 1: return "NEW TO CRAFT"
	return {"": "NEW TO CRAFT", "bench": "NEW AT A WORKBENCH", "fire": "NEW TO COOK", "loom": "NEW ON THE LOOM", "clamp": "NEW FOR THE CLAMP", "furnace": "NEW FOR THE FURNACE", "anvil": "NEW AT THE ANVIL"}[places.keys()[0]]

## Bare keys, bottom left, for so many seconds: [["Tab", "your bag"], ...].
static func keys(l: Variant, s: float = 9.0) -> void:
	told_keys = {} if l == null or l.is_empty() else {"l": l, "t": s, "age": 0.0}

## Somebody says something (null: he is done). With no name it is told, not said.
static func speech(who: Variant = null, x: Variant = null, more: Variant = false) -> void:
	if x == null: said = {}
	else: said = {"who": str(who) if who else "", "x": str(x), "more": more == true, "age": 0.0, "out": 0.0, "at": Main.it.hero.p if Main.it and Main.it.hero else Vector3.ZERO}
	if it: it.hud.words.queue_redraw()

## A painted face for the talk board and the book, where there is one: game/ui/portrait/<name>.png, small letters, the last word of the name (aslak.png for Old Aslak).
static func face(who: String) -> Texture2D:
	var k := who.to_lower().get_slice(" ", who.get_slice_count(" ") - 1)
	if who == Crafts.name_("butcher"): k = "butcher"
	if not _faces.has(k):
		var path := "res://ui/portrait/%s.png" % k
		_faces[k] = load(path) if k and ResourceLoader.exists(path) else null
	return _faces[k]

## The whole picture for a moment: "hurt", "white" (lightning).
static func flash(k: Variant, a: float = 1.0) -> void:
	flashes[k] = maxf(flashes.get(k, 0.0), a)

## A place, in the map's lettering.
static func card(t: Variant, x: Variant = null) -> void:
	cards = cards.slice(0, 1)      # the one that stands goes on and out; of those that wait only the newest, for he has left the others behind him
	if cards and cards[0].t == str(t): return
	if cards: cards[0].long = minf(cards[0].long, cards[0].age + 1.2)
	cards.append({"t": str(t), "x": str(x) if x else "", "age": 0.0, "long": 5.8 if x else 4.4})
	moving = true

static func marks() -> Array:
	return Quests.marks()

# ---- the fade ----

## Dark, then f is done, then s seconds with a word, then light again. Whatever happens f is called, once.
static func fade(f: Variant, s: float = 0.6, word: Variant = null, mist := {}) -> void:
	if it == null:
		if f is Callable and f.is_valid(): f.call()
		return
	if fading != null:       # one while another still closes: that one's deed first
		var was: Dictionary = fading
		fading = null
		if not was.done: was.f.call()
	fading = {"f": f if f is Callable else Callable(), "s": s, "word": str(word) if word else "", "t": 0.0, "done": false}
	if mist: it._clothe(mist)

func _fade(dt: float) -> void:
	if fading != null:
		fading.t += dt
		cover.visible = true
		cover.color.a = maxf(cover.color.a, smoothstep(0.0, 1.0, clampf(fading.t / DARK, 0.0, 1.0)))
		_word.text = fading.word
		_word.modulate.a = clampf((fading.t - DARK) * 3.0, 0.0, 1.0)
		if fading.t >= DARK and not fading.done:
			fading.done = true
			var q: Dictionary = fading
			if q.f.is_valid(): q.f.call()
			if fading != q: return
		if fading != null and fading.t >= DARK + fading.s:
			fading = null
			_opening = 1.0
	elif _opening > 0.0:
		_opening = maxf(0.0, _opening - dt / DARK)
		cover.color.a = smoothstep(0.0, 1.0, _opening)
		_word.modulate.a = cover.color.a
		cover.visible = _opening > 0.0

## The picture comes up out of the dark: a game begun or gone on with.
static func dawn() -> void:
	if it == null: return
	if _left_mist: it._clothe(_left_mist)
	_left_mist = {}
	it._opening = 1.0
	it.cover.color.a = 1.0
	it.cover.visible = true
	it._word.text = ""

## The world is to be set up anew (another game, the start screen): behind the dark, and light again when it stands.
## mist ({t: a name, x: the line under it}): not dark but the mist between two waters, with the name in it (crossing.gd); the new world comes out of the same.
static func leave_for(deed: Callable, mist := {}) -> void:
	fade(func():
		_left_dark = true
		_left_mist = mist
		deed.call_deferred(), 5.0, null, mist)      # after this frame, or the rest of Main's step would run in a world that is gone

## The cover is the mist, with a name in the map's lettering.
func _clothe(m: Dictionary) -> void:
	cover.material = ShaderMaterial.new()
	cover.material.shader = load("res://ui/shader/mist.gdshader")
	var s := UiSlate.on(cover, func(c: Control) -> void:
		var x := c.size.x / 2.0
		var y := c.size.y * 0.42
		UiLook.spaced(c, m.t, Vector2(x, y), 64, 11.0, Color("33291f"), UiLook.bold)
		c.draw_line(Vector2(x - 190, y + 30), Vector2(x - 14, y + 30), Color("33291f", 0.7), 1.8, true)
		c.draw_line(Vector2(x + 14, y + 30), Vector2(x + 190, y + 30), Color("33291f", 0.7), 1.8, true)
		if m.x: UiLook.write(c, m.x, Vector2(x, y + 74), 30, Color("4b4034"), UiLook.bold_italic, 0.5))
	s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

# ---- the panels ----

static func is_open() -> String: return _open

## "bag" (id: a chest), "map", "book", "menu", "title", "end". The same key shuts what it opened.
static func open(p: Variant, id: Variant = null) -> void:
	if it == null or not it.panels.has(p): return
	if _open == p:
		shut()
		return
	shut(true)
	Play.hush()
	Fight.let_go()
	if p == "bag": Main.it.hands.let_go()      # his legs go on
	else: Main.it.hands.drop()
	_open = p
	var q: UiPanel = it.panels[p]
	q.come(id)
	Snd.say({"map": "page", "book": "open", "bag": Fight._either("bag_open", "tap")}.get(p, "tap"), 0.7)
	dirty()

static func shut(quiet: Variant = false) -> void:
	if it == null or _open == "": return
	var was := _open
	_open = ""
	it.panels[was].go()
	it.tip.hide_now()
	if not quiet: Snd.say("close" if was == "book" else Fight._either("bag_shut", "tap") if was == "bag" else "tap", 0.5)
	dirty()

## Somebody's trade: rows is a Callable that gives them anew, see Ch1._swaps.
static func shop(title: Variant, sub: Variant, rows: Variant) -> void:
	if it == null: return
	it.panels.shop.deal(str(title), str(sub) if sub else "", rows)
	if _open != "shop": open("shop")

## The end of what there is.
static func ending(of := "") -> void:
	if _open != "end": open("end", of)

# ---- what of the world he has seen (src/ui/chart.gd) ----

static func fog() -> String: return UiChart.fog_text()
static func map_tick() -> void: UiChart.tick()

# ---- the pointer ----

## The mouse is a pointer now, not his eye.
static func pointing() -> bool:
	return it != null and (_open != "" and not (_open == "bag" and it.panels.bag.turning) or Builder.board_open())

func _input(e: InputEvent) -> void:
	if e is InputEventMouse: at = e.position
	var was := shift
	if e is InputEventKey and e.physical_keycode == KEY_SHIFT: shift = e.pressed
	elif e is InputEventKey or e is InputEventMouseButton and e.pressed: shift = e.shift_pressed
	if shift != was and _open == "bag": dirty()      # Make x5
	if hud and hud.mini and hud.mini.take(e): get_viewport().set_input_as_handled()

func _notification(w: int) -> void:
	if w == NOTIFICATION_APPLICATION_FOCUS_OUT: shift = false

# ---- each frame ----

static func tick(dt: float = 0.0) -> void:
	if it: it._step(dt)

func _step(dt: float) -> void:
	clock += dt
	_fade(dt)
	_news(dt)
	if not _open in ["menu", "title", "arena", "yard", "raid"]: Crafting.tick(dt)      # there the world stands still
	UiChart.tick()
	if _dirty: now()
	hud.tick(dt)
	if _open: panels[_open].tick(dt)
	elif panels.build.visible: panels.build.tick(dt)
	var buff: String = hud.over_buff(at) if pointing() else ""
	if buff: tip.show_for(UiFacts.buff(buff))
	elif _open == "" and Rest.lies() and Rest.card(): tip.show_for(Rest.card())
	tip.tick(dt)
	mark.step()
	_mouse()

func _news(dt: float) -> void:
	if not _open in ["", "bag", "shop"]: return          # told when he is back
	var held: bool = Fight.hunted(15.0) or Main.it.view.shows != null or Rite.quiet()      # the news waits until the fight is over; what has begun to show goes on
	var shown: Array = [] if _open else [cards.slice(0, 1), quest_news.slice(0, 1).filter(func(q): return q.age > 0.0 or not held), made_news.slice(0, 1).filter(func(q): return q.age > 0.0 or not held)]      # behind an open board they wait, or nobody would see them
	for l in [toasts] + shown:
		for q in l:
			q.age += dt
			if q.has("t") and q.t is float: q.t += dt
	if shown and quest_news and quest_news[0].age > 0.0 and quest_news[0].age - dt <= 0.0: Snd.say("questdone" if quest_news[0].done else "questnew", 0.8)
	toasts = toasts.filter(func(t): return toasts.any(func(q): return q.row == t.row and q.t < 3.2))
	for l in [cards, quest_news, made_news]:
		if l and l[0].age > l[0].long: l.pop_front()
	if noted:
		noted.age += dt
		if noted.age > noted.long: noted = {}
	_pieces()
	if said:
		said.age += dt
		# what somebody calls after him is over when he has gone his way
		if said.out > 0.0 or Play.talk == null and said.who and said.age > 2.4 and said.at.distance_to(Main.it.hero.p) > 5.0: said.out += dt
		if said.out > 0.3: speech(null)
	if told_keys:
		told_keys.age += dt
		if _open == "": told_keys.t -= dt
		if told_keys.t <= 0.0: told_keys = {}
	for k in flashes.keys():
		flashes[k] -= dt * {"hurt": 2.9, "white": 2.6}.get(k, 2.0)
		if flashes[k] <= 0.0: flashes.erase(k)
	var was := moving
	moving = not (toasts.is_empty() and cards.is_empty() and quest_news.is_empty() and made_news.is_empty() and noted.is_empty())
	if was and not moving: hud.news.queue_redraw()

## The board of pieces is the builder's to open and shut; its pictures are made as soon as he begins to build.
func _pieces() -> void:
	if Builder.on and not UiPieces.ready(): UiPieces.bake()
	var up: bool = Builder.on and Builder.board_open() and _open == ""
	var p: UiPanel = panels.build
	if up == p.visible: return
	if up: p.come()
	else: p.go()

var _held_at := Vector2.ZERO

## The mouse is his eye while he plays and a pointer while anything stands open. Tests leave Robin's own alone.
func _mouse() -> void:
	if Main.it.args.has("quiet"): return
	var free: bool = pointing() or not get_window().has_focus()
	var m := Input.MOUSE_MODE_VISIBLE if free else Input.MOUSE_MODE_CAPTURED
	if m == _mode and Input.mouse_mode == m: return
	var back: bool = _open == "bag" and _mode != m      # the pointer comes back to where he took hold of the world
	if back and not free: _held_at = get_window().get_mouse_position()
	_mode = m
	Input.mouse_mode = m
	if back and free and _held_at != Vector2.ZERO: get_viewport().warp_mouse(_held_at)
	if free: _held_at = Vector2.ZERO

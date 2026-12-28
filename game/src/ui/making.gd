class_name UiMaking
extends Control
## What can be made, beside the bag: the list by where it is made (what stands at hand comes first), and a card for the one chosen: its picture, what it is
## and does, what it takes. Make: a press for one, held for many. Opened at a fire (hearth) it is the cooking board, the 2D game's: only the dishes, one, five or all of one laid on at a press,
## and at the foot of the list what is over that fire, how far it has come, and what is ready to be taken (src/cooking.gd).

const W := 560.0
var LIST := 218.0           ## how wide the list is; wider on the cooking board
const PLACES := [["", "By hand", ""], ["bench", "At a workbench", "Needs a workbench"], ["fire", "Over a fire", "Needs a fire"], ["loom", "On the loom", "Needs a loom"]]

static var chosen := ""
static var amount := 1        ## how many of a dish at a press: 1, 5, 0: as many as he has enough for
const OVER := 146.0          ## how high the part about the fire is

var hearth := ""            ## the fire it was opened at; "": the board of all he can make

var list: VBoxContainer
var scroll: ScrollContainer
var card: UiSlate
var button: Button
var _rows := {}
var _sig := ""
var _held := 0.0
var _next := 0.0
var _pop := 0.0
var _many: Array[Button] = []
var _off: Button
var _take: Button
var fire: UiSlate
var breaking := ""         ## a made thing he holds over at the bench: laid here it is taken apart
var _over := -1             ## which of the costs the pointer is on

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	scroll = ScrollContainer.new()
	scroll.position = Vector2(30, 36)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	list = VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 1)
	scroll.add_child(list)
	card = UiSlate.on(self, _paint, Rect2(0, 0, 10, 10))
	card.mouse_filter = Control.MOUSE_FILTER_PASS
	button = Button.new()
	button.focus_mode = Control.FOCUS_NONE
	button.text = "Make"
	button.add_theme_font_size_override("font_size", 24)
	button.button_down.connect(_down)
	button.button_up.connect(func(): _held = -1.0)
	add_child(button)
	var group := ButtonGroup.new()
	for q: Array in [["1", 1], ["5", 5], ["All", 0]]:
		var b := UiPanel.button(self, q[0], many.bind(q[1]), "Chip")
		b.toggle_mode = true
		b.button_group = group
		_many.append(b)
	_off = UiPanel.button(self, "Take off", func(): Cooking.off(_fire(), chosen), "Chip")
	fire = UiSlate.on(self, _paint_fire, Rect2(0, 0, 10, 10))
	fire.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_take = UiPanel.button(self, "Take", func(): Cooking.take(_fire()), "Chip")
	resized.connect(_lay_out)

func _lay_out() -> void:
	LIST = 250.0 if hearth else 218.0
	scroll.size = Vector2(LIST, size.y - 72.0 - (OVER if hearth else 0.0))
	fire.position = Vector2(28.0, size.y - 36.0 - OVER)
	fire.size = Vector2(LIST + 6.0, OVER)
	_take.position = Vector2(LIST + 28.0 - 92.0, size.y - 34.0 - OVER + 2.0)
	_take.size = Vector2(88.0, 32.0)
	for i in 3:
		_many[i].position = Vector2(LIST + 50.0 + i * 54.0, size.y - 128.0)
		_many[i].size = Vector2(48.0, 32.0)
	_off.position = Vector2(size.x - 28.0 - 104.0, size.y - 128.0)
	_off.size = Vector2(104.0, 32.0)
	card.position = Vector2(LIST + 50.0, 28.0)
	card.size = Vector2(size.x - LIST - 78.0, size.y - 130.0 - (36.0 if _cooks() else 0.0))
	button.position = Vector2(LIST + 50.0, size.y - 88.0)
	button.size = Vector2(size.x - LIST - 78.0, 58.0)

var laid := Callable()

func _gui_input(e: InputEvent) -> void:
	if breaking and e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: laid.call()

func _draw() -> void:
	UiLook.board(self, Rect2(Vector2.ZERO, size))
	if hearth:
		var w := UiLook.wide("Cooking", 22, UiLook.bold) + 44.0
		UiLook.nine(self, "plaque", Rect2(size.x / 2.0 - w / 2.0, -17.0, w, 40.0))
		UiLook.write(self, "Cooking", Vector2(size.x / 2.0, 10.5), 22, UiLook.GOLD, UiLook.bold, 0.5)
	UiLook.nine(self, "well", Rect2(24, 28, LIST + 14.0, size.y - 56.0))

static func place_of(r: Dictionary) -> String: return str(r.at) if r.get("at") else ""

## What he knows how to make, and which of the places are at hand: asked once for every time the boards are drawn anew.
static var _known: Array = []
static var _by_it := {}
static var _here := {}

static func look(only := false) -> void:
	_known = Cooking.dishes() if only else Play.known()
	_by_it = {}
	for r in _known: if not _by_it.has(r.it): _by_it[r.it] = r
	for q in PLACES: _here[q[0]] = q[0] == "" or Play.by_what({"at": q[0]})

static func by(r: Dictionary) -> bool: return _here.get(place_of(r), true)

static func recipe(it: String) -> Variant: return _by_it.get(it)

func enter() -> void:
	look(hearth != "")
	_held = -1.0
	refresh()
	# what is new, or can be made where he stands, comes before what he looked at last time in another place
	var r = recipe(chosen)
	if r == null or not by(r) or not Play.can(r.c):
		var best := ""
		for q in _in_order():
			if best == "" and by(q) and Play.can(q.c): best = q.it
		if best and (r == null or not by(r)): choose(best)
	if recipe(chosen) == null and _known: choose(_in_order()[0].it)

func leave() -> void:
	_held = -1.0
	for r in _known:
		if Play.S.seen.get("r_" + r.it, 0) == 1: Play.S.seen["r_" + r.it] = 2

func _in_order() -> Array:
	var o := []
	for q in _places(): o.append_array(_known.filter(func(r): return place_of(r) == q[0]))
	return o

func _places() -> Array:
	var near := PLACES.filter(func(q): return q[0] != "" and _here.get(q[0]))
	return near + PLACES.filter(func(q): return not q in near)

func refresh() -> void:
	look(hearth != "")
	var sig := hearth
	for r in _in_order(): sig += r.it + ","
	for q in _places(): sig += q[0] + str(_here[q[0]])
	if sig != _sig:
		_sig = sig
		_fill()
	for it in _rows:
		var row: UiRow = _rows[it]
		var r: Dictionary = recipe(it)
		row.set_pressed_no_signal(it == chosen)
		row.set_faint(not by(r) or not Play.can(r.c))
		row.fresh = Play.S.seen.get("r_" + it, 0) == 1
		row.queue_redraw()
	var c = recipe(chosen)
	button.visible = c != null
	var cooks := _cooks()
	for i in 3:
		_many[i].visible = cooks and breaking == ""
		_many[i].set_pressed_no_signal([1, 5, 0][i] == amount)
	_off.visible = cooks and breaking == "" and Cooking.left(_fire(), chosen) > 0
	fire.visible = hearth != ""
	_take.visible = hearth != "" and Cooking.ready(hearth) > 0
	_take.text = "Take %d" % Cooking.ready(hearth) if _take.visible else ""
	_lay_out()
	fire.queue_redraw()
	if c:
		var here := by(c)
		button.disabled = not here or not Play.can(c.c)
		button.text = _needs(c) if not here else "Make" if not cooks else "Cook" if so_many(c) == 1 else "Cook %d" % so_many(c)
	card.queue_redraw()

## The dish chosen can be laid over the fire he stands at.
func _cooks() -> bool:
	var r: Variant = recipe(chosen)
	return r != null and r.get("at") == "fire" and by(r)

func _fire() -> String:
	if hearth: return hearth
	var f: Variant = Play.by_fire()
	return f.id if f != null else ""

func many(n: int) -> void:
	amount = n
	refresh()

## How many a press lays on: what he chose, or as many as he has enough for; for the price at least one.
static func so_many(r: Dictionary) -> int:
	if r.get("at") != "fire" or not by(r): return 1
	return clampi(Cooking.most(r), 1, amount if amount else 20)

func _paint_fire(c: Control) -> void:
	c.draw_line(Vector2(8, 0), Vector2(c.size.x - 8, 0), Color(1.0, 0.88, 0.66, 0.18), 1.0)
	var q := Cooking.rows(hearth)
	UiLook.write(c, "Over the fire" if q else "Nothing over the fire", Vector2(12, 24), 17, UiLook.DIM, UiLook.italic)
	var first := maxi(0, q.size() - 2)
	for i in range(first, q.size()):
		var y := 58.0 + (i - first) * 50.0
		UiLook.draw_icon(c, q[i].it, Vector2(32, y), 40.0)
		how_far(c, hearth, q[i], Rect2(60, y + 6.0, c.size.x - 76.0, 7.0))
		UiLook.write(c, "%d/%d" % [int(q[i].n), int(q[i].of)], Vector2(60, y - 1.0), 18, UiLook.GOLD if q[i].n == q[i].of else UiLook.BRIGHT, UiLook.bold)

## How far a dish over a fire has come: the whole of it, the one getting done in a lighter tone.
static func how_far(c: CanvasItem, id: String, r: Dictionary, box: Rect2) -> void:
	c.draw_rect(box.grow(1.5), Color(0.07, 0.04, 0.03, 0.85))
	var one := box.size.x / float(r.of)
	c.draw_rect(Rect2(box.position, Vector2(one * r.n, box.size.y)), Color("94bb60"))
	if r.n < r.of and is_same(r, Cooking.now(id)): c.draw_rect(Rect2(box.position + Vector2(one * r.n, 0), Vector2(one * clampf(Play.S.cook[id].t / Cooking.EACH, 0.0, 1.0), box.size.y)), Color("e8b23c"))

func _needs(r: Dictionary) -> String:
	for q in PLACES:
		if q[0] == place_of(r): return q[2]
	return "Make"

func _fill() -> void:
	for c in list.get_children():
		list.remove_child(c)
		c.queue_free()
	_rows = {}
	for q in _places():
		var of: Array = _known.filter(func(r): return place_of(r) == q[0])
		if of.is_empty(): continue
		var here: bool = _here[q[0]]
		if list.get_child_count(): UiPanel.gap(list, 0, 8)
		if hearth == "":
			var l := UiPanel.label(list, "   " + q[1], "Group")
			if not here: l.modulate = Color(1, 1, 1, 0.55)
		for r in of:
			var row := UiRow.make(list, Play.ITEM[r.it].n, r.it)
			row.pressed.connect(choose.bind(r.it))
			_rows[r.it] = row

func choose(it: String) -> void:
	chosen = it
	if Play.S.seen.get("r_" + it, 0) == 1: Play.S.seen["r_" + it] = 2
	_pop = 0.0
	Snd.say("tap", 0.45)
	refresh()

func _down() -> void:
	_held = 0.0
	_next = 0.42
	_make()

func _make() -> void:
	var r = recipe(chosen)
	if r and (Cooking.lay(_fire(), r, so_many(r)) > 0 if _cooks() else Play.make(r)):
		_pop = 1.0
		refresh()
	else:
		_held = -1.0
		if r and by(r) and not Play.can(r.c): UI.lack(r.c)

func tick(dt: float) -> void:
	if _held >= 0.0:
		_held += dt
		if _held >= _next:
			_next = _held + maxf(0.07, 0.20 - _held * 0.03)
			_make()
	if fire.visible and Cooking.now(hearth) != null: fire.queue_redraw()
	if _pop > 0.0:
		_pop = maxf(0.0, _pop - dt * 4.0)
		card.queue_redraw()
	var was := _over
	_over = -1
	var r = recipe(chosen)
	if r and visible:
		var m := card.get_local_mouse_position()
		var i := 0
		for k in r.c:
			if _socket(i, r.c.size()).has_point(m):
				_over = i
				UI.it.tip.show_for(UiBag.about(k))
			i += 1
	if was != _over: card.queue_redraw()

func _socket(i: int, of: int) -> Rect2:
	var one := minf(74.0, (card.size.x - 12.0) / of)
	return Rect2(card.size.x / 2.0 + (i - of / 2.0) * one + 6.0, card.size.y - 112.0 + (74.0 - one) / 2.0, one - 12.0, one - 12.0)

## What a made thing gives back when it is taken apart; nothing if it is not of that kind.
static func gives_back(it: String) -> Dictionary:
	var o := {}
	if Play.ITEM[it].has("food"): return o
	for r in Play.RECIPES:
		if r.it != it or r.get("n", 1) > 1: continue
		for k in r.c:
			if int(r.c[k] / 2): o[k] = int(r.c[k] / 2)
		break
	return o

func hold(it: String) -> void:
	if it == breaking: return
	breaking = it
	button.visible = it == "" and recipe(chosen) != null
	card.queue_redraw()

func _paint_apart(c: Control) -> void:
	var S := c.size
	var mid := S.x / 2.0
	c.draw_rect(Rect2(Vector2.ZERO, S).grow(-14.0), Color(UiLook.RUBRIC, 0.55), false, 2.0)
	UiLook.write(c, "Take apart", Vector2(mid, 84.0), 29, UiLook.INK, UiLook.bold, 0.5)
	UiLook.picture(c, UiLook.icon(breaking), Vector2(mid, 190.0), 118.0, Color(1, 1, 1, 0.55))
	var got := gives_back(breaking)
	var i := 0
	for k in got:
		var r := _socket(i, got.size())
		UiLook.nine(c, "slot", r)
		UiLook.draw_icon(c, k, r.get_center(), 46.0)
		UiLook.write(c, str(got[k]), r.end - Vector2(5, 6), 18, UiLook.BRIGHT, UiLook.bold, 1.0, 2.0)
		i += 1

func _paint(c: Control) -> void:
	var S := c.size
	UiLook.box_on(c.get_canvas_item(), Rect2(Vector2.ZERO, S), "vellum", "card", false)
	if breaking:
		_paint_apart(c)
		return
	var r = recipe(chosen)
	if r == null: return
	var I: Dictionary = Play.ITEM[r.it]
	var mid := S.x / 2.0
	var big := 104.0 if _cooks() else 140.0      # its picture; a dish's leaves room for how many
	UiLook.nine(c, "plate", Rect2(mid - big / 2.0, 26.0, big, big))
	UiLook.picture(c, UiLook.icon(r.it), Vector2(mid, 28.0 + big / 2.0), big * 0.84, Color(0.23, 0.16, 0.10, 0.16))
	UiLook.picture(c, UiLook.icon(r.it), Vector2(mid, 26.0 + big / 2.0), big * 0.84 * (1.0 + 0.14 * _pop))
	if r.get("n", 1) > 1: UiLook.write(c, "x %d" % int(r.n), Vector2(mid + 62.0, 158.0), 22, UiLook.INK, UiLook.bold, 1.0, 2.5, Color("efe2c4"))
	var y := 62.0 + big
	UiLook.write(c, I.n, Vector2(mid, y), 29, UiLook.INK, UiLook.bold, 0.5)
	c.draw_line(Vector2(mid - 90, y + 14), Vector2(mid - 9, y + 14), Color(UiLook.INK, 0.45), 1.0, true)
	c.draw_line(Vector2(mid + 9, y + 14), Vector2(mid + 90, y + 14), Color(UiLook.INK, 0.45), 1.0, true)
	c.draw_colored_polygon([Vector2(mid, y + 9), Vector2(mid + 5, y + 14), Vector2(mid, y + 19), Vector2(mid - 5, y + 14)], UiLook.RUBRIC)
	y += 24.0
	var words: String = Text.file("ui").get("item." + r.it, I.get("t", ""))
	if words:
		var h := UiLook.italic.get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_CENTER, S.x - 44.0, 20).y
		c.draw_multiline_string(UiLook.italic, Vector2(22, y + 20.0), words, HORIZONTAL_ALIGNMENT_CENTER, S.x - 44.0, 20, -1, UiLook.SOFT)
		y += h + 10.0
	for l in UiBag.numbers(r.it):
		y += 25.0
		UiLook.write(c, l[0], Vector2(mid, y), 20, l[1], UiLook.medium, 0.5)
	var has := Play.count(r.it)
	if has: UiLook.write(c, "You have %d" % has, Vector2(mid, S.y - 130.0), 17, UiLook.SOFT, UiLook.italic, 0.5)
	var i := 0
	var n := so_many(r)
	for k in r.c:
		var q := _socket(i, r.c.size())
		var got := Play.count(k)
		var ok: bool = got >= r.c[k] * n
		UiLook.nine(c, "slot_over" if i == _over else "slot", q)
		UiLook.draw_icon(c, k, q.get_center(), q.size.x * 0.77, Color.WHITE if ok else Color(1, 1, 1, 0.6))
		UiLook.write(c, "%d/%d" % [mini(got, 999), int(r.c[k]) * n], Vector2(q.get_center().x, q.end.y + 24.0), 20, UiLook.INK if ok else UiLook.RUBRIC, UiLook.bold, 0.5)
		i += 1

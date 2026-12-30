class_name UiMaking
extends Control
## The crafting board, as the 2D game's (Robin, 2026-12-28: "The crafting needs to be updated also, from the 2D version. Cause its lacking lots of stuff from there, like crafting time, info about the items"):
## at the left what he can craft; at the right the one chosen: its picture, where and how long it is made, what it is, its numbers beside those of what he has now, what it takes, and the
## button that makes it, one or with Shift five, and fills while he is at it (src/crafting.gd).
## It is always about one place (Robin, 2026-12-29: "it should always only show by hand, not the other menus from other crafting sources"): the flap Craft of the Tab screen about his own hands (at = ""); opened
## with E at a workbench, a loom, a clamp, a furnace or an anvil about that thing and nothing else (at = "bench" and so on), with its name over it; and at a fire (hearth) it is the cooking board: only the
## dishes, one, five or all of one laid on at a press, and at the foot of the list what is over that fire (src/cooking.gd).

const W := 640.0
var LIST := 246.0           ## how wide the list is
const PLACES := [["", "Craft", "", "Made by hand"], ["bench", "Workbench", "Needs a workbench", "Made at a workbench"], ["fire", "Cooking", "Needs a fire", "Cooked over a fire"], ["loom", "Loom", "Needs a loom", "Woven on a loom"],
	["clamp", "Charcoal clamp", "Needs a charcoal clamp", "Burnt in a clamp"], ["furnace", "Furnace", "Needs a furnace", "Smelted in a furnace"], ["anvil", "Anvil", "Needs an anvil", "Forged at an anvil"]]      ## a recipe's place, its name over the board, what the button says when it is not at hand, and how the thing is made
const FOOT := 40.0          ## how high the line with the tick box is

static var chosen := ""
static var amount := 1        ## how many of a dish at a press: 1, 5, 0: as many as he has enough for
const OVER := 146.0          ## how high the part about the fire is

var hearth := ""            ## the fire it was opened at, or ""
var at := ""                ## the place it is about: "" his own hands

var list: VBoxContainer
var scroll: ScrollContainer
var card: UiSlate
var button: Button
var only: UiTick
var pin: Button
var _rows := {}
var _sig := ""
var _pop := 0.0
var _many: Array[Button] = []
var _off: Button
var _take: Button
var fire: UiSlate
var _hues: Array[Button] = []      ## the colours or the patterns of what is chosen, when it can be dyed or painted
var breaking := ""         ## a made thing he holds over at the bench: laid here it is taken apart
var _over := -1             ## which of the costs the pointer is on
var _was_making := false
const COURSES := [["food", "Food"], ["drink", "Drink"]]      ## what stands over the dishes (Robin, 2026-12-30: "Sort the food by Food and Drink in the cooking menu so theres two different filters. Also, sort them by name")
const TABS := 40.0
var course := "food"
var _courses: Array[Button] = []

static func course_of(it: String) -> String: return "drink" if Meals.drinks(it) else "food"

func _turn_course(k: String) -> void:
	course = k
	refresh()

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
	button.text = "Craft"
	button.add_theme_font_size_override("font_size", 24)
	button.pressed.connect(_make)
	button.draw.connect(_paint_button)
	add_child(button)
	only = UiTick.make(self, "Only what I can craft now", func() -> bool: return UI.choices.only_now, func(on: bool) -> void:
		UI.choices.only_now = on
		UI.save_settings()
		refresh())
	pin = UiPanel.button(self, "", _pin, "Bare")
	pin.size = Vector2(34, 34)
	pin.draw.connect(func() -> void: draw_pin(pin, Vector2(17, 17), Play.S.slips.has(chosen), pin.is_hovered()))
	var group := ButtonGroup.new()
	for q: Array in [["1", 1], ["5", 5], ["All", 0]]:
		var b := UiPanel.button(self, q[0], many.bind(q[1]), "Chip")
		b.toggle_mode = true
		b.button_group = group
		_many.append(b)
	var both := ButtonGroup.new()
	for q: Array in COURSES:
		var b := UiPanel.button(self, q[1], _turn_course.bind(q[0]), "Chip")
		b.toggle_mode = true
		b.button_group = both
		b.draw.connect(_paint_course.bind(b, q[0]))
		_courses.append(b)
	_off = UiPanel.button(self, "Take off", func(): Cooking.off(_fire(), chosen), "Chip")
	for i in 10:
		var b := UiPanel.button(self, "", func() -> void: hue(_tones()[i]), "Bare")
		b.name = "hue%d" % i
		b.size = Vector2(30, 32)
		b.draw.connect(_paint_hue.bind(b, i))
		_hues.append(b)
	fire = UiSlate.on(self, _paint_fire, Rect2(0, 0, 10, 10))
	fire.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_take = UiPanel.button(self, "Take", func(): Cooking.take(_fire()), "Chip")
	resized.connect(_lay_out)

func _lay_out() -> void:
	var tabs := TABS if at == "fire" else 0.0
	scroll.position.y = 36.0 + tabs
	scroll.size = Vector2(LIST, size.y - 72.0 - tabs - (OVER if hearth else FOOT))
	for i in 2:
		_courses[i].position = Vector2(32.0 + i * (LIST + 4.0) / 2.0, 35.0)
		_courses[i].size = Vector2((LIST - 4.0) / 2.0, 32.0)
	only.position = Vector2(32.0, size.y - 36.0 - FOOT + 6.0)
	only.size = Vector2(LIST, FOOT - 6.0)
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
	card.size = Vector2(size.x - LIST - 78.0, size.y - 130.0 - (36.0 if _cooks() or _tones() else 0.0))
	for i in 10: _hues[i].position = Vector2(LIST + 50.0 + (size.x - LIST - 78.0) / 2.0 + (i - _tones().size() / 2.0) * 31.0, size.y - 128.0)
	button.position = Vector2(LIST + 50.0, size.y - 88.0)
	button.size = Vector2(size.x - LIST - 78.0, 58.0)
	pin.position = card.position + Vector2(card.size.x - 48.0, 12.0)

var laid := Callable()

func _gui_input(e: InputEvent) -> void:
	if breaking and e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: laid.call()

func _draw() -> void:
	UiBag._lay_board(self, "make", Rect2(Vector2.ZERO, size))
	if at:
		var over := title(at)
		var w := UiLook.wide(over, 22, UiLook.bold) + 44.0
		UiLook.nine(self, "plaque", Rect2(size.x / 2.0 - w / 2.0, -17.0, w, 40.0))
		UiLook.write(self, over, Vector2(size.x / 2.0, 10.5), 22, UiLook.GOLD, UiLook.bold, 0.5)
	UiLook.nine(self, "well", Rect2(24, 28, LIST + 14.0, size.y - 56.0))
	if hearth == "": draw_line(Vector2(34, size.y - 34.0 - FOOT), Vector2(LIST + 28.0, size.y - 34.0 - FOOT), Color(1.0, 0.88, 0.66, 0.18), 1.0)

static func place_of(r: Dictionary) -> String: return str(r.at) if r.get("at") else ""

static func title(place: String) -> String:
	for q: Array in PLACES: if q[0] == place: return q[1]
	return ""

## What he knows how to make there, and which of the places are at hand: asked once for every time the boards are drawn anew.
static var _known: Array = []
static var _by_it := {}
static var _here := {}

static func of(place: String) -> Array:
	return Cooking.dishes() if place == "fire" else Play.known().filter(func(r: Dictionary) -> bool: return place_of(r) == place)

func look() -> void:
	_known = of(at)
	_by_it = {}
	for r in _known: if not _by_it.has(r.it): _by_it[r.it] = r
	for q in PLACES: _here[q[0]] = q[0] == "" or Play.by_what({"at": q[0]})

## Something new to make at that place, not looked at yet: a mark on the flap, and on what E says at a bench.
static func news(place: String) -> bool: return of(place).any(func(r: Dictionary) -> bool: return Play.S.seen.get("r_" + r.it, 0) == 1)

static func by(r: Dictionary) -> bool: return _here.get(place_of(r), true)

static func recipe(it: String) -> Variant: return _by_it.get(it)

## What he is making just now, or null.
static func under_way() -> Variant: return Crafting.job.r if Crafting.job else null

func enter() -> void:
	look()
	only.show_now()
	refresh()
	if under_way() and _by_it.has(under_way().it):
		choose(under_way().it, true)
		return
	# what is new, or what he has enough for, comes before what he looked at last time in another place
	var r: Variant = recipe(chosen)
	if r == null or not Play.can(r.c):
		for q: Dictionary in _known:
			if Play.can(q.c) and r == null: return choose(q.it, true)

func leave() -> void:
	for r in _known:
		if Play.S.seen.get("r_" + r.it, 0) == 1: Play.S.seen["r_" + r.it] = 2

static func now(r: Dictionary) -> bool: return by(r) and Play.can(r.c) or under_way() != null and under_way().it == r.it

func _listed() -> Array:
	if at == "fire":
		var L := _known.filter(func(r: Dictionary) -> bool: return course_of(r.it) == course)
		L.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return str(Play.ITEM[a.it].n).naturalnocasecmp_to(Play.ITEM[b.it].n) < 0)
		return L
	return _known.filter(now) if hearth == "" and UI.choices.only_now else _known

## Something new among the dishes he does not look at: a small gold point on that button.
func _paint_course(b: Button, k: String) -> void:
	if k != course and _known.any(func(r: Dictionary) -> bool: return course_of(r.it) == k and Play.S.seen.get("r_" + r.it, 0) == 1): b.draw_circle(Vector2(b.size.x - 12.0, 11.0), 4.0, UiLook.GOLD, true, -1.0, true)

func refresh() -> void:
	look()
	if at == "fire" and not _known.any(func(r: Dictionary) -> bool: return course_of(r.it) == course): course = "drink" if course == "food" else "food"
	for i in 2:
		_courses[i].visible = at == "fire"
		_courses[i].set_pressed_no_signal(COURSES[i][0] == course)
		_courses[i].queue_redraw()
	var sig := hearth + "|" + at + "|"
	for r: Dictionary in _listed(): sig += r.it + ","
	if sig != _sig:
		_sig = sig
		_fill()
	if not _rows.has(chosen) and not _rows.is_empty(): chosen = _rows.keys()[0]
	for it: String in _rows:
		var row: UiRow = _rows[it]
		row.set_pressed_no_signal(it == chosen)
		row.set_faint(not now(recipe(it)))
		row.fresh = Play.S.seen.get("r_" + it, 0) == 1
		row.queue_redraw()
	var c: Variant = recipe(chosen) if _rows else null
	var cooks := _cooks()
	button.visible = c != null and breaking == ""
	pin.visible = c != null and breaking == "" and not cooks
	only.visible = hearth == ""
	for i in 3:
		_many[i].visible = cooks and breaking == ""
		_many[i].set_pressed_no_signal([1, 5, 0][i] == amount)
	for i in 10:
		_hues[i].visible = i < _tones().size()
		_hues[i].queue_redraw()
	_off.visible = cooks and breaking == "" and Cooking.left(_fire(), chosen) > 0
	fire.visible = hearth != ""
	_take.visible = hearth != "" and Cooking.ready(hearth) > 0
	_take.text = "Take %d" % Cooking.ready(hearth) if _take.visible else ""
	_lay_out()
	fire.queue_redraw()
	if c:
		var n := so_many(c)
		var here := by(c)
		button.disabled = under_way() == null and (not here or not Play.can(c.c))
		button.text = "Cancel" if under_way() else _needs(c) if not here else ("Cook" if cooks else "Craft") + ("" if n == 1 else " %d" % n if cooks else " x%d" % n)
	card.queue_redraw()
	button.queue_redraw()
	queue_redraw()

## The dish chosen can be laid over the fire he stands at.
func _cooks() -> bool:
	var r: Variant = recipe(chosen)
	return r != null and r.get("at") == "fire" and by(r)

## What the chosen thing can be painted or dyed: the shield's patterns, the dyer's colours. Free, and where there is a bench or a loom; what he has already takes the new colour at once.
func _tones() -> Array:
	if hearth or breaking or _rows.is_empty() or not (_here.get("bench") or _here.get("loom") or _here.get("anvil")): return []
	return Goods.PAINTS.keys() if chosen in Goods.PAINTED else Garb.DYES.keys() if Garb.can_dye(chosen) else []

func _tone() -> String: return Play.S.get("paint", "whirl") if chosen in Goods.PAINTED else Garb.dyed(chosen)

func hue(k: String) -> void:
	if chosen in Goods.PAINTED: Play.S.paint = k
	else: Play.S.get_or_add("dye", {})[chosen] = k
	Snd.say("lay", 0.35, 1.2)
	Play.wear()
	UI.dirty()
	refresh()

func _paint_hue(b: Button, i: int) -> void:
	var T := _tones()
	if i >= T.size(): return
	var mid := Vector2(15, 16)
	var on: bool = T[i] == _tone()
	if on or b.is_hovered(): b.draw_circle(mid, 15.0, UiLook.GOLD if on else Color(UiLook.GOLD, 0.45), true, -1.0, true)
	if chosen in Goods.PAINTED: UiLook.picture(b, UiLook.icon("paint_" + T[i]), mid, 28.0)
	else:
		b.draw_circle(mid, 12.6, UiLook.INK, true, -1.0, true)
		b.draw_circle(mid, 11.2, Garb.colour(T[i]), true, -1.0, true)
	if b.is_hovered(): UI.it.tip.show_for({"name": Goods.PAINTS[T[i]] if chosen in Goods.PAINTED else Garb.DYES[T[i]][0]})

func _fire() -> String:
	if hearth: return hearth
	var f: Variant = Play.by_fire()
	return f.id if f != null else ""

func many(n: int) -> void:
	amount = n
	refresh()

## How many a press makes or lays on: with Shift five; of a dish what he chose, or as many as he has enough for; for the price at least one.
static func so_many(r: Dictionary) -> int:
	if r.get("at") != "fire": return Crafting.many(r, UI.shift)
	if not by(r): return 1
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
	return "Craft"

func _fill() -> void:
	for c in list.get_children():
		list.remove_child(c)
		c.queue_free()
	_rows = {}
	for r: Dictionary in _listed():
		var row := UiRow.make(list, Play.ITEM[r.it].n, r.it)
		row.pressed.connect(choose.bind(r.it))
		_rows[r.it] = row

func choose(it: String, quiet := false) -> void:
	chosen = it
	if at == "fire" and it: course = course_of(it)
	if Play.S.seen.get("r_" + it, 0) == 1: Play.S.seen["r_" + it] = 2
	_pop = 0.0
	if not quiet: Snd.say("tap", 0.45)
	refresh()

func _make() -> void:
	if under_way():
		Crafting.stop()
		return
	var r: Variant = recipe(chosen)
	if r and (Cooking.lay(_fire(), r, so_many(r)) > 0 if _cooks() else Crafting.begin(r, so_many(r))):
		_pop = 1.0 if _cooks() else 0.0
		refresh()
	elif r and by(r) and not Play.can(r.c): UI.lack(r.c)

func tick(dt: float) -> void:
	if fire.visible and Cooking.now(hearth) != null: fire.queue_redraw()
	if under_way(): button.queue_redraw()
	if _was_making and under_way() == null and Play.S.making.is_empty(): _pop = 1.0
	_was_making = under_way() != null
	if _pop > 0.0:
		_pop = maxf(0.0, _pop - dt * 4.0)
		card.queue_redraw()
	var was := _over
	_over = -1
	var r: Variant = recipe(chosen)
	if r and visible and breaking == "" and _rows:
		var m := card.get_global_transform().affine_inverse() * UI.at
		var i := 0
		for k in r.c:
			if _socket(i, r.c.size()).has_point(m):
				_over = i
				UI.it.tip.show_for(UiBag.about(k))
			i += 1
		if pin.visible and pin.is_hovered(): UI.it.tip.show_for({"name": "Take it down" if Play.S.slips.has(chosen) else "Pin it up", "sub": "What it takes stays in the corner while you gather."})
	if was != _over: card.queue_redraw()

func _socket(i: int, of: int) -> Rect2:
	var one := minf(74.0, (card.size.x - 12.0) / of)
	return Rect2(card.size.x / 2.0 + (i - of / 2.0) * one + 6.0, card.size.y - 104.0 + (74.0 - one) / 2.0, one - 12.0, one - 12.0)

# ---- slips: what a thing takes, pinned up on the glass (three at most, the oldest let go), drawn by Hud ----

func _pin() -> void:
	var l: Array = Play.S.slips
	if l.has(chosen): l.erase(chosen)
	else:
		l.append(chosen)
		while l.size() > 3: l.pop_front()
	UI.dirty()

## A hand-forged nail: lying loose, or driven in, when only its head is seen.
static func draw_pin(c: CanvasItem, at: Vector2, on: bool, hot := false) -> void:
	if on:
		c.draw_circle(at + Vector2(1, 2), 7.6, Color(0.1, 0.06, 0.03, 0.35), true, -1.0, true)
		var head := PackedVector2Array()
		for i in 8: head.append(at + Vector2.from_angle(i * TAU / 8.0 + 0.2) * (7.4 if i % 2 else 6.6))
		c.draw_colored_polygon(head, Color("221a15"))
		for i in 8: head[i] = at + (head[i] - at) * 0.76
		c.draw_colored_polygon(head, Color("7d7468") if hot else Color("665d53"))
		c.draw_colored_polygon(PackedVector2Array([at, head[4], head[5], head[6]]), Color("a69c8c"))
		return
	c.draw_set_transform(at, 0.72)
	var iron := Color("8a8072") if hot else Color("6e665b")
	c.draw_colored_polygon(PackedVector2Array([Vector2(-3.4, -7), Vector2(3.4, -7), Vector2(0.9, 13.5), Vector2(-0.9, 13.5)]), Color("221a15"))
	c.draw_colored_polygon(PackedVector2Array([Vector2(-7.6, -12), Vector2(7.6, -12), Vector2(6.6, -6), Vector2(-6.6, -6)]), Color("221a15"))
	c.draw_colored_polygon(PackedVector2Array([Vector2(-1.8, -6), Vector2(1.8, -6), Vector2(0.2, 11), Vector2(-0.2, 11)]), iron)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-6, -10.6), Vector2(6, -10.6), Vector2(5.2, -7.4), Vector2(-5.2, -7.4)]), iron)
	c.draw_line(Vector2(-5.4, -10.2), Vector2(5.4, -10.2), Color("bdb3a2"), 1.0, true)
	c.draw_set_transform(Vector2.ZERO)

## The button fills while he is at it, and tells what he makes if it is not what he looks at.
func _paint_button() -> void:
	if under_way() == null: return
	var r := Rect2(Vector2.ZERO, button.size).grow(-6.0)
	var w := r.size.x * Crafting.far()
	button.draw_rect(Rect2(r.position, Vector2(w, r.size.y)), Color(UiLook.OCHRE, 0.30))
	button.draw_line(r.position + Vector2(w, 0), r.position + Vector2(w, r.size.y), UiLook.GOLD, 2.0)
	UiLook.draw_icon(button, under_way().it, Vector2(38.0, button.size.y / 2.0), 40.0)
	if Crafting.job.n > 1: UiLook.write(button, "x%d" % Crafting.job.n, Vector2(button.size.x - 20.0, button.size.y / 2.0 + 7.0), 20, UiLook.CREAM, UiLook.bold, 1.0)

## What a made thing gives back when it is taken apart; nothing if it is not of that kind.
static func gives_back(it: String) -> Dictionary:
	return Crafting.gives_back(it)

func hold(it: String) -> void:
	if it == breaking: return
	breaking = it
	refresh()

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
	var mid := S.x / 2.0
	var r: Variant = recipe(chosen) if _rows else null
	if r == null:
		c.draw_multiline_string(UiLook.italic, Vector2(34, S.y * 0.42), "Nothing here for what you carry." if UI.choices.only_now and _known else "Nothing yet. It comes with what you find.", HORIZONTAL_ALIGNMENT_CENTER, S.x - 68.0, 21, -1, UiLook.SOFT)
		return
	var n := so_many(r)
	var big := 84.0      # its picture
	UiLook.nine(c, "plate", Rect2(mid - big / 2.0, 20.0, big, big))
	UiLook.picture(c, UiLook.icon(r.it), Vector2(mid, 22.0 + big / 2.0), big * 0.84, Color(0.23, 0.16, 0.10, 0.16))
	UiLook.picture(c, UiLook.icon(r.it), Vector2(mid, 20.0 + big / 2.0), big * 0.84 * (1.0 + 0.14 * _pop))
	var gets := int(r.get("n", 1)) * n
	if gets > 1: UiLook.write(c, "x %d" % gets, Vector2(mid + big / 2.0 + 10.0, 14.0 + big), 22, UiLook.INK, UiLook.bold)
	var has := Play.count(r.it)
	if has: UiLook.write(c, "you have %d" % has, Vector2(18.0, 36.0), 16, UiLook.SOFT, UiLook.italic)
	var y := 50.0 + big
	UiLook.write(c, Play.ITEM[r.it].n, Vector2(mid, y), 28, UiLook.INK, UiLook.bold, 0.5)
	y += 21.0
	var secs := "%s s" % UiFacts._n(Cooking.EACH * n if place_of(r) == "fire" else Crafting.seconds(r, n))
	var where := "%s, %s" % [PLACES.filter(func(q: Array) -> bool: return q[0] == place_of(r))[0][3], secs]
	UiLook.write(c, where, Vector2(mid, y), 17, UiLook.RUBRIC if not by(r) else UiLook.SOFT, UiLook.medium, 0.5)
	y += 13.0
	c.draw_line(Vector2(mid - 90, y), Vector2(mid - 9, y), Color(UiLook.INK, 0.45), 1.0, true)
	c.draw_line(Vector2(mid + 9, y), Vector2(mid + 90, y), Color(UiLook.INK, 0.45), 1.0, true)
	c.draw_colored_polygon([Vector2(mid, y - 5), Vector2(mid + 5, y), Vector2(mid, y + 5), Vector2(mid - 5, y)], UiLook.RUBRIC)
	y += 8.0
	for l: String in UiLook.evenly(UiFacts.words(r.it), S.x - 40.0, 19, UiLook.italic):
		y += 22.0
		UiLook.write(c, l, Vector2(mid, y - 3.0), 19, UiLook.INK, UiLook.italic, 0.5)
	var f := UiFacts.of(r.it)
	y += 4.0 if f.now else 10.0
	UiFacts.draw(c, f, 24.0, y, S.x - 48.0)
	var i := 0
	for k: String in r.c:
		var q := _socket(i, r.c.size())
		var got := Play.count(k)
		var ok: bool = got >= r.c[k] * n
		UiLook.nine(c, "slot_over" if i == _over else "slot", q)
		UiLook.draw_icon(c, k, q.get_center(), q.size.x * 0.77, Color.WHITE if ok else Color(1, 1, 1, 0.6))
		UiLook.write(c, "%d/%d" % [mini(got, 999), int(r.c[k]) * n], Vector2(q.get_center().x, q.end.y + 23.0), 20, UiLook.INK if ok else UiLook.RUBRIC, UiLook.bold, 0.5)
		i += 1

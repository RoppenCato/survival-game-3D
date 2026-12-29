class_name UiBag
extends UiPanel
## The Tab screen, laid out as the 2D game's (Robin, 2026-12-28: "more like it was in the 2D version, with menus on the sides. And you should be able to move around while in the menu"):
## at the left he himself with what he wears, or his numbers (two flaps under the board), and the bag below; at the right, under the small map, what can be made here, or the chest he stands at.
## Each board is a thing: he stands in a carved doorway of oak with what he wears let into it, the bag is a sewn satchel with a belt across for the six at hand, a chest is seen from above
## (Robin, the same day: "The Bag and Character Panel needs updating so it looks better. It looks to plain and "AI" right now"). They are cut by tools/ui/carve.py, which keeps the same numbers as stand here.
## The middle is the world, and he walks about in it (Main.roams); there the mouse, held and drawn, turns the eye, and the wheel brings it nearer.
##   left button: take up and lay down, held or pressed twice; with Ctrl half of it; with Shift it goes over at once
##   right button: use it, eat it, put it on; while something is held: lay one of it down
##   1 to 6 over a thing: to that place in the bar; Q sorts; at a chest Z puts in what it holds already and V fills up what he carries (Robin's keys from the 2D game, 2026-10-26)

const CELL := 58.0
const STEP := 63.0
const W := 444.0
const GEAR := 420.0          ## how high the board with himself is, the bag, the making and the chest
const PACK := 376.0
const MAKE := 596.0
const CHEST := 268.0
const EDGE := 24.0           ## from the edge of the glass
const WINDOW := Rect2(127, 41, 190, 324)      ## in the board he stands in
const SHELF := Rect2(20, 374, 404, 30)
const FLAPS := ["Gear", "Stats", "Runes"]      ## the third is a board of its own (src/ui/runes.gd), there when he has any
const SIDES := {"hood": [0, 0, "head"], "tunic": [0, 1, "chest"], "trousers": [0, 2, "legs"], "shoes": [0, 3, "feet"], "cloak": [1, 0, "cloak"], "shield": [1, 1, "shield"], "quiver": [1, 2, "quiver"]}

var chest := ""             ## the chest's name in the save, or ""
var hearth := ""            ## the fire he cooks at: the bag and the cooking board alone
var held := {}              ## {k, i, it, n}: what is on the pointer; it lies in its place until it is laid down
var _pressed := false       ## the button that took it up is still down
var _from := Vector2.ZERO
var _moved := false
var over: Variant = null    ## the cell under the pointer
var making: UiMaking
var man: UiFigure
var _show: UiSlate
var _hand: UiSlate
var _all: Button
var _into: Button
var _full: Button
var _tidy: Button
var _flap := {}
var page := "Gear"
var turning := 0            ## the mouse's button that turns the eye just now
var _asked := 0.0
var _by := ""               ## what stands at hand, as last seen

func build() -> void:
	dim = 0.0
	_show = UiSlate.on(self, _paint)
	man = UiFigure.new()
	add_child(man)
	making = UiMaking.new()
	add_child(making)
	making.laid = func(): if held: _lay(UI.at)
	_all = button(self, "Take all", take_all, "Chip")
	_into = button(self, "Stack in  Z", stack_in, "Chip")
	_full = button(self, "Fill up  V", fill_up, "Chip")
	_tidy = button(self, "Sort  Q", tidy.bind(true), "Chip")
	for f: String in FLAPS:
		_flap[f] = button(self, f, turn_to.bind(f), "Bare")
	_hand = UiSlate.on(self, _paint_held)
	_hand.z_index = 10

func enter(id: Variant) -> void:
	hearth = str(id).trim_prefix("fire:") if id and str(id).begins_with("fire:") else ""
	chest = str(id) if id and not hearth else ""
	making.hearth = hearth
	if hearth: page = "Gear"
	held = {}
	over = null
	turning = 0
	_by = _at_hand()
	_lay_out()
	man.wake()
	making.visible = chest == "" and not Play.known().is_empty()
	if making.visible: making.enter()

func leave() -> void:
	held = {}
	turning = 0
	man.sleep()
	making.leave()

func refresh() -> void:
	if held and _n_at(held.k, held.i) < held.n: held = {}
	_lay_out()
	man.dress()
	_show.queue_redraw()
	_hand.queue_redraw()
	if making.visible: making.refresh()

var left := Rect2()          ## himself
var pack := Rect2()          ## the bag
var right := Rect2()         ## what can be made, or the chest

func _lay_out() -> void:
	var two: bool = chest != "" or not Play.known().is_empty()
	left = Rect2(EDGE, 36.0, W, GEAR)
	pack = Rect2(EDGE, left.end.y + 44.0, W, PACK)
	if hearth: left = Rect2()
	var wide := W if chest else UiMaking.W
	var high := CHEST if chest else MAKE
	right = Rect2(size.x - EDGE - wide, pack.position.y if chest else size.y - EDGE - high, wide, high) if two else Rect2()
	making.position = right.position
	making.size = right.size
	_tidy.position = Vector2(pack.end.x - 138.0, pack.end.y - 57.0)
	_tidy.size = Vector2(102, 34)
	_tidy.text = "Sort" if chest else "Sort  Q"
	var x := right.position.x + 36.0
	for q in [[_into, 126.0], [_full, 116.0], [_all, 112.0]]:
		q[0].visible = chest != ""
		q[0].position = Vector2(x, right.end.y - 66.0)
		q[0].size = Vector2(q[1], 34)
		x += q[1] + 9.0
	for i in FLAPS.size():
		var f: Button = _flap[FLAPS[i]]
		f.position = Vector2(left.position.x + 32.0 + i * 104.0, left.end.y - 4.0)
		f.size = Vector2(96, 36)
		f.visible = hearth == "" and (FLAPS[i] != "Runes" or not Runes.list().is_empty())
		f.add_theme_color_override("font_color", UiLook.GOLD if page == FLAPS[i] else UiLook.DIM)
	man.position = left.position + WINDOW.position
	man.size = WINDOW.size
	man.visible = page == "Gear" and hearth == ""

func turn_to(f: String) -> void:
	if f == "Runes": return UI.open("runes", "see")
	page = f
	refresh()

func _notification(w: int) -> void:
	if w == NOTIFICATION_RESIZED and visible and making: refresh()
	elif w == NOTIFICATION_APPLICATION_FOCUS_OUT: turning = 0      # the button may be let go where the game does not hear it

# ---- where things lie ----

func cells() -> Array:
	var o := []
	var x0 := pack.get_center().x - (STEP * 6.0 - (STEP - CELL)) / 2.0
	var y0 := pack.position.y
	for i in Play.SLOTS:
		var row := i / 6
		o.append({"k": "bag", "i": i, "r": Rect2(x0 + (i % 6) * STEP, y0 + (120.0 + (row - 1) * STEP if row else 34.0), CELL, CELL)})
	for g in SIDES if page == "Gear" and hearth == "" else {}:
		var q: Array = SIDES[g]
		var x := left.position.x + (24.0 if q[0] == 0 else W - 24.0 - CELL)
		o.append({"k": "gear", "i": g, "r": Rect2(x, left.position.y + 100.0 + q[1] * 66.0, CELL, CELL)})
	if chest:
		for i in 12:
			o.append({"k": "chest", "i": i, "r": Rect2(right.get_center().x - (STEP * 6.0 - (STEP - CELL)) / 2.0 + (i % 6) * STEP, right.position.y + 44.0 + (i / 6) * STEP, CELL, CELL)})
	return o

func cell_at(p: Vector2) -> Variant:
	for c in cells():
		if c.r.grow(2.5).has_point(p): return c
	return null

func _list(k: String) -> Array: return Play.chest(chest) if k == "chest" else Play.S.slots

func _at(k: String, i: Variant) -> Variant:
	if k == "gear": return {"it": Play.S.gear[i], "n": 1} if Play.S.gear.get(i) else null
	return _list(k)[i]

func _n_at(k: String, i: Variant) -> int:
	var s = _at(k, i)
	return int(s.n) if s else 0

## Whether a point of the glass is on one of the boards; beside them is the world.
func on_board(p: Vector2) -> bool:
	return left.grow(6.0).has_point(p) or pack.grow(6.0).has_point(p) or right.grow(6.0).has_point(p)

# ---- the pointer ----

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and held.is_empty() and not on_board(e.position):
		if e.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]: turning = e.button_index
		elif e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: Main.it.nearer(e.button_index == MOUSE_BUTTON_WHEEL_UP)
		return
	if turning: return
	if e is InputEventMouseMotion:
		over = cell_at(e.position)
		if held and e.position.distance_to(_from) > 7.0: _moved = true
		_show.queue_redraw()
		_hand.queue_redraw()
	elif e is InputEventMouseButton:
		over = cell_at(e.position)
		if e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed: _down(e)
			else: _up(e)
		elif e.button_index == MOUSE_BUTTON_RIGHT and e.pressed: _second()
		_show.queue_redraw()
		_hand.queue_redraw()

func _down(e: InputEventMouseButton) -> void:
	if held:                                   # the second press lays it down
		_lay(e.position)
		return
	if over == null: return
	var s = _at(over.k, over.i)
	if s == null: return
	if e.shift_pressed:
		send(over.k, over.i)
		return
	held = {"k": over.k, "i": over.i, "it": s.it, "n": maxi(1, ceili(s.n / 2.0)) if e.ctrl_pressed else int(s.n)}
	_pressed = true
	_moved = false
	_from = e.position
	Snd.say("take", 0.3, 1.2)

func _up(e: InputEventMouseButton) -> void:
	if not _pressed: return
	_pressed = false
	if held and _moved: _lay(e.position, true)

## Laid down where the pointer is. Beside the boards it is thrown down at his feet, but only by a press of its own, never by letting go of the button there.
func _lay(p: Vector2, let_go := false) -> void:
	if over:
		put(held.k, held.i, over.k, over.i, held.n)
		held = {}
	elif making.breaking and right.has_point(p):
		Play.apart(held.i)
		held = {}
		UI.dirty()
	elif on_board(p): held = {}
	elif not let_go: _throw()

func _throw() -> void:
	var s = _at(held.k, held.i)
	var a: Dictionary = held
	held = {}
	if s == null: return
	if a.k == "gear":
		Play.S.gear[a.i] = null
		Lying.add(s.it, 1)
	else:
		Lying.add(s.it, mini(int(a.n), int(s.n)))
		s.n -= a.n
		if s.n <= 0: _list(a.k)[a.i] = null
	Snd.say("lay", 0.4)
	_done()

func _second() -> void:
	if held:                                   # one of them laid down
		if over and over.k != "gear" and held.k != "gear":
			var s = _at(over.k, over.i)
			if (s == null or s.it == held.it and s.n < Play.ITEM[held.it].max) and not (over.k == held.k and over.i == held.i):
				put(held.k, held.i, over.k, over.i, 1)
				held.n -= 1
				if held.n <= 0 or _at(held.k, held.i) == null: held = {}
		return
	if over == null: return
	match over.k:
		"gear": Play.off(over.i)
		"bag":
			if chest: send("bag", over.i)
			else: Play.use(over.i)
		"chest": send("chest", over.i)
	UI.dirty()

func _input(e: InputEvent) -> void:
	if not visible: return
	if turning:
		if e is InputEventMouseMotion: Main.it.view.look(UI.aimed(e.screen_relative))
		elif e is InputEventMouseButton and not e.pressed and e.button_index == turning: turning = 0
		return
	if not e is InputEventKey or not e.pressed or e.echo: return
	var c: int = e.physical_keycode
	match c:
		KEY_Q: tidy()
		KEY_Z: if chest: stack_in()
		KEY_V: if chest: fill_up()
		_:
			var i := c - KEY_1
			if i < 0 or i > 5: return
			if over and over.k == "bag" and _at("bag", over.i) and held.is_empty():
				Play.swap(over.i, i)
				Snd.say("take", 0.3, 1.1)
			elif over == null and held.is_empty(): Play.use(i)
	get_viewport().set_input_as_handled()

# ---- moving things ----

## n of what lies in one place to another: onto the same it grows, into an empty place it goes, with something else it changes places (whole piles only).
func put(ak: String, ai: Variant, bk: String, bi: Variant, n: int) -> void:
	if ak == bk and ai == bi: return
	var a = _at(ak, ai)
	if a == null: return
	Snd.say("lay", 0.35, 1.25)
	if bk == "gear":
		if Play.ITEM[a.it].get("gear", "") == bi and ak != "gear": _wear(ak, ai, bi)
		return
	if ak == "gear":
		_take_off(ai, bk, bi)
		return
	var b = _at(bk, bi)
	var A := _list(ak)
	var B := _list(bk)
	if ak == "bag" and bk == "bag" and n >= a.n:
		Play.swap(ai, bi)
		return
	if b and b.it == a.it:
		var k := mini(n, int(Play.ITEM[a.it].max) - int(b.n))
		if k <= 0: return
		b.n += k
		a.n -= k
	elif b == null:
		B[bi] = {"it": a.it, "n": n}
		a.n -= n
	elif n >= a.n:
		A[ai] = b
		B[bi] = a
	if a.n <= 0: A[ai] = null
	_done()

func _wear(k: String, i: int, g: String) -> void:
	var L := _list(k)
	var s: Dictionary = L[i]
	var was = Play.S.gear.get(g)
	Play.S.gear[g] = s.it
	s.n -= 1
	if s.n <= 0: L[i] = {"it": was, "n": 1} if was else null
	elif was: Play.give(was, 1, true)
	Play.did("worn:" + str(Play.S.gear[g]))
	_done()

func _take_off(g: String, k: String, i: int) -> void:
	var L := _list(k)
	var it: String = Play.S.gear[g]
	if L[i] == null: L[i] = {"it": it, "n": 1}
	elif Play.ITEM[L[i].it].get("gear", "") == g:
		var other: String = L[i].it
		L[i] = {"it": it, "n": 1}
		Play.S.gear[g] = other
		_done()
		return
	else:
		Play.off(g)
		return
	Play.S.gear[g] = null
	_done()

func _done() -> void:
	var news := false      # what came out of a chest he has held now, and knows what it is good for
	for s in Play.S.slots:
		if s and not Play.S.held.has(s.it):
			Play.S.held[s.it] = int(s.n)
			news = true
	if news:
		UI.fresh()
		Quests.look()
	Play._hand_right()
	Play.wear()
	UI.dirty()

## Over at once: to the chest and back, or, with no chest, between the bar and the rest. What finds no room stays.
func send(k: String, i: Variant) -> void:
	if k == "gear":
		Play.off(i)
		return
	var a = _at(k, i)
	if a == null: return
	var to := "bag" if k == "chest" else "chest" if chest else "bag"
	var B := _list(to)
	var from := 0
	var till := B.size()
	if k == "bag" and to == "bag":
		from = 6 if i < 6 else 0
		till = B.size() if i < 6 else 6
	var most := int(Play.ITEM[a.it].max)
	if k == "chest" and a.it in ["arrow", "flintArrow"]:
		Play.give(a.it, a.n)
		a.n = 0
	for j in range(from, till):
		if a.n > 0 and B[j] and B[j].it == a.it and B[j].n < most:
			var n := mini(a.n, most - int(B[j].n))
			B[j].n += n
			a.n -= n
	for j in range(from, till):
		if a.n > 0 and B[j] == null:
			if to == "bag" and k == "bag" and a.n == _n_at("bag", i):
				Play.swap(i, j)
				Snd.say("take", 0.4, 1.1)
				return
			B[j] = {"it": a.it, "n": a.n}
			a.n = 0
	if a.n <= 0: _list(k)[i] = null
	else: UI.note("The chest is full" if to == "chest" else "The bag is full")
	Snd.say("take", 0.4, 1.1)
	_done()

## The same things laid together and in their order, the bar left as it is; Q with a chest open sorts the chest (Robin, 2026-10-26), the button on the bag always the bag.
func tidy(bag := false) -> void:
	held = {}
	var it := chest != "" and not bag
	var L := _list("chest" if it else "bag")
	var from := 0 if it else 6
	var pool := {}
	for i in range(from, L.size()):
		if L[i]: pool[L[i].it] = int(pool.get(L[i].it, 0)) + int(L[i].n)
		L[i] = null
	var order: Array = Play.ITEM.keys()
	var kinds := pool.keys()
	kinds.sort_custom(func(a, b): return order.find(a) < order.find(b))
	var i := from
	for k in kinds:
		var most := int(Play.ITEM[k].max)
		while pool[k] > 0 and i < L.size():
			L[i] = {"it": k, "n": mini(most, pool[k])}
			pool[k] -= most
			i += 1
	Snd.say("take", 0.4, 0.95)
	_done()

## n of what lies in s into the places of L: onto the same first, then, if he may, into the empty ones. How many went.
static func _pour(s: Dictionary, L: Array, empty: bool) -> int:
	var most := int(Play.ITEM[s.it].max)
	var was := int(s.n)
	for q in L:
		if s.n > 0 and q and q.it == s.it and q.n < most:
			var n := mini(int(s.n), most - int(q.n))
			q.n += n
			s.n -= n
	for j in L.size():
		if empty and s.n > 0 and L[j] == null:
			L[j] = {"it": s.it, "n": int(s.n)}
			s.n = 0
	return was - int(s.n)

## What the chest already holds goes in with the rest of its kind, from the rows under the bar.
func stack_in() -> void:
	held = {}
	var C := _list("chest")
	var has := {}
	for q in C: if q: has[q.it] = 1
	var n := 0
	var B := _list("bag")
	for i in range(6, B.size()):
		if B[i] and has.has(B[i].it) and int(Play.ITEM[B[i].it].max) > 1:
			n += _pour(B[i], C, true)
			if B[i].n <= 0: B[i] = null
	UI.note("%d put in the chest" % n if n else "Nothing here the chest holds")
	if n: Snd.say("take", 0.4, 1.1)
	_done()

## What he carries is filled up from the chest.
func fill_up() -> void:
	held = {}
	var C := _list("chest")
	var n := 0
	for j in range(C.size() - 1, -1, -1):
		if C[j] == null: continue
		if C[j].it in ["arrow", "flintArrow"]:
			n += int(C[j].n)
			Play.give(C[j].it, int(C[j].n))
			C[j].n = 0
		else: n += _pour(C[j], _list("bag"), false)
		if C[j].n <= 0: C[j] = null
	UI.note("%d taken to fill what you carry" % n if n else "Nothing in the chest fills what you carry")
	if n: Snd.say("take", 0.4, 1.1)
	_done()

func take_all() -> void:
	for i in 12: if Play.chest(chest)[i]: send("chest", i)

# ---- drawn ----

## He goes about while it stands open: what he comes to is shown, and the chest he leaves shuts.
func _at_hand() -> String:
	var o := ""
	for q in UiMaking.PLACES: if q[0]: o += "1" if Play.by_what({"at": q[0]}) else "0"
	return o

func _leaves() -> bool:
	for b in Things.chests + Play.pieces("chest"):
		if Play.chest_id(b) == chest: return Vector2(b.x - Main.it.hero.p.x, b.z - Main.it.hero.p.z).length() > 2.6
	return false

func _look_about() -> void:
	if hearth and not Play.fires().any(func(f: Dictionary) -> bool: return f.id == hearth and Vector2(f.x - Main.it.hero.p.x, f.z - Main.it.hero.p.z).length() < 3.4):
		UI.shut()
		return
	if chest and _leaves():
		if held and held.k == "chest": held = {}
		chest = ""
		making.visible = not Play.known().is_empty()
		if making.visible: making.enter()
		Snd.say("tap", 0.4)
		refresh()
	var now := _at_hand()
	if now != _by:
		_by = now
		if making.visible: making.enter()

func step(dt: float) -> void:
	_asked -= dt
	if _asked <= 0.0:
		_asked = 0.2
		_look_about()
	if page == "Stats": _show.queue_redraw()
	else: man.tick(dt)
	if making.visible:
		making.hold(held.it if held and held.k == "bag" and UiMaking._here.get("bench") and UiMaking.gives_back(held.it) else "")
		making.tick(dt)
	if over and held.is_empty():
		var s = _at(over.k, over.i)
		if s: UI.it.tip.show_for(about(s.it))
	elif page == "Gear" and hearth == "" and held.is_empty():
		var p := UI.at - left.position - SHELF.position
		if Rect2(Vector2.ZERO, SHELF.size).has_point(p): UI.it.tip.show_for(short()[clampi(int(p.x / SHELF.size.x * 3.0), 0, 2)][2])

func _title(c: Control, r: Rect2, words: String, middle := true) -> void:
	var w := UiLook.wide(words, 22, UiLook.bold) + 44.0
	var x := r.get_center().x if middle else r.position.x + 30.0 + w / 2.0
	UiLook.nine(c, "plaque", Rect2(x - w / 2.0, r.position.y - 17.0, w, 40.0))
	UiLook.write(c, words, Vector2(x, r.position.y + 10.5), 22, UiLook.GOLD, UiLook.bold, 0.5)

func _paint(c: Control) -> void:
	if hearth:
		_lay_board(c, "pack", pack)
		for q in cells(): _cell(c, q)
		return
	for on in [false, true]:      # the flaps hang from under the board: the one in force last
		for f: String in FLAPS:
			if (f == page) != on: continue
			var b: Button = _flap[f]
			if not b.visible: continue
			var r := Rect2(b.position - Vector2(0, 8), b.size + Vector2(0, 10 if on else 5))
			c.draw_set_transform(Vector2(0, r.get_center().y * 2.0), 0.0, Vector2(1, -1))
			UiLook.nine(c, "flap_on" if on else "flap", r)
			c.draw_set_transform(Vector2.ZERO)
	_lay_board(c, "gear" if page == "Gear" else "gear_bare", left)
	_title(c, left, Play.S.get("name", "") if Play.S.get("name", "") else "You")
	_lay_board(c, "pack", pack)
	if page == "Stats": _stats(c)
	else:
		UiLook.lay(c, "window", Rect2(man.position, man.size))
		_shelf(c)
	if chest:
		_lay_board(c, "chest", right)
		_title(c, right, "Chest")
	for q in cells(): _cell(c, q)

static func _lay_board(c: Control, n: String, r: Rect2) -> void:
	UiLook.nine(c, "shadow", r.grow(12.0 if n == "pack" else 20.0))      # the satchel has round corners
	UiLook.lay(c, n, r)

## The three numbers a fight turns on, on the shelf under his feet: [sign, number, the card that tells of it].
static func short() -> Array:
	var N := {}
	for r: Array in numbers_of_him(): if r.size() > 1: N[r[0]] = r
	return [["blow", N.blow[2], {"name": N.blow[1], "sub": "What it takes from one who is struck."}],
		["chest", N.chest[2].replace(" in 100", ""), {"name": "%s off every blow you take" % N.chest[2], "sub": "What you wear."}],
		["boot", N.boot[2].replace(" m a second", ""), {"name": "%s at a run" % N.boot[2], "sub": ""}]]

func _shelf(c: Control) -> void:
	var r := Rect2(left.position + SHELF.position, SHELF.size)
	var i := 0
	for q: Array in short():
		var x := r.position.x + r.size.x * (i + 0.5) / 3.0
		var w := 30.0 + UiLook.wide(q[1], 21, UiLook.bold)
		UiLook.put(c, "sketch_" + q[0], Vector2(x - w / 2.0 + 11.0, r.get_center().y), 0.66, 0.0, Color(1.15, 1.15, 1.15, 1.7))
		UiLook.write(c, q[1], Vector2(x - w / 2.0 + 30.0, r.get_center().y + 7.0), 21, UiLook.BRIGHT, UiLook.bold, 0.0, 1.6)
		if i: c.draw_line(Vector2(r.position.x + r.size.x * i / 3.0, r.position.y + 7.0), Vector2(r.position.x + r.size.x * i / 3.0, r.end.y - 7.0), Color(0.08, 0.04, 0.02, 0.6), 1.4)
		i += 1

## His numbers, in the 2D game's four groups. [its sign, words, number, {bar}]
static func numbers_of_him() -> Array:
	var k: String = Play.hand_kind() if Play.hand_kind() else "fist"
	var it = Play.in_hand()
	var arm: Dictionary = Fight.arm(it)
	var pw: float = Play.ITEM[it].get("pw", 1.0) if it else 1.0
	var bow := 0.0
	var best := {"axe": 0.0, "pick": 0.0}
	for s in Play.S.slots:
		if s == null: continue
		var h: String = Play.ITEM[s.it].get("hand", "")
		if h in Arms.SHOOTS: bow = maxf(bow, (Fight.CROSS if h == "cross" else Fight.BOW).d * Play.ITEM[s.it].get("pw", 1.0))
		if best.has(h): best[h] = maxf(best[h], Play.ITEM[s.it].get("pw", 1.0))
	var worn := 0.0
	for g in SIDES: worn += Play.ITEM[Play.S.gear[g]].get("wear", 0.0) if Play.S.gear.get(g) else 0.0
	var tool := func(v: float) -> String: return "none" if v == 0.0 else "x%.1f" % v
	return [
		["Life"],
		["heart", "Health", "%d of %d" % [ceili(Play.S.hp), roundi(Play.max_hp())], Color("b8443a"), Play.S.hp / Play.max_hp()],
		["wind", "Breath", "%d of %d" % [roundi(Play.S.st), roundi(Play.max_st())], Color("8fa04a"), Play.S.st / Play.max_st()],
		["Fighting"],
		["blow", "A blow with " + ("your fists" if it == null or k == "fist" or k in Arms.SHOOTS else "the " + str(Play.ITEM[it].n).to_lower()), "%.0f" % (Fight.ARM.fist.d if it == null or k in Arms.SHOOTS else arm.d * pw)],
		["bow", "An arrow", "%.0f" % bow if bow else "no bow"],
		["chest", "Off every blow you take", "%d in 100" % roundi(worn * 100.0)],
		["shield", "On guard", "a shield" if Fight.shielded() else "your bare arms" if it == null else "what you hold"],
		["Moving"],
		["boot", "At a run", "%.1f m a second" % (Hero.MOVE.run * Runes.quick())],
		["Work"],
		["axe", "Felling", tool.call(best.axe)],
		["pick", "Breaking stone", tool.call(best.pick)]]

## They are written on a sheet nailed to the board.
func _stats(c: Control) -> void:
	var sheet := Rect2(left.position + Vector2(24, 34), Vector2(W - 48.0, GEAR - 60.0))
	UiLook.nine(c, "shadow", sheet.grow(13.0), Color(1, 1, 1, 0.8))
	UiLook.box_on(c.get_canvas_item(), sheet, "vellum", "card", false)
	for q: Vector2 in [sheet.position + Vector2(13, 13), Vector2(sheet.end.x - 13.0, sheet.position.y + 13.0), sheet.end - Vector2(13, 13), Vector2(sheet.position.x + 13.0, sheet.end.y - 13.0)]: UiLook.put(c, "nail", q)
	var x := sheet.position.x + 26.0
	var end := sheet.end.x - 26.0
	var y := sheet.position.y + 9.0
	for r in numbers_of_him():
		if r.size() == 1:
			y += 26.0
			UiLook.write(c, r[0], Vector2(x, y), 18, UiLook.RUBRIC, UiLook.bold)
			c.draw_line(Vector2(x + UiLook.wide(r[0], 18, UiLook.bold) + 10.0, y - 5.0), Vector2(end, y - 5.0), Color(UiLook.INK, 0.35), 1.1, true)
			y += 3.0
			continue
		y += 23.2
		UiLook.put(c, "ink_" + r[0], Vector2(x + 11.0, y - 6.0), 0.58)
		UiLook.write(c, r[1], Vector2(x + 32.0, y), 19, UiLook.INK)
		if r.size() > 3:
			var bar := Rect2(end - 104.0, y - 12.5, 104.0, 13.0)
			c.draw_rect(bar, Color(UiLook.INK, 0.18))
			c.draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(r[4], 0.0, 1.0), bar.size.y)), r[3])
			c.draw_rect(bar, UiLook.INK, false, 1.5)
			UiLook.write(c, r[2], Vector2(bar.position.x - 10.0, y), 19, UiLook.INK, UiLook.bold, 1.0)
		else: UiLook.write(c, r[2], Vector2(end, y), 19, UiLook.INK, UiLook.bold, 1.0)

## What lies in a place; the places themselves are cut into the boards.
func _cell(c: Control, q: Dictionary) -> void:
	var s = _at(q.k, q.i)
	var mid: Vector2 = q.r.get_center()
	var hot: bool = over != null and over.k == q.k and str(over.i) == str(q.i)
	var fits: bool = held.is_empty() or q.k != "gear" or Play.ITEM[held.it].get("gear", "") == q.i
	if s and held and held.k == q.k and str(held.i) == str(q.i): s = {"it": s.it, "n": s.n - held.n} if s.n > held.n else null
	if q.k == "gear" and s == null: UiLook.put(c, "sketch_" + SIDES[q.i][2], mid, 1.05)
	Hud.slot(c, mid, s, CELL, "")
	if q.k == "gear" and q.i == "quiver" and s:
		var n := Play.count("arrow") + Play.count("flintArrow")
		UiLook.write(c, str(n), mid + Vector2(23, 23), 18, UiLook.BRIGHT if n else UiLook.SHORT, UiLook.bold, 1.0, 2.0)
	if q.k == "bag" and q.i < 6:
		if Play.S.hand == q.i and not Play.S.away: UiLook.put(c, "pocket_now", mid)
		UiLook.write(c, str(q.i + 1), mid + Vector2(-22.5, -13.0), 14, Color(UiLook.DIM, 0.95), UiLook.bold, 0.0, 1.5)
	if hot and fits or held and q.k == "gear" and fits: UiLook.put(c, "pocket_over", mid)

func _paint_held(c: Control) -> void:
	if held.is_empty(): return
	var p := UI.at
	UiLook.draw_icon(c, held.it, p + Vector2(2, 3), 56.0, Color(0, 0, 0, 0.35))
	UiLook.draw_icon(c, held.it, p, 56.0)
	if held.n > 1: UiLook.write(c, str(held.n), p + Vector2(27, 25), 19, UiLook.BRIGHT, UiLook.bold, 1.0, 2.2)
	if not on_board(p) and not _pressed:
		UiLook.write(c, "Throw away", p + Vector2(0, 50), 19, UiLook.SHORT, UiLook.medium, 0.5, 2.2)

# ---- what a thing is and does (src/ui/facts.gd) ----

static func about(it: String) -> Dictionary: return UiFacts.of(it)

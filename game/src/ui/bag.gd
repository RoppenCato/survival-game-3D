class_name UiBag
extends UiPanel
## The Tab screen, laid out as the 2D game's (Robin, 2026-12-28: "more like it was in the 2D version, with menus on the sides. And you should be able to move around while in the menu"):
## at the left he himself with what he wears, or his numbers (two flaps under the board), and the bag below; at the right, under the small map, what can be made here, or the chest he stands at.
## The middle is the world, and he walks about in it (Main.roams); there the mouse, held and drawn, turns the eye, and the wheel brings it nearer.
##   left button: take up and lay down, held or pressed twice; with Ctrl half of it; with Shift it goes over at once
##   right button: use it, eat it, put it on; while something is held: lay one of it down
##   1 to 6 over a thing: to that place in the bar; Q sorts; at a chest Z puts in what it holds already and V fills up what he carries (Robin's keys from the 2D game, 2026-10-26)

const CELL := 58.0
const STEP := 63.0
const W := 444.0
const GEAR := 392.0          ## how high the board with himself is, the bag, the making and the chest
const PACK := 344.0
const MAKE := 566.0
const CHEST := 268.0
const EDGE := 24.0           ## from the edge of the glass
const FLAPS := ["Gear", "Stats"]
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
	var rim := UiSlate.on(man, func(c: Control): UiLook.lay(c, "arch_frame", Rect2(Vector2.ZERO, c.size)))
	rim.show_behind_parent = false
	making = UiMaking.new()
	add_child(making)
	making.laid = func(): if held: _lay(get_local_mouse_position())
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
	pack = Rect2(EDGE, left.end.y + 40.0, W, PACK)
	if hearth: left = Rect2()
	var wide := W if chest else 620.0 if hearth else UiMaking.W
	var high := CHEST if chest else 604.0 if hearth else MAKE
	right = Rect2(size.x - EDGE - wide, pack.position.y if chest else size.y - EDGE - high, wide, high) if two else Rect2()
	making.position = right.position
	making.size = right.size
	_tidy.position = Vector2(pack.end.x - 130.0, pack.end.y - 56.0)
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
		f.visible = hearth == ""
		f.add_theme_color_override("font_color", UiLook.GOLD if page == FLAPS[i] else UiLook.DIM)
	var m := UiLook.measure("arch")
	man.position = Vector2(left.get_center().x - m.x / 2.0, left.position.y + 32.0)
	man.size = m
	man.visible = page == "Gear" and hearth == ""

func turn_to(f: String) -> void:
	page = f
	refresh()

func _notification(w: int) -> void:
	if w == NOTIFICATION_RESIZED and visible and making: refresh()
	elif w == NOTIFICATION_APPLICATION_FOCUS_OUT: turning = 0      # the button may be let go where the game does not hear it

# ---- where things lie ----

func cells() -> Array:
	var o := []
	var x0 := pack.get_center().x - (STEP * 6.0 - (STEP - CELL)) / 2.0
	var y0 := pack.position.y + 30.0
	for i in Play.SLOTS:
		var row := i / 6
		o.append({"k": "bag", "i": i, "r": Rect2(x0 + (i % 6) * STEP, y0 + row * STEP + (9.0 if row else 0.0), CELL, CELL)})
	for g in SIDES if page == "Gear" and hearth == "" else {}:
		var q: Array = SIDES[g]
		var x := left.position.x + (30.0 if q[0] == 0 else W - 30.0 - CELL)
		o.append({"k": "gear", "i": g, "r": Rect2(x, left.position.y + 62.0 + q[1] * 71.0, CELL, CELL)})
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

func _title(c: Control, r: Rect2, words: String, middle := true) -> void:
	var w := UiLook.wide(words, 22, UiLook.bold) + 44.0
	var x := r.get_center().x if middle else r.position.x + 30.0 + w / 2.0
	UiLook.nine(c, "plaque", Rect2(x - w / 2.0, r.position.y - 17.0, w, 40.0))
	UiLook.write(c, words, Vector2(x, r.position.y + 10.5), 22, UiLook.GOLD, UiLook.bold, 0.5)

func _paint(c: Control) -> void:
	if hearth:
		UiLook.board(c, pack)
		for q in cells(): _cell(c, q)
		return
	for on in [false, true]:      # the flaps hang from under the board: the one in force last
		for f: String in FLAPS:
			if (f == page) != on: continue
			var b: Button = _flap[f]
			var r := Rect2(b.position - Vector2(0, 8), b.size + Vector2(0, 10 if on else 5))
			c.draw_set_transform(Vector2(0, r.get_center().y * 2.0), 0.0, Vector2(1, -1))
			UiLook.nine(c, "flap_on" if on else "flap", r)
			c.draw_set_transform(Vector2.ZERO)
	UiLook.board(c, left)
	_title(c, left, Play.S.get("name", "") if Play.S.get("name", "") else "You")
	UiLook.board(c, pack)
	if page == "Stats": _stats(c)
	else: UiLook.lay(c, "arch", Rect2(man.position, man.size))
	if chest:
		UiLook.board(c, right)
		_title(c, right, "Chest")
	for q in cells(): _cell(c, q)

## His numbers, in the 2D game's four groups. [picture, words, number, {bar}]
static func numbers_of_him() -> Array:
	var k: String = Play.hand_kind() if Play.hand_kind() else "fist"
	var it = Play.in_hand()
	var arm: Dictionary = Fight.ARM.get(k, Fight.ARM.fist)
	var pw: float = Play.ITEM[it].get("pw", 1.0) if it else 1.0
	var bow := 0.0
	var best := {"axe": 0.0, "pick": 0.0}
	for s in Play.S.slots:
		if s == null: continue
		var h: String = Play.ITEM[s.it].get("hand", "")
		if h == "bow": bow = maxf(bow, Fight.BOW.d * Play.ITEM[s.it].get("pw", 1.0))
		if best.has(h): best[h] = maxf(best[h], Play.ITEM[s.it].get("pw", 1.0))
	var worn := 0.0
	for g in SIDES: worn += Play.ITEM[Play.S.gear[g]].get("wear", 0.0) if Play.S.gear.get(g) else 0.0
	var tool := func(v: float) -> String: return "none" if v == 0.0 else "x%.1f" % v
	return [
		["Life"],
		["sketch_heart", "Health", "%d of %d" % [ceili(Play.S.hp), roundi(Play.max_hp())], Color("b8443a"), Play.S.hp / Play.max_hp()],
		["sketch_wind", "Breath", "%d of %d" % [roundi(Play.S.st), roundi(Play.max_st())], Color("8fa04a"), Play.S.st / Play.max_st()],
		["Fighting"],
		[it if it and k != "bow" else "woodSword", "A blow with " + ("your fists" if it == null or k in ["bow", "fist"] else "the " + str(Play.ITEM[it].n).to_lower()), "%.0f" % (Fight.ARM.fist.d if it == null or k == "bow" else arm.d * pw)],
		["bow", "An arrow", "%.0f" % bow if bow else "no bow"],
		["tunic", "Off every blow you take", "%d in 100" % roundi(worn * 100.0)],
		["sketch_shield", "On guard", "a shield" if Fight.shielded() else "your bare arms" if it == null else "what you hold"],
		["Moving"],
		["shoes", "At a run", "%.1f m a second" % (Hero.MOVE.run * Runes.quick())],
		["Work"],
		["stoneAxe", "Felling", tool.call(best.axe)],
		["stonePick", "Breaking stone", tool.call(best.pick)]]

func _stats(c: Control) -> void:
	var y := left.position.y + 20.0
	var x := left.position.x + 32.0
	var end := left.end.x - 32.0
	for r in numbers_of_him():
		if r.size() == 1:
			y += 26.0
			UiLook.write(c, r[0], Vector2(x, y), 17, UiLook.GOLD, UiLook.bold)
			c.draw_line(Vector2(x + UiLook.wide(r[0], 17, UiLook.bold) + 10.0, y - 5.0), Vector2(end, y - 5.0), Color(UiLook.GOLD, 0.28), 1.0, true)
			y += 4.0
			continue
		y += 24.0
		if r[0].begins_with("sketch_"): UiLook.put(c, r[0], Vector2(x + 13.0, y - 6.0), 0.62)
		else: UiLook.draw_icon(c, r[0], Vector2(x + 13.0, y - 6.0), 25.0)
		UiLook.write(c, r[1], Vector2(x + 36.0, y), 18, Color(UiLook.CREAM, 0.85))
		if r.size() > 3:
			var bar := Rect2(end - 128.0, y - 12.0, 128.0, 12.0)
			c.draw_rect(bar.grow(1.5), Color(0.05, 0.03, 0.02))
			c.draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(r[4], 0.0, 1.0), bar.size.y)), r[3])
			UiLook.write(c, r[2], Vector2(bar.position.x - 10.0, y), 18, UiLook.BRIGHT, UiLook.bold, 1.0)
		else: UiLook.write(c, r[2], Vector2(end, y), 18, UiLook.BRIGHT, UiLook.bold, 1.0)

func _cell(c: Control, q: Dictionary) -> void:
	var s = _at(q.k, q.i)
	var mid: Vector2 = q.r.get_center()
	var hot: bool = over != null and over.k == q.k and str(over.i) == str(q.i)
	var fits: bool = held.is_empty() or q.k != "gear" or Play.ITEM[held.it].get("gear", "") == q.i
	if s and held and held.k == q.k and str(held.i) == str(q.i): s = {"it": s.it, "n": s.n - held.n} if s.n > held.n else null
	var frame := "slot_over" if hot and fits or held and q.k == "gear" and fits else "slot_gear" if q.k == "gear" else "slot"
	Hud.slot(c, mid, s, CELL, frame)
	if q.k == "gear":
		if s == null: UiLook.put(c, "sketch_" + SIDES[q.i][2], mid, 1.05)
		if q.i == "quiver" and s:
			var n := Play.count("arrow") + Play.count("flintArrow")
			UiLook.write(c, str(n), mid + Vector2(23, 23), 18, UiLook.BRIGHT if n else UiLook.SHORT, UiLook.bold, 1.0, 2.0)
	elif q.k == "bag" and q.i < 6:
		if Play.S.hand == q.i and not Play.S.away: UiLook.put(c, "slot_now", mid)
		UiLook.write(c, str(q.i + 1), mid + Vector2(-23.5, -14.0), 14, Color(UiLook.DIM, 0.95), UiLook.bold, 0.0, 1.5)

func _paint_held(c: Control) -> void:
	if held.is_empty(): return
	var p := get_local_mouse_position()
	UiLook.draw_icon(c, held.it, p + Vector2(2, 3), 56.0, Color(0, 0, 0, 0.35))
	UiLook.draw_icon(c, held.it, p, 56.0)
	if held.n > 1: UiLook.write(c, str(held.n), p + Vector2(27, 25), 19, UiLook.BRIGHT, UiLook.bold, 1.0, 2.2)
	if not on_board(p) and not _pressed:
		UiLook.write(c, "Throw away", p + Vector2(0, 50), 19, UiLook.SHORT, UiLook.medium, 0.5, 2.2)

# ---- what a thing is and does ----

static func about(it: String) -> Dictionary:
	var I: Dictionary = Play.ITEM[it]
	var words: String = Text.file("ui").get("item." + it, I.get("t", ""))
	return {"name": I.n, "sub": words, "lines": numbers(it)}

static func numbers(it: String) -> Array:
	var I: Dictionary = Play.ITEM[it]
	var o := []
	if I.has("food"):
		var F: Dictionary = I.food
		if F.get("heal"): o.append(["Heals %d" % int(F.heal), UiLook.INK])
		if F.get("for"):
			o.append(["Health +%d and breath +%d" % [int(F.get("hp", 0)), int(F.get("st", 0))], UiLook.INK])
			o.append(["for %d minutes" % roundi(F["for"] / 60.0), UiLook.SOFT])
		if Play.S.wait.get(it, 0.0) > 0.0: o.append(["Again in %d s" % ceili(Play.S.wait[it]), UiLook.RUBRIC])
	if I.has("wear"): o.append(["Takes %d of a hundred off a blow" % roundi(I.wear * 100.0), UiLook.INK])
	if I.get("pw", 1.0) > 1.0: o.append(["Bites %d in a hundred deeper than stone" % roundi((I.pw - 1.0) * 100.0), UiLook.INK])
	return o

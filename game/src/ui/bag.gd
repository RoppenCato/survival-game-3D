class_name UiBag
extends UiPanel
## The bag: what he carries, what he wears on a picture of himself, and beside it what can be made here, or the chest he stands at.
##   left button: take up and lay down, held or pressed twice; with Ctrl half of it; with Shift it goes over at once
##   right button: use it, eat it, put it on; while something is held: lay one of it down
##   1 to 6 over a thing: to that place in the bar

const CELL := 58.0
const STEP := 63.0
const W := 444.0
const H := 672.0
const SIDES := {"hood": [0, 0, "head"], "tunic": [0, 1, "chest"], "trousers": [0, 2, "legs"], "shoes": [0, 3, "feet"], "cloak": [1, 0, "cloak"], "shield": [1, 1, "shield"], "quiver": [1, 2, "quiver"]}

var chest := ""             ## the chest's name in the save, or ""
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

func build() -> void:
	_show = UiSlate.on(self, _paint)
	man = UiFigure.new()
	add_child(man)
	var rim := UiSlate.on(man, func(c: Control): UiLook.lay(c, "arch_frame", Rect2(Vector2.ZERO, c.size)))
	rim.show_behind_parent = false
	making = UiMaking.new()
	add_child(making)
	making.laid = func(): if held: _lay(get_local_mouse_position())
	_all = button(self, "Take all", take_all)
	_hand = UiSlate.on(self, _paint_held)
	_hand.z_index = 10

func enter(id: Variant) -> void:
	chest = str(id) if id else ""
	held = {}
	over = null
	_lay_out()
	man.wake()
	making.visible = chest == "" and not Play.known().is_empty()
	if making.visible: making.enter()

func leave() -> void:
	held = {}
	man.sleep()
	making.leave()

func refresh() -> void:
	if held and _n_at(held.k, held.i) < held.n: held = {}
	_lay_out()
	man.dress()
	_show.queue_redraw()
	_hand.queue_redraw()
	if making.visible: making.refresh()

## The boards stand side by side about the middle.
var left := Rect2()
var right := Rect2()

func _lay_out() -> void:
	var two: bool = chest != "" or not Play.known().is_empty()
	var other := W if chest else UiMaking.W
	var all := W + (18.0 + other if two else 0.0)
	var y := roundf((size.y - H) / 2.0) - 6.0
	left = Rect2(roundf((size.x - all) / 2.0), y, W, H)
	right = Rect2(left.end.x + 18.0, y, other, H if chest == "" else 288.0) if two else Rect2()
	_all.visible = chest != ""
	_all.position = Vector2(right.get_center().x - 80.0, right.end.y - 88.0)
	_all.size = Vector2(160, 46)
	making.position = right.position
	making.size = right.size
	var m := UiLook.measure("arch")
	man.position = Vector2(left.get_center().x - m.x / 2.0, left.position.y + 30.0)
	man.size = m

func _notification(w: int) -> void:
	if w == NOTIFICATION_RESIZED and visible and making: refresh()

# ---- where things lie ----

func cells() -> Array:
	var o := []
	var x0 := left.get_center().x - (STEP * 6.0 - (STEP - CELL)) / 2.0
	var y0 := left.position.y + 378.0
	for i in Play.SLOTS:
		var row := i / 6
		o.append({"k": "bag", "i": i, "r": Rect2(x0 + (i % 6) * STEP, y0 + row * STEP + (9.0 if row else 0.0), CELL, CELL)})
	for g in SIDES:
		var q: Array = SIDES[g]
		var x := left.position.x + (30.0 if q[0] == 0 else W - 30.0 - CELL)
		o.append({"k": "gear", "i": g, "r": Rect2(x, left.position.y + 74.0 + q[1] * 71.0, CELL, CELL)})
	if chest:
		for i in 12:
			o.append({"k": "chest", "i": i, "r": Rect2(right.get_center().x - (STEP * 6.0 - (STEP - CELL)) / 2.0 + (i % 6) * STEP, right.position.y + 52.0 + (i / 6) * STEP, CELL, CELL)})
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

# ---- the pointer ----

func _gui_input(e: InputEvent) -> void:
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
	elif left.has_point(p) or right.has_point(p): held = {}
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
	if not visible or not e is InputEventKey or not e.pressed or e.echo: return
	var i: int = e.physical_keycode - KEY_1
	if i < 0 or i > 5: return
	get_viewport().set_input_as_handled()
	if over and over.k == "bag" and _at("bag", over.i) and held.is_empty():
		Play.swap(over.i, i)
		Snd.say("take", 0.3, 1.1)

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

func take_all() -> void:
	for i in 12: if Play.chest(chest)[i]: send("chest", i)

# ---- drawn ----

func step(dt: float) -> void:
	man.tick(dt)
	if making.visible:
		making.hold(held.it if held and held.k == "bag" and UiMaking._here.get("bench") and UiMaking.gives_back(held.it) else "")
		making.tick(dt)
	if over and held.is_empty():
		var s = _at(over.k, over.i)
		if s: UI.it.tip.show_for(about(s.it))

func _paint(c: Control) -> void:
	UiLook.board(c, left)
	var name_: String = Play.S.get("name", "")
	if name_:
		var nw := UiLook.wide(name_, 22, UiLook.bold) + 44.0
		UiLook.nine(c, "plaque", Rect2(left.get_center().x - nw / 2.0, left.position.y - 17.0, nw, 40.0))
		UiLook.write(c, name_, Vector2(left.get_center().x, left.position.y + 10.5), 22, UiLook.GOLD, UiLook.bold, 0.5)
	UiLook.lay(c, "arch", Rect2(man.position, man.size))
	if chest:
		UiLook.board(c, right)
		UiLook.nine(c, "plaque", Rect2(right.get_center().x - 60.0, right.position.y - 17.0, 120.0, 40.0))
		UiLook.write(c, "Chest", Vector2(right.get_center().x, right.position.y + 10.5), 22, UiLook.GOLD, UiLook.bold, 0.5)
	for q in cells(): _cell(c, q)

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
	if not left.has_point(p) and not right.has_point(p) and not _pressed:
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

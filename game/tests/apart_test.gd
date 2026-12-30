extends Bot
## A bag, a weapon, a tool or a piece of clothing taken apart for half of what it cost (Robin, 2026-12-30):   sh tools/run.sh bot=apart_test [only=give,screen,places] [pic=1 out=C:/folder]

func play() -> void:
	Play.chapter_one()
	await step(5)
	await idle(6.0)
	for p: String in String(main.args.get("only", "give,places,screen")).split(","):
		say("== " + p)
		await call("_" + p)

## Everything he wears, carries on his back or has in his hand gives half of what it took, never less than half of any and never more than one over.
func _give() -> void:
	var none := []
	var n := 0
	for it: String in Play.ITEM:
		var I: Dictionary = Play.ITEM[it]
		var got := Crafting.gives_back(it)
		if not (I.has("gear") or I.has("holds") or I.has("hand")):
			want(got.is_empty(), "%s is not taken apart" % it)
			continue
		if got.is_empty() and I.get("gear") == "neck": continue      # what hangs round his neck was given or found
		n += 1
		if got.is_empty(): none.append(it)
		var c: Dictionary = Crafting.SCRAP.get(it, {})
		for r: Dictionary in Play.RECIPES: if r.it == it and c.is_empty(): c = r.c
		var whole := 0
		for k: String in c: if not k in Crafting.BURNT: whole += int(c[k])
		var back := 0
		for k: String in got:
			back += got[k]
			want(Play.ITEM.has(k) and got[k] <= ceili(c[k] / 2.0) and got[k] >= int(c[k]) / 2, "%s: %d %s of %d" % [it, got[k], k, c[k]])
		want(back == ceili(whole / 2.0), "%s: %d back of %d" % [it, back, whole])
	want(none.is_empty() and n > 50, "all of the %d give something: %s" % [n, none])
	say("   " + ", ".join(["tunic", "bow", "beltPouch", "clothSack", "handleBag", "wolfCloak", "seax"].map(func(it: String) -> String: return "%s %s" % [it, Crafting.gives_back(it)])))

func _none() -> void:
	Play.S.slots.resize(24)
	Play.S.slots.fill(null)
	Play.S.bags = [null, null, null, null]
	Play.S.bag_for = [[], [], [], []]

## From the bag, off his body, off a peg; a bag with something in it is not.
func _places() -> void:
	_none()
	Play.S.slots[8] = {"it": "tunic", "n": 1}
	want(Crafting.apart("bag", 8, "tunic") and Play.count("tunic") == 0 and Play.count("leather") == 2 and Play.count("fiber") == 1, "a tunic in the bag: %s" % [_all()])
	_none()
	Play.S.gear.trousers = "trousers"
	Play.wear()
	want(Crafting.apart("gear", "trousers", "trousers") and Play.S.gear.trousers == null and Play.count("leather") == 2, "the trousers he has on: %s" % [_all()])
	_none()
	Play.give("clothSack", 1, true)
	Play.use(Play.S.slots.find_custom(func(q: Variant) -> bool: return q != null))
	want(Play.S.slots.size() == 30, "a sack hung on")
	Play.S.slots[26] = {"it": "wood", "n": 3}
	want(not Crafting.apart("peg", 0, "clothSack") and Play.S.bags[0] == "clothSack", "with wood in it it is not taken apart")
	Play.S.slots[26] = null
	want(Crafting.apart("peg", 0, "clothSack") and Play.S.bags[0] == null and Play.S.slots.size() == 24 and Play.count("sailcloth") == 1 and Play.count("rope") == 1, "empty it is: %s" % [_all()])
	_none()
	Play.S.slots[7] = {"it": "torch", "n": 3}
	want(Crafting.apart("bag", 7, "torch") and Play.S.slots[7].n == 2, "one of three torches: %s" % [_all()])
	want(not Crafting.apart("bag", 7, "bow"), "not what lies there no more")
	_none()
	for i in 24: Play.S.slots[i] = {"it": "stone", "n": int(Play.ITEM.stone.max)}
	Play.S.slots[8] = {"it": "bow", "n": 1}
	want(Crafting.apart("bag", 8, "bow") and Play.count("wood") + _feet("wood") == 1 and Play.count("sinew") + _feet("sinew") == 1, "with a full bag nothing is lost: %s, at his feet %d wood and %d sinew" % [_all(), _feet("wood"), _feet("sinew")])

func _feet(it: String) -> int: return Play.S.get("lying", []).reduce(func(n: int, q: Dictionary) -> int: return n + int(q.its.get(it, 0)), 0)

func _all() -> Dictionary:
	var o := {}
	for q: Variant in Play.S.slots: if q: o[q.it] = int(o.get(q.it, 0)) + int(q.n)
	return o

func _mouse(p: Vector2, b := 0, on := true) -> void:
	var B: UiBag = UI.it.panels.bag
	var e: InputEventMouse = InputEventMouseButton.new() if b else InputEventMouseMotion.new()
	e.position = B.get_global_transform() * p
	e.global_position = e.position
	if b:
		e.button_index = b
		e.pressed = on
	get_viewport().push_input(e, true)

func _click(p: Vector2, b := MOUSE_BUTTON_LEFT) -> void:
	_mouse(p)
	_mouse(p, b)
	_mouse(p, b, false)

func _cell(k: String, i: Variant) -> Vector2:
	for q: Dictionary in UI.it.panels.bag.cells(): if q.k == k and str(q.i) == str(i): return q.r.get_center()
	return Vector2(-1, -1)

## With the pointer: the button, then the thing, then yes; or the thing in his hand laid on the button.
func _screen() -> void:
	_none()
	UI.choices.bags = "right"
	for i in [["woodSword", 1], ["bow", 1], ["wood", 7], ["tusk", 1]].size(): Play.S.slots[6 + i] = {"it": ["woodSword", "bow", "wood", "tuskDagger" if Play.ITEM.has("tuskDagger") else "tunic"][i], "n": [1, 1, 7, 1][i]}
	UI.shut()
	await secs(0.3)
	tap(KEY_TAB)
	await secs(0.5)
	var B: UiBag = UI.it.panels.bag
	var button_ := B._split.get_rect().get_center()
	want(B._split.visible and B.pack.encloses(B._split.get_rect()) and not B._split.get_rect().intersects(B._tidy.get_rect()), "the button lies on the bag's foot, clear of the other")
	_click(button_)
	await secs(0.1)
	want(B.splits, "pressed: the next press says what")
	_mouse(_cell("bag", 7))
	await secs(0.2)
	want(UI.it.tip.visible, "the card tells what the bow gives")
	if main.args.has("pic"): await pic("over")
	_click(_cell("bag", 7))
	await secs(0.2)
	want(B.undo.visible and B.undo.of.it == "bow" and not B.splits and Play.count("bow") == 1, "he is asked first")
	want(Rect2(Vector2.ZERO, B.size).encloses(Rect2(B.undo.position, B.undo.size)), "on the glass")
	if main.args.has("pic"): await pic("asked")
	_click(B.undo.position + B.undo.row(1).get_center())
	await secs(0.1)
	want(not B.undo.visible and Play.count("bow") == 1, "kept")
	# in his hand, and laid on the button
	_click(_cell("bag", 7))
	await secs(0.1)
	want(B.held.get("it") == "bow", "taken up")
	_click(button_)
	await secs(0.1)
	want(B.undo.visible and B.held.is_empty(), "laid on the button he is asked")
	_click(B.undo.position + B.undo.row(0).get_center())
	await secs(0.2)
	want(Play.count("bow") == 0 and Play.count("wood") == 9 or Play.count("bow") == 0 and Play.count("wood") == 8, "and it is taken apart: %s" % [_all()])
	_click(button_)
	_click(_cell("bag", 8))
	await secs(0.1)
	want(not B.undo.visible and Play.count("wood") >= 8, "wood cannot be")
	_click(button_)
	await secs(0.1)
	tap(KEY_ESCAPE)
	await secs(0.2)
	want(not B.splits and UI.is_open() == "bag", "Esc lets it be, and the bag stands open")
	_click(button_)
	_click(_cell("bag", 7), MOUSE_BUTTON_RIGHT)
	await secs(0.1)
	want(not B.splits, "and so does the right button")
	tap(KEY_TAB)
	await secs(0.3)

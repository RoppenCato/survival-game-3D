extends Bot
## His bags (Robin, 2026-12-29): `sh tools/run.sh bot=bags only=hang,screen,kinds,old,save,shop out=C:/folder [pic=1]`

func play() -> void:
	await secs(5.0)
	if main.args.has("letters"):      # as if he had set the letters and boards: letters=1.3
		UI.choices.size = float(main.args.letters)
		UI.fit()
	for part in str(main.args.get("only", "hang,screen,kinds,old,save,shop")).split(","): await call("try_" + part)

func all_in(what: Dictionary) -> bool:
	for it: String in what: if Play.count(it) != what[it]: return false
	return true

func panel_() -> UiBag: return UI.it.panels.bag

## Hung on, filled, changed about, taken off: nothing is ever lost, and what does not fit is told.
func try_hang() -> void:
	Play.S.slots.fill(null)
	Play.give("wood", 5)
	for i in 3: Play.give("beltPouch", 1)
	Play.give("clothSack", 1)
	want(Play.S.slots.size() == 24, "twenty-four places to begin with")
	var at := func(it: String) -> int: return Play.S.slots.find_custom(func(q: Variant) -> bool: return q != null and q.it == it)
	Play.use(at.call("beltPouch"))
	want(Play.S.slots.size() == 28 and Play.S.bags[0] == "beltPouch" and Play.count("beltPouch") == 2, "a pouch hung on: %d places" % Play.S.slots.size())
	Play.use(at.call("clothSack"))
	want(Play.S.slots.size() == 40 and Satchels.from(1) == 28, "and a sack: %d" % Play.S.slots.size())
	# filled to the brim
	var has := {"wood": 5, "beltPouch": 2}
	for it: String in ["stone", "leather", "sinew", "flint", "antler", "salt", "rope", "fiber", "fish", "apple", "copperOre", "ironBar", "charcoal", "flax", "elmWood", "timber", "sailcloth", "wolfPelt", "copperBar", "cloth", "reindeerHide", "mushroom", "angelica", "roseroot", "boarMeat", "venison", "meat", "tar", "rivet", "wolfBlood", "berries", "trollTooth", "trollHide", "bearHeart", "roastBoar", "roastVenison", "cookedMeat", "grilledFish", "smokedFish"]:
		if Play.S.slots.has(null):
			Play.give(it, 1, true)
			has[it] = 1
	want(not Play.S.slots.has(null) and all_in(has), "full: %d things in %d places" % [has.size(), Play.S.slots.size()])
	want(not Satchels.off(1) and Play.S.bags[1] == "clothSack" and all_in(has), "a full sack is not taken off")
	Satchels.change(0, 1)
	want(Play.S.bags[0] == "clothSack" and Play.S.bags[1] == "beltPouch" and all_in(has) and Play.S.slots.size() == 40, "two pegs changed about, all still there")
	# a bigger one in a small one's stead: hung from the bag where the small one is
	var k := -1
	for i in range(23, 5, -1): if Play.S.slots[i].it != "beltPouch": k = i
	has.erase(Play.S.slots[k].it)
	Play.S.slots[k] = {"it": "handleBag", "n": 1}
	want(Satchels.hang(k, 1) and Play.S.bags[1] == "handleBag" and Play.S.slots.size() == 56, "a merchant's bag in the pouch's stead: %d places" % Play.S.slots.size())
	has.beltPouch = 3
	want(all_in(has), "and all of it is there, the pouch too")
	# one that lies in the bag it is to be changed for
	var inside := Satchels.from(0) + 2
	var was: Variant = Play.S.slots[inside]
	Play.S.slots[inside] = {"it": "handleBag", "n": 1}
	want(not Satchels.hang(inside, 0) and Play.S.slots[inside].it == "handleBag", "one that lies in the sack is not hung in its stead")
	Play.S.slots[inside] = was
	# taken off when there is room
	for it: String in ["stone", "leather", "sinew", "flint", "antler", "salt", "rope", "fiber"]:
		if has.has(it):
			Play.spend(it, 1)
			has.erase(it)
	want(Satchels.off(0) and Play.S.bags[0] == null and Play.S.slots.size() == 44 and Play.count("clothSack") == 1 and all_in(has), "the sack off: %d places, all of it there" % Play.S.slots.size())
	Play.did("x")
	want(Play.stow("wood", 5000) > 0, "and it can be too full")

func try_screen() -> void:
	UI.choices.bags = "right"
	fill()
	tap(KEY_TAB)
	await secs(0.5)
	var p := panel_()
	want(UI.is_open() == "bag" and not p.alone and p.left.has_area() and p.pack.end.x > p.size.x - 40.0, "Tab: himself, and the bags low at the right")
	if main.args.has("pic"): await pic("tab")
	tap(KEY_TAB)
	await secs(0.4)
	want(UI.is_open() == "", "and Tab shuts it")
	Play.S.seen["builds"] = 1
	Play.S.did["mended:house"] = 1
	tap(KEY_TAB)
	await secs(0.4)
	tap(KEY_B)
	await secs(0.4)
	want(UI.is_open() == "" and main.hands.build == (Play.at("house") >= 0), "B with the bag open: it shuts, and he builds if he has learnt it: %s" % main.hands.build)
	main.building(false)
	tap(KEY_TAB)
	await secs(0.4)
	p.turn_to("Gear")
	await secs(0.6)
	if main.args.has("pic"): await pic("gear")
	p.turn_to("Craft")
	await secs(0.4)
	want(p.making.visible and p.making.position.x < 100.0, "the crafting in his stead, the bags beside it")
	if main.args.has("pic"): await pic("craft")
	boards(p, "%d bags hung on" % p.wins.size())
	# with the pointer: a bag onto a peg and off again
	p.turn_to("Gear")
	var cell := func(k: String, i: Variant) -> Vector2: return p.cells().filter(func(q: Dictionary) -> bool: return q.k == k and str(q.i) == str(i))[0].r.get_center()
	Play.give("beltPouch", 1, true)
	var i: int = Play.S.slots.find_custom(func(q: Variant) -> bool: return q != null and q.it == "beltPouch")
	var free: int = Play.S.bags.find(null)
	p.over = p.cell_at(cell.call("bag", i))
	p.held = {"k": "bag", "i": i, "it": "beltPouch", "n": 1}
	p.over = p.cell_at(cell.call("peg", free))
	p._lay(cell.call("peg", free))
	want(Play.S.bags[free] == "beltPouch", "laid on a peg with the pointer it hangs there")
	p.over = p.cell_at(cell.call("peg", free))
	p._second()
	want(Play.S.bags[free] == null and Play.count("beltPouch") >= 1, "the right button takes it off")
	tap(KEY_TAB)
	await secs(0.3)
	want(UI.is_open() == "", "Tab shuts it")
	UI.open("bag", "t")
	await secs(0.4)
	want(p.right.end.y < p.pack.position.y and p.right.position.x == p.pack.position.x and p.pack.position.y - p.right.end.y < 20.0 and p.chest == "t", "a chest stands right over his bag")
	want(not p.covers or p.size.y * p.scale.y < 890.0, "clear of the small map")
	boards(p, "chest")
	if main.args.has("pic"): await pic("chest")
	UI.shut()
	await secs(0.3)

func fill() -> void:
	Play.S.bags = [null, null, null, null]
	Play.S.slots.resize(24)
	Play.S.slots.fill(null)
	for q in [["woodSword", 1], ["stoneAxe", 1], ["bow", 1], ["torch", 2], ["roastVenison", 4], ["stonePick", 1], ["wood", 24], ["stone", 16], ["fiber", 14], ["berries", 8], ["leather", 9], ["sinew", 3], ["flint", 6], ["rope", 2], ["handleBag", 1], ["clothSack", 1], ["beltPouch", 1]]: Play.give(q[0], q[1], true)
	for i in range(Play.S.slots.size() - 1, -1, -1): if Play.S.slots[i] and Satchels.holds(Play.S.slots[i].it): Satchels.hang(i)
	Play.S.bag_for = [[], ["food"], [], []]
	for q in [["wolfPelt", 2], ["antler", 1], ["salt", 5], ["fish", 3], ["apple", 3], ["mushroom", 4], ["angelica", 2], ["flax", 12], ["copperOre", 3]]: Play.give(q[0], q[1], true)
	Play.S.hand = 0
	Play.wear()

## The boards that stand are clear of each other, and on the glass.
func boards(p: UiBag, what: String) -> void:
	var l := p.boards()
	var bad := []
	for i in l.size():
		if not Rect2(Vector2.ZERO, p.size).encloses(l[i]): bad.append([l[i], "off the glass"])
		for j in i: if l[i].intersects(l[j]): bad.append([l[i], l[j]])
		if Rect2(l[i].position * p.scale, l[i].size * p.scale).intersects(Rect2(main.hud._bars_at(), Vector2(main.hud._long(), Hud.STAVES.y))): bad.append([l[i], "his health"])
	want(bad.is_empty(), "%s: %d boards, clear of each other and on the glass (%.2f of their size) %s" % [what, l.size(), p.scale.x, bad if bad else ""])

func _at_his_feet(it: String) -> int:
	var n := 0
	for q in Play.S.get("lying", []): n += int(q.its.get(it, 0))
	return n

## What a bag is for (Robin, 2026-12-29): asked with the pointer, and then sorting and picking up go by it.
func try_kinds() -> void:
	var odd: Array = Play.ITEM.keys().filter(func(it: String) -> bool: return not Satchels.KINDS.has(Satchels.kind(it)) or Satchels.KINDS.keys().filter(func(k: String) -> bool: return it in Satchels.KINDS[k][1]).size() > 1)
	want(odd.is_empty(), "every one of the %d things is of one kind and no more: %s" % [Play.ITEM.size(), odd])
	for k: String in Satchels.KINDS: say("%s: %s" % [Satchels.KINDS[k][0], ", ".join(Play.ITEM.keys().filter(func(it: String) -> bool: return Satchels.kind(it) == k))])
	UI.choices.bags = "right"
	fill()
	Play.S.bag_for = [[], [], [], []]
	tap(KEY_TAB)
	await secs(0.5)
	var p := panel_()
	p.turn_to("Gear")
	await secs(0.2)
	# a press on the rim of the second bag's window (the sack), and three on the board that opens
	var sack: int = Play.S.bags.find("clothSack")
	var pouch: int = Play.S.bags.find("beltPouch")
	_click(p.wins[sack].position + Vector2(60, 12))
	await secs(0.2)
	want(p.asks.visible and p.asks.peg == sack, "a press on its rim asks what it is for")
	if main.args.has("pic"): await pic("kinds_ask")
	for k in ["food", "beast"]: _click(p.asks.position + p.asks._row(_line(k)).get_center())
	want(Play.S.bag_for[sack] == ["food", "beast"], "two kinds ticked: %s" % [Play.S.bag_for])
	_click(p.wins[pouch].position + Vector2(40, 12))
	await secs(0.1)
	want(not p.asks.visible, "a press beside it shuts it")
	_click(p.cells().filter(func(q: Dictionary) -> bool: return q.k == "peg" and q.i == pouch)[0].r.get_center())
	await secs(0.1)
	want(p.asks.visible and p.asks.peg == pouch and p.held.is_empty(), "so does a press on its peg")
	_click(p.asks.position + p.asks._row(_line("timber")).get_center())
	tap(KEY_ESCAPE)
	await secs(0.2)
	want(not p.asks.visible and UI.is_open() == "bag" and Play.S.bag_for[pouch] == ["timber"], "Esc shuts only the small board")
	# sorted
	var had := _all()
	tap(KEY_Q)
	await secs(0.2)
	want(_all() == had, "sorting loses nothing")
	for k in [sack, pouch]:
		for i in range(Satchels.from(k), Satchels.from(k) + Satchels.size(k)):
			var s: Variant = Play.S.slots[i]
			if s: want(Satchels.kind(s.it) in Play.S.bag_for[k], "%s lies in the bag for %s" % [s.it, Play.S.bag_for[k]])
	for i in range(6, 24): if Play.S.slots[i]:
		var k := Satchels.kind(Play.S.slots[i].it)
		if k in Play.S.bag_for[sack]: want(range(Satchels.from(sack), Satchels.from(sack) + 12).all(func(j: int) -> bool: return Play.S.slots[j] != null), "%s lies outside only because the sack is full" % Play.S.slots[i].it)
	if main.args.has("pic"): await pic("kinds_sorted")
	# what he picks up goes where it is meant to
	Play.spend("elmWood", Play.count("elmWood"))
	for i in Satchels.size(pouch): Play.S.slots[Satchels.from(pouch) + i] = null
	Play.give("elmWood", 3)
	want(Play.S.slots[Satchels.from(pouch)] and Play.S.slots[Satchels.from(pouch)].it == "elmWood", "elm picked up goes into the pouch by itself")
	for i in Play.S.slots.size(): if Play.S.slots[i] == null and i >= Satchels.from(sack) and i < Satchels.from(sack) + 12: Play.S.slots[i] = {"it": "stone", "n": 1}
	Play.S.slots[23] = null
	want(Play.stow("roseroot", 1) == 0 and Play.stow("trollTooth", 1) == 0, "and with its own bag full it goes elsewhere")
	# the pegs changed about, a larger one in its stead, taken off
	Satchels.change(sack, pouch)
	want(Play.S.bag_for[pouch] == ["food", "beast"] and Play.S.bag_for[sack] == ["timber"], "changed about, what they are for goes with them")
	UI.shut()
	await secs(0.3)
	Play.S.slots.fill(null)
	want(Satchels.off(sack) and Play.S.bag_for[sack] == [], "taken off, it is forgotten")

func _line(k: String) -> int:
	for i in UiPurpose.rows().size(): if UiPurpose.rows()[i][0] == k: return i
	return -1

func _all() -> Dictionary:
	var o := {}
	for q in Play.S.slots: if q: o[q.it] = int(o.get(q.it, 0)) + int(q.n)
	return o

## A press and a letting go, with the mouse, where a point of the bag's screen is.
func _click(at: Vector2) -> void:
	var p: Vector2 = panel_().get_global_transform() * at
	for on in [null, true, false]:
		var e: InputEventMouse = InputEventMouseMotion.new() if on == null else InputEventMouseButton.new()
		e.position = p
		e.global_position = p
		if on != null:
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = on
		get_viewport().push_input(e, true)

## The way it was is still there.
func try_old() -> void:
	UI.choices.bags = "left"
	fill()
	var p := panel_()
	tap(KEY_TAB)
	await secs(0.6)
	want(p.pack.position.x < 60.0 and p.making.visible and p.making.position.x > p.size.x / 2.0, "the bag at the left, the crafting at the right")
	boards(p, "old")
	if main.args.has("pic"): await pic("old")
	UI.shut()
	UI.open("bag", "t")
	await secs(0.4)
	want(p.right.position.x >= p.pack.end.x and p.right.position.x - p.pack.end.x < 20.0, "a chest right beside the bag")
	boards(p, "old, chest")
	if main.args.has("pic"): await pic("old_chest")
	UI.shut()
	await secs(0.2)
	UI.open("bag")
	await secs(0.4)
	p.turn_to("Stats")
	await secs(0.3)
	if main.args.has("pic"): await pic("old_stats")
	tap(KEY_TAB)
	await secs(0.3)
	want(UI.is_open() == "", "Tab shuts it")
	UI.choices.bags = "right"

## A save from before the bags, and one with them.
func try_save() -> void:
	var d := Play.fresh()
	d.erase("bags")
	d.slots[3] = {"it": "wood", "n": 7}
	Play.take_over(d)
	want(Play.S.slots.size() == 24 and Play.count("wood") == 7 and Play.S.bags == [null, null, null, null], "an old save has no bags and keeps what it had")
	fill()
	var was: String = var_to_str(Play.S.slots)
	Play.take_over(str_to_var(var_to_str(Play.S)))
	want(var_to_str(Play.S.slots) == was and Play.S.slots.size() == 60, "with three bags hung on all of it comes back: %d places" % Play.S.slots.size())
	want(Play.S.bag_for[1] == ["food"], "and what each is for: %s" % [Play.S.bag_for])
	# one from when a pouch had six places and a merchant's bag eighteen, full to the brim
	d = str_to_var(var_to_str(Play.fresh()))
	d.erase("bag_for")
	d.bags = ["beltPouch", "handleBag", null, "beltPouch"]
	d.slots.resize(24 + 6 + 18 + 6)
	var its: Array = Play.ITEM.keys().filter(func(q: String) -> bool: return not q in Goods.ARROWS)
	for i in d.slots.size(): d.slots[i] = {"it": its[i], "n": 1}
	d.slots[10] = null
	Play.take_over(str_to_var(var_to_str(d)))
	want(Play.S.slots.size() == 24 + 4 + 20 + 4 and Play.S.slots[28].it == its[30] and Play.S.slots[48].it == its[48], "an older save: each bag's things lie in it still")
	Crafting.start()
	var lost := []
	for i in d.slots.size(): if d.slots[i] and Play.count(its[i]) + _at_his_feet(its[i]) != 1: lost.append(its[i])
	want(lost.is_empty(), "and what the pouches have no place for is his, in the bag or at his feet: lost %s" % [lost])
	Play.take_over(str_to_var(var_to_str(Play.S)))
	d = str_to_var(var_to_str(Play.S))
	d.bags[1] = "nothing"
	Play.take_over(d)
	want(Play.S.bags[1] == null, "a bag there is not is no bag")

## At a trader's with every peg full: all he has can be seen and sold, by the wheel.
func try_shop() -> void:
	fill()
	for i in 2: Play.give("handleBag", 1, true)
	for i in range(Play.S.slots.size() - 1, -1, -1): if Play.S.slots[i] and Play.S.slots[i].it == "handleBag": Satchels.hang(i)
	for i in range(24, Play.S.slots.size(), 3): Play.S.slots[i] = {"it": ["stone", "wood", "fiber", "salt"][i % 4], "n": 5 + i % 9}
	want(not Play.S.bags.has(null), "every peg is full: %s, %d places" % [Play.S.bags, Play.S.slots.size()])
	Ch1._swaps()
	await secs(0.5)
	want(UI.is_open() == "shop", "the trade stands open")
	if main.args.has("pic"): await pic("shop")
	UI.shut()
	await secs(0.2)
	Trade.open("skjalm")      # the great city's market, a board of its own
	await secs(0.5)
	want(UI.is_open() == "market", "the market stands open")
	if main.args.has("pic"): await pic("market")
	UI.shut()
	await secs(0.2)
	tap(KEY_TAB)
	await secs(0.5)
	var p := panel_()
	p.turn_to("Gear")
	await secs(0.3)
	boards(p, "%d bags hung on" % p.wins.size())
	if main.args.has("pic"): await pic("four")
	UI.shut()
	# the largest four there are, both ways
	Play.S.slots.fill(null)
	for k in 4: if Play.S.bags[k] != "handleBag":
		want(Satchels.off(k), "peg %d is freed" % k)
		Play.give("handleBag", 1, true)
		Satchels.hang(Play.S.slots.find_custom(func(q: Variant) -> bool: return q != null and q.it == "handleBag"), k)
	want(Play.S.slots.size() == 24 + 80, "four merchant's bags: %d places" % Play.S.slots.size())
	for way: String in ["right", "left"]:
		UI.choices.bags = way
		for what: String in ["", "t"]:
			UI.open("bag", what)
			await secs(0.3)
			want(p.wins.size() == 4, "all four are there")
			boards(p, "the largest, %s %s" % [way, what])
			if main.args.has("pic"): await pic("most_%s_%s" % [way, what if what else "self"])
			UI.shut()
			await secs(0.2)
	UI.choices.bags = "right"

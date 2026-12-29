extends Bot
## His bags (Robin, 2026-12-29): `sh tools/run.sh bot=bags only=hang,screen,old,save,shop out=C:/folder [pic=1]`

func play() -> void:
	await secs(5.0)
	for part in str(main.args.get("only", "hang,screen,old,save,shop")).split(","): await call("try_" + part)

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
	want(Play.S.slots.size() == 30 and Play.S.bags[0] == "beltPouch" and Play.count("beltPouch") == 2, "a pouch hung on: %d places" % Play.S.slots.size())
	Play.use(at.call("clothSack"))
	want(Play.S.slots.size() == 42 and Satchels.from(1) == 30, "and a sack: %d" % Play.S.slots.size())
	# filled to the brim
	var has := {"wood": 5, "beltPouch": 2}
	for it: String in ["stone", "leather", "sinew", "flint", "antler", "salt", "rope", "fiber", "fish", "apple", "copperOre", "ironBar", "charcoal", "flax", "elmWood", "timber", "sailcloth", "wolfPelt", "copperBar", "cloth", "reindeerHide", "mushroom", "angelica", "roseroot", "boarMeat", "venison", "meat", "tar", "rivet", "wolfBlood", "berries", "trollTooth", "trollHide", "bearHeart", "roastBoar", "roastVenison", "cookedMeat", "grilledFish", "smokedFish"]:
		if Play.S.slots.has(null):
			Play.give(it, 1, true)
			has[it] = 1
	want(not Play.S.slots.has(null) and all_in(has), "full: %d things in %d places" % [has.size(), Play.S.slots.size()])
	want(not Satchels.off(1) and Play.S.bags[1] == "clothSack" and all_in(has), "a full sack is not taken off")
	Satchels.change(0, 1)
	want(Play.S.bags[0] == "clothSack" and Play.S.bags[1] == "beltPouch" and all_in(has) and Play.S.slots.size() == 42, "two pegs changed about, all still there")
	# a bigger one in a small one's stead: hung from the bag where the small one is
	var k := -1
	for i in range(23, 5, -1): if Play.S.slots[i].it != "beltPouch": k = i
	has.erase(Play.S.slots[k].it)
	Play.S.slots[k] = {"it": "handleBag", "n": 1}
	want(Satchels.hang(k, 1) and Play.S.bags[1] == "handleBag" and Play.S.slots.size() == 54, "a merchant's bag in the pouch's stead: %d places" % Play.S.slots.size())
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
	want(Satchels.off(0) and Play.S.bags[0] == null and Play.S.slots.size() == 42 and Play.count("clothSack") == 1 and all_in(has), "the sack off: %d places, all of it there" % Play.S.slots.size())
	Play.did("x")
	want(Play.stow("wood", 500) > 0, "and it can be too full")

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
	Play.S.seen["bench"] = 1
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
	p.turn_to("Making")
	await secs(0.4)
	want(p.making.visible and p.making.position.x < 100.0, "the making in his stead, the bags beside it")
	if main.args.has("pic"): await pic("making")
	var rects: Array = [p.pack, p.left] + p.wins.values()
	for i in rects.size(): for j in i: want(not rects[i].intersects(rects[j]), "boards %d and %d are clear of each other" % [i, j])
	for r: Rect2 in rects: want(Rect2(Vector2.ZERO, p.size).encloses(r), "%s is on the glass" % r)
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
	want(p.right.position.x < 100.0 and p.chest == "t", "a chest stands at the left")
	if main.args.has("pic"): await pic("chest")
	UI.shut()
	await secs(0.3)

func fill() -> void:
	Play.S.bags = [null, null, null, null]
	Play.S.slots.resize(24)
	Play.S.slots.fill(null)
	for q in [["woodSword", 1], ["stoneAxe", 1], ["bow", 1], ["torch", 2], ["roastVenison", 4], ["stonePick", 1], ["wood", 24], ["stone", 16], ["fiber", 14], ["berries", 8], ["leather", 9], ["sinew", 3], ["flint", 6], ["rope", 2], ["handleBag", 1], ["clothSack", 1], ["beltPouch", 1]]: Play.give(q[0], q[1], true)
	for i in range(Play.S.slots.size() - 1, -1, -1): if Play.S.slots[i] and Satchels.holds(Play.S.slots[i].it): Satchels.hang(i)
	for q in [["wolfPelt", 2], ["antler", 1], ["salt", 5], ["fish", 3], ["apple", 3], ["mushroom", 4], ["angelica", 2], ["flax", 12], ["copperOre", 3]]: Play.give(q[0], q[1], true)
	Play.S.hand = 0
	Play.wear()

## The way it was is still there.
func try_old() -> void:
	UI.choices.bags = "left"
	fill()
	var p := panel_()
	tap(KEY_TAB)
	await secs(0.6)
	if UiBag.cramped:      # a narrow glass has no room for three bags beside the making, and lays it the new way
		want(p.size.x < 1700.0, "only a narrow glass gives the old way up")
		UI.shut()
		UI.choices.bags = "right"
		return
	want(p.pack.position.x < 60.0 and p.making.visible and p.making.position.x > p.size.x / 2.0, "the bag at the left, the making at the right")
	var rects: Array = [p.pack, p.left, p.right, p.extra] + p.wins.values()
	for i in rects.size(): for j in i: want(not rects[i].intersects(rects[j]), "old: boards %d and %d are clear of each other" % [i, j])
	if main.args.has("pic"): await pic("old")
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
	var rects: Array = [p.pack, p.left] + p.wins.values()
	for i in rects.size(): for j in i: want(not rects[i].intersects(rects[j]), "four bags: boards %d and %d are clear of each other: %s %s" % [i, j, rects[i], rects[j]])
	for r: Rect2 in rects: want(Rect2(Vector2.ZERO, p.size).encloses(r), "%s is on the glass" % r)
	if main.args.has("pic"): await pic("four")
	UI.shut()
	# the largest four there are, both ways
	Play.S.slots.fill(null)
	for k in 4: if Play.S.bags[k] != "handleBag":
		want(Satchels.off(k), "peg %d is freed" % k)
		Play.give("handleBag", 1, true)
		Satchels.hang(Play.S.slots.find_custom(func(q: Variant) -> bool: return q != null and q.it == "handleBag"), k)
	want(Play.S.slots.size() == 24 + 72, "four merchant's bags: %d places" % Play.S.slots.size())
	for way: String in ["right", "left"]:
		UI.choices.bags = way
		for what: String in ["", "t"]:
			UI.open("bag", what)
			await secs(0.3)
			if way == "left" and p.size.x > 2000.0: want(not UiBag.beside(), "on a wide glass the old way has room for them all")
			rects = ([p.pack, p.left, p.extra] + ([p.right] if p.chest or not UiBag.beside() else []) + p.wins.values()).filter(func(r: Rect2) -> bool: return r.has_area())
			want(p.wins.size() == 4, "all four are there")
			for i in rects.size(): for j in i: want(not rects[i].intersects(rects[j]), "the largest, %s %s: boards %d and %d are clear of each other: %s %s" % [way, what, i, j, rects[i], rects[j]])
			for r: Rect2 in rects: want(Rect2(Vector2.ZERO, p.size).encloses(r), "%s is on the glass" % r)
			if main.args.has("pic"): await pic("most_%s_%s" % [way, what if what else "self"])
			UI.shut()
			await secs(0.2)
	UI.choices.bags = "right"

extends Bot
## His bags (Robin, 2026-12-29): `sh tools/run.sh bot=bags only=hang,screen,mixes,heads,chest,kinds,old,save,shop out=C:/folder [pic=1]`

func play() -> void:
	await secs(5.0)
	if main.args.has("letters"):      # as if he had set the letters and boards: letters=1.3
		UI.choices.size = float(main.args.letters)
		UI.fit()
	for part in str(main.args.get("only", "hang,screen,mixes,heads,chest,kinds,old,save,shop")).split(","): await call("try_" + part)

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
	want(Play.S.slots.size() == 34 and Satchels.from(1) == 28, "and a sack: %d" % Play.S.slots.size())
	# filled to the brim
	var has := {"wood": 5, "beltPouch": 2}
	for it: String in ["stone", "leather", "sinew", "flint", "antler", "salt", "rope", "fiber", "fish", "apple", "copperOre", "ironBar", "charcoal", "flax", "elmWood", "timber", "sailcloth", "wolfPelt", "copperBar", "cloth", "reindeerHide", "mushroom", "angelica", "roseroot", "boarMeat", "venison", "meat", "tar", "rivet", "wolfBlood", "berries", "trollTooth", "trollHide", "bearHeart", "roastBoar", "roastVenison", "cookedMeat", "grilledFish", "smokedFish"]:
		if Play.S.slots.has(null):
			Play.give(it, 1, true)
			has[it] = 1
	want(not Play.S.slots.has(null) and all_in(has), "full: %d things in %d places" % [has.size(), Play.S.slots.size()])
	want(not Satchels.off(1) and Play.S.bags[1] == "clothSack" and all_in(has), "a full sack is not taken off")
	Satchels.change(0, 1)
	want(Play.S.bags[0] == "clothSack" and Play.S.bags[1] == "beltPouch" and all_in(has) and Play.S.slots.size() == 34, "two pegs changed about, all still there")
	# a bigger one in a small one's stead: hung from the bag where the small one is
	var k := -1
	for i in range(23, 5, -1): if Play.S.slots[i].it != "beltPouch": k = i
	has.erase(Play.S.slots[k].it)
	Play.S.slots[k] = {"it": "handleBag", "n": 1}
	want(Satchels.hang(k, 1) and Play.S.bags[1] == "handleBag" and Play.S.slots.size() == 50, "a merchant's bag in the pouch's stead: %d places" % Play.S.slots.size())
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
	want(absf(p.right.get_center().x - p.size.x / 2.0) < 1.0 and p.chest == "t", "a chest opens in the middle of the glass")
	boards(p, "chest")
	UI.shut()
	await secs(0.3)

# ---- the second bag (Robin, 2026-12-30) ----

const MIXES := {"one": ["beltPouch"], "four": ["beltPouch", "beltPouch", "beltPouch", "beltPouch"], "sack": ["beltPouch", "beltPouch", "clothSack"], "gap": [null, "clothSack", null, "beltPouch"], "one_large": ["handleBag"],
	"two_large": ["handleBag", "handleBag"], "sacks": ["clothSack", "clothSack", "clothSack", "clothSack"], "all": ["handleBag", "clothSack", "beltPouch", "handleBag"], "most": ["handleBag", "handleBag", "handleBag", "handleBag"]}
const FOR := [["timber"], [], ["food", "plant", "beast"], ["arms", "tool"]]

## Those bags on his pegs, a few things in each, and his own bag half full.
func hang_these(l: Array) -> void:
	Play.S.slots.resize(24)
	Play.S.slots.fill(null)
	Play.S.bags = [null, null, null, null]
	Play.S.bag_for = [[], [], [], []]
	var own := [["woodSword", 1], ["stoneAxe", 1], ["bow", 1], ["torch", 2], null, ["stonePick", 1], ["wood", 24], ["stone", 16], ["fiber", 14], ["berries", 8], ["leather", 9], ["sinew", 3], ["flint", 6], ["rope", 2]]
	for i in own.size(): Play.S.slots[i] = {"it": own[i][0], "n": own[i][1]} if own[i] else null
	var lie := [[["wood", 33], ["stone", 12]], [["antler", 1]], [["apple", 3], ["mushroom", 4], ["venison", 2], ["flax", 12], ["wolfPelt", 2]], [["flintAxe", 1], ["copperOre", 3]]]
	for k in l.size():
		if l[k] == null: continue
		Play.S.bags[k] = l[k]
		Play.S.bag_for[k] = FOR[k].duplicate()
		var its: Array = lie[k] if Satchels.holds(l[k]) > 4 else lie[k].slice(0, 3)
		for i in Satchels.holds(l[k]): Play.S.slots.append({"it": its[i][0], "n": its[i][1]} if i < its.size() else null)
	Play.S.hand = 0
	Play.wear()

func _at(k: String, i: Variant) -> Vector2:
	for q: Dictionary in panel_().cells(): if q.k == k and str(q.i) == str(i): return q.r.get_center()
	return Vector2(-1, -1)

func _mouse(p: Vector2, b := 0, on := true, shift := false, ctrl := false) -> void:
	var e: InputEventMouse = InputEventMouseButton.new() if b else InputEventMouseMotion.new()
	e.position = panel_().get_global_transform() * p
	e.global_position = e.position
	if b:
		e.button_index = b
		e.pressed = on
		e.shift_pressed = shift
		e.ctrl_pressed = ctrl
	get_viewport().push_input(e, true)

func _drag(a: Vector2, b: Vector2, ctrl := false) -> void:
	_mouse(a)
	_mouse(a, MOUSE_BUTTON_LEFT, true, false, ctrl)
	_mouse(a.lerp(b, 0.5))
	_mouse(b)
	_mouse(b, MOUSE_BUTTON_LEFT, false)

func _s(i: int) -> String:
	var q: Variant = Play.S.slots[i]
	return "%s %d" % [q.it, q.n] if q else ""

## Every mix of bags in one board: whole, on the glass, its foot in line with his own bag's; and a thing goes into each bag with the mouse and comes out of it again.
func try_mixes() -> void:
	var p := panel_()
	for way: String in ["right", "left"] if not main.args.has("mix") else ["right"]:
		UI.choices.bags = way
		for m: String in MIXES:
			if main.args.has("mix") and m not in str(main.args.mix).split(","): continue
			hang_these(MIXES[m])
			tap(KEY_TAB)
			await secs(0.3)
			p.turn_to("Gear")
			await secs(0.2)
			boards(p, "%s, %s" % [way, m])
			var n: int = MIXES[m].filter(func(q: Variant) -> bool: return q != null).size()
			var own: Array = p.cells().filter(func(q: Dictionary) -> bool: return q.k == "bag" and q.i >= 24).map(func(q: Dictionary) -> Rect2: return q.r)
			var bad := own.filter(func(r: Rect2) -> bool: return not p.second.grow(-30.0).encloses(r) or own.any(func(o: Rect2) -> bool: return o != r and o.grow(2.0).intersects(r)))
			want(p.wins.size() == n and own.size() == Play.S.slots.size() - 24 and bad.is_empty() and is_equal_approx(p.second.end.y, p.pack.end.y), "%d bags and %d pockets in one board of %d by %d, its foot in line with his own bag's" % [n, own.size(), p.second.size.x, p.second.size.y])
			if m == "four": want(is_equal_approx(p.second.size.y, p.pack.size.y) and p.second.size.x < p.pack.size.x * 0.85 and absf(_at("bag", 24).y - _at("bag", 0).y) < 0.1 and absf(_at("bag", 36).y - _at("bag", 18).y) < 0.1, "four pouches: as large as his own bag, and in line with it")
			for k in 4:
				if Satchels.size(k) == 0: continue
				var last := Satchels.from(k) + Satchels.size(k) - 1
				var all := _all()
				_drag(_at("bag", 13), _at("bag", last))
				await secs(0.1)
				var there := _s(last)
				_drag(_at("bag", last), _at("bag", 13))
				await secs(0.1)
				want(there == "rope 2" and _s(last) == "" and _s(13) == "rope 2" and _all() == all, "%s, bag %d: a rope into its last pocket and out again" % [m, k + 1])
			if main.args.has("pic"): await pic("mix_%s_%s" % [way, m])
			tap(KEY_TAB)
			await secs(0.2)
	UI.choices.bags = "right"

## A bag's corner: its cogwheel asks what the bag is for, and nothing else does (Robin, 2026-12-30); what is laid on the corner goes into the bag. On the board where he stands the pegs are places like any other.
func try_heads() -> void:
	UI.choices.bags = "right"
	hang_these(MIXES.sack)
	var p := panel_()
	tap(KEY_TAB)
	await secs(0.3)
	p.turn_to("Gear")
	await secs(0.2)
	var on := func(k: int) -> Vector2: return p.cog(k).get_center()
	var low := func(k: int) -> Vector2: return Vector2(p.head(k).get_center().x, p.head(k).end.y - 6.0)
	var peg := func(k: int) -> Vector2: return _at("peg", k)
	want(p.wins.keys().all(func(k: int) -> bool: return p.head(k).encloses(p.cog(k)) and p.cells().all(func(q: Dictionary) -> bool: return not q.r.intersects(p.cog(k).grow(2.0)))), "every bag has its cogwheel in its left corner, clear of the pockets")
	_mouse(on.call(0))
	await secs(0.2)
	want(p.over and p.over.k == "cog" and p.over.i == 0 and UI.it.tip.visible, "the pointer on it: a card tells of the bag")
	if main.args.has("pic"): await pic("cog_over")
	_mouse(low.call(0))
	await secs(0.1)
	want(p.over == null, "beside it there is nothing to press")
	_drag(_at("bag", 7), low.call(0))
	await secs(0.1)
	want(_s(25) == "stone 28" and _s(7) == "", "stone laid on the first pouch's corner goes onto the stone in it: %s" % _s(25))
	_drag(_at("bag", 8), on.call(0), true)
	await secs(0.1)
	want(_s(26) == "fiber 7" and _s(8) == "fiber 7", "with Ctrl half of it, and on the cogwheel as well")
	_drag(peg.call(1), peg.call(2))
	await secs(0.2)
	want(Play.S.bags == ["beltPouch", "clothSack", "beltPouch", null] and Play.S.bag_for[1] == ["food", "plant", "beast"] and Play.S.slots[28].it == "apple", "one peg drawn onto another: the bags change about, with all in them: %s" % [Play.S.bags])
	# a larger one from his own bag in a pouch's stead
	Play.S.slots[9] = {"it": "handleBag", "n": 1}
	UI.dirty()
	await secs(0.1)
	_drag(_at("bag", 9), on.call(0))
	await secs(0.2)
	want(Play.S.bags[0] == "handleBag" and Play.S.slots.size() == 24 + 20 + 6 + 4 and Play.count("beltPouch") == 1 and Play.count("stone") == 28, "a merchant's bag laid on a pouch's corner hangs in its stead: %s" % [Play.S.bags])
	_mouse(peg.call(2), MOUSE_BUTTON_RIGHT)
	await secs(0.2)
	want(Play.S.bags[2] == null and Play.count("beltPouch") == 2 and Play.count("antler") == 1, "the right button takes it off its peg")
	_drag(peg.call(1), _at("bag", 23))
	await secs(0.2)
	want(Play.S.bags[1] == null and Play.S.slots[23] and Play.S.slots[23].it == "clothSack" and Play.count("apple") == 3, "drawn into his own bag it is taken off, and what was in it is his still")
	# a press on its peg takes it up like anything he wears, and asks nothing
	_click(peg.call(0))
	await secs(0.1)
	want(not p.asks.visible and p.held.get("it") == "handleBag", "a press on its peg takes it up and asks nothing")
	_click(peg.call(0))
	await secs(0.1)
	want(p.held.is_empty() and Play.S.bags[0] == "handleBag" and not p.asks.visible, "and lays it back")
	# asked from its cogwheel
	_click(on.call(0))
	await secs(0.1)
	want(p.asks.visible and p.asks.peg == 0 and Rect2(Vector2.ZERO, p.size).encloses(Rect2(p.asks.position, p.asks.size)), "a press on the cogwheel asks what it is for, on the glass")
	if main.args.has("pic"): await pic("head_ask")
	_click(on.call(0))
	await secs(0.1)
	want(not p.asks.visible and Play.S.bags[0] == "handleBag", "and shuts it")
	# on the other flaps too, where no pegs are seen
	p.turn_to("Craft")
	await secs(0.2)
	_click(on.call(0))
	await secs(0.1)
	want(p.asks.visible and p.asks.peg == 0, "with the crafting open it is asked as well")
	_click(_at("bag", 23))
	await secs(0.1)
	p.turn_to("Gear")
	await secs(0.1)
	_mouse(_at("bag", 24))
	await secs(0.1)
	Play.S.slots[24] = {"it": "torch", "n": 1}
	Play.S.slots[4] = null
	UI.dirty()
	await secs(0.1)
	tap(KEY_5)
	await secs(0.1)
	want(_s(4) == "torch 1" and _s(24) == "", "5 over a thing in the second bag puts it in the bar")
	tap(KEY_TAB)
	await secs(0.2)

## A chest in the middle with everything about it: out of it, into every bag and back, with the mouse and the keys.
func try_chest() -> void:
	for way: String in ["right", "left"]:
		UI.choices.bags = way
		for m: String in MIXES:
			hang_these(MIXES[m])
			Play.S.chest["t"] = [{"it": "wood", "n": 30}, {"it": "berries", "n": 4}, {"it": "ironBar", "n": 5}, {"it": "salt", "n": 9}, {"it": "sailcloth", "n": 4}, {"it": "charcoal", "n": 20}, {"it": "bearPelt", "n": 1}, {"it": "elmBow", "n": 1}, {"it": "mailShirt", "n": 1}, {"it": "amberNecklace", "n": 1}, {"it": "smokedFish", "n": 5}, null]
			var p := panel_()
			UI.open("bag", "t")
			await secs(0.4)
			boards(p, "%s, %s, a chest" % [way, m])
			var off: Vector2 = (p.right.get_center() - p.size / 2.0) * p.scale
			want(p.chest == "t" and (absf(off.x) < 2.0 or m == "most" or p.size.y < 800.0 and way == "right" and p.right.position.x == p.pack.position.x), "%s: it stands in the middle, %d aside and %d over it" % [m, off.x, -off.y])
			if main.args.has("pic"): await pic("chest_%s_%s" % [way, m])
			for k in 4:
				if Satchels.size(k) == 0: continue
				var last := Satchels.from(k) + Satchels.size(k) - 1
				_drag(_at("chest", 3), _at("bag", last))
				await secs(0.1)
				var there := _s(last)
				_drag(_at("bag", last), _at("chest", 3))
				await secs(0.1)
				want(there == "salt 9" and _s(last) == "" and Play.S.chest.t[3] and Play.S.chest.t[3].n == 9, "%s: salt out of the chest into bag %d and back" % [m, k + 1])
			UI.shut()
			await secs(0.2)
	UI.choices.bags = "right"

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
	# a press on the sack's cogwheel, and three on the board that opens
	var sack: int = Play.S.bags.find("clothSack")
	var pouch: int = Play.S.bags.find("beltPouch")
	_click(p.cog(sack).get_center())
	await secs(0.2)
	want(p.asks.visible and p.asks.peg == sack, "a press on its cogwheel asks what it is for")
	if main.args.has("pic"): await pic("kinds_ask")
	for k in ["food", "beast"]: _click(p.asks.position + p.asks._row(_line(k)).get_center())
	want(Play.S.bag_for[sack] == ["food", "beast"], "two kinds ticked: %s" % [Play.S.bag_for])
	want(p.wins.keys().all(func(k: int) -> bool: return not Rect2(p.asks.position, p.asks.size).intersects(p.head(k))), "it covers no bag's cogwheel")
	_click(p.cog(pouch).get_center())
	await secs(0.1)
	want(p.asks.visible and p.asks.peg == pouch, "a press on another bag's brings it there")
	_click(_at("bag", 23))
	await secs(0.1)
	want(not p.asks.visible and p.held.is_empty(), "a press beside it shuts it")
	_click(p.cog(pouch).get_center())
	await secs(0.1)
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
		if k in Play.S.bag_for[sack]: want(range(Satchels.from(sack), Satchels.from(sack) + Satchels.size(sack)).all(func(j: int) -> bool: return Play.S.slots[j] != null), "%s lies outside only because the sack is full" % Play.S.slots[i].it)
	if main.args.has("pic"): await pic("kinds_sorted")
	# what he picks up goes where it is meant to
	Play.spend("elmWood", Play.count("elmWood"))
	for i in Satchels.size(pouch): Play.S.slots[Satchels.from(pouch) + i] = null
	Play.give("elmWood", 3)
	want(Play.S.slots[Satchels.from(pouch)] and Play.S.slots[Satchels.from(pouch)].it == "elmWood", "elm picked up goes into the pouch by itself")
	for i in Play.S.slots.size(): if Play.S.slots[i] == null and i >= Satchels.from(sack) and i < Satchels.from(sack) + Satchels.size(sack): Play.S.slots[i] = {"it": "stone", "n": 1}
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
	want(absf(p.right.get_center().x - p.size.x / 2.0) < 1.0, "a chest in the middle of the glass here too")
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
	want(var_to_str(Play.S.slots) == was and Play.S.slots.size() == 54, "with three bags hung on all of it comes back: %d places" % Play.S.slots.size())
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
	# one from when a sack had twelve, full to the brim: nothing of it is lost, and it is the same the next time it is opened
	d = str_to_var(var_to_str(Play.fresh()))
	d.bags = ["beltPouch", "clothSack", null, "clothSack"]
	d.slots.resize(24 + 4 + 12 + 12)
	for i in d.slots.size(): d.slots[i] = {"it": its[i], "n": 1}
	d.slots[11] = null
	Play.take_over(str_to_var(var_to_str(d)))
	want(Play.S.slots.size() == 24 + 4 + 6 + 6 and Play.S.slots[28].it == its[28] and Play.S.slots[34].it == its[40], "two sacks of twelve are of six: %d places" % Play.S.slots.size())
	Crafting.start()
	lost = []
	for i in d.slots.size(): if d.slots[i] and Play.count(its[i]) + _at_his_feet(its[i]) != 1: lost.append(its[i])
	want(lost.is_empty(), "and all that lay in them is his: lost %s" % [lost])
	var twice: String = var_to_str(Play.S.slots)
	Play.take_over(str_to_var(var_to_str(Play.S)))
	want(var_to_str(Play.S.slots) == twice, "opened again it is as it was")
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

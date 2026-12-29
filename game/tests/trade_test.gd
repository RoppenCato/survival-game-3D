extends "res://tests/fight_test.gd"
## Buying and selling, and the metals (chapter 2):   sh tools/run.sh bot=trade_test [only=deal,dear,odd,shelf,smithy,quiver,look] [out=C:/folder]

func play() -> void:
	Fight.start()
	Beasts.tick(0.0)
	Arena.O.wear = "leather"
	Arena.O.arms = ["ironSword"]
	Arena.start()
	Main.it.sky.hour = 12.0
	for p: String in String(main.args.get("only", "deal,back,dear,odd,shelf,smithy,quiver")).split(","):
		say("== " + p)
		await call("_" + p)

func ok(what: String, yes: bool, more := "") -> void: want(yes, what + ("  (" + more + ")" if more else ""))

func empty() -> void:
	for i in Play.SLOTS: Play.S.slots[i] = null
	Play.S.trade = {}
	Play.S.sheaf = {}
	Play.S.arrows = 0
	Play.S.flints = 0
	Play.S.hand = -1

func _deal() -> void:
	empty()
	Play.give("silver", 100, true)
	Trade.open("skjalm")
	await beat(3)
	ok("the board is open", UI.is_open() == "market")
	var m: UiMarket = UI.it.panels.market
	var cost := Trade.price("shortSeax")
	m.press({"side": "his", "it": "shortSeax"})
	ok("a seax is bought for its price", Play.count("shortSeax") == 1 and Play.count("silver") == 100 - cost, "%d silver left" % Play.count("silver"))
	ok("and he has one fewer", Trade.left("skjalm", "shortSeax") == 1)
	ok("he says something to it", m.said != "")
	m.press({"side": "his", "it": "ironArrow"})
	ok("arrows go by the ten, into the quiver", Play.count("ironArrow") == 10)
	var had := Play.count("silver")
	m.press({"side": "mine", "it": "shortSeax"})
	ok("sold again for half", Play.count("shortSeax") == 0 and Play.count("silver") == had + int(Trade.offer("shortSeax").s), "%d" % (Play.count("silver") - had))
	Play.give("berries", 10, true)
	had = Play.count("silver")
	m.press({"side": "mine", "it": "berries"})
	ok("the arms man wants no berries", Play.count("berries") == 10 and Play.count("silver") == had)
	UI.shut()
	Trade.open("bodil")
	m.press({"side": "mine", "it": "berries"})
	ok("the food woman takes them by the handful", Play.count("berries") == 0 and Play.count("silver") == had + 1, "%d berries, %d silver" % [Play.count("berries"), Play.count("silver")])
	UI.shut()

## Oddny in the north has two apples at a dear price, and takes none back at it.
func _dear() -> void:
	empty()
	Play.give("silver", 20, true)
	Trade.open("oddny")
	await beat(3)
	var m: UiMarket = UI.it.panels.market
	ok("two apples lie there at eight silver", Trade.left("oddny", "apple") == 2 and Trade.price_of("oddny", "apple") == 8, "%d at %d" % [Trade.left("oddny", "apple"), Trade.price_of("oddny", "apple")])
	for i in 3: m.press({"side": "his", "it": "apple"})
	ok("he gets the two and no third", Play.count("apple") == 2 and Play.count("silver") == 4, "%d apples, %d silver" % [Play.count("apple"), Play.count("silver")])
	m.press({"side": "mine", "it": "apple"})
	ok("she takes none of them back", Play.count("apple") == 2 and Play.count("silver") == 4)
	UI.shut()

## What was sold by mistake is bought again for the same silver, today; not twice, and not tomorrow.
func _back() -> void:
	empty()
	Play.give("flintAxe", 1, true)
	Trade.open("skjalm")
	await beat(3)
	var m: UiMarket = UI.it.panels.market
	var was := m.wares().size()
	m.press({"side": "mine", "it": "flintAxe"})
	ok("his axe is sold, and lies on the board", Play.count("flintAxe") == 0 and m.wares().size() == was + 1 and Trade.left("skjalm", "flintAxe") == 1, "%d silver" % Play.count("silver"))
	m.press({"side": "his", "it": "flintAxe"})
	ok("he has it again, and no silver", Play.count("flintAxe") == 1 and Play.count("silver") == 0 and m.wares().size() == was)
	m.press({"side": "his", "it": "flintAxe"})
	ok("there is no second", Play.count("flintAxe") == 1)
	for it: String in ["flintAxe", "elmBow", "flintPick", "flintSpear", "bow"]:      # one of each is worth a piece of silver
		if Play.count(it) == 0: Play.give(it, 1, true)
		m.press({"side": "mine", "it": it})
	ok("the last four lie out", m.wares().size() == was + Trade.BACK and not "flintAxe" in m.wares())
	await beat(3)
	await snap("back")
	UI.shut()
	Play.S.day.n += 1
	Trade.open("skjalm")
	ok("the day after they are gone", not "elmBow" in Trade.wares("skjalm"))
	UI.shut()

func _odd() -> void:
	empty()
	Play.give("silver", 3, true)
	Trade.open("skjalm")
	var m: UiMarket = UI.it.panels.market
	m.press({"side": "his", "it": "ironSword"})
	ok("too poor: nothing changes hands", Play.count("ironSword") == 0 and Play.count("silver") == 3)
	empty()
	for i in Play.SLOTS: Play.S.slots[i] = {"it": "stoneAxe", "n": 1}
	Play.S.slots[5] = {"it": "silver", "n": 500}
	Trade.fill("skjalm")
	m.press({"side": "his", "it": "ironSword"})
	ok("a full bag: nothing is paid", Play.count("silver") == 500)
	m.press({"side": "his", "it": "ironArrow"}, 5)
	ok("five lots of arrows at once", Play.count("ironArrow") == 50, "%d" % Play.count("ironArrow"))
	m.press({"side": "his", "it": "ironArrow"}, 5)
	ok("and the shelf is empty after sixty", Play.count("ironArrow") == 60 and Trade.left("skjalm", "ironArrow") == 0)
	empty()
	Play.S.slots[7] = {"it": "bell", "n": 1}
	Play.drop(7)
	ok("a bell somebody waits for is not thrown away", Play.count("bell") == 1)
	ok("nor sold", not Trade.wants("eadric", "bell") and not Trade.wants("skjalm", "silver"))
	for id: String in Trade.WHO:
		for it: String in Trade.WHO[id].sells.keys() + Trade.WHO[id].rare:
			if not Play.ITEM.has(it): ok("%s sells a thing that is: %s" % [id, it], false)
			elif Trade.worth(it) <= 0.0: ok("%s has a price" % it, false)
			elif Trade.price(it) <= int(Trade.offer(it).s) * Trade.lot(it) / float(Trade.offer(it).n): ok("%s is not sold for more than it costs" % it, false)
	UI.shut()

func _shelf() -> void:
	empty()
	Play.give("silver", 900, true)
	Trade.open("eadric")
	Trade.buy("eadric", "ironBar", 16)
	ok("he is bought out of iron", Trade.left("eadric", "ironBar") == 0)
	UI.shut()
	Play.S.day.n += 1
	Trade.fill("eadric")
	ok("after a day half has come in", Trade.left("eadric", "ironBar") == 8, "%d" % Trade.left("eadric", "ironBar"))
	Play.S.day.n += 2
	Trade.fill("eadric")
	ok("then all", Trade.left("eadric", "ironBar") == 16)
	var seen := {}
	for i in 24:
		Play.S.day.n += 1
		for k: String in Trade.out("skjalm"): seen[k] = 1
	ok("every rare thing lies out some day", seen.size() == Trade.WHO.skjalm.rare.size(), str(seen.keys()))
	var was: Dictionary = str_to_var(var_to_str(Play.S))
	ok("it is kept in a save", was.trade.eadric.left.ironBar == 16)

func _smithy() -> void:
	empty()
	Play.S.did.erase("talk:arnor:copper")
	Play.S.held.erase("ironBar")
	ok("no furnace before he has been told", not Smithy.may())
	Play.S.did["talk:arnor:copper"] = 1
	ok("then he may", Smithy.may() and Ch1.may_build("furnace"))
	var h: Hero = main.hero
	var at := h.p + Vector3(1.6, 0, 0)
	for q: Array in [["charClamp", 0.0], ["furnace", 1.5], ["anvil", 3.0], ["smithHearth", 4.6]]:
		var a := float(q[1])
		var p := h.p + Vector3(cos(a), 0, sin(a)) * 2.2
		ok("%s stands" % q[0], Build.place(q[0], p.x, Land.height(p.x, p.z), p.z, a) != null)
	for r: Dictionary in Play.RECIPES:
		if r.get("at") in ["clamp", "furnace", "anvil"]: ok("%s: made where it is made" % r.it, Play.ITEM.has(r.it) and Smithy.KIND.has(r.at))
	await beat(5)
	ok("he stands at all three", Smithy.by("clamp") != null and Smithy.by("furnace") != null and Smithy.by("anvil") != null)
	Play.S.did.erase("forged")
	for q: Array in [["wood", 50], ["wood", 20], ["copperOre", 8]]: Play.give(q[0], q[1], true)
	for it: String in ["charcoal", "copperBar", "copperBar", "copperBar", "copperAxe"]: await _make(it)
	ok("an axe of his own copper", Play.count("copperAxe") == 1 and Play.count("copperBar") == 1, "%d bars left" % Play.count("copperBar"))
	ok("that is told to the quests", Play.S.did.get("forged", 0) == 1)
	ok("ore in his hand: the bar and the coal are known", Play.known().any(func(r: Dictionary) -> bool: return r.it == "copperBar"))

## Made as he does it: with the board open, till the time is up.
func _make(it: String) -> void:
	var r: Dictionary = Play.RECIPES.filter(func(q: Dictionary) -> bool: return q.it == it)[0]
	if UI.is_open() != "bag": UI.open("bag")
	await beat(2)
	var had := Play.count(it)
	if not Crafting.begin(r): ok("%s is begun" % it, false, "by %s, enough %s" % [Play.by_what(r), Play.can(r.c)])
	for i in 600:
		if Crafting.job.is_empty(): break
		Crafting.tick(1.0 / 60.0)
	ok("%s is made" % it, Play.count(it) == had + int(r.get("n", 1)))

func _quiver() -> void:
	empty()
	he(["hornBow"], "leather", false)
	Play.S.gear.quiver = "quiver"
	Play.S.arrows = 5
	Play.S.flints = 0
	Play.S.sheaf = {}
	ok("wooden ones when there are no others", Play.nocked() == "arrow")
	Play.give("ironArrow", 10, true)
	Play.give("bodkinArrow", 3, true)
	ok("the best is drawn first", Play.nocked() == "bodkinArrow")
	Play.next_arrows()
	ok("V turns to the next", Play.nocked() == "ironArrow", Play.nocked())
	Play.next_arrows()
	Play.next_arrows()
	ok("and round again", Play.nocked() == "bodkinArrow", Play.nocked())
	var b := post("farmer", 7.0)
	var sent := []
	for i in 4:
		Play.S.st = 100.0
		b.hp = 9999.0
		Fight.guard(true)
		await beat(130)
		Fight.press(true)
		var last_: Dictionary = Fight._arrows[-1] if Fight._arrows else {}
		sent.append(last_.get("it", ""))
		await beat(3)
		Fight.press(false)
		Fight._arrows.clear()      # one that lies near he would take up again
		await beat(20)
		Fight.guard(false)
		await beat(30)
	ok("three bodkins and then iron", sent == ["bodkinArrow", "bodkinArrow", "bodkinArrow", "ironArrow"], str(sent))

func _look() -> void:
	empty()
	for q: Array in [["silver", 86], ["ironSword", 1], ["wolfPelt", 4], ["leather", 9], ["berries", 12], ["copperOre", 24], ["raidAxe", 1], ["antler", 3], ["wood", 40], ["paintShield", 1]]: Play.give(q[0], q[1], true)
	for id: String in String(main.args.get("who", "skjalm,eadric")).split(","):
		Trade.open(id)
		await beat(20)
		await snap("market_" + id)
		UI.shut()
		await beat(4)

func snap(name_: String) -> void:
	for i in 40: main.step(1.0 / 60.0)
	for i in 2: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [str(main.args.get("out", ".")), name_], 0.92)

## Pictures of his smithy at work and of the boards by it (only=forge out=C:/folder).
func _forge() -> void:
	empty()
	Arena.clear()
	Arena.O.wear = "padded"
	Arena.O.shield = false
	Arena.gear()
	empty()
	Play.S.did["talk:arnor:copper"] = 1
	var h: Hero = main.hero
	h.place(Arena.at, PI)
	h.one = {}      # he was getting up
	for q: Array in [["charClamp", -3.4, -1.2, 0.0], ["furnace", -1.9, -3.0, 0.2], ["anvil", 0.0, -1.35, 0.0], ["smithHearth", 1.9, -2.6, 0.0]]:
		var p := h.p + Vector3(q[1], 0, q[2])
		ok("%s stands" % q[0], Build.place(q[0], p.x, Land.height(p.x, p.z), p.z, q[3]) != null)
	for q: Array in [["ironBar", 12], ["copperBar", 6], ["charcoal", 12], ["wood", 40], ["leather", 9], ["sailcloth", 9], ["flax", 9], ["ironAxe", 0]]: if q[1]: Play.give(q[0], q[1], true)
	var B: UiBag = UI.it.panels.bag
	for it: String in ["beardedAxe", "mailShirt", "paintShield", "paddedCoat"]:      # each on the board of the place it is made at
		UI.shut(true)
		UI.open("bag", "at:" + UiMaking.place_of(Play.RECIPES.filter(func(q: Dictionary) -> bool: return q.it == it)[0]))
		await beat(10)
		B.making.choose(it, true)
		B.making.refresh()
		await snap("card_" + it)
	var r: Dictionary = Play.RECIPES.filter(func(q: Dictionary) -> bool: return q.it == "beardedAxe")[0]
	UI.shut(true)
	UI.open("bag", "at:anvil")      # the last card lay on a board whose place does not stand here, and shut
	await beat(3)
	ok("begun", Crafting.begin(r))
	main.free_eye = true
	for i in 9:
		for j in 9: main.step(1.0 / 60.0)
		var c := h.p + Vector3(0, 0.95, -0.7)
		say("%.2f of %.2f, blow %d, %.90s" % [Crafting.job.get("t", -1.0), Crafting.job.get("dur", 0.0), Smithy._blow, h.one])
		main.cam.fov = 40.0
		main.cam.global_position = c + Vector3(3.0, 0.7, -1.7)
		main.cam.look_at(c)
		UI.it.visible = false
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/forge%d.jpg" % [str(main.args.get("out", ".")), i], 0.92)
	UI.it.visible = true
	ok("he holds the hammer", Play.tool == "smithHammer")
	for i in 60 * 12:
		if Crafting.job.is_empty(): break
		main.step(1.0 / 60.0)
	ok("made, and the hammer laid down", Play.count("beardedAxe") == 1 and Play.tool == null)
	ok("begun again", Crafting.begin(r) or not Play.can(r.c))
	for i in 30: main.step(1.0 / 60.0)
	Crafting.stop()
	ok("called off: the hammer laid down", Play.tool == null)
	main.free_eye = false

extends Bot
## Every screen of the glass with things in it, and every press tried:   W=3440 H=1440 sh tools/run.sh bot=ui_test out=C:/folder only=hud,bag clock=11
## Without `only` all of them. `pic=1` writes the pictures; the presses are always tried.

var shots := false

func play() -> void:
	shots = main.args.has("pic")
	var which: PackedStringArray = main.args.get("only", "hud,glass,bag,craft,chest,shop,wrong,map,mini,book,menu,title,build").split(",")
	main.sky.hour = float(main.args.get("clock", "11"))
	main.sky.pace = 0.0
	main.sky.tick(0.0, true)
	stand_in()
	if main.args.has("letters"):      # as if he had set the letters and boards: letters=1.3
		UI.choices.size = float(main.args.letters)
		UI.fit()
		await step(3)
	for q in which:
		await call("see_" + q)
		if UI.is_open(): UI.shut(true)
		await step(4)

## A bag, a few days and some quests, as if he had played a while.
func stand_in() -> void:
	var S: Dictionary = Play.S
	S.name = "Eirik"
	var l := [["stoneAxe", 1], ["bow", 1], ["torch", 3], ["roastVenison", 4], ["berries", 12], null, ["wood", 42], ["stone", 18], ["fiber", 27], ["leather", 6], ["sinew", 2], ["flint", 7], ["woodSword", 1], ["boarMeat", 3], ["wolfPelt", 2], ["antler", 1], ["wood", 50]]
	for i in l.size(): S.slots[i] = {"it": l[i][0], "n": l[i][1]} if l[i] else null
	S.hand = 0
	S.gear = {"tunic": "tunic", "shoes": "shoes", "quiver": "quiver"}
	S.arrows = 23
	S.wait = {"berries": 70.0}
	S.buffs = {"drink": {"it": "cider", "st": 42, "run": 0.03, "t": 610.0, "long": 1080.0}, "food": {"it": "boarStew", "hp": 34, "mend": 2, "t": 200.0, "long": 900.0}}
	for k in Play.ITEM: if k in ["wood", "stone", "fiber", "leather", "sinew", "flint", "quiver", "wolfPelt", "elmWood", "fish", "roseroot", "flax"]: S.held[k] = 1
	for k in ["big", "l_fish", "d_boarStew", "l_ship"]: S.held[k] = 1
	for r in Play.known(): S.seen["r_" + r.it] = 1 if r.it in ["elmBow", "wolfCloak"] else 2
	S.day = {"n": 6, "t": 11.0}
	S.hp = 84.0
	S.st = 96.0
	UI.dirty()

func snap(name: String) -> void:
	for i in 3:
		main.step(F)
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	if not shots: return
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, name])
	print("   picture ", name)

## Where a control or a point of one stands, pressed as his mouse would.
func mouse(at: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = at
	e.global_position = at
	get_viewport().push_input(e, true)

func press(at: Vector2, b := MOUSE_BUTTON_LEFT, on := true, shift := false, ctrl := false) -> void:
	mouse(at)
	var e := InputEventMouseButton.new()
	e.button_index = b
	e.pressed = on
	e.position = at
	e.global_position = at
	e.shift_pressed = shift
	e.ctrl_pressed = ctrl
	get_viewport().push_input(e, true)

func tick(n := 2) -> void:
	for i in n:
		main.step(F)
		await get_tree().process_frame

## Presses something on a panel by what is written on it (the bot's own way counts in the window's points, not in units).
func press_on(text: String) -> bool:
	for i in 2: await get_tree().process_frame
	var c := _find(UI.it, text)
	if c == null:
		say("!! nothing on the panel says " + text)
		return false
	click_at(c.get_global_rect().get_center())
	await tick()
	return true

## The large button of the crafting board (the flap has the same word on it).
func craft_it() -> void:
	for i in 2: await get_tree().process_frame
	click_at(UI.it.panels.bag.making.button.get_global_rect().get_center())
	await tick()

## The flap of the bag's screen (where the bags hang at the right the making is one of them).
func flap(n: String) -> void:
	if UiBag.beside() and UI.it.panels.bag.page != n: await press_on(n)
	await tick()

func see_hud() -> void:
	var h: Vector3 = main.hero.p
	await secs(0.6)
	UI.toast("wood", 3)
	UI.toast("wood", 2)
	UI.toast("flint", 2)
	UI.quest("A roof for Arnor", false)
	UI.made_news = [{"title": "Quiver, Leather tunic, Leather shoes", "its": ["quiver", "tunic", "shoes"], "of": [], "done": false, "age": 0.0, "long": 4.6}]
	main.hud.asked = {"label": "Mend the wall", "x": h.x + 1.5, "y": h.y + 1.6, "z": h.z + 1.5, "c": {"wood": 4, "leather": 9}}
	await secs(0.7)
	await snap("hud1")
	want(UI.toasts.size() == 2 and UI.toasts[0].n == 5, "the same thing taken twice is told once, +5")
	want(UI.toasts[0].row == UI.toasts[1].row, "what comes at one go is one row")
	UI.toast("leather", 4)
	await secs(0.1)
	want(UI.toasts[2].row > UI.toasts[1].row, "what comes later has a row of its own")
	for q in ["wood", "fiber", "sinew", "stone", "flint", "antler"]: UI.toast(q, 2)
	await secs(0.3)
	await snap("hud1b")
	UI.toasts = []
	UI.made_news = []
	for q in ["leather", "wood", "stone", "quiver"]: Play.S.held[q] = 1
	Play.S.quests["quest.bow"] = {"s": "open", "shown": []}
	for r in Play.known(): Play.S.seen.erase("r_" + r.it)
	UI.fresh()
	want(UI.made_news.size() == 1 and UI.made_news[0].its.size() == 3 and UI.made_news[0].its[0] in ["bow", "quiver"], "many at once: three are told, first what a quest waits for (%s)" % UI.made_news[0].title)
	await secs(0.6)
	await snap("hud1c")
	main.hud.asked = null
	UI.card("Thorgunnastad", "Summer, the sixth day")
	Play.S.hp = 21.0
	UI.keys([["W A S D", "run"], ["Shift", "sprint"], ["Left mouse", "strike"], ["E", "pick up and use"]], 9.0)
	UI.note("The bag is full")
	await secs(1.0)
	await snap("hud2")
	main.view.yaw = 2.6
	main.view.pitch = 0.05
	await secs(0.7)
	await snap("hud2b")
	Play.S.hp = 84.0
	UI.speech("Arnor", "I am Arnor. I was the smith, before our village was attacked. There's not much left to stand under, but the well is good and the straw is dry.", true)
	Play.talk = {"who": "Arnor", "t": ["a", "b"], "i": 0, "then": Callable(), "q": null}
	await secs(0.5)
	await snap("hud3")
	Play.talk = null
	UI.speech(null)
	var called := [0]
	UI.fade(func(): called[0] += 1, 0.4, "Night")
	await secs(1.0)
	await snap("fade")
	await secs(1.6)
	want(called[0] == 1 and UI.fading == null, "a fade calls its deed once and opens again")

## What stands on the glass all at once, clear of each other and of the edges, by day, by night and in snow: the staves, what is at work in him, his slips, the bar of six, the arrows, his work, the runes; and the bar while he builds.
func see_glass() -> void:
	var hud: Hud = main.hud
	Play.S.slips = ["quiver", "tunic", "stoneAxe"]
	Play.S.hand = 1
	Play.S.slots[7] = {"it": "arrow", "n": 23}
	for k in ["arrow", "flintArrow"]: Play.S.held[k] = 1
	Crafting.begin(Play.known().filter(func(r: Dictionary) -> bool: return r.it == "torch")[0], 3)
	want(not Crafting.job.is_empty(), "his hands are at work with the bag shut")
	Play.S.rune_on = ["height", "stoneGuard", "slide"].filter(func(id: String) -> bool: return Runes.DEF.has(id))
	Play.S.rune_wait = {"height": 6.4}
	for q: Array in [["day", 11.0, "summer", 84.0], ["night", 0.5, "summer", 22.0], ["snow", 12.0, "winter", 52.0]]:
		Play.S.day.t = q[1]
		main.sky.hour = q[1]
		Sky3.set_season(q[2], true)
		main.sky.tick(0.0, true)
		Play.S.hp = q[3]
		await secs(0.35)
		await snap("glass_" + q[0])
	var all := Rect2(Vector2.ZERO, hud.size)
	for how in ["side", "belt"]:      # low on the glass (Robin, 2026-12-30)
		UI.choices.bars = how
		Play.S.hp = 40.0
		Play.S.st = 30.0
		await secs(0.4)
		var six := Rect2(hud.belt_at(0) - Vector2.ONE * Hud.CELL / 2.0 - Hud.STRAP, UiLook.measure("belt6"))
		var low := Rect2(hud.vitals.position, hud.vitals.size)
		want(hud.vitals.visible and all.encloses(low) and not low.grow(-6.0).intersects(six), "%s: his health is whole on the glass and clear of the bar of six" % how)
		for b: Array in hud.buffs_at(): want(all.has_point(b[1] + Vector2(-26, 36)) and not six.has_point(b[1] + Vector2(26, 0)) and not low.has_point(b[1]), "%s: what is at work in him stands low, beside the bar of six" % how)
	UI.choices.bars = "corner"
	await secs(0.1)
	var staves := Rect2(hud._bars_at(), Vector2(hud._long(), Hud.STAVES.y))
	var strap := Rect2(hud.belt_at(0) - Vector2.ONE * Hud.CELL / 2.0 - Hud.STRAP, UiLook.measure("belt6"))
	want(all.encloses(staves) and all.encloses(strap), "the staves and the belt are whole on the glass")
	for b: Array in hud.buffs_at(): want(not staves.has_point(b[1] - Vector2(0, 24)) and b[1].y + 38.0 < 178.0, "what is at work in him stands between the staves and the slips")
	Play.S.gear.tunic = null
	var short := hud._long()
	Play.S.buffs["food"] = {"it": "boarStew", "hp": 200, "t": 200.0, "long": 900.0}
	want(hud._long() > short and hud._long() <= Hud.STAVES.x, "more health, a longer stave (%d, then %d)" % [short, hud._long()])
	await snap("glass_long")
	UI.made_news = [{"title": "Quiver, Leather tunic, Leather shoes", "its": ["quiver", "tunic", "shoes"], "of": [], "done": false, "age": 0.5, "long": 9.0}]
	var news := Rect2(hud._news_at() - Vector2(0, 31), Vector2(hud._ribbon_wide(UI.made_news[0], Hud.NEWS, UI.made_news[0].title), 62))
	want(not news.intersects(strap) and not news.intersects(Rect2(hud.size.x / 2.0 - 264.0, hud.size.y - 84.0, 56, 56)), "the news is clear of the bar of six and of his work")
	await snap("glass_news")
	UI.made_news = []
	Crafting.stop()
	Builder.open(true)
	await secs(0.3)
	await snap("glass_build")
	Builder.open(false)
	Play.S.slips = []
	Play.S.rune_on = []
	Play.S.rune_wait = {}
	Sky3.set_season("summer", true)
	main.sky.hour = float(main.args.get("clock", "11"))
	main.sky.tick(0.0, true)
	stand_in()

## A point beside his boards, where the world is, and nothing of the glass's own.
func bare() -> Vector2:
	var B: UiBag = UI.it.panels.bag
	for y in range(300, int(main.hud.size.y) - 20, 14):
		for x in range(int(main.hud.size.x / 2.0), int(main.hud.size.x) - 80, 14):
			if not B.on_board(Vector2(x, y) / B.scale) and not B.on_board(Vector2(x + 70, y) / B.scale): return Vector2(x, y)
	return Vector2(6, main.hud.size.y - 6.0)

func cell(k: String, i: Variant) -> Vector2:
	for c in UI.it.panels.bag.cells():
		if c.k == k and str(c.i) == str(i): return c.r.get_center()
	return Vector2.ZERO

func drag(a: Vector2, b: Vector2, ctrl := false) -> void:
	press(a, MOUSE_BUTTON_LEFT, true, false, ctrl)
	mouse(a.lerp(b, 0.5))
	mouse(b)
	press(b, MOUSE_BUTTON_LEFT, false)

func click_at(p: Vector2, b := MOUSE_BUTTON_LEFT, shift := false, ctrl := false) -> void:
	press(p, b, true, shift, ctrl)
	press(p, b, false, shift, ctrl)

func n(i: int) -> int: return int(Play.S.slots[i].n) if Play.S.slots[i] else 0
func it(i: int) -> String: return Play.S.slots[i].it if Play.S.slots[i] else ""

func see_bag() -> void:
	tap(KEY_TAB)
	await tick()
	want(UI.is_open() == "bag", "Tab opens the bag")
	await flap("Gear")
	mouse(cell("bag", 0))
	await secs(0.3)
	await snap("bag1")
	want(UI.it.tip.showing.get("name") == "Stone axe" and UI.it.tip.showing.rows.any(func(r: Array) -> bool: return r[0] == "Damage"), "the card of what the pointer is on tells its numbers")
	# what is at work in him says what it gives, and for how long
	for q: Array in main.hud.buffs_at():
		mouse(q[1])
		await secs(0.3)
		var card: Dictionary = UI.it.tip.showing
		want(card.get("name") == Play.ITEM[Play.S.buffs[q[0]].it].n and UI.it.tip.visible, "the pointer on the %s: %s" % [q[0], card.get("rows")])
	await snap("buff")
	mouse(bare())
	await secs(0.2)
	want(not UI.it.tip.visible, "and beside it no card")
	drag(cell("bag", 7), cell("bag", 5))
	await tick()
	want(it(5) == "stone" and n(5) == 18 and it(7) == "", "a thing dragged goes to the empty place")
	drag(cell("bag", 6), cell("bag", 16))
	await tick()
	want(n(16) == 50 and n(6) == 42 or n(16) == 42 and n(6) == 50, "a pile onto a full one changes places")
	drag(cell("bag", 8), cell("bag", 20), true)
	await tick()
	want(n(8) == 13 and n(20) == 14 and it(20) == "fiber", "with Ctrl half of it: %d and %d" % [n(8), n(20)])
	click_at(cell("bag", 20))
	await tick()
	click_at(cell("bag", 8))
	await tick()
	want(n(8) == 27 and it(20) == "", "pressed twice it is laid together again")
	click_at(cell("bag", 14), MOUSE_BUTTON_LEFT, true)
	await tick()
	want(it(14) == "wolfPelt" or it(14) == "", "Shift sends it to the bar and back")
	click_at(cell("gear", "tunic"), MOUSE_BUTTON_RIGHT)
	await tick()
	want(Play.S.gear.get("tunic") == null and Play.count("tunic") == 1, "right click takes the tunic off")
	var at := -1
	for i in 24: if it(i) == "tunic": at = i
	click_at(cell("bag", at), MOUSE_BUTTON_RIGHT)
	await tick()
	want(Play.S.gear.get("tunic") == "tunic", "and puts it on")
	click_at(cell("gear", "shoes"), MOUSE_BUTTON_LEFT)
	await tick()
	click_at(cell("bag", 21))
	await tick()
	want(it(21) == "shoes" and Play.S.gear.get("shoes") == null, "the shoes lie where they were laid")
	drag(cell("bag", 21), cell("gear", "shoes"))
	await tick()
	want(Play.S.gear.get("shoes") == "shoes", "and are dragged on again")
	mouse(cell("bag", 12))
	tap(KEY_6)
	await tick()
	want(it(5) == "woodSword", "6 over the sword puts it in the bar")
	var was := Play.count("stoneAxe")
	Play.S.did.erase("made:torch")
	await flap("Craft")
	UI.it.panels.bag.making.choose("torch")
	await tick()
	was = Play.count("torch")
	await craft_it()
	want(Play.count("torch") == was and Crafting.job, "it takes a while")
	await secs(1.1)
	want(Play.count("torch") == was + 2 and Crafting.job.is_empty(), "and Craft gives two torches")
	mouse(Vector2(20, 20))
	await secs(0.4)
	await snap("bag2")
	# Q lays the rows under the bar in order; the bar stays
	var had := {}
	for q in Play.S.slots: if q: had[q.it] = int(had.get(q.it, 0)) + int(q.n)
	var bar: Array = Play.S.slots.slice(0, 6).map(func(q): return q.it if q else "")
	tap(KEY_Q)
	await tick()
	var now := {}
	for q in Play.S.slots: if q: now[q.it] = int(now.get(q.it, 0)) + int(q.n)
	want(had == now and bar == Play.S.slots.slice(0, 6).map(func(q): return q.it if q else ""), "Q sorts the bag, loses nothing and leaves the bar")
	if not UiBag.beside():
		await press_on("Stats")
		await secs(0.2)
		await snap("bag_stats")
	await press_on("Gear")
	for i in 3:
		mouse(UI.it.panels.bag.left.position + UiBag.SHELF.position + Vector2(UiBag.SHELF.size.x * (i + 0.5) / 3.0, 12.0))
		await secs(0.2)
		want(UI.it.tip.visible and UI.it.tip.showing.name == UiBag.short()[i][2].name, "the shelf under him tells: %s" % UI.it.tip.showing.get("name"))
	mouse(Vector2(1000, 420))
	# he goes about with it open, and the mouse held beside the boards turns the eye
	var from: Vector3 = main.hero.p
	main.view.yaw = 1.9      # away from the wreck, which stops him
	key(KEY_W)
	await secs(1.0)
	want(main.hero.p.distance_to(from) > 2.5 and UI.is_open() == "bag", "he runs with the bag open: %.1f m in a second" % main.hero.p.distance_to(from))
	await snap("bag_walk")
	key(KEY_W, false)
	await secs(0.3)
	var yaw: float = main.view.yaw
	var mid := bare()
	press(mid)
	var e := InputEventMouseMotion.new()
	e.position = mid + Vector2(60, 0)
	e.screen_relative = Vector2(60, 0)
	e.relative = Vector2(60, 0)
	get_viewport().push_input(e, true)
	press(mid, MOUSE_BUTTON_LEFT, false)
	await tick()
	want(absf(main.view.yaw - yaw) > 0.05 and UI.it.panels.bag.turning == 0, "held beside the boards the mouse turns the eye")
	yaw = main.view.yaw
	mouse(mid + Vector2(90, 0))
	want(main.view.yaw == yaw, "and let go it does not")
	want(not main.hands.lmb and main.hero.one.is_empty(), "a press beside the boards is no blow")
	tap(KEY_TAB)
	await tick()
	want(UI.is_open() == "", "Tab shuts it")

## The crafting board: time, cancel, five at once, a blow, the bench left, the box to tick, the slips.
func see_craft() -> void:
	var M: UiMaking = UI.it.panels.bag.making
	for q: String in ["wood", "fiber", "stone", "leather", "flint", "quiver"]: Play.S.held[q] = 1
	Play.S.slots[6] = {"it": "wood", "n": 50}
	Play.S.slots[7] = {"it": "fiber", "n": 50}
	Play.S.slots[8] = {"it": "stone", "n": 20}
	Play.S.slots[9] = {"it": "leather", "n": 1}
	for i in range(10, 24): Play.S.slots[i] = null
	UI.choices.only_now = false
	tap(KEY_TAB)
	await tick()
	await flap("Craft")
	# the flap is about his own hands: nothing of a bench, a loom or a fire is there, and no heading (Robin, 2026-12-29)
	want(M._rows.has("torch") and M._rows.keys().all(func(k: String) -> bool: return not UiMaking.recipe(k).get("at")), "only what he makes by hand: %s" % [M._rows.keys()])
	mouse(Vector2(1000, 420))
	await secs(0.3)
	M.choose("flintAxe")
	await secs(0.3)
	await snap("craft1")
	await press_on("Only what I can craft now")
	want(UI.choices.only_now and M._rows.keys().all(func(k: String) -> bool: return Play.can(UiMaking.recipe(k).c)), "ticked, only what he has enough for: %s" % [M._rows.keys()])
	want(not M._rows.has("flintAxe"), "no flint, no flint axe")
	await secs(0.3)
	await snap("craft3")
	# five at once, in half the time; the button fills
	M.choose("torch")
	var w := Play.count("wood")
	var t := Play.count("torch")
	key(KEY_SHIFT)
	await tick()
	want(M.button.text == "Craft x5", "with Shift: %s" % M.button.text)
	var b := M.button.get_global_rect().get_center()
	press(b, MOUSE_BUTTON_LEFT, true, true)
	press(b, MOUSE_BUTTON_LEFT, false, true)
	key(KEY_SHIFT, false)
	await secs(1.2)
	want(Play.count("wood") == w - 5 and M.button.text == "Cancel" and absf(Crafting.far() - 0.5) < 0.1, "five are paid for and half made: %.2f" % Crafting.far())
	await snap("craft4")
	await secs(1.5)
	want(Play.count("torch") == mini(t + 10, 99) and Crafting.job.is_empty(), "ten torches in two and a half seconds: %d" % (Play.count("torch") - t))
	# called off, all comes back
	w = Play.count("wood")
	await craft_it()
	await secs(0.4)
	want(Play.count("wood") == w - 1, "a press pays")
	await press_on("Cancel")
	want(Play.count("wood") == w and Crafting.job.is_empty() and M.button.text == "Craft", "Cancel gives it back")
	# a blow breaks it off
	await craft_it()
	await secs(0.3)
	Play.hurt()
	await secs(0.2)
	want(Play.count("wood") == w and Crafting.job.is_empty(), "a blow breaks it off, and gives it back")
	# by hand he goes about meanwhile, with the bag open or shut
	Play.later(0.0, func() -> void: Play._hurt_at = -99.0)
	await secs(0.1)
	t = Play.count("torch")
	await craft_it()
	key(KEY_W)
	await secs(0.3)
	tap(KEY_TAB)
	await secs(0.3)
	want(UI.is_open() == "" and not Crafting.job.is_empty() and main.hero.speed > 2.0, "by hand it goes on as he runs, the bag shut")
	await snap("craft5")
	key(KEY_W, false)
	await secs(0.8)
	want(Play.count("torch") == t + 2, "and is done")
	# a game left in the middle of it, and taken up again
	w = Play.count("wood")
	Crafting.begin(UiMaking.recipe("torch"), 1)
	var kept: Dictionary = JSON.parse_string(JSON.stringify(Play.S.making))
	Crafting.job = {}
	Play.S.making = kept
	Crafting.start()
	want(Play.count("wood") == w and Play.S.making.is_empty(), "what lay in the work when the game was left is his again")
	# at a bench he stays by it
	var h: Vector3 = main.hero.p
	Play.S.slots[9] = {"it": "leather", "n": 9}
	Build.place("bench", h.x + 1.4, h.y, h.z, 0.0)
	tap(KEY_TAB)
	await secs(0.3)
	want(M._rows.keys().all(func(k: String) -> bool: return not UiMaking.recipe(k).get("at")), "Tab beside a bench: still his own hands alone")
	tap(KEY_TAB)
	await secs(0.2)
	want(await use("Work at the bench") and UI.is_open() == "bag", "E at the bench opens it")
	await secs(0.3)
	UI.choices.only_now = false
	M.refresh()
	want(M._rows.has("tunic") and M._rows.keys().all(func(k: String) -> bool: return UiMaking.recipe(k).get("at") == "bench"), "and it is about the bench alone: %s" % [M._rows.keys()])
	want(not UI.it.panels.bag._flap.Craft.visible and M.visible, "no flaps there")
	M.choose("tunic")
	await secs(0.3)
	await snap("craft6")
	var l := Play.count("leather")
	await craft_it()
	await secs(1.2)
	want(not Crafting.job.is_empty() and Play.count("leather") == l - 4, "a tunic takes a second and a half")
	tap(KEY_TAB)
	await secs(0.2)
	want(Crafting.job.is_empty() and Play.count("leather") == l, "the board shut, the work is off and the leather his")
	UI.open("bag", "at:bench")
	await secs(0.2)
	M.choose("tunic")
	await craft_it()
	await secs(0.3)
	await tp(h.x - 8.0, h.z)
	await secs(0.2)
	want(Crafting.job.is_empty() and Play.count("leather") == l, "and so when he leaves the bench")
	want(UI.is_open() == "", "the bench's board shuts as he goes")
	await tp(h.x, h.z)
	UI.open("bag", "at:bench")
	await secs(0.3)
	# pinned up: slips on the glass
	for q: String in ["shield", "elmBow", "shoes", "tunic"]:
		M.choose(q)
		await tick()
		click_at(M.pin.get_global_rect().get_center())
		await tick()
	want(Play.S.slips.size() <= 3 and Play.S.slips[-1] == "tunic", "three slips at most: %s" % [Play.S.slips])
	tap(KEY_TAB)
	await secs(0.4)
	await snap("craft7")
	Play.S.slips = []
	UI.choices.only_now = false

func see_chest() -> void:
	for i in range(6, Play.S.slots.size()): Play.S.slots[i] = null
	Play.S.slots[9] = {"it": "leather", "n": 4}
	Play.S.chest["t"] = [{"it": "wood", "n": 30}, null, {"it": "berries", "n": 4}, null, {"it": "leather", "n": 5}, null, null, null, null, null, null, null]
	UI.open("bag", "t")
	await secs(0.3)
	await snap("chest")
	click_at(cell("chest", 0), MOUSE_BUTTON_RIGHT)
	await tick()
	want(Play.S.chest.t[0] == null, "right click empties a place of the chest")
	var l := n(9)
	click_at(cell("bag", 9), MOUSE_BUTTON_LEFT, true)
	await tick()
	want(Play.S.chest.t[4].n == 5 + l and it(9) == "", "Shift sends the leather onto the leather")
	Play.S.slots[12] = {"it": "berries", "n": 6}
	Play.S.slots[13] = {"it": "rope", "n": 2}
	tap(KEY_Z)
	await tick()
	want(Play.S.chest.t[2].n == 10 and it(12) == "" and it(13) == "rope", "Z puts in what the chest holds already")
	Play.S.slots[12] = {"it": "berries", "n": 1}
	var few := Play.count("berries")
	tap(KEY_V)
	await tick()
	var mine: Array = Play.S.slots.map(func(q): return q.it if q else "")
	var there: Array = Play.S.chest.t.filter(func(q): return q != null)
	tap(KEY_Q)
	await tick()
	want(not there.is_empty() and Play.S.chest.t.slice(0, there.size()).all(func(q): return q != null) and Play.S.chest.t[there.size()] == null and mine == Play.S.slots.map(func(q): return q.it if q else ""), "Q sorts the open chest and leaves the bag")
	want(Play.count("berries") == few + 10 and not Play.S.chest.t.any(func(q): return q and q.it == "berries"), "V fills up what he carries: %d" % Play.count("berries"))
	drag(cell("bag", 0), cell("chest", 7))
	await tick()
	want(Play.S.chest.t[7] and Play.S.chest.t[7].it == "stoneAxe" and Play.S.hand == -1, "his axe laid in the chest leaves his hand")
	drag(cell("chest", 7), cell("bag", 0))
	await tick()
	# beside the boards: thrown down, not destroyed
	Play.S.slots[10] = {"it": "wolfPelt", "n": 3}
	Play.S.gear.shoes = "shoes"
	UI.dirty()
	await secs(0.2)
	for q in [["bag", 10, "wolfPelt", 3], ["gear", "shoes", "shoes", 1]]:
		var lay := func() -> int:
			var m := 0
			for o in Lying._list(): m += int(o.its.get(q[2], 0))
			return m
		if q[0] == "gear" and UiBag.beside():      # what he wears is not there beside a chest
			UI.shut()
			tap(KEY_TAB)
			await tick()
			await flap("Gear")
		var had: int = lay.call()
		click_at(cell(q[0], q[1]))
		await tick()
		click_at(bare())
		await tick()
		want(lay.call() == had + q[3], "%s thrown out of the %s lies at his feet: %d" % [q[2], q[0], lay.call() - had])

func see_shop() -> void:
	Play.S.slots[10] = {"it": "flint", "n": 12}
	Play.S.slots[11] = {"it": "wolfPelt", "n": 3}
	Play.S.slots[9] = {"it": "leather", "n": 9}
	Ch1._swaps()
	await secs(0.3)
	want(UI.is_open() == "shop", "Jorunn's trade stands open")
	await snap("shop1")
	var salt := Play.count("salt")
	await press_on("Swap")
	await tick()
	want(Play.count("salt") > salt, "a swap gives salt")
	await snap("shop2")
	tap(KEY_E)
	await tick()
	want(UI.is_open() == "", "E shuts it")
	Ch1._lessons()
	await secs(0.3)
	await snap("shop3")
	UI.quest_news = []
	UI.quest("A roof for Arnor", false)
	UI.made_news = [{"title": "Elm bow", "it": "elmBow", "done": false, "age": 0.0, "long": 4.6}]
	Snd.heard.clear()
	await secs(1.0)
	want(UI.made_news and UI.made_news[0].age == 0.0 and UI.quest_news[0].age == 0.0 and not "questnew" in Snd.heard, "news waits behind an open board")
	tap(KEY_E)
	await secs(1.0)
	want(UI.made_news and UI.made_news[0].age > 0.5 and Snd.heard.count("questnew") == 1, "and comes when it is shut, its sound once")

## What nobody means to do: presses beside the boards, one board's key while another is up.
func see_wrong() -> void:
	for k in [KEY_TAB, KEY_M, KEY_L, KEY_ESCAPE]:
		tap(k)
		await secs(0.4)
		var was: String = UI.is_open()
		var had := str(Play.S.slots)
		for p in [Vector2(6, 700), Vector2(main.get_window().size.x - 6, 700), Vector2(main.get_window().size.x / 2.0, 6)]:
			click_at(p)
			await tick()
		want(UI.is_open() == was and str(Play.S.slots) == had, "presses beside the %s do nothing" % was)
		for j in [KEY_TAB, KEY_M, KEY_L, KEY_F, KEY_1, KEY_R, KEY_T, KEY_E, KEY_SPACE]:
			tap(j)
			await secs(0.1)
			want(not main.hands.build and str(Play.S.slots) == had, "%s in the %s does no harm" % [OS.get_keycode_string(j), was])
			if UI.is_open() != was:
				if UI.is_open(): UI.shut(true)
				await secs(0.2)
				tap(k)
				await secs(0.4)
		if UI.is_open(): UI.shut(true)
		await secs(0.2)

func see_menu() -> void:
	UI.open("menu")
	await secs(0.3)
	await snap("menu1")
	await press_on("Picture")
	await snap("menu2")
	for q: Array in [["And what you take", "both"], ["What you deal", "dealt"]]:
		await press_on(q[0])
		want(UI.choices.numbers == q[1], "damage numbers: %s by one press" % q[0])
	for q: Array in [["All near you", "near"], ["Whom you look at", "one"]]:
		await press_on(q[0])
		want(UI.choices.names == q[1], "names over people: %s by one press" % q[0])
	await press_on("Mouse and keys")
	await snap("menu_keys")
	await press_on("Looks down")
	want(UI.choices.invert == true, "the mouse is turned by one press")
	await press_on("Looks up")
	await press_on("Minimap")
	await press_on("It stands still")
	want(UI.choices.turning == false, "the minimap that stands still is chosen by one press")
	await snap("menu4")
	await press_on("It turns with you")
	want(UI.choices.turning == true, "and the one that turns")
	await press_on("Farthest")
	want(UI.choices.near == 0, "how much it shows, too")
	await press_on("Near")
	await press_on("Reports")
	await snap("menu3")
	await press_on("Sound")
	want(UI.choices.music == 0, "music comes now and then, as it was")
	for q: Array in [["More often", 1], ["Always", 2], ["Now and then", 0]]:
		await press_on(q[0])
		want(UI.choices.music == q[1], "music: %s by one press" % q[0])
	var S: UiSettings = UI.it.panels.menu.settings
	want(not S._before.visible, "who chose no old songs is not asked about them")
	want(_find(S, "From the 2D game") == null and _find(S, "All songs") == null, "the list of old songs is gone")
	Snd.choose_one("song:day", "old")
	S.come()
	await tick()
	want(S._before.visible, "who did is asked once")
	await snap("menu_before")
	await press_on("Take the game's own")
	want(Snd.pick.one.is_empty() and Snd.pick.music == "new", "and lets them go by one press")
	var all := Rect2(Vector2.ZERO, UI.it.panels.menu.size)
	for k: String in S._pages:
		var need: float = S._pages[k].get_combined_minimum_size().y
		want(need <= S._right.size.y - 62.0, "%s: its page stays on the board (%d of %d)" % [k, need, S._right.size.y - 62.0])
	want(all.encloses(S.get_global_rect()), "the whole menu is on the glass (%s in %s)" % [S.get_global_rect(), all.size])
	await press_on("Go on")
	want(UI.is_open() == "", "Go on shuts the menu")

func see_title() -> void:
	Main.it.hud.visible = true
	UI.open("title")
	UI.it.panels.title._games = [{"slot": 1, "name": "Eirik", "day": 6, "chapter": 0, "when": 5.0, "played": 4300.0}, null, {"slot": 3, "name": "Leif", "day": 14, "chapter": 1, "when": 9.0, "played": 14400.0}]
	UI.it.panels.title._turn("first")
	await secs(2.0)
	await snap("title1")
	await press_on("New game")
	await secs(0.2)
	await snap("title2")
	want(UI.it.panels.title._slot == 2, "the empty place is chosen by itself")
	await press_on("Chapter 1")
	want(UI.it.panels.title._chapter == 1, "chapter 1 by one press")
	await press_on("Back")
	await press_on("Saved games")
	await snap("title3")
	await press_on("Back")
	await press_on("Settings")
	await snap("title4")
	await press_on("Back")

func see_map() -> void:
	var h = main.hero
	UiChart.find(Vector2(0, 0), 12.0)
	UiChart.see_all()
	Play.S.pins = [{"k": "fish", "x": 20.0, "z": 60.0}, {"k": "skull", "x": 440.0, "z": 0.0}]
	await tick()
	tap(KEY_M)
	await secs(2.6)
	want(UI.is_open() == "map", "M opens the map")
	await snap("map1")
	var m: UiMap = UI.it.panels.map
	for q in [["map2", Vector2(480, 100), 1.7], ["map3", Vector2(440, 110), 5.0], ["map4", Vector2(480, 80), 0.1], ["map5", Vector2(-50, -14), 3.0]]:
		m._to = null
		m.mid = q[1]
		m.zoom = maxf(m._least(), q[2])
		m._want = m.zoom
		await secs(0.1)
		await snap(q[0])
	var n: int = Play.S.pins.size()
	await click_at(m.paper.global_position + m.paper.size * Vector2(0.3, 0.6), MOUSE_BUTTON_RIGHT)
	await tick()
	want(Play.S.pins.size() == n + 1, "the right button sets a mark")
	await click_at(m.paper.global_position + m.paper.size * Vector2(0.3, 0.6), MOUSE_BUTTON_RIGHT)
	await tick()
	want(Play.S.pins.size() == n, "and takes it away")
	tap(KEY_M)
	await tick()
	want(UI.is_open() == "", "M shuts it")

func see_mini() -> void:
	var m: UiMini = main.hud.mini
	UI.choices.near = 3
	await secs(0.5)
	await snap("mini1")
	# it turns with him, or stands still with north up
	main.view.yaw = 1.2
	await secs(0.5)
	want(absf(m._up.angle_to(Vector2(0, -1))) > 0.5, "the minimap turns with him")
	UI.choices.turning = false
	await secs(0.5)
	want(m._up == Vector2(0, -1), "or stands still, north up")
	await snap("mini2")
	UI.choices.turning = true
	# the keys, as his keyboard names them: on a Swedish one + and - sit where an English one has - and /
	for q: Array in [[KEY_PLUS, KEY_MINUS, 4], [KEY_PLUS, KEY_MINUS, 4], [KEY_MINUS, KEY_SLASH, 3], [KEY_EQUAL, KEY_EQUAL, 4], [KEY_KP_SUBTRACT, KEY_KP_SUBTRACT, 3], [KEY_KP_ADD, KEY_KP_ADD, 4]]:
		var e := InputEventKey.new()
		e.keycode = q[0]
		e.physical_keycode = q[1]
		e.pressed = true
		get_viewport().push_input(e, true)
		want(UI.choices.near == q[2], "%s: %d" % [OS.get_keycode_string(q[0]), UI.choices.near])
	await secs(1.2)
	want(absf(m._zoom - 4.6) < 0.1, "and the land comes nearer: %.1f" % m._zoom)
	await snap("mini3")
	var eye: float = main.view.want
	wheel(Vector2(900, 400), -1, true)
	want(UI.choices.near == 3 and main.view.want == eye, "Alt and the wheel, and the eye stays where it is")
	wheel(Vector2(900, 400), -1)
	want(UI.choices.near == 3 and main.view.want > eye, "the wheel alone is the eye's")
	tap(KEY_TAB)
	await tick()
	eye = main.view.want
	wheel(m._middle(), -1)
	want(UI.choices.near == 2 and main.view.want == eye, "with the bag open the wheel over it is the map's")
	click_at(m._stud(0))
	want(UI.choices.near == 1, "a press on its -")
	click_at(m._stud(1))
	want(UI.choices.near == 2, "and on its +")
	for i in 6: click_at(m._stud(0))
	want(UI.choices.near == 0, "no farther than the farthest")
	await secs(1.2)
	await snap("mini4")
	tap(KEY_TAB)
	UI.choices.near = 3

func wheel(at: Vector2, by: int, alt := false) -> void:
	mouse(at)
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_WHEEL_UP if by > 0 else MOUSE_BUTTON_WHEEL_DOWN
	e.pressed = true
	e.position = at
	e.global_position = at
	e.alt_pressed = alt
	get_viewport().push_input(e, true)

func see_book() -> void:
	for q in ["quest.shore", "quest.arnor.house", "quest.arnor.meat"]: Play.S.quests[q] = {"s": "done", "shown": []}
	for k in ["talk:arnor:meet", "talk:arnor:graves", "talk:arnor:mended", "mended:house", "seen:brynjasmark", "killed:boar"]: Play.S.did[k] = 1
	Quests.look()
	tap(KEY_L)
	await secs(0.4)
	want(UI.is_open() == "book", "L opens the book")
	await press_on("A hint")
	await press_on("A hint")
	await snap("book1")
	await press_on("Done")
	await press_on("Who lives here")
	await snap("book2")
	var L: UiBook = UI.it.panels.book
	want(L._on.quests == "quest.shore" and not L._follow.visible and not L._drop.visible, "what is done is only read")
	await press_on("Done")
	want(L._find_row("Who lives here") == null, "and folded away again")
	await press_on("Make a bow")
	var p := UiLog.page("quest.bow")
	want(p.goals.size() == 2 and p.goals.all(func(g: Dictionary) -> bool: return not g.has("need")), "a story's quest says what is asked in words, no numbers: %s" % [p.goals.map(func(g: Dictionary) -> String: return g.t)])
	want(p.giver == "Arnor" and p.place == "Thorgunnastad", "and who asked it, and where")
	await press_on("Thorgunnastad")
	want(L._find_row("Make a bow") == null, "a heading folds what is under it")
	await press_on("Thorgunnastad")
	want(L._find_row("Make a bow") != null, "and opens it")
	# small quests: with a count, what they give, and a way to give them up
	for q: Array in [["boars3", "Gorm"], ["fish5", "Gamli"], ["boars0", "Arnor"], ["stew1", "Gorm"]]: Tasks._take(q[0], q[1])
	want(Quests.tracked()[0] == "task.stew1", "the last one taken on is the one he is on: %s" % [Quests.tracked()])
	Play.S.track = []
	Play.did("killed:boar")
	Play.give("fish", 5)
	Play.give("wood", 3)
	await secs(0.3)
	L.refresh()
	await press_on("Boars in the field")
	want(L._drop.visible and UiLog.how_far(UiLog.page("task.boars3")) == "1/3" and UiLog.how_far(UiLog.page("task.fish5")) == "ready", "a small one counts, and says when it is ready")
	await secs(0.2)
	await snap("book8")
	want(not L._follow.disabled, "and boars have ground of their own")
	await press_on("Show on the map")
	want(UI.is_open() == "map", "shown on the map")
	await secs(0.3)
	await snap("map_shown")
	UI.shut()
	await secs(0.4)
	want(Quests.tracked().is_empty(), "looked up, and not tracked for that")
	tap(KEY_L)
	await secs(0.6)
	await press_on("Track")
	want(Quests.tracked() == ["task.boars3"] and Quests.followed() == "task.boars3" and L._track.text == "Untrack", "tracked")
	await press_on("Empty racks")
	await secs(0.2)
	await snap("book9")
	await press_on("Boars in the field")
	await press_on("Give up")
	want(L._sure and L._drop.text == "Give it up for good" and Tasks.state("boars3") == "open", "it asks once more")
	await press_on("Give it up for good")
	want(Tasks.state("boars3") == "" and L._find_row("Boars in the field") == null, "and then it is gone")
	Tasks._take("boars3", "Gorm")
	Play.did("killed:boar")
	Quests.follow("task.boars3")
	tap(KEY_L)
	await secs(4.0)
	Tasks._take("mushrooms4", "Gorm")
	Play.give("mushroom", 2)
	await secs(0.4)
	want(Tasks.asked("mushroom") != "", "what he picks up tells how many are asked for: %s" % Tasks.asked("mushroom"))
	await snap("task_wood")
	tap(KEY_L)
	await secs(0.4)
	for q: String in ["boars3", "fish5", "boars0", "stew1"]: Quests.give_up("task." + q)
	UI.it.panels.book._go("people")
	await secs(0.12)
	await snap("book3")
	await secs(0.5)
	await snap("book4")
	UI.it.panels.book._go("beasts")
	await secs(0.5)
	await snap("book5")
	tap(KEY_L)
	await tick()
	want(UI.is_open() == "", "L shuts it")
	await secs(0.4)
	await snap("book6")
	for k: String in Runes.DEF: Play.S.runes[k] = 1
	Play.S.rune_on = ["bloodlust", "height", "keenEye"]
	for s in ["winter", "autumn"]:
		Play.S.season = s
		UiChart.see_all()
		tap(KEY_M)
		await secs(0.8)
		await snap("map_" + s)
		tap(KEY_M)
		await secs(0.4)
		await snap("mini_" + s)
	tap(KEY_L)
	await secs(0.3)
	await snap("book7")
	tap(KEY_L)

func see_build() -> void:
	Play.S.slots[7] = {"it": "stone", "n": 3}
	Play.S.seen["builds"] = 1
	await secs(0.3)
	Main.it.building(true)
	await secs(0.6)
	want(Builder.on, "he builds")
	await snap("build1")
	Builder.open_board()
	await secs(0.4)
	await snap("build2")
	var t: Button = UI.it.panels.build.find_child("piece_daub", true, false)
	want(t != null, "the daub wall is on the board")
	if t:
		await click_at(t.global_position + t.size / 2.0)
		await secs(0.2)
		want(Builder.k == "daub", "a press takes it in hand")
		want(not Builder.board_open(), "and the board is shut")
	await secs(0.3)
	await snap("build3")
	tap(KEY_TAB)
	await secs(0.3)
	want(Builder.board_open(), "Tab opens the board")
	tap(KEY_ESCAPE)
	await secs(0.2)
	want(not Builder.board_open() and Builder.on, "Escape shuts it and he goes on building")
	tap(KEY_B)
	await secs(0.3)
	want(not Builder.on, "B ends it")
	for q in ["l_ship", "timber", "elmWood", "bearPelt", "wolfPelt", "wolfBlood"]: Play.S.held[q] = 1
	Ch1.c()["loom"] = 1
	Ch1.c()["blot"] = 4
	Main.it.building(true)
	Builder.open_board()
	await secs(0.4)
	await snap("build4")
	press(Vector2(3, 3), MOUSE_BUTTON_RIGHT)
	await secs(0.2)
	want(not Builder.board_open(), "the right button shuts it")
	Main.it.building(false)

func see_keen() -> void:
	Runes.learn("keenEye")
	var h: Vector3 = main.hero.p
	for q in [["deer", 14.0, -9.0], ["boar", 20.0, 6.0], ["wolf", 30.0, -20.0]]: Beasts.make(q[0], h.x - q[1], h.z + q[2])
	main.hud.asked = {"label": "Take the Cat's Hush", "x": h.x + 1.0, "y": h.y + 1.6, "z": h.z + 1.0, "sub": Runes.DEF.catFoot.x}
	await secs(0.5)
	await snap("keen")
	main.hud.asked = {}

func see_apart() -> void:
	var h: Vector3 = main.hero.p
	Build.place("bench", h.x + 1.4, h.y, h.z, 0.0)
	Play.S.slots[3] = {"it": "tunic", "n": 1}
	var gets := UiMaking.gives_back(Play.S.slots[3].it)
	want(gets.size() > 0, "a made thing gives something back: %s" % gets)
	UI.open("bag", "at:bench")
	await secs(0.4)
	want(Play.by_what({"at": "bench"}), "he stands at a bench")
	var p: UiBag = UI.it.panels.bag
	var from := cell("bag", 3)
	press(from)
	await tick()
	mouse(from + Vector2(60, 20))
	await secs(0.2)
	mouse(p.right.get_center() + Vector2(100, 0))
	await secs(0.3)
	await snap("apart")
	press(p.right.get_center() + Vector2(100, 0), MOUSE_BUTTON_LEFT, false)
	await secs(0.3)
	want(Play.S.slots[3] == null, "it is taken apart")
	await snap("apart2")
	UI.shut()

func see_reel() -> void:
	Play.S.slots[0] = {"it": "rod", "n": 1}
	await secs(0.3)
	Main.it.hud._reel_test = [0.25, 0.3]
	await secs(0.1)
	await snap("reel1")
	Main.it.hud._reel_test = [0.93, 0.75]
	await secs(0.1)
	await snap("reel2")
	Main.it.hud._reel_test = []

## What the glass costs: real time a picture takes, with each thing up and without, and the longest while it opens.
func see_time() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)      # or every one of them says 16.6
	Engine.max_fps = 0
	await secs(1.0)
	main.hud.mini.set_process(false)
	await _time("small map up", 200)
	UI.it.visible = false
	main.hud.visible = false
	await _time("no glass at all", 200)
	UI.it.visible = true
	main.hud.visible = true
	for p in ["map", "map", "book", "book", "bag", "bag", "menu", "menu"]:
		var t := Time.get_ticks_usec()
		UI.open(p)
		say("    opening %s: %.1f ms of script" % [p, (Time.get_ticks_usec() - t) / 1000.0])
		await _time(p + ", first pictures", 12)
		await _time(p, 120)
		UI.shut()
		await _time("shut", 12)
	Play.S.seen["builds"] = 1
	Main.it.building(true)
	await _time("building, first pictures", 12)
	Builder.open_board()
	await _time("the board, first pictures", 12)
	await _time("the board", 120)
	Main.it.building(false)

func _time(what: String, n: int) -> void:
	var v := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(v, true)
	var L := [[], [], []]
	for i in n:
		var t := Time.get_ticks_usec()
		await get_tree().process_frame
		L[0].append((Time.get_ticks_usec() - t) / 1000.0)
		L[1].append(RenderingServer.viewport_get_measured_render_time_cpu(v))
		L[2].append(RenderingServer.viewport_get_measured_render_time_gpu(v))
	for q: Array in L: q.sort()
	say("    %s: %.2f ms a picture in the middle, longest %.1f; drawing it %.2f, the card %.2f" % [what, L[0][n / 2], L[0][-1], L[1][n / 2], L[2][n / 2]])

## His own fog, marks and the start screen: saved and read back as text, without touching his saves.
func see_fog() -> void:
	UiChart.see_all()
	var a := UiChart.fog_text()
	Play.S.fog = a
	want(a.length() > 20, "the fog is kept as %d letters" % a.length())
	UiChart.take_fog("")
	want(not UiChart.seen(main.hero.p.x + 300.0, main.hero.p.z), "a new game has seen nothing")
	UiChart.take_fog(a)
	want(UiChart.fog_text() == a, "and it comes back the same")

## Under the mountain: the ways as he has walked them, and nothing of the world above.
func see_cave() -> void:
	Cave.enter()
	want(await until(func(): return Cave.inside() and UI.fading == null, 6.0), "he is in the cave")
	Runes.learn("keenEye")
	await secs(0.5)
	await snap("cave1")
	var W := Cave.path()
	for i in W.size() / 2:
		await tp(W[i].x, W[i].z)
		await secs(0.1)
	await snap("cave2")
	tap(KEY_M)
	await secs(0.8)
	want(UI.is_open() == "map", "M in the cave")
	var pins: int = Play.S.pins.size()
	press(Vector2(900, 400), MOUSE_BUTTON_RIGHT)
	await tick()
	want(Play.S.pins.size() == pins, "no marks are set there")
	await snap("cave3")
	tap(KEY_M)
	var kept := UiChart.fog_text()
	var before := UiChart._walked.duplicate()
	UiChart.take_fog(kept)
	UiChart._lay_cave()
	var same := 0
	for k in before.size(): if (before[k] > 118) == (UiChart._walked[k] > 118): same += 1
	want(same == before.size() and kept.contains("|"), "his ways are kept in the save (%d letters)" % kept.length())
	Cave.leave(true)
	Cave.it._stand(Cave.MOUTH.out.x, Cave.MOUTH.out.z, 0.0)
	await secs(0.5)
	await snap("cave4")
	tap(KEY_M)
	await secs(0.8)
	await snap("cave5")
	tap(KEY_M)

## The looks of a ship: she lies off a slip of his own, and he dresses her there with what he has bought. The karve is Rane's in the south; here he has learnt her.
func see_ship() -> void:
	Play.S.held.l_ship = 1
	Play.S.held.l_sail = 1
	Play.S.held.x_blue = 1
	Play.S.held.x_stripes = 1
	Play.S.did["talk:rane:yard"] = 1
	while not h().one.is_empty(): await secs(0.2)      # he still gets up on the shore
	var g := {}
	for i in 113:   # the nearest beach that will have a slip
		for r in range(60, 260, 2):
			var x := 378.0 + sin(1.6 + i * 0.03) * r
			var z := 107.0 + cos(1.6 + i * 0.03) * r
			var c := Land.coast(x, z)
			if c < 3.0 or c > 9.0 or g and r >= g.r: continue
			var n := {"r": r, "k": "slip", "x": x, "z": z, "y": 0.0, "a": 0.0}
			Ship.settle(n)
			if TheirGround.why(n.x, n.z) == "" and Ship.refuse(n) == "": g = n
	if not want(not g.is_empty(), "a beach for the slip"): return
	Build.place("slip", g.x, g.y, g.z, g.a)
	var d := Shipyard.desk(Shipyard.yards()[0])
	await tp(d.x - cos(g.a) * 1.2, d.z + sin(g.a) * 1.2, d.x, d.z)
	want(label() == "The yard", "E at the slip opens the yard's board (%s)" % label())
	tap(KEY_E)
	await secs(2.5)
	await snap("ship9")      # a ship he only thinks of yet: what she takes, and she before his eyes
	want(Fleet.list().is_empty(), "thinking of her is not building her")
	tap(KEY_E)
	await secs(0.5)
	var r := Fleet.add("karve")
	r.laid = Keels.DONE
	r.merge(Shipyard.berth(Shipyard.yards()[0], "karve"), true)
	Ship.hand(Ship.it._out(r))
	want(Ship.at() != null, "she floats")
	await secs(1.0)
	await snap("ship0")
	tap(KEY_E)
	for i in 3:
		await secs(0.22)
		await snap("ship1%s" % "abc"[i])
	await secs(1.8)
	want(UI.is_open() == "ship", "E opens them")
	await snap("ship2")
	var P: UiPanel = UI.it.panels.ship
	var on := func(n: String) -> Vector2:
		var t: Control = P.find_child(n, true, false)
		return t.get_global_transform() * (t.size / 2.0)
	var worn := func() -> String: return JSON.stringify(Ship.look())
	var before: String = worn.call()
	await mouse(on.call("sail_a_blue"))
	await secs(0.3)
	want(worn.call() == before, "the pointer over a colour keeps nothing")
	await snap("ship3")
	await click_at(on.call("sail_a_blue"))
	await secs(0.2)
	want(Ship.look().sail_a == "blue", "a press keeps it")
	var there := func(n: String) -> bool:
		var t: Control = P.find_child(n, true, false)
		return t != null and t.is_visible_in_tree()
	want(not there.call("pattern_lozenge") and not there.call("sail_a_red") and not there.call("head_dragon") and not there.call("rail_shields"), "what he has not bought is not on the board")
	await click_at(on.call("pattern_stripes"))
	await secs(0.2)
	want(Ship.look().pattern == "stripes" and there.call("sail_b_brown"), "stripes, with a second colour")
	await secs(0.1)
	await snap("ship4")
	await click_at(on.call("pattern_plain"))
	await secs(0.2)
	want(not there.call("sail_b_brown"), "a plain sail has no second colour")
	await snap("ship5")
	for x: Dictionary in Keels.EXTRA: Play.S.held[x.id] = 1
	UI.dirty()
	await secs(0.2)
	for q in ["pattern_checks", "sail_b_yellow", "rail_shields", "paint_a_blue", "paint_b_yellow", "head_dragon", "tar_black", "trim_red"]: await click_at(on.call(q))
	await mouse(Vector2(300, 300))
	await secs(0.3)
	want(Ship.look() == {"sail_a": "blue", "pattern": "checks", "sail_b": "yellow", "rail": "shields", "paint_a": "blue", "paint_b": "yellow", "head": "dragon", "tar": "black", "trim": "red"}, "all of it is kept (%s)" % worn.call())
	await snap("ship6")
	tap(KEY_E)
	await secs(2.5)
	want(UI.is_open() == "" and Main.it.view.shows == null, "E shuts them")
	await snap("ship7")
	Ship.at().x += 400.0
	h().p.x -= 20.0      # out of reach of the yard's own board
	UI.open("ship")
	for i in 2: await get_tree().process_frame
	await secs(0.3)
	want(UI.is_open() == "", "from another shore she cannot be dressed")
	await snap("ship8")

## Where the prompt stands: never on him nor on anybody else; what E does after a talk; what is called after him.
func see_prompt() -> void:
	var S: Dictionary = Play.S
	var A = main.smith
	var free := func(n: String) -> void:
		for r in main.hud._bodies():
			var on: Rect2 = r.intersection(main.hud.stood)
			if on.size.x * on.size.y > 60.0: want(false, "%s: '%s' stands on somebody (%s on %s)" % [n, label(), main.hud.stood, r])
	S.q = "house"
	A.go("bench")
	# round Arnor, from all sides, with the gaps of his house behind him
	for i in 12:
		var a := i * TAU / 12.0
		var x: float = A.x + sin(a) * 1.9
		var z: float = A.z + cos(a) * 1.9
		await tp(x, z, A.x, A.z)
		await secs(0.7)
		await snap("prompt_a%d" % i)
		if label() != "(nothing)": free.call("round Arnor %d" % i)
	S.q = "shore"
	await tp(A.x + 1.6, A.z + 0.6, A.x, A.z)
	await secs(0.8)
	await use("Talk")
	while Play.talk:
		tap(KEY_E)
		await step(2)
	want(S.q == "house", "Arnor has asked for his house (%s)" % S.q)
	want(label() == "(nothing)", "right after the last line E does nothing (%s)" % label())
	tap(KEY_E)
	await secs(0.3)
	want(Play.talk == null, "and one press too many begins nothing")
	await secs(0.9)
	want(not label().begins_with("Mend") and not label().begins_with("Lay"), "and no wall is offered yet (%s)" % label())
	S.q = "deer"
	await tp(20, 6, 30, 6)
	var b := Beasts.make("boar", h().p.x + 1.4, h().p.z, {"once": true})
	b.hurt(999.0, h().p, 0.2)
	await secs(3.0)
	await tp(b.p.x, b.p.z + 1.2, b.p.x, b.p.z)
	await secs(0.5)
	await snap("prompt_dead")
	free.call("the dead boar")
	want(await use("Take it up"), "a dead boar at his feet (%s)" % label())
	await secs(1.5)
	await snap("prompt_carry")
	want(label() == "Set it down" and main.hud.stood.position.y > main.hud.size.y * 0.8, "what he carries is set down from low under the picture (%s)" % label())
	Fight.set_down()
	await secs(1.0)
	await snap("prompt_down")
	free.call("the boar at his feet")
	# what is called after him is over when he goes
	UI.speech("Arnor", "Row well.")
	await secs(1.0)
	await tp(h().p.x + 9.0, h().p.z)
	want(not UI.said.is_empty(), "it is heard out")
	await secs(2.2)
	want(UI.said.is_empty(), "and over when he has gone")

## The book when nothing is left to do, E on the map and the book, and a face for whoever has one.
func see_after() -> void:
	for q in Quests.all(): Play.S.quests[q.id] = {"s": "done", "shown": []}
	for k in ["talk:arnor:meet", "seen:brynjasmark"]: Play.S.did[k] = 1
	UI.open("book")
	await secs(0.3)
	await snap("after1")
	var B: UiBook = UI.it.panels.book
	want(B._tab != "quests", "with no quest open it opens on a page (%s, %s)" % [B._tab, B._on[B._tab]])
	tap(KEY_E)
	await secs(0.2)
	want(UI.is_open() == "", "E shuts the book")
	for t in ["people", "places", "beasts"]:
		for p in Quests.pages(): Play.S.seen["b_" + p.id] = 1
	Play.S.did["killed:deer"] = 1
	B._tab = "quests"
	UI.open("book")
	await secs(0.3)
	want(B._on[B._tab] == "beast.deer", "and on the newest of them (%s)" % B._on[B._tab])
	await click_at(B._thumbs[0].global_position + B._thumbs[0].size / 2.0)
	await secs(0.5)
	await snap("after2")
	want(B._on.quests == Quests.done_list()[-1].id, "his quests: the last one, not the first (%s)" % B._on.quests)
	tap(KEY_E)
	tap(KEY_M)
	await secs(0.3)
	want(UI.is_open() == "map", "M opens the map")
	tap(KEY_E)
	await secs(0.2)
	want(UI.is_open() == "", "E shuts the map")
	for n in ["Arnor", "Old Aslak", "Hallveig", "Gamli", "Jorunn", "Eadric"]: say("a face for %s: %s" % [n, "yes" if UI.face(n) else "not yet"])
	want(UI.face("Arnor") != null and UI.face("Nobody") == null and UI.face("") == null, "a face where there is a picture")
	UI.speech("Old Aslak", "Come in, then.", true)
	await secs(0.5)
	await snap("after3")
	UI.speech(null)

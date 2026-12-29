extends Bot
## What Robin's reports of 2026-12-29 told of, tried as he met it: sh tools/run.sh bot=mended out=C:/folder [only=torch,box,roof,leads,show] [pic=1]
func play() -> void:
	for q in main.args.get("only", "torch,box,roof,leads,show").split(","): await call("try_" + q)

func hold(it: String) -> void:
	for i in 6: if Play.S.slots[i] and Play.S.slots[i].it == it and (Play.S.hand != i or Play.S.away): Play.use(i)
	await step(20)

## T with the bow in hand: the torch is seen, and never comes along with the next thing.
func try_torch() -> void:
	for q in [["woodSword", 1], ["bow", 1], ["stoneAxe", 1], ["torch", 2]]: Play.give(q[0], q[1])
	Play.S.hand = -1
	await step(4)
	var h: Hero = Main.it.hero
	await hold("bow")
	tap(KEY_T)
	await step(20)
	want(h.torch_on, "T with the bow in hand: the torch burns and is seen (%s)" % str(h.in_hand.get("L")))
	await hold("bow")
	if Play.S.away: await hold("bow")
	want(h.in_hand.get("L") == "bow" and not Play.S.torch_on, "the bow taken again puts it out")
	await hold("woodSword")
	want(not h.torch_on, "and no torch comes along with the sword")
	tap(KEY_T)
	await step(20)
	want(h.torch_on, "with the sword in hand T lights it")
	await hold("stoneAxe")
	want(h.torch_on, "and it stays as he takes the axe")
	tap(KEY_T)
	await step(20)
	want(not h.torch_on, "until T puts it out")

## News that waits shows nothing at all.
func try_box() -> void:
	UI.quest_news.clear()
	await tp(-12.9, 25.0)
	await secs(5.0)
	UI.quest("Meat for two", true, [{"it": "leather", "n": 2}, {"t": "The boat is yours by morning"}])
	UI.quest_news[0].age = 0.0
	var hud = Main.it.hud
	var pill: StyleBoxFlat = hud._pill
	Main.it.view.shows = {"x": 0}
	await RenderingServer.frame_post_draw
	hud.news.queue_redraw()
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	if main.args.has("pic"): get_viewport().get_texture().get_image().save_png(out + "/box.png")
	var a := get_viewport().get_texture().get_image()
	UI.quest_news.clear()
	hud.news.queue_redraw()
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var b := get_viewport().get_texture().get_image()
	Main.it.view.shows = null
	var most := 0.0
	for x in range(-30, 31): for y in range(8, 25):
		var at := Vector2i(a.get_width() / 2 + x * a.get_height() / 200, y * a.get_height() / 100)
		var p := a.get_pixelv(at)
		var q := b.get_pixelv(at)
		most = maxf(most, absf(p.get_luminance() - q.get_luminance()))
	want(most < 0.02 or DisplayServer.get_name() == "headless", "a waiting plaque leaves nothing in the picture (%.3f)" % most)
	want(absf(pill.shadow_color.a - 0.28) < 0.001, "and the board's own shadow is as it was")

## The sign of the roof, as he goes to and fro under it.
func try_roof() -> void:
	Play.S.q = "house"
	for g in Houses.mends: g.on = true
	await tp(-1.0, 22.5)
	await secs(0.6)
	var I = Main.it.hands
	var hud = Main.it.hud
	var was = null
	var step_was := Vector2.ZERO
	var jerks := 0
	var worst := 0.0
	var n := 0
	for i in 60 * 6:
		I.k.d = i / 45 % 2 == 0
		I.k.a = not I.k.d
		await step()
		await get_tree().process_frame
		if not (hud.hint is Dictionary and hud.hint.get("label") == "Lay the roof"):
			was = null
			continue
		n += 1
		var c: Vector2 = hud.stood.get_center()
		if was != null:
			var s: Vector2 = c - was
			var j := (s - step_was).length()
			if j > 5.0: jerks += 1
			worst = maxf(worst, j)
			step_was = s
		else: step_was = Vector2.ZERO
		was = c
	I.k.d = false
	I.k.a = false
	want(n > 200 and jerks <= 6, "Lay the roof: %d of 360 frames there, %d jerks over 5 units, the worst %.1f" % [n, jerks, worst])

## Every quest of the story leads somewhere at every step, in the water he is in, or says that it has no place.
func try_leads() -> void:
	var none := []
	for q: Dictionary in Quests.all():
		var L: Array = Whither.LEADS.get(q.id, [])
		if L.is_empty():
			none.append(q.id)
			continue
		var o := []
		for w: Array in L:
			var g := Whither._spot(w[1])
			o.append("%s %s" % [w[1], "%.0f,%.0f%s" % [g.x, g.z, "" if g.known else " unseen"] if g else "nowhere"])
			if g.is_empty() and not w[1] in ["ship", "home", "boat"]: want(false, "%s: %s leads nowhere" % [q.id, w[1]])
		say("%s: %s" % [q.id, "; ".join(o)])
	want(none == ["quest.bow", "quest.home"], "without a place: %s" % ", ".join(none))
	for w: String in ["south", "north"]:
		if w == Waters.now: continue
		var g := Whither._way(w)
		want(not g.is_empty(), "the way %s: %s" % [w, g])

## The button in the log.
func try_show() -> void:
	Play.S.quests = {"quest.shore": {"s": "done", "shown": [], "day": 1}, "quest.arnor.house": {"s": "done", "shown": [], "day": 1}, "quest.bow": {"s": "done", "shown": [], "day": 1}, "quest.arnor.deer": {"s": "done", "shown": [], "day": 1}, "quest.sail-east": {"s": "open", "shown": [0], "day": 1}}
	Play.S.did["mended:boat"] = 1
	Play.S.did["talk:arnor:boat"] = 1
	Play.S.follow = "quest.sail-east"
	UI.open("book", "quests")
	await step(10)
	var b: UiPanel = Main.it.ui.panels.book if "ui" in Main.it else UI.it.panels.book
	if main.args.has("pic"): await pic("log")
	want(b._follow.visible and not b._follow.disabled, "the log offers: %s" % b._follow.text)
	b._follow.pressed.emit()
	await secs(0.8)
	want(UI.is_open() == "map", "pressed, the map is open")
	var m = UI.it.panels.map
	var g := Whither.of("quest.sail-east")
	var s: Vector2 = m.paper.spot(Vector2(g.x, g.z))
	want(Rect2(Vector2.ZERO, m.paper.size).grow(-30).has_point(s), "and the place is in the picture, at %.0f, %.0f" % [s.x, s.y])
	if main.args.has("pic"): await pic("show_map")
	UI.shut(true)
	await secs(0.4)
	if main.args.has("pic"): await pic("show_mini")

func bag_n(it: String) -> int: return Play.count(it)

## The knife on the table: it lies there, is in his hand while he cuts, and lies there again; in the field, once he has been taught, E held cuts and E let go takes up.
func try_cut() -> void:
	await secs(5.0)      # he is only just waking
	for q in [["woodSword", 1]]: Play.give(q[0], q[1])
	var t = Things.tables[0]
	await tp(t.x + sin(t.a) * 1.15, t.z + cos(t.a) * 1.15, t.x, t.z)
	await secs(1.2)
	want(Butchery._knives.size() > 0 and Butchery._knives.values()[0].visible, "a knife lies on the table (%d near)" % Butchery._knives.size())
	if main.args.has("pic"): await pic("table")
	Fight.put_back([{"k": "boar", "on": "table", "at": [t.x, t.z, 0.0], "home": [t.x, t.z], "once": true, "table": [t.x, t.y, t.z, t.a]}])
	await secs(0.5)
	var h: Hero = Main.it.hero
	Main.it.view.yaw = h.yaw + 0.7
	Main.it.view.pitch = 0.18
	want(label() == "Butcher it", "the table offers: %s" % label())
	tap(KEY_E)
	await secs(0.2)
	want(h.in_hand.get("R") == "butcherKnife", "the knife is in his hand (%s)" % h.in_hand.get("R"))
	want(not Butchery._knives[Butchery._key(t)].visible, "and gone from the table")
	if main.args.has("pic"):
		for i in 4:
			await pic("cut%d" % i)
			await secs(0.12)
	await until(func(): return not Fight._table, 6.0)
	await secs(1.2)
	want(bag_n("boarMeat") == 3 and bag_n("leather") >= 2 and bag_n("sinew") == 2, "a table gives all of it: %s" % bag())
	want(h.in_hand.get("R") != "butcherKnife" and Butchery._knives[Butchery._key(t)].visible, "the knife lies on the table again")
	# the field
	Play.S.hand = -1
	for kind in ["boar", "deer", "wolf"]:
		var at := Vector2(t.x + 6.0, t.z + 7.0)
		Fight.put_back([{"k": kind, "on": "ground", "at": [at.x, at.y, 0.0], "home": [at.x, at.y], "once": true}])
		await tp(at.x + 1.0, at.y + 0.9, at.x, at.y)
		await secs(0.8)
		var hint = Play.what()
		want(hint != null and hint.label == "Take it up" and not hint.has("hold"), "%s: before he is taught only: %s" % [kind, hint.label if hint else "nothing"])
		Play.S.did["learnt:field:" + kind] = 1
		await secs(0.3)
		var had := {}
		for it in Butchery.FIELD[kind]: had[it] = bag_n(it)
		Main.it.view.yaw = h.yaw + 0.8
		key(KEY_E)
		await secs(0.2)
		if main.args.has("pic") and kind == "deer": await pic("hold")
		await secs(0.35)
		key(KEY_E, false)
		if main.args.has("pic"):
			for i in 3:
				await pic("field_%s%d" % [kind, i])
				await secs(0.14)
		want(h.in_hand.get("R") == "woodSword", "with the weapon he has (%s)" % h.in_hand.get("R"))
		await until(func(): return not Butchery.at_it(), 5.0)
		await secs(1.2)
		var ok := true
		for it in Butchery.FIELD[kind]: ok = ok and bag_n(it) - had[it] == Butchery.FIELD[kind][it]
		want(ok, "%s in the field: half of it (%s)" % [kind, bag()])
		want(Fight.body() == null and Play.tool == null, "nothing left lying, nothing left in his hand")
	# let go at once: over his shoulders
	Fight.put_back([{"k": "boar", "on": "ground", "at": [h.p.x + 1.0, h.p.z, 0.0], "home": [h.p.x, h.p.z], "once": true}])
	await secs(0.6)
	key(KEY_E)
	await secs(0.1)
	key(KEY_E, false)
	await until(func(): return Fight.carrying() != null, 3.0)
	want(Fight.carrying() != null, "E let go at once takes it up")

## An arrow into a boar: red at the wound, nothing on the glass.
func try_blood() -> void:
	await secs(5.0)
	var t = Things.tables[0]
	await tp(t.x + 7.0, t.z + 7.9, t.x - 10.0, t.z + 9.2)
	await secs(0.8)
	Main.it.view.yaw = Main.it.hero.yaw + 0.25
	var h: Hero = Main.it.hero
	for far in [6.0, 22.0]:
		var b := Beasts.make("boar", h.p.x + sin(h.yaw) * far, h.p.z + cos(h.yaw) * far, {"once": true})
		await secs(0.3)
		var at := b.p + Vector3(0, 0.55, 0)
		var from: Vector3 = h.p + Vector3(0, 1.5, 0)
		var u := (at - from).normalized()
		Fight._send({"p": at - u * 2.0, "v": u * 40.0, "g": 0.0, "from": from, "d": 5.0, "full": false, "it": "arrow"})
		var red := func() -> int: return Bits.it.live.filter(func(q): return q.K == Bits.KINDS.mist or q.K == Bits.KINDS.blood).size()
		await until(func(): return red.call() > 8, 2.0)
		want(red.call() > 8 and UI.flashes.is_empty(), "at %.0f m: %d drops, the glass %s" % [far, red.call(), UI.flashes])
		await step(2)
		if main.args.has("pic"):
			for i in 3:
				await pic("blood_%d_%d" % [int(far), i])
				await step(2)
		Beasts.gone(b)

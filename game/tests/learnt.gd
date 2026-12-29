extends "res://tests/tasks_test.gd"
## What the small quests teach (Robin, 2026-12-29):   sh tools/run.sh bot=learnt [only=cut,axe,dish,beads,old,look]
## Five cut up at a table and then where they fell; ten felled with a thrown axe and it comes back; two things brought for a dish; the necklace on the black water's shore.

func play() -> void:
	Play.chapter_one()
	await step(5)
	await idle(6.0)
	for p: String in String(main.args.get("only", "cut,axe,dish,beads,old,look")).split(","):
		say("== " + p)
		await call("_" + p)

func _cut() -> void:
	_new_deal()
	for q: Array in [["cutBoar5", "boar", "Arnor"], ["cutDeer5", "deer", "Bera"], ["cutWolf5", "wolf", "Gunnhild"]]:
		Play.S.did["butchered:" + q[1]] = 40      # an old hand at it: something is left to do all the same
		Tasks._take(q[0], q[2])
		want(Tasks.have(q[0]) == 3, "what he has cut up counts, but for two: %d" % Tasks.have(q[0]))
		want(not Play.S.did.has("learnt:field:" + q[1]), "he cannot do it in the field")
		Play.did("killed:" + q[1])
		want(Tasks.have(q[0]) == 3, "to fell one is not to cut one up")
		for i in 2: Play.did("butchered:" + q[1])
		want(Tasks.ready(q[0]), "five")
		var p := Tasks.page(q[0])
		want(p.gifts.size() == 1 and p.gifts[0].t.contains("for half"), "the log says what it gives: " + str(p.gifts))
		Tasks._pay(q[0])
		want(Play.S.did.has("learnt:field:" + q[1]), "now he can")
	Play.S.did.erase("butchered:boar")
	Play.S.quests.erase("task.cutBoar5")
	Tasks._take("cutBoar5", "Arnor")
	want(Tasks.have("cutBoar5") == 0, "and one who never cut any begins at nothing")
	Quests.give_up("task.cutBoar5")

func _axe() -> void:
	_new_deal()
	tp(60.0, 4.0, 60.0, 14.0)
	for b: Foe in Beasts.list: b.held = true
	Play.S.did.erase("felled:throwAxe")
	Tasks._take("axe10", "Dag")
	want(Tasks.have("axe10") == 0, "none felled yet")
	Play.S.slots[0] = {"it": "throwAxe", "n": 3}
	Play.S.hand = 0
	Play.wear()
	await secs(0.6)
	# felled by the axe, and not by an arrow or the hand
	var b: Foe = Beasts.make("boar", 60.0, 11.0, {"once": true})
	b.hp = 1.0
	Fight._send({"p": Vector3(60.0, b.p.y + 0.5, 9.0), "v": Vector3(0, 0, 26), "g": 0.0, "from": h().p, "d": 30.0, "hard": 1.0, "it": "throwAxe", "own": true, "spin": 0.0})
	await secs(0.6)
	want(int(Play.S.did.get("felled:throwAxe", 0)) == 1 and Tasks.have("axe10") == 1, "one felled: %s, it lives %s" % [Play.S.did.get("felled:throwAxe"), b.alive])
	await secs(1.5)
	say("   lying: %s" % [Lying.thrown()])
	for q: Dictionary in Lying.thrown(): Lying._gone(q)      # that one was thrown by nobody
	want(Lying.thrown().is_empty(), "(that one was thrown by nobody)")
	Play.did("felled:throwAxe", 9)
	want(Tasks.ready("axe10"), "ten")
	want(not Stray.has(), "it does not come back yet")
	Tasks._pay("axe10")
	want(Stray.has() and Runes.list().any(func(r: Dictionary) -> bool: return r.id == "axeback"), "the Stray is his, and among his runes")
	# thrown for real, three times: to stand in the ground, in the air for long, and far off
	for q: Array in [[0.0, 1.5], [0.35, 3.0], [0.7, 5.0]]:
		var n := Play.count("throwAxe")
		var o := {"p": h().p + Vector3(0, 1.5, 0), "v": Vector3(0, 26.0 * sin(q[0]), 26.0 * cos(q[0])), "g": Fight.THROW.axe.drop if Fight.THROW.has("axe") else 9.0, "from": h().p, "d": 1.0, "hard": 1.0, "it": "throwAxe", "own": true, "spin": 0.0}
		Play.spend("throwAxe", 1)
		Fight._send(o)
		Stray.thrown(o)
		want(Play.count("throwAxe") == n - 1, "it has left him")
		var t0 := Time.get_ticks_msec()
		var clock := 0.0
		while Play.count("throwAxe") < n and clock < 4.0:
			await step(1)
			clock += F
		var had := clock
		while Stray._out.size() and clock < 4.0:
			await step(1)
			clock += F
		say("   %.2f s till it was his, %.2f till in his hand (%d ms)" % [had, clock, Time.get_ticks_msec() - t0])
		want(absf(clock - 2.0) < 0.12, "two seconds from hand to hand: %.2f" % clock)
		want(Lying.thrown().size() == 0, "nothing is left lying: %s, he at %s" % [Lying.thrown(), h().p])
	# picked up by himself before that: none twice
	var o2 := {"p": h().p + Vector3(0, 1.2, 0), "v": Vector3(0, -8, 3), "g": 9.0, "from": h().p, "d": 1.0, "hard": 1.0, "it": "throwAxe", "own": true, "spin": 0.0}
	var n2 := Play.count("throwAxe")
	Play.spend("throwAxe", 1)
	Fight._send(o2)
	Stray.thrown(o2)
	await secs(0.7)
	for s: Dictionary in Lying.thrown():
		Lying._gone(s)
		Play.give("throwAxe", 1, true)
	await secs(2.2)
	want(Play.count("throwAxe") == n2 and Stray._out.is_empty(), "picked up by hand it comes once: %d of %d" % [Play.count("throwAxe"), n2])

func _dish() -> void:
	_new_deal()
	Play.S.held.erase("d_leafRoast")
	Tasks._take("dishRoast", "Bera")
	Play.spend("angelica", Play.count("angelica"))
	Play.spend("venison", Play.count("venison"))
	Play.give("angelica", 6)
	await step(3)
	want(Tasks.have("dishRoast") == 4 and not Tasks.ready("dishRoast"), "leaves alone are not enough: %d" % Tasks.have("dishRoast"))
	Play.give("venison", 1)
	want(Tasks.asked("venison") == "1 of 2" and Tasks.asked("angelica") == "4 of 4", "what he picks up tells how much is wanted: %s, %s" % [Tasks.asked("venison"), Tasks.asked("angelica")])
	var p := Tasks.page("dishRoast")
	want(p.goals.size() == 2 and p.goals[1].have == 1 and p.goals[1].need == 2, "two goals in the log: " + str(p.goals))
	Play.give("venison", 2)
	want(Tasks.ready("dishRoast"), "both")
	want(not Tasks._fill(" ".join(Tasks.text("dishRoast").ask), "dishRoast").contains("{"), "no empty slot: " + Tasks._fill(" ".join(Tasks.text("dishRoast").ask), "dishRoast"))
	Tasks._pay("dishRoast")
	want(Play.count("angelica") == 2 and Play.count("venison") == 1, "both handed over: %d, %d" % [Play.count("angelica"), Play.count("venison")])
	want(Play.S.held.has("d_leafRoast") and Play.count("leafRoast") == 1, "and he knows the dish, and has one to taste")
	want(Play.RECIPES.any(func(r: Dictionary) -> bool: return r.it == "leafRoast" and r.at == "fire"), "it is among what a fire makes")
	Play.S.hp = 20.0
	var st: float = Play.max_st()
	for i in Play.S.slots.size(): if Play.S.slots[i] and Play.S.slots[i].it == "leafRoast": Play._eat(i)
	if st: want(Play.max_st() >= st + 50.0, "long breath of it: %.0f to %.0f" % [st, Play.max_st()])
	Play.give("reindeerStew", 1)
	var warm := Garb.warmth()
	for i in Play.S.slots.size(): if Play.S.slots[i] and Play.S.slots[i].it == "reindeerStew": Play._eat(i)
	want(Garb.warmth() > warm + 1.0 and Garb.cold(1.0) < 1.0, "the stew keeps the cold out: %.2f to %.2f" % [warm, Garb.warmth()])

func _beads() -> void:
	while Play.talk:
		Play.speak()
		await step(3)
	_new_deal()
	Play.S.did.erase("seen:necklace")
	Play.S.gear.neck = null
	Play.S.buffs = {}
	Tasks._take("necklace", "Gunnhild")
	want(not Tasks.ready("necklace"), "not found yet")
	want(not Whither.of("task.necklace").is_empty(), "the map points to the cave")
	tp(Cave.MOUTH.out.x, Cave.MOUTH.out.z)
	await secs(1.0)
	Cave.enter()
	await until(func(): return Cave.inside() and UI.fading == null, 6.0)
	var B := Cave.BEADS
	Play.S.torch_on = true
	Cave.it._stand(Cave.AT.x + 33.0, Cave.AT.z + 127.6, -2.3)
	Play.wear()
	await secs(1.2)
	for i in 3:
		await until(func(): return Cave.it._glint.visible and Cave.it._glint.scale.x > 0.8, 6.0)
		if i == 0: await pic("beads_glint")
	Cave.it._stand(Cave.AT.x + B.x + 0.8, Cave.AT.z + B.y + 0.7, -2.3)
	await secs(1.0)
	want(label() == "Pick up the necklace", "E takes it: " + label())
	await pic("beads")
	want(await use("Pick up the necklace"), "taken")
	await step(3)
	want(Play.talk != null, "he thinks something of it")
	while Play.talk:
		Play.speak()
		await step(3)
	await secs(0.8)
	want(Play.count("amberNecklace") == 1 and Play.S.did.has("seen:necklace") and not Cave.it.beads.visible, "it is in the bag and lies there no more")
	want(Tasks.ready("necklace"), "and it can be told")
	var hp := Play.max_hp()
	for i in Play.S.slots.size(): if Play.S.slots[i] and Play.S.slots[i].it == "amberNecklace": Play.use(i)
	want(Play.S.gear.get("neck") == "amberNecklace" and Play.max_hp() == hp + 10.0, "round his neck, and ten more health: %.0f to %.0f" % [hp, Play.max_hp()])
	tap(KEY_TAB)
	await secs(0.9)
	await pic("beads_worn")
	tap(KEY_TAB)
	await secs(0.4)
	Tasks._pay("necklace")
	want(Play.S.gear.get("neck") == "amberNecklace", "and he keeps it")
	Cave.leave(true)
	await secs(1.5)

## A save with quests that are asked no more.
func _old() -> void:
	Play.S.quests["task.arrows10"] = {"s": "open", "who": "Gorm", "at": 0, "seen": 0, "day": 1, "shown": []}
	Play.S.tasks["flintArrows10"] = "Gorm"
	Play.S.follow = "task.arrows10"
	Tasks.take_over(Play.S)
	want(not Play.S.quests.has("task.arrows10") and not Play.S.tasks.has("flintArrows10") and Play.S.follow == "", "what is asked no more is let go")
	Quests.look()
	Quests.open_list()

## The log's pages of them, what the bag tells of the new things, and the Stray among his runes: pictures.
func _look() -> void:
	_new_deal()
	for q: Array in [["dishRoast", "Bera"], ["axe10", "Dag"], ["cutBoar5", "Arnor"], ["necklace", "Gunnhild"]]: Tasks._take(q[0], q[1])
	Play.give("angelica", 3)
	await secs(3.0)
	for id: String in ["dishRoast", "axe10", "cutBoar5"]:
		UI.open("book")
		UiLog.show("task." + id)
		await secs(0.5)
		await press_on(Tasks.text(id).title)
		await secs(0.4)
		await pic("log_" + id)
		UI.shut()
		await secs(0.4)
	Play.S.runes.axeback = 1
	Play.S.c1.blot = 9
	for i in 6: Play.S.slots[i + 12] = {"it": ["leafRoast", "reindeerStew", "amberNecklace", "throwAxe", "beltPouch", "clothSack"][i], "n": 1}
	UI.open("book")
	UI.it.panels.book._go("runes")
	await secs(0.7)
	await pic("runes")
	UI.shut()
	await secs(0.4)
	tap(KEY_TAB)
	await secs(0.8)
	UI.it.panels.bag.over = {"k": "bag", "i": 13} if "over" in UI.it.panels.bag else null
	await pic("things")

## It thrown with the button and come back, in pictures.
func _fly() -> void:
	for b: Foe in Beasts.list: b.held = true
	tp(60.0, 4.0, 60.0, 14.0)
	Play.S.runes.axeback = 1
	Play.S.slots[0] = {"it": "throwAxe", "n": 1}
	Play.S.hand = 0
	Play.wear()
	await secs(3.0)
	var had := Stray._out.size()
	button(MOUSE_BUTTON_LEFT)
	await step(4)
	button(MOUSE_BUTTON_LEFT, false)
	await until(func(): return Stray._out.size() > had, 2.0)
	want(Stray._out.size() > had, "thrown with the button it is on its way")
	var n := 0
	var clock := 0.0
	while Stray._out.size() and clock < 3.0:
		if clock > 1.0 and n < 12 and int(round(clock * 30.0)) % 3 == 0:
			await pic("fly%d" % n, {"yaw": 1.25, "dist": 9.0, "pitch": 0.12})
			n += 1
		await step(1)
		clock += F
	await pic("fly_end")
	want(Play.count("throwAxe") == 1, "and it is his again")

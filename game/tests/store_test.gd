extends Bot
## Old Aslak's store (Robin, 2026-12-30): E with him opens it once his brother is found; what he teaches and trades is paid for, kept count of by the day, and what waits says why.
##   sh tools/run.sh bot=store_test out=C:/folder [pic=1]

func play() -> void:
	await secs(0.5)
	Play.S.seen.woke = 1
	Play.S.q = "done"
	Quests.skip_chapter(0)
	Play.S.c1 = {"aslak": 2}
	Play.S.day.t = 11.0
	Play.did("seen:brynjasmark")
	Play.did("talk:aslak:brother")
	Quests.look(true)
	Play.give("adze", 1, true)
	for it in ["wood", "fiber", "leather", "sinew", "wolfPelt"]: Play.give(it, 12, true)
	await _to_him()
	want(not Play.talk == null, "he has something to say of his brother first")
	for i in 6:
		if Play.talk == null: break
		Play.speak()
		await step(3)
	want(UI.is_open() == "store", "and then his store stands open: '%s'" % UI.is_open())
	want(QuestTree.done("quest.aslak.brother") and Quests._state("quest.aslak.craft") == "open", "the quest is done and the craft is the next: " + ", ".join(Quests.open_list().map(func(q): return q.title)))
	var P: UiStore = UI.it.panels.store
	want(P._on == "l_ship" and P._entry("l_ship").state == "can", "the craft lies open: " + P._on)
	want(P._entry("l_sail").state == "waits" and P._entry("l_sail").why != "", "the sail waits: " + P._entry("l_sail").why)
	await step(20)
	await _shot("first")
	P._take()
	want(Play.S.held.has("l_ship") and Play.count("sinew") == 11, "learnt and paid")
	want(Play.known().any(func(r): return r.it == "rope"), "rope can be made now")
	await step(4)
	Quests.look(true)
	want(QuestTree.done("quest.aslak.craft"), "and that quest is done")
	P._on = "timber"
	P.refresh()
	var had := Play.count("timber")
	P._take()
	P._take()
	want(Play.count("timber") == had + 6 and Play.count("wolfPelt") == 10, "six lengths of timber for two pelts")
	P._take()
	want(Play.count("timber") == had + 6 and P._entry("timber").why == "More in the morning", "no more today: " + P._entry("timber").why)
	await step(20)
	await _shot("trade")
	Play.S.day.n += 1
	want(P._entry("timber").state == "can", "in the morning there is more")
	UI.shut()
	await secs(0.5)
	await _to_him()
	want(UI.is_open() == "store" or Play.talk != null, "a word with him later: %s, %s" % [UI.is_open(), Play.talk])
	for i in 4:
		if Play.talk == null: break
		Play.speak()
		await step(3)
	want(UI.is_open() == "store", "opens it again")
	UI.shut()
	await secs(0.5)
	await _to_him()
	want(UI.is_open() == "store" and Play.talk == null, "and the third time at once, with nothing said before")

func _to_him() -> void:
	var q = Folk.by_name("Old Aslak")
	await tp(q.x + 1.2, q.z + 0.6, q.x, q.z)
	for i in 240:      # the village comes to life beside the game, and he goes to his yard with it
		if q.v.on: break
		await get_tree().process_frame
		await step()
	await tp(q.x + 1.2, q.z + 0.6, q.x, q.z)
	await step(10)
	Ch1.talk_to(q)
	await step(6)

func _shot(n: String) -> void: if main.args.has("pic"): await pic(n)

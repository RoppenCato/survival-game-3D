extends "res://tests/play1.gd"
## Every quest gives something (Robin, 2026-12-29):   sh tools/run.sh bot=gifts_test out=C:/folder
## Each has a gift, each thing in it exists, it comes into the bag once and never again, and the plaque and the log's page show it.

func play() -> void:
	Play.chapter_one()
	await step(5)
	await idle(6.0)
	for q: Dictionary in Quests.all():
		var g := Quests.gifts(q)
		want(not g.is_empty(), "%s gives something" % q.id)
		for x: Dictionary in g: if x.has("it"): want(Play.ITEM.has(x.it), "there is such a thing: %s" % x.it)
	for id: String in ["quest.elm-bow", "quest.aslak.brother", "quest.village.blot"]: await _one_quest(id)

func _one_quest(id: String) -> void:
	var q := Quests._quest(id)
	Play.S.quests[id] = {"s": "open", "shown": [], "day": 1}
	UI.quest_news.clear()
	var had := {}
	for g: Dictionary in Quests.gifts(q): if g.has("it"): had[g.it] = Play.count(g.it)
	for c: String in UiLog._leaves(q.done): Play.S.did[c] = 1
	Quests.look()
	for g: Dictionary in Quests.gifts(q): if g.has("it"): want(Play.count(g.it) == had[g.it] + g.n, "%s: %d of %s in the bag" % [id, g.n, g.it])
	Quests.look()
	for g: Dictionary in Quests.gifts(q): if g.has("it"): want(Play.count(g.it) == had[g.it] + g.n, "%s: not given twice" % id)
	await secs(1.4)
	await snap("plaque_" + id.get_slice(".", 1))
	UI.open("book")
	UiLog.show(id)
	await secs(0.4)
	await snap("page_" + id.get_slice(".", 1))
	UI.shut()
	await secs(3.0)

func snap(name_: String) -> void:
	await RenderingServer.frame_post_draw
	var out: String = main.args.get("out", "")
	if out: main.get_viewport().get_texture().get_image().save_png(out.path_join(name_ + ".png"))

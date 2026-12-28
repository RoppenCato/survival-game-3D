extends "res://tests/play1.gd"
## The small quests (src/tasks.gd):   sh tools/run.sh bot=tasks_test [only=deal,arnor,whole,altar]
## Dealt fairly over many games; asked, counted, told and paid with the real keys; given up and asked again; kept by a save; and the wolf's quest sends him to the altar.

func play() -> void:
	Play.chapter_one()
	await step(5)
	await idle(8.0)
	for p: String in String(main.args.get("only", "deal,whole,altar,arnor")).split(","):
		say("== " + p)
		await call("_" + p)

func _new_deal() -> void:
	Play.S.tasks = {}
	for k in Play.S.quests.keys(): if k.begins_with("task."): Play.S.quests.erase(k)
	Tasks.look()

func _deal() -> void:
	var by := {}
	var who := {}
	for i in 200:
		_new_deal()
		var d := Tasks._deal()
		want(d.size() == Tasks._ids().size(), "every small quest is given to somebody: %d of %d" % [d.size(), Tasks._ids().size()])
		var many := {}
		for id in d:
			var v := Tasks.place(d[id])
			by[v] = by.get(v, 0) + 1
			many[d[id]] = many.get(d[id], 0) + 1
			who.get_or_add(id, {})[d[id]] = 1
		for n in many: if n != "Arnor" and n != "Arnfinn": want(many[n] <= 2, "%s has %d to ask" % [n, many[n]])
	for v in by: say("   %s: %.1f a game" % [v, by[v] / 200.0])
	for id in who: say("   %s: asked by %s" % [id, ", ".join(who[id].keys())])
	for id in Tasks._ids(): want(Tasks.PAYS.has(id), "it pays: " + id)
	for id in Tasks.PAYS: for it in Tasks.PAYS[id]: want(Play.ITEM.has(it), "there is such a thing: " + it)
	_new_deal()

func _person(n: String) -> Variant: return Folk.by_name(n)

func _ask_of(n: String) -> Array:
	var q = _person(n)
	Folk.put(n, q.x, q.z)
	tp(q.x + 1.3, q.z + 0.3, q.x, q.z)
	await secs(0.5)
	var said := []
	Ch1.talk_to(q)
	while Play.talk:
		said.append(Play.talk.t[Play.talk.i])
		Play.speak()
		await step(3)
	await secs(0.7)
	return said

func _whole() -> void:
	_new_deal()
	want(Tasks.offers().size() == 0 or not Tasks.offers().keys().any(func(w): return Tasks._home(w) == 0), "nobody in the first village asks before the story's own have spoken")
	Play.did("talk:aslak:brother")
	Play.S.tasks["boars3"] = "Gorm"
	for it in ["deer2", "flint5"]: if Play.S.tasks[it] == "Gorm": Play.S.tasks[it] = "Gunnhild"
	var o := Tasks.offers()
	say("   calling now: " + str(o))
	want(o.values().has("boars3"), "Gorm calls with his boars")
	want(o.size() >= 3, "others call too: %d" % o.size())
	var v := {}
	for w in o: v[Tasks._home(w)] = v.get(Tasks._home(w), 0) + 1
	for i in v: want(v[i] <= Tasks.CALLS, "%d call in village %d" % [v[i], i])
	var said: Array = await _ask_of("Gorm")
	say("   " + " / ".join(said))
	want(Tasks.state("boars3") == "open", "taken on: " + Tasks.state("boars3"))
	want(not said.any(func(s): return s.contains("{")), "no empty slot in what is said")
	var p := Quests.page("task.boars3")
	say("   " + str(p))
	want(p.goals[0].have == 0 and p.goals[0].need == 3 and p.giver == "Gorm" and p.place == "Brynjasmark", "its page")
	want(Quests.open_list().any(func(q): return q.id == "task.boars3"), "it stands in the log")
	for i in 3:
		want(not Tasks.ready("boars3"), "not ready after %d" % i)
		Play.did("killed:boar")
		await step(4)
		want(Tasks.have("boars3") == i + 1, "%d counted" % (i + 1))
	want(Tasks.marks().get("Gorm") == "?", "he waits with a ?")
	var had := Play.count("leather")
	said = await _ask_of("Gorm")
	say("   " + " / ".join(said))
	want(Tasks.state("boars3") == "done", "told and done")
	want(Play.count("leather") == had + 3, "paid in leather: %d to %d" % [had, Play.count("leather")])
	want(Quests.done_list().any(func(q): return q.id == "task.boars3"), "it stands under what is done")
	# something brought
	Play.S.tasks["flint5"] = "Bera"
	Play.S.held.flint = 1
	Tasks.look()
	want(Tasks.offers().get("Bera") == "flint5" or Tasks._open_to("flint5"), "Bera may ask for flint")
	Tasks._take("flint5", "Bera")
	Play.give("flint", 4)
	want(not Tasks.ready("flint5"), "four are not five")
	Play.give("flint", 3)
	await step(3)
	want(Tasks.ready("flint5"), "seven are enough")
	await _ask_of("Bera")
	want(Play.count("flint") == 2, "five handed over, two left: %d" % Play.count("flint"))
	# given up, and asked again
	Tasks._take("deer2", Tasks._deal().deer2)
	Play.did("killed:deer")
	Quests.give_up("task.deer2")
	want(Tasks.state("deer2") == "", "given up")
	Tasks._take("deer2", Tasks._deal().deer2)
	want(Tasks.have("deer2") == 0, "and counted from nothing again")
	# kept
	Play.did("killed:deer")
	var was := JSON.stringify([Play.S.quests, Play.S.tasks], "", true)
	var S: Dictionary = str_to_var(var_to_str(Play.S))
	want(JSON.stringify([S.quests, S.tasks], "", true) == was, "a save keeps them")
	# all of them, one after another, by their own conditions
	for id: String in Tasks._ids():
		for w in [false, true]: want(Tasks.text(id).ask.size() > 0 and Tasks.PAYS[id].size() > 0, "whole: " + id)
	await _pic_offers()

func _pic_offers() -> void:
	await secs(3.0)
	await pic("offers")

func _altar() -> void:
	Play.S.c1.blot = 1
	Play.did("talk:hallveig:wait")
	var a: Dictionary = Ch1.altar()
	for q in Folk.list: if q.v.i == 0 and Vector2(q.x - a.x, q.z - a.z).length() < 8.0: Folk.put(q.n, 383.0, 100.0)
	tp(a.x + 0.4, a.z + 2.4, a.x, a.z)
	await secs(0.4)
	want(label() == "Lay a wolf on the altar", "at the altar without one he is told what is wanted: " + label())
	await _bring("wolf", a.x, a.z)
	var m: Array = Quests.marks().filter(func(q): return q.id == "The altar")
	want(m.size() == 1 and m[0].w == "?", "with the wolf on his shoulders the mark stands over the altar")
	want(not Quests.marks().any(func(q): return q.id == "Hallveig"), "and not over Hallveig")
	await pic("altar")
	Folk.put("Hallveig", 383.0, 106.0)      # by the fire, as on most days
	var w = Folk.by_name("Hallveig")
	tp(w.x + 1.6, w.z + 1.6, w.x, w.z)
	await secs(1.2)
	want(UI.said.get("who") == "Hallveig", "she calls to him where it goes: %s; she %s, he %s, altar %s, on his back %s, talk %s" % [UI.said.get("x"), Vector2(w.x, w.z), Vector2(h().p.x, h().p.z), Vector2(a.x, a.z), Fight.carrying(), Play.talk])
	tp(a.x + 0.4, a.z + 2.4, a.x, a.z)
	await secs(0.4)
	want(await use("Lay it on the altar"), "he lays it there: " + label())
	await secs(3.0)
	want(Play.S.c1.blot == 2, "and the rite can begin")

func _arnor() -> void:
	_new_deal()
	Play.S.q = "deer"
	Play.S.seen.graves = 2
	Play.spend("roastVenison", Play.count("roastVenison"))
	for k in ["made:bow", "talk:arnor:deer"]: Play.S.did[k] = 1
	Play.S.did.erase("gave:roastVenison:arnor")
	want(Tasks.offers().get("Arnor") == "arrows0", "Arnor asks for arrows first: " + str(Tasks.offers().get("Arnor")))
	var w: Array = Play._words()
	want(w[0].size() == 2 and w[0][1].contains("ten"), "in his words: " + str(w[0]))
	w[1].call()
	Play.did("made:arrow", 5)
	want(Tasks.have("arrows0") == 5, "five made")
	Play.did("made:arrow", 5)
	want(Tasks.ready("arrows0"), "ten made")
	w = Play._words()
	say("   " + str(w[0]))
	w[1].call()
	want(Tasks.state("arrows0") == "done", "paid")

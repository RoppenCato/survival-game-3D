extends "res://tests/play1.gd"
## The small quests (src/tasks.gd):   sh tools/run.sh bot=tasks_test [only=deal,arnor,whole,altar,drawn]
## Dealt fairly over many games; asked, counted, told and paid with the real keys; given up and asked again; kept by a save; and the wolf's quest sends him to the altar.

func play() -> void:
	Play.chapter_one()
	await step(5)
	await idle(8.0)
	for p: String in String(main.args.get("only", "deal,whole,altar,arnor,drawn")).split(","):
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
		want(d.size() == Tasks._here().size(), "every small quest is given to somebody: %d of %d" % [d.size(), Tasks._here().size()])
		var many := {}
		for id in d:
			var v := Tasks.place(d[id])
			by[v] = by.get(v, 0) + 1
			many[d[id]] = many.get(d[id], 0) + 1
			who.get_or_add(id, {})[d[id]] = 1
		for n in many: if n != "Arnor" and n != "Arnfinn": want(many[n] <= 2, "%s has %d to ask" % [n, many[n]])
	for v in by: say("   %s: %.1f a game" % [v, by[v] / 200.0])
	for id in who: say("   %s: asked by %s" % [id, ", ".join(who[id].keys())])
	for id in Tasks._here(): want(Tasks.PAYS.has(id), "it pays: " + id)
	for id in Tasks.PAYS:
		want(not Tasks.text(id).is_empty(), "somebody asks it: " + id)
		for it in Tasks.PAYS[id]:
			want(Play.ITEM.has(it), "there is such a thing: " + it)
			want(it not in Goods.ARROWS, "no arrows for a reward: " + id)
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
	want(o.values().has("necklace") and not o.values().has("boars3"), "the necklace is asked first, while the cave is before him still")
	Play.S.held["adze"] = 1
	want(not Tasks.offers().values().has("necklace"), "and not by one who has been in there for Hogni")
	Play.S.did["seen:necklace"] = 1
	want(Tasks.offers().values().has("necklace"), "but to him who has found it")
	Play.S.held.erase("adze")
	Play.S.did.erase("seen:necklace")
	Play.S.quests["task.necklace"] = {"s": "done", "shown": [], "day": 1, "who": o.keys()[0], "at": 0, "seen": 1}
	o = Tasks.offers()
	want(o.values().has("boars3"), "Gorm calls with his boars")
	want(o.size() >= 1 and o.size() + QuestTree.next().size() + QuestTree.open_count() <= QuestTree.MOST, "and with the story's no more than three: %d" % o.size())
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
	var had := Play.count("clothSack")
	said = await _ask_of("Gorm")
	say("   " + " / ".join(said))
	want(Tasks.state("boars3") == "done", "told and done")
	want(Play.count("clothSack") == had + 1, "paid with a sack: %d to %d" % [had, Play.count("clothSack")])
	want(Quests.done_list().any(func(q): return q.id == "task.boars3"), "it stands under what is done")
	# something brought
	Play.S.tasks["flint5"] = "Bera"
	Play.S.held.flint = 1
	Tasks.look()
	want(not Tasks._open_to("flint5") and not Tasks.offers().has("Bera"), "flint lies over the water: Bera waits")
	for id in ["quest.aslak.craft", "quest.home", "quest.aslak.brother", "quest.village.blot"]: Play.S.quests[id] = {"s": "done", "shown": [], "day": 1}
	QuestTree.looked()
	want(Tasks._open_to("flint5"), "and may ask when what there was to do at home is done")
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
	for id: String in Tasks._here():
		for w in [false, true]: want(Tasks.text(id).ask.size() > 0 and Tasks.page(id).gifts.size() > 0, "whole: " + id)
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
	for q: Dictionary in Quests.all(): Play.S.quests[q.id] = {"s": "done", "shown": [], "day": 1}      # the story's leave him room
	QuestTree.looked()
	want(Tasks.offers().get("Arnor") == "boars0", "Arnor asks for boars: " + str(Tasks.offers().get("Arnor")))
	var w: Array = Play._words()
	say("   " + str(w[0]))
	w[1].call()
	want(Tasks.state("boars0") == "open", "and he has it")

## The red figures and Hogni's fire in the cave speak once each, the fire only while he lies unfound; Old Aslak has a word about the figures, once.
func _drawn() -> void:
	while Play.talk:      # the part before this one may have ended in the middle of somebody's words
		Play.speak()
		await step(3)
	tp(Cave.MOUTH.out.x, Cave.MOUTH.out.z)
	await secs(1.0)
	Cave.enter()
	await until(func(): return Cave.inside() and UI.fading == null, 6.0)
	Play.S.c1.merge({"aslak": 4, "tr": {"0": 1, "1": 1, "2": 1, "3": 1}}, true)
	var L := Text.lines("line.cave.traces")
	for i: int in [5, 4]:
		UI.speech(null)
		Cave.it.tell = 0.0
		Cave.it._stand(Cave.AT.x + Cave.it.traces[i][0], Cave.AT.z + Cave.it.traces[i][1], 0.0)
		await secs(0.6)
		want(UI.said.get("x") == L[i], "by it he thinks: " + str(UI.said.get("x")))
		await pic("trace%d" % i)
		await secs(5.5)
	Play.S.c1.adze = 1
	Play.S.c1.tr.erase("5")
	UI.speech(null)
	Cave.it._stand(Cave.AT.x + Cave.it.traces[5][0], Cave.AT.z + Cave.it.traces[5][1], 0.0)
	await secs(0.8)
	want(UI.said.is_empty(), "nothing by the fire once Hogni is found: " + str(UI.said.get("x")))
	Cave.leave(true)
	await secs(1.5)
	for k: String in ["sw", "sl", "sh", "so"]: Play.S.c1[k] = 1
	var a: Array = Ch1._aslak()
	want(a[0] == Text.lines("line.aslak.drawn"), "Old Aslak of the figures: " + str(a[0]))
	a[1].call()
	want(Ch1._aslak()[0] != Text.lines("line.aslak.drawn"), "and only once: " + str(Ch1._aslak()[0]))

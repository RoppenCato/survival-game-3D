extends Bot
## The tree of quests (Robin, 2026-12-30: "You should have at most 3 quests available at a time"): the chapters gone through by chance, a quest finished here and one taken there in any order, by the game's own
## code; whatever he does there are never more than three, on both hands together, none sends him over the water before its time, and all of the story's are done in the end.
##   GODOT="--fixed-fps 60 --headless" sh tools/run.sh bot=tree_test out=C:/folder [n=12] [show=1]

const FAR := ["quest.aslak.boat", "quest.saltvik", "quest.sail", "quest.fish", "quest.elm-bow", "quest.old-man", "quest.sail-out"]
const FAR_SMALL := ["flint5", "salt4", "timber3", "fish5", "skerry", "elm4"]

var rng := RandomNumberGenerator.new()
var most := 0
var show := false

func play() -> void:
	show = main.args.has("show")
	for i in int(main.args.get("n", "12")):
		rng.seed = 100 + i
		_one(i)
		await step(1)
	want(most <= QuestTree.MOST, "never more than three at a time: %d" % most)
	_waits()

func _count(when: String) -> void:
	QuestTree.looked()
	Tasks._over_at = -1000
	var open_ := QuestTree.open_count()
	var asked := QuestTree.next().size() + Tasks.offers().size()
	if open_ + asked > QuestTree.MOST and most < open_ + asked: say("!! %d taken on and %d asked %s: %s" % [open_, asked, when, _told()])
	most = maxi(most, open_ + asked)

func _told() -> String:
	return ", ".join(Quests.open_list().map(func(q): return q.id) + QuestTree.next().map(func(q): return "(%s)" % q.id) + Tasks.offers().values().map(func(id): return "(%s)" % id))

func _begin() -> void:
	Play.S = Play.fresh()
	Play.S.seen.woke = 1
	QuestTree.looked()
	Quests.look(true)
	UiChart._seen.fill(255)      # he has been everywhere: nothing is hidden by the map

## Everything of a condition has come to pass, as far as it is a deed.
func _finish(id: String) -> void:
	var q := Quests._quest(id)
	Quests._passed(q.opens)
	Quests._passed(q.done)
	Play.S.quests[id].s = "done"
	Play.S.did["seen:cave"] = 1

func _one(n: int) -> void:
	_begin()
	var order := []
	var early := []
	for k in 400:
		Quests.look(true)
		_count("after " + (order[-1] if order else "the start"))
		var L: Array = Quests.open_list().map(func(q): return q.id)
		for id: String in L:
			var far: bool = id in FAR or Tasks.of(id) in FAR_SMALL
			if far and not QuestTree.out() and not id in early: early.append(id)
		# what he could do now: end one he has, begin one he is asked
		var may := L.map(func(id): return ["end", id]) + QuestTree.next().map(func(q): return ["begin", q.id])
		var offers := Tasks.offers()
		for who: String in offers: may.append(["take", offers[who], who])
		for q in Quests.all():      # what Arnor asks, and what opens by itself with something of the world (a stone, a house, a ship)
			if Quests._state(q.id) == "" and QuestTree.reached(q) and int(q.chapter) < 2 and not QuestTree.next().has(q) and QuestTree.open_count() < QuestTree.MOST: may.append(["begin", q.id])
		if may.is_empty(): break
		var a: Array = may[rng.randi() % may.size()]
		match a[0]:
			"end":
				if Tasks.of(a[1]): Play.S.quests[a[1]].s = "done"
				else: _finish(a[1])
				order.append(a[1])
			"begin":
				Quests._passed(Quests._quest(a[1]).opens)
				Quests.look(true)
				if Quests._state(a[1]) == "" and QuestTree.open_count() < QuestTree.MOST: Play.S.quests[a[1]] = {"s": "open", "shown": [], "day": 1}
			"take": Tasks._take(a[1], a[2])
		QuestTree.looked()
	if show: say("   " + " > ".join(order).replace("quest.", "").replace("task.", "+"))
	want(early.is_empty(), "%d: nothing sent him over the water before the island's own were done %s" % [n, early])
	var left: Array = Quests.all().filter(func(q): return int(q.chapter) < 2 and Quests._state(q.id) != "done").map(func(q): return q.id)
	want(left.is_empty(), "%d: chapters 0 and 1 gone through, %d done, left %s" % [n, order.size(), left])

## Three in hand: a fourth waits, and comes when there is room; nobody else calls.
func _waits() -> void:
	_begin()
	for id in ["quest.shore", "quest.arnor.house", "quest.bow", "quest.arnor.deer", "quest.sail-east", "quest.aslak.brother", "quest.village.blot", "quest.aslak.craft", "quest.home", "quest.pot"]:
		Play.S.quests[id] = {"s": "done", "shown": [], "day": 1}
		Quests._passed(Quests._quest(id).opens)
		Quests._passed(Quests._quest(id).done)
	for id in ["boars3", "lookout"]: Play.S.quests["task." + id] = {"s": "open", "shown": [], "day": 1, "who": "Gorm", "at": 0, "seen": 0}
	QuestTree.looked()
	Quests.look(true)
	want(Quests._state("quest.aslak.boat") == "open" and Quests._state("quest.saltvik") == "", "with two small ones the ship is third, and Saltvik waits: " + _told())
	want(QuestTree.next().is_empty() and Tasks.offers().is_empty(), "and nobody calls")
	Play.S.quests["task.boars3"].s = "done"
	Quests.look(true)
	want(Quests._state("quest.saltvik") == "open", "one of them done, and it comes: " + _told())

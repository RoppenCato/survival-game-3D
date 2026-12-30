extends Bot
## The small quests of the south and the north: who asks, and what comes first when one speaks with them. Somebody at Sildevik always has something small to ask, and when it is done Vagn comes along:  sh tools/run.sh water=south bot=small_test
func play() -> void:
	await asked()
	if Waters.now == "south": await peace()
	if Waters.now != "south": return
	var at := -1
	for p: Dictionary in Village.places: if p.get("key", "") == "sildevik": at = int(p.i)
	want(at >= 0, "Sildevik is number %d" % at)
	var its: Dictionary = Village.places.filter(func(p: Dictionary) -> bool: return int(p.i) == at)[0]
	await tp(its.x, its.z)      # where he stands they call first
	for n in 12:
		Play.S.tasks = {}
		Play.S.quests = {}
		Play.S.did = {}
		Play.S.hird = {}
		Tasks._deal()
		var there: Array = Folk.of_place(at).map(func(w: Array) -> String: return w[0])
		var o := Tasks.offers()
		var mine := o.keys().filter(func(w: String) -> bool: return w in there)
		want(mine.size() > 0, "game %d: %s asks for %s" % [n, mine, mine.map(func(w: String) -> String: return o[w])])
		if mine.is_empty(): continue
		var id: String = o[mine[0]]
		Tasks._take(id, mine[0])
		var q := Tasks.text(id)
		if q.kind == "bring": for s: Dictionary in Tasks.parts(id): Play.give(s.what, s.n)
		elif q.kind == "find": Play.did("seen:" + q.what)
		else: for i in int(q.n): Play.did(Tasks._deed(q))
		Tasks._pay(id)
		want(Play.S.did.has("task:sildevik") and Hird.would("vagn"), "after \"%s\" Vagn would come" % q.title)

## Every small quest of this water has somebody who asks it, the story's word comes before it, and a talk gives and ends it.
func asked() -> void:
	Play.S.tasks = {}
	Play.S.quests = {}
	Play.S.did = {}
	var d := Tasks._deal()
	for id: String in Tasks._here():
		want(d.has(id) and Tasks._home(d[id]) >= 0, "%s is asked by %s" % [id, d.get(id)])
		if not d.has(id): continue
		var who: String = d[id]
		Play.S.quests = {}
		Play.S.did = {}
		for k in ["held:flint", "held:flintAxe" if id != "flintAxe1" else "talk", "held:throwAxe", "held:roastVenison", "held:d_boarStew", "seen:cave", "talk:arnor:mended", "talk:aslak:brother"]: Play.S.did[k] = 1
		for s: Dictionary in Quests.all(): Play.S.quests[s.id] = {"s": "done", "shown": [], "day": 1}      # the story's is behind him, so there is room
		for other: String in Tasks._here(): if other != id: Play.S.did["task:" + other] = 1
		QuestTree.looked()
		Tasks._over_at = -1000
		for other: String in Tasks._here(): if other != id: Play.S.quests["task." + other] = {"s": "done"}      # this one alone is left to ask
		var q := {"n": who}
		var p := Ch2.who(who)
		var first := Ch2.words(q) as Array
		var ask: Array = Tasks.text(id).ask.map(Tasks._fill.bind(id))
		if p.has("sells") or p.get("id", "") in ["osric", "ubbe", "rane", "oddny"]:
			want(first[0] != ask, "%s first says his own: %s" % [who, first[0][0]])
			first = Ch2.words(q)
			if Ch2.OWN.has(p.id):
				want(first[0] != ask, "nor before what %s asks in the story" % who)
				Play.did(Ch2.OWN[p.id])
				first = Ch2.words(q)
		want(first[0] == ask, "%s then asks: %s" % [who, first[0][0]])
		if first[0] != ask: continue
		first[1].call()
		want(Tasks.state(id) == "open", "%s is taken" % id)
		var x := Tasks.text(id)
		if x.kind == "bring": for s: Dictionary in Tasks.parts(id): Play.give(s.what, s.n)
		elif x.kind == "find": Play.did("seen:" + x.what)
		else: for i in int(x.n): Play.did(Tasks._deed(x))
		var end := Ch2.words(q) as Array
		want(end[0][0] == Tasks._fill(x.done, id), "and ended with %s" % end[0][0])
		end[1].call()
		want(Tasks.state(id) == "done", "%s is done" % id)
		Play.S.slots.fill(null)
	await step(1)

## The city's peace: two words, then it is broken; no merchant opens, Onund takes his silver, and else it is forgotten by the second morning.
func peace() -> void:
	Play.S.c2 = {}
	Play.S.did = {"spoke:skjalm": 1}
	var h: Hero = main.hero
	var q = Folk.by_name("Skjalm")
	if not want(q != null, "Skjalm is there"): return
	await tp(q.x + sin(q.yaw) * 1.3, q.z + cos(q.yaw) * 1.3, q.x, q.z)
	await until(func() -> bool: return q.d < 5.0, 40.0)      # the town wakes in a thread of its own
	await tp(q.x + sin(q.yaw) * 1.3, q.z + cos(q.yaw) * 1.3, q.x, q.z)
	var him := atan2(q.x - h.p.x, q.z - h.p.z)
	want(Folk.near(h.p, him) != null, "he stands before Skjalm")
	for i in 3:
		Ch2._struck_t = -99.0
		Ch2.struck(h.p, him)
		say("after %d: %s" % [i + 1, Play.S.c2])
		want(Ch2.broken() == (i == 2), "the peace is %s" % ("broken" if i == 2 else "still whole"))
		await step(5)
	want(not (Ch2.words({"n": "Skjalm"})[1] as Callable).is_valid(), "Skjalm does not open")
	want(Ch2.words({"n": "Ubbe"})[0][0] == Text.lines("line.gate.broken")[0], "Ubbe has heard of it")
	var o := Ch2.words({"n": "Onund"}) as Array
	o[1].call()
	want(Ch2.broken(), "without silver nothing is settled")
	Play.give("silver", 12)
	o[1].call()
	want(not Ch2.broken() and Play.count("silver") == 2, "for ten silver the peace is whole")
	want((Ch2.words({"n": "Skjalm"})[1] as Callable).is_valid(), "and Skjalm opens")
	Play.S.c2.broken = int(Play.S.day.n) + 1
	Play.S.day.n += 1
	want(Ch2.broken(), "the next day it still is")
	Play.S.day.n += 1
	want(not Ch2.broken(), "the one after it is forgotten")
	Trade.open("skjalm")
	await step(3)
	want(Trade.shops().size() == 1, "his shop is on the map: %s" % [Trade.shops()])
	UI.shut(true)

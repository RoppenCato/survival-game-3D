extends Bot
## The small quests of the south and the north: who asks, and what comes first when one speaks with them. Somebody at Sildevik always has something small to ask, and when it is done Vagn comes along:  sh tools/run.sh water=south bot=small_test
func play() -> void:
	await asked()
	if Waters.now != "south": return
	var at := -1
	for p: Dictionary in Village.places: if p.get("key", "") == "sildevik": at = int(p.i)
	want(at >= 0, "Sildevik is number %d" % at)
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
		if q.kind == "bring": Play.give(q.what, int(q.n))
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
		Play.S.did = {"held:flint": 1}
		Tasks._over_at = -1000
		for other: String in Tasks._here(): if other != id: Play.S.quests["task." + other] = {"s": "done"}      # this one alone is left to ask
		var q := {"n": who}
		var p := Ch2.who(who)
		var first := Ch2.words(q) as Array
		var ask: Array = Tasks.text(id).ask.map(Tasks._fill.bind(id))
		if p.has("sells") or p.get("id", "") in ["osric", "ubbe", "rane", "oddny"]:
			want(first[0] != ask, "%s first says his own: %s" % [who, first[0][0]])
			first = Ch2.words(q)
		want(first[0] == ask, "%s then asks: %s" % [who, first[0][0]])
		if first[0] != ask: continue
		first[1].call()
		want(Tasks.state(id) == "open", "%s is taken" % id)
		var x := Tasks.text(id)
		if x.kind == "bring": Play.give(x.what, int(x.n))
		elif x.kind == "find": Play.did("seen:" + x.what)
		else: for i in int(x.n): Play.did(Tasks._deed(x))
		var end := Ch2.words(q) as Array
		want(end[0][0] == Tasks._fill(x.done, id), "and ended with %s" % end[0][0])
		end[1].call()
		want(Tasks.state(id) == "done", "%s is done" % id)
		Play.S.slots.fill(null)
	await step(1)

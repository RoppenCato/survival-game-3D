class_name Tasks
extends RefCounted
## The small quests (Robin, 2026-12-28: "some basic quests like 'hunt 3 boars' etc with appropriate rewards to encourage engaging in the systems ... distributed randomly to islands. Random within
## reason of course"). The words are Lorne, LD's (game/text/tasks.json); who asks for what is dealt anew for each game among those whose calling it is, spread over the villages. When each is asked,
## what it pays and how many are asked at once stand here (mine). They are kept in Play.S.quests as "task.<id>", beside the story's.

const NUMBER := ["none", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve"]
const TENS := {20: "twenty", 30: "thirty"}
const CALLS := 2                 ## and so many call to him in one village at a time
const HERE := ["mushrooms4", "roseroot3", "lookout", "deer2", "boars3", "wolves4", "salt4", "dishRoast"]     ## asked on the big island only, where the cave, the mountain and the beasts are
const IN := {"necklace": [0], "angelica4": [3]}      ## and these in one village: the necklace where the way to the cave begins, the broth at Saltvik, whose one dish by a quest it is (Meals.POTS)

## What must be behind him before it is asked: where each hangs in the tree (docs/state/quests.md). A quest of the story by its id, "task:" one of these, or a condition as in quests.json. First what is on the island he is on;
## what sends him over the water, only after the quest that takes him there. Which follows which is mine.
const WHEN := {
	"boars0": "talk:arnor:mended",
	"lookout": "talk:aslak:brother", "roseroot3": "task:lookout", "angelica4": "quest.saltvik",
	"deer2": "task:boars3", "dishRoast": {"all": ["task:deer2", "held:roastVenison"]}, "leather4": "task:boars3",
	"mushrooms4": "talk:aslak:brother", "necklace": null, "stew1": {"all": ["held:d_boarStew", "task:mushrooms4"]}, "wolves4": "quest.village.blot",
	"flint5": {"all": ["quest.aslak.craft", "quest.home"]}, "flintAxe1": "held:flint", "axe10": "held:throwAxe", "salt4": "quest.saltvik", "timber3": {"all": ["held:flintAxe", "quest.saltvik"]},
	"fish5": "quest.fish", "skerry": "task:fish5", "elm4": "quest.elm-bow",
	"beer5": "task:venison6", "stones20": "task:wall", "straps6": "quest.raid", "pelts4": "task:straps6", "rope4": "quest.raid", "soup6": "task:salt6",
	"dishStew": "task:berries20", "hood3": "task:wolves5", "roof20": "task:oil8", "ore6": "quest.apple", "crawlers2": "quest.lodger", "icehall": "task:roots4"}
## and what makes it too late to ask
const PAST := {"flintAxe1": "held:flintAxe", "lookout": "look", "skerry": "seen:skerry"}

## What it pays. Robin, 2026-12-29: "Quests shouldnt reward things like "10 arrows" etc. It should make more sense." So each teaches him something (TEACHES), or gives one thing worth having out of the hands of whoever asks:
## what they make, wear or have on their table. Nothing by the heap, nothing he picks up himself, and no apples at home: Mosa wants one in chapter 2, and he is to find Epleton for it. Which, is mine.
const PAYS := {
	"boars0": {"woolHood": 1},
	"boars3": {"clothSack": 1}, "deer2": {"venisonBerries": 3}, "wolves4": {"woolCloak": 1}, "leather4": {"bracers": 1},
	"flint5": {"venisonBerries": 3}, "fish5": {"smokedFish": 5}, "mushrooms4": {"boarStew": 3}, "roseroot3": {"healingDrink": 3}, "angelica4": {"angelicaBroth": 3}, "dishRoast": {"leafRoast": 1},
	"salt4": {"smokedFish": 4}, "elm4": {"boundLegs": 1}, "timber3": {"highBoots": 1}, "stew1": {"healingDrink": 2}, "flintAxe1": {"throwAxe": 3}, "axe10": {},
	"lookout": {"venisonBerries": 3}, "necklace": {}, "skerry": {"smokedFish": 4},
	# the south pays in silver, as a town does; the north in copper and what keeps one warm
	"boars4": {"silver": 6, "boarApples": 2}, "venison6": {"silver": 9}, "straps6": {"silver": 12}, "rope4": {"silver": 9}, "salt6": {"silver": 6, "smokedFish": 3},
	"pelts4": {"silver": 14}, "beer5": {"silver": 6, "angelicaBroth": 2}, "stones20": {"silver": 6}, "soup6": {"silver": 4, "healingDrink": 2}, "wall": {"silver": 5},
	"wolves5": {"reindeerHood": 1}, "berries20": {"boarStew": 3}, "dishStew": {"reindeerStew": 1}, "oil8": {"copperBar": 2}, "roof20": {"copperBar": 2}, "ore6": {"copperBar": 4}, "hood3": {"furBoots": 1},
	"line2": {"smokedFish": 5}, "roots4": {"healingDrink": 3}, "crawlers2": {"copperBar": 4}, "icehall": {"furGloves": 1}}
## What it teaches: a dish, or a rune that is always with him. In words it stands in tasks.json (gift.what). To cut a beast up where it fell is an achievement since that night (feats.gd).
const TEACHES := {"axe10": {"rune": "axeback"}, "dishRoast": {"dish": "leafRoast"}, "dishStew": {"dish": "reindeerStew"}, "angelica4": {"dish": "angelicaBroth"}, "boars4": {"dish": "boarApples"}}
const LISTS := {"tasks": "home", "south": "south", "north": "north"}      ## which water each list of tasks.json is asked in

static var _known := {}

static func text(id: String) -> Dictionary:
	if _known.is_empty():
		for k: String in LISTS:
			for q: Dictionary in Text.file("tasks").get(k, []):
				_known[q.id] = q
				q.water = LISTS[k]
	return _known.get(id, {})

static func _ids() -> Array:
	text("")
	return _known.keys()

## Those asked in the water he is in.
static func _here() -> Array: return _ids().filter(func(id): return text(id).water == Waters.now)

static func of(key: String) -> String: return key.substr(5) if key.begins_with("task.") else ""
static func _kept(id: String) -> Dictionary: return Play.S.quests.get("task." + id, {})
static func state(id: String) -> String: return _kept(id).get("s", "")

# ---- who asks: dealt once in a game ----

static func _deal() -> Dictionary:
	var d: Dictionary = Play.S.get_or_add("tasks", {})
	var left: Array = _here().filter(func(id): return not d.has(id))
	if left.is_empty():
		_sure(d)
		return d
	left.shuffle()
	left.sort_custom(func(a, b): return _fit(a).size() < _fit(b).size())      # those few can ask first, so that they get one at all
	var load_ := {}
	var place := {}
	for id in d: if text(id).get("water") == Waters.now: load_[d[id]] = load_.get(d[id], 0) + 1
	for id: String in left:
		var L: Array = _fit(id)
		if L.is_empty(): continue
		L.shuffle()
		var weight := func(w: Array) -> float: return load_.get(w[0], 0) * 3.0 + place.get(w[1], 0) / float(Folk.of_place(w[1]).size() if w[1] >= 0 else 1)
		var best: Array = L[0]
		for w: Array in L:
			if weight.call(w) < weight.call(best): best = w
		d[id] = best[0]
		load_[best[0]] = load_.get(best[0], 0) + 1
		place[best[1]] = place.get(best[1], 0) + 1
	_sure(d)
	return d

## Somebody at Sildevik has something to ask, however the rest fell out: one of the fellows is won by it (Hird.HOW).
static var _sure_of := {}
static func _sure(d: Dictionary) -> void:
	if Waters.now != "south" or is_same(_sure_of, d): return
	_sure_of = d
	var at := -1
	for p: Dictionary in Village.places: if p.get("key", "") == "sildevik": at = int(p.i)
	if at < 0 or Play.S.did.has("task:sildevik"): return
	var there: Array = Folk.of_place(at).map(func(w: Array) -> String: return w[0])
	if d.keys().any(func(id: String) -> bool: return d[id] in there and state(id) != "done" and text(id).get("water", "") == "south" and (not WHEN.has(id) or _is(WHEN[id]))): return      # one that need not wait for anything
	for id: String in _here():
		if state(id) != "" or WHEN.has(id): continue
		var L: Array = _fit(id).filter(func(w: Array) -> bool: return w[1] == at)
		if L.is_empty(): continue
		d[id] = L[0][0]
		return

## In home water the story's own people have enough to ask. In the south and the north nearly everybody has a name, and those whose calling it is do ask (Ch2.words: what the story has to say comes first);
## not he who leads there, not a troll, not who might come along, and nobody of a place that is there to be raided.
const NOT := ["onund", "eadgyth", "grima"]
static func _asks_not(who: String) -> bool:
	if Waters.at_home(): return who in Quests.NAMES.values()
	var p := Ch2.who(who)
	return p.get("id", "") in NOT or p.get("of", "people") != "people"

static func _raided(v: int) -> bool:
	return not Waters.at_home() and Village.places.any(func(p: Dictionary) -> bool: return int(p.i) == v and p.get("key", "") in RaidPlaces.ids())

## Everybody whose calling it is: [name, village].
static func _fit(id: String) -> Array:
	var by: Array = text(id)["by"]
	if by == ["arnor"]: return [["Arnor", -1]]
	var o := []
	for v: int in _places():
		if id in HERE and v > 2 or IN.has(id) and not v in IN[id] or _raided(v): continue
		for w: Array in Folk.of_place(v):
			if not _asks_not(w[0]) and (by.is_empty() or w[1] in by): o.append([w[0], v])
	return o

static func _places() -> Array: return Village.places.map(func(p): return int(p.i))

static func _home(who: String) -> int:
	for v: int in _places():
		for w: Array in Folk.of_place(v): if w[0] == who: return v
	return -1

static func place(who: String) -> String:
	var p := Ch2.who(who)      # one of the south's or the north's, wherever he himself is now
	if p.has("at"): return str(Ch2.place(Ch2.place(p.at).get("in", p.at)).get("name", ""))
	const KEY := ["brynjasmark", "dagnysnes", "torstensdal", "saltvik", "ulfarstad", "tangholm"]
	for v: int in Folk.WHO:
		for w: Array in Folk.WHO[v]: if w[0] == who: return Text.file("ui").get("place." + KEY[v], "")
	return Text.file("ui").get("place.thorgunnastad", "Thorgunnastad")

# ---- how far it has come ----

## What is asked for: [{what, n, goal}], one thing or two.
static func parts(id: String) -> Array:
	var q := text(id)
	return [{"what": q.what, "n": int(q.n), "goal": q.goal}] + ([{"what": q.too.what, "n": int(q.too.n), "goal": q.too.goal}] if q.has("too") else [])

static func need(id: String) -> int: return parts(id).reduce(func(n: int, p: Dictionary) -> int: return n + p.n, 0)

## What it counts since it was asked; what is to be brought is counted in the bag.
static func have(id: String) -> int:
	var q := text(id)
	if state(id) == "done": return need(id)
	match q.kind:
		"bring":
			if not q.has("too"): return Play.count(q.what)
			return parts(id).reduce(func(n: int, p: Dictionary) -> int: return n + mini(Play.count(p.what), p.n), 0)
		"find": return 1 if _is(PAST.get(id, "seen:" + q.what)) else 0
	return maxi(0, int(Play.S.did.get(_deed(q), 0)) - int(_kept(id).get("at", 0)))

const DEED := {"hunt": "killed:", "fell": "felled:"}
static func _deed(q: Dictionary) -> String: return DEED.get(q.kind, "made:") + q.what

## From what number on it counts. What he has felled before he was asked is worth as much, but for the last two: something is left to do (mine).
static func _from(id: String) -> int:
	var q := text(id)
	var n := int(Play.S.did.get(_deed(q), 0))
	return n - mini(n, maxi(0, int(q.n) - 2)) if q.kind == "fell" else n

static func ready(id: String) -> bool: return state(id) == "open" and have(id) >= need(id)

## Where the thing to be found lies, as Whither says it; "" when nobody knows.
const LIES := {"lookout": "look", "icehall": "at:icehall", "wall": "at:steinborg", "necklace": "cave"}
static func lies(id: String) -> String: return LIES.get(id, "")

static func _is(c: Variant) -> bool:
	if c == null: return true
	if c is Dictionary: return c["all"].all(_is) if c.has("all") else c["any"].any(_is)
	if c == "look": return Play.S.c1.has("look")
	if str(c).begins_with("task:"): return state(str(c).substr(5)) == "done"
	if str(c).begins_with("quest."): return QuestTree.done(c)
	return Quests.met(c)

## Whether it could be asked now.
static func _open_to(id: String) -> bool:
	if state(id) != "" or PAST.has(id) and _is(PAST[id]): return false
	if id == "necklace" and Play.S.held.has("adze") and not Play.S.did.has("seen:necklace"): return false      # he has been in there to the end for Hogni: nobody sends him back for it (Robin, 2026-12-30: "It was also weird cause i got the quest seemingly late, when i had already been to the cave")
	if int(text(id).chapter) == 1 and not (Play.S.did.has("talk:aslak:brother") or Play.S.did.has("talk:hallveig:wait")): return false      # the story first
	if Play.S.season == "winter" and Waters.season("winter") == "winter" and text(id).what in Gather.NO_WINTER: return false      # nothing of it grows then; what the cold north asks for else he brings from home
	return not WHEN.has(id) or _is(WHEN[id])

static func open_ids() -> Array: return _ids().filter(func(id): return state(id) == "open")

## Those who call to him: {name: id}: as many as there is room for beside the story's (quest_tree.gd), no more than two in a village; those of the village he stands in come first, then as they stand in the tree.
static func offers() -> Dictionary:
	var o := {}
	var room := QuestTree.room()
	if room <= 0: return o
	var d := _deal()
	var here := _stands_in()
	var calls := {}
	for near: bool in [true, false]:
		for id: String in _here():
			var who = d.get(id)
			if who == null or o.has(who): continue
			var v := _home(who)
			if (v == here) != near or calls.get(v, 0) >= (CALLS if v >= 0 else 1) or busy(who) or not _open_to(id): continue
			calls[v] = calls.get(v, 0) + 1
			o[who] = id
			if o.size() >= room: return o
	return o

## The village he is in or close by; -2 for none.
static func _stands_in() -> int:
	var p: Vector3 = Main.it.hero.p
	var best := 150.0
	var v := -2
	for q: Dictionary in Village.places:
		var far := Vector2(p.x - q.x, p.z - q.z).length()
		if far < best:
			best = far
			v = int(q.i)
	return v

## He is asked by one of them for one thing at a time.
static func busy(who: String) -> bool: return _asks(who) != ""
static func _asks(who: String) -> String:
	for id in open_ids(): if _kept(id).get("who") == who: return id
	return ""

static var _over := {}
static var _over_at := -1000

## What stands over their heads; asked every frame by several, so it is kept for a moment.
static func marks() -> Dictionary:
	if Time.get_ticks_msec() - _over_at > 400:
		_over_at = Time.get_ticks_msec()
		_over = _marks()
	return _over

static func _marks() -> Dictionary:
	var o := {}
	for who in offers(): o[who] = "!"
	for id in open_ids(): if ready(id): o[_kept(id).who] = "?"
	return o

# ---- what is said ----

static func _fill(s: String, id: String) -> String:
	var who: String = _kept(id).get("who", _deal().get(id, ""))
	var n := int(text(id).n)
	return s.replace("{n}", _word(n)).replace("{m}", _word(int(text(id).get("too", {}).get("n", 0)))).replace("{name}", who).replace("{place}", place(who))
static func _word(n: int) -> String: return TENS.get(n, NUMBER[n] if n < NUMBER.size() else str(n))

## What one of them has to say of it, as Ch1.words gives it: [lines, what follows], or [] when there is nothing. `short`: only what moves it on.
static func words(who: String, short := false) -> Array:
	var id := _asks(who)
	if id and ready(id): return [[_fill(text(id).done, id), _thanks(who)], _pay.bind(id)]
	if id:
		var k := _kept(id)
		k.said = int(k.get("said", 0)) + 1
		return [] if short or k.said % 2 == 0 else [[_fill(text(id).wait, id)], Callable()]
	var new: String = offers().get(who, "")
	return [text(new).ask.map(_fill.bind(new)), _take.bind(new, who)] if new else []

static func _thanks(who: String) -> String:
	var L: Array = Text.file("tasks").get("thanks", []).filter(func(s): return not str(s).begins_with("(") or str(s).begins_with("(%s)" % who))
	return Ch1._bare(L.pick_random()) if L else "..."

static func _take(id: String, who: String) -> void:
	Play.S.quests["task." + id] = {"s": "open", "shown": [], "day": Play.S.day.n, "who": who, "at": _from(id), "seen": 0}
	Quests.taken("task." + id)
	UI.quest(text(id).title, false)
	look()
	UI.dirty()
	Play.save()

static func _pay(id: String) -> void:
	if not ready(id): return
	var q := text(id)
	if q.kind == "bring": for p: Dictionary in parts(id): Play.spend(p.what, p.n)
	_kept(id).s = "done"
	UI.quest(q.title, true, page(id).gifts)
	_teach(TEACHES.get(id, {}))
	for it in PAYS.get(id, {}): Play.give(it, PAYS[id][it])
	Play.did("task:" + id)
	var at := _home(_kept(id).get("who", ""))
	for p: Dictionary in Village.places: if at >= 0 and int(p.i) == at and p.has("key"): Play.did("task:" + p.key)      # a service done there: Vagn at Sildevik waits for one
	UI.dirty()
	Play.save()

static func _teach(w: Dictionary) -> void:
	if w.has("dish"):
		Play.S.held["d_" + w.dish] = 1
		Play.did("learnt:dish")
		UI.fresh()
	if w.has("rune"):
		Runes.learn(w.rune)
		Snd.say("rune." + w.rune, 0.8)

## A save from when other things were asked: what is asked no more is let go.
static func take_over(F: Dictionary) -> void:
	for k: String in F.quests.keys(): if of(k) and text(of(k)).is_empty(): F.quests.erase(k)
	for id: String in F.tasks.keys(): if text(id).is_empty() or IN.has(id) and not F.quests.has("task." + id) and not IN[id].any(func(v: int) -> bool: return Folk.WHO[v].any(func(w: Array) -> bool: return w[0] == F.tasks[id])): F.tasks.erase(id)      # asked in another village now: who asks it is dealt anew
	if of(str(F.get("follow", ""))) and not F.quests.has(F.follow): F.follow = ""

## Given up: it can be asked again, and counts from nothing then.
static func give_up(key: String) -> void:
	var id := of(key)
	if state(id) != "open": return
	Play.S.quests.erase(key)
	if Play.S.get("follow", "") == key: Play.S.follow = ""
	UI.dirty()
	Play.save()

## How many of a thing he has of those somebody waits for ("7 of 20"), or "": it stands beside what he picks up (Hud._toasts).
static func asked(it: String) -> String:
	for id: String in open_ids():
		if text(id).kind == "bring": for p: Dictionary in parts(id): if p.what == it: return "%d of %d" % [mini(Play.count(it), p.n), p.n]
	return ""

## Each step of it is told in a line, as it is made; of what he is to bring only when he has it all, the rest is told as he picks it up.
static func look() -> void:
	_over_at = -1000
	for id: String in open_ids():
		var k := _kept(id)
		var n := mini(have(id), need(id))
		if n > int(k.get("seen", 0)) and (n >= need(id) or text(id).kind != "bring"):
			if text(id).has("too"): UI.note("%s: all of it is here. Go and tell %s" % [text(id).title, k.who])
			else: UI.note("%s: %d of %d" % [text(id).goal, n, need(id)] if n < need(id) else "%s: %d of %d. Go and tell %s" % [text(id).goal, n, n, k.who] if need(id) > 1 else "%s. Go and tell %s" % [text(id).goal, k.who])
		if n != int(k.get("seen", 0)): UI.dirty()
		k.seen = n

# ---- for the book ----

## As the story's quests stand in the lists.
static func entry(id: String) -> Dictionary:
	var q := text(id)
	return {"id": "task." + id, "title": q.title, "line": _fill(q.book, id), "hints": [], "more_hints": false, "chapter": int(q.chapter), "main": false, "more": "", "small": true}

static func list(s: String) -> Array: return _ids().filter(func(id): return state(id) == s).map(entry)

static func page(id: String) -> Dictionary:
	var q := text(id)
	var gifts: Array = q.get("gift", {}).get("what", []).map(func(w: String) -> Dictionary: return {"t": w})
	for it in PAYS.get(id, {}): gifts.append({"it": it, "n": PAYS[id][it]})
	var who: String = _kept(id).get("who", _deal().get(id, ""))
	return {"title": q.title, "text": _fill(q.book, id), "goals": _goals(id), "gifts": gifts, "giver": who, "place": place(who),
		"small": true, "done": state(id) == "done"}

static func _goals(id: String) -> Array:
	if not text(id).has("too"): return [{"t": text(id).goal, "have": mini(have(id), need(id)), "need": need(id)}]
	return parts(id).map(func(p: Dictionary) -> Dictionary: return {"t": p.goal, "have": p.n if state(id) == "done" else mini(Play.count(p.what), p.n), "need": p.n})

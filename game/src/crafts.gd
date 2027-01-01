class_name Crafts
extends RefCounted
## The craftsmen at his home (Robin, 2027-01-01: "Instead of professions i think we should tie it to hirdmen ... you could have a butcher that can work for you. You would bring an animal and he would work on it, and it
## would give you a lot more material than normal (but take like a whole day?)", "They would also have their own chest by their station"). A butcher, who comes the same morning as Arnor for now ("so we can try things"),
## and Arnor the smith. Each has a station, a chest beside it, work that takes about a day, and quests one at a time by which he learns more ("one quest at a time from each hirdman"). How, and all the numbers, are mine.
##
## In the save: Play.S.crafts = {who: {"work": [...], "out": {it: n}, "rest": the day his last quest was done}}, Play.S.honed = {it: 1 or 2}; the quests are in Play.S.quests as "craft.<who>.<step>".
## Words: game/text/crafts.json. The board at his station: src/ui/craft.gd. What one sees of it: src/crafts_yard.gd. What he himself does all day: src/hird_home.gd.

const WHO := ["butcher", "smith"]
const DAY := 24.0            ## hours of the game a beast takes, and a lot of hams
const NIGHT := 10.0          ## and an edge: left in the evening, there in the morning
const NEAR := 4.5            ## metres from his station to what belongs to it
const STATION := {"butcher": ["butch"], "smith": ["grindS", "anvil"]}
const HANDS := 2             ## so many orders beside the beasts at a time

## What each asks, in turn. when: what must be (a condition of Quests), else the next one that can be comes first. goals: built (a piece by his station, on his land), chest, count (Play.did, from when it was asked), bring.
const STEPS := {
	"butcher": [
		{"id": "table", "goals": [{"built": "butch"}, {"chest": true}]},
		{"id": "beasts", "goals": [{"count": "crafted:beast", "n": 3}]},
		{"id": "knives", "when": "held:flint", "goals": [{"bring": "flint", "n": 4}, {"bring": "antler", "n": 1}]},
		{"id": "smoke", "goals": [{"built": "smokeH"}]},
		{"id": "sausage", "when": "held:salt", "goals": [{"bring": "salt", "n": 3}, {"bring": "sinew", "n": 4}], "gives": {"sausage": 3}},
		{"id": "iron", "when": "held:ironBar", "goals": [{"bring": "ironKnives", "n": 1}]}],
	"smith": [
		{"id": "stone", "goals": [{"built": "grindS"}, {"chest": true}]},
		{"id": "edges", "goals": [{"count": "edge:killed", "n": 6}]},
		{"id": "forge", "when": "talk:arnor:copper", "goals": [{"built": "furnace"}, {"built": "smithHearth"}, {"built": "anvil"}]},
		{"id": "temper", "when": "held:copperBar", "goals": [{"bring": "copperBar", "n": 3}, {"bring": "charcoal", "n": 4}]},
		{"id": "knives", "when": "craft.butcher.iron", "goals": [{"bring": "ironBar", "n": 3}], "gives": {"ironKnives": 1}}]}

## What he makes of what is left with him: [after which step, what of, how long].
const ORDERS := {
	"butcher": [
		{"id": "ham", "after": "smoke", "it": "smokedHam", "n": 4, "c": {"boarMeat": 4, "salt": 1, "wood": 2}, "h": DAY},
		{"id": "sausage", "after": "sausage", "it": "sausage", "n": 4, "c": {"venison": 2, "boarMeat": 2, "salt": 1}, "h": DAY},
		{"id": "feast", "after": "iron", "it": "feastRoast", "n": 2, "c": {"boarMeat": 2, "venison": 1, "angelica": 2}, "h": DAY}],
	"smith": [{"id": "bars", "after": "forge", "it": "copperBar", "n": 4, "c": {"copperOre": 4, "charcoal": 2}, "h": DAY}]}

const ITEM := {"smokedHam": {"n": "Smoked ham", "max": 10, "model": "smokedHam"}, "sausage": {"n": "Sausage", "max": 10, "model": "sausage"}, "sausagePot": {"n": "Sausage pot", "max": 10, "model": "sausagePot"},
	"feastRoast": {"n": "Feast roast", "max": 10, "model": "feastRoast"}, "ironKnives": {"n": "Styr's iron knives", "max": 1, "model": "knifeRackIron", "keep": true}}

static func s(who: String) -> Dictionary: return Play.S.crafts.get_or_add(who, {"work": [], "out": {}, "rest": 0})
static func words(who: String) -> Dictionary: return Text.file("crafts")[who]
static func name_(who: String) -> String: return words(who).name

## Arnor is his when he has settled, the butcher when he has come.
static func lives(who: String) -> bool:
	if not Waters.at_home() or Play.S.is_empty(): return false
	return int(Ch1.c().get("arnor", 0)) >= 2 if who == "smith" else Ch1.c().has("butcher")

static func figure(who: String) -> Smith: return Main.it.smith if who == "smith" else Main.it.butcher

# ---------------------------------------------------------------- the steps

static func key(who: String, id: String) -> String: return "craft.%s.%s" % [who, id]
static func state(who: String, id: String) -> String: return Play.S.quests.get(key(who, id), {}).get("s", "")
static func done(who: String, id: String) -> bool: return state(who, id) == "done"
static func is_(quest: String) -> bool: return quest.begins_with("craft.")
static func _split(quest: String) -> Array: return [quest.get_slice(".", 1), quest.get_slice(".", 2)]

static func step(who: String, id: String) -> Dictionary:
	for q: Dictionary in STEPS[who]: if q.id == id: return q
	return {}

## What he has asked him and waits for; "" when there is nothing.
static func asked(who: String) -> String:
	for q: Dictionary in STEPS[who]: if state(who, q.id) == "open": return q.id
	return ""

## What he would ask now: one at a time, and after one is done not before the next morning.
static func next(who: String) -> String:
	if not lives(who) or asked(who): return ""
	if int(s(who).rest) >= int(Play.S.day.n): return ""
	for q: Dictionary in STEPS[who]:
		if state(who, q.id) == "" and (not q.has("when") or _is(q.when)): return q.id
	return ""

static func _is(c: String) -> bool: return Play.S.quests.has(c) if is_(c) else Quests.met(c)

## [{t, have, need} or {t, met}], as the log shows them.
static func goals(who: String, id: String) -> Array:
	var o := []
	var T: Array = words(who).steps[id].goals
	var over := done(who, id)
	for i in step(who, id).goals.size():
		var g: Dictionary = step(who, id).goals[i]
		if g.has("built"): o.append({"t": T[i], "met": over or _built(who, g.built) != null})
		elif g.has("chest"): o.append({"t": T[i], "met": over or chest(who) != ""})
		else:
			var n := int(g.n)
			var have: int = n if over else Play.count(g.bring) if g.has("bring") else int(Play.S.did.get(g.count, 0)) - int(Play.S.quests.get(key(who, id), {}).get("at", 0))
			o.append({"t": T[i], "have": mini(have, n), "need": n})
	return o

static func ready(who: String) -> bool:
	var id := asked(who)
	return id != "" and goals(who, id).all(UiLog.met)

## What stands over his head.
static func mark(who: String) -> String:
	if not lives(who): return ""
	return "?" if ready(who) else "!" if next(who) else ""

static func _take(who: String, id: String) -> void:
	var at := 0
	for g: Dictionary in step(who, id).goals: if g.has("count"): at = int(Play.S.did.get(g.count, 0))
	Play.S.quests[key(who, id)] = {"s": "open", "shown": [], "day": Play.S.day.n, "at": at}
	UI.quest(words(who).steps[id].title, false)
	UI.fresh()      # some of them let him build something
	UI.dirty()
	Play.save()

static func _end(who: String, id: String) -> void:
	if state(who, id) != "open" or not ready(who): return
	var q := step(who, id)
	for g: Dictionary in q.goals: if g.has("bring"): Play.spend(g.bring, g.n)
	Play.S.quests[key(who, id)].s = "done"
	s(who).rest = int(Play.S.day.n)
	UI.quest(words(who).steps[id].title, true, page(key(who, id)).gifts)
	for it: String in q.get("gives", {}): Play.give(it, q.gives[it])
	if id == "sausage": Play.S.held.d_sausagePot = 1
	Play.did("craft:" + who)
	CraftsYard.look()
	UI.fresh()
	UI.dirty()
	Play.save()

# ---------------------------------------------------------------- for the log, and the row of their own at the side of the screen

static func list(what: String) -> Array:
	var o := []
	for who: String in WHO: for q: Dictionary in STEPS[who]: if state(who, q.id) == what: o.append({"id": key(who, q.id), "title": words(who).steps[q.id].title, "line": words(who).steps[q.id].book, "hints": [], "more_hints": false, "chapter": 1, "main": false, "more": "", "small": true})
	return o

static func page(quest: String) -> Dictionary:
	var k := _split(quest)
	var W: Dictionary = words(k[0]).steps[k[1]]
	var gifts: Array = W.what.map(func(t: String) -> Dictionary: return {"t": t})
	for it: String in step(k[0], k[1]).get("gives", {}): gifts.append({"it": it, "n": step(k[0], k[1]).gives[it]})
	return {"title": W.title, "text": W.book, "goals": goals(k[0], k[1]), "gifts": gifts, "giver": name_(k[0]), "place": "Your home", "small": true, "done": done(k[0], k[1])}

## The quests of his own people he has at the side of the screen: one each, unless he has let go of it there.
static func tracked() -> Array:
	var o := []
	for who: String in WHO:
		var id := asked(who)
		if id and not Play.S.quests[key(who, id)].get("off", false): o.append(key(who, id))
	return o

static func track(quest: String, yes: bool) -> void:
	Play.S.quests[quest].off = not yes
	UI.dirty()

# ---------------------------------------------------------------- his station and his chest

static func _pieces(k: String) -> Array: return Play.pieces(k).filter(Ch1.mine)

## A piece that belongs to his work: by his station, or anywhere on his land for a smithy's (they stand as they stand).
static func _built(who: String, k: String) -> Variant:
	var at: Variant = station(who)
	for p: Variant in _pieces(k): if k in STATION[who] or who == "smith" or at != null and _off(p, at) < NEAR * 2.0: return p
	return null

static func _off(a: Variant, b: Variant) -> float: return Vector2(a.x - b.x, a.z - b.z).length()

## Where he works: of several the one with a chest by it, then the first.
static func station(who: String) -> Variant:
	var first: Variant = null
	for k: String in STATION[who]:
		for p: Variant in _pieces(k):
			if _chest_by(p) != null: return p
			if first == null: first = p
	return first

static func _chest_by(p: Variant) -> Variant:
	var best: Variant = null
	for b: Variant in Play.pieces("chest"): if absf(b.y - p.y) < 2.0 and _off(b, p) < NEAR and (best == null or _off(b, p) < _off(best, p)): best = b
	return best

## The chest that is his, by its name in the save; "" if he has none.
static func chest(who: String) -> String:
	var p: Variant = station(who)
	var b: Variant = _chest_by(p) if p != null else null
	return Play.chest_id(b) if b != null else ""

## Whose chest this is: what the board of it is called.
static func owner_of(id: String) -> String:
	for who: String in WHO: if lives(who) and works(who) and chest(who) == id: return name_(who)
	return ""

## He has what he needs to begin with.
static func works(who: String) -> bool: return lives(who) and done(who, STEPS[who][0].id)

# ---------------------------------------------------------------- the work

## Whether there is anything for him to do by his station: one of the home's people by his name there (src/hird_home.gd). Arnor sharpens for himself as well, once he has a stone.
static func has_work(id: String) -> bool:
	if id == "arnor": return works("smith")
	return works("butcher") and not work("butcher").is_empty()

static func clock() -> float: return int(Play.S.day.n) * 24.0 + fposmod(float(Play.S.day.t) - 6.1, 24.0)      # the day turns in the morning (Play.new_day)

static func work(who: String) -> Array: return s(who).work
static func beasts() -> Array: return work("butcher").filter(func(w: Dictionary) -> bool: return w.has("beast"))
static func orders(who: String) -> Array: return work(who).filter(func(w: Dictionary) -> bool: return not w.has("beast"))

static func holds() -> int: return 5 if _built("butcher", "hookB") != null else 2

## How many times what a table gives him he gets out of one.
static func times() -> float: return 3.0 if done("butcher", "iron") else 2.5 if done("butcher", "knives") else 2.0

static func yields(kind: String) -> Dictionary:
	var o := Butchery.gives(kind, true)
	for it: String in o: o[it] = ceili(int(o[it]) * times())
	return o

static func _rare(kind: String) -> String:
	var it := Butchery.rare(kind, true)
	return it if it or not done("butcher", "beasts") else Butchery.rare(kind, true)

## The beast on his shoulders is left with him.
static func leave_beast() -> void:
	var b: Foe = Fight.carrying()
	if b == null or beasts().size() >= holds(): return
	var kind := Butchery.kind(b)
	var mine := yields(kind)
	var more := _rare(kind)
	if more: mine[more] = int(mine.get(more, 0)) + 1
	Fight.arrows_back(b)
	Fight.hand_over()
	work("butcher").append({"beast": kind, "gives": mine, "from": clock(), "to": clock() + DAY})
	Beasts.spent(b)
	Snd.say("lay", 1.0)
	Main.it.hero.act("pickup", {"track": "shed", "dur": 0.7, "hit": 0.3, "k": 14.0})
	if Play.S.has("seen"): Play.S.seen[kind] = 1
	Play.did("butchered:" + kind)
	Play.did("crafted:beast")
	UI.note("%s has it. Ready %s" % [name_("butcher"), when(clock() + DAY)])
	_changed()

## What E does with a beast on his shoulders by his station.
static func carry(p: Vector3) -> Variant:
	if not works("butcher") or not Fight.carrying().k in Fight.LOADS: return null
	var t: Variant = station("butcher")
	if t == null or _off(t, p) > 2.8: return null
	if beasts().size() >= holds(): return {"label": "Set it down", "x": p.x, "y": p.y + 1.9, "z": p.z, "go": Fight.set_down, "soft": true, "who": Main.it.hero, "sub": "%s has his hands full" % name_("butcher")}
	var o := {"label": "Leave it with %s" % name_("butcher"), "x": t.x, "y": t.y + 1.2, "z": t.z, "go": leave_beast}
	if beasts().is_empty() and not Fight.lies_on(t): o.merge({"hold": Fight.lay.bind(t), "sub": "Held: cut it up yourself"})
	return o

## The table is taken by one of his.
static func has(t: Variant) -> bool: return works("butcher") and not beasts().is_empty() and station("butcher") != null and _off(t, station("butcher")) < 0.3

## The orders his board shows: [{id, it, n, c, h, title, t, state: "can" | "poor" | "full"}].
static func offers(who: String) -> Array:
	var o := []
	if not works(who): return o
	var full := orders(who).size() >= HANDS
	for q: Dictionary in ORDERS[who]:
		if not done(who, q.after): continue
		o.append(q.merged({"title": Play.ITEM[q.it].n, "state": "full" if full else "can" if Play.can(q.c) else "poor"}))
	if who == "smith":
		for it: String in _can_better():
			var to := honed(it) + 1
			o.append({"id": "hone." + it, "it": it, "n": 1, "hone": to, "c": _price(it, to), "h": NIGHT if to == 1 else DAY, "title": Play.ITEM[it].n, "state": "full" if full else "can" if Play.can(_price(it, to)) else "poor"})
	return o

static func order(who: String, e: Dictionary) -> bool:
	if e.state != "can" or orders(who).size() >= HANDS: return false
	Play.pay(e.c)
	if e.has("hone"):
		if Play.count(e.it) > 0: Play.spend(e.it, 1)
		else:      # off his own back
			Play.S.gear[Play.ITEM[e.it].gear] = null
			Play.wear()
	work(who).append({"it": e.it, "n": int(e.n), "hone": int(e.get("hone", 0)), "from": clock(), "to": clock() + float(e.h)})
	Snd.say("lay", 0.9)
	_changed()
	return true

static func _changed() -> void:
	CraftsYard.look()
	HirdHome._company()
	UI.dirty()
	Play.save()

## When it is ready, in words.
static func when(at: float) -> String:
	var left := at - clock()
	if left <= 0.0: return "now"
	var t := fposmod(float(Play.S.day.t) + left, 24.0)
	var part := "in the morning" if t >= 5.0 and t < 10.5 else "about noon" if t >= 10.5 and t < 14.0 else "in the afternoon" if t >= 14.0 and t < 18.0 else "in the evening" if t >= 18.0 and t < 22.5 else "in the night"
	var days := int(floor((clock() + left) / 24.0) - floor(clock() / 24.0))
	return ("tomorrow " + part.trim_prefix("in the ") if days == 1 and part.begins_with("in the ") else "tomorrow, " + part if days == 1 else part if days == 0 else "in two days").replace("tomorrow night", "tomorrow night")

static func part(w: Dictionary) -> float: return clampf((clock() - float(w.from)) / maxf(0.1, float(w.to) - float(w.from)), 0.0, 1.0)

static var _t := 0.0

static func start() -> void:
	_t = 0.0
	edges()
	CraftsYard.start()

static func tick(dt: float) -> void:
	CraftsYard.tick(dt)
	_t -= dt
	if _t > 0.0 or not Waters.at_home() or Play.S.is_empty() or Grounds.on(): return
	_t = 1.0
	_comes()
	for who: String in WHO: if lives(who): _finishes(who)

## The butcher comes with Arnor, or finds his way to a home where Arnor lives already.
static func _comes() -> void:
	if Ch1.c().has("butcher") or not Ch1.c().has("arnor") or Ch1.land() == null or Rite.quiet(): return
	Ch1.c().butcher = 1

static func _finishes(who: String) -> void:
	var W := s(who)
	var now := clock()
	var ended: Array = W.work.filter(func(w: Dictionary) -> bool: return now >= float(w.to))
	for w: Dictionary in ended:
		W.work.erase(w)
		var g: Dictionary = w.gives if w.has("beast") else {w.it: int(w.n)}
		for it: String in g: W.out[it] = int(W.out.get(it, 0)) + int(g[it])
		if int(w.get("hone", 0)) > 0:
			Play.S.honed[w.it] = int(w.hone)
			edges()
	if W.out.is_empty(): return
	var id := chest(who)
	if id == "": return
	var left := 0
	var put := 0
	for it: String in W.out.keys():
		var n := _put(Play.chest(id), it, int(W.out[it]))
		put += int(W.out[it]) - n
		left += n
		if n > 0: W.out[it] = n
		else: W.out.erase(it)
	if ended.is_empty() and put == 0: return
	_changed()
	if Vector2(Main.it.hero.p.x, Main.it.hero.p.z).distance_to(HirdHome.stone()) < 120.0:
		UI.note("%s has finished something: it lies in his chest" % name_(who) if left == 0 else "%s has more for you than his chest holds" % name_(who))

## Into a chest: with its kind first, then where there is room. Gives what found none.
static func _put(C: Array, it: String, n: int) -> int:
	var most := int(Play.ITEM[it].max)
	for pass_ in 2:
		for i in C.size():
			if n <= 0: return 0
			if pass_ == 0 and C[i] and C[i].it == it:
				var m := mini(n, most - int(C[i].n))
				if m > 0:
					C[i].n = int(C[i].n) + m
					n -= m
			elif pass_ == 1 and C[i] == null:
				C[i] = {"it": it, "n": mini(n, most)}
				n -= mini(n, most)
	return n

# ---------------------------------------------------------------- what Arnor betters: a kind of thing, once and for good. He knows how yours wants to be, so whatever you have of it is as good

const BETTER := [1.0, 1.1, 1.2]
const WEARS := ["hood", "tunic", "trousers", "shoes", "cloak", "hands"]
static var _was := {}        ## what they were before: {it: [pw or null, armour or null]}

static func honed(it: String) -> int: return int(Play.S.honed.get(it, 0))

static func metal(it: String) -> String:
	for r: Dictionary in Play.RECIPES:
		if r.it != it: continue
		return "ironBar" if r.c.has("ironBar") else "copperBar" if r.c.has("copperBar") else ""
	return "ironBar" if int(Play.ITEM[it].get("armour", 0)) >= 24 and not "Cape" in it and not it in Goods.WORN and not "Cloak" in it or float(Play.ITEM[it].get("pw", 1.0)) >= 1.85 else ""

static func _price(it: String, to: int) -> Dictionary:
	if to == 2: return {metal(it): 2, "charcoal": 2}
	return {"leather": 2, "sinew": 1} if Play.ITEM[it].has("gear") else {"leather": 1}

static func _can_better() -> Array:
	var o := []
	for it: Variant in Play.S.slots.map(func(q: Variant) -> Variant: return q.it if q else null) + WEARS.map(func(k: String) -> Variant: return Play.S.gear.get(k)):
		if it == null or it in o: continue
		var I: Dictionary = Play.ITEM[it]
		var arm: bool = I.has("hand") and I.has("pw") and not I.hand in ["torch", "rod"]
		var worn: bool = I.get("gear", "") in WEARS and I.has("armour") and done("smith", "edges")
		if not arm and not worn: continue
		if work("smith").any(func(w: Dictionary) -> bool: return w.it == it): continue      # one of the kind is enough: it is the kind that is bettered
		var h := honed(it)
		if h == 0 or h == 1 and done("smith", "temper") and metal(it): o.append(it)
	return o

## The things are as good as the save says: laid over the game's own numbers, so that whatever asks for them (a fight, a tree, a card) finds them so.
static func edges() -> void:
	for it: String in _was:
		if _was[it][0] != null: Play.ITEM[it].pw = _was[it][0]
		if _was[it][1] != null: Play.ITEM[it].armour = _was[it][1]
	_was = {}
	for it: String in Play.S.get("honed", {}).keys():
		if not Play.ITEM.has(it): continue
		var I: Dictionary = Play.ITEM[it]
		_was[it] = [I.get("pw"), I.get("armour")]
		if I.has("pw"): I.pw = float(I.pw) * BETTER[honed(it)]
		if I.has("armour"): I.armour = maxi(int(I.armour) + honed(it), roundi(int(I.armour) * BETTER[honed(it)]))

## Something has fallen to him (Fight): with one of Arnor's edges?
static func felled() -> void:
	var it: Variant = Play.in_hand()
	if it is String and honed(it) > 0: Play.did("edge:killed")

# ---------------------------------------------------------------- a word with them

## What he has to say, as Ch1.words gives it. Nothing new: [[], his board].
static func says(who: String) -> Array:
	var W := words(who)
	if who == "butcher" and int(Ch1.c().get("butcher", 0)) == 1: return [W.arrive, func() -> void:
		Ch1.c().butcher = 2
		Play.did("talk:butcher:meet")
		_take(who, "table")]
	if ready(who): return [[W.steps[asked(who)].done], _end.bind(who, asked(who))]
	var n := next(who)
	if n: return [W.steps[n].ask, _take.bind(who, n)]
	if works(who): return [[], open.bind(who)]
	return [[W.steps[asked(who)].wait if asked(who) else W.home.pick_random()], Callable()]

static func speak(who: String) -> void:
	var w := says(who)
	if w[0].is_empty(): w[1].call()
	else: Play.converse(name_(who), w[0], w[1], figure(who))

static func open(who: String) -> void:
	var W := words(who)
	UI.it.panels.craft.said = W.steps[asked(who)].wait if asked(who) else W.home.pick_random()
	UI.open("craft", who)

## How near one with a mark counts as: before all else when he turns to that one, not when he stands at the door beside him (as with the villages' people, Ch1._speaks).
static func waits(b: Smith, p: Vector3) -> float:
	return lerpf(b.d * 0.7, -1.2, smoothstep(0.70, 0.95, cos(angle_difference(Main.it.hero.yaw, atan2(b.x - p.x, b.z - p.z)))))

## E by one of them, or by the grindstone.
static func what(add: Callable, p: Vector3) -> void:
	var b: Smith = Main.it.butcher
	if b and b.d < (3.3 if Folk.had == b else 2.7) and absf(b.y - p.y) < 1.5: add.call("Talk", b.x, b.y + 2.05, b.z, waits(b, p) if mark("butcher") else b.d * 0.7, speak.bind("butcher"), {"who": b})
	for who: String in WHO:
		if not works(who): continue
		var t: Variant = station(who)
		if t == null or who == "smith" and t.k != "grindS" or _off(t, p) > 2.0: continue
		if who == "butcher" and Fight.on_table() != null: continue
		add.call("See what %s is at" % name_(who), t.x, t.y + 1.3, t.z, 0.5, open.bind(who))

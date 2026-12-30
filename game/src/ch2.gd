class_name Ch2
extends RefCounted
## Chapter 2 as it is played: who says what in the south, in the north and among his fellows, and what moves its quests on. The words are Lorne, LD's (studios/lore/chapter-2.md says
## which belong to which talk), names and callings stand in game/text/waters.json; when a thing is said, what is given and every number is mine. What has come to pass is in Play.S.c2:
## last the place he raided last, told {place: how often} what Onund has laughed at, said {name: how many of the clues}, broken the day after which the peace of the city was broken (broken()).

const CLUES := {
	"south": ["skarvik", "alderholt", "kirkholm", "havrestad", "torgnes", "vesterborg"],
	"north": ["hill", "vardey.cairn", "crawlers"]}
const EPLETON := Vector2(306, 240)         ## the middle of the apple village (tools/world/south_country.py)
const WHISPERS := {"south": ["rumour.wends", "rumour.ormr.south"], "north": ["rumour.king", "rumour.jutul"]}
const GIFT := {"apple": 8, "lodger": 24}      ## lumps of copper ore from Mosa: the second is what starts a smithy

static var _known := {}

static func c() -> Dictionary: return Play.S.get_or_add("c2", {})

static func _did(what_: String) -> bool: return Play.S.did.has(what_)

## Everybody waters.json tells of, by the name he is called by: {id, name, calling, at, ...}.
static func who(n: String) -> Dictionary:
	if _known.is_empty():
		var f := Text.file("waters")
		for k in ["people", "trolls", "fellows"]:
			for q: Dictionary in f.get(k, []):
				var o := q.duplicate()
				o.of = k
				_known[q.name] = o
	return _known.get(n, {})

static func by_id(id: String) -> Dictionary:
	who("")
	for q: Dictionary in _known.values(): if q.id == id: return q
	return {}

static func place(id: String) -> Dictionary: return Text.file("waters").places.get(id, {})

# ---------------------------------------------------------------- lines

static func _one(id: String) -> Array: return Play.line(id)

static func _said(id: String, what_: String) -> void: Play.did("talk:%s:%s" % [id, what_])

## Of the lines with a word in brackets before them, those whose words all hold: "(night) ...", "(cooper) ...".
static func fits(id: String, words: Array, slots := {}) -> Array:
	var o := []
	for s: String in Text.lines(id, slots):
		if not s.begins_with("("): o.append(s)
		elif Array(s.substr(1, s.find(")") - 1).split(" ")).all(func(w): return w in words): o.append(Ch1._bare(s))
	return o

## The next of them by turns.
static func _turn(id: String, words: Array, slots := {}) -> Array:
	var a := fits(id, words, slots)
	if a.is_empty(): return []
	var k := id + "/" + " ".join(words)
	Play.S.say[k] = (int(Play.S.say.get(k, -1)) + 1) % a.size()
	return [a[Play.S.say[k]]]

# ---------------------------------------------------------------- the raids, as far as folk talk of them

static func raids() -> Dictionary: return Play.S.get("raids", {})      ## {place: {n: how often, day}}, kept by Raid.raided
static func _n(id: String) -> int: return int(raids().get(id, {}).get("n", 0))
static func _last() -> String: return str(place(str(c().get("last", ""))).get("name", ""))

static func _unraided() -> String:
	for id: String in CLUES.south: if not raids().has(id) and id != "vesterborg": return id
	return ""

# ---------------------------------------------------------------- the south

static func _onund() -> Array:
	if broken(): return [Text.lines("line.onund.broken"), func():
		if Play.count("silver") < FINE:
			UI.note("%d silver would settle it" % FINE)
			return
		Play.spend("silver", FINE)
		c().erase("broken")
		c().struck_day = -1
		Snd.say("silver", 0.8)
		UI.note("%d silver, and the peace is whole again" % FINE)
		Play.save()]
	if not _did("talk:onund:terms"): return [Text.lines("line.onund.terms"), func():
		c().get_or_add("clues", {}).skarvik = 1      # the nearest of the small islands he speaks of: on the map, or a stranger looks for it over two kilometres of sea
		_said("onund", "terms")]
	if _did("talk:arnor:onund") and not Play.S.held.has("thorgunnaKeys"): return [Text.lines("line.onund.night"), func():
		_said("onund", "night")
		Play.give("thorgunnaKeys", 1)]
	if raids() and not _did("talk:onund:after"): return [Text.lines("line.onund.after"), func():
		c().get_or_add("told", {})[c().last] = _n(c().last)
		_said("onund", "after")]
	var told: Dictionary = c().get_or_add("told", {})
	for id: String in raids():
		if int(told.get(id, 0)) >= _n(id): continue
		var again: bool = told.has(id)
		var l := _one("line.onund.again") if again else Text.lines("line.onund.hemming-done") if id == "vesterborg" else fits("line.onund.of", [id])
		return [l if l else _one("line.onund.again"), func(): told[id] = _n(id)]
	if _did("talk:onund:after") and not _did("talk:onund:hemming") and Quests.met("hird:3") and QuestTree.may("quest.vesterborg"): return [Text.lines("line.onund.hemming"), _said.bind("onund", "hemming")]
	var next := _unraided()
	c().on = int(c().get("on", 0)) + 1
	if next and int(c().on) % 2: return [fits("line.onund.before", [next]), func(): c().get_or_add("clues", {})[next] = 1]
	return [_one("line.onund.wait" if raids().is_empty() else "line.onund.talk"), Callable()]

static func _osric() -> Array:
	if not _did("talk:osric:greet"): return [Text.lines("line.osric.greet"), _said.bind("osric", "greet")]
	if not _did("talk:osric:bell") and QuestTree.may("quest.bell"): return [Text.lines("line.osric.bell"), func():
		_said("osric", "bell")
		Play.give("bell", 1)]
	if _did("gave:bell:grima") and not _did("talk:osric:done"): return [Text.lines("line.osric.bell-done"), _said.bind("osric", "done")]
	return [_one("line.osric.talk"), Callable()]

static func _alfric() -> Array:
	if not _did("talk:alfric:ships") and not QuestTree.may("quest.alfric"): return []      # what he would ask waits its turn (quest_tree.gd), here and with the others
	if not _did("talk:alfric:ships"): return [Text.lines("line.alfric.ships"), _said.bind("alfric", "ships")]
	if not _did("talk:alfric:told"):
		return [Text.lines("line.alfric.told"), _said.bind("alfric", "told")] if _did("seen:vrakey") else [_one("line.alfric.wait"), Callable()]
	return []

static func _rane() -> Array:
	if not _did("talk:rane:yard") and QuestTree.may("quest.yard"): return [Text.lines("line.rane.yard"), _said.bind("rane", "yard")]
	if Shipyard.great() and not _did("talk:rane:launched"): return [Text.lines("line.rane.launched"), _said.bind("rane", "launched")]
	return []

# ---------------------------------------------------------------- the north

static func _grima() -> Array:
	if not _did("talk:grima:pact"): return [Text.lines("line.grima.pact"), _said.bind("grima", "pact")]
	if Play.count("bell"): return [Text.lines("line.grima.bell"), func():
		Play.spend("bell", 1)
		Play.did("gave:bell:grima")]
	if not _did("talk:mosa:need"): return [_one("line.grima.wait"), Callable()]
	if _did("killed:thurs") and not _did("talk:grima:done"): return [Text.lines("line.grima.hill-done"), _said.bind("grima", "done")]
	if _did("talk:mosa:paid") and not _did("talk:grima:hill") and not _did("killed:thurs"): return [Text.lines("line.grima.hill"), _said.bind("grima", "hill")]
	return [_one("line.grima.talk"), Callable()]

static func _mosa() -> Array:
	if not _did("talk:mosa:need"): return [Text.lines("line.mosa.need"), _said.bind("mosa", "need")]
	if not _did("gave:apple:mosa"):
		if not Play.count("apple"): return [_one("line.mosa.wait"), Callable()]
		return [Text.lines("line.mosa.apple"), func():
			Play.spend("apple", 1)
			Play.give("copperOre", GIFT.apple)
			Play.did("gave:apple:mosa")]
	if not _did("talk:mosa:lodger"): return [Text.lines("line.mosa.lodger"), _said.bind("mosa", "lodger")]
	if not _did("talk:mosa:paid"):
		if not _did("killed:brute"): return [_one("line.mosa.lodger-wait"), Callable()]
		return [Text.lines("line.mosa.paid"), func():
			Play.give("copperOre", GIFT.lodger)
			_said("mosa", "paid")]
	return [_one("line.mosa.talk"), Callable()]

# ---------------------------------------------------------------- anybody else

## What folk know, a thing each, no more than two from one of them; it puts the place on the map.
static func _clue(q: Variant) -> Array:
	var known: Dictionary = c().get_or_add("clues", {})
	var said: Dictionary = c().get_or_add("said", {})
	if int(said.get(q.n, 0)) >= 2: return []
	for id: String in CLUES.get(Waters.now, []):
		if known.has(id): continue
		if Waters.now == "south" and not _did("talk:onund:terms"): return []      # before that nobody has a reason to speak of such things
		if id == "vesterborg" and not _did("talk:onund:hemming"): continue
		if raids().has(id) or id == "hill" and _did("killed:thurs"): continue      # he has been there: nobody tells him where the spoon is hidden (Lorne, LD)
		known[id] = 1
		said[q.n] = int(said.get(q.n, 0)) + 1
		Play.did("heard:" + {"vardey.cairn": "cairn"}.get(id, id))
		return _turn("rumour." + id, [])
	return []

## The question marks on the map in the south and the north: what he has been told of and has not come to yet (Robin, 2026-11-10: a villager's clue leaves one).
static func clues() -> Array:
	var o := []
	for id: String in CLUES.get(Waters.now, []):
		if not c().get("clues", {}).has(id) or _did("seen:" + id): continue
		var at := Vector2.INF
		if Waters.it.get("raids", {}).has(id): at = RaidPlaces.middle(id)
		elif Waters.it.marks.has({"hill": "rimfonn"}.get(id, id)):
			var m: Array = Waters.it.marks[{"hill": "rimfonn"}.get(id, id)]
			at = Vector2(m[0], m[1])
		if at != Vector2.INF: o.append({"x": at.x, "z": at.y, "l": str(place(id).get("name", {"hill": "Rimfonn"}.get(id, "")))})
	# Grima sends him in to Mosa, and Mosa to where the apples are (Wayne, QA: neither was on any map)
	if Waters.now == "north" and _did("talk:grima:pact") and not _did("talk:mosa:need"): o.append({"x": Data.home().mouth.out.x, "z": Data.home().mouth.out.z, "l": "The Warm Hall"})
	if Waters.now == "south" and _did("talk:mosa:need") and not _did("gave:apple:mosa") and not Play.count("apple"): o.append({"x": EPLETON.x, "z": EPLETON.y, "l": str(place("epleton").get("name", ""))})
	return o

## In Epleton they have more than they want of them: whoever he speaks to there puts a few in his hands, one a day (Wayne, QA: Mosa's hint sent him there, and not one apple was to be had).
static func _apples() -> Array:
	if int(c().get("apples", -1)) == int(Play.S.day.n) or not Play.room("apple"): return []
	return [_turn("line.epleton.apples", []), func():
		c().apples = int(Play.S.day.n)
		Play.give("apple", 3)]

static func _folk(q: Variant) -> Array:
	var north: bool = Waters.now == "north"
	var clue := _clue(q)
	if clue: return [clue, Callable()]
	var o := ["greeting", "greeting", "roles", "roles", "roles"]
	var w := [str(who(q.n).get("calling", q.role))]
	if north:
		if _did("killed:thurs") and not _once(q.n, "hill"): return [_one("line.skuggaby.hill-dead"), _mark(q.n, "hill")]
		if _did("killed:brute") and not _once(q.n, "lodger"): return [_one("line.skuggaby.lodger-dead"), _mark(q.n, "lodger")]
		if _did("killed:crawler") and not _once(q.n, "crawler") and randf() < 0.5: return [_one("line.skuggaby.crawlers"), _mark(q.n, "crawler")]
	else:
		if Sky3.now.night > 0.7: return [_one("line.south.night"), Callable()]
		if raids() and randf() < 0.30: return [_one_of(["line.south.raids", "line.south.known"], {"place": _last()}), Callable()]
	if randf() < 0.07: return [_one((WHISPERS.north if north else WHISPERS.south).pick_random()), Callable()]
	var kind: String = o.pick_random()
	var l := _turn(("line.skuggaby." if north else "line.south.") + kind, w if kind == "roles" else [])      # greetings by turns through the whole town, or each one's first would be the same
	return [l if l else _one("line.skuggaby.greeting" if north else "line.south.greeting"), Callable()]

static func _one_of(ids: Array, slots: Dictionary) -> Array: return _turn(ids.pick_random(), [], slots)
static func _once(n: String, what_: String) -> bool: return c().get_or_add("heard_by", {}).has(n + "/" + what_)
static func _mark(n: String, what_: String) -> Callable: return func(): c().get_or_add("heard_by", {})[n + "/" + what_] = 1

# ---------------------------------------------------------------- his fellows

static func _fellow(q: Dictionary) -> Array:
	if q.id == "skuli":
		if not _did("talk:skuli:noon") and Waters.now == "north" and QuestTree.may("quest.noon"): return [Text.lines("line.skuli.noon"), _said.bind("skuli", "noon")]
		if _did("showed:skuli:noon") and randf() < 0.4: return [_one("line.skuli.after"), Callable()]
	var own := Text.lines("line.fellow." + q.id)
	var there: bool = Waters.at_home() and Ch1.mine(Main.it.hero.p)      # of the roof and who snores under it they speak only there
	return [_one("line.fellow." + q.id) if own and (not there or randf() < 0.45) else _one("line.hird.home"), Callable()]

## The sun at noon, for one who never saw it: between eleven and one, the sky clear, he beside him in the south or at home.
static func _noon() -> void:
	if not _did("talk:skuli:noon") or _did("showed:skuli:noon") or Waters.now == "north" or Play.S.aboard or Cave.inside(): return
	if absf(Play.S.day.t - 12.0) > 1.0 or Sky3.now.hid > 0.35: return
	if not _beside("skuli", 9.0): return
	var l := Text.lines("line.skuli.sun")
	aside("Skuli", l[0])
	Play.later(4.6, aside.bind("Skuli", l[1]))
	Play.did("showed:skuli:noon")

## Whether one of his fellows is near him (hird.gd).
static func _beside(id: String, r: float) -> bool: return Hird.near(id, r) if Hird.has(id) else false

# ---------------------------------------------------------------- Arnor, at his home

## The hero has something for him: the keys, copper to show, or the first thing forged.
static func arnor_waits() -> bool:
	if int(Ch1.c().get("arnor", 0)) < 2: return false
	return Play.count("thorgunnaKeys") > 0 or _did("forged") and not _did("talk:arnor:forged") or not _did("talk:arnor:copper") and (Play.S.held.has("copperOre") or Play.S.held.has("copperBar"))

static func arnor() -> Variant:
	if int(Ch1.c().get("arnor", 0)) < 2: return null
	if Play.count("thorgunnaKeys"): return [Text.lines("line.arnor.keys"), func():
		Play.spend("thorgunnaKeys", 1)
		Play.did("gave:thorgunnaKeys:arnor")]
	if _did("forged") and not _did("talk:arnor:forged"): return [Text.lines("line.arnor.copper-done"), _said.bind("arnor", "forged")]
	if (Play.S.held.has("copperOre") or Play.S.held.has("copperBar")) and not _did("talk:arnor:copper"): return [Text.lines("line.arnor.copper"), func():
		_said("arnor", "copper")
		UI.fresh()]
	if _did("talk:onund:terms") and not _did("talk:arnor:onund") and QuestTree.may("quest.keys"): return [Text.lines("line.arnor.onund"), _said.bind("arnor", "onund")]
	if _did("talk:arnor:copper") and not _did("forged") and Play.pieces("anvil").is_empty() and randf() < 0.6: return [[Text.lines("line.arnor.copper-wait")[0 if Play.pieces("furnace").is_empty() else 1]], Callable()]      # "no furnace" only while there is none
	return null

# ---------------------------------------------------------------- whoever he speaks with

## What of the story each of these has to ask first; before that they want nothing small of him.
const OWN := {"osric": "talk:osric:bell", "alfric": "talk:alfric:ships", "rane": "talk:rane:yard"}
const ITS := {"osric": "quest.bell", "alfric": "quest.alfric", "rane": "quest.yard"}
static func _has_own(id: String) -> bool: return id in OWN and not _did(OWN[id]) and QuestTree.may(ITS[id])

## What one of chapter 2's people says: [lines, what follows]; [] for somebody of home water.
static func words(q: Variant) -> Array:
	var p := who(q.n)
	if p.is_empty() and Waters.at_home(): return []
	var id: String = p.get("id", "")
	if p.get("of") == "fellows" and Hird.has(id): return _fellow(p)
	if id == "skuli" and not _did("talk:skuli:noon") and Waters.now == "north" and QuestTree.may("quest.noon"): return _fellow(p)      # what noon is like he asks of whoever comes from where there is one, before he asks to come along
	if p.get("of") == "fellows": return Hird.words(id)
	Pages.meet(id)
	# what somebody small wants: at once when it is done; else after what the story has him say, or his greeting over the counter
	var asks := Tasks.words(q.n, true)
	var first: bool = p.has("sells") or id in ["osric", "ubbe", "alfric", "rane", "oddny"]
	if asks and (Tasks.busy(q.n) or not first or _did("spoke:" + id) and not _has_own(id)): return asks
	if first: Play.did("spoke:" + id)
	match id:
		"onund": return _onund()
		"osric": return _osric()
		"grima": return _grima()
		"mosa": return _mosa()
		"grastein": return [_one("line.grastein.talk" if _did("gave:apple:mosa") else "line.grastein.hungry"), Callable()]
		"stokk", "kvist": return [_one("line.%s.talk" % id), Callable()]
		"gyda": return [_gyda(), Callable()]
		"eadgyth": return [_one("line.eadgyth.talk"), Callable()]
		"alfric", "rane":
			var o: Array = _alfric() if id == "alfric" else _rane()
			if o: return o
		"ubbe": return [Text.lines("line.gate.broken") if broken() else _turn("line.gate.city", _gate()), Callable()]
	if p.has("sells") and place(p.get("at", "")).get("in", "") == "steinborg" and broken(): return [Text.lines("line.gate.broken").slice(0, 1), Callable()]
	if p.has("sells") or id == "oddny":
		var greet := _turn("line.trade.greet", [id])
		return [greet if greet else _one("line.south.greeting"), Trade.open.bind(id)]
	var small := Tasks.words(q.n)
	if small: return small
	if p.get("at") == "epleton":
		var apples := _apples()
		if apples: return apples
	return _folk(q)

## Behind her counter: a greeting the first time each day, then what she thinks. Sven is under the table only as long as he has not gone with him.
static func _gyda() -> Array:
	var new_: bool = int(c().get("gyda", -1)) != int(Play.S.day.n)
	c().gyda = int(Play.S.day.n)
	var a := Text.lines("line.gyda.greet" if new_ else "line.gyda.talk")
	if Hird.has("sven"): a = a.filter(func(s: String) -> bool: return not "Sven" in s)
	c().gyda_n = int(c().get("gyda_n", -1)) + 1
	return [a[int(c().gyda_n) % a.size()]]

## What the man in the gate sees: a drawn blade first, then the hour, then whom he has with him.
static func _gate() -> Array:
	if Raid.blade(): return ["armed"]
	if Sky3.now.night > 0.7: return ["night"]
	return ["men"] if Hird.along().size() and randi() % 3 == 0 else ["peace"]

## A blow that found nobody and nothing, with somebody of the city or of Skuggaby within its reach: nobody is hurt by it, but they say what they think. In the city twice is a word, and the third time that day breaks its
## peace (mine): the man in the gate says so, no merchant opens to him, and Onund wants FINE silver for it. The second morning it is forgotten in any case.
const FINE := 10
static var _struck_t := -99.0
static func struck(p: Vector3, yaw: float) -> void:
	if Waters.now not in CLUES or Raid.here != "" or Play.talk != null or Time.get_ticks_msec() / 1000.0 - _struck_t < 5.0: return
	var q = Folk.near(p, yaw)
	if q == null or absf(angle_difference(yaw, atan2(q.x - p.x, q.z - p.z))) > 1.0: return
	_struck_t = Time.get_ticks_msec() / 1000.0
	var v = Village.place_at(p.x, p.z, 60)
	var city: bool = v != null and (v.get("key", "") == "steinborg" or place(v.get("key", "")).get("in", "") == "steinborg")
	var l := Text.lines("line.gate.drawn" if Waters.now == "south" else "line.skuggaby.struck")
	var k := "struck." + Waters.now
	if city and int(c().get("struck_day", -1)) != int(Play.S.day.n):
		c().struck_day = int(Play.S.day.n)
		c()[k] = 0
	var n := int(c().get(k, 0))
	c()[k] = n + 1
	if city and n >= l.size():
		if not broken():
			c().broken = int(Play.S.day.n) + 1      # the day, and never 0
			Play.save()
		l = Text.lines("line.gate.broken")
		n = 0
	aside(q.n if not q.more.has("troll") else "", l[mini(n, l.size() - 1)])

## Whether the peace of the city is broken: that day and the next.
static func broken() -> bool:
	if not c().has("broken"): return false
	if int(Play.S.day.n) + 1 - int(c().broken) >= 2: c().erase("broken")
	return c().has("broken")

## A word in passing: over the picture, gone by itself.
static func aside(n: String, t: String, long := 4.2) -> void:
	if Play.talk != null: return
	UI.speech(n, Ch1._bare(t))
	if n: Snd.say("talk", 1.0)
	Play.later(long, func(): if Play.talk == null: UI.speech(null))

# ---------------------------------------------------------------- where he comes

const THOUGHTS := {"vrakey": "line.vrakey.seen", "vardey": "line.vardey.seen", "kobbey": "line.kobbey.seen"}
static var _t := 0.0

static func tick(dt: float) -> void:
	_t -= dt
	if _t > 0.0 or Play.S.is_empty() or Main.it.hero == null: return
	_t = 0.7
	_noon()
	if Waters.at_home() and over(): _home_again()
	if Waters.at_home() or Waters.now not in CLUES: return
	var p: Vector3 = Main.it.hero.p
	if not Cave.inside():
		if Waters.now == "south" and not _did("seen:wall") and p.y > maxf(Land.height(p.x, p.z), 0.0) + 5.0 and Things.on_stone(p.x, p.z, p.y): Play.did("seen:wall")      # up on the city's wall (the gateman's small quest)
		if not Play.S.aboard and Land.coast(p.x, p.z) > 5.0:
			var l: Variant = Land.land_at(p.x, p.z)      # the island he stands on, not every one whose round reaches here: on Vrakey he read "Kaldey"
			var key := str(l.info.get("key", "")) if l else ""
			if key and not _did("landed:" + key): _come(key, "landed:")
		var v = Village.place_at(p.x, p.z, 60)
		if v and v.has("key") and not _did("seen:" + v.key): _come(v.key, "seen:")
	for key: String in Waters.it.get("marks", {}):
		var m: Array = Waters.it.marks[key]      # x, z, how near, and 1 if it lies in the cave
		if _did("seen:" + key) or Cave.inside() != (m.size() > 3 and bool(m[3])): continue
		if Vector2(p.x - m[0], p.z - m[1]).length() < m[2]: _come(key, "seen:")

## Whether everything is done that carries the chapter (quests.json, "main"): the jarl's word, the first raid, fellows, copper, the lamps in the north and the hill.
static func over() -> bool:
	if c().has("home"): return false
	return Quests.all().all(func(q: Dictionary) -> bool: return int(q.chapter) != 2 or not q.main or Quests._state(q.id) == "done")

## He is on his own land again after it all: the card, once, a little after he has come ashore. Nothing ends with it (mine).
static func _home_again() -> void:
	if Play.S.aboard or Play.talk != null or UI.is_open() or Runes.riting() or not Main.it.hero.ground or not Ch1.mine(Main.it.hero.p): return
	c().home = 1
	Play.save()
	Play.later(1.6, func() -> void: UI.ending("home"))

## He comes upon a place: its name in the map's lettering, and what he thinks.
static func _come(key: String, how: String) -> void:
	var q := place(key)
	if q and (how == "seen:" or q.get("kind") == "island") and not (_did("landed:" + key) or _did("seen:" + key)): UI.card(q.name, null)      # once: he has read it on the beach, and at what stands there he only thinks
	if THOUGHTS.has(key) and how == "seen:":
		var l := Text.lines(THOUGHTS[key])
		for i in l.size(): Play.later(1.5 + 5.6 * i, aside.bind("", l[i], 5.2))
	Play.did(how + key)
	if q and q.get("kind") in ["ward", "castle"] and not _did(how + q["in"]): Play.did(how + q["in"])      # whoever is in its streets has seen the town, by whichever way he came in
	Play.save()

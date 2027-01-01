class_name Quests
extends RefCounted
## The quests (game/text/quests.json, Lorne, LD): few and overarching, each with hints he asks for. When one opens and when it is done is said there in short
## strings ("made:bow"); studios/lore/conditions.md says what makes each true. What happened is in Play.S.did; what is, is asked now.

const WITH := ["talk", "gave", "offered", "rite", "learnt", "swapped"]     ## what is done with somebody, and gives a mark over his head
const HOME_NAMES := {"aslak": "Old Aslak", "hallveig": "Hallveig", "gamli": "Gamli", "jorunn": "Jorunn", "eadric": "Eadric", "ketil": "Ketil", "nanna": "Nanna"}
static var _names := {}
## Everybody a quest may have to do with, by the word quests.json uses: home water's, and chapter 2's out of waters.json.
static var NAMES: Dictionary:
	get:
		if _names.is_empty():
			_names = HOME_NAMES.duplicate()
			for k in ["people", "trolls", "fellows"]:
				for q: Dictionary in Text.file("waters").get(k, []): _names[q.id] = q.name
		return _names
const BEFORE_CH1 := ["talk:arnor:meet", "mended:house", "talk:arnor:mended", "killed:boar", "butchered:boar", "talk:arnor:deer", "made:bow", "made:quiver", "killed:deer",
	"gave:roastVenison:arnor", "gave:wood:arnor", "mended:boat", "talk:arnor:boat"]

static var _t := 0.0
static var _busy := false

static func all() -> Array:
	return Text.file("quests").get("quests", [])

static func _quest(id: String) -> Dictionary:
	for q in all():
		if q.id == id: return q
	return {}

# ---- what is true ----

## A condition: a string, {"all": [...]}, {"any": [...]}, or null (never).
static func met(c: Variant) -> bool:
	if c == null: return false
	if c is Dictionary:
		if c.has("all"): return c["all"].all(met)
		return c["any"].any(met)
	var p: PackedStringArray = str(c).split(":")
	match p[0]:
		"start": return true
		"held": return Play.S.held.has(p[1])
		"has": return Play.count(p[1]) >= int(p[2])
		"claimed": return Ch1.land() != null
		"home": return Ch1.home() != null
		"house": return Ch1.house(p[1])
		"stage": return Ship.stage() >= int(p[2])
		"yard": return Ship.stage() > 0 or Shipyard.first() != null
		"kinds": return Fishes.kinds() >= int(p[1])
		"hird": return Hird.all().size() >= int(p[1])
		"launched": if p.size() > 1 and p[1] == "great": return Shipyard.great()
	return Play.S.did.has(c)

## Whether what is left of a condition can be done here and now with somebody.
static func _ready(c: Variant) -> bool:
	if c == null: return false
	if c is Dictionary:
		if c.has("any"): return c["any"].any(func(q): return not met(q) and _ready(q))
		for q in c["all"]:
			if not met(q): return _ready(q)
		return false
	var p: PackedStringArray = str(c).split(":")
	if not p[0] in WITH: return false
	match p[0]:
		"gave": return Play.count(p[1]) > 0
		"offered":
			var b = Fight.carrying()
			return b != null and b.k == p[1]
		"rite": return Play.S.c1.get("blot", 0) == 2
		"learnt":
			if p[1] == "ship": return Play.S.c1.get("aslak", 0) == 3 and Play.can(Data.items().LESSONS[0].c)
			if p[1] == "sail": return Play.S.held.has("l_ship") and Ch1.sail_why() == ""
			return true
		"swapped": return Data.items().SWAPS.any(func(s): return s.it == p[1] and Play.can(s.c))
	return true

# ---- opening and ending ----

static func _state(id: String) -> String:
	return Play.S.quests[id].s if Play.S.quests.has(id) else ""

## Looked at whenever something has happened, until nothing moves: first what is done, then what opens.
static func look(quiet := false) -> void:
	if Arena.here or Grounds.on(): return      # nobody has asked him anything there, whatever goes into his bag
	if _busy or Play.S.is_empty(): return
	_busy = true
	var new_ones := []
	var again := true
	while again:
		again = false
		for q in all():
			if _state(q.id) != "open" or not met(q.done): continue
			Play.S.quests[q.id].s = "done"
			again = true
			if not quiet:
				UI.quest(q.title, true, gifts(q))
				_give(q)
		for main in [true, false]: for q in all():
			if q.main != main or _state(q.id) != "" or not QuestTree.reached(q) or not met(q.opens): continue
			var over := met(q.done)     # done before it was ever asked: passed over without a word
			Play.S.quests[q.id] = {"s": "done" if over else "open", "shown": [], "day": Play.S.day.n}
			again = true
			if over:
				if not quiet: _give(q)
				continue
			new_ones.append(q)
			if not quiet: UI.quest(q.title, false)
	for main in [false, true]: for q: Dictionary in new_ones: if q.main == main: taken(q.id)      # several at once: the story's own is in front
	QuestTree.looked()
	Tasks.look()
	Feats.look(quiet)
	_busy = false
	UI.dirty()

## What a quest gives (Robin, 2026-12-29: "there should always be some sort of reward"): [{it, n}] what comes into the bag, [{t}] what it opens or makes his. The "gift" of quests.json.
static func gifts(q: Dictionary) -> Array:
	var g: Dictionary = q.get("gift", {})
	return g.get("it", {}).keys().map(func(it): return {"it": it, "n": int(g.it[it])}) + g.get("what", []).map(func(t): return {"t": t})

static func _give(q: Dictionary) -> void:
	for g: Dictionary in gifts(q): if g.has("it"): Play.give(g.it, g.n)

## Nothing is said of quests for so long: he is only just waking.
static func wait(s: float) -> void: _t = 1.0 - s

static func tick(dt: float) -> void:
	if Arena.here or Grounds.on(): return      # nobody has asked him anything there
	_t += dt
	if _t > 1.0:
		Feats.step(_t)
		_t = 0.0
		look()

## A game begun at a later chapter: what came before is done, without the plaques.
static func skip_chapter(n: int) -> void:
	if n == 0:
		for c in BEFORE_CH1: Play.S.did[c] = 1
	look(true)

## All that belongs to the chapters before one is behind him, without a word: what those quests waited for has come to pass, and they are done.
static func behind(chapter: int) -> void:
	for q: Dictionary in all():
		if int(q.chapter) >= chapter: continue
		_passed(q.opens)
		_passed(q.done)
		Play.S.quests[q.id] = {"s": "done", "shown": [], "day": 1}
	Play.S.follow = ""
	look(true)

static func _passed(k: Variant) -> void:
	if k is Dictionary:
		for x in k.get("all", k.get("any", [])): _passed(x)
	elif k == null: return
	elif str(k).begins_with("held:"): Play.S.held[str(k).get_slice(":", 1)] = 1
	elif not str(k).get_slice(":", 0) in ["start", "has", "claimed", "home", "house", "stage", "hird", "kinds"]: Play.S.did[k] = Play.S.did.get(k, 1)

# ---- for the book and the corner of the picture ----

static func _shown(q: Dictionary) -> Dictionary:
	var s: Dictionary = Play.S.quests[q.id]
	return {"id": q.id, "title": q.title, "line": q.line, "hints": s.shown.map(func(i): return q.hints[i]), "more_hints": _next(q) >= 0, "chapter": int(q.chapter), "main": q.main, "more": q.more}

static func open_list() -> Array:
	return all().filter(func(q): return _state(q.id) == "open").map(_shown) + Tasks.list("open") + Crafts.list("open")

static func done_list() -> Array:
	return all().filter(func(q): return _state(q.id) == "done").map(_shown) + Tasks.list("done") + Crafts.list("done")

## A page of the quest log (src/ui/log.gd): {title, text, goals: [{t, have, need}], gifts: [{it, n}], giver, place, small, done}. Of the story's quests the log makes its own.
static func page(id: String) -> Dictionary: return Tasks.page(Tasks.of(id)) if Tasks.of(id) else Crafts.page(id) if Crafts.is_(id) else {}

static func give_up(id: String) -> void: Tasks.give_up(id)

## The next hint not yet shown and not behind him; -1 if there is none.
static func _next(q: Dictionary) -> int:
	var shown: Array = Play.S.quests[q.id].shown
	var past: Array = q.get("past", [])
	var last := -1
	for i in q.hints.size():
		if shown.has(i): continue
		last = i
		if i >= past.size() or not met(past[i]): return i
	return last

## One hint more, when he asks. Gives it, or "" when there are no more.
static func hint(id: String) -> String:
	var q := _quest(id)
	if q.is_empty() or _state(id) != "open": return ""
	var i := _next(q)
	if i < 0: return ""
	Play.S.quests[id].shown.append(i)
	UI.dirty()
	return q.hints[i]

# ---- tracked (Robin, 2026-12-29: "an option to track a quest ... as a text on the screens side (like in wow so you can see progress)", and that night: "The latest quest you pick up should become active") ----

const TRACK := 5             ## so many at once, as in World of Warcraft (mine)

## Those he tracks and still has to do, the newest first: they stand at the side of the screen (src/ui/tracker.gd) and on both maps, by their number in this row. The first is the one he is on.
static func tracked() -> Array:
	return Play.S.get("track", []).filter(func(id: String) -> bool: return _state(id) == "open")

## Tracked from now on, in front, or no more. Of more than five the one that has stood there longest gives way.
static func track(id: String, yes := true) -> void:
	if Crafts.is_(id): return Crafts.track(id, yes)      # they have a row of their own
	var L := tracked()
	L.erase(id)
	if yes: L.push_front(id)
	Play.S.track = L.slice(0, TRACK)
	Play.S.follow = L[0] if L else ""      # and H has a hint for it
	UI.dirty()

## A quest just taken on is the one he is on, by itself. He may let go of it, and it does not come back by itself: this is asked only as it is taken on.
static func taken(id: String) -> void:
	if _state(id) == "open": track(id)

## The one H has a hint for: what he looked up or tracked last, else the first of those he tracks, else the story's.
static func followed() -> String:
	if _state(Play.S.get("follow", "")) == "open": return Play.S.follow
	if tracked(): return tracked()[0]
	for main in [true, false]:
		for q in all():
			if _state(q.id) == "open" and q.main == main: return q.id
	var small := Tasks.open_ids()
	return "task." + small[0] if small else ""

static func follow(id: String) -> void:
	Play.S.follow = id
	UI.dirty()

## The pages of the book he has come upon: people, places, beasts.
static func pages() -> Array:
	return Pages.known()

# ---- what stands over their heads: ! something to ask, ? something to give ----

static func marks() -> Array:
	if Grounds.on() or Arena.here or Rite.quiet(): return []
	var over := {}
	var small := Tasks.marks()
	var next := QuestTree.next()
	for q in all():
		var who = q.get("mark")
		if not NAMES.has(who): continue
		if q.id == "quest.gudrun": who = Gudrun.waits_for()
		var s := _state(q.id)
		if s == "open":
			if _ready(q.done): over[who] = "?" if _spoken(who) else "!"
		elif s == "" and not over.has(who) and q in next: over[who] = "!"
	if Play.S.c1.get("blot", 0) == 3: over.hallveig = "!"
	var o := []
	var b = Fight.carrying()
	if b != null and b.k == "wolf" and Play.S.c1.get("blot", 0) == 1:      # with the wolf on his shoulders it is the altar he is sent to (Robin, 2026-12-28)
		var stone = Ch1.altar()
		if stone:
			over.erase("hallveig")
			o.append({"x": stone.x, "y": stone.y + 2.3, "z": stone.z, "w": "?", "id": "The altar"})
	if Play.S.c1.get("blot", 0) == 2 and Ch1.altar():      # the wolf lies there: what waits for him is the altar, and when the lightning has written the stone; not Hallveig
		over.erase("hallveig")
		var written: bool = Play.S.c1.get("rite") and Ch1._stone
		var at: Dictionary = Ch1._stone if written else Ch1.altar()
		o.append({"x": at.x, "y": at.y + (2.75 if written else 2.6), "z": at.z, "w": "?", "id": "The stone" if written else "The altar"})
	for who in small:
		var p = Folk.by_name(who)
		if p and UiChart.seen(p.x, p.z): o.append({"x": p.x, "y": p.y + 2.15, "z": p.z, "w": small[who], "id": who, "q": p, "small": true})
	for who in over:
		var p = Folk.by_name(NAMES[who])
		if p: o.append({"x": p.x, "y": p.y + 2.15, "z": p.z, "w": over[who], "id": NAMES[who], "q": p})
	var a = Main.it.smith
	var his := over_arnor()
	if a and his: o.append({"x": a.x, "y": a.y + 2.15, "z": a.z, "w": his, "id": "Arnor", "q": a})
	var m = Main.it.butcher
	if m and Crafts.mark("butcher"): o.append({"x": m.x, "y": m.y + 2.15, "z": m.z, "w": Crafts.mark("butcher"), "id": m.name, "q": m, "small": true})
	return o

## What stands over Arnor's head: the first chapters', what he waits for in chapter 2, or a small one of his. Then he goes before the grass at his feet when E is pressed (Wayne, QA).
static func over_arnor() -> String:
	if Play.mark(): return Play.mark()
	if Ch2.arnor_waits(): return "?"
	return Crafts.mark("smith") if Crafts.mark("smith") else Tasks.marks().get("Arnor", "")

## He has been where they live: nobody he has never heard of calls to him from another island.
static func _been(who: String) -> bool:
	var p = Folk.by_name(NAMES[who])
	return p != null and UiChart.seen(p.x, p.z)

static func _spoken(who: String) -> bool:
	return Play.S.did.keys().any(func(k): return k.begins_with("talk:" + who))

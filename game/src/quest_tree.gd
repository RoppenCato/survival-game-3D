class_name QuestTree
extends RefCounted
## In what order quests come, and how many are offered at a time (Robin, 2026-12-30: "make like a "tree" of quests that cover what we want the player to experience in each chapter ... A quest that takes them off the
## island should only really be available ones the islands quests are done for example"; 2027-01-01: "Remove limit on open quests at all. Just try to limit how many quests show up at a time").
## The tree itself is `needs` in game/text/quests.json for the story's, and WHEN in tasks.gd for the small ones; docs/state/quests.md draws it. He may have as many open as he likes. What is limited is who calls to him:
## in a village two at the most, the story's first, and whoever has given him something today that is not done yet counts as one of the two (mine: else the next one calls the moment he has said yes).

static var _next: Array = []
static var _at := -1000

static func done(id: String) -> bool: return Quests._state(id) == "done"

## What comes before it is behind him, or he is there already.
static func reached(q: Dictionary) -> bool:
	return q.needs.all(done) or q.has("there") and Quests.met(q.there)

## How many he has taken on.
static func open_count() -> int:
	var n := Tasks.open_ids().size()
	for id: String in Play.S.quests: if not id.begins_with("task.") and Play.S.quests[id].s == "open": n += 1
	return n

## Of the story's, those somebody could ask him now. Asked by whatever draws a mark, so it is kept for a moment.
static func next() -> Array:
	if Time.get_ticks_msec() - _at > 300:
		_at = Time.get_ticks_msec()
		var o := Quests.all().filter(func(q: Dictionary) -> bool: return Quests._state(q.id) == "" and Quests.NAMES.has(q.get("mark")) and reached(q) and Quests._ready(q.opens) and Quests._been(q.mark))
		_next = o.filter(func(q: Dictionary) -> bool: return q.main) + o.filter(func(q: Dictionary) -> bool: return not q.main)
	return _next

static func looked() -> void: _at = -1000

## How many call already in the village somebody lives in, by its number (Tasks._home): the story's, and what was taken on there today.
static func calls() -> Dictionary:
	var o := {}
	for q: Dictionary in next():
		var v := Tasks._home(Quests.NAMES[q.mark])
		o[v] = o.get(v, 0) + 1
	for id: String in Tasks.open_ids():
		var k := Tasks._kept(id)
		if int(k.get("day", -1)) != int(Play.S.day.n): continue
		var v := Tasks._home(k.get("who", ""))
		o[v] = o.get(v, 0) + 1
	return o

## Whether one of the story's is his already, or may be asked now: they who ask it say nothing of it before.
static func may(id: String) -> bool:
	if Quests._state(id) != "": return true
	var q := Quests._quest(id)
	return q and reached(q)

## What lies over the water is spoken of when what there was to do on this island is done.
static func out() -> bool: return done("quest.aslak.craft") and done("quest.home")

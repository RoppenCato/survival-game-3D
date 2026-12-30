class_name QuestTree
extends RefCounted
## How many quests there are for him at a time, and in what order (Robin, 2026-12-30: "Theres too many quests at once. You should have at most 3 quests available at a time ... make like a "tree" of quests that cover
## what we want the player to experience in each chapter ... A quest that takes them off the island should only really be available ones the islands quests are done for example").
## The tree itself is `needs` in game/text/quests.json for the story's, and AFTER in tasks.gd for the small ones; docs/state/quests.md draws it. Here is the count: what he has taken on and what somebody could ask
## him now are together three at the most, the story's first. What there is no room for waits, unseen, and comes when something is done.

const MOST := 3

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

## Of the story's, those somebody could ask him now, as many as there is room for. Asked by whatever draws a mark, so it is kept for a moment.
static func next() -> Array:
	if Time.get_ticks_msec() - _at > 300:
		_at = Time.get_ticks_msec()
		var o := Quests.all().filter(func(q: Dictionary) -> bool: return Quests._state(q.id) == "" and Quests.NAMES.has(q.get("mark")) and reached(q) and Quests._ready(q.opens) and Quests._been(q.mark))
		var first := o.filter(func(q: Dictionary) -> bool: return q.main) + o.filter(func(q: Dictionary) -> bool: return not q.main)
		_next = first.slice(0, maxi(0, MOST - open_count()))
	return _next

static func looked() -> void: _at = -1000

## So many small ones may be asked beside them.
static func room() -> int: return maxi(0, MOST - open_count() - next().size())

## Whether one of the story's is his already, or may be asked now: they who ask it say nothing of it before.
static func may(id: String) -> bool:
	if Quests._state(id) != "": return true
	var q := Quests._quest(id)
	return q and reached(q) and open_count() < MOST

## What lies over the water is spoken of when what there was to do on this island is done.
static func out() -> bool: return done("quest.aslak.craft") and done("quest.home")

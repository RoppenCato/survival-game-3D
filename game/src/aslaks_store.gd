class_name AslaksStore
extends RefCounted
## Old Aslak's store (Robin, 2026-12-30: "its better that guy lives around a house that is obvious "Ship builder person" and that his store then opens like a proper store interface when you talk to him (after you
## have finished the quest)"): what he teaches, and what he trades of what ships are made of. It is his from when he has the news of his brother. The board is src/ui/store.gd, his yard aslaks_yard.gd.
## He takes things for things, as all do in home water, and silver too once there is any; what, how much and how often is mine (the worth of things as in trade.gd). His goods are counted by the day.
## Everything the first ship is made of is here for what the big island gives (Robin, 2026-12-30: "It should be about gathering material on the bigger island to make the parts needed (or buy from Aslok). Wolf
## pelt for those wooden beams are good. Maybe you would need 3 wolf pelt total"), and what she can be made finer with is sold a thing at a time, dear (Keels.EXTRA).

const WARES := [
	{"id": "timber", "it": "timber", "n": 3, "c": {"wolfPelt": 1}, "day": 9, "t": "Old pine, split and dried. It bends before it breaks."},
	{"id": "sailcloth", "it": "sailcloth", "n": 1, "c": {"leather": 4}, "day": 4, "t": "Good flax, greased against the wet. White, till the weather has it."},
	{"id": "rope", "it": "rope", "n": 1, "c": {"leather": 2}, "day": 6, "t": "Laid by hand, of an evening. It's longer than it looks."},
	{"id": "tar", "it": "tar", "n": 2, "c": {"sinew": 2, "wood": 4}, "day": 4, "t": "Pine tar. It keeps the sea on the outside."}]

static func is_open() -> bool: return Ch1.c().get("aslak", 0) >= 3

static func open(said := "") -> void:
	UI.it.panels.store.said = said
	UI.open("store")

## The upper shelf: his craft, and once he has that what he can buy for his ships, until it is his. As the board shows it: [{id, n, t, c, pic or look, state: "can" | "poor", q}].
static func lessons() -> Array:
	var L: Array = [Data.items().LESSONS[0]] if not Play.S.held.has("l_ship") else Keels.EXTRA.filter(func(x: Dictionary) -> bool: return not _has(x) and _now(x.when))
	return L.map(func(q: Dictionary) -> Dictionary: return {"id": q.id, "n": q.n, "t": q.t, "c": q.c, "pic": q.get("pic", q.id), "look": q if q.has("gives") else {}, "why": "", "state": "can" if Play.can(q.c) else "poor", "q": q})

static func _now(when: String) -> bool:
	return when == "craft" or when == "sailed" and Quests.met("sailed") or when == "great" and Shipyard.great()

## Bought, or learnt with a lesson of before (Keels.ONCE).
static func _has(x: Dictionary) -> bool:
	return x.gives.keys().all(func(row: String) -> bool: return (x.gives[row] if x.gives[row] is Array else [x.gives[row]]).all(func(k: String) -> bool: return Keels.may(row, k)))

static func wares() -> Array:
	return WARES.map(func(w: Dictionary) -> Dictionary:
		var left_ := left(w)
		return {"id": w.id, "it": w.it, "n": Play.ITEM[w.it].n, "t": w.t, "c": w.c, "lot": w.n, "left": left_, "why": "" if left_ > 0 else "More in the morning", "state": "waits" if left_ <= 0 else "can" if Play.can(w.c) else "poor", "w": w})

static func left(w: Dictionary) -> int:
	var k: Dictionary = Ch1.c().get("store", {})
	return int(w.day) - (int(k.get(w.id, 0)) if int(k.get("day", -1)) == int(Play.S.day.n) else 0)

## Learnt or traded; gives what he says to it, or "" when it could not be.
static func take(e: Dictionary) -> String:
	if e.state != "can": return ""
	if e.has("q"): return Ch1._learn(e.q)
	var w: Dictionary = e.w
	if not Play.room(w.it, w.n): return ""
	Play.pay(w.c)
	Play.give(w.it, w.n)
	var k: Dictionary = Ch1.c().get_or_add("store", {})
	if int(k.get("day", -1)) != int(Play.S.day.n):
		k.clear()
		k.day = int(Play.S.day.n)
	k[w.id] = int(k.get(w.id, 0)) + int(w.n)
	Snd.say("lay", 0.7)
	Play.did("swapped:" + w.it)
	Play.save()
	return Play.line("line.aslak.trade")[0]

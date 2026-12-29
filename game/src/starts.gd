class_name Starts
extends RefCounted
## Games begun further on (Robin, 2026-11-14: a start from each chapter on the start screen). Chapter 1's own is still Play.chapter_one; what he has by then is mine.

## Chapter 2 from its start: home water is behind him, his home stands on the big island, and the karve lies off its shore, ready to sail south or north.
static func chapter_two() -> void:
	Play.chapter_one()
	var S := Play.S
	S.slots.fill(null)
	var bag := [["flintSword", 1], ["flintAxe", 1], ["flintPick", 1], ["elmBow", 1], ["torch", 2], ["roastVenison", 10], ["healingDrink", 3], ["berries", 12], ["wood", 40], ["stone", 30], ["fiber", 20],
		["leather", 10], ["salt", 6], ["rope", 4], ["timber", 4]]
	var i := 0
	for q: Array in bag:
		if not Play.ITEM.has(q[0]): continue
		S.slots[i] = {"it": q[0], "n": mini(q[1], int(Play.ITEM[q[0]].max))}
		i += 1
	S.hand = 0
	S.gear = {"quiver": "quiver", "shield": "shield", "tunic": "wolfTunic", "trousers": "trousers", "shoes": "shoes", "hood": "wolfHood", "cloak": "wolfCloak"}
	for g: String in S.gear.keys(): if not Play.ITEM.has(S.gear[g]): S.gear.erase(g)
	S.flints = 40
	S.day = {"n": 14, "t": 8.0}
	S.q = "done"
	S.c1.merge({"sailed": 1, "blot": 4}, true)
	S.c1.ship = {"n": 3}
	for k: String in Play.ITEM: if Play.count(k) or S.gear.values().has(k): S.held[k] = maxi(1, S.held.get(k, 0))
	for k: String in ["l_ship", "l_sail"]: S.held[k] = 1
	S.did["sailed"] = 1

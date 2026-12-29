class_name Starts
extends RefCounted
## Games begun further on (Robin, 2026-11-14: a start from each chapter on the start screen). Chapter 1's own is still Play.chapter_one; what he has by then is mine.

## His home on the big island, by its south bay: far from every village, on level ground, with deep water before it.
const HOME := Vector2(564.0, 243.0)
const BAG := [["flintSpear", 1], ["flintAxe", 1], ["flintPick", 1], ["elmBow", 1], ["cudgel", 1], ["torch", 2], ["roastVenison", 10], ["venisonBerries", 4], ["healingDrink", 3], ["rope", 4], ["timber", 4], ["wood", 40]]
const CHEST := [["wood", 60], ["stone", 60], ["fiber", 40], ["leather", 14], ["sinew", 8], ["salt", 8], ["wolfPelt", 6], ["flint", 20], ["sailcloth", 3], ["elmWood", 12], ["antler", 4], ["healingDrink", 2]]
const GEAR := {"quiver": "quiver", "shield": "shield", "tunic": "wolfTunic", "trousers": "trousers", "shoes": "shoes", "hood": "wolfHood", "cloak": "wolfCloak"}
const KNOWN := ["wood", "stone", "fiber", "leather", "sinew", "antler", "berries", "boarMeat", "venison", "roastBoar", "roastVenison", "stoneAxe", "stonePick", "woodSword", "bow", "arrow", "flint", "flax",
	"elmWood", "timber", "rope", "salt", "sailcloth", "wolfPelt", "wolfBlood", "loomParts", "adze", "mushroom", "angelica", "roseroot", "fish", "healingDrink", "cudgel", "rod", "flintArrow", "throwAxe"]
const DONE := ["claimed", "learnt:ship", "learnt:sail", "made:elmBow", "made:slip", "gave:adze:aslak", "talk:aslak:brother", "talk:aslak:sail-open", "talk:hallveig:blot", "talk:hallveig:altar", "offered:wolf", "rite",
	"talk:jorunn:greet", "swapped:salt", "talk:gamli:meet", "made:rod", "talk:gamli:lesson", "stage:karve:3", "sailed", "seen:brynjasmark"]

## Chapter 2 from its start: home water is behind him, his home stands on the big island, and the karve lies in the bay before it, ready to sail south or north. It is the spring after.
static func chapter_two() -> void:
	Play.chapter_one()
	var S := Play.S
	S.slots.fill(null)
	_fill(S.slots, BAG)
	S.hand = 0
	S.gear = GEAR.duplicate()
	S.flints = 40
	S.day = {"n": 26, "t": 8.0}
	S.season = "spring"
	S.turned = 24
	S.q = "done"
	S.c1.merge({"sailed": 1, "blot": 4, "aslak": 3}, true)
	S.runes = {"ar": 1}
	for id: String in ["bloodlust", "catFoot"]:      # his own altar has been used twice since the village's blót
		if not Runes.DEF.has(id): continue
		S.lib[id] = 1
		S.bound[Runes.DEF[id].slot] = id
	for k: String in KNOWN + BAG.map(func(q): return q[0]) + GEAR.values() + ["l_ship", "l_sail"] + Ch1.DISHES.map(func(d): return "d_" + d): S.held[k] = maxi(1, S.held.get(k, 0))
	for k: String in DONE: S.did[k] = 1
	_home(S)
	for q: Dictionary in Quests.all():      # what chapter 1 asked of him; what he passed by there he may still find
		if q.chapter < 2 and (q.main or q.id in ["quest.elm-bow", "quest.saltvik", "quest.aslak.brother"]): S.quests[q.id] = {"s": "done", "shown": [], "day": 20}
	Quests.look(true)

static func _fill(slots: Array, L: Array) -> void:
	for i in L.size():
		if Play.ITEM.has(L[i][0]): slots[i] = {"it": L[i][0], "n": mini(L[i][1], int(Play.ITEM[L[i][0]].max))}

## A house of two rooms' width with a bed, a chest and a bench in it, a fire before its door, the claim stone, the altar behind, and a fence towards the wood.
static func _home(S: Dictionary) -> void:
	var X := HOME.x
	var Z := HOME.y
	var y := -9.0
	for i in range(-3, 4):
		for j in range(-4, 5): y = maxf(y, Land.height(X + i, Z + j))
	y += 0.16
	const W := 2.8
	const H := PI / 2
	var L := []
	var put := func(k: String, x: float, h: float, z: float, a := 0.0) -> void: L.append([k, X + x, y + h, Z + z, a, 0])
	var ground := func(k: String, x: float, z: float, a := 0.0) -> void: L.append([k, X + x, Land.height(X + x, Z + z), Z + z, a, 0])
	for x: int in [-1, 1]: for z: int in [-2, 0, 2]: put.call("floor", x, 0, z)
	put.call("door", -1, 0, 3)
	put.call("window", 1, 0, 3)
	put.call("daub", -1, 0, -3)
	put.call("daub", 1, 0, -3)
	for s: int in [-1, 1]: for z: int in [-2, 0, 2]: put.call("window" if z == 0 and s == 1 else "daub", 2 * s, 0, z, H)
	for z: int in [-3, 3]:
		put.call("gable", 1, W, z, 0)
		put.call("gable", -1, W, z, PI)
	put.call("post", 0, 0, -1)
	put.call("postS", 0, W, -1)
	for z: int in [-2, 0, 2]: put.call("beam", 0, W + 2, z, H)
	for z: int in [-2, 0, 2]:
		put.call("roof", 1, W, z, H)
		put.call("roof", -1, W, z, -H)
	put.call("bed", 1.3, 0, -1.9)
	put.call("chest", -1.4, 0, -2.4)
	put.call("bench", 1.25, 0, 1.7, -H)
	ground.call("hearth", 1.6, 7.4)
	ground.call("seat", 3.4, 7.2, H)
	ground.call("table", -4.6, 6.2, 0.3)
	ground.call("claim3", -5.4, 10.4, 0.25)
	ground.call("altarO", 7.4, 3.6, -0.35)
	for i in 5: ground.call("fence", -4.0 + i * 2.0, -6.6 - 0.12 * absf(i - 2.0))
	S.built += L.filter(func(q: Array) -> bool: return Build.KIND.has(q[0]))
	for g: Dictionary in Things.grow:      # the wood is cleared where he lives
		if Vector2(g.x - X, g.z - Z).length() < 12.0 and g.k != "crag": S.gone[g.id] = S.day.n
	var chest := []
	chest.resize(12)
	_fill(chest, CHEST)
	S.chest[Play.chest_id({"x": X - 1.4, "z": Z - 2.4})] = chest
	S.bed = {"x": X + 1.3, "y": y, "z": Z - 1.9}
	S.p = [X - 1.0, Land.height(X - 1.0, Z + 5.4), Z + 5.4, 0.3]
	S.boat = null
	var way := Vector2(-0.97, 0.26)
	var r := 10.0
	while r < 90.0 and Land.height(X + way.x * r, Z + way.y * r) > -2.2: r += 1.0
	S.c1.ship = {"n": 3, "x": X + way.x * (r + 2.0), "z": Z + way.y * (r + 2.0), "yaw": atan2(way.x, way.y)}

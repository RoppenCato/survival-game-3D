class_name Starts
extends RefCounted
## Games begun further on (Robin, 2026-11-14: a start from each chapter on the start screen). Chapter 1's own is still Play.chapter_one; what he has by then is mine.

static var HOME: Vector2:                    ## by the big island's shore: far from every village, on level ground, a beach and deep water before it (looked for by numbers)
	get: return Spots.at("second")
const BAG := [["flintSpear", 1], ["flintAxe", 1], ["flintPick", 1], ["elmBow", 1], ["cudgel", 1], ["torch", 2], ["roastVenison", 6], ["boarStew", 4], ["angelicaBroth", 6], ["healingDrink", 3], ["rope", 4], ["timber", 4], ["wood", 40]]
const CHEST := [["wood", 60], ["stone", 60], ["fiber", 40], ["leather", 14], ["sinew", 8], ["salt", 8], ["wolfPelt", 6], ["flint", 20], ["sailcloth", 3], ["elmWood", 12], ["antler", 4], ["healingDrink", 2]]
const GEAR := {"quiver": "quiver", "shield": "shield", "tunic": "wolfTunic", "trousers": "trousers", "shoes": "shoes", "hood": "wolfHood", "cloak": "wolfCloak"}
const RUNES := ["height", "seal", "cleanCut", "ar"]      ## his own altar has been used three times since the village's blót; the first three are active
const KNOWN := ["wood", "stone", "fiber", "leather", "sinew", "antler", "berries", "boarMeat", "venison", "roastBoar", "roastVenison", "berryDrink", "stoneAxe", "stonePick", "woodSword", "bow", "arrow", "flint", "flax",
	"elmWood", "timber", "rope", "salt", "sailcloth", "wolfPelt", "wolfBlood", "loomParts", "mushroom", "angelica", "roseroot", "fish", "healingDrink", "cudgel", "rod", "flintArrow", "throwAxe", "l_ship", "l_sail", "stoneTold"]

## Chapter 2 from its start: home water is behind him, his home stands on the big island, and his faering lies off its shore, ready to sail south or north. It is the spring after.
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
	S.c1.merge({"sailed": 1, "blot": 4, "aslak": 3, "arnor": 3, "arnor_loom": 1, "arnor_altar": 1, "loom": 1, "autumn": 1}, true)
	var r := Fleet.add("faering")
	r.merge({"first": true, "laid": Keels.DONE}, true)
	S.fleet.at = r.id
	S.c1.ship = {"n": 3, "id": r.id}
	S.runes = {}
	S.rune_on = []
	for id: String in RUNES: Runes.learn(id)
	for k: String in KNOWN + BAG.map(func(q): return q[0]) + GEAR.values() + ["d_boarStew", "d_angelicaBroth", "d_venisonBerries", "d_smokedFish", "l_fish", "l_soup"]: S.held[k] = maxi(1, S.held.get(k, 0))
	S.seen.steading = 1
	S.seen.builds = 1
	for k: String in ["sailed", "claimed", "talk:arnor:steading", "launched", "launched:faering"]: S.did[k] = 1
	Quests.behind(2)

## The first of a list that there are, into the bag or a chest.
static func _fill(slots: Array, L: Array) -> void:
	for i in L.size():
		if Play.ITEM.has(L[i][0]): slots[i] = {"it": L[i][0], "n": mini(L[i][1], int(Play.ITEM[L[i][0]].max))}

const W := 2.8
const H := PI / 2

## His home by then: a claim stone, a house with a bed and a chest of goods, a fire, a workbench, a loom and his altar on open ground by the big island's shore, room for a yard on the beach before it,
## Arnor by the bench and the faering afloat. Laid when the world stands, by the rules he builds by himself (Build.place).
static func home() -> void:
	if Ship.at() == null: Ship.it._afloat()
	var X := HOME.x
	var Z := HOME.y
	for g: Dictionary in Things.grow:      # the wood is cleared where he lives
		if Vector2(g.x - X, g.z - Z).length() < 12.5 and g.k != "crag" and not g.off: Gather.gone(g)
	for q: Array in _pieces(X, Z):
		if Build.place(q[0], q[1], q[2], q[3], q[4]) == null: push_warning("the home at chapter 2: no room for %s at %.1f %.1f %.1f, the ground %.2f" % [q[0], q[1], q[2], q[3], Land.height(q[1], q[3])])
	for p in Build.parts: p.pop = 1.0
	for b in Play.pieces("chest"): _fill(Play.chest(Play.chest_id(b)), CHEST)
	Play.S.bed = {"x": X + 1.3, "y": _floor(X, Z), "z": Z - 1.9}
	Play.S.c1.arnor_at = [X - 5.2, Z + 3.0]
	Play.place_arnor(true)
	var out := Vector2(0, 1)      # the nearest water she can lie in, off the beach before the house
	var near := 90
	for i in 24:
		var o := Vector2.from_angle(i * TAU / 24.0)
		for r in range(16, near):
			if Land.height(X + o.x * r, Z + 6.0 + o.y * r) < -1.7 and o.y > -0.2:
				near = r
				out = o
				break
	Ship.put(X + out.x * (near + 3), Z + 6.0 + out.y * (near + 3), atan2(out.x, out.y) + PI / 2.0)
	Main.it.hero.p = Vector3(X - 1.4, Land.height(X - 1.4, Z + 5.6), Z + 5.6)
	Main.it.hero.drawn = Main.it.hero.p.y
	Main.it.hero.yaw = atan2(out.x, out.y)
	Main.it.view.yaw = Main.it.hero.yaw
	Play.S.seen.woke = 1
	UiChart.see_all()      # he has lived here a year: all of home water is on his map

static func _floor(X: float, Z: float) -> float:
	var y := -9.0
	for i in range(-3, 4):
		for j in range(-4, 5): y = maxf(y, Land.height(X + i, Z + j))
	return y + 0.16

## [piece, x, y, z, turn], in the order they can stand.
static func _pieces(X: float, Z: float) -> Array:
	var y := _floor(X, Z)
	var L := []
	var P := func(k: String, x: float, h: float, z: float, a := 0.0): L.append([k, X + x, y + h, Z + z, a])
	var on := func(k: String, x: float, z: float, a := 0.0): L.append([k, X + x, Land.height(X + x, Z + z), Z + z, a])
	for x in [-1, 1]:
		for z in [-2, 0, 2]: P.call("floorP", x, 0, z)
	P.call("floorP", -1, -0.34, 4.05)      # a doorstep
	P.call("door", -1, 0, 3)
	P.call("window", 1, 0, 3)
	for x in [-1, 1]: P.call("daub", x, 0, -3)
	for s in [-1, 1]:
		for z in [-2, 0, 2]: P.call("window" if z == 0 and s == 1 else "daub", 2 * s, 0, z, H)
	for z in [-3, 3]:
		P.call("gable", 1, W, z, 0)
		P.call("gable", -1, W, z, PI)
	P.call("post", 0, 0, -1)
	P.call("postS", 0, W, -1)
	for z in [-2, 0, 2]: P.call("beam", 0, W + 2, z, H)
	for z in [-2, 0, 2]:
		P.call("roof", 1, W, z, H)
		P.call("roof", -1, W, z, -H)
		P.call("ridge", 0, W + 2, z, H)
	P.call("bed", 1.3, 0, -1.9, 0)
	P.call("table", 1.1, 0, 1.6, H)
	P.call("chest", -1.4, 0, -2.4, 0)
	on.call("hearth", 3.6, 6.2)
	on.call("bench", -5.2, 4.6, PI)
	on.call("loom", 5.4, -1.0, -H)
	on.call("claim3", -4.0, 9.0)
	on.call("altarO", 8.6, 2.8, -0.35)      # near enough to the fire (Runes.FIRE)
	on.call("seat", 5.4, 6.4, H)
	for i in 5: on.call("fence", -4.0 + i * 2.0, -6.6 - 0.12 * absf(i - 2.0))
	return L

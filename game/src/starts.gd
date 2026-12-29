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
	Quests.behind(2)
	S.seen.steading = 1
	S.did["talk:arnor:steading"] = 1
	S.held.wolfBlood = 1
	S.held.stoneTold = 1
	S.c1.merge({"arnor": 3, "arnor_loom": 1, "arnor_altar": 1, "loom": 1, "autumn": 1}, true)

const W := 2.8
const H := PI / 2

## His home by then: a claim stone, a house with a bed and a hearth, a workbench, a loom and an altar on open ground by the big island's shore, room for a yard on the beach before it, Arnor by the bench and
## the karve afloat. Laid when the world stands, by the rules he builds by himself (Build.place).
static func home() -> void:
	if Ship.at() == null: Ship.it._afloat()
	var g := _ground()
	var X := g.x
	var Z := g.y
	for q: Array in _pieces(X, Z):
		if Build.place(q[0], q[1], q[2], q[3], q[4]) == null: push_warning("the home at chapter 2: no room for %s at %.1f %.1f %.1f, the ground %.2f" % [q[0], q[1], q[2], q[3], Land.height(q[1], q[3])])
	for p in Build.parts: p.pop = 1.0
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
	Main.it.hero.p = Vector3(X - 0.6, Land.height(X - 0.6, Z + 8.0), Z + 8.0)
	Main.it.hero.drawn = Main.it.hero.p.y
	Main.it.hero.yaw = atan2(out.x, out.y)
	Main.it.view.yaw = Main.it.hero.yaw
	Play.S.seen.woke = 1

static func _floor(X: float, Z: float) -> float:
	var y := -9.0
	for i in range(-3, 4):
		for j in range(-4, 5): y = maxf(y, Land.height(X + i, Z + j))
	return y + 0.16

## Level ground near a shore of the big island, open and nobody's, the first there is.
static func _ground() -> Vector2:
	var best := Vector2(330, 150)
	var low := INF
	for r in range(70, 260, 5):
		for i in 40:
			var x := 378.0 + sin(i * 0.157) * r
			var z := 107.0 + cos(i * 0.157) * r
			var c := Land.coast(x, z)
			if c < 17.0 or c > 26.0 or Ch1.refuse({"k": "claim", "x": x, "y": Land.height(x, z), "z": z, "a": 0.0}): continue
			var a := INF
			var b := -INF
			var bad := 0.0
			for u in range(-8, 9, 2):
				for v in range(-6, 11, 2):
					var y := Land.height(x + u, z + v)
					a = minf(a, y)
					b = maxf(b, y)
					if not Main.it.clear(x + u, z + v): bad += 0.35
			if b - a + bad < low:
				low = b - a + bad
				best = Vector2(x, z)
		if low < 1.0: break
	return best

## [piece, x, y, z, turn], in the order they can stand.
static func _pieces(X: float, Z: float) -> Array:
	var y := _floor(X, Z)
	var L := []
	var P := func(k: String, x: float, h: float, z: float, a := 0.0): L.append([k, X + x, y + h, Z + z, a])
	var on := func(k: String, x: float, z: float, a := 0.0): L.append([k, X + x, Land.height(X + x, Z + z), Z + z, a])
	for x in [-1, 1]:
		for z in [-2, 0, 2]: P.call("floorP", x, 0, z)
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
	on.call("altarO", -8.0, -3.0)
	return L

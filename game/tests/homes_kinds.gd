extends "res://tests/homes_inside.gd"
## The houses there are, by kind: each a way of putting masses together, with what the seed, the craft and the rank decide of it.

## The colours over the parts of a house (as it is made, 1, 1, 1, is the player's own: shades.gd). Thatch: one roof in three new and golden, the rest weathered to a warm brown grey, with moss along the ridge (Angus, GD, after Ross' references: at Hedeby no roof is gold).
var THATCH := {"new": [1.0, 1.0, 0.96], "old": over("b1916a", "straw"), "grey": over("988b77", "straw"), "brown": over("87705a", "straw")}
const MOSS := {"new": 0.05, "old": 0.29, "grey": 0.30, "brown": 0.38, "turf": 0.0}      ## how much of it may grow, away from the ridge
const CLAY := {"cream": [1.10, 1.00, 0.86], "ochre": [1.12, 0.86, 0.52], "white": [1.16, 1.12, 1.10]}
const SOD := [1.0, 1.0, 1.0]
var WOOD := {"brown": [1.0, 1.0, 1.0], "pale": over("a08560"), "grey": over("8f8471"), "tar": over("4f3d31"), "red": [1.02, 0.50, 0.40]}      ## grey: weathered, warm; pale: new boards; tar: tarred

## A door's leaf: red on some of the houses people live in, plain wood on the others and on all that is only used.
var DOOR := {"red": [1.0, 1.0, 1.0], "oak": over("7d5b3d", "door"), "tar": over("47362b", "door"), "grey": over("877868", "door"), "ochre": over("a0733c", "door")}
const DOORS := {"long1": "red", "long2": "red", "long3": "tar", "long4": "ochre", "house1": "oak", "house2": "red", "veranda1": "red", "veranda2": "oak", "veranda3": "ochre", "loft1": "red", "cross1": "tar", "turf1": "grey", "hall1": "red", "inn1": "red",
	"store1": "grey", "store2": "oak", "store3": "oak", "store4": "tar", "store5": "grey", "store6": "oak", "byre1": "oak", "byre2": "grey", "smithy1": "tar", "boathouse1": "grey", "lean1": "oak",
	"farm1": "red", "farm2": "tar", "farm3": "ochre", "broad1": "red", "broad2": "grey", "broad3": "oak", "gable1": "ochre", "gable2": "oak", "gable3": "red", "gable4": "tar", "cot1": "grey", "cot2": "oak", "cot3": "oak", "hut1": "grey", "fish1": "oak", "fish2": "tar"}

## What has to lie over the planks of the player's own (shades.gd) for them to be of this shade: when those change, this one stays.
static func over(shade: String, of := "plank") -> Array:
	var a := Color(Shades.IS[of])
	var b := Color(shade)
	return [pow(b.r / a.r, 2.2), pow(b.g / a.g, 2.2), pow(b.b / a.b, 2.2)]

func colours(thatch: String, wall: Array, gable: Array, o := {}) -> void:
	paint = {"roof": THATCH.get(thatch, SOD), "turf": SOD, "wall": wall, "gable": gable}
	moss = MOSS[thatch]
	paint.merge(o, true)

func porch(m: Mass, x0: int, z1: int, o := {}) -> Mass:
	var g := mass(x0, x0 + 4, (m.z0 + m.z1) / 2, z1, "z", "in", "gable")
	return g

## What stands between a porch and the house: the wall it hides, and boards up to its own roof.
func behind(x0: int, z: int, k: String, other: Dictionary, v: Dictionary) -> void:
	for x: int in [x0 + 1, x0 + 3]:
		var is_: String = other.get(Vector2i(x, z), k)
		if is_: piece(is_, x, base, z, 0.0, v.get(is_, -1), "door" if is_ == "door" else "wall", {"edge": Vector2i(x, z), "storey": 0, "open": is_ == "door"})
		piece("beam", x, base + W, z, 0.0, -1, "timber")
		piece("gable", x, base + W, z, PI if x < x0 + 2 else 0.0, -1, "gable")

func make(k: String, c: String, r: int, seed_: int, o := {}) -> bool:
	kind = k
	craft = c
	rank = r
	no = seed_
	rnd.seed = hash("%s %s %d" % [k, c, seed_])
	if not has_method("_" + k): return false
	call("_" + k, o)
	_past_a_hip()
	if not paint.has("leaf"): paint["leaf"] = DOOR[DOORS.get(k, "oak")]
	if sleep: dwelling(sleep, hearths)
	return true

## What kind of house it is for the game, and whose craft (village.gd, folk.gd).
func id_of() -> String: return {"long": "longhouse", "hall": "longhouse", "inn": "longhouse", "loft": "house", "veranda": "house", "turf": "house", "cross": "house", "farm": "longhouse", "broad": "house", "gable": "house", "cot": "house", "hut": "house", "fish": "house"}.get(kind.rstrip("0123456789"), kind.rstrip("0123456789"))
func craft_of() -> String: return craft

var sleep := 0
var hearths := []

func _long1(_o: Dictionary) -> void:
	proud = [-9.0, 0.0, 4.5]
	w = 18
	d = 8
	var m := mass(-9, 7, -3, 3)
	var g := mass(3, 7, 1, 5, "z", "in", "gable")
	var v := {"daub": 1, "wall": 0, "window": 0, "door": 0, "gable": 0, "logs": 0}
	var walls := {Vector2i(4, 5): "", Vector2i(6, 5): "", Vector2i(3, 4): "", Vector2i(7, 4): "", Vector2i(-9, 0): "window"}
	var south_ := [-8, -6, -4, -2, 0, 2].map(func(x: int) -> Vector2i: return Vector2i(x, 3))
	var north := [-8, -6, -4, -2, 0, 2, 4, 6].map(func(x: int) -> Vector2i: return Vector2i(x, -3))
	for s: Vector2i in south_ + north: walls[s] = ""
	block([m, g], {"walls": walls, "wall": "daub", "gable": "wall", "v": v})
	behind(3, 3, "daub", {Vector2i(4, 3): "door"}, v)
	aisle(south_, Vector2i(0, 1), base + W, {"v": v})      # its end stands in the porch: closed, or one walks and looks in beside the door (Robin, 2026-12-31)
	aisle(north, Vector2i(0, -1), base + W, {"v": v})
	for x: int in [-5, -1]: truss(x, m, base, base + W)
	colours("old", CLAY.ochre, WOOD.grey)
	door = Vector3(4, 0, 3)
	var low := {Vector2(0, 1): W - 1.0, Vector2(0, -1): W - 1.0}
	room(-9, 3, -4, 4, base + W - 1.0, base + W + 3.0, "x", low)
	room(3, 7, -4, 3, base + W, base + W + 3.0, "x", {Vector2(0, 1): W - 1.0})
	sleep = 4
	hearths = [[-3.0, 0.05, base + W + 3.0], [1.2, 0.05, base + W + 3.0]]

func _house1(_o: Dictionary) -> void:
	w = 18
	d = 8
	var a := mass(-9, -1, -4, 4, "z", "gable", "gable")
	var b := mass(-5, 9, -4, 0, "x", "in", "gable")
	var v := {"logs": 0, "wall": 0, "window": 1, "door": 1, "gable": 1}
	block([a, b], {"wall": "logs", "gable": "wall", "v": v, "walls": {Vector2i(-6, 4): "door", Vector2i(-2, 4): "window", Vector2i(-9, 1): "window", Vector2i(9, -1): "window", Vector2i(6, 0): "door"}})
	for z: int in [0]: truss(z, a, base, base + W)
	hang.append(["hood", -6, 4, 0.0, 1])
	colours("brown", WOOD.brown, WOOD.red)
	door = Vector3(-6, 0, 4)
	room(-9, -1, -4, 4, base + W, base + W + 4.0, "z")
	room(-1, 9, -4, 0, base + W, base + W + 2.0, "x")
	sleep = 4
	hearths = [[-4.6, 1.6, base + W + 4.0]]

# ---------------------------------------------------------------- one roof that comes down far over a porch

## Its ridge goes along x, three metres over walls raised by one; to the south the roof goes on down over a porch two metres deep, to the north over an aisle or not. L: half its length. Liked best by all three who judged blind.
func _veranda(o: Dictionary) -> void:
	var L: int = o.get("long", 4)
	var v := {"logs": 0, "wall": o.get("look", 0), "window": o.get("window", 0), "door": o.get("door_look", 0), "gable": o.get("gable_look", 0), "daub": 1}
	var k: String = o.get("wall", "wall")
	var m := mass(-L, L, -3, 3, "x", o.get("west", "gable"), o.get("east", "gable"))
	var top := base + W + 1.0
	w = L * 2
	d = 8
	var walls := {}
	for q: Array in o.get("walls", []): walls[Vector2i(q[1], q[2])] = q[0]
	var north := []
	if o.get("aisle", true): for x in range(-L + 1, L, 2):
		north.append(Vector2i(x, -3))
		walls[Vector2i(x, -3)] = ""
	block([m], {"wall": k, "gable": o.get("gable", "wall"), "v": v, "rise": 1.0, "walls": walls, "rise_open": north, "roof": o.get("roof", "roof")})
	var S := []
	for x in range(-L + 1, L, 2): S.append(Vector2i(x, 3))
	lean_to(S, Vector2i(0, 1), top, {"floor": "floor", "y": base, "walls": o.get("ends", {}), "v": v, "roof": o.get("roof", "roof")})
	if north: aisle(north, Vector2i(0, -1), top, {"wall": k, "v": v, "roof": o.get("roof", "roof")})
	for x: int in o.get("trusses", []): truss(x, m, base, top)
	var low := {Vector2(0, 1): W, Vector2(0, -1): W}
	room(-L, L, -4 if north else -3, 3, base + W, top + 3.0, "x", low)
	hearths = [[o.get("fire", 0.0), -0.4, top + 3.0]]
	sleep = o.get("sleep", 2)

func _veranda1(_o: Dictionary) -> void:      # Tangholm: an old fisherman's, of logs, grey thatch down over his nets
	_veranda({"long": 3, "wall": "logs", "west": "gable", "east": "half", "walls": [["door", 0, 3], ["window", 2, 3], ["window", 3, 0]], "sleep": 2, "fire": 0.6, "aisle": false})
	d = 8
	colours("grey", WOOD.brown, WOOD.grey)
	door = Vector3(0, 0, 3)
	outside("decoBench0", -2.0, 3.45, 0.0, 0.32, 0.5)
	outside("barrel2", 2.4, 4.35, 0.5, 0.40, 1.1)
	outside("netTangle", 1.75, 4.45, 0.8)
	outside("oar", 2.85, 3.3, H)
	things.append(["fishDried", -1.0, base + 2.9, 4.9, H, 1.0])
	things.append(["fishDried", -1.3, base + 2.9, 4.9, H, 1.0])
	things.append(["fishDried", -1.6, base + 2.9, 4.9, H, 1.0])

func _veranda2(_o: Dictionary) -> void:      # a fisherman's by the sound: grey standing planks, golden thatch, its west end closed off for his gear
	_veranda({"long": 4, "wall": "wall", "west": "half", "east": "gable", "walls": [["door", -1, 3], ["window", 1, 3], ["window", 4, 0], ["window", -4, 0]], "ends": {Vector2i(-4, 4): "wall", Vector2i(-3, 5): "wall"}, "sleep": 3, "fire": 1.0, "trusses": [0]})
	d = 10
	colours("new", WOOD.grey, WOOD.brown)
	door = Vector3(-1, 0, 3)
	outside("decoBench1", 2.6, 3.45, 0.0, 0.32, 0.5)
	outside("barrel", -3.4, 3.6, 0.4, 0.34, 0.8)
	outside("netTangle", -2.7, 4.3, 0.8)
	outside("basket", 0.6, 3.4, 0.3)

func _veranda3(_o: Dictionary) -> void:      # a long one over the whole south side, for one who mends nets and boats under it
	_veranda({"long": 8, "wall": "daub", "gable": "wall", "west": "gable", "east": "half", "walls": [["door", 1, 3], ["window", -5, 3], ["window", 5, 3], ["window", -8, 0], ["window", 8, 0]], "sleep": 4, "fire": -1.0, "trusses": [-4, 0, 4]})
	hearths.append([4.2, -0.4, hearths[0][2]])
	w = 16
	colours("new", CLAY.cream, WOOD.brown)
	door = Vector3(1, 0, 3)
	outside("decoBench0", -1.6, 3.45, 0.0, 0.32, 0.5)
	outside("decoStack0", -7.0, 3.32, 0.0, 0.4, 1.2)
	outside("netRack", 6.0, 3.9, 0.0, 0.4, 1.4)
	outside("barrel2", 3.2, 3.6, 0.4, 0.40, 1.1)
	outside("rope", 3.2, 3.6, 0.3, 0.0, 0.0, 1.10)
	outside("decoTubA", -3.4, 4.7, 0.0, 0.3, 0.8)

# ---------------------------------------------------------------- the farm's great house

## A high part with its own cross gable over the door, the byre's end lower beside it under turf, an aisle at the back.
func _long2(_o: Dictionary) -> void:
	w = 22
	d = 8
	proud = [-2.0, 5.0, 2.0]
	var v := {"wall": 0, "window": 0, "door": 0, "gable": 0, "logs": 0, "daub": 1}
	var m := mass(-11, 5, -3, 3, "x", "half", "gable")
	var g := mass(-5, -1, 1, 5, "z", "in", "gable")
	var north := []
	var walls := {Vector2i(-2, 5): "door", Vector2i(-4, 5): "wall", Vector2i(-1, 4): "window", Vector2i(-11, 0): "window", Vector2i(-8, 3): "window", Vector2i(2, 3): "window", Vector2i(5, 0): "door", Vector2i(5, 2): "wall", Vector2i(5, -2): "wall"}
	for x in range(-10, 5, 2):
		north.append(Vector2i(x, -3))
		walls[Vector2i(x, -3)] = ""
	block([m, g], {"walls": walls, "wall": "wall", "gable": "wall", "v": v})
	aisle(north, Vector2i(0, -1), base + W, {"wall": "wall", "v": v})
	var e := mass(5, 11, -1, 3, "x", "in", "gable")
	block([e], {"walls": {Vector2i(5, 0): "", Vector2i(5, 2): "", Vector2i(8, 3): "door"}, "wall": "logs", "gable": "wall", "v": v, "roof": "roofT", "paint_roof": "turf", "skip": [Vector2i(5, 0), Vector2i(5, 2)]})
	for x: int in [-7, 1]: truss(x, m, base, base + W)
	for x: int in [-10, -6, 0, 4]: hang.append(["prop", x, 3, 0.0, 1])
	colours("old", WOOD.grey, WOOD.brown)
	door = Vector3(-2, 0, 5)
	room(-11, 5, -4, 3, base + W, base + W + 3.0, "x", {Vector2(0, -1): W, Vector2(0, 1): W - 1.0})
	room(-5, -1, 3, 5, base + W, base + W + 2.0, "z")
	room(5, 11, -1, 3, base + W, base + W + 2.0, "x")
	sleep = 4
	hearths = [[-3.0, -0.6, base + W + 3.0], [2.0, -0.6, base + W + 3.0]]

## Of logs, hipped at both its ends, old and low in the thatch; a gabled porch before its door.
func _long3(_o: Dictionary) -> void:
	w = 18
	d = 8
	var v := {"logs": 0, "wall": 0, "window": 1, "door": 1, "gable": 1}
	var m := mass(-9, 9, -4, 2, "x", "hip", "half")
	var g := mass(3, 7, 0, 4, "z", "in", "gable")
	block([m, g], {"wall": "logs", "gable": "wall", "v": v, "walls": {Vector2i(4, 4): "", Vector2i(6, 4): "", Vector2i(3, 3): "", Vector2i(7, 3): "", Vector2i(-9, -1): "window", Vector2i(9, -1): "window", Vector2i(-6, 2): "window", Vector2i(-2, 2): "window", Vector2i(0, -4): "window"}})
	behind(3, 2, "logs", {Vector2i(4, 2): "door"}, v)
	for x: int in [-5, -1, 3]: truss(x, m, base, base + W)
	colours("grey", WOOD.brown, WOOD.brown)
	door = Vector3(4, 0, 2)
	room(-9, 9, -4, 2, base + W, base + W + 3.0, "x")
	sleep = 3
	hearths = [[-3.0, -1.0, base + W + 3.0], [1.0, -1.0, base + W + 3.0]]
	outside("decoStack1", 6.0, 2.32, 0.0, 0.4, 0.8)

## The old kind: walls of stone and turf no higher than a man on its long sides, the sod down over them, the way in through a wooden gable.
func _long4(_o: Dictionary) -> void:
	w = 14
	d = 8
	var v := {"wall": 0, "window": 0, "door": 1, "gable": 0, "logs": 0}
	var m := mass(-7, 7, -3, 3, "x", "gable", "hip")
	var g := mass(1, 5, 1, 5, "z", "in", "gable")
	var walls := {Vector2i(4, 5): "door", Vector2i(2, 5): "window", Vector2i(-7, 0): "window", Vector2i(-7, 2): "logs", Vector2i(-7, -2): "logs", Vector2i(7, 0): "window", Vector2i(6, 3): "window"}
	var south_ := [-6, -4, -2, 0].map(func(x: int) -> Vector2i: return Vector2i(x, 3))
	var north := [-6, -4, -2, 0, 2, 4].map(func(x: int) -> Vector2i: return Vector2i(x, -3))      # not under the hip
	for q: Vector2i in south_ + north: walls[q] = ""
	block([m, g], {"walls": walls, "wall": "logs", "gable": "wall", "v": v, "roof": "roofT", "paint_roof": "turf"})
	aisle(south_, Vector2i(0, 1), base + W, {"wall": "stoneT", "v": v, "roof": "roofT", "paint_roof": "turf", "open": [Vector2i(1, 3)]})
	aisle(north, Vector2i(0, -1), base + W, {"wall": "stoneT", "v": v, "roof": "roofT", "paint_roof": "turf"})
	for x: int in [-3, 1]: truss(x, m, base, base + W)
	hang.append(["hood", 4, 5, 0.0, 1])
	colours("turf", WOOD.brown, WOOD.brown)
	door = Vector3(4, 0, 5)
	room(-7, 1, -4, 4, base + W - 1.0, base + W + 3.0, "x", {Vector2(0, 1): W - 1.0, Vector2(0, -1): W - 1.0})
	room(1, 5, -4, 3, base + W, base + W + 3.0, "x", {Vector2(0, -1): W - 1.0})
	room(5, 7, -3, 3, base + W, base + W + 1.0, "x")
	room(1, 5, 3, 5, base + W, base + W + 2.0, "z")
	sleep = 5
	hearths = [[-2.2, 0.0, base + W + 3.0]]

# ---------------------------------------------------------------- houses

## A room on posts over the way in, higher than all round it, and a hall across behind: a merchant's.
func _loft1(_o: Dictionary) -> void:
	w = 10
	d = 10
	var v := {"wall": 0, "window": 0, "door": 1, "gable": 0, "daub": 1, "logs": 0}
	var m := mass(-5, 5, -5, 1, "x", "gable", "half")
	var t := mass(-5, -1, 1, 5, "z", "gable", "gable")
	block([m], {"wall": "daub", "gable": "wall", "v": v, "walls": {Vector2i(-2, 1): "door", Vector2i(2, 1): "window", Vector2i(5, -2): "window", Vector2i(-5, -2): "window", Vector2i(0, -5): "window"}})
	block([t], {"storeys": 2, "wall": "", "high": "wall", "gable": "wall", "v": v, "up": {Vector2i(-2, 5): "window", Vector2i(-5, 2): "window", Vector2i(-1, 2): "window"}})
	truss(1, m, base, base + W)
	colours("new", CLAY.cream, WOOD.brown, {"high": WOOD.tar})
	door = Vector3(-2, 0, 1)
	room(-5, 5, -5, 1, base + W, base + W + 3.0, "x")
	sleep = 3
	hearths = [[0.6, -2.0, base + W + 3.0]]
	outside("decoBench1", -4.0, 1.45, 0.0, 0.32, 0.5)
	outside("crate2", -4.2, 4.2, 0.1, 0.5, 0.5)
	outside("barrel2", -1.6, 4.4, 0.4, 0.4, 1.1)
	lamps.append([-3.0, base + W - 0.79, 3.0])
	things.append(["iLamp", -3.0, base + W - 0.06, 3.0, 0.4, 1.0])

## A jarl's hall: the highest roof there is, eight metres wide and long in proportion, one great gable to the south over a porch two men can stand abreast in. Its long walls are straight: bowed by steps of a tenth of a metre they looked like a bay with a shelf over it, not like the bow of a great hall.
func _hall1(_o: Dictionary) -> void:
	w = 26
	d = 12
	proud = [7.0, 6.0, 4.0]
	var v := {"wall": 0, "window": 0, "door": 0, "gable": 0, "daub": 1, "logs": 0}
	var m := mass(-13, 13, -6, 2, "x", "half", "gable")
	var g := mass(3, 11, -2, 6, "z", "in", "gable")
	var walls := {Vector2i(3, 3): "", Vector2i(3, 5): "", Vector2i(11, 3): "", Vector2i(11, 5): ""}
	for x: int in [4, 6, 8, 10]: walls[Vector2i(x, 6)] = ""
	for x: int in [-10, -2, 6, 10]: walls[Vector2i(x, -6)] = "window"
	for x: int in [-8, 0]: walls[Vector2i(x, 2)] = "window"
	for q: Vector2i in [Vector2i(-13, -1), Vector2i(-13, -3), Vector2i(13, -3)]: walls[q] = "window"
	block([m, g], {"walls": walls, "wall": "wall", "gable": "wall", "v": v})
	across(g, 2, 1, base + W, "wall", {"walls": {Vector2i(4, 2): "", Vector2i(6, 2): "", Vector2i(8, 2): "", Vector2i(10, 2): ""}, "gable": "wall", "v": v})
	for q: Array in [["wall", 5, {}], ["door", 7, {}], ["wall", 9, {}], ["wall", 4, {"box": [-1.0, 0.0, -9.0, 9.0]}], ["wall", 10, {"box": [0.0, 1.0, -9.0, 9.0]}]]:      # its door in the middle of the gable, half a square off the others
		piece(q[0], q[1], base, 2, 0.0, v[q[0]], "door" if q[0] == "door" else "wall", q[2].merged({"storey": 0, "open": q[0] == "door"}))
	for x: int in [5, 9]: piece("post", x, base, 6, 0.0, -1, "timber")
	for x: int in [-9, -5, -1, 3, 7, 11]: truss(x, m, base, base + W)
	crown([4, 6, 8, 10].map(func(x: int) -> Vector2: return Vector2(x, -2)), base + W + 4.0, 0.0)
	for x: int in [-12, -8, -6, -4, 0, 2, 4, 8, 12]: hang.append(["prop", x, -6, 0.0, 1])
	for x: int in [-12, -10, -6, -4, -2]: hang.append(["prop", x, 2, 0.0, 1])
	colours("old", WOOD.brown, WOOD.red)
	roomy = true
	door = Vector3(7, 0, 2)
	room(-13, 13, -6, 2, base + W, base + W + 4.0, "x")
	sleep = 6
	hearths = [[-7.0, -2.0, base + W + 4.0], [-3.0, -2.0, base + W + 4.0], [1.0, -2.0, base + W + 4.0]]
	outside("decoBench0", 4.05, 2.5, 0.0, 0.32, 0.5)
	outside("decoBench0", 9.95, 2.5, 0.0, 0.32, 0.5)

## An inn: a veranda under a roof that sweeps down before the drinking room, and beside it a gable of two storeys where the guests sleep.
func _inn1(_o: Dictionary) -> void:
	w = 18
	d = 10
	proud = [6.0, 5.0, 3.0]
	var v := {"wall": 0, "window": 1, "door": 1, "gable": 0, "daub": 0, "logs": 0}
	var m := mass(-9, 3, -5, 1, "x", "half", "in")
	var t := mass(3, 9, -5, 5, "z", "gable", "gable")
	block([m], {"rise": 1.0, "wall": "daub", "rise_wall": "wall", "gable": "wall", "v": v, "skip": [Vector2i(3, -4), Vector2i(3, -2), Vector2i(3, 0)],
		"walls": {Vector2i(-4, 1): "door", Vector2i(-8, 1): "window", Vector2i(-1, 1): "window", Vector2i(-6, 1): "window", Vector2i(-9, -2): "window", Vector2i(-6, -5): "window", Vector2i(-2, -5): "window", Vector2i(3, -4): "", Vector2i(3, -2): "", Vector2i(3, 0): ""}})
	lean_to([Vector2i(-8, 1), Vector2i(-6, 1), Vector2i(-4, 1), Vector2i(-2, 1), Vector2i(0, 1), Vector2i(2, 1)], Vector2i(0, 1), base + W + 1.0, {"floor": "floor", "y": base})
	block([t], {"storeys": 2, "wall": "logs", "high": "daub", "gable": "wall", "v": v, "walls": {Vector2i(3, -4): "", Vector2i(3, -2): "", Vector2i(3, 0): "", Vector2i(6, 5): "window", Vector2i(9, -2): "window"},
		"up": {Vector2i(4, 5): "window", Vector2i(8, 5): "window", Vector2i(3, 4): "window", Vector2i(9, 0): "window", Vector2i(9, -4): "window", Vector2i(6, -5): "window"}})
	for x: int in [-5, -1]: truss(x, m, base, base + W + 1.0)
	colours("new", CLAY.cream, WOOD.brown, {"high": CLAY.cream})
	door = Vector3(-4, 0, 1)
	room(-9, 3, -5, 1, base + W + 1.0, base + W + 4.0, "x")
	room(3, 9, -5, 5, base + W, base + W, "z")
	roomy = true
	sleep = 6
	hearths = [[-4.0, -2.0, base + W + 4.0], [0.0, -2.0, base + W + 4.0]]
	outside("decoBench1", -8.0, 1.45, 0.0, 0.32, 0.5)
	outside("barrel2", 1.7, 1.55, 0.3, 0.4, 1.1)
	outside("barrel", 0.8, 1.5, 2.0, 0.34, 0.8)
	outside("table", -1.6, 1.6, 0.0, 0.4, 0.8)

## Two ridges as high across one another, a red gable over an open porch: the richest house of a village.
func _cross1(_o: Dictionary) -> void:
	w = 10
	d = 14
	var v := {"wall": 0, "window": 0, "door": 0, "gable": 0, "daub": 1, "logs": 0}
	var m := mass(-1, 5, -7, 7, "z", "half", "gable")
	var g := mass(-5, 1, -5, -1, "x", "gable", "in")
	var walls := {Vector2i(0, 7): "", Vector2i(2, 7): "", Vector2i(4, 7): "", Vector2i(-1, 6): "", Vector2i(5, 6): "", Vector2i(-5, -2): "window", Vector2i(-2, -1): "window", Vector2i(5, 2): "window", Vector2i(5, -4): "window", Vector2i(-1, 2): "window", Vector2i(2, -7): "window"}
	block([m, g], {"walls": walls, "wall": "daub", "gable": "wall", "v": v})
	across(m, 5, 1, base + W, "daub", {"walls": {Vector2i(2, 5): "door", Vector2i(4, 5): "window"}, "gable": "", "v": v})
	truss(1, m, base, base + W)
	truss(-5, m, base, base + W)
	colours("old", CLAY.white, WOOD.red)
	door = Vector3(2, 0, 5)
	room(-1, 5, -7, 5, base + W, base + W + 3.0, "z")
	room(-5, -1, -5, -1, base + W, base + W + 2.0, "x")
	sleep = 3
	hearths = [[2.0, 0.0, base + W + 3.0]]
	outside("decoBench0", 0.05, 5.45, 0.0, 0.32, 0.5)
	outside("decoTubB", 4.5, 6.5, 0.0, 0.3, 0.8)

## Low under sod that comes down to a man's height on both sides, its gable to the south: a poor one's, and warm.
func _turf1(_o: Dictionary) -> void:
	w = 8
	d = 10
	var v := {"wall": 1, "window": 1, "door": 1, "gable": 1, "logs": 0, "daub": 1}
	var m := mass(-3, 3, -5, 5, "z", "gable", "gable")
	var east := [-4, -2, 0, 2].map(func(z: int) -> Vector2i: return Vector2i(3, z))
	var west := [-4, -2, 0, 2].map(func(z: int) -> Vector2i: return Vector2i(-3, z))
	var walls := {Vector2i(-2, 5): "", Vector2i(0, 5): "", Vector2i(2, 5): "", Vector2i(0, -5): "window"}
	for q: Vector2i in east + west: walls[q] = ""
	walls[Vector2i(3, 4)] = ""
	walls[Vector2i(-3, 4)] = "logs"
	block([m], {"walls": walls, "wall": "logs", "gable": "wall", "v": v, "roof": "roofT", "paint_roof": "turf"})
	across(m, 3, 1, base + W, "logs", {"walls": {Vector2i(0, 3): "door"}, "gable": "", "v": v})
	aisle(east, Vector2i(1, 0), base + W, {"wall": "stoneT", "v": v, "roof": "roofT", "paint_roof": "turf"})
	aisle(west, Vector2i(-1, 0), base + W, {"wall": "stoneT", "v": v, "roof": "roofT", "paint_roof": "turf"})
	truss(-1, m, base, base + W)
	colours("turf", WOOD.brown, WOOD.brown)
	door = Vector3(0, 0, 3)
	room(-4, 4, -5, 3, base + W - 1.0, base + W + 3.0, "z", {Vector2(1, 0): W - 1.0, Vector2(-1, 0): W - 1.0})
	sleep = 3
	hearths = [[0.0, -1.0, base + W + 3.0]]
	outside("decoStack0", -2.55, 4.0, H, 0.4, 1.2)
	outside("choppingBlock", 2.3, 4.2, 0.3, 0.3, 0.5)

## A fisherman's of logs with its gable to the south, boats and nets under a low roof at its side.
func _house2(_o: Dictionary) -> void:
	w = 8
	d = 10
	var v := {"logs": 0, "wall": 1, "window": 1, "door": 0, "gable": 1}
	var m := mass(-2, 4, -5, 5, "z", "hip", "half")
	block([m], {"wall": "logs", "gable": "wall", "v": v, "walls": {Vector2i(1, 5): "door", Vector2i(3, 5): "window", Vector2i(4, -1): "window", Vector2i(1, -5): "window"}})
	lean_to([Vector2i(-2, -2), Vector2i(-2, 0), Vector2i(-2, 2)], Vector2i(-1, 0), base + W, {"y": 0.0})
	hang.append(["hood", 1, 5, 0.0, 2])
	truss(1, m, base, base + W)
	colours("brown", WOOD.brown, WOOD.grey)
	door = Vector3(1, 0, 5)
	room(-2, 4, -5, 5, base + W, base + W + 3.0, "z")
	sleep = 3
	hearths = [[1.0, 0.0, base + W + 3.0]]
	for q: Array in [["decoStack0", -2.3, -2.0, -H, 0.4, 1.2], ["netRack", -3.0, 0.6, H, 0.4, 1.4], ["barrel2", -2.6, 2.4, 0.3, 0.4, 1.1]]: outside(q[0], q[1], q[2], q[3], q[4], q[5], -base)

# ---------------------------------------------------------------- the south's. Those a raid goes through have the size, the door and the beds of the houses they stand in place of (fixed; tools/world/south_raids.py): the raid is balanced on them

## Two and twenty metres of farm: a great roof hipped at one end and cut back at the other, low aisles to the south, and a carved gable over the door in the middle of it. Clay between posts.
func _farm1(_o: Dictionary) -> void:
	w = 22
	d = 8
	proud = [-1.0, 4.0, 2.0]
	var v := {"wall": 0, "window": 0, "door": 0, "gable": 0, "daub": 1, "logs": 0}
	var m := mass(-11, 11, -4, 2, "x", "half", "half")      # no whole hip where an aisle goes on to the end: its straw stood out over the hip like a board
	var g := mass(-3, 1, 0, 4, "z", "in", "gable")
	var walls := {Vector2i(-2, 4): "door", Vector2i(0, 4): "window", Vector2i(-11, -1): "window", Vector2i(11, -1): "window", Vector2i(-6, -4): "window", Vector2i(4, -4): "window"}
	var west := [-10, -8, -6, -4].map(func(x: int) -> Vector2i: return Vector2i(x, 2))
	var east := [2, 4, 6, 8, 10].map(func(x: int) -> Vector2i: return Vector2i(x, 2))
	for q: Vector2i in west + east: walls[q] = ""
	block([m, g], {"walls": walls, "wall": "daub", "gable": "wall", "v": v})
	aisle(west, Vector2i(0, 1), base + W, {"v": v, "open": [Vector2i(-3, 2)]})
	aisle(east, Vector2i(0, 1), base + W, {"v": v, "open": [Vector2i(1, 2)]})
	for x: int in [-7, -3, 1, 5]: truss(x, m, base, base + W)
	colours("old", CLAY.cream, WOOD.brown)
	door = Vector3(-2, 0, 4)
	var low := {Vector2(0, 1): W - 1.0}
	room(-11, 11, -4, 3, base + W, base + W + 3.0, "x", low)
	room(-3, 1, 3, 4, base + W, base + W + 2.0, "z")
	fixed = [[9.67, -2.29, -H], [9.67, -0.34, -H], [9.67, 1.6, -H], [-9.67, -2.29, H]]
	keep = [[9.0, 0.7, 0.5]]
	roomy = true
	sleep = 4
	hearths = [[-5.2, -0.9, base + W + 3.0], [3.7, -0.9, base + W + 3.0]]

## As long and higher: one roof eight metres broad over grey standing boards, leaning posts along it, a gable over the door that stands flush with its wall. A man's who has fields and dogs.
func _farm2(_o: Dictionary) -> void:
	w = 22
	d = 8
	proud = [-11.0, 0.0, 4.0]
	var v := {"wall": 0, "window": 0, "door": 1, "gable": 0, "daub": 1, "logs": 0}
	var m := mass(-11, 11, -4, 4, "x", "gable", "half")
	var g := mass(-3, 1, 0, 4, "z", "in", "gable")
	var walls := {Vector2i(-2, 4): "door", Vector2i(0, 4): "window", Vector2i(-11, -1): "window", Vector2i(-11, 1): "window", Vector2i(11, 1): "window", Vector2i(-8, 4): "window", Vector2i(6, 4): "window", Vector2i(-4, -4): "window", Vector2i(4, -4): "window"}
	block([m, g], {"walls": walls, "wall": "wall", "gable": "wall", "v": v})
	for x: int in [-7, -3, 1, 5]: truss(x, m, base, base + W)
	for x: int in [-10, -6, -4, 4, 8, 10]: hang.append(["prop", x, 4, 0.0, 1])
	for x: int in [-10, -6, -2, 2, 6, 10]: hang.append(["prop", x, -4, 0.0, 1])
	colours("brown", WOOD.grey, WOOD.brown)
	door = Vector3(-2, 0, 4)
	room(-11, 11, -4, 4, base + W, base + W + 4.0, "x")
	fixed = [[9.67, -2.29, -H], [9.67, -0.34, -H], [9.67, 1.6, -H], [-9.67, -2.29, H]]
	keep = [[9.0, 0.7, 0.5]]
	roomy = true
	sleep = 4
	hearths = [[-5.2, 0.1, base + W + 4.0], [3.7, 0.1, base + W + 4.0]]

## A house with a wing, and in the corner between them a veranda under the same roof: a well-off farmer's of the orchards.
func _farm3(_o: Dictionary) -> void:
	w = 18
	d = 10
	var v := {"wall": 0, "window": 1, "door": 1, "gable": 1, "daub": 1, "logs": 0}
	var m := mass(-9, 9, -5, 1, "x", "half", "half")
	var g := mass(-9, -3, -1, 5, "z", "in", "half")
	var top := base + W + 1.0
	var walls := {Vector2i(-6, 5): "window", Vector2i(-3, 4): "window", Vector2i(-9, -2): "window", Vector2i(-9, 2): "window", Vector2i(0, 1): "door", Vector2i(4, 1): "window", Vector2i(9, -2): "window", Vector2i(-4, -5): "window", Vector2i(4, -5): "window"}
	block([m, g], {"walls": walls, "wall": "daub", "gable": "wall", "v": v, "rise": 1.0, "rise_wall": "wall"})
	lean_to([-2, 0, 2, 4, 6, 8].map(func(x: int) -> Vector2i: return Vector2i(x, 1)), Vector2i(0, 1), top, {"floor": "floor", "y": base, "v": v})
	crown([Vector2(-6, -2), Vector2(-4, -2)], top + 3.0, 0.0)
	for x: int in [-3, 1, 5]: truss(x, m, base, top)
	colours("new", CLAY.ochre, WOOD.brown, {"high": WOOD.brown})
	door = Vector3(0, 0, 1)
	room(-9, 9, -5, 1, base + W, top + 3.0, "x")
	room(-9, -3, 1, 5, base + W, top + 3.0, "z")
	roomy = true
	sleep = 4
	hearths = [[2.0, -2.0, top + 3.0], [-5.4, -1.6, top + 3.0]]
	outside("decoBench0", 2.2, 1.45, 0.0, 0.32, 0.5)
	outside("decoStack0", 7.6, 1.34, 0.0, 0.4, 1.2)
	outside("barrel2", -2.45, 1.55, 0.3, 0.40, 1.1)

## Broadside to the road, twelve metres of clay and posts, both its ends cut back, a gable over door and window.
func _broad1(_o: Dictionary) -> void:
	w = 12
	d = 6
	var v := {"wall": 0, "window": 0, "door": 0, "gable": 1, "daub": 1, "logs": 0}
	var m := mass(-6, 6, -3, 3, "x", "half", "half")
	var g := mass(-4, 0, -1, 3, "z", "in", "gable")
	block([m, g], {"wall": "daub", "gable": "wall", "v": v, "walls": {Vector2i(-1, 3): "door", Vector2i(-3, 3): "window", Vector2i(3, 3): "window", Vector2i(-1, -3): "door", Vector2i(6, 0): "window", Vector2i(-6, 0): "window", Vector2i(3, -3): "window"}})
	truss(2, m, base, base + W)
	truss(-2, m, base, base + W)
	colours("old", CLAY.white, WOOD.grey)
	door = Vector3(-1, 0, 3)
	room(-6, 6, -3, 3, base + W, base + W + 3.0, "x")
	fixed = [[-4.67, -2.05, H], [-4.67, 2.05, H]]
	keep = [[3.9, -2.0, 0.5], [1.9, -1.9, 0.5]]
	sleep = 2
	hearths = [[0.6, 0.0, base + W + 3.0]]

## The same length of dark boards under sod, a small roof over the door, leaning posts along the back.
func _broad2(_o: Dictionary) -> void:
	w = 12
	d = 6
	var v := {"wall": 0, "window": 1, "door": 1, "gable": 0, "daub": 1, "logs": 0}
	var m := mass(-6, 6, -3, 3, "x", "gable", "hip")
	block([m], {"wall": "wall", "gable": "wall", "v": v, "roof": "roofT", "paint_roof": "turf", "walls": {Vector2i(-1, 3): "door", Vector2i(-5, 3): "logs", Vector2i(5, 3): "logs", Vector2i(3, 3): "window", Vector2i(-1, -3): "door", Vector2i(-6, 0): "window", Vector2i(6, 0): "window"}})
	for x: int in [-4, 0, 4]: truss(x, m, base, base + W)
	hang.append(["hood", -1, 3, 0.0, 1])
	for x: int in [-5, -3, 1, 3, 5]: hang.append(["prop", x, -3, 0.0, 1])
	colours("turf", WOOD.tar, WOOD.tar)
	door = Vector3(-1, 0, 3)
	room(-6, 6, -3, 3, base + W, base + W + 3.0, "x")
	fixed = [[-4.67, -2.05, H], [-4.67, 2.05, H]]
	keep = [[3.9, -2.0, 0.5], [1.9, -1.9, 0.5]]
	sleep = 2
	hearths = [[0.6, 0.0, base + W + 3.0]]

## Broadside too, the roof down over a veranda along its whole front: a weaver's, who sits there in summer.
func _broad3(_o: Dictionary) -> void:
	_veranda({"long": 6, "wall": "daub", "gable": "wall", "gable_look": 1, "west": "half", "east": "gable", "walls": [["door", 1, 3], ["window", -3, 3], ["window", 3, 3], ["window", 6, 0], ["window", -6, 0]], "ends": {Vector2i(6, 4): "wall"}, "sleep": 3, "fire": -1.0, "trusses": [-2, 2]})
	colours("grey", CLAY.ochre, WOOD.grey)
	door = Vector3(1, 0, 3)
	outside("decoBench1", 3.4, 3.45, 0.0, 0.32, 0.5)
	outside("decoTubA", -4.6, 4.6, 0.0, 0.3, 0.8)
	outside("flaxSheaf", -2.6, 3.35, 0.1)
	outside("flaxSheaf", -3.4, 3.35, -0.1)
	outside("basket", 0.0, 3.4, 0.3)

## Its gable to the road, six metres broad with the door a metre from the middle. o: long (half its length), at (the door), back (a door behind too), wall, roof, look ...
func _gable(o: Dictionary) -> void:
	var L: int = o.get("long", 5)
	var at: int = o.get("at", -1)
	var k: String = o.get("wall", "daub")
	var v := {"wall": o.get("look", 0), "window": o.get("window", 0), "door": o.get("door_look", 0), "gable": o.get("gable_look", 0), "daub": 1, "logs": 0}
	var m := mass(-2, 2, -L, L, "z", "gable", "gable")
	var top := base + W + 1.0
	w = 6
	d = L * 2
	var roof: String = o.get("roof", "roof")
	var pt := "turf" if roof == "roofT" else "roof"
	var walls := {Vector2i(at, L): "door", Vector2i(-at, L): "window", Vector2i(-1, -L): "door" if o.get("back", false) else "window"}
	var L_ := {}
	for s: int in [-1, 1]:
		L_[s] = range(-L + 1, L, 2).map(func(z: int) -> Vector2i: return Vector2i(2 * s, z))
		for q: Vector2i in L_[s]: walls[q] = ""
	block([m], {"walls": walls, "wall": k, "gable": "wall", "v": v, "rise": 1.0, "rise_wall": o.get("rise_wall", "wall"), "rise_open": L_[1] + L_[-1], "roof": roof, "paint_roof": pt})
	for s: int in [-1, 1]: aisle(L_[s], Vector2i(s, 0), top, {"wall": k, "v": v, "roof": roof, "paint_roof": pt, "walls": {Vector2i(2 * s, 0 if L % 2 else 1): "window"}})
	for z: int in o.get("trusses", [-1]): truss(z, m, base, top)
	door = Vector3(at, 0, L)
	room(-3, 3, -L, L, base + W, top + 2.0, "z")
	fixed = [[-2.10, 1.27 - L, 0.0], [2.10, 1.27 - L, 0.0]]      # their heads to the north wall, a way between them to the door behind
	sleep = 2
	hearths = [[0.0, 0.3, top + 2.0]]

func _gable1(_o: Dictionary) -> void:      # clay between posts, new thatch, a small roof over the door
	_gable({"at": -1, "back": true, "gable_look": 1})
	hang.append(["hood", -1, 5, 0.0, 1])
	colours("new", CLAY.cream, WOOD.grey, {"high": WOOD.grey})

func _gable2(_o: Dictionary) -> void:      # of logs under sod
	_gable({"at": 1, "wall": "logs", "look": 1, "window": 1, "door_look": 1, "gable_look": 1, "roof": "roofT", "rise_wall": "wall"})
	hang.append(["hood", 1, 5, 0.0, 2])
	colours("turf", WOOD.brown, WOOD.brown, {"high": WOOD.brown})

func _gable4(_o: Dictionary) -> void:      # tarred boards, grey thatch, a red door
	_gable({"at": -1, "back": true, "wall": "wall", "window": 1, "door_look": 1, "trusses": [-1, 3]})
	colours("grey", WOOD.tar, WOOD.tar, {"high": WOOD.tar})

## A room of boards pushed out over clay, its high gable to the road; behind it the hearth under a lower roof.
func _gable3(_o: Dictionary) -> void:
	w = 6
	d = 10
	var v := {"wall": 0, "window": 0, "door": 0, "gable": 0, "daub": 1, "logs": 0}
	var m := mass(-3, 3, -5, -1, "z", "half", "in")      # not a whole hip: the ridge left was too short for a smoke hole over the fire under it
	var t := mass(-3, 3, -1, 5, "z", "gable", "gable")
	var joint := {Vector2i(-2, -1): "", Vector2i(0, -1): "", Vector2i(2, -1): ""}
	block([m], {"wall": "daub", "gable": "wall", "v": v, "skip": joint.keys(), "walls": joint.merged({Vector2i(-3, -2): "window", Vector2i(3, -4): "window"})})
	block([t], {"storeys": 2, "wall": "daub", "high": "wall", "gable": "wall", "v": v, "walls": joint.merged({Vector2i(0, 5): "door", Vector2i(2, 5): "window", Vector2i(3, 2): "window", Vector2i(-3, 2): "window"}), "up": {Vector2i(-2, 5): "window", Vector2i(2, 5): "window", Vector2i(3, 2): "window", Vector2i(-3, 2): "window"}})
	for x: int in [-2, 0, 2]: push[Vector3i(x, 5, 1)] = 1
	for z: int in [0, 2, 4]: for s: int in [-3, 3]: push[Vector3i(s, z, 1)] = 1
	hang.append(["hood", 0, 5, 0.0, 0])
	colours("old", CLAY.white, WOOD.red, {"high": WOOD.brown})
	door = Vector3(0, 0, 5)
	room(-3, 3, -5, -1, base + W, base + W + 3.0, "z")
	room(-3, 3, -1, 5, base + W, base + W, "z")
	sleep = 2
	hearths = [[0.0, -2.7, base + W + 3.0]]
	lamps.append([0.0, base + W - 0.79, 2.4])
	things.append(["iLamp", 0.0, base + W - 0.06, 2.4, 0.4, 1.0])

## A poor one's of the south: six metres each way, clay, its thatch down on all sides but over the door.
func _cot(o: Dictionary) -> void:
	w = 6
	d = 6
	var v := {"wall": 1, "window": 1, "door": 1, "gable": 1, "daub": 1, "logs": 0}
	var m := mass(-3, 3, -3, 3, o.get("along", "z"), o.get("a", "hip"), o.get("b", "half"))
	var k: String = o.get("wall", "daub")
	var turf: bool = o.get("turf", false)
	block([m], {"wall": k, "gable": "wall", "v": v, "roof": "roofT" if turf else "roof", "paint_roof": "turf" if turf else "roof", "walls": {Vector2i(0, 3): "door", Vector2i(3, 0): "window", Vector2i(-3, -2): "window"}})
	truss(0 if m.along == "z" else 1, m, base, base + W)      # never over the door: its post stood in the way in
	door = Vector3(0, 0, 3)
	room(-3, 3, -3, 3, base + W, base + W + 3.0, m.along)
	fixed = [[-1.67, -1.95, H]]
	keep = [[1.2, -1.75, 0.55], [1.1, 0.65, 0.45]]
	sleep = 1
	hearths = [[0.0, -0.4, base + W + 3.0]]

func _cot1(_o: Dictionary) -> void:
	_cot({})
	colours("brown", CLAY.ochre, WOOD.grey)

func _cot2(_o: Dictionary) -> void:      # logs under sod, its ridge along
	_cot({"wall": "logs", "turf": true, "along": "x", "a": "gable", "b": "hip"})
	colours("turf", WOOD.brown, WOOD.grey)

func _cot3(_o: Dictionary) -> void:      # the smallest: four metres by six, firewood under a low roof at its side
	w = 6
	d = 6
	var v := {"wall": 1, "window": 1, "door": 1, "gable": 1, "daub": 1, "logs": 0}
	var m := mass(-1, 3, -3, 3, "z", "gable", "gable")
	block([m], {"wall": "daub", "gable": "wall", "v": v, "walls": {Vector2i(2, 3): "door", Vector2i(3, 0): "window", Vector2i(0, -3): "window"}})
	lean_to([Vector2i(-1, -2), Vector2i(-1, 0), Vector2i(-1, 2)], Vector2i(-1, 0), base + W, {"y": 0.0})
	truss(0, m, base, base + W)
	colours("grey", CLAY.cream, WOOD.grey)
	door = Vector3(2, 0, 3)
	room(-1, 3, -3, 3, base + W, base + W + 2.0, "z")
	sleep = 1
	hearths = [[0.8, 0.2, base + W + 2.0]]
	outside("decoStack0", -1.32, -1.8, -H, 0.4, 1.2, -base)
	outside("barrel2", -1.55, 1.9, 0.3, 0.4, 1.1, -base)

## A fisherman's alone by the sea: logs, sod, and its back to the wind.
func _hut1(_o: Dictionary) -> void:
	w = 6
	d = 8
	var v := {"logs": 0, "wall": 1, "window": 1, "door": 1, "gable": 1}
	var m := mass(-3, 3, -4, 4, "z", "hip", "gable")
	block([m], {"wall": "logs", "gable": "wall", "v": v, "roof": "roofT", "paint_roof": "turf", "walls": {Vector2i(0, 4): "door", Vector2i(2, 4): "window", Vector2i(-3, 1): "window", Vector2i(3, -1): "window"}})
	truss(-1, m, base, base + W)
	hang.append(["hood", 0, 4, 0.0, 1])
	colours("turf", WOOD.brown, WOOD.grey)
	door = Vector3(0, 0, 4)
	room(-3, 3, -4, 4, base + W, base + W + 3.0, "z")
	fixed = [[-1.67, -3.05, H], [1.67, -3.05, -H]]
	sleep = 2
	hearths = [[0.8, 0.0, base + W + 3.0]]

## Broad and high, its gable to the south, grey boards: two generations and their nets under one roof.
func _fish1(_o: Dictionary) -> void:
	w = 8
	d = 10
	var v := {"logs": 0, "wall": 0, "window": 0, "door": 1, "gable": 0}
	var m := mass(-4, 4, -5, 5, "z", "half", "gable")
	block([m], {"wall": "wall", "gable": "wall", "v": v, "walls": {Vector2i(-1, 5): "door", Vector2i(1, 5): "window", Vector2i(-4, 2): "window", Vector2i(4, 0): "window", Vector2i(-1, -5): "window"}})
	truss(-1, m, base, base + W)
	truss(3, m, base, base + W)
	hang.append(["hood", -1, 5, 0.0, 1])
	for z: int in [-4, 0, 4]: for s: int in [-4, 4]: hang.append(["prop", s, z, 0.0, 1])
	colours("grey", WOOD.grey, WOOD.brown)
	door = Vector3(-1, 0, 5)
	room(-4, 4, -5, 5, base + W, base + W + 4.0, "z")
	fixed = [[-2.67, -4.05, H], [2.67, -4.05, -H], [2.67, -2.10, -H]]
	sleep = 3
	hearths = [[0.7, 0.0, base + W + 4.0]]

## A room across and a wing with the door to the south, in the corner between them his wood and his nets.
func _fish2(_o: Dictionary) -> void:
	w = 8
	d = 10
	var v := {"logs": 0, "wall": 1, "window": 1, "door": 1, "gable": 1, "daub": 1}
	var m := mass(-4, 4, -5, 1, "x", "hip", "half")
	var g := mass(0, 4, -1, 5, "z", "in", "gable")
	block([m, g], {"wall": "logs", "gable": "wall", "v": v, "walls": {Vector2i(3, 5): "door", Vector2i(1, 5): "window", Vector2i(-4, -2): "window", Vector2i(-3, 1): "window", Vector2i(4, 2): "window"}})
	truss(0, m, base, base + W)
	colours("old", WOOD.brown, WOOD.tar)
	door = Vector3(3, 0, 5)
	room(-4, 4, -5, 1, base + W, base + W + 3.0, "x")
	room(0, 4, 1, 5, base + W, base + W + 2.0, "z")
	fixed = [[-2.67, -4.05, H], [2.67, -4.05, -H], [-2.67, -2.10, H]]
	sleep = 3
	hearths = [[0.7, -0.6, base + W + 3.0]]
	outside("decoStack1", -1.2, 1.32, 0.0, 0.4, 0.8, -base)
	outside("netRack", -2.4, 4.0, 0.2, 0.4, 1.4, -base)

# ---------------------------------------------------------------- stores, byres and what is worked in. Within they keep the size of the old ones: at home the game furnishes them itself, each by its number (indoors.gd)

## A store of two squares by two, its gable to the south. o: wall, gable, west/east..., roof, legs (how high it stands on posts), storeys, side (a low roof for firewood along it)
func _store(o: Dictionary) -> void:
	w = 4
	d = 4
	craft = ""
	var legs: float = o.get("legs", 0.0)
	base = legs if legs > 0.0 else 0.18
	var v := {"logs": 0, "wall": o.get("look", 0), "door": o.get("door_look", 1), "gable": o.get("look", 0), "daub": 1, "window": 1}
	var m := mass(-2, 2, -2, 2, o.get("along", "z"), o.get("a", "gable"), o.get("b", "gable"))
	var roof: String = o.get("roof", "roof")
	var pt := "turf" if roof == "roofT" else "roof"
	var n: int = o.get("storeys", 1)
	block([m], {"y": base, "storeys": n, "wall": o.get("wall", "wall"), "high": o.get("high", "wall"), "gable": o.get("gable", "wall"), "v": v, "walls": {Vector2i(1, 2): "door"}, "up": o.get("up", {}), "roof": roof, "paint_roof": pt, "floor": "floorP" if legs > 0.0 else "floor"})
	if legs > 0.0: piece("floorS", 1, base / 2.0, 2.5, 0.0, -1, "floor")
	if o.has("hood"): hang.append(["hood", 1, 2, 0.0, o.hood])
	if o.has("side"):
		var s: int = o.side
		lean_to([Vector2i(2 * s, -1), Vector2i(2 * s, 1)], Vector2i(s, 0), base + W, {"y": 0.0, "roof": roof, "paint_roof": pt})
		outside("decoStack0", 2.32 * s, -0.9, H * s, 0.4, 1.2, -base)
		outside("decoStack1", 2.32 * s, 0.95, H * s, 0.4, 0.8, -base)
	door = Vector3(1, 0, 2)
	room(-2, 2, -2, 2, base + W, base + W + (0.0 if n > 1 else 2.0), m.along)

func _store1(_o: Dictionary) -> void:      # planks, on short posts
	_store({"legs": 0.5, "look": 0})
	colours("grey", WOOD.grey, WOOD.grey)

func _store2(_o: Dictionary) -> void:      # clay, hipped at the back
	_store({"wall": "daub", "a": "hip", "hood": 0})
	colours("new", CLAY.cream, WOOD.brown)

func _store3(_o: Dictionary) -> void:      # logs under sod
	_store({"wall": "logs", "roof": "roofT", "door_look": 0})
	colours("turf", WOOD.brown, WOOD.grey)

func _store4(_o: Dictionary) -> void:      # the rich farm's: two storeys on posts, logs below, planks above, pushed out over them
	_store({"legs": 0.5, "storeys": 2, "wall": "logs", "high": "wall", "up": {Vector2i(1, 2): "window"}})
	for q: Vector2i in [Vector2i(-1, 2), Vector2i(1, 2), Vector2i(-1, -2), Vector2i(1, -2), Vector2i(2, -1), Vector2i(2, 1), Vector2i(-2, -1), Vector2i(-2, 1)]: push[Vector3i(q.x, q.y, 1)] = 1
	colours("old", WOOD.brown, WOOD.grey, {"high": WOOD.grey})

func _store5(_o: Dictionary) -> void:      # dark planks, firewood under a roof at its side
	_store({"look": 1, "side": 1, "b": "half"})
	colours("brown", WOOD.tar, WOOD.tar)

func _store6(_o: Dictionary) -> void:      # its ridge the other way, hipped both ends
	_store({"wall": "wall", "along": "x", "a": "hip", "b": "gable", "legs": 0.35, "hood": 1})
	colours("old", WOOD.brown, WOOD.brown)

func _byre1(_o: Dictionary) -> void:      # its gable to the south, hay behind a hatch over the door
	w = 6
	d = 8
	craft = ""
	var v := {"logs": 0, "wall": 1, "window": 1, "door": 1, "gable": 1}
	var m := mass(-3, 3, -4, 4, "z", "hip", "gable")
	block([m], {"wall": "logs", "gable": "wall", "v": v, "walls": {Vector2i(0, 4): "door"}})
	truss(0, m, base, base + W)
	hang.append(["hood", 0, 4, 0.0, 1])
	colours("brown", WOOD.brown, WOOD.brown)
	door = Vector3(0, 0, 4)
	room(-3, 3, -4, 4, base + W, base + W + 3.0, "z")

func _byre2(o: Dictionary) -> void:      # its ridge along, a low roof over hay at one end
	w = 6
	d = 6
	craft = ""
	var turf: bool = o.get("turf", false)
	var roof := "roofT" if turf else "roof"
	var v := {"logs": 0, "wall": 0, "window": 1, "door": 1, "gable": 0, "daub": 1}
	var m := mass(-3, 3, -3, 3, "x", "gable", "gable" if turf else "half")
	var at: int = o.get("at", 0)
	block([m], {"wall": o.get("wall", "wall"), "gable": "wall", "v": v, "walls": {Vector2i(at, 3): "door"}, "roof": roof, "paint_roof": "turf" if turf else "roof"})
	var s: int = o.get("side", -1)
	lean_to([Vector2i(3 * s, -2), Vector2i(3 * s, 0)], Vector2i(s, 0), base + W, {"y": 0.0, "roof": roof, "paint_roof": "turf" if turf else "roof"})
	outside("hayHeap", 4.0 * s, -1.4, 0.4, 0.8, 1.0, -base)
	colours("turf" if turf else "grey", WOOD.grey, WOOD.brown)
	door = Vector3(at, 0, 3)
	room(-3, 3, -3, 3, base + W, base + W + 3.0, "x")

func _smithy1(_o: Dictionary) -> void:      # walls of stone where the fire is, and before the door a roof that comes down far, to shoe and grind under
	w = 6
	d = 6
	craft = ""
	var v := {"logs": 0, "wall": 1, "window": 1, "door": 1, "gable": 1}
	var m := mass(-3, 3, -3, 3, "x", "gable", "half")
	block([m], {"wall": "stoneT", "gable": "wall", "v": v, "rise": 1.0, "walls": {Vector2i(0, 3): "door", Vector2i(-2, 3): "wall", Vector2i(2, 3): "window", Vector2i(3, 0): "window"}})
	lean_to([Vector2i(-2, 3), Vector2i(0, 3), Vector2i(2, 3)], Vector2i(0, 1), base + W + 1.0, {"y": 0.0})
	colours("brown", WOOD.brown, WOOD.tar, {"high": WOOD.tar})
	door = Vector3(0, 0, 3)
	room(-3, 3, -3, 3, base + W, base + W + 4.0, "x")
	outside("decoStack0", -2.0, 3.32, 0.0, 0.4, 1.2, -base)

func _boathouse1(o: Dictionary) -> void:      # long and low, open to the water at its east end
	w = 10
	d = 6
	craft = ""
	var v := {"logs": 0, "wall": 1, "window": 1, "door": 1, "gable": 1}
	var m := mass(-5, 5, -3, 3, "x", o.get("west", "hip"), "gable")
	block([m], {"wall": "wall", "gable": "wall", "v": v, "walls": {Vector2i(2, 3): "door", Vector2i(5, 0): "", Vector2i(5, -2): "", Vector2i(5, 2): ""}, "roof": o.get("roof", "roof"), "paint_roof": "turf" if o.has("roof") else "roof"})
	for x: int in [-3, 1]: truss(x, m, base, base + W)
	for x: int in [-4, -2, 0, 4]: hang.append(["prop", x, -3, 0.0, 1])
	colours("turf" if o.has("roof") else "grey", WOOD.tar if o.has("tar") else WOOD.grey, WOOD.grey)
	door = Vector3(2, 0, 3)
	room(-5, 5, -3, 3, base + W, base + W + 3.0, "x")

func _lean1(_o: Dictionary) -> void:      # Gamli's lean-to: a store with a roof half as steep
	w = 4
	d = 4
	craft = ""
	var v := {"logs": 0, "wall": 1, "window": 1, "door": 1, "gable": 1}
	var m := mass(-2, 2, -2, 2, "x", "gable", "gable")
	block([m], {"wall": "wall", "gable": "wall", "low": true, "v": v, "walls": {Vector2i(1, 2): "door", Vector2i(-1, -2): "window"}})
	colours("brown", WOOD.grey, WOOD.grey)
	door = Vector3(1, 0, 2)
	room(-2, 2, -2, 2, base + W, base + W + 1.0, "x")

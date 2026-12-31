extends "res://tests/homes_inside.gd"
## The houses there are, by kind: each a way of putting masses together, with what the seed, the craft and the rank decide of it.

## The colours over the parts of a house (as it is made, 1, 1, 1, is the player's own: shades.gd). Thatch: one roof in three new and golden, the rest weathered to a warm brown grey, with moss along the ridge (Angus, GD, after Ross' references: at Hedeby no roof is gold).
const THATCH := {"new": [1.0, 1.0, 1.0], "old": [0.84, 0.80, 0.86], "grey": [0.80, 0.84, 1.02], "brown": [0.74, 0.66, 0.66]}
const CLAY := {"cream": [1.10, 1.00, 0.86], "ochre": [1.12, 0.86, 0.52], "white": [1.16, 1.12, 1.10]}
const WOOD := {"brown": [1.0, 1.0, 1.0], "grey": [1.02, 1.20, 1.50], "tar": [0.55, 0.52, 0.55], "red": [1.02, 0.50, 0.40]}

func colours(thatch: String, wall: Array, gable: Array, o := {}) -> void:
	paint = {"roof": THATCH[thatch], "wall": wall, "gable": gable}
	if thatch != "new":
		var t: Array = THATCH[thatch]
		paint.crest = [t[0] * 0.80, t[1] * 0.94, t[2] * 0.62]
		paint.patch = [1.20, 1.22, 1.16]
		paint.moss = [0.80, 0.96, 0.66]
	if plain: paint.board = [0.92, 1.45, 1.75]      # the red ochre off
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
	if sleep: dwelling(sleep, hearths)
	return true

## What kind of house it is for the game, and whose craft (village.gd, folk.gd).
func id_of() -> String: return {"long": "longhouse", "hall": "longhouse", "inn": "longhouse", "loft": "house"}.get(kind.rstrip("0123456789"), kind.rstrip("0123456789"))
func craft_of() -> String: return craft

var sleep := 0
var hearths := []

func _long1(_o: Dictionary) -> void:
	plain = false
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
	aisle(south_, Vector2i(0, 1), base + W, {"v": v, "open": [Vector2i(3, 3)]})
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

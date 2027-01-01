class_name Indoors
extends Node3D
## What the exported insides lack (tools/export/home.js lays the rest out, as reference/browser3d/src/indoors.js has it):
## the boathouses stood empty, the smithy, the byres and the stores held little, and what hangs on the walls of the one house of logs hung inside the logs.

const LOGS := 0        ## a lot's m: what its walls are of

## What each store and byre holds, by the room's number in the data: [shape, metres from the west wall, metres from the north wall, the way it faces, what else].
## `up` is metres over the floor, r how wide it stops a man, the rest as Things.put has it. The door is in the south wall. What is worth a second look stands last.
const N := 0.0               ## its back to the north wall; W: to the west wall, facing east; E and S likewise
const W := PI / 2
const E := -PI / 2
const S := PI
const HOLDS := {
	# Brynjasmark. The fisherman's: stockfish under the roof, tubs of salt fish; a cod as long as his arm on a hook of its own
	1: [["pole", 2.0, 0.75, 0.0], ["pole", 2.0, 1.5, 0.0], ["brineTub", 0.75, 0.75, 0.4, {"r": 0.55}], ["barrel2", 1.75, 0.55, 0.3, {"r": 0.45}], ["barrel2", 3.4, 0.6, 2.0, {"r": 0.45}],
		["crate2", 2.6, 0.45, N, {"r": 0.4}], ["netTangle", 0.95, 2.2, 1.2], ["basket", 0.5, 1.75, 0.3], ["oar", 0.28, 3.05, W, {"rx": -0.09}], ["oar", 0.28, 3.25, W, {"rx": -0.11}],
		["saltBag", 1.75, 0.5, 0.6, {"up": 1.03}], ["bigFish", 3.8, 1.9, E, {"up": 1.55, "rz": -1.45, "s": 1.75}]],
	# The weaver's: wool and flax, cloth folded away; behind the bales a child has a den, with a ship, a cup and berries for the crew
	3: [["iNook_1", 3.9, 0.1, N, {"r": 0.0}], ["shelf", 0.32, 0.95, W, {"r": 0.4}], ["sailcloth", 0.34, 0.75, W, {"up": 0.92}], ["leather", 0.34, 1.3, W, {"up": 0.92}], ["flaxSheaf", 1.45, 0.35, 0.1, {"up": 0.0}],
		["flaxSheaf", 1.5, 0.5, 0.0, {"up": 0.17}], ["flaxSheaf", 1.5, 0.38, 0.05, {"up": 0.33}], ["loomParts", 3.7, 2.4, E, {"up": 0.02}], ["hangRow", 3.86, 2.0, E, {"what": "flaxSheaf"}],
		["sackPile", 0.95, 2.45, 1.4, {"r": 0.6}], ["rug", 0.75, 3.35, 0.05, {"s": 0.55}], ["toyShip", 0.7, 3.3, 0.7, {"up": 0.02}], ["cup", 1.0, 3.5, 0.0, {"up": 0.055}], ["berries", 0.45, 3.6, 1.0, {"up": 0.02}]],
	# Dagnysnes. The farmer's barley: a bin, sacks, a quern, rakes in the corner; and one who found the bin first
	7: [["grainBin", 0.62, 1.2, W, {"r": 0.55}], ["grainBin", 1.95, 0.42, N, {"r": 0.55}], ["sackPile", 3.15, 0.65, -0.3, {"r": 0.8}], ["sack", 3.65, 1.5, 0.4, {"r": 0.25}], ["iNook_2", 0.1, 3.9, S, {}],
		["quern", 0.6, 2.35, 0.4, {"r": 0.32}], ["basket", 3.0, 1.5, 0.7], ["basket", 3.7, 2.1, 0.2], ["mouse", 1.78, 0.47, 0.5, {"up": 0.5}]],
	# The merchant's: chests, pots packed in straw, shields; on the chest a walrus' tusks from the far north
	11: [["crate2", 0.75, 0.55, 0.05, {"r": 0.6}], ["crate2", 0.7, 1.55, W, {"r": 0.5}], ["crate2", 0.75, 0.5, 0.0, {"up": 0.48, "s": 0.9}], ["chest", 2.1, 0.42, N, {"r": 0.45}], ["barrel2", 3.45, 0.6, 0.3, {"r": 0.45}],
		["sailcloth", 3.6, 1.45, E, {}], ["sailcloth", 3.58, 1.5, E, {"up": 0.19, "s": 0.92}], ["roundShield_1", 3.72, 2.35, E, {"up": 0.42, "rx": -1.35}], ["roundShield_3", 3.62, 2.5, E, {"up": 0.42, "rx": -1.25}],
		["iNook_3", 0.1, 3.9, S, {}], ["ivory", 2.1, 0.38, 0.35, {"up": 0.47}]],
	# The thralls': turnips, faggots, a broken bench; and behind the sacks an axe nobody has spoken of
	13: [["iNook_4", 3.9, 0.1, N, {}], ["sackPile", 1.0, 0.75, 0.2, {"r": 0.75}], ["basket", 0.45, 1.75, 0.0], ["basket", 0.55, 2.2, 0.8], ["bucket", 2.0, 0.4, 0.0], ["trough", 0.45, 3.1, W, {"r": 0.3}], ["iFood_3", 2.6, 0.2, N, {"up": 1.75}],
		["raidAxe", 0.25, 0.32, 0.9, {"up": 0.34, "rx": -0.18}]],
	# The other merchant's: ale and honey; somebody has slept here, with horn and cup
	15: [["barrel2", 0.6, 0.55, 0.2, {"r": 0.45}], ["barrel2", 1.5, 0.52, 1.3, {"r": 0.45}], ["barrel2", 2.4, 0.55, 2.6, {"r": 0.45}], ["barrel2", 0.55, 1.45, 0.7, {"r": 0.45, "s": 0.92}], ["barrel", 3.45, 0.55, 0.0, {"r": 0.38}],
		["beeSkeps", 3.55, 1.75, E, {"r": 0.5, "s": 0.85}], ["iFood_1", 1.9, 0.22, N, {"up": 2.05}], ["bucket", 0.4, 2.2, 0.0], ["rug", 0.95, 3.1, 0.12, {"s": 0.8}], ["sack", 0.5, 2.75, 1.4, {"rz": 1.64, "up": 0.2}], ["horn", 1.6, 3.35, 0.8, {}], ["cup", 1.45, 2.85, 0.0, {"up": 0.036, "rz": 1.5}]],
	# The fisherman's gear: nets, oars, rope; in the corner the dragon's head of a ship he does not talk about
	17: [["netRack", 0.75, 1.75, W, {"r": 0.4}], ["oar", 1.6, 0.3, 0.0, {"rx": -0.10}], ["oar", 1.75, 0.3, 0.06, {"rx": -0.10}], ["oar", 1.92, 0.3, -0.05, {"rx": -0.11}], ["crate2", 2.75, 0.5, 0.0, {"r": 0.5}], ["rope", 2.7, 0.55, 0.5, {"up": 0.48}],
		["barrel2", 3.5, 1.6, 0.6, {"r": 0.42}], ["rope", 3.5, 1.6, 2.0, {"up": 1.03}], ["netTangle", 0.95, 3.35, 0.3], ["spear", 3.75, 2.35, E, {"up": 0.86, "rx": -0.10}], ["spear", 3.75, 2.5, E, {"up": 0.86, "rx": -0.12}], ["dragonPost", 3.5, 0.55, -0.75, {"up": 0.03, "s": 0.66, "r": 0.35}]],
	# Torstensdal, under the wolves' mountain. Skins: one laced up to dry, furs on the chest, a wolf's and a bear's
	20: [["hideFrame", 0.42, 1.55, W, {"rx": -0.14, "r": 0.4}], ["chest", 1.9, 0.42, N, {"r": 0.45}], ["iFurs_3", 1.9, 0.45, N, {"up": 0.47}], ["barrel2", 3.45, 0.6, 1.0, {"r": 0.45}], ["leather", 3.55, 1.45, E, {}], ["leather", 3.55, 1.75, E, {}], ["leather", 3.55, 1.6, E, {"up": 0.12}],
		["brineTub", 0.75, 3.2, 1.2, {"r": 0.55}], ["wolfPelt", 3.82, 2.2, E, {"up": 1.5, "rx": 1.45, "s": 1.25}], ["antler", 2.9, 0.4, 0.4, {}], ["antler", 2.75, 0.5, 2.0, {"up": 0.02}], ["bearPelt", 1.2, 0.2, N, {"up": 1.75, "rx": 1.5, "s": 1.5}]],
	# Saltvik. Salt: baskets, bags, tubs, on its way out into the world
	22: [["saltBaskets", 0.85, 0.75, 0.3, {"r": 0.65}], ["saltBaskets", 0.8, 2.0, 1.7, {"r": 0.6}], ["brineTub", 3.2, 0.75, -2.4, {"r": 0.55}], ["chest", 2.05, 0.42, N, {"r": 0.45}], ["sack", 3.65, 1.75, 0.2, {"r": 0.25}], ["sack", 3.6, 2.2, 1.1, {"r": 0.25}],
		["saltBag", 1.85, 0.4, 0.3, {"up": 0.47}], ["saltBag", 2.1, 0.36, 0.0, {"up": 0.47}], ["saltBag", 2.32, 0.42, -0.4, {"up": 0.47}], ["basket", 0.5, 2.95, 0.0], ["iPlay", 0.95, 3.45, 2.6, {}]],
	# The other house's dairy and smoked meat; one of the cheeses is cut, and not only by people
	25: [["shelf", 1.1, 0.32, N, {"r": 0.4}], ["cheeses", 1.05, 0.34, N, {"up": 0.92}], ["cheeses", 2.55, 0.32, 0.03, {"up": 0.47}], ["bench", 2.55, 0.32, N, {"r": 0.35}], ["barrel", 3.5, 0.55, 0.0, {"r": 0.38}], ["bucket", 3.55, 1.25, 0.6], ["bucket", 3.45, 1.65, 2.0], ["stool", 3.0, 1.3, 0.0, {"r": 0.2}],
		["iFood_1", 0.2, 1.7, W, {"up": 1.95}], ["iFood_2", 0.2, 2.9, W, {"up": 1.95}], ["crate2", 0.6, 1.9, W, {"r": 0.5}], ["basket", 0.45, 2.85, 0.4], ["mouse", 2.78, 0.44, -0.6, {"up": 0.5}]],
	# Tangholm. Gamli's lean-to: fish and nets; and on the shelf three small ships he has carved, all alike but in size
	28: [["pole", 2.0, 0.8, 0.0], ["shelf", 0.32, 1.1, W, {"r": 0.4}], ["barrel2", 1.6, 0.6, 0.3, {"r": 0.45}], ["crate2", 2.7, 0.5, 0.0, {"r": 0.5}], ["netTangle", 0.95, 2.7, 0.8], ["oar", 0.28, 3.2, W, {"rx": -0.09}], ["rope", 2.7, 0.5, 0.4, {"up": 0.48}], ["basket", 3.5, 0.45, 0.0],
		["toyShip", 0.34, 0.72, W, {"up": 0.92, "s": 1.25}], ["toyShip", 0.34, 1.08, W, {"up": 0.92}], ["toyShip", 0.34, 1.38, W, {"up": 0.92, "s": 0.75}]],
	# The byres stand empty by day in summer, the cows are out. Brynjasmark's: three stalls; under the beam the swallows
	4: [["stallSide", 4.95, 1.9, E, {"walls": true}], ["stallSide", 4.95, 3.7, E, {"walls": true}], ["stallSide", 4.95, 5.5, E, {"walls": true}], ["trough", 5.7, 1.0, E, {}], ["trough", 5.7, 2.8, E, {}], ["trough", 5.7, 4.6, E, {}], ["iRush_1", 4.7, 1.0, W, {"s": 0.55}],
		["iRush_2", 4.6, 2.8, 0.2, {"s": 0.6}], ["iRush_1", 4.6, 4.6, 3.0, {"s": 0.6}], ["hayHeap", 1.35, 1.45, 0.4, {"r": 1.0, "up": -0.05}], ["iNook_2", 0.12, 7.88, S, {}], ["stool", 4.1, 2.5, 0.6, {}], ["bucket", 4.35, 2.95, 0.2, {}], ["barrel", 0.5, 3.6, 0.0, {"r": 0.38}], ["basket", 0.45, 4.3, 0.0], ["swallowNest", 3.0, 0.24, N, {"up": 2.35}]],
	# Dagnysnes': two stalls, and a hen lays away in the hay
	8: [["stallSide", 4.95, 1.8, E, {"walls": true}], ["stallSide", 4.95, 3.6, E, {"walls": true}], ["trough", 5.7, 0.9, E, {}], ["trough", 5.7, 2.7, E, {}], ["iRush_2", 4.6, 0.95, 0.0, {"s": 0.55}], ["iRush_1", 4.6, 2.7, 3.1, {"s": 0.58}], ["hayHeap", 1.35, 1.35, 0.2, {"r": 0.95, "up": -0.05}],
		["iNook_2", 0.12, 5.88, S, {}], ["stool", 4.0, 2.2, 0.0, {}], ["bucket", 0.45, 3.3, 0.0, {}], ["bucket", 0.55, 3.75, 1.0, {}], ["eggs", 2.02, 2.12, 0.3, {}]],
	# Saltvik's: goats and a cow; in the water of the trough a child's ship lies at anchor
	23: [["stallSide", 1.05, 2.0, W, {"walls": true}], ["stallSide", 1.05, 3.8, W, {"walls": true}], ["iRush_1", 1.3, 1.0, 0.3, {"s": 0.55}], ["iRush_2", 1.3, 2.9, 0.0, {"s": 0.55}], ["trough", 0.35, 1.0, W, {}], ["hayHeap", 4.65, 1.35, -0.3, {"r": 0.95, "up": -0.05}], ["stool", 2.0, 2.7, 0.0, {}],
		["bucket", 2.05, 3.1, 0.5, {}], ["iNook_2", 0.12, 5.88, S, {}], ["trough", 3.2, 0.45, N, {"r": 0.35, "water": true}], ["toyShip", 3.35, 0.45, 0.25, {"up": 0.19}]]}
const SMITHY := [["toolRail", 4.7, 0.3, N, {"up": 1.75}], ["ironSword", 4.55, 0.55, 1.45, {"up": 0.95, "rx": 1.57}], ["charPile", 0.95, 3.0, 0.5, {"r": 0.6, "s": 0.85}], ["basket", 0.6, 3.75, 0.3], ["sack", 0.55, 4.25, 0.5, {"r": 0.25}], ["ironBars", 5.4, 2.35, W, {"r": 0.35}],
	["grindstone", 4.75, 4.45, 0.35, {"r": 0.42}], ["spear", 5.6, 3.35, E, {"up": 0.86, "rx": -0.10}], ["spear", 5.6, 3.5, E, {"up": 0.86, "rx": -0.12}], ["spear", 5.6, 3.7, E, {"up": 0.86, "rx": -0.09}], ["woodpile", 0.6, 5.3, W, {"r": 0.55, "s": 0.8}], ["stool", 3.7, 1.0, 0.4, {}], ["bucket", 3.35, 0.5, 0.0, {}],
	["mould", 5.2, 0.5, 0.2, {"up": 0.93}]]

## A chest a guest may use, by the butcher's table of the first village (Spots: "guest"), beside the table where his bag fills up the first evening (Wayne, QA). Things keeps its own list of them: the steading's is the first.
static func _guest_chest() -> void:
	var at := Spots.at("guest")
	var yaw := Spots.yaw("guest")
	var y := Land.height(at.x, at.y)
	Things.put("chest", at.x, at.y, {"y": y - 0.03, "ry": yaw, "r": 0.45})
	Things.chests = Things.chests + [{"x": at.x, "z": at.y, "y": y, "a": yaw}]

## Called once by Things, when everything exported stands.
static func furnish() -> void:
	_guest_chest()
	if Waters.world: return      # its houses are furnished by the kit they are built of (tools/world/buildings.py); what follows belongs to the rooms of the world that has always stood
	var turned := false
	var rooms: Array = Data.home().rooms
	for i in rooms.size():
		var room: Dictionary = rooms[i]
		if not room.get("lot"): continue
		if room.lot.id == "boathouse":
			_boathouse(room, turned)
			turned = not turned
		elif HOLDS.has(i):
			_clear(room, ["crate2", "barrel2", "sackPile", "haystack_1", "trough"])
			_fill(room, HOLDS[i])
		elif room.lot.id == "smithy":
			_clear(room, ["forge"], 1)              # a second forge stood cold in the middle of the floor
			_fill(room, SMITHY)
		elif int(room.lot.m) == LOGS: _out_of_the_logs(room)

## What the browser version had set down there is taken away; the last `keep` of each kind stay.
static func _clear(room: Dictionary, names: Array, keep := 0) -> void:
	for n: String in names:
		var k: Things.Kind = Things.kinds[n]
		for g in range(k.first, k.first + k.n - keep):
			var at := Things.xf(g).origin
			if at.x < room.x0 or at.x > room.x1 or at.z < room.z0 or at.z > room.z1: continue
			Things.off[g] = 1
			if Things._solid_of.has(g): Things.drop_solid(Things._solid_of[g])

## How high one stands in it: on its boards (room.y is two centimetres over them), or on the trodden earth the game lays where it has none, eight over that. Until 2026-12-31 the eight
## were added in the houses of boards as well, and every tub in a store hung ten centimetres in the air.
static func _floor_of(room: Dictionary) -> float: return room.y + (-0.02 if room.lot.get("floor") else 0.08)

static func _fill(room: Dictionary, holds: Array) -> void:
	var floor_y := _floor_of(room)
	for q: Array in holds:
		var o: Dictionary = q[4].duplicate() if q.size() > 4 else {}
		var x: float = room.x0 + q[1]
		var z: float = room.z0 + q[2]
		o.merge({"y": floor_y + o.get("up", 0.0), "ry": q[3]})
		match q[0]:
			"pole": _fish_on_a_pole(x, floor_y + 2.35, z)
			"hangRow":                          # a row of them, heads down, along the wall
				for i in 4: Things.put(o.what, x, z + (i - 1.5) * 0.34, {"y": floor_y + 1.55, "ry": E, "rz": PI / 2, "s": 0.8})
			_:
				Things.put(q[0], x, z, o)
				if o.get("walls"): _stall_wall(x, z)
				if o.get("water"): _water(x, floor_y + 0.20, z)

## Stockfish by the tail, close together, on a pole from wall to wall.
static func _fish_on_a_pole(x: float, y: float, z: float) -> void:
	Things.put("bBeam_1", x, z, {"y": y, "sx": 1.76, "sy": 0.32, "sz": 0.32})
	for i in 13: Things.put("fishDried", x + (i - 6) * 0.27, z + 0.02, {"y": y - 0.27, "ry": PI / 2 + 0.2 * sin(i * 2.3), "rx": -PI / 2, "s": 0.95 + 0.12 * sin(i * 1.7)})

## A stall's side stops a man along its whole length.
static func _stall_wall(x: float, z: float) -> void:
	var y := Land.height(x, z)
	Things.add_wall([x - 1.0, z, x + 1.0, z, 0.14, y + 1.2, y - 0.5, 0])

static func _water(x: float, y: float, z: float) -> void:
	var g := MeshInstance3D.new()
	var m := PlaneMesh.new()
	m.size = Vector2(1.04, 0.28)
	var w := ShaderMaterial.new()
	w.shader = preload("res://shaders/trough.gdshader")
	m.material = w
	g.mesh = m
	g.position = Vector3(x, y, z)
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.visibility_range_end = 30.0
	Things.it.add_child(g)

## A boat up for the winter's work on two trestles, the way she lies or keel up to be tarred; nets, oars and stores along the walls.
static func _boathouse(room: Dictionary, keel_up: bool) -> void:
	var floor_y := _floor_of(room)
	var x := func(along: float) -> float: return room.x0 + along
	var z := func(across: float) -> float: return room.z0 + across
	var stand := func(n: String, along: float, across: float, turn := 0.0, o := {}) -> void:
		o.merge({"y": floor_y, "ry": turn})
		Things.put(n, x.call(along), z.call(across), o)
	for along: float in [1.9, 4.5]:      # the trestles: a beam on two short legs
		stand.call("bBeam_1", along, 1.75, PI / 2, {"y": floor_y + 0.42, "sx": 0.8})
		for across: float in [1.1, 2.4]: stand.call("bBeam_2", along, across, 0.0, {"y": floor_y + 0.16, "rz": PI / 2, "sx": 0.16})
	stand.call("rowboat", 3.2, 1.75, PI / 2, {"y": floor_y + (1.14 if keel_up else 0.71), "rz": PI if keel_up else 0.0})
	for along: float in [1.7, 3.2, 4.7]: Things.solid([x.call(along), z.call(1.75), 0.75, floor_y + 1.4, -99.0])
	stand.call("netRack", 9.25, 2.0, -PI / 2, {"r": 0.6})
	stand.call("netTangle", 8.2, 2.3, 0.7)
	for q: Array in [[6.7, 0.0], [7.0, 0.06], [7.35, -0.05]]: stand.call("oar", q[0], 0.62, q[1], {"rx": -0.16, "y": floor_y + 0.13})
	stand.call("barrel2", 0.75, 4.95, 0.4, {"r": 0.45})
	stand.call("barrel2", 0.8, 4.0, 2.1, {"r": 0.45, "s": 0.92})
	stand.call("crate2", 2.2, 5.2, 0.15, {"r": 0.6})
	stand.call("rope", 2.1, 5.1, 1.0, {"y": floor_y + 0.47})
	stand.call("sackPile", 9.0, 4.9, 2.4, {"r": 0.75})
	stand.call("workbench", 4.4, 5.35, PI, {"r": 0.7})
	stand.call("rope", 4.8, 5.3, 0.3, {"y": floor_y + 0.93, "s": 0.8})
	stand.call("choppingBlock", 5.7, 3.7, 0.8, {"r": 0.45})
	stand.call("sailcloth", 1.0, 0.7, 0.5, {"s": 1.5})
	stand.call("basket", 8.6, 0.6, 0.0)
	stand.call("iRush_1", 7.0, 4.4, 0.4)
	stand.call("iRush_2", 3.4, 3.7, 2.8)
	for i in 4: stand.call("timber", 5.9 + 0.02 * i, 0.55 + 0.19 * (i % 2), 0.04 * i, {"y": floor_y + 0.17 * (i / 2), "s": 1.0})

## His hangings, shield and tools were set for a wall of planks: they come in by the logs' thickness.
static func _out_of_the_logs(room: Dictionary) -> void:
	var middle := Vector2(room.x0 + room.x1, room.z0 + room.z1) / 2.0
	for n: String in ["iBand_1", "iBand_2", "iBand_3", "iTools", "roundShield_1", "roundShield_2", "roundShield_3"]:
		var k: Things.Kind = Things.kinds[n]
		for i in k.n:
			var at := Things.xf(k.first + i).origin
			if at.x < room.x0 or at.x > room.x1 or at.z < room.z0 or at.z > room.z1: continue
			var by_x := minf(at.x - room.x0, room.x1 - at.x) < minf(at.z - room.z0, room.z1 - at.z)
			var way := Vector2(signf(middle.x - at.x), 0) if by_x else Vector2(0, signf(middle.y - at.z))
			Things.raw[(k.first + i) * 16 + 9] += way.x * 0.2
			Things.raw[(k.first + i) * 16 + 11] += way.y * 0.2

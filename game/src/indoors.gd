class_name Indoors
extends Node3D
## What the exported insides lack (tools/export/home.js lays the rest out, as reference/browser3d/src/indoors.js has it):
## the boathouses stood empty, and what hangs on the walls of the one house of logs hung inside the logs.

const LOGS := 0        ## a lot's m: what its walls are of

## Called once by Things, when everything exported stands.
static func furnish() -> void:
	var turned := false
	for room: Dictionary in Data.home().rooms:
		if not room.get("lot"): continue
		if room.lot.id == "boathouse":
			_boathouse(room, turned)
			turned = not turned
		elif int(room.lot.m) == LOGS: _out_of_the_logs(room)

## A boat up for the winter's work on two trestles, the way she lies or keel up to be tarred; nets, oars and stores along the walls.
static func _boathouse(room: Dictionary, keel_up: bool) -> void:
	var floor_y: float = room.y + 0.08
	var x := func(along: float) -> float: return room.x0 + along
	var z := func(across: float) -> float: return room.z0 + across
	var stand := func(n: String, along: float, across: float, turn := 0.0, o := {}) -> void:
		o.merge({"y": floor_y, "ry": turn})
		Things.put(n, x.call(along), z.call(across), o)
	for along: float in [1.9, 4.5]:      # the trestles: a beam on two short legs
		stand.call("bBeam_1", along, 1.75, PI / 2, {"y": floor_y + 0.42, "sx": 0.8})
		for across: float in [1.1, 2.4]: stand.call("bBeam_2", along, across, 0.0, {"y": floor_y + 0.16, "rz": PI / 2, "sx": 0.16})
	stand.call("rowboat", 3.2, 1.75, PI / 2, {"y": floor_y + (1.14 if keel_up else 0.78), "rz": PI if keel_up else 0.0})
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

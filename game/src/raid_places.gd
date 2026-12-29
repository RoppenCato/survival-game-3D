class_name RaidPlaces
extends RefCounted
## The guarded places as plain data: what stands there, who guards it, what it has. Names are Lorne, LD's (game/text/waters.json, places). All lengths in metres from the middle of the place; z grows to the south.
##   shore [across, along]: how far the land reaches; level: how high its flat lies; hills [[x, z, r, high]]
##   houses [[which of home water's rooms it is built after, x, z]]: every one is entered from the south (Robin, 2026-11-15)
##   men [{k: kind, x, z, face, round, asleep}], night: the same by night, if they stand otherwise; plan: hunt, hall, gate, with gather [x, z]
##   chests [{x, z, label, in: {it: n}, hidden}]: small things for the bag; great [[RaidLoot.GREAT, x, z, turn]]: what is carried to the ship
##   woods: how many trees; clear [[x, z, r]]: where none stand; land [x, z, face]: where his ship lies; back [x, z, face]: how he comes by land
const ALL := {
	"skarvey": {"rung": 1, "side": 192, "shore": [58.0, 50.0], "level": 1.9, "seed": 3,
		"hills": [[-26.0, -20.0, 22.0, 4.5]],
		"houses": [[27, 6.0, -8.0], [1, -4.5, -11.0]],
		"woods": 34, "clear": [[4.0, -4.0, 17.0], [0.0, 30.0, 12.0]],
		"land": [0.0, 41.0, PI], "back": [-34.0, 14.0, 2.0],
		"plan": "hunt", "wealth": 12, "fits": 0,
		"chests": [{"x": 8.0, "z": -10.5, "label": "Open the chest", "in": {"silver": 3, "leather": 2}}],
		"great": [["barrel", -3.4, -9.6, 0.4]],
		"men": [{"k": "axeman", "x": 2.0, "z": 2.0, "face": 0.3, "round": [[2.0, 2.0], [-8.0, -3.0], [13.0, -2.0]]}],
		"night": [{"k": "axeman", "x": 5.0, "z": 0.0, "face": 0.0}]},
}

static func of(id: String) -> Dictionary: return ALL.get(id, ALL.skarvey)
static func ids() -> Array:
	var L := ALL.keys()
	L.sort_custom(func(a: String, b: String) -> bool: return ALL[a].rung < ALL[b].rung)
	return L

static func name_of(id: String) -> String: return Text.file("waters").get("places", {}).get(id, {}).get("name", id)

class_name RaidPlaces
extends RefCounted
## The guarded places as plain data. Where they stand and what their rows hold is the water's own (tools/world/south_raids.py writes water.json, "raids"); here is what is mine to add to them, and
## how they are looked up. All lengths in metres from the middle of the place (`at`), z grows to the south.
##   rung, wealth, fits: how large it is, what it is worth, how many fellows it is meant for
##   men [{k: kind, x, z, face, round, asleep, tower, horn, name}], night: by night; folk, folk_night: those who do not guard it; plan: hunt, hall, gate, with gather [x, z]; line [x, z, face, n]: a shield wall
##   chests [{x, z, label, in: {it: n}, hidden}]: small things for the bag; great [[RaidLoot.GREAT, x, z, turn]]: what is carried to the ship; bars [x, z, bar or lock, "night"]: doors
##   small: the gate whose bar a blade can work up from without (WaysIn);
##   walls, gates, towers: src/raid_wall.gd; hill {after, at, men}: who comes over the hill so long after the cry; land [x, z, face]: where his ship lies; back: how he comes by land; refuge: where they run
##   rare [chest, chance]: a piece of RARE lies in it now and then; jarl: the chest with the jarl's own clothes; on_chief: what is his who leads them, and is taken from him where he lies
##   chest_in, folk_at: another content for chest number i, another place and round for one of its people;  high [[kind, x, z, face]]: who stands on a walk of its walls (the first by night too);  dogs [[x, z, face]]; hoard [silver, in how many hiding places]: rolled anew every time

const WATER := "south"            ## where they are

const MORE := {
	"skarvey": {"hoard": [2, 1]},
	"skarvik": {"hoard": [4, 2]},
	# "dogs over its silver" (Lorne, LD)
	"alderholt": {"rare": [0, 0.2], "folk_at": {1: [-15.0, 14.0, [[-15.0, 14.0], [-9.0, 8.0], [2.0, 9.0]]]}, "dogs": [[10.5, -4.4, 0.4], [6.4, -3.0, 0.0]], "hoard": [5, 2], "sheep": [[-9.0, 27.0], [-3.0, 34.0], [4.0, 30.0], [6.0, 38.0], [-6.0, 39.0], [0.0, 41.0]]},
	"kirkholm": {"hoard": [5, 1], "chest_in": {0: {"silver": 6}}, "great": [["cross", 9.2, -4.2, 1.57]]},
	# "two men and a horn"
	"havrestad": {"rare": [0, 0.35], "horn": ["spearman"], "dogs": [[-8.0, 2.0, 0.4]], "hoard": [10, 3], "chief": "asser"},
	"torgnes": {"rare": [0, 0.45], "horn": ["archer"], "dogs": [[13.0, 8.0, 2.4]], "hoard": [9, 3], "chief": "frode"},
	"vesterborg": {"small": [62.1, 16.6], "slip": [-43.9, 18.9, -38.0, 15.2], "horn": ["spearman", "archer"], "dogs": [[8.0, -20.0, 0.0], [-14.0, -34.0, 2.0]], "hoard": [26, 6], "chief": "hemming", "high": [["archer", -4.6, 56.35, 0.0], ["archer", 3.45, 56.75, 0.0]], "jarl": 0, "on_chief": {"jarlSword": 1, "jarlHelm": 1}}}

const RARE := ["spectacleHelm", "waveSword", "crestedHelm"]
const JARLS := {"jarlCoat": 1, "jarlCloak": 1}

static var _rows := {}

static func rows() -> Dictionary:
	if Waters.it.has("raids"): return Waters.it.raids
	if _rows.is_empty(): _rows = Waters.about(WATER).get("raids", {})
	return _rows

static func ids() -> Array:
	var L := rows().keys()
	L.sort_custom(func(a: String, b: String) -> bool: return rows()[a].rung < rows()[b].rung)
	return L

static func of(id: String) -> Dictionary:
	var P: Dictionary = rows()[id].duplicate(true)
	var m: Dictionary = MORE.get(id, {})
	for k: String in m:
		match k:
			"great": P.great = P.great + m.great
			"chest_in": for i: int in m[k]: P.chests[i]["in"] = m[k][i].duplicate()
			"folk_at": for i: int in m[k]: P.folk[i].merge({"x": m[k][i][0], "z": m[k][i][1], "round": m[k][i][2]}, true)
			"high":
				for q: Array in m[k]: P.men.append({"k": q[0], "x": q[1], "z": q[2], "face": q[3], "tower": true})
				P.night.append({"k": m[k][0][0], "x": m[k][0][1], "z": m[k][0][2], "face": m[k][0][3], "tower": true})
			_: P[k] = m[k]
	return P

static func middle(id: String) -> Vector2: return Vector2(rows()[id].at[0], rows()[id].at[1])
static func name_of(id: String) -> String: return Text.file("waters").get("places", {}).get(id, {}).get("name", id)
static func under(id: String) -> String: return Text.file("waters").get("places", {}).get(id, {}).get("under", "")

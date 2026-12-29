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
##   porters: which of its men by day have only a cudgel; away: which of those by night are not there;  chest_in, folk_at: another content for chest number i, another place and round for one of its people;  high [[kind, x, z, face]]: who stands on a walk of its walls (the first, and those with true, by night too);  dogs [[x, z, face]]; hoard [silver, in how many hiding places]: rolled anew every time

const WATER := "south"            ## where they are

const MORE := {
	"skarvey": {"hoard": [2, 1]},
	# a purse on the table by the fire, for a first timid raid (Wayne, QA: two barrels of fish pay for no blade)
	"skarvik": {"hoard": [4, 2], "wealth": 40, "also": [{"x": 8.30, "z": -13.05, "label": "Take the purse", "in": {"silver": 5}, "shape": "purse", "on": true}]},
	# "dogs over its silver" (Lorne, LD)
	"alderholt": {"rare": [0, 0.2], "folk_at": {1: [-15.0, 14.0, [[-15.0, 14.0], [-9.0, 8.0], [2.0, 9.0]]]}, "dogs": [[10.5, -4.4, 0.4], [6.4, -3.0, 0.0]], "hoard": [5, 2], "sheep": [[-9.0, 27.0], [-3.0, 34.0], [4.0, 30.0], [6.0, 38.0], [-6.0, 39.0], [0.0, 41.0]]},
	"kirkholm": {"hoard": [5, 1], "chest_in": {0: {"silver": 6}}, "great": [["cross", 9.28, -4.4, 1.57]]},
	# "two men and a horn"
	"havrestad": {"rare": [0, 0.35], "horn": ["spearman"], "dogs": [[-8.0, 2.0, 0.4]], "hoard": [10, 3], "chief": "asser"},
	# eight of its eleven were awake at midnight and all of them fighting men. Two carry bales by day and have cudgels, two are away by night
	"torgnes": {"porters": [6, 9], "away": [9, 10], "rare": [0, 0.45], "horn": ["archer"], "dogs": [[13.0, 8.0, 2.4]], "hoard": [9, 3], "chief": "frode"},
	"vesterborg": {"small": [62.1, 16.6], "slip": [-43.9, 18.9, -38.0, 15.2], "horn": ["spearman", "archer"], "dogs": [[8.0, -20.0, 0.0], [-14.0, -34.0, 2.0]], "hoard": [26, 6], "chief": "hemming", "high": [["archer", -4.6, 56.35, 0.0], ["archer", 3.45, 56.75, 0.0], ["spearman", -60.6, 33.4, -1.07], ["spearman", 55.5, -15.2, 1.84, true]], "jarl": 0, "on_chief": {"jarlSword": 1, "jarlHelm": 1}}}

const RARE := ["spectacleHelm", "waveSword", "crestedHelm"]
const JARLS := {"jarlCoat": 1, "jarlCloak": 1}

## In the game itself the hut on Skarvey is Skarvik's: he is sent to Skarvik, and the hut's beach is the first he comes to (Wayne, QA: "the first landing is easily the wrong one"). Tried from the start screen it is a raid of its own.
const PART_OF := {"skarvey": "skarvik"}

## The same place with what lies under it.
static func whole(id: String) -> Dictionary:
	var P := of(id)
	for k: String in PART_OF:
		if PART_OF[k] != id or not rows().has(k): continue
		var q := of(k)
		var o := middle(k) - middle(id)
		for list: String in ["men", "night", "folk", "folk_night", "chests"]:
			for m: Dictionary in q[list]:
				m.x += o.x
				m.z += o.y
				if m.has("round"): m.round = m.round.map(func(a: Array) -> Array: return [a[0] + o.x, a[1] + o.y])
				P[list].append(m)
		for g: Array in q.great: P.great.append([g[0], g[1] + o.x, g[2] + o.y, g[3]])
		for b: Array in q.bars: P.bars.append([b[0] + o.x, b[1] + o.y] + b.slice(2))
		for a: Array in q.refuge: P.refuge.append([a[0] + o.x, a[1] + o.y])
	return P

static var _rows := {}

## How many a place is meant for, where the south's data says otherwise: at Torgnes six were beaten off every other time, eight came home nine times of nine with more than half of it (tests/raid_plays.gd).
const FITS := {"torgnes": 8}

static func rows() -> Dictionary:
	if _rows.is_empty() and not Waters.it.has("raids"): _rows = Waters.about(WATER).get("raids", {})
	var R: Dictionary = Waters.it.get("raids", _rows)
	for id: String in FITS: if R.has(id): R[id].fits = FITS[id]
	return R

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
			"also": P.chests = P.chests + m.also
			"chest_in": for i: int in m[k]: P.chests[i]["in"] = m[k][i].duplicate()
			"porters": for i: int in m[k]: P.men[i].k = "farmer"
			"away": P.night = range(P.night.size()).filter(func(i: int) -> bool: return not i in m.away).map(func(i: int) -> Dictionary: return P.night[i])
			"folk_at": for i: int in m[k]: P.folk[i].merge({"x": m[k][i][0], "z": m[k][i][1], "round": m[k][i][2]}, true)
			"high":
				for q: Array in m[k]:
					P.men.append({"k": q[0], "x": q[1], "z": q[2], "face": q[3], "tower": true})
					if is_same(q, m[k][0]) or q.size() > 4: P.night.append(P.men[-1].duplicate())
			_: P[k] = m[k]
	return P

static func middle(id: String) -> Vector2: return Vector2(rows()[id].at[0], rows()[id].at[1])
static func name_of(id: String) -> String: return Text.file("waters").get("places", {}).get(id, {}).get("name", id)
static func under(id: String) -> String: return Text.file("waters").get("places", {}).get(id, {}).get("under", "")

class_name Spots
extends RefCounted
## Where the parts of home water lie in the world that stands, and what its places are called there (Robin, 2027-01-01: "the idea of the 3d survival game is also for the world to be generated, so it feels fresh every
## playthrough"; how it is done is mine: docs/generated-home.md). No script knows a point of home water's map or the name of a place in it: it asks here. What is the same in every world is which part a land and a village
## play, by their numbers (lands 0 to 10, villages 0 to 5), and the steading's own ground. data/spots.json is written by tools/world/spots.py for the world that has always stood, by tools/world/home.py for one out of a number.

## The keys of the names, by a village's number and by a land's: that land's own name, or its village's.
const VILLAGE := ["brynjasmark", "dagnysnes", "torstensdal", "saltvik", "ulfarstad", "tangholm"]
const LAND := {0: "thorgunnastad", 1: "brynjasmark", 2: "saltvik", 3: "ulfarstad", 4: "almey", 5: "torsey", 6: "hvalsey", 7: "ravnsey", 8: "selsholm", 9: "svanesey", 10: "tangholm"}
## What the texts call them, which is what they are called in the world that has always stood.
const KNOWN := {"brynjasmark": "Brynjasmark", "dagnysnes": "Dagnysnes", "torstensdal": "Torstensdal", "saltvik": "Saltvik", "ulfarstad": "Ulfarstad", "tangholm": "Tangholm", "almey": "Almey", "torsey": "Furuholm",
	"hvalsey": "Hvalsey", "ravnsey": "Ravnsey", "selsholm": "Selsholm", "svanesey": "Svanesey"}
## What lies beyond all land: where a part is asked for in a water that has none.
const NOWHERE := Vector2(1e7, 1e7)

static var _d := {}
static var _of := "-"

static func _all() -> Dictionary:
	if _of != Waters.world:
		_of = Waters.world
		_d = JSON.parse_string(FileAccess.get_file_as_string(Waters.path("spots.json", Waters.HOME)))
	return _d

## A part's place: "jetty", "yard", "reeds", "reeds_from", "guest", "second" (docs/generated-home.md). Far away where home water does not stand.
static func at(k: String) -> Vector2:
	if not Waters.at_home(): return NOWHERE
	var q: Array = _all().at[k]
	return Vector2(q[0], q[1])

## And which way one looks there, where that is said.
static func yaw(k: String) -> float: return _all().at[k][2]

## What a place or an island is called in this world, by its key.
static func name_(k: String) -> String: return _all().names.get(k, "")

## Which of these a village is: "saltvik". Those of other waters have a key of their own.
static func key(p: Dictionary) -> String:
	if p.has("key"): return p.key
	var i := int(p.get("i", -1))
	return VILLAGE[i] if Waters.at_home() and i >= 0 and i < VILLAGE.size() else str(p.get("name", ""))

## Which way it lies from the first village: "north-west".
static func way(k: String) -> String: return _all().get("way", {}).get(k, "out there")

## The words of a file of game/text as this world has them: every place by the name it has here ("Saltvik", as Lorne, LD writes it, is another word in another world), and {way:saltvik} the way there.
static func told(s: String) -> String:
	if Waters.world:
		var n := 0
		for k: String in KNOWN:
			s = s.replace(KNOWN[k], "<%d>" % n)
			n += 1
		n = 0
		for k: String in KNOWN:
			s = s.replace("<%d>" % n, name_(k))
			n += 1
	var i := s.find("{way:")
	while i >= 0:
		var j := s.find("}", i)
		s = s.left(i) + way(s.substr(i + 5, j - i - 5)) + s.substr(j + 1)
		i = s.find("{way:", i)
	return s

static func beasts() -> Dictionary: return _all().beasts
static func skerries() -> Array: return _all().skerries
static func is_() -> Dictionary: return _all()["is"]

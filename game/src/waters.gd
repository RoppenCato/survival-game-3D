class_name Waters
extends RefCounted
## Which water stands: home water, the south's, the north's, or a ground to try things on. Each is a world of its own in the same kinds of files; one of them is loaded at a time (docs/state/waters.md).
## What is a water's own is in data/<water>/ (home water's lies where it always lay: its lands in data/, its things in data/home/); `path` is the one place that knows.
## Waters.it is what a water is like in plain data: its weather, light, beasts, people, sounds (data/<water>/water.json, written by tools/world/water.py). Whoever needs a place asks here, and is still where there is none.

const HOME := "home"
const DIR := "res://data/"
const OWN := ["fell.bin", "info.json", "far.bin", "squares.json", "home.json", "things.bin", "cave.res", "water.json", "heights.json"]      ## and land<n>_*.bin
const AT_HOME := ["home.json", "things.bin"]                                                                    ## these of home water's lie in data/home/

## What home water is, in the same words as the others' water.json; and what holds for a water that does not say.
const IS := {
	"id": HOME, "way": [0, 0],                                  ## which way it lies from home water: x east, z south
	"next": {"south": "south", "north": "north"},               ## what one comes to past its edge, by the way one sails: north, south, east, west
	"heart": [0, 0], "reach": [0, 0],                           ## the middle of its map and how far it goes each way: home water's own, with the next two, is the world's (Spots.is_)
	"chart": [0, 0, 2048], "seen": [0, 0, 2048],                ## the map's sheet and what of it he can come to see: a corner and how wide (ui/chart.gd)
	"eye": [0, 0],                                              ## where the start screen looks on from
	"season": "",                                               ## the one season it always has; "": the year goes round as he turns it
	"weather": {},                                              ## {season: [[kind, share], ...]} where it has other weather than home water (weather.gd, YEAR)
	"sun": 1.0,                                                 ## how high the sun climbs: under one, long shadows all day
	"blue": 0.0, "warm": 0.0,                                   ## the light: a dusk in the middle of the day, or the south's gold; 0 to 1
	"haze": 1.0,                                                ## how thick the air is beside home water's: under one, what lies far off stands clearer
	"smoke": 0.42,                                              ## how bright smoke is by night beside the day's: at one it shone like a lamp against the sky
	"snow": 0.0,                                                ## snow that lies whatever the season, 0 to 1
	"sea_ice": true, "wind": 1.0,                               ## whether its sea freezes when it is winter there; how hard it blows beside home water
	"fells": 22.0,                                              ## so high over the sea it sounds like the fells (ears.gd); the mountain's music begins eighteen metres further up
	"region": HOME,                                             ## whose music it has (Snd.region)
	"beasts": {}, "packs": [], "people": {}, "skerries": [],    ## {kind: [[island, how many], ...]}; the islands where wolves hunt by night; who lives where (people); low rocks at sea (skerry.gd, AT)
	"marks": {}}                                                ## {key: [x, z, how near, 1 if in the cave]}: spots with a name in game/text/waters.json that are no village (ch2.gd)

static var now := HOME
static var it: Dictionary = IS
## Which home water there is: "" the one that has always stood, "7" the one made out of that number (docs/generated-home.md; data/home7/). A save keeps its own; everything of the south's and the north's is the same in all.
static var world := ""

static func at_home() -> bool: return now == HOME

static func is_own(file: String) -> bool: return file in OWN or file.begins_with("land") and file.ends_with(".bin")

## Where a file of a water lies.
static func path(file: String, w := now) -> String:
	if w == HOME:
		if world and file != "cave.res": return "%shome%s/%s" % [DIR, world, file]      # the cave within is the same in every world
		return DIR + ("home/" if file in AT_HOME else "") + file
	return "%s%s/%s" % [DIR, w, file]

## Whether there is such a water.
static func there(w: String) -> bool: return FileAccess.file_exists(path("info.json.gz", w))

## From here on everything is read from this water. Called before anything of the world is (Main._ready).
static func stand(w: String, world_ := "") -> void:
	if world != world_:      # other places, with other names
		world = world_
		Tasks._known.clear()
		Pages._all = []
		Pages._known_at = []
		UiPlates.forget()
		Critters._tips_of = ""
	Whither._water = ""
	now = w if there(w) else HOME
	it = about(now)
	Data.forget()
	Ears.forget()
	Snd.region = it.get("region", now)

static func about(w: String) -> Dictionary:
	var o: Dictionary = IS.duplicate()
	if w == HOME:
		o.merge(Spots.is_(), true)
		return o
	for k in ["people", "beasts", "next", "marks"]: o[k] = {}
	o.region = w
	o.erase("seen")
	o.merge(JSON.parse_string(FileAccess.get_file_as_string(path("water.json", w))), true)
	if not o.has("seen"): o.seen = o.chart
	return o

## Its name on the map, and the smaller line under it.
static func title(w := now) -> String: return Text.file("waters").waters.get(w, {}).get("name", about(w).get("name", w.capitalize()))
static func under(w := now) -> String: return Text.file("waters").waters.get(w, {}).get("under", about(w).get("under", ""))

## Those he knows of: [[water, whether he has been there], ...], home water first. Of the ones next to home water folk speak once his ship is built.
static func known() -> Array:
	var S := Play.S
	var o := [[HOME, true]]
	var L: Array = Text.file("waters").waters.keys()
	for w: String in S.places.keys() + [now]: if not L.has(w): L.append(w)
	for w: String in L:
		if w == HOME or not there(w): continue
		var been: bool = w == now or S.places.has(w)
		if been or S.did.has("heard:" + w) or S.c1.get("sailed") or S.c1.get("ship", {}).get("n", 0) >= 3: o.append([w, been])
	return o

## He has heard of it from somebody.
static func hear(w: String) -> void: Play.S.did["heard:" + w] = 1

# ---------------------------------------------------------------- the year, the weather and the light

static func season(of_year: String) -> String: return it.season if it.season else of_year

static func year(of_year: String, kinds: Dictionary) -> Array: return it.weather.get(of_year, kinds.get(of_year, kinds.summer))

## The blue of a day without a sun over the hills: soft light from a great cold sky, warm only low down where the sun is. In the order of Sky3.KEYS.
const BLUE := ["#ffbf92", 1.75, "#86a6ea", "#5a70a4", 1.42, 0.30, 0.10, "#26437f", "#8397c6", "#5f78ae", 0.0021, "#93a6d6", 0.10, "#ffc79c", "#ffa878", 0.70, "#5a70a8"]
const GOLD := Vector3(1.07, 1.0, 0.86)
static var _blue := {}

## The hand a water has on the light of the hour (L, from Sky3.at), before the weather's.
static func light(L: Dictionary) -> void:
	if it.blue > 0.0:
		if _blue.is_empty():
			for i in Sky3.KEYS.size(): _blue[Sky3.KEYS[i]] = Sky3.hex(BLUE[i]) if BLUE[i] is String else float(BLUE[i])
		var k: float = it.blue * (1.0 - L.n)
		var si: float = L.si
		for q: String in Sky3.KEYS: L[q] = lerp(L[q], _blue[q], k)
		L.si = minf(L.si, si)      # a sun that is down stays down
	L.f *= it.haze
	if it.warm > 0.0:
		var g := Vector3.ONE.lerp(GOLD, it.warm * (1.0 - L.n))
		for q in ["s", "hor", "gl", "wh", "g"]: L[q] *= g

# ---------------------------------------------------------------- who and what lives there

## Who lives at its place i: [[name, calling, woman, more], ...] (folk.gd; more: {home: the number of a lot, look: {...}}).
static func people(i: int) -> Array: return it.people.get(str(i), []) + Hird.waiting(i)

## Home water's own: the steading, Arnor, the first quests' places. null or nothing elsewhere.
static func fire_of_home() -> bool: return now == HOME and Things.fire != null

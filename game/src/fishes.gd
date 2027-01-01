class_name Fishes
extends RefCounted
## Which fish there are: where each stands, when it bites, how long it grows, how it fights; and what he has had of them (Play.S.fish). Plain numbers, after true Nordic waters bent for play
## (docs/reference-fishing.md, C); all mine and unfelt. How they look: src/fish_shape.gd. What folk say of each: line.fish.<kind> in game/text/lines.json. How they stand in the water: src/shoals.gd.

const ORDER := ["perch", "herring", "pike", "flounder", "cod", "garfish", "trout", "eel", "whitefish", "turbot", "salmon", "char", "burbot", "ling"]

## cm: from the small one that bites to the one told of for years. stout: its weight is stout * cm * cm * cm / 100 000 kilos. at: how gladly it stands in each kind of water (Fishes.water). year: spring, summer, autumn, winter.
## day: at dawn, by day, at dusk, by night. rain, still: times as gladly in rain, on water without wind. bait: what it cannot leave alone. fight: Fish.FIGHT. heavy: how slowly it comes in. many: so many go together.
const KIND := {
	"perch": {"cm": [16, 47], "stout": 1.45, "at": {"reeds": 5.0, "stones": 4.0, "sand": 0.5, "lake": 5.0, "river": 0.8, "mouth": 2.0, "ice": 3.0}, "year": [1.0, 1.0, 1.0, 0.7], "day": [1.3, 1.0, 1.2, 0.3], "bait": "worm", "fight": "tugs", "heavy": 0.95, "many": [1, 4]},
	"herring": {"cm": [15, 31], "stout": 0.85, "at": {"stones": 1.4, "sand": 0.5, "deep": 4.0, "mouth": 0.4}, "year": [1.5, 0.7, 1.5, 0.3], "day": [1.2, 0.35, 2.2, 0.9], "bait": "", "fight": "light", "heavy": 1.05, "many": [6, 9]},
	"pike": {"cm": [42, 124], "stout": 0.72, "at": {"reeds": 3.4, "lake": 1.7, "river": 0.4, "mouth": 1.4, "ice": 0.5}, "year": [1.4, 0.9, 1.3, 0.8], "day": [1.6, 0.7, 1.6, 0.15], "still": 1.5, "bait": "perch", "fight": "rush", "heavy": 0.42, "many": [1, 1]},
	"flounder": {"cm": [19, 49], "stout": 1.15, "at": {"sand": 4.5, "mouth": 1.0, "stones": 0.3}, "year": [0.9, 1.3, 0.8, 0.0], "day": [1.0, 1.1, 1.0, 0.6], "bait": "worm", "fight": "bottom", "heavy": 0.72, "many": [1, 2]},
	"cod": {"cm": [30, 112], "stout": 1.0, "at": {"deep": 4.6, "stones": 1.1, "sand": 0.25, "ice": 0.8}, "year": [1.3, 0.8, 1.3, 1.4], "day": [1.1, 0.9, 1.1, 0.9], "rain": 1.4, "bait": "mussel", "fight": "weight", "heavy": 0.34, "many": [1, 2]},
	"garfish": {"cm": [45, 88], "stout": 0.17, "at": {"deep": 1.8, "stones": 0.8, "sand": 0.4}, "year": [1.6, 1.0, 0.1, 0.0], "day": [0.7, 1.4, 0.5, 0.0], "rain": 0.4, "bait": "herring", "fight": "leaps", "heavy": 0.56, "many": [1, 3]},
	"trout": {"cm": [24, 78], "stout": 1.12, "at": {"river": 5.0, "mouth": 2.2, "lake": 0.7, "stones": 0.35}, "year": [1.4, 0.8, 1.4, 0.4], "day": [1.4, 0.6, 1.7, 0.4], "rain": 1.8, "bait": "worm", "fight": "zigzag", "heavy": 0.56, "many": [1, 2]},
	"eel": {"cm": [38, 104], "stout": 0.17, "at": {"mouth": 2.4, "reeds": 1.2, "river": 1.2, "lake": 0.7}, "year": [0.4, 1.2, 1.5, 0.0], "day": [0.15, 0.04, 0.5, 3.0], "rain": 1.3, "bait": "worm", "fight": "bottom", "heavy": 0.52, "many": [1, 1]},
	"whitefish": {"cm": [24, 58], "stout": 0.95, "at": {"lake": 1.1, "ice": 0.9, "river": 0.3}, "year": [0.5, 0.35, 1.6, 0.8], "day": [0.8, 0.3, 0.9, 1.8], "bait": "", "fight": "light", "heavy": 0.90, "many": [2, 5]},
	"turbot": {"cm": [32, 79], "stout": 1.85, "at": {"sand": 0.65, "deep": 0.35}, "year": [1.0, 1.2, 0.5, 0.0], "day": [1.5, 0.9, 0.9, 0.3], "bait": "herring", "fight": "bottom", "heavy": 0.45, "many": [1, 1]},
	"salmon": {"cm": [58, 118], "stout": 1.05, "at": {"river": 0.9, "mouth": 1.1}, "year": [0.5, 1.4, 0.7, 0.0], "day": [1.7, 0.5, 1.6, 0.3], "rain": 1.7, "bait": "herring", "fight": "leaps", "heavy": 0.31, "many": [1, 1]},
	"char": {"cm": [24, 71], "stout": 1.0, "at": {"high": 3.0, "ice": 1.0}, "year": [1.3, 0.5, 1.4, 1.2], "day": [1.6, 0.8, 1.0, 0.4], "bait": "worm", "fight": "zigzag", "heavy": 0.52, "many": [1, 3]},
	"burbot": {"cm": [30, 82], "stout": 0.75, "at": {"ice": 3.0, "lake": 0.35, "high": 0.8}, "year": [0.2, 0.0, 0.3, 1.6], "day": [0.7, 0.4, 1.6, 1.8], "bait": "perch", "fight": "weight", "heavy": 0.45, "many": [1, 1]},
	"ling": {"cm": [62, 152], "stout": 0.55, "at": {"deep": 0.55, "ice": 0.25}, "year": [1.6, 0.7, 0.9, 1.2], "day": [1.0, 1.0, 1.0, 1.0], "bait": "herring", "fight": "weight", "heavy": 0.30, "many": [1, 1]}}

const DEEP := 3.0            ## so deep the bottom is not seen, and what lives there is another folk
const NORTH := -900.0        ## in home water no fish of the cold lakes; the north is a water of its own
const HIGH := 5.8            ## a lake so high up is a cold one

static func one(kind: String) -> Dictionary: return KIND.get(kind, KIND.perch)
static func title(kind: String) -> String: return kind.capitalize()
static func kilos(kind: String, cm: float) -> float: return float(one(kind).stout) * cm * cm * cm / 100000.0
## How long it is drawn: the small ones a little over their size, or nobody saw them at ten metres.
static func drawn(cm: float) -> float: return cm / 100.0 * lerpf(1.55, 1.10, clampf((cm - 20.0) / 70.0, 0.0, 1.0))

# ---------------------------------------------------------------- the water he fishes in

static var _reeds := {}            ## squares of 8 m: where reeds and water lilies stand
static var _rocks := {}
static var _mouths: Array[Vector2] = []
static var _built := -1

static func start() -> void:
	_reeds = {}
	_rocks = {}
	_mouths = []
	for n: String in Things.kinds:
		var into: Variant = _reeds if n.begins_with("reeds") or n.begins_with("lilyPads") else _rocks if n.begins_with("rock") or n.begins_with("boulder") else null
		if into == null: continue
		for i in Things.count(n):
			var at := Things.xf(Things.index(n, i)).origin
			var k := Vector2i(floori(at.x / 8.0), floori(at.z / 8.0))
			if not into.has(k): into[k] = []
			into[k].append(Vector2(at.x, at.z))
	for q: Dictionary in Land._water:
		if q.k == "river":
			var e: Array = q.pts[-1]
			_mouths.append(Vector2(e[0], e[1]))

static func _by(D: Dictionary, x: float, z: float, r: float) -> bool:
	var k := Vector2i(floori(x / 8.0), floori(z / 8.0))
	for i: int in [-1, 0, 1]:
		for j: int in [-1, 0, 1]:
			for q: Vector2 in D.get(k + Vector2i(i, j), []):
				if q.distance_squared_to(Vector2(x, z)) < r * r: return true
	return false

static func by_reeds(x: float, z: float, r := 4.5) -> bool: return _by(_reeds, x, z, r)

## A jetty's legs, a village's or his own.
static func by_pier(x: float, z: float) -> bool:
	for p: Dictionary in Village.places:
		if p.get("pier") and p.get("jetty"):
			var a := Vector2(p.jetty.root[0], p.jetty.root[1])
			if Geometry2D.get_closest_point_to_segment(Vector2(x, z), a, Vector2(p.pier.x, p.pier.z)).distance_to(Vector2(x, z)) < 4.0: return true
	return false

## What kind of water it is there: reeds, stones, sand, deep, lake, high (a cold lake), river, mouth; ice for a hole.
static func water(x: float, z: float, hole := false) -> String:
	if hole: return "ice"
	var y: Variant = Land.fresh(x, z)
	if y != null:
		if Land.stream(x, z).length() > 0.12: return "river"
		return "high" if Waters.now == "north" or float(y) > HIGH and Land.height(x, z) < float(y) - 1.4 else "reeds" if by_reeds(x, z) else "lake"
	for m in _mouths: if m.distance_squared_to(Vector2(x, z)) < 900.0: return "reeds" if by_reeds(x, z) else "mouth"
	if by_reeds(x, z): return "reeds"
	if Waves.depth(x, z) > DEEP: return "deep"
	return "stones" if by_pier(x, z) or _by(_rocks, x, z, 5.0) else "sand"

# ---------------------------------------------------------------- when

## The parts of the day as the fish have them: how much it is dawn, day, dusk and night.
static func hours(t: float) -> Array[float]:
	var dawn := smoothstep(3.3, 4.8, t) * (1.0 - smoothstep(8.2, 9.8, t))
	var dusk := smoothstep(16.8, 18.4, t) * (1.0 - smoothstep(21.6, 23.0, t))
	var night := clampf(1.0 - smoothstep(3.0, 4.4, t) + smoothstep(21.8, 23.2, t), 0.0, 1.0)
	return [dawn, clampf(1.0 - dawn - dusk - night, 0.0, 1.0), dusk, night]

## They bite best early and late.
static func good(t: float) -> bool: return t > 4.5 and t < 9.0 or t > 17.5 and t < 22.0

const YEAR := ["spring", "summer", "autumn", "winter"]

## How gladly each bites there now: {kind: weight}. bait: "worm", "perch" ... or "".
static func who(place: String, t: float, season: String, rain := 0.0, wind := 1.0, bait := "", where := "") -> Dictionary:
	var H := hours(t)
	var o := {}
	var eve := tonight()
	for k: String in ORDER:
		var K: Dictionary = KIND[k]
		var w: float = K.at.get(place, 0.0)
		if place == "high": w = maxf(w, float(K.at.get("lake", 0.0)) * 0.45)
		if w <= 0.0: continue
		w *= float(K.year[maxi(0, YEAR.find(season))])
		w *= H[0] * float(K.day[0]) + H[1] * float(K.day[1]) + H[2] * float(K.day[2]) + H[3] * float(K.day[3])
		w *= lerpf(1.0, float(K.get("rain", 1.0)), clampf(rain * 1.6, 0.0, 1.0)) * lerpf(float(K.get("still", 1.0)), 1.0, smoothstep(0.3, 0.9, wind))
		if bait and bait == K.bait: w *= 2.5
		if where and eve.place == where and eve.fish == k and t > 16.5: w *= 4.0      # what Gamli says of the evening is true
		if w > 0.004: o[k] = w
	return o

static func pick(W: Dictionary, r := -1.0) -> String:
	var sum := 0.0
	for k: String in W: sum += float(W[k])
	var at := (r if r >= 0.0 else randf()) * sum
	for k: String in W:
		at -= float(W[k])
		if at <= 0.0: return k
	return "perch"

## Who bites at that spot now.
static func bites(x: float, z: float, hole := false, bait := "", r := -1.0) -> String:
	var N := Sky3.now
	return pick(who(water(x, z, hole), Play.S.day.t, Sky3.season, N.get("rain", 0.0), N.get("wind", 1.0), bait, near_name(x, z)), r)

## How long it is: most of them small, a few large, and now and then one to tell of. After Long Gudrun was let go they are larger (Gudrun.luck).
static func size(kind: String, r := -1.0) -> float:
	var L: Array = one(kind).cm
	return snappedf(lerpf(L[0], L[1], pow(r if r >= 0.0 else randf(), 1.75 if Gudrun.luck() else 2.7)), 0.5)

## How many of the bag's fish it makes.
static func many(kilo: float) -> int: return 1 if kilo < 0.75 else 2 if kilo < 2.2 else 3 if kilo < 5.5 else 4

# ---------------------------------------------------------------- where, in words

## The village or the island a spot belongs to, for the book and for what Gamli says.
static func near_name(x: float, z: float) -> String:
	var best := ""
	var m := 130.0
	for p: Dictionary in Village.places:
		var d := Vector2(p.x - x, p.z - z).length()
		if p.get("pier"): d = minf(d, Vector2(p.pier.x - x, p.pier.z - z).length())
		if d < m:
			m = d
			best = p.name
	if best: return best
	var l := Land.land_at(x, z)
	return l.name if l and l.name else "the open sea"

## What bites where this evening, as Gamli tells it: another one every day, and true (who).
static func tonight() -> Dictionary:
	var day := int(Play.S.day.n) if Play.S else 1
	if _eve.get("day") == day and _eve.get("season") == Sky3.season: return _eve
	var L := []
	for p: Dictionary in Village.places:
		if not p.get("pier"): continue
		var w := water(p.pier.x + p.pier.dx * 5.0, p.pier.z + p.pier.dz * 5.0)
		for k: String in ORDER:
			var K: Dictionary = KIND[k]
			var u := float(K.at.get(w, 0.0)) * float(K.year[maxi(0, YEAR.find(Sky3.season))]) * float(K.day[2])
			if u > 0.35 and k != "ling": L.append({"fish": k, "place": p.name})
	_eve = {"fish": "herring", "place": Spots.name_("tangholm")} if L.is_empty() else (L[(day * 7 + 3) % L.size()] as Dictionary).duplicate()
	_eve.day = day
	_eve.season = Sky3.season
	return _eve
static var _eve := {}

# ---------------------------------------------------------------- what he has had

static func had(kind: String) -> Dictionary: return Play.S.fish.get(kind, {})
static func kinds() -> int: return Play.S.fish.size()

## Written down. "first": the first of its kind; "longest": longer than any before it; "": one more.
static func note(kind: String, cm: float, x: float, z: float) -> String:
	var o: Dictionary = had(kind)
	var first := o.is_empty()
	var more := not first and cm > float(o.cm)
	if first: o = {"n": 0, "cm": 0.0}
	o.n = int(o.n) + 1
	if first or more:
		o.cm = cm
		o.at = near_name(x, z)
		o.day = int(Play.S.day.n)
		o.season = Sky3.season
		o.hour = snappedf(Play.S.day.t, 0.1)
	Play.S.fish[kind] = o
	return "first" if first else "longest" if more else ""

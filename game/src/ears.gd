class_name Ears
extends RefCounted
## What is round him, told to `Snd` a few times a second: trees, the shore, running water, fires, the wind, the hour, walls and a roof; and which
## music holds. `Snd` makes the sound of the place out of it. In the cave the cave tells its own (cave.gd). How it stands: docs/state/sound.md.

const EVERY := 0.2             ## seconds between two times it listens
const FIRE := 11.0             ## a fire is heard this near, and a brook, and a lake's edge
const BROOK := 18.0
const LAKE := 9.0
const SHUT := 9.0              ## a wall within this shuts one side of him
const NEEDLES := ["pine", "oldPine", "spruce"]

## Music. The first number is where a place's song begins, the second where it ends: between them it stays as it is, so it never flips at an edge.
const VILLAGE := [3.0, 16.0]   ## metres outside its ground
const SONG := ["big", "hamlet"]                          ## which places have the village's song: no ruin, nor the fisherman alone on his island
const MOUNTAIN := [18.0, 10.0]                           ## metres over where the fells begin (Waters.it.fells), to come and to go
const SEA := [-28.0, -14.0]                              ## metres from the shore
const FIGHT := 25.0            ## what hunts him from further off than this is not yet a fight
const AFTER := 5.0             ## seconds the fight still counts when nothing hunts him any more (it has no music of its own: `Snd.FIGHT_MUSIC`)
const DEEP := ["whale", "great", "serpent"]              ## which of the shadows below have music (the big fish does not)

static var on := {}            ## the music that holds: "village", "mountain", "sea", "fight", "rite", "deep", "title"
static var _next := 0.0
static var _fought := -99.0
static var _fires := []        ## those that always burn: [place, how loud, the room it is in or null]

static func start() -> void:
	on = {}
	_next = 0.0
	_fought = -99.0
	_rustled = 0.0
	_calls = 8.0
	_startled = {}
	_fires = []
	for f: Dictionary in Village.fires: _fire(Vector3(f.x, f.y, f.z), 1.0 if f.get("big") else 0.7)
	if Things.fire: _fire(Vector3(Things.fire.x, Things.fire.y, Things.fire.z), 1.0)
	if Waters.at_home(): _fire(Vector3(0, 3.27, 12), 0.6)      # the steading's forge

static func _fire(at: Vector3, loud: float) -> void: _fires.append([at, loud, Houses.room_at(at.x, at.z)])

## On the world's clock, for the start screen too, where nothing else moves.
static func tick(_dt: float) -> void:
	if Snd.it == null or Main.it.clock < _next: return
	_next = Main.it.clock + EVERY
	var h: Hero = Main.it.hero
	_music(h)
	if Cave.inside(): return
	_farm(h)
	Snd.around(_round(h))

# ---- the place ----

static func _round(h: Hero) -> Dictionary:
	var N := Sky3.now
	var p := h.p
	var S: Dictionary = Play.S
	var coast := Land.coast(p.x, p.z)
	var aboard: bool = S.aboard > 0
	var e := {
		"night": N.night, "dusk": N.dusk, "season": Sky3.season, "rain": 1.0 if on.get("rite") else maxf(N.rain, N.snow),      # at the rite too birds and crickets are still
		"wind": clampf((N.wind - 0.3) / 1.8, 0.0, 1.0),
		"fells": clampf((p.y - Waters.it.fells) / 14.0, 0.0, 3.0),
		"shore": maxf(0.0, 1.0 - absf(coast) / 34.0) * (1.0 - Ice.calm(p.x, p.z)), "sea_at": _water_at(p, coast),
		"snow": N.lie, "ice": Ice.grown * clampf(1.0 - coast / 80.0, 0.0, 1.0), "trees": Wild.wood, "leafy": 1.0, "trees_at": [],
		"torch": h.torch_on and not h.swim, "aboard": aboard, "sail": 0.0, "inside": _shut_in(p), "cave": ""}
	if aboard:
		var b: Hull = Ship.at() if S.aboard == 3 else Boat.at()
		if b: e.sail = clampf(absf(b.v) / (9.6 if S.aboard == 3 else 5.0), 0.0, 1.0) * (1.0 if S.aboard == 3 else 0.6)
	_trees(e)
	_flames(e, p)
	_fresh(e, p)
	return e

## Of the trees near him how many have leaves, and where their tops are: birds sing from there.
static func _trees(e: Dictionary) -> void:
	var n := 0
	var leafy := 0
	for t: Array in Wild.trees:
		if t[2] > 34.0: continue
		n += 1
		if not t[3] in NEEDLES: leafy += 1
		if t[2] > 5.0 and e.trees_at.size() < 24: e.trees_at.append(t[0] + Vector3.UP * t[1] * 0.7)
	if n: e.leafy = float(leafy) / n * (0.0 if Sky3.season == "winter" else 1.0)

## The fire he hears best. Through a house's wall it is hardly heard.
static func _flames(e: Dictionary, p: Vector3) -> void:
	var best := 0.0
	var at: Variant = null
	var room: Variant = null
	var asked := false
	for f: Array in _fires:
		var d := p.distance_to(f[0])
		if d >= FIRE: continue
		if not asked:
			room = Houses.room_at(p.x, p.z)
			asked = true
		var k: float = (1.0 - d / FIRE) * f[1] * (1.0 if is_same(f[2], room) else 0.3)
		if k > best:
			best = k
			at = f[0]
	for f: Dictionary in Build.fires():
		var q := Vector3(f.x, f.y, f.z)
		var k := (1.0 - p.distance_to(q) / FIRE) * 0.9
		if k > best:
			best = k
			at = q
	e.fire = best
	e.fire_at = at

## Rivers and lakes.
static func _fresh(e: Dictionary, p: Vector3) -> void:
	e.brook = 0.0
	e.lake = 0.0
	e.brook_at = null
	e.lake_at = null
	var o := Vector2(p.x, p.z)
	for q: Dictionary in Land._water:
		if o.x < q.x0 - BROOK or o.x > q.x1 + BROOK or o.y < q.z0 - BROOK or o.y > q.z1 + BROOK: continue
		if q.k == "lake":
			var c := Vector2(q.x, q.z)
			var d := maxf(0.0, o.distance_to(c) - q.r)
			if d < LAKE:
				var to: Vector2 = o if d == 0.0 else c + (o - c).normalized() * q.r
				e.lake = maxf(e.lake, (1.0 - d / LAKE) * (1.0 - Ice.lakes))
				e.ice = maxf(e.ice, Ice.lakes)
				e.lake_at = Vector3(to.x, q.y, to.y)
			continue
		var P: Array = q.pts
		for i in P.size() - 1:
			if P[i][2] < 0.12: break      # from here on it is the sea
			var c := Geometry2D.get_closest_point_to_segment(o, Vector2(P[i][0], P[i][1]), Vector2(P[i + 1][0], P[i + 1][1]))
			var k: float = (1.0 - maxf(0.0, o.distance_to(c) - q.w) / BROOK) * minf(1.0, 0.45 + 0.28 * q.w)
			if k > e.brook:
				e.brook = k
				e.brook_at = Vector3(c.x, P[i][2], c.y)

## Where the nearest water of the sea is, near enough to be heard from there.
static func _water_at(p: Vector3, coast: float) -> Variant:
	if coast < 1.0 or coast > 34.0: return null
	var to := Vector2(Land.coast(p.x - 2.0, p.z) - Land.coast(p.x + 2.0, p.z), Land.coast(p.x, p.z - 2.0) - Land.coast(p.x, p.z + 2.0))
	if to.length() < 0.2: return null
	to = to.normalized() * coast
	return Vector3(p.x + to.x, 0.0, p.z + to.y)

## 1 with a roof over him and a wall on every side, a quarter under a bare roof.
static func _shut_in(p: Vector3) -> float:
	if Houses.room_at(p.x, p.z) != null: return 1.0
	if Build.ceiling(p.x, p.z, p.y) > 1e8: return 0.0
	var n := 0
	for d: Vector2 in [Vector2(SHUT, 0), Vector2(-SHUT, 0), Vector2(0, SHUT), Vector2(0, -SHUT)]:
		if Houses.between(p.x, p.z, p.x + d.x, p.z + d.y, p.y): n += 1
	return 0.25 + 0.1875 * n

# ---- the farm's beasts ----

const FARM := {"cow": 45.0, "sheep": 35.0, "goat": 35.0, "hen": 14.0}      ## from so far off, in metres, one of them may be heard
static var _calls := 8.0         ## the clock's time of the next call
static var _startled := {}       ## a beast -> when it last cried out

## Each has a pitch of its own, and keeps it.
static func voice(b: Foe) -> float: return 0.9 + 0.22 * fposmod(b.hx * 0.371 + b.hz * 0.617, 1.0)

## Now and then one of those near him says something, softly, from where it stands. At night they sleep, and in a storm they stand still.
static func _farm(h: Hero) -> void:
	var now: float = Main.it.clock
	if now < _calls: return
	_calls = now + randf_range(12.0, 34.0)
	if Sky3.now.night > 0.6 or Sky3.now.rain > 0.8 or Ch1.riting(): return
	var near := Beasts.list.filter(func(b): return FARM.has(b.k) and b.alive and not b.held and b.calm() and b.p.distance_to(h.p) < FARM[b.k])
	if near.is_empty(): return
	var b: Foe = near.pick_random()
	Snd.at(b.k, b.p + Vector3(0, b.K.tall * 0.8, 0), randf_range(0.4, 0.75) * (1.0 - 0.6 * Sky3.now.dusk), voice(b))

## Struck, or run at: one short cry, and not again at once.
static func startled(b: Foe) -> void:
	var now: float = Main.it.clock
	if now - float(_startled.get(b, -9.0)) < 1.5: return
	_startled[b] = now
	Snd.at(b.k + "_start", b.p + Vector3(0, b.K.tall * 0.8, 0), 1.0, voice(b))

# ---- what his feet are on ----

## For `Snd.step`. deck: he stands on boards laid over the ground.
static func ground(h: Hero, deck: bool) -> String:
	var p := h.p
	if Cave.inside():
		if Cave.on_bridge(p): return "wood"
		var lies: float = Cave.it.small.puddle(p.x, p.z)
		if not is_nan(lies) and p.y < lies + 0.2: return "water"
		return "gravel" if p.y < Cave.AT.y + Cave.ABYSS else "rock"
	if Frost.top(p.x, p.z, p.y + 0.1) > Land.height(p.x, p.z): return "snow"      # the winter's ice
	if deck or Hero._boards(p.x, p.z) > 0.0: return "wood"
	if h.wet > 0.04: return "water"
	if Sky3.now.lie > 0.4: return "snow"
	if Skerry.under(p.x, p.z): return "rock"
	var c := Land.coast(p.x, p.z)
	if c < 1.6: return "wetsand"
	if c < 5.6: return "sand"
	var k := Land.kind_at(p.x, p.z)
	if k == "gravel": return "gravel"
	if k == "earth" and Sky3.now.wet > 0.6: return "mud"
	return "rock" if Land.normal(p.x, p.z).y < 0.78 else "grass"

static var _rustled := 0.0

## A plant he goes through (brush.gd tells of each as it begins to bend): one rustle, not one for every twig.
static func brushed(q: Brush.Plant, him: Vector3, v: Vector2) -> void:
	var fast := v.length()
	if fast < 0.8 or q.tall < 0.35 or Main.it.clock < _rustled or q.at.distance_to(Vector2(him.x, him.z)) > q.wide + 0.3: return
	_rustled = Main.it.clock + 0.5
	Snd.say("bush", clampf(0.12 + 0.06 * fast, 0.0, 0.5) * minf(1.0, q.tall) * (0.5 if Fight.sneaking() else 1.0) * (1.0 - 0.45 * Sky3.now.lie))

# ---- the music ----

static func _music(h: Hero) -> void:
	var p := h.p
	var S: Dictionary = Play.S
	var out := not Cave.inside()
	var late: bool = Snd.it.hour == "night"      # the village sleeps, and the fells are dark: the night has its own song
	_hold("title", UI.is_open() == "title")
	_hold("rite", Ch1.riting())
	if hunted(): _fought = Main.it.clock
	_hold("fight", not h.down and Main.it.clock - _fought < (AFTER if on.get("fight") else EVERY))
	_hold("deep", out and Deep.out() and Deep.one.get("kind", "") in DEEP)
	_hold("sea", out and S.aboard > 0 and Land.coast(p.x, p.z) < SEA[1 if on.get("sea") else 0])
	_hold("mountain", out and not late and p.y > Waters.it.fells + MOUNTAIN[1 if on.get("mountain") else 0])
	_hold("village", out and not late and in_village(p, VILLAGE[1 if on.get("village") else 0]))

static func _hold(n: String, now: bool) -> void:
	if on.get(n, false) == now: return
	on[n] = now
	Snd.place(n, now)

## Whether something means to kill him and is near: a wolf, a boar, a man with a weapon. Not a hen, nor a deer on the run, nor the post he practises on.
static func hunted() -> bool:
	if Arena.here and Arena.st == "fight": return true
	for b: Foe in Beasts.list:
		if b.alive and not b.held and not b.dummy and b.K.has("foe") and not b.calm() and b.d < FIGHT: return true
	return false

static func in_village(p: Vector3, slack: float) -> bool:
	for v: Dictionary in Village.places:
		if (v.role in SONG or v.get("song")) and p.x > v.box[0] - slack and p.x < v.box[2] + slack and p.z > v.box[1] - slack and p.z < v.box[3] + slack: return true
	return false

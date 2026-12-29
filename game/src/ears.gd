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
const SONG := ["big", "hamlet", "town", "village", "farm", "post"]                          ## which places have the village's song: no ruin, nor the fisherman alone on his island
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
	for q: Array in Data.home().get("spots", []): spot(q[0], Vector3(q[1], q[2], q[3]), q[4], q[5] if q.size() > 5 else 1.0)      # what sounds by itself in this water: [what, x, y, z, how wide, how loud]

# ---- places that sound by themselves ----

## What a place sounds of by day and by night (beds of `Snd`), and what is heard in it now and then: [name, least and most seconds between, how loud, by day only].
## Whoever builds a place lays it: `Ears.spot("market", where, 18.0)`. The list is long on purpose; a name that has no sound yet is silent.
const SPOTS := {
	"harbour": {"day": "city_harbour", "night": "harbour_night", "now": [["ship_creak", 9.0, 26.0, 0.5, false], ["gull", 6.0, 20.0, 0.8, true]]},
	"market": {"day": "city_market", "night": "city_night", "now": [["cart", 25.0, 60.0, 0.7, true], ["hen", 20.0, 50.0, 0.5, true], ["dog", 30.0, 80.0, 0.5, true]]},
	"street": {"day": "city_street", "night": "city_night", "now": [["cart", 35.0, 90.0, 0.7, true], ["jackdaw", 12.0, 40.0, 0.7, true], ["pigeon", 15.0, 45.0, 0.6, true], ["cat", 60.0, 160.0, 0.5, false], ["dog", 50.0, 140.0, 0.4, false]]},
	"inn": {"day": "inn", "night": "inn", "now": []},
	"church": {"day": "church", "night": "church", "now": [["chant", 40.0, 90.0, 0.8, true]], "bell": [[6.0, 3], [12.0, 5], [18.0, 3]]},      # rung at those hours, so many strokes
	"castle": {"day": "castle", "night": "castle", "now": []},
	"smithy": {"day": "", "night": "", "now": [["anvil", 5.0, 14.0, 0.8, true]]},
	"skuggaby": {"day": "skuggaby", "night": "skuggaby", "now": [["sleigh", 30.0, 80.0, 0.6, false], ["lyre", 50.0, 120.0, 0.7, false], ["creak", 25.0, 70.0, 0.25, false]]},
	"warm": {"day": "warmhouse", "night": "warmhouse", "now": [["tussar_talk", 14.0, 45.0, 0.7, true], ["tussar_laugh", 60.0, 170.0, 0.6, true]]},
	"snowfield": {"day": "snowfield", "night": "snowfield", "now": []},
	"fjord": {"day": "fjord_ice", "night": "fjord_ice", "now": [["icesing", 40.0, 120.0, 0.7, false]]},
	"trollcave": {"day": "troll_deep", "night": "troll_deep", "now": [["troll_far", 40.0, 130.0, 0.8, false], ["troll_drag", 55.0, 170.0, 0.7, false]]},
	"orchard": {"day": "bees", "night": "", "now": [["pigeon", 14.0, 40.0, 0.6, true]]},
	"field": {"day": "", "night": "", "now": [["skylark", 14.0, 40.0, 0.7, true], ["swallow", 12.0, 40.0, 0.6, true]]},
	"pond": {"day": "", "night": "frogs", "now": [["duck", 14.0, 45.0, 0.6, true]]},
}
static var spots := []          ## {what, at, wide, loud, next: when each of its sounds comes again}
static var _sounding := {}      ## the beds they hold

## A place that sounds: within `wide` metres of it he is in it, and from there it sinks until it is gone at three times as far.
static func spot(what: String, at: Vector3, wide: float, loud := 1.0) -> void:
	if not SPOTS.has(what): push_warning("Ears.spot: nothing is known of " + what)
	else: spots.append({"what": what, "at": at, "wide": wide, "loud": loud, "next": {}})

## Another water is loaded: its places are laid anew.
static func forget() -> void:
	spots.clear()
	for n: String in _sounding: Snd.bed(n, 0.0)
	_sounding.clear()
	_laid = false

## The places a water names itself (`spots` in its home.json: what, x, y, z, how wide; `p.sound(...)` in tools/world/water.py) are laid once.
static var _laid := false
static func _own() -> void:
	_laid = true
	for q: Array in Data.home().get("spots", []): spot(q[0], Vector3(q[1], q[2], q[3]), q[4])

static func _spots(p: Vector3) -> void:
	if not _laid: _own()
	var want := {}
	var where := {}
	var dark := smoothstep(0.35, 0.75, Sky3.now.night as float)
	var now: float = Main.it.clock
	for s: Dictionary in spots:
		var to := s.at as Vector3 - p
		var d := to.length()
		if (SPOTS[s.what] as Dictionary).has("bell"): _bell(s, d, now)
		if d > s.wide * 3.0: continue
		var k: float = s.loud * (1.0 if d < s.wide else pow(1.0 - (d - s.wide) / (s.wide * 2.0), 2.0))
		var side: Variant = null if d < s.wide else p + to.normalized() * (d - s.wide * 0.8)
		var S: Dictionary = SPOTS[s.what]
		for h: Array in [[S.day, 1.0 - dark], [S.night, dark]]:
			if h[0] == "" or k * h[1] <= want.get(h[0], 0.0): continue
			if S.day == S.night: h[1] = 1.0
			want[h[0]] = k * h[1]
			where[h[0]] = side
		for q: Array in S.now:
			if not s.next.has(q[0]): s.next[q[0]] = now + randf() * q[2]
			if now < s.next[q[0]]: continue
			s.next[q[0]] = now + randf_range(q[1], q[2])
			if q[4] and dark > 0.5: continue
			var a := randf() * TAU
			Snd.at(q[0], s.at + Vector3(cos(a), 0, sin(a)) * s.wide * sqrt(randf()) + Vector3.UP * (9.0 if q[0] in ["gull", "jackdaw", "pigeon", "skylark", "swallow"] else 0.5), q[3] * minf(1.0, k + 0.3))
	for n: String in _sounding:
		if not want.has(n): Snd.bed(n, 0.0)
	_sounding = want
	for n: String in want: Snd.it._bed(n, want[n], 12000.0, 1.2, where[n])

## The bell in the tower: heard over the whole city (its own reach is 90 m to half), and never by him who comes an hour late.
static func _bell(s: Dictionary, d: float, now: float) -> void:
	var h := Sky3.hour
	var was: float = s.get("hour", h)
	s.hour = h
	for q: Array in SPOTS[s.what].bell:
		if was < q[0] and h >= q[0] and h - was < 0.5: s.strokes = q[1]; s.stroke_at = now
	if s.get("strokes", 0) <= 0 or now < s.stroke_at: return
	s.strokes -= 1
	s.stroke_at = now + 3.4
	if d < 700.0: Snd.at("church_bell", s.at + Vector3.UP * 16.0, 1.0)

static func _fire(at: Vector3, loud: float) -> void: _fires.append([at, loud, Houses.room_at(at.x, at.z)])

## On the world's clock, for the start screen too, where nothing else moves.
static func tick(_dt: float) -> void:
	if Snd.it == null or Main.it.clock < _next: return
	_next = Main.it.clock + EVERY
	var h: Hero = Main.it.hero
	_music(h)
	_spots(h.p)
	if Cave.inside(): return
	_farm(h)
	Snd.around(_round(h))

# ---- the place ----

## How the water sounds along a ship, by her name in Keels.KIND.
const SIZE := {"faering": "small", "karve": "mid", "karve2": "mid", "snekke": "great", "skeid": "great", "knarr": "great"}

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
		"torch": h.torch_on and not h.swim, "swims": h.swim, "aboard": aboard, "sail": 0.0, "hull": "small", "crew": 0, "inside": _shut_in(p), "cave": ""}
	if aboard:
		var b: Hull = Ship.at() if S.aboard == 3 else Boat.at()
		if S.aboard == 3 and b: _ship(b, e)
		if b: e.sail = clampf(absf(b.v) / (9.6 if S.aboard == 3 else 5.0), 0.0, 1.0) * (1.0 if S.aboard == 3 else 0.6)
	_trees(e)
	_flames(e, p)
	_fresh(e, p)
	_raid(p, e)
	return e

## The ship he sails: her size, her crew; how she comes down off a sea, the oftener the harder it blows and the faster she goes; her lantern, as it is lit and as it swings.
static var _dips := 8.0
static var _lit := false
static func _ship(b: Ship.Craft, e: Dictionary) -> void:
	e.hull = SIZE.get(b.rec.kind, "mid")
	e.crew = b.men()
	var rough: float = clampf((Sky3.now.wind - 0.4) / 1.4, 0.0, 1.0) * clampf(absf(b.v) / 7.0, 0.0, 1.0)
	_dips -= EVERY * (0.3 + 2.0 * rough)
	if _dips < 0.0:
		_dips = randf_range(5.0, 13.0)
		if e.hull != "small" and rough > 0.08: Snd.say("hull_plunge" if e.hull == "great" else "hull_dip", 0.35 + 0.65 * rough, randf_range(0.93, 1.07))
	var burns: bool = b.lamp != null and b.lamp.on
	if burns and not _lit: Snd.at("ship.lantern", b.lamp.at, 1.0)
	elif burns and randf() < EVERY * 0.14: Snd.at("lantern_swing", b.lamp.at, 0.5 + 0.5 * rough, randf_range(0.92, 1.08))
	_lit = burns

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
			room = Houses.room_at(p.x, p.z) if _under_thatch(p) else null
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

## What nobody asks for in a raid: the place is up, roofs burn, a door or a gate begins to give, the wall of shields, a horn that answers from over the hill.
const BLAZE := 90.0            ## so far off a burning house is heard; its own reach falls away before that
static var _was := {"line": "", "help": 0, "bars": {}, "gates": {}, "torch": true, "beat": 0.0, "at": ""}
static var _raids := [false, false]      ## whether the two beds sounded a moment ago
static func _raid(p: Vector3, e: Dictionary) -> void:
	e.raid = Raid.here != ""
	var up := 0.0
	var fire := 0.0
	var fire_at: Variant = null
	if e.raid:
		if _was.at != Raid.here: _was = {"line": "", "help": 0, "bars": {}, "gates": {}, "torch": true, "beat": 0.0, "at": Raid.here}
		var mid := Vector3(RaidSite.at.x, p.y + 1.5, RaidSite.at.y)
		if Raid.roused >= 0.0:
			var L := Raid.fighters().filter(func(m: RaidMen) -> bool: return m.mood == "roused")
			up = clampf(L.size() / 9.0, 0.0, 1.0) ** 0.5 * clampf(1.4 - p.distance_to(mid) / 130.0, 0.0, 1.0)
			_shields()
			if Raid.help.is_empty(): _was.help = 2
			elif _was.help == 0 and Raid.clock - Raid.roused > 6.0 and Raid.help.after - (Raid.clock - Raid.roused) > 3.0:
				_was.help = 1
				Snd.at("lur.answer", Vector3(Raid.help.from.x, p.y + 6.0, Raid.help.from.y))
		for r: Dictionary in RaidFire.burning():
			var many: int = r.pieces.filter(func(k: Dictionary) -> bool: return k.t >= 0.0).size()
			var k := clampf(1.0 - p.distance_to(r.at) / BLAZE, 0.0, 1.0) ** 2 * clampf(0.3 + many / 12.0, 0.0, 1.0)
			if k > fire:
				fire = k
				fire_at = r.at
		_gives_way()
		var thrown := not RaidFire._torch.is_empty()
		if thrown and not _was.torch: Snd.at("torch_throw", RaidFire._torch.a)
		_was.torch = thrown
		if up > 0.0 or _raids[0]: Snd.it._bed("town_awake", up, 12000.0, 2.5, mid)
	elif _raids[0]: Snd.bed("town_awake", 0.0)
	if fire > 0.0 or _raids[1]: Snd.it._bed("blaze", fire, 12000.0, 0.8, fire_at)
	_raids = [up > 0.0, fire > 0.0]

## The line shuts, they beat on the boards while they wait for him, and it breaks.
static func _shields() -> void:
	if Raid.line.is_empty(): return
	var s := Raid.line_state
	var a: Vector2 = (Raid.line[0].at + Raid.line[-1].at) / 2.0
	var at := Vector3(a.x, Main.it.hero.p.y + 1.2, a.y)
	if s != _was.line:
		if s == "holds":
			Snd.at("shields_close", at)
			_was.beat = Main.it.clock + 11.0
		if s == "broken" and _was.line == "holds": Snd.at("line_breaks", at)
		_was.line = s
	if s == "holds" and Main.it.clock > _was.beat:
		_was.beat = Main.it.clock + randf_range(10.0, 17.0)
		if Main.it.hero.p.distance_to(at) > 8.0: Snd.at("shields_beat", at, 0.8)

## A door or a gate that has lost another third of what it stands; and a gate's leaves as they swing.
static func _gives_way() -> void:
	for b: Dictionary in WaysIn.bars:
		var key := Vector3(b.x, b.y, b.z)
		var left := ceili(b.hp / b.max * 3.0)
		if left < _was.bars.get(key, 3) and left > 0 and not b.off: Snd.at("gate_crack" if b.kind == "gate" else "door_crack", key + Vector3.UP * 1.4)
		_was.bars[key] = left
	for g: Dictionary in RaidWall.gates:
		var key := Vector3(g.x, g.y, g.z)
		if _was.gates.has(key) and _was.gates[key] != g.to and not (g.to > 0.5 and _was.bars.get(key, 3) <= 0): Snd.at("gate_open" if g.to > 0.5 else "gate_shut", key + Vector3.UP * 1.4)
		_was.gates[key] = g.to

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

## In a house, and not up on its roof.
static func _under_thatch(p: Vector3) -> bool:
	var r := Houses.roof_over(p.x, p.z)
	return r < INF and p.y < r - 0.5

## 1 with a roof over him and a wall on every side, a quarter under a bare roof.
static func _shut_in(p: Vector3) -> float:
	if _under_thatch(p): return 1.0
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
	if h.on: return Tops.feels(h.on)
	if RuneRoad.on(): return "snow"      # the northern lights under his feet
	if deck or Hero._boards(p.x, p.z) > 0.0: return "rock" if Things.on_stone(p.x, p.z, p.y) else "wood"
	if h.wet > 0.04: return "water"
	if Sky3.now.lie > 0.4: return "snow"
	if Skerry.under(p.x, p.z): return "rock"
	var k := Land.kind_at(p.x, p.z)
	if k in ["cobble", "flags"]: return "rock"
	if k == "snow": return "snow"
	var c := Land.coast(p.x, p.z)
	if c < 1.6: return "wetsand"
	if c < 5.6: return "sand"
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
	_hold("city", out and not late and in_village(p, VILLAGE[1 if on.get("city") else 0], ["city"]))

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

static func in_village(p: Vector3, slack: float, roles: Array = SONG) -> bool:
	for v: Dictionary in Village.places:
		if v.role in roles and p.x > v.box[0] - slack and p.x < v.box[2] + slack and p.z > v.box[1] - slack and p.z < v.box[3] + slack: return true
	return false

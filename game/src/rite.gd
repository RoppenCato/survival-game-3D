class_name Rite
extends Node3D
## The great scene of the game: a blót, from dusk to the rune that is left (Robin, 2026-12-29: "Take special care of the ritual, its in 3D now so it needs A LOT OF UPDATES. The lightning looked horrible. The
## stones that got raised looked bad, the scene doesnt look very epic"). The village's own (ch1.gd) and the one at his own altar (runes.gd) are both played here. What a rune is, who offers what and what comes
## of it is theirs; here is only what is seen and heard.
##
##   Rite.hold(altar, ["bloodlust", "catFoot", "sugar"], {"own": true, "beast": b}, func(id): ...)
##
## altar: {x, y, z, a}. offer: the runes that rise. taken: called with the one he takes, or "" when there was none to offer. how:
##   own: he takes one of them himself, and lightning breaks the others
##   village: the people of place 0 come with torches, a drum and a lur; the lightning breaks one stone and writes the rune offered in the other
##   brief: he has seen it before: half as long
##   next: the season that comes, for what is in the air afterwards
##   word: called with the name of each turn as it comes (the plan's "say", and "eat", "go", "named" when it is done): whoever has something to say or to do says it then
##   over: called when the last of the storm is gone
## It is one scene and one line of time (Robin, 2026-12-29: "scenes kept skipping weirdly"): the eye is led once through it, from the dark to where he is needed, without a leap, and no key cuts into it. Held E goes on
## to where he is needed again. Its clock is the computer's, not the game's, which stands still when a frame is long: or it fell behind its own sounds. Nothing else is on the glass while it lasts (quiet).
## docs/state/rite.md has the turns, their lengths and their sounds.

const NEAR := 35.0              ## so far from the altar the storm is whole, and beyond the second it is not there at all
const GONE := 70.0
const REACH := 2.0              ## how near he must stand to a stone to take it
const RISE := 3.6               ## seconds a stone takes out of the ground; it knocks home at 3.1
const KNOCK := 0.86
const FACE := 0.15              ## the worked face of a stone stands so far before its middle
const TALL := [2.10, 1.84, 2.22, 1.96, 1.78]

## Where the blood goes (tools/sculpt/rite.py, CHANNEL): to the side, up, out before the altar, and how broad; from the basin along the channel, over the edge, into the hollow of the stone below and out on the ground.
const WAY := [[-0.10, 0.880, -0.42, 0.10], [-0.10, 0.880, -0.34, 0.42], [-0.10, 0.880, -0.22, 0.56], [-0.10, 0.880, -0.10, 0.56], [-0.08, 0.880, 0.03, 0.40], [0.02, 0.880, 0.10, 0.10], [0.10, 0.876, 0.16, 0.075], [0.02, 0.870, 0.38, 0.072], [0.16, 0.864, 0.58, 0.075],
	[0.13, 0.852, 0.80, 0.080], [0.13, 0.836, 1.00, 0.075], [0.132, 0.78, 1.055, 0.050], [0.134, 0.55, 1.075, 0.034], [0.134, 0.30, 1.09, 0.030], [0.133, 0.125, 1.12, 0.10], [0.12, 0.112, 1.24, 0.085], [0.10, 0.108, 1.36, 0.070], [0.13, 0.085, 1.58, 0.080], [0.14, 0.02, 1.76, 0.11]]
const SPOTS := [[2.70, 2.50], [-2.0, 3.1], [-4.0, 1.0]]        ## where his three rise: to the side, and out before the altar; the way between the altar and him stays open
const SPOTS_V := [[-2.2, 2.75], [2.25, 2.6]]                      ## the village's two: the one that breaks, the one that is written in

## The turns, in seconds. eye: where the eye is at that time and what it looks at, each to the side, out before the altar and up; between two of them it glides. home: when it has begun to go home to him; it is there HOMEWARD later.
const HOMEWARD := 1.8
const PLAN := {
	"village": {"eye": [[-1.3, Vector3(3.6, 9.2, 0.80), Vector3(-0.4, -2.2, 2.75)], [8.4, Vector3(2.3, 8.3, 0.95), Vector3(-0.5, -2.0, 2.55)],      # they come
			[12.6, Vector3(1.5, 4.5, 1.50), Vector3(-1.10, 0.0, 1.45)], [16.8, Vector3(1.1, 4.1, 1.42), Vector3(-1.0, 0.1, 1.38)],                      # she calls on them
			[19.4, Vector3(0.95, 3.7, 1.25), Vector3(0.0, 0.6, 0.80)], [22.2, Vector3(0.55, 4.2, 1.10), Vector3(0.05, 0.9, 0.72)],                      # the blood
			[26.8, Vector3(-1.9, 5.6, 0.95), Vector3(-0.1, -1.6, 2.70)], [31.4, Vector3(-2.9, 7.4, 0.70), Vector3(0.0, -1.0, 3.05)],                    # the sky answers
			[34.4, Vector3(-2.75, 7.6, 0.62), Vector3(0.0, 1.0, 1.90)], [41.0, Vector3(-2.2, 7.0, 0.66), Vector3(0.0, 1.0, 1.90)],                      # the stones come
			[43.3, Vector3(0.6, 9.5, 0.80), Vector3(-0.1, 1.0, 2.25)], [45.5, Vector3(3.4, 9.7, 0.72), Vector3(-0.3, 1.0, 2.60)], [53.5, Vector3(3.0, 8.8, 0.76), Vector3(-0.3, 1.0, 2.50)]], "home": 50.8,      # the stroke
		"say": {"begin": 0.3, "line0": 10.2, "line1": 14.2, "blood": 17.9, "line2": 18.0, "line3": 22.6, "line4": 27.2, "hush": 31.4, "line5": 36.8, "stand": 41.6}, "lamps": 0.0, "music": [[0.0, 0.30], [17.5, 0.42], [22.8, 0.15], [27.0, 0.55], [34.0, 0.85]],
		"drum": [0.8, 22.0, 1.85], "lur": [5.2, 28.0], "blood": 18.6, "speed": 0.62, "storm": [24.0, 37.0], "far": [28.6, 32.2, 38.9], "rise": [33.6, 35.2], "still": 46.2, "strike": 47.6},
	"own": {"eye": [[-1.3, Vector3(3.0, 7.0, 0.72), Vector3(-0.2, -1.4, 2.35)], [5.6, Vector3(2.0, 6.0, 0.85), Vector3(-0.2, -1.2, 2.20)],
			[9.2, Vector3(1.15, 3.8, 1.35), Vector3(0.0, 0.3, 0.95)], [13.0, Vector3(0.85, 4.0, 1.20), Vector3(0.0, 0.7, 0.75)],
			[18.0, Vector3(-1.7, 5.0, 0.95), Vector3(-0.1, -1.6, 2.60)], [22.6, Vector3(-2.9, 7.2, 0.85), Vector3(0.0, -0.8, 3.00)],
			[25.2, Vector3(-3.0, 7.5, 1.05), Vector3(-0.3, 1.3, 1.65)], [33.6, Vector3(-2.4, 6.7, 1.05), Vector3(-0.1, 1.3, 1.75)]], "home": 31.8,
		"say": {"begin": 0.6, "blood": 7.0, "stand": 32.2}, "lamps": 1.2, "music": [[0.0, 0.18], [7.0, 0.38], [14.0, 0.60], [23.0, 0.88], [32.0, 0.55]], "blood": 7.0, "speed": 0.62, "storm": [9.0, 25.0], "far": [13.4, 18.2, 22.6], "rise": [24.4, 26.2, 28.0], "ready": 33.4},
	"brief": {"eye": [[-1.3, Vector3(2.8, 6.8, 0.75), Vector3(-0.2, -1.4, 2.35)], [1.6, Vector3(2.1, 5.8, 0.90), Vector3(-0.1, -0.9, 1.95)],
			[4.4, Vector3(1.0, 4.1, 1.25), Vector3(0.0, 0.5, 0.85)], [7.2, Vector3(-1.7, 5.3, 0.90), Vector3(-0.1, -1.0, 2.50)],
			[9.4, Vector3(-2.9, 7.4, 1.00), Vector3(-0.1, 1.2, 1.80)], [16.2, Vector3(-2.4, 6.7, 1.05), Vector3(-0.1, 1.3, 1.75)]], "home": 14.5,
		"say": {"begin": 0.4, "blood": 2.4, "stand": 14.8}, "lamps": 0.5, "music": [[0.0, 0.30], [2.4, 0.55], [8.0, 0.88], [14.6, 0.55]], "blood": 2.4, "speed": 1.05, "storm": [2.0, 10.0], "far": [6.6], "rise": [9.2, 10.3, 11.4], "ready": 16.1}}
## When he has laid his hand on one, in seconds from then; in the village, from the stroke. eye: as in the plan, from his own eye out and home again.
const AFTER := {"still": 1.3, "strike": 2.7, "next": 0.62, "breath": 5.2, "drift": 5.6, "clear": 6.0, "end": 17.0, "out": [0.4, 2.2], "eye": [[0.0, Vector3(0.7, 8.6, 1.05), Vector3(-0.3, 0.6, 2.25)], [7.4, Vector3(0.4, 7.9, 1.05), Vector3(-0.3, 0.6, 2.25)]], "home": 5.5,
	"say": {"eat": 5.4, "named": 6.4, "go": 8.6, "still": 9.6}}
const LONG := 7.9                ## the long sound that rises to the stroke is so long (docs/state/sound-names.md)

static var it: Rite
static var t := -1.0             ## seconds since it began; under 0: the picture is still dark
static var up: Array[Stone] = []
static var took: Variant = null ## the rune he took, "" for none, null while they wait for him
static var since := 0.0          ## seconds since he took it, or since the lightning chose
static var hush := 0.0           ## everything holds its breath, 0 to 1: no wind, no rain (weather.gd)
static var wet := 1.0            ## whether it rains in this storm (weather.gd): the first drops come after the stroke
static var _on := false
static var _a := {}
static var _offer: Array = []
static var _how := {}
static var _plan := {}
static var _taken := Callable()
static var _said := {}
static var owed := 0.0           ## what the last frames took beyond what the game lived through (main.gd): the scene's clock goes by it
static var _soon: Array = []     ## [when, what then]: a moment a little on, by this clock
static var _led: Array = []      ## the way the eye goes now, and _side which way round, how much nearer and how much higher it was found free: [side, nearer, higher]; [] for nowhere
static var _side: Array = []
static var _dumb := false        ## it runs on under the dark: nothing is heard, said or thrown up
static var _e := false           ## he holds E
static var held := 0.0           ## and so far it has come, 0 to 1 (ui/go_on.gd)
static var stirred := 9.0        ## seconds since he pressed something: he is told how to go on then, and not before
static var _off := 0.0
static var _clk := 0.0           ## the clock of what is in the air
static var _turn := 0.0
static var _wheel: MeshInstance3D
static var _wheel_mat: ShaderMaterial
static var _air := {}            ## what flies: {name: [MeshInstance3D, ShaderMaterial, how much of it, how much there shall be]}
static var _fires: Array = []    ## [Flame, Lights.Source, how large, burning 0..1, whether it shall, how bright]
static var _blood: Array = []    ## [MeshInstance3D, how far the blood has gone before it comes to this one]
static var _left: Array[Node] = []   ## what stays lying when it is over, until the morning or until he is far
static var _left_solid: Array = []
static var _left_fires: Array = []
static var _left_day := 0
static var _bands: Texture2D
static var _shader: Shader
static var _bare_at: Array[Vector3] = []
static var _blood_mat: ShaderMaterial
static var _lid_mat: ShaderMaterial
static var _sod_mat: ShaderMaterial

class Stone:
	var id := ""
	var k := 0                   ## which of the five
	var m: MeshInstance3D
	var mat: ShaderMaterial
	var at := Vector3.ZERO
	var yaw := 0.0
	var lean := Vector2.ZERO     ## how it comes up, before it rights itself
	var end := Vector2.ZERO      ## and how it stands
	var begin := 1e9
	var u := 0.0
	var gone := false
	var lid: MeshInstance3D
	var sods: Array = []         ## [MeshInstance3D, angle round, how far out, when, turn]
	var bits: Array = []         ## [MeshInstance3D, middle, speed, spin, resting, where, how turned, half as thick]
	var solid := []
	var look := 0.0
	var hot := 0.0
	var fill := 0.0
	var band := 0.0
	var home := false            ## the lightning has been in it

static func start() -> void:
	it = Rite.new()
	Main.it.add_child(it)
	_left = []
	_left_solid = []
	_left_fires = []
	up = []
	_air = {}
	_fires = []
	_blood = []
	_shelf = []
	_own_at = {}
	_own_bowls = []
	_own_stands = {}
	owed = 0.0
	_glass = null
	_wheel = null
	_ar = null
	_flow = -1.0
	_village_on = false
	_souls = {}
	_drum = null
	_lur = null
	_bowl = null
	_warming = []
	_warm_t = 8
	_bands = load("res://ui/art/rite_bands.png")
	_shader = load("res://shaders/rite_stone.gdshader")
	stop()
	_dress()

## Nothing of it is left: no storm, no stones.
static func stop() -> void:
	for s in up: _drop_one(s)
	up = []
	for q: Array in _fires + _left_fires: _douse(q)
	_fires = []
	_left_fires = []
	for q: Array in _blood: if is_instance_valid(q[0]): q[0].queue_free()
	_blood = []
	_sweep()
	for k: String in _air:
		_air[k][2] = 0.0
		_air[k][3] = 0.0
		_air[k][0].visible = false
	if is_instance_valid(_wheel): _wheel.visible = false
	if _village_on or not _on: _people_go()
	if _on and Main.it.view and Main.it.view.shows != null: Main.it.view.home()
	_on = false
	took = null
	since = 0.0
	t = -1.0
	hush = 0.0
	wet = 1.0
	Dust.lit = 0.0
	_said = {}
	_soon = []
	_led = []
	_side = []
	_e = false
	held = 0.0
	stirred = 9.0
	Clouds.away = 0.0
	_bare()
	if Main.it: Main.it.storm(0.0)

static func _drop_one(s: Stone) -> void:
	for n: Variant in _nodes(s): n.queue_free()
	if s.solid: Things.drop_solid(s.solid)
	s.solid = []

static func _nodes(s: Stone) -> Array:
	return ([s.m, s.lid] + s.sods.map(func(q: Array) -> Node: return q[0]) + s.bits.map(func(q: Array) -> Node: return q[0])).filter(func(n: Variant) -> bool: return n != null and is_instance_valid(n))

static func _douse(q: Array) -> void:
	if is_instance_valid(q[0]): q[0].queue_free()
	Lights.drop(q[1])

## Nothing burns without what it burns on: where a bowl is gone, its fire and its light are.
static func _unborne(l: Array) -> Array:
	return l.filter(func(q: Array) -> bool:
		if is_instance_valid(q[0]) and not q[0].is_queued_for_deletion(): return true
		Lights.drop(q[1])
		return false)

static func _sweep() -> void:
	for n in _left: if is_instance_valid(n): n.queue_free()
	_left = []
	for q: Array in _left_solid: Things.drop_solid(q)
	_left_solid = []

static func on() -> bool: return _on
static func own() -> bool: return _on and _how.get("own", false)
static func village() -> bool: return _on and _how.get("village", false)
## He may take one of them now.
static func ready() -> bool: return own() and took == null and t >= _plan.ready

## How much of it is felt where he stands. The stones wait for him as long as he likes, but the storm, its music and its hush stay by the altar.
static func here() -> float:
	if not _on: return 0.0
	return 1.0 - smoothstep(NEAR, GONE, _far(_a, Main.it.hero.p))

## The scene has the glass to itself: no sign over anybody, no names, no news, no map, no belt, on the big map as on the small. What he can take of it is shown all the same. Until it is still again, or he has gone away from it;
## while the stones wait for him only close by them, for he may let them wait for days.
static func quiet() -> bool:
	if not _on: return false
	if ready(): return _far(_a, Main.it.hero.p) < 11.0
	return here() > 0.5 and (took == null or since < (AFTER.say.go if village() else AFTER.clear + 1.4))

static func _far(a: Variant, p: Vector3) -> float: return Vector2(a.x - p.x, a.z - p.z).length()

## A place by the altar: so far to its side, so far out before it.
static func by(a: Dictionary, side: float, out: float) -> Vector3:
	var turn: float = a.get("a", 0.0)
	var s := sin(turn)
	var c := cos(turn)
	var x: float = a.x + c * side + s * out
	var z: float = a.z - s * side + c * out
	return Vector3(x, Land.height(x, z), z)

## The same with a height over the altar's own ground.
static func _at(v: Vector3) -> Vector3:
	var p := by(_a, v.x, v.y)
	return Vector3(p.x, float(_a.y) + v.z, p.z)

static func _back() -> Vector3: return Vector3(-sin(_a.a), 0, -cos(_a.a))

# ---------------------------------------------------------------- it begins

static func hold(altar: Dictionary, offer: Array, how: Dictionary, taken: Callable) -> void:
	stop()
	_a = _place(altar)
	_offer = offer
	_how = how
	_taken = taken
	_plan = PLAN.village if how.get("village") else PLAN.brief if how.get("brief") else PLAN.own
	var D: Dictionary = Play.S.day
	if D.t < 20.7 and D.t > 4.0: D.t = 20.7
	var h: Hero = Main.it.hero
	h.p = _room_for_him()
	h.drawn = h.p.y
	h.yaw = _a.a + PI
	Main.it.view.yaw = h.yaw
	Main.it.view.pitch = 0.04
	Fight.calm()
	_on = true
	_clk = randf() * 50.0
	_turn = randf() * 6.0
	wet = 0.0
	Dust.lit = 0.55
	Clouds.away = 1.0
	_make_sky()
	_make_stones()
	_make_blood()
	_make_fires()
	_bare()
	if village(): _people_come()
	_show()

static func _place(a: Variant) -> Dictionary: return {"x": a.x, "y": a.y, "z": a.z, "a": a.get("a", 0.0) if a is Dictionary else a.a}

## Before the altar where nothing stands, as near to six and a half metres off as there is room.
static func _room_for_him() -> Vector3:
	for out: float in [6.4, 5.8, 7.0, 5.2, 4.6, 7.6, 4.0]:
		for side: float in [0.5, -0.5, 1.3, -1.3, 2.2, -2.2]:
			var p := by(_a, side, out)
			if _free(p, 0.5) and absf(p.y - float(_a.y)) < 1.6: return p
	return by(_a, 0.0, 4.0)

## Whether a place is dry, level with the altar, and has nothing of his or the world's standing on it.
static func _free(p: Vector3, r: float) -> bool:
	if p.y < 0.25 or absf(p.y - float(_a.y)) > 1.8: return false
	if _blocked(p, r, 0.3, 1.6): return false
	for q in Build.near(p.x, p.z, r + 2.2):
		if q.k != "altarO" and Vector2(q.x - p.x, q.z - p.z).length() < r + 0.9: return false
	return true

## Something solid within r of a place, between so and so high over it.
static func _blocked(p: Vector3, r: float, low: float, high: float) -> bool:
	var flat := Vector2(p.x, p.z)
	for q: Array in Things.near(p.x, p.z):
		if q.size() > 5 and str(q[5]) in ["folk", "rune"]: continue
		if Vector2(q[0], q[1]).distance_to(flat) < float(q[2]) + r and q[3] > p.y + low and q[4] < p.y + high: return true
	for w: Array in Things.walls_near(p.x, p.z):
		if w[5] > p.y + low and w[6] < p.y + high and Geometry2D.get_closest_point_to_segment(flat, Vector2(w[0], w[1]), Vector2(w[2], w[3])).distance_to(flat) < w[4] + r: return true
	return false

static func _once(k: String, when: float) -> bool:
	if t < when or _said.has(k): return false
	_said[k] = true
	return true

const DEEDS := ["eat", "go", "named"]      ## what must be done though nobody sees it
static func _word(k: String) -> void:
	if _how.has("word") and (not _dumb or k in DEEDS): _how.word.call(k)

## A moment further on, by the scene's own clock.
static func _then(seconds: float, what_then: Callable) -> void: _soon.append([t + seconds, what_then])

# what is heard and what flies, but not while it runs on under the dark
static func _say(n: String, v := 1.0, rate := 1.0) -> void: if not _dumb: Snd.say(n, v, rate)
static func _sat(n: String, where: Vector3, v := 1.0, rate := 1.0) -> void: if not _dumb: Snd.at(n, where, v, rate)
static func _burst(kind: String, at: Vector3, n: int, wide: float, high := 1.0, way := Vector3.ZERO) -> void: if not _dumb: Bits.burst(kind, at, n, wide, high, way)
static func _cloud(at: Vector3, way: Vector3, size: float) -> void: if not _dumb: Bits.cloud(at, way, size)

# ---------------------------------------------------------------- each frame

static func tick(dt: float) -> void:
	_warm()
	_shelf_wakes(dt)
	_flows(dt)
	if not _village_on and _souls: _homegoers(dt)
	if not _on:
		owed = 0.0
		if is_instance_valid(_glass) and _glass.visible: UiGoOn.tick(_glass, 1.0, 9.0, 0.0, false)
		_leavings()
		_breathe(dt)
		return
	var more := dt + (minf(owed, 2.0) if dt > 0.0 else 0.0)
	owed = 0.0
	stirred += more
	_held(more)
	while more > 0.0001 and _on:      # never more than so much at a time: no turn is stepped over, however long the frame was
		_go_on(minf(more, 0.05))
		more -= 0.05
	if _on: _show()

static func _go_on(dt: float) -> void:
	t += dt
	for q: Array in _soon.filter(func(l: Array) -> bool: return t >= l[0]):
		_soon.erase(q)
		q[1].call()
	var P := _plan
	for k: String in P.say: if _once("say " + k, P.say[k]): _word(k)
	if village(): _comes_down()
	var near := here()
	var k := _storm()
	var out := 0.0
	if took != null:
		since += dt
		out = clampf((since - AFTER.clear) / 6.5, 0.0, 1.0)
		for w: String in AFTER.say: if since >= AFTER.say[w] and not _said.has("after " + w):
			_said["after " + w] = true
			_word(w)
	_turn += dt * (0.020 + 0.050 * k) * (1.0 - 0.9 * hush)
	Main.it.storm(maxf(0.10, k) * (1.0 - out) * near)
	if _once("wind", P.storm[0] + 1.0): _say("rise", 1.0)
	for i in P.far.size(): if _once("far %d" % i, P.far[i]): _distant(i)
	if ready() and t > P.ready + 6.0 and fposmod(t - P.ready, 13.0) < dt: _distant(randi() % 3)      # while he makes up his mind it goes on round him
	if _once("cut", P.blood):
		_say("cut", 0.7)
		_sat("blood_run", Vector3(_a.x, _a.y + 0.9, _a.z), 1.0)
		_burst("blood", Vector3(_a.x, _a.y + 1.05, _a.z), 12, 0.3)
	for q: Array in _blood: q[0].set_instance_shader_parameter("run", maxf(0.0, (t - P.blood) * P.speed - q[1]))
	for i in 5: if _once("drip %d" % i, P.blood + 2.2 + i * 1.1): _sat("drip", by(_a, 0.13, 1.1), 0.8, randf_range(0.92, 1.08))
	for s in up: _stone(s, dt)
	if took == null: _music(near)
	if own():
		_look(dt)
		if ready() and _offer.is_empty(): take("")
	if village(): _village(dt)
	_after()
	_fire(dt)
	_breathe(dt)
	_keep_off(dt)
	if took != null and since > AFTER.end: _end()

## No beast comes near while it goes on (mine): the storm drives them off.
static func _keep_off(dt: float) -> void:
	_off -= dt
	if _off > 0.0 or not quiet(): return
	_off = 0.4
	for b: Foe in Beasts.list:
		if b.alive and not b.held and b.K.has("foe") and not b.calm() and b.st != "flee" and _far(_a, b.p) < 30.0: b.flee(Vector3(_a.x, _a.y, _a.z))

## How far the storm has come, 0 to 1.
static func _storm() -> float: return smoothstep(_plan.storm[0], _plan.storm[1], t)

static func _distant(i: int) -> void:
	if _dumb: return
	var b := atan2(_back().x, _back().z)
	if i % 2 == 0: Bolt.far(b + [-0.42, 0.5, 0.24][i % 3], [900.0, 640.0, 760.0][i % 3], 0.75)
	else: Bolt.sheet(b + 0.35, 0.7)

static func _music(near: float) -> void:
	if hush > 0.3 or _dumb: return
	var k := 0.0
	for q: Array in _plan.music: if t >= q[0]: k = q[1]
	Snd.rite(k * near, 3.0)

static func _end() -> void:
	var over: Callable = _how.get("over", Callable())
	var was := up
	var fires := _fires
	var blood := _blood
	up = []
	_fires = []
	_blood = []
	stop()
	Snd.quiet(1.0, 3.0)
	for s: Stone in was:
		if s.id == "ar" and not s.gone:      # this one stands there ever after
			_ar = s
			for n: Node in _nodes(s): if n != s.m: _left.append(n)
			continue
		for n: Node in _nodes(s): _left.append(n)
		if s.solid: _left_solid.append(s.solid)
	for q: Array in blood: _left.append(q[0])
	_left_fires = fires
	_left_day = int(Play.S.day.n)
	_bare()
	if over.is_valid(): over.call()

## What lies there stays until the morning; by then, or when he is far away, the turf has closed over it.
static func _leavings() -> void:
	if _left.is_empty(): return
	_left_fires = _unborne(_left_fires)
	if int(Play.S.day.n) == _left_day and _far(_a, Main.it.hero.p) < 95.0: return
	_sweep()
	for q: Array in _left_fires: _douse(q)
	_left_fires = []
	_bare()

# ---------------------------------------------------------------- the pictures

## The eye is led by the scene from the dark to where he is needed, along one way; and once more round the stroke at his own altar.
static func _show() -> void:
	var v: View = Main.it.view
	var after := own() and took != null
	var now := since if after else t
	var L: Array = AFTER.eye if after else _plan.eye
	if L != _led:
		_led = L
		_side = _free_way(L, now)
	var home: float = AFTER.home if after else _plan.home
	var k := 1.0 - smoothstep(home, home + HOMEWARD, now)
	if after: k *= smoothstep(AFTER.out[0], AFTER.out[1], now) * (1.0 if here() > 0.95 else 0.0)
	if k <= 0.0 or _side.is_empty():
		if v.shows != null and v.shows.has("eye"): v.shows = null
		return
	v.shows = {"eye": _eye_at(L, now, _side), "k": k}

## Between the turns it neither stops nor hurries: a smooth line through all of them, that never swings past one.
static func _along(L: Array, now: float, what_: int) -> Vector3:
	var n := L.size()
	if now <= L[0][0]: return L[0][what_]
	if now >= L[-1][0]: return L[-1][what_]
	var i := 0
	while now >= L[i + 1][0]: i += 1
	var w: float = L[i + 1][0] - L[i][0]
	var u: float = (now - L[i][0]) / w
	var o := Vector3.ZERO
	for c in 3:
		var d := func(j: int) -> float: return (L[j + 1][what_][c] - L[j][what_][c]) / (L[j + 1][0] - L[j][0])
		var slope := func(j: int) -> float:
			if j == 0: return d.call(0) * 0.6
			if j == n - 1: return d.call(n - 2) * 0.6
			var a: float = d.call(j - 1)
			var b: float = d.call(j)
			return 2.0 * a * b / (a + b) if a * b > 0.0 else 0.0
		o[c] = cubic_interpolate_in(L[i][what_][c], L[i + 1][what_][c], slope.call(i) * w, slope.call(i + 1) * w, u)
	return o

static func cubic_interpolate_in(a: float, b: float, sa: float, sb: float, u: float) -> float:
	var v := u * u
	var w := v * u
	return a * (2.0 * w - 3.0 * v + 1.0) + sa * (w - 2.0 * v + u) + b * (3.0 * v - 2.0 * w) + sb * (w - v)

static func _eye_at(L: Array, now: float, side: Array) -> Transform3D:
	var e := _at((_along(L, now, 1) + Vector3(0, side[1], side[2])) * Vector3(side[0], 1, 1))
	var to := _at(_along(L, now, 2) * Vector3(side[0], 1, 1))
	var low := maxf(Land.height(e.x, e.z), 0.0) + 0.5
	var h := clampf(0.5 + 0.5 * (e.y - low) / 0.3, 0.0, 1.0)      # over the ground, and not with a jerk where the ground rises to it
	e.y = lerpf(low, e.y, h) + 0.3 * h * (1.0 - h)
	return Transform3D(Basis.looking_at(to - e), e)

## Which way round the whole of it has room, how much nearer and how much higher: free of walls, trunks and what he has built, and without his own back filling it. []: nowhere, and he keeps his own eye through it all.
static func _free_way(L: Array, from: float) -> Array:
	for higher: float in [0.0, 0.8, 1.7, 2.8]:
		for nearer: float in [0.0, -0.8, 1.1]:
			for side: float in [1.0, -1.0]:
				if _has_room(L, from, [side, nearer, higher]): return [side, nearer, higher]
	return []

static var why := ""             ## for a test: what stood in the way of the last way that was tried
static func _has_room(L: Array, from: float, side: Array) -> bool:
	why = _in_the_way(L, from, side)
	return why == ""

static func _in_the_way(L: Array, from: float, side: Array) -> String:
	var h: Vector3 = Main.it.hero.p
	var hidden := 0
	var now := maxf(from, L[0][0])
	while now < L[-1][0]:
		var T := _eye_at(L, now, side)
		var e := T.origin
		var ahead := -T.basis.z
		var far := _at(_along(L, now, 2) * Vector3(side[0], 1, 1)).distance_to(e) * 0.6
		if _blocked(e, 0.4, -0.25, 0.25) or Build.within(e.x, e.y, e.z, 0.35) or Houses.roof_over(e.x, e.z) < 1e8: return "it stands in something at %.1f" % now
		for i in range(1, 6): if _blocked(e + ahead * far * i / 5.0, 0.15, -0.1, 0.1): return "something hides the middle at %.1f, %.1f m off" % [now, far * i / 5.0]
		if Build.sight(e, ahead, far, 0.2) < far - 0.05: return "a wall of his at %.1f" % now
		var d := Vector2(h.x - e.x, h.z - e.z)
		hidden = hidden + 1 if d.length() < 3.0 and absf(angle_difference(atan2(d.x, d.y), atan2(ahead.x, ahead.z))) < 0.22 else 0      # it may pass behind him, not stay there
		if d.length() < 1.2 or hidden > 2: return "he himself at %.1f, %.1f m off" % [now, d.length()]
		for s in up: if took == null and now > s.begin - 0.5 and Vector2(s.at.x - e.x, s.at.z - e.z).length() < 1.8: return "a stone comes there at %.1f" % now
		if not village(): for q: Array in Things.movers: if q.size() > 5 and str(q[5]) == "folk" and Vector2(q[0] - e.x, q[1] - e.z).length() < 1.0: return "one of his at %.1f" % now      # his fellows sit by the fire close by: nobody's head fills the picture
		now += 0.7
	return ""

# ---------------------------------------------------------------- he may go on

## It is being shown to him, and he waits: held E takes him to where he is needed again.
static func waits() -> bool:
	if not _on or here() < 0.5: return false
	if took == null: return not ready()
	return since < (AFTER.home + HOMEWARD if own() else float(_plan.home) + HOMEWARD - float(_plan.strike))

## A key or a click while it is shown. Whether it is kept from everything else: only the menu and the window's own keys go through, and what is let go is let go.
static func key(e: InputEvent) -> bool:
	if not waits() or UI.is_open() != "":
		_e = false
		return false
	var c: int = e.physical_keycode if e is InputEventKey else 0
	if c in [KEY_ESCAPE, KEY_F3, KEY_F8, KEY_F11]: return false
	if e.is_echo(): return true
	if c == KEY_E: _e = e.pressed
	if e.pressed: stirred = 0.0
	return e.pressed and Main.it.view.shows != null

static var _glass: UiSlate = null
static func _held(dt: float) -> void:
	if not is_instance_valid(_glass): _glass = UiSlate.on(Main.it.hud, UiGoOn.paint)
	UiGoOn.tick(_glass, dt, stirred, held, waits() and UI.fading == null and UI.is_open() == "")
	if not waits() or UI.fading != null:
		held = 0.0
		_e = _e and waits()
		return
	held = held + dt / 0.8 if _e else maxf(0.0, held - dt * 4.0)
	if held < 1.0: return
	held = 0.0
	_e = false
	stirred = 9.0
	UI.fade(_run_on, 0.25)

## Under the dark: every turn is gone through in its order, unheard, up to where he is needed.
static func _run_on() -> void:
	if not waits(): return
	_dumb = true
	if _village_on: _settle()
	var was: Variant = took
	for i in 2400:
		if not _on or not (waits() or village() and since < AFTER.say.go + 0.1): break
		_go_on(0.05)
	_dumb = false
	if not _on: return
	if UI.said: UI.speech(null)
	if took != null:
		Snd.rite(-1.0)
		Snd.quiet(1.0, 1.2)
	if village() and was == null: _drifts()
	Main.it.view.home()
	_show()

# ---------------------------------------------------------------- the light and the sky

const DUSK := {"skyTop": "#1c2c62", "skyHor": "#a04a48", "fogC": "#4a3c58", "glow": "#ff6630", "belt": "#33386e", "hs": ["#7486cc", 0.62], "hg": ["#4c3c48", 0.42], "sun": ["#ff8a58", 0.85], "gk": 1.0, "night": 0.42}
const STORM := {"skyTop": "#0c1330", "skyHor": "#6a3030", "fogC": "#232238", "glow": "#d8501e", "belt": "#1c2342", "hs": ["#5a70b0", 0.40], "hg": ["#30283c", 0.28], "sun": ["#ff6a3c", 0.62], "gk": 1.0, "night": 0.72}
const CLEAR := {"skyTop": "#0a1838", "skyHor": "#2a406e", "fogC": "#1c2c4e", "glow": "#7a4454", "belt": "#22305a", "hs": ["#6884c0", 0.46], "hg": ["#2c3444", 0.30], "sun": ["#a6c0ee", 0.60], "gk": 0.15, "night": 1.0}
static var _looks := []

static func _look_of(L: Dictionary) -> Dictionary:
	var o := {}
	for k: String in L: o[k] = Sky3.hex(L[k]) if L[k] is String else Sky3.hex(L[k][0]) * float(L[k][1]) if L[k] is Array else L[k]
	return o

## How far the natural hour has its light back, after it all.
static func _homeward() -> float: return smoothstep(AFTER.end - 5.0, AFTER.end - 0.3, since) if took != null else 0.0

## The light of the scene, laid over the hour's own (sky.gd, after the weather): the last red of the day stands behind the altar, everything before it is dark against it, and what burns lights the faces.
static func shade(now: Dictionary) -> void:
	var near := here() * (1.0 - _homeward())
	if near <= 0.0: return
	if _looks.is_empty(): _looks = [_look_of(DUSK), _look_of(STORM), _look_of(CLEAR)]
	var k := _storm()
	var out := smoothstep(AFTER.breath, AFTER.breath + 5.0, since) if took != null else 0.0
	var L := {}
	for q: String in _looks[0]: L[q] = lerp(lerp(_looks[0][q], _looks[1][q], k), _looks[2][q], out)
	var F: float = now.F
	for q in ["skyTop", "skyHor", "fogC", "glow", "belt"]: now[q] = (now[q] as Vector3).lerp(L[q], near)
	for q in ["hs", "hg"]: now[q] = (now[q] as Vector3).lerp((L[q] as Vector3) * (1.0 + F * 0.8) + Vector3(0.50, 0.58, 0.80) * F * 0.55, near)
	now.gk = lerpf(now.gk, L.gk, near)
	now.night = lerpf(now.night, L.night * (1.0 - 0.55 * F), near)
	now.fogD = lerpf(now.fogD, 0.0011 + 0.0006 * k * (1.0 - out), near)
	var back := _back()
	if out < 0.9: now.sunP = (back + Vector3(0, -0.035, 0)).normalized()
	var dark := 1.0 - 0.55 * Bolt.dim * near      # and after a stroke he sees less than before, for a moment
	for q in ["hs", "hg", "skyTop", "skyHor", "fogC", "belt"]: now[q] = (now[q] as Vector3) * dark
	if F <= 0.12:
		now.sun = (now.sun as Vector3).lerp(L.sun, near)
		now.sun = (now.sun as Vector3) * dark
		if out < 0.5: now.d = (back * 0.86 + Vector3(cos(_a.a), 0, -sin(_a.a)) * 0.34 + Vector3(0, 0.40, 0)).normalized()
	now.rays = 0.0
	if now.has("bounce"): now.bounce = (now.bounce as Vector3) * (1.0 - near)

static func _make_sky() -> void:
	if not is_instance_valid(_wheel):
		_wheel_mat = ShaderMaterial.new()
		_wheel_mat.shader = load("res://shaders/rite_sky.gdshader")
		_wheel_mat.render_priority = -98
		_wheel = MeshInstance3D.new()
		var p := PlaneMesh.new()
		p.size = Vector2(4200, 4200)
		p.subdivide_width = 24
		p.subdivide_depth = 24
		_wheel.mesh = p
		_wheel.material_override = _wheel_mat
		_wheel.custom_aabb = AABB(Vector3.ONE * -1e5, Vector3.ONE * 2e5)
		_wheel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		it.add_child(_wheel)
	_wheel.visible = true
	var hub := _hub()
	_wheel_mat.set_shader_parameter("hub", Vector2(hub.x, hub.z))
	_wheel_mat.set_shader_parameter("back", _back())

## The middle of the wheel, where the strokes come from.
static func _hub() -> Vector3: return Vector3(_a.x, Main.it.cam.global_position.y + 235.0, _a.z) + _back() * WHEEL
const WHEEL := 360.0         ## how far behind the altar it turns

## Where in the wheel the newest stroke came out of it, from its middle.
static func _rooted() -> Vector2:
	if Bolt.light <= 0.0 or not Bolt.last.get("from") or Bolt.last.from.y < 0.2: return Vector2.ZERO
	var p: Vector3 = Main.it.cam.global_position + Bolt.last.from * (235.0 / Bolt.last.from.y) - _hub()
	return Vector2(p.x, p.z).limit_length(260.0)

## Before a stroke it gathers in the eye of the wheel: a flicker from within, growing.
static func _gathers() -> float:
	var to := INF
	if village(): to = float(_plan.strike) - t
	elif took != null: to = AFTER.strike - since
	if to < -0.05 or to > 1.6: return 0.0
	return smoothstep(1.6, 0.0, to) * (0.10 + 0.30 * maxf(0.0, sin(_clk * 31.0) * sin(_clk * 13.7 + 1.0)))

## The sky and what is in the air, a little further on.
static func _breathe(dt: float) -> void:
	_clk += dt * (1.0 - 0.94 * hush)
	if _on and is_instance_valid(_wheel):
		var out := smoothstep(AFTER.clear, AFTER.end - 3.0, since) if took != null else 0.0
		var P := {"much": lerpf(0.42, 1.0, smoothstep(_plan.storm[0] - 6.0, _plan.storm[1], t)) * (1.0 - smoothstep(0.55, 1.0, out)), "eye": lerpf(1.0, 9.0, smoothstep(0.0, 1.0, out)), "fade": here() * (1.0 - out), "turn": _turn, "warm": 1.0 - smoothstep(0.0, 0.5, out), "root": maxf(Bolt.light, _gathers()), "from": _rooted()}
		for k: String in P: _wheel_mat.set_shader_parameter(k, P[k])
		Clouds.away = here() * (1.0 - _homeward())
	for n: String in _air:
		var q: Array = _air[n]
		var to: float = q[3] if _on or n == "soul" else 0.0
		q[2] = move_toward(q[2], to, dt * (0.14 if n == "drift" else 0.5))
		q[0].visible = q[2] > 0.0
		if not q[0].visible: continue
		q[1].set_shader_parameter("much", q[2])
		if n != "soul": q[1].set_shader_parameter("clk", _clk)

const FLIES := {"leaves": 260, "embers": 150, "drift": 520, "soul": 130}
static func _flies(n: String) -> Array:
	if not _air.has(n):
		var r := RandomNumberGenerator.new()
		r.seed = n.length() * 77
		var L: Array[Color] = []
		for i: int in FLIES[n]: L.append(Color(r.randf(), r.randf(), r.randf(), r.randf()))
		var m := MeshInstance3D.new()
		m.mesh = Flame.cards(L, -1.0, 1.0, -1.0, 1.0)
		var mat := ShaderMaterial.new()
		mat.shader = load("res://shaders/rite_air.gdshader")
		mat.set_shader_parameter("what", FLIES.keys().find(n))
		m.material_override = mat
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.custom_aabb = AABB(Vector3.ONE * -1e5, Vector3.ONE * 2e5)
		m.visible = false
		it.add_child(m)
		_air[n] = [m, mat, 0.0, 0.0]
	return _air[n]

static func _tell(n: String, P: Dictionary) -> void:
	for k: String in P: _flies(n)[1].set_shader_parameter(k, P[k])

const LEAF := {"summer": ["#4a5a24", "#7d8440"], "autumn": ["#a8661c", "#c89a30"], "winter": ["#6a5436", "#8a744e"], "spring": ["#7a6a40", "#6f8434"]}
## What comes down when the season has turned: how it looks, its colours, how large, how fast it sinks.
const COMES := {"winter": [1, "#c9d6ea", "#eef3f8", 0.020, 0.85], "spring": [2, "#e9b6c2", "#f4ece4", 0.030, 0.55], "autumn": [0, "#b8791e", "#d6ae3c", 0.052, 0.75], "summer": [3, "#e6dcb4", "#f4eed2", 0.034, 0.22]}

static func _drifts() -> void:
	var c: Array = COMES.get(_how.get("next", ""), COMES.autumn)
	_tell("drift", {"form": c[0], "colA": Sky3.hex(c[1]), "colB": Sky3.hex(c[2]), "size": c[3], "sink": c[4]})
	_flies("drift")[3] = 1.0

# ---------------------------------------------------------------- what burns

const BOWL := 0.80               ## so high over its foot the fire lies in a bowl
const TIP := 0.40                ## and so far from his hand the head of a torch is

## Nothing burns in the air (Robin, 2026-12-29: "There was fire spawned in the air"): a flame hangs on the bowl or in the hand that bears it, goes where that goes and is gone when it is gone.
static func _make_fires() -> void:
	if village(): for q: Array in BOWLS: _burns(it, by(_a, q[0], q[1]) + Vector3(0, BOWL - 0.02, 0), 0.85, 3.4, 12.0)
	else: for q: Array in _own_bowls: _burns(q[0], q[0].global_position + Vector3(0, BOWL * float(q[1]), 0), 0.80 if q[1] == 1.0 else 0.34, 3.4 if q[1] == 1.0 else 1.7, 12.0 if q[1] == 1.0 else 7.0)
	_sparks()
	var c: Array = LEAF.get(Play.S.season, LEAF.summer)
	_tell("leaves", {"at": Vector3(_a.x, _a.y, _a.z), "colA": Sky3.hex(c[0]), "colB": Sky3.hex(c[1]), "size": 0.050})

static func _burns(on: Node3D, p: Vector3, size: float, e: float, reach: float) -> void:
	var f := Flame.make(size)
	on.add_child(f)
	f.global_transform = Transform3D(Basis(), p)
	f.visible = false
	var s := Lights.source(p + Vector3(0, 0.45 + size * 0.75, 0), 0.0, reach, Lights.FIRE, 1.0)
	s.under = false
	_fires.append([f, s, size, 0.0, false, e])

## Sparks fly up from what burns already.
static func _sparks() -> void:
	var L := PackedVector4Array()
	for f: Array in _fires:
		if not f[4] or L.size() > 7: continue
		var p: Vector3 = f[0].global_position
		L.append(Vector4(p.x, p.y + 0.12, p.z, minf(1.0, f[2])))
	var n := L.size()
	L.resize(8)
	_tell("embers", {"fires": L, "burning": n})

static func _fire(dt: float) -> void:
	_fires = _unborne(_fires)
	for i in _fires.size():
		var q: Array = _fires[i]
		if not q[4] and t > _plan.lamps + i * 0.7:
			q[4] = true
			_sparks()
			if t > 0.2: _sat("torch_on", q[0].global_position, 1.0)
		if q[4]: q[3] = move_toward(q[3], 1.0, dt * (1.6 if _plan.lamps > 0.0 else 9.0))
		var gust := 1.0 + 0.35 * sin(_clk * 3.1 + i) * sin(_clk * 1.7) * (1.0 - hush)
		q[0].visible = q[3] > 0.01
		q[0].set_instance_shader_parameter("size", q[2] * q[3] * (1.0 - 0.45 * hush) * gust)
		q[1].e = q[5] * q[3] * (1.0 - 0.35 * hush)

# ---------------------------------------------------------------- the blood

## Its ways: from the basin to the ground, and on from there to each of the places where a stone will come.
static func _make_blood() -> void:
	var k := 1.0 if village() else 0.70
	var main := []
	for q: Array in WAY:
		var p := by(_a, q[0] * k, q[2] * k)
		main.append([Vector3(p.x, float(_a.y) + q[1] if q[1] > 0.03 else maxf(p.y, float(_a.y) - 0.2) + 0.012, p.z), q[3] * (k if q[3] > 0.2 else 1.0)])
	var long := 0.0
	for i in main.size() - 1: long += (main[i][0] as Vector3).distance_to(main[i + 1][0])
	_ribbon(main, 0.0)
	var from: Vector3 = main[-1][0]
	var ahead := Vector3(sin(_a.a), 0, cos(_a.a))
	for s in up:
		var way := []
		var to := s.at + Vector3(sin(s.yaw), 0, cos(s.yaw)) * 0.42
		var n := int(from.distance_to(to) / 0.13) + 2
		var side := Vector3(to.z - from.z, 0, from.x - to.x).normalized()
		for i in n + 1:
			var u := float(i) / n
			var p := from.lerp(to, u) + side * (sin(u * 7.0 + s.k * 2.1) * 0.13 + sin(u * 17.0 + s.k) * 0.045) * sin(PI * minf(1.0, u * 1.15)) + ahead * 0.45 * sin(PI * u)
			way.append([Vector3(p.x, Land.height(p.x, p.z) + 0.016, p.z), lerpf(0.115, 0.075, u) * (1.0 + 0.3 * sin(u * 11.0 + s.k))])
		_ribbon(way, long - 0.05)

static func _ribbon(way: Array, after: float) -> void:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var g := PackedFloat32Array()
	var uv := PackedVector2Array()
	var ix := PackedInt32Array()
	var s := 0.0
	var o: Vector3 = way[0][0]
	for i in way.size():
		var p: Vector3 = way[i][0]
		var d: Vector3 = way[mini(i + 1, way.size() - 1)][0] - way[maxi(i - 1, 0)][0]
		if i: s += p.distance_to(way[i - 1][0])
		var across := Vector3(d.z, 0, -d.x).normalized() if Vector2(d.x, d.z).length() > absf(d.y) * 0.2 else Vector3(cos(_a.a), 0, -sin(_a.a))
		var no := d.cross(across).normalized()
		if no.dot(Vector3.UP - _back()) < 0.0: no = -no
		for e: float in [-1.0, 1.0]:
			v.append(p - o + across * e * float(way[i][1]))
			n.append(no)
			g.append_array([across.x, across.y, across.z, 1.0])
			uv.append(Vector2(s, e))
		if i: ix.append_array([i * 2 - 2, i * 2 - 1, i * 2, i * 2 - 1, i * 2 + 1, i * 2])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_TANGENT] = g
	a[Mesh.ARRAY_TEX_UV] = uv
	a[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var b := MeshInstance3D.new()
	b.mesh = m
	if _blood_mat == null:
		_blood_mat = ShaderMaterial.new()
		_blood_mat.shader = load("res://shaders/rite_blood.gdshader")
		_blood_mat.render_priority = -18
	b.material_override = _blood_mat
	b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.position = o
	it.add_child(b)
	b.set_instance_shader_parameter("run", 0.0)
	b.set_instance_shader_parameter("own", randf() * 20.0)
	_blood.append([b, after])

## The grass is short round the altar while he is near it, and gives way where the stones are. No snow lies on the cairn on Vardey.
static func _bare() -> void:
	var L := [Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO]
	var dry := RuneCairn._mark()
	if dry: L[3] = Vector4(dry[0], dry[1], -1.9, 0.0)
	if _own_at: L[0] = Vector4(_own_at.x, _own_at.z, 4.4, 0.72)
	if _on or not _left.is_empty():
		L[0] = Vector4(_a.x, _a.z, 4.4, 0.84)
		for i in mini(3, _bare_at.size()): L[i + 1] = Vector4(_bare_at[i].x, _bare_at[i].z, 1.15, 0.97)
	RenderingServer.global_shader_parameter_set("uBare", Projection(L[0], L[1], L[2], L[3]))

# ---------------------------------------------------------------- the stones

## One of the five, with a rune in it.
static func _cut(k: int, id: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _shader
	m.set_shader_parameter("uBand", _bands)
	m.set_shader_parameter("cell", float(k))
	var L := PackedVector4Array()
	if id:
		for l: PackedVector2Array in Runes.strokes(id):
			for i in l.size() - 1: if L.size() < 24: L.append(Vector4(l[i].x, l[i].y, l[i + 1].x, l[i + 1].y))
	m.set_shader_parameter("segs", L.size())
	L.resize(24)
	m.set_shader_parameter("seg", L)
	m.set_shader_parameter("mid", Vector3([0.0, 0.0, 0.02, 0.0, 0.02][k], [1.08, 0.98, 1.10, 1.04, 0.94][k], [0.050, 0.050, 0.048, 0.052, 0.050][k]))
	return m

static func _make_stones() -> void:
	var v := village()
	var spots: Array = SPOTS_V if v else SPOTS
	var ids: Array = ["", _offer[0]] if v else _offer
	var kinds := [0, 2, 1, 3, 4]
	if v: kinds = [3, 0]
	else: kinds.shuffle()
	_bare_at = []
	for i in ids.size():
		var s := Stone.new()
		s.id = ids[i]
		s.k = kinds[i]
		s.at = by(_a, spots[i][0], spots[i][1])
		for j in 24:      # beside a tree, a fire or a wall of his there is none: it comes a little further round
			var f := 0.16 * j
			var p := by(_a, spots[i][0] + f * sin(j * 2.4), spots[i][1] + f * cos(j * 2.4))
			if _free(p, 0.75) and up.all(func(o: Stone) -> bool: return Vector2(o.at.x - p.x, o.at.z - p.z).length() > 1.35) and _far(_a, p) > 1.9:
				s.at = p
				break
		var to := by(_a, 0.2, 6.0 if v else 5.0)
		s.yaw = atan2(to.x - s.at.x, to.z - s.at.z) + randf_range(-0.10, 0.10)
		s.lean = Vector2(randf_range(0.10, 0.17), randf_range(0.10, 0.20) * (1.0 if i % 2 else -1.0))
		s.end = Vector2(randf_range(-0.045, 0.0), randf_range(-0.045, 0.045))
		s.begin = _plan.rise[i]
		s.mat = _cut(s.k, s.id)
		s.m = _piece(s, "blotStone_%d" % (s.k + 1))
		s.m.visible = false
		up.append(s)
		_bare_at.append(s.at)
		_turf(s)

static func _piece(s: Stone, n: String) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = Data.mesh(n)
	m.material_override = s.mat
	it.add_child(m)
	return m

## The ground over it: a lid of the land's own shape and colour that swells and cracks, and six sods that tip off as it breaks through.
static func _turf(s: Stone) -> void:
	if _lid_mat == null:
		_lid_mat = ShaderMaterial.new()
		_lid_mat.shader = load("res://shaders/rite_turf.gdshader")
		_sod_mat = ShaderMaterial.new()
		_sod_mat.shader = load("res://shaders/rite_sod.gdshader")
	s.lid = MeshInstance3D.new()
	s.lid.mesh = _lid(s.at, s.yaw)
	s.lid.material_override = _lid_mat
	s.lid.custom_aabb = AABB(Vector3(-2, -2, -2), Vector3(4, 4, 4))
	s.lid.position = s.at
	s.lid.rotation.y = s.yaw
	s.lid.visible = false
	it.add_child(s.lid)
	s.lid.set_instance_shader_parameter("own", randf() * 9.0)
	for i in 6:
		var m := MeshInstance3D.new()
		m.mesh = Data.mesh("riteSod_%d" % (i % 4 + 1))
		m.material_override = _sod_mat
		m.visible = false
		it.add_child(m)
		s.sods.append([m, [0.35, 1.25, 2.3, 3.45, 4.35, 5.55][i] + randf_range(-0.18, 0.18), randf_range(0.86, 1.05), 0.13 + 0.035 * ((i * 5) % 6), randf_range(-0.5, 0.5), [1.15, 0.75, 1.9, 0.95, 1.4, 0.6][i]])

## A round piece of the ground, finest in the middle, following the land. UV: metres from its middle.
static func _lid(at: Vector3, yaw: float) -> ArrayMesh:
	const RINGS := 26
	const ROUND := 44
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var uv := PackedVector2Array()
	var ix := PackedInt32Array()
	for j in RINGS + 1:
		var r := 1.78 * pow(float(j) / RINGS, 1.15)
		for i in ROUND + 1:
			var u := TAU * i / ROUND
			var q := Vector2(cos(u), sin(u)) * r
			v.append(Vector3(q.x, Land.height(at.x + cos(yaw) * q.x + sin(yaw) * q.y, at.z - sin(yaw) * q.x + cos(yaw) * q.y) - at.y, q.y))
			n.append(Vector3.UP)
			uv.append(q)
			if j and i < ROUND:
				var k := j * (ROUND + 1) + i
				var o := k - ROUND - 1
				ix.append_array([o, k, o + 1, o + 1, k, k + 1])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_TEX_UV] = uv
	a[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m

static func _stone(s: Stone, dt: float) -> void:
	if t < s.begin: return
	var was := s.u
	if s.u == 0.0:
		_sat("stone_rise", s.at + Vector3(0, 0.3, 0), 1.0)
		s.m.visible = true
		s.lid.visible = true
	s.u = clampf((t - s.begin) / RISE, 0.001, 1.0)
	if was < 1.0: _heave(s, s.u, was, dt)
	if s.u >= 1.0 and not s.gone:      # the blood finds the band when the stone stands, then the rune
		var a := t - s.begin - RISE
		s.band = clampf(a / 2.6, 0.0, 1.0)
		if not village():
			if took == null: s.fill = clampf((a - 1.4) / 1.7, 0.0, 1.0)
		if a > (0.3 if village() else 1.4) and not _said.has("fill %d" % s.k):
			_said["fill %d" % s.k] = true
			_sat("rune_fill", s.at + Vector3(0, 1.0, 0), 0.9)
		s.hot = maxf(0.0, s.hot - dt / 3.4)
	_paint(s)
	for q: Array in s.bits: _falls(q, dt)

static func _paint(s: Stone) -> void:
	for q: Array in [["band", s.band], ["fill", s.fill], ["look", s.look], ["hot", s.hot], ["mud", lerpf(1.0, 0.55, smoothstep(0.6, 1.0, s.u))], ["beat", _clk * 3.4]]: s.mat.set_shader_parameter(q[0], q[1])

## Out of the ground: it swells, it cracks, it bursts, and the stone comes in three heaves, leaning; then it rights itself and knocks home.
static func _heave(s: Stone, u: float, was: float, dt: float) -> void:
	var H: float = TALL[s.k]
	var w := clampf((u - 0.15) / (KNOCK - 0.13), 0.0, 1.0)
	var r := clampf(pow(w, 1.18) + 0.040 * sin(w * TAU * 3.0) * (1.0 - w), 0.0, 1.0)
	var right := smoothstep(0.70, KNOCK, u)
	var over := exp(-maxf(0.0, u - KNOCK) * 26.0) * sin(maxf(0.0, u - KNOCK) * 90.0) * 0.022
	var rock := sin(t * 23.0) * 0.006 * (1.0 - right) * smoothstep(0.1, 0.2, u)
	var L := s.lean.lerp(s.end, right) + Vector2(over + rock, over * 0.6)
	s.m.transform = Transform3D(Basis(Vector3.UP, s.yaw) * Basis.from_euler(Vector3(L.x, 0, L.y)), s.at + Vector3(0, lerpf(-(H + 0.30), 0.0, r), 0))
	s.lid.set_instance_shader_parameter("up", smoothstep(0.0, 0.20, u) * lerpf(1.0, 0.62, smoothstep(0.7, 1.0, u)))
	s.lid.set_instance_shader_parameter("open", smoothstep(0.13, 0.34, u))
	s.lid.set_instance_shader_parameter("shake", 1.0 - smoothstep(0.80, 0.90, u))
	for q: Array in s.sods: _tips(s, q, u)
	var edge := s.at + Vector3(0, 0.12, 0)
	if was < 0.15 and u >= 0.15:
		_burst("clod", edge, 26, 0.9, 1.25)
		_cloud(edge, Vector3(0, 0.9, 0), 1.7)
	for i in 14: if was < 0.19 + i * 0.045 and u >= 0.19 + i * 0.045:
		var a := randf() * TAU
		var p := s.at + Vector3(cos(a) * 0.45, 0.16, sin(a) * 0.30)
		_burst("clod" if i % 3 else "stone", p, 5, 0.25, 0.62, Vector3(cos(a), 0.2, sin(a)) * 0.8)
		if i % 4 == 0: _cloud(p, Vector3(cos(a), 0.3, sin(a)) * 0.7, 0.8)
	if was < KNOCK and u >= KNOCK:
		_cloud(edge, Vector3(0, 0.5, 0), 2.0)
		_burst("clod", edge, 14, 0.9, 0.8)
		_burst("stone", edge + Vector3(0, 0.5, 0), 10, 0.7, 0.6)
		s.solid = [s.at.x, s.at.z, 0.50, s.at.y + H, s.at.y - 1.0, "rune", 0]
		Things.solid(s.solid)
	var h: Hero = Main.it.hero      # who stands on the place is pushed off it
	var d := Vector2(h.p.x - s.at.x, h.p.z - s.at.z)
	if u > 0.10 and d.length() < 1.0 and h.fixed == null:
		var n := d.normalized() if d.length() > 0.05 else Vector2(sin(_a.a), cos(_a.a))
		h.p += Vector3(n.x, 0, n.y) * dt * 2.4

## A sod: it lies in the ground, is lifted at its inner edge, tips over outward and slides down the heap.
static func _tips(s: Stone, q: Array, u: float) -> void:
	var m: MeshInstance3D = q[0]
	m.visible = u > q[3]
	if not m.visible: return
	var v := smoothstep(q[3], q[3] + 0.36, u)
	var a: float = q[1] - s.yaw
	var out := Vector3(cos(a), 0, sin(a))
	var r: float = q[2] * lerpf(0.42, 0.98, v) * lerpf(1.0, 0.80, absf(out.dot(Vector3(sin(s.yaw), 0, cos(s.yaw)))))
	var p := s.at + out * r
	p.y = Land.height(p.x, p.z) + 0.02 + 0.20 * sin(PI * minf(1.0, v * 1.15)) + 0.075 * v
	m.transform = Transform3D(Basis(Vector3.UP.cross(out).normalized(), q[5] * v) * Basis(Vector3.UP, a + q[4] + 1.57), p)
	m.set_instance_shader_parameter("lay", Vector3(p.x, p.z, 0))

## The way from a stone to whoever stands nearest: what flies off it flies away from there. (A slab went through Hallveig.)
static func _from_whom(at: Vector3) -> Vector3:
	var p: Vector3 = Main.it.hero.p
	if _village_on and _souls.has("Hallveig"):
		var q: Folk.Soul = _souls.Hallveig.q
		if Vector2(q.x - at.x, q.z - at.z).length() < Vector2(p.x - at.x, p.z - at.z).length(): p = Vector3(q.x, at.y, q.z)
	var d := Vector3(p.x - at.x, 0, p.z - at.z)
	return d.normalized() if d.length() > 0.1 else _back()

## Lightning has struck it: the foot stays, the rest flies and lies there.
static func _breaks(s: Stone, from: Vector3) -> void:
	s.gone = true
	s.m.visible = false
	var T := s.m.transform
	for i in 6:
		var m := _piece(s, "blotStone_%d_p%d" % [s.k + 1, i])
		var c := m.mesh.get_aabb().get_center()
		m.transform = T
		if i == 0:
			m.transform = Transform3D(T.basis * Basis.from_euler(Vector3(-0.10, 0, 0.07)), T.origin - Vector3(0, 0.05, 0))
			s.bits.append([m, c, Vector3.ZERO, Vector3.ZERO, true, T * c, T.basis, 0.15])
			continue
		var at := T * c
		var out := (at - from) * Vector3(1, 0, 1)
		out = out.normalized() + Vector3(randf_range(-0.6, 0.6), 0, randf_range(-0.6, 0.6))
		var v := out * randf_range(1.3, 2.9) + T.basis.z * randf_range(-0.9, 1.8) + Vector3(0, 1.2 + i * 0.62 + randf() * 0.7, 0)
		s.bits.append([m, c, v, Vector3(randf_range(-3, 3), randf_range(-2, 2), randf_range(-3, 3)), false, at, T.basis, 0.15])
	_burst("stone", s.at + Vector3(0, 1.0, 0), 60, 1.0, 1.9)
	_burst("spark", s.at + Vector3(0, 1.2, 0), 46, 0.8, 1.6)
	for i in 4:      # stone dust, thrown out to all sides and not in one bank before everything
		var a := i * 1.57 + randf()
		if not _dumb: Dust.puff(s.at + Vector3(sin(a) * 0.3, 0.3 + i * 0.35, cos(a) * 0.3), Vector3(sin(a) * 2.4, 2.0, cos(a) * 2.4), 1.15, false, 0.42)
	_sat("stone_shatter", s.at + Vector3(0, 0.8, 0), 1.1)
	if s.solid: Things.drop_solid(s.solid)
	s.solid = [s.at.x, s.at.z, 0.42, s.at.y + 0.5, s.at.y - 1.0, "rune", 0]
	Things.solid(s.solid)

static func _falls(q: Array, dt: float) -> void:
	if q[4]: return
	var v: Vector3 = q[2]
	v.y -= 13.0 * dt
	var at: Vector3 = q[5] + v * dt
	var b: Basis = q[6]
	var w: Vector3 = q[3]
	if w.length() > 0.01: b = Basis(w.normalized(), w.length() * dt) * b
	var g := Land.height(at.x, at.z) + float(q[7])
	if at.y < g:
		at.y = g
		if v.y < -1.6:
			_burst("clod", at - Vector3(0, 0.1, 0), 6, 0.3, 0.6)
			_cloud(at - Vector3(0, 0.1, 0), Vector3(v.x, 0.3, v.z) * 0.2, 0.7)
		v = Vector3(v.x * 0.52, -v.y * 0.26 if v.y < -1.0 else 0.0, v.z * 0.52)
		w *= 0.45
	if at.y < g + 0.03:      # it comes to lie on its flat
		var z := b.z.normalized()
		var ax := z.cross(Vector3.UP * (1.0 if z.y >= 0.0 else -1.0))
		if ax.length() > 0.01: b = Basis(ax.normalized(), ax.length() * minf(1.0, dt * 9.0)) * b
		if v.length() < 0.12 and ax.length() < 0.10: q[4] = true
	q[2] = v
	q[3] = w
	q[5] = at
	q[6] = b.orthonormalized()
	(q[0] as MeshInstance3D).transform = Transform3D(q[6], at) * Transform3D(Basis(), -(q[1] as Vector3))

## The one he turns to wakes: the blood in its rune stirs and it is warm in the bottom of the cut.
static func _look(dt: float) -> void:
	var h: Hero = Main.it.hero
	var best: Stone = null
	var m := 1e9
	if ready():
		for s in up:
			var d := _far(s.at, h.p)
			var off := absf(angle_difference(Main.it.view.yaw, atan2(s.at.x - h.p.x, s.at.z - h.p.z)))
			if d < 4.2 and off < 1.0 and d + off * 1.8 < m:
				m = d + off * 1.8
				best = s
	for s in up:
		var to := 1.0 if s == best or took and took == s.id and since < 2.4 else 0.0
		if to > 0.0 and s.look == 0.0 and took == null: _sat("rune_look", s.at + Vector3(0, 1.0, 0), 0.8)
		s.look = move_toward(s.look, to, dt * (1.8 if to > 0.0 else 1.1))

# ---------------------------------------------------------------- the choice, and what comes of it

## He takes one, or the lightning has chosen.
static func take(id: String) -> void:
	if took != null: return
	took = id
	since = 0.0
	if own(): for s in up: if s.id == id and id: _drink(s)
	_taken.call(id)

## The stones he can take, for E.
static func what(add: Callable, p: Vector3) -> void:
	if not ready(): return
	for s in up:
		var d := _far(s.at, p)
		if d >= REACH: continue
		d -= 0.7 * cos(angle_difference(Main.it.view.yaw, atan2(s.at.x - p.x, s.at.z - p.z)))      # between two it is the one he looks at
		add.call("Take " + Runes.called(s.id).replace("The ", "the "), s.at.x + sin(s.yaw) * 0.2, s.at.y + 1.95, s.at.z + cos(s.yaw) * 0.2, -1.2 + d, take.bind(s.id), {"sub": Runes.does(s.id)})

## All that is offered him while it goes on.
static func asks_him(p: Vector3) -> Variant:
	var all := []
	var add := func(label: String, x: float, y: float, z: float, d: float, go: Callable, more := {}):
		var o := {"label": label, "x": x, "y": y, "z": z, "d": d, "go": go}
		o.merge(more)
		all.append(o)
	what(add, p)
	if village(): Ch1.at_the_stone(add, p)
	var best: Variant = null
	for o: Dictionary in all: if best == null or o.d < best.d: best = o
	return best

static var _flow := -1.0         ## seconds since the blood began to go out of a stone into his hand
static var _from: Stone
static func _drink(s: Stone) -> void:
	_from = s
	_flow = 0.0
	var f := s.at + Vector3(sin(s.yaw), 0, cos(s.yaw)) * FACE + Vector3(0, 1.05, 0)
	_tell("soul", {"at": f, "clk": 0.0})
	_flies("soul")[2] = 1.0
	_flies("soul")[3] = 1.0
	_sat("rune_take", f, 1.0)

static func _flows(dt: float) -> void:
	if _flow < 0.0: return
	_flow += dt
	var hand: Node3D = Main.it.hero.fig.place("R")
	_tell("soul", {"clk": _flow, "to": hand.global_position if hand else Main.it.hero.p + Vector3(0, 1.1, 0)})
	_from.fill = 1.0 - smoothstep(0.15, 2.0, _flow)
	if is_instance_valid(_from.m): _from.mat.set_shader_parameter("fill", _from.fill)
	if _flow > 2.6:
		_flies("soul")[3] = 0.0
		_flow = -1.0

## The village's stroke comes by the clock: the long sound that rises to it, a breath held, then the light.
static func _comes_down() -> void:
	if took != null: return
	if _once("long", _plan.strike + Bolt.LEAD - LONG): _say("rite_rise", 0.8)
	hush = smoothstep(_plan.still - 0.25, _plan.still + 0.15, t)
	if _once("still", _plan.still): _stills()
	if t >= _plan.strike:
		hush = 0.0
		take(_offer[0])

static func _stills() -> void:
	if _dumb: return
	Snd.rite(-1.0)
	Snd.quiet(0.0, 0.35)

static func _after() -> void:
	var k := _storm()
	_flies("leaves")[3] = 0.15 + 0.85 * k if took == null or since < AFTER.clear + 2.0 else 0.0
	_flies("embers")[3] = 0.35 + 0.65 * k if _fires.any(func(q: Array) -> bool: return q[4]) else 0.0
	if took == null: return
	var S := 0.0
	if own():
		S = AFTER.strike
		hush = smoothstep(AFTER.still, AFTER.still + 0.35, since) if since < S else 0.0
		if since >= AFTER.still and not _said.has("still"):
			_said["still"] = true
			_stills()
	var i := 0
	for s in up:
		if own() and s.id == took and took: continue
		if since >= S + i * AFTER.next and not s.home: _hit(s, i == 0)
		i += 1
	if up.is_empty() and since >= S and not _said.has("only"):      # no rune left to give him: the answer is the stroke alone, into the turf before the altar
		_said["only"] = true
		wet = 1.0
		if not _dumb: Bolt.onto(_at(Vector3(0.4, 3.0, 0.05)), 1.0, {"from": _hub()})
	if village(): for s in up: if s.id and s.home and s.hot > 0.0 and s.hot < 0.45: s.fill = 1.0 - s.hot / 0.45
	if since >= AFTER.breath and not _said.has("breath"):
		_said["breath"] = true
		if not _dumb: Snd.quiet(1.0, 6.0)
		_say("rite_voice", 0.7)
	if since >= AFTER.clear and not _said.has("late"):      # under the light of it nobody sees the hour go on: it is the night that has come when it lets go, and the sky does not turn back to dusk
		_said["late"] = true
		var D: Dictionary = Play.S.day
		if D.t > 4.4 and D.t < 22.3: D.t = 22.3
	if since >= AFTER.drift and not _said.has("drift"):
		_said["drift"] = true
		_drifts()
	for q: Array in _blood: q[0].set_instance_shader_parameter("dry", smoothstep(3.0, AFTER.end, since))

## The stroke into a stone: it breaks, or in the village's, the rune is written in it.
static func _hit(s: Stone, first: bool) -> void:
	s.home = true
	wet = 1.0
	var top := s.at + Vector3(0, TALL[s.k] * 0.92, 0)
	if not _dumb: Bolt.onto(top, 1.0 if first else 0.7, {"burn": false, "from": _hub()})
	var writes: bool = village() and s.id != ""
	_then(Bolt.LEAD + 0.03, func() -> void:
		if not is_instance_valid(s.m): return
		if writes:
			s.hot = 1.0
			_burst("spark", s.at + Vector3(0, 1.1, 0), 50, 0.7, 1.4)
			_burst("stone", s.at + Vector3(0, 1.1, 0), 22, 0.6, 1.0)
		else: _breaks(s, s.at + _from_whom(s.at) * 0.4)
		Bolt.burn(s.at, 1.4))

# ---------------------------------------------------------------- the stones that stay: his library, and the village's

static var _shelf: Array = []

## A stone of a rune, set up at a given height and turned as it stands: "rune_<id>" red with his blood, "rune_<id>_off" as it was cut, dry.
static func stand(name_: String, tall: float, at: Vector3, turn: Vector3) -> MeshInstance3D:
	var id := name_.trim_prefix("rune_").trim_suffix("_off")
	var woken := not name_.ends_with("_off")
	var s := Stone.new()
	s.k = absi(hash(id)) % 5
	s.mat = _cut(s.k, id)
	s.m = _piece(s, "blotStone_%d" % (s.k + 1))
	for q: Array in [["band", 1.0 if woken else 0.0], ["fill", 1.0 if woken else 0.0], ["mud", 0.35]]: s.mat.set_shader_parameter(q[0], q[1])
	s.m.scale = Vector3.ONE * tall / float(TALL[s.k])
	s.m.position = at
	s.m.rotation = turn
	_shelf = _shelf.filter(func(q: Array) -> bool: return is_instance_valid(q[0]) and not q[0].is_queued_for_deletion())
	_shelf.append([s.m, s.mat, 0.0, woken])
	return s.m

## A small stone he stands before wakes as the great ones do.
static func _shelf_wakes(dt: float) -> void:
	var h: Hero = Main.it.hero
	for q: Array in _shelf:
		if not is_instance_valid(q[0]): continue
		var p: Vector3 = q[0].position
		var to := 0.8 if q[3] and Vector2(p.x - h.p.x, p.z - h.p.z).length() < 1.6 and absf(angle_difference(h.yaw, atan2(p.x - h.p.x, p.z - h.p.z))) < 1.0 else 0.0
		if to == 0.0 and q[2] == 0.0: continue
		q[2] = move_toward(q[2], to, dt * 1.5)
		q[1].set_shader_parameter("look", q[2])
		q[1].set_shader_parameter("beat", _clk * 3.4)

## What stands round his own altar beside what he has built: two great bowls for fire and two small ones by the slab's ends, two poles with skulls and cloth. a: null when he has none.
## [model, to the side, out, how wide, how high it is solid, how large]
const STANDS := [["riteBowl", -3.55, 4.3, 0.36, 1.0, 1.0], ["riteBowl", 3.75, 4.1, 0.36, 1.0, 1.0], ["riteBowl", -1.42, 0.42, 0.20, 0.5, 0.52], ["riteBowl", 1.46, 0.36, 0.20, 0.5, 0.52], ["ritePole_1", -1.75, -1.35, 0.12, 2.4, 1.0], ["ritePole_2", 1.8, -1.15, 0.12, 2.4, 1.0]]
static var _own_at := {}
static var _own_bowls: Array = []       ## [the node, how large]
static var _own_stands := {}            ## which of STANDS: {p, nodes, solid}
static func dress_own(a: Variant) -> void:
	if own() and a != null: return      # nothing is moved while the rite is held; it is looked at again when it is over
	var was := _own_stands
	_own_stands = {}
	_own_bowls = []
	for i: int in was: Things.drop_solid(was[i].solid)
	var before := _own_at
	_own_at = _place(a) if a != null else {}
	if before != _own_at:
		for i: int in was: _unstand(was[i])
		was = {}
	if a != null:
		var there := _a
		_a = _own_at
		for i in STANDS.size():
			var q: Array = STANDS[i]
			for f: float in [1.0, 0.86, 1.16, 0.72, 1.3]:      # where he has something else already it stands a little nearer or further off
				var p := by(_a, float(q[1]) * f, float(q[2]) * f)
				if not _free(p, q[3]): continue
				if was.has(i) and was[i].p.distance_to(p) < 0.01: _own_stands[i] = was[i]      # it has not moved: what burns in it burns on
				else: _own_stands[i] = _set_up(q, p)
				var s := [p.x, p.z, q[3], p.y + float(q[4]), p.y - 0.5, "rite", 0]
				Things.solid(s)
				_own_stands[i].solid = s
				if q[0] == "riteBowl": _own_bowls.append([_own_stands[i].nodes[0], q[5]])
				break
		_a = there
	for i: int in was: if not _own_stands.has(i) or _own_stands[i] != was[i]: _unstand(was[i])
	_bare()

static func _set_up(q: Array, p: Vector3) -> Dictionary:
	var turn: float = _a.a + float(q[1]) * 0.17
	var l := []
	for n: String in [q[0]] + ([q[0] + "c", "altarOwnCloth"] if q[0] == "ritePole_1" else [q[0] + "c"] if q[0] == "ritePole_2" else []):
		var m := Things.it.one(n)
		it.add_child(m)
		m.position = p if n != "altarOwnCloth" else Vector3(_a.x, _a.y, _a.z)
		m.rotation.y = turn if n != "altarOwnCloth" else float(_a.a)
		m.scale = Vector3.ONE * float(q[5])
		l.append(m)
	return {"p": p, "nodes": l, "solid": []}

static func _unstand(o: Dictionary) -> void:
	for n: Variant in o.nodes: if is_instance_valid(n): n.queue_free()

## The stone the first lightning wrote in stands by the village's altar ever after. dry: he has taken what was in it. {m, x, y, z}
static var _ar: Stone = null
static func stays(dry: bool) -> Dictionary:
	if _ar == null or not is_instance_valid(_ar.m):
		_a = _place(Ch1.altar())
		var s := Stone.new()
		s.id = "ar"
		s.at = by(_a, SPOTS_V[1][0], SPOTS_V[1][1])
		var to := by(_a, 0.2, 6.0)
		s.yaw = atan2(to.x - s.at.x, to.z - s.at.z)
		s.u = 1.0
		s.band = 1.0
		s.fill = 1.0
		s.mat = _cut(0, "ar")
		s.m = _piece(s, "blotStone_1")
		s.m.transform = Transform3D(Basis(Vector3.UP, s.yaw) * Basis.from_euler(Vector3(-0.03, 0, 0.02)), s.at)
		s.solid = [s.at.x, s.at.z, 0.50, s.at.y + 2.0, s.at.y - 1.0, "rune", 0]
		Things.solid(s.solid)
		_ar = s
	if dry and _flow < 0.0: _ar.fill = 0.0
	_paint(_ar)
	return {"m": _ar.m, "x": _ar.at.x, "y": _ar.at.y, "z": _ar.at.z}

## He lays his hand on it, and what is in it goes into him.
static func give() -> void:
	for s in up: if s.id == "ar": _ar = s
	stays(false)
	_drink(_ar)

# ---------------------------------------------------------------- the village's place

const BOWLS := [[-3.05, -0.55], [3.05, -0.55], [-3.9, 4.5], [3.9, 4.4]]      ## two by the posts, and two before where the stones come, that light their faces
const RING := [[1, 52.0, 7.4, 0.06], [2, 88.0, 7.1, -0.05], [3, 124.0, 7.5, 0.04], [4, 154.0, 7.9, -0.07], [5, -50.0, 7.2, -0.04], [6, -86.0, 7.4, 0.05], [3, -121.0, 7.0, -0.06], [2, -152.0, 7.7, 0.08]]      ## which, how far round from straight before the altar, how far out, how it leans
const POLES := [[1, -2.35, -2.35, 0.25], [2, 2.45, -2.2, -0.3], [3, 0.35, -3.3, 0.05]]

## The village's altar is a place worth going to at any hour: a ring of old stones, two bowls for fire, skulls and cloth on poles.
static func _dress() -> void:
	var a: Variant = Ch1.altar()
	if a == null: return
	var A := _place(a)
	Things.put("altarCloth", A.x, A.z, {"y": A.y, "ry": A.a})
	for q: Array in RING:
		var u := deg_to_rad(q[1])
		var p := by(A, sin(u) * float(q[2]), cos(u) * float(q[2]))
		Things.put("riteRing_%d" % q[0], p.x, p.z, {"ry": A.a + u + PI + 0.12 * sin(u * 5.0), "rz": q[3], "rx": q[3] * 0.5, "sink": 0.04, "r": 0.52, "top": 2.0})
	for q: Array in BOWLS:
		var p := by(A, q[0], q[1])
		Things.put("riteBowl", p.x, p.z, {"ry": q[0], "r": 0.40, "top": 1.0, "sink": 0.02})
	for q: Array in POLES:
		var p := by(A, q[1], q[2])
		Things.put("ritePole_%d" % q[0], p.x, p.z, {"y": p.y, "ry": A.a + q[3], "r": 0.12, "top": 2.4})
		Things.put("ritePole_%dc" % q[0], p.x, p.z, {"y": p.y, "ry": A.a + q[3]})
	Land.trodden(A.x + sin(A.a) * 0.8, A.z + cos(A.a) * 0.8, 3.4)
	if Play.S.c1.get("blot", 0) > 2 or Play.S.c1.get("rite"): stays(Play.S.c1.get("blot", 0) > 2)

# ---------------------------------------------------------------- the village's people

## who: where he begins and by which ways he goes to where he stands (to the side and out), and what he has in his hand
const PEOPLE := {
	"Hallveig": [[[-1.95, 0.30]], ""], "Arnfinn": [[[3.75, -2.75]], "drumClub"], "Eyvind": [[[-3.9, -2.7]], ""],
	"Gorm": [[[-1.6, -4.3], [3.2, -4.3], [5.0, -1.2], [5.35, 2.55]], "torch"], "Ketil": [[[-3.2, -4.45], [3.3, -4.4], [5.0, -1.6], [5.0, 0.2]], "torch"], "Dagny": [[[-4.8, -4.6], [3.3, -4.6], [4.95, -1.75]], "torch"],
	"Old Aslak": [[[-5.2, -5.6], [-4.7, -3.0], [-5.3, 0.0], [-4.3, 2.4]], ""], "Gunnhild": [[[-6.4, -7.2], [-4.7, -4.6], [-5.0, 0.3]], "torch"], "Bera": [[[-7.7, -8.8], [-4.8, -4.8], [-4.95, -1.5]], "torch"]}
static var _village_on := false
static var _souls := {}          ## name: {q, flame, light, pace}
static var _drum: Node3D
static var _lur: Node3D
static var _bowl: Node3D
static var _beat := -9.0         ## when the drum was last struck, on this scene's clock
static var _horn := 0.0
static var _hits := 0

static func _people_come() -> void:
	_village_on = true
	_souls = {}
	_hits = 0
	_beat = -9.0
	_horn = 0.0
	for q: Folk.Soul in Folk.of(0):
		if not PEOPLE.has(q.n):      # the children, and those who came to the village since (src/households.gd): there is a place in the ring for these nine only. They are asleep
			Folk.abed(q)
			continue
		var P: Array = PEOPLE[q.n]
		var L := PackedVector2Array()
		for w: Array in P[0]:
			var p := by(_a, w[0], w[1])
			L.append(Vector2(p.x, p.z))
		var last := L[-1]
		Folk.put(q.n, last.x, last.y, atan2(float(_a.x) - last.x, float(_a.z) - last.y))
		_souls[q.n] = {"q": q, "pace": q.pace}
		if q.spot == null: continue
		q.spot.tool = P[1]
		if L.size() > 1:
			q.x = L[0].x
			q.z = L[0].y
			q.level = Land.height(q.x, q.z)
			q.y = q.level
			q.path = L
			q.pi = 1
			q.st = "walk"
			q.yaw = atan2(L[1].x - L[0].x, L[1].y - L[0].y)
			q.pace = 1.14
		if q.bowl:      # called from his meal: the spoon is laid by before the torch is taken, or it went with the spoon
			q.bowl = false
			Supper.bowl(q.fig, false)
		q.tool = ""
		Folk._take(q, P[1])
		if P[1] == "torch":
			var f := Flame.make(0.40)
			q.fig.place("R").add_child(f)
			f.position = Vector3(0, TIP, 0)
			var s := Lights.source(Vector3(q.x, q.y + 2.0, q.z), 0.0, 9.0, Lights.FIRE, 1.0)
			s.under = false
			_souls[q.n].merge({"flame": f, "light": s})
	_drum = Things.it.one("riteDrum")
	it.add_child(_drum)
	var d := by(_a, 3.15, -2.15)
	var who := by(_a, 3.75, -2.75)
	_drum.position = d
	_drum.rotation.y = atan2(who.x - d.x, who.z - d.z)

static func _people_go() -> void:
	_village_on = false
	for n: String in _souls:
		if _souls[n].has("flame"): _lays_by(_souls[n].q)
		_torch_out(_souls[n])
		_souls[n].q.pace = _souls[n].pace
	for n: Variant in [_lur, _bowl, _drum]: if n != null and is_instance_valid(n): n.queue_free()
	_drum = null
	_lur = null
	_bowl = null
	_souls = {}

static func _torch_out(o: Dictionary) -> void:
	if o.has("flame") and is_instance_valid(o.flame): o.flame.queue_free()
	if o.has("light"): Lights.drop(o.light)
	o.erase("flame")
	o.erase("light")

## They go to their meal, those with torches with them in their hands until they are there. The drum stays until it is over.
static func people_leave() -> void:
	if not _village_on: return
	_village_on = false
	Folk.release(0)
	if is_instance_valid(_lur): _lur.queue_free()
	_lur = null
	for n: String in _souls:
		_souls[n].q.pace = _souls[n].pace
		_souls[n].q.t = randf() * 2.5

## The flame hangs in the hand; its light goes with it, and there is none where he is not seen or his hand is empty.
static func _torch_on(o: Dictionary) -> void:
	if not o.has("flame"): return
	if not is_instance_valid(o.flame) or not is_instance_valid(o.q.fig): return _torch_out(o)
	var bears: bool = o.q.fig.held_n.get("R") == "torch"
	o.flame.visible = bears
	o.flame.set_instance_shader_parameter("size", 0.40 * (1.0 - 0.4 * hush))
	o.light.at = o.flame.global_position + Vector3(0, 0.30, 0)
	o.light.e = 1.9 * (1.0 - 0.45 * hush) if bears and o.flame.is_visible_in_tree() else 0.0

## Whether he goes home from it with his torch still in his hand.
static func bears(q: Folk.Soul) -> bool: return not _village_on and _souls.has(q.n) and _souls[q.n].has("flame")

## The burnt-out torch goes out of his hand.
static func _lays_by(q: Folk.Soul) -> void:
	if q.tool == "torch": q.tool = ""
	if is_instance_valid(q.fig) and q.fig.held_n.get("R") == "torch": q.fig.hold("R", q.tool if q.tool else null)

## On the way to the fire with their torches still in hand; when they stand there they are put out, and so is that of one who does not go at all or is on his way for ever.
static func _homegoers(dt: float) -> void:
	for n: String in _souls:
		var o: Dictionary = _souls[n]
		if not o.has("flame"): continue
		o.gone = o.get("gone", 0.0) + dt
		var walks: bool = o.q.st == "walk"
		if walks: o.walked = true
		if not is_instance_valid(o.q.fig) or not walks and (o.get("walked") or o.gone > 3.5) or o.gone > 90.0 or not o.q.fig.visible:
			_torch_out(o)
			_lays_by(o.q)
			continue
		o.q.fig.hold("R", "torch")
		_torch_on(o)

## Who is still on his way to his place stands there: it has run on under the dark.
static func _settle() -> void:
	for n: String in _souls:
		var q: Folk.Soul = _souls[n].q
		if q.st != "walk" or q.path.is_empty(): continue
		var last: Vector2 = q.path[-1]
		q.x = last.x
		q.z = last.y
		q.level = Land.height(q.x, q.z)
		q.y = q.level
		q.st = "stay"
		q.yaw = atan2(float(_a.x) - q.x, float(_a.z) - q.z)

static func _village(dt: float) -> void:
	if not _village_on: return
	var P := _plan
	for n: String in _souls:
		var o: Dictionary = _souls[n]
		var q: Folk.Soul = o.q
		q.t = 60.0
		_torch_on(o)
		if took != null and n != "Hallveig" and since < 1.3 and q.st == "stay":      # they draw back from the stroke, all but her
			var away := Vector2(q.x - _a.x, q.z - _a.z).normalized() * dt * 1.35 * exp(-since * 2.2) * smoothstep(0.10, 0.22, since)
			q.x += away.x
			q.z += away.y
	var k: float = (t - P.drum[0]) / P.drum[2]
	if t > P.drum[0] and t < P.drum[1] and int(k) >= _hits:
		_hits = int(k) + 1
		_beat = t
		_sat("drum", _drum.position + Vector3(0, 1.0, 0), 1.0, randf_range(0.97, 1.02))
	for i in P.lur.size(): if _once("lur %d" % i, P.lur[i]) and _souls.has("Eyvind"): _sat("lur", _souls.Eyvind.q.fig.global_position + Vector3(0, 1.7, 0), 1.0)
	var blows: bool = P.lur.any(func(x: float) -> bool: return t > x - 0.7 and t < x + 4.6)
	_horn = move_toward(_horn, 1.0 if blows else 0.0, dt * 1.7)
	for i in 3: if _once("sprinkle %d" % i, 18.5 + i * 1.25) and _souls.has("Hallveig"):      # "Blood on the stones. Blood on the posts. Blood on us."
		var from: Vector3 = _souls.Hallveig.q.fig.place("R").global_transform * Vector3(0, 0.36, 0)
		var to: Vector3 = [_at(Vector3(0.0, 0.0, 1.0)), _at(Vector3(-1.2, -0.95, 1.9)), Main.it.hero.p + Vector3(0, 1.3, 0)][i]
		_burst("blood", from, 18, 0.12, 0.45, (to - from).normalized() * 3.4 + Vector3(0, 1.5, 0))
	if took != null and since > 0.5 and not _said.has("gasp"):
		_said["gasp"] = true
		_sat("crowd_breath", _at(Vector3(0, 2, 1.6)), 1.0)

## What each of them is told to do beside what Folk has him do (folk.gd asks): the torch held high, the drum, the lur, her hands.
static func asks(q: Folk.Soul, o: Dictionary) -> void:
	if not _souls.has(q.n): return
	if not _village_on:
		if _souls[q.n].has("flame"): o.asks = _bears
		return
	var mid := _at(Vector3(0.0, 0.2, 1.35))
	for k in ["talk", "clip", "load"]: o.erase(k)
	if took != null and since > 0.2: o.who = up[-1].at + Vector3(0, 1.2, 0) if up else mid
	elif t > _plan.storm[0] + 3.0 and fposmod(_clk * 0.13 + q.i * 0.37, 1.0) < 0.45: o.who = _at(Vector3(q.i - 4.0, -30.0, 24.0))
	elif t > up[0].begin and t < up[-1].begin + RISE + 2.0: o.who = up[q.i % up.size()].at + Vector3(0, 0.9, 0)
	elif q.st != "walk": o.who = mid
	match q.n:
		"Hallveig":
			if t > 9.4 and t < 17.6 or t > 26.6 and t < _plan.strike + 6.0:
				o.clip = "bless"
				o.rate = 0.5
			o.asks = _her
		"Arnfinn": o.asks = _drums
		"Eyvind": o.asks = _blows_lur
		_: o.asks = _bears if _souls[q.n].has("flame") else _shrinks

const TORCH := {"p": Vector3(-0.50, 1.50, 0.24), "y": Vector3(-0.22, 1.0, 0.10), "x": Vector3(0, -0.16, 1), "k": 14.0, "e": Vector3(-0.8, -0.7, -0.2)}
static func _bears(m: Man) -> void:
	if m.go < 0.12: m.pose = Ways.STANDS.easy[m._leg_on]      # not his arms folded over his breast with it, and the flame before his face
	var k := _shrinks(m)
	m.reach_r = TORCH if k <= 0.0 else {"p": TORCH.p.lerp(Vector3(-0.56, 1.24, -0.26), k), "y": TORCH.y.lerp(Vector3(-0.42, 0.92, -0.42), k), "x": Vector3(0, -0.16, 1), "k": 14.0, "e": Vector3(-0.8, -0.7, -0.2)}      # out behind him as he bends, or it burns at his hair

## The stroke: a hand before the eyes and the back bent from it, and then slowly up again.
static func _shrinks(m: Man) -> float:
	if took == null or since < 0.12 or since > 3.2: return 0.0
	var k := smoothstep(0.12, 0.26, since) * (1.0 - smoothstep(1.3, 3.1, since))
	m.bow = lerpf(m.bow, 0.30, k)
	m.twist = 0.35 * k
	if k > 0.15: m.reach_l = {"p": Vector3(0.05, lerpf(1.10, 1.60, k), 0.32), "y": Vector3(-0.75, 0.62, 0.1), "x": Vector3(0.1, 0.2, 0.97), "k": 16.0, "e": Vector3(0.8, -0.4, 0.1)}
	return k

static func _drums(m: Man) -> void:
	var u := t - _beat
	var hit := exp(-maxf(0.0, u) * 5.0)
	var wind := smoothstep(_plan.drum[2] - 0.75, _plan.drum[2] - 0.12, u) if t < _plan.drum[1] else 0.0
	var tilt := lerpf(0.35, 0.95, wind)
	var ahead := lerpf(0.94, 0.25, wind)
	m.reach_r = {"p": Vector3(-0.24, 1.12, 0.42).lerp(Vector3(-0.44, 1.46, 0.10), wind) + Vector3(0.10, 0, 0.14) * hit, "y": Vector3(0.1, tilt - 0.2 * hit, ahead), "x": Vector3(0, -ahead, tilt), "k": 26.0, "e": Vector3(-0.8, -0.5, -0.3)}
	m.bow = 0.10 + 0.05 * hit - 0.06 * wind
	_shrinks(m)

static func _blows_lur(m: Man) -> void:
	if _lur == null:
		_lur = Fig.thing("lur")
		m.f.add_child(_lur)
	var k := smoothstep(0.0, 1.0, _horn)
	var d := Vector3(0.10, 0.42, 0.90).lerp(Vector3(0.0, 0.52, 0.86), k).normalized()
	var o := Vector3(0.0, 1.00, 0.16).lerp(Vector3(0.0, 1.585, 0.105), k) + d * 0.345
	var x := d.cross(Vector3.UP).normalized()
	_lur.transform = Transform3D(Basis(x, d, x.cross(d)), o)
	m.reach_r = {"p": o - d * 0.12 + Vector3(-0.03, -0.02, 0), "y": Vector3(0.5, 0.6, 0.6), "x": Vector3(0, -0.7, 0.7), "k": 18.0, "e": Vector3(-0.9, -0.5, 0)}
	m.reach_l = {"p": o + d * 0.16 + Vector3(0.03, -0.02, 0), "y": Vector3(-0.5, 0.6, 0.6), "x": Vector3(0, -0.7, 0.7), "k": 18.0, "e": Vector3(0.9, -0.5, 0)}
	m.bow = -0.10 * k
	m.puff = 1.0 + k
	if _horn < 0.2: _shrinks(m)

## Hallveig: her hands up to those she calls on; then the bowl on her arm and the twig in her hand; and when the light comes she has not moved.
static func _her(m: Man) -> void:
	if t > 17.6 and t < 22.9:
		if _bowl == null:
			_bowl = Fig.thing("blodBowl")
			m.f.add_child(_bowl)
			m.f.hold("R", "blodTwig")
		_bowl.position = Vector3(0.20, 1.06, 0.30)
		m.reach_l = {"p": Vector3(0.24, 1.03, 0.27), "y": Vector3(-0.3, 0.2, 0.93), "x": Vector3(0.1, -1, 0.2), "k": 14.0, "e": Vector3(0.8, -0.6, -0.2)}
		var u := fposmod(t - 18.5 + 0.55, 1.25)
		var w := smoothstep(0.0, 0.45, u) * (1.0 - smoothstep(0.50, 0.64, u))
		m.reach_r = {"p": Vector3(0.02, 1.16, 0.36).lerp(Vector3(-0.42, 1.52, 0.30), w), "y": Vector3(0.2, 0.5, 0.8).lerp(Vector3(-0.35, 0.9, -0.1), w), "x": Vector3(0, -0.8, 0.5), "k": 20.0, "e": Vector3(-0.8, -0.4, -0.2)}
	elif _bowl:
		_bowl.queue_free()
		_bowl = null
		m.f.hold("R", null)

# ---------------------------------------------------------------- nothing may be made for the first time while he looks on

static var _warming: Array = []
static var _warm_t := 0

## Every shader of it is drawn once, very small, a few frames after the game has opened.
static func _warm() -> void:
	if _warm_t <= 0 or _on: return
	_warm_t -= 1
	if _warm_t == 5:
		var was := _a
		var p: Vector3 = Main.it.hero.p
		_a = {"x": p.x, "y": p.y, "z": p.z, "a": 0.0}
		var s := Stone.new()
		s.at = p
		s.mat = _cut(0, "bloodlust")
		_turf(s)
		_ribbon([[p, 0.1], [p + Vector3(0, 0, 0.1), 0.1]], 0.0)
		_warming = [_piece(s, "blotStone_1"), s.lid, _blood.pop_back()[0]] + s.sods.map(func(q: Array) -> Node: return q[0])
		for n in ["altarCloth", "blotStone_1_p1", "riteDrum", "lur"]:
			var m := Things.it.one(n)
			it.add_child(m)
			_warming.append(m)
		for m: MeshInstance3D in _warming:
			m.visible = true
			m.position = p
			m.scale = Vector3.ONE * 0.004
			m.extra_cull_margin = 1000.0
		_make_sky()
		_wheel_mat.set_shader_parameter("fade", 0.0)
		_a = was
		for n: String in FLIES: _flies(n)
	if _warm_t > 0 and _warm_t <= 5: for n: String in _air: _air[n][0].visible = true
	if _warm_t == 0:
		for m: Variant in _warming: if is_instance_valid(m): m.queue_free()
		_warming = []
		for n: String in _air: _air[n][0].visible = false
		_wheel.visible = false

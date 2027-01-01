class_name Gudrun
extends RefCounted
## The one in the reeds: Long Gudrun, a pike as long as an oar, whom Gamli and Ketil both had on twenty years ago, each alone, as each says (docs/fishing.md, "The fisherman's quest"; words: studios/lore/fishing.md).
## Three know one truth each: where (Gamli: the reeds where Torstensdal's river runs out), when (Nanna: so still that the smoke stands straight up, morning or evening: Weather.calm), with what (Ketil: a whole perch).
## Up at last, she has two old hooks in her lip, one of each man's. He lets her go or keeps her, both good: let go, the fish run larger ever after and she is seen now and then; kept, her head is for his wall and there is a
## feast at Tangholm. The two hooks brought home, two old men sit on one bench (src/company.gd), and Gamli gives his line of horsehair. In Play.S.fishing: seen, gudrun ("let-go", "kept"), hair, feast.

const NAME := "Long Gudrun"
static var HOME: Vector2:                ## where she stands,
	get: return Spots.at("reeds")
const CM := 158.0
static var SHORE: Vector2:               ## from the sand here one looks out to her: no reeds stand between
	get: return Spots.at("reeds_from")
const REEDS := 44                        ## and the reeds round her
const REACH := 17.0                      ## a float so near her is one she sees
const FIGHT := {"great": true, "heavy": 0.30, "stiff": 1.0, "F": {"every": [2.2, 3.2], "what": "run", "runs": [2.2, 3.2], "out": [0.3, 0.9], "then": "hang"}}
const RUNS := 8                          ## so many times she runs before she lets herself be drawn to his feet
const WAITS := 90.0                      ## so long she lies by his knee before she is gone of herself

static var her: Shoals.One = null
static var _lies := {}                   ## she lies in the shallows before him and he has not made up his mind: {x, y, z, t}
static var _t := 0.0
static var _told := -1                   ## the day on which he was told why she does not come
static var _laid := false
static var _side := 1.0

static func start() -> void:
	her = null
	_lies = {}
	_told = -1
	_laid = Waters.at_home() and Data.mesh("reeds_1") != null
	if not _laid: return
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 1217
	var n := 0
	for i in 900:      # reeds stand where it is knee deep, in clumps, and leave her a door out to the deep
		if n >= REEDS: break
		var a := rnd.randf() * TAU
		var r := 3.2 + 10.5 * rnd.randf()
		var x := HOME.x + sin(a) * r
		var z := HOME.y + cos(a) * r
		var w := Waves.depth(x, z)
		if w < 0.12 or w > 0.95 or sin(x * 0.9 + 1.0) * sin(z * 0.8) < -0.25: continue
		if Land.stream(x, z).length() > 0.35: continue
		if Geometry2D.get_closest_point_to_segment(Vector2(x, z), HOME, SHORE).distance_to(Vector2(x, z)) < 3.3: continue
		Things.put("reeds_%d" % rnd.randi_range(1, 3), x, z, {"ry": rnd.randf() * TAU, "s": rnd.randf_range(0.85, 1.25), "sink": 0.05})
		n += 1

static func S() -> Dictionary: return Play.S.fishing
static func result() -> String: return S().get("gudrun", "")
static func over() -> bool: return result() != ""
## She was let go: the fish run larger from then on.
static func luck() -> bool: return result() == "let-go"
## Gamli's own line of horsehair: a longer cast, nothing else.
static func hair() -> bool: return S().get("hair", false)
static func _has(k: String) -> bool: return Play.S.did.has(k)
## He has been told of her and has not had her.
static func sought() -> bool: return _has("talk:gamli:gudrun") and not over()

## Both old men have their hook again.
static func home() -> bool: return _has("talk:gamli:hook") and _has("talk:ketil:hook")

## Whom his quest waits for, once she is up: over his head stands the mark (Quests.marks).
static func waits_for() -> String: return "ketil" if _has("talk:gamli:hook") and Play.count("hookTwist") > 0 else "gamli"

## So still that the smoke stands straight up.
static func still() -> bool:
	var N := Sky3.now
	return float(N.get("wind", 1.0)) < 0.55 and Fishes.good(Play.S.day.t) and float(N.get("rain", 0.0)) < 0.1

# ---------------------------------------------------------------- she

static func tick(dt: float) -> void:
	if not _laid or dt <= 0.0: return
	_t -= dt
	if _t < 0.0:
		_t = 1.0
		_looks_after()
	_goes_about(dt)
	if _lies:
		_lies.t += dt
		var h: Hero = Main.it.hero
		if Vector2(h.p.x - _lies.x, h.p.z - _lies.z).length() > 12.0 or _lies.t > WAITS: choose("let-go")

## What follows by itself from what has been done.
static func _looks_after() -> void:
	if QuestTree.done("quest.gudrun"):
		if not over(): S().gudrun = "let-go"      # a game begun later than her
		if not hair():
			S().hair = true
			Play.save()

## She is there while she is sought, and once she has been let go on one day of three; out in the open when it is still, else deep down in the reeds.
static func _here() -> bool: return sought() or luck() and int(Play.S.day.n) % 3 == 1

static func _goes_about(dt: float) -> void:
	var h: Hero = Main.it.hero
	var d := Vector2(h.p.x - HOME.x, h.p.z - HOME.y).length()
	if her and not her in Shoals.all: her = null
	if her == null:
		if Fish.state() != null and Fish.state().has("great"): return      # he has her in his hands
		if d < Shoals.FAR - 1.0 and _here() and _lies.is_empty() and not Shoals.off and Ice.at(HOME.x, HOME.y) <= 0.0:
			her = Shoals.put("pike", HOME, CM)
			her.home = HOME
			her.turns = 1.3
			her.own = 0.0
		return
	if her.held or her.st == "led" or her.goes: return
	var out := still()
	if her.st == "flee":      # she is not frightened by anybody: she only goes down
		her.st = "stand"
		her.goes = false
		her.t = 4.0
	her.deep_to = 0.34 if out else minf(1.0, her.ground - 0.15)
	her.dark = lerpf(her.dark, 1.0 if out else 0.55, minf(1.0, dt))
	her.home = HOME
	her.fast = minf(her.fast, 0.45)
	if out and (her.t < 0.0 or her.st == "stand" or her.p.distance_to(her.to) < 1.1):      # to and fro before him who looks on, slowly: so one sees how long she is
		_side = -_side
		var a := Vector2(HOME.x - h.p.x, HOME.y - h.p.z).normalized()
		for r: float in [3.0, 2.0, 1.0]:
			her.to = HOME + Vector2(-a.y, a.x) * r * _side
			if Shoals.wet(her.to.x, her.to.y, 0.7): break
		her.st = "glide"
		her.t = 14.0
		her.fast = 0.45
	if d < 15.0 and out and not S().get("seen") and her.grow > 0.8 and _in_sight(her.p):
		S().seen = 1
		UiSays.say(null, Text.lines("line.gudrun.seen"))

static func _in_sight(p: Vector2) -> bool:
	var cam: Camera3D = Main.it.cam
	var q := Vector3(p.x, 0.0, p.y)
	if (cam.global_transform.affine_inverse() * q).z > -1.0: return false
	return Rect2(Vector2.ZERO, cam.get_viewport().get_visible_rect().size).grow(-120.0).has_point(cam.unproject_position(q))

# ---------------------------------------------------------------- at the rod (Gamli.sees passes it on)

static func sees(what: String, st: Dictionary) -> void:
	match what:
		"cast":
			if not _laid or not sought() or Vector2(st.x, st.z).distance_to(HOME) > REACH or st.hole: return
			if not _has("talk:ketil:gudrun"): return _why("The small ones bite. She doesn't")
			if Play.count("fish") < 1:      # the bait swims there as well
				Fish.next = {"kind": "perch", "in": randf_range(3.0, 5.0)}
				return _why("A perch first, for the hook")
			Fish.bait = "perch"
			if not still(): return _why("A whole perch on the hook. But the wind is up" if _has("talk:nanna:gudrun") else "A whole perch on the hook. She stays down")
			if her == null: return
			_why("A whole perch on the hook")
			Fish.next = {"kind": "pike", "cm": CM, "in": randf_range(7.0, 11.0), "one": her, "great": true}
		"lost":
			if st.has("great"): _told = -1
		"up":
			if st.has("great"):
				her = null
				Rest.pick = 0
				UiSays.say(null, Text.lines("line.gudrun.hooks"), true)
				Snd.say("fland", 1.0, 0.7)

static func _why(x: String) -> void:
	if _told == hash(x) + int(Play.S.day.n): return
	_told = hash(x) + int(Play.S.day.n)
	UI.note(x)

# ---------------------------------------------------------------- up: let go, or kept

## Whether she is his to decide about just now.
static func asks() -> bool:
	if over(): return false
	var st: Variant = Fish.state()
	if st != null: return st.has("great") and st.s == "up" and st.t > 3.4
	if _lies.is_empty(): return false
	var h: Hero = Main.it.hero
	return Vector2(h.p.x - _lies.x, h.p.z - _lies.z).length() < 4.5

static func choice() -> Dictionary:
	var rows := [{"t": "Let her go", "why": "", "go": choose.bind("let-go")}, {"t": "Keep her", "why": "", "go": choose.bind("kept")}]
	var h: Hero = Main.it.hero
	return {"label": rows[Rest.pick % 2].t, "x": h.p.x, "y": h.p.y + (0.9 if Fish.sits() else 1.35), "z": h.p.z, "go": Rest.go.bind(rows), "rows": rows, "who": h}

## He goes from the rod with her: she lies in the shallows before him, and waits for what he says.
static func laid_down() -> void:
	if over(): return
	var h: Hero = Main.it.hero
	var a := h.yaw
	if Fish.state(): a = atan2(Fish.state().x - h.p.x, Fish.state().z - h.p.z)
	var at := Vector2(h.p.x, h.p.z)
	for i in 16:
		at = Vector2(h.p.x + sin(a) * (0.8 + i * 0.35), h.p.z + cos(a) * (0.8 + i * 0.35))
		if Waves.depth(at.x, at.y) > 0.38: break
	_lies = {"x": h.p.x, "y": h.p.y, "z": h.p.z, "t": 0.0}
	_swims(at, a + PI / 2.0)

static func _swims(at: Vector2, yaw: float) -> void:
	her = Shoals.put("pike", at, CM)
	her.yaw = yaw
	her.held = true
	her.st = "led"
	her.grow = 1.0
	her.deep = 0.12
	her.deep_to = 0.16
	her.v = 0.1
	Bits.it.ring(at.x, at.y, 1.2, 0.9, 1.8)

static func choose(which: String) -> void:
	if over(): return
	if _lies.is_empty(): laid_down()      # out of his hands into the water
	S().gudrun = which
	_lies = {}
	Fish.stop()
	Play.give("hookNotch", 1)
	Play.give("hookTwist", 1)
	if which == "kept":
		if her: Shoals.all.erase(her)
		Play.give("gudrunHead", 1)
		Play.give("fish", 4)
		S().feast = "due"
		Snd.say("lay", 0.8, 0.7)
	else: _stands_a_while(her)
	her = null
	UiSays.say(null, Text.lines("line.gudrun." + which), true)
	Play.did("caught:fish")
	Play.did("caught:pike")
	Play.did("caught:gudrun")
	Play.save()

## She stands by his knee, and then she is not there.
static func _stands_a_while(o: Shoals.One) -> void:
	if o == null: return
	o.v = 0.05
	Play.later(4.5, func() -> void:
		if not o in Shoals.all: return
		o.held = false
		o.st = "glide"
		o.turns = 2.2
		o.fast = 1.1
		o.t = 9.0
		var away := o.p - Vector2(Main.it.hero.p.x, Main.it.hero.p.z)
		o.to = o.p + away.normalized() * 14.0
		o.home = o.to
		o.deep_to = minf(1.4, o.ground))
	Play.later(9.0, func() -> void: o.goes = true)

# ---------------------------------------------------------------- what is said of her

static func words(n: String) -> Array:
	match n:
		"Gamli":
			if QuestTree.done("quest.fish") and not _has("talk:gamli:gudrun") and Fishes.kinds() >= 3 and QuestTree.may("quest.gudrun"): return [Text.lines("line.gamli.gudrun"), Ch1._said.bind("gamli", "gudrun")]
			if Play.count("hookNotch"): return _gives("gamli", "hookNotch")
			if sought():
				if _has("talk:ketil:gudrun") and not S().get("ketil"): return [Text.lines("line.gamli.ketil"), func() -> void: S().ketil = 1]
				if randf() < 0.6: return [Ch1._one("line.gamli.gudrun-wait"), Callable()]
		"Nanna": if sought() and not _has("talk:nanna:gudrun"): return [Text.lines("line.nanna.gudrun"), Ch1._said.bind("nanna", "gudrun")]
		"Ketil":
			if Play.count("hookTwist"): return _gives("ketil", "hookTwist")
			if sought() and not _has("talk:ketil:gudrun"): return [Text.lines("line.ketil.gudrun"), Ch1._said.bind("ketil", "gudrun")]
			if sought() and not S().get("thurid"): return [Text.lines("line.ketil.gamli"), func() -> void: S().thurid = 1]
	return []

## His own hook, twenty years after.
static func _gives(who: String, it: String) -> Array:
	return [Text.lines("line.%s.hook" % who) + Text.lines("line.%s.%s" % [who, result() if over() else "let-go"]), func() -> void:
		Play.spend(it, 1)
		Snd.say("lay", 0.6, 1.2)
		Ch1._said(who, "hook")
		Play.save()]

## What folk say of it afterwards, now and then; nothing before.
static func folk() -> Array:
	if not over() or not home(): return []
	var L := Text.lines("line.folk.gudrun-" + result())
	if luck() or S().get("feast") == "been": return [L.pick_random()]
	return [L[1]]

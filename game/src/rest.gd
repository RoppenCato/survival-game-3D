class_name Rest
extends RefCounted
## What a bed is good for (Robin, 2026-12-30: "You need to be able to sleep to night by the bed. When close to a bed you should get the choices "sleep til morning", "Wait til night", "Rest". Resting should just make you
## regenerate hp until you choose to move."): the three stand together in the prompt by the bed (Hud._rows), the wheel goes through them and E does the one that is lit. The first is lit when he comes to a bed.
## Sleep and a night waited for want a roof, a rest does not; none of it with something hunting him. The numbers are mine.

const NIGHT := 22.5           ## the hour he waits for: dark in every season, folk are in their beds and the wolves are out
const DUSK := 18.6            ## from here on, until DAWN, it is night enough
const DAWN := 4.4
const MEND := 4.0             ## health a second as he lies there; by a fire it is 1

static var pick := 0
static var _at := ""
static var _seen := -9.0
static var _lies := -1.0      ## how long he has lain there
static var _from := Vector3.ZERO
static var _bed := {}
static var _roofed := false
static var _sub := ""         ## how long he would be Rested of this bed (rested.gd),
static var _sub_till := -9.0  ## asked for once a second

static func start() -> void:
	pick = 0
	_at = ""
	_seen = -9.0
	_lies = -1.0
	_bed = {}
	_sub_till = -9.0

static func lies() -> bool: return _lies >= 0.0

static func dark() -> bool: return Play.S.day.t >= DUSK or Play.S.day.t <= DAWN

## [{t, go, why: what stands against it, or ""}]
static func rows(b: Dictionary, roofed: bool) -> Array:
	var hunted := "Not with that about" if Fight.hunted() else ""
	var who := Folk.sleeper(b)
	if who and hunted == "": hunted = "%s sleeps there" % who.n
	var bare := hunted if hunted else "" if roofed else "It wants a roof over it"
	return [{"t": "Sleep till morning", "why": bare, "go": Play.sleep.bind(b)}, {"t": "Wait till night", "why": bare if bare else "It is night" if dark() else "", "go": wait.bind(b)}, {"t": "Rest", "why": hunted, "go": rest.bind(b, roofed)}]

## The prompt by a bed.
static func hint(b: Dictionary, roofed: bool) -> Dictionary:
	var k := "%.1f %.1f" % [b.x, b.z]
	if k != _at or Play.now - _seen > 1.5: pick = 0
	if k != _at or Play.now > _sub_till:
		_sub = Rested.sub(b) if roofed else ""
		_sub_till = Play.now + 1.0
	_at = k
	_seen = Play.now
	return {"rows": rows(b, roofed), "says": _sub}

static func turn(n: int) -> void:
	pick = posmod(pick + n, maxi(1, Main.it.hud.hint.rows.size() if Main.it.hud.hint else 3))
	Snd.say("tap", 0.35, 1.1)

static func go(L: Array) -> void:
	var r: Dictionary = L[pick]
	if r.why: UI.note(r.why)
	else: r.go.call()

## How high he lies in a bed (of a piece he built `h` is how firmly it is held: he lay a hundred metres up in his own beds until 2027-01-01).
static func high(b: Dictionary) -> float: return b.h if b.has("h") and Village.beds.has(b) else {"bedC": Keeps.BED_HIGH, "benchW": 0.53, "benchB": 0.53}.get(b.get("k", ""), 0.40)

## Which way his feet point in it. His own beds lie along their x, their head at its lesser end; of a village's beds the feet's way is what is written down (he lay across them until 2026-12-31).
static func along(b: Dictionary) -> float: return b.get("a", 0.0) + (0.0 if Village.beds.has(b) else PI / 2.0)

## He lies down in it: where, and which way.
static func laid(b: Dictionary) -> Dictionary:
	var a := along(b)
	var o := {"p": Vector3(b.x + sin(a) * 0.9, b.y + high(b), b.z + cos(a) * 0.9), "tilt": -PI / 2.0, "made": false}
	if Village.beds.has(b) or b.get("k") == "bedC": o = Bedclothes.place(b, a, high(b))      # his own beds are written down in the save as they are
	return {"x": o.p.x, "y": o.p.y, "z": o.p.z, "yaw": a, "tilt": o.tilt, "clip": "lie", "lie": true, "made": o.made}

## The day goes by: he has slept through it, and wakes when it is dark. It is no new day, and nothing that comes with one comes.
static func wait(b: Dictionary) -> void:
	Play.hush()
	Main.it.hero.fixed = laid(b)
	Play.S.away = true
	Play.wear()
	Play.S.bed = {"x": b.x, "y": b.y, "z": b.z}
	UI.fade(func() -> void:
		var gone: float = maxf(0.0, NIGHT - Play.S.day.t)
		Play.S.day.t = NIGHT
		Play.S.hp = Play.max_hp()
		Play.S.st = Play.max_st()
		if gone > 0.5: Cooking.done_all()
		Play.S.wait = {}
		Fight.calm(false)
		Play.place_arnor(true)
		Play.wake_at(b.x, b.z, b.y)
		Play.did("waited:night")
		Rested.from(b)
		Play.save(), 1.6, "Night")

## He lies there and mends until he moves.
static func rest(b: Dictionary, roofed := false) -> void:
	Play.hush()
	var h: Hero = Main.it.hero
	_from = h.p
	_bed = b
	_roofed = roofed
	_lies = 0.0
	h.fixed = laid(b)
	Play.S.away = true
	Play.wear()
	Snd.say("lay", 0.4, 0.8)
	Play.did("rested")

static func up() -> void:
	if not lies(): return
	_lies = -1.0
	var b := _bed
	_bed = {}
	Play.wake_at(b.x, b.z, b.y)

## What his bed is good for, while he lies in it: the card beside him (UI._step), or {}.
static func card() -> Dictionary:
	if not lies() or not _roofed or _lies < 0.8: return {}
	var r := Rested.round_bed(_bed)
	return Rested.card(r.has) if r.fire else {}

static func tick(dt: float) -> void:
	Rested.tick()
	if not lies(): return
	var h: Hero = Main.it.hero
	if h.fixed == null or h.down:      # something else has him: he fell, or a scene took him
		_lies = -1.0
		_bed = {}
		return
	_lies += dt
	if _lies >= Rested.LIES and _lies - dt < Rested.LIES: Rested.from(_bed, _roofed)
	Play.S.hp = minf(Play.max_hp(), Play.S.hp + dt * MEND)
	var k: Dictionary = Main.it.hands.k
	if _lies > 0.5 and (k.w or k.s or k.a or k.d or Main.it.hands.jump or Main.it.hands.auto) or Fight.hunted() or Play.now - Play._hurt_at < 1.0: up()

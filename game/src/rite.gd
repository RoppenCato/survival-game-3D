class_name Rite
extends Node3D
## The great scene of the game: a blót, from dusk to the rune that is left (Robin, 2026-12-29: "Take special care of the ritual, its in 3D now so it needs A LOT OF UPDATES").
## The village's own (ch1.gd) and the one at his own altar (runes.gd) are both played here. What a rune is, who offers what and what comes of it is theirs; here is only what is seen and heard.
##
##   Rite.hold(altar, ["bloodlust", "catFoot", "sugar"], {"own": true, "beast": b}, func(id): ...)
##
## altar: {x, y, z, a}. offer: the runes that rise. taken: called with the one he takes, or "" when there was none to offer. how:
##   own: he takes one of them himself; else the lightning chooses the first of them, breaks the rest and it waits for him
##   word: called with the name of each turn as it comes ("begin", "blood", "wait", "storm", "still", "strike", "stand", "end"): whoever has something to say says it then
##   over: called when the last of the storm is gone
## docs/state/rite.md has the turns, their lengths and their sounds.

const NEAR := 35.0              ## so far from the altar the storm is whole, and beyond the second it is not there at all
const GONE := 70.0
const REACH := 1.8              ## how near he must stand to a stone to take it

static var it: Rite
static var t := -1.0             ## seconds since it began; under 0: the picture is still dark
static var up: Array[Stone] = []
static var took: Variant = null ## the rune he took, "" for none, null while they wait for him
static var since := 0.0          ## seconds since he took it
static var _on := false
static var _a := {}
static var _offer: Array = []
static var _how := {}
static var _taken := Callable()
static var _said := {}

class Stone:
	var id := ""
	var m: MeshInstance3D
	var at := Vector3.ZERO
	var gone := false

static func start() -> void:
	it = Rite.new()
	Main.it.add_child(it)
	stop()

## Nothing of it is left: no storm, no stones.
static func stop() -> void:
	for s in up: if is_instance_valid(s.m): s.m.queue_free()
	up = []
	_on = false
	took = null
	since = 0.0
	t = -1.0
	_said = {}
	if Main.it: Main.it.storm(0.0)

static func on() -> bool: return _on
static func own() -> bool: return _on and _how.get("own", false)

## How much of it is felt where he stands. The stones wait for him as long as he likes, but the storm, its music and its hush stay by the altar.
static func here() -> float:
	if not _on: return 0.0
	return 1.0 - smoothstep(NEAR, GONE, _far(_a, Main.it.hero.p))

static func _far(a: Variant, p: Vector3) -> float: return Vector2(a.x - p.x, a.z - p.z).length()

## A place by the altar: so far to its side, so far out before it.
static func by(a: Dictionary, side: float, out: float) -> Vector3:
	var s := sin(a.a)
	var c := cos(a.a)
	var x: float = a.x + c * side + s * out
	var z: float = a.z - s * side + c * out
	return Vector3(x, Land.height(x, z), z)

static func hold(altar: Dictionary, offer: Array, how: Dictionary, taken: Callable) -> void:
	stop()
	_a = altar
	_offer = offer
	_how = how
	_taken = taken
	var D: Dictionary = Play.S.day
	if D.t < 19.7 and D.t > 4.0: D.t = 19.7
	var h: Hero = Main.it.hero
	h.p = by(altar, how.get("side", 0.0), how.get("out", 4.4))
	h.drawn = h.p.y
	h.yaw = altar.a + PI
	Main.it.view.yaw = h.yaw
	Main.it.view.pitch = 0.10
	_on = true

static func _once(k: String, when: float) -> bool:
	if t < when or _said.has(k): return false
	_said[k] = true
	return true

static func _word(k: String) -> void:
	if _how.has("word"): _how.word.call(k)

static func tick(dt: float) -> void:
	if not _on: return
	t += dt
	var a := _a
	if not _said.has("eye"):
		if t >= 8.0: _said.eye = true
		watch(a, t, a.a, 8.0)
	if _once("begin", 0.3): _word("begin")
	if _once("blood", 0.8):
		_word("blood")
		Snd.say("cut", 0.8)
		Bits.burst("blood", Vector3(a.x, a.y + 1.2, a.z), 16)
	if _once("wind", 1.6): Snd.say("rise", 2.2)
	if _once("far", 4.6): _lightning(a.x - 46.0, a.z - 60.0, 0.4)
	if _once("hit", 6.4):
		var w := by(a, 0.0, 2.1)
		_lightning(w.x, w.z)
		_raise()
	for e in up:
		if e.m.position.y < e.at.y - 0.04: e.m.position.y = move_toward(e.m.position.y, e.at.y - 0.04, dt * 0.9)
	if _once("stand", 7.6): _word("stand")
	if took == null and t > 9.0:
		if _offer.is_empty(): take("")
		elif not own(): take(_offer[0])
	var out := 0.0
	if took != null:
		since += dt
		var i := 0
		for e in up:
			if e.id == took: continue
			i += 1
			if since > 0.35 + i * 0.4 and not e.gone:
				e.gone = true
				_lightning(e.at.x, e.at.z)
				Bits.burst("stone", e.at + Vector3(0, 0.5, 0), 26, 0.6, 1.2)
				Snd.at("break", e.at, 1.4, 0.8)
				e.m.visible = false
		out = clampf((since - 2.4) / 5.0, 0.0, 1.0)
	Main.it.storm(clampf((t - 1.2) / 4.4, 0.0, 1.0) * (1.0 - out) * here())
	if out >= 1.0: _end()

static func _end() -> void:
	var over: Callable = _how.get("over", Callable())
	stop()
	if over.is_valid(): over.call()

static func _raise() -> void:
	var n := _offer.size()
	for i in n:
		var side := (i - (n - 1) / 2.0) * 1.5
		var s := Stone.new()
		s.id = _offer[i]
		s.at = by(_a, side, 2.3 - absf(side) * 0.25)
		s.m = stand("rune_" + s.id, 0.85, s.at - Vector3(0, 1.0, 0), Vector3(0, _a.a + side * 0.12, 0))
		up.append(s)
		Bits.burst("dust", s.at + Vector3(0, 0.1, 0), 14, 0.8)

## He takes one, or the lightning has chosen.
static func take(id: String) -> void:
	if took != null: return
	took = id
	_taken.call(id)

## The stones he can take, for E.
static func what(add: Callable, p: Vector3) -> void:
	if not own() or took != null: return
	for s in up:
		var d := _far(s.at, p)
		if d < REACH: add.call("Take " + str(Runes.DEF[s.id].n).replace("The ", "the "), s.at.x, s.at.y + 1.25, s.at.z, -1.2 + d, take.bind(s.id), {"sub": Runes.DEF[s.id].x})

## A stone set up at a given height, turned as it stands.
static func stand(name_: String, tall: float, at: Vector3, turn: Vector3) -> MeshInstance3D:
	var m := Things.it.one(name_)
	it.add_child(m)
	m.scale = Vector3.ONE * tall / m.mesh.get_aabb().size.y
	m.position = at
	m.rotation = turn
	return m

## The eye goes slowly round the stones. front: where he stands, as a direction from them; until: when he has his own eye again.
static func watch(a: Dictionary, now: float, front: float, until: float) -> void:
	var v: View = Main.it.view
	if now >= until:
		v.shows = null
		return
	var u := clampf((now + 1.2) / (until + 1.2), 0.0, 1.0)
	var storm_ := smoothstep(0.5, 0.82, u)
	v.shows = {"at": Vector3(a.x, a.y + lerpf(0.45, 1.9, storm_), a.z), "yaw": front + lerpf(0.95, -0.55, smoothstep(0.0, 1.0, u)), "pitch": lerpf(0.36, 0.15, storm_),
		"far": lerpf(lerpf(10.0, 8.4, smoothstep(0.0, 0.42, u)), 11.0, storm_), "aside": 0.0, "cut": true}

static func _lightning(x: float, z: float, k := 1.0) -> void:
	Ch1._lightning(x, z, k)

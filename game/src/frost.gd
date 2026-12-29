class_name Frost
extends RefCounted
## He and the winter's ice (src/ice.gd says how thick it is and what breaks it; docs/ice.md has Robin's rules). It is a floor like any other to him. Thin ice creaks
## three times under one who moves, and gives way; standing is always safe. The winter water bites for as long as he is in it. He climbs out where the ice holds, and
## breaks his way to it where it does not. With an axe or a pick he cuts a hole and fishes through it. A boat in the ice lies still.

const CUT := 0.35            ## so thick it must be to cut a hole and stand beside it
const HOLE := 5.6            ## so far a line is let down into a hole
const PIECE := 0.42          ## s between the pieces of thin ice he breaks as he swims
const TIRES := 3.0           ## what each takes of his stamina
const WAY := 165.0           ## how far from land the ice is walked
const CARRIES := 2.4         ## m/s the water carries one who is too far out

static var _next := 0.0
static var _shiver := 0.0
static var _was := Vector3.ZERO

static func start() -> void:
	_next = 0.0
	_shiver = 0.0

## The ice's face as a floor for one who stands at the height y, or far below everything where none bears him.
static func top(x: float, z: float, y: float) -> float:
	if Ice.lakes <= 0.0 or Cave.inside(): return -1e9
	var f := Ice.y(x, z)
	return f if y > f - 0.6 and Ice.at(x, z) > 0.0 else -1e9

## The ground, or the ice over the water: where a thing comes to lie.
static func bed(x: float, z: float) -> float: return maxf(Land.height(x, z), top(x, z, 9.0))

## Whether he may be so far out: the ice reaches further than a swimmer does.
static func far(x: float, z: float) -> bool: return Ice.grown > 0.5 and Ice.off(x, z) < WAY

## The way to the nearest land, from however far out.
static func landward(x: float, z: float) -> Vector2:
	const E := 5.0
	return Vector2(Ice.off(x - E, z) - Ice.off(x + E, z), Ice.off(x, z - E) - Ice.off(x, z + E)).normalized()

## A step he would take further out than a swimmer goes (or, in winter, than the ice is walked): what of it leads outward comes to nothing, and the water carries him
## in. So he comes home from wherever spring finds him, by himself or faster if he swims.
static func homeward(from: Vector2, to: Vector2, dt: float) -> Vector2:
	var home := landward(from.x, from.y)
	var go := to - from
	return from + go - home * minf(0.0, go.dot(home)) + home * CARRIES * dt

## Whether a boat that lies there is frozen in.
static func holds(x: float, z: float) -> bool:
	if Ice.lakes < 0.5: return false
	for a in 8:
		if Ice.at(x + sin(a * PI / 4.0) * 1.6, z + cos(a * PI / 4.0) * 1.6) > 0.0: return true
	return false

## One frame of him: after he has moved.
static func tick(dt: float, h: Hero) -> void:
	_next -= dt
	if Ice.grown <= 0.0 and Play.S.c1.has("over") and h.ground and not Cave.inside() and Land.coast(h.p.x, h.p.z) > 1.0:
		Play.S.c1.erase("over")       # he walked here over the ice, and it is gone
		Play.boat_to(h.p)
	if Ice.lakes <= 0.0 or h.fixed != null or Cave.inside():
		_was = h.p
		return
	# in the water: he swims, or wades on the bottom with the ice over his chest
	if h.swim or h.ground and h.wet > 0.4 and h.p.y < Ice.y(h.p.x, h.p.z) - 0.4: _in_water(dt, h)
	else:
		_shiver = 0.0
		var on := h.ground and top(h.p.x, h.p.z, h.p.y + 0.1) > Land.height(h.p.x, h.p.z) and h.p.y < Ice.y(h.p.x, h.p.z) + 0.2
		if on: Play.S.c1.over = 1
		for e: Dictionary in Ice.step(dt, h.p, Vector2(h.v.x, h.v.z).length(), h.heavy, on):
			if e.k == "creak": Snd.say("icecreak" if e.lvl < 3 else "icecrack", 0.75 + 0.25 * e.lvl, [0.88, 1.12, 1.0][e.lvl - 1])      # it rises, and the last is a sharp crack
			else: _through(h)
	_was = h.p

static func _through(h: Hero) -> void:
	Snd.say("icebreak", 1.2)
	Bits.splash(h.p.x, h.p.z, 1.3)
	if Fight.carrying() != null:       # what he bore is left on the ice he came over
		var back := Vector2(sin(h.yaw), cos(h.yaw)) * -2.4
		Fight.set_down(Vector2(h.p.x + back.x, h.p.z + back.y))
	h.ground = false
	h.v.x *= 0.3
	h.v.z *= 0.3
	_bite(Ice.DEF.cold)
	if not Play.S.seen.has("ice"):
		Play.S.seen.ice = 1
		UI.note("The ice gives way")

static func _bite(n: float) -> void:
	if h_down(): return
	Play.S.hp = maxf(0.0, Play.S.hp - Garb.cold(n))      # furs keep some of it off
	Play.hurt()
	if Play.S.hp <= 0.0: Play.die()

static func h_down() -> bool: return Main.it.hero.down

static func _in_water(dt: float, h: Hero) -> void:
	_bite(Ice.DEF.cold_rate * dt)
	_shiver -= dt
	if _shiver < 0.0:
		_shiver = 2.4
		Snd.say("swim", 0.6)
	var here := Ice.at(h.p.x, h.p.z) > 0.0
	var go := Vector2(h.v.x, h.v.z)
	if go.length() < 0.4 and not here: return
	var to := Vector2(h.p.x, h.p.z) + go.normalized() * 0.55
	if Ice.at(to.x, to.y) <= 0.0 and not here: return
	if _next > 0.0:
		_stop(h)
		return
	match Ice.swim_to(to.x, to.y):
		"ice":
			var up := to + go.normalized() * 0.45
			if Ice.at(up.x, up.y) <= 0.0: up = to
			h.p = Vector3(up.x, Ice.y(up.x, up.y), up.y)
			h.v = Vector3.ZERO
			h.swim = false
			h.ground = true
			h.act("standup", {"from": 0.42, "to": 0.98, "dur": 1.5, "hit": 2.0, "root": true, "k": 60.0})
			Snd.say("splash", 0.6, 1.2)
			Bits.burst("drop", h.p + Vector3(0, 0.3, 0), 12, 0.4)
			_next = 1.5
		"break":
			_next = PIECE
			Play.tire(TIRES)
			_stop(h)
			Snd.say("icebreak", 0.45, 1.25)
			Bits.splash(to.x, to.y, 0.4)

static func _stop(h: Hero) -> void:
	h.p.x = _was.x
	h.p.z = _was.z
	h.v.x = 0.0
	h.v.z = 0.0

# ---------------------------------------------------------------- a hole to fish through

static func _spot(h: Hero) -> Vector2: return Vector2(h.p.x + sin(h.yaw) * 1.45, h.p.z + cos(h.yaw) * 1.45)

static func what(add: Callable, _p: Vector3) -> void:
	if Ice.lakes < 0.5 or not Ice.over(): return
	var h: Hero = Main.it.hero
	if h.speed > 0.3 or not Play.hand_kind() in ["axe", "pick"]: return
	var s := _spot(h)
	if Ice.at(s.x, s.y) < CUT or Ice.at(h.p.x, h.p.z) < CUT or Ice.holes.any(func(q): return Vector2(q[0], q[1]).distance_to(s) < 2.4): return
	add.call("Cut a hole in the ice", s.x, h.p.y + 0.9, s.y, 1.0, _cut.bind(s))

static func _cut(s: Vector2) -> void:
	var y := Ice.y(s.x, s.y)
	Ch1._knocks(5, {"x": s.x, "z": s.y}, func():
		Snd.say("icecut")
		Bits.burst("drop", Vector3(s.x, y + 0.1, s.y), 9, 0.7)
		Ice.mark(s.x, s.y, 0.7, 4), func():
		Ice.cut(s.x, s.y)
		Bits.splash(s.x, s.y, 0.35)
		Snd.say("plop", 1.2))

## The hole he looks at, if one is near enough to let a line down.
static func hole(p: Vector3, yaw: float) -> Variant:
	var best = null
	for q in Ice.holes:
		var to := Vector2(q[0] - p.x, q[1] - p.z)
		if to.length() < HOLE and absf(angle_difference(yaw, atan2(to.x, to.y))) < 1.2 and (best == null or to.length() < best.distance_to(Vector2(p.x, p.z))): best = Vector2(q[0], q[1])
	return best

class_name Digest
extends RefCounted
## What he eats while something hunts him does its good slowly, over some seconds: a fight is not won out of the food bag (mine, with the beasts made stronger; Robin, 2026-12-29: "All the animals are very
## easy to kill"). In peace it helps at once as it always did, and so does the healing drink wherever he is. Nothing is lost: what is left when the fight is over comes at once.

const FLOW := 5.0            ## health a second, while he is hunted
const SINCE := 4.0           ## seconds since he was last struck
const NEAR := 30.0

static var owed := 0.0
static var _whose: Variant = null      ## the game it was eaten in: another one opened, and it is not his

static func eat(what: String, heal: float) -> void:
	if heal <= 0.0: return
	if what == "healingDrink" or not hunted(): Play.S.hp = minf(Play.max_hp(), Play.S.hp + heal)
	else:
		owed += heal
		_whose = Play.S

## Whether anybody is after him now.
static func hunted() -> bool:
	if Play.now - Play._hurt_at < SINCE: return true
	for b: Foe in Beasts.list:
		if b.alive and b.K.has("foe") and not b.team and b.d < NEAR and b.awake() and b.wait <= 0.0: return true
	return false

static var _look := 0.0
static var _on := false

## The same, asked for at most twice a second: may he rest by the fire (Play._breath).
static var _asked := -9.0
static var _after := false
static func quarry() -> bool:
	if absf(Play.now - _asked) > 0.5:
		_asked = Play.now
		_after = hunted()
	return _after

static func tick(dt: float) -> void:
	if owed <= 0.0: return
	if Play.S.hp <= 0.0 or not is_same(Play.S, _whose):
		owed = 0.0
		return
	_look -= dt
	if _look <= 0.0:
		_look = 0.4
		_on = hunted()
	var q := minf(owed, dt * FLOW if _on else owed)
	owed -= q
	Play.S.hp = minf(Play.max_hp(), Play.S.hp + q)
	if Play.S.hp >= Play.max_hp(): owed = 0.0

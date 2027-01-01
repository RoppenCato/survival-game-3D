class_name Wits
extends RefCounted
## What every man with a mind of his own has in common, whichever side he is on (src/raid_men.gd: who guards a place; src/hird.gd: his fellows): whom he fights, how he walks
## there, that he does not stand in another man. How a blow is struck is Foes.mind's, for all alike. Foe calls: mark, think, hit, fell, crowd, floor_at, under.

const ROOM := 0.80         ## two men stand no nearer each other than this
const JAMMED := 4.0       ## walking so long about one spot he looks for it anew, too
const LOST := 1.4          ## so long without getting on, and he looks for another way

static var all: Array = []        ## every one of them that lives
static var net: Variant = null    ## the ground as they know it (Net: path, clear, is_free), or null: they go straight

var b: Foe
var foe: Variant = null           ## whom he fights: the hero, a Foe of the other side, or null
## Asked from without, between two of his thoughts, his foe may have been taken away meanwhile (a fellow gone, a place put to sleep): even "is" is a fault then.
func on_hero() -> bool: return is_instance_valid(foe) and foe is Hero
func on_other() -> bool: return is_instance_valid(foe) and foe is Foe
var goal := Vector2.INF           ## where he is walking to
var stuck_n := 0                  ## how often he has had to look for another way: the tests count it
var _way := PackedVector2Array()
var _short := false                ## there is no way to it, and he goes as near as he can
var _i := 0
var _to := Vector2.INF
var _round := 0.0               ## how long he has been at the corner he goes round
var _spot := Vector2.INF
var _long := 0.0
var _still := 0.0
var _at := Vector2.INF
var _anew := 0.0
var _seeks := {}                  ## the way he waits for (Net.ask)

func _init(who: Foe) -> void:
	b = who
	b.brain = self
	all.append(self)

static func start() -> void:
	all.clear()
	net = null

func here() -> Vector2: return Vector2(b.p.x, b.p.z)

# ---------------------------------------------------------------- what Foe asks

func mark() -> Variant:
	if foe != null and (not is_instance_valid(foe) or foe is Foe and not foe.alive):
		foe = null
		if b.st == "wind" or b.st == "strike":      # the blow that was meant for the fallen is not turned on the next man, who has his own two to answer
			b.st = "rest"
			b.t = 0.35
			b.a = {}
	return foe

## What a blow that finds him comes to. Man against man, neither of them the hero, they are at it longer: what decides it is what he does (mine; before this a pair was done in six seconds, and he came too late to all of
## them). The same for both sides: nobody is the stronger for being his (tests/sides_test.gd).
const AMONG_THEM := 0.55
func hit(dmg: float, _from: Variant, o: Dictionary, unaware: bool) -> float: return dmg * (1.0 if o.has("him") else AMONG_THEM) * (1.7 if o.has("sly") and unaware else 1.0)

func fell() -> void: all.erase(self)

## He is taken out of the world, dead or alive.
func gone() -> void: all.erase(self)

## Those who are at the same man: they take turns with him (Foes.busy) and spread round whom they fight.
func crowd() -> Array:
	var o := []
	if foe is Foe and Raid.here != "": return Melee.on.get(foe.get_instance_id(), [])
	if foe is Foe:
		for q: Wits in all: if is_same(q.foe, foe): o.append(q.b)
		return o
	for q: Foe in Beasts.list: if q.team == 0 and (q.brain == null or q.brain.on_hero()): o.append(q)
	return o

func floor_at(p: Vector3) -> float: return maxf(Frost.bed(p.x, p.z), Build.deck(p.x, p.z, p.y))
func under(x: float, z: float) -> float: return maxf(Frost.bed(x, z), Build.deck(x, z, b.p.y))

var _had := false                 ## he had somebody to fight a moment ago
func think(dt: float) -> Array:
	_keep_apart(dt)
	if mark() != null:
		_had = true
		return at_him(dt)
	if _had and (b.st == "wind" or b.st == "strike"): b.st = "close"      # and the stroke that was meant for him with it (one stood frozen in his); at a door he hews without a foe, and goes on
	_had = false
	if b.st == "close" or b.st == "rest" and b.t < 0.0 or b.st == "rouse" and b.t < -1.0:      # nobody is left to fight: his arms sink
		b.st = "graze"
		b.a = {}
		b.up = 0.0
		b.side = 0.0
	if b.st == "graze": b.up = 0.0      # who stands in a wall lifts it again at once (plan)
	return plan(dt)

## What he does when there is nobody to fight.
func plan(_dt_: float) -> Array: return [0.0, b.yaw, 0.0]

## What his body does besides going, standing and striking: asleep, kneeling, carrying. m: src/man.gd, all else of it asked already.
func pose(_m: Variant, _dt: float) -> void: pass

## Whether he shows his body himself this frame, in place of Man.fighter: at home, about his own things.
func plays(_dt: float) -> bool: return false

# ---------------------------------------------------------------- fighting

func at_him(dt: float) -> Array:
	if b.st == "graze": rouse(0.15)
	# something stands between them: he goes by the way there is, and does not strike at a wall
	if b.st == "close" and b.td > 0.9 and not _open_to(Vector2(foe.p.x, foe.p.z), dt):
		b.side = 0.0
		b.up -= dt
		b.no_up -= dt
		return walk(Vector2(foe.p.x, foe.p.z), b.K.run if b.td > 4.0 else b.K.trot, dt)
	var m := Foes.mind(b, dt, foe, crowd())
	if m.is_empty(): return [0.0, b.yaw, 0.0]
	if drift != Vector2.ZERO and (b.st == "close" or b.st == "rest"):      # the two of them draw away from where it is thick
		m[0] += drift.dot(Vector2(sin(b.yaw), cos(b.yaw)))
		b.side += drift.dot(Vector2(cos(b.yaw), -sin(b.yaw)))
	return m

var drift := Vector2.ZERO         ## metres a second (Melee)

## Whether he may strike now, or somebody else is at the same man (RaidMen).
func turn() -> bool: return true

## Fights from a place he keeps, his shield up, and does not run after anybody. at: where it is; way: how they all look there.
func keeps(at: Vector2, way: float, dt: float) -> Array:
	var off := here().distance_to(at)
	var free: bool = b.st == "graze" or b.st == "close" or b.st == "rouse"
	if not turn(): b.cd = maxf(b.cd, 0.3)
	if free and off > 1.3:
		b.st = "close"
		return walk(at, b.K.run, dt, 0.4)
	var m := [0.0, atan2(foe.p.x - b.p.x, foe.p.z - b.p.z) if b.td < 6.0 else way, 5.0]
	if free and b.td > 3.4:
		b.st = "close"
		b.no_up -= dt
		b.cd = minf(b.cd, 0.4)
		b.side = 0.0
		if off > 0.12:      # the last step to his place he takes sideways or back, his face where it was: nobody in a line turns his back on what it is there for
			var e := (at - here()) / off
			var pace := clampf(off * 5.0, 0.0, 2.2)
			b.side = e.dot(Vector2(cos(m[1]), -sin(m[1]))) * pace
			m[0] = e.dot(Vector2(sin(m[1]), cos(m[1]))) * pace
	else:
		m = Foes.mind(b, dt, foe, crowd())
		if m.is_empty(): m = [0.0, b.yaw, 0.0]
		if b.st == "close":
			b.side = 0.0
			if m[0] > 0.0 and off > 0.8: m[0] = 0.0
	if b.st == "close" and b.K.has("block") and b.no_up <= 0.0: b.up = maxf(b.up, 0.3)
	return m

var _open := true
var _ask := 0.0
## Whether he could go straight there; asked five times a second.
func _open_to(at: Vector2, dt: float) -> bool:
	if net == null: return true
	_ask -= dt
	if _ask > 0.0: return _open
	_ask = 0.2
	_open = true
	var a := here()
	var n := maxi(1, ceili(a.distance_to(at) / 0.4))
	for i in range(1, n):
		var p := a.lerp(at, float(i) / n)
		if not net.is_free(p.x, p.y) and p.distance_to(at) > 0.8 and p.distance_to(a) > 0.6:
			_open = false
			break
	return _open

## He has seen what he has to fight.
func rouse(secs := 0.4) -> void:
	if b.st != "graze": return
	b.st = "rouse"
	b.t = secs

func calm_down() -> void:
	foe = null
	b.st = "graze"
	b.t = 1.0
	b.a = {}
	b.up = 0.0

# ---------------------------------------------------------------- walking

## [how fast, which way, how quickly it turns], to get to a place; 0 when he is there.
func walk(to: Vector2, speed: float, dt: float, near := 0.5) -> Array:
	var at := here()
	if at.distance_to(to) < near:
		_way.clear()
		_still = 0.0
		return [0.0, b.yaw, 0.0]
	_anew -= dt
	if _seeks.is_empty() and (_to == Vector2.INF or _anew < 0.6 and to.distance_to(_to) > maxf(1.0, 0.12 * at.distance_to(to)) or _way.is_empty() and _anew <= 0.0):      # who runs after somebody far off does not ask anew at each of his steps
		_to = to
		_anew = 1.0
		if net == null:
			_way = PackedVector2Array([at, to])
			_i = 1
		else: _seeks = net.ask(at, to)
	if not _seeks.is_empty() and net.had(_seeks):
		_way = net.drawn(_seeks)
		_seeks = {}
		_short = _way.is_empty() and net.at(at.x, at.y) >= 0 and net.at(to.x, to.y) >= 0
		if _short: _way = net.path(at, net.short_of(at, to))      # as near as he can come
		_i = net.begins(_way, at)
	elif not _seeks.is_empty() and _i >= _way.size(): return [0.0, atan2(to.x - at.x, to.y - at.y), 5.0]      # a frame or two
	# he does not get on: another way, a step aside first
	if _at == Vector2.INF or at.distance_to(_at) > 0.35:
		_at = at
		_still = 0.0
	else:
		_still += dt
		if _still > LOST:
			_still = 0.0
			stuck_n += 1
			_to = Vector2.INF
			_anew = 0.0
			b.push += Vector3(cos(b.yaw), 0, -sin(b.yaw)) * (2.4 if b.rng.randf() < 0.5 else -2.4)
	# nor does he who is pushed to and fro in a doorway: four seconds about one spot, and he thinks again
	if _spot.distance_to(at) > 1.5 or speed < 1.0:
		_spot = at
		_long = 0.0
	else:
		_long += dt
		if _long > JAMMED:
			_long = 0.0
			stuck_n += 1
			_to = Vector2.INF
			_anew = 0.0
	_round = _round + dt if _i < _way.size() and at.distance_to(_way[_i]) < 0.45 else 0.0
	while _i < _way.size() and (net.passed(_way, _i, at) if net != null else at.distance_to(_way[_i]) < 0.45) or _round > 0.6:      # and no corner is gone round for ever
		_i += 1
		_round = 0.0
	var next := _way[_i] if _i < _way.size() else to
	var yaw := atan2(next.x - at.x, next.y - at.y)
	if _short and _i >= _way.size():      # and there he stands and looks over at it; not yet where he wants to be, so he does not stand quite still to those who ask
		_still = 0.0
		return [0.02, yaw, 5.0]
	var off := absf(angle_difference(b.yaw, yaw))
	if _i < _way.size() and next.distance_to(at) < 0.45: speed *= 0.5
	return [speed * (0.25 if off > 1.2 else 0.65 if off > 0.6 else 1.0), yaw, 9.0]

## The hero and he touch (e: towards the hero, gap: how deep). true: he has stepped aside, and the hero is not held.
func shoved(_e: Vector2, _gap: float) -> bool: return false

## Nobody stands in another man. Asked by each of all the others: who is not near his man asks every third time.
var _near_turn := 0
var _near_dt := 0.0
func _keep_apart(dt: float) -> void:
	_near_turn += 1
	_near_dt += dt
	if b.d > 7.0 and (_near_turn + get_instance_id()) % 3: return
	dt = _near_dt
	_near_dt = 0.0
	for q: Wits in all:
		if q == self: continue
		var e := Vector2(b.p.x - q.b.p.x, b.p.z - q.b.p.z)
		if absf(e.x) > ROOM or absf(e.y) > ROOM or absf(b.p.y - q.b.p.y) > 1.4: continue
		var l := e.length()
		if l >= ROOM: continue
		e = e / l if l > 0.01 else Vector2.RIGHT.rotated(b.get_instance_id() % 628 / 100.0)
		var s := minf((ROOM - l) * 0.5, (2.2 if l > 0.6 else 9.0) * dt)      # gently shoulder to shoulder; at once when one has lunged into another
		b.p.x += e.x * s
		b.p.z += e.y * s

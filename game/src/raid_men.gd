class_name RaidMen
extends Wits
## One who guards a place (src/raid.gd): his post and his round, what he sees and hears, his doubt, his cry, and what he does then.
## calm, wonder (he has turned his head), look (he goes to see), roused, asleep. What he feels is shown by what he does, never by a sign over him.

const DAY := 30.0                 ## how far he sees by day, by night; at dusk what lies between
const NIGHT := 11.0
const FULL := PI / 3.0            ## so far to each side he sees all there is
const HALF := PI / 1.8            ## and so far half of it; behind him nothing
const BACK := 1.4                 ## further round than this is behind him
const QUICK := 0.25               ## seconds to know him at arm's length
const SLOW := 2.5                 ## and at the edge of what he sees
const CRY := 4.0                  ## a man who has him in sight cries out so often
const FORGETS := 12.0             ## so long he looks about where he heard something

var mood := "calm"
var light := false                ## sleeps lightly
var tower := false
var post := Vector2.ZERO
var face := 0.0
var round_: Array = []            ## places he walks between, in order; empty: he stands
var doubt := 0.0                  ## 0 to 1: how sure he is that somebody is there
var spot := Vector2.INF           ## where he last saw or heard it
var known := -99.0                ## when he last had him in sight
var cried := -99.0
var _r := 0
var _wait := 0.0
var _up := -1.0                   ## he is getting up, so long yet
var _eye := 0.0
var _turn := 0.0
var _glance := 0.0

## o: round [[x, z], ..], face, tower, asleep, light
func setup(o: Dictionary) -> void:
	post = here()
	face = o.get("face", b.yaw)
	b.yaw = face
	for q: Array in o.get("round", []): round_.append(Vector2(q[0], q[1]))
	tower = o.get("tower", false)
	light = o.get("light", b.rng.randf() < 0.33)
	if o.get("asleep", false): mood = "asleep"
	_wait = b.rng.randf() * 3.0
	_eye = b.rng.randf() * 0.1

# ---------------------------------------------------------------- eyes and ears

static func reach(night: float, mist: float) -> float: return lerpf(DAY, NIGHT, clampf(night, 0.0, 1.0)) * (0.5 if mist > 0.5 else 1.0)

## How much of him this man has in his eye, 0 to 1; 0: he does not see him. at: his feet; bent; lit: a torch in his hand, or a fire by him.
func sees(at: Vector3, bent: bool, lit: bool) -> float:
	if mood == "asleep": return 0.0
	var now: Dictionary = Main.it.sky.now
	var far := reach(now.night, now.mist)
	if lit: far = minf(DAY, far * 2.0)
	if tower: far *= 1.33
	if bent: far *= 0.6
	var e := Vector2(at.x - b.p.x, at.z - b.p.z)
	var d := e.length()
	var off := absf(angle_difference(b.yaw, atan2(e.x, e.y)))
	far *= 1.0 if off < FULL else 0.5 if off < HALF else 0.0
	if d >= far: return 0.0
	if Houses.between(b.p.x, b.p.z, at.x, at.z, maxf(b.p.y, at.y) - (0.75 if bent else 0.0)): return 0.0
	return clampf(1.0 - d / far, 0.02, 1.0)

func hears(at: Vector3, what: String) -> void:
	var p := Vector2(at.x, at.z)
	if mood == "asleep":
		if _up < 0.0 and what in Raid.LOUD: _up = b.rng.randf_range(5.0, 9.0)
		spot = p
		return
	if mood == "roused":
		if Raid.clock - known > 3.0: spot = p
		return
	spot = p
	if what in Raid.LOUD: _rouse_in(b.rng.randf_range(0.6, 1.2))
	else:
		doubt = minf(0.9, doubt + 0.34)
		if mood == "calm": _wonder()

func _wonder() -> void:
	mood = "wonder"
	_wait = b.rng.randf_range(1.2, 2.2)

func _rouse_in(secs: float) -> void:
	if _up < 0.0: _up = secs

## He knows. seen: with his own eyes, and so he cries out.
func rouse_him(seen: bool) -> void:
	if mood == "roused": return
	if mood == "asleep":           # his shield still hangs on the wall
		b.K = b.K.duplicate()
		b.K.erase("block")
	mood = "roused"
	_up = -1.0
	doubt = 1.0
	if seen: cry()

func cry() -> void:
	cried = Raid.clock
	if Raid.roused < 0.0: Raid.roused = Raid.clock
	Snd.at("shout_alarm", b.p + Vector3(0, 1.6, 0), 1.0, b.rng.randf_range(0.92, 1.08))
	Raid.noise(b.p, "shout", self)

# ---------------------------------------------------------------- what Foe asks

func hit(dmg: float, from: Variant, o: Dictionary, unaware: bool) -> float:
	# his blow at the back of a man who has noticed nothing, or on one who sleeps, kills
	if unaware and o.has("sly") and (mood == "asleep" or mood == "calm" and absf(angle_difference(b.yaw, atan2(from.x - b.p.x, from.z - b.p.z))) > BACK): return maxf(dmg, b.hp + 1.0)
	return super(dmg, from, o, unaware)

func fell() -> void:
	super()
	Raid.men.erase(self)
	Raid.noise(b.p, "fall", self)

func gone() -> void:
	super()
	Raid.men.erase(self)

func think(dt: float) -> Array:
	_eye -= dt
	if _eye <= 0.0:
		_look(0.1 - _eye)
		_eye = 0.1
	if _up >= 0.0:
		_up -= dt
		if _up < 0.0:
			_up = -1.0
			rouse_him(false)
	return super(dt)

## Ten times a second: whom has he in sight?
func _look(dt: float) -> void:
	var best: Variant = null
	var most := 0.0
	var h: Hero = Main.it.hero
	if not h.down:
		most = sees(h.p, Fight.sneaking(), Fight.torch_lit())
		if most > 0.0: best = h
	for q: Wits in all:
		if q.b.team == b.team or not q.b.alive: continue
		var k := sees(q.b.p, Fight.sneaking() and q.foe == null, false)
		if k > most:
			most = k
			best = q.b
	if best == null:
		if mood == "wonder": pass      # his doubt stands meanwhile: one noise turns his head, a second brings him to look
		elif mood != "roused": doubt = maxf(0.0, doubt - dt / 8.0)
		elif foe != null and Raid.clock - known > 3.0: calm_down()
		return
	spot = Vector2(best.p.x, best.p.z)
	if mood != "roused":
		doubt += dt / lerpf(SLOW, QUICK, most)
		if doubt >= 1.0: rouse_him(true)
		elif mood == "calm" and doubt > 0.22: _wonder()
	if mood == "roused":
		known = Raid.clock
		if foe == null or foe is Foe and best is Hero and b.td > 6.0: foe = best
		if Raid.clock - cried > CRY: cry()

# ---------------------------------------------------------------- what he does

func plan(dt: float) -> Array:
	match mood:
		"asleep": return [0.0, b.yaw, 0.0]
		"wonder":
			_wait -= dt
			if _wait < 0.0:
				if doubt > 0.45:
					mood = "look"
					_wait = FORGETS
					Snd.at("shout_warn", b.p + Vector3(0, 1.6, 0), 0.8)
				else: mood = "calm"
			return [0.0, _toward(spot), 5.0]
		"look":
			_wait -= dt
			var m := walk(spot, b.K.trot * 0.65, dt, 1.2)
			if m[0] > 0.0 and _wait > 0.0: return m
			if _wait < 0.0:
				mood = "calm"
				doubt = 0.0
			return _about(dt)
		"roused":
			if Raid.plan != "hunt" and Raid.gather != Vector2.INF and Raid.clock - known > 1.0: return _there(Raid.gather, b.K.run, dt)
			if spot == Vector2.INF: return _about(dt)
			var m := walk(spot, b.K.run * 0.8, dt, 1.5)
			return m if m[0] > 0.0 else _about(dt)
	# calm: his round, or his post
	if round_.size():
		if _wait > 0.0:
			_wait -= dt
			return _about(dt)
		var m := walk(round_[_r], 1.25, dt)
		if m[0] == 0.0:
			_r = (_r + 1) % round_.size()
			_wait = b.rng.randf_range(2.0, 6.0)
			_turn = 1.0
			_glance = b.yaw
		return m
	return _there(post, 1.3, dt)

func _there(at: Vector2, speed: float, dt: float) -> Array:
	var m := walk(at, speed, dt, 0.9)
	return m if m[0] > 0.0 else _about(dt)

## He stands and looks about him, now this way and now that, round the way he is set to face.
func _about(dt: float) -> Array:
	var stands := mood == "calm" and round_.is_empty()
	_turn -= dt
	if _turn < 0.0:
		_turn = b.rng.randf_range(2.5, 6.0)
		_glance = b.rng.randf_range(-0.9, 0.9) if stands else b.yaw + b.rng.randf_range(-1.6, 1.6)
	return [0.0, face + _glance if stands else _glance, 1.6]

func _toward(at: Vector2) -> float: return b.yaw if at == Vector2.INF else atan2(at.x - b.p.x, at.y - b.p.z)

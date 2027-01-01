class_name RaidMen
extends Wits
## One who guards a place (src/raid.gd): his post and his round, what he sees and hears, his doubt, his cry, and what he does then.
## calm, wonder (he has turned his head), look (he goes to see), roused, asleep; yields and flees when it is lost. What he feels is shown by what he does, never by a sign over him.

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
var horn := false                 ## he has the horn that wakes all of the place, and blows it once he is sure
var _blows := -1.0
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
var bed: Variant = null           ## where he sleeps: {x, y, z, a}, or null: on the floor
var slot: Variant = null          ## his place in the line (Raid.line): {at, by}
var _lifts := 0.0
var _seen := 0.0
var blaze: Variant = null         ## the burning roof he is putting out (RaidFire.roofs)
# what he is in the battle (src/melee.gd)
var part: Variant = null          ## those he stands with, and comes out with: {at, men, out}; null: with nobody
var role := ""                    ## "holds" him, stands in the "ring" about him, or in the "rear"; "" something else
var round_him := 0.0              ## which way from him he stands there
var stands_at := Vector2.INF
var off := 0.0                    ## and how far
var feint := -99.0                ## until when he makes as if he came
var spent := -99.0                ## until when he has had enough
var gave := false

## o: round [[x, z], ..], face, tower, asleep, light
func setup(o: Dictionary) -> void:
	post = here()
	face = o.get("face", b.yaw)
	b.yaw = face
	for q: Array in o.get("round", []): round_.append(Vector2(q[0], q[1]))
	tower = o.get("tower", false)
	horn = o.get("horn", false)
	if horn: b.fig.hold("hip", "horn")
	if o.has("name"): for q: Dictionary in Text.file("waters").get("people", []): if q.id == o.name: b.K = b.K.merged({"n": q.name}, true)
	light = o.get("light", b.rng.randf() < 0.33)
	if tower:
		var top := Things.slab_at(b.p.x, b.p.z, b.p.y + 8.5)
		if top < b.p.y + 1.0: top = Things.slab_at(b.p.x, b.p.z, b.p.y + 13.0)      # where the ground at its foot lies low: 11.6 m under the walk in the west of Vesterborg
		if top > b.p.y + 1.0:
			b.p.y = top
			_stood_high = top
		else: tower = false
	if o.get("asleep", false):
		mood = "asleep"
		_to_bed()
	_wait = b.rng.randf() * 3.0
	_eye = b.rng.randf() * 0.1

## The nearest bed nobody has, or the floor where he is.
func _to_bed() -> void:
	var m := 7.0
	for q: Dictionary in Village.beds:
		var l := Vector2(q.x - b.p.x, q.z - b.p.z).length()
		if l < m and not all.any(func(w: Wits) -> bool: return w is RaidMen and w.bed != null and is_same(w.bed, q)):
			m = l
			bed = q
	if bed != null:
		b.p = Vector3(bed.x, bed.y + 0.5, bed.z)
		b.yaw = bed.a

## Whether he takes up arms. (RaidFolk: most do not.)
func fights() -> bool: return true
var line := 0             ## which one of the place's own he is, in the order it is filled (RaidSite)

func floor_at(p: Vector3) -> float: return bed.y + 0.5 if bed != null and mood == "asleep" else super(p)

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
	if _hidden(at, bent): return 0.0
	return clampf(1.0 - d / far, 0.02, 1.0)

## Something stands between them. From a tower or a wall one looks over what is near and low; what stands nearer to the other hides him as it does from the ground.
func _hidden(at: Vector3, bent := false) -> bool:
	var from := Vector2(b.p.x, b.p.z)
	if tower: from = from.lerp(Vector2(at.x, at.z), 0.4)
	return Houses.between(from.x, from.y, at.x, at.z, (at.y if tower else maxf(b.p.y, at.y)) - (0.75 if bent else 0.0))

func hears(at: Vector3, what: String) -> void:
	var p := Vector2(at.x, at.z)
	if mood == "asleep":
		if _up < 0.0 and (what in Raid.LOUD or what == "bark" and b.rng.randf() < 0.25): _up = b.rng.randf_range(5.0, 9.0)
		spot = p
		return
	if mood == "roused":
		if Raid.clock - known > 3.0: spot = p
		return
	spot = p
	if what == "bark":      # a dog barks at a hedgehog too: he goes to see
		if mood != "look": _wonder()
		doubt = maxf(doubt, 0.6)
	elif what in Raid.LOUD: _rouse_in(b.rng.randf_range(0.6, 1.2))
	elif not Raid.threat(): spot = Vector2.INF      # somebody goes by, as people do
	else:
		doubt = minf(0.9, doubt + 0.34)
		if mood == "calm": _wonder()

## Fire. That comes before a strange shape in the dark, but not before a blade in his face.
func sees_fire(r: Dictionary) -> void:
	if mood == "yields" or mood == "flees": return
	if mood == "asleep":
		if _up < 0.0: _up = b.rng.randf_range(3.0, 7.0)
		spot = Vector2(r.at.x, r.at.z)
		return
	if slot != null and Raid.holds():      # half of a shield wall stays where it stands, whatever burns behind it
		var gone_ := Raid.line.filter(func(q: Dictionary) -> bool: return q.by != null and Raid.men.has(q.by) and q.by.blaze != null).size()
		if gone_ * 2 >= Raid.line.size(): return
	blaze = r
	Raid.says(self, "fire")

## Water on it, as long as it burns and nobody is at him. null: he has other things to do.
func _at_fire(dt: float) -> Variant:
	if blaze == null: return null
	if not blaze.on or foe != null and b.td < 12.0:
		blaze = null
		return null
	var at := RaidFire.stand(blaze, b.get_instance_id() % 7)
	var k: int = Wits.net.near(at.x, at.y, 3.0) if Wits.net else -1
	if k >= 0: at = Wits.net.place(k)
	var m := walk(at, b.K.run, dt, 1.0)
	if m[0] > 0.0: return m
	RaidFire.douse(blaze, here(), dt)
	return [0.0, atan2(blaze.at.x - b.p.x, blaze.at.z - b.p.z), 5.0]

func _wonder() -> void:
	mood = "wonder"
	_wait = b.rng.randf_range(1.2, 2.2)

func _rouse_in(secs: float) -> void:
	if _up < 0.0: _up = secs

## He knows. seen: with his own eyes, and so he cries out.
func rouse_him(seen: bool) -> void:
	if mood == "roused" or mood == "yields" or mood == "flees": return
	if mood == "asleep":           # his shield still hangs on the wall
		b.K = b.K.duplicate()
		b.K.erase("block")
		b.K.arms = b.K.arms.duplicate()
		b.K.arms.erase("arm")
		b.fig.hold("arm", null)
		_bare(false)
		_gets_up()
	mood = "roused"
	_up = -1.0
	doubt = 1.0
	if seen: cry()
	if horn and _blows < 0.0: _blows = 0.0

## A breath to get it to his mouth, and then all the place hears it; unless he falls first.
func _horn(dt: float) -> Variant:
	if not horn or _blows < 0.0: return null
	_blows += dt
	if _blows > 1.5 and _blows - dt <= 1.5:
		Snd.at("lur", b.p + Vector3(0, 1.7, 0), 1.6)
		Raid.noise(b.p, "horn", self)
	if _blows > 3.2: horn = false
	return [0.0, _toward(spot), 4.0]

func _gets_up() -> void:
	if bed == null: return
	var k: int = Wits.net.near(b.p.x, b.p.z, 2.6) if Wits.net else -1
	if k >= 0:
		var at: Vector2 = Wits.net.place(k)
		b.p.x = at.x
		b.p.z = at.y
	bed = null

## What he holds lies beside him while he sleeps, and on the ground when he has given up.
func _bare(on: bool) -> void: bare(b, on)
static func bare(b_: Foe, on: bool) -> void:
	for w: String in b_.fig.held: (b_.fig.held[w] as Node3D).visible = not on

func cry() -> void:
	cried = Raid.clock
	if Raid.roused < 0.0:
		Raid.roused = Raid.clock
		if Raid.men.filter(func(m: RaidMen) -> bool: return m is RaidFolk).size() > 3: Snd.at("crowd_fear", Vector3(RaidSite.at.x, b.p.y + 1.5, RaidSite.at.y), 0.9)
	Snd.at("shout_alarm", b.p + Vector3(0, 1.6, 0), 1.0, b.rng.randf_range(0.92, 1.08))
	Raid.noise(b.p, "shout", self)

# ---------------------------------------------------------------- what Foe asks

func hit(dmg: float, from: Variant, o: Dictionary, unaware: bool) -> float:
	# his blow at the back of a man who has noticed nothing, or on one who sleeps, kills
	if unaware and o.has("sly") and (mood == "asleep" or mood == "calm" and absf(angle_difference(b.yaw, atan2(from.x - b.p.x, from.z - b.p.z))) > BACK):
		Snd.at("quiet_kill", b.p + Vector3(0, 1.3, 0), 0.8)
		return maxf(dmg, b.hp + 1.0)
	if part != null and not part.out and mood == "roused": Melee.call_part(part)      # shot at where they stand, they come
	if o.has("him") and role == "holds" and b.open <= 0.0:
		_took = _took + 1 if Raid.clock - _took_at < 2.2 else 1
		_took_at = Raid.clock
	return super(dmg, from, o, unaware)

func fell() -> void:
	super()
	Raid.men.erase(self)
	Raid.fallen.append({"at": b.p, "b": b, "bore": fights(), "line": line})
	if b.K.has("boss") and RaidSite.P.has("on_chief") and not Play.S.held.has("jarlSword"): RaidLoot.chest(b.p, "Take his sword and helm", RaidSite.P.on_chief.duplicate())
	Raid.noise(b.p, "fall", self)
	if mood == "roused" and not self is RaidDog: Snd.at("shout_die", b.p + Vector3(0, 1.0, 0), 0.9, 0.95 if fights() else 1.1)

func gone() -> void:
	super()
	Raid.men.erase(self)

func think(dt: float) -> Array:
	if tower and b.p.y < _stood_high - 1.6:      # the lowest walk is 2.1 m over the ground
		_falls_off()
		if not b.alive: return [0.0, b.yaw, 0.0]
	if mood == "yields":
		_keep_apart(dt)
		return [0.0, b.yaw, 0.0]
	if mood == "flees":
		_keep_apart(dt)
		if goal == Vector2.INF: goal = Raid.refuge_from(here())
		return walk(goal, b.K.run, dt, 2.0)
	_eye -= dt
	if _eye <= 0.0:      # who has his man looks about him less often
		var every := 0.1 if mood != "roused" else 0.2 if foe != null else 0.15
		_look(every - _eye)
		_eye = every
	if _up >= 0.0:
		_up -= dt
		if _up < 0.0:
			_up = -1.0
			rouse_him(false)
	var w0: Variant = _horn(dt)
	if w0 != null: return w0
	if blaze != null and mood != "asleep":
		var w: Variant = _at_fire(dt)
		if w != null:
			_keep_apart(dt)
			return w
	return super(dt)

## Ten times a second: whom has he in sight?
func _look(dt: float) -> void:
	var best: Variant = null
	var most := 0.0
	var him := 0.0
	var h: Hero = Main.it.hero
	var peace := mood != "roused" and not Raid.threat()
	if not h.down and not peace:
		most = sees(h.p, Fight.sneaking(), Fight.torch_lit())
		him = most
		if most > 0.0: best = h
	if not peace:
		for f: Fellow in Fellow.crew:
			if f.mood == "down" or not f.b.alive or mood == "roused" and on_other() and not is_same(foe, f.b) and _seen_n % 3: continue      # who fights one of them asks after the others every third time
			var k := sees(f.b.p, Fight.sneaking() and f.foe == null, false)
			if k > most:
				most = k
				best = f.b
	_seen_n += 1
	if best == null:
		if mood != "roused": _bodies(dt)
		if mood == "wonder": pass      # his doubt stands meanwhile: one noise turns his head, a second brings him to look
		elif mood != "roused": doubt = maxf(0.0, doubt - dt / 8.0)
		elif foe != null and Raid.clock - known > 3.0: calm_down()
		return
	spot = Vector2(best.p.x, best.p.z)
	if mood != "roused":
		doubt += dt / lerpf(SLOW, QUICK, most) * (1.7 if Raid.wary else 1.0)
		if doubt >= 1.0: rouse_him(true)
		elif mood == "calm" and doubt > 0.22: _wonder()
	if mood == "roused":
		known = Raid.clock
		if fights() and (Melee.out(self) or b.p.distance_to(best.p) < Melee.CALLED) and (foe == null or on_other() and b.td > 6.0): foe = best
		if him > 0.0 and _goes_for_him(h): foe = h
		if on_hero() and (b.st == "close" or b.st == "graze") and not b.K.has("shoots") and role == "holds": _in_the_way()
		if Raid.clock - cried > CRY: cry()

## They want the one who leads (Wayne, QA: at Alderholt his three did all the fighting): while he has room for one more (Melee), the one who is nearest to him and not in the thick of it with one of his fellows goes for him.
const FROM := 13.0
var _seen_n := 0
var _turned := -99.0              ## when one of his fellows last came between
func _goes_for_him(h: Hero) -> bool:
	if not on_other() or slot != null or tower or b.st != "close" or b.K.has("shoots") or Raid.clock - _turned < 2.5 or Melee.ring.size() or Melee.holds.size() >= Melee.room(): return false
	if b.td < 3.0 and Melee.on_him(b) > 0 and Melee.holds.size(): return false
	var d := b.p.distance_to(h.p)
	if d > FROM: return false
	for m: RaidMen in Raid.men:
		if m != self and m.mood == "roused" and m.on_other() and m.b.alive and m.slot == null and not m.tower and m.fights() and not m.b.K.has("shoots") and m.b.p.distance_to(h.p) < d: return false      # that one is nearer
	return true

## It is his turn with him: he comes, and lets him hear it.
func steps_in() -> void:
	b.cd = b.rng.randf_range(0.10, 0.45)
	b.no_up = maxf(b.no_up, 0.3)
	if b.td > 3.0 and Raid.clock - cried > 1.5:
		cried = Raid.clock
		Snd.at("shout_charge" if b.rng.randf() < 0.5 else "shout_warn", b.p + Vector3(0, 1.6, 0), 0.75, b.rng.randf_range(0.92, 1.1))

## He is after him, but one of his fellows stands before him: then that one is his man.
func _in_the_way() -> void:
	var h: Hero = Main.it.hero
	var e := here().direction_to(Vector2(h.p.x, h.p.z))
	for q: Wits in all:
		if q.b.team == b.team or not q.b.alive: continue
		var o: Vector2 = q.here() - here()
		if o.length() < 2.6 and o.length() < b.td - 0.5 and o.normalized().dot(e) > 0.75:
			foe = q.b
			_turned = Raid.clock
			return

## One of their own lies there.
func _bodies(dt: float) -> void:
	_seen -= dt
	if _seen > 0.0: return
	_seen = 0.5
	for q: Dictionary in Raid.fallen:
		if q.has("told") or sees(q.at, true, false) <= 0.0: continue
		spot = Vector2(q.at.x, q.at.z)
		if here().distance_to(spot) > 9.0 and mood == "calm":
			mood = "look"
			_wait = FORGETS
			return
		for w: Dictionary in Raid.fallen: w.told = true
		Raid.says(self, "body")
		rouse_him(true)
		return

# ---------------------------------------------------------------- in the line

## With a place in the line he fights from where he stands, his shield up, and does not run after anybody.
func at_him(dt: float) -> Array:
	if tower:      # he does not leave his tower: he shoots, or he throws his voice
		var c: Variant = Hook.cutter(self, dt) if on_hero() else null      # somebody climbs up to him: he runs along the walk and cuts the rope
		if c != null:
			b.st = "close"
			b.side = 0.0
			return c
		if on_hero() and not b.K.has("shoots") and _same_walk(dt): return _up_there(dt)
		var t := [0.0, _toward(Vector2(foe.p.x, foe.p.z)), 6.0]
		if b.K.has("shoots") and (b.st != "close" or not _hidden(foe.p) and _free_shot(foe.p, dt)):
			if b.st == "graze": rouse(0.15)
			var m := Foes.mind(b, dt, foe, crowd())
			if m.size(): t = m
		b.side = 0.0
		return [0.0, t[1], t[2]]
	if slot != null and Raid.holds(): return keeps(slot.at, Raid.line_face, dt)
	if on_hero() and (role == "ring" or role == "rear"): return Melee.waits(self, dt)
	if _took > 1 and (b.st == "close" or b.st == "rest") and b.open <= 0.0: _gives_ground()
	var o := super(dt)
	if role == "holds": Melee.apart(self)
	return o

## Somebody has come up on the walk he guards: he fights him there, as far as the walk goes and not a step beside it.
var _with_him := false
var _ask_walk := 0.0
func _same_walk(dt: float) -> bool:
	_ask_walk -= dt
	if _ask_walk <= 0.0:
		_ask_walk = 0.25
		_with_him = Hook.on.is_empty() and absf(foe.p.y - b.p.y) < 1.3 and b.td < 18.0 and Hook._along(b.p, foe.p)
	return _with_him

func _up_there(dt: float) -> Array:
	if b.st == "graze": rouse(0.15)
	var m := Foes.mind(b, dt, foe, [])
	if m.is_empty(): return [0.0, b.yaw, 0.0]
	if role == "ring" or role == "rear":      # another holds him already: he waits, shield up
		b.side = 0.0
		return [0.0, m[1], m[2]]
	var f := Vector2(sin(b.yaw), cos(b.yaw))
	for q: Array in [[f * signf(m[0]), 0], [Vector2(f.y, -f.x) * signf(b.side), 1]]:
		var p: Vector2 = here() + q[0] * 0.55
		if q[0] == Vector2.ZERO or absf(Things.slab_at(p.x, p.y, b.p.y + 0.5) - b.p.y) < 0.4: continue
		if q[1]: b.side = 0.0
		else: m[0] = 0.0
	return m

## Thrust off his wall he falls, and does not get up from it.
func _falls_off() -> void:
	tower = false
	Snd.at("shout_die", b.p + Vector3(0, 1.5, 0), 1.0)
	b.hurt(b.most * 20.0, b.p + Vector3(b.push.x, 0, b.push.z) * -0.2, 6.0, {"him": true})
var _stood_high := 0.0

## Cut twice in a row, he does not wait for the third: a step back and the shield up, and it takes something else than one more cut (a push, a parry, a way round him).
var _took := 0
var _took_at := -99.0
func _gives_ground() -> void:
	_took = 0
	var away := Vector3(b.p.x - foe.p.x, 0.0, b.p.z - foe.p.z).normalized()
	b.push += away * (3.4 if b.K.has("block") else 4.6)
	b.st = "close"
	b.a = {}
	b.pz = 0.0
	b.cd = b.rng.randf_range(0.35, 0.8)
	if b.K.has("block") and b.no_up <= 0.0:
		b.up = b.rng.randf_range(0.9, 1.6)
		b.hangs = b.rng.randf_range(Foes.WAYS.down[0], Foes.WAYS.down[1])

## Who may strike at the same man with him. In the ring and in the line nobody strikes at him who does not hold him.
func crowd() -> Array: return Melee.at_him if on_hero() else Melee.on.get(foe.get_instance_id(), []) if on_other() else []
func turn() -> bool: return not on_hero() or role == "holds" or b.K.has("shoots") or self is RaidDog

var _clear := true
var _ask_shot := 0.0
## From his tower: would an arrow come through, or stick in the next tower or the walk of the wall? Asked four times a second, along the bow of its flight. His own posts do not count (Fight.PAST).
func _free_shot(at: Vector3, dt: float) -> bool:
	_ask_shot -= dt
	if _ask_shot > 0.0: return _clear
	_ask_shot = 0.25
	var to := at + Vector3(0, 1.15, 0)
	var from := b.p + Vector3(0, 1.45, 0)
	var u := (to - from).normalized()
	var far := from.distance_to(to)
	from += u * (0.6 + Fight.PAST)
	var top := from.lerp(to, 0.5) + Vector3(0, 0.75 * (far / 27.0) * (far / 27.0), 0)
	_clear = far < 4.0 or Flight.hits(from, top).is_empty() and Flight.hits(top, to - u * 0.5).is_empty()
	return _clear

var _out_by: Variant = null
var _ask_bar := 0.0
func walk(to: Vector2, speed: float, dt: float, near := 0.5) -> Array:
	if tower: return [0.0, b.yaw, 0.0]
	# out of a barred house by its door, the bar lifted first
	if WaysIn.bars.size() and mood != "calm":
		_ask_bar -= dt
		if _ask_bar <= 0.0:
			_ask_bar = 0.4
			_out_by = WaysIn.way_out(here(), to)
		var q: Variant = _out_by
		if q != null and not q.off:
			var at := WaysIn.by(q, 0.0, -0.75)
			if here().distance_to(at) > 0.8: return super(at, speed, dt, 0.6)
			_lifts += dt
			if _lifts > 0.7:
				_lifts = 0.0
				WaysIn.unbar(q)
			return [0.0, q.a, 8.0]
	return super(to, speed, dt, near)

func pose(m: Variant, dt: float) -> void:
	if mood != "asleep": Bedclothes.off(m.f)
	if mood == "asleep":
		var at := b.p
		_bare(true)
		var lies := Bedclothes.place(bed, b.yaw, float(bed.get("h", 0.55))) if bed != null else {"p": at + Vector3(sin(b.yaw) * 0.9, 0.14, cos(b.yaw) * 0.9), "tilt": -PI / 2.0, "made": false}
		m.p = lies.p
		m.yaw = b.yaw
		m.tilt = lies.tilt
		m.clip = "lie"
		m.pose = null
		m.look = null
		m.reach_r = Hero.LIE.R
		m.reach_l = Hero.LIE.L
		m.rate = 0.5
		m.rigid = true
		Bedclothes.over(m.f, bed if bed != null else {"x": at.x, "z": at.z, "hide": true}, dt, lies.made)
	elif mood == "yields": kneels(m)
	elif horn and _blows >= 0.0:
		var u := smoothstep(0.0, 0.6, _blows)
		m.pose = null
		m.reach_r = {"p": Vector3(-0.10, lerpf(1.0, 1.62, u), lerpf(0.2, 0.26, u)), "y": Vector3.UP, "x": Vector3.BACK, "e": Vector3(-0.8, -0.4, 0.1), "k": 12.0}
	elif blaze != null and blaze.on and b.v < 0.2 and b.st == "graze": m.clip = "interact"

## On his knees, his hands open before him.
static func kneels(m: Variant) -> void:
	m.clip = "sit_ground"
	m.pose = null
	m.rigid = true

## It is lost: he throws down what he has, or runs.
func gives_up() -> void:
	foe = null
	slot = null
	calm_down()
	mood = "yields" if b.rng.randf() < 0.5 else "flees"
	goal = Vector2.INF
	_bare(true)
	Raid.says(self, "yield" if mood == "yields" else "flee")
	Snd.at("drop_arms", b.p, 0.8) if mood == "yields" else Snd.at("shout_flee", b.p + Vector3(0, 1.6, 0), 0.9)

# ---------------------------------------------------------------- what he does

func plan(dt: float) -> Array:
	match mood:
		"asleep":
			_wait -= dt
			if _wait < 0.0 and _up < 0.0:      # one hears that somebody sleeps in there
				_wait = b.rng.randf_range(4.0, 7.0)
				if not light: Snd.at("snore", b.p, 0.5, b.rng.randf_range(0.94, 1.06))
			return [0.0, b.yaw, 0.0]
		"wonder":
			_wait -= dt
			if _wait < 0.0:
				if doubt > 0.45:
					mood = "look"
					_wait = FORGETS
					Snd.at("shout_who" if b.rng.randf() < 0.6 else "shout_warn", b.p + Vector3(0, 1.6, 0), 0.8)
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
			if slot != null and Raid.holds():
				var w := walk(slot.at, b.K.run, dt, 0.4)
				if w[0] == 0.0 and b.K.has("block"): b.up = maxf(b.up, 0.3)
				return w if w[0] > 0.0 else [0.0, Raid.line_face, 5.0]
			if not Melee.out(self): return _there(part.at + (post - part.at).limit_length(3.0), b.K.trot, dt)      # with those he stands with, until they are called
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

class_name TrollCrawler
extends Troll
## The crawler (docs/state/trolls.md): it goes along walls and roof as along the floor, keeps still while one looks at it, and comes down on whom does not. On the floor it bites, claws and leaps, and when it has had enough
## it is up in the dark again. A lit torch held at it keeps it off a while; whoever shoots it off the roof has it lying before him.
## Its own ways, beside Troll's: lurk, stalk (both on the rock), hurry (over the floor to a wall), coil, fly, land.

var on_rock := false            ## it holds on to wall or roof
var hold_on := Vector3.ZERO     ## and there
var nup := Vector3.UP           ## which way is up for it: out from the rock
var ahead := Vector3.BACK       ## and which way it looks
var nerve := 0.0                ## how long the light has held it off
var _seen := 0.0
var _near := 0.0
var _still := 0.0
var _best := 99.0               ## the nearest to him it has come this time, and when
var _gain := 0.0
var _since := 0.0               ## how long it has been up there this time
var _ups := 0                   ## how many times it has gone up
var _B := Basis.IDENTITY        ## how it is turned, off the floor
var _fly := {}                  ## a leap under way: from, to, how it is turned in both, u, secs, high, strike, then
var _shy := false
var _hushed := false
var _wall: Variant = null       ## the way to the wall it makes for
var roof := false               ## what a maker of places may say: it begins up under the roof there (or on the nearest wall)

func put(at_x: float, at_z: float) -> void:
	super(at_x, at_z)
	on_rock = false
	_fly = {}
	nerve = 0.0
	_ups = 0
	_shy = false
	_hushed = false
	nup = Vector3.UP
	if roof and under_rock and _up_there(p): _lurk()

func _lurk() -> void:
	st = "lurk"
	_since = 0.0
	_seen = 0.0
	_near = 0.0

# ---------------------------------------------------------------- the rock

## How much rock there is at a place, 0 to 1, smooth between the cells of the cave.
static func field(q: Vector3) -> float:
	var g := (q - Cave.AT - Cave._corner) / Cave._cell
	var x0 := floori(g.x)
	var y0 := floori(g.y)
	var z0 := floori(g.z)
	var f := Vector3(g.x - x0, g.y - y0, g.z - z0)
	var s := 0.0
	for i in 2:
		for j in 2:
			for m in 2:
				var w := (f.x if i else 1.0 - f.x) * (f.y if j else 1.0 - f.y) * (f.z if m else 1.0 - f.z)
				if w > 0.001 and _cell(x0 + i, y0 + j, z0 + m): s += w
	return s

static func _cell(i: int, j: int, m: int) -> bool:
	var n := Cave._n
	if i < 0 or j < 0 or m < 0 or i >= n.x or j >= n.y or m >= n.z: return true
	var o := i + j * n.x + m * n.x * n.y
	return (Cave._bits[o >> 3] >> (o & 7)) & 1 == 1

## Which way is out of the rock there, over a hand's breadth or two; nothing where there is no rock near.
static func out_of(q: Vector3, wide := 0.45) -> Vector3:
	var g := Vector3.ZERO
	for e: Vector3 in [Vector3.RIGHT, Vector3.UP, Vector3.BACK]: g += e * (field(q - e * wide) - field(q + e * wide))
	return g

## The first rock along a line, or null.
static func meets(from: Vector3, way: Vector3, far: float) -> Variant:
	var s := 0.0
	while s < far:
		s += 0.2
		var q := from + way * s
		if Cave.rock(q.x, q.y, q.z):
			var lo := s - 0.3
			var hi := s + 0.2
			for i in 5:
				var c := (lo + hi) * 0.5
				if field(from + way * c) > 0.5: hi = c
				else: lo = c
			return from + way * hi
	return null

## Straight up, or on the nearest wall as high as that: it takes hold there at once.
func _up_there(q: Vector3) -> bool:
	var from := q + Vector3(0, 1.4, 0)
	if Cave.rock(from.x, from.y, from.z): return false
	var c: Variant = meets(from, Vector3.UP, 11.0)
	if c == null:
		for i in 8:
			var w := Vector3(sin(i * TAU / 8.0), 0.35, cos(i * TAU / 8.0)).normalized()
			c = meets(from + Vector3(0, 1.2, 0), w, 9.0)
			if c: break
	if c == null: return false
	hold_on = c
	var n := out_of(hold_on)
	if n.length() < 0.05: return false
	nup = n.normalized()
	ahead = Basis(Vector3.UP, yaw) * Vector3(0, 0, 1)
	_square()
	_B = _turned()
	on_rock = true
	p = hold_on
	_drawn = p.y
	return true

func _square() -> void:
	ahead -= nup * ahead.dot(nup)
	if ahead.length() < 0.05: ahead = nup.cross(Vector3.RIGHT if absf(nup.x) < 0.8 else Vector3.BACK)
	ahead = ahead.normalized()

func _turned() -> Basis: return Basis(nup.cross(ahead), nup, ahead)

## So far along the rock, over its corners and round them. False: there is nothing to hold on to.
func _creep(way: Vector3, far: float, dt: float) -> bool:
	if way.length() > 0.01:
		way = (way - nup * way.dot(nup))
		if way.length() > 0.01:
			var e := 1.0 - exp(-7.0 * dt)
			ahead = ahead.slerp(way.normalized(), e) if ahead.dot(way.normalized()) > -0.99 else (ahead + nup.cross(ahead) * 0.3)
			_square()
	var q := hold_on + ahead * far
	if far > 0.0:      # a corner before it: the wall there is what it goes on along
		var b: Variant = meets(hold_on + nup * 0.45, ahead, 0.55 + far)
		if b: q = hold_on.lerp(b, minf(1.0, far / 0.5))
	for i in 3:
		var g := out_of(q, 0.3)
		var f := field(q)
		if g.length() < 0.02:
			var c: Variant = meets(q + nup * 0.5, -nup, 1.3)
			if c == null: return false
			q = c
			break
		q += g.normalized() * clampf((f - 0.5) / maxf(g.length() / 0.6, 0.6), -0.2, 0.2)
	hold_on = q
	var n := out_of(q, 0.55)
	if n.length() < 0.05: return false
	n = n.normalized()
	nup = (nup + nup.cross(ahead) * 0.05).normalized() if nup.dot(n) < -0.98 else nup.slerp(n, 1.0 - exp(-8.0 * dt)).normalized()
	_square()
	p = hold_on
	return true

## How high the rock stands over the plane it goes on, there (TrollBody.under).
func _rock_under(x_: float, z_: float) -> float:
	var B := body.plane
	var top := B * Vector3(x_, 0.75, z_)
	var c: Variant = meets(top, -B.basis.y, 1.7)
	return 0.75 - top.distance_to(c) if c else 0.0

# ---------------------------------------------------------------- its mind

func tick(dt: float) -> void:
	if st == "dead" and not _fly.is_empty(): _flies(minf(dt, 0.05))
	super(dt)

func _eye() -> Vector3: return p + nup * 1.0

## Whether he has it before his eyes, near enough and in light enough to see.
func _looked_at() -> bool:
	if d > 17.0: return false
	var cam: Camera3D = Main.it.cam
	var to := _eye() - cam.global_position
	return to.normalized().dot(-cam.global_basis.z) > 0.93 and (Fight.torch_lit() or d < 8.0)

func _mind(dt: float, h: Hero) -> Array:
	_shy = false
	var aw := atan2(h.p.x - p.x, h.p.z - p.z)
	match st:
		"fly": return [0.0, yaw, 0.0]
		"rouse":
			if d < 7.0 and t < 0.25: roared = true      # so near it does not stand and shriek
		"lurk":
			_breath -= dt
			if _breath < 0.0:
				_breath = 3.0 + rng.randf() * 5.0
				if d < 22.0: Trolls.say(k, "notice" if rng.randf() < 0.6 else "idle", _eye(), 0.5)
			if not dummy and not Beasts.at_peace() and not h.down and absf(h.p.y - p.y) < 14.0 and d < maxf(8.5, minf(K.see, Beasts.heard() * 1.5 + 3.0)): _stalk()
			return [0.0, yaw, 0.0]
		"stalk": return _stalks(dt, h)
		"hurry":
			if t < 0.0 or _wall == null:
				_close()
				return [0.0, aw, K.turn]
			var out := Vector3(sin(_wall), 0, cos(_wall))
			var c: Variant = meets(p + Vector3(0, 1.0, 0), out, 1.6)
			if c:
				_takes_hold(c, out)
				return [0.0, yaw, 0.0]
			return [K.run, _wall, K.turn * 1.6]
		"land":
			if t < 0.0: _close()
			return [0.0, aw, K.turn * 0.5 if t < 0.4 else 0.0]
		"wind":
			if a.how == "leap" and t <= 0.0:
				_at_him(h)
				return [0.0, aw, 0.0]
			if on_rock: return [0.0, yaw, 0.0]
		"close":
			if not h.down and not dummy and _held_off(dt, h):
				_shy = true
				if d < 2.3: _springs_back(h)
				return [0.0, aw, K.turn]
			if _bites_done > 0 and d < 3.0 and not h.down and rng.randf() < 0.30 + 0.25 * _bites_done:      # in, and out again: it does not stand and take blows
				_bites_done = 0
				_springs_back(h)
				if st == "fly": return [0.0, aw, K.turn]
			_bites_done = mini(_bites_done, 0)
			if under_rock and _ups < 3 and _grown_tired(dt) and _to_the_wall(h): return [0.0, aw, K.turn]
	return super(dt, h)

func _torch() -> bool: return false      # what light does to it stands here, not there

## A burning torch before its eyes: it hisses, hides its face and does not come, until it cannot wait any longer.
func _held_off(dt: float, h: Hero) -> bool:
	var before := absf(angle_difference(h.yaw, atan2(p.x - h.p.x, p.z - h.p.z))) < 1.0
	if not Fight.torch_lit() or not before or d > 5.0:
		if Fight.torch_lit() and before and d < 9.0 and nerve >= 0.0: cd = maxf(cd, 0.25)      # nor does it leap at a flame
		nerve = maxf(0.0, nerve - dt * 0.5) if nerve > 0.0 else minf(0.0, nerve + dt)
		return false
	nerve += dt
	if nerve > 4.4 + 1.4 * sin(p.x * 3.0 + _ups):
		nerve = -2.5
		cd = 0.0
	if nerve < 0.0: return false
	if nerve - dt <= 0.0 or fmod(nerve, 1.7) < dt: _say("hurt", 0.7, 1.15)
	return true

var _tired := 0.0
var _bites_done := 0
var _sprang := -9.0
func _grown_tired(dt: float) -> bool:
	_tired += dt * (1.0 if hp > most * 0.35 else 0.0)
	return _tired > 7.0 + 2.0 * _ups

func _springs_back(h: Hero) -> void:
	if under_rock and _to_the_wall(h): return
	var u := Vector3(p.x - h.p.x, 0, p.z - h.p.z).normalized()
	for turn: float in [0.0, 0.7, -0.7, 1.5, -1.5]:
		var q := p + u.rotated(Vector3.UP, turn) * 3.4
		if under_rock and Cave._wide_at(q.x, q.z) < 0.7 or absf(ground(q.x, q.z) - p.y) > 1.5: continue
		q.y = ground(q.x, q.z)
		nerve = 0.6
		_leap(q, Vector3.UP, atan2(-u.x, -u.z), 0.34, 0.7, false, "close")
		return

func _stalk() -> void:
	st = "stalk"
	_since = 0.0
	_seen = 0.0
	_near = 0.0
	_best = 99.0
	_gain = 0.0
	_still = 0.6
	wake()
	if not _hushed and d < 24.0:
		_hushed = true
		Snd.quiet(0.35, 3.0)
	Trolls.say(k, "notice", _eye(), 0.7)

## Up on the rock: towards the place over his head, a stretch at a time; quite still while he looks at it.
func _stalks(dt: float, h: Hero) -> Array:
	_since += dt
	var up_ := hold_on.y - h.p.y
	if h.down or Beasts.at_peace():
		_still = 1.0
		return [0.0, yaw, 0.0]
	var seen := _looked_at()
	_seen = _seen + dt if seen else maxf(0.0, _seen - dt * 0.4)
	var can: bool = d < 6.5 and up_ > 0.6 and up_ < 9.0 and _free(h)
	_near = _near + dt if can and d < 4.2 else 0.0
	if can and (_seen > 1.5 or _near > (0.35 if not seen else 1.2)):
		_pounce()
		return [0.0, yaw, 0.0]
	if d < _best - 0.5:
		_best = d
		_gain = _since
	if _since > 18.0 or _seen > 4.0 and d < 12.0 or d > 6.0 and _since - _gain > 2.6 and not seen:      # it comes down where it is, and goes on along the floor
		if _down_here(): return [0.0, yaw, 0.0]
		_since = 0.0
		_gain = 0.0
	if seen and _seen < 1.5 and _since > 0.4: return [0.0, yaw, 0.0]
	_still -= dt
	if _still < -0.9 - rng.randf() * 0.8: _still = 0.15 + rng.randf() * 0.5
	return [0.0 if _still > 0.0 and not seen else 2.6 if d > 7.0 else 1.9, yaw, 0.0]

## Whether nothing but air is between it and him.
func _free(h: Hero) -> bool:
	var from := hold_on + nup * 0.9
	var to := h.p + Vector3(0, 1.0, 0) - from
	return meets(from, to.normalized(), to.length() - 0.5) == null

func _pounce() -> void:
	_wind(_blow_named("coil"))
	Bits.burst("stone", hold_on + nup * 0.2, 6, 0.4, 0.3)

func _wind(b: Dictionary) -> void:
	super(b)
	_bites_done = 0 if b.how == "leap" else _bites_done + 1
	if b.how == "leap": glint = 0.0

## It leaps at where he will be.
func _at_him(h: Hero) -> void:
	var from := p
	var to := h.p + Vector3(h.v.x, 0, h.v.z) * 0.22
	var way := Vector3(to.x - from.x, 0, to.z - from.z)
	var u := way.normalized() if way.length() > 0.1 else Vector3(sin(yaw), 0, cos(yaw))
	to -= u * minf(0.9, way.length() * 0.5)      # its hands come down on him, not its hips
	if under_rock and Cave._wide_at(to.x, to.z) < 0.3: to = h.p
	to.y = ground(to.x, to.z)
	var fall := maxf(0.0, from.y - to.y)
	var secs := clampf(way.length() / 11.0, 0.36, 0.7) if not on_rock else clampf(sqrt(fall * 2.0 / 15.0), 0.34, 1.0)
	_say("roar", 0.8, 1.1)
	_leap(to, Vector3.UP, atan2(u.x, u.z), secs, 0.0 if on_rock else 0.5 + way.length() * 0.10, true, "land")

## Off it goes: to a place, with that for up, looking that way.
func _leap(to: Vector3, up_: Vector3, way: float, secs: float, high: float, strike: bool, then: String) -> void:
	var from := _turned() if on_rock else Basis(Vector3.UP, yaw)
	var f := Basis(Vector3.UP, way) * Vector3(0, 0, 1)
	f = (f - up_ * f.dot(up_)).normalized() if absf(f.dot(up_)) < 0.99 else up_.cross(Vector3.RIGHT).normalized()
	_fly = {"from": p, "to": to, "a": Quaternion(from.orthonormalized()), "b": Quaternion(Basis(up_.cross(f), up_, f).orthonormalized()), "u": 0.0, "secs": secs, "high": high, "strike": strike, "then": then, "fell": on_rock}
	_B = from
	on_rock = false
	if alive: st = "fly"
	v = 0.0
	_show_one = ""
	_play("fly")
	body.loose()

func _flies(dt: float) -> void:
	_fly.u = minf(1.0, _fly.u + dt / _fly.secs)
	var u: float = _fly.u
	var q: Quaternion = (_fly.a as Quaternion).slerp(_fly.b, smoothstep(0.0, 0.8, u))
	var mid := 0.95      # its body goes the straight way, and it turns round that
	var A: Vector3 = _fly.from + Basis(_fly.a) * Vector3(0, mid, 0)
	var E: Vector3 = _fly.to + Basis(_fly.b) * Vector3(0, mid, 0)
	var c := A.lerp(E, u)
	if _fly.fell and E.y < A.y: c.y = lerpf(A.y, E.y, u * u)
	c.y += 4.0 * _fly.high * u * (1.0 - u)
	_B = Basis(q)
	p = c - _B * Vector3(0, mid, 0)
	_drawn = p.y
	if u < 1.0: return
	var f := _fly
	_fly = {}
	p = f.to
	_drawn = p.y
	var out := _B * Vector3(0, 0, 1)
	body.loose()
	if f.then == "stalk":
		on_rock = true
		hold_on = p
		nup = _B.y
		ahead = out
		_square()
		_ups += 1
		_tired = 0.0
		_stalk()
		_seen = 0.0
		return
	yaw = atan2(out.x, out.z)
	_yaw_v = 0.0
	Trolls.say(k, "slam", p, 1.0 if f.strike or not alive else 0.6)
	Bits.cloud(p + Vector3(0, 0.1, 0), Vector3.ZERO, 1.2)
	Bits.burst("stone", p, 8, 0.7, 0.8)
	if not alive: return
	if f.then == "down":
		_goes_down()
		return
	if f.then == "close":
		_close()
		return
	st = "land"
	_play("land")
	t = fig.span("land") * 0.95
	var h: Hero = Main.it.hero
	d = Vector2(h.p.x - p.x, h.p.z - p.z).length()
	open = 0.95
	if not f.strike: return
	var c2 := _ahead(0.75)
	var far := Vector2(h.p.x - c2.x, h.p.z - c2.z).length()
	if h.p.y - p.y > 1.4 or far > 2.1: return
	if h.dash:
		Fight.slipped(self)
		return
	if far > 1.35: return
	var how := Fight.struck(K.dmg * 1.15 * dm, self, {"n": "leap", "heavy": true})
	if how == "parry" or how == "block":      # it has thrown itself upon a shield
		_play("fall")
		st = "rest"
		t = 1.3 if how == "parry" else 0.9
		open = t
	else: t *= 0.7

func _down_here() -> bool:
	var c: Variant = meets(hold_on + nup * 0.8, Vector3.DOWN, 14.0)
	if c == null: return false
	var to := Vector3(c.x, 0, c.z)
	if Cave._wide_at(to.x, to.z) < 0.5: return false
	to.y = ground(to.x, to.z)
	if absf(to.y - c.y) > 1.2: return false
	_leap(to, Vector3.UP, atan2(him.p.x - p.x, him.p.z - p.z), clampf(sqrt(maxf(0.1, p.y - to.y) * 2.0 / 15.0), 0.3, 1.0), 0.0, false, "land")
	return true

## The nearest wall that is not behind him.
func _to_the_wall(h: Hero) -> bool:
	var best := 0.0
	var from := p + Vector3(0, 1.0, 0)
	var his := atan2(h.p.x - p.x, h.p.z - p.z)
	_wall = null
	for i in 12:
		var w := i * TAU / 12.0
		var out := Vector3(sin(w), 0, cos(w))
		var c: Variant = meets(from, out, 9.0)
		if c == null: continue
		var worth := 1.0 - from.distance_to(c) / 12.0 + 0.6 * absf(angle_difference(w, his)) / PI
		if worth > best:
			best = worth
			_wall = w
	if _wall == null: return false
	st = "hurry"
	t = 3.0
	a = {}
	return true

func _takes_hold(c: Vector3, _out: Vector3) -> void:
	var n := out_of(c)
	if n.length() < 0.05:
		_close()
		return
	n = n.normalized()
	if n.y > 0.8:      # no wall, a slope
		_wall = null
		return
	_leap(c, n, yaw, 0.26, 0.0, false, "stalk")
	_fly.b = Quaternion(Basis(n.cross(Vector3.UP - n * n.y).normalized(), n, (Vector3.UP - n * n.y).normalized()).orthonormalized())      # its head upwards

## Knocked off the rock.
func _loses_hold() -> void:
	var c: Variant = meets(hold_on + nup * 0.8, Vector3.DOWN, 16.0)
	var to: Vector3 = c if c else hold_on - Vector3(0, 3, 0)
	var g := ground(to.x, to.z)
	if g > to.y - 1.0: to.y = g
	_leap(to, Vector3.UP, yaw, clampf(sqrt(maxf(0.1, p.y - to.y) * 2.0 / 15.0), 0.25, 1.1), 0.0, false, "down")

func hurt(dmg: float, where: Variant, hard := 1.0, o := {}) -> String:
	var up_there := on_rock
	var how := super(dmg, where, hard, o)
	if how == "hit" and up_there and on_rock: _loses_hold()
	elif how == "hit" and st in ["rouse", "roar", "close", "rest"] and d < 3.6 and now - _sprang > 2.6 and rng.randf() < 0.55:      # struck, it is not there for the next one
		_sprang = now
		_springs_back(Main.it.hero)
	return how

func _dies() -> void:
	var up_there := on_rock or not _fly.is_empty()
	super()
	if up_there:
		if on_rock: _loses_hold()
		_play("death")

func _goes_down() -> void:
	if on_rock: _loses_hold()
	else:
		super()
		_down_thud = 0.42

func stagger(s := 1.7) -> void:
	if on_rock: _loses_hold()
	elif st != "fly": super(s)

# ---------------------------------------------------------------- going, and how it is seen

func _go(dt: float) -> void:
	if st == "fly":
		_flies(dt)
		return
	if not on_rock:
		super(dt)
		return
	var way := Vector3.ZERO
	if st == "stalk" and v > 0.05:
		var goal: Vector3 = him.p + Vector3(0, 4.5, 0)
		way = goal - hold_on
		if d > 5.0:      # round the corners of the cave as one who goes on its floor would, at a man's height and a half and more
			var c: Variant = Cave.way(p.x, p.z, null, true)
			if c is float: way = Vector3(sin(c), clampf(way.y * 0.3, -0.6, 0.9), cos(c))
		way -= nup * way.dot(nup)
		if d < 1.2 and way.length() < 1.5: v = 0.0
		elif way.length() < 0.6: way = Vector3.UP if absf(nup.y) < 0.8 else ahead      # nothing leads nearer from here: up, and on
	elif st == "stalk" or st == "wind": way = (him.p - hold_on) * 0.001 if absf(nup.y) > 0.6 else Vector3.ZERO
	if not _creep(way, v * dt, dt): _loses_hold()

func _at_rest() -> String: return "hang" if on_rock else "shy" if _shy else "idle"

func _stand(dt: float) -> void:
	if on_rock:
		_B = _turned()
		body.plane = Transform3D(_B, hold_on)
		body.under = _rock_under
		position = hold_on
		basis = _B
	elif not _fly.is_empty():
		body.plane = Transform3D.IDENTITY
		body.under = Callable()
		position = p
		basis = _B
	else:
		body.plane = Transform3D.IDENTITY
		body.under = ground
		super(dt)
		return
	scale = Vector3.ONE * size

func _apart() -> void:
	if not on_rock and _fly.is_empty(): super()

func _stepped(_o: TrollBody.Sole, at: Vector3) -> void:
	if d > 30.0 or not alive: return
	Trolls.say(k, "step", at, clampf(v / 4.0, 0.3, 0.9) * (0.8 if on_rock else 1.0), rng.randf_range(0.9, 1.12))
	if on_rock and rng.randf() < 0.3: Bits.burst("stone", at, 2, 0.1, 0.1)      # grit comes down from where it goes

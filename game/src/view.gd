class_name View
extends RefCounted
## The eye behind him: free to look, close to the ground without going into it, out of walls, roofs, hills and the sea, near over his shoulder with the bow up,
## and a step aside when something means him harm. Called once a frame, after he has moved: `view.tick(dt, hero, foe)`.

const LOOK := 0.0032        ## how far it turns for a pixel of the mouse
const EYE := 1.62           ## what it turns round: this high over his feet
const WIDE := 62.0          ## the angle it sees, and how much of it goes with the bow up
const AIM := 11.0
const STEPS := 40           ## how finely the way out to it is felt

var cam: Camera3D
var yaw := 0.0
var pitch := 0.16
var want := 5.6             ## how far off the player has set it, how far it would be now, how far it can be
var dist := 5.6
var got := 5.6
var y := NAN                ## the height it turns round, a little behind his own; NAN: at once where he is
var rate := 0.0             ## how fast it turns, for his head and shoulders
var over := 0.0             ## 0 to 1: the bow is up
var fray := 0.0             ## 0 to 1: something is after him, and how near
var nigh := 0.0
var aside := 0.0
var round_ := 0.0           ## at a tree or a rock it swings round to his right, so that the cut is seen past his back: by so many radians
var talks := 0.0            ## 0 to 1: he talks with somebody, and it stands nearer and to one side of the two
var turn := 0.0             ## so many radians round for that, and where it is on its way to
var _turn_to := 0.0
var _mate: Variant = null   ## with whom
var _side := 1.0
var mid := 0.0              ## it looks between the two of them: so many radians beside him
var _mid_to := 0.0
var own := 0.0              ## 0 to 1: it is at his own eyes, for he looks steeply up
var back := 1.0             ## something draws it back: times as far (Deep: the largest passes under him)
var _turned := 0.0
var shows: Variant = null   ## something is shown to him from where he does not stand (her looks): {at: its middle, yaw, pitch, far: where the eye goes round it, aside: so many radians to the left of the picture's middle it stands}; null: home again
var _gone := 0.0            ## 0 to 1: so far the eye has gone out to it
var _shown := {}
var _round := 0.0           ## which way round it goes there: 0 the short way, or a whole turn more or less

const TALK := {"off": 3.5, "least": 0.50, "most": 0.95, "at": [0.66, 0.85, 1.05, 1.25, 1.4, 1.55, 1.7, 1.85]}   ## how far off; the one he talks with stands between so and so many radians to the side of the way it looks and is left there; else brought to the first of these with room behind him

func look(d: Vector2, k := LOOK) -> void:
	yaw -= d.x * k
	_turned -= d.x * k
	pitch = clampf(pitch + d.y * k, -1.05, 1.45)

## foe: what is after him ({d: how far off}), or null.
func tick(dt: float, h: Hero, foe: Variant = null) -> void:
	var ease_ := Hero.toward
	var I: Hands = Main.it.hands
	over = ease_.call(over, 1.0 if I.aim else 0.0, 10.0, dt)
	if dt > 0.0: rate = ease_.call(rate, _turned / dt, 10.0, dt)
	_turned = 0.0
	round_ = ease_.call(round_, 0.0 if I.aim or I.build or foe != null else maxf(0.46 * Gather.at_work, 0.66 * Play.at_spit), 4.5 if Play.at_spit == 0.0 else 2.2, dt)
	_talk(dt, h, foe != null or I.aim or I.build)
	dist = ease_.call(dist, minf(want, 2.9) if I.aim else lerpf(lerpf(want, minf(want, 4.7), minf(1.0, round_ / 0.46)), minf(want, TALK.off), talks) * back, 9.0, dt)
	cam.fov = WIDE - AIM * over
	var eye := h.p.y + EYE
	var follows := 3.2 if h.fixed and not h.down else 5.0 if h.swim else 11.0 if h.ground else 24.0
	y = eye if is_nan(y) or absf(y - eye) > 2.5 else ease_.call(y, eye, follows, dt)
	# before a beast it steps out to the side and up, so that his own back is not in the way
	var on: bool = foe != null and not I.build and not I.aim
	fray = ease_.call(fray, 1.0 if on else 0.0, 3.0, dt)
	nigh = ease_.call(nigh, clampf(1.0 - (foe.d - 2.0) / 4.0, 0.0, 1.0) if on else 0.0, 3.0, dt)
	var up := minf(1.45, pitch + 0.17 * fray + 0.13 * nigh)
	var way := yaw + round_ + turn
	var out := Vector3(-sin(way) * cos(up), sin(up), -cos(way) * cos(up))
	var from := Vector3(h.p.x, y, h.p.z)
	var far := Cave.reach(from, out, dist) if Cave.inside() else _free(from, out, h)
	got = ease_.call(got, far, 26.0 if far < got else 5.0, dt)
	var t := minf(got, far + 0.25)
	var near := I.build or I.aim
	aside = ease_.call(aside, 0.72 if near else 1.15 + 0.5 * nigh if on else 0.0, 9.0 if near else 3.0, dt)
	var at := from + out * t
	var right := Vector3(-cos(way), 0, sin(way))
	at += right * _beside(at, right, aside * minf(1.0, t / 2.4), h)
	if talks > 0.01: at += right * -_side * _beside(at, right * -_side, 0.35 * talks * minf(1.0, t / 2.4), h)
	at.y = maxf(at.y + aside * 0.2, _least(at))
	# steeply up the ground stops it close behind his feet, and all it saw was the seat of his trousers: from there it goes to his own eyes, and he is out of the way
	own = ease_.call(own, 0.0 if I.aim or h.swim else smoothstep(0.38, 0.55, -up) * (1.0 - smoothstep(1.15, 1.6, t * cos(up))), 14.0, dt)
	if own > 0.002: at = at.lerp(from + Vector3(sin(way) * 0.12, 0.05, cos(way) * 0.12), own)
	cam.global_transform = Transform3D(Basis.from_euler(Vector3(-(pitch + 0.12 * fray + 0.10 * nigh), way + PI + 0.13 * fray + 0.07 * nigh - 0.10 * round_ + mid, 0)), at)
	_go_out(dt)
	Fig.look_from(cam.global_transform)
	var within := Vector2(at.x - h.p.x, at.z - h.p.z).length() < 0.55 and at.y < h.p.y + 2.0
	h.fig.visible = t > 0.75 and own < 0.35 and not within or _gone > 0.35

## Under a black screen: it is his own eye again at once.
func home() -> void:
	shows = null
	_gone = 0.0
	_shown = {}

## Out to what is shown to him and home again: round it, never through it.
func _go_out(dt: float) -> void:
	if shows != null and shows.get("cut") and _gone < 1.0:      # under a black screen: it is there at once
		_shown = shows
		_round = 0.0
		_gone = 1.0
	if shows != null:
		_shown = shows
		if _gone <= 0.0: _round = _way_round(cam.global_position)
	if _shown.is_empty(): return
	var turn_ := angle_difference(atan2(cam.global_position.x - _shown.at.x, cam.global_position.z - _shown.at.z), _shown.yaw) + _round
	_gone = move_toward(_gone, 1.0 if shows != null else 0.0, dt / (0.9 + 0.18 * absf(turn_)))   # a longer way takes a little longer
	if _gone <= 0.0:
		_shown = {}
		return
	var k := smoothstep(0.0, 1.0, _gone)
	var home := cam.global_transform
	var o: Vector3 = home.origin - _shown.at
	var way := atan2(o.x, o.z)
	way += turn_ * k
	var far := lerpf(Vector2(o.x, o.z).length(), _shown.far * cos(_shown.pitch), k)
	var at: Vector3 = _shown.at + Vector3(sin(way) * far, lerpf(o.y, _shown.far * sin(_shown.pitch), k), cos(way) * far)
	at.y = maxf(at.y, _least(at)) + 3.5 * sin(PI * k)
	var there := Basis(Vector3.UP, -_shown.aside) * Basis.looking_at(_shown.at - at)
	cam.global_transform = Transform3D(home.basis.slerp(there, smoothstep(0.0, 0.7, _gone)), at)

## Rather over open water than through a wood, if it is not much further.
func _way_round(from: Vector3) -> float:
	var o: Vector3 = from - _shown.at
	var short := angle_difference(atan2(o.x, o.z), _shown.yaw)
	var cost := func(turn_: float) -> float:
		var c := absf(turn_) * 0.6
		for i in range(1, 8):
			var a := atan2(o.x, o.z) + turn_ * i / 8.0
			var far := lerpf(Vector2(o.x, o.z).length(), _shown.far, i / 8.0)
			var x: float = _shown.at.x + sin(a) * far
			var z: float = _shown.at.z + cos(a) * far
			if Land.height(x, z) > 0.5: c += 0.5
			for t: Array in Things.near(x, z): if Vector2(t[0] - x, t[1] - z).length() < t[2] + 1.5: c += 0.4
		return c
	var long := short - TAU * signf(short)
	return long - short if cost.call(long) < cost.call(short) else 0.0

## When he talks with somebody his own back would hide them: the eye goes softly round to the side that has room, and nearer, so that he is seen from behind his shoulder
## and the other's face is free. Where it goes is settled as the talk begins and laid on top of the mouse, which turns it as ever; it goes home when the talk is over.
func _talk(dt: float, h: Hero, busy: bool) -> void:
	var who: Variant = null
	if Play.talk != null and not busy:
		who = Play.talk.get("q")
		if who == null and Play.talk.who == "Arnor": who = Main.it.smith
	if who != null and _mate != who:
		var at := _face_of(who)
		if Vector2(at.x - h.p.x, at.z - h.p.z).length() < 5.0: _choose(h, at)
		else: who = null
	_mate = who
	h.mate = _face_of(who) if who != null else null
	var on := _mate != null
	var k := 2.6 if on or h.speed < 0.4 else 6.0
	talks = Hero.toward(talks, 1.0 if on else 0.0, k, dt)
	turn = Hero.toward(turn, _turn_to if on else 0.0, k, dt)
	mid = Hero.toward(mid, _mid_to if on else 0.0, k, dt)

static func _face_of(who: Variant) -> Vector3:
	var y_: Variant = who.get("y")
	var low: bool = who.get("sits") == true or who is Smith and who.at == "fire"
	return Vector3(who.x, (y_ if y_ is float else Land.height(who.x, who.z)) + (1.12 if low else 1.60), who.z)

func _choose(h: Hero, face: Vector3) -> void:
	var from := Vector3(h.p.x, h.p.y + EYE, h.p.z)
	var to := atan2(face.x - h.p.x, face.z - h.p.z)
	var off := angle_difference(yaw, to)   # over 0: they stand to his left of the way it looks
	var was := dist
	dist = minf(want, TALK.off)
	var best := -1e9
	var apart := Vector2(face.x - h.p.x, face.z - h.p.z).length()
	for side: float in [1.0, -1.0]:        # 1: the eye goes to the right of the two, they stand to the left in the picture
		var at_: Array = TALK.at.duplicate()
		if off * side > TALK.least and off * side < TALK.most: at_.push_front(off * side)
		for a: float in at_:
			var r := wrapf(off - side * a, -PI, PI)
			var way := yaw + r
			var out := Vector3(-sin(way) * cos(pitch), sin(pitch), -cos(way) * cos(pitch))
			var free := _free(from, out, h)
			var good := free * 1.6 - absf(r) - maxf(0.0, a - 0.66) * 1.2
			var at := from + out * free
			for i in range(1, 8):
				var c := at.lerp(face, i / 8.0)
				if _in_wall(Things.walls_near(c.x, c.z), c): good -= 0.6
			good -= 2.0 * _posts(at, face)
			if good > best:
				best = good
				_turn_to = r
				_side = side
				_mid_to = 0.5 * side * atan2(apart * sin(a), free + apart * cos(a))
	dist = was

## How many posts, barrels and trunks stand between the eye and a face.
static func _posts(eye: Vector3, face: Vector3) -> int:
	var a := Vector2(eye.x, eye.z)
	var e := Vector2(face.x, face.z) - a
	var n := 0
	for q: Array in Things.near(face.x, face.z):
		var d := Vector2(q[0], q[1]) - a
		var u := d.dot(e) / maxf(0.01, e.length_squared())
		if u < 0.05 or (e - d).length() < 0.3 or q.size() > 3 and q[3] < lerpf(eye.y, face.y, u) - 0.2: continue
		if (d - e * minf(u, 1.0)).length() < q[2] + 0.12: n += 1
	return n

## How far out it can go before something is in the way.
func _free(from: Vector3, out: Vector3, h: Hero) -> float:
	var roof := Houses.roof_over(from.x, from.z)
	var inside := roof < INF
	var ground := Land.height(from.x, from.z)
	var builds: bool = Build.pieces is Array and not Build.pieces.is_empty()
	var last := Vector2(1e9, 0)
	var walls := []
	for i in range(1, STEPS + 1):
		var a := from + out * dist * i / STEPS
		var stop := a.y < _bed(a) + 0.5
		var r := Houses.roof_over(a.x, a.z, from.y)
		if r < INF:
			if inside and a.y > r - 0.25 or not inside and a.y < r + 0.45: stop = true
		elif inside and (a.y > ground + 2.7 or dist * i / STEPS > 1.6): stop = true   # out over the wall of the room he stands in, or by its open door: from there it saw him through the wall
		if not stop and builds and Build.within(a.x, a.y, a.z): return maxf(0.45, dist * (i - 1) / STEPS - 0.36)
		if not stop:
			if last.distance_squared_to(Vector2(a.x, a.z)) > 1.0:
				last = Vector2(a.x, a.z)
				walls = Things.walls_near(a.x, a.z)
			stop = _in_wall(walls, a)
		if stop: return maxf(0.45, dist * (i - 1) / STEPS)
	return dist

## Whether a place is within a wall's thickness. Fences do not count.
static func _in_wall(walls: Array, a: Vector3) -> bool:
	for q: Array in walls:
		if a.y > q[5] or q.size() > 7 and q[7] or q.size() > 6 and a.y < q[6]: continue
		var e := Vector2(q[2] - q[0], q[3] - q[1])
		var d := Vector2(a.x - q[0], a.z - q[1])
		if (e * clampf(d.dot(e) / maxf(0.001, e.length_squared()), 0.0, 1.0)).distance_squared_to(d) < 0.0576: return true
	return false

## What it cannot go under: the land, or in the cave its floor. Water does not stop it, it is lifted over the waves (`_least`).
static func _bed(a: Vector3) -> float:
	return Land.height(a.x, a.z)

static func _least(a: Vector3) -> float:
	var land := _bed(a) + 0.55
	return maxf(land, Sea.level(a.x, a.z) + 0.38) if a.y < 1.2 else land

## How far it may step aside without going through a wall there.
func _beside(at: Vector3, right: Vector3, far: float, _h: Hero) -> float:
	if far < 0.05: return far
	var walls := Things.walls_near(at.x, at.z)
	for i in range(1, 7):
		var a := at + right * far * i / 6.0
		if _in_wall(walls, a) or a.y < Land.height(a.x, a.z) + 0.3 or Cave.inside() and Cave.rock(a.x + right.x * 0.3, a.y, a.z + right.z * 0.3): return far * (i - 1) / 6.0
	return far

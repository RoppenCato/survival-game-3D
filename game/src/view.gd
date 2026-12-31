class_name View
extends RefCounted
## The eye behind him: free to look, close to the ground without going into it, out of walls, roofs, hills and the sea, near over his shoulder with the bow up,
## and a small step aside when something means him harm. Called once a frame, after he has moved: `view.tick(dt, hero, foe)`.
## Where it looks is the player's alone: it never turns by itself, not at a tree, a rock, a fire or a foe (Robin, 2026-12-28: "I also dont like how the camera takes a life on its own when chopping and
## mining. Its weird and immersion breaking"). It is turned for him only in a talk and where something is shown to him.

const LOOK := 0.0032        ## how far it turns for a pixel of the mouse
const EYE := 1.62           ## what it turns round: this high over his feet
const WIDE := 54.0          ## the angle it sees unless he chose another (UI.choices.lens), and how much of it goes with the bow up
const AIM := 9.0
const CLOSE := 8.0          ## and how much wider it sees with a wall at its back, so that he stays in the picture in a small room (Terry, QA)
const STEPS := 40           ## how finely the way out to it is felt

var cam: Camera3D
var yaw := 0.0
var pitch := 0.16
var want := 5.9             ## how far off the player has set it, how far it would be now, how far it can be
var dist := 5.9
var got := 5.9
var y := NAN                ## the height it turns round, a little behind his own; NAN: at once where he is
var rate := 0.0             ## how fast it turns, for his head and shoulders
var over := 0.0             ## 0 to 1: the bow is up
var aside := 0.0
var tight := 0.0            ## 0 to 1: something at its back keeps it close to him, and it stands beside him and over his shoulder
var beside := 0.0           ## so far to his right, or left
var _by := 0.0
const ROUND := 48            ## so many ways round him it is felt how far off it can be,
const WIDTH := 9             ## and so many to either side count
const SLOPE := 5.0           ## so many metres further off for every radian away from what stands in the way
const QUICK := 22.0          ## and it never goes in or out faster than so many metres a second
var _ring := PackedFloat32Array()
var _ring_at := Vector3.INF
var _ring_under := false
var _next := 3
var _new := true
var _hid := 0.0             ## 0 to 1: he melts away, for the eye is in him
var talks := 0.0            ## 0 to 1: he talks with somebody, and it stands nearer and to one side of the two
var turn := 0.0             ## so many radians round for that, and where it is on its way to
var _turn_to := 0.0
var _mate: Variant = null   ## with whom
var _side := 1.0
var mid := 0.0              ## it looks between the two of them: so many radians beside him
var _mid_to := 0.0
var own := 0.0              ## 0 to 1: it is at his own eyes, for he looks steeply up
var rock := 0.0             ## 0 to 1: he is under the ground, where the eye is lower and nearer to him (UNDER)
var bent := 0.0             ## 0 to 1: he goes bent under a low roof, and it goes with him
var _turned_off := 0.0
var back := 1.0             ## something draws it back: times as far (Deep: the largest passes under him)
var _turned := 0.0
var shows: Variant = null   ## something is shown to him from where he does not stand (her looks): {at: its middle, yaw, pitch, far: where the eye goes round it, aside: so many radians to the left of the picture's middle it stands}, or {eye, k} (_go_out); null: home again
var filmed := Callable()    ## a film is made of him: this lays the eye where it wants it (tests/film.gd)
var _gone := 0.0            ## 0 to 1: so far the eye has gone out to it
var _shown := {}
var _round := 0.0           ## which way round it goes there: 0 the short way, or a whole turn more or less

const UNDER := {"off": 4.3, "low": 0.24, "bent_off": 2.1, "bent_low": 0.62}      ## Robin, 2026-12-28: the cave should feel big and scary
const TALK := {"off": 3.5, "least": 0.50, "most": 0.95, "at": [0.66, 0.85, 1.05, 1.25, 1.4, 1.55, 1.7, 1.85]}   ## how far off; the one he talks with stands between so and so many radians to the side of the way it looks and is left there; else brought to the first of these with room behind him

func look(d: Vector2, k := LOOK) -> void:
	yaw -= d.x * k
	_turned -= d.x * k
	pitch = clampf(pitch + d.y * k, -1.05, 1.45)

## foe: what is after him ({d: how far off}), or null.
func tick(dt: float, h: Hero, foe: Variant = null) -> void:
	var ease_ := Hero.toward
	var I: Hands = Main.it.hands
	over = ease_.call(over, 1.0 if I.aim else 0.5 if I.sights else 0.0, 10.0, dt)
	if dt > 0.0: rate = ease_.call(rate, _turned / dt, 10.0, dt)
	_turned = 0.0
	var busy: bool = I.aim or I.sights or I.build or foe != null
	_talk(dt, h, busy)
	var far_off := want
	if Cave.inside(): far_off = minf(want, UNDER.bent_off if h.stoops else UNDER.off)
	elif Fish.near > 0.0: far_off = minf(want, lerpf(want, 4.7, smoothstep(0.0, 1.0, Fish.near)))
	rock = ease_.call(rock, 1.0 if Cave.inside() else 0.0, 3.0, dt) if dt > 0.0 else 1.0 if Cave.inside() else 0.0
	bent = ease_.call(bent, 1.0 if h.stoops else 0.0, 5.0, dt)
	dist = ease_.call(dist, minf(far_off, 2.9) if I.aim else minf(far_off, 3.9) if I.sights else lerpf(far_off, minf(far_off, TALK.off), talks) * back, 9.0, dt)
	cam.fov = clampf(UI.choices.lens, 45.0, 90.0) + CLOSE * tight * (1.0 - smoothstep(0.6, 1.3, got)) - AIM * over      # his own choice in the settings; it was written over here every frame until 2026-12-28; 62 until then
	var eye := h.p.y + EYE - rock * lerpf(UNDER.low, UNDER.bent_low, bent)
	eye -= 0.58 * smoothstep(0.0, 1.0, Fish.low)
	var follows := 3.2 if h.fixed and not h.down else 5.0 if h.swim else 11.0 if h.ground else 24.0
	y = eye if is_nan(y) or absf(y - eye) > 2.5 else ease_.call(y, eye, follows, dt)
	# before a foe it steps a little to the side, so that his own back is not in the way
	var on: bool = foe != null and foe.d < (9.0 if aside > 0.3 else 7.0) and not I.build and not I.aim and not I.sights
	var up := pitch
	var way := yaw + turn
	var from := Vector3(h.p.x, y, h.p.z)
	if bent > 0.01:       # in a crack it lies level behind him, and where the crack turns it goes round with it
		up = lerpf(up, minf(up, 0.02), bent)
		_bend(dt, from, way)
	else: _turned_off = 0.0
	way += _turned_off * bent
	var out := Vector3(-sin(way) * cos(up), sin(up), -cos(way) * cos(up))
	var far := _room(dt, from, way, up, h)
	var was := got
	got = far if dt == 0.0 or _new else ease_.call(got, far, 18.0 if far < got else 9.0, dt)
	if dt > 0.0 and not _new: got = clampf(got, was - QUICK * dt, was + QUICK * dt)
	_new = false
	var t := got
	var near := I.build or I.aim or I.sights
	aside = ease_.call(aside, 0.72 if near else 1.15 if on else 1.35 * Fish.near, 9.0 if near else 1.8, dt)
	var at := from + out * t
	var right := Vector3(-cos(way), 0, sin(way))
	_squeeze(dt, h, from + out * minf(t, 0.30), at, right, far, near or on or h.swim or bent > 0.3)
	at = at.lerp(from + out * minf(t, 0.30), tight * (1.0 - smoothstep(0.45, 0.6, t)))   # out of the wall it leans on
	_lean = ease_.call(_lean, -1.0 if on and _battlement(h, right) and not _battlement(h, -right) else 1.0, 4.0, dt)
	at += right * (_beside(at, right * signf(_lean), aside * absf(_lean) * minf(1.0, t / 2.4), h) * signf(_lean) + beside)
	if talks > 0.01: at += right * -_side * _beside(at, right * -_side, 0.35 * talks * minf(1.0, t / 2.4), h)
	at.y += 0.34 * Fish.near
	if Fish.glide > 0.0:      # he sits and fishes, and nothing is touched: it drifts a little out over the water, turning nothing (Fish._eye)
		var g := smoothstep(0.0, 1.0, Fish.glide)
		at += Vector3(sin(way), 0, cos(way)) * 1.5 * g + right * _beside(at, right, 0.55, h) * g - Vector3(0, 0.25 * g, 0)
	at.y = maxf(at.y + aside * 0.2 + tight * _over(at, h, lerpf(0.75, 0.30, minf(1.0, absf(beside) / 0.7))), _least(at))
	# steeply up the ground stops it close behind his feet, and all it saw was the seat of his trousers: from there it goes to his own eyes, and he is out of the way
	own = ease_.call(own, 0.0 if I.aim or h.swim else smoothstep(0.38, 0.55, -up) * (1.0 - smoothstep(1.15, 1.6, t * cos(up))), 14.0, dt)
	if own > 0.002: at = at.lerp(from + Vector3(sin(way) * 0.12, 0.05, cos(way) * 0.12), own)
	cam.global_transform = Transform3D(Basis.from_euler(Vector3(-(pitch + 0.10 * tight), way + PI + mid, 0)), at)
	_go_out(dt)
	if filmed.is_valid():
		filmed.call(cam)
		at = cam.global_position
	Fig.look_from(cam.global_transform, cam.fov)
	var within := Vector2(at.x - h.p.x, at.z - h.p.z).length() < (0.58 if tight > 0.5 else 0.55) and at.y < h.p.y + (2.5 if tight > 0.5 else 2.0)      # his back right against a wall: nothing of him but a tuft of hair at the edge
	_hid = move_toward(_hid, 1.0 if (own > 0.35 or within) and _gone <= 0.35 else 0.0, dt / 0.16)
	h.fig.melt(_hid)

## How far off it can be, looking that way. Not only what stands right behind him counts: what stands to either side of that draws it nearer already before it gets there, so that it goes softly in and
## out as he turns by a house's corner or runs past one. (Until 2026-12-28 it leapt up to 4.5 m in one frame there. Robin: "it like "lags" but its not laggy".) A thin post alone does not draw it in.
func _room(dt: float, from: Vector3, way: float, up: float, h: Hero) -> float:
	var under := Cave.inside()
	if under != _ring_under or _ring.size() != ROUND or dt == 0.0 or from.distance_to(_ring_at) > 1.5:
		_ring.resize(ROUND)
		_ring_under = under
		_new = true
	_ring_at = from
	var mid_ := roundi(way / TAU * ROUND)
	var ask := range(-WIDTH - 1, WIDTH + 2) if _new else [0, -1, 1]
	if not _new:
		_next = 2 + (_next - 1) % WIDTH
		ask.append_array([_next, -_next])
	if not under: _gather(from)
	for i: int in ask:
		var a := (mid_ + i) * TAU / ROUND
		var out := Vector3(-sin(a) * cos(up), sin(up), -cos(a) * cos(up))
		_ring[posmod(mid_ + i, ROUND)] = Cave.reach(from, out, dist, lerpf(0.40, 0.20, bent)) if under else _feel(from, out)
	var best := dist
	for i in range(-WIDTH, WIDTH + 1):
		var k := posmod(mid_ + i, ROUND)
		var far := maxf(_ring[k], minf(_ring[posmod(k - 1, ROUND)], _ring[(k + 1) % ROUND]))      # one alone between two that are free: a post
		best = minf(best, far + SLOPE * maxf(0.0, absf(way - (mid_ + i) * TAU / ROUND) - TAU / ROUND))
	return best

var _walls := []             ## the walls and the rooms so near that they may stand in the eye's way, and whether anything he has built does
var _rooms := []
var _built := false
var _at := Vector3.INF

func _gather(from: Vector3) -> void:
	if from.distance_squared_to(_at) < 0.16 and not _new: return
	_at = from
	var far := dist + 1.0
	var got_ := {}
	_rooms.clear()
	var x := from.x - far
	while x < from.x + far + 4.0:
		var z := from.z - far
		while z < from.z + far + 4.0:
			for w: Array in Things.walls_at(x, z): got_[w] = true
			var rm: Variant = Houses.room_at(x, z)
			if rm != null and not rm in _rooms: _rooms.append(rm)
			z += 4.0
		x += 4.0
	var in_: Variant = Houses.room_at(from.x, from.z)
	if in_ != null and not in_ in _rooms: _rooms.append(in_)
	_walls.clear()
	var c := Vector2(from.x, from.z)
	for w: Array in got_:
		if w.size() > 7 and w[7]: continue
		var a := Vector2(w[0], w[1])
		var b := Vector2(w[2], w[3])
		if Geometry2D.get_closest_point_to_segment(c, a, b).distance_to(c) < far: _walls.append([a, b, w[5], w[6] if w.size() > 6 else -INF, (b - a).normalized(), _clear(w)])
	_built = Build.pieces is Array and not Build.pieces.is_empty() and not Build.near(from.x, from.z, far + 1.0).is_empty()

## The roof over his head; INF in the open, and for one who has climbed up on it.
static func _roof_over(head: Vector3) -> float:
	var r := Houses.roof_over(head.x, head.z)
	return r if head.y < r + 0.2 else INF

## As _free, for the many ways of _room: worked out from the walls themselves and not felt step by step.
func _feel(from: Vector3, out: Vector3) -> float:
	var far := dist
	var flat := Vector2(out.x, out.z)
	var c := Vector2(from.x, from.z)
	var e := c + flat * dist
	for w: Array in _walls:
		var off: float = w[5] / maxf(0.35, absf(flat.normalized().cross(w[4])))      # so far before the wall's middle it stops, along its way; it looks that much further, for a wall it only comes near stood round it as well
		var hit: Variant = Geometry2D.segment_intersects_segment(c, e + flat.normalized() * off, w[0] - w[4] * w[5], w[1] + w[4] * w[5])
		if hit == null: continue
		var t: float = (hit - c).length() / maxf(0.05, flat.length())
		var y_ := from.y + out.y * t
		if y_ > w[2] or y_ < w[3]: continue
		far = minf(far, t - off / maxf(0.5, flat.length()))
	var inside := _roof_over(from)
	var ground := Land.height(from.x, from.z)
	if not _rooms.is_empty():
		var n := ceili(far / 0.35)
		for i in range(1, n + 1):
			var u := far * i / n
			var a := from + out * u
			var r := Houses.roof_over(a.x, a.z, from.y)
			if r < INF:
				if inside < INF and a.y > r - 0.25 or inside == INF and a.y < r + 0.45:
					far = u - 0.35
					break
			elif inside < INF and (a.y > ground + 2.7 or u > 1.6):
				far = u - 0.35
				break
	for i in range(1, 9):
		var u := far * i / 8.0
		var a := from + out * u
		if a.y < _bed(a) + 0.5:
			far = u - far / 8.0
			break
	if _built: far = minf(far, Build.sight(from, out, far) - 0.24)
	return maxf(0.45, far)

## How far round him it must go to have room behind him in a crack of the rock.
func _bend(dt: float, from: Vector3, way: float) -> void:
	var best := -INF
	var to := 0.0
	for a: float in [0.0, 0.2, -0.2, 0.4, -0.4, 0.65, -0.65, 0.9, -0.9]:
		var free := Cave.reach(from, Vector3(-sin(way + a), 0.0, -cos(way + a)), UNDER.bent_off, 0.20) - absf(a) * 0.55 - absf(a - _turned_off) * 0.25
		if free > best:
			best = free
			to = a
	_turned_off = Hero.toward(_turned_off, to, 4.0, dt)

## With a wall or a tree close behind him the eye would sit in his neck and hide whom he meets. It keeps the way it looks, but stands beside him, on the side that has room, and a little higher.
func _squeeze(dt: float, h: Hero, at: Vector3, back_: Vector3, right: Vector3, far: float, off: bool) -> void:
	var on := 0.0 if off else 1.0 - smoothstep(1.2, 2.6, far)
	tight = Hero.toward(tight, on, 7.0 if on > tight else 3.0, dt)
	if tight < 0.01:
		beside = 0.0
		_by = 0.0
		return
	var room := _both(at, back_, right * _by, h) if _by != 0.0 else 0.0
	if room < 0.5:
		var r := _both(at, back_, right, h)
		var l := _both(at, back_, -right, h)
		if _by == 0.0 or maxf(r, l) > room + 0.25: _by = 1.0 if r >= l - 0.1 else -1.0
		room = r if _by > 0.0 else l
	# as far to the side as he is off: further, and he was out of the picture altogether with a wall right behind him; nearer, and he hid whom he meets
	beside = Hero.toward(beside, _by * minf(room, 0.10 + 0.80 * maxf(got, 0.45)) * tight, 7.0, dt)

## Room to that side, by his neck and also where the eye stands behind him: along a wall that runs askew there was room beside him and none back there, and it stood between the logs.
func _both(at: Vector3, back_: Vector3, right: Vector3, h: Hero) -> float: return minf(_beside(at, right, 0.8, h), _beside(back_, right, 0.8, h))

## So far it may go up there under a roof.
static func _over(at: Vector3, h: Hero, up: float) -> float:
	if Cave.inside():
		while up > 0.05 and Cave.rock(at.x, at.y + up + 0.35, at.z): up *= 0.6
		return up if up > 0.05 else 0.0
	var roof := Houses.roof_over(at.x, at.z, h.p.y + 1.0)
	if roof < INF and at.y < roof: up = minf(up, maxf(0.0, roof - 0.3 - at.y))
	if Build.pieces is Array and not Build.pieces.is_empty():
		for i in 3:
			if Build.within(at.x, at.y + up + 0.2, at.z): up *= 0.5
	return up

## Under a black screen: it is his own eye again at once.
func home() -> void:
	shows = null
	_gone = 0.0
	_shown = {}

## Out to what is shown to him and home again: round it, never through it.
func _go_out(dt: float) -> void:
	if shows != null and shows.has("eye"):      # led by whoever shows it, frame by frame (rite.gd): {eye: Transform3D, k: how much of the way from his own eye to that one}
		var led: Transform3D = shows.eye
		var his := cam.global_transform
		_gone = shows.k
		_shown = {}
		cam.global_transform = Transform3D(his.basis.slerp(led.basis, _gone), his.origin.lerp(led.origin, _gone))
		return
	if shows != null and shows.get("cut") and _gone < 1.0:      # under a black screen: it is there at once
		_shown = shows
		_round = 0.0
		_gone = 1.0
	if shows != null:
		_shown = shows
		if _gone <= 0.0: _round = _way_round(cam.global_position)
	if _shown.is_empty():
		_gone = 0.0
		return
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

## How far it keeps from a wall's middle line. A board wall is thin, a log wall is not, and a city's wall or a tower's is up to a metre and a half through: 0.24 m from its middle the eye stood in the wall and saw out through it, or the stones' edges from within.
static func _clear(w: Array) -> float: return maxf(0.24, w[4] + 0.14)

## How far out it can go before something is in the way.
func _free(from: Vector3, out: Vector3, h: Hero) -> float:
	var inside := _roof_over(from) < INF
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
		if (e * clampf(d.dot(e) / maxf(0.001, e.length_squared()), 0.0, 1.0)).distance_squared_to(d) < pow(_clear(q), 2.0): return true
	return false

## What it cannot go under: the land, or in the cave its floor. Water does not stop it, it is lifted over the waves (`_least`).
static func _bed(a: Vector3) -> float:
	return Land.height(a.x, a.z)

static func _least(a: Vector3) -> float:
	var land := _bed(a) + 0.55
	return maxf(land, Sea.over(a.x, a.z, -1.0 if a.y < 1.2 else 1.0) + 0.38)

## Up on a wall's walk it steps to the open side: over the battlements it had their stones before it, and neither him nor whom he meets.
var _lean := 1.0
func _battlement(h: Hero, to: Vector3) -> bool:
	if h.p.y < Land.height(h.p.x, h.p.z) + 1.8: return false
	var walls := Things.walls_near(h.p.x, h.p.z)
	for d: float in [0.6, 1.0, 1.4, 1.8]: if _in_wall(walls, h.p + to * d + Vector3(0, 0.7, 0)): return true
	return false

## How far it may step aside without going through a wall there.
func _beside(at: Vector3, right: Vector3, far: float, _h: Hero) -> float:
	if far < 0.05: return far
	var walls := Things.walls_near(at.x, at.z)
	for i in range(1, 7):
		var a := at + right * far * i / 6.0
		if _in_wall(walls, a) or Build.pieces is Array and not Build.pieces.is_empty() and Build.within(a.x + right.x * 0.2, a.y, a.z + right.z * 0.2) or a.y < Land.height(a.x, a.z) + 0.3 or Cave.inside() and Cave.rock(a.x + right.x * 0.3, a.y, a.z + right.z * 0.3): return far * (i - 1) / 6.0
	return far

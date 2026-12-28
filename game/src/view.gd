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
var back := 1.0             ## something draws it back: times as far (Deep: the largest passes under him)
var _turned := 0.0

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
	round_ = ease_.call(round_, 0.0 if I.aim or I.build or foe != null else 0.46 * Gather.at_work, 4.5, dt)
	dist = ease_.call(dist, minf(want, 2.9) if I.aim else lerpf(want, minf(want, 4.7), round_ / 0.46) * back, 9.0, dt)
	cam.fov = WIDE - AIM * over
	var eye := h.p.y + EYE
	var follows := 3.2 if h.fixed and not h.down else 5.0 if h.swim else 11.0 if h.ground else 24.0
	y = eye if is_nan(y) or absf(y - eye) > 2.5 else ease_.call(y, eye, follows, dt)
	# before a beast it steps out to the side and up, so that his own back is not in the way
	var on: bool = foe != null and not I.build and not I.aim
	fray = ease_.call(fray, 1.0 if on else 0.0, 3.0, dt)
	nigh = ease_.call(nigh, clampf(1.0 - (foe.d - 2.0) / 4.0, 0.0, 1.0) if on else 0.0, 3.0, dt)
	var up := minf(1.45, pitch + 0.17 * fray + 0.13 * nigh)
	var way := yaw + round_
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
	at.y = maxf(at.y + aside * 0.2, _least(at))
	cam.global_transform = Transform3D(Basis.from_euler(Vector3(-(pitch + 0.12 * fray + 0.10 * nigh), way + PI + 0.13 * fray + 0.07 * nigh - 0.10 * round_, 0)), at)
	Fig.look_from(cam.global_transform)
	h.fig.visible = t > 0.75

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

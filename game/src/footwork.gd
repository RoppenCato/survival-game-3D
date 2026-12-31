extends RefCounted
## His feet and his weight as he sets off, stops and turns about (Robin, 2026-12-31: "Its best if its snappy"). Only drawn: where he is, how fast he goes, which way he faces and when he may do a thing are
## Hero's and Fight's, and nothing here is asked by them; tests/steps_same.gd plays the same keys with it and without and finds no difference in any frame.
##   - setting off: the foot he stands on stays where it is on the ground and pushes, the other goes forth, his body is thrown the way of the pushing leg;
##   - turning about at a run: both feet stay where they are in the world and he goes round over them: the stride begins anew where it fits them best, the hips go before the shoulders;
##   - stopping: the foot that comes next is planted before him and the other set beside it, his weight sinks over them; there it stays while he stands.
## Whatever else he begins, a leap, a blow, a dodge, lets go of all of it at once.
## src/body.gd calls `weigh` and `feet` as it lays him over his movements; Hero._clips calls `sense`.

static var off := false            ## as it was before, for the tests that lay before and after side by side

const D := PI / 180.0
const REACH := {"walk": 0.40, "jog": 0.46, "run": 0.52}      ## so far behind his hip, in metres, the foot that pushes stays on the ground
const LETS_GO := 0.11              ## seconds until it has gone over into the stride
const ABOUT := 100.0 * D           ## so far round, at a run, he turns about
const AHEAD := Vector2(0.30, 0.37) ## how far before him he plants his foot as he stops, out of a run and out of a sprint
const PLANTS := 0.085              ## and in how many seconds
const COMES := 0.21                ## and so long the other takes to come beside it
const THROWN := Vector2(0.24, 0.32)      ## how far his body leans with the leg that pushes, in radians, at a run and in the sprint
const BREAKS := 0.07              ## seconds until all of it is gone when he does something else
const STROLLS := 2.4              ## slower than so he walks
const TWISTS := 0.75               ## no ankle turns further than so, in radians
const BALL := 0.13                 ## from the ankle to the ball of the foot
const SINKS := {"start": 0.035, "about": 0.065, "stop": 0.058}
const GIVES := Vector2(0.20, 0.07)       ## so far his hips come down after a foot that stays behind on the ground: at a run, and as he turns about in a sprint, where he is away from it at once and would squat
const DEEPEST := 0.09              ## seconds until his hips are lowest

enum {NONE, STANDS, LEAVES, SWINGS}
class Leg:
	var o: Body.Foot
	var does := NONE
	var t := 0.0
	var most := 0.0
	var high := 0.0                ## how far above the ground it was as this began
	var ball := Vector2.ZERO       ## where in the world the ball of the foot stands: he rises on it and turns on it

var legs: Array[Leg] = []
var kind := ""
var t := 9.0                       ## seconds since it began
var much := 0.0                    ## how much of it he shows: little out of a walk
var way := Vector2.ZERO            ## the way he goes now, in the world, or went
var halting := false               ## his feet are being set for a stand, and take no steps of their own
var _go := Vector2.ZERO
var _plain := false
var _lean := Vector2.ZERO
var _chest := 0.0                  ## the way his chest is turned, in the world; it comes after his hips
var _over := Vector2.ZERO          ## how far his hips stand forward over a foot set before him, in his own measure
var _went := 0.0                   ## how long he has gone
var _first := false
var leans := false                 ## and what he holds before him goes with him: so far is he thrown, and so far down
var thrown := Quaternion()
var sunk := 0.0
var gives := GIVES.x
var more := Quaternion()           ## and so much of both is new since the last picture
var deeper := 0.0
var _part := 1.0                   ## and how much of it all is left when he has begun something else: gone in BREAKS seconds, before any blow lands

static var _table := {}            ## of each gait: where both ankles are against the hips, place after place in it: [left z, left y, right z, right y]
static var _rest := {}             ## how he stands: his feet's places against his own, and how they are turned

func _init(B: Body) -> void:
	for o: Body.Foot in [B.foot_l, B.foot_r]:
		var l := Leg.new()
		l.o = o
		legs.append(l)
	if _table.is_empty(): _read(B)
	_by.resize(Fig.OWN)
	_was.resize(Fig.OWN)

static func _read(B: Body) -> void:
	for n: String in ["walk", "jog", "run", "idle"]:
		var c: Fig.Clip = B.S.clips[n]
		var L: Array[Vector4] = []
		for j in c.n - 1:
			var G: Array[Quaternion] = []
			var P := PackedVector3Array()
			for i in 9:
				var v := c.q[j * B.S.own + i]
				var q := Quaternion(v.x, v.y, v.z, v.w).normalized()
				P.append(c.p[j] if B.par[i] < 0 else P[B.par[i]] + G[B.par[i]] * B.offs[i])
				G.append(q if B.par[i] < 0 else (G[B.par[i]] * q).normalized())
			var a := P[Body.L_FOOT]
			var b := P[Body.R_FOOT]
			if n == "idle":
				var l := (G[Body.L_FOOT] * B.back[Body.L_FOOT]) * Body.XX
				var r := (G[Body.R_FOOT] * B.back[Body.R_FOOT]) * Body.XX
				_rest = {1.0: Vector3(a.x, a.z, atan2(-l.z, l.x)), -1.0: Vector3(b.x, b.z, atan2(-r.z, r.x))}
				break
			L.append(Vector4(a.z - P[0].z, a.y, b.z - P[0].z, b.y))
		if n != "idle": _table[n] = L

## Asked before his legs move on: whether he has just set off, stopped or turned about. Gives back where in his stride he is to begin, or NAN.
func sense(dt: float, h: Hero, lo: String, rate: float) -> float:
	var I: Hands = Main.it.hands
	t += dt
	var plain: bool = not off and h.ground and not h.swim and h.dash.is_empty() and h.fixed == null and not (h.down or h.rung or h.stoops or I.sneak_on) and h.one.is_empty() and h.shove == null and h.step == null and not (h.stance is Body.Pose and h.stance.by_q)
	var go := Vector2.ZERO if h.stands else Vector2(h.v.x, h.v.z)
	var to := NAN
	_part = minf(1.0, _part + dt / 0.10) if plain else maxf(0.0, _part - dt / BREAKS)
	if not plain: drop()
	elif _plain:
		var fits: bool = _table.has(lo) and rate > 0.0 and not h.facing
		if _go == Vector2.ZERO and go != Vector2.ZERO:
			if fits: to = _start(h, go, lo, rate)
			else: drop()
		elif _go != Vector2.ZERO and go == Vector2.ZERO: _stop(h)
		elif go != Vector2.ZERO:
			if fits and lo != "walk" and absf(_go.angle_to(go)) > ABOUT: to = _about(h, go, lo, rate)
			way = go.normalized()
	_plain = plain
	_go = go
	_went = _went + dt if go != Vector2.ZERO else 0.0 if not _first else _went
	return to

## His stride has begun anew at another place: what every bone was turned to runs over into it, or arms and feet would jump. Called when the movements are mixed and nothing is laid over them yet.
func over(dt: float, f: Fig) -> void:
	if _jumps:
		_jumps = false
		_left = 1.0
		for i in Fig.OWN: _by[i] = _was[i] if i in HINGES else _was[i] * f.q[i].inverse()
		_up = _at - f.at
	if _left > 0.0:
		for i in Fig.OWN:
			if i in HINGES: f.q[i] = f.q[i].slerp(_by[i], _left).normalized()      # a knee and an elbow go from the one bend to the other: what is only added would bend them the wrong way
			else: f.q[i] = (Quaternion().slerp(_by[i] if _by[i].w >= 0.0 else -_by[i], _left) * f.q[i]).normalized()
		f.at += _up * _left
		_left = _left * exp(-(19.0 if _plain else 45.0) * dt) if _left > 0.03 else 0.0
	for i in Fig.OWN: _was[i] = f.q[i]
	_at = f.at

const HINGES := [Body.L_SHIN, Body.R_SHIN, Body.L_FORE, Body.R_FORE]
var _jumps := false
var _left := 0.0
var _by: Array[Quaternion] = []
var _was: Array[Quaternion] = []
var _at := Vector3.ZERO
var _up := Vector3.ZERO

## The movements go over into one another sooner as he sets off: the first step is a long one at once.
func sooner(k: float) -> float: return maxf(k, 21.0) if kind == "start" and t < 0.25 else k

## Lets go of whatever it is about.
func drop() -> void:
	if kind == "": return
	kind = ""
	halting = false
	for l in legs:
		l.o.sent = false
		if l.does in [STANDS, SWINGS]: l.does = LEAVES

func _begin(k: String, h: Hero, m: float) -> void:
	kind = k
	t = 0.0
	much = m
	halting = false
	_first = true
	var B := h.body
	for l in legs:
		var a := B.world(l.o.thigh + 2)
		l.t = 0.0
		l.does = NONE
		l.o.sent = false
		l.o.hx = a.x
		l.o.hz = a.z
		l.o.hyaw = l.o.yaw if B.planted > 0.5 else l.o.wyaw
		l.high = maxf(0.0, a.y - h.p.y - Body.ANKLE * B.f.size)
		l.o.rest = Vector2.ZERO

static func fast(v: float) -> float: return clampf((v - 4.4) / 2.4, 0.0, 1.0)

func _start(h: Hero, go: Vector2, lo: String, rate: float) -> float:
	var v := go.length()
	way = go / v
	_begin("start", h, clampf((v - 1.0) / 3.4, 0.15, 1.0) * (0.5 if h.heavy else 1.0))
	# the foot on the far side of the way he goes pushes; straight ahead the one that is before the other, so that the one behind comes through in a long step
	var side := Vector2(cos(h.yaw), -sin(h.yaw)).dot(way)
	var fore := (Vector2(legs[0].o.hx, legs[0].o.hz) - Vector2(legs[1].o.hx, legs[1].o.hz)).dot(way)
	var left := fore - side * 0.6 >= 0.0
	var push := legs[0 if left else 1]
	var other := legs[1 if left else 0]
	push.does = STANDS
	push.most = 0.45 if lo == "walk" else 0.24
	other.does = SWINGS
	other.most = 0.24 if lo == "walk" else lerpf(0.12, 0.095, fast(v))
	_chest = h.yaw
	return 0.30 if left else 0.80

## Where in the stride his feet are nearest to where they are now, seen the new way round.
func _about(h: Hero, go: Vector2, lo: String, rate: float) -> float:
	var v := go.length()
	way = go / v
	_begin("about", h, clampf((v - 1.0) / 3.4, 0.0, 1.0) * (0.5 if h.heavy else 1.0))
	var at := Vector2(h.p.x, h.p.z)
	var z := [0.0, 0.0]
	for i in 2: z[i] = (Vector2(legs[i].o.hx, legs[i].o.hz) - at).dot(way)
	var T: Array = _table[lo]
	var best := 1e9
	var u := 0.0
	var is_ := Vector4.ZERO
	var long := 1.0 + 0.19 * fast(v)
	for j in T.size():
		var q: Vector4 = T[j]
		var e := pow(q.x * long - z[0], 2.0) + pow(q.z * long - z[1], 2.0) + 0.5 * (pow(q.y - Body.ANKLE - legs[0].high, 2.0) + pow(q.w - Body.ANKLE - legs[1].high, 2.0))
		if e < best:
			best = e
			u = j / float(T.size())
			is_ = q
	for i in 2:
		var l := legs[i]
		var y: float = is_.y if i == 0 else is_.w
		if y < 0.16 and z[i] > -0.45:      # it carries him, or pushes
			l.does = STANDS
			l.most = 0.24
		else:
			l.does = SWINGS
			l.most = 0.18
	_jumps = true
	return fposmod(u - Hero.GO[lo], 1.0)

func _stop(h: Hero) -> void:
	var v := _go.length()
	_go_was = v
	if v < STROLLS:      # out of a walk he stops as he always has: planting a foot there looked no better, and slid a little more
		drop()
		return
	way = _go / v
	var m := clampf((v - 0.8) / 3.6, 0.0, 1.0) * smoothstep(0.0, 0.22, _went)
	_begin("stop", h, m)
	halting = true
	var u := fposmod(h.gait + Hero.GO.run, 1.0)
	var left := u >= 0.72 or u < 0.22      # the foot that is on its way forward, or has just come down
	var z := [0.0, 0.0]
	for i in 2: z[i] = (Vector2(legs[i].o.hx, legs[i].o.hz) - Vector2(h.p.x, h.p.z)).dot(way)
	for i in 2: if legs[i].high < 0.04 and z[i] < 0.10 and legs[1 - i].high >= 0.04: left = i == 1      # the one he stands on is behind him already
	for i in 2:
		var l := legs[i]
		l.does = NONE
		l.most = 0.0 if (i == 0) == left else 1.0      # the first is planted, the other comes after
		l.o.heel = z[i]

## His body: thrown the way of the leg that pushes, sunk over the foot that takes him, his chest after his hips. Called by Body when Back has said how his spine goes; all in his own measure.
func weigh(dt: float, B: Body) -> void:
	var S := B.spine
	if not leans:
		thrown = Quaternion()
		sunk = 0.0
	leans = false
	if off or B.rigid:
		_lean = Vector2.ZERO
		_over = Vector2.ZERO
		return
	gives = lerpf(GIVES.x, GIVES.y, fast(_go.length())) if kind == "about" else GIVES.x
	var to := Vector2.ZERO
	if kind in ["start", "about"]:
		for l in legs:
			if l.does != STANDS: continue
			var from := Vector2(B.Fp.x - l.o.hx, B.Fp.z - l.o.hz)
			var on := from.dot(way) + 0.10
			if on > 0.0: to = way * minf(1.0, on / 0.45) * lerpf(THROWN.x, THROWN.y, fast(_go.length())) * much
	_lean = _lean.lerp(to, 1.0 - exp(-(32.0 if to.length_squared() > _lean.length_squared() else 9.0) * dt))
	var rests := (legs[0].o.rest + legs[1].o.rest) * 0.5 * (1.0 - B.wb) if B.stand else Vector2.ZERO
	_over = _over.lerp(rests, 1.0 - exp(-14.0 * dt))
	_chest = lerp_angle(_chest, B.yaw, 1.0 - exp(-11.0 * dt)) if kind in ["start", "about"] and t < 0.6 else B.yaw
	var late := clampf(angle_difference(B.yaw, _chest), -0.50, 0.50) * (1.0 - B.wc)
	var sink := 0.0
	if kind != "" and t < 0.7: sink = float(SINKS[kind]) * much * (1.0 + (-0.55 if kind == "about" else 0.4) * fast(_go.length())) * t / DEEPEST * exp(1.0 - t / DEEPEST)
	if _part == 0.0:
		_lean = Vector2.ZERO
		_over = Vector2.ZERO
		return
	if _lean.length_squared() < 1e-6 and _over.length_squared() < 1e-6 and absf(late) < 0.002 and sink < 0.0005: return
	if not S.live:
		if Body.Back.off: return
		for i in Body.Back.ROWS: S.v[i] = Vector3.ZERO
		for i in 4: S.swing[i] = 0.0
		S.shift = Vector3.ZERO
		S.live = true
	var l := B.Fq.inverse() * Vector3(_lean.x, 0, _lean.y) * _part
	late *= _part
	sink *= _part
	leans = true
	var to_ := Quaternion.from_euler(Vector3(l.z, 0, -l.x) * 0.9)
	more = (to_ * thrown.inverse()).normalized()
	deeper = sink - sunk
	thrown = to_
	sunk = sink
	for i in Body.Back.GIRDLE:
		S.v[i] += Vector3(l.z, 0, -l.x) * [0.55, 0.8, 0.95, 1.0, 0.55, 0.2][i]
		S.v[i].y += late * [0.0, 0.25, 0.6, 1.0, 0.45, 0.0][i]
	S.shift += Vector3(_over.x, -sink, _over.y)

## His feet: called by Body when his hips are set and it is known where the movements have them (wx, wz).
func feet(dt: float, B: Body, hp: Vector3) -> void:
	_first = false
	for l in legs:
		var o := l.o
		l.t += dt
		o.clear = 0.0
		o.knee = minf(1.0, _left * 4.0)
		match l.does:
			NONE:
				o.hold = 0.0
				o.flat = 0.0
			STANDS:
				var j := B.Fp + B.Fq * (hp + B.G[0] * B.offs[o.thigh]) * B.f.size
				var back := Vector2(j.x - o.hx, j.z - o.hz)
				var far: float = REACH.get(B.step if B.step != "sprint" else "run", 0.5)
				o.hold = 1.0
				o.flat = minf(1.0, l.t / 0.05)      # the sole comes down on it, it is not laid flat in one picture
				var round_ := wrapf(o.hyaw - B.yaw - B.off, -PI, PI)      # no ankle turns further than that: he goes round on the ball of his foot
				if absf(round_) > TWISTS: o.hyaw = B.yaw + B.off + signf(round_) * TWISTS
				var sole := Vector2(sin(o.hyaw), cos(o.hyaw)) * BALL * B.f.size
				if l.t <= dt * 1.5: l.ball = Vector2(o.hx, o.hz) + sole
				o.rise = l.high * exp(-45.0 * l.t)
				o.heel = 52.0 * smoothstep(0.08, 0.50, back.dot(way))
				o.hx = l.ball.x - sole.x * cos(o.heel * D)
				o.hz = l.ball.y - sole.y * cos(o.heel * D)
				if back.dot(way) > far or back.length() > 0.62 or l.t > l.most: l.does = LEAVES
			LEAVES:
				o.hold = maxf(0.0, o.hold - dt / (LETS_GO if _plain else BREAKS))
				o.flat = minf(o.flat, o.hold)
				if o.hold == 0.0: l.does = NONE
			SWINGS:
				var u := minf(1.0, l.t / l.most)
				o.hold = 1.0 - u * u * (3.0 - 2.0 * u)
				o.flat = 0.0
				o.rise = l.high * (1.0 - u) + sin(PI * u) * 0.05
				# it comes to its place over the ground, not along it
				o.clear = maxf(0.0, minf(0.07, 0.3 * Vector2(o.hx - o.wx, o.hz - o.wz).length() * o.hold) - o.rise * o.hold)
				if u >= 1.0: l.does = NONE
		o.knee = maxf(o.knee, o.hold)

## His stop, in place of the steps his feet take of their own as he stands. In the frame he comes to stand their places are known (Body._steps); true while it has them.
func halt(dt: float, B: Body) -> bool:
	if not halting: return false
	var v := _go_was
	if t <= dt * 1.5 and not legs[0].o.sent:
		var cs := cos(B.yaw + B.off) * B.f.size
		var sn := sin(B.yaw + B.off) * B.f.size
		var on := B.pose != null and B.hips > 0.0
		var w := Vector2(way.x * cs - way.y * sn, way.x * sn + way.y * cs) / B.f.size      # his way in his own measure
		for l in legs:
			var o := l.o
			var first := l.most == 0.0
			var spot := Vector2(_rest[o.side].x, _rest[o.side].y)
			o.rest = Vector2.ZERO
			var g := Vector4.ZERO
			var turned: float = _rest[o.side].z
			if on:
				g = (B.pose.v if B.pose.track == null else B.goal)[Body.FL if o.side > 0.0 else Body.FR]
				spot = spot.lerp(Vector2(g.x, g.y), B.hips)
			elif first and l.high < 0.04 and o.heel > 0.10:      # it stands before him as it is
				var by := Vector2(o.hx - B.Fp.x, o.hz - B.Fp.z) / (B.f.size * B.f.size)
				o.rest = (Vector2(by.x * cs - by.y * sn, by.x * sn + by.y * cs) - spot).limit_length(0.42)
			else: o.rest = w * (lerpf(AHEAD.x, AHEAD.y, fast(v)) if first else -0.03) * much
			spot += o.rest
			o.x = o.hx
			o.z = o.hz
			o.fx = o.hx
			o.fz = o.hz
			o.fy = o.hyaw
			o.t = 0.0
			o.dur = PLANTS if first else COMES
			o.h0 = l.high
			o.heel = 0.0
			o.sent = true
			o.tx = B.Fp.x + spot.x * cs + spot.y * sn
			o.tz = B.Fp.z + spot.y * cs - spot.x * sn
			o.lift = clampf(Vector2(o.tx - o.x, o.tz - o.z).length() * (0.16 if first else 0.12), 0.0 if first else 0.04, 0.09)
			o.tyaw = B.yaw + (g.z * D if on else B.off + turned)
	if t > 0.42:
		halting = false
		for l in legs: l.o.sent = false
	return halting

var _go_was := 0.0

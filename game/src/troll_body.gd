class_name TrollBody
extends RefCounted
## What is laid over a troll's movements, so that the body belongs to the ground it is on (docs/state/trolls.md): each foot stays where it was set down until it is lifted, on whatever height the ground has there, and takes a
## step of its own when the body has turned away over it; the hips sink to the lower foot; head and neck turn to whom he has in view; the lids blink; his hair lags behind. The same for the hands of one who goes on
## all fours. No bone here has a turn of its own at rest (tools/sculpt/trolls), so the turn of a bone against the figure carries what was made straight to where it goes.

## One foot, or a hand that is walked on.
class Sole:
	var i := 0                    ## thigh, shin, foot
	var j := 0
	var k := 0
	var low := 0.0                ## how high the ankle is when the sole lies flat, as made
	var reach := 1.0              ## how long the limb is
	var n0 := Vector3.RIGHT       ## the way across its bend, as made
	var at := Vector3.ZERO        ## where it stands, in the world, on the ground
	var down := false
	var slip := Vector3.ZERO      ## what is left of the distance between where it stood and where the movement has it
	var s := 1.0                  ## a step of its own under way
	var from := Vector3.ZERO
	var hand := false
	var high := 0.0               ## how far it is off the ground now

var f: Fig
var S: Fig.Src
var under: Callable               ## how high the ground is at a place
var plane := Transform3D.IDENTITY ## which way is up for him: turned over where he goes along a wall or a roof. `under` is asked in its measure, and all here is reckoned in it
var _plane := Transform3D.IDENTITY
var soles: Array[Sole] = []
var G: Array[Quaternion] = []     ## every bone's turn against the figure, and where it is
var P := PackedVector3Array()
var off := PackedVector3Array()   ## each bone's place against the one it hangs on
var X := Transform3D()
var sink := 0.0
var stride := 0.34                ## of his leg's length: so far out of place a foot takes a step of its own
var look: Variant = null          ## whom he looks at: a place in the world, or null
var gaze := 1.0                   ## and how much
var turn_most := Vector2(1.15, 0.7)
var blink := 0.0
var shine := -1.0
var lag := Vector3.ZERO
var stepped: Callable             ## called with the sole and the place each time one is set down
var frozen := false
var led := {}                      ## how far a hand is carried from where the movement has it, metres in the world, by its bone
var let_go := {}                   ## and which of them stand on nothing now
var slow := 1.0                   ## bigger ones take their own steps slower
var _ly := 0.0
var _lp := 0.0
var _lag_v := Vector3.ZERO
var _was := Vector3.INF
var _next_blink := 2.0
var _neck := -1
var _head := -1
var _lids: Array[int] = []
var _rng := RandomNumberGenerator.new()

func _init(fig: Fig, hands := false) -> void:
	f = fig
	S = fig.S
	_rng.randomize()
	for i in S.bones.size():
		off.append(S.rest[i].origin)
		G.append(Quaternion.IDENTITY)
	P.resize(S.bones.size())
	_neck = S.at.get("neck", -1)
	_head = S.at.get("head", -1)
	for n: String in ["lidL", "lidR"]:
		if S.at.has(n): _lids.append(S.at[n])
	for q: Array in [["thiL", "shiL", "footL", false], ["thiR", "shiR", "footR", false], ["armL", "foreL", "handL", true], ["armR", "foreR", "handR", true]]:
		if q[3] and not hands or not S.at.has(q[0]): continue
		var o := Sole.new()
		o.i = S.at[q[0]]
		o.j = S.at[q[1]]
		o.k = S.at[q[2]]
		o.hand = q[3]
		o.low = S.whole[o.k].origin.y
		var a: Vector3 = S.whole[o.i].origin
		var b: Vector3 = S.whole[o.j].origin
		var c: Vector3 = S.whole[o.k].origin
		o.reach = a.distance_to(b) + b.distance_to(c)
		o.n0 = (c - a).cross(b - a).normalized()
		soles.append(o)

## His feet are where the movement has them, from now on: he has been moved.
func loose() -> void:
	for o in soles: o.down = false
	_was = Vector3.INF

func _fk() -> void:
	var q := f.q
	var par := S.par
	for i in q.size():
		var p := par[i]
		if p < 0:
			G[i] = q[i]
			P[i] = f.at
		else:
			G[i] = G[p] * q[i]
			P[i] = P[p] + G[p] * off[i]

static func _frame(a: Vector3, n: Vector3) -> Basis:
	var x := a.normalized()
	var y := (n - x * n.dot(x)).normalized()
	return Basis(x, y, x.cross(y))

## A limb of two bones carried from where the movement has it to an end of its own.
func _reach(o: Sole, end: Vector3, turn: Quaternion) -> void:
	var A := P[o.i]
	var J := P[o.j]
	var E := P[o.k]
	var la := A.distance_to(J)
	var lb := J.distance_to(E)
	var v := end - A
	var d := clampf(v.length(), absf(la - lb) * 1.02 + 0.001, (la + lb) * 0.9992)
	var u := v.normalized()
	var way := J - A - u * (J - A).dot(u) + Vector3(0, 0, 0.02 * la)      # the knee points where it pointed
	way = (way - u * way.dot(u)).normalized()
	var x := (la * la - lb * lb + d * d) / (2.0 * d)
	var j := A + u * x + way * sqrt(maxf(la * la - x * x, 0.0))
	end = A + u * d
	var n := u.cross(way)
	var g1 := Quaternion((_frame(j - A, n) * _frame(J - A, G[o.i] * o.n0).inverse()).orthonormalized()) * G[o.i]
	var g2 := Quaternion((_frame(end - j, n) * _frame(E - J, G[o.j] * o.n0).inverse()).orthonormalized()) * G[o.j]
	G[o.i] = g1
	G[o.j] = g2
	G[o.k] = turn
	P[o.j] = j
	P[o.k] = end
	f.q[o.i] = (G[S.par[o.i]].inverse() * g1).normalized()
	f.q[o.j] = (g1.inverse() * g2).normalized()
	f.q[o.k] = (g2.inverse() * turn).normalized()

## f.q and f.at hold the pose of the movements (Fig.sample); it goes from here to the skin.
func lay(dt: float) -> void:
	if frozen: return
	X = f.global_transform
	var size := X.basis.get_scale().y
	var back := X.affine_inverse()
	var eyes := back
	if plane != _plane or plane != Transform3D.IDENTITY:      # the rock goes round under him: what stands on it stands where it stood
		var m := plane.affine_inverse() * _plane
		_plane = plane
		X = plane.affine_inverse() * X
		back = X.affine_inverse()
		for o in soles:
			o.at = m * o.at
			o.from = m * o.from
			o.slip = m.basis * o.slip
			o.slip.y = 0.0
		if _was != Vector3.INF: _was = m * _was
	_fk()
	var ends := PackedVector3Array()
	var least := 0.0
	var up := 0.0
	var speed := Vector3.ZERO
	if _was != Vector3.INF and dt > 0.0: speed = ((X.origin - _was) / dt).limit_length(12.0)
	_was = X.origin
	if under.is_valid():
		for o in soles:
			var w: Vector3 = X * P[o.k] + led.get(o.k, Vector3.ZERO)
			if let_go.has(o.k):
				o.down = false
				o.slip *= exp(-9.0 * dt / slow)
				o.high = 1.0
				ends.append(w + o.slip)
				continue
			var g: float = under.call(w.x, w.z)
			var lift := maxf(0.0, (P[o.k].y - o.low) * size)
			var L := o.reach * size
			if lift < (0.05 if o.hand else 0.075) * L:
				if not o.down:
					o.down = true
					o.s = 1.0
					o.at = Vector3(w.x + o.slip.x, 0, w.z + o.slip.z)
					o.slip = Vector3.ZERO
					if stepped.is_valid() and o.high > 0.05 * L: stepped.call(o, plane * Vector3(o.at.x, g, o.at.z))
				var far := Vector2(o.at.x - w.x, o.at.z - w.z).length()
				if far > 1.6 * L:      # he was put somewhere else
					o.at = Vector3(w.x, 0, w.z)
					far = 0.0
				var tight := (X * P[o.i] + Vector3(0, minf(sink, 0.0), 0)).distance_to(Vector3(o.at.x, g + o.low * size, o.at.z)) > 0.995 * L      # he has gone or turned so far that the leg does not reach where the foot stands: it follows, and is not dragged
				if o.s >= 1.0 and (far > stride * L and not _stepping(o) or tight and far > 0.06 * L):
					o.s = 0.0
					o.from = o.at
				if o.s < 1.0:
					o.s = minf(1.0, o.s + dt * (1.0 + 0.5 * far / L) / (0.42 * slow))
					var e := smoothstep(0.0, 1.0, o.s)
					var to := w + speed * 0.12 * slow
					o.at = Vector3(lerpf(o.from.x, to.x, e), g, lerpf(o.from.z, to.z, e))
					lift = maxf(lift, sin(PI * o.s) * 0.13 * L)
					if o.s >= 1.0 and stepped.is_valid(): stepped.call(o, plane * Vector3(o.at.x, g, o.at.z))
				g = under.call(o.at.x, o.at.z)
				o.at.y = g
				w = Vector3(o.at.x, g + o.low * size + lift, o.at.z)
			else:
				if o.down:
					o.down = false
					o.slip = Vector3(o.at.x - w.x, 0, o.at.z - w.z)
				o.slip *= exp(-9.0 * dt / slow)
				w += o.slip
				g = under.call(w.x, w.z)
				w.y = g + o.low * size + lift
			o.high = lift
			ends.append(w)
			var dy := g - X.origin.y
			if not o.hand: least = minf(least, dy + lift * 0.35)
			up += dy / soles.size()
		sink = lerpf(sink, clampf(minf(least, up), -0.40 * soles[0].reach * size, 0.25 * soles[0].reach * size), 1.0 - exp(-9.0 * dt / slow))
	if absf(sink) > 0.0005:
		var by := Vector3(0, sink / size, 0)
		f.at += by
		for i in P.size(): P[i] += by
	if under.is_valid():
		for i in soles.size():
			var o := soles[i]
			var turn := G[o.k]
			var free := 0.2 * o.reach * size
			if o.high < free and plane == Transform3D.IDENTITY:      # the sole lies as the ground slopes
				var e := 0.18 * o.reach * size
				var c := ends[i]
				var n := Vector3((under.call(c.x - e, c.z) - under.call(c.x + e, c.z)) / (2.0 * e), 1.0, (under.call(c.x, c.z - e) - under.call(c.x, c.z + e)) / (2.0 * e))
				n = (back.basis * n.limit_length(1.5)).normalized()
				turn = Quaternion.IDENTITY.slerp(Quaternion(Vector3.UP, n), (1.0 - o.high / free) * 0.85) * turn
			_reach(o, back * ends[i], turn)
	_looks(dt, eyes)
	_lids_go(dt)
	# hair and hide stay behind when he moves, and swing on when he stops
	var h := minf(dt, 0.03)
	var want := (-(plane.basis * speed) * 0.055).limit_length(0.22 * size)
	_lag_v += ((want - lag) * 60.0 - _lag_v * 9.0) * h
	lag += _lag_v * h

func _stepping(o: Sole) -> bool:
	for q in soles:
		if q != o and q.s < 0.75 and q.hand == o.hand: return true
	return false

func _looks(dt: float, back: Transform3D) -> void:
	if _head < 0 or _neck < 0: return
	var wy := 0.0
	var wp := 0.0
	if look is Vector3 and gaze > 0.0:
		var to := (back * (look as Vector3)) - P[_head]
		var face := G[_head] * Vector3(0, 0, 1)
		var y := atan2(to.x, to.z)
		var p := atan2(-to.y, Vector2(to.x, to.z).length())
		if absf(y) < 2.3:
			wy = clampf(angle_difference(atan2(face.x, face.z), y), -turn_most.x, turn_most.x) * gaze
			wp = clampf(p - atan2(-face.y, Vector2(face.x, face.z).length()), -turn_most.y, turn_most.y) * gaze
	var e := 1.0 - exp(-5.0 * dt / slow)
	_ly += (wy - _ly) * e
	_lp += (wp - _lp) * e
	if absf(_ly) + absf(_lp) < 0.002: return
	var side := Basis(Vector3.UP, _ly) * Vector3.RIGHT
	var n := Quaternion(Vector3.UP, _ly * 0.4) * Quaternion(Vector3.RIGHT, _lp * 0.3) * G[_neck]
	var hd := Quaternion(side, _lp) * Quaternion(Vector3.UP, _ly) * G[_head]
	f.q[_neck] = (G[S.par[_neck]].inverse() * n).normalized()
	f.q[_head] = (n.inverse() * hd).normalized()

func _lids_go(dt: float) -> void:
	_next_blink -= dt
	if _next_blink < 0.0: _next_blink = 1.6 + _rng.randf() * 4.5
	var k := blink
	if _next_blink < 0.24: k = maxf(k, smoothstep(0.0, 0.07, _next_blink) * smoothstep(0.24, 0.13, _next_blink))
	if k <= 0.0: return
	for i in _lids: f.q[i] = f.q[i] * Quaternion(Vector3.RIGHT, 0.45 * k)

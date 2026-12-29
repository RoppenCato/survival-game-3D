class_name Hang
extends RefCounted
## What hangs on a figure and swings after it: braids and loose hair, and a cape's three chains down his back. Each bone's end is a weight on a spring
## that hangs toward the ground; a cape is held off his back, his legs and his arms. It works on the world's places, so that a turn, a stop and a jump are felt.

const EDGE := 0.06                 ## how far a wide cloak goes on beyond its outer chains

class Link:
	var bone := 0
	var from := 0                 ## the bone it hangs on
	var off := Vector3.ZERO
	var rest := Quaternion()
	var long := 0.11
	var t := Vector3.ZERO         ## where its end is, in the world
	var v := Vector3.ZERO
	var on := false
	var k := 150.0                ## how stiff, how damped, how much it hangs, and how far it may bend
	var c := 11.0
	var g := 0.25
	var most := 0.32
	var i := 0
	var q := Quaternion()         ## how it stands now, in the world
	var p := Vector3.ZERO

var f: Fig
var hair: Array[Link] = []
var capes: Array = []             ## three chains of three links
var _by := {}                     ## bone number: its link
var _caps: Array = []             ## his limbs, as round posts: [end, other end, thickness ..], see _post
var sleeve := 0.0                 ## how much thicker his arms are for what he has on them
var coat := 0.0                   ## how much thicker his body and thighs are
var weight := 0.0                 ## how heavy the cape is: 0 it flies after him, 1 it goes with him and hangs straight down
var _back := Vector3.ZERO         ## where he was
var seat: Array[Vector3] = []     ## the log or bench he sits on: the middle of its top, half its length, half its depth toward his back. The cloak falls over its back edge
var between := false              ## the cloth from one chain to the next is held off his limbs too (a wide cloak of wool)

func _init(fig: Fig) -> void:
	f = fig
	for n in ["braidA", "braidB", "hairA", "hairB"]:
		if not f.S.at.has(n): continue
		var l := _link(n)
		if n.begins_with("b"):
			l.k = 95.0
			l.c = 7.0
			l.g = 0.45
			l.most = 0.62
		hair.append(l)
	for s in ["L", "M", "R"]:
		var chain: Array[Link] = []
		for i in 3:
			if not f.S.at.has("cape%s%d" % [s, i + 1]): continue
			var l := _link("cape%s%d" % [s, i + 1])
			l.i = i
			l.k = 95.0 - 18.0 * i
			l.c = 7.5 - i
			l.g = 0.30 + 0.22 * i
			l.most = 0.95 + 0.15 * i
			chain.append(l)
		for i in chain.size(): chain[i].long = chain[mini(i + 1, chain.size() - 1)].off.length()
		if chain.size(): capes.append(chain)

func _link(n: String) -> Link:
	var l := Link.new()
	l.bone = f.S.at[n]
	_by[l.bone] = l
	l.from = f.S.par[l.bone]
	l.off = f.S.rest[l.bone].origin
	l.rest = f.S.rest[l.bone].basis.get_rotation_quaternion()
	return l

## Under a hood the braids lie against his neck, out of sight.
func tuck(on: bool) -> void:
	for l in hair: f.sk.set_bone_pose_scale(l.bone, Vector3.ONE * (0.02 if on else 1.0))

## The links' turnings laid on the skin. Called when the body's own numbers are known (Fig.body), before the skin is written.
func swing_hair(dt: float) -> void:
	if dt <= 0.0: return
	var b := f.body
	var h := minf(dt, 1.0 / 30.0)
	var size := f.size
	for l in hair:
		var over := (b.Fq * b.G[l.from]).normalized() if l.from < Fig.OWN else (_by[l.from] as Link).q
		var a := b.Fp + b.Fq * (b.P[l.from] * size) if l.from < Fig.OWN else (_by[l.from] as Link).p
		a += over * l.off * size
		var up := (over * l.rest).normalized()
		var y := (up * Vector3.UP).normalized()
		_one(l, a, y, h, l.g, false)
		l.q = (Quaternion(y, _bend(l, a, y)) * up).normalized()
		l.p = a
		f.sk.set_bone_pose_rotation(l.bone, (over.inverse() * l.q).normalized())

## Its end drawn on its spring toward where it would hang.
func _one(l: Link, a: Vector3, y: Vector3, h: float, g: float, cape: bool) -> void:
	var d := (y * (1.0 - g if cape else 1.0) - Vector3(0, g, 0)).normalized()
	var x := a + d * l.long
	if not l.on or l.t.distance_squared_to(x) > (0.64 if cape else 0.36):
		l.on = true
		l.t = x
		l.v = Vector3.ZERO
	l.v = (l.v + (x - l.t) * l.k * h) * exp(-l.c * h)
	l.t += l.v * h
	l.t += (x - l.t) * (1.0 - exp(-(15.0 - 3.0 * l.i if cape else 14.0) * h))

## Where the cloth half way to the next chain, or its edge a hand beyond the last one, would lie in a limb, this chain goes out behind him as far as it takes.
func _hold_off(chain: Array, l: Link, behind: Vector3) -> void:
	var at: Array[Vector3] = []
	for other: Array in capes:
		if other != chain and (chain == capes[1] or other == capes[1]) and (other[l.i] as Link).on: at.append(l.t.lerp((other[l.i] as Link).t, 0.5))
	if chain != capes[1]: at.append(l.t + f.quaternion * Vector3(EDGE if chain == capes[0] else -EDGE, 0, 0) - behind * 0.025)
	for m in at:
		for up: float in [0.0, 0.5]:        # at its end, and half way up to the link above
			var p := m + Vector3(0, up * l.long, 0)
			for c: Array in _caps:
				if p.y < c[3] or p.y > c[4]: continue
				var e: Vector3 = c[5]
				var n: Vector3 = p - c[0] - e * clampf((p - c[0]).dot(e) * c[6], 0.0, 1.0)
				var far := n.dot(behind)          # only outward: how far behind the limb it is, and how far it should be there
				var side := (n - behind * far).length()
				if side < c[2]: l.t += behind * maxf(0.0, sqrt(c[2] * c[2] - side * side) - far) / (1.0 - up)

func _over_seat(l: Link) -> void:
	var to := l.t - seat[0]
	if to.y > 0.12 or absf(to.dot(seat[1])) > seat[1].length_squared() * 1.1: return
	var b := seat[2].normalized()
	var into := seat[2].length() + 0.03 - to.dot(b)
	if into <= 0.0: return
	l.t += b * into
	l.v -= b * minf(0.0, l.v.dot(b))

## No further round than it may bend, and as long as it is.
func _bend(l: Link, a: Vector3, y: Vector3) -> Vector3:
	var d := (l.t - a).normalized()
	var an := y.angle_to(d)
	if an > l.most: d = y.lerp(d, l.most / an).normalized()
	l.t = a + d * l.long
	return d

var _above := Quaternion()

## A limb as a round post, with what is asked of it again and again: the lowest and the highest it reaches, its way, one over its length squared.
func _post(a: Vector3, b: Vector3, thick: float) -> void:
	_caps.append([a, b, thick, minf(a.y, b.y) - thick, maxf(a.y, b.y) + thick, b - a, 1.0 / maxf(1e-6, a.distance_squared_to(b))])

func still_capes() -> void:
	for chain: Array in capes:
		for l: Link in chain:
			l.on = false
			f.sk.set_bone_pose_rotation(l.bone, l.rest)

## low: the ground's height at (x, z) when he lies, or none.
func swing_cape(dt: float, wet: bool, low := Callable()) -> void:
	if capes.is_empty() or dt <= 0.0: return
	var b := f.body
	var h := minf(dt, 1.0 / 30.0)
	var W := func(i: int) -> Vector3: return b.Fp + b.Fq * (b.P[i] * f.size)
	var mid: Vector3 = W.call(Body.SPINE2)
	_caps.clear()
	for s in [[Body.L_THIGH, Body.L_ARM], [Body.R_THIGH, Body.R_ARM]]:
		var hip: Vector3 = W.call(s[0])
		var kn: Vector3 = W.call(s[0] + 1)
		var sh: Vector3 = W.call(s[1])
		var el: Vector3 = W.call(s[1] + 1)
		_post(hip, sh.lerp(mid, 0.4), (0.19 if seat.size() else 0.17 if between else 0.145) + coat)
		_post(hip, kn, (0.17 if between else 0.125) + coat)
		_post(kn, W.call(s[0] + 2), 0.085)
		_post(sh, el, 0.085 + sleeve)
		_post(el, W.call(s[1] + 2), 0.07 + sleeve)
	if between:   # what he has under it goes from one leg to the other: a shirt, a robe
		var l := [W.call(Body.L_THIGH), W.call(Body.L_THIGH + 1), W.call(Body.R_THIGH), W.call(Body.R_THIGH + 1)]
		_post(l[1], l[3], 0.17)
		_post((l[0] as Vector3).lerp(l[1], 0.5), (l[2] as Vector3).lerp(l[3], 0.5), 0.17)
		var low_ := (l[0] as Vector3).lerp(l[2], 0.5)
		_post(low_, low_.lerp(mid, 0.6), 0.165)
	var behind := f.quaternion * Vector3(0, 0, -1)
	var along := (mid - _back) * weight if mid.distance_squared_to(_back) < 1.0 else Vector3.ZERO
	_back = mid
	for chain: Array in capes:
		var a := Vector3.ZERO
		_above = Quaternion()
		for l: Link in chain:
			if l.i == 0:
				a = b.Fp + b.Fq * ((b.P[l.from] + b.G[l.from] * l.off) * f.size)
				_above = (b.Fq * b.G[l.from]).normalized()
			else: a += _above * l.off
			var up := (_above * l.rest).normalized()
			var y := (up * Vector3.UP).normalized()
			l.t += along
			_one(l, a, y, h, 0.15 if wet else lerpf(l.g, 0.9, weight), true)
			if between: _hold_off(chain, l, behind)
			for c: Array in _caps:
				if l.t.y < c[3] or l.t.y > c[4]: continue
				var e: Vector3 = c[5]
				var on: Vector3 = c[0] + e * clampf((l.t - c[0]).dot(e) * c[6], 0.0, 1.0)
				var n := l.t - on
				var d := n.length()
				if d >= c[2]: continue
				n /= maxf(d, 0.001)   # out, and always rather behind him than before
				var w := n.dot(behind)
				if w < 0.5: n = (n + behind * (0.8 - w)).normalized()
				l.t = on + n * c[2]
				var into := l.v.dot(n)
				if into < 0.0: l.v -= n * into
			if seat.size(): _over_seat(l)
			if low.is_valid():
				var gy: float = low.call(l.t.x, l.t.z) + 0.03
				if l.t.y < gy:
					l.t.y = gy
					l.v.y = maxf(0.0, l.v.y)
			var d := _bend(l, a, y)
			var q := (Quaternion(y, d) * up).normalized()
			f.sk.set_bone_pose_rotation(l.bone, (_above.inverse() * q).normalized())
			_above = q

class_name Borne
extends RefCounted
## A dead beast on his shoulders. It is the same joints with weight it was when it fell (src/fall.gd): the back lies bent over his nape, belly to it, and gives a little with every
## step; the shanks are held in his fists, the forelegs' in one and the hind legs' in the other, or all in one when a torch burns in the other; neck, head, hooves and tail hang.
## He takes it by the shanks and swings it up before him and over his head onto his nape; laid on a table it goes the same way back. When he lets go of it, it falls from him.
##
##   Borne.take(b)              he has it from the ground (from now: at once, for one who had it when the game was saved)
##   Borne.grab(b, hero)        where his hands are while he bends for it, for hero.gd: {R, L}, as hero.reach
##   fall.on_him.hands()        and from then on
##   fall.on_him.let_go(at)     it falls from him; at: where to, or null
##   Borne.lay(b, board(t))     it goes from his shoulders onto a table, or slab(o) an altar; one that he does not carry lies there at once
##
## Ticked by the beast it is (foe.gd), after he has moved.

const STEP := Fall.STEP
## deep: how far its spine is from his nape; arch, sag: how much chest and haunches bend round him and down;
## aft: how much nearer one end of a table its middle lies, so that its head has room.
## fist: where his left hand is best, from between his shoulders to his left, up and forward; one: his right hand with all four.
const HOW := {
	"deer": {"deep": 0.27, "arch": 0.22, "sag": 0.34, "aft": 0.10, "fist": Vector3(0.30, -0.15, 0.20), "one": Vector3(-0.08, -0.16, 0.27)},
	"reindeer": {"deep": 0.30, "arch": 0.20, "sag": 0.30, "aft": 0.12, "fist": Vector3(0.30, -0.15, 0.20), "one": Vector3(-0.08, -0.16, 0.27)},
	"boar": {"deep": 0.24, "arch": 0.20, "sag": 0.26, "aft": 0.24, "fist": Vector3(0.29, -0.08, 0.15), "one": Vector3(-0.08, -0.12, 0.24)},
	"wolf": {"deep": 0.24, "arch": 0.34, "sag": 0.38, "aft": 0.10, "fist": Vector3(0.25, -0.16, 0.18), "one": Vector3(-0.08, -0.16, 0.25)}}
const NAPE := Vector3(0, 0.09, -0.07)
const RISE := 0.72                ## seconds from the ground to his shoulders
const ACROSS := 0.60              ## and from there to a table
const BEFORE := -0.45             ## the way round him, in radians: where it is before his breast (0 is straight before him, half a turn straight behind),
const NAPED := PI - 0.45          ## where it lies on his nape,
const CLEAR := 0.60               ## and how far from his nape its spine goes over his head
const FIRM := 0.88                ## how much of his going the back takes with it at once, and how much the rest: what is left it lags and swings by
const LOOSE := 0.66
const STIFF := 0.94               ## a dead neck gives slowly and does not swing like a clapper: what it keeps of its speed each step
const BRAND := {"p": Vector3(0.46, 1.16, 0.38), "y": Vector3(0.22, 1, 0.28), "k": 14.0, "e": Vector3(0.8, -0.6, -0.3), "bob": 0.3}
const LEGS := ["fL", "fR", "hL", "hR"]

var F: Fall
var how: Dictionary
var h: Hero
var u := 0.0                      ## 0 as it lay, 1 on him, or over the table
var side := 1.0                   ## 1: its head hangs at his left; -1: at his right, when it lay so
var table := {}
var _core := {}                   ## joints of the back: [whether of the chest, where it is from the chest's or the haunches' own joint (the beast's own directions)]
var _to_chest := Vector3.ZERO     ## from the middle of the back
var _to_hips := Vector3.ZERO
var _own_f := Quaternion.IDENTITY
var _own_h := Quaternion.IDENTITY
var _from := []                   ## the chest's and the haunches' frames where it began: [Transform3D, Transform3D]
var _goal := PackedVector3Array()
var _was: Transform3D             ## his shoulders a frame ago
var _speed := Vector3.ZERO
var _h := STEP
var _nods := []                   ## the head's joints
var _legs := {}                   ## each leg: {up, lo, ft: joints, long: Vector2, at: how far down the shank the fist is, in: "R", "L" or "", pin: where that is from his shoulders, w: how firmly}
var _fists := {}
var _torch := false
var _fresh := true

static func take(b: Foe, now := false) -> void:
	var L := Borne.new()
	L._begin(Fall.of(b.fig), Main.it.hero)
	if now:
		L.u = 1.0
		L.side = 1.0
		L._grip()

func _begin(fall: Fall, hero: Hero) -> void:
	F = fall
	h = hero
	how = HOW[F.kind]
	F.on_him = self
	F.on = {}
	F.asleep = false
	F.afloat = false
	F._drops = []
	var S := F.f.S
	var place := func(e: Array) -> Vector3:
		return (S.whole[S.at[e[3] if e.size() > 3 else e[0]]].origin + (e[4] if e.size() > 4 else Vector3.ZERO)) * F.size
	var at := {}
	for e: Array in F.W.P: at[e[0]] = place.call(e)
	for n: String in F.W.trunk: _core[F.J[n]] = [true, at[n] - at.chest]
	for n: String in F.W.hind: _core[F.J[n]] = [false, at[n] - at.hips]
	var mid: Vector3 = S.whole[S.at.body].origin * F.size
	_to_chest = at.chest - mid
	_to_hips = at.hips - mid
	_own_f = _turned(at.neck - at.chest, at.Bf - at.Kf).inverse()
	_own_h = _turned(at.hips - (at.hL_up + at.hR_up) * 0.5, at.Bh - at.Kh).inverse()
	_was = yoke()
	if (F.p[F.J.chest] - F.p[F.J.hips]).dot(_was.basis.x) < 0.0: side = -1.0
	_from = _frames()
	_goal.resize(F.p.size())
	_nods = [F.J.head, F.J.Nose, F.J.Top]
	for l: String in LEGS:
		var a: int = F.J[l + "_up"]
		var b: int = F.J[l + "_lo"]
		var c: int = F.J[l + "_ft"]
		_legs[l] = {"up": a, "lo": b, "ft": c, "long": Vector2(at[l + "_up"].distance_to(at[l + "_lo"]), at[l + "_lo"].distance_to(at[l + "_ft"])), "at": 0.6, "in": "", "pin": Vector3.ZERO, "w": 0.0}
		F.limp[S.at[l + "_ft"]] = [0.62, Vector3.DOWN, 0.2]
	for n: String in ["tail", "tail2"]:
		if S.at.has(n): F.limp[S.at[n]] = [0.55, Vector3.DOWN, 0.2]
	_grip()

static func _turned(z: Vector3, y: Vector3) -> Quaternion:
	z = z.normalized()
	y = (y - z * y.dot(z)).normalized()
	return Basis(y.cross(z), y, z).orthonormalized().get_rotation_quaternion()

## The boards of the table at a place (Fight's: {x, y, z, a}), as Fall wants it. The beast lies a little to the side of the block at its end.
static func board(t: Dictionary) -> Dictionary: return {"at": Vector3(t.x, t.y, t.z), "a": t.a, "half": Vector2(0.88, 0.38), "top": t.y + 0.90}

## And the slab before an altar's carved stone.
static func slab(o: Dictionary) -> Dictionary: return {"at": Vector3(o.x, o.y, o.z), "a": o.get("a", 0.0), "half": Vector2(0.76, 0.40), "top": o.y + 0.95}

## Laid on something: from his shoulders, or as one that lies there already.
static func lay(b: Foe, t: Dictionary) -> void:
	if b.fig.fall and b.fig.fall.on_him: b.fig.fall.on_him.over(t)
	else: on_table(b, t)

## His shoulders: between them, turned as he is and as they are, but upright.
func yoke() -> Transform3D:
	var l := h.fig.bone("LeftArm").origin
	var r := h.fig.bone("RightArm").origin
	var x := (l - r).normalized()
	var own := Basis(x, (Vector3.UP - x * x.y).normalized(), x.cross((Vector3.UP - x * x.y).normalized())).orthonormalized().get_rotation_quaternion()
	return Transform3D(Basis(Quaternion(Vector3.UP, h.yaw).slerp(own, 0.7)), (l + r) * 0.5)

## The chest's and the haunches' frames as they are now.
func _frames() -> Array:
	return [Transform3D(Basis(F._own_frame(true) * _own_f), F.p[F.J.chest]), Transform3D(Basis(F._own_frame(false) * _own_h), F.p[F.J.hips])]

## Bent over something: back: the way its back is, fore: the way its head is, down: the way it sags, mid: the middle of its back.
func _bent(mid: Vector3, back: Vector3, fore: Vector3, down: Vector3, arch: float, sag: float) -> Array:
	var B := Basis(back.cross(fore), back, fore)
	return [Transform3D(Basis(_turned(fore - back * arch + down * sag, back)), mid + B * _to_chest), Transform3D(Basis(_turned(fore + back * arch - down * sag, back)), mid + B * _to_hips)]

## Where the back is to be, so far round him: over his nape, when no other place is asked for.
func _goals(Y: Transform3D, round_him := NAPED, off := 0.0) -> Array:
	var back := Vector3(0, sin(round_him), cos(round_him))
	return _bent(Y * (NAPE + back * lerpf(how.deep, CLEAR, off)), Y.basis * back, Y.basis * Vector3(side, 0, 0), Y.basis * Vector3.DOWN, how.arch, how.sag)

## And over the table.
func _there_on() -> Array:
	var back: Vector3 = table.back
	return _bent((table.at as Vector3) * Vector3(1, 0, 1) + Vector3(0, table.top + 0.30, 0) + back * 0.05 - (table.fore as Vector3) * float(how.aft), back, table.fore, Vector3.DOWN, 0.10, 0.10)

## From one bent back to another: the whole turns as one, and the bend with it.
static func _between(a: Array, b: Array, k: float) -> Array:
	if k <= 0.0: return a
	if k >= 1.0: return b
	var a0: Quaternion = a[0].basis.get_rotation_quaternion()
	var a1: Quaternion = a[1].basis.get_rotation_quaternion()
	var b0: Quaternion = b[0].basis.get_rotation_quaternion()
	var b1: Quaternion = b[1].basis.get_rotation_quaternion()
	var am := a0.slerp(a1, 0.5)
	var bm := b0.slerp(b1, 0.5)
	var m := am.slerp(bm, k)
	var ami := am.inverse()
	var bmi := bm.inverse()
	var am0: Vector3 = (a[0].origin + a[1].origin) * 0.5
	var bm0: Vector3 = (b[0].origin + b[1].origin) * 0.5
	var half := ((ami * ((a[0].origin - a[1].origin) * 0.5)) as Vector3).lerp(bmi * ((b[0].origin - b[1].origin) * 0.5), k)
	var mid := am0.lerp(bm0, k)
	return [Transform3D(Basis(m * (ami * a0).slerp(bmi * b0, k)), mid + m * half), Transform3D(Basis(m * (ami * a1).slerp(bmi * b1, k)), mid - m * half)]

## How far round him it is now.
func _round() -> float:
	if table: return lerpf(NAPED, 0.0, smoothstep(0.0, 0.72, u))
	return lerpf(BEFORE, NAPED, smoothstep(0.18, 1.0, u))

# ---------------------------------------------------------------- one frame

func tick(dt: float) -> void:
	if dt <= 0.0: return
	var Y := yoke()
	if _fresh:
		_fresh = false
		_was = Y
		if u >= 1.0: _there(Y)
	u = minf(1.0, u + dt / (ACROSS if table else RISE))
	var k := smoothstep(0.0, 0.45, u)
	var moved := Y * _was.affine_inverse()
	var far := _was.origin.distance_to(Y.origin)
	_speed = (Y.origin - _was.origin) / dt if far < 1.2 else Vector3.ZERO
	# what he does it does with him, but for what it is late by
	var with := 0.0 if table else smoothstep(0.35, 0.9, u)
	for i in F.p.size():
		var m := 1.0 if far > 1.2 else (FIRM if _core.has(i) else LOOSE) * with
		F.p[i] = F.p[i].lerp(moved * F.p[i], m)
		F.o[i] = F.o[i].lerp(moved * F.o[i], m)
	_was = Y
	var to: Array
	if table: to = _between(_goals(Y, _round(), smoothstep(0.0, 0.22, u)), _there_on(), smoothstep(0.45, 0.95, u))
	elif u >= 1.0: to = _goals(Y)
	else: to = _between(_from, _goals(Y, _round(), 1.0 - smoothstep(0.74, 1.0, u)), k)
	for i: int in _core: _goal[i] = (to[0 if _core[i][0] else 1] as Transform3D) * (_core[i][1] as Vector3)
	F.bent = 1.0 if u >= 1.0 else maxf(F.bent, k)
	F.slack = smoothstep(0.6, 1.0, u) if table else minf(F.slack, 1.0 - k)
	_hold(dt, Y)
	var n := clampi(ceili(dt / STEP - 0.01), 1, 6)
	for i in n: _step(dt / n)
	_show(dt)
	if table and u >= 1.0: _lie_there()

func _show(dt: float) -> void:
	F.home.origin = F.p[F._low]
	F.f.global_transform = F.home
	for l: Array in F.limp.values(): l[2] = 1.0 - exp(-7.0 * dt)
	var layer: int = (h.fig.parts.values()[0] as MeshInstance3D).layers      # in the cave the torch throws no shadow of what is on him
	for m: MeshInstance3D in F.f.parts.values(): m.layers = layer
	F._pose()

func _step(s: float) -> void:
	var q := s / STEP
	var p := F.p
	var o := F.o
	var n := p.size()
	var late := s / _h
	_h = s
	var fall := Vector3(0, -11.5 * s * s, 0)
	var slow := pow(0.90, q)
	var slows := pow(0.984, q)
	var stiff := pow(STIFF, q)
	var pull := 1.0 - pow(1.0 - (0.30 if u < 1.0 else 0.10), q * q)
	for i in n:
		var a := p[i]
		if _core.has(i): p[i] = (a + (a - o[i]) * late * slow).lerp(_goal[i], pull)
		else: p[i] = a + (a - o[i]) * late * (stiff if i in _nods else slows) + fall
		o[i] = a
	F.right_way_out()
	if table and u > 0.4: F.legs_out()
	var ties := F.ta.size()
	var fars := F.fa.size()
	var loose := maxf(F.slack, 0.25)
	for k in 5:
		for m in ties:
			var more := 1.0
			if m >= F._soft:
				if m < F._soft + 5: more = F.slack      # what keeps the back straight on the ground
				else: more = loose
				if more <= 0.01: continue
			var i := F.ta[m]
			var j := F.tb[m]
			var d := p[j] - p[i]
			var l := d.length()
			if l < 1e-6: continue
			d *= (l - F.td[m]) / l * more
			p[i] += d * F.tu[m]
			p[j] -= d * F.tw[m]
		for m in fars:
			var i := F.fa[m]
			var j := F.fb[m]
			var d := p[j] - p[i]
			var l := d.length()
			if l >= F.fd[m] or l < 1e-6: continue
			d *= (l - F.fd[m]) / l
			p[i] += d * F.fu[m]
			p[j] -= d * F.fw[m]
		for l: Dictionary in _legs.values():
			if l.w <= 0.01: continue
			var a: float = l.at
			var d: Vector3 = (l.world - p[l.lo].lerp(p[l.ft], a)) * float(l.w) / ((1.0 - a) * (1.0 - a) + a * a)
			p[l.lo] += d * (1.0 - a)
			p[l.ft] += d * a
	var top: int = F.J.Top
	if not table and u > 0.6: _head_hangs(p)
	for i in n:
		if _core.has(i): continue
		if not table and u > 0.6: _beside_him(p, i)
		if table:
			F._off_the_edge(p, i, table.his)
			var y := F._board(p[i], i, o[i]) + F.r[i]
			if p[i].y < y:
				p[i].y = y
				o[i].y = y
			continue
		if p[i].y > h.p.y + 0.8: continue
		p[i].y = maxf(p[i].y, F._ground(p[i].x, p[i].z) + F.r[i] + (0.40 if i == top and F.kind in ["deer", "reindeer"] else 0.0))
	if not table and u > 0.6: _off_his_head(p)
	F.p = p
	F.o = o

## The nose hangs, and the crown is out from him: a head left to itself comes to rest upside down as often as not, the antlers between his legs.
func _head_hangs(p: PackedVector3Array) -> void:
	var out := _was.basis.x * side
	var head := p[F.J.head]
	var nose := p[F.J.Nose] - head
	var high := nose.y + 0.75 * nose.length()
	# what one of them gets the head gives, or it would be lifted by it
	var down := Vector3(0, -0.2 * maxf(0.0, high), 0)
	p[F.J.Nose] += down * 0.56
	var crown := p[F.J.Top] - head
	var far := crown.length()
	var go := (out * maxf(0.0, 0.8 * far - crown.dot(out)) + Vector3(0, maxf(0.0, -crown.y - 0.2 * far), 0)) * 0.2
	p[F.J.Top] += go * 0.67
	p[F.J.head] -= down * 0.44 + go * 0.33

## Neck, head and hooves hang beside him and not in him.
func _beside_him(p: PackedVector3Array, i: int) -> void:
	var q := _was.affine_inverse() * p[i]
	if q.y > -0.02 or q.y < -1.4: return
	var crown := 0.24 if i == F.J.Top else 0.0      # the antlers are wider than the joint between them
	var wide := (0.24 if q.y > -0.55 else 0.20) + F.r[i] + crown
	var deep := 0.14 + F.r[i] + crown
	var e := Vector2(q.x / wide, q.z / deep)
	var l := e.length()
	if l >= 1.0 or l < 0.01: return
	q.x /= l
	q.z /= l
	p[i] = _was * q

## No leg goes through his head or his throat.
func _off_his_head(p: PackedVector3Array) -> void:
	var c := h.fig.bone("Head") * Vector3(0, 0.08, 0.02)
	for l: Dictionary in _legs.values():
		for q: Array in [[l.up, l.lo], [l.lo, l.ft]]:
			var a := p[q[0]]
			var b := p[q[1]]
			var k := clampf((c - a).dot(b - a) / maxf(1e-6, (b - a).length_squared()), 0.0, 1.0)
			var d := a.lerp(b, k) - c
			var m := 0.17 - d.length()
			if m <= 0.0: continue
			d = d.normalized() * m
			if not _core.has(q[0]): p[q[0]] += d * (1.0 - k)
			p[q[1]] += d * k

# ---------------------------------------------------------------- his hands

## Which fist has which shanks, and how far down: so that the legs come to it with a little to spare. All as it is when he stands.
func _grip() -> void:
	_torch = h.in_hand.get("L") == "torch"
	var fore := "L" if side > 0.0 else "R"      # the hand on the side where its head hangs
	var at := _goals(Transform3D.IDENTITY)
	var root := {}
	for l: String in LEGS:
		var c: Array = _core[_legs[l].up]
		root[l] = (at[0 if c[0] else 1] as Transform3D) * (c[1] as Vector3)
	var reach := func(l: String, to: Vector3) -> float:      # how far down the shank a fist there has it; over 1: it does not come so far
		var long: Vector2 = _legs[l].long
		return ((root[l] as Vector3).distance_to(to) / 0.94 - long.x) / long.y
	# the place for a fist nearest where it is best, where all its shanks come to it
	var best := func(from: Vector3, legs: Array) -> Vector3:
		var found := from
		var least := 1e9
		for x in 7:
			for y in 7:
				for z in 5:
					var to := from + Vector3((x - 3) * 0.05, (y - 2) * 0.05, (z - 3) * 0.04)
					if to.z < 0.06: continue
					var bad := to.distance_to(from)
					for l: String in legs: bad += 6.0 * maxf(0.0, reach.call(l, to) - 0.92)
					if bad < least:
						least = bad
						found = to
		return found
	var own := {"L": how.fist, "R": (how.fist as Vector3) * Vector3(-1, 1, 1)}
	var hind := "R" if fore == "L" else "L"
	_fists = {}
	var all := false
	if _torch:      # one fist before his breast; a boar's legs are too short for it: there he has only the pair at his right
		var one: Vector3 = best.call(how.one, LEGS)
		all = LEGS.all(func(l: String) -> bool: return reach.call(l, one) < 1.12)
		_fists.R = one if all else best.call(own.R, ["hL", "hR"] if hind == "R" else ["fL", "fR"])
	else:
		_fists[fore] = best.call(own[fore], ["fL", "fR"])
		_fists[hind] = best.call(own[hind], ["hL", "hR"])
	for l: String in LEGS:
		var L: Dictionary = _legs[l]
		var hand := "R" if all else hind if l[0] == "h" else fore
		var a: float = reach.call(l, _fists.get(hand, Vector3.ZERO))
		L.in = hand if a < 1.12 and _fists.has(hand) else ""
		L.far = a
		L.want = clampf(a, 0.30, 0.97)

## The shanks go where his fists are.
func _hold(dt: float, Y: Transform3D) -> void:
	if (h.in_hand.get("L") == "torch") != _torch: _grip()
	var firm := (1.0 - smoothstep(0.55, 0.75, u)) if table else smoothstep(0.20, 0.45, u)
	for l: String in LEGS:
		var L: Dictionary = _legs[l]
		L.w = move_toward(L.w, firm if L.in != "" else 0.0, dt * 5.0)
		if L.in == "": continue
		var fist := h.fig.place(L.in).global_transform
		var to := Y.affine_inverse() * (fist * Vector3(0.022 if l[1] == "L" else -0.022, 0.03 if l[0] == "h" and _torch else 0.0, 0))
		if L.w < 0.02 or _fresh:
			L.pin = to
			L.at = L.want
		else:
			L.pin = (L.pin as Vector3).lerp(to, 1.0 - exp(-(60.0 if (L.pin as Vector3).distance_to(to) < 0.06 else 12.0) * dt))
			L.at = Hero.toward(L.at, L.want, 8.0, dt)
		L.world = Y * (L.pin as Vector3)

## His hands on the shanks of one that lies before him, the forelegs' and the hind legs', as far as he comes.
static func grab(b: Foe, h_: Hero) -> Dictionary:
	var at := Transform3D(Basis(Vector3.UP, h_.yaw), Vector3(h_.p.x, h_.drawn, h_.p.z)).affine_inverse()
	var o := {}
	var fore := at * b.fig.bone("fL_lo").origin.lerp(b.fig.bone("fR_lo").origin, 0.5)
	var hind := at * b.fig.bone("hL_lo").origin.lerp(b.fig.bone("hR_lo").origin, 0.5)
	for s: String in ["L", "R"]:
		var x := 1.0 if s == "L" else -1.0
		var to := fore if (fore.x > hind.x) == (s == "L") else hind
		o[s] = {"p": _within(to + Vector3(0, 0.05, 0), at * h_.fig.bone("LeftArm" if s == "L" else "RightArm").origin), "y": Vector3(x * 0.8, 0.1, 0.5), "k": 16.0, "e": Vector3(x * 0.6, -0.6, -0.4)}
	return o

static func _within(to: Vector3, arm: Vector3) -> Vector3:
	return to if to.distance_to(arm) < 0.60 else arm + (to - arm).normalized() * 0.60

## Where his hands are led, as he stands to it: on the shanks as it lies, up beside his head as it goes over it, then before his shoulders.
func hands() -> Dictionary:
	if table and u > 0.80: return {}
	var at := Transform3D(Basis(Vector3.UP, h.yaw), Vector3(h.p.x, h.drawn, h.p.z)).affine_inverse() * _was
	var over_ := 0.0 if u >= 1.0 else exp(-pow((_round() - 1.55) / 0.75, 2.0))
	var before := 0.0 if u >= 1.0 else 1.0 - smoothstep(0.0, 1.2, _round())
	var o := {}
	for s: String in _fists:
		var way := Vector3.ZERO
		var mid := Vector3.ZERO
		var n := 0
		for l: Dictionary in _legs.values():
			if l.in != s: continue
			way += (F.p[l.lo] - F.p[l.ft]).normalized()
			mid += F.p[l.lo].lerp(F.p[l.ft], l.at)
			n += 1
		if n == 0: continue
		var p: Vector3 = at * ((_fists[s] as Vector3) + Vector3(0.05 if s == "L" else -0.05, 0.42, -0.10) * over_ + Vector3(0, -0.04, 0.16) * before)
		if not table and u < 0.45: p = _within(at * (_was.affine_inverse() * (mid / n)), at.origin + Vector3(0.18 if s == "L" else -0.18, 0, 0)).lerp(p, smoothstep(0.05, 0.45, u))
		way = Basis(Vector3.UP, -h.yaw) * way.normalized()
		o[s] = {"p": p, "y": way if way.y > 0.0 else -way, "k": 18.0, "e": Vector3(0.75 if s == "L" else -0.75, -0.8, -0.1)}
	if _torch: o.L = BRAND
	return o

# ---------------------------------------------------------------- there at once, and away

## He had it already: it hangs as it comes to hang, from the first picture on.
func _there(Y: Transform3D) -> void:
	var to := _goals(Y)
	for i: int in _core:
		_goal[i] = (to[0 if _core[i][0] else 1] as Transform3D) * (_core[i][1] as Vector3)
		F.p[i] = _goal[i]
	for l: String in LEGS:
		var L: Dictionary = _legs[l]
		L.pin = _fists.get(L.in, Vector3.ZERO)
		L.at = L.want
		L.w = 1.0 if L.in != "" else 0.0
		L.world = Y * (L.pin as Vector3)
		var a := F.p[L.up]
		var b: Vector3 = L.world if L.in != "" else a + Y.basis * Vector3(0, -0.4, 0.3)      # from the shoulder of the beast straight there
		F.p[L.lo] = a + (b - a).normalized() * float(L.long.x)
		F.p[L.ft] = F.p[L.lo] + (b - a).normalized() * float(L.long.y)
	for n: Array in [["head", "neck", Vector3(0.10, -0.25, -0.03)], ["Nose", "head", Vector3(0.03, -0.24, 0)], ["Top", "head", Vector3(0.20, 0.05, 0)]]:      # hanging, the crown away from him
		F.p[F.J[n[0]]] = F.p[F.J[n[1]]] + Y.basis * ((n[2] as Vector3) * Vector3(side, 1, 1))
	F.o = F.p.duplicate()
	F.slack = 0.0
	F.bent = 1.0
	for i in 150: _step(STEP)
	F.o = F.p.duplicate()

## What Fall must forget of how it fell the first time.
func _free() -> void:
	F.on_him = null
	F.asleep = false
	F.t = 0.6              # past the time when the legs hold and the muscles
	F._acc = 0.0
	F._still = 0.0
	F._hit = 0.0
	F._prop = []
	F._wet = false
	F._near = []
	for m: MeshInstance3D in F.f.parts.values(): m.layers = 1

## It slides from his shoulders, back over them, and falls as it falls.
func let_go(at: Variant = null) -> void:
	var back := Vector3(-sin(h.yaw), 0, -cos(h.yaw))
	var go := _speed * 0.8 + back * 1.1 + Vector3(0, 0.5, 0)
	if at is Vector2:      # flung to a place: it is there when it comes down
		var from := F.p[F._low]
		go = Vector3(at.x - from.x, 0.6, at.y - from.z) / Vector3(0.52, 1, 0.52)
	var late := STEP / _h
	for i in F.p.size():
		F.o[i] = F.p[i] - (F.p[i] - F.o[i]) * late * 0.5 - (go + (Vector3(0, 0.9, 0) if not _core.has(i) and not at is Vector2 and F.p[i].y > h.p.y + 1.0 else Vector3.ZERO)) * STEP
	var y := F.p[F._front[0]].y - F.p[F._front[1]].y
	F._over = 1.0 if y >= 0.0 else -1.0
	_free()
	F._him = [h.p.x, h.p.z, h.p.y + 1.7]
	for q: Array in Things.near(F.p[F._low].x, F.p[F._low].z):
		if q[2] > 0.0 and q[3] > h.p.y + 0.3 and q[4] < h.p.y + 1.0 and not Things.movers.any(func(m: Array) -> bool: return is_same(m, q)): F._near.append(q)

## From his shoulders onto a table, its legs to the side he stands on.
func over(t: Dictionary) -> void:
	table = t
	var out := Vector3(sin(t.a), 0, cos(t.a))
	table.his = 1.0 if (h.p - (t.at as Vector3)).dot(out) >= 0.0 else -1.0
	table.back = out * -float(table.his)
	var long := Vector3(cos(t.a), 0, -sin(t.a))
	var way: Vector3 = (table.back as Vector3).cross(Vector3.DOWN) * side      # his left, when he stands to the table
	table.fore = long if long.dot(way) >= 0.0 else -long
	F.on = table
	_from = _frames()
	u = 0.0

func _lie_there() -> void:
	F.o = F.p.duplicate()
	var y := F.p[F._front[0]].y - F.p[F._front[1]].y
	F._over = 1.0 if y >= 0.0 else -1.0
	_free()

## What it lies on is gone from under one, or wanted for another: it falls to the ground at a place, and lies there at once when nobody is near to see it.
static func off(b: Foe, x: float, z: float) -> void:
	if b.fig == null or b.fig.fall == null or b.fig.fall.on.is_empty(): return
	var F := b.fig.fall
	if F.on_him: F.on_him._free()
	F.on = {}
	F.asleep = false
	F.t = 0.6
	F._still = 0.0
	F._hit = 0.0
	var go := Vector3(x, 0, z) - (F.p[F._top] + F.p[F._low]) * Vector3(0.5, 0, 0.5)
	for i in F.p.size():
		F.p[i] += go
		F.o[i] = F.p[i]
	b.p = Vector3(x, Land.height(x, z), z)
	if b.p.distance_to(Main.it.hero.p) > 25.0: F.settle()

## One that lay on a table when the game was saved.
static func on_table(b: Foe, t: Dictionary) -> void:
	take(b)
	var L := b.fig.fall.on_him
	L.over(t)
	var to := L._there_on()
	for i: int in L._core:
		L._goal[i] = (to[0 if L._core[i][0] else 1] as Transform3D) * (L._core[i][1] as Vector3)
		L.F.p[i] = L._goal[i]
	var out: Vector3 = -(L.table.back as Vector3)
	for l: Dictionary in L._legs.values():
		L.F.p[l.lo] = L.F.p[l.up] + out * float(l.long.x)
		L.F.p[l.ft] = L.F.p[l.lo] + out * float(l.long.y)
	var fore: Vector3 = L.table.fore
	L.F.p[L.F.J.head] = L.F.p[L.F.J.neck] + fore * 0.3
	L.F.p[L.F.J.Nose] = L.F.p[L.F.J.head] + fore * 0.2 + out * 0.1
	L.F.p[L.F.J.Top] = L.F.p[L.F.J.head] + fore * 0.1 - out * 0.2
	L.F.o = L.F.p.duplicate()
	L.F.bent = 1.0
	L._lie_there()
	L.F.settle()

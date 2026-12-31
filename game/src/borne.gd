class_name Borne
extends RefCounted
## A dead beast on his shoulders. It is the same joints with weight it was when it fell (src/fall.gd): the back lies bent over his nape, belly to it, and gives a little with every
## step; the shanks are held in his fists, the forelegs' in one and the hind legs' in the other, or all in one when a torch burns in the other; neck, head, hooves and tail hang.
## He takes it by the shanks and swings it up before him and over his head onto his nape; laid on a table it goes the same way back. When he lets go of it, it falls from him.
##
## All of it is reckoned from his shoulders (`_rim`), at even steps of its own, and drawn between two of them: so it hangs still when he stands still, however fast and unevenly the pictures
## come. (Until 2026-12-30 it was reckoned in the world, once a picture: the back was drawn to its place so much a picture and the joints held it back so much a step, and where the two met
## was another place in every picture. At an even 60 one saw nothing of it; at 190 uneven ones a hoof shook at a metre a second and more while he stood.)
## What it feels of his going is how his speed changes, smoothed, and a part of that: it sways, it is not shaken.
##
## One lies across his nape. Of two (Robin, 2026-12-30: "You can carry two of that animal on your shoulders") each lies over a shoulder of its own, head and forelegs down his back, the shanks of the
## hind legs in the fist before it (`place`); the first goes over there while he bends for the second, and one alone goes back across his nape as he walks off.
##
##   Borne.take(b)              he has it from the ground (from now: at once, for one who had it when the game was saved; to: "", "L" or "R", where on him)
##   fall.on_him.put(to)        from one of those places to another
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
## Over a shoulder. out, high, along: the middle of its spine from between his shoulders, to that side, up and forward; front, rear: how far its two ends bend down, in radians; fist: as above.
const OVER := {
	"deer": {"out": 0.30, "high": 0.31, "along": -0.02, "front": 0.95, "rear": 0.75, "fist": Vector3(0.20, -0.28, 0.28)},
	"reindeer": {"out": 0.32, "high": 0.33, "along": -0.02, "front": 0.90, "rear": 0.70, "fist": Vector3(0.20, -0.28, 0.28)},
	"boar": {"out": 0.32, "high": 0.28, "along": -0.02, "front": 0.80, "rear": 0.65, "fist": Vector3(0.22, -0.16, 0.24)},
	"wolf": {"out": 0.325, "high": 0.27, "along": -0.02, "front": 1.00, "rear": 0.80, "fist": Vector3(0.20, -0.22, 0.24)}}
const SHIFT := 0.50               ## seconds from one place on him to another,
const HUMP := 0.34                ## and how high it goes when his head is in the way
const NAPE := Vector3(0, 0.09, -0.07)
const RISE := 0.72                ## seconds from the ground to his shoulders
const ACROSS := 0.60              ## and from there to a table
const BEFORE := -0.45             ## the way round him, in radians: where it is before his breast (0 is straight before him, half a turn straight behind),
const NAPED := PI - 0.45          ## where it lies on his nape,
const CLEAR := 0.60               ## and how far from his nape its spine goes over his head
const FIRM := 0.10                ## how much the back feels of a change in his going, and how much what hangs on it
const LOOSE := 0.30
const SOON := 0.07                ## seconds over which it feels it
const STIFF := 0.94               ## a dead neck gives slowly and does not swing like a clapper: what it keeps of its speed each step,
const SLOW := 0.965               ## and a leg
## How much of the turning and leaning of his shoulders it takes with it: a man who stands shifts his weight, nine degrees to and fro, and with a beast as long as he is high across his nape
## that swept its legs about; he turns under it. Walking and running it goes along more.
const RESTS := 0.04
const GOES := 0.5
const FOLDS := 0.25               ## how near his fist comes to his own shoulder
const BRAND := {"p": Vector3(0.46, 1.16, 0.38), "y": Vector3(0.22, 1, 0.28), "k": 14.0, "e": Vector3(0.8, -0.6, -0.3), "bob": 0.3}
const BRAND_OUT := {"p": Vector3(0.60, 1.08, 0.30), "y": Vector3(0.42, 1, 0.20)}      ## and with a beast over that shoulder: farther out
const LEGS := ["fL", "fR", "hL", "hR"]

var F: Fall
var how: Dictionary
var h: Hero
var u := 0.0                      ## 0 as it lay, 1 on him, or over the table
var side := 1.0                   ## 1: its head hangs at his left; -1: at his right, when it lay so
var place := ""                   ## "": across his nape; "L", "R": over that shoulder
var v := 1.0                      ## 0 to 1: on its way there from where it lay on him before,
var _left := []                   ## its two frames as it left that, from his shoulders,
var _hump := 0.0                  ## and how high it goes over
var table := {}
var _core := {}                   ## joints of the back: [whether of the chest, where it is from the chest's or the haunches' own joint (the beast's own directions)]
var _to_chest := Vector3.ZERO     ## from the middle of the back
var _to_hips := Vector3.ZERO
var _own_f := Quaternion.IDENTITY
var _own_h := Quaternion.IDENTITY
var _from := []                   ## the chest's and the haunches' frames where it began: [Transform3D, Transform3D]
var _goal := PackedVector3Array()
var _was: Transform3D             ## his shoulders as it lies on them, in this picture
var _lean := Quaternion.IDENTITY  ## how they are turned and lean against him, smoothed,
var _share := RESTS               ## and how much of that it takes
var _speed := Vector3.ZERO
var _rim := Transform3D.IDENTITY  ## where its joints are reckoned from: his shoulders, or the world on the way to a table
var _p := PackedVector3Array()    ## the joints from there, now,
var _o := PackedVector3Array()    ## a step ago as their speed has it,
var _b := PackedVector3Array()    ## and as they were
var _world := PackedVector3Array()      ## (as Fall has them; a packed array is the same one wherever it is assigned)
var _late := 0.0                  ## what of the time is not reckoned yet
var _felt := Vector3.ZERO         ## his speed as it has felt it so far, in the world, and his turning
var _turn := Vector3.ZERO
var _felt_turn := Vector3.ZERO
var _head := Vector3.ZERO         ## where his head is, from there
var _seat := Vector3.ZERO         ## and his hips
var _shins := []                  ## and each of his legs: [hip, knee, foot]
var _nods := []                   ## the head's joints
var _legs := {}                   ## each leg: {up, lo, ft: joints, long: Vector2, at: how far down the shank the fist is, in: "R", "L" or "", pin: where that is from his shoulders, w: how firmly}
var _fists := {}
var _torch := false
var _fresh := true

static func take(b: Foe, now := false, to := "") -> void:
	var L := Borne.new()
	L.place = to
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
	_was = _calm(0.0)
	if (F.p[F.J.chest] - F.p[F.J.hips]).dot(_was.basis.x) < 0.0: side = -1.0
	_from = _frames()
	_goal.resize(F.p.size())
	_nods = [F.J.head, F.J.Nose, F.J.Top]
	for l: String in LEGS:
		var a: int = F.J[l + "_up"]
		var b: int = F.J[l + "_lo"]
		var c: int = F.J[l + "_ft"]
		_legs[l] = {"up": a, "lo": b, "ft": c, "long": Vector2(at[l + "_up"].distance_to(at[l + "_lo"]), at[l + "_lo"].distance_to(at[l + "_ft"])), "at": 0.6, "in": "", "pin": Vector3.ZERO, "w": 0.0}
		F.limp[S.at[l + "_ft"]] = [0.86, Vector3.DOWN, 0.2]
	for n: String in ["tail", "tail2"]:
		if S.at.has(n): F.limp[S.at[n]] = [0.55, Vector3.DOWN, 0.2]
	_grip()
	_from_here(_was)

## To another place on him.
func put(to: String) -> void:
	if to == place or table: return
	var was := place
	place = to
	if not _fresh and u >= 1.0:
		var back := _rim.affine_inverse()
		_left = _frames()
		for i in 2: _left[i] = back * (_left[i] as Transform3D)
		v = 0.0
	# the haunches come round before him, or go back there: his head is in their way unless they are on that side already
	_hump = HUMP if was != "" and to != "" or was == "" and (side > 0.0) == (to == "L") else 0.0
	if to == "": side = -1.0 if was == "L" else 1.0
	_grip()

## Which side of him a shoulder is: 1 his left.
func _hand() -> float: return 1.0 if place == "L" else -1.0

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

## His shoulders: between them, turned and leaning as they are.
func yoke() -> Transform3D:
	return Transform3D(Basis(_shoulders()), (h.fig.bone("LeftArm").origin + h.fig.bone("RightArm").origin) * 0.5)

func _shoulders() -> Quaternion:
	var x := (h.fig.bone("LeftArm").origin - h.fig.bone("RightArm").origin).normalized()
	var up := (Vector3.UP - x * x.y).normalized()
	return Basis(x, up, x.cross(up)).orthonormalized().get_rotation_quaternion()

## The same as it lies on them.
func _calm(dt: float) -> Transform3D:
	var Y := yoke()
	var upright := Quaternion(Vector3.UP, h.yaw)
	var lean := (upright.inverse() * _shoulders()).normalized()
	var goes := smoothstep(0.5, 3.0, Vector2(_speed.x, _speed.z).length())
	if dt <= 0.0:
		_lean = lean
		_share = RESTS
	else:
		_lean = _lean.slerp(lean, 1.0 - exp(-dt * lerpf(2.5, 14.0, goes)))
		_share = lerpf(_share, lerpf(RESTS, GOES, goes), 1.0 - exp(-dt * 3.0))
	return Transform3D(Basis((upright * Quaternion.IDENTITY.slerp(_lean, _share)).normalized()), Y.origin)

## Its joints reckoned from another place than before, or from the first one. What speed they had there is gone.
func _from_here(rim: Transform3D) -> void:
	_rim = rim
	var back := rim.affine_inverse()
	_world = F.p.duplicate()
	_p = F.p.duplicate()
	for i in F.p.size(): _p[i] = back * F.p[i]
	_o = _p.duplicate()
	_b = _p.duplicate()
	_late = 0.0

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

## Over the shoulder that is its own, head behind him: its middle on it, both ends bent down.
func _over_it(Y: Transform3D) -> Array:
	var o: Dictionary = OVER[F.kind]
	var back := Vector3(0.10 * _hand(), 1, 0).normalized()
	var B := Basis(back.cross(Vector3.FORWARD), back, Vector3.FORWARD)      # (forward in Godot's words: behind him)
	var mid := Vector3((o.out + maxf(0.0, _head.x * _hand())) * _hand(), o.high, o.along)      # and away from his head when that comes over to it
	var front := B * Basis(Vector3.RIGHT, o.front)
	var rear := B * Basis(Vector3.RIGHT, -float(o.rear))
	return [Y * Transform3D(front, mid + B * (Basis(Vector3.RIGHT, o.front * 0.5) * _to_chest)), Y * Transform3D(rear, mid + B * (Basis(Vector3.RIGHT, o.rear * -0.5) * _to_hips))]

## As it lies on him, on its way from one place there to another as well.
func _on_him(Y: Transform3D) -> Array:
	var to := _goals(Y) if place == "" else _over_it(Y)
	if v >= 1.0: return to
	var k := smoothstep(0.0, 1.0, v)
	to = _between([Y * (_left[0] as Transform3D), Y * (_left[1] as Transform3D)], to, k)
	return _raised(to, _hump * sin(PI * k))

static func _raised(to: Array, by: float) -> Array:
	return to.map(func(T: Transform3D) -> Transform3D: return Transform3D(T.basis, T.origin + Vector3(0, by, 0)))

## From the ground: up before him and over his head, onto his nape or down over the shoulder.
func _going_up(Y: Transform3D) -> Array:
	if place == "": return _goals(Y, _round(), 1.0 - smoothstep(0.74, 1.0, u))
	return _between(_goals(Y, _round(), 1.0), _over_it(Y), smoothstep(0.55, 1.0, u))

## And onto a table: back over his head, or off the shoulder.
func _going_down(Y: Transform3D) -> Array:
	if place != "":
		var k := smoothstep(0.0, 0.95, u)
		return _raised(_between(_on_him(Y), _there_on(), k), 0.16 * sin(PI * k))
	var a := _goals(Y, _round(), smoothstep(0.0, 0.22, u))
	if v < 1.0: a = _between(_on_him(Y), a, smoothstep(0.0, 0.3, u))
	return _between(a, _there_on(), smoothstep(0.45, 0.95, u))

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
	if table: return lerpf(NAPED if place == "" else PI / 2.0, 0.0, smoothstep(0.0, 0.72, u))
	return lerpf(BEFORE, NAPED, smoothstep(0.18, 1.0, u)) if place == "" else lerpf(BEFORE, PI / 2.0, smoothstep(0.18, 0.70, u))

# ---------------------------------------------------------------- one frame

func tick(dt: float) -> void:
	if dt <= 0.0: return
	var Y := _calm(0.0 if _fresh else dt)
	if _fresh:
		_fresh = false
		_was = Y
		if u >= 1.0: _there(Y)
		_from_here(Y)
	u = minf(1.0, u + dt / (ACROSS if table else RISE))
	v = minf(1.0, v + dt / SHIFT)
	var k := smoothstep(0.0, 0.45, u)
	var far := _was.origin.distance_to(Y.origin)
	_speed = (Y.origin - _was.origin) / dt if far < 1.2 else Vector3.ZERO
	_turn = (Fall._vec(Y.basis.get_rotation_quaternion() * _was.basis.get_rotation_quaternion().inverse()) / dt).limit_length(12.0) if far < 1.2 else Vector3.ZERO
	if table:
		if _rim != Transform3D.IDENTITY: _from_here(Transform3D.IDENTITY)
	else:
		# while he takes it up it goes more and more where he goes, and is his altogether when it is on him
		var with := smoothstep(0.35, 0.9, u) if far < 1.2 else 1.0
		if with < 1.0:
			var still := Y.affine_inverse() * _rim
			for i in _p.size():
				_p[i] = (still * _p[i]).lerp(_p[i], with)
				_o[i] = (still * _o[i]).lerp(_o[i], with)
				_b[i] = (still * _b[i]).lerp(_b[i], with)
		for l: Array in F.limp.values(): l[1] = Y.basis * (_rim.basis.inverse() * (l[1] as Vector3))
		_rim = Y
	_was = Y
	var to: Array
	if table: to = _going_down(Y)
	elif u >= 1.0: to = _on_him(Transform3D.IDENTITY)
	else:
		to = _between(_from, _going_up(Y), k)
		for i in 2: to[i] = Y.affine_inverse() * (to[i] as Transform3D)
	for i: int in _core: _goal[i] = (to[0 if _core[i][0] else 1] as Transform3D) * (_core[i][1] as Vector3)
	F.bent = 1.0 if u >= 1.0 else maxf(F.bent, k)
	F.slack = smoothstep(0.6, 1.0, u) if table else minf(F.slack, 1.0 - k)
	_hold(dt, Y)
	_head = _head.lerp(Y.affine_inverse() * (h.fig.bone("Head") * Vector3(0, 0.08, 0.02)), 1.0 - exp(-dt * (6.0 if place == "" else 14.0)) if _head != Vector3.ZERO else 1.0)
	_seat = Y.affine_inverse() * h.fig.bone("Hips").origin
	if place != "":
		var here := Y.affine_inverse()
		_shins = ["Left", "Right"].map(func(s: String) -> Array: return ["UpLeg", "Leg", "Foot"].map(func(n: String) -> Vector3: return here * h.fig.bone(s + n).origin))
	_late = minf(_late + dt, 8.0 * STEP)
	while _late >= STEP:
		_late -= STEP
		_step()
	_show(dt)
	if table and u >= 1.0: _lie_there()

func _show(dt: float) -> void:
	var part := _late / STEP
	for i in _p.size(): _world[i] = _rim * _b[i].lerp(_p[i], part)
	F.p = _world
	F.o = F.p.duplicate()
	F.home.origin = F.p[F._low]
	F.f.global_transform = F.home
	for l: Array in F.limp.values(): l[2] = 1.0 - exp(-7.0 * dt)
	var layer: int = (h.fig.parts.values()[0] as MeshInstance3D).layers      # in the cave the torch throws no shadow of what is on him
	for m: MeshInstance3D in F.f.parts.values(): m.layers = layer
	F._pose()

func _step() -> void:
	var p := _p
	var o := _o
	var n := p.size()
	_b = p.duplicate()
	var back := _rim.basis.inverse()
	var fall := back * Vector3(0, -11.5 * STEP * STEP, 0)
	var pull := 0.30 if u < 1.0 or v < 1.0 else 0.10
	# how his speed and his turning changed, as it feels it
	var soon := 1.0 - exp(-STEP / SOON)
	var push := Vector3.ZERO
	var spin := Vector3.ZERO
	if not table:
		var dv := ((_speed - _felt) * soon).limit_length(9.0 * STEP)
		var dw := ((_turn - _felt_turn) * soon).limit_length(30.0 * STEP)
		_felt += dv
		_felt_turn += dw
		push = back * dv * -STEP
		spin = back * dw * -STEP
	for i in n:
		var a := p[i]
		var by := push + spin.cross(a)
		if _core.has(i): p[i] = (a + (a - o[i]) * 0.90 + by * FIRM).lerp(_goal[i], pull)
		else: p[i] = a + (a - o[i]) * (STIFF if i in _nods else SLOW) + fall + by * LOOSE
		o[i] = a
	if place != "" and not table:      # the hocks of the legs he holds out before him: else they lay as well this way as that, and crept from one to the other
		for l: Dictionary in _legs.values(): if l.in != "": p[l.lo] += Vector3(0, 0, 11.5 * STEP * STEP)
	F.p = p
	F.o = o
	F.right_way_out()
	if table and u > 0.4: F.legs_out()
	F.p = _world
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
			var d: Vector3 = (l.fist - p[l.lo].lerp(p[l.ft], a)) * float(l.w) / ((1.0 - a) * (1.0 - a) + a * a)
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
		var at := _rim * p[i]
		if at.y > h.p.y + 0.8: continue
		var least := F._ground(at.x, at.z) + F.r[i] + (0.40 if i == top and F.kind in ["deer", "reindeer"] else 0.0)
		if at.y < least: p[i] = _rim.affine_inverse() * Vector3(at.x, least, at.z)
	if not table and u > 0.6:
		_off_his_head(p)
		if place != "": _off_his_legs(p)
	_p = p
	_o = o

## The nose hangs, and the crown is out from him: a head left to itself comes to rest upside down as often as not, the antlers between his legs.
func _head_hangs(p: PackedVector3Array) -> void:
	var out := Vector3(side, 0, 0) if place == "" else Vector3(0.6 * _hand(), 0, -0.8)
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
	var crown := 0.24 if i == F.J.Top else 0.0      # the antlers are wider than the joint between them
	if place != "":      # and each on its own side: there is another
		var least := lerpf(0.05, 0.22, smoothstep(-0.15, -0.42, p[i].y)) + F.r[i] + crown * 0.8 + (0.03 if F.kind == "wolf" else 0.0)      # farther down his thighs come up between them; paws are broader than hooves
		if p[i].x * _hand() < least: p[i].x = least * _hand()
	var q := p[i]
	if q.y > -0.02 or q.y < -1.4: return
	var wide := (0.24 if q.y > -0.55 else 0.20) + F.r[i] + crown
	var deep := 0.14 + F.r[i] + crown + (0.10 if place != "" and q.z < 0.0 else 0.0)      # (the shield hangs there)
	var mid := _seat.z * clampf(q.y / _seat.y, 0.0, 1.2) if place != "" and _seat.y < -0.1 else 0.0      # (he leans: his hips are behind his shoulders)
	var e := Vector2(q.x / wide, (q.z - mid) / deep)
	var l := e.length()
	if l >= 1.0 or l < 0.01: return
	q.x /= l
	q.z = mid + (q.z - mid) / l
	p[i] = q

## No leg goes through his head or his throat.
func _off_his_head(p: PackedVector3Array) -> void:
	for l: Dictionary in _legs.values():
		for q: Array in [[l.up, l.lo], [l.lo, l.ft]]:
			var a := p[q[0]]
			var b := p[q[1]]
			var k := clampf((_head - a).dot(b - a) / maxf(1e-6, (b - a).length_squared()), 0.0, 1.0)
			var d := a.lerp(b, k) - _head
			var m := 0.17 - d.length()
			if m <= 0.0: continue
			d = d.normalized() * m
			if not _core.has(q[0]): p[q[0]] += d * (1.0 - k)
			p[q[1]] += d * k

## His thighs and shins go clear of what hangs beside them as he runs and turns: they push it out to its own side.
func _off_his_legs(p: PackedVector3Array) -> void:
	var down := _rim.basis.inverse() * Vector3.DOWN
	for q: Array in F._hoofs:
		var most := 0.0
		for k: float in [0.0, 0.5, 1.0]:      # the leg below its last joint too, which hangs straight down
			var at := p[q[0]] + down * float(q[3]) * k
			for leg: Array in _shins:
				for m in 2:
					var a: Vector3 = leg[m]
					var way: Vector3 = leg[m + 1] - a
					var d := at - a - way * clampf((at - a).dot(way) / way.length_squared(), 0.0, 1.0)
					var r := (0.085 if m == 0 else 0.065) + F.r[q[0]]
					var beside := d.x * _hand()
					var rest := r * r - d.y * d.y - d.z * d.z
					if rest > 0.0: most = maxf(most, sqrt(rest) - beside)
		if most > 0.0 and most < 0.4: p[q[0]].x += most * _hand() * 0.12

# ---------------------------------------------------------------- his hands

## Which fist has which shanks, and how far down: so that the legs come to it with a little to spare. All as it is when he stands.
func _grip() -> void:
	_torch = h.in_hand.get("L") == "torch"
	var fore := "L" if side > 0.0 else "R"      # the hand on the side where its head hangs
	var at := _goals(Transform3D.IDENTITY) if place == "" else _over_it(Transform3D.IDENTITY)
	var root := {}
	for l: String in LEGS:
		var c: Array = _core[_legs[l].up]
		root[l] = (at[0 if c[0] else 1] as Transform3D) * (c[1] as Vector3)
	var reach := func(l: String, to: Vector3) -> float:      # how far down the shank a fist there has it; over 1: it does not come so far
		var long: Vector2 = _legs[l].long
		return ((root[l] as Vector3).distance_to(to) / 0.94 - long.x) / long.y
	# the place for a fist nearest where it is best, where all its shanks come to it, and the arm does not have to fold further than an arm folds: asked for that a fist jumped about
	var wide := h.fig.bone("LeftArm").origin.distance_to(h.fig.bone("RightArm").origin) * 0.5
	var best := func(from: Vector3, legs: Array) -> Vector3:
		var found := from
		var least := 1e9
		for x in 7:
			for y in 7:
				for z in 5:
					var to := from + Vector3((x - 3) * 0.05, (y - 2) * 0.05, (z - 3) * 0.04)
					if to.z < 0.06: continue
					var bad := to.distance_to(from) + 5.0 * maxf(0.0, FOLDS - to.distance_to(Vector3(wide * signf(from.x), 0, 0)))
					for l: String in legs:
						var far: float = reach.call(l, to)
						bad += 6.0 * maxf(0.0, far - 0.92)
						if place != "": bad += 1.5 * maxf(0.0, 0.45 - far)      # nor so near its thigh that the leg has to fold up in his fist: it never came to rest
					if bad < least:
						least = bad
						found = to
		return found
	var own := {"L": how.fist, "R": (how.fist as Vector3) * Vector3(-1, 1, 1)}
	var hind := "R" if fore == "L" else "L"
	_fists = {}
	var all := false
	if place != "":      # only the hind legs, in the fist on that side; when that has the torch the other takes them, if they come so far
		fore = ""
		hind = "R" if _torch else place
		var from: Vector3 = (OVER[F.kind].fist as Vector3) * Vector3(1 if hind == "L" else -1, 1, 1)
		_fists[hind] = best.call(from, ["hL", "hR"]) if hind == place else from
	elif _torch:      # one fist before his breast; a boar's legs are too short for it: there he has only the pair at his right
		var one: Vector3 = best.call(how.one, LEGS)
		all = LEGS.all(func(l: String) -> bool: return reach.call(l, one) < 1.12)
		_fists.R = one if all else best.call(own.R, ["hL", "hR"] if hind == "R" else ["fL", "fR"])
	else:
		_fists[fore] = best.call(own[fore], ["fL", "fR"])
		_fists[hind] = best.call(own[hind], ["hL", "hR"])
	for l: String in LEGS:
		var L: Dictionary = _legs[l]
		var hand := "R" if all else hind if l[0] == "h" else fore
		var a: float = reach.call(l, _fists.get(hand, Vector3.ZERO)) if hand != "" else 9.0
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
			var off := (L.pin as Vector3).distance_to(to)
			# on his shoulders they lie where his fist is on the whole: it is a picture late, goes a little to and fro as he runs and as he breathes, and a leg that went with every bit of it jerked.
			# Standing a shank has a finger's breadth of room in it
			var firm_ := 60.0 if off < 0.06 else 12.0
			if u >= 1.0: firm_ = lerpf(0.5 if Vector2(_speed.x, _speed.z).length() < 0.4 else 8.0, 8.0, smoothstep(0.015, 0.045, off))
			L.pin = (L.pin as Vector3).lerp(to, 1.0 - exp(-firm_ * dt))
			L.at = Hero.toward(L.at, L.want, 8.0, dt)
		L.fist = Y * (L.pin as Vector3) if table else L.pin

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
	if place != "": over_ *= 0.6 * (smoothstep(0.0, 0.3, u) if table else 1.0 - smoothstep(0.6, 1.0, u))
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
		o[s] = {"p": p, "y": way if way.y > 0.0 else -way, "k": lerpf(18.0, 160.0, smoothstep(0.75, 1.0, u)) if not table else 18.0, "e": Vector3(0.75 if s == "L" else -0.75, -0.8, -0.1)}
	if _torch: o.L = Stance.BRAND_L_LOW if h.stoops else BRAND.merged(BRAND_OUT, true) if place == "L" else BRAND      # low before him under a low roof, or the flame is in the rock
	return o

# ---------------------------------------------------------------- there at once, and away

## He had it already: it hangs as it comes to hang, from the first picture on.
func _there(Y: Transform3D) -> void:
	var to := _on_him(Transform3D.IDENTITY)
	_from_here(Y)
	_head = Y.affine_inverse() * (h.fig.bone("Head") * Vector3(0, 0.08, 0.02))
	for i: int in _core:
		_goal[i] = (to[0 if _core[i][0] else 1] as Transform3D) * (_core[i][1] as Vector3)
		_p[i] = _goal[i]
	for l: String in LEGS:
		var L: Dictionary = _legs[l]
		L.pin = _fists.get(L.in, Vector3.ZERO)
		L.at = L.want
		L.w = 1.0 if L.in != "" else 0.0
		L.fist = L.pin
		var a := _p[L.up]
		var b: Vector3 = L.pin if L.in != "" else a + Vector3(0, -0.4, 0.3 if place == "" or l[0] == "h" else -0.1)      # from the shoulder of the beast straight there
		_p[L.lo] = a + (b - a).normalized() * float(L.long.x)
		_p[L.ft] = _p[L.lo] + (b - a).normalized() * float(L.long.y)
	var hangs := [["head", "neck", Vector3(0.10, -0.25, -0.03)], ["Nose", "head", Vector3(0.03, -0.24, 0)], ["Top", "head", Vector3(0.20, 0.05, 0)]]      # the crown away from him
	if place != "": hangs = [["head", "neck", Vector3(0.02, -0.25, -0.08)], ["Nose", "head", Vector3(0, -0.24, -0.03)], ["Top", "head", Vector3(0.12, 0.05, -0.16)]]
	for n: Array in hangs: _p[F.J[n[0]]] = _p[F.J[n[1]]] + (n[2] as Vector3) * Vector3(side if place == "" else _hand(), 1, 1)
	_o = _p.duplicate()
	F.slack = 0.0
	F.bent = 1.0
	for i in 240: _step()
	for i in _p.size(): _world[i] = _rim * _p[i]
	F.p = _world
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
	F._where(F.p[F._low])
	F.loosened()
	for m: MeshInstance3D in F.f.parts.values(): m.layers = 1

## It slides from his shoulders, back over them, and falls as it falls.
func let_go(at: Variant = null) -> void:
	var back := Vector3(-sin(h.yaw), 0, -cos(h.yaw))
	var go := _speed * 0.8 + back * 1.1 + Vector3(0, 0.5, 0)
	if place != "": go = _speed * 0.8 + back * 0.6 + Vector3(cos(h.yaw), 0, -sin(h.yaw)) * _hand() * 1.1 + Vector3(0, 0.4, 0)      # off that shoulder
	if at is Vector2:      # flung to a place: it is there when it comes down
		var from := F.p[F._low]
		go = Vector3(at.x - from.x, 0.6, at.y - from.z) / Vector3(0.52, 1, 0.52)
	for i in F.p.size():
		F.o[i] = F.p[i] - (go + (Vector3(0, 0.9, 0) if not _core.has(i) and not at is Vector2 and F.p[i].y > h.p.y + 1.0 else Vector3.ZERO)) * STEP
	var y := F.p[F._front[0]].y - F.p[F._front[1]].y
	F._over = 1.0 if y >= 0.0 else -1.0
	_free()
	F._him = [h.p.x, h.p.z, h.p.y + 1.7]
	for q: Array in Things.near(F.p[F._low].x, F.p[F._low].z):
		if q[2] > 0.0 and q[3] > h.p.y + 0.3 and q[4] < h.p.y + 1.0 and not Things.movers.any(func(m: Array) -> bool: return is_same(m, q)): F._near.append(q)

## From his shoulders onto a table, its legs to the side he stands on.
func over(t: Dictionary) -> void:
	table = t
	if place != "": side = _hand()      # its head goes out to that side, not through his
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
	for i: int in F.limp: F.limp[i].resize(3)
	F.asleep = false
	F.t = 0.6
	F._still = 0.0
	F._hit = 0.0
	var go := Vector3(x, 0, z) - (F.p[F._top] + F.p[F._low]) * Vector3(0.5, 0, 0.5)
	for i in F.p.size():
		F.p[i] += go
		F.o[i] = F.p[i]
	F.loosened()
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

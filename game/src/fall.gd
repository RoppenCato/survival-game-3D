class_name Fall
extends RefCounted
## How they fall. From the moment of the death blow the body is a set of joints with weight, held together by its bones: it goes on the way it ran and the way the blow threw it,
## the legs give, it meets the ground where the ground is, rolls, and comes to rest however it comes to rest, so no two fall alike. For the first half second the muscles still hold
## a little toward the movement of dying, and then let go. What a man held falls out of his hands.
## A beast's trunk is one body with weight that rolls on its own oval, and its legs, neck and head hang on it by joints that turn as theirs do (`_beast_step`); a man is joints on strings.
##
## Made by `fig.die(from, force, going)`; whoever owns the figure calls `fig.fall.tick(dt)` once a frame until `asleep`, and `fig.fall.end()` before the body is carried off.
## The figure stands loose from its owner meanwhile (top_level); `place()` is where it lies.
## Taken up it goes on being the same joints (`on_him`, src/borne.gd), and so it does on a table (`on`): it is never a board.

const STEP := 1.0 / 120.0
const ROUNDS := 7                 ## how often in a step the bones pull the joints together
const ROLL := {"wolf": 15.0, "deer": 14.0, "reindeer": 14.0, "boar": 16.0, "bear": 12.0}   ## how hard a beast goes over onto its side
const FAR := 60.0

## What the joints of a beast do, in degrees against the chest or the haunches; forward is over 0. A leg goes in a plane of its own, as theirs do: up: the upper bone, fore and aft;
## knee: the elbow of a foreleg, which folds forward, the stifle of a hind leg, which folds back; out: the whole leg away from the body, or in under it.
## foot: wrist and hock, from how they are as it stands: the wrist folds back.
const LIMBS := {"f": {"up": Vector2(-88, 62), "knee": Vector2(8, 136), "out": Vector2(-30, 30), "foot": Vector2(-120, 12)},
	"h": {"up": Vector2(-44, 98), "knee": Vector2(-138, -16), "out": Vector2(-26, 30), "foot": Vector2(-37, 44)}}
const BACK := [Vector2(-7, 18), Vector2(-9, 9), Vector2(-8, 8)]      ## chest against haunches: bent toward the belly, to its side, twisted
const NECK := [Vector2(-66, 30), Vector2(-36, 36)]                   ## the neck from where it is as it stands: down and up, to its side
const HEAD := [Vector2(-34, 56), Vector2(-24, 24), Vector2(-26, 26)] ## the head against the chest: nodding, turned, rolled
const DRAG := 0.09                ## a dead joint is slow: so much of its turning it loses each step,
const EASE := 0.020               ## so much of the way it goes to where the sinews have it at rest,
const QUICK := 3.2                ## and no joint turns faster than this, in degrees a step
const GRIP := 0.55                ## how a hide drags over the ground
## How they come to lie, against how they stand: [forelegs' upper bone, elbow, wrist, hind legs' upper bone, stifle, hock]. Each that falls is somewhere between two of these.
const LIES := [[6, 4, -6, -4, 4, -4], [24, -10, 4, -24, 30, -16], [-20, 22, -22, 20, -14, 6], [4, 42, -38, 16, -26, 12], [18, 10, -12, 6, -8, 0]]
const RAD := PI / 180.0

## joints: [name, how thick there, weight, the bone when it has another name, a point off it (in the body's own directions)]
static var HOW := {"man": _man(), "wolf": _beast(0.10, 0.20, 1.2, [0.21, 0.26, 0.13, 0.34], 0.14), "deer": _beast(0.075, 0.2, 1.05, [0.23, 0.33, 0.15, 0.24], 0.52), "reindeer": _beast(0.088, 0.2, 1.05, [0.235, 0.38, 0.17, 0.34], 0.42),
	"boar": _beast(0.048, 0.3, 0.9, [0.25, 0.28, 0.20, 0.27], 0.14), "bear": _beast(0.055, 0.38, 1.5, [0.36, 0.32, 0.25, 0.28], 0.18)}

static func _man() -> Dictionary:
	return {"trunk": ["Spine2", "LeftArm", "RightArm", "Neck"], "hind": ["Hips", "LeftUpLeg", "RightUpLeg"],
		"P": [["Hips", 0.105, 3.0], ["Spine2", 0.115, 3.0], ["Neck", 0.07, 1.2], ["LeftArm", 0.075, 1.2], ["RightArm", 0.075, 1.2], ["LeftUpLeg", 0.085, 1.6], ["RightUpLeg", 0.085, 1.6],
			["LeftForeArm", 0.045, 0.7], ["RightForeArm", 0.045, 0.7], ["LeftHand", 0.04, 0.5], ["RightHand", 0.04, 0.5], ["LeftLeg", 0.06, 1.0], ["RightLeg", 0.06, 1.0],
			["LeftFoot", 0.05, 0.8], ["RightFoot", 0.05, 0.8], ["Crown", 0.095, 1.2, "Head"]],
		"bone": [["LeftArm", "LeftForeArm"], ["LeftForeArm", "LeftHand"], ["RightArm", "RightForeArm"], ["RightForeArm", "RightHand"], ["LeftUpLeg", "LeftLeg"], ["LeftLeg", "LeftFoot"],
			["RightUpLeg", "RightLeg"], ["RightLeg", "RightFoot"], ["Neck", "Crown"]],
		"soft": [["Hips", "Neck", 0.5], ["LeftUpLeg", "LeftArm", 0.10], ["RightUpLeg", "RightArm", 0.10], ["LeftUpLeg", "RightArm", 0.06], ["RightUpLeg", "LeftArm", 0.06],
			["Crown", "LeftArm", 0.10], ["Crown", "RightArm", 0.10], ["Crown", "Spine2", 0.12]],
		# no nearer than this part of the full reach
		"least": [["LeftArm", "LeftForeArm", "LeftHand", 0.42], ["RightArm", "RightForeArm", "RightHand", 0.42], ["LeftUpLeg", "LeftLeg", "LeftFoot", 0.42], ["RightUpLeg", "RightLeg", "RightFoot", 0.42]],
		"apart": [["LeftLeg", "RightLeg", 0.15], ["LeftFoot", "RightFoot", 0.15], ["LeftHand", "Spine2", 0.22], ["RightHand", "Spine2", 0.22], ["LeftHand", "Hips", 0.20], ["RightHand", "Hips", 0.20],
			["LeftForeArm", "Spine2", 0.24], ["RightForeArm", "Spine2", 0.24], ["LeftLeg", "Spine2", 0.42], ["RightLeg", "Spine2", 0.42], ["Crown", "Spine2", 0.24]],
		"legs": [["LeftUpLeg", "LeftFoot"], ["RightUpLeg", "RightFoot"]], "knees": [["LeftUpLeg", "LeftLeg", "LeftFoot"], ["RightUpLeg", "RightLeg", "RightFoot"]],
		# each bone turned from where its two joints were to where they are: [bone, from joint, to joint, the bone it goes with]
		"turn": [["LeftArm", "LeftArm", "LeftForeArm", "Spine2"], ["LeftForeArm", "LeftForeArm", "LeftHand", "LeftArm"], ["RightArm", "RightArm", "RightForeArm", "Spine2"],
			["RightForeArm", "RightForeArm", "RightHand", "RightArm"], ["LeftUpLeg", "LeftUpLeg", "LeftLeg", "Hips"], ["LeftLeg", "LeftLeg", "LeftFoot", "LeftUpLeg"],
			["RightUpLeg", "RightUpLeg", "RightLeg", "Hips"], ["RightLeg", "RightLeg", "RightFoot", "RightUpLeg"], ["Head", "Neck", "Crown", "Spine2"]]}

## thick: how far the hide is from the shoulder's and the haunch's joints; deep: the back above and the belly under the chest and the hips (measured on the models): deeper than it is wide,
## so that it comes to lie on its side. top: how far over the head its crown is (a deer's antlers), so that the head too lies on its side.
static func _beast(thick: float, wide: float, k: float, deep: Array, top: float) -> Dictionary:
	var o := {"trunk": ["chest", "fL_up", "fR_up", "neck", "Bf", "Kf"], "hind": ["hips", "hL_up", "hR_up", "Bh", "Kh"], "knees": [], "body": "body",
		"P": [["hips", 0.05, 3.0], ["chest", 0.05, 3.0], ["neck", thick * 0.9, 1.4], ["Bf", 0.03, 1.0, "chest", Vector3(0, deep[0], 0)], ["Kf", 0.03, 1.0, "chest", Vector3(0, -deep[1], 0)],
			["Bh", 0.03, 1.0, "hips", Vector3(0, deep[2], 0)], ["Kh", 0.03, 1.0, "hips", Vector3(0, -deep[3], 0)], ["head", 0.09 * k, 1.0], ["Nose", 0.05 * k, 0.8, "head", Vector3(0, -0.03 * k, 0.24 * k)],
			["Top", 0.03 * k, 0.5, "head", Vector3(0, top, 0)]],
		"bone": [["neck", "head"], ["head", "Nose"], ["head", "Top"], ["Nose", "Top"]],
		"soft": [["fL_up", "hL_up", 0.6], ["fR_up", "hR_up", 0.6], ["fL_up", "hR_up", 0.5], ["fR_up", "hL_up", 0.5], ["neck", "hips", 0.3], ["head", "chest", 0.08], ["Nose", "neck", 0.14],
			["head", "fL_up", 0.05], ["head", "fR_up", 0.05], ["Nose", "fL_up", 0.03], ["Nose", "fR_up", 0.03], ["Top", "Bf", 0.10]],
		"hull": deep + [thick], "least": [], "legs": [], "turn": [], "apart": [["fL_lo", "fR_lo", wide * 0.8], ["fL_ft", "fR_ft", wide * 0.6], ["hL_lo", "hR_lo", wide * 0.8], ["hL_ft", "hR_ft", wide * 0.6]]}
	for l: String in ["fL", "fR", "hL", "hR"]:
		var mid := "chest" if l[0] == "f" else "hips"
		o.P.append_array([[l + "_up", thick, 1.8], [l + "_lo", 0.055 * k, 0.8], [l + "_ft", 0.045 * k, 0.6]])
		o.bone.append_array([[l + "_up", l + "_lo"], [l + "_lo", l + "_ft"]])
		o.least.append([l + "_up", l + "_lo", l + "_ft", 0.5])
		o.legs.append([l + "_up", l + "_ft"])
		o.apart.append([l + "_ft", mid, 0.30 * k])
		o.turn.append_array([[l + "_up", l + "_up", l + "_lo", mid], [l + "_lo", l + "_lo", l + "_ft", l + "_up"]])
	o.turn.append_array([["neck", "neck", "head", "chest"]])
	return o

static func kind_of(f: Fig) -> String:
	return "man" if f.S.at.has("Hips") else f.kind if HOW.has(f.kind) else ""

var f: Fig
var kind := ""
var W: Dictionary
var size := 1.0
var t := 0.0
var asleep := false
var on_him: Borne                        ## he has it on his shoulders, or on the way there or from there to a table
var on := {}                             ## the table it lies on: {at: its place, a: how it is turned, half: Vector2, top: the height of its boards}
var bent := 0.0                          ## 1: chest and haunches are each turned as their own joints are, so that the back can bend; 0: both as the line between them
var slack := 1.0                         ## how much of what keeps the back straight and the neck in its place is at work
var _him := []                           ## where he stood who let it fall from his shoulders, and how high he is: it falls beside him, not through him
var limp := {}                           ## bone: [how much it hangs, 0 to 1, the way it points now]; hooves and tails, when it is carried
var home: Transform3D                    ## where the figure stood when it was struck; it is held there, and its bones go where the joints are
var _loose := false                      ## whether it stood loose from its owner before that
var _still := 0.0
var _acc := 0.0
var _hit := 0.0                          ## how hard the trunk met the ground: over 0 the moment it does, -1 afterwards
var _over := 1.0                         ## the side it goes down on
# the joints
var J := {}                              ## name: number
var p := PackedVector3Array()
var o := PackedVector3Array()            ## where each was a step ago
var c := PackedVector3Array()            ## where the movement of dying has it
var r := PackedFloat32Array()
var w := PackedFloat32Array()            ## one over its weight
var g := PackedFloat32Array()
var bone := PackedInt32Array()           ## the bone it sits in, -1 for one off the bone
var foot := PackedByteArray()
var core := PackedByteArray()
# what holds them: from, to, how long, how much of the fault each takes
var ta := PackedInt32Array()
var tb := PackedInt32Array()
var td := PackedFloat32Array()
var tu := PackedFloat32Array()
var tw := PackedFloat32Array()
var fa := PackedInt32Array()             ## and what keeps them from one another
var fb := PackedInt32Array()
var fd := PackedFloat32Array()
var fu := PackedFloat32Array()
var fw := PackedFloat32Array()
var _prop := []                          ## the legs hold a moment longer than he does: [from, to, how long, until when]
var _knees := []
var _near := []
var _drops := []
# the bones
var _top := 0
var _low := 0
var _front := []                         ## the two joints across the shoulders, and across the hips
var _hind := []
var _f0 := Quaternion.IDENTITY
var _h0 := Quaternion.IDENTITY
var _f1 := Quaternion.IDENTITY
var _h1 := Quaternion.IDENTITY
var _soft := 0                           ## from this one on what holds the joints is soft
var _q0: Array[Quaternion] = []
var _out := []                           ## its legs' joints: [joint, the one the leg hangs from, how far out from the belly it lies at least on a table]
var _knee := {}
var _leg := {}
var _hoofs := []                         ## a beast's feet: [the joint, its bone, the joint above, how long the leg is below it (a deer's 0.3 m and more), the way that points, the way the bone above it did then]
var _sides := []                         ## a beast's chest and haunches: [left, right, back, belly, from, forward, how wide]
var _skull := []                         ## a beast's head, nose and crown
var _s0 := Quaternion.IDENTITY
var _turns := []                         ## [bone, joint, joint, the bone it goes with, the way it pointed]
var _mid := Vector3.ZERO                 ## where a beast's middle bone is from between its shoulders and hips
var G: Array[Quaternion] = []
var P := PackedVector3Array()
var off := PackedVector3Array()
var _to := {}                            ## bone: how it is turned in the world

## going: how fast he goes over the ground; blow: the way he was struck; k: how hard
func _init(fig: Fig, going: Vector3, blow: Vector3, k: float) -> void:
	f = fig
	kind = kind_of(f)
	W = HOW[kind]
	var S := f.S
	var all := f.global_transform
	size = absf(all.basis.determinant()) ** (1.0 / 3.0)
	home = Transform3D(all.basis.orthonormalized().scaled(Vector3.ONE * size), all.origin)
	_loose = f.top_level
	f.top_level = true
	f.global_transform = home
	G.resize(S.own)
	P.resize(S.own)
	off.resize(S.own)
	for i in S.own: off[i] = S.rest[i].origin * size
	_where(home.origin)
	_bones()
	for i in S.own: _q0.append(G[i])
	for e: Array in W.P:
		var on: String = e[3] if e.size() > 3 else e[0]
		if not S.at.has(on): continue
		var at := P[S.at[on]]
		if e[0] == "Crown": at += (at - P[S.at.Neck]).normalized() * 0.14 * size
		elif e.size() > 4: at += _so(S.at[on]) * (e[4] as Vector3) * size
		J[e[0]] = p.size()
		p.append(at)
		r.append(e[1] * size)
		w.append(1.0 / e[2])
		bone.append(S.at[on] if e.size() < 4 else -1)
		foot.append(1 if (e[0] as String).ends_with("Foot") or (e[0] as String).ends_with("_ft") else 0)
		core.append(1 if e[0] in W.trunk or e[0] in W.hind else 0)
	o = p.duplicate()
	c = p.duplicate()
	g.resize(p.size())
	for L: Array in [W.trunk, W.hind]:
		for i in L.size():
			for j in range(i + 1, L.size()): _tie(L[i], L[j])
	_tie(W.trunk[0], W.hind[0])
	for e: Array in W.bone: _tie(e[0], e[1])
	_soft = ta.size()
	for e: Array in W.soft: _tie(e[0], e[1], e[2])
	for e: Array in W.least: _keep(e[0], e[2], (_gap(e[0], e[1]) + _gap(e[1], e[2])) * e[3])
	for e: Array in W.apart: _keep(e[0], e[1], minf(e[2] * size, _gap(e[0], e[1])))
	for e: Array in W.legs: _prop.append([J[e[0]], J[e[1]], _gap(e[0], e[1]), 0.16 + 0.34 * randf()])
	for e: Array in W.knees: _knees.append([J[e[0]], J[e[1]], J[e[2]]])
	_top = J[W.trunk[0]]
	_low = J[W.hind[0]]
	_front = [J[W.trunk[1]], J[W.trunk[2]]]
	_hind = [J[W.hind[1]], J[W.hind[2]]]
	_f0 = _frame(_front).inverse()
	_h0 = _frame(_hind).inverse()
	for e: Array in W.turn: _turns.append([S.at[e[0]], J[e[1]], J[e[2]], S.at[e[3]], (p[J[e[2]]] - p[J[e[1]]]).normalized()])
	if W.has("body"):
		_f1 = _own_frame(true).inverse()
		_h1 = _own_frame(false).inverse()
		_mid = P[S.at.body] - (p[_top] + p[_low]) * 0.5
		_skull = [J.head, J.Nose, J.Top]
		for l: String in ["fL", "fR", "hL", "hR"]:
			var knee: float = _gap(l + "_up", l + "_lo")
			_knee[J[l + "_lo"]] = true
			_leg[J[l + "_lo"]] = true
			_leg[J[l + "_ft"]] = true
			var ft: int = S.at[l + "_ft"]
			_hoofs.append([J[l + "_ft"], ft, J[l + "_lo"], S.whole[ft].origin.y * size, G[ft] * Vector3.UP, (p[J[l + "_ft"]] - p[J[l + "_lo"]]).normalized()])
			_out.append([J[l + "_lo"], J[l + "_up"], knee * 0.5])
			_out.append([J[l + "_ft"], J[l + "_up"], (knee + _gap(l + "_lo", l + "_ft")) * 0.55])
		_sides = [[J.fL_up, J.fR_up, J.Bf, J.Kf, J.chest, J.neck, _gap("fL_up", "fR_up")], [J.hL_up, J.hR_up, J.Bh, J.Kh, J.hips, J.chest, _gap("hL_up", "hR_up")]]
		_s0 = _face().inverse()
		_joints()
	_throw(going, blow, k)
	if kind != "man": _read()

# ---------------------------------------------------------------- a beast: a body with weight, and what hangs on it by joints

# its trunk: where its weight is, how it is turned (from the way it is made to the world), how it goes and turns (metres and radians a second)
var _c := Vector3.ZERO
var _q := Quaternion.IDENTITY
var _v := Vector3.ZERO
var _w := Vector3.ZERO
var _light := Vector3.ONE                ## how easily it is turned about each of its own ways: one over its inertia, its weight being 1
var _spine := Vector3.ZERO               ## chest against haunches: a turning's axis times how far
var _spine_v := Vector3.ZERO
var _made := []                          ## [joint, whether of the chest, where it is from the middle of the back]
var _neck_at := Vector3.ZERO             ## and its neck from there
var _pivot := Vector3.ZERO               ## the middle of the back, from where the weight is
var _ovals := []                         ## chest and haunches, across: [where the middle is from that of the back, half its width, half its depth, whether the chest]
var _oval_bed := [1e9, 1e9, 1e9]
var _leans := 0.0                        ## how far its flank is from flat: some come to lie more on the breast
var _stiff := 0.0                        ## 1: it has lain quiet for a while
var _met := []                           ## where the ground bore it in this step: [from its weight, how much]
var _n := Vector3.UP                     ## the way the ground faces there
# its legs, four of each: how each is turned now, in radians
var _limb := []                          ## [upper joint, knee, foot, how long the upper bone is, how long the shank, 1 left or -1 right, whether a foreleg, LIMBS of it, how long the foot]
var _up := PackedFloat32Array()
var _kn := PackedFloat32Array()
var _side_ := PackedFloat32Array()
var _ft := PackedFloat32Array()          ## its foot against the shank, from how it is as it stands
var _nape := Vector2.ZERO                ## the neck: up, aside
var _skull_at := Vector3.ZERO            ## the head against the chest
# where they are drawn to
var _lie := []                           ## for each leg [up, knee, foot]
var _lie_back := Vector3.ZERO
var _lie_neck := 0.0
var _lie_head := 0.0
# and from there to the bones
var _bones_of := []                      ## for each leg its three bones
var _unmade := []                        ## for each leg what turns its plane back to the bone as it is made: the upper one, the shank
var _foot_way := []                      ## the way of its foot from the joint to the ground, as it is made
var _was_so := []                        ## for each leg what its three bones were turned otherwise when it was struck
var _was_trunk := [Quaternion.IDENTITY, Quaternion.IDENTITY, Quaternion.IDENTITY]      ## chest, haunches and head, the same
var _since := 0.0                        ## and from when on that goes over
var _others := []                        ## its middle bone and its neck: [bone, the same for it]
var _neck0 := Vector2.ZERO               ## the neck as it is made: how long, how far up
var _neck_way := Vector3.ZERO
var _nose0 := Vector3.ZERO
var _top0 := Vector3.ZERO
var _mid0 := Vector3.ZERO                ## where its middle bone is from between chest and hips, as it is made
var _tails := PackedInt32Array()         ## the joints of its tail, when it has more than one
var _toes: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]

## How a bone is turned from the way it is made, in the world.
func _so(i: int) -> Quaternion:
	return (G[i] * _way(i).inverse()).normalized()

func _way(i: int) -> Quaternion: return f.S.whole[i].basis.get_rotation_quaternion()

func _so_chest() -> Quaternion: return (_own_frame(true) * _f1).normalized()
func _so_hips() -> Quaternion: return (_own_frame(false) * _h1).normalized()

## A leg's plane as a turning: x across it, the bone's way down.
static func _plane(x: Vector3, way: Vector3) -> Quaternion:
	x = (x - way * way.dot(x)).normalized()
	return Basis(x, -way, way.cross(x)).orthonormalized().get_rotation_quaternion()

## A turning as an axis times how far, and back.
static func _vec(q: Quaternion) -> Vector3:
	if q.w < 0.0: q = -q
	var v := Vector3(q.x, q.y, q.z)
	var l := v.length()
	return v * 2.0 if l < 1e-5 else v / l * 2.0 * atan2(l, q.w)

static func _quat(v: Vector3) -> Quaternion:
	var l := v.length()
	return Quaternion(v / l, l) if l > 1e-6 else Quaternion.IDENTITY

## Its trunk as one body, its legs, neck and head as joints that turn, and the way it will come to lie: somewhere between two of LIES, no leg quite as the other.
func _joints() -> void:
	bent = 1.0
	var S := f.S
	_f1 = _f1 * _so(S.at.chest)
	_h1 = _h1 * _so(S.at.hips)
	_s0 = _s0 * _so(S.at.head)
	var spot := func(n: String) -> Vector3: return S.whole[S.at[n]].origin * size
	# where each joint of the trunk is, and the ovals it rolls on
	var back: Vector3 = (spot.call("chest") + spot.call("hips")) * 0.5
	for e: Array in W.P:
		if not (e[0] in W.trunk or e[0] in W.hind): continue
		var at: Vector3 = spot.call(e[3] if e.size() > 3 else e[0])
		if e.size() > 4: at += (e[4] as Vector3) * size
		_made.append([J[e[0]], e[0] in W.trunk, at - back])
		if e[0] == "neck": _neck_at = at - back
	var H: Array = W.hull
	var heavy := Vector3.ZERO
	for k in 2:
		var u: Vector3 = spot.call("fL_up" if k == 0 else "hL_up")
		var y: float = spot.call("chest" if k == 0 else "hips").y + (H[k * 2] - H[k * 2 + 1]) * 0.5 * size
		var mid := Vector3(0, y, u.z) - back
		_ovals.append([mid, u.x + float(H[4]) * size, ((H[k * 2] + H[k * 2 + 1]) * 0.5 + 0.03) * size, k == 0])
		heavy += mid * 0.5
	_pivot = -heavy
	var wide: float = _ovals[0][1] + _ovals[1][1]
	var deep: float = _ovals[0][2] + _ovals[1][2]
	var long: float = (_ovals[0][0] - _ovals[1][0]).z + wide * 0.8
	_light = Vector3(12.0 / (deep * deep + long * long), 12.0 / (wide * wide + long * long), 12.0 / (wide * wide + deep * deep))
	# the legs
	for l: String in ["fL", "fR", "hL", "hR"]:
		var b := [S.at[l + "_up"], S.at[l + "_lo"], S.at[l + "_ft"]]
		var a0: Vector3 = spot.call(l + "_up")
		var b0: Vector3 = spot.call(l + "_lo")
		var c0: Vector3 = spot.call(l + "_ft")
		var toe: Vector3 = spot.call(l + "_to") if S.at.has(l + "_to") else Vector3(c0.x, 0.03 * size, c0.z)
		_limb.append([J[l + "_up"], J[l + "_lo"], J[l + "_ft"], a0.distance_to(b0), b0.distance_to(c0), 1.0 if l[1] == "L" else -1.0, l[0] == "f", LIMBS[l[0]], toe.distance_to(c0)])
		_bones_of.append(b)
		_unmade.append([_plane(Vector3.RIGHT, (b0 - a0).normalized()).inverse(), _plane(Vector3.RIGHT, (c0 - b0).normalized()).inverse()])
		var w0 := (c0 - b0).normalized()
		_foot_way.append(atan2((toe - c0).dot(w0.cross(Vector3.RIGHT)), (toe - c0).dot(w0)))
	for q: PackedFloat32Array in [_up, _kn, _side_, _ft]: q.resize(4)
	# neck and head
	var d: Vector3 = spot.call("head") - spot.call("neck")
	_neck0 = Vector2(d.length(), atan2(d.y, d.z))
	_neck_way = d.normalized()
	for e: Array in W.P:
		if e[0] == "Nose": _nose0 = (e[4] as Vector3) * size
		elif e[0] == "Top": _top0 = (e[4] as Vector3) * size
	for n: String in ["tail", "tail2", "tail3", "tail4", "tail5"]: if S.at.has(n): _tails.append(S.at[n])
	if _tails.size() < 2: _tails.clear()
	# what of its bones is otherwise than such joints have them
	_mid0 = spot.call("body") - back
	_mid = _so(S.at.chest).slerp(_so(S.at.hips), 0.5).inverse() * _mid
	for i: int in [S.at.body, S.at.neck]: _others.append([i, (_middle(i).inverse() * _so(i)).normalized()])
	for i in 4:
		var three := _drawn(i, 0.0)
		var foot_ := _so(_bones_of[i][2])
		var x := (three[1] as Quaternion).inverse() * foot_
		_ft[i] = wrapf(-2.0 * atan2(x.x, x.w), -PI, PI)
		three = _drawn(i, _ft[i])
		_was_so.append([(three[0] as Quaternion).inverse() * _so(_bones_of[i][0]), (three[1] as Quaternion).inverse() * _so(_bones_of[i][1]), (three[2] as Quaternion).inverse() * foot_])
	# how it will lie
	if not _stand.has(kind): _stand[kind] = _standing()
	var st: Array = _stand[kind]
	var A: Array = LIES[randi() % LIES.size()]
	var B: Array = LIES[randi() % LIES.size()]
	var u := randf()
	for i in 4:
		var n := 0 if i < 2 else 3
		var own := randf() - 0.5
		var a := []
		for m in 3: a.append(st[n + m] + (lerpf(A[n + m], B[n + m], u) + [16.0, -14.0 if i < 2 else 14.0, 10.0][m] * own + (randf() - 0.5) * 8.0) * RAD)
		_lie.append(a)
	_lie_back = Vector3(lerpf(2.0, 12.0, randf()), (randf() - 0.5) * 6.0, 0) * RAD
	var high := _neck0.y / RAD      # a deer carries its head up: dead its neck is stretched out before it
	_lie_neck = ((-40.0 if high > 40.0 else -14.0 if high > 10.0 else 4.0) + (randf() - 0.5) * 30.0) * RAD
	_lie_head = ((26.0 if high > 40.0 else 10.0) + (randf() - 0.5) * 24.0) * RAD
	_leans = (randf_range(-4.0, 10.0) if randf() < 0.86 else randf_range(22.0, 36.0)) * RAD

## The angles a leg of its kind stands in: [forelegs' up, elbow, wrist, hind legs' up, stifle, hock]
static var _stand := {}
func _standing() -> Array:
	var S := f.S
	var o_ := []
	var idle: Fig.Clip = S.clips.idle
	var T: Array[Transform3D] = []
	for i in S.own:
		var v := idle.q[i]
		var me := Transform3D(Basis(Quaternion(v.x, v.y, v.z, v.w)), idle.p[0] if i == S.root else idle.more[i][0] if idle.more.has(i) else S.rest[i].origin)
		T.append(T[S.par[i]] * me if S.par[i] >= 0 else me)
	for l: String in ["fL", "hL"]:
		var u := T[S.at[l + "_lo"]].origin - T[S.at[l + "_up"]].origin
		var s := T[S.at[l + "_ft"]].origin - T[S.at[l + "_lo"]].origin
		var a := atan2(u.z, -u.y)
		o_.append_array([a, wrapf(atan2(s.z, -s.y) - a, -PI, PI), 0.0])
	return o_

## How the three bones of leg i are turned from the way they are made, its joints being where they are and its foot turned so against the shank.
func _drawn(i: int, foot_: float) -> Array:
	var L: Array = _limb[i]
	var across := (_so_chest() if L[6] else _so_hips()) * Vector3.RIGHT
	var u := (p[L[1]] - p[L[0]]).normalized()
	var s := (p[L[2]] - p[L[1]]).normalized()
	var x := (across - u * u.dot(across)).normalized()
	var a := (_plane(x, u) * (_unmade[i][0] as Quaternion)).normalized()
	var b := (_plane(x, s) * (_unmade[i][1] as Quaternion)).normalized()
	return [a, b, (b * Quaternion(Vector3.RIGHT, -foot_)).normalized()]

## The bones between: its body halfway from chest to haunches, its neck along itself and turned a little with the head.
func _middle(i: int) -> Quaternion:
	var chest := _so_chest()
	if i == f.S.at.body: return chest.slerp(_so_hips(), 0.5)
	return (Quaternion(chest * _neck_way, (p[_skull[0]] - p[J.neck]).normalized()) * chest).normalized().slerp((_face() * _s0).normalized(), 0.3)

## The body out of its joints: where they are, and how they went.
func _read() -> void:
	var chest := _so_chest()
	var hips := _so_hips()
	_spine = _vec(hips.inverse() * chest)
	_spine_v = Vector3.ZERO
	_q = hips.slerp(chest, 0.5)
	var half := _quat(_spine * 0.5)
	var Bf := Basis(_q * half)
	var Bh := Basis(_q * half.inverse())
	var mid := Vector3.ZERO
	for e: Array in _made: mid += p[e[0]] - (Bf if e[1] else Bh) * (e[2] as Vector3)
	mid /= _made.size()
	_c = mid - _q * _pivot
	_v = Vector3.ZERO
	var turning := Vector3.ZERO
	var J_ := Vector3.ZERO
	var B := Basis(_q)
	for e: Array in _made: _v += (p[e[0]] - o[e[0]]) / STEP / _made.size()
	for e: Array in _made:
		var d := (p[e[0]] - _c) * B
		turning += d.cross(((p[e[0]] - o[e[0]]) / STEP - _v) * B)
		J_ += Vector3(d.y * d.y + d.z * d.z, d.x * d.x + d.z * d.z, d.x * d.x + d.y * d.y)
	_w = (B * (turning / J_)).limit_length(6.5)
	_oval_bed = [1e9, 1e9, 1e9]
	# neck, head and legs as they are
	var way := ((p[_skull[0]] - p[J.neck]) * Bf).normalized()
	_nape = Vector2(wrapf(atan2(way.y, way.z) - _neck0.y, -PI, PI), asin(clampf(way.x, -1.0, 1.0)))
	_skull_at = _vec(chest.inverse() * (_face() * _s0))
	for i in 4: _angles(i, Bf if _limb[i][6] else Bh)

## Let go, laid down or tipped off something: from here on it is a body again, from where its joints are and how they went. What its bones were turned otherwise than such a body
## has them goes over in a third of a second.
func loosened() -> void:
	if kind == "man": return
	var S := f.S
	var had := {}
	for i in S.own: had[i] = _so(i)
	var middle := (p[_top] + p[_low]) * 0.5 + _middle(S.at.body) * _mid0
	_read()
	_place()
	var half := _quat(_spine * 0.5)
	var Bf := Basis(_q * half)
	var Bh := Basis(_q * half.inverse())
	_head_at(Bf)
	for i in 4:
		var foot_: Quaternion = had[_bones_of[i][2]]
		_leg_at(i, Bf if _limb[i][6] else Bh)
		var x := (_drawn(i, 0.0)[1] as Quaternion).inverse() * foot_
		_ft[i] = clampf(wrapf(-2.0 * atan2(x.x, x.w), -PI, PI), -2.2, 1.2)
		var three := _drawn(i, _ft[i])
		for m in 3: _was_so[i][m] = ((three[m] as Quaternion).inverse() * (had[_bones_of[i][m]] as Quaternion)).normalized()
	_was_trunk = [(_so_chest().inverse() * (had[S.at.chest] as Quaternion)).normalized(), (_so_hips().inverse() * (had[S.at.hips] as Quaternion)).normalized(), ((_face() * _s0).inverse() * (had[S.at.head] as Quaternion)).normalized()]
	for e: Array in _others: e[1] = (_middle(e[0]).inverse() * (had[e[0]] as Quaternion)).normalized()
	_mid = _middle(S.at.body).inverse() * (middle - (p[_top] + p[_low]) * 0.5)
	_since = t
	_stiff = 0.0
	if on: _leans = clampf(_leans, -4.0 * RAD, 8.0 * RAD)

## How leg i is turned, into _seen: up, knee, out.
var _seen := Vector3.ZERO
func _look(i: int, B: Basis, from: Vector3, knee: Vector3, foot_: Vector3) -> void:
	var L: Array = _limb[i]
	var u := ((knee - from) * B).normalized()
	var s := ((foot_ - knee) * B).normalized()
	var x := (Vector3.RIGHT - u * u.x).normalized()
	_seen = Vector3(atan2(u.z, -u.y), atan2(s.dot(u.cross(x)), s.dot(u)), asin(clampf(u.x * float(L[5]), -1.0, 1.0)))

func _angles(i: int, B: Basis) -> void:
	var L: Array = _limb[i]
	_look(i, B, p[L[0]], p[L[1]], p[L[2]])
	_up[i] = _seen.x
	_kn[i] = _seen.y
	_side_[i] = _seen.z

## As it lies, but with every joint within what it can do: one who died out of sight, or lay badly in an old save.
func _tame() -> void:
	_read()
	_spine = _spine.clamp(Vector3(BACK[0].x, BACK[1].x, BACK[2].x) * RAD, Vector3(BACK[0].y, BACK[1].y, BACK[2].y) * RAD)
	_nape = _nape.clamp(Vector2(NECK[0].x, NECK[1].x) * RAD, Vector2(NECK[0].y, NECK[1].y) * RAD)
	_skull_at = _skull_at.clamp(Vector3(HEAD[0].x, HEAD[1].x, HEAD[2].x) * RAD, Vector3(HEAD[0].y, HEAD[1].y, HEAD[2].y) * RAD)
	for i in 4:
		var M: Dictionary = _limb[i][7]
		_up[i] = clampf(_up[i], M.up.x * RAD, M.up.y * RAD)
		_kn[i] = clampf(_kn[i], M.knee.x * RAD, M.knee.y * RAD)
		_side_[i] = clampf(_side_[i], M.out.x * RAD, M.out.y * RAD)
	_place()
	var half := _quat(_spine * 0.5)
	var Bf := Basis(_q * half)
	var Bh := Basis(_q * half.inverse())
	_head_at(Bf)
	for i in 4: _leg_at(i, Bf if _limb[i][6] else Bh)
	o = p.duplicate()

## The joints of the trunk where the body has them.
func _place() -> void:
	var half := _quat(_spine * 0.5)
	var Bf := Basis(_q * half)
	var Bh := Basis(_q * half.inverse())
	var mid := _c + _q * _pivot
	for e: Array in _made: p[e[0]] = mid + (Bf if e[1] else Bh) * (e[2] as Vector3)

func _head_at(B: Basis) -> void:
	var up := _neck0.y + _nape.x
	var head := p[J.neck] + B * (Vector3(sin(_nape.y), cos(_nape.y) * sin(up), cos(_nape.y) * cos(up)) * _neck0.x)
	var turned := B * Basis(_quat(_skull_at))
	p[_skull[0]] = head
	p[_skull[1]] = head + turned * _nose0
	p[_skull[2]] = head + turned * _top0

## Knee, foot and toe of leg i where its angles have them. Gives back [across the leg's plane, the way out, the way of the shank] in the world.
func _leg_at(i: int, B: Basis) -> Array:
	var L: Array = _limb[i]
	var a := _up[i]
	var k := _kn[i]
	var s_ := sin(_side_[i])
	var c_ := cos(_side_[i])
	var side: float = L[5]
	var u := Vector3(s_ * side, -c_ * cos(a), c_ * sin(a))
	var x := (Vector3.RIGHT - u * u.x).normalized()
	var fore := u.cross(x)
	var s := u * cos(k) + fore * sin(k)
	var e := k + float(_foot_way[i]) + _ft[i]
	p[L[1]] = p[L[0]] + B * (u * float(L[3]))
	p[L[2]] = p[L[1]] + B * (s * float(L[4]))
	_toes[i] = p[L[2]] + B * ((u * cos(e) + fore * sin(e)) * float(L[8]))
	return [B * x, B * Vector3(c_ * side, s_ * cos(a), -s_ * sin(a))]

## An angle on its way from where it was to where its weight took it: slowly, no faster than a joint goes, drawn a little to where it lies at rest, and within what the joint can do.
static func _turn_to(now: float, was: float, can: Vector2, lies: float, ease_: float, quick: float) -> float:
	return _within(was + clampf(wrapf(now - was, -PI, PI), -quick, quick) * (1.0 - DRAG) + (lies - was) * ease_, was, can, quick)

static func _within(n: float, was: float, can: Vector2, quick: float) -> float:
	var least := can.x * RAD
	var most := can.y * RAD
	if n < least: return least if was >= least else minf(least, maxf(n, was + quick * 0.4))
	if n > most: return most if was <= most else maxf(most, minf(n, was - quick * 0.4))
	return n

## Moved and turned by a push at a place, as a body of its weight is.
func _shove(at: Vector3, by: Vector3) -> float:
	var l := by.length()
	if l < 1e-7: return 0.0
	var n := by / l
	var from := at - _c
	var arm := (from.cross(n)) * Basis(_q)
	var turn := arm * _light
	var much := l / (1.0 + arm.dot(turn))
	_c += n * much
	_q = (_quat(_q * (turn * much)) * _q).normalized()
	return much

## And its speed changed by one.
func _knock(from: Vector3, by: Vector3) -> void:
	var l := by.length()
	if l < 1e-7: return
	var n := by / l
	var arm := (from.cross(n)) * Basis(_q)
	var turn := arm * _light
	var much := l / (1.0 + arm.dot(turn))
	_v += n * much
	_w += _q * (turn * much)

## The ground under a place of its trunk, or the table.
func _bed_at(at: Vector3, k: int) -> float:
	var bed := on.top as float if on and at.y > on.top - 0.16 and _over_board(at, _top) else _ground(at.x, at.z)
	if _under and not on:
		if bed > at.y: bed = minf(bed, maxf(_oval_bed[k], at.y) + 0.02)      # over a sudden edge it is lifted, not thrown
		_oval_bed[k] = bed
	return bed

## One step of a beast. The trunk is a body with weight: it falls, is borne up by legs that still hold, and rolls on the ovals of its chest and its haunches, so that it lies on its flank because that is flat.
## What hangs on it bears nothing: it goes where the trunk goes, by its own weight, and never otherwise than its joints turn.
func _beast_step() -> void:
	const H := STEP
	var c0 := _c
	var q0 := _q
	var B := Basis(_q)
	# its weight; in the water it is borne, at chest and haunches by themselves
	_v.y -= 11.5 * H
	if _sea > DRY:
		var under := 0.0
		for e: Array in _ovals:
			var at := _c + B * (_pivot + (e[0] as Vector3))
			var much := clampf((_sea - FLOATS - at.y) / 0.12 + 1.0, 0.0, 1.5)
			under += much * 0.5
			_v.y += 11.5 * H * much * 0.5
			_w += B * (((at - _c).cross(Vector3(0, 11.5 * H * much * 0.5, 0)) * B) * _light) * 0.5
		if under > 0.0:
			_v *= 0.965
			_w *= 0.955
	# it goes over onto its side
	if t > 0.10: _w += B.z * (_over * clampf(B.y.y + 0.05 - sin(_leans), -1.0, 1.0) * float(ROLL[kind]) * minf(1.0, (t - 0.10) / 0.25) * clampf((2.6 - t) / 0.6, 0.0, 1.0) * H)
	_c += _v * H
	_q = (_quat(_w * H) * _q).normalized()
	# what bears it
	_met.clear()
	for q: Array in _prop:
		var much := clampf((q[3] - t) / 0.10, 0.0, 1.0)
		if much <= 0.01: continue
		var foot_ := p[q[1]]
		if foot_.y > g[q[1]] + 0.05: continue
		_place()
		var d := p[q[0]] - foot_
		var l := maxf(0.01, d.length())
		# it bears as long as it stands under the body; one that lies on the ground pushes nothing (it shot the body along the ground)
		if (_v + _w.cross(p[q[0]] - _c)).y > 0.3: continue      # what already rises it does not push higher
		if l < q[2] and d.y > l * 0.6: _shove(p[q[0]], d / l * minf((float(q[2]) - l) * 0.5, 0.012) * much)
	var blow := 0.0
	for round_ in 2:
		for k in 3:
			var at: Vector3
			B = Basis(_q)
			if k < 2:
				var e: Array = _ovals[k]
				var a: float = e[1]
				var b: float = e[2]
				var way := _n * B      # the way up, across its body
				var lean := _leans * signf(way.x)
				var down := Vector2(-way.x, -way.y).rotated(-lean)
				var c := 0.6 * minf(a, b)      # and round at its ends: flat there, a bear stood on its rump as a barrel stands
				var far := maxf(1e-4, sqrt(a * a * down.x * down.x + b * b * down.y * down.y + c * c * way.z * way.z))
				var low := Vector2(a * a * down.x, b * b * down.y).rotated(lean) / far
				at = _c + B * (_pivot + (e[0] as Vector3) + Vector3(low.x, low.y, -c * c * way.z / far))
			else: at = _c + B * (_pivot + _neck_at) - _n * r[J.neck]
			var deep := _bed_at(at, k) - at.y
			if deep <= 0.0: continue
			if round_ == 0: blow = maxf(blow, -(_v + _w.cross(at - _c)).y)
			var much := _shove(at, _n * (deep * _n.y))
			_met.append([at - _c, much])
			if k < 2 and round_ == 0: _spine_v += ((at - _c).cross(_n) * B) * minf(deep, 0.02) * (60.0 if k == 0 else -60.0)
	if blow > 0.0 and _hit == 0.0: _hit = maxf(0.01, blow)
	# walls, trunks, him who let it fall, the edge of a table
	_v = (_c - c0) / H
	_w = _vec(_q * q0.inverse()) / H
	for q: Array in _met:
		var from: Vector3 = q[0]
		var v := _v + _w.cross(from)
		var up := v.dot(_n)
		var along := v - _n * up
		var l := along.length()
		var stop := -along * minf(1.0, GRIP * float(q[1]) / H / maxf(l, 1e-4))
		if up > 0.0: stop -= _n * up      # it does not spring up from what bears it
		_knock(from, stop)
	if _met:
		_w *= 0.972
		_v *= Vector3(0.975, 0.994, 0.975)      # grass and earth hold it: it lies where it was felled, and does not roll off like a barrel
		B = Basis(_q)
		var flank := 1.0 - smoothstep(0.25, 0.75, absf(B.y.dot(_n)))      # soft and flat as it is, it takes the roll out of the body that lands on it
		_w -= B.z * (_w.dot(B.z) * maxf(0.16 * flank, 0.08 if B.y.dot(_n) < 0.0 else 0.0))      # and past its flank its legs are in the way of rolling on
	# on its end it topples: borne on the one oval alone it could stand there in balance (a bear came to rest upright on its rump)
	B = Basis(_q)
	var ended := not on and absf(B.z.y) > 0.6
	if ended and t > 0.2:
		var to := Vector3(B.z.x, 0, B.z.z)
		if to.length() < 0.15: to = Vector3(B.y.x, 0, B.y.z) * -signf(B.z.y)      # straight up: over onto its belly
		_w += B.z.cross(to.normalized()) * (9.0 * H)
	if on: _v *= Vector3(0.7, 1.0, 0.7)      # what hangs over a table's edge does not draw it off
	_w = _w.limit_length(6.5)
	_v.y = minf(_v.y, 4.0)
	# the back gives, and comes straight again
	_spine_v += (((_lie_back if t > 0.15 else _spine) - _spine) * 150.0 - _spine_v * 17.0) * H
	var bent_ := _spine + _spine_v * H
	var most := QUICK * RAD * 0.5
	_spine = Vector3(_within(bent_.x, _spine.x, BACK[0], most), _within(bent_.y, _spine.y, BACK[1], most), _within(bent_.z, _spine.z, BACK[2], most))
	var was := p.duplicate()
	_place()
	if _near or _walls or _him: _shut_out()
	if _under: _in_the_cave()
	# once the body lies quiet what hangs on it goes stiff, and that is the end of it
	_stiff = clampf(_stiff + (H / 0.7 if _met and not ended and t > 0.9 and _v.length() < 0.12 and _w.length() < 0.35 else -H / 0.1), 0.0, 1.0)
	_hanging(was)
	o = was

## What the trunk runs into, sideways: it is put out of it, and not flung.
func _shut_out() -> void:
	var all := Vector3.ZERO
	for e: Array in _made:
		var i: int = e[0]
		var at := p[i]
		_beside(i)
		var by := p[i] - at
		p[i] = at
		if by == Vector3.ZERO: continue
		if by.length_squared() > all.length_squared(): all = by
		_shove(at, by * 0.4)
		var out := by.normalized()
		_v -= out * minf(0.0, _v.dot(out))
	if all == Vector3.ZERO: return
	_c += all * 0.8      # out as a whole, as far as what went deepest: turned out of it only, a body thrown hard went in a little further each step and was through
	_w *= 0.95
	_place()

## Under the mountain the middle of it stays where there is room. A wolf thrown hard went through the wall, and in the rock the floor rises with every step: it was borne up two hundred metres.
func _in_the_cave() -> void:
	var room := Cave._wide_at(_c.x, _c.z)
	if room > 0.15: return
	var out := Vector3(Cave._wide_at(_c.x + 0.4, _c.z) - Cave._wide_at(_c.x - 0.4, _c.z), 0, Cave._wide_at(_c.x, _c.z + 0.4) - Cave._wide_at(_c.x, _c.z - 0.4))
	if out.length() < 0.05: return
	out = out.normalized()
	_c += out * minf(0.15 - room, 0.06)
	_v -= out * minf(0.0, _v.dot(out))
	_place()

func _beside(i: int) -> void:
	for q: Array in _near:
		var d := Vector2(p[i].x - q[0], p[i].z - q[1])
		var m: float = q[2] + r[i] * 0.8
		var l := maxf(0.01, d.length())
		if l < m and p[i].y < q[3]:
			p[i].x = q[0] + d.x / l * m
			p[i].z = q[1] + d.y / l * m
	if _him:
		var m := 0.24 * clampf((t - 0.6) / 0.25, 0.0, 1.0)
		var d := Vector2(p[i].x - _him[0], p[i].z - _him[1])
		var l := maxf(0.01, d.length())
		if l < m and p[i].y < _him[2]:
			p[i].x = _him[0] + d.x / l * m
			p[i].z = _him[1] + d.y / l * m
	if _walls and not on: _off_walls(i)

## Neck, head and legs, by their own weight. was: where all joints were a step ago.
func _hanging(was: PackedVector3Array) -> void:
	const S2 := STEP * STEP
	var quick := QUICK * RAD
	var half := _quat(_spine * 0.5)
	var Bf := Basis(_q * half)
	var Bh := Basis(_q * half.inverse())
	for i in p.size():
		if core[i]: continue
		var a := was[i]
		var under := clampf((_sea - FLOATS - 0.07 - a.y) / 0.12 + 1.0, 0.0, 1.5) if _sea > DRY else 0.0
		p[i] = a + (a - o[i]) * (0.965 if under > 0.0 else 0.99) + Vector3(0, -11.5 * S2 * (1.0 - under), 0)
		var bed := (_board(p[i], i, a) if on else _ground(p[i].x, p[i].z)) + r[i]
		if _under and not on:
			if bed > p[i].y: bed = minf(bed, maxf(_beds[i], p[i].y) + 0.02)
			_beds[i] = bed
		g[i] = bed
		if p[i].y < bed:
			p[i] = Vector3(lerpf(p[i].x, a.x, 0.3), bed, lerpf(p[i].z, a.z, 0.3))
		if on: _off_the_edge(p, i, on.his if _leg.has(i) else 0.0)
		else: _beside(i)
	if on: legs_out()
	for m in fa.size():
		var i := fa[m]
		var j := fb[m]
		if core[i] or core[j]: continue
		var d := p[j] - p[i]
		var l := d.length()
		if l >= fd[m] or l < 1e-6: continue
		d *= (l - fd[m]) / l
		p[i] += d * fu[m]
		p[j] -= d * fw[m]
	# the neck
	var nape := p[J.neck]
	var way := ((p[_skull[0]] - nape) * Bf).normalized()
	var x_ := _nape.x
	var y_ := _nape.y
	_nape.x = _turn_to(wrapf(atan2(way.y, way.z) - _neck0.y, -PI, PI), x_, NECK[0], _lie_neck, EASE, quick)
	_nape.y = _turn_to(asin(clampf(way.x, -1.0, 1.0)), y_, NECK[1], y_, 0.0, quick)
	var seen_ := _vec((_q * half).inverse() * (_face() * _s0))
	_skull_at = Vector3(_turn_to(seen_.x, _skull_at.x, HEAD[0], _lie_head, EASE, quick), _turn_to(seen_.y, _skull_at.y, HEAD[1], 0.0, 0.004, quick), _turn_to(seen_.z, _skull_at.z, HEAD[2], 0.0, 0.004, quick))
	_head_at(Bf)
	var low := g[_skull[0]] - p[_skull[0]].y
	if low > 0.0:      # borne by the ground: turned up at the neck as far as it takes
		var arm := (Vector3.UP * Bf)
		var up := _neck0.y + _nape.x
		var J1 := (cos(_nape.y) * (arm.y * cos(up) - arm.z * sin(up))) * _neck0.x
		var J2 := (arm.x * cos(_nape.y) - sin(_nape.y) * (arm.y * sin(up) + arm.z * cos(up))) * _neck0.x
		var k := minf(low, 0.05) / maxf(0.004, J1 * J1 + J2 * J2)
		_nape = Vector2(_within(_nape.x + J1 * k, _nape.x, NECK[0], quick), _within(_nape.y + J2 * k, _nape.y, NECK[1], quick))
		_head_at(Bf)
	for i: int in [_skull[1], _skull[2]]:
		low = g[i] - p[i].y
		if low <= 0.0: continue
		var arm := p[i] - p[_skull[0]]
		var level_ := maxf(0.03, Vector2(arm.x, arm.z).length())
		var axis := arm.cross(Vector3.UP).normalized()
		var turned := _vec((_q * half).inverse() * (Quaternion(axis, minf(minf(low, 0.05) / level_, quick)) * ((_q * half) * _quat(_skull_at))))
		_skull_at = Vector3(_within(turned.x, _skull_at.x, HEAD[0], quick), _within(turned.y, _skull_at.y, HEAD[1], quick), _within(turned.z, _skull_at.z, HEAD[2], quick))
		_head_at(Bf)
	# the legs
	for i in 4:
		var L: Array = _limb[i]
		var M: Dictionary = L[7]
		var Bl := Bf if L[6] else Bh
		var lies: Array = _lie[i]
		_look(i, Bl, p[L[0]], p[L[1]], p[L[2]])
		var before := Vector4(_up[i], _kn[i], _side_[i], _ft[i])
		var slow := 1.0 - 0.8 * _stiff
		_up[i] = _turn_to(lerpf(_up[i], _seen.x, slow), _up[i], M.up, lies[0], EASE * slow, quick)
		_kn[i] = _turn_to(lerpf(_kn[i], _seen.y, slow), _kn[i], M.knee, lies[1], EASE * slow, quick * 1.3)
		_side_[i] = _turn_to(lerpf(_side_[i], _seen.z, slow), _side_[i], M.out, _side_[i], 0.0, quick)
		_ft[i] = _within(_ft[i] + clampf(float(lies[2]) - _ft[i], -0.5, 0.5) * 0.05, _ft[i], M.foot, quick)
		var most := quick * 1.6
		var lies_on := false
		for again in 2:
			var two := _leg_at(i, Bl)
			# which of knee, foot and toe is deepest in the ground: the leg is turned out of it, at each joint as far as that helps
			var knee := p[L[1]]
			var foot_ := p[L[2]]
			var toe := _toes[i]
			var d1 := g[L[1]] - knee.y
			var d2 := g[L[2]] - foot_.y
			var d3 := g[L[2]] - r[L[2]] + 0.02 - (_n.x * (toe.x - foot_.x) + _n.z * (toe.z - foot_.z)) / _n.y - toe.y
			var deep := maxf(d1, maxf(d2, d3))
			if deep > -0.004: lies_on = true
			if deep <= 0.002: break
			var at := knee if deep == d1 else foot_ if deep == d2 else toe
			var arm := at - p[L[0]]
			var Ja := -(Bl.x.cross(arm)).y
			var Jo: float = (two[1] as Vector3).y * arm.dot((knee - p[L[0]]) / float(L[3]))
			var Jk := -((two[0] as Vector3).cross(at - knee)).y if deep != d1 else 0.0
			var Jf := -((two[0] as Vector3).cross(at - foot_)).y if deep != d1 and deep != d2 else 0.0
			var k := minf(deep, 0.06) / maxf(0.01, Ja * Ja + Jo * Jo + Jk * Jk + Jf * Jf)
			_up[i] = _within(_up[i] + clampf(Ja * k, -most, most), _up[i], M.up, quick)
			_side_[i] = _within(_side_[i] + clampf(Jo * k, -most, most), _side_[i], M.out, quick)
			_kn[i] = _within(_kn[i] + clampf(Jk * k, -most, most), _kn[i], M.knee, quick)
			if Jf != 0.0: _ft[i] = _within(_ft[i] + clampf(Jf * k, -most, most), _ft[i], M.foot, quick)
			if again == 0: continue
		var least := quick * lerpf(1.15, 0.12, _stiff)
		_up[i] = clampf(_up[i], before.x - least, before.x + least)
		_kn[i] = clampf(_kn[i], before.y - least * 1.3, before.y + least * 1.3)
		_side_[i] = clampf(_side_[i], before.z - least, before.z + least)
		_ft[i] = clampf(_ft[i], before.w - least, before.w + least)
		_leg_at(i, Bl)
		if lies_on:      # the ground lifts a leg, it does not throw it up; and it drags
			for j: int in [L[1], L[2]]: was[j] = Vector3(lerpf(was[j].x, p[j].x, 0.16), maxf(was[j].y, p[j].y), lerpf(was[j].z, p[j].z, 0.16))


func _gap(a: String, b: String) -> float:
	return p[J[a]].distance_to(p[J[b]])

func _tie(a: String, b: String, s := 1.0) -> void:
	var i: int = J[a]
	var j: int = J[b]
	ta.append(i)
	tb.append(j)
	td.append(p[i].distance_to(p[j]))
	tu.append(s * w[i] / (w[i] + w[j]))
	tw.append(s * w[j] / (w[i] + w[j]))

func _keep(a: String, b: String, d: float) -> void:
	var i: int = J[a]
	var j: int = J[b]
	fa.append(i)
	fb.append(j)
	fd.append(d)
	fu.append(0.6 * w[i] / (w[i] + w[j]))
	fw.append(0.6 * w[j] / (w[i] + w[j]))

## It goes on as it went, and the blow throws the part of it that is high more than what stands on the ground.
func _throw(going: Vector3, blow: Vector3, k: float) -> void:
	# the side the blow drives it to goes down
	var across := p[_front[0]] - p[_front[1]]
	var a := (across.x * blow.x + across.z * blow.z) / maxf(0.001, across.length())
	_over = (-1.0 if a > 0.0 else 1.0) if absf(a) > 0.2 else 1.0 if randf() < 0.5 else -1.0
	var y0 := _ground(p[_low].x, p[_low].z)
	var h := 0.01
	for q in p: h = maxf(h, q.y - y0)
	var side := (randf() - 0.5) * 1.6
	for i in p.size():
		var u := clampf((p[i].y - y0) / h, 0.0, 1.0)
		var j := (0.35 + 0.9 * u) * k * 2.2
		o[i] -= Vector3(going.x * (0.55 + 0.45 * u) + blow.x * j - blow.z * side * (u - 0.4), 0.35 * k * u, going.z * (0.55 + 0.45 * u) + blow.z * j + blow.x * side * (u - 0.4)) * STEP
	_beds = PackedFloat32Array()
	for q in p: _beds.append(q.y)
	for q: Array in Things.near(p[_low].x, p[_low].z):
		if q[2] > 0.0 and q[3] > y0 + 0.3 and q[4] < y0 + 1.0 and not Things.movers.any(func(m: Array) -> bool: return is_same(m, q)): _near.append(q)

## The walls by it: [a corner, the way along it, how long, the way off it on the side where the body is, how thick, top, foot]. A body thrown at a wall slides down it.
## (Without them it went into the cave's rock, was borne up by the rock's own height as by a floor, and lay outside the cave.) A town's thick wall is left out: men die on top of one.
var _walls := []
const BY := 2.2
func _walled() -> void:
	_walls.clear()
	if Paws.stage.is_valid(): return
	var at := p[_low]
	for q: Array in Things.walls_near(at.x, at.z):
		if q[4] > 0.6 or at.y > q[5] - 0.2 or at.y + 0.6 < q[6]: continue
		var a := Vector2(q[0], q[1])
		var u := Vector2(q[2], q[3]) - a
		var l := u.length()
		if l < 0.01: continue
		u /= l
		var d := Vector2(at.x, at.z) - a
		var along := d.dot(u)
		if along < -BY or along > l + BY: continue
		var off := Vector2(-u.y, u.x)
		var s := d.dot(off)
		if absf(s) > BY: continue
		_walls.append([a, u, l, off if s >= 0.0 else -off, q[4], q[5], q[6]])

func _round_it() -> void:
	_walled()
	if _under: _bedded()

## Joint i against them: what of its way goes into the wall is taken from it, and what stuck in it comes out smoothly.
func _off_walls(i: int) -> void:
	for q: Array in _walls:
		if p[i].y > q[5] or p[i].y < q[6]: continue
		var d := Vector2(p[i].x, p[i].z) - (q[0] as Vector2)
		var along := d.dot(q[1])
		if along < 0.0 or along > q[2]: continue
		var off: Vector2 = q[3]
		var in_ := float(q[4]) + r[i] * 0.8 - d.dot(off)
		if in_ <= 0.0 or in_ > 0.9: continue
		var went := Vector2(p[i].x - o[i].x, p[i].z - o[i].z).dot(off)
		var back := minf(in_, maxf(0.0, -went) + 0.02)
		p[i].x += off.x * back
		p[i].z += off.y * back
		var keep := went + back      # out of it, but not flung out
		o[i].x += off.x * keep
		o[i].z += off.y * keep

func _ground(x: float, z: float) -> float:
	if Paws.stage.is_valid(): return Paws.stage.call(x, z)
	var h := maxf(Land.height(x, z), _ice)
	if _under and h > _bed.y: h = minf(h, _bed.y + 0.25 + 0.9 * Vector2(x - _bed.x, z - _bed.z).length())
	return h

## In the cave: the floor under the trunk. At the foot of the rock the height of the floor goes up ten metres in one stride, into the rock: that is no ground, and it flung him up the wall.
var _under := false
var _bed := Vector3.ZERO
var _beds := PackedFloat32Array()      ## and under each joint
## Whether it lies in the cave, and on what: asked anew each time it leaves his shoulders. One felled in there and carried out was still kept from the cave's rock, and since there is no cave
## in a village it glid off his altar and through the grass, 3.6 m a second for as long as it had not come to rest (Robin, 2026-12-31: "it floats away into the village").
func _where(at: Vector3) -> void:
	_under = Cave.inside() and not Paws.stage.is_valid()
	_bed = Vector3(at.x, Land.height(at.x, at.z), at.z)
	for i in mini(_beds.size(), p.size()): _beds[i] = p[i].y

func _bedded() -> void:
	var at := p[_low]
	var way := Vector2(at.x - _bed.x, at.z - _bed.z).length()
	var h := Land.height(at.x, at.z)
	if h < _bed.y + 0.05 + 0.9 * way: _bed = Vector3(at.x, h, at.z)

# ---- the ice bears it; in water too deep to lie in it floats, half under, and goes up and down with the waves

const DRY := -1e9
const FLOATS := 0.05              ## so far under the water's face the trunk's joints come to rest; arms and legs hang a little lower
var afloat := false
var _ice := DRY                   ## the ice's face where it is
var _sea := DRY                   ## the water's
var _wet := false                 ## it has gone through the face of the water once
var _slept := 0.0                 ## how high the water stood when it came to rest
var _clear := 0.0                 ## and how much lower it could go before it lay on the ground

func _water() -> void:
	if Paws.stage.is_valid() or Cave.inside(): return
	var q := p[_low]
	_ice = Frost.top(q.x, q.z, q.y + 0.6)
	_sea = Sea.level(q.x, q.z) if _ice == DRY and (Land.height(q.x, q.z) < 0.6 or Land.fresh(q.x, q.z) != null) else DRY
	if not _wet and p[_top].y < _sea:
		_wet = true
		Bits.splash(p[_top].x, p[_top].z, 0.9)
		Snd.at("splash", p[_top], 0.7)

## At rest on the water: it rises and sinks with it, and rolls a little.
func _bob(dt: float) -> void:
	if not f.seen(): return
	var q := p[_low]
	var way := maxf((Sea.level(q.x, q.z) - _slept) * 0.85, -_clear)
	_lift = lerpf(_lift, way, 1.0 - exp(-5.0 * dt))
	t += dt
	var roll := Basis(Vector3(sin(home.origin.x * 7.0), 0, cos(home.origin.x * 7.0)), sin(t * 1.15) * 0.045) * Basis(Vector3.UP, sin(t * 0.31) * 0.06)
	f.global_transform = Transform3D(roll, q + Vector3(0, _lift, 0)) * Transform3D(Basis.IDENTITY, -q) * home
var _lift := 0.0

func _frame(two: Array) -> Quaternion:
	var x := (p[two[0]] - p[two[1]]).normalized()
	var u := p[_top] - p[_low]
	var y := (u - x * u.dot(x)).normalized()
	return Basis(x, y, x.cross(y)).orthonormalized().get_rotation_quaternion()

## How a beast's chest is turned, or its haunches, each by its own joints.
func _own_frame(front: bool) -> Quaternion:
	var z := p[J.neck] - p[J.chest] if front else p[J.hips] - (p[J.hL_up] + p[J.hR_up]) * 0.5
	var y := p[J.Bf] - p[J.Kf] if front else p[J.Bh] - p[J.Kh]
	z = z.normalized()
	y = (y - z * y.dot(z)).normalized()
	return Basis(y.cross(z), y, z).orthonormalized().get_rotation_quaternion()

## How a beast's head is turned.
func _face() -> Quaternion:
	var z := (p[_skull[1]] - p[_skull[0]]).normalized()
	var u := p[_skull[2]] - p[_skull[0]]
	var x := u.cross(z).normalized()
	return Basis(x, z.cross(x), z).orthonormalized().get_rotation_quaternion()

# ---------------------------------------------------------------- one frame

func place() -> Vector3:
	return p[_low]

## The body is taken up: from here on it lies in its owner's hands, as the movement of dying ends.
func end() -> void:
	on_him = null
	on = {}
	f.top_level = _loose
	if not _loose: f.transform = Transform3D(Basis.from_scale(Vector3.ONE * f.size), Vector3.ZERO)
	f.fall = null
	f.low.mix("death", 0.0, 1.0, 1000.0)
	f.low.act("death").set_part(1.0)
	f.sample()
	f.over = false
	f.write()

func tick(dt: float) -> void:
	f.pale(dt)
	if on_him:
		on_him.tick(dt)
		return
	if on: _dangle(1.0 - exp(-7.0 * dt))
	else:
		for i: int in limp.keys():      # let go, the hooves are its own again
			if i in _tails: continue
			limp[i][0] -= dt * 1.2
			if limp[i][0] <= 0.0: limp.erase(i)
		if _tails and not asleep: _tail_down(1.0 - exp(-6.0 * dt), smoothstep(0.1, 0.7, t))
	_fly(dt)
	if asleep:
		if afloat: _bob(dt)
		return
	t += dt
	_water()
	_round_it()
	# the movement of dying goes along with the body, and for a moment the body still holds to it
	f.low.mix("death", 0.0, dt, 16.0)
	f.low.act("death").set_part(t / (1.05 if kind == "man" else 0.75))
	f.low.advance(dt)
	f.sample()
	var tone := 0.018 * maxf(0.0, 1.0 - t / 0.55)
	var with := Vector3.ZERO
	if tone > 0.0:
		_bones()
		for i in p.size():
			if bone[i] >= 0: c[i] = P[bone[i]]
		with = Vector3(p[_low].x - c[_low].x, 0.0, p[_low].z - c[_low].z)
	_acc = minf(_acc + dt, 0.05)
	var n := 0
	while _acc >= STEP and n < 6:
		_acc -= STEP
		n += 1
		_step(tone, with)
	if _hit > 0.0:
		if _hit > 0.8:
			Snd.at("thud", p[_low], clampf(_hit * 0.28, 0.25, 1.0), 0.6 if kind == "bear" else 0.85)
			Bits.burst("dust", p[_low], 7, 0.7)
		_hit = -1.0
	var most := 0.0
	for i in p.size(): most = maxf(most, p[i].distance_squared_to(o[i]))
	_still = _still + dt if sqrt(most) / STEP < 0.12 and t > 0.8 else 0.0
	if _still > 0.3 or t > 5.0: _sleep(_sea)
	if f.seen() or asleep: _pose()

## The tail lies along the ground from where it grows out, each joint of it no higher than it must.
func _tail_down(rate: float, much: float) -> void:
	var S := f.S
	var at := p[J.hips] + _so_hips() * ((S.whole[_tails[0]].origin - S.whole[S.at.hips].origin) * size)
	for n in _tails.size():
		var i := _tails[n]
		var long: float = (S.whole[_tails[mini(n + 1, _tails.size() - 1)]].origin - S.whole[_tails[mini(n, _tails.size() - 2)]].origin).length() * size
		var way: Vector3 = limp[i][1] if limp.has(i) else G[i] * Vector3.UP
		var flat := Vector3(way.x, 0, way.z)
		if flat.length() < 0.2: flat += _so_hips() * Vector3(0, 0, -0.4) * Vector3(1, 0, 1)
		var bed := _ground(at.x + way.x * long, at.z + way.z * long)
		if _sea > DRY: bed = maxf(bed, _sea - 0.06)
		var down := clampf((bed + (0.05 if n == 0 else 0.035) * size - at.y) / long, -0.8, 0.5)
		var to := (flat.normalized() * sqrt(1.0 - down * down) + Vector3(0, down, 0)).normalized()
		limp[i] = [much, way, rate, to]
		at += way * long

## On a table the hooves hang as well, or lie out over the boards on his side: by the movement of dying one of them stood straight up in the air.
func _dangle(rate: float) -> void:
	for q: Array in _hoofs:
		if not limp.has(q[1]): limp[q[1]] = [0.0, G[q[1]] * Vector3.UP, rate]
		var l: Array = limp[q[1]]
		var at := p[q[0]]
		l.resize(4)
		l[0] = minf(0.92, l[0] + rate)
		l[2] = rate
		l[3] = (on.back * -1.0 + Vector3(0, -0.1, 0)).normalized() if at.y > on.top and _over_board(at, q[0]) else Vector3.DOWN

## It has come to rest, with the water so high.
func _sleep(sea: float) -> void:
	asleep = true
	_clear = 9.0
	for i in p.size(): _clear = minf(_clear, p[i].y - g[i])
	afloat = _sea > DRY and _clear > 0.03
	_slept = sea

## One that lies dead already when the game is opened: as it lay (`joints`, the `p` a save kept), or, when that is not known, fallen where it stands and come to rest, all at once and unseen.
static func lying(fig: Fig, joints := PackedVector3Array()) -> void:
	fig.now = "death"
	fig.low.mix("idle", 0.0, 1.0, 1000.0)
	fig.sample()
	fig.fall = Fall.new(fig, Vector3.ZERO, Vector3.ZERO, 0.0)
	fig.fall._rest(joints)

## One that died out of sight, by the movement of dying: from here on it is joints with weight, and lies as it lay.
static func of(fig: Fig) -> Fall:
	if fig.fall: return fig.fall
	fig.low.mix("idle", 0.0, 1.0, 1000.0)
	fig.sample()
	var F := Fall.new(fig, Vector3.ZERO, Vector3.ZERO, 0.0)
	fig.fall = F
	fig.now = "death"
	fig.low.mix("death", 0.0, 1.0, 1000.0)
	fig.low.act("death").set_part(1.0)
	fig.sample()
	F._bones()
	for i in F.p.size():
		var e: Array = F.W.P[i]
		var b: int = fig.S.at[e[3] if e.size() > 3 else e[0]]
		F.p[i] = F.P[b]
		if e.size() > 4: F.p[i] += (F.G[b] * F._q0[b].inverse()) * (F.home.basis.orthonormalized() * (e[4] as Vector3)) * F.size
	F.o = F.p.duplicate()
	if F.kind != "man": F._tame()
	F.t = 9.0
	F._hit = -1.0
	F._sleep(DRY)
	return F

## It comes to rest where it is at once, unseen.
func settle() -> void:
	for i in 420:
		if i % 4 == 0: _round_it()
		_step(0.0, Vector3.ZERO)
	_hit = -1.0
	o = p.duplicate()
	_sleep(DRY)
	_lay_down()

## At once as it will lie in the end.
func _lay_down() -> void:
	_pose()
	if not _tails or on or on_him: return
	for i in 4:
		_tail_down(1.0, 1.0)
		_pose()

func _rest(joints: PackedVector3Array) -> void:
	_wet = true
	_hit = -1.0
	var known := joints.size() == p.size()
	if known:
		p = joints.duplicate()
		o = p.duplicate()
		if kind != "man":      # one that lay with its legs over its back when the game was saved (until 2026-12-30) is put straight; any other lies just as it lay
			_tame()
			var off := 0.0
			for i in p.size(): off = maxf(off, p[i].distance_to(joints[i]))
			if off < 0.10: p = joints.duplicate()
			o = p.duplicate()
	_water()
	var n := 0
	while not known and n < 420:
		n += 1
		t += STEP
		if n % 4 == 1: _round_it()
		_step(0.0, Vector3.ZERO)
	for i in p.size(): g[i] = _ground(p[i].x, p[i].z) + r[i]
	o = p.duplicate()
	_sleep(p[_low].y + FLOATS if known and _sea > DRY else _sea)
	_lay_down()

## Whether a joint is over the boards of the table. The back is borne a little past the edge: it is broader than its joints; and the knees, or they would tremble on it.
func _over_board(b: Vector3, i: int) -> bool:
	var past := _past(i)
	var q := (b - (on.at as Vector3)).rotated(Vector3.UP, -float(on.a))
	return absf(q.x) < on.half.x + past and absf(q.z) < on.half.y + past

func _past(i: int) -> float: return 0.12 if core[i] else 0.08 if _knee.has(i) else 0.0

## The boards under a joint, or the ground. from: where it was. What has hung over the edge and swings in under the boards is not lifted onto them, or a dead leg would kick.
func _board(b: Vector3, i: int, from: Vector3) -> float:
	var borne: bool = b.y > on.top - 0.16 and _over_board(b, i) and (core[i] or from.y > on.top + r[i] * 0.6 and _over_board(from, i))
	return on.top if borne else _ground(b.x, b.z)

## What hangs over the table's edge stays outside it. to: the side it is to hang on, 1 or -1; 0: the nearest edge.
func _off_the_edge(joints: PackedVector3Array, i: int, to := 0.0) -> void:
	if core[i] or joints[i].y > on.top + r[i] * 0.6: return
	var past := _past(i) + 0.02
	var q := (joints[i] - (on.at as Vector3)).rotated(Vector3.UP, -float(on.a))
	var x: float = on.half.x + past - absf(q.x)
	var z: float = on.half.y + past - absf(q.z)
	if x <= 0.0 or z <= 0.0: return
	if to != 0.0: q.z = (on.half.y + past) * to
	elif x < z: q.x += x * signf(q.x)
	else: q.z += z * signf(q.z)
	q = q.rotated(Vector3.UP, on.a) + (on.at as Vector3)
	joints[i].x = q.x
	joints[i].z = q.z

func _step(tone: float, with: Vector3) -> void:
	const S2 := STEP * STEP
	slack = minf(1.0, slack + STEP * 1.8)
	if kind != "man":
		_beast_step()
		return
	# he comes to lie on his breast or his back, not on his knees
	if t > 0.2:
		var y := (p[_front[0]].y - p[_front[1]].y) / maxf(0.01, p[_front[0]].distance_to(p[_front[1]]))
		var e := maxf(0.0, 0.85 - absf(y)) * (1.0 if y >= 0.0 else -1.0) * 3.0 * S2
		p[_front[0]].y += e
		p[_hind[0]].y += e
		p[_front[1]].y -= e
		p[_hind[1]].y -= e
	var n := p.size()
	var down := Vector3(0, -11.5 * S2, 0)
	for i in n:
		var a := p[i]
		var b := a
		var under := clampf((_sea - (FLOATS if core[i] else FLOATS + 0.07) - a.y) / 0.12 + 1.0, 0.0, 1.5)      # 1 where the water carries it
		if under > 0.0: b += (a - o[i]) * 0.965 + down * (1.0 - under)
		else: b += (a - o[i]) * 0.997 + down
		o[i] = a
		if tone > 0.001 and bone[i] >= 0:
			var d := c[i] + with - b
			d.y *= 0.8
			b += d * tone
		p[i] = b
		var bed := _ground(b.x, b.z) + r[i]
		if _under:
			if bed > b.y: bed = minf(bed, maxf(_beds[i], b.y) + 0.02)      # a leg over a sudden edge is lifted, not thrown
			_beds[i] = bed
		g[i] = bed
	var ties := ta.size()
	var fars := fa.size()
	for k in ROUNDS:
		for q: Array in _prop:
			var much := 0.5 * clampf((q[3] - t) / 0.12, 0.0, 1.0)
			if much <= 0.01: continue
			var i: int = q[0]
			var j: int = q[1]
			var d := p[j] - p[i]
			var l := maxf(1e-6, d.length())
			d *= (l - q[2]) / l * much / (w[i] + w[j])
			p[i] += d * w[i]
			p[j] -= d * w[j]
		for m in ties:
			var i := ta[m]
			var j := tb[m]
			var a := p[i]
			var b := p[j]
			var d := b - a
			var l := d.length()
			if l < 1e-6: continue
			d *= (l - td[m]) / l
			if m >= _soft: d *= slack
			p[i] = a + d * tu[m]
			p[j] = b - d * tw[m]
		for m in fars:
			var i := fa[m]
			var j := fb[m]
			var d := p[j] - p[i]
			var l := d.length()
			if l >= fd[m] or l < 1e-6: continue
			d *= (l - fd[m]) / l
			p[i] += d * fu[m]
			p[j] -= d * fw[m]
		if k % 3 == 0 and _knees: _bend()
		for i in n:
			if p[i].y < g[i]:
				if k == 0 and _hit == 0.0 and core[i]: _hit = maxf(0.01, (o[i].y - p[i].y) / STEP)
				p[i].y = g[i]
	# what lies on the ground drags along it, and what is hard stays outside what is hard
	if _him:
		var m := 0.24 * clampf((t - 0.6) / 0.25, 0.0, 1.0)
		for i in n:
			var d := Vector2(p[i].x - _him[0], p[i].z - _him[1])
			var l := maxf(0.01, d.length())
			if l < m and p[i].y < _him[2]:
				p[i].x = _him[0] + d.x / l * m
				p[i].z = _him[1] + d.y / l * m
	for i in n:
		if p[i].y <= g[i] + 1e-5:
			var hold := 0.5 if t < 0.35 and foot[i] else 0.16
			var b := o[i]
			b.x += (p[i].x - b.x) * hold
			b.z += (p[i].z - b.z) * hold
			if b.y > p[i].y: b.y = p[i].y + (b.y - p[i].y) * 0.15
			elif _under and b.y < p[i].y - 0.012: b.y = p[i].y - 0.012
			o[i] = b
		for q: Array in _near:
			var dx: float = p[i].x - q[0]
			var dz: float = p[i].z - q[1]
			var m: float = q[2] + r[i] * 0.8
			var l := maxf(0.01, sqrt(dx * dx + dz * dz))
			if l < m and p[i].y < q[3]:
				p[i].x = q[0] + dx / l * m
				p[i].z = q[1] + dz / l * m
		if _walls: _off_walls(i)

## On a table the legs lie out from the belly, on his side: laid down there with a swing they would go on, over the body or under it, to the far one. And none stands in the air.
func legs_out() -> void:
	for q: Array in _out:
		var leg := p[q[0]] - p[q[1]]
		var by: Vector3 = on.back * -0.2 * maxf(0.0, leg.dot(on.back) + q[2]) + Vector3(0, -0.12 * maxf(0.0, leg.y), 0)
		p[q[0]] += by
		o[q[0]] += by

## What holds the joints of a chest knows only how far they are from one another, and a hard crash could turn it inside out, left for right: that is stopped halfway.
func right_way_out() -> void:
	for q: Array in _sides:
		var n := (p[q[2]] - p[q[3]]).cross(p[q[5]] - p[q[4]]).normalized()
		var short: float = q[6] * 0.5 - (p[q[0]] - p[q[1]]).dot(n)
		if short <= 0.0: continue
		n *= short * 0.5
		p[q[0]] += n
		o[q[0]] += n
		p[q[1]] -= n
		o[q[1]] -= n

## A knee bends one way.
func _bend() -> void:
	var z := _frame(_hind) * Vector3.BACK
	for q: Array in _knees:
		var e := p[q[1]] - (p[q[0]] + p[q[2]]) * 0.5
		var s := e.dot(z)
		if s >= 0.015: continue
		var j := (0.015 - s) * 0.35
		p[q[1]] += z * j
		p[q[0]] -= z * j * 0.4
		p[q[2]] -= z * j * 0.6

# ---------------------------------------------------------------- the bones where the joints are

## The bones as the figure has them now, in the world.
func _bones() -> void:
	var S := f.S
	off = f.offsets(off, size)
	off[S.root] = f.at * size
	var R := home.basis.orthonormalized().get_rotation_quaternion()
	P[0] = home.origin + R * off[0]
	G[0] = R * f.q[0]
	for i in range(1, S.own):
		var j := S.par[i]
		P[i] = P[j] + G[j] * off[i]
		G[i] = G[j] * f.q[i]

func _pose() -> void:
	var S := f.S
	_to.clear()
	var at := p[_low]
	if kind == "man":
		var top := _frame(_front) * _f0
		var low := _frame(_hind) * _h0
		var D := {S.at[W.trunk[0]]: top, S.at[W.hind[0]]: low}
		_to[S.at.Spine] = low.slerp(top, 0.33)
		_to[S.at.Spine1] = low.slerp(top, 0.67)
		_to[S.at[W.trunk[0]]] = top
		_to[S.at[W.hind[0]]] = low
		for e: Array in _turns:
			var by: Quaternion = D[e[3]]
			var d := (Quaternion(by * (e[4] as Vector3), (p[e[2]] - p[e[1]]).normalized()) * by).normalized()
			D[e[0]] = d
			_to[e[0]] = d
		_to[S.at.Neck] = top.slerp(_to[S.at.Head], 0.5)
		for i: int in _to: _to[i] = (_to[i] * _q0[i]).normalized()
	else: at = _its_bones()
	var R := home.basis.orthonormalized().get_rotation_quaternion()
	var q := f.q
	G[0] = R * q[0]
	var root := S.root
	if root > 0: f.at = G[0].inverse() * (at - home.origin - R * f.offsets(off, size)[0]) / size
	else: f.at = R.inverse() * (at - home.origin) / size
	for i in S.own:
		var by: Quaternion = G[S.par[i]] if S.par[i] >= 0 else R
		var turned := _to.has(i)
		if turned: G[i] = _to[i]
		elif i > 0: G[i] = by * q[i]
		else: continue
		if limp.has(i):
			var way := G[i] * Vector3.UP
			var l: Array = limp[i]
			var to: Vector3 = l[3] if l.size() > 3 else Vector3.DOWN
			l[1] = (l[1] as Vector3).lerp(way.slerp(to, l[0]) if way.dot(to) > -0.99 else to, l[2]).normalized()
			G[i] = (Quaternion(way, l[1]) * G[i]).normalized()
			turned = true
		if turned: q[i] = (by.inverse() * G[i]).normalized()
	f.over = false
	f.write()

## A beast's bones, turned as its joints are, into _to; gives back where its middle is. What it had of the movement it was struck in beside that goes over in a third of a second.
func _its_bones() -> Vector3:
	var S := f.S
	var left := 1.0 - smoothstep(0.0, 0.33, t - _since) if on_him == null else 0.0
	var trunk := [_so_chest(), _so_hips(), (_face() * _s0).normalized()]
	for m in 3:
		var i: int = S.at[["chest", "hips", "head"][m]]
		_to[i] = (((trunk[m] as Quaternion) * Quaternion.IDENTITY.slerp(_was_trunk[m], left)).normalized() if left > 0.0 else trunk[m] as Quaternion) * _way(i)
	for e: Array in _others:
		var turned := _middle(e[0])
		_to[e[0]] = ((turned * Quaternion.IDENTITY.slerp(e[1], left) if left > 0.0 else turned) * _way(e[0])).normalized()
	for i in 4:
		var three := _drawn(i, _ft[i])
		for m in 3:
			var turned: Quaternion = three[m]
			if left > 0.0: turned = turned * Quaternion.IDENTITY.slerp(_was_so[i][m], left)
			_to[_bones_of[i][m]] = (turned * _way(_bones_of[i][m])).normalized()
	return (p[_top] + p[_low]) * 0.5 + _middle(S.at.body) * _mid0.lerp(_mid, left)

# ---------------------------------------------------------------- what was in his hands goes its own way

func drop(where: String, going: Vector3) -> void:
	var m: Variant = f.held.get(where)
	if not m is MeshInstance3D: return
	var box: Vector3 = m.mesh.get_aabb().size
	var flat := int(box.x > 0.5) + int(box.y > 0.5) + int(box.z > 0.5) > 1
	var axis := box.min_axis_index() if flat else box.max_axis_index()
	var at: Transform3D = m.global_transform
	m.top_level = true
	m.global_transform = at
	_drops.append({"m": m, "v": Vector3(going.x * 0.8 + (randf() - 0.5) * 1.4, 1.2 + randf() * 1.1, going.z * 0.8 + (randf() - 0.5) * 1.4),
		"w": Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * (5.0 if flat else 9.0), "flat": flat, "axis": Vector3(int(axis == 0), int(axis == 1), int(axis == 2)),
		"half": box[box.max_axis_index()] / 2.0, "n": 0, "on": 0.0})

## They turn in the air and lie down flat.
func _fly(dt: float) -> void:
	for d: Dictionary in _drops:
		if d.on > 0.6 and not d.has("wet") or not is_instance_valid(d.m): continue
		var m: Node3D = d.m
		var at := m.global_transform.origin
		var B := m.global_transform.basis
		var ground := _ground(at.x, at.z) + (0.05 if d.flat else 0.03)
		if d.flat and _sea > DRY and Sea.level(at.x, at.z) > ground:      # a shield floats, iron goes to the bottom
			ground = Sea.level(at.x, at.z) + 0.01
			d.wet = true
		if d.on == 0.0:
			d.v.y -= 11.5 * dt
			var to_: Vector3 = at + d.v * dt
			for q: Array in Things.walls_near(at.x, at.z) if not Paws.stage.is_valid() else []:
				if at.y > q[5] or at.y < q[6] or not Things.through(at.x, at.z, to_.x, to_.z, q): continue
				d.v = Vector3(d.v.x * -0.25, d.v.y, d.v.z * -0.25)      # off the wall, and down
				to_ = Vector3(at.x, to_.y, at.z)
				break
			at = to_
			var turn: float = d.w.length()
			if turn > 0.01: B = Basis(d.w / turn, turn * dt) * B
			var u := (B * (d.axis as Vector3)).normalized()
			var low: float = d.half * (0.9 * sqrt(maxf(0.0, 1.0 - u.y * u.y)) if d.flat else 0.7 * absf(u.y))   # its lowest end
			if at.y - low < ground and d.v.y < 0.0:
				d.n += 1
				if d.n == 1: Snd.at("block" if d.flat else "thud", at, 0.35, 0.8 if d.flat else 1.6)
				d.v = Vector3(d.v.x * 0.5, d.v.y * -0.25, d.v.z * 0.5)
				d.w *= 0.45
				at.y = ground + low
				if d.n > 2: d.on = 0.001
		else:
			d.on += dt
			var e := 1.0 - exp(-14.0 * dt)
			var u := (B * (d.axis as Vector3)).normalized()
			var to := Vector3(0, -1.0 if u.y < 0.0 else 1.0, 0) if d.flat else Vector3(u.x, 0, u.z).normalized()
			if to.length_squared() > 0.5: B = Basis(Quaternion.IDENTITY.slerp(Quaternion(u, to), e)) * B
			at.y += (ground - at.y) * e
		m.global_transform = Transform3D(B, at)

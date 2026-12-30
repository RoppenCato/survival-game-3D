class_name Fall
extends RefCounted
## How they fall. From the moment of the death blow the body is a set of joints with weight, held together by its bones: it goes on the way it ran and the way the blow threw it,
## the legs give, it meets the ground where the ground is, rolls, and comes to rest however it comes to rest, so no two fall alike. For the first half second the muscles still hold
## a little toward the movement of dying, and then let go. What a man held falls out of his hands.
##
## Made by `fig.die(from, force, going)`; whoever owns the figure calls `fig.fall.tick(dt)` once a frame until `asleep`, and `fig.fall.end()` before the body is carried off.
## The figure stands loose from its owner meanwhile (top_level); `place()` is where it lies.
## Taken up it goes on being the same joints (`on_him`, src/borne.gd), and so it does on a table (`on`): it is never a board.

const STEP := 1.0 / 120.0
const ROUNDS := 7                 ## how often in a step the bones pull the joints together
const ROLL := {"wolf": 26.0, "deer": 26.0, "reindeer": 28.0, "boar": 48.0, "bear": 26.0}   ## how hard a beast rolls over onto its side: a boar is broad and its legs short
const FAR := 60.0

## joints: [name, how thick there, weight, the bone when it has another name, a point off it (in the body's own directions)]
static var HOW := {"man": _man(), "wolf": _beast(0.10, 0.20, 1.2, [0.21, 0.26, 0.13, 0.34], 0.14), "deer": _beast(0.075, 0.2, 1.05, [0.23, 0.33, 0.15, 0.24], 0.52), "reindeer": _beast(0.088, 0.2, 1.05, [0.235, 0.38, 0.17, 0.34], 0.42),
	"boar": _beast(0.07, 0.3, 0.9, [0.25, 0.28, 0.20, 0.27], 0.14), "bear": _beast(0.10, 0.38, 1.5, [0.36, 0.32, 0.25, 0.28], 0.18)}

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
		"least": [], "legs": [], "turn": [], "apart": [["fL_lo", "fR_lo", wide * 0.8], ["fL_ft", "fR_ft", wide * 0.6], ["hL_lo", "hR_lo", wide * 0.8], ["hL_ft", "hR_ft", wide * 0.6]]}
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
	_under = Cave.inside() and not Paws.stage.is_valid()
	_bed = Vector3(home.origin.x, Land.height(home.origin.x, home.origin.z), home.origin.z)
	_bones()
	for i in S.own: _q0.append(G[i])
	var turned := home.basis.orthonormalized().get_rotation_quaternion()
	for e: Array in W.P:
		var on: String = e[3] if e.size() > 3 else e[0]
		if not S.at.has(on): continue
		var at := P[S.at[on]]
		if e[0] == "Crown": at += (at - P[S.at.Neck]).normalized() * 0.14 * size
		elif e.size() > 4: at += turned * (e[4] as Vector3) * size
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
	_throw(going, blow, k)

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
		for i: int in limp.keys():      # let go, hooves and tail are its own again
			limp[i][0] -= dt * 1.2
			if limp[i][0] <= 0.0: limp.erase(i)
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
	_pose()

func _rest(joints: PackedVector3Array) -> void:
	_wet = true
	_hit = -1.0
	var known := joints.size() == p.size()
	if known: p = joints.duplicate()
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
	_pose()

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
	# it comes to lie on its side, not on its back or its knees
	if t > 0.2:
		var y := (p[_front[0]].y - p[_front[1]].y) / maxf(0.01, p[_front[0]].distance_to(p[_front[1]]))
		var e := 0.0
		if kind == "man": e = maxf(0.0, 0.85 - absf(y)) * (1.0 if y >= 0.0 else -1.0) * 3.0 * S2
		else: e = clampf(0.93 - y * _over, 0.0, 1.0) * _over * ROLL[kind] * minf(1.0, (t - 0.2) / 0.25) * clampf((3.0 - t) / 0.6, 0.0, 1.0) * S2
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
		else: b += (a - o[i]) * (0.97 if on and not core[i] else 0.997) + down      # what hangs from a table swings out once, and hangs
		o[i] = a
		if tone > 0.001 and bone[i] >= 0:
			var d := c[i] + with - b
			d.y *= 0.8
			b += d * tone
		p[i] = b
		var bed := (_board(b, i, a) if on else _ground(b.x, b.z)) + r[i]
		if _under and not on:
			if bed > b.y: bed = minf(bed, maxf(_beds[i], b.y) + 0.02)      # a leg over a sudden edge is lifted, not thrown
			_beds[i] = bed
		g[i] = bed
	var stands := clampf((1.3 - t) / 0.5, 0.0, 1.0)
	if not on and stands > 0.0:      # on the way down what is under the lowest joint has the ground to stand on too: without it the legs went into the earth to the hock
		for q: Array in _hoofs:
			var way: Vector3 = (p[q[0]] - p[q[2]]).normalized()
			var down_to: float = (Quaternion(q[5], way) * (q[4] as Vector3)).y * q[3] if way.dot(q[5]) > -0.99 else 0.0
			g[q[0]] += maxf(0.0, -down_to - r[q[0]]) * stands
	if kind != "man": right_way_out()
	if on: legs_out()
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
			if m >= _soft: d *= slack * 0.2 if on and m > _soft + 4 else slack      # on a table its head hangs over the edge, or lies on the boards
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
	if on:      # the legs that hang over a table's edge do not draw it off: the back as a whole stays where it lies
		var all := Vector3.ZERO
		var m := 0
		for i in n:
			if not core[i]: continue
			all += p[i] - o[i]
			m += 1
		all = Vector3(all.x, 0, all.z) / m
		if all.length() < 0.006:
			for i in n:
				if core[i]: p[i] -= all
	for i in n:
		if on: _off_the_edge(p, i, on.his if _leg.has(i) else 0.0)
		if p[i].y <= g[i] + 1e-5:
			var hold := 0.5 if t < 0.35 and foot[i] else 0.16
			var b := o[i]
			b.x += (p[i].x - b.x) * hold
			b.z += (p[i].z - b.z) * hold
			if on: b.y = p[i].y
			elif b.y > p[i].y: b.y = p[i].y + (b.y - p[i].y) * 0.15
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
		if _walls and not on: _off_walls(i)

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

## A hoof that would point into the ground is turned until it lies on it.
func _on_the_ground() -> void:
	for h: Array in _hoofs:
		var i: int = h[1]
		var way := G[i] * Vector3.UP
		var from := p[h[0]]
		var least: float = (_ground(from.x + way.x * h[3], from.z + way.z * h[3]) + 0.02 - from.y) / h[3]
		if way.y >= least or least > 0.9: continue
		var flat := Vector2(way.x, way.z)
		if flat.length() < 0.05: continue
		flat = flat.normalized() * sqrt(maxf(0.0, 1.0 - least * least))
		G[i] = (Quaternion(way, Vector3(flat.x, maxf(-1.0, least), flat.y).normalized()) * G[i]).normalized()
		f.q[i] = (G[f.S.par[i]].inverse() * G[i]).normalized()

func _pose() -> void:
	var S := f.S
	var top := _frame(_front) * _f0
	var low := _frame(_hind) * _h0
	if bent > 0.0:
		top = top.slerp(_own_frame(true) * _f1, bent)
		low = low.slerp(_own_frame(false) * _h1, bent)
	var D := {S.at[W.trunk[0]]: top, S.at[W.hind[0]]: low}
	_to.clear()
	var at := p[_low]
	if W.has("body"):
		var m := top.slerp(low, 0.5)
		_to[S.root] = m
		at = (p[_top] + p[_low]) * 0.5 + m * _mid
	else:
		_to[S.at.Spine] = low.slerp(top, 0.33)
		_to[S.at.Spine1] = low.slerp(top, 0.67)
	_to[S.at[W.trunk[0]]] = top
	_to[S.at[W.hind[0]]] = low
	for e: Array in _turns:
		var by: Quaternion = D[e[3]]
		var d := (Quaternion(by * (e[4] as Vector3), (p[e[2]] - p[e[1]]).normalized()) * by).normalized()
		D[e[0]] = d
		_to[e[0]] = d
	if kind == "man": _to[S.at.Neck] = top.slerp(_to[S.at.Head], 0.5)
	else:
		var head := _face() * _s0
		_to[S.at.head] = head
		_to[S.at.neck] = (_to[S.at.neck] as Quaternion).slerp(head, 0.3)
	var R := home.basis.orthonormalized().get_rotation_quaternion()
	var q := f.q
	G[0] = R * q[0]
	var root := S.root
	if root > 0: f.at = G[0].inverse() * (at - home.origin - R * f.offsets(off, size)[0]) / size
	else: f.at = R.inverse() * (at - home.origin) / size
	for i in S.own:
		var by: Quaternion = G[S.par[i]] if S.par[i] >= 0 else R
		if _to.has(i):
			G[i] = (_to[i] * _q0[i]).normalized()
			q[i] = (by.inverse() * G[i]).normalized()
		elif i > 0:
			G[i] = by * q[i]
			if limp.has(i):
				var way := G[i] * Vector3.UP
				var l: Array = limp[i]
				var to: Vector3 = l[3] if l.size() > 3 else Vector3.DOWN
				l[1] = (l[1] as Vector3).lerp(way.slerp(to, l[0]) if way.dot(to) > -0.99 else to, l[2]).normalized()
				G[i] = (Quaternion(way, l[1]) * G[i]).normalized()
				q[i] = (by.inverse() * G[i]).normalized()
	if not on and not on_him: _on_the_ground()
	for h: Array in _hoofs:
		h[4] = G[h[1]] * Vector3.UP
		h[5] = (p[h[0]] - p[h[2]]).normalized()
	f.over = false
	f.write()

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

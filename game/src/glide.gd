class_name Glide
extends RefCounted
## A figure between two of its poses (Robin, 2026-12-31: people further away "seem to be a lot lower" in frame rate, "making me a bit nauseous to look at").
## Who is some way off is not worked out anew in every picture, only some ten to fifty times a second (`every`). Each such pose is made for the moment the next one is due, and in every picture between
## the limbs are that much further on their way to it: nothing stands still between two poses, and nothing comes late. Where he is and which way he faces is his owner's, new in every picture.
##
##   q.due += dt
##   q.every = Glide.eased(q.every, Glide.every(Glide.off(fig)), dt)
##   if q.due < q.every: man.glide(dt, place, yaw)                    # between two
##   else: man.paces(q.every, dt); Man.worker(q, q.due, ...)          # a pose of its own, and on the way to it

const NEAR := 11.0               ## so near the eye everybody is posed in every picture,
const FULL := 24.0               ## and from here on as seldom as `every` says
const SLOW := 0.009              ## seconds from one pose to the next, times the root of the metres: what a limb's way is then off its curve stays under a third of a pixel (3440 by 1440)
const MOST := 0.10

var f: Fig
var a: Array[Quaternion] = []    ## each bone as he was shown when the last pose was made,
var c: Array[Quaternion] = []    ## and what is between that and how it has him
var go := PackedInt32Array()     ## the bones that are on the way: who stands about moves two or three
var pa := {}                     ## the bones that go from their places (the hips, a grazing neck): the same of them
var pb := {}
var ha := {}                     ## and what hangs on him: his hands' things
var hn: Array[Node3D] = []
var hb: Array[Transform3D] = []
var hc: Array[Transform3D] = []
var swings := true               ## his hair and his cloak move as well; far off they do not
var u := 1.0                     ## how far on the way, 0 to 1
var long := 0.0                  ## and how many seconds it takes
var off := 0.0                   ## (whoever has the figure may keep a number here: from, to)
var to := 0.0

func _init(fig: Fig) -> void: f = fig

## How far off somebody seems, in metres: a narrow lens brings him nearer, and one who is large is seen as well as one nearer by.
static func far(fig: Fig, at: Vector3) -> float: return Fig.eye.distance_to(at) * Fig.lens / maxf(0.5, fig.size)

## So many seconds from one pose to the next for one so far off: by how large he is in the picture.
static func every(d: float) -> float:
	return 0.0 if d < NEAR else minf(MOST, SLOW * sqrt(d) * smoothstep(NEAR, FULL, d))

## Never at once from one to the other: the poses would leap by that much.
static func eased(was: float, want: float, dt: float) -> float: return move_toward(was, want, dt * 0.4)

## Before the new pose: from how he is shown now.
func from_here() -> void:
	var sk := f.sk
	var n := sk.get_bone_count() if swings else f.S.own
	if a.size() != n:
		a.resize(n)
		c.resize(n)
	for i in n: a[i] = sk.get_bone_pose_rotation(i)
	pa.clear()
	pa[f.S.root] = sk.get_bone_pose_position(f.S.root)
	for i: int in f._moved: pa[i] = sk.get_bone_pose_position(i)
	ha.clear()
	for k: String in f.grip: ha[k] = (f.grip[k] as Node3D).transform

## After it: `ahead` seconds from now he has it; dt: this picture's own share of the way.
func to_here(ahead: float, dt: float) -> void:
	long = ahead + dt
	u = 0.0
	var sk := f.sk
	# what turns so little that nobody can see it, a tenth of a pixel at an arm's length, has it at once
	var fine := 1e-4 * Fig.eye.distance_to(f.global_position)
	var least := 1.0 - minf(1e-4, fine * fine * 0.125)
	go.clear()
	for i in a.size():
		var to_ := sk.get_bone_pose_rotation(i)
		var alike := a[i].dot(to_)
		if absf(alike) >= least: continue
		c[i] = to_ - a[i] if alike > 0.0 else -to_ - a[i]
		go.append(i)
	pb.clear()
	for i: int in f._moved: if not pa.has(i): pa[i] = sk.get_bone_pose_position(i)
	for i: int in pa:
		var to_ := sk.get_bone_pose_position(i)
		if to_.distance_to(pa[i]) > fine: pb[i] = to_
	hn.clear()
	hb.clear()
	hc.clear()
	for k: String in f.grip:
		var n: Node3D = f.grip[k]
		if not ha.has(k) or n.transform.is_equal_approx(ha[k]): continue
		hn.append(n)
		hb.append(ha[k])
		hc.append(n.transform)
	if go.is_empty() and pb.is_empty() and hn.is_empty() and absf(to - off) < 0.001: u = 1.0      # he stands still
	else: on(dt)

## He is as the pose has him: no way to go.
func there() -> void:
	u = 1.0
	go.clear()

## One picture further on the way. Straight from the one turning to the other and not round (the bones take a turning of any length for what it is): over so short a way it is the same, at a quarter of the cost.
func on(dt: float) -> void:
	if u >= 1.0: return
	u = minf(1.0, u + dt / long) if long > 0.0 else 1.0
	var sk := f.sk
	var from := a
	var way := c
	var k := u
	for i in go: sk.set_bone_pose_rotation(i, from[i] + way[i] * k)
	for i: int in pb: sk.set_bone_pose_position(i, (pa[i] as Vector3).lerp(pb[i], k))
	for i in hn.size(): hn[i].transform = hb[i].interpolate_with(hc[i], k)

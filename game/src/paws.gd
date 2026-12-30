class_name Paws
extends RefCounted
## The beasts' bodies over their movements. The movements give the legs their gait; here a paw that is on the ground stays where it was put until the movement lifts it, and is
## lifted and set anew when the beast turns or is shoved out over it; the spine bends into a turn, the head looks at what matters, the weight goes back and forward as it starts
## and stops and gives as it lands, a blow goes through the chest and the neck and not through the whole beast as through a board, and the tail, the ears and the breath go on by
## themselves. Everything here is in the world: metres, y up.
##
##   var P := Paws.of(fig)
##   P.gait("walk", speed, dt)                # its steps, one clock for walk, trot and run: puts those movements where they should be
##   ... fig.low.mix("walk", 0.0, dt, 9.0); fig.low.advance(dt); fig.sample()
##   Paws.beast(b, dt, hero)                  # what it is about, laid on it (b: one of src/foe.gd), or P.ask(), its fields and P.after(dt)
##   fig.write()

const NEAR := 42.0          ## so far off it goes by its movements alone
const GAITS := ["walk", "trot", "run", "gallop"]
## Whose shoulders glide as it goes: where those bones are is found between the poses too (_between, smooth).
const GLIDES := ["cat"]

class Leg:
	var up := 0             ## the bones: the uppermost, the one under it, the foot, the toe
	var lo := 0
	var ft := 0
	var end := 0
	var g := 0              ## the legs that go together
	var long := 0.5         ## metres from its top to its foot
	var p := Vector3.ZERO   ## where it stands
	var o := Vector3.ZERO   ## and how far that is from where the movement has it
	var c := Vector3.ZERO   ## which is here,
	var h := 0.0            ## so high over the ground it runs on
	var low := 0.0          ## (as it stands idle)
	var foot := Vector3.ZERO
	var turn := Quaternion.IDENTITY
	var on := false
	var t := -1.0           ## a step it takes: seconds into it, or -1
	var dur := 0.2
	var from := Vector3.ZERO
	var high := 0.0
	var lift := 0.0

static var stage := Callable()      ## the ground of the tests, instead of the land

var f: Fig
var s := 1.0                        ## how large it is
var firm := 1.0                     ## how little a blow moves it: 1 a common beast, less a great one
var par: PackedInt32Array
var G: Array[Quaternion] = []
var P := PackedVector3Array()
var off := PackedVector3Array()     ## each bone's place against its parent, in metres
var legs: Array[Leg] = []
var body := -1
var chest := -1
var hips := -1
var neck := -1
var head := -1
var jaw := -1
var ear_l := -1
var ear_r := -1
var tail := -1
var tail2 := -1
var tails := PackedInt32Array()     ## what more joints it has after those two
var clear := 0.03                   ## a paw so high, in the figure's own metres, is off the ground: a third of what its walk lifts it
var glides := false
var head0 := Quaternion.IDENTITY
var under_neck := PackedInt32Array()
var step: Dictionary                ## of each gait: how fast the ground goes under a standing paw (v), where in it the first leg is furthest forward (ph), how long it is (t)

# ---- what is asked of it this frame
var pos := Vector3.ZERO
var yaw := 0.0
var v := 0.0
var floor_at := Callable()
var look: Variant = null            ## a place, or nothing
var crouch := 0.0                   ## a part of its leg
var stalk := 0.0                    ## the neck lowered
var breath := 1.0
var open := 0.0                     ## the jaw
var ears := 0.0                     ## 1 forward, -1 laid back
var raised := 0.0                   ## the tail
var free := false                   ## its paws are not held: it leaps
var shoved := false
var swing := 0.0                    ## the head thrown from side to side, in radians
var butt := 0.0                     ## its antlers down before it, 0 to 1 (a stag at bay)
var _butt := 0.0
var bow := 0.0                      ## its fore end down and its weight back, 0 to 1
var scrape := false                 ## it scrapes the ground with a forefoot
var hackles := 0.0                  ## its bristles up, 0 to 1

# ---- what goes on in it
var phase := 0.0
var t := randf() * 50.0
var nose := 3.0
var _yaw := NAN
var _at := Vector3(NAN, 0, 0)
var _w := 0.0
var _v := 0.0
var _push := 0.0
var _jolt := Vector3.ZERO
var _jolt_v := Vector3.ZERO
var _dy := 0.0
var _dv := 0.0
var _low := 0.0
var _seeing := 0.0
var _tx := 0.0
var _ty := 0.0
var _lx := 0.0
var _ly := 0.0
var _stalk := 0.0
var _ear := 0.0
var _flick := 0.0
var _left := false
var _tail := 0.0
var _tail_v := 0.0
var _tail_up := 0.0
var _late := PackedFloat32Array()
var _bow := 0.0
var _swing := 0.0
var _swing_t := 0.0
var _scrape_t := -1.0
var _up := 0.0

static func of(fig: Fig) -> Paws:
	return fig.paws if fig.paws else Paws.new(fig)

func _init(fig: Fig) -> void:
	f = fig
	f.paws = self
	s = absf(f.global_basis.determinant()) ** (1.0 / 3.0)
	var S := f.S
	par = S.par
	G.resize(S.own)
	P.resize(S.own)
	off.resize(S.own)
	for i in S.own: off[i] = S.rest[i].origin * s
	var at := func(n: String) -> int: return S.at.get(n, -1)
	body = at.call("body")
	chest = at.call("chest")
	hips = at.call("hips")
	neck = at.call("neck")
	head = at.call("head")
	jaw = at.call("jaw")
	ear_l = at.call("earL")
	ear_r = at.call("earR")
	tail = at.call("tail")
	tail2 = at.call("tail2")
	while S.at.has("tail%d" % (tails.size() + 3)): tails.append(S.at["tail%d" % (tails.size() + 3)])
	_late.resize(tails.size())
	glides = GLIDES.has(S.name)
	if head >= 0: head0 = S.whole[head].basis.get_rotation_quaternion().inverse()
	for i in range(neck + 1, S.own):
		var j := i
		while j > neck: j = par[j]
		if j == neck and neck >= 0: under_neck.append(i)
	step = _read(S)
	clear = step.clear
	var hen := not S.at.has("fL_up")
	for n: Array in [["fL", 0], ["hR", 0], ["fR", 1], ["hL", 1]]:
		if not S.at.has(n[0] + "_up"): continue
		var L := Leg.new()
		L.up = S.at[n[0] + "_up"]
		L.lo = S.at[n[0] + "_lo"]
		L.ft = S.at[n[0] + "_ft"]
		L.end = S.at.get(n[0] + "_to", L.ft)
		L.g = legs.size() if hen else int(n[1])
		L.long = off[L.lo].length() + off[L.ft].length()
		L.low = step.low[legs.size()]
		legs.append(L)

static var _known := {}
## What each movement does with the feet, read out of it once: the pace it was made for (v), between its poses, for a run has only 12 of them. Read at the nearest pose it came out 1.3 to 3.6 times too
## quick, and the legs went round so much too slowly: paws dragged, set anew in haste, steps left out (2026-12-29; docs/state/models.md, "How a beast treads"). v is to be what tools/sculpt/tread.py says of the .glb.
static func _read(S: Fig.Src) -> Dictionary:
	if _known.has(S.name): return _known[S.name]
	var ends := PackedInt32Array()
	for n: String in ["fL", "hR", "fR", "hL"]:
		if S.at.has(n + "_up"): ends.append(S.at.get(n + "_to", S.at[n + "_ft"]))
	var o := {"low": PackedFloat32Array(), "clear": 0.03}
	var leg := 0.45
	for n: String in ["hL", "hR"]:
		if S.at.has(n + "_up"): leg = S.rest[S.at[n + "_lo"]].origin.length() + S.rest[S.at[n + "_ft"]].origin.length()
	const N := 40
	var g: Array[Transform3D] = []
	g.resize(S.own)
	for n: String in ["idle"] + GAITS:
		if not S.clips.has(n): continue
		var c: Fig.Clip = S.clips[n]
		var way: Array[PackedVector2Array] = []
		for e in ends: way.append(PackedVector2Array())
		for i in N:
			var u := i / float(N) * (c.n - 1)
			var j := mini(int(u), c.n - 1)
			var k := mini(j + 1, c.n - 1)
			u -= j
			for b in S.own:
				var r := c.q[j * S.own + b]
				var r2 := c.q[k * S.own + b]
				r = r.lerp(r2 if r.dot(r2) >= 0.0 else -r2, u)
				var m := Transform3D(Basis(Quaternion(r.x, r.y, r.z, r.w).normalized()), c.p[j].lerp(c.p[k], u) if b == S.root else c.more[b][j].lerp(c.more[b][k], u) if c.more.has(b) else S.rest[b].origin)
				g[b] = g[S.par[b]] * m if S.par[b] >= 0 else m
			for e in ends.size(): way[e].append(Vector2(g[ends[e]].origin.y, g[ends[e]].origin.z))
		if n == "idle":
			for w in way:
				var least := 1e9
				for q in w: least = minf(least, q.x)
				o.low.append(least)
			continue
		var each := PackedFloat32Array()
		var lifts := 1e9
		var best := 0
		for e in ends.size():
			var w := way[e]
			var least := 1e9
			var most := -1e9
			for q in w:
				least = minf(least, q.x)
				most = maxf(most, q.x)
			lifts = minf(lifts, most - least)
			var stands := maxf(least, o.low[e] - 0.01) + 0.012 * leg
			for i in N:
				var r := w[(i + 1) % N]
				if w[i].x < stands and r.x < stands and r.y < w[i].y:
					each.append((w[i].y - r.y) * N / c.t)
				if e == 0 and w[i].y > w[best].y: best = i
		each.sort()      # the middle one: as it comes down and as it leaves a paw is slower, and that is not its pace
		o[n] = {"v": each[each.size() / 2] if each else 1.0, "ph": best / float(N), "t": c.t}
		if n == "walk": o.clear = clampf(lifts * 0.33, 0.006, 0.055)
	_known[S.name] = o
	return o

# ---------------------------------------------------------------- its steps

## The gaits share one clock, so that no leg jumps from a walk to a run; how fast a movement must go to keep up with the ground is known from the movement itself.
func gait(n: String, speed: float, dt: float) -> void:
	if not step.has(n): return
	var most := 2.4 / float(step[n].t) if n == "walk" or n == "trot" else 6.0      # rounds a second; how long the clip of a run lasts says nothing, it may be laid out in many poses
	phase = fposmod(phase + clampf(speed / (float(step[n].v) * s * float(step[n].t)), -most, most) * dt, 1.0)
	f.low.act(n).rate = 0.0
	for x in f.low.live:
		if step.has(x.clip.name): x.set_part(fposmod(phase + float(step[x.clip.name].ph), 1.0))
	f.low.act(n).set_part(fposmod(phase + float(step[n].ph), 1.0))

## A blow from somewhere goes through it: x, z the way it was struck.
func knock(x: float, z: float, k := 1.0) -> void:
	var d := f.global_basis.orthonormalized().inverse() * Vector3(x, 0, z).normalized()
	_jolt_v = Vector3(d.z * 3.0 * k, -d.x * 5.0 * k, -d.x * 3.4 * k)
	if legs: _dv -= 0.55 * k * legs[0].long

## The paws let go: it leaps, it is carried, it has fallen, it was out of sight.
func loose() -> void:
	for L in legs:
		L.on = false
		L.t = -1.0
		L.o = Vector3.ZERO
	_yaw = NAN

func ask() -> void:
	floor_at = Callable()
	look = null
	crouch = 0.0
	stalk = 0.0
	breath = 1.0
	open = 0.0
	ears = 0.0
	raised = 0.0
	free = false
	shoved = false
	swing = 0.0
	bow = 0.0
	butt = 0.0
	scrape = false
	hackles = 0.0

# ---------------------------------------------------------------- one frame, between fig.sample() and fig.write()

func _bones(a: int, b: int) -> void:
	for i in range(a, b):
		var j := par[i]
		P[i] = P[j] + G[j] * off[i]
		G[i] = G[j] * f.q[i]

func after(dt: float) -> void:
	t += dt
	var D := maxf(dt, 1e-4)
	var st := minf(0.033, dt)
	var R := f.global_basis.orthonormalized().get_rotation_quaternion()
	var o := f.global_position
	var side := R * Vector3.RIGHT
	var up := R * Vector3.UP
	var fwd := R * Vector3.BACK
	var long := legs[0].long if legs else 0.5
	if is_nan(_yaw): _yaw = yaw
	var turned := clampf(wrapf(yaw - _yaw, -PI, PI) / D, -7.0, 7.0)
	_yaw = yaw
	_w = Hero.toward(_w, turned, 9.0, dt)
	_push = Hero.toward(_push, clampf((v - _v) / D, -30.0, 30.0), 8.0, dt)
	_v = v
	# where the movement has it all
	var n := G.size()
	off = f.offsets(off, s)
	if glides:
		var m := _between()
		for i: int in m: off[i] = m[i] * s
	off[body] = f.at * s
	P[0] = o + R * off[0] if body != 0 else o + R * off[body]
	G[0] = R * f.q[0]
	_bones(1, n)
	var Ri := R.inverse()
	for L in legs:
		L.c = P[L.end]
		L.h = (Ri * (L.c - o)).y / s - L.low
		L.foot = P[L.ft] - L.c
		L.turn = G[L.ft]
	# the trunk
	_jolt_v = (_jolt_v - _jolt * 240.0 * st) * exp(-14.0 * st)
	_jolt += _jolt_v * st
	_dv += (-_dy * 190.0 - _dv * 16.0) * st
	_dy = clampf(_dy + _dv * st, -0.16 * long / 0.45, 0.05 * long / 0.45)
	_low = Hero.toward(_low, crouch, 8.0, dt)
	var br := sin(t * 2.1 * breath)
	P[body].y += _dy - _low * long + br * 0.004 * long * breath
	_bow = Hero.toward(_bow, bow, 9.0, dt)
	if _bow > 0.002:
		var rock := sin(_scrape_t / SCRAPE * TAU) if _scrape_t >= 0.0 else 0.0
		P[body] += (fwd * (-0.13 + 0.05 * rock) - up * 0.10) * _bow * long
		G[body] = Quaternion(side, 0.17 * _bow) * G[body]
	var bend := clampf(_w * 0.10, -0.30, 0.30)
	G[body] = Quaternion(fwd, clampf(-_w * absf(v) * 0.014, -0.16, 0.16) + _jolt.z * 0.6) * Quaternion(side, clampf(-_push * 0.006, -0.10, 0.12) + _jolt.x * 0.35) * G[body]
	_bones(body + 1, chest + 1)
	G[chest] = Quaternion(side, _jolt.x * 0.4 - br * 0.008 * breath) * Quaternion(up, bend * 0.55 + _jolt.y * 0.5) * G[chest]
	_bones(chest + 1, hips + 1)
	G[hips] = Quaternion(up, -bend * 0.55) * G[hips]
	_bones(hips + 1, n)
	if neck >= 0 and head >= 0: _head(dt, Ri, side, up, fwd)
	if tail >= 0: _wag(dt, st, side, up)
	_bristle(dt)
	_legs(dt)
	# and back into the figure
	var q := f.q
	f.at = (G[par[body]].inverse() * (P[body] - P[par[body]])) / s if body > 0 else Ri * (P[0] - o) / s
	for i in range(maxi(1, body), n): q[i] = (G[par[i]].inverse() * G[i]).normalized()

## Where the bones are that move from their places (its shoulders, that glide and rise as it goes), between the poses too: Fig._shift knows them thirty times a second.
func _between() -> Dictionary:
	var o := {}
	for x in f.low.live:
		for i: int in x.clip.more:
			var u := clampf(x.t * 30.0, 0.0, x.clip.n - 1.0)
			var j := mini(int(u), maxi(0, x.clip.n - 2))
			var a: PackedVector3Array = x.clip.more[i]
			o[i] = o.get(i, f.S.rest[i].origin) + (a[j].lerp(a[mini(j + 1, x.clip.n - 1)], u - j) - f.S.rest[i].origin) * x.w
	return o

## After fig.write(), for those in GLIDES.
func smooth() -> void:
	var m := _between()
	for i: int in m: f.sk.set_bone_pose_position(i, m[i])

## The neck and the head: at what it watches, else into the turn it makes. The ears stand up and forward at what it hears and lie flat in anger; now and then one flicks.
func _head(dt: float, Ri: Quaternion, side: Vector3, up: Vector3, fwd: Vector3) -> void:
	var h := Ri * ((G[head] * head0) * Vector3.BACK)
	var cy := atan2(h.x, h.z)
	var cp := asin(clampf(h.y, -1.0, 1.0))
	_seeing = Hero.toward(_seeing, 0.0 if look == null else 1.0, 4.0 if look == null else 7.0, dt)
	if look != null:
		var to: Vector3 = Ri * ((look as Vector3) - P[head])
		var a := atan2(to.x, to.z)
		_tx = 0.0 if absf(a) > 2.3 else clampf(a, -1.15, 1.15)
		_ty = clampf(atan2(to.y, Vector2(to.x, to.z).length()), -0.7, 0.5)
	_lx = Hero.toward(_lx, clampf(_tx - cy, -1.3, 1.3) * _seeing + _w * 0.09 * (1.0 - _seeing), 10.0, dt)
	_ly = Hero.toward(_ly, clampf(_ty - cp, -0.9, 0.9) * _seeing * 0.85, 9.0, dt)
	_stalk = Hero.toward(_stalk, stalk, 7.0, dt)
	G[neck] = Quaternion(side, -_ly * 0.4 + _stalk * 0.55 + _jolt.x * 0.7) * Quaternion(up, _lx * 0.5 + _jolt.y * 0.6) * G[neck]
	_butt = Hero.toward(_butt, butt, 8.0, dt)
	if _butt > 0.002: G[neck] = Quaternion(side, _butt * 0.95) * G[neck]
	_swing = Hero.toward(_swing, swing, 12.0, dt)
	if absf(_swing) > 0.002: G[neck] = Quaternion(up, _swing * 0.55) * Quaternion(fwd, _swing * 0.35) * G[neck]
	for i in under_neck:
		var j := par[i]
		P[i] = P[j] + G[j] * off[i]
		G[i] = G[j] * f.q[i]
		if i == head:
			G[i] = Quaternion(fwd, _jolt.z * 0.6) * Quaternion(side, -_ly * 0.6 - _stalk * 0.45 + _butt * 0.80 + _jolt.x * 0.5) * Quaternion(up, _lx * 0.5 + _swing * 0.6 + _jolt.y * 0.4) * Quaternion(fwd, _swing * 0.4) * G[i]
	if jaw >= 0 and open > 0.0: G[jaw] = Quaternion(side, open) * G[jaw]
	if ear_l < 0 or ear_r < 0: return
	_ear = Hero.toward(_ear, ears, 10.0, dt)
	_flick -= dt
	if _flick < -0.16:
		_flick = 1.0 + randf() * 6.0
		_left = randf() < 0.5
	var fk := sin(-_flick / 0.16 * PI) * 0.6 if _flick < 0.0 else 0.0
	var lay := _ear * 0.95 if _ear < 0.0 else _ear * 0.18
	G[ear_l] = Quaternion(side, lay - (fk if _left else 0.0)) * G[ear_l]
	G[ear_r] = Quaternion(side, lay - (0.0 if _left else fk)) * G[ear_r]

func _bristle(dt: float) -> void:
	var was := _up
	_up = move_toward(_up, hackles, dt * (5.0 if hackles > _up else 0.7))
	if _up == was: return
	for n in f.parts: (f.parts[n] as MeshInstance3D).set_instance_shader_parameter("bristle", _up)

## Struck dead: its bristles lie down at once. (Left up they stayed so, and the shader spreads them by how far a hair is from the figure's middle: once the body had fallen a metre from
## where it was struck they were strips as long as a boat.)
func flat(dt: float) -> void:
	hackles = 0.0
	if _up > 0.0: _bristle(dt * 30.0)

const SCRAPE := 0.36                ## seconds from one scrape to the next
## The right forefoot out before it and hard back along the ground, earth flying behind.
func _paw_ground(L: Leg, dt: float) -> Vector3:
	if not scrape:
		_scrape_t = -1.0
		return Vector3.ZERO
	var before := fposmod(_scrape_t, SCRAPE) / SCRAPE if _scrape_t >= 0.0 else 0.0
	_scrape_t = maxf(0.0, _scrape_t) + dt
	var u := fposmod(_scrape_t, SCRAPE) / SCRAPE
	var fwd := Vector3(sin(yaw), 0, cos(yaw))
	if before < 0.45 and u >= 0.45:
		var at := L.c + fwd * 0.4 * L.long
		at.y = (floor_at.call(at.x, at.z) if floor_at.is_valid() else Land.height(at.x, at.z)) + 0.05
		Dust.puff(at, -fwd * 6.0 + Vector3(cos(yaw), 0, -sin(yaw)) * 2.6 * (1.0 if _scrape_t < SCRAPE else -1.0), 1.5)   # out to one side and the other: straight behind it nobody before it would see it
		Bits.burst("dust", at, 9, 0.12, 1.1, -fwd * 1.8 + Vector3(cos(yaw), 0, -sin(yaw)) * 1.4)
	if u < 0.45: return fwd * lerpf(-0.45, 0.62, smoothstep(0.0, 0.45, u)) * L.long + Vector3(0, sin(u / 0.45 * PI) * 0.42 * L.long, 0)
	var k := (u - 0.45) / 0.55
	return fwd * lerpf(0.62, -0.45, k * k * (3.0 - 2.0 * k)) * L.long

## The tail comes after.
func _wag(dt: float, st: float, side: Vector3, up: Vector3) -> void:
	_tail_v += ((-_w * 0.16 - _jolt.y * 0.8 + sin(t * 1.7) * 0.05 - _tail) * 60.0 - _tail_v * 6.0) * st
	_tail += _tail_v * st
	_tail_up = Hero.toward(_tail_up, raised, 5.0, dt)
	G[tail] = Quaternion(side, _tail_up) * Quaternion(up, clampf(_tail, -0.9, 0.9)) * G[tail]
	if tail2 < 0: return
	P[tail2] = P[tail] + G[tail] * off[tail2]
	G[tail2] = Quaternion(side, _tail_up * 0.5) * Quaternion(up, clampf(_tail * 0.8 + _tail_v * 0.02, -0.8, 0.8)) * G[tail] * f.q[tail2]
	var before := _tail
	for i in tails.size():      # each joint does what the one before it did a moment ago
		var j := tails[i]
		_late[i] = Hero.toward(_late[i], before, 6.0, dt)
		before = _late[i]
		P[j] = P[par[j]] + G[par[j]] * off[j]
		G[j] = Quaternion(up, clampf(before * 0.6, -0.5, 0.5)) * G[par[j]] * f.q[j]

func _legs(dt: float) -> void:
	var still := absf(v) < 0.25 and not shoved
	if is_nan(_at.x) or _at.distance_squared_to(pos) > 1.44:
		loose()
		_yaw = yaw
	_at = pos
	var busy := [0, 0]
	for L in legs:
		if L.t >= 0.0: busy[L.g] += 1
	var worst: Leg = null
	var most := 0.0
	for L in legs:
		var on := not free and L.h < clear
		L.lift = 0.0
		if L.t >= 0.0:
			L.t += dt
			var u := minf(1.0, L.t / L.dur)
			L.p = L.from.lerp(L.c, u * u * (3.0 - 2.0 * u))
			L.o = L.p - L.c
			if u >= 1.0:
				L.t = -1.0
				L.on = on
			else: L.lift = sin(PI * u) * L.high
			if not on and not still and u > 0.5:
				L.t = -1.0
				L.on = false
		elif on:
			if not L.on:
				L.on = true
				L.p = L.c + L.o
			L.o = L.p - L.c
			L.o.y = 0.0
			var e := L.o.length() / L.long
			if e > 0.48:   # left behind: a quick step after, whatever the others do; never a jump
				L.t = 0.0
				L.from = L.p
				L.dur = 0.13 * sqrt(L.long / 0.45)
				L.high = 0.14 * L.long
				busy[L.g] += 1
			elif e > most:
				most = e
				worst = L
		else:
			L.on = false
			L.o *= exp(-(9.0 if still else 15.0) * dt)
			L.o.y = 0.0
	if worst and most > (0.11 if still else 0.34) and not busy[1 - worst.g] and busy[worst.g] < (2 if most > 0.3 else 1):
		worst.t = 0.0
		worst.from = worst.p
		worst.dur = clampf((0.24 if still else 0.16) - most * 0.1, 0.10, 0.24) * sqrt(worst.long / 0.45)
		worst.high = clampf(0.05 + most * 0.25, 0.06, 0.16) * worst.long
	var paw := _paw_ground(legs[2], dt) if legs.size() == 4 else Vector3.ZERO
	for i in legs.size():
		var L := legs[i]
		if i == 2 and scrape:
			var x := L.c.x + paw.x
			var z := L.c.z + paw.z
			var g: float = floor_at.call(x, z) if floor_at.is_valid() else Land.height(x, z)
			L.on = false
			L.t = -1.0
			L.o = Vector3(paw.x, 0, paw.z)
			_limb(L, Vector3(x, g + L.low * s + paw.y, z) + L.foot)
			continue
		if free and L.o.length_squared() < 1e-6: continue
		var x := L.c.x + L.o.x
		var z := L.c.z + L.o.z
		var y := L.c.y
		if not free:
			var g: float = floor_at.call(x, z) if floor_at.is_valid() else Land.height(x, z)
			y = pos.y + clampf(g - pos.y, -0.5 * L.long, 0.5 * L.long) + maxf(L.h + L.low, 0.4 * L.low) * s + L.lift
		_limb(L, Vector3(x, y, z) + L.foot)

## The two upper bones of a leg bent so that its foot comes to a place; the foot stays turned as the movement has it.
func _limb(L: Leg, to: Vector3) -> void:
	var i := L.up
	var j := L.lo
	var a := P[i]
	var u := P[j] - a
	var w := P[L.ft] - P[j]
	var c := u + w
	var l1 := u.length()
	var l2 := w.length()
	var n := to - a
	var far := n.length()
	if far < 1e-5: return
	n /= far
	var d := clampf(far, absf(l1 - l2) + 0.01, l1 + l2 - 0.003)
	var ax := c.cross(u)
	if ax.length_squared() < 1e-9: ax = c.cross(Vector3(c.z, 0.0, -c.x))
	ax = ax.normalized()
	var A := Quaternion(ax, acos(clampf((l1 * l1 + d * d - l2 * l2) / (2.0 * l1 * d), -1.0, 1.0)) - c.angle_to(u))
	var B := Quaternion(ax, acos(clampf((l1 * l1 + l2 * l2 - d * d) / (2.0 * l1 * l2), -1.0, 1.0)) - (-u).angle_to(w)) * A
	u = A * u
	w = B * w
	var r := Quaternion((u + w).normalized(), n)
	G[i] = (r * A * G[i]).normalized()
	G[j] = (r * B * G[j]).normalized()
	P[j] = a + r * u
	P[L.ft] = P[j] + r * w
	G[L.ft] = L.turn
	if L.end != L.ft:
		P[L.end] = P[L.ft] + G[L.ft] * off[L.end]
		G[L.end] = G[L.ft] * f.q[L.end]

# ---------------------------------------------------------------- what each of them does with that body

## b: a beast of src/foe.gd; h: the hero; between fig.sample() and fig.write().
static func beast(b: Variant, dt: float, h: Hero, floor_ := Callable()) -> void:
	var m := of(b.fig)
	if b.held or not b.alive and (b.one.is_empty() or b.one.t > 0.1) or b.hop > 0.0 or b.d > NEAR:
		m.loose()
		m.hackles = 0.0
		m._bristle(dt)      # fallen or carried its coat lies down again
		return
	var K: Dictionary = b.K
	m.firm = 0.6 if K.has("boss") else 1.0
	var st: String = b.st
	var A: Dictionary = b.a
	var wolf: bool = b.k == "wolf"
	var wind: bool = st == "wind" or st == "warn" or st == "gore" and b.t > 0.0
	var hit: bool = st == "strike" or st == "gore" and b.t <= 0.0
	var eye := h.p + Vector3(0, 1.35, 0)
	m.ask()
	m.pos = Vector3(b.p.x, b.position.y, b.p.z)
	m.yaw = b.yaw
	m.v = b.v
	m.floor_at = floor_ if floor_.is_valid() and not stage.is_valid() else stage
	m.shoved = Vector2(b.push.x, b.push.z).length() > 0.6
	m.free = not b.alive
	if K.get("foe") and not b.calm():
		if not h.down and not hit: m.look = eye
		m.breath = 1.8
		m.ears = -1.0 if wind or hit else 1.0 if st == "rouse" else 0.2
		if st == "rouse":
			if wolf:
				m.stalk = 0.35
				m.crouch = 0.08
				m.raised = 0.5
		elif st == "close" and b.d < 9.0:
			m.stalk = 0.55 if wolf else 0.12
			if wolf:
				m.crouch = 0.14
				m.raised = 0.35
		elif st == "rest":
			m.breath = 3.4
			m.open = 0.18 + 0.10 * sin(m.t * 9.0)
			m.stalk = 0.3
			if b.t >= 0.4: m.look = null
		elif b.k == "boar" and st == "warn":
			# what comes now is a rush: head down and thrown from side to side, a forefoot tearing the ground, its bristles up; at the last it stands still and aims
			var u := 1.0 - clampf(b.t / maxf(0.01, b.wt), 0.0, 1.0)
			m.stalk = 0.62
			m.bow = 1.0
			m.swing = sin(u * TAU * 1.5) * 0.85 * (1.0 - smoothstep(0.75, 0.95, u))
			m.scrape = u < 0.94
			m.breath = 3.0
			m.look = null if u < 0.7 else eye
		elif wind: m.crouch = 0.10 * smoothstep(0.0, 1.0, 1.0 - b.t / maxf(0.01, b.wt))
		elif st == "charge":
			m.stalk = 0.25
			m.ears = -1.0
		if b.k == "boar": m.hackles = 0.45 if st == "turn" or st == "rest" else 1.0 if st != "back" else 0.3
		if hit and A and A.get("go", 0.0) > 6.0 and not (A.has("gal") and b.t / A.dur > 1.0 - A.hit * A.gal): m.free = true
	elif K.get("tame"):
		if b.d < 6.0 and st != "flee" and b.v < 0.1:
			m.nose -= dt
			if m.nose < 0.0:
				if m.nose < -4.0: m.nose = 4.0 + randf() * 7.0
				m.look = eye
				m.ears = 1.0
	elif st == "bay" or st == "gores":
		# a stag that has turned: its antlers down before him, a forefoot in the ground, then a rush and the head thrown up
		var u := 1.0 - clampf(b.t / maxf(0.01, b.wt), 0.0, 1.0) if st == "bay" else 1.0
		m.ears = -1.0
		m.bow = 0.8 * smoothstep(0.0, 0.35, u) if st == "bay" else 0.4
		m.butt = smoothstep(0.05, 0.40, u) if st == "bay" else 0.0 if b.did else 0.9
		m.look = null
		m.scrape = st == "bay" and u > 0.15 and u < 0.85
		m.swing = sin(u * TAU * 1.2) * 0.35 * (1.0 - smoothstep(0.7, 0.95, u))
		m.breath = 3.0
		m.free = st == "gores"
	elif st == "flee":
		m.ears = -0.6
		if b.k == "deer": m.raised = -1.1
	elif b.d < (26.0 if b.k == "deer" else 14.0) and b.v < 0.2:
		m.look = eye
		m.ears = 1.0
	if b.one and b.one.n == "hit":
		m.ears = -1.0
		m.look = null
	if b.get("wade") and b.wade > 0.15:      # in the water it carries its head high
		m.stalk = 0.0
		m.bow = 0.0
		m.raised = maxf(m.raised, 0.3)
	m.after(dt)

class_name CaveSmall
extends RefCounted
## The small life of the cave (Robin, 2026-12-28: "Maybe some critters too"; 2026-12-29: "There should be some small spider etc in the caves to give it more life", so more of it and nearer; what runs over
## the walls, hangs on threads and flits by is cave_vermin.gd's). Each has a mind of its own by lot, and nothing of it answers him as one (Robin, the same day: "more "lively" and random"): rats that nose
## about at the foot of the wall, sit and wash, and are off when they have had enough of him; beetles that mostly go on with what they do and now and then seek the dark; moths about his torch, spiders in their webs, a frog near the
## mouth, pale fish in the pool, and bats asleep in the way down that burst out over him, once each time he comes in. True to life and small; nothing of it does harm or can be taken (mine), and there are
## never many at once. The shapes are tools/sculpt/cave_life.py's, their places tools/world/cave_lay.js's. Made by src/cave.gd.

const LIGHT := 9.0                        ## how far his torch lets one see something that small
const RATS := 3                           ## at the most at one time
const BEETLES := 9
const MOTHS := 4
const FIRST := 6.0                       ## seconds until the first rat, and between two after that
const NEXT := [9.0, 20.0]
const BIG := 4                            ## in every so manyeth web sits a big one
const LOOK := {
	"rat": ["", ["HIP .030", "STEP .020", "TAIL .022", "WAVE 9.", "INK .45"]], "beetle": ["", ["HIP .009", "STEP .005", "INK .3", "SHINE .5"]], "moth": ["", ["WING 11.", "INK .0", "OWN .9"]],
	"spider": ["", ["SHIVER", "INK .3", "SHINE .25"]], "fish": ["", ["TAIL .030", "WAVE 9.", "INK .0", "UNDER .5"]], "frog": ["", ["INK .5", "SHINE .35"]], "roost": ["", ["SHIVER", "INK .5"]]}

class Rat:
	var on := false
	var p := Vector3.ZERO
	var side := 1.0                       ## which way along the wall
	var yaw := 0.0
	var wait := 0.0                       ## it sits, and looks up
	var dash := 0.0                       ## and until its next halt
	var far := 0.0                        ## how far it has run
	var claws := 0.0                      ## until its feet are heard again
	var size := 1.0
	var noses := 0.0                      ## seconds it goes about its own business yet, before it is off
	var shy := 3.0                        ## he nearer than this, and it is off at once
	var v := 0.0

class Beetle:
	var p := Vector3.ZERO
	var yaw := 0.0
	var life := -1.0
	var wait := 0.0
	var goes := 0.0                       ## a stretch it goes yet
	var v := 0.1
	var turn := 0.0
	var shy := false                      ## it seeks the dark when it has noticed the light
	var size := 1.9

class Web:
	var at := Vector3.ZERO                ## the corner it hangs in
	var out := Vector3.RIGHT              ## and out from the wall
	var wide := 1.0
	var up := 0.0                         ## how far its spider has drawn up into the corner
	var to := 0.0                         ## and means to
	var v := 1.0
	var minds := 0.0                      ## so near he may come; 0: it does not mind him
	var t := 0.0                          ## until it stirs
	var sits := Vector2.ZERO              ## where in the web
	var seat := Vector2.ZERO
	var met := false

class Pale:
	var a := 0.0
	var r := 0.8
	var p := Vector3.ZERO
	var yaw := 0.0
	var dart := 0.0

class Frog:
	var home := Vector3.ZERO
	var water := Vector3.ZERO
	var t := -1.0                         ## its leap; 2 and over: it is under the water

var mats: Array[ShaderMaterial] = []
var plain := {}
var life: CaveLife
var vermin := CaveVermin.new()
var _room: Node3D
var _mm := {}
var _rats: Array[Rat] = []
var _rat_next := FIRST
var _beetles: Array[Beetle] = []
var _spots := []                          ## where beetles are: [place, seen]
var _moths := -4.0                        ## how long they have been about the flame; under nought: until they come
var _moth_at: Array[Vector3] = []
var _webs: Array[Web] = []
var _fish: Array[Pale] = []
var _frogs: Array[Frog] = []
var _asleep := []
var _burst := -1.0
var _gone := false
var _fly: MultiMesh
var _way: Array[Vector3] = []             ## out through the first hall and up its hole
var _ring_t := 0.0
var _rings: Array[Vector4] = []
var _next := 0
var _rnd := RandomNumberGenerator.new()

func make(room: Node3D, what: Dictionary, res: Resource, by: CaveLife) -> void:
	plain = what
	life = by
	_room = room
	_rnd.seed = 57
	for i in 6: _rings.append(Vector4(0, 0, -9, 0))
	_many("rat", RATS)
	_many("beetle", BEETLES)
	_many("moth", MOTHS)
	for i in RATS: _rats.append(Rat.new())
	for i in BEETLES: _beetles.append(Beetle.new())
	for i in MOTHS: _moth_at.append(Vector3.ZERO)
	var lay: Dictionary = res.get_meta("lay")
	for n: String in ["cave_bones_1", "cave_bones_2", "cave_heap_1", "cave_shelf_1", "cave_drift_1", "cave_drift_2"]:
		var A: PackedFloat32Array = lay.get(n, PackedFloat32Array())
		for i in range(0, A.size(), 16): _spots.append([Vector3(A[i + 3], A[i + 7], A[i + 11]), false])
	for q: Vector2 in [Vector2(44.5, 95.2), Vector2(47.5, 98.8), Vector2(plain.asleep[0][0], plain.asleep[0][2])]: _spots.append([Vector3(q.x, _floor(q.x, q.y), q.y), false])
	_spin(room)
	_swim()
	_sit()
	_sleep(room)
	vermin.make(room, what, self)

## So many of one kind, all put away to begin with.
func _many(n: String, count: int, shape := "") -> MultiMesh:
	var M := MultiMesh.new()
	M.transform_format = MultiMesh.TRANSFORM_3D
	M.use_custom_data = true
	M.mesh = Data.mesh("cave_" + (shape if shape else n), 0)
	M.instance_count = count
	M.custom_aabb = AABB(Vector3(-60, -50, -20), Vector3(150, 80, 170))
	for i in count:
		M.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3(0, -30, 0)))
		M.set_instance_custom_data(i, Color(0, _rnd.randf(), 0, 0))
	var m := Data.shader("cave_crawl", LOOK[n][0], LOOK[n][1])
	mats.append(m)
	if n == "fish": m.render_priority = 2    # after the pool that lies over it (1)
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = M
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.layers = Cave.ELSEWHERE
	_room.add_child(mi)
	_mm[shape if shape else n] = M
	return M

## go: how much its legs lift; on: how far on they are in their step since the last time (PI: from one foot to the other).
func _put(n: String, i: int, at: Vector3, turn: Basis, size: float, go := 0.0, on := 0.0) -> void:
	var M: MultiMesh = _mm[n]
	M.set_instance_transform(i, Transform3D(turn.scaled(Vector3.ONE * maxf(size, 0.0001)), at))
	var c := M.get_instance_custom_data(i)
	c.r = go
	if on != 0.0: c.b = fposmod(c.b + on, TAU)
	M.set_instance_custom_data(i, c)

func _away(n: String, i: int) -> void: _put(n, i, Vector3(0, -30, 0), Basis.IDENTITY, 0.0)

static func _floor(x: float, z: float) -> float: return Cave._read(Cave._high, Cave.AT.x + x, Cave.AT.z + z)
static func _in(x: float, z: float) -> float: return Cave._read(Cave._wide, Cave.AT.x + x, Cave.AT.z + z)

## Which way it is farther from the wall, there.
static func _inward(x: float, z: float) -> Vector2:
	var d := Vector2(_in(x + 0.3, z) - _in(x - 0.3, z), _in(x, z + 0.3) - _in(x, z - 0.3))
	return d.normalized() if d.length() > 0.02 else Vector2.ZERO

## Standing on the floor as it leans, looking that way.
static func _on_floor(x: float, z: float, yaw: float) -> Basis:
	const E := 0.12
	var up := Vector3(_floor(x - E, z) - _floor(x + E, z), 2.0 * E, _floor(x, z - E) - _floor(x, z + E)).normalized()
	var side := up.cross(Vector3(sin(yaw), 0, cos(yaw))).normalized()
	return Basis(side, up, side.cross(up))

# ---------------------------------------------------------------- rats

## One lets itself be seen now and then, some metres ahead of him at the foot of the wall. Some are off along the wall as soon as they have looked up; most nose about first, a few steps and a halt, and leave
## when he comes too near for them, or when they have done. They halt once or twice, until the dark has them.
func _run(dt: float, at: Vector3, ahead: Vector2) -> void:
	_rat_next -= dt
	if _rat_next < 0.0:
		_rat_next = 3.0
		for r in _rats:
			if not r.on and _place(r, at, ahead):
				_rat_next = _rnd.randf_range(NEXT[0], NEXT[1]) if _rnd.randf() < 0.7 else 0.5      # and now and then one more hard after it
				break
	for i in _rats.size():
		var r := _rats[i]
		if not r.on: continue
		var d := Vector2(r.p.x - at.x, r.p.z - at.z)
		var go := 0.0
		r.noses -= dt
		if d.length() < r.shy: r.noses = minf(r.noses, 0.0)
		if r.wait > 0.0:
			r.v = 0.0
			r.wait -= dt * (4.0 if r.noses <= 0.0 and d.length() < 2.8 else 1.0)
			if r.wait <= 0.0: r.dash = 0.6 + _rnd.randf() * 1.2 if r.noses <= 0.0 else 0.25 + _rnd.randf() * 1.6
		else:
			var n := _inward(r.p.x, r.p.z)
			var along := Vector2(-n.y, n.x) * r.side
			var to := (along + n * clampf((0.24 - _in(r.p.x, r.p.z)) * 5.0, -1.2, 1.2)).normalized()
			if to == Vector2.ZERO: to = Vector2(sin(r.yaw), cos(r.yaw))
			var runs := r.noses <= 0.0
			var way := atan2(to.x, to.y) + (0.0 if runs else sin(r.noses * 1.7 + i * 2.0) * 0.7)
			r.yaw = rotate_toward(r.yaw, way, dt * (14.0 if runs else 4.0))
			r.v = move_toward(r.v, 2.7 * (0.85 + 0.3 * r.size) if runs else 0.38, dt * (16.0 if runs else 2.5))
			var speed := r.v
			r.p.x += sin(r.yaw) * speed * dt
			r.p.z += cos(r.yaw) * speed * dt
			if runs: r.far += speed * dt
			go = 1.0
			r.claws -= dt
			if r.claws <= 0.0 and runs:                # heard anew from where it has come to, as long as it runs
				r.claws = 0.75
				Snd.at("rat_run", Cave.AT + r.p, 1.0, 1.1 - 0.12 * r.size)
			r.dash -= dt
			if not runs:
				if r.dash <= 0.0:
					r.wait = 0.3 + 3.2 * _rnd.randf() * _rnd.randf()
					if _rnd.randf() < 0.2: r.side = -r.side
			elif r.dash <= 0.0 and d.length() > 4.0 and r.far < 9.0:
				r.wait = 0.25 + _rnd.randf() * 0.7
				r.claws = 0.0
				if _rnd.randf() < 0.3: Snd.at("rat", Cave.AT + r.p, 0.7, 1.0 + _rnd.randf() * 0.2)
			elif r.dash <= 0.0: r.dash = 0.5
			# at an end of the floor, or where the light does not reach it, it has found its hole
			if _in(r.p.x, r.p.z) < -0.25 or r.far > 7.0 and d.length() > LIGHT or r.far > 22.0: r.on = false
		if d.length() > LIGHT + 6.0: r.on = false
		r.p.y = _floor(r.p.x, r.p.z)
		if r.on: _put("rat", i, r.p, _on_floor(r.p.x, r.p.z, r.yaw), r.size, go, minf(r.v / r.size * 78.0, 38.0) * dt * go)
		else: _away("rat", i)

func _place(r: Rat, at: Vector3, ahead: Vector2) -> bool:
	if at.y < -20.0 or at.x < -28.0: return false     # not down in the abyss, nor where the oak grows: there it is still
	for k in 12:
		var a := ahead.rotated((_rnd.randf() - 0.5) * 2.0) * (4.5 + _rnd.randf() * 3.0)
		var x := at.x + a.x
		var z := at.z + a.y
		for s in 14:                      # down to the foot of the nearest wall
			var w := _in(x, z)
			if w < 0.35: break
			var n := _inward(x, z)
			x -= n.x * 0.35
			z -= n.y * 0.35
		var w0 := _in(x, z)
		var y := _floor(x, z)
		if w0 < 0.05 or w0 > 0.4 or absf(y - at.y) > 1.6: continue
		var d := Vector2(x - at.x, z - at.z)
		if d.length() < 3.2 or d.length() > 7.5 or d.normalized().dot(ahead) < 0.45: continue
		var n0 := _inward(x, z)
		if n0 == Vector2.ZERO: continue
		var seen := true
		for t: float in [0.25, 0.5, 0.75]:
			if _in(lerpf(at.x, x, t), lerpf(at.z, z, t)) < 0.0: seen = false
		if not seen: continue
		r.on = true
		r.p = Vector3(x, y, z)
		r.side = 1.0 if Vector2(-n0.y, n0.x).dot(d) > 0.0 else -1.0
		r.yaw = atan2(-n0.x, -n0.y) + (_rnd.randf() - 0.5)
		r.wait = 0.7 + _rnd.randf() * 1.2
		r.far = 0.0
		r.claws = 0.0
		r.size = 0.95 + _rnd.randf() * 0.35
		r.v = 0.0
		r.noses = 0.0 if _rnd.randf() < 0.3 else 2.0 + _rnd.randf() * 14.0
		r.shy = 1.6 + _rnd.randf() * 2.2
		if r.noses > 0.0: r.yaw = _rnd.randf() * TAU
		return true
	return false

# ---------------------------------------------------------------- beetles

## Where bones lie and under the bats they are about, and stay about: they creep, stand, turn, creep on. Some mind his light when they have noticed it, sooner or later, and go for the dark, each its own way, not all in one pace.
func _creep(dt: float, at: Vector3, torch: Vector4) -> void:
	if not _beetles.any(func(b): return b.life > 0.0):
		for s: Array in _spots:
			if s[1] or absf(s[0].y - at.y) > 2.0 or Vector2(s[0].x - at.x, s[0].z - at.z).length() > 6.5: continue
			s[1] = true
			for i in BEETLES:
				var b := _beetles[i]
				var a := _rnd.randf() * TAU
				var r := 0.25 + 0.75 * _rnd.randf()
				b.p = s[0] + Vector3(cos(a) * r, 0, sin(a) * r)
				if _in(b.p.x, b.p.z) < 0.1 or i >= 4 + _rnd.randi() % (BEETLES - 3): continue
				b.yaw = _rnd.randf() * TAU
				b.life = 5.0 + _rnd.randf() * 40.0
				b.wait = _rnd.randf() * 4.0
				b.goes = 0.0
				b.size = 1.55 + _rnd.randf() * 0.75
				b.v = 0.05 + _rnd.randf() * 0.12
				b.shy = _rnd.randf() < 0.45
			break
	for i in BEETLES:
		var b := _beetles[i]
		if b.life <= 0.0: continue
		var from := Vector2(b.p.x - at.x, b.p.z - at.z)
		b.life -= dt
		if from.length() > 8.0: b.life = minf(b.life, 0.2)
		if b.shy and torch.w > 0.5 and from.length() < 2.6 and _rnd.randf() < dt * 0.6:      # it has noticed
			b.shy = false
			b.life = minf(b.life, 1.5 + _rnd.randf() * 3.0)
			b.wait = 0.0
			b.goes = 9.0
			b.v = 0.22 + _rnd.randf() * 0.24
			b.turn = angle_difference(b.yaw, atan2(from.x, from.y)) * 1.6
		var go := 0.0
		if b.wait > 0.0:
			b.wait -= dt
			if b.wait <= 0.0:
				b.goes = 0.3 + 2.8 * _rnd.randf() * _rnd.randf()
				b.turn = _rnd.randf_range(-1.6, 1.6)
		else:
			b.goes -= dt
			if b.goes <= 0.0: b.wait = 0.15 + 5.0 * _rnd.randf() * _rnd.randf()
			b.yaw += b.turn * dt
			b.turn *= exp(-dt * 0.9)
			b.p.x += sin(b.yaw) * b.v * dt
			b.p.z += cos(b.yaw) * b.v * dt
			go = 1.0
		b.p.y = _floor(b.p.x, b.p.z) + 0.004
		if b.life <= 0.0 or _in(b.p.x, b.p.z) < 0.0:
			b.life = -1.0
			_away("beetle", i)
		else: _put("beetle", i, b.p, _on_floor(b.p.x, b.p.z, b.yaw), b.size * minf(1.0, b.life * 5.0), go, b.v / b.size * 314.0 * dt * go)

# ---------------------------------------------------------------- moths

## A few of them come to the flame and leave it again after a while.
func _flutter(dt: float, at: Vector3, torch: Vector4) -> void:
	if _moths < 0.0:
		if torch.w > 0.5 and at.y > -20.0: _moths += dt
		if _moths >= 0.0:
			for i in MOTHS: _moth_at[i] = _flame(torch) + Vector3(cos(i * 2.1) * 3.0, 1.2, sin(i * 2.1) * 3.0)
		return
	_moths += dt
	var leave := _moths > 19.0 or torch.w < 0.5
	var any := false
	for i in MOTHS:
		var t := _moths * (1.0 + i * 0.13) + i * 7.0
		var r := 0.24 + 0.16 * sin(t * 0.9 + i) + (0.0 if not leave else 8.0)
		var to := _flame(torch) + Vector3(cos(t * 3.1 + i * 2.0) * r, 0.10 + 0.17 * sin(t * 4.3 + i) + (0.0 if not leave else 3.0), sin(t * 2.6 + i * 1.3) * r)
		var was := _moth_at[i]
		_moth_at[i] = was.lerp(to, 1.0 - exp(-dt * (5.0 if not leave else 0.7)))
		var d := _moth_at[i] - was
		var far := _moth_at[i].distance_to(_flame(torch))
		if leave and far > 3.4:
			_away("moth", i)
			continue
		any = true
		_put("moth", i, _moth_at[i], Basis.from_euler(Vector3(-0.5, atan2(d.x, d.z), 0.5 * sin(t * 5.0))), 0.72 * clampf((3.4 - far) * 0.8, 0.0, 1.0), 1.0)
	if not any: _moths = -(12.0 + _rnd.randf() * 22.0)

static func _flame(torch: Vector4) -> Vector3: return Vector3(torch.x, torch.y + 0.10, torch.z) - Cave.AT

# ---------------------------------------------------------------- webs, and who sits in them

func _spin(room: Node3D) -> void:
	var L: Array = plain.webs
	var q := ArrayMesh.new()
	const N := 6
	var V := PackedVector3Array()
	var U := PackedVector2Array()
	var I := PackedInt32Array()
	for j in N + 1:
		for i in N + 1:
			V.append(Vector3(float(i) / N, -float(j) / N, 0))
			U.append(Vector2(float(i) / N, float(j) / N))
	for j in N:
		for i in N:
			var a := j * (N + 1) + i
			I.append_array([a, a + 1, a + N + 1, a + 1, a + N + 2, a + N + 1])
	var A := []
	A.resize(Mesh.ARRAY_MAX)
	A[Mesh.ARRAY_VERTEX] = V
	A[Mesh.ARRAY_TEX_UV] = U
	A[Mesh.ARRAY_INDEX] = I
	q.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	var M := MultiMesh.new()
	M.transform_format = MultiMesh.TRANSFORM_3D
	M.use_custom_data = true
	M.mesh = q
	M.instance_count = L.size()
	for i in L.size():
		var w: Array = L[i]
		var out := Vector3(w[3], 0, w[4])
		var s: float = w[5]
		M.set_instance_transform(i, Transform3D(Basis(out * s, Vector3.UP * s, out.cross(Vector3.UP) * s), Vector3(w[0], w[1], w[2])))
		M.set_instance_custom_data(i, Color(fposmod(i * 0.618, 1.0), 0, 0, 0))
		var b := Web.new()
		b.at = Vector3(w[0], w[1], w[2])
		b.out = out
		b.wide = s
		_webs.append(b)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/cave_web.gdshader")
	mat.render_priority = 2
	mats.append(mat)
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = M
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.layers = Cave.ELSEWHERE
	room.add_child(mi)
	_many("spider", L.size())
	for i in L.size(): _hang(i)

## It sits head down in its web. Some draw up into the corner when he is near, some sooner and some later, some only a little; others never mind him. Now and then one shifts to another place in it.
func _hang(i: int) -> void:
	var w := _webs[i]
	if i % 3 == 2: return                 # some are left
	var own := fposmod(i * 0.618, 1.0)
	var at := w.at + (w.out * (0.30 + 0.10 * own + w.sits.x) + Vector3.DOWN * (0.34 + w.sits.y)) * w.wide * (1.0 - 0.80 * smoothstep(0.0, 1.0, w.up))
	var n := w.out.cross(Vector3.UP)
	var ahead := Vector3.DOWN if w.up >= w.to and w.up < 1.0 or w.up == 0.0 else (-w.out + Vector3.UP).normalized()
	_put("spider", i, at + n * 0.02, Basis(n.cross(ahead).normalized(), n, ahead), 3.2 + 0.6 * own if i % BIG == 1 else 1.4 + 0.7 * own)

func _webbed(dt: float, at: Vector3) -> void:
	for i in _webs.size():
		var w := _webs[i]
		var d := Vector2(w.at.x - at.x, w.at.z - at.z).length()
		if d > 14.0:
			w.met = false
			continue
		if not w.met:                     # another nature each time he comes
			w.met = true
			w.minds = 0.0 if _rnd.randf() < 0.4 else _rnd.randf_range(0.7, 2.6)
			w.t = _rnd.randf() * 20.0
		w.t -= dt
		if w.minds > 0.0 and w.to == 0.0 and w.up == 0.0 and d < w.minds and _rnd.randf() < dt * 1.6:
			w.to = 1.0 if _rnd.randf() < 0.4 else _rnd.randf_range(0.2, 0.6)
			w.v = _rnd.randf_range(0.5, 3.4)
			w.t = _rnd.randf_range(3.0, 20.0)
		elif w.t < 0.0:
			w.t = _rnd.randf_range(4.0, 40.0)
			if w.to > 0.0:
				w.to = 0.0
				w.v = _rnd.randf_range(0.08, 0.4)
			else: w.seat = Vector2(_rnd.randf_range(-0.09, 0.12), _rnd.randf_range(-0.10, 0.10))
		if w.up == w.to and w.sits == w.seat: continue
		w.up = move_toward(w.up, w.to, dt * w.v)
		w.sits = w.sits.move_toward(w.seat, dt * 0.10)
		_hang(i)

# ---------------------------------------------------------------- the pool's fish

func _swim() -> void:
	_many("fish", 3)
	for i in 3:
		var f := Pale.new()
		f.a = i * 2.2
		f.r = 1.0 - 0.05 * i
		_fish.append(f)

## They go slowly round under the shore, where the water is clear enough to see them. A step near by and they are off to where it is deep, and a ring shows where.
func _school(dt: float, at: Vector3) -> void:
	var p: Dictionary = plain.pool
	if Vector2(p.x - at.x, p.z - at.z).length() > 22.0: return
	for i in _fish.size():
		var f := _fish[i]
		var near := Vector2(f.p.x - at.x, f.p.z - at.z).length()
		if near < 2.6 and f.dart <= 0.0:
			f.dart = 3.5
			life._ripple(Cave.AT.x + f.p.x, Cave.AT.z + f.p.z, 1.1)
			Snd.at("splash", Cave.AT + Vector3(f.p.x, p.y, f.p.z), 0.10, 1.7)
		f.dart -= dt
		f.a += dt * (0.055 if f.dart <= 0.0 else 0.65 * clampf(f.dart - 2.4, 0.08, 1.0)) * (1.0 if i % 2 else -1.0)
		var r := f.r * (1.0 if f.dart <= 0.0 else 0.55)
		while r > 0.4 and _floor(p.x + cos(f.a) * p.rx * r, p.z + sin(f.a) * p.rz * r) > p.y - 0.26: r -= 0.04     # as near the shore as there is water enough
		var to := Vector3(p.x + cos(f.a) * p.rx * r, p.y - (0.16 if f.dart <= 0.0 else 0.55), p.z + sin(f.a) * p.rz * r)
		if f.p == Vector3.ZERO: f.p = to
		var was := f.p
		f.p = f.p.lerp(to, 1.0 - exp(-dt * (0.8 if f.dart <= 0.0 else 2.4)))
		f.p.y = maxf(f.p.y, _floor(f.p.x, f.p.z) + 0.05)
		var d := f.p - was
		if d.length() > 0.0002: f.yaw = rotate_toward(f.yaw, atan2(d.x, d.z), dt * 6.0)
		_put("fish", i, f.p, Basis.from_euler(Vector3(0, f.yaw, 0)), 0.95 + 0.2 * i, 0.15 if f.dart < 2.0 else 1.0)

# ---------------------------------------------------------------- the frog by the puddle

func _sit() -> void:
	for k: int in [0, 13]:
		if k >= plain.puddles.size(): continue
		var q: Array = plain.puddles[k]
		var f := Frog.new()
		f.water = Vector3(q[0], q[1], q[2])
		# on the shore: the first dry place from the middle outward, on the side where the wall is
		var a := atan2(-_inward(q[0], q[2]).y, -_inward(q[0], q[2]).x)
		for t in 30:
			var x: float = q[0] + cos(a) * t * 0.08
			var z: float = q[2] + sin(a) * t * 0.08
			f.home = Vector3(x, _floor(x, z), z)
			if f.home.y > q[1] + 0.02: break
		_frogs.append(f)
	_many("frog", _frogs.size())
	_many("frog", _frogs.size(), "frog_leap")

func _croak(dt: float, at: Vector3) -> void:
	for i in _frogs.size():
		var f := _frogs[i]
		var yaw := atan2(f.water.x - f.home.x, f.water.z - f.home.z)
		if f.t < 0.0:
			_put("frog", i, f.home, _on_floor(f.home.x, f.home.z, yaw + 0.5), 1.15)
			if Vector2(f.home.x - at.x, f.home.z - at.z).length() < 2.3: f.t = 0.0
			continue
		if f.t > 1.0: continue
		f.t += dt / 0.42
		_away("frog", i)
		if f.t >= 1.0:
			_away("frog_leap", i)
			ring(Cave.AT.x + f.water.x, Cave.AT.z + f.water.z, 1.6)
			Snd.at("frog", Cave.AT + f.water)
			Bits.burst("drop", Cave.AT + f.water + Vector3.UP * 0.03, 6, 0.0, 0.5)
			continue
		var p := f.home.lerp(f.water, f.t) + Vector3.UP * 0.34 * 4.0 * f.t * (1.0 - f.t)
		_put("frog_leap", i, p, Basis.from_euler(Vector3(lerpf(-0.6, 0.7, f.t), yaw, 0)), 1.15)

# ---------------------------------------------------------------- the bats asleep in the way down

func _sleep(room: Node3D) -> void:
	_asleep = plain.asleep
	_many("roost", _asleep.size())
	_fly = MultiMesh.new()
	_fly.transform_format = MultiMesh.TRANSFORM_3D
	_fly.mesh = life.bats.mesh
	_fly.instance_count = _asleep.size()
	_fly.visible_instance_count = 0
	_fly.custom_aabb = AABB(Vector3(-20, -14, 40), Vector3(60, 34, 34))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = _fly
	mi.material_override = life._bat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.layers = Cave.ELSEWHERE
	room.add_child(mi)
	var h: Dictionary = plain.holes[0]
	var up: Vector3 = Cave.SUN * ((h.top + 1.0 - h.y) / Cave.SUN.y)
	_way.assign([Vector3(27.5, -5.6, 55.8), Vector3(23.5, -6.3, 56.5), Vector3(18.0, -5.0, 57.0), Vector3(11.5, -2.0, 56.6), Vector3(8.0, 1.0, 56.4), Vector3(h.x, h.y, h.z) + up])
	if not Waters.at_home(): _way.assign(Stair.BATS)
	_roost(true)

func _roost(there: bool) -> void:
	for i in _asleep.size():
		var q: Array = _asleep[i]
		if there: _put("roost", i, Vector3(q[0], q[1] - 0.004, q[2]), Basis.from_euler(Vector3(0, i * 2.4, 0)), 0.95 + 0.35 * fposmod(i * 0.618, 1.0))
		else: _away("roost", i)

## They let go one after another, drop, wheel once round his head and go out the way he came, through the first hall and up into the day.
func _wake(dt: float, at: Vector3) -> void:
	if _burst < 0.0:
		if _gone or _asleep.is_empty() or Vector2(at.x - _asleep[0][0], at.z - _asleep[0][2]).length() > 2.6: return
		_burst = 0.0
		_gone = true
		_fly.visible_instance_count = _asleep.size()
		Snd.at("bats_burst", Cave.AT + Vector3(_asleep[0][0], _asleep[0][1], _asleep[0][2]))
	_burst += dt
	var any := false
	for i in _asleep.size():
		var t := _burst - fposmod(i * 0.618, 1.0) * 1.1
		if t < 0.0:
			any = true
			_fly.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3(0, -30, 0)))
			continue
		_away("roost", i)
		var p := _flight(i, t, at)
		if t > 5.2:
			_fly.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3(0, -30, 0)))
			continue
		any = true
		var d := _flight(i, t + 0.05, at) - p
		_fly.set_instance_transform(i, Transform3D(Basis.looking_at(-d if d.length() > 0.001 and absf(d.y) < 0.98 * d.length() else Vector3.BACK, Vector3.UP).scaled(Vector3.ONE * (0.55 + 0.2 * fposmod(i * 0.37, 1.0))), p))
	if any: return
	_burst = -1.0
	_fly.visible_instance_count = 0

func _flight(i: int, t: float, at: Vector3) -> Vector3:
	var q: Array = _asleep[i]
	var from := Vector3(q[0], q[1] - 0.1, q[2])
	var own := fposmod(i * 0.755, 1.0)
	# down off the roof and once round over him
	var a := own * TAU + t * (4.2 if i % 2 else -4.2)
	var round_ := Vector3(_asleep[0][0], from.y - 0.55 - 0.6 * own, _asleep[0][2]) + Vector3(cos(a), 0.18 * sin(t * 7.0 + i), sin(a)) * (0.75 + 0.55 * own)
	var p := from.lerp(round_, smoothstep(0.0, 0.45, t))
	var out := clampf((t - 0.9 - own * 0.9) / 3.2, 0.0, 1.0)
	if out <= 0.0: return p
	var s := out * (_way.size() - 1)
	var k := mini(int(s), _way.size() - 2)
	var c := _way[k].cubic_interpolate(_way[k + 1], _way[maxi(k - 1, 0)], _way[mini(k + 2, _way.size() - 1)], s - k)
	var wide := 0.35 + 0.9 * smoothstep(1.5, 3.0, s) * (1.0 - smoothstep(4.0, 5.0, s))
	c += Vector3(sin(t * 5.1 + i * 2.0) * wide, sin(t * 6.3 + i) * 0.35, cos(t * 4.4 + i * 1.3) * wide)
	return p.lerp(c, smoothstep(0.0, 0.16, out))

# ---------------------------------------------------------------- puddles

## A ring on the puddles; a place of the world.
func ring(x: float, z: float, k := 1.0) -> void:
	_rings[_next] = Vector4(x, z, Sea.time, k)
	_next = (_next + 1) % 6
	Cave.it.dress.puddles.set_shader_parameter("rings", _rings)

## The puddle that place of the world lies in: how high its water stands, or NAN.
func puddle(x: float, z: float) -> float:
	for q: Array in plain.puddles:
		if Vector2(x - Cave.AT.x - q[0], z - Cave.AT.z - q[2]).length() > q[3] * 1.35: continue
		if Cave.height(x, z) < Cave.AT.y + q[1] - 0.01: return Cave.AT.y + q[1]
	return NAN

func _tread(dt: float, h: Hero) -> void:
	_ring_t -= dt * h.speed
	if _ring_t > 0.0 or h.speed < 0.4: return
	var y := puddle(h.p.x, h.p.z)
	if is_nan(y) or h.p.y > y + 0.2:
		_ring_t = 0.25
		return
	_ring_t = 0.9
	ring(h.p.x, h.p.z, 1.3)               # his feet are heard as in shallow water: Ears.ground
	Bits.burst("drop", Vector3(h.p.x, y + 0.03, h.p.z), 3, 0.0, 0.45)

# ---------------------------------------------------------------- each frame

func tick(dt: float, h: Hero, torch: Vector4) -> void:
	for m in mats: m.set_shader_parameter("torch", torch)
	var at := h.p - Cave.AT
	var ahead := Vector2(sin(h.yaw), cos(h.yaw))
	if torch.w > 0.5: _run(dt, at, ahead)
	_creep(dt, at, torch)
	_flutter(dt, at, torch)
	_webbed(dt, at)
	_school(dt, at)
	_croak(dt, at)
	_wake(dt, at)
	_tread(dt, h)
	vermin.tick(dt, at, ahead, torch.w > 0.5)

## He is out again: next time they are where they were.
func quiet() -> void:
	_gone = false
	_burst = -1.0
	_fly.visible_instance_count = 0
	_roost(true)
	_moths = -4.0
	for i in MOTHS: _away("moth", i)
	for i in _rats.size():
		_rats[i].on = false
		_away("rat", i)
	_rat_next = FIRST
	for i in BEETLES:
		_beetles[i].life = -1.0
		_away("beetle", i)
	for s: Array in _spots: s[1] = false
	for f in _frogs: f.t = -1.0
	vermin.quiet()

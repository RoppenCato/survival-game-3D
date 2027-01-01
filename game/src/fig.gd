class_name Fig
extends Node3D
## A person or a beast: its skin and bones out of game/models (brought in by models/import.gd) and its movements, mixed as it goes.
## Whoever owns it moves it (position, rotation) and calls `tick` once a frame; there is no _process here.
##
##   var f := Fig.person({"wear": ["head_m1", "head_m1_hair", "tunicA", "trousers", "boots", "arms"], "tint": {"tunicA": Color("7a3b2a")}, "arms": {"R": "ironSword"}, "tall": 1.02})
##   var w := Fig.beast("wolf")          # deer boar wolf bear cow sheep goat hen
##   add_child(w); w.play("run"); w.tick(dt)
##
## A person's nose and toes point along +z, so rotation.y is the yaw everybody uses. How it all hangs together: docs/state/figures.md.

const PEOPLE := "people"
## The first of a person's bones that belongs to the body and not to the legs.
const SPLIT := 9
## How many of a person's bones have movements; what hangs (braids, capes) comes after them.
const OWN := 22

# ---------------------------------------------------------------- what a file holds

class Clip:
	var name := ""
	var n := 1                      ## poses in it, thirty a second; one that goes round ends on its first
	var t := 0.0                    ## seconds
	var loop := false
	var q: PackedVector4Array       ## the turning of every bone, pose after pose
	var p: PackedVector3Array       ## where the bone that carries the others is
	var more := {}                  ## other bones that move from their place (a grazing neck)

class Src:
	var name := ""
	var bones: PackedStringArray
	var par: PackedInt32Array
	var rest: Array[Transform3D] = []      ## against its parent
	var whole: Array[Transform3D] = []     ## against the figure
	var own := 0                           ## how many bones have movements; what hangs comes after them
	var root := 0                          ## the bone that carries the others: the hips, a beast's body
	var skin: Skin
	var meshes := {}
	var clips := {}
	var at := {}                           ## bone name: number
	var lap: Array[int] = []               ## the bones a skirt sinks into the lap by, see LAP
	var thigh: Array[Quaternion] = []      ## how his thighs rest
	var grips := {}                        ## a hand, a back, a hip: [bone number, where in it]
	var from: Src                          ## a child's (src/young.gd): the grown figure it is made of, and how much larger each part is than that one's
	var grown: Array[Basis] = []

static var _src := {}
static var _mat: ShaderMaterial

## What is in a file of game/models, read once.
static func src(file: String) -> Src:
	if _src.has(file): return _src[file]
	if Young.is_(file):
		_src[file] = Young.src(file)
		return _src[file]
	var s := Src.new()
	s.name = file
	var root: Node3D = load("res://models/%s.glb" % file).instantiate()
	var sk: Skeleton3D = root.get_node("Bones")
	s.own = root.get_meta("own")
	for i in sk.get_bone_count():
		s.bones.append(sk.get_bone_name(i))
		s.at[sk.get_bone_name(i)] = i
		s.par.append(sk.get_bone_parent(i))
		s.rest.append(sk.get_bone_rest(i))
		s.whole.append(sk.get_bone_global_rest(i))
	s.root = 0 if s.at.has("Hips") else int(s.at.get("body", 0))
	for m in sk.get_children():
		s.meshes[String(m.name)] = m.mesh
		s.skin = m.skin
	var clips: Dictionary = root.get_meta("clips")
	for k: String in clips:
		var d: Dictionary = clips[k]
		var c := Clip.new()
		c.name = k
		c.n = d.n
		c.t = maxf(0.001, d.t)
		c.loop = d.loop
		c.q = d.q
		for i: int in d.p:
			if i == s.root: c.p = d.p[i]
			else: c.more[i] = d.p[i]
		if c.p.is_empty():
			c.p.resize(c.n)
			c.p.fill(s.rest[s.root].origin)
		s.clips[k] = c
	root.free()
	if s.at.has("Hips"): _hands(s)
	if s.at.has("Hips") and not s.at.has("lapL"):      # the hero's own skirts do without; a coat of the armoury's has them
		for n: String in ["lapL", "lapR", "tailL", "tailR"]:
			var up_: int = s.at["LeftUpLeg" if n.ends_with("L") else "RightUpLeg"]
			s.at[n] = s.bones.size()
			s.bones.append(n)
			s.par.append(up_)
			s.rest.append(Transform3D())
			s.whole.append(s.whole[up_])
	if s.at.has("lapL"):
		for n: String in ["lapL", "lapR", "tailL", "tailR"]: s.lap.append(s.at[n])
		for i: int in [1, 5]: s.thigh.append(s.rest[i].basis.get_rotation_quaternion())
	_src[file] = s
	return s

## Where a thing lies in the fist, on the arm and on the body, set as he stands with his arms out: the thing's own length is y, its edge x.
static func _hands(s: Src) -> void:
	var L := {
		"R": ["RightHand", Vector3(-0.820, 1.384, -0.003), Vector3(-0.940, 0, -0.340), Vector3(-0.340, 0, 0.940)],      # in the hollow of the fist, along it (until 2026-12-28 it lay 1.6 cm out, at the fingers' ends)
		"L": ["LeftHand", Vector3(0.820, 1.384, -0.003), Vector3(0.940, 0, -0.340), Vector3(0.340, 0, 0.940)],
		"arm": ["LeftHand", Vector3(0.836, 1.431, -0.008), Vector3(0, 0, 1), Vector3(0, 1, 0)],
		"back": ["Spine2", Vector3(-0.075, 1.215, -0.192), Vector3(0.90, 0.43, 0), Vector3(-0.43, 0.90, 0)],
		"shieldBack": ["Spine2", Vector3(0.01, 1.165, -0.222), Vector3(-1, 0, 0), Vector3(0, -0.03, -1.0)],      # its rim at the nape, clear of his head and his braids
		"shieldLow": ["Hips", Vector3(0.0, 1.02, -0.225), Vector3(-1, 0, 0), Vector3(0, 0.22, -0.975)],      # under a beast on his shoulders
		"hip": ["Hips", Vector3(0.218, 1.070, 0.012), Vector3(0, -0.42, 0.91), Vector3(0.05, -0.91, -0.42)],
		"hipR": ["Hips", Vector3(-0.218, 1.070, 0.012), Vector3(0, -0.42, 0.91), Vector3(-0.05, -0.91, -0.42)],      # an axe beside a sword's scabbard
		"quiverHip": ["Hips", Vector3(-0.215, 0.93, -0.045), Vector3(0, 0.30, 0.95), Vector3(-0.05, 0.95, -0.30)]}
	L.ringR = L.hipR
	L.head = ["Head", Vector3(0, 1.575, 0), Vector3(1, 0, 0), Vector3(0, 1, 0)]      # a cap, a head cloth (life_cap_1 ...)
	for k: String in L:
		var g: Array = L[k]
		var y: Vector3 = g[3].normalized()
		var x: Vector3 = (g[2] - y * y.dot(g[2])).normalized()
		var b: int = s.at[g[0]]
		s.grips[k] = [b, s.whole[b].affine_inverse() * Transform3D(Basis(x, y, x.cross(y)), g[1])]

## What one has been taught another can do, if they are made of the same bones.
static func lend(to: String, from: String, n: String) -> void:
	var a := src(to)
	var b := src(from)
	if a.clips.has(n) or not b.clips.has(n) or a.own != b.own or a.bones.slice(0, a.own) != b.bones.slice(0, b.own): return
	a.clips[n] = b.clips[n]

static func has(file: String) -> bool:
	return ResourceLoader.exists("res://models/%s.glb" % file)

static func material() -> ShaderMaterial:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = load("res://shaders/figure.gdshader")
	return _mat

# ---------------------------------------------------------------- making one

## One of the people: of all the clothes and heads in the file only what is his.
## o: wear (names of meshes), tint ({mesh: Color}), arms ({R, L, arm: names of things}), tall (1 is the hero's height), file (another than the people's: "hero", "arnor")
static func person(o := {}) -> Fig:
	var f := Fig.new()
	var file: String = o.get("file", PEOPLE)
	f._build(src(file), Young.wear(o.get("wear", [])) if Young.is_(file) else o.get("wear", []))
	var t: Dictionary = o.get("tint", {})
	for k: String in t: f.tint(k, t[k])
	if o.get("hat"): f.hold("head", o.hat)      # its rim lies as a helm's does, and the hair under it is cut away with it
	if o.get("helm") or o.get("hat"):
		for n: String in f.parts: if n.begins_with("head_") or n in ["body", "face"]: f.parts[n].mesh = helmed(f.parts[n].mesh, f.parts.has("spectacleHelm") or f.parts.has("crestedHelm"))
	for n: String in ["woolCloak", "woolCloak_trim", "jarlCloak"]:
		if f.parts.has(n) and f.parts.size() > 4: (f.parts[n] as MeshInstance3D).set_instance_shader_parameter("swell", 0.012)
	if f.parts.has("cloak") and f.parts.has("reindeerHood"): (f.parts.reindeerHood as MeshInstance3D).set_instance_shader_parameter("swell", -0.023)      # its cape lies over the cloak, whose collar came through it
	Garb.room(f)
	f.sleeve = o.get("sleeve", 0.0)
	f.size = o.get("tall", 1.0) * (Young.tall(f.kind) if Young.is_(f.kind) else 1.0)
	f.scale = Vector3.ONE * f.size
	var a: Dictionary = o.get("arms", {})
	for k: String in a: f.hold(k, a[k])
	return f

static func beast(what: String) -> Fig:
	var f := Fig.new()
	f._build(src(what), src(what).meshes.keys())
	for n in f.parts: (f.parts[n] as MeshInstance3D).set_instance_shader_parameter("fur", 1.0)   # by night it takes the moon
	return f

var S: Src
var kind := ""
var size := 1.0
var sk := Skeleton3D.new()
var parts := {}                       ## name: MeshInstance3D
var grip := {}                        ## R, L, arm, back, shieldBack, hip, quiverHip: a place that goes with him (Node3D), as far as it was asked for
var held := {}                        ## what hangs there
var held_n := {}                      ## and its name
var q: Array[Quaternion] = []         ## the turning of each bone, as shown
var at := Vector3.ZERO                ## where the bone that carries the others is
var low: Layer                        ## his legs' movements, or all of him
var up: Layer                         ## his body's, when it goes by movements of its own (`split`)
var body: Body                        ## what is laid over the movements of a person near the eye
var man: Man                          ## the person this is, when it is not the hero (src/man.gd)
var paws: Paws                        ## and of a beast (src/paws.gd)
var over := false                     ## this frame's pose went through `body`: its numbers say where the bones are
var sleeve := 0.0                     ## how much thicker his sleeve is than a shirt's: the shield on that arm lies so far further out
var fall: Fall                        ## once it has fallen (src/fall.gd)
var glide: Glide                      ## for one further off: on his way from one pose to the next (src/glide.gd)
var cover: Bedclothes                      ## what lies over him while he sleeps (src/bedclothes.gd)
var now := ""

func _build(s: Src, wear: Array) -> void:
	S = s
	kind = s.name
	for i in s.bones.size():
		sk.add_bone(s.bones[i])
		if s.par[i] >= 0: sk.set_bone_parent(i, s.par[i])
		sk.set_bone_rest(i, s.rest[i])
	sk.reset_bone_poses()
	add_child(sk)
	for i in s.own: q.append(s.rest[i].basis.get_rotation_quaternion())
	at = s.rest[s.root].origin
	for n: String in wear: put_on(n)
	low = Layer.new(s, 0, s.own)

## The files whose clothes anybody of people's bones may wear.
const CLOTHES := ["armoury", "wardrobe", "people"]

## Whose mesh that is: his own file's, or one of the clothes'.
static func whose(n: String, s: Src) -> Src:
	if s.meshes.has(n) or not s.at.has("Hips"): return s
	for f: String in CLOTHES: if has(f) and src(f).meshes.has(n): return src(f)
	return s

static var _bound := {}
## A skin made for one figure's bones, on another's: every bone by its name; what it lacks (a cape's chain) is held by the nearest bone above that it has. As both stand at rest the mesh lies the same.
static func bound(from: Src, to: Src) -> Skin:
	if from == to: return from.skin
	var k := from.name + ">" + to.name
	if _bound.has(k): return _bound[k]
	var o := Skin.new()
	for i in from.skin.get_bind_count():
		var b := from.skin.get_bind_bone(i)
		var here := from.whole[b] * from.skin.get_bind_pose(i)
		while b > 0 and not to.at.has(from.bones[b]): b = from.par[b]
		var t: int = to.at.get(from.bones[b], 0)
		o.add_bind(t, to.whole[t].affine_inverse() * here if to.from == null else Transform3D(to.grown[t], Vector3.ZERO) * to.from.whole[t].affine_inverse() * here)
	_bound[k] = o
	return o

## Whether a corner of a head lies under a helm: above its rim, that is highest over the brow and lowest at the neck.
static func _under_helm(p: Vector3, curtain: bool) -> bool:
	if p.y < 1.64: return false
	var a := absf(atan2(p.x, p.z + 0.03))
	return curtain and a > 1.25 or p.y > 1.5735 + 0.0101 * (18.3 - 1.9 * smoothstep(0.6, 1.2, a) - 2.2 * smoothstep(1.9, 2.6, a))

static var _cut := {}
## A head, or its hair, without what a helm covers (curtain: and the mail that hangs from it): hair stands out further than iron does.
static func helmed(m: ArrayMesh, curtain := false) -> ArrayMesh:
	var key := [m, curtain]
	if _cut.has(key): return _cut[key]
	var o := ArrayMesh.new()
	o.blend_shape_mode = m.blend_shape_mode
	for i in m.get_blend_shape_count(): o.add_blend_shape(m.get_blend_shape_name(i))
	for s in m.get_surface_count():
		var a := m.surface_get_arrays(s)
		var p: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		var left := PackedInt32Array()
		for i in range(0, ix.size(), 3):
			if not _under_helm((p[ix[i]] + p[ix[i + 1]] + p[ix[i + 2]]) / 3.0, curtain): left.append_array([ix[i], ix[i + 1], ix[i + 2]])
		if left.is_empty(): continue
		a[Mesh.ARRAY_INDEX] = left
		o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, m.surface_get_blend_shape_arrays(s), {}, m.surface_get_format(s))
	_cut[key] = o
	return o

## The same head with its eyes shut, for whoever sleeps: his eyeballs become lids. Every head here has eyeballs of their own (Head in tools/sculpt/people_kit.py: ten rings of sixteen corners round the pupil, and a
## light in it): the rings are drawn out to an almond as wide as the eye, in the skin of his cheek, with the lashes along the lower edge. A head that has no such eyes is given back as it is.
const EYE := Vector3(0.0364, 1.7053, 0.0643)      ## the middle of the left one, and the brown-black of its pupil
const PUPIL := Vector3(23, 17, 15)
static var _shut := {}
static func _lid(up: float) -> Vector3: return Vector3(1.0, 0.95, 0.93) * lerpf(0.97, 0.84, smoothstep(-0.3, 0.6, up))      # the shade of his brow
static func shut(m: ArrayMesh) -> ArrayMesh:
	if _shut.has(m): return _shut[m]
	_shut[m] = m
	var o := ArrayMesh.new()
	for s in m.get_surface_count():
		var a := m.surface_get_arrays(s)
		if not a[Mesh.ARRAY_CUSTOM0] is PackedByteArray: return m
		var p: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var c: PackedByteArray = a[Mesh.ARRAY_CUSTOM0]
		var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		for q: float in [1.0, -1.0]:
			var on := {}
			var mid := Vector3()
			var cheek := Vector4()
			for i in p.size():
				var d := p[i] - Vector3(EYE.x * q, EYE.y, EYE.z)
				if absf(d.x) > 0.026 or absf(d.y) > 0.045 or d.z < -0.026: continue
				var col := Vector3(c[i * 4], c[i * 4 + 1], c[i * 4 + 2])
				if col.distance_to(PUPIL) < 2.0:
					on[i] = true
					mid += p[i]
				elif mini(c[i * 4], mini(c[i * 4 + 1], c[i * 4 + 2])) > 251: p[i].z -= 0.02      # the light in his eye goes in behind it
				elif absf(d.x - 0.010 * q) < 0.012 and absf(d.y + 0.028) < 0.012: cheek += Vector4(col.x, col.y, col.z, 1.0)
			if on.is_empty() or cheek.w == 0.0: continue
			mid /= on.size()
			var ball := PackedInt32Array()      # from the pupil outward, over the triangles near it: the whole ball, and nothing of the face
			for i in range(0, ix.size(), 3): if (p[ix[i]] - mid).length_squared() < 0.0011: ball.append_array([ix[i], ix[i + 1], ix[i + 2]])
			var was := 0
			while was != on.size():
				was = on.size()
				for i in range(0, ball.size(), 3):
					if on.has(ball[i]) or on.has(ball[i + 1]) or on.has(ball[i + 2]): for j in 3: on[ball[i + j]] = true
			var R := 0.0
			var front := -1.0
			for i: int in on:
				R = maxf(R, Vector2(p[i].x - mid.x, p[i].y - mid.y).length())
				front = maxf(front, p[i].z)
			var at := Vector3(mid.x, mid.y, front - R)
			var skin := Vector3(cheek.x, cheek.y, cheek.z) / cheek.w * 0.96
			for i: int in on:
				var d := p[i] - at
				var t := acos(clampf(d.z / R, -1.0, 1.0))
				var side := Vector2(d.x, d.y).normalized()
				if t < 0.6:
					var w := Vector2(side.x * 0.83, side.y * 0.23 - 0.06 - 0.08 * (1.0 - side.x * side.x)) * R * t / 0.5
					p[i] = at + Vector3(w.x, w.y, sqrt(maxf(0.0, R * R * 1.05 - w.length_squared())))
				var k := Vector3(61, 36, 26) if t > 0.45 and t < 0.6 and side.y < 0.12 else skin * _lid((p[i].y - at.y) / R)
				for j in 3: c[i * 4 + j] = int(k[j])
			for i in p.size():      # and the dark rim round an open eye, with the lashes on its upper edge, is skin: with it he looked at one through half shut lids
				var d := p[i] - Vector3(EYE.x * q, EYE.y, EYE.z)
				if on.has(i) or absf(d.x) > 0.026 or absf(d.y) > 0.0135 or d.z < -0.026: continue
				if c[i * 4] < skin.x * 0.8: for j in 3: c[i * 4 + j] = int((skin * _lid((p[i].y - at.y) / R))[j])
		a[Mesh.ARRAY_VERTEX] = p
		a[Mesh.ARRAY_CUSTOM0] = c
		o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, m.surface_get_format(s))
	_shut[m] = o
	return o

## Another mesh of his own file, or of the clothes that anybody may wear.
func put_on(n: String, from: Src = null) -> MeshInstance3D:
	if from == null: from = whose(n, S)
	if parts.has(n) or not from.meshes.has(n): return parts.get(n)
	var m := MeshInstance3D.new()
	m.mesh = from.meshes[n]
	m.skin = bound(from, S)
	m.material_override = material()
	sk.add_child(m)
	m.skeleton = NodePath("..")
	parts[n] = m
	return m

## From now on legs and body have movements of their own.
func split() -> void:
	low = Layer.new(S, 0, SPLIT)
	up = Layer.new(S, SPLIT, S.own)

## The colour a mesh is dyed: what is painted on it is multiplied by it.
func tint(n: String, c: Color) -> void:
	if parts.has(n): (parts[n] as MeshInstance3D).set_instance_shader_parameter("tint", c)

var _flash := 0.0
## The pale blink of one who is struck, 0 to 1 (a common blow: 0.24). It goes over by itself in a sixth of a second.
func flash(much: float) -> void:
	if much == _flash: return
	_flash = much
	for n in parts: (parts[n] as MeshInstance3D).set_instance_shader_parameter("flash", much)

var _melt := 0.0
## Gone from the picture so far, 0 to 1, for the eye is in him. What he holds goes at once, half way.
func melt(much: float) -> void:
	if much == _melt: return
	_melt = much
	visible = much < 1.0
	for n in parts: (parts[n] as MeshInstance3D).set_instance_shader_parameter("melt", much)
	for w in held: (held[w] as Node3D).visible = much < 0.5

func pale(dt: float) -> void:
	if _flash > 0.0: flash(maxf(0.0, _flash - dt * 1.5))

## A blow goes through him: u the way it was struck, hard 1 for a common one.
func struck(u: Vector3, hard: float) -> void:
	if man: man.body.knock(u.x, u.z, minf(2.0, 0.5 + 0.9 * hard))
	elif paws: paws.knock(u.x, u.z, minf(1.8, 0.5 + 0.7 * hard) * paws.firm)

# ---------------------------------------------------------------- his movements

## One movement at work: how much of it there is, and where it stands.
class Act:
	var clip: Clip
	var w := 0.0
	var t := 0.0            ## seconds into it
	var rate := 1.0
	var live := false
	## where in it, as a part of its length; it stands there until it is told another place
	func set_part(u: float) -> void:
		t = clampf(u, 0.0, 0.9999) * clip.t
		rate = 0.0

## Movements mixed for the bones from `a` up to `b`. Each has a weight that runs toward 1 or 0; the bones take the mean.
class Layer:
	var s: Src
	var a := 0
	var b := 0
	var acts := {}
	var live: Array[Act] = []
	var _sum: PackedVector4Array

	func _init(from: Src, first: int, end: int) -> void:
		s = from
		a = first
		b = end
		_sum.resize(s.own)

	func act(n: String) -> Act:
		var x: Act = acts.get(n)
		if x == null and s.clips.has(n):
			x = Act.new()
			x.clip = s.clips[n]
			acts[n] = x
		return x

	## Goes over to `n`; k: how fast it takes over (12: nine tenths in a fifth of a second)
	func mix(n: String, rate: float, dt: float, k := 12.0) -> void:
		var x := act(n)
		if x == null: return
		if not x.live:
			x.live = true
			x.w = 1.0 if live.is_empty() else 0.0
			live.append(x)
		x.rate = rate
		var e := exp(-k * dt)
		var i := live.size()
		while i > 0:
			i -= 1
			var y := live[i]
			if y == x: y.w = 1.0 + (y.w - 1.0) * e
			else:
				y.w *= e
				if y.w < 0.012:
					y.w = 0.0
					y.live = false
					live.remove_at(i)

	func advance(dt: float) -> void:
		for x in live:
			if x.rate == 0.0: continue
			x.t += dt * x.rate
			x.t = fposmod(x.t, x.clip.t) if x.clip.loop else clampf(x.t, 0.0, x.clip.t)

	## The bones' turning by what is at work now; gives back where the bone that carries the others stands.
	func sample(q: Array[Quaternion], spot: Vector3) -> Vector3:
		var nb := s.own
		if live.size() == 1:
			var x := live[0]
			var c := x.clip
			var f := clampf(x.t * 30.0, 0.0, c.n - 1.0)
			var i0 := mini(int(f), maxi(0, c.n - 2))
			var u := f - i0
			var k0 := i0 * nb
			var k1 := k0 + (nb if c.n > 1 else 0)
			var Q := c.q
			for i in range(a, b):
				var v := Q[k0 + i].lerp(Q[k1 + i], u).normalized()
				q[i] = Quaternion(v.x, v.y, v.z, v.w)
			return c.p[i0].lerp(c.p[mini(i0 + 1, c.n - 1)], u)
		if live.is_empty(): return spot
		var sum := _sum
		var all := 0.0
		var p := Vector3.ZERO
		var first := true
		for x in live:
			var c := x.clip
			var f := clampf(x.t * 30.0, 0.0, c.n - 1.0)
			var i0 := mini(int(f), maxi(0, c.n - 2))
			var u := f - i0
			var k0 := i0 * nb
			var k1 := k0 + (nb if c.n > 1 else 0)
			var Q := c.q
			var w := x.w
			all += w
			p += c.p[i0].lerp(c.p[mini(i0 + 1, c.n - 1)], u) * w
			if first:
				for i in range(a, b): sum[i] = Q[k0 + i].lerp(Q[k1 + i], u) * w
				first = false
			else:
				for i in range(a, b):
					var v := Q[k0 + i].lerp(Q[k1 + i], u)
					sum[i] += v * (w if v.dot(sum[i]) >= 0.0 else -w)
		for i in range(a, b):
			var v := sum[i].normalized()
			q[i] = Quaternion(v.x, v.y, v.z, v.w)
		return p / all

func clips() -> PackedStringArray:
	return PackedStringArray(S.clips.keys())

func has_clip(n: String) -> bool:
	return S.clips.has(n)

## Seconds a movement lasts.
func span(n: String) -> float:
	return S.clips[n].t if S.clips.has(n) else 0.0

var _k := 20.0
var _rate := 1.0

## Goes over to a movement and stays in it: rate its speed, fade the seconds the change takes. The same one again only changes its speed;
## one that does not go round begins from its start each time it is gone over to.
func play(n: String, rate := 1.0, fade := 0.15) -> void:
	if not S.clips.has(n): return
	if n != now and not S.clips[n].loop: low.act(n).t = 0.0
	now = n
	_rate = rate
	_k = 3.0 / maxf(fade, 0.001)

## A movement put at a place in it, u from 0 to 1, for one who moves its time himself.
func play_at(n: String, u: float, fade := 0.15) -> void:
	if not S.clips.has(n): return
	play(n, 0.0, fade)
	low.act(n).set_part(u)

## One frame of the movements alone. People and beasts near the eye go through Man and Paws instead (docs/state/figures.md).
func tick(dt: float) -> void:
	pale(dt)
	if fall:
		fall.tick(dt)
		return
	if now == "": now = "idle"
	low.mix(now, _rate, dt, _k)
	low.advance(dt)
	if not seen(): return
	sample()
	write()

## The movements as they stand now, into q and at.
func sample() -> void:
	at = low.sample(q, at)
	if up: up.sample(q, at)

## The pose given to the skin, and what he holds put where his hands are.
func write() -> void:
	_posed = true
	for i in q.size(): sk.set_bone_pose_rotation(i, q[i])
	sk.set_bone_pose_position(S.root, at)
	for i in _shift(): sk.set_bone_pose_position(i, _moved[i])
	_lap()
	hang()

## The skirt of a coat to the knees: four bones that lie on the thighs and do nothing until both thighs are raised and he sits. Then the cloth between his legs sinks (lap)
## and what he sits on is drawn up flat under him (tail), or it stood out over his knees like an open bucket. tools/sculpt/mend.py, lap() gives them their cloth.
## The lesser raised of the two is at most 37 degrees up in a run, 77 and more in a seat.
const LAP := 0.28                             ## how far the cloth between his legs sinks back toward how it hangs as he stands
const TAIL := Vector3(0.92, 1.0, 0.6)         ## how close the cloth under him lies to the thigh, across it and through it
var _sat := 0.0
func _lap() -> void:
	if S.lap.is_empty(): return
	var k := 1.0 - smoothstep(0.21, 0.5, maxf((q[1] * Vector3.UP).dot(S.thigh[0] * Vector3.UP), (q[5] * Vector3.UP).dot(S.thigh[1] * Vector3.UP)))
	if k == 0.0 and _sat == 0.0: return
	_sat = k
	for i in 2:
		sk.set_bone_pose_rotation(S.lap[i], Quaternion().slerp((q[1 + 4 * i].inverse() * S.thigh[i]).normalized(), k * LAP))
		sk.set_bone_pose_scale(S.lap[i + 2], Vector3.ONE.lerp(TAIL, k))

var _moved := {}
var _posed := false
## The bones besides the one that carries the others that are not in their place just now (a grazing neck, a beast that has fallen): their numbers, and in _moved where they are.
func _shift() -> Array:
	for i: int in _moved: _moved[i] = S.rest[i].origin
	for x in low.live:
		if x.clip.more.is_empty(): continue
		var j := mini(int(x.t * 30.0), x.clip.n - 1)
		for i: int in x.clip.more: _moved[i] = _moved.get(i, S.rest[i].origin) + (x.clip.more[i][j] - S.rest[i].origin) * x.w
	return _moved.keys()

## The same for one who works out the bones himself (src/paws.gd): each bone's place against its parent, times k.
func offsets(into: PackedVector3Array, k: float) -> PackedVector3Array:
	for i: int in _shift(): into[i] = _moved[i] * k
	return into

## What hangs on him goes where the bones are.
func hang() -> void:
	var out := Transform3D(Basis.IDENTITY, Vector3(0, sleeve, 0))
	if over:
		for k in grip:
			var g: Array = S.grips[k]
			var i: int = g[0]
			var T := Transform3D(Basis(body.Ki * body.G[i]), body.Ki * body.P[i]) * (g[1] as Transform3D)
			var slip: float = body.right.slip if k == "R" else body.left.slip if k == "L" else 0.0      # a haft turns a little in the fist (Body._wrist)
			(grip[k] as Node3D).transform = T * Transform3D(Basis(Vector3(0, 0, 1), slip), Vector3.ZERO) if slip else T * out if k == "arm" and sleeve else T
		return
	for k in grip:
		var g: Array = S.grips[k]
		var T: Transform3D = sk.get_bone_global_pose(g[0]) * (g[1] as Transform3D)
		(grip[k] as Node3D).transform = T * out if k == "arm" and sleeve else T

## Where a bone is in the world now, and how it is turned. Names: "Hips", "Head", "RightHand" ...; a beast's "head", "chest", "fL_ft" ...
func bone(n: String) -> Transform3D:
	var i: int = S.at.get(n, -1)
	return global_transform * sk.get_bone_global_pose(i) if i >= 0 else global_transform

# ---------------------------------------------------------------- what he holds

## A place on him that things hang from, made when it is first asked for.
func place(where: String) -> Node3D:
	if grip.has(where): return grip[where]
	if not S.grips.has(where): return null
	var n := Node3D.new()
	add_child(n)
	grip[where] = n
	var g: Array = S.grips[where]
	n.transform = sk.get_bone_global_pose(g[0]) * (g[1] as Transform3D)
	return n

## Puts a thing in a hand ("R", "L"), on the arm ("arm", the shield) or on the body ("back", "shieldBack", "hip", "quiverHip"): its name, or a node of yours; "" or null takes it away.
func hold(where: String, item: Variant) -> Node3D:
	var n: String = item if item is String else ("own" if item else "")
	if held.has(where):
		if item is String and held_n[where] == n: return held[where]
		held[where].queue_free()
		held.erase(where)
		held_n.erase(where)
	if n == "": return null
	var g := place(where)
	var m: Node3D = item if item is Node3D else thing(n)
	if g == null or m == null: return null
	g.add_child(m)
	held[where] = m
	held_n[where] = n
	return m

## Something out of the world's models (src/things.gd). "a+b": b laid over a (the iron bound round a painted shield).
static func thing(n: String) -> MeshInstance3D:
	if n.contains("+"):
		var both := n.split("+")
		var under := thing(both[0])
		for i in range(1, both.size()): if under: under.add_child(thing(both[i]))
		return under
	var shape := Data.mesh(n)
	if shape == null: return null
	var m := MeshInstance3D.new()
	m.mesh = shape
	m.material_override = Main.it.things.mats.held if Main.it else null
	return m

# ---------------------------------------------------------------- who is worth the work

static var eye := Vector3.ZERO
static var ahead := Vector3.FORWARD
static var lens := 1.0                ## how much smaller things look than through his own lens of 54 degrees: a narrow one brings them near

## Where the eye is, told once a frame (src/view.gd).
static func look_from(c: Transform3D, fov := 54.0) -> void:
	eye = c.origin
	ahead = -c.basis.z
	lens = tan(deg_to_rad(fov) * 0.5) * 1.9626

## Whether he can be in the picture: before the eye, or so near it that his shadow may be. He who has never been posed counts as seen: else the first picture
## of him, after a quick turn of the head, has him with his arms straight out, as he was made.
func seen() -> bool:
	if not is_visible_in_tree(): return false
	if not _posed: return true
	var d := global_position - eye
	var l := d.length_squared()
	return l < 64.0 or l < 32400.0 and d.dot(ahead) > 0.15 * sqrt(l) - 2.0

# ---------------------------------------------------------------- death

## He falls: from where the blow came, how hard it was (1 a common one) and how fast he went over the ground. Near the eye he falls with weight (src/fall.gd: `fall.tick(dt)` once a
## frame, `fall.end()` when the body is taken up); far off, and the small ones, by the movement of dying.
func die(from := Vector3.ZERO, force := 1.0, going := Vector3.ZERO) -> void:
	Bedclothes.off(self)
	now = "death"
	_rate = 1.0
	_k = 30.0
	if fall or Fall.kind_of(self) == "" or not seen() or global_position.distance_to(eye) > Fall.FAR: return
	var u := global_position - from
	u.y = 0.0
	fall = Fall.new(self, going, u.normalized(), minf(1.8, force))
	if man:
		man.rest()
		for k in ["R", "L", "arm"]: fall.drop(k, going)

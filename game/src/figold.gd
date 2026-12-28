class_name FigOld
extends Node3D
## A person: skin, bones and finished movements out of figs.json. Moved by whoever owns it; this only holds the poses:
## one movement for the legs, one for the body over them, each passing into the next without a jump, and the feet set on the ground as it lies.

static var J: Dictionary = {}

const LOWER := ["Hips", "LeftUpLeg", "LeftLeg", "LeftFoot", "LeftToeBase", "RightUpLeg", "RightLeg", "RightFoot", "RightToeBase"]

var sk := Skeleton3D.new()
var clips: Dictionary
var P: PackedFloat32Array
var nb := 0
var par: PackedInt32Array
var low := PackedByteArray()          ## 1: a bone of the legs
var parts := {}                       ## name: MeshInstance3D
var grip := {}                        ## where things are held
var mat: ShaderMaterial
var q: Array[Quaternion] = []         ## the pose shown
var p: Array[Vector3] = []
var oq: Array[Quaternion] = []        ## what is left of the last movement, laid on the new one and fading
var op: Array[Vector3] = []
var fade := [0.0, 0.0]
var fade_t := [0.12, 0.12]
var was := ["", ""]
var phase := 0.0                      ## the steps' clock: every way of going shares it, so he changes pace on the same foot
var face: MeshInstance3D
var wink := 3.0
var mien := {"lids": 0.0, "brow": 0.0, "grit": 0.0}
var foot := {}                        ## bone numbers of the legs
var sink := 0.0
var lift := {"L": 0.0, "R": 0.0}
var spine := 0

static func make(who: String) -> FigOld:
	if J.is_empty(): J = Data.info("figs.json")
	var f := FigOld.new()
	f._build(who, J[who])
	return f

static func mat4(m: Array) -> Transform3D:
	return Transform3D(Vector3(m[0], m[1], m[2]), Vector3(m[4], m[5], m[6]), Vector3(m[8], m[9], m[10]), Vector3(m[12], m[13], m[14]))

func _build(who: String, o: Dictionary) -> void:
	clips = o.clips
	P = Data.bytes(who + "_poses.bin").to_float32_array()
	nb = o.bones.size()
	add_child(sk)
	var skin := Skin.new()
	for i in nb:
		var n: String = o.bones[i]
		sk.add_bone(n)
		var pr := int(o.par[i])
		par.append(pr)
		if pr >= 0: sk.set_bone_parent(i, pr)
		low.append(1 if n in LOWER else 0)
		if n == "Spine": spine = i
		foot[n] = i
		skin.add_bind(i, mat4(o.inv[i]) if o.inv[i] else Transform3D())
		q.append(Quaternion.IDENTITY); p.append(Vector3.ZERO)
		oq.append(Quaternion.IDENTITY); op.append(Vector3.ZERO)
	mat = ShaderMaterial.new()
	mat.shader = load("res://shaders/fig.gdshader")
	var b := Data.bytes(who + "_skin.bin")
	for s: Dictionary in o.meshes:
		var mi := MeshInstance3D.new()
		mi.mesh = _mesh(b, s)
		mi.skin = skin
		mi.material_override = mat
		mi.visible = s.vis
		sk.add_child(mi)
		mi.skeleton = NodePath("..")
		parts[s.name] = mi
		if s.has("morph"): face = mi
	for k: String in o.grips:
		var at := BoneAttachment3D.new()
		at.bone_name = o.bones[int(o.grips[k].bone)]
		sk.add_child(at)
		var g := Node3D.new()
		g.transform = mat4(o.grips[k].m)
		at.add_child(g)
		grip[k] = g

func _mesh(b: PackedByteArray, s: Dictionary) -> ArrayMesh:
	var n := int(s.nv)
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = b.slice(int(s.p), int(s.p) + n * 12).to_vector3_array()
	a[Mesh.ARRAY_NORMAL] = b.slice(int(s.n), int(s.n) + n * 12).to_vector3_array()
	a[Mesh.ARRAY_CUSTOM0] = b.slice(int(s.c), int(s.c) + n * 4)
	a[Mesh.ARRAY_BONES] = b.slice(int(s.b), int(s.b) + n * 16).to_int32_array()
	a[Mesh.ARRAY_WEIGHTS] = b.slice(int(s.w), int(s.w) + n * 16).to_float32_array()
	a[Mesh.ARRAY_INDEX] = b.slice(int(s.i), int(s.i) + int(s.ni) * 4).to_int32_array()
	var m := ArrayMesh.new()
	var shapes := []
	if s.has("morph"):
		m.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_RELATIVE
		var none := PackedVector3Array()
		none.resize(n)
		for q2: Array in s.morph:
			m.add_blend_shape(q2[0])
			var d := []
			d.resize(Mesh.ARRAY_MAX)
			d[Mesh.ARRAY_VERTEX] = b.slice(int(q2[1]), int(q2[1]) + n * 12).to_vector3_array()
			d[Mesh.ARRAY_NORMAL] = none
			shapes.append(d)
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, shapes, {}, Data.COLOUR)
	m.custom_aabb = AABB(Vector3(-2, -1.5, -2), Vector3(4, 4.5, 4))
	return m

func has_clip(n: String) -> bool:
	return clips.has(n)

## Seconds a movement lasts.
func span(n: String) -> float:
	var c: Dictionary = clips[n]
	return c.cyc if c.has("cyc") else c.n / 60.0

## The left and the right hand's shape: "loose" or "fist".
func hands(r: String, l: String) -> void:
	if not parts.has("fistR"): return
	parts.fistR.visible = r == "fist"
	parts.looseR.visible = r != "fist"
	parts.fistL.visible = l == "fist"
	parts.looseL.visible = l != "fist"

## Where in the poses a movement stands: t in seconds, or a part of the round for steps.
func _at(n: String, t: float) -> Vector2:
	var c: Dictionary = clips[n]
	var k := int(c.n)
	var f: float
	if c.has("cyc"): f = fposmod(t, 1.0) * k
	elif c.has("loop"): f = fposmod(t * 60.0, k)
	else: f = clampf(t * 60.0, 0.0, k - 1.0)
	var i := int(f)
	return Vector2(i, f - i)

func _bone(c: Dictionary, at: Vector2, i: int) -> Array:
	var k := int(c.n)
	var a := int(at.x)
	var b := (a + 1) % k if c.has("loop") else mini(a + 1, k - 1)
	var s := int(c.at)
	a = ((s + a) * nb + i) * 7
	b = ((s + b) * nb + i) * 7
	var u := at.y
	var x := Quaternion(P[a], P[a + 1], P[a + 2], P[a + 3])
	var y := Quaternion(P[b], P[b + 1], P[b + 2], P[b + 3])
	if x.dot(y) < 0.0: y = -y
	return [Quaternion(lerpf(x.x, y.x, u), lerpf(x.y, y.y, u), lerpf(x.z, y.z, u), lerpf(x.w, y.w, u)).normalized(),
		Vector3(lerpf(P[a + 4], P[b + 4], u), lerpf(P[a + 5], P[b + 5], u), lerpf(P[a + 6], P[b + 6], u))]

## Shows him: legs [clip, time, second clip, how much of it], body the same or null when the legs' movement is all of him.
## quick: how long the old pose takes to fade into the new.
func show_pose(dt: float, legs: Array, body: Variant, quick := 0.12) -> void:
	var keys := [legs[0], (body[0] if body else legs[0])]
	var la := [legs]
	if legs.size() > 3 and legs[3] > 0.001: la.append([legs[2], legs[1]])
	var lw: float = legs[3] if la.size() > 1 else 0.0
	var fresh := [keys[0] != was[0], keys[1] != was[1]]
	for k in 2:
		if fresh[k]:
			fade[k] = 1.0 if was[k] != "" else 0.0
			fade_t[k] = maxf(quick, 0.001)
		else:
			fade[k] = maxf(0.0, fade[k] - dt / fade_t[k])
	was = keys
	var hip_low := Quaternion.IDENTITY
	var A := [clips[legs[0]], _at(legs[0], legs[1])]
	var B := []
	if la.size() > 1: B = [clips[legs[2]], _at(legs[2], legs[1])]
	var C := []
	if body: C = [clips[body[0]], _at(body[0], body[1])]
	var hip_up := Quaternion.IDENTITY
	if body: hip_up = _bone(C[0], C[1], 0)[0]
	for i in nb:
		var up := body != null and low[i] == 0
		var r: Array
		if up:
			r = _bone(C[0], C[1], i)
			if i == spine: r[0] = hip_low.inverse() * hip_up * r[0]   # his chest keeps to its own movement, whatever his hips do under it
		else:
			r = _bone(A[0], A[1], i)
			if lw > 0.0:
				var r2 := _bone(B[0], B[1], i)
				r[0] = (r[0] as Quaternion).slerp(r2[0], lw)
				r[1] = (r[1] as Vector3).lerp(r2[1], lw)
			if i == 0: hip_low = r[0]
		var l := 0 if low[i] else 1
		var tq: Quaternion = r[0]
		var tp: Vector3 = r[1]
		if fresh[l]:
			oq[i] = (q[i] * tq.inverse()).normalized()
			if oq[i].w < 0.0: oq[i] = -oq[i]
			op[i] = p[i] - tp
		if fade[l] > 0.0:
			var w: float = fade[l]
			w = w * w * (3.0 - 2.0 * w)
			q[i] = Quaternion.IDENTITY.slerp(oq[i], w) * tq
			p[i] = tp + op[i] * w
		else:
			q[i] = tq
			p[i] = tp

## The feet on the ground as it lies: `floor_at` gives its height; how much, 0 to 1.
func plant(dt: float, floor_at: Callable, much: float) -> void:
	var X := global_transform
	var g := {}
	var hips := Transform3D(Basis(q[0]), p[0])
	var down := 0.0
	for s in ["Left", "Right"]:
		var a: int = foot[s + "UpLeg"]
		var b: int = foot[s + "Leg"]
		var c: int = foot[s + "Foot"]
		var ta := hips * Transform3D(Basis(q[a]), p[a])
		var tb := ta * Transform3D(Basis(q[b]), p[b])
		var tc := tb * Transform3D(Basis(q[c]), p[c])
		var w := X * (tc.origin + tc.basis.y.normalized() * 0.06)
		var h: float = clampf(floor_at.call(w.x, w.z) - X.origin.y, -0.45, 0.45) * much
		lift[s[0]] = lerpf(lift[s[0]], h, 1.0 - exp(-24.0 * dt))
		g[s] = [a, b, c, ta, tb, tc, w]
		down = minf(down, lift[s[0]])
	sink = lerpf(sink, down, 1.0 - exp(-18.0 * dt))
	p[0].y += sink
	hips = Transform3D(Basis(q[0]), p[0])
	for s in g:
		var e: Array = g[s]
		var a: int = e[0]
		var ta := hips * Transform3D(Basis(q[a]), p[a])
		var tb := ta * Transform3D(Basis(q[e[1]]), p[e[1]])
		var tc := tb * Transform3D(Basis(q[e[2]]), p[e[2]])
		var goal := tc.origin + Vector3(0, lift[s[0]] - sink, 0)
		_reach(a, e[1], hips, ta, tb.origin, tc.origin, goal)
		# the sole lies as the ground does
		if much > 0.5:
			var w: Vector3 = e[6]
			var n := X.basis.inverse() * Vector3(floor_at.call(w.x - 0.12, w.z) - floor_at.call(w.x + 0.12, w.z), 0.24, floor_at.call(w.x, w.z - 0.12) - floor_at.call(w.x, w.z + 0.12)).normalized()
			var near := clampf(1.0 - (tc.origin.y - 0.10) / 0.12, 0.0, 1.0)
			var tilt := Quaternion(Vector3.UP, n)
			tilt = Quaternion.IDENTITY.slerp(tilt, near)
			ta = hips * Transform3D(Basis(q[a]), p[a])
			tb = ta * Transform3D(Basis(q[e[1]]), p[e[1]])
			q[e[2]] = (tb.basis.get_rotation_quaternion().inverse() * tilt * tc.basis.get_rotation_quaternion()).normalized()

## Thigh and shin turned so that the ankle comes to its goal, the knee kept on its side.
func _reach(a: int, b: int, top: Transform3D, ta: Transform3D, knee: Vector3, ankle: Vector3, goal: Vector3) -> void:
	var h := ta.origin
	var l1 := h.distance_to(knee)
	var l2 := knee.distance_to(ankle)
	var d := goal - h
	var L := clampf(d.length(), 0.05, (l1 + l2) * 0.999)
	d = d.normalized()
	var x := (L * L + l1 * l1 - l2 * l2) / (2.0 * L)
	var bend := knee - h
	bend = bend - d * bend.dot(d)
	if bend.length() < 1e-4: bend = ta.basis.z - d * ta.basis.z.dot(d)
	bend = bend.normalized()
	var k := h + d * x + bend * sqrt(maxf(0.0, l1 * l1 - x * x))
	var r1 := Quaternion((knee - h).normalized(), (k - h).normalized())
	var wa := (r1 * ta.basis.get_rotation_quaternion()).normalized()
	var wb := (r1 * (ta.basis.get_rotation_quaternion() * q[b])).normalized()
	var shin := r1 * (ankle - knee)
	wb = (Quaternion(shin.normalized(), (h + d * L - k).normalized()) * wb).normalized()
	q[a] = (top.basis.get_rotation_quaternion().inverse() * wa).normalized()
	q[b] = (wa.inverse() * wb).normalized()

func done(dt: float, hard := 0.0, hurt := false, shut := false) -> void:
	for i in nb:
		sk.set_bone_pose_rotation(i, q[i])
		sk.set_bone_pose_position(i, p[i])
	if face:
		wink -= dt
		if wink < -0.16: wink = 2.4 + randf() * 3.6
		mien.lids = lerpf(mien.lids, 1.0, 1.0 - exp(-8.0 * dt)) if shut else sin(PI * minf(1.0, -wink / 0.16)) if wink < 0.0 else 0.6 if hurt else 0.0
		mien.brow = lerpf(mien.brow, 0.0 if shut else 1.0 if hurt else hard, 1.0 - exp(-9.0 * dt))
		mien.grit = lerpf(mien.grit, 1.0 if hurt or hard > 0.95 else 0.0, 1.0 - exp(-16.0 * dt))
		for k in mien:
			var i := face.find_blend_shape_by_name(k)
			if i >= 0: face.set_blend_shape_value(i, mien[k])

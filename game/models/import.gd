@tool
extends EditorScenePostImport
## What Godot runs on every model here when it brings it in (it is named in each .glb.import): reads the .glb itself and lays it out as src/fig.gd wants it.
## The bones of a person come in one order (PERSON), so that legs and body can go by movements of their own; every movement is laid out as finished poses,
## thirty a second, ready to be mixed; the colours keep their depth in the dark (an 8 bit linear colour would not); far shapes are made for the distance.

## The order of a person's bones: the hips, the legs, and from SPLIT on the body. What hangs (braids, capes) comes after and has no movement of its own.
const PERSON := ["Hips", "LeftUpLeg", "LeftLeg", "LeftFoot", "LeftToeBase", "RightUpLeg", "RightLeg", "RightFoot", "RightToeBase",
	"Spine", "Spine1", "Spine2", "Neck", "Head", "LeftShoulder", "LeftArm", "LeftForeArm", "LeftHand", "RightShoulder", "RightArm", "RightForeArm", "RightHand",
	"braidA", "braidB", "hairA", "hairB", "capeL1", "capeL2", "capeL3", "capeM1", "capeM2", "capeM3", "capeR1", "capeR2", "capeR3",
	"lapL", "lapR", "tailL", "tailR"]
const OWN := 22
## The movements that go round: the last pose passes into the first.
const LOOPS := ["idle", "idle_look", "walk", "jog", "run", "trot", "sneak", "sneak_walk", "swim", "tread", "carry", "row", "lie", "block", "graze", "alert", "peck", "rest", "sit", "sit_ground", "hammer", "talk", "howl",
	"idle_arms", "idle_hip", "idle_clasp", "listen", "eat", "drink", "sit_eat", "sit_drink", "tend", "sleep", "bless", "pickup", "interact"]
const FPS := 30.0

var j: Dictionary
var bin: PackedByteArray

func _post_import(scene: Node) -> Object:
	scene.free()
	return build(get_source_file())

func build(file: String) -> Node3D:
	var b := FileAccess.get_file_as_bytes(file)
	var n := b.decode_u32(12)
	j = JSON.parse_string(b.slice(20, 20 + n).get_string_from_utf8())
	bin = b.slice(20 + n + 8)
	var nodes: Array = j.nodes
	var up := {}
	for i in nodes.size():
		for c in nodes[i].get("children", []): up[int(c)] = i
	# the bones, in the order wanted
	var joints: Array = j.skins[0].joints.map(func(q: float) -> int: return int(q))
	var name_of := func(i: int) -> String: return String(nodes[i].name).replace("mixamorig", "").replace(":", "").replace(".", "")
	var order: Array = []
	if joints.any(func(q: int) -> bool: return name_of.call(q) == "Hips"):
		for w in PERSON:
			for q: int in joints:
				if name_of.call(q) == w: order.append(q)
	else:
		var go := func(self_: Callable, q: int) -> void:
			order.append(q)
			for c in nodes[q].get("children", []):
				if int(c) in joints: self_.call(self_, int(c))
		for q: int in joints:
			if not up.get(q, -1) in joints: go.call(go, q)
	assert(order.size() == joints.size())
	var root := Node3D.new()
	root.name = file.get_file().get_basename()
	var sk := Skeleton3D.new()
	sk.name = "Bones"
	root.add_child(sk)
	sk.owner = root
	var own := OWN if name_of.call(order[0]) == "Hips" else order.size()
	# what stands over the first bone is laid into it
	var over := Transform3D()
	var a: int = up.get(order[0], -1)
	while a >= 0:
		over = _local(nodes[a]) * over
		a = up.get(a, -1)
	for i in order.size():
		var q: int = order[i]
		sk.add_bone(name_of.call(q))
		var p: int = order.find(up.get(q, -1))
		if p >= 0: sk.set_bone_parent(i, p)
		var t := _local(nodes[q])
		sk.set_bone_rest(i, over * t if p < 0 else t)
	sk.reset_bone_poses()
	var skin := Skin.new()
	var inv := _floats(int(j.skins[0].inverseBindMatrices))
	for i in joints.size():
		var m := inv.slice(i * 16, i * 16 + 16)
		skin.add_bind(order.find(joints[i]), Transform3D(Vector3(m[0], m[1], m[2]), Vector3(m[4], m[5], m[6]), Vector3(m[8], m[9], m[10]), Vector3(m[12], m[13], m[14])))
	for d: Dictionary in nodes:
		if not d.has("mesh"): continue
		var mi := MeshInstance3D.new()
		mi.name = String(d.name)
		mi.mesh = _mesh(j.meshes[int(d.mesh)])
		mi.skin = skin
		sk.add_child(mi)
		mi.owner = root
		if file.get_file() == "hero.glb" and String(d.name) in ["body", "face"]:      # the same without what a helm covers: his hair stands out further than iron does
			var h := MeshInstance3D.new()
			h.name = String(d.name) + "_helm"
			h.mesh = _mesh(j.meshes[int(d.mesh)], true)
			h.skin = skin
			sk.add_child(h)
			h.owner = root
	var clips := {}
	for c: Dictionary in j.get("animations", []): clips[c.name] = _clip(c, order.slice(0, own), over, sk)
	root.set_meta("clips", clips)
	root.set_meta("own", own)
	return root

func _local(d: Dictionary) -> Transform3D:
	var q: Array = d.get("rotation", [0, 0, 0, 1])
	var t: Array = d.get("translation", [0, 0, 0])
	return Transform3D(Basis(Quaternion(q[0], q[1], q[2], q[3]).normalized()), Vector3(t[0], t[1], t[2]))

func _bytes(i: int) -> PackedByteArray:
	var a: Dictionary = j.accessors[i]
	var n: int = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}[a.type] * {5121: 1, 5123: 2, 5125: 4, 5126: 4}[int(a.componentType)]
	if a.has("sparse"):   # nought all over but for a few (a face whose lids close)
		var few: Dictionary = a.sparse
		var all := PackedByteArray()
		all.resize(n * int(a.count))
		var iv: Dictionary = j.bufferViews[int(few.indices.bufferView)]
		var vv: Dictionary = j.bufferViews[int(few.values.bufferView)]
		var io := int(iv.get("byteOffset", 0)) + int(few.indices.get("byteOffset", 0))
		var vo := int(vv.get("byteOffset", 0)) + int(few.values.get("byteOffset", 0))
		var wide: int = {5121: 1, 5123: 2, 5125: 4}[int(few.indices.componentType)]
		for k in int(few.count):
			var at: int = bin.decode_u32(io + k * 4) if wide == 4 else (bin.decode_u16(io + k * 2) if wide == 2 else bin[io + k])
			for b in n: all[at * n + b] = bin[vo + k * n + b]
		return all
	var v: Dictionary = j.bufferViews[int(a.bufferView)]
	assert(int(v.get("byteStride", n)) == n)
	var o := int(v.get("byteOffset", 0)) + int(a.get("byteOffset", 0))
	return bin.slice(o, o + n * int(a.count))

func _floats(i: int) -> PackedFloat32Array:
	return _bytes(i).to_float32_array()

## Whether a corner of his head lies under a helm: above its rim, that is highest over the brow and lowest at the neck.
static func under_helm(p: Vector3) -> bool:
	if p.y < 1.70: return false
	var a := absf(atan2(p.x, p.z + 0.03))
	return p.y > 1.5735 + 0.0101 * (18.3 - 1.9 * smoothstep(0.6, 1.2, a) - 2.2 * smoothstep(1.9, 2.6, a))

func _mesh(d: Dictionary, helmed := false) -> ArrayMesh:
	var im := ImporterMesh.new()
	var names: Array = d.get("extras", {}).get("targetNames", [])
	if names.size():
		im.set_blend_shape_mode(Mesh.BLEND_SHAPE_MODE_RELATIVE)
		for n: String in names: im.add_blend_shape(n)
	var stuff := get_source_file().get_file() == "armoury.glb"      # what is of metal says so in its colour's fourth part, and where a corner lies at rest is kept: mail's rings are drawn by it
	for p: Dictionary in d.primitives:
		var a: Dictionary = p.attributes
		var pos := _bytes(int(a.POSITION)).to_vector3_array()
		var n := pos.size()
		var s := []
		s.resize(Mesh.ARRAY_MAX)
		s[Mesh.ARRAY_VERTEX] = pos
		s[Mesh.ARRAY_NORMAL] = _bytes(int(a.NORMAL)).to_vector3_array()
		var col := PackedByteArray()
		col.resize(n * 4)
		col.fill(255)
		if a.has("COLOR_0"):
			var c := _bytes(int(a.COLOR_0))
			var wide: int = {"VEC3": 3, "VEC4": 4}[j.accessors[int(a.COLOR_0)].type]
			for i in n * wide:
				if i % wide < 3: col[i / wide * 4 + i % wide] = _srgb(c.decode_u16(i * 2) / 65535.0)
				elif stuff: col[i / wide * 4 + 3] = roundi(c.decode_u16(i * 2) / 257.0)
		var ib := _bytes(int(p.indices))
		var ix := PackedInt32Array()
		if int(j.accessors[int(p.indices)].componentType) == 5125: ix = ib.to_int32_array()
		else:
			ix.resize(ib.size() / 2)
			for i in ix.size(): ix[i] = ib.decode_u16(i * 2)
		if helmed:
			var left := PackedInt32Array()
			for i in range(0, ix.size(), 3):
				if not (under_helm(pos[ix[i]]) and under_helm(pos[ix[i + 1]]) and under_helm(pos[ix[i + 2]])): left.append_array([ix[i], ix[i + 1], ix[i + 2]])
			ix = left
		if get_source_file().get_file() == "boar.glb": _bristles(pos, ix, col)
		s[Mesh.ARRAY_CUSTOM0] = col
		var jo := _bytes(int(a.JOINTS_0))
		var bones := PackedInt32Array()
		bones.resize(n * 4)
		for i in n * 4: bones[i] = jo[i]
		s[Mesh.ARRAY_BONES] = bones
		var w := _floats(int(a.WEIGHTS_0))
		for i in n:
			var t := w[i * 4] + w[i * 4 + 1] + w[i * 4 + 2] + w[i * 4 + 3]
			if t > 0.0:
				for k in 4: w[i * 4 + k] /= t
			else: w[i * 4] = 1.0
		s[Mesh.ARRAY_WEIGHTS] = w
		for i in range(0, ix.size(), 3):   # Godot counts the front of a face the other way round
			var q := ix[i + 1]
			ix[i + 1] = ix[i + 2]
			ix[i + 2] = q
		s[Mesh.ARRAY_INDEX] = ix
		var shapes := []
		for t: Dictionary in p.get("targets", []):
			var e := []
			e.resize(Mesh.ARRAY_MAX)
			e[Mesh.ARRAY_VERTEX] = _bytes(int(t.POSITION)).to_vector3_array()
			var none := PackedVector3Array()
			none.resize(n)
			e[Mesh.ARRAY_NORMAL] = none
			shapes.append(e)
		var form := Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
		if stuff:
			var at := PackedFloat32Array()
			for v in pos: at.append_array([v.x, v.y, v.z])
			s[Mesh.ARRAY_CUSTOM1] = at
			form |= Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, s, shapes, {}, null, "", form)
	im.generate_lods(25.0, 60.0, [])
	return im.get_mesh()

## The boar's coat is tufts, each a piece by itself: how far out on its tuft a corner is goes into the colour's fourth part (255 at the root and on everything else), and
## the figures' shader raises it by that when he is angry. The crest along the back rises most, the coat over the shoulders a little.
func _bristles(pos: PackedVector3Array, ix: PackedInt32Array, col: PackedByteArray) -> void:
	var known := {}
	var same := PackedInt32Array()      # corners at one place are one
	for p in pos:
		var k := Vector3i((p * 10000.0).round())
		if not known.has(k): known[k] = known.size()
		same.append(known[k])
	var up := PackedInt32Array(range(known.size()))
	var top := func(a: int) -> int:
		while up[a] != a:
			up[a] = up[up[a]]
			a = up[a]
		return a
	for i in range(0, ix.size(), 3):
		var a: int = top.call(same[ix[i]])
		for k in 2: up[top.call(same[ix[i + 1 + k]])] = a
	var tufts := {}
	for i in pos.size():
		var k: int = top.call(same[i])
		if not tufts.has(k): tufts[k] = PackedInt32Array()
		tufts[k].append(i)
	for k: int in tufts:
		var L: PackedInt32Array = tufts[k]
		if L.size() > 34: continue
		var box := AABB(pos[L[0]], Vector3.ZERO)
		var least := INF
		var most := -INF
		for i in L:
			box = box.expand(pos[i])
			var d := pos[i].y * 0.6 - pos[i].z * 0.8      # they lie back and up
			least = minf(least, d)
			most = maxf(most, d)
		var mid := box.get_center()
		var much := 1.0 if absf(mid.x) < 0.045 and mid.y > 0.66 and mid.z > -0.5 else 0.35 * smoothstep(0.55, 0.72, mid.y)
		if much < 0.02 or most - least < 0.005: continue
		for i in L: col[i * 4 + 3] = 255 - roundi(255.0 * much * (pos[i].y * 0.6 - pos[i].z * 0.8 - least) / (most - least))

func _srgb(c: float) -> int:
	return clampi(roundi(255.0 * (c * 12.92 if c <= 0.0031308 else 1.055 * pow(c, 1.0 / 2.4) - 0.055)), 0, 255)

## A movement as whole poses: for each thirtieth of a second the turning of every bone (q), and where those bones are that move at all (p).
func _clip(c: Dictionary, order: Array, over: Transform3D, sk: Skeleton3D) -> Dictionary:
	var loop: bool = c.name in LOOPS
	var t0 := INF
	var t1 := 0.0
	for s: Dictionary in c.samplers:
		var a: Dictionary = j.accessors[int(s.input)]
		t0 = minf(t0, a.min[0])
		t1 = maxf(t1, a.max[0])
	var n := maxi(1, roundi((t1 - t0) * FPS)) + 1
	var nb := order.size()
	var q := PackedVector4Array()
	q.resize((n + (1 if loop else 0)) * nb)
	for i in nb:
		var r := sk.get_bone_rest(i).basis.get_rotation_quaternion()
		for f in n: q[f * nb + i] = Vector4(r.x, r.y, r.z, r.w)
	var p := {}
	var turn := over.basis.get_rotation_quaternion()
	for h: Dictionary in c.channels:
		var i := order.find(int(h.target.node))
		if i < 0 or h.target.path == "scale": continue
		var s: Dictionary = c.samplers[int(h.sampler)]
		var ts := _floats(int(s.input))
		var v := _floats(int(s.output))
		var step: bool = s.get("interpolation", "LINEAR") == "STEP"
		var spot := PackedVector3Array()
		var rest := sk.get_bone_rest(i)
		var most := 0.0
		var k := 0
		var last := Vector4(q[i])
		for f in n:
			var t := t0 + f / FPS
			while k < ts.size() - 2 and ts[k + 1] <= t + 1e-5: k += 1
			var k2 := mini(k + 1, ts.size() - 1)
			var u := clampf((t - ts[k]) / (ts[k2] - ts[k]), 0.0, 1.0) if k2 > k else 0.0
			if step: u = 0.0 if u < 0.9999 else 1.0
			if h.target.path == "rotation":
				var x := Quaternion(v[k * 4], v[k * 4 + 1], v[k * 4 + 2], v[k * 4 + 3]).normalized().slerp(Quaternion(v[k2 * 4], v[k2 * 4 + 1], v[k2 * 4 + 2], v[k2 * 4 + 3]).normalized(), u)
				if i == 0: x = turn * x
				var w := Vector4(x.x, x.y, x.z, x.w)
				if w.dot(last) < 0.0: w = -w
				last = w
				q[f * nb + i] = w
			else:
				var x := Vector3(v[k * 3], v[k * 3 + 1], v[k * 3 + 2]).lerp(Vector3(v[k2 * 3], v[k2 * 3 + 1], v[k2 * 3 + 2]), u)
				if i == 0: x = over * x
				spot.append(x)
				most = maxf(most, x.distance_to(rest.origin))
		if spot.size() and (most > 0.001 or i == 0):
			if loop: spot.append(spot[0])
			p[i] = spot
	if loop:
		for i in nb:
			var w := q[i]
			q[n * nb + i] = w if w.dot(q[(n - 1) * nb + i]) >= 0.0 else -w
		n += 1
	return {"n": n, "t": (n - 1) / FPS, "loop": loop, "q": q, "p": p}

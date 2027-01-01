extends SceneTree
## The washing lines cut in two, the line with its posts and the washing on it, so that it can be hung out and taken in (src/traces.gd):
##   python tools/sculpt/cut_line.py

const OUT := "../assets/models/shapes/"

func _init() -> void:
	var dir := ProjectSettings.globalize_path("res://") + OUT
	var list := {}
	for i in [1, 2]:
		for l in 2:
			var m: ArrayMesh = load("res://shapes/washLine_%d.%d.res" % [i, l])
			var parts := _cut(m)
			for k: String in parts:
				var n := "life_line%s_%d" % [k, i]
				ResourceSaver.save(parts[k], dir + "%s.%d.res" % [n, l], ResourceSaver.FLAG_COMPRESS)
				var b: AABB = parts[k].get_aabb()
				if l == 0: list[n] = {"mat": "thing", "box": [[_r(b.position.x), _r(b.position.z), _r(b.position.y)], [_r(b.end.x), _r(b.end.z), _r(b.end.y)]], "n": 2}
				print(n, " ", l, " ", (parts[k].surface_get_arrays(0)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3, " triangles ", b)
	print("LIST ", JSON.stringify(list))
	quit()

static func _r(v: float) -> float: return snappedf(v, 0.001)

## By its pieces, each a net of corners that hang together: what reaches the posts, or is long as the rope, is the line; the rest hangs on it.
func _cut(m: ArrayMesh) -> Dictionary:
	var a := m.surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var up := PackedInt32Array(range(v.size()))
	var same := {}
	for i in v.size():
		var k := v[i].snapped(Vector3.ONE * 0.0005)
		if same.has(k): up[_root(up, i)] = _root(up, same[k])
		else: same[k] = i
	for i in ix.size() / 3: for j in 2: up[_root(up, ix[i * 3 + j])] = _root(up, ix[i * 3 + 2])
	var box := {}
	for i in v.size():
		var r := _root(up, i)
		box[r] = (box[r] as AABB).expand(v[i]) if box.has(r) else AABB(v[i], Vector3.ZERO)
	var L := {"Bare": PackedInt32Array(), "Wash": PackedInt32Array()}
	for i in ix.size() / 3:
		var b: AABB = box[_root(up, ix[i * 3])]
		var line := b.position.x < -2.0 or b.end.x > 2.0 or b.size.x > 2.4 or b.position.y < 0.6
		L["Bare" if line else "Wash"].append_array(ix.slice(i * 3, i * 3 + 3))
	var o := {}
	for k: String in L:
		var used := {}
		var to := PackedInt32Array()
		for i in L[k]:
			if not used.has(i): used[i] = used.size()
			to.append(used[i])
		var b := []
		b.resize(Mesh.ARRAY_MAX)
		for c in Mesh.ARRAY_MAX:
			if a[c] == null or c == Mesh.ARRAY_INDEX: continue
			var n: int = a[c].size() / v.size()
			var T: Variant = a[c].slice(0, 0)
			for i: int in used: T.append_array(a[c].slice(i * n, i * n + n))
			b[c] = T
		b[Mesh.ARRAY_INDEX] = to
		var n := ArrayMesh.new()
		n.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b, [], {}, Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		o[k] = n
	return o

static func _root(up: PackedInt32Array, i: int) -> int:
	while up[i] != i: i = up[i]
	return i

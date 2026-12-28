extends SceneTree
## Gives every leaf of the birches, oaks and elms the twig it hangs on: where each of its corners goes when the leaf is off (CUSTOM1: xyz the way there, w a number of the leaf's own).
## The twigs grow out from the branches, leaf by leaf, each from what is nearest and nearest to the wood, and are thicker the more they bear. The shader (thing.gdshaderinc, TWIG)
## lets a leaf shrink to its twig in autumn's end and unfold from it in spring. Run after shapes.gd:
##   engine/Godot_v4.8-stable_win64_console.exe --path game --headless --script "C:/dev/SG 3D/tools/export/twigs.gd"

const FLAGS := (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_HALF << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT) | Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES
const CELL := 0.45
const REACH := 3                 ## cells looked through for something to grow from
const LONGER := 0.35             ## how much a long way back to the wood counts against a place

func _init() -> void:
	var list: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/home/shapes.json"))
	for name: String in list:
		if list[name].mat != "tree": continue
		for l in int(list[name].n):
			var f := "res://shapes/%s.%d.res" % [name, l]
			ResourceSaver.save(_twigs(load(f), 1.0 if l == 0 else 3.2), f, ResourceSaver.FLAG_COMPRESS)
	print("twigs done")
	quit()

func _twigs(m: ArrayMesh, wide: float) -> ArrayMesh:
	var brush: GDScript = load("res://src/brush.gd")
	var a: Array = m.surface_get_arrays(0)
	var p: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var c: PackedByteArray = a[Mesh.ARRAY_CUSTOM0]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	a[Mesh.ARRAY_CUSTOM1] = null
	var bare := ArrayMesh.new()
	bare.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	var mid: PackedFloat32Array = brush.whole(bare).surface_get_arrays(0)[Mesh.ARRAY_CUSTOM1]
	# leaves are green and sway; the rest is wood
	var leaves := {}
	var green := PackedByteArray()
	green.resize(p.size())
	for i in p.size():
		if c[i * 4 + 1] > maxi(c[i * 4], c[i * 4 + 2]) * 1.02 and c[i * 4 + 3] > 30:
			green[i] = 1
			var k := Vector3(mid[i * 3], mid[i * 3 + 1], mid[i * 3 + 2])
			if not leaves.has(k): leaves[k] = PackedInt32Array()
			leaves[k].append(i)
	# what they grow from: points all over the wood
	var at := PackedVector3Array()
	var way := PackedFloat32Array()
	var from := PackedInt32Array()
	var bears := PackedInt32Array()
	var grid := {}
	var add := func(q: Vector3, w: float, f: int) -> void:
		var g := Vector3i((q / CELL).floor())
		if not grid.has(g): grid[g] = PackedInt32Array()
		grid[g].append(at.size())
		at.append(q); way.append(w); from.append(f); bears.append(1)
	for t in range(0, ix.size(), 3):
		if green[ix[t]]: continue
		var u := p[ix[t]]
		var v := p[ix[t + 1]]
		var w := p[ix[t + 2]]
		if maxf(u.y, maxf(v.y, w.y)) < 1.4: continue
		var n := clampi(ceili(maxf(u.distance_to(v), maxf(v.distance_to(w), w.distance_to(u))) / 0.20), 1, 40)
		for j in n: add.call(u.lerp(v, (j + 0.5) / n) if u.distance_to(v) >= u.distance_to(w) else u.lerp(w, (j + 0.5) / n), 0.0, -1)
	var wood := at.size()
	# from the wood outwards
	var order := []
	for k: Vector3 in leaves:
		var best := 1e9
		for r in range(1, 9):
			for g in _shell(Vector3i((k / CELL).floor()), r - 1):
				if grid.has(g):
					for q: int in grid[g]: best = minf(best, k.distance_squared_to(at[q]))
			if best < (r - 1) * (r - 1) * CELL * CELL: break
		order.append([best, k])
	order.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	var node := {}
	for o: Array in order:
		var k: Vector3 = o[1]
		var best := 1e9
		var b := -1
		for r in REACH + 5:
			if b >= 0 and r > REACH: break
			for g in _shell(Vector3i((k / CELL).floor()), r):
				if grid.has(g):
					for q: int in grid[g]:
						var d := k.distance_to(at[q]) + way[q] * LONGER
						if d < best:
							best = d
							b = q
		var big: bool = leaves[k].size() > 8        # the soft lump under the far shape's leaves: it goes altogether
		if b < 0: b = 0
		node[k] = [at.size() if not big else -1, b]
		if not big: add.call(k, way[b] + k.distance_to(at[b]), b)
	for i in range(at.size() - 1, wood - 1, -1): bears[from[i]] += bears[i]
	# each leaf laid along its twig
	var out := PackedByteArray()
	out.resize(p.size() * 8)
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 7
	for k: Vector3 in leaves:
		var b: int = node[k][1]
		var me: int = node[k][0]
		var A := at[b]
		var L: PackedInt32Array = leaves[k]
		var own := rnd.randf_range(0.05, 1.0) if me >= 0 else 1.5      # over 1: a lump, gone in spring too
		# its longest way, and across it
		var far := 0.0
		var e := Vector3.UP
		for i in L:
			for j in L:
				if L.size() < 9 and p[i].distance_squared_to(p[j]) > far:
					far = p[i].distance_squared_to(p[j])
					e = p[j] - p[i]
		var len := maxf(e.length(), 1e-4)
		e /= len
		var s := Vector3.ZERO
		for i in L:
			var q := p[i] - k
			q -= e * q.dot(e)
			if q.length_squared() > s.length_squared(): s = q
		var half := maxf(s.length(), 1e-4)
		s /= half
		var dir := (k - A).normalized()
		var side := dir.cross(Vector3(rnd.randf() - 0.5, rnd.randf() - 0.5, rnd.randf() - 0.5)).normalized()
		var w := 0.0 if me < 0 else clampf(0.0036 * sqrt(float(bears[me])), 0.0042, 0.016) * wide
		for i in L:
			var to := A
			if me >= 0:
				var u := clampf((p[i] - k).dot(e) / len + 0.5, 0.0, 1.0)
				to = A.lerp(k + dir * 0.03, u) + side * (p[i] - k).dot(s) / half * w * (1.15 - 0.55 * u)
			var d := to - p[i]
			out.encode_half(i * 8, d.x)
			out.encode_half(i * 8 + 2, d.y)
			out.encode_half(i * 8 + 4, d.z)
			out.encode_half(i * 8 + 6, own)
	a[Mesh.ARRAY_CUSTOM1] = out
	var o := ArrayMesh.new()
	o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, FLAGS)
	print(leaves.size(), " leaves on ", wood, " points of wood")
	return o

## The cells just r away.
func _shell(g: Vector3i, r: int) -> Array[Vector3i]:
	var l: Array[Vector3i] = []
	for x in range(-r, r + 1):
		for y in range(-r, r + 1):
			for z in range(-r, r + 1):
				if maxi(absi(x), maxi(absi(y), absi(z))) == r: l.append(g + Vector3i(x, y, z))
	return l

extends RefCounted
## What is drawn of the villages' houses, made of what is drawn of the player's own (homes_make.gd): each shape simplified, leant and cut as the card does it for his (shaders/cut.gdshaderinc), so that a village asks the card for nothing but plain shapes.
## A heap of triangles: v its points, n their normals, c their colours (four bytes each), i the corners.

class Heap:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedByteArray()
	var i := PackedInt32Array()
	var u := PackedVector2Array()      ## where in which sheet (homes_thatch.gd); empty, or nought for a corner that has its own colour

const Thatch := preload("res://tests/homes_thatch.gd")
const LIGHT := 0.12              ## metres from black to white, for what is of wood; straw is all light and dark, and has more corners than it needs already
static var _coarse := {}

## A shape with as few triangles as leave it within so many metres of itself. In the editor's own simplifier (ImporterMesh): colours follow their corners.
## strokes: the clay has the hand's strokes lying loose on its skin (tools/sculpt/lined.py), which the simplifier takes at random and draws out long: 1 lays them back whole, -1 leaves them out, for afar.
static func coarse(m: Mesh, err: float, light := 0.0, strokes := 0) -> Heap:
	var key := "%d %.4f %.3f %d" % [m.get_instance_id(), err, light, strokes]
	if _coarse.has(key): return _coarse[key]
	var h := Heap.new()
	for s in m.get_surface_count():
		var a := m.surface_get_arrays(s)
		var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		var loose := PackedInt32Array()
		if strokes != 0:
			var two := _strokes(a[Mesh.ARRAY_VERTEX], idx)
			loose = two[1]
			a[Mesh.ARRAY_INDEX] = two[0]
			idx = two[0]
		if err > 0.0:
			# it looks at the form alone: the rings in the end of a log went, and the knots in the planks. So every corner is held out by its lightness while it reckons
			var form := a.duplicate()
			var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX].duplicate()
			var N: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
			var C: PackedByteArray = a[Mesh.ARRAY_CUSTOM0]
			for j in V.size(): V[j] += N[j] * (C[j * 4] * 0.35 + C[j * 4 + 1] * 0.5 + C[j * 4 + 2] * 0.15) / 255.0 * light
			form[Mesh.ARRAY_VERTEX] = V
			var q := ImporterMesh.new()
			q.add_surface(Mesh.PRIMITIVE_TRIANGLES, form, [], {}, null, "", Data.COLOUR)
			q.generate_lods(25.0, 60.0, [])
			idx = q.get_surface_arrays(0)[Mesh.ARRAY_INDEX]
			var scale := 1.0
			for l in q.get_surface_lod_count(0):
				if q.get_surface_lod_size(0, l) * scale > err: break
				idx = q.get_surface_lod_indices(0, l)
		var from := h.v.size()
		h.v.append_array(a[Mesh.ARRAY_VERTEX])
		h.n.append_array(a[Mesh.ARRAY_NORMAL])
		h.c.append_array(a[Mesh.ARRAY_CUSTOM0])
		for t in idx: h.i.append(t + from)
		if strokes > 0: for t in loose: h.i.append(t + from)
	_coarse[key] = tidy(h)
	return _coarse[key]

## A shape's triangles parted in two: the shape itself, and what lies loose on it in slivers of a few triangles, under 3 cm wide.
static func _strokes(V: PackedVector3Array, I: PackedInt32Array) -> Array:
	var up := PackedInt32Array()
	up.resize(V.size())
	var at := {}
	for j in V.size():
		var k := (V[j] * 2000.0).round()
		if not at.has(k): at[k] = j
		up[j] = at[k]
	var root := func(j: int) -> int:
		while up[j] != j:
			up[j] = up[up[j]]
			j = up[j]
		return j
	for t in range(0, I.size(), 3):
		for e in 2:
			var a: int = root.call(I[t + e])
			var b: int = root.call(I[t + e + 1])
			if a != b: up[b] = a
	var n := {}
	var wide := {}
	var long := {}
	for t in range(0, I.size(), 3):
		var k: int = root.call(I[t])
		n[k] = n.get(k, 0) + 1
		wide[k] = wide.get(k, 0.0) + (V[I[t + 1]] - V[I[t]]).cross(V[I[t + 2]] - V[I[t]]).length() / 2.0
		for e in 3: long[k] = maxf(long.get(k, 0.0), V[I[t + e]].distance_to(V[I[t + (e + 1) % 3]]))
	var o := [PackedInt32Array(), PackedInt32Array()]
	for t in range(0, I.size(), 3):
		var k: int = root.call(I[t])
		o[1 if n[k] <= 6 and wide[k] < 0.03 * long[k] else 0].append_array([I[t], I[t + 1], I[t + 2]])
	return o

## Without the points no triangle uses.
static func tidy(h: Heap) -> Heap:
	var o := Heap.new()
	var to := PackedInt32Array()
	to.resize(h.v.size())
	to.fill(-1)
	for t in h.i:
		if to[t] < 0:
			to[t] = o.v.size()
			o.v.append(h.v[t])
			o.n.append(h.n[t])
			o.c.append_array(h.c.slice(t * 4, t * 4 + 4))
			if h.u.size() > t: o.u.append(h.u[t])
		o.i.append(to[t])
	return o

static func _lean_to(u: float) -> float:
	var t := clampf((u - 0.72) / 0.61, 0.0, 1.0)
	return t * t * (2.0 - t)

## As cut.gdshaderinc, leanOut.
static func leant(v: Vector3, lean: Vector4) -> Vector3:
	var m := absf(lean.w)
	if lean.x <= 0.0 and lean.z == 0.0: return v
	var sh := 1.0 if lean.y >= 5.0 else 0.0
	var pt := lean.y - 10.0 * sh
	var ft := 1.0 - 0.5 * sh
	var down := 0.0      # what another roof covers lies lower
	if lean.z < 0.0:
		var a := fmod(floorf(-lean.z / 100.0), 100.0) * 0.02
		var b := fmod(-lean.z, 100.0) * 0.02
		var u := maxf(v.x, v.z) if m > 3.5 and m < 4.5 else minf(v.x, v.z) if m > 4.5 and m < 5.5 else v.z
		down = floorf(-lean.z / 10000.0) * 0.01 * (1.0 - smoothstep(a, b, u + ft)) * clampf((v.y - (ft - u) * pt) / 0.25, 0.0, 1.0)
	if lean.z > 0.0 and m > 0.5:
		var t := clampf(1.0 + v.x * signf(lean.w) / 0.5, 0.0, 1.0) if m > 1.5 and m < 2.5 else 1.0 if m > 5.5 else clampf((v.x * signf(lean.w) - 0.5) / 0.5, 0.0, 1.0)
		var k := 1.0 if m > 5.5 else 1.0 - 0.5 * absf(v.z) if m > 2.5 else clampf((ft - v.z) * 0.5 / ft, 0.0, 1.0)
		v.y += lean.z * t * t * k
	if lean.x > 0.0:
		var o := lean.x - 1.0
		var u := minf(v.x, v.z) if m > 4.5 and m < 5.5 else maxf(v.x, v.z) if m > 3.5 and m < 4.5 else v.z
		var s := _lean_to(u - o)
		var hh := v.y - (lean.x - u) * pt
		v.y += s * (clampf(hh, 0.0, 0.35) * 0.20 - 0.36 * 0.12 * pt)
		if m > 3.5 and m < 4.5:
			v.x += 0.36 * _lean_to(v.x)
			v.z += 0.36 * _lean_to(v.z)
		elif m > 4.5 and m < 5.5:
			if v.x > v.z: v.z += 0.36 * s
			else: v.x += 0.36 * s
		else: v.z += 0.36 * s
	v.y -= down
	return v

static func posted(v: Vector3, post: float, reach: Vector4) -> Vector3:
	if post <= 0.5 or reach.x <= -0.5: return v
	var d := (reach.x if v.x < 0.0 else reach.y) if v.z < 0.0 else (reach.w if v.x < 0.0 else reach.z)
	if d <= 0.0: return Vector3(0, -0.1, 0)
	if d < 1.2:
		if v.y < -0.14: v.y = -0.14 + (v.y + 0.14) * maxf(d - 0.14, 0.0) / 1.06
	else: v.y = maxf(v.y, -0.90) + minf(v.y + 0.90, 0.0) * (d - 0.90) / 0.30
	return v

## One shape as the card shows it (all_of in homes_make.gd: shape, where, lean, box, slopes, posts), added to o. dip: triangles that lie wholly under this height are left out; tint: laid over its colours.
static func add(o: Heap, q: Array, X: Transform3D, err: float, tint := Vector3.ONE, light := 0.0, from_above := false, sod := false, strokes := 0) -> void:
	var h := coarse(q[0], err, light, strokes)
	var lean: Vector4 = q[2]
	var box: Vector4 = q[3]
	var top: Vector4 = q[4]
	var reach: Vector4 = q[5]
	var planes := []      # each: what must stay under nought: x*a + y*b + z*c + d
	if box.x > -50.0: planes.append(Vector4(-1, 0, 0, box.x))
	if box.y < 50.0: planes.append(Vector4(1, 0, 0, -box.y))
	if box.z > -50.0: planes.append(Vector4(0, 0, -1, box.z))
	if box.w < 50.0: planes.append(Vector4(0, 0, 1, -box.w))
	if top.x < 98.0: planes.append(Vector4(-top.y, 1, 0, -top.x))
	if top.z < 98.0 and (top.z != top.x or top.w != top.y): planes.append(Vector4(-top.w, 1, 0, -top.z))
	var V := h.v.duplicate()
	var N := h.n.duplicate()
	var C := h.c.duplicate()
	var I := h.i
	var U := PackedVector2Array()
	if from_above:      # what lies uppermost has the sheet for its drawing, and the piece's middle colour
		var s := Thatch.of(q[0], sod)
		var n := V.size()
		I = I.duplicate()
		U.resize(n)
		for j in n:
			U.append(s.uv(V[j]))
			for z in 3: C.append(roundi(s.mean[z]))
			C.append(0 if sod else Shades.THATCH)
		for t in range(0, I.size(), 3):
			var a := V[I[t]]
			var b := V[I[t + 1]]
			var c := V[I[t + 2]]
			var mid := (a + b + c) / 3.0
			if (c - a).cross(b - a).normalized().y > 0.12 and s.top(mid) - mid.y < Thatch.DEEP: for e in 3: I[t + e] += n
		V.append_array(h.v)
		N.append_array(h.n)
	if reach.x > -0.5: for j in V.size(): V[j] = posted(V[j], h.c[j * 4 + 3] / 255.0, reach)
	for p: Vector4 in planes:
		var far := PackedFloat32Array()
		far.resize(V.size())
		var some := false
		for j in V.size():
			far[j] = V[j].x * p.x + V[j].y * p.y + V[j].z * p.z + p.w
			if far[j] > 0.0: some = true
		if not some: continue
		var made := {}
		var J := PackedInt32Array()
		for t in range(0, I.size(), 3):
			var poly := []
			for e in 3:
				var a := I[t + e]
				var b := I[t + (e + 1) % 3]
				if far[a] <= 0.0: poly.append(a)
				if (far[a] <= 0.0) != (far[b] <= 0.0):
					var key := Vector2i(mini(a, b), maxi(a, b))
					if not made.has(key):
						var u: float = far[key.x] / (far[key.x] - far[key.y])
						made[key] = V.size()
						V.append(V[key.x].lerp(V[key.y], u))
						N.append(N[key.x].lerp(N[key.y], u).normalized())
						for z in 4: C.append(roundi(lerpf(C[key.x * 4 + z], C[key.y * 4 + z], u)))
						if from_above: U.append(U[key.x].lerp(U[key.y], u))
						far.append(0.0)
					poly.append(made[key])
			for e in range(1, poly.size() - 1): J.append_array([poly[0], poly[e], poly[e + 1]])
		I = J
	var B := X.basis.inverse().transposed()
	var turned := X.basis.determinant() < 0.0
	var to := PackedInt32Array()
	to.resize(V.size())
	to.fill(-1)
	for t in range(0, I.size(), 3):
		var g := [I[t], I[t + 1], I[t + 2]]
		if turned: g.reverse()
		var P := []
		for j: int in g: P.append(X * leant(V[j], lean))
		if (P[1] - P[0]).cross(P[2] - P[0]).length() < 1e-7: continue
		for e in 3:
			var j: int = g[e]
			if to[j] < 0:
				to[j] = o.v.size()
				o.v.append(P[e])
				o.n.append((B * N[j]).normalized())
				if from_above:
					o.u.resize(o.v.size())
					o.u[-1] = U[j]
				if tint == Vector3.ONE: o.c.append_array(C.slice(j * 4, j * 4 + 4))
				else:      # the card lays a tint over the light of a colour, not over its number
					for z in 3: o.c.append(clampi(roundi(255.0 * pow(clampf(pow(C[j * 4 + z] / 255.0, 2.2) * tint[z], 0.0, 1.0), 1.0 / 2.2)), 0, 255))
					o.c.append(C[j * 4 + 3])
			o.i.append(to[j])

## A heap laid into another: where, and what over its colours.
static func laid(o: Heap, h: Heap, X: Transform3D, tint := Vector3.ONE) -> void:
	var from := o.v.size()
	var B := X.basis.inverse().transposed()
	for j in h.v.size():
		o.v.append(X * h.v[j])
		o.n.append((B * h.n[j]).normalized())
	var c := h.c.duplicate()
	if tint != Vector3.ONE:
		var to: Array[PackedByteArray] = []
		for z in 3:
			var t := PackedByteArray()
			t.resize(256)
			for q in 256: t[q] = clampi(roundi(255.0 * pow(clampf(pow(q / 255.0, 2.2) * tint[z], 0.0, 1.0), 1.0 / 2.2)), 0, 255)
			to.append(t)
		for j in range(0, c.size(), 4): for z in 3: c[j + z] = to[z][c[j + z]]
	o.c.append_array(c)
	for t in h.i: o.i.append(from + t)

static func mesh(h: Heap) -> ArrayMesh:
	rounded(h)
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = h.v
	a[Mesh.ARRAY_NORMAL] = h.n
	a[Mesh.ARRAY_CUSTOM0] = h.c
	a[Mesh.ARRAY_INDEX] = h.i
	if h.u:
		h.u.resize(h.v.size())
		a[Mesh.ARRAY_TEX_UV] = h.u
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.COLOUR)
	return m

## The same shape has the same name, whichever house it is of.
static func name_of(h: Heap) -> String:
	var x := HashingContext.new()
	x.start(HashingContext.HASH_MD5)
	var q := PackedInt32Array()
	for p in h.v: q.append_array([roundi(p.x * 400), roundi(p.y * 400), roundi(p.z * 400)])
	x.update(q.to_byte_array())
	x.update(h.c)
	x.update(h.i.to_byte_array())
	return x.finish().hex_encode().left(8)

static var _ways: Array[Vector3] = []

## Work done by several hands at once: do.call(from, to) for n things, each hand its own part; what each gives back, in their order.
static func _hands(n: int, do: Callable, parts := 24) -> Array:
	var o := []
	o.resize(parts)
	var id := WorkerThreadPool.add_group_task(func(i: int) -> void: o[i] = do.call(n * i / parts, n * (i + 1) / parts), parts, 6, true)
	WorkerThreadPool.wait_for_group_task_completion(id)
	return o

## Without what nobody can see: a triangle stays if from its middle or near one of its corners a line goes free of the whole heap for so many metres. up: it lies on the ground, nobody looks at it from below.
static func seen(h: Heap, far: float, up := false, ways := 40) -> Heap:
	if _ways.size() != ways:
		_ways.clear()
		for i in ways:      # spread evenly over a ball
			var y := 1.0 - 2.0 * (i + 0.5) / ways
			_ways.append(Vector3(cos(i * 2.399963) * sqrt(1.0 - y * y), y, sin(i * 2.399963) * sqrt(1.0 - y * y)))
	var F := PackedVector3Array()
	for t in h.i: F.append(h.v[t])
	var T := TriangleMesh.new()
	if not T.create_from_faces(F): return h
	var part := func(from: int, to: int) -> PackedInt32Array:
		var K := PackedInt32Array()
		for t in range(from * 3, to * 3, 3):
			var a := F[t]
			var b := F[t + 1]
			var c := F[t + 2]
			var n := (c - a).cross(b - a).normalized()      # as the engine winds them: from the front they go round with the clock
			var mid := (a + b + c) / 3.0
			var free := false
			for q: Vector3 in [mid, mid.lerp(a, 0.7), mid.lerp(b, 0.7), mid.lerp(c, 0.7)]:
				for w in _ways:
					if w.dot(n) < 0.08 or up and w.y < -0.05: continue
					var hit := T.intersect_ray(q + n * 0.002, w)
					if hit.is_empty() or (hit.position as Vector3).distance_to(q) > far:
						free = true
						break
				if free: break
			if free: K.append_array([h.i[t], h.i[t + 1], h.i[t + 2]])
		return K
	var J := PackedInt32Array()
	if h.i.size() < 30000: J = part.call(0, h.i.size() / 3)
	else: for K: PackedInt32Array in _hands(h.i.size() / 3, part): J.append_array(K)
	var o := Heap.new()
	o.v = h.v
	o.n = h.n
	o.c = h.c
	o.u = h.u
	o.i = J
	return tidy(o)

## Of a whole house what is seen from without: lines are drawn at it from all round and from above, a hand's breadth apart, and what they meet first stays (and what has a corner in common with it, if it is small).
static func outside(h: Heap, gap := 0.05) -> Heap:
	var F := PackedVector3Array()
	var B := AABB(h.v[h.i[0]], Vector3.ZERO)
	for t in h.i:
		F.append(h.v[t])
		B = B.expand(h.v[t])
	var T := TriangleMesh.new()
	if not T.create_from_faces(F): return h
	var met := PackedByteArray()
	met.resize(h.i.size() / 3)
	var mid := B.get_center()
	var r := B.size.length() / 2.0 + 0.1
	var eyes := []
	for q: Vector3 in [Vector3(12, 5, 0), Vector3(12, 30, 15), Vector3(8, 58, 0)]:      # how many ways round, how steep, from where
		for i in int(q.x): eyes.append(Vector2(TAU * i / q.x + deg_to_rad(q.z), deg_to_rad(q.y)))
	var part := func(from: int, upto: int) -> Dictionary:
		var hits := {}
		for i in range(from, upto):
			var a: float = eyes[i].x
			var e: float = eyes[i].y
			var to := -Vector3(sin(a) * cos(e), sin(e), cos(a) * cos(e))      # the way one looks
			var side := to.cross(Vector3.UP).normalized()
			var up := side.cross(to)
			# only as wide and high as the house is seen from there
			var lo := Vector2(1e9, 1e9)
			var hi := -lo
			for z in 8:
				var p := B.get_endpoint(z) - mid
				var s := Vector2(p.dot(side), p.dot(up))
				lo = lo.min(s)
				hi = hi.max(s)
			var y := lo.y
			while y <= hi.y:
				var x := lo.x + gap * 0.5 * float(int(y / gap) & 1)
				while x <= hi.x:
					var hit := T.intersect_ray(mid - to * r + side * x + up * y, to)
					if not hit.is_empty(): hits[hit.face_index] = true
					x += gap
				y += gap
		return hits
	for hits: Dictionary in _hands(eyes.size(), part, eyes.size()): for t: int in hits: met[t] = 1
	var near := {}
	for t in met.size(): if met[t]: for e in 3: near[(h.v[h.i[t * 3 + e]] * 50.0).round()] = true
	var J := PackedInt32Array()
	for t in met.size():
		var on := met[t] == 1
		if not on:
			var n := 0
			for e in 3: n += int(near.has((F[t * 3 + e] * 50.0).round()))
			on = n > 1 and (F[t * 3 + 1] - F[t * 3]).cross(F[t * 3 + 2] - F[t * 3]).length() < gap * gap * 4.0
		if on: J.append_array([h.i[t * 3], h.i[t * 3 + 1], h.i[t * 3 + 2]])
	var o := Heap.new()
	o.v = h.v
	o.n = h.n
	o.c = h.c
	o.u = h.u
	o.i = J
	return tidy(o)

## Its numbers rounded, to half a millimetre and a sixty-fourth of the light: a file a third as big.
static func rounded(h: Heap) -> Heap:
	for j in h.v.size():
		h.v[j] = (h.v[j] * 2048.0).round() / 2048.0
		h.n[j] = (h.n[j] * 64.0).round() / 64.0
	return h

## Without the small things on it: what hangs together and is smaller than that (nails, single straws).
static func bold(h: Heap, small: float) -> Heap:
	var up := PackedInt32Array()
	up.resize(h.v.size())
	var at := {}
	for j in h.v.size():
		var k := (h.v[j] * 1000.0).round()
		if not at.has(k): at[k] = j
		up[j] = at[k]
	var root := func(j: int) -> int:
		while up[j] != j:
			up[j] = up[up[j]]
			j = up[j]
		return j
	for t in range(0, h.i.size(), 3):
		var a: int = root.call(h.i[t])
		var b: int = root.call(h.i[t + 1])
		if a != b: up[b] = a
		b = root.call(h.i[t + 2])
		a = root.call(a)
		if a != b: up[b] = a
	var box := {}
	for j in h.v.size():
		var r: int = root.call(j)
		box[r] = (box[r] as AABB).expand(h.v[j]) if box.has(r) else AABB(h.v[j], Vector3.ZERO)
	var J := PackedInt32Array()
	for t in range(0, h.i.size(), 3):
		if (box[root.call(h.i[t])] as AABB).size.length() >= small: J.append_array([h.i[t], h.i[t + 1], h.i[t + 2]])
	var o := Heap.new()
	o.v = h.v
	o.n = h.n
	o.c = h.c
	o.u = h.u
	o.i = J
	return tidy(o)

## Corners that are the same corner once they are rounded become one.
static func welded(h: Heap) -> Heap:
	rounded(h)
	var o := Heap.new()
	var to := {}
	for t in range(0, h.i.size(), 3):
		var g := []
		for e in 3:
			var j := h.i[t + e]
			var k := [h.v[j], h.n[j], h.c.decode_u32(j * 4), h.u[j] if h.u.size() > j else Vector2.ZERO]
			if not to.has(k):
				to[k] = o.v.size()
				o.v.append(h.v[j])
				o.n.append(h.n[j])
				o.c.append_array(h.c.slice(j * 4, j * 4 + 4))
				if h.u.size() > j: o.u.append(h.u[j])
			g.append(to[k])
		if g[0] != g[1] and g[1] != g[2] and g[0] != g[2]: o.i.append_array(g)
	return o

static var _plain := {}
## The same shape without its red and its carving: boards of the wood a door is framed in, and the carving no more than a line cut in them. n: what it is called.
static func plain(m: ArrayMesh, n: String) -> ArrayMesh:
	var key := m.get_instance_id()
	if _plain.has(key): return _plain[key]
	if not n.begins_with("wind") and not n.begins_with("hoodB") and not n.begins_with("hoodC"): return m
	var to := Color(Shades.IS.case).lerp(Color(Shades.IS.timber), 0.35)
	var was := Color(Shades.IS.board)
	var o := ArrayMesh.new()
	for i in m.get_surface_count():
		var A := m.surface_get_arrays(i)
		var V: PackedVector3Array = A[Mesh.ARRAY_VERTEX]
		var c: PackedByteArray = A[Mesh.ARRAY_CUSTOM0]
		for v in V.size():
			if n.begins_with("hood") and not Faces.carved(n, V[v]): continue
			var j := v * 4
			var light := c[j] / (was.r * 255.0)
			var k := minf(light, 1.12) * (1.0 - 0.20 * smoothstep(1.25, 1.6, light))
			c[j] = clampi(roundi(to.r8 * k), 0, 255)
			c[j + 1] = clampi(roundi(to.g8 * k), 0, 255)
			c[j + 2] = clampi(roundi(to.b8 * k), 0, 255)
		A[Mesh.ARRAY_CUSTOM0] = c
		o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A, [], {}, Data.COLOUR)
	_plain[key] = o
	return o

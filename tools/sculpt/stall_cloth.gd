extends SceneTree
## A cloth laid over what lies on a market stall when nobody minds it (src/traces.gd), draped over the goods themselves as each stall's own shape has them:
##   python tools/sculpt/cut_line.py stall_cloth

const OUT := "../assets/models/shapes/"
## the stall, the table's ends and sides (x0, x1, z0, z1), wool, the stripe in it, how high its board is
const TOWN := [-1.352, 1.352, -0.145, 0.885]
const COLD := [-1.362, 1.362, 0.025, 0.885]
const OF := [["stall_1", [-1.215, 1.215, -0.28, 0.715], [158, 142, 112], [124, 62, 48]], ["stall_2", [-1.215, 1.215, -0.28, 0.715], [146, 138, 118], [78, 96, 108]],
	["city_stall_1", TOWN, [152, 144, 124], [92, 108, 72], 0.93], ["city_stall_2", TOWN, [138, 140, 134], [70, 92, 116], 0.93], ["city_stall_3", TOWN, [160, 146, 118], [132, 60, 48], 0.93],
	["city_stall_4", TOWN, [146, 132, 110], [98, 74, 54], 0.93], ["city_stall_5", TOWN, [130, 120, 104], [84, 66, 54], 0.93], ["city_stall_6", TOWN, [166, 156, 134], [168, 128, 56], 0.93],
	["city_stall_7", TOWN, [150, 138, 126], [112, 70, 98], 0.93], ["city_stall_8", TOWN, [160, 148, 116], [160, 116, 44], 0.93],
	["cold_stall_1", COLD, [148, 142, 130], [128, 56, 48], 0.915], ["cold_stall_2", COLD, [138, 136, 130], [70, 90, 118], 0.915], ["cold_stall_3", COLD, [156, 146, 126], [96, 104, 70], 0.915]]
const HANG := 0.24            ## how far it hangs down over the edge
const OVER := 0.014

func _init() -> void:
	var dir := ProjectSettings.globalize_path("res://") + OUT
	var list := {}
	for q: Array in OF:
		var m: ArrayMesh = load("res://shapes/%s.0.res" % q[0])
		var n: String = "life_over_" + q[0]
		for l in 2:
			var o := _cloth(m, q, 0.04 if l == 0 else 0.09)
			ResourceSaver.save(o, dir + "%s.%d.res" % [n, l], ResourceSaver.FLAG_COMPRESS)
			var b := o.get_aabb()
			if l == 0: list[n] = {"mat": "thing", "box": [[_r(b.position.x), _r(b.position.z), _r(b.position.y)], [_r(b.end.x), _r(b.end.z), _r(b.end.y)]], "n": 2}
			print(n, " ", l, " ", (o.surface_get_arrays(0)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3, " triangles ", b)
	print("LIST ", JSON.stringify(list))
	quit()

static func _r(v: float) -> float: return snappedf(v, 0.001)

func _cloth(m: ArrayMesh, q: Array, fine: float) -> ArrayMesh:
	var R: Array = q[1]
	const S := 0.02
	var w := int((R[1] - R[0]) / S) + 1
	var d := int((R[3] - R[2]) / S) + 1
	# the highest that lies under each spot, nothing that hangs from the roof and no post
	var H := PackedFloat32Array()
	H.resize(w * d)
	H.fill(q[4] if q.size() > 4 else 0.84)
	var a := m.surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	for t in ix.size() / 3:
		var A := v[ix[t * 3]]
		var B := v[ix[t * 3 + 1]]
		var C := v[ix[t * 3 + 2]]
		if maxf(A.y, maxf(B.y, C.y)) > 1.32 or minf(A.y, minf(B.y, C.y)) < 0.75: continue
		var n := clampi(ceili(maxf(A.distance_to(B), maxf(B.distance_to(C), C.distance_to(A))) / 0.012), 1, 120)
		for i in n + 1:
			for j in n + 1 - i:
				var p := A + (B - A) * (float(i) / n) + (C - A) * (float(j) / n)
				var x := roundi((p.x - R[0]) / S)
				var z := roundi((p.z - R[2]) / S)
				if x >= 0 and x < w and z >= 0 and z < d: H[z * w + x] = maxf(H[z * w + x], p.y)
	# as wide as the web is coarse, or what is pointed comes through between two threads
	var wide := ceili(fine / S * 0.75)
	for way in 2:
		var B := H.duplicate()
		for z in d:
			for x in w:
				for k in range(-wide, wide + 1):
					var i := clampi(x + k, 0, w - 1) if way == 0 else x
					var j := z if way == 0 else clampi(z + k, 0, d - 1)
					H[z * w + x] = maxf(H[z * w + x], B[j * w + i])
	# laid over it: it falls until something holds it, and pulls at its neighbours
	var Y := PackedFloat32Array()
	Y.resize(w * d)
	Y.fill(1.35)
	for k in 260:
		for z in d:
			for x in w:
				var u := (Y[z * w + maxi(x - 1, 0)] + Y[z * w + mini(x + 1, w - 1)] + Y[maxi(z - 1, 0) * w + x] + Y[mini(z + 1, d - 1) * w + x]) / 4.0
				Y[z * w + x] = maxf(H[z * w + x] + OVER, minf(u, Y[z * w + x]) - 0.0045)
	var at := func(x: float, z: float) -> float:
		var i := clampf((x - R[0]) / S, 0.0, w - 1.001)
		var j := clampf((z - R[2]) / S, 0.0, d - 1.001)
		var k := int(j) * w + int(i)
		return lerpf(lerpf(Y[k], Y[k + 1], fposmod(i, 1.0)), lerpf(Y[k + w], Y[k + w + 1], fposmod(i, 1.0)), fposmod(j, 1.0))
	var nx := roundi((R[1] - R[0]) / fine)
	var nz := roundi((R[3] - R[2]) / fine)
	var hang := roundi(HANG / fine)
	var P := PackedVector3Array()
	var K := PackedByteArray()
	var W := nx + 1 + 2 * hang
	for j in range(-hang, nz + hang + 1):
		for i in range(-hang, nx + hang + 1):
			var x := lerpf(R[0], R[1], clampf(float(i) / nx, 0.0, 1.0))
			var z := lerpf(R[2], R[3], clampf(float(j) / nz, 0.0, 1.0))
			var down := Vector2(maxi(-i, i - nx), maxi(-j, j - nz)).max(Vector2.ZERO) * fine
			var y: float = at.call(x, z)
			var fall := maxf(down.x, down.y)
			var wave := sin((x if down.y > down.x else z) * 17.0 + (x + z) * 5.0) * 0.5 + 0.5 * sin((x - z) * 29.0)
			var out := 0.016 + fall * (0.10 + 0.09 * wave)
			var p := Vector3(x, y - fall * (0.98 - 0.02 * wave), z)
			if down.x > 0.0: p.x += (out if i > 0 else -out) * (1.0 if down.x >= down.y else down.x / down.y)
			if down.y > 0.0: p.z += (out if j > 0 else -out) * (1.0 if down.y >= down.x else down.y / down.x)
			P.append(p)
			# the light of the folds, and two stripes near each end of the web
			var mean: float = (at.call(x - 0.07, z) + at.call(x + 0.07, z) + at.call(x, z - 0.07) + at.call(x, z + 0.07)) / 4.0
			var light := clampf(1.0 + (y - mean) * 5.0, 0.78, 1.08) * (1.0 + 0.10 * wave * clampf(fall * 9.0, 0.0, 1.0)) * (1.0 - 0.10 * clampf(fall * 4.0, 0.0, 1.0))
			var u: float = (x - R[0] - (down.x if i < 0 else 0.0)) if x < 0.0 else R[1] - x - down.x
			var e := absf(u)
			var c: Array = q[3] if e > 0.10 and e < 0.19 or e > 0.235 and e < 0.265 else q[2]
			for b in 3: K.append(clampi(roundi(c[b] * light), 0, 255))
			K.append(0)
	var T := PackedInt32Array()
	var many := P.size()
	for j in nz + 2 * hang:
		for i in nx + 2 * hang:
			if (i < hang or i >= nx + hang) and (j < hang or j >= nz + hang): continue      # its corners hang in one fold: the two sides meet there
			var k := j * W + i
			T.append_array([k, k + 1, k + W, k + 1, k + W + 1, k + W])
	# each corner sewn together, from the table's edge down
	for cx in [hang, nx + hang]:
		for cz in [hang, nz + hang]:
			var sx := -1 if cx == hang else 1
			var sz := -1 if cz == hang else 1
			for k in hang:
				var A: int = (cz + sz * k) * W + cx
				var A2: int = (cz + sz * (k + 1)) * W + cx
				var B: int = cz * W + cx + sx * k
				var B2: int = cz * W + cx + sx * (k + 1)
				for f: Array in [[A, A2, B2], [A, B2, B]]:
					var up := (P[f[2]] - P[f[0]]).cross(P[f[1]] - P[f[0]])
					if up.length() < 1e-9: continue
					T.append_array(f if up.x * sx + up.z * sz > 0.0 else [f[0], f[2], f[1]])
	var N := PackedVector3Array()
	N.resize(many)
	for t in T.size() / 3:
		var f := (P[T[t * 3 + 2]] - P[T[t * 3]]).cross(P[T[t * 3 + 1]] - P[T[t * 3]])
		for b in 3: N[T[t * 3 + b]] += f
	for i in many: N[i] = N[i].normalized() if N[i].length() > 0.0 else Vector3.UP
	# and its other side, a finger's breadth in
	for i in many:
		P.append(P[i] - N[i] * 0.007)
		N.append(-N[i])
		for b in 4: K.append(int(K[i * 4 + b] * 0.8))
	for t in range(0, T.size(), 3): T.append_array([T[t] + many, T[t + 2] + many, T[t + 1] + many])
	var L := []
	L.resize(Mesh.ARRAY_MAX)
	L[Mesh.ARRAY_VERTEX] = P
	L[Mesh.ARRAY_NORMAL] = N
	L[Mesh.ARRAY_CUSTOM0] = K
	L[Mesh.ARRAY_INDEX] = T
	var o := ArrayMesh.new()
	o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, L, [], {}, Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	return o

class_name Land
## The ground of the eleven islands: its height and how far off the shore is, anywhere; the squares it is drawn in; lakes and the river; paths, trodden or painted.
## What the living shaders read (grass, stones' feet, the sea's edge) is the island he is at: tick() changes it out at sea.

const UNDER := 2500.0                  ## further east than this is the cave, with a floor of its own (cave.gd)
const LAID := ["snow", "heath", "cobble", "flags"]
const KIND := {"earth": 0, "gravel": 1, "moss": 3, "grass": -1}

class Isle:
	var id := 0
	var name := ""
	var role := ""
	var h: PackedFloat32Array          ## height and coast by turns
	var W := 0
	var N := 0
	var step := 1.0
	var x0 := 0.0
	var z0 := 0.0
	var x1 := 0.0
	var z1 := 0.0
	var alone := true                  ## no other island's square lies over this one's
	var paint: PackedByteArray         ## the painted ground, four weights to a bit: earth, gravel, ash, moss
	var own: PackedByteArray           ## as it was before he painted
	var pw := 0
	var ph := 0
	var bit := 0.75                    ## metres to a bit
	var shade: PackedByteArray         ## what darkens the ground, bare spots, leaves under the trees
	var shade_own: PackedByteArray
	var aw := 0
	var ah := 0
	var res := 1.0                     ## bits to a metre
	var ht: ImageTexture
	var st: ImageTexture
	var at: ImageTexture
	var tt: ImageTexture              ## the other kinds of ground: snow, heath, cobble, flagstones; a black bit where there is none of them
	var laid: PackedByteArray
	var nb: Vector4
	var ns: Vector3
	var changed := {}                  ## the bits he has painted
	var due := false
	var bare := {}                     ## the bits bare under what he has built
	var info := {}                     ## from home.json: cx, cz, r, water, fences, fields, plots, vill, ramps

static var isles: Array[Isle] = []
static var now: Isle                   ## the one the shaders read
static var _l: Isle                    ## the one last asked about; its numbers lie ready here
static var H := PackedFloat32Array()
static var W := 0
static var N := 0
static var X0 := 0.0
static var Z0 := 0.0
static var X1 := 0.0
static var Z1 := 0.0
static var STEP := 0.5
static var LOW := 0.0                  ## how far out it still counts as this island's
static var FH := PackedFloat32Array()  ## all of home water, coarse
static var FW := 0
static var FN := 0
static var FX := 0.0
static var FZ := 0.0
static var FS := 5.0
static var far: ImageTexture
static var _water := []
static var _fn: FastNoiseLite
static var _wait := 0.0

# ---------------------------------------------------------------- how high, how far from the shore

static func _bil(a: PackedFloat32Array, w: int, h: int, u: float, v: float, c: int) -> float:
	u = clampf(u, 0.0, w - 1.001)
	v = clampf(v, 0.0, h - 1.001)
	var i := int(u)
	var j := int(v)
	u -= i
	v -= j
	var k := (j * w + i) * 2 + c
	var d := w * 2
	return (a[k] * (1.0 - u) + a[k + 2] * u) * (1.0 - v) + (a[k + d] * (1.0 - u) + a[k + d + 2] * u) * v

static func _take(l: Isle) -> void:
	_l = l
	H = l.h
	W = l.W
	N = l.N
	X0 = l.x0
	Z0 = l.z0
	X1 = l.x1
	Z1 = l.z1
	STEP = l.step
	LOW = -19.5 if l.alone else 0.0

## Whether an island's square is under this place; it is then the one whose numbers lie ready. Of two that lie over each other, the one whose shore is nearer.
static func _on(x: float, z: float) -> bool:
	if x > X0 + 1.0 and z > Z0 + 1.0 and x < X1 - 1.0 and z < Z1 - 1.0 and _bil(H, W, N, (x - X0) / STEP, (z - Z0) / STEP, 1) > LOW: return true
	var best: Isle = null
	var m := -19.5
	for l in isles:
		if x > l.x0 + 1.0 and z > l.z0 + 1.0 and x < l.x1 - 1.0 and z < l.z1 - 1.0:
			var c := _bil(l.h, l.W, l.N, (x - l.x0) / l.step, (z - l.z0) / l.step, 1)
			if c > m:
				m = c
				best = l
	if best == null: return false
	_take(best)
	return true

static func height(x: float, z: float) -> float:
	if x > UNDER: return Cave.height(x, z)
	if _on(x, z): return _bil(H, W, N, (x - X0) / STEP, (z - Z0) / STEP, 0)
	return _bil(FH, FW, FN, (x - FX) / FS, (z - FZ) / FS, 0)

## Metres to the shore; under nought in the water.
static func coast(x: float, z: float) -> float:
	if x > UNDER: return Cave.coast(x, z)
	if _on(x, z): return _bil(H, W, N, (x - X0) / STEP, (z - Z0) / STEP, 1)
	return _bil(FH, FW, FN, (x - FX) / FS, (z - FZ) / FS, 1)

static func normal(x: float, z: float) -> Vector3:
	return Vector3(height(x - 0.4, z) - height(x + 0.4, z), 0.8, height(x, z - 0.4) - height(x, z + 0.4)).normalized()

## The island under a place, its shallows with it; null out at sea and in the cave.
## For a worker, which must not ask as the others do (they share what was found last): the height, the way to the shore and how trodden it is, all of one island.
static func high_on(l: Isle, x: float, z: float) -> float: return _bil(l.h, l.W, l.N, (x - l.x0) / l.step, (z - l.z0) / l.step, 0)
static func shore_on(l: Isle, x: float, z: float) -> float: return _bil(l.h, l.W, l.N, (x - l.x0) / l.step, (z - l.z0) / l.step, 1)
static func worn_on(l: Isle, x: float, z: float) -> float:
	var k := _bit(l, x, z)
	return 0.0 if k < 0 else maxi(l.paint[k], l.paint[k + 1]) / 255.0

static func land_at(x: float, z: float) -> Isle:
	return _l if x < UNDER and _on(x, z) else null

# ---------------------------------------------------------------- lakes and the river

## How high the fresh water stands at a place, or null.
static func fresh(x: float, z: float) -> Variant:
	for q: Dictionary in _water:
		if x < q.x0 or x > q.x1 or z < q.z0 or z > q.z1: continue
		if q.k == "lake":
			if Vector2(x - q.x, z - q.z).length() < _wide(q, x - q.x, z - q.z): return q.y
			continue
		var m := EDGE
		var y := -INF
		var P: Array = q.pts
		for i in P.size() - 1:
			var a := Vector2(P[i][0], P[i][1])
			var e := Vector2(P[i + 1][0], P[i + 1][1]) - a
			var u := clampf((Vector2(x, z) - a).dot(e) / maxf(1e-4, e.length_squared()), 0.0, 1.0)
			var d := (a + e * u).distance_to(Vector2(x, z)) - lerpf(P[i][3], P[i + 1][3], u)
			if d < m:
				m = d
				y = lerpf(P[i][2], P[i + 1][2], u)
		if y > 0.12: return y
	return null

const EDGE := 0.9            ## how far beyond its edge a river's own water still counts: its banks wind a little

## Beside the running water and the high ponds of a water, where the ground was laid anew on 2026-12-30: what a save has there goes up or down with it (Play._moved).
static func by_new_river(x: float, z: float) -> bool:
	for q: Dictionary in _water:
		if x < q.x0 - 20.0 or x > q.x1 + 20.0 or z < q.z0 - 20.0 or z > q.z1 + 20.0: continue
		if q.k == "lake" and Vector2(q.x - x, q.z - z).length() < q.r + 14.0 and q.y > 0.3: return true
		if q.k == "river" and (q.pts as Array).any(func(p: Array) -> bool: return Vector2(p[0] - x, p[1] - z).length() < p[3] + 16.0): return true
	return false

## Which way and how fast a river runs there, metres a second; nought where there is none, and next to nought in the pond it goes through.
static func stream(x: float, z: float) -> Vector2:
	for q: Dictionary in _water:
		if q.k == "lake" or x < q.x0 or x > q.x1 or z < q.z0 or z > q.z1: continue
		var m := EDGE
		var v := Vector2.ZERO
		var P: Array = q.pts
		for i in P.size() - 1:
			var a := Vector2(P[i][0], P[i][1])
			var e := Vector2(P[i + 1][0], P[i + 1][1]) - a
			var u := clampf((Vector2(x, z) - a).dot(e) / maxf(1e-4, e.length_squared()), 0.0, 1.0)
			var d := (a + e * u).distance_to(Vector2(x, z)) - lerpf(P[i][3], P[i + 1][3], u)
			if d < m:
				m = d
				v = e.normalized() * lerpf(P[i][4], P[i + 1][4], u)
		if v != Vector2.ZERO: return v
	return Vector2.ZERO

## How far from its middle a lake goes that way: round, or with an outline of its own (rs, a way every seven and a half degrees; tools/world/tidy.py).
static func _wide(q: Dictionary, dx: float, dz: float) -> float:
	if not q.has("rs"): return q.r * 1.14 + 1.0
	var n: int = q.rs.size()
	var a := fposmod(atan2(dz, dx) / TAU, 1.0) * n
	return lerpf(q.rs[int(a) % n], q.rs[(int(a) + 1) % n], a - floorf(a))

static func _waters(into: Node3D) -> void:
	_water = []
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/fresh.gdshader")
	mat.render_priority = -49
	for l in isles:
		for q: Dictionary in l.info.get("water", []):
			var P := PackedVector3Array()
			var F := PackedVector2Array()
			var D := PackedVector2Array()
			var R := PackedFloat32Array()
			var I := PackedInt32Array()
			var deep := func(x: float, z: float) -> float: return high_on(l, x, z)
			if q.k == "lake":
				_water.append(q.merged({"x0": q.x - q.r - 3, "x1": q.x + q.r + 3, "z0": q.z - q.r - 3, "z1": q.z + q.r + 3}))
				P.append(Vector3(q.x, q.y, q.z))
				F.append(Vector2.ZERO)
				D.append(Vector2(maxf(0.05, q.y - deep.call(q.x, q.z)), 0))
				if q.has("in"): continue      # a pond in a river: its water is the river's
				var A := 48
				for r in range(1, 9):
					for a in A:
						var d: float = (q.rs[a] if q.has("rs") else q.r * 1.16) * r / 8.0
						var p := Vector3(q.x + cos(TAU * a / A) * d, q.y, q.z + sin(TAU * a / A) * d)
						P.append(p)
						F.append(Vector2.ZERO)
						D.append(Vector2(maxf(0.0, q.y - deep.call(p.x, p.z)), 0))
						var n := 1 + (r - 1) * A
						var b := (a + 1) % A
						if r == 1: I.append_array([0, 1 + b, 1 + a])
						else: I.append_array([n - A + a, n - A + b, n + a, n - A + b, n + b, n + a])
			else:
				q = q.merged({"pts": q.pts.map(func(o: Array) -> Array: return o if o.size() > 4 else [o[0], o[1], o[2], q.w * 1.3, 0.6])}, true)
				var box := _river(l, q, P, F, D, R, I)
				_water.append(q.merged({"x0": box.position.x - 1, "x1": box.end.x + 1, "z0": box.position.y - 1, "z1": box.end.y + 1}))
			var arr := []
			arr.resize(Mesh.ARRAY_MAX)
			arr[Mesh.ARRAY_VERTEX] = P
			arr[Mesh.ARRAY_TEX_UV] = F
			arr[Mesh.ARRAY_TEX_UV2] = D
			arr[Mesh.ARRAY_INDEX] = I
			if R.size(): arr[Mesh.ARRAY_CUSTOM0] = R
			var m := ArrayMesh.new()
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT if R.size() else 0)
			var mi := MeshInstance3D.new()
			mi.mesh = m
			mi.material_override = mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.visibility_range_end = 700.0
			into.add_child(mi)

const ACROSS := 13           ## so many points from bank to bank

## A river's water in one piece from its spring to the sea, through its ponds: a row of points across it for every metre of its way, reaching in under the banks.
## For the shader each point knows which way and how fast it runs (F), how deep it is there and how much of it is left where it ends (D), and its place in the stream (R): how long the water has been on its way
## to here, in seconds, how far it is from the middle, how steep it falls. What drifts on the water is drawn in that measure, so it follows every bend, is drawn out where the river hurries, and never shears.
static func _river(l: Isle, q: Dictionary, P: PackedVector3Array, F: PackedVector2Array, D: PackedVector2Array, R: PackedFloat32Array, I: PackedInt32Array) -> Rect2:
	var pts: Array = q.pts
	var rows := []                 # x, z, height, half breadth, how fast
	for i in pts.size() - 1:
		var a: Array = pts[i]
		var b: Array = pts[i + 1]
		var o: Array = pts[maxi(0, i - 1)]
		var e: Array = pts[mini(pts.size() - 1, i + 2)]
		var many := maxi(1, roundi(Vector2(b[0] - a[0], b[1] - a[1]).length()))
		for k in many:
			var u := k / float(many)
			rows.append([cubic_interpolate(a[0], b[0], o[0], e[0], u), cubic_interpolate(a[1], b[1], o[1], e[1], u), lerpf(a[2], b[2], u), lerpf(a[3], b[3], u), lerpf(a[4], b[4], u)])
	rows.append(pts[-1].slice(0, 5))
	# where it lies under the sea's own height it is the sea: left there it looked out of the troughs between the waves, in pale pieces with sharp edges, far out before its mouth (2026-12-31)
	var out := rows.find_custom(func(c: Array) -> bool: return c[2] < -0.045)
	if out > 12: rows.resize(out + 1)
	var spring: bool = rows[0][3] < 1.5
	if not spring:                 # it begins as a pond: that has a shore behind its first point too
		var back: Vector2 = (Vector2(rows[0][0], rows[0][1]) - Vector2(rows[1][0], rows[1][1])).normalized() * (float(rows[0][3]) + 2.0)
		rows.push_front([rows[0][0] + back.x, rows[0][1] + back.y, rows[0][2], rows[0][3], rows[0][4]])
	var n := rows.size()
	var box := Rect2(rows[0][0], rows[0][1], 0, 0)
	var way := 0.0
	var gone := 0.0
	var long := 0.0
	for i in n - 1: long += Vector2(rows[i + 1][0] - rows[i][0], rows[i + 1][1] - rows[i][1]).length()
	for i in n:
		var c: Array = rows[i]
		var a: Array = rows[maxi(0, i - 2)]
		var b: Array = rows[mini(n - 1, i + 2)]
		var to := Vector2(b[0] - a[0], b[1] - a[1])
		var e := to.normalized()
		if i:
			var s := Vector2(c[0] - rows[i - 1][0], c[1] - rows[i - 1][1]).length()
			gone += s
			way += s / maxf(0.05, (c[4] + rows[i - 1][4]) * 0.5)
		var fall := maxf(0.0, (a[2] - b[2]) / maxf(0.01, to.length()))
		var half: float = c[3] + minf(0.25 + c[3] * 0.45, 0.9) + 1.5 * smoothstep(3.0, 7.0, c[3])
		var left := (smoothstep(0.0, 1.5, gone) if spring else 1.0) * smoothstep(0.0, 6.0 if out > 12 else 9.0, long - gone)
		for k in ACROSS:
			var o := (k / (ACROSS - 1.0) - 0.5) * 2.0 * half
			var p := Vector3(c[0] - e.y * o, c[2], c[1] + e.x * o)
			P.append(p)
			box = box.expand(Vector2(p.x, p.z))
			F.append(e * c[4])
			D.append(Vector2(maxf(0.0, p.y - high_on(l, p.x, p.z)), left))
			R.append_array([way, o * q.w / maxf(0.4, c[3]), fall, o / c[3]])
			if i and k:
				var v := i * ACROSS + k
				I.append_array([v - ACROSS - 1, v - ACROSS, v - 1, v - ACROSS, v, v - 1])
	return box

# ---------------------------------------------------------------- paths, trodden and painted

static func _bit(l: Isle, x: float, z: float) -> int:
	var i := floori((x - l.x0) / l.bit)
	var j := floori((z - l.z0) / l.bit)
	return -1 if i < 0 or j < 0 or i >= l.pw or j >= l.ph else (j * l.pw + i) * 4

static var _none: ImageTexture
static func none() -> ImageTexture:
	if _none == null: _none = ImageTexture.create_from_image(Image.create_from_data(1, 1, false, Image.FORMAT_RGBA8, PackedByteArray([0, 0, 0, 0])))
	return _none

## How trodden the ground is at a place, 0 to 1.
static func worn(x: float, z: float) -> float:
	var l := land_at(x, z)
	if l == null: return 0.0
	var k := _bit(l, x, z)
	return 0.0 if k < 0 else maxi(l.paint[k], l.paint[k + 1]) / 255.0

## What is painted or trodden there: "gravel", "earth" or "".
static func kind_at(x: float, z: float) -> String:
	var l := land_at(x, z)
	var k := _bit(l, x, z) if l else -1
	if k >= 0 and l.laid.size():
		for q in 4:
			if l.laid[k + q] > 128: return LAID[q]
	return "" if k < 0 else "gravel" if l.paint[k + 1] > 128 else "earth" if l.paint[k] > 128 else ""

## One touch of the brush, r metres wide each way, ragged at its edge: "earth", "gravel", "moss", or "grass" to have it as grass again. Gives how much it changed.
static func paint(x: float, z: float, r: float, kind: String) -> int:
	var l := land_at(x, z)
	if l == null: return 0
	var to: int = KIND[kind]
	var n := 0
	var S := l.bit
	for j in range(maxi(0, floori((z - r * 1.2 - l.z0) / S)), mini(l.ph, ceili((z + r * 1.2 - l.z0) / S))):
		for i in range(maxi(0, floori((x - r * 1.2 - l.x0) / S)), mini(l.pw, ceili((x + r * 1.2 - l.x0) / S))):
			var px := l.x0 + (i + 0.5) * S
			var pz := l.z0 + (j + 0.5) * S
			var e := Vector2(px - x, pz - z).length() + _fn.get_noise_2d(px * 1.7, pz * 1.7) * 0.175 * minf(1.0, r)
			var w := smoothstep(0.0, 1.0, (r * 1.06 - e) / maxf(0.35, r * 0.42))
			if w <= 0.0: continue
			var q := (j * l.pw + i) * 4
			for c in 4:
				var was := l.paint[q + c]
				var v := maxi(was, roundi(255 * w)) if c == to else mini(was, roundi(255 * (1.0 - w)))
				if v != was:
					l.paint[q + c] = v
					l.changed[q] = true
					n += 1
	if n: l.due = true
	return n

## A way trodden from a to b.
static func tread(ax: float, az: float, bx: float, bz: float, w := 0.6, v := 0.9) -> void:
	var l := land_at(ax, az)
	if l == null: return
	var a := Vector2(ax, az)
	var e := Vector2(bx - ax, bz - az)
	var long := maxf(0.01, e.length())
	for j in range(maxi(0, floori((minf(az, bz) - 3 - l.z0) / l.bit)), mini(l.ph, ceili((maxf(az, bz) + 3 - l.z0) / l.bit))):
		for i in range(maxi(0, floori((minf(ax, bx) - 3 - l.x0) / l.bit)), mini(l.pw, ceili((maxf(ax, bx) + 3 - l.x0) / l.bit))):
			var p := Vector2(l.x0 + (i + 0.5) * l.bit, l.z0 + (j + 0.5) * l.bit)
			var t := clampf((p - a).dot(e) / (long * long), 0.0, 1.0)
			var bow := sin(t * PI) * _fn.get_noise_2d(ax * 0.3, az * 0.3) * 0.5 * sqrt(long) * 0.25
			var d := (p - a - e * t + Vector2(e.y, -e.x) / long * bow).length() + _fn.get_noise_2d(p.x / 3.0, p.y / 3.0) * 0.3
			var q := (j * l.pw + i) * 4
			var g := int(255 * v * (1.0 - smoothstep(w * 0.7, w * 0.7 + 1.0, d)))
			if g > l.paint[q]: l.paint[q] = g
	l.due = true

## What he has painted, for the save: [[the island, its bits]].
static func painted() -> Array:
	var L := []
	for l in isles:
		var a := PackedInt32Array()
		for q: int in l.changed:
			if l.paint.slice(q, q + 4) == l.own.slice(q, q + 4) and not Trodden.wants(l, q): continue
			a.append(q / 4)
			a.append(l.paint.decode_s32(q))
		if a.size(): L.append([l.id, Marshalls.raw_to_base64(a.to_byte_array())])
	return L

## The ground as a save has it; [] gives it back as it was.
static func paint_back(L: Array) -> void:
	Trodden.lift()
	for l in isles:
		if l.changed.is_empty(): continue
		l.paint = l.own.duplicate()
		l.changed = {}
		l.due = true
	for e: Array in L:
		var l: Isle = isles[int(e[0])]
		var a := Marshalls.base64_to_raw(e[1]).to_int32_array()
		for i in range(0, a.size(), 2):
			l.paint.encode_s32(a[i] * 4, a[i + 1])
			l.changed[a[i] * 4] = true
		l.due = true

## Under a floor of boards the ground is bare earth, whatever was painted there before, and no grass grows up through it.
static func floored(x0: float, x1: float, z0: float, z1: float) -> void:
	var l := land_at((x0 + x1) / 2.0, (z0 + z1) / 2.0)
	for j in range(ceili((z0 - l.z0) / l.bit - 0.5), floori((z1 - l.z0) / l.bit - 0.5) + 1):
		for i in range(ceili((x0 - l.x0) / l.bit - 0.5), floori((x1 - l.x0) / l.bit - 0.5) + 1):
			l.paint.encode_u32((j * l.pw + i) * 4, 255)          # earth is the first of the four
			l.own.encode_u32((j * l.pw + i) * 4, 255)
	for j in range(floori((z0 - l.z0) * l.res), ceili((z1 - l.z0) * l.res)):
		for i in range(floori((x0 - l.x0) * l.res), ceili((x1 - l.x0) * l.res)):
			l.shade[(j * l.aw + i) * 4 + 1] = 255
			l.shade_own[(j * l.aw + i) * 4 + 1] = 255
	l.at.update(Image.create_from_data(l.aw, l.ah, false, Image.FORMAT_RGBA8, l.shade))
	l.due = true

## Round a fire that has burnt long in one place: trodden earth, and no grass up through its stones.
static func trodden(x: float, z: float, r: float) -> void:
	var l := land_at(x, z)
	for j in range(floori((z - r - l.z0) / l.bit) - 1, ceili((z + r - l.z0) / l.bit) + 1):
		for i in range(floori((x - r - l.x0) / l.bit) - 1, ceili((x + r - l.x0) / l.bit) + 1):
			var d := Vector2((i + 0.5) * l.bit + l.x0 - x, (j + 0.5) * l.bit + l.z0 - z)
			var w := 1.0 - smoothstep(r * 0.35, r * 1.15, d.length() + 0.10 * sin(d.angle() * 3.0))      # it thins out into the grass: the bits are large, and an edge at once is a square
			for q in 4:
				var k := (j * l.pw + i) * 4 + q
				l.paint[k] = roundi(lerpf(l.paint[k], 255.0 if q == 0 else 0.0, w))
				l.own[k] = l.paint[k]
	for j in range(floori((z - r - l.z0) * l.res), ceili((z + r - l.z0) * l.res)):
		for i in range(floori((x - r - l.x0) * l.res), ceili((x + r - l.x0) * l.res)):
			var d := Vector2((i + 0.5) / l.res + l.x0 - x, (j + 0.5) / l.res + l.z0 - z)
			if d.length() > r * (0.80 + 0.09 * sin(d.angle() * 3.0 + 1.0) + 0.07 * sin(d.angle() * 7.0)): continue
			l.shade[(j * l.aw + i) * 4 + 1] = 255
			l.shade_own[(j * l.aw + i) * 4 + 1] = 255
	l.at.update(Image.create_from_data(l.aw, l.ah, false, Image.FORMAT_RGBA8, l.shade))
	l.due = true

## No grass on what he builds. pieces: with x and z; covers(x, z): whether one of them lies over a place.
static func trim(pieces: Array, covers: Callable) -> void:
	var some := {}
	for l in isles:
		if l.bare.is_empty(): continue
		for k: int in l.bare: l.shade[k] = l.shade_own[k]
		l.bare = {}
		some[l] = true
	for p in pieces:
		var l := land_at(p.x, p.z)
		if l == null: continue
		for j in range(maxi(0, floori((p.z - 1.7 - l.z0) * l.res)), mini(l.ah, ceili((p.z + 1.7 - l.z0) * l.res))):
			for i in range(maxi(0, floori((p.x - 1.7 - l.x0) * l.res)), mini(l.aw, ceili((p.x + 1.7 - l.x0) * l.res))):
				var k := (j * l.aw + i) * 4 + 1
				if l.shade[k] < 255 and covers.call((i + 0.5) / l.res + l.x0, (j + 0.5) / l.res + l.z0):
					l.shade[k] = 255
					l.bare[k] = true
					some[l] = true
	for l: Isle in some: l.at.update(Image.create_from_data(l.aw, l.ah, false, Image.FORMAT_RGBA8, l.shade))

# ---------------------------------------------------------------- each frame

## Which island the living shaders read; what has been painted goes to the card, some thirty times a second.
static func tick(dt: float, x: float, z: float) -> void:
	if x < UNDER:
		var l := land_at(x, z)
		if l == null:
			var m := INF
			for o in isles:
				var d := Vector2(maxf(0.0, maxf(o.x0 - x, x - o.x1)), maxf(0.0, maxf(o.z0 - z, z - o.z1))).length()
				if d < m:
					m = d
					l = o
		at(l)
	_wait -= dt
	if _wait > 0.0: return
	_wait = 0.03
	for l in isles:
		if l.due:
			l.due = false
			l.st.update(Image.create_from_data(l.pw, l.ph, false, Image.FORMAT_RGBA8, l.paint))

static func at(l: Isle) -> void:
	if now == l: return
	now = l
	for q in [["uH", l.ht], ["uS", l.st], ["uT", l.tt], ["uA", l.at], ["NB", l.nb], ["NS", l.ns]]: RenderingServer.global_shader_parameter_set(q[0], q[1])

# ---------------------------------------------------------------- the start

static func start(info: Dictionary, into: Node3D) -> void:
	_fn = FastNoiseLite.new()
	_fn.noise_type = FastNoiseLite.TYPE_VALUE
	_fn.fractal_type = FastNoiseLite.FRACTAL_NONE
	_fn.frequency = 1.0
	var f: Dictionary = info.far
	var fb := Data.bytes("far.bin")
	FH = fb.to_float32_array()
	FW = int(f.w); FN = int(f.h); FX = f.x0; FZ = f.z0; FS = f.s
	far = ImageTexture.create_from_image(Image.create_from_data(FW, FN, false, Image.FORMAT_RGF, fb))
	var sh: Shader = load("res://shaders/ground.gdshader")
	var mats := {}
	isles = []
	now = null
	for q: Dictionary in info.lands:
		var l := Isle.new()
		l.id = int(q.id)
		l.info = Data.home().lands[l.id]
		l.name = l.info.name
		l.role = l.info.role
		l.W = int(q.W); l.N = int(q.H); l.step = q.step
		l.x0 = q.x0; l.z0 = q.z0
		l.x1 = l.x0 + (l.W - 1) * l.step
		l.z1 = l.z0 + (l.N - 1) * l.step
		l.nb = Vector4(q.NB[0], q.NB[1], q.NB[2], q.NB[3])
		l.ns = Vector3(q.NS[0], q.NS[1], q.NS[2])
		l.pw = int(q.pw); l.ph = int(q.ph); l.aw = int(q.aw); l.ah = int(q.ah)
		l.bit = l.nb.z / l.pw
		l.res = l.aw / ((l.W - 1) * l.step)
		var hb := Data.bytes("land%d_h.bin" % l.id)
		l.h = hb.to_float32_array()
		l.paint = Data.bytes("land%d_s.bin" % l.id)
		l.own = l.paint.duplicate()
		l.shade = Data.bytes("land%d_a.bin" % l.id)
		l.shade_own = l.shade.duplicate()
		l.ht = ImageTexture.create_from_image(Image.create_from_data(l.W, l.N, false, Image.FORMAT_RGF, hb))
		l.st = ImageTexture.create_from_image(Image.create_from_data(l.pw, l.ph, false, Image.FORMAT_RGBA8, l.paint))
		l.at = ImageTexture.create_from_image(Image.create_from_data(l.aw, l.ah, false, Image.FORMAT_RGBA8, l.shade))
		if q.get("more", false):
			l.laid = Data.bytes("land%d_t.bin" % l.id)
			l.tt = ImageTexture.create_from_image(Image.create_from_data(l.pw, l.ph, false, Image.FORMAT_RGBA8, l.laid))
		else: l.tt = none()
		var m := ShaderMaterial.new()
		m.shader = sh
		for p in [["uH", l.ht], ["uS", l.st], ["uT", l.tt], ["uA", l.at], ["NB", l.nb], ["NS", l.ns]]: m.set_shader_parameter(p[0], p[1])
		mats[l.id] = m
		isles.append(l)
	Skerry.raise()
	Grounds.raise(mats)
	for a in isles:
		for b in isles:
			if a != b and a.x0 < b.x1 and b.x0 < a.x1 and a.z0 < b.z1 and b.z0 < a.z1: a.alone = false
	_take(isles[0])
	at(isles[0])
	_squares(mats, into)
	_waters(into)

## Squares of 64 cells, each fine near the eye and coarser further off.
static func _squares(mats: Dictionary, into: Node3D) -> void:
	var grids := {}
	for q: Array in Data.json("squares.json") + Grounds.squares():
		var l := isles[int(q[0])]
		var s := l.step
		var size := 64.0 * s
		var lods := [[1, 0.0, 120.0], [4, 120.0, 330.0], [16, 330.0, 0.0]] if l.id == 0 else [[1, 0.0, 145.0], [4, 145.0, 360.0], [8, 360.0, 0.0]]
		for o in lods:
			var key := "%s %s" % [s, o[0]]
			if not grids.has(key): grids[key] = _grid(s, o[0])
			var mi := MeshInstance3D.new()
			mi.mesh = grids[key]
			mi.material_override = mats[l.id]
			mi.position = Vector3(l.x0 + q[1] * s, 0, l.z0 + q[2] * s)
			mi.custom_aabb = AABB(Vector3(0, q[3] - 1.0, 0), Vector3(size, q[4] - q[3] + 2.0, size))
			mi.visibility_range_begin = o[1]
			mi.visibility_range_end = o[2]
			if o[0] > (4 if l.id == 0 else 1): mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			into.add_child(mi)

## A flat square of 64 cells; the shader lifts it to the ground. UV.x: 1 on the skirt that hides the seams, UV.y how far apart the points are.
static func _grid(s: float, m: int) -> ArrayMesh:
	var n := 64 / m
	var w := n + 1
	var p := PackedVector3Array()
	var u := PackedVector2Array()
	var ix := PackedInt32Array()
	for j in w:
		for i in w:
			p.append(Vector3(i, 0, j) * s * m)
			u.append(Vector2(0, m))
			if i < n and j < n:
				var v := j * w + i
				ix.append_array([v, v + 1, v + w, v + 1, v + w + 1, v + w])
	var ring := []
	for i in n: ring.append(i)
	for j in n: ring.append(j * w + n)
	for i in range(n, 0, -1): ring.append(n * w + i)
	for j in range(n, 0, -1): ring.append(j * w)
	var b := p.size()
	for v: int in ring:
		p.append(p[v])
		u.append(Vector2(1, m))
	for i in ring.size():
		var i2 := (i + 1) % ring.size()
		ix.append_array([ring[i], b + i, ring[i2], ring[i2], b + i, b + i2])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = p
	a[Mesh.ARRAY_TEX_UV] = u
	a[Mesh.ARRAY_INDEX] = ix
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return mesh

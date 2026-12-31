extends RefCounted
## A picture from above of each roof the player builds: its strands, its rows, the ties and rods over it (homes_bake.gd lays them on the villages' houses as they are seen from afar).
## A roof of his has 8500 triangles two metres each way and keeps them however far off he stands. A village cannot; and with a twentieth of them each corner that was left drew its own colour over half a metre: the straw was smears (Robin, 2026-12-31: "the houses to the right looks like a smudged mess compared to mine").
## So the form alone is made simpler, and what is drawn on it comes from here, as fine as his. A spot says how much lighter or darker it is than the piece's middle colour (a half: as light), so that shade, weather, moss and fire lie over it as over any corner's colour.

const N := 256                    ## spots each way: under a centimetre
const FINE := 2                   ## so many times finer it is reckoned
const DEEP := 0.10                ## what lies so far under the uppermost keeps its corners' colours: the underside, the inner straw

class FromAbove:
	var layer := 0                ## from one up; nought is none
	var mean := Vector3.ONE       ## the middle colour, as numbers
	var at := Vector2.ZERO        ## where it begins, x and z
	var size := Vector2.ONE
	var high := PackedFloat32Array()      ## how high the uppermost is, spot for spot
	func uv(v: Vector3) -> Vector2: return Vector2(2.0 * layer + clampf((v.x - at.x) / size.x, 0.002, 0.998), clampf((v.z - at.y) / size.y, 0.002, 0.998))
	func top(v: Vector3) -> float:
		var p := (Vector2(v.x, v.z) - at) / size * N
		return high[clampi(int(p.y), 0, N - 1) * N + clampi(int(p.x), 0, N - 1)]

static var _of := {}              ## by the shape
static var _named := {}           ## by what is in it
static var images: Array[Image] = []

static func clear() -> void:
	_of.clear()
	_named.clear()
	images.clear()

## What is written already, where only some houses are baked: their sheets go on after those that are there.
static func begin(from: Texture2DArray) -> void:
	clear()
	if from == null: return
	var names: Array = from.get_meta("names", [])
	for i in names.size():
		images.append(from.get_layer_data(i))
		_named[names[i]] = i + 1

static func all() -> Texture2DArray:
	var t := Texture2DArray.new()
	t.create_from_images(images)
	var names := []
	names.resize(images.size())
	for k: String in _named: names[_named[k] - 1] = k
	t.set_meta("names", names)
	return t

## bare: what mends the colour of a spot of sod without blades.
static func of(m: Mesh, sod := false) -> FromAbove:
	var key := [m.get_instance_id(), sod]
	if _of.has(key): return _of[key]
	var a := m.surface_get_arrays(0)
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var C: PackedByteArray = a[Mesh.ARRAY_CUSTOM0]
	var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	if sod: C = grown(C)
	var b := m.get_aabb().grow(0.01)
	var s := FromAbove.new()
	s.at = Vector2(b.position.x, b.position.z)
	s.size = Vector2(b.size.x, b.size.z)
	var M := N * FINE
	var by := Vector2(M, M) / s.size
	var H := PackedFloat32Array()
	H.resize(M * M)
	H.fill(-99.0)
	var R := PackedFloat32Array()
	R.resize(M * M * 3)
	for t in range(0, I.size(), 3):
		var g := [I[t], I[t + 1], I[t + 2]]
		var A: Vector3 = V[g[0]]
		var B: Vector3 = V[g[1]]
		var D: Vector3 = V[g[2]]
		if (D - A).cross(B - A).y <= 0.0: continue
		var p := (Vector2(A.x, A.z) - s.at) * by
		var q := (Vector2(B.x, B.z) - s.at) * by
		var r := (Vector2(D.x, D.z) - s.at) * by
		var area := (q - p).cross(r - p)
		if absf(area) < 1e-6: continue
		for y in range(maxi(0, ceili(minf(p.y, minf(q.y, r.y)) - 0.5)), mini(M - 1, floori(maxf(p.y, maxf(q.y, r.y)) - 0.5)) + 1):
			for x in range(maxi(0, ceili(minf(p.x, minf(q.x, r.x)) - 0.5)), mini(M - 1, floori(maxf(p.x, maxf(q.x, r.x)) - 0.5)) + 1):
				var c := Vector2(x + 0.5, y + 0.5)
				var u := (r - q).cross(c - q) / area
				var v := (p - r).cross(c - r) / area
				var w := 1.0 - u - v
				if u < -0.001 or v < -0.001 or w < -0.001: continue
				var hh := A.y * u + B.y * v + D.y * w
				var i := y * M + x
				if hh <= H[i]: continue
				H[i] = hh
				for z in 3: R[i * 3 + z] = C[g[0] * 4 + z] * u + C[g[1] * 4 + z] * v + C[g[2] * 4 + z] * w
	var img := Image.create(N, N, false, Image.FORMAT_RGB8)
	var full := PackedByteArray()
	full.resize(N * N)
	s.high.resize(N * N)
	s.high.fill(-99.0)
	var S := PackedVector3Array()
	S.resize(N * N)
	var sum := Vector3.ZERO
	var had := 0
	for y in N: for x in N:
		var c := Vector3.ZERO
		var n := 0
		for i in FINE * FINE:
			var j := (y * FINE + i / FINE) * M + x * FINE + i % FINE
			if H[j] < -90.0: continue
			c += Vector3(R[j * 3], R[j * 3 + 1], R[j * 3 + 2])
			n += 1
			s.high[y * N + x] = maxf(s.high[y * N + x], H[j])
		if n == 0: continue
		S[y * N + x] = c / n
		full[y * N + x] = 1
		sum += c / n
		had += 1
	s.mean = sum / maxi(had, 1)
	# past its edge a spot is as the nearest one that is there, or the edge would darken from afar
	for i in 14:
		var was := full.duplicate()
		for y in N: for x in N: if was[y * N + x] == 0:
			for d: Vector2i in [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]:
				var e := Vector2i(x, y) + d
				if e.x < 0 or e.y < 0 or e.x >= N or e.y >= N or was[e.y * N + e.x] == 0: continue
				S[y * N + x] = S[e.y * N + e.x]
				full[y * N + x] = 1
				break
	for y in N: for x in N:
		var c := S[y * N + x] / s.mean * 0.5 if full[y * N + x] else Vector3.ONE * 0.5
		img.set_pixel(x, y, Color(minf(c.x, 1.0), minf(c.y, 1.0), minf(c.z, 1.0)))
	img.generate_mipmaps()
	var said := HashingContext.new()
	said.start(HashingContext.HASH_MD5)
	said.update(img.get_data())
	var name_ := said.finish().hex_encode().left(12)
	if not _named.has(name_):
		images.append(img)
		_named[name_] = images.size()
	s.layer = _named[name_]
	_of[key] = s
	return s

## A bare spot in the sod is black as a hole where no blades stand round it any more: it gets the sod's colour (and out over the eaves the lighter brown is the log that holds it).
static func grown(C: PackedByteArray) -> PackedByteArray:
	var o := C.duplicate()
	var sod := Color(Shades.IS.sod)
	for j in range(0, o.size(), 4):
		if o[j + 1] < 34 or o[j + 1] < 90 and o[j + 1] >= o[j]:
			o[j] = roundi(sod.r8 * 0.94)
			o[j + 1] = roundi(sod.g8 * 0.92)
			o[j + 2] = roundi(sod.b8 * 0.90)
	return o

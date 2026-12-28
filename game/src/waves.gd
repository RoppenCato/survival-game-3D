class_name Waves
## The water's height at a place and a moment, one sum for everything: the sea's shader draws it (shaders/waves.gdshaderinc, the same numbers), and the swimmer, the boats,
## the floating trunks and whatever falls in the water ride on it. A swell out of the west that dies in the shallows, in sets, higher in hard weather; and waves that come in
## along the shore, rise, break and run up the sand and back. Lakes and rivers stand still, each at its own height.

const SW := [[0.34742, 0.12566, 1.90404, 0.150, 0.0], [0.46076, -0.38297, 2.42280, 0.085, 1.3], [0.29920, 0.94746, 3.12784, 0.040, 4.1], [1.59496, -0.16111, 3.97538, 0.020, 2.2]]
const SH := 0.24             ## a crest is sharper than a hollow
const SURF := {"k": 0.8976, "w": 1.3659, "top": 0.20, "sand": 0.32, "mid": 0.36}   ## the shore's waves: 7 m from crest to crest, one every 4.6 s, how high they stand 4 m out and at the sand
static var time := 0.0
static var _water: Array = []

static func start() -> void:
	time = 0.0
	_water = []
	for l: Dictionary in Data.home().lands:
		for q: Dictionary in l.water:
			var o := q.duplicate()
			o.l = int(l.id)
			if q.k == "lake":
				o.x0 = q.x - q.r - 3.0; o.x1 = q.x + q.r + 3.0; o.z0 = q.z - q.r - 3.0; o.z1 = q.z + q.r + 3.0
			else:
				o.x0 = 1e9; o.x1 = -1e9; o.z0 = 1e9; o.z1 = -1e9
				for p in q.pts:
					o.x0 = minf(o.x0, p[0] - 4.0); o.x1 = maxf(o.x1, p[0] + 4.0); o.z0 = minf(o.z0, p[1] - 4.0); o.z1 = maxf(o.z1, p[1] + 4.0)
			_water.append(o)

## How high a lake or a river stands there, or null.
static func fresh(x: float, z: float) -> Variant:
	for q: Dictionary in _water:
		if x < q.x0 or x > q.x1 or z < q.z0 or z > q.z1: continue
		if q.k == "lake":
			if Vector2(x - q.x, z - q.z).length() < q.r * 1.14 + 1.0: return q.y
			continue
		var m: float = q.w * 1.6
		var y := -1.0
		for i in q.pts.size() - 1:
			var a: Array = q.pts[i]
			var b: Array = q.pts[i + 1]
			var d := Vector2(b[0] - a[0], b[1] - a[1])
			var u := clampf(((x - a[0]) * d.x + (z - a[1]) * d.y) / maxf(1e-6, d.length_squared()), 0.0, 1.0)
			var e := Vector2(x - a[0] - d.x * u, z - a[1] - d.y * u).length()
			if e < m:
				m = e
				y = a[2] + (b[2] - a[2]) * u
		if y > 0.12: return y
	return null

## Which way and how fast the river runs there, metres a second.
static func stream(x: float, z: float) -> Vector2:
	for q: Dictionary in _water:
		if q.k == "lake" or x < q.x0 or x > q.x1 or z < q.z0 or z > q.z1: continue
		for i in q.pts.size() - 1:
			var a := Vector2(q.pts[i][0], q.pts[i][1])
			var d := Vector2(q.pts[i + 1][0], q.pts[i + 1][1]) - a
			var u := (Vector2(x, z) - a).dot(d) / maxf(1e-6, d.length_squared())
			if u >= 0.0 and u <= 1.0 and (Vector2(x, z) - a - d * u).length() < q.w * 1.6:
				return d.normalized() * (0.5 + clampf((q.pts[i][2] - q.pts[i + 1][2]) / d.length() * 14.0, 0.0, 1.2))
	return Vector2.ZERO

static func surf_u(x: float, z: float, q: float, t := time) -> float:
	var u := (maxf(q, 0.0) * 0.8976 + t * 1.3659 + 1.3 * sin(0.061 * x + 0.047 * z) + 0.9 * sin(-0.083 * x + 0.071 * z + 1.7)) / 6.28318
	return u - floorf(u)

static func level(x: float, z: float, t := time) -> float:
	var fr = fresh(x, z)
	if fr != null: return fr
	var d := -Land.height(x, z)
	var q := -Land.coast(x, z)
	var h := 0.0
	var k: float = Sky3.now.get("sea", 1.0) * Sky3.ss(0.15, 3.2, d) * (1.0 + 0.9 * Sky3.ss(25.0, 110.0, q))
	if k > 0.001:
		k *= 1.0 + 0.32 * sin(x * 0.0171 + z * 0.0093 - t * 0.118) + 0.18 * sin(x * -0.0067 + z * 0.0231 - t * 0.071 + 2.1)
		for w in SW:
			var s := sin(x * w[0] + z * w[1] - t * w[2] + w[4])
			h += k * w[3] * (s + SH * (2.0 * s * s - 1.0))
	if q < 17.0:
		var u := surf_u(x, z, q, t)
		var s := Sky3.ss(0.0, 0.28, u) if u < 0.28 else 1.0 - Sky3.ss(0.28, 1.0, u)
		var a := 0.32 - 0.12 * Sky3.ss(0.0, 4.0, q) if q < 4.0 else 0.20 * (1.0 - Sky3.ss(4.0, 17.0, q))
		h += (0.76 + 0.24 * sin(t * 0.105 + x * 0.05 - z * 0.04)) * a * (s * sqrt(s) - 0.36) - maxf(0.0, -q - 3.0) * 0.2
	return h

## How deep the water is there now; under nought, dry.
static func depth(x: float, z: float) -> float: return level(x, z) - Land.height(x, z)

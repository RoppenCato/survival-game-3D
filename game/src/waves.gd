class_name Waves
## The water's height at a place and a moment, one sum for everything: the sea's shader draws it (shaders/waves.gdshaderinc, the same numbers), and the swimmer, the boats,
## the floating trunks and whatever falls in the water ride on it. A swell out of the west that dies in the shallows, in sets, higher in hard weather; and waves that come in
## along the shore, rise, break and run up the sand and back. Lakes and rivers stand still, each at its own height.

const SW := [[0.34742, 0.12566, 1.90404, 0.150, 0.0], [0.46076, -0.38297, 2.42280, 0.085, 1.3], [0.29920, 0.94746, 3.12784, 0.040, 4.1], [1.59496, -0.16111, 3.97538, 0.020, 2.2]]
const SH := 0.24             ## a crest is sharper than a hollow
const SURF := {"k": 0.8976, "w": 1.3659, "top": 0.20, "sand": 0.32, "mid": 0.36}   ## the shore's waves: 7 m from crest to crest, one every 4.6 s, how high they stand 4 m out and at the sand
static var time := 0.0

static func start() -> void: time = 0.0

## Which way and how fast the river runs there, metres a second.
static func stream(x: float, z: float) -> Vector2:
	for q: Dictionary in Land._water:
		if q.k == "lake" or x < q.x0 or x > q.x1 or z < q.z0 or z > q.z1: continue
		for i in q.pts.size() - 1:
			var a := Vector2(q.pts[i][0], q.pts[i][1])
			var d := Vector2(q.pts[i + 1][0], q.pts[i + 1][1]) - a
			var u := (Vector2(x, z) - a).dot(d) / maxf(1e-6, d.length_squared())
			if u >= 0.0 and u <= 1.0 and (Vector2(x, z) - a - d * u).length() < q.w * 1.6:
				return d.normalized() * (0.5 + clampf((q.pts[i][2] - q.pts[i + 1][2]) / d.length() * 14.0, 0.0, 1.2))
	return Vector2.ZERO

static func _surf_w(x: float, z: float, q: float, t: float) -> float: return (maxf(q, 0.0) * 0.8976 + t * 1.3659 + 1.3 * sin(0.061 * x + 0.047 * z) + 0.9 * sin(-0.083 * x + 0.071 * z + 1.7)) / 6.28318

static func surf_u(x: float, z: float, q: float, t := time) -> float: return fposmod(_surf_w(x, z, q, t), 1.0)

static func level(x: float, z: float, t := time) -> float:
	var fr = Land.fresh(x, z)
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
		var w := _surf_w(x, z, q, t)
		var n := floorf(w)
		var u := w - n
		var s := Sky3.ss(0.0, 0.28, u) if u < 0.28 else 1.0 - Sky3.ss(0.28, 1.0, u)
		var a := 0.32 - 0.12 * Sky3.ss(0.0, 4.0, q) if q < 4.0 else 0.20 * (1.0 - Sky3.ss(4.0, 17.0, q))
		var e := 0.74 + 0.17 * sin(x * 0.05 - z * 0.04 + n * 2.4) + 0.10 * sin(x * -0.31 + z * 0.37 + n * 4.1) + 0.055 * sin(x * 0.83 + z * 0.71 + n * 1.3) + 0.035 * sin(x * 1.9 - z * 1.6 + n * 3.3)
		h += a * (e * s * sqrt(s) - 0.27) - maxf(0.0, -q - 3.0) * 0.2
	return h * (1.0 - Ice.calm(x, z))

## How deep the water is there now; under nought, dry.
static func depth(x: float, z: float) -> float: return level(x, z) - Land.height(x, z)

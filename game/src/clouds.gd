class_name Clouds
extends Node3D
## The clouds: sixteen bodies of mist worked out once with the light that falls into them from six sides (tools/sky/clouds.py; sky/clouds_a, clouds_b) and set out over the sky as cards. Everything is measured from the eye: the sky does not come nearer when he walks.
## FAIR: the day's own clouds, on a deck at H that goes with the wind; BANK: far ones standing on the horizon; ROLL: the closed cover's own; FRONT: the heads along the edge of a coming or a leaving cover; SCUD: rags under it.

const H := 260.0
const WIDE := 2000.0
const WD := Vector2(0.9162, 0.4008)   ## the wind goes east and a little south; the weather comes with it, out of the west
enum {FAIR, BANK, ROLL, FRONT, SCUD}
const WITH := 2                       ## so many small ones round a large one
const N := {"roll": 34, "front": 22, "scud": 9}
const GREAT := [0, 1, 2, 3]
const SMALL := [4, 5, 6, 7]
const BANKS := [8, 9, 10]
const FLATS := [11, 12, 15]
const SCUDS := [13, 14]
## The day's own sky, one after the other: n how many low clouds, s how big, t how tall, g how many of them great; b, bh the far banks, how many and how high; hi, ma the long strokes and the dabs high up.
const DAYS := [{"n": 17.0, "s": 1.95, "t": 1.05, "g": 0.75, "b": 0.75, "bh": 0.85, "hi": 0.34, "ma": 0.0}, {"n": 58.0, "s": 0.92, "t": 0.95, "g": 0.12, "b": 0.55, "bh": 0.8, "hi": 0.20, "ma": 0.0},
	{"n": 9.0, "s": 0.95, "t": 0.85, "g": 0.0, "b": 0.5, "bh": 0.7, "hi": 0.86, "ma": 0.0}, {"n": 5.0, "s": 1.1, "t": 0.9, "g": 0.4, "b": 1.0, "bh": 1.25, "hi": 0.10, "ma": 0.0},
	{"n": 24.0, "s": 1.45, "t": 1.05, "g": 0.45, "b": 0.7, "bh": 0.9, "hi": 0.42, "ma": 0.45}, {"n": 8.0, "s": 0.95, "t": 0.8, "g": 0.0, "b": 0.6, "bh": 0.8, "hi": 0.24, "ma": 1.0},
	{"n": 5.0, "s": 0.8, "t": 0.8, "g": 0.0, "b": 0.35, "bh": 0.6, "hi": 0.58, "ma": 0.0}]
## The colours of the clouds by the hour: lit, body, underside, on the sun's side of the sky and across from it; and the slate of a closed sky, which is its own and not the sunset's.
const HUE := [[0.0, "#6f86b6", "#2c4068", "#1b2b4d", "#62789f", "#293c62", "#1a294a", "#22304a"], [3.9, "#6f86b6", "#2c4068", "#1b2b4d", "#62789f", "#293c62", "#1a294a", "#22304a"],
	[4.7, "#d39a98", "#77739c", "#434e7e", "#7d83b0", "#525b8c", "#35416c", "#3b4866"], [5.4, "#ffb98c", "#de9693", "#80739e", "#d5a5b4", "#978db2", "#666a9a", "#5a6680"],
	[6.1, "#ffdcae", "#efb7a2", "#a592b2", "#f8cebe", "#cab4c4", "#8f95ba", "#737f92"], [7.9, "#fff0d2", "#ecdfd6", "#a9b6ce", "#fff3e2", "#dfe3ea", "#a2b5cf", "#8996a6"],
	[10.5, "#fffaf0", "#d8e2ec", "#94abc8", "#fffaf0", "#d8e2ec", "#94abc8", "#8f9cac"], [15.0, "#fffaf0", "#d8e2ec", "#94abc8", "#fffaf0", "#d8e2ec", "#94abc8", "#8f9cac"],
	[17.6, "#fff3d8", "#ece4da", "#abb6c8", "#fff6e4", "#e1e5ea", "#a4b7cf", "#8b98a8"], [19.4, "#ffe2a4", "#efc49c", "#a490a8", "#ffe4c0", "#d6c4c6", "#8f9cbf", "#818d9f"],
	[20.4, "#ffcf88", "#e39274", "#7f6b96", "#e6b2a8", "#a98c9f", "#6f719e", "#68748c"], [21.1, "#ff9d68", "#bd6c78", "#584f82", "#a489a8", "#6c6a98", "#454f82", "#4a5672"],
	[21.8, "#94809e", "#4f5584", "#2d3b68", "#66739f", "#3c4b79", "#26355f", "#2f3d5a"], [22.7, "#6f86b6", "#2c4068", "#1b2b4d", "#62789f", "#293c62", "#1a294a", "#22304a"], [24.0, "#6f86b6", "#2c4068", "#1b2b4d", "#62789f", "#293c62", "#1a294a", "#22304a"]]

static var it: Clouds
static var fr := Vector4(-9, -9, 99, 0)   ## the closed cover: where its two edges stand along the wind, how far to the sides it reaches, whether there is any
static var dr := 0.0
static var away := 0.0       ## 1: none of them are there; the rite has a sky of its own (rite.gd)
static var mats: Array[ShaderMaterial] = []
static var _hues := []
static var _tall := PackedFloat32Array()      ## how high each of the sixteen is for its breadth
var cards: MultiMesh
var cloud_mat: ShaderMaterial
var list: Array[Card] = []
var F := {}          ## the day's kind of sky, going over into the next one's
var _day := -1
var _relay := 1.0
var _busy := 0.0
var _turn := 0
var _owed := 0.0
var _most := 0
var _first := true

class Card:
	var big := false      ## of the great kind; changes only while it is not seen
	var k := 0
	var i := 0
	var x := 0.0
	var z := 0.0
	var y := 1.0
	var r := 0.0
	var sz := 1.0
	var c := 0.0
	var per := 300.0
	var ph := 0.0
	var fl := 1.0
	var g := 0.0
	var sd := 0.0
	var a := 0.0
	var b := 0.0
	var far := false
	var w := 0.0
	var h := 0.0
	var cell := 0
	var thick := 1.0
	var one := false
	var j := 0.0

## The browser version's own dice (mulberry32), so that a day's sky is the same in both.
class Dice:
	var s: int
	func _init(seed_: int) -> void: s = seed_ & 0xFFFFFFFF
	func roll() -> float:
		s = (s + 0x6D2B79F5) & 0xFFFFFFFF
		var t := ((s ^ (s >> 15)) * (s | 1)) & 0xFFFFFFFF
		t = ((t + (((t ^ (t >> 7)) * (t | 61)) & 0xFFFFFFFF)) & 0xFFFFFFFF) ^ t
		return ((t ^ (t >> 14)) & 0xFFFFFFFF) / 4294967296.0

static func kind_of(n: int) -> int: return (maxi(1, n) - 1) % DAYS.size()

static func hue(t: float, j: int) -> Vector3:
	t = fposmod(t, 24.0)
	var i := 0
	while i < _hues.size() - 2 and t >= _hues[i + 1][0]: i += 1
	var a: Array = _hues[i]
	var b: Array = _hues[i + 1]
	return (a[j] as Vector3).lerp(b[j], (t - a[0]) / (b[0] - a[0]))

## Handed to everything that is drawn in the sky: the dome, the cards, the stars.
static func give(name: String, v: Variant) -> void:
	for m in mats: m.set_shader_parameter(name, v)

## How much of the closed cover stands over a spot on the deck: s along the wind, l across it. The shaders make the same sum (sky_ceil.gdshaderinc).
static func closed_at(s: float, l: float) -> float:
	if fr.w <= 0.0: return 0.0
	return fr.w * Sky3.ss(-1.2, 0.4, fr.x - s) * Sky3.ss(-1.2, 0.4, s - fr.y) * (1.0 - Sky3.ss(fr.z - 0.4, fr.z + 1.0, absf(l)))

func start(info: Dictionary) -> void:
	it = self
	fr = Vector4(-9, -9, 99, 0)
	dr = 0.0
	away = 0.0
	_hues = []
	for q in HUE:
		var row := [q[0]]
		for i in range(1, 8): row.append(Sky3.hex(q[i]))
		_hues.append(row)
	F = DAYS[0].duplicate()
	var R := Dice.new(4711)
	for q in info.cloudList:
		if q.k != "fair": continue
		var c := Card.new()
		for k in ["x", "z", "r", "y", "sz", "c", "per", "ph", "fl", "sd"]: c.set(k, float(q[k]))
		list.append(c)
	var at := _spread(R, N.roll, 9)
	for i: int in N.roll:
		var c := Card.new()
		c.k = ROLL
		c.x = at[i].x
		c.z = at[i].y
		c.y = 0.80 + 0.30 * R.roll()
		c.sz = 0.6 + 0.85 * R.roll()
		c.thick = 0.7 + 0.6 * R.roll()
		c.one = R.roll() < 0.34
		c.c = R.roll()
		c.fl = -1.0 if R.roll() < 0.5 else 1.0
		c.sd = R.roll()
		list.append(c)
	for i in 24:
		var c := Card.new()
		c.k = BANK
		c.i = i
		c.sd = R.roll()
		list.append(c)
	for i: int in N.front:
		var c := Card.new()
		c.k = FRONT
		c.i = i
		c.fl = -1.0 if R.roll() < 0.5 else 1.0
		c.c = R.roll()
		c.sz = 0.8 + 0.5 * R.roll()
		c.sd = R.roll()
		c.j = R.roll() - 0.5
		list.append(c)
	for i: int in N.scud:
		var c := Card.new()
		c.k = SCUD
		c.x = (R.roll() * 2.0 - 1.0) * 700.0
		c.z = (R.roll() * 2.0 - 1.0) * 700.0
		c.fl = -1.0 if R.roll() < 0.5 else 1.0
		c.c = R.roll()
		c.sz = 0.7 + 0.7 * R.roll()
		c.sd = R.roll()
		list.append(c)
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-1, 0, 0), Vector3(1, 0, 0), Vector3(1, 1, 0), Vector3(-1, 1, 0)])
	a[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	cards = MultiMesh.new()
	cards.transform_format = MultiMesh.TRANSFORM_3D
	cards.mesh = m
	_most = list.size() + WITH * list.filter(func(q): return q.k == FAIR).size()
	cards.instance_count = _most
	cards.custom_aabb = AABB(Vector3.ONE * -1e5, Vector3.ONE * 2e5)
	cloud_mat = ShaderMaterial.new()
	cloud_mat.shader = load("res://shaders/cloud.gdshader")
	cloud_mat.render_priority = -100
	cloud_mat.set_shader_parameter("uAa", load("res://sky/clouds_a.png"))
	cloud_mat.set_shader_parameter("uAb", load("res://sky/clouds_b.png"))
	var sheet: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://sky/clouds.json"))
	var cells: Array[Vector4] = []
	_tall.clear()
	for c in sheet.box:
		cells.append(Vector4(c[0] / sheet.size[0], c[1] / sheet.size[1], c[2] / sheet.size[0], c[3] / sheet.size[1]))
		_tall.append(c[3] / c[2])
	cloud_mat.set_shader_parameter("uCell", cells)
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = cards
	mi.material_override = cloud_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	mats = [Sky3.it.sky_mat, cloud_mat]

## Places each the farthest from the others of so many throws: they all go at one pace, so two that stood in one another would do so for good.
func _spread(R: Dice, n: int, throws: int) -> PackedVector2Array:
	var l := PackedVector2Array()
	for i in n:
		var best := Vector2.ZERO
		var m := -1.0
		for j in throws:
			var p := Vector2((R.roll() * 2.0 - 1.0) * WIDE, (R.roll() * 2.0 - 1.0) * WIDE)
			var d := 1e9
			for o in l:
				var e := (p - o).abs()
				d = minf(d, Vector2(minf(e.x, 2.0 * WIDE - e.x), minf(e.y, 2.0 * WIDE - e.y)).length())
			if d > m:
				m = d
				best = p
		l.append(best)
	return l

## A day's banks: gathered in three or four places round the horizon with open sky between them, in two rows, the farther one paler.
func _banks(n: int) -> void:
	var R := Dice.new(900 + n * 31)
	var G := 3 + int(R.roll() * 2.0)
	var a0 := R.roll() * 6.283
	for q in list:
		if q.k != BANK: continue
		q.far = q.i % 2 == 1
		q.a = a0 + (q.i % G + 0.5 * (R.roll() - 0.5)) * 6.283 / G + (R.roll() - 0.5) * 6.283 / G * 0.75
		q.w = (0.30 if q.far else 0.42) + 0.42 * R.roll()
		q.h = (0.052 if q.far else 0.075) + 0.055 * R.roll() * R.roll()
		q.b = (0.030 if q.far else 0.012) + 0.012 * R.roll()
		q.r = R.roll()
		q.cell = BANKS[int(R.roll() * 3.0)]
		q.fl = -1.0 if R.roll() < 0.5 else 1.0

## The height over the horizon, as its sine, of a spot on the deck.
static func _rise(r: float) -> float:
	var a := 0.0
	var b := 1.5708
	for i in 14:
		var m := (a + b) / 2.0
		if cos(m) / (sin(m) + 0.16) > r: a = m
		else: b = m
	return sin(a)

## s: {n day, t hour, wind metres a second on the deck, jump, sun: where the light comes from, rh: how high the rolls, scud, night}
static func tick(dt: float, s: Dictionary) -> void:
	if it: it._tick(dt, s)

func _tick(dt: float, s: Dictionary) -> void:
	give("uSd", s.sun)
	var fresh: float = clampf(_relay, 0.0, 1.0)      # with a new day the high ones thin out, and others come
	var few: float = minf(1.0, 0.40 + 0.60 * Waters.it.get("fair", 1.0))      # over the north's long dusk no more than some
	var now := Sky3.now
	few *= 1.0 - Sky3.ss(0.0, 0.55, maxf(maxf(now.mist, now.dim), maxf(now.rain, now.snow)))      # and none in mist, rain and storm
	give("uHk", Vector2(F.hi * (1.0 - 0.72 * s.night), F.ma * (1.0 - 0.6 * s.night)) * few * (1.0 - away) * fresh * fresh * (3.0 - 2.0 * fresh))
	give("uHo", Vector3(fposmod(_day * 7.13, 23.0), fposmod(_day * 4.37, 19.0), 0.55 * sin(_day * 2.4)))
	_owed += dt
	_turn -= 1
	cloud_mat.set_shader_parameter("uGo", WD * s.wind * _owed if _turn >= 0 and not s.jump else Vector2.ZERO)
	if _turn >= 0 and not s.jump: return   # laid out anew every fourth frame; between those the shader carries them on, or they would go in small jerks
	_turn = 3 if _busy <= 0.0 else 0      # while one day's clouds give way to the next's in every frame, or they would fade by steps
	_busy = maxf(0.0, _busy - _owed)
	dt = _owed
	_owed = 0.0
	var ss := Sky3.ss
	var jump: bool = s.jump or _first
	_first = false
	var D: Dictionary = DAYS[kind_of(s.n)]
	for k in F: F[k] = D[k] if jump else lerpf(F[k], D[k], minf(1.0, dt * 0.12))
	if _day != s.n:
		_busy = 0.0 if jump else 30.0
		_relay -= dt / 12.0
		if jump or _relay <= 0.0:
			_relay = 1.0 if jump else 0.0
			_day = s.n
			_banks(_day)
	elif _relay < 1.0: _relay = minf(1.0, _relay + dt / 12.0)
	# small in the morning, tallest at three, flat again towards evening
	var t: float = s.t
	var tall: float = 0.62 + 0.55 * ss.call(7.5, 14.5, t) * (1.0 - ss.call(16.5, 20.5, t))
	var many: float = (0.55 + 0.45 * ss.call(7.0, 12.0, t)) * (1.0 - 0.45 * ss.call(18.5, 21.5, t)) * Waters.it.get("fair", 1.0)
	var step: Vector2 = WD * s.wind * dt
	var shut := fr.w > 0.0
	var out := []
	for q in list:
		match q.k:
			FAIR:
				q.x = _round(q.x + step.x, WIDE)
				q.z = _round(q.z + step.y, WIDE)
				q.ph = fmod(q.ph + dt / q.per, 1.0)
				var want := Sky3.ss(0.0, 0.10, F.n / 64.0 * many - q.r)
				if want <= 0.0 and q.g < 0.004 and not jump: continue
				var y := H * q.y
				var L := Vector3(q.x, y, q.z).length()
				var e := y / L
				want *= (1.0 - Sky3.ss(0.70, 0.90, e)) * (1.0 - Sky3.ss(1600.0, 1980.0, maxf(absf(q.x), absf(q.z)))) * Sky3.ss(0.0, 0.16, q.ph) * (1.0 - Sky3.ss(0.84, 1.0, q.ph))
				if shut:
					var k := 1.0 / (e + 0.16) / L
					want *= 1.0 - closed_at((q.x * WD.x + q.z * WD.y) * k, (-q.x * WD.y + q.z * WD.x) * k)
				if q.big != (q.c < F.g):
					if jump or q.g < 0.01: q.big = q.c < F.g
					else: want = 0.0
				q.g = want if jump else lerpf(q.g, want, minf(1.0, dt * 0.25))
				var big: bool = q.big
				var w: float = (330.0 if big else 270.0) * q.sz * F.s
				var cell: int = GREAT[int(q.c * 37.0) % 4] if big else (SMALL + FLATS)[int(q.c * 41.0) % 7]
				var up: float = (0.62 + 0.38 * F.t * tall) * (0.85 + 0.15 * tall)
				_lay(out, q, q.x, y, q.z, w, w * _tall[cell] * up, cell, q.g, 0.0, 0.0, 1.0)
				if big or int(q.c * 53.0) % 3 == 0:      # small ones keep it company, before it and beside it, on the same floor
					for j in WITH:
						var u := fposmod(q.c * (97.0 + 61.0 * j) + 0.37 * j, 1.0)
						var o: int = (FLATS + SCUDS + SMALL)[int(u * 41.0) % 9]
						var a := atan2(q.x, q.z) + (1.0 if (j + int(q.c * 7.0)) % 2 == 0 else -1.0) * PI / 2.0
						var off := Vector2(sin(a), cos(a)) * w * (0.42 + 0.30 * u) - Vector2(q.x, q.z).normalized() * w * 0.12 * (j + 0.5)
						var b := w * (0.34 + 0.34 * fposmod(u * 7.3, 1.0))
						_lay(out, q, q.x + off.x, y - 4.0, q.z + off.y, b, b * _tall[o] * up, o, q.g * (0.72 + 0.28 * u), 0.0, 0.0, 1.0, u)
			BANK:
				var c := sin(q.a)
				var d := cos(q.a)
				var want: float = Sky3.ss(0.0, 0.15, F.b - q.r * 0.9) * Waters.it.get("fair", 1.0)
				if shut: want *= 1.0 - closed_at((c * WD.x - d * WD.y) * 5.0, (-c * WD.y - d * WD.x) * 5.0)
				q.g = want if jump else lerpf(q.g, want, minf(1.0, dt * 0.4))
				q.a += dt * 0.00035 * (0.6 if q.far else 1.0)
				_lay(out, q, c * 2100.0, q.b * 2100.0, -d * 2100.0, q.w * 2100.0, q.w * 2100.0 * _tall[q.cell] * (0.34 + 4.0 * q.h) * F.bh * (0.75 + 0.35 * tall), q.cell, q.g * _relay, 0.0, 0.42 if q.far else 0.24, 1.0)
			ROLL:   # the closed cover's own rolls, laid across the sky like the banks
				q.x = _round(q.x + step.x * 1.15, WIDE)
				q.z = _round(q.z + step.y * 1.15, WIDE)
				if not shut and q.g < 0.004:
					q.g = 0.0
					continue
				var y := H * q.y
				var L := Vector3(q.x, y, q.z).length()
				var e := y / L
				var k := 1.0 / (e + 0.16) / L
				var S := (q.x * WD.x + q.z * WD.y) * k
				var l := (-q.x * WD.y + q.z * WD.x) * k
				var want := closed_at(S - 0.5, l) * closed_at(S + 0.5, l) * (1.0 - Sky3.ss(0.62, 0.84, e)) * (1.0 - Sky3.ss(1650.0, 1980.0, maxf(absf(q.x), absf(q.z))))
				q.g = want if jump else lerpf(q.g, want, minf(1.0, dt * 0.5))
				var w := (560.0 if q.one else 980.0) * q.sz
				_lay(out, q, q.x, y, q.z, w, w * (0.24 if q.one else 0.15) * q.thick * s.rh, SMALL[int(q.c * 4.0)] if q.one else BANKS[int(q.c * 3.0)], q.g, 2.0, 0.02, 0.0)
			FRONT:   # two rows: along the edge that comes, and along the edge that goes
				if not shut: continue
				var back := q.i % 2 == 1
				var j := (q.i >> 1) / (N.front / 2.0 - 1.0) * 2.0 - 1.0
				var l := j * minf(fr.z, 5.2) + q.j * 0.6
				var e := fr.y if back else fr.x
				var g := fr.w * (1.0 - Sky3.ss(5.5, 6.6, absf(e)))
				if g < 0.01: continue
				var S := e + (1.0 if back else -1.0) * (0.10 + 0.25 * q.j + (1.1 if fr.z < 9.0 else 0.10) * j * j)
				var r := maxf(1e-3, Vector2(S, l).length())
				var y := _rise(minf(r, 6.2))
				var ho := sqrt(1.0 - y * y)
				var k := minf(H / maxf(y, 0.05), 2050.0)
				g *= 1.0 - Sky3.ss(0.72, 0.90, y)
				var w := 620.0 * q.sz * (k / 1200.0 * 0.6 + 0.4)
				_lay(out, q, (S * WD.x - l * WD.y) / r * ho * k, y * k, (S * WD.y + l * WD.x) / r * ho * k, w, w * 0.46, GREAT[int(q.c * 5.0)] if q.c < 0.6 else SMALL[int((q.c - 0.6) * 10.0)], g, 0.45 if back else 0.80, 0.02, 0.0 if back else 0.6)
			SCUD:
				q.x = _round(q.x + step.x * 1.9, 700.0)
				q.z = _round(q.z + step.y * 1.9, 700.0)
				if not shut and q.g < 0.004:
					q.g = 0.0
					continue
				var L := Vector3(q.x, 125.0, q.z).length()
				var e := 125.0 / L
				var k := 1.0 / (e + 0.16) / L
				var want: float = s.scud * closed_at((q.x * WD.x + q.z * WD.y) * k + 0.6, (-q.x * WD.y + q.z * WD.x) * k) * (1.0 - Sky3.ss(0.75, 0.9, e)) * (1.0 - Sky3.ss(560.0, 690.0, maxf(absf(q.x), absf(q.z))))
				q.g = want if jump else lerpf(q.g, want, minf(1.0, dt * 0.5))
				_lay(out, q, q.x, 125.0, q.z, 330.0 * q.sz, 46.0 * q.sz, SCUDS[int(q.c * 4.0)] if q.c < 0.5 else SMALL[int((q.c - 0.5) * 8.0)], q.g * 0.93, 1.5, 0.04, 0.0)
	_in_water(out)
	out.sort_custom(func(p, r): return p[0] > r[0])   # the farthest first
	var buf := PackedFloat32Array()
	for v: PackedFloat32Array in out: buf.append_array(v.slice(1))
	buf.resize(_most * 12)
	cards.buffer = buf
	cards.visible_instance_count = out.size()

static func _round(x: float, w: float) -> float: return x - 2.0 * w if x > w else x

## One card: its place, how whole it is (g), half its breadth, its height, which shape, which way round; then dark: how much of a storm's side he sees, haze, how much light gets at it, and its own number.
## The sixteen that show most in the water: low over the sea, or great.
func _in_water(out: Array) -> void:
	var l := []
	for v: PackedFloat32Array in out:
		if v[9] > 1.0: continue
		var r := maxf(1.0, Vector2(v[1], v[3]).length())
		var e := v[2] / r
		if e < 1.6: l.append([v[4] * v[5] * v[6] / (r * r) / (0.25 + e), v, r])
	l.sort_custom(func(p, q): return p[0] > q[0])
	var d: Array[Vector4] = []
	var g: Array[Vector4] = []
	for i in mini(16, l.size()):
		var v: PackedFloat32Array = l[i][1]
		var r: float = l[i][2]
		d.append(Vector4(v[1] / r, v[3] / r, v[2] / r, maxf(0.02, v[6] / r)))
		g.append(Vector4(clampf(v[5] / r, 0.02, 1.5), v[4] * (1.0 - 0.6 * v[10]), v[11], 0.0))
	if d:
		give("uCd", d)
		give("uCe", g)
	give("uCn", d.size())

static func _lay(out: Array, q: Card, x: float, y: float, z: float, w: float, h: float, cell: int, g: float, dark: float, haze: float, lit: float, own := -1.0) -> void:
	g *= 1.0 - away
	if g > 0.01: out.append(PackedFloat32Array([x * x + y * y + z * z, x, y, z, g, w / 2.0, h, cell, q.fl if own < 0.0 else signf(own - 0.5), dark, haze, lit, q.sd if own < 0.0 else own]))

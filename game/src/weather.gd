class_name Weather
extends Node3D
## The weather: which kind a day has and how it comes and goes (the 2D game's shares for each season), what it does to the light of the hour, and what falls.
## The numbers are the browser version's sky.js. The clouds take the sun, not the light: the land stays bright and loses its hard shadows. It changes nothing for him: no cold, no wet, no slower walk.

const KINDS := {"clear": {}, "shower": {"rain": 0.42, "cov": 0.62, "dim": 0.30, "wind": 1.05, "sea": 1.15, "f": 1.3}, "rain": {"rain": 0.72, "cov": 0.95, "dim": 0.72, "dark": 0.10, "wind": 1.35, "sea": 1.35, "f": 2.0},
	"storm": {"rain": 1.0, "cov": 1.0, "dim": 0.88, "dark": 0.55, "wind": 2.1, "sea": 1.95, "f": 2.7, "flash": 1.0}, "mist": {"mist": 1.0, "cov": 0.40, "dim": 0.34, "wind": 0.35, "sea": 0.65, "f": 1.5},
	"overcast": {"cov": 0.92, "dim": 0.60, "wind": 1.15, "sea": 1.2, "f": 1.25}, "snow": {"snow": 0.42, "cov": 0.92, "dim": 0.52, "wind": 0.6, "f": 2.0},
	"heavySnow": {"snow": 0.75, "cov": 1.0, "dim": 0.70, "wind": 1.1, "sea": 1.2, "f": 4.2}, "blizzard": {"snow": 1.0, "cov": 1.0, "dim": 0.85, "wind": 2.4, "sea": 1.7, "f": 8.0}}
## Seconds from nothing to full, and back.
const RAMP := {"shower": [12.0, 18.0], "rain": [20.0, 30.0], "storm": [25.0, 35.0], "mist": [40.0, 90.0], "snow": [20.0, 30.0], "heavySnow": [25.0, 30.0], "blizzard": [20.0, 30.0], "overcast": [40.0, 60.0]}
## The share of days each weather has.
const YEAR := {"spring": [["clear", 0.5], ["shower", 0.38], ["mist", 0.12]], "summer": [["clear", 0.85], ["shower", 0.1], ["mist", 0.05]],
	"autumn": [["clear", 0.22], ["overcast", 0.13], ["rain", 0.3], ["storm", 0.1], ["mist", 0.25]], "winter": [["clear", 0.45], ["snow", 0.35], ["heavySnow", 0.15], ["blizzard", 0.05]]}
const DUSK_AT := 840.0
const SEED := 11
## A closed sky comes from somewhere: out of the west, with the wind. It is a cover with two edges, F1 that comes and F2 that goes, along a line over his head: -6.3 is the horizon in the west, 0 straight over him,
## 6.3 the horizon in the east. ca, cb: how dark and how light of the slate; gap: under it; roll, low, rain, slit: see uCk in clouds.gd.
const LOOK := {"shower": {"rh": 1.3, "ca": 0.60, "cb": 1.45, "gap": 1.8, "roll": 0.75, "low": 0.15, "rain": 0.85, "slit": 0.2, "scud": 0.35, "dk": 0.45, "warm": 0.0},
	"rain": {"rh": 0.85, "ca": 0.74, "cb": 1.32, "gap": 1.62, "roll": 0.80, "low": 0.55, "rain": 0.9, "slit": 0.85, "scud": 0.9, "dk": 0.5, "warm": 0.35},
	"storm": {"rh": 1.45, "ca": 0.33, "cb": 0.92, "gap": 1.62, "roll": 1.0, "low": 0.90, "rain": 0.8, "slit": 0.0, "scud": 1.0, "dk": 1.0, "warm": 0.0},
	"overcast": {"rh": 1.0, "ca": 1.30, "cb": 2.02, "gap": 1.85, "roll": 0.30, "low": 0.50, "rain": 0.0, "slit": 1.0, "scud": 0.0, "dk": 0.1, "warm": 0.7},
	"snow": {"rh": 0.8, "ca": 1.95, "cb": 2.35, "gap": 2.2, "roll": 0.05, "low": 0.5, "rain": 0.25, "slit": 0.0, "scud": 0.0, "dk": 0.0, "warm": 1.0},
	"heavySnow": {"rh": 0.8, "ca": 1.70, "cb": 2.15, "gap": 2.1, "roll": 0.10, "low": 0.6, "rain": 0.5, "slit": 0.0, "scud": 0.0, "dk": 0.1, "warm": 1.0},
	"blizzard": {"rh": 0.8, "ca": 1.50, "cb": 2.05, "gap": 2.1, "roll": 0.15, "low": 0.7, "rain": 0.7, "slit": 0.0, "scud": 0.4, "dk": 0.2, "warm": 0.8}}
const LEAD := 84.0   ## seconds from when the edge shows until it is over him

static var it: Weather
static var kind := ""        ## held at this one; "": as the days bring it
static var F1 := -9.0
static var F2 := -9.0
static var look := {}
static var _w := {}          ## how much of each kind there is
static var _lw := {}         ## how much of each look
static var _spells := []
static var _sn := ""
static var _held := ""
static var _last := -1.0
static var _jump := true
static var _drift := Vector2.ZERO
static var _bolt_at := 9.0   ## seconds to the next flash
static var _fl := {}
static var _spring := -1          ## the day spring came, as far as is known here
static var _gale := 0.0

# ---- which weather a day has (the 2D game's src/weather.js, the same numbers for the same day)

class Dice:
	var s: int
	func _init(seed_: int) -> void: s = maxi(1, seed_)
	func roll() -> float:
		s = (s * 16807) % 2147483647
		return (s - 1) / 2147483646.0

static func kind_of(sea: String, n: int) -> String:
	var x := Dice.new(SEED * 31 + n * 7919 + 17).roll()
	var rows: Array = Waters.year(sea, YEAR)
	var sum := 0.0
	for r in rows:
		sum += r[1]
		if x < sum: return r[0]
	return rows[-1][0]

## The day's spells, [kind, from, to] in hours. The first day is always fair.
static func spells_of(sea: String, n: int) -> Array:
	if n < 2: return []
	var R := Dice.new(SEED * 131 + n * 104729 + 5)
	var k := kind_of(sea, n)
	var before := kind_of(sea, n - 1)
	var out := []
	var put := func(what: String, at: float, len_: float) -> void: out.append([what, Sky3.RISE + at / 75.0, Sky3.RISE + (at + len_) / 75.0])
	if before in ["rain", "storm"] and k != "mist" and R.roll() < 0.5: put.call("mist", 0.0, 260.0)   # after a wet day, mist at dawn on half the mornings
	match k:
		"shower":
			var at := 60.0 + R.roll() * 200.0
			var i := 0
			while i < 1 + floorf(R.roll() * 3.0) and at < DUSK_AT - 100.0:
				var l := 50.0 + R.roll() * 50.0
				put.call("shower", at, l)
				at += l + 120.0 + R.roll() * 200.0
				i += 1
		"mist": put.call("mist", 0.0, 260.0 + R.roll() * 80.0)
		"overcast": put.call("overcast", 0.0, DUSK_AT)
		"rain":
			var at := 100.0 + R.roll() * 500.0
			var l := 150.0 + R.roll() * 150.0
			put.call("overcast", at - 60.0, l + 120.0)
			put.call("rain", at, l)
		"storm":
			var at := 150.0 + R.roll() * 400.0
			var l := 120.0 + R.roll() * 120.0
			put.call("overcast", at - 150.0, l + 330.0)
			put.call("rain", at - 60.0, 60.0)
			put.call("storm", at, l)
			put.call("rain", at + l, 90.0)
		"snow":
			var at := 60.0 + R.roll() * 400.0
			put.call("snow", at, 200.0 + R.roll() * 200.0)
		"heavySnow":
			var at := 80.0 + R.roll() * 400.0
			var l := 180.0 + R.roll() * 120.0
			put.call("snow", at - 60.0, 60.0)
			put.call("heavySnow", at, l)
			put.call("snow", at + l, 90.0)
		"blizzard":
			var at := 120.0 + R.roll() * 400.0
			var l := 60.0 + R.roll() * 60.0
			put.call("heavySnow", at - 60.0, 60.0)
			put.call("blizzard", at, l)
			put.call("heavySnow", at + l, 120.0)
	return out

static func set_kind(k: String) -> void:
	kind = k
	_jump = true

static func sheltered() -> bool: return Sky3.now.rain > 0.5 or Sky3.now.snow > 0.6

func start() -> void:
	it = self
	kind = ""
	F1 = -9.0
	F2 = -9.0
	_w = {}
	_lw = {}
	look = {"ca": 0.0, "cb": 0.0, "gap": 0.0, "roll": 0.0, "low": 0.0, "rain": 0.0, "slit": 0.0, "scud": 0.0, "dk": 0.0, "warm": 0.0, "rh": 0.0}
	for k in RAMP: _w[k] = 0.0
	for k in LOOK: _lw[k] = 0.0
	_sn = ""
	_held = ""
	_last = -1.0
	_jump = true
	_drift = Vector2.ZERO
	_fl = {}
	_bolt_at = 9.0
	_falling()

static func _pace(f: float) -> float: return 6.3 / LEAD if f < 0.0 else 0.19

## on: what the day has now; soon: a closed sky on its way or here that is not yet going. What is to be felt stays in `on`: nothing before the cover is over him, and not over before it has gone.
static func _front(on: Dictionary, soon: String, adv: float, jump: bool) -> void:
	var cur := ""
	for k in on:
		if LOOK.has(k): cur = k; break
	var cap := 2.5 if soon == "shower" else 9.0
	if jump:
		F1 = (2.5 if cur == "shower" else 9.0) if cur else -9.0
		F2 = -2.7 if cur == "shower" else -9.0
		_held = cur
		if cur:
			for k in _lw: _lw[k] = 1.0 if k == cur else 0.0
		return
	var any := F1 > -6.6
	if soon:
		if not any:
			F1 = -6.55
			F2 = -11.7 if soon == "shower" else -9.0
			for k in _lw: _lw[k] = 1.0 if k == soon else 0.0
		if F1 < cap: F1 = minf(cap, F1 + _pace(F1) * adv)
		if soon == "shower": F2 = minf(-2.7, F2 + _pace(F1) * adv)
		elif F2 > -9.0: F2 = maxf(-9.0, F2 - 0.1 * adv)
		for k in _lw: _lw[k] = clampf(_lw[k] + (1.0 if k == soon else -1.0) * adv / 22.0, 0.0, 1.0)
	elif any:
		if F2 < -6.55: F2 = -6.55
		F1 = minf(9.0, F1 + 0.12 * adv)
		F2 += _pace(F2) * adv
		if F2 >= 8.5:
			F1 = -9.0
			F2 = -9.0
			_held = ""
	if cur: _held = cur
	if F1 < 0.3 or F2 > 0.3:
		for k in on.keys():
			if LOOK.has(k): on.erase(k)
	if not cur and _held and F1 > 0.3 and F2 < -0.3: on[_held] = 1

static func _hash(n: float) -> float:
	var q := sin(n * 127.1 + 3.7) * 43758.5453
	return q - floorf(q)

## Goes on with the weather, and lays its hand on the light of the hour (L, from Sky3.at).
static func tick(dt: float, L: Dictionary, jumped: bool) -> void:
	var N := Sky3.now
	var t := Sky3.hour
	var n := Sky3.day
	var ss := Sky3.ss
	var pace := maxf(Sky3.pace, 1e-6)
	if Sky3.season + str(n) != _sn:
		_sn = Sky3.season + str(n)
		_spells = spells_of(Sky3.season, n)
	var gone := 0.0 if _last < 0.0 else fposmod(t - _last + 12.0, 24.0) - 12.0
	_last = t
	var jump := jumped or _jump or absf(gone) > 0.4   # he slept, or the hour was set: the weather is where it would be
	_jump = false
	var on := {}
	var soon := ""
	if kind:
		if kind != "clear": on[kind] = 1
		if LOOK.has(kind): soon = kind
	else:
		var lead := LEAD * pace
		for q in _spells:
			if t > q[1] and t < q[2]: on[q[0]] = 1
			if LOOK.has(q[0]) and t > q[1] - lead and t < q[2] - lead: soon = q[0]
	_front(on, soon, dt, jump)
	var D: Dictionary = Clouds.DAYS[Clouds.kind_of(n)]
	var p := {"rain": 0.0, "snow": 0.0, "mist": 0.0, "cov": 0.12 + 0.34 * minf(1.0, D.n * D.s / 26.0) + 0.04 * sin(t * 0.7 + n), "dim": 0.0, "dark": 0.0, "flash": 0.0, "wind": 0.75 + 0.35 * _hash(n + 9.0), "sea": 1.0, "f": 1.0}
	for k: String in _w:
		var want := 1.0 if on.has(k) else 0.0
		_w[k] = want if jump else move_toward(_w[k], want, dt / RAMP[k][0 if want > 0.5 else 1])
		var v := ss.call(0.0, 1.0, _w[k]) as float
		if v <= 0.0: continue
		var q: Dictionary = KINDS[k]
		for m: String in q:
			if m == "f" or m == "sea": p[m] = p[m] * (1.0 + (q[m] - 1.0) * v) if q[m] < 1.0 else maxf(p[m], 1.0 + (q[m] - 1.0) * v)
			elif m == "wind" or m == "cov": p[m] = lerpf(p[m], q[m], v) if m == "wind" else maxf(p[m], lerpf(p[m], q[m], v))
			else: p[m] = maxf(p[m], q[m] * v)
	if Crossing.mist > 0.0:       # out between two waters: grey, still and close
		p.mist = maxf(p.mist, Crossing.mist)
		p.cov = maxf(p.cov, Crossing.mist)
		p.dim = maxf(p.dim, 0.55 * Crossing.mist)
	# the storm of the rite, whatever the day has: the sky closes everywhere at once, the wind gets up, and then the rain
	var g: float = clampf(Main.it.gale, 0.0, 1.0) if Main.it and not Sky3.under else 0.0
	if g > 0.0:
		p.cov = maxf(p.cov, g)
		p.dim = maxf(p.dim, 0.80 * g)
		p.dark = maxf(p.dark, 0.80 * g)
		p.wind = maxf(p.wind, lerpf(p.wind, 2.2, g))
		p.sea = maxf(p.sea, lerpf(p.sea, 1.8, g))
		p.f = maxf(p.f, lerpf(p.f, 2.4, g))
		p.rain = maxf(p.rain, 0.95 * ss.call(0.30, 1.0, g))
	_gale = g
	# the ground: wet through in under a minute of rain, dry again in two or three; snow lies as it falls, and all winter
	# spring: the last of the snow lies in patches, and the melting keeps the ground and the eaves wet
	var spring := Sky3.season == "spring"
	if not spring: _spring = -1
	elif _spring < 0: _spring = Sky3.day
	var wet := maxf(minf(1.0, p.rain * 1.5), 0.42 if spring else 0.0)
	var lie := maxf(Waters.it.snow, maxf(0.86 if Sky3.season == "winter" else 0.12 * clampf(1.0 - (Sky3.day - _spring) / 3.0, 0.0, 1.0) if spring else 0.0, 1.0 if p.snow > 0.05 else 0.0))
	N.wet = wet if jump else move_toward(N.wet, wet, dt / (40.0 if wet > N.wet else 150.0))
	N.lie = lie if jump else move_toward(N.lie, lie, dt / (60.0 if lie > N.lie else 200.0))
	for k in ["rain", "snow", "mist", "wind", "cov", "sea", "dim"]: N[k] = p[k]
	for k in look: look[k] = 0.0
	var sum := 0.0
	for k: String in _lw:
		if _lw[k] > 0.0:
			sum += _lw[k]
			for q in look: look[q] += LOOK[k][q] * _lw[k]
	if sum > 0.0:
		for q in look: look[q] /= sum
	if g > 0.0:
		for q in look: look[q] = lerpf(look[q], LOOK.storm[q], g) if sum > 0.0 else float(LOOK.storm[q])
	var slate := Clouds.hue(t, 7)
	var warm := Vector3.ONE.lerp(Vector3(1.05, 1.0, 0.92), look.warm)
	if p.dim > 0.0:
		var d: float = p.dim
		var m: float = ss.call(0.0, 0.55, d) * (ss.call(-3.0, 2.5, F1) * (1.0 - ss.call(-2.5, 2.5, F2)) if F1 > -6.6 and g <= 0.0 else 1.0)
		var grey: Vector3 = slate * warm * (look.gap if look.gap > 0.0 else 1.7)
		L.top = L.top.lerp(slate * warm * ((look.ca + look.cb if look.ca > 0.0 else 2.4) * 0.42), m * 0.92)
		for k in ["hor", "be"]: L[k] = L[k].lerp(grey, m * 0.90)
		# under dark clouds the air is darker than the gap at the sky's foot, or far mountains stand white before them
		L.fog = L.fog.lerp(grey * lerpf(1.0, 0.45, p.dark / 0.55), m * 0.90)
		L.gl = L.gl.lerp(grey, d * 0.8)
		L.cl = L.cl.lerp(grey, d * 0.55)
		L.gk *= 1.0 - m * 0.88
		L.s = L.s.lerp(Vector3(0.86, 0.93, 1.0) * maxf(L.s.x, L.s.z), d * 0.7)
		L.si *= 1.0 - d * 0.90
		L.hi *= 1.0 + d * (0.20 - p.dark * 0.42)
		L.u = L.u.lerp(Vector3(0.68, 0.72, 0.78) * (1.0 - 0.6 * L.n), d * 0.55 * (1.0 - L.n))
		L.ry *= 1.0 - d
		L.bo *= 1.0 - d
		L.wh *= 1.0 - d * 0.55
	L.f *= p.f
	if p.mist > 0.0: L.fog = L.fog.lerp(L.hor.lerp(L.gl, 0.25 * L.gk), p.mist * 0.6)
	var F := _lightning(dt, p.flash)
	L.hi *= 1.0 + F * 0.9
	if F > 0.3:   # it throws hard shadows for as long as it stands
		L.d = Vector3(_fl.x, 0.42, _fl.z).normalized()
		L.s = Vector3(0.78, 0.88, 1.0)
		L.si = maxf(L.si, F * 1.5)
	N.F = F
	N.flash = Vector4(_fl.get("x", 0.0), _fl.get("z", 1.0), F, 0.0)
	var W: float = p.wind * (1.0 + 0.18 * sin(Sky3.time * 0.31) + 0.10 * sin(Sky3.time * 0.83))
	N.blow = Vector2(0.80, 0.35) * W * Waters.it.wind
	_drift -= Vector2(0.92, 0.40) * (2.2 + 2.6 * p.wind) * dt
	N.drift = _drift
	var s: Vector3 = N.sunP
	var m: Vector3 = N.moonP
	var K0 := 0.0 if Sky3.under else 1.0
	N.wx = Vector4(N.wet * K0, N.lie * K0, 0.46 * ss.call(0.14, 0.40, p.cov) * (1.0 - p.dim) * (1.0 - L.n) * ss.call(0.02, 0.16, s.y) * K0, p.rain * K0)
	N.mistY = maxf(0.3, _eye_y() - 0.6) if jump else lerpf(N.mistY, maxf(0.3, _eye_y() - 0.6), minf(1.0, dt * 0.25))
	N.mist_ = Vector2(p.mist * K0, N.mistY)
	_paint(dt, L, p, s, m, jump, slate, warm)
	var q := 1.0 / (maxf(0.0, s.y) + 0.16)
	N.hid = Clouds.closed_at((s.x * Clouds.WD.x + s.z * Clouds.WD.y) * q, (-s.x * Clouds.WD.y + s.z * Clouds.WD.x) * q)
	# the way of light on the water lasts until the last of the sun is under; no sun, no glitter
	N.glint = ss.call(-0.052, -0.020, s.y) * (1.0 - N.hid) * (1.0 - ss.call(0.05, 0.5, p.dim)) if s.y > -0.055 else ss.call(0.06, 0.14, -s.y) * ss.call(0.0, 0.10, m.y) * (0.30 + 0.70 * N.moon) * (1.0 - p.dim)
	if it:
		it._follow(dt)
		it._hear(dt)
	N.seaK = Vector2(0.44 * p.dim + 0.15 * p.dark, 0.20 * p.dim + 0.26 * p.dark)

static func _eye_y() -> float: return Main.it.hero.p.y if Main.it and Main.it.hero else 1.0

## What the clouds are given each frame. Of an evening the low clouds lose the sun first, those in the east before those in the west, and the long strokes high up burn last; at dawn the other way about.
static func _paint(dt: float, L: Dictionary, p: Dictionary, s: Vector3, m: Vector3, jump: bool, slate: Vector3, warm: Vector3) -> void:
	var ss := Sky3.ss
	var t := Sky3.hour
	var e := 1.0 if t > 12.6 else -1.0
	var nt: float = L.n
	for k in [["uLs", 1, 0.10], ["uBs", 2, 0.10], ["uUs", 3, 0.10], ["uLf", 4, 0.32], ["uBf", 5, 0.32], ["uUf", 6, 0.32], ["uHs", 1, -0.45], ["uHf", 4, -0.35]]:
		var j: int = k[1]
		Clouds.give(k[0], Clouds.hue(t + e * k[2], j).lerp(slate * (1.9 if j == 1 or j == 4 else 1.4 if j == 2 or j == 5 else 0.95), maxf(p.dim * 0.55, _gale * 0.92)))
	Sky3.now.smoke = Clouds.hue(t + e * 0.6, 5).lerp(Clouds.hue(t + e * 0.6, 4), 0.5).lerp(L.cl, 0.25)
	var all := 0.0
	for k in _lw: all += _lw[k]
	var sh: float = _lw.shower / maxf(1e-3, all)
	Clouds.fr = Vector4(F1, F2, 2.6 + (1.0 - sh) * 12.0 if sh > 0.02 else 99.0, 1.0 if F1 > -6.6 else 0.0)
	if _gale > 0.0: Clouds.fr = Vector4(9, -9, 99, _gale) if F1 <= -6.6 else Vector4(lerpf(F1, 9.0, _gale), lerpf(F2, -9.0, _gale), Clouds.fr.z + 60.0 * _gale, 1.0)
	var w: Vector3 = slate * warm
	Clouds.give("uFr", Clouds.fr)
	Clouds.give("uCa", w * look.ca * (1.0 + 0.35 * nt))
	Clouds.give("uCb", w * look.cb * (1.0 + 0.35 * nt))
	Clouds.give("uGap", w * look.gap)
	Clouds.give("uCk", Vector4(look.roll, look.low, look.rain, look.slit * (ss.call(17.8, 19.4, t) * (1.0 - ss.call(21.1, 21.8, t)) + ss.call(4.6, 5.4, t) * (1.0 - ss.call(6.6, 7.8, t)))))
	Clouds.give("uSlit", Sky3.hex("#f0a070").lerp(Sky3.hex("#e0705c"), ss.call(20.4, 21.2, t)))
	Clouds.dr += dt * (2.2 + 2.6 * p.wind) / 260.0
	Clouds.give("uDr", Clouds.dr)
	var by_moon: float = ss.call(0.06, 0.20, -s.y)
	var d := s if by_moon <= 0.0 else s.lerp(m if m.y > 0.0 else Sky3.star_at(t), by_moon).normalized()
	Clouds.tick(dt, {"n": Sky3.day, "t": t, "wind": 2.2 + 2.6 * p.wind, "jump": jump, "sun": d, "rh": look.rh if look.rh > 0.0 else 1.0, "scud": look.scud * Clouds.fr.w, "night": nt})
	# the bow stands across from the sun, in the rain that goes away or comes, while the sun is out and not too high
	var ah := maxf(1e-4, Vector2(s.x, s.z).length())
	var far := func(r: float) -> float: return Clouds.closed_at((-s.x * Clouds.WD.x - s.z * Clouds.WD.y) / ah * r, (s.x * Clouds.WD.y - s.z * Clouds.WD.x) / ah * r)
	var k0 := 1.0 / (maxf(0.0, s.y) + 0.16)
	var hid := Clouds.closed_at((s.x * Clouds.WD.x + s.z * Clouds.WD.y) * k0, (-s.x * Clouds.WD.y + s.z * Clouds.WD.x) * k0)
	var want: float = maxf(far.call(3.0), far.call(4.6)) * minf(1.0, look.rain * 1.3) * (1.0 - look.warm) * (1.0 - hid) * ss.call(0.0, 0.06, s.y) * (1.0 - ss.call(0.52, 0.62, s.y))
	Sky3.now.bow = want if jump else lerpf(Sky3.now.bow, want, minf(1.0, dt * 0.25))

## A stroke of lightning down to a place, seen from wherever he stands; it lights the land for a third of a second. k: 1 the great one, less for one further off. Its sound is the caller's.
static func strike_at(x: float, z: float, k := 1.0) -> void:
	if not it or Sky3.under: return
	var at := Vector3(x, maxf(0.0, Land.height(x, z)), z)
	var e: Vector3 = Main.it.cam.global_position - at
	_fl = {"t": 0.0, "d": 99.0, "x": e.x / maxf(1.0, Vector2(e.x, e.z).length()) * -1.0, "z": e.z / maxf(1.0, Vector2(e.x, e.z).length()) * -1.0, "said": true, "k": k}
	it._bolt_down(at, atan2(e.x, e.z), 95.0, 5.0, 0.13 + 0.05 * k, 16.0)

## Two flashes, far off, and the thunder after them.
static func _lightning(dt: float, k: float) -> float:
	_bolt_at -= dt if k > 0.6 else 0.0
	if k > 0.6 and _bolt_at < 0.0:
		_bolt_at = 14.0 + randf() * 24.0
		var a := randf() * TAU
		_fl = {"t": 0.0, "a": a, "d": 1.4 + randf() * 3.6, "x": sin(a), "z": cos(a), "said": false}
		if randf() < 0.7 and it: it._strike(_fl)
	if _fl.is_empty(): return 0.0
	_fl.t += dt
	var t: float = _fl.t
	if it and it.bolt: it.bolt.visible = t < 0.09 or t > 0.13 and t < 0.24
	if not _fl.said and t > _fl.d:
		_fl.said = true
		if not Sky3.under: Snd.at("thunder", Main.it.hero.p + Vector3(_fl.x, 0.2, _fl.z) * 60.0, 1.5 / (0.8 + _fl.d * 0.18))
	if t > 6.0:
		_fl = {}
		return 0.0
	return (1.0 if t < 0.07 else 0.12 if t < 0.13 else 0.8 * (1.0 - (t - 0.13) / 0.23) if t < 0.36 else 0.0) * _fl.get("k", 1.0)

var bolt: MeshInstance3D

## A far bolt over the sea or the hills.
func _strike(f: Dictionary) -> void:
	_bolt_down(Vector3(Main.it.cam.position.x + f.x * 900.0, -5.0, Main.it.cam.position.z + f.z * 900.0), f.a, 435.0, 23.0, 1.9, 160.0)

## A jagged white ribbon with branches, from so high down to a place, turned toward the eye. jag: how far it leaps aside; w: half its width; lean: how far to the side it may begin.
func _bolt_down(at: Vector3, yaw: float, high: float, jag: float, w: float, lean: float) -> void:
	if bolt: bolt.queue_free()
	var p := PackedVector3Array()
	var ix := PackedInt32Array()
	_rib(p, ix, Vector2((randf() - 0.5) * lean, high), Vector2.ZERO, jag, w, true)
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = p
	a[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	bolt = MeshInstance3D.new()
	bolt.mesh = m
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/bolt.gdshader")
	mat.render_priority = -95
	bolt.material_override = mat
	bolt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bolt.position = at
	bolt.rotation.y = yaw
	bolt.visible = false
	add_child(bolt)

func _rib(p: PackedVector3Array, ix: PackedInt32Array, from: Vector2, to: Vector2, jag: float, w0: float, branches: bool) -> void:
	var b := p.size()
	var n := 17
	for i in n:
		var u := i / (n - 1.0)
		var at := from.lerp(to, u)
		if i > 0 and i < n - 1: at.x += (randf() - 0.5) * 2.0 * jag * (1.0 - 0.6 * u)
		var w := w0 * (1.0 - 0.65 * u)
		p.append(Vector3(at.x - w, at.y, 0))
		p.append(Vector3(at.x + w, at.y, 0))
		if i:
			var k := b + i * 2
			ix.append_array([k - 2, k - 1, k, k - 1, k + 1, k])
	if not branches: return
	var tall := from.y - to.y
	for i in range(3, n - 5):
		if randf() < 0.32:
			var at := (p[b + i * 2] + p[b + i * 2 + 1]) / 2.0
			_rib(p, ix, Vector2(at.x, at.y), Vector2(at.x + (randf() - 0.5) * tall * 0.6, at.y - tall * (0.21 + randf() * 0.25)), jag * 0.6, w0 * 0.45, false)

# ---- what falls. The shader finds where each drop is, in a box round the eye (shaders/fall.gdshaderinc)

class Drops:
	var mm: MultiMesh
	var mi: MeshInstance3D
	var many: MultiMeshInstance3D
	var mat: ShaderMaterial
	var n: int
	var box: Vector3
	var gone := Vector3.ZERO
	func show(k: float, a: float) -> void:
		many.visible = k > 0.01 and not Sky3.under
		if not many.visible: return
		mm.visible_instance_count = ceili(n * minf(1.0, k))
		mat.set_shader_parameter("uK", a)
	func run(v: Vector3) -> void:   # so far have they come
		if not many.visible: return
		gone = (gone + v).posmodv(box * 1000.0)
		mat.set_shader_parameter("uFall", gone)

var _falls := {}

func _fall(name_: String, n: int, defs: Array, box: Vector3, params := {}) -> void:
	var f := Drops.new()
	f.n = n
	f.box = box
	f.mat = Data.shader("fall", "unshaded, cull_disabled, shadows_disabled" + ("" if "LEAF" in defs else ", depth_draw_never"), defs + ["SEED %du" % (31 + _falls.size() * 7)])
	f.mat.render_priority = 9
	f.mat.set_shader_parameter("uBox", box)
	for k in params: f.mat.set_shader_parameter(k, params[k])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-1, -1, 0), Vector3(1, -1, 0), Vector3(1, 1, 0), Vector3(-1, 1, 0)])
	a[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	f.mm = MultiMesh.new()
	f.mm.transform_format = MultiMesh.TRANSFORM_3D
	f.mm.mesh = m
	f.mm.instance_count = n
	f.mm.custom_aabb = AABB(Vector3.ONE * -1e5, Vector3.ONE * 2e5)
	f.many = MultiMeshInstance3D.new()
	f.many.multimesh = f.mm
	f.many.material_override = f.mat
	f.many.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	f.many.visible = false
	add_child(f.many)
	_falls[name_] = f

func _falling() -> void:
	_falls = {}
	_fall("rain", 5200, ["RAIN"], Vector3(34, 22, 34), {"uL": Vector4(0.30, 0.0022, 2.6, 17)})
	_fall("sheet", 3200, ["RAIN", "VEIL"], Vector3(96, 40, 96), {"uL": Vector4(1.05, 0.0070, 15, 48)})
	_fall("crown", 1500, ["CROWN"], Vector3.ONE)
	_fall("drip", 900, ["DRIP"], Vector3.ONE)
	_fall("flakes", 9000, ["FLAKE"], Vector3(30, 18, 30), {"uS": 0.024})
	_fall("bank", 9000, ["FLAKE"], Vector3(90, 40, 90), {"uS": 0.060})
	_fall("leaves", 220, ["LEAF"], Vector3(44, 14, 44), {"uSw": Vector2(1.4, 1.4)})

func _follow(dt: float) -> void:
	var N := Sky3.now
	var w: Vector2 = N.blow
	var r: float = N.rain
	_falls.rain.show(r, 0.50 + 0.16 * r)
	_falls.sheet.show(r, 0.26 + 0.14 * r)
	_falls.crown.show(r, 0.50)
	_falls.drip.show(1.0 if N.wet > 0.15 and N.lie < 0.3 else 0.0, minf(1.0, N.wet * 0.45 + r * 0.6))
	var d := Vector3(-w.x * 2.4, 19.0, -w.y * 2.4).normalized()
	for k in ["rain", "sheet"]:
		if _falls[k].many.visible:
			_falls[k].mat.set_shader_parameter("uDir", d)
			_falls[k].run(Vector3(w.x * 2.4, -19.0, w.y * 2.4) * dt)
	var bl := maxf(0.0, N.wind - 1.2)
	_falls.flakes.show(N.snow, 0.95)
	_falls.bank.show(N.snow, 0.72)
	for k in ["flakes", "bank"]:
		if _falls[k].many.visible:
			_falls[k].mat.set_shader_parameter("uSw", Vector2(0.30, 0.30) * (1.0 - minf(0.8, bl)))
			_falls[k].mat.set_shader_parameter("uDir", Vector3(w.x, -0.4, w.y) * bl * 1.1)
			_falls[k].run(Vector3(w.x * (1.0 + bl * 4.2), -1.15 - bl * 1.3, w.y * (1.0 + bl * 4.2)) * dt)
	# a few leaves let go in any autumn wind, a great many in a hard one
	_falls.leaves.show(N.autumn * clampf(0.22 + (N.wind - 0.9) * 0.9, 0.0, 1.0), 1.0)
	_falls.leaves.run(Vector3(w.x * 2.6, -0.62, w.y * 2.6) * dt)

# ---- what is heard: the rain in three strengths laid over each other, on the water beside it, dulled under a roof; gusts in a hard wind

var _gust := 5.0
var _roof := 0.0
var _roof_t := 0.0

static func _bed(n: String, v: float, lp: float) -> void:
	if Snd.it and Snd.it.has_method("bed"): Snd.it.call("bed", n, v, lp)

func _hear(dt: float) -> void:
	if not Main.it or not Main.it.hero: return
	var p: Vector3 = Main.it.hero.p
	_roof_t -= dt
	if _roof_t < 0.0:
		_roof_t = 0.4
		_roof = 1.0 if _over(p) < 1e8 else 0.0
	var ss := Sky3.ss
	var r: float = 0.0 if Sky3.under else Sky3.now.rain
	var k := 1.0 - 0.45 * _roof
	var lp := 1100.0 if _roof > 0.5 else 12000.0
	var water := clampf(1.0 - Land.coast(p.x, p.z) / 14.0, 0.0, 1.0)
	_bed("rainL", ss.call(0.02, 0.35, r) * (1.0 - ss.call(0.55, 0.9, r)) * k, lp)
	_bed("rainM", ss.call(0.35, 0.72, r) * (1.0 - 0.6 * ss.call(0.8, 1.0, r)) * k, lp)
	_bed("rainH", ss.call(0.74, 1.0, r) * k, lp)
	_bed("rainW", r * water * 0.8 * k, lp)
	if not Sky3.under and Sky3.now.wind > 1.5:
		_gust -= dt
		if _gust < 0.0:
			_gust = 7.0 + randf() * 12.0
			Snd.say("gust", (0.5 + 0.5 * (Sky3.now.wind - 1.4)) * k, 0.95)

static func _over(p: Vector3) -> float:
	var y = Houses.roof_over(p.x, p.z, p.y)
	return minf(INF if y == null else float(y), Build.ceiling(p.x, p.z, p.y))

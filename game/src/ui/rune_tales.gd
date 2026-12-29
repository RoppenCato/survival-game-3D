class_name UiRuneTales
extends RefCounted
## What each rune does, drawn in ink on the vellum of the runes' board and moving: he himself in brown with his red hair, the others in slate. One small scene each, WIDE by HIGH units, round and round (LONG seconds).
## draw(c, id, at, t): at is the upper left corner, t a clock in seconds.

const WIDE := 440.0
const HIGH := 172.0
const LONG := 2.9
const G := 140.0                ## where the ground is, down from the top
const INK := Color("33231a")
const HIM := {"tunic": Color("9a7440"), "legs": Color("5f4a34"), "hair": Color("b04a24"), "skin": Color("e6bd95"), "tool": Color("cfc8b8")}
const FOE := {"tunic": Color("66727c"), "legs": Color("46474a"), "hair": Color("4a4038"), "skin": Color("d9b795"), "tool": Color("aeb0ae")}
const RED := Color("b03024")
const WIND := Color("f7efd9")
const ROCK := Color("9b978b")
const SEA := Color("7ba0a3")
const LEAF := Color("8a9a5b")

static var c: CanvasItem
static var o: Vector2
static var t: float

static func _k(a: float, b: float, u: float) -> float: return smoothstep(a, b, u)
static func _at(x: float, y: float) -> Vector2: return o + Vector2(x, y)

# ---------------------------------------------------------------- the pen

static func _line(l: PackedVector2Array, w: float, col: Color, ink := 2.2) -> void:
	if l.size() < 2: return
	if ink > 0.0: c.draw_polyline(l, Color(INK, col.a), w + ink, true)
	c.draw_polyline(l, col, w, true)
	for p in [l[0], l[-1]]: c.draw_circle(p, w * 0.5, col, true, -1.0, true)

static func _fill(l: PackedVector2Array, col: Color, ink := 1.7) -> void:
	c.draw_colored_polygon(l, col)
	var r := l.duplicate()
	r.append(l[0])
	c.draw_polyline(r, Color(INK, col.a), ink, true)

static func _two(a: Vector2, b: Vector2, long: float, bend: float) -> Vector2:
	var d := b - a
	var m := (a + b) / 2.0
	var h := sqrt(maxf(0.0, long * long - d.length_squared() / 4.0))
	return m + d.orthogonal().normalized() * h * bend

## A man. x, y: where he stands. In p: f which way (1 to the right), h how high his hip is, l how he leans, a how he is turned over, r and q his hands from the shoulder, p and s his feet, w which way his weapon
## points (0 ahead, PI/2 up), t what he holds, d a shield, k his size. Lengths x ahead, y up.
static func _man(x: float, y: float, who: Dictionary, p := {}) -> Dictionary:
	var k: float = p.get("k", 1.18)
	var f: float = p.get("f", 1.0)
	var a: float = p.get("a", 0.0)
	var fade: float = p.get("fade", 1.0)
	var h: float = p.get("h", 26.0)
	var P := func(q: Vector2) -> Vector2:
		var z := (q - Vector2(0, h)).rotated(a) + Vector2(0, h)
		return _at(x, y) + Vector2(z.x * f, -z.y) * k
	var col := func(n: String) -> Color:
		var q: Color = who[n]
		if p.has("shade"): q = q.lerp(Color("2c2c38"), p.shade)
		return Color(q, fade)
	var lean: float = p.get("l", 0.10)
	var hip := Vector2(0, h)
	var sh := hip + Vector2(sin(lean), cos(lean)) * 20.0
	var head := sh + Vector2(sin(lean * 1.2) * 9.0 + 1.0, 9.5)
	var hand: Vector2 = sh + p.get("r", Vector2(9, -13))
	var other: Vector2 = sh + p.get("q", Vector2(-3, -17))
	var fa: Vector2 = p.get("p", Vector2(7, 0))
	var fb: Vector2 = p.get("s", Vector2(-7, 0))
	var limb := func(from: Vector2, to: Vector2, long: float, bend: float, w: float, n: String) -> void:
		var d := to - from
		if d.length() > long * 1.98: to = from + d.normalized() * long * 1.98
		_line(PackedVector2Array([P.call(from), P.call(_two(from, to, long, bend)), P.call(to)]), w * k, col.call(n))
	if not p.get("d", false): limb.call(sh, other, 10.0, -1.0, 4.2, "tunic")
	limb.call(hip + Vector2(-2, 0), fb, 14.4, 1.0, 5.0, "legs")
	limb.call(hip + Vector2(2, 0), fa, 14.4, 1.0, 5.0, "legs")
	for q: Vector2 in [fb, fa]: _line(PackedVector2Array([P.call(q + Vector2(-1, 0.6)), P.call(q + Vector2(4.4, 0.6))]), 2.8 * k, col.call("legs"), 1.8)
	var side := Vector2(cos(lean), -sin(lean))
	_fill(PackedVector2Array([P.call(sh + side * 5.0), P.call(sh + side * -5.4), P.call(hip + Vector2(-5.2, 3)), P.call(hip + Vector2(-8.4, -7)), P.call(hip + Vector2(8.6, -6)), P.call(hip + Vector2(5.0, 3))]), col.call("tunic"))
	c.draw_line(P.call(hip + Vector2(-5.4, 2.4)), P.call(hip + Vector2(5.2, 2.4)), Color(INK, 0.8 * fade), 1.6 * k, true)
	# the head: hair behind, a beard before
	c.draw_circle(P.call(head), 6.6 * k, Color(INK, fade), true, -1.0, true)
	c.draw_circle(P.call(head), 5.5 * k, col.call("skin"), true, -1.0, true)
	var hair := PackedVector2Array()
	for i in 13: hair.append(P.call(head + Vector2.from_angle(lerpf(0.7, 4.25, i / 12.0)) * 5.9))
	hair.append(P.call(head + Vector2(-4.0, -9.0)))
	hair.append(P.call(head + Vector2(-1.0, -1.0)))
	c.draw_colored_polygon(hair, col.call("hair"))
	var beard := PackedVector2Array([P.call(head + Vector2(5.4, -1.4)), P.call(head + Vector2(3.6, -8.6)), P.call(head + Vector2(-0.5, -4.6)), P.call(head + Vector2(1.6, -1.8))])
	c.draw_colored_polygon(beard, col.call("hair"))
	if p.get("d", false):
		limb.call(sh, other, 10.0, -1.0, 4.2, "tunic")
		_shield(P.call(other), 11.5 * k * p.get("ds", 1.0), fade, who == HIM, p.get("dw", 0.55))
	# the hand that strikes, and what is in it
	var w: float = p.get("w", 1.0)
	var u := Vector2(cos(w), sin(w))
	var along := func(n: float, s := 0.0) -> Vector2: return P.call(hand + u * n + Vector2(-u.y, u.x) * s)
	match p.get("t", "axe"):
		"axe":
			_line(PackedVector2Array([along.call(-6.0), along.call(19.0)]), 2.2 * k, Color("7d5a34"), 1.8)
			_fill(PackedVector2Array([along.call(19.0, 1.0), along.call(13.5, 1.0), along.call(11.0, -8.0), along.call(16.5, -9.6), along.call(21.5, -7.6)]), col.call("tool"), 1.5)
		"spear":
			_line(PackedVector2Array([along.call(-16.0), along.call(25.0)]), 2.0 * k, Color("7d5a34"), 1.8)
			_fill(PackedVector2Array([along.call(24.0, 2.6), along.call(34.0), along.call(24.0, -2.6)]), col.call("tool"), 1.4)
		"bow":
			var bow := PackedVector2Array()
			for i in 11: bow.append(along.call(-6.5 * pow(absf(i - 5.0) / 5.0, 2.0) + 3.0, (i - 5.0) * 4.6))
			var pull: float = p.get("pull", 0.0)
			c.draw_polyline(PackedVector2Array([bow[0], along.call(-3.5 - 14.0 * pull), bow[-1]]), Color(INK, 0.8 * fade), 1.1, true)
			_line(bow, 2.2 * k, Color("8a5a30"), 1.8)
			if pull > 0.05: _arrow(along.call(-3.5 - 14.0 * pull), (along.call(9.0) - along.call(0.0)).angle())
	limb.call(sh, hand, 10.0, -1.0, 4.4, "tunic")
	c.draw_circle(P.call(hand), 2.7 * k, col.call("skin"), true, -1.0, true)
	return {"hand": P.call(hand), "other": P.call(other), "tip": along.call(19.0), "chest": P.call(sh + Vector2(0, -8)), "top": P.call(head + Vector2(0, 14))}

static func _shield(at: Vector2, r: float, fade := 1.0, his := true, flat := 0.55, turn := 0.0) -> void:
	var l := PackedVector2Array()
	for i in 26: l.append(at + Vector2(cos(i / 25.0 * TAU) * r * flat, sin(i / 25.0 * TAU) * r).rotated(turn))
	_fill(l, Color("a77b45" if his else "8b8f8c", fade), 2.0)
	for x: float in [-0.5, 0.0, 0.5]: c.draw_line(at + Vector2(x * r * flat, -r * sqrt(1.0 - x * x) * 0.94).rotated(turn), at + Vector2(x * r * flat, r * sqrt(1.0 - x * x) * 0.94).rotated(turn), Color(INK, 0.45 * fade), 1.0, true)
	c.draw_circle(at, r * 0.26, Color(INK, fade), true, -1.0, true)
	c.draw_circle(at, r * 0.17, Color("cfc8b8", fade), true, -1.0, true)

static func _ground(from := 0.0, to := WIDE, y := G) -> void:
	var l := PackedVector2Array()
	var n := int((to - from) / 11.0)
	for i in n + 1:
		var x := from + (to - from) * i / n
		l.append(_at(x, y + 1.3 * sin(x * 0.081) + 0.9 * sin(x * 0.21 + 1.0)))
	c.draw_polyline(l, Color(INK, 0.75), 1.8, true)
	for x: float in [31.0, 77.0, 163.0, 214.0, 268.0, 347.0, 402.0]:
		if x < from + 6.0 or x > to - 6.0: continue
		for q: float in [-3.0, 0.0, 3.4]: c.draw_line(_at(x + q, y), _at(x + q * 1.9, y - 6.5 + absf(q) * 0.6), Color("6d7a3e", 0.8), 1.3, true)

static func _rock(x: float, h: float, up: float, lean := 0.2) -> void:
	if up <= 0.01: return
	var l := PackedVector2Array()
	for q: Vector2 in [Vector2(-0.36, 0), Vector2(-0.30, 0.55), Vector2(-0.10, 1.0), Vector2(0.13, 0.86), Vector2(0.33, 0.4), Vector2(0.38, 0)]: l.append(_at(x + (q.x + q.y * lean) * h, G - q.y * h * up))
	_fill(l, ROCK)
	c.draw_line(l[2], _at(x + 0.05 * h, G), Color(INK, 0.4), 1.2, true)

static func _arc(at: Vector2, r: float, a0: float, a1: float, w := 7.0, k := 1.0, flat := 1.0) -> void:
	if absf(a1 - a0) < 0.05 or k <= 0.0: return
	var out := PackedVector2Array()
	var in_ := PackedVector2Array()
	for i in 21:
		var u := i / 20.0
		var a := lerpf(a0, a1, u)
		var v := Vector2(cos(a), sin(a) * flat)
		out.append(at + v * r)
		in_.append(at + v * (r - w * pow(sin(u * PI), 0.7)))
	in_.reverse()
	out.append_array(in_)
	c.draw_colored_polygon(out, Color(WIND, 0.95 * k))
	c.draw_polyline(out, Color(INK, 0.75 * k), 1.4, true)

static func _arrow(at: Vector2, a: float, fade := 1.0, long := 24.0) -> void:
	var u := Vector2.from_angle(a)
	var s := u.orthogonal()
	c.draw_line(at, at + u * long, Color(INK, fade), 2.2, true)
	c.draw_colored_polygon(PackedVector2Array([at + u * (long + 6.0), at + u * long + s * 3.0, at + u * long - s * 3.0]), Color(INK, fade))
	for i in 3: c.draw_line(at + u * (i * 2.4), at + u * (i * 2.4 - 3.4) + s * 3.4, Color(RED, fade), 1.4, true)
	for i in 3: c.draw_line(at + u * (i * 2.4), at + u * (i * 2.4 - 3.4) - s * 3.4, Color(RED, fade), 1.4, true)

static func _rope(a: Vector2, b: Vector2, sag := 0.0) -> void:
	var l := PackedVector2Array()
	for i in 15: l.append(a.lerp(b, i / 14.0) + Vector2(0, sag * sin(i / 14.0 * PI)))
	_line(l, 1.7, Color("c9a86c"), 1.8)

static func _hit(at: Vector2, k: float) -> void:
	if k <= 0.0 or k >= 1.0: return
	for i in 8:
		var u := Vector2.from_angle(i / 8.0 * TAU + 0.3)
		c.draw_line(at + u * lerpf(4.0, 12.0, k), at + u * lerpf(10.0, 20.0, k) * (1.0 if i % 2 else 0.75), Color(RED, 1.0 - k), 2.4, true)

static func _puff(x: float, y: float, k: float, s := 1.0) -> void:
	if k <= 0.0 or k >= 1.0: return
	for i in 4:
		var r := (3.0 + 6.0 * k + i % 2 * 2.0) * s
		var q := _at(x + (i - 1.5) * 9.0 * (0.4 + k) * s, y - 3.0 - 7.0 * k * (1 + i % 2))
		c.draw_circle(q, r, Color("cdb78e", 0.75 * (1.0 - k)), true, -1.0, true)
		c.draw_arc(q, r, 2.6, 5.6, 10, Color(INK, 0.55 * (1.0 - k)), 1.3, true)

static func _tree(x: float, h := 92.0) -> void:
	_line(PackedVector2Array([_at(x, G), _at(x - 1.0, G - h * 0.55), _at(x + 1.0, G - h * 0.9)]), 6.0, Color("8a6a45"))
	for i in 3:
		var y := G - h * (0.42 + i * 0.2)
		var w := 24.0 - i * 6.0
		_fill(PackedVector2Array([_at(x - w, y), _at(x + 0.5, y - h * 0.32), _at(x + w, y), _at(x + w * 0.4, y - 3.0), _at(x, y + 2.0), _at(x - w * 0.5, y - 3.0)]), LEAF)

static func _bolt(x: float, y: float, seed_ := 0.0) -> void:
	var l := PackedVector2Array()
	for i in 9: l.append(_at(x + sin(i * 2.4 + seed_) * 11.0 * (1.0 - i / 8.0) + (8 - i) * 2.2, lerpf(-2.0, y, i / 8.0)))
	c.draw_polyline(l, Color(INK, 0.8), 7.0, true)
	c.draw_polyline(l, Color("fffdf2"), 4.0, true)
	c.draw_line(l[4], l[4] + Vector2(-22, 20), Color(INK, 0.6), 2.6, true)

static func _mark(m: String, at: Vector2, k := 1.0) -> void:
	if k > 0.0: RuneMarks.sign_of(c, m, at, 0.95 * minf(1.0, k), minf(1.0, k), t)

static func _drops(at: Vector2, k: float, n := 5) -> void:
	for i in n:
		var u := fposmod(k * 1.6 + i / float(n), 1.0)
		c.draw_circle(at + Vector2((i - n / 2.0) * 3.0 * (0.5 + u), u * u * 26.0), 2.3 * (1.0 - 0.5 * u), RED, true, -1.0, true)

## A beast on four legs: kind deer, boar or wolf. run: how far on in its stride; f which way.
static func _beast(x: float, y: float, kind: String, f := 1.0, run := -1.0, fade := 1.0, flat: Variant = null) -> void:
	var s: Dictionary = {"deer": {"c": Color("a9743f"), "h": 26.0, "l": 17.0, "b": 8.0}, "wolf": {"c": Color("777a7d"), "h": 18.0, "l": 16.0, "b": 7.5}, "boar": {"c": Color("6a4f3b"), "h": 13.0, "l": 15.0, "b": 9.5}}[kind]
	var col: Color = flat if flat is Color else s.c
	col.a *= fade
	var P := func(px: float, py: float) -> Vector2: return _at(x + px * f, y - py)
	for i in 4:
		var a := sin(run * TAU * 2.0 + [0.0, 2.6, 3.4, 0.7][i]) * 9.0 if run >= 0.0 else 0.0
		var px: float = [s.l - 3.0, s.l - 6.5, -s.l + 6.0, -s.l + 2.5][i]
		_line(PackedVector2Array([P.call(px, s.h), P.call(px + a * 0.4 + 1.0, s.h * 0.45), P.call(px + a, 0.0 if run < 0.0 else maxf(0.0, cos(run * TAU * 2.0 + i) * 4.0))]), 2.8, col.darkened(0.12), 1.7)
	var body := PackedVector2Array()
	for i in 18:
		var a := i / 18.0 * TAU
		body.append(P.call(cos(a) * s.l, s.h + s.b * 0.55 + sin(a) * s.b * (1.0 + 0.16 * cos(a))))
	_fill(body, col)
	match kind:
		"deer":
			_fill(PackedVector2Array([P.call(11, 33), P.call(19, 49), P.call(28, 45), P.call(29, 42), P.call(22, 41), P.call(18, 29)]), col)
			for q: Array in [[[19, 49], [15, 60], [18, 68]], [[16.4, 57], [11, 62]], [[21, 49], [22, 61], [27, 68]], [[22, 59], [27, 61]]]: c.draw_polyline(PackedVector2Array(q.map(func(z: Array) -> Vector2: return P.call(z[0], z[1]))), Color(INK, col.a), 1.9, true)
		"wolf":
			_fill(PackedVector2Array([P.call(11, 26), P.call(15, 33), P.call(17, 37), P.call(20, 33), P.call(29, 28), P.call(28, 25), P.call(20, 24), P.call(14, 17)]), col)
			_fill(PackedVector2Array([P.call(-14, 26), P.call(-27, 21), P.call(-30, 13), P.call(-22, 16), P.call(-14, 20)]), col)
		"boar":
			_fill(PackedVector2Array([P.call(9, 26), P.call(15, 30), P.call(17, 25), P.call(28, 15), P.call(27, 11), P.call(14, 9)]), col)
			c.draw_line(P.call(23, 13), P.call(26, 18), Color("f3ead2", col.a), 2.2, true)

# ---------------------------------------------------------------- how he moves, u from 0 to 1

static func _swing(u: float, hit := 0.5) -> Dictionary:
	var w := _k(0.08, hit - 0.10, u) * (1.0 - _k(hit - 0.05, hit + 0.03, u))
	var s := _k(hit - 0.05, hit + 0.03, u) * (1.0 - _k(0.80, 0.98, u))
	return {"r": Vector2(9, -13).lerp(Vector2(-9, 9), w).lerp(Vector2(17, -9), s), "w": lerpf(lerpf(1.0, 2.5, w), -0.55, s), "l": lerpf(lerpf(0.10, -0.14, w), 0.42, s), "h": 26.0 - 3.0 * s, "p": Vector2(7 + 7 * s, 0), "s": Vector2(-8 - 3 * s, 0)}

static func _runs(p: float) -> Dictionary:
	var a := p * TAU
	return {"l": 0.30, "h": 25.0 + 1.6 * absf(sin(a)), "p": Vector2(sin(a) * 14.0, maxf(0.0, cos(a)) * 9.0), "s": Vector2(-sin(a) * 14.0, maxf(0.0, -cos(a)) * 9.0), "r": Vector2(6.0 - sin(a) * 9.0, -11.0), "q": Vector2(4.0 + sin(a) * 9.0, -11.0), "w": 0.9}

static func _aims(u: float, at := 0.34) -> Dictionary:
	return {"t": "bow", "r": Vector2(17, -1), "w": 0.0, "q": Vector2(lerpf(12, -1, _k(0.04, at - 0.06, u) * (1.0 - _k(at, at + 0.02, u))), -1), "l": 0.0, "p": Vector2(9, 0), "s": Vector2(-9, 0), "pull": _k(0.04, at - 0.06, u) * (1.0 - step_(at, u))}

static func step_(a: float, u: float) -> float: return 1.0 if u >= a else 0.0

## One who is struck at `when` and falls back; how far on.
static func _falls(u: float, when: float, far := 26.0) -> Dictionary:
	var k := _k(when, when + 0.20, u)
	return {"a": k * 1.45, "h": lerpf(26.0, 7.0, k), "x": far * k, "t": "", "l": -0.1 * k}

static func _reels(u: float, when: float) -> float: return _k(when, when + 0.05, u) * (1.0 - _k(when + 0.12, when + 0.34, u))

# ---------------------------------------------------------------- one scene for each

static func draw(on: CanvasItem, id: String, at: Vector2, clock: float) -> void:
	c = on
	o = at
	t = clock
	var u := fposmod(clock / LONG, 1.0)
	match id:
		"stoneBiter":
			_ground()
			_man(90, G, HIM, _swing(u, 0.34))
			for i in 6: _rock(138 + i * 34, 24.0 + (i % 3) * 6.0, _k(0.34 + i * 0.035, 0.37 + i * 0.035, u) * (1.0 - _k(0.80, 0.95, u)), 0.25)
			var up := sin(_k(0.46, 0.76, u) * PI)
			_man(292, G - 52.0 * up, FOE, {"f": -1.0, "a": 0.9 * _k(0.46, 0.62, u) * (1.0 - _k(0.8, 0.95, u))})
			_hit(_at(290, G - 30), (u - 0.45) / 0.14)
			_puff(120, G, (u - 0.33) / 0.3)
		"whirl":
			_ground()
			var a := _k(0.24, 0.60, u) * TAU
			for x: float in [-1.0, 1.0]:
				var s := _k(0.36, 0.58, u) * (1.0 - _k(0.84, 0.98, u))
				_man(212 + x * (52 + 66 * s), G - 20.0 * sin(_k(0.36, 0.58, u) * PI), FOE, {"f": -x, "a": 0.7 * s})
			_arc(_at(212, G - 40), 78, a - 2.6 * _k(0.24, 0.4, u) * (1.0 - _k(0.6, 0.72, u)), a, 13, 1.0 - _k(0.62, 0.74, u), 0.30)
			_man(212, G, HIM, {"f": 1.0 if cos(a) >= 0.0 else -1.0, "r": Vector2(lerpf(9, 19, _k(0.18, 0.28, u) * (1.0 - _k(0.66, 0.8, u))), -6), "w": 0.05, "p": Vector2(9, 0), "s": Vector2(-9, 0), "h": 24})
		"reaper":
			_ground()
			_man(70, G, HIM, _swing(u, 0.32))
			var far := _k(0.33, 0.74, u)
			for x: float in [205.0, 312.0]:
				var when := 0.33 + 0.41 * (x - 100.0) / 330.0
				_man(x, G, FOE, {"f": -1.0, "a": 0.42 * _reels(u, when)})
				_hit(_at(x, G - 38), (u - when) / 0.12)
			_arc(_at(66 + far * 340, G - 38), 46, -1.15, 1.15, 15, step_(0.33, u) * (1.0 - _k(0.70, 0.80, u)))
		"thor":
			_ground()
			var lit := (u > 0.36 and u < 0.42) or (u > 0.45 and u < 0.50)
			if lit: _bolt(214, G - 58, floorf(u * 24.0))
			_man(140, G, HIM, _swing(u, 0.36))
			var f := _falls(u, 0.40)
			_man(214 + f.x, G, FOE, f.merged({"f": -1.0}))
			_man(318, G, FOE, {"f": -1.0, "a": 0.4 * _reels(u, 0.52)})
			if u > 0.50 and u < 0.57: _line(PackedVector2Array([_at(228, G - 44), _at(258, G - 56), _at(276, G - 40), _at(312, G - 48)]), 2.6, Color("fffdf2"), 3.0)
			_mark("burning", _at(318, G - 88), _k(0.55, 0.60, u) * (1.0 - _k(0.92, 0.99, u)))
		"hawk":
			_ground()
			var x := lerpf(80, 282, _k(0.16, 0.58, u))
			var y := 88.0 * sin(clampf((u - 0.16) / 0.42, 0, 1) * PI) * step_(0.16, u)
			var p := {"r": Vector2(-7, 12), "w": 2.3, "p": Vector2(9, 9), "s": Vector2(-8, 3), "l": 0.3} if y > 2.0 else _swing(clampf(0.5 + (u - 0.58), 0.0, 1.0) if u > 0.5 else 0.0)
			_man(x, G - y, HIM, p)
			_man(312, G, FOE, _falls(u, 0.57, 42).merged({"f": -1.0}))
			_puff(306, G, (u - 0.57) / 0.3, 1.5)
			_hit(_at(312, G - 40), (u - 0.56) / 0.16)
		"ram":
			_ground()
			_tree(392, 100)
			var x := lerpf(70, 316, _k(0.18, 0.55, u))
			var got := x > 150.0
			_man(maxf(196, x + 40), G, FOE, {"f": -1.0, "a": (0.30 if got and u < 0.56 else 0.0) + 0.9 * _k(0.56, 0.7, u), "l": 0.3 if got else 0.0, "h": 26.0 - 12.0 * _k(0.56, 0.7, u)})
			var p := _runs(u * 5.0) if u > 0.18 and u < 0.55 else {}
			_man(x, G, HIM, p.merged({"d": true, "q": Vector2(15, -8), "dw": 0.4, "l": 0.42 if u > 0.15 and u < 0.6 else 0.15}, true))
			for i in 3: if u > 0.22 and u < 0.55: c.draw_line(_at(x - 30 - i * 5, G - 18 - i * 17), _at(x - 62 - i * 9, G - 18 - i * 17), Color(INK, 0.4), 1.8, true)
			_hit(_at(372, G - 44), (u - 0.55) / 0.16)
		"hook":
			_ground()
			var out := _k(0.20, 0.34, u)
			var back := _k(0.38, 0.60, u)
			var x := lerpf(340, 146, back)
			var m := _man(94, G, HIM, {"d": false, "q": Vector2(lerpf(16, -6, back), -2), "l": lerpf(0.2, -0.24, back), "p": Vector2(11, 0), "s": Vector2(-9, 0)})
			var f := _man(x, G, FOE, {"f": -1.0, "l": 0.5 * back * (1.0 - _k(0.7, 0.8, u)), "d": u < 0.36, "q": Vector2(12, -6), "s": Vector2(-8, 0) if back == 0.0 else Vector2(-16, 3)})
			if u >= 0.36: _shield(_at(330 + 40.0 * _k(0.36, 0.6, u), G - 12 - 60.0 * sin(_k(0.36, 0.62, u) * PI)), 13.5, 1.0, false, 0.8, u * 14.0)
			if u > 0.20 and u < 0.68: _rope(m.other, (m.other as Vector2).lerp(f.chest, out), 6.0 * (1.0 - out))
		"cast":
			_ground()
			var A := _at(120, G - 44)
			var B := _at(286, G - 42)
			var C := _at(378, G - 48)
			var at_ := A
			if u < 0.40: at_ = A.lerp(B, _k(0.24, 0.40, u))
			elif u < 0.52: at_ = B.lerp(C, _k(0.40, 0.52, u))
			else: at_ = C.lerp(A, _k(0.54, 0.76, u)) + Vector2(0, -52.0 * sin(_k(0.54, 0.76, u) * PI))
			var home := u < 0.24 or u > 0.76
			_man(98, G, HIM, {"d": home, "q": Vector2(13, -9) if home else Vector2(17, 1), "l": 0.05 if home else 0.24})
			_man(292, G, FOE, {"f": -1.0, "a": 0.45 * _reels(u, 0.40)})
			_man(384, G, FOE, {"f": -1.0, "a": 0.45 * _reels(u, 0.52)})
			if not home:
				_shield(at_, 13.0, 1.0, true, 0.45 + 0.4 * absf(sin(u * 40.0)), u * 30.0)
			_hit(B, (u - 0.40) / 0.12)
			_hit(C, (u - 0.52) / 0.12)
		"cry":
			_ground()
			var k := _k(0.26, 0.36, u) * (1.0 - _k(0.66, 0.78, u))
			var m := _man(140, G, HIM, {"r": Vector2(9, -13).lerp(Vector2(-13, 8), k), "w": lerpf(1.0, 2.0, k), "q": Vector2(-3, -17).lerp(Vector2(14, 4), k), "l": 0.10 - 0.2 * k, "p": Vector2(10, 0), "s": Vector2(-10, 0)})
			for i in 3:
				var q := fposmod((u - 0.30) * 3.2 - i / 3.0, 1.0)
				if u > 0.32 and u < 0.72: _arc((m.top as Vector2) + Vector2(4, 16), 26 + q * 150, -0.62, 0.50, 5, 1.0 - q)
			for i in 2:
				var run := _k(0.42, 0.95, u)
				var x := 282.0 + i * 66.0 + run * 70.0
				_man(x, G, FOE, (_runs(u * 4.0 + i * 0.4) if u > 0.42 else {"p": Vector2(7, 0)}).merged({"f": 1.0 if u > 0.42 else -1.0, "fade": 1.0 - _k(0.86, 0.96, u)}))
				_mark("afraid", _at(x, G - 88), _k(0.40, 0.46, u) * (1.0 - _k(0.86, 0.95, u)))
		"hare":
			_ground(0, 176)
			_ground(262, WIDE)
			_fill(PackedVector2Array([_at(176, G), _at(182, HIGH - 4), _at(256, HIGH - 4), _at(262, G)]), Color("b9a67e"))
			var x := lerpf(58, 372, _k(0.10, 0.80, u))
			var y := 66.0 * sin(clampf((x - 130.0) / 180.0, 0, 1) * PI)
			_man(x, G - y, HIM, _runs(u * 5.0) if y < 1.0 else {"l": 0.35, "p": Vector2(14, 11), "s": Vector2(-14, 5), "r": Vector2(4, 4), "q": Vector2(12, 4), "w": 1.6})
			_puff(130, G, (u - 0.28) / 0.25)
		"goat":
			_ground(0, 236)
			_fill(PackedVector2Array([_at(236, G + 2), _at(250, 96), _at(246, 70), _at(268, 44), _at(WIDE - 6, 44), _at(WIDE - 6, G + 2)]), Color("b1aa98"))
			for q: Array in [[262, 60, 280, 104], [300, 52, 312, 92], [350, 60, 344, 120], [398, 56, 410, 100]]: c.draw_line(_at(q[0], q[1]), _at(q[2], q[3]), Color(INK, 0.35), 1.4, true)
			var a := _k(0.08, 0.34, u)
			var b := _k(0.34, 0.62, u)
			var d := _k(0.62, 0.88, u)
			var x := lerpf(70, 214, a) + 24.0 * b + 90.0 * d
			var y := (G - 44.0) * b
			_man(x, G - y, HIM, _runs(u * 6.0).merged({"a": 1.15 * b * (1.0 - _k(0.60, 0.66, u))}, true))
			_puff(222, G - y, fposmod(u * 7.0, 1.0) if b > 0.0 and b < 1.0 else 0.0, 0.7)
		"seal":
			_ground(210, WIDE)
			for i in 3: _line(_wave(4 + i * 12, 206 - i * 10, G + 4 + i * 9), 0.1, SEA, 2.0)
			var a := _k(0.06, 0.42, u)
			var y := -8.0 + 62.0 * sin(clampf((u - 0.28) / 0.24, 0, 1) * PI)
			var x := lerpf(30, 238, a) if u < 0.5 else lerpf(238, 330, _k(0.5, 0.78, u))
			if u < 0.28: x = lerpf(30, 160, u / 0.28)
			else: x = lerpf(160, 262, (u - 0.28) / 0.24) if u < 0.52 else lerpf(262, 344, _k(0.52, 0.8, u))
			if u < 0.52: _man(x, G - y, HIM, {"a": -1.35 + 1.1 * clampf((u - 0.28) / 0.24, 0, 1), "r": Vector2(14, 14), "q": Vector2(10, 16), "p": Vector2(-3, 0), "s": Vector2(-7, 2), "t": ""})
			else: _man(x, G + 2, HIM, {"a": 0.75, "h": 9, "p": Vector2(17, 6), "s": Vector2(10, 4), "r": Vector2(-6, -12), "t": "", "q": Vector2(-9, -12)})
			_puff(150, G, (u - 0.26) / 0.2, 1.0)
			_man(350, G, FOE, {"f": -1.0, "a": -1.4 * _k(0.66, 0.80, u), "h": 26 - 18 * _k(0.66, 0.8, u), "t": "axe" if u < 0.66 else ""})
		"shadow":
			_ground()
			var gone := _k(0.18, 0.26, u) * (1.0 - _k(0.70, 0.73, u))
			var x := lerpf(70, 318, _k(0.24, 0.62, u))
			_man(268, G, FOE, _falls(u, 0.72, -30).merged({"f": -1.0, "a": -1.4 * _k(0.72, 0.9, u)}, true))
			if x < 268: _man(x, G, HIM, (_runs(u * 4.5) if x > 74 else {}).merged({"shade": 0.94 * gone, "fade": 1.0 - 0.55 * gone}))
			else: _man(x, G, HIM, _swing(clampf(u - 0.22, 0, 1)).merged({"f": -1.0, "shade": 0.94 * gone, "fade": 1.0 - 0.55 * gone}))
			_puff(74, G, (u - 0.18) / 0.25)
			_hit(_at(272, G - 40), (u - 0.71) / 0.14)
			if u > 0.34 and u < 0.68: UiLook.write(c, "?", _at(268, G - 84), 26, Color(INK, 0.85), UiLook.bold, 0.5)
		"raven":
			_ground(170, WIDE)
			_fill(PackedVector2Array([_at(0, 62), _at(76, 60), _at(84, 76), _at(78, 104), _at(92, G + 2), _at(0, G + 2)]), Color("b1aa98"))
			var fly := _k(0.18, 0.92, u)
			var x := lerpf(58, 372, fly)
			var y := lerpf(80, 0, pow(fly, 1.15)) + 26.0 * sin(clampf(fly * 2.2, 0, 1) * PI)
			if u > 0.18 and u < 0.90:
				var w := _k(0.24, 0.32, u)
				var m := _at(x - 3, G - y - 45)
				for s: float in [-1.0, 1.0]:
					var wing := PackedVector2Array([m, m + Vector2(-8.0 - 14 * s, -20.0 - 9 * s) * w, m + Vector2(-40.0, -34.0 - 9 * s) * w, m + Vector2(-34, -22.0 - 9 * s) * w, m + Vector2(-36, -12.0 - 5 * s) * w, m + Vector2(-26, -8.0) * w, m + Vector2(-22, 2) * w])
					if w > 0.05: _fill(wing, Color("2f3242"))
				_man(x, G - y, HIM, {"a": -0.9 * w, "p": Vector2(-1, 0), "s": Vector2(-7, 2), "r": Vector2(12, -6), "q": Vector2(8, 6), "t": ""})
			else: _man(x, G - (80 if u < 0.5 else 0), HIM)
		"north":
			_ground()
			_tree(214, 84)
			_tree(268, 66)
			var x := lerpf(52, 396, _k(0.06, 0.94, u))
			var bows := func(q: float) -> float: return 86.0 * _k(80, 210, q) - 30.0 * _k(290, 390, q)
			for j in 3:      # the band he runs on and what hangs from it
				var l := PackedVector2Array()
				for i in 23:
					var q := lerpf(minf(70.0, x), x + 26.0, i / 22.0)
					l.append(_at(q, G - bows.call(q) + [0.0, 6.0, 12.0][j] + 1.5 * sin(q * 0.07 + t * 3.0 + j)))
				if x > 74.0: c.draw_polyline(l, Color([Color("9fd8b4"), Color("6fbf93"), Color("a58bbd")][j], [0.95, 0.75, 0.5][j]), [7.0, 6.0, 5.0][j], true)
			_man(x, G - bows.call(x) - (4.0 if x > 80.0 else 0.0), HIM, _runs(u * 6.0))
		"pin":
			_ground()
			_tree(356, 96)
			_man(84, G, HIM, _aims(u))
			if u > 0.34 and u < 0.48: _arrow(_at(lerpf(116, 316, (u - 0.34) / 0.14), G - 52), 0.05)
			var k := _k(0.48, 0.54, u)
			_man(lerpf(312, 332, k), G, FOE, {"f": -1.0, "l": -0.12 * k, "r": Vector2(9, -13).lerp(Vector2(14 + 2.0 * sin(t * 14.0), 4 * cos(t * 11.0)), k), "w": 1.2 + 0.5 * k})
			if u > 0.48: _arrow(_at(312, G - 54), 0.12, 1.0, 34.0)
			_hit(_at(334, G - 48), (u - 0.48) / 0.14)
		"rain":
			_ground()
			_man(76, G, HIM, _aims(u).merged({"w": 0.35}, true))
			if u > 0.34 and u < 0.5:
				var k := (u - 0.34) / 0.16
				_arrow(_at(lerpf(104, 288, k), G - 60 - 40.0 * sin(k * PI) + 40 * k), lerpf(-0.6, 0.7, k))
			for i in 2: _man(280 + i * 62, G, FOE, {"f": -1.0, "a": 0.4 * _reels(u, 0.62 + i * 0.06), "l": -0.1})
			for i in 7:
				var when := 0.54 + i * 0.035
				var k := (u - when) / 0.10
				var x: float = 244.0 + [0, 38, 96, 14, 70, 122, 52][i]
				if k > 0.0: _arrow(_at(x - 6.0, lerpf(-40, G - 25, minf(1.0, k))), PI / 2.0 - 0.12, 1.0 - _k(0.93, 0.99, u))
		"homing":
			_ground()
			var k := _k(0.26, 0.46, u)
			var b := _k(0.50, 0.74, u)
			_man(80, G, HIM, {"t": "axe" if u < 0.26 or u > 0.74 else "", "r": Vector2(9, -13).lerp(Vector2(-8, 10), _k(0.06, 0.2, u)).lerp(Vector2(18, 0), _k(0.24, 0.28, u)), "w": 1.0 + 1.3 * _k(0.06, 0.2, u) * (1.0 - _k(0.24, 0.28, u))})
			_man(236, G, FOE, {"f": -1.0, "a": -0.4 * _reels(u, 0.62)})
			_man(350, G, FOE, {"f": -1.0, "a": 0.45 * _reels(u, 0.46)})
			var q := _at(lerpf(104, 346, k), G - 50 - 46.0 * sin(k * PI)) if b == 0.0 else _at(lerpf(346, 104, b), G - 48 + 5.0 * sin(b * PI))
			if u > 0.26 and u < 0.74:
				var w := u * 60.0 * (1.0 if b == 0.0 else -1.0)
				var v := Vector2.from_angle(w)
				_line(PackedVector2Array([q - v * 13, q + v * 12]), 2.6, Color("7d5a34"), 1.8)
				_fill(PackedVector2Array([q + v * 12, q + v * 6, q + v * 5 + v.orthogonal() * 10, q + v * 14 + v.orthogonal() * 9]), HIM.tool, 1.5)
			_hit(_at(348, G - 46), (u - 0.46) / 0.13)
			_hit(_at(236, G - 46), (u - 0.62) / 0.13)
		"fire":
			_ground()
			_man(76, G, HIM, _aims(u))
			if u > 0.34 and u < 0.48:
				var q := _at(lerpf(110, 280, (u - 0.34) / 0.14), G - 52)
				_arrow(q, 0.05)
				_mark("burning", q + Vector2(28, 0), 0.8)
			for i in 2: _man(284 + i * 58, G, FOE, {"f": -1.0, "a": 0.35 * _reels(u, 0.48)})
			for i in 7:
				var s := _k(0.48 + absf(i - 3) * 0.02, 0.54 + absf(i - 3) * 0.02, u) * (1.0 - _k(0.86, 0.98, u))
				if s > 0.05: RuneMarks.sign_of(c, "burning", _at(236 + i * 24, G - 10 * s - (8.0 if i == 3 else 0.0) * s), s * (2.0 if i == 3 else 1.15), minf(1.0, s * 1.4), t + i)
		"line":
			_ground(0, 276)
			_fill(PackedVector2Array([_at(276, G + 2), _at(284, 84), _at(278, 56), _at(WIDE - 6, 54), _at(WIDE - 6, G + 2)]), Color("b1aa98"))
			var k := _k(0.46, 0.68, u)
			var x := lerpf(70, 306, k)
			var y := (G - 55.0) * k + 14.0 * sin(k * PI)
			var m := _man(x, G - y, HIM, (_aims(u).merged({"w": 0.32, "r": Vector2(16, 5)}, true) if u < 0.46 else {"t": "bow", "r": Vector2(13, 12), "w": 0.9, "l": 0.4, "p": Vector2(-4, 4), "s": Vector2(-12, 7)} if k < 1.0 else {"t": "bow", "w": 0.2, "r": Vector2(14, -6)}))
			var to := _at(334, 48)
			var tip := (_at(100, G - 58)).lerp(to, _k(0.34, 0.44, u))
			if u > 0.34 and k < 0.98: _rope(m.hand, tip)
			if u > 0.34: _arrow(tip - Vector2(20, -8), -0.36)
		"bloodlust":
			_ground()
			_man(150, G, HIM, _swing(u, 0.30))
			_man(222, G, FOE, _falls(u, 0.31, 34).merged({"f": -1.0}))
			_hit(_at(222, G - 40), (u - 0.30) / 0.14)
			for i in 9:
				var k := _k(0.42 + i * 0.025, 0.66 + i * 0.025, u)
				if k > 0.0 and k < 1.0: c.draw_circle(_at(lerpf(246, 152, k), G - 14 - 26.0 * k - 34.0 * sin(k * PI) - (i % 3) * 5), 3.2, RED, true, -1.0, true)
			_bar(150, G - 92, lerpf(0.35, 0.72, _k(0.55, 0.90, u)))
		"running":
			_ground()
			var x := lerpf(20, 236, _k(0.0, 0.48, u))
			_man(x, G, HIM, _runs(u * 6.0) if u < 0.42 else _swing(clampf(u + 0.02, 0, 1)))
			for i in 3: if u < 0.46: c.draw_line(_at(x - 28 - i * 4, G - 20 - i * 16), _at(x - 62 - i * 8, G - 20 - i * 16), Color(INK, 0.4), 1.8, true)
			var f := _k(0.49, 0.66, u)
			_man(300 + 78 * f, G - 16.0 * sin(f * PI), FOE, {"f": -1.0, "a": 0.5 * f * (1.0 - _k(0.8, 0.95, u))})
			_hit(_at(300, G - 42), (u - 0.48) / 0.15)
		"height":
			_ground(176, WIDE)
			_fill(PackedVector2Array([_at(0, 74), _at(150, 72), _at(160, 88), _at(154, 112), _at(176, G + 2), _at(0, G + 2)]), Color("b1aa98"))
			var k := _k(0.24, 0.50, u)
			var x := lerpf(lerpf(60, 132, _k(0.05, 0.24, u)), 236, k)
			var y := lerpf(68, 0, k * k) + 22.0 * sin(k * PI)
			_man(x, G - y, HIM, {"r": Vector2(-7, 12), "w": 2.3, "p": Vector2(9, 8), "s": Vector2(-8, 3), "l": 0.3} if k > 0.0 and k < 1.0 else _swing(clampf(u, 0.5, 1.0)) if k >= 1.0 else _runs(u * 5.0))
			_man(272, G, FOE, _falls(u, 0.50, 30).merged({"f": -1.0}))
			_hit(_at(270, G - 44), (u - 0.49) / 0.16)
		"tooth":
			_ground()
			var n := int(u * 3.6)
			_man(178, G, HIM, _swing(fposmod(u * 3.6, 1.0) * 0.8 + 0.2) if n < 3 else {})
			_man(246, G, FOE, {"f": -1.0, "a": 0.30 * _reels(fposmod(u * 3.6, 1.0) if n < 3 else 1.0, 0.36)})
			for i in 3: if u > 0.11 + i * 0.278: c.draw_line(_at(296 + i * 11, G - 74), _at(292 + i * 11, G - 54), RED if i == 2 else INK, 3.4, true)
			if u > 0.68:
				_drops(_at(244, G - 40), u * 3.0)
				_mark("bleeding", _at(246, G - 88), _k(0.68, 0.74, u) * (1.0 - _k(0.94, 1.0, u)))
		"catFoot":
			_ground()
			_beast(330, G, "deer", 1.0)
			var x := 50.0 + 200.0 * u
			_man(x, G, HIM, {"l": 0.62, "h": 18.0 + 0.8 * sin(u * TAU * 4), "p": Vector2(9.0 + sin(u * TAU * 4) * 8, maxf(0.0, cos(u * TAU * 4)) * 5), "s": Vector2(-2.0 - sin(u * TAU * 4) * 8, maxf(0.0, -cos(u * TAU * 4)) * 5), "r": Vector2(8, -10), "w": 0.2})
			for i in 2: c.draw_arc(_at(x + 4, G - 4), 13 + i * 8, -PI * 0.94, -PI * 0.06, 16, Color(INK, 0.35 - 0.14 * i), 1.4, true)
		"landing":
			_ground(150, WIDE)
			_fill(PackedVector2Array([_at(0, 54), _at(112, 52), _at(122, 70), _at(116, 104), _at(142, G + 2), _at(0, G + 2)]), Color("b1aa98"))
			var k := _k(0.14, 0.44, u)
			_man(lerpf(82, 258, k), G - lerpf(88, 0, k * k) - 20.0 * sin(k * PI), HIM, {"p": Vector2(8, 8), "s": Vector2(-7, 5), "r": Vector2(10, 8), "q": Vector2(-10, 8), "w": 1.6} if k < 1.0 else {"h": lerpf(16, 26, _k(0.5, 0.7, u)), "p": Vector2(11, 0), "s": Vector2(-11, 0), "l": 0.3 * (1.0 - _k(0.5, 0.7, u))})
			for s: float in [-1.0, 1.0]:
				var f := _k(0.44, 0.60, u) * (1.0 - _k(0.9, 1.0, u))
				_man(258 + s * (50 + 52 * f), G - 18.0 * sin(_k(0.44, 0.60, u) * PI), FOE, {"f": -s, "a": 0.85 * f})
			_puff(258, G, (u - 0.44) / 0.32, 2.0)
		"hunterStride":
			_ground()
			_man(40 + 150 * u, G, HIM, _runs(u * 2.0).merged({"l": 0.12}, true))
			_beast(300, G, "wolf", -1.0)
			_beast(384, G, "boar", -1.0)
			_beast(238, G - 2, "deer", 1.0, -1.0)
		"ull":
			var l := PackedVector2Array()
			for i in 23: l.append(_at(i * 20.0, 62.0 + 74.0 * _k(40, 380, i * 20.0)))
			var snow := l.duplicate()
			snow.append(_at(WIDE, HIGH - 6))
			snow.append(_at(0, HIGH - 6))
			c.draw_colored_polygon(snow, Color("eef0ea"))
			c.draw_polyline(l, Color(INK, 0.75), 1.8, true)
			var x := lerpf(24, 410, u)
			var y := 62.0 + 74.0 * _k(40, 380, x)
			_man(x, y, HIM, _runs(u * 6.0).merged({"l": 0.42}, true))
			for i in 9: c.draw_circle(_at(fposmod(i * 57.0 - t * 14.0, WIDE), fposmod(i * 41.0 + t * 26.0, 130.0)), 2.0, Color(1, 1, 1, 0.9), true, -1.0, true)
			for i in 3: c.draw_line(_at(x - 26 - i * 5, y - 16 - i * 15), _at(x - 60 - i * 8, y - 24 - i * 15), Color(INK, 0.35), 1.8, true)
		"sugar":
			_ground()
			var k := _k(0.40, 0.46, u)
			_fill(_blob(118, G - 18, 27, 22), LEAF)
			for q: Vector2 in [Vector2(-12, -6), Vector2(3, -14), Vector2(12, -2), Vector2(-3, 2), Vector2(-17, 5), Vector2(16, -12)]: if u < 0.3 or q.x < 5: c.draw_circle(_at(118, G - 18) + q, 3.4, RED, true, -1.0, true)
			if k < 0.5: _man(78, G, HIM, {"t": "", "r": Vector2(14, -10 + 5 * sin(u * 14.0)), "l": 0.35})
			else:
				var x := lerpf(78, 420, (u - 0.43) / 0.57)
				_man(x, G, HIM, _runs(u * 9.0).merged({"t": ""}))
				for i in 4: c.draw_line(_at(x - 26 - i * 4, G - 14 - i * 13), _at(x - 74 - i * 8, G - 14 - i * 13), Color(RED, 0.55), 2.0, true)
		"tracker":
			_ground()
			_man(66, G, HIM, {"l": 0.45, "h": 22, "r": Vector2(12, -12), "w": 0.3})
			for i in 8:
				var a := _k(i * 0.075, i * 0.075 + 0.06, u) * (1.0 - _k(0.92, 0.99, u))
				for s: float in [-2.6, 2.6]: c.draw_line(_at(112 + i * 25 + s, G + 9), _at(114 + i * 25 + s, G + 16), Color(INK, 0.85 * a), 3.4, true)
			_beast(352, G, "deer", 1.0, -1.0, _k(0.55, 0.68, u))
		"archer":
			_ground()
			_man(76, G, HIM, _aims(0.24 + 0.05 * u))
			_beast(356, G, "deer", -1.0)
			for i in 15:
				var k := i / 14.0
				if fposmod(k * 7.0 - u * 3.0, 1.0) < 0.62: c.draw_circle(_at(lerpf(126, 340, k), G - 53 - 24.0 * sin(k * PI) + 14.0 * k), 2.6, RED, true, -1.0, true)
			c.draw_arc(_at(340, G - 39), 8.0 + sin(t * 4.0), 0, TAU, 20, RED, 2.4, true)
		"keenEye":
			_ground()
			_man(96, G, HIM, {"l": 0.0})
			_tree(214, 98)
			_tree(252, 84)
			_beast(232, G, "wolf", -1.0, -1.0, 0.30)
			var m := _at(366, 74)
			c.draw_circle(m, 47, INK, true, -1.0, true)
			c.draw_circle(m, 43, Color("b9c088"), true, -1.0, true)
			c.draw_colored_polygon(PackedVector2Array([m + Vector2(0, -8), m + Vector2(5, 6), m + Vector2(-5, 6)]), Color("8a3a26"))
			for q: Vector2 in [Vector2(24, -14), Vector2(18, 20), Vector2(-24, -20)]:
				var a := 0.5 + 0.5 * sin(t * 4.0 + q.x)
				c.draw_circle(m + q, 4.4 + a, INK, true, -1.0, true)
				c.draw_circle(m + q, 3.0 + a, RED, true, -1.0, true)
		"sight":
			_ground()
			_man(82, G, HIM, {"l": 0.0, "p": Vector2(5, 0), "s": Vector2(-5, 0)})
			var k := _k(0.22, 0.40, u) * (1.0 - _k(0.88, 0.98, u))
			_fill(PackedVector2Array([_at(182, G), _at(182, 62), _at(168, 62), _at(286, 10), _at(404, 62), _at(390, 62), _at(390, G)]), Color("cbb68c"))
			for i in 9: c.draw_line(_at(206 + i * 20, 64), _at(206 + i * 20, G), Color(INK, 0.30), 1.3, true)
			c.draw_line(_at(170, 62), _at(402, 62), INK, 2.0, true)
			if k > 0.02:
				_man(268, G, {"tunic": WIND, "legs": WIND, "hair": WIND, "skin": WIND, "tool": WIND}, {"f": -1.0, "fade": k})
				var b := _at(326, G - 26)
				_fill(PackedVector2Array([b, b + Vector2(38, 0), b + Vector2(38, 25), b + Vector2(0, 25)]), Color(WIND, k))
				c.draw_line(b + Vector2(0, 9), b + Vector2(38, 9), Color(INK, k), 1.6, true)
			for i in 3: c.draw_arc(_at(82, G - 62), 30 + i * 16 + 6 * sin(t * 2.0), -0.5, 0.5, 12, Color(INK, 0.4 * k), 1.6, true)
		"bloodDebt":
			_ground()
			var hurt := _reels(u, 0.18)
			_man(170, G, HIM, _swing(clampf((u - 0.36) * 1.6, 0, 1)).merged({"a": -0.35 * hurt}))
			_man(240, G, FOE, _swing(clampf(u * 1.9, 0, 1)).merged({"f": -1.0, "a": 0.4 * _reels(u, 0.66)}))
			_hit(_at(172, G - 42), (u - 0.18) / 0.12)
			_hit(_at(238, G - 42), (u - 0.66) / 0.12)
			var now := 0.9 - 0.45 * _k(0.18, 0.24, u) + 0.40 * _k(0.66, 0.78, u)
			_bar(170, G - 92, now, 0.9 if u > 0.18 else 0.0)
		"grudge":
			_ground()
			_man(180, G, HIM, {"a": -0.32 * _reels(u, 0.30), "d": true, "q": Vector2(6, -14)})
			_man(250, G, FOE, _swing(u, 0.30).merged({"f": -1.0}))
			_hit(_at(184, G - 42), (u - 0.30) / 0.13)
			var s := _at(96, G - 62)
			_fill(PackedVector2Array([s + Vector2(-15, 24), s + Vector2(-16, -8), s + Vector2(-8, -22), s + Vector2(7, -23), s + Vector2(15, -9), s + Vector2(16, 24)]), ROCK)
			var full := 0.25 + 0.65 * _k(0.36, 0.60, u)
			for q: Array in [[Vector2(0, -15), Vector2(0, 16)], [Vector2(0, -6), Vector2(9, -13)], [Vector2(0, 2), Vector2(9, -5)]]:
				c.draw_line(s + q[0], s + q[1], Color("6a665c"), 4.0, true)
				var y0 := 16.0 - 31.0 * full
				if maxf(q[0].y, q[1].y) > y0:
					var a: Vector2 = q[0] if q[0].y >= y0 else (q[0] as Vector2).lerp(q[1], (y0 - q[0].y) / (q[1].y - q[0].y))
					var b: Vector2 = q[1] if q[1].y >= y0 else (q[1] as Vector2).lerp(q[0], (y0 - q[1].y) / (q[0].y - q[1].y))
					c.draw_line(s + a, s + b, RED, 4.0, true)
			for i in 5:
				var k := _k(0.32 + i * 0.03, 0.50 + i * 0.03, u)
				if k > 0.0 and k < 1.0: c.draw_circle(_at(lerpf(180, 98, k), G - 44 - 34.0 * sin(k * PI)), 3.0, RED, true, -1.0, true)
		"stoneGuard":
			_ground()
			var b := _reels(u, 0.38)
			_man(170 - 5 * b, G, HIM, {"d": true, "q": Vector2(14, -8), "dw": 0.5, "ds": 1.15, "l": 0.05, "p": Vector2(10, 0), "s": Vector2(-10, 0), "h": 24})
			var f := _k(0.40, 0.56, u) * (1.0 - _k(0.84, 0.98, u))
			_man(246 + 46 * f, G, FOE, _swing(u, 0.38).merged({"f": -1.0, "a": 0.45 * f}))
			for i in 6: if b > 0.05: c.draw_line(_at(198, G - 44) + Vector2.from_angle(-1.3 + i * 0.52) * 12, _at(198, G - 44) + Vector2.from_angle(-1.3 + i * 0.52) * (14 + 14 * b), INK, 2.4, true)
		"einherjar":
			_ground()
			var down := _k(0.20, 0.34, u) * (1.0 - _k(0.50, 0.62, u))
			var up := _k(0.50, 0.62, u) * (1.0 - _k(0.92, 1.0, u))
			for s: float in [-1.0, 1.0]: _man(220 + s * (56 + 44 * up), G, FOE, (_swing(u, 0.20) if u < 0.45 else {"l": -0.25 * up}).merged({"f": -s}))
			_man(220, G, HIM, {"h": lerpf(26, 13, down), "l": lerpf(0.1, 0.7, down) - 0.2 * up, "p": Vector2(9, 0), "s": Vector2(-10 - 6 * down, 0), "r": Vector2(9, -13).lerp(Vector2(4, 20), up), "w": lerpf(1.0, 1.5, up), "q": Vector2(-3, -17).lerp(Vector2(-13, 14), up)})
			_hit(_at(220, G - 44), (u - 0.20) / 0.14)
			for i in 9: if up > 0.05: c.draw_line(_at(220, G - 46) + Vector2.from_angle(-PI + i / 8.0 * PI) * 52, _at(220, G - 46) + Vector2.from_angle(-PI + i / 8.0 * PI) * (56 + 18 * up), Color("b98a34", up), 2.6, true)

static func _wave(from: float, to: float, y: float) -> PackedVector2Array:
	var l := PackedVector2Array()
	for i in 24:
		var x := lerpf(from, to, i / 23.0)
		l.append(_at(x, y + 2.2 * sin(x * 0.12 + t * 2.4 + y)))
	return l

static func _blob(x: float, y: float, a: float, b: float) -> PackedVector2Array:
	var l := PackedVector2Array()
	for i in 22:
		var q := i / 22.0 * TAU
		var r := 1.0 + 0.10 * sin(q * 7.0)
		l.append(_at(x + cos(q) * a * r, y + sin(q) * b * r))
	return l

## His health over his head: how much, and how much of what he lost can still be struck back.
static func _bar(x: float, y: float, u: float, owed := 0.0) -> void:
	var r := Rect2(_at(x - 34, y), Vector2(68, 9))
	c.draw_rect(r.grow(2.0), INK)
	c.draw_rect(r, Color("7a6a55"))
	if owed > u: c.draw_rect(Rect2(r.position, Vector2(r.size.x * owed, r.size.y)), Color("dba79a"))
	c.draw_rect(Rect2(r.position, Vector2(r.size.x * u, r.size.y)), RED)

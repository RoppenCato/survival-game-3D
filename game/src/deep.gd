class_name Deep
extends Node3D
## The open sea is alive, and holds great things that are only ever seen as shadows (Robin, 2026-11-24): at rare times one passes under the boat, from out of the deep and back into it.
## Never named, never an attack, no shake; for the largest the gulls leave, the music sinks and the eye draws back. Porpoises run at her bow, geese go over, something drifts ahead.
## The shadow itself is drawn by the water (deepAt in shaders/water.gdshaderinc), and by the ice. The numbers are the 2D game's (docs/state-2d/game.md, "The deep") in metres.

## (The land's map knows no more than 15 m off a shore and five deep near the islands; past that it is thirty deep: the longest is only out there.)
## How often of a hundred, how long, half its breadth, how fast (m/s), how dark, how far from land it must be, how much water over the ground, how deep it swims, and where it first shows, in metres before him.
const KIND := {
	"fish": {"w": 46, "L": 3.0, "W": 0.36, "v": 2.6, "a": 0.62, "clear": 9.0, "deep": 1.8, "d": 0.9, "far": 16.0, "k": 0},
	"whale": {"w": 30, "L": 11.5, "W": 1.45, "v": 2.2, "a": 0.70, "clear": 14.0, "deep": 3.6, "d": 1.9, "far": 26.0, "k": 1},
	"great": {"w": 16, "L": 27.0, "W": 3.0, "v": 2.2, "a": 0.78, "clear": 14.5, "deep": 4.4, "d": 2.8, "far": 34.0, "k": 1},
	"serpent": {"w": 8, "L": 115.0, "W": 2.1, "v": 3.8, "a": 0.86, "clear": 38.0, "deep": 4.6, "d": 3.2, "far": 44.0, "k": 2}}
const WITH := 0.8                        ## while it is still coming it goes with the boat, so much of her way
const FIRST := Vector2(60, 200)          ## seconds out there before the first, and between two
const EVERY := Vector2(150, 420)
const POD := {"every": Vector2(140, 320), "life": Vector2(22, 40), "v": 1.6}
const DRIFT := {"every": Vector2(100, 240), "ahead": Vector2(24, 40), "side": 12.0, "take": 1.9, "live": 300.0,
	"kinds": [{"n": "driftwood", "w": 55, "give": [["wood", 2, 4]]}, {"n": "bBeam_2", "w": 20, "give": [["wood", 3, 5], ["rope", 1, 1]]}, {"n": "barrel", "w": 25, "give": [["salt", 1, 3], ["smokedFish", 1, 2]]}]}

static var it: Deep
static var one := {}            ## what passes now: {kind, x, z (its head), h (where it goes), s (how far it has come), run, L, ...}
static var seen := {}           ## which he has had under him; people may talk of it
static var _in := 0.0           ## seconds until the next shadow, pod, thing adrift
static var _pod_in := 0.0
static var _drift_in := 0.0
static var _pod := {}
static var _drift: Array = []
static var _row: Wild.Row
static var _hush := 1.0

static func start() -> void:
	it = Deep.new()
	Main.it.add_child(it)
	one = {}
	seen = {}
	_pod = {}
	_drift = []
	_hush = 1.0
	_in = _of(FIRST)
	_pod_in = 50.0 + randf() * 110.0
	_drift_in = 45.0
	_row = Wild.it._row("porpoise", _porpoise(), 4, "wild", "cull_disabled, skip_vertex_transform", ["FISH", "PORPOISE", "INK .45"], true)
	_shade(0.0)

static func _of(v: Vector2) -> float: return v.x + randf() * (v.y - v.x)

## Whether he is out over water: aboard a boat, or on the ice.
static func out() -> bool:
	return Play.S is Dictionary and (Play.S.aboard and not Hull.leaping() or Ice.over())

## 0 to 1 while the largest is under him.
static func dread() -> float:
	if one.is_empty() or one.kind != "serpent": return 0.0
	var k: float = one.s / one.run
	return clampf(minf(k * 5.0, (1.0 - k) * 5.0), 0.0, 1.0)

static func tick(dt: float) -> void:
	if it == null: return
	var over := out() and not Sky3.under
	if not one.is_empty(): _pass(dt)
	elif over:
		_in -= dt
		if _in < 0.0:
			var r := randf() * 100.0
			for k: String in KIND:
				r -= KIND[k].w
				if r <= 0.0:
					send(k, false)
					break
			_in = 15.0 if one.is_empty() else _of(EVERY)
	var sails: bool = over and Play.S.aboard
	_porpoises(dt, _boat() if sails else null)
	_adrift(dt, _boat() if sails else null)
	_quiet(dt)

static func _boat() -> Hull: return Ship.at() if Play.S.aboard == 3 else Boat.at()

# ---------------------------------------------------------------- the shadow

## One of them comes ("fish", "whale", "great", "serpent"): it crosses his way a little ahead of him. Gives back whether there was water for it; force: whatever the water.
static func send(kind: String, force := true) -> bool:
	var K: Dictionary = KIND[kind]
	var p: Vector3 = Main.it.hero.p
	var go := Vector2.ZERO
	var b := _boat() if Play.S.aboard else null
	if b: go = Vector2(sin(b.yaw), cos(b.yaw)) * b.v
	var look: float = Main.it.view.yaw
	var long: float = K.L * (0.9 + randf() * 0.2) if kind != "serpent" else K.L
	for i in 14:
		var at: Vector2 = Vector2(p.x, p.z) + go * (1.0 - WITH) * K.far / K.v + Vector2(sin(look), cos(look)) * (2.0 + randf() * 5.0)
		var h := look + (PI * 0.5 + (randf() - 0.5) * 1.5) * (1.0 if randf() < 0.5 else -1.0)
		var w := Vector2(sin(h), cos(h))
		if not force and not (_clear(at, K.clear, K.deep) and _clear(at - w * (K.far + long * 0.4), 6.0, K.deep) and _clear(at + w * K.far, 6.0, K.deep)): continue
		var from: Vector2 = at - w * K.far
		one = {"kind": kind, "x": from.x, "z": from.y, "h": h, "s": 0.0, "run": K.far * 2.0 + long, "L": long, "W": K.W * long / K.L, "v": K.v * (0.9 + randf() * 0.2), "t": randf() * 9.0, "to": 0.0}
		return true
	return false

static func _clear(p: Vector2, r: float, deep: float) -> bool:
	return Land.coast(p.x, p.y) < -r and Land.height(p.x, p.y) < -deep

static func _pass(dt: float) -> void:
	var K: Dictionary = KIND[one.kind]
	one.t += dt
	one.s += one.v * dt
	# it keeps to the boat's way while it is still coming: it turns a little towards where she will be. The longest never does
	if one.kind != "serpent" and one.s < K.far * 0.8:
		var p: Vector3 = Main.it.hero.p
		var way := atan2(p.x - one.x, p.z - one.z)
		one.h += clampf(wrapf(way - one.h, -PI, PI), -1.0, 1.0) * dt * (0.16 if one.kind != "fish" else 0.5)
		var b := _boat() if Play.S.aboard else null
		if b:
			one.x += sin(b.yaw) * b.v * WITH * dt
			one.z += cos(b.yaw) * b.v * WITH * dt
	one.x += sin(one.h) * one.v * dt
	one.z += cos(one.h) * one.v * dt
	var near := Vector2(one.x - Main.it.hero.p.x, one.z - Main.it.hero.p.z).length()
	if near < 12.0 or one.kind == "serpent" and one.s > K.far:
		if not seen.has(one.kind):
			seen[one.kind] = 1
			if one.kind != "fish": Play.did("seen:shadow")      # folk speak of it after that, and Gamli
	if one.kind == "serpent" and one.to == 0.0 and one.s > K.far * 0.5:
		one.to = 1.0
		Snd.say("thunder", 0.5, 0.42)      # a stand-in: a reference is wanted (docs/state-2d/game.md)
	if one.s > one.run:
		one = {}
		_shade(0.0)
		return
	var rise := smoothstep(0.0, K.far * 0.55, one.s) * (1.0 - smoothstep(one.run - K.far * 0.5, one.run, one.s))
	_shade(K.a * rise * (1.0 - 0.35 * Sky3.now.night), K.d + (1.0 - rise) * 2.5, K.k)

static func _shade(dark: float, d := 1.0, k := 0) -> void:
	var S := RenderingServer
	S.global_shader_parameter_set("uDeepB", Vector4(one.get("L", 1.0), one.get("W", 1.0), one.get("t", 0.0), dark))
	if dark <= 0.0: return
	S.global_shader_parameter_set("uDeepA", Vector4(one.x, one.z, sin(one.h), cos(one.h)))
	S.global_shader_parameter_set("uDeepK", Vector2(k, d))

## For the largest: the eye draws back a fifth, the music sinks to a quarter; the gulls ask dread() themselves (skylife.gd).
static func _quiet(dt: float) -> void:
	var d := dread()
	Main.it.view.back = lerpf(Main.it.view.back, 1.0 + 0.2 * d, minf(1.0, dt * 0.8))
	var h := move_toward(_hush, 1.0 - (0.0 if Snd.it and Snd.it.where() == "deep" else 0.75) * d, dt * 0.25)      # what passes has its own song, and that is not sunk
	if h == _hush: return
	_hush = h
	var b := AudioServer.get_bus_index("Music")
	if b >= 0: AudioServer.set_bus_volume_db(b, linear_to_db(maxf(0.00001, Snd.vol.music * h)))

# ---------------------------------------------------------------- the porpoises

## A porpoise, a metre and a half: +z its snout. Dark back, pale belly (shaders/wild.gdshaderinc, FISH with PORPOISE), a low three-cornered fin and flat flukes.
static func _porpoise() -> ArrayMesh:
	var s := Wild.Shape.new()
	s.loft([[Vector3(0, -0.012, 0.50), 0.012, 0.012], [Vector3(0, -0.010, 0.47), 0.046, 0.046], [Vector3(0, -0.002, 0.41), 0.076, 0.082], [Vector3(0, 0.0, 0.30), 0.104, 0.116], [Vector3(0, 0.0, 0.14), 0.122, 0.136], [Vector3(0, 0.0, -0.04), 0.112, 0.126], [Vector3(0, 0.002, -0.22), 0.076, 0.092], [Vector3(0, 0.004, -0.36), 0.036, 0.054], [Vector3(0, 0.004, -0.45), 0.014, 0.026], [Vector3(0, 0.004, -0.49), 0.006, 0.008]], 0, 12)
	var F := [[Vector3(0.011, 0.118, 0.06), Vector3(0, 0.215, -0.085), Vector3(0, 0.108, -0.115)], [Vector3(-0.011, 0.118, 0.06), Vector3(0, 0.215, -0.085), Vector3(0, 0.108, -0.115)]]
	for q: float in [-1.0, 1.0]:
		F.append([Vector3(0, 0.006, -0.42), Vector3(0.155 * q, 0.004, -0.535), Vector3(0, 0.004, -0.485)])
		F.append([Vector3(0.085 * q, -0.065, 0.27), Vector3(0.185 * q, -0.115, 0.13), Vector3(0.085 * q, -0.085, 0.19)])
	for f: Array in F: s.tri([s.v(f[0], 1), s.v(f[1], 1), s.v(f[2], 1)])
	return s.mesh()

## Two to four come up from astern and run beside her bow while she has way on, each rolling up for breath in its own time, and then they drop back.
static func call_pod() -> void:
	var m := []
	for i in randi_range(2, 4): m.append({"a": 1.2 + randf() * 3.4, "s": (1.0 if i % 2 else -1.0) * (1.9 + randf() * 1.6), "ph": randf(), "per": 2.4 + randf() * 1.2, "was": 1.0})
	_pod = {"t": 0.0, "live": _of(POD.life), "slow": 0.0, "m": m}

static func _porpoises(dt: float, b: Hull) -> void:
	if _pod.is_empty():
		if b and b.v > POD.v and Sky3.now.night < 0.6 and one.is_empty() and Sky3.season != "winter":
			_pod_in -= dt
			if _pod_in < 0.0:
				_pod_in = _of(POD.every)
				if _clear(Vector2(b.x, b.z), 12.0, 1.8): call_pod()
				else: _pod_in = 15.0
		_row.send()
		return
	var P := _pod
	P.t += dt
	if b == null or P.t > P.live or Waves.depth(b.x, b.z) < 1.2:
		_pod = {}
		_row.send()
		return
	P.slow = P.slow + dt if b.v < 0.6 else 0.0
	if P.slow > 4.0: P.live = minf(P.live, P.t + 3.0)
	var here := clampf(minf(P.t / 4.0, (P.live - P.t) / 3.0), 0.0, 1.0)
	here = here * here * (3.0 - 2.0 * here)
	for m: Dictionary in P.m:
		var along: float = b.K.half.x + m.a - (1.0 - here) * 9.0 + sin(P.t * 0.6 + m.ph * TAU) * 0.35
		var q := b.beside((b.K.half.y + m.s) * (1.0 + (1.0 - here) * 0.7) + sin(P.t * 0.45 + m.ph * 9.0) * 0.3, along)
		var c := fposmod(P.t / m.per + m.ph, 1.0)
		var up := sin(PI * c / 0.36) if c < 0.36 else -sin(PI * (c - 0.36) / 0.64) * 0.55   # over the water for a third of its round
		var nose := -cos(PI * c / 0.36) * 0.62 if c < 0.36 else cos(PI * (c - 0.36) / 0.64) * 0.42
		var y := Waves.level(q.x, q.y) - 0.17 + up * 0.42 - (1.0 - here) * 0.9
		if here > 0.5:
			if m.was > 0.9 and c < 0.1:
				Bits.splash(q.x, q.y, 0.35)
				Snd.at("splash", Vector3(q.x, 0, q.y), 0.16, 1.7)
			if m.was < 0.34 and c >= 0.34: Bits.splash(q.x, q.y, 0.45)
		m.was = c
		_row.put([q.x, y, q.y, 1.55, b.yaw + sin(P.t * 0.5 + m.ph * 5.0) * 0.10, nose, P.t * 6.5 + m.ph * 9.0, sin(P.t * 0.8 + m.ph * 4.0) * 0.12, 0.0, 0.0, 0.0, 0.0])
	_row.send()

# ---------------------------------------------------------------- things adrift

## Something floats ahead of her and off to a side; he comes over it and it is his, with no key and no stop.
static func call_drift(which := -1, ahead := 0.0) -> bool:
	var b := _boat()
	var r := randf() * 100.0
	if which < 0:
		for i in 3:
			which = i
			r -= DRIFT.kinds[i].w
			if r <= 0.0: break
	for i in 10:
		var q := b.beside((randf() - 0.5) * 2.0 * DRIFT.side if ahead == 0.0 else 0.0, ahead if ahead > 0.0 else _of(DRIFT.ahead))
		if ahead == 0.0 and not _clear(q, 6.0, 1.2): continue
		var o := MeshInstance3D.new()
		o.mesh = Data.mesh(DRIFT.kinds[which].n)
		o.material_override = Things.it.mats.thing
		it.add_child(o)
		var box := o.mesh.get_aabb()
		_drift.append({"o": o, "x": q.x, "z": q.y, "k": which, "t": 0.0, "yaw": randf() * TAU, "ph": randf() * 9.0, "mid": box.get_center(), "h": box.size.y, "full": false})
		return true
	return false

static func _adrift(dt: float, b: Hull) -> void:
	if b and b.v > POD.v and _drift.size() < 2:
		_drift_in -= dt
		if _drift_in < 0.0: _drift_in = _of(DRIFT.every) if call_drift() else 10.0
	for i in range(_drift.size() - 1, -1, -1):
		var f: Dictionary = _drift[i]
		var h: Vector3 = Main.it.hero.p
		f.t += dt
		var wind: Vector2 = Sky3.now.blow
		f.x += wind.x * 0.05 * dt
		f.z += wind.y * 0.05 * dt
		var d := Vector2(f.x - h.x, f.z - h.z).length()
		var y := Waves.level(f.x, f.z)
		var e := 0.5
		var sx := (Waves.level(f.x + e, f.z) - Waves.level(f.x - e, f.z)) / (2.0 * e)
		var sz := (Waves.level(f.x, f.z + e) - Waves.level(f.x, f.z - e)) / (2.0 * e)
		var up := Vector3(-sx, 1.0, -sz).normalized()
		var B := Basis(Quaternion(Vector3.UP, up)) * Basis(Vector3.UP, f.yaw + sin(f.t * 0.13 + f.ph) * 0.4)
		if f.k == 2: B = B * Basis(Vector3.RIGHT, PI * 0.5) * Basis(Vector3.UP, sin(f.t * 0.7 + f.ph) * 0.5)   # a barrel lies on its side and rolls
		f.o.transform = Transform3D(B, Vector3(f.x, y - 0.06 + sin(f.t * 1.4 + f.ph) * 0.03, f.z) - B * (f.mid as Vector3))
		var wide: float = b.K.half.y if b else 0.0
		if b:
			var l := Vector2(f.x - b.x, f.z - b.z)
			var along := l.dot(Vector2(sin(b.yaw), cos(b.yaw)))
			d = (l - Vector2(sin(b.yaw), cos(b.yaw)) * clampf(along, -b.K.half.x, b.K.half.x)).length() - wide
		if d > 6.0: f.full = false
		if d < (DRIFT.take if b else 1.1) and not f.full and (b or Main.it.hero.swim):
			f.full = true
			if not Play.room(DRIFT.kinds[f.k].give[0][0]): continue
			for g: Array in DRIFT.kinds[f.k].give: Play.give(g[0], randi_range(g[1], g[2]))
			Snd.say("splash", 0.5, 1.2)
			Bits.splash(f.x, f.z, 0.5)
			f.t = 1e9
		if f.t > DRIFT.live or Vector2(f.x - h.x, f.z - h.z).length() > 140.0:
			f.o.queue_free()
			_drift.remove_at(i)

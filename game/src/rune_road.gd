class_name RuneRoad
extends RefCounted
## The North Road, the rune of the cairn on Vardey: the northern lights lie down under his feet, and he runs on them wherever he looks, up over the trees and down again (src/rune_moves.gd begins it).
## It is a floor that is only under him: how high it lies here is asked by the hero as he asks for a deck (`top`), and it rises or sinks by the way he looks for each metre he goes.
## What is seen of it is one strip of fixed points moved by its shader; the same strip comes down out of the sky at the cairn (src/rune_cairn.gd). All of it mine, 2026-12-29.

const N := 64                   ## points along the strip, as in shaders/rune_road.gdshader
const AHEAD := 8                ## so many of them before him
const GAP := 0.5                ## metres between two that are laid
const NONE := -1e9
const LIGHT := Color(0.42, 0.90, 0.58)      ## what it throws on him and on the land by night, softly

static var _y := NONE
static var _m: MeshInstance3D
static var _mesh: ArrayMesh
static var _was := Vector3.ZERO
static var _yaw := 0.0
static var _rise := 0.0
static var _along := 0.0
static var _laid: Array = []    ## [where, how far along it is, which way it went], the latest first
static var _lept := false
static var _clk := 0.0
static var _lamp: Lights.Source

static func start() -> void:
	_y = NONE
	_m = null
	_laid = []
	_lamp = null

static func on() -> bool: return _y > NONE
## How high it lies under him; far down when there is none.
static func top() -> float: return _y

# ---------------------------------------------------------------- he runs on it

static func lay(h: Hero, u: Vector3) -> void:
	_was = h.p
	_yaw = atan2(u.x, u.z)
	_rise = 0.25
	_along = 0.0
	_lept = not h.ground
	_y = maxf(h.p.y, Sea.over(h.p.x, h.p.z, Land.height(h.p.x, h.p.z)) + 0.05) - (0.0 if h.ground or h.swim else 0.05)
	_laid = []
	for i in N: _laid.append([Vector3(h.p.x, _y, h.p.z) - u * 0.02 * i, -0.02 * i, _yaw])
	_m = strip()
	_lamp = Lights.source(h.p, 0.0, 7.0, LIGHT, 0.0)

## Once a frame before his own; left: how long it bears him yet. False: it is gone from under him.
static func tread(h: Hero, dt: float, left: float) -> bool:
	_clk += dt
	var go := Vector2(h.p.x - _was.x, h.p.z - _was.z)
	var far := go.length()
	if far > 3.0: return false      # he has been set down somewhere else
	_was = h.p
	var pitch: float = Main.it.view.pitch
	_rise = lerpf(_rise, clampf(0.24 - (pitch - 0.14) * (1.5 if pitch > 0.14 else 2.0), -0.9, 0.8), 1.0 - exp(-5.0 * dt))
	if far > 0.004: _yaw = lerp_angle(_yaw, atan2(go.x, go.y), 1.0 - exp(-14.0 * dt))
	var up := _rise * far
	if up > 0.0 and _roofed(h, _y + up + 1.95): up = 0.0
	_y = maxf(_y + up, RuneFx.ground(h.p.x, h.p.z))
	if h.ground:      # a roof, a deck or a rock he ran up on
		var d: Variant = Build.deck(h.p.x, h.p.z, h.p.y)
		_y = maxf(_y, maxf(float(d) if d != null else NONE, Tops.floor_at(h.p.x, h.p.z, h.p.y, 0.05)))
	if h.ground: _lept = false
	elif h.jumped and not _lept and h.v.y > 0.0:
		_lept = true
		if Runes.step("north") > 1: h.v.y *= 1.42
	_along += far
	var here := Vector3(h.p.x, _y, h.p.z)
	if _along - _laid[0][1] >= GAP:
		_laid.push_front([here, _along, _yaw])
		_laid.resize(N)
	_lamp.at = here + Vector3(0, 0.5, 0)
	_lamp.e = move_toward(_lamp.e, 0.55, dt * 1.5)
	var u := RuneMoves._dir(_yaw)
	var l := []
	for i in AHEAD:
		var out := (AHEAD - i) * GAP * 0.6
		l.append([here + (u + Vector3(0, _rise, 0)) * out, _along + out, _yaw])
	l.append([here, _along, _yaw])
	draw(_m, l + _laid, _clk, minf(1.0, left / 0.7) if left > 0.7 else 0.35 + 0.65 * absf(sin(left * 14.0)) * left / 0.7)
	return true

## A roof, a loft or the rock of a cave over him, lower than so high.
static func _roofed(h: Hero, high: float) -> bool:
	if Cave.inside(): return Cave.rock(h.p.x, high + 0.3, h.p.z)
	if Houses.room_at(h.p.x, h.p.z) != null and h.p.y < Land.height(h.p.x, h.p.z) + 3.0: return true
	return high > minf(Build.ceiling(h.p.x, h.p.z, h.p.y), Tops.ceiling(h.p.x, h.p.z, h.p.y))

static func let_go() -> void:
	_y = NONE
	if _lamp: Lights.drop(_lamp)
	_lamp = null
	if not is_instance_valid(_m): return
	var m := _m
	_m = null
	RuneFx.add(m, 1.0, func(n: Node3D, u: float, dt: float) -> void:
		_clk += dt
		var q: ShaderMaterial = (n as MeshInstance3D).material_override
		q.set_shader_parameter("clk", _clk)
		q.set_shader_parameter("k", 0.6 * (1.0 - u) * (1.0 - u))
		n.position.y = -0.5 * u * u)

# ---------------------------------------------------------------- the strip

static func strip() -> MeshInstance3D:
	if _mesh == null:
		var p := PackedVector3Array()
		var uv := PackedVector2Array()
		var ix := PackedInt32Array()
		for i in N:
			for j in 4:      # the foot of the left curtain, the road's two edges, the foot of the right one
				p.append(Vector3.ZERO)
				uv.append(Vector2(i, j))
			if i: for j in 3: ix.append_array([i * 4 - 4 + j, i * 4 - 3 + j, i * 4 + j, i * 4 - 3 + j, i * 4 + 1 + j, i * 4 + j])
		_mesh = RuneFx._made(p, uv, ix)
	var m := RuneFx._bare(_mesh, RuneFx.mat("rune_road", 5))
	m.custom_aabb = AABB(Vector3.ONE * -1e4, Vector3.ONE * 2e4)
	RuneFx.it.add_child(m)
	return m

## l: [[where, how far along, which way it goes, how many times as wide], ...], the front first.
static func draw(m: MeshInstance3D, l: Array, clk: float, k: float) -> void:
	var a := PackedVector4Array()
	var b := PackedVector4Array()
	for i in N:
		var q: Array = l[mini(i, l.size() - 1)]
		var w: float = q[3] if q.size() > 3 else 1.0
		a.append(Vector4(q[0].x, q[0].y, q[0].z, q[1]))
		b.append(Vector4(cos(q[2]) * w, -sin(q[2]) * w, w, 0))
	var mat: ShaderMaterial = m.material_override
	mat.set_shader_parameter("pts", a)
	mat.set_shader_parameter("sides", b)
	mat.set_shader_parameter("clk", clk)
	mat.set_shader_parameter("k", k)
	mat.set_shader_parameter("night", Sky3.now.night)

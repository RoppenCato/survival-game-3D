class_name Bits
extends Node3D
## Small things that fly: chips, leaves, blood, sparks, dust, drops; what he has won on its way to him; rings on the water and feet in the sand.

const KINDS := {
	"chip": {"c": ["f0d6a4", "e2c08c", "e2c08c", "c99b63", "8a6545"], "s": 0.042, "v": 3.2, "up": 2.4, "g": 11.0, "life": 0.95, "flat": 0.35},
	"leaf": {"c": ["6f8f35", "8aa844", "557a30"], "s": 0.055, "v": 1.6, "up": 0.9, "g": 1.5, "life": 2.6, "flat": 0.12, "sway": true},
	"needle": {"c": ["3f6a3a", "2f5634", "557a4a"], "s": 0.045, "v": 1.6, "up": 0.9, "g": 2.0, "life": 2.0, "flat": 0.10, "sway": true},
	"blood": {"c": ["8a1f1a", "a52c22", "6b1512"], "s": 0.022, "v": 2.6, "up": 1.8, "g": 11.0, "life": 0.7, "flat": 0.9},
	"mist": {"c": ["b8342a", "c8463a", "96241c"], "s": 0.055, "v": 0.7, "up": 0.5, "g": 2.0, "life": 0.22, "flat": 0.8},      # the red in the air for a moment where he is struck
	"spark": {"c": ["ffd98a", "ffb04a", "fff0c4"], "s": 0.018, "v": 5.0, "up": 2.5, "g": 9.0, "life": 0.35, "flat": 0.5},
	"shaken": {"c": ["c3cf62", "a9c04e", "8aa844", "d6c45c"], "s": 0.085, "v": 0.9, "up": 0.3, "g": 0.95, "life": 3.4, "flat": 0.12, "sway": true},   # leaves out of a tree something ran into
	"clod": {"c": ["5d4a33", "6f5a3e", "4a3a28"], "s": 0.062, "v": 1.3, "up": 2.0, "g": 8.0, "life": 0.9, "flat": 0.7},      # earth and turf thrown up by a hoof
	"stone": {"c": ["a9a597", "8b877b", "6e6a60"], "s": 0.032, "v": 2.8, "up": 2.2, "g": 12.0, "life": 0.9, "flat": 0.7},
	"dust": {"c": ["b79f78", "a08a66", "c9b38c"], "s": 0.05, "v": 1.5, "up": 0.8, "g": 1.6, "life": 0.7, "flat": 0.6},
	"drop": {"c": ["cfe6e6", "a9d0d6"], "s": 0.03, "v": 2.2, "up": 2.6, "g": 11.0, "life": 0.6, "flat": 0.9}}
const N := 760

class Bit:
	var at: Vector3
	var v: Vector3
	var t := 0.0
	var life := 0.0
	var K: Dictionary
	var s := 0.0
	var r := 0.0
	var w := 0.0
	var c: Color

static var it: Bits
var live: Array[Bit] = []
var mm := MultiMesh.new()
var things: Things
var fly := []
var rings := MultiMesh.new()
var prints := MultiMesh.new()
var rg := []
var pr := []

func start(t: Things) -> void:
	it = self
	things = t
	var p := PackedVector3Array()
	var n := PackedVector3Array()
	var k := 0.577
	var v := [Vector3(k, k, k), Vector3(-k, -k, k), Vector3(-k, k, -k), Vector3(k, -k, -k)]
	for f in [[2, 1, 0], [0, 3, 2], [1, 3, 0], [2, 3, 1]]:
		var c := Vector3.ZERO
		for i: int in f: c += v[i]
		for i: int in f:
			p.append(v[i])
			n.append(c.normalized())
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = p
	a[Mesh.ARRAY_NORMAL] = n
	var white := PackedByteArray()
	white.resize(48)
	white.fill(255)
	for i in 12: white[i * 4 + 3] = 0
	a[Mesh.ARRAY_CUSTOM0] = white
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.COLOUR)
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = m
	mm.instance_count = N
	mm.visible_instance_count = 0
	_add(mm, things.mats.far)
	for q in [[rings, "ring", 56, 6], [prints, "print", 110, 1]]:
		var pl := PlaneMesh.new()
		pl.size = Vector2(2, 2)
		pl.subdivide_width = q[3]
		pl.subdivide_depth = q[3]
		q[0].transform_format = MultiMesh.TRANSFORM_3D
		q[0].use_custom_data = true
		q[0].mesh = pl
		q[0].instance_count = q[2]
		q[0].visible_instance_count = 0
		var mt := ShaderMaterial.new()
		mt.shader = load("res://shaders/%s.gdshader" % q[1])
		_add(q[0], mt)

func _add(m: MultiMesh, mat: Material) -> void:
	m.custom_aabb = AABB(Vector3.ONE * -1e4, Vector3.ONE * 2e4)
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = m
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

static func burst(kind: String, at: Vector3, n := 10, wide := 0.0, k := 1.0, push := Vector3.ZERO) -> void:
	if not it or not KINDS.has(kind): return
	if kind in ["dust", "clod"]:
		var on := under(at)
		if on == "water":
			at.y = Sea.level(at.x, at.z) + 0.04
			it.ring(at.x, at.z, 0.4 + 0.05 * n, 0.8, 1.0)
			kind = "drop"
		elif on == "snow":
			at.y = Frost.bed(at.x, at.z)
			Dust.puff(at, push * 0.4, clampf(0.35 + 0.05 * n, 0.4, 2.0) * maxf(1.0, wide), true)
			return
	it._burst(kind, at, n, wide, k, push)

## Where a point or an edge has gone in: a spray back out of the wound against the way it came, some drops through, and a little red in the air. From far off the drops are drawn larger, or he
## who shot saw nothing of it.
static func wound(at: Vector3, u: Vector3, k := 1.0) -> void:
	if not it: return
	var eye := it.get_viewport().get_camera_3d()
	var far := clampf(eye.global_position.distance_to(at) / 9.0, 1.0, 3.4) if eye else 1.0
	var from := it.live.size()
	it._burst("blood", at - u * 0.06, int(20 * k), 0.05, 0.85 * k, -u * 2.3 * k + Vector3(0, 0.5, 0))
	it._burst("blood", at + u * 0.10, int(7 * k), 0.04, 0.7 * k, u * 2.6 * k)
	for i in range(mini(from, it.live.size()), it.live.size()): it.live[i].s *= far
	it._burst("mist", at - u * 0.10, int(10 * k), 0.12, 0.6 + 0.4 * k, -u * 0.8)

## A cloud struck out of the ground, whatever the ground is: earth, water or snow.
static func cloud(at: Vector3, way := Vector3.ZERO, size := 1.0) -> void:
	match under(at):
		"water": splash(at.x, at.z, size * 0.5)
		"snow": Dust.puff(at, way, size, true)
		_: Dust.puff(at, way, size)

## What a foot or a body strikes up at a place: "water", "snow" (on the ice too), or "" for the bare ground.
static func under(at: Vector3) -> String:
	if Cave.inside(): return ""
	if Frost.top(at.x, at.z, at.y + 0.3) > -100.0: return "snow"
	var g := Land.height(at.x, at.z)
	if Sea.level(at.x, at.z) - g > 0.05 and at.y < g + 1.2: return "water"
	return "snow" if Sky3.now.get("lie", 0.0) > 0.4 and at.y < g + 0.6 else ""

func _burst(kind: String, at: Vector3, n: int, wide: float, k: float, push: Vector3) -> void:
	var K: Dictionary = KINDS[kind]
	for i in n:
		if live.size() >= N: live.pop_front()
		var b := Bit.new()
		var a := randf() * TAU
		var v: float = K.v * (0.35 + randf() * 0.75) * k
		b.at = at + Vector3((randf() - 0.5) * wide, (randf() - 0.5) * wide * 0.7, (randf() - 0.5) * wide)
		b.v = Vector3(cos(a) * v, K.up * (0.3 + randf()) * k, sin(a) * v) + push
		b.life = K.life * (0.7 + randf() * 0.6)
		b.K = K
		b.s = K.s * (0.6 + randf() * 0.9)
		b.r = randf() * 6.0
		b.w = (randf() - 0.5) * 16.0
		b.c = Color(K.c[randi() % K.c.size()]).srgb_to_linear()
		live.append(b)

## Something won: it hops up and comes to his chest, then `then` is called.
## The shape a thing flies to him as: its own where it has one.
const FLIES := {"wood": "firewood", "stone": "looseStone", "flint": "flint_1", "timber": "firewood"}
static func shape_of(what: String) -> String:
	var n: String = Goods.shape(FLIES.get(what, what)) if Data.items().ITEM.has(FLIES.get(what, what)) and Goods.ITEM.has(what) else FLIES.get(what, what)
	if Things.has(n.get_slice("+", 0)): return n
	return "meat" if what.to_lower().contains("eat") and Things.has("meat") else "grassSheaf"

func to_him(n: String, at: Vector3, then: Callable, wait := 0.0) -> void:
	var m := things.one(n, 1)
	add_child(m)
	m.position = at
	m.rotation.y = randf() * 6.0
	m.visible = wait <= 0.0
	fly.append({"m": m, "t": -wait, "then": then, "v": Vector3((randf() - 0.5) * 1.6, 2.5 + randf() * 0.7, (randf() - 0.5) * 1.6), "k": 0.0, "r": (randf() - 0.5) * 12.0})

func ring(x: float, z: float, r := 1.0, k := 1.0, d := 1.3) -> void:
	var lake = Land.fresh(x, z)
	if lake == null and Land.height(x, z) > 0.02: return
	if rg.size() > 55: rg.pop_front()
	rg.append([x, z, r, k, 0.0, d, lake])

static func splash(x: float, z: float, k := 1.0) -> void:
	if not it: return
	burst("drop", Vector3(x, Sea.level(x, z) + 0.05, z), int(8 + 14 * k), 0.35 * k, 0.6 + 0.5 * k)
	it.ring(x, z, 0.7 + 0.9 * k, 1.0, 1.2)
	it.ring(x, z, 0.4 + 0.5 * k, 0.8, 0.8)

## A foot set down: on sand it leaves its mark, in the shallows it splashes.
func step(x: float, z: float, yaw: float, side: float, v: float) -> void:
	var h := Land.height(x, z)
	var fx := x + cos(yaw) * side * 0.10
	var fz := z - sin(yaw) * side * 0.10
	var dp := Sea.over(x, z, h) - h
	var way := Vector3(sin(yaw), 0, cos(yaw))
	if dp > 0.03:
		ring(fx, fz, 0.35 + minf(0.7, v * 0.09), 0.75, 0.9)
		burst("drop", Vector3(fx, h + dp + 0.03, fz) + way * 0.2, mini(9, int(1 + v * 1.1)), 0.0, 0.35 + v * 0.06, way * v * 0.22)
		return
	if Rime.on and not Skerry.under(x, z):      # in the snow of the north every step is seen
		Rime.mark(fx, fz, yaw)
		if v > 3.0: Dust.puff(Vector3(fx, h + 0.04, fz), way * v * 0.25, 0.30 + 0.35 * Rime.deep(fx, fz), true)
		return
	if Land.coast(x, z) > 6.0 or Skerry.under(x, z): return
	if pr.size() > 109: pr.pop_front()
	pr.append([fx, Land.height(fx, fz), fz, yaw, 0.0, (Land.height(fx + 0.2, fz) - Land.height(fx - 0.2, fz)) / 0.4, (Land.height(fx, fz + 0.2) - Land.height(fx, fz - 0.2)) / 0.4])
	if v > 5.0: burst("dust", Vector3(fx, h + 0.04, fz), 2, 0.0, 0.6)

func tick(dt: float, him: Vector3) -> void:
	var i := 0
	while i < live.size():
		var b := live[i]
		b.t += dt
		if b.t >= b.life:
			live[i] = live[-1]
			live.pop_back()
			continue
		var sway: bool = b.K.has("sway")
		b.v.y -= b.K.g * dt
		var sw := sin(b.t * 5.0 + b.r) * 0.9 if sway else 0.0
		b.at += Vector3(b.v.x + sw, b.v.y, b.v.z + sw) * dt
		if sway:
			b.v.x *= 1.0 - 1.6 * dt
			b.v.z *= 1.0 - 1.6 * dt
			b.v.y = maxf(b.v.y, -1.5)
		var g := Land.height(b.at.x, b.at.z) + 0.01
		if g < 0.1 and b.v.y < 0.0:
			var lv := Sea.level(b.at.x, b.at.z)
			if lv > g and b.at.y < lv:
				if sway or b.K == KINDS.chip:
					b.at.y = lv
					b.v = Vector3(b.v.x * (1.0 - 3.0 * dt), 0.0, b.v.z * (1.0 - 3.0 * dt))
				else:
					b.t = b.life
		if b.at.y < g:
			b.at.y = g
			if b.v.y < -0.9 and not sway:
				b.v = Vector3(b.v.x * 0.62, b.v.y * -0.34, b.v.z * 0.62)
				b.w *= 0.7
			else:
				var e := exp(-9.0 * dt)
				b.v = Vector3(b.v.x * e, 0.0, b.v.z * e)
				b.w *= e
		b.r += b.w * dt
		var k := b.s * minf(1.0, (b.life - b.t) * 5.0)
		mm.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(b.r, b.r * 0.7, b.r * 1.3)) * Basis.from_scale(Vector3(k, k * b.K.flat, k)), b.at))
		mm.set_instance_custom_data(i, b.c)
		i += 1
	mm.visible_instance_count = live.size()
	for j in range(fly.size() - 1, -1, -1):
		var f: Dictionary = fly[j]
		f.t += dt
		if f.t < 0.0: continue
		f.m.visible = true
		f.v.y -= 10.0 * dt
		var d: Vector3 = him + Vector3(0, 1.05, 0) - f.m.position
		var D := maxf(0.01, d.length())
		var s := 0.0
		if f.t > 0.20:
			f.k = minf(30.0, f.k + 62.0 * dt)
			s = minf(D, f.k * dt)
			f.v *= exp(-7.0 * dt)
			f.m.scale = Vector3.ONE * minf(1.0, 0.35 + D * 0.5)
		f.m.position += d / D * s + f.v * dt
		f.m.rotate_y(f.r * dt)
		if f.t > 0.2 and D - s < 0.28 or f.t > 1.1:
			f.m.queue_free()
			fly.remove_at(j)
			f.then.call()
	var n := 0
	for r in rg.duplicate():
		r[4] += dt
		var u: float = r[4] / r[5]
		if u >= 1.0:
			rg.erase(r)
			continue
		var k: float = r[2] * (0.18 + 0.82 * sqrt(u))
		var still: bool = r[6] != null      # a lake: no swell, no surf
		rings.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3(k, 1, k)), Vector3(r[0], r[6] if still else 0.0, r[1])))
		rings.set_instance_custom_data(n, Color((1.0 - u) * (1.0 - u) * r[3], -1.0 if still else -Land.height(r[0], r[1]), 99.0 if still else -Land.coast(r[0], r[1]), 0))
		n += 1
	rings.visible_instance_count = n
	n = 0
	for f in pr.duplicate():
		f[4] += dt
		if f[1] < 0.14 and Sea.level(f[0], f[2]) > f[1] + 0.004: f[4] += dt * 60.0   # the next wave takes it
		if f[4] > 50.0:
			pr.erase(f)
			continue
		var x := Vector3(cos(f[3]), 0, -sin(f[3])) * 0.085
		var z := Vector3(sin(f[3]), 0, cos(f[3])) * 0.165
		x.y = x.x * f[5] + x.z * f[6]
		z.y = z.x * f[5] + z.z * f[6]
		prints.set_instance_transform(n, Transform3D(x, Vector3.UP, z, Vector3(f[0], f[1] + 0.014, f[2])))
		prints.set_instance_custom_data(n, Color(minf(1.0, (50.0 - f[4]) / 12.0), 0, 0, 0))
		n += 1
	prints.visible_instance_count = n

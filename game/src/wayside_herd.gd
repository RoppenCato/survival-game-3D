class_name WaysideHerd
extends RefCounted
## The beasts with those who are met in the wild (src/wayside.gd; `herd` in src/wayside_of.gd): the farm's own beasts (src/beasts.gd), there only while whoever keeps them is. They graze by themselves, each about a
## place of its own; that place wanders, so that the herd drifts over the hill and she after it. When she goes home they go with her. Nobody can hurt them, as no beast of a farm.

const DRIFTS := [22.0, 44.0]      ## so many seconds one of them eats before it has a place a little further on
const GOES := 1.9                 ## of an evening its place is so far behind her, times its number's root

var m: Wayside.Meet
var K_: Array                     ## [what, how many, how far each goes about its own place, how far from the middle that is at the most, at the least]
var L: Array[Foe] = []
var _t: PackedFloat32Array = []
var _way := 0.0                   ## which way the herd is drifting

func comes(meet: Wayside.Meet) -> void:
	m = meet
	K_ = m.K.herd
	var K := K_
	_way = randf() * TAU
	for i in int(K[1]):
		var p := _spot(sqrt((i + 0.6) / K[1]) * K[3] * 0.85, i * 2.4 + _way)
		var b := Beasts.make(K[0], p.x, p.y, {"once": true, "den": [[p.x, p.y]], "home": K[2]})
		b.yaw = randf() * TAU
		if K[0] == "reindeer":      # they are of their own sizes; the white one goes first
			if i == 0: (b.fig.parts.body as MeshInstance3D).set_instance_shader_parameter("flash", 0.56)      # pale all over, for good
		elif i == 0: b.size = 1.14      # everybody does what Queen wants
		else: b.size = randf_range(0.86, 1.0)
		L.append(b)
		_t.append(randf_range(4.0, DRIFTS[1]))

func gone() -> void:
	for b in L: if is_instance_valid(b): Beasts.gone(b)
	L.clear()
	_t.clear()

func tick(dt: float) -> void:
	if m.goes > 0.0 and m.souls:      # down again: they go after her, and she waits for none of them
		var q := m.souls[0]
		for i in L.size():
			var by := Vector2(q.x, q.z) - Vector2(sin(q.yaw), cos(q.yaw)) * (1.6 + GOES * sqrt(i)) + Vector2.from_angle(i * 2.4) * (0.9 + 0.35 * i)
			_belongs(L[i], by, 1.2)
			L[i].bound = Vector2(L[i].p.x, L[i].p.z).distance_to(by) > 2.2
		return
	for i in L.size():
		_t[i] -= dt
		if _t[i] > 0.0: continue
		_t[i] = randf_range(DRIFTS[0], DRIFTS[1])
		if i == 0: _way += randf_range(-0.9, 0.9)      # where Queen goes they go
		var to := Vector2(L[i].hx, L[i].hz) + Vector2.from_angle(_way + randf_range(-0.7, 0.7)) * randf_range(1.5, 4.0)
		var mid := Vector2(m.at.x, m.at.z)
		if to.distance_to(mid) > m.K.herd[3]: to = mid + (to - mid).normalized().rotated(randf_range(-1.4, 1.4)) * m.K.herd[3] * randf_range(0.3, 0.8)
		if _good(to): _belongs(L[i], to, m.K.herd[2])

static func _belongs(b: Foe, p: Vector2, r: float) -> void:
	b.hx = p.x
	b.hz = p.y
	b.roam = r

## Ground a beast would stand on, so far from the middle and that way round, or the nearest that is.
func _spot(far: float, a: float) -> Vector2:
	if K_.size() > 4: far = maxf(far, K_[4] + 0.4)
	for turn in 8:
		var p := Vector2(m.at.x, m.at.z) + Vector2.from_angle(a + turn * 0.7) * far
		if _good(p): return p
	return Vector2(m.at.x, m.at.z)

func _good(p: Vector2) -> bool:
	if K_.size() > 4 and p.distance_to(Vector2(m.at.x, m.at.z)) < K_[4]: return false      # not in her lap, nor in the pot
	return Land.normal(p.x, p.y).y > 0.82 and Land.height(p.x, p.y) > 0.8 and WaysideSets._free(p, 0.5)

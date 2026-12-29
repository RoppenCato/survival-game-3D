class_name TrollStone
extends Node3D
## A stone a troll has thrown: it turns in the air, comes down where it was meant, breaks, and strikes whoever is there. Beasts.tick steps them all.

static var all: Array[TrollStone] = []

var m: MeshInstance3D
var v := Vector3.ZERO
var by: Troll
var kind := ""
var dmg := 0.0
var A := {}
var spin := Vector3(3, 1, 2)
var t := 0.0
const DROP := 12.0

static func throw(b: Troll, stone: MeshInstance3D, to: Vector3, dmg_: float, blow: Dictionary) -> void:
	var s := TrollStone.new()
	var from := stone.global_position
	s.by = b
	s.kind = b.k
	s.dmg = dmg_
	s.A = blow
	s.m = stone
	Beasts.it.add_child(s)
	s.global_position = from
	stone.top_level = false
	stone.reparent(s)
	stone.position = Vector3.ZERO
	var l := Vector2(to.x - from.x, to.z - from.z).length()
	var secs := clampf(l / 15.0, 0.35, 1.5)
	s.v = Vector3((to.x - from.x) / secs, (to.y - from.y) / secs + DROP * 0.5 * secs, (to.z - from.z) / secs)
	all.append(s)

static func tick(dt: float) -> void:
	for i in range(all.size() - 1, -1, -1):
		if is_instance_valid(all[i]) and not all[i].is_queued_for_deletion(): all[i]._step(dt)
		else: all.remove_at(i)

func _step(dt: float) -> void:
	t += dt
	var was := global_position
	v.y -= DROP * dt
	global_position += v * dt
	m.rotate(spin.normalized(), spin.length() * dt)
	var h: Hero = Main.it.hero
	var p := global_position
	var his := is_instance_valid(by)
	if dmg > 0.0 and his and h.dash.is_empty() and not h.down:
		var c := Geometry3D.get_closest_points_between_segments(was, p, h.p + Vector3(0, 0.3, 0), h.p + Vector3(0, 1.6, 0))
		if c[0].distance_to(c[1]) < 0.62:
			Fight.struck(dmg, by, A)
			_breaks(c[0])
			return
	var g: float = by.ground(p.x, p.z) if his else Land.height(p.x, p.z)
	if p.y <= g + 0.15:
		if dmg > 0.0 and his and h.p.distance_to(p) < 1.5: Fight.struck(dmg * 0.6, by, A)
		_breaks(Vector3(p.x, g + 0.1, p.z))
	elif t > 5.0 or his and by.under_rock and t > 0.1 and Cave.rock(p.x, p.y, p.z): _breaks(p)

func _breaks(at: Vector3) -> void:
	Bits.burst("stone", at, 18, 0.35, 1.3)
	if dmg > 0.0: Trolls.thump(at, 0.7)
	Trolls.say(kind, "crack", at, 1.2)
	queue_free()

class_name TrollChild
extends Node3D
## Harung, a troll child as high as a man's belt (docs/state/trolls.md): plays by himself, runs and hides as soon as somebody comes near, and then looks out to see who it was. Whoever stands quite still
## a while and holds no flame is looked at from nearer and nearer. The third time he dares come all the way, lays down a milk tooth and is off. Nobody can do him harm. Every number is mine.

const SHY := 6.5               ## so near nobody comes before he runs
const DARES := 3               ## how many times he comes nearer before he has a gift

static var all: Array[TrollChild] = []

var q := {}                    ## as Folk's own rows have it: x, y, z, yaw, fig
var home := Vector3.ZERO
var hides: Array = []          ## places to run to: behind a stone, a log, his mother
var ground: Callable
var st := "play"               ## play, run, hide, peek, dare, gift
var t := 1.0
var to := Vector3.ZERO
var brave := 0
var gift := ""                 ## under what name in Play.S it is kept that he has given it; "" and he never does
var rng := RandomNumberGenerator.new()
var _still := 0.0
var _stuck := 0.0
var _clip := "idle"

## Set one out. hides: at least two places, three metres and more from where he plays. o.within: the node he belongs to, and goes with (a cave's room).
static func make(at: Vector3, hides_: Array, o := {}) -> TrollChild:
	var c := TrollChild.new()
	c.home = at
	c.to = at
	c.hides = hides_
	for k: String in o: if k != "within": c.set(k, o[k])
	if not c.ground.is_valid(): c.ground = func(x: float, z: float) -> float: return Cave.stands(x, z) if x > Land.UNDER else Land.height(x, z)
	c.rng.seed = int(at.x * 31.0 + at.z)
	c.q = {"x": at.x, "y": c.ground.call(at.x, at.z), "z": at.z, "yaw": c.rng.randf() * TAU, "fig": Trolls.person("harung")}
	c.add_child(c.q.fig)
	(o.get("within", Beasts.it) as Node).add_child(c)
	all.append(c)
	return c

static func tick(dt: float) -> void:
	for i in range(all.size() - 1, -1, -1):
		if is_instance_valid(all[i]) and not all[i].is_queued_for_deletion(): all[i]._step(dt)
		else: all.remove_at(i)

func _step(dt: float) -> void:
	var h: Hero = Main.it.hero
	var me := Vector3(q.x, q.y, q.z)
	to.y = q.y      # how far on the ground, not up and down
	var d := Vector2(h.p.x - q.x, h.p.z - q.z).length()
	var near: bool = d < 60.0 and absf(h.p.y - q.y) < 12.0
	(q.fig as Fig).visible = near
	if not near: return
	t -= dt
	_still = _still + dt if h.v.length() < 0.25 and not Fight.torch_lit() else 0.0
	var v := 0.0
	var clip := ""
	var look_: Variant = null
	match st:
		"play":
			if d < SHY and absf(h.p.y - q.y) < 3.0: _runs(h)
			elif me.distance_to(to) > 0.4: v = 0.9
			elif t < 0.0:
				t = 1.5 + rng.randf() * 4.0
				var a := rng.randf() * TAU
				to = home + Vector3(sin(a), 0, cos(a)) * rng.randf() * 2.2
				_clip = "sit" if rng.randf() < 0.4 else "idle"
			else: clip = _clip
		"run":
			if me.distance_to(to) > 0.35: v = 3.4
			else:
				st = "hide"
				t = 2.5 + rng.randf() * 2.5
		"hide":
			clip = "hide"
			if d < 2.6: _runs(h)
			elif t < 0.0:
				st = "peek"
				t = 3.0 + rng.randf() * 3.0
				Snd.at("tussar_young", me + Vector3(0, 1.0, 0), 0.4, 1.2)
		"peek":
			clip = "peek"
			look_ = h.p
			if d < 2.6 or h.v.length() > 5.0 and d < 7.0: _runs(h)
			elif _still > 3.5 and d < 14.0:
				st = "dare"
				brave += 1
				var u := (Vector3(q.x, 0, q.z) - Vector3(h.p.x, 0, h.p.z)).normalized()
				var off: float = 1.5 if brave >= DARES and _has() else [4.6, 3.4, 2.8][mini(brave - 1, 2)]
				to = Vector3(h.p.x, 0, h.p.z) + u * off
				t = 9.0
			elif t < 0.0 and d > SHY + 3.0:
				st = "play"
				to = home
		"dare":
			look_ = h.p
			if _still < 0.1 and t < 8.8: _runs(h)      # he moved
			elif me.distance_to(to) > 0.3: v = 0.75
			elif d < 1.9 and _has(): _gives(h)
			else:
				clip = "idle"
				if t < 4.0: _runs(h, false)
	if v > 0.0:
		var way := Vector3(to.x - q.x, 0, to.z - q.z)
		q.yaw = rotate_toward(q.yaw, atan2(way.x, way.z), dt * (9.0 if v > 2.0 else 4.0))
		var s := minf(v * dt, way.length())
		var n := Vector3(q.x + sin(q.yaw) * s, 0, q.z + cos(q.yaw) * s)
		for e: Array in Things.near(n.x, n.z):      # round what stands there
			var by := Vector2(n.x - e[0], n.z - e[1])
			if by.length() > e[2] + 0.28 or q.y > e[3] - 0.2 or q.y + 1.0 < e[4]: continue
			by = by.normalized() if by.length() > 0.001 else Vector2(1, 0)
			n.x = e[0] + (by.x - by.y * 0.3) * (e[2] + 0.29)
			n.z = e[1] + (by.y + by.x * 0.3) * (e[2] + 0.29)
		n.y = ground.call(n.x, n.z)
		_stuck = _stuck + dt if Vector2(n.x - q.x, n.z - q.z).dot(Vector2(sin(q.yaw), cos(q.yaw))) < s * 0.3 else 0.0
		if absf(n.y - q.y) < 0.7 and _stuck < 0.7:
			q.x = n.x
			q.y = n.y
			q.z = n.z
		else:      # no way on: here will do
			to = Vector3(q.x, q.y, q.z)
			_stuck = 0.0
	elif look_ != null: q.yaw = lerp_angle(q.yaw, atan2(h.p.x - q.x, h.p.z - q.z), 1.0 - exp(-4.0 * dt))
	Man.worker(q, dt, h, {"v": v, "clip": clip, "who": look_, "far": d > 30.0})

## Off, to the hiding place that is farthest from him and not the one he sits in.
func _runs(h: Hero, afraid := true) -> void:
	st = "run"
	var best := -INF
	for a: Vector3 in hides:
		var off := Vector2(a.x - h.p.x, a.z - h.p.z).length()
		var far := Vector2(a.x - q.x, a.z - q.z).length()
		if far > 1.0 and off - far * 0.3 > best:
			best = off - far * 0.3
			to = a
	Snd.at("tussar_young", Vector3(q.x, q.y + 1.0, q.z), 0.8 if afraid else 0.5, 1.3)

func _has() -> bool: return gift != "" and not Play.S.get_or_add("c2", {}).has(gift)

func _gives(h: Hero) -> void:
	Play.S.get_or_add("c2", {})[gift] = 1
	Lying.add("trollTooth", 1, Vector3(q.x, q.y, q.z).lerp(h.p, 0.5))
	Snd.at("tussar_young", Vector3(q.x, q.y + 1.0, q.z), 0.8, 1.05)
	_runs(h, false)

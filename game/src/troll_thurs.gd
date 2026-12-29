class_name TrollThurs
extends Troll
## The rime-thurs (docs/state/trolls.md): ten metres of him. By day he lies drawn up on his knees with the snow on his back, and is a hill; at dusk he rises, shakes it off and goes his round. He lets a man be who keeps out of
## his way. Whoever can hold him in a fight until the sun comes has a stone.

var walks: Array = []          ## what a maker of places may say: the places his round goes by, [[x, z], ...]
var asleep := false            ## and that he stays a hill
var _next := 0
var _rime := 0.0
var _told := false
var _shed := 0.0
var _under := 0                 ## how many times running he has struck at one who stands at his feet

func put(at_x: float, at_z: float) -> void:
	super(at_x, at_z)
	if asleep or _day() > 0.05: _hill()

func _hill() -> void:
	st = "hill"
	t = 2.0 + rng.randf() * 3.0
	_rime = 1.0
	_play("hill")
	if not stone:
		var c := _ahead(1.6)
		stone = [c.x, c.z, 3.0, p.y + 4.2, p.y - 1.0, "thurshill"]
		Things.solid(stone)

func _day() -> float: return daylight()

func dress_up() -> void:
	super()
	if st == "hill": _play("hill")
	_frost()

## How much of a fight it is still: the sun makes a stone only of him who has no time to lie down.
func _daylight(dt: float) -> void:
	if st in ["hill", "lies", "up"]: return
	if calm():
		if _day() > 0.05 and v < 0.4: _lies()
		return
	super(dt)

func _lies() -> void:
	st = "lies"
	t = fig.span("down")
	v = 0.0
	_play("down")
	_say("idle")

func _mind(dt: float, h: Hero) -> Array:
	match st:
		"hill":
			_breath -= dt
			if _breath < 0.0:
				_breath = 9.0 + rng.randf() * 14.0
				if d < 45.0: _say("idle", 0.5, 0.85)
			if not asleep and not dummy and t < 0.0 and _day() < 0.02:
				st = "up"
				t = fig.span("up")
				_shed = 0.9
				_play("up")
				_say("idle", 1.2)
				Things.drop_solid(stone)
				stone = []
			return [0.0, yaw, 0.0]
		"up":
			_sheds(dt)
			if t < 0.0:
				st = "graze"
				t = 1.5
			return [0.0, yaw, 0.0]
		"lies":
			_rime = minf(1.0, _rime + dt * 0.12)
			_frost()
			if t < 0.0: _hill()
			return [0.0, yaw, 0.0]
		"stride":      # tired of him who keeps between his feet, he walks out over him and turns: now there is room for the pine
			if t < 0.0 or v < 0.3 and t < 1.6:
				_close()
				cd = 0.0
			return [K.run, yaw, 0.12]
		"close":
			if _under >= 3 and d < 5.0 and not h.down:
				_under = 0
				st = "stride"
				t = 2.2
				_say("idle", 1.0)
				return [K.run, yaw, 0.12]
	if not _told and calm() and v > 0.8 and d < 170.0 and _in_view():
		_told = true
		Play.did("seen:thurs")
	if _rime > 0.0:
		_rime = maxf(0.0, _rime - dt * 0.2)
		_frost()
	return super(dt, h)

func _wind(b: Dictionary) -> void:
	super(b)
	_under = _under + 1 if b.n in ["stamp", "swat", "heel"] else 0

func _in_view() -> bool:
	var cam: Camera3D = Main.it.cam
	return (p + Vector3(0, 7, 0) - cam.global_position).normalized().dot(-cam.global_basis.z) > 0.72

## What has lain on him goes off in sheets as he comes up.
func _sheds(dt: float) -> void:
	_shed -= dt
	_rime = clampf(t / fig.span("up") * 1.2, 0.0, 1.0)
	_frost()
	if _shed > 0.0: return
	var late := t < 1.8
	_shed = 0.12 if late else 0.30
	for n: String in ["chest", "armL", "armR", "head"]:
		var at := fig.bone(n).origin + Vector3(rng.randf_range(-1, 1), 1.0, rng.randf_range(-1, 1))
		Dust.puff(at, Vector3(rng.randf_range(-1, 1), -1.5, rng.randf_range(-1, 1)), 2.6 if late else 1.8, true)
	if late: return
	Trolls.say(k, "grunt", p + Vector3(0, 4, 0), 0.7, rng.randf_range(0.9, 1.1))

func _frost() -> void:
	if fig == null: return
	for m: MeshInstance3D in fig.parts.values(): m.set_instance_shader_parameter("rime", _rime)

## His round: from place to place, and he stands a while at each.
func _idle_about(dt: float) -> Array:
	if walks.is_empty() or st == "leave": return super(dt)
	_breath -= dt
	if _breath < 0.0:
		_breath = 12.0 + rng.randf() * 16.0
		_say("idle", 1.0)
	if t > 0.0 and go == 0.0: return [0.0, yaw, 0.0]
	go = 1.0
	var q: Array = walks[_next % walks.size()]
	var to := Vector2(q[0] - p.x, q[1] - p.z)
	hx = p.x
	hz = p.z
	if to.length() < 4.0:
		_next += 1
		go = 0.0
		t = 6.0 + rng.randf() * 10.0
		if rng.randf() < 0.6: _play("idle_look")
		return [0.0, yaw, 0.0]
	var way := atan2(to.x, to.y)
	return [K.walk * smoothstep(1.2, 0.3, absf(angle_difference(yaw, way))), way, K.turn * 0.7]

func hurt(dmg: float, where: Variant, hard := 1.0, o := {}) -> String:
	if st in ["hill", "lies", "up"]:      # ice and rime a yard thick: it rings, and he sleeps on
		Bits.burst("stone", _struck_at if now - _found < 0.03 else p + Vector3(0, 2, 0), 5, 0.1, 0.6)
		Trolls.say(k, "grunt", p + Vector3(0, 2, 0), 0.6, 1.2)
		return ""
	return super(dmg, where, hard, o)

func bal_up(n: float) -> bool: return false if st in ["hill", "lies", "up"] else super(n)
func stagger(s := 1.7) -> void:
	if not st in ["hill", "lies", "up"]: super(s)

func awake() -> bool: return alive and not calm()
func calm() -> bool: return st in ["graze", "leave", "hill", "lies", "up"]

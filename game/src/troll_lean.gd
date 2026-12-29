class_name TrollLean
extends Troll
## The lean one, the jutul (docs/state/trolls.md). He stands among the dripstone and is one of them, for as long as somebody looks. Whoever turns his back hears one long step. He knows what a torch is for: he puts it out
## between two fingers, goes off into the dark well pleased, and stands there as stone somewhere else.
## His own ways, beside Troll's: still (he stands; unseen he comes nearer), slip (off into the dark).

var hunting := false            ## he has marked him, and comes nearer whenever nobody looks
var _watched := 0.0
var _alone := 0.0               ## how long nobody has looked
var _slips := 0
var _off_to := 0.0
var _went := -9.0
var _grey := 0.0                ## how much a stone he looks

func put(at_x: float, at_z: float) -> void:
	super(at_x, at_z)
	_slips = 0
	hunting = false
	_stands_still()

func _stands_still() -> void:
	st = "still"
	a = {}
	v = 0.0
	_watched = 0.0
	_alone = 0.0
	_show_one = ""

func calm() -> bool: return st in ["still", "graze", "leave"]
func _torch() -> bool: return false      # a flame does not keep him off: he comes for it
func awake() -> bool: return alive and not calm()

## Whether he is before the hero's eyes, near enough and in light enough to be seen.
func _looked_at() -> bool:
	if d > (26.0 if Fight.torch_lit() or not under_rock else 9.0): return false
	var cam: Camera3D = Main.it.cam
	var to := p + Vector3(0, K.tall * 0.65, 0) - cam.global_position
	if to.normalized().dot(-cam.global_basis.z) < 0.80: return false
	return not under_rock or TrollCrawler.meets(cam.global_position, to.normalized(), to.length() - 0.8) == null

func _mind(dt: float, h: Hero) -> Array:
	var aw := atan2(h.p.x - p.x, h.p.z - p.z)
	match st:
		"rouse":
			if t < 0.0 and not roared and _slips > 0: roared = true      # he has shown him that face already
		"graze", "leave": _stands_still()
		"slip":
			if t < 0.0 or v < 0.2 and t < 1.6:
				hunting = true
				_stands_still()
				return [0.0, yaw, 0.0]
			return [K.run, _off_to, K.turn * 2.0]
		"away":
			if t < 0.0 or v < 0.2 and t < 0.7:
				_close()
				cd = 0.0
			return [K.run * 1.15, _off_to, K.turn * 2.4]
	if st != "still": return super(dt, h)
	if dummy or Beasts.at_peace() or h.down: return [0.0, yaw, 0.0]
	if hunting and d > 34.0: hunting = false
	var seen := _looked_at()
	_watched = _watched + dt if seen else maxf(0.0, _watched - dt * 0.3)
	_alone = 0.0 if seen else _alone + dt
	if not hunting and d < (see if see > 0.0 else K.see) and absf(h.p.y - p.y) < 5.0: hunting = true
	if not hunting: return [0.0, yaw, 0.0]
	if d < 2.4 or seen and (d < 6.0 and _watched > 1.1 or d < 16.0 and _watched > 5.0): return _wakes(aw)
	if seen or _alone < 0.35: return [0.0, yaw, 0.0]
	_breath -= dt
	if _breath < 0.0:
		_breath = 4.0 + rng.randf() * 5.0
		if d < 20.0: _say("idle", 0.6)
	if d < 4.0: return _wakes(aw, true)
	var way := aw
	if under_rock and d > 5.0:
		var c: Variant = Cave.way(p.x, p.z)
		if c is float: way = c
	return [K.walk * 1.25 * smoothstep(1.3, 0.4, absf(angle_difference(yaw, way))), way, K.turn]

## No use in being a stone any longer. Behind his back there is no show made of it.
func _wakes(aw: float, behind := false) -> Array:
	st = "rouse"
	hunting = true
	t = 0.25 if behind or _slips > 0 else fig.span("notice") - 0.1 if fig else 1.0
	if behind: roared = true
	elif _slips == 0: _play("notice")
	_say("grunt", 0.8)
	if not behind: _say("notice", 0.9)
	wake()
	return [0.0, aw, K.turn * 0.4]

func _choose(away: float) -> Dictionary:
	if Fight.torch_lit():
		var b := _blow_named("snuff")
		if ready_at.get("snuff", 0.0) < now:
			if d < b.from and d > b.least and away < b.off: return b
			if d > b.from and _slips < 3: return {}      # the flame first: he throws nothing on the way to it
	return super(away)

func _strikes(h: Hero) -> Array:
	if a.how == "snuff" and not did and a.end - t >= a.hits:
		did = true
		_snuffs(h)
	return super(h)

## Two long fingers round the flame.
func _snuffs(h: Hero) -> void:
	var there := absf(angle_difference(yaw, atan2(h.p.x - p.x, h.p.z - p.z)))
	if h.dash and d < a.reach + 1.0:
		Fight.slipped(self)
		return
	if not Fight.torch_lit() or d > a.reach or there > a.arc or h.down: return
	Trolls.say(k, "snuff", h.p + Vector3(0, 1.4, 0))
	Bits.burst("spark", h.lamp.global_position, 14, 0.15, 0.9)
	if Play.S.torch_on: Play.S.torch_on = false
	else: Play.S.away = true
	Play.wear()
	UI.dirty()
	if _slips < 3: t = minf(t, 0.55)

func _show(dt: float) -> void:
	# done with the flame: off he goes, and laughs where one cannot see him
	if st == "rest" and a.get("how") == "snuff" and not Fight.torch_lit() and _slips < 3: _goes_off()
	var stone_: bool = st == "still"
	var g := move_toward(_grey, 1.0 if stone_ else 0.0, dt * (0.8 if stone_ else 1.4))
	if g != _grey and turned == 0.0 and fig:
		_grey = g
		for m: MeshInstance3D in fig.parts.values(): m.set_instance_shader_parameter("stone", g * 0.42)
	super(0.0001 if stone_ and v < 0.05 and _alone < 0.3 and _show_one == "" and _watched > 0.15 else dt)      # looked at he stops as he is, in the middle of a step

func _at_rest() -> String: return "still" if st == "still" else "idle"

func _goes_off() -> void:
	_slips += 1
	st = "slip"
	a = {}
	var aw := atan2(p.x - him.p.x, p.z - him.p.z)
	var best := -1.0
	for i in 9:
		var w := aw + (i - 4) * 0.42
		var far := 0.0
		while far < 11.0:
			var q := p + Vector3(sin(w), 0, cos(w)) * (far + 1.0)
			if under_rock and Cave._wide_at(q.x, q.z) < K.wide * 1.3 or absf(ground(q.x, q.z) - p.y) > 2.2: break
			far += 1.0
		var worth := far + rng.randf() * 3.0
		if worth > best:
			best = worth
			_off_to = w
	t = 1.9 + rng.randf() * 0.9
	_say("roar", 0.9 if _slips else 0.6)

func hurt(dmg: float, where: Variant, hard := 1.0, o := {}) -> String:
	if st == "slip": st = "close"
	var how := super(dmg, where, hard, o)
	if how == "hit" and st in ["rouse", "roar", "close", "rest"] and d < 4.5 and now - _went > 5.0 and rng.randf() < 0.6:      # he does not stand and be cut: three long steps, and a stone from there
		_went = now
		_goes_off()
		_slips -= 1
		st = "away"
		t = 1.7
	return how

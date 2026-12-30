class_name Troll
extends Foe
## One troll that fights (docs/state/trolls.md). What each kind is stands in Trolls.KIND. He is no man grown large: he turns slowly and in steps, shows every blow long before it falls, and strikes the ground. Close under him
## one is safe from his arms, and not from his feet. His legs can be hurt until he goes down on a knee, and then his head is within reach. Daylight makes a stone of him, for good.

var body: TrollBody
var under: Variant = null       ## how high the ground is, where it is not the land's own
var under_rock := false
var turned := 0.0               ## how far he is a stone
var sunk := 0.0                 ## how long the day has been on him
var knees := 0.0                ## what his legs have taken since he was last down
var knee_most := 120.0
var ready_at := {}              ## when he may do each blow again
var now := 0.0
var clip := "idle"
var ct := 0.0                   ## seconds into it
var has := false                ## he holds the hero in his hand
var roared := false
var looted := false
var part := ""                  ## what the last blow at him found
var part_k := 1.0
var _found := -1.0              ## and when that was: what a look along the bow finds is not what a fist hits a moment later
var last_n := ""
var stone: Array = []           ## what stands in one's way when he has become a stone
var _struck_at := Vector3.ZERO
var _in_hand: MeshInstance3D    ## the stone he is about to throw
var _swept := false
var _yaw_v := 0.0
var _show_one := ""
var _breath := 3.0
var _down_thud := 0.0
var _thudded := false

func put(at_x: float, at_z: float) -> void:
	super(at_x, at_z)
	knee_most = K.get("knees", 1e9)
	knees = 0.0
	turned = 0.0
	sunk = 0.0
	roared = false
	has = false
	_flat = 0.0
	_thudded = false
	_show_one = ""
	clip = "idle"
	under_rock = at_x > Land.UNDER
	p.y = ground(at_x, at_z)
	position = p
	_drawn = p.y
	if stone:
		Things.drop_solid(stone)
		stone = []
	if body: body.loose()

func ground(x_: float, z_: float) -> float:
	if under is Callable: return under.call(x_, z_)
	if under_rock: return Cave.stands(x_, z_)
	return Frost.bed(x_, z_)

## Beasts.dress: his figure.
func dress_up() -> void:
	fig = Trolls.dress(Fig.beast("troll_" + k))
	body = TrollBody.new(fig, K.has("hands"))
	body.under = ground
	body.slow = K.get("slow", 1.0)
	body.stepped = _stepped

# ---------------------------------------------------------------- one frame

func tick(dt: float) -> void:
	now += dt
	var h: Hero = Main.it.hero
	him = h
	d = Vector2(h.p.x - p.x, h.p.z - p.z).length()
	td = d
	t -= dt
	open -= dt
	flash -= Fight.real
	grudge -= dt
	bal_t += dt
	if bal_t > 1.5: bal = maxf(0.0, bal - 12.0 * dt)
	if glint > 0.0:
		glint -= dt
		if glint <= 0.0 and st == "wind": Edge.glint(tip(), true)
	if st == "dead":
		gone += dt
		if not keep and gone > (420.0 if d < 60.0 else 240.0): Beasts.bury(self)
		else: _show(dt)
		return
	if st == "stone":
		_harden(dt)
		return
	_daylight(dt)
	if fire > 0.0: _burning(dt)
	if st == "stone" or not alive: return
	var m := _mind(dt, h)
	if off: return
	v = Hero.toward(v, m[0], 5.0 if m[0] > v else 9.0, dt)
	# he turns with his whole weight: slow to begin, slow to end
	var left := angle_difference(yaw, m[1])
	var most_: float = m[2]
	_yaw_v = move_toward(_yaw_v, clampf(left * 3.2, -most_, most_), dt * maxf(most_, 0.8) * 4.0)
	yaw += _yaw_v * dt
	_go(dt)
	if has: _carry_him(h, dt)
	_show(dt)

func _torch() -> bool: return Fight.torch_lit() and d < 6.5

## [how fast, which way, how fast he may turn]
func _mind(dt: float, h: Hero) -> Array:
	var aw := atan2(h.p.x - p.x, h.p.z - p.z)
	var away := absf(angle_difference(yaw, aw))
	var turn: float = K.turn
	if dummy and not st in ["wind", "strike", "down"]: return [0.0, yaw, 0.0]
	match st:
		"graze", "leave":
			if _aware(h): return [0.0, aw, turn * 0.6]
			return _idle_about(dt)
		"rouse":
			if t < 0.0:
				if roared: _close()
				else:
					roared = true
					_play("roar")
					st = "roar"
					t = fig.span("roar")
					_say("roar", 1.2)
			return [0.0, aw, turn * 0.6]
		"roar":
			if t < 0.0: _close()
			return [0.0, aw, turn * 0.3]
		"wind":
			var u := 1.0 - t / wt
			if a.how == "lob" and _in_hand == null and wt - t > K.get("tears", 0.95): _tear_up()
			if t <= 0.0:
				st = "strike"
				t += a.dur
				_say("throw" if a.how == "lob" else "swing")
			return [0.0, aw, K.aim * (1.0 - smoothstep(0.62, 0.92, u))]      # the last of it he can no longer turn after one
		"strike": return _strikes(h)
		"rest":
			if t < 0.0: _close()
			return [0.0, aw, turn * 0.35 if open <= 0.0 else 0.0]
		"down": return _is_down(dt)
		"hold":
			if t <= 0.0:
				_throws_him(h)
				st = "rest"
				t = 1.2
			return [0.0, yaw, 0.0]
	# he comes on
	if h.down or Beasts.at_peace() and d > 3.0 or Vector2(p.x - hx, p.z - hz).length() > leash and d > 8.0:
		st = "leave"
		t = 4.0
		return [0.0, yaw, turn]
	cd -= dt
	if cd <= 0.0 and h.p.y - p.y < 2.6:
		var b := _choose(away)
		if b:
			_wind(b)
			return [0.0, aw, K.aim]
	var pace_ := 0.0
	var way := aw
	var near: float = K.get("stand", 3.2)      # so near him he stops
	if d > (near * 0.78 if v > 0.1 else near):
		pace_ = K.run if d > near * 2.8 or v > K.walk * 1.5 and d > near * 1.7 else K.walk * (1.25 if d > near * 1.56 else 1.0)
		if under_rock and d > 5.0:
			var c: Variant = Cave.way(p.x, p.z)
			if c is float: way = c
	if _torch() and d < 4.2 and K.get("fire", 0.0) > 0.0: pace_ = 0.0      # he does not like it before his face
	pace_ *= smoothstep(1.5, 0.5, absf(angle_difference(yaw, way)))      # he turns first, and then goes
	return [pace_, way, turn * (1.0 if v < 2.5 else 0.7)]

## Whether he has become aware of the hero, and what he does about it.
func _aware(h: Hero) -> bool:
	if Beasts.at_peace() or h.down or absf(h.p.y - p.y) > 6.0 or see == 0.0: return false
	var far: float = minf(see if see > 0.0 else K.see, Beasts.heard() * 1.3 + 3.0)
	if Fight.torch_lit(): far = maxf(far, minf(K.see, 13.0))
	if d > far and (grudge <= 0.0 or d > 60.0): return false
	st = "rouse"
	t = fig.span("notice") - 0.1
	_play("notice")
	_say("notice")
	wake()
	return true

func _idle_about(dt: float) -> Array:
	if t < 0.0:
		go = 0.0 if rng.randf() < 0.6 else 1.0
		t = 4.0 + rng.randf() * 7.0
		want = atan2(hx - p.x, hz - p.z) if Vector2(p.x - hx, p.z - hz).length() > roam else rng.randf() * TAU
		if go == 0.0 and rng.randf() < 0.5: _play("idle_look")
	_breath -= dt
	if _breath < 0.0:
		_breath = 5.0 + rng.randf() * 6.0
		if d < 26.0: _say("idle", 0.8)
	if go > 0.0 and _show_one == "idle_look": _show_one = ""
	if st == "leave" and Vector2(p.x - hx, p.z - hz).length() > maxf(3.0, roam): return [K.walk, atan2(hx - p.x, hz - p.z), K.turn * 0.7]
	st = "graze"
	return [go * K.walk * 0.8 * smoothstep(1.2, 0.4, absf(angle_difference(yaw, want))), want if go > 0.0 else yaw, K.turn * 0.5]

func _close() -> void:
	st = "close"
	cd = lerpf(K.wait[0], K.wait[1], rng.randf()) * wk * (1.5 if _torch() else 1.0)
	a = {}

## The blow he does from here, by how gladly he does each.
func _choose(away: float) -> Dictionary:
	var L := []
	var sum := 0.0
	for b: Dictionary in K.atk:
		if b.w <= 0.0 or d > b.from or d < b.least or away > b.off or away < b.get("behind", 0.0) or ready_at.get(b.n, 0.0) > now: continue
		if b.how == "lob" and under_rock and Cave.rock(p.x, p.y + K.tall + 2.0, p.z): continue
		var w: float = b.w * (0.4 if b.n == last_n else 1.0)
		L.append([b, w])
		sum += w
	if L.is_empty(): return {}
	var q := rng.randf() * sum
	for e: Array in L:
		q -= e[1]
		if q <= 0.0: return e[0]
	return L[-1][0]

func _wind(b: Dictionary) -> void:
	a = b
	last_n = b.n
	if b.cd: ready_at[b.n] = now + b.cd
	st = "wind"
	wt = b.wind
	t = b.wind
	did = false
	_swept = false
	stroke = {"by": b.n}
	_play(b.n)
	glint = 0.0 if b.has("crush") else 0.12
	_say("tell")

func _strikes(h: Hero) -> Array:
	var s: float = a.end - t
	if a.how == "sweep": _sweeps(h, s)
	elif not did and s >= a.hits:
		did = true
		match a.how:
			"spot": _comes_down(h)
			"grab": _grabs(h)
			"bite": _bites(h)
			"lob": _lets_fly(h)
	if st == "strike" and t <= 0.0:
		if a.has("then") and d < 4.4 and not h.down and rng.randf() < 0.65: _wind(_blow_named(a.then))
		else:
			st = "rest"
			t = a.rest * wk
	return [0.0, yaw, 0.0]

func _blow_named(n: String) -> Dictionary:
	for b: Dictionary in K.atk:
		if b.n == n: return b
	return K.atk[0]

func _ahead(far: float, aside := 0.0) -> Vector3:
	var q := p + Vector3(sin(yaw), 0, cos(yaw)) * far + Vector3(cos(yaw), 0, -sin(yaw)) * aside
	q.y = ground(q.x, q.z)
	return q

func _say(what: String, loud := 1.0, rate := 1.0) -> void:
	Trolls.say(k, what, p + Vector3(0, K.tall, 0), loud, rate)

## Something comes down on the ground before him.
func _comes_down(h: Hero) -> void:
	var c := _ahead(a.at, a.get("side", 0.0))
	if a.has("long"):      # a whole tree comes down: it strikes all along itself
		var e := _ahead(a.at + a.long, a.get("side", 0.0))
		for i in 4: Trolls.thump(c.lerp(e, i / 3.0) + Vector3(0, 0.08, 0), a.get("big", 1.0) * 0.8)
		var q := Geometry3D.get_closest_point_to_segment(h.p, c, e)
		c = q
	else: Trolls.thump(c + Vector3(0, 0.08, 0), a.get("big", 1.0))
	Trolls.say(k, "slam", c, 0.8 if a.n == "stamp" else 1.0)
	var far := Vector2(h.p.x - c.x, h.p.z - c.z).length()
	if h.p.y - c.y > 1.3: return
	if far < a.wide + 0.3: Fight.struck(K.dmg * a.d * dm, self, a)
	elif far < a.wide + 1.7:
		if h.dash: Fight.slipped(self)
		elif h.ground and not h.down and h.fixed == null:      # the ground gives a jump under him
			h.shove = Vector3(h.p.x - c.x, 0, h.p.z - c.z).normalized() * 2.4 * (1.0 - (far - a.wide - 0.3) / 1.4)
			h.body.knock(0.0, 0.0, 0.5)

## He snaps at what is before him.
func _bites(h: Hero) -> void:
	var there := absf(angle_difference(yaw, atan2(h.p.x - p.x, h.p.z - p.z)))
	Trolls.say(k, "bite", tip())
	if d > a.reach + 0.8 or h.p.y - p.y > 1.5 or there > a.arc: return
	if d > a.reach:
		if h.dash: Fight.slipped(self)
		return
	if Fight.struck(K.dmg * a.d * dm, self, a) == "parry":
		_say("hurt")
		t = minf(t, 0.4)
		open = maxf(open, 1.4)

## What he swings goes from one side to the other, and strikes whom it comes to.
func _sweeps(h: Hero, s: float) -> void:
	if _swept or s < a.secs[0]: return
	var u: float = (s - a.secs[0]) / (a.secs[1] - a.secs[0])
	if u > 1.0:
		_swept = true
		return
	var at := lerpf(a.over[0], a.over[1], smoothstep(-0.15, 1.1, u))
	var there := angle_difference(yaw, atan2(h.p.x - p.x, h.p.z - p.z))      # to his left is more
	var by := (there - at) * signf(a.over[1] - a.over[0])
	if by > 0.10 or by < -0.75: return
	_swept = true
	if d > a.reach + 0.3 or h.p.y - p.y > 1.5:
		if d < a.reach + 1.4 and h.dash: Fight.slipped(self)
		return
	if d < a.near: return      # it goes by over his head: he stands against the legs
	if Fight.struck(K.dmg * a.d * dm, self, a) == "parry":
		_say("hurt")
		t = minf(t, 0.5)
		open = maxf(open, 1.4)

# ---------------------------------------------------------------- his hand

func _grabs(h: Hero) -> void:
	var there := absf(angle_difference(yaw, atan2(h.p.x - p.x, h.p.z - p.z)))
	Trolls.say(k, "grab", _ahead(1.9))
	if d > a.reach or d < a.near or there > a.arc or h.p.y - p.y > 1.2 or h.dash or h.down or h.fixed != null:
		if h.dash and d < a.reach + 0.8: Fight.slipped(self)
		return
	if Fight.struck(K.dmg * a.d * dm, self, {"crush": true}) != "hit" or h.down: return
	has = true
	st = "hold"
	_play("hurl")
	t = 1.86      # so long until he throws him

func _palm() -> Vector3:
	var g := fig.bone("handL").origin
	return g.lerp(fig.bone("f11L").origin, 0.75) if fig.S.at.has("f11L") else g

func _carry_him(h: Hero, dt: float) -> void:
	if h.down:
		_drop_him(h)
		return
	var at := _palm() - Vector3(0, 1.05, 0)
	at.y = maxf(at.y, ground(at.x, at.z))
	h.p = h.p.lerp(at, 1.0 - exp(-24.0 * dt))
	h.v = Vector3.ZERO
	h.shove = null
	h.ground = false
	h.still = false
	h.air = 0.2
	h.yaw = lerp_angle(h.yaw, yaw + PI, 1.0 - exp(-8.0 * dt))

func _drop_him(h: Hero) -> void:
	has = false
	h.air = 0.0
	if st == "hold":
		st = "rest"
		t = 1.0

func _throws_him(h: Hero) -> void:
	has = false
	var u := Vector3(sin(yaw - 0.15), 0, cos(yaw - 0.15))
	_say("throw")
	Fight.struck(K.dmg * 0.55 * dm, self, {"crush": true, "heavy": true})
	h.p.y += 0.2
	h.v = u * 7.5 + Vector3(0, 3.4, 0)
	h.shove = u * 7.0
	h.ground = false
	h.still = false
	h.air = 0.0

# ---------------------------------------------------------------- the stone he throws

func _tear_up() -> void:
	_in_hand = Fig.thing("looseStone")
	if _in_hand == null: return
	_in_hand.scale = Vector3.ONE * K.get("stone", 0.62) / maxf(0.05, _in_hand.mesh.get_aabb().get_longest_axis_size())
	_in_hand.top_level = true
	add_child(_in_hand)
	_in_hand.global_position = _palm()
	var c := _ahead(1.9 * K.scale, 0.3 * K.scale)
	Bits.burst("clod", c, 14, 0.5, 1.3)
	Trolls.say(k, "crack", c, 0.6)

func _lets_fly(h: Hero) -> void:
	if _in_hand == null: return
	var lead := Vector3(h.v.x, 0, h.v.z) * 0.55 * rng.randf_range(0.5, 1.0)
	TrollStone.throw(self, _in_hand, h.p + lead + Vector3(0, 0.6, 0), K.dmg * a.d * dm, a)
	_in_hand = null

func _lose_stone() -> void:
	if _in_hand == null: return
	TrollStone.throw(self, _in_hand, p + Vector3(sin(yaw), 0, cos(yaw)), 0.0, {})
	_in_hand = null

# ---------------------------------------------------------------- struck

## What can be struck of him: [from, to, how thick, how much of a blow it takes, what it is].
const FEEL := [["thiL", "shiL", 0.30, 1.0, "leg"], ["shiL", "footL", 0.24, 1.0, "leg"], ["thiR", "shiR", 0.30, 1.0, "leg"], ["shiR", "footR", 0.24, 1.0, "leg"], ["hips", "spine2", 0.72, 0.9, "body"], ["spine2", "chest", 0.80, 0.8, "body"],
	["armL", "foreL", 0.32, 0.8, "arm"], ["foreL", "handL", 0.27, 0.9, "arm"], ["armR", "foreR", 0.32, 0.8, "arm"], ["foreR", "handR", 0.27, 0.9, "arm"], ["neck", "head", 0.36, 1.7, "head"], ["head", "head", 0.40, 2.0, "head"]]

## How far from the nearest part of him a line passes, 0 and less within it. He remembers which part and where.
func finds(from: Vector3, to: Vector3) -> float:
	var best := INF
	var found := INF
	for q: Array in K.get("feel", FEEL):
		if not fig.S.at.has(q[0]) or not fig.S.at.has(q[1]): continue
		var c := Geometry3D.get_closest_points_between_segments(from, to, fig.bone(q[0]).origin, fig.bone(q[1]).origin + Vector3(0, 0.001, 0))
		var r_: float = q[2] * K.scale * size
		var m: float = c[0].distance_to(c[1]) - r_ - (0.12 if q[4] == "head" else 0.0)
		var first: float = m - 10.0 if q[4] == "head" and m <= 0.0 else m      # who can reach the head has earned it, though the shoulders are nearer
		if first < best:
			best = first
			found = m
			part = q[4]
			part_k = q[3]
			_struck_at = c[1].move_toward(c[0], r_ * 0.8)
	_found = now
	return found

## The same for what flies: how far along its way it meets him, or -1.
func crossed(from: Vector3, to: Vector3, r_ := 0.0) -> float:
	var l := from.distance_to(to)
	if l < 1e-4 or finds(from, to) > r_ + 0.04: return -1.0
	return clampf((_struck_at - from).dot(to - from) / (l * l), 0.0, 1.0)

func hurt(dmg: float, where: Variant, hard := 1.0, o := {}) -> String:
	if not alive or st == "stone": return ""
	Wild.startle()
	by_him = o.has("him")
	var deep: bool = o.has("deep") or calm() and o.has("sly")
	if calm() and o.has("sly"): dmg *= 1.5
	var known := part and now - _found < 0.03
	var what := part if known else "body"
	dmg *= part_k if known else 0.9
	part = ""
	if st == "down" and what == "head": dmg *= 1.25
	hp -= dmg
	UiNumbers.dealt(self, dmg, o, deep or st == "down" and what == "head")
	grudge = 25.0
	flash = 0.11
	var u := Vector3(p.x - where.x, 0, p.z - where.z).normalized()
	blow = {"x": u.x, "z": u.z, "k": minf(1.0, hard * 0.5)}
	var q := atan2(u.x, u.z) - yaw
	_rock_v += Vector2(cos(q), -sin(q)) * 0.35 * hard
	var at := _struck_at if _struck_at.distance_to(p) < 6.0 else p + Vector3(0, 1.2, 0)
	Bits.burst("blood", at, int(5 + 5 * minf(2.0, hard)), 0.05, 0.8 + 0.2 * hard, -u * 0.6)
	Snd.at("troll_hit", at, 0.9, rng.randf_range(0.93, 1.07))
	if hp <= 0.0:
		_dies()
		return "dead"
	if rng.randf() < 0.3 + 0.3 * hard: _say("hurt", 0.8, rng.randf_range(0.94, 1.06))
	if calm():
		st = "rouse"
		t = 0.5
	if what == "leg":
		knees += dmg * (1.5 if hard >= 1.5 else 1.0)
		if knees >= knee_most and st != "down" and st != "hold": _goes_down()
	return "hit"

func bal_up(n: float) -> bool:
	if not alive or st in ["down", "stone", "hold"]: return false
	bal += n * 0.35
	bal_t = 0.0
	if bal < 100.0: return false
	bal = 0.0
	_goes_down()
	return true

## His legs have had enough: on one knee and one fist, his head within reach.
func _goes_down() -> void:
	_lose_stone()
	knees = 0.0
	knee_most *= 1.3
	st = "down"
	a = {}
	t = fig.span("fall") + K.down
	open = t
	_play("fall")
	_say("hurt", 1.1, 0.9)
	_down_thud = K.get("kneels", 0.62)

func _is_down(dt: float) -> Array:
	if _down_thud > 0.0:
		_down_thud -= dt
		if _down_thud <= 0.0:
			var c := _ahead(0.5)
			Trolls.thump(c + Vector3(0, 0.05, 0), 0.7)
			Trolls.say(k, "kneel", c)
	if clip == "fall" and ct >= fig.span("fall") - 0.02: _play("kneel")
	if t < fig.span("rise") and clip == "kneel":
		_play("rise")
		open = 0.0
	if t < 0.0: _close()
	return [0.0, yaw, 0.0]

func stagger(s := 1.7) -> void:
	if st in ["down", "hold", "dead", "stone"]: return
	_lose_stone()
	st = "rest"
	t = maxf(0.7, s * 0.6)
	a = {}
	_play("hit")

func burn(secs: float) -> void:
	fire = maxf(fire, secs * 0.6)
	grudge = 25.0
	if st == "close" or st == "rest":
		_play("hit")
		cd = maxf(cd, 0.9)

func overreach(_u: Vector3) -> void: pass

func _burning(dt: float) -> void:
	fire -= dt
	if rng.randf() < dt * 7.0: Bits.burst("spark", p + Vector3(0, K.tall * 0.5, 0), 3, 0.6, 0.6, Vector3(0, 1.2, 0))
	hp -= 5.0 * dt
	_smoulders(5.0 * dt)
	if hp <= 0.0: _dies()

func _dies() -> void:
	_lose_stone()
	if has: _drop_him(Main.it.hero)
	hp = 0.0
	st = "dead"
	t = 0.0
	a = {}
	gone = 0.0
	v = 0.0
	fire = 0.0
	_play("death")
	_say("die")
	Fight.killed(self)

# ---------------------------------------------------------------- the day

## How much of the day falls on him, 0 to 1.
func daylight() -> float:
	if not K.has("day") or under_rock or under is Callable and not K.has("open"): return 0.0
	return smoothstep(0.02, 0.10, Sky3.sun_at(Main.it.sky.hour).y)

func _daylight(dt: float) -> void:
	var much := daylight()
	sunk = maxf(0.0, sunk + dt * (much if much > 0.05 else -0.5))
	if sunk > K.get("bears", 2.4): _to_stone()

func _to_stone() -> void:
	_lose_stone()
	if has: _drop_him(Main.it.hero)
	by_him = grudge > 0.0 or awake() and d < 40.0
	st = "stone"
	hp = 0.0
	a = {}
	v = 0.0
	fire = 0.0
	turned = 0.001
	_play("stone")
	Trolls.say(k, "stone", p + Vector3(0, K.tall * 0.6, 0))
	Fight.killed(self)

func _hard(n: float) -> void:
	turned = n
	for m: MeshInstance3D in fig.parts.values(): m.set_instance_shader_parameter("stone", n)

func _harden(dt: float) -> void:
	if turned >= 1.0:
		visible = d < 260.0
		return
	_hard(minf(1.0, turned + dt / K.get("hardens", 3.4)))
	if rng.randf() < dt * 6.0:
		var at := fig.bone(["chest", "head", "armL", "armR", "spine2"][rng.randi() % 5]).origin
		Bits.burst("stone", at, 3, 0.5, 0.4)
	_show(dt)
	if turned >= 1.0:
		body.frozen = true
		stone = [p.x, p.z, K.r * 0.95, p.y + K.tall, p.y - 0.5, "trollstone"]
		Things.solid(stone)
		Trolls.thump(p + Vector3(0, 0.1, 0), 0.6)
		keep = true

## E on him as he lies: at once (Robin, 2026-12-28: looting is instant).
func gives() -> void:
	looted = true
	Snd.say("take", 0.9, 0.8)
	Bits.burst("blood", fig.bone("chest").origin, 6, 0.4, 0.5)
	_hands_over(Trolls.GIVES.get(k, {}))
	gone = maxf(gone, 380.0)

## E on the stone of him: with a pickaxe in the bag it goes to pieces, and there lies what he had in him.
func breaks() -> void:
	if not Play.S.slots.any(func(s: Variant) -> bool: return s != null and Play.hand_kind_of(s.it) == "pick"):
		Play.need("pick")
		return
	looted = true
	Trolls.say(k, "crack", p + Vector3(0, K.tall * 0.5, 0), 1.2)
	for n: String in ["head", "chest", "armL", "armR", "hips", "footL", "footR"]:
		if fig.S.at.has(n): Bits.burst("stone", fig.bone(n).origin, int(7.0 * sqrt(K.get("big", 1.0))), 0.35 * K.get("big", 1.0), 0.9)
	Trolls.thump(p + Vector3(0, 0.1, 0), 0.8)
	_hands_over(Trolls.IN_STONE.get(k, {}))
	_lose_stone()
	if stone: Things.drop_solid(stone)
	stone = []
	Beasts.bury(self)

func _hands_over(L: Dictionary) -> void:
	for it: String in L: Play.give(it, L[it])
	Play.did("looted:" + k)

func _exit_tree() -> void:
	super()
	if stone: Things.drop_solid(stone)

# ---------------------------------------------------------------- going

func _go(dt: float) -> void:
	push *= exp(-6.0 * dt)
	if absf(v) > 0.01:
		var n := p + Vector3(sin(yaw), 0, cos(yaw)) * v * dt
		var w: float = K.wide * size
		var over: float = K.get("over", 0.7)      # so high he steps over things
		for q: Array in Things.near(n.x, n.z):
			var e := Vector2(n.x - q[0], n.z - q[1])
			var l := e.length()
			if l > q[2] + w or q[3] - p.y < over or p.y + K.tall < q[4]: continue
			e = e / l if l > 0.001 else Vector2(1, 0)
			n.x = q[0] + e.x * (q[2] + w)
			n.z = q[1] + e.y * (q[2] + w)
		for q: Array in Beasts.walls_near(n.x, n.z):
			if p.y + K.tall < q[6] or q[5] - p.y < over: continue
			var c := Geometry2D.get_closest_point_to_segment(Vector2(n.x, n.z), Vector2(q[0], q[1]), Vector2(q[2], q[3]))
			var e := Vector2(n.x, n.z) - c
			var l := e.length()
			if l < w:
				e = e / l if l > 0.001 else Vector2(1, 0)
				n.x = c.x + e.x * w
				n.z = c.y + e.y * w
		if under_rock: n = _in_cave(n, w)
		elif not under is Callable and Beasts.depth(n.x, n.z) > maxf(K.get("wades", 1.1), Beasts.depth(p.x, p.z)): n = p
		p.x = n.x
		p.z = n.z
	p.y = ground(p.x, p.z)
	_apart()

## He goes along the rock, not into it, and never over the edge of the abyss.
func _in_cave(n: Vector3, w: float) -> Vector3:
	if Cave.stands(n.x, n.z) < p.y - 1.4: return p
	if Cave.rock(n.x, Cave.stands(n.x, n.z) + K.tall * 0.78, n.z) and not Cave.rock(p.x, p.y + K.tall * 0.78, p.z): return p      # the roof is too low for him there
	var here := Cave._wide_at(p.x, p.z)
	var r := Cave._wide_at(n.x, n.z)
	if r >= w or r >= here: return n
	var g := Vector2(Cave._wide_at(n.x + 0.5, n.z) - Cave._wide_at(n.x - 0.5, n.z), Cave._wide_at(n.x, n.z + 0.5) - Cave._wide_at(n.x, n.z - 0.5))
	if g.length() > 0.01:
		g = g.normalized() * minf(w - r, 0.12)
		n.x += g.x
		n.z += g.y
	return p if Cave._wide_at(n.x, n.z) < minf(0.35 * w, here) else n

## One may run between his legs: it is his feet that are in the way, not the whole of him.
func _apart() -> void:
	var h: Hero = Main.it.hero
	if d > K.r + 2.2 or not alive or h.down or not h.dash.is_empty() or h.fixed != null or has or fig == null or absf(h.p.y - p.y) > 1.6: return
	var r_: float = K.get("foot", 0.30) * size
	for n: String in K.get("solid", ["footL", "footR"]) if st != "down" else ["footL", "footR", "handL", "hips", "chest"]:
		var q := fig.bone(n).origin
		if q.y - h.p.y > 1.4: continue
		var e := Vector2(h.p.x - q.x, h.p.z - q.z)
		var gap := r_ + 0.34 - e.length()
		if gap <= 0.0: continue
		e = e.normalized() if e.length() > 0.001 else Vector2(1, 0)
		h.p.x += e.x * gap
		h.p.z += e.y * gap

# ---------------------------------------------------------------- how it is seen

func _play(n: String) -> void:
	_show_one = n
	clip = n
	ct = 0.0

func _show(dt: float) -> void:
	_drawn = Hero.toward(_drawn, p.y, 9.0, dt)
	visible = d < K.get("far", 190.0)
	if not visible or fig == null: return
	var h_ := minf(dt, 0.02)
	_rock_v += (-_rock * 160.0 - _rock_v * 12.0) * h_
	_rock += _rock_v * h_
	_stand(dt)
	fig.flash(Fight.FEEL.blink * clampf(flash / 0.05, 0.0, 1.0))
	var L := fig.low
	if _show_one:
		ct += dt
		var n := fig.span(clip)
		if fig.S.clips[clip].loop: L.mix(clip, 1.0, dt, 10.0)
		else:
			_at(L, clip, minf(1.0, ct / n), dt, 26.0 if st == "strike" else 13.0)
			if ct >= n and not st in ["dead", "stone", "down", "hold"]: _show_one = ""
	elif v > 0.08:
		var fast: bool = v > lerpf(K.walk * 1.25, K.run, 0.3)
		var c := "run" if fast else "walk"
		L.mix(c, v / (K.pace[1 if fast else 0] / fig.span(c)), dt, 6.0)
	else: L.mix(_at_rest(), 1.0, dt, 5.0)
	L.advance(dt)
	_show_ripe()
	if not fig.seen() and not st in ["strike", "hold", "wind"]:
		body.loose()
		return
	fig.sample()
	body.look = Main.it.hero.p + Vector3(0, 1.5, 0) if alive and not calm() and not dummy else null
	body.gaze = 0.0 if st in ["strike", "stone", "dead", "hold"] else 0.55 if st in ["wind", "down"] else 0.9
	if st == "dead" and ct > K.get("thuds", 2.12) - 0.9: _lies_down(dt)
	else: body.lay(dt)
	fig.write()
	if _in_hand: _in_hand.global_position = _palm() - Vector3(0, 0.05, 0)
	_eyes()

## Where the figure is and how it is turned.
func _stand(_dt: float) -> void:
	position = Vector3(p.x, _drawn, p.z)
	basis = Basis.from_euler(Vector3(_rock.x, yaw, _rock.y))
	scale = Vector3.ONE * size

func _at_rest() -> String: return "idle"

## Dead, he lies as the ground slopes: nothing of him is planted any more.
func _lies_down(dt: float) -> void:
	_flat = minf(1.0, _flat + dt * 1.2)
	var e := 1.2
	var n := Vector3(ground(p.x - e, p.z) - ground(p.x + e, p.z), 2.0 * e, ground(p.x, p.z - e) - ground(p.x, p.z + e)).normalized()
	basis = Basis(Quaternion.IDENTITY.slerp(Quaternion(Vector3.UP, n), smoothstep(0.0, 1.0, _flat))) * Basis(Vector3.UP, yaw)
	scale = Vector3.ONE * size
	if _thudded or ct < K.get("thuds", 2.12): return
	_thudded = true
	for i in int(K.get("big", 1.0)):
		var c := _ahead(1.4 + 2.0 * i)
		if i == 0: Trolls.say(k, "fall", c)
		Trolls.thump(c + Vector3(0, 0.1, 0), 1.3)

func _eyes() -> void:
	if fig.parts.has("hair") and d < 40.0: (fig.parts.hair as MeshInstance3D).set_instance_shader_parameter("lag", body.lag)
	if not fig.parts.has("eyes"): return
	var s := 0.0
	if alive and Fight.torch_lit(): s = smoothstep(26.0, 7.0, d) * (1.0 if under_rock else float(Main.it.sky.now.night))
	if absf(s - body.shine) > 0.01:
		body.shine = s
		(fig.parts.eyes as MeshInstance3D).set_instance_shader_parameter("shine", s * 0.8)

func _stepped(_o: TrollBody.Sole, at: Vector3) -> void:
	if d > 45.0 * K.get("big", 1.0) or not alive: return
	var hard: float = clampf(v / 3.0, 0.35, 1.0)
	Trolls.say(k, "step", at, hard)
	Bits.burst("dust", at + Vector3(0, 0.05, 0), int(3 + 5 * hard), 0.35)
	if K.has("big"): Trolls.thump(at + Vector3(0, 0.1, 0), 0.4 * K.big * 0.4)
	elif hard > 0.6 and d < 20.0: Bits.burst("stone", at, int(5 * hard), 0.8, 0.45)

func tip() -> Vector3:
	return fig.bone("prop" if fig.S.at.has("prop") else "handR").origin if fig else p + Vector3(0, 1.4, 0)

func _show_ripe() -> void: Edge.ripe(self, tip(), ripe())

## Only what a guard can turn tells when: a bite, and his sweeps, as what he swings comes round to where the hero stands.
func ripe() -> float:
	if not alive or not a or not a.how in ["sweep", "bite"] or not st in ["wind", "strike"] or _swept or did or d > a.reach + 1.0: return 0.0
	var h: Hero = Main.it.hero
	var there := angle_difference(yaw, atan2(h.p.x - p.x, h.p.z - p.z))
	var when: float = a.hits if a.how == "bite" else lerpf(a.secs[0], a.secs[1], clampf(inverse_lerp(a.over[0], a.over[1], there), 0.0, 1.0))
	var left: float = when - (wt - t if st == "wind" else a.end - t)
	if left < -0.02: return 0.0
	return 1.0 - smoothstep(Fight.FEEL.parry_boss - 0.03, Fight.FEEL.parry_boss + 0.20, left)

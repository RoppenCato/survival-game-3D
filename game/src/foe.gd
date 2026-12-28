class_name Foe
extends Node3D
## A swordsman: he waits, sees, comes on, circles, strikes one or two blows that can be seen coming, and stands open after them. His ways and numbers are the browser version's.

const R := 0.34
const HP := 80.0
const DMG := 14.0
const SEE := 14.0
const RUN := 5.6
const TROT := 3.0
const RING := 3.6
const ATK := [{"n": "atk1", "wind": 0.42, "dur": 0.38, "hit": 0.34, "from": 2.2, "reach": 1.45, "go": 2.6, "rest": 0.6}, {"n": "atk2", "wind": 0.24, "dur": 0.40, "hit": 0.36, "from": 2.6, "reach": 1.45, "go": 2.8, "rest": 0.85}]

var fig: FigOld
var him: Hero
var things: Things
var p := Vector3.ZERO
var v := Vector3.ZERO      ## what a blow has shoved him
var home := Vector3.ZERO
var yaw := 0.0
var alive := true
var hp := HP
var open := 0.0
var st := "graze"
var t := 1.0
var wt := 1.0
var d := 99.0
var go := 0.0
var sv := 0.0
var side := 0.0
var way := 1.0
var cd := 0.0
var up := 0.0
var gave := 0.0
var poise := 0.0
var a := 0
var did := false
var rest_more := 0.0
var saw: Dictionary = {}
var act := {}              ## a movement that is over all: struck, reeling, dying
var amble := 0.0
var amble_to := 0.0
var idle_t := 0.0
var flash := 0.0
var drawn := 0.0
var gone := 0.0
var paces := 0.0

func start(th: Things, h: Hero, at: Vector3) -> void:
	things = th
	him = h
	home = at
	fig = FigOld.make("man")
	add_child(fig)
	for q in [["R", "ironSword"], ["arm", "roundShield_3"]]:
		var m := things.held(q[1])
		fig.grip[q[0]].add_child(m)
	reset()

func reset() -> void:
	p = Vector3(home.x, Land.height(home.x, home.z), home.z)
	drawn = p.y
	alive = true
	hp = HP
	st = "graze"
	t = 1.0
	act = {}
	open = 0.0
	v = Vector3.ZERO
	gone = 0.0
	visible = true

func awake() -> bool:
	return alive and st != "graze"

func stagger(s: float) -> void:
	st = "rest"
	t = s
	go = 0.0
	act = {"n": "stagger", "t": 0.0, "d": minf(1.6, s)}

func hurt(dmg: float, from: Vector3, k := 1.0) -> String:
	if not alive: return ""
	var u := Vector3(p.x - from.x, 0, p.z - from.z).normalized()
	var ang := absf(angle_difference(yaw, atan2(-u.x, -u.z)))
	if up > 0.0 and ang <= 1.15 and st != "rest" and open <= 0.0:
		if k < 1.5:
			Snd.say("block")
			gave = 0.36
			v += u * 1.6
			Bits.burst("chip", p - u * 0.5 + Vector3(0, 1.15, 0), 6)
			return "held"
		Snd.say("gbreak", 1.2)
		up = 0.0
		stagger(1.35)
		dmg *= 0.6
	hp -= dmg
	flash = 0.09
	v += u * 3.0 * k
	Bits.burst("blood", p + Vector3(0, 1.17, 0), 9, 0.0, 1.0, u * 1.4)
	if hp <= 0.0:
		alive = false
		st = "dead"
		act = {"n": "death", "t": 0.0, "d": 99.0}
		Snd.say("man", 1.2, 0.8)
		return "dead"
	Snd.say("man", 0.8)
	if st == "graze": st = "close"
	if poise <= 0.0 or k >= 1.5:
		if k >= 1.5 and act.get("n", "") != "stagger": act = {"n": "reel", "t": 0.0, "d": 0.62}
		elif act.get("n", "") != "stagger": act = {"n": "jar", "t": 0.0, "d": 0.28}
		if st == "wind" or st == "close" or st == "strike" and k >= 1.5:
			st = "rest"
			t = 0.75 if k >= 1.5 else 0.40
		poise = 1.7
	return "hit"

func _mind(dt: float) -> Array:   # how fast, which way he means to face, how quickly he turns there
	var dx := him.p.x - p.x
	var dz := him.p.z - p.z
	var aw := atan2(dx, dz)
	var away := absf(angle_difference(yaw, aw))
	side = 0.0
	cd -= dt
	up -= dt
	poise -= dt
	t -= dt
	if st != "graze" and (him.down or Vector2(p.x - home.x, p.z - home.z).length() > 60.0):
		st = "graze"
		t = 1.0
	match st:
		"graze":
			var ear := SEE if him.speed > 2.6 or not him.one.is_empty() else 9.0
			if not him.down and d < ear and absf(him.p.y - p.y) < 4.0:
				st = "rouse"
				t = 0.65
				Snd.say("tell", 1.1, 1.1)
				Snd.say("man", 0.8, 0.8)
			if t < 0.0:
				amble = 0.0 if randf() < 0.55 else 1.29
				t = 2.5 + randf() * 6.0
				amble_to = atan2(home.x - p.x, home.z - p.z) if Vector2(p.x - home.x, p.z - home.z).length() > 6.0 else randf() * TAU
			return [amble, amble_to if amble > 0.0 else yaw, 2.2]
		"rouse":
			if t < 0.0:
				st = "close"
				cd = randf() * 0.6
			return [0.0, aw, 8.0]
		"rest":
			var w := aw if t < 0.3 else yaw
			if t < 0.0:
				st = "close"
				cd = 0.4 + randf() * 0.8
				way = 1.0 if randf() < 0.5 else -1.0
			return [0.0, w, 5.0]
		"wind":
			var turn := (12.0 if a == 1 else 9.0) if t > 0.16 else 0.0
			if t < 0.0:
				st = "strike"
				t = ATK[a].dur
				did = false
				Snd.say("swish", 1.0, 1.1)
			return [0.0, aw, turn]
		"strike":
			var A: Dictionary = ATK[a]
			var u: float = 1.0 - t / A.dur
			var reach: float = A.reach + R + 0.3
			var g: float = A.go * (0.15 if d < reach * 0.55 else 1.0) if u < A.hit + 0.1 else A.go * 0.1
			if not did and u >= A.hit:
				var hits := d < reach and away < 0.95 and absf(him.p.y - p.y) < 2.6
				if hits or u > A.hit + 0.16:
					did = true
					if hits:
						var q := him.struck(DMG, self)
						if q == "parry":
							open = 1.9
							stagger(1.75)
							return [0.0, yaw, 0.0]
						if q == "block":
							rest_more = 0.35
							v -= Vector3(sin(yaw), 0, cos(yaw)) * 1.6
			if t < 0.0:
				if a == 0 and d < 4.2 and not him.down:
					a = 1
					st = "wind"
					wt = ATK[1].wind
					t = wt
				else:
					st = "rest"
					t = A.rest + rest_more
					rest_more = 0.0
			return [g, yaw, 0.0]
	if st == "dead": return [0.0, yaw, 0.0]
	# he comes to the ring's edge, goes round it, and in when it is his turn
	if cd < 0.0 and d - R < ATK[0].from and away < 0.6 and absf(him.p.y - p.y) < 2.6:
		a = 0
		st = "wind"
		wt = ATK[0].wind * randf_range(0.92, 1.08)
		t = wt
		Snd.say("tell", 1.2, 1.3)
		return [0.0, aw, 9.0]
	var g := 0.0
	if d > RING + 6.0: g = RUN
	elif cd < 0.0: g = TROT * 1.25 if d > 2.2 else TROT * 0.6
	elif d > RING + 0.7: g = TROT
	elif d < RING - 0.9: g = -TROT * 0.6
	else:
		side = way * TROT * 0.5
		if randf() < dt * 0.35: way = -way
	if him.one.has("blow") and not is_same(him.one, saw) and d < 3.4:
		saw = him.one
		if randf() < 0.65: up = 0.55
	return [g, aw, 8.0]

func tick(dt: float) -> void:
	d = Vector2(him.p.x - p.x, him.p.z - p.z).length()
	open -= dt
	gave -= dt
	flash -= dt
	fig.mat.set_shader_parameter("flash", 0.24 if flash > 0.0 else 0.0)
	if not alive:
		gone += dt
		if gone > 22.0 and d > 18.0 or gone > 60.0:   # another comes to his place, so that it can be tried again
			reset()
			return
	var m := _mind(dt)
	go = Hero.toward(go, m[0], 24.0 if st == "strike" else 7.0 if m[0] > go else 9.0, dt)
	sv = Hero.toward(sv, side, 6.0, dt)
	if m[2] > 0.0: yaw += angle_difference(yaw, m[1]) * (1.0 - exp(-m[2] * dt))
	var f := Vector3(sin(yaw), 0, cos(yaw))
	var x := f * go + Vector3(cos(yaw), 0, -sin(yaw)) * sv if alive else Vector3.ZERO
	x += v
	v *= exp(-(6.0 if alive else 4.2) * dt)
	var n := p + x * dt
	for q in Things.near(n.x, n.z):
		var e := Vector2(n.x - q[0], n.z - q[1])
		if e.length() < q[2] + 0.45 and p.y < q[3] - 0.3:
			e = e.normalized() * (q[2] + 0.46)
			n.x = q[0] + e.x
			n.z = q[1] + e.y
			way = -way if side != 0.0 and randf() < 0.1 else way
	if Land.height(n.x, n.z) > -0.8:
		p.x = n.x
		p.z = n.z
	p.y = Land.height(p.x, p.z)
	# the two of them do not stand in one place
	if alive and not him.down and him.dash.is_empty():
		var e := Vector2(him.p.x - p.x, him.p.z - p.z)
		var gap := R + 0.30 + 0.10 - e.length()
		if gap > 0.0 and absf(him.p.y - p.y) < 1.4:
			e = e.normalized() if e.length() > 0.001 else Vector2(1, 0)
			p.x -= e.x * gap * 0.5
			p.z -= e.y * gap * 0.5
			him.p.x += e.x * gap * 0.5
			him.p.z += e.y * gap * 0.5
	var q := absf(go) + absf(sv)
	paces += q * dt
	if paces > 1.2:
		paces = 0.0
		Bits.it.step(p.x, p.z, yaw, 1.0, q)
	_show(dt)

func _show(dt: float) -> void:
	drawn = Hero.toward(drawn, p.y, 20.0, dt)
	position = Vector3(p.x, drawn, p.z)
	rotation.y = yaw
	idle_t += dt
	var legs := []
	var body: Variant = null
	var quick := 0.14
	if absf(go) > 0.25 or absf(sv) > 0.25:
		var n := ("run" if go > 4.2 else "trot" if go > 1.9 or awake() else "stroll") if absf(go) >= absf(sv) and go > 0.0 else "back" if absf(go) >= absf(sv) else "left" if sv > 0.0 else "right"
		var c: Dictionary = fig.clips[n]
		fig.phase = fposmod(fig.phase + dt * maxf(absf(go), absf(sv)) / c.speed / c.cyc, 1.0)
		legs = [n, fig.phase]
	var over: Variant = null
	if not act.is_empty():
		act.t += dt
		over = [act.n, act.t]
		quick = 0.05
		if act.t > act.d: act = {}
	elif gave > 0.0:
		over = ["held", 0.36 - gave]
		quick = 0.04
	elif st == "wind":
		over = [ATK[a].n + "_wind", (1.0 - t / wt) * fig.span(ATK[a].n + "_wind")]
		quick = 0.10
	elif st == "strike":
		over = [ATK[a].n, ATK[a].dur - t]
		quick = 0.04
	elif st == "rest":
		over = ["spent", minf(idle_t, 9.0)] if t > 0.33 else ["regain", 0.33 - t]
		if t > 0.33: over[1] = clampf(0.85 - t, 0.0, 0.85)
	elif up > 0.0: over = ["wall", idle_t]
	if over != null:
		if legs.is_empty() or not act.is_empty() or st == "strike": legs = over
		else: body = over
	elif legs.is_empty(): legs = ["ready" if awake() else "idle", idle_t]
	fig.show_pose(dt, legs, body, quick)
	fig.plant(dt, Land.height, 1.0 if alive else 0.0)
	if not alive:   # he comes to lie as the ground slopes
		var n := Land.normal(p.x, p.z)
		var k := smoothstep(0.3, 1.0, act.get("t", 1.0))
		basis = Basis(Quaternion.IDENTITY.slerp(Quaternion(Vector3.UP, n), k)) * Basis(Vector3.UP, yaw)
	fig.done(dt)

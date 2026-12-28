class_name Hero
extends Node3D
## He whom the player moves: how he goes, turns, jumps and dodges, what he strikes and how he is struck. The numbers are the browser version's, which Robin has played.

const GUARD := 2.5
const WALK := 1.75
const RUN := 6.1
const SPRINT := 8.4
const BACK := 3.9
const DASH := 11.5
const G := 17.6
const JUMP := 7.0
const R := 0.32
## how long each stroke takes, and the part of it when the blow lands
const STROKE := {"cut1": [0.42, 0.32], "cut2": [0.42, 0.33], "cut3": [0.56, 0.34], "heavy": [0.52, 0.22], "axeblow": [0.50, 0.34], "chop": [0.62, 0.50], "punch1": [0.38, 0.34], "punch2": [0.38, 0.34]}
const ARM := {"sword": {"d": 9.0, "reach": 1.5, "k": 1.0, "cost": 5.0}, "axe": {"d": 7.0, "reach": 1.4, "k": 1.1, "cost": 5.0}, "fist": {"d": 3.0, "reach": 1.1, "k": 0.7, "cost": 3.0}}
const SETS := {"sword": "swsh", "axe": "axe", "fist": "none"}

var fig: FigOld
var things: Things
var trees: Trees
var foes: Array = []
var view: View
var p := Vector3.ZERO
var v := Vector3.ZERO
var yaw := 0.0
var off := 0.0            ## his hips aside of the way he faces
var lean := 0.0
var turned := 0.0
var drawn := 0.0
var land := 0.0
var landed := 9.0
var ground := true
var still := false
var jumped := false
var air := 0.0
var speed := 0.0
var got := 1.0
var stuck := 0.0
var idle_t := 0.0
var paces := 0.0
var side := 1.0
var one := {}             ## the stroke under way
var give := {}            ## a blow taken on the guard
var dash := {}
var step := {}
var shove := Vector3.ZERO
var down := false
var kind := "sword"
var hp := 100.0
var st := 100.0
var hurt_at := 99.0
var spent := 99.0
var lmb := false
var rmb := false
var raised := 9.0
var want := 0.0
var want_dash := 0.0
var want_jump := 0.0
var chain := 0
var chain_t := 0.0
var wind := 0.0
var at: Variant = null    ## the way he turns to for a blow
var walk_on := false
var next := ""
var pause := 0.0
var held := {}
var keys := {}            ## the keys as tests press them; nothing in it: the keyboard's own
var start_p := Vector3.ZERO
var winded := false
var flash := 0.0
var parried := 0.0
var said := false

func start(t: Things, at_: Vector3) -> void:
	things = t
	fig = FigOld.make("hero")
	add_child(fig)
	start_p = at_
	p = Vector3(at_.x, Land.height(at_.x, at_.z), at_.z)
	drawn = p.y
	yaw = atan2(-9.0 - p.x, 17.0 - p.z)
	take("sword")

func take(k: String) -> void:
	if down: return
	next = k if not one.is_empty() else ""   # in the middle of a stroke: as soon as it is done
	if next != "": return
	kind = k
	for h in held: held[h].queue_free()
	held.clear()
	match k:
		"sword":
			_hold("R", "woodSword")
			_hold("arm", "shield")
		"axe":
			_hold("R", "stoneAxe")
			_hold("shieldBack", "shield")
	idle_t = 0.0

func _hold(where: String, n: String) -> void:
	held[where] = things.held(n)
	fig.grip[where].add_child(held[where])

static func toward(a: float, b: float, r: float, dt: float) -> float:
	return b + (a - b) * exp(-r * dt)

func hold(s: float) -> void:
	pause = maxf(pause, s)

func tire(n: float) -> bool:
	if st < 4.0: return false
	st = maxf(0.0, st - n)
	spent = 0.0
	return true

# ---------------------------------------------------------------- what he strikes

func target(reach: float) -> Variant:
	var b = null
	var m := 1e9
	for q in foes:
		if not q.alive: continue
		var dx: float = q.p.x - p.x
		var dz: float = q.p.z - p.z
		var d := Vector2(dx, dz).length() - Foe.R
		if d > reach + 0.9 or absf(q.p.y - p.y) > 1.8: continue
		var a := absf(angle_difference(view.yaw, atan2(dx, dz)))
		if a > 1.25 and d > 0.7: continue
		if d + a < m:
			m = d + a
			b = q
	return b

func _free() -> bool:   # he may strike again as soon as the last blow has done its work
	return one.is_empty() or one.has("blow") and one.t > one.dur * one.hit + 0.10

func _step_in(foe: Variant, reach: float, t: float, most: float) -> void:
	var d := Vector2(foe.p.x - p.x, foe.p.z - p.z)
	var g := minf(most, d.length() - Foe.R - reach * 0.62)
	step = {"v": Vector3(d.x, 0, d.y).normalized() * g / t, "t": t} if g > 0.05 else {}

func press(on: bool) -> void:
	lmb = on
	if on: swing()

func guard(on: bool) -> void:
	if on and not rmb: raised = 0.0
	rmb = on

func swing() -> void:
	if down: return
	if not dash.is_empty() or not _free():
		want = 0.32
		return
	want = 0.0
	var A: Dictionary = ARM[kind]
	var foe = target(A.reach + 0.75)
	var thing := {}
	if foe == null:
		thing = trees.before(p, view.yaw)
		if thing.is_empty(): thing = trees.before(p, yaw)
	if (kind != "axe" or foe != null) and not tire(A.cost): return
	if foe != null: at = atan2(foe.p.x - p.x, foe.p.z - p.z)
	elif thing: at = atan2(thing.x - p.x, thing.z - p.z)
	else: at = null
	chain = (chain + 1) % (3 if kind == "sword" else 2) if chain_t > 0.0 else 0
	var end := chain == 2
	var n: String = ["cut1", "cut2", "cut3"][chain] if kind == "sword" else ["punch1", "punch2"][chain] if kind == "fist" else "axeblow" if foe != null else "chop"
	var S: Array = STROKE[n]
	if foe != null: _step_in(foe, A.reach, S[0] * S[1], 1.35 if end else 1.05)
	elif thing and kind == "axe" and speed < 0.3:
		var d := Vector2(thing.x - p.x, thing.z - p.z)
		var g := clampf(d.length() - thing.r - 0.96, -0.4, 0.6)
		if absf(g) > 0.04: step = {"v": Vector3(d.x, 0, d.y).normalized() * g / (S[0] * S[1]), "t": S[0] * S[1]}
	said = false
	one = {"name": n, "t": 0.0, "dur": S[0], "hit": S[1], "blow": true, "slow": 0.5, "face": true, "end": end,
		"on": func():
			chain_t = 0.62
			_land(thing, 1.5 if end else 1.0, end),
		"done": func():
			at = null
			if lmb and kind != "sword": swing()
			elif lmb: wind = 0.001}

func _heavy() -> void:
	if not tire(12.0):
		wind = 0.0
		return
	var A: Dictionary = ARM.sword
	var foe = target(A.reach + 1.4)
	var full := wind >= 0.35
	at = atan2(foe.p.x - p.x, foe.p.z - p.z) if foe != null else null
	var S: Array = STROKE.heavy
	if foe != null: _step_in(foe, A.reach, S[0] * S[1], 1.7)
	wind = 0.0
	said = true
	Snd.say("heavy")
	one = {"name": "heavy", "t": 0.0, "dur": S[0], "hit": S[1], "blow": true, "slow": 0.3, "face": true, "end": true,
		"on": func(): _land({}, 2.4 if full else 1.6, true),
		"done": func():
			at = null
			chain = 2
			chain_t = 0.3}

func _land(thing: Dictionary, m: float, big: bool) -> void:
	var A: Dictionary = ARM[kind]
	var hit := 0
	var stopped := 0
	for q in foes:
		if not q.alive: continue
		var d := Vector2(q.p.x - p.x, q.p.z - p.z)
		var D := maxf(0.01, d.length())
		var e := D - Foe.R
		var a := absf(angle_difference(yaw, atan2(d.x, d.y)))
		if e > A.reach + (0.35 if big else 0.1) or a > (1.7 if e < 0.4 else 1.05): continue
		hit += 1
		var open: bool = q.open > 0.0
		var u := Vector3(d.x / D, 0, d.y / D)
		if q.hurt(A.d * m * (1.5 if open else 1.0) * randf_range(0.9, 1.1), p, A.k * (1.8 if big else 0.85)) == "held":
			stopped += 1
			Edge.strike(q.p - u * 0.4 + Vector3(0, 1.15, 0))
		else: Edge.strike(q.p - u * 0.25 + Vector3(0, 1.22, 0), 1.0 if big or open else 0.0)
	if hit:
		if hit > stopped: Snd.say("big" if big else "hit")
		hold(0.10 if big else 0.055)
	elif thing:
		hold(0.055 if trees.strike(thing, kind == "axe") else 0.03)

# ---------------------------------------------------------------- how he is struck

func struck(d: float, b: Variant, heavy := false) -> String:
	if not dash.is_empty() or down: return "miss"
	var u := Vector3(p.x - b.p.x, 0, p.z - b.p.z).normalized()
	var a := absf(angle_difference(yaw, atan2(-u.x, -u.z)))
	var up := rmb and one.is_empty() and a < 1.35
	hurt_at = 0.0
	if up and raised < 0.24:
		Snd.say("parry")
		hold(0.13)
		shove = u * 1.2
		give = {"name": "parry", "t": 0.0, "dur": 0.42}
		chain = 0
		parried = 1.0
		Edge.strike(p - u * 0.62 + Vector3(0, 1.15, 0), 1.0)
		Bits.burst("spark", p - u * 0.6 + Vector3(0, 1.1, 0), 14)
		return "parry"
	if up:
		var sh := kind == "sword"
		d *= (0.2 if sh else 0.5) * (1.6 if heavy else 1.0)
		tire((10.0 if sh else 18.0) * (1.8 if heavy else 1.0))
		Snd.say("block")
		hold(0.06)
		shove = u * (3.5 if heavy else 1.5)
		give = {"name": "blockhard" if heavy else "block", "t": 0.0, "dur": 0.40}
	else:
		Snd.say("hurt")
		Snd.say("big", 0.6)
		hold(0.08)
		shove = u * (6.0 if heavy or d > 14.5 else 2.4)
		flash = clampf(d / 25.0, 0.3, 1.0)
		wind = 0.0
		if heavy or d > 14.5: reel()
		else: one = {"name": SETS[kind] + "_flinch", "t": 0.0, "dur": 0.32, "hit": 2.0, "slow": 0.55, "hurt": true}
	hp -= d
	if hp <= 0.0:
		hp = 0.0
		_die()
	return "block" if up else "hit"

func reel() -> void:
	one = {"name": "hit", "t": 0.0, "dur": 0.42, "hit": 2.0, "slow": 0.4, "hurt": true}

func _die() -> void:
	down = true
	lmb = false
	rmb = false
	step = {}
	Snd.say("die", 1.4)
	one = {"name": "death", "t": 0.0, "dur": 99.0, "hit": 2.0, "root": true}

## He wakes on the shore where he came to land. Nothing is lost.
func rise() -> void:
	if not down or one.name != "death" or one.t < 1.8: return
	p = Vector3(start_p.x, Land.height(start_p.x, start_p.z), start_p.z)
	drawn = p.y
	v = Vector3.ZERO
	ground = true
	yaw = atan2(-9.0 - p.x, 17.0 - p.z)
	view.yaw = yaw
	view.y = NAN
	hp = 100.0
	st = 100.0
	one = {"name": "rise", "t": 0.0, "dur": fig.span("rise") - 0.05, "hit": 2.0, "root": true, "up": true}

func dodge() -> void:
	if not dash.is_empty():
		want_dash = 0.18
		return
	if down or not ground or one.has("root") or not tire(14.0): return
	wind = 0.0
	want = 0.0
	want_dash = 0.0
	step = {}
	Snd.say("dash")
	var w := _way()
	var some := w.length() > 0.1
	var a := atan2(w.x, w.z) if some else yaw + PI
	var facing := rmb or one.has("face")
	var turn := angle_difference(yaw, a)
	dash = {"t": 0.0, "v": Vector3(sin(a), 0, cos(a)), "back": not some, "hop": not some or facing and cos(turn) < 0.4, "clip": "dash"}
	if dash.hop: dash.clip = "hopB" if cos(turn) < -0.5 or not some else "hopL" if turn > 0.0 else "hopR"
	one = {}

# ---------------------------------------------------------------- how he goes

func _key(k: int, n: String) -> float:
	return 1.0 if keys.has(n) or keys.is_empty() and Input.is_physical_key_pressed(k) else 0.0

func _way() -> Vector3:
	var f := _key(KEY_W, "w") - _key(KEY_S, "s")
	var s := _key(KEY_D, "d") - _key(KEY_A, "a")
	if f == 0.0 and s == 0.0: return Vector3.ZERO
	return (Vector3(sin(view.yaw), 0, cos(view.yaw)) * f + Vector3(-cos(view.yaw), 0, sin(view.yaw)) * s).normalized()

func floor_at(x: float, z: float) -> float:
	return maxf(maxf(Land.height(x, z), trees.over(x, z, p.y)), Build.deck(x, z, p.y))

func tick(dt: float) -> void:
	hurt_at += dt
	spent += dt
	raised += dt
	chain_t -= dt
	flash = maxf(0.0, flash - dt * 2.5)
	parried = maxf(0.0, parried - dt * 3.0)
	if want > 0.0:
		want -= dt
		if want > 0.0 and dash.is_empty() and _free(): swing()
	if want_dash > 0.0:
		want_dash -= dt
		if dash.is_empty(): dodge()
	# a stroke goes on
	if not one.is_empty():
		var o := one
		o.t += dt
		if o.has("blow") and not said and o.t > o.dur * o.hit - 0.075:
			said = true
			Snd.say("swish", 1.2 if o.end else 1.0, 0.85 if kind == "axe" else 1.0)
		if not o.has("did") and o.t >= o.dur * o.hit:
			o.did = true
			if o.has("on"): o.on.call()
		if is_same(one, o) and o.t >= o.dur:
			one = {}
			if o.has("up"): down = false
			if o.has("done"): o.done.call()
	if next != "" and one.is_empty(): take(next)
	# the heavy blow, wound up while the button is held
	var hot := rmb and one.is_empty()
	if wind > 0.0:
		if not one.is_empty() or not dash.is_empty() or rmb or kind != "sword": wind = 0.0
		elif not lmb:
			if wind > 0.18: _heavy()
			else: wind = 0.0
		else:
			var w0 := wind
			wind += dt
			var b = target(2.5)
			at = atan2(b.p.x - p.x, b.p.z - p.z) if b != null else null
			if w0 < 0.35 and wind >= 0.35: Snd.say("tell", 1.0, 1.5)
	if hot:
		var b = target(4.0)
		at = atan2(b.p.x - p.x, b.p.z - p.z) if b != null else null
	var facing: bool = hot or wind > 0.0 or one.has("face") or one.has("hurt")
	if one.has("hurt"): at = yaw
	var lv := Sea.level(p.x, p.z) if p.y < 1.0 else -9.0
	var g0 := Land.height(p.x, p.z)
	var wet := maxf(0.0, lv - g0)
	var w := _way()
	var run := _key(KEY_SHIFT, "shift") > 0.0
	if st <= 0.0: winded = true
	elif st > 25.0 or not run: winded = false
	var sp := 0.0
	if w != Vector3.ZERO:
		sp = GUARD if hot or wind > 0.0 else WALK if walk_on and not run else SPRINT if run and not winded and not facing else RUN
		sp *= one.get("slow", 1.0)
	if one.has("root"): sp = 0.0
	if wet > 0.35: sp *= 1.0 - 0.45 * minf(1.0, (wet - 0.35) / 0.8)
	var x := w * sp
	if not dash.is_empty():
		dash.t += dt
		if dash.t > 0.34: dash = {}
		else: x = dash.v * DASH * (1.0 - 0.62 * dash.t / 0.34)
	if not step.is_empty():
		step.t -= dt
		if not dash.is_empty() or step.t < -dt: step = {}
		else: x = step.v
	if shove != Vector3.ZERO:
		x += shove
		shove *= exp(-7.0 * dt)
		if shove.length() < 0.2: shove = Vector3.ZERO
	if ground:
		v.x = x.x
		v.z = x.z
	elif still:
		v.x = x.x * 0.45
		v.z = x.z * 0.45
	# he turns
	var to := yaw
	if facing: to = at if at != null else view.yaw
	elif not dash.is_empty(): to = yaw if dash.back else atan2(dash.v.x, dash.v.z)
	elif sp > 0.0: to = atan2(w.x, w.z)
	if one.has("root"): to = yaw
	var y0 := yaw
	yaw += angle_difference(yaw, to) * (1.0 - exp(-(34.0 if one.has("blow") else 22.0 if facing else 15.0) * dt))
	if dt > 0.0: turned = toward(turned, angle_difference(y0, yaw) / dt, 8.0, dt)
	# he jumps
	want_jump -= dt
	if want_jump > 0.0 and ground and not one.has("root") and not down:
		want_jump = 0.0
		v.y = JUMP
		ground = false
		still = sp == 0.0
		air = 0.0
		jumped = true
		Snd.say("jump", 0.8)
	_move(dt)
	speed = sp
	var moved := Vector2(p.x - _was.x, p.z - _was.z).length() / maxf(dt, 1e-4)
	if dt > 0.002: got = toward(got, moved, 14.0, dt)
	stuck = stuck + dt if sp > 0.2 and ground and dash.is_empty() and got < sp * 0.25 else 0.0
	# strength comes back
	if hurt_at > 8.0 and not down: hp = minf(100.0, hp + dt * 1.5)
	if run and sp > 7.0 and ground: st = maxf(0.0, st - 7.0 * dt)
	elif spent > 0.7: st = minf(100.0, st + (12.0 if hot else 24.0) * dt)
	_show(dt, facing, w, sp)

var _was := Vector3.ZERO

func _move(dt: float) -> void:
	_was = p
	var D := Vector2(v.x, v.z).length() * dt
	var n := maxi(1, ceili(D / 0.12))
	for i in n:
		var nx := p.x + v.x * dt / n
		var nz := p.z + v.z * dt / n
		for k in 3:
			var hit := false
			for q in Things.near(nx, nz):
				var r: float = q[2] + R
				var d := Vector2(nx - q[0], nz - q[1])
				if d.length_squared() < r * r and p.y < q[3] - 0.35 and not p.y + 1.7 < q[4]:
					d = d.normalized() if d.length() > 0.001 else Vector2(1, 0)
					nx = q[0] + d.x * r
					nz = q[1] + d.y * r
					hit = true
			for q in Things.walls:
				if absf(nx - q[0]) + absf(nz - q[1]) > 12.0 or p.y > q[5] - 0.3 or p.y + 1.7 < q[6]: continue
				var e := Vector2(q[2] - q[0], q[3] - q[1])
				var t := clampf(Vector2(nx - q[0], nz - q[1]).dot(e) / maxf(0.001, e.length_squared()), 0.0, 1.0)
				var c := Vector2(q[0], q[1]) + e * t
				var d := Vector2(nx, nz) - c
				if d.length() < q[4] + R:
					d = c + d.normalized() * (q[4] + R)
					nx = d.x
					nz = d.y
					hit = true
			if not hit: break
		var g1 := Land.height(p.x, p.z)
		var g2 := Land.height(nx, nz)
		var run := Vector2(nx - p.x, nz - p.z).length()
		if ground and run > 1e-5 and (g2 - g1) / run > 1.25:
			var q := Land.normal(nx, nz)
			var m := maxf(0.001, Vector2(q.x, q.z).length())
			var out := ((nx - p.x) * q.x + (nz - p.z) * q.z) / m
			nx -= q.x / m * out
			nz -= q.z / m * out
			if Land.height(nx, nz) - g1 > run * 1.25:
				nx = p.x
				nz = p.z
		# no swimming in this piece: where it would reach his chest he goes no deeper
		if g2 < -1.0 and g2 < g1:
			var q := Land.normal(nx, nz)
			var m := Vector2(q.x, q.z)
			if m.length() > 0.001:
				m = m.normalized()
				var out := (nx - p.x) * m.x + (nz - p.z) * m.y
				if out > 0.0:
					nx -= m.x * out
					nz -= m.y * out
			if Land.height(nx, nz) < minf(g1, -1.0) - 0.001:
				nx = p.x
				nz = p.z
		p.x = nx
		p.z = nz
	var fl := floor_at(p.x, p.z)
	if ground:
		if p.y - fl > 0.55 + D * 1.2:
			ground = false
			still = false
			jumped = false
			air = 0.0
			v.y = 0.0
		else: p.y = fl
	if not ground:
		v.y -= G * dt
		p.y += v.y * dt
		air += dt
		if p.y <= fl and v.y <= 0.0:
			p.y = fl
			var hard := -v.y
			land = minf(1.0, hard / 11.0)
			v.y = 0.0
			ground = true
			landed = 0.0
			var lv := Sea.level(p.x, p.z) if fl < 0.4 else -9.0
			if lv - fl > 0.12:
				Bits.splash(p.x, p.z, minf(1.0, hard / 9.0))
				Snd.say("splash", minf(0.8, hard / 10.0))
			elif hard > 4.5:
				Bits.burst("dust", p + Vector3(0, 0.04, 0), 5, 0.5)
				Snd.say("land", minf(1.0, hard / 9.0))
	landed += dt
	# his feet
	if ground and dash.is_empty():
		var q := Vector2(v.x, v.z).length()
		paces += q * dt
		if paces > (1.75 if q > 7.0 else 1.5 if q > 5.0 else 1.15 if q > 2.6 else 0.72):
			paces = 0.0
			side = -side
			Bits.it.step(p.x, p.z, yaw + off, side, q)

func _show(dt: float, facing: bool, w: Vector3, sp: float) -> void:
	drawn = toward(drawn, p.y, 28.0, dt) if ground else p.y
	drawn = clampf(drawn, p.y - 0.35, p.y + 0.35)
	land = toward(land, 0.0, 9.0, dt)
	var hop := 0.0
	if not dash.is_empty() and dash.hop: hop = sin(PI * minf(1.0, dash.t / 0.34)) * 0.15
	lean = toward(lean, clampf(turned * -0.035, -0.20, 0.20) if sp > 4.0 and ground and not facing else 0.0, 7.0, dt)
	position = Vector3(p.x, drawn - land * 0.05 + hop, p.z)
	rotation = Vector3(0, yaw, lean)
	var set_: String = SETS[kind]
	var going := sp > 0.2 and stuck < 0.12 and ground and dash.is_empty()
	var legs := []
	var body: Variant = null
	var quick := 0.13
	idle_t += dt
	if going:
		if facing:   # his face to the foe, his legs any way
			var a := angle_difference(yaw, atan2(w.x, w.z))
			var f := cos(a)
			var s := sin(a)
			var c1 := set_ + ("_guardF" if f >= 0.0 else "_guardB")
			var c2 := set_ + ("_guardL" if s > 0.0 else "_guardR")
			var c: Dictionary = fig.clips[c1]
			fig.phase = fposmod(fig.phase + dt * sp / lerpf(c.speed * c.cyc, fig.clips[c2].speed * fig.clips[c2].cyc, absf(s)), 1.0)
			var u := absf(s) / (absf(s) + absf(f))
			legs = [c1, fig.phase, c2, u] if u < 0.5 else [c2, fig.phase, c1, 1.0 - u]
		else:
			var n := set_ + ("_walk" if sp < 2.6 else "_run" if sp < 7.2 else "_sprint")
			var c: Dictionary = fig.clips[n]
			fig.phase = fposmod(fig.phase + dt * sp / c.speed / c.cyc, 1.0)
			legs = [n, fig.phase]
			quick = 0.18
	elif not ground and (jumped or air > 0.12):
		var n := set_ + ("_jump" if still else "_jumprun")
		legs = [n, minf(air if jumped else 0.38 + air, 0.80)]
		quick = 0.08
	elif landed < 0.32 and jumped:
		legs = [set_ + "_jump", 0.80 + landed]
		quick = 0.06
	if not ground: fig.phase = 0.2
	if down or one.has("root"):
		legs = [one.name, one.t]
	elif not dash.is_empty():
		legs = [set_ + "_" + dash.clip, dash.t]
		quick = 0.05
		fig.phase = 0.05
	elif not one.is_empty():
		body = [one.name, one.t]
		quick = 0.05
		if legs.is_empty():
			legs = [one.name, one.t]
			body = null
	elif wind > 0.0:
		body = ["heavyhold", wind]
		if legs.is_empty(): legs = body
	elif not give.is_empty() and rmb:
		give.t += dt
		body = [set_ + "_" + give.name, give.t]
		quick = 0.03
		if legs.is_empty(): legs = body
		if give.t > give.dur: give = {}
	elif rmb and legs.is_empty():
		legs = [set_ + "_guard", idle_t]
		quick = 0.09
	elif legs.is_empty(): legs = [set_ + "_idle", idle_t]
	if not rmb: give = {}
	if body != null and body[0] == legs[0]: body = null
	var n2: String = body[0] if body != null else legs[0]
	var h: Array = fig.clips[n2].hands.split(",") if fig.clips[n2].has("hands") else ["loose", "loose"]
	fig.hands("fist" if held.has("R") else h[0], "fist" if held.has("arm") else h[1])
	fig.show_pose(dt, legs, body, quick)
	# he bends into a sprint and out of a steep turn by himself; his feet stand on the ground as it lies
	fig.plant(dt, floor_at, 0.0 if down or not ground else 1.0)
	fig.done(dt, 1.0 if one.has("blow") and one.end else 0.9 if facing else 0.0, one.has("hurt"), down and not one.has("up") and one.t > 0.9)

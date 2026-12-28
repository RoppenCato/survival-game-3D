class_name Trial
extends RefCounted
## The trial piece's fight, over the new hero: what he strikes and how he is struck, one swordsman and the trees. It stands in until src/fight.gd carries the fight,
## and goes then. What is worth copying for it is `before`: how his hands, his stance and his strokes are told him each frame (docs/state/figures.md).

static var STROKE := {"cut1": [Strokes.TRACK.cut1, 0.42, 0.32], "cut2": [Strokes.TRACK.cut2, 0.42, 0.33], "cut3": [Strokes.TRACK.cut3, 0.56, 0.34], "heavy": [Strokes.TRACK.heavy, 0.52, 0.22],
	"club": [Strokes.TRACK.club, 0.50, 0.34], "chop": [Strokes.TRACK.chop, 0.62, 0.50]}
const ARM := {"sword": {"d": 9.0, "reach": 1.5, "k": 1.0, "cost": 5.0}, "axe": {"d": 7.0, "reach": 1.4, "k": 1.1, "cost": 5.0}, "fist": {"d": 3.0, "reach": 1.1, "k": 0.7, "cost": 3.0}}
## The shield by his side: hanging at rest, up before the ribs as he walks, higher and further out as he runs.
static var SIDE := _slab(Vector3(0.96, 0.10, 0.26), Vector3(-0.22, -0.55, 0.80), Vector3(0.36, 0.95, 0.20), {"k": 16.0, "sway": 1.0})
static var SIDEW := _slab(Vector3(0.92, 0.06, 0.38), Vector3(-0.34, -0.30, 0.89), Vector3(0.34, 1.02, 0.26), {"k": 16.0, "bob": 0.5})
static var SIDERUN := _slab(Vector3(0.86, 0.10, 0.50), Vector3(-0.50, 0.02, 0.86), Vector3(0.29, 1.12, 0.32), {"k": 18.0, "bob": 1.0})
## What he holds is carried, not waved about: low as he stands or walks, forward as he runs. No p: the hand stays where the movements have it, and only turns.
const LOW := {"y": Vector3(-0.12, -0.42, 0.90), "x": Vector3(0, -0.90, -0.42), "k": 14.0, "m": 0.85}
const HIGH := {"y": Vector3(-0.16, 0.06, 0.98), "x": Vector3(0, -0.98, 0.06), "k": 14.0, "m": 0.85}
const HOPR := {"p": Vector3(-0.36, 1.00, 0.22), "y": Vector3(-0.25, 0.45, 0.86), "x": Vector3(0, -0.88, 0.46), "k": 30.0, "e": Vector3(-0.7, -0.6, -0.4)}
const OPEN := {"p": Vector3(0.23, 1.10, 0.40), "y": Vector3(-0.35, 0.60, 0.70), "x": Vector3(-0.2, 0.7, -0.7), "k": 30.0, "e": Vector3(0.40, -0.9, -0.2)}
const OUT := {"p": Vector3(0.50, 1.12, 0.22), "y": Vector3(0.55, 0.35, 0.75), "x": Vector3(0, 0.8, -0.5), "k": 34.0, "e": Vector3(0.6, -0.8, -0.2)}

static func _slab(n: Vector3, f: Vector3, at_: Vector3, more: Dictionary) -> Dictionary:
	var d := {"p": at_, "x": f, "y": f.cross(n), "e": Vector3(0.45, -0.55, -0.7)}
	d.merge(more)
	return d

var h: Hero
var trees: Trees
var foes: Array = []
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
var chain := 0
var chain_t := 0.0
var wind := 0.0
var next := ""
var pause := 0.0
var keys := {}
var start_p := Vector3.ZERO
var winded := false
var flash := 0.0
var said := false
var give0 := {}

func _init(him: Hero) -> void:
	h = him

func take(k: String) -> void:
	if h.down: return
	next = k if not h.one.is_empty() else ""   # in the middle of a stroke: as soon as it is done
	if next != "": return
	kind = k
	h.give("R", {"sword": "woodSword", "axe": "stoneAxe"}.get(k))
	h.give("arm", "shield" if k == "sword" else null)
	h.give("shieldBack", "shield" if k != "sword" else null)
	h.give("hip", "woodSword" if k == "axe" else "stoneAxe" if k == "sword" else null)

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
		var dx: float = q.p.x - h.p.x
		var dz: float = q.p.z - h.p.z
		var d := Vector2(dx, dz).length() - Foe.R
		if d > reach + 0.9 or absf(q.p.y - h.p.y) > 1.8: continue
		var a := absf(angle_difference(h.view.yaw, atan2(dx, dz)))
		if a > 1.25 and d > 0.7: continue
		if d + a < m:
			m = d + a
			b = q
	return b

func _free() -> bool:   # he may strike again as soon as the last blow has done its work
	return h.one.is_empty() or h.one.has("blow") and h.one.t > h.one.dur * h.one.hit + 0.10

func _step_in(foe: Variant, reach: float, t: float, most: float) -> void:
	var d := Vector2(foe.p.x - h.p.x, foe.p.z - h.p.z)
	var g := minf(most, d.length() - Foe.R - reach * 0.62)
	d = d.normalized() * g / t
	h.step = {"x": d.x, "z": d.y, "t": t} if g > 0.05 else null

func press(on: bool) -> void:
	lmb = on
	if on: swing()

func guard(on: bool) -> void:
	if on and not rmb: raised = 0.0
	rmb = on

func swing() -> void:
	if h.down: return
	if not h.dash.is_empty() or not _free():
		want = 0.32
		return
	want = 0.0
	var A: Dictionary = ARM[kind]
	var foe = target(A.reach + 0.75)
	var thing := {}
	if foe == null:
		thing = trees.before(h.p, h.view.yaw)
		if thing.is_empty(): thing = trees.before(h.p, h.yaw)
	if (kind != "axe" or foe != null) and not tire(A.cost): return
	if foe != null: h.at = atan2(foe.p.x - h.p.x, foe.p.z - h.p.z)
	elif thing: h.at = atan2(thing.x - h.p.x, thing.z - h.p.z)
	else: h.at = null
	chain = (chain + 1) % (3 if kind == "sword" else 2) if chain_t > 0.0 else 0
	var end := chain == 2
	var n: String = ["cut1", "cut2", "cut3"][chain] if kind == "sword" else "club" if foe != null or kind == "fist" else "chop"
	var S: Array = STROKE[n]
	var dur: float = 0.38 if kind == "fist" else S[1]
	var lands: float = 0.34 if kind == "fist" else S[2]
	if foe != null: _step_in(foe, A.reach, dur * lands, 1.35 if end else 1.05)
	elif thing and kind == "axe" and h.speed < 0.3:
		var d := Vector2(thing.x - h.p.x, thing.z - h.p.z)
		var g := clampf(d.length() - thing.r - 0.96, -0.4, 0.6)
		d = d.normalized() * g / (dur * lands)
		if absf(g) > 0.04: h.step = {"x": d.x, "z": d.y, "t": dur * lands}
	said = false
	var o := h.act(n if kind != "fist" else "attack1", {"dur": dur, "hit": lands, "k": 42.0, "blow": true, "slow": 0.5, "face": true, "end": end,
		"on": func():
			chain_t = 0.62
			_land(thing, 1.5 if end else 1.0, end),
		"done": func():
			h.at = null
			if lmb and kind != "sword": swing()
			elif lmb: wind = 0.001})
	if kind == "fist":
		o.up = "idle"
		o.fist = "L" if chain == 1 else "R"
	else: o.track = S[0]

func _heavy() -> void:
	if not tire(12.0):
		wind = 0.0
		return
	var A: Dictionary = ARM.sword
	var foe = target(A.reach + 1.4)
	var full := wind >= 0.35
	h.at = atan2(foe.p.x - h.p.x, foe.p.z - h.p.z) if foe != null else null
	var S: Array = STROKE.heavy
	if foe != null: _step_in(foe, A.reach, S[1] * S[2], 1.7)
	wind = 0.0
	said = true
	Snd.say("heavy")
	h.act("heavy", {"track": S[0], "dur": S[1], "hit": S[2], "k": 44.0, "blow": true, "slow": 0.3, "face": true, "end": true,
		"on": func(): _land({}, 2.4 if full else 1.6, true),
		"done": func():
			h.at = null
			chain = 2
			chain_t = 0.3})

func _land(thing: Dictionary, m: float, big: bool) -> void:
	var A: Dictionary = ARM[kind]
	var hit := 0
	var stopped := 0
	for q in foes:
		if not q.alive: continue
		var d := Vector2(q.p.x - h.p.x, q.p.z - h.p.z)
		var D := maxf(0.01, d.length())
		var e := D - Foe.R
		var a := absf(angle_difference(h.yaw, atan2(d.x, d.y)))
		if e > A.reach + (0.35 if big else 0.1) or a > (1.7 if e < 0.4 else 1.05): continue
		hit += 1
		var open: bool = q.open > 0.0
		var u := Vector3(d.x / D, 0, d.y / D)
		if q.hurt(A.d * m * (1.5 if open else 1.0) * randf_range(0.9, 1.1), h.p, A.k * (1.8 if big else 0.85)) == "held":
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
	if not h.dash.is_empty() or h.down: return "miss"
	var u := Vector3(h.p.x - b.p.x, 0, h.p.z - b.p.z).normalized()
	var a := absf(angle_difference(h.yaw, atan2(-u.x, -u.z)))
	var up := rmb and h.one.is_empty() and a < 1.35
	hurt_at = 0.0
	if up and raised < 0.24:
		Snd.say("parry")
		hold(0.13)
		h.shove = u * 1.2
		give0 = {"K": Strokes.PARRY, "t": 0.0, "dur": 0.42}
		chain = 0
		Edge.strike(h.p - u * 0.62 + Vector3(0, 1.15, 0), 1.0)
		Bits.burst("spark", h.p - u * 0.6 + Vector3(0, 1.1, 0), 14)
		return "parry"
	if up:
		var sh := kind == "sword"
		d *= (0.2 if sh else 0.5) * (1.6 if heavy else 1.0)
		tire((10.0 if sh else 18.0) * (1.8 if heavy else 1.0))
		Snd.say("block")
		hold(0.06)
		h.shove = u * (3.5 if heavy else 1.5)
		h.body.knock(u.x, u.z, 0.5)
		give0 = {"K": Strokes.BLOCK, "t": 0.0, "dur": 0.40}
	else:
		Snd.say("hurt")
		Snd.say("big", 0.6)
		hold(0.08)
		h.shove = u * (6.0 if heavy or d > 14.5 else 2.4)
		h.body.knock(u.x, u.z, 1.6 if heavy else 1.0)
		h.fig.flash(0.24)
		flash = clampf(d / 25.0, 0.3, 1.0)
		wind = 0.0
		if heavy or d > 14.5: reel()
		else: h.act("idle", {"track": Strokes.TRACK.flinch, "dur": 0.30, "hit": 2.0, "slow": 0.55, "hurt": true})
	hp -= d
	if hp <= 0.0:
		hp = 0.0
		_die()
	return "block" if up else "hit"

func reel() -> void:
	h.act("hit", {"from": 0.05, "to": 0.75, "dur": 0.42, "hit": 2.0, "k": 34.0, "slow": 0.4, "hurt": true})

func _die() -> void:
	h.down = true
	lmb = false
	rmb = false
	h.step = null
	Snd.say("die", 1.4)
	h.act("death", {"dur": h.fig.span("death") * 0.8, "hit": 2.0, "root": true, "stay": true, "k": 14.0})

## He wakes on the shore where he came to land. Nothing is lost.
func rise() -> void:
	if not h.down or h.one.get("name") != "death" or h.one.t < 1.8: return
	h.place(start_p, atan2(-9.0 - start_p.x, 17.0 - start_p.z))
	h.view.yaw = h.yaw
	h.view.y = NAN
	hp = 100.0
	st = 100.0
	h.down = false
	h.act("standup", {"dur": 3.0, "hit": 2.0, "root": true})

func dodge() -> void:
	if not h.dash.is_empty():
		want_dash = 0.18
		return
	if h.down or not h.ground or h.one.has("root") or not tire(14.0): return
	wind = 0.0
	want = 0.0
	want_dash = 0.0
	h.step = null
	Snd.say("dash")
	h.want_dash = true

# ---------------------------------------------------------------- what is told him before he moves

func before(dt: float) -> void:
	var I: Hands = Main.it.hands
	if not keys.is_empty():
		for n in I.k: I.k[n] = 1.0 if keys.has(n) else 0.0
	hurt_at += dt
	spent += dt
	raised += dt
	chain_t -= dt
	flash = maxf(0.0, flash - dt * 2.5)
	if want > 0.0:
		want -= dt
		if want > 0.0 and h.dash.is_empty() and _free(): swing()
	if want_dash > 0.0:
		want_dash -= dt
		if h.dash.is_empty(): dodge()
	var o := h.one
	if o.has("blow") and not said and o.t > o.dur * o.hit - 0.075:
		said = true
		Snd.say("swish", 1.2 if o.end else 1.0, 0.85 if kind == "axe" else 1.0)
	if next != "" and o.is_empty(): take(next)
	if h.shove == Vector3.ZERO: h.shove = null
	h.facing = false
	h.stance = null
	h.guarding = false
	h.twist = 0.0
	h.pitch = 0.0
	var own := not h.down and not h.swim
	var shield := h.in_hand.has("arm")
	var hopping: bool = not h.dash.is_empty() and h.dash.hop
	var fast := h.speed > 4.9
	h.reach = {"R": null, "L": null}
	if own and h.in_hand.has("R") and not o.has("root") and not o.has("hurt"): h.reach.R = HOPR if hopping else HIGH if fast or not h.dash.is_empty() else LOW
	if own and shield: h.reach.L = SIDEW if hopping or not h.dash.is_empty() else SIDERUN if fast or not h.ground else SIDEW if h.speed > 0.4 else SIDE
	var near: Variant = null
	var far := 14.0
	for f in foes:
		if f.awake() and f.d < far:
			far = f.d
			near = f
	h.alert = near != null and far < 8.0
	h.look = near.p + Vector3(0, 1.4, 0) if near != null else null
	if h.alert and own and h.dash.is_empty() and h.speed <= 0.4: h.stance = Strokes.POSE.ready if shield else Strokes.POSE.readyBare if h.in_hand.has("R") else Strokes.without(Strokes.POSE.readyBare, "RL")
	if o.has("hurt") and o.get("track") != null:
		h.twist = 0.50 * maxf(0.0, 1.0 - o.t / o.dur)
		if not shield: h.reach.L = OUT
	if o.has("blow") and o.get("track") != null and o.track.one and not shield: h.reach.L = OPEN
	if o.has("fist"): _punch(o)
	# the guard
	if rmb and own and h.dash.is_empty():
		h.facing = true
		var b = target(4.0)
		h.at = atan2(b.p.x - h.p.x, b.p.z - h.p.z) if b != null else null
		if o.is_empty():
			h.guarding = true
			h.stance = Strokes.POSE.wall if shield else Strokes.POSE.blade if h.in_hand.has("R") else Strokes.POSE.fists
			if not give0.is_empty():
				give0.t += dt
				var u: float = give0.t / give0.dur
				if u >= 1.0: give0 = {}
				elif shield:
					h.stance = Strokes.without(Strokes.POSE.wall, "L")
					h.reach.L = Strokes.board_at(give0.K, u)
					h.reach.L.k = 140.0
	else: give0 = {}
	# the heavy blow, wound up while the button is held
	if wind > 0.0:
		if not o.is_empty() or not h.dash.is_empty() or rmb or kind != "sword": wind = 0.0
		elif not lmb:
			if wind > 0.18: _heavy()
			else: wind = 0.0
		else:
			var w0 := wind
			wind += dt
			h.facing = true
			var b = target(2.5)
			h.at = atan2(b.p.x - h.p.x, b.p.z - h.p.z) if b != null else null
			h.stance = Strokes.POSE.wind
			if w0 < 0.35 and wind >= 0.35: Snd.say("tell", 1.0, 1.5)
	h.fist = o.has("fist") or rmb and not h.in_hand.has("R")
	h.fists()
	var run: bool = I.k.shift > 0.0
	if st <= 0.0: winded = true
	elif st > 25.0 or not run: winded = false
	I.wind = not winded
	if hurt_at > 8.0 and not h.down: hp = minf(100.0, hp + dt * 1.5)
	if h.fast and h.ground: st = maxf(0.0, st - 7.0 * dt)
	elif spent > 0.7: st = minf(100.0, st + (12.0 if h.guarding else 24.0) * dt)

## Straight from the shoulder, the other hand kept up.
func _punch(o: Dictionary) -> void:
	var u: float = o.t / o.dur
	var e := pow(u / o.hit, 1.6) if u < o.hit else maxf(0.0, 1.0 - (u - o.hit) / 0.42)
	var q := 1.0 if o.fist == "L" else -1.0
	h.stance = Strokes.without(Strokes.POSE.fists, "RL")
	h.twist = 0.35 * e - q * (0.62 * e - 0.12)
	h.reach.R = {"p": Vector3(-0.10, 1.31, 0.28), "y": Vector3(0.40, 0.55, -0.62), "x": Vector3(0.15, 0.74, 0.66), "k": 50.0, "e": Vector3(-0.55, -0.85, 0.1)}
	h.reach.L = {"p": Vector3(0.12, 1.35, 0.42), "y": Vector3(-0.40, 0.55, -0.62), "x": Vector3(-0.15, 0.74, 0.66), "k": 50.0, "e": Vector3(0.55, -0.85, 0.1)}
	h.reach[o.fist] = {"p": Vector3(q * 0.12 * (1.0 - e) + q * 0.02, 1.30 + 0.06 * e, 0.26 + 0.60 * e), "y": Vector3(-q * (0.4 + 0.6 * e), 0.55 - 0.3 * e, -0.62 * (1.0 - e)),
		"x": Vector3(0, 0.74 * (1.0 - e), 0.66 + 0.34 * e), "k": 90.0 * minf(1.0, 0.35 + o.t / 0.045 * 0.65), "e": Vector3(q * 0.7, -0.7, 0.1)}

class_name Foes
extends Node3D
## How what hunts him fights: wolves, the Old Man of the flax, and men with weapons. What each is and does stands in the tables below; `mind` moves it.
## One rule for all: near him they wait their turn and only so many strike at once; every blow is told by a drawing back that can be seen and heard,
## falls where it was aimed, and leaves whoever struck it open.

static var it: Foes

## How many may be striking at once, and how long between the beginnings of two men's blows (so that both can be answered).
static var turns := {"n": 2, "gap": 0.55, "last": -9.0}
static var clock := 0.0

## What makes them more than a queue: how a man answers one who only hammers, and how men beside a parry or a finishing blow take it.
const WAYS := {
	"poise": 1.7,          ## seconds after a blow in which a man stands the next light one and answers it
	"learn": 0.13,         ## how much likelier the shield goes up for each quick blow in a row
	"arc": 1.0,            ## a raised shield covers this much to either side of him: from beyond it he is struck (Robin, 2026-12-28)
	"turn": 2.4,           ## behind it he turns no quicker than this, so that one can get round him
	"up": [1.3, 2.5], "down": [0.9, 1.9],      ## so long he holds it up when his man is near, and so long he then lets it hang
	"press": 3, "press_gap": 0.5,      ## after this many quick blows in a row the others no longer wait so long for their turn, and one more of them comes
	"riposte": 0.55,       ## how often a man whose shield has just held strikes back at once
	"shock": 3.6, "shock_t": 0.45,     ## a parry makes the other men this near flinch
	"fear": 6.0, "fear_t": 0.8,        ## a finishing blow makes them stand and stare
	"no_guard": 2.4}       ## after a bash or a broken guard the shield stays down this long

# ---------------------------------------------------------------- the tables

## A blow. n: its movement; w: its drawing back; at: the part of the movement where it strikes; wind: seconds of drawing back; dur: of the blow; hit: the part of
## it when it lands; from, least: how near it begins; reach, arc: whom it finds; go: how fast it carries him who strikes; rest: how long he stands open after it;
## d: how hard, against his common blow; then: the one that may follow; link: only ever follows; heavy; thrust; bash; shot; ring: a slam that shakes the ground round it.
static func _blow(o: Dictionary) -> Dictionary:
	return {"arc": 0.95, "k": 1.0, "d": 1.0, "least": 0.0, "n": "attack", "w": "windup", "at": 0.5}.merged(o, true)

## The movements men strike with: a, b where the cut begins and ends in it, at where it strikes.
const CUT1 := {"c": "attack1", "a": 0.02, "b": 0.50, "at": 0.14}
const CUT2 := {"c": "attack2", "a": 0.02, "b": 0.50, "at": 0.17}
const OVER := {"c": "overhead", "a": 0.08, "b": 1.0, "at": 0.46}
const SHIELD := {"c": "block", "a": 0.0, "b": 1.0, "at": 0.4}
const DRAW := {"c": "bow_draw", "a": 0.1, "b": 1.0, "at": 0.5}

## So far apart, middle to middle, the end of what a man strikes with is at the other's chest; he comes on until it is, and a blow that falls short does not count.
const MEETS := {"raidSpear": 2.16, "ironSword": 1.42, "raidAxe": 1.18, "cudgel": 1.30, "bash": 1.05}
const SHORT := 0.30        ## and this much further off it still finds him
const LATE := 0.06         ## so long after its time, a part of the blow, he may still be coming on

## Where he has to stand for it: his breast, or the shield held out before it.
static func meets(b: Foe) -> float:
	var board: bool = b.him.up > 0.0 if b.him is Foe else Fight.rmb and Fight.shielded()
	return (MEETS.bash if b.a.has("bash") else MEETS.get(b.K.arms.get("R"), 1.5)) + (0.26 if board else 0.0)

static func _man(o: Dictionary) -> Dictionary:
	return {"foe": true, "man": true, "see": 14.0, "run": 4.6, "trot": 2.6, "r": 0.34, "len": 0.2, "tall": 1.8, "scale": 1.0, "pace": [1.43, 3.77, 2.55],
		"ring": 3.6, "wait": [0.5, 1.6], "voice": "man", "arms": {}}.merged(o, true)

## hp, dmg; see: how far it notices him; run, trot; r: how thick; len: how long; tall; pace: the speeds its walk, run and trot were made for; ring: how near it
## waits; wait: seconds between its turns; fears: a held torch keeps it off; firm: a light blow does not stop what it has begun; block: how often it guards; spring: how often it leaps back out of reach when it is cut;
## flanks: it goes round him and comes in from where he does not look; bites: a bite that has gone home is let go at once, and it is out of his reach again.
## The numbers of 2026-12-29 (Robin: "All the animals are very easy to kill and deal very little damage"): docs/state/combat.md, "The beasts, weighed".
static var FOE := {
	"wolf": {"n": "Wolf", "foe": true, "hp": 78.0, "dmg": 28.0, "see": 15.0, "run": 7.6, "trot": 4.3, "r": 0.46, "len": 0.74, "tall": 0.93, "scale": 1.0, "pace": [0.9, 7.3, 2.45],
		"ring": 4.6, "wait": [0.8, 2.0], "voice": "wolf", "fears": true, "spring": 0.65, "flanks": true, "bites": true, "atk": [
			_blow({"at": 0.53, "wind": 0.50, "dur": 0.46, "hit": 0.42, "from": 4.4, "reach": 1.21, "go": 9.5, "rest": 0.85}),
			_blow({"at": 0.53, "wind": 0.34, "dur": 0.36, "hit": 0.45, "from": 1.7, "reach": 1.11, "go": 3.2, "rest": 0.6, "d": 0.8})]},
	"bear": {"n": "The Old Man", "foe": true, "boss": true, "hp": 540.0, "dmg": 60.0, "see": 17.0, "run": 6.0, "trot": 3.8, "r": 0.95, "len": 1.1, "tall": 1.5, "scale": 1.0,
		"pace": [0.8, 5.3, 2.6], "ring": 5.2, "wait": [0.3, 1.0], "voice": "bear", "firm": true, "atk": [
			_blow({"n": "attack2", "w": "windup2", "at": 0.27, "wind": 0.72, "dur": 0.62, "hit": 0.34, "from": 2.6, "reach": 1.9, "arc": 1.25, "go": 6.5, "rest": 1.1}),
			_blow({"n": "attack", "w": "windup", "at": 0.42, "wind": 0.98, "dur": 0.66, "hit": 0.32, "from": 3.2, "reach": 2.5, "arc": 1.9, "go": 2.0, "rest": 1.45, "d": 1.25, "ring": 2.6, "heavy": true}),
			_blow({"n": "attack2", "w": "windup2", "at": 0.27, "wind": 0.55, "dur": 0.95, "hit": 0.72, "from": 9.5, "least": 5.0, "reach": 1.8, "go": 10.5, "gal": 0.76, "rest": 1.5, "d": 1.1})]}}

## Men: what each carries says how he fights.
static var MEN := {
	"farmer": _man({"n": "A farmer with a cudgel", "hp": 45.0, "dmg": 9.0, "ring": 4.2, "wait": [1.0, 2.4], "arms": {"R": "cudgel"}, "atk": [
		_blow({"clip": OVER, "wind": 0.70, "dur": 0.50, "hit": 0.35, "from": 2.0, "reach": 1.25, "go": 1.5, "rest": 1.1})]}),
	"axeman": _man({"n": "An axeman", "hp": 70.0, "dmg": 16.0, "block": 0.55, "arms": {"R": "raidAxe", "arm": "roundShield_1"}, "atk": [
		_blow({"clip": CUT1, "wind": 0.50, "dur": 0.42, "hit": 0.34, "from": 2.1, "reach": 1.35, "go": 2.4, "rest": 0.75}),
		_blow({"clip": OVER, "wind": 0.78, "dur": 0.52, "hit": 0.35, "from": 2.3, "reach": 1.45, "go": 2.8, "rest": 1.0, "d": 1.5, "heavy": true})]}),
	"spearman": _man({"n": "A spearman", "hp": 62.0, "dmg": 14.0, "ring": 4.4, "block": 0.4, "arms": {"R": "raidSpear", "arm": "roundShield_2"}, "atk": [
		_blow({"thrust": true, "clip": CUT1, "wind": 0.52, "dur": 0.40, "hit": 0.35, "from": 3.3, "reach": 2.55, "arc": 0.5, "go": 2.2, "rest": 0.8}),
		_blow({"thrust": true, "clip": CUT1, "wind": 0.40, "dur": 0.60, "hit": 0.55, "from": 5.4, "least": 3.6, "reach": 2.4, "arc": 0.5, "go": 9.5, "rest": 1.1, "d": 1.2})]}),
	"sword": _man({"n": "A swordsman", "hp": 80.0, "dmg": 14.0, "block": 0.65, "wait": [0.4, 1.2], "arms": {"R": "ironSword", "arm": "roundShield_3"}, "atk": [
		_blow({"clip": CUT1, "wind": 0.42, "dur": 0.38, "hit": 0.34, "from": 2.2, "reach": 1.45, "go": 2.6, "rest": 0.6, "then": 1}),
		_blow({"clip": CUT2, "wind": 0.24, "dur": 0.40, "hit": 0.36, "from": 2.6, "reach": 1.45, "go": 2.8, "rest": 0.85, "link": true})]}),
	"berserk": _man({"n": "A berserker", "hp": 95.0, "dmg": 18.0, "run": 5.4, "ring": 2.8, "wait": [0.1, 0.5], "firm": true, "arms": {"R": "raidAxe", "L": "raidAxe"}, "atk": [
		_blow({"clip": CUT1, "wind": 0.36, "dur": 0.36, "hit": 0.36, "from": 2.6, "reach": 1.35, "go": 4.4, "rest": 0.4, "then": 1}),
		_blow({"clip": CUT2, "wind": 0.20, "dur": 0.36, "hit": 0.36, "from": 3.0, "reach": 1.35, "go": 3.6, "rest": 0.4, "link": true, "then": 2}),
		_blow({"clip": OVER, "wind": 0.34, "dur": 0.50, "hit": 0.36, "from": 3.0, "reach": 1.45, "go": 3.6, "rest": 1.35, "link": true, "d": 1.4, "heavy": true})]}),
	"captain": _man({"n": "A ship's captain", "boss": true, "hp": 170.0, "dmg": 19.0, "block": 0.7, "firm": true, "wait": [0.3, 1.0], "arms": {"R": "ironSword", "arm": "roundShield_3"}, "atk": [
		_blow({"clip": CUT1, "wind": 0.46, "dur": 0.38, "hit": 0.34, "from": 2.3, "reach": 1.5, "go": 2.8, "rest": 0.6, "then": 1}),
		_blow({"clip": CUT2, "wind": 0.24, "dur": 0.38, "hit": 0.36, "from": 3.0, "reach": 1.5, "go": 2.8, "rest": 0.6, "link": true, "then": 2}),
		_blow({"clip": OVER, "wind": 0.46, "dur": 0.52, "hit": 0.35, "from": 3.0, "reach": 1.6, "go": 3.2, "rest": 1.2, "link": true, "d": 1.5, "heavy": true}),
		_blow({"bash": true, "clip": SHIELD, "wind": 0.30, "dur": 0.34, "hit": 0.35, "from": 1.5, "reach": 1.0, "go": 4.0, "rest": 0.5, "d": 0.45})]}),
	"archer": _man({"n": "An archer", "hp": 45.0, "dmg": 13.0, "ring": 13.0, "wait": [0.6, 1.4], "shoots": true, "arms": {"L": "bow"}, "atk": [
		_blow({"shot": true, "clip": DRAW, "wind": 1.15, "dur": 0.35, "hit": 0.10, "from": 26.0, "reach": 0.0, "go": 0.0, "rest": 0.9})]})}

# ---------------------------------------------------------------- what they do

static func quiet(b: Foe) -> bool:
	return b.st == "graze" or b.st == "leave"

## How many are striking now.
static func busy(list: Array) -> int:
	var n := 0
	for b: Foe in list:
		if b.alive and b.K.has("atk") and (b.st == "wind" or b.st == "strike"): n += 1
	return n

static func _begin(b: Foe, blow: Dictionary, wind: float) -> void:
	b.a = blow
	b.up = minf(b.up, 0.0)      # nobody strikes from behind his board: this is when he can be struck
	b.st = "wind"
	b.wt = wind
	b.t = wind
	b.kept = 0.0
	b.stroke = {"n": b.stroke.get("n", 0) + 1}
	b.stung = 0
	if b.him is Foe: b.him.beset = clock
	else: turns.last = clock

## When a blow was last begun at him, whoever he is.
static func _last(h: Variant) -> float: return h.beset if h is Foe else turns.last

## The blow of his that is on its way, or null: the hero's, or one another man is drawing back for.
static func _coming(h: Variant) -> Variant:
	if h is Foe: return h.stroke if h.st == "wind" and h.t < 0.30 and not h.a.has("shot") else null
	return h.one if h.one.has("blow") else null

## What one of them does now. Gives [how fast, which way it means to face, how quickly it turns there], or an empty list when it is at peace; `b.side` is a step sideways.
static func mind(b: Foe, dt: float, h: Variant, list: Array) -> Array:
	var K := b.K
	var dx: float = h.p.x - b.p.x
	var dz: float = h.p.z - b.p.z
	var d := b.td
	var aw := atan2(dx, dz)
	var away := absf(angle_difference(b.yaw, aw))
	var level: bool = absf(h.p.y - b.p.y) < (16.0 if K.has("shoots") else 2.6)      # an arrow goes up and down as well
	b.side = 0.0
	b.cd -= dt
	b.up -= dt
	b.no_up -= dt
	b.pz -= dt
	var A: Dictionary = b.a
	var scared: bool = K.has("fears") and Fight.torch_lit() and not b.cave
	if b.st == "leave":
		if d > 70.0 or b.t < 0.0: b.off = true
		return [K.run, aw + PI, 4.0]
	if b.brain == null and b.st != "graze" and b.st != "dead" and (h.down or Beasts.at_peace() or b.p.distance_to(Vector3(b.hx, b.p.y, b.hz)) > b.leash and b.grudge <= 0.0):
		b.st = "graze"
		b.t = 1.0
		b.a = {}
	if b.st == "graze": return []
	if b.dummy: return [0.0, aw, 4.0]
	match b.st:
		"scared":   # it has been burnt
			if b.t < 0.0:
				b.st = "close"
				b.cd = 1.2 + b.rng.randf()
			return [K.run * 0.85, aw + PI, 7.0]
		"rouse":   # it has seen him
			if b.t < 0.0:
				b.st = "close"
				b.cd = b.rng.randf() * 0.6
			return [0.0, aw, 8.0]
		"rest":
			var want := aw if b.t < 0.3 else b.yaw
			if b.t < 0.0:
				b.st = "close"
				b.a = {}
				b.cd = lerpf(K.wait[0], K.wait[1], b.rng.randf()) * b.wk
				b.way0 = 1.0 if b.rng.randf() < 0.5 else -1.0
			return [0.0, want, 5.0]
		"wind":
			# the last moment of it no longer follows him: he who steps aside then is safe
			var tr := (12.0 if A.has("link") else 9.0) if b.t > 0.16 else 0.0
			if b.t < 0.0:
				b.st = "strike"
				b.t += A.dur      # what the picture took too long goes with it: at thirty a second a guard put up in the full glow was otherwise too early now and then
				b.did = false
				if K.voice == "man": Snd.at("swish", b.p, 1.3 if A.has("heavy") else 1.0, 0.85 if A.has("heavy") else 1.1)
				else: Snd.at(K.voice, b.p, 0.9, 1.05)
				if A.has("shot"):
					Fight.shoot(b)
					b.did = true
			if K.has("man") and not A.has("shot") and d > K.r + 0.8:   # he creeps in as he draws back
				return [clampf((d - meets(b) - 0.40) * 4.0, 0.0, K.trot * (1.4 if A.has("link") else 0.8)), aw, tr]
			return [K.trot * 0.5 if d > 4.0 and not A.has("shot") else 0.0, aw, tr]
		"strike":
			_waits(b, dt)
			return _strike(b, h, d, away, level)
	# close: he goes to the ring's edge, round it while others strike, and in when it is his turn
	var ring: float = maxf(K.ring, 7.5) if scared else K.ring
	var hammer: int = 0 if h is Foe else Fight.hammer
	var hot: bool = hammer > WAYS.press
	if hot: b.cd -= dt
	if K.has("flanks") and d < 3.5 and not scared: b.cd -= dt * 0.8      # who walks at it has it upon him the sooner
	var may: bool = not scared and b.cd < 0.0 and level and busy(list) < turns.n + int(hot) and clock - _last(h) > turns.gap * (WAYS.press_gap if hot else 1.0)
	if may and K.has("flanks") and b.stung == 0 and b.cd > -1.3 and not hot and d > 3.5 and _before(h, b) < 0.75: may = false      # it waits a little for him to look elsewhere, but not when he has just cut it or walks at it
	if may and away < 0.6:
		var L: Array = K.atk.filter(func(q): return not q.has("link") and d - K.r < q.from and d > q.least)
		if L.size():
			var pick: Dictionary = L[b.rng.randi() % L.size()]
			_begin(b, pick, pick.wind * b.rng.randf_range(0.92, 1.08))
			warn(b, pick)
			return [0.0, aw, 9.0]
	var go := 0.0
	if d > ring + 6.0: go = 0.0 if K.has("shoots") and d < 24.0 else K.run
	elif may and not K.has("shoots"): go = K.trot * 1.25 if d > 2.2 else K.trot * 0.6
	elif d > ring + 0.7: go = K.trot
	elif d < ring - 0.9: go = -K.trot * (1.0 if K.has("shoots") else 0.6)
	else:
		# those who wait spread out round him, not in a row
		var me := atan2(-dx, -dz)
		var gap := 0.75
		var s := 0.0
		for q: Foe in list:
			if q == b or not q.alive or not q.K.has("atk") or q.st == "graze" or q.td > 20.0: continue
			var e := angle_difference(me, atan2(q.p.x - h.p.x, q.p.z - h.p.z))
			if absf(e) < gap:
				gap = absf(e)
				s = -1.0 if e >= 0.0 else 1.0
		if s != 0.0: b.way0 = -s
		b.side = b.way0 * K.trot * (0.62 if K.has("flanks") else 0.5)
		if b.rng.randf() < dt * 0.35: b.way0 = -b.way0
	if scared and d < 6.4: go = -K.trot
	# a man with a shield holds it up a while when his man is near and then lets it hang; and he puts it up when he sees a blow begin, the sooner the more quickly the same blows come
	if K.has("block") and b.no_up <= 0.0:
		var blow: Variant = _coming(h)
		if blow != null and not is_same(blow, b.saw) and d < 3.4:
			b.saw = blow
			if b.rng.randf() < K.block + WAYS.learn * mini(4, hammer): b.up = maxf(b.up, 0.8)
		elif b.up < -b.hangs and d < 4.6:
			b.up = b.rng.randf_range(WAYS.up[0], WAYS.up[1])
			b.hangs = b.rng.randf_range(WAYS.down[0], WAYS.down[1])
	if b.up > 0.0:
		b.side *= 0.6
		return [go * 0.6, aw, WAYS.turn]
	return [go, aw, 8.0]

## What tells that a blow is coming: a sound, a voice, and on iron a glint.
static func warn(b: Foe, blow: Dictionary) -> void:
	var K := b.K
	Snd.at("tell_" + K.voice, b.p, 1.5 if K.has("boss") else 1.2, 0.85 if K.has("boss") else 1.0)      # a breath and a foot, no growl over it (Robin, 2026-12-28: "more subtle")
	b.glint = 0.12
	if blow.has("heavy"): b.glint = 0.2

const LUNGE := 7.0         ## the fastest he comes on in a blow, m a second
const KEEPS := 0.20        ## and the longest his stroke waits for his feet

## How long a man still needs till he stands where his blow meets.
static func comes(b: Foe) -> float: return clampf((b.td - meets(b) - 0.10) / LUNGE, 0.0, 0.32)

## A stroke begun from far off goes slower, so that the blade comes when he does. Before this it had gone by when the blow counted (the berserker's last by 0.85 m).
static func _waits(b: Foe, dt: float) -> void:
	if not b.K.has("man") or b.did or b.caught > 0.0 or b.a.has("shot") or b.kept >= KEEPS: return
	var left: float = b.t - b.a.dur * (1.0 - b.a.hit)
	var need := comes(b)
	if left <= 0.0 or need <= left: return
	var more: float = dt * (1.0 - left / need)
	b.t += more
	b.kept += more

static func _strike(b: Foe, h: Variant, d: float, away: float, level: bool) -> Array:
	var K := b.K
	var A: Dictionary = b.a
	if b.caught > 0.0: return [0.0, b.yaw, 0.0]
	var u: float = 1.0 - b.t / A.dur
	var reach: float = A.reach + K.r + 0.3
	var go: float = A.go * 0.1
	if u < A.hit + 0.1: go = A.go * (0.15 if d < reach * 0.55 and not (K.has("boss") and A.least > 0.0) else 1.0)
	if K.has("man"):   # just so far that what he holds is there when it counts
		var meet := meets(b)
		reach = meet + SHORT
		if u < A.hit + 0.13 and not b.did: go = clampf((d - meet) / maxf(0.045, (A.hit - u) * A.dur - 0.02), 0.0, maxf(A.go, LUNGE))
		if not b.did and u >= A.hit and u < A.hit + LATE and d > meet + 0.10 and d < reach + 0.35: return [go, b.yaw, 0.0]
	if not b.did and u >= A.hit:
		var hits: bool = d < reach and away < A.arc and level and not (K.has("man") and u > A.hit + LATE + 0.03)   # by then the blade has gone by
		if hits and not A.has("ring") and Houses.between(b.p.x, b.p.z, h.p.x, h.p.z, maxf(b.p.y, h.p.y)): hits = false      # a wall or a shut door takes it
		# a beast strikes with its own body: it comes on until its jaws or its paw are there
		if hits and not K.has("man") and not A.has("ring") and d > K.len + 0.45 and u < A.hit + 0.13: return [A.go, b.yaw, 0.0]
		if not hits and d < reach + 1.7 and away < 1.4 and not h is Foe: Fight.slipped(b)
		if hits or u > A.hit + 0.16:
			b.did = true
			if A.has("ring"):
				var at := b.p + Vector3(sin(b.yaw), 0.0, cos(b.yaw)) * 1.6 + Vector3(0, 0.1, 0)
				Snd.at("thud", at, 1.6, 0.6)
				var on := Bits.under(at)
				Bits.cloud(at, Vector3.ZERO, 3.2 if on == "water" else 2.2)
				if on == "water": Snd.at("splash", at, 1.0, 0.7)
				if on == "":
					Bits.burst("clod", at, 16, 1.4, 1.4)
					Bits.burst("stone", at, 9, 1.0)
			if hits:
				var q: String = h.taken(K.dmg * A.d * b.dm, b, A) if h is Foe else Fight.struck(K.dmg * A.d * b.dm, b, A)
				b.home_ = q == "hit"
				if q == "parry":
					b.stagger(1.25 if K.has("boss") else 1.75)
					return [0.0, b.yaw, 0.0]
				if q == "block" and K.has("man"): b.catch_blow()
				if q == "block" and not A.has("heavy") and not K.has("firm"):
					b.rest_more = 0.35
					b.push -= Vector3(sin(b.yaw), 0.0, cos(b.yaw)) * 1.6
	if b.t < 0.0:
		if A.has("then") and d < 4.2 and not h.down and not b.lost: _begin(b, K.atk[A.then], K.atk[A.then].wind)
		elif K.has("bites") and b.home_: b.let_go(h)
		else:
			b.st = "rest"
			b.lost = false
			b.t = A.rest + b.rest_more
			b.rest_more = 0.0
	return [go, b.yaw, 0.0]

## How far it is from where he looks: 0 right before him, PI at his back.
static func _before(h: Variant, b: Foe) -> float: return absf(angle_difference(h.yaw, atan2(b.p.x - h.p.x, b.p.z - h.p.z)))

## Whether a blow from there finds a raised shield. It stops everything, the hardest blow too, and takes no harm (Robin, 2026-12-28): it is beaten aside by a bash or a kick
## (Fight.bash), gone round, or waited out.
static func behind(b: Foe, from: Vector3) -> bool:
	return b.up > 0.0 and b.st != "rest" and b.open <= 0.0 and absf(angle_difference(b.yaw, atan2(from.x - b.p.x, from.z - b.p.z))) < WAYS.arc

## A man whose shield has just held answers at once, now and then: hammering on a shield is a poor plan.
static func riposte(b: Foe) -> void:
	if b.st != "close" or b.rng.randf() > WAYS.riposte or busy(b.crowd()) >= turns.n: return
	for q: Dictionary in b.K.atk:
		if q.has("link") and q.has("clip") and not q.has("bash") or b.K.atk.size() == 1:
			_begin(b, q, maxf(0.30, q.wind))
			warn(b, q)
			return
	_begin(b, b.K.atk[0], b.K.atk[0].wind * 0.8)
	warn(b, b.K.atk[0])

## Those near him who stood beside a parry, or saw a finishing blow, falter.
static func falter(near: float, secs: float, but: Foe) -> void:
	var h: Variant = Main.it.hero
	for b: Foe in Beasts.list:
		if b == but or not b.alive or b.team or not b.K.has("man") or b.K.has("boss") or b.d > near or quiet(b): continue
		if absf(angle_difference(h.yaw, atan2(b.p.x - h.p.x, b.p.z - h.p.z))) > 1.6 and secs < 0.6: continue
		b.up = 0.0
		b.stagger(secs)

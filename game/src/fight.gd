class_name Fight
extends Node3D
## His blows, his guard, his dash and his bow, and what he does with what he has killed. What a blow weighs is in FEEL: a held breath, a shiver of the one who is
## struck, a shove, a mark, a sound, a small push of the eye. Never a shake of the picture (Robin).
## Main asks `flow(real)` how much of the time goes by, then calls `tick(dt, real)` before the hero moves and `after(dt, real)` when he has moved.

static var it: Fight

## How it feels. Seconds and metres. Tuned by eye and by script; only a hand on the mouse can judge them.
const FEEL := {
	# the held breath: for this long the world hardly moves
	"stop": {"light": 0.055, "last": 0.095, "heavy": 0.120, "kill": 0.130, "held": 0.060, "parry": 0.110, "hurt": 0.070, "hurt_hard": 0.115, "block": 0.045, "bash": 0.085, "arrow": 0.045, "again": 0.6},
	# and after it the world comes back slowly: [seconds, how fast it goes at first]
	"slow": {"parry": [0.32, 0.30], "slip": [0.45, 0.32], "finish": [0.45, 0.25], "last": [0.60, 0.22], "break": [0.25, 0.40]},
	# how far the eye goes nearer, once, and glides back
	"eye": {"light": 0.05, "last": 0.20, "heavy": 0.32, "kill": 0.34, "parry": 0.30, "hurt": 0.12, "hurt_hard": 0.32, "bash": 0.18},
	"throw": 3.0,          ## how fast a common blow throws the struck one (it comes to rest in half a metre)
	"shiver": 0.028,       ## how far the struck one shivers while the breath is held
	"blink": 0.26,         ## how pale it blinks
	"keep": 0.32,          ## a press made this long too early is kept, and answered as soon as he can
	"free": 0.10,          ## after a blow has landed he may do the next thing this soon
	"step": {"light": 1.05, "last": 1.35, "heavy": 1.7, "bash": 0.9, "wood": 2.2},   ## how far a blow carries him to what he strikes at
	"chain": 0.62,         ## how long after a blow the next is still part of the same chain
	"wind": [0.18, 0.35],  ## held this long a blow is heavy, and this long full
	"parry": 0.24, "parry_boss": 0.19,      ## how long after the guard goes up it throws a blow back
	"slip": 0.20,          ## a dash begun this short a time before the blow is a perfect one
	"back": 0.35, "back_t": 5.0}            ## of what a blow took, this share of what he deals comes back to him, for so long

## Each stroke: its movement (n: as hero.gd has it now, track: as strokes.js names it), how long it takes, and when in it the blow lands (hit, a part of the time).
const STROKE := {
	"cut1": {"n": "cut1", "track": "cut1", "dur": 0.42, "hit": 0.32}, "cut2": {"n": "cut2", "track": "cut2", "dur": 0.42, "hit": 0.33},
	"last": {"n": "cut3", "track": "cut3", "dur": 0.56, "hit": 0.34}, "heavy": {"n": "heavy", "track": "heavy", "dur": 0.52, "hit": 0.22},
	"club": {"n": "axeblow", "track": "club", "dur": 0.50, "hit": 0.34}, "chop": {"n": "chop", "track": "chop", "dur": 0.62, "hit": 0.50},
	"mine": {"n": "chop", "track": "mine", "dur": 0.66, "hit": 0.52}, "knock": {"n": "chop", "track": "knock", "dur": 0.42, "hit": 0.68},
	"tap": {"n": "chop", "track": "knock", "dur": 0.26, "hit": 0.42, "from": 0.36, "to": 0.98},
	"stab": {"n": "punch1", "clip": "attack1", "dur": 0.44, "hit": 0.36}, "stab2": {"n": "punch1", "clip": "attack1", "dur": 0.54, "hit": 0.40}, "stabh": {"n": "punch1", "clip": "attack1", "dur": 0.50, "hit": 0.26},
	"fist": {"n": "punch1", "clip": "attack1", "dur": 0.38, "hit": 0.34}, "fist2": {"n": "punch2", "clip": "attack1", "dur": 0.38, "hit": 0.34, "left": true},
	"bash": {"n": "bash", "track": "bash", "dur": 0.36, "hit": 0.30}}

## What each kind of weapon does: d how hard, reach, k how it throws, cost in breath, arc how wide; times ITEM.pw of the thing itself.
const ARM := {
	"sword": {"d": 9.0, "reach": 1.5, "k": 1.0, "cost": 5.0, "chain": 3}, "spear": {"d": 8.0, "reach": 2.25, "k": 0.8, "cost": 5.0, "arc": 0.5, "chain": 3},
	"axe": {"d": 7.0, "reach": 1.4, "k": 1.1, "cost": 5.0}, "pick": {"d": 6.0, "reach": 1.4, "k": 1.1, "cost": 5.0}, "club": {"d": 7.0, "reach": 1.35, "k": 1.3, "cost": 6.0},
	"rod": {"d": 2.0, "reach": 1.3, "k": 0.5, "cost": 3.0}, "torch": {"d": 4.0, "reach": 1.3, "k": 0.8, "cost": 4.0}, "fist": {"d": 3.0, "reach": 1.1, "k": 0.7, "cost": 3.0}}
const COST := {"heavy": 12.0, "dash": 14.0, "bash": 14.0, "block": 10.0, "block_bare": 18.0}
const BASH := {"reach": 1.65, "cd": 0.75, "d": 0.35, "shoulder": 0.7, "throw": 5.5, "stagger": 0.55}
const BOW := {"draw": 1.5, "speed": 42.0, "drop": 7.0, "d": 30.0, "flint": 1.25}

## What a fight came to, for the arena and the tests to tell.
static var stat := {}
static var pause := 0.0            ## the breath held, seconds left
static var lmb := false
static var rmb := false
static var draw := 0.0             ## how far the bow is drawn, 0 to 1
static var wind := 0.0             ## how long the heavy blow has been wound up
static var raised := 9.0           ## how long the guard has been up
static var give := {}              ## a blow being taken on the guard: {kind: "parry" | "block" | "blockhard", t, dur}
static var chain := 0
static var chain_t := 0.0
static var hammer := 0             ## quick blows in a row: whoever has a shield learns them
static var back := 0.0             ## health that his own blows may still win back
static var near: Foe = null        ## the nearest that means him harm: the eye steps aside for it
static var aware := 0.0            ## something near means him harm
static var trial := {}             ## what he carries where Play is not: {hand, gear, arrows, flints}

static var _hammer_t := 0.0
static var _back_t := 0.0
static var _slow := [0.0, 1.0, 1.0]  ## seconds left, of how many, how fast at first
static var _want := 0.0
static var _want_dash := 0.0
static var _want_bash := 0.0
static var _bash_cd := 0.0
static var _spoke := false
static var _cut := {}              ## the stroke whose blade is on its way: {o, kind, m, big, foe, thing, met}
static var _eye := 0.0
static var _arrows := []
static var _load: Foe = null
static var _table := {}
static var _cutting := false
static var _string := []
static var _nock: MeshInstance3D
static var _glass: ColorRect
static var _red := 0.0
static var _held_t := 0.0
static var _slipped := 0.0
static var _still := 0.0

# ---------------------------------------------------------------- what the others have, or have not yet

## Calls a function another module may not have written yet; null when it has not.
static func ask(module: Variant, f: String, args := []) -> Variant:
	return module.callv(f, args) if module.has_method(f) else null

static func _tell(who: Variant, what: String, how: Variant) -> void:
	if who and what in who: who.set(what, how)

## Whether the hero is still the first piece's, who strikes by movements of his own and carries nothing of Play's.
static func first() -> bool:
	return not Main.it.hero.has_method("act")

static func S() -> Dictionary:
	return trial if first() else Play.S

static func _hands() -> Variant:
	return Main.it.get("hands")

static func in_hand() -> Variant:
	return trial.get("hand") if first() else Play.in_hand()

static func item(what: Variant) -> Dictionary:
	return Data.items().ITEM.get(what, {}) if what else {}

static func hand_kind() -> String:
	return item(in_hand()).get("hand", "")

static func shielded() -> bool:
	return S().gear.get("shield") != null

static func torch_lit() -> bool:
	var h: Variant = Main.it.hero
	return hand_kind() == "torch" or bool(h.get("torch_on")) or bool(S().get("torch_on", false))

static func sneaking() -> bool:
	var I: Variant = _hands()
	return I != null and bool(I.get("sneak_on"))

static func hp() -> float:
	return Main.it.hero.get("hp") if first() else float(Play.S.hp)

static func _set_hp(n: float) -> void:
	if first(): Main.it.hero.set("hp", n)
	else: Play.S.hp = n

static func tire(n: float) -> bool:
	return Main.it.hero.call("tire", n) if first() else bool(Play.tire(n))

## A stroke by its name, once Keith's strokes are there.
static func _track(n: String) -> Variant:
	var f := "res://src/strokes.gd"
	return load(f).get("TRACK").get(n) if ResourceLoader.exists(f) else null

## What carried him is over.
static func _halt() -> void:
	Main.it.hero.step = {} if first() else null

## A movement of his whole body, or of his arms while his legs run.
static func _act(clip: String, o: Dictionary) -> void:
	var h: Variant = Main.it.hero
	if not first():
		if o.get("track") is String: o.track = _track(o.track)
		if o.get("track") == null: o.erase("track")
		h.act(clip, o)
		return
	# the hero as he was before he had `act`: his strokes have names of their own
	var n: String = o.get("n", clip)
	var set_: String = h.SETS[h.kind]
	n = {"bash": set_ + "_parry", "flinch": set_ + "_flinch", "pickup": "chop", "overhead": "chop", "bow_shoot": set_ + "_idle", "idle": set_ + "_idle"}.get(n, n)
	var q := {"name": n, "t": 0.0, "dur": 0.4, "hit": 2.0, "slow": 1.0}
	q.merge(o, true)
	h.said = true
	h.one = q

# ---------------------------------------------------------------- time and the eye

## How much of the time that goes by goes by in the world: a blow that lands holds its breath, a parry and a last blow slow it.
static func flow(real: float) -> float:
	var dt := 0.0
	if pause > 0.0:
		var q := minf(pause, real)
		pause -= q
		real -= q
		dt = q * 0.03
	if real > 0.0:
		var k := 1.0
		if _slow[0] > 0.0:
			_slow[0] -= real
			k = lerpf(_slow[2], 1.0, smoothstep(0.35, 1.0, 1.0 - maxf(0.0, _slow[0]) / _slow[1]))
		dt += real * k
	return dt

static func hold(s := 0.05) -> void:
	pause = maxf(pause, s)

static func slow(what: String) -> void:
	var q: Array = FEEL.slow[what]
	if _slow[0] > q[0]: return
	_slow = [q[0], q[0], q[1]]

## The eye goes a little nearer, once.
static func nudge(what: String) -> void:
	_eye = maxf(_eye, FEEL.eye[what])

# ---------------------------------------------------------------- his hands

## Something begun that must never keep him from a blow, a guard or a dash: eating, drawing a weapon.
static func _drop() -> void:
	var h: Variant = Main.it.hero
	var o: Dictionary = h.one
	if not o.has("soft"): return
	h.one = {}
	if not o.has("did") and o.has("on"): o.on.call()

static func press(on := true) -> void:
	if on: _drop()
	if Fish.press(on):
		lmb = false
		return
	lmb = on
	if not on: return
	if rmb and hand_kind() == "bow": _loose()
	elif rmb and not Main.it.hero.down: bash()
	else: swing()

static func guard(on := true) -> void:
	if on: _drop()
	if on and not rmb: raised = 0.0
	rmb = on
	if not on: draw = 0.0

static func let_go() -> void:
	lmb = false
	rmb = false
	_want = 0.0
	_want_dash = 0.0
	_want_bash = 0.0
	draw = 0.0
	wind = 0.0
	var I: Variant = _hands()
	_tell(I, "face", false)
	_tell(I, "aim", false)
	if Main.it.hero and not first(): Main.it.hero.facing = false

static func armed() -> bool:
	var s := S()
	return hand_kind() == "bow" and s.gear.get("quiver") != null and s.arrows + s.flints > 0

static func drawing() -> float:
	return draw

## Whether something near is after him.
static func hunted() -> bool:
	for b: Foe in Beasts.list:
		if b.alive and b.K.has("foe") and not b.calm() and b.d < 25.0: return true
	return false

static func _can() -> bool:
	var h: Variant = Main.it.hero
	var I: Variant = _hands()
	return not (h.down or h.get("fixed") or h.get("heavy") or h.get("swim") or I != null and I.get("build"))

## A blow that has done its work no longer holds him.
static func _free(o: Dictionary) -> bool:
	return o.is_empty() or o.has("blow") and o.t > o.dur * o.hit + FEEL.free

# ---------------------------------------------------------------- what he strikes at

## The one in reach nearest to the way he looks.
static func target(reach: float) -> Foe:
	var h: Variant = Main.it.hero
	var look: float = Main.it.view.yaw
	var best: Foe = null
	var m := 1e9
	for q: Foe in Beasts.list:
		if not q.alive or q.wait > 0.0 or q.K.has("tame") or q.d > reach + 3.0: continue
		var dx: float = q.p.x - h.p.x
		var dz: float = q.p.z - h.p.z
		var d: float = Vector2(dx, dz).length() - q.K.r
		if d > reach + 0.9 or absf(q.p.y - h.p.y) > 1.8: continue
		var a := absf(angle_difference(look, atan2(dx, dz)))
		if a > 1.25 and d > 0.7: continue
		if d + a < m:
			m = d + a
			best = q
	return best

static func _way_to(x: float, z: float) -> float:
	var h: Variant = Main.it.hero
	return atan2(x - h.p.x, z - h.p.z)

static func _face(yaw: Variant) -> void:
	Main.it.hero.set("at", yaw)
	_tell(_hands(), "at", yaw)

## A step to where the blow finds it, over the time the blow takes: what carries him there is the blow itself. gap: how far to go, less than nought to go back.
static func _glide(x: float, z: float, gap: float, t: float) -> void:
	var h: Variant = Main.it.hero
	var u := Vector3(x - h.p.x, 0.0, z - h.p.z).normalized()
	_halt()
	if absf(gap) > 0.04: h.step = {"v": u * gap / t, "x": u.x * gap / t, "z": u.z * gap / t, "t": t}

static func _step_in(foe: Foe, reach: float, t: float, most: float) -> void:
	var far := Vector2(foe.p.x - Main.it.hero.p.x, foe.p.z - Main.it.hero.p.z).length()
	_glide(foe.p.x, foe.p.z, clampf(far - foe.K.r - reach * 0.62, 0.0, most), t)

## What the axe or the pick would bite: a tree, a trunk, a stone.
static func _wood_or_stone(tool: Variant) -> Variant:
	var h: Variant = Main.it.hero
	for yaw: float in [Main.it.view.yaw, h.yaw]:
		var q: Variant = Gather.before(h, yaw, tool)
		if q: return q
		if Main.it.get("trees"):
			var w: Dictionary = Main.it.trees.before(h.p, yaw)
			if w: return w
	return null

## How far its bark or its face is from its middle.
static func _thick(thing: Variant) -> float:
	if thing is Dictionary and thing.has("log"): return 0.0
	for k: String in ["bark", "cut_r", "r"]:
		var q: Variant = thing.get(k)
		if q is float: return q if k != "r" or thing is Dictionary else q * 0.8
	return 0.3

# ---------------------------------------------------------------- the blow

static func swing() -> void:
	var h: Variant = Main.it.hero
	var k := hand_kind() if hand_kind() else "fist"
	if not _can() or k == "bow": return
	if h.dash or not _free(h.one):
		_want = FEEL.keep
		return
	_want = 0.0
	var A: Dictionary = ARM[k]
	var tool: Variant = in_hand()
	var foe := target(A.reach + 0.75)
	var thing: Variant = null
	if foe == null: thing = _wood_or_stone(tool)
	if (foe or k != "axe" and k != "pick") and not tire(A.cost): return
	_face(_way_to(foe.p.x, foe.p.z) if foe else _way_to(thing.x, thing.z) if thing else null)
	chain = (chain + 1) % int(A.get("chain", 2)) if chain_t > 0.0 else 0
	var last := chain == 2
	var n := "cut1"
	match k:
		"spear": n = "stab2" if last else "stab"
		"club": n = "club"
		"axe": n = "club" if foe else "chop"
		"pick": n = "club" if foe else "mine"
		"fist": n = "fist2" if chain == 1 else "fist"
		_: n = ["cut1", "cut2", "last"][chain]
	var s: Dictionary = STROKE[n]
	var t: float = s.dur * s.hit
	if foe: _step_in(foe, A.reach, t, FEEL.step.last if last else FEEL.step.light)
	elif thing and (k == "axe" or k == "pick"):
		var far := Vector2(thing.x - h.p.x, thing.z - h.p.z).length()
		_glide(thing.x, thing.z, clampf(far - _thick(thing) - (0.96 if k == "axe" else 1.02), -0.5, FEEL.step.wood), t)
	_spoke = false
	if not last:
		hammer += 1
		_hammer_t = 0.0
	var o := {"n": s.n, "track": s.get("track"), "dur": s.dur, "hit": s.hit, "face": true, "blow": true, "slow": 0.5, "k": 42.0, "kind": k, "end": last, "foe": foe, "left": s.has("left"),
		"on": func() -> void: chain_t = FEEL.chain,
		"done": func() -> void:
			_face(null)
			if lmb and k != "sword" and k != "spear": swing()
			elif lmb: wind = 0.001}
	_act(s.get("clip", "idle"), o)
	_cut = {"o": h.one, "kind": k, "m": 1.5 if last else 1.0, "big": last, "foe": foe, "thing": thing, "tool": tool, "met": []}

static func _heavy() -> void:
	var h: Variant = Main.it.hero
	var full: bool = wind >= FEEL.wind[1]
	wind = 0.0
	if not tire(COST.heavy): return
	var k := "spear" if hand_kind() == "spear" else "sword"
	var foe := target(ARM[k].reach + 1.4)
	var s: Dictionary = STROKE.stabh if k == "spear" else STROKE.heavy
	_face(_way_to(foe.p.x, foe.p.z) if foe else null)
	if foe: _step_in(foe, ARM[k].reach, s.dur * s.hit, FEEL.step.heavy)
	_spoke = true
	hammer = 0
	Snd.say("heavy")
	_act(s.get("clip", "idle"), {"n": s.n, "track": s.get("track"), "dur": s.dur, "hit": s.hit, "face": true, "blow": true, "slow": 0.3, "k": 44.0, "kind": k, "end": true, "foe": foe,
		"on": func() -> void: pass,
		"done": func() -> void:
			_face(null)
			chain = 2
			chain_t = 0.3})
	_cut = {"o": h.one, "kind": k, "m": 2.4 if full else 1.6, "big": true, "full": full, "foe": foe, "thing": null, "tool": in_hand(), "met": []}

## Whether a blow as wide and as long as this one reaches him.
static func _within(q: Foe, c: Dictionary) -> bool:
	var h: Variant = Main.it.hero
	var A: Dictionary = ARM[c.kind]
	var d := Vector2(q.p.x - h.p.x, q.p.z - h.p.z).length() - float(q.K.r)
	var a := absf(angle_difference(h.yaw, _way_to(q.p.x, q.p.z)))
	return d <= A.reach + (0.35 if c.big else 0.1) and a <= (1.7 if d < 0.4 else A.get("arc", 1.05)) and absf(q.p.y - h.p.y) < 1.8

## The blade as it is now, from the hand to its point.
static func _blade() -> Array:
	var h: Variant = Main.it.hero
	var g: Node3D = h.fig.grip.get("R")
	if g == null: return [h.p + Vector3(0, 1.2, 0), h.p + Vector3(sin(h.yaw), 1.2, cos(h.yaw))]
	var far := 0.12
	for m in g.get_children():
		if m is MeshInstance3D and m.mesh: far = maxf(far, m.mesh.get_aabb().end.y)
	return [g.global_transform * Vector3(0, far * 0.2, 0), g.global_transform * Vector3(0, far, 0)]

static var _was_tip := Vector3.ZERO
static var _along := Vector3.RIGHT

## The blade goes its way: he whom it was meant for is struck at the blow's own instant, the others as the blade comes to them.
static func _sweep() -> void:
	if _cut.is_empty(): return
	var o: Dictionary = _cut.o
	var T: float = o.dur * o.hit
	var b := _blade()
	if o.t > T - 0.10 and b[1].distance_to(_was_tip) > 0.004: _along = (b[1] - _was_tip).normalized()
	_was_tip = b[1]
	if not is_same(Main.it.hero.one, o) and o.t < T:   # he let it go: a dash, a guard, a blow that struck him
		_cut = {}
		return
	if o.t < T - 0.03: return
	var over: bool = o.t > T + 0.07 or not is_same(Main.it.hero.one, o)
	for q: Foe in Beasts.list.duplicate():
		if q in _cut.met or not q.alive or q.wait > 0.0 or q.K.has("tame") or q.d > 5.0 or not _within(q, _cut): continue
		var near := Geometry3D.get_closest_points_between_segments(b[0], b[1], q.p + Vector3(0, 0.2, 0), q.p + Vector3(0, q.K.tall, 0))
		var there: bool = near[0].distance_to(near[1]) < q.K.r + 0.20
		if there or over or q == _cut.foe and o.t >= T: _bite(q, near[0])
	if _cut.is_empty(): return
	if o.t >= T and _cut.met.is_empty() and _cut.thing and not _cut.has("bit"):
		_cut.bit = true
		_strike_thing(_cut.thing, _cut.tool)
	if over: _cut = {}

## The blade finds one. at: where on the blade.
static func _bite(q: Foe, at: Vector3) -> void:
	var h: Variant = Main.it.hero
	var A: Dictionary = ARM[_cut.kind]
	var again: bool = not _cut.met.is_empty()
	var big: bool = _cut.big
	_cut.met.append(q)
	var u := Vector3(q.p.x - h.p.x, 0.0, q.p.z - h.p.z).normalized()
	at = Vector3(q.p.x, clampf(at.y, q.p.y + q.K.tall * 0.35, q.p.y + q.K.tall * 0.86), q.p.z) - u * q.K.r * 0.75
	stat.hits += 1
	if _cut.kind == "club" and Data.items().CUTS.has(q.k) and not q.K.has("boss") and q.hp < q.K.hp * 0.4:
		q.lay(h.p)   # the cudgel lays a tired beast out, and does not kill it
		Snd.say("club", 1.2)
		_land("last", at, true, again)
		return
	var opened := q.open > 0.0
	var dmg: float = A.d * item(_cut.tool).get("pw", 1.0) * _cut.m * (1.5 if opened else 1.0) * randf_range(0.9, 1.1)
	# one who stands open takes the finishing blow: it ends him, or takes a third of what is left
	var finish: bool = opened and big and q.K.has("man")
	if finish: dmg = maxf(dmg, q.hp + 1.0 if q.hp <= 40.0 and not q.K.has("boss") else q.hp * (0.15 if q.K.has("boss") else 0.33))
	var was := q.hp
	var r := q.hurt(dmg, h.p, A.k * (1.8 if big else 0.85), {"sly": true, "him": true})
	var dealt := maxf(0.0, was - maxf(0.0, q.hp))
	stat.dealt += dealt
	if r == "held":
		Edge.strike(at - u * 0.25, 0.0)
		Bits.burst("spark", at - u * 0.3, 5, 0.0, 0.8, -u * 1.5)
		hold(FEEL.stop.held)
		return
	win_back(dealt)
	if hammer > 1 and not big: hammer = maxi(1, hammer)
	var fell := r == "dead"
	if not fell and q.bal_up(26.0 if big else 11.0): slow("break")
	_land("kill" if fell else "heavy" if _cut.has("full") and _cut.full else "last" if big or opened else "light", at, big or opened, again)
	if fell or finish: _felled(q, finish)

## What is seen, heard and felt of a blow that bites.
static func _land(how: String, at: Vector3, big: bool, again: bool) -> void:
	Edge.strike(at, 1.0 if big else 0.0)
	if _cut.kind != "spear" and _cut.kind != "fist": Edge.gash(at, _along, 1.0 if big else 0.0)
	Snd.say("big" if big else "hit", 1.0, randf_range(0.95, 1.06))
	if big: Snd.say("thud", 0.5, 0.75)
	hold(FEEL.stop[how] * (FEEL.stop.again if again else 1.0))
	nudge(how)

## A blow that killed, or finished one who stood open.
static func _felled(q: Foe, finish: bool) -> void:
	hammer = 0
	var more := false
	for b: Foe in Beasts.list:
		if b != q and b.alive and b.awake() and b.K.has("foe") and b.d < 14.0: more = true
	if finish: Foes.falter(Foes.WAYS.fear, Foes.WAYS.fear_t, q)
	if not q.alive and not more and q.K.has("atk"): slow("last")
	elif finish: slow("finish")

static func _strike_thing(thing: Variant, tool: Variant) -> void:
	var h: Variant = Main.it.hero
	if thing is Dictionary and (thing.has("tree") or thing.has("log")):   # trees.gd, until gather.gd has them
		hold(0.055 if Main.it.trees.strike(thing, hand_kind() == "axe") else 0.03)
		return
	if Gather.strike(thing, tool, h) and h.one.has("blow"): h.one.bite = true   # it bites and is pulled loose, not swung through the wood

static func win_back(dealt: float) -> void:
	if back <= 0.0 or dealt <= 0.0: return
	var q := minf(back, dealt * FEEL.back)
	back -= q
	_set_hp(minf(Play.max_hp(), hp() + q))

## With the guard up the blow becomes a push: the shield, or the shoulder. It breaks a guard; one with no guard up it only jars.
static func bash() -> void:
	var h: Variant = Main.it.hero
	if not _can(): return
	if h.dash or not _free(h.one) or _bash_cd > 0.0:
		_want_bash = FEEL.keep
		return
	_want_bash = 0.0
	if not tire(COST.bash): return
	var s: Dictionary = STROKE.bash
	var foe := target(BASH.reach + 0.5)
	_face(_way_to(foe.p.x, foe.p.z) if foe else null)
	if foe: _step_in(foe, BASH.reach, s.dur * s.hit, FEEL.step.bash)
	_bash_cd = BASH.cd
	hammer = 0
	Snd.say("dash", 0.8, 0.8)
	_act("idle", {"n": "bash", "track": "bash", "dur": s.dur, "hit": s.hit, "face": true, "bash": true, "slow": 0.35, "k": 50.0, "on": _bash_lands, "done": func() -> void: _face(null)})

static func _bash_lands() -> void:
	var h: Variant = Main.it.hero
	var bare: float = 1.0 if shielded() else BASH.shoulder
	var fire := torch_lit()
	var any := false
	for q: Foe in Beasts.list.duplicate():
		if not q.alive or q.wait > 0.0 or q.K.has("tame") or q.d > 4.0: continue
		var u := Vector3(q.p.x - h.p.x, 0.0, q.p.z - h.p.z)
		if u.length() - q.K.r > BASH.reach - 0.35 or absf(angle_difference(h.yaw, atan2(u.x, u.z))) > 0.95: continue
		u = u.normalized()
		any = true
		stat.bash += 1
		var at: Vector3 = q.p - u * q.K.r + Vector3(0, minf(1.2, q.K.tall * 0.7), 0)
		var boss: bool = q.K.has("boss")
		if q.up > 0.0:   # his guard is beaten open
			q.up = 0.0
			q.no_up = Foes.WAYS.no_guard
			q.stagger(BASH.stagger * bare)
			q.open = maxf(q.open, 0.7)
			Snd.say("gbreak", 1.1)
			Bits.burst("chip", at, 14, 0.3, 1.2, u * 1.0)
			Edge.clash(at, 0.7)
		else:
			q.hurt(ARM[hand_kind() if hand_kind() in ARM else "fist"].d * item(in_hand()).get("pw", 1.0) * BASH.d, h.p, 0.5, {"him": true})
			# caught as he draws back, he loses the blow
			if q.alive and q.st == "wind" and not boss and not q.a.has("heavy"): q.stagger(0.45)
			Edge.strike(at, 0.0)
		q.push += u * BASH.throw * bare * (0.25 if boss else 1.0 if q.K.has("man") else 0.8)
		if q.alive and q.bal_up(24.0 * bare): slow("break")
		if fire and q.alive: q.burn(3.0)
		for w: Foe in Beasts.list:   # one he is thrown into staggers with him
			if w != q and w.alive and w.K.has("man") and not w.K.has("boss") and w.p.distance_to(q.p + u * 0.8) < 0.9: w.stagger(0.45)
	if any:
		Snd.say("block", 0.9, 0.7)
		Snd.say("thud", 0.7, 0.9)
		hold(FEEL.stop.bash)
		nudge("bash")

# ---------------------------------------------------------------- struck

## Struck by b with a blow A: thrown back in the instant the guard goes up, dulled behind it, gone by in the dash. "miss", "parry", "block" or "hit".
static func struck(d: float, b: Foe, A := {}) -> String:
	var h: Variant = Main.it.hero
	if h.dash:
		slipped(b)
		return "miss"
	if h.down or h.get("fixed"): return "miss"
	var u := Vector3(h.p.x - b.p.x, 0.0, h.p.z - b.p.z)
	u = u.normalized() if u.length() > 0.01 else Vector3(sin(b.yaw), 0, cos(b.yaw))
	var off := absf(angle_difference(h.yaw, atan2(-u.x, -u.z)))
	var up: bool = rmb and hand_kind() != "bow" and (h.one.is_empty() or h.one.has("bash")) and not h.get("heavy") and off < 1.35
	var boss: bool = b.K.has("boss")
	Play.hurt()
	if up and raised < (FEEL.parry_boss if boss else FEEL.parry):
		_parried(b, u)
		return "parry"
	var worn := 0.0
	for g: String in ["hood", "tunic", "trousers", "shoes", "cloak"]: worn += item(S().gear.get(g)).get("wear", 0.0)
	d *= 1.0 - worn
	var heavy: bool = A.has("heavy")
	if up: d = _blocked(d, u, heavy)
	else: _hit(d, b, u, A)
	stat.taken += d
	back = minf(back + d * 0.5, 40.0)
	_back_t = FEEL.back_t
	_set_hp(hp() - d)
	Fight.ask(UI, "dirty")
	if hp() <= 0.0:
		_set_hp(0.0)
		_die()
	return "block" if up else "hit"

static func _parried(b: Foe, u: Vector3) -> void:
	var h: Variant = Main.it.hero
	stat.parry += 1
	Snd.say("parry")
	hold(FEEL.stop.parry)
	slow("parry")
	nudge("parry")
	h.shove = u * 1.2
	give = {"name": "parry", "kind": "parry", "t": 0.0, "dur": 0.42}
	_tell(h, "give", give)
	_tell(h, "parried", 1.0)
	b.open = 1.9
	b.bal_up(45.0)
	b.open = maxf(b.open, 1.9)
	b.push -= u * 2.2
	chain = 0
	hammer = 0
	raised = 9.0 if b.K.has("boss") else raised
	_blow_on_body(u, 0.35)
	var at: Vector3 = h.p - u * 0.62 + Vector3(0, 1.15, 0)
	Edge.clash(at)
	Edge.strike(at, 1.0)
	Bits.burst("spark", at, 20, 0.0, 1.2, -u * 1.2)
	Foes.falter(Foes.WAYS.shock, Foes.WAYS.shock_t, b)
	Fight.ask(UI, "flash", ["parry"])

static func _blocked(d: float, u: Vector3, heavy: bool) -> float:
	var h: Variant = Main.it.hero
	var sh := shielded()
	d *= (0.2 if sh else 0.5) * (1.6 if heavy else 1.0)
	tire((COST.block if sh else COST.block_bare) * (1.8 if heavy else 1.0))
	Snd.say("block", 1.1 if heavy else 1.0, 0.85 if heavy else 1.0)
	hold(FEEL.stop.block)
	var hard := heavy or d > 9.0
	h.shove = u * (3.5 if hard else 1.5)
	give = {"name": "blockhard" if hard else "block", "kind": "blockhard" if hard else "block", "t": 0.0, "dur": 0.40}
	_tell(h, "give", give)
	_blow_on_body(u, 0.9 if hard else 0.5)
	Bits.burst("chip" if sh else "spark", h.p - u * 0.5 + Vector3(0, 1.15, 0), 7 if hard else 4)
	stat.block += 1
	return d

static func _hit(d: float, b: Foe, u: Vector3, A: Dictionary) -> void:
	var h: Variant = Main.it.hero
	var charge: bool = A.has("charge")
	var hard: bool = d > 14.0 or A.has("heavy") or A.has("ring") or charge
	Snd.say("hurt")
	Snd.say("big", 0.8 if hard else 0.6, 0.85 if hard else 1.0)
	hold(FEEL.stop.hurt_hard if hard else FEEL.stop.hurt)
	nudge("hurt_hard" if hard else "hurt")
	set_down()
	if not h.one.has("root"): h.one = {}
	_cut = {}
	if (charge or A.get("go", 0.0) > 8.0 and b.K.has("boss") or A.has("ring")) and h.ground:   # it takes him off his feet
		h.shove = u * 8.5
		h.v = Vector3(u.x * 6.2, 3.1, u.z * 6.2)
		h.ground = false
		h.set("still", false)
		h.set("air", 0.0)
	else: h.shove = u * (6.0 if hard else 2.6)
	_blow_on_body(u, 2.0 if hard else 1.6)
	Bits.burst("blood", h.p + Vector3(0, 1.2, 0) - u * 0.15, 8 if hard else 5, 0.0, 0.9, u * 1.8)
	if hard: _act("hit", {"n": "hit", "from": 0.05, "to": 0.75, "dur": 0.42, "hit": 2.0, "k": 34.0, "slow": 0.4, "hurt": true})
	else: _act("idle", {"n": "flinch", "track": "flinch", "side": 1.0 if sin(atan2(-u.x, -u.z) - h.yaw) > 0.3 else -1.0, "dur": 0.30, "hit": 2.0, "slow": 0.55, "hurt": true})
	draw = 0.0
	wind = 0.0
	_redden(u, clampf(0.35 + d / 28.0, 0.35, 1.0))

## The blow goes through his body, if his body can feel it (Keith's Body).
static func _blow_on_body(u: Vector3, k: float) -> void:
	var h: Variant = Main.it.hero
	var body: Variant = h.get("body")
	if body is Object and body.has_method("knock"): body.knock(u.x, u.z, k)

static func _die() -> void:
	var h: Variant = Main.it.hero
	let_go()
	set_down()
	slow("last")
	if h.has_method("_die"): h.call("_die")
	else: Play.die()

## The edge of the picture reddens on the side the blow came from. u: the way it went.
static func _redden(u: Vector3, k: float) -> void:
	if _glass == null: return
	var yaw: float = Main.it.view.yaw
	var from := -u
	var ahead := from.x * sin(yaw) + from.z * cos(yaw)
	var right := -from.x * cos(yaw) + from.z * sin(yaw)
	_red = maxf(_red, k)
	var m: ShaderMaterial = _glass.material
	m.set_shader_parameter("from", Vector2(right, -ahead).normalized())
	m.set_shader_parameter("wide", _glass.size.x / maxf(1.0, _glass.size.y))

## A dash that began in the last instant before the blow: the world slows, his breath comes back, and whoever struck stands open.
static func slipped(b: Foe) -> void:
	var h: Variant = Main.it.hero
	if h.dash.is_empty() or h.dash.t > FEEL.slip or _slipped > 0.0: return
	_slipped = 0.5
	stat.slip += 1
	slow("slip")
	nudge("parry")
	Snd.say("dash", 0.7, 1.5)
	b.open = maxf(b.open, 1.2)
	b.bal_up(30.0)
	if first(): h.st = minf(100.0, h.st + COST.dash)
	else: Play.S.st = minf(Play.max_st(), Play.S.st + COST.dash)

static func dash() -> void:
	var h: Variant = Main.it.hero
	_drop()
	if h.dash:
		_want_dash = 0.18
		return
	if not _can() or not h.ground or h.one.has("root"): return
	wind = 0.0
	_want = 0.0
	_want_bash = 0.0
	_want_dash = 0.0
	if h.has_method("dodge"):
		h.dodge()
		return
	if not tire(COST.dash): return
	_halt()
	h.want_dash = true
	Snd.say("dash")

## Something has died, by his hand or not.
static func killed(b: Foe) -> void:
	Play.hurt()
	if b.by_him: Fight.ask(Play, "did", ["killed:" + ("oldman" if b.k == "bear" else b.k)])
	stat.killed += 1

# ---------------------------------------------------------------- the bow: let go, the arrow flies and drops, and stays where it strikes

static func _thing(n: String) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = Data.mesh(n)
	m.material_override = Main.it.things.mats.held
	m.extra_cull_margin = 2.0
	return m

## Where the middle of the picture points: the first beast or ground along it.
static func _sight() -> Vector3:
	var c: Camera3D = Main.it.cam
	var d := -c.global_basis.z
	var a := c.global_position
	var t := 3.0
	while t < 90.0:
		var b := c.global_position + d * t
		var m: Variant = Beasts.met(a, b, 0.1)
		if m: return a.lerp(b, m.t)
		if b.y < Land.height(b.x, b.z): return b
		a = b
		t += 1.2
	return a

static func _loose() -> void:
	var h: Variant = Main.it.hero
	var s := S()
	if draw < 0.08 or not armed():
		if s.gear.get("quiver") == null: UI.note("No quiver to draw from")
		elif s.arrows + s.flints < 1: UI.note("No arrows left")
		return
	var k := draw
	var f := Vector3(sin(h.yaw), 0, cos(h.yaw))
	var p: Vector3 = h.p + f * 0.75 + Vector3(-f.z, 0, f.x) * 0.10 + Vector3(0, 1.45, 0)
	var speed: float = BOW.speed * (0.55 + 0.45 * k)
	var to := _sight()
	var v: Vector3 = (to - p).normalized() * speed
	v.y += BOW.drop * p.distance_to(to) / speed / 2.0
	var flint: bool = s.flints > 0
	var it_: String = "flintArrow" if flint else "arrow"
	if flint: s.flints -= 1
	else: s.arrows -= 1
	stat.shots += 1
	_send({"p": p, "v": v, "g": BOW.drop, "from": Vector3(h.p.x, p.y, h.p.z), "d": BOW.d * (0.22 + 0.78 * k * k) * item(in_hand()).get("pw", 1.0) * (BOW.flint if flint else 1.0), "full": k > 0.96, "it": it_})
	draw = 0.0
	Fight.ask(UI, "dirty")
	Snd.say("shoot", 0.55 + 0.4 * k)
	_act("bow_shoot", {"from": 0.18, "to": 0.52, "dur": 0.32, "hit": 2.0, "face": true, "k": 40.0, "slow": 0.6})

static func _send(o: Dictionary) -> void:
	o.m = _thing(o.it)
	o.t = 0.0
	it.add_child(o.m)
	o.m.global_transform = _shaft(o.p, o.v)
	_arrows.append(o)

## An arrow's own length is y.
static func _shaft(at: Vector3, along: Vector3) -> Transform3D:
	var u := along.normalized()
	return Transform3D(Basis(Quaternion(Vector3.UP, u) if u.dot(Vector3.UP) > -0.999 else Quaternion(Vector3.RIGHT, PI)), at)

## An archer's arrow at him: aimed at his chest, a little before him if he runs.
static func shoot(b: Foe) -> void:
	var h: Variant = Main.it.hero
	var p := b.p + Vector3(sin(b.yaw) * 0.6, 1.45, cos(b.yaw) * 0.6)
	var speed := 27.0
	var t := Vector2(h.p.x - p.x, h.p.z - p.z).length() / speed
	var v: Vector3 = (h.p + Vector3(h.v.x, 0, h.v.z) * t * 0.75 + Vector3(0, 1.15, 0) - p).normalized() * speed
	v += Vector3((randf() - 0.5) * 0.9, 6.0 * t / 2.0, (randf() - 0.5) * 0.9)
	_send({"p": p, "v": v, "g": 6.0, "from": null, "d": b.K.dmg * b.dm, "foe": b, "it": "arrow"})
	Snd.say("shoot", 0.8)

static func _fly(dt: float) -> void:
	var h: Variant = Main.it.hero
	for i in range(_arrows.size() - 1, -1, -1):
		var a: Dictionary = _arrows[i]
		a.t += dt
		if a.has("stuck"):
			if a.t < 0.7:   # it stands shivering a moment
				a.m.global_basis = Basis(a.ax, 0.13 * exp(-6.5 * a.t) * sin(a.t * 62.0)) * (a.b as Basis)
			elif a.t > 0.8 and h.p.distance_squared_to(a.p) < 6.0 and Vector2(a.p.x - h.p.x, a.p.z - h.p.z).length() < 1.25 and S().gear.get("quiver") != null:
				a.m.queue_free()
				_arrows.remove_at(i)
				_give(a.it, 1)
				Snd.say("take", 0.4, 1.3)
			elif a.t > 300.0:
				a.m.queue_free()
				_arrows.remove_at(i)
			continue
		if _one_step(a, dt) or a.t > 6.0:
			if not a.has("stuck"):
				if not a.has("in"): a.m.queue_free()
				_arrows.remove_at(i)

## An arrow flies on for one frame. True when it has come to something.
static func _one_step(a: Dictionary, dt: float) -> bool:
	var was: Vector3 = a.p
	a.v.y -= a.g * dt
	a.p += a.v * dt
	var u: Vector3 = a.v.normalized()
	a.m.global_transform = _shaft(a.p, a.v)
	if a.has("foe"):
		if _at_him(a, was): return true
	else:
		var m: Variant = Beasts.met(was, a.p)
		if m:
			a.p = was.lerp(a.p, m.t)
			_arrow_in(a, m.b, u)
			return true
	var sea := Sea.level(a.p.x, a.p.z) if a.p.y < 1.0 else -9.0
	if a.p.y < sea and Land.height(a.p.x, a.p.z) < sea - 0.1:
		Bits.splash(a.p.x, a.p.z, 0.35)
		Snd.say("splash", 0.4)
		return true
	# the whole way it flew is looked at, from his own chest on: an arrow never skips a wall
	var s0: Vector3 = a.from if a.from else was
	a.from = null
	var end: Vector3 = a.p
	var n := maxi(1, ceili(s0.distance_to(end) / 0.12))
	for i in range(1, n + 1):
		var q := s0.lerp(end, float(i) / n)
		var what := _stops(q)
		if what == "": continue
		a.p = q
		a.stuck = true
		a.t = 0.0
		var side := u.cross(Vector3.UP)
		a.ax = side.normalized() if side.length() > 0.01 else Vector3.RIGHT
		a.m.global_position = q - u * (0.12 if what == "wood" else 0.18)
		a.b = a.m.global_basis
		Snd.say("chop", 0.35 if what == "wood" else 0.15, 1.6)
		Bits.burst("chip" if what == "wood" else "dust", q, 4)
		return true
	return false

static func _stops(q: Vector3) -> String:
	if q.y < Land.height(q.x, q.z): return "ground"
	for w: Array in Things.near(q.x, q.z):
		if Vector2(w[0] - q.x, w[1] - q.z).length() < w[2] * 0.8 and q.y < w[3] and q.y > w[4]: return "wood"
	for w: Array in Beasts.walls_near(q.x, q.z):
		if q.y > w[5] or q.y < w[6]: continue
		var c := Geometry2D.get_closest_point_to_segment(Vector2(q.x, q.z), Vector2(w[0], w[1]), Vector2(w[2], w[3]))
		if c.distance_to(Vector2(q.x, q.z)) < w[4] + 0.15: return "wood"
	return "wood" if Fight.ask(Build, "within", [q.x, q.y, q.z, 0.05]) else ""

static func _at_him(a: Dictionary, was: Vector3) -> bool:
	var h: Variant = Main.it.hero
	var near := Geometry3D.get_closest_points_between_segments(was, a.p, h.p + Vector3(0, 0.1, 0), h.p + Vector3(0, 1.85, 0))
	if near[0].distance_to(near[1]) > 0.42: return false
	var b: Foe = a.foe
	var w := struck(a.d, b, {})
	if w == "miss": return false
	if w != "hit": Bits.burst("chip", near[0], 5)
	return true

static func _arrow_in(a: Dictionary, b: Foe, u: Vector3) -> void:
	var h: Variant = Main.it.hero
	var d: float = 99.0 if b.calm() and a.full and b.k == "deer" else a.d
	stat.hits += 1
	stat.dealt += minf(d, b.hp)
	win_back(minf(d, b.hp))
	b.hurt(d, a.p - u * 3.0, 0.7, {"sly": true, "him": true})
	Snd.say("hit")
	Snd.say("cut", 0.4, 1.3)
	hold(FEEL.stop.arrow)
	Edge.strike(a.p, 0.0)
	Fight.ask(UI, "flash", ["mark"])
	# it goes where that part of the body goes
	a["in"] = true
	var at := Transform3D(a.m.global_basis, a.p + u * 0.05)
	it.remove_child(a.m)
	var best := -1
	var m := 1e9
	var sk: Skeleton3D = b.fig.sk
	for i in sk.get_bone_count():
		var n := sk.get_bone_name(i)
		if n in ["body", "root"] or n.contains("ear") and not n.contains("Fore") or n.contains("eye") or n.contains("jaw") or n.contains("tail") or n.contains("Toe") or n.contains("Hand") or n.contains("Foot") or n.ends_with("_to"): continue
		var q := (sk.global_transform * sk.get_bone_global_pose(i).origin).distance_squared_to(a.p)
		if q < m:
			m = q
			best = i
	var on := BoneAttachment3D.new()
	sk.add_child(on)
	if best >= 0: on.bone_idx = best
	on.add_child(a.m)
	a.m.transform = (sk.global_transform * sk.get_bone_global_pose(maxi(0, best))).affine_inverse() * at
	a.m.set_meta("it", a.it)
	b.arrows.append(a.m)

static func _give(what: String, n: int) -> void:
	if not first(): Play.give(what, n)
	elif what == "arrow": trial.arrows += n
	elif what == "flintArrow": trial.flints += n
	else: trial.bag[what] = trial.bag.get(what, 0) + n

## The bow's string, and the arrow on it: they follow his hand.
static func _strung() -> void:
	var h: Variant = Main.it.hero
	var g: Node3D = h.fig.grip.get("L")
	var bow: Variant = item(in_hand()).get("model") if hand_kind() == "bow" else null
	var on: bool = bow != null and g != null and g.get_child_count() > 0 and h.fig.visible
	for s: MeshInstance3D in _string: s.visible = on
	_nock.visible = on and draw > 0.02 and armed()
	if not on: return
	var e := 0.83 if bow == "elmBow" else 0.68
	var X := g.global_transform
	var top := X * Vector3(-0.145, e, 0)
	var low := X * Vector3(-0.145, -e, 0)
	var mid := X * Vector3(-0.15, 0, 0)
	if draw > 0.02: mid = mid.lerp((h.fig.grip.R as Node3D).global_position, minf(1.0, draw * 1.6))
	for q: Array in [[_string[0], top, mid], [_string[1], mid, low]]:
		var u: Vector3 = q[2] - q[1]
		q[0].global_transform = Transform3D(_shaft(Vector3.ZERO, u).basis * Basis.from_scale(Vector3(1, u.length(), 1)), q[1] + u * 0.5)
	if _nock.visible:
		var u := (X * Vector3(0.02, 0.02, 0) - mid).normalized()
		_nock.global_transform = _shaft(mid + u * 0.42, u)

# ---------------------------------------------------------------- the body: over his shoulders, on the table, cut up

## Where the middle of a lying body is from its own feet's middle (x, y, z), and half its thickness.
const LIE := {"wolf": [-0.03, 0.18, 0.10, 0.18], "boar": [-0.03, 0.22, 0.12, 0.24], "deer": [0.0, 0.2, 0.12, 0.22]}

static func carrying() -> Variant:
	return _load if is_instance_valid(_load) else null

static func on_table() -> Variant:
	return _table if _table and not _cutting else null

## The nearest body he could take up.
static func body() -> Variant:
	var h: Variant = Main.it.hero
	var best: Foe = null
	var m := 2.1
	for q: Foe in Beasts.list:
		if q.alive or not LIE.has(q.k) or q.held or q.wait > 0.0 or q.gone < 0.7: continue
		var d := Vector2(q.p.x - h.p.x, q.p.z - h.p.z).length()
		if d < m:
			m = d
			best = q
	return best

static func take_up(b: Foe) -> void:
	if b == null or carrying(): return
	_act("pickup", {"from": 0.05, "to": 0.5, "dur": 0.95, "hit": 0.55, "root": true, "k": 14.0, "on": func() -> void:
		if not is_instance_valid(b): return
		_load = b
		b.held = true
		var n := {}
		for m: Node3D in b.arrows:
			if not is_instance_valid(m): continue
			n[m.get_meta("it")] = n.get(m.get_meta("it"), 0) + 1
			m.queue_free()
		b.arrows = []
		if S().gear.get("quiver") != null:
			for q: String in n: _give(q, n[q])
		_burden(true)
		Snd.say("lay", 0.8, 0.8)})

## Something heavy on him, or not: his weapon goes away, and he walks slowly.
static func _burden(on: bool) -> void:
	_tell(Main.it.hero, "heavy", on)
	Play.S.away = on
	Play.wear()

static func set_down() -> void:
	if carrying() == null: return
	var h: Variant = Main.it.hero
	var b := _load
	_load = null
	b.held = false
	b.gone = 0.0
	b.p = h.p + Vector3(sin(h.yaw), 0, cos(h.yaw)) * 0.7
	b.p.y = Land.height(b.p.x, b.p.z)
	b.yaw = h.yaw + PI / 2.0
	_burden(false)
	Snd.say("thud", 0.6)

## What he carries, given out of his hands.
static func hand_over() -> Variant:
	var b: Variant = carrying()
	if b == null: return null
	_load = null
	_burden(false)
	return b

static func lay(t: Variant) -> void:
	var b: Variant = hand_over()
	if b == null: return
	_table = {"x": t.x, "y": t.y, "z": t.z, "a": t.a if "a" in t else 0.0, "b": b}
	_turn_to(t.x, t.z)
	Snd.say("lay", 1.2)

static func _turn_to(x: float, z: float) -> void:
	var h: Variant = Main.it.hero
	if "turn_to" in h: h.set("turn_to", _way_to(x, z))
	else: h.yaw = _way_to(x, z)

## Four cuts, and what the beast gives comes to him.
static func butcher(t: Variant = null) -> void:
	if t == null or not t.has("b"): t = _table
	if not t or _cutting: return
	_cutting = true
	_turn_to(t.x, t.z)
	_one_cut(t, 1)

static func _one_cut(t: Dictionary, n: int) -> void:
	_act("overhead", {"n": "chop", "track": "knock", "dur": 0.5, "hit": STROKE.knock.hit, "root": true, "on": func() -> void:
		Snd.say("cut", 0.8)
		Bits.burst("blood", Vector3(t.x + (randf() - 0.5) * 0.5, t.y + 1.05, t.z + (randf() - 0.5) * 0.4), 7)
		if n < 4: _next_cut = [t, n + 1]
		else: _cut_up(t)})

static var _next_cut := []

static func _cut_up(t: Dictionary) -> void:
	var b: Foe = t.b
	var kind := b.k
	var gives: Dictionary = Data.items().CUTS[kind]
	Beasts.spent(b)
	_table = {}
	_cutting = false
	var i := 0
	for q: String in gives:
		for j in int(gives[q]):
			var what := q
			Bits.it.to_him("meat" if (q.to_lower().contains("eat") or q == "venison") and Main.it.things.shapes.has("meat") else "grassSheaf", Vector3(t.x, t.y + 1.0, t.z), func() -> void: _give(what, 1), i * 0.1)
			i += 1
	if S().has("seen"): S().seen[kind] = 1
	Fight.ask(Play, "did", ["butchered:" + kind])
	Play.save()

## What he carries goes on his shoulders, what is on the table lies there.
static func _bodies() -> void:
	var h: Variant = Main.it.hero
	var b: Variant = carrying()
	if b:
		var at := Vector3(h.position.x, h.position.y + 1.42, h.position.z)
		if h.fig.has_method("bone"): at = (h.fig.bone("LeftShoulder").origin + h.fig.bone("RightShoulder").origin) * 0.5 - Vector3(0, 0.11, 0)
		b.p = h.p
		b.d = 0.0
		var c: Array = LIE[b.k]
		var B := Basis.from_euler(Vector3(0.35, h.yaw + PI / 2.0, 0))   # on its side across his back, its spine along his shoulders
		b.visible = true
		b.transform = Transform3D(B, at - Vector3(sin(h.yaw), 0, cos(h.yaw)) * 0.13 + Vector3(0, 0.20, 0) - B * Vector3(c[0], c[1], c[2]))
	if _table:
		b = _table.b
		if not is_instance_valid(b):
			_table = {}
			return
		b.held = true
		b.p = Vector3(_table.x, _table.y, _table.z)
		b.d = 0.0
		b.visible = true
		var c: Array = LIE[b.k]
		var B := Basis(Vector3.UP, PI / 2.0 + _table.a)
		b.transform = Transform3D(B, Vector3(_table.x, _table.y + 0.92 - c[1] + c[3], _table.z) - B * Vector3(c[0], 0, c[2]))

# ---------------------------------------------------------------- one frame

static func start(_scene: Variant = null) -> void:
	stat = {"hits": 0, "dealt": 0.0, "taken": 0.0, "parry": 0, "block": 0, "slip": 0, "bash": 0, "shots": 0, "killed": 0}
	trial = {"hand": "woodSword", "gear": {"shield": "shield"}, "arrows": 0, "flints": 0, "bag": {}}
	pause = 0.0
	_slow = [0.0, 1.0, 1.0]
	give = {}
	chain = 0
	chain_t = 0.0
	hammer = 0
	back = 0.0
	aware = 0.0
	_arrows = []
	_load = null
	_table = {}
	_cutting = false
	_next_cut = []
	_cut = {}
	_red = 0.0
	_eye = 0.0
	Foes.clock = 0.0
	Foes.turns = {"n": 2, "gap": 0.55, "last": -9.0}
	it = Fight.new()
	it.name = "Fight"
	Main.it.add_child(it)
	let_go()
	_string = []
	for i in 2:
		var m := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = 0.0035
		c.bottom_radius = 0.0035
		c.height = 1.0
		c.radial_segments = 5
		m.mesh = c
		var w := StandardMaterial3D.new()
		w.albedo_color = Color("cbb892")
		w.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.material_override = w
		m.visible = false
		it.add_child(m)
		_string.append(m)
	_nock = _thing("arrow")
	_nock.visible = false
	it.add_child(_nock)
	var glass := CanvasLayer.new()
	glass.layer = 0
	it.add_child(glass)
	_glass = ColorRect.new()
	_glass.set_anchors_preset(Control.PRESET_FULL_RECT)
	_glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var red := ShaderMaterial.new()
	red.shader = load("res://shaders/hurt.gdshader")
	_glass.material = red
	_glass.visible = false
	glass.add_child(_glass)

static func tick(dt: float, real: float) -> void:
	var h: Variant = Main.it.hero
	var I: Variant = _hands()
	var k := hand_kind()
	Foes.clock += dt
	chain_t -= dt
	raised += dt
	_bash_cd -= dt
	_slipped -= real
	_hammer_t += dt
	if _hammer_t > 1.2: hammer = 0
	_back_t -= dt
	if _back_t < 0.0: back = maxf(0.0, back - 12.0 * dt)
	var o: Dictionary = h.one
	# the blade is heard as it whips, not when he is pressed to it
	if o.has("blow") and not _spoke and o.t > o.dur * o.hit - 0.075:
		_spoke = true
		Snd.say("swish", 1.6 if o.end else 1.4, 1.4 if o.kind == "fist" else 0.95 if o.end or o.kind != "sword" else 1.15)
	# the guard comes up as soon as the blow has landed, or takes the place of one only just begun
	if rmb and k != "bow" and o.has("blow") and (_free(o) or o.t < 0.05):
		h.one = {}
		_halt()
		_face(null)
		if o.t < o.dur * o.hit: _cut = {}
		raised = 0.0
	# what was pressed a moment too early
	if _want > 0.0:
		_want -= real
		if h.dash.is_empty() and _free(h.one): swing()
	if _want_bash > 0.0:
		_want_bash -= real
		if rmb and h.dash.is_empty() and _free(h.one) and _bash_cd <= 0.0: bash()
	if _want_dash > 0.0:
		_want_dash -= real
		if h.dash.is_empty(): dash()
	if _next_cut and h.one.is_empty():
		var q := _next_cut
		_next_cut = []
		_one_cut(q[0], q[1])
	_watch(h, I, k, dt)
	_stance(h, I, k, dt)
	_fly(dt)

## Who means him harm, and how near: the eye steps aside for it, and he stands ready.
static func _watch(h: Variant, I: Variant, k: String, dt: float) -> void:
	near = null
	var m := 14.0
	for b: Foe in Beasts.list:
		if b.alive and b.wait <= 0.0 and b.K.has("foe") and not b.calm() and b.d < m:
			m = b.d
			near = b
	aware = 2.0 if near and m < 8.0 else maxf(0.0, aware - dt)
	_tell(I, "foe", k != "bow" and near != null and not near.K.has("shoots") and m < 12.0)
	_tell(I, "foe_d", m)
	_tell(h, "alert", aware > 0.0)
	_tell(h, "look", near.p + Vector3(0, near.K.tall * 0.75, 0) if near else null)

## The guard, the draw and the heavy blow wound up.
static func _stance(h: Variant, I: Variant, k: String, dt: float) -> void:
	var free: bool = _can() and h.dash.is_empty()
	var face := false
	var aim := false
	if give:
		give.t += dt
		if give.t > give.dur or not rmb: give = {}
	if rmb and free and k == "bow":
		aim = true
		face = true
		_face(null)
		if armed() and h.one.is_empty():
			var was := draw
			draw = minf(1.0, draw + dt / BOW.draw)
			if was == 0.0: Snd.say("creak", 0.35, 1.5)
			if was < 1.0 and draw >= 1.0: Fight.ask(UI, "flash", ["full"])
			_held_t = _held_t + dt if draw >= 1.0 else 0.0
	elif rmb and free:
		face = true
		if h.one.is_empty():   # he turns to whose blow lands soonest, else the nearest before him
			var b := _threat()
			_face(_way_to(b.p.x, b.p.z) if b else null)
	elif not rmb: draw = 0.0
	if wind > 0.0:
		if not free or rmb or not h.one.is_empty() or k != "sword" and k != "spear": wind = 0.0
		elif not lmb:
			if wind > FEEL.wind[0]: _heavy()
			else: wind = 0.0
		else:
			var was := wind
			wind += dt
			face = true
			var b := target(2.5)
			_face(_way_to(b.p.x, b.p.z) if b else null)
			if was < FEEL.wind[1] and wind >= FEEL.wind[1] and not "wind" in h: Snd.say("tell", 1.0, 1.5)
	_tell(I, "face", face)
	if not first():
		h.facing = face
		h.guarding = rmb and free and k != "bow"
	_tell(I, "aim", aim)
	_tell(h, "draw", draw)
	# the hero of the first piece keeps these himself
	_tell(h, "rmb", rmb)
	_tell(h, "lmb", wind > 0.0)
	_tell(h, "wind", wind)

## Whom his guard turns to.
static func _threat() -> Foe:
	var best: Foe = null
	var m := 1e9
	for b: Foe in Beasts.list:
		if not b.alive or not b.K.has("foe") or b.calm() or b.d > 9.0: continue
		if b.st == "wind" or b.st == "strike" or b.st == "charge" or b.st == "gore" or b.st == "warn":
			var soon: float = b.t + (b.a.dur * b.a.hit if b.a and b.st == "wind" else 0.0) + b.d * 0.05
			if soon < m:
				m = soon
				best = b
	return best if best else target(4.0)

## After he has moved: the blade finds what it finds, and what hangs on him goes where he is.
static func after(dt: float, real: float) -> void:
	var h: Variant = Main.it.hero
	var o: Dictionary = h.one
	h.fig.sk.force_update_transform()
	_sweep()
	_strung()
	_bodies()
	var on: Variant = null
	var far := 0.0
	var g: Node3D = h.fig.grip.get("R")
	if g:
		for m in g.get_children():
			if m is MeshInstance3D and m.mesh: far = maxf(far, m.mesh.get_aabb().end.y)
		if o.has("blow") and far > 0.0 and o.get("kind") != "fist" and o.get("track") != "chop" and o.get("track") != "mine":
			var T: float = o.dur * o.hit
			if o.t > T - 0.085 and o.t < T + 0.10: on = o
		Edge.it.tick(dt, real, on, g, far * 0.42, far * 1.02)
	# the eye's push: in within a few hundredths of a second, and home as the view itself goes home
	if _eye > 0.0:
		var q := minf(_eye, real * 9.0)
		_eye -= q
		var v: Variant = Main.it.view
		if "got" in v: v.got = maxf(0.8, v.got - q)
	_red = maxf(0.0, _red - real * 2.6)
	_glass.visible = _red > 0.01
	if _glass.visible: (_glass.material as ShaderMaterial).set_shader_parameter("k", _red)

# ---------------------------------------------------------------- the rest

## Pieces set together from the models: [name, x, y, z, turned].
static func group(list: Array) -> Node3D:
	var g := Node3D.new()
	for q: Array in list:
		var m := _thing(q[0])
		m.position = Vector3(q[1], q[2], q[3])
		m.rotation.y = q[4]
		g.add_child(m)
	return g

## Everything that hunts him lets him be; all: and is whole again, where it lives.
static func calm(all := false) -> void:
	for b: Foe in Beasts.list:
		if not b.alive: continue
		b.st = "graze"
		b.t = 1.0
		b.a = {}
		b.grudge = 0.0
		if not all: continue
		b.hp = b.K.hp
		if b.d < 30.0:
			b.p = Vector3(b.hx, Land.height(b.hx, b.hz), b.hz)

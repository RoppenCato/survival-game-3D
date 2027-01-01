class_name Fight
extends Node3D
## His blows, his guard, his dash and his bow, and what he does with what he has killed. What a blow weighs is in FEEL: a held breath, a shiver of the one who is
## struck, a shove, a mark, a sound, a small push of the eye. Never a shake of the picture (Robin).
## Main asks `flow(real)` how much of the time goes by, then calls `tick(dt, real)` before the hero moves and `after(dt, real)` when he has moved.

static var it: Fight

## How it feels. Seconds and metres. Tuned by eye and by script; only a hand on the mouse can judge them.
const FEEL := {
	# the held breath: for this long the world hardly moves
	"stop": {"light": 0.055, "last": 0.095, "heavy": 0.120, "kill": 0.065, "held": 0.060, "parry": 0.110, "hurt": 0.070, "hurt_hard": 0.115, "block": 0.045, "bash": 0.085, "arrow": 0.045, "again": 0.6},
	"lead": 0.018, "lead_hurt": 0.040,      ## it begins this long after the blow, so that what is held is a body already giving
	# and after it the world comes back slowly: [seconds, how fast it goes at first]
	"slow": {"parry": [0.32, 0.30], "slip": [0.45, 0.32], "finish": [0.22, 0.25], "last": [0.30, 0.22], "break": [0.25, 0.40]},
	# how far the eye goes nearer, once, and glides back
	"eye": {"light": 0.05, "last": 0.20, "heavy": 0.32, "kill": 0.34, "parry": 0.30, "hurt": 0.12, "hurt_hard": 0.32, "bash": 0.18},
	"throw": 3.0,          ## how fast a common blow throws the struck one (it comes to rest in half a metre)
	"throw_least": 1.15, "aside": 0.7,      ## a light cut: at least so much of that, and so much of it the way the blade went
	"shiver": 0.028,       ## how far the struck one shivers while the breath is held
	"blink": 0.26,         ## how pale it blinks
	"keep": 0.32, "keep_slow": 0.42,       ## a press made this long too early is kept, and answered as soon as he can; the longer with what is slow
	"free": 0.10,          ## after a blow has landed he may do the next thing this soon: a guard, a dash, a push always, the next blow where the stroke itself says no other time (next)
	"eased": 0.28,         ## and so long after it he goes and looks where he will again, though a heavy weapon is still being carried through
	"step": {"light": 1.05, "last": 1.35, "heavy": 1.7, "bash": 0.85, "wood": 2.2},   ## how far a blow carries him to what he strikes at
	"chain": 0.62, "chain_slow": 0.85,      ## how long after a blow the next is still part of the same chain
	"wind": [0.18, 0.35],  ## held this long a blow is heavy, and this long full
	"gather": 0.055, "loose": 0.05,         ## the button still down so far into a cut, the blade waits drawn back; let go, it lands this soon after (never sooner than a quick press would)
	"parry": 0.24, "parry_boss": 0.19,      ## how long after the guard goes up it throws a blow back
	"slip": 0.20,          ## a dash begun this short a time before the blow is a perfect one
	"back": 0.35, "back_t": 5.0}            ## of what a blow took, this share of what he deals one who stands open comes back to him, for so long

## Each stroke: its poses (track, src/strokes.gd), how long it takes, and when in it the blow lands (hit, a part of the time). next: so long after it has landed the next may begin. lead: the part of it, in seconds, in
## which the blade is only drawn round from the blow before it (src/swords.gd): a blow that follows no other closely begins there, and lands as soon after the press as a knife's.
static var STROKE := {}

## Made as the game begins and not as the script is read: the strokes are another script's, and which of two that know each other is read first is anybody's guess.
static func table() -> void:
	if STROKE: return
	STROKE = {
		"cut1": {"track": Strokes.TRACK.cut1, "dur": 0.42, "hit": 0.32}, "cut2": {"track": Strokes.TRACK.cut2, "dur": 0.42, "hit": 0.33},
		"last": {"track": Strokes.TRACK.cut3, "dur": 0.56, "hit": 0.34}, "heavy": {"track": Strokes.TRACK.heavy, "dur": 0.52, "hit": 0.22},
		"club": {"track": Strokes.TRACK.club, "dur": 0.50, "hit": 0.34, "next": 0.21}, "chop": {"track": Strokes.TRACK.chop, "dur": 0.62, "hit": 0.50},
		"mine": {"track": Strokes.TRACK.mine, "dur": 0.66, "hit": 0.52}, "knock": {"track": Strokes.TRACK.knock, "dur": 0.42, "hit": 0.68},
		"tap": {"track": Strokes.TRACK.knock, "dur": 0.26, "hit": 0.42, "from": 0.36, "to": 0.98},
		# the sword's own since 2026-12-31 (Robin: "the sword be slowed down by half?"); the knives have cut1, cut2, last and heavy
		"sword1": _sword(0), "sword2": _sword(1), "sword3": _sword(2), "swordHeavy": _carried("heavy", 0.52, 0.22, 0.80, 0.30),
		"stab": {"up": "idle", "dur": 0.44, "hit": 0.36}, "stab2": {"up": "idle", "dur": 0.54, "hit": 0.40}, "stabh": {"up": "idle", "dur": 0.50, "hit": 0.26},
		"fist": {"up": "idle", "dur": 0.38, "hit": 0.34}, "fist2": {"up": "idle", "dur": 0.38, "hit": 0.34, "left": true},
		"bash": {"track": Stance.TRACK.bash, "dur": 0.36, "hit": 0.30}, "kick": {"track": Stance.TRACK.kick, "dur": 0.50, "hit": 0.30}, "kick_low": {"track": Stance.TRACK.kick_low, "dur": 0.48, "hit": 0.30},
		"brand": {"up": "idle", "dur": 0.42, "hit": 0.34},
		"great1": _carried("great1", 0.68, 0.42, 0.76, 0.26, 0.16, 0.28), "great2": _carried("great2", 0.68, 0.42, 0.76, 0.26, 0.16, 0.28),
		"greatLast": _carried("greatLast", 0.84, 0.44, 0.94, 0.30, 0.16, 0.28), "greatHeavy": _carried("greatHeavy", 0.70, 0.32, 0.86, 0.36),
		"long1": _carried("long1", 0.52, 0.35, 0.68, 0.22, 0.24, 0.20), "long2": _carried("long2", 0.52, 0.35, 0.68, 0.22, 0.24, 0.20),
		"longLast": _carried("longLast", 0.68, 0.38, 0.84, 0.28, 0.20, 0.22), "longHeavy": _carried("longHeavy", 0.60, 0.26, 0.78, 0.32),
		# out of a leap: up to the pose at `ready`, held there while he falls, and the blow lands as his feet do
		"leapSlam": _leaper("leapSlam", "club"), "leapStab": _leaper("leapStab", "heavy"), "leapSpear": _leaper("leapSpear", "heavy"), "leapGreat": _leaper("leapGreat", "club"),
		# the hand opens at `hit`
		"throwSpear": {"track": _tr("throwSpear", "cut1"), "dur": 0.48, "hit": 0.42}, "throwAxe": {"track": _tr("throwAxe", "cut1"), "dur": 0.44, "hit": 0.42},
		"looseCross": {"track": _tr("looseCross", ""), "up": "idle", "dur": 0.30, "hit": 0.9}, "loadCross": {"track": _tr("loadCross", ""), "up": "idle", "dur": 2.2, "hit": 0.92}}

## A movement by its name where the Art Director has made it (src/strokes.gd, src/stance.gd), else the older one that stands in for it.
static func _tr(n: String, else_: String) -> Variant:
	return Strokes.TRACK.get(n, Stance.TRACK.get(n, Strokes.TRACK.get(else_)))

## A sword's cut (src/swords.gd).
static func _sword(i: int) -> Dictionary:
	return {"track": Strokes.TRACK["sword%d" % (i + 1)], "dur": Swords.ENDS[i], "hit": Swords.MARK[i] / Swords.ENDS[i], "lead": Swords.LEAD[i], "next": Swords.NEXT[i]}

## A stroke that was made for `dur` seconds, carried on longer once it has landed, and where it follows another drawn back for it more slowly (its first part, `draws`, takes `lead` seconds more): it answers a press as soon
## as before, and the next waits for it.
static func _carried(n: String, dur: float, hit: float, longer: float, next: float, lead := 0.0, draws := 0.2) -> Dictionary:
	var o := {"track": Swords.carried(_tr(n, n), dur, hit, longer, lead, draws), "dur": lead + longer, "hit": (lead + dur * hit) / (lead + longer), "next": next}
	if lead > 0.0: o.lead = lead
	return o

static func _leaper(n: String, else_: String) -> Dictionary:
	var own: bool = Strokes.TRACK.has(n) or Stance.TRACK.has(n)
	return {"track": _tr(n, else_), "dur": 0.70 if own else 0.62, "hit": 0.50 if own else 0.34 if else_ == "club" else 0.22, "ready": 0.35 if own else 0.16 if else_ == "club" else 0.10}

## What each kind of weapon does: d how hard, reach, k how it throws, cost in breath, arc how wide; times ITEM.pw of the thing itself. bal: how much more it puts the
## struck one out of balance; open: how much harder it bites one who stands open; quick: how much sooner its blows are done. light: how hard a common blow throws, against a great one (1.9); beat: for how many quick
## blows one of it counts (`hammer`, and for a boar: Foe._answer_boar); stop: how much longer the breath is held at it. Ask `arm(it)`: a weapon may differ from its kind (Arms.ITEM).
const ARM := {
	"sword": {"d": 17.5, "reach": 1.5, "k": 1.0, "cost": 10.0, "chain": 3, "bal": 1.5, "light": 1.15, "beat": 2, "stop": 1.3}, "spear": {"d": 8.0, "reach": 2.25, "k": 0.8, "cost": 5.0, "arc": 0.5, "chain": 3},
	"axe": {"d": 9.2, "reach": 1.4, "k": 1.1, "cost": 6.5, "bal": 1.1}, "pick": {"d": 8.0, "reach": 1.4, "k": 1.1, "cost": 6.5, "bal": 1.1}, "club": {"d": 9.2, "reach": 1.35, "k": 1.3, "cost": 7.8, "bal": 1.2},
	"rod": {"d": 2.0, "reach": 1.3, "k": 0.5, "cost": 3.0}, "torch": {"d": 4.0, "reach": 1.3, "k": 0.8, "cost": 4.0},
	"great": {"d": 25.0, "reach": 1.8, "k": 1.7, "cost": 16.0, "arc": 1.25, "chain": 3, "bal": 2.0, "beat": 2, "stop": 1.4}, "long": {"d": 22.0, "reach": 1.8, "k": 1.25, "cost": 13.0, "arc": 1.2, "chain": 3, "bal": 1.4, "beat": 2, "stop": 1.35},
	"throw": {"d": 16.0, "reach": 1.2, "k": 1.3, "cost": 6.0}, "bow": {"d": 0.0, "reach": 1.2, "k": 1.0, "cost": 0.0}, "cross": {"d": 0.0, "reach": 1.2, "k": 1.0, "cost": 0.0}, "fist": {"d": 3.0, "reach": 1.1, "k": 0.7, "cost": 3.0}}
const THROUGH := {"shield": 0.2, "bare": 0.5}      ## what goes through a guard
const COST := {"heavy": 12.0, "dash": 14.0, "bash": 14.0, "block": 10.0, "block_bare": 18.0}
## The heavy blow, against a common one of the same weapon: wound up half, wound up full, its breath, and how far it puts the struck one out of balance. A weapon that is slow has the more in each common blow and the less here.
const HEAVY := {"sword": [1.4, 2.0, 20.0, 0.75], "great": [1.35, 1.9, 27.0, 0.75], "long": [1.35, 1.9, 22.0, 0.75]}
const HEAVY_QUICK := [1.6, 2.4, 12.0, 1.0]      ## a knife, a spear
const BASH := {"reach": 1.65, "cd": 0.75, "d": 0.35, "kick": 0.85, "kick_d": 4.0, "throw": 5.5, "stagger": 0.55}
## sure: so far it comes to where the mark points, drawn full; beyond that it falls below it. (Robin, 2026-12-29: "the arrow should go more straight than it does now. Its too bendy": it was 42 m/s and
## a drop of 7, and it was sent in an arc to 90 m whenever nothing nearer lay under the mark.)
const BOW := {"draw": 1.5, "speed": 66.0, "drop": 4.0, "sure": 45.0, "d": 30.0, "flint": 1.25}
const CROSS := {"speed": 82.0, "drop": 3.0, "sure": 60.0, "d": 52.0}      ## loaded in STROKE.loadCross, and then it waits
## What leaves his hand: the spear with the right button held (Robin, 2026-12-28), the throwing axe always. m: how much harder than a blow with it. It is never lost (Lying.stuck).
const THROW := {"spear": {"speed": 27.0, "drop": 10.0, "sure": 22.0, "m": 2.6, "cost": 8.0, "stroke": "throwSpear"}, "throw": {"speed": 20.0, "drop": 12.0, "sure": 15.0, "m": 1.0, "cost": 6.0, "stroke": "throwAxe", "spin": 15.0}}
## A blow out of a leap costs three times the breath (Robin, 2026-12-28) and bites so much harder; `most`: so far it carries him to whom he means.
const LEAP := {"cost": 3.0, "m": 2.5, "m_slow": 2.1, "most": 2.6, "least": 0.17}
## What is left of a blow for the second it meets, the third ... (Robin, 2026-12-29: he ended up "slashing everything with my sword til they die"): a blade bites him it is meant for, and only grazes the next. The broad
## and heavy weapons go through more of them, at their price in breath and time. A raised shield stops it there. big: a heavy blow, the last of a row, one out of a leap.
const SWEEP := {"sword": [0.30], "axe": [0.25], "pick": [0.20], "club": [0.30], "long": [0.60, 0.35, 0.20], "great": [0.75, 0.55, 0.35]}
const SWEEP_BIG := {"sword": [0.45, 0.20], "axe": [0.40, 0.20], "pick": [0.30], "club": [0.50, 0.30], "long": [0.65, 0.40, 0.25], "great": [0.80, 0.60, 0.40]}
## The flow (Robin, the same day: "Its cool you can attack and parry someone that comes from the side, effectively doing like a combo"): who has just had his blow parried stands open, and the next stroke goes to him, sooner than
## others and at no breath, wherever he stands; the one after that is again for him he looks at. One parry after the other makes the answers quicker still. t: so long it is his; quick: how much sooner; more: with each parry.
const FLOW := {"t": 1.3, "quick": 1.22, "more": 0.07, "most": 3, "keeps": 4.0, "breath": 6.0}
const HELD := ["sword", "spear", "great", "long"]      ## with these the button held winds up a heavy blow

## What a fight came to, for the arena and the tests to tell.
static var stat := {}
static var pause := 0.0            ## the breath held, seconds left
static var _lead := 0.0            ## and so long until it is held
static var opened: Foe = null      ## whose blow he has just parried: the answer is his
static var _opened_t := 0.0
static var row := 0                ## parries in one flow
static var _row_t := 0.0
static var lmb := false
static var rmb := false
static var draw := 0.0             ## how far the bow is drawn, 0 to 1
static var wind := 0.0             ## how long the heavy blow has been wound up
static var raised := 9.0           ## how long the guard has been up
static var give := {}              ## a blow being taken on the guard: {kind: "parry" | "block" | "blockhard", t, dur}
static var chain := 0
static var chain_t := 0.0
static var hammer := 0             ## quick blows in a row: whoever has a shield learns them. One of a slow weapon counts for more (ARM.beat)
static var _rest := 0.0            ## so long until the next blow may begin; less than nought: so long he has been ready for it
static var _down := 0.0            ## how long the left button has been held
static var back := 0.0             ## health that his own blows may still win back
static var near: Foe = null        ## the nearest that means him harm: the eye steps aside for it
static var aware := 0.0            ## something near means him harm

static var _hammer_t := 0.0
static var _back_t := 0.0
static var _slow := [0.0, 1.0, 1.0]  ## seconds left, of how many, how fast at first
static var _want := 0.0
static var _want_dash := 0.0
static var _want_bash := 0.0
static var _want_throw := 0.0
static var cocked := 1.0           ## how far the crossbow is loaded, 0 to 1
static var _trails := []           ## the pale streaks behind what flies: {m, mat, a, b, k, by}
static var _bash_cd := 0.0
static var _spoke := false
static var _cut := {}              ## the stroke whose blade is on its way: {o, kind, m, big, foe, thing, met}
static var _eye := 0.0
static var _arrows := []
static var _other: Foe = null      ## of two on his shoulders the one he took up first, and lays down last
static var _sheds := 0.0           ## so long until that one comes off him too
static var _load: Foe = null
static var _table := {}
static var _cutting := false
static var _string := []
static var _nock: MeshInstance3D
static var _glass: ColorRect
static var _red := 0.0
static var _slipped := 0.0
static var _still := 0.0
static var _held := 0.0            ## how long the cut under way has waited with the button down

# ---------------------------------------------------------------- what the others have, or have not yet

## Calls a function another module may not have written yet; null when it has not.
static func ask(module: Variant, f: String, args := []) -> Variant:
	return module.callv(f, args) if module.has_method(f) else null

static func in_hand() -> Variant:
	return Play.in_hand()

static func item(what: Variant) -> Dictionary:
	return Data.items().ITEM.get(what, {}) if what else {}

static func hand_kind() -> String:
	return item(in_hand()).get("hand", "")

## What the thing in his hand, or any other, does as a weapon.
static func arm(what: Variant) -> Dictionary:
	var I := item(what)
	var A: Dictionary = ARM.get(I.get("hand", "fist"), ARM.fist)
	return A.merged(I.arm, true) if I.has("arm") else A

static func shoots() -> bool:
	return hand_kind() in Arms.SHOOTS

## Whether the right button held aims what he throws.
static func aiming() -> bool:
	return rmb and hand_kind() in THROW and _can() and not Main.it.hero.down

static func shielded() -> bool:
	return Main.it.hero.in_hand.get("arm") != null

static func torch_lit() -> bool:
	return Main.it.hero.torch_on

static func sneaking() -> bool:
	return Main.it.hands.sneak_on

static func hp() -> float:
	return Play.S.hp

static func heal_to(n: float) -> void:
	Play.S.hp = n

static func tire(n: float) -> bool:
	return bool(Play.tire(n))

# ---------------------------------------------------------------- time and the eye

## How much of the time that goes by goes by in the world: a blow that lands holds its breath, a parry and a last blow slow it.
static var real := 0.0      ## the seconds of this frame, whatever the blows do to time

static func flow(secs: float) -> float:
	real = secs
	var left := secs
	var dt := 0.0
	if _lead > 0.0:
		var q := minf(_lead, left)
		_lead -= q
		left -= q
		dt = q
	if pause > 0.0 and left > 0.0:
		var q := minf(pause, left)
		pause -= q
		left -= q
		dt += q * 0.03
	if left > 0.0:
		var k := 1.0
		if _slow[0] > 0.0:
			_slow[0] -= left
			k = lerpf(_slow[2], 1.0, smoothstep(0.35, 1.0, 1.0 - maxf(0.0, _slow[0]) / _slow[1]))
		dt += left * k
	return dt

static func hold(s := 0.05, lead: float = FEEL.lead) -> void:
	if pause <= 0.0: _lead = lead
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
	var h: Hero = Main.it.hero
	var o: Dictionary = h.one
	if not o.has("soft"): return      # (a crossbow being loaded is not: only a dash, a blow or another weapon breaks that off)
	h.one = {}
	if not o.has("did") and o.has("on"): o.on.call()

static func press(on := true) -> void:
	if on: _drop()
	if Fish.press(on):
		lmb = false
		return
	lmb = on
	if not on: return
	_down = 0.0
	if rmb and shoots(): _loose()
	elif hand_kind() == "throw" or rmb and hand_kind() == "spear": throw_it()
	elif rmb and not Main.it.hero.down: bash()
	else: swing()

static func guard(on := true) -> void:
	if on:
		_drop()
		Fish.drop()
	if on and not rmb:
		raised = 0.0
		_want = 0.0      # the blow that waited its turn is not what he wants any more
	rmb = on
	if not on: draw = 0.0

static func let_go() -> void:
	lmb = false
	rmb = false
	_want = 0.0
	_want_dash = 0.0
	_want_bash = 0.0
	_want_throw = 0.0
	draw = 0.0
	wind = 0.0
	give = {}
	Main.it.hands.aim = false
	Main.it.hands.sights = false
	Main.it.hero.facing = false

static func armed() -> bool:
	var s: Dictionary = Play.S
	return shoots() and s.gear.get("quiver") != null and Play.nocked() != ""

static func drawing() -> float:
	return draw

## Whether something near is after him.
static func hunted(near := 25.0) -> bool:
	for b: Foe in Beasts.list:
		if b.alive and b.K.has("foe") and not b.calm() and b.d < near: return true
	return false

static func _can() -> bool:
	var h: Hero = Main.it.hero
	var I: Hands = Main.it.hands
	return not (h.down or h.fixed and not h.fixed.get("arms") or h.heavy or h.swim or I.build)

## Whether he is in the middle of it: a foe is at him, not one that only stands off and watches or warns.
static func at_him(near := 7.0) -> bool:
	for b: Foe in Beasts.list:
		if b.alive and b.K.has("foe") and b.d < near and not b.calm() and b.st not in ["warn", "rouse", "flee", "scared"]: return true
	return false

## A blow that has done its work no longer holds him: not from a guard or a push (loose), nor, a while later where the weapon is a slow one, from the next blow.
static func _free(o: Dictionary, loose := false) -> bool:
	if o.is_empty(): return true
	if not o.has("blow"): return false
	return loose and _drawing(o) or o.t > o.dur * o.hit + (FEEL.free if loose else float(o.get("next", FEEL.free)))

## The blade is only being drawn round for it: nothing is struck yet, and he can let it be.
static func _drawing(o: Dictionary) -> bool: return o.has("lead") and o.t < float(o.lead) + 0.05

## He lets be what he was drawn back for: it has cost him nothing, and it is not one of the row.
static func _lets_be(o: Dictionary) -> void:
	if not o.has("blow") or not _drawing(o): return
	if o.has("paid"): Play.S.st = minf(Play.max_st(), Play.S.st + o.paid)
	hammer = maxi(0, hammer - int(o.arm.get("beat", 1)))
	chain = posmod(chain - 1, int(o.arm.get("chain", 2)))
	_cut = {}

# ---------------------------------------------------------------- what he strikes at

## The one in reach nearest to the way he looks.
static func target(reach: float) -> Foe:
	var h: Hero = Main.it.hero
	if to_answer(reach): return opened
	var look: float = Main.it.view.yaw
	var best: Foe = null
	var m := 1e9
	for q: Foe in Beasts.list:
		if not q.alive or q.team or q.wait > 0.0 or q.K.has("tame") or q.d > reach + 3.0: continue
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

## He whose blow he has just parried, if he can reach him: beside him too, where he does not look.
static func to_answer(reach: float) -> bool:
	if _opened_t <= 0.0 or not is_instance_valid(opened) or not opened.alive or opened.d > reach + opened.K.r + 0.9: return false
	return absf(opened.p.y - Main.it.hero.p.y) < 1.8

static func _way_to(x: float, z: float) -> float:
	var h: Hero = Main.it.hero
	return atan2(x - h.p.x, z - h.p.z)

static func _face(yaw: Variant) -> void:
	Main.it.hero.at = yaw

## A step to where the blow finds it, over the time the blow takes: what carries him there is the blow itself. gap: how far to go, less than nought to go back.
static func _glide(x: float, z: float, gap: float, t: float) -> void:
	var h: Hero = Main.it.hero
	var u := Vector3(x - h.p.x, 0.0, z - h.p.z).normalized()
	Main.it.hero.step = null
	if absf(gap) > 0.04: h.step = {"x": u.x * gap / t, "z": u.z * gap / t, "t": t}

## close: the part of his reach he stops at before the one he strikes.
static func _step_in(foe: Foe, reach: float, t: float, most: float, close := 0.62) -> void:
	var far := Vector2(foe.p.x - Main.it.hero.p.x, foe.p.z - Main.it.hero.p.z).length()
	_glide(foe.p.x, foe.p.z, clampf(far - foe.K.r - reach * close, 0.0, most), t)

## What the axe or the pick would bite: a tree, a trunk, a stone.
static func _wood_or_stone(tool: Variant) -> Variant:
	var h: Hero = Main.it.hero
	for yaw: float in [Main.it.view.yaw, h.yaw]:
		var q: Variant = WaysIn.before(h, yaw)
		if q == null: q = Gather.before(h, yaw, tool)
		if q: return q
	return Quarry.hard(h, Main.it.view.yaw) if Gather.is_pick(tool) else null

## How far its bark or its face is from its middle.
static func _thick(thing: Dictionary) -> float:
	return thing.get("bark", Gather.TREE[thing.sp].bark) if thing.k == "tree" else Quarry.face(thing, Main.it.hero) if thing.k in ["crag", "boulder"] else thing.r

# ---------------------------------------------------------------- the blow

static func swing() -> void:
	var h: Hero = Main.it.hero
	var k := hand_kind() if hand_kind() else "fist"
	if not _can() or k in Arms.SHOOTS or k == "throw": return
	var A := arm(in_hand())
	if h.dash or not _free(h.one) or h.one.is_empty() and _rest > 0.0 and not (opened != null and _opened_t > 0.0):
		_want = FEEL.keep_slow if A.get("beat", 1) > 1 else FEEL.keep
		return
	if h.jumped and not h.ground and not h.swim and _from_above(k): return
	_want = 0.0
	var tool: Variant = in_hand()
	var foe := target(A.reach + 0.75)
	var thing: Variant = null
	if foe == null: thing = _wood_or_stone(tool)
	var answers := foe != null and foe == opened and _opened_t > 0.0
	var paid: float = A.cost if not answers and (foe or k != "axe" and k != "pick") else 0.0
	if not Feats.fresh(tool, foe != null) and paid > 0.0 and not tire(paid): return
	_face(_way_to(foe.p.x, foe.p.z) if foe else _way_to(thing.x, thing.z) if thing else null)
	chain = (chain + 1) % int(A.get("chain", 2)) if chain_t > 0.0 else 0
	var last := chain == 2
	var n := "cut1"
	match k:
		"spear": n = "stab2" if last else "stab"
		"club": n = "club"
		"axe": n = "chop" if thing else "club"      # both hands only at a tree: a blow in the air is the one he fights with (Robin, 2026-12-28)
		"pick": n = "mine" if thing else "club"
		"fist": n = "fist2" if chain == 1 else "fist"
		"great", "long": n = k + ["1", "2", "Last"][chain]
		_: n = (["cut1", "cut2", "last"] if A.has("knife") else ["sword1", "sword2", "sword3"])[chain]
	var s := _quicker(STROKE[n], A.get("quick", 1.0))
	if answers:
		s = _quicker(s, FLOW.quick + FLOW.more * mini(row - 1, FLOW.most))
		_opened_t = 0.0
		stat.answer = stat.get("answer", 0) + 1
	var lead: float = s.get("lead", 0.0)
	var from := lead if answers else clampf(-_rest, 0.0, lead)      # what follows another at once is drawn round from it, what comes later begins the later in its way
	var t: float = s.dur * s.hit - from
	if foe: _step_in(foe, A.reach, t, FEEL.step.last if last else FEEL.step.light)
	elif thing and (k == "axe" or k == "pick") and not (h.on and h.on.g >= 0 and thing.k in ["crag", "boulder"]):      # on the stone itself he strikes where he stands
		var far := Vector2(thing.x - h.p.x, thing.z - h.p.z).length()
		_glide(thing.x, thing.z, clampf(far - _thick(thing) - (0.96 if k == "axe" else 1.02), -0.5, FEEL.step.wood), t)
	_spoke = false
	if not last:
		hammer += int(A.get("beat", 1))
		_hammer_t = 0.0
	var o := {"face": true, "blow": true, "slow": 0.5, "k": 42.0, "kind": k, "end": last, "foe": foe, "arm": A,
		"on": func() -> void:
			chain_t = FEEL.chain_slow if s.has("lead") else FEEL.chain
			_rest = s.get("next", FEEL.free),
		"done": func() -> void:
			_face(null)
			if lmb and not k in HELD: swing()
			elif lmb: wind = 0.001}
	if k in HELD: o.waits = true
	if paid > 0.0: o.paid = paid
	o.merge(s)
	o.t = from
	o.began = from
	if lead > 0.0 and from < lead:      # the step comes with the cut, not while he draws back
		h.step = null
		o.steps = true
	h.act(n if s.has("track") else "idle", o)
	_cut = {"o": h.one, "kind": k, "arm": A, "m": 1.5 if last else 1.0, "big": last, "foe": foe, "thing": thing, "tool": tool, "met": [], "main": foe}

## The same stroke done sooner, all of it.
static func _quicker(s: Dictionary, k: float) -> Dictionary:
	if k == 1.0: return s
	var o := {"dur": s.dur / k}
	for n: String in ["lead", "next"]: if s.has(n): o[n] = s[n] / k
	return s.merged(o, true)

## How many blows of it fall in a second when each follows the last as soon as it can.
static func pace(it_: Variant) -> float:
	table()
	var A := arm(it_)
	var k := str(item(it_).get("hand", "fist"))
	if k == "throw": return 1.0 / float(STROKE.throwAxe.dur)
	var row_: Array = {"spear": ["stab", "stab", "stab2"], "axe": ["club"], "pick": ["club"], "club": ["club"], "rod": ["cut1"], "torch": ["cut1"], "great": ["great1", "great2", "greatLast"], "long": ["long1", "long2", "longLast"],
		"sword": ["cut1", "cut2", "last"] if A.has("knife") else ["sword1", "sword2", "sword3"]}.get(k, ["fist", "fist2"])
	row_ = row_.slice(0, int(A.get("chain", 2)))
	var t := 0.0
	for i in row_.size(): t += (STROKE[row_[i]].dur * STROKE[row_[i]].hit + float(STROKE[row_[i]].get("next", FEEL.free))) / float(A.get("quick", 1.0)) + FEEL.stop["last" if i == 2 else "light"] * A.get("stop", 1.0) + 0.012
	return row_.size() / t

static func _heavy() -> void:
	var h: Hero = Main.it.hero
	var full: bool = wind >= FEEL.wind[1]
	wind = 0.0
	var k := hand_kind()
	var A := arm(in_hand())
	var H: Array = HEAVY_QUICK if A.has("knife") else HEAVY.get(k, HEAVY_QUICK)
	var foe := target(A.reach + 1.4)
	if not Feats.fresh(in_hand(), foe != null) and not tire(H[2]): return
	if foe != null and foe == opened: _opened_t = 0.0
	var s: Dictionary = STROKE.stabh if k == "spear" else STROKE.heavy if A.has("knife") else STROKE[k + "Heavy"]
	s = _quicker(s, A.get("quick", 1.0))
	_face(_way_to(foe.p.x, foe.p.z) if foe else null)
	if foe: _step_in(foe, A.reach, s.dur * s.hit, FEEL.step.heavy)
	_spoke = true
	hammer = 0
	Snd.say("heavy")
	var o := {"face": true, "blow": true, "slow": 0.3, "k": 44.0, "kind": k, "end": true, "foe": foe, "arm": A,
		"on": func() -> void: _rest = s.get("next", FEEL.free),
		"done": func() -> void:
			_face(null)
			chain = 2
			chain_t = 0.3}
	o.merge(s)
	h.act("heavy" if s.has("track") else "idle", o)
	_cut = {"o": h.one, "kind": k, "arm": A, "m": H[1] if full else H[0], "bal": H[3], "big": true, "full": full, "foe": foe, "thing": null, "tool": in_hand(), "met": []}
	RuneCombat.heavy(_cut)

# ---------------------------------------------------------------- the blow out of a leap

## How long until his feet are down.
static func _till_ground() -> float:
	var h: Hero = Main.it.hero
	if h.ground: return 0.0
	var g: float = Hero.MOVE.g
	var t := 0.25
	for i in 2:
		var x: float = h.p.x + h.v.x * t
		var z: float = h.p.z + h.v.z * t
		var under := maxf(h.floor_at(x, z), Sea.over(x, z, -1e9) - 1.18)
		t = (h.v.y + sqrt(maxf(0.0, h.v.y * h.v.y + 2.0 * g * maxf(0.0, h.p.y - under)))) / g
	return t

## Struck in the air, the blow is drawn up over him, waits while he falls and comes down with him (Robin, 2026-12-28): the axe and the club slam, the sword and the spear are
## driven in point first. Too near the ground for that, it comes as a common one as soon as he stands. False: with this in his hand there is no such blow.
static func _from_above(k: String) -> bool:
	var h: Hero = Main.it.hero
	var n: String = {"sword": "leapStab", "long": "leapStab", "spear": "leapSpear", "axe": "leapSlam", "club": "leapSlam", "pick": "leapSlam", "great": "leapGreat"}.get(k, "")
	if n == "": return false
	var left := _till_ground()
	if left < LEAP.least:
		_want = FEEL.keep
		return true
	_want = 0.0
	var A := arm(in_hand())
	if not tire(A.cost * (2.0 if Feats.won("above") else LEAP.cost)): return true
	var m: float = LEAP.m_slow if A.get("beat", 1) > 1 else LEAP.m
	var slam := n == "leapSlam" or n == "leapGreat"
	if slam: A = A.merged({"reach": A.reach + 0.30, "arc": 1.5}, true)
	var s: Dictionary = STROKE[n]
	var foe := target(A.reach + LEAP.most)
	_face(_way_to(foe.p.x, foe.p.z) if foe else null)
	if foe: _step_in(foe, A.reach, left, LEAP.most, 0.50)
	_spoke = false
	hammer = 0
	Snd.say("heavy", 0.7, 1.1)
	var o := {"face": true, "blow": true, "slow": 0.3, "k": 44.0, "kind": k, "end": true, "foe": foe, "arm": A, "leap": n, "slam": slam,
		"done": func() -> void:
			_face(null)
			chain = 0
			chain_t = 0.0}
	o.merge(s)
	h.act(n, o)
	_cut = {"o": h.one, "kind": k, "arm": A, "m": m, "big": true, "full": true, "foe": foe, "thing": null, "tool": in_hand(), "met": []}
	return true

## The blow keeps time with the fall: up to its height at once, still there, and down in the last tenth of a second.
static func _falling(h: Hero, o: Dictionary, dt: float) -> void:
	if o.has("comes"): return
	var left := _till_ground()
	var need: float = o.dur * o.hit - o.t
	if h.swim or h.down:
		h.one = {}
		_cut = {}
	elif left > need and o.t + dt > o.dur * o.ready: o.t = maxf(o.t, o.dur * o.ready) - dt      # the hero adds it again
	elif left < need: o.t += dt * (need / maxf(0.02, left) - 1.0)
	if left <= o.dur * (o.hit - o.ready): o.comes = true

## An axe or a club that comes down with all his weight shakes what it lands on.
static func _slams(h: Hero, big: bool) -> void:
	var at := h.p + Vector3(sin(h.yaw), 0.0, cos(h.yaw)) * 1.15
	at.y = maxf(Land.height(at.x, at.z), h.p.y) + 0.06
	var on := Bits.under(at)
	Snd.at(_either("leap_slam", "thud"), at, 1.4, 0.8 if big else 0.95)
	Bits.cloud(at, Vector3.ZERO, 2.0 if big else 1.4)
	if on == "":
		Bits.burst("clod", at, 14 if big else 9, 0.8, 1.2)
		Bits.burst("stone", at, 6, 0.6)
	elif on == "water": Bits.splash(at.x, at.z, 0.8)
	for q: Foe in Beasts.list:      # who stands by it and was not struck is put off his feet a moment
		if q.alive and not q.team and not q in _cut.met and q.K.has("atk") and not q.K.has("boss") and q.p.distance_to(at) < (2.6 if big else 1.9): q.stagger(0.45)

## The new sound where the Sound Director has made it, else the old one.
static func _either(n: String, old: String) -> String:
	return n if Snd.it and Snd.it._entry("sounds", n) else old

## Whether a blow as wide and as long as this one reaches him.
static func _within(q: Foe, c: Dictionary) -> bool:
	var h: Hero = Main.it.hero
	var A: Dictionary = c.arm
	var d := Vector2(q.p.x - h.p.x, q.p.z - h.p.z).length() - float(q.K.r)
	var a := absf(angle_difference(h.yaw, _way_to(q.p.x, q.p.z)))
	return d <= A.reach + (0.35 if c.big else 0.1) and a <= (1.7 if d < 0.4 else A.get("arc", 1.05)) and absf(q.p.y - h.p.y) < 1.8 and not Houses.between(h.p.x, h.p.z, q.p.x, q.p.z, maxf(h.p.y, q.p.y))      # not through a wall or a shut door

## The blade as it is now, from the hand to its point.
static func _blade() -> Array:
	var h: Hero = Main.it.hero
	var g: Node3D = h.fig.grip.get("R")
	if g == null: return [h.p + Vector3(0, 1.2, 0), h.p + Vector3(sin(h.yaw), 1.2, cos(h.yaw))]
	var far := 0.12
	for m in g.get_children():
		if m is MeshInstance3D and m.mesh: far = maxf(far, m.mesh.get_aabb().end.y)
	return [g.global_transform * Vector3(0, far * 0.2, 0), g.global_transform * Vector3(0, far, 0)]

static var _ready := false         ## the wind-up has just become full: the blade catches the light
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
	if o.t < T - 0.03 or o.has("leap") and not o.has("comes"): return
	var over: bool = o.t > T + 0.07 or not is_same(Main.it.hero.one, o)
	var main: Variant = _cut.get("main", _cut.foe)      # he whom it is meant for is struck fully; if he is gone, the first it meets
	if main != null and (not is_instance_valid(main) or not main in _cut.met and (not main.alive or not _within(main, _cut))): main = null
	_cut.main = main
	for q: Foe in Beasts.list.duplicate():
		if q in _cut.met or not q.alive or q.team or q.wait > 0.0 or q.d > 5.0 or not _within(q, _cut): continue
		if q.K.has("tame"):      # the farm's beasts are never hurt: they shy from the blade and run
			if q.st != "flee": q.flee(Main.it.hero.p)
			continue
		var near := Geometry3D.get_closest_points_between_segments(b[0], b[1], q.p + Vector3(0, 0.2, 0), q.p + Vector3(0, q.K.tall, 0))
		var there: bool = near[0].distance_to(near[1]) < q.K.r + 0.20
		if q is Troll: there = q.finds(b[0], b[1]) < 0.06
		if there or over or q == _cut.foe and o.t >= T:
			if _cut.main == null: _cut.main = q
			_bite(q, near[0], 1.0 if q == _cut.main else _left_for(_cut.met.size() + (0 if _cut.main in _cut.met else 1)))
			if _cut.is_empty(): return
	if _cut.is_empty(): return
	if o.t >= T and _cut.met.is_empty() and _cut.thing and not _cut.has("bit"):
		_cut.bit = true
		_strike_thing(_cut.thing, _cut.tool)
	if o.t >= T and o.get("slam", false):
		o.slam = false
		_slams(Main.it.hero, o.kind == "great")
	if over and _cut.met.is_empty() and _cut.thing == null: Ch2.struck(Main.it.hero.p, Main.it.hero.yaw)
	if over: _cut = {}

## How much of the blow there is for the n-th it meets; the troll and what is as large as he feels every blow. 0: it does not come so far, or a shield has stopped it.
static func _left_for(n: int) -> float:
	if _cut.has("stopped"): return 0.0
	var L: Array = (SWEEP_BIG if _cut.big else SWEEP).get(_cut.kind, [])
	return L[n - 1] if n <= L.size() else 0.0

## The blade finds one. at: where on the blade; part: how much of the blow is his.
static func _bite(q: Foe, at: Vector3, part := 1.0) -> void:
	var h: Hero = Main.it.hero
	if part <= 0.0: return
	var A: Dictionary = _cut.arm
	var again: bool = not _cut.met.is_empty()
	var big: bool = _cut.big
	_cut.met.append(q)
	var u := Vector3(q.p.x - h.p.x, 0.0, q.p.z - h.p.z).normalized()
	if _cut.kind != "spear" and _cut.kind != "fist": at += _along * 0.20      # where the blade will be when the breath is held
	at = Vector3(q.p.x, clampf(at.y, q.p.y + q.K.tall * 0.35, q.p.y + q.K.tall * 0.86), q.p.z) - u * q.K.r * 0.75
	if q is Troll:      # what is within the blade's reach of him: a leg, a hand, his head when he is down
		var e := _blade()
		q.finds(e[0], e[1])
		at = q._struck_at
	stat.hits += 1
	if _cut.tool == "cudgel" and Data.items().CUTS.has(q.k) and not q.K.has("boss") and q.hp < q.K.hp * 0.4:
		q.lay(h.p)   # the cudgel lays a tired beast out, and does not kill it
		Snd.say("club", 1.2)
		_land("last", at, true, again)
		return
	var opened := q.open > 0.0
	var dmg: float = A.d * item(_cut.tool).get("pw", 1.0) * _cut.m * (A.get("open", 1.5) if opened else 1.0) * randf_range(0.9, 1.1)
	# one who stands open takes the finishing blow: it ends him, or takes a third of what is left
	var finish: bool = opened and big and q.K.has("man")
	if part < 1.0:
		_graze(q, at, u, dmg * part, part)
		return
	if finish: dmg = maxf(dmg, q.hp + 1.0 if q.hp <= 40.0 and not q.K.has("boss") else q.hp * (0.15 if q.K.has("boss") else 0.33))
	var was := q.hp
	var behind: bool = A.has("back") and (q.calm() or absf(angle_difference(q.yaw, atan2(-u.x, -u.z))) > 1.9)      # from behind, or before he has noticed
	if behind: dmg *= A.back
	var o := {"sly": true, "him": true, "tell": "big" if big else "blow", "with": _cut.kind, "above": h.one.has("leap")}
	if opened or behind: o.deep = true
	for m: String in ["hook", "crush"]: if A.has(m): o[m] = A[m]
	if _cut.kind != "spear" and _cut.kind != "fist": o.along = _along
	RuneCombat.breaks(q, _cut, u)
	if A.has("slight"): o.slight = A.slight
	if not _cut.has("full"): o.beat = A.get("beat", 1)
	var r := q.hurt(dmg, h.p, A.k * (A.get("light", 0.85) if not big else 1.9 if _cut.get("full", true) else 1.7), o)
	var dealt := maxf(0.0, was - maxf(0.0, q.hp))
	stat.dealt += dealt
	if r == "held":      # the shield stops it dead: his weapon is thrown back, and the row of blows is broken
		Edge.strike(at - u * 0.25, 0.0)
		Bits.burst("spark", at - u * 0.3, 5, 0.0, 0.8, -u * 1.5)
		hold(FEEL.stop.held)
		if h.one.has("blow") and h.one.get("track"): h.one.bite = true
		_cut.stopped = true
		chain = 0
		chain_t = 0.0
		_told_of_shields()
		return
	if opened: win_back(dealt)
	if h.one.has("leap"): RuneCombat.leapt(q, _cut)
	if hammer > 1 and not big: hammer = maxi(1, hammer)
	var fell := r == "dead"
	if not fell and q.bal_up((26.0 if big else 11.0) * A.get("bal", 1.0) * _cut.get("bal", 1.0)): slow("break")
	_land("kill" if fell else "heavy" if _cut.has("full") and _cut.full else "last" if big or opened else "light", at, big or opened, again)
	if fell or finish: _felled(q, finish)

## What is left of the blade's way takes another with it: a graze, that holds nobody's breath. A shield stops it there.
static func _graze(q: Foe, at: Vector3, u: Vector3, dmg: float, part: float) -> void:
	var was := q.hp
	var A: Dictionary = _cut.arm
	var r := q.hurt(dmg, Main.it.hero.p, A.k * 0.85 * lerpf(0.5, 1.0, part), {"sly": true, "him": true, "along": _along, "tell": "part", "with": _cut.kind, "above": Main.it.hero.one.has("leap")})
	stat.dealt += maxf(0.0, was - maxf(0.0, q.hp))
	if r == "held":
		_cut.stopped = true
		Edge.strike(at - u * 0.25, 0.0)
		return
	if r != "dead": q.bal_up(11.0 * part * A.get("bal", 1.0))
	Edge.strike(at, 0.0)
	Edge.gash(at, _along, 0.0)
	Snd.at("hit", at, 0.4 + 0.4 * part, randf_range(1.0, 1.12))
	if r == "dead": _felled(q, false)

## Said once: what a raised shield is, and what to do about it.
static func _told_of_shields() -> void:
	if Play.S.seen.has("shields"): return
	Play.S.seen.shields = 1
	UI.note("His shield holds. Right button and then left beats it aside")

## What bites with a sound of its own.
const HITS := {"daneAxe": "hit_great", "maul": "hit_maul", "morningStar": "hit_spikes", "ironMace": "arms.mace", "beardedAxe": "arms.axe", "copperAxe": "arms.axe", "shortSeax": "arms.knife", "seax": "arms.knife", "tuskDagger": "arms.knife"}

## What is seen, heard and felt of a blow that bites.
static func _land(how: String, at: Vector3, big: bool, again: bool) -> void:
	Edge.strike(at, 1.0 if big else 0.35 if _cut.arm.get("beat", 1) > 1 else 0.0)
	if _cut.kind != "spear" and _cut.kind != "fist": Edge.gash(at, _along, 1.0 if big else 0.0)
	var own := _either(HITS.get(_cut.get("tool"), ""), "")
	Snd.say(own if own else "big" if big else "hit", 1.0, randf_range(0.95, 1.06))
	if big: Snd.say("thud", 0.5, 0.75)
	hold(FEEL.stop[how] * (FEEL.stop.again if again else 1.0) * (_cut.arm.get("stop", 1.0) if how == "light" or how == "last" else 1.0))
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
	var h: Hero = Main.it.hero
	var q: Variant = Gather.strike(thing, tool, h)
	# an axe or a pick bites and is pulled loose, not swung through the wood; a spear and a fist have no swing to stop
	if q and h.one.has("blow") and h.one.get("track"): h.one.bite = true

static func win_back(dealt: float) -> void:
	if back <= 0.0 or dealt <= 0.0: return
	var q := minf(back, dealt * FEEL.back)
	back -= q
	heal_to(minf(Play.max_hp(), hp() + q))

## With the guard up the blow becomes a push: the shield, or with no shield a kick (Robin, 2026-12-28; a torch in the hand is still what he drives at them). It breaks a guard; one with no guard up it only jars.
static func bash() -> void:
	var h: Hero = Main.it.hero
	if not _can(): return
	if h.dash or not _free(h.one, true) or _bash_cd > 0.0:
		_want_bash = FEEL.keep
		return
	_want_bash = 0.0
	_lets_be(h.one)
	if not tire(COST.bash * (item(Play.S.gear.get("shield")).get("breath", 1.0) if shielded() else 1.0)): return
	var foe := target(BASH.reach + 0.5)
	var foot := not torch_lit() and not shielded()
	var s: Dictionary = STROKE.brand if torch_lit() else STROKE.bash if shielded() else STROKE.kick if foe == null or foe.K.tall > 1.25 else STROKE.kick_low
	_face(_way_to(foe.p.x, foe.p.z) if foe else null)
	if foe: _step_in(foe, BASH.reach, s.dur * s.hit, FEEL.step.bash, 0.50 if torch_lit() else 0.48 if shielded() else 0.50)
	_bash_cd = BASH.cd
	hammer = 0
	Snd.say("dash", 0.8, 0.95 if foot else 0.8)
	var o := h.act("bash" if s.has("track") else "idle", {"track": s.get("track"), "foe": foe, "dur": s.dur, "hit": s.hit, "body": 0.8 if h.in_hand.get("L") == "torch" else 1.0, "face": true, "bash": true, "slow": 0.35, "k": 50.0, "on": _bash_lands, "done": func() -> void: _face(null)})
	if foot:
		o.kick = true
		o.slow = 0.2
	_spring(h, s.dur * s.hit)

## Both his feet leave the ground at once and come down with the push, the front one first; one after the other, the back leg would be left far behind.
static func _spring(h: Hero, t: float) -> void:
	for o: Body.Foot in [h.body.foot_l, h.body.foot_r]:
		if o.away: continue
		o.t = 0.0
		o.fx = o.x
		o.fz = o.z
		o.fy = o.yaw
		o.dur = t if o.side > 0.0 else t * 1.35
		o.lift = 0.05

static func _bash_lands() -> void:
	var h: Hero = Main.it.hero
	var foot: bool = h.one.has("kick")
	var bare: float = BASH.kick if foot else 1.0 if shielded() else 0.7
	var fire := torch_lit()
	var any := false
	for q: Foe in Beasts.list.duplicate():
		if not q.alive or q.team or q.wait > 0.0 or q.K.has("tame") or q.d > 4.0: continue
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
			Snd.at("shield_break", at, 1.1)
			Bits.burst("chip", at, 14, 0.3, 1.2, u * 1.0)
			Edge.clash(at, 0.7)
		else:
			q.hurt(BASH.kick_d if foot else arm(in_hand()).d * item(in_hand()).get("pw", 1.0) * BASH.d, h.p, 0.5, {"him": true})
			# caught as he draws back, he loses the blow
			if q.alive and q.st == "wind" and not boss and not q.a.has("heavy"): q.stagger(0.45)
			Edge.strike(at, 0.0)
		q.push += u * BASH.throw * bare * (0.25 if boss else 1.0 if q.K.has("man") else 0.8)
		if q.alive and q.bal_up(24.0 * bare): slow("break")
		if fire and q.alive: q.burn(3.0)
		for w: Foe in Beasts.list:   # one he is thrown into staggers with him
			if w != q and w.alive and not w.team and w.K.has("man") and not w.K.has("boss") and w.p.distance_to(q.p + u * 0.8) < 0.9: w.stagger(0.45)
	RuneCombat.bashed()
	if any:
		if not foot: Snd.say("block", 0.9, 0.7)
		Snd.say("thud", 1.0 if foot else 0.7, 1.05 if foot else 0.9)
		hold(FEEL.stop.bash)
		nudge("bash")
	else:
		var way: Variant = WaysIn.before(h, h.yaw)      # his shoulder or his foot against a barred door
		if way: WaysIn.beat(way, 0.6, h.p)

# ---------------------------------------------------------------- struck

## Struck by b with a blow A: thrown back in the instant the guard goes up, dulled behind it, gone by in the dash. "miss", "parry", "block" or "hit".
static func struck(d: float, b: Foe, A := {}) -> String:
	Wild.startle()
	var h: Hero = Main.it.hero
	if h.dash:
		slipped(b)
		return "miss"
	if h.down or h.fixed and not h.fixed.has("rope"): return "miss"
	var u := Vector3(h.p.x - b.p.x, 0.0, h.p.z - b.p.z)
	u = u.normalized() if u.length() > 0.01 else Vector3(sin(b.yaw), 0, cos(b.yaw))
	var off := absf(angle_difference(h.yaw, atan2(-u.x, -u.z)))
	var up: bool = not A.has("crush") and rmb and not shoots() and (h.one.is_empty() or h.one.has("bash")) and not h.heavy and off < 1.35
	var boss: bool = b.K.has("boss")
	Play.hurt()
	if up and raised < (FEEL.parry_boss if boss else FEEL.parry):
		_parried(b, u)
		return "parry"
	d *= 1.0 - Garb.worn()
	var heavy: bool = A.has("heavy")
	var glance: bool = not up and Garb.helm_on() and randf() < Garb.TURNS
	if up: d = _blocked(d, u, heavy)
	elif glance: d = _glanced(d, u)
	elif d < item(Play.S.gear.get("tunic")).get("firm", 0.0) and not heavy and not A.has("ring") and not A.has("charge"): _shrugged(b, u)
	else: _hit(d, b, u, A)
	stat.taken += d
	back = minf(back + d * 0.5, 40.0)
	_back_t = FEEL.back_t
	heal_to(hp() - d)
	UiNumbers.taken(d, up)
	Fight.ask(UI, "dirty")
	if hp() <= 0.0:
		heal_to(0.0)
		_die()
	return "block" if up else "hit"

static func _parried(b: Foe, u: Vector3) -> void:
	var h: Hero = Main.it.hero
	stat.parry += 1
	Snd.say("parry")
	hold(FEEL.stop.parry)
	slow("parry")
	nudge("parry")
	h.shove = u * 1.2
	give = {"K": Strokes.PARRY, "t": 0.0, "dur": 0.42}
	b.open = 1.9
	b.bal_up(45.0)
	b.open = maxf(b.open, 1.9)
	b.push -= u * 2.2
	chain = 0
	hammer = 0
	opened = b
	_opened_t = FLOW.t
	row = row + 1 if _row_t > 0.0 else 1
	_row_t = FLOW.keeps
	if row > 1: Play.S.st = minf(Play.max_st(), Play.S.st + FLOW.breath)
	raised = 9.0 if b.K.has("boss") else raised
	_blow_on_body(u, 0.35)
	var at: Vector3 = h.p - u * 0.62 + Vector3(0, 1.15, 0)
	Edge.clash(at)
	Edge.strike(at, 1.0)
	Bits.burst("spark", at, 20, 0.0, 1.2, -u * 1.2)
	Foes.falter(Foes.WAYS.shock, Foes.WAYS.shock_t, b)
	Feats.parried(b)
	RuneCombat.parried(b)
	Fight.ask(UI, "flash", ["parry"])

static func _blocked(d: float, u: Vector3, heavy: bool) -> float:
	var h: Hero = Main.it.hero
	var sh := shielded()
	var S := item(Play.S.gear.get("shield")) if sh else {}
	d *= (S.get("guard", THROUGH.shield) if sh else THROUGH.bare) * (1.6 if heavy else 1.0)
	tire((COST.block * S.get("breath", 1.0) if sh else COST.block_bare) * (1.8 if heavy else 1.0))
	Snd.say("block", 1.1 if heavy else 1.0, 0.85 if heavy else 1.0)
	hold(FEEL.stop.block)
	var hard := heavy or d > 9.0
	h.shove = u * (3.5 if hard else 1.5)
	give = {"K": Strokes.BLOCK, "t": 0.0, "dur": 0.40 if hard else 0.26}
	_blow_on_body(u, 0.9 if hard else 0.5)
	Bits.burst("chip" if sh else "spark", h.p - u * 0.5 + Vector3(0, 1.15, 0), 7 if hard else 4)
	Edge.strike(h.p - u * 0.5 + Vector3(-u.z * 0.3, 1.5, u.x * 0.3), 0.7 if hard else 0.0)      # at the shield's upper rim, to the left of his head: seen from behind him, lower down it lay hidden by the shield, and a blow caught showed nothing at all
	stat.block += 1
	return d

## A blow in ten slides off his helm: it rings, and little of it is felt.
static func _glanced(d: float, u: Vector3) -> float:
	var h: Hero = Main.it.hero
	Snd.say(_either("arms.helm", "shield_stop"))
	Snd.say("parry", 0.5, 0.8)
	h.shove = u * 1.2
	_blow_on_body(u, 0.6)
	var at: Vector3 = h.p - u * 0.14 + Vector3(0, 1.72, 0)
	Edge.clash(at)
	Bits.burst("spark", at, 10, 0.0, 0.9, -u)
	return d * Garb.GLANCE

## Troll hide: a light blow does not stop him in what he is doing.
static func _shrugged(b: Foe, u: Vector3) -> void:
	var h: Hero = Main.it.hero
	Snd.say("thud", 0.9, 1.1)
	h.shove = u * 0.8
	_blow_on_body(u, 0.5)
	Edge.strike(h.p + Vector3(0, 1.25 if b == null or b.K.has("man") else clampf(b.K.tall * 0.85, 0.6, 1.3), 0) - u * 0.08, 0.0)
	h.fig.flash(0.16)

static func _hit(d: float, b: Foe, u: Vector3, A: Dictionary) -> void:
	var h: Hero = Main.it.hero
	var charge: bool = A.has("charge")
	var hard: bool = d > 14.0 or A.has("heavy") or A.has("ring") or charge
	Snd.say("hurt")
	Snd.say("big", 0.8 if hard else 0.6, 0.85 if hard else 1.0)
	hold(FEEL.stop.hurt_hard if hard else FEEL.stop.hurt, FEEL.lead_hurt)
	nudge("hurt_hard" if hard else "hurt")
	set_down()
	if not h.one.has("root"): h.one = {}
	_cut = {}
	_next_cut = []      # at the table too: struck between two cuts he went on by himself
	if (charge or A.get("go", 0.0) > 8.0 and b.K.has("boss") or A.has("ring")) and h.ground:   # it takes him off his feet
		var w := u
		if charge:   # to the side of its way that he stands on: thrown straight ahead he rode in the middle of the beast that came on after him
			var l := cos(b.yaw) * (h.p.x - b.p.x) - sin(b.yaw) * (h.p.z - b.p.z)
			w = (u * 0.5 + Vector3(cos(b.yaw), 0, -sin(b.yaw)) * (1.0 if l >= 0.0 else -1.0)).normalized()
		h.shove = w * 8.5
		h.v = Vector3(w.x * 6.2, 3.1, w.z * 6.2)
		h.ground = false
		h.still = false
		h.air = 0.0
	else: h.shove = u * (6.0 if hard else 2.6)
	_blow_on_body(u, 2.0 if hard else 1.6)
	# where it bites him: a beast at its own height, a man at the breast
	var at := h.p + Vector3(0, 1.25 if b == null or b.K.has("man") else clampf(b.K.tall * 0.85, 0.6, 1.3), 0) - u * 0.08
	Edge.strike(at, 1.0 if hard else 0.0)
	if not charge: Edge.gash(at, Vector3(u.z, -0.9, -u.x), 1.0 if hard else 0.0)
	h.fig.flash(0.24)
	Bits.burst("blood", h.p + Vector3(0, 1.2, 0) - u * 0.15, 8 if hard else 5, 0.0, 0.9, u * 1.8)
	if hard: h.act("hit", {"from": 0.05, "to": 0.75, "dur": 0.42, "hit": 2.0, "k": 34.0, "slow": 0.4, "hurt": true})
	else: h.act("idle", {"track": Strokes.TRACK.flinch, "side": 1.0 if sin(atan2(-u.x, -u.z) - h.yaw) > 0.3 else -1.0, "dur": 0.30, "hit": 2.0, "slow": 0.55, "hurt": true})
	draw = 0.0
	wind = 0.0
	_redden(u, clampf(0.4 + d / 40.0, 0.4, 1.0))

## The blow goes through his body, if his body can feel it (Keith's Body).
static func _blow_on_body(u: Vector3, k: float) -> void:
	var h: Hero = Main.it.hero
	h.body.knock(u.x, u.z, k)

static func _die() -> void:
	var h: Hero = Main.it.hero
	let_go()
	set_down()
	slow("last")
	Play.die()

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

## A dash that began in the last instant before the blow: the world slows, his breath comes back, and whoever struck stands open.
static func slipped(b: Foe) -> void:
	var h: Hero = Main.it.hero
	if h.dash.is_empty() or h.dash.t > FEEL.slip or _slipped > 0.0: return
	_slipped = 0.5
	stat.slip += 1
	slow("slip")
	nudge("parry")
	Snd.say("dash", 0.7, 1.5)
	b.open = maxf(b.open, 1.2)
	b.bal_up(30.0)
	Play.S.st = minf(Play.max_st(), Play.S.st + COST.dash)
	# what tells it: dust stands where his feet were, and whoever struck goes on after his own blow and has no other ready
	var was: Vector3 = h.p - Vector3(h.dash.x, 0.0, h.dash.z) * Hero.MOVE.dash * h.dash.t * float(h.dash.get("k", 1.0))
	var u := Vector3(was.x - b.p.x, 0.0, was.z - b.p.z).normalized()
	Bits.cloud(was, -u, 0.9)
	b.overreach(u)

static func dash() -> void:
	var h: Hero = Main.it.hero
	_drop()
	if h.dash:
		_want_dash = 0.18
		return
	if not _can() or not h.ground or h.one.has("root"): return
	wind = 0.0
	_want = 0.0
	_want_bash = 0.0
	_want_dash = 0.0
	if not tire(COST.dash): return
	_lets_be(h.one)
	Main.it.hero.step = null
	h.want_dash = true
	Snd.say("dash")

## Something has died, by his hand or not.
static func killed(b: Foe) -> void:
	Play.hurt()
	if b.by_him: Crafts.felled()
	if b.by_him: Fight.ask(Play, "did", ["killed:" + ("oldman" if b.k == "bear" else b.k)])
	stat.killed += 1
	if b.by_him: RuneCombat.fell(b)
	if b.by_him: Feats.fell(b)

# ---------------------------------------------------------------- the bow: let go, the arrow flies and drops, and stays where it strikes

static func _thing(n: String) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = Data.mesh(n)
	m.material_override = Main.it.things.mats.held
	m.extra_cull_margin = 2.0
	return m

static func _loose() -> void:
	var h: Hero = Main.it.hero
	var s: Dictionary = Play.S
	if hand_kind() == "cross":
		_loose_bolt()
		return
	if draw < 0.08 or not armed():
		if s.gear.get("quiver") == null: UI.note("No quiver to draw from")
		elif Play.nocked() == "": UI.note("No arrows left")
		return
	var k := draw
	var f := Vector3(sin(h.yaw), 0, cos(h.yaw))
	var p: Vector3 = h.p + f * 0.75 + Vector3(-f.z, 0, f.x) * 0.10 + Vector3(0, 1.45, 0)
	var it_ := _one_arrow()
	var a: Dictionary = item(it_).get("arrow", {})
	var v := Flight.strayed(Flight.toward(p, Flight.mark(h), BOW.speed * (0.55 + 0.45 * k), BOW.drop, BOW.sure * (0.4 + 0.6 * k)), k)
	_send({"p": p, "v": v, "g": BOW.drop, "from": Vector3(h.p.x, p.y, h.p.z), "d": BOW.d * (0.22 + 0.78 * k * k) * item(in_hand()).get("pw", 1.0) * a.get("m", 1.0), "full": k > 0.96, "it": it_, "pierce": a.get("pierce", 0.0)})
	draw = 0.0
	Fight.ask(UI, "dirty")
	Snd.say("shoot", 0.55 + 0.4 * k)
	Main.it.hero.act("bow_shoot", {"from": 0.18, "to": 0.52, "dur": 0.32, "hit": 2.0, "face": true, "k": 40.0, "slow": 0.6})

## One out of the quiver, of the kind he draws now.
static func _one_arrow() -> String:
	var k := Play.nocked()
	stat.shots += 1
	Play._sheaf_add(k, -1)
	return k

static func _loose_bolt() -> void:
	var h: Hero = Main.it.hero
	if cocked < 1.0 or not armed():
		if cocked >= 1.0: UI.note("No bolts left")
		return
	var f := Vector3(sin(h.yaw), 0, cos(h.yaw))
	var p: Vector3 = h.p + f * 0.80 + Vector3(-f.z, 0, f.x) * 0.12 + Vector3(0, 1.46, 0)
	var it_ := _one_arrow()
	var a: Dictionary = item(it_).get("arrow", {})
	_send({"p": p, "v": Flight.strayed(Flight.toward(p, Flight.mark(h), CROSS.speed, CROSS.drop, CROSS.sure)), "g": CROSS.drop, "from": Vector3(h.p.x, p.y, h.p.z), "d": CROSS.d * a.get("m", 1.0), "full": true, "hard": 1.6, "pierce": maxf(0.5, a.get("pierce", 0.0)),
		"it": it_, "as": "bolt"})
	cocked = 0.0
	Fight.ask(UI, "dirty")
	Snd.say(_either("cross_loose", "shoot"), 1.0)
	h.act("looseCross" if STROKE.looseCross.track else "idle", STROKE.looseCross.merged({"face": true, "k": 40.0, "slow": 0.6}))

static var _loading := false

## After the shot he draws the string back again by himself, as soon as he stands still: its nose is on the ground meanwhile. If he goes, he lets it be and begins anew.
static func _loads(h: Hero, k: String) -> void:
	var I: Hands = Main.it.hands
	var goes: bool = I.k.w or I.k.a or I.k.s or I.k.d
	if goes and h.one.has("loads"): h.one = {}
	if _loading and not h.one.has("loads"):
		_loading = false
		if cocked < 1.0: Snd.cut("cross_load", 0.1)      # broken off
	if k != "cross" or goes or cocked >= 1.0 or not h.one.is_empty() or not h.dash.is_empty() or not _can() or not armed(): return
	Snd.say(_either("cross_load", "bowdraw"), 0.8)
	_loading = true
	var s: Dictionary = STROKE.loadCross
	h.act("loadCross" if s.track else "idle", s.merged({"slow": 0.0, "k": 14.0, "loads": true, "on": func() -> void:
		cocked = 1.0
		UI.flash("full")}))

# ---------------------------------------------------------------- what is thrown

## The spear or the axe leaves his hand toward the middle of the picture, or to the one who stands nearest it.
static func throw_it() -> void:
	var h: Hero = Main.it.hero
	var k := hand_kind()
	if not _can() or not THROW.has(k): return
	if h.dash or not _free(h.one):
		_want_throw = FEEL.keep
		return
	_want_throw = 0.0
	var T: Dictionary = _throws(k)
	if not tire(T.cost): return
	wind = 0.0
	var what: String = in_hand()
	var to := _throw_mark(T)
	_face(_way_to(to.x, to.z))
	var s: Dictionary = STROKE[T.stroke]
	_spoke = true
	h.act(T.stroke, s.merged({"face": true, "slow": 0.45, "k": 42.0, "throws": true,
		"on": func() -> void: _let_fly(what, T),
		"done": func() -> void: _face(null)}))

## A javelin is thrown as a spear is, though it hangs with the axes (ITEM.throw).
static func _throws(k: String) -> Dictionary: return THROW[k].merged(item(in_hand()).get("throw", {}), true)

## Where a throw goes: the beast or the man under the mark, or a little beside it; else the ground there.
static func _throw_mark(T: Dictionary) -> Vector3:
	var h: Hero = Main.it.hero
	var c: Camera3D = Main.it.cam
	var o := c.global_position
	var d := -c.global_basis.z
	var best: Foe = null
	var m := 1.0
	for q: Foe in Beasts.list:
		if not q.alive or q.team or q.wait > 0.0 or q.K.has("tame") or q.d > T.sure * 1.1: continue
		var wide := 0.11 if rmb else lerpf(0.32, 0.11, smoothstep(5.0, 12.0, q.d))      # thrown without aiming, it finds whoever stands before him
		var e: Vector3 = q.p + Vector3(0, q.K.tall * 0.66, 0) - o
		if e.dot(d) < 0.5: continue
		var a: float = e.angle_to(d) - q.K.r / maxf(1.0, e.length())
		if a / wide < m:
			m = a / wide
			best = q
	if best == null: return Flight.mark(h)
	var t: float = best.d / T.speed
	return best.p + Vector3(0, best.K.tall * 0.66, 0) + Vector3(sin(best.yaw), 0, cos(best.yaw)) * best.v * t * 0.8

static func _let_fly(what: String, T: Dictionary) -> void:
	var h: Hero = Main.it.hero
	var s: Dictionary = Play.S
	if in_hand() != what: return
	var slot: Variant = s.slots[s.hand]
	slot.n -= 1
	if slot.n < 1: s.slots[s.hand] = null
	var f := Vector3(sin(h.yaw), 0, cos(h.yaw))
	var g: Node3D = h.fig.grip.get("R")
	var p: Vector3 = g.global_position if g else h.p + Vector3(0, 1.6, 0)
	p = Vector3(p.x, maxf(p.y, h.p.y + 1.35), p.z) + f * 0.35
	var A := arm(what)
	var v := Flight.toward(p, _throw_mark(T), T.speed, T.drop, T.sure)
	v *= 1.0 - 0.36 * smoothstep(0.15, 0.85, asin(clampf(v.y / T.speed, -1.0, 1.0)))      # up into the sky no arm throws as hard
	var o := {"p": p, "v": Flight.strayed(v), "g": T.drop, "from": Vector3(h.p.x, p.y, h.p.z), "d": A.d * item(what).get("pw", 1.0) * T.m, "hard": 1.5, "it": what, "own": true, "spin": T.get("spin", 0.0)}
	_send(o)
	Stray.thrown(o)
	Snd.say(_either("throw_axe" if T.get("spin", 0.0) > 0.0 else "throw_spear", "swish"), 1.3, 0.9)
	Play.wear()
	Fight.ask(UI, "dirty")

## How an axe stands in the air as it turns over: its edge leads as it comes to what it strikes.
static func _tumbling(at: Vector3, along: Vector3, a: float) -> Transform3D:
	var u := along.normalized()
	var side := u.cross(Vector3.UP)
	side = side.normalized() if side.length() > 0.01 else Vector3.RIGHT
	var up := side.cross(u)
	var y := up * cos(a) + u * sin(a)
	var x := u * cos(a) - up * sin(a)
	return Transform3D(Basis(x, y, x.cross(y)), at)

static func _send(o: Dictionary) -> void:
	o.m = _thing(item(o.get("as", o.it)).get("model", o.it))
	o.t = 0.0
	o.start = o.p
	it.add_child(o.m)
	if not o.has("own"): o.m.scale = Vector3.ONE * SEEN
	o.m.global_transform = _pose_of(o)
	_arrows.append(o)
	_streak(o)

const SEEN := 1.35         ## an arrow in the air is drawn so much larger than it is: at its true size nobody saw it (Robin, 2026-12-28)

static func _pose_of(o: Dictionary) -> Transform3D:
	if o.has("spent"): return Transform3D(o.B, o.p)
	if o.get("spin", 0.0) > 0.0: return _tumbling(o.p, o.v, -o.spin * o.t)
	var X := _shaft(o.p, o.v)
	return X if o.has("own") else X * Transform3D(Basis.from_scale(Vector3.ONE * SEEN), Vector3.ZERO)

## The pale streak behind it.
static func _streak(o: Dictionary) -> void:
	var s: Dictionary = {}
	for q: Dictionary in _trails: if q.k <= 0.0: s = q
	if s.is_empty():
		var m := MeshInstance3D.new()
		m.mesh = QuadMesh.new()
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.custom_aabb = AABB(Vector3.ONE * -1e4, Vector3.ONE * 2e4)
		var mat := ShaderMaterial.new()
		mat.shader = load("res://shaders/trail.gdshader")
		mat.render_priority = 8
		m.material_override = mat
		it.add_child(m)
		s = {"m": m, "mat": mat, "k": 0.0}
		_trails.append(s)
	s.by = o
	s.k = 1.0
	s.mat.set_shader_parameter("wide", 0.05 if o.has("own") else 0.034)

static func _streaks(real: float) -> void:
	for s: Dictionary in _trails:
		if s.k <= 0.0: continue
		var o: Dictionary = s.by
		if o.has("over") or o.has("spent"): s.k = maxf(0.0, s.k - real * 3.5)
		else:
			s.b = o.p
			s.a = o.p - (o.v as Vector3).normalized() * minf(o.start.distance_to(o.p), (o.v as Vector3).length() * (0.16 if o.has("own") else 0.15))
		s.m.visible = s.k > 0.0 and s.has("b") and s.a.distance_to(s.b) > 0.05
		if not s.m.visible: continue
		s.mat.set_shader_parameter("a", s.a)
		s.mat.set_shader_parameter("b", s.b)
		s.mat.set_shader_parameter("k", s.k * (0.8 if o.has("foe") else 1.0))

## An arrow's own length is y.
static func _shaft(at: Vector3, along: Vector3) -> Transform3D:
	var u := along.normalized()
	return Transform3D(Basis(Quaternion(Vector3.UP, u) if u.dot(Vector3.UP) > -0.999 else Quaternion(Vector3.RIGHT, PI)), at)

const PAST := 2.4          ## from a tower he shoots out between its posts: what stands so near him never stops his arrow
## An archer's arrow at whom he means (him, or a man of the other side): aimed at his chest, a little before him if he runs.
static func shoot(b: Foe) -> void:
	var h: Variant = b.him
	var p := b.p + Vector3(sin(b.yaw) * 0.6, 1.45, cos(b.yaw) * 0.6)
	var speed := 27.0
	var t := Vector2(h.p.x - p.x, h.p.z - p.z).length() / speed
	var goes: Vector3 = Vector3(sin(h.yaw), 0, cos(h.yaw)) * h.v if h is Foe else Vector3(h.v.x, 0, h.v.z)
	var v: Vector3 = (h.p + goes * t * 0.75 + Vector3(0, 1.15, 0) - p).normalized() * speed
	v += Vector3((randf() - 0.5) * 0.9, 6.0 * t / 2.0, (randf() - 0.5) * 0.9)
	var o := {"p": p, "v": v, "g": 6.0, "from": null, "d": b.K.dmg * b.dm, "foe": b, "it": "arrow"}
	if b.brain != null and b.brain.get("tower") == true: o.past = PAST
	_send(o)
	Snd.at("shoot", p, 0.8)

static func _fly(dt: float) -> void:
	var h: Hero = Main.it.hero
	for i in range(_arrows.size() - 1, -1, -1):
		var a: Dictionary = _arrows[i]
		a.t += dt
		if a.has("stuck"):
			if a.t < 0.7:   # it stands shivering a moment
				a.m.global_basis = Basis(a.ax, 0.13 * exp(-6.5 * a.t) * sin(a.t * 62.0)) * (a.b as Basis)
			elif a.t > 0.8 and h.p.distance_squared_to(a.p) < 6.0 and Vector2(a.p.x - h.p.x, a.p.z - h.p.z).length() < 1.25 and Play.S.gear.get("quiver") != null:
				a.m.queue_free()
				_arrows.remove_at(i)
				_give(a.it, 1)
				Snd.say("take", 0.4, 1.3)
			elif a.t > 300.0:
				a.m.queue_free()
				_arrows.remove_at(i)
			continue
		if a.has("rest"):      # it settles as it lies
			a.rest.t += dt / 0.14
			a.m.global_transform = (a.rest.from as Transform3D).interpolate_with(a.rest.to, smoothstep(0.0, 1.0, minf(1.0, a.rest.t)))
			if a.rest.t < 1.0: continue
			a.p = a.rest.to.origin
			a.stands = a.rest.to.basis
			a.erase("rest")
			if not a.has("own"):
				a.stuck = true
				a.t = 1.0
				a.over = true
				continue
		elif not _one_step(a, dt) and a.t < 9.0: continue
		if a.has("rest"): continue
		a.over = true
		if a.has("own"):      # what he threw is never lost: it lies or stands where it came to
			a.m.queue_free()
			_arrows.remove_at(i)
			Lying.stuck(a.it, a.p, a.get("stands"))
		elif not a.has("stuck"):
			if not a.has("in"): a.m.queue_free()
			_arrows.remove_at(i)

## An arrow flies on for one frame. True when it has come to something.
static func _one_step(a: Dictionary, dt: float) -> bool:
	# the whole way it flew is looked at, from his own chest on: an arrow never skips a wall
	var was: Vector3 = a.p
	var s0: Vector3 = a.from if a.from != null else was
	a.from = null
	a.v.y -= a.g * dt
	a.p += a.v * dt
	if a.has("spent"): a.B = (Basis(a.round, -a.spins * dt) * (a.B as Basis)).orthonormalized()
	var u: Vector3 = a.v.normalized()
	a.m.global_transform = _pose_of(a)
	var s := Flight.hits(s0, a.p)
	if a.has("past"):
		if a.start.distance_to(a.p) < a.past: s = {}
		else: a.erase("past")
	if a.has("foe") and not a.has("spent"):
		if not is_instance_valid(a.foe): return true
		if a.foe.team == 0 and _at_him(a, was): return true
		if a.foe.brain and _at_men(a, was): return true
	elif not a.has("spent"):
		var m: Variant = Beasts.met(was, a.p, 0.10 if a.has("own") else 0.0)
		if m and (s.is_empty() or s0.distance_to(was.lerp(a.p, m.t)) < s0.distance_to(s.at)):
			a.p = was.lerp(a.p, m.t)
			if a.has("own"):
				_thrown_in(a, m.b, u)
				return false
			_arrow_in(a, m.b, u)
			return true
	var sea := Sea.over(a.p.x, a.p.z, -1.0 if a.p.y < 1.0 else 1.0)
	if a.p.y < sea and Land.height(a.p.x, a.p.z) < sea - 0.1 and Ice.at(a.p.x, a.p.z) <= 0.0 and (s.is_empty() or s.at.y < sea):
		Bits.splash(a.p.x, a.p.z, 0.35)
		Snd.at("splash", a.p, 0.4)
		return true
	if s.is_empty(): return false
	a.p = s.at
	var stays: bool = s.what == "ground" or s.what == "wood" and not a.has("spent")
	if stays and not a.has("spent") and a.has("own"): stays = Flight.in_reach(s.at)
	if not stays:      # stone turns it away, so does a roof; and what he threw does not hang where he cannot come to it
		a.leaps = int(a.get("leaps", 0)) + 1
		if a.leaps < 9:
			_turned_away(a, s, u)
			Flight.bounce(a, s)
			return false
	if a.has("spent"):
		_lies_down(a, s.at)
		return false
	if a.has("own"):
		_comes_to_rest(a, s.what, u)
		return true
	a.stuck = true
	Kin.startled(s.at)
	a.t = 0.0
	a.over = true
	a.m.scale = Vector3.ONE
	var side := u.cross(Vector3.UP)
	a.ax = side.normalized() if side.length() > 0.01 else Vector3.RIGHT
	a.m.global_position = s.at - u * (0.12 if s.what == "wood" else 0.18)
	a.b = a.m.global_basis
	a.p = a.m.global_position
	Snd.at(_either("stick_" + s.what, "arrow"), s.at, 0.8 if s.what == "wood" else 0.4, 1.0 if s.what == "wood" else 0.8)
	Bits.burst("chip" if s.what == "wood" else "dust", s.at, 4)
	return false

## Iron on stone: a clang and sparks, the first time; wood and thatch give a knock.
static func _turned_away(a: Dictionary, s: Dictionary, u: Vector3) -> void:
	var first: bool = not a.has("spent")
	if s.what == "stone" and first:
		Snd.at("parry" if a.has("own") else "stone", s.at, 0.5 if a.has("own") else 0.6, 1.25)
		Bits.burst("spark", s.at, 9 if a.has("own") else 5, 0.0, 0.8, s.n * 1.5)
	else:
		Snd.at("stone" if s.what == "stone" else "thud", s.at, 0.5 if first else 0.25, 1.4)
		if first: Bits.burst("chip" if s.what == "wood" else "dust", s.at, 5, 0.0, 0.8, -u)

## It has fallen and stays there, flat, where he can come to it.
static func _lies_down(a: Dictionary, at: Vector3) -> void:
	var h: Hero = Main.it.hero
	var mid := (a.m.mesh as Mesh).get_aabb().get_center().y if a.m.mesh else 0.4
	at = Flight.within_reach(at, h.p if a.has("own") else at)
	var from: Transform3D = Transform3D(a.m.global_basis.orthonormalized(), a.p)
	a.rest = {"from": from, "to": Flight.lies(at, from.basis, mid), "t": 0.0}
	if not a.has("own"): a.m.scale = Vector3.ONE
	Snd.at("thud", at, 0.35, 1.5)

## It strikes, and falls down beside the one it struck: nothing he threw runs away with a wounded beast.
static func _thrown_in(a: Dictionary, b: Foe, u: Vector3) -> void:
	stat.hits += 1
	var was := b.hp
	var opened := b.open > 0.0
	var place := Kin.placed(b, a.p, u)
	var how := b.hurt(a.d * place * (1.5 if opened else 1.0) * randf_range(0.94, 1.06), a.p - u * 3.0, a.hard, {"sly": true, "him": true, "pierce": 0.4, "with": "throw"}.merged({"deep": true} if opened or place > 1.3 else {}))
	stat.dealt += maxf(0.0, was - maxf(0.0, b.hp))
	a.v = -u * 1.7 + Vector3(0, 2.3, 0)
	Flight.let_fall(a)
	if how == "held":
		_told_of_shields()
		Edge.strike(a.p, 0.0)
		return
	Snd.at("big" if how == "dead" else "hit", a.p, 1.0)
	Snd.at(_either("stick_flesh", "arrow"), a.p, 0.8)
	hold(FEEL.stop.kill if how == "dead" else FEEL.stop.last)
	Bits.wound(a.p, u, 1.4)
	if how == "dead":
		_felled(b, false)
		Fight.ask(Play, "did", ["felled:" + a.it])
	else: RuneCombat.nails(b, u)

## Where it stays: its point or its edge in the wood or the ground.
static func _comes_to_rest(a: Dictionary, what: String, u: Vector3) -> void:
	var on := Bits.under(a.p)
	var axe: bool = a.get("spin", 0.0) > 0.0
	a.stands = _tumbling(a.p, u, 0.35 if what == "wood" else 1.25).basis if axe else _shaft(a.p, u).basis
	# so far back that its head is in it and the rest out
	var long := 0.0
	var m: Mesh = a.m.mesh
	if m: long = m.get_aabb().end.y
	a.p -= (a.stands as Basis).y * maxf(0.0, long - (0.10 if axe else 0.16)) if not axe or what != "wood" else (a.stands as Basis).y * long * 0.86 + u * 0.05
	Snd.at(_either("stick_" + what, "arrow"), a.p, 1.0 if what == "wood" else 0.7, 0.8)
	Bits.burst("chip" if what == "wood" else "dust" if on == "" else on, a.p + (a.stands as Basis).y * long, 6)

static func _at_him(a: Dictionary, was: Vector3) -> bool:
	var h: Hero = Main.it.hero
	var near := Geometry3D.get_closest_points_between_segments(was, a.p, h.p + Vector3(0, 0.1, 0), h.p + Vector3(0, 1.85, 0))
	if near[0].distance_to(near[1]) > 0.42: return false
	var b: Foe = a.foe
	var w := struck(a.d, b, {})
	if w == "miss": return false
	if w != "hit": Bits.burst("chip", near[0], 5)
	return true

## An arrow of one side meets a man of the other.
static func _at_men(a: Dictionary, was: Vector3) -> bool:
	var m: Variant = Beasts.met(was, a.p, 0.0, a.foe.team)
	if m == null: return false
	var how: String = m.b.taken(a.d, a.foe, {"shot": true})
	Snd.at(_either("stick_shield" if how == "block" else "stick_flesh", "arrow"), was.lerp(a.p, m.t), 0.7)
	return true

static func _arrow_in(a: Dictionary, b: Foe, u: Vector3) -> void:
	var h: Hero = Main.it.hero
	var place := Kin.placed(b, a.p, u)
	var d: float = 99.0 if b.calm() and a.full and b.k == "deer" else a.d * place
	stat.hits += 1
	var was := b.hp
	if b.hurt(d, a.p - u * 3.0, a.get("hard", 0.7), {"sly": true, "him": true, "pierce": a.get("pierce", 0.0), "with": "bow"}.merged({"deep": true} if place > 1.3 else {})) == "held":      # it stays in the board, and he has it no more
		Snd.at(_either("stick_shield", "arrow"), a.p, 0.9)
		Edge.strike(a.p, 0.0)
		_told_of_shields()
		return
	stat.dealt += minf(d, was)
	Snd.at("hit", a.p, 0.8)
	Snd.at(_either("stick_flesh", "arrow"), a.p, 0.7)
	hold(FEEL.stop.arrow)
	Bits.wound(a.p, u)      # what is struck shows it, not the glass (Robin, 2026-12-29: blood from what one hits "instead of a flash on the screen")
	RuneCombat.nails(b, u)
	# it goes where that part of the body goes
	a["in"] = true
	a.m.scale = Vector3.ONE
	var at := Transform3D(a.m.global_basis, a.p + u * 0.05)
	it.remove_child(a.m)
	var best := -1
	var m := 1e9
	var sk: Skeleton3D = b.fig.sk
	for i in sk.get_bone_count():
		var n := sk.get_bone_name(i)
		if n in ["body", "root", "prop"] or n.contains("ear") and not n.contains("Fore") or n.contains("eye") or n.contains("jaw") or n.contains("tail") or n.contains("Toe") or n.contains("Hand") or n.contains("Foot") or n.ends_with("_to"): continue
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
	Play.give(what, n)

## The bow's string, and the arrow on it: they follow his hand.
static func _strung() -> void:
	var h: Hero = Main.it.hero
	var g: Node3D = h.fig.grip.get("L")
	var bow: Variant = item(in_hand()).get("model") if hand_kind() == "bow" else null
	var on: bool = bow != null and g != null and g.get_child_count() > 0 and h.fig.visible
	for s: MeshInstance3D in _string: s.visible = on
	_nock.visible = on and draw > 0.02 and armed()
	if not on: return
	var e := 0.83 if bow in ["elmBow", "hornBow"] else 0.68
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

## The beasts he can take up. How they hang and lie is in src/borne.gd.
const LOADS := ["wolf", "boar", "deer"]

## The beast on his shoulders; of two the one he lays down first.
static func carrying() -> Variant:
	return _load if _is_there(_load) else _other if _is_there(_other) else null

## All of them, that one first.
static func loads() -> Array:
	var l := []
	if _is_there(_load): l.append(_load)
	if _is_there(_other): l.append(_other)
	return l

static func _is_there(b: Variant) -> bool: return is_instance_valid(b) and not b.is_queued_for_deletion()

## Whether it does not slow him: a kind he has cut up so many of (Butchery.light).
static func light() -> bool:
	var b: Variant = carrying()
	return b != null and Butchery.light(Butchery.kind(b))

static func on_table() -> Variant:
	return _table if _table and not _cutting else null

## The nearest body he could take up, or the nearest of one kind.
static func body(of := "") -> Variant:
	var h: Hero = Main.it.hero
	var best: Foe = null
	var m := 2.1
	for q: Foe in Beasts.list:
		if q.alive or not q.k in LOADS or q.held or q.wait > 0.0 or q.gone < 0.7 or of != "" and Butchery.kind(q) != of: continue
		var d := Vector2(q.p.x - h.p.x, q.p.z - h.p.z).length()
		if d < m:
			m = d
			best = q
	return best

## One more he can have on his shoulders: it lies by him, is of the kind he carries, and he has cut up so many of them (Butchery.two).
static func another() -> Variant:
	var l := loads()
	if l.size() != 1: return null
	var kind := Butchery.kind(l[0])
	return body(kind) if Butchery.two(kind) else null

## What else E does with a beast on him, before it sets it down (Play.what): cuts up the one that lies on the table by him, takes up another.
static func besides(p: Vector3) -> Variant:
	var t: Variant = on_table()
	if t and Vector2(t.x - p.x, t.z - p.z).length() < 2.5 and Butchery.two(Butchery.kind(carrying())): return {"label": "Butcher it", "x": t.x, "y": t.y + 1.3, "z": t.z, "go": butcher.bind(t)}
	var b: Variant = another()
	if b: return {"label": "Take this one too", "x": b.p.x, "y": b.p.y + 0.7, "z": b.p.z, "go": take_up.bind(b), "who": b}
	if loads().size() > 1: return {"label": "Set them down", "x": p.x, "y": p.y + 1.9, "z": p.z, "go": set_down, "soft": true, "who": Main.it.hero}
	return null

static func take_up(b: Foe) -> void:
	var first: Variant = carrying()
	if b == null or first and (loads().size() > 1 or not Butchery.two(Butchery.kind(b)) or Butchery.kind(b) != Butchery.kind(first)): return
	if Main.it.hero.torch_on: Play.S.torch_on = true      # the torch in his right hand goes over into his left (Wayne, QA: the way out of the cave was dark)
	# he steps in to it while he bends
	var h: Hero = Main.it.hero
	var lies: Vector3 = b.fig.bone("chest").origin.lerp(b.fig.bone("hips").origin, 0.5) if b.fig else b.p
	var way := Vector2(lies.x - h.p.x, lies.z - h.p.z)
	var gap := clampf(way.length() - 0.75, 0.0, 1.3)
	h.turn_to = _way_to(lies.x, lies.z)
	if gap > 0.05:
		way = way.normalized() * gap / 0.36
		h.step = {"x": way.x, "z": way.y, "t": 0.36}
	h.act("pickup", {"track": "heave", "dur": 1.15, "hit": 0.36, "root": true, "k": 14.0, "grab": b, "second": first != null, "on": func() -> void:
		if not is_instance_valid(b): return
		_other = carrying()
		_load = b
		b.held = true
		Borne.take(b, false, "R" if _other else "")
		arrows_back(b)
		_burden(true)
		Snd.say("lay", 0.8, 0.8)})

## The arrows in it are his again, if he has a quiver.
static func arrows_back(b: Foe) -> void:
	var n := {}
	for m: Node3D in b.arrows:
		if not is_instance_valid(m): continue
		n[m.get_meta("it")] = n.get(m.get_meta("it"), 0) + 1
		m.queue_free()
	b.arrows = []
	if Play.S.gear.get("quiver") != null:
		for q: String in n: _give(q, n[q])

## Something heavy on him, or not: his weapon goes away, and he walks slowly. A torch stays lit, in his left hand.
static func _burden(on: bool) -> void:
	Main.it.hero.heavy = on
	Play.S.away = on
	if not on and Play.hand_kind_of(Play.in_hand()) == "torch":      # and back in the right, if he took it out there and has not put it away since
		Play.S.away = not Play.S.torch_on
		Play.S.torch_on = false
	Play.wear()

## All he carries comes off him, of two the second a moment after the first; at once when he falls, swims or goes through the ice.
static func set_down(at: Variant = null) -> void:
	if carrying() == null: return
	var h: Hero = Main.it.hero
	var free: bool = not at is Vector2 and h.fixed == null and not h.down and not h.swim
	var two := loads().size() > 1
	_let_fall(at)
	if two and free: _sheds = 0.30
	elif two: _let_fall(at + Vector2(cos(h.yaw), -sin(h.yaw)) * 1.1 if at is Vector2 else null)
	if free: h.act("pickup", {"track": "shed", "dur": 0.75 if two else 0.55, "hit": 0.2, "k": 14.0})

static func _let_fall(at: Variant = null) -> void:
	var h: Hero = Main.it.hero
	var b: Variant = hand_over()
	_sheds = 0.0
	if b == null: return
	b.held = false
	b.gone = 0.0
	b.p = Vector3(at.x, 0, at.y) if at is Vector2 else h.p
	b.p.y = Frost.bed(b.p.x, b.p.z)
	b.yaw = h.yaw + PI / 2.0
	b.fig.fall.on_him.let_go(at)
	Snd.say("lay", 0.7, 0.8)

## What he carries, given out of his hands; of two the one he took up last, and the other stays on him.
static func hand_over() -> Variant:
	var b: Variant = carrying()
	if b == null: return null
	_load = _other if _is_there(_other) and b != _other else null
	_other = null
	if _load == null: _burden(false)
	return b

## Whether a beast lies on this table.
static func lies_on(t: Variant) -> bool:
	return _table and Vector2(_table.x - t.x, _table.z - t.z).length() < 0.3

## One forgotten on another table is set down on the ground beside that one, on the side its legs hang over.
static func lay(t: Variant) -> void:
	var b: Variant = hand_over()
	if b == null: return
	if _table:
		if is_instance_valid(_table.b):
			var o: Vector3 = _table.b.fig.fall.on.back * -0.95
			Beasts.set_down(_table.b, _table.x + o.x, _table.z + o.z)
		_table = {}
		_cutting = false
		_next_cut = []
	_table = {"x": t.x, "y": t.y, "z": t.z, "a": t.a if "a" in t else 0.0, "b": b}
	lay_on(b, Borne.board(_table))
	Snd.say("lay", 1.2)

## A dead beast laid on a table or on an altar's slab (src/borne.gd): out of his hands, or, when he did not carry it, there at once.
static func lay_on(b: Foe, board: Dictionary) -> void:
	var his: bool = b.fig.fall != null and b.fig.fall.on_him != null
	Borne.lay(b, board)
	if not his: return
	Main.it.hero.act("pickup", {"track": "lay", "dur": 0.80, "hit": 0.75, "root": true, "k": 14.0, "grab": b})
	_laying = true
	_turn_to(board.at.x, board.at.z)

static var _laying := false      ## while he lays it there his hands are not free for his weapon

static func laying() -> bool: return _laying and Main.it.hero.one.has("grab")

static func _turn_to(x: float, z: float) -> void:
	var h: Hero = Main.it.hero
	h.turn_to = _way_to(x, z)

## Four cuts, and what the beast gives comes to him.
static func butcher(t: Variant = null) -> void:
	if t == null or not t.has("b"): t = _table
	if not t or _cutting: return
	_cutting = true
	Butchery.takes(t)
	_turn_to(t.x, t.z)
	var n: int = t.get("cut", 0) + 1      # broken off, it is gone on with where he was
	if laying(): _next_cut = [t, n]
	else: _one_cut(t, n)

static func _one_cut(t: Dictionary, n: int) -> void:
	Main.it.hero.act("overhead", {"track": "slice", "dur": 0.56 * Butchery.pace(Butchery.kind(t.b)), "hit": 0.62, "root": true, "k": 15.0, "on": func() -> void:
		Snd.say("cut", 0.8, randf_range(0.95, 1.06))
		Bits.burst("blood", Vector3(t.x + (randf() - 0.5) * 0.5, t.y + 1.12, t.z + (randf() - 0.5) * 0.4), 7)
		t.cut = n
		if n < 4: _next_cut = [t, n + 1]
		else: _cut_up(t)})

static var _next_cut := []

static func _cut_up(t: Dictionary) -> void:
	var b: Foe = t.b
	var kind := Butchery.kind(b)
	var gives := Butchery.gives(kind, true)
	var more := Butchery.rare(kind, true)
	if more: gives[more] = 1
	Beasts.spent(b)
	_table = {}
	_cutting = false
	Butchery.takes(null)
	var i := 0
	for q: String in gives:
		for j in int(gives[q]):
			var what := q
			Bits.it.to_him(Bits.shape_of(q), Vector3(t.x, t.y + 1.0, t.z), func() -> void: _give(what, 1), i * 0.1)
			i += 1
	if Play.S.has("seen"): Play.S.seen[kind] = 1
	Fight.ask(Play, "did", ["butchered:" + kind])
	Play.save()

## The dead beasts he could still use, for the save: on his back, on a table with so many cuts made, or lying where they fell, each joint where it is.
static func keep() -> Array:
	var l := []
	for b: Foe in Beasts.list:
		if b.alive or not b.k in LOADS: continue
		var q := {"k": b.k, "on": "ground", "at": [b.p.x, b.p.z, b.yaw], "home": [b.hx, b.hz], "once": b.once, "gone": b.gone}
		if b in loads():
			q.on = "back"
			if b == _other: q.first = true
		elif _table and b == _table.b: q.merge({"on": "table", "table": [_table.x, _table.y, _table.z, _table.a], "cut": _table.get("cut", 0)}, true)
		elif b.held or b.wait > 0.0: continue
		elif b.fig and b.fig.fall and b.fig.fall.asleep: q.lies = b.fig.fall.p      # one still falling comes to rest when the game is opened
		l.append(q)
	return l

## And put back as they were. One that others come after takes the place of the one that lives where it did, so that there are not more of them after each time.
static func put_back(l: Array) -> void:
	for q: Variant in l:
		if not (q is Dictionary and q.get("k") in LOADS and q.get("at") is Array and q.at.size() == 3 and q.get("home") is Array and q.home.size() == 2): continue
		var on: String = q.get("on", "ground")
		if on == "back" and loads().size() > 1 or on == "table" and (_table or not q.get("table") is Array or q.table.size() != 4): on = "ground"
		var b: Foe = null
		if not q.get("once", true): b = _living(q.k, Vector2(q.home[0], q.home[1]))
		if b == null: b = Beasts.make(q.k, q.home[0], q.home[1], {"once": true})
		b.hp = 0.0
		b.st = "dead"
		b.one = {"n": "death", "t": 1.0, "d": 0.75}
		b.gone = maxf(2.0, q.get("gone", 2.0))
		b.yaw = q.at[2]
		b.p = Vector3(q.at[0], Frost.bed(q.at[0], q.at[1]), q.at[1])
		b.transform = Transform3D(Basis(Vector3.UP, b.yaw).scaled(Vector3.ONE * b.size), b.p)
		if on == "ground":
			var how: Variant = q.get("lies")
			Fall.lying(b.fig, how if how is PackedVector3Array else PackedVector3Array())
			continue
		b.held = true
		if on == "table":
			_table = {"x": q.table[0], "y": q.table[1], "z": q.table[2], "a": q.table[3], "b": b, "cut": clampi(q.get("cut", 0), 0, 3)}
			Borne.lay(b, Borne.board(_table))
		else:
			if q.get("first") and carrying(): _other = b
			else:
				_other = carrying()
				_load = b
			Borne.take(b, true)
			_burden(true)
	_over_which()

## The one of its kind alive that lives nearest a place, and that others come after.
static func _living(kind: String, home: Vector2) -> Foe:
	var best: Foe = null
	for b: Foe in Beasts.list:
		if b.k != kind or b.once or not b.alive: continue
		if best == null or home.distance_to(Vector2(b.hx, b.hz)) < home.distance_to(Vector2(best.hx, best.hz)): best = b
	return best

## One lies across his nape, of two each over a shoulder. The one he keeps while his right hand has another to take, to lay down or to cut up is over his left, and stays there until he walks off.
static func _over_which() -> void:
	var h: Hero = Main.it.hero
	var l := loads()
	for b: Foe in l:
		var L: Borne = b.fig.fall.on_him if b.fig and b.fig.fall else null
		if L == null: continue
		if l.size() > 1: L.put("R" if b == _load else "L")
		elif h.one.get("second", false) or laying() or _cutting: L.put("L")
		elif h.speed > 1.0: L.put("")

## What he carries goes with him, what is on the table is there; how they hang and lie: src/borne.gd.
static func _bodies(dt: float) -> void:
	var h: Hero = Main.it.hero
	var b: Variant = null
	if _sheds > 0.0:
		_sheds -= dt
		if _sheds <= 0.0: _let_fall()
	_over_which()
	for q: Foe in loads():
		b = q
		b.p = h.p
		b.position = h.p
		b.d = 0.0
		b.visible = true
	if _laying and not laying():
		_laying = false
		Play.wear()
	if _table:
		b = _table.b
		if not is_instance_valid(b):
			_table = {}
			return
		b.held = true
		if b.fig and (b.fig.fall == null or b.fig.fall.on.is_empty()): Borne.lay(b, Borne.board(_table))
		b.p = Vector3(_table.x, _table.y, _table.z)
		b.position = b.p
		b.d = 0.0
		b.visible = true

# ---------------------------------------------------------------- one frame

static func start(_scene: Variant = null) -> void:
	stat = {"hits": 0, "dealt": 0.0, "taken": 0.0, "parry": 0, "block": 0, "slip": 0, "bash": 0, "shots": 0, "killed": 0}
	pause = 0.0
	_slow = [0.0, 1.0, 1.0]
	give = {}
	chain = 0
	chain_t = 0.0
	hammer = 0
	back = 0.0
	aware = 0.0
	_arrows = []
	_trails = []      # they went with the world they flew in
	_load = null
	_other = null
	_sheds = 0.0
	_table = {}
	_cutting = false
	_next_cut = []
	Butchery.start()
	Stray.start()
	_cut = {}
	_red = 0.0
	_eye = 0.0
	Foes.clock = 0.0
	Foes.turns = {"n": 2, "gap": 0.55, "last": -9.0}
	opened = null
	_opened_t = 0.0
	row = 0
	_row_t = 0.0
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
	var h: Hero = Main.it.hero
	var I: Hands = Main.it.hands
	var k := hand_kind()
	Foes.clock += dt
	chain_t -= dt
	_rest -= dt
	raised += dt
	_opened_t -= dt
	_row_t -= dt
	_bash_cd -= dt
	_slipped -= real
	_hammer_t += dt
	if _hammer_t > 1.2: hammer = 0
	_back_t -= dt
	if _back_t < 0.0: back = maxf(0.0, back - 12.0 * dt)
	var o: Dictionary = h.one
	# the blade is heard as it whips, not when he is pressed to it
	_gather(h, o, dt)
	if lmb: _down += dt
	o = h.one
	if o.has("lead") or o.has("next"): _carries(h, o, dt)
	if o.has("blow") and not _spoke and o.t > o.dur * o.hit - (0.21 if o.kind == "great" else 0.075):      # the great ones' whistle grows for a fifth of a second
		_spoke = true
		if o.get("leap") == "leapStab": Snd.say("leap_stab", 1.3)
		elif o.kind == "great": Snd.say("swish_great", 1.3 if o.end else 1.1)
		else: Snd.say("spear" if o.kind == "spear" else "swish", 1.6 if o.end else 1.4, 1.4 if o.kind == "fist" else (0.86 if o.end else 0.96) if o.has("lead") else 0.95 if o.end or o.kind != "sword" else 1.18)
	# the guard comes up as soon as the blow has landed, or takes the place of one only just begun
	if rmb and not k in Arms.SHOOTS and o.has("blow") and not (o.has("leap") and o.t < o.dur * o.hit) and (_free(o, true) or o.t < 0.05 or _held > 0.0):
		_lets_be(o)
		h.one = {}
		Main.it.hero.step = null
		_face(null)
		if o.t < o.dur * o.hit: _cut = {}
		raised = 0.0
	# what was pressed a moment too early
	if _want > 0.0:
		_want -= real
		if h.dash.is_empty() and _free(h.one): swing()
	if _want_bash > 0.0:
		_want_bash -= real
		if rmb and h.dash.is_empty() and _free(h.one, true) and _bash_cd <= 0.0: bash()
	if _want_throw > 0.0:
		_want_throw -= real
		if h.dash.is_empty() and _free(h.one):
			throw_it()
	if _want_dash > 0.0:
		_want_dash -= real
		if h.dash.is_empty(): dash()
	if _next_cut and h.one.is_empty():
		var q := _next_cut
		_next_cut = []
		_one_cut(q[0], q[1])
	elif _cutting and h.one.is_empty():     # struck in the middle of it: the beast lies there still
		_cutting = false
		Butchery.takes(null)
	Butchery.go_on()
	Butchery.tick(dt)
	Stray.tick(dt)
	_watch(h, k, dt)
	_hold_ready(h, I, k, dt)
	_loads(h, k)
	Flight.steady(h, dt)
	_fly(dt)
	_streaks(real)

## What is slow is slow by its own weight: he steps in and looks again at whom he means as the cut itself begins, and soon after it has landed his legs and his eyes are his own, though the blade is still on its way round.
static func _carries(h: Hero, o: Dictionary, dt: float) -> void:
	if not o.has("blow") or o.has("leap"): return
	if o.has("steps") and o.t + dt >= o.lead:
		o.erase("steps")
		var foe := target(o.arm.reach + 0.75)
		if foe != null and not is_same(_cut.get("o"), o): foe = null
		if foe != null:
			o.foe = foe
			_cut.foe = foe
			_cut.main = foe
			_face(_way_to(foe.p.x, foe.p.z))
			_step_in(foe, o.arm.reach, o.dur * o.hit - o.lead, FEEL.step.last if o.end else FEEL.step.light)
	if not o.has("eased") and o.t > o.dur * o.hit + FEEL.eased:
		o.eased = true
		o.slow = 1.0
		_face(null)

## A press draws the blade back at once, and only letting go sends it. Let go soon, it lands as soon as ever; held on, it becomes the heavy blow with no light one before it.
static func _gather(h: Hero, o: Dictionary, dt: float) -> void:
	if o.has("leap"): _falling(h, o, dt)
	if not o.has("waits"):
		_held = 0.0
		return
	var from: float = o.get("lead", 0.0)
	var at: float = from + FEEL.gather
	var T: float = o.dur * o.hit
	if lmb and (_held > 0.0 or o.t + dt >= at and o.t < at):
		if _held == 0.0: _held = maxf(o.t - from, minf(_down, FEEL.wind[1] - 0.05)) if from > 0.0 else o.t
		_held += dt
		o.t = at - dt     # the hero adds it again: the blade stands still
		if _held < FEEL.wind[0]: return
		h.one = {}
		_cut = {}
		hammer = maxi(0, hammer - int(o.arm.get("beat", 1)))
		Play.S.st = minf(Play.max_st(), Play.S.st + o.get("paid", 0.0))      # the light cut that never came is not paid for
		wind = _held
		_held = 0.0
	elif _held > 0.0:
		# let go: the way that is left goes the quicker the longer he waited
		var left := maxf(FEEL.loose, T - from - _held)
		o.quick = maxf(1.0, (T - at) / left)
		if o.foe and is_instance_valid(o.foe): _step_in(o.foe, o.arm.reach, left, FEEL.step.last if o.end else FEEL.step.light)
		_held = 0.0
	elif o.get("quick", 1.0) > 1.0 and o.t < T: o.t = minf(T - 0.001, o.t + dt * (o.quick - 1.0))

## Who means him harm, and how near: the eye steps aside for it, and he stands ready.
static func _watch(h: Hero, k: String, dt: float) -> void:
	var foe: Foe = null
	var m := 14.0
	for b: Foe in Beasts.list:
		if b.alive and b.wait <= 0.0 and b.K.has("foe") and not b.calm() and b.d < m:
			m = b.d
			foe = b
	near = foe if foe and not k in Arms.SHOOTS and not foe.K.has("shoots") and m < 12.0 else null
	aware = 2.0 if foe and m < 8.0 else maxf(0.0, aware - dt)
	h.alert = aware > 0.0
	h.look = foe.p + Vector3(0, foe.K.tall * 0.75, 0) if foe and not Main.it.hands.aim else null
	var arnor: Variant = Main.it.smith
	if foe == null and not Arena.here and arnor and arnor.d < 4.2 and not Main.it.hands.aim: h.look = Vector3(arnor.x, arnor.y + (1.1 if arnor.at == "fire" else 1.6), arnor.z)

## The guard, the draw and the heavy blow wound up.
static func _hold_ready(h: Hero, I: Hands, k: String, dt: float) -> void:
	var free: bool = _can() and h.dash.is_empty()
	h.facing = false
	I.aim = false
	I.sights = aiming() and free and raised > 0.28      # a guard only just put up for a blow does not move the eye
	Stance.carried(h, I, k, aware > 0.0)
	if give:
		give.t += dt
		if give.t > give.dur or not rmb: give = {}
	if rmb and free and k == "cross":
		I.aim = true
		h.facing = true
		h.at = null
		draw = cocked if armed() else 0.0
		if h.one.is_empty(): Fight.ask(Stance, "crossed", [h, cocked, dt])
	elif rmb and free and k == "bow":
		I.aim = true
		h.facing = true
		h.at = null
		if armed() and h.one.is_empty():
			var was := draw
			draw = minf(1.0, draw + dt / BOW.draw)
			if was == 0.0: Snd.say("bowdraw", 0.8, 0.85)
			if was < 1.0 and draw >= 1.0: UI.flash("full")
		Stance.drawn(h, draw, dt)
	elif rmb and free:
		h.facing = true
		if h.one.is_empty():   # he turns to whose blow lands soonest, else the nearest before him
			var b := _threat() if not THROW.has(k) else null      # who aims a throw looks where he throws
			h.at = _way_to(b.p.x, b.p.z) if b else null
			Stance.guard(h, k, give)
	elif not rmb: draw = 0.0
	if wind > 0.0:
		if not free or rmb or not h.one.is_empty() or not k in HELD: wind = 0.0
		elif not lmb:
			if wind > FEEL.wind[0]: _heavy()
			else: wind = 0.0
		else:
			var was := wind
			wind += dt
			h.facing = true
			var b := target(2.5)
			h.at = _way_to(b.p.x, b.p.z) if b else null
			Stance.wound(h, k, wind, FEEL.wind[1])
			if was < FEEL.wind[1] and wind >= FEEL.wind[1]: _ready = true
	elif h.one.is_empty() and not rmb: h.at = null
	Stance.bow(h, I.aim and k == "bow", draw)
	var fist: bool = h.one.get("kind") == "fist" or rmb and free and k == "" and not h.in_hand.has("arm")
	if h.fist != fist:
		h.fist = fist
		h.fists()
	if h.one.is_empty(): h.turn_to = null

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
	var h: Hero = Main.it.hero
	var o: Dictionary = h.one
	h.fig.sk.force_update_transform()
	_sweep()
	if _ready:
		_ready = false
		Edge.gleam(_blade()[1])
		Snd.say("tell", 1.1, 1.5)
		Snd.say("parry", 0.16, 1.9)
	_strung()
	_bodies(dt)
	var on: Variant = null
	var far := 0.0
	var g: Node3D = h.fig.grip.get("R")
	if g:
		for m in g.get_children():
			if m is MeshInstance3D and m.mesh: far = maxf(far, m.mesh.get_aabb().end.y)
		if o.has("blow") and far > 0.0 and o.get("leap") != "leapStab" and not o.kind in ["fist", "spear"] and not o.get("name") in ["chop", "mine"]:
			var T: float = o.dur * o.hit
			if o.t > T - 0.085 and o.t < T + (0.13 if o.has("lead") else 0.10) and _held == 0.0: on = o
		Edge.it.tick(dt, real, on, g, far * 0.42, far * 1.02)
	# the eye's push: in within a few hundredths of a second, and home as the view itself goes home
	if _eye > 0.0:
		var q := minf(_eye, real * 9.0)
		_eye -= q
		var v: Variant = Main.it.view
		if "got" in v: v.got = maxf(0.8, v.got - q)
	_red = maxf(0.0, _red - real * 2.9)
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
	if all and Butchery.at_it(): Butchery.leave()
	if all: _next_cut = []       # he fell in the middle of cutting it up: it is not gone on with from his bed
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

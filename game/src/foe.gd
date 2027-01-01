class_name Foe
extends Node3D
## One beast or one man who fights: where it is, what it is about to do, how it is struck and how it falls. What each kind is stands in Beasts.KIND and Foes;
## what it thinks in Foes.mind (those that hunt him) and in Beasts (the boar, the deer, the farm's own beasts). `Beasts.make(kind, x, z, options)` makes one.

const R := 0.34           ## how thick a man is
const HP := 80.0

var k := "sword"          ## its kind
var K: Dictionary         ## what its kind is
var him: Variant
var p := Vector3.ZERO     ## its feet
var yaw := 0.0
var v := 0.0              ## how fast it goes, the way it faces
var sv := 0.0             ## and aside
var push := Vector3.ZERO  ## what a blow has thrown it
var hp := HP
var most := HP
var d := 99.0             ## how far from him
var td := 99.0            ## how far from whom it has in view: him, or a man of the other side (`him`)
var team := 0             ## 0: against him, or nobody's; 1: his own man (src/hird.gd), whom no blow and no arrow of his ever finds
var brain: Variant = null ## who thinks for it instead of Beasts.think: a man in a raid (src/raid_men.gd), one of his fellows (src/hird.gd)
var beset := -9.0         ## when somebody last began a blow at it (Foes.turns, for those who are not the hero)
var stroke := {}          ## made anew for every blow it begins, so that who sees it coming answers it once
var hx := 0.0             ## where it lives
var hz := 0.0
var roam := 16.0          ## how far from there it wanders
var st := "graze"         ## graze, rouse, close, wind, strike, rest, leave; the boar's turn, warn, charge, gore, back; flee; dead
var t := 1.0              ## how long what it does goes on yet
var wt := 1.0             ## how long its drawing back takes
var a := {}               ## the blow it is about
var kept := 0.0          ## so long his stroke has waited for his feet (Foes._strike)
var did := false
var cd := 0.0
var up := 0.0             ## its shield is up this long
var no_up := 0.0          ## and may not go up for this long
var hangs := 0.6          ## and hangs so long before it goes up again of itself
var pz := 0.0             ## it stands the next light blow
var open := 0.0           ## it stands open: blows bite harder
var bal := 0.0            ## how far out of balance it is, 0 to 100
var bal_t := 0.0
var side := 0.0
var way0 := 1.0
var rest_more := 0.0
var home_ := false        ## its last blow has gone home
var stung := 0            ## blows it has taken since it last struck back (a boar)
var saw: Dictionary = {}  ## the last blow of his it has answered with its shield
var grudge := 0.0         ## it has been struck, and comes however far off he is
var one := {}             ## a movement over all others: {n: "hit" | "death" | "attack", t, d}
var gave := 0.0           ## a blow has just been taken on the shield
var flash := 0.0
var sq := 0.0             ## struck, it gives a little and springs back
var blow := {}            ## the last blow: {x, z, k}
var glint := 0.0
var wit := 0.0
var want := 0.0
var go := 0.0             ## whether it wanders
var hooked := false
var dust := 0.0
var wary := 0.0           ## it has heard something, and stands listening
var eats := true          ## its head is down in the grass while it stands
var fire := 0.0           ## it burns this long yet
var _flames: Array[MeshInstance3D] = []
var _glow: Variant = null      ## its light among the fires (Lights.Source; said so, the scripts would load in a ring)
var _lit := 0.0
var caught := 0.0         ## its blade has met his shield and is stopped there: so long until the blow is over
var _caught_t := 0.0
var warned := false        ## a boar that has shown once how it means to run at him: the next time it is quicker about it
var scrapes := 0
var dazed := 0.0          ## it has run its head into something, and sways where it stands
var hop := 0.0            ## it is in the air over a fence, or springing back
var hop_up := 1.05        ## and how high that takes it
var gone := 0.0           ## how long it has lain
var held := false         ## carried, or on a table
var wait := 0.0           ## another of its kind comes after this long
var off := false          ## taken away for good
var laid_out := false     ## by the cudgel, with no blood on it
var by_him := false       ## the last blow was his
var arrows := []          ## what sticks in it
var fig: Fig
var rng := RandomNumberGenerator.new()
# what the maker of it may say
var once := false         ## no other comes after it
var night := false        ## it hunts, and follows him from far off
var cave := false
var den := []             ## where another of its kind comes up again: [[x, z], ...]
var leash := 60.0
var bound := false        ## it is on its way to where it lives now, and does not stop to eat
var vain := 0.0           ## so long it has been after him without coming nearer (Beasts.in_vain)
var nearest := INF        ## how near it has been since he stood at `mark`
var mark := Vector2.INF
var lets := 0.0           ## it has given him up, and leaves him alone this long
var pack: Array = []
var see := -1.0
var dm := 1.0             ## how hard it strikes against others of its kind
var wk := 1.0             ## how long it waits against them
var dummy := false        ## it only stands there
var keep := false
var look := {}            ## a man's clothes and head: what Fig.person takes

var x: float:
	get: return p.x
	set(q): p.x = q
var y: float:
	get: return p.y
	set(q): p.y = q
var z: float:
	get: return p.z
	set(q): p.z = q
var alive: bool:
	get: return hp > 0.0
## As the hero has it, for whoever fights it.
var down: bool:
	get: return hp <= 0.0
## A number: how far it wanders from where it lives. A place: where it lives.
var home: Variant:
	get: return roam
	set(q):
		if q is Vector3:
			hx = q.x
			hz = q.z
		else: roam = q
var act: Dictionary:
	get: return one
var _drawn := 0.0
var _pit := 0.0
var _rock := Vector2.ZERO    ## how a blow has set it rocking: forward, aside
var _rock_v := Vector2.ZERO
var _paces := 0.0
var _flat := 0.0
var _late := 0.0

func _init(kind := "sword", at_x := 0.0, at_z := 0.0, o := {}) -> void:
	k = kind
	K = Beasts.KIND[kind]
	name = kind
	for q: String in o:
		if q == "home": roam = o[q]
		else: set(q, o[q])
	rng.seed = int(at_x * 13.0 + at_z * 7.0) * 7919 + kind.hash()
	him = Main.it.hero
	put(at_x, at_z)

## The old way of making one, as main.gd did: a swordsman at a place.
func start(_things: Things, h: Variant, at: Vector3) -> void:
	him = h
	put(at.x, at.z)

func reset() -> void:
	put(hx, hz)
	Beasts.dress(self)

## Set at a place, whole and at peace.
func put(at_x: float, at_z: float) -> void:
	hx = at_x
	hz = at_z
	p = Vector3(at_x, Land.height(at_x, at_z), at_z)
	yaw = rng.randf() * TAU
	position = p
	rotation.y = yaw
	want = yaw
	most = K.hp
	hp = most
	st = "graze"
	t = 1.0 + rng.randf() * 3.0
	go = 0.0
	v = 0.0
	sv = 0.0
	push = Vector3.ZERO
	gone = 0.0
	a = {}
	up = 0.0
	no_up = 0.0
	side = 0.0
	open = 0.0
	bal = 0.0
	grudge = 0.0
	lets = 0.0
	nearest = INF
	flash = 0.0
	fire = 0.0
	wary = 0.0
	one = {}
	laid_out = false
	by_him = false
	hooked = false
	_drawn = p.y
	_flat = 0.0
	_rock = Vector2.ZERO
	_rock_v = Vector2.ZERO
	if not K.has("man"): size = (1.0 if K.has("boss") else rng.randf_range(0.94, 1.06)) * K.get("big", 1.0)
	visible = true

var size := 1.0

func awake() -> bool:
	return alive and st != "graze" and st != "leave"

func calm() -> bool:
	return st == "graze" or st == "leave"

## The rest of its pack hear it.
func wake() -> void:
	for b: Foe in pack:
		if b != self and b.alive and b.st == "graze":
			b.st = "rouse"
			b.t = 0.3 + b.rng.randf() * 0.6

func stagger(s := 1.7) -> void:
	st = "rest"
	t = s
	v = 0.0
	a = {}
	one = {"n": "hit", "t": 0.0, "d": minf(1.3, s * 0.8) if K.has("man") else 0.5, "far": s > 1.0}

## Its hide is alight: it runs from him, and it hurts for as long as it burns.
func burn(secs: float) -> void:
	fire = maxf(fire, secs)
	if K.has("man") or K.has("boss"): return
	st = "scared"
	t = minf(2.6, secs)
	a = {}

## What the fire takes is told in lumps, not every frame.
var _burnt := 0.0
func _smoulders(d: float) -> void:
	_burnt += d
	if _burnt < 4.0 and hp > 0.0 and fire > 0.0: return
	UiNumbers.dealt(self, _burnt, {"tell": "fire"})
	_burnt = 0.0

func _burning(dt: float) -> void:
	fire -= dt
	if rng.randf() < dt * 7.0: Bits.burst("spark", p + Vector3(0, K.tall * 0.8, 0), 3, 0.5, 0.5, Vector3(0, 1.2, 0))
	hp -= 4.0 * dt
	_smoulders(4.0 * dt)
	if hp <= 0.0: _die(Vector3(sin(yaw), 0, cos(yaw)), 0.5)

## Where on a beast's back the flames stand (along it, of its length; aside, m) and how high each burns: uneven, or they stand there like candles.
const ALIGHT := [[-0.44, 0.03, 0.22], [-0.24, -0.05, 0.34], [-0.05, 0.05, 0.25], [0.10, -0.03, 0.38], [0.29, 0.04, 0.27], [0.42, -0.02, 0.18]]
const ALIGHT_MAN := [["Spine2", 0.26], ["Spine", 0.18]]
## How high its back lies above the bones in it (measured on the models).
const BACK := {"wolf": 0.18, "boar": 0.32, "deer": 0.21, "bear": 0.30, "cow": 0.26, "sheep": 0.20, "goat": 0.15}

## Flames all along its back, streaming from the way it runs; they come in a moment and sink as the fire goes out.
func _show_fire(dt: float) -> void:
	if fire <= 0.0:
		if _flames: _put_out()
		return
	var man := K.has("man")
	var on: Array = ALIGHT_MAN if man else ALIGHT
	if _flames.is_empty():
		for q: Array in on:
			var m := Flame.make(0.01)
			m.top_level = true
			if not man: m.set_instance_shader_parameter("upright", 0.35)
			add_child(m)
			_flames.append(m)
		_glow = Lights.source(p, 0.9, 6.5, Lights.FIRE, 0.0)
	_lit = minf(1.0, _lit + dt * 6.0)
	var much := _lit * clampf(fire / 1.1, 0.0, 1.0) * lerpf(0.55, 1.0, minf(1.0, K.tall))
	var lean := Vector3(-sin(yaw), 0, -cos(yaw)) * v * 0.30
	var up := (Vector3.UP * 0.5 + lean).normalized()
	var a_ := Vector3.ZERO
	var along := Vector3.ZERO
	if not man:
		var c := fig.bone("chest").origin
		var h := fig.bone("hips").origin
		a_ = (c + h) * 0.5
		along = (c - h).normalized()
	for i in _flames.size():
		var high: float = on[i][-1] * much
		var at := Vector3.ZERO
		if man: at = fig.bone(on[i][0]).origin + Vector3(0, 0.12, 0)
		else:
			at = a_ + along * (on[i][0] * K.len) + along.cross(Vector3.UP).normalized() * on[i][1]
			at.y += BACK.get(k, 0.2) * K.get("scale", 1.0) - 0.16 * high if alive else 0.12      # its foot in the fur
		_flames[i].global_transform = Transform3D(Basis(Quaternion(Vector3.UP, up)), at)
		_flames[i].set_instance_shader_parameter("size", high)
	_glow.at = p + Vector3(0, K.tall + 0.35, 0)
	_glow.e = 0.9 * much

func _put_out() -> void:
	for m in _flames: m.queue_free()
	_flames = []
	_lit = 0.0
	if _glow: Lights.drop(_glow)
	_glow = null

func _exit_tree() -> void: _put_out()

func flee(from: Vector3) -> void:
	if st != "flee" and K.has("tame"): Ears.startled(self)
	elif st != "flee": Snd.at(k, p, 0.35, 1.15)
	st = "flee"
	t = 4.0 + rng.randf() * 2.0
	want = atan2(p.x - from.x, p.z - from.z) + (rng.randf() - 0.5) * 0.5

# ---------------------------------------------------------------- struck

## Struck. where: where the blow came from, anything with an x and a z; hard: how it throws it (1 a common blow, 1.5 and over a heavy one).
## o: "sly": it may be taken unawares, or on a shield; "him": by his hand; "along": the way the blade went (it is thrown that way more than back). Tells how it went: "held", "hit" or "dead".
func hurt(dmg: float, where: Variant, hard := 1.0, o := {}) -> String:
	if not alive: return ""
	Wild.startle()
	var from := Vector3(where.x, p.y, where.z)
	if K.has("tame"):
		flee(from)
		return ""
	by_him = o.has("him")
	var u := Vector3(p.x - from.x, 0.0, p.z - from.z)
	u = u.normalized() if u.length() > 0.01 else Vector3(sin(yaw), 0.0, cos(yaw))
	if K.has("block") and o.has("sly") and Foes.behind(self, from):
		_on_shield(u, hard)
		# nothing of the blow comes through (Robin, 2026-12-28), but some weapons are made to be rid of a shield: the mace's weight tires the arm behind it, and an axe's beard, the second time, has its rim
		if o.has("crush") and bal_up(o.crush): Fight.slow("break")
		_caught = _caught + 1 if hooked_t > 0.0 else 1
		hooked_t = 2.5
		if o.has("hook") and _caught > 1:
			_caught = 0
			up = 0.0
			no_up = o.hook
			open = maxf(open, 0.5)
			push -= u * 2.4
			Bits.burst("chip", p - u * 0.5 + Vector3(0, 1.15, 0), 6, 0.2, 1.1, -u * 1.2)
		return "held"
	var unaware := calm()
	if by_him: Feats.struck(self, unaware, o)
	if brain: dmg = brain.hit(dmg, from, o, unaware)
	elif o.has("sly") and unaware: dmg *= 1.7
	hp -= dmg * _mail(o)
	UiNumbers.dealt(self, dmg * _mail(o), o, o.has("deep") or unaware and o.has("sly"))
	grudge = 12.0
	flash = 0.11
	sq = 1.0
	blow = {"x": u.x, "z": u.z, "k": minf(1.8, hard)}
	# a blade takes head and shoulders with it the way it goes, and he has to step after them; a thrust and a push go straight back
	var w := u
	var side := Vector3.ZERO
	if o.has("along"):
		side = Vector3(o.along.x, 0.0, o.along.z)
		side -= u * side.dot(u)
		if side.length() > 0.2: side = side.normalized()
		w = (u * 0.55 + side).normalized()
	var way := 1.0 if K.has("man") or hard >= 1.5 or not st in ["wind", "strike", "charge", "gore", "gores"] else 0.3      # a beast that has thrown itself at him is not stopped by a prick
	push += (u + side * Fight.FEEL.aside).normalized() * Fight.FEEL.throw * maxf(Fight.FEEL.throw_least, hard) * way
	# the blow rocks it over the way it goes
	var q := atan2(w.x, w.z) - yaw
	_rock_v += Vector2(cos(q) * 1.0, -sin(q) * 1.4) * maxf(1.2, hard)
	if fig: fig.struck(w, hard)
	if o.has("him"):
		_thrown = w * (1.0 if hard < 1.5 else 1.35)
		_thrown_t = THROWN
	Bits.burst("blood", p + Vector3(0, K.tall * 0.65, 0), int(7 + 6 * minf(2.0, hard)), 0.0, 0.8 + 0.25 * hard, u * (1.2 + 1.3 * hard))
	if Bits.under(p) == "water": Bits.splash(p.x, p.z, 0.22 * hard)      # his legs plough it up
	if hp <= 0.0:
		_die(u, hard)
		return "dead"
	if K.has("helm") and hard > 1.2: Snd.at("hithelm", p + Vector3(0, K.tall, 0), 0.9)      # nobody wears one yet
	_voice(0.9)
	if K.has("atk"): _answer(hard, unaware, o.get("beat", 1))
	elif k == "deer":
		flee(from)
		one = {"n": "hit", "t": 0.0, "d": 0.22}
	else: _answer_boar(dmg * _mail(o) / most, o.get("beat", 1))
	return "hit"

## His blow met nothing: it draws him a step after it, head first.
var lost := false          ## the blow that was to follow does not come
func overreach(u: Vector3) -> void:
	if not alive: return
	lost = true
	push += u * 2.6
	_rock_v += Vector2(1.6, 0.0)
	if K.has("man"):
		_thrown = u * 1.2
		_thrown_t = THROWN

const THROWN := 0.30       ## so long head and shoulders are carried off by a blow of his before they come back
var _thrown := Vector3.ZERO
var _thrown_t := 0.0

## Head and shoulders go on the way the blade took them, longer than the body's own spring would let them (Body.jolt), and come back.
func _carried(dt: float) -> void:
	if _thrown_t <= 0.0: return
	_thrown_t -= dt
	if not alive or fig.man == null: return
	var B: Body = fig.man.body
	var to := Basis(Vector3.UP, yaw).inverse() * _thrown
	var k := 260.0 * dt * smoothstep(0.0, 0.5, _thrown_t / THROWN)
	B.jolt_v += Vector3(to.z * 0.80, -to.x * 0.60, -to.x * 0.85) * k

func _voice(loud: float, rate := 1.0) -> void:
	Snd.at(K.get("voice", k), p, loud, rate)

var hooked_t := 0.0        ## seconds since a blow last stopped on its shield, counted down
var _caught := 0

## What his mail leaves of a blow (K.mail, or what Garb.look gave him: how much it takes); a bodkin and a mace feel little of it, a knife the more (slight), unless it finds the gap: he stands open, or knows nothing of it.
func _mail(o: Dictionary) -> float:
	return 1.0 - float(K.get("mail", look.get("mail", 0.0) if look else 0.0)) * (1.0 - maxf(o.get("pierce", 0.0), 0.6 if o.has("crush") else 0.0)) * (1.0 if o.has("deep") else float(o.get("slight", 1.0)))

## Stopped by its shield: it gives a step, and nothing more.
func _on_shield(u: Vector3, hard: float) -> void:
	Snd.at(Fight._either("shield_stop", "hitshield"), p, 1.0, randf_range(0.94, 1.06))
	gave = 0.30
	push += u * (1.2 + 0.8 * minf(2.0, hard))
	grudge = 12.0
	Bits.burst("chip", p - u * 0.55 + Vector3(0, 1.15, 0), 8, 0.1, 1.0, -u * 0.8)
	Foes.riposte(self)

## Stirred, and the rest with it. A blow heavy enough, or one that does not find it already drawing back, breaks what it was about to do.
func _answer(hard: float, unaware: bool, beat := 1) -> void:
	if unaware:
		st = "close"
		cd = 0.3
		t = 1.0
	wake()
	if st == "rest" and open > 0.0 and hard < 1.5:   # it reels from a parry: let it reel
		_jerk(0.24)
		return
	var mid := st == "wind" or st == "strike"
	# one struck a moment ago stands the next light blow and answers it: nobody is held helpless by quick cuts
	if not mid and hard < 1.5 and pz > 0.0:
		if K.has("flanks") and st == "rest":      # what hunts by speed does not stand to be cut a third time
			_springs(8.5)
			return
		cd = 0.0
		stung = 1
		Foes.turns.last = -9.0
		_jerk(0.18)
		return
	if not mid: pz = Foes.WAYS.poise
	if not mid and hard < 1.5 and rng.randf() < K.get("spring", 0.0):
		_springs(6.5)
		return
	var boss: bool = K.has("boss")
	if hard >= 1.5 and not boss or not mid and not boss or hard >= 2.2:
		_jerk((0.40 if K.has("man") else 0.28) if hard < 1.5 else 0.62 if K.has("man") else 0.34, hard >= 1.5)
		if not mid or not K.has("firm"):
			a = {}
			if st != "rest":
				st = "rest"
				t = 0.75 if hard >= 1.5 else 0.34
	if beat > 1 and not mid and hard < 1.5:      # a slow blade gives him the time in which a quick one would have come again: he answers it as he did that second cut
		if K.has("flanks"):
			_springs(8.5)
			return
		cd = 0.0
		stung = 1
		Foes.turns.last = -9.0

## It leaps back out of reach, and is soon in again.
func _springs(go: float) -> void:
	push += Vector3(p.x - him.p.x, 0.0, p.z - him.p.z).normalized() * go
	hop = HOP
	hop_up = 0.28
	_jerk(0.24)
	st = "close"
	a = {}
	cd = (0.35 if not K.has("flanks") else 0.15) + rng.randf() * 0.5
	stung = 1

## A bite has gone home: it lets go and is out of his reach again before he has turned.
func let_go(h: Variant) -> void:
	home_ = false
	push += Vector3(p.x - h.p.x, 0.0, p.z - h.p.z).normalized() * 6.0
	hop = HOP
	hop_up = 0.22
	st = "close"
	a = {}
	cd = 0.7 + rng.randf() * 0.9
	way0 = 1.0 if rng.randf() < 0.5 else -1.0

## What it struck with is stopped by his shield: it stays there an instant and springs back a little, and does not go on through. The blow takes as long as it would have.
func catch_blow() -> void:
	caught = maxf(0.12, t)
	_caught_t = 0.0

func _stay(dt: float) -> void:
	if caught <= 0.0: return
	if st != "strike" or a.is_empty():
		caught = 0.0
		return
	caught -= dt
	_caught_t += dt
	var back := 0.34 * smoothstep(0.02, 0.16, _caught_t)       # this part of its way it springs back
	t = a.dur * (1.0 - a.hit * (1.0 - back)) if caught > 0.0 else -0.001

## Its body gives to the blow; far: it reels all the way through.
func _jerk(secs: float, far := false) -> void:
	one = {"n": "hit", "t": 0.0, "d": secs}
	if far: one.far = true

const HEFT := 0.22         ## a blow that takes so much of a boar's life at once checks it; the common cuts do not, however many (one of a slow weapon is two of them: Fight.ARM.beat)

## A boar is not held by quick cuts (Robin, 2026-12-29: "very easy to kill"): after the second it swings its tusks at him. Only a heavy blow checks it, and not twice running.
func _answer_boar(share: float, beat := 1) -> void:
	stung += beat
	share /= beat
	if open > 0.0:      # it reels, or stands dazed: let it
		_jerk(0.28)
		return
	if calm():
		st = "turn"
		t = 0.5
	elif st == "rest" or st == "turn" or st == "back":
		if stung > 1:
			st = "turn"
			t = minf(t, 0.10)
	if st == "charge": return
	if st == "warn" and t < wt - 0.42 and share < HEFT:      # who hacks at it while it tears the ground has it upon him the sooner
		t = minf(t, 0.18)
		return
	if share >= HEFT and pz <= 0.0:
		pz = 2.6
		_jerk(0.30, true)
		st = "rest"
		t = 0.8
	elif st != "warn" and st != "gore": _jerk(0.24)

## How far a blow or a parry puts it out of balance; quite out, it stands open. Gives true the moment it breaks.
func bal_up(n: float) -> bool:
	if K.has("tame") or not alive: return false
	bal += n * (0.45 if K.has("boss") else 1.0)
	bal_t = 0.0
	if bal < 100.0 or open > 0.0: return false
	var held := up > 0.0
	bal = 0.0
	open = 2.0
	up = 0.0
	no_up = 2.0
	stagger(1.6 if not K.has("boss") else 1.2)
	Snd.at("shield_break" if held else "gbreak", p, 1.0, 1.0 if held else 0.9)
	return true

func _die(u: Vector3, hard: float) -> void:
	hp = 0.0
	st = "dead"
	t = 0.0
	a = {}
	push += Vector3(sin(yaw), 0, cos(yaw)) * v * 0.8 + u * 1.2 * hard
	one = {"n": "death", "t": 0.0, "d": 1.05 if K.has("man") else 0.75}
	_voice(1.2 if K.has("man") else 1.1, 0.8 if K.has("man") else 0.85)
	_fall(Vector3(p.x - u.x, p.y, p.z - u.z), hard)
	if brain: brain.fell()
	Fight.killed(self)

## Struck by another than the hero: a raised shield holds as it does against him. "block", "hit" or "dead".
func taken(dmg: float, by: Foe, A := {}) -> String:
	if not alive: return "miss"
	var heavy: bool = A.has("heavy")
	if K.has("block") and Foes.behind(self, by.p):
		var u := Vector3(p.x - by.p.x, 0.0, p.z - by.p.z).normalized()
		_on_shield(u, 1.6 if heavy else 1.0)
		if A.has("bash") or heavy and rng.randf() < 0.4:      # now and then it is beaten aside
			up = 0.0
			no_up = Foes.WAYS.no_guard * 0.6
			stagger(0.5)
		return "block"
	return "dead" if hurt(dmg, by.p, 1.5 if heavy else 0.9) == "dead" else "hit"

## Those who fight the same man as it does.
func crowd() -> Array: return brain.crowd() if brain else Beasts.list

func _fall(from: Vector3, hard: float) -> void:
	if fig == null: return
	fig.die(from, hard, push * 0.55)
	if fig.fall: push = Vector3.ZERO

## Laid out by the cudgel.
func lay(from: Vector3) -> void:
	var u := Vector3(p.x - from.x, 0.0, p.z - from.z).normalized()
	laid_out = true
	by_him = true
	blow = {"x": u.x, "z": u.z, "k": 0.5}
	push = u * 2.0
	hp = 0.0
	st = "dead"
	t = 0.0
	a = {}
	one = {"n": "death", "t": 0.0, "d": 0.75}
	Bits.burst("dust", p + Vector3(0, 0.3, 0), 6)
	_fall(from, 0.5)
	Fight.killed(self)

# ---------------------------------------------------------------- one frame

var _dt := 0.0

## A man further off, with nobody at him, thinks and picks his steps some twenty to forty times a second and not every picture; between two of them he goes on as he went, so that nothing of him jerks.
## Of fifty in a town half are such (Robin, 2026-12-29: "its slightly laggy"). Counted in time and not in pictures: when these are slow he misses none.
## So does what grazes far off (`paced`): until 2026-12-31 it stood still in the pictures between and was then set on by all of it at once.
var _pic := 0.0                ## this picture's own time, whatever he makes up for
var _late_t := 0.0
var _at_v := Vector3.ZERO      ## how he went in his last step, and how he was turning
var _turns := 0.0
var _true_p := Vector3.INF
var _slid_p := Vector3.INF
var _slip := Vector3.ZERO      ## so far beside where he is he is still drawn: a step that went otherwise than he had glided is made good in a tenth of a second and not at once
var _slip_a := 0.0             ## the same of the way he faces,
var _on_a := 0.0               ## and so far he has turned on since that step (only as he is seen: `yaw` is what the rules know)
var _seen_p := Vector3.INF
var _seen_a := 0.0
var _faced := 0.0
var _every := 0.0              ## (paced) seconds from one of its steps to the next
var _share := 0.92 + 0.16 * fposmod(get_instance_id() * 0.618, 1.0)      ## not all of them in the same picture

func _glides(dt: float) -> bool:
	_late_t += dt
	if not alive or held or d < 16.0 or not K.has("man") or not (st == "close" or st == "graze"): return false
	var at_it: bool = him != null and him != Main.it.hero and td < 7.0      # he has one of the others before him: between their blows only, and shorter
	if at_it and d < 20.0: return false
	if push != Vector3.ZERO or open > 0.0 or flash > 0.0 or dazed > 0.0 or fire > 0.0 or hop > 0.0 or sq > 0.01 or not one.is_empty(): return false
	if _late_t >= (0.024 if d < 26.0 or at_it else 0.036 if d < 45.0 else 0.050) * (0.85 + 0.03 * (get_instance_id() % 11)): return false      # not all of them in the same picture
	_coast(dt)
	return true

func tick(dt: float) -> void:
	_pic = dt
	if brain:
		if _glides(dt): return
		dt = _late_t
		_late_t = 0.0
		_stride(dt)
		return
	_every = Glide.eased(_every, 0.0, dt)      # it was at peace, far off
	_late_t = 0.0
	yaw += _on_a
	_on_a = 0.0
	_tick(dt)

## What is far off and at peace: so many seconds from one step to the next, and it goes on between them.
func paced(want: float, dt: float) -> void:
	_pic = dt
	_every = Glide.eased(_every, want, dt)
	_late_t += dt
	if _late_t + dt * 0.5 < _every * _share:
		_coast(dt)
		return
	dt = minf(_late_t, 0.1)
	_late_t = 0.0
	_stride(dt)

## A picture between two of his steps: on as he went, and turning as he turned.
func _coast(dt: float) -> void:
	if p != _slid_p: _true_p = p      # the first of these since his last step, or somebody has set him elsewhere
	p += _at_v * dt
	_slid_p = p
	_on_a += _turns * dt
	if not visible or fig == null: return
	if _at_v != Vector3.ZERO or _slip != Vector3.ZERO: position = Vector3(p.x + _slip.x, position.y + _at_v.y * dt, p.z + _slip.z)
	_settle(dt)
	if K.has("man"):
		_show_man(dt)
		return
	var to := yaw + _on_a + _slip_a
	if absf(to - _faced) > 1e-4: basis = Basis(Vector3.UP, to - _faced) * basis
	_faced = to
	if fig.glide: fig.glide.on(dt)

## A step of his own, for all the time since the last one.
func _stride(dt: float) -> void:
	var glid: bool = p == _slid_p      # and nobody has moved him meanwhile
	_seen_p = p + _at_v * _pic if glid else Vector3.INF
	_seen_a = yaw + _on_a + _turns * _pic
	if glid: p = _true_p
	_on_a = 0.0
	var from_ := p
	var faced := yaw
	_tick(dt)
	_seen_p = Vector3.INF
	if dt > 0.0:
		_at_v = (p - from_) / dt
		if _at_v.length_squared() > 64.0: _at_v = Vector3.ZERO      # set somewhere else, not gone there
		_turns = angle_difference(faced, yaw) / dt
		if absf(_turns) > 9.0 or not alive: _turns = 0.0

## What is left of being drawn beside where he is.
func _settle(dt: float) -> void:
	if _seen_p != Vector3.INF:
		_slip += Vector3(_seen_p.x - p.x, 0.0, _seen_p.z - p.z)
		if _slip.length_squared() > 0.16: _slip = Vector3.ZERO
		_slip_a += angle_difference(yaw, _seen_a)
		if absf(_slip_a) > 0.6: _slip_a = 0.0
		_seen_p = Vector3.INF
	elif _slip == Vector3.ZERO and _slip_a == 0.0: return
	var k := exp(-14.0 * dt)
	_slip = _slip * k if _slip.length_squared() > 0.00001 else Vector3.ZERO
	_slip_a = _slip_a * k if absf(_slip_a) > 0.001 else 0.0

func _tick(dt: float) -> void:
	_dt = dt
	var hero: Hero = Main.it.hero
	d = Vector2(hero.p.x - p.x, hero.p.z - p.z).length()
	him = brain.mark() if brain else hero
	if him == null: him = hero
	td = d if him == hero else Vector2(him.p.x - p.x, him.p.z - p.z).length()
	t -= dt
	open -= dt
	gave -= dt
	flash -= Fight.real   # the blink goes over also while the blow holds the time still
	grudge -= dt
	lets -= dt
	bal_t += dt
	hooked_t = maxf(0.0, hooked_t - dt)
	if bal_t > 1.5: bal = maxf(0.0, bal - 12.0 * dt)
	if glint > 0.0:
		glint -= dt
		if glint <= 0.0 and st == "wind": Edge.glint(tip(), a.has("heavy"))
	if st == "dead":
		if held:
			push = Vector3.ZERO
			_show(dt)
			return
		gone += dt
		_turn_ += 1
		if brain and gone > 4.0 and gone < 13.0 and fig.fall and fig.fall.asleep and not fig.fall.afloat and push == Vector3.ZERO and (_turn_ + get_instance_id()) % 12: return      # he lies where he fell
		fire = minf(fire, 1.8) - dt      # it burns out on the one it has killed
		if not keep and gone > (14.0 if K.has("man") else 420.0 if d < 60.0 else 240.0):
			Beasts.bury(self)
			return
	else:
		if fire > 0.0: _burning(dt)
		_stay(dt)
		var m: Array = _thinks(dt) if brain else Beasts.think(self, dt)   # [how fast, which way, how quickly it turns]
		if off:
			Beasts.gone(self)
			return
		var pace := 9.0
		if st == "strike": pace = 24.0
		elif m[0] > v: pace = 14.0 if st == "charge" else 26.0 if st == "gore" else 7.0 if K.has("atk") else 5.0
		v = Hero.toward(v, m[0], pace, dt)
		sv = Hero.toward(sv, side, 6.0, dt)
		if m[2] > 0.0: yaw += angle_difference(yaw, m[1]) * (1.0 - exp(-m[2] * dt))
	_go(dt)
	if alive: _settle(_pic)
	else:
		_slip = Vector3.ZERO
		_slip_a = 0.0
	_show(dt)

## Where it strikes with: the end of what a man holds, a beast's head.
func tip() -> Vector3:
	if fig == null: return p + Vector3(0, 1.4, 0)
	if K.has("man"):
		var g: Node3D = fig.grip.get("R")
		return g.global_transform * Vector3(0, 0.62, 0) if g else fig.bone("LeftHand").origin
	return fig.bone("head").origin

## How near the moment is at which a guard put up now would throw its blow back: 0 not yet, 1 now.
func ripe() -> float:
	if not alive or d > 7.0 or him is Foe: return 0.0
	var left := 9.0
	if (st == "wind" or st == "strike") and a and not a.has("shot"):
		# a beast strikes with its own body, and comes on until its jaws are there (Foes._strike)
		var way: float = Foes.comes(self) if K.has("man") else 0.0 if a.has("ring") or a.go <= 0.0 else clampf((d - K.len - 0.45) / a.go, 0.0, a.dur * (a.hit + 0.13))
		if st == "wind": left = t + maxf(a.dur * a.hit, way)
		elif not did and caught <= 0.0: left = maxf(t - a.dur * (1.0 - a.hit), way)
	elif st == "gore": left = maxf(0.0, t) + 0.10
	elif st == "bay" and d < 4.5: left = maxf(0.0, t) + maxf(0.0, d - 1.5) / 6.0
	elif st == "charge" and absf(angle_difference(yaw, atan2(him.p.x - p.x, him.p.z - p.z))) < 0.4: left = maxf(0.0, d - 1.3) / maxf(2.0, v)
	if left < -0.02: return 0.0
	var w: float = Fight.FEEL.parry_boss if K.has("boss") else Fight.FEEL.parry
	return 1.0 - smoothstep(w - 0.03, w + 0.20, left)

var _rim: MeshInstance3D       ## what he strikes with, while it glows

## The weapon warms and glows as the moment to parry comes (Robin, 2026-12-28: "a slight glow at their weapon when its optimal to parry").
func _show_ripe() -> void:
	var k := ripe()
	if k <= 0.0:
		if _rim and is_instance_valid(_rim): _rim.material_overlay = null
		_rim = null
		return
	var at: Vector3 = p + Vector3(sin(yaw), 0, cos(yaw)) * (K.len + 0.25) + Vector3(0, K.tall * 0.78, 0)
	if K.has("man"):
		var g: Node3D = fig.grip.get("arm") if a.has("bash") else fig.grip.get("R")
		for m in (g.get_children() if g else []):
			if m is MeshInstance3D and m.mesh:
				_rim = m
				m.material_overlay = Edge.rim()
				m.set_instance_shader_parameter("ripe", k * (0.3 if a.has("bash") else 1.0))      # a whole board of it would be a lamp, not a glow
				at = m.global_transform * Vector3(0, m.mesh.get_aabb().end.y * 0.86, 0) if not a.has("bash") else m.global_transform * m.mesh.get_aabb().get_center()
				break
	Edge.ripe(self, at, k)

## The two ends of the blade he strikes with, or nothing when it cannot hurt: from a little before the blow counts until it has gone by. A thrust leaves only the way of its point.
func cutting() -> Array:
	if not alive or st != "strike" or caught > 0.0 or a.is_empty() or a.has("shot") or a.has("bash") or not K.has("man"): return []
	var u: float = 1.0 - t / a.dur
	if u < a.hit - 0.08 / a.dur or u > a.hit + Foes.LATE + 0.03: return []
	var g: Node3D = fig.grip.get("R")
	if g == null: return []
	if _long <= 0.0:
		for m in g.get_children():
			if m is MeshInstance3D and m.mesh: _long = maxf(_long, m.mesh.get_aabb().end.y)
	var X := g.global_transform
	return [X * Vector3(0, _long * (0.97 if a.has("thrust") else 0.66), 0), X * Vector3(0, _long, 0)]

var _long := 0.0           ## how long what he holds is

var wade := 0.0            ## how deep the water is where it goes

const HOP := 0.55

func _go(dt: float) -> void:
	var f := Vector3(sin(yaw), 0, cos(yaw))
	var s := push
	if alive: s += f * v + Vector3(f.z, 0, -f.x) * sv
	push *= exp(-(6.0 if alive else 4.2) * dt)
	if push.length_squared() < 0.0004: push = Vector3.ZERO
	# a wolf after him, or a deer in flight, goes over a fence as he does
	var leaps: bool = alive and (hop > 0.0 or v > (3.4 if k == "deer" else 2.0) and not calm() and (k == "deer" or k == "wolf"))
	hop = maxf(0.0, hop - dt)
	if absf(s.x) + absf(s.z) > 0.02:
		var n := p + s * dt
		if st == "charge" and alive:   # head down: the snout is what meets it
			var front: Variant = _before_snout(n, f)
			if front != null:
				_crash(front, n)
				return
		var hit: Variant = null
		for q: Array in Things.near(n.x, n.z):
			var e := Vector2(n.x - q[0], n.z - q[1])
			var l := e.length()
			if l > q[2] + 0.45 or p.y > q[3] - 0.3 or p.y + K.tall < q[4]: continue
			e = e / l if l > 0.001 else Vector2(1, 0)
			n.x = q[0] + e.x * (q[2] + 0.46)
			n.z = q[1] + e.y * (q[2] + 0.46)
			if v > 5.0: hit = q
			elif side != 0.0 and rng.randf() < 0.1: way0 = -way0
		for q: Array in Beasts.walls_near(n.x, n.z):
			if p.y > q[5] - 0.2 or p.y + K.tall < q[6]: continue
			var c := Geometry2D.get_closest_point_to_segment(Vector2(n.x, n.z), Vector2(q[0], q[1]), Vector2(q[2], q[3]))
			var e := Vector2(n.x, n.z) - c
			var l := e.length()
			var wide := 0.5
			if q[4] > 1.0:      # a town's wall of stone: as thick as it is, and straight at its ends
				if c.distance_to(Vector2(q[0], q[1])) < 0.01 or c.distance_to(Vector2(q[2], q[3])) < 0.01: continue
				wide = q[4] + 0.35
			if leaps and l < 1.5 and q[5] - Land.height(c.x, c.y) < 1.25:
				if hop <= 0.0 and (c.x - p.x) * s.x + (c.y - p.z) * s.z > 0.0:
					hop = HOP
					hop_up = 1.05
				continue
			if l < wide:
				e = e / l if l > 0.001 else Vector2(1, 0)
				n.x = c.x + e.x * wide
				n.z = c.y + e.y * wide
				if v > 5.0: hit = q
		n = Beasts.keep_off(self, n)
		for q: Array in Beasts.walls_near(p.x, p.z):      # shoved or thrown, never through one: his body lay in the rock of the cave
			if q[5] - p.y < (1.45 if leaps else 1.2) or p.y + K.tall < q[6] or not Things.through(p.x, p.z, n.x, n.z, q): continue
			n.x = p.x
			n.z = p.z
			break
		if hit != null and alive: _ran_into(hit, n, dt)
		p.x = n.x
		p.z = n.z
	if brain and p.x == _stood.x and p.z == _stood.z and _stood_n < 20: _stood_n += 1      # he stands where he stood
	elif brain:
		_stood_n = get_instance_id() % 7
		_stood = p
		_stood.y = brain.floor_at(p)
	p.y = _stood.y if brain else Cave.stands(p.x, p.z) if cave and p.x > Land.UNDER else Frost.bed(p.x, p.z)
	_apart()
	var q := absf(v) + absf(sv)
	if alive and q > 0.3 and d < 40.0:
		_paces += q * dt
		if _paces > 1.2:
			_paces = 0.0
			if not Rime.on: Bits.it.step(p.x, p.z, yaw, 1.0, q)      # his tracks in the north: rime.gd

const DAZED := 1.5         ## a boar that has run its head into a tree or a stone stands so long, not knowing where it is

## Running, it meets a tree, a stone or a wall.
func _ran_into(what: Array, n: Vector3, dt: float) -> void:
	if st == "charge":
		if Vector2(n.x - p.x, n.z - p.z).length() / (v * dt + 1e-6) < 0.55: _crash(what, n)
	elif st == "flee": want = yaw + (0.9 if rng.randf() < 0.5 else -0.9)

const SNOUT := 0.92        ## so far before a boar's middle its snout is

## The trunk, the stone or the wall its snout is at, or null.
func _before_snout(n: Vector3, f: Vector3) -> Variant:
	var tip_ := Vector2(n.x, n.z) + Vector2(f.x, f.z) * SNOUT
	for q: Array in Things.near(tip_.x, tip_.y):
		if p.y < q[3] - 0.4 and p.y + 0.6 > q[4] and tip_.distance_to(Vector2(q[0], q[1])) < q[2] + 0.14: return q
	for q: Array in Beasts.walls_near(tip_.x, tip_.y):
		if p.y > q[5] - 0.4 or p.y + 0.6 < q[6]: continue
		if tip_.distance_to(Geometry2D.get_closest_point_to_segment(tip_, Vector2(q[0], q[1]), Vector2(q[2], q[3]))) < 0.16: return q
	return null

func _crash(what: Array, n: Vector3) -> void:
	stagger(DAZED)
	one = {"n": "hit", "t": 0.0, "d": 0.75}
	open = DAZED
	dazed = DAZED
	push = Vector3(-sin(yaw), 0, -cos(yaw)) * 2.6
	_rock_v += Vector2(2.6, 3.2 * (1.0 if rng.randf() < 0.5 else -1.0))
	sq = 1.0
	var at := Vector3(n.x + sin(yaw) * SNOUT, p.y + 0.5, n.z + cos(yaw) * SNOUT)
	var back := -Vector3(sin(yaw), 0, cos(yaw))
	var tree := Gather.bump(what, yaw)      # the trunk shivers, and a few leaves come down
	var name_ := String(what[5]).to_lower() if what.size() > 5 and what[5] is String else ""      # a post or a wall of a house has no name
	if not tree and ["rock", "stone", "boulder", "crag", "cliff"].any(func(w: String) -> bool: return name_.contains(w)):
		Bits.burst("stone", at, 16, 0.5, 1.1, back)
		Snd.at("rock", p, 0.8, 0.7)
	else:
		Bits.burst("chip", at, 12, 0.5, 1.1, back)
		if tree and not Gather.around(what[0], what[1], 0.4).any(func(g: Dictionary) -> bool: return g.k == "tree" and g.sp in ["pine", "oldPine"]):
			Bits.burst("shaken", Vector3(what[0], p.y + 3.4, what[1]), 14, 3.6)
	Bits.cloud(Vector3(n.x, p.y, n.z), Vector3.ZERO, 1.1)
	Snd.at("trunkhit" if tree else "thud", p, 1.2, 1.0 if tree else 0.75)
	Snd.at("boar", p, 0.6, 1.35)
	if d < 9.0: Fight.hold(0.05)

## He and a beast do not stand in one another.
func _apart() -> void:
	if d > 1.8 or not alive or st == "charge": return
	var h: Hero = Main.it.hero
	if h.down or not h.dash.is_empty() or h.fixed: return
	var e := Vector2(h.p.x - p.x, h.p.z - p.z)
	var gap: float = K.r + 0.40 - e.length()
	if gap <= 0.0 or absf(h.p.y - p.y) > 1.4: return
	e = e.normalized() if e.length() > 0.001 else Vector2(1, 0)
	if brain and brain.shoved(e, gap): return      # his own men never hold him
	var mine := 0.25 if K.has("boss") else 0.95 if team else 0.6
	p.x -= e.x * gap * mine
	p.z -= e.y * gap * mine
	h.p.x += e.x * gap * (1.0 - mine)
	h.p.z += e.y * gap * (1.0 - mine)

# ---------------------------------------------------------------- how it is seen

func _show(dt: float) -> void:
	_drawn = Hero.toward(_drawn, p.y, 16.0, dt)
	if held:
		if fig and fig.fall:
			if fig.fall.on_him or fig.fall.on: fig.fall.tick(dt)      # over his shoulders, or on a table (src/borne.gd)
			else: fig.fall.end()
		return
	if fig and fig.fall: p = Vector3(fig.fall.place().x, Frost.bed(fig.fall.place().x, fig.fall.place().z), fig.fall.place().z)
	var far := 110.0 if K.has("tame") else 170.0
	visible = d < far
	if not visible or fig == null:
		if _flames: _put_out()
		return
	var n := Land.normal(p.x, p.z) if not K.has("man") or not alive else Vector3.UP
	if alive: _pit = Hero.toward(_pit, asin(clampf(n.x * sin(yaw) + n.z * cos(yaw), -0.5, 0.5)) if not K.has("man") else 0.0, 6.0, dt)
	# struck, it rocks and comes to rest
	var h := minf(dt, 0.02)
	_rock_v += (-_rock * 210.0 - _rock_v * 13.0) * h
	_rock += _rock_v * h
	if brain and alive and K.has("man") and dazed <= 0.0 and sq <= 0.0 and (Fight.pause <= 0.0 or flash <= 0.0):      # a man upright: laid down at once, and only when he has moved; fifty of them were told four times a frame where they are
		var T := Transform3D(Basis.from_euler(Vector3((_pit + _rock.x) * 0.6, yaw, _rock.y * 0.6)) * size, Vector3(p.x + _slip.x, _drawn + (sin(PI * hop / HOP) * hop_up if hop > 0.0 else 0.0), p.z + _slip.z))
		if transform != T: transform = T
		fig.flash(Fight.FEEL.blink * clampf(flash / 0.05, 0.0, 1.0))
		_show_man(dt)
		_show_ripe()
		_show_fire(dt)
		return
	position = Vector3(p.x + _slip.x, _drawn + (sin(PI * hop / HOP) * hop_up if hop > 0.0 else 0.0), p.z + _slip.z)
	_faced = yaw + _slip_a
	if alive or K.has("man") and not fig.fall: basis = Basis.from_euler(Vector3(_pit + _rock.x * (0.6 if K.has("man") else 1.0), _faced, _rock.y * (0.6 if K.has("man") else 1.0)))
	if not alive and fig.fall == null:   # it comes to lie as the ground slopes
		_flat = minf(1.0, _flat + dt * 1.6)
		basis = Basis(Quaternion.IDENTITY.slerp(Quaternion(Vector3.UP, n), smoothstep(0.3, 1.0, _flat))) * Basis(Vector3.UP, yaw)
	if dazed > 0.0:
		dazed = dazed - dt if alive else 0.0
		var u := minf(1.0, dazed / 0.5)
		basis *= Basis.from_euler(Vector3(0.05 * sin(dazed * 9.0), 0.16 * sin(dazed * 5.5), 0.11 * sin(dazed * 7.0)) * u)
	# held in a blow's grip an instant it shivers along the way it was struck: the body, never the picture
	if Fight.pause > 0.0 and flash > 0.0 and blow: position += Vector3(blow.x, 0, blow.z) * Fight.FEEL.shiver * (1.0 if Engine.get_process_frames() % 4 < 2 else -1.0)
	if sq > 0.0:
		sq = sq * exp(-13.0 * dt) if sq > 0.01 else 0.0
		scale = Vector3(1.0 + 0.07 * sq, 1.0 - 0.11 * sq, 1.0 + 0.07 * sq) * size
	else: scale = Vector3.ONE * size
	fig.flash(Fight.FEEL.blink * clampf(flash / 0.05, 0.0, 1.0))
	if not alive and push.length() > 1.2 and rng.randf() < dt * 22.0: Bits.burst("dust", p + Vector3(0, 0.08, 0), 2)
	if K.has("man"): _show_man(dt)
	else: _show_beast(dt)
	_show_ripe()
	_show_fire(dt)

## A movement of the whole body put at a place in it.
func _at(layer: Fig.Layer, n: String, u: float, dt: float, quick: float) -> void:
	layer.mix(n, 0.0, dt, quick)
	var x2 := layer.act(n)
	if x2: x2.set_part(clampf(u, 0.0, 0.999))

# In a raid fifty men are awake at once, and each cost a third of a millisecond a frame (2026-12-29, Vesterborg with twelve fellows: 14 ms). Who stands further off thinks every second or third frame,
# each in his turn, and is posed some ten to thirty times a second; where he is, how he is turned and how far his limbs are on the way from pose to pose is new in every one (src/glide.gd).
var _turn_ := 0
var _unthought := 0.0
var _unshown := 0.0
var _limbs := 0.0                  ## seconds from one of his poses to the next
var _was_out := true
var _st_was := ""
var _one_was: Dictionary = {}
var _stood := Vector3.INF          ## where he stood when his ground was last asked for
var _stood_n := 0
var _meant: Array = [0.0, 0.0, 0.0]

func _thinks(dt: float) -> Array:
	_turn_ += 1
	_unthought += dt
	if d > 11.0 and td > 4.5 and (st == "graze" or st == "close") and _turn_ % 2: return _meant
	_meant = brain.think(_unthought)
	_unthought = 0.0
	return _meant

## A man's body is src/man.gd's: it reads what he is about here.
## How often he is posed goes by the clock, not by the frame: a card that draws two hundred pictures a second does not need two hundred poses of a man at thirty metres. Each is made for the moment the
## next is due, his blow as far on as it will be then, and he glides from the one to the other; when he begins something else he has a new one at once.
func _show_man(dt: float) -> void:
	var pic := _pic
	_unshown += pic
	if _unshown + pic * 0.5 < _limbs * _share and st == _st_was and is_same(one, _one_was) and fig.man and not fig.fall:
		if not _was_out or not fig.seen():
			fig.man.glide(pic, position, yaw + _on_a + _slip_a)
			return
	var want := 0.0
	var out := false
	if alive and brain:
		var crowd := Beasts.list.size() > 24
		var idles: bool = crowd and absf(v) + absf(sv) < 0.3 and (st == "close" or st == "graze") and one.is_empty() and push == Vector3.ZERO and (td > 6.0 or him == null)      # his fellows about him, standing
		if (idles or d > (6.0 if crowd else 11.0)) and not (td < 6.0 and him is Hero and st != "close"):
			var busy := st == "strike" or st == "wind"
			if d < 26.0: want = 0.032 if busy else 0.060 if idles or d > 14.0 else 0.046
			else: want = 0.100 if d > 45.0 else 0.045 if busy else 0.075
			out = d > 9.0 and not fig.seen()
			if out: want = 0.16
		elif crowd: want = 0.016      # at blows with the hero, or right beside him: sixty times a second, and between them they glide as well
	elif alive and calm(): want = Glide.every(Glide.far(fig, position))
	dt = _unshown
	_limbs = want if out or _was_out else Glide.eased(_limbs, want, dt)
	var lead := 0.0 if out else _limbs * _share
	_was_out = out
	_st_was = st
	_carried(dt)
	if one:
		one.t += dt
		if one.t >= one.d and one.n != "death": one = {}
	_one_was = one
	_unshown = 0.0
	if fig.fall: fig.fall.tick(dt)
	elif lead <= 0.0: Man.fighter(self, dt, him, _floor())
	else:
		Man.of(fig).paces(lead, pic, position, yaw + _on_a + _slip_a)
		t -= lead
		if one: one.t += lead
		Man.fighter(self, dt, him, _floor())
		t += lead
		if one: one.t -= lead
	if st == "strike" and cutting(): Edge.cut_by(self)

func _show_beast(dt: float) -> void:
	var L := fig.low
	var S := Vector2(v, sv).length()
	if one:
		one.t += dt
		_at(L, one.n, one.t / one.d, dt, 20.0)
		if one.t >= one.d and one.n != "death": one = {}
	elif a and (st == "wind" or st == "strike"): _show_blow(L, dt)
	elif st == "warn" or st == "gore" and t > 0.0: _at(L, "windup", 1.0 - t / wt, dt, 12.0)
	else:
		var n := "idle"
		# without a trot of its own (boar, deer, bear) a slow run: a walk at that speed has legs that whirl. The bear comes and goes round him at 2.3; nothing gallops backwards
		if v > -0.1 and S > (K.pace[1] * 0.45 if K.has("tame") else K.trot * 1.15 if fig.has_clip("trot") else 2.4 if K.has("boss") else 2.0): n = "gallop" if S > 4.4 and fig.has_clip("gallop") else "run"      # the boar at one: a longer stride
		elif S > 2.0 and fig.has_clip("trot"): n = "trot"
		elif S > 0.12: n = "walk"
		if n == "idle":
			if wary > 0.0 and fig.has_clip("alert"): n = "alert"
			elif st == "graze" and eats: n = "peck" if fig.has_clip("peck") else "graze" if fig.has_clip("graze") else n
			L.mix(n, 0.9, dt, 8.0)
		else: _gait(L, n, -S if v < -0.1 else S, dt)
	L.advance(dt)
	_pose()

## Its steps share one clock, so that it changes pace on the same foot, and keep up with the ground (src/paws.gd).
func _gait(L: Fig.Layer, n: String, speed: float, dt: float) -> void:
	L.mix(n, 0.0, dt, 9.0)
	Paws.of(fig).gait(n, speed, dt)

func _show_blow(L: Fig.Layer, dt: float) -> void:
	var wind := st == "wind"
	var u: float = minf(1.0, 1.0 - t / wt) if wind else minf(1.0, 1.0 - t / a.dur)
	# a long rush is run, not slid; the paw comes at the end of it
	var run: float = a.hit * a.get("gal", 0.0)
	if not wind and u < run:
		_gait(L, "run", v, dt)
		return
	if wind:
		var n: String = a.w if fig.has_clip(a.w) else "windup"
		_at(L, n, u, dt, 12.0)
	else:
		var m: float = a.at
		_at(L, a.n if fig.has_clip(a.n) else "attack", m * (u - run) / (a.hit - run) if u < a.hit else m + (1.0 - m) * (u - a.hit) / (1.0 - a.hit), dt, 26.0)

## What its feet stand on: the ice where it is on it, else the ground, which they find themselves.
func _floor() -> Callable:
	if brain: return brain.under if p.y > Land.height(p.x, p.z) + 0.02 else Callable()
	return Frost.bed if p.y > Land.height(p.x, p.z) + 0.05 else Callable()

func _pose() -> void:
	if fig.fall:
		fig.fall.tick(_dt)
		if fig.paws: fig.paws.flat(_dt)
		return
	var G := fig.glide
	if not fig.seen():
		if fig.paws: fig.paws.loose()
		if G: G.there()
		return
	if _every > 0.0 and G == null:
		G = Glide.new(fig)
		fig.glide = G
	if _every > 0.0: G.from_here()
	fig.sample()
	Paws.beast(self, _dt, Main.it.hero, _floor())
	fig.write()
	if _every > 0.0: G.to_here(_every * _share, _pic)
	elif G: G.there()

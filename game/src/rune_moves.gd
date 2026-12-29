class_name RuneMoves
extends RefCounted
## The runes of the four moves: the heavy blow, the guard's blow, the dash, the shot and the throw (the list and the numbers: Runes.DEF).
## Each drinks the blood he draws (Play.S.blood, 0 to 1 for each place); full, the next such move is the rune's. fight.gd asks here in one line at each move: heavy(), guard(), dash(), shot(); what is not
## possible where he stands (no water, no foe in reach, nothing steep) is said no to, he does the common move, and the blood is kept.
## A longer move (a rush, a glide, a slide) is `_run`: a step of its own every frame before the hero's, until it says that it is over.

const RUNS_FULL := 70.0         ## the dash's rune also fills by the way he runs, so many metres (mine)

static var unseen := 0.0        ## he is a shade, and no eye finds him, for so long
static var _later := []         ## [{t, f, one, no}]
static var _run := {}           ## {id, t, step, end}
static var _pins := []          ## [{b, p, t}]
static var _again := false      ## the hare may leap once more before he lands
static var _shade: ShaderMaterial
static var _shaded := []
static var _wings: Node3D
static var _away := false       ## his shield is in the air

static func start() -> void:
	unseen = 0.0
	_later = []
	_run = {}
	_pins = []
	_again = false
	_shade = null
	_shaded = []
	_wings = null
	RuneRoad.start()
	_away = false

static func him() -> Hero: return Main.it.hero
static func _chest(b: Foe) -> Vector3: return b.p + Vector3(0, b.K.tall * 0.62, 0)
## Too great for him to carry, hook or throw: the Old Man, and every troll.
static func _boss(b: Foe) -> bool: return b.K.has("boss") or b.K.has("troll")
static func _dir(yaw: float) -> Vector3: return Vector3(sin(yaw), 0, cos(yaw))

## How hard his runes strike with what he has in his hand: 1 with the plain axe or sword.
static func might() -> float:
	return clampf(Fight.arm(Fight.in_hand()).d * Fight.item(Fight.in_hand()).get("pw", 1.0) / 9.0, 0.7, 2.4)

## Whom he may harm, so near a place.
static func foes(at: Vector3, r: float, high := 2.2) -> Array[Foe]:
	var l: Array[Foe] = []
	for b: Foe in Beasts.list:
		if not b.alive or b.team or b.wait > 0.0 or b.K.has("tame") or absf(b.p.y - at.y) > high: continue
		if Vector2(b.p.x - at.x, b.p.z - at.z).length() - b.K.r < r: l.append(b)
	return l

## The one nearest to the way he looks (from his own feet, or as the picture's middle has it, whichever is nearer), so far off at the most and in plain sight.
static func looked(far: float, wide := 0.45, not_: Array = []) -> Foe:
	var h := him()
	var c: Transform3D = Main.it.cam.global_transform
	var best: Foe = null
	var m := 1e9
	for b in foes(h.p, far, 9.0):
		if b in not_: continue
		var a := minf(absf(angle_difference(Main.it.view.yaw, atan2(b.p.x - h.p.x, b.p.z - h.p.z))), absf(angle_difference(atan2(-c.basis.z.x, -c.basis.z.z), atan2(b.p.x - c.origin.x, b.p.z - c.origin.z))))
		if a > wide + (0.7 if b.d < 2.5 else 0.0) or not clear(h.p + Vector3(0, 1.4, 0), _chest(b)): continue
		if a * 26.0 + b.d < m:
			m = a * 26.0 + b.d
			best = b
	return best

## Harm done by a rune itself. The marks it bites on make it half as much again; it never fills a move. "sly" in o: a raised shield stops it.
static func hurt(b: Foe, d: float, from: Vector3, hard: float, id: String, o := {}) -> String:
	for m: String in Runes.DEF[id].get("bites", []): if RuneMarks.has(b, m): d *= 1.5
	var way := {"him": true, "rune": id}
	way.merge(o)
	var was := b.hp
	var how := b.hurt(d * randf_range(0.94, 1.06), from, hard, way)
	Fight.stat.dealt = Fight.stat.get("dealt", 0.0) + maxf(0.0, was - maxf(0.0, b.hp))
	if how == "held": Edge.strike(_chest(b), 0.0)
	return how

## A blow of his has found its mark (Foe.hurt asks, before the harm is taken): how hard it is.
static func strikes(b: Foe, dmg: float, o: Dictionary) -> float:
	if o.has("rune"): return dmg
	for place: String in Runes.MOVES: fill(place)
	if unseen > 0.0:
		dmg *= 1.0 if b.calm() else 1.7      # (one that knows nothing is struck so much harder already)
		if RuneMarks.has(b, "bleeding") or RuneMarks.has(b, "afraid"): dmg *= 1.5
		if Runes.step("shadow") > 1 and RuneMarks.has(b, "bleeding") and not _boss(b): dmg = maxf(dmg, b.hp + 1.0)
		RuneFx.sound("shadow", b.p, [["cut", 1.2, 0.8], ["big", 0.9, 0.8]])
		Bits.burst("blood", _chest(b), 16, 0.1, 1.3)
		seen()
	return RuneGifts.strikes(b, dmg, o)

# ---------------------------------------------------------------- the blood

static func blood(place: String) -> float: return float(Play.S.blood.get(place, 0.0))

static func fill(place: String, n := 1.0) -> void:
	var id := Runes.in_place(place)
	if id == "": return
	var was := blood(place)
	if was >= 1.0: return
	Play.S.blood[place] = minf(1.0, was + n / float(Runes.DEF[id].fill))
	if Play.S.blood[place] >= 1.0: Snd.say(Fight._either("rune_ready", "rise"), 0.5, 1.0 if Snd.it and Snd.it._entry("sounds", "rune_ready") else 1.8)

## The rune whose turn it is at this move, "" if there is none or it has not drunk enough.
static func ready(place: String) -> String:
	return Runes.in_place(place) if blood(place) >= 1.0 else ""

static func _spend(place: String) -> void:
	Play.S.blood[place] = 0.0
	Runes.used(Runes.in_place(place))
	Snd.say(Fight._either("rune_go", "gleam"), 0.7)

# ---------------------------------------------------------------- once a frame, before the hero's own

static func soon(t: float, f: Callable, one: Variant = null, no := Callable()) -> void:
	_later.append({"t": t, "f": f, "one": one, "no": no})

static func _begin(id: String, step: Callable, end := Callable()) -> void:
	stop()
	_run = {"id": id, "t": 0.0, "step": step, "end": end}

static func stop() -> void:
	if _run.is_empty(): return
	var q := _run
	_run = {}
	if q.end.is_valid(): q.end.call()

static func running(id := "") -> bool: return not _run.is_empty() and (id == "" or _run.id == id)

static func tick(dt: float) -> void:
	var h := him()
	for q: Dictionary in _later.duplicate():
		q.t -= dt
		if q.one != null and not is_same(q.one, h.one):      # the blow it belongs to never came
			_later.erase(q)
			if q.no.is_valid(): q.no.call()
		elif q.t <= 0.0:
			_later.erase(q)
			q.f.call()
	if not _run.is_empty() and dt > 0.0:
		_run.t += dt
		if h.down or h.fixed != null or h.heavy or h.is_("hurt") and not _run.id in ["raven", "north"] or not _run.step.call(h, dt): stop()
	if unseen > 0.0:
		unseen -= dt
		if unseen <= 0.0 or h.down: seen()
	_shade_on(dt)
	for i in range(_pins.size() - 1, -1, -1):
		var q: Dictionary = _pins[i]
		q.t -= dt
		if not is_instance_valid(q.b) or not q.b.alive or q.t <= 0.0:
			_pins.remove_at(i)
			continue
		q.b.p = Vector3(q.p.x, q.b.p.y, q.p.z)
		q.b.push = Vector3.ZERO
		q.b.v = 0.0
		q.b.hop = 0.0
		if randf() < dt * 2.0: q.b._rock_v += Vector2(randf_range(-1.5, 1.5), randf_range(-1.5, 1.5))
	if h.ground or h.swim: _again = false
	if h.ground and h.speed > Hero.RUNS and h.dash.is_empty() and not RuneRoad.on(): fill("dash", h.speed * dt / RUNS_FULL * float(Runes.DEF[Runes.in_place("dash")].fill) if Runes.in_place("dash") else 0.0)
	RuneFx.tick(dt)
	RuneGifts.tick(dt)

# ---------------------------------------------------------------- the heavy blow

## Whether the button held winds up a heavy blow with this in his hand: with the blades always, with anything else when its rune is ready.
static func winds(k: String) -> bool:
	return k in Fight.HELD or ready("heavy") != "" and not k in Arms.SHOOTS and k != "throw"

## The heavy blow has just begun (Fight._heavy).
static func heavy() -> void:
	var id := ready("heavy")
	if id == "": return
	_spend("heavy")
	var h := him()
	var o: Dictionary = h.one
	var t: float = o.dur * o.hit
	var back := func() -> void: Play.S.blood.heavy = 1.0      # he was struck, or let it go: the blood is still there
	match id:
		"stoneBiter": soon(t, _bites_stone, o, back)
		"reaper": soon(t, _reaps, o, back)
		"thor":
			soon(maxf(0.0, t - Bolt.LEAD), _calls_down, o)      # (the light feels its way down first)
			soon(t, _thunders, o, back)
		"whirl": _whirls()
		"hawk": _stoops()

static func _aimed_yaw() -> float:
	var h := him()
	var b: Variant = h.one.get("foe")
	return atan2(b.p.x - h.p.x, b.p.z - h.p.z) if b != null and is_instance_valid(b) else h.yaw

## The Stone-biter: rock breaks up in a line before him, one stone after another, over whatever ground there is.
static func _bites_stone() -> void:
	var h := him()
	var u := _dir(_aimed_yaw())
	var long: float = Runes.num("stoneBiter", "long")
	var met: Array[Foe] = []
	var d := Runes.num("stoneBiter", "d") * might()
	var yaw := atan2(u.x, u.z)
	var from := h.p
	RuneFx.sound("stoneBiter", h.p + u, [["rock", 1.5, 0.6], ["thud", 1.4, 0.6]])
	Fight.hold(0.10)
	RuneFx.quake(_on_ground(h.p + u * 1.2), 1.3)
	var last := h.p.y
	var n := int(long / 0.78)
	for i in n:
		var far := 1.25 + i * 0.78
		var q := _on_ground(from + u * far + Vector3(u.z, 0, -u.x) * randf_range(-0.22, 0.22))
		if absf(q.y - last) > 1.3 or q.y < Sea.over(q.x, q.z, q.y) - 0.5:      # a drop, a wall of rock, the sea: there it ends
			if q.y < Sea.over(q.x, q.z, q.y) - 0.5: soon(far / 17.0, func() -> void: Bits.splash(q.x, q.z, 1.3))
			break
		last = q.y
		var tall := lerpf(0.85, 1.75, float(i) / n) * randf_range(0.85, 1.15) * (1.25 if i == n - 1 else 1.0)
		soon(far / 17.0, func() -> void:
			RuneFx.rock(q, yaw, tall)
			if i % 3 == 0: Snd.at("rock", q, 0.8, randf_range(0.7, 0.95))
			for b in foes(q, 0.85):
				if b in met: continue
				met.append(b)
				var was := RuneMarks.has(b, "dazed")
				if hurt(b, d, from, 1.8, "stoneBiter") == "": continue
				Edge.strike(_chest(b), 0.8)
				Fight.hold(0.05)
				b.push += u * (1.0 if _boss(b) else 3.5)
				if _boss(b) or not b.alive: continue
				b.hop = Foe.HOP
				b.hop_up = 0.55
				b.stagger(0.9)
				if was and Runes.step("stoneBiter") > 1:
					b.hop_up = 1.9
					b.stagger(1.9)
					b.open = maxf(b.open, 1.9))

static func _on_ground(q: Vector3) -> Vector3: return Vector3(q.x, RuneFx.ground(q.x, q.z, q.y), q.z)

## The Reaper's wind: the blow goes on by itself, along the ground as it lies.
static func _reaps() -> void:
	var h := him()
	var yaw := _aimed_yaw()
	var u := _dir(yaw)
	var long: float = Runes.num("reaper", "long")
	var home: bool = Runes.step("reaper") > 1
	var d := Runes.num("reaper", "d") * might()
	var m := RuneFx.wind(1.30, 2.05, 2.3)
	var S := {"far": 0.9, "met": [], "back": false, "from": h.p, "over": false, "y": h.p.y}
	RuneFx.sound("reaper", h.p + u, [["swish_great", 1.6, 1.15], ["gust", 1.0, 1.3]])
	var tilt := Fight._along.y
	RuneFx.add(m, 6.0, func(n: Node3D, _u: float, dt: float) -> void:
		if S.over: return
		S.far += (-13.0 if S.back else 13.0) * dt
		if S.back: S.from = him().p - u * 0.0
		var at: Vector3 = S.from + u * S.far
		var g := RuneFx.ground(at.x, at.z, S.y)
		g = maxf(g, Sea.over(at.x, at.z, g))
		var stopped: bool = g > S.y + 1.6 or not S.back and _walled(Vector3(at.x, g + 1.1, at.z), u, 13.0 * dt)
		S.y = lerpf(S.y, g, 1.0 - exp(-14.0 * dt))
		at.y = S.y + 1.05
		var left: float = 1.0 - S.far / long
		n.global_transform = Transform3D(Basis(Vector3.UP, yaw + (PI if S.back else 0.0)) * Basis(Vector3.FORWARD, 0.42 if tilt > 0.0 else -0.42), at - u * (1.2 if not S.back else -1.2))
		RuneFx.draw(n, 1.2, -0.2, clampf(left * 4.0, 0.0, 1.0) if not S.back else clampf(S.far / 2.0, 0.0, 1.0))
		if randf() < dt * 30.0: Bits.burst("leaf" if Bits.KINDS.has("leaf") else "dust", at + Vector3(randf_range(-1, 1), -0.8, randf_range(-1, 1)), 1, 0.3, 0.8, u * 3.0)
		for b in foes(at, 1.35):
			if b in S.met: continue
			S.met.append(b)
			var burns := RuneMarks.has(b, "burning")
			if hurt(b, d, at - u * 2.0, 1.4, "reaper", {"sly": true, "along": Vector3(u.z, 0, -u.x)}) == "held": continue
			Edge.gash(_chest(b), Vector3(u.z, tilt, -u.x), 0.8)
			Snd.at("hit", b.p, 0.9)
			RuneMarks.lay(b, "bleeding")
			if burns: b.burn(8.0)      # the wind fans it
		if stopped or left <= 0.0 or S.back and S.far < 0.8:
			if home and not S.back and not stopped:
				S.back = true
				S.met = []
			else:
				S.over = true
				n.visible = false)

## Whether what stands there is more than a twig or a rail: a wind goes past those.
static func _walled(at: Vector3, u: Vector3, step: float) -> bool:
	var s := Flight.hits(at - u * step, at)
	if s.is_empty() or s.what == "ground": return false
	for w: Array in Things.near(at.x, at.z):
		if Vector2(w[0] - at.x, w[1] - at.z).length() < w[2] + 0.1: return w[2] > 0.6
	return true

## Thor's blow: lightning on the one he struck, and from him to those beside him. Under a roof or in the rock it comes off his own blade.
static func _thor_at() -> Foe:
	var foe: Variant = him().one.get("foe")
	return looked(5.0, 0.8) if foe == null or not is_instance_valid(foe) or not foe.alive or foe.d > 5.0 else foe

static func _covered(p: Vector3) -> bool: return Cave.inside() or Houses.room_at(p.x, p.z) != null

static func _calls_down() -> void:
	var h := him()
	if _covered(h.p): return
	var foe := _thor_at()
	var at := _on_ground(h.p + _dir(h.yaw) * 2.0) if foe == null else foe.p + Vector3(0, foe.K.tall * 0.8, 0)
	Bolt.strike(at + Vector3(randf_range(-4.0, 4.0), 38.0, randf_range(-4.0, 4.0)), at, 0.62, {"burn": foe == null, "flash": 0.45, "ground": false, "wide": 0.34})

static func _thunders() -> void:
	var h := him()
	var foe := _thor_at()
	var at := _on_ground(h.p + _dir(h.yaw) * 2.0)
	if foe != null: at = foe.p
	if _covered(h.p): RuneFx.spark(Fight._blade()[1] + Vector3(0, 0.3, 0), at + Vector3(0, 0.05 if foe == null else foe.K.tall * 0.8, 0))      # (under a roof it leaps off the blade)
	RuneFx.sound("thor", at, [["bolt", 1.0, 1.25], ["thud", 1.4, 0.6]])
	RuneFx.quake(at, 2.0)
	Bits.burst("spark", at + Vector3(0, 1.0, 0), 22, 0.3, 1.6)
	Fight.hold(0.14)
	Fight.nudge("heavy")
	if foe == null: return
	var met: Array[Foe] = [foe]
	_shocked(foe, 1.0)
	var from: Foe = foe
	for i in int(Runes.num("thor", "on")):
		var next: Foe = null
		for b in foes(from.p, 6.5):
			if not b in met and (next == null or b.p.distance_to(from.p) < next.p.distance_to(from.p)): next = b
		if next == null: break
		met.append(next)
		var W := {"a": from, "b": next}      # (never the foe itself in a function that is called later: he may be gone by then)
		soon(0.07 * (i + 1), func() -> void:
			if not is_instance_valid(W.a) or not is_instance_valid(W.b): return
			RuneFx.spark(_chest(W.a), _chest(W.b))
			Snd.at(Fight._either("spark", "stick_metal"), W.b.p, 0.8, 1.3)
			_shocked(W.b, 0.6))
		from = next

static func _shocked(b: Foe, k: float) -> void:
	hurt(b, Runes.num("thor", "d") * might() * k, b.p + Vector3(0.1, 0, 0.1), 1.6, "thor")
	if not b.alive: return
	b.flash = 0.2
	if not _boss(b): b.stagger(1.1)
	RuneMarks.lay(b, "dazed")
	if Runes.step("thor") > 0: RuneMarks.lay(b, "burning", 4.0)

## The weapon held straight out from him, both feet under him: he turns, and it goes round.
static var SPIN := Body.track([
	[0.00, {"h": [0, -0.10, 0], "hr": [-30, 4, 0], "c": [-46, 6, 4], "fL": [0.17, 0.16, 6, 0], "fR": [-0.19, -0.14, -30, 14], "R": {"p": [-0.52, 1.16, -0.32], "y": [-0.86, 0.10, -0.50], "x": [0.5, 0, -0.86], "e": [-0.6, -0.7, -0.3]}, "L": {"p": [0.40, 1.16, 0.22], "y": [0.3, 0.9, 0.2], "x": [-0.9, 0.1, 0.3], "e": [0.6, -0.7, -0.3]}}],
	[0.20, {"h": [0, -0.13, 0], "hr": [4, 5, 0], "c": [16, 8, -5], "R": {"p": [-0.62, 1.12, 0.16], "y": [-0.93, 0.02, 0.36], "x": [0.36, 0, 0.93]}, "L": {"p": [0.46, 1.12, 0.05]}}],
	[0.80, {"h": [0, -0.12, 0], "hr": [6, 5, 0], "c": [22, 8, -5], "R": {"p": [-0.60, 1.10, 0.20], "y": [-0.90, 0.02, 0.43], "x": [0.43, 0, 0.90]}, "L": {"p": [0.46, 1.10, 0.02]}}],
	[1.00, {"h": [0, -0.06, 0], "hr": [-8, 4, 0], "c": [4, 6, 0], "R": {"p": [-0.34, 1.02, 0.26], "y": [-0.30, 0.45, 0.85], "x": [0.3, -0.7, 0.6]}, "L": {"p": [0.24, 1.08, 0.28]}}]])

## The Whirl: one whole turn, twice when it is deep.
static func _whirls() -> void:
	var h := him()
	Fight._cut = {}
	h.step = null
	Fight._face(null)
	var turns := 2 if Runes.step("whirl") > 1 else 1
	var each := 0.40
	var reach: float = Runes.num("whirl", "reach")
	var long := 0.10 + each * turns + 0.14
	var y0 := h.yaw
	h.act("idle", {"track": SPIN, "dur": long, "hit": 2.0, "slow": 0.45, "k": 60.0, "face": true, "whirl": true})
	var o := h.one
	var S := {"met": [], "turn": 0, "a": 0.0}
	RuneFx.sound("whirl", h.p, [["swish_great", 1.6, 0.95], ["swish", 1.2, 0.7]])
	var m := RuneFx.wind(reach * 0.45, reach, TAU * 0.80)
	RuneFx.add(m, long + 0.12, func(n: Node3D, _u: float, _dt: float) -> void:
		n.global_transform = Transform3D(Basis(Vector3.UP, h.yaw - PI * 0.5 - TAU * 0.40) * Basis(Vector3.RIGHT, 0.05), h.p + Vector3(0, 1.10, 0))
		var gone := 0.0 if is_same(h.one, o) else 1.0
		RuneFx.draw(n, 1.15, 0.95 - clampf(S.a / (TAU * 0.80), 0.0, 1.0), clampf(1.0 - gone, 0.0, 1.0) * (1.0 - smoothstep(0.86, 1.0, _u))))
	_begin("whirl", func(h_: Hero, dt: float) -> bool:
		if not is_same(h_.one, o): return false
		var t: float = _run.t
		if t < 0.08: h_.yaw -= dt * 4.0
		else:
			var goes := minf(TAU * turns, maxf(0.0, t - 0.08) / each * TAU)
			h_.yaw = wrapf(h_.yaw + goes - S.a, -PI, PI)
			if int(goes / TAU) > S.turn and int(goes / TAU) < turns:
				S.turn = int(goes / TAU)
				S.met = []
				Snd.say("swish", 1.6, 0.75)
			S.a = goes
			for b in foes(h_.p, reach - 0.1):
				if b in S.met or goes < 0.5: continue
				S.met.append(b)
				_flung(b, h_, S.turn == turns - 1)
		h_.turn_to = h_.yaw
		return t < 0.08 + each * turns, func() -> void:
			if S.met.size() and Runes.DEF.whirl.d > 0: Bits.cloud(h.p, Vector3.ZERO, 1.2))
	h.yaw = y0

## last: of two turns only the second throws them away from him, or it would find nobody.
static func _flung(b: Foe, h: Hero, last := true) -> void:
	var u := Vector3(b.p.x - h.p.x, 0, b.p.z - h.p.z).normalized()
	var burns := RuneMarks.has(b, "burning")
	var how := hurt(b, Fight.arm(Fight.in_hand()).d * Fight.item(Fight.in_hand()).get("pw", 1.0) * Runes.DEF.whirl.d, h.p, 1.7, "whirl", {"sly": true, "along": Vector3(-u.z, 0, u.x)})
	b.push += u * (2.0 if _boss(b) else 9.0 if last else 0.6)
	Edge.gash(_chest(b) - u * 0.2, Vector3(-u.z, 0.1, u.x), 0.8)
	Edge.strike(_chest(b) - u * 0.2, 0.6)
	Snd.at("big", b.p, 1.0)
	Fight.hold(0.075)
	if how != "held" and b.alive and not _boss(b): b.stagger(0.8)
	if burns:      # the fire is thrown from one to the next
		for q in foes(b.p, 4.0): if q != b and not RuneMarks.has(q, "burning"):
			RuneMarks.lay(q, "burning")
			RuneFx.fire(_on_ground(b.p.lerp(q.p, 0.5)), 0.5, 0.7)

## The Hawk's stoop: up, over, and down upon him.
static func _stoops() -> void:
	var h := him()
	Fight._cut = {}
	h.one = {}
	h.step = null
	Fight._face(null)
	var far: float = Runes.num("hawk", "far")
	var up: float = Runes.num("hawk", "up_by")
	var foe := looked(far, 0.6)
	var to := h.p + _dir(Main.it.view.yaw) * far * 0.7
	if foe: to = foe.p - Vector3(foe.p.x - h.p.x, 0, foe.p.z - h.p.z).normalized() * minf(0.9, foe.d)
	_off_ground(h, up)
	Bits.cloud(h.p, Vector3.ZERO, 1.8)
	RuneFx.sound("hawk", h.p, [["swish_great", 1.3, 1.4], ["land", 1.0, 0.7]])
	var air := 2.0 * up / Hero.MOVE.g
	var u := Vector3(to.x - h.p.x, 0, to.z - h.p.z)
	h.v.x = u.x / air
	h.v.z = u.z / air
	h.yaw = atan2(u.x, u.z) if u.length() > 0.1 else h.yaw
	var S := {"struck": false, "foe": foe}
	_begin("hawk", func(h_: Hero, dt: float) -> bool:
		if h_.swim: return false
		if h_.ground and _run.t > 0.1: return false
		if S.foe and is_instance_valid(S.foe) and S.foe.alive and _run.t < air * 0.8:      # he steers after him as he falls
			var left: float = maxf(0.12, air - _run.t)
			var e: Vector3 = S.foe.p - h_.p
			var w := Vector3(e.x, 0, e.z)
			w = w.normalized() * minf(far * 1.5 / air, maxf(0.0, w.length() - 0.8) / left)
			h_.v.x = Hero.toward(h_.v.x, w.x, 9.0, dt)
			h_.v.z = Hero.toward(h_.v.z, w.z, 9.0, dt)
		if not S.struck and h_.v.y < 3.5:
			S.struck = true
			var st: float = Play.S.st
			Play.S.st = Play.max_st()
			if not Fight._from_above(Fight.hand_kind()): Fight._from_above("club")
			Play.S.st = st
			h_.step = null
		return true, func() -> void:
			if h.swim or h.down: return
			_struck_down(S.foe))

static func _struck_down(foe: Variant) -> void:
	var h := him()
	var r: float = Runes.num("hawk", "ring")
	var at := _on_ground(h.p + _dir(h.yaw) * 0.8)
	RuneFx.quake(at, r)
	RuneFx.ring(at, r, 0.4, 0.25)
	RuneFx.sound("hawk", at, [["thud", 1.6, 0.6], ["rock", 1.0, 0.7]])
	Fight.hold(0.13)
	Fight.nudge("heavy")
	for b in foes(at, r):
		var first: bool = is_same(b, foe) or b.p.distance_to(at) < 1.6
		hurt(b, Runes.num("hawk", "d") * might() * (1.0 if first else 0.5), at, 1.8, "hawk")
		if not b.alive: continue
		b.push += Vector3(b.p.x - at.x, 0, b.p.z - at.z).normalized() * (1.5 if _boss(b) else 5.5)
		RuneMarks.lay(b, "afraid")
		if not _boss(b) and (first or Runes.step("hawk") > 1): b.stagger(1.5)

## His feet leave the ground so fast, as in a leap of his own.
static func _off_ground(h: Hero, up: float) -> void:
	h.v.y = up
	h.ground = false
	h.swim = false
	h.still = false
	h.jumped = true
	h.air = 0.0
	h._arc = 0.0
	h.leapt = 1.0
	h.dash = {}
	h.step = null
	Main.it.hands.sneak_on = false

# ---------------------------------------------------------------- the guard's blow

## Asked as the bash or the kick would begin (Fight.bash). True: the rune does it.
static func guard() -> bool:
	match ready("guard"):
		"ram": return _rams()
		"hook": return _hooks()
		"cast": return _casts()
		"cry": return _cries()
	return false

## With a spear in his hand right and left is the throw, and a guard's rune stood there glowing and could never be let go (Wayne, QA). It comes first
## while somebody it would reach is before him; with nobody that near, or one far off and a rune for the throw just as ready, the spear flies.
static func guard_first() -> bool:
	var id := ready("guard")
	var b: Foe = null
	match id:
		"ram": b = looked(7.0, 0.5)
		"hook": b = looked(Runes.num("hook", "far"), 0.5)
		"cast": b = looked(13.0, 0.6) if Fight.shielded() else null
		"cry": b = looked(6.0, 1.2)
	return b != null and (ready("shot") == "" or b.d < 4.5)

static func _guard_goes(cd := 0.75) -> void:
	_spend("guard")
	Fight._bash_cd = cd
	Fight.hammer = 0
	Fight.wind = 0.0

## Behind the shield, his head down and the left shoulder first; the legs run under him by themselves.
static var RAMS := Body.track([
	[0.0, {"h": [0, -0.12, 0.04], "hr": [-26, 14, 0], "c": [-44, 30, 0], "fL": [0.13, 0.40, 2, 0], "fR": [-0.17, -0.30, -30, 24], "R": {"p": [-0.40, 0.98, -0.16], "y": [-0.20, 0.50, 0.80], "x": [0.1, -0.8, 0.5], "e": [-0.7, -0.5, -0.5]}, "L": Strokes.board(0.02, 1.20, 0.50, 4, 6), "hd": [20, -14]}],
	[1.0, {"h": [0, -0.11, 0.06], "hr": [-28, 15, 0], "c": [-46, 32, 0], "L": Strokes.board(0.01, 1.21, 0.52, 4, 6)}]])

## The Ram: he rushes the way he looks and carries with him whom he meets, until something stops them.
static func _rams() -> bool:
	var h := him()
	if not h.ground: return false
	_guard_goes(1.0)
	var long: float = Runes.num("ram", "long")
	var most := int(Runes.num("ram", "most"))
	var foe := looked(9.0, 0.5)
	var u := _dir(atan2(foe.p.x - h.p.x, foe.p.z - h.p.z) if foe else Main.it.view.yaw)
	Fight._face(null)
	h.act("idle", {"track": RAMS, "dur": long + 0.1, "hit": 2.0, "slow": 0.0, "k": 60.0, "rams": true})
	RuneFx.sound("ram", h.p, [["dash", 1.3, 0.7], ["block", 0.8, 0.6]])
	Bits.cloud(h.p, -u * 2.0, 1.5)
	var S := {"has": [], "met": [], "was": h.p, "slow": 0, "fear": false}
	h.dash = {"t": 0.0, "x": u.x, "z": u.z, "back": false, "hop": false}
	_begin("ram", func(h_: Hero, dt: float) -> bool:
		Fight._slipped = 0.3      # (blows go by him behind the shield; that is not the dash of the last instant)
		if h_.dash.is_empty() or h_.swim: return false
		var goes := Vector2(h_.p.x - S.was.x, h_.p.z - S.was.z).length()
		S.slow = S.slow + 1 if _run.t > 0.05 and goes < dt * Hero.MOVE.dash * 0.35 else 0
		S.was = h_.p
		if S.slow > 1:
			_crashes(h_.p + u * 0.6, S.has, u)
			return false
		h_.dash.t = -dt
		h_.dash.x = u.x
		h_.dash.z = u.z
		if randf() < dt * 22.0: Bits.cloud(h_.p, -u * 1.5, 0.8)
		var nose := h_.p + u * 0.75
		for b in foes(nose, 0.75, 1.5):
			if b in S.met: continue
			S.met.append(b)
			b.up = 0.0
			b.no_up = 1.6
			hurt(b, 5.0 * might(), h_.p, 1.6, "ram")
			Snd.at("shield_break", b.p, 1.0, 0.9)
			Edge.clash(_chest(b) - u * 0.3, 0.8)
			Fight.hold(0.07)
			if not b.alive: continue
			if _boss(b):      # that one does not go with him
				b.bal_up(60.0)
				b.stagger(0.7)
				_crashes(b.p, [], u)
				return false
			if RuneMarks.has(b, "afraid"): b.open = maxf(b.open, 2.0)
			if S.has.size() < most: S.has.append(b)
			else: b.push += (b.p - h_.p).normalized() * 8.0
		for i in S.has.size():
			var b: Foe = S.has[i]
			if not is_instance_valid(b) or not b.alive: continue
			var side: float = (i - (S.has.size() - 1) / 2.0) * 0.8
			var to: Vector3 = h_.p + u * (0.75 + b.K.r + _run.t * 0.0) + Vector3(u.z, 0, -u.x) * side
			b.stagger(0.4)
			b.yaw = lerp_angle(b.yaw, atan2(-u.x, -u.z), 1.0 - exp(-12.0 * dt))
			var before := b.p
			b.push = Vector3(to.x - b.p.x, 0, to.z - b.p.z) * minf(30.0, 1.0 / maxf(0.008, dt)) * 0.7 + u * Hero.MOVE.dash * 0.6
			b.push = b.push.limit_length(16.0)
			var held: float = S.get("h%d" % i, 0.0)
			var stuck_: bool = Vector2(before.x - S.get("p%d" % i, before + Vector3.ONE * 9.0).x, before.z - S.get("p%d" % i, before + Vector3.ONE * 9.0).z).length() < dt * 3.0
			S["p%d" % i] = before
			S["h%d" % i] = held + dt if stuck_ else 0.0
			if S["h%d" % i] > 0.07:
				_crashes(b.p + u * 0.4, S.has, u)
				return false
		return _run.t < long, func() -> void:
			h.dash = {}
			if h.is_("rams"): h.one = {}
			for b: Foe in S.has: if is_instance_valid(b) and b.alive:
				b.push = u * 6.0
				b.stagger(0.8))
	return true

static func _crashes(at: Vector3, l: Array, u: Vector3) -> void:
	var g := _on_ground(at)
	RuneFx.quake(g, 1.3)
	RuneFx.sound("ram", at, [["thud", 1.6, 0.7], ["block", 1.2, 0.6]])
	Bits.burst("chip", g + Vector3(0, 1.1, 0), 12, 0.3, 1.1, -u * 2.0)
	Fight.hold(0.12)
	Fight.nudge("bash")
	for b: Foe in l:
		if not is_instance_valid(b) or not b.alive: continue
		hurt(b, Runes.num("ram", "d") * might(), at - u * 2.0, 2.0, "ram")
		RuneMarks.lay(b, "dazed")
		if b.alive: b.stagger(1.5)

## The arm goes out after the line and hauls it home.
static var HAULS := Body.track([
	[0.00, {"h": [0, -0.07, -0.02], "hr": [26, 4, 0], "c": [30, 6, 0], "fL": [0.15, 0.30, 4, 0], "fR": [-0.17, -0.26, -42, 0], "R": {"p": [-0.34, 1.06, 0.10], "y": [0.06, 0.70, 0.60], "x": [0.1, -0.6, 0.7], "e": [-0.7, -0.5, -0.5]}, "L": {"p": [0.40, 1.28, -0.10], "y": [0.2, 0.9, 0.2], "x": [-1, 0.1, 0.1], "e": [0.7, -0.4, -0.6]}}],
	[0.22, {"h": [0, -0.09, 0.10], "hr": [-22, 8, 0], "c": [-34, 12, 0], "L": {"p": [0.10, 1.34, 0.70], "e": [0.6, -0.8, -0.1]}}],
	[0.45, {"h": [0, -0.09, 0.08], "hr": [-18, 7, 0], "c": [-28, 10, 0], "L": {"p": [0.11, 1.32, 0.68]}}],
	[0.75, {"h": [0, -0.14, -0.12], "hr": [20, -4, 0], "c": [28, -6, 0], "L": {"p": [0.36, 1.04, -0.02], "e": [0.7, -0.4, -0.6]}}],
	[1.00, {"h": [0, -0.07, 0], "hr": [0, 4, 0], "c": [0, 6, 0], "L": {"p": [0.24, 1.08, 0.26]}}]])

static func _left(h: Hero) -> Vector3:
	var g: Node3D = h.fig.grip.get("L")
	return g.global_position if g else h.p + Vector3(0, 1.2, 0)

## The Hook: a line to the one he looks at, and in with him. Who is too heavy for that draws him instead.
static func _hooks() -> bool:
	var h := him()
	var far: float = Runes.num("hook", "far")
	var l: Array[Foe] = []
	for i in int(Runes.num("hook", "most")):
		var b := looked(far, 0.5, l)
		if b: l.append(b)
	if l.is_empty(): return false
	_guard_goes(0.9)
	Fight._face(Fight._way_to(l[0].p.x, l[0].p.z))
	h.act("idle", {"track": HAULS, "dur": 0.70, "hit": 2.0, "slow": 0.15, "k": 48.0, "face": true, "done": func() -> void: Fight._face(null)})
	RuneFx.sound("hook", h.p, [["swish", 1.3, 1.3], ["bowdraw", 0.8, 1.4]])
	for i in l.size():
		var b := l[i]
		var S := {"at": _left(h), "caught": false, "t": 0.0, "over": false, "b": b}
		var m := RuneFx.rope()
		RuneFx.add(m, 1.6, func(n: Node3D, _u: float, dt: float) -> void:
			if S.over or not is_instance_valid(S.b):
				n.visible = false
				return
			var w: Foe = S.b
			var hand := _left(him())
			var to := _chest(w)
			if not S.caught:
				S.at = S.at.move_toward(to, 44.0 * dt)
				if S.at.distance_to(to) < 0.4:
					S.caught = true
					S.t = 0.0
					w.up = 0.0
					w.no_up = 2.4
					Snd.at("stick_flesh", w.p, 1.0)
					Edge.strike(to, 0.4)
					Fight.hold(0.05)
			else:
				S.at = to
				S.t += dt
				if w.alive and S.t > 0.06: _drawn_in(w, dt)
				if w.d < 1.5 + w.K.r or S.t > 1.0 or not w.alive or him().down: S.over = true
				if S.over and w.alive:
					w.push *= 0.15
					hurt(w, 4.0 * might(), him().p, 1.0, "hook")
					w.open = maxf(w.open, 2.4 if RuneMarks.has(w, "dazed") else 1.2)
					if not _boss(w): w.stagger(1.0)
			RuneFx.stretch(n as MeshInstance3D, hand, S.at, 0.02 * hand.distance_to(S.at) if not S.caught else 0.0))
	return true

static func _drawn_in(b: Foe, dt: float) -> void:
	var h := him()
	var u := Vector3(h.p.x - b.p.x, 0, h.p.z - b.p.z)
	if _boss(b):
		if h.dash.is_empty(): h.step = {"x": -u.normalized().x * 13.0, "z": -u.normalized().z * 13.0, "t": dt * 2.0}
		return
	b.push = u.normalized() * minf(17.0, maxf(0.0, u.length() - 1.2) / maxf(0.008, dt))
	b.stagger(0.5)

## The Shield-cast. No shield on his arm: a common kick, and the blood is kept.
static func _casts() -> bool:
	var h := him()
	if not Fight.shielded() or _away or h.sling == null or h.sling.shield.node == null: return false
	var first := looked(13.0, 0.6)
	_guard_goes(1.0)
	var way := _dir(Main.it.view.yaw)
	var W := {"b": first}
	Fight._face(Fight._way_to(first.p.x, first.p.z) if first else null)
	h.act("bash", {"track": Fight.STROKE.bash.track, "dur": 0.40, "hit": 0.30, "slow": 0.3, "k": 50.0, "face": true, "on": func() -> void: _shield_flies(W.b, way), "done": func() -> void: Fight._face(null)})
	RuneFx.sound("cast", h.p, [["dash", 1.0, 0.8], ["swish_great", 1.0, 1.3]])
	return true

static func _shield_flies(first: Variant, way: Vector3) -> void:
	if first != null and not is_instance_valid(first): first = null
	var h := him()
	var from: Node3D = h.sling.shield.node
	var m := Node3D.new()
	var copy := from.duplicate(0) as Node3D
	copy.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5).scaled(from.global_basis.get_scale()), Vector3.ZERO)
	m.add_child(copy)
	RuneFx.it.add_child(m)
	_away = true
	var S := {"at": h.p + Vector3(0, 1.25, 0) + _dir(h.yaw) * 0.8, "to": first, "n": int(Runes.num("cast", "most")), "met": [], "home": false, "way": way, "left": 11.0, "over": false, "r": 0.0}
	m.position = S.at
	RuneFx.add(m, 6.0, func(n: Node3D, u: float, dt: float) -> void:
		if S.over: return
		var goal: Vector3 = S.at + S.way * 2.0
		if S.home: goal = _left(him())
		elif S.to != null and is_instance_valid(S.to) and S.to.alive: goal = _chest(S.to)
		var step := 19.0 * dt
		var next: Vector3 = S.at.move_toward(goal, step)
		S.left -= step
		S.r += dt * 26.0
		if not S.home and not Flight.hits(S.at, next).is_empty():
			Bits.burst("chip", next, 8, 0.1, 1.0)
			Snd.at("block", next, 1.0, 1.1)
			S.home = true
		elif not S.home and S.to != null and next.distance_to(goal) < 0.5:
			_shield_meets(S.to, S)
		elif not S.home and S.left < 0.0: S.home = true
		S.at = next
		n.global_transform = Transform3D(Basis(Vector3.FORWARD, 0.16) * Basis(Vector3.UP, S.r), next)
		if S.home and next.distance_to(goal) < 0.35 or u > 0.97 or him().down:
			S.over = true
			n.visible = false
			_shield_home())

static func _shield_meets(b: Foe, S: Dictionary) -> void:
	S.met.append(b)
	S.n -= 1
	var u := Vector3(b.p.x - S.at.x, 0, b.p.z - S.at.z).normalized()
	b.up = 0.0
	b.no_up = 2.0
	var scared := RuneMarks.has(b, "afraid")
	hurt(b, Runes.num("cast", "d") * might(), b.p - u * 2.0, 1.6, "cast")
	b.push += u * (1.0 if _boss(b) else 5.0)
	if b.alive and not _boss(b): b.stagger(1.4 if scared else 0.8)
	if b.alive: b.bal_up(30.0)
	Edge.clash(_chest(b) - u * 0.2, 0.7)
	Snd.at("block", b.p, 1.1, 1.0 + 0.1 * S.met.size())
	Snd.at("thud", b.p, 0.8, 1.2)
	Fight.hold(0.055)
	S.to = null
	S.left = 5.0
	S.home = true
	if S.n <= 0: return
	var m := 8.5
	for q in foes(b.p, 8.5, 3.0):
		if q in S.met or not clear(_chest(b), _chest(q)): continue
		var d := q.p.distance_to(b.p)
		if d < m:
			m = d
			S.to = q
			S.home = false
			S.left = 12.0

static func _shield_home() -> void:
	_away = false
	var h := him()
	Snd.say("block", 0.7, 1.25)
	Bits.burst("chip", _left(h), 3)
	if h.one.is_empty() and h.ground: h.shove = -_dir(h.yaw) * 1.2

## Whether anything solid stands between two places.
static func clear(a: Vector3, b: Vector3) -> bool:
	var long := a.distance_to(b)
	if long < 1.6: return true
	return Flight.hits(a.lerp(b, 0.6 / long), a.lerp(b, 1.0 - 0.6 / long)).is_empty()

static var CRIES := Body.track([
	[0.00, {"h": [0, -0.10, -0.04], "hr": [-10, 12, 0], "c": [-10, 24, 0], "fL": [0.17, 0.26, 6, 0], "fR": [-0.19, -0.20, -34, 0], "R": {"p": [-0.24, 1.08, 0.24], "y": [0.10, 0.80, 0.50], "x": [0.1, -0.5, 0.8], "e": [-0.8, -0.5, -0.3]}, "L": {"p": [0.24, 1.08, 0.26], "y": [-0.1, 0.9, 0.3], "x": [-0.9, 0, 0.3], "e": [0.8, -0.5, -0.3]}, "hd": [0, 16]}],
	[0.28, {"h": [0, -0.07, 0.05], "hr": [0, -8, 0], "c": [0, -20, 0], "R": {"p": [-0.66, 1.18, -0.02], "y": [-0.45, 0.88, 0.05], "x": [0.2, 0, 1]}, "L": {"p": [0.66, 1.14, -0.02], "y": [0.45, 0.88, 0.05]}, "hd": [0, -16]}],
	[0.75, {"h": [0, -0.07, 0.06], "hr": [0, -7, 0], "c": [0, -18, 0], "R": {"p": [-0.68, 1.16, 0.00]}, "L": {"p": [0.68, 1.12, 0.00]}, "hd": [0, -14]}],
	[1.00, {"h": [0, -0.05, 0], "hr": [0, 2, 0], "c": [0, 4, 0], "R": {"p": [-0.34, 1.02, 0.22], "y": [0.0, 0.5, 0.8]}, "L": {"p": [0.28, 1.04, 0.26]}, "hd": [0, 0]}]])

## The War-cry.
static func _cries() -> bool:
	var h := him()
	_guard_goes(1.0)
	Fight._face(null)
	h.act("idle", {"track": CRIES, "dur": 0.85, "hit": 0.25, "slow": 0.0, "k": 40.0, "face": true, "on": func() -> void:
		var far: float = Runes.num("cry", "far")
		RuneFx.sound("cry", h.p, [["bigpain", 1.4, 0.75], ["wolf", 0.9, 0.55]])
		RuneFx.ring(h.p, far, 0.7, 0.9)
		RuneFx.ring(h.p, far * 0.7, 0.55, 1.5)
		Fight.nudge("parry")
		Fight.hold(0.08)
		if Runes.step("cry") > 1: Play.S.st = Play.max_st()
		for b in foes(h.p, far, 6.0):
			var W := {"b": b}
			soon(b.d / 40.0, func() -> void:
				if not is_instance_valid(W.b) or not W.b.alive: return
				RuneMarks.lay(W.b, "afraid", 6.0)
				if not _boss(W.b): W.b.push += (W.b.p - him().p).normalized() * 3.0)})
	return true

# ---------------------------------------------------------------- the dash

## Asked as he presses the dash (Fight.dash), on the ground, in the air or in the water. True: the rune does it.
static func dash() -> bool:
	var h := him()
	if h.down or h.fixed != null or h.heavy or h.stoops or h.is_("root"): return false
	if running("raven") or running("north"):      # he lets go of the wind
		stop()
		return true
	if running(): return true
	if _again and not h.ground: return _leaps(h, true)
	match ready("dash"):
		"hare": return _leaps(h, false)
		"goat": return _climbs(h)
		"seal": return _dives(h) if h.swim else _slides(h)
		"shadow": return _fades(h)
		"raven": return _glides(h)
		"north": return _treads(h)
	return false

## The way the keys point; none: the way he faces.
static func _meant(h: Hero) -> Vector3:
	var I: Hands = Main.it.hands
	var fwd := (1.0 if I.k.w or I.auto else 0.0) - (1.0 if I.k.s else 0.0)
	var side := (1.0 if I.k.d else 0.0) - (1.0 if I.k.a else 0.0)
	var eye: float = Main.it.view.yaw
	if fwd == 0.0 and side == 0.0: return _dir(h.yaw)
	return (_dir(eye) * fwd + Vector3(-cos(eye), 0, sin(eye)) * side).normalized()

static func _dash_goes(cost: float = Fight.COST.dash) -> bool:
	if not Fight.tire(cost): return false
	_spend("dash")
	Fight.wind = 0.0
	Fight._cut = {}
	Fight._want = 0.0
	return true

## The Hare's leap.
static func _leaps(h: Hero, more: bool) -> bool:
	if more: _again = false
	elif not _dash_goes(): return true
	var u := _meant(h)
	h.one = {}
	_off_ground(h, Runes.num("hare", "up_by"))
	h.v.x = u.x * 7.6
	h.v.z = u.z * 7.6
	h.yaw = atan2(u.x, u.z)
	Bits.cloud(h.p, -u * 2.0, 1.4)
	RuneFx.sound("hare", h.p, [["jump", 1.3, 0.8], ["dash", 0.8, 1.3]])
	if not more and Runes.step("hare") > 1: soon(0.12, func() -> void: _again = not him().ground)
	return true

## The Goat's foot: rock, a bank or a boulder before him, and up it in bounds. Nothing steep there: a common dash.
static func _climbs(h: Hero) -> bool:
	var u := _meant(h)
	if h.swim or _rises(h.p, u) < 0.9: return false
	if not _dash_goes(): return true
	h.one = {}
	h.step = null
	var top: float = h.p.y + Runes.num("goat", "high")
	var S := {"clear": 0.0, "bound": 0.0, "was": h.p}
	_off_ground(h, 6.0)
	h.yaw = atan2(u.x, u.z)
	RuneFx.sound("goat", h.p, [["jump", 1.0, 1.1], ["rock", 0.6, 1.3]])
	_begin("goat", func(h_: Hero, dt: float) -> bool:
		if h_.swim or h_.p.y > top: return false
		var up := _rises(h_.p, u)
		S.clear = S.clear + dt if up < 0.35 else 0.0
		if S.clear > 0.02 or _run.t > 4.0: return false
		h_.ground = false
		h_.jumped = true
		h_.v = Vector3(u.x * 3.2, 8.4 + Hero.MOVE.g * dt, u.z * 3.2)
		h_.yaw = lerp_angle(h_.yaw, atan2(u.x, u.z), 1.0 - exp(-20.0 * dt))
		h_._arc = 0.18 + 0.30 * absf(sin(_run.t * 9.0))
		var g := RuneFx.ground(h_.p.x, h_.p.z)
		if h_.p.y < g: h_.p.y = g
		S.bound -= dt
		if S.bound <= 0.0:
			S.bound = 0.17
			h_.lead = -h_.lead
			Bits.burst("stone", h_.p + u * 0.35 + Vector3(0, 0.15, 0), 5, 0.2, 0.8, -u)
			Snd.at("step_stone" if Snd.it and Snd.it._entry("sounds", "step_stone") else "rock", h_.p, 0.4, randf_range(1.2, 1.5))
		return true, func() -> void:
			if h.swim: return
			h.v = u * 4.6 + Vector3(0, 3.6, 0))
	return true

## How much higher than his feet it is a pace before him: the ground, or whatever stands there with a top to stand on (Tops).
static func _rises(p: Vector3, u: Vector3) -> float:
	var up := 0.0
	for far: float in [0.45, 0.8, 1.1]:
		var x := p.x + u.x * far
		var z := p.z + u.z * far
		if Cave.inside() and (not Cave._firm(x, z) or Cave.rock(x, p.y + 1.4, z)): return 0.0
		up = maxf(up, maxf(RuneFx.ground(x, z), Tops.floor_at(x, z, p.y, 40.0)) - p.y)
	return up

## The Seal's way in the water: a body's length under, and out of it at the end like a seal onto a rock.
static func _dives(h: Hero) -> bool:
	if not _dash_goes(): return true
	var long: float = Runes.num("seal", "long")
	var u := _meant(h)
	Bits.splash(h.p.x, h.p.z, 1.2)
	RuneFx.sound("seal", h.p, [["splash", 1.0, 0.9], ["swim", 1.2, 0.8]])
	var S := {"ring": 0.0}
	_begin("seal", func(h_: Hero, dt: float) -> bool:
		if not h_.swim: return false
		u = u.slerp(_meant(h_), 1.0 - exp(-4.0 * dt)).normalized() if u.dot(_meant(h_)) > -0.9 else u
		h_.step = {"x": u.x * 12.5, "z": u.z * 12.5, "t": dt * 2.0}
		h_.yaw = lerp_angle(h_.yaw, atan2(u.x, u.z), 1.0 - exp(-14.0 * dt))
		h_.p.y -= dt * 2.4 * (1.0 - _run.t / long)
		S.ring -= dt
		if S.ring <= 0.0:
			S.ring = 0.07
			Bits.it.ring(h_.p.x, h_.p.z, 1.1, 1.0, 1.0)
			Bits.burst("drop", Vector3(h_.p.x, Sea.level(h_.p.x, h_.p.z) + 0.05, h_.p.z), 5, 0.4, 0.9, u * 2.0)
		for b in foes(h_.p, 0.9): hurt(b, 6.0, h_.p, 1.5, "seal")
		return _run.t < long, func() -> void:
			h.step = null
			if h.down: return
			Bits.splash(h.p.x, h.p.z, 1.4)
			Snd.say("splash", 0.9, 1.2)
			_off_ground(h, 8.2)
			h.p.y = maxf(h.p.y, Sea.level(h.p.x, h.p.z) - 0.75)
			h.v.x = u.x * 7.5
			h.v.z = u.z * 7.5)
	return true

## Down on one hip, the other leg out before him.
static var SLIDES := Body.track([
	[0.00, {"h": [0, -0.52, -0.16], "hr": [-34, -16, 6], "c": [-22, -26, 8], "fL": [0.06, 0.72, 10, -30, 0.10], "fR": [-0.20, 0.10, -40, 20, 0], "R": {"p": [-0.48, 0.62, -0.22], "y": [-0.60, 0.30, -0.70], "x": [0.2, 0.9, 0.2], "e": [-0.8, -0.2, -0.6]}, "L": {"p": [0.40, 0.92, 0.22], "y": [0.3, 0.9, 0.2], "x": [-0.9, 0.2, 0.2], "e": [0.7, -0.5, -0.4]}, "hd": [14, 12]}],
	[0.80, {"h": [0, -0.54, -0.14], "hr": [-36, -18, 6], "c": [-24, -28, 8]}],
	[1.00, {"h": [0, -0.24, 0.0], "hr": [-20, 8, 0], "c": [-14, 16, 0], "fL": [0.13, 0.30, 4, 0, 0], "R": {"p": [-0.36, 0.96, 0.16], "y": [0, 0.4, 0.9]}, "L": {"p": [0.26, 1.02, 0.28]}, "hd": [0, 0]}]])

## The Seal's way on land: low under their blows, and their legs from under them.
static func _slides(h: Hero) -> bool:
	if not h.ground or not _dash_goes(): return h.ground
	var long: float = Runes.num("seal", "long") * 0.85
	var u := _meant(h)
	h.act("idle", {"track": SLIDES, "dur": long + 0.16, "hit": 2.0, "slow": 0.0, "k": 46.0, "kick": true, "slides": true})
	RuneFx.sound("seal", h.p, [["dash", 1.2, 0.75], ["land", 0.7, 0.8]])
	var S := {"met": []}
	h.dash = {"t": 0.0, "x": u.x, "z": u.z, "back": false, "hop": false}
	_begin("seal", func(h_: Hero, dt: float) -> bool:
		Fight._slipped = maxf(Fight._slipped, 0.2) if _run.t > Fight.FEEL.slip else Fight._slipped
		if h_.dash.is_empty() or h_.swim or not h_.ground: return false
		h_.dash.t = 0.02 + 0.20 * _run.t / long - dt
		var hill_ := (RuneFx.ground(h_.p.x + u.x, h_.p.z + u.z) - h_.p.y)
		if hill_ > 0.9: return false
		if randf() < dt * 40.0: Bits.cloud(h_.p + u * 0.4, u * 2.0 + Vector3(randf_range(-1, 1), 0.4, randf_range(-1, 1)), 0.7)
		for b in foes(h_.p + u * 0.6, 0.75, 1.2):
			if b in S.met: continue
			S.met.append(b)
			hurt(b, 7.0 * might(), h_.p, 1.5, "seal")
			Fight.hold(0.06)
			Snd.at("thud", b.p, 1.1, 1.1)
			Edge.strike(b.p + Vector3(0, 0.4, 0), 0.6)
			if not b.alive or _boss(b): continue
			b.up = 0.0
			b.no_up = 1.5
			b.hop = Foe.HOP
			b.hop_up = 0.35
			b.push += (Vector3(b.p.x - h_.p.x, 0, b.p.z - h_.p.z).normalized() + u) * 2.5
			b.stagger(1.5)
			b.open = maxf(b.open, 1.4)
			if Runes.step("seal") > 1: RuneMarks.lay(b, "dazed")
		return _run.t < long, func() -> void:
			h.dash = {})
	return true

## The Shadow: a common dash, and he is gone from it.
static func _fades(h: Hero) -> bool:
	if not h.ground or h.swim or not _dash_goes(0.0): return false
	unseen = Runes.num("shadow", "t")
	RuneFx.sound("shadow", h.p, [["dash", 0.8, 0.5], ["gust", 0.5, 0.8]])
	for i in 6: Dust.puff(h.p + Vector3(randf_range(-0.3, 0.3), 0.3 + i * 0.22, randf_range(-0.3, 0.3)), Vector3(randf_range(-0.6, 0.6), 0.3, randf_range(-0.6, 0.6)), 0.9)
	return false

## They see him again.
static func seen() -> void:
	if unseen > 0.0: Bits.cloud(him().p, Vector3.ZERO, 0.8)
	unseen = 0.0

static func _shade_on(dt: float) -> void:
	var h := him()
	if unseen > 0.0 and _shaded.is_empty():
		if _shade == null: _shade = RuneFx.mat("rune_shade", 7)
		_shade.set_shader_parameter("k", 0.0)
		_shade.set_meta("k", 0.0)
		for q: Node in h.fig.find_children("*", "MeshInstance3D", true, false):
			var i := q as MeshInstance3D
			if i.material_overlay == null:
				i.material_overlay = _shade
				_shaded.append(i)
	if _shaded.is_empty(): return
	var k: float = move_toward(_shade.get_meta("k"), 1.0 if unseen > 0.35 else 0.0, dt * 5.0)
	_shade.set_meta("k", k)
	_shade.set_shader_parameter("k", k)
	if unseen > 0.0 or k > 0.0: return
	for i: Variant in _shaded: if is_instance_valid(i) and i.material_overlay == _shade: i.material_overlay = null
	_shaded = []

static var GLIDES := Body.track([
	[0.0, {"h": [0, 0.0, -0.05], "hr": [0, 46, 0], "c": [0, 52, 0], "fL": [0.10, -0.62, 0, 60, 0.42], "fR": [-0.12, -0.74, 0, 64, 0.34], "R": {"p": [-0.70, 1.34, 0.10], "y": [-0.80, 0.10, -0.55], "x": [0.5, 0.1, -0.8], "e": [-0.4, -0.2, -0.9]}, "L": {"p": [0.70, 1.34, 0.10], "y": [0.8, 0.1, -0.5], "x": [-0.5, 0.1, -0.8], "e": [0.4, -0.2, -0.9]}, "hd": [0, -34]}],
	[0.5, {"h": [0, 0.02, -0.05], "hr": [3, 44, 0], "R": {"p": [-0.70, 1.40, 0.08]}, "L": {"p": [0.70, 1.40, 0.08]}}],
	[1.0, {"h": [0, 0.0, -0.05], "hr": [0, 46, 0], "R": {"p": [-0.70, 1.34, 0.10]}, "L": {"p": [0.70, 1.34, 0.10]}}]])

## The Raven's cloak: up, and then the wind carries him the way he looks; down when he looks down. Q lets go of it, and so does a blow.
static func _glides(h: Hero) -> bool:
	if h.swim or not _dash_goes(): return h.swim
	h.one = {}
	var air: bool = not h.ground
	_off_ground(h, 5.0 if air else 10.4)
	var u := _meant(h)
	h.v.x = u.x * 7.0
	h.v.z = u.z * 7.0
	h.yaw = atan2(u.x, u.z)
	Bits.cloud(h.p, Vector3.ZERO, 1.6)
	RuneFx.sound("raven", h.p, [["swish_great", 1.0, 0.7], ["gust", 0.8, 1.2]])
	var long: float = Runes.num("raven", "t")
	var sink: float = Runes.num("raven", "sink")
	var S := {"spread": 0.0, "act": {}}
	_wings = _raven_wings()
	h.fig.add_child(_wings)
	_begin("raven", func(h_: Hero, dt: float) -> bool:
		if h_.ground or h_.swim: return _run.t < 0.05
		if Fight._want > 0.0: return false      # a blow out of the air: he lets go of the wind for it
		if not h_.one.is_empty() and not is_same(h_.one, S.act): return false      # a blow out of the air
		if h_.v.y > 1.5: S.spread = move_toward(S.spread, 0.35, dt * 3.0)
		else:
			S.spread = move_toward(S.spread, 1.0, dt * 4.5)
			if S.act.is_empty() or not is_same(h_.one, S.act):
				h_.act("idle", {"track": GLIDES, "dur": 1.6, "hit": 2.0, "k": 12.0, "kick": true, "glides": true})
				S.act = h_.one
			if h_.one.t > 1.5: h_.one.t = 0.1
			var view: View = Main.it.view
			var down := clampf(view.pitch - 0.12, -0.2, 0.9)      # how far he looks down
			var a := lerp_angle(atan2(h_.v.x, h_.v.z), _landward(h_.p, view.yaw), 1.0 - exp(-3.2 * dt))
			var up := clampf(-0.02 - view.pitch, 0.0, 0.4)      # and how far up: the way he has on carries him higher for a while
			var fast := 9.0 + 7.0 * maxf(0.0, down) - 5.0 * up
			var now := lerpf(Vector2(h_.v.x, h_.v.z).length(), fast, 1.0 - exp(-(2.0 if up == 0.0 else 0.8) * dt))
			h_.v.x = sin(a) * now
			h_.v.z = cos(a) * now
			var falls := -sink - 9.0 * maxf(0.0, down) + 2.6 * up * maxf(0.0, now - 7.6)
			h_.v.y = lerpf(h_.v.y, falls, 1.0 - exp(-6.0 * dt)) + Hero.MOVE.g * dt
			var bank := angle_difference(h_.yaw, a)
			h_.yaw = a
			h_.turn_to = a
			_wings.rotation.z = lerpf(_wings.rotation.z, clampf(-bank * 14.0, -0.5, 0.5), 1.0 - exp(-6.0 * dt))
			h_._arc = 0.6
		_wings.scale = Vector3(maxf(0.05, S.spread), 1.0, 1.0)
		return _run.t < long + 0.6, func() -> void:
			if is_instance_valid(_wings): _wings.queue_free()
			_wings = null
			h.turn_to = null
			if is_same(h.one, S.act): h.one = {})
	return true

## The North Road: under his feet from here on, from the ground, out of the water or in the midst of a fall. Q lets it go.
static func _treads(h: Hero) -> bool:
	if not _dash_goes(): return true
	RuneRoad.lay(h, _meant(h))
	RuneFx.sound("north", h.p, [["gust", 0.9, 1.35], ["wake", 1.0, 1.4]])
	RuneFx.ring(Vector3(h.p.x, RuneRoad.top(), h.p.z), 2.2, 0.5, 0.1)
	var long: float = Runes.num("north", "t")
	_begin("north", func(h_: Hero, dt: float) -> bool: return _run.t < long and RuneRoad.tread(h_, dt, long - _run.t), RuneRoad.let_go)
	return true

## The way nearest to the one he means that does not take him out over the open sea: no further out than a swimmer goes (Hero), and without a wall of air there.
static func _landward(p: Vector3, yaw: float) -> float:
	for i in 32:
		var a := yaw + (i + 1) / 2 * 0.2 * (1.0 if i % 2 else -1.0)
		var ok := true
		for far: float in [4.0, 9.0]:
			var q := p + _dir(a) * far
			if Land.coast(q.x, q.z) < -9.0 and not Frost.far(q.x, q.z):
				ok = false
				break
		if ok: return a
	return yaw + PI

## Two black wings of feathers off his shoulders, x to his left.
static var _wing_mesh: ArrayMesh
static func _raven_wings() -> MeshInstance3D:
	if _wing_mesh == null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for s: float in [-1.0, 1.0]:
			for i in 9:      # the feathers, from the hand's long ones in to the shoulder's short
				var u := i / 8.0
				var root := Vector3(s * lerpf(1.02, 0.16, u), lerpf(1.42, 1.40, u) + 0.10 * sin(u * PI), lerpf(-0.02, -0.14, u))
				var out := Vector3(s * lerpf(1.0, 0.10, pow(u, 0.7)), lerpf(0.05, -0.10, u), lerpf(-0.72, -1.0, u)).normalized()
				var long := lerpf(1.05, 0.72, u) * (1.0 - 0.10 * (i % 2))
				var side := out.cross(Vector3.UP).normalized() * 0.115
				var tip := root + out * long
				var mid := root + out * long * 0.72
				var sheen := randf_range(0.5, 1.0)
				for q: Array in [[root - side, -1, 0], [mid - side * 1.1, -1, 0.72], [root + side, 1, 0], [root + side, 1, 0], [mid - side * 1.1, -1, 0.72], [mid + side * 1.1, 1, 0.72], [mid - side * 1.1, -1, 0.72], [tip, 0, 1], [mid + side * 1.1, 1, 0.72]]:
					st.set_color(Color(sheen, 0, 0))
					st.set_uv(Vector2(q[1], q[2]))
					st.set_normal(Vector3.UP)
					st.add_vertex(q[0])
			var a := Vector3(s * 0.14, 1.44, -0.10)      # the arm of the wing, over their roots
			var b := Vector3(s * 0.62, 1.60, -0.02)
			var e := Vector3(s * 1.10, 1.44, 0.02)
			for q: Vector3 in [a, b, a + Vector3(0, -0.02, -0.30), b, b + Vector3(0, -0.02, -0.34), a + Vector3(0, -0.02, -0.30), b, e, b + Vector3(0, -0.02, -0.34), e, e + Vector3(0, -0.02, -0.26), b + Vector3(0, -0.02, -0.34)]:
				st.set_color(Color(0.9, 0, 0))
				st.set_uv(Vector2(0.45, 0.5))
				st.set_normal(Vector3.UP)
				st.add_vertex(q)
		_wing_mesh = st.commit()
	var m := MeshInstance3D.new()
	m.mesh = _wing_mesh
	m.material_override = RuneFx.mat("rune_wing", 0)
	return m

# ---------------------------------------------------------------- the shot and the throw

## Something of his is on its way (Fight._send): if the rune is ready it goes with it.
static func shot(o: Dictionary) -> void:
	if o.has("foe"): return
	RuneGifts.shot()
	var id := ready("shot")
	if id == "": return
	_spend("shot")
	o.rune = id
	o.hand = Play.S.hand
	Snd.at(Fight._either("rune." + id, "swish"), o.p, 0.8, 0.8)
	if id == "fire":
		var f := Flame.make(0.30)
		f.position = Vector3(0, o.m.mesh.get_aabb().end.y * 0.9 if o.m.mesh else 0.5, 0)
		o.m.add_child(f)
	elif id == "line":
		var r := RuneFx.rope()
		RuneFx.add(r, 7.0, func(n: Node3D, _u: float, _dt: float) -> void:
			if o.has("done") or o.has("over") or not is_instance_valid(o.m): n.visible = false
			else: RuneFx.stretch(n as MeshInstance3D, _left(him()), o.p, 0.02 * o.p.distance_to(him().p)))

## It has come to something: b, or the ground or wood where it is now. u: the way it went.
static func shot_in(o: Dictionary, b: Foe, u: Vector3) -> void:
	if o.has("done"): return
	o.done = true
	var at: Vector3 = o.p
	var k := clampf(float(o.d) / 26.0, 0.5, 2.4)
	# (after the arrow's own harm: that is done in the same breath, right after this)
	soon(0.0, _strikes_home.bind(o, b, at, u, k))

static func _strikes_home(o: Dictionary, b: Variant, at: Vector3, u: Vector3, k: float) -> void:
	var who: Foe = b if b != null and is_instance_valid(b) else null
	match o.rune:
		"pin": _pinned(who, u)
		"rain": _rains(at, k)
		"homing": _comes_home(o, who, at, u, k)
		"fire": _burns(at, who, k)
		"line": _draws(who, at)

static func _pinned(b: Foe, u: Vector3) -> void:
	if b == null or not b.alive: return
	RuneMarks.lay(b, "bleeding")
	RuneFx.sound("pin", b.p, [["stick_wood", 1.3, 0.8], ["thud", 0.8, 1.2]])
	b.up = 0.0
	b.no_up = 1.5
	var w := Vector3(u.x, 0, u.z).normalized()
	var to := b.p
	var chest := b.p + Vector3(0, 1.1, 0)
	var s := Flight.hits(chest, chest + w * 3.0)
	if not s.is_empty() and s.what != "ground":      # a tree, a wall behind him: to that
		to = b.p + w * maxf(0.0, s.t * 3.0 - b.K.r - 0.05)
		Bits.burst("chip", s.at, 9)
	var secs: float = Runes.num("pin", "t") * (0.3 if _boss(b) else 1.0)
	b.stagger(1.1 if not _boss(b) else 0.4)
	b.st = "rest" if not _boss(b) else b.st
	_pins.append({"b": b, "p": to, "t": secs})
	# what holds him is seen: a long shaft through him and into the ground behind his heel
	var m := Fight._thing(Fight.item("arrow").get("model", "arrow"))
	RuneFx.it.add_child(m)
	var from := to + Vector3(0, b.K.tall * 0.42, 0) - w * 0.30
	var foot := _on_ground(to + w * 0.55)
	RuneFx.add(m, secs, func(n: Node3D, q: float, _dt: float) -> void:
		n.global_transform = Fight._shaft(foot, (foot - from).normalized())
		n.global_position = foot - (foot - from).normalized() * (0.75 if q < 0.97 else 0.9)
		n.scale = Vector3.ONE * 1.5)

## The Rain: a shaft for each who stands there, and the rest about the place.
static func _rains(at: Vector3, k: float) -> void:
	var n := int(Runes.num("rain", "n_"))
	var l := foes(at, 3.4, 4.0)
	l.sort_custom(func(a: Foe, b: Foe) -> bool: return int(RuneMarks.has(a, "bleeding")) > int(RuneMarks.has(b, "bleeding")))
	RuneFx.sound("rain", at, [["shoot", 1.0, 0.7], ["gust", 0.7, 1.4]])
	var covered: bool = Cave.inside() or Houses.room_at(at.x, at.z) != null
	var high := 5.0 if covered else 24.0
	var beside := 6 + n      # as many more fall about them that strike nobody, so that it is a rain
	for i in n + beside:
		var foe: Foe = l[i % l.size()] if i < n and l.size() and i % 3 != 2 else null
		var S := {"foe": foe, "to": at + Vector3(randf_range(-2.3, 2.3), 0, randf_range(-2.3, 2.3)), "down": false, "tail": RuneFx.rope(1.0), "t": -0.10 - i * (0.05 if n > 8 else 0.08)}
		if i >= n:
			var a := randf() * TAU
			S.to = at + Vector3(sin(a), 0, cos(a)) * randf_range(1.0, 3.6)
			S.t = -0.10 - randf() * n * 0.08
		(S.tail.material_override as ShaderMaterial).set_shader_parameter("wide", 0.035)
		var m := Fight._thing(Fight.item("arrow").get("model", "arrow"))
		m.scale = Vector3.ONE * 1.5
		RuneFx.it.add_child(m)
		m.visible = false
		S.tail.visible = false
		RuneFx.add(S.tail, 4.4)
		var lean := Vector3(randf_range(-0.12, 0.12), -1, randf_range(-0.12, 0.12)).normalized()
		RuneFx.add(m, 4.2, func(q: Node3D, _u: float, dt: float) -> void:
			S.t += dt
			if S.t < 0.0 or S.down: return
			if S.foe != null and is_instance_valid(S.foe) and S.foe.alive: S.to = S.foe.p
			var g := _on_ground(S.to)
			g.y = maxf(g.y, Sea.over(g.x, g.z, g.y) - 0.2)
			var fly := 0.46 if not covered else 0.12
			var left: float = 1.0 - S.t / fly
			q.visible = true
			q.global_basis = Fight._shaft(g, lean).basis.scaled(Vector3.ONE * 1.5)
			q.global_position = g - lean * (high * maxf(0.0, left) + 0.55)
			S.tail.visible = true
			RuneFx.stretch(S.tail, g - lean * (high * maxf(0.0, left + 0.35) + 1.0), q.global_position)
			if left > 0.0: return
			S.down = true
			S.tail.visible = false
			Snd.at(Fight._either("stick_ground", "arrow"), g, 0.7 if i < n else 0.35, randf_range(0.9, 1.15))
			Bits.burst("dust", g + Vector3(0, 0.05, 0), 3)
			if i >= n: return
			for b in foes(g, 0.55):
				hurt(b, Runes.num("rain", "d") * k, g - Vector3(lean.x, 0, lean.z) * 9.0 + Vector3(0.05, 0, 0), 0.9, "rain")
				Edge.strike(_chest(b), 0.2)
				Snd.at("stick_flesh", b.p, 0.8)
				if S.foe == b: q.visible = false)

## The Homecoming. What he threw is his again at once, so that nothing can lose it; what is seen comes flying through whoever stands between.
static func _comes_home(o: Dictionary, b: Foe, at: Vector3, u: Vector3, k: float) -> void:
	var most := int(Runes.num("homing", "most"))
	var d := float(o.d) * 0.75
	if not o.has("own"):      # an arrow: on to the next
		_seeks(o.it, at, b, u, most, d, [b])
		return
	o.gone_home = true
	for i in range(Fight._arrows.size() - 1, -1, -1):
		if is_same(Fight._arrows[i], o):
			if is_instance_valid(o.m): o.m.queue_free()
			Fight._arrows.remove_at(i)
	for q: Dictionary in Lying.thrown():      # (it had come to rest in the ground already)
		if q.its.has(o.it) and Vector2(q.x - at.x, q.z - at.z).length() < 12.0:
			Lying._gone(q)
			break
	var s: Dictionary = Play.S
	var h := him()
	if o.hand >= 0 and s.slots[o.hand] == null: s.slots[o.hand] = {"it": o.it, "n": 1}
	elif Play.give(o.it, 1, true) > 0: Lying.add(o.it, 1)      # no room for it: at his feet
	var S := {"at": at, "met": [], "over": false, "r": 0.0, "b": b}
	RuneFx.sound("homing", at, [["throw_axe", 1.2, 1.1]])
	var m := Fight._thing(Fight.item(o.it).get("model", o.it))
	RuneFx.it.add_child(m)
	RuneFx.add(m, 6.0, func(n: Node3D, q: float, dt: float) -> void:
		if S.over: return
		var g: Node3D = h.fig.grip.get("R")
		var to: Vector3 = g.global_position if g else h.p + Vector3(0, 1.2, 0)
		var before: Vector3 = S.at
		S.at = S.at.move_toward(to, 24.0 * dt)
		S.r += dt * 22.0
		var way := (to - before).normalized()
		n.global_transform = Fight._tumbling(S.at, way, S.r) if o.get("spin", 0.0) > 0.0 else Fight._shaft(S.at, -way)
		for f in foes(S.at, 0.8, 2.4):
			if f in S.met or is_same(f, S.b) and before.distance_to(at) < 2.0 or S.met.size() >= most and not RuneMarks.has(f, "bleeding"): continue
			S.met.append(f)
			hurt(f, d, S.at - way * 2.0, 1.3, "homing", {"sly": true})
			if not f.alive: Play.did("felled:" + o.it)
			Edge.strike(_chest(f), 0.6)
			Snd.at("hit", f.p, 1.0)
			Fight.hold(0.04)
		if S.at.distance_to(to) < 0.4 or q > 0.97:
			S.over = true
			n.visible = false
			Snd.say(Fight._either("axe_catch", "take"), 0.9)
			Play.wear()
			Fight.ask(UI, "dirty"))
	Fight.ask(UI, "dirty")

static func _seeks(what: String, at: Vector3, last: Foe, u: Vector3, left: int, d: float, met: Array) -> void:
	if left <= 0: return
	var next: Foe = null
	var m := 16.0
	for b in foes(at, 16.0, 6.0):
		if b in met or not clear(at + Vector3(0, 0.2, 0), _chest(b)): continue
		var e := b.p.distance_to(at) * (0.4 if RuneMarks.has(b, "bleeding") else 1.0)
		if e < m:
			m = e
			next = b
	if next == null: return
	met.append(next)
	var n := Fight._thing(Fight.item(what).get("model", what))
	n.scale = Vector3.ONE * 1.35
	RuneFx.it.add_child(n)
	var S := {"at": at, "v": (u + Vector3(0, 0.6, 0)).normalized() * 26.0, "over": false, "b": next}
	RuneFx.sound("homing", at, [["swish", 1.2, 1.5]])
	RuneFx.add(n, 2.5, func(q: Node3D, _u: float, dt: float) -> void:
		if S.over: return
		if not is_instance_valid(S.b) or not S.b.alive:
			S.over = true
			q.visible = false
			return
		var w: Foe = S.b
		var to := _chest(w)
		S.v = (S.v as Vector3).lerp((to - S.at).normalized() * 30.0, 1.0 - exp(-11.0 * dt))
		S.at += S.v * dt
		q.global_transform = Fight._shaft(S.at, S.v.normalized())
		q.scale = Vector3.ONE * 1.35
		if S.at.distance_to(to) > 0.7: return
		S.over = true
		q.visible = false
		hurt(w, d, S.at - S.v.normalized() * 3.0, 1.0, "homing", {"sly": true})
		Edge.strike(to, 0.3)
		Snd.at("stick_flesh", w.p, 0.9)
		_seeks(what, S.at, w, S.v.normalized(), left - 1, d, met))

## The Fire-bringer.
static func _burns(at: Vector3, b: Foe, k: float) -> void:
	var wide: float = Runes.num("fire", "wide")
	var g := _on_ground(at)
	if at.y - g.y > 2.6 and b == null: g.y = at.y      # high in a wall or a tree it burns there
	if Sea.over(g.x, g.z, g.y) - g.y > 0.3:
		Bits.splash(g.x, g.z, 1.0)
		return
	RuneFx.sound("fire", at, [["burn", 1.3, 0.9], ["thud", 0.8, 1.3]])
	Bits.burst("spark", at, 26, 0.3, 1.8)
	Bits.burst("ember" if Bits.KINDS.has("ember") else "spark", at + Vector3(0, 0.3, 0), 16, wide * 0.5, 1.2)
	RuneFx.fire(g, 1.5, 0.9)
	var on: bool = Runes.step("fire") > 1
	for i in 7:
		var a := i / 7.0 * TAU + randf() * 0.5
		var q := _on_ground(g + _dir(a) * wide * randf_range(0.45, 0.85))
		if absf(q.y - g.y) < 1.5: soon(0.05 + 0.02 * i, func() -> void: RuneFx.fire(q, randf_range(0.5, 0.8), 6.0 if on else randf_range(0.9, 1.5)))
	Fight.hold(0.06)
	for f in foes(g, wide): _alight(f, g, k)
	if on: for i in 11: soon(0.5 + i * 0.5, func() -> void: for f in foes(g, wide): if not RuneMarks.has(f, "burning"): RuneMarks.lay(f, "burning"))

static func _alight(f: Foe, g: Vector3, k: float) -> void:
	hurt(f, Runes.num("fire", "d") * k, g, 1.0, "fire")
	RuneMarks.lay(f, "burning")

## The Spider's line: he goes after it.
static func _draws(b: Foe, at: Vector3) -> void:
	var h := him()
	if h.down or h.fixed != null or h.heavy: return
	var far := h.p.distance_to(at)
	if far > Runes.num("line", "far") or far < 2.0:
		if far > 2.0: UI.note("Too far for the line")
		return
	h.one = {}
	h.step = null
	h.dash = {}
	Fight.draw = 0.0
	var S := {"to": at, "was": h.p, "slow": 0.0, "b": b}
	var rope := RuneFx.rope()
	_off_ground(h, 3.0)
	RuneFx.sound("line", h.p, [["bowdraw", 1.2, 1.5], ["dash", 0.9, 1.1]])
	Bits.cloud(h.p, Vector3.ZERO, 1.2)
	_begin("line", func(h_: Hero, dt: float) -> bool:
		if S.b != null and is_instance_valid(S.b): S.to = _chest(S.b)
		var hand := _left(h_)
		RuneFx.stretch(rope, hand, S.to, 0.0)
		var e: Vector3 = S.to - (h_.p + Vector3(0, 1.0, 0))
		var goes: float = (h_.p - S.was).length()
		S.was = h_.p
		S.slow = S.slow + dt if _run.t > 0.12 and goes < dt * 5.0 else 0.0
		if e.length() < 1.1 or S.slow > 0.10 or _run.t > 3.0: return false
		h_.ground = false
		h_.swim = false
		h_.v = e.normalized() * minf(21.0, 8.0 + _run.t * 60.0) + Vector3(0, Hero.MOVE.g * dt + (1.6 if e.length() > 4.0 else 0.0), 0)
		h_.yaw = lerp_angle(h_.yaw, atan2(e.x, e.z), 1.0 - exp(-16.0 * dt))
		h_._arc = 0.45
		return true, func() -> void:
			if is_instance_valid(rope): rope.queue_free()
			if h.down or h.swim: return
			var on_foe: bool = S.b != null and is_instance_valid(S.b) and S.b.alive and h.p.distance_to(S.b.p) < 3.0
			h.v = Vector3(h.v.x * 0.15, 4.6 if not on_foe else 1.5, h.v.z * 0.15) + _dir(h.yaw) * (2.2 if not on_foe else 0.0)      # a last haul: over the edge it hangs on
			if not on_foe: return
			var w: Foe = S.b
			var u := Vector3(w.p.x - h.p.x, 0, w.p.z - h.p.z).normalized()
			var like_stone: bool = Runes.step("line") > 1
			hurt(w, Runes.num("line", "d") * might() * (1.0 if like_stone else 0.4), h.p, 2.0 if like_stone else 1.4, "line")
			Fight.hold(0.10 if like_stone else 0.06)
			Snd.at("thud", w.p, 1.3, 0.8)
			if like_stone: RuneFx.quake(_on_ground(w.p), 1.8)
			if w.alive:
				w.push += u * (1.0 if _boss(w) else 5.0)
				if not _boss(w): w.stagger(1.4 if like_stone else 0.8))

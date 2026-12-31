extends "res://tests/fight_test.gd"
## The hard bound of his drawn steps (src/footwork.gd; Robin, 2026-12-31: "Its best if its snappy"): the same keys, out of a number, played with them and without, sixty to the second, and everything he is and may do laid
## side by side in every frame: every number, flag and word of Hero, of Fight (where his arrows and blades are, when the next blow may begin), his health and breath, and every foe's. One difference anywhere is a fault.
## The same without against without says whether the test itself can be trusted.   sh tools/run.sh bot=steps_same out=C:/folder [n=4] [secs=40] [seed=1] most=900
const Footwork := preload("res://src/footwork.gd")
const KITS := [
	{"n": "bare", "arms": [], "who": {}}, {"n": "sword and shield", "arms": ["ironSword"], "shield": true, "who": {"axeman": 1}}, {"n": "the great axe", "arms": ["daneAxe"], "who": {"axeman": 2}},
	{"n": "torch", "arms": ["torch"], "who": {"wolf": 2}}, {"n": "bow", "arms": ["elmBow"], "who": {"boar": 1}}, {"n": "throwing axes", "arms": ["throwAxe"], "shield": true, "who": {"farmer": 1}},
	{"n": "spear", "arms": ["flintSpear"], "shield": true, "who": {"spearman": 1}}, {"n": "a beast on his shoulders", "arms": ["ironSword"], "who": {}, "load": "wolf"}, {"n": "every weapon in turn", "arms": ["stoneAxe", "ironSword", "daneAxe", "elmBow", "flintSpear", "torch"], "shield": true, "who": {"axeman": 1, "wolf": 1}}]
## only drawn: where he is in his stride and which foot goes first in a leap, where a hand is led, and where the point of the blade is and goes (for the streak, the gash and the way one struck reels)
const DRAWN := ["gait", "lead", "reach", "_bend", "_bow", "_was_tip", "_along", "_trails",
	"pitch"]      # how far he bends to what lies low: only stance.gd and his body ask it, and it goes by the place of one who has fallen as well

var hero_has: Array[String] = []
var fight_has: Array[String] = []
var play_has: Array[String] = []

func play() -> void:
	seed(1)
	Fight.start()
	Beasts.tick(0.0)
	Arena.O.wear = "leather"
	Arena.O.arms = ["woodSword"]
	Arena.O.safe = true
	Arena.start()
	main.sky.hour = 12.0
	for q: Dictionary in main.hero.get_property_list():
		if q.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and not q.name in DRAWN: hero_has.append(q.name)
	for l: String in FileAccess.get_file_as_string("res://src/fight.gd").split("\n"):
		if l.begins_with("static var ") and not l.substr(11).split(" ")[0].trim_suffix(":") in DRAWN: fight_has.append(l.substr(11).split(" ")[0].trim_suffix(":"))
	for l: String in FileAccess.get_file_as_string("res://src/play.gd").split("\n"):
		if l.begins_with("static var "): play_has.append(l.substr(11).split(" ")[0].trim_suffix(":"))
	say("asked in every frame: %d things of Hero, %d of Fight" % [hero_has.size(), fight_has.size()])
	var frames := roundi(float(main.args.get("secs", "40")) * 60.0)
	var many := int(main.args.get("n", "4"))
	var first := int(main.args.get("seed", "1"))
	for kit: Dictionary in KITS:
		if main.args.has("only") and not String(main.args.only) in kit.n: continue
		var seen := {}
		var bad := 0
		var hand0 := [0, 0.0, 0.0, 0.0]
		var hand1 := [0, 0.0, 0.0, 0.0]
		var began := {}
		for s in many:
			var L := []
			var H := []
			for way: String in ["again", "old", "old", "new"]:      # (once first, so that each of the three comes after the same)
				Footwork.off = way != "new"
				var log_ := await _keys(kit, first + s, frames, seen if way == "new" else {})
				if way == "again": continue
				L.append(log_)
				H.append(_hand)
				if way == "new": for q: String in _began: began[q] = began.get(q, 0) + _began[q]
			_apart(H[0], H[1], hand0)
			_apart(H[1], H[2], hand1)
			if main.args.has("real"):
				say("%s, seed %d, the hand as it is drawn: without against without %s; WITH against without %s" % [kit.n, first + s, _far(L[0], L[1]), _far(L[1], L[2])])
				continue
			if main.args.has("why"): say("%s, seed %d: without against without %s; WITH against without %s" % [kit.n, first + s, _far(L[0], L[1]), _far(L[1], L[2])])
			var one := _differ(L[0], L[1])
			want(one == "", "%s, seed %d: without against without: %s" % [kit.n, first + s, one if one else "the same"])
			var two := _differ(L[1], L[2])
			if two != "": bad += 1
			want(two == "", "%s, seed %d: with against without: %s" % [kit.n, first + s, two if two else "the same"])
		if hand1[3] > 0.0: say("   (the way a thrust, a fist or a throw goes, which Fight does not ask for: %.1f degrees; without against without %.1f)" % [hand1[3], hand0[3]])
		say("%-26s %d frames by %d: %s; meanwhile %s; drawn: %s. The hand as a blow lands or a thing is thrown, %d times: at the most %.1f cm and %.1f degrees from where it is without (without against without %.1f and %.1f)" % [kit.n, frames, many, "(real=1: see above)" if main.args.has("real") else "no difference in any" if bad == 0 else "%d of them differ" % bad, _told(seen), _told(began), hand1[0], hand1[1] * 100.0, hand1[2], hand0[1] * 100.0, hand0[2]])
	Footwork.off = false

static func _apart(a: Array, b: Array, into: Array) -> void:
	for i in mini(a.size(), b.size()):
		if a[i][0] != b[i][0]: return
		into[0] += 1
		into[1] = maxf(into[1], (a[i][1] as Vector3).distance_to(b[i][1]))
		var off := rad_to_deg((a[i][2] as Vector3).angle_to(b[i][2]))
		if a[i][3] in ["spear", "fist", ""]: into[3] = maxf(into[3], off)      # (Fight asks nothing of the way these go)
		else: into[2] = maxf(into[2], off)
		if off > 25.0: print("  far apart: frame %d, %s, %.0f degrees, the point goes %.1f cm in that sixtieth" % [a[i][0], a[i][3], off, a[i][4] * 100.0])

static func _told(d: Dictionary) -> String: return ", ".join(d.keys().map(func(k: String) -> String: return "%s %d" % [k, d[k]]))

## Everything of him, of the fight and of the eye is what it was as this kit was first tried, to the last digit: each run begins from the same.
var _kept := {}
func _as_it_was(kit: String) -> void:
	var first: bool = not _kept.has(kit)
	if first: _kept[kit] = {}
	var all := {"hero": [main.hero, hero_has + ["gait", "lead"]], "play": [Play as Script, play_has], "fight": [Fight as Script, fight_has], "view": [main.view, main.view.get_property_list().filter(func(q: Dictionary) -> bool: return q.usage & PROPERTY_USAGE_SCRIPT_VARIABLE).map(func(q: Dictionary) -> String: return q.name)]}
	for k: String in all: for n: String in all[k][1]:
		var x: Variant = all[k][0].get(n)
		if first:
			if typeof(x) in [TYPE_BOOL, TYPE_INT, TYPE_FLOAT, TYPE_STRING, TYPE_VECTOR2, TYPE_VECTOR3]: _kept[kit][k + n] = x
			elif x is Array and x.all(func(q: Variant) -> bool: return typeof(q) in [TYPE_FLOAT, TYPE_INT]): _kept[kit][k + n] = x.duplicate()
		elif _kept[kit].has(k + n):
			var y: Variant = _kept[kit][k + n]
			if y is Array: (x as Array).assign(y)
			else: all[k][0].set(n, y)
	Beasts._steps = 0      # (whose turn it is among the beasts goes by this count, and when they may strike by the clock)
	Beasts._down_t = 0.0
	Foes.clock = 0.0
	Foes.turns.last = -9.0
	for a in Fight._arrows: if is_instance_valid(a.get("m")): a.m.queue_free()
	Fight._arrows.clear()
	Play.S.lying = []
	Play.S.st = Play.max_st()
	Play.S.hp = Play.max_hp()

var _began := {}

## The same keys for the same number: he runs, sprints, walks, stops, turns, leaps, strikes, guards, dodges, throws and changes weapon, now slowly, now hammering.
func _keys(kit: Dictionary, s: int, frames: int, seen: Dictionary) -> Array:
	var h: Hero = main.hero
	Arena.O.who = kit.who
	he(kit.arms, "leather", kit.get("shield", false))
	_empty()
	Arena.clear()
	Arena._to_ring()
	main.hands.drop()
	main.hands.jump = false
	main.hands.walk_on = false
	main.hands.sneak_on = false
	h.v = Vector3.ZERO
	seed(s)
	for i in 90: _beat()      # what was before is over
	_put(kit)
	_as_it_was(kit.n)
	Arena.begin(kit.who)
	seed(s)
	rng.seed = s * 7919 + 13
	var I: Hands = main.hands
	var k := I.k
	var log_ := []
	var pace_ := 0.2
	var was := ""
	_began = {}
	_hand = []
	for i in frames:
		if i % 300 == 0: pace_ = [0.06, 0.2, 0.7][rng.randi() % 3]      # hammering, playing, strolling
		if rng.randf() < 1.0 / 60.0 / pace_:
			match rng.randi() % 18:
				0, 1, 2, 3, 14, 15, 16, 17:      # one way to go, or none
					for q in ["w", "a", "s", "d"]: k[q] = 0.0
					if rng.randf() < 0.65: k[["w", "a", "s", "d"][rng.randi() % 4]] = 1.0
					if rng.randf() < 0.3: k[["w", "a", "s", "d"][rng.randi() % 4]] = 1.0
				4: k.shift = 1.0 - k.shift
				5:
					if rng.randf() < 0.5: I.jump = true
				6, 7:
					Fight.press(true)
					if rng.randf() < 0.7: Fight.press(false)
				8: Fight.press(false)
				9: Fight.guard(not Fight.rmb)
				10: Fight.dash()
				11:
					if rng.randf() < 0.3: I.sneak_on = not I.sneak_on
					elif rng.randf() < 0.3: I.walk_on = not I.walk_on
				12: main.view.yaw += rng.randf_range(-2.6, 2.6)
				13:
					if (kit.arms as Array).size() > 1: Play.use(rng.randi() % 6)
					elif rng.randf() < 0.4: Fight.throw_it()
		main.view.yaw += 0.02 * sin(i * 0.05)
		if I.sneak_on and rng.randf() < 0.03: I.sneak_on = false
		_at = i
		_beat()
		if h.body.steps.kind != was:
			was = h.body.steps.kind
			if was: _began[was] = _began.get(was, 0) + 1
		if not h.one.is_empty():
			var n: String = "blows" if h.one.has("blow") else "other deeds"
			if h.one.get("t", 1.0) < 0.02: seen[n] = seen.get(n, 0) + 1
		if way_down(h): seen.leaps = seen.get("leaps", 0) + 1
		if h.dash and h.dash.t < 0.017: seen.dodges = seen.get("dodges", 0) + 1
		log_.append(_now())
		if main.args.has("tell") and absi(i - int(main.args.tell)) < 5:
			var g: Node3D = h.fig.grip.get("R")
			print("T %s %d pitch %.12f at %s one %s dash %s cut %s along %s | " % [Footwork.off, i, h.pitch, "nobody" if not is_instance_valid(h.one.get("foe")) else "%s alive %s y %.9f" % [h.one.foe.k, h.one.foe.alive, h.one.foe.p.y], h.one.get("name", h.one.keys()), not h.dash.is_empty(), Fight._cut.get("tool", "") if Fight._cut else "", Fight._along], ", ".join(Beasts.list.map(func(b: Foe) -> String: return "%s %s %s v %s hp %.2f p %s" % [b.k, b.st, b.alive, b.get("v"), b.hp, b.p])))
		if i % 600 == 0: await get_tree().process_frame
	log_.append([randi()])      # and chance itself has been asked as often
	secs_played += frames / 60.0
	return log_

var _stood := true
func way_down(h: Hero) -> bool:
	var leapt := _stood and not h.ground
	_stood = h.ground
	return leapt

func _empty() -> void:
	for b: Foe in Fight.loads():
		b.held = false
	if Fight.loads(): Fight.set_down()
	for i in 80: _beat()
	for b: Foe in Beasts.list.duplicate(): Beasts.gone(b)

func _by_rule() -> void:
	if main.args.has("real"): return      # (real=1: Fight asks the hand as it is drawn, as in the game)
	var h: Hero = main.hero
	var g: Node3D = h.fig.grip.get("R")
	if g: g.global_transform = Transform3D(Basis(Vector3.UP, h.yaw + 1.2 - 5.0 * float(h.one.get("t", 0.0))) * Basis(Vector3.RIGHT, 1.2), h.p + Vector3(sin(h.yaw) * 0.4, 1.3, cos(h.yaw) * 0.4))

## Where the drawn hand is as a blow lands or a thing leaves it, and the way the blade goes there: [frame, hand, way].
var _hand := []
var _tip := Vector3.ZERO
var _at := 0
func _feel() -> void:
	var h: Hero = main.hero
	var g: Node3D = h.fig.grip.get("R")
	if g == null: return
	var tip := g.global_transform * Vector3(0, 0.7, 0)
	var o := h.one
	if o.has("hit") and o.has("dur") and o.has("t"):
		var at: float = o.dur * o.hit
		if o.t >= at and o.t - T * 1.01 < at: _hand.append([_at, g.global_position, (tip - _tip).normalized(), Fight._cut.get("kind", "") if Fight._cut else "", tip.distance_to(_tip)])
	_tip = tip

func _put(kit: Dictionary) -> void:
	if not kit.has("load"): return
	var b := Beasts.make(kit.load, main.hero.p.x, main.hero.p.z - 1.0, {"once": true})
	b.hurt(9999.0, main.hero.p, 0.0, {})
	for i in 150: _beat()
	Fight.take_up(b)
	for i in 90: _beat()
	want(Fight.carrying() != null, "he has the beast on his shoulders (%s, %s)" % [b.alive if is_instance_valid(b) else "gone", main.hero.one.get("name")])

## Fight asks the drawn hand two things: which way the blade goes as it lands (a man is thrown a little that way), and where a thrown thing leaves it. So that every frame can be laid beside the other the hand is here put where
## a rule has it while Fight asks; how far the drawn one is from where it would be without the steps, just when a blow lands or a thing is thrown, is measured by itself (`_hand`).
func _beat() -> void:
	var dt := Fight.flow(T)
	main.clock += T
	_by_rule()
	Fight.tick(dt, T)
	main.hero.tick(dt)      # (a thing leaves his hand in here; then he is drawn anew)
	_feel()
	_by_rule()
	Fight.after(dt, T)
	main.view.tick(T, main.hero, Fight.near)
	Beasts.tick(dt)
	Arena.tick(dt)
	Play.tick(dt)

## Everything there is to say of him now, each with its name.
func _now() -> Array:
	var h: Hero = main.hero
	var L := []
	for n in hero_has: _flat("hero." + n, h.get(n), L, 0)
	var F: Script = Fight as Script
	for n in fight_has: _flat("fight." + n, F.get(n), L, 0)
	_flat("may.strike", Fight._can() and Fight._free(h.one) and h.dash.is_empty(), L, 0)
	_flat("may.guard", Fight._can() and Fight._free(h.one, true) and h.dash.is_empty(), L, 0)
	_flat("hp", Play.S.hp, L, 0)
	_flat("breath", Play.S.st, L, 0)
	_flat("eye", main.cam.global_transform, L, 0)
	for b: Foe in Beasts.list:
		var who := "foe." if b.alive else "fallen."
		for n in ["k", "alive", "hp"]: _flat("foe." + n, b.get(n), L, 0)
		if b.alive or main.args.has("fallen"): for n in ["p", "yaw", "st", "t", "bal", "open"]: _flat(who + n, b.get(n), L, 0)      # (one who has fallen lies as his body fell, out of the pose he was drawn in)
	return L

func _flat(n: String, x: Variant, L: Array, deep: int) -> void:
	match typeof(x):
		TYPE_BOOL, TYPE_INT, TYPE_FLOAT, TYPE_STRING, TYPE_VECTOR2, TYPE_VECTOR3, TYPE_QUATERNION, TYPE_TRANSFORM3D, TYPE_NIL:
			L.append(n)
			L.append(x)
		TYPE_DICTIONARY:
			if deep < 3: for k in x: _flat(n + "." + str(k), x[k], L, deep + 1)
		TYPE_ARRAY:
			if deep < 3: for i in mini(12, x.size()): _flat("%s.%d" % [n, i], x[i], L, deep + 1)

## What is not the same when Fight asks the drawn hand: since when, and of whom first; and how far apart he and the living foes come in the end.
func _far(a: Array, b: Array) -> String:
	var first := {}
	for i in mini(a.size(), b.size()):
		if a[i] == b[i]: continue
		if a[i].size() != b[i].size():
			first["(more or fewer things)"] = i
			break
		for j in range(1, a[i].size(), 2):
			if typeof(a[i][j]) == typeof(b[i][j]) and a[i][j] == b[i][j]: continue
			if not first.has(a[i][j - 1]): first[a[i][j - 1]] = [i, a[i][j].distance_to(b[i][j]) if a[i][j] is Vector3 and b[i][j] is Vector3 else 0.0]
	if first.is_empty(): return "the same"
	var his := first.keys().filter(func(k: String) -> bool: return k in HIS)
	var foes := 0.0
	var leaves := 0.0
	for i in mini(a.size(), b.size()):
		if a[i].size() != b[i].size(): break
		for j in range(1, a[i].size(), 2): if a[i][j - 1] is String and a[i][j] is Vector3 and b[i][j] is Vector3:
			if a[i][j - 1] == "foe.p": foes = maxf(foes, a[i][j].distance_to(b[i][j]))
			elif String(a[i][j - 1]).ends_with(".start"): leaves = maxf(leaves, a[i][j].distance_to(b[i][j]))
	return "%s of his own%s; a thrown thing left %.1f cm beside, a foe came %.1f cm beside; first %s" % ["NOTHING" if his.is_empty() else ", ".join(his), "" if his.is_empty() else " since frame %s" % [first[his[0]]], leaves * 100.0, foes * 100.0, ", ".join(first.keys().slice(0, 2))]
const HIS := ["hero.p", "hero.v", "hero.yaw", "hero.speed", "hero.ground", "hero.look", "may.strike", "may.guard", "hp", "breath"]

## The first thing that is not the same, and when.
func _differ(a: Array, b: Array) -> String:
	for i in a.size():
		if a[i] == b[i]: continue
		if a[i].size() != b[i].size():
			for j in mini(a[i].size(), b[i].size()):
				if typeof(a[i][j]) != typeof(b[i][j]) or a[i][j] != b[i][j]: return "in frame %d there is %s against %s" % [i, a[i][j], b[i][j]]
			return "in frame %d there is more to say of one" % i
		for j in a[i].size():
			if typeof(a[i][j]) == typeof(b[i][j]) and a[i][j] == b[i][j]: continue
			var all := []
			for q in range(1, a[i].size(), 2): if a[i][q] != b[i][q]: all.append(a[i][q - 1])
			return "in frame %d %s is %s against %s (%d things: %s)" % [i, a[i][j - 1] if j else "chance", a[i][j], b[i][j], all.size(), ", ".join(all.slice(0, 8))]
	return ""

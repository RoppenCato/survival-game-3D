extends "res://tests/wayne2.gd"
## The wrong way down from the lodger's hall, fought as Wayne, QA fights (his hands, his third of a second), in the gear of one who begins chapter 2, with everybody down there as in the game:
##   T=500 sh tools/run.sh water=north bot=lair most=480 [n=6] [react=0.33] [every=0] out=C:/folder [only=down,past,on]
## down: he stands at the dark way out of the hall, the lodger far behind him, goes into the lair and stays until nobody is at him. past: he comes in from the Ice Hall and runs by the lodger into it.
## how=guard,dash,shield: with the torch lit and the guard asked for all the same, as Wayne did it (a torch takes the shield's hand: nothing is stopped); with the torch, springing aside; or in the dark with the shield.
## on: from the lair on past the gallery to the Warm Hall, whom he meets on the way. Each of n rounds is told: how long, his health, whom he felled, how many were awake at once and how near the lodger came.

const DOWN := [Vector2(25, 112), Vector2(17, 108.5), Vector2(12, 105), Vector2(4, 101)]
const PAST := [Vector2(52, 104), Vector2(46, 109), Vector2(40, 110.5), Vector2(33, 112)]
const ON := [Vector2(-3, 95), Vector2(-7, 88), Vector2(-12, 80), Vector2(-17, 70), Vector2(-20, 60)]

var _most_awake := 0
var _brute := 99.0
var _how := "guard"

func play() -> void:
	every = float(main.args.get("every", "0"))
	react = float(main.args.get("react", "0.33"))
	Play.trial = true
	await until(func(): return not h().one.get("root", false), 20.0)
	for both: Array in _all():
		var part: String = both[0]
		_how = both[1]
		var W: Array = DOWN if part == "down" else PAST + DOWN if part == "past" else DOWN + ON
		var L := []
		for i in int(main.args.get("n", "6")): L.append(await _round_(part + ", " + _how, W, part == "past"))
		var won := L.filter(func(o): return not o.fell)
		var A := func(k: String) -> String:
			var v := L.map(func(o): return float(o[k]))
			v.sort()
			return "%.0f (%.0f to %.0f)" % [v.reduce(func(a, b): return a + b, 0.0) / v.size(), v[0], v[-1]]
		say("== %s, %s: %d of %d rounds stood; seconds %s; health lost %s; drinks and food %s; awake at once at most %d; the lodger no nearer than %.0f m" % [part, _how, won.size(), L.size(), A.call("secs"), A.call("lost"), A.call("ate"),
			L.map(func(o): return o.awake).max(), L.map(func(o): return o.brute).min()])

func _all() -> Array:
	var o := []
	for part: String in String(main.args.get("only", "down,past")).split(","):
		for w: String in String(main.args.get("how", "guard,dash,shield")).split(","): o.append([part, w])
	return o

func _round_(part: String, W: Array, past: bool) -> Dictionary:
	Cave.leave(true)
	Stair.mem().dead = {}
	Play.S.gear = Starts.GEAR.duplicate()
	if _how == "dash": Play.S.gear.shield = null
	Play.S.slots.fill(null)
	Starts._fill(Play.S.slots, Starts.BAG)
	Play.S.flints = 40
	Play.S.away = false
	Play.wear()
	await tp(Cave.MOUTH.x, Cave.MOUTH.z + 6.0, Cave.MOUTH.x, Cave.MOUTH.z)
	Cave.enter()
	await until(func(): return Cave.inside() and UI.fading == null, 6.0)
	await tp(Cave.AT.x + W[0].x, Cave.AT.z + W[0].y, Cave.AT.x + W[1].x, Cave.AT.z + W[1].y)
	Play.S.buffs = {}
	Play.S.hp = Play.max_hp()
	Play.S.st = Play.max_st()
	_most_awake = 0
	_brute = 99.0
	hurt = {}
	falls = []
	_hp = Play.S.hp
	var had := _food()
	var full := Play.max_hp()
	if (_how != "shield") != bool(h().torch_on): tap(KEY_T)
	await secs(0.6)
	var t0 := secs_played
	var low := full
	for i in range(1, W.size()):
		if h().down: break
		await go(Cave.AT.x + W[i].x, Cave.AT.z + W[i].y, 1.4, 14.0, func(): return h().down or not past and not _foes(9.0).is_empty())
		if _foes(9.0) and (not past or i >= PAST.size()): await brawl(120.0)
		low = minf(low, Play.S.hp)
	if not h().down:
		await until(func(): return h().down or not _foes(20.0).is_empty(), 6.0)      # he looks about him
		if _foes(20.0): await brawl(120.0)
	var o := {"secs": secs_played - t0, "fell": h().down, "lost": hurt.values().reduce(func(a, b): return a + b, 0.0), "ate": had - _food(), "awake": _most_awake, "brute": _brute}
	var dead: Array = Stair.mem().get("dead", {}).keys()
	say("   %s: %s after %.0f s with %.0f of %.0f health; lost %s; ate %d; felled %s; %d awake at once; the lodger %.0f m off at the nearest; at %.0f, %.0f" % [part, "falls" if o.fell else "stands", o.secs, Play.S.hp, full, hurt, o.ate, dead, _most_awake, _brute, h().p.x - Cave.AT.x, h().p.z - Cave.AT.z])
	_stop()
	if h().down: await until(func(): return not h().down and UI.fading == null, 30.0)
	await secs(1.0)
	return o

## One who hangs in the dark and has not noticed him is nobody's fight yet.
func _foes(within: float) -> Array: return super(within).filter(func(b): return b.st != "lurk")

func _food() -> int:
	var n := 0
	for it: String in ["healingDrink", "venisonBerries", "roastVenison"]: n += Play.count(it)
	return n

func _note() -> void:
	super()
	if not Cave.inside(): return
	var c := 0
	for b in Beasts.list:
		if not b.alive or not b.K.get("foe", false): continue
		if b.k == "brute": _brute = minf(_brute, b.p.distance_to(h().p))
		if not b.calm() and b.st != "lurk" and b.d < 40.0: c += 1
	_most_awake = maxi(_most_awake, c)

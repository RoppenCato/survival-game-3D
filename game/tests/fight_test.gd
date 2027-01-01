extends Bot
## The fight measured by script, in the ring:   sh tools/run.sh bot=fight_test out=C:/folder [only=blows,pace,parry,bow,boar,pack,still,men,bear,points,crash] [n=12] most=300
## Only the fight's own parts are stepped, sixty to the second, so that many fights are fought in a minute. The tables go into docs/state/combat.md.
## A player here is one number, his skill: how often he sees a blow coming and does something about it (0: never, he only hammers; 1: always).

const T := 1.0 / 60.0
const PARTS := ["blows", "pace", "parry", "bow", "boar", "pack", "still", "men", "bear", "points", "crash"]

var N := 12
var early := 0.15          ## he means to answer a blow this long before it lands, give or take a twentieth of a second
var rng := RandomNumberGenerator.new()

func play() -> void:
	N = int(main.args.get("n", "12"))
	early = float(main.args.get("early", "0.15"))
	rng.seed = int(main.args.get("seed", "5"))
	seed(rng.seed)
	Fight.start()
	Beasts.tick(0.0)
	Arena.O.wear = "rags"
	Arena.O.arms = ["woodSword"]
	Arena.start()
	Main.it.sky.hour = 12.0
	for p: String in String(main.args.get("only", ",".join(PARTS))).split(","):
		say("== " + p)
		await call("_" + p)

# ---------------------------------------------------------------- time

func beat(n := 1) -> void:
	for i in n:
		var dt := Fight.flow(T)
		main.clock += T
		Fight.tick(dt, T)
		main.hero.tick(dt)
		Fight.after(dt, T)
		Beasts.tick(dt)
		Arena.tick(dt)
		Play.tick(dt)
		secs_played += T
		_n += 1
		if _n % 600 == 0: await get_tree().process_frame

func he(arms: Array, wear := "rags", shield := false) -> void:
	Arena.O.arms = arms
	Arena.O.wear = wear
	Arena.O.shield = shield
	Arena.gear()
	Fight.let_go()
	Fight.chain_t = 0.0
	Play._later.clear()      # a death leaves his waking at home waiting: it must not go off in the next fight
	UI.fading = null
	var a: Hero = main.hero
	a.down = false
	a.fixed = null
	a.one = {}
	a.dash = {}
	a.shove = null
	a.step = null
	Play.S.hp = 100.0
	Play.S.st = 100.0

## One before him, so far off, that does nothing of its own.
func post(kind: String, d: float) -> Foe:
	Arena.clear()
	main.hero.place(Arena.at, PI)
	main.view.yaw = PI
	var b := Arena.put(kind, Arena.at.x, Arena.at.z - d)
	b.dummy = true
	b.st = "rest"
	b.t = 99.0
	b.see = 0.0
	b.yaw = 0.0
	b.hp = 9999.0
	b.most = 9999.0
	Arena.foes = [b]
	return b

func row(a: Array) -> void: print("| " + " | ".join(a.map(func(q: Variant) -> String: return "%.0f" % q if q is float else str(q))) + " |")

# ---------------------------------------------------------------- one blow at a time

## What each weapon does: when it lands after the press, how hard, how many it takes.
func _blows() -> void:
	row(["Weapon", "lands after (s)", "light", "last of three", "heavy", "blows for a farmer (45)", "a wolf", "a boar (58)"])
	for w: String in ["", "stoneAxe", "woodSword", "cudgel", "torch", "stoneSpear", "flintAxe", "flintSpear", "ironSword", "raidAxe", "raidSpear"]:
		he([w] if w else [])
		var b := post("farmer", 1.7)
		await beat(30)
		var hits := []
		var when := 0.0
		for i in 3:
			var hp := b.hp
			b.open = 0.0
			b.bal = 0.0
			b.st = "rest"
			b.t = 99.0
			Fight.press(true)
			Fight.press(false)
			for k in 60:
				await beat()
				if b.hp < hp - 0.1:
					if i == 0: when = (k + 1) * T
					break
			hits.append(hp - b.hp)
			for k in 60:
				if Fight._free(main.hero.one): break
				await beat()
		var heavy := 0.0
		if Fight.hand_kind() in ["sword", "spear"]:
			b = post("farmer", 1.7)
			Play.S.st = 100.0
			await beat(60)
			Fight.press(true)
			await beat(50)
			b.open = 0.0
			b.bal = 0.0
			b.hp = 9999.0
			Fight.press(false)
			await beat(40)
			heavy = 9999.0 - b.hp
		var one: float = hits[0]
		var of := func(hp: float) -> int: return ceili(hp / maxf(0.1, one))
		row([w if w else "bare hands", "%.2f" % when, "%.1f" % one, "%.1f" % hits[2], "%.1f" % heavy if heavy else "-", of.call(45.0), of.call(Beasts.KIND.wolf.hp), of.call(58.0)])
	# early presses, and what lets go of a blow
	he(["woodSword"])
	var b := post("farmer", 1.6)
	await beat(30)
	var L := []
	var hp := b.hp
	var t := 0.0
	for k in 180:
		if k % 8 == 0:
			Fight.press(true)
			Fight.press(false)
		b.st = "rest"
		b.t = 99.0
		b.open = 0.0
		await beat()
		t += T
		if b.hp < hp - 0.1:
			L.append("%.2f" % t)
			hp = b.hp
	print("hammering eight times a second, blows land at: ", ", ".join(L), "; breath left %.0f" % Play.S.st)
	for early in [2, 6, 12]:
		he(["woodSword"])
		b = post("farmer", 1.6)
		await beat(30)
		Fight.press(true)
		Fight.press(false)
		await beat(early)
		Fight.dash()
		var k := 0
		while main.hero.dash.is_empty() and k < 60:
			await beat()
			k += 1
		print("dash pressed %d ms into a blow: he dashes %d ms after the press" % [early * 1000 / 60, k * 1000 / 60])
	for early in [2, 12]:
		he(["woodSword"], "rags", true)
		b = post("farmer", 1.6)
		await beat(30)
		Fight.press(true)
		Fight.press(false)
		await beat(early)
		Fight.guard(true)
		var k := 0
		while not main.hero.guarding and k < 60:
			await beat()
			k += 1
		print("guard pressed %d ms into a blow: it is up %d ms after the press" % [early * 1000 / 60, k * 1000 / 60])
	var far := []
	for i in range(8, 36, 3):
		he(["woodSword"])
		b = post("farmer", i / 10.0)
		await beat(20)
		Fight.press(true)
		Fight.press(false)
		await beat(30)
		far.append("%.1f %s" % [i / 10.0, "hits" if b.hp < 9999.0 else "misses"])
	print("reach of a light blow with the step in it, from middle to middle: ", ", ".join(far))

## The pace of each kind (Robin, 2026-12-31: "Maybe dagger should be the speeed of the sword, and the sword be slowed down by half?"): how often it lands when hammered, that a press is answered at once all the same, and
## that what is slow can be let be: a guard, a push and a dash come out of the drawing back, and it has cost nothing.
func _pace() -> void:
	var much := {}
	var first := {}
	for w: String in ["woodSword", "tuskDagger", "flintAxe", "flintSpear", "cudgel", "daneAxe", "longSword"]:
		he([w])
		var b := post("farmer", 1.6)
		await beat(60)
		var n := 0
		first[w] = 0.0
		for k in 600:
			if k % 8 == 0:
				Fight.press(true)
				Fight.press(false)
			b.p = main.hero.p + Vector3(sin(main.hero.yaw), 0, cos(main.hero.yaw)) * 1.3
			b.push = Vector3.ZERO
			b.st = "rest"
			b.t = 99.0
			b.open = 0.0
			b.hp = 9999.0
			Play.S.st = 100.0
			await beat()
			if b.hp < 9998.9:
				n += 1
				if first[w] == 0.0: first[w] = (k + 1) * T
		much[w] = n / 10.0
		var said := Fight.pace(w)
		want(absf(said - much[w]) < much[w] * 0.12, "%s: %.1f blows a second, the first %.2f s after the press; its card says %.1f" % [w, much[w], first[w], said])
	want(absf(much.woodSword / much.tuskDagger - 0.5) < 0.06, "the sword strikes half as often as the dagger")
	want(first.woodSword < 0.15 and first.tuskDagger < 0.15, "and answers the press as soon")
	want(much.tuskDagger >= much.flintSpear and much.flintSpear > much.flintAxe and much.flintAxe > much.woodSword and much.woodSword > much.longSword and much.longSword > much.daneAxe, "quickest the knife, then spear, axe, sword and what takes both hands")
	for how: String in ["guard", "push", "dash"]:
		he(["woodSword"], "rags", true)
		post("farmer", 1.6)
		await beat(60)
		for i in 2:      # the first lands, the second is kept and is being drawn back for
			Fight.press(true)
			Fight.press(false)
			await beat(12)
		for i in 60:
			if Fight._drawing(main.hero.one) and main.hero.one.t > 0.1: break
			await beat()
		var drawn: bool = Fight._drawing(main.hero.one)
		var st: float = Play.S.st
		var hits: int = Fight.stat.hits
		if how == "dash": Fight.dash()
		else: Fight.guard(true)
		if how == "push": Fight.press(true)
		var k := 0
		while not (main.hero.guarding if how == "guard" else main.hero.one.has("bash") if how == "push" else not main.hero.dash.is_empty()) and k < 60:
			await beat()
			k += 1
		var paid: float = st + 10.0 - Play.S.st - {"guard": 0.0, "push": Fight.COST.bash, "dash": Fight.COST.dash}[how]
		await beat(3)
		want(drawn and k < 3 and absf(paid) < 1.0 and Fight.stat.hits == hits, "a %s comes out of the drawing back after %d frames, and the blow is not paid for (%.1f)" % [how, k, paid])
		Fight.let_go()
		await beat(60)
	he(["woodSword"], "rags", true)
	var q := post("farmer", 1.6)
	await beat(60)
	Fight.press(true)
	Fight.press(false)
	await beat(10)
	Fight.press(true)
	Fight.press(false)
	Fight.guard(true)
	var hits: int = Fight.stat.hits
	await beat(90)
	want(Fight.stat.hits <= hits and main.hero.guarding, "a guard put up forgets the blow that waited its turn")
	Fight.let_go()
	await beat(30)
	hits = Fight.stat.hits
	for i in 3:
		Fight.press(true)
		Fight.press(false)
		await beat(60)
	want(Fight.stat.hits == hits + 3 and q.alive, "one press is one blow: %d for 3" % (Fight.stat.hits - hits))

## When a guard raised before a blow lands throws it back, takes it, or comes too late; and the same for the dash.
## What a blow does to the man it strikes: how far it throws him, and how far his head goes over his hips, back and the way the blade went. In centimetres.
func _throw() -> void:
	row(["Blow of the wooden sword", "thrown back", "aside", "head back", "head aside", "most of it after (s)", "stands as before after (s)"])
	for n: String in ["first", "second", "last", "heavy"]:
		he(["woodSword"])
		var b := post("sword", 1.7)
		b.hp = 9999.0
		for k in 60:
			b.st = "rest"
			b.t = 9.0
			await beat()
		Fight.chain = {"first": -1, "second": 0, "last": 1, "heavy": 0}[n]
		Fight.chain_t = 0.5
		Fight.press(true)
		if n == "heavy": await beat(45)
		Fight.press(false)
		var hp := b.hp
		while b.hp == hp: await beat()
		var from := b.p
		var u := Vector2(b.p.x - main.hero.p.x, b.p.z - main.hero.p.z).normalized()
		var side := Vector2(-u.y, u.x)
		var rest := _over(b)
		var most := Vector2.ZERO
		var when := 0.0
		var still := 0.0
		for k in 60:
			await beat()
			b.st = "rest"
			b.t = 9.0
			var q := _over(b) - rest
			var v := Vector2(q.dot(u), q.dot(side))
			if v.length() > most.length():
				most = v
				when = (k + 1) * T
			if v.length() > 0.08: still = (k + 1) * T
			if main.args.has("each") and k % 3 == 0: print("  %.2f back %.0f aside %.0f" % [(k + 1) * T, v.x * 100.0, v.y * 100.0])
		var w := Vector2(b.p.x - from.x, b.p.z - from.z)
		row([n, "%.0f" % (w.dot(u) * 100.0), "%.0f" % (w.dot(side) * 100.0), "%.0f" % (most.x * 100.0), "%.0f" % (most.y * 100.0), "%.2f" % when, "%.2f" % still])

## The button held so long: what comes of it, and how long after the press and after the letting go.
func _hold() -> void:
	row(["Button down (s)", "lands after the press (s)", "after letting go", "it takes", "blows", "breath spent"])
	for down: float in [0.02, 0.05, 0.07, 0.09, 0.11, 0.14, 0.17, 0.20, 0.30, 0.36, 0.80]:
		he(["woodSword"])
		var b := post("sword", 1.7)
		b.hp = 9999.0
		b.K = b.K.duplicate()
		b.K.erase("block")
		for k in 40:
			b.st = "rest"
			b.t = 9.0
			await beat()
		Fight.chain_t = 0.0
		Play.S.st = 100.0
		var hp := b.hp
		var hits: int = Fight.stat.hits
		var when := 0.0
		var took := 0.0
		var least := 100.0
		Fight.press(true)
		for k in 120:
			if k == roundi(down / T): Fight.press(false)
			await beat()
			b.st = "rest"
			b.t = 9.0
			least = minf(least, Play.S.st)
			if b.hp < hp and when == 0.0:
				when = (k + 1) * T
				took = hp - b.hp
		row(["%.2f" % down, "%.2f" % when, "%.2f" % (when - down), "%.1f" % took, Fight.stat.hits - hits, "%.0f" % (100.0 - least)])

func _over(b: Foe) -> Vector2:
	b.fig.sk.force_update_transform()
	var q := b.fig.bone("Head").origin - b.fig.bone("Hips").origin
	return Vector2(q.x, q.z)

func _parry() -> void:
	row(["Pressed before the blow", "guard, shield", "guard, blade", "dash"])
	for early: float in [0.30, 0.26, 0.24, 0.20, 0.16, 0.12, 0.08, 0.04, 0.0]:
		var out_ := ["%.2f s" % early]
		for how in 3:
			he(["woodSword"], "rags", how == 0)
			var b := post("farmer", 1.5)
			await beat(20)
			b.dummy = false
			var A: Dictionary = b.K.atk[0]
			Foes._begin(b, A, A.wind)
			var at: float = A.wind + A.dur * A.hit - early
			await beat(roundi(at / T))
			for k: String in Fight.stat: Fight.stat[k] = 0
			if how == 2: Fight.dash()
			else: Fight.guard(true)
			await beat(roundi(early / T) + 24)
			var s := Fight.stat
			out_.append("thrown back" if s.parry else "taken on it (%.0f)" % s.taken if s.block else "slipped" if s.slip else "struck (%.0f)" % s.taken if s.taken > 0.0 else "passed by")
			Fight.guard(false)
		row(out_)

func _bow() -> void:
	row(["Drawn", "speed", "drop at 10 m", "at 20 m", "at 30 m", "at 40 m", "harm (bow, wood)", "harm (elm bow, flint)"])
	for k: float in [0.25, 0.5, 0.75, 1.0]:
		var speed: float = Fight.BOW.speed * (0.55 + 0.45 * k)
		var out_ := ["%.0f%%" % (k * 100.0), "%.0f" % speed]
		for far in [10.0, 20.0, 30.0, 40.0]: out_.append("%.2f m" % (Fight.BOW.drop * pow(far / speed, 2.0) / 2.0))
		var d: float = Fight.BOW.d * (0.22 + 0.78 * k * k)
		out_.append("%.0f" % d)
		out_.append("%.0f" % (d * 1.35 * Fight.BOW.flint))
		row(out_)
	for far: float in [6.0, 12.0, 18.0, 25.0]:
		he(["bow"])
		var hit := 0
		for i in 6:
			var b := post("farmer", far)
			await beat(10)
			var aim := func() -> void:
				var c := main.cam.global_position
				main.view.yaw = atan2(b.p.x - c.x, b.p.z - c.z)
				main.view.pitch = atan2(c.y - b.p.y - 1.1, Vector2(b.p.x - c.x, b.p.z - c.z).length())
			Fight.guard(true)
			for j in 110:
				main.view.tick(T, main.hero, Fight.near)
				aim.call()
				await beat()
			Fight.press(true)
			Fight.press(false)
			await beat(80)
			Fight.guard(false)
			if b.hp < 9999.0: hit += 1
		print("the bow drawn right out at a man standing %.0f m off, the middle of the picture on his chest: %d of 6 arrows hit" % [far, hit])

# ---------------------------------------------------------------- whole fights

class Duel:
	var skill := 0.5
	var seen := {}         ## the blows he has made up his mind about: foe -> which way
	var when := {}         ## how long before each he means to answer it
	var click := 0.0
	var hold := 0.0
	var side := 0.0
	var looks := {}        ## and those he lets come without striking into them

## Whether one who has learnt leaves off striking when he sees a blow told (tests/beast_test.gd).
var waits := false
var state := ""            ## none, food, rested, both; "": as the ring has him, fed
var eats := ["roastBoar", "berryDrink"]

## Fights until one side lies still. Gives {won, t, lost, blows, parry, slip}.
func duel(who: Dictionary, arms: Array, wear: String, shield: bool, skill: float, most := 90.0) -> Dictionary:
	he(arms, wear, shield)
	Arena.O.hard = "game"
	Arena.begin(who)
	for b: Foe in Arena.foes:      # by itself each begins on its spot with a chance that goes by the spot: twelve fights would be one told twelve times
		b.rng.seed = rng.randi()
		b.p += Vector3(rng.randf_range(-1.2, 1.2), 0.0, rng.randf_range(-1.2, 1.2))
	for b: Foe in Arena.foes:      # heavier or hardier foes, tried:  hp=1.4 dmg=1.3
		b.most *= float(main.args.get("hp", "1"))
		b.hp = b.most
		b.dm *= float(main.args.get("dmg", "1"))
	if main.args.has("meal"):      # another meal, or none: what it is worth to him in a fight
		Play.S.buffs = {}
		if main.args.meal != "none": Meals.fed(main.args.meal, main.args.get("drink", "berryDrink"))
	if state:      # and with or without a good rest behind him
		Play.S.buffs = {}
		if state in ["food", "both"]: Meals.fed(eats[0], eats[1])
		if main.args.has("base") and not state in ["food", "both"]: Play.S.buffs["try"] = {"hp": float(main.args.base) - Meals.HP, "t": 1e6}      # another measure for one who has not eaten, tried
		if state in ["rested", "both"]: Play.S.buffs.rested = Rested.DOES.merged({"t": 1e6, "long": 1e6})
	Play.S.hp = Play.max_hp()
	Play.S.st = Play.max_st()
	var q := Duel.new()
	q.skill = skill
	var I: Hands = main.hands
	I.drop()
	var a: Hero = main.hero
	var t := 0.0
	var reach: float = Fight.arm(Fight.in_hand()).reach
	while t < most and Play.S.hp > 0.0 and not a.down:
		var live := Arena.foes.filter(func(b: Foe) -> bool: return b.alive)
		if live.is_empty(): break
		live.sort_custom(func(x: Foe, y: Foe) -> bool: return x.d < y.d)
		var b: Foe = live[0]
		var way := atan2(b.p.x - a.p.x, b.p.z - a.p.z)
		main.view.yaw += angle_difference(main.view.yaw, way) * 0.14
		q.click -= T
		_mind_blows(q, live, shield)
		I.k.w = 1.0 if b.d > reach + b.K.r + 0.5 and not b.st in ["charge", "warn"] and not Fight.rmb else 0.0
		if q.hold > 0.0:
			q.hold -= T
			if q.hold <= 0.0: Fight.guard(false)
		elif q.click <= 0.0 and b.d < reach + b.K.r + 0.8 and b.st != "charge" and Play.S.st > (8.0 if skill < 0.3 else 22.0):
			if skill > 0.55 and b.open > 0.55 and Fight.hand_kind() in ["sword", "spear"] and Fight.wind <= 0.0 and a.one.is_empty():
				Fight.press(true)
				Fight.wind = maxf(Fight.wind, 0.001)
				for i in 23: await beat()
				t += 23 * T
				Fight.press(false)
				q.click = 0.35
			else:
				Fight.press(true)
				Fight.press(false)
				# one who has learnt strikes two or three times and looks again; one who has not only hammers
				q.click = 0.14 + rng.randf() * 0.1 if skill < 0.3 or rng.randf() < 0.62 else 0.55 + rng.randf() * 0.3
		await beat()
		t += T
	I.drop()
	Fight.let_go()
	var won := Arena.foes.all(func(b: Foe) -> bool: return not b.alive)
	if not won and Play.S.hp > 0.0: say("!! nobody fell in %.0f s: skill %.2f, busy %s, he stands %.0f m from the ring's middle, they are %s" % [t, skill, main.busy(), a.p.distance_to(Arena.at), Arena.foes.map(func(b: Foe) -> String: return b.st)])
	return {"won": won, "t": t, "lost": Fight.stat.taken, "hits": Fight.stat.hits, "parry": Fight.stat.parry, "slip": Fight.stat.slip, "block": Fight.stat.block}

## He sees a blow coming, or he does not; and guards against it, or springs aside.
func _mind_blows(q: Duel, live: Array, shield: bool) -> void:
	for b: Foe in live:
		var soon := 9.0
		if waits and q.skill > 0.0 and b.d < 5.0 and (b.st in ["gore", "warn", "charge"] or b.st == "wind") and b.wt - b.t > 0.24 and not q.looks.has(b):      # he has seen what it is about to do, and strikes no more until it is done
			q.looks[b] = rng.randf() < q.skill
		elif not b.st in ["gore", "warn", "charge", "wind", "strike"]: q.looks.erase(b)
		if q.looks.get(b, false): q.click = maxf(q.click, 0.10)
		if b.st == "wind": soon = b.t + float(b.a.get("dur", 0.4)) * float(b.a.get("hit", 0.4))
		elif b.st == "strike" and not b.did: soon = b.t - float(b.a.dur) * (1.0 - float(b.a.hit))
		elif b.st == "gore": soon = maxf(0.0, b.t)
		elif b.st == "charge": soon = maxf(0.0, b.d - 1.3) / b.K.run
		else:
			q.seen.erase(b)
			continue
		if q.seen.has(b): continue
		if not q.when.has(b): q.when[b] = early + rng.randfn(0.0, 0.05)
		if soon > q.when[b] or b.d > 6.0: continue
		q.when.erase(b)
		q.seen[b] = true
		if rng.randf() > q.skill: continue
		var turn := absf(angle_difference(main.hero.yaw, atan2(b.p.x - main.hero.p.x, b.p.z - main.hero.p.z)))
		if (shield or b.st != "charge" and not b.a.has("heavy")) and turn < 1.1 and rng.randf() < (0.75 if shield else 0.45):
			Fight.guard(true)
			q.hold = soon + 0.22
		else:
			main.hands.k.a = 1.0 if rng.randf() < 0.5 else 0.0
			main.hands.k.d = 1.0 - main.hands.k.a
			Fight.dash()
			await_side = 2
	if await_side > 0:
		await_side -= 1
		if await_side == 0:
			main.hands.k.a = 0.0
			main.hands.k.d = 0.0

var await_side := 0

func table(head: String, who: Dictionary, sets: Array, skills := [0.0, 0.35, 0.7, 1.0], most := 90.0) -> void:
	print(head)
	row(["With", "Skill", "won", "seconds", "health lost", "give or take", "blows landed", "parried", "blocked", "slipped"])
	for s: Array in sets:
		for k: float in skills:
			var w := 0
			var sum := {"t": 0.0, "lost": 0.0, "hits": 0.0, "parry": 0.0, "slip": 0.0, "block": 0.0}
			var sq := 0.0
			for i in N:
				var r := await duel(who, s[1], s[2], s[3], k, most)
				w += int(r.won)
				for q: String in sum: sum[q] += float(r[q]) / N
				sq += float(r.lost) * float(r.lost) / N
			row([s[0], "%.2f" % k, "%d of %d" % [w, N], sum.t, sum.lost, 2.0 * sqrt(maxf(0.0, sq - sum.lost * sum.lost) / N), "%.1f" % sum.hits, "%.1f" % sum.parry, "%.1f" % sum.block, "%.1f" % sum.slip])
			await get_tree().process_frame

func _boar() -> void:
	await table("One boar", {"boar": 1}, [["wooden sword, rags", ["woodSword"], "rags", false], ["wooden sword and shield, rags", ["woodSword"], "rags", true]])

func _pack() -> void:
	await table("Three wolves", {"wolf": 3}, [["flint axe, leather, shield", ["flintAxe"], "leather", true], ["flint spear, leather, shield", ["flintSpear"], "leather", true]])
	await table("Four wolves", {"wolf": 4}, [["flint spear, leather, shield", ["flintSpear"], "leather", true]])

func _men() -> void:
	await table("A farmer", {"farmer": 1}, [["flint axe, leather, shield", ["flintAxe"], "leather", true]])
	await table("A swordsman", {"sword": 1}, [["flint axe, leather, shield", ["flintAxe"], "leather", true]])
	await table("An axeman and a spearman", {"axeman": 1, "spearman": 1}, [["flint spear, wolf, shield", ["flintSpear"], "wolf", true]])
	await table("A swordsman, an axeman and an archer", {"sword": 1, "axeman": 1, "archer": 1}, [["flint spear, wolf, shield", ["flintSpear"], "wolf", true]])

func _bear() -> void:
	await table("The Old Man", {"bear": 1}, [["flint spear, wolf, shield", ["flintSpear"], "wolf", true], ["flint axe, wolf, shield", ["flintAxe"], "wolf", true]], [0.0, 0.35, 0.7, 0.9, 1.0], 150.0)

## One who only stands there: how long he lives among three wolves, and what a held torch does for him.
func _still() -> void:
	for wear: String in ["rags", "leather", "wolf"]:
		for torch in [false, true]:
			he(["woodSword"], wear)
			Arena.O.hard = "game"
			Arena.begin({"wolf": 3})
			Play.S.hp = 100.0
			Play.S.torch_on = torch
			Play.wear()
			var near := 99.0
			var t := 0.0
			var bites := 0
			var hp := 100.0
			while t < 20.0 and Play.S.hp > 0.0:
				await beat()
				t += T
				if t > 3.0:
					for b: Foe in Arena.foes: near = minf(near, b.d)
				if Play.S.hp < hp - 0.5: bites += 1
				hp = Play.S.hp
			print("standing still among three wolves in %s%s: %.0f health left after %.0f s, %d bites, the nearest %.1f m off" % [wear, ", a torch held" if torch else "", Play.S.hp, t, bites, near])
			Play.S.torch_on = false
			Play.wear()

## Only the four wolves, to weigh one thing against another:  only=four early=0.24
func _four() -> void:
	await table("Four wolves, answered %.2f s before" % early, {"wolf": 4}, [["flint spear, leather, shield", ["flintSpear"], "leather", true]])

# ---------------------------------------------------------------- where their blades are

## How far the end of what a man holds is from the middle of the chest at the instant his blow counts (the chest's front is about 0.17 m before it).
func _points() -> void:
	Arena.O.hard = "game"
	he(["woodSword"], "leather")
	print("| Who | begins at | they stand | his point from the chest's middle |")
	for kind: String in ["farmer", "axeman", "spearman", "sword", "berserk", "captain"]:
		var K: Dictionary = Beasts.KIND[kind]
		for k: int in K.atk.size():
			for far: float in [K.atk[k].least + 1.7, K.atk[k].from + K.r - 0.05]:
				print("| %s, blow %d | %.1f m | %s |" % [kind, k + 1, far, await _point(kind, k, far)])

func _point(kind: String, k: int, far: float) -> String:
	Arena.begin({kind: 1})
	for i in 20: main.step(T)
	Play.S.hp = 100.0
	await Arena.act("at", str(far), "wind%d" % k)
	var b := Arena.mark()
	for i in 120:
		var was: float = Play.S.hp
		main.step(T)
		if Play.S.hp >= was: continue
		var c: Vector3 = main.hero.p + Vector3(0, 1.2, 0)
		var near := INF
		for hand: String in ["arm"] if b.a.has("bash") else ["R", "L"]:      # a push is made with the shield; the berserker has an axe in each hand
			near = minf(near, _reach(b.fig.grip.get(hand), c))
		return "%.2f m apart | %.2f m" % [b.d, near]
	return "- | it did not count"

## How near a point the thing in this hand comes, from the hand to its tip.
func _reach(g: Node3D, c: Vector3) -> float:
	if g == null: return INF
	var long := 0.0
	for q: Node in g.find_children("*", "MeshInstance3D", true, false):
		if q.is_visible_in_tree(): long = maxf(long, (g.global_transform.affine_inverse() * q.global_transform * q.mesh.get_aabb()).end.y)
	if long == 0.0: return INF
	return Geometry3D.get_closest_point_to_segment(c, g.global_position, g.global_transform * Vector3(0, long, 0)).distance_to(c)

# ---------------------------------------------------------------- a boar that meets a tree

## A boar charges at him with a tree or a stone between them, so far beside its middle: does it run its head into it?
func _crash() -> void:
	he(["woodSword"], "rags")
	print("| Between them | beside the middle | what came of it | open for | he lost |")
	for kind: String in ["tree", "stone", "post"]:
		var g: Variant = _standing(kind)
		if g == null:
			print("!! no %s to run into" % kind)
			continue
		for off: float in [0.0, 0.2, 0.4, 0.6, 0.9]: print("| a %s | %.1f m | %s |" % [kind, off, await _run_at(g, off)])

## One with open ground on both sides, and nothing else near.
func _standing(kind: String) -> Variant:
	if kind == "post":      # one like a house's own, set up in the ring: such a one has no name
		var at := main.hero.p
		var q := [at.x, at.z, 0.2, at.y + 1.6, -99.0]
		Things.solid(q)
		return q
	for q: Array in Things.solids:
		var at := Vector2(q[0], q[1])
		if q[3] - q[4] < 0.9 or Land.coast(q[0], q[1]) < 12.0 or q[2] < 0.12 or q[2] > 1.4 or at.distance_to(Beasts.YARD_AT) < 38.0: continue
		var tree := Gather.around(q[0], q[1], 0.4).any(func(g: Dictionary) -> bool: return g.k == "tree")
		if tree != (kind == "tree"): continue
		if absf(Land.height(q[0], q[1] - 6.0) - Land.height(q[0], q[1] + 4.0)) > 0.8: continue
		if Things.solids.all(func(w: Array) -> bool: return w == q or absf(w[0] - q[0]) > 3.0 or absf(w[1] - q[1]) > 8.0): return q
	return null

func _run_at(g: Array, off: float) -> String:
	Arena.clear()
	var h: Hero = main.hero
	h.p = Vector3(g[0], 0, g[1] + g[2] + 3.0)
	h.p.y = Land.height(h.p.x, h.p.z)
	var b := Beasts.make("boar", g[0] + off, g[1] - g[2] - 4.5, {"once": true})
	Arena.foes = [b]
	Play.S.hp = 100.0
	for i in 5: beat()
	b.yaw = 0.0
	b.st = "charge"
	b.t = 1.15
	b.did = false
	b.v = 6.0
	for i in 90:
		beat()
		if b.open > 0.0 or b.st == "rest": break
	var met: bool = b.open > 0.0 and Play.S.hp >= 100.0
	var t := 0.0
	while b.open > 0.0 and t < 4.0:
		beat()
		t += T
	return "%s | %.2f s | %d" % ["it ran its head into it" if met else "it came past", t, 100 - int(Play.S.hp)]

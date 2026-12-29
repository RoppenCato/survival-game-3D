extends "res://tests/arms_test.gd"
## Every rune by script, in the ring, at each of its three ages:   sh tools/run.sh bot=runes_test [only=heavies,guards,dashes,shots,gifts,marks,odd,kinds,rules] most=300
## What it says it does it must do; what cannot be done keeps the blood; and nothing of it may leave a fault behind, whatever he has in his hand and wherever he stands.

func _ready() -> void:
	if not Main.it.args.has("only"): Main.it.args.only = "rules,heavies,guards,dashes,shots,gifts,marks,odd,kinds"
	super()

func beat(n := 1) -> void:
	for i in n:
		var dt := Fight.flow(T)
		main.clock += T
		Fight.tick(dt, T)
		RuneMoves.tick(dt)
		main.hero.tick(dt)
		Fight.after(dt, T)
		Beasts.tick(dt)
		Arena.tick(dt)
		Play.tick(dt)
		main.view.tick(T, main.hero, Fight.near)
		secs_played += T
		_n += 1
		if _n % 600 == 0: await get_tree().process_frame

## This rune in its place, so far grown and full of blood; nothing else.
func with(id: String, step_: int, arms: Array, shield := true, more := {}) -> void:
	RuneMoves.stop()
	RuneMoves.unseen = 0.0
	RuneMoves._pins.clear()
	RuneMoves._later.clear()
	main.hands.drop()
	Arena.O.runes = {"on": {Runes.DEF[id].slot: id}.merged(more), "step": step_, "full": false}
	he(arms, "rags", shield)
	main.view.pitch = 0.15
	for p: String in Runes.MOVES: Play.S.blood[p] = 1.0 if p == Runes.DEF[id].slot else 0.0

func used(id: String) -> float: return float(Play.S.used.get(id, 0.0))

## Another one, so far to his right and before him.
func more(kind: String, side: float, far: float) -> Foe:
	var b := Arena.put(kind, Arena.at.x - side, Arena.at.z - far)
	b.dummy = true
	b.st = "rest"
	b.t = 99.0
	b.see = 0.0
	b.yaw = 0.0
	b.hp = 9999.0
	b.most = 9999.0
	Arena.foes.append(b)
	return b

func lost(b: Foe) -> float: return 9999.0 - b.hp

func heavy_blow(after := 80) -> void:
	Fight.press(true)
	await beat(48)
	Fight.press(false)
	await beat(after)

func guard_blow(after := 80) -> void:
	Fight.guard(true)
	await beat(12)
	Fight.press(true)
	Fight.press(false)
	await beat(after)
	Fight.guard(false)
	await beat(4)

func let_go_at(b: Foe, arms: String, after := 100) -> void:
	_look_at(b)
	if arms != "throwAxe":
		Fight.guard(true)
		await beat(12 if arms.ends_with("Spear") else 120)
		if is_instance_valid(b): _look_at(b)      # (the ring takes them away when he is far from it)
	Fight.press(true)
	Fight.press(false)
	await beat(after)
	Fight.guard(false)
	await beat(3)

# ---------------------------------------------------------------- what stands written

func _rules() -> void:
	var n := {}
	for id: String in Runes.DEF:
		var D: Dictionary = Runes.DEF[id]
		n[D.slot] = n.get(D.slot, 0) + 1
		ok("%s is whole" % id, D.up.size() == 2 and D.grow.size() == 2 and D.how in Runes.STRENGTH and Runes.sign(id) != null and (D.slot in Runes.GIFTS or D.has("fill")) and not Runes.strokes(id).is_empty(), str(D.n))
		var digits := RegEx.create_from_string("[0-9%]")
		ok("  and says no numbers", digits.search(D.x + D.up[0] + D.up[1]) == null)
	for p: String in Runes.MOVES: ok("four or more for %s" % p, n[p] >= 4, str(n[p]))
	for p: String in Runes.GIFTS: ok("three or more for %s" % p, n[p] >= 3, str(n[p]))
	# what a beast calls up
	for k: String in ["boar", "wolf", "bear", "troll_big"]:
		Play.S.lib = {}
		var o := Runes.offer(k)
		var most := Runes.STRENGTH.find(Runes.how_strong(k))
		var places := {}
		for id: String in o: places[Runes.DEF[id].slot] = 1
		ok("a %s calls up three %s ones, each for a place of its own" % [k, Runes.how_strong(k)], o.size() == 3 and o.all(func(id: String) -> bool: return Runes.DEF[id].how == Runes.STRENGTH[most]) and places.size() == 3, str(o))
	for id: String in Runes.DEF: Play.S.lib[id] = 1
	ok("he who has them all is offered none", Runes.offer("bear").is_empty())
	Play.S.lib = {}
	Play.S.bound = {}
	Play.S.used = {}
	Runes.give("whirl")
	ok("the first of a place is awake at once", Runes.on("whirl"))
	Runes.give("thor")
	ok("the second sleeps", not Runes.on("thor") and Runes.has("thor"))
	for i in 10: Runes.used("whirl")
	ok("ten uses and it is blooded", Runes.step("whirl") == 1)
	for i in 30: Runes.used("whirl")
	ok("and at last deep", Runes.step("whirl") == 2 and Runes.grown("whirl") == 1.0)
	Runes.bind("thor")
	ok("a rune newly woken has no blood in it", RuneMoves.blood("heavy") == 0.0)

# ---------------------------------------------------------------- the heavy blow

func _heavies() -> void:
	for id: String in Runes.of("heavy"):
		for step_ in 3:
			for arms: String in ["ironSword", "raidSpear", "raidAxe", "cudgel", "daneAxe"] if step_ == 0 else ["ironSword"]:
				with(id, step_, [arms], false)
				var u := used(id)
				var a := post("farmer", 1.7 if id != "hawk" else 6.5)
				var far := more("farmer", 0.0, 5.0 if id != "hawk" else 8.2)
				var by := more("farmer", 0.0, -1.9)
				await heavy_blow(150)
				var words := "bit for %.0f, further on %.0f, behind him %.0f" % [lost(a), lost(far), lost(by)]
				var did := false
				match id:
					"stoneBiter": did = lost(far) > 8.0
					"whirl": did = lost(a) > (5.0 if step_ < 2 or arms != "ironSword" else 34.0) and lost(by) > 5.0
					"reaper": did = lost(far) > 8.0 and (far.marks.has("bleeding") or lost(far) > 12.0)
					"thor": did = lost(a) > 25.0 and (step_ == 0 or lost(far) > 12.0)
					"hawk": did = lost(a) > 14.0 and main.hero.p.distance_to(a.p) < 4.5
				ok("%s, age %d, with %s" % [id, step_, arms], did and used(id) > u and RuneMoves.blood("heavy") < 1.0, words)
		# the common one again after it
		with(id, 0, ["ironSword"], false)
		post("farmer", 1.7)
		Play.S.blood.heavy = 0.0
		var u := used(id)
		await heavy_blow()
		ok("  without blood it is a common blow", used(id) == u)

# ---------------------------------------------------------------- the guard's blow

func _guards() -> void:
	for id: String in Runes.of("guard"):
		for shield: bool in [true, false]:
			for step_ in 3:
				with(id, step_, ["ironSword"], shield)
				var u := used(id)
				var a := post("axeman", 2.6 if id != "hook" else 7.0)
				up(a)
				var b := more("farmer", 1.6, 4.0)
				var was := a.p
				Fight.guard(true)
				await beat(12)
				_look_at(a)
				var blood_was := RuneMoves.blood("guard")
				Fight.press(true)
				Fight.press(false)
				await beat(110)
				Fight.guard(false)
				await beat(20)
				var did := false
				match id:
					"ram": did = a.p.distance_to(was) > 1.5 and lost(a) > 3.0
					"hook": did = main.hero.p.distance_to(a.p) < 2.6 and a.up <= 0.0
					"cast": did = lost(a) > 6.0 and lost(b) > 6.0 and not RuneMoves._away
					"cry": did = a.marks.has("afraid") and b.marks.has("afraid")
				if id == "cast" and not shield: ok("cast without a shield: a common kick, and the blood is kept", used(id) == u and RuneMoves.blood("guard") >= blood_was)
				else: ok("%s, age %d%s" % [id, step_, "" if shield else ", without a shield"], did and used(id) > u, "%.1f m from where he stood, bit for %.0f and %.0f, %s" % [a.p.distance_to(was), lost(a), lost(b), str(a.marks.keys())])
	# with a spear in his hand right and left throws it: the rune comes first while somebody it reaches stands before him
	for id: String in Runes.of("guard"):
		with(id, 0, ["raidSpear"])
		var u := used(id)
		post("axeman", 2.6)
		await guard_blow(110)
		ok("%s with a spear in his hand" % id, used(id) > u and Fight.in_hand() == "raidSpear", "used %.0f, in his hand %s" % [used(id), Fight.in_hand()])
	with("ram", 0, ["raidSpear"])
	post("axeman", 14.0)
	await guard_blow(110)
	ok("one far off gets the spear, and the ram keeps its blood", RuneMoves.blood("guard") >= 1.0 and Fight.in_hand() != "raidSpear", str(Fight.in_hand()))
	with("hook", 0, ["ironSword"])
	Arena.clear()
	main.hero.place(Arena.at, PI)
	await guard_blow()
	ok("the hook with nobody there keeps its blood", RuneMoves.blood("guard") >= 1.0)

# ---------------------------------------------------------------- the dash

func _dashes() -> void:
	for step_ in 3:
		with("hare", step_, ["ironSword"])
		Arena.clear()
		main.hero.place(Arena.at, PI)
		main.view.yaw = PI
		await beat(4)
		main.hands.k.w = 1.0
		Fight.dash()
		var top := 0.0
		for i in 26:
			await beat()
			top = maxf(top, main.hero.p.y - Arena.at.y)
		Fight.dash()
		var again: float = main.hero.v.y
		for i in 90:
			await beat()
			top = maxf(top, main.hero.p.y - Arena.at.y)
		main.hands.k.w = 0.0
		ok("the hare, age %d, leaps" % step_, top > 2.0 and dist(Arena.at.x, Arena.at.z) > 4.0 and (again > 6.0) == (step_ == 2), "%.1f m high, %.1f m far, in the air again %.1f" % [top, dist(Arena.at.x, Arena.at.z), again])
	# up a rock
	for step_ in 3:
		var at: Variant = _rock()
		if at == null:
			ok("there is a rock to climb", false)
			break
		with("goat", step_, ["ironSword"])
		Arena.clear()
		main.hero.place(at.p, at.yaw)
		main.view.yaw = at.yaw
		await beat(3)
		main.hands.k.w = 1.0
		var from: float = main.hero.p.y
		Fight.dash()
		var top := 0.0
		for i in 150:
			await beat()
			top = maxf(top, main.hero.p.y - from)
			if i == 100: main.hands.k.w = 0.0
		ok("the goat, age %d, is up %s, %.1f m high" % [step_, at.what, at.high], top > minf(at.high, Runes.num("goat", "high")) * 0.8 and used("goat") > Runes.DEF.goat.grow[step_ - 1] if step_ else top > at.high * 0.8, "%.1f m up, stands %.1f over where he was" % [top, main.hero.p.y - from])
	with("goat", 0, ["ironSword"])
	Arena.clear()
	main.hero.place(Arena.at, PI)
	await beat(3)
	Fight.dash()
	await beat(30)
	ok("the goat on the flat is a common dash and keeps its blood", RuneMoves.blood("dash") >= 1.0 and dist(Arena.at.x, Arena.at.z) > 1.5)
	for step_ in 3:
		with("seal", step_, ["ironSword"])
		var a := post("axeman", 2.4)
		await beat(3)
		Fight.dash()
		await beat(16)
		var open := a.open
		await beat(60)
		ok("the seal, age %d, takes his legs" % step_, lost(a) > 4.0 and open > 0.5 and (a.marks.has("dazed") or step_ < 2), "bit for %.0f, open %.1f, %s" % [lost(a), open, str(a.marks.keys())])
		# in the water
		with("seal", step_, ["ironSword"])
		Arena.clear()
		var w := _water()
		main.hero.place(w, 0.0)
		await beat(40)
		var swims: bool = main.hero.swim
		var p0: Vector3 = main.hero.p
		Fight.dash()
		var top := -9.0
		for i in 120:
			await beat()
			top = maxf(top, main.hero.p.y - Sea.level(main.hero.p.x, main.hero.p.z))
		ok("the seal in the water, age %d" % step_, swims and top > 0.6 and Vector2(main.hero.p.x - p0.x, main.hero.p.z - p0.z).length() > 6.0, "swam %s, %.1f m out of it, %.1f m on" % [swims, top, Vector2(main.hero.p.x - p0.x, main.hero.p.z - p0.z).length()])
	for step_ in 3:
		with("shadow", step_, ["ironSword"])
		var a := post("farmer", 3.0)
		if step_ == 2:
			a.hp = 400.0
			RuneMarks.lay(a, "bleeding", 20.0)
		await beat(3)
		Fight.dash()
		await beat(30)
		var gone := RuneMoves.unseen
		main.hero.place(Vector3(a.p.x, a.p.y, a.p.z + 1.5), PI)
		await strike()
		ok("the shadow, age %d" % step_, gone > 1.0 and RuneMoves.unseen <= 0.0 and (not a.alive if step_ == 2 else lost(a) > 11.0), "unseen %.1f, bit for %.0f, alive %s" % [gone, lost(a), a.alive])
	for step_ in 3:
		with("raven", step_, ["ironSword"])
		Arena.clear()
		var w := _shore()      # off a height, out over the sea
		var out_ := atan2(w.x - Arena.at.x, w.z - Arena.at.z)
		main.hero.place(w, out_)
		main.hero.swim = false
		main.hero.ground = false
		main.hero.p.y = 12.0
		main.view.yaw = out_
		main.view.pitch = 0.1
		await beat()
		Fight.dash()
		var t := 0.0
		var long := 0.0
		var stood := 0
		var furthest := 0.0
		while t < 40.0 and (t < 0.2 or not main.hero.ground and not main.hero.swim):
			var was: Vector3 = main.hero.p
			await beat()
			t += T
			var now: Vector3 = main.hero.p
			var step_long := Vector2(now.x - was.x, now.z - was.z).length()
			long += step_long
			if t > 1.5 and step_long < 0.06: stood += 1
			furthest = minf(furthest, Land.coast(now.x, now.z))
		await beat(2)
		ok("the raven, age %d, glides" % step_, t > [6.0, 9.0, 13.0][step_] and long > 50.0 and RuneMoves._wings == null, "%.1f s in the air, %.0f m" % [t, long])
		ok("  along the shore, and meets no wall of air", stood == 0 and furthest > -11.5, "stood still %d times, %.1f m off the land" % [stood, -furthest])
	# let go of in the air, and a blow out of it
	with("raven", 1, ["ironSword"])
	var c := post("farmer", 9.0)
	await beat(4)
	Fight.dash()
	await beat(60)
	Fight.dash()
	await beat(2)
	ok("Q lets go of the wind", not RuneMoves.running("raven"))
	Play.S.blood.dash = 1.0
	main.hero.place(Arena.at, PI)
	await beat(5)
	Fight.dash()
	await beat(50)
	Fight.press(true)
	Fight.press(false)
	await beat(3)
	ok("and a blow does", not RuneMoves.running("raven") and main.hero.one.has("leap"), str(main.hero.one.keys()))
	await beat(120)
	ok("he is on his feet again", main.hero.ground and RuneMoves._run.is_empty() and c.alive)

## A place at the foot of something steep and firm that is higher than he can leap, on the mountain or a rock on the way: {p, yaw, high, what}.
func _rock() -> Variant:
	var CRAG: Vector2 = Ch1.LOOKOUT
	for r in range(0, 260, 4):
		for i in maxi(1, r / 4):
			var a := i / float(maxi(1, r / 4)) * TAU
			var q := Vector3(CRAG.x + sin(a) * r, 0, CRAG.y + cos(a) * r)
			q.y = Land.height(q.x, q.z)
			if q.y < 1.0 or Land.normal(q.x, q.z).y < 0.86: continue
			for j in 12:
				var b := j / 12.0 * TAU
				var u := Vector3(sin(b), 0, cos(b))
				if RuneMoves._rises(q, u) < 1.0 or RuneMoves._rises(q, -u) > 0.4: continue
				var top := q.y
				for k in range(1, 14): top = maxf(top, maxf(Land.height(q.x + u.x * k * 0.35, q.z + u.z * k * 0.35), Tops.floor_at(q.x + u.x * k * 0.35, q.z + u.z * k * 0.35, q.y, 40.0)))
				if top - q.y > 5.0: return {"p": q, "yaw": b, "high": top - q.y, "what": Tops.under.name if Tops.under else "the mountain's side"}
	return null

## A little way out from the beach.
func _shore() -> Vector3:
	for r in range(20, 400, 3):
		for i in 24:
			var a := i / 24.0 * TAU
			var x: float = Arena.at.x + sin(a) * r
			var z: float = Arena.at.z + cos(a) * r
			var c := Land.coast(x, z)
			if c < -3.0 and c > -6.0: return Vector3(x, -0.6, z)
	return Vector3.ZERO

func _water() -> Vector3:
	for r in range(20, 400, 5):
		for i in 24:
			var a := i / 24.0 * TAU
			var x: float = Arena.at.x + sin(a) * r
			var z: float = Arena.at.z + cos(a) * r
			if Land.height(x, z) < -3.0 and Land.height(x + 25, z) < -2.0 and Land.height(x - 25, z) < -2.0 and Land.height(x, z + 25) < -2.0: return Vector3(x, -0.6, z)
	return Vector3.ZERO

# ---------------------------------------------------------------- the shot and the throw

func _shots() -> void:
	for id: String in Runes.of("shot"):
		if main.args.has("rune") and main.args.rune != id: continue
		for arms: String in ["bow", "crossbow", "throwAxe", "raidSpear"]:
			for step_: int in [0, 1, 2] if arms == "bow" else [1]:
				with(id, step_, [arms], false)
				Play.S.arrows = 40
				Play.S.gear.quiver = "quiver"
				var a := post("farmer", 9.0)
				var b := more("farmer", 1.4, 10.4)
				if arms == "throwAxe" and id == "homing":
					b.p = Vector3(Arena.at.x, b.p.y, Arena.at.z - 4.5)
					b.hx = b.p.x
				if id == "pin": a.dummy = false
				var u := used(id)
				await let_go_at(a, arms, 30)
				var held_ := a.p
				await beat(110)
				var words := "bit for %.0f and %.0f, %s %s, he stands %.1f m off" % [lost(a), lost(b), str(a.marks.keys()), "burning" if a.fire > 0.0 else "", main.hero.p.distance_to(a.p)]
				var did := false
				match id:
					"pin": did = a.p.distance_to(held_) < 0.7 and lost(a) > 3.0
					"rain": did = lost(a) + lost(b) > 34.0
					"homing": did = lost(b) > 2.0 if arms != "raidSpear" else lost(a) > 3.0
					"fire": did = a.fire > 0.0 and b.fire > 0.0 or lost(b) > 5.0 and lost(a) > 10.0
					"line": did = main.hero.p.distance_to(a.p) < 4.0
				if arms == "throwAxe" and id == "homing": did = did and Play.count("throwAxe") == 3
				if arms == "raidSpear" and id == "homing": did = did and Play.count("raidSpear") == 1
				ok("%s, age %d, with %s" % [id, step_, arms], did and used(id) > u, words)
		RuneFx.clear()

# ---------------------------------------------------------------- the gifts

func _gifts() -> void:
	# the hand
	with("bloodlust", 0, ["ironSword"])
	var a := post("farmer", 1.5)
	a.hp = 1.0
	Play.S.hp = 40.0
	await strike()
	ok("the Raven-feeder closes his wounds", not a.alive and Fight.hp() > 43.0, "%.0f" % Fight.hp())
	var bit := {}
	for id: String in ["", "running", "height"]:
		with(id if id else "tooth", 0, ["ironSword"])
		if id == "": Play.S.bound = {}
		a = post("farmer", 1.5)
		if id == "running": RuneGifts._ran = 0.0
		if id == "height": main.hero.place(Arena.at + Vector3(0, 0.0, 0), PI)
		await strike()
		bit[id] = lost(a)
	ok("the Running blade bites deeper out of a sprint", bit.running > bit[""] * 1.25, str(bit))
	for on: bool in [false, true]:
		with("height", 1, ["ironSword"])
		if not on: Play.S.bound = {}
		a = post("farmer", 2.4)
		main.hands.jump = true
		await beat(12)
		Fight.press(true)
		Fight.press(false)
		await beat(50)
		bit["leap%s" % on] = lost(a)
		bit["open%s" % on] = a.open
		await beat(60)
	ok("the High hand out of a leap: harder, and down he goes", bit.leaptrue > bit.leapfalse * 1.2 and bit.opentrue > 0.4, str(bit))
	for step_ in 3:
		with("tooth", step_, ["ironSword"])
		a = post("farmer", 1.5)
		var n := 0
		while n < 5 and not a.marks.has("bleeding"):
			n += 1
			await strike()
		ok("the Wolf's tooth, age %d, at blow number %d" % [step_, n], n == int(Runes.num("tooth", "n_")))
	# the foot
	with("catFoot", 0, ["ironSword"])
	ok("the Cat's Hush", Runes.creep(2.0) > 3.0 and Runes.hush(10.0) < 4.0)
	with("landing", 1, ["ironSword"])
	a = post("farmer", 1.6)
	main.hero.place(Arena.at + Vector3(0, 5.0, 0), PI)
	main.hero.ground = false
	main.hero.p.y = Arena.at.y + 5.0
	await beat(100)
	ok("the Heavy landing", lost(a) > 6.0 and a.marks.has("dazed"), "%.0f %s, fell %.1f" % [lost(a), str(a.marks.keys()), RuneGifts.fell_by])
	with("landing", 1, ["ironSword"])
	a = post("farmer", 1.6)
	main.hands.jump = true
	await beat(90)
	ok("a common leap is none", lost(a) == 0.0)
	with("hunterStride", 0, ["ironSword"])
	a = post("wolf", 6.0)
	var bear := more("bear", 3.0, 7.0)
	ok("the Hunter's stride: the wolf lets him be, the Old Man does not", Runes.spared(a) and Runes.spared(bear) == not bear.K.has("boss"))
	a.grudge = 5.0
	ok("not one he has struck", not Runes.spared(a))
	with("ull", 0, ["ironSword"])
	main.hero.hill = 1.0
	var up_ := Runes.quick()
	main.hero.hill = -0.5
	ok("Ull's shoes, up and down", up_ > 1.05 and Runes.quick() > 1.15, "%.2f %.2f" % [up_, Runes.quick()])
	# the eye
	with("sugar", 0, ["ironSword"])
	Runes.picked("berry")
	var q := Runes.quick()
	Runes.struck()
	ok("Berry-blood, until a blow lands", q > 1.1 and Runes.quick() < 1.01, "%.2f" % q)
	with("sugar", 2, ["ironSword"])
	Runes.picked("berry")
	Runes.struck()
	ok("  deep: no blow ends it", Runes.quick() > 1.1)
	for arms: String in ["bow", "crossbow"]:
		with("archer", 0, [arms], false)
		Play.S.arrows = 20
		Play.S.gear.quiver = "quiver"
		a = post("farmer", 18.0)
		_look_at(a)
		Fight.guard(true)
		await beat(130)
		_look_at(a)
		await beat(2)
		var way := RuneGifts.would_fly(main.hero, Fight.hand_kind())
		var end: Vector3 = way.line[-1]
		Fight.press(true)
		Fight.press(false)
		await beat(60)
		Fight.guard(false)
		ok("the Archer's eye tells where it falls (%s)" % arms, Vector2(end.x - a.p.x, end.z - a.p.z).length() < 1.0 and lost(a) > 0.0 and RuneGifts._beads != null, "ends %.1f m from him, bit for %.0f" % [Vector2(end.x - a.p.x, end.z - a.p.z).length(), lost(a)])
	Flight.shaky = 1.0
	with("archer", 0, ["bow"], false)
	var wide := Flight.spread()
	with("archer", 1, ["bow"], false)
	ok("  blooded: his hand is steadier", Flight.spread() < wide * 0.6)
	with("sight", 0, ["ironSword"])
	a = post("farmer", 9.0)
	await beat(140)
	ok("the Raven's sight, standing still", RuneGifts._sees > 0.9 and RuneGifts._seen.has(a.fig))
	main.hands.k.w = 1.0
	await beat(120)
	main.hands.k.w = 0.0
	ok("  and gone as he walks", RuneGifts._sees < 0.05 and RuneGifts._seen.is_empty(), "%.2f" % RuneGifts._sees)
	with("keenEye", 0, ["ironSword"])
	post("wolf", 12.0)
	await beat(60)
	ok("the Keen Eye has shown one", used("keenEye") > 0.0)
	# the heart
	with("bloodDebt", 0, ["ironSword"])
	ok("the Blood-debt", Runes.owed(10.0) == 20.0 and Runes.owed_for(5.0) > 7.0)
	with("grudge", 0, ["ironSword"], true, {"heavy": "thor", "dash": "hare"})
	Play.S.blood = {}
	Runes.struck()
	ok("the Grudge fills his moves", RuneMoves.blood("heavy") > 0.1 and RuneMoves.blood("dash") > 0.1, str(Play.S.blood))
	for step_: int in [0, 2]:
		with("stoneGuard", step_, ["ironSword"])
		ok("the Stone guard, age %d" % step_, Runes.guard(0.4) < 0.21)
	with("einherjar", 0, ["ironSword"], true)
	a = post("axeman", 1.5)
	await beat(2)
	Play.S.hp = 2.0
	Fight.struck(60.0, a, {})
	await beat(5)
	ok("the Unfallen rises", not main.hero.down and Fight.hp() > 20.0 and a.marks.has("afraid"), "%.0f" % Fight.hp())
	Play.S.hp = 2.0
	await beat(60)
	Fight._slipped = 0.0
	Fight.struck(60.0, a, {})
	await beat(5)
	ok("  once a day", main.hero.down)
	Play.S.hp = 100.0
	main.hero.down = false
	await beat(200)

# ---------------------------------------------------------------- the marks

func _marks() -> void:
	with("whirl", 0, ["ironSword"])
	var a := post("axeman", 1.6)
	var b := more("axeman", 1.5, 2.6)
	RuneMarks.lay(a, "bleeding", 6.0)
	await beat(180)
	ok("who bleeds loses life by himself", lost(a) > 2.0, "%.1f in three seconds" % lost(a))
	RuneMarks.lay(a, "burning")
	await heavy_blow()
	ok("the Whirl throws the fire on", b.fire > 0.0 or RuneMarks.has(b, "burning"))
	with("stoneBiter", 0, ["ironSword"], false)
	var took := []
	for m: String in ["", "dazed"]:
		Play.S.blood.heavy = 1.0
		a = post("farmer", 4.5)
		if m: RuneMarks.lay(a, m, 9.0)
		await heavy_blow(100)
		took.append(lost(a))
	ok("the dazed are bitten harder by the Stone-biter", took[1] > took[0] * 1.3, str(took))
	a = post("captain", 4.0)
	a.dummy = false
	RuneMarks.lay(a, "afraid", 5.0)
	await beat(60)
	ok("who is afraid does not come at him", main.hero.p.distance_to(a.p) > 3.6, "%.1f m" % main.hero.p.distance_to(a.p))
	for m: String in RuneMarks.ALL:
		a = post("wolf", 4.0)
		RuneMarks.lay(a, m, 1.0)
		await beat(100)
		ok("%s passes" % m, not RuneMarks.has(a, m), str(a.marks))

# ---------------------------------------------------------------- the odd ways

func _odd() -> void:
	# every move out of a leap, in water, twice at once, and as he falls down dead
	for id: String in Runes.DEF:
		var slot: String = Runes.DEF[id].slot
		if not slot in Runes.MOVES: continue
		for where: String in ["air", "water", "twice", "dead", "gone"]:
			with(id, 2, ["bow" if slot == "shot" else "ironSword"])
			if slot == "shot": Play.S.gear.shield = null
			Play.S.arrows = 40
			Play.S.gear.quiver = "quiver"
			var a := post("farmer", 3.0)
			if where == "water":
				main.hero.place(_water(), 0.0)
				await beat(30)
			if where == "air":
				main.hands.jump = true
				await beat(8)
			for i in 2 if where == "twice" else 1:
				Play.S.blood[slot] = 1.0
				match slot:
					"heavy": await heavy_blow(6 if where in ["dead", "gone"] else 60)
					"guard": await guard_blow(6 if where in ["dead", "gone"] else 60)
					"dash":
						Fight.dash()
						await beat(6 if where in ["dead", "gone"] else 60)
					"shot": await let_go_at(a, "bow", 6 if where in ["dead", "gone"] else 60)
			if where == "gone": Arena.clear()      # they are all taken away in the midst of it
			if where == "dead":
				Play.S.hp = 1.0
				Fight._slipped = 0.0
				Fight.struck(50.0, a, {})
				await beat(40)
				main.hero.down = false
			await beat(100)
			if main.hero.p.y < -30.0 or not main.hero.p.is_finite(): ok("%s, %s: he is where he may be" % [id, where], false, str(main.hero.p))
			if id in ["raven", "north"] and not where in ["dead", "gone"]: await until(func() -> bool: return not RuneMoves.running(), 30.0)
			if RuneMoves.running(): ok("%s, %s: it has ended" % [id, where], false, str(RuneMoves._run.id))
			if RuneMoves._away: ok("%s, %s: his shield is home" % [id, where], false)
		RuneFx.clear()
	ok("every move out of a leap, in water, twice, dying, and with those it was meant for gone", true)
	# a rune woken instead while the other is at work
	with("raven", 2, ["ironSword"])
	Arena.clear()
	main.hero.place(Arena.at, PI)
	Fight.dash()
	await beat(50)
	Runes.bind("hare")
	await beat(100)
	ok("another woken as he glides", true)
	# in the cave
	Cave.enter()
	await until(func() -> bool: return Cave.inside() and UI.fading == null, 6.0)
	ok("in the cave", Cave.inside())
	for id: String in Runes.DEF:
		var slot: String = Runes.DEF[id].slot
		if not slot in Runes.MOVES: continue
		var p: Vector3 = main.hero.p
		Play.S.lib[id] = 1
		Play.S.bound = {slot: id}
		Play.S.blood = {slot: 1.0}
		Play.S.slots[0] = {"it": "bow" if slot == "shot" else "ironSword", "n": 1}
		Play.S.hand = 0
		Play.S.arrows = 40
		Play.S.gear.quiver = "quiver"
		Play.S.hp = 100.0
		Play.S.st = 100.0
		match slot:
			"heavy": await heavy_blow()
			"guard": await guard_blow()
			"dash":
				Fight.dash()
				await beat(80)
			"shot":
				Fight.guard(true)
				await beat(110)
				Fight.press(true)
				Fight.press(false)
				await beat(80)
				Fight.guard(false)
		await beat(60)
		if not Cave.inside() or not main.hero.p.is_finite() or main.hero.p.y < Cave.stands(main.hero.p.x, main.hero.p.z) - 0.6: ok("%s in the cave: he stands on its floor" % id, false, "%s, floor %.1f" % [str(main.hero.p), Cave.stands(main.hero.p.x, main.hero.p.z)])
		main.hero.place(p, 0.0)
	ok("every move in the cave", true)

# ---------------------------------------------------------------- against each kind there is

func _kinds() -> void:
	for id: String in Runes.DEF:
		var slot: String = Runes.DEF[id].slot
		if not slot in Runes.MOVES or slot == "dash" and id != "seal": continue
		var words := []
		for kind: String in (Arena.KINDS + Arena.TROLLS).map(func(q: Array) -> String: return q[0]):
			Arena.O.night = Arena.TROLLS.any(func(q: Array) -> bool: return q[0] == kind)      # by day they would stand there as stones
			Play.S.day.t = 23.0 if Arena.O.night else 11.0
			main.sky.hour = Play.S.day.t
			with(id, 1, ["bow" if slot == "shot" else "ironSword"])
			if slot == "shot": Play.S.gear.shield = null
			Play.S.arrows = 40
			Play.S.gear.quiver = "quiver"
			var a := post(kind, 8.0 if slot == "shot" else 2.2)
			if a.K.has("block"): up(a)
			match slot:
				"heavy": await heavy_blow(90)
				"guard": await guard_blow(90)
				"dash":
					Fight.dash()
					await beat(80)
				"shot": await let_go_at(a, "bow", 100)
			words.append("%s %.0f" % [kind, lost(a)])
			if not a.alive or not a.p.is_finite(): ok("%s on %s" % [id, kind], false)
		print("| %s | %s |" % [id, " | ".join(words)])
		RuneFx.clear()
	ok("every move on every kind", true)

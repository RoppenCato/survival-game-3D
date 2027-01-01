extends "res://tests/fight_test.gd"
## Every beast against every weapon and coat of its chapter, measured in the ring (Robin, 2026-12-29: "All the animals are very easy to kill and deal very little damage. You need to balance it."):
##   L=300 T=280 GODOT="--headless --fixed-fps 60" sh tools/run.sh bot=beast_test out=C:/folder [only=fells,hits,duels,arrows,bay,torch,food] [n=8] [who=boar,wolf] most=270
## fells: how many blows each takes; hits: what one hit of each takes off him, and how many fell him; duels: whole fights at a poor, a middling and a good hand; arrows: where one finds a deer.
## The tables go into docs/state/combat.md.

const HANDS := [0.0, 0.5, 0.9]      ## how often he answers a blow he sees coming: he only hammers; every other; nine of ten

## Who is met with what: [heading, who, [[what he has, arms, clothes, shield], ...], where they live ("" home water)]
const MET := {
	"start": ["A boar of the first island", {"boar": 1}, [["wooden sword, rags", ["woodSword"], "rags", false], ["wooden sword, leather, shield", ["woodSword"], "leather", true]], "start"],
	"cave": ["A wolf of the cave", {"wolf": 1}, [["wooden sword, rags", ["woodSword"], "rags", false]], "cave"],
	"two": ["Two wolves of the cave", {"wolf": 2}, [["wooden sword, rags", ["woodSword"], "rags", false], ["wooden sword, leather, shield", ["woodSword"], "leather", true]], "cave"],
	"boar": ["A boar", {"boar": 1}, [["wooden sword, rags", ["woodSword"], "rags", false], ["wooden sword, leather, shield", ["woodSword"], "leather", true], ["flint spear, leather, shield", ["flintSpear"], "leather", true]], ""],
	"wolf": ["A wolf alone", {"wolf": 1}, [["flint axe, leather, shield", ["flintAxe"], "leather", true], ["flint spear, wolf-skin, shield", ["flintSpear"], "wolf", true]], ""],
	"pack": ["Three wolves", {"wolf": 3}, [["flint axe, leather, no shield", ["flintAxe"], "leather", false], ["flint axe, leather, shield", ["flintAxe"], "leather", true], ["flint spear, wolf-skin, shield", ["flintSpear"], "wolf", true]], ""],
	"bear": ["The Old Man", {"bear": 1}, [["flint spear, wolf-skin, shield", ["flintSpear"], "wolf", true]], ""],
	"south": ["A boar of the south", {"boar": 1}, [["flint spear, wolf-skin, shield", ["flintSpear"], "wolf", true], ["forged sword, mail, shield", ["plainSword"], "mail", true]], "south"],
	"north": ["Three wolves of the north", {"wolf": 3}, [["forged sword, north's furs, shield", ["plainSword"], "north", true], ["bearded axe, long mail, shield", ["beardedAxe"], "long", true]], "north"],
	"sword": ["A swordsman", {"sword": 1}, [["forged sword, mail, shield", ["plainSword"], "mail", true]], "south"],
	"men": ["An axeman and a spearman", {"axeman": 1, "spearman": 1}, [["forged sword, mail, shield", ["plainSword"], "mail", true]], "south"],
	"band": ["A swordsman, an axeman and a spearman", {"sword": 1, "axeman": 1, "spearman": 1}, [["forged sword, mail, shield", ["plainSword"], "mail", true]], "south"],
	"captain": ["A ship's captain", {"captain": 1}, [["forged sword, mail, shield", ["plainSword"], "mail", true]], "south"]}
## What he has eaten by then (state=): a plain roast at home, a stew and a broth over the sea.
const EATS := {"": ["roastBoar", "berryDrink"], "south": ["boarStew", "angelicaBroth"], "north": ["boarStew", "angelicaBroth"]}
const BLADES := {"": ["stoneAxe", "woodSword", "cudgel", "stoneSpear", "flintAxe", "flintSpear", "ironSword", "raidAxe"], "south": ["flintSpear", "copperAxe", "ironSword", "plainSword", "beardedAxe", "broadSpear", "daneAxe"], "north": ["flintSpear", "copperAxe", "ironSword", "plainSword", "beardedAxe", "broadSpear", "daneAxe"]}
const COATS := {"": ["rags", "leather", "wolf", "bear"], "south": ["wolf", "padded", "mail", "long", "jarl"], "north": ["wolf", "padded", "mail", "north", "jarl"]}

func play() -> void:
	N = int(main.args.get("n", "8"))
	early = float(main.args.get("early", "0.15"))
	rng.seed = int(main.args.get("seed", "5"))
	seed(rng.seed)
	waits = true
	Fight.start()
	Beasts.tick(0.0)
	Arena.O.wear = "rags"
	Arena.O.arms = ["woodSword"]
	Arena.start()
	Main.it.sky.hour = 12.0
	for p: String in String(main.args.get("only", "fells,hits,duels")).split(","):
		say("== " + p)
		await call("_" + p)

func _who() -> Array: return String(main.args.get("who", "boar,wolf,pack,bear,south,north")).split(",")

func _live(there: String) -> void:
	Arena.there = there

## How many blows each takes, one after another as he gives them, from one that stands and faces him.
func _fells() -> void:
	for q: Array in [["", ["boar", "deer", "wolf", "bear"]], ["south", ["boar", "deer"]], ["north", ["wolf", "deer"]]]:
		_live(q[0])
		row(["Blows to fell" + (" (%s)" % q[0] if q[0] else "")] + q[1])
		for w: String in BLADES[q[0]]:
			var line := [w if w else "bare hands"]
			for kind: String in q[1]:
				he([w] if w else [])
				var b := post(kind, 1.9)
				b.hp = b.K.hp
				b.most = b.hp
				await beat(20)
				var hits: int = Fight.stat.hits
				for k in 9000:
					if not b.alive: break
					b.st = "rest"
					b.t = 99.0
					b.open = 0.0
					b.bal = 0.0
					Play.S.st = 100.0
					b.p = Vector3(Arena.at.x, b.p.y, Arena.at.z - 1.9)
					main.hero.p = Vector3(Arena.at.x, main.hero.p.y, Arena.at.z)
					if k % 6 == 0:
						Fight.press(true)
						Fight.press(false)
					await beat()
				line.append(str(Fight.stat.hits - hits) if not b.alive else "-")
			row(line)
	_live("")

## What one hit takes of his hundred, and how many of the hardest-common one fell him.
func _hits() -> void:
	for q: Array in [["", ["boar", "wolf", "bear"]], ["south", ["boar"]], ["north", ["wolf"]]]:
		_live(q[0])
		row(["One hit takes" + (" (%s)" % q[0] if q[0] else ""), "blow"] + COATS[q[0]])
		for kind: String in q[1]:
			he(["woodSword"])
			var b := post(kind, 3.0)
			var L := [["charge", 1.0], ["tusks", Beasts.TUSKS]] if kind == "boar" else []
			for i in b.K.get("atk", []).size(): L.append([["first", "second", "third"][i], b.K.atk[i].d])
			for A: Array in L:
				var line := [b.K.n, A[0]]
				for wear: String in COATS[q[0]]:
					he(["woodSword"], wear)
					var d: float = b.K.dmg * A[1] * (1.0 - Garb.worn())
					line.append("%.0f (%d)" % [d, ceili(100.0 / d)])
				row(line)
	_live("")

## The same fights with one weapon after another, so that they can be held against each other:  only=arms who=start,boar,wolf,pack,bear,farmer,sword,two,south,north with=woodSword,tuskDagger,flintAxe,flintSpear [hands=0,0.5,0.9]
const RIVALS := {"start": [{"boar": 1}, "rags", false, "start"], "boar": [{"boar": 1}, "leather", true, ""], "wolf": [{"wolf": 1}, "leather", true, ""], "pack": [{"wolf": 3}, "wolf", true, ""], "bear": [{"bear": 1}, "wolf", true, ""],
	"farmer": [{"farmer": 1}, "leather", true, ""], "sword": [{"sword": 1}, "leather", true, ""], "two": [{"axeman": 1, "spearman": 1}, "wolf", true, ""], "captain": [{"captain": 1}, "mail", true, ""],
	"south": [{"boar": 1}, "mail", true, "south"], "north": [{"wolf": 3}, "north", true, "north"]}
func _arms() -> void:
	var hands := []
	for q: String in String(main.args.get("hands", "0,0.5,0.9")).split(","): hands.append(float(q))
	for w: String in _who():
		var m: Array = RIVALS[w]
		_live(m[3])
		for it: String in String(main.args.get("with", "woodSword,tuskDagger,flintAxe,flintSpear")).split(","):
			for k: float in hands:
				var won := 0
				var sum := {"t": 0.0, "lost": 0.0, "hits": 0.0}
				rng.seed = 5
				for i in N:
					var r := await duel(m[0], [it], m[1], m[2] and not Fight.item(it).get("hand") in Arms.TWO, k, 150.0)
					won += int(r.won)
					for q: String in sum: sum[q] += float(r[q]) / N
				print("ARMS %s %s %.2f won %d of %d secs %.0f lost %.0f blows %.1f" % [w, it, k, won, N, sum.t, sum.lost, sum.hits])
				await get_tree().process_frame
	_live("")

func _duels() -> void:
	for w: String in _who():
		var m: Array = MET[w]
		_live(m[3])
		await table(m[0], m[1], m[2], HANDS, 150.0)
	_live("")

## Each fight without food and rest, with the one, the other and both (Robin, 2027-01-01: "without foodbuff and rested you are at a disadvantage (but not helpless) and if you are buffed its a normal challenge (but not easy)"):
##   only=states n=24 [state=none,food,rested,both] [who=boar,...] [set=1: only that gear of MET]     one line a fight: won by a poor, a middling and a good hand, and the health lost
func _states() -> void:
	var of := String(main.args.get("state", "none,food,rested,both")).split(",")
	for w: String in _who():
		var m: Array = MET[w]
		_live(m[3])
		eats = EATS.get(m[3], EATS[""])
		for i in m[2].size():
			if main.args.has("set") and int(main.args.set) != i: continue
			var s: Array = m[2][i]
			for q: String in of:
				state = q
				rng.seed = int(main.args.get("seed", "5"))
				var won := []
				var lost := []
				for k: float in HANDS:
					var n := 0
					var sum := 0.0
					for j in N:
						var r := await duel(m[1], s[1], s[2], s[3], k, 150.0)
						n += int(r.won)
						sum += r.lost
					won.append("%d" % n)
					lost.append("%.0f" % (sum / N))
					await get_tree().process_frame
				print("STATE | %s | %s | %s | %s | %s |" % [m[0], s[0], q, " / ".join(won), " / ".join(lost)])
	state = ""
	_live("")

## Where an arrow finds a beast and what it does there: a full draw, the beast on its guard; then arrows really shot at a stag.
## at: [so far along it from hips (0) to neck (1), so far up or down, in lengths of its trunk], or a joint's name.
const AIMED := {"its head": "head", "its neck": "neck", "behind its shoulder": [0.68, -0.05], "its breast, low": [0.85, -0.2], "its belly": [0.35, -0.1], "its back": [0.35, 0.16], "its haunch": [-0.1, 0.0], "a foreleg": "fL_lo"}
func _arrows() -> void:
	row(["Arrows to fell it, a full draw", "from", "aimed at", "goes in", "wooden bow", "elm bow", "elm bow, flint"])
	for kind: String in ["deer", "boar", "wolf"]:
		he(["bow"])
		var b := post(kind, 12.0)
		b.K = b.K.duplicate()
		for side: float in [PI / 2.0, 0.0, PI]:
			b.yaw = side
			for k in 20:
				b.yaw = side
				await beat()
			b.fig.rotation.y = 0.0
			b.rotation.y = side
			b.fig.sk.force_update_transform()
			for aim: String in AIMED:
				if side != PI / 2.0 and not aim in ["its head", "its haunch"]: continue
				var hips := b.fig.bone("hips").origin
				var neck := b.fig.bone("neck").origin
				var at: Vector3 = b.fig.bone(AIMED[aim]).origin if AIMED[aim] is String else hips.lerp(neck, AIMED[aim][0]) + Vector3.UP * AIMED[aim][1] * hips.distance_to(neck)
				var from := main.hero.p + Vector3(0, 1.4, 0)
				var u := (at - from).normalized()
				at -= u * 0.15
				var k := Kin.placed(b, at, u)
				var line := [b.K.n, "the side" if side == PI / 2.0 else "before" if side == 0.0 else "behind", aim, "%s (x%.2f)" % [Kin.where(b, at, u), k]]
				for d: float in [Fight.BOW.d, Fight.BOW.d * 1.35, Fight.BOW.d * 1.35 * Fight.BOW.flint]: line.append("%d" % ceili(b.K.hp / (d * k)))
				row(line)
	he(["bow"])
	var done := {}
	for i in 12:
		var b := post("deer", 12.0)
		b.hp = b.K.hp
		b.most = b.hp
		b.yaw = PI / 2.0 + rng.randf_range(-0.5, 0.5)
		await beat(20)
		Fight.guard(true)
		var hp := b.hp
		for j in 110:
			main.view.tick(T, main.hero, Fight.near)
			var c := main.cam.global_position
			var to: Vector3 = b.fig.bone("hips").origin.lerp(b.fig.bone("neck").origin, 0.66) + Vector3(0, -0.05, 0)
			main.view.yaw = atan2(to.x - c.x, to.z - c.z)
			main.view.pitch = atan2(c.y - to.y, Vector2(to.x - c.x, to.z - c.z).length())
			await beat()
		Fight.press(true)
		Fight.press(false)
		await beat(80)
		Fight.guard(false)
		var how := "missed" if b.hp >= hp else "felled" if not b.alive else "%.0f of %.0f" % [hp - b.hp, hp]
		done[how] = done.get(how, 0) + 1
	print("twelve arrows at a stag on its guard, twelve metres off, aimed behind its shoulder: ", done)

## A stag that is wounded and pressed: how often it turns, and what it does to a man who only runs after it, and to one who steps aside.
func _bay() -> void:
	for skill: float in [0.0, 0.9]:
		var turned := 0
		var struck := 0
		var lost := 0.0
		for i in 10:
			he(["flintSpear"], "leather")
			Arena.clear()
			main.hero.place(Arena.at, PI)
			var b := Arena.put("deer", Arena.at.x + i * 0.3, Arena.at.z - 3.0)
			Arena.foes = [b]
			b.hp = b.most * 0.5
			b.flee(main.hero.p)
			Play.S.hp = 100.0
			var was := ""
			for k in 900:
				var a: Hero = main.hero
				var way := atan2(b.p.x - a.p.x, b.p.z - a.p.z)
				main.view.yaw = way
				main.hands.k.w = 1.0 if b.d > 1.5 else 0.0
				if b.d > 9.0: b.p = a.p + Vector3(sin(way), 0, cos(way)) * 4.0      # as if a thicket had held it up
				if b.st == "bay" and was != "bay": turned += 1
				if skill > 0.0 and b.st == "gores" and was == "bay":
					main.hands.k.a = 1.0
					Fight.dash()
				was = b.st
				await beat()
				main.hands.k.a = 0.0
			struck += int(Play.S.hp < 99.0)
			lost += 100.0 - Play.S.hp
			main.hands.drop()
		print("| %s | turned %d times in ten hunts of 15 s | struck him in %d | health lost %.0f a hunt |" % ["he only runs after it" if skill == 0.0 else "he steps aside", turned, struck, lost / 10.0])

## Three wolves and a fire in his hand: he stands there for twenty seconds, and then without it.
func _torch() -> void:
	for lit_: bool in [true, false]:
		he(["flintAxe"], "leather")
		Arena.clear()
		main.hero.place(Arena.at, PI)
		Arena.foes = []
		for i in 3: Arena.foes.append(Arena.put("wolf", Arena.at.x + (i - 1) * 4.0, Arena.at.z - 11.0))
		for b: Foe in Arena.foes: b.st = "close"
		Play.S.torch_on = lit_
		Play.wear()
		Play.S.hp = 100.0
		var near_ := 99.0
		var t := 0.0
		while t < 20.0 and Play.S.hp > 0.0 and not main.hero.down:
			await beat()
			t += T
			for b: Foe in Arena.foes: near_ = minf(near_, b.d)
		print("| Three wolves about him who only stands there, leather, %s | %.0f s | the nearest %.1f m | health lost %.0f |" % ["a torch held" if lit_ else "no torch", t, near_, 100.0 - Play.S.hp])
		if lit_: want(Play.S.hp > 99.0, "a held torch keeps them off")
	await beat(500)      # he wakes again before the next part
	he([])

## A roast eaten with a wolf upon him does its good over some seconds, at peace at once, and the drink always at once.
func _food() -> void:
	he(["woodSword"])
	var give := func(it: String) -> void:
		Play.S.hp = 40.0
		Play.S.slots[5] = {"it": it, "n": 1}
		Play._hurt_at = -99.0
		Play._eat(5)
	Arena.clear()
	Arena.foes = []
	await beat(30)
	give.call("roastBoar")
	var heal: float = Play.S.hp - 40.0
	want(heal > 0.0, "at peace the roast gives %.0f at once" % heal)
	var b := Arena.put("wolf", Arena.at.x, Arena.at.z - 9.0)
	Arena.foes = [b]
	b.st = "close"
	b.dummy = true
	await beat(10)
	give.call("roastBoar")
	var first: float = Play.S.hp - 40.0
	await beat(60)
	var one: float = Play.S.hp - 40.0
	await beat(int(60.0 * heal / Digest.FLOW))
	want(first < 1.0 and one > 2.0 and one < heal and absf(Play.S.hp - 40.0 - heal) < 5.0, "with a wolf before him %.0f, after a second %.0f, in the end %.0f" % [first, one, Play.S.hp - 40.0])
	give.call("healingDrink")
	want(Play.S.hp > 45.0, "the drink helps at once: %.0f" % (Play.S.hp - 40.0))
	give.call("roastBoar")
	await beat(20)
	Arena.clear()
	Arena.foes = []
	await beat(40)
	want(absf(Play.S.hp - 40.0 - heal) < 1.0, "the wolf gone, what was left comes at once: %.0f" % (Play.S.hp - 40.0))

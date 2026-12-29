extends "res://tests/fight_test.gd"
## Men of two sides (Foe.team, Foe.brain, src/wits.gd):  sh tools/run.sh bot=sides_test
## They fight each other, his own are never found by his blade or by a friend's arrow, no more than two strike at one man at once, and nobody stands in another.

class Plain extends Wits:
	var mid := 0      ## how often he has taken a new man in the middle of a blow
	func think(dt: float) -> Array:
		if mark() == null:
			if b.st in ["wind", "strike"]: mid += 1
			var m := 1e9
			for q: Wits in all:
				if q.b.team != b.team and b.p.distance_to(q.b.p) < m:
					m = b.p.distance_to(q.b.p)
					foe = q.b
		return super(dt)

func man(kind: String, x: float, z: float, team: int) -> Foe:
	var b := Arena.put(kind, Arena.at.x + x, Arena.at.z + z)
	b.team = team
	if team:
		b.K = b.K.duplicate()
		b.K.erase("foe")
		b.K.ally = true
	b.rng.seed = rng.randi()      # by itself it goes by where he stands: the same fight every time
	Plain.new(b)
	b.keep = true
	Arena.foes.append(b)
	return b

func clean() -> void:
	Arena.clear()
	Wits.start()
	he(["ironSword"])
	main.hero.place(Arena.at + Vector3(0, 0, 14), PI)

func play() -> void:
	rng.seed = int(main.args.get("seed", "5"))
	Fight.start()
	Beasts.tick(0.0)
	Arena.O.wear = "rags"
	Arena.O.arms = ["ironSword"]
	Arena.start()
	Main.it.sky.hour = 12.0
	await _two_and_two()
	await _friend_and_blade()
	await _arrows()
	var a := man("axeman", 3, 3, 0)
	Beasts.gone(a)
	want(Wits.all.all(func(q: Wits) -> bool: return q.b != a), "one taken out of the world is in nobody's mind")
	Wits.start()

func _two_and_two() -> void:
	var N2 := int(main.args.get("n", "24"))
	var won := [0, 0]
	var order := [0, 0]
	var most := 0
	var near := 9.0
	var held := 0
	var within := {}
	var longest := 0.0      # how long two stood within 0.45 m of each other at a stretch
	var his := 0.0
	var secs_ := 0.0
	for n in N2:
		clean()
		# who is made first, and on whose side the hero stands, goes by turns
		if n % 4 > 1: main.hero.place(Arena.at + Vector3(0, 0, -14), 0.0)
		var L := []
		for team: int in ([0, 1] if n % 2 == 0 else [1, 0]):
			var s := 1.0 if team else -1.0
			L.append_array([man("sword", -1.5, 4 * s, team), man("axeman", 1.5, 4 * s, team), man("spearman", 0.5, 5 * s, team)])
		var t := 0.0
		while t < 90.0 and L.any(func(q: Foe) -> bool: return q.alive and q.team == 0) and L.any(func(q: Foe) -> bool: return q.alive and q.team == 1):
			await beat()
			t += T
			for h: Foe in L:
				if not h.alive: continue
				var at_it := L.filter(func(q: Foe) -> bool: return q.alive and is_same(q.brain.foe, h) and q.st in ["wind", "strike"])
				if at_it.size() > 2 and most < 3: say("   three at one man in fight %d after %.1f s: %s" % [n, t, at_it.map(func(q: Foe) -> String: return "%s %s, new man in a blow %d" % [q.k, q.st, q.brain.mid])])
				most = maxi(most, at_it.size())
				if h.up > 0.0: held += 1
			if t > 1.0:
				for i in L.size():
					for j in i:
						if not (L[i].alive and L[j].alive): continue
						var d := Vector2(L[i].p.x - L[j].p.x, L[i].p.z - L[j].p.z).length()
						near = minf(near, d)
						var k := "%d %d %d" % [n, i, j]
						within[k] = within.get(k, 0.0) + T if d < 0.45 else 0.0
						longest = maxf(longest, within[k])
		secs_ += t
		his += 100.0 - Play.S.hp
		var a: int = L.filter(func(q: Foe) -> bool: return q.alive and q.team == 0).size()
		var c: int = L.filter(func(q: Foe) -> bool: return q.alive and q.team == 1).size()
		if a != c: order[int((a > c) != (n % 2 == 0))] += 1      # 0: those made first have won
		if a > c: won[0] += 1
		elif c > a: won[1] += 1
	say("three against three, %d times: %d and %d won (made first %d, second %d), %.0f s each; at most %d struck at one man at once; never nearer than %.2f m" % [N2, won[0], won[1], order[0], order[1], secs_ / N2, most, near])
	want(won[0] + won[1] >= N2 * 0.9, "the fights come to an end")
	want(mini(won[0], won[1]) >= N2 * 0.25, "neither side is the stronger for being his")
	want(mini(order[0], order[1]) >= N2 * 0.25, "nor for having been made first")
	want(most <= 2, "no more than two strike at one man at once")
	want(near > 0.3 and longest < 0.3, "nobody stands in another man: thrown against him now and then, for %.2f s at the most" % longest)
	want(held > 0, "shields go up against another man's blow")
	want(his == 0.0, "he who stands by is not struck")

func _friend_and_blade() -> void:
	clean()
	main.hero.place(Arena.at, PI)
	main.view.yaw = PI
	var a := man("axeman", 0.35, -1.2, 1)
	a.dummy = true
	var hp := a.hp
	for i in 5:
		Fight.press()
		await beat(6)
		Fight.let_go()
		await beat(50)
	want(a.hp == hp, "his blade does not find his own man")
	want(a.alive, "and he stands there still")

func _arrows() -> void:
	clean()
	var bow := man("archer", 0, -12, 0)
	var friend := man("axeman", 0.0, -8, 0)
	friend.dummy = true
	var foe := man("sword", 0, 2, 1)
	foe.dummy = true
	foe.K.erase("block")
	var hp := friend.hp
	var had := foe.hp
	var t := 0.0
	while t < 25.0 and foe.alive:
		await beat()
		t += T
	say("an archer at 14 m, 25 s: %.0f of %.0f left to the one he shot at" % [foe.hp, had])
	want(bow.alive and friend.hp == hp, "an arrow goes by a friend")
	want(foe.hp < had, "and finds a man of the other side")

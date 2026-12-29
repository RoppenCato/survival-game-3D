extends "res://tests/fight_test.gd"
## The trolls fought by script, in their ring:   sh tools/run.sh bot=troll_fight out=C:/folder who=brute [only=arms,men,gear,knees,stone,rock,held] [n=12]
## A player here is one number, his skill: how often he sees a blow coming and does something about it.

var who := "brute"

func play() -> void:
	who = main.args.get("who", "brute")
	N = int(main.args.get("n", "12"))
	rng.seed = int(main.args.get("seed", "5"))
	Fight.start()
	Beasts.tick(0.0)
	Arena.O.wear = "leather"
	Arena.O.arms = ["flintSpear"]
	Arena.O.who = {who: 1}
	Arena.start()
	Arena._room_for({who: 1})
	for p: String in String(main.args.get("only", "men,knees,stone,rock,held")).split(","):
		say("== " + p)
		await call("_" + p)

func them() -> Troll:
	for b in Arena.foes: if is_instance_valid(b) and b is Troll: return b
	return null

func keys(w := 0.0, a := 0.0, s := 0.0, d := 0.0) -> void:
	main.hands.k.w = w
	main.hands.k.a = a
	main.hands.k.s = s
	main.hands.k.d = d

## How long until the blow he is about lands, or 9.
func soon(b: Troll) -> float:
	if b is TrollOld and b.st in ["wind", "strike"] and b.a.n == "sweep":      # it comes along the ground: he goes through it when it is there
		return 9.0 if b._swept else 0.08 if b.st == "strike" and b._from_hand(b._side, h().p)[1] < 4.6 else 0.6
	if b.st == "wind": return b.t + b.a.hits - b.a.wind
	if b.st == "strike" and not b.did and not b._swept: return b.a.hits - (b.a.end - b.t)
	return 9.0

## One fight, his skill and what he carries given.
func one(skill: float, arms: Array, wear: String, most_ := 240.0) -> Dictionary:
	he(arms, wear, false)
	Arena.O.hard = "game"
	Arena.begin({who: 1})
	Play.S.hp = Play.max_hp()
	Play.S.st = Play.max_st()
	main.hands.drop()
	_soles.clear()
	var b := them()
	var h: Hero = main.hero
	var t := 0.0
	var saw := {}
	var will := false
	var click := 0.0
	var still := 0.0
	var was := b.p
	var o := {"stuck": 0.0, "blows": {}, "slid": 0.0, "air": 0.0, "in": 0.0, "down": 0, "shots": 0}
	var last := ""
	var reach: float = Fight.ARM[Fight.hand_kind()].reach
	while t < most_ and b.alive and not h.down:
		main.view.yaw += angle_difference(main.view.yaw, atan2(b.p.x - h.p.x, b.p.z - h.p.z)) * 0.14
		var left := soon(b)
		var answered := is_same(saw.get("s"), b.stroke)
		click -= T
		if left < 9.0 and not answered and left < early + 0.10 + rng.randfn(0.0, 0.04):
			saw = {"s": b.stroke}
			will = rng.randf() < skill
			o.blows[b.last_n] = o.blows.get(b.last_n, 0) + 1
			if will and b.d < 7.0 or will and b.a.how == "lob":
				if b.a.how == "sweep": keys(0.0, 0.0, 1.0)
				else: keys(0.0, 1.0 if rng.randf() < 0.5 else 0.0, 0.4)
				Fight.dash()
				click = 0.35
		elif h.dash.is_empty(): keys(1.0 if b.d > reach + b.K.r * 0.6 else 0.0)
		if click <= 0.0 and b.d < reach + b.K.r + 0.5 and Play.S.st > (8.0 if skill < 0.3 else 24.0) and not (skill > 0.5 and left < 0.45):
			Fight.press(true)
			Fight.press(false)
			click = 0.14 + rng.randf() * 0.1 if skill < 0.3 or rng.randf() < 0.62 else 0.5 + rng.randf() * 0.3
		await beat()
		t += T
		if b.st == "down" and last != "down": o.down += 1
		if main.args.has("times"): main.set_meta("times", _add(main.get_meta("times", {}), b.st + (" " + b.last_n if b.st == "wind" or b.st == "strike" else "")))
		last = b.st
		still = still + T if b.p.distance_to(was) < 0.02 and b.st == "close" else 0.0
		o.stuck = maxf(o.stuck, still)
		was = b.p
		_feet(b, o)
	main.hands.drop()
	o.won = not b.alive
	o.fell = h.down
	o.secs = t
	o.hp = Play.S.hp
	o.his = b.hp
	o.hits = Fight.stat.hits
	return o

static func _add(D: Dictionary, n: String) -> Dictionary:
	D[n] = snappedf(D.get(n, 0.0) + T, 0.0001)
	return D

var _soles := {}
## How far a foot that stands moves on the ground, and how far one hangs over it.
func _feet(b: Troll, o: Dictionary) -> void:
	if b.fig == null or not b.visible or b.st == "dead": return
	for q in b.body.soles:
		if q.hand: continue
		var at := b.body.X * b.body.P[q.k]
		var g := b.ground(at.x, at.z)
		var high: float = at.y - q.low * b.size - g
		if q.down and q.s >= 1.0:
			var w: Variant = _soles.get(q.k)
			if w is Vector3:
				var by := Vector2(at.x - w.x, at.z - w.z).length() / T
				o.n = o.get("n", 0) + 1
				if by > 0.12:
					o.bad = o.get("bad", 0) + 1
					if main.args.has("feet"): print("%s slides %.1f m/s: %s %s ct %.2f v %.1f, out of place %.2f of %.2f, d %.1f" % [b.fig.S.bones[q.k], by, b.st, b.clip if b._show_one else "going", b.ct, b.v, Vector2(q.at.x - at.x, q.at.z - at.z).length(), q.reach, b.d])
				o.slid = maxf(o.slid, by)
			o.air = maxf(o.air, high)
			o["in"] = maxf(o["in"], -high)
			_soles[q.k] = at
		else: _soles.erase(q.k)

## The same man, who sees seven blows of ten coming, in what chapter 1 gives him and in what chapter 2 gives him. row=0 or 1: only the one. Rounds of several runs (seed=) are added up from the lines that begin with GEAR.
func _gear() -> void:
	var skill := float(main.args.get("skill", "0.7"))
	for q: Array in [["flintAxe", "wolf"], ["ironSword", "mail"]].slice(int(main.args.get("row", "0")), int(main.args.get("row", "1")) + 1):
		var won := 0
		var by := {}
		var L := []
		var left := 0.0
		for i in N:
			var o: Dictionary = await one(skill, [q[0]], q[1])
			won += int(o.won)
			if o.fell: by[them().last_n if them() else "?"] = by.get(them().last_n if them() else "?", 0) + 1
			elif not o.won: by["time"] = by.get("time", 0) + 1
			L.append(roundi(o.secs))
			left += (o.hp if o.won else o.his) / N
			await get_tree().process_frame
		say("GEAR %s %s %s %.2f won %d of %d secs %s left %.0f by %s" % [who, q[0], q[1], skill, won, N, L, left, JSON.stringify(by)])

func _men() -> void:
	for q: Array in [["flintSpear", "leather", 0.3], ["flintSpear", "leather", 0.7], ["flintAxe", "wolf", 0.7], ["ironSword", "wolf", 0.85], ["ironSword", "wolf", 1.0]].slice(int(main.args.get("row", "0"))):
		var won := 0
		var fell := 0
		var secs_ := 0.0
		var left := 0.0
		var his := 0.0
		var stuck := 0.0
		var blows := {}
		var worst := {"slid": 0.0, "air": 0.0, "in": 0.0}
		var down := 0
		var bad := 0
		var feet := 0
		for i in N:
			var o: Dictionary = await one(q[2], [q[0]], q[1])
			won += int(o.won)
			fell += int(o.fell)
			secs_ += o.secs / N
			left += o.hp / N
			his += maxf(0.0, o.his) / N
			down += o.down
			stuck = maxf(stuck, o.stuck)
			for k: String in o.blows: blows[k] = blows.get(k, 0) + o.blows[k]
			for k: String in worst: worst[k] = maxf(worst[k], o[k])
			bad += o.get("bad", 0)
			feet += o.get("n", 0)
			await get_tree().process_frame
		say("%s %s skill %.2f: won %d fell %d of %d, %.0f s, his life left %.0f, the troll's %.0f, down %d, stood still %.1f s; %s; feet %s, sliding in %d of %d" % [q[0], q[1], q[2], won, fell, N, secs_, left, his, down, stuck, blows, worst, bad, feet])
		want(stuck < 8.0, "he does not stand and do nothing: %.1f s" % stuck)
		if main.args.has("times"):
			say("   seconds: %s" % main.get_meta("times", {}))
			main.set_meta("times", {})
		want(won + fell >= N - 1, "a fight comes to an end")

## What he leaves: E on the body, and on the stone (with a pick in the bag).
func _loot() -> void:
	if who == "old":
		await _drives()
		return
	for how: String in ["dead", "stone"]:
		he(["ironSword"], "leather")
		Arena.begin({who: 1})
		var b := them()
		if how == "stone" and not b.K.has("day"): return
		await beat(20)
		if how == "dead": b.hurt(9999.0, h().p, 1.0, {"him": true})
		else: b._to_stone()
		for i in 60 * 9: await beat()
		want(b.st == how, "he is " + b.st)
		var c: Vector3 = b.fig.bone("chest").origin if how == "dead" else b.p
		var r: float = b.K.r * b.size + 0.6
		main.hero.place(Vector3(c.x + r, b.ground(c.x + r, c.z), c.z), -PI / 2.0)
		var had := Trolls.GIVES[who].keys().map(func(it: String) -> int: return Play.count(it)) as Array
		var silver := Play.count("silver")
		var o: Variant = Play.what()
		want(o is Dictionary and o.label == ("Take the hide" if how == "dead" else "Break the stone"), "E there: %s" % (o.label if o is Dictionary else o))
		if not o is Dictionary: return
		if how == "stone":
			Play.S.slots[23] = null
			var pick: Variant = Play.S.slots.duplicate()
			for i in Play.S.slots.size(): if Play.S.slots[i] and Play.hand_kind_of(Play.S.slots[i].it) == "pick": Play.S.slots[i] = null
			o.go.call()
			want(is_instance_valid(b) and not b.looted, "without a pick the stone stands")
			Play.S.slots = pick
			Play.give("flintPick", 1, true)
			o = Play.what()
		o.go.call()
		if how == "dead":
			var i := 0
			for it: String in Trolls.GIVES[who]:
				want(Play.count(it) - had[i] == Trolls.GIVES[who][it], "%d %s of him" % [Play.count(it) - had[i], it])
				i += 1
		else: want(Play.count("silver") > silver, "%d silver out of the stone" % (Play.count("silver") - silver))
		await beat(2)
		o = Play.what()
		want(not (o is Dictionary and o.label in ["Take the hide", "Break the stone"]), "and once only")

## The very old one: he comes up, strikes, and when his hands have had enough he goes and leaves what was in them.
func _drives() -> void:
	he(["ironSword"], "wolf")
	Arena.begin({who: 1})
	var b := them() as TrollOld
	var seen := {}
	var t := 0.0
	while t < 24.0 and b.st != "hold":
		await beat()
		t += T
		seen[b.st] = true
	want(b.st == "hold", "he is up after %.0f s" % t)
	for n: String in ["L", "R"]:
		var w := b.fig.bone("hand" + n).origin
		var f := b.fig.bone("f11" + n).origin
		want(absf(w.y - b._level - 1.6) < 0.5 and f.y - b._level > 0.1 and f.y - b._level < 2.3, "his hand %s lies on the edge: wrist %.1f, finger %.1f over it" % [n, w.y - b._level, f.y - b._level])
	var had := Lying._list().size()
	var hit := 0
	t = 0.0
	while t < 60.0 and b.alive:
		await beat()
		t += T
		if b.d < 3.4 and absf(b.p.y - h().p.y) < 1.5 and int(t / T) % 30 == 0:
			hit += 1
			b.hurt(40.0, h().p, 1.0, {"him": true})
		else: keys(1.0 if b.d > 3.0 else 0.0)
		main.view.yaw += angle_difference(main.view.yaw, atan2(b.p.x - h().p.x, b.p.z - h().p.z)) * 0.14
		seen[b.st] = true
		Play.S.hp = Play.max_hp()
	want(b.drove and seen.has("snatch"), "he has had enough, and took his hand back on the way: %s" % [seen.keys()])
	want(Lying._list().size() - had == Trolls.GIVES.old.size(), "he leaves %d things" % (Lying._list().size() - had))
	for i in 60 * 15: await beat()
	want(not is_instance_valid(b) or b.off, "and is gone")

## His legs hurt enough, he goes down; the head is worth more; he gets up again.
func _knees() -> void:
	he(["ironSword"], "leather")
	Arena.begin({who: 1})
	var b := them()
	if not b.K.has("knees"): return
	for i in 30: await beat()
	var n := 0
	while b.st != "down" and n < 40:
		b.part = "leg"
		b.part_k = 1.0
		b._found = b.now
		b.hurt(12.0, h().p, 1.0, {"him": true})
		n += 1
	want(b.st == "down", "%d blows on the legs bring him down" % n)
	for i in maxi(100, int(b.K.down * 33.0)): await beat()      # a big one takes his time to get there
	var y: float = b.fig.bone("head").origin.y - b.p.y
	y -= 0.40 * b.K.scale * b.size
	want(y < 1.7, "his head is within reach: %.2f m up" % y)
	var hp := b.hp
	b.finds(b.fig.bone("head").origin + Vector3(0, 1, 0.2), b.fig.bone("head").origin + Vector3(0, 0, 0.5))
	want(b.part == "head", "a blade over it finds the head: " + b.part)
	b.hurt(10.0, h().p, 1.0, {"him": true})
	want(hp - b.hp > 18.0, "and it is worth more: %.0f for 10" % (hp - b.hp))
	n = 0
	while b.st == "down" and n < 900:
		await beat()
		n += 1
	want(b.st == "close", "he is up again after %.1f s: %s" % [n * T, b.st])

## The day makes a stone of him, that stands in the way and stays.
func _stone() -> void:
	he(["ironSword"], "leather")
	Arena.begin({who: 1})
	var b := them()
	if not b.K.has("day"): return
	for i in 60: await beat()
	want(b.alive, "by night he lives")
	Sky3.to(9.0)
	var n := 0
	while b.st != "stone" and n < 600:
		await beat()
		n += 1
	want(b.st == "stone" and n * T < b.K.get("hardens", 3.0) + 1.0, "by day he turns after %.1f s" % (n * T))
	for i in 400: await beat()
	want(b.turned >= 1.0 and not b.stone.is_empty() and Things.is_solid(b.stone), "and stands there as a stone")
	Arena.clear()
	await beat(3)
	Sky3.to(23.0)

## A stone thrown comes to where he stood, or thereabouts; and to nobody who has moved.
func _rock() -> void:
	he(["ironSword"], "leather")
	Arena.begin({who: 1})
	var b := them()
	var L := []
	for q: Dictionary in b.K.atk: if q.how == "lob": L.append(q)
	if L.is_empty(): return
	var hits := 0
	for i in 8:
		Play.S.hp = Play.max_hp()
		h().down = false
		main.hero.place(Arena.at + Vector3(0, 0, 10.0), PI)
		b.p = Arena.at + Vector3(0, 0, -6.0 + i)
		b.hx = b.p.x
		b.hz = b.p.z
		b.yaw = 0.0
		b.d = 16.0 - i
		b._wind(L[0])
		var hp: float = Play.S.hp
		for k in 260 + int(L[0].wind * 60.0):
			await beat()
			if b.st == "close": b.cd = 9.0
			if TrollStone.all.is_empty() and k > 60.0 * L[0].wind + 40.0: break
		hits += int(Play.S.hp < hp)
	want(hits >= 6, "%d of 8 stones find one who stands still" % hits)
	want(TrollStone.all.is_empty(), "and none is left in the air")

func _held() -> void:
	he(["ironSword"], "leather")
	Arena.begin({who: 1})
	var b := them()
	var L := []
	for q: Dictionary in b.K.atk: if q.how == "grab": L.append(q)
	if L.is_empty(): return
	main.hero.place(b.p + Vector3(sin(b.yaw), 0, cos(b.yaw)) * 2.2, b.yaw + PI)
	b.d = 2.2
	b._wind(L[0])
	var up := 0.0
	var held := false
	for k in 330:
		await beat()
		held = held or b.has
		up = maxf(up, h().p.y - b.ground(h().p.x, h().p.z))
		if b.st == "close": b.cd = 9.0
	want(held, "he takes him up")
	want(up > 0.8, "off the ground: %.2f m" % up)
	want(not b.has and h().ground and h().p.distance_to(b.p) > 3.0, "and throws him: %.1f m off" % h().p.distance_to(b.p))

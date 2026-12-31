extends RaidBot
## His own fight in the middle of the battle (src/melee.gd, src/fight.gd "the flow", src/ui/sides.gd): how many hold him and who strikes at him; the ring; a parry to the side and the answer to it; whom one cut bites; the signs.
##   GODOT="--fixed-fps 60 --headless" sh tools/run.sh ground=raid place=torgnes hour=13 crew=0 hard=game bot=raid_melee most=200
##   with crew=6 out=C:/folder: the signs over both sides, by day and by night
func play() -> void:
	await secs(0.5)
	if int(main.args.get("crew", "0")) > 0:
		await _signs()
		return
	await _hold_him()
	await _flow()
	await _cuts()

func _yard() -> Vector2:
	var k: int = Wits.net.near(g.x, g.y, 12.0)
	return Wits.net.place(k)

## They all know of him and come; he stands with his guard up.
func _come(n: int) -> void:
	var at := _yard()
	tp(at.x, at.y, at.x, at.y - 5.0)
	# the place's own shieldless and shielded men, and as many more as it takes: with its archers and its captain gone Torgnes has three
	for m: RaidMen in Raid.men.duplicate(): Beasts.gone(m.b)
	Raid._given = true      # they were taken away, not beaten: nobody gives it up for that
	await step(1)
	for i in n:
		var a := i * TAU / n
		for r: float in [9.0, 7.5, 6.0, 11.0]:
			var p := at + Vector2(sin(a), cos(a)) * r
			if not Wits.net.is_free(p.x, p.y): continue
			var m := Raid.man(["farmer", "axeman", "spearman", "sword"][i % 4], p.x, p.y, {"i": i})
			m.part = null
			m.foe = h()
			m.mood = "roused"
			m.known = Raid.clock
			m.spot = at
			m.rouse(0.2)
			break
	Raid.roused = Raid.clock
	await step(2)
	Raid.line = []      # else those with shields go and stand in the gate, which is a wall and not a ring
	Raid.line_state = "broken"
	for m: RaidMen in Raid.men: m.slot = null

func _hold_him() -> void:
	await _come(8)
	var room := Melee.room()
	say("%d men come at him; %d may hold him (%s)" % [Raid.men.size(), room, Melee.hard()])
	var most := 0
	var sum := 0.0
	var ring := 0.0
	var near_ := 0.0
	var wrong := {}
	var into := 0
	var t := 0.0
	var turns := {}
	button(MOUSE_BUTTON_RIGHT, true)
	while t < 40.0:
		Fight.heal_to(Play.max_hp())
		Play.S.st = Play.max_st()
		if Melee.holds.size(): look(Melee.holds[0].b.p.x, Melee.holds[0].b.p.z)
		await step(3)
		t += F * 3
		if t < 5.0: continue
		most = maxi(most, Melee._load())
		sum += Melee.holds.size()
		ring += Melee.ring.size()
		var close := 0
		for m: RaidMen in Raid.men:
			if m.b.td < 3.2: close += 1
			if m.role == "holds": turns[m] = true
			if (m.b.st == "wind" or m.b.st == "strike") and m.role in ["ring", "rear"] and m.b.t > 0.05: wrong[m] = wrong.get(m, 0.0) + F * 3
			for q: RaidMen in Raid.men: if q != m and q.b.p.distance_to(m.b.p) < 0.42: into += 1
		near_ += close
	button(MOUSE_BUTTON_RIGHT, false)
	var n := 35.0 / (F * 3)
	want(most <= maxi(room, 2) and sum / n > 0.6 * minf(room, 2.0), "so many hold him and no more: %.2f on the average, %d at the most" % [sum / n, most])
	want(ring / n > 0.8 and Raid.men.size() > room, "others stand round them: %.1f" % (ring / n))
	want(near_ / n < room + 1.3, "within three metres of him %.1f" % (near_ / n))
	want(wrong.values().all(func(s: float) -> bool: return s < 1.2), "nobody of the ring strikes at him: %s" % str(wrong.values()))
	want(into < n * 0.05, "none stands in another: %.3f" % (into / n))
	say("%d of them had their turn in %.0f seconds" % [turns.size(), 35.0])

## A blow from the side is met, and the next stroke goes there at once.
func _flow() -> void:
	var tried := 0
	var met := 0
	var right := 0
	var sooner := []
	var others := []
	var t := 0.0
	while t < 70.0 and met < 12 and Raid.men.size() > 1:
		Fight.heal_to(Play.max_hp())
		Play.S.st = Play.max_st()
		for m: RaidMen in Raid.men: m.b.hp = maxf(m.b.hp, 45.0)
		await step(1)
		t += F
		var who: Foe = null
		for m: RaidMen in Melee.holds: if m.b.ripe() > 0.99 and not m.b.a.has("heavy") and not m.b.a.has("bash"): who = m.b
		if who == null or not h().one.is_empty(): continue      # at 0.75 it is still 0.05 s too early, and only a block
		tried += 1
		look(who.p.x, who.p.z)      # he turns to him
		var was: float = Fight.stat.parry
		button(MOUSE_BUTTON_RIGHT, true)
		for i in int(0.6 / F):
			await step(1)
			t += F
			if Fight.stat.parry > was: break
		button(MOUSE_BUTTON_RIGHT, false)
		if Fight.stat.parry <= was: continue
		met += 1
		var other: Variant = null      # he looks away, to somebody else or straight past him
		for m: RaidMen in Melee.holds + Melee.ring: if m.b != who: other = m.b
		if other != null: look(other.p.x, other.p.z)
		else: main.view.yaw += 1.4
		var st0: float = Play.S.st
		var a0: int = Fight.stat.get("answer", 0)
		if met == 2: await pic("parried", {"dist": 5.9})
		click()
		for i in int(0.6 / F):
			await step(1)
			if h().one.has("dur") and Fight._cut.get("foe") != null: break
		if Fight.stat.get("answer", 0) > a0 and is_same(Fight._cut.get("foe"), who) or not who.alive:
			right += 1
			if h().one.has("dur"): sooner.append(h().one.dur)
			if Play.S.st < st0 - 1.0: others.append(st0 - Play.S.st)
		await secs(0.75)
	want(met >= 4 and met * 2 >= tried, "blows met with the shield at the right moment: %d of %d tried" % [met, tried])
	want(met > 0 and right >= met - 1, "and each time the answer goes to him who stands open, wherever he looks: %d" % right)
	want(others.is_empty(), "at no breath: %s" % str(others))
	say("the answer lasts %.2f s, another cut %.2f" % [sooner.min() if sooner.size() else 0.0, Fight.STROKE.sword1.dur])

## Three stand before him, close together: what one cut does to each, by what he holds.
func _cuts() -> void:
	for it: String in ["ironSword", "raidAxe", "daneAxe"]:
		if not Play.ITEM.has(it): continue
		var sums := [0.0, 0.0, 0.0]
		var n := 0
		for turn in 6:
			for m: RaidMen in Raid.men.duplicate(): Beasts.gone(m.b)
			var at := _yard()
			tp(at.x, at.y, at.x, at.y - 5.0)
			main.view.yaw = PI
			h().yaw = PI
			await step(3)
			var L := []
			for i in 3:
				var p: Vector2 = at + [Vector2(0.0, -1.35), Vector2(0.95, -1.15), Vector2(-0.95, -1.15)][i]
				var b := Beasts.make("axeman", p.x, p.y, {"once": true, "keep": true})
				b.hp = 400.0
				b.most = 400.0
				b.held = true
				b.yaw = 0.0
				b.d = 1.3
				L.append(b)
			await step(2)
			Play.S.slots[0] = {"it": it, "n": 1}
			Play.S.hand = 0
			Play.wear()
			await step(12)
			click()
			await secs(0.9)
			var hits: Array = L.map(func(b: Foe) -> float: return 400.0 - b.hp)
			hits.sort()
			hits.reverse()
			if hits[0] > 1.0:
				n += 1
				for i in 3: sums[i] += hits[i]
			for b: Foe in L: Beasts.gone(b)
			await secs(0.4)
		if n: say("%s: %.0f to the first, %.0f and %.0f to the next (%d cuts)" % [it, sums[0] / n, sums[1] / n, sums[2] / n, n])
		if n and it == "ironSword": want(sums[1] < sums[0] * 0.5 and sums[2] < sums[0] * 0.25, "a sword does not mow them down")

func _signs() -> void:
	lean = false
	for part: String in ["day", "night"]:
		if part == "night": Play.S.day.t = 23.5
		var at := _yard()
		tp(at.x, at.y, at.x, at.y - 5.0)
		var i := 0
		for f: Fellow in Fellow.crew:
			var a := i * TAU / 6.0
			var p := at + Vector2(sin(a), cos(a)) * 3.2
			f.b.p = Vector3(p.x, Land.height(p.x, p.y), p.y)
			i += 1
		await _come(8)
		Fellow.tell("charge")
		var worst := 0
		var over := 0
		var seen := 0
		var folk := 0
		var most := 0
		var frames := 0
		for s in 16:
			await secs(0.6)
			Fight.heal_to(Play.max_hp())
			if Melee.holds.size(): look(Melee.holds[0].b.p.x, Melee.holds[0].b.p.z)
			await step(2)
			await get_tree().process_frame
			frames += 1
			var S: Array = UiSides.shown
			seen = maxi(seen, S.filter(func(q: Dictionary) -> bool: return q.side == "ours").size())
			most = maxi(most, S.filter(func(q: Dictionary) -> bool: return q.side == "holds").size())
			for q: Dictionary in S:
				if q.b.brain is RaidFolk: folk += 1
				for o: Dictionary in S: if not is_same(o, q) and q.r.grow(-2.0).intersects(o.r.grow(-2.0)): over += 1
			worst = maxi(worst, S.size())
			if s in [2, 5, 9, 13]: await pic("signs_%s_%d" % [part, s], {"dist": 5.9})
		want(seen >= mini(3, Fellow.crew.size() - 2), "%s: his own are marked, %d at once" % [part, seen])
		want(most >= 1 and most <= 3, "and those who hold him, %d at the most" % most)
		want(over == 0, "no two signs lie on each other (%d), %d at the most on the glass" % [over, worst])
		want(folk == 0, "nobody of the peaceful has one")

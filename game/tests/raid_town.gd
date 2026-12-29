extends RaidBot
## What the larger places have that a hamlet has not, each where it is (only=gate,...):  GODOT="--fixed-fps 60" sh tools/run.sh ground=raid place=torgnes hour=0.5 crew=6 bot=raid_town only=gate
## The right line for each (all with GODOT="--headless --fixed-fps 60" when no picture is wanted; the crew does not matter where none is named):
##   ground=raid place=torgnes hour=0.5 crew=6 bot=raid_town only=gate,low      (by day its gate stands open, and his men come in by it)
##   ground=raid place=alderholt hour=0.5 bot=raid_town only=dog
##   ground=raid place=havrestad hour=13 crew=4 bot=raid_town only=horn,fire      (by night half of them have to get out of bed first)
##   ground=raid place=kirkholm hour=13 bot=raid_town only=church,hill
##   ground=raid place=vesterborg hour=13 crew=6 bot=raid_town only=line,tower,jarl,streets,two      (two: at any place with a hall's chest)
##   ground=raid place=vesterborg hour=13 bot=raid_town only=breaks      (without a crew: his fellows live through the first half now, and stood where the second wall was to form)
##   ground=raid place=skarvik hour=0.5 bot=raid_town only=purse
## Each part has the place anew: until 2026-12-29 they came one after the other, and after `line`, which clears the archers away, nobody stood on a tower.
static var _part := 0
func play() -> void:
	seed(int(main.args.get("seed", "7")))
	await secs(0.5)
	while RaidSite._felt < Wits.net.w * Wits.net.h: RaidSite._felt = Wits.net.feel(RaidSite._felt, 200000)      # as it is when he has come up to it: Hemming ran against a stall no net knew of yet, and came late to his own wall
	var L := str(main.args.get("only", "")).split(",")
	say("-- " + L[_part])
	await call(L[_part])
	_part += 1
	if _part >= L.size(): return
	Main.it.ground("raid")
	await secs(60.0)

func men(f := func(_m: RaidMen) -> bool: return true) -> Array: return Raid.fighters().filter(f)
func place_at(x: float, z: float, fx: float, fz: float) -> void: tp(g.x + x, g.y + z, g.x + fx, g.y + fz)
func still(except: Variant = null) -> void: for m: RaidMen in Raid.men.duplicate(): if not is_same(m, except): Beasts.gone(m.b)

func gate() -> void:
	want(Raid.gates.size() > 0 and Raid.gates.all(func(q: Dictionary) -> bool: return q.bar != null), "after dusk every gate is shut: %d" % Raid.gates.size())
	var q: Dictionary = Raid.gates[0]
	var out := WaysIn.by(q, 0.0, 3.0)
	tp(out.x, out.y, q.x, q.z)
	await secs(0.5)
	await pic("gate_shut")
	want(label().begins_with("Open the gate") == false, "from without it does not open: %s" % label())
	want(Wits.net.path(out, g).is_empty(), "and nobody walks through it")

func low() -> void:
	still()
	want(RaidWall.lows.size() > 0, "its fence has fallen down somewhere")
	if RaidWall.lows.is_empty(): return
	var l: Dictionary = RaidWall.lows[0]
	tp(l.a.x + (l.a.x - l.b.x) * 1.2, l.a.y + (l.a.y - l.b.y) * 1.2, l.b.x, l.b.y)
	await secs(0.4)
	await pic("low")
	for k in 3:
		look(l.b.x, l.b.y)
		key(KEY_W, true)
		await secs(0.3)
		key(KEY_SPACE, true)
		await step(2)
		key(KEY_SPACE, false)
		await secs(1.0)
		key(KEY_W, false)
		if Vector2(h().p.x, h().p.z).distance_to(l.b) < 1.4 or not Wits.net.path(Vector2(h().p.x, h().p.z), g).is_empty(): break
	want(not Wits.net.path(Vector2(h().p.x, h().p.z), g).is_empty(), "he gets over it, and is within: %.1f, %.1f" % [h().p.x - g.x, h().p.z - g.y])
	if Fellow.crew.size():      # and his men come over it after him, one by one
		Fellow.tell("with")
		var in_ := func() -> int: return Fellow.crew.filter(func(f: Fellow) -> bool: return not Wits.net.path(f.here(), g).is_empty()).size()
		tp(l.b.x + (l.b.x - l.a.x) * 0.9 + 1.4, l.b.y + (l.b.y - l.a.y) * 0.9, l.a.x, l.a.y)
		for n in 2:
			if await until(func() -> bool: return Fellow.crew.any(func(f: Fellow) -> bool: return f._leap.get("t", 0.0) > 0.42), 40.0): await pic("low_after%d" % n, {"dist": 3.2, "pitch": 0.12, "yaw": 1.35 * n})
			await secs(0.7)
		var t0 := secs_played
		for i in 12:
			if in_.call() == Fellow.crew.size(): break
			await secs(5.0)
			if main.args.has("follow"): say("   %s" % [Fellow.crew.map(func(f: Fellow) -> String: return "%s %.1f, %.1f to %s across %s part %d low %s short %s order %s" % [f.name_, f.here().x - g.x, f.here().y - g.y, str((f.goal - g).snapped(Vector2(0.1, 0.1))) if f.goal != Vector2.INF else "-", f._across, Wits.net.part(Wits.net.beside(f.b.p.x, f.b.p.z)), "%.1f off, %.0f s" % [f.here().distance_to(f._low.a), f._low.left] if f._low else "-", f._short, f.order.k])])
		want(in_.call() == Fellow.crew.size(), "his men come over after him: %d of %d in %.0f s" % [in_.call(), Fellow.crew.size(), secs_played - t0])
		await secs(3.0)
		want(Fellow.crew.all(func(f: Fellow) -> bool: return f._leap.is_empty() and absf(f.b.p.y - Land.height(f.b.p.x, f.b.p.z)) < 0.5), "all with their feet on the ground: %s" % str(Fellow.crew.map(func(f: Fellow) -> String: return "%.2f%s" % [f.b.p.y - Land.height(f.b.p.x, f.b.p.z), "" if f._leap.is_empty() else " leaps"])))
		Fellow.tell("ship")
		for i in 18:
			if Fellow.crew.all(func(f: Fellow) -> bool: return f.b.p.distance_to(RaidLoot.ship.at) < 9.0): break
			await secs(5.0)
			if main.args.has("follow"): say("   %s" % [Fellow.crew.map(func(f: Fellow) -> String: return "%s %.1f, %.1f yaw %.2f of %.2f leap %s st %s low %s short %s" % [f.name_, f.here().x - g.x, f.here().y - g.y, f.b.yaw, atan2(f._low.b.x - f.b.p.x, f._low.b.y - f.b.p.z) if f._low else 0.0, f._leap, f.b.st, "%.1f off, %.0f s" % [f.here().distance_to(f._low.a), f._low.left] if f._low else "-", f._short])])
		want(Fellow.crew.all(func(f: Fellow) -> bool: return f.b.p.distance_to(RaidLoot.ship.at) < 9.0), "and back over it to the ship")
	var q: Dictionary = Raid.gates[0]
	want(await trek(WaysIn.by(q, 0.0, -1.3), 0.7, 60.0), "to the gate from within")
	want(await use("Open the gate"), "E opens it")
	await secs(1.5)
	await pic("gate_open")
	want(not Wits.net.path(WaysIn.by(q, 0.0, 3.0), g).is_empty(), "whoever waits without can come in")
	if Fellow.crew.size():
		Fellow.tell("with")
		await secs(24.0)
		var by := Fellow.crew.filter(func(f: Fellow) -> bool: return f.b.p.distance_to(h().p) < 14.0).size()
		want(by >= Fellow.crew.size() - 1, "and they do: %d of %d" % [by, Fellow.crew.size()])

func dog() -> void:
	var d: RaidDog = null
	for m: RaidMen in Raid.men: if m is RaidDog: d = m
	if not want(d != null, "there is a dog"): return
	still(d)
	Play.give("boarMeat", 1)
	var p := Vector2(d.b.p.x, d.b.p.z)
	var from := Vector2(sin(d.b.yaw), cos(d.b.yaw))
	main.hands.sneak_on = true
	tp(p.x + from.x * 8.0, p.y + from.y * 8.0, p.x, p.y)
	await secs(2.5)
	want(d.mood != "roused", "bent, eight metres off, it does not smell him: %s" % d.mood)
	await pic("dog")
	say("E: " + label())
	want(await use("Throw it some meat"), "meat thrown to it")
	await secs(12.0)
	want(d.bribed, "it has eaten, and is his friend")
	tp(p.x + from.x * 2.0, p.y + from.y * 2.0, p.x, p.y)
	await secs(2.0)
	want(d.mood == "calm" and Raid.roused < 0.0, "and lets him by")
	d.bribed = false
	main.hands.sneak_on = false
	tp(p.x + from.x * 6.0, p.y + from.y * 6.0, p.x, p.y)
	await secs(3.0)
	want(d.mood == "roused" and d.cried > 0.0, "another, upright and six metres off, it barks at")

## The hall's chest takes two.
func two() -> void:
	still()
	var c: Dictionary = RaidLoot.great.filter(func(q: Dictionary) -> bool: return q.k == "chest")[0]
	var sea := Vector2(RaidLoot.ship.at.x, RaidLoot.ship.at.z)      # it stands on free ground some way up from the ship, on any place's shore
	var by: Vector2 = Wits.net.place(Wits.net.near(sea.x + (g - sea).normalized().x * 34.0, sea.y + (g - sea).normalized().y * 34.0, 12.0))
	c.at = Vector3(by.x, 0, by.y)
	c.at.y = Land.height(c.at.x, c.at.z)
	RaidLoot._put(c)
	Fellow.tell("hold")
	tp(c.at.x + 0.9, c.at.z + 0.9, c.at.x, c.at.z)
	await secs(0.5)
	want(await use("Take the chest"), "he lifts the chest")
	var to := Vector2(RaidLoot.ship.at.x, RaidLoot.ship.at.z)
	look(to.x, to.y)
	key(KEY_W, true)
	await secs(3.0)
	want(h().speed > 1.4 and h().speed < 2.2, "alone he drags it at %.1f m a second" % h().speed)
	Fellow.tell("with")
	for i in 90:
		look(to.x, to.y)
		await secs(0.1)
		if i % 10 == 0: say("   " + ", ".join(Fellow.crew.map(func(f: Fellow) -> String: return "%s %.1f m, %s%s%s" % [f.n, f.b.d, f.b.st, " MATE" if Fellow.mate == f else "", " holds" if f._has_end else ""])))
		if Fellow.at_the_other_end() and i > 12: break
	await secs(0.5)
	want(Fellow.at_the_other_end(), "one of his men has the other end")
	want(h().speed > 2.8, "and they go at %.1f" % h().speed)
	key(KEY_W, false)
	await step(4)
	await pic("two", {"yaw": 1.5, "dist": 4.0, "pitch": 0.15})
	key(KEY_W, true)
	for i in 12:
		look(to.x, to.y)
		await secs(0.1)
	await pic("two_goes", {"yaw": 2.2, "dist": 4.5, "pitch": 0.15})
	key(KEY_W, false)
	want(await trek(to, 3.0, 60.0), "down to the ship")
	want(await use("Stow"), "aboard with it")
	await secs(0.6)
	want(not Fellow.at_the_other_end() and Fellow.crew.all(func(f: Fellow) -> bool: return not f._has_end), "and his hands are free")

func horn() -> void:
	var m: RaidMen = men(func(q: RaidMen) -> bool: return q.horn)[0]
	var far := men().filter(func(q: RaidMen) -> bool: return q.b.p.distance_to(m.b.p) > 25.0).size()
	tp(m.b.p.x + sin(m.b.yaw) * 7.0, m.b.p.z + cos(m.b.yaw) * 7.0, m.b.p.x, m.b.p.z)
	m.rouse_him(true)
	await secs(0.9)
	await pic("horn")
	await secs(2.5)
	want(men(func(q: RaidMen) -> bool: return q.mood == "roused").size() == men().size(), "the horn wakes all of them, %d of whom are far off" % far)

## Skarvik by night: a purse lies on the table by the fire, for a first timid raid.
func purse() -> void:
	var c: Array = RaidLoot.chests.filter(func(q: Dictionary) -> bool: return q.get("shape", "") == "purse")
	if not want(c.size() == 1 and c[0].in.silver == 5, "one purse, five in it"): return
	var at: Vector3 = c[0].at
	want(at.y - Land.height(at.x, at.z) > 0.6, "it lies on the table: %.2f over the ground" % (at.y - Land.height(at.x, at.z)))
	var k: int = Wits.net.beside(at.x, at.z, 2.0)
	var p: Vector2 = Wits.net.place(k)
	want(not Wits.net.path(Vector2(RaidLoot.ship.at.x, RaidLoot.ship.at.z), p).is_empty(), "he can come to it")
	tp(p.x, p.y, at.x, at.z)
	lean = false      # the lamps are not among what a raid is made of
	await secs(4.0)
	await pic("purse", {"dist": 2.6, "pitch": 0.3})
	await use("Take the purse")
	await secs(1.0)
	want(int(RaidLoot.got.get("silver", 0)) == 5 and not c[0].node.visible, "he has it")

func fire() -> void:
	still()
	var r: Dictionary = RaidFire.roofs.filter(func(q: Dictionary) -> bool: return RaidLoot.great.any(func(o: Dictionary) -> bool: return is_same(Houses.room_at(o.at.x, o.at.z), q.room)))[0] if RaidFire.roofs.size() else {}
	if not want(not r.is_empty(), "there is thatch over something worth having"): return
	for i in 4: Raid.folk(g.x + 3.0 * i, g.y + 2.0, {"i": i, "temper": "home"})
	var b: Rect2 = r.box
	var at := Houses.out_of(r.room, b.get_center().x, b.end.y + 1.8)
	Play.S.hand = 3
	Play.wear()
	await secs(0.5)
	tp(at.x, at.y, r.at.x, r.at.z)
	Main.it.view.yaw = atan2(r.at.x - at.x, r.at.z - at.y)
	await secs(0.5)
	say("E: %s, lit %s" % [label(), Fight.torch_lit()])
	want(await use("Throw the torch"), "a torch thrown on the thatch")
	await secs(3.0)
	if RaidFire.burning().size() and not r.on:
		say("it was the roof beside it that he hit")
		r = RaidFire.burning()[0]
	await secs(9.0)
	want(r.on, "it burns: %d pieces" % r.pieces.filter(func(k: Dictionary) -> bool: return k.t >= 0.0).size())
	tp(at.x + sin(r.room.get("a", 0.0)) * 9.0 + 3.0, at.y + cos(r.room.get("a", 0.0)) * 9.0, r.at.x, r.at.z)
	await secs(1.0)
	await pic("fire1", {"pitch": 0.12})
	for w: RaidMen in Raid.men.duplicate(): if w.b.p.distance_to(Vector3(r.at.x, w.b.p.y, r.at.z)) > 1.0: say("%s %s %.0f m off" % [w.b.K.n, "at the fire" if w.blaze != null else w.mood, w.b.p.distance_to(r.at)])
	want(Raid.men.any(func(w: RaidMen) -> bool: return w.blaze != null), "somebody runs to put it out")
	for w: RaidMen in Raid.men.duplicate(): Beasts.gone(w.b)
	if not r.on: RaidFire.light(r, r.pieces.filter(func(k: Dictionary) -> bool: return not k.get("soaked", false))[0])
	await secs(26.0)
	await pic("fire2", {"pitch": 0.12})
	await secs(110.0)
	await pic("fire3", {"pitch": 0.12})
	want(r.get("lost", false), "with nobody at it the roof falls in: %d of %d pieces" % [r.pieces.filter(func(k: Dictionary) -> bool: return k.gone).size(), r.pieces.size()])
	want(RaidLoot.great.all(func(o: Dictionary) -> bool: return o.get("ash", false) or not is_same(Houses.room_at(o.at.x, o.at.z), r.room)), "and what stood under it is lost")

func church() -> void:
	var c: Variant = null
	for q: Dictionary in RaidLoot.great: if q.k == "cross": c = q
	if not want(c != null, "a silver cross stands in the church"): return
	for q: Dictionary in RaidLoot.great + [RaidLoot.chests[0]]: want(Houses.room_at(q.at.x, q.at.z) != null, "%s lies under a roof" % q.get("label", q.get("k", "")))      # until 2026-12-29 the altar's silver, the cross and the chest lay in the grass by its wall
	want(not WaysIn.bars.any(func(b: Dictionary) -> bool: return Vector2(b.x - c.at.x, b.z - c.at.z).length() < 16.0), "its door is not locked")
	want(await trek(Vector2(c.at.x, c.at.z), 1.5, 90.0), "one walks in to it")
	await pic("church", {"dist": 4.0})
	if label().begins_with("Take the silver"):      # both stand on the altar
		await use("Take the silver")
		await secs(1.0)
	want(await use("Take the cross"), "and takes it: %s" % label())
	await secs(1.5)
	await pic("cross", {"yaw": 2.8, "dist": 3.4, "pitch": 0.15})
	var pr := Raid.men.filter(func(m: RaidMen) -> bool: return m is RaidFolk and m.b.K.n == "Priest")
	want(pr.size() > 0 and pr.all(func(m: RaidMen) -> bool: return not m.fights()), "the priests do not lift a hand: %d" % pr.size())
	_held = 0
	want(await trek(g + Vector2(-3.0, 8.0), 1.2, 40.0) and _held == 0, "and comes out with it, past those who came in behind him: held %d times" % _held)

func hill() -> void:
	want(not Raid.help.is_empty(), "there is help over the hill")
	for f: Fellow in Fellow.crew.duplicate(): Beasts.gone(f.b)      # it is about whether they find him: his men went to meet them, and six of them left nobody over
	var after: float = Raid.help.after
	var had := men().size()
	men()[0].rouse_him(true)
	await secs(after - 3.0)
	want(men().size() <= had, "it takes them %.0f s to hear and to come" % after)
	await secs(6.0)
	var L := men(func(m: RaidMen) -> bool: return m.b.p.distance_to(h().p) > 15.0)
	want(L.size() >= 4, "then they are there: %d" % L.size())
	for i in 75:
		await secs(1.0)
		Play.S.hp = 100.0
		if h().down or men(func(m: RaidMen) -> bool: return m.b.p.distance_to(h().p) < 12.0).size() > 2: break
	want(men(func(m: RaidMen) -> bool: return m.b.p.distance_to(h().p) < 14.0).size() > 1, "and come to where he is")
	await pic("hill")

func line() -> void:
	for m: RaidMen in men(): m.rouse_him(false)
	Raid.roused = Raid.clock
	var mid: Vector2 = (Raid.line[0].at + Raid.line[-1].at) / 2.0
	var out := Vector2(sin(Raid.line_face), cos(Raid.line_face))
	Play.S.hp = 100.0
	tp(mid.x + out.x * 22.0, mid.y + out.y * 22.0, mid.x, mid.y)
	for m: RaidMen in men(func(q: RaidMen) -> bool: return q.b.K.has("shoots")): Beasts.gone(m.b)
	for i in 40:
		await secs(0.5)
		Play.S.hp = 100.0
		if Raid.line_state == "holds": break
	for i in 60:      # the last ones have the whole town to run through
		await secs(0.5)
		Play.S.hp = 100.0
		if Raid.line.all(func(q: Dictionary) -> bool: return q.by != null and is_instance_valid(q.by.b) and q.by.here().distance_to(q.at) < 1.0): break
		for q: Dictionary in Raid.line:
			if main.args.has("follow") and i % 6 == 0 and q.by != null and q.by.here().distance_to(q.at) > 1.0: say("   on his way: %s %s %s at %.2f, %.2f, %.1f m to go; corner %d of %d at %s, %.1f m a second, stuck %d, foe %s" % [q.by.b.K.n, q.by.mood, q.by.b.st, q.by.here().x - g.x, q.by.here().y - g.y, q.by.here().distance_to(q.at), q.by._i, q.by._way.size(), str(q.by._way[q.by._i] - g) if q.by._i < q.by._way.size() else "", q.by.b.v, q.by.stuck_n, q.by.foe != null])
	await secs(1.0)
	want(Raid.line_state == "holds", "they stand in a line across the way: %s, %d of %d" % [Raid.line_state, Raid.line.filter(func(q: Dictionary) -> bool: return q.by != null).size(), Raid.line.size()])
	tp(mid.x + out.x * 7.0, mid.y + out.y * 7.0, mid.x, mid.y)
	await secs(1.0)
	await pic("line")
	var L := Raid.line.filter(func(q: Dictionary) -> bool: return q.by != null and is_instance_valid(q.by.b)).map(func(q: Dictionary) -> RaidMen: return q.by)
	for m: RaidMen in L: say("   %s %s up %.2f no_up %.2f, %.1f m from his place, foe %s at %.1f, turned %.2f from him" % [m.b.K.n, m.b.st, m.b.up, m.b.no_up, m.here().distance_to(m.slot.at) if m.slot != null else -1.0, m.foe != null, m.b.td, angle_difference(m.b.yaw, atan2(h().p.x - m.b.p.x, h().p.z - m.b.p.z))])
	want(L.all(func(m: RaidMen) -> bool: return m.b.up > 0.0), "their shields are up")
	var had: float = L.map(func(m: RaidMen) -> float: return m.b.hp).reduce(func(a: float, b: float) -> float: return a + b)
	want(L.all(func(m: RaidMen) -> bool: return absf(angle_difference(m.b.yaw, Raid.line_face)) < 0.9), "and all of them look the same way")
	for m: RaidMen in L: m.b.hurt(20.0, h().p, 1.0, {"him": true, "sly": 1.0})
	var has: float = L.map(func(m: RaidMen) -> float: return m.b.hp).reduce(func(a: float, b: float) -> float: return a + b)
	want(has == had, "blows from before it do nothing: %.0f of %.0f" % [has, had])
	tp(mid.x - out.x * 4.0, mid.y - out.y * 4.0, mid.x, mid.y)
	await secs(1.0)
	want(Raid.line_state == "broken", "from behind it is broken")

## The other ways to break it: his shield against theirs, fire behind them, and what arrows do (and do not).
func _stands() -> Array:
	for m: RaidMen in men(func(q: RaidMen) -> bool: return q.b.K.has("shoots") or q.tower): Beasts.gone(m.b)
	for m: RaidMen in men(): m.rouse_him(false)
	Raid.roused = Raid.clock
	Raid.wall_at(RaidSite._w(RaidSite.P.line), RaidSite.P.line[2], int(RaidSite.P.line[3]))
	var mid: Vector2 = (Raid.line[0].at + Raid.line[-1].at) / 2.0
	var out_ := Vector2(sin(Raid.line_face), cos(Raid.line_face))
	tp(mid.x + out_.x * 22.0, mid.y + out_.y * 22.0, mid.x, mid.y)
	var t := 0.0
	while t < 50.0 and not Raid.line.all(func(q: Dictionary) -> bool: return q.by != null and is_instance_valid(q.by.b) and q.by.here().distance_to(q.at) < 1.0):
		await secs(0.5)
		t += 0.5
		Play.S.hp = 100.0
	return [mid, out_]

func breaks() -> void:
	var at: Array = await _stands()
	want(Raid.line_state == "holds", "it stands: %s, %d places" % [Raid.line_state, Raid.line.size()])
	# arrows from before it: the shields take them
	Play.S.hand = 0
	var L := Raid.line.filter(func(q: Dictionary) -> bool: return q.by != null).map(func(q: Dictionary) -> RaidMen: return q.by)
	var stuck_ := 0
	for m: RaidMen in L: if m.b.hurt(18.0, h().p, 0.7, {"sly": true, "him": true}) == "held": stuck_ += 1
	want(stuck_ >= L.size() - 1, "arrows from before it stay in the shields: %d of %d" % [stuck_, L.size()])
	# from the parapet over their heads, or from behind, they do not
	var over := 0
	for m: RaidMen in L:
		var had := m.b.hp
		m.b.hurt(1.0, m.b.p - Vector3(at[1].x, 0, at[1].y) * 6.0, 0.7, {"sly": true, "him": true})
		if m.b.hp < had: over += 1
	want(over == L.size(), "and from behind they go in: %d" % over)
	# his shield against theirs
	var mid: Vector2 = at[0]
	tp(mid.x + at[1].x * 3.0, mid.y + at[1].y * 3.0, mid.x, mid.y)
	var t := 0.0
	var lost_ := 0.0
	var n0 := men().size()
	while Raid.line_state == "holds" and t < 120.0:
		var near: Array = men().filter(func(m: RaidMen) -> bool: return m.slot != null)
		near.sort_custom(func(a: RaidMen, b: RaidMen) -> bool: return a.b.p.distance_to(h().p) < b.b.p.distance_to(h().p))
		if near.is_empty(): break
		var b: Foe = near[0].b
		look(b.p.x, b.p.z)
		if dist(b.p.x, b.p.z) > 1.9:
			key(KEY_W, true)
			await step(3)
			key(KEY_W, false)
			t += 0.05
		elif b.up > 0.0:
			button(MOUSE_BUTTON_RIGHT, true)
			await secs(0.12)
			click()
			await secs(0.45)
			button(MOUSE_BUTTON_RIGHT, false)
			t += 0.57
		else:
			click()
			await secs(0.42)
			t += 0.42
		lost_ += 100.0 - Play.S.hp
		Play.S.hp = 100.0
		if int(t) == 6 and main.args.has("out"): await pic("bash")
	want(Raid.line_state == "broken", "shield against shield it breaks: %s after %.0f s, %d of theirs down, %.0f of his health gone" % [Raid.line_state, t, n0 - men().size(), lost_])
	# and fire behind it
	Raid._given = true      # their captain goes with the rest: these six are not to give it up for that
	for m: RaidMen in Raid.men.duplicate(): Beasts.gone(m.b)
	for i in 6: Raid.man("axeman" if i % 2 else "spearman", at[0].x - at[1].x * 8.0 + i, at[0].y - at[1].y * 8.0, {"i": i})
	at = await _stands()
	var R := RaidFire.roofs.filter(func(q: Dictionary) -> bool: return Vector2(q.at.x, q.at.z).distance_to(at[0]) < 60.0)
	R.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Vector2(a.at.x, a.at.z).distance_to(at[0]) < Vector2(b.at.x, b.at.z).distance_to(at[0]))
	if want(R.size() > 0, "there is thatch behind the gate"):
		var had := Raid.line.filter(func(q: Dictionary) -> bool: return q.by != null).size()
		RaidFire.light(R[0], R[0].pieces[0])
		var least := had
		for i in 60:
			await secs(0.5)
			Play.S.hp = 100.0
			if i % 8 == 0: say("   %s, burns %s %.2f; %s" % [Raid.line_state, R[0].on, R[0].get("heat", 0.0), men().map(func(m: RaidMen) -> String: return "%s%s%s %.0f" % [m.mood, " fire" if m.blaze != null else "", " slot" if m.slot != null else "", m.b.p.distance_to(h().p)])])
			least = mini(least, men().filter(func(m: RaidMen) -> bool: return m.blaze == null).size())
			if Raid.line_state == "broken": break
		want(least <= had - 2 and least * 2 >= had, "fire %.0f m behind it draws them away, and never more than half of them: %s, %d of %d left" % [Vector2(R[0].at.x, R[0].at.z).distance_to(at[0]), Raid.line_state, least, had])

func tower() -> void:
	var m: RaidMen = null
	for q: RaidMen in men(): if q.tower and q.b.K.has("shoots"): m = q      # there are spearmen up on the walk too
	if not want(m != null, "somebody with a bow stands on a tower"): return
	Raid._given = true      # the others are taken away, not beaten: alone of twenty-six he would give it up (Raid._watch_heart)
	still(m)
	var p: Vector3 = m.b.p
	tp(p.x + sin(m.b.yaw) * 13.0, p.z + cos(m.b.yaw) * 13.0, p.x, p.z)
	m.rouse_him(true)
	Play.S.hp = 100.0
	for i in 9:
		await secs(1.0)
		say("   %s %s, %s, %.1f from him, arrows in the air or about %d, the way %s" % [m.b.K.n, m.mood, m.b.st, m.b.td, Fight._arrows.size(), "free" if m._open_to(Vector2(h().p.x, h().p.z), 1.0) else "shut"])
	want(Play.S.hp < 100.0, "he shoots from up there: %.0f left" % Play.S.hp)
	want(m.b.p.distance_to(p) < 0.6, "and stays on it, %.1f m up" % (p.y - Land.height(p.x, p.z)))
	await pic("tower", {"pitch": -0.1})

func jarl() -> void:
	want(RaidLoot.chests.any(func(c: Dictionary) -> bool: return c["in"].has("jarlCoat") and c["in"].has("jarlCloak")), "his coat and his cloak lie in his chest")
	var m: Variant = null
	for q: RaidMen in men(): if q.b.K.has("boss"): m = q
	if not want(m != null, "he is there himself: %s" % str(m.b.K.n if m else "")): return
	tp(m.b.p.x + sin(m.b.yaw) * 2.6, m.b.p.z + cos(m.b.yaw) * 2.6, m.b.p.x, m.b.p.z)
	await step(2)
	await pic("jarl", {"dist": 3.2, "pitch": 0.1})
	var p: Vector3 = m.b.p
	still(m)
	m.b.hurt(999.0, p, 1.0, {})
	await secs(2.5)
	tp(p.x + 1.0, p.z + 1.0, p.x, p.z)
	await secs(0.5)
	want(await use("Take his sword"), "E: " + label())
	await secs(0.8)
	want(Play.S.held.has("jarlSword") and Play.S.held.has("jarlHelm"), "they are his now")
	await pic("jarl_taken")

## Somebody walks from the shore to his hall by day, and nobody stops him who has nothing in his hand but asks nothing either; here only what it looks like on the way.
func streets() -> void:
	var from := Vector2(RaidLoot.ship.at.x, RaidLoot.ship.at.z)
	var c: Dictionary = RaidLoot.chests[0]
	var way: PackedVector2Array = Wits.net.path(from, Vector2(c.at.x, c.at.z))
	want(way.size() > 0, "there is a way to his chest: %d corners" % way.size())
	still()
	tp(from.x, from.y, g.x, g.y)
	want(await trek(Vector2(c.at.x, c.at.z), 1.5, 150.0, true), "and it can be run")
	await pic("chest")

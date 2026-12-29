extends Bot
## The boat and the ship (Terry, QA): the game left in the middle of the launch, at the end's page and after it; what floats by him with a full bag; aboard when things happen.
##   sh tools/run.sh bot=qa_sea only=quit,end,... out=C:/folder      every part sets up what it needs by itself

const PARTS := ["quit", "end", "drift", "struck", "fallen", "old", "aground"]

static var _leg := ""
static var _was := {}

func play() -> void:
	var parts: PackedStringArray = main.args.get("only", ",".join(PARTS)).split(",")
	if _leg:
		Play.trial = false
		var l := _leg
		_leg = ""
		await call("_%s_after" % l)
	for p in parts:
		if _was.has("done_" + p): continue
		_was["done_" + p] = 1
		say("== " + p)
		await _afresh()
		await call("_" + p)
		if _leg: return

func _afresh() -> void:
	UI.shut()
	Play.hush()
	if Fight.carrying(): Fight.set_down()
	Fight.calm(true)
	Hull._way = null
	Build.clear()
	Play.chapter_one()
	Play.settle()
	Lying.start()
	h().fixed = null
	h().down = false
	h().one = {}
	Play.S.day.t = 11.0
	await secs(0.5)

func _load_now(leg: String, slot := 73) -> void:
	_leg = leg
	Play.trial = true
	Main.pending = {"slot": slot}
	get_tree().reload_current_scene()

## A slip on the shore by his boat, with the first two stages done and all the third takes in his bag.
func _slip_ready() -> bool:
	Play.S.held.l_ship = 1
	Play.S.held.l_sail = 1
	for i in 60:
		for r in range(0, 60, 4):
			var x: float = Boat.b.x + sin(i * TAU / 60.0) * r
			var z: float = Boat.b.z + cos(i * TAU / 60.0) * r
			var g := {"k": "slip", "x": x, "y": 0.0, "z": z, "a": 0.0}
			if Ship.refuse(g) != "" and Ship.refuse(g) != "That is their beach": continue
			if Land.coast(x, z) < 3.6 or Ship._water(x, z, Ship._down(x, z)) == null: continue
			Ship.settle(g)
			var y = Build.place("slip", x, g.y, z, g.a)
			if y == null: continue
			Shipyard.choose(y, "karve").laid = 6
			Shipyard.it.show_all()
			return true
	say("!! nowhere for a slip")
	return false

func _quit() -> void:
	if not _slip_ready(): return
	Play.trial = true
	Play.slot = 73
	Shipyard.done(Fleet.list()[0])              # the last stroke: she starts down the rollers, and there the game is shut
	say("as saved: %s, fading %s" % [Play.S.c1.ship, UI.fading])
	Play.trial = false
	_load_now("quit")

func _quit_after() -> void:
	await secs(2.0)
	want(Ship.stage() == 3 and Ship.b != null, "shut while she slid into the water, she floats when he comes back: stage %d, afloat %s" % [Ship.stage(), Ship.b != null])
	if Ship.b: want(Land.height(Ship.b.x, Ship.b.z) < -0.9 and Land.coast(Ship.b.x, Ship.b.z) > -60.0, "in the water by the slip: %.0f, %.0f" % [Ship.b.x, Ship.b.z])

func _afloat() -> void:
	var b := Boat.b
	Ch1.c().ship = {"n": 3, "x": b.x + 9.0 * sin(b.yaw), "z": b.z + 9.0 * cos(b.yaw), "yaw": b.yaw}
	Ship.it._afloat()

func _end() -> void:
	_afloat()
	await secs(0.5)
	h().p = Vector3(Ship.b.x + 1.0, Ship.b.y + 0.3, Ship.b.z)
	Ship.board()
	await secs(3.5)
	var best := Vector2.ZERO
	for i in 72:
		for r in range(300, 1200, 10):
			var q := Vector2(378, 107) + Vector2(sin(i * TAU / 72.0), cos(i * TAU / 72.0)) * r
			if best == Vector2.ZERO and Land.coast(q.x, q.y) < -Ship.OUT + 14.0 and Land.coast(q.x, q.y) > -Ship.OUT + 2.0: best = q
	Ship.b.x = best.x
	Ship.b.z = best.y
	Ship.b.yaw = atan2(-Frost.landward(best.x, best.y).x, -Frost.landward(best.x, best.y).y)
	main.view.yaw = Ship.b.yaw
	say("coast %.0f" % Land.coast(Ship.b.x, Ship.b.z))
	Play.trial = true
	Play.slot = 71
	tap(KEY_W)
	tap(KEY_W)
	await until(func(): return UI.is_open() == "end", 40.0)
	if not want(UI.is_open() == "end", "the end's page opens at %.0f m" % Land.coast(Ship.b.x, Ship.b.z)):
		Play.trial = false
		return
	Play.trial = false
	_load_now("end", 71)              # shut at the page

func _end_after() -> void:
	await secs(1.0)
	want(Play.S.c1.get("sailed") == 1, "the way out is behind him")
	var d := dist(Ship.b.x, Ship.b.z) if Ship.b else 1e9
	want(d < 80.0, "he stands where he went aboard, and she lies by him: %.0f m off, he at %.0f, %.0f" % [d, h().p.x, h().p.z])

# ---- something adrift, and no room for it ----

func _drift() -> void:
	await tp(Boat.b.x + 1.2, Boat.b.z)
	Boat.board()
	await secs(1.2)
	for i in Play.SLOTS: Play.S.slots[i] = {"it": "antler", "n": Play.ITEM.antler.max}
	Play.S.slots[5] = null
	Boat.b.v = 2.0
	Deep.call_drift(2, 3.0)
	key(KEY_W)
	await secs(6.0)
	key(KEY_W, false)
	var salt := Play.count("salt")
	var fish := Play.count("smokedFish")
	say("one place free, a barrel of salt and smoked fish: salt %d, fish %d, lying %s, still adrift %d" % [salt, fish, Play.S.lying, Deep._drift.size()])
	want(Deep._drift.size() == 1 and Play.S.lying.is_empty() or fish > 0 or Play.S.lying.size() and Land.coast(Play.S.lying[0].x, Play.S.lying[0].z) > -9.0, "what there was no room for is still there to be had")

# ---- a wolf ashore and he aboard; he falls and is aboard no more ----

func _struck() -> void:
	await tp(Boat.b.x + 1.2, Boat.b.z)
	Boat.board()
	await secs(0.1)
	Fight.struck(3.0, Beasts.make("wolf", h().p.x + 1.0, h().p.z + 1.0, {"once": true}), {})
	await secs(2.0)
	want(Play.S.aboard == 1 and h().fixed != null, "struck as he swings himself over: aboard %s, fixed %s" % [Play.S.aboard, h().fixed != null])
	for w in Beasts.list.duplicate(): if w.k == "wolf" and w.once: Beasts.gone(w)

func _fallen() -> void:
	await tp(Boat.b.x + 1.2, Boat.b.z)
	Boat.board()
	await secs(2.0)
	Play.S.hp = 0.0
	Play.die()
	await secs(6.0)
	want(not Play.S.aboard and not h().down and Land.coast(h().p.x, h().p.z) > 0.0, "fallen aboard he wakes on land: aboard %s, down %s, at %.0f, %.0f" % [Play.S.aboard, h().down, h().p.x, h().p.z])
	key(KEY_W)
	var a := Vector2(h().p.x, h().p.z)
	await secs(3.5)
	key(KEY_W, false)
	want(a.distance_to(Vector2(h().p.x, h().p.z)) > 0.8, "and walks: %.1f m" % a.distance_to(Vector2(h().p.x, h().p.z)))
	await tp(Boat.b.x + 1.4, Boat.b.z, Boat.b.x, Boat.b.z)
	want(label() == "Take the oars", "the boat is there to be taken: " + label())

# ---- the Old Man killed, and skinned long after ----

func _old() -> void:
	var o = Ch1.old_man()
	if o == null:
		say("!! no Old Man")
		return
	await tp(o.p.x + 3.0, o.p.z)
	o.hurt(9999.0, h().p, 0.2)
	await secs(4.0)
	want(not o.alive, "he is dead")
	for i in 100:
		if is_instance_valid(o) and not o.off: o.tick(5.0)
	await secs(1.0)
	want(is_instance_valid(o) and Ch1.old_man() != null and is_instance_valid(Ch1.old_man()), "eight minutes later he lies there still")
	if is_instance_valid(o):
		await tp(o.p.x + 1.2, o.p.z, o.p.x, o.p.z)
		want(label() == "Skin the Old Man", "and can be skinned: " + label())
	_was.old = Vector2(o.p.x, o.p.z)
	await secs(1.0)
	Play.trial = true
	Play.slot = 73
	Play.save()
	_load_now("old")

func _old_after() -> void:
	await secs(1.0)
	var o = Ch1.old_man()
	want(o != null and not o.alive and _was.old.distance_to(Vector2(o.p.x, o.p.z)) < 2.0, "the game left before he is skinned, he lies there still: %s" % [o.p if o else null])
	await tp(o.p.x + 1.2, o.p.z, o.p.x, o.p.z)
	await secs(1.0)
	want(label() == "Skin the Old Man", "to be skinned: " + label())
	var high: float = o.fig.bone("head").origin.y - o.p.y if o.fig else 9.0
	want(high < 0.75, "and lies down: his head %.2f m over the ground" % high)
	await pic("old_man_after_load", {"dist": 6.0, "pitch": 0.25})
	await use("Skin the Old Man")
	await secs(6.0)
	want(Play.count("bearPelt") > 0, "his hide")

# ---- the karve run on the sand in a good wind: she must come off again ----

func _aground() -> void:
	var stuck := 0
	var tried := 0
	for i in 12:
		await _afresh()
		await tp(361, 42)
		Play.S.c1.ship = {"n": 3}
		Ship.start()
		await secs(0.5)
		# out from a beach somewhere round the big island, heading straight for it under full sail
		var l := Ch1._land(1)
		var a := i * TAU / 12.0
		var at := Vector2.ZERO
		for r in range(400, 60, -2):
			var q := Vector2(l.cx + sin(a) * r, l.cz + cos(a) * r)
			if at == Vector2.ZERO and Land.coast(q.x, q.y) > -14.0: at = q
		if at == Vector2.ZERO: continue
		var home := Frost.landward(at.x, at.y)
		var b: Hull = Ship.b
		b.x = at.x - home.x * 14.0
		b.z = at.y - home.y * 14.0
		b.yaw = atan2(home.x, home.y)
		b.y = NAN
		await tp(b.x + 1.5, b.z)
		Ship.board()
		await until(func(): return h().fixed != null and not Hull.leaping(), 8.0)
		b.sail = 2
		b.v = 7.0
		await until(func(): return b.v < 0.3, 14.0)
		await secs(2.0)
		var p := Vector2(b.x, b.z)
		var was_on := b.on
		tried += 1
		var t0 := Play.now
		key(KEY_S, true)
		var off := func(): return b.on <= 0.004 and p.distance_to(Vector2(b.x, b.z)) > 5.0
		await until(off, 14.0)
		for k in [KEY_A, KEY_D]:      # straight back leads her into the other side of a cove: he turns her, as anyone would
			if off.call(): break
			say("   beach %d: she comes off only by turning, at %.0f, %.0f" % [i, b.x, b.z])
			key(k, true)
			await until(off, 13.0)
			key(k, false)
		key(KEY_S, false)
		var took := Play.now - t0
		var back := p.distance_to(Vector2(b.x, b.z))
		var free := b.on <= 0.004 and back > 3.0
		if not free: stuck += 1
		say("   beach %d: on the sand %.3f at coast %.1f, sail %d; %.0f s of S: %.1f m, coast %.1f, on %.3f, %s" % [i, was_on, Land.coast(p.x, p.y), b.sail, took, back, Land.coast(b.x, b.z), b.on, label()])
		await idle()
		Ship.leave()
		await secs(3.0)
	want(stuck == 0, "of %d times aground she came off again all but %d" % [tried, stuck])

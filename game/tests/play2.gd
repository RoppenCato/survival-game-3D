extends "res://tests/play1.gd"
## Chapter 2 played by its own keys, in parts. Each part begins at chapter 2's start and brings along what the earlier ones gave (Play.did), but sails, walks, talks, buys and fights for itself.
##   GODOT="--fixed-fps 60" sh tools/play.sh play2 over|town|market|inn C:/folder

static var leg := 0
var part := ""

func play() -> void:
	leg += 1
	part = main.args.get("only", "over")
	if leg == 1:
		main.new_game(2, "Leif", 2)
		await secs(60.0)
		say("!! the game did not begin")
		return
	await step(5)
	Ship.onward = true
	Play.trial = true
	await call("_" + part)

func _open() -> Array: return Play.S.quests.keys().filter(func(id: String) -> bool: return Play.S.quests[id].s == "open")

func quest(id: String) -> String: return Quests._state("quest." + id)

## The way over to another water at the helm, from open sea on; the reload brings the next leg.
func _sail_to(way: Vector2) -> void:
	var mid := Vector2(Waters.it.heart[0], Waters.it.heart[1])
	var r := Vector2(Waters.it.reach[0], Waters.it.reach[1]).length() + 200.0
	while Land.coast(mid.x + way.x * r, mid.y + way.y * r) < -(Ship.OUT - 40.0): r -= 4.0
	var at := mid + way * r
	Ship.put(at.x, at.y, atan2(way.x, way.y))
	Ship.helm(1)
	await secs(1.0)
	main.hands.k.w = 1.0
	await secs(60.0)
	say("!! she never came over: %s" % [Ship.at().x if Ship.at() else null])

## Set down in another water as if he had sailed: his ship by the shore nearest a place.
func _there(water: String) -> bool:
	if Waters.now == water:
		var b = Ship.at()
		if water == "south":      # by the jetty's side, as near as it takes to step over: a faering's people do not reach as far as a karve's
			for x: float in [-5.0, -4.2, -3.6, -3.0]:
				Ship.put(x, 409.0, PI)
				await secs(1.0)
				if Ship.ashore() != null: break
			say("she lies at %.1f, %.1f, a %s" % [b.x, b.z, b.rec.kind])
		else:
			var p: Dictionary = Village.places[0]
			var q := Play._landing(Vector2(p.focus[0], p.focus[1]), 20, 80, -1.3)
			Ship.put(q.bx, q.bz, q.a)
		for i in 10:
			if not Play.S.aboard: break
			if b: Ship.leave()
			await secs(1.0)
		return want(not Play.S.aboard, "he is ashore")
	await _sail_to(Vector2(0, 1) if water == "south" else Vector2(0, -1))
	return false

## Out at the west of home, clear of every shore: steered west the wind brings her round, steered north she comes to the north from there.
func _aside() -> void:
	if leg == 2:
		var x := -300.0
		while Land.coast(x, 60.0) > -(Ship.OUT - 30.0): x -= 4.0
		Ship.put(x, 60.0, -PI / 2.0)
		Ship.helm(1)
		await secs(1.0)
		want(Crossing.next(x, 60.0, -PI / 2.0) == "" and Crossing.next(x, 60.0, PI) == "north" and Crossing.next(x, 60.0, 0.0) == "south", "her course says where to at %.0f, 60" % x)
		main.hands.k.w = 1.0
		await secs(45.0)
		want(Waters.now == "home", "steered west she stays at home, %.0f m off, course %.1f" % [-Land.coast(Ship.at().x, Ship.at().z), Ship.at().yaw])
		main.hands.k.w = 0.0
		Ship.put(x - 100.0, 60.0, PI)
		Ship.helm(1)
		await secs(1.0)
		main.hands.k.w = 1.0
		await secs(30.0)
		say("!! she never came over: %s" % [Ship.at().x if Ship.at() else null])
		return
	want(Waters.now == "north" and Play.S.aboard == 3, "and north she comes out of the mist in %s, %.0f m off its shore" % [Waters.now, -Land.coast(Ship.at().x, Ship.at().z)])

func _over() -> void:
	if leg == 2:
		want(quest("south") == "open", "the crossing is his quest: %s" % quest("south"))
		await pic("home", {"dist": 6.0, "pitch": 0.15})
		for id in ["sven", "gro", "dunstan"]: Hird._kept()[id] = {"n": Hird.all().size() + 1, "day": 25}      # three of his go with him
		await _sail_to(Vector2(0, 1))
		return
	want(Waters.now == "south" and Play.S.aboard == 3, "he comes out of the mist in %s" % Waters.now)
	await secs(4.0)
	await pic("out_of_mist", {"dist": 12.0, "pitch": 0.12})
	want(Hird.all().size() == 3 and Hird.figs.size() == 3, "his three are aboard on this side too: %d, %d seen" % [Hird.all().size(), Hird.figs.size()])
	# up to the quay under his own sail
	main.hands.k.w = 1.0
	var t := 0.0
	var b = Ship.at()
	var goal := Vector2(0, 402)
	while t < 170.0 and Vector2(b.x, b.z).distance_to(goal) > 16.0:
		var a := atan2(goal.x - b.x, goal.y - b.z)
		var d := wrapf(a - b.yaw, -PI, PI)
		key(KEY_A, d > 0.08)
		key(KEY_D, d < -0.08)
		if Vector2(b.x, b.z).distance_to(goal) < 45.0: main.hands.k.w = 0.0
		await step(3)
		t += F * 3
		if is_equal_approx(fmod(t, 25.0), 0.0) or roundi(t / F) % 1500 < 3: await pic("sail%d" % roundi(t), {"dist": 13.0, "pitch": 0.12})
	key(KEY_A, false)
	key(KEY_D, false)
	main.hands.k.w = 0.0
	want(Vector2(b.x, b.z).distance_to(goal) < 30.0, "up to the quay in %.0f s: she lies at %.0f, %.0f" % [t, b.x, b.z])
	await secs(4.0)
	await pic("quay", {"dist": 14.0, "pitch": 0.2})
	for i in 6:
		tap(KEY_E)
		await secs(2.5)
		if not Play.S.aboard: break
	want(not Play.S.aboard and h().ground, "ashore at %.0f, %.0f, %.1f up; swimming: %s" % [h().p.x, h().p.z, h().p.y, h().swim])
	await pic("ashore", {"dist": 6.0, "pitch": 0.12})
	await _town()

## From the quay in by the gate, up to the market, the church and the castle, with the folk whose words open the chapter.
func _town() -> void:
	if not await _there("south"): return
	if part == "town": await tp(4.0, 382.0, 0.0, 356.0)
	want(await go(0.0, 384.0, 2.0, 25.0), "along the jetty and up onto the quay: %.1f, %.1f, %.1f up" % [h().p.x, h().p.z, h().p.y])
	want(await go(0.0, 372.0, 2.0, 30.0), "over the quay to the gate")
	await pic("gate", {"dist": 6.0, "pitch": -0.05})
	want(await go(0.0, 344.0, 2.0, 20.0), "in under the gate")
	want(Play.S.did.has("seen:steinborg") and quest("south") == "done", "Steinborg seen: the first quest is %s, the next %s" % [quest("south"), quest("jarl")])
	await secs(2.0)
	await pic("inside", {"dist": 6.0, "pitch": 0.0})
	await _speak("Ubbe")
	await _speak("Onund")
	await pic("jarl", {"dist": 6.5, "pitch": 0.15})
	want(quest("jarl") == "done" and quest("raid") == "open", "the jarl has given his terms: %s, and the raid is %s" % [quest("jarl"), quest("raid")])

func _market() -> void:
	if not await _there("south"): return
	Play.did("seen:steinborg")
	Play.did("talk:onund:terms")
	Play.give("silver", 80, true)
	for who in ["Skjalm", "Bodil", "Eadric", "Estrid", "Palne"]:
		await _speak(who)
		for i in 5:
			if UI.is_open() == "market": break
			await use("Talk|Trade|Buy")
			for k in 6: if Play.talk: Play.speak()
			await secs(0.4)
		if want(UI.is_open() == "market", "%s lays out the wares" % who):
			await pic("wares_" + who)
			var had: int = Play.count("silver")
			var it: String = Trade.wares(Trade.last)[0]
			var why: String = Trade.buy(Trade.last, it)
			want(why == "" and Play.count("silver") < had and Play.count(it) > 0, "%s for %d silver %s" % [it, had - Play.count("silver"), why])
		UI.shut()
		await secs(0.3)

## Fellows: each where he sits, and what he asks for.
func _inn() -> void:
	if not await _there("south"): return
	_north_open()
	Raid.raided("skarvik")
	for who in ["Sven", "Dunstan", "Gro"]:
		var q = Folk.by_name(who)
		if not want(q != null, "%s is to be found somewhere" % who): continue
		await _speak(who)
	want(Hird.all().size() >= 1, "%d go with him" % Hird.all().size())
	await pic("fellows", {"dist": 6.0, "pitch": 0.15})

## The smaller errands that begin in the south: the bell, the third ship, the longer keel; and what Alfric's two wrecks hold.
func _errands() -> void:
	if not await _there("south"): return
	_north_open()      # all three ask only once the jarl's raid is told of, Osric once three go with him as well (quests.json, needs)
	for id in ["sven", "gro", "dunstan"]: Hird._kept()[id] = {"n": Hird.all().size() + 1, "day": 25}
	await secs(1.0)
	want(quest("raid") == "done" and quest("men") == "done", "what they wait for is behind him: the raid %s, the men %s; taken on %s" % [quest("raid"), quest("men"), _open()])
	await _speak("Osric")
	await _speak("Osric")
	want(Play.count("bell") == 1 and quest("bell") == "open", "Osric's bell is in the bag: %s" % quest("bell"))
	await _speak("Alfric")
	want(quest("alfric") == "open", "the third ship: %s" % quest("alfric"))
	want(not QuestTree.may("quest.yard"), "with three taken on Rane keeps his to himself: %s" % [_open()])
	Play.did("seen:vrakey")
	await _speak("Alfric")
	want(quest("alfric") == "done", "Alfric is told: %s" % quest("alfric"))
	await _speak("Rane")
	want(quest("yard") == "open", "a longer keel: %s" % quest("yard"))
	for key in ["alfric2", "alfric3"]:
		var m: Array = Waters.it.marks[key]
		var had: int = Play.count("silver")
		await tp(m[0] + 9.0, m[1] + 9.0, m[0], m[1])
		await secs(2.0)
		await pic(key, {"dist": 9.0, "pitch": 0.15})
		want(Play.S.did.has("laid:" + key), "%s's cargo lies there, %.1f m up, swimming %s" % [key, h().p.y, h().swim])
		for i in 14:
			if Play.count("silver") > had: break
			await go(m[0] + sin(i * 0.9) * 1.5, m[1] + cos(i * 0.9) * 1.5, 0.8, 5.0)
			tap(KEY_E)
			await secs(0.4)
		want(Play.count("silver") > had, "%s: %d silver taken up (%s)" % [key, Play.count("silver") - had, label()])

## The north: Skuggaby and its pact, the way up the Stair, the Warm Hall, the lodger, the hill that walks.
func _north() -> void:
	if not await _there("north"): return
	_north_open()
	Play.give("bell", 1, true)
	Play.give("apple", 2, true)
	await pic("landfall", {"dist": 12.0, "pitch": 0.1})
	await _speak("Grima")
	want(quest("north") == "done", "the pact: %s" % quest("north"))
	await _speak("Grima")
	want(quest("bell") in ["done", ""] and Play.count("bell") == 0, "the bell hangs with them: %s" % quest("bell"))
	await _below(true)
	await _speak("Mosa")
	await _speak("Mosa")
	want(Play.count("copperOre") > 0 and quest("apple") == "done", "an apple for copper: %d" % Play.count("copperOre"))
	await _speak("Mosa")
	want(quest("lodger") == "open", "the lodger: %s" % quest("lodger"))
	var m: Array = Waters.it.marks.warmhall
	await tp(m[0], m[1] + 1.5, m[0], m[1])
	await secs(1.5)
	await pic("warmhall", {"dist": 7.0, "pitch": 0.1})
	want(label().begins_with("Sit"), "a seat by the trolls' fire: %s" % label())
	Play.did("killed:brute")
	await _speak("Mosa")
	want(quest("lodger") == "done", "paid: %s" % quest("lodger"))
	await _below(false)
	await _speak("Grima")
	want(quest("hill") == "open", "one hill too many: %s" % quest("hill"))
	want(QuestTree.open_count() < QuestTree.MOST or not QuestTree.may("quest.noon"), "with three taken on nobody asks him a fourth: %s" % [_open()])
	Play.did("killed:thurs")
	await secs(1.0)
	want(quest("hill") == "done", "the hill lies still for good: %s" % quest("hill"))
	await _speak("Skuli")
	want(quest("noon") == "open", "Skuli's shadow: %s" % quest("noon"))
	await _speak("Oddny")
	for i in 5:
		if UI.is_open() == "market": break
		await secs(0.4)
	want(UI.is_open() == "market" and "copperOre" in Trade.wares(Trade.last), "Oddny deals in the trolls' copper now")
	await pic("oddny")
	UI.shut()

## What he has done in the south and at home before the north is asked of him.
func _north_open() -> void:
	for p in ["seen:steinborg", "talk:onund:terms", "raided:skarvik", "raided:any", "talk:onund:after"]: Play.did(p)

## Into the hall under the mountain, or out of it again.
func _below(on: bool) -> void:
	if on: Cave.enter()
	else: Cave.leave()
	want(await until(func(): return Cave.inside() == on and UI.fading == null, 20.0), "under the mountain" if on else "out in the snow")
	await secs(1.0)

## The hill on Rimfonn by night, seen, and by day.
func _hill() -> void:
	if not await _there("north"): return
	_north_open()
	for p in ["talk:grima:pact", "talk:mosa:need", "gave:apple:mosa", "talk:mosa:lodger", "killed:brute", "talk:mosa:paid"]: Play.did(p)
	var m: Array = Waters.it.marks.thurs
	await _hour(22.5)
	await tp(m[0] + 60.0, m[1] + 30.0, m[0], m[1])
	await secs(6.0)
	await pic("hill_night", {"dist": 8.0, "pitch": -0.05})
	want(Beasts.list.any(func(b): return b.k == "thurs"), "the hill is there")
	var hill: Variant = null
	for b in Beasts.list: if b.k == "thurs": hill = b
	for i in 50:      # he looks after it, where it goes
		if Play.S.did.has("seen:thurs"): break
		look(hill.p.x, hill.p.z)
		main.view.pitch = 0.0
		await secs(1.0)
	for i in 4:
		var far := Vector2(hill.p.x - h().p.x, hill.p.z - h().p.z)
		await tp(hill.p.x - far.normalized().x * 38.0, hill.p.z - far.normalized().y * 38.0, hill.p.x, hill.p.z)
		await secs(1.2)
		await pic("hill_walks%d" % i, {"dist": 6.0, "pitch": -0.12, "yaw": 0.35 if i % 2 else -0.35})
	want(Play.S.did.has("seen:thurs") and quest("hill") == "open", "seen walking: %s" % quest("hill"))
	await _hour(11.0)
	await secs(3.0)
	await pic("hill_day", {"dist": 8.0, "pitch": -0.05})

## The cairn on Vardey and its world rune.
func _cairn() -> void:
	if not await _there("north"): return
	_north_open()
	Play.did("talk:grima:pact")
	Play.did("heard:cairn")
	var m: Array = Waters.it.marks["vardey.cairn"]
	await tp(m[0] + 1.6, m[1] + 1.0, m[0], m[1])
	await secs(1.5)
	await pic("cairn", {"dist": 7.0, "pitch": 0.1})
	for q in ["Lift the top stone", "Give it your blood", "Lay the stone back"]:
		want(await until(func(): return label() == q, 20.0), "%s: %s" % [q, label()])
		tap(KEY_E)
		await secs(3.0)
		await pic("cairn_" + q.get_slice(" ", 0), {"dist": 5.0, "pitch": 0.12})
	want(Play.S.did.has("rune:world"), "the world rune is his")
	await secs(4.0)
	await pic("cairn_after", {"dist": 7.0, "pitch": 0.1})
	want(quest("cairn") == "done", "the cairn: %s" % quest("cairn"))

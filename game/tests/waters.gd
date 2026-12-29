extends Bot
## Over to another water and back, and what is kept of each.   sh tools/play.sh waters all C:/folder [to=trial]
## Home water: a chest set down, a tree felled, away by the ship; the other: come out of the mist at the helm, a chest and a bed there, saved and opened again, fallen and woken by that bed;
## home again: all as he left it; and over once more by the direct way. Saves go to user://trial_saves, never the player's own.

static var leg := 0
static var was := {}
static var there := ""
static var card := false          ## the end of chapter 1 has been told

func play() -> void:
	leg += 1
	match leg:
		1: await _begin()
		2: await _home()
		3: await _over()
		4: await _opened()
		5: await _back()
		_: await _again()

func _begin() -> void:
	Play.trial = true
	there = main.args.get("to", "trial")
	if want(Waters.there(there), "there is a water called " + there): main.new_game(1, "Leif", 2)

func _home() -> void:
	await step(5)
	Waters.it.next = {"south": there}
	want(Ship.at() != null, "the start of chapter 2 has a ship")
	want(Ch1.home() != null and Ch1.home().bed != null, "and a home of his own: a stone, a roof over a bed, a fire")
	want(Play.S.follow == "quest.south", "the quest is %s" % Play.S.follow)
	want(Runes.altar(Vector3(Starts.HOME.x + 8.6, 0, Starts.HOME.y + 2.8)) != null, "his altar stands")
	var b := Ship.at()
	want(Land.height(b.x, b.z) < -1.6 and dist(b.x, b.z) < 75.0, "she lies %.0f m off, over %.1f m of water" % [dist(b.x, b.z), -Land.height(b.x, b.z)])
	# as one who has only just built her: the end card stands before the way out, and he sails on
	Play.S.did.erase("sailed")
	Play.S.c1.erase("sailed")
	Play.S.quests.erase("quest.south")
	Play.S.quests["quest.sail-out"].s = "open"
	Play.S.follow = "quest.sail-out"
	await secs(6.0)
	await pic("chapter2", {"dist": 6.0, "pitch": 0.15})
	await pic("chapter2_back", {"dist": 12.0, "pitch": 0.25, "yaw": PI})
	await tp(378.0, 191.0, 378.0, 186.0)
	Play.give("sailcloth", 5, true)
	_chest(378.0, 186.0, "sailcloth", 3)
	var tree: Dictionary = Things.grow.filter(func(d): return d.k == "tree" and d.l == 1 and Vector2(d.x - 378.0, d.z - 186.0).length() < 90.0)[0]
	Gather.gone(tree)
	Play.S.hp = 71.0
	Runes.put_off(Play.S.rune_on.back())      # (he sets out with three)
	Runes.learn("catFoot")
	was = {"cloth": _in_chest("sailcloth"), "tree": tree.id, "gone": Play.S.gone.size(), "bag": _bag(), "t": Play.S.day.t, "n": int(Play.S.day.n), "quests": Play.S.quests.size(), "built": Play.S.built.size()}
	Crossing.sets_out(Ship.at().x, Ship.at().z)
	await _sail_off(Vector2(0, 1))
	say("!! she never came over: %s" % [Ship.at().x if Ship.at() else null])

## Out past the edge that way, the sail up, the keys as he has them.
func _sail_off(way: Vector2) -> void:
	var mid := Vector2(Waters.it.heart[0], Waters.it.heart[1])
	var r := Vector2(Waters.it.reach[0], Waters.it.reach[1]).length() + 200.0
	while Land.coast(mid.x + way.x * r, mid.y + way.y * r) < -(Ship.OUT - 40.0): r -= 4.0
	var at := mid + way * r
	Ship.put(at.x, at.y, atan2(way.x, way.y))
	Ship.helm(1)
	await secs(1.0)
	want(Play.S.aboard == 3, "he stands at the helm")
	main.hands.k.w = 1.0
	for i in 60:
		await secs(1.0)
		if i == 6: await pic("mist%d" % leg, {"dist": 9.0, "pitch": 0.1})
		if UI.is_open() == "end":
			await secs(1.0)
			await pic("end")
			card = true
			say("the end card stands; sail on")
			Ship.onward = true
			UI.shut()

func _over() -> void:
	await step(4)
	want(Waters.now == there and Play.S.water == there, "he is in %s" % Waters.now)
	want(Play.S.aboard == 3 and Ship.at() != null, "at the helm of his ship")
	want(card and Play.S.follow == "quest.south", "the end card stood once, and he follows %s" % Play.S.follow)
	var c := Land.coast(h().p.x, h().p.z)
	want(c < (-30.0 if Waters.it.has("landfall") else -150.0) and c > -260.0, "%.0f m off its shore" % -c)
	want(_bag() == was.bag and Play.S.hp >= 71.0 and Play.S.hp < 100.0 and Runes.on("catFoot") and Play.S.name == "Leif", "with all he had: %s" % _bag())
	want(absf(fposmod(Play.S.day.t - was.t, 24.0) - Crossing.HOURS) < 0.2, "%.1f hours have gone" % fposmod(Play.S.day.t - was.t, 24.0))
	want(Play.S.gone.is_empty() and Play.S.built.is_empty() and Play.S.places.has("home") and Play.S.places.home.gone.size() == was.gone, "nothing of home water is here; it is laid by")
	await pic("out_of_mist", {"dist": 11.0, "pitch": 0.12})
	await secs(5.0)
	await pic("card", {"dist": 11.0, "pitch": 0.12})
	main.hands.k.w = 1.0
	await secs(12.0)
	main.hands.k.w = 0.0
	want(Crossing.mist < 0.35, "the mist lifts (%.2f)" % Crossing.mist)
	await pic("in_sight", {"dist": 11.0, "pitch": 0.12})
	# ashore at the first village
	var p: Dictionary = Village.places[0]
	var q := Play._landing(Vector2(p.focus[0], p.focus[1]), 20, 63, -1.3)
	Ship.put(q.bx, q.bz, q.a)
	Ship.helm()
	await secs(1.5)
	Ship.leave()
	want(await until(func(): return not Play.S.aboard and not h().busy() if h().has_method("busy") else not Play.S.aboard, 10.0), "he goes ashore")
	await secs(1.0)
	await pic("landed", {"dist": 8.0, "pitch": 0.2})
	var s = Village.free_spot(p.focus[0], p.focus[1], 2.0, 9, 60)
	await tp(s.x, s.z)
	await secs(2.0)
	want(Folk.list.size() > 0, "%d people live there" % Folk.list.size())
	_chest(s.x + 2.0, s.z, "leather", 4)
	Play.S.bed = {"x": s.x, "z": s.z, "y": null}
	Play.S.hp = 50.0
	var took := 0
	for g in Gather.around(h().p.x, h().p.z, 90.0):
		if took < 4 and Gather.HAND.has(g.k) and not g.off:
			Gather.take(g, h())
			took += 1
	await step(20)
	was.there = {"gone": Play.S.gone.size(), "built": Play.S.built.size(), "at": [snappedf(h().p.x, 0.1), snappedf(h().p.z, 0.1)], "took": took}
	want(took > 0, "%d things taken by hand there" % took)
	Play.pack()
	was.there.built = Play.S.built.size()
	was.bag = _bag()
	Play.save()
	await pic("ashore", {"dist": 7.0, "pitch": 0.2})
	main.load_game(Play.slot)

func _opened() -> void:
	await step(10)
	want(Waters.now == there, "the save opens in %s" % Waters.now)
	want(Play.S.gone.size() >= was.there.gone and Play.S.built.size() == was.there.built and _bag() == was.bag, "as he left it: %d gone, %d built, %s" % [Play.S.gone.size(), Play.S.built.size(), _bag()])
	want(dist(was.there.at[0], was.there.at[1]) < 3.0, "he stands where he stood")
	want(_in_chest("leather") == 4, "the chest there holds what he laid in it")
	want(Play.S.places.has("home"), "home water is laid by still")
	await tp(was.there.at[0] + 25.0, was.there.at[1] + 10.0)
	Play.die()
	await secs(6.0)
	want(dist(was.there.at[0], was.there.at[1]) < 3.5 and Waters.now == there and Play.S.hp > 1.0, "he fell, and wakes by the bed he had there: %.1f m from it" % dist(was.there.at[0], was.there.at[1]))
	Play.S.bed = null
	Play.die()
	await secs(6.0)
	var b := Ship.at()
	want(b != null and dist(b.x, b.z) < 320.0 and Land.coast(h().p.x, h().p.z) > 0.0, "without a bed he wakes on the shore by his ship, %.0f m from her" % (dist(b.x, b.z) if b else -1.0))
	Waters.it.next = {"west": "home"}
	await _sail_off(Vector2(-1, 0))
	say("!! she never came home")

func _back() -> void:
	await step(4)
	want(Waters.now == Waters.HOME and Play.S.aboard == 3, "home again, at the helm")
	want(Ship.ashore() == null, "in open water, no skerry beside him")
	var lay: Array = Play.S.here.get("lay", [0.0, 0.0])
	var off := Vector2(Ship.at().x - lay[0], Ship.at().z - lay[1]).length()
	want(off > 150.0 and off < 360.0, "in a water he knows he comes out %.0f m off where he last lay" % off)
	want(Play.S.gone.size() >= was.gone and Play.S.places.has(there) and not Play.S.places.has("home"), "what he felled is felled (%d), %s laid by" % [Play.S.gone.size(), there])
	want(_in_chest("sailcloth") == was.cloth, "the chest at home holds what he laid in it")
	want(_bag() == was.bag, "and the bag is as it was: %s" % _bag())
	want(main.smith != null, "Arnor is there")
	await pic("home_again", {"dist": 11.0, "pitch": 0.12})
	Crossing.go(there)
	await secs(30.0)
	say("!! the direct way did not open")

func _again() -> void:
	await step(4)
	want(Waters.now == there, "over once more")
	want(_in_chest("leather") == 4 and Play.S.gone.size() >= was.there.gone, "and all there is as he left it")
	Play.trial = false

func _chest(x: float, z: float, it: String, n: int) -> void:
	var y := maxf(Land.height(x, z), Things.slab_at(x, z, Land.height(x, z) + 0.5))
	if Build.place("chest", x, y, z, 0.4) == null: say("!! no chest could be set down")
	var c: Array = Play.chest(Play.chest_id(Play.pieces("chest")[-1]))
	c[0] = {"it": it, "n": n}

func _in_chest(it: String) -> int:
	var n := 0
	for id in Play.S.chest: for q in Play.S.chest[id]: if q and q.it == it: n += int(q.n)
	return n

func _bag() -> String:
	var o := {}
	for q in Play.S.slots: if q: o[q.it] = o.get(q.it, 0) + int(q.n)
	var k := o.keys()
	k.sort()
	return ", ".join(k.map(func(i): return "%s %d" % [i, o[i]]))

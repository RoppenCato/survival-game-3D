extends "res://tests/tasks_test.gd"
## The achievements (src/feats.gd):   sh tools/run.sh bot=feats_test [only=words,count,cut,home,gives,lantern,old,look]
## What each asks, that it shows only once begun, what it gives and that it gives it, a home ticked off piece by piece, saves from before; look: pictures of the plaque, the things and the lantern.

const HX := 50.0
const HZ := 24.0

func play() -> void:
	Play.chapter_one()
	Play.S.seen.builds = 1
	await step(5)
	await idle(6.0)
	for p: String in String(main.args.get("only", "words,count,cut,home,gives,lantern,old")).split(","):
		say("== " + p)
		await call("_" + p)

func _none() -> void:
	Play.S.feats = {"begun": {}, "won": {}, "steps": {}}
	for k: String in Play.S.did.keys(): for q: String in ["butchered:", "field:", "dry:", "learnt:", "cooked:", "caught:", "went:", "high:", "isle:", "felled:", "turned:", "built:", "task:"]: if k.begins_with(q): Play.S.did.erase(k)
	Feats.start()
	UI.made_news = []
	UI.quest_news = []

func _signs() -> int: return UI.made_news.filter(func(m: Dictionary) -> bool: return m.has("feat")).size()
func _plaques() -> Array: return UI.quest_news.filter(func(m: Dictionary) -> bool: return m.has("feat")).map(func(m: Dictionary) -> String: return m.feat)

## The table of them is whole: every one has its words, its picture and something that it gives.
func _words() -> void:
	var ids := {}
	for q: Dictionary in Feats.all():
		want(not ids.has(q.id), "one of each: " + q.id)
		ids[q.id] = 1
		want(q.name != "" and q.line.length() < 130 and q.goal != "" and q.gift.what.size() > 0, "%s has its words (%d)" % [q.id, q.line.length()])
		want(Feats.groups().any(func(g: Dictionary) -> bool: return g.id == q.group), q.id + " has a category")
		want(q.has("ticks") or q.has("asks") and Feats.ASKS.has(q.asks) or q.has("count"), q.id + " asks something")
		if q.has("piece"): want(Build.KIND.has(q.piece) and Builder.GROUPS.any(func(g: Array) -> bool: return Decor.tile_of(q.piece) in g[1]), q.id + " gives a piece there is on the board")
	say("   %d of them" % ids.size())
	want(ids.size() >= 13, "enough of them")

func _count() -> void:
	_none()
	await step(3)
	want(Feats.shown().is_empty(), "nothing of any before he has begun: %s" % [Feats.shown().map(func(q: Dictionary) -> String: return q.id)])
	# counted one by one: a sign at the first, a word at each, a plaque at the last, and never twice
	for q: Array in [["fish", "caught:fish", 12], ["parry", "felled:parry", 10], ["pier", "built:pier", 4], ["year", "turned:season", 2]]:
		UI.made_news = []
		UI.quest_news = []
		Play.did(q[1])
		want(Feats.begun(q[0]) and not Feats.won(q[0]) and _signs() == 1, "%s has begun, with one sign: %d" % [q[0], _signs()])
		Play.did(q[1], q[2] - 2)
		want(Feats.have(q[0]) == q[2] - 1 and not Feats.won(q[0]), "%s: one is wanting still, %d of %d" % [q[0], Feats.have(q[0]), Feats.need(q[0])])
		Play.did(q[1])
		want(Feats.won(q[0]) and _plaques() == [q[0]], "%s is won, with one plaque: %s" % [q[0], _plaques()])
		Play.did(q[1])
		want(_plaques() == [q[0]] and _signs() == 1, "and told once")
	# those of many kinds
	Feats.count("cooked", "roastBoar", 2)
	want(not Feats.begun("cook"), "two meals are no beginning")
	Feats.count("cooked", "roastVenison", 1)
	want(Feats.begun("cook") and Feats.have("cook") == 3, "three are, of any kind: %d" % Feats.have("cook"))
	for i in 3: Feats.count("high", "home.%d" % (50 + i))
	want(Feats.won("high"), "three high places")
	Feats.count("isle", "home.90")
	Feats.count("isle", "home.90")
	want(Feats.have("land") <= 1 and not Feats.begun("land"), "the same shore twice is one: %d" % Feats.have("land"))
	# metres and seconds
	for i in 40: Feats.went("rowed", 5.02)
	Quests.look()
	want(int(Play.S.did.get("went:rowed", 0)) == 200 and Feats.begun("row") and Feats.have("row") == 2, "two hundred metres: %s, %d" % [Play.S.did.get("went:rowed"), Feats.have("row")])
	# the small quests: each once, and the place it was done in does not count
	Play.did("task:boars3")
	Play.did("task:Saltvik")
	want(Feats.have("help") == 1, "one has been helped, whatever the place is called: %d" % Feats.have("help"))
	# the ones begun stand first in the book, the nearest to done at the top, and then what is done
	var L := Feats.shown("isles").map(func(q: Dictionary) -> String: return q.id)
	var done := L.map(func(id: String) -> bool: return Feats.won(id))
	want(done.find(true) > 0 and not done.slice(done.find(true)).has(false), "under way first, then the done: %s" % [L])
	want(Tasks._ids().all(func(id: String) -> bool: return not id.begins_with("cut")), "nobody asks for the cutting up any more")
	await step(2)

## Five of each at a table; then where it fell, for half; and with the rune for all of it.
func _cut() -> void:
	_none()
	for q: Array in [["boar", 5], ["deer", 5], ["wolf", 5], ["reindeer", 5]]:
		want(not Butchery.knows(q[0]), "he cannot cut up a %s in the field" % q[0])
		Play.did("butchered:" + q[0], q[1] - 1)
		want(not Butchery.knows(q[0]), "nor after %d" % (q[1] - 1))
		Play.did("butchered:" + q[0])
		want(Feats.at(q[0]) == 1 and not Feats.won(q[0]) and Feats.need(q[0]) == 25 and Butchery.knows(q[0]), "and now he can, and the next step is at %d: %s" % [Feats.need(q[0]), q[0]])
	tp(60.0, 4.0, 60.0, 14.0)
	for b: Foe in Beasts.list: b.held = true
	await secs(0.5)
	var got := {}
	for clean in [false, true]:
		Play.S.runes = Play.S.runes.duplicate()
		if clean: Play.S.runes.cleanCut = 1
		else: Play.S.runes.erase("cleanCut")
		if clean and not Runes.on("cleanCut"):
			say("   (no rune of the clean cut on him to try with)")
			break
		for i in range(6, Play.S.slots.size()): Play.S.slots[i] = null
		var b: Foe = Beasts.make("boar", 60.0, 5.4, {"once": true})
		await step(3)
		b.by_him = true
		Fight.killed(b)
		await secs(2.0)
		var n := Play.count("boarMeat")
		Butchery._done(b)
		await secs(3.0)
		got[clean] = Play.count("boarMeat") - n
	say("   meat of a boar where it fell: %s, a table gives %s" % [got, Data.items().CUTS.boar])
	want(got.get(false, 0) == ceili(int(Data.items().CUTS.boar.boarMeat) / 2.0) or got.get(false, 0) == int(Data.items().CUTS.boar.boarMeat) / 2, "half without the rune: %s" % [got])
	if got.has(true): want(got[true] == int(Data.items().CUTS.boar.boarMeat), "all with it: %s" % [got])

## The steps of each beast (Robin, 2026-12-30): what a table and the field give, what he carries, how quick the knife is; and the rare thing, never too seldom.
func _ladder() -> void:
	_none()
	var full: Dictionary = Data.items().CUTS.boar
	for q: Array in [[4, 0, 1.0, 0.5, false, false], [5, 1, 1.0, 0.5, false, false], [24, 1, 1.0, 0.5, false, false], [25, 2, 1.0, 0.5, true, false], [50, 3, 1.0, 1.0, true, false], [75, 4, 2.0, 1.0, true, false],
			[100, 5, 2.0, 1.0, true, true], [249, 5, 2.0, 1.0, true, true], [250, 6, 2.0, 2.0, true, true]]:
		UI.quest_news = []
		var had := Feats.at("boar")
		var n: int = q[0] - Butchery.count("boar")
		Play.did("butchered:boar" if n % 2 else "field:boar", n)      # at a table or where it fell, both count
		var t := Butchery.gives("boar", true)
		var f := Butchery.gives("boar", false)
		want(Feats.at("boar") == q[1] and t.boarMeat == int(full.boarMeat * q[2]) and f.boarMeat == int(full.boarMeat * q[3]) and t.leather == int(full.leather * q[2]) and f.leather == int(full.leather * q[3]),
			"%d boars: step %d, a table %s, the field %s" % [q[0], Feats.at("boar"), t, f])
		want(Butchery.light("boar") == q[4] and Butchery.two("boar") == q[5], "%d: light on him %s, two of them %s" % [q[0], Butchery.light("boar"), Butchery.two("boar")])
		want(_plaques() == (["boar"] if q[1] > had else []), "%d: told once: %s" % [q[0], _plaques()])
	want(Feats.won("boar") and not Feats.some("deer") and Butchery.count("deer") == 0, "at the top it is won, and the deer knows nothing of it")
	want(Butchery.pace("boar") < Butchery.pace("deer"), "the knife goes quicker: %.2f" % Butchery.pace("boar"))
	want(Data.items().CUTS.boar.boarMeat == full.boarMeat, "and what the table says stays as it is")
	# rare
	for k: String in Butchery.RARE:
		want(Play.ITEM.has(Butchery.RARE[k]) and Play.ITEM[Butchery.RARE[k]].get("rare", false), "%s has a rare thing in it: %s" % [k, Butchery.RARE[k]])
		for at_table in [true, false]:
			Play.S.did.erase("dry:" + k)
			Play.S.did.erase("field:" + k)
			Play.S.did.erase("butchered:" + k)
			var got := 0
			var dry := 0
			var longest := 0
			for i in 4000:
				if Butchery.rare(k, at_table):
					got += 1
					dry = 0
				else: dry += 1
				longest = maxi(longest, dry)
			want(longest < Butchery.DRY and got > (800 if at_table else 550) and got < (1100 if at_table else 850), "%s %s: %d in 4000, at the most %d without" % [k, "at a table" if at_table else "where it fell", got, longest])

func _place(k: String, x: float, y: float, z: float, a := 0.0) -> Build.Piece:
	var p := Build.place(k, x, y, z, a)
	want(p != null, "%s stands" % k)
	return p

func _on() -> Array: return Feats.ticks("base").filter(func(t: Dictionary) -> bool: return t.on).map(func(t: Dictionary) -> String: return t.id)

## A house set up a piece at a time, and what is ticked off by each; strewn about it is no home.
func _home() -> void:
	_none()
	Build.clear()
	await step(2)
	want(_on().is_empty(), "nothing on an empty field: %s" % [_on()])
	var g := Land.height(HX, HZ) + 0.2
	# strewn about, forty metres between each: never more than one
	for q: Array in [["bed", 0], ["hearth", 40], ["bench", 80], ["chest", 120]]: Build.place(q[0], HX - 60.0 + q[1], Land.height(HX - 60.0 + q[1], HZ), HZ, 0.0)
	want(_on().size() <= 1, "what lies strewn about is no home: %s" % [_on()])
	Build.clear()
	UI.made_news = []
	var X := HX
	var Z := HZ
	for x in [-1, 1]: for z in [-1, 1]: _place("floorP", X + x, g, Z + z)
	want(_on() == ["floor"], "a floor: %s" % [_on()])
	Quests.look()
	want(Feats.begun("base") and _signs() == 1, "the home has begun, with one sign: %d" % _signs())
	_place("bed", X, g, Z - 1.0)
	want("bed" in _on() and not "walls" in _on(), "a bed: %s" % [_on()])
	for q: Array in [["wall", -1, -2, 0.0], ["wall", 1, -2, 0.0], ["wall", -2, -1, PI / 2], ["wall", -2, 1, PI / 2], ["wall", 2, -1, PI / 2], ["wall", 2, 1, PI / 2]]: _place(q[0], X + q[1], g, Z + q[2], q[3])
	want(not "walls" in _on(), "three walls are not walls all round: %s" % [_on()])
	_place("door", X - 1, g, Z + 2)
	want("door" in _on() and not "walls" in _on(), "a door, and one length open: %s" % [_on()])
	_place("wall", X + 1, g, Z + 2)
	want("walls" in _on(), "walls all round: %s" % [_on()])
	want(not "roof" in _on(), "and no roof yet")
	for z in [-1, 1]:
		Build.place("beam", X, g + 2.8 + 2.0, Z + z, PI / 2)
		for s in [-1, 1]: Build.place("roof", X + s, g + 2.8, Z + z, s * PI / 2)
	want("roof" in _on(), "a roof over the bed: %s" % [_on()])
	_place("chest", X + 1.2, g, Z + 0.9)
	want("chest" in _on(), "a chest")
	var out := func(k: String, x: float, z: float) -> void: _place(k, X + x, Land.height(X + x, Z + z), Z + z)
	out.call("hearth", 4.5, 5.0)
	out.call("bench", -4.5, 5.0)
	want(_on().size() == 8 and not Feats.won("base"), "the fire and the bench outside the door are part of it, a light is wanting: %s" % [_on()])
	UI.quest_news = []
	out.call("torch", 0.0, 5.0)
	Quests.look()
	want(Feats.won("base") and _plaques() == ["base"], "a home: %s" % [_plaques()])
	want(Ch1.may_build("bedC"), "and the carved bed may be built")
	# taken down again it is still won
	for p: Build.Piece in Build.parts.duplicate(): if p.k == "torch": Build.take(p)
	Quests.look()
	want(Feats.won("base") and _on().size() == 9, "won is won")
	# the bed itself: he sleeps in it and wakes the better for it
	for p: Build.Piece in Build.parts.duplicate(): if p.k == "bed": Build.take(p)
	var bed := Build.place("bedC", X + 0.3, g, Z - 1.0, 0.0)
	if bed == null: bed = Build.place("bedC", X + 8.0, Land.height(X + 8.0, Z + 8.0), Z + 8.0, 0.0)
	want(bed != null, "it finds room")
	await step(5)
	if bed == null: return
	Play.S.day.t = 22.5
	tp(bed.x, bed.z + 1.5, bed.x, bed.z)
	await secs(1.0)
	want(label().contains("leep") or label().contains("ie down"), "E lies down in it: " + label())
	Play.S.buffs = {}
	var hp := Play.max_hp()
	tap(KEY_E)
	await secs(0.9)
	await pic("asleep", {"dist": 4.0, "pitch": 0.5})
	await until(func(): return not Play.S.away and UI.fading == null and h().fixed == null, 12.0)
	await secs(1.0)
	want(Play.S.buffs.has("bedC") and Play.max_hp() == hp + 20.0, "well rested: %.0f to %.0f" % [hp, Play.max_hp()])

## What each gives, tried where it is felt.
func _gives() -> void:
	_none()
	Build.clear()
	# Z at one chest fills those nearby
	tp(60.0, 4.0, 60.0, 14.0)
	await step(5)
	for x in [59.2, 61.2]: Build.place("chest", x, Land.height(x, 5.2), 5.2, 0.0)
	var ids: Array = Play.pieces("chest").map(func(b: Dictionary) -> String: return Play.chest_id(b))
	want(ids.size() == 2, "two chests")
	Play.chest(ids[0])[0] = {"it": "wood", "n": 3}
	Play.chest(ids[1])[0] = {"it": "stone", "n": 3}
	for learnt in [false, true]:
		if learnt: Play.S.feats.won.stow = 1
		for i in range(6, Play.S.slots.size()): Play.S.slots[i] = null
		Play.S.slots[8] = {"it": "wood", "n": 5}
		Play.S.slots[9] = {"it": "stone", "n": 7}
		Play.S.slots[10] = {"it": "berries", "n": 2}
		UI.open("bag", ids[0])
		await secs(0.4)
		UI.it.panels.bag.stack_in()
		say("   open %s: %s, the chest %s, first %s" % [UI.is_open(), UI.it.panels.bag.chest, ids[0], UI.it.panels.bag._list("chest")[0]])
		await step(2)
		want(Play.count("wood") == 0 and Play.count("stone") == (0 if learnt else 7) and Play.count("berries") == 2, "Z %s: wood %d, stone %d, berries %d" % ["with it" if learnt else "without", Play.count("wood"), Play.count("stone"), Play.count("berries")])
		UI.shut()
		await secs(0.3)
	want(Play.chest(ids[1])[0].n == 10, "the stones lie in the other: %s" % [Play.chest(ids[1])[0]])
	want(Feats._kept() == 3 + 5 + 5 + 10 or Feats._kept() > 20, "and are counted: %d" % Feats._kept())
	# the pin
	for i in range(6, Play.S.slots.size()): Play.S.slots[i] = null
	for id: String in ["boars0", "boars3", "deer2", "fish5", "salt4", "axe10"]: Play.S.did["task:" + id] = 1
	var asked := Feats._helped()
	say("   helped: %d" % asked)
	Play.S.did["task:x"] = 1
	want(Feats._helped() == asked, "what nobody asked does not count")
	Feats._win(Feats.one("help"), false)
	want(Play.count("cloakPin") == 1, "the pin is in his bag")
	var st := Play.max_st()
	for i in Play.S.slots.size(): if Play.S.slots[i] and Play.S.slots[i].it == "cloakPin": Play.use(i)
	want(Play.S.gear.get("neck") == "cloakPin" and Play.max_st() == st + 12.0, "worn, twelve more breath: %.0f to %.0f" % [st, Play.max_st()])
	# a parry gives breath, and one felled after it is counted
	Play.S.feats.won.parry = 1
	var b: Foe = Beasts.make("boar", 60.0, 7.0, {"once": true})
	Play.S.st = 30.0
	Feats.parried(b)
	want(absf(Play.S.st - 52.0) < 0.1, "breath of a parry: %.0f" % Play.S.st)
	var n := int(Play.S.did.get("felled:parry", 0))
	Feats.fell(b)
	want(int(Play.S.did.get("felled:parry", 0)) == n + 1, "felled after it")
	b.set_meta("parried", Play.now - 9.0)
	Feats.fell(b)
	want(int(Play.S.did.get("felled:parry", 0)) == n + 1, "but not long after")
	b.alive = false
	# the pieces: each may be laid once it is won, and stands
	for q: Array in [["bedC", "base"], ["prowP", "land"], ["highS", "year"], ["lampP", "pier"]]:
		Play.S.feats.won.erase(q[1])
		want(not Ch1.may_build(q[0]), q[0] + " not before")
		Play.S.feats.won[q[1]] = 1
		want(Ch1.may_build(q[0]), q[0] + " then")
	var x := 54.0
	for k: String in ["bedC", "prowP", "highS", "lampP"]:
		want(Build.place(k, x, Land.height(x, 16.0), 16.0, 0.0) != null, k + " stands")
		x += 4.0
	await secs(1.0)
	want(Build.fires().any(func(f: Dictionary) -> bool: return absf(f.x - 66.0) < 0.6), "the lantern on its post burns")
	Build.clear()

## T: the lantern first, then the torch, then neither; both his hands are free while it burns.
func _lantern() -> void:
	_none()
	for i in range(0, Play.S.slots.size()): Play.S.slots[i] = null
	Play.S.gear.shield = "shield"
	Play.S.torch_on = false
	Play.S.hand = -1
	tp(60.0, 4.0, 60.0, 14.0)
	for b: Foe in Beasts.list.duplicate(): if b.p.distance_to(h().p) < 60.0: Beasts.gone(b)      # a blow sets the lantern swinging, as it should
	Play.S.day.t = 23.0
	Play.wear()
	await secs(0.5)
	tap(KEY_T)
	await step(3)
	want(not Play.S.torch_on and not Feats.lamp() and h().lamp.light_energy == 0.0, "without a torch and without a lantern T lights nothing")
	Play.give("torch", 1, true)
	tap(KEY_T)
	await secs(0.3)
	want(Play.S.torch_on and h().lamp.light_energy > 1.0, "T takes the torch")
	var torch: float = h().lamp.light_energy
	tap(KEY_T)
	await secs(0.3)
	want(not Play.S.torch_on, "and puts it out")
	Play.S.feats.won.dark = 1
	tap(KEY_T)
	await secs(0.4)
	want(Feats.lamp() and not Play.S.torch_on and h().in_hand.get("arm") == "shield" and h().lamp.light_energy > torch * 0.35, "the lantern burns, the shield on his arm: %.2f of %.2f" % [h().lamp.light_energy, torch])
	await pic("lantern", {"yaw": 2.6, "dist": 4.0, "pitch": 0.15})
	want(BeltLamp._it.visible and BeltLamp._it.global_position.distance_to(h().p + Vector3(0, 0.95, 0)) < 0.6, "it hangs at his belt: %s" % [BeltLamp._it.global_position - h().p])
	tap(KEY_T)
	await secs(0.3)
	want(not Feats.lamp() and Play.S.torch_on, "then the torch")
	tap(KEY_T)
	await secs(0.3)
	want(not Feats.lamp() and not Play.S.torch_on and h().lamp.light_energy == 0.0, "then neither")
	Play.S.feats.lamp = true
	Play.S.slots[0] = {"it": "bow", "n": 1}
	Play.S.hand = 0
	Play.S.away = false
	Play.wear()
	await secs(0.4)
	want(Feats.lamp() and h().lamp.light_energy > 0.5 and h().in_hand.get("L") != "torch", "with the bow in his hands it burns on")
	key(KEY_W)
	key(KEY_SHIFT)
	var far := 0.0
	for i in 80:
		await step(1)
		far = maxf(far, BeltLamp._way.length())
	key(KEY_W, false)
	key(KEY_SHIFT, false)
	want(far > 0.03 and far < 0.72, "it swings as he runs: %.2f" % far)
	await secs(2.0)
	want(BeltLamp._way.length() < 0.06, "and comes to rest: %.3f" % BeltLamp._way.length())
	Play.S.did.erase("went:dark")
	Feats._part = {}
	await secs(4.0)
	Feats.step(0.0)
	want(int(Play.S.did.get("went:dark", 0)) >= 2, "seconds in the dark are counted: %s" % [Play.S.did.get("went:dark")])
	Play.S.feats.lamp = false
	Play.S.day.t = 11.0

## Saves from before there were any.
func _old() -> void:
	var was: Dictionary = Play.S
	for q: Array in [
			[{"learnt:field:boar": 1, "butchered:boar": 9, "caught:fish": 30, "butchered:deer": 2, "butchered:wolf": 7}, ["fish"], {"boar": 9, "deer": 2, "wolf": 7}, "one that had learnt it", {"boar": 1, "wolf": 1}, 1],
			[{"learnt:field:deer": 1}, [], {}, "one that knew the deer", {"deer": 1, "reindeer": 1}, 0],
			[{"butchered:boar": 3}, [], {"boar": 3}, "one that was at it", {}, 0]]:
		var d: Dictionary = was.duplicate(true)
		d.erase("feats")
		d.did = {"slept": 1}
		d.did.merge(q[0])
		d.built = []
		d.chest = {}
		d.quests["task.cutBoar5"] = {"s": "open", "who": "Arnor", "at": 0, "seen": 0, "day": 1, "shown": []}
		d.track = ["task.cutBoar5"]
		Play.start()
		Play.take_over(d)
		UI.quest_news = []
		UI.made_news = []
		Quests.look()
		var won: Array = Play.S.feats.won.keys()
		won.sort()
		want(won == q[1], "%s: won %s, for %s" % [q[3], won, q[1]])
		for id: String in q[2]: want(Feats.have(id) == q[2][id] and Feats.begun(id), "%s: %s stands at %d" % [q[3], id, Feats.have(id)])
		want(Play.S.feats.steps == q[4], "%s: its steps: %s" % [q[3], Play.S.feats.steps])
		want(_plaques().is_empty(), "no heap of plaques: %s" % [_plaques()])
		want(not Play.S.quests.has("task.cutBoar5") and not "task.cutBoar5" in Play.S.track, "the old quest is gone, and from what he follows: %s" % [Play.S.track])
		if q[0].has("learnt:field:deer"): want(Butchery.knows("reindeer") and Butchery.knows("deer"), "whoever knew the deer knows the reindeer")
		if q[0].has("learnt:field:boar"): want(Butchery.knows("boar") and Butchery.knows("wolf"), "he can still, and the wolf, of which he had cut up seven")
		Quests._t = 0.0
		await secs(4.6)
		want(_signs() + _seen_signs == q[5], "told in one word: %d" % _signs())
		await secs(0.5)
	# a save of today, opened again: nothing told a second time, nothing lost
	var now: Dictionary = Play.S.duplicate(true)
	now.feats.won.fish = 3
	now.feats.begun.boar = 3
	Play.start()
	Play.take_over(now)
	UI.quest_news = []
	UI.made_news = []
	Quests.look()
	await secs(1.5)
	want(Play.S.feats.won.has("fish") and Play.S.feats.begun.boar == 3 and _plaques().is_empty() and _signs() == 0, "opened again it is as it was: %s, %d signs" % [Play.S.feats, _signs()])
	Play.start()
	Play.S = was
	await step(2)

var _seen_signs := 0

## The plaque, the sign and the pieces, at Robin's size.
## Level ground on the first island with no tree nearer than r: where pieces can be looked at.
func _bare(r: float) -> Vector2:
	for x in range(-60, 100, 6):
		for z in range(-60, 100, 6):
			var p := Vector2(x, z)
			if Land.coast(p.x, p.y) < 14.0 or absf(Land.height(p.x + r, p.y) - Land.height(p.x - r, p.y)) > 0.7 or p.distance_to(Vector2(-4, 20)) < 40.0: continue
			if not Things.grow.any(func(g: Dictionary) -> bool: return g.k in ["tree", "crag"] and Vector2(g.x, g.z).distance_to(p) < r): return p
	return Vector2(58, 16)

func _look() -> void:
	_none()
	tp(60.0, 4.0, 60.0, 14.0)
	Play.did("caught:fish")
	await secs(1.2)
	await pic("sign")
	Play.did("butchered:boar", 5)
	await secs(1.4)
	await pic("plaque")
	Play.S.feats.won.merge({"base": 1, "land": 1, "year": 1, "pier": 1})
	Build.clear()
	var at := _bare(6.5)
	var x := at.x - 4.5
	for k: String in ["prowP", "bedC", "highS", "lampP"]:
		Build.place(k, x, Land.height(x, at.y), at.y, 0.0)
		x += 3.0
	await secs(1.5)
	tp(at.x, at.y + 5.5, at.x, at.y)
	await secs(4.0)
	await pic("pieces", {"yaw": 0.0, "dist": 7.0, "pitch": 0.2})
	Play.S.day.t = 22.8
	await secs(1.0)
	await pic("pieces_night", {"yaw": 0.0, "dist": 7.0, "pitch": 0.2})
	# him in the carved bed
	var bed: Build.Piece = Build.parts.filter(func(p: Build.Piece) -> bool: return p.k == "bedC")[0]
	Play.S.day.t = 20.0
	await secs(0.5)
	Play.sleep({"x": bed.at.x, "y": bed.at.y, "z": bed.at.z, "a": bed.a, "k": "bedC"})
	await secs(0.35)
	for q: Array in [["inbed", 1.57, 0.55], ["inbed2", 0.9, 0.3]]: await pic(q[0], {"yaw": q[1], "dist": 3.6, "pitch": q[2]})
	await secs(8.0)
	Play.S.day.t = 11.0
	tap(KEY_B)
	await secs(0.5)
	button(MOUSE_BUTTON_RIGHT)
	await secs(0.8)
	await pic("board")

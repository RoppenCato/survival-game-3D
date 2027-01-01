extends "res://tests/tasks_test.gd"
## The achievements (src/feats.gd):   sh tools/run.sh bot=feats_test [only=words,count,cut,ladder,home,harbour,fights,gives,lantern,old,look]
## What each asks, how it is counted, what it gives and that it gives it, a home ticked off piece by piece, saves from before; look: pictures of the plaque, the things and the lantern.

const HX := 50.0
const HZ := 24.0

func play() -> void:
	Play.chapter_one()
	Play.S.seen.builds = 1
	await step(5)
	await idle(6.0)
	for p: String in String(main.args.get("only", "words,count,cut,ladder,home,harbour,fights,gives,lantern,old")).split(","):
		say("== " + p)
		await call("_" + p)

func _none() -> void:
	Play.S.feats = {"v": 2, "begun": {}, "won": {}, "steps": {}}
	for k: String in Play.S.did.keys(): for q: String in ["butchered:", "field:", "dry:", "learnt:", "cooked:", "caught:", "reached:", "high:", "isle:", "felled:", "turned:", "built:", "task:", "hand:", "way:", "water:", "launched:"]: if k.begins_with(q): Play.S.did.erase(k)
	Play.S.fish = {}
	Play.S.fleet = {"list": [], "at": 0, "n": 0, "v": 2}
	Play.S.runes = {}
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
		want(q.ask != "" and UiLook.wide(q.ask, 17, UiLook.italic) < 284.0, "%s says what it asks in one line beside its bar: %.0f" % [q.id, UiLook.wide(q.ask, 17, UiLook.italic)])
		want(ResourceLoader.exists(UiFeat.SIGNS % q.id) and (not q.has("piece") or ResourceLoader.exists(UiFeat.SIGNS % ("gift_" + q.piece))), q.id + " has its sign")
		want(not q.has("steps") or Feats.steps(q.id).size() > 1, q.id + " has its steps")
		want(q.has("ticks") or q.has("asks") and Feats.ASKS.has(q.asks) or q.has("count"), q.id + " asks something")
		if q.has("piece"): want(Build.KIND.has(q.piece) and Builder.GROUPS.any(func(g: Array) -> bool: return Sorts.tile_of(q.piece) in g[1]), q.id + " gives a piece there is on the board")
	say("   %d of them" % ids.size())
	want(ids.size() == 24 and Feats.groups().size() == 5, "twenty-four in five categories")
	for g: Dictionary in Feats.groups(): want(Feats.of(g.id).size() in [3, 4, 5, 6, 7] and ids.has(g.icon), "%s: %d" % [g.name, Feats.of(g.id).size()])
	var askers := {}
	for id: String in Tasks._ids(): if Tasks.text(id).water == Waters.HOME: askers[Tasks._deal().get(id, "")] = 1
	askers.erase("")
	want(askers.size() >= 6, "people enough at home to help six: %s" % [askers.keys()])
	want(Runes.DEF.values().all(func(q: Dictionary) -> bool: return Feats.one("runes").ticks.any(func(t: Array) -> bool: return t[0] == q.kind)), "every rune is of a kind it asks for")

func _count() -> void:
	_none()
	await step(3)
	want(Feats.all().all(func(q: Dictionary) -> bool: return not Feats.begun(q.id) and Feats.have(q.id) < maxi(1, int(q.get("first", 1)))), "nothing is begun: %s" % [Feats.all().filter(func(q: Dictionary) -> bool: return Feats.begun(q.id)).map(func(q: Dictionary) -> String: return q.id)])
	# counted one by one: a sign at the first, a word at each, a plaque at the last, and never twice
	for q: Array in [["unseen", "felled:unseen", 5], ["parry", "felled:parry", 10], ["above", "felled:above", 10], ["year", "turned:season", 2]]:
		UI.made_news = []
		UI.quest_news = []
		Play.did(q[1])
		want(Feats.begun(q[0]) and not Feats.won(q[0]) and _signs() == 1, "%s has begun, with one sign: %d" % [q[0], _signs()])
		if q[2] > 2: Play.did(q[1], q[2] - 2)
		want(Feats.have(q[0]) == q[2] - 1 and not Feats.won(q[0]), "%s: one is wanting still, %d of %d" % [q[0], Feats.have(q[0]), Feats.need(q[0])])
		Play.did(q[1])
		want(Feats.won(q[0]) and _plaques() == [q[0]], "%s is won, with one plaque: %s" % [q[0], _plaques()])
		Play.did(q[1])
		want(_plaques() == [q[0]] and _signs() == 1, "and told once")
	# those that ask for kinds: more of the same is no more
	Feats.count("cooked", "roastBoar", 40)
	want(Feats.have("cook") == 1, "forty of one dish are one dish: %d" % Feats.have("cook"))
	for i in 7: Feats.count("cooked", "dish%d" % i)
	want(Feats.won("cook"), "eight dishes")
	for k: String in Fishes.ORDER.slice(0, 5): Play.S.fish[k] = {"n": 9}
	Quests.look()
	want(Feats.have("fish") == 5 and not Feats.won("fish"), "five kinds of fish: %d" % Feats.have("fish"))
	Play.S.fish[Fishes.ORDER[5]] = {"n": 1}
	Quests.look()
	want(Feats.won("fish"), "six kinds")
	for i in 3: Feats.count("high", "home.%d" % (50 + i))
	want(Feats.won("high"), "three high places")
	for i in 12: Play.did("built:" + Decor.FORMS.keys()[i])
	Play.did("built:wall")
	want(Feats.won("decor"), "twelve decorations")
	for k: String in ["faering", "karve", "great"]: Play.did("launched:" + k)
	want(Feats.have("ships") == 2, "two kinds of ship, and a great one is no kind: %d" % Feats.have("ships"))
	# islands, in two steps
	Feats.count("isle", "home.90")
	Feats.count("isle", "home.90")
	want(Feats.have("land") == 1 and not Feats.begun("land") and not Feats.rows(), "the same shore twice is one: %d" % Feats.have("land"))
	for i in 5: Feats.count("isle", "home.%d" % (91 + i))
	want(Feats.at("land") == 1 and Feats.rows() and not Feats.won("land") and not Ch1.may_build("prowP") and Feats.need("land") == 10, "six: he rows faster")
	for i in 4: Feats.count("isle", "south.%d" % i)
	want(Feats.won("land") and Ch1.may_build("prowP"), "ten: the carved post")
	# ticks, each by what was done
	for q: Array in [["waters", ["water:south", "water:north"]], ["ways", ["way:rope", "way:gate", "way:quiet"]], ["hands", ["hand:sword", "hand:axe", "hand:club", "hand:spear", "hand:bow", "hand:throw"]]]:
		for i in q[1].size():
			want(Feats.have(q[0]) == i and not Feats.won(q[0]), "%s: %d of %d" % [q[0], i, Feats.need(q[0])])
			Play.did(q[1][i])
		want(Feats.won(q[0]), q[0] + " is won")
	want(Keels.may("pattern", "sun") and Keels.may("sail_b", "red"), "the sun's wheel, and a colour for it")
	for id: String in ["hare", "height", "sugar"]:
		want(not Feats.won("runes"), "runes: %d" % Feats.have("runes"))
		Play.S.runes[id] = 1
		Quests.look()
	want(Feats.won("runes"), "a rune of each kind")
	# people, each once, and the place it was done in does not count
	for q: Array in [["boars3", "A"], ["deer2", "A"], ["fish5", "B"]]:
		Play.S.quests["task." + q[0]] = {"s": "done", "who": q[1], "shown": [], "day": 1, "at": 0, "seen": 0}
		Play.did("task:" + q[0])
	Play.did("task:Saltvik")
	want(Feats.have("help") == 2, "two have been helped, one of them twice: %d" % Feats.have("help"))
	for id: String in ["boars3", "deer2", "fish5"]: Play.S.quests.erase("task." + id)
	# the book opens at what is nearest to done
	want(Feats.nearest("folk") == "help" and not Feats.won(Feats.nearest()), "where the book opens: %s, %s" % [Feats.nearest("folk"), Feats.nearest()])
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
	for q: Array in [[4, 0, 1.0, 0.5, false, false], [5, 1, 1.0, 0.5, false, false], [24, 1, 1.0, 0.5, false, false], [25, 2, 1.0, 0.5, true, false], [50, 3, 1.0, 1.0, true, false], [99, 3, 1.0, 1.0, true, false],
			[100, 4, 1.0, 1.0, true, true], [250, 4, 1.0, 1.0, true, true]]:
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
	want("carved" in Rested.round_bed(bed.d).has and Play.max_hp() == hp, "one thing more to be Rested by: %s" % [Rested.round_bed(bed.d)])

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
	want(Feats._kept() == 2, "two kinds of thing are kept: %d" % Feats._kept())
	# the pin
	for i in range(6, Play.S.slots.size()): Play.S.slots[i] = null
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
	# ships cost less, thin ice bears him longer, the first blow with another weapon is free
	Play.S.feats.won = {}
	var full := Shipyard.cost({"kind": "faering", "fit": "none"}, 2)
	Play.S.feats.won = {"ships": 1}
	var less := Shipyard.cost({"kind": "faering", "fit": "none"}, 2)
	want(less.timber == ceili(full.timber * 0.75) and less.wood == ceili(full.wood * 0.75) and Keels.cost("faering", 2).timber == full.timber, "a ship's part: %s, then %s" % [full, less])
	Play.S.feats.won = {}
	Feats._arm = "a"
	want(not Feats.fresh("b", true) and not Feats.fresh("b", true), "no blow is free before")
	Play.S.feats.won = {"hands": 1}
	want(not Feats.fresh("b", true) and not Feats.fresh("c", false) and Feats.fresh("c", true) and not Feats.fresh("c", true) and not Feats.fresh("b", true), "the first with another is, at somebody, and not again at once")
	# the pieces: each may be laid once it is won, and stands
	for q: Array in [["bedC", "base"], ["prowP", "land"], ["highS", "year"], ["lampP", "pier"], ["taflB", "decor"], ["skullP", "unseen"], ["runeT", "runes"]]:
		Play.S.feats.won.erase(q[1])
		want(not Ch1.may_build(q[0]), q[0] + " not before")
		Play.S.feats.won[q[1]] = 1
		want(Ch1.may_build(q[0]) and Decor.may(q[0]), q[0] + " then")
	var x := 54.0
	for k: String in ["bedC", "prowP", "highS", "lampP", "skullP", "runeT"]:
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
	Play.S.feats.lamp = false
	Play.S.day.t = 11.0

## Saves from before there were any.
func _old() -> void:
	var was: Dictionary = Play.S
	for q: Array in [
			[{"learnt:field:boar": 1, "butchered:boar": 9, "caught:fish": 30, "butchered:deer": 2, "butchered:wolf": 7}, [], {"boar": 9, "deer": 2, "wolf": 7}, "one that had learnt it", {"boar": 1, "wolf": 1}, 1],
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
	# a save of the sixteen: what was won stays, his faster oars and his place on the beasts' ladder too, and what asks for something else now is counted anew
	var d: Dictionary = was.duplicate(true)
	d.feats = {"begun": {"cook": 24, "deer": 80, "stow": 190, "dark": 9, "fish": 11}, "won": {"row": 3, "land": 4, "boar": 9}, "steps": {"boar": 6, "deer": 4, "wolf": 5}}
	d.did = {"slept": 1, "cooked:roastBoar": 24, "caught:fish": 11, "learnt:field:boar": 1, "learnt:field:deer": 1, "learnt:field:wolf": 1, "butchered:boar": 250, "butchered:deer": 80, "butchered:wolf": 120}
	d.fish = {"perch": {"n": 11}}
	d.c1.adze = 1
	d.chest = {}
	d.runes = {}
	Play.start()
	Play.take_over(d)
	UI.quest_news = []
	Quests.look()
	want(Feats.won("land") and Feats.rows() and Ch1.may_build("prowP") and Feats.won("boar") and not Play.S.feats.won.has("row"), "what was won stays: %s" % [Play.S.feats])
	want(Feats.at("deer") == 3 and Feats.have("deer") == 80 and Feats.won("wolf") and Butchery.two("wolf"), "the ladder: deer %d, the wolf won %s" % [Feats.at("deer"), Feats.won("wolf")])
	want(Feats.have("cook") == 1 and Feats.have("fish") == 1 and not Feats.won("stow") and Feats.won("dark"), "counted anew: %s" % [Play.S.feats.begun])
	want(_plaques().is_empty(), "and no plaques: %s" % [_plaques()])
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

func _on_pier() -> Array: return Feats.ticks("pier").filter(func(t: Dictionary) -> bool: return t.on).map(func(t: Dictionary) -> String: return t.id)

## Four lengths of pier, a light, a chest and his boat, and only where they stand together.
func _harbour() -> void:
	_none()
	Build.clear()
	Play.S.boat = null
	var x := 60.0
	var g := Land.height(x, 8.0)
	for i in 3: _piece("pier", x + i * 2.0, g, 8.0)
	want(not "long" in _on_pier(), "three lengths: %s" % [_on_pier()])
	_piece("pier", x + 6.0, g, 8.0)
	want(_on_pier() == ["long"], "four: %s" % [_on_pier()])
	_piece("chest", x + 40.0, g, 8.0)
	want(not "chest" in _on_pier(), "a chest far off is not by it")
	_piece("chest", x + 2.0, g, 12.0)
	_piece("torch", x + 4.0, g, 12.0)
	want(_on_pier().size() == 3 and not Feats.won("pier"), "a chest and a light: %s" % [_on_pier()])
	Play.S.boat = {"x": x, "z": 4.0, "yaw": 0.0}
	Quests.look()
	want(Feats.won("pier") and Ch1.may_build("lampP"), "and his boat: %s" % [_on_pier()])
	Play.S.boat = null
	Build.parts.clear()
	Build.version += 1

## Stood there whether or not it could be laid: only what is counted is looked at.
func _piece(k: String, x: float, y: float, z: float) -> void:
	var p := Build.Piece.new()
	p.k = k
	p.K = Build.KIND[k]
	p.x = x
	p.y = y
	p.z = z
	Build.parts.append(p)
	Build.version += 1

## What a blow is counted as when the beast falls by it, by the real thing: struck, hurt, dead.
func _fights() -> void:
	_none()
	tp(60.0, 4.0, 60.0, 14.0)
	await step(5)
	for q: Array in [[true, {"with": "sword"}, ["felled:unseen", "hand:sword"]], [false, {"with": "great", "above": true}, ["felled:above", "hand:axe"]], [false, {"with": "cross"}, ["hand:bow"]], [false, {"with": "fist"}, []], [false, {}, []]]:
		for k: String in ["felled:unseen", "felled:above", "hand:sword", "hand:axe", "hand:bow"]: Play.S.did.erase(k)
		var b: Foe = Beasts.make("boar", 60.0, 9.0, {"once": true})
		await step(2)
		b.st = "graze" if q[0] else "hunt"
		var o := {"sly": true, "him": true}
		o.merge(q[1])
		b.hurt(999.0, Vector3(60, 0, 8), 1.0, o)
		await step(3)
		var got: Array = ["felled:unseen", "felled:above", "hand:sword", "hand:axe", "hand:bow"].filter(func(k: String) -> bool: return Play.S.did.has(k))
		want(not b.alive and got == q[2], "%s, noticed %s: %s" % [q[1], not q[0], got])
	# the far end of the cave, with a light and without
	want(Cave.hogni().has("x"), "the cave has its far end")
	var q := Cave.hogni()
	Cave.enter()
	await secs(1.0)
	Play.S.did.erase("reached:caveEnd")
	Play.S.feats.won.erase("dark")
	Play.S.torch_on = false
	for lit: bool in [false, true]:
		h().place(Vector3(q.x + 1.5, Cave.height(q.x + 1.5, q.z), q.z), 0.0)
		if lit:
			Play.give("torch", 1, true)
			tap(KEY_T)
		await secs(2.5)
		want(Cave.inside() and h().torch_on == lit and Feats.won("dark") == lit, "at the far end %s: %s" % ["with a light" if lit else "in the dark", Feats.won("dark")])
	Play.S.torch_on = false
	Cave.leave()
	await secs(1.0)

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
	Play.did("felled:unseen")
	await secs(1.2)
	await pic("sign")
	Play.did("butchered:boar", 5)
	await secs(1.4)
	await pic("plaque")
	Play.S.feats.won.merge({"base": 1, "land": 1, "year": 1, "pier": 1, "unseen": 1, "decor": 1, "runes": 1})
	Build.clear()
	var at := _bare(6.5)
	var x := at.x - 7.5
	for k: String in ["skullP", "prowP", "bedC", "highS", "lampP", "runeT"]:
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

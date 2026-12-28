extends Bot
## Every line folk have for a season, the ice, the stars, the deep and the altar of his own, as they are chosen in play (Lorne, LD):   sh tools/play.sh lore_words all C:/folder

var heard := {}     ## line -> how often

func _ask(q: Variant, n := 1) -> void:
	for i in n:
		var w: Array = Ch1.words(q)
		for l in w[0]:
			var s := Ch1._bare(str(l))
			if s.is_empty() or s == "..." or s.contains("{") or s.begins_with("("): say("!! %s says \"%s\"" % [q.n, l])
			heard[s] = heard.get(s, 0) + 1

## Which lines of an id were said, against those that should have been.
func _said(id: String, when: String, should := true) -> void:
	for l in Text.lines(id):
		var s := Ch1._bare(str(l))
		if heard.has(s) != should: say("!! in %s \"%s\" is %s" % [when, s, "never said" if should else "said"])

func play() -> void:
	Play.chapter_one()
	await step(5)
	var all: Array = []
	for id in Village.places.map(func(p): return int(p.i)): all += Folk.of(id).filter(func(q): return not q.n in ["Old Aslak", "Hallveig", "Jorunn", "Gamli", "Eadric"])
	say("folk: %d" % all.size())
	Play.S.c1.merge({"aslak": 4, "blot": 4, "gamli": 2, "jor": 1}, true)
	for l in ["Vigdis", "Mundi", "Nanna"]:
		_ask(Folk.by_name(l), 2)
	_said("line.folk.own", "their first two talks")
	for y in Runes.YEAR:
		heard = {}
		Play.S.season = y
		Play.S.turned = Play.S.day.n
		Play.S.did.erase("seen:shadow")
		for q in all: _ask(q, 60)
		_ask(Folk.by_name("Gamli"), 30)
		var tally := func(id: String) -> int: return Text.lines(id).map(func(l): return heard.get(Ch1._bare(str(l)), 0)).reduce(func(a, b): return a + b, 0)
		say("%s: of the talks %s" % [y, ", ".join(["line.folk.greeting", "line.folk.roles", "line.folk.season", "line.folk.ice", "line.folk.stars", "line.folk.ormr", "rumour.south.town", "rumour.trolls.north"].map(func(id): return "%s %d" % [id.get_slice(".", 2) if id.begins_with("line") else id, tally.call(id)]))])
		for l in Text.file("lines")["line.folk.season"] + Text.file("lines")["line.folk.roles"] + Text.file("lines")["line.folk.greeting"]:
			if not str(l).begins_with("("): continue
			var when: Array = Array(str(l).substr(1, str(l).find(")") - 1).split(" ")).filter(func(w): return w in Runes.YEAR)
			var ok: bool = when.is_empty() or y in when
			if heard.has(Ch1._bare(l)) != ok: say("!! in %s \"%s\" is %s" % [y, l, "never said" if ok else "said"])
		_said("line.folk.ice", y, y == "winter")
		_said("line.fisherman.ice", y, y == "winter")
		_said("rumour.sea.shadows", y, false)
		_said("line.fisherman.shadows", y, false)
		# the season at its end
		Play.S.day.n = int(Play.S.turned) + Runes.LONG
		want(Runes.due(), y + " is at its end")
		_ask(Folk.by_name("Hallveig"))
		heard = {}
		for q in all: _ask(q, 10)
		want(heard.has(Ch1._due("villager")), "it is said: " + Ch1._due("villager"))
	# one has gone under him
	heard = {}
	Play.S.turned = Play.S.day.n
	Play.did("seen:shadow")
	_ask(Folk.by_name("Gamli"))
	want(heard.has(Text.lines("line.fisherman.shadows")[0]), "Gamli speaks of it at once")
	_ask(Folk.by_name("Gamli"), 30)
	for q in all: _ask(q, 40)
	_said("rumour.sea.shadows", "the weeks after")
	_said("line.fisherman.shadows", "the weeks after")
	# at night, clear
	heard = {}
	Play.S.season = "winter"
	Sky3.now.night = 1.0
	Sky3.now.hid = 0.0
	for q in all: _ask(q, 30)
	_said("line.folk.stars", "a clear winter night")
	# Arnor by his boat: the farm burnt, then whole
	Play.S.q = "done"
	Play.S.seen.graves = 2
	for whole in [false, true]:
		if whole:
			Play.S.seen.steading = 1
			var m: Array = Play._words()
			want(m[0] == Text.lines("line.arnor.mended"), "the farm is whole: %s" % [m[0]])
			m[1].call()
		else: Play.S.seen.erase("steading")
		heard = {}
		for i in 12: heard[Play._words()[0][0]] = 1
		var burnt: Array = heard.keys().filter(func(l): return "graves" in l or "Tell them" in l)
		want(heard.size() == 3 and burnt.size() == (0 if whole else 2), "%s: %s" % ["whole" if whole else "burnt", heard.keys()])
	# Arnor at his home, and an altar there
	Play.S.did.erase("talk:arnor:steading")
	Play.S.c1.arnor = 3
	Play.S.season = "autumn"
	Play.S.turned = Play.S.day.n
	var away: Array = Ch1.arnor_words()
	want(away[0] == Text.lines("line.arnor.mended.away"), "he had come over already: %s" % [away[0]])
	away[1].call()
	want(Ch1.arnor_words()[0][0] in Text.lines("line.arnor.home"), "Arnor at home: " + Ch1.arnor_words()[0][0])
	var x: float = h().p.x
	var z: float = h().p.z
	Build.place("claim3", x, h().p.y, z, 0.0)
	Build.place("altarO", x + 4.0, Land.height(x + 4.0, z), z, 0.0)
	var a: Array = Ch1.arnor_words()
	want(a[0][0].begins_with("Thorgunna kept"), "of the altar: " + a[0][0])
	a[1].call()
	Play.S.day.n = int(Play.S.turned) + Runes.LONG
	a = Ch1.arnor_words()
	want(a[0][0] == Ch1._due("arnor"), "the season is due: " + a[0][0])
	a[1].call()
	want(Ch1.arnor_words()[0][0] in Text.lines("line.arnor.home"), "and that is said once")
	# his own blót, with Arnor living beside it
	Play.S.c1.arnor_at = [x + 6.0, z + 4.0]
	Main.it.smith.go("home", {"x": x + 6.0, "z": z + 4.0})
	Play.S.c1.own = {"k": "deer", "x": x + 4.0, "y": Land.height(x + 4.0, z), "z": z, "a": 0.0}
	Runes.hold(Build.pieces.filter(func(p): return p.k == "altarO")[0])
	want(await until(func(): return str(UI.said.get("x", "")).begins_with("Odin's cup"), 6.0), "as the blood falls: %s" % UI.said.get("x"))
	await pic("arnor1", {"dist": 6.0, "pitch": 0.14})
	want(await until(func(): return UI.said.is_empty(), 6.0), "and he is still again")
	want(await until(func(): return str(UI.said.get("x", "")).begins_with("I've seen lightning"), 6.0), "after the lightning: %s" % UI.said.get("x"))
	await pic("arnor2", {"dist": 6.0, "pitch": 0.14})

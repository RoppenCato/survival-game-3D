extends Bot
## Which world a new game is given, and that a game keeps the one it has (src/worlds.gd):   sh tools/run.sh bot=worlds_test      With world=7 the words and the places of that world are looked at too.

func play() -> void:
	var S := ["", "7", "12", "31"]
	var seen := {}
	for i in 200: seen[Worlds.pick(S, [], [""])] = 1
	want(not seen.has("") and seen.size() == 3, "whoever has had the first one gets another: %s" % [seen.keys()])
	want(Worlds.pick(S, ["7", "31"], [""]) == "12", "none that another game has")
	want(Worlds.pick(S, [], ["7", "", "31", "12"]) == "7", "when all have been had, the one longest ago")
	want(Worlds.pick(S, ["7"], ["7", "", "31", "12"]) == "", "and not that either if another game has it")
	want(Worlds.pick([""], [""], [""]) == "", "with no stock the one that has always stood")
	want(Worlds.there("") and not Worlds.there("no such"), "whether a world is there")
	want(Worlds.stock().all(Worlds.there), "the stock: %s" % [Worlds.stock()])
	want(Play.S.world == Waters.world, "the game knows its world: \"%s\"" % Play.S.world)
	# a game begun anew, and copies of what was there (Robin, 2027-01-01)
	if want(not Play.keep, "nothing here touches his own saves"):
		Play.trial = true
		for f: String in DirAccess.get_files_at(Play.kept()): if f.begins_with("run%d_" % OS.get_process_id()): DirAccess.remove_absolute(Play.kept() + f)
		Play.slot = 3
		var mine := func() -> Array: return Array(DirAccess.get_files_at(Play.kept())).filter(func(f: String) -> bool: return f.begins_with("run%d_3_" % OS.get_process_id()))
		Play.S.name = "Torvald"
		Play.save()
		Play.keep_copy(3)
		Play.keep_copy(3)
		want(mine.call().size() == 1, "one copy, and not another of the same: %s" % [mine.call()])
		await secs(1.2)
		var t := Time.get_ticks_msec()
		while Time.get_ticks_msec() - t < 1200: await step()
		Play.S.name = "Torvald the Second"
		Play.save()
		Play.forget(3)
		want(Play.read(3) == null and mine.call().size() == 2, "thrown away it is still kept: %s" % [mine.call()])
		var d: Variant = str_to_var(FileAccess.get_file_as_string(Play.kept() + str(mine.call()[-1])))
		want(d is Dictionary and d.name == "Torvald the Second", "and can be read")
		for f: String in mine.call(): DirAccess.remove_absolute(Play.kept() + f)
	# the words
	var raw := 0
	for f: String in ["quests", "life", "lines", "tasks", "ui", "book", "households"]:
		var t := JSON.stringify(Text.file(f))
		if t.contains("{way:"): want(false, f + " has a way that was not filled in")
		if Waters.world:
			for k: String in Spots.KNOWN: if Spots.KNOWN[k] != Spots.name_(k) and not Spots.name_(k).contains(Spots.KNOWN[k]) and not Spots.KNOWN[k] in Spots._all().names.values() and t.contains(Spots.KNOWN[k]): raw += 1
	want(raw == 0, "no place has a name of another world in the texts")
	for k: String in Spots.KNOWN: want(Spots.name_(k) != "", k + " has a name: " + Spots.name_(k))
	for p: Dictionary in Village.places: want(p.name == Spots.name_(Spots.VILLAGE[int(p.i)]), "village %d is called %s everywhere" % [p.i, p.name])
	for k: String in ["jetty", "yard", "reeds", "reeds_from", "guest", "second"]: want(Spots.at(k).length() < 4000.0, "%s is at %s" % [k, Spots.at(k)])
	for q: Dictionary in Ch1.CLUES: say("%s: %s" % [q.id, Text.lines(q.t, {"place": Text.file("ui").get("where." + q.id, "the islands")})[q.get("i", 0)]])
	for q: Dictionary in Quests.all(): if Text.file("quests").quests.has(q) and str(q.get("hints")).contains(" lies ") or q.id in ["quest.elm-bow", "quest.fish", "quest.saltvik", "quest.aslak.brother"]: say("%s: %s" % [q.id, q.get("hints", [""])[0]])

extends "res://tests/play1.gd"
## A save from anywhere, a player's own for one, loaded in this version as a copy and gone about in; the file itself is only read:   sh tools/run.sh bot=any_save file=C:/copy/1.save out=C:/folder

static var leg := 0
static var was := {}

func play() -> void:
	leg += 1
	if leg == 1:
		var from := FileAccess.get_file_as_string(String(main.args.get("file", "")))
		want(from != "", "there is a save to read")
		if from == "": return
		Play.trial = true
		DirAccess.make_dir_recursive_absolute(Play.folder())
		var f := FileAccess.open(Play.path(Play.slot), FileAccess.WRITE)
		f.store_string(from)
		f.close()
		was = str_to_var(from)
		main.load_game(Play.slot)
		return
	await secs(3.0)
	want(Play.S.q == was.q and int(Play.S.day.n) == int(was.day.n) and Play.S.name == was.name, "it is that game: %s, day %d" % [Play.S.q, Play.S.day.n])
	var had := 0
	var kept := 0
	for i in was.slots.size():
		if was.slots[i] == null: continue
		had += 1
		if Play.S.slots[i] and Play.S.slots[i].it == was.slots[i].it: kept += 1
	want(kept == had, "%d of the %d things in his bag" % [kept, had])
	want(Play.S.built.size() == was.get("built", []).size(), "%d pieces he built" % Play.S.built.size())
	if leg == 2:
		await pic("loaded")
		for q: String in Play.S.quests: say("%s: %s" % [q, Play.S.quests[q]])
		await secs(20.0)
		Play.save()
		main.load_game(Play.slot)
	else: Play.forget(Play.slot)

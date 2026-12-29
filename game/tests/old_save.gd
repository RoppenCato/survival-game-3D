extends Bot
## A save from before, a COPY of it, opened in the game of today: is everything there that he had, does every board open, and is it the same after it is written and opened again?
##   GODOT="--fixed-fps 60" sh tools/run.sh bot=old_save save=C:/a/copy.save out=C:/folder         (W=3440 H=1440 for pictures at full size)

static var leg := 0
static var old := {}
static var then := {}

func play() -> void:
	leg += 1
	if leg == 1:
		old = str_to_var(FileAccess.get_file_as_string(main.args.save))
		Play.trial = true
		DirAccess.make_dir_recursive_absolute(Play.folder())
		var f := FileAccess.open(Play.path(74), FileAccess.WRITE)
		f.store_string(FileAccess.get_file_as_string(main.args.save))
		f.close()
		main.load_game(74)
		return
	await secs(2.0)
	if leg == 2:
		_same(_owned(old), _owned(Play.S), "opened")
		say("runes %s, active %s; quests tracked %s; pouches %s" % [Play.S.runes.keys(), Play.S.get("rune_on", []), Play.S.get("track", []), Play.S.bags])
		say("achievements: %s" % [Feats.all().filter(func(q: Dictionary) -> bool: return Feats.won(q.id)).map(func(q: Dictionary) -> String: return q.id)])
		await pic("he")
		await pic("face", {"dist": 2.4, "pitch": 0.0, "yaw": PI})
		for p: Array in [["bag", "Gear"], ["bag", "Craft"], ["bag", "Runes"], ["book", "quests"], ["book", "people"], ["book", "places"], ["book", "beasts"], ["book", "feats"], ["map"], ["menu"]]:
			UI.shut(true)
			await step(4)
			if p[0] == "book": UI.open("book", p[1])
			else: UI.open(p[0])
			if p[0] == "bag": UI.it.panels.bag.turn_to(p[1])
			await secs(1.0)
			want(UI.is_open() == p[0], "%s opens" % " ".join(p))
			await pic("_".join(p))
		UI.shut(true)
		then = _owned(Play.S)
		Play.save()
		main.load_game(74)
		return
	_same(then, _owned(Play.S), "written and opened again")
	Play.forget(74)

## How many he has of each thing, wherever it lies.
static func _owned(d: Dictionary) -> Dictionary:
	var n := {}
	var heap := func(L: Array) -> void: for s: Variant in L: if s: n[s.it] = n.get(s.it, 0) + s.get("n", 1)
	heap.call(d.slots)
	for k: String in d.get("chest", {}): heap.call(d.chest[k])
	for k: Variant in d.get("bags", []): if k: n[k] = n.get(k, 0) + 1
	for k: String in d.gear: if d.gear[k]: n[d.gear[k]] = n.get(d.gear[k], 0) + 1
	n["arrows"] = d.get("arrows", 0)
	n["pieces built"] = d.built.size()
	return n

func _same(a: Dictionary, b: Dictionary, when: String) -> void:
	for k: Variant in a: want(b.get(k, 0) == a[k], "%s: %s, %d of %d" % [when, k, b.get(k, 0), a[k]])
	for k: Variant in b: if not a.has(k): say("%s: new to him: %s, %d" % [when, k, b[k]])

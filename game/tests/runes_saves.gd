extends Bot
## Saves from before the runes were made anew: opened as any save is, with the runes in it where they belong.   sh tools/run.sh bot=runes_saves out=C:/folder

## [what it is, runes, lib, bound, what must be active, how many he has at the least]
const SAVES := [
	["many", ["ar", "strong"], ["bloodlust", "catFoot", "hunterStride", "sugar", "keenEye", "thor", "stoneGuard"], {"hand": "bloodlust", "foot": "hunterStride", "heavy": "thor"}, ["bloodlust", "catFoot", "height"], 9],
	["all there were", ["ar", "strong", "axeback"], ["thor", "stoneBiter", "whirl", "reaper", "hawk", "ram", "cast", "hook", "cry", "hare", "raven", "seal", "shadow", "goat", "north", "rain", "pin", "homing", "fire", "line", "height", "running", "tooth", "bloodlust", "landing", "hunterStride",
		"catFoot", "ull", "tracker", "sight", "archer", "keenEye", "sugar", "einherjar", "grudge", "stoneGuard", "bloodDebt"], {"dash": "north", "shot": "homing"}, ["raven", "pin"], 16],
	["one alone", [], ["keenEye"], {"eye": "keenEye"}, ["keenEye"], 1],
	["none", [], [], {}, [], 0],
	["one nobody knows, and one awake that is not in the list", ["ar"], ["catFoot", "goneRune"], {"foot": "catFoot", "heart": "bloodDebt", "eye": "goneRune"}, ["catFoot", "ar"], 3]]

static var leg := -1

func play() -> void:
	if leg >= 0: await _look(SAVES[leg])
	leg += 1
	if leg >= SAVES.size():
		Play.forget(Play.slot)
		return
	Play.trial = true
	Play.slot = 73
	DirAccess.make_dir_recursive_absolute(Play.folder())
	var q: Array = SAVES[leg]
	var d := Play.fresh()
	for k in ["rune_on", "rune_wait", "water", "places", "here", "hird", "raids"]: d.erase(k)      # as it was written then
	d.merge({"name": "Trial", "q": "done", "runes": {}, "lib": {}, "used": {"thor": 40}, "blood": {"heavy": 0.5}, "season": "autumn", "turned": 9, "day": {"n": 12, "t": 10.0}, "p": [-3.0, Land.height(-3.0, 36.0), 36.0, 0.0], "bound": q[3].duplicate(),
		"built": [["altarO", -3.0, Land.height(-3.0, 42.0), 42.0, 0.0]]}, true)
	for id: String in q[1]: d.runes[id] = 1
	for id: String in q[2]: d.lib[id] = 1
	var f := FileAccess.open(Play.path(Play.slot), FileAccess.WRITE)
	f.store_string(var_to_str(d))
	f.close()
	main.load_game(Play.slot)

func _look(q: Array) -> void:
	await secs(2.5)
	say("== " + q[0])
	want(Play.S.name == "Trial" and Play.S.day.n == 12, "it is opened")
	want(Play.S.runes.size() >= q[5] and Play.S.runes.keys().all(func(id: String) -> bool: return Runes.DEF.has(id)), "he has %d: %s" % [Play.S.runes.size(), Play.S.runes.keys()])
	want(q[1].all(func(id: String) -> bool: return Runes.has(id)), "what was given him is his yet")
	want(q[4].all(func(id: String) -> bool: return Runes.on(id)) and Play.S.rune_on.size() == mini(Runes.MOST, Play.S.runes.size()), "active: %s" % [Play.S.rune_on])
	want(Runes._shelf.size() == Play.S.runes.size(), "so many stones behind his altar: %d" % Runes._shelf.size())
	want(not Play.S.has("lib") and not Play.S.has("bound") and not Play.S.has("used") and not Play.S.has("blood"), "nothing of the old is dragged along")
	if Play.S.runes.size():
		tap(KEY_TAB)
		await secs(0.4)
		want(await press_on("Runes"), "they have their flap")
		await secs(0.4)
		await pic("save%d" % leg)
		UI.shut()
	# he goes about with them, strikes and saves
	await secs(1.0)
	Fight.press(true)
	Fight.press(false)
	await secs(1.0)
	Play.save()
	var again: Variant = Play.read(Play.slot)
	want(again is Dictionary and again.runes == Play.S.runes and again.rune_on == Play.S.rune_on, "and it is kept again")

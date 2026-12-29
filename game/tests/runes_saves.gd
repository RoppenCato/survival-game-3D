extends Bot
## Saves from before the runes were made anew: opened as any save is, with the runes in it where they belong.   sh tools/run.sh bot=runes_saves out=C:/folder

const OLD := ["bloodlust", "catFoot", "hunterStride", "sugar", "keenEye", "bloodDebt", "stoneGuard"]      # all there were until 2026-12-29
## [what it is, lib, bound, what must be awake]
const SAVES := [
	["all seven", ["bloodlust", "catFoot", "hunterStride", "sugar", "keenEye", "bloodDebt", "stoneGuard"], {"hand": "bloodlust", "foot": "hunterStride", "eye": "sugar", "heart": "stoneGuard"}, ["bloodlust", "hunterStride", "sugar", "stoneGuard"]],
	["one alone", ["keenEye"], {"eye": "keenEye"}, ["keenEye"]],
	["none", [], {}, []],
	["one nobody knows, and one awake that is not in the list", ["catFoot", "goneRune"], {"foot": "catFoot", "heart": "bloodDebt", "eye": "goneRune"}, ["catFoot", "bloodDebt"]]]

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
	for k in ["used", "blood", "water", "places", "here", "hird", "raids"]: d.erase(k)      # as it was written then
	d.merge({"name": "Trial", "q": "done", "runes": {"ar": 1, "strong": 1}, "season": "autumn", "turned": 9, "day": {"n": 12, "t": 10.0}, "p": [-3.0, Land.height(-3.0, 36.0), 36.0, 0.0], "bound": q[2].duplicate(),
		"built": [["altarO", -3.0, Land.height(-3.0, 42.0), 42.0, 0.0]]}, true)
	for id: String in q[1]: d.lib[id] = 1
	var f := FileAccess.open(Play.path(Play.slot), FileAccess.WRITE)
	f.store_string(var_to_str(d))
	f.close()
	main.load_game(Play.slot)

func _look(q: Array) -> void:
	await secs(2.5)
	say("== " + q[0])
	want(Play.S.name == "Trial" and Play.S.day.n == 12, "it is opened")
	var kept: Array = q[1].filter(func(id: String) -> bool: return id in OLD)
	want(kept.all(func(id: String) -> bool: return Runes.has(id)), "none of his is lost: %s" % [Play.S.lib.keys()])
	want(Play.S.lib.keys().all(func(id: String) -> bool: return Runes.DEF.has(id)), "and none stands there that is not a rune")
	want(q[3].all(func(id: String) -> bool: return Runes.on(id)), "what was awake is awake: %s" % [Play.S.bound])
	want(Play.S.runes.has("ar") and Play.S.runes.has("strong"), "Ár and Bear strength too")
	want(Runes._shelf.size() == Play.S.lib.size(), "so many stones behind his altar: %d" % Runes._shelf.size())
	if Play.S.lib.size():
		UI.open("runes", "wake")
		await secs(0.6)
		await pic("save%d" % leg)
		UI.shut()
	# he goes about with them, strikes and saves
	await secs(1.0)
	Fight.press(true)
	Fight.press(false)
	await secs(1.0)
	Play.save()
	var again: Variant = Play.read(Play.slot)
	want(again is Dictionary and again.lib == Play.S.lib and again.bound == Play.S.bound, "and it is kept again")

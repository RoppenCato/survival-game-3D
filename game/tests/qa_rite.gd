extends Bot
## The blót at his own altar, broken off in every way (Terry, QA): he falls, sleeps, loads or goes away in the middle; the beast that would not do; the whole year round.
##   sh tools/run.sh bot=qa_rite only=fall,sleep,... out=C:/folder

const PARTS := ["fall", "sleep", "away", "struck", "all", "poor", "beasts", "year", "load", "load_after"]

static var _leg := ""
static var _done := {}

func play() -> void:
	var parts: PackedStringArray = main.args.get("only", ",".join(PARTS)).split(",")
	if _leg:
		Play.trial = false
		var l := _leg
		_leg = ""
		await call("_%s_after" % l)
	for p in parts:
		if _done.has(p) or p == "load_after": continue
		_done[p] = 1
		say("== " + p)
		await _afresh()
		await call("_" + p)
		if _leg: return

func _afresh() -> void:
	main.building(false)
	UI.shut()
	Play.hush()
	if Fight.carrying(): Fight.set_down()
	Fight.calm(true)
	for b in Beasts.list.duplicate(): if b.once and b != Ch1.old_man(): Beasts.gone(b)
	Rite.stop()
	Build.clear()
	Play.S = Play.fresh()
	Play.S.q = "done"
	Quests.skip_chapter(0)
	Play.S.seen.woke = 1
	Play.S.seen.bench = 1
	Play.S.c1 = {"blot": 4, "aslak": 3, "v0": 1}
	Play.S.day = {"n": 20, "t": 15.0}
	Runes.start()
	Lying.start()
	h().down = false
	h().fixed = null
	h().one = {}
	Play.wear()
	await tp(-3, 36, -3, 44)
	await secs(0.5)

var _a: Dictionary

func _altar_up() -> void:
	var x: float = h().p.x
	var z: float = h().p.z + 6.0
	Build.place("altarO", x, Land.height(x, z), z, 0.0)
	Build.place("hearth", x + 3.0, Land.height(x + 3.0, z), z, 0.0)
	_a = Build.pieces.filter(func(q): return q.k == "altarO")[0]
	await step(3)

func _offer(kind := "deer") -> void:
	await _altar_up()
	if kind in ["bear", "troll"]:      # nobody carries one of those: its heart is laid there
		Play.give(kind + "Heart")
		await tp(_a.x, _a.z - 2.0, _a.x, _a.z)
		if not await use("Lay the heart on the altar"): say("!! no heart to lay: " + label())
		await idle()
		await secs(0.5)
		return
	var b := Beasts.make(kind, h().p.x + 1.4, h().p.z, {"once": true})
	b.hurt(999.0, h().p, 0.2)
	await secs(3.0)
	await tp(b.p.x, b.p.z + 1.2, b.p.x, b.p.z)
	await use("Take it up")
	await idle()
	await tp(_a.x, _a.z - 2.0, _a.x, _a.z)
	if not await use("Lay it on the altar"): say("!! not laid on the stones: " + label())
	await secs(0.5)

## Up to where the three stones stand.
func _begin() -> void:
	await _offer()
	if not await use("Hold the blót"): say("!! no blót to hold: " + label())
	await stones_up()
	want(Runes.riting() and Rite.up.size() == 3, "three stones stand: %s" % [Rite.up.map(func(q): return q.id)])

func _take_one() -> bool:
	var q: Rite.Stone = Rite.up[Rite.up.size() - 1]
	await tp(q.at.x + 0.6, q.at.z + 1.2, q.at.x, q.at.z)
	var ok := await use("Take ")
	if not ok: say("!! nothing to take but " + label())
	return ok

func _whole() -> void:
	want(await _take_one(), "he takes one")
	await rite_over()
	want(not Runes.riting() and main.gale < 0.01, "the storm is over: riting %s, storm %.2f" % [Runes.riting(), main.gale])
	want(Play.S.lib.size() == 1 and Play.S.c1.get("due") == 1, "a rune is his, and the season is to turn")
	Play.new_day(null)
	await secs(1.0)
	want(Play.S.season == "autumn", "and turns: " + Play.S.season)

func _fall() -> void:
	await _begin()
	Play.S.bed = {"x": 60.0, "y": Land.height(60, 4), "z": 4.0}
	Play.S.hp = 0.0
	Play.die()
	await secs(7.0)
	want(not h().down, "fallen in the middle he wakes: storm %.2f, riting %s" % [main.gale, Runes.riting()])
	await tp(_a.x, _a.z + 4.0, _a.x, _a.z)
	await _whole()

func _sleep() -> void:
	await _begin()
	var x: float = _a.x - 6.0
	var z: float = _a.z
	Build.place("bed", x, Land.height(x, z), z, 0.0)
	Play.sleep(Build.pieces.filter(func(q): return q.k == "bed")[0].merged({"y": Land.height(x, z)}, true))
	await secs(6.0)
	want(Play.S.season == "summer" and Runes.riting(), "slept away from it nothing is lost: %s, riting %s" % [Play.S.season, Runes.riting()])
	await _whole()

func _away() -> void:
	await _begin()
	await tp(60, 4)
	await secs(20.0)
	want(Runes.riting(), "the stones wait for him")
	want(main.gale < 0.01 and not Ch1.riting(), "but the storm and its hush stay there: storm %.2f" % main.gale)
	var q = Folk.by_name("Hallveig")
	Play.S.day.t = 11.0
	await tp(q.x + 1.0, q.z + 1.0, q.x, q.z)
	await secs(3.0)
	await tp(q.x + sin(q.yaw) * 1.4, q.z + cos(q.yaw) * 1.4, q.x, q.z)
	await secs(0.4)
	want(label() == "Talk", "and in the village they speak with him: " + label())
	await tp(_a.x, _a.z + 4.0, _a.x, _a.z)
	await _whole()

func _struck() -> void:
	await _begin()
	var q: Rite.Stone = Rite.up[0]
	await tp(q.at.x + 0.6, q.at.z + 1.2, q.at.x, q.at.z)
	var w := Beasts.make("wolf", h().p.x + 1.0, h().p.z + 1.0, {"once": true})
	w.dummy = true
	await use("Take ")
	await secs(0.1)
	Fight.struck(3.0, w, {})
	await rite_over()
	want(Play.S.lib.size() == 1 and not Runes.riting(), "struck as he takes it, it is his")
	Beasts.gone(w)

func _all() -> void:
	for id in Runes.DEF: Play.S.lib[id] = 1
	await _offer()
	want(await use("Hold the blót"), "with every rune his the blót can be held")
	await until(func(): return Runes.riting(), 5.0)
	await rite_over()
	want(not Runes.riting() and Play.S.c1.get("due") == 1 and main.gale < 0.01, "and turns the season: riting %s, due %s, storm %.2f" % [Runes.riting(), Play.S.c1.get("due"), main.gale])

func _poor() -> void:
	Play.S.day.n = 3
	await _offer()
	want(not Play.S.c1.has("own") and Fight.carrying() != null, "too early he keeps the beast on his shoulders")

## Every beast calls up its own strength; what the scene hands over is his, awake in its place, stands behind the altar, and does what it does in the ring.
func _beasts() -> void:
	for kind: String in ["boar", "deer", "wolf", "bear", "troll"]:
		await _afresh()
		await _offer(kind)
		want(Play.S.c1.has("own") and Play.S.c1.own.k == kind, "a %s lies on his altar" % kind)
		if not await use("Hold the blót"): say("!! no blót to hold: " + label())
		await stones_up()
		var how: String = Runes.how_strong(kind)
		want(Rite.up.size() == 3 and Rite.up.all(func(q: Rite.Stone) -> bool: return Runes.DEF.has(q.id) and Runes.DEF[q.id].how == how), "it calls up three %s ones: %s" % [how, Rite.up.map(func(q: Rite.Stone) -> String: return q.id)])
		await pic("beast_" + kind)
		var id: String = Rite.up[Rite.up.size() - 1].id
		want(await _take_one(), "he takes %s" % Runes.called(id))
		await rite_over()
		want(Play.S.lib.keys() == [id] and Runes.on(id), "and it is his, awake as his %s" % Runes.PLACE[Runes.DEF[id].slot].to_lower())
		await secs(2.0)
		want(Runes._shelf.size() == 1 and Runes._shelf[0][0] == id, "its stone stands behind the altar")

## Four blóts, a year round: the season follows, and the sixth day after each it waits for him.
func _year() -> void:
	for s in ["autumn", "winter", "spring", "summer"]:
		Build.clear()
		await tp(-3, 36, -3, 44)
		await _offer()
		if not await use("Hold the blót"): say("!! no blót to hold: " + label())
		await stones_up()
		if Rite.up.is_empty():
			say("!! no stones in the %s's blót" % s)
			return
		await _take_one()
		await rite_over()
		Play.new_day(null)
		await secs(14.0)
		want(Play.S.season == s and Sky3.season == s, "it is %s: health %.0f, runes %d, day %d" % [s, Play.S.hp, Play.S.lib.size(), Play.S.day.n])
		want(not Runes.due(), "and the next is not at its end yet")
		Play.S.day.n += 6
		want(Runes.due(), "but six days on it is")

func _load() -> void:
	await _begin()
	Play.trial = true
	Play.slot = 71
	Play.save()
	_leg = "load"
	Main.pending = {"slot": 71}
	get_tree().reload_current_scene()

func _load_after() -> void:
	await secs(2.0)
	_a = Build.pieces.filter(func(q): return q.k == "altarO")[0]
	want(Play.S.c1.has("own") and main.gale < 0.01, "the beast lies on the stones, and there is no storm")
	await tp(_a.x, _a.z - 2.0, _a.x, _a.z)
	want(await use("Hold the blót"), "and it can be held again: " + label())
	await stones_up()
	await _whole()

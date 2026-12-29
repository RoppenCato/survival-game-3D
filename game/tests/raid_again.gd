extends RaidBot
## Raid after raid from the board, as one does who tries them: "Again", "Another", another place, the start screen; nothing of the last one is left in the next.
##   GODOT="--fixed-fps 60" sh tools/run.sh ground=raid place=alderholt crew=3 bot=raid_again out=C:/folder
static var part := 0
static var there: Array = []
func _init() -> void: lean = false

func _count() -> Array: return [Raid.men.size(), RaidLoot.great.size(), RaidLoot.chests.size() > 0, Data.home().rooms.size(), Village.doors.size(), Raid.beasts.size(), Fellow.crew.size()]

func play() -> void:
	part += 1
	if part == 1: there = _count()
	say("raid %d at %s: %s" % [part, Raid.here, str(_count())])
	match part:
		1, 2, 3:
			want(_count() == there, "it stands as the first time: %s" % str(_count()))
			want(Fellow.crew.all(func(f: Fellow) -> bool: return f.mood == "well") and Raid.fallen.is_empty() and Raid.roused < 0.0, "nobody is roused, nobody lies there")
			await _raids(part)
			await _to("Again" if part < 3 else "Raid anew")
		_:
			want(Raid.here == "torgnes" and Fellow.crew.size() == 3, "another place, the same men: %s" % Raid.here)

## So many of them fall, something is taken home, one of his men is left lying the second time.
func _raids(n: int) -> void:
	await secs(1.0)
	for m: RaidMen in Raid.fighters().slice(0, n): m.b.hurt(999.0, h().p, 1.0, {})
	if n == 2: Fellow.crew[0].b.hurt(999.0, h().p, 1.0, {})
	await secs(2.0)
	RaidLoot.stowed(RaidLoot.great[0])
	if n == 3: RaidLoot.great[1].ash = true
	tp(RaidLoot.ship.at.x, RaidLoot.ship.at.z)
	await secs(0.5)
	say("E: " + label())
	want(await use("Sail"), "he sails")
	await secs(1.5)
	UI.open("raid")      # by itself it does not come up before a player of script
	await step(30)
	want(UiRaid.went, "the board tells how it went: %s" % str(Raid.last))
	await pic("went%d" % n)
	if n == 3:
		await press_on("Another")
		await secs(1.0)
		want(not UiRaid.went, "and then all is there to be chosen")
		await pic("another")
		RaidGround.O.place = "torgnes"

func _to(what: String) -> void:
	await press_on(what)
	await secs(6.0)
	want(false, "something comes of " + what)

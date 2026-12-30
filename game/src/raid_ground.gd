class_name RaidGround
## A raid tried from the start screen ("The raids"): one of the guarded places as it stands in its own water, at the hour, in the weather and with the crew that are chosen on the board (src/ui/raid.gd). Nothing of
## it is kept. From the command line: ground=raid place=skarvey hour=23 sky=fog by=sea crew=3 arms=axe wear=mail hard=hard. The place itself: src/raid_site.gd.

const BOARD := "raid"
const WATER := "south"

## What is chosen on the board. crew: the ids of those who go with him; kit: how they are armed (Fellow.kind_of); arms: what he has with him, the first in his hand.
static var O := {"place": "skarvey", "hour": 13.0, "sky": "clear", "by": "sea", "crew": [], "kit": "own", "arms": ["ironSword", "raidAxe", "elmBow", "torch", "hookRope"], "shield": true, "wear": "leather", "hard": "game"}
static var _told := false

static func begin() -> void:
	if not _told:      # the command line counts once; after that the board does
		_told = true
		for k: String in ["place", "hour", "sky", "by", "crew", "kit", "arms", "wear", "hard"]:
			if not Main.it.args.has(k): continue
			var v: String = str(Main.it.args[k])
			match k:
				"hour": O.hour = float(v)
				"crew": O.crew = everybody().slice(0, int(v))
				"arms":
					O.arms = [ARMS.get(v, ARMS.sword)[0]] + ["raidAxe", "elmBow", "torch", "ironSword"].filter(func(it: String) -> bool: return it != ARMS.get(v, ARMS.sword)[0]).slice(0, 3) + [Hook.THING]
					O.shield = ARMS.get(v, ARMS.sword)[1]
				_: O[k] = v
	lay()
	if UiRaid.fresh and not Main.it.args.has("bot") and not Main.it.args.has("looks") and not Main.it.args.has("play"): UI.open(BOARD)

## The twelve who may go with him, as Lorne, LD has them.
static func everybody() -> Array: return Text.file("waters").get("fellows", []).map(func(q: Dictionary) -> String: return q.id)

## The place as it is chosen, from the beginning, in the world that stands.
static func lay() -> void:
	Play.S = Play.fresh()
	Play.S.water = Waters.now
	Play.S.season = "summer"
	Play.S.seen = {"woke": 1, "bench": 1, "keyTab": 1, "graves": 1}
	_arm()
	Play.S.day.t = float(O.hour)
	Grounds.empty()
	Weather.set_kind(O.sky)
	Raid.start()
	var t0 := Time.get_ticks_msec()
	RaidSite.open(O.place)
	if Main.it.args.has("bot"): print("the ground of %s: %d ms" % [O.place, Time.get_ticks_msec() - t0])
	_moor()
	var P := RaidSite.P
	var at := RaidSite._floor(P.back[0], P.back[1])
	var yaw: float = P.back[2]
	if O.by == "sea":
		yaw = P.land[2]
		var p := RaidSite._free(Vector2(RaidLoot.ship.at.x + sin(yaw) * 4.5, RaidLoot.ship.at.z + cos(yaw) * 4.5), 5.0)
		at = Vector3(p.x, Land.height(p.x, p.y), p.y)
	Main.it.hero.place(at, yaw)
	Main.it.view.yaw = yaw
	Main.it.view.y = NAN
	_crew(at, yaw)
	Play.wear()
	UI.dirty()

## What he has with him, as it is chosen. From the command line a word stands for a weapon and whether he has a shield with it.
const ARMS := {"sword": ["ironSword", true], "axe": ["raidAxe", true], "spear": ["raidSpear", true], "dane": ["daneAxe", false], "bow": ["elmBow", false], "knife": ["seax", false]}

static func _arm() -> void:
	Play.S.gear = Arena.WEAR.get(O.wear, Arena.WEAR.leather).duplicate()
	if O.shield: Play.S.gear.shield = "shield"
	for i in O.arms.size(): Play.S.slots[i] = {"it": O.arms[i], "n": 4 if O.arms[i] == "throwAxe" else 1}
	Play.S.slots[O.arms.size()] = {"it": "venison", "n": 3}      # a dog takes a bite of it
	Play.S.gear.quiver = "quiver"
	Play.S.flints = 40
	Meals.fed()
	Play.S.hp = Play.max_hp()
	Play.S.st = Play.max_st()

## Those who go with him.
static func _crew(at: Vector3, yaw: float) -> void:
	for i in O.crew.size():
		var a: float = yaw + PI + (i - (O.crew.size() - 1) / 2.0) * 0.5
		var p := RaidSite._free(Vector2(at.x + sin(a) * (2.2 + i % 2), at.z + cos(a) * (2.2 + i % 2)), 7.0)
		Fellow.come(O.crew[i], p.x, p.y, {"kind": Fellow.kind_of(Hird.about(O.crew[i]), O.kit, i)}).b.yaw = yaw

## The chosen place, or the same one again.
static func go() -> void:
	UI.leave_for(func() -> void: Main.it.ground("raid"))

## His ship lies with her stem on the sand where the shore runs, straight out from the landing. The larger the crew the place is meant for, the larger she is.
static var _ship: Vessel
static func _moor() -> void:
	var P := RaidSite.P
	var a: float = P.land[2] + PI      # out to sea
	var out := Vector2(sin(a), cos(a))
	var p := RaidSite._w(P.land)
	for i in 200:
		if Land.height(p.x, p.y) < 0.12: break
		p += out * 0.25
	var on := RaidSite._free(p - out * 1.8, 6.0)
	RaidLoot.ship = {"at": Vector3(on.x, Land.height(on.x, on.y), on.y), "r": 5.0}
	if is_instance_valid(_ship): _ship.queue_free()
	_ship = Vessel.of("faering" if int(P.fits) == 0 else "karve" if int(P.fits) < 5 else "snekke")
	Main.it.add_child(_ship)
	_ship.lay(9.0)
	_ship.rig(0.0, 0.0, 0.0, 0.0)
	var half: float = _ship.M.L / 2.0
	_ship.position = Vector3(p.x + out.x * (half - 0.6), 0.0, p.y + out.y * (half - 0.6))
	_ship.rotation.y = P.land[2]

## The raid is over: the board, with how it went.
static func closed() -> void:
	UiRaid.fresh = true
	UiRaid.went = true
	if not Main.it.args.has("bot"): UI.open(BOARD)

static func tick(dt: float) -> void:
	if is_instance_valid(_ship):
		_ship.tick(dt, _ship.position.distance_to(Main.it.hero.p))
		_ship.position.y = 0.03 * sin(Raid.clock * 1.1)

static func over() -> void: pass

extends RaidBot
## His runes in a raid, among fellows and the unarmed, and aboard a ship and a boat.   sh tools/run.sh ground=raid place=skarvik hour=12 crew=3 bot=runes_afield
## The whole game is stepped here, sixty to the second.
const S := 1.0 / 60.0

func step(n := 1) -> void:
	for i in n:
		main.step(S)
		secs_played += S
		_n += 1
		if _n % 60 == 0: await get_tree().process_frame

func secs(s: float) -> void: await step(roundi(s / S))

func _has(ids: Array) -> void:
	Play.S.runes = {}
	Play.S.rune_on = []
	Play.S.rune_wait = {}
	for id: String in ids: Runes.learn(id)

func _from(b: Foe) -> float: return Vector2(b.p.x - h().p.x, b.p.z - h().p.z).length()

func _push() -> void:
	Fight.guard(true)
	await step(14)
	Fight.press(true)
	Fight.press(false)
	await step(20)
	Fight.guard(false)

## They stand round him, and know of him.
func _round(l: Array, far: float) -> void:
	for i in l.size():
		var a := TAU * i / l.size() + 0.3
		var b: Foe = l[i].b
		b.p = Vector3(h().p.x + sin(a) * far, Land.height(h().p.x + sin(a) * far, h().p.z + cos(a) * far), h().p.z + cos(a) * far)
	await step(4)

func play() -> void:
	if main.args.get("only", "") == "boat":
		await _boat()
		return
	await secs(0.5)
	await go(g.x - 14.0, g.y + 46.0, 1.0)
	await secs(2.0)
	Play.S.gear.shield = "shield"
	Play.wear()
	var them: Array = Raid.fighters()
	var ours: Array = Fellow.standing()
	want(them.size() >= 3 and ours.size() == 3, "%d of them, %d of his" % [them.size(), ours.size()])
	# the War-cry
	_has(["cry", "stoneGuard", "height"])
	await _round(them, 2.6)
	var at := ours.map(func(f: Fellow) -> Vector3: return f.b.p)
	await _push()
	var gave := them.filter(func(m: RaidMen) -> bool: return RuneCombat.holds(m.b, "afraid") > 0.0)
	want(gave.size() == them.size(), "the War-cry: all of them give way: %d of %d" % [gave.size(), them.size()])
	want(ours.all(func(f: Fellow) -> bool: return RuneCombat.holds(f.b, "afraid") <= 0.0), "  and none of his own")
	await secs(2.0)
	say("  after two seconds they are at %s" % str(them.map(func(m: RaidMen) -> float: return snappedf(_from(m.b), 0.1))))
	want(them.all(func(m: RaidMen) -> bool: return not m.b.alive or _from(m.b) > 4.0), "  they went from him")
	want(not Runes.ready("cry"), "  and it waits")
	await secs(1.5)
	# a parry among fellows
	for f: Fellow in ours: f.b.p = h().p + Vector3(randf_range(-2, 2), 0, randf_range(1, 2))
	await _round(them.filter(func(m: RaidMen) -> bool: return m.b.alive), 2.2)
	at = ours.map(func(f: Fellow) -> Vector3: return f.b.p)
	var by: Foe = null
	for m: RaidMen in them: if m.b.alive: by = m.b
	if by:
		var push := ours.map(func(f: Fellow) -> Vector3: return f.b.push)
		RuneCombat.parried(by)
		want(range(ours.size()).all(func(i: int) -> bool: return ours[i].b.push == push[i] and ours[i].b.hop <= 0.0), "the Stone Guard throws none of his own")
		await step(20)
		want(not Runes.ready("stoneGuard") , "  and it was used")
	# put away and taken on in the midst of it: the waits are as they were
	var left := Runes.left("cry")
	Runes.put_off("cry")
	Runes.put_on("cry")
	want(Runes.left("cry") > left - 0.1, "put away and on again it still waits: %.1f" % Runes.left("cry"))
	# he falls with waits running, and wakes
	Play.S.hp = 1.0
	Fight._slipped = 0.0
	if by: Fight.struck(60.0, by, {})
	await secs(9.0)
	want(Play.S.rune_on.size() == 3, "he fell, and has his three: %s" % [Play.S.rune_on])

## At home, in the boat (sh tools/run.sh clear=1 bot=runes_afield only=boat): out there none of them does anything, nothing breaks, and a wait runs on.
func _boat() -> void:
	var at := Vector2(0, 40)
	while Land.coast(at.x, at.y) > -12.0: at += Vector2(0.6, 1.0)
	Play.S.boat = {"x": at.x, "z": at.y, "yaw": 0.0}
	Boat.start_over()
	await tp(at.x, at.y)
	_has(["seal", "hare", "raven"])
	Boat.board()
	await secs(4.0)
	want(Play.S.aboard == 1, "he is aboard")
	var y: float = h().p.y
	for i in 2:
		key(KEY_SPACE, true)
		await secs(0.4)
		key(KEY_SPACE, false)
		await step(6)
	tap(KEY_Q)
	await secs(1.0)
	want(Play.S.aboard == 1 and not RuneUtility.glides() and absf(h().p.y - y) < 1.5, "leaps and slides do nothing there")
	Runes.learn("cry")
	Play.S.rune_wait.cry = 9.0
	await secs(2.0)
	want(Runes.left("cry") < 7.2, "and a wait runs on: %.1f" % Runes.left("cry"))

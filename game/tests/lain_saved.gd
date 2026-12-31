extends Bot
## What was given at a blót, saved as it lies on the stones and opened again: is it there, can it be taken up, is it gone when nobody has fetched it.   sh tools/play.sh lain_saved all C:/folder
## Saves go to user://trial_saves, never the player's own.

static var leg := 0

func play() -> void:
	leg += 1
	if leg == 1: await _live()
	else: await _look()

func _live() -> void:
	Play.trial = true
	Play.chapter_one()
	Play.S.c1.blot = 1      # the rite is over: Hallveig has her say before that
	await step(5)
	var a: Dictionary = Ch1.altar()
	await tp(a.x + 1.6, a.z + 1.6, a.x, a.z)
	var b := Beasts.make("wolf", h().p.x + 1.0, h().p.z + 0.6, {"once": true})
	b.hurt(999.0, h().p, 1.0)
	await secs(1.5)
	Offered.leave(b, a)
	await secs(0.5)
	want(Offered._lie.size() == 1 and Play.S.c1.lain.size() == 1, "it lies on the stones")
	Play.save()
	main.load_game(Play.slot)

func _look() -> void:
	await secs(1.5)
	var a: Dictionary = Ch1.altar()
	want(Offered._lie.size() == 1, "opened again it is there: %d in the save, %d on the stones" % [Play.S.c1.get("lain", []).size(), Offered._lie.size()])
	if Offered._lie.is_empty(): return
	var b: Foe = Offered._lie[0][1]
	await tp(a.x + 1.6, a.z + 1.6, a.x, a.z)
	await secs(1.0)
	await pic("again", {"dist": 4.0, "yaw": 0.6})
	var m := _mid(b)
	want(Vector2(m.x - a.x, m.z - a.z).length() < 0.8 and m.y - a.y > 0.6, "it lies on the stones, not beside or under them: %.2f off, %.2f up" % [Vector2(m.x - a.x, m.z - a.z).length(), m.y - a.y])
	for i in 8:      # from another side, should somebody stand there to talk to
		if label() == "Take it up": break
		await tp(a.x + sin(i * TAU / 8) * 1.9, a.z + cos(i * TAU / 8) * 1.9, a.x, a.z)
		await secs(0.3)
	want(label() == "Take it up", "E takes it up: %s" % label())
	tap(KEY_E)
	await secs(1.5)
	want(Fight.carrying() == b, "it is on his shoulders")
	want(Play.S.c1.lain.is_empty(), "and no longer kept as lying there")
	Fight.set_down()
	await secs(1.0)
	Offered.leave(b, a)      # nobody fetches the next
	Play.S.day.n = int(Play.S.day.n) + 1
	await tp(a.x + 70.0, a.z, a.x, a.z)
	await secs(1.0)
	want(Offered._lie.size() == 1, "the next day it is still there")
	Play.S.day.n = int(Play.S.day.n) + 1
	await tp(a.x + 3.0, a.z, a.x, a.z)
	await secs(1.0)
	want(Offered._lie.size() == 1, "it does not vanish before his eyes")
	await tp(a.x + 70.0, a.z, a.x, a.z)
	await secs(1.0)
	want(Offered._lie.is_empty() and Play.S.c1.lain.is_empty(), "the day after that it is gone, when he is far off")

func _mid(b: Foe) -> Vector3:
	if b.fig.fall == null: return b.p
	var s := Vector3.ZERO
	for q: Vector3 in b.fig.fall.p: s += q
	return s / b.fig.fall.p.size()

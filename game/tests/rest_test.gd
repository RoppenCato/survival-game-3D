extends Bot
## What a bed is good for (src/rest.gd; Robin, 2026-12-30), and the wolves of the cave that come anew every morning:   sh tools/run.sh bot=rest_test [only=bed,wolves] [pic=1 out=C:/folder]

func play() -> void:
	Play.chapter_one()
	Play.S.seen.builds = 1
	await step(5)
	await idle(6.0)
	for p: String in String(main.args.get("only", "bed,wolves")).split(","):
		say("== " + p)
		await call("_" + p)

func _wheel(n: int) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_WHEEL_DOWN if n > 0 else MOUSE_BUTTON_WHEEL_UP
	e.pressed = true
	e.position = Vector2(300, 300)
	for i in absi(n):
		main._button(e)
		await step(2)

func _bed() -> void:
	var b: Dictionary = Things.beds[0]      # the straw in Arnor's house
	for f: Foe in Beasts.list: f.held = true
	Play.S.day.t = 11.0
	Play.S.hp = 30.0
	tp(b.x + 0.6, b.z + 0.9, b.x, b.z)
	await secs(0.8)
	var day := int(Play.S.day.n)
	want(main.hud.hint and main.hud.hint.has("rows") and label() == "Sleep till morning", "by the bed at noon there are three to choose from: " + label())
	if main.args.has("pic"): await pic("choices")
	var far: float = main.view.want
	await _wheel(1)
	await secs(0.2)
	want(label() == "Wait till night" and main.view.want == far, "the wheel goes to the next, and the eye stays: " + label())
	await _wheel(1)
	await secs(0.2)
	want(label() == "Rest", "and the next: " + label())
	if main.args.has("pic"): await pic("rest_lit")
	await _wheel(1)
	await secs(0.2)
	want(label() == "Sleep till morning", "and round: " + label())
	await _wheel(-1)
	await secs(0.2)
	# rest
	tap(KEY_E)
	await secs(1.0)
	want(Rest.lies() and h().fixed != null, "he lies down")
	if main.args.has("pic"): await pic("rests", {"dist": 4.0, "pitch": 0.5})
	var hp: float = Play.S.hp
	await secs(5.0)
	want(Play.S.hp > hp + 15.0 and Play.S.day.n == day and Play.S.day.t < 12.0, "and mends: %.0f to %.0f in five seconds, and the day goes on" % [hp, Play.S.hp])
	want(label() == "Get up", "E gets him up: " + label())
	key(KEY_W)
	await secs(0.3)
	key(KEY_W, false)
	want(not Rest.lies() and h().fixed == null, "a step and he is up")
	await secs(2.5)
	want(not Play.S.away, "with his hands free")
	# by E too
	tp(b.x + 0.6, b.z + 0.9, b.x, b.z)
	await secs(2.0)
	await _wheel(-1)
	await secs(0.2)
	tap(KEY_E)
	await secs(1.0)
	tap(KEY_E)
	await secs(0.4)
	want(not Rest.lies(), "E as well")
	await secs(2.5)
	# until night
	tp(b.x + 0.6, b.z + 0.9, b.x, b.z)
	await secs(2.0)
	want(label() == "Sleep till morning", "come back later the first is lit: " + label())
	await _wheel(1)
	await secs(0.2)
	tap(KEY_E)
	await until(func() -> bool: return UI.fading == null and h().fixed == null, 12.0)
	await secs(1.0)
	want(int(Play.S.day.n) == day and Play.S.day.t > 22.4 and Play.S.day.t < 23.0 and Sky3.now.night > 0.85, "it is night of the same day: day %d, %.1f, dark %.2f" % [Play.S.day.n, Play.S.day.t, Sky3.now.night])
	want(Play.S.hp >= Play.max_hp() - 1.0, "and he is rested")
	await secs(3.0)
	tp(b.x + 0.6, b.z + 0.9, b.x, b.z)
	await secs(2.0)
	await _wheel(1)
	await secs(0.2)
	if main.args.has("pic"): await pic("night")
	tap(KEY_E)
	await secs(0.5)
	want(UI.fading == null and Play.S.day.t < 23.6, "it is night already: nothing happens")
	await _wheel(-1)
	await secs(0.2)
	tap(KEY_E)
	await until(func() -> bool: return UI.fading == null and h().fixed == null, 12.0)
	await secs(1.0)
	want(int(Play.S.day.n) == day + 1 and Play.S.day.t < 7.0, "slept: morning of the next day, %.1f" % Play.S.day.t)

func _wolves() -> void:
	tp(Cave.MOUTH.out.x, Cave.MOUTH.out.z)
	await secs(1.0)
	Cave.enter()
	await until(func() -> bool: return Cave.inside() and UI.fading == null, 6.0)
	var L: Array = Cave.it.wolves
	want(L.size() == Cave.HOLD.size(), "%d wolves" % L.size())
	for q: Dictionary in L: q.b.held = true
	for q: Dictionary in L.duplicate(): q.b.hurt(999.0, h().p, 0.2)
	await secs(4.0)
	want(L.all(func(q: Dictionary) -> bool: return not q.b.alive), "all dead")
	Cave.leave()
	await secs(3.0)
	Cave.enter()
	await secs(3.0)
	want(Cave.it.wolves.is_empty(), "the same day none comes: %d" % Cave.it.wolves.size())
	# a morning while he is in there: they come, but none before his eyes
	Play.S.day.n += 1
	await secs(0.5)
	var near: Array = Cave.it.wolves.filter(func(q: Dictionary) -> bool: return Vector2(q.b.p.x - h().p.x, q.b.p.z - h().p.z).length() < Cave.NEW)
	want(Cave.it.wolves.size() >= 3 and near.is_empty(), "the next morning they are there again, %d of them, none near him" % Cave.it.wolves.size())
	for q: Dictionary in Cave.it.wolves: q.b.held = true
	Cave.leave()
	await secs(3.0)
	Cave.enter()
	await secs(3.0)
	want(Cave.it.wolves.size() == Cave.HOLD.size() and Cave.it.wolves.all(func(q: Dictionary) -> bool: return q.b.alive), "and when he comes in anew all of them: %d" % Cave.it.wolves.size())
	Cave.leave()
	await secs(2.0)

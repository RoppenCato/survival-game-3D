extends Bot
## The board of pieces and the six of his own (Robin, 2026-12-29): 1 to 6 with the pointer on a piece puts it in that place, a click takes the piece in hand and shuts the board, the six are kept in the save,
## and his own bar is there again when he puts the mallet away.   sh tools/run.sh bot=belt_test out=C:/folder

static var leg := 0

func point(k: String) -> bool:
	for i in 2: await get_tree().process_frame
	var t: Control = UI.it.panels.build.get_node_or_null("piece_" + k)
	if t == null: return false
	var e := InputEventMouseMotion.new()
	e.position = t.get_global_rect().get_center()
	e.global_position = e.position
	get_viewport().push_input(e, true)
	await get_tree().process_frame
	return Builder.over == k

func play() -> void:
	leg += 1
	if leg == 2:
		main.building(true)
		await step(3)
		want(Builder.belt[1] == "roof" and Builder.belt[4] == "wall" and Builder.belt[5] == "post", "opened again they are as he left them: %s" % [Builder.belt])
		return
	Play.S.q = "free"
	for k in ["wood", "stone", "fiber"]: Play.give(k, 60)
	Play.S.seen.builds = 1
	var c := Vector2(-24.0, 36.0)
	await tp(c.x, c.y, c.x, c.y + 5.0)
	Build.place("bench", c.x + 4.0, Land.height(c.x + 4.0, c.y), c.y)
	main.building(true, "floor")
	await secs(0.5)
	say("the six: %s, those shown: %s" % [Builder.belt, Builder.six()])
	want(Builder.six().all(func(k: String) -> bool: return Builder.may(k)), "each of the six is one he may build")
	click(MOUSE_BUTTON_RIGHT)
	await step(3)
	want(Builder.is_open, "the right button opens the board")
	var was := Builder.six()
	want(await point("post"), "the pointer on a post")
	tap(KEY_6)
	await step(2)
	want(Builder.is_open and Builder.belt[5] == "post", "6 puts it in the sixth place, and the board stays")
	want(Builder.k == "floor", "what he has in hand is the same")
	await point("roof")
	tap(KEY_2)
	await step(2)
	want(Builder.belt[1] == "roof" and Builder.belt[was.find("roof")] == was[1], "one that was among them changes places: %s" % [Builder.belt])
	await pic("board")
	var before := Builder.belt.duplicate()
	want(await point("logs"), "the pointer on the log wall, which is a sort of its own")
	var stands: String = Sorts.last("logs")
	var there: Vector2 = UI.it.panels.build.get_node("piece_logs").get_global_rect().get_center()
	button(MOUSE_BUTTON_WHEEL_DOWN, true, there)
	button(MOUSE_BUTTON_WHEEL_DOWN, false, there)
	await step(2)
	want(Sorts.of("logs").size() < 2 or Sorts.last("logs") != stands, "the wheel with the pointer on it: the next of its kinds stands there, %s" % Sorts.last("logs"))
	await point("fence")
	var t: Control = UI.it.panels.build.get_node("piece_fence")
	var fence: String = Sorts.last("fence")
	button(MOUSE_BUTTON_LEFT, true, t.get_global_rect().get_center())
	button(MOUSE_BUTTON_LEFT, false, t.get_global_rect().get_center())
	await step(3)
	want(not Builder.is_open and Builder.k == fence and Builder.belt == before and Builder.slot == -1, "a click takes the %s in hand, shuts the board, and the six are as they were" % fence)
	button(MOUSE_BUTTON_WHEEL_DOWN)
	button(MOUSE_BUTTON_WHEEL_DOWN, false)
	await step(3)
	want(Builder.belt == before, "   nor does the wheel change them now")

	await secs(0.3)
	await pic("in_hand")
	var n := Build.parts.size()
	tap(KEY_3)
	await step(2)
	want(Builder.k == before[2], "3 takes the third")
	tap(KEY_B)
	await step(3)
	want(not Builder.on and Play.S.belt == before, "the mallet away, and the six in his game")
	await pic("own_bar")
	want(Build.parts.size() == n, "nothing was laid by all this")
	Play.trial = true
	Play.save()
	main.load_game(Play.slot)

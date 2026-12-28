extends Bot
## From the start screen into the arena, its board, a fight against men, and back:   sh tools/run.sh bot=play_arena out=C:/folder [who=sword:1]
static var gone := false

func play() -> void:
	if not gone:
		gone = true
		Play.S.hp = 77.0
		UI.open("title")
		await secs(1.0)
		await pic("title")
		await press_on("The arena")
		await secs(6.0)
		say("!! still on the start screen")
		return
	await secs(1.0)
	if UI.is_open() == "": UI.open("arena")      # a bot shuts what stands open when it begins
	await step(3)
	want(Arena.here and UI.is_open() == "arena" and not Play.keep, "the ring, and its board; nothing is kept")
	await pic("board")
	var p: UiArena = UI.it.panels.arena
	await press_on("Two and a bow")
	want(Arena.O.who == {"sword": 1, "axeman": 1, "archer": 1}, "three men: %s" % Arena.O.who)
	p._more("captain")
	p._less("archer")
	p._hold("cudgel")
	p._hold("woodSword")
	await press_on("Wolf-skin")
	await press_on("Mild")
	await step(2)
	await pic("chosen")
	for k: String in Arena.ARMS + ["shield"]: want(UiArena.HEAPS.any(func(q: Array) -> bool: return k in q[1]), "%s has its place on the board" % k)
	var e := InputEventMouseMotion.new()
	e.position = p.get_node("tile_daneAxe").get_global_rect().get_center()
	e.global_position = e.position
	get_viewport().push_input(e, true)
	await step(3)
	want(UI.it.tip.showing.get("name") == Play.ITEM.daneAxe.n, "the pointer on a weapon tells its numbers: %s" % [UI.it.tip.showing.get("rows")])
	await pic("weapon")
	want(Arena.O.who == {"sword": 1, "axeman": 1, "captain": 1} and Arena.O.wear == "wolf" and Arena.O.hard == "mild" and "woodSword" in Arena.O.arms and not "cudgel" in Arena.O.arms, "chosen: %s" % Arena.O)
	Arena.O.who = {}
	for q in String(main.args.get("who", "sword:1,axeman:1")).split(","): Arena.O.who[q.split(":")[0]] = int(q.split(":")[1])
	tap(KEY_ENTER)
	await secs(0.6)
	want(UI.is_open() == "" and Arena.st == "fight" and Play.S.gear.get("cloak") == "wolfCloak", "Enter, and they come")
	for i in 5:
		await secs(0.9)
		await pic("fight%d" % i)
	tap(KEY_ESCAPE)
	await step(3)
	want(UI.is_open() == "arena", "Esc is the board again")
	var was: Vector3 = Arena.foes[0].p
	await secs(0.5)
	want(Arena.foes[0].p == was, "and the fight stands still behind it")
	tap(KEY_ESCAPE)
	await step(3)
	want(UI.is_open() == "" and Arena.st == "fight", "and goes on")
	for b in Arena.foes: b.hurt(999.0, h().p, 0.2)
	await secs(2.6)
	want(Arena.st == "rest", "won")
	await pic("won")
	tap(KEY_ENTER)
	await secs(0.5)
	want(Arena.st == "fight", "Enter fights again")
	await press_menu()

func press_menu() -> void:
	tap(KEY_ESCAPE)
	await step(3)
	await press_on("Round after round")
	await secs(0.5)
	want(Arena.round_ == 1 and Arena.st == "fight", "the rounds")

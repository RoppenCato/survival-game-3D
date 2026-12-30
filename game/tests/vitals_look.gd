extends Bot
## His health and his breath where Robin wants to try them (2026-12-30): beside him, over the bar of six, or in the corner as before; the same moments with each. `how` is UI.choices.bars.
##   GODOT="--fixed-fps 60" W=3440 H=1440 T=110 sh tools/run.sh bot=vitals_look how=side|belt|corner out=C:/folder most=80
## What it asks: the bars are never over him, over the prompt or over the bar of six; beside him they are gone when all is well, and there as soon as something is missing.

func box() -> Rect2:
	var v: UiVitals = main.hud.vitals
	return Rect2(v.position, v.size)

func clear(when: String) -> void:
	var v: UiVitals = main.hud.vitals
	if not v.visible or not main.hero.fig.visible: return
	var six := Rect2(main.hud.belt_at(0) - Vector2(46, 40), Vector2(412, 80))
	want(not box().grow(-6.0).intersects(six), "%s: clear of the bar of six (%s)" % [when, box()])
	var him: Variant = main.hud._taken(h().p, 1.75)
	if him and UI.choices.bars == "side": want(not Rect2(box().position + Vector2(4, 20), box().size - Vector2(26, 40)).intersects((him as Rect2).grow_individual(-30, 0, -30, 0)), "%s: clear of him (%s, he %s)" % [when, box(), him])
	if main.hud.hint and main.hud.world.visible: want(not box().grow(-8.0).intersects(main.hud.stood), "%s: clear of the prompt" % when)

func moment(name_: String, health: float, breath: float) -> void:
	Play.S.hp = health
	Play.S.st = breath
	await step(12)
	for i in 10:      # a prompt glides to its place, by what is drawn
		await get_tree().process_frame
		await step(1)
	Play.S.hp = health
	Play.S.st = breath
	await step(1)
	clear(name_)
	await pic(name_)

func play() -> void:
	var how: String = main.args.get("how", "side")
	UI.choices.bars = how
	UI.dirty()
	if main.args.get("only", "") == "places":
		await _places()
		return
	Play.S.q = "free"
	Play.S.seen.builds = 1
	Play.S.gear.quiver = "quiver"
	for q in [["ironSword", 1], ["stoneAxe", 1], ["bow", 1], ["arrow", 14], ["wood", 60], ["stone", 30]]: Play.give(q[0], q[1])
	Play.S.buffs.roastBoar = {"t": 500.0, "hp": 25.0}
	Play.S.rune_on = ["height", "seal"]
	for id in ["height", "seal"]: Play.S.runes[id] = 1
	Play.S.hp = Play.max_hp()
	Play.S.st = Play.max_st()
	# by a bush at his left hand: what it is called stands clear of his health
	await tp(-24.0, 36.0, -24.0, 60.0)
	await secs(5.0)
	want(main.hud.vitals.visible == (how == "belt"), "whole and at peace: %s" % ("nothing beside him" if how != "belt" else "over the bar of six"))
	await pic("1_at_peace")
	await moment("0_prompt", 60.0, 60.0)
	want(main.hud.hint != null, "he stands by something he can take")
	key(KEY_W)
	key(KEY_SHIFT)
	await secs(1.6)
	if how == "side": want(main.hud.vitals.visible, "he sprints, and his breath is there")
	clear("sprinting")
	await pic("2_sprint")
	key(KEY_SHIFT, false)
	key(KEY_W, false)
	await secs(0.5)
	Beasts.add(Beasts.make("wolf", h().p.x + 1.0, h().p.z + 3.4))
	await moment("3_hurt", 52.0, 38.0)
	await moment("4_nearly_dead", 14.0, 9.0)
	for q in Beasts.list.duplicate(): if q.K.has("foe"): q.hp = 0.0
	Play.S.hp = 71.0
	main.view.want = 3.4
	await secs(0.6)
	await moment("5_near", 71.0, 60.0)
	main.view.want = 9.0
	await secs(0.8)
	await moment("6_far", 71.0, 60.0)
	main.view.want = 5.9
	main.building(true)
	await secs(0.6)
	await moment("7_building", 71.0, 60.0)
	main.building(false)
	key(KEY_TAB)
	await step(2)
	key(KEY_TAB, false)
	await secs(0.5)
	want(UiVitals.in_corner() and main.hud.bars.visible, "with the bag open they stand by it, in the corner")
	await pic("8_bag")

## The same bars where the picture is another one: in a boat, on snow, in the dark of the cave.
func _places() -> void:
	Play.S.q = "east"
	Play.S.seen.mine = 1
	Play.S.seen.off = 1
	for q in [["ironSword", 1], ["paintShield", 1]]: Play.give(q[0], q[1])
	Play.S.season = "winter"
	await tp(-24.0, 36.0, -24.0, 60.0)
	await secs(6.0)
	await moment("p_snow", 47.0, 50.0)
	await tp(Cave.MOUTH.out.x, Cave.MOUTH.out.z)
	await secs(1.0)
	Cave.enter()
	await secs(2.0)
	await moment("p_dark", 47.0, 50.0)
	Play.S.torch_on = true
	Play.wear()
	await secs(1.0)
	await moment("p_torch", 47.0, 50.0)
	Cave.leave()
	Play.S.torch_on = false
	Play.wear()
	Play.S.season = "summer"
	await secs(1.0)
	Boat.start_over()
	var b: Variant = Boat.at()
	await tp(b.x + 1.0, b.z + 1.0)
	Boat.board()
	await secs(2.0)
	key(KEY_W)
	await secs(3.0)
	await moment("p_boat", 62.0, 50.0)
	key(KEY_W, false)

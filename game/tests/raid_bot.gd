class_name RaidBot
extends Bot
## The bot for raids (raid_*.gd): it steps only what a raid is made of, so that ten minutes of it take less than one. Pictures and prompts are as in the whole game.
var lean := true

func step(n := 1) -> void:
	if not lean:
		await super(n)
		return
	for i in n:
		if not is_inside_tree(): await _never
		var dt := Fight.flow(F)
		main.clock += F
		Fight.tick(dt, F)
		main.hero.tick(dt)
		Fight.after(dt, F)
		main.view.tick(F, h(), Fight.near)
		Village.tick(F, h().p.x, h().p.z)
		Beasts.tick(dt)
		Grounds.tick(dt)
		Play.tick(dt)
		UI.tick(F)
		secs_played += F
		_n += 1
		if _n % 240 == 0: await get_tree().process_frame

## One picture, the whole game stepped for it.
func pic(name_: String, o := {}) -> void:
	if out == "": return
	main.step(0.001)
	await super(name_, o)

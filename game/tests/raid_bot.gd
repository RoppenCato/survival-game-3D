class_name RaidBot
extends Bot
## The bot for raids (raid_*.gd): it steps only what a raid is made of, so that ten minutes of it take less than one. Pictures and prompts are as in the whole game.
var lean := true
var g: Vector2:                   ## the middle of the place
	get: return RaidSite.at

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
		RaidSite.tick(dt)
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

var _top := 0.0                   ## how fast he went at the most on the last way

## He goes there by the way there is, through doors and round houses, as a player finds it with his eyes.
func trek(to: Vector2, near := 1.0, most := 60.0, run := false) -> bool:
	var t := 0.0
	var i := 1
	var way: PackedVector2Array = Wits.net.path(Vector2(h().p.x, h().p.z), to)
	var stood := 0.0
	var was := Vector2(h().p.x, h().p.z)
	_top = 0.0
	key(KEY_W, true)
	if run: key(KEY_SHIFT, true)
	while t < most:
		var at := Vector2(h().p.x, h().p.z)
		if at.distance_to(to) < near or h().down: break
		while i < way.size() and at.distance_to(way[i]) < 0.45: i += 1
		var next: Vector2 = way[i] if i < way.size() else to
		look(next.x, next.y)
		await step(1)
		t += F
		_top = maxf(_top, h().speed)
		if at.distance_to(was) > 0.4:
			was = at
			stood = 0.0
		else: stood += F
		if stood > 1.5:
			stood = 0.0
			way = Wits.net.path(at, to)
			i = 1
			key(KEY_SPACE, true)
			await step(2)
			key(KEY_SPACE, false)
	key(KEY_W, false)
	if run: key(KEY_SHIFT, false)
	return Vector2(h().p.x, h().p.z).distance_to(to) < near + 0.05

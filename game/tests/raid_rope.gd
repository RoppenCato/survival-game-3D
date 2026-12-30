extends "res://tests/raid_over.gd"
## In the game itself and not on the trial's ground: up the great city's wall with no raid about, saved on the rope and on the walk and opened again, and far away while the rope still hangs.
##   GODOT="--fixed-fps 60 --headless" sh tools/run.sh chapter=2 bot=raid_rope most=170
static var part := 0
static var was := {}
func _init() -> void: lean = false

## The beam of the great city nearest the south gate's way, the same one each time it is asked.
func _beam() -> Dictionary:
	var best := {}
	var d := 1e9
	for s: Dictionary in Hook.spots:
		var p := Vector2(s.o.x, s.o.z)
		if RaidPlaces.ids().any(func(id: String) -> bool: return p.distance_to(RaidPlaces.middle(id)) < 112.0): continue
		if s.within == null: continue
		if p.length() < d:
			d = p.length()
			best = s
	return best

func play() -> void:
	part += 1
	Play.trial = true
	await secs(1.5)
	if part == 1:      # the chapter begins in home water, whatever is asked for: he sails
		Ship.at().lie(false)
		main.hero.place(Vector3(RaidSite.where_she_lies().at), 0.0)
		await secs(0.5)
		Ship.board()
		await secs(8.0)
		Crossing.go("south")
		await secs(30.0)
		want(false, "he comes to the south")
		return
	var s := _beam()
	if part == 2:
		# she is laid off the shore below that wall, and he goes ashore from her as a player does
		var p := Vector2(s.o.x, s.o.z)
		while Land.height(p.x, p.y) > -0.7 and p.distance_to(Vector2(s.o.x, s.o.z)) < 900.0: p -= s.u * 1.0
		Ship.put(p.x - s.u.x * 4.0, p.y - s.u.y * 4.0, atan2(s.u.x, s.u.y))
		await secs(1.0)
		Ship.leave()
		await secs(5.0)
		if not want(h().fixed == null and Play.S.aboard == 0, "he is ashore: aboard %s" % str(Play.S.aboard)): return
		if not want(not s.is_empty() and Raid.here == "", "the great city has beams on its wall, and no raid is about: '%s'" % Raid.here): return
		if not Hook.has(): Play.give("hookRope", 1)
		want(Hook.has(), "he has the rope with him")
		await _to(s, 3.0)
		await use("Throw the hook")
		await until(func() -> bool: return Hook.on.is_empty() or Hook.on.how == "hang", 12.0)
		want(not Hook.on.is_empty() and Hook.on.how == "hang", "he hangs under the edge")
		was = {"foot": s.foot, "ropes": Play.count("hookRope"), "hp": Play.S.hp}
		Play.save()
		main.load_game(Play.slot)
		await secs(20.0)
		want(false, "the game opens again")
	elif part == 3:
		await secs(1.0)
		var up: float = h().p.y - Land.height(h().p.x, h().p.z)
		want(h().fixed == null and h().ground and (up < 0.6 or up > 1.5) and h().p.is_finite(), "opened, he stands somewhere and hangs on nothing: %.1f over the ground, %s" % [up, "free" if h().fixed == null else "fixed"])
		want(Play.count("hookRope") == was.ropes and absf(Play.S.hp - was.hp) < 3.0, "nothing is lost: %d rope, hp %.0f of %.0f" % [Play.count("hookRope"), Play.S.hp, was.hp])
		var from: Vector3 = h().p
		look(h().p.x - s.u.x * 9.0, h().p.z - s.u.y * 9.0)
		key(KEY_W, true)
		await secs(1.0)
		key(KEY_W, false)
		want(Vector2(h().p.x - from.x, h().p.z - from.z).length() > 1.5, "and can walk away from there: %.1f m" % Vector2(h().p.x - from.x, h().p.z - from.z).length())
		await _to(s, 3.0)
		await use("Throw the hook")
		await until(func() -> bool: return Hook.on.is_empty() or Hook.on.how == "hang", 12.0)
		key(KEY_W, true)
		await until(func() -> bool: return Hook.on.is_empty(), 6.0)
		key(KEY_W, false)
		await secs(0.5)
		want(absf(h().p.y - s.o.y) < 0.4 and h().ground, "up again he stands on the walk: %.2f from it" % (h().p.y - s.o.y))
		was.y = h().p.y
		Play.save()
		main.load_game(Play.slot)
		await secs(20.0)
		want(false, "the game opens again")
	elif part == 4:
		await secs(1.0)
		want(absf(h().p.y - was.y) < 0.5 and h().ground, "saved on the walk he is on it still: %.2f" % (h().p.y - was.y))
		await use("Climb down")
		await until(func() -> bool: return Hook.on.is_empty(), 14.0)
		await secs(0.6)
		want(h().p.y < was.y - 1.5 and h().ground and not h().down, "and comes down by a rope: %.1f lower" % (was.y - h().p.y))
		h().place(Vector3(s.o.x - s.u.x * 150.0, 0.0, s.o.z - s.u.y * 150.0), 0.0)
		await secs(3.0)
		want(h().p.is_finite() and h().fixed == null, "far off, with the rope still hanging, nothing holds him")

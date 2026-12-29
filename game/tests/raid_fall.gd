extends RaidBot
## He falls with fellows about him: they bring him to the ship, and from there he walks up into the place again.
##   GODOT="--fixed-fps 60" sh tools/run.sh ground=raid place=vesterborg crew=6 bot=raid_fall out=C:/folder
func play() -> void:
	await secs(0.5)
	for m: RaidMen in Raid.men.duplicate(): Beasts.gone(m.b)
	tp(g.x, g.y + 30.0, g.x, g.y)
	Play.S.hp = 1.0
	await secs(0.5)
	Play.die()
	await secs(5.2)
	await pic("woken", {"dist": 6.0})
	await secs(2.5)
	want(not h().down, "he is up")
	var at := Vector2(h().p.x, h().p.z)
	want(at.distance_to(Vector2(RaidLoot.ship.at.x, RaidLoot.ship.at.z)) < 6.0, "by the ship: %.1f m" % at.distance_to(Vector2(RaidLoot.ship.at.x, RaidLoot.ship.at.z)))
	want(Fellow.standing().all(func(f: Fellow) -> bool: return f.b.p.distance_to(h().p) < 9.0), "his fellows about him: %s" % str(Fellow.standing().map(func(f: Fellow) -> float: return snappedf(f.b.p.distance_to(h().p), 0.1))))
	_held = 0
	want(await trek(g + Vector2(0, 0) if Wits.net.is_free(g.x, g.y) else Wits.net.place(Wits.net.near(g.x, g.y, 8.0)), 1.5, 80.0, true), "and he goes up into the place again")
	want(_held == 0, "held by nothing: %d" % _held)

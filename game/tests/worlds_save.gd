extends Bot
## Two games in two worlds, one after the other, and each comes back in its own with what he had and had done (src/worlds.gd):   sh tools/run.sh bot=worlds_save [other=10]
static var leg := 0
static var was := {}

func play() -> void:
	leg += 1
	var w: String = main.args.get("other", "10")
	if leg == 1:
		if not want(Worlds.there(w) and not Play.keep, "world %s is there, and nothing here touches his own saves" % w): return
		Play.trial = true
		main.new_game(75, "Egil", 1, w)
	elif leg == 2:
		want(Waters.world == w and Play.S.world == w and Play.S.name == "Egil", "a new game in world %s: %s" % [Waters.world, Play.S.name])
		was.green = Village.places[0].name
		Play.give("throwAxe", 3)
		var s := green() + Vector2(0, 2)
		await tp(s.x, s.y)
		was.at = h().p
		was.built = Build.pieces.size()
		await secs(1.0)
		Play.save()
		main.new_game(74, "Tora", 0, Worlds.ALWAYS)
	elif leg == 3:
		want(Waters.world == "" and Play.S.name == "Tora", "then one in the first world: \"%s\", %s" % [Waters.world, Play.S.name])
		want(Village.places[0].name == "Brynjasmark" and Play.count("throwAxe") == 0, "its villages are its own, and the other's bag is not his: %s" % Village.places[0].name)
		await secs(1.0)
		Play.save()
		main.load_game(75)
	elif leg == 4:
		want(Waters.world == w and Play.S.name == "Egil", "and the first of them again: world %s, %s" % [Waters.world, Play.S.name])
		want(Village.places[0].name == was.green and was.green != "Brynjasmark", "in its own village: %s" % Village.places[0].name)
		want(Play.count("throwAxe") == 3 and dist(was.at.x, was.at.z) < 3.0, "with what he had, where he stood: %d, %.1f m off" % [Play.count("throwAxe"), dist(was.at.x, was.at.z)])
		want(Build.pieces.size() >= was.built, "and what he has built: %d of %d" % [Build.pieces.size(), was.built])
		# over to the south and home again: it is his own home water he comes back to
		await secs(0.5)
		Crossing.go("south")
		await secs(20.0)
	elif leg == 5:
		want(Waters.now == "south", "over the water: " + Waters.now)
		Crossing.go("home")
		await secs(20.0)
	else:
		want(Waters.at_home() and Waters.world == w and Village.places[0].name == was.green, "and home again is home in world %s: %s" % [Waters.world, Village.places[0].name])
		Play.forget(75)
		Play.forget(74)

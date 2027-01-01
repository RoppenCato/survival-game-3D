extends Bot
## With way=1: the starter island's path, from the wreck to the farm.
## He walks the mountain's path from its foot to the great cairn on the top, and down again:   sh tools/run.sh bot=climb most=600 out=C:/folder
## How long it takes, how steep it is, where he sticks, how fast the pictures come.

func play() -> void:
	await secs(0.3)
	h().one = {}
	h().fixed = null
	Play.S.q = "east"
	Play.S.day.t = 11.0
	Sky3.set_season("summer", true)
	var home := main.args.has("way")
	var P: Array = Data.home().lands[0].way if home else Data.home().lands[1].climb
	await tp(P[0][0], P[0][1], P[1][0], P[1][1])
	var t := secs_played
	var stuck := 0
	var high := 0.0
	for i in range(1, P.size()):
		if not await go(P[i][0], P[i][1], 1.3, 9.0):
			stuck += 1
			say("!! stuck at %s, on the way to %s" % [h().p, P[i]])
			await tp(P[i][0], P[i][1])
		if h().p.y > high + 25.0:
			high = h().p.y
			say("%.0f m up after %.0f s" % [h().p.y, secs_played - t])
			await pic("up%.0f" % h().p.y)
		elif home and i % 4 == 0: await pic("way%02d" % i)
	if home:
		want(stuck == 0, "from the wreck to the farm in %.0f s, stuck %d times" % [secs_played - t, stuck])
		return
	want(stuck == 0 and h().p.y > (130.0 if Waters.world == "" else 112.0), "on the top, %.0f m, after %.0f s, stuck %d times" % [h().p.y, secs_played - t, stuck])
	want(Vector2(h().p.x, h().p.z).distance_to(Ch1.LOOKOUT) < 6.0, "the great cairn is there: " + label())
	await pic("top", {"dist": 7.0, "pitch": 0.1})

extends RaidBot
## What hides him from those who guard a place, and how long his ways are there: for weighing a place laid anew against what it was (fences are cover to who goes bent).
##   GODOT="--headless --fixed-fps 60" sh tools/run.sh ground=raid place=havrestad hour=13 crew=0 bot=raid_cover       a line COVER, counted from the same spots however the place is laid
func play() -> void:
	await secs(0.5)
	for b: Dictionary in WaysIn.bars.duplicate(): WaysIn.beat(b, 99.0, h().p)
	var N: Net = Wits.net
	while RaidSite._felt < N.w * N.h: RaidSite._felt = N.feel(RaidSite._felt, 100000)
	var eyes: Array[Vector2] = []
	for m: RaidMen in Raid.men: if m is not RaidDog: eyes.append(Vector2(m.b.p.x, m.b.p.z))
	var n := 0
	var up := 0
	var bent := 0
	var near_ := 0      # within ten metres, where it counts most by night
	var near_bent := 0
	for e in eyes:
		for i in 48:
			for k in range(2, 15):
				var r := k * 2.0
				var p := e + Vector2.from_angle(TAU * (i + 0.5 * (k % 2)) / 48.0) * r
				if Houses.room_at(p.x, p.y) != null or Land.height(p.x, p.y) < -0.3: continue
				var y := maxf(Land.height(e.x, e.y), Land.height(p.x, p.y))
				var a := Houses.between(e.x, e.y, p.x, p.y, y)
				var b := a or Houses.between(e.x, e.y, p.x, p.y, y - 0.75)
				n += 1
				up += int(a)
				bent += int(b)
				if r <= 10.0:
					near_ += 1
					near_bent += int(b)
	# from where he lands to every chest and heavy thing, and from post to post
	var from := Vector2(h().p.x, h().p.z)
	var to: Array[Vector2] = []
	for L: Array in [RaidLoot.chests, RaidLoot.great]: for c: Dictionary in L: to.append(Vector2(c.at.x, c.at.z))
	var long := 0.0
	var none := 0
	for q in to:
		var w := _way(N, from, q)
		if w < 0.0: none += 1
		else: long += w
	var rounds := 0.0
	for i in eyes.size(): for j in range(i + 1, eyes.size()): rounds += maxf(0.0, _way(N, eyes[i], eyes[j]))
	print("COVER " + JSON.stringify({"place": RaidGround.O.place, "men": eyes.size(), "spots": n, "up": 100.0 * up / n, "bent": 100.0 * bent / n, "near": 100.0 * near_bent / maxi(1, near_), "loot": roundi(long), "none": none, "between": roundi(rounds)}))

func _way(N: Net, a: Vector2, b: Vector2) -> float:
	var i := N.near(a.x, a.y, 4.0)
	var j := N.beside(b.x, b.y, 2.2)
	if i < 0 or j < 0: return -1.0
	var P: PackedVector2Array = N.path(N.place(i), N.place(j))
	if P.is_empty(): return -1.0
	var out_ := 0.0
	for k in P.size() - 1: out_ += P[k].distance_to(P[k + 1])
	return out_

extends Bot
## In a water he knows he comes out of the mist near where he last lay (Crossing.known): from round every shore of this water, wherever a ship can lie.
##   GODOT="--fixed-fps 60 --headless" sh tools/run.sh water=north bot=known_way
func play() -> void:
	var L := []
	var mid := Crossing._mid()
	var r := Vector2(Waters.it.reach[0], Waters.it.reach[1])
	for x in range(int(mid.x - r.x), int(mid.x + r.x), 14):      # where a ship can lie: a little off a shore, deep enough
		for z in range(int(mid.y - r.y), int(mid.y + r.y), 14):
			var c := Land.coast(x, z)
			if c < -5.0 and c > -16.0 and Land.height(x, z) < -1.2: L.append(Vector2(x, z))
	var n := 0
	var bad := []
	var t := Time.get_ticks_usec()
	var worst := 0
	for i in range(0, L.size(), maxi(1, L.size() / 60)):
		Play.S.here.lay = [L[i].x, L[i].y]
		for w: String in ["north", "south"]:
			var q := Crossing.landfall(Crossing.WAYS[w])
			var t0 := Time.get_ticks_usec()
			var k := Crossing.known(q)
			worst = maxi(worst, Time.get_ticks_usec() - t0)
			n += 1
			var d := Vector2(k.x, k.z).distance_to(L[i])
			if d > 360.0 and Vector2(q.x, q.z).distance_to(L[i]) > 360.0: bad.append([L[i], roundi(d)])
			want(Land.height(k.x, k.z) < -2.5, "deep where she comes out: %.0f, %.0f" % [k.x, k.z])
	say("%d shores, %d ways asked, %d of them have no free water near and keep the long way; the longest took %.1f ms" % [L.size(), n, bad.size(), worst / 1000.0])
	say(str(bad).left(300))
	want(bad.size() < n * 0.2, "nearly everywhere he comes out near")
	if Waters.now == "north":
		for a: Vector2 in [Vector2(10, 30), Vector2(3, 48), Vector2(-36, 61), Vector2(48, 33)]:
			Play.S.here.lay = [a.x, a.y]
			var k := Crossing.known(Crossing.landfall(Crossing.WAYS.south))
			say("Skuggaby %s: %.0f, %.0f, %.0f m off" % [a, k.x, k.z, Vector2(k.x, k.z).distance_to(a)])
			want(Vector2(k.x, k.z).distance_to(a) < 360.0, "a short sail off Skuggaby's harbour")

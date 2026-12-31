extends Bot
## A game saved in Steinborg before the town was built anew: nobody wakes in a wall or shut in (Village.woken). With a list of old places it asks for each of them; without one it saves and opens a few for real, and he walks away.
##   LIGHT=1 T=300 sh tools/run.sh water=south bot=town_saved old=C:/spots.json most=280 out=C:/folder        [[x, y, z, what], ...]
##   T=200 sh tools/run.sh water=south bot=town_saved most=180 out=C:/folder

const OLD := [[-20.0, 11.6, 300.0], [23.0, 8.8, 277.2], [-16.1, 19.8, 227.1], [-81.5, 27.0, 194.2], [88.9, 15.3, 253.5], [9.2, 48.2, 121.6]]          ## a street, and five that are shut now
static var leg := -1
static var bad := 0
static var to := Vector3.ZERO

func play() -> void:
	await until(func(): return not h().one.get("root", false), 20.0)
	h().one = {}
	h().fixed = null
	if main.args.has("old"):
		await _all(JSON.parse_string(FileAccess.get_file_as_string(main.args.old)))
		return
	if leg >= 0:
		await secs(0.6)
		var p: Vector3 = h().p
		want(Vector2(p.x - to.x, p.z - to.z).length() < 1.0, "%s: he wakes where the rule says, %s" % [OLD[leg], p.snappedf(0.1)])
		want(_shut(p) == "", "and nothing holds him there: %s" % _shut(p))
		var far := 0.0
		for way: float in [0.0, 1.571, 3.1416, -1.571, 0.785, -0.785, 2.356, -2.356]:
			await go(p.x + sin(way) * 2.6, p.z + cos(way) * 2.6, 0.5, 1.6)
			far = maxf(far, Vector2(h().p.x - p.x, h().p.z - p.z).length())
			if far > 1.6: break
		want(far > 1.6, "he goes %.1f m from there" % far)
	leg += 1
	if leg >= OLD.size(): return
	var o: Array = OLD[leg]
	Play.trial = true
	DirAccess.make_dir_recursive_absolute(Play.folder())
	to = Village.woken(Vector3(o[0], o[1], o[2]))
	Play.S.seen.erase("newcastle")
	h().p = Vector3(o[0], o[1], o[2])
	Play.S.p = [o[0], o[1], o[2], 0.0]
	Play.save()
	Play.S.p = [o[0], o[1], o[2], 0.0]
	main.load_game(Play.slot)

func _all(L: Array) -> void:
	var before := 0
	var worst := 0.0
	var moved := 0
	var most := 0.0
	var wrong := []
	for i in L.size():
		var o: Array = L[i]
		var p := Vector3(o[0], o[1], o[2])
		if _shut(p):
			before += 1
			if before % 40 == 1: say("shut now: %s, %s" % [p.snappedf(0.1), _shut(p)])
		var t := Time.get_ticks_usec()
		var q := Village.woken(p)
		most = maxf(most, (Time.get_ticks_usec() - t) / 1000.0)
		var d := Vector2(q.x - p.x, q.z - p.z).length()
		if d > 0.05: moved += 1
		worst = maxf(worst, d)
		if _shut(q): wrong.append([o[3], q.snappedf(0.01), "%.2f" % d, _shut(q)])
		if i % 25 == 0: await main.get_tree().process_frame
	want(before > 0, "%d of %d old places lie in a wall or under the ground now" % [before, L.size()])
	for q in wrong.slice(0, 20): say("still shut: %s" % [q])
	want(wrong.is_empty(), "after the rule %d do" % wrong.size())
	say("%d are moved, %.1f m at the most; %.0f ms at the most for one" % [moved, worst, most])

## What he is in there, "" for nothing: his middle in a wall or a thing, or his feet under the ground or a floor (one close to a wall, or in a doorway, is only moved off it by the game). Asked of the walls and the solids themselves, not of the net the rule goes by.
func _shut(p: Vector3) -> String:
	var at := Vector2(p.x, p.z)
	var low := maxf(Land.height(p.x, p.z), Things.slab_at(p.x, p.z, p.y))
	if p.y < low - 0.45: return "under the ground, %.2f" % (low - p.y)
	for w: Array in Things.walls_near(p.x, p.z):
		if w[6] > p.y + 1.6 or w[5] < p.y + 0.5: continue
		var d := at.distance_to(Geometry2D.get_closest_point_to_segment(at, Vector2(w[0], w[1]), Vector2(w[2], w[3])))
		if d < w[4] + 0.03: return "a wall %.2f thick, %.2f off, %.1f to %.1f over his feet" % [w[4], d, w[6] - p.y, w[5] - p.y]
	for q: Array in Things.near(p.x, p.z):
		if (q.size() < 6 or q[5] != "folk") and (q[4] < -50.0 or absf(q[4] - p.y) < 1.5) and at.distance_to(Vector2(q[0], q[1])) < q[2]: return "%s of %.2f, %.2f off, %.2f over his feet" % [q[5] if q.size() > 5 else "something", q[2], at.distance_to(Vector2(q[0], q[1])), q[4] - p.y]
	return ""

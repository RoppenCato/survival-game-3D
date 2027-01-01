extends Bot
## Pictures of a meeting in the wild (src/wayside.gd):   W=3440 H=1440 sh tools/run.sh bot=wayside_look id=camp out=C:/folder see="far:0,24,1.7:0,0,1; fire:3,4,1.6:0,0,0.6" [hour=11] [wait=20] [n=0: which of its places] [roof=1: as it is once they have been met] [do=way_fell [who=Kalf]: only that errand] [rain=1] [winter=1] [@Aud:turn[:far]]
## An eye and what it looks at stand in the place's own measure (x to its left, z toward the way one comes from, metres over the ground there); "@Aud:0.6:2.6": before that person, so far round and off.
## One number more is the lens in degrees: from far off with a narrow one nothing fades before the eye.
## "+2,4,1.6:0,0,0.6": before the boat, wherever she is by then, over the water. "=497,175,1.7:495,189,0.8": the island's own measure.  season=winter.  empty=1: their place, and nobody there.  later=19.3: the hour it is when they have stood there, then=40: and seconds after it.
## "his:0,18": as the player has it, he standing there.  times=5: every view so many times, `gap` seconds apart.

func play() -> void:
	var A: Dictionary = main.args
	var id: String = A.get("id", "camp")
	Play.S.day.t = float(A.get("hour", "11"))
	Play.S.day.n = 4
	if A.has("season"):
		Sky3.set_season(A.season, true)
		await secs(1.0)
	Wayside.mem(id)
	if A.has("roof"):
		Wayside.mem(id).merge({"met": 1, "fed": 2, "roof": 3, "turned": 3, "first": 2, "day": 2}, true)
		for m in Wayside.list: if m.id == id and m.site: m.site.clear(); m.site = null
	var m := meeting(id, int(A.get("n", "0")))
	if m == null: return say("!! no such meeting here: " + id)
	main.hud.visible = false
	var by := Vector2(m.all[m.n].x, m.all[m.n].z)
	if m.way:      # on their way, wherever the hour has them
		by = m.way.at()
		say("on the way at %.0f, %.0f: %s" % [by.x, by.y, m.way.legs.map(func(g: WaysideWay.Leg) -> String: return "%.1f-%.1f %s" % [g.from, g.to, "rests" if g.rest >= 0 else "%.0f to %.0f" % [g.a, g.b]])])
		if by.x > 1e5: return say("!! they are not out at this hour")
	await tp(by.x + sin(m.all[m.n].get("yaw", 0.0)) * 40.0, by.y + cos(m.all[m.n].get("yaw", 0.0)) * 40.0, by.x, by.y)
	Weather.set_kind("rain" if A.has("rain") else "clear")
	while not A.has("empty") and (not m.out or m.boat == null and m.way == null and not m.v.laid):
		await step(1)
		await get_tree().process_frame
	await tp(by.x + sin(m.at.get("yaw", 0.0)) * 26.0 if m.boat == null else h().p.x, by.y + cos(m.at.get("yaw", 0.0)) * 26.0 if m.boat == null else h().p.z, by.x, by.y)
	if A.has("do"):      # only that one of their errands
		for q in m.souls: if not A.has("who") or q.n == A.who:
			q.e.can = [A.do]
			q.e.plan = []
			q.e.k = 99
			q.t = 0.0
	for i in int(float(A.get("wait", "16")) * 2.0):      # nobody falls while the picture is waited for
		if Play.S.hp < Play.max_hp(): say("bitten: %d left, by %s" % [Play.S.hp, Beasts.list.filter(func(f: Foe) -> bool: return f.p.distance_to(h().p) < 12.0).map(func(f: Foe) -> String: return str(f.k))])
		Play.S.hp = Play.max_hp()
		await secs(0.5)
	main.free_eye = true
	if A.has("later"):
		Play.S.day.t = float(A.later)
		await secs(float(A.get("then", "0")))
	if A.has("empty"):
		say("empty: out %s, laid %s, fire %s, %d fixed seen, %d loose seen" % [m.out, m.site != null, m.site != null and not m.site.burns.is_empty(), 0 if m.site == null else m.site.fixed.filter(func(f: Node3D) -> bool: return f.visible).size(), 0 if m.site == null else m.site.loose.filter(func(f: Node3D) -> bool: return f.visible).size()])
	if A.has("tell") and m.site:
		say("tree %s down %s, the way it falls %.2f" % [[m.site.tree.get("sp"), m.site.tree.get("x"), m.site.tree.get("z"), m.site.tree.get("off")], m.site.down, m.site.yaw])
		for k: String in m.v.ground.has: say("   %s: %d places" % [k, m.v.ground.has[k].size()])
		for e: Array in m.site.spots: if not m.v.net.is_free(e[1].x, e[1].z): say("   %s at %.1f, %.1f is not free, goes from %s" % [e[0], e[1].x - by.x, e[1].z - by.y, e[1].from - by if e[1].from != Vector2.INF else null])
	for go in int(A.get("times", "1")):
		for one in A.see.split(";"): await _see(m, one.strip_edges().split(":"), "" if go == 0 else str(go))
		for q in m.souls: say("%s at %.1f, %.1f: %s %s (%s %d), sits %s, %.1f s left" % [q.n, q.x - by.x, q.z - by.y, q.st, q.spot.work if q.spot else "", q.e.act, q.e.k, q.sits, q.t])
		if m.boat and m.boat.home: say("the boat at %.1f, %.1f: %.2f m/s, %s, %.0f m from where she lay" % [m.boat.b.x, m.boat.b.z, m.boat.b.v, "rowing" if not m.boat.fishes else "still", m.boat.at().distance_to(by)])
		if not m.out and not A.has("empty"): say("they are gone")
		await secs(float(A.get("gap", "7")))

## That meeting and no other today, at that one of its places.
static func meeting(id: String, n := 0) -> Wayside.Meet:
	Play.S.wayside.merge({"day": int(Play.S.day.n), "water": Waters.now, "out": {id: n}, "last": -1e6}, true)
	Wayside._day = -1
	Wayside._fresh = true
	Wayside._t = 0.0
	Wayside._deal()
	for m in Wayside.list: if m.id == id: return m
	return null

func _see(m: Wayside.Meet, q: PackedStringArray, more: String) -> void:
	var cam: Camera3D = main.cam
	h().visible = q[1].begins_with("his")
	if q[1].begins_with("his"):
		main.free_eye = false
		var e := q[2].split_floats(",")
		var p := world(m, e[0], e[1])
		await tp(p.x, p.y, m.souls[0].x if m.way else m.at.x, m.souls[0].z if m.way else m.at.z)
		await secs(0.6)
		await pic(q[0] + more)
		main.free_eye = true
		return
	if q[1].begins_with("@"):
		var s := Wayside.soul(m, q[1].substr(1))
		var a := s.yaw + (float(q[2]) if q.size() > 2 else 0.6)
		var far := float(q[3]) if q.size() > 3 else 2.4
		var c := Vector3(s.x, s.y, s.z)
		cam.global_position = c + Vector3(sin(a) * far, 1.6, cos(a) * far)
		cam.look_at(c + Vector3(0, (0.55 if s.sits else 0.85) * s.fig.size, 0))
		if q.size() > 4: cam.fov = float(q[4])
	elif q[1].begins_with("="):
		var e := q[1].substr(1).split_floats(",")
		var l := q[2].split_floats(",")
		if l.size() < 3: l = PackedFloat64Array([m.boat.b.x, m.boat.b.z, 0.8])      # "=497,175,1.7:her"
		cam.global_position = Vector3(e[0], maxf(0.0, Land.height(e[0], e[1])) + e[2], e[1])
		cam.look_at(Vector3(l[0], maxf(0.0, Land.height(l[0], l[1])) + l[2], l[1]))
		if q.size() > 3: cam.fov = float(q[3])
	elif q[1].begins_with("+"):
		var e := q[1].substr(1).split_floats(",")
		var l := q[2].split_floats(",")
		var T := Transform3D(Basis(Vector3.UP, m.boat.b.yaw), Vector3(m.boat.b.x, 0, m.boat.b.z))
		var eye := T * Vector3(e[0], e[2], e[1])
		cam.global_position = Vector3(eye.x, maxf(Waves.level(eye.x, eye.z), Land.height(eye.x, eye.z)) + e[2], eye.z)
		cam.look_at(T * Vector3(l[0], l[2], l[1]))
		if q.size() > 3: cam.fov = float(q[3])
	else:
		var e := q[1].split_floats(",")
		var l := q[2].split_floats(",")
		var p := world(m, e[0], e[1])
		var t := world(m, l[0], l[1])
		cam.global_position = Vector3(p.x, maxf(0.0, Land.height(p.x, p.y)) + e[2], p.y)
		cam.look_at(Vector3(t.x, maxf(0.0, Land.height(t.x, t.y)) + l[2], t.y))
		if q.size() > 3: cam.fov = float(q[3])
	await step(3)
	await pic(q[0] + more)
	cam.fov = 54.0

func world(m: Wayside.Meet, x: float, z: float) -> Vector2:
	if m.site: return m.site.to(x, z)
	if m.way:
		var q: Folk.Soul = m.souls[0]
		return Vector2(q.x, q.z) + Vector2(x, z).rotated(-q.yaw)
	return Vector2(m.at.x, m.at.z) + Vector2(x, z).rotated(-m.at.get("yaw", 0.0))

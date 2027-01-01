extends Bot
## Whether a village's people have their ways clear, looked at square by square instead of by a day's walk (bot=world), which finds a haystack in the way one day in five:
## nothing may stand on a square they take for free ground, every door has a way from the middle of the house to a step outside it with room for a man, and every place where somebody has something to do can be come to.
##   LIGHT=1 GODOT="--headless --fixed-fps 60" sh tools/run.sh water=new_s5 bot=village_ways       any water; at home by itself
const ROOM := 0.42      ## so much free on either side of who goes out of a door

func play() -> void:
	await secs(0.5)
	for v: Folk.Place in Folk._places:
		if v.i >= 50: continue
		await tp(v.p.focus[0] + 3.0, v.p.focus[1] + 4.0)
		while not v.laid:
			await step(1)
			await get_tree().process_frame
		var N: Net = v.net
		var on := {}
		for k in N.w * N.h:
			if N.free[k] == 0: continue
			var p := N.place(k)
			for o: Array in Things.near(p.x, p.y):
				if o.size() > 5 and o[5] == "folk" or not o[4] < -50.0 and not Folk._on_the_ground(o): continue
				var far := Vector2(o[0], o[1]).distance_to(p)
				if far < o[2] - 0.02: on["%s of %.2f at %.1f, %.1f" % [o[5] if o.size() > 5 else "?", o[2], o[0], o[1]]] = on.get("%s of %.2f at %.1f, %.1f" % [o[5] if o.size() > 5 else "?", o[2], o[0], o[1]], 0) + 1
		want(on.is_empty(), "%s: nothing stands on what they take for free ground %s" % [v.p.name, on])
		want(_through(N).is_empty(), "%s: no way of theirs goes through a wall %s" % [v.p.name, _through(N)])
		var mid := Vector2(v.fire[0].x, v.fire[0].z) if v.fire else Vector2(v.p.focus[0], v.p.focus[1])
		var shut := []
		var tight := []
		var n := 0
		var own := Folk._lots(v.p)
		for d: Village.Door in Village.doors:
			if N.at(d.x, d.z) < 0 or not own.has(d.lot) or d.lot.get("ruin") or d.y > Land.height(d.x, d.z) + 1.5: continue      # (not a neighbour's, nor one on an upper floor)
			n += 1
			var out := Vector2(sin(d.a), cos(d.a))
			var at := Vector2(d.x, d.z)
			var k := N.near(at.x + out.x * 1.3, at.y + out.y * 1.3, 0.8)
			if k < 0 or N.path(mid, N.place(k)).is_empty() or N.path(N.place(k), at - out * 1.2).is_empty(): shut.append("%s %.1f, %.1f looking %.0f" % [d.lot.get("id", "?"), d.x, d.z, rad_to_deg(d.a)])
			for u: float in [0.6, 1.0, 1.5]:
				var p := at + out * u
				for o: Array in Things.near(p.x, p.y):
					if o.size() > 5 and o[5] == "folk" or o[4] > d.y + 1.2 or o[3] < d.y + 0.4: continue
					var room: float = Vector2(o[0], o[1]).distance_to(p) - o[2]
					if room < ROOM: tight.append("%s %.1f, %.1f: %s %.2f from his middle, %.1f out" % [d.lot.get("id", "?"), d.x, d.z, o[5] if o.size() > 5 else "?", room, u])
				for w: Array in Things.walls_near(p.x, p.y):
					if w[6] > d.y + 1.2 or w[5] < d.y + 0.4: continue
					var room: float = Geometry2D.get_closest_point_to_segment(p, Vector2(w[0], w[1]), Vector2(w[2], w[3])).distance_to(p) - w[4]
					if room < ROOM - 0.12: tight.append("%s %.1f, %.1f: a wall of %.2f at %.1f, %.1f to %.1f, %.1f, %.2f from his middle, %.1f out" % [d.lot.get("id", "?"), d.x, d.z, w[4], w[0], w[1], w[2], w[3], room, u])
		want(shut.is_empty(), "%s: %d doors, one goes in and out of each %s" % [v.p.name, n, shut])
		want(tight.is_empty(), "%s: and nothing stands before one %s" % [v.p.name, tight])
		var lost := []
		for s in v.spots: if N.path(mid, Vector2(s.x, s.z)).is_empty(): lost.append("%.1f, %.1f %s" % [s.x, s.z, s.role])
		want(lost.is_empty(), "%s: %d places to be, each can be come to %s" % [v.p.name, v.spots.size(), lost])
		var under := []      # whoever is set down on a jetty as the place wakes stands on it, not on the bottom beneath
		var q: Folk.Soul = v.who[0] if v.who.size() else null
		for kind: String in v.ground.has if v.ground and q else {}: for s: Errand.Place in v.ground.has[kind]:
			if Land.height(s.x, s.z) > -0.3: continue
			q.x = s.x
			q.z = s.z
			q.y = 0.0
			if Folk._floor(q) < 0.0: under.append("%.1f, %.1f %s" % [s.x, s.z, kind])
		want(under.is_empty(), "%s: nobody stands under a jetty %s" % [v.p.name, under])

## Where a square they take for free has its middle in a wall, or the step from one to the next goes through one: an opening close by a corner let Saltvik's people out through the corner (2026-12-31).
func _through(N: Net) -> Array:
	var o := []
	for k in N.w * N.h:
		if N.free[k] == 0: continue
		var p := N.place(k)
		var y := FLOOR
		for w: Array in Things.walls_near(p.x, p.y):
			var a := Vector2(w[0], w[1])
			var b := Vector2(w[2], w[3])
			if y == FLOOR: y = maxf(Land.height(p.x, p.y), Things.slab_at(p.x, p.y, maxf(Land.height(p.x, p.y), 0.0) + 1.6))      # (a quay stands on the sea's bed)
			if w[6] > y + 1.2 or w[5] < y + 0.4: continue
			var along := (p - a).dot((b - a).normalized())
			var hit: bool = Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p) < w[4] - 0.02 and (w[4] < 1.0 or along > 0.0 and along < a.distance_to(b))      # (a town's wall ends flat at its gate)
			for n: int in [1, N.w]:
				if (n > 1 or k % N.w < N.w - 1) and k + n < N.w * N.h and N.free[k + n] and Geometry2D.segment_intersects_segment(p, N.place(k + n), a, b) != null: hit = true
			if hit: o.append("%.1f, %.1f: %.2f thick, %.1f, %.1f to %.1f, %.1f" % [p.x, p.y, w[4], w[0], w[1], w[2], w[3]])
	return o

const FLOOR := -1e9

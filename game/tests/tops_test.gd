extends Bot
## Whether he gets onto what looks as if one could stand on it (Robin, 2026-12-29): of every shape with a map (src/tops.gd) some are leapt at from four sides at a run. He is to
## come down on it, or be stopped by it, never in it, and to walk away afterwards.  sh tools/run.sh bot=tops_test [only=boulder,cart] [each=2] [out=C:/folder pic=1]
## only=inside [at=489|all=1]: along the walls within every village house, by every wall: he is never set on its roof.  only=lost n=100: dropped from above among things that stand close, in woods, on cliffs and in villages, he comes away from wherever he lands.

var made := 0
var onto := {}

func play() -> void:
	var only: PackedStringArray = main.args.get("only", "").split(",", false)
	if "lost" in only:
		await _lost()
		return
	if "roof" in only:
		await _roofs()
		return
	if "inside" in only:
		await _inside()
		return
	var each := int(main.args.get("each", "1"))
	await until(func(): return not main.busy())      # the picture is dark at first, and no key counts
	await secs(1.0)
	Play.S.day.t = 11.0
	for b in Beasts.list: b.held = true
	for n: String in Things.kinds:
		if not Tops.has(n): continue
		if only.size() and not Array(only).any(func(s): return n.begins_with(s)): continue
		var k: Things.Kind = Things.kinds[n]
		var done := 0
		for i in k.n + k.more.size():
			if done >= each: break
			var t := Things.thing(n, i)
			if not t.shown or not _fair(t): continue
			done += 1
			await _try(t)
		if main.args.has("tell") or onto.has(n) and onto[n][0] == 0: say("      %s is %.2f high, %.2f at its middle" % [n, Things.box(n)[1][2], _mid(n)])
		if done == 0 and only.size(): say("%s: none stands where it can be tried" % n)
		if onto.has(n): say("   %s: stood on it %d of %d, %.2f over the ground at the most" % [n, onto[n][0], onto[n][1], onto[n][2]])
	await _boats(only)
	say("%d leaps at %d kinds; never got onto: %s" % [made, onto.size(), ", ".join(onto.keys().filter(func(n): return onto[n][0] == 0))])

## Indoors, against each wall and along it, at a walk and in leaps (he was once lifted from a longhouse's floor to its ridge by the low roof over him).
func _inside() -> void:
	Play.S.day.t = 11.0
	var n := 0
	var seen := {}
	for d in Village.doors:
		var L: Dictionary = d.lot
		var from := Vector3(d.x, 0, d.z - 1.4)
		var room = Houses.room_at(from.x, from.z)
		if room == null or main.args.has("at") and absf(L.x - float(main.args.at)) > 4.0: continue
		var kind := "%s %s %s" % [L.get("id", ""), L.get("v", 0), L.get("m", 0)]      # one of each kind, or it takes a quarter of an hour
		if seen.has(kind) and not main.args.has("all"): continue
		seen[kind] = 1
		n += 1
		var up := ""
		seed(n)
		for way in 14:
			from.y = maxf(Build.deck(from.x, from.z, Land.height(from.x, from.z) + 0.6), Land.height(from.x, from.z))
			h().place(from, way * TAU / 14)
			main.view.yaw = way * TAU / 14
			await step(4)
			for i in 420:      # to a wall, then to and fro along it and into the corners
				key(KEY_W)
				if i > 70 and i % 24 == 0: main.view.yaw += randf_range(-1.7, 1.7)
				if i % 97 == 96: tap(KEY_SPACE)
				await step()
				if absf(h().p.x - L.x) > L.w / 2.0 or absf(h().p.z - L.z) > L.d / 2.0: break      # out by the door
				if h().on and h().on.name.begins_with("bR"):
					up = "%s at %.1f, %.1f" % [h().on.name, h().p.x, h().p.z]
					break
			key(KEY_W, false)
		if up: say("!! in the house at %.0f, %.0f he comes to stand on its roof: %s" % [L.x, L.z, up])
	want(n > 5 or main.args.has("at"), "gone along the walls of %d houses: %s" % [n, ", ".join(seen.keys())])

func _mid(n: String) -> float:
	var m := Tops.map_of(n)
	return m.top[clampi(floori(-m.z0 * m.per), 0, m.nz - 1) * m.nx + clampi(floori(-m.x0 * m.per), 0, m.nx - 1)]

## In the open, on fairly level dry ground, with room for a run at it from most sides.
func _fair(t: Things.Thing) -> bool:
	var p := t.at.origin
	if p.x > 2000.0 or Houses.room_at(p.x, p.z) != null: return false
	var g := Land.height(p.x, p.z)
	if g < 0.3 or absf(p.y - g) > 1.3: return false
	return Land.normal(p.x, p.z).y > 0.93

func _tall(t: Things.Thing) -> float: return t.at.origin.y + float(Things.box(t.name)[1][2]) * t.at.basis.y.length()

func _try(t: Things.Thing) -> void:
	var p := t.at.origin
	var s: Tops.Stone = Tops._of[t.g] if Tops.at(p.x, p.z).size() and Tops._of.has(t.g) else null
	if s == null:
		say("!! %s has no map where it stands" % t.name)
		return
	await leap_at(t.name, p.x, p.z, s.high(p.x, p.z, s.map.top), func(): return h().on != null and (h().on.g == t.g or h().on.name == t.name))

func leap_at(n: String, x: float, z: float, tall: float, is_on: Callable) -> void:
	var high := clampf(tall - Land.height(x, z), 0.0, 1.38)
	var far: float = Hero.MOVE.run * (Hero.MOVE.jump + sqrt(maxf(0.0, pow(Hero.MOVE.jump, 2.0) - 2.0 * Hero.MOVE.g * high))) / Hero.MOVE.g      # from so far off a leap at a run ends on its middle
	if main.args.has("trace"):
		say("      %s at %.2f, %.2f, ground %.2f; solids %s; walls %s" % [n, x, z, Land.height(x, z), Things.near(x, z).filter(func(q): return Vector2(q[0] - x, q[1] - z).length() < 2.0), Things.walls_near(x, z).filter(func(w): return Geometry2D.get_closest_point_to_segment(Vector2(x, z), Vector2(w[0], w[1]), Vector2(w[2], w[3])).distance_to(Vector2(x, z)) < 2.0)])
	for side in 4:
		var a := side * PI / 2.0 + 0.3
		var from := Vector2(x + sin(a) * (far + 1.2), z + cos(a) * (far + 1.2))
		if Land.height(from.x, from.y) < 0.1 or not main.clear(from.x, from.y) or Tops.bar(Tops.at(from.x, from.y), from.x, from.y, Land.height(from.x, from.y), 0.5) > Tops.NONE: continue
		h().place(Vector3(from.x, Land.height(from.x, from.y), from.y), a + PI)
		main.view.yaw = a + PI
		main.view.y = NAN
		await step(4)
		made += 1
		var most := -1e9
		var stood := false
		var sunk := 0
		var still := 0
		key(KEY_W)
		var leapt := false
		var t := 0.0
		var end := 1.7
		while t < end:
			main.view.yaw = atan2(x - h().p.x, z - h().p.z)
			var d := Vector2(h().p.x - x, h().p.z - z).length()
			if not leapt and (d < far or t > 0.9):
				tap(KEY_SPACE)
				leapt = true
			await step()
			t += F
			if d < 0.35: key(KEY_W, false)
			if is_on.call() and h().ground:
				stood = true
				most = maxf(most, h().p.y - Land.height(x, z))
			if main.args.has("trace") and int(t * 60) % 6 == 0: say("      %.2f: %.2f off, %.2f up, on %s" % [t, d, h().p.y - Land.height(x, z), h().on.name if h().on else "-"])
			sunk = sunk + 1 if _in() else 0
			if sunk > 4:
				say("!! %s: he stands in it at %.2f, %.2f (%.2f over the ground)" % [n, h().p.x - x, h().p.z - z, h().p.y - Land.height(h().p.x, h().p.z)])
				break
		key(KEY_W, false)
		await secs(0.4)
		if main.args.has("pic") and h().on != null and not onto.has(n + "+"):
			onto[n + "+"] = [1, 1, 0.0]
			await _feet("on_" + n)
		if not onto.has(n): onto[n] = [0, 0, -1e9]
		onto[n][1] += 1
		if stood:
			onto[n][0] += 1
			onto[n][2] = maxf(onto[n][2], most)
		# and away again, the way he looks
		var was := Vector2(h().p.x, h().p.z)
		var off := 0.0
		for go in 3:
			main.view.yaw = a + go * 2.1
			key(KEY_W)
			await secs(0.5)
			if h().on != null or go: tap(KEY_SPACE)
			await secs(0.7)
			key(KEY_W, false)
			off = maxf(off, was.distance_to(Vector2(h().p.x, h().p.z)))
			if off > 1.2: break
		if off < 1.2: say("!! %s: he does not come away from it (%.2f m), at %.2f, %.2f" % [n, off, h().p.x - x, h().p.z - z])

## Whether his middle is within something at his knees.
func _in() -> bool:
	var p: Vector3 = h().p
	return Tops.bar(Tops.at(p.x, p.z), p.x, p.z, p.y, Tops.STEP + 0.02) > Tops.NONE

func _boats(only: PackedStringArray) -> void:
	if only.size() and not "boat" in only: return
	for b: Dictionary in Village._boats:
		var L := []
		for i in 24:      # from the jetty beside her
			for d: float in [1.6, 2.2, 2.8, 3.4]:
				var q := Vector2(b.x + sin(i * TAU / 24) * d, b.z + cos(i * TAU / 24) * d)
				if Build.deck(q.x, q.y, 1.5) > 0.3 and Tops.floor_at(q.x, q.y, 1.5) < 0.0: L.append(q)
		if L.is_empty():
			say("   a boat at %.0f, %.0f has no jetty beside her" % [b.x, b.z])
			continue
		var q: Vector2 = L[0]
		h().place(Vector3(q.x, 1.2, q.y), atan2(b.x - q.x, b.z - q.y))
		main.view.yaw = h().yaw
		await step(5)
		key(KEY_W)
		tap(KEY_SPACE)
		await until(func(): return Vector2(h().p.x - b.x, h().p.z - b.z).length() < 0.35, 1.0)
		key(KEY_W, false)
		await secs(1.2)
		say("   from %.2f, %.2f to %.2f, %.2f" % [q.x - b.x, q.y - b.z, h().p.x - b.x, h().p.z - b.z])
		want(h().on != null and h().on.node == b.g and not h().swim, "he leapt aboard the %s at %.0f, %.0f and stands on her boards (%.2f over the sea, wet %.2f)" % ["ship" if b.big else "boat", b.x, b.z, h().p.y, h().wet])
		var rim := 0
		for i in 8: if h().on != null and h().on.high(h().p.x + sin(i * TAU / 8.0) * 0.12, h().p.z + cos(i * TAU / 8.0) * 0.12, h().on.map.top) == Tops.NONE: rim += 1
		want(rim == 0, "and not on her rail or her side (%d of 8 ways overboard)" % rim)
		# and over the side again, away from the jetty: a ship's side is higher than a step, over that he leaps
		for walks in [false, true]:
			h().place(Vector3(b.x, 0.7, b.z), h().yaw)
			await secs(0.4)
			if walks: tap(KEY_X)
			main.view.yaw = atan2(b.x - q.x, b.z - q.y)
			key(KEY_W)
			var away := func(): return h().on == null and h().ground or h().swim
			if not await until(away, 1.6):
				tap(KEY_SPACE)
				await until(away, 2.5)
			key(KEY_W, false)
			if walks: tap(KEY_X)
			want(away.call(), "he gets off her over the side at a %s (%.2f, %.2f from her middle)" % ["walk" if walks else "run", h().p.x - b.x, h().p.z - b.z])
		h().place(Vector3(q.x, 1.2, q.y), atan2(b.x - q.x, b.z - q.y))
		await secs(0.3)
		main.view.yaw = h().yaw
		key(KEY_W)
		tap(KEY_SPACE)
		await until(func(): return Vector2(h().p.x - b.x, h().p.z - b.z).length() < 0.35, 1.0)
		key(KEY_W, false)
		await secs(1.2)
		if main.args.has("pic"): await _feet("on_%s_%d" % ["ship" if b.big else "boat", int(b.x)])

## The eye low beside him, to see what his feet do.
func _feet(name_: String) -> void:
	var p: Vector3 = h().p
	var L := []
	for i in 8:
		var a: float = h().yaw + 0.9 + i * TAU / 8.0
		var at := p + Vector3(sin(a) * 2.6, 0.75, cos(a) * 2.6)
		if at.y < Land.height(at.x, at.z) + 0.25: at.y = Land.height(at.x, at.z) + 0.25
		L.append([Tops.bar(Tops.at(at.x, at.z), at.x, at.z, at.y - 0.6, 0.2) > Tops.NONE or not main.clear(at.x, at.z), i, at])
	L.sort_custom(func(a, b): return [int(a[0]), a[1]] < [int(b[0]), b[1]])
	main.hud.visible = false
	main.free_eye = true
	main.cam.look_at_from_position(L[0][2], p + Vector3(0, 0.35, 0))
	main.step(0.001)
	for i in 3: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [out, name_], 0.9)
	main.free_eye = false
	main.hud.visible = true

func _lost() -> void:
	var L := []
	for n: String in Things.kinds:
		if Tops.has(n) and not n.begins_with("stump"): for i in Things.kinds[n].n: L.append([n, i])
	var took := []
	var held := 0
	for go in int(main.args.get("n", "100")):
		var t := Things.thing(L.pick_random())
		var o := t.at.origin
		if not t.shown or o.x > 2000.0 or Land.height(o.x, o.z) < 0.3:
			continue
		var at := Vector2(o.x + randf_range(-1.5, 1.5), o.z + randf_range(-1.5, 1.5))
		h().place(Vector3(at.x, maxf(Land.height(at.x, at.y), Tops.floor_at(at.x, at.y, 1e6)) + 1.2, at.y), randf() * TAU)
		h().ground = false
		main.view.y = NAN
		await secs(0.9)
		var in_room: bool = Houses.room_at(h().p.x, h().p.z) != null and h().on == null
		var was := Vector2(h().p.x, h().p.z)
		var off := 0.0
		var t0 := secs_played
		var a := randf() * TAU
		for k in 14:
			main.view.yaw = a + k * 2.4
			key(KEY_W)
			await secs(0.25)
			if k % 2: tap(KEY_SPACE)
			var end := secs_played + 0.7
			while secs_played < end:
				await step()
				var t1 := Time.get_ticks_usec()
				Tops.aside(h().p.x + 0.05, h().p.z, h().p.y, 0.5, Vector2(h().p.x, h().p.z))
				took.append(Time.get_ticks_usec() - t1)
			off = maxf(off, was.distance_to(Vector2(h().p.x, h().p.z)))
			if off > 2.5: break
		key(KEY_W, false)
		if off < 2.5 and not in_room:
			held += 1
			say("!! held fast by %s %d at %.1f, %.1f, %.2f: came %.2f m in %.0f s (on %s)" % [t.name, t.i, h().p.x, h().p.y, h().p.z, off, secs_played - t0, h().on.name if h().on else "-"])
			await _feet("held%d" % held)
	took.sort()
	say("held fast %d times; to ask what is beside him: %d us in the middle, %d one in twenty, %d one in a hundred" % [held, took[took.size() / 2], took[took.size() * 19 / 20], took[took.size() * 99 / 100]])

## On a house: from the barrel or whatever stands by it up on the thatch, over the ridge and down on the other side.
func _roofs() -> void:
	var tried := 0
	for i in range(0, Things.count("bRoof_1"), 9):
		var t := Things.thing("bRoof_1", i)
		var o := t.at.origin
		if o.x > 2000.0 or tried >= 5: continue
		tried += 1
		var down := -t.at.basis.z.normalized()
		var top := Tops.floor_at(o.x, o.z, 1e6)
		if top < o.y - 1.0: continue
		h().place(Vector3(o.x, top + 0.4, o.z), randf() * TAU)
		main.view.y = NAN
		await secs(0.6)
		say("   on the roof at %.1f, %.1f: %.2f over the ground, on %s, a slope of %s" % [h().p.x, h().p.z, h().p.y - Land.height(h().p.x, h().p.z), h().on.name if h().on else "-", Tops.slip(h().on, h().p.x, h().p.z, h().p.y) if h().on else ""])
		await pic("roof_%d" % tried)
		var high := -1e9
		for way in 2:
			for go in [0.0, PI]:
				main.view.yaw = atan2(down.x, down.z) + go
				key(KEY_W)
				for k in 45:
					await step()
					if h().on: high = maxf(high, h().p.y - Land.height(h().p.x, h().p.z))
				key(KEY_W, false)
				if way == 0 and go == 0.0: await pic("roof_%d_b" % tried)
		await secs(1.0)
		want(h().ground and (h().on != null or absf(h().p.y - h().floor_at(h().p.x, h().p.z)) < 0.05) and not _in(), "he went over it, %.2f at the highest, and is at %.2f over the ground now, in a room: %s" % [high, h().p.y - Land.height(h().p.x, h().p.z), Houses.room_at(h().p.x, h().p.z) != null])

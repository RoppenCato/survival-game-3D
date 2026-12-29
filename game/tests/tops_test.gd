extends Bot
## Whether he gets onto what looks as if one could stand on it (Robin, 2026-12-29): of every shape with a map (src/tops.gd) some are leapt at from four sides at a run. He is to
## come down on it, or be stopped by it, never in it, and to walk away afterwards.  sh tools/run.sh bot=tops_test [only=boulder,cart] [each=2] [out=C:/folder pic=1]

var made := 0
var onto := {}

func play() -> void:
	var only: PackedStringArray = main.args.get("only", "").split(",", false)
	var each := int(main.args.get("each", "1"))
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
		if done == 0 and only.size(): say("%s: none stands where it can be tried" % n)
		if onto.has(n): say("   %s: stood on it %d of %d, %.2f over the ground at the most" % [n, onto[n][0], onto[n][1], onto[n][2]])
	await _boats(only)
	say("%d leaps at %d kinds; never got onto: %s" % [made, onto.size(), ", ".join(onto.keys().filter(func(n): return onto[n][0] == 0))])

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
	await leap_at(t.name, p.x, p.z, s.high(p.x, p.z, s.map.top), func(): return h().on != null and h().on.g == t.g)

func leap_at(n: String, x: float, z: float, tall: float, is_on: Callable) -> void:
	var high := clampf(tall - Land.height(x, z), 0.0, 1.38)
	var far: float = Hero.MOVE.run * (Hero.MOVE.jump + sqrt(maxf(0.0, pow(Hero.MOVE.jump, 2.0) - 2.0 * Hero.MOVE.g * high))) / Hero.MOVE.g      # from so far off a leap at a run ends on its middle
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
		want(h().on != null and h().on.node == b.g and not h().swim, "he leapt aboard the %s at %.0f, %.0f and stands on her boards (%.2f over the sea, wet %.2f)" % ["ship" if b.big else "boat", b.x, b.z, h().p.y, h().wet])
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

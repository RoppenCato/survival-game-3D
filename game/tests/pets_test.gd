extends Bot
## The dogs and cats of the villages (src/pets.gd): a stranger is barked at and then known, a dog keeps by its owner and sleeps by the fire, a cat goes from place to place, E pats them,
## and a swing beside one hits nothing.
##   sh tools/run.sh bot=pets_test out=C:/folder [only=stranger,pat,follow,cats,swing,night,cost,left] [place=0]
## (pat by itself may find a villager in the way, whom E speaks to first: ask for stranger,pat)

func one(kind: String, place := 0) -> Pets.Pet:
	for q in Pets.list: if q.kind == kind and q.v.i == place: return q
	return null

func at_(q: Pets.Pet, r: float, from := q.yaw) -> bool:
	for i in 24:
		var a := from + i * TAU / 24.0
		var s := Vector2(q.x + sin(a) * r, q.z + cos(a) * r)
		if q.v.net.is_free(s.x, s.y) and q.v.net.clear(s, q.at() if q.v.net.is_free(q.x, q.z) else s):
			await tp(s.x, s.y, q.x, q.z)
			look(q.x, q.z)
			return true
	return false

func close_(name_: String, c: Vector3, from: Vector3) -> void:
	if out == "": return
	var cam := get_viewport().get_camera_3d()
	for i in 3:      # the figures ask the eye whether they are seen: it is there for a moment before the picture
		main.step(0.02)
		cam.global_position = from
		cam.look_at(c)
		Fig.eye = from
	for i in 2: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [out, name_], 0.92)

func shot(name_: String, q: Pets.Pet, r := 1.6) -> void:
	var a := q.yaw + 0.8
	await close_(name_, Vector3(q.x, q.y + 0.25, q.z), Vector3(q.x + sin(a) * r, q.y + 0.75, q.z + cos(a) * r))

func play() -> void:
	var only: PackedStringArray = (main.args.get("only", "") as String).split(",", false)
	var todo := func(k: String) -> bool: return only.is_empty() or k in only
	var place := int(main.args.get("place", "0"))
	var p: Dictionary = Village.places.filter(func(o): return int(o.i) == place)[0]
	Play.S.day.t = 9.5
	await tp(p.focus[0] + 40.0, p.focus[1] + 6.0, p.focus[0], p.focus[1])
	await until(func(): return Pets.list.any(func(q): return q.v.i == place and q.v.on), 20.0)
	await secs(2.0)
	var counts := {}
	for q in Pets.list: counts[q.v.i] = counts.get(q.v.i, []) + [q.key()]
	say("  they are: %s" % counts)
	var dog := one("dog", place)
	var cat := one("cat", place)

	if dog and todo.call("stranger"):
		var last := Vector2(dog.who.x, dog.who.z)
		for i in 60 * 8:
			await step()
			var now := Vector2(dog.who.x, dog.who.z)
			if now.distance_to(last) > 0.6: say("    %s was set %.0f m further off at once, frame %d; the dog is %.1f m from him" % [dog.who.n, now.distance_to(last), i, dog.at().distance_to(now)])
			last = now
		await until(func(): return dog.does != "sleep", 60.0)      # asleep it hears a stranger only from six metres, and by day it naps now and then
		await at_(dog, 10.0)
		var barks := [0]
		Snd.heard.clear()
		if not want(await until(func(): return dog.st == "bark", 6.0), "it comes at a stranger"):
			say("    %s %s, %.1f m off, he stands on free ground: %s, %.1f over it, hunted %s, phase %s" % [dog.st, dog.does, dog.d, dog.v.net.is_free(h().p.x, h().p.z), h().p.y - dog.y, Fight.hunted(12.0), Folk._phase()])
		await secs(3.0)
		await pic("bark")
		await shot("bark_near", dog)
		await secs(2.0)
		barks[0] = Snd.heard.count("dog")
		want(barks[0] >= 1, "and barks at him (%d times)" % barks[0])
		want(dog.d < 7.0 and dog.d > 1.5, "from a distance (%.1f m)" % dog.d)
		want(await until(func(): return dog.knows, 18.0), "then it smells him and knows him")
		await pic("knows")
		want(await until(func(): return dog.st == "with", 20.0), "and goes back to %s" % dog.who.n)
		await until(func(): return dog.at().distance_to(Vector2(dog.who.x, dog.who.z)) < 4.5, 25.0)
		want(dog.at().distance_to(Vector2(dog.who.x, dog.who.z)) < 4.6, "it is with its owner (%.1f m)" % dog.at().distance_to(Vector2(dog.who.x, dog.who.z)))
		dog.met = 0.0
		await at_(dog, 9.0)
		want(await until(func(): return dog.st == "meet" and dog.d < 2.4, 9.0), "one it knows it comes to meet (%s, %.1f m)" % [dog.st, dog.d])
		await secs(1.5)
		await pic("meet")

	if dog and todo.call("pat"):
		dog.knows = true      # asked alone, he is a stranger to it yet and it keeps away from him
		for i in 8:      # it goes about with its owner, who would be spoken to first: he steps up to it from the other side, again if it has gone
			await at_(dog, 1.2, atan2(dog.x - dog.who.x, dog.z - dog.who.z))
			await secs(0.4)
			if label().begins_with("Pat"): break
		say("  E would: %s" % label())
		if want(await use("Pat"), "E pats it"):
			await secs(0.7)
			want(dog.st == "pat", "and it is patted")
			await pic("pat", {"dist": 3.2})
			await secs(3.0)

	if dog and todo.call("follow"):
		await tp(p.focus[0] + 30.0, p.focus[1] + 6.0, p.focus[0], p.focus[1])
		dog.met = 999.0
		dog.knows = true      # else it is off barking at him
		var worst := 0.0
		var far := 0
		var walks := 0
		var N := 2400 * int(main.args.get("long", "1"))
		var was_far := false
		var before := []
		var in_wall := 0
		for i in N:
			await step()
			var g := dog.at().distance_to(Vector2(dog.who.x, dog.who.z))
			worst = maxf(worst, g)
			if g > 6.0: far += 1
			before.append("%.1f:%s,%s,%.1f/%.1f,%d/%d|%s" % [g, dog.st, dog.does, dog.speed, dog.pace, dog.pi, dog.path.size(), dog.who.st])
			if before.size() > 160: before.pop_front()
			if g > 8.0 and not was_far: say("    at %d s it is %.1f m behind: %s" % [i / 30, g, range(0, before.size(), 20).map(func(k): return before[k])])
			was_far = g > 8.0
			if dog.who.st == "walk": walks += 1
			if not dog.v.net.is_free(dog.x, dog.z): in_wall += 1
			if i == 700: await shot("follow_%s" % dog.does, dog, 2.6)
		say("  in %d s with %s, who walked %d%% of them: the farthest %.1f m, over 6 m %d%%, in something %d%%" % [N / 30, dog.who.n, walks * 100 / N, worst, far * 100 / N, in_wall * 100 / N])
		want(far < N / 5, "it keeps by its owner")

	if cat and todo.call("cats"):
		say("  %s's cat has %d places: %s" % [cat.who.n, cat.spots.size(), cat.spots.map(func(s): return "%.0f, %.0f at %.2f" % [s[0], s[1], s[2]])])
		for i in cat.spots.size():
			Pets._lie_at(cat, i)
			cat.does = "sleep" if i % 2 == 0 else "sit"
			cat.t = 60.0
			await at_(cat, 3.0)
			await secs(1.5)
			await shot("cat_%d" % i, cat, 1.5)
			if i == 0: await pic("cat_from_him")
		var goes := 0
		var leaps := 0
		await tp(p.focus[0] + 25.0, p.focus[1] + 6.0, p.focus[0], p.focus[1])
		for i in 3:
			cat.t = 0.0
			await step(3)
			var was := cat.spot
			var there := await until(func():
				if cat.leap >= 0.0: leaps += 1
				return cat.st == "lie" and cat.leap < 0.0, 150.0)
			var s: Array = cat.spots[cat.spot]
			if there and cat.at().distance_to(Vector2(s[0], s[1])) < 0.4: goes += 1
			else: say("  %s, %s, leg %d of %d, %.1f m from its place %d (%s)" % [cat.st, cat.does, cat.pi, cat.path.size(), cat.at().distance_to(Vector2(s[0], s[1])), was, s])
		want(goes == 3, "it goes from place to place (%d of 3, %d frames in the air)" % [goes, leaps])
		Pets._lie_at(cat, 0)      # on its bench or crate: by the village's fire E is for the pot or the talk before the cat
		cat.t = 60.0
		cat.strokes = 0
		await at_(cat, 1.1)
		var n := 0
		for i in 6:
			await secs(0.5)
			if not label().begins_with("Stroke") or not await use("Stroke"): break
			n += 1
			await secs(0.8)
			if i == 0: await pic("stroke", {"dist": 3.0})
			await secs(3.4)
		want(n >= 1 and n <= 5, "it lets itself be stroked %d times and goes (%s)" % [n, cat.st])
		want(cat.told and cat.name_ != "", "and he knows what it is called: %s" % cat.name_)
	say(", ".join(Pets.list.map(func(q: Pets.Pet) -> String: return "%s %s %s" % [q.who.n, q.kind, q.name_])))
	want(Pets.list.all(func(q: Pets.Pet) -> bool: return q.name_ != ""), "every one of them has a name")

	if dog and todo.call("swing"):
		Play.give("woodSword", 1)
		await hand("woodSword")
		dog.knows = true
		dog.met = 999.0
		await at_(dog, 1.3)
		var foes: int = main.get("foes").size() if main.get("foes") is Array else 0
		click()
		await secs(0.25)
		await pic("swing")
		want(dog.st == "aside", "a swing beside it: it leaps aside (%s, %.1f m off)" % [dog.st, dog.d])
		await secs(1.0)
		want(dog.d > 1.8 and Fight.near == null, "nothing is struck, nothing is a foe (%.1f m, %s)" % [dog.d, Fight.near])

	if dog and todo.call("night"):
		Play.S.day.t = 22.9
		await tp(p.focus[0] + 24.0, p.focus[1] + 6.0, p.focus[0], p.focus[1])
		await until(func(): return dog.st == "night" and dog.path.is_empty(), 90.0)
		var m := 1e9
		for f in Village.fires: m = minf(m, Vector2(f.x - dog.x, f.z - dog.z).length())
		want(dog.st == "night" and m < 3.0, "at night it lies by the fire (%s, %s, %.1f m from one)" % [dog.st, dog.does, m])
		dog.knows = true
		await at_(dog, 3.4)
		await secs(1.5)
		await pic("night")
		await shot("night_near", dog)
		Play.S.day.t = 11.0

	if todo.call("near") and cat:      # a place so near that the way there is one point of the net
		await at_(cat, 6.0)
		var bad := 0
		for i in 40:
			Pets._stop(cat)
			cat.ask = 0.0
			Pets._found = false
			Pets._off(cat, cat.at() + Vector2(sin(i * 0.7), cos(i * 0.7)) * (0.15 + i * 0.04), 0.6)
			await step(4)
			if cat.path.size() == 1: bad += 1
		want(bad == 0, "no way of a single point (%d of 40)" % bad)

	if todo.call("cost"):
		var q0 := dog if dog else cat
		await at_(q0, 4.0)
		var all := 0
		var most := 0
		for i in 300:
			await step()
			var t0 := Time.get_ticks_usec()
			Pets.tick(1.0 / 120.0, h())      # with the frame's own, some 100 a second
			var t := Time.get_ticks_usec() - t0
			all += t
			most = maxi(most, t)
		say("  a frame of them all: %d microseconds, the dearest %d; %s" % [all / 300, most, Pets.state()])

	if todo.call("left") and dog:      # its owner goes to sea with him: somebody else has it, and it is asked for by that one's name
		var was: String = dog.who.n
		Folk.leaves(was)
		await secs(0.5)
		await at_(dog, 1.2)
		say("  %s's dog is now %s's; the prompt is '%s'" % [was, dog.who.n, Play.what().label if Play.what() else ""])
		want(dog.who.n != "" and dog.who.n != was, "the dog of one who has left has somebody")

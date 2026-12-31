extends Bot
## The wolf laid on the village's altar lies there, whatever he does as he lays it (Robin, 2026-12-31: "when putting the wolf on the alter, it floats away into the village").
##   sh tools/run.sh chapter=1 bot=altar_wolf [only=still,run,jump,dodge,strike,soon,talk,torch,saved,twice] out=C:/folder

func _mid(b: Foe) -> Vector3:
	var o := Vector3.ZERO
	var F := b.fig.fall
	for p: Vector3 in F.p: o += p
	return o / F.p.size()

## Many, quickly: from any side, near and far, standing and going.
func _many(n: int) -> void:
	var a: Dictionary = Ch1.altar()
	seed(int(main.args.get("seed", 1)))
	for i in n:
		Play.S.c1.blot = 1
		Play.hush()
		Fight.set_down()
		var r := randf() * TAU
		var far_ := randf_range(0.0, 3.3)
		await tp(a.x + sin(r) * 6.0, a.z + cos(r) * 6.0, a.x, a.z)
		var b: Foe = Beasts.make("wolf", h().p.x + 0.8, h().p.z + 0.6, {"once": true})
		if randf() < 0.3: b.size = 1.16
		b.hurt(999.0, h().p, 1.0)
		await secs(1.2)
		Fight.take_up(b)
		await secs(1.5)
		await tp(a.x + sin(r) * far_, a.z + cos(r) * far_, a.x + randf_range(-3, 3), a.z + randf_range(-3, 3))
		await secs(randf_range(0.7, 1.2))
		if main.args.has("back"):      # the game opened with it on his shoulders
			Fight._load = b
			var kept: Array = Fight.keep().filter(func(q: Dictionary) -> bool: return q.on == "back")
			Beasts.gone(b)
			await step(2)
			Fight.put_back(kept)
			b = Fight.carrying()
			await step(randi() % 60)
		var goes: int = [0, KEY_W, KEY_A, KEY_S, KEY_D].pick_random()
		if goes: key(goes)
		await step(randi() % 20)
		var at: Vector3 = h().p - Vector3(a.x, a.y, a.z)
		if label() != "Lay it on the altar":
			if goes: key(goes, false)
			Beasts.gone(b)
			continue
		tap(KEY_E)
		var most := 0.0
		var told := ""
		for m in 14:
			await secs(0.25)
			var q := _mid(b) - Vector3(a.x, a.y, a.z)
			if m % 2: told += " %.1f,%.1f,%.1f" % [q.x, q.y, q.z]
			if m > 4: most = maxf(most, Vector2(q.x, q.z).length())
			if m == 5 and goes: key(goes, false)
		if most > 0.8 or b.fig.fall == null: want(false, "%d: he at %.1f,%.1f,%.1f going %d: %.1f m:%s" % [i, at.x, at.y, at.z, goes, most, told])
		Beasts.gone(b)
		await step(3)
	say("%d tried" % n)

func play() -> void:
	await secs(1.0)
	var a: Dictionary = Ch1.altar()
	Play.S.day.t = 13.0
	if main.args.has("many"):
		await _many(int(main.args.many))
		return
	var n := 0
	for w: String in str(main.args.get("only", "still,run,jump,dodge,strike,soon,talk,torch,saved,twice,leader,night,home,fire,set,table")).split(","):
		n += 1
		if w == "cave":      # felled in the wolves' cave and carried out: such a one it was
			await tp(Cave.MOUTH.x, Cave.MOUTH.z)
			Cave.enter()
			await until(func() -> bool: return Cave.inside() and UI.fading == null, 8.0)
			await secs(1.0)
			var it: Variant = null
			for q: Dictionary in Cave.it.wolves: if q.b.alive: it = q.b
			if not want(it != null, "a wolf in the cave"): continue
			await tp(it.p.x + 0.8, it.p.z + 0.4, it.p.x, it.p.z)
			it.hurt(999.0, h().p, 1.0)
			await secs(1.8)
			for t in 5:
				if Fight.carrying() == it: break
				var c := _mid(it)
				await tp(c.x + 0.7, c.z + 0.3, c.x, c.z)
				await step(3)
				say("by it: %s, hp %.0f, %s" % [label(), Play.S.hp, it.st])
				if not await use("Take it up"): await secs(0.6)
				await secs(1.8)
			say("felled in the cave, on him: %s" % [Fight.carrying() == it])
			if Fight.carrying() != it: continue
			Cave.leave()
			await until(func() -> bool: return not Cave.inside() and UI.fading == null, 8.0)
			for how: String in ["set down", "laid"]:
				if how == "laid":
					Fight.take_up(it)
					await secs(1.6)
				await tp(a.x + 2.0, a.z + 1.5, a.x, a.z)
				await secs(1.0)
				if how == "set down":
					Fight.set_down()
				else:
					want(label() == "Lay it on the altar", "at the stones: " + label())
					tap(KEY_E)
				await secs(1.0)
				var from := _mid(it)
				var way := ""
				for i in 20:
					await secs(0.3)
					if i % 3 == 0: way += " %.1f" % _mid(it).distance_to(from)
				want(_mid(it).distance_to(from) < 0.6 and _mid(it).distance_to(h().p) < 4.0, "a wolf out of the cave, %s, stays there:%s" % [how, way])
				await pic("w_cave_" + how.replace(" ", ""), {"dist": 7.0, "pitch": 0.35})
			Beasts.gone(it)
			continue
		if w == "opened":      # laid there when the game was opened
			var c: Foe = Beasts.make("wolf", a.x, a.z, {"once": true})
			c.hp = 0
			c.st = "dead"
			Ch1._lay_wolf(c)
			var last := ""
			for i in 24:
				await secs(0.25)
				if c.fig == null or c.fig.fall == null: last += " none"
				elif i % 4 == 0: last += " %.2f/%.2f" % [Vector2(_mid(c).x - a.x, _mid(c).z - a.z).length(), _mid(c).y - a.y]
			say("opened:" + last)
			await tp(a.x + 3.0, a.z + 3.0, a.x, a.z)
			await pic("w_opened", {"dist": 6.0, "pitch": 0.3})
			Beasts.gone(c)
			continue
		Play.S.c1.blot = 1
		Play.hush()
		Fight.set_down()
		await secs(0.7)
		var r := 0.9 * n
		var near := 4.0 if w == "soon" else 9.0
		await tp(a.x + sin(r) * near, a.z + cos(r) * near, a.x, a.z)
		var b: Foe = Beasts.make("wolf", h().p.x + 0.8, h().p.z + 0.6, {"once": true})
		if w == "leader": b.size = 1.16
		if w == "night":
			b.night = true
			b.hx = a.x + 60.0
			b.hz = a.z
		if w == "home":
			b.once = false
		if w == "fire": b.fire = 3.0
		b.hurt(999.0, h().p, 1.0)
		await secs(12.0 if w == "long" else 1.6)
		if w == "torch": tap(KEY_T)
		if w == "under": b.fig.fall._under = true
		if w == "set":      # taken up, set down, taken up again somewhere else
			Fight.take_up(b)
			await secs(1.6)
			await tp(a.x + sin(r) * 18.0, a.z + cos(r) * 18.0, a.x, a.z)
			await secs(0.5)
			tap(KEY_E)
			await secs(float(main.args.get("rest", 2.5)))
		if w == "table":
			var t: Variant = Things.tables.filter(func(q: Variant) -> bool: return Vector2(q.x - a.x, q.z - a.z).length() < 60.0)[0]
			say("table %.1f m off" % Vector2(t.x - a.x, t.z - a.z).length())
			var c: Foe = Beasts.make("boar", t.x + 2.0, t.z + 1.0, {"once": true})
			await tp(t.x + 1.5, t.z + 1.5, t.x, t.z)
			c.hurt(999.0, h().p, 1.0)
			await secs(1.6)
			Fight.take_up(c)
			await secs(1.6)
			Fight.lay(t)
			await secs(1.6)
			await tp(b.p.x + 0.8, b.p.z + 0.6, b.p.x, b.p.z)
		Fight.take_up(b)
		await secs(0.55 if w == "soon" else 1.6)
		if w == "saved":
			Play.save()
		for i in 600:
			look(a.x, a.z)
			if label() == "Lay it on the altar": break
			key(KEY_W)
			await step()
		if not w in ["run", "jump", "dodge"]: key(KEY_W, false)
		tap(KEY_E)
		if w == "jump": tap(KEY_SPACE)
		if w == "dodge": tap(KEY_Q)
		if w == "strike": click()
		if w == "twice":
			tap(KEY_E)
			await step(2)
			tap(KEY_E)
		await secs(0.3)
		if w == "talk": for i in 6:
			tap(KEY_E)
			await step(3)
		if w == "run":
			look(a.x + 40.0, a.z)
		var far := 0.0
		var told := ""
		for i in 48:
			await secs(0.25)
			var m := _mid(b)
			var d := Vector2(m.x - a.x, m.z - a.z).length()
			if i in [1, 3, 5, 7, 9, 15, 31, 47]: told += " %.2f/%.2f" % [d, m.y - a.y]
			if i > 6: far = maxf(far, d)
			if i == 14: key(KEY_W, false)
			if i == 20: tap(KEY_E)
		want(Play.S.c1.blot == 2 and far < 1.2, "%s: it lies on the stones; blot %s, on him %s, farthest %.2f m;%s" % [w, Play.S.c1.blot, Fight.carrying() != null, far, told])
		await pic("w_" + w, {"dist": 6.0, "pitch": 0.3})
		Beasts.gone(b)
		await secs(0.3)

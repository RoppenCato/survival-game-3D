extends Bot
## The crawler in the cave (Stan, 2026-12-29):   sh tools/run.sh bot=troll_crawl out=C:/folder [only=rock,drop,shot,torch,men] [n=8]
## rock: from the roof of many places it goes over walls and roof toward him, and never leaves the rock nor sinks into it. drop: he stands still and it comes down on him; he steps aside and it lies open. shot: an arrow has it down.
## torch: held at it, it keeps off a while. men: fights, by one who knows how.

var spots: Array = []

func play() -> void:
	Play.wear()
	await tp(Cave.MOUTH.out.x, Cave.MOUTH.out.z)
	await secs(1.0)
	Cave.enter()
	await secs(2.5)
	Cave.it.eye = 1.0
	Cave.it.wolves.clear()
	for b: Foe in Beasts.list.duplicate(): Beasts.gone(b)
	var L := Cave.path()
	for i in range(2, L.size() - 1):
		if Cave._wide_at(L[i].x, L[i].z) > 1.6: spots.append(L[i])
	say("%d places" % spots.size())
	var only: Array = Array(String(main.args.get("only", "rock,drop,shot,torch")).split(","))
	if only.has("rock"): await _rock()
	if only.has("drop"): await _drop()
	if only.has("shot"): await _shot()
	if only.has("torch"): await _light()

func _one(q: Dictionary, o := {}) -> TrollCrawler:
	for b: Foe in Beasts.list.duplicate(): Beasts.gone(b)
	var opt := {"once": true, "roof": true}
	opt.merge(o, true)
	return Trolls.spawn("crawler", q.x, q.z, opt)

func _him(q: Dictionary) -> void:
	h().place(Vector3(q.x, Cave.stands(q.x, q.z), q.z), 0.0)
	h().v = Vector3.ZERO
	h().shove = null
	Fight.heal_to(100.0)

func _rock() -> void:
	var lost := 0
	var worst := 0.0
	var arrived := 0
	var tried := 0
	for i in spots.size() - 3:
		_him(spots[i])
		main.view.yaw = 0.0
		var b := _one(spots[i + 3])
		if not b.on_rock:
			say("no roof at %d" % i)
			continue
		tried += 1
		var far := 0.0
		var was := b.p
		var came := false
		var n := 0
		b._stalk()
		for s in 60 * 20:
			main.view.yaw = b.yaw + PI + atan2(b.p.x - h().p.x, b.p.z - h().p.z)      # he does not look at it
			main.view.yaw = atan2(h().p.x - b.p.x, h().p.z - b.p.z)
			await step()
			if b.st in ["wind", "strike"] or b.d < 3.0 and not b.on_rock: break
			if not b.on_rock:
				was = b.p
				continue
			var f := TrollCrawler.field(b.hold_on)
			worst = maxf(worst, absf(f - 0.5))
			far += b.p.distance_to(was)
			was = b.p
			n += 1
			if absf(f - 0.5) > 0.48: lost += 1
		came = b.st in ["wind", "strike"] or b.d < 7.0      # it leaps from eight
		if came: arrived += 1
		if s_talk: say("%d: went %.1f m in %.1f s, %s at %.1f m, up %.1f, normal %s" % [i, far, n / 60.0, b.st, b.d, b.p.y - h().p.y, b.nup])
	want(lost < 20 and arrived >= tried * 0.8, "goes over rock: %d of %d came to him, off the rock in %d moments, worst %.2f" % [arrived, tried, lost, worst])

var s_talk := true

func _drop() -> void:
	var hit := 0
	var miss := 0
	var open_ := 0
	var tried := 0
	var asides := 0
	for i in range(0, spots.size() - 2, 2):
		for aside in [false, true]:
			_him(spots[i])
			var b := _one(spots[i + 1])
			if not b.on_rock: continue
			if aside: asides += 1
			else: tried += 1
			b._stalk()
			var was := Fight.hp()
			var moved := false
			var went := false
			for s in 60 * 20:
				main.view.yaw = atan2(h().p.x - b.p.x, h().p.z - b.p.z)
				if aside and b.st == "fly" and not moved:
					moved = true
					h().v = Vector3.ZERO
					var u := Vector3(sin(b.yaw + 1.5), 0, cos(b.yaw + 1.5))
					for sg: float in [1.0, -1.0]:
						var e: Vector3 = h().p + u * 2.6 * sg
						if Cave._wide_at(e.x, e.z) > 0.5 and absf(Cave.stands(e.x, e.z) - h().p.y) < 1.2:
							went = true
							h().place(Vector3(e.x, Cave.stands(e.x, e.z), e.z), 0.0)
							break
				await step()
				if b.st == "land" or b.st == "rest": break
			var hurt_ := Fight.hp() < was - 1.0
			if aside:
				if not went:      # no room there to step aside in, or it came down of itself
					asides -= 1
					continue
				if not hurt_: miss += 1
				else: say("%d: %s at %.1f m, hp %.0f of %.0f, %s" % [i, b.st, b.d, Fight.hp(), was, b.last_n])
				if b.open > 0.3: open_ += 1
			elif b.last_n != "coil": tried -= 1      # it came along the floor
			elif hurt_: hit += 1
			else: say("%d: missed him who stood: %s at %.1f m, he %.1f from %.1f" % [i, b.st, b.d, h().p.y, b.p.y])
			if i == 4 and not aside:
				await secs(0.1)
				main.shot("%s/drop.png" % out) if main.has_method("shot") else null
	want(tried > 4 and hit >= tried - 1, "comes down on him who stands: %d of %d" % [hit, tried])
	want(asides > 3 and miss >= asides - 1 and open_ >= miss - 1, "misses him who steps aside: %d of %d, and lies open %d times" % [miss, asides, open_])

func _shot() -> void:
	_him(spots[3])
	var b := _one(spots[4])
	b._stalk()
	await secs(0.5)
	var was := b.p.y
	b.finds(b.p + Vector3(0, -3, 0), b.p + Vector3(0, 1, 0))
	b.hurt(20.0, h().p, 1.0, {"him": true})
	await secs(2.0)
	want(b.st == "down" and was - b.p.y > 1.0 and b.alive, "an arrow brings it down %.1f m and it lies there (%s)" % [was - b.p.y, b.st])
	b = _one(spots[4])
	b.hurt(500.0, h().p, 1.0, {"him": true})
	await secs(2.5)
	want(absf(b.p.y - Cave.stands(b.p.x, b.p.z)) < 0.2 and not b.alive, "dead, it falls to the floor (%.2f over it)" % (b.p.y - Cave.stands(b.p.x, b.p.z)))

func _light() -> void:
	var q: Dictionary = spots[5]
	_him(q)
	Play.S.torch_on = true
	h().torch_on = true
	await secs(0.2)
	say("torch lit: %s" % Fight.torch_lit())
	var b := _one(spots[6], {"roof": false})
	b.st = "rouse"
	b.roared = true
	b.t = 0.1
	var off := 0.0
	var first := -1.0
	for s in 60 * 14:
		h().yaw = atan2(b.p.x - h().p.x, b.p.z - h().p.z)
		main.view.yaw = h().yaw
		await step()
		if b._shy: off += 1.0 / 60.0
		if first < 0.0 and b.st == "wind": first = s / 60.0
		if first > 0.0: break
	want(off > 1.5 and first > 0.0, "the torch holds it off %.1f s; then it comes, after %.1f" % [off, first])

extends "res://tests/troll_fight.gd"
## What the bigger trolls do of their own, outside a fight (Stan, 2026-12-29):   sh tools/run.sh bot=troll_ways out=C:/folder only=hill,dawn,still,snuff,folk
## hill: the rime-thurs is a hill by day, rises at dusk, is seen, and lies down again. dawn: held in a fight until the sun comes he is a stone. still: the lean one stands as long as he is looked at and comes nearer when he is not.
## old: the very old one comes up, strikes with each blow he has and goes, seen from the player's eye (out=); afoot: he walks by in the distance, and looks. row: every blow of `who` in pictures (out=).
## snuff: he puts the torch out, goes off, and stands there as a stone again. folk: the tussar go, sit, tend and speak as Folk asks them to.

func play() -> void:
	N = 1
	rng.seed = int(main.args.get("seed", "5"))
	Fight.start()
	Beasts.tick(0.0)
	Arena.O.wear = "wolf"
	Arena.O.arms = ["ironSword"]
	Arena.O.who = {"thurs": 1}
	Arena.start()
	Arena._room_for({"thurs": 1})
	he(["ironSword"], "wolf")
	for p: String in String(main.args.get("only", "hill,dawn,still,snuff,folk")).split(","):
		say("== " + p)
		await call("_" + p)

func _free_one(kind: String, off: float, o := {}) -> Troll:
	for b: Foe in Beasts.list.duplicate(): Beasts.gone(b)
	Arena.foes = []
	Arena.st = "rest"
	var opt := {"once": true, "roam": 6.0}
	opt.merge(o, true)
	Play.S.hp = Play.max_hp()
	main.hero.down = false
	main.hero.place(Arena.at + Vector3(0, 0, off / 2.0), PI)
	main.view.yaw = PI
	return Trolls.spawn(kind, Arena.at.x, Arena.at.z - off / 2.0, opt)

func _until(b: Troll, states: Array, most_: float) -> float:
	var s := 0.0
	while not b.st in states and s < most_:
		await beat()
		s += T
	return s if b.st in states else -1.0

func _hill() -> void:
	Play.S.did.erase("seen:thurs")
	Sky3.to(12.0)
	var b := _free_one("thurs", 40.0)
	await beat(30)
	want(b.st == "hill" and Things.is_solid(b.stone), "by day he is a hill, and one cannot walk through it (%s)" % b.st)
	var hp := b.hp
	b.hurt(50.0, h().p, 1.0, {"him": true})
	want(b.hp == hp and b.st == "hill", "and nothing wakes him")
	Sky3.to(23.0)
	var s := await _until(b, ["up"], 30.0)
	want(s >= 0.0, "at dusk he rises, after %.1f s" % s)
	s = await _until(b, ["graze"], 20.0)
	want(s >= 0.0, "and is up after %.1f s" % s)
	want(b.stone.is_empty(), "where he lay the way is open")
	var from := b.p
	s = 0.0
	while s < 60.0 and not Play.S.did.has("seen:thurs"):
		main.view.yaw = atan2(b.p.x - h().p.x, b.p.z - h().p.z)
		b.see = 1.0
		await beat()
		s += T
	want(Play.S.did.has("seen:thurs"), "seen on his way after %.1f s, %.1f m from where he lay" % [s, b.p.distance_to(from)])
	Sky3.to(10.0)
	s = await _until(b, ["lies"], 40.0)
	want(s >= 0.0, "when the day comes he lies down, after %.1f s" % s)
	s = await _until(b, ["hill"], 20.0)
	want(s >= 0.0 and Things.is_solid(b.stone), "and is a hill again after %.1f s" % s)
	Sky3.to(23.0)

func _dawn() -> void:
	Sky3.to(23.0)
	var b := _free_one("thurs", 14.0)
	var s := await _until(b, ["close", "wind"], 60.0)
	want(s >= 0.0, "he turns on one who comes too near, after %.1f s" % s)
	Sky3.to(10.0)
	Fight.heal_to(9999.0)
	s = await _until(b, ["stone"], 30.0)
	want(s >= 0.0, "the sun finds him in a fight: a stone after %.1f s" % s)
	want(b.turned >= 0.0 and not b.stone.is_empty() or b.st == "stone", "and there he stays")
	Sky3.to(23.0)

func _eyes_on(b: Troll, on: bool) -> void:
	var y := atan2(b.p.x - h().p.x, b.p.z - h().p.z) + (0.0 if on else PI)
	main.view.yaw = y
	h().yaw = y

func _still() -> void:
	Sky3.to(23.0)
	var b := _free_one("jutul", 18.0)
	b.see = 30.0
	for i in 300:
		_eyes_on(b, true)
		await step()
	want(b.st == "still", "looked at he is a stone among others for 5 s at %.0f m (%s)" % [b.d, b.st])
	var from := b.p
	for i in 120:
		_eyes_on(b, true)
		await step()
	want(b.p.distance_to(from) < 0.02, "and does not stir: %.2f m" % b.p.distance_to(from))
	b._watched = 0.0
	for i in 240:
		_eyes_on(b, false)
		await step()
		if b.st != "still": break
	want(b.p.distance_to(from) > 2.0, "behind his back he comes nearer: %.1f m in 4 s (%s, %.1f m off)" % [b.p.distance_to(from), b.st, b.d])
	from = b.p
	for i in 60:
		_eyes_on(b, true)
		await step()
	var stops := b.p.distance_to(from)
	want(stops < 0.9 and (b.st == "still" or b.d < 6.0), "and stops when he looks: %.2f m (%s)" % [stops, b.st])
	for i in 900:
		_eyes_on(b, false)
		await step()
		if b.st != "still": break
	want(b.st != "still", "until he is at his shoulder: %s, %.1f m off" % [b.st, b.d])

func _snuff() -> void:
	Sky3.to(23.0)
	var b := _free_one("jutul", 9.0)
	he(["ironSword"], "wolf")
	Play.S.torch_on = true
	Play.wear()
	for i in 4: await step()
	want(Fight.torch_lit(), "his torch burns")
	b._wakes(0.0)
	b.wk = 0.3
	var s := 0.0
	var saw := {}
	while Fight.torch_lit() and s < 30.0:
		_eyes_on(b, true)
		Play.S.hp = Play.max_hp()
		await step()
		s += 1.0 / 30.0
		if main.args.has("tell") and int(s * 30.0) % 30 == 0: say("%s %s p %.1f %.1f him %.1f %.1f v %.1f yaw %.2f to %.2f cd %.1f" % [b.st, b.last_n, b.p.x - Arena.at.x, b.p.z - Arena.at.z, h().p.x - Arena.at.x, h().p.z - Arena.at.z, b.v, b.yaw, atan2(h().p.x - b.p.x, h().p.z - b.p.z), b.cd])
		saw[b.st + b.last_n] = saw.get(b.st + b.last_n, 0) + 1
	if s >= 30.0: say(str(saw) + " d %.1f, at peace %s, leash %.0f" % [b.d, Beasts.at_peace(), b.leash])
	want(not Fight.torch_lit(), "he puts it out after %.1f s" % s)
	var from: float = b.d
	s = 0.0
	while b.st != "still" and s < 12.0:
		await step()
		s += 1.0 / 30.0
	want(b.st == "still" and b.d > from + 2.0, "and goes off into the dark: %s, %.1f m away after %.1f s (%.1f before)" % [b.st, b.d, s, from])

class Soul_: 
	var fig: Fig
	var x := 0.0
	var y := 0.0
	var z := 0.0
	var yaw := 0.0

func _folk() -> void:
	Sky3.to(12.0)
	for b: Foe in Beasts.list.duplicate(): Beasts.gone(b)
	for who_: String in ["stokk", "mosa", "kvist", "grastein", "harung"]:
		var q := Soul_.new()
		q.fig = Trolls.person(who_)
		main.add_child(q.fig)
		q.x = Arena.at.x
		q.z = Arena.at.z
		var seen := []
		var worst := 0.0
		for o: Dictionary in [{}, {"v": 1.2}, {"sit": {"x": 0}, "floor": func(_a: float, _b: float) -> float: return Land.height(Arena.at.x, Arena.at.z)}, {"talk": "says", "who": h().p}, {"sit": true, "talk": "says", "who": h().p}, {"work": "tend"}, {"v": 4.0}]:
			for i in 40:
				q.x += sin(q.yaw) * o.get("v", 0.0) / 30.0
				q.z += cos(q.yaw) * o.get("v", 0.0) / 30.0
				q.y = Land.height(q.x, q.z)
				Man.worker(q, 1.0 / 30.0, h(), o)
				await step()
			var m: TrollFolk = q.fig.man
			seen.append(m._now)
			if o.get("v", 0.0) > 0.0: for f in m.on.soles: if f.down: worst = maxf(worst, absf(f.at.y - Land.height(f.at.x, f.at.z)))
		want(seen == ["idle", "walk", "sit", "talk", "sit_talk", "tend", "run"], "%s: %s" % [who_, seen])
		want(worst < 0.05, "his feet stand on the ground: %.2f" % worst)
		q.fig.queue_free()

## The very old one's whole visit, in pictures from the player's eye.
func _old() -> void:
	for b: Foe in Beasts.list.duplicate(): Beasts.gone(b)
	Arena.O.who = {"old": 1}
	Arena._room_for({"old": 1})
	he(["ironSword"], "wolf")
	Play.S.torch_on = main.args.get("torch", "1") != "0"
	Play.wear()
	Arena.begin({"old": 1})
	var b := them() as TrollOld
	b.dm = 0.0
	b.cd = 99.0
	main.hero.place(Arena.at + Vector3(0, 0, 3.0), PI)
	main.view.yaw = PI
	var shot := func(name_: String, secs_: float) -> void:
		var s := 0.0
		while s < secs_:
			await beat()
			s += T
			b.cd = 99.0
		await pic(name_, {"pitch": 0.02})
	await _until(b, ["up"], 5.0)
	await shot.call("old_1_hand", 1.9)
	await shot.call("old_2_hands", 2.6)
	await shot.call("old_3_brow", 3.0)
	await shot.call("old_4_up", 4.4)
	await _until(b, ["roar"], 9.0)
	await shot.call("old_5_roar", 1.7)
	await _until(b, ["hold"], 9.0)
	await shot.call("old_6_hold", 3.0)
	for q: Array in [["slam", [1.7, 0.5, 0.8]], ["sweep", [1.6, 0.6, 0.4]], ["breath", [2.0, 1.2]]]:
		for e: Dictionary in b.K.atk: b.ready_at[e.n] = 0.0 if e.n == q[0] else 1e9
		b._strikes_at((main.hero.p - b.base).dot(b._l()), main.hero)
		var i := 0
		for w: float in q[1]:
			await shot.call("old_7_%s%d" % [q[0], i], w)
			i += 1
		var w := b.fig.bone("hand" + b._side).origin
		say("%s: hand %s at %s, he at %s, d %.1f" % [q[0], b._side, w, main.hero.p, b.d])
		await _until(b, ["hold"], 9.0)
		b.cd = 99.0
	b._takes_back("R")
	await shot.call("old_8_snatch", 1.6)
	await _until(b, ["hold"], 9.0)
	b.hurt(99999.0, main.hero.p)
	await shot.call("old_9_looks", 3.0)
	await shot.call("old_9_sinks", 7.0)
	await shot.call("old_9_last", 2.4)
	want(await _until(b, ["gone"], 6.0) >= 0.0, "he is gone")

## He goes by.
func _afoot() -> void:
	for b: Foe in Beasts.list.duplicate(): Beasts.gone(b)
	Arena.foes = []
	Arena.st = "rest"
	Sky3.to(float(main.args.get("hour", "20.6")))
	var far := float(main.args.get("far", "70"))
	var a := Arena.at + Vector3(-34, 0, -far)
	var b := TrollOld.goes(Vector3(a.x, Land.height(a.x, a.z), a.z), Vector3(a.x + 90.0, 0, a.z))
	main.hero.place(Arena.at, PI)
	main.view.yaw = PI
	var was := b.p
	for i in 5:
		await secs(6.0)
		await pic("afoot_%d" % i, {"pitch": -0.05})
		say("%s, went %.1f m in 6 s, feet %s" % [b.st, b.p.distance_to(was), b.body.soles.map(func(q: TrollBody.Sole) -> String: return "%.1f" % q.high)])
		was = b.p

## What each costs the card, near (he fills the picture) and a little off: with him and without him, turn by turn, so that whatever else runs on the computer falls on both.     W=3440 H=1440
func _cost() -> void:
	var rid := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid, true)
	Sky3.pace = 0.0
	for kind: String in ["brute", "crawler", "jutul", "thurs", "old", "stokk"]:
		for b: Foe in Beasts.list.duplicate(): Beasts.gone(b)
		var f := Trolls.dress(Fig.beast("troll_" + kind))
		main.add_child(f)
		var high: float = {"brute": 3.6, "crawler": 1.6, "jutul": 4.4, "thurs": 10.5, "old": 32.0, "stokk": 2.3}[kind]
		var line := []
		for off: float in [1.1, 3.5]:
			f.position = Arena.at + Vector3(0, 0, -high * off - 1.0)
			main.hero.place(Arena.at + Vector3(0, 0, 1.0), PI)
			main.view.yaw = PI
			await step(20)
			var sum := [0.0, 0.0]
			var L := [[], []]
			for turn in 24:
				var on := turn % 2 == 0
				f.visible = on
				for i in 6:
					f.tick(0.016)
					await step()
					await RenderingServer.frame_post_draw
					if i >= 3: L[0 if on else 1].append(RenderingServer.viewport_get_measured_render_time_gpu(rid))
			for i in 2:
				L[i].sort()
				sum[i] = L[i][L[i].size() / 2]
			line.append("%.2f ms (%.2f without him)" % [sum[0] - sum[1], sum[1]])
		var tris := 0
		for m: MeshInstance3D in f.parts.values(): for k in m.mesh.get_surface_count(): tris += m.mesh.surface_get_array_index_len(k) / 3
		say("%s: %d triangles; near %s, further off %s" % [kind, tris, line[0], line[1]])
		f.queue_free()

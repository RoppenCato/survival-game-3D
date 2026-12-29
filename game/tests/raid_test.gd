extends "res://tests/fight_test.gd"
## What the men of a guarded place see, hear and tell each other (src/raid.gd, src/raid_men.gd, docs/raid-3d.md):  sh tools/run.sh bot=raid_test

func beat(n := 1) -> void:
	for i in n:
		Raid.tick(T)
		await super(1)

func clean(night := 0.0) -> void:
	for m: RaidMen in Raid.men.duplicate(): Beasts.gone(m.b)
	Arena.clear()
	Raid.start()
	he(["ironSword"])
	Main.it.hands.sneak_on = false
	Main.it.sky.now.night = night
	Main.it.sky.now.mist = 0.0
	main.hero.place(Arena.at + Vector3(0, 0, 60), PI)

func at(x: float, z: float) -> Vector3: return Vector3(Arena.at.x + x, Land.height(Arena.at.x + x, Arena.at.z + z), Arena.at.z + z)

## One who looks along +z from the middle.
func guard(kind := "axeman", x := 0.0, z := 0.0, o := {}) -> RaidMen: return Raid.man(kind, Arena.at.x + x, Arena.at.z + z, {"face": 0.0, "light": false}.merged(o, true))

func play() -> void:
	rng.seed = int(main.args.get("seed", "5"))
	seed(int(main.args.get("seed", "5")))
	Fight.start()
	Beasts.tick(0.0)
	Arena.O.wear = "rags"
	Arena.O.arms = ["ironSword"]
	Arena.start()
	Main.it.sky.hour = 12.0
	_eyes()
	await _notice()
	await _voice()
	await _silent()
	await _forgets()
	clean()

func _eyes() -> void:
	clean()
	var m := guard()
	var see := func(x: float, z: float, bent := false, lit := false) -> bool: return m.sees(at(x, z), bent, lit) > 0.0
	want(see.call(0, 28) and not see.call(0, 32), "by day he sees 30 m")
	want(not see.call(0, -5), "nothing behind him")
	want(see.call(14, 2) and not see.call(20, 2), "to the side half as far")
	want(see.call(0, 16, true) and not see.call(0, 20, true), "one who goes bent from 18 m")
	Main.it.sky.now.night = 1.0
	want(see.call(0, 10) and not see.call(0, 13), "by night 11 m")
	want(see.call(0, 20, false, true), "and one with a torch from 22")
	m.mood = "asleep"
	want(not see.call(0, 2), "asleep he sees nothing")

func _notice() -> void:
	for q: Array in [[3.0, 0.2, 1.2], [25.0, 1.2, 3.2]]:
		clean()
		var m := guard()
		main.hero.place(at(0, q[0]), PI)
		var t := 0.0
		while m.mood != "roused" and t < 9.0:
			await beat()
			t += T
		say("standing before him at %.0f m: he knows after %.2f s" % [q[0], t])
		want(t > q[1] and t < q[2], "not at once, and not for ever")

func _voice() -> void:
	clean()
	var row := [guard("axeman", 0, 0), guard("sword", 0, -24, {"face": PI}), guard("axeman", 0, -48, {"face": PI}), guard("spearman", 4, -10, {"asleep": true}), guard("axeman", 0, -110, {"face": PI})]
	main.hero.place(at(0, 6), PI)
	var up := [-1.0, -1.0, -1.0, -1.0, -1.0]
	var t := 0.0
	while t < 25.0:
		main.hero.place(at(0, 6), PI)
		Play.S.hp = 100.0
		await beat()
		t += T
		for i in 5: if up[i] < 0.0 and row[i].mood == "roused": up[i] = t
	say("the cry: he who saw %.1f s, 24 m off %.1f, 48 m off %.1f, one abed %.1f, 110 m off %.1f" % up)
	want(up[1] > up[0] and up[1] - up[0] < 2.0, "the next man has it in a moment")
	want(up[3] - up[0] >= 5.0 and up[3] - up[0] < 10.5 and not row[3].b.K.has("block"), "one abed needs five to nine seconds, and comes without a shield")
	want(up[4] < 0.0, "one who cannot hear it knows nothing")

func _silent() -> void:
	for q: Array in [[-1.2, 0.0, true], [1.2, PI, false]]:
		clean()
		var m := guard("sword")
		m.b.K = m.b.K.duplicate()
		m.b.K.erase("block")
		Main.it.hands.sneak_on = true
		main.hero.place(at(0, q[0]), q[1])
		main.view.yaw = q[1]
		await beat(2)
		Fight.press()
		await beat(8)
		Fight.let_go()
		await beat(40)
		want(m.b.alive != q[2], "a blow at the back of one who has noticed nothing kills" if q[2] else "one from before does not")

func _forgets() -> void:
	clean()
	var m := guard()
	Raid.noise(at(9, -9), "walk")
	want(m.mood == "calm", "a step 13 m off he does not hear")
	Raid.noise(at(3, -3), "walk")
	want(m.mood == "wonder", "one 4 m off makes him turn his head")
	var off := 0.0
	for i in 360:
		await beat()
		off = maxf(off, m.here().distance_to(m.post))
	want(off < 0.5 and m.mood == "calm", "and when nothing more comes he lets it be")
	Raid.noise(at(3, -3), "walk")
	Raid.noise(at(3, -3), "walk")
	var went := 0.0
	var t := 0.0
	while t < 40.0:
		await beat()
		t += T
		went = maxf(went, m.here().distance_to(m.post))
	say("a noise behind him: he went %.1f m to see, and is %s %.1f m from his post" % [went, m.mood, m.here().distance_to(m.post)])
	want(went > 1.5 and m.mood == "calm" and m.here().distance_to(m.post) < 1.2, "after two he goes to look, and back to his post")

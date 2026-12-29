extends RaidBot
## What is heard of a raid beside what its own parts ask for: the place that is up, the horn, a gate that begins to give, a roof on fire, the wall of shields, help from over the hill.      (Doug, SD)
##   GODOT="--fixed-fps 60" T=300 W=480 H=270 sh tools/play.sh heard_raid all C:/folder ground=raid place=vesterborg hour=0.5

func _hear() -> void:
	Snd.it.run(F)
	Snd.it.ear.position = main.hero.p + Vector3(0, 1.6, 0)

func step(n := 1) -> void:
	for i in n:
		await super(1)
		Ears.tick(F)
		_hear()

func told(n: String) -> bool: return Snd.log.any(func(q: Array) -> bool: return q[1] == n)
func bed(n: String) -> float: return Snd.it.on_now.get(n, 0.0)

func play() -> void:
	Snd.logging = true
	await secs(1.0)
	want(Snd.it.env.raid, "a raid is known for one: %s" % Raid.here)
	want(bed("town_awake") == 0.0, "nobody is up: it is still")
	# a gate from without
	if Raid.gates.size() and Raid.gates[0].bar != null:
		var q: Dictionary = Raid.gates[0]
		var a := WaysIn.by(q, 0.0, 3.0)
		tp(a.x, a.y, q.x, q.z)
		await secs(0.5)
		for i in 9:
			if q.bar != null and not q.bar.off: WaysIn.beat(q.bar, 5.0, h().p)
			await secs(0.7)
		want(told("ram_hit") and told("gate_crack") and told("gate_break"), "the ram, the gate begins to give, the gate gives")
	else: say("   no shut gate here")
	# they are up
	for m: RaidMen in Raid.fighters(): m.mood = "roused"; m.spot = g
	if Raid.fighters().size(): Raid.fighters()[0].cry()
	Snd.at("lur", Vector3(g.x, h().p.y + 1.7, g.y), 1.6)
	want(Snd.it._word("lur") == "lur.war", "the horn of a raid is not the rite's")
	await secs(9.0)
	want(bed("town_awake") > 0.0, "the place is up: %.3f" % bed("town_awake"))
	if Raid.line.size():
		say("   the line: %s" % Raid.line_state)
		if Raid.line_state == "holds": want(told("shields_close"), "the line shuts")
	# a roof
	if RaidFire.roofs.size():
		var r: Dictionary = RaidFire.roofs[0]
		tp(r.at.x + 9.0, r.at.z + 9.0, r.at.x, r.at.z)
		RaidFire._fly(h().p + Vector3.UP * 1.8, RaidFire._piece_near(r, h().p), r)
		await secs(12.0)
		want(told("torch_throw") and told("roof_catch"), "a torch is thrown and the thatch takes it")
		want(bed("blaze") > 0.0, "it burns: %.3f" % bed("blaze"))
	if not Raid.help.is_empty() or told("lur.answer"): want(told("lur.answer"), "it is answered from over the hill")
	else: say("   no help over the hill here")
	var by := {}
	for e: Array in Snd.log: by[e[1]] = by.get(e[1], 0) + 1
	say("   heard: %s" % by)
	Raid.here = ""
	await secs(1.0)
	want(bed("town_awake") == 0.0 and bed("blaze") == 0.0, "and it is over")
	Snd.logging = false

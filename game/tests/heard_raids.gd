extends "res://tests/raid_plays.gd"
## Whole raids played by the script, and what the raid's music makes of them: when it comes, what it passes through, for how long, how it ends. Nothing sounds.      (Doug, SD)
##   GODOT="--fixed-fps 60 --headless" T=900 sh tools/run.sh ground=raid bot=heard_raids most=880 n=4 [place=skarvik] [manner=bold] [crew=3] [seed=5]
##   rec=100 out=C:/folder without --fixed-fps and with --audio-driver Dummy: the first so many seconds at their own pace, each bus written down as it would sound (<bus>.f32, stereo) and rec.json: what was asked for and when
static var tale := []             ## [when, state, how hot] at every change
static var hot := {}              ## state -> [seconds, the sum of its heat]
static var was_ := ""
static var began := 0.0

static var caps := {}
static var got := {}
static var t_ := 0
static var still := []
static var cost := []                ## milliseconds of everything that is sound, step by step
static var steps := 0

func play() -> void:
	if main.args.has("rec") and run == 0:      # as in the game itself: while he stands on the start screen, the sounds are read
		var u := Time.get_ticks_usec()
		var m := OS.get_static_memory_usage()
		Snd.it._ahead()
		while Snd.it._reader and Time.get_ticks_usec() - u < float(main.args.get("wait", "60")) * 1e6:      # wait=1: he is quicker than that
			await get_tree().process_frame
			Snd.it._collect()
		say("READ %d files beside the game in %.1f s, %.0f MB" % [Snd.kept.size(), (Time.get_ticks_usec() - u) / 1e6, (OS.get_static_memory_usage() - m) / 1e6])
	await super()

func _record() -> void:
	if t_ < 0 or not is_inside_tree(): return
	if t_ == 0:
		if not want(AudioServer.get_driver_name() == "Dummy", "nobody can hear it: the driver is " + AudioServer.get_driver_name()):
			t_ = -1
			return
		for b: String in ["Effects", "World", "Music", "Master"]:
			var c := AudioEffectCapture.new()
			c.buffer_length = 4.0
			AudioServer.add_bus_effect(AudioServer.get_bus_index(b), c)
			caps[b] = c
			got[b] = PackedVector2Array()
		t_ = Time.get_ticks_usec()
	Snd.it.mute = false
	Snd.it.loud = 0.8
	Snd.it.hush_to = 1.0
	steps += 1
	while (Time.get_ticks_usec() - t_) / 1e6 < steps * F and is_inside_tree(): await get_tree().process_frame      # no faster than it would go
	for b: String in caps: got[b].append_array(caps[b].get_buffer(caps[b].get_frames_available()))
	if steps * F < float(main.args.rec): return
	t_ = -1
	Snd.it.mute = true
	for b: String in got: FileAccess.open(out + "/" + b + ".f32", FileAccess.WRITE).store_buffer(got[b].to_byte_array())
	FileAccess.open(out + "/rec.json", FileAccess.WRITE).store_string(JSON.stringify({"rate": AudioServer.get_mix_rate(), "secs": steps * F, "end": Snd.it.now, "log": Snd.log, "tale": tale, "vol": Snd.vol}))
	var all: float = cost.reduce(func(a: float, b: float) -> float: return a + b, 0.0)
	say("RECORDED %.0f s; sound %.2f ms a step, the longest %.1f, over 1 ms %d, over 2 ms %d of %d; read in the frame that wanted them: %d files; idle work beside it %.2f ms a step, the longest %.1f, over 2 ms %d" % [steps * F, all / cost.size(), cost.max(),
		cost.filter(func(q: float) -> bool: return q > 1.0).size(), cost.filter(func(q: float) -> bool: return q > 2.0).size(), cost.size(), Snd.late.size(),
		still.reduce(func(a: float, b: float) -> float: return a + b, 0.0) / still.size(), still.max(), still.filter(func(q: float) -> bool: return q > 2.0).size()])
	get_tree().quit()

func step(n := 1) -> void:
	for i in n:
		if main.args.has("rec"): await _record()
		var had := Snd.spent
		await super(1)
		had = Snd.spent - had
		if not is_inside_tree(): return
		Snd.logging = true
		var u := Time.get_ticks_usec()
		Ears.tick(F)
		Snd.it.run(F)
		u = Time.get_ticks_usec() - u + had
		cost.append(u / 1000.0)
		if main.args.has("rec"):      # as much of nothing at all, timed the same way: how often the computer looks away by itself while other games run
			var z := Time.get_ticks_usec()
			var x := 0.0
			for k in 5200: x += sqrt(k)
			still.append((Time.get_ticks_usec() - z) / 1000.0)
		if u > 2000 and main.args.has("rec"): say("   %.1f ms in one step (%.1f of them single sounds from play), %.2f s in: %s" % [u / 1000.0, had / 1000.0, steps * F, ", ".join(Snd.log.filter(func(e: Array) -> bool: return e[0] >= Snd.it.now - 0.001).map(func(e: Array) -> String: return str(e[1])))])
		var s: String = Snd.it.war.get("at", "")
		if s != was_:
			if was_ == "": began = main.clock
			if s != "": tale.append([snappedf(main.clock - began, 0.1), s])
			was_ = s
		if s != "":
			var q: Array = hot.get_or_add(s, [0.0, 0.0])
			q[0] += F
			q[1] += F * float(Snd.it.war.heat)

func _one() -> void:
	await super()
	await secs(1.0)      # the board opens, and the end is heard over it
	if Raid.last.is_empty() or tale.is_empty(): return
	var L := Raid.last
	var ends: Array = Snd.log.filter(func(e: Array) -> bool: return e[1] in ["raid.won", "raid.lost"]).map(func(e: Array) -> String: return e[1])
	say("MUSIC %s, %s, %.0f s, %d of %d home: ends as %s" % [L.place, L.how, L.secs, L.home, L.of, ends])
	say("   %s" % " ".join(hot.keys().map(func(k: String) -> String: return "%s %.0f s (heat %.2f)" % [k, hot[k][0], hot[k][1] / maxf(0.01, hot[k][0])])))
	say("   %d changes: %s" % [tale.size(), " ".join(tale.map(func(e: Array) -> String: return "%.0f:%s" % [e[0], e[1]]))])
	var short := 0
	for i_ in range(1, tale.size() - 1): if tale[i_ + 1][0] - tale[i_][0] < 4.0 and tale[i_][1] != "down" and tale[i_ + 1][1] == tale[i_ - 1][1]: short += 1
	want(short <= maxf(1.0, tale.size() / 5.0), "it does not flutter: %d of %d states were left within four seconds for the one before" % [short, tale.size()])
	want(ends.size() == 1 if L.home > 0 or L.how == "fell" else ends.is_empty(), "it ends once, and as the raid did")
	Snd.log.clear()
	tale = []
	hot = {}

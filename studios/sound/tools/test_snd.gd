extends SceneTree
## Tries every named sound and the crossfades with no sound driver at all (nothing can be heard):
##   sh studios/sound/tools/test_snd.sh
var s: Node
var bad := 0

func _initialize() -> void:
	root.add_child(Node3D.new())
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.make_current()
	s = load("res://src/snd.gd").new()
	root.add_child(s)
	run.call_deferred()

func no(t: String) -> void:
	bad += 1
	print("  FAULT ", t)

func run() -> void:
	await process_frame
	print("driver: ", AudioServer.get_driver_name())
	Snd.pick = {"effects": "new", "music": "new", "one": {}}
	Snd.vol = {"effects": 0.8, "world": 0.7, "music": 0.32}
	Snd._volumes()
	var n := 0
	var secs := 0.0
	for set_: String in Snd.SETS:
		for kind: String in ["sounds", "music"]:
			for k: String in s.index[set_][kind]:
				var e: Dictionary = s._look(kind, k.split("@")[0], set_ + ("@" + k.split("@")[1] if k.contains("@") else ""))
				if e.set != set_: no("%s/%s is not found under its own name" % [set_, k])
				var many: int = e.f.size() if e.f is Array else 1
				for i in many:
					var st: AudioStream = s._stream(e, i)
					if st == null or st.get_length() < 0.01: no("%s/%s %d does not load" % [set_, k, i])
					else: secs += st.get_length()
					n += 1
		print(set_, ": ", s.index[set_].sounds.size(), " sounds, ", s.index[set_].music.size(), " songs")
	print(n, " files load, ", roundi(secs / 60.0), " minutes in all")
	# every name the game or the menu knows sounds in both choices
	for set_: String in Snd.SETS:
		Snd.choose("effects", set_)
		for c: Dictionary in Snd.choices().sounds:
			s.said.clear()
			for a: Node in s.pool: a.stop()
			Snd.say(c.id)
			var on: Array = s.pool.filter(func(a): return a.playing)
			if on.size() != 1: no("say %s (%s): %d voices" % [c.id, set_, on.size()])
	Snd.choose("effects", "new")
	for w: String in s.words:
		var there: Dictionary = s._entry("music" if w.begins_with("song:") else "sounds", w.trim_prefix("song:"))
		if there.is_empty(): print("  only a word yet: ", w)
	# never the same take twice running
	var last := -1
	for i in 60:
		s._take(s._entry("sounds", "chop"))
		var t: int = s._entry("sounds", "chop").last
		if t == last: no("the same take twice running")
		last = t
	# many at once: a limit, and none for one name beyond SAME
	for a: Node in s.pool: a.stop()
	for i in 80:
		s.said.clear()
		Snd.say(["chop", "hit", "block", "thud", "fall", "oar", "splash", "land", "break", "die"][i % 10])
	var on: Array = s.pool.filter(func(a): return a.playing)
	print("80 asked for at once: ", on.size(), " sound")
	if on.size() > Snd.HANDS: no("too many")
	# what a call costs
	for q: Array in [["old", "chop"], ["new", "chop"], ["old", "step_wood"]]:
		Snd.choose_one(q[1], q[0])
		var t0 := Time.get_ticks_usec()
		for i in 200:
			s.said.clear()
			for a: Node in s.pool: a.stop()
			Snd.say(q[1])
		print("a call of ", q, ": ", snappedf((Time.get_ticks_usec() - t0) / 200000.0, 0.001), " ms")
		Snd.choose_one(q[1], "")
	# from a place
	for a: Node in s.pool3: a.stop()
	s.said.clear()
	Snd.at("chop", Vector3(3, 0, -5))
	if s.pool3.filter(func(a): return a.playing).size() != 1: no("at() does not sound")
	Snd.at("hit", Vector3(4000, 0, 0))
	if s.pool3.filter(func(a): return a.playing).size() != 1: no("at() sounds from four kilometres off")
	# beds rise and fall, with a roof over them
	Snd.bed("rainM", 0.8, 900.0)
	await wait(1.2)
	print("rain after 1.2 s: ", snappedf(s.beds.rainM.v, 0.01), ", dulled at ", roundi(s.beds.rainM.dull.cutoff_hz), ", bus ", snappedf(AudioServer.get_bus_peak_volume_left_db(AudioServer.get_bus_index("bed rainM"), 0), 0.1), " dB")
	if s.beds.rainM.v < 0.6: no("the rain does not come")
	Snd.bed("rainM", 0.0)
	await wait(4.5)
	if s.beds.rainM.a.playing: no("the rain does not go")
	# music from place to place
	for p: String in ["day", "night"] + Snd.PLACES.slice(3):
		if p == "night": s.hour = "night"
		if not p in ["day", "night"]: Snd.place(p)
		await fade(p)
		if not p in ["day", "night"]: Snd.place(p, false)
	Snd.place("village"); Snd.place("fight")
	if s.where() != "fight": no("the fight is not above the village")
	Snd.place("fight", false)
	if s.where() != "village": no("the village does not come back")
	Snd.place("")
	s.hour = "day"
	Snd.choose("music", "old")
	await fade("day")
	Snd.choose("music", "new")
	Snd.hear("song:sea", "old")
	await fade("sea")
	Snd.hear("")
	print("TEST: ", "faults " + str(bad) if bad else "all well")
	quit(1 if bad else 0)

func wait(sec: float) -> void: await create_timer(sec).timeout

## Watches a crossfade: nothing jumps, and one song is left at its end.
func fade(p: String) -> void:
	var step := 0.0
	var was := {}
	var low := 9.0
	var slow := 0.0
	var t := 0.0
	while t < 6.4:
		await process_frame
		t += root.get_process_delta_time()
		var sum := 0.0
		for q: Dictionary in s.players:
			var v := sin(q.v * PI / 2.0)
			step = maxf(step, absf(v - was.get(q.key, v)))
			slow = maxf(slow, root.get_process_delta_time())
			was[q.key] = v
			sum += v * v
		if t > 2.2: low = minf(low, sum)
	var L: Array = s.players.map(func(q): return q.key)
	print("  %-9s -> %-24s least power on the way %.2f, longest frame %.0f ms, music bus %.1f dB" % [p, ", ".join(L), low, slow * 1000.0, AudioServer.get_bus_peak_volume_left_db(AudioServer.get_bus_index("Music"), 0)])
	if s.songs(s.where()).is_empty(): return      # nobody has a song for it yet
	if L.size() != 1: no("%d songs at the end of the fade to %s" % [L.size(), p])
	if step > 0.08: no("the fade jumps (%.2f in one frame)" % step)
	if L.size() and not s.players[0].a.playing: no("the song does not run")

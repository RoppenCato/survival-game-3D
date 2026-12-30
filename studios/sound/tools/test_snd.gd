extends SceneTree
## Tries every named sound and the crossfades with no sound driver at all (nothing can be heard):
##   sh studios/sound/tools/test_snd.sh            all six parts at once: names (every file and name), places (beds and crossfades), quiet (the pieces that come and go), menu (whole songs, old ones, hearing one)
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
	var part := OS.get_environment("PART")
	if part in ["", "names"]: await names()
	if part in ["", "places"]: await places()
	if part in ["", "quiet"]: await quiet()
	if part in ["", "menu"]: await menu()
	if part in ["", "often"]: await often()
	if part in ["", "raid"]: await raid()
	print("TEST ", part, ": ", "faults " + str(bad) if bad else "all well")
	quit(1 if bad else 0)

## Every single sound is there before anybody hears it, also when the scene is left while they are being read.
func ready_() -> void:
	var u := Time.get_ticks_msec()
	while s._reader and Snd.kept.size() + s._here.size() < 200 and Time.get_ticks_msec() - u < 20000: await process_frame
	s.queue_free()
	await process_frame
	await process_frame
	var had := Snd.kept.size()
	if had < 200: no("what was read is lost when the scene goes: %d" % had)
	s = load("res://src/snd.gd").new()
	root.add_child(s)
	while s._reader and Time.get_ticks_msec() - u < 60000: await process_frame
	print("  %d were read when the scene went, %d in the end, after %.1f s" % [had, Snd.kept.size(), (Time.get_ticks_msec() - u) / 1000.0])
	if s._reader: no("the reading has no end")
	Snd.late.clear()      # the first frame here comes before anything can have been read; the game loads for two seconds first
	for set_: String in Snd.SETS:
		for k: String in s.index[set_].sounds:
			var e: Dictionary = s._entry("sounds", k)
			for i in e.f.size():
				if s._stream(e, i) == null: no("%s %d is not there" % [k, i])
	for r in 3:
		for c: Dictionary in Snd.choices().sounds:
			s.said.clear()
			Snd.say(c.id)
	if Snd.late.size(): no("%d files were read in the frame that wanted them: %s" % [Snd.late.size(), Snd.late.slice(0, 5)])
	for a: Node in s.pool: a.stop()

func names() -> void:
	await ready_()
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
	# from a place, and the rock's answers to it
	for a: Node in s.pool3: a.stop()
	s.said.clear()
	Snd.echo("chop", Vector3(3, 6, -5), 0.5, 0.05, 2)
	if s.echoes.size(): no("an echo of nothing")
	Snd.at("chop", Vector3(3, 0, -5))
	if s.pool3.filter(func(a): return a.playing).size() != 1: no("at() does not sound")
	var first: AudioStreamPlayer3D = s.pool3.filter(func(a): return a.playing)[0]
	Snd.echo("chop", Vector3(3, 6, -5), 0.5, 0.05, 2)
	await wait(0.2)
	var said_after: Array = s.pool3.filter(func(a): return a != first and str(a.get_meta("key", "")).ends_with("/echo"))
	said_after.sort_custom(func(a, b): return a.volume_db > b.volume_db)
	print("answers: ", said_after.map(func(a): return "%.1f dB, pitch %.3f, dulled over %d Hz" % [a.volume_db - first.volume_db, a.pitch_scale / first.pitch_scale, a.attenuation_filter_cutoff_hz]))
	if said_after.size() != 2: no("%d answers, not two" % said_after.size())
	elif said_after.any(func(a): return a.stream != first.stream or a.pitch_scale != first.pitch_scale): no("the echo is another sound")
	elif said_after[0].attenuation_filter_cutoff_hz <= said_after[1].attenuation_filter_cutoff_hz or said_after[0].volume_db >= first.volume_db: no("the echo is not softer and duller")
	for i in 30:      # every voice used again is clear again
		s.said.clear()
		Snd.at("chop", Vector3(3, 0, -5))
		for a: Node in s.pool3: a.stop()
	if s.pool3.any(func(a): return a.attenuation_filter_cutoff_hz < 6000.0 and not str(a.get_meta("key", "")).ends_with("/echo")): no("a voice stays dull after an echo")
	s.said.clear()
	Snd.at("chop", Vector3(3, 0, -5))
	Snd.at("hit", Vector3(4000, 0, 0))
	if s.pool3.filter(func(a): return a.playing).size() != 1: no("at() sounds from four kilometres off")

func places() -> void:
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
		if p == "fight" and not Snd.FIGHT_MUSIC: continue
		if p == "night": s.hour = "night"
		if not p in ["day", "night"]: Snd.place(p)
		for q: Dictionary in s.players: if q.has("once"): q.a.stop()      # the piece before has ended, and it has been quiet long enough
		await process_frame
		await process_frame
		s.rest_to = 0.0
		await fade(p)
		if not p in ["day", "night"]: Snd.place(p, false)
	Snd.place("village"); Snd.place("fight")
	if s.where() != ("fight" if Snd.FIGHT_MUSIC else "village"): no("in a fight the music is %s" % s.where())
	Snd.place("fight", false)
	if s.where() != "village": no("the village does not come back")

func menu() -> void:
	Snd.choose("music", "whole")
	await wait(6.0)
	if s.players.size() != 1 or s.players[0].key != "new/day@whole": no("the whole songs do not come: %s" % [s.players.map(func(q): return q.key)])
	if s.songs("day").size() < 2 or s.songs("day").any(func(q): return q.has("rest")): no("the whole songs do not take turns")
	for c: Dictionary in Snd.choices().songs: if c.id == "song:day" and c.now != "new@whole": no("the menu does not show the whole song as chosen")
	Snd.choose("music", "old")
	await fade("day")
	Snd.choose("music", "new")
	s.rest_to = s.now + 500.0
	Snd.hear("song:night", "new")
	await wait(2.5)
	if s.players.filter(func(q): return q.key.begins_with("new/night#") and q.v > 0.5).size() != 1: no("the menu does not let him hear a quiet piece at once")
	Snd.hear("song:sea", "old")
	await fade("sea")
	Snd.hear("")

## The pieces that come and go: one is played to its end wherever he walks, then it is quiet for as long as the list says; a fight comes in at once and leaves it quiet.
func quiet() -> void:
	var on := func() -> Array: return s.players.filter(func(q): return q.has("once") and q.want > 0.0)
	Snd.place("rite"); await wait(4.0); Snd.place("rite", false); await wait(0.3)
	if s.rest_to - s.now < 25.0: no("no quiet after the rite")
	await wait(5.4)
	if s.players.size(): no("something plays on after the rite")
	if not Snd.FIGHT_MUSIC:      # something is after him: quiet stays quiet, and what plays goes on
		s.rest_to = 0.0
		Snd.place("fight"); await wait(2.5)
		if s.players.size(): no("a piece begins in the middle of a fight")
		Snd.place("fight", false); await wait(0.3)
		if s.rest_to - s.now < 9.0: no("a piece begins the moment the fight is over")
		s.rest_to = 0.0; await wait(1.6)
		var had: Array = on.call().map(func(q): return q.key)
		Snd.place("fight"); await wait(1.5)
		if had.size() != 1 or on.call().map(func(q): return q.key) != had: no("the piece does not go on through a fight: %s" % [had])
		Snd.place("fight", false)
		for q: Dictionary in s.players: q.a.stop()
		await wait(0.2)
	var seen := {}
	for i in 7:
		s.rest_to = 0.0
		await wait(1.6)
		var L: Array = on.call()
		if L.size() != 1: no("no piece comes (%d)" % L.size()); continue
		var key: String = L[0].key
		seen[key] = true
		if i == 0:
			Snd.place("mountain"); await wait(1.5)
			if on.call().size() != 1 or on.call()[0].key != key: no("the piece is cut off when he walks on")
			Snd.place("mountain", false); await wait(0.2)
		if i == 1:
			Snd.place("cave"); await wait(1.5)
			if on.call().any(func(q): return q.key == key): no("the meadow plays on in the cave")
			Snd.place("cave", false); await wait(5.4); continue
		L = on.call()
		if L.is_empty(): continue
		L[0].a.seek(L[0].a.stream.get_length() - 0.25)
		for k in 10: if s.players.size(): await wait(0.5)      # the driver that plays nothing runs behind the frames when much goes on at once: up to five seconds
		if s.players.size(): no("it does not end by itself")
		var e: Dictionary = s.index.new.music.day
		if s.rest_to - s.now < e.rest[0] - 2.0 or s.rest_to - s.now > e.rest[1]: no("quiet for %.0f s, not %s" % [s.rest_to - s.now, e.rest])
	print("  day's pieces heard: ", seen.keys())
	if seen.size() < s.index.new.music.day.f.size(): no("not all of the day's pieces come")
	s.rest_to = s.now + 300.0

## How often: 0 as it was, 1 more often, 2 always; also changed in the middle of a piece, and in the middle of the quiet after one.
func often() -> void:
	var on := func() -> Array: return s.players.filter(func(q): return q.has("once") and q.want > 0.0)
	var end := func() -> void:
		for q: Dictionary in s.players: q.a.seek(q.a.stream.get_length() - 0.2)
		await wait(0.9)
	s.rest_to = 0.0; await wait(1.8)
	var had: Array = on.call().map(func(q): return q.key)
	s.often = 2; await wait(0.6)
	if had.size() != 1 or on.call().map(func(q): return q.key) != had: no("the piece is broken off when he asks for more: %s" % [had])
	await end.call()
	var r: float = s.rest_to - s.now
	print("  always: %.1f s until the next" % r)
	if r < 2.5 or r > 10.0: no("always, and %.1f s of quiet" % r)
	var heard: Array[String] = []
	for i in 14:
		s.rest_to = 0.0; await wait(1.3)
		if on.call().size() != 1: no("always, and nothing comes"); continue
		heard.append(on.call()[0].key)
		await end.call()
	print("  one after the other: ", ", ".join(heard.map(func(k: String) -> String: return k.trim_prefix("new/"))))
	for i in heard.size() - 1: if heard[i] == heard[i + 1]: no("the same piece twice running: " + heard[i])
	var kinds := {}
	for k in heard: kinds[k] = true
	if kinds.size() < 7: no("only %d different pieces in %d" % [kinds.size(), heard.size()])
	if heard.filter(func(k: String) -> bool: return k.begins_with("new/day#")).size() < heard.size() * 0.55: no("too few of the place's own")
	Snd.place("fight"); s.rest_to = 0.0; await wait(1.5)
	if on.call().size(): no("always, and a piece begins in the middle of a fight")
	Snd.place("fight", false); await wait(0.2)
	r = s.rest_to - s.now
	if r < 2.0 or r > 10.0: no("always, and %.1f s after a fight" % r)
	s.often = 0; await wait(0.1)
	r = s.rest_to - s.now
	print("  back to now and then: %.0f s" % r)
	if r < 60.0: no("back to now and then, and only %.0f s of quiet" % r)
	s.often = 1; await wait(0.1)
	if s.rest_to - s.now > 5.0: no("he asks for more in the quiet, and it lasts %.0f s" % (s.rest_to - s.now))
	s.rest_to = 0.0; await wait(1.5); await end.call()
	r = s.rest_to - s.now
	print("  more often: %.0f s until the next" % r)
	if r < 13.0 or r > 68.0: no("more often, and %.0f s of quiet" % r)
	s.often = 0
	s.rest_to = s.now + 500.0

## A raid from the first sight to the end of it: which layers sound, that nothing else plays, that the tune changes hands, that the end comes in on the bar. OUT=C:/folder keeps what the music bus gave, to be measured.
func raid() -> void:
	s.rest_to = s.now + 500.0
	var cap := AudioEffectCapture.new()
	cap.buffer_length = 2.0
	var bus := AudioServer.get_bus_index("Music")
	Snd.volume("music", 1.0)
	s.rest_to = s.now + 500.0
	AudioServer.add_bus_effect(bus, cap)
	var got := PackedVector2Array()
	var marks := []
	var t0: float = s.now
	var worst := [0.0, ""]
	var was := {}
	var at := [s.now]
	var go := func(sec: float) -> void:
		var to: float = s.now + sec
		while s.now < to:
			await process_frame
			var dt: float = maxf(s.now - at[0], 0.001)      # the time that passed between these two looks, not the frame that is about to be
			at[0] = s.now
			got.append_array(cap.get_buffer(cap.get_frames_available()))
			var P: Dictionary = s.stacks.get("raid", {}).get("parts", {})
			for n: String in P:
				var d: float = absf(P[n].v - was.get(n, P[n].v)) / dt
				if d > worst[0] and not s.war.has("end"):      # (a lambda has its own copy of what it takes along, but the same array)
					worst[0] = d
					worst[1] = n
				was[n] = P[n].v
	var there := func() -> Dictionary:
		var L := {}
		var P: Dictionary = s.stacks.get("raid", {}).get("parts", {})
		for n: String in P: if P[n].v > 0.02: L[n] = snappedf(P[n].v, 0.01)
		return L
	# what its beginning costs a frame: the ten are read beside the game
	var most := 0
	var began := Time.get_ticks_usec()
	Snd.raid("near", 0.0)
	var first := Time.get_ticks_usec() - began
	while s.stacks.get("raid", {}).get("a") == null and Time.get_ticks_usec() - began < 5000000:
		await process_frame
		var u := Time.get_ticks_usec()
		s._raid_tick()
		s._stacks(0.0)
		most = maxi(most, Time.get_ticks_usec() - u)
	print("  its beginning: %.2f ms to ask for it, %.2f ms the slowest frame until it sounds, %.0f ms after" % [first / 1000.0, most / 1000.0, (Time.get_ticks_usec() - began) / 1000.0])
	if first > 6000 or most > 6000: no("a frame is held up when it begins")
	var tale := [["near", 0.0, 5.0], ["near", 1.0, 4.0], ["up", 0.0, 6.0], ["storm", 1.0, 9.0], ["down", 0.0, 3.0], ["up", 0.0, 4.0], ["ours", 0.0, 6.0], ["home", 0.5, 8.0]]
	for q: Array in tale:
		Snd.raid(q[0], q[1])
		marks.append([snappedf(s.now - t0, 0.01), q[0], q[1]])
		await go.call(q[2])
		var L: Dictionary = there.call()
		print("  %-6s %.1f  %s  tune: %s" % [q[0], q[1], L, s.war.set])
		var want: Dictionary = Snd.RAID[q[0]]
		for n: String in want: if absf(L.get(n, 0.0) - lerpf(want[n][0], want[n][1], q[1])) > 0.04: no("%s in %s: %s" % [n, q[0], L.get(n, 0.0)])
		for n: String in L: if not want.has(n) and not n in s.war.set and not (n in ["harpa", "lur", "men"] and L[n] < 0.7): no("%s sounds in %s" % [n, q[0]])
		var in_: float = fmod(s.stacks.raid.a.get_playback_position(), 240.0 / s.index.new.pulse.raid.bpm * s.index.new.pulse.raid.phrase)
		if q[0] in ["up", "storm", "home"] and in_ > 3.6:      # else the tune is just changing hands
			for n: String in s.war.set: if L.get(n, 0.0) < 0.9: no("%s has the tune and is not heard in %s" % [n, q[0]])
	if s.players.size(): no("something else plays in a raid: %s" % [s.players.map(func(q): return q.key)])
	# the tune changes hands where a phrase begins
	var had: Array = s.war.set
	var b: Array = s._bar()
	var phrase: float = b[1] * s.index.new.pulse.raid.phrase
	var a: AudioStreamPlayer = s.stacks.raid.a
	var round_: float = 0.0
	for n: String in s.stacks.raid.parts: round_ = maxf(round_, s._song({"set": "new", "f": s.index.new.layers.raid[n].f}).get_length())
	for n: String in s.stacks.raid.parts:
		var l: float = s._song({"set": "new", "f": s.index.new.layers.raid[n].f}).get_length()
		if absf(l - round_) > 0.0005: no("%s is %.4f s, the round %.4f" % [n, l, round_])
	print("  a round of %.1f s in phrases of %.1f s, now at %.1f" % [round_, phrase, a.get_playback_position()])
	var in_which := int(a.get_playback_position() / phrase)
	if phrase < 31.0:
		await go.call(phrase - fmod(a.get_playback_position(), phrase))
		for k in 20: if int(a.get_playback_position() / phrase) == in_which: await go.call(0.25)      # by the music's own clock: with ten layers the driver that plays nothing runs behind
		await go.call(0.3)
	if phrase < 31.0 and s.war.set == had: no("the tune does not change hands")
	print("  after the phrase: ", s.war.set, ", the quickest change of a layer ", snappedf(worst[0], 0.01), " of the whole a second (", worst[1], ")")
	if worst[0] > 4.0: no("a layer jumps: %s" % [worst])
	# won: its first bar lies on the bar that sounds
	marks.append([snappedf(s.now - t0, 0.01), "won", 0])
	Snd.raid("won")
	var w: float = s.now
	while not s.war.has("end") and s.now - w < 4.0: await go.call(0.01)
	if not s.war.has("end"): no("the end does not come")
	else:
		await go.call(0.25)
		var off: float = fposmod(s.war.end.get_playback_position() - s._bar()[0] + b[1] / 2.0, b[1]) - b[1] / 2.0
		print("  won: it came after %.2f s, %.1f ms off the bar" % [s.now - w - 0.25, off * 1000.0])
		if absf(off) > 0.03: no("the end is %.0f ms off the bar" % (off * 1000.0))
		marks.append([snappedf(s.now - t0, 0.01), "bar", 0])
		await go.call(b[1] + 2.0)
		if s.stacks.has("raid"): no("the round goes on under the end: %s" % there.call())
		await go.call(4.0)
		s.war.end.seek(s.war.end.stream.get_length() - 0.3)
		await go.call(1.0)
		if s.war.size() or s.held.has("raid"): no("the raid is over and its music holds on")
		if s.rest_to - s.now < 20.0: no("no quiet after the raid")
	# lost, and a new one before it has rung out; then he sails off and nothing came of it
	Snd.raid("storm", 0.5); await go.call(4.0)
	Snd.raid("lost"); await go.call(5.0)
	if not s.war.has("end"): no("lost does not come")
	Snd.raid("near", 0.2); await go.call(4.0)
	if there.call().get("heart", 0.0) < 0.5: no("a new raid does not begin while the old one's end rings: %s" % there.call())
	Snd.raid(""); await go.call(5.0)
	if s.stacks.has("raid") or s.war.size(): no("it does not let go")
	Snd.volume("music", 0.32)
	AudioServer.remove_bus_effect(bus, AudioServer.get_bus_effect_count(bus) - 1)
	var out := OS.get_environment("OUT")
	if out:
		var f := FileAccess.open(out + "/raid.f32", FileAccess.WRITE)
		f.store_buffer(got.to_byte_array())
		f.close()
		FileAccess.open(out + "/raid.json", FileAccess.WRITE).store_string(JSON.stringify({"rate": AudioServer.get_mix_rate(), "marks": marks}))
		print("  kept %.1f s" % (got.size() / AudioServer.get_mix_rate()))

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

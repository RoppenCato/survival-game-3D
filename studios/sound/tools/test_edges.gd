extends SceneTree
## Walks into each placed sound and out again, with the sound part alone (no world, no window, nothing to hear), and compares what is played with what was asked for:
##   sh studios/sound/tools/test_snd.sh test_edges.gd          PART=inn,fire for some of them
## A tone stands in for each recording. It may never be more than 3 dB louder or softer than asked, nor tick.

const NEAR := {"fire": 0.035, "brook": 0.055}      # those the world's loop asks for by itself: how loud at their place
var s: Snd
var bad := 0
var tone: AudioStreamWAV

func _initialize() -> void:
	root.add_child(Node3D.new())
	run.call_deferred()

func run() -> void:
	await process_frame
	if AudioServer.get_driver_name() != "Dummy": quit(1)
	root.audio_listener_enable_3d = true
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.make_current()
	tone = AudioStreamWAV.new()
	tone.format = AudioStreamWAV.FORMAT_16_BITS
	tone.mix_rate = 44100
	tone.loop_mode = AudioStreamWAV.LOOP_FORWARD
	tone.loop_end = 44100
	var b := PackedByteArray()
	b.resize(2 * 44400)      # it goes on beyond its loop's end, else the end ticks
	for i in 44400: b.encode_s16(i * 2, int(16000.0 * sin(TAU * 440.0 * i / 44100.0)))
	tone.data = b
	s = Snd.new()
	root.add_child(s)
	s.set_process(false)
	Snd.pick = {"effects": "new", "music": "new", "one": {}}
	Snd.vol = {"effects": 1.0, "world": 1.0, "music": 1.0}
	Snd._volumes()
	AudioServer.set_bus_volume_db(0, 0.0)
	if OS.get_environment("PART") in ["", "doors"]: await _doors()
	var part := OS.get_environment("PART")
	var names: Array = Array(part.split(",")) if part else Snd.PLACED
	for n: String in names: if n != "doors" and not s._entry("sounds", n).is_empty(): await _walk(n, cam)
	print("TEST edges: ", "%d faults" % bad if bad else "all well")
	quit(1 if bad else 0)

func _walk(n: String, cam: Camera3D) -> void:
	var e := s._entry("sounds", n)
	s.streams[s._file(e, 0)] = tone      # instead of the recording, which has its own ups and downs
	var c := AudioEffectCapture.new()
	c.buffer_length = 2.0
	var b := AudioServer.get_bus_index("World")
	AudioServer.add_bus_effect(b, c)
	var wide := 6.0
	var far := 11.0 if n in NEAR else wide * 3.0
	var place := Vector3(40, 1, 40)
	var x := far + 3.0
	var t := 0.0
	var ask := 0.0
	var rows := []      # [seconds, how far, asked for (eased as the bed is), heard (rms)]
	var last := Time.get_ticks_usec()
	var long := 2.0 * (far + 3.0) / 4.4 + 2.0
	var buf := PackedVector2Array()
	var asked := []
	var stalls := []      # when the computer had no time for us: what is heard then is an older wish, and tells nothing
	while t < long:
		await process_frame
		var now := Time.get_ticks_usec()
		var dt := (now - last) / 1e6
		last = now
		t += dt
		if dt > 0.07: stalls.append(t)
		var half := (far + 3.0) / 4.4
		x = far + 3.0 - 4.4 * t if t < half else maxf(0.0, 4.4 * (t - half - 1.0))
		cam.position = place + Vector3(x, 0.6, 0.3)
		s.now += dt
		s._listen()
		if fmod(t, 0.2) < dt:      # as Ears does, five times a second
			var d := cam.position.distance_to(place)
			if n in NEAR:
				var k := maxf(0.0, 1.0 - d / far)
				ask = NEAR[n] * k
				s._bed(n, ask, 12000.0, 0.4, place if k > 0.0 else null)
			elif d > wide * 3.0:
				ask = 0.0
				Snd.bed(n, 0.0)
			else:
				ask = 1.0 if d < wide else pow(1.0 - (d - wide) / (wide * 2.0), 2.0)
				s._bed(n, ask, 12000.0, 1.2, null if d < wide else cam.position + (place - cam.position).normalized() * (d - wide * 0.8))
		s._beds(dt)
		asked.append([t, x, s.beds[n].v * float(e.g) if s.beds.has(n) else 0.0, buf.size()])
		buf.append_array(c.get_buffer(c.get_frames_available()))
	AudioServer.remove_bus_effect(b, AudioServer.get_bus_effect_count(b) - 1)
	if s.beds.has(n):
		s.beds[n].a.stop()
		s.beds[n].a.queue_free()
		s.beds.erase(n)
	# heard over asked is one and the same all the way; and a tone of 440 Hz never leaps from one sample to the next by more than its own slope
	var rate := AudioServer.get_mix_rate()
	var step := int(rate / 20.0)
	var over := []
	var lost := 0
	var ticks := 0
	var i := 0
	for q in int(buf.size() / float(step)):
		var sum := 0.0
		var top := 0.0
		var leap := 0.0
		for k in range(q * step + 1, (q + 1) * step):
			sum += buf[k].length_squared()
			top = maxf(top, buf[k].length())
			leap = maxf(leap, (buf[k] - buf[k - 1]).length())
		while i < asked.size() - 1 and asked[i + 1][3] <= q * step: i += 1
		if top > 1e-4 and leap > top * TAU * 440.0 / rate * 2.5: ticks += 1
		var heard := sqrt(sum / step)
		if asked[i][2] < 0.003 * float(e.g) or heard < 1e-6: continue
		if stalls.any(func(at: float) -> bool: return absf(asked[i][0] - at) < 0.6):
			lost += 1
			continue
		var lo := INF      # what is asked for is heard within a seventh of a second
		var hi := 0.0
		for j in range(i, -1, -1):
			if asked[i][0] - asked[j][0] > 0.15: break
			lo = minf(lo, asked[j][2])
			hi = maxf(hi, asked[j][2])
		over.append([asked[i][0], asked[i][1], linear_to_db(heard) - linear_to_db(maxf(lo, 1e-9)), linear_to_db(heard) - linear_to_db(hi)])
	if over.is_empty() or lost > over.size() / 2:
		bad += 1
		print("  FAULT %-16s %s" % [n, "not measured: the computer was too busy, ask again" if lost else "silent"])
		return
	var L := over.map(func(o: Array) -> float: return (o[2] + o[3]) / 2.0)
	L.sort()
	var mid: float = L[L.size() / 2]
	for o: Array in over: o.append(maxf(0.0, o[3] - mid) + minf(0.0, o[2] - mid))
	var most: Array = over.reduce(func(m: Array, o: Array) -> Array: return o if absf(o[4]) > absf(m[4]) else m)
	var wrong: bool = absf(most[4]) > 3.0 or ticks > 0
	if wrong: bad += 1
	print("%s %-16s at the most %+5.1f dB from what was asked, %4.1f m off, after %4.1f s; %d ticks%s" % ["  FAULT" if wrong else "       ", n, most[4], most[1], most[0], ticks, "; %d stalls left out" % stalls.size() if stalls else ""])

## In and out through a door, and in and out of a cave: the wind is dulled, the rock answers; nothing ticks.
## The Dummy driver looks at a filter's settings once in 4096 samples, a sound card once in 512: so it all goes eight times slower here, and each step is as large as at Robin's.
func _doors() -> void:
	for n: String in ["wind", "fire"]: s.streams[s._file(s._entry("sounds", n), 0)] = tone
	for how: String in ["door", "cave"]:
		var n: String = "wind" if how == "door" else "fire"
		var c := AudioEffectCapture.new()
		c.buffer_length = 2.0
		var b := AudioServer.get_bus_index("World")
		AudioServer.add_bus_effect(b, c)
		var buf := PackedVector2Array()
		var at := []
		var last := Time.get_ticks_usec()
		var t := 0.0
		while t < 34.0:
			await process_frame
			var now := Time.get_ticks_usec()
			var dt := (now - last) / 1e6
			last = now
			t += dt
			s.now += dt
			s._listen()
			var in_ := t > 1.5 and int((t - 1.5) / 8.0) % 2 == 0
			if how == "door":
				s.env.inside = 1.0 if in_ else 0.0
				s._walls(dt / 8.0)
			else: for w: String in ["Effects", "World"]: s._rock(w, in_, dt / 8.0)
			s._bed(n, 0.02, 12000.0, 0.2, null)
			s._beds(dt)
			at.append([t, buf.size()])
			buf.append_array(c.get_buffer(c.get_frames_available()))
		AudioServer.remove_bus_effect(b, AudioServer.get_bus_effect_count(b) - 1)
		s.beds[n].a.stop()
		s.beds[n].a.queue_free()
		s.beds.erase(n)
		var ticks := []
		var w := 441
		for q in range(100, int(buf.size() / float(w))):
			var top := 0.0
			var leap := 0.0
			for k in range(q * w + 1, (q + 1) * w):
				top = maxf(top, buf[k].length())
				leap = maxf(leap, (buf[k] - 2.0 * buf[k - 1] + buf[k - 2]).length())      # the bend: a tone's own is tiny
			if top > 1e-4 and leap > top * pow(TAU * 440.0 / 44100.0, 2) * 6.0: ticks.append("%.2f s x%.0f" % [q * w / 44100.0, leap / (top * pow(TAU * 440.0 / 44100.0, 2))])
		if ticks: bad += 1
		print("%s %-16s in and out twice: %d ticks %s" % ["  FAULT" if ticks else "       ", how, ticks.size(), ticks.slice(0, 8)])

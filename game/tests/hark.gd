extends Bot
## Records what the game would play, sample by sample, while he goes a way: no speaker hears it (it refuses to begin on any driver but Dummy).      (Doug, SD)
##   GODOT="--audio-driver Dummy" T=120 W=480 H=270 sh tools/play.sh hark all C:/folder way=C:/way.json      way: rows of [second, x, y, z, where he faces, the eye's yaw], as a report's trail has them
##   or edges=fires, doors, water, spots instead of way: in and out over the edges of what sounds in this water, at a run
##   more: drop=crackle,pop (those are silent; singles: all but the beds), clock=10.5, times=2 (the way so many times), water=...
## Leaves one .f32 for each bus (stereo floats at the mix rate) and hark.json: what he did and what sounded, frame by frame. studios/sound/tools/hark.py reads them.

var caps := {}
var got := {}

func play() -> void:
	if not want(AudioServer.get_driver_name() == "Dummy", "nobody can hear it: the driver is " + AudioServer.get_driver_name()): return
	var S := Snd.it
	var way: Array = _tour(main.args.edges) if main.args.has("edges") else JSON.parse_string(FileAccess.get_file_as_string(main.args.way))
	if way.is_empty(): return
	for n: String in String(main.args.get("drop", "")).split(",", false):
		for s: String in S.index: if S.index[s].sounds.has(n): S.index[s].sounds[n].g = 0.000001
	if main.args.get("drop", "") == "singles":      # only what goes on by itself
		for s: String in S.index: for n: String in S.index[s].sounds: if not S.index[s].sounds[n].has("loop"): S.index[s].sounds[n].g = 0.000001
	Play.S.day.t = float(main.args.get("clock", "10.5"))
	Sky3.set_kind("clear")
	await tp(way[0][1], way[0][3], way[0][1] + sin(way[0][4]), way[0][3] + cos(way[0][4]))
	for n: String in ["Effects", "World", "Outside", "Music", "Master"]:
		var c := AudioEffectCapture.new()
		c.buffer_length = 3.0
		var b := AudioServer.get_bus_index(n)
		AudioServer.add_bus_effect(b, c)
		caps[n] = c
		got[n] = PackedVector2Array()
	S.mute = false
	S._ahead()      # as in the game, which begins it when it starts
	while S._reader:
		await get_tree().process_frame
		S._collect()
	Snd.late.clear()
	Snd.spent = 0
	S.loud = 0.8
	var rows := []
	var t0 := float(way[0][0])
	var long := float(way[-1][0]) - t0
	var last := Time.get_ticks_usec()
	var t := -2.0      # two seconds for the beds to come up
	for go in int(main.args.get("times", "1")):
		while t < long:
			await get_tree().process_frame
			S.hush_to = 1.0
			var now := Time.get_ticks_usec()
			var dt := minf(0.1, (now - last) / 1e6)
			last = now
			t += dt
			var i := 0
			while i < way.size() - 2 and float(way[i + 1][0]) - t0 < t: i += 1
			var a: Array = way[i]
			var b: Array = way[i + 1]
			var k := clampf((t + t0 - float(a[0])) / maxf(0.01, float(b[0]) - float(a[0])), 0.0, 1.0)
			h().p.x = lerpf(a[1], b[1], k)
			h().p.z = lerpf(a[3], b[3], k)
			main.view.yaw = lerp_angle(a[5], b[5], k)
			main.step(dt)
			for n: String in caps:
				var c: AudioEffectCapture = caps[n]
				got[n].append_array(c.get_buffer(c.get_frames_available()))
			var on := []
			for p: Node in S.pool + S.pool3:
				if p.playing: on.append([p.get_instance_id() % 100000, p.get_meta("key", ""), snappedf(p.get_playback_position(), 0.001), snappedf(p.volume_db, 0.1), p.stream.resource_path if p.stream else "", snappedf(p.stream.get_length(), 0.001)])
			var beds := {}
			for n: String in S.beds: if S.beds[n].a.playing: beds[n] = [snappedf(S.beds[n].v * float(S.beds[n].e.g), 0.00001), snappedf(S.beds[n].want * float(S.beds[n].e.g), 0.00001), snappedf(S.beds[n].a.position.distance_to(S.ear.position), 0.01) if S.beds[n].a is AudioStreamPlayer3D else -1.0]
			rows.append({"t": t + go * (long + 2.0), "n": got.Master.size(), "dt": dt, "p": [h().p.x, h().p.y, h().p.z], "fire": S.env.fire, "at": S.env.fire_at != null, "in": S.within, "on": on, "beds": beds})
		t = -2.0
	var rate := AudioServer.get_mix_rate()
	for n: String in got:
		FileAccess.open("%s/%s.f32" % [out, n], FileAccess.WRITE).store_buffer(got[n].to_byte_array())
	say("   read in the frame that wanted them: %d files; single sounds took %.1f ms in all" % [Snd.late.size(), Snd.spent / 1000.0])
	FileAccess.open(out + "/hark.json", FileAccess.WRITE).store_string(JSON.stringify({"rate": rate, "rows": rows, "legs": _legs}))
	say("recorded %.1f s at %d Hz, lost %s" % [got.Master.size() / rate, rate, caps.values().map(func(c: AudioEffectCapture) -> int: return c.get_discarded_frames())])
	S.mute = true

var _legs := []

## Over the edges: straight in and straight out again, at his own running pace.
func _tour(what: String) -> Array:
	var o := []
	var s := 0.0
	var legs := []      # [name, from, to]
	match what:
		"fires":
			for f: Array in Ears._fires.slice(0, 60):
				if legs.size() < 4 and (legs.is_empty() or legs.all(func(l: Array) -> bool: return l[1].distance_to(Vector2(f[0].x, f[0].z)) > 40.0)):
					legs.append(["fire", Vector2(f[0].x, f[0].z) + Vector2(0, 7), Vector2(f[0].x, f[0].z) + Vector2(0, 14)])
		"doors":
			for d: Village.Door in Village.doors:
				if legs.size() >= 5 or not d.home or not legs.all(func(l: Array) -> bool: return l[1].distance_to(Vector2(d.x, d.z)) > 14.0): continue
				var to := Vector2(sin(d.a), cos(d.a))
				legs.append(["door", Vector2(d.x, d.z) - to * 2.0, Vector2(d.x, d.z) + to * 6.0])
		"water":
			var h0 := Vector2(h().p.x, h().p.z)
			var best := {"coast": [], "fresh": []}
			for i in range(-60, 61, 3): for j in range(-60, 61, 3):      # the shore nearest his start, and a brook or a lake's edge anywhere near
				var p := h0 + Vector2(i, j) * 3.0
				if absf(Land.coast(p.x, p.y)) < 1.5 and best.coast.is_empty(): best.coast = [p]
				var e := {"brook": 0.0, "lake": 0.0, "ice": 0.0}
				Ears._fresh(e, Vector3(p.x, Land.height(p.x, p.y), p.y))
				if best.fresh.size() < 2 and maxf(e.get("brook", 0.0), e.get("lake", 0.0)) > 0.8 and best.fresh.all(func(z: Vector2) -> bool: return z.distance_to(p) > 40.0): best.fresh.append(p)
			for p: Vector2 in best.coast + best.fresh: legs.append(["water", p, p + (h0 - p).normalized() * 45.0])
		"spots":
			Ears._spots(h().p)      # laid when first asked for
			var seen := []
			for q: Dictionary in Ears.spots:
				if q.what in seen or q.at.x > 2400.0 or Ears.SPOTS[q.what].day == "" and Ears.SPOTS[q.what].night == "": continue
				seen.append(q.what)
				legs.append([q.what, Vector2(q.at.x, q.at.z), Vector2(q.at.x, q.at.z) + Vector2(minf(150.0, q.wide * 3.2), 0.5)])
	for l: Array in legs:
		_legs.append([l[0], s])
		for q: Vector2 in [l[1], l[2], l[1]]:
			if o.size(): s += 1.5 if q == l[1] and l[1].distance_to(Vector2(o[-1][1], o[-1][3])) > 200.0 or o[-1][6] != l else Vector2(o[-1][1], o[-1][3]).distance_to(q) / 4.4 + 0.01
			o.append([s, q.x, 0.0, q.y, 0.0, atan2(l[2].x - l[1].x, l[2].y - l[1].y), l])
		s += 1.5
		o.append([s, l[1].x, 0.0, l[1].y, 0.0, 0.0, l])
	say("%d legs, %.0f s: %s" % [legs.size(), s, _legs])
	for q: Array in o: q.resize(6)
	return o

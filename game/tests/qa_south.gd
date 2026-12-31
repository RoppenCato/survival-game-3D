extends Bot
## The south walked as a player walks it: every street and road from its beginning to its end and back, and where he is held up (Vern, for Angus, GD).
##   GODOT="--fixed-fps 60" W=480 H=270 T=290 sh tools/play.sh qa_south all C:/folder [ways=street|road|shop|long ...]      only those whose name holds one of these
## data/south/ways.json is written by tools/world/south.py; another water that has one is walked with water=<its name>.

const AHEAD := 5.0

func play() -> void:
	if not want(FileAccess.file_exists(Waters.path("ways.json")), "%s has ways to walk" % Waters.now): return
	want(main.came_in < 9000, "it stands in %.1f s: a city has hundreds of houses, and what goes through all of them for each of them shows here" % (main.came_in / 1000.0))
	var ways: Array = JSON.parse_string(FileAccess.get_file_as_string(Waters.path("ways.json")))
	var only: PackedStringArray = (main.args.get("ways", "") as String).split("|", false)
	var back: bool = main.args.has("back")
	await step(90)
	for q: Array in ways:
		if not only.is_empty() and not Array(only).any(func(s: String) -> bool: return s in q[0]): continue
		var L: Array = q[1].duplicate()
		if back: L.reverse()
		await _walk(q[0], L)

## Along the line, looking a few metres ahead as one does; where he comes no further it is told, with what is there, and he is set down beyond it.
func _walk(name_: String, L: Array) -> void:
	await tp(L[0][0], L[0][1], L[1][0], L[1][1])
	var ahead := 0.9 if name_.begins_with("ashore") else 1.2 if name_.begins_with("castle") else 0.5 if name_.begins_with("shop") else AHEAD      # out of the water, up the steps and the nets and onto the quay
	var i := 0
	var held := 0
	var t := 0.0
	var was := Vector2(h().p.x, h().p.z)
	var high := 0.0
	var n := 0
	key(KEY_W)
	while i < L.size() - 1 and t < 400.0:
		while i < L.size() - 1 and dist(L[i][0], L[i][1]) < ahead: i += 1
		look(L[i][0], L[i][1])
		await step(3)
		t += F * 3
		n += 1
		high = maxf(high, h().p.y)
		if n % 20 == 0:
			var now := Vector2(h().p.x, h().p.z)
			if now.distance_to(was) < 1.4:
				held += 1
				_tell(name_)
				var to := Vector2(L[i][0], L[i][1])
				key(KEY_W, false)
				await tp(to.x, to.y)
				key(KEY_W)
			was = Vector2(h().p.x, h().p.z)
	key(KEY_W, false)
	await step(2)
	want(held == 0 and i >= L.size() - 1, "%s: %d m, up to %.1f m high, %d times held up" % [name_, L.size() * 3, high, held])

func _tell(name_: String) -> void:
	var p: Vector3 = h().p
	var f := Vector2(sin(main.view.yaw), cos(main.view.yaw))
	var at := Vector2(p.x, p.z) + f * 0.9
	var L := []
	for q in Things.near(p.x, p.z):
		if Vector2(q[0] - p.x, q[1] - p.z).length() < q[2] + 1.3 and q[3] > p.y + 0.3: L.append("%s %.1f" % [q[5] if q.size() > 5 else "post", q[2]])
	say("   held up on %s at %.1f, %.1f (%.2f high; the ground before him %.2f, floor %.2f): %s" % [name_, p.x, p.z, p.y, Land.height(at.x, at.y), Build.floor_at(at.x, at.y, p.y + 0.5), ", ".join(L)])

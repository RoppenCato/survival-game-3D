extends Bot
## Whether everybody lies in something of a night: what stands under each sleeping place of a water, and that the bed lies the way its sleeper does (275 in the south's city lay in the air, and 170 across their straw, 2026-12-31).
##   LIGHT=1 GODOT="--headless" sh tools/run.sh water=south bot=sleepers
## With pictures, from the bed's foot in the dead of night, by houses:   sh tools/run.sh water=south bot=sleepers "see=city_narrow_1,city_poor_1:2,homes_cot1" out=C:/folder     (:2 so many of each; hour=1; bright=1: a lamp by the eye)
## see=pairs:4,hides:2,children:3 instead of houses: two who share a bed, those on a hide by the hearth, the small ones; only=Dagnysnes

const LONG := {"bedV": 0.0, "strawBed": PI / 2, "decoBench0": PI / 2, "decoBench1": PI / 2, "iHide_2": 0.0, "bedC": PI / 2}      ## what one sleeps in, and how it is turned beside its sleeper
const HIGH := {"bedV": 0.55, "strawBed": 0.24, "decoBench0": 0.5, "decoBench1": 0.5, "iHide_2": 0.04, "bedC": 0.5}

## What stands under it: [kind, how far off, how much askew]; or nothing.
static func under(b: Dictionary) -> Array:
	var best := []
	for n: String in LONG:
		for i in Things.count(n):
			var t := Things.xf(Things.index(n, i))
			var off := Vector2(t.origin.x - b.x, t.origin.z - b.z).length()
			if off > 0.75 or absf(t.origin.y - b.y) > 0.9 or best and best[1] < off: continue
			var long: float = atan2(t.basis.z.x, t.basis.z.z) + LONG[n]
			best = [n, off, absf(fposmod(b.a - long + PI / 2, PI) - PI / 2)]
	return best

## The house he lies in, by its name among the things.
func _house(b: Dictionary) -> String:
	var best := ""
	var least := INF
	for n: String in Things.kinds:
		if not n.begins_with("city_") and not n.begins_with("homes_") and not n.begins_with("cold_") or n.contains("thatch") or n.contains("tile"): continue
		var s: AABB = Data.mesh(n, 0).get_aabb() if Things.count(n) else AABB()
		if s.size.x < 3.5 or s.size.y < 3.0 or s.size.z < 3.5 or s.get_volume() >= least: continue
		for i in Things.count(n):
			var t := Things.xf(Things.index(n, i))
			if absf(t.origin.x - b.x) > 20.0 or absf(t.origin.z - b.z) > 20.0: continue
			if s.has_point(t.affine_inverse() * Vector3(b.x, b.y + 0.5, b.z)):
				best = n
				least = s.get_volume()
	return best

func play() -> void:
	await get_tree().create_timer(2.0).timeout
	var none := {}
	var across := 0
	var had := {}
	for b: Dictionary in Village.beds:
		var u := under(b)
		var h := _house(b)
		if u.is_empty() and Bedclothes.bunk(b).get("house"): u = ["bunk", 0.0, 0.0]      # built into the houses of Skuggaby
		if u.is_empty(): none.get_or_add(h, []).append(b)
		else:
			had[u[0]] = had.get(u[0], 0) + 1
			if u[2] > 0.3: across += 1
	for h: String in none: say("   nothing under %d in %s, the first at %.1f, %.1f" % [none[h].size(), h, none[h][0].x, none[h][0].z])
	want(none.is_empty(), "every one of %d sleeping places has something to lie on: %s" % [Village.beds.size(), had])
	want(across == 0, "and lies the way its sleeper does: %d lie across it" % across)
	if not main.args.has("see"): return
	main.hud.visible = false
	main.free_eye = true
	var theirs := []      # the beds somebody has tonight come first: whoever lies there is in his own
	Play.S.day.t = float(main.args.get("hour", 1))
	for p in Folk._places:
		if main.args.has("only") and p.p.name != main.args.only: continue
		await tp(p.p.focus[0], p.p.focus[1])
		for i in 60:
			if p.laid: break
			await get_tree().create_timer(0.05).timeout
		for q in p.who if p.laid else []: if q.bed: theirs.append(q.bed.bed)
	var by := {}
	for b: Dictionary in theirs: by[_house(b)] = by.get(_house(b), 0) + 1
	say("in their own beds tonight: %d, by houses %s" % [theirs.size(), by])
	for one: String in main.args.see.split(","):
		var left := int(one.get_slice(":", 1)) if one.contains(":") else 1
		if one.get_slice(":", 0) in ["pairs", "hides", "children"]:
			await _those(one.get_slice(":", 0), left)
			continue
		for b: Dictionary in theirs + (Village.beds if not main.args.has("own") else []):
			if left <= 0: break
			if not _house(b).begins_with(one.get_slice(":", 0)): continue
			await _look(b, "%s_%d" % [one.get_slice(":", 0), left])
			left -= 1

## Two in a bed, whoever lies on a hide by the hearth, the children; spread over the villages.
func _those(what: String, left: int) -> void:
	for n in 40:
		for p in Folk._places:
			if main.args.has("only") and p.p.name != main.args.only or not p.laid and what != "" and left <= 0: continue
			if not p.laid: await tp(p.p.focus[0], p.p.focus[1])
			var L: Array = p.who.filter(func(q: Folk.Soul) -> bool: return q.bed != null and (q.bed.bed.has("of") if what == "pairs" else q.bed.bed.get("hide", false) if what == "hides" else q.more.has("child")))
			if what == "pairs": L = L.filter(func(q: Folk.Soul) -> bool: return L.find_custom(func(o: Folk.Soul) -> bool: return is_same(o.bed.bed.of, q.bed.bed.of)) == L.find(q))
			if n >= L.size() or left <= 0: continue
			await _look(L[n].bed.bed, "%s_%s_%s" % [what, p.p.name, L[n].n])
			left -= 1

func _look(b: Dictionary, name: String) -> void:
	Play.S.day.t = float(main.args.get("hour", 1))
	await tp(b.x + sin(b.a) * 1.2, b.z + cos(b.a) * 1.2)
	h().visible = false
	var who: Folk.Soul = null
	for i in 80:
		await get_tree().create_timer(0.05).timeout
		for p in Folk._places:
			if p.laid:
				for s in p.who: if s.bed and is_same(s.bed.bed, b): who = s
		if who: break
	var whose := who.n if who else ""
	if who:
		Folk._stand_at(who, who.bed)
		for q in who.v.who:      # and whoever shares it
			if q != who and q.bed and b.has("of") and is_same(q.bed.bed.get("of"), b.of):
				Folk._stand_at(q, q.bed)
				whose += " and " + q.n
	else:      # nobody has it tonight: somebody of the place is laid in it, to see how he would lie
		for p in Folk._places:
			for s in p.who if p.laid else []:
				if s.tall > 0.85 and s.post == null and (who == null or Vector2(s.x - b.x, s.z - b.z).length() < Vector2(who.x - b.x, who.z - b.z).length()): who = s
		if who:
			var at := Folk.Spot.new()
			at.x = b.x + sin(b.a)
			at.z = b.z + cos(b.a)
			at.yaw = b.a
			at.bed = b
			Folk._stand_at(who, at)
	await get_tree().create_timer(1.0).timeout
	var on := Vector3(sin(b.a), 0, cos(b.a))
	var c := Vector3(b.x, b.y, b.z)
	var cam: Camera3D = main.cam
	cam.global_position = c + on * 1.75 + on.cross(Vector3.UP) * float(main.args.get("side", 0.7)) + Vector3(0, 1.45, 0)
	cam.look_at(c + Vector3(0, 0.35, 0) - on * 0.3)
	if main.args.has("near"):      # his face, from over his knees
		cam.global_position = c + on * 0.35 + on.cross(Vector3.UP) * float(main.args.get("side", 0.7)) * 0.5 + Vector3(0, 1.5, 0)
		cam.look_at(c + Vector3(0, 0.6, 0) - on * 0.55)
	h().p = cam.global_position      # or what stands between the eye and him is seen through
	var lamp: OmniLight3D = null
	if main.args.has("bright"):
		lamp = OmniLight3D.new()
		lamp.omni_range = 7.0
		lamp.light_energy = 2.0
		add_child(lamp)
		lamp.global_position = cam.global_position + Vector3(0, 0.4, 0)
	main.sky.tick(0.0, true)
	main.light_up()
	for i in 6:
		Lights.tick(0.2)
		for n in 6: Folk.tick(0.05, h())      # what lies over him has come
		main.things.tick(cam.global_position, true)
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, name])
	say("%s: %s lies at %.1f, %.1f, %s" % [name, whose if whose else "(nobody's: %s laid there)" % who.n if who else "nobody", b.x, b.z, under(b)])
	if lamp: lamp.queue_free()

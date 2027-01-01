extends Bot
## One place looked at for some minutes, a picture every so often, side by side on a sheet; or somebody followed from so many metres:
##   W=3440 H=1440 sh tools/run.sh bot=village_strip name=bryn eye=352,140,2 to=384,100,2 hour=9.5 every=12 n=12 out=C:/folder [water=south] [kind=rain] [season=winter] [before=90: seconds of their day that pass first: who comes from elsewhere has arrived]
##   ... act=sweep: he is set on that errand; any=1: or whoever of his village can go on it; after=60: the first picture so many seconds in; side=1.6: from which side of him, in radians
##   ... who=Gorm off=5 (metres; he is looked at from before and beside him, over free ground) every=5 n=16
##   ... eye= to= off=16 crop=260 every=0.0167 n=24 cols=12: out of the full picture, one who stands at something about 16 m from the eye, picture for picture (does=net,spin: only one at these), to see whether he moves evenly
## eye, to: x, z and metres over the ground there. wide: how wide each picture is on the sheet (860); cols. The sheet says the hour under each, and what he whom one follows is about.

func play() -> void:
	var a: Dictionary = main.args
	Play.S.day.t = float(a.get("hour", "10"))
	if a.has("season"): Sky3.set_season(a.season, true)
	if a.has("kind"): Sky3.set_kind(a.kind)
	if not a.has("glass"):      # glass=1: with what stands on it
		main.hud.visible = false
		UI.it.visible = false
	var eye := _v(a.get("eye", "0,0,0"))
	var to := _v(a.get("to", "0,0,0"))
	var who: Folk.Soul = null
	if a.has("who"):
		who = Folk.by_name(a.who.replace("_", " "))
		to = Vector3(who.v.p.focus[0], 0, who.v.p.focus[1])
	await tp(to.x + 1.0, to.z + 1.0)
	for v in Folk._places:
		if Vector2(v.p.focus[0] - to.x, v.p.focus[1] - to.z).length() > 190.0: continue
		while not v.laid:
			await step(1)
			await get_tree().process_frame
		var lines := {}
		for p: Errand.Place in v.ground.has.get("line", []): lines["%s %.0f %.0f" % [p.thing.n, p.thing.at.x, p.thing.at.y]] = p.thing.full
		say("washing out at %s: %s" % [v.p.name, lines])
		if a.has("lines"): _lines(v)
		if a.has("act"): for p: Errand.Place in v.ground.has.get(Acts.row(a.act).get("steps", [{"to": ""}])[0].to, []): say("    a place for it: %.1f %.1f, from %s, %s" % [p.x, p.z, p.from, "taken" if p.by else "free"])
		for q in v.who: Folk._wakes(q)
		var p: Errand.Place = null
		for i in 900:      # set on this errand from its beginning, as soon as there is room for it
			if who == null or who.v != v or not a.has("act") or p: break
			if i % 10 == 0 and a.has("any"): who = v.who[(i / 10) % v.who.size()]
			if i % 10 == 0 and who.st == "stay" and (not a.has("any") or a.act in who.e.can):
				Folk._off(who)
				p = Errand._begin(v.ground, who.e, a.act)
				if p: Folk._go(who, p)
			Folk.tick(0.1, main.hero)
			Play.S.day.t += 0.1 / 95.0
			if i % 40 == 0: await get_tree().process_frame
		if who and who.v == v and who.bed: say("his bed: %s, house %s" % [who.bed.bed, who.spot.bed if who.spot else {}])
		if a.has("act") and who and who.v == v: say("%s sets out: %s" % [a.act, p != null])
	for i in int(10.0 * float(a.get("before", "0"))):
		Folk.tick(0.1, main.hero)
		Play.S.day.t += 0.1 / 95.0
		if i % 20 == 0: await get_tree().process_frame
	main.free_eye = true
	main.hero.visible = false
	var far := float(a.get("off", "5"))
	var n := int(a.get("n", "12"))
	var cols := int(a.get("cols", "4"))
	var wide := int(a.get("wide", "860"))
	var high := int(wide * float(get_viewport().get_visible_rect().size.y) / get_viewport().get_visible_rect().size.x)
	var sheet := Image.create(cols * wide, ceili(float(n) / cols) * high, false, Image.FORMAT_RGB8)
	var at := Vector3.ZERO
	var crop := int(a.get("crop", "0"))
	var him: Folk.Soul = null
	if crop: sheet = Image.create(cols * crop, ceili(float(n) / cols) * crop, false, Image.FORMAT_RGB8)
	for i in n:
		var left := float(a.get("every", "10")) if i else float(a.get("after", "3"))
		while left > 0.0:
			var fast := left > 1.0
			var dt := 0.1 if fast else minf(left, 1.0 / 30.0)
			left -= dt
			if left < 0.001: left = 0.0
			if who: at = _beside(who, far, at)
			var from := at if who else eye
			main.hero.p = Vector3(from.x, from.y - 1.7, from.z) + (Vector3(0, 0, 0) if who else (eye - to).normalized() * 3.0)
			main.step(dt)
			main.hero.visible = false
			main.cam.fov = float(a.get("fov", "40"))
			main.cam.global_position = from
			main.cam.look_at(Vector3(who.x, who.y + 0.95, who.z) if who and not (who.st == "stay" and who.spot and who.spot.bed) else Vector3(who.spot.bed.x, who.spot.bed.y + 0.6, who.spot.bed.z) if who else to)
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var m := get_viewport().get_texture().get_image()
		m.convert(Image.FORMAT_RGB8)
		if crop:
			if him == null:
				var best := INF
				for v in Folk._places: for q in v.who:
					var by := Vector3(q.x, q.y + 0.9, q.z)
					if q.st != "stay" or q.e == null or q.d > 90.0 or main.cam.is_position_behind(by) or a.has("does") and not Folk._does(q) in a.does.split(","): continue
					var on: Vector2 = main.cam.unproject_position(by) * m.get_width() / get_viewport().get_visible_rect().size.x
					if on.x < crop or on.y < crop or on.x > m.get_width() - crop or on.y > m.get_height() - crop: continue
					var hit := get_viewport().world_3d.direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(eye, by))
					var off := absf(eye.distance_to(by) - far) + (0.0 if hit.is_empty() else 3.0) + (0.0 if Folk._does(q) else 5.0)
					if off < best:
						best = off
						him = q
				if him: say("%s: %s, %.1f m from the eye" % [him.n, Folk._does(him), eye.distance_to(Vector3(him.x, him.y + 0.9, him.z))])
			if him == null: continue
			var on: Vector2 = main.cam.unproject_position(Vector3(him.x, him.y + 0.9, him.z)) * m.get_width() / get_viewport().get_visible_rect().size.x
			sheet.blit_rect(m, Rect2i(int(on.x) - crop / 2, int(on.y) - crop / 2, crop, crop), Vector2i(i % cols * crop, i / cols * crop))
			continue
		if a.has("each"): m.save_png("%s/%s_%02d.png" % [out, a.get("name", "strip"), i])
		m.resize(wide, high, Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(m, Rect2i(0, 0, wide, high), Vector2i(i % cols * wide, i / cols * high))
		if who: say("%d: %05.2f %s, step %d, %s, %s with %s; load %s, %.1f m from the eye" % [i, Play.S.day.t, who.e.act, who.e.k, who.st, Folk._does(who), who.mate.n if who.mate else "nobody", who.load, at.distance_to(Vector3(who.x, who.y, who.z))])
		else: say("%d: %05.2f " % [i, Play.S.day.t] + ", ".join(_seen(eye, to)))
	if a.has("lines"): for v in Folk._places: if v.laid: _lines(v)
	sheet.save_jpg("%s/%s.jpg" % [out, a.get("name", "strip")], 0.9)

## Every washing line near a village, whether its thing is drawn, and whether Traces has it.
func _lines(v: Folk.Place) -> void:
	for n: String in ["washLine_1", "washLine_2"]:
		for i in Things.count(n):
			var g := Things.index(n, i)
			var at := Things.xf(g).origin
			if Vector2(at.x - v.p.focus[0], at.z - v.p.focus[1]).length() > 90.0: continue
			var L := Traces.it.lines.filter(func(l: Traces.Line) -> bool: return l.thing.at.distance_to(Vector2(at.x, at.z)) < 0.05) if Traces.it else []
			say("%s %d at %.1f %.1f: hidden %d, %s" % [n, i, at.x, at.z, Things.it.off[g], "washing drawn: %s, full: %s" % [L[0].wash.visible, L[0].thing.full] if L else "nobody hangs at it"])

func _v(s: String) -> Vector3:
	var L := s.split_floats(",")
	return Vector3(L[0], Land.height(L[0], L[1]) + L[2], L[1])

func _seen(eye: Vector3, to: Vector3) -> Array:
	var o := []
	for q in Folk.list:
		var d := Vector3(q.x, q.y + 1, q.z) - eye
		if d.length() < 70.0 and d.normalized().dot((to - eye).normalized()) > 0.80: o.append("%s %s%s" % [q.n, q.e.act if q.e and q.e.act else "-", " (walks%s)" % (", " + q.load if q.load else "") if q.st == "walk" else ""])
	return o

## An eye that far from him with nothing between: where it was as long as that will do.
func _beside(q: Folk.Soul, far: float, was: Vector3) -> Vector3:
	var good := func(p: Vector2) -> bool: return not Houses.between(p.x, p.y, q.x, q.z, q.y) and Things.near(p.x, p.y).all(func(o: Array) -> bool: return Vector2(o[0], o[1]).distance_to(p) > o[2] + 0.4) and is_same(Houses.room_at(p.x, p.y), Houses.room_at(q.x, q.z))
	var w := Vector2(was.x, was.z)
	var at := Vector2(q.x, q.z)
	if was != Vector3.ZERO and w.distance_to(at) > far * 0.55 and w.distance_to(at) < far * 1.6 and good.call(w): return Vector3(w.x, maxf(Land.height(w.x, w.y), q.y) + 1.6, w.y)
	for k: float in [1.0, 0.7, 0.45]:
		for i in 16:
			var a: float = q.yaw + float(main.args.get("side", "0.7")) + (i / 2) * (0.4 if i % 2 else -0.4)
			var p: Vector2 = at + Vector2(sin(a), cos(a)) * far * k
			if good.call(p): return Vector3(p.x, maxf(Land.height(p.x, p.y), q.y) + 1.6, p.y)
	return Vector3(q.x + sin(q.yaw + 0.7) * far * 0.45, q.y + 1.7, q.z + cos(q.yaw + 0.7) * far * 0.45)

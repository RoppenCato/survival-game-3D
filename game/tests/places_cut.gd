extends Bot
## Not a test: the pictures of the book's places, cut out of the game's own map (src/ui/chart.gd), of the water that stands. Made anew when the land has been: sh tools/ui/places.sh
##   sh tools/run.sh bot=places_cut water=south out=C:/folder        writes <place>.webp, and into places.json {place: [water, x, z, how many metres it is wide, the map's sign that stands in its middle]}

const SIZE := Vector2(444, 262)      ## in units, as the page shows it; two points to a unit
const HOME := {"burnt-steading": [-4.0, 14.0, 190.0], "almey": 4, "brynjasmark": "v0", "saltvik": "v3", "ulfarstad": "v4", "tangholm": "v5"}
const MID := {"steinborg": [0.0, 244.0]}      ## the middle of the picture, where it is not that of the place
const WIDE := {"steinborg": 440.0, "vesterborg": 300.0, "skuggaby": 250.0, "inn": 150.0, "church": 170.0, "hetta": 420.0, "rimfonn": 380.0, "skuggafjord": 420.0, "stair": 230.0, "brynjasmark": 270.0}

func play() -> void:
	Play.trial = true
	Play.S.season = "summer"
	await step(5)
	UiChart.see_all()
	UiChart.tick()
	var at := _where()
	var vp := SubViewport.new()
	vp.size = Vector2i(SIZE * 2.0)
	vp.disable_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	vp.canvas_transform = Transform2D().scaled(Vector2(2, 2))
	var paper := UiChart.Paper.new()
	vp.add_child(paper)
	paper.position = Vector2.ZERO
	paper.size = SIZE
	for id: String in at:
		var a: Array = at[id]
		paper.aim(Vector2(a[0], a[1]), SIZE.x / float(a[2]))
		for q in [paper.stands, paper.swims, paper.bounds]: q.queue_redraw()
		for i in 5: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var im := vp.get_texture().get_image()
		im.convert(Image.FORMAT_RGB8)
		im.save_webp("%s/%s.webp" % [main.args.out, id], true, 0.92)
		say("%s: %.0f, %.0f, %.0f m wide" % [id, a[0], a[1], a[2]])
	var to := "%s/places.json" % main.args.out
	var all: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(to)) if FileAccess.file_exists(to) else {}
	for id: String in all.keys(): if all[id][0] == Waters.now: all.erase(id)
	for id: String in at:
		var a: Array = at[id]
		all[id] = [Waters.now, snappedf(a[0], 0.1), snappedf(a[1], 0.1), snappedf(a[2], 0.1), _sign(Vector2(a[0], a[1]))]
	var f := FileAccess.open(to, FileAccess.WRITE)
	f.store_string(JSON.stringify(all, "", true).replace("],", "],\n") + "\n")
	f.close()
	want(at.size() > 5, "%d places" % at.size())

## A cave or a cairn has no house to be known by: the sign the map gives it.
func _sign(at: Vector2) -> String:
	for p: Dictionary in UiChart.places: if p.pic in ["cave", "cairn", "wreck"] and Vector2(p.x, p.z).distance_to(at) < 30.0: return p.pic
	return ""

func _where() -> Dictionary:
	var o := {}
	if Waters.at_home():
		for id: String in HOME:
			var h: Variant = HOME[id]
			if h is Array: o[id] = h
			elif h is int: for l: Dictionary in Data.home().lands: if int(l.id) == h: o[id] = [l.cx, l.cz, l.r * 3.6]
			if h is String: for v: Dictionary in Village.places: if "v%d" % int(v.i) == h: o[id] = [v.x, v.z, WIDE.get(id, 210.0)]
		o["troll-cave"] = [Cave.MOUTH.x, Cave.MOUTH.z, 260.0]
		return o
	var P: Dictionary = Text.file("waters").places
	for id: String in P:
		var q: Dictionary = P[id]
		if q.water != Waters.now or not id in Pages.AT: continue
		var w: float = WIDE.get(id, 210.0)
		for v: Dictionary in Village.places: if v.get("key", "") == id: o[id] = [v.x, v.z, w]
		var m: Variant = Waters.it.marks.get(id)
		if not o.has(id) and m: o[id] = [m[0], m[1], w] if m[0] < Land.UNDER else [Cave.MOUTH.x, Cave.MOUTH.z, w]
		if not o.has(id) and q.kind == "island": for l: Land.Isle in Land.isles: if l.info.get("key", "") == id: o[id] = [l.info.cx, l.info.cz, l.info.r * 3.0]
		if MID.has(id): o[id] = MID[id] + [w]
		if not o.has(id): say("   no place on the map: %s (%s)" % [id, q.kind])
		elif q.kind == "island": o[id][2] = clampf(float(o[id][2]), 150.0, 1100.0)
	return o

extends Node3D
## A bare stage to look at the figures on (tools/figs.sh):
##   figs="wolf run; bear attack; man walk"   one sheet for each: figure and movement. "list" tells what there is
##        figures: hero, arnor, man, woman, deer, boar, wolf, bear, cow, sheep, goat, hen; "man:mail,helm,trousers,boots,fists" dresses him in these meshes
##   out=C:/folder    where the sheets go, as <figure>_<movement>.png
##   n=8              pictures along the movement's time     from=0 to=1   the part of it
##   views=side,front,eye   rows; also back, left, three, top, close
##   cell=360x360     size of one picture                    clock=11      the hour
##   go=1.4           metres a second he walks over the ground while it goes (marks each half metre): do his feet slide?
##   hold=ironSword,roundShield_3   in his right hand and on his arm
##   rack="ironSword,raidAxe:1;shield"   things instead of figures, hung in a row, a semicolon for the next row; ":1" the far shape; wide=0.3 between them, tall=1.6 a row, turn=0.5 how far round, face=1 shields: their faces to the eye

##   line="hero:body,face,tunic,trousers,shoes,armL,armR,ironCap@run:0.3;man:mail,helm@idle"   dressed figures side by side in one picture (who:what he wears@movement:where in it), as line.jpg;
##        low=0 high=1.95 the height that fills it, wide=1.0 between them, turn=0.5,3.1 a row for each such turn, tint=mesh:colour,..   hold= as above

##   plan=C:/jobs.json   many of these in one run: a list of such arguments, each with "as": the name of its picture
##   icons=1 out=C:/folder [only=woolHood how=0.75,0.5,,3.65,1.7]  each thing of Garb by itself with nothing behind it, <item>.png, for the bag's pictures (then tools/art/worn.py)

const VIEWS := {"front": [0.0, 0.06, 0.0], "side": [PI / 2, 0.05, 0.0], "left": [-PI / 2, 0.05, 0.0], "back": [PI, 0.06, 0.0], "three": [0.75, 0.14, 0.0], "top": [0.6, 1.3, 0.0], "eye": [PI, 0.16, 5.6], "close": [0.5, 0.05, -1.0]}
const GROUND := 80.0

var main: Main
var a := {}

func _ready() -> void:
	main = load("res://main.tscn").instantiate()
	add_child(main)
	a = main.args
	main.by_hand = true
	main.free_eye = true
	main.hud.visible = false
	main.hero.visible = false
	for f in Beasts.list: f.visible = false
	for n in main.get_children():
		if n is Sea or n is Houses or n is Small: n.visible = false
	main.sky.hour = float(a.get("clock", "11"))
	main.sky.pace = 0.0
	main.sky.tick(0.0, true)
	add_child(_floor())
	await _go()
	get_tree().quit()

func _floor() -> MeshInstance3D:
	var p := PackedVector3Array()
	var c := PackedByteArray()
	var nm := PackedVector3Array()
	var ix := PackedInt32Array()
	for i in range(-60, 60):
		for k in range(-6, 6):
			var x := k * 5.0
			var z := i * 0.5
			var o := p.size()
			for v in [Vector3(x, 0, z), Vector3(x + 5, 0, z), Vector3(x + 5, 0, z + 0.5), Vector3(x, 0, z + 0.5)]:
				p.append(v)
				nm.append(Vector3.UP)
				c.append_array([128, 146, 78, 255] if i % 2 else [118, 136, 70, 255])
			ix.append_array([o, o + 1, o + 2, o, o + 2, o + 3])
	var s := []
	s.resize(Mesh.ARRAY_MAX)
	s[Mesh.ARRAY_VERTEX] = p
	s[Mesh.ARRAY_NORMAL] = nm
	s[Mesh.ARRAY_CUSTOM0] = c
	s[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, s, [], {}, Data.COLOUR)
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = Fig.material()
	mi.position.y = GROUND
	return mi

const DRESS := {"man": ["head_m1", "head_m1_hair", "tunicA", "tunicA_trim", "trousers", "boots", "arms"], "woman": ["head_f1", "head_f1_hair", "dress", "dress_trim", "dress_shift", "boots", "armsF"],
	"hero": ["armL", "armR", "bare", "body", "face", "feet", "legs", "shirt", "shorts", "wrap"], "arnor": ["body", "hammer"]}

func make(who: String) -> Fig:
	var w := who.split(":")
	if w[0] == "look":       # a whole man out of Garb.MEN: "look:guard,2"
		return Fig.person(Garb.look(w[1].get_slice(",", 0), int(w[1].get_slice(",", 1))))
	var file: String = "people" if w[0] in ["man", "woman"] else w[0]
	if not DRESS.has(w[0]): return Fig.beast(file)
	var wear: Array = Array(w[1].split(",")) if w.size() > 1 else DRESS[w[0]]
	var f := Fig.person({"file": file, "wear": wear, "helm": wear.any(func(n: String) -> bool: return Garb.PIECE.get(n, {}).has("helm"))})
	var h: PackedStringArray = a.get("hold", "").split(",", false)
	if h.size(): f.hold("R", h[0])
	if h.size() > 1: f.hold("arm", h[1])
	return f

## Things side by side against the sky, for judging a set together.
func rack() -> void:
	var rows: PackedStringArray = a.rack.split(";", false)
	var wide := float(a.get("wide", "0.3"))
	var tall := float(a.get("tall", "1.6"))
	var most := 1
	for r in rows.size():
		var row: PackedStringArray = rows[r].split(",", false)
		most = maxi(most, row.size())
		for i in row.size():
			var w := row[i].split(":")
			var m := Fig.thing(w[0])
			if m == null: continue
			if w.size() > 1: m.mesh = Data.mesh(w[0], int(w[1]))
			add_child(m)
			var box := m.mesh.get_aabb()
			m.rotation = Vector3(PI / 2, 0, float(a.get("turn", "0.5"))) if a.has("face") else Vector3(0, float(a.get("turn", "0.5")), 0)
			m.position = Vector3((i - (row.size() - 1) / 2.0) * wide, GROUND + 6.0 + (rows.size() - 1 - r) * tall - (0.0 if a.has("face") else box.get_center().y), 0)
	var h := rows.size() * tall
	var s := get_viewport().get_visible_rect().size
	h = maxf(h, most * wide * s.y / s.x)
	main.cam.fov = 24.0
	var mid := Vector3(0, GROUND + 6.0 + (rows.size() - 1) * tall * 0.5, 0)
	main.cam.look_at_from_position(mid + Vector3(0, 0, h * 0.5 / tan(deg_to_rad(12.0))), mid)
	Fig.look_from(main.cam.global_transform)
	RenderingServer.global_shader_parameter_set("uHero", mid)
	main.light_up()
	for k in 4: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var file: String = a.get("out", "build") + "/rack.jpg"
	DirAccess.make_dir_recursive_absolute(file.get_base_dir())
	get_viewport().get_texture().get_image().save_jpg(file, 0.92)
	print(file)

## Dressed figures in a row, a row for each side they are seen from.
func line() -> void:
	var L: PackedStringArray = a.line.split(";", false)
	var turns: PackedStringArray = a.get("turn", "0.45").split(",")
	var low := float(a.get("low", "-0.03"))
	var tall := float(a.get("high", "1.98")) - low
	var wide := float(a.get("wide", "1.0"))
	var s := get_viewport().get_visible_rect().size
	main.cam.fov = 20.0
	var all: Image
	for r in turns.size():
		var F: Array[Fig] = []
		for i in L.size():
			var w := L[i].split("@")
			var f := make(w[0])
			add_child(f)
			f.position = Vector3((i - (L.size() - 1) / 2.0) * wide, GROUND, 0)
			f.rotation.y = float(turns[r])
			for t: String in a.get("tint", "").split(",", false): f.tint(t.get_slice(":", 0), Color(t.get_slice(":", 1)))
			var c := (w[1] if w.size() > 1 else "idle:0.2").split(":")
			f.play_at(c[0], float(c[1]) if c.size() > 1 else 0.0, 0.001)
			f.tick(0.1)
			F.append(f)
		var cut := s.x * tall / (L.size() * wide)        # so many dots high is a row
		cut = minf(cut, s.y)
		var d := tall * (s.y / cut) * 0.5 / tan(deg_to_rad(10.0))
		var mid := Vector3(0, GROUND + low + tall * 0.5, 0)
		main.cam.look_at_from_position(mid + Vector3(0, d * 0.05, d), mid)
		Fig.look_from(main.cam.global_transform)
		RenderingServer.global_shader_parameter_set("uHero", mid)
		main.light_up()
		for k in 4: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var im := get_viewport().get_texture().get_image()
		im.convert(Image.FORMAT_RGB8)
		var hc := int(cut * im.get_height() / s.y)
		if all == null: all = Image.create(im.get_width(), hc * turns.size(), false, Image.FORMAT_RGB8)
		all.blit_rect(im, Rect2i(0, int((im.get_height() - hc) / 2.0), im.get_width(), hc), Vector2i(0, hc * r))
		for f in F: f.free()
	var file: String = "%s/%s.jpg" % [a.get("out", "build"), a.get("as", "line")]
	DirAccess.make_dir_recursive_absolute(file.get_base_dir())
	all.save_jpg(file, 0.93)
	print(file)

## What of a thing is shown for its picture, when it is not all its meshes on him from half aside: [from where, how high the eye stands, another mesh, how he is turned, how much lighter: a hood that lies down is seen from behind]
const SHOWN := {"woolHood": [0.75, 0.5, "", 3.65, 1.7], "highBoots": [0.9, 0.5], "furBoots": [0.9, 0.5], "boundLegs": [0.35, 0.1], "bracers": [1.2, 0.2], "furGloves": [1.2, 0.2, "looseL"], "woolCloak": [0.5, 0.15], "jarlCloak": [0.5, 0.15]}

func icons() -> void:
	var two := UiFigure.window()
	var v: SubViewport = two[0]
	var eye: Camera3D = two[1]
	v.size = Vector2i(1024, 1024)
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(v)
	var out: String = a.get("out", "build")
	DirAccess.make_dir_recursive_absolute(out)
	for it: String in Garb.PIECE:
		var P: Dictionary = Garb.PIECE[it]
		if a.has("only") and it not in str(a.only).split(","): continue
		var how: Array = SHOWN.get(it, [0.55, 0.16])
		if a.has("how"): how = Array(str(a.how).split(",")).map(func(x: String) -> Variant: return float(x) if x.is_valid_float() else x)
		var f := Fig.person({"file": "hero", "wear": P.on + ([how[2]] if how.size() > 2 and how[2] else [])})
		add_child(f)
		if P.has("dye"): for n: String in [P.dye[0], P.get("also", P.dye[0])]: f.tint(n, Garb.colour(P.dye[1])* (how[4] if how.size() > 4 else 1.0))
		if P.has("glove"): f.tint("looseL", Color(0.50, 0.46, 0.44))
		f.position = Vector3(0, GROUND, 0)
		if how.size() > 3: f.rotation.y = how[3]
		f.play_at("idle", 0.2, 0.001)
		f.tick(0.1)
		var box := AABB()
		for n: String in P.on: box = box.merge(f.parts[n].mesh.get_aabb()) if box.size != Vector3.ZERO else f.parts[n].mesh.get_aabb()
		for n: String in f.parts: (f.parts[n] as MeshInstance3D).layers |= UiFigure.LAYER
		var mid := Vector3(0, GROUND + box.get_center().y, 0)
		var far: float = maxf(box.size.y, minf(box.size.x, 1.3)) * (0.85 if it.ends_with("Boots") else 0.62) / tan(deg_to_rad(12.0))
		eye.near = 0.05
		eye.look_at_from_position(mid + Vector3(sin(how[0]) * cos(how[1]), sin(how[1]), cos(how[0]) * cos(how[1])) * far, mid)
		Fig.look_from(eye.global_transform)
		RenderingServer.global_shader_parameter_set("uHero", mid)
		main.light_up()
		for k in 4: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		v.get_texture().get_image().save_png("%s/%s.png" % [out, it])
		f.free()
	print("ICONS ", out)

func _go() -> void:
	if a.has("plan"):      # many in one run: a file with a list of such arguments, each with "as", the name of its picture
		var plan: Array = JSON.parse_string(FileAccess.get_file_as_string(a.plan))
		var own := a.duplicate()
		own.erase("plan")
		for job: Dictionary in plan:
			a = own.merged(job, true)
			await _go()
		return
	if a.has("icons"):
		await icons()
		return
	if a.has("line"):
		await line()
		return
	if a.has("rack"):
		await rack()
		return
	if a.get("figs", "list") == "list":
		for k in ["hero", "arnor", "people", "deer", "boar", "wolf", "bear", "cow", "sheep", "goat", "hen"]:
			var s := Fig.src(k)
			print(k, ": ", ", ".join(s.clips.keys().map(func(c: String) -> String: return "%s %.2f" % [c, s.clips[c].t])))
			if s.meshes.size() > 1: print("   wears ", ", ".join(s.meshes.keys()))
		return
	for job: String in a.figs.split(";", false):
		var w := job.strip_edges().split(" ", false)
		var f := make(w[0])
		add_child(f)
		var c: String = w[1] if w.size() > 1 else "idle"
		if not f.has_clip(c):
			print(w[0], " has no ", c, ": ", ", ".join(f.clips()))
			f.free()
			continue
		await sheet(f, "%s_%s" % [w[0].replace(":", "_").replace(",", "_").left(40), c], func(i: int, u: float) -> void:
			f.position = Vector3(0, GROUND, float(a.get("go", "0")) * u * f.span(c))
			f.play_at(c, u, 0.001)
			f.tick(0.1))
		f.free()

## A sheet: rows are views, columns moments; `pose` is called with the number of the moment and its place in the whole.
func sheet(f: Fig, name_: String, pose: Callable) -> void:
	var n := int(a.get("n", "8"))
	var views: PackedStringArray = a.get("views", "side,front,eye").split(",")
	var cell: PackedStringArray = a.get("cell", "360x360").split("x")
	var cw := int(cell[0])
	var ch := int(cell[1])
	var box := AABB()
	for m in f.parts.values(): box = box.merge(m.mesh.get_aabb())
	var high := maxf(box.size.y, box.size.z) * f.size * float(a.get("room", "1.12"))
	var all := Image.create(cw * n, ch * views.size(), false, Image.FORMAT_RGB8)
	var u0 := float(a.get("from", "0"))
	var u1 := float(a.get("to", "1"))
	_look(f, views[0], high, ch)
	for i in n:
		pose.call(i, lerpf(u0, u1, i / float(n)))
		for r in views.size():
			_look(f, views[r], high, ch)
			for k in 2: await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var im := get_viewport().get_texture().get_image()
			im.convert(Image.FORMAT_RGB8)
			all.blit_rect(im, Rect2i((im.get_width() - cw) / 2, (im.get_height() - ch) / 2, cw, ch), Vector2i(cw * i, ch * r))
	var file: String = "%s/%s.png" % [a.get("out", "build"), name_]
	DirAccess.make_dir_recursive_absolute(file.get_base_dir())
	all.save_png(file)
	print(file)

func _look(f: Fig, view: String, high: float, ch: int) -> void:
	var v: Array = VIEWS[view]
	var H := get_viewport().get_visible_rect().size.y
	var eye: float = v[2]
	var mid := f.global_position + Vector3(0, high * 0.42, 0)
	main.cam.fov = 62.0 if eye > 0.0 else 24.0
	var d := eye
	if eye <= 0.0: d = high * (0.45 if eye < 0.0 else 1.0) * H / ch * 0.5 / tan(deg_to_rad(main.cam.fov) * 0.5)
	if eye < 0.0: mid.y = f.global_position.y + high * 0.82
	var yaw := f.rotation.y + float(v[0])
	var p := mid + Vector3(sin(yaw) * cos(v[1]), sin(v[1]), cos(yaw) * cos(v[1])) * d
	main.cam.look_at_from_position(p, mid)
	Fig.look_from(main.cam.global_transform)
	RenderingServer.global_shader_parameter_set("uHero", f.global_position)
	main.light_up()

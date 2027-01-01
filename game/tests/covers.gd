extends Sheet
## Those who sleep, each in every kind of bed there is, from the bed's foot and from its side (Folk._in_bed, src/bedclothes.gd): nothing of their clothes is to come through what lies over them, and nobody lies there in boots with nothing over him.
##   GODOT="--fixed-fps 60" T=170 W=1100 H=900 sh tools/run.sh bot=covers most=160 out=C:/folder [who=man,woman,old,elder,north,girl,boy,lass,me] [bed=straw,bench,furs,hide,box,own] [side=foot,side,face,in] [cell=440] [tag=_old] [full=1]
## One sheet for each side: a row for each of them, a column for each bed. With pose=1 it writes down how the bones of a sleeper stand (tools/sculpt/armoury.py cuts the covers over them).

const WHO := {
	"man": {"wear": ["head_m1", "head_m1_hair", "tunicA", "tunicA_trim", "trousers", "boots", "arms"], "tall": 1.0, "dye": "4f6f86"},
	"woman": {"wear": ["head_f1", "head_f1_hair", "dress", "dress_trim", "dress_shift", "boots", "armsF"], "tall": 0.93, "dye": "8c4a2c"},
	"old": {"wear": ["head_m1", "head_m1_hair", "robe", "robe_trim", "boots", "arms"], "tall": 0.98, "dye": "6f7f86"},
	"elder": {"wear": ["head_f3", "head_f3_hair", "dress", "dress_trim", "dress_shift", "boots", "armsF", "apronF", "apronF_trim"], "tall": 0.91, "dye": "56708a"},
	"north": {"wear": ["head_m3", "head_m3_hair", "reindeerCoat", "boundLegs", "furBoots", "arms"], "tall": 1.0, "dye": ""},
	"girl": {"file": "child", "wear": ["head_girl_1", "head_girl_1_hair", "dress", "armsF", "dress_shift"], "tall": 0.97, "dye": "a5643f"},
	"boy": {"file": "child", "wear": ["head_boy_1", "head_boy_1_hair", "tunicA", "tunicA_trim", "arms", "trousers"], "tall": 0.97, "dye": "6f8a5a"},
	"lass": {"file": "youth", "wear": ["head_girl_2", "head_girl_2_hair", "dress", "armsF", "dress_shift", "boots"], "tall": 0.98, "dye": "56708a"}}
## The shape, how it is turned beside its sleeper, and how high he lies over the floor (as tools/world lays them).
const BED := {"straw": ["strawBed", PI / 2, 0.30], "bench": ["decoBench1", PI / 2, 0.43], "furs": ["decoBench0", PI / 2, 0.43], "hide": ["iHide_2", 0.0, 0.0], "box": ["bedV", 0.0, 0.0], "own": ["bedC", PI / 2, 0.0]}
const Y := 60.0
const EYES := {"in": [0.0, 1.75, 1.15, 0.5, -0.3], "face": [0.35, 0.62, 1.25, 0.42, -0.62], "foot": [0.62, 1.75, 1.45, 0.35, -0.3], "side": [1.45, 2.2, 1.0, 0.45, 0.0]}

func _bed(kind: String, at: Vector3) -> Dictionary:
	var K: Array = BED[kind]
	Things.put(K[0], at.x, at.z, {"y": at.y, "ry": -K[1]})
	if kind == "hide": return {"x": at.x, "z": at.z, "y": at.y - 0.42, "a": 0.0, "hide": true, "k": K[0]}
	if kind == "own": return {"x": at.x, "z": at.z, "y": at.y, "a": 0.0, "h": Keeps.BED_HIGH, "k": K[0]}
	return {"x": at.x, "z": at.z, "y": at.y + 0.1, "a": 0.0, "k": K[0]} if kind == "box" else {"x": at.x, "z": at.z, "y": at.y + 0.1, "a": 0.0, "h": K[2], "k": K[0]}

func _pose(q: Folk.Soul) -> void:
	var o := {}
	for i in q.fig.S.bones.size():
		var t: Transform3D = q.fig.sk.get_bone_global_pose(i) * q.fig.S.whole[i].affine_inverse()
		o[str(q.fig.S.bones[i]).trim_prefix("mixamorig:")] = [t.basis.x.x, t.basis.y.x, t.basis.z.x, t.origin.x, t.basis.x.y, t.basis.y.y, t.basis.z.y, t.origin.y, t.basis.x.z, t.basis.y.z, t.basis.z.z, t.origin.z].map(func(v: float) -> float: return snappedf(v, 0.00001))
	FileAccess.open(out + "/lie.json", FileAccess.WRITE).store_string(JSON.stringify(o))
	say("how he lies is written down: %d bones" % o.size())

func play() -> void:
	DirAccess.make_dir_recursive_absolute(out)
	cell = int(main.args.get("cell", "440"))
	stage(Vector3(150.0, Y, 0.0), 40.0)
	main.hero.fixed = {"x": 150.0, "y": Y, "z": -30.0, "yaw": 0.0, "clip": "idle"}
	Sky3.to(11.0)
	main.hud.visible = false
	var who := str(main.args.who).split(",") if main.args.has("who") else PackedStringArray(WHO.keys())
	var beds := str(main.args.bed).split(",") if main.args.has("bed") else PackedStringArray(BED.keys())
	var at := {}
	for b in beds.size(): at[beds[b]] = _bed(beds[b], Vector3(150.0 + (b - (beds.size() - 1) / 2.0) * 4.0, Y, 0.0))
	var sheets := {}
	var sides: Array = str(main.args.side).split(",") if main.args.has("side") else ["foot", "side"]
	for side: String in sides: sheets[side] = Image.create_empty(cell * beds.size(), cell * who.size(), false, Image.FORMAT_RGB8)
	for r in who.size():
		if who[r] == "me":
			await _me(r, beds, at, sheets)
			continue
		var W: Dictionary = WHO[who[r]]
		var all: Array[Folk.Soul] = []
		for b in beds:
			var q := Folk.Soul.new()
			q.n = who[r]
			q.i = r + beds.find(b)
			q.fig = Fig.person({"file": W.get("file", "people"), "wear": W.wear, "tall": W.tall})
			q.tall = q.fig.size
			if W.dye: q.fig.tint(W.wear.filter(func(n: String) -> bool: return n in ["dress", "robe", "tunicA", "tunicB"])[0], Color(W.dye))
			q.spot = Folk.Spot.new()
			q.spot.bed = at[b]
			main.add_child(q.fig)
			all.append(q)
		Fig.look_from(Transform3D(Basis.IDENTITY, Vector3(150.0, Y + 1.4, 4.0)))
		for i in 110:
			for q in all:
				q.due = S
				Folk._in_bed(q)
			ticks(1)
		if r == 0 and main.args.has("pose"): _pose(all[0])
		for side: String in sides:
			for b in beds.size():
				await _look(side, r, b, who[r], beds[b], at[beds[b]], sheets)
		for q in all: q.fig.queue_free()
	for side: String in sheets: (sheets[side] as Image).save_png("%s/%s%s.png" % [out, side, main.args.get("tag", "")])

## The hero himself, one bed after another, as he lies when he sleeps in it (src/rest.gd).
func _me(r: int, beds: PackedStringArray, at: Dictionary, sheets: Dictionary) -> void:
	for b in beds.size():
		var B: Dictionary = at[beds[b]].duplicate()
		if beds[b] in ["own", "hide"]:
			B.a = -PI / 2.0
			if beds[b] == "hide": B.h = 0.55
		else: Village.beds.append(B)
		main.hero.fixed = Rest.laid(B)
		ticks(80)
		for side: String in sheets: await _look(side, r, b, "me", beds[b], at[beds[b]], sheets)
	main.hero.fixed = {"x": 150.0, "y": Y, "z": -30.0, "yaw": 0.0, "clip": "idle"}
	ticks(2)

func _look(side: String, r: int, b: int, who: String, bed: String, B: Dictionary, sheets: Dictionary) -> void:
	var E: Array = EYES[side]
	eye = [E[0], E[1], E[2], E[3]]
	lens = 54.0
	mark = func() -> Array: return [Vector3(B.x, Y, B.z + E[4]), 0.0]
	_aim()
	ticks(20)      # what the eye stood too near to comes back
	var m := await picture()
	m.convert(Image.FORMAT_RGB8)
	if main.args.has("full"): m.save_png("%s/%s_%s_%s%s.png" % [out, side, who, bed, main.args.get("tag", "")])
	var least := mini(m.get_width(), m.get_height())
	m = m.get_region(Rect2i((m.get_width() - least) / 2, (m.get_height() - least) / 2, least, least))
	m.resize(cell, cell, Image.INTERPOLATE_LANCZOS)
	(sheets[side] as Image).blit_rect(m, Rect2i(0, 0, cell, cell), Vector2i(b * cell, r * cell))

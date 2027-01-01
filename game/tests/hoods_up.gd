extends Sheet
## The hood that is drawn up in the rain (Folk._hood), on every build there is: its cape is to lie on the shoulders like cloth, on women, men, the old and children, standing, walking and under the yoke.
##   GODOT="--fixed-fps 60" T=170 W=1200 H=1200 sh tools/run.sh bot=hoods_up most=160 out=C:/folder [only=stand,walk,yoke,coats] [who=woman,apron,cloak,man,smith,old,manCloak,girl,boy,lass,lad] [cell=480] [tag=_old] [bare=1]
## The last of the coats is the hood of the hero's own that is worn up (the wolf's), to compare. One sheet for each thing they do: a row for each of them, a column for each side.

const FROM := {"front": [0.35, 0.10], "side": [1.57, 0.10], "slant": [2.5, 0.45], "back": [PI, 0.25]}
const WHO := {
	"woman": {"wear": ["head_f1", "head_f1_hair", "dress", "dress_trim", "dress_shift", "boots", "armsF"], "tall": 0.93, "dye": "8c4a2c"},
	"apron": {"wear": ["head_f2", "head_f2_hair", "dress", "dress_trim", "dress_shift", "boots", "armsF", "apronF", "apronF_trim"], "tall": 0.96, "dye": "5f7a52"},
	"cloak": {"wear": ["head_f1", "head_f1_hair", "dress", "dress_trim", "dress_shift", "boots", "armsF", "cloak", "cloak_trim"], "tall": 0.94, "dye": "4f6f86"},
	"man": {"wear": ["head_m1", "head_m1_hair", "tunicA", "tunicA_trim", "trousers", "boots", "arms"], "tall": 1.0, "dye": "a58a5a"},
	"smith": {"wear": ["head_m2", "head_m2_hair", "tunicB", "tunicB_trim", "trousers", "boots", "arms", "apron", "apron_trim"], "tall": 1.02, "dye": "7c5a44"},
	"old": {"wear": ["head_m1", "head_m1_hair", "robe", "robe_trim", "boots", "arms"], "tall": 0.98, "dye": "6f7f86"},
	"manCloak": {"wear": ["head_m2", "head_m2_hair", "tunicA", "tunicA_trim", "trousers", "boots", "arms", "cloak", "cloak_trim"], "tall": 1.0, "dye": "8a7a52"},
	"girl": {"file": "child", "wear": ["head_girl_1", "head_girl_1_hair", "dress", "armsF", "dress_shift"], "tall": 0.97, "dye": "a5643f"},
	"boy": {"file": "child", "wear": ["head_boy_1", "head_boy_1_hair", "tunicA", "tunicA_trim", "arms", "trousers"], "tall": 0.97, "dye": "6f8a5a"},
	"lass": {"file": "youth", "wear": ["head_girl_2", "head_girl_2_hair", "dress", "armsF", "dress_shift", "boots"], "tall": 0.98, "dye": "56708a"},
	"lad": {"file": "youth", "wear": ["head_boy_2", "head_boy_2_hair", "tunicB", "tunicB_trim", "arms", "trousers", "boots"], "tall": 0.98, "dye": "8c5a3c"}}

## Those who wear it over thick coats: the watch, the north's people (its cape swelled by Garb.room). By name in `who`, or all of them with only=coats.
const COATS := {
	"watch": {"wear": ["head_m1", "gambeson", "trousers", "boots", "arms"], "tall": 1.0, "dye": "8a8a80"},
	"padded": {"wear": ["head_m2", "trousers", "boots", "arms"], "coat": "paddedCoat", "tall": 1.0, "dye": "a59a80"},
	"mail": {"wear": ["head_m1", "trousers", "boots", "arms"], "coat": "mailCoat", "tall": 1.02, "dye": "7c3a30"},
	"reindeer": {"wear": ["head_m3", "trousers", "boots", "arms"], "coat": "reindeerCoat", "tall": 1.0, "dye": "ffffff"},
	"troll": {"wear": ["head_m2", "trousers", "boots", "arms"], "coat": "trollCoat", "tall": 1.0, "dye": "ffffff"},
	"jarl": {"wear": ["head_m1", "trousers", "boots", "arms"], "coat": "jarlCoat", "tall": 1.0, "dye": "ffffff"},
	"hero": {"wear": ["head_m1", "tunicA", "tunicA_trim", "trousers", "boots", "arms", "wolfHood"], "tall": 1.0, "dye": "8a7a52", "own": true}}

class One:
	var fig: Fig
	var p := Vector3.ZERO
	var x: float:
		get: return p.x
	var y: float:
		get: return p.y
	var z: float:
		get: return p.z
	var yaw := 0.0
	var role := ""

const Y := 60.0
var q: One

func level(_x: float, _z: float) -> float: return Y

func _show(o: Dictionary, n: int) -> void:
	for i in n:
		Fig.look_from(Transform3D(Basis(Vector3.UP, 0.0), q.p + Vector3(0, 1.4, 3)))
		q.p += Vector3(sin(q.yaw), 0, cos(q.yaw)) * float(o.get("v", 0.0)) * S
		q.p.y = Y
		Man.worker(q, S, main.hero, o.merged({"floor": level, "held": true}))
		ticks(1)

func _sheet(name_: String, o: Dictionary, names: PackedStringArray) -> void:
	var sheet := Image.create_empty(cell * FROM.size(), cell * names.size(), false, Image.FORMAT_RGB8)
	for r in names.size():
		var W: Dictionary = WHO.get(names[r], COATS.get(names[r], {}))
		if W.has("coat"): W = W.merged({"wear": W.wear + Garb.PIECE[W.coat].on}, true)
		q = One.new()
		q.fig = Fig.person({"file": W.get("file", "people"), "wear": W.wear, "tall": W.tall})
		if W.dye != "ffffff": q.fig.tint(W.wear.filter(func(n: String) -> bool: return n in ["dress", "robe", "tunicA", "tunicB", "gambeson", "paddedCoat", "mailCoat"])[0], Color(W.dye))
		q.p = Vector3(150.0, Y, 0.0)
		q.yaw = 1.0
		main.add_child(q.fig)
		if not main.args.has("bare") and not W.has("own"): Folk.hooded(q.fig, true, ["walnut", "moss", "slate", "woad", "soot"][r % 5])
		var tall: float = q.fig.size
		_show(o, 50)
		var c := 0
		for side: String in FROM:
			_show(o, 9)
			eye = [FROM[side][0], 2.2 * maxf(0.7, tall), (1.42 + FROM[side][1]) * tall, 1.36 * tall]
			lens = 28.0
			mark = func() -> Array: return [q.p, q.yaw]
			var m := await picture()
			m.convert(Image.FORMAT_RGB8)
			if main.args.has("full"): m.save_png("%s/%s_%s_%s%s.png" % [out, name_, names[r], side, main.args.get("tag", "")])
			var least := mini(m.get_width(), m.get_height())
			m = m.get_region(Rect2i((m.get_width() - least) / 2, (m.get_height() - least) / 2, least, least))
			m.resize(cell, cell, Image.INTERPOLATE_LANCZOS)
			sheet.blit_rect(m, Rect2i(0, 0, cell, cell), Vector2i(c * cell, r * cell))
			c += 1
		q.fig.queue_free()
	sheet.save_png("%s/%s%s.png" % [out, name_, main.args.get("tag", "")])

func play() -> void:
	DirAccess.make_dir_recursive_absolute(out)
	cell = int(main.args.get("cell", "480"))
	stage(Vector3(150.0, Y, 0.0))
	var h: Hero = main.hero
	h.fixed = {"x": 162.0, "y": Y, "z": 0.0, "yaw": -1.57, "clip": "idle"}
	Sky3.to(11.0)
	main.hud.visible = false
	var names := str(main.args.who).split(",") if main.args.has("who") else PackedStringArray(WHO.keys())
	if on("stand"): await _sheet("stand", {}, names)
	if on("coats"): await _sheet("coats", {}, PackedStringArray(COATS.keys()))
	if on("walk"): await _sheet("walk", {"v": 1.3}, names)
	if on("yoke"): await _sheet("yoke", {"v": 1.2, "load": "yoke"}, names)

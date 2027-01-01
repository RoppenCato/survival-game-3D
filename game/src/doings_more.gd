class_name DoingsMore
extends RefCounted
## The second half of what people do (src/doings_of.gd is the first; a row is explained in src/doings.gd): the yard and the field, plants, the pot and the table, music and games, what one does with one's hands in
## between, children, and what is gone about with. DoingsOf.ALL, CARRY and PLACE have these in them: nobody else needs this name. Measures as there; all mine.

const F0 := DoingsOf.F0
const F1 := DoingsOf.F1
const KNEE := DoingsOf.KNEE
const UPT := DoingsOf.UPT
const FROM_L := DoingsOf.FROM_L
const FROM_R := DoingsOf.FROM_R
const HL := DoingsOf.HANGS_L
const HR := DoingsOf.HANGS_R
const HANG := {"R": HR, "L": HL}
const _BY_EAR := {"y": [0.6, -0.4, -0.7], "x": [0.55, 0.75, -0.3]}      ## the right hand up beside his head, over the shoulder and not through it: on the way to his nape and home again
const SQUAT := {"h": [0, -0.62, -0.18], "hr": [0, 24, 0], "c": [0, 40, 0], "fL": [0.18, 0.13, 22, 10], "fR": [-0.18, 0.02, -24, 16]}      ## down on his heels
const BENCH := {"h": [0, -0.47, -0.02], "hr": [0, -4, 0], "fL": [0.15, 0.62, 16, -14], "fR": [-0.12, 0.70, -10, -16]}              ## on a seat 0.45 high with his legs out before him

const PLACE := {
	"sweep": ["", [0, 0, 0.75], 0.02, 14, "1 m wide before him"],
	"knead": ["a board 0.80 high, its middle", [0, 0, 0.50], 0.86, 20, "brings the dough; up: the board's height over 0.80"],
	"tar": ["a hull or a wall, 0.62 before him", [0, 0, 0.62], 0.95, 16, "brings the pot; up"],
	"dig": ["earth", [0, 0, 0.60], 0.10, 13, ""],
	"scatter": ["hens", [0, 0, 1.4], 1.00, 12, "a bowl on her arm; `hit` when she throws"],
	"vat": ["a vat, its rim 0.80 to 0.95 high", [0, 0, 0.80], 1.10, 16, ""],
	"twine": ["a seat 0.45 high", [0, 0, 0], 0.80, 18, "sits; brings the rope"],
	"pour_drink": ["", [0, 0, 0], 1.10, 16, "a jug and a cup: pours for himself and drinks"],
	"toast": ["another, or a ring of them", [0, 0, 1.2], 1.60, 16, "up with the horn, and drinks"],
	"drink": ["", [0, 0, 0], 1.10, 22, "a horn in his hand, now and then a mouthful"],
	"pick": ["flowers, herbs, berries on the ground", [0, 0, 0.60], 0.18, 24, "on one knee, brings the basket"],
	"pick_bend": ["a bush, a plant half a metre high", [0, 0, 0.70], 0.55, 16, "stands, the basket on the arm; up"],
	"warm": ["a fire", [0, 0, 0.90], 1.00, 18, "stands"],
	"warm_sit": ["a fire, and a seat 0.45 high", [0, 0, 0.90], 0.80, 24, "sits"],
	"stir_low": ["a pot, its rim 0.45 high", [0, 0, 0.72], 0.45, 18, "on one knee; up"],
	"scrub": ["a tub, its rim 0.56 high (life_tub), its middle", [0, 0, 0.62], 0.56, 22, "washes in it, standing; brings the cloth; up"],
	"wool": ["a seat 0.45 high", [0, 0, 0], 0.86, 24, "sits; brings two combs and a basket of wool"],
	"dice": ["flat ground, and the other 0.96 before him", [0, 0, 0.48], 0.05, 22, "with; on their heels; brings the hide and the dice"], "dice_other": ["the same", [0, 0, 0.48], 0.05, 22, "with"],
	"doze": ["a seat 0.45 high", [0, 0, 0], 0.90, 40, "sits, arms crossed, asleep"],
	"eat_bowl": ["a seat 0.45 high", [0, 0, 0], 0.90, 20, "sits, bowl and spoon"], "eat_stand": ["", [0, 0, 0], 1.06, 20, "the same on his feet"],
	"milk": ["a cow across before her, its udder 0.55 high", [0, 0, 0.65], 0.60, 14, "sits on a stool 0.45 high; brings the pail"],
	"gut": ["a board 0.80 high, its middle", [0, 0, 0.50], 0.86, 16, "brings the fish; up"],
	"lyre": ["a seat 0.45 high", [0, 0, 0], 0.90, 20, "sits; brings the lyre"],
	"flute": ["a seat 0.45 high", [0, 0, 0], 1.10, 16, "sits"],
	"tell": ["those who listen, before him", [0, 0, 1.6], 1.10, 30, "sits; `listen` for the others"],
	"listen": ["he who tells", [0, 0, 1.6], 0.90, 30, "sits; `with` him who tells: they laugh when he is done"],
	"tafl": ["the other across a table 0.77 high; both on seats 0.45 high", [0, 0, 0.55], 0.80, 40, "1.10 m from seat to seat; brings board and men; the other does `tafl_other`; with"],
	"tafl_other": ["the same", [0, 0, 0.55], 0.80, 40, "with"],
	"lean": ["", [0, 0, 0.40], 1.20, 24, "on a long staff, looks out over what he herds"],
	"lean_rail": ["a fence's rail or a low wall, 1.05 high", [0, 0, 0.42], 1.08, 24, "up"],
	"lean_wall": ["a wall behind him, 0.20 from his heels", [0, 0, -0.30], 1.15, 24, "his back to it, arms crossed"],
	"bench": ["a seat 0.45 high", [0, 0, 0], 0.60, 24, "his legs out before him, hands behind his head now and then"],
	"dance": ["a ring of them, 0.84 from one to the next, all facing in", [0, 0, 1.6], 1.02, 3.6, "with: each has the one on his right, so that all go by one clock"],
	"glima": ["the other, 0.86 before him", [0, 0, 0.86], 1.00, 16, "with"],
	"ball": ["the other, 2.5 to 6 before him", [0, 0, 4.0], 1.20, 3.6, "with; the one who does not have it does the same"],
	"skim": ["water, 2 m off or more", [0, 0, 3.0], 0.90, 9, "`hit` when the stone leaves his hand"],
	"stretch": ["", [0, 0, 0], 1.95, 5, "once"], "yawn": ["", [0, 0, 0], 1.60, 4, "once"], "scratch": ["", [0, 0, 0], 1.55, 4, "once"], "brow": ["", [0, 0, 0], 1.65, 3, "once"], "sky": ["", [0, 0, 0], 1.0, 5, "once: looks up at the weather"],
	"waits": ["", [0, 0, 0], 1.0, 12, "shifts his weight, looks about, stretches: for one who is on his way"], "shelters": ["", [0, 0, 0], 1.0, 14, "out of the rain: looks up at it, wipes his brow; no arm goes over his head"], "lookout": ["", [0, 0, 0], 1.72, 8, "a hand over his eyes; goes on"], "point": ["", [0, 0, 5], 1.45, 4, "once: shows the way straight before him"], "wave": ["", [0, 0, 5], 1.85, 3, "once"], "clap": ["", [0, 0, 2], 1.25, 5, "goes on"],
	"laugh": ["", [0, 0, 1], 1.10, 5, "once"], "shrug": ["", [0, 0, 1], 1.10, 3, "once"], "nod": ["", [0, 0, 1.2], 1.0, 3, "once: a bow of the head to one he meets"], "whisper": ["another beside him, 0.50 to his left", [0.50, 0, 0.10], 1.55, 7, "once"], "shoulder": ["another, 0.62 before him", [0, 0, 0.62], 1.42, 6, "once: a hand on the other's shoulder"],
	"hug": ["another, 0.42 before him, who does it too", [0, 0, 0.42], 1.30, 5, "once; with"],
	"pour_yoke": ["a trough or a tub, its rim 0.4 to 0.6 high", [0, 0, 0.85], 0.75, 21, "once, from the load yoke to yoke_empty: lets it down, empties one pail and the other, takes it up; `hit` as each is poured"],
	"take_up_yoke": ["", [0, 0, 0.45], 0.10, 4.5, "once, to yoke_empty: his pails stand by him, the yoke before him"], "set_down_yoke": ["", [0, 0, 0.45], 0.10, 4.6, "once, from yoke_empty"],
	"bake": ["a fire on the ground, 0.98 from its middle", [0, 0, 0.98], 0.45, 16, "on one knee, a flat loaf in a pan on a long haft; up"],
	"hang_lantern": ["a wall 0.50 before him", [0, 0, 0.44], 1.80, 4.2, "once, from the load lantern: up on its nail"], "take_lantern": ["the same", [0, 0, 0.44], 1.80, 3.4, "once"],
	"draw": ["a well, its middle 1.10 before him, its rim 0.80 high", [0, 0, 1.10], 1.20, 38, "once, from yoke_empty to yoke: his own pails and rope; `hit` as each comes up"],
	"grind": ["the quern, its middle 0.70 before him and its handle on his side of it (he kneels where the quern's own x points)", [0, 0, 0.70], 0.50, 16, "on both knees; feeds it now and then"],
	"twine_stand": ["", [0, 0, 0], 1.05, 18, "twists a cord on his feet"], "hone": ["", [0, 0, 0], 1.10, 18, "a knife on a hone, tries its edge"],
	"swing_legs": ["a seat 0.45 high, for a child", [0, 0, 0], 0.60, 12, "its legs hang"], "hop": ["", [0, 0, 0], 1.0, 4, "a child on one leg, then the other"],
	"tug": ["a grown one's hand, 0.40 before it", [0, 0, 0.40], 1.25, 8, "a child: draws at it"], "peek": ["a grown one's back, 0.35 before it", [0, 0, 0.35], 1.10, 12, "a child: hides there and looks out on the one side and the other"], "stick": ["", [0, 0, 1.5], 1.10, 8, "a child: a stick for a sword"],
	"tag": ["", [0, 0, 2], 1.20, 0, "as they run: he who chases"], "flee": ["", [0, 0, 0], 1.10, 0, "as they run: he who is chased"],
	"play_ground": ["", [0, 0, 0.50], 0.06, 20, "a child on its heels; brings its sticks and cones"], "poke_fire": ["a fire on the ground", [0, 0, 1.05], 0.60, 14, "on its heels, a stick in the embers"],
}

static func _t(s: String, x: float, y: float, z: float, o: Variant = null, e: Variant = null) -> Dictionary: return Ways._to(s, x, y, z, o, e)

## Both hands alike, x from the middle.
static func _two(x: float, y: float, z: float, o: Variant = null, e: Variant = null) -> Dictionary:
	var l: Variant = null
	var el: Variant = null
	if o != null: l = {"y": [-o.y[0], o.y[1], o.y[2]], "x": [-o.x[0], o.x[1], o.x[2]]}
	if e != null: el = [-e[0], e[1], e[2]]
	return {"R": _t("R", -x, y, z, o, e), "L": _t("L", x, y, z, l, el)}

const UPR := {"y": [-0.85, 0.5, 0.1], "x": [0.25, 0.1, 1]}                 ## the right palm up
const FACE := {"y": [0, 1, 0.1], "x": [1, 0, 0.1]}                          ## its palm to his own face
const ON_HIP := {"p": [-0.20, 1.00, 0.05], "y": [0.12, 0.88, 0.45], "x": [0.42, -0.45, 0.79], "e": [-1, -0.05, -0.55]}
const CROSS := {"R": {"p": [0.10, 1.205, 0.235], "y": [0.1, 0.95, 0.2], "x": [0.95, 0.0, -0.3], "e": [-0.9, -0.5, 0.2]}, "L": {"p": [-0.10, 1.150, 0.275], "y": [-0.1, 0.95, 0.2], "x": [-0.95, 0.0, -0.3], "e": [0.9, -0.5, 0.2]}}
## His arms crossed, so far forward or back as he leans.
static func _crossed(z: float) -> Dictionary:
	var o := CROSS.duplicate(true)
	for s: String in ["R", "L"]: o[s].p[2] += z
	return o
const LAP := {"R": {"p": [-0.12, 0.66, 0.34], "y": [0.9, 0.2, 0.1], "x": [0.1, -0.2, 1], "e": [-0.7, -0.5, -0.4]}, "L": {"p": [0.12, 0.66, 0.34], "y": [-0.9, 0.2, 0.1], "x": [-0.1, -0.2, 1], "e": [0.7, -0.5, -0.4]}}      ## his hands on his thighs as he sits

static func _sweep(x: float, y: float, z: float, vx: float, more := {}) -> Dictionary:
	return {"T": {"tip": [x, y, z], "via": [vx, 1.16, 0.30], "a": 0.92, "b": 1.27, "x": [0, 0, 1], "eR": [-0.9, -0.3, -0.4], "eL": [0.9, -0.3, -0.3]}}.merged(more, true)

static func _spade(y: float, z: float, vy: float, vz: float, more := {}) -> Dictionary:
	return {"T": {"tip": [0.0, y, z], "via": [-0.04, vy, vz], "a": 0.74, "b": 1.09, "x": [1, 0, 0], "eR": [-0.8, -0.4, -0.5], "eL": [0.8, -0.3, -0.5]}}.merged(more, true)

## The pole in the vat goes round, slowly.
## A child leans out past the one it hides behind: a step to the side (`s` 1: its left), the head out, and in again.
static func _peeks(s: float) -> Array:
	var f := "fL" if s > 0 else "fR"
	var near := "R" if s > 0 else "L"      # the hand that stays at his back, and the one that comes to his side
	var far := "L" if s > 0 else "R"
	return [[0, {"h": [0, -0.08, 0], "c": [0, 6, 0]}], [0.12, {f: [0.36 * s, 0.06, 18 * s, 20, 0.10], near: {"p": [-0.02 * s, 1.14, 0.30]}, far: {"p": [0.30 * s, 1.12, 0.26]}}], [0.26, {"h": [0.36 * s, -0.16, -0.02], "hr": [0, 0, -8 * s], "c": [6 * s, 6, -30 * s], "hd": [4 * s, 0], f: [0.60 * s, 0.08, 18 * s, 0]}],
		[0.66, {"h": [0.37 * s, -0.15, -0.02], "c": [8 * s, 5, -32 * s]}], [0.76, {f: [0.38 * s, 0.06, 18 * s, 20, 0.10]}], [0.86, {"h": [0, -0.09, 0], "hr": [0, 0, 0], "c": [0, 6, 0], "hd": [0, 0], f: [0.15, 0.10, 12, 0] if s > 0 else [-0.17, -0.08, -22, 0], near: {"p": [-0.13 * s, 1.14, 0.30]}, far: {"p": [0.13 * s, 1.14, 0.30]}}], [1, {"h": [0, -0.08, 0]}]]

static func _vat(s: float, c: float) -> Dictionary:
	return {"T": {"tip": [0.17 * s, 0.50, 0.80 + 0.14 * c], "via": [-0.05 + 0.05 * s, 1.24, 0.44 + 0.05 * c], "a": 0.70, "b": 0.98, "x": [0, 0, 1], "eR": [-0.8, -0.6, -0.1], "eL": [0.8, -0.5, -0.2]}, "h": [0.02 * s, -0.03, -0.02 + 0.02 * c], "c": [7 * s, 12 + 4 * c, 0]}

static func _pick(x: float, z: float) -> Array:
	return [[0, {"R": _t("R", -0.24, 0.62, 0.36), "L": _t("L", 0.17, 0.53, 0.30)}], [0.20, {"R": _t("R", x, 0.20, z, {"y": [0.5, 0.5, -0.6], "x": [0.2, -0.75, 0.6]}), "c": [-x * 40, 46, 0], "hr": [0, 26, 0], "h": [0, -0.47, -0.02]}], [0.28, {"R": {"p": [x + 0.01, 0.16, z]}}], [0.36, {"R": {"p": [x, 0.24, z - 0.02]}}],
		[0.52, {"R": _t("R", -0.12, 0.56, 0.42, {"y": [0.2, 0.95, 0.1], "x": [0.4, 0.0, 0.9]}), "c": [0, 18, 0], "hr": [0, 8, 0], "h": [0, -0.42, -0.04], "hd": [0, 0]}], [0.62, {"R": {"p": [-0.13, 0.58, 0.41]}}], [0.80, {"R": _t("R", -0.43, 0.42, 0.24, {"y": [0.1, 0.5, 0.85], "x": [0.3, -0.85, 0.4]}), "c": [-22, 24, 5]}], [0.86, {}], [1, {"R": _t("R", -0.24, 0.62, 0.36), "c": [0, 22, 0]}]]

static func _bend(x: float, y: float, z: float) -> Array:
	return [[0, {"R": _t("R", -0.20, 0.98, 0.36)}], [0.24, {"R": _t("R", x, y, z), "c": [-x * 30, 24 + 34 * (0.9 - y), 0], "h": [0, -0.08 - 0.22 * (0.9 - y), -0.10], "hr": [0, 14 + 24 * (0.9 - y), 0]}], [0.31, {"R": {"p": [x + 0.03, y - 0.02, z]}}], [0.37, {"R": {"p": [x, y + 0.04, z - 0.04]}}],
		[0.62, {"R": _t("R", 0.20, 0.96, 0.34, {"y": [0.6, -0.2, 0.7], "x": [0.5, -0.8, 0.1]}), "c": [16, 14, 0], "h": [0, -0.03, -0.04], "hr": [0, 4, 0]}], [0.68, {"R": {"p": [0.20, 0.92, 0.34]}}], [1, {"R": _t("R", -0.20, 0.98, 0.36), "c": [0, 14, 0]}]]

static func _gest(parts: Dictionary, n: String, on := "") -> Dictionary:
	return {"first": true, "base": F0.merged({"c": [0, 0, 0]}), "look": [0, 1.5, 4.0], "parts": {n: parts[n], "stands": [6.0, [[0, HANG], [0.5, {"c": [4, 0, 0], "h": [0.02, 0, 0]}], [1, {"c": [0, 0, 0], "h": [0, 0, 0]}]]]}, "plan": [[n, 1, 1], ["stands", 999, 999]] if on == "" else [[n, 3, 5], ["stands", 1, 1]]}

static func _gestures() -> Dictionary:
	var up := {"y": [0.95, 0.1, 0.1], "x": [0.1, 1, 0.1]}      # fingers up, the palm away from him
	var P := {
		"stretch": [4.6, [[0, HANG], [0.16, _two(0.10, 1.30, 0.34, FROM_L).merged({"c": [0, 6, 0]})], [0.40, _two(0.12, 1.98, 0.10, up, [-1, 0.2, 0]).merged({"c": [0, -14, 0], "h": [0, 0.02, 0.03], "hd": [0, -12], "fL": [0.15, 0.10, 12, 12], "fR": [-0.17, -0.08, -22, 14]})], [0.56, {"c": [6, -16, 6], "hd": [4, -14]}], [0.68, {"c": [-6, -14, -6], "hd": [-4, -10]}],
			[0.80, _two(0.42, 1.52, 0.08, up, [-0.5, -0.9, -0.3]).merged({"c": [0, -4, 0], "fL": [0.15, 0.10, 12, 0], "fR": [-0.17, -0.08, -22, 0], "h": [0, 0, 0]})], [1, HANG.merged({"c": [0, 0, 0], "hd": [0, 0]})]]],
		"yawn": [3.8, [[0, HANG], [0.22, {"R": _t("R", 0.03, 1.55, 0.175, FACE, [-0.7, -0.8, 0.2]), "c": [0, -4, 0], "hd": [0, -6]}], [0.50, {"R": {"p": [0.03, 1.565, 0.135]}, "hd": [3, -20], "c": [0, -8, 0], "h": [0, 0.01, 0]}], [0.66, {"R": {"p": [0.03, 1.560, 0.145]}, "hd": [0, -14]}], [0.80, {"R": _t("R", -0.12, 1.30, 0.28, UPT), "hd": [0, 6], "c": [0, 3, 0]}], [1, HANG.merged({"c": [0, 0, 0], "hd": [0, 0]})]]],
		"scratch": [4.8, [[0, HANG], [0.13, {"R": _t("R", -0.24, 1.60, 0.16, _BY_EAR, [-0.8, -0.3, 0.4])}], [0.22, {"R": _t("R", -0.09, 1.52, -0.075, {"y": [-0.2, -0.9, 0.1], "x": [0.9, -0.2, -0.1]}, [-0.9, 0.5, 0.3]), "hd": [10, 14], "c": [4, 3, 0]}]] + _rub(6, 0.28, 0.72, func(s: float) -> Dictionary: return {"R": {"p": [-0.085, 1.52 + 0.022 * s, -0.075]}}) + [[0.79, {"R": _t("R", -0.23, 1.64, 0.13, _BY_EAR, [-0.8, -0.2, 0.5])}], [0.88, {"R": _t("R", -0.30, 1.14, 0.25, {"y": [0.6, 0.6, 0.5], "x": [0, -0.4, 0.9]}), "hd": [0, 0], "c": [0, 0, 0]}], [1, HANG]]],
		"brow": [3.0, [[0, HANG], [0.26, {"R": {"p": [-0.17, 1.64, 0.19], "y": [0.75, 0.6, 0.1], "x": [0.3, 0.1, -0.9], "e": [-0.8, -0.3, 0.5]}, "c": [3, 5, 0], "hd": [0, 4]}], [0.52, {"R": {"p": [0.03, 1.66, 0.195]}, "hd": [-4, 0]}], [0.70, {"R": _t("R", -0.20, 1.20, 0.34), "c": [0, 0, 0], "hd": [0, 0], "h": [0, -0.015, 0]}], [1, HANG.merged({"h": [0, 0, 0]})]]],
		"sky": [5.0, [[0, {"R": HR, "L": HL}], [0.20, {"R": ON_HIP, "hd": [6, -16], "c": [4, -6, 0], "h": [0.02, 0, 0.01]}], [0.50, {"hd": [-14, -20], "c": [-10, -7, 0]}], [0.72, {"hd": [10, -14], "c": [8, -5, 0]}], [0.88, {"hd": [0, 4], "c": [0, 2, 0], "h": [0, 0, 0]}], [1, HANG.merged({"hd": [0, 0], "c": [0, 0, 0]})]]],
		"lookout": [6.0, [[0, {"R": _t("R", -0.135, 1.745, 0.175, {"y": [0.1, -0.25, -0.95], "x": [0.95, 0.1, 0.0]}, [-1, 0.1, 0.2]), "L": DoingsOf._HIP_L, "c": [-8, 2, 0], "h": [-0.02, 0, 0.01], "hd": [0, 0]}], [0.30, {"c": [-16, 2, 0]}], [0.62, {"c": [12, 3, 0]}], [0.80, {"c": [14, 2, 0]}], [1, {"c": [-8, 2, 0]}]]],
		"point": [3.8, [[0, HANG], [0.22, {"R": _t("R", -0.12, 1.46, 0.62, UPT, [-0.7, -0.7, 0]), "c": [12, 2, 0], "h": [0, 0, 0.02]}], [0.34, {"R": {"p": [-0.12, 1.49, 0.62]}}], [0.46, {"R": {"p": [-0.11, 1.46, 0.63]}, "hd": [4, 3]}], [0.58, {"R": {"p": [-0.02, 1.48, 0.62]}, "hd": [0, 0]}], [0.70, {"R": {"p": [-0.10, 1.46, 0.62]}}], [1, HANG.merged({"c": [0, 0, 0], "h": [0, 0, 0]})]]],
		"wave": [2.8, [[0, HANG], [0.20, {"R": _t("R", -0.36, 1.84, 0.16, up, [-0.8, -0.6, -0.1]), "c": [4, -2, 0], "hd": [0, -3]}], [0.34, {"R": {"p": [-0.24, 1.88, 0.18], "x": [0.35, 0.95, 0.1]}}], [0.46, {"R": {"p": [-0.42, 1.85, 0.16], "x": [-0.35, 0.95, 0.1]}}], [0.58, {"R": {"p": [-0.24, 1.88, 0.18], "x": [0.35, 0.95, 0.1]}}], [0.70, {"R": {"p": [-0.40, 1.82, 0.16], "x": [-0.3, 0.95, 0.1]}}], [1, HANG.merged({"c": [0, 0, 0], "hd": [0, 0]})]]],
		"clap": [2.2, _claps()],
		"laugh": [4.6, [[0, HANG], [0.12, {"c": [0, -8, 0], "hd": [0, -12]}], [0.20, {"R": _t("R", -0.04, 1.10, 0.22, {"y": [0.1, 0.9, 0.2], "x": [0.9, 0, 0.1]}), "c": [0, 2, 0], "hd": [0, 2], "h": [0, -0.01, -0.02]}], [0.27, {"c": [0, 9, 0]}], [0.33, {"c": [2, 4, 0]}], [0.40, {"c": [0, 13, 0], "hd": [4, 8]}], [0.46, {"c": [-2, 7, 0]}], [0.53, {"c": [0, 15, 0], "h": [0, -0.03, -0.05]}], [0.59, {"c": [3, 9, 0]}], [0.70, {"c": [0, -4, 0], "hd": [0, -8], "h": [0, 0, 0]}], [0.80, {"R": _t("R", -0.12, 1.54, 0.21, FACE), "c": [0, 2, 0], "hd": [3, 6]}], [1, HANG.merged({"c": [0, 0, 0], "hd": [0, 0]})]]],
		"shrug": [2.6, [[0, HANG], [0.28, _two(0.34, 1.14, 0.30, UPR, [-0.3, -1, -0.5]).merged({"c": [0, -3, 4], "hd": [6, 2], "h": [0, 0.015, 0]})], [0.52, _two(0.36, 1.18, 0.29, UPR, [-0.3, -1, -0.5]).merged({"hd": [8, -2]})], [1, HANG.merged({"c": [0, 0, 0], "hd": [0, 0], "h": [0, 0, 0]})]]],
		"nod": [2.6, [[0, HANG], [0.34, {"R": _t("R", 0.04, 1.28, 0.205, {"y": [0.1, 0.95, 0.1], "x": [0.95, 0, -0.1]}), "c": [0, 15, 0], "hr": [0, 4, 0], "hd": [0, 30]}], [0.54, {"hd": [0, 32], "c": [0, 16, 0]}], [0.76, {"c": [0, 1, 0], "hr": [0, 0, 0], "hd": [0, -2]}], [1, HANG.merged({"c": [0, 0, 0], "hd": [0, 0]})]]],
		"whisper": [6.0, [[0, HANG], [0.14, {"L": _t("L", 0.10, 1.585, 0.235, {"y": [0.1, 1, 0.1], "x": [0.3, 0.1, 0.9]}, [0.8, -0.7, 0.1]), "c": [26, 8, 10], "h": [0.07, -0.01, 0.02], "hd": [18, 6]}], [0.36, {"c": [28, 9, 12], "hd": [20, 9]}], [0.56, {"c": [26, 8, 10], "hd": [16, 5]}], [0.72, {"c": [28, 9, 12], "hd": [20, 8]}], [0.88, {"L": HL, "c": [6, 1, 0], "hd": [8, 0], "h": [0.02, 0, 0]}], [1, {"c": [0, 0, 0], "hd": [0, 0], "h": [0, 0, 0]}]]],
		"shoulder": [5.0, [[0, HANG], [0.20, {"R": _t("R", -0.17, 1.50, 0.60, {"y": [0.95, 0.1, 0.2], "x": [0.1, -0.35, 0.95]}, [-0.8, -0.5, 0]), "c": [14, 6, 0], "h": [0, 0, 0.07]}], [0.28, {"R": {"p": [-0.17, 1.535, 0.59]}}], [0.34, {"R": {"p": [-0.17, 1.495, 0.61]}, "hd": [0, 6]}], [0.60, {"hd": [3, 0]}], [0.70, {"hd": [0, 7]}], [0.80, {"R": _t("R", -0.10, 1.26, 0.44), "hd": [0, 0]}], [1, HANG.merged({"c": [0, 0, 0], "h": [0, 0, 0]})]]],
		"hug": [5.0, [[0, HANG], [0.20, _two(0.36, 1.34, 0.42, {"y": [0.1, 0.9, 0], "x": [0.6, 0, 0.8]}).merged({"c": [0, 4, 0], "h": [0, 0, 0.05]})], [0.38, {"R": _t("R", 0.03, 1.40, 0.50, {"y": [0, 0.95, -0.1], "x": [0.9, 0.1, -0.3]}, [-1, -0.2, 0.2]), "L": _t("L", -0.03, 1.16, 0.50, {"y": [0, 0.95, -0.1], "x": [-0.9, 0.1, -0.3]}, [1, -0.4, 0.2]), "c": [0, 8, 4], "h": [-0.05, 0, 0.09], "hd": [-12, 10]}],
			[0.48, {"R": {"p": [0.03, 1.37, 0.49]}}], [0.54, {"R": {"p": [0.03, 1.41, 0.50]}}], [0.60, {"R": {"p": [0.03, 1.37, 0.49]}}], [0.70, {"R": {"p": [0.03, 1.40, 0.50]}}], [0.84, _two(0.32, 1.26, 0.42, UPT).merged({"c": [0, 1, 0], "hd": [0, 0], "h": [0, 0, 0.02]})], [1, HANG.merged({"c": [0, 0, 0], "h": [0, 0, 0]})]]]}
	var o := {}
	for n: String in P: o[n] = _gest(P, n, "on" if n in ["lookout", "clap"] else "")
	o.lookout.merge({"look": [0, 1.4, 30.0], "eyes": {"lookout": [[0, [-6, 1.2, 30.0]], [0.45, [9, 1.3, 30.0]]]}}, true)
	o.sky["eyes"] = {"sky": [[0, [2, 5.0, 6.0]], [0.4, [-4, 6.0, 6.0]], [0.66, [3, 5.0, 7.0]], [0.85, [0, 1.4, 4.0]]]}
	o.point["eyes"] = {"point": [[0, [0, 1.5, 9.0]], [0.40, [0.6, 1.55, 1.2]], [0.55, [0, 1.5, 9.0]], [0.75, [0.6, 1.55, 1.2]]]}
	o.whisper["look"] = [0.55, 1.55, 0.35]
	for n: String in ["shoulder", "hug", "nod", "laugh", "shrug"]: o[n]["look"] = [0, 1.55, 1.0]
	o.hug["with"] = "hug"
	o.waits = {"base": o.stretch.base, "look": [0, 1.4, 6.0], "eyes": {"stands": [[0, [-3, 1.4, 6.0]], [0.5, [4, 1.4, 7.0]]]}, "parts": {"stands": o.stretch.parts.stands, "stretch": P.stretch, "brow": P.brow}, "plan": [["stands", 1, 2], ["stretch", 1, 1], ["stands", 1, 2], ["brow", 0, 1]]}
	o.shelters = {"base": o.stretch.base, "look": [0, 1.4, 6.0], "eyes": {"stands": [[0, [-2, 5.0, 6.0]], [0.35, [2, 6.0, 6.0]], [0.6, [3, 1.4, 7.0]]]}, "parts": {"stands": o.stretch.parts.stands, "scratch": P.scratch, "brow": P.brow}, "plan": [["stands", 1, 2], ["brow", 1, 1], ["stands", 2, 3], ["scratch", 0, 1]]}
	return o

static func _rub(n: int, a: float, b: float, f: Callable) -> Array:
	var L := []
	for i in n: L.append([lerpf(a, b, i / float(n - 1)), f.call(1.0 if i % 2 else -1.0)])
	return L

static func _claps() -> Array:
	var L := []
	for i in 4:
		L.append([i * 0.25, _two(0.13, 1.26, 0.34, {"y": [0.1, 0.85, 0.3], "x": [0.3, -0.2, 0.9]}).merged({"hd": [3 if i % 2 else -3, 0]})])
		L.append([i * 0.25 + 0.10, _two(0.030, 1.28, 0.36, {"y": [0.1, 0.85, 0.3], "x": [0.3, -0.2, 0.9]})])
	L.append([1.0, L[0][1]])
	return L

## A step out to the left and the other after, and back again: the one who stands is still, the one who goes is in the air.
static func _dance() -> Array:
	var L := []
	var h := {"R": {"p": [-0.42, 1.02, 0.12], "y": [0, 0.1, 1], "x": [0, -1, 0.1], "e": [-0.4, 0, -0.9]}, "L": {"p": [0.42, 1.02, 0.12], "y": [0, 0.1, 1], "x": [0, -1, 0.1], "e": [0.4, 0, -0.9]}}
	for k: Array in [[0, 0.12, 0, -0.12, 0, 0.0, 0], [0.11, 0.24, 0.07, -0.12, 0, 0.03, 4], [0.22, 0.36, 0, -0.12, 0, 0.12, 0], [0.33, 0.36, 0, 0.0, 0.07, 0.20, -4], [0.44, 0.36, 0, 0.12, 0, 0.24, 0], [0.50, 0.36, 0, 0.12, 0, 0.24, 0], [0.61, 0.36, 0, 0.0, 0.07, 0.21, -4], [0.72, 0.36, 0, -0.12, 0, 0.12, 0], [0.83, 0.24, 0.07, -0.12, 0, 0.03, 4], [0.94, 0.12, 0, -0.12, 0, 0.0, 0], [1.0, 0.12, 0, -0.12, 0, 0.0, 0]]:
		var a := {"fL": [k[1], 0.04, 8, 0, k[2]], "fR": [k[3], 0.0, -8, 0, k[4]], "h": [k[5], -0.02 + 0.03 * sin(k[0] * TAU * 4.5) * 0.4, 0], "c": [0, 0, k[6]], "hd": [k[6], 0]}
		for s: String in ["R", "L"]: a[s] = h[s].merged({"p": [h[s].p[0] + k[5], 1.02 + 0.10 * absf(sin(k[0] * TAU)), 0.14]}, true)
		L.append([k[0], a])
	return L

## Their hands in one another's belts, bowed over each other's right shoulder: round and round, and now and then a heave.
static func _glima(s: float) -> Dictionary:
	var g := _two(0.19, 1.00, 0.60, {"y": [0.1, 0.9, 0.3], "x": [0.5, -0.3, 0.8]}, [-0.9, -0.2, -0.3])
	var f := {"fL": [0.25, 0.06, 20, 0, 0], "fR": [-0.25, -0.20, -20, 6, 0]}
	return {"round": [3.0, [[0, g.merged(f).merged({"h": [0, -0.13, -0.10], "hr": [0, 18, 0], "c": [0, 26, 5], "hd": [-14, 0]})], [0.16, {"fL": [0.31, 0.10, 20, 0, 0.05], "h": [-0.04, -0.12, -0.10], "c": [-5, 26, 3]}], [0.30, {"fL": [0.34, 0.12, 20, 0, 0], "h": [0.03, -0.14, -0.08]}], [0.46, {"fR": [-0.18, -0.16, -20, 6, 0.05], "h": [0.07, -0.12, -0.08], "c": [5, 28, 7]}], [0.60, {"fR": [-0.16, -0.14, -20, 6, 0], "h": [0.05, -0.14, -0.08]}],
			[0.74, {"fL": [0.28, 0.08, 20, 0, 0.05], "h": [-0.02, -0.12, -0.09]}], [0.84, {"fL": [0.25, 0.06, 20, 0, 0]}], [0.92, {"fR": [-0.21, -0.18, -20, 6, 0.05], "h": [0.0, -0.12, -0.10], "c": [0, 26, 5]}], [1, f.merged({"h": [0, -0.13, -0.10]})]]],
		"heave": [2.4, [[0, g.merged(f).merged({"h": [0, -0.13, -0.10], "hr": [0, 18, 0], "c": [0, 26, 5], "hd": [-14, 0]})], [0.22, {"h": [0.04 * s, -0.24, -0.08], "c": [8 * s, 30, 8]}], [0.46, _two(0.19, 1.06 + 0.05 * s, 0.56, {"y": [0.1, 0.9, 0.3], "x": [0.5, -0.3, 0.8]}, [-0.9, -0.2, -0.3]).merged({"h": [-0.06 * s, -0.08 + 0.03 * s, -0.09 - 0.04 * s], "c": [-14 * s, 24 - 8 * s, 6], "hr": [-8 * s, 14, 0]})], [0.60, {"h": [-0.07 * s, -0.09, -0.12], "c": [-16 * s, 24, 8]}], [0.80, {"h": [0.02 * s, -0.15, -0.10], "c": [6 * s, 28, 5], "hr": [0, 18, 0]}], [1, g.merged({"h": [0, -0.13, -0.10], "c": [0, 26, 5]})]]]}

const _THINK := {"R": {"p": [-0.035, 1.045, 0.235], "y": [0.35, 0.85, 0.1], "x": [0.7, 0.1, -0.6], "e": [-0.5, -0.85, 0.35]}, "L": {"p": [0.13, 0.80, 0.33], "y": [-0.9, 0.2, 0.1], "x": [-0.4, -0.1, 0.9], "e": [0.8, -0.4, -0.2]}}

static func _tafl() -> Dictionary:
	var move := [4.4, [[0, _THINK.merged({"c": [0, 15, 0], "hd": [0, 0]})], [0.22, {"R": _t("R", -0.09, 0.88, 0.50), "c": [6, 18, 0]}], [0.30, {"R": {"p": [-0.088, 0.85, 0.51]}}], [0.38, {"R": {"p": [-0.088, 0.90, 0.51]}}], [0.52, {"R": {"p": [0.044, 0.90, 0.55]}}], [0.60, {"R": {"p": [0.044, 0.85, 0.55]}}], [0.70, {"R": {"p": [0.02, 0.92, 0.50]}}], [0.86, LAP.merged({"c": [0, 2, 0]})], [1, {"c": [0, 0, 0]}]]]
	var think := [7.0, [[0, LAP.merged({"c": [0, 2, 0], "hd": [0, 0]})], [0.14, _THINK.merged({"c": [0, 15, 0]})], [0.40, {"hd": [5, 2]}], [0.66, {"hd": [-4, 3], "c": [2, 16, 0]}], [0.82, {"L": {"p": [0.08, 0.90, 0.40], "y": [-0.6, 0.6, 0.3]}, "hd": [3, 0]}], [1, _THINK.merged({"hd": [0, 0], "c": [0, 15, 0]})]]]
	var watch := [7.0, [[0, LAP.merged({"c": [0, 1, 0], "hd": [0, 0]})], [0.25, {"c": [4, -3, 0], "hd": [0, 0]}], [0.50, CROSS_SIT.merged({"c": [-3, -4, 0]})], [0.80, {"c": [2, -2, 0], "hd": [5, 0]}], [1, LAP.merged({"c": [0, 1, 0], "hd": [0, 0]})]]]
	var sees := [4.4, [[0, LAP.merged({"c": [0, 1, 0], "hd": [0, 0]})], [0.40, {"c": [0, 8, 0], "hd": [0, 4]}], [0.62, {"c": [0, 10, 0], "hd": [4, 4]}], [0.80, {"R": _t("R", 0.0, 1.13, 0.20, {"y": [0.35, 0.85, 0.1], "x": [0.7, 0.1, -0.6]}, [-0.6, -0.8, 0.2]), "hd": [-3, 2]}], [1, LAP.merged({"c": [0, 2, 0], "hd": [0, 0]})]]]
	return {"with": "tafl_other", "sits": "sit", "base": {"c": [0, 4, 0]}, "look": [0, 0.80, 0.58], "eyes": {"theirs": [[0, [0, 0.80, 0.58]], [0.5, [0, 1.25, 1.1]], [0.7, [0, 0.80, 0.58]]], "theirs2": [0, 0.80, 0.58]}, "beside": [["life_tafl", 0, 0.770, 0.55]], "also": {"man": ["R", ["life_taflman", 1.0, [0.02, -0.05, 0.03]]]},
		"parts": {"mine": think, "moves": move, "theirs": watch, "moved": sees, "mine2": watch, "moves2": sees, "theirs2": think, "moved2": move}, "shows": {"moves": {"man": [0.30, 0.60]}, "moved2": {"man": [0.30, 0.60]}}, "hits": {"moves": 0.60, "moved2": 0.60}, "plan": [["mine", 1, 2], ["moves", 1, 1], ["theirs", 1, 2], ["moved", 1, 1]]}

## The one comb lies on her knee with its teeth up, the other is drawn through what hangs from it, over and over; then the wool comes off in one long lock and goes to the others.
static func _wools() -> Dictionary:
	var still := {"y": [-0.62, 0.42, 0.66], "x": [0.30, 0.91, -0.29]}
	var l := _t("L", 0.17, 0.72, 0.33, still, [0.8, -0.5, -0.3])
	var up := func(y: float) -> Dictionary: return _t("R", -0.22, y, 0.34, {"y": [0.45, 0.88, 0.15], "x": [0.55, -0.40, 0.73]}, [-0.9, -0.3, -0.2])
	var through := func(d: float) -> Array: return [[0, {"R": up.call(0.96), "L": l, "c": [0, 10, 0]}], [0.26, {"R": {"p": [-0.14, 0.95, 0.42], "y": [0.65, 0.76, 0.0], "x": [0.60, -0.51, 0.62]}}], [0.46, {"R": {"p": [-0.13, 0.80 - d, 0.42]}, "c": [2, 13, 0]}], [0.70, {"R": {"p": [-0.27, 0.74 - d, 0.31], "y": [0.62, 0.74, 0.25], "x": [0.60, -0.66, 0.45]}, "c": [-4, 11, 0]}], [0.86, {"R": {"p": [-0.30, 0.86, 0.30]}}], [1, {"R": {"p": [-0.22, 0.96, 0.34], "y": [0.45, 0.88, 0.15], "x": [0.55, -0.40, 0.73]}, "c": [0, 10, 0]}]]
	return {"sits": "sit", "holds": {"R": "life_woolcomb", "L": "life_woolcomb"}, "base": {"c": [0, 10, 0]}, "look": [0.02, 0.86, 0.44], "eyes": {"looks": [0.8, 1.2, 3.0], "lays": [[0, [0.02, 0.86, 0.44]], [0.55, [-0.30, 0.2, 0.56]], [0.90, [0.02, 0.86, 0.44]]]},
		"beside": [["basket", -0.29, 0, 0.54, 20, 0.95], ["life_fleeces", -0.29, 0.13, 0.54, 20, 0.95], [["life_woolcomb", 1.0, [0, 0, 0], [0, 0, 90]], -0.10, 0.635, 0.26, 40]],
		"cords": [[["L", 0.06, 0.17, 0], ["R", 0, 0, 0.02], 0.016, "#e0d8c4"], [["R", 0, 0, 0.02], ["by_R", 0.01, -0.24, 0.02], 0.018, "#e0d8c4"]], "cords_shown": true,
		"parts": {"combs": [1.5, through.call(0.0)], "deep": [1.7, through.call(0.05)],
			"lays": [6.0, [[0, {"R": up.call(0.96), "L": l, "c": [0, 10, 0]}], [0.12, {"R": _t("R", -0.14, 0.72, 0.30), "c": [-3, 14, 0]}], [0.24, {"R": _t("R", 0.04, 0.95, 0.42, {"y": [0.3, 0.85, 0.3], "x": [0.8, -0.2, 0.5]}), "c": [2, 12, 0]}], [0.32, {"R": {"p": [-0.04, 0.96, 0.40]}}], [0.46, {"R": {"p": [-0.26, 1.02, 0.34]}, "c": [-6, 7, 0]}], [0.62, {"R": _t("R", -0.31, 0.50, 0.56), "c": [-6, 34, 5]}], [0.72, {"R": {"p": [-0.30, 0.42, 0.57]}}], [0.86, {"R": _t("R", -0.16, 0.74, 0.30), "c": [-2, 14, 0]}], [1, {"R": up.call(0.96), "c": [0, 10, 0]}]]],
			"looks": [4.5, [[0, {"R": up.call(0.80), "L": l, "c": [0, 6, 0]}], [0.4, {"c": [5, 0, 0], "hd": [6, -4]}], [0.75, {"c": [3, 1, 0], "hd": [-3, -2]}], [1, {"c": [0, 8, 0], "hd": [0, 0]}]]]},
		"shows": {"combs": {"by2": false}, "deep": {"by2": false}, "looks": {"by2": false}, "lays": {"R": [0, 0.12, 0.87, 2], "by2": [0.12, 0.87], "cord0": [0.25, 0.44], "cord1": [0.44, 0.70]}}, "plan": [["combs", 5, 8], ["deep", 1, 3], ["lays", 1, 1], ["combs", 3, 5], ["looks", -1, 1]]}

## Bent over a tub: the cloth is rubbed against itself, dipped, looked at, wrung.
static func _scrubs() -> Dictionary:
	var at := {"h": [0, -0.20, -0.16], "hr": [0, 36, 0], "c": [0, 56, 0]}
	return {"base": at.merged(F0), "look": [0, 0.50, 0.62], "eyes": {"rest": [0.8, 1.3, 4.0], "sees": [0, 0.86, 0.52]}, "mid": {"cloth": {"thing": "life_wet", "size": [0.62, 1.3, 0.62], "at": [0, -0.06, 0.03]}, "twist": {"thing": "life_twist", "size": [0.85, 1, 1], "how": "along"}}, "parts": {
		"rubs": [2.6, [[0, {"R": _t("R", -0.10, 0.52, 0.55), "L": _t("L", 0.10, 0.52, 0.55)}]] + _rub(7, 0.10, 0.92, func(s: float) -> Dictionary: return {"R": {"p": [-0.08, 0.50 - 0.015 * s, 0.50 + 0.055 * s]}, "L": {"p": [0.08, 0.50 + 0.015 * s, 0.50 - 0.055 * s]}, "c": [3 * s, 56 + s, 0]}) + [[1, {"R": {"p": [-0.10, 0.52, 0.50]}, "L": {"p": [0.10, 0.52, 0.50]}, "c": [0, 56, 0]}]]],
		"dips": [2.4, [[0, {"R": _t("R", -0.10, 0.52, 0.55), "L": _t("L", 0.10, 0.52, 0.55)}], [0.24, {"R": {"p": [-0.10, 0.44, 0.52]}, "L": {"p": [0.10, 0.44, 0.52]}, "c": [0, 60, 0]}], [0.42, {"R": {"p": [-0.11, 0.66, 0.50]}, "L": {"p": [0.11, 0.66, 0.50]}, "c": [0, 46, 0]}], [0.62, {"R": {"p": [-0.10, 0.44, 0.52]}, "L": {"p": [0.10, 0.44, 0.52]}, "c": [0, 60, 0]}], [1, {"R": {"p": [-0.10, 0.52, 0.50]}, "L": {"p": [0.10, 0.52, 0.50]}, "c": [0, 56, 0]}]]],
		"sees": [3.0, [[0, {"R": _t("R", -0.10, 0.52, 0.55), "L": _t("L", 0.10, 0.52, 0.55)}], [0.30, {"R": {"p": [-0.17, 0.93, 0.46]}, "L": {"p": [0.17, 0.93, 0.46]}, "c": [0, 20, 0], "hr": [0, 12, 0], "h": [0, -0.05, -0.05]}], [0.48, {"R": {"p": [-0.12, 0.95, 0.45]}, "L": {"p": [0.19, 0.91, 0.46]}, "hd": [5, 3]}], [0.64, {"hd": [-4, 3]}], [1, at.merged({"R": {"p": [-0.10, 0.52, 0.50]}, "L": {"p": [0.10, 0.52, 0.50]}, "hd": [0, 0]})]]],
		"wrings": [4.6, [[0, {"R": _t("R", -0.21, 0.80, 0.50, FROM_L), "L": _t("L", 0.21, 0.80, 0.50, FROM_R), "c": [0, 28, 0], "hr": [0, 16, 0], "h": [0, -0.08, -0.08]}], [0.24, {"R": {"p": [-0.20, 0.82, 0.51], "x": [0, 0.75, 0.66]}, "L": {"p": [0.20, 0.79, 0.51], "x": [0, -0.75, 0.66]}, "c": [4, 30, 0]}], [0.42, {"R": {"x": [0, 0, 1]}, "L": {"x": [0, 0, 1]}, "c": [0, 27, 0]}], [0.64, {"R": {"p": [-0.19, 0.84, 0.51], "x": [0, 0.8, 0.6]}, "L": {"p": [0.19, 0.79, 0.51], "x": [0, -0.8, 0.6]}, "c": [5, 31, 0]}], [0.84, {"R": {"x": [0, 0, 1]}, "L": {"x": [0, 0, 1]}}], [1, {"R": {"p": [-0.21, 0.80, 0.50]}, "L": {"p": [0.21, 0.80, 0.50]}, "c": [0, 28, 0]}]]],
		"rest": [4.0, [[0, {"R": _t("R", -0.24, 0.66, 0.42), "L": _t("L", 0.24, 0.66, 0.42)}], [0.24, {"R": {"p": [-0.30, 0.90, 0.14]}, "c": [0, 4, 0], "hr": [0, 4, 0], "h": [0, -0.02, 0], "L": _t("L", 0.26, 0.88, 0.22)}], [0.42, {"L": _t("L", 0.10, 1.585, 0.215, {"y": [-0.85, 0.5, 0.1], "x": [-0.4, -0.2, -0.9]}, [0.9, -0.1, 0.3])}], [0.58, {"L": {"p": [-0.02, 1.60, 0.215]}, "hd": [-3, -2]}], [0.74, {"L": _t("L", 0.26, 1.00, 0.30), "hd": [0, 0]}], [1, at.merged({"R": _t("R", -0.24, 0.66, 0.42), "L": _t("L", 0.24, 0.66, 0.42)})]]]},
		"shows": {"rubs": {"cloth": true}, "dips": {"cloth": true}, "sees": {"cloth": true}, "wrings": {"twist": true}, "rest": {}}, "hits": {"dips": 0.24}, "plan": [["rubs", 2, 4], ["dips", 1, 1], ["sees", 0, 1], ["rubs", 1, 3], ["dips", 1, 2], ["wrings", 1, 1], ["rest", -1, 1]]}

## Two on their heels over a hide: the one shakes the dice in both hands and throws, both bend over them, and one of them is glad of it. What is thrown lies there until the other takes it up.
static func _dice() -> Dictionary:
	var knees := {"R": {"p": [-0.17, 0.485, 0.30], "y": [0.75, 0.55, 0.2], "x": [0.2, -0.3, 0.9]}, "L": {"p": [0.17, 0.485, 0.30], "y": [-0.75, 0.55, 0.2], "x": [-0.2, -0.3, 0.9]}}
	var cup := {"y": [0.1, 0.80, 0.45], "x": [0.45, -0.45, 0.75]}
	var throws := [[0, knees.merged({"c": [0, 28, 0]})], [0.09, {"R": _t("R", 0.0, 0.10, 0.45), "c": [6, 46, 0]}], [0.13, {}], [0.24, _two(0.04, 0.60, 0.36, cup).merged({"c": [0, 26, 0]})]] + _rub(6, 0.28, 0.44, func(s: float) -> Dictionary: return _two(0.04, 0.61 + 0.030 * s, 0.36 + 0.012 * s, cup)) + [[0.50, {"R": _t("R", -0.12, 0.44, 0.36), "L": knees.L, "c": [-6, 32, 0]}], [0.56, {"R": {"p": [-0.05, 0.22, 0.48]}, "c": [4, 42, 0]}], [0.68, {"R": {"p": [-0.14, 0.34, 0.40]}, "c": [0, 40, 0], "hd": [0, 3]}], [1, knees.merged({"c": [0, 32, 0], "hd": [0, 0]})]]
	var waits := [[0, knees.merged({"c": [0, 28, 0], "hd": [0, 0]})], [0.30, {"c": [3, 25, 0]}], [0.56, {"c": [0, 33, 0]}], [0.72, {"c": [-3, 40, 0], "hd": [0, 3]}], [1, {"c": [0, 32, 0], "hd": [0, 0]}]]
	var glad := [[0, knees.merged({"c": [0, 32, 0], "hd": [0, 0]})], [0.16, {"c": [0, 14, 0], "hd": [0, -8], "R": _t("R", -0.36, 0.78, 0.28, UPT)}], [0.30, {"R": {"p": [-0.40, 1.00, 0.20]}, "h": [0, -0.58, -0.17]}], [0.40, {"R": {"p": [-0.39, 0.91, 0.23]}}], [0.50, {"R": {"p": [-0.40, 1.01, 0.20]}}], [0.70, {"R": _t("R", -0.24, 0.62, 0.34), "c": [0, 22, 0], "h": [0, -0.62, -0.18]}], [0.84, {"hd": [0, 0]}], [1, knees.merged({"c": [0, 28, 0]})]]
	var sour := [[0, knees.merged({"c": [0, 32, 0], "hd": [0, 0]})], [0.14, {"c": [0, 24, 0], "R": _t("R", -0.20, 0.62, 0.34)}], [0.22, {"R": {"p": [-0.18, 0.50, 0.30]}}], [0.36, {"hd": [9, 4]}], [0.48, {"hd": [-8, 5]}], [0.60, {"hd": [6, 5]}], [0.72, {"hd": [0, 2], "R": knees.R}], [1, {"c": [0, 28, 0], "hd": [0, 0]}]]
	var over := [0, 0.06, 0.48]
	var them := [0, 0.62, 0.90]
	return {"with": "dice_other", "base": SQUAT, "look": over, "eyes": {"theirs": [[0, them], [0.50, over]], "mine2": [[0, them], [0.50, over]], "won": [[0, over], [0.15, them]], "won2": them, "lost": [[0, over], [0.60, them]], "lost2": them}, "beside": [["life_dicing", 0, 0, 0.48], ["life_dice_1", 0, 0, 0.48], ["life_dice_2", 0, 0, 0.48]],
		"parts": {"mine": [5.0, throws], "theirs": [5.0, waits], "won": [2.8, glad], "lost": [2.8, sour], "mine2": [5.0, waits], "theirs2": [5.0, throws], "won2": [2.8, sour], "lost2": [2.8, glad]},
		"shows": {"mine": {"by1": [0.58, 2], "by2": [0, 0.11]}, "theirs": {"by2": [0.58, 2], "by1": [0, 0.11]}, "won": {"by2": false}, "lost": {"by1": false}}, "hits": {"mine": 0.58, "theirs": 0.58}, "plan": [["mine", 1, 1], ["won", 1, 1], ["theirs", 1, 1], ["lost", 1, 1]]}

const CROSS_SIT := {"R": {"p": [0.10, 0.80, 0.235], "y": [0.1, 0.95, 0.2], "x": [0.95, 0.0, -0.3], "e": [-0.9, -0.5, 0.2]}, "L": {"p": [-0.10, 0.745, 0.275], "y": [-0.1, 0.95, 0.2], "x": [-0.95, 0.0, -0.3], "e": [0.9, -0.5, 0.2]}}

static func _tells() -> Dictionary:
	var up := {"y": [0.2, 0.9, 0.2], "x": [0.2, 0.1, 0.95]}
	return {"big": [4.4, [[0, LAP], [0.22, _two(0.10, 0.98, 0.42, up).merged({"c": [0, 10, 0], "hd": [0, -2]})], [0.48, _two(0.46, 1.10, 0.34, up).merged({"c": [0, 0, 0], "hd": [0, -6]})], [0.62, _two(0.44, 1.14, 0.34, up).merged({"hd": [6, -6]})], [0.72, {"hd": [-6, -4]}], [1, LAP.merged({"hd": [0, 0], "c": [0, 4, 0]})]]],
		"sneaks": [5.0, [[0, LAP], [0.20, {"R": _t("R", -0.02, 1.07, 0.235, {"y": [0.1, 0.95, 0], "x": [0.5, 0.8, 0]}, [-0.7, -0.8, 0.2]), "c": [0, 14, 0], "hd": [0, -4]}], [0.42, {"c": [16, 15, 0]}], [0.58, {"R": _t("R", -0.26, 0.88, 0.50), "L": _t("L", 0.16, 0.86, 0.46), "c": [-8, 18, 0]}], [0.68, {"R": {"p": [-0.24, 0.84, 0.58]}, "L": {"p": [0.18, 0.90, 0.40]}}], [0.78, {"R": {"p": [-0.26, 0.90, 0.46]}, "L": {"p": [0.18, 0.84, 0.56]}}], [1, LAP.merged({"c": [0, 4, 0], "hd": [0, 0]})]]],
		"strikes": [3.4, [[0, LAP], [0.24, {"R": _t("R", -0.34, 1.52, 0.10, UPT, [-0.9, -0.2, -0.3]), "c": [-10, -6, 0], "hd": [0, -4]}], [0.36, {}], [0.45, {"R": _t("R", 0.02, 0.86, 0.46, {"y": [0.2, 0.6, 0.7], "x": [0.6, -0.6, 0.4]}), "L": _t("L", 0.05, 0.80, 0.42, UPR_L), "c": [12, 16, 0]}], [0.60, {}], [0.80, _two(0.32, 0.96, 0.38, UPR).merged({"c": [0, 0, 0], "hd": [5, -4]})], [1, LAP.merged({"hd": [0, 0], "c": [0, 4, 0]})]]],
		"talks": [4.6, [[0, LAP], [0.24, {"R": _t("R", -0.24, 0.96, 0.44, UPR), "c": [-4, 6, 0]}], [0.42, {"R": {"p": [-0.14, 1.00, 0.46]}, "hd": [4, 2]}], [0.60, {"L": _t("L", 0.24, 0.98, 0.42, UPR_L), "hd": [-4, 0], "c": [5, 6, 0]}], [0.78, {"R": {"p": [-0.20, 0.92, 0.42]}}], [1, LAP.merged({"hd": [0, 0], "c": [0, 4, 0]})]]]}

const ROPE_R := {"y": [0.55, 0.80, 0.15], "x": [0.45, -0.40, 0.80]}      ## fists about a rope that goes from the one to the other, the thumbs up
const ROPE_L := {"y": [-0.55, 0.80, 0.15], "x": [-0.45, -0.40, 0.80]}
const UPR_L := {"y": [0.85, 0.5, 0.1], "x": [-0.25, 0.1, 1]}

static func _listens() -> Dictionary:
	var lean := {"R": {"p": [-0.05, 1.03, 0.36], "y": [0.35, 0.85, 0.1], "x": [0.7, 0.1, -0.6], "e": [-0.5, -0.85, 0.25]}, "L": {"p": [0.12, 0.66, 0.38], "y": [-0.9, 0.2, 0.1], "x": [-0.5, -0.1, 0.9], "e": [0.7, -0.5, -0.4]}}
	return {"rapt": [7.0, [[0, lean.merged({"c": [0, 24, 0], "hd": [0, -8]})], [0.4, {"hd": [6, -8]}], [0.7, {"hd": [-5, -8], "c": [3, 24, 0]}], [1, {"hd": [0, -8], "c": [0, 24, 0]}]]],
		"back": [6.0, [[0, CROSS_SIT.merged({"c": [0, -3, 0], "hd": [0, 0]})], [0.3, {"hd": [0, 6]}], [0.38, {"hd": [0, -2]}], [0.46, {"hd": [0, 6]}], [0.55, {"hd": [0, 0]}], [1, {}]]],
		"laughs": [4.6, [[0, LAP.merged({"c": [0, 4, 0], "hd": [0, 0]})], [0.14, {"c": [0, -9, 0], "hd": [0, -12]}], [0.24, {"c": [0, 3, 0]}], [0.32, {"c": [0, 10, 0], "hd": [3, 2]}], [0.39, {"c": [0, 5, 0]}], [0.47, {"c": [0, 13, 0], "R": {"p": [-0.10, 0.72, 0.36]}}], [0.53, {"R": {"p": [-0.12, 0.66, 0.34]}}], [0.60, {"c": [0, 6, 0], "hd": [-5, -4]}], [0.80, {"c": [6, 0, 0], "hd": [12, 0]}], [1, {"c": [0, 4, 0], "hd": [0, 0]}]]]}

## Bowl in the left hand, spoon in the right; sitting it all lies lower.
static func _eats(d: float, sits: String) -> Dictionary:
	var dip := {"y": [0.86, -0.50, 0.10], "x": [0.05, 0.10, 1.0]}
	var at := {"y": [0.95, 0.10, -0.24], "x": [0.22, 0.0, 0.97]}
	var m := d * 2.65      # his mouth sinks more than his lap, which comes up to meet the bowl
	var o := {"holds": {"R": ["spoon", 1.0, [0, 0, 0]], "L": [["bowl", 1.15, [-0.02, -0.09, 0.07]], ["life_dough", [0.62, 0.30, 0.66], [-0.02, -0.052, 0.07]]]}, "look": [0, 1.05 + d, 0.32], "eyes": {"looks": [0.6, 1.55 + m, 3.0]}, "base": {"c": [0, 10, 0], "L": _t("L", 0.13, 1.06 + d, 0.33, {"y": [0.35, 0.90, 0.1], "x": [-0.6, 0.1, 0.8]})}, "parts": {
		"spoon": [3.1, [[0, {"R": _t("R", -0.09, 1.19 + d, 0.35, dip)}], [0.14, {"R": {"p": [-0.05, 1.16 + d, 0.34]}}], [0.26, {"R": {"p": [-0.08, 1.22 + d, 0.33], "y": [0.97, -0.05, 0.10]}}], [0.48, {"R": _t("R", -0.155, 1.485 + m, 0.250, at), "hd": [0, 3]}], [0.58, {"R": {"p": [-0.145, 1.490 + m, 0.235]}, "hd": [0, 7]}], [0.68, {"R": {"p": [-0.18, 1.44 + m, 0.29]}, "hd": [0, 2]}], [1, {"R": _t("R", -0.09, 1.19 + d, 0.35, dip), "hd": [0, 0]}]]],
		"looks": [4.4, [[0, {"R": _t("R", -0.11, 1.19 + d, 0.34, dip), "c": [0, 4, 0]}], [0.5, {"c": [6, 3, 0], "hd": [3, 3]}], [0.62, {"hd": [3, -1]}], [0.74, {"hd": [3, 3]}], [1, {"c": [0, 6, 0], "hd": [0, 0]}]]]},
		"plan": [["spoon", 3, 6], ["looks", 1, 1]]}
	if sits: o["sits"] = sits
	else: o.base = F0.merged(o.base)
	return o

# ------------------------------------------------ the yoke let down, and taken up

## Keys the other way about: his left is his right.
static func _mir(keys: Array) -> Array:
	var L := []
	for k: Array in keys:
		var a: Dictionary = k[1].duplicate(true)
		var o := {}
		for n: String in a:
			var w: Variant = a[n]
			if n in ["R", "L", "fR", "fL"]:
				if w is Dictionary: for v: String in ["p", "y", "x", "e"]: if w.has(v): w[v] = [-w[v][0], w[v][1], w[v][2]]
				if w is Array: w = [-w[0], w[1], -w[2], w[3]]
				o[{"R": "L", "L": "R", "fR": "fL", "fL": "fR"}[n]] = w
			elif n == "h": o[n] = [-w[0], w[1], w[2]]
			elif n in ["hr", "c"]: o[n] = [-w[0], w[1], -w[2]]
			elif n == "hd": o[n] = [-w[0], w[1]]
			else: o[n] = w
		L.append([k[0], o])
	return L

const _ENDS := {"R": {"p": [-0.44, 0.99, 0.02], "y": [0, 0.3, 0.95], "x": [0.2, -0.95, 0.2], "e": [-0.8, -0.6, -0.3]}, "L": {"p": [0.44, 0.99, 0.02], "y": [0, 0.3, 0.95], "x": [-0.2, -0.95, 0.2], "e": [0.8, -0.6, -0.3]}}
const _LOW := {"h": [0, -0.50, -0.06], "hr": [0, 8, 0], "c": [0, 8, 0], "hd": [0, 0]}      ## so low that the pails stand
const _UP := {"h": [0, 0, 0], "hr": [0, 0, 0], "c": [0, 0, 0], "hd": [0, 0]}
const _BY := [-0.515, 0, -0.03]        ## where the right pail stands
const _BAIL := {"y": [0, 0.1, 1], "x": [0, -1, 0.1]}      ## his fist about a pail's handle
const _FULL := [["bucket"], ["life_water", 0.95, [0, 0.22, 0]]]

## Up on one leg (1: the left) and down on it, the other drawn up.
static func _hop(s: float) -> Array:
	var pose: Callable = func(y: float, off: float, arms: float) -> Dictionary: return _two(0.36, 1.06 + arms, 0.10, UPR, [-0.6, -0.8, -0.3]).merged({"h": [0.05 * s, y, 0], "c": [-3 * s, 6, 4 * s], "fL" if s > 0 else "fR": [0.05 * s, 0.05, 6 * s, 8 + off * 160, off], "fR" if s > 0 else "fL": [-0.09 * s, -0.24, -8 * s, 55, 0.30 + off]})
	return [[0, pose.call(-0.10, 0.0, -0.04)], [0.22, pose.call(-0.03, 0.02, 0.04)], [0.50, pose.call(0.06, 0.11, 0.16)], [0.78, pose.call(-0.04, 0.01, 0.06)], [1, pose.call(-0.10, 0.0, -0.04)]]

static func _ring_of(n: int, f: Callable) -> Array:
	var L := []
	for i in n + 1: L.append([i / float(n), f.call(sin(i * TAU / n), cos(i * TAU / n))])
	return L

static func _yoke(keys: Dictionary) -> Array:
	var at: Callable = func(y: float, z: float) -> Dictionary: return _two(0.33, y, z, {"y": [0.25, 0.2, 0.95], "x": [0, -0.95, 0.3]}, [-0.8, -0.5, 0.2])
	return [[0, _ENDS.merged(_LOW)], [keys.a, at.call(1.02, 0.0).merged({"hd": [0, 12]})], [keys.b, at.call(1.37, 0.08).merged({"hd": [0, 18]})], [keys.c, at.call(1.16, 0.42).merged({"h": [0, -0.42, -0.12], "hd": [0, 0], "c": [0, 14, 0], "hr": [0, 10, 0]})], [keys.d, at.call(0.075, 0.45).merged({"h": [0, -0.54, -0.26], "hr": [0, 34, 0], "c": [0, 58, 0]})], [keys.e, {}], [1, HANG.merged(_UP)]]

## The other way: from where it lies up on his shoulders.
static func _back_way(keys: Array) -> Array:
	var whole := []
	var now := {}
	for k: Array in keys:      # each key says all of it: read backwards it would say too little
		now = now.duplicate(true)
		for n: String in k[1]: now[n] = (now[n] as Dictionary).merged(k[1][n], true) if now.get(n) is Dictionary else k[1][n]
		whole.append([1.0 - float(k[0]), now])
	whole.reverse()
	return whole

static func _pail_take(keys_in := {}) -> Array:
	return [[0, HANG.merged(_UP)], [0.40, {"R": _t("R", -0.505, 0.43, -0.02, _BAIL, [-0.8, 0.1, -0.6]), "L": _t("L", 0.34, 0.86, 0.10, UPT, [0.7, 0.1, -0.7]), "h": [-0.07, -0.36, -0.13], "hr": [0, 18, -4], "c": [-10, 34, -10]}], [0.48, {}],
		[1, {"R": _t("R", 0.0, 1.10, 0.42, _BAIL, [-0.8, -0.4, -0.4]), "L": _t("L", 0.04, 0.66, 0.40, UPT, [0.7, -0.6, -0.4]), "h": [0, 0, 0], "hr": [0, 0, 0], "c": [0, 8, 0]}]]

static func _yoked(well: bool) -> Dictionary:
	var pail := {"thing": "bucket", "at": [0, -0.15, 0], "in": {}, "ease": {}}
	var h := {"how": "hang", "at": [0, -0.43, 0]}
	var hl := {"how": "hangL", "at": [0, -0.43, 0]}
	var by_l := [0.515, 0, -0.03]
	var took := "yoke_empty" if well else "yoke"
	var goes := "yoke" if well else "yoke_empty"
	var o := {"first": true, "base": F1, "look": [0, 0.5, 0.80], "eyes": {"down": [0.5, 1.2, 4.0], "off": [0, 0.2, 0.7], "takeR": [-0.4, 0.3, 0.3], "takeL": [0.4, 0.3, 0.3], "on": [0, 0.2, 0.7], "up": [0.5, 1.2, 4.0], "stand": [0.6, 1.3, 4.0]},
		"bears": [took, "yoke_bare", goes], "beside": [["bucket" if well else _FULL, _BY[0], 0, _BY[2]], ["bucket" if well else _FULL, by_l[0], 0, by_l[2]], ["life_yoke", 0, 0.032, 0.45], [_FULL if well else "bucket", _BY[0], 0, _BY[2]], [_FULL if well else "bucket", by_l[0], 0, by_l[2]]],
		"mid": {"bucket": pail, "water": {"on": "bucket", "thing": "life_water", "size": 0.95, "at": [0, 0.22, 0]}, "yoke": {"thing": "life_yoke", "how": "along", "at": [0, -0.01, 0], "ease": {"off": [0.70, 0.80, [0, 0.032, 0.45]], "on": [0.30, 0.20, [0, 0.032, 0.45]]}}}, "shows": {}, "hits": {}}
	pail["in"] = {"takeR": h, "takeL": hl, "backR": h, "backL": hl, "lowR": h, "lowL": hl, "haulR": h, "haulL": hl, "riseR": h, "riseL": hl}
	pail["ease"] = {"takeR": [0.58, 0.46, _BY], "takeL": [0.58, 0.46, by_l], "backR": [0.40, 0.56, _BY], "backL": [0.40, 0.56, by_l], "riseR": [0.70, 0.82, _BY], "riseL": [0.70, 0.82, by_l]}
	var off := _yoke({"a": 0.16, "b": 0.34, "c": 0.50, "d": 0.78, "e": 0.84})
	var P := {
		"down": [2.0, [[0, {"R": CARRY[took].R, "L": CARRY[took].L}.merged(_UP)], [0.55, {"R": {"p": [-0.46, 0.90, 0.04]}, "L": {"p": [0.46, 0.90, 0.04]}}.merged(_LOW)], [1, _ENDS.merged(_LOW)]]],
		"off": [2.6, off], "takeR": [1.4, _pail_take()], "takeL": [1.4, _mir(_pail_take())],
		"on": [2.6, _back_way(off)], "up": [1.9, [[0, _ENDS.merged(_LOW)], [0.30, {"R": {"p": CARRY[goes].R.p.duplicate(), "y": CARRY[goes].R.y, "x": CARRY[goes].R.x}, "L": {"p": CARRY[goes].L.p.duplicate(), "y": CARRY[goes].L.y, "x": CARRY[goes].L.x}}], [1, {"R": CARRY[goes].R, "L": CARRY[goes].L}.merged(_UP)]]],
		"stand": [5.0, [[0, {"R": CARRY[goes].R, "L": CARRY[goes].L}.merged(_UP)], [0.5, {"c": [4, 0, 0]}], [1, {"c": [0, 0, 0]}]]]}
	P.up[1][1][1].R.p[1] -= 0.50      # as low as the yoke is
	P.up[1][1][1].L.p[1] -= 0.50
	var only: Callable = func(w: Dictionary) -> Dictionary:      # what is not said is not there
		var all := {"bears0": false, "bears1": false, "bears2": false, "by0": false, "by1": false, "by2": false, "by3": false, "by4": false}
		return all.merged(w, true)
	o.shows = {"down": only.call({"bears0": [0, 0.62], "bears1": [0.62, 2], "by0": [0.62, 2], "by1": [0.62, 2]}), "off": only.call({"bears1": [0, 0.17], "yoke": [0.17, 0.82], "by2": [0.82, 2], "by0": true, "by1": true}),
		"on": only.call({"by2": [0, 0.18], "yoke": [0.18, 0.83], "bears1": [0.83, 2], "by3": true, "by4": true}), "up": only.call({"bears1": [0, 0.32], "by3": [0, 0.32], "by4": [0, 0.32], "bears2": [0.32, 2]}), "stand": only.call({"bears2": true})}
	var full := not well
	o.shows["takeR"] = only.call({"by0": [0, 0.46], "bucket": [0.46, 2], "water": full, "by1": true, "by2": true})
	o.shows["takeL"] = only.call({"by1": [0, 0.46], "bucket": [0.46, 2], "water": full, "by3": true, "by2": true})
	if well:
		var low := [[0, {"R": _t("R", 0.0, 1.10, 0.42, _BAIL, [-0.8, -0.4, -0.4]), "L": _t("L", 0.04, 0.66, 0.40, UPT, [0.7, -0.6, -0.4]), "c": [0, 8, 0]}], [0.24, {"R": {"p": [-0.02, 1.29, 0.80]}, "L": _t("L", 0.10, 1.02, 0.60), "c": [0, 32, 0], "hr": [0, 14, 0], "h": [0, -0.02, 0.02]}],
			[0.42, {"R": _t("R", -0.03, 1.00, 0.74, ROPE_R), "L": _t("L", 0.03, 1.22, 0.62, ROPE_L)}], [0.60, {"L": {"p": [0.03, 0.98, 0.72]}, "R": {"p": [-0.03, 1.24, 0.58]}, "c": [4, 28, 0]}], [0.80, {"R": {"p": [-0.03, 0.98, 0.72]}, "L": {"p": [0.03, 1.24, 0.58]}, "c": [-4, 28, 0]}], [1, {"L": {"p": [0.03, 1.00, 0.70]}, "R": {"p": [-0.03, 1.20, 0.56]}, "c": [0, 24, 0]}]]
		var haul := [[0, {"R": _t("R", -0.03, 1.36, 0.42, ROPE_R), "L": _t("L", 0.03, 1.02, 0.70, ROPE_L), "h": [0, -0.03, 0.02], "c": [10, 20, 0], "hr": [0, 8, 0]}], [0.42, {"L": {"p": [0.03, 1.34, 0.40]}, "h": [0, -0.08, -0.05], "c": [-8, 4, 0], "hr": [0, 3, 0]}], [0.50, {"R": {"p": [-0.03, 1.02, 0.70]}, "h": [0, -0.03, 0.02], "c": [-10, 20, 0], "hr": [0, 8, 0]}],
			[0.92, {"R": {"p": [-0.03, 1.34, 0.40]}, "h": [0, -0.08, -0.05], "c": [8, 4, 0], "hr": [0, 3, 0]}], [1, {"R": {"p": [-0.03, 1.36, 0.42]}, "L": {"p": [0.03, 1.02, 0.70]}, "h": [0, -0.03, 0.02], "c": [10, 20, 0], "hr": [0, 8, 0]}]]
		var rise := [[0, {"L": _t("L", 0.03, 1.30, 0.46, ROPE_L), "R": _t("R", -0.03, 1.02, 0.72, ROPE_R), "h": [0, -0.03, 0.02], "c": [0, 22, 0], "hr": [0, 8, 0]}], [0.20, {"R": {"p": [-0.02, 1.29, 0.76], "y": _BAIL.y, "x": _BAIL.x}, "c": [0, 28, 0], "hr": [0, 14, 0]}], [0.38, {"R": {"p": [-0.02, 1.32, 0.52]}, "L": _t("L", 0.06, 0.92, 0.50, UPT, [0.7, -0.6, -0.4]), "c": [0, 4, 0], "hr": [0, 0, 0], "h": [0, 0, -0.02]}],
			[0.50, {"R": {"p": [-0.16, 1.06, 0.34]}}], [0.80, {"R": _t("R", -0.505, 0.43, -0.02, _BAIL, [-0.8, 0.1, -0.6]), "L": _t("L", 0.34, 0.86, 0.10, UPT, [0.7, 0.1, -0.7]), "h": [-0.07, -0.36, -0.13], "hr": [0, 18, -4], "c": [-10, 34, -10]}], [0.86, {}], [1, HANG.merged(_UP)]]
		P.merge({"lowR": [2.6, low], "lowL": [2.6, _mir(low)], "haulR": [1.7, haul], "haulL": [1.7, haul], "riseR": [3.4, rise], "riseL": [3.4, _mir(rise)]})
		for k: String in ["R", "L"]:
			var there := {"by2": true, "by1": true} if k == "R" else {"by2": true, "by3": true}
			o.shows["low" + k] = only.call(there.merged({"bucket": [0, 0.75], "cord0": [0.22, 2]}))
			o.shows["haul" + k] = only.call(there.merged({"cord0": true}))
			o.shows["rise" + k] = only.call(there.merged({"bucket": [0, 0.86], "water": true, "cord0": [0, 0.22], "by3" if k == "R" else "by4": [0.86, 2]}, true))
			o.eyes["take" + k] = [-0.4 if k == "R" else 0.4, 0.3, 0.3]
		o["cords"] = [[["low", 0, 0, 0.02], [0, 0.35, 0.96], 0.009, "#b39a6c"], [["R", 0, 0, 0.02], ["L", 0, 0, 0.02], 0.009, "#b39a6c"]]
		for k: String in o.shows: if o.shows[k].has("cord0"): o.shows[k]["cord1"] = [0.40, 2] if k.begins_with("low") else [0, 0.14] if k.begins_with("rise") else true
		o["cords_shown"] = true
		o["more"] = _shaft
		o.hits = {"riseR": 0.2, "riseL": 0.2}
		o["look"] = [0, 0.75, 1.0]
		o["plan"] = [["down", 1, 1], ["off", 1, 1], ["takeR", 1, 1], ["lowR", 1, 1], ["haulR", 3, 4], ["riseR", 1, 1], ["takeL", 1, 1], ["lowL", 1, 1], ["haulL", 3, 4], ["riseL", 1, 1], ["on", 1, 1], ["up", 1, 1], ["stand", 999, 999]]
	else:
		var back := [[0, {"R": _t("R", 0.0, 1.08, 0.38, _BAIL, [-0.8, -0.4, -0.4]), "L": _t("L", 0.165, 0.90, 0.40, UPT), "c": [0, 8, 0]}], [0.54, {"R": _t("R", -0.505, 0.43, -0.02, _BAIL, [-0.8, 0.1, -0.6]), "L": _t("L", 0.34, 0.86, 0.10, UPT, [0.7, 0.1, -0.7]), "h": [-0.07, -0.36, -0.13], "hr": [0, 18, -4], "c": [-10, 34, -10]}], [0.62, {}], [1, HANG.merged(_UP)]]
		P.merge({"pourR": [3.0, DoingsOf.pours()], "pourL": [3.0, DoingsOf.pours()], "backR": [1.4, back], "backL": [1.4, _mir(back)]})
		o.shows["pourR"] = only.call({"by1": true, "by2": true, "bucket": true, "water": [0, 0.24], "cord0": [0.27, 0.80]})
		o.shows["pourL"] = only.call({"by3": true, "by2": true, "bucket": true, "water": [0, 0.24], "cord0": [0.27, 0.80]})
		o.shows["backR"] = only.call({"by1": true, "by2": true, "bucket": [0, 0.58], "by3": [0.58, 2]})
		o.shows["backL"] = only.call({"by3": true, "by2": true, "bucket": [0, 0.58], "by4": [0.58, 2]})
		o["cords"] = [[["bucket", 0, 0.26, 0.13], [0, 0.30, 0.72], 0.022, "#8fa9ad"]]
		o["cords_shown"] = true
		o.hits = {"pourR": 0.27, "pourL": 0.27}
		o["plan"] = [["down", 1, 1], ["off", 1, 1], ["takeR", 1, 1], ["pourR", 1, 1], ["backR", 1, 1], ["takeL", 1, 1], ["pourL", 1, 1], ["backL", 1, 1], ["on", 1, 1], ["up", 1, 1], ["stand", 999, 999]]
	o["parts"] = P
	return o

## Out of the house with it, and home again: the end of the one way and the beginning of the other.
static func _yoke_up() -> Dictionary:
	var o := _yoked(false)
	for k: String in ["cords", "cords_shown", "hits"]: o.erase(k)
	o.plan = [["on", 1, 1], ["up", 1, 1], ["stand", 999, 999]]
	return o

static func _yoke_down() -> Dictionary:
	var o := _yoked(true)
	for k: String in ["cords", "cords_shown", "hits", "more"]: o.erase(k)
	o.look = [0, 0.5, 0.80]
	o.parts["left"] = [5.0, [[0, HANG.merged(_UP)], [0.5, {"c": [4, 0, 0]}], [1, {"c": [0, 0, 0]}]]]
	o.shows["left"] = o.shows.takeR.merged({"by0": true, "bucket": false}, true)
	o.plan = [["down", 1, 1], ["off", 1, 1], ["left", 999, 999]]
	return o

## A lantern to its nail and from it. Its ring is what he holds; the wall is half a metre before him.
static func _nailed(up: bool) -> Dictionary:
	var low := {"R": _t("R", -0.27, 1.12, 0.36, UPT), "L": HL, "c": [0, 0, 0], "hd": [0, 0], "h": [0, 0, 0]}
	var on := {"R": _t("R", -0.03, 1.80, 0.40, UPT, [-0.7, -0.6, -0.1]), "L": _t("L", 0.12, 1.45, 0.42, UPT, [0.7, -0.7, 0]), "c": [0, -3, 0], "hd": [0, -12], "h": [0, 0.01, 0.04]}
	var way := [[0, low], [0.34, {"R": {"p": [-0.12, 1.50, 0.36]}, "L": _t("L", 0.14, 1.20, 0.34, UPT)}], [0.56, on], [0.70, {}], [1, {"R": HR, "L": HL, "c": [0, 0, 0], "hd": [0, -6], "h": [0, 0, 0]}]]
	if not up: way = [[0, {"R": HR, "L": HL, "c": [0, 0, 0], "hd": [0, -6], "h": [0, 0, 0]}], [0.36, on], [0.48, {}], [0.74, {"R": {"p": [-0.12, 1.50, 0.36]}, "L": _t("L", 0.14, 1.20, 0.34, UPT)}], [1, low]]
	return {"first": true, "base": F1, "look": [0, 1.62, 0.44], "eyes": {"rest": [0, 1.55, 0.6]}, "bears": ["lantern"], "beside": [["hornLantern", -0.03, 1.80, 0.44]],
		"parts": {"goes": [2.6 if up else 2.4, way], "rest": [5.0, [[0, {"R": HR if up else low.R, "L": HL, "c": [0, 0, 0], "hd": [0, -6 if up else 0]}], [0.5, {"c": [4, 0, 0]}], [1, {"c": [0, 0, 0]}]]]},
		"shows": {"goes": {"bears0": [0, 0.62] if up else [0.42, 2], "by0": [0.62, 2] if up else [0, 0.42]}, "rest": {"bears0": not up, "by0": up}}, "hits": {"goes": 0.62 if up else 0.42}, "plan": [["goes", 1, 1], ["rest", 999, 999]]}

## The pail in the well goes straight down the middle of it, and comes up there.
static func _shaft(m: Man, A: Doings.At) -> void:
	var b: Node3D = A.extra.get("bucket")
	if b == null or not (A.part.begins_with("low") or A.part.begins_with("rise")): return
	var into := smoothstep(0.10, 0.26, A.u) if A.part.begins_with("low") else 1.0 - smoothstep(0.22, 0.36, A.u)
	var deep := smoothstep(0.30, 0.78, A.u) if A.part.begins_with("low") else 1.0 - smoothstep(0.0, 0.20, A.u)
	b.position = b.position.lerp(Vector3(0, 0.88 - 1.0 * deep, 0.96) , into)

static var CARRY := {
	"yoke": {"on": "yoke", "things": ["life_yoke"], "hangs": [["life_pailFull", [-0.515, -0.01, 0]], ["life_pailFull", [0.515, -0.01, 0]]], "bow": 0.05, "R": _t("R", -0.50, 1.10, 0.03, UPT, [-0.7, -0.5, -0.6]), "L": _t("L", 0.50, 1.10, 0.03, UPT, [0.7, -0.5, -0.6])},
	"yoke_empty": {"on": "yoke", "things": ["life_yoke"], "hangs": [["life_pail", [-0.515, -0.01, 0]], ["life_pail", [0.515, -0.01, 0]]], "bow": 0.02, "R": _t("R", -0.42, 1.40, 0.10, UPT, [-0.7, -0.6, -0.4]), "L": _t("L", 0.42, 1.40, 0.10, UPT, [0.7, -0.6, -0.4])},
	"yoke_bare": {"on": "yoke", "things": ["life_yoke"], "R": _t("R", -0.42, 1.40, 0.10, UPT, [-0.7, -0.6, -0.4]), "L": _t("L", 0.42, 1.40, 0.10, UPT, [0.7, -0.6, -0.4])},
	"basket_arm": {"on": "armL", "things": [], "hangs": [["basket", [0, 0, 0], -0.375, 0.85]], "bow": 0.01, "L": _t("L", 0.23, 1.10, 0.30, {"y": [-0.35, 0.9, 0.1], "x": [-0.6, 0, 0.8]}, [0.9, -0.5, -0.4])},
	"bowl_arm": {"on": "L", "things": [["bowl", 1.35, [-0.02, -0.10, 0.075]], ["life_dough", [0.75, 0.35, 0.80], [-0.02, -0.055, 0.075]]], "bow": 0.0, "L": _t("L", 0.12, 1.04, 0.32, {"y": [0.35, 0.90, 0.1], "x": [-0.6, 0.1, 0.8]})},
	"pack": {"on": "pack", "things": ["life_pack"], "bow": 0.13, "R": _t("R", -0.33, 1.12, 0.36, UPT), "staff": ["life_crook", 1.14]},
	"pack_only": {"on": "pack", "things": ["life_pack"], "bow": 0.11, "R": _t("R", -0.155, 1.26, 0.16, UPT, [-0.6, -0.9, 0]), "L": _t("L", 0.155, 1.26, 0.16, UPT, [0.6, -0.9, 0])},
	"sledge": {"things": ["life_sledge"], "still": true, "bow": 0.24, "R": _t("R", -0.055, 1.26, 0.27, {"y": [-0.2, 0.75, -0.6], "x": [0.6, 0.4, 0.5]}, [-0.7, -0.7, 0]), "L": _t("L", -0.02, 1.16, 0.31, {"y": [-0.2, 0.75, -0.6], "x": [-0.6, 0.4, 0.5]}, [0.8, -0.6, 0])},
	"cart": {"things": ["life_cartBed"], "rolls": [["life_wheel", [0.445, 0.33, -1.42]], ["life_wheel", [-0.445, 0.33, -1.42]]], "still": true, "bow": 0.16, "R": _t("R", -0.40, 0.88, -0.02, {"y": [0, 0, 1], "x": [0, -1, 0]}, [-0.6, 0.2, -0.7]), "L": _t("L", 0.40, 0.88, -0.02, {"y": [0, 0, 1], "x": [0, -1, 0]}, [0.6, 0.2, -0.7])},
	"goose": {"things": [["life_goose", 1.0, [0.245, 0.0, 0.10], [0, 6, 0]]], "at": [0, 1.10, 0], "L": _t("L", 0.20, 1.06, 0.29, {"y": [-0.5, 0.8, 0.2], "x": [-0.8, 0, 0.3]}, [1, -0.3, -0.5])},
	"net": {"on": "shoulder", "things": ["life_netover"], "bow": 0.06, "R": _t("R", -0.15, 1.30, 0.23, {"y": [0.2, 0.9, 0], "x": [0.5, 0, 0.6]}, [-0.6, -0.9, 0])},
	"oar": {"on": "R", "things": [["oar", 0.9, [0, -0.72, 0]]], "bow": 0.02, "lies": 0, "R": DoingsOf._over()},
	"spade": {"on": "R", "things": [["life_spade", 1.0, [0, 0.72, 0], [180, 0, 0]]], "bow": 0.02, "lies": 0, "R": DoingsOf._over()},
	"broom": {"on": "R", "things": [["life_broom", 1.0, [0, 0.90, 0], [180, 0, 0]]], "bow": 0.02, "lies": 0, "R": DoingsOf._over()},
	"lantern": {"on": "R", "things": [], "hangs": [["hornLantern", [0, -0.02, 0], 0.0, 1.0]], "bow": 0.02, "R": _t("R", -0.27, 1.12, 0.36, UPT)},
	"fish": {"on": "R", "things": [], "hangs": [["life_fishpair", [0, 0, 0], 0.0, 1.0]], "bow": 0.0, "R": _t("R", -0.29, 0.92, 0.16, {"y": [0, 0.3, 1], "x": [0, -1, 0.3]}, [-0.8, 0, -0.6])},
	"stick": {"things": [], "bow": 0.30, "R": _t("R", -0.28, 1.00, 0.30, UPT, [-0.7, -0.6, -0.3]), "staff": [["life_stick", [1.15, 1.17, 1.15]], 1.01]},
	"by_hand": {"things": [], "bow": 0.02, "L": _t("L", 0.36, 0.80, 0.04, {"y": [0, 0.1, 1], "x": [0, -1, 0.1]}, [0.6, 0, -0.8])},
	"led": {"things": [], "bow": 0.0, "R": _t("R", -0.30, 1.38, 0.10, {"y": [0, 0.2, 1], "x": [0, 1, -0.2]}, [-0.8, -0.6, 0])},
	"baby": {"on": "breast", "things": [["life_baby", 1.0, [-0.03, 0.075, 0.035], [10, 4, 12]]], "bow": -0.02, "R": _t("R", 0.06, 1.13, 0.33, {"y": [0.6, 0.7, 0.2], "x": [0.8, -0.4, 0.2]}, [-0.8, -0.6, 0.1]), "L": _t("L", -0.10, 1.10, 0.33, UPR_L, [0.9, -0.5, 0.0])},
}

static var ALL := {
	"pour_yoke": _yoked(false), "draw": _yoked(true),
	"grind": {"base": DoingsOf.KNEES.merged({"hr": [0, 14, 0]}), "look": [0, 0.45, 0.70], "eyes": {"looks": [0.9, 1.0, 3.0]}, "beside": [["bowl", 0.36, 0, 0.44, 0, 1.2]], "k": 12.0, "parts": {
		"turns": [1.25, _ring_of(6, func(s: float, c: float) -> Dictionary: return {"R": _t("R", 0.025 + 0.022 * s, 0.545, 0.565 + 0.022 * c, {"y": [0.1, 1, 0.1], "x": [0.5, 0, 0.8]}, [-0.9, -0.2, -0.3]), "L": _t("L", 0.22, 0.44, 0.60, {"y": [-0.7, 0.2, 0.7], "x": [-0.2, -0.95, 0.2]}, [0.9, 0.2, -0.3]), "h": [0.03 * s, -0.56, -0.13 + 0.04 * c], "c": [10 * s, 34 + 7 * c, 0]})],
		"feeds": [3.2, [[0, {"R": _t("R", 0.025, 0.545, 0.565, {"y": [0.1, 1, 0.1], "x": [0.5, 0, 0.8]}, [-0.9, -0.2, -0.3]), "L": _t("L", 0.22, 0.44, 0.60, {"y": [-0.7, 0.2, 0.7], "x": [-0.2, -0.95, 0.2]}, [0.9, 0.2, -0.3]), "c": [0, 36, 0]}], [0.28, {"L": _t("L", 0.35, 0.16, 0.44, {"y": [-0.3, 0.4, 0.8], "x": [-0.1, -0.95, 0.3]}, [0.9, 0.2, -0.3]), "c": [14, 44, 6]}], [0.38, {}], [0.62, {"L": _t("L", 0.06, 0.62, 0.68, {"y": [-0.6, 0.3, 0.7], "x": [-0.4, -0.9, 0.2]}), "c": [0, 34, 0]}], [0.70, {"L": {"p": [0.04, 0.60, 0.70]}}], [0.78, {"L": {"p": [0.07, 0.62, 0.69]}}], [1, {"L": _t("L", 0.22, 0.44, 0.60, {"y": [-0.7, 0.2, 0.7], "x": [-0.2, -0.95, 0.2]}, [0.9, 0.2, -0.3]), "c": [0, 36, 0]}]]],
		"looks": [3.6, [[0, {"R": _t("R", -0.10, 0.60, 0.40), "L": _t("L", 0.14, 0.56, 0.36), "c": [0, 14, 0], "hr": [0, 6, 0]}], [0.4, {"R": {"p": [-0.15, 1.10, 0.10], "y": [0.75, 0.6, 0.1], "x": [0.3, 0.1, -0.9], "e": [-0.8, -0.3, 0.5]}, "c": [4, 4, 0]}], [0.6, {"R": {"p": [0.03, 1.12, 0.105]}}], [1, {"R": _t("R", -0.10, 0.60, 0.40), "c": [0, 14, 0]}]]]},
		"plan": [["turns", 7, 11], ["feeds", 1, 1], ["turns", 5, 8], ["looks", -1, 1]]},
	"twine_stand": {"base": F0.merged({"c": [0, 6, 0]}), "look": [0, 1.02, 0.40], "eyes": {"looks": [0.8, 1.4, 4.0]}, "cords": [[["R", 0, 0, 0.02], ["L", 0, 0, 0.02], 0.007, "#b39a6c"], [["L", 0, 0, 0.02], ["by_L", 0.02, -0.30, 0.03], 0.007, "#b39a6c"], [["by_L", 0.02, -0.30, 0.03], ["by_L", 0.07, -0.13, 0.02], 0.007, "#b39a6c"], [["R", 0, 0, 0.02], ["by_R", -0.02, -0.34, 0.03], 0.0045, "#c9b48a"], [["R", 0, 0, 0.02], ["by_R", 0.02, -0.30, 0.05], 0.0045, "#c9b48a"]], "parts": {
		"twist": [2.2, [[0, {"R": _t("R", -0.11, 1.07, 0.35, ROPE_R), "L": _t("L", 0.09, 1.05, 0.35, ROPE_L)}], [0.22, {"R": {"p": [-0.10, 1.10, 0.36], "y": [0.85, 0.5, 0.1]}}], [0.40, {"R": {"p": [-0.06, 1.06, 0.37], "y": [0.25, 0.95, 0.1]}}], [0.58, {"R": {"p": [-0.11, 1.11, 0.35], "y": [0.85, 0.5, 0.1]}, "L": {"p": [0.10, 1.03, 0.35]}}], [0.78, {"R": {"p": [-0.05, 1.06, 0.37], "y": [0.25, 0.95, 0.1]}}], [1, {"R": {"p": [-0.11, 1.07, 0.35], "y": [0.55, 0.80, 0.15]}, "L": {"p": [0.09, 1.05, 0.35]}}]]],
		"pull": [2.4, [[0, {"R": _t("R", -0.11, 1.07, 0.35, ROPE_R), "L": _t("L", 0.09, 1.05, 0.35, ROPE_L)}], [0.35, {"R": {"p": [-0.22, 1.12, 0.33]}, "L": {"p": [0.22, 1.04, 0.36]}, "c": [4, 1, 0], "h": [0.01, 0, 0]}], [0.50, {}], [0.75, {"L": {"p": [0.07, 1.05, 0.35]}, "R": {"p": [-0.13, 1.07, 0.35]}, "c": [0, 6, 0]}], [1, {"R": {"p": [-0.11, 1.07, 0.35]}, "L": {"p": [0.09, 1.05, 0.35]}, "h": [0, 0, 0]}]]],
		"looks": [4.5, [[0, {"R": _t("R", -0.11, 1.03, 0.34, ROPE_R), "L": _t("L", 0.10, 1.01, 0.34, ROPE_L), "c": [0, 2, 0]}], [0.5, {"c": [8, 0, 0], "hd": [5, -3], "h": [0.02, 0, 0]}], [1, {"c": [0, 2, 0], "hd": [0, 0], "h": [0, 0, 0]}]]]},
		"plan": [["twist", 3, 6], ["pull", 1, 1], ["twist", 2, 4], ["looks", 1, 1]]},
	"hone": {"holds": {"R": "butcherKnife", "L": ["life_hone", 1.25, [0, 0, 0], [90, 0, 0]]}, "base": F0.merged({"c": [0, 7, 0], "L": _t("L", 0.09, 1.08, 0.36, {"y": [-0.25, 0.30, 0.92], "x": [0.9, 0.2, 0.3]}, [0.8, -0.7, -0.1])}), "look": [0, 1.10, 0.40], "eyes": {"tries": [0, 1.30, 0.4], "looks": [0.9, 1.4, 4.0]}, "parts": {
		"strokes": [1.5, [[0, {"R": _t("R", -0.05, 1.135, 0.38, {"y": [0.97, -0.05, 0.10], "x": [0, -0.45, 0.89]})}], [0.36, {"R": {"p": [-0.09, 1.145, 0.49]}}], [0.48, {"R": {"p": [-0.10, 1.18, 0.48], "x": [0, 0.45, -0.89]}}], [0.56, {"R": {"p": [-0.09, 1.145, 0.49]}}], [0.88, {"R": {"p": [-0.05, 1.135, 0.38]}}], [1, {"R": {"p": [-0.05, 1.16, 0.38], "x": [0, -0.45, 0.89]}}]]],
		"tries": [4.0, [[0, {"R": _t("R", -0.12, 1.12, 0.34, {"y": [0.6, 0.7, 0.4], "x": [0, -0.45, 0.89]})}], [0.22, {"R": {"p": [-0.10, 1.33, 0.32], "y": [0.35, 0.92, 0.15], "x": [0.6, 0.1, 0.7]}, "c": [0, 2, 0]}], [0.44, {"R": {"x": [-0.6, 0.1, 0.7]}, "hd": [5, 0]}], [0.60, {"L": {"p": [0.10, 1.12, 0.36]}}], [0.80, {"R": {"p": [-0.10, 1.32, 0.33]}}], [1, {"L": {"p": [0.09, 1.08, 0.36], "y": [-0.25, 0.30, 0.92], "x": [0.9, 0.2, 0.3]}, "R": {"p": [-0.12, 1.12, 0.34], "y": [0.6, 0.7, 0.4], "x": [0, -0.45, 0.89]}, "c": [0, 7, 0], "hd": [0, 0]}]]],
		"looks": [4.0, [[0, {"R": _t("R", -0.13, 1.06, 0.33, {"y": [0.6, 0.7, 0.4], "x": [0, -0.45, 0.89]}), "L": {"p": [0.11, 1.02, 0.34]}, "c": [0, 2, 0]}], [0.5, {"c": [8, 0, 0], "hd": [5, -2], "h": [0.02, 0, 0]}], [1, {"c": [0, 2, 0], "hd": [0, 0], "h": [0, 0, 0]}]]]},
		"plan": [["strokes", 5, 9], ["tries", 1, 1], ["looks", 0, 1]]},
	# ------------------------------------------------ children
	"swing_legs": {"base": {"h": [0, -0.20, -0.10], "hr": [0, -2, 0], "c": [0, 4, 0], "R": _t("R", -0.24, 0.80, -0.02, {"y": [0.3, 0.1, 0.95], "x": [0, -1, 0.1]}, [-0.7, 0.3, -0.7]), "L": _t("L", 0.24, 0.80, -0.02, {"y": [-0.3, 0.1, 0.95], "x": [0, -1, 0.1]}, [0.7, 0.3, -0.7])}, "look": [0.4, 0.9, 3.0], "eyes": {"looks": [-1.0, 0.6, 2.0]}, "parts": {
		"swings": [1.3, [[0, {"fL": [0.10, 0.66, 6, -34, 0.44], "fR": [-0.10, 0.22, -6, 40, 0.30]}], [0.5, {"fL": [0.10, 0.22, 6, 40, 0.30], "fR": [-0.10, 0.66, -6, -34, 0.44], "c": [3, 2, 0]}], [1, {"fL": [0.10, 0.66, 6, -34, 0.44], "fR": [-0.10, 0.22, -6, 40, 0.30], "c": [0, 4, 0]}]]],
		"looks": [3.4, [[0, {"fL": [0.10, 0.44, 6, 0, 0.28], "fR": [-0.10, 0.42, -6, 0, 0.28], "c": [0, 8, 0]}], [0.5, {"c": [-8, 12, 0], "hd": [-6, 6]}], [1, {"c": [0, 8, 0], "hd": [0, 0]}]]]},
		"plan": [["swings", 4, 8], ["looks", 1, 1]]},
	"hop": {"base": {}, "look": [0, 0.5, 1.4], "k": 20.0, "parts": {"one": [0.62, _hop(1.0)], "other": [0.62, _hop(-1.0)], "stands": [1.6, [[0, _two(0.30, 1.0, 0.10, UPT).merged(F0).merged({"h": [0, 0, 0], "c": [0, 0, 0]})], [0.5, {"c": [6, 0, 0], "h": [0, -0.01, 0]}], [1, {"c": [0, 0, 0], "h": [0, 0, 0]}]]]}, "plan": [["one", 3, 5], ["other", 3, 5], ["stands", 1, 1]]},
	"tug": {"base": F1.merged({"hr": [0, -4, 0]}), "look": [0, 1.9, 0.6], "parts": {
		"tugs": [1.1, [[0, {"R": _t("R", -0.06, 1.24, 0.40, UPT), "L": _t("L", 0.08, 1.20, 0.38, UPT), "h": [0, -0.04, 0], "c": [0, 0, 0]}], [0.35, {"R": {"p": [-0.06, 1.18, 0.30]}, "L": {"p": [0.08, 1.14, 0.28]}, "h": [0, -0.12, -0.16], "c": [6, -8, 0]}], [0.50, {}], [1, {"R": {"p": [-0.06, 1.24, 0.40]}, "L": {"p": [0.08, 1.20, 0.38]}, "h": [0, -0.04, 0], "c": [0, 0, 0]}]]],
		"begs": [2.6, [[0, {"R": _t("R", -0.06, 1.24, 0.40, UPT), "L": _t("L", 0.08, 1.20, 0.38, UPT), "h": [0, -0.03, 0]}], [0.3, {"h": [0.05, -0.02, 0], "c": [8, 0, 4], "hd": [6, -4]}], [0.6, {"h": [-0.05, -0.02, 0], "c": [-8, 0, -4], "hd": [-6, -4]}], [1, {"h": [0, -0.03, 0], "c": [0, 0, 0], "hd": [0, 0]}]]]},
		"plan": [["tugs", 2, 4], ["begs", 1, 2]]},
	"peek": {"base": F0.merged({"R": _t("R", -0.13, 1.16, 0.30, {"y": [0.3, 0.95, 0.1], "x": [0.5, 0.2, 0.85]}), "L": _t("L", 0.13, 1.12, 0.30, {"y": [-0.3, 0.95, 0.1], "x": [-0.5, 0.2, 0.85]})}), "look": [0, 1.2, 0.6], "eyes": {"left": [2.0, 1.3, 4.0], "right": [-2.0, 1.3, 4.0]}, "parts": {
		"hides": [2.4, [[0, {"h": [0, -0.08, 0], "c": [0, 6, 0], "hd": [0, 10]}], [0.5, {"h": [0.01, -0.09, 0]}], [1, {"h": [0, -0.08, 0]}]]],
		"left": [3.2, _peeks(1)], "right": [3.2, _peeks(-1)]},
		"plan": [["hides", 1, 1], ["left", 1, 1], ["hides", 1, 2], ["right", 1, 1]]},
	"stick": {"holds": {"R": ["life_stick", [1.4, 0.95, 1.4], [0, -0.08, 0]]}, "base": F1.merged({"L": _t("L", 0.34, 1.05, 0.10, UPT, [0.8, -0.2, -0.6])}), "look": [0, 1.1, 1.6], "k": 18.0, "parts": {
		"cuts": [0.95, [[0, {"R": _t("R", -0.28, 1.50, 0.10, {"y": [0.1, 0.9, -0.4], "x": [0.2, 0.3, 0.9]}), "c": [-24, -4, 0], "h": [0, -0.02, -0.05]}], [0.30, {}], [0.48, {"R": _t("R", 0.05, 1.12, 0.52, {"y": [0.5, 0.35, 0.8], "x": [0.5, -0.8, 0.1]}), "c": [22, 14, 0], "h": [0, -0.07, 0.06]}], [0.60, {"R": {"p": [0.16, 0.95, 0.40]}}], [1, {"R": _t("R", -0.28, 1.50, 0.10, {"y": [0.1, 0.9, -0.4], "x": [0.2, 0.3, 0.9]}), "c": [-24, -4, 0], "h": [0, -0.02, -0.05]}]]],
		"guard": [2.2, [[0, {"R": _t("R", -0.14, 1.18, 0.40, {"y": [0.1, 0.8, 0.5], "x": [0.2, -0.5, 0.8]}), "c": [-10, 6, 0], "h": [0, -0.10, 0]}], [0.33, {"h": [0.04, -0.06, 0.02], "R": {"p": [-0.10, 1.24, 0.42]}}], [0.66, {"h": [-0.04, -0.10, 0]}], [1, {"h": [0, -0.10, 0], "R": {"p": [-0.14, 1.18, 0.40]}}]]]},
		"plan": [["cuts", 2, 4], ["guard", 1, 1]]},
	# ------------------------------------------------ the rest
	# ------------------------------------------------ the yard and the field
	"sweep": {"holds": {"R": "life_broom"}, "hafted": true, "look": [0, 0, 0.9], "eyes": {"leans": [0.8, 1.3, 4.0]}, "base": F1.merged({"h": [0, -0.03, -0.02], "hr": [0, 6, 0]}), "parts": {
		"sweep": [1.55, [[0, _sweep(-0.36, 0.03, 0.62, -0.08, {"c": [-12, 14, 0], "hr": [-7, 6, 0]})], [0.10, _sweep(-0.34, 0.0, 0.64, -0.08)], [0.52, _sweep(0.34, 0.0, 0.82, 0.10, {"c": [12, 18, 0], "hr": [7, 8, 0], "h": [0.03, -0.04, 0.01]})], [0.62, _sweep(0.38, 0.06, 0.80, 0.11)], [0.84, _sweep(-0.14, 0.10, 0.68, 0.0, {"c": [-4, 13, 0], "h": [0, -0.03, -0.02]})], [1, _sweep(-0.36, 0.03, 0.62, -0.08, {"c": [-12, 14, 0], "hr": [-7, 6, 0]})]]],
		"back": [1.2, [[0, _sweep(-0.36, 0.03, 0.62, -0.08, {"c": [-12, 14, 0]})], [0.15, _sweep(0.10, 0.0, 0.86, 0.02, {"c": [2, 18, 0]})], [0.45, _sweep(0.08, 0.0, 0.52, 0.02, {"c": [2, 12, 0]})], [0.62, _sweep(0.10, 0.03, 0.80, 0.02)], [0.82, _sweep(0.08, 0.0, 0.55, 0.02)], [1, _sweep(-0.36, 0.03, 0.62, -0.08, {"c": [-12, 14, 0]})]]],
		"leans": [6.5, [[0, {"T": {"tip": [-0.10, 0.0, 0.42], "via": [-0.05, 1.20, 0.30], "a": 1.22, "b": 1.32, "x": [1, 0, 0], "eR": [-0.9, -0.5, -0.1], "eL": [0.9, -0.4, -0.1]}, "c": [0, 10, 0], "h": [0.03, -0.02, 0], "hr": [0, 2, 0]}], [0.4, {"c": [10, 8, 0], "hd": [6, -2]}], [0.75, {"c": [-6, 8, 0], "hd": [-4, 0]}], [1, {"c": [0, 10, 0], "hd": [0, 0]}]]]},
		"plan": [["sweep", 4, 8], ["back", 1, 3], ["sweep", 3, 6], ["leans", -1, 1]]},
	"dig": {"holds": {"R": "life_spade"}, "hafted": true, "puff": 1.8, "k": 13.0, "kh": 26.0, "look": [0, 0, 0.7], "eyes": {"rest": [0.6, 1.3, 4.0]}, "base": F1, "mid": {"clod": {"on": "R", "thing": "life_clod", "at": [0, 0.02, -0.02]}}, "parts": {
		"dig": [3.6, [[0, _spade(0.12, 0.56, 1.15, 0.40, {"c": [0, 12, 0], "h": [0, -0.03, 0]})], [0.12, _spade(0.16, 0.56, 1.19, 0.42)], [0.22, _spade(-0.17, 0.58, 0.90, 0.46, {"c": [0, 24, 0], "h": [0, -0.10, 0.03], "hr": [0, 12, 0]})], [0.34, _spade(-0.18, 0.58, 0.82, 0.36)], [0.46, _spade(-0.02, 0.76, 0.66, 0.37, {"c": [0, 28, 0], "h": [0, -0.16, -0.06], "hr": [0, 18, 0]})], [0.58, _spade(0.26, 0.80, 0.80, 0.24, {"c": [8, 20, 0], "h": [0, -0.08, -0.04]})],
			[0.70, {"T": {"tip": [0.66, 0.34, 0.70], "via": [0.18, 0.86, 0.30], "x": [0.6, 0.3, -0.7]}, "c": [34, 18, 0], "hr": [12, 8, 0], "h": [0.04, -0.06, 0]}], [0.76, {"T": {"tip": [0.72, 0.36, 0.66], "x": [0.1, 0.95, -0.3]}}], [0.86, {"T": {"tip": [0.36, 0.34, 0.68], "via": [0.06, 1.0, 0.34], "x": [1, 0, 0]}, "c": [12, 14, 0], "hr": [0, 6, 0]}], [1, _spade(0.12, 0.56, 1.15, 0.40, {"c": [0, 12, 0], "h": [0, -0.03, 0]})]]],
		"rest": [6.0, [[0, {"T": {"tip": [0.0, -0.05, 0.46], "via": [0.0, 1.05, 0.36], "a": 1.00, "b": 1.12, "x": [1, 0, 0], "eR": [-0.9, -0.4, -0.1], "eL": [0.9, -0.3, -0.1]}, "c": [0, 14, 0], "h": [0.02, -0.03, 0], "hr": [0, 4, 0]}], [0.5, {"c": [6, 10, 0], "hd": [3, -5]}], [1, {"c": [0, 14, 0], "hd": [0, 0]}]]]},
		"shows": {"dig": {"clod": [0.44, 0.745]}, "rest": {"clod": false}}, "hits": {"dig": 0.22}, "plan": [["dig", 4, 7], ["rest", 0, 1]]},
	"tar": {"holds": {"R": "life_tarbrush"}, "look": [0, 0.95, 0.62], "eyes": {"dip": [-0.4, 0.3, 0.35], "sees": [0.5, 1.0, 1.0]}, "beside": [["tarPot", -0.46, 0, 0.30, 20, 0.95]], "base": F0.merged({"c": [0, 8, 0], "L": DoingsOf._HIP_L}), "parts": {
		"high": [1.7, _strokes(1.20, 7)], "low": [1.7, _strokes(0.90, 19)],
		"dip": [3.6, [[0, {"R": _t("R", -0.14, 1.02, 0.36, {"y": [0.1, 0.6, 0.8], "x": [0.6, -0.5, 0.4]}), "L": DoingsOf._HIP_L, "c": [0, 8, 0]}], [0.30, {"R": _t("R", -0.47, 0.50, 0.17, {"y": [0.02, -0.72, 0.69], "x": [0.05, -0.69, -0.72]}), "c": [-24, 40, 4], "hr": [-10, 22, 0], "h": [-0.03, -0.36, -0.09], "L": _t("L", 0.18, 0.62, 0.30)}], [0.42, {"R": {"p": [-0.47, 0.33, 0.17]}}], [0.52, {"R": {"p": [-0.44, 0.44, 0.16]}}], [0.62, {"R": {"p": [-0.46, 0.56, 0.21], "y": [0.04, -0.35, 0.94], "x": [0.10, -0.93, -0.35]}}], [0.84, {"R": _t("R", -0.24, 0.98, 0.36, {"y": [0.1, 0.6, 0.8], "x": [0.6, -0.5, 0.4]}), "c": [-4, 12, 0], "hr": [0, 4, 0], "h": [0, -0.02, 0], "L": DoingsOf._HIP_L}], [1, {"R": {"p": [-0.14, 1.02, 0.36]}, "c": [0, 8, 0]}]]],
		"sees": [3.6, [[0, {"R": _t("R", -0.26, 0.98, 0.32, {"y": [0.1, 0.6, 0.8], "x": [0.6, -0.5, 0.4]}), "c": [0, 0, 0], "h": [0, 0, -0.03]}], [0.5, {"hd": [10, -2], "c": [8, -2, 0]}], [1, {"hd": [0, 0], "c": [0, 0, 0]}]]]},
		"plan": [["high", 2, 3], ["dip", 1, 1], ["low", 2, 3], ["dip", 1, 1], ["sees", 0, 1]]},
	"scatter": {"bears": "bowl_arm", "look": [0, 0.2, 1.5], "eyes": {"takes": [0.2, 1.0, 0.4]}, "base": F0.merged({"c": [0, 6, 0]}), "parts": {
		"takes": [1.5, [[0, {"R": _t("R", -0.26, 0.92, 0.26)}], [0.45, {"R": _t("R", 0.12, 1.13, 0.33, {"y": [0.5, -0.3, 0.7], "x": [0.5, -0.85, 0.1]}), "c": [8, 8, 0]}], [0.60, {"R": {"p": [0.12, 1.09, 0.33]}}], [1, {"R": _t("R", 0.04, 1.16, 0.38, {"y": [0.9, 0.3, 0.1], "x": [0.2, -0.3, 0.9]}), "c": [10, 5, 0]}]]],
		"throws": [1.4, [[0, {"R": _t("R", 0.04, 1.16, 0.38, {"y": [0.9, 0.3, 0.1], "x": [0.2, -0.3, 0.9]}), "c": [10, 5, 0]}], [0.24, {"R": {"p": [0.14, 1.06, 0.40]}, "c": [16, 8, 0]}], [0.50, {"R": _t("R", -0.42, 1.06, 0.50, UPR), "c": [-16, 9, 0], "hr": [-6, 4, 0]}], [0.66, {"R": {"p": [-0.50, 1.02, 0.36]}}], [1, {"R": _t("R", -0.26, 0.92, 0.26), "c": [0, 6, 0], "hr": [0, 0, 0]}]]],
		"looks": [4.5, [[0, {"R": HR}], [0.5, {"c": [8, 7, 0], "h": [0.03, -0.01, 0]}], [1, {"c": [0, 6, 0], "h": [0, 0, 0]}]]]},
		"hits": {"throws": 0.40}, "plan": [["takes", 1, 1], ["throws", 1, 1], ["takes", 1, 1], ["throws", 1, 1], ["looks", 0, 1]]},
	"vat": {"holds": {"R": ["life_pole", [1, 0.74, 1]]}, "hafted": true, "puff": 1.4, "look": [0, 0.80, 0.80], "eyes": {"rest": [0.5, 1.3, 3.0]}, "base": F0.merged({"hr": [0, 5, 0]}), "parts": {
		"round": [3.4, DoingsOf._ring(8, _vat)],
		"down": [2.6, [[0, _vat(0, 1)], [0.3, {"T": {"tip": [0.0, 0.78, 0.84], "via": [-0.05, 1.42, 0.44]}, "c": [0, 6, 0]}], [0.6, {"T": {"tip": [0.0, 0.34, 0.84], "via": [-0.05, 1.06, 0.48]}, "c": [0, 22, 0], "h": [0, -0.06, 0.02]}], [1, _vat(0, 1)]]],
		"rest": [5.0, [[0, {"T": {"tip": [0.10, 0.50, 0.84], "via": [-0.05, 1.24, 0.46], "a": 0.74, "b": 0.92, "x": [0, 0, 1]}, "c": [0, 10, 0]}], [0.5, {"c": [8, 6, 0], "hd": [4, -4]}], [1, {"c": [0, 10, 0], "hd": [0, 0]}]]]},
		"plan": [["round", 3, 6], ["down", 1, 3], ["round", 2, 3], ["rest", -1, 1]]},
	# ------------------------------------------------ the board and the pot
	"knead": {"base": F1.merged({"h": [0, -0.02, 0.0], "hr": [0, 6, 0]}), "k": 14.0, "look": [0, 0.84, 0.52], "eyes": {"looks": [0.8, 1.4, 3.0]}, "beside": [["life_dough", 0, 0.80, 0.50, 10, 1.0]], "more": _dough, "parts": {
		"push": [1.25, [[0, _two(0.055, 0.905, 0.36, {"y": [0.8, 0.5, 0.1], "x": [0.3, -0.5, 0.8]}).merged({"c": [0, 14, 0], "h": [0, -0.02, -0.01]})], [0.40, _two(0.06, 0.875, 0.50, {"y": [0.8, 0.5, 0.1], "x": [0.3, -0.5, 0.8]}).merged({"c": [0, 24, 0], "h": [0, -0.03, 0.04]})], [0.52, _two(0.06, 0.870, 0.53, {"y": [0.8, 0.5, 0.1], "x": [0.3, -0.5, 0.8]})], [1, _two(0.055, 0.905, 0.36, {"y": [0.8, 0.5, 0.1], "x": [0.3, -0.5, 0.8]}).merged({"c": [0, 14, 0], "h": [0, -0.02, -0.01]})]]],
		"fold": [1.7, [[0, _two(0.055, 0.905, 0.36, {"y": [0.8, 0.5, 0.1], "x": [0.3, -0.5, 0.8]}).merged({"c": [0, 14, 0]})], [0.24, {"R": _t("R", -0.08, 0.90, 0.58, UPT), "L": _t("L", 0.11, 0.91, 0.44, UPT), "c": [-4, 20, 0]}], [0.50, {"R": _t("R", -0.05, 0.99, 0.46, UPT), "c": [2, 14, 0]}], [0.66, {"R": _t("R", -0.05, 0.93, 0.42)}], [0.82, {"R": {"p": [-0.10, 0.92, 0.48]}, "L": {"p": [0.09, 0.92, 0.40]}}], [1, _two(0.055, 0.905, 0.36, {"y": [0.8, 0.5, 0.1], "x": [0.3, -0.5, 0.8]})]]],
		"looks": [4.0, [[0, _two(0.13, 0.91, 0.38)], [0.3, {"L": {"p": [0.17, 1.62, 0.19], "y": [-0.75, 0.6, 0.1], "x": [-0.3, 0.1, -0.9], "e": [0.8, -0.3, 0.5]}, "c": [0, 4, 0], "hd": [0, 3]}], [0.55, {"L": {"p": [-0.02, 1.65, 0.195]}, "hd": [4, 0]}], [1, _two(0.13, 0.91, 0.38).merged({"hd": [0, 0], "c": [0, 12, 0]})]]]},
		"plan": [["push", 3, 6], ["fold", 1, 1], ["push", 2, 5], ["fold", 1, 2], ["looks", -1, 1]]},
	"gut": {"holds": {"R": "butcherKnife"}, "look": [0, 0.82, 0.48], "eyes": {"throws": [[0, [0, 0.82, 0.48]], [0.3, [0.5, 0.3, 0.3]], [0.7, [0, 0.82, 0.48]]]}, "beside": [[["life_cod", 1.0, [0, 0, 0], [0, 0, 0]], 0.02, 0.835, 0.50], ["basket", 0.58, 0, 0.24, 15, 1.0], ["life_fishpair", 0.52, 0.30, 0.20, 40, 0.9]], "base": F0.merged({"c": [0, 14, 0], "hr": [0, 4, 0]}), "parts": {
		"slit": [3.0, [[0, {"R": _t("R", 0.05, 0.93, 0.44, {"y": [0.2, 0.5, -0.8], "x": [0.4, -0.85, -0.3]}), "L": _t("L", 0.19, 0.89, 0.46)}], [0.24, {"R": {"p": [0.06, 0.90, 0.47]}}], [0.62, {"R": {"p": [-0.12, 0.905, 0.47]}, "c": [-4, 16, 0]}], [0.76, {"R": {"p": [-0.16, 0.95, 0.42]}}], [1, {"R": {"p": [0.05, 0.93, 0.44]}, "c": [0, 14, 0]}]]],
		"pulls": [2.6, [[0, {"R": _t("R", -0.18, 0.92, 0.42, {"y": [0.2, 0.5, -0.8], "x": [0.4, -0.85, -0.3]}), "L": _t("L", 0.08, 0.89, 0.47)}], [0.30, {"L": {"p": [0.02, 0.87, 0.49]}}], [0.45, {"L": {"p": [0.08, 0.92, 0.42]}}], [0.60, {"L": {"p": [0.04, 0.88, 0.48]}}], [0.75, {"L": {"p": [0.12, 0.93, 0.42]}}], [1, {"L": {"p": [0.08, 0.89, 0.47]}}]]],
		"next": [3.6, [[0, {"R": _t("R", -0.20, 0.93, 0.40, {"y": [0.2, 0.5, -0.8], "x": [0.4, -0.85, -0.3]}), "L": _t("L", 0.08, 0.88, 0.48)}], [0.14, {}], [0.38, {"R": {"p": [-0.06, 0.93, 0.40], "y": [0.3, 0.75, -0.5], "x": [0.6, -0.6, 0.3]}, "L": _t("L", 0.50, 0.56, 0.24), "c": [26, 30, -4], "hr": [10, 14, 0], "h": [0.03, -0.14, -0.06]}], [0.48, {"L": {"p": [0.54, 0.50, 0.22]}}], [0.80, {"L": _t("L", 0.10, 0.90, 0.47), "c": [0, 14, 0], "hr": [0, 4, 0], "h": [0, 0, 0]}], [0.88, {}], [1, {"L": _t("L", 0.19, 0.89, 0.46)}]]]},
		"mid": {"fish": {"thing": ["life_cod", 1.0]}}, "shows": {"next": {"by0": false}}, "more": _cod, "plan": [["slit", 1, 2], ["pulls", 1, 1], ["next", 1, 1]]},
	"stir_low": {"like": "stir", "base": KNEE.merged({"hr": [0, 6, 0], "c": [0, 20, 0]}), "look": [0, 0.42, 0.72], "eyes": {"looks": [0.8, 1.0, 3.0]}, "parts": {
		"round": [2.5, DoingsOf._ring(8, func(s: float, c: float) -> Dictionary: return {"T": {"tip": [0.08 * s, 0.34, 0.72 + 0.06 * c], "via": [-0.13 + 0.05 * s, 0.84, 0.44 + 0.03 * c], "a": 0.56, "x": [0, 0, 1], "eR": [-0.7, -0.7, -0.2]}, "L": _t("L", 0.17, 0.53, 0.30), "c": [3 * s, 20 + 2 * c, 0]})],
		"taste": [5.0, [[0, {"T": {"tip": [0, 0.34, 0.72], "via": [-0.13, 0.84, 0.44], "a": 0.56, "x": [0, 0, 1], "eR": [-0.5, -0.85, -0.2]}, "L": _t("L", 0.17, 0.53, 0.30)}], [0.20, {"T": {"tip": [-0.02, 0.80, 0.52], "via": [-0.36, 0.88, 0.42], "a": 0.44, "eR": [-0.7, -0.8, 0]}, "c": [0, 14, 0]}], [0.34, {"T": {"tip": [-0.03, 1.08, 0.40], "via": [-0.50, 1.02, 0.38], "a": 0.40}, "hd": [0, 8]}], [0.54, {}], [0.64, {"T": {"tip": [-0.02, 1.185, 0.30], "via": [-0.50, 1.12, 0.35]}, "c": [0, 16, 0], "hd": [0, 2]}], [0.74, {"T": {"tip": [-0.04, 0.96, 0.42], "via": [-0.50, 0.94, 0.38]}, "hd": [4, 0]}], [1, {"T": {"tip": [0, 0.34, 0.72], "via": [-0.13, 0.84, 0.44], "a": 0.56, "eR": [-0.5, -0.85, -0.2]}, "c": [0, 20, 0], "hd": [0, 0]}]]],
		"looks": [4.0, [[0, {"T": {"tip": [0, 0.34, 0.74], "via": [-0.13, 0.84, 0.44], "a": 0.56, "x": [0, 0, 1], "eR": [-0.5, -0.85, -0.2]}, "L": _t("L", 0.17, 0.53, 0.30), "c": [0, 14, 0]}], [0.5, {"c": [10, 9, 0], "hd": [6, -4]}], [1, {"c": [0, 14, 0], "hd": [0, 0]}]]]},
		"plan": [["round", 3, 6], ["taste", -1, 1], ["round", 2, 4], ["looks", 0, 1]]},
	"pour_drink": {"holds": {"R": ["life_jug", 1.0, [0, 0, 0], [0, 180, 0]], "L": ["cup", 1.35, [0, 0.01, 0.0]]}, "look": [0.1, 1.05, 0.40], "eyes": {"drinks": [[0, [0.1, 1.05, 0.40]], [0.30, [0.3, 1.5, 3.0]]], "stands": [0.4, 1.5, 3.0]}, "base": F0.merged({"c": [0, 6, 0]}), "cords": [[["R", 0.0, 0.085, -0.19], ["L", 0, 0.02, 0], 0.006, "#a8682c"]], "cords_shown": true, "parts": {
		"pours": [3.4, [[0, {"R": _t("R", -0.24, 1.10, 0.32, UPT), "L": _t("L", 0.10, 1.04, 0.38, UPT)}], [0.28, {"R": {"p": [-0.13, 1.23, 0.39], "y": [0.72, 0.70, 0]}, "L": {"p": [0.13, 1.03, 0.39]}, "hd": [0, 3]}], [0.42, {"R": {"p": [-0.10, 1.25, 0.39], "y": [0.95, 0.30, 0]}}], [0.62, {"R": {"p": [-0.10, 1.26, 0.39], "y": [0.97, 0.20, 0]}}], [0.74, {"R": {"p": [-0.14, 1.23, 0.38], "y": [0.5, 0.86, 0]}}], [1, {"R": {"p": [-0.24, 1.06, 0.30], "y": [0, 1, 0]}, "L": {"p": [0.10, 1.08, 0.36]}, "hd": [0, 0]}]]],
		"drinks": [4.6, [[0, {"R": _t("R", -0.27, 0.98, 0.22, UPT), "L": _t("L", 0.10, 1.08, 0.36, UPT)}], [0.24, {"L": {"p": [0.035, 1.535, 0.205], "y": [-0.1, 0.9, 0.35]}, "c": [0, 2, 0]}], [0.40, {"L": {"p": [0.035, 1.565, 0.20], "y": [-0.1, 0.55, -0.80]}, "hd": [0, -12], "c": [0, -3, 0]}], [0.56, {"L": {"p": [0.035, 1.575, 0.20], "y": [-0.1, 0.40, -0.90]}, "hd": [0, -16]}], [0.72, {"L": {"p": [0.09, 1.28, 0.30], "y": [0, 1, 0]}, "hd": [0, 2], "c": [0, 2, 0]}], [1, {"L": {"p": [0.10, 1.08, 0.36]}, "hd": [0, 0], "c": [0, 6, 0]}]]],
		"stands": [6.0, [[0, {"R": _t("R", -0.27, 0.98, 0.22, UPT), "L": _t("L", 0.10, 1.10, 0.35, UPT), "c": [0, 2, 0]}], [0.5, {"c": [6, 0, 0], "h": [0.03, 0, 0]}], [1, {"c": [0, 2, 0], "h": [0, 0, 0]}]]]},
		"shows": {"pours": {"cord0": [0.42, 0.68]}, "drinks": {}, "stands": {}}, "plan": [["pours", 1, 1], ["stands", 1, 1], ["drinks", 1, 1], ["stands", 1, 2], ["drinks", 1, 2]]},
	"drink": {"holds": {"R": ["horn", 1.0, [0.04, 0.0, 0.04], [0, 180, 90]]}, "look": [0.3, 1.5, 3.0], "base": F0, "parts": {
		"drinks": [4.4, [[0, {"R": _t("R", -0.12, 1.10, 0.35, UPT), "L": HL}], [0.24, {"R": {"p": [-0.035, 1.400, 0.285], "y": [0.1, 0.85, -0.50]}, "c": [0, 2, 0]}], [0.40, {"R": {"p": [0.030, 1.445, 0.270], "y": [0.02, 0.50, -0.85]}, "hd": [0, -10], "c": [0, -3, 0]}], [0.56, {"R": {"p": [0.032, 1.485, 0.268], "y": [0.02, 0.26, -0.95]}, "hd": [0, -14]}], [0.70, {"R": {"p": [-0.09, 1.20, 0.33], "y": [0, 1, 0]}, "hd": [0, 2], "c": [0, 2, 0]}], [0.80, {"L": _t("L", 0.05, 1.55, 0.21, {"y": [0, 1, 0.1], "x": [-1, 0, 0.1]}, [0.7, -0.8, 0.2])}], [0.88, {}], [1, {"R": _t("R", -0.12, 1.10, 0.35, UPT), "L": HL, "hd": [0, 0], "c": [0, 0, 0]}]]],
		"stands": [6.5, [[0, {"R": _t("R", -0.12, 1.10, 0.35, UPT), "L": HL}], [0.3, {"c": [6, 0, 0], "h": [0.03, 0, 0]}], [0.6, {"R": {"p": [-0.14, 1.12, 0.33]}, "c": [-4, 0, 0], "hd": [4, 3]}], [1, {"R": {"p": [-0.12, 1.10, 0.35]}, "c": [0, 0, 0], "hd": [0, 0], "h": [0, 0, 0]}]]]},
		"plan": [["stands", 1, 3], ["drinks", 1, 2]]},
	"toast": {"like": "drink", "look": [0, 1.6, 1.2], "parts": {
		"up": [3.2, [[0, {"R": _t("R", -0.12, 1.10, 0.35, UPT), "L": HL}], [0.24, {"R": {"p": [-0.10, 1.30, 0.36]}}], [0.42, {"R": {"p": [-0.10, 1.76, 0.44]}, "c": [6, -4, 0], "hd": [0, -6], "h": [0, 0.01, 0.02]}], [0.56, {"R": {"p": [-0.10, 1.74, 0.45]}}], [0.66, {"R": {"p": [-0.10, 1.78, 0.44]}}], [1, {"R": {"p": [-0.10, 1.34, 0.32]}, "c": [0, 0, 0], "hd": [0, 0], "h": [0, 0, 0]}]]]},
		"plan": [["up", 1, 1], ["drinks", 1, 1], ["stands", 2, 4]]},
	"eat_bowl": _eats(-0.17, "sit"), "eat_stand": _eats(0.0, ""),
	"warm": {"look": [0, 0.35, 0.90], "eyes": {"looks": [0.8, 1.4, 3.0]}, "base": F0.merged({"c": [0, 10, 0]}), "parts": {
		"out": [5.5, [[0, _two(0.15, 1.02, 0.46, {"y": [0.85, 0.35, 0.1], "x": [0.1, 0.55, 0.85]})], [0.3, _two(0.12, 1.05, 0.50, {"y": [0.85, 0.35, 0.1], "x": [0.1, 0.55, 0.85]})], [0.55, _two(0.15, 1.04, 0.46, {"y": [-0.85, 0.35, 0.1], "x": [0.1, 0.2, 0.95]})], [0.75, _two(0.14, 1.02, 0.48, {"y": [-0.85, 0.35, 0.1], "x": [0.1, 0.2, 0.95]})], [1, _two(0.15, 1.02, 0.46, {"y": [0.85, 0.35, 0.1], "x": [0.1, 0.55, 0.85]})]]],
		"rub": [2.6, [[0, _two(0.05, 1.10, 0.34, {"y": [0.5, 0.75, 0.2], "x": [0.6, 0.1, 0.8]})]] + _rub(7, 0.12, 0.88, func(s: float) -> Dictionary: return {"R": {"p": [-0.012, 1.10 + 0.03 * s, 0.34 + 0.02 * s]}, "L": {"p": [0.022, 1.10 - 0.03 * s, 0.34 - 0.02 * s]}}) + [[1, _two(0.05, 1.10, 0.34, {"y": [0.5, 0.75, 0.2], "x": [0.6, 0.1, 0.8]})]]],
		"looks": [5.0, [[0, _two(0.05, 1.08, 0.30, {"y": [0.5, 0.75, 0.2], "x": [0.6, 0.1, 0.8]})], [0.5, {"c": [8, 4, 0], "h": [0.03, 0, 0], "hd": [4, 0]}], [1, {"c": [0, 10, 0], "h": [0, 0, 0], "hd": [0, 0]}]]]},
		"plan": [["out", 1, 2], ["rub", 1, 2], ["looks", 0, 1]]},
	"warm_sit": {"sits": "sit", "look": [0, 0.30, 1.0], "eyes": {"looks": [0.8, 1.2, 2.6]}, "base": {"c": [0, 14, 0]}, "parts": {
		"out": [5.5, [[0, _two(0.15, 0.80, 0.50, {"y": [0.85, 0.35, 0.1], "x": [0.1, 0.55, 0.85]})], [0.3, _two(0.12, 0.83, 0.54, {"y": [0.85, 0.35, 0.1], "x": [0.1, 0.55, 0.85]})], [0.6, _two(0.15, 0.81, 0.50, {"y": [-0.85, 0.35, 0.1], "x": [0.1, 0.2, 0.95]})], [1, _two(0.15, 0.80, 0.50, {"y": [0.85, 0.35, 0.1], "x": [0.1, 0.55, 0.85]})]]],
		"rub": [2.6, [[0, _two(0.05, 0.80, 0.40, {"y": [0.5, 0.75, 0.2], "x": [0.6, 0.1, 0.8]})]] + _rub(7, 0.12, 0.88, func(s: float) -> Dictionary: return {"R": {"p": [-0.012, 0.80 + 0.03 * s, 0.40 + 0.02 * s]}, "L": {"p": [0.022, 0.80 - 0.03 * s, 0.40 - 0.02 * s]}}) + [[1, _two(0.05, 0.80, 0.40, {"y": [0.5, 0.75, 0.2], "x": [0.6, 0.1, 0.8]})]]],
		"looks": [7.0, [[0, {"R": {"p": [-0.05, 0.70, 0.42], "y": [0.7, 0.6, 0.1], "x": [0.7, 0, 0.6], "e": [-0.8, -0.4, -0.3]}, "L": {"p": [0.05, 0.68, 0.44], "y": [-0.7, 0.6, 0.1], "x": [-0.7, 0, 0.6], "e": [0.8, -0.4, -0.3]}, "c": [0, 20, 0]}], [0.4, {"c": [6, 18, 0], "hd": [5, 0]}], [0.7, {"c": [-4, 19, 0], "hd": [-6, 2]}], [1, {"c": [0, 20, 0], "hd": [0, 0]}]]]},
		"plan": [["looks", 1, 2], ["out", 1, 1], ["rub", 0, 1]]},
	# ------------------------------------------------ plants and beasts
	"pick": {"base": KNEE.merged({"hr": [0, 8, 0], "c": [0, 22, 0]}), "look": [0, 0.15, 0.60], "eyes": {"looks": [1.0, 0.9, 4.0], "smells": [0, 0.8, 0.5]}, "beside": [["basket", -0.52, 0, 0.24, 25, 0.95], ["life_sprig", -0.55, 0.28, 0.22, 0, 1.0], ["life_sprig", -0.47, 0.27, 0.28, 130, 0.9]], "also": {"sprig": ["R", ["any", ["life_sprig", 0.9], ["life_sprig", 0.75]]]}, "parts": {
		"one": [3.4, _pick(-0.10, 0.60)], "two": [3.4, _pick(0.10, 0.64)], "three": [3.2, _pick(-0.24, 0.54)],
		"smells": [5.0, [[0, {"R": _t("R", -0.24, 0.62, 0.36), "L": _t("L", 0.17, 0.53, 0.30)}], [0.14, {"R": _t("R", 0.04, 0.18, 0.60, {"y": [0.5, 0.5, -0.6], "x": [0.2, -0.75, 0.6]}), "c": [0, 46, 0], "hr": [0, 26, 0], "h": [0, -0.47, -0.02]}], [0.22, {}], [0.44, {"R": _t("R", -0.05, 0.96, 0.33, {"y": [0.25, 0.93, -0.25], "x": [0.4, 0.0, 0.9]}, [-0.6, -0.8, 0.1]), "c": [0, 14, 0], "hr": [0, 8, 0], "h": [0, -0.42, -0.04], "hd": [0, 10]}], [0.62, {"hd": [0, 14], "R": {"p": [-0.04, 1.00, 0.30]}}], [0.74, {"R": {"p": [-0.08, 0.84, 0.38]}, "hd": [0, 0]}], [0.88, {"R": _t("R", -0.43, 0.42, 0.24, {"y": [0.1, 0.5, 0.85], "x": [0.3, -0.85, 0.4]}), "c": [-22, 24, 5]}], [1, {"R": _t("R", -0.24, 0.62, 0.36), "c": [0, 22, 0]}]]],
		"looks": [4.5, [[0, {"R": _t("R", -0.18, 0.62, 0.30), "L": _t("L", 0.17, 0.53, 0.30), "c": [0, 10, 0]}], [0.4, {"c": [16, 4, 0], "hd": [8, -4]}], [0.75, {"c": [-8, 4, 0], "hd": [-6, -2]}], [1, {"c": [0, 14, 0], "hd": [0, 0]}]]]},
		"shows": {"one": {"sprig": [0.31, 0.83]}, "two": {"sprig": [0.31, 0.83]}, "three": {"sprig": [0.31, 0.83]}, "smells": {"sprig": [0.20, 0.87]}}, "hits": {"one": 0.31, "two": 0.31, "three": 0.31}, "plan": [["one", 1, 2], ["two", 1, 1], ["three", 0, 1], ["looks", 0, 1], ["two", 1, 2], ["smells", -1, 1], ["three", 1, 1]]},
	"pick_bend": {"bears": "basket_arm", "base": F1.merged({"c": [0, 14, 0], "h": [0, -0.02, -0.02]}), "look": [0, 0.6, 0.62], "eyes": {"looks": [1.0, 1.3, 4.0], "eats": [0.4, 1.3, 2.0]}, "parts": {
		"one": [2.7, _bend(-0.08, 0.62, 0.60)], "two": [2.5, _bend(0.08, 0.80, 0.58)], "three": [2.8, _bend(-0.20, 0.52, 0.56)],
		"eats": [3.2, [[0, {"R": _t("R", -0.20, 0.98, 0.36)}], [0.24, {"R": _t("R", 0.02, 0.76, 0.58), "c": [0, 30, 0], "hr": [0, 18, 0], "h": [0, -0.10, -0.09]}], [0.32, {}], [0.56, {"R": _t("R", -0.055, 1.50, 0.205, FACE, [-0.7, -0.8, 0.2]), "c": [0, 4, 0], "hr": [0, 2, 0], "h": [0, -0.02, -0.02], "hd": [0, 5]}], [0.68, {"hd": [0, -2]}], [1, {"R": _t("R", -0.20, 0.98, 0.36), "hd": [0, 0], "c": [0, 14, 0]}]]],
		"looks": [4.0, [[0, {"R": HR, "c": [0, 4, 0]}], [0.5, {"c": [12, 0, 0], "hd": [6, -3]}], [1, {"c": [0, 6, 0], "hd": [0, 0]}]]]},
		"hits": {"one": 0.31, "two": 0.31, "three": 0.31}, "plan": [["one", 1, 2], ["two", 1, 2], ["three", 1, 1], ["eats", -1, 1], ["looks", 0, 1]]},
	"milk": {"sits": "sit", "look": [0, 0.45, 0.62], "eyes": {"looks": [0.8, 1.0, 1.6]}, "beside": [["bucket", 0, 0, 0.75, 0, 0.9]], "base": {"c": [0, 26, 0]}, "parts": {
		"milks": [1.3, [[0, {"R": _t("R", -0.075, 0.60, 0.46, UPT), "L": _t("L", 0.075, 0.55, 0.46, UPT), "hd": [8, 0]}], [0.25, {"R": {"p": [-0.07, 0.59, 0.62]}, "L": {"p": [0.07, 0.62, 0.62]}}], [0.5, {"R": {"p": [-0.075, 0.57, 0.62]}, "L": {"p": [0.075, 0.63, 0.62]}}], [0.75, {"R": {"p": [-0.07, 0.62, 0.62]}, "L": {"p": [0.07, 0.59, 0.62]}}], [1, {"R": {"p": [-0.075, 0.63, 0.62]}, "L": {"p": [0.075, 0.57, 0.62]}}]]],
		"looks": [3.6, [[0, {"R": _t("R", -0.10, 0.67, 0.50, UPT), "L": _t("L", 0.10, 0.67, 0.50, UPT), "c": [0, 20, 0]}], [0.3, {"L": _t("L", 0.24, 0.98, 0.50, {"y": [-0.2, 0.95, 0.1], "x": [-0.2, 0, 1]}), "c": [6, 10, 0]}], [0.5, {"L": {"p": [0.30, 0.94, 0.48]}}], [0.68, {"L": {"p": [0.22, 0.98, 0.50]}}], [1, {"L": _t("L", 0.10, 0.67, 0.50, UPT), "c": [0, 24, 0]}]]]},
		"hits": {"milks": 0.25}, "plan": [["milks", 7, 14], ["looks", 0, 1]]},
	# ------------------------------------------------ sitting
	"doze": {"sits": "sit", "look": [0, 0.2, 1.2], "eyes": {"wakes": [0.8, 1.2, 3.0]}, "base": CROSS_SIT.merged({"c": [0, 8, 0], "hd": [0, 20]}), "puff": 1.6, "k": 7.0, "kh": 9.0, "parts": {
		"sleeps": [9.0, [[0, {"hd": [4, 26], "c": [0, 9, 3]}], [0.30, {"hd": [6, 30], "c": [0, 11, 4]}], [0.55, {"hd": [6, 27], "c": [0, 9, 4]}], [0.80, {"hd": [8, 32], "c": [0, 12, 5]}], [1, {"hd": [4, 26], "c": [0, 9, 3]}]]],
		"slides": [6.0, [[0, {"hd": [4, 26], "c": [0, 9, 3]}], [0.60, {"hd": [14, 34], "c": [0, 14, 12]}], [0.68, {"hd": [0, 4], "c": [0, 4, -1]}], [0.80, {"hd": [-4, 10], "c": [0, 5, 0]}], [1, {"hd": [4, 26], "c": [0, 9, 3]}]]],
		"wakes": [5.5, [[0, {"hd": [4, 26], "c": [0, 9, 3]}], [0.22, {"hd": [0, -2], "c": [0, 1, 0]}], [0.50, {"hd": [10, -2], "c": [8, 0, 0]}], [0.70, {"hd": [-6, 2], "c": [-4, 1, 0]}], [1, {"hd": [4, 24], "c": [0, 8, 3]}]]]},
		"plan": [["sleeps", 3, 6], ["slides", 0, 1], ["sleeps", 1, 3], ["wakes", 0, 1]]},
	"bench": {"base": BENCH.merged({"c": [0, -6, 0]}), "look": [0.4, 1.0, 4.0], "eyes": {"sky": [1.0, 5.0, 6.0], "head": [0, 1.6, 5.0]}, "parts": {
		"rest": [7.0, [[0, LAP], [0.4, {"c": [6, -6, 0], "hd": [4, 0]}], [0.8, {"c": [-4, -7, 0], "hd": [-4, 0]}], [1, {"c": [0, -6, 0], "hd": [0, 0]}]]],
		"head": [7.5, [[0, LAP], [0.14, _two(0.09, 1.10, -0.10, {"y": [-0.2, -0.9, 0.1], "x": [0.9, -0.2, -0.1]}, [-1, 0.5, 0.1]).merged({"c": [0, -14, 0], "hd": [0, 2]})], [0.50, {"c": [3, -16, 0], "hd": [4, 0]}], [0.86, {"c": [0, -14, 0]}], [1, LAP.merged({"c": [0, -6, 0], "hd": [0, 0]})]]],
		"legs": [5.0, [[0, LAP.merged({"fL": [0.15, 0.62, 16, -14, 0], "fR": [-0.12, 0.70, -10, -16, 0]})], [0.30, {"fR": [0.05, 0.66, -6, -16, 0.12]}], [0.45, {"fR": [0.14, 0.70, 4, -16, 0.10]}], [0.75, {}], [0.88, {"fR": [0.0, 0.68, -6, -16, 0.11]}], [1, {"fR": [-0.12, 0.70, -10, -16, 0]}]]],
		"sky": [5.0, [[0, LAP], [0.3, {"c": [4, -10, 0], "hd": [4, -16]}], [0.7, {"c": [-4, -10, 0], "hd": [-6, -14]}], [1, {"c": [0, -6, 0], "hd": [0, 0]}]]]},
		"plan": [["rest", 1, 2], ["legs", 0, 1], ["head", 0, 1], ["rest", 1, 1], ["sky", 0, 1]]},
	"twine": {"sits": "sit", "look": [0, 0.82, 0.40], "eyes": {"looks": [0.8, 1.2, 3.0]}, "beside": [["life_coil", 0.10, 0, 0.62, 0, 1.0]], "base": {"c": [0, 10, 0]}, "cords": [[["R", 0, 0, 0.02], ["L", 0, 0, 0.02], 0.008, "#b39a6c"], [["L", 0, 0, 0.02], [0.10, 0.575, 0.50], 0.008, "#b39a6c"], [[0.10, 0.575, 0.50], [0.13, 0.04, 0.60], 0.009, "#b39a6c"], [["R", 0, 0, 0.02], [-0.13, 0.60, 0.44], 0.005, "#c9b48a"], [["R", 0, 0, 0.02], [-0.10, 0.60, 0.46], 0.005, "#c9b48a"], [[-0.13, 0.60, 0.44], [-0.17, 0.0, 0.62], 0.005, "#c9b48a"], [[-0.10, 0.60, 0.46], [-0.09, 0.0, 0.66], 0.005, "#c9b48a"]], "parts": {
		"twist": [2.2, [[0, {"R": _t("R", -0.12, 0.86, 0.38, ROPE_R), "L": _t("L", 0.08, 0.84, 0.38, ROPE_L)}], [0.22, {"R": {"p": [-0.11, 0.89, 0.39], "y": [0.85, 0.5, 0.1]}, "L": {"p": [0.08, 0.83, 0.38]}}], [0.40, {"R": {"p": [-0.07, 0.85, 0.40], "y": [0.25, 0.95, 0.1]}}], [0.58, {"R": {"p": [-0.12, 0.90, 0.38], "y": [0.85, 0.5, 0.1]}, "L": {"p": [0.09, 0.82, 0.38]}}], [0.78, {"R": {"p": [-0.06, 0.85, 0.40], "y": [0.25, 0.95, 0.1]}}], [1, {"R": {"p": [-0.12, 0.86, 0.38], "y": [0.55, 0.80, 0.15]}, "L": {"p": [0.08, 0.84, 0.38]}}]]],
		"pull": [2.4, [[0, {"R": _t("R", -0.12, 0.86, 0.38, ROPE_R), "L": _t("L", 0.08, 0.84, 0.38, ROPE_L)}], [0.35, {"R": {"p": [-0.20, 0.90, 0.36]}, "L": {"p": [0.22, 0.80, 0.40]}, "c": [4, 6, 0]}], [0.50, {}], [0.75, {"L": {"p": [0.06, 0.84, 0.38]}, "R": {"p": [-0.14, 0.86, 0.38]}, "c": [0, 10, 0]}], [1, {"R": {"p": [-0.12, 0.86, 0.38]}, "L": {"p": [0.08, 0.84, 0.38]}}]]],
		"looks": [4.5, [[0, {"R": _t("R", -0.12, 0.80, 0.38, ROPE_R), "L": _t("L", 0.10, 0.79, 0.38, ROPE_L), "c": [0, 4, 0]}], [0.5, {"c": [6, 2, 0], "hd": [4, -3]}], [1, {"c": [0, 6, 0], "hd": [0, 0]}]]]},
		"plan": [["twist", 4, 7], ["pull", 1, 1], ["twist", 2, 4], ["looks", -1, 1]]},
	"lyre": {"sits": "sit", "look": [0.1, 0.7, 1.0], "eyes": {"slow": [0.8, 1.3, 3.5]}, "beside": [[["life_lyre", 1.0, [0, 0, 0], [-10, 0, -9]], 0.045, 0.615, 0.20]], "base": {"c": [0, 6, 0], "L": _t("L", 0.17, 1.00, 0.125, {"y": [-0.3, 0.9, 0.2], "x": [-0.7, 0.1, 0.6]}, [0.9, -0.5, -0.3])}, "parts": {
		"plays": [2.4, [[0, {"R": _t("R", -0.02, 0.90, 0.30, {"y": [0.3, 0.8, 0.4], "x": [0.8, -0.3, -0.3]}), "hd": [6, 6]}], [0.12, {"R": {"p": [0.08, 0.88, 0.30]}}], [0.25, {"R": {"p": [-0.01, 0.93, 0.31]}, "L": {"p": [0.16, 1.03, 0.125]}}], [0.37, {"R": {"p": [0.09, 0.90, 0.30]}, "hd": [9, 10]}], [0.50, {"R": {"p": [-0.03, 0.90, 0.31]}, "c": [2, 8, 0]}], [0.62, {"R": {"p": [0.07, 0.87, 0.30]}, "L": {"p": [0.17, 0.98, 0.125]}}], [0.75, {"R": {"p": [-0.02, 0.94, 0.31]}, "hd": [5, 7]}], [0.88, {"R": {"p": [0.09, 0.91, 0.30]}}], [1, {"R": {"p": [-0.02, 0.90, 0.30]}, "hd": [6, 6], "c": [0, 6, 0], "L": {"p": [0.17, 1.00, 0.125]}}]]],
		"slow": [4.8, [[0, {"R": _t("R", -0.02, 0.90, 0.30, {"y": [0.3, 0.8, 0.4], "x": [0.8, -0.3, -0.3]}), "hd": [0, -2], "c": [0, 3, 0]}], [0.20, {"R": {"p": [0.09, 0.88, 0.30]}}], [0.34, {"R": {"p": [0.02, 0.98, 0.37]}, "c": [-4, 2, 0]}], [0.48, {"R": {"p": [-0.03, 0.93, 0.31]}}], [0.64, {"R": {"p": [0.09, 0.89, 0.30]}, "hd": [5, -4]}], [0.80, {"R": {"p": [0.0, 1.0, 0.38]}, "c": [4, 2, 0]}], [1, {"R": {"p": [-0.02, 0.90, 0.30]}, "hd": [0, -2], "c": [0, 3, 0]}]]]},
		"plan": [["plays", 3, 6], ["slow", 1, 2]]},
	"flute": {"sits": "sit", "holds": {"R": ["life_flute", [1.1, 1.5, 1.1], [0, 0.055, 0]]}, "look": [0, 0.8, 1.6], "base": {"c": [0, 5, 0], "R": _t("R", -0.015, 1.005, 0.335, {"y": [0.05, 0.62, -0.78], "x": [0.6, 0.55, 0.5]}, [-0.6, -0.9, 0.1]), "L": _t("L", 0.02, 1.075, 0.265, {"y": [-0.05, 0.62, -0.78], "x": [-0.6, 0.55, 0.5]}, [0.6, -0.9, 0.1])}, "parts": {
		"plays": [3.0, [[0, {"hd": [0, 6]}], [0.25, {"hd": [5, 8], "c": [4, 6, 2]}], [0.5, {"hd": [0, 4], "c": [0, 4, 0]}], [0.75, {"hd": [-5, 8], "c": [-4, 6, -2]}], [1, {"hd": [0, 6], "c": [0, 5, 0]}]]],
		"breath": [3.2, [[0, {}], [0.20, {"R": {"p": [-0.02, 0.90, 0.38]}, "L": {"p": [0.02, 0.96, 0.31]}, "hd": [0, -4], "c": [0, -1, 0]}], [0.62, {"hd": [6, -2]}], [0.90, {"R": {"p": [-0.015, 1.005, 0.335]}, "L": {"p": [0.02, 1.075, 0.265]}, "hd": [0, 6], "c": [0, 5, 0]}], [1, {}]]]},
		"plan": [["plays", 4, 7], ["breath", 1, 1]]},
	"tell": {"sits": "sit", "look": [0, 1.2, 1.8], "eyes": {"sneaks": [0.5, 1.1, 1.6], "big": [-0.5, 1.3, 1.8]}, "base": {"c": [0, 4, 0]}, "parts": _tells(), "plan": [["talks", 1, 3], ["big", 1, 1], ["talks", 1, 2], ["sneaks", 1, 1], ["strikes", 1, 1], ["talks", 0, 1]]},
	"listen": {"sits": "sit", "look": [0, 1.2, 1.8], "base": {"c": [0, 4, 0]}, "parts": _listens(), "plan": [["rapt", 1, 3], ["back", 0, 2], ["laughs", 1, 1], ["back", 1, 2]]},
	# ------------------------------------------------ wool, a tub, dice
	"wool": _wools(), "scrub": _scrubs(), "dice": _dice(), "dice_other": {"like": "dice", "with": "dice", "beside": []},
	"tafl": _tafl(), "tafl_other": {"like": "tafl", "with": "tafl", "beside": []},
	# ------------------------------------------------ standing about, and with one another
	"lean": {"holds": {"R": "life_crook"}, "hafted": true, "look": [0.5, 1.0, 14.0], "eyes": {"calls": [-3, 1.0, 14.0]}, "base": {"fL": [0.13, 0.02, 14, 0], "fR": [-0.12, -0.12, -20, 14], "h": [0.045, -0.02, 0.03]}, "parts": {
		"leans": [8.0, [[0, {"T": {"tip": [-0.04, 0.0, 0.52], "via": [-0.02, 1.25, 0.31], "a": 1.36, "b": 1.27, "x": [0, 0, 1], "eR": [-0.9, -0.5, 0.0], "eL": [0.9, -0.5, 0.0]}, "c": [0, 13, 3]}], [0.35, {"c": [8, 12, 3], "hd": [4, -2]}], [0.70, {"c": [-6, 13, 3], "hd": [-5, 0]}], [1, {"c": [0, 13, 3], "hd": [0, 0]}]]],
		"calls": [4.0, [[0, {"T": {"tip": [-0.20, 0.0, 0.40], "via": [-0.24, 1.25, 0.33], "a": 1.26, "x": [0, 0, 1], "eR": [-0.8, -0.6, -0.1]}, "L": HL, "c": [0, 2, 0], "h": [0.02, 0, 0]}], [0.28, {"L": _t("L", 0.085, 1.50, 0.215, {"y": [0.1, 1, 0.1], "x": [0.3, 0.1, 0.9]}, [0.8, -0.7, 0.1]), "c": [-10, -4, 0], "hd": [0, -6]}], [0.62, {"hd": [-4, -8]}], [0.82, {"L": _t("L", 0.22, 1.20, 0.26, UPT), "c": [0, 0, 0], "hd": [0, 0]}], [1, {"L": HL, "c": [0, 2, 0]}]]]},
		"plan": [["leans", 2, 4], ["calls", 0, 1]]},
	"lean_rail": {"look": [0.4, 0.9, 7.0], "eyes": {"hands": [0, 1.0, 0.7]}, "base": {"h": [0, -0.06, -0.06], "hr": [0, 16, 0], "c": [0, 22, 0], "fL": [0.14, 0.02, 12, 0], "fR": [-0.10, -0.24, -16, 22]}, "parts": {
		"rests": [7.5, [[0, {"R": {"p": [0.02, 1.135, 0.52], "y": [0.2, 0.95, 0.1], "x": [0.9, 0, 0.4], "e": [-0.95, -0.35, 0.3]}, "L": {"p": [-0.02, 1.135, 0.47], "y": [-0.2, 0.95, 0.1], "x": [-0.9, 0, 0.4], "e": [0.95, -0.35, 0.3]}}], [0.35, {"c": [7, 21, 0], "hd": [6, -6]}], [0.7, {"c": [-6, 22, 0], "hd": [-6, -4]}], [1, {"c": [0, 22, 0], "hd": [0, 0]}]]],
		"hands": [5.0, [[0, {"R": {"p": [-0.05, 1.14, 0.60], "y": [0.5, 0.8, 0.1], "x": [0.6, -0.1, 0.8], "e": [-0.9, -0.5, 0.2]}, "L": {"p": [0.05, 1.14, 0.60], "y": [-0.5, 0.8, 0.1], "x": [-0.6, -0.1, 0.8], "e": [0.9, -0.5, 0.2]}}], [0.3, {"R": {"p": [-0.03, 1.16, 0.60]}}], [0.45, {"R": {"p": [-0.05, 1.13, 0.61]}, "L": {"p": [0.04, 1.16, 0.60]}}], [0.7, {"hd": [0, 6]}], [1, {"L": {"p": [0.05, 1.14, 0.60]}, "hd": [0, 0]}]]]},
		"plan": [["rests", 2, 4], ["hands", 0, 1]]},
	"lean_wall": {"look": [0.4, 1.4, 6.0], "base": _crossed(-0.135).merged({"h": [0, -0.05, -0.15], "hr": [0, -8, 0], "c": [0, 2, 0], "fL": [0.13, 0.13, 14, 0], "fR": [-0.09, 0.05, -10, 0]}), "parts": {
		"rests": [8.0, [[0, {}], [0.3, {"c": [8, 2, 0], "hd": [6, 0]}], [0.7, {"c": [-6, 2, 0], "hd": [-8, 0]}], [1, {"c": [0, 2, 0], "hd": [0, 0]}]]],
		"foot": [9.0, [[0, {"fR": [-0.09, 0.05, -10, 0, 0]}], [0.10, {"fR": [-0.09, -0.04, -6, 40, 0.20], "h": [0.03, -0.05, -0.15]}], [0.18, {"fR": [-0.09, -0.14, -4, 62, 0.30]}], [0.50, {"hd": [6, 4]}], [0.84, {"hd": [0, 0]}], [0.92, {"fR": [-0.09, -0.02, -6, 30, 0.16]}], [1, {"fR": [-0.09, 0.05, -10, 0, 0], "h": [0, -0.05, -0.15]}]]]},
		"plan": [["rests", 1, 3], ["foot", 0, 1]]},
	"dance": {"with": "dance", "base": {"c": [0, 0, 0]}, "look": [0, 1.4, 2.4], "k": 20.0, "kh": 26.0, "puff": 1.6, "parts": {"steps": [3.6, _dance()]}, "plan": [["steps", 1, 1]]},
	"glima": {"with": "glima", "base": {}, "look": [-0.3, 0.8, 1.4], "k": 13.0, "puff": 2.0, "parts": _glima(1.0).merged({"round2": _glima(1.0).round, "heave2": _glima(-1.0).heave}), "plan": [["round", 1, 3], ["heave", 1, 2]]},
	"skim": {"holds": {"R": ["looseStone", 0.35, [0, 0.0, 0.03]]}, "look": [0, 0.2, 9.0], "eyes": {"finds": [0.0, 0, 0.5]}, "puff": 1.2, "k": 18.0, "kh": 34.0, "base": F1, "parts": {
		"finds": [3.4, [[0, HANG.merged({"c": [0, 4, 0]})], [0.34, {"R": _t("R", -0.10, 0.12, 0.46), "L": _t("L", 0.22, 0.60, 0.26), "c": [-8, 58, 0], "hr": [0, 34, 0], "h": [0, -0.44, -0.20]}], [0.44, {}], [0.74, {"R": _t("R", -0.12, 1.10, 0.34, UPR), "L": HL, "c": [0, 6, 0], "hr": [0, 0, 0], "h": [0, 0, 0], "hd": [0, 6]}], [0.88, {"R": {"p": [-0.12, 1.14, 0.34], "y": [-0.4, 0.8, 0.2]}}], [1, {"R": _t("R", -0.20, 1.04, 0.26, UPT), "hd": [0, 0]}]]],
		"skims": [2.6, [[0, {"R": _t("R", -0.20, 1.04, 0.26, UPT), "L": HL, "c": [0, 4, 0], "hr": [0, 0, 0], "h": [0, -0.02, 0]}], [0.26, {"R": _t("R", -0.56, 0.94, -0.18, {"y": [-0.3, 0.6, -0.7], "x": [-0.7, 0.1, 0.4]}, [-0.6, -0.3, -0.7]), "L": _t("L", 0.26, 1.10, 0.36), "c": [-42, 12, -8], "hr": [-22, 6, 0], "h": [-0.05, -0.13, -0.08], "fR": [-0.21, -0.14, -40, 0]}], [0.33, {}], [0.42, {"R": _t("R", -0.30, 0.80, 0.52, UPR, [-0.7, -0.5, -0.4]), "c": [6, 24, -8], "hr": [8, 14, 0], "h": [0.03, -0.15, 0.07]}], [0.50, {"R": _t("R", 0.18, 1.00, 0.48, UPR), "c": [34, 20, 0], "hr": [18, 12, 0], "L": HL, "fR": [-0.21, -0.14, -26, 24]}], [0.74, {"R": _t("R", -0.05, 0.98, 0.30), "c": [10, 6, 0], "hr": [4, 2, 0], "h": [0, -0.03, 0.02]}], [1, HANG.merged({"c": [0, 2, 0], "hr": [0, 0, 0], "h": [0, 0, 0], "fR": [-0.21, -0.14, -26, 0]})]]],
		"counts": [3.6, [[0, HANG.merged({"c": [0, 0, 0]})], [0.25, {"R": ON_HIP, "c": [4, -2, 0]}], [0.8, {"c": [-3, 0, 0], "hd": [0, 3]}], [1, {"c": [0, 0, 0], "hd": [0, 0]}]]]},
		"shows": {"finds": {"R": [0.38, 2]}, "skims": {"R": [0, 0.45]}, "counts": {"R": false}}, "hits": {"skims": 0.45}, "plan": [["finds", 1, 1], ["skims", 1, 1], ["counts", 1, 1]]},
	"ball": {"with": "ball", "look": [0, 1.2, 4.0], "k": 18.0, "kh": 30.0, "base": F1, "more": _ball, "parts": {"mine": [1.9, _throws()], "theirs": [1.9, _catches()], "mine2": [1.9, _catches()], "theirs2": [1.9, _throws()]}, "plan": [["mine", 1, 1], ["theirs", 1, 1]]},
	# ------------------------------------------------ children
	"tag": {"goes": true, "look": [0, 1.1, 3.0], "base": {}, "k": 12.0, "parts": {"runs": [0.9, [[0, {"R": _t("R", -0.16, 1.24, 0.46), "L": _t("L", 0.22, 1.12, 0.34)}], [0.5, {"R": _t("R", -0.16, 1.14, 0.38), "L": _t("L", 0.18, 1.26, 0.46)}], [1, {"R": _t("R", -0.16, 1.24, 0.46), "L": _t("L", 0.22, 1.12, 0.34)}]]]}, "plan": [["runs", 1, 1]]},
	"flee": {"goes": true, "look": [0, 1.2, 4.0], "eyes": {"back": [-2.5, 1.0, -1.6]}, "base": {}, "k": 12.0, "parts": {"runs": [0.8, [[0, _two(0.42, 1.24, 0.10, UPR, [-0.6, -0.8, -0.3])], [0.5, _two(0.40, 1.40, 0.14, UPR, [-0.6, -0.8, -0.3])], [1, _two(0.42, 1.24, 0.10, UPR, [-0.6, -0.8, -0.3])]]], "back": [0.8, [[0, _two(0.42, 1.24, 0.10, UPR, [-0.6, -0.8, -0.3])], [0.5, _two(0.38, 1.34, 0.18, UPR, [-0.6, -0.8, -0.3])], [1, _two(0.42, 1.24, 0.10, UPR, [-0.6, -0.8, -0.3])]]]}, "plan": [["runs", 2, 4], ["back", 1, 2]]},
	"play_ground": {"base": SQUAT.merged({"c": [0, 47, 0]}, true), "look": [0, 0.05, 0.46], "eyes": {"looks": [0.8, 0.9, 2.5]}, "beside": [["life_play", 0, 0, 0.47, 0, 1.0]], "also": {"cow": ["R", ["life_taflman", 1.8]]}, "parts": {
		"moves": [3.4, [[0, {"R": _t("R", -0.14, 0.12, 0.41), "L": _t("L", 0.20, 0.47, 0.20)}], [0.14, {"R": {"p": [-0.10, 0.09, 0.43]}}], [0.26, {"R": {"p": [-0.05, 0.14, 0.45]}}], [0.38, {"R": {"p": [-0.01, 0.09, 0.47]}}], [0.50, {"R": {"p": [0.03, 0.14, 0.48]}}], [0.62, {"R": {"p": [0.07, 0.09, 0.47]}, "c": [6, 49, 0]}], [0.82, {"R": {"p": [-0.10, 0.22, 0.37]}}], [1, {"R": {"p": [-0.14, 0.12, 0.41]}, "c": [0, 47, 0]}]]],
		"sets": [4.0, [[0, {"R": _t("R", -0.18, 0.20, 0.35), "L": _t("L", 0.16, 0.18, 0.39), "c": [0, 50, 0]}], [0.22, {"R": _t("R", -0.17, 0.08, 0.45, UPT), "L": _t("L", 0.17, 0.10, 0.49, UPT)}], [0.34, {}], [0.50, {"R": {"p": [-0.14, 0.20, 0.39]}}], [0.70, {"R": _t("R", -0.06, 0.08, 0.35, UPT), "L": {"p": [0.10, 0.18, 0.39]}}], [0.84, {}], [1, {"R": _t("R", -0.18, 0.20, 0.35), "L": _t("L", 0.16, 0.18, 0.39)}]]],
		"looks": [3.6, [[0, {"R": _t("R", -0.20, 0.47, 0.20), "L": _t("L", 0.20, 0.47, 0.20), "c": [0, 18, 0]}], [0.5, {"c": [10, 14, 0], "hd": [8, -6]}], [1, {"c": [0, 20, 0], "hd": [0, 0]}]]]},
		"plan": [["moves", 2, 4], ["sets", 1, 1], ["looks", 0, 1]]},
	"poke_fire": {"base": SQUAT.merged({"c": [0, 24, 0], "L": _t("L", 0.20, 0.50, 0.22)}, true), "holds": {"R": "life_stick"}, "hafted": true, "down": true, "look": [0, 0.15, 1.05], "eyes": {"looks": [0.8, 0.9, 2.5]}, "parts": {
		"pokes": [2.8, [[0, {"T": {"tip": [-0.04, 0.16, 0.98], "via": [-0.20, 0.62, 0.30], "a": 0.72, "down": true, "x": [1, 0, 0], "eR": [-0.7, -0.6, -0.4]}}], [0.18, {"T": {"tip": [-0.02, 0.10, 1.06], "via": [-0.20, 0.60, 0.34]}}], [0.34, {"T": {"tip": [0.03, 0.14, 1.02], "via": [-0.20, 0.62, 0.31]}}], [0.52, {"T": {"tip": [0.02, 0.09, 1.06], "via": [-0.20, 0.60, 0.34]}}], [0.70, {"T": {"tip": [-0.08, 0.12, 1.02]}}], [1, {"T": {"tip": [-0.04, 0.16, 0.98], "via": [-0.20, 0.62, 0.30]}}]]],
		"lifts": [3.6, [[0, {"T": {"tip": [-0.04, 0.16, 0.98], "via": [-0.20, 0.62, 0.30], "a": 0.72, "down": true, "x": [1, 0, 0], "eR": [-0.7, -0.6, -0.4]}}], [0.30, {"T": {"tip": [-0.02, 0.72, 0.96], "via": [-0.18, 0.60, 0.32]}, "c": [0, 16, 0], "hd": [0, -4]}], [0.60, {"T": {"tip": [0.02, 0.76, 0.96]}}], [1, {"T": {"tip": [-0.04, 0.16, 0.98], "via": [-0.20, 0.62, 0.30]}, "c": [0, 24, 0], "hd": [0, 0]}]]]},
		"plan": [["pokes", 2, 4], ["lifts", 0, 1]]},
	"bake": {"base": SQUAT.merged({"c": [0, 22, 0], "L": _t("L", 0.20, 0.50, 0.22)}, true), "holds": {"R": "life_pan"}, "hafted": true, "down": true, "look": [-0.25, 0.32, 0.95], "eyes": {"looks": [0.8, 0.9, 2.5]}, "parts": {
		"holds": [3.4, [[0, {"T": {"tip": [-0.30, 0.34, 0.88], "via": [-0.29, 0.62, 0.28], "a": 0.72, "down": true, "x": [1, 0, 0], "eR": [-0.7, -0.6, -0.4]}}], [0.30, {"T": {"tip": [-0.27, 0.33, 0.90]}, "c": [2, 23, 0]}], [0.42, {"T": {"tip": [-0.33, 0.34, 0.86]}}], [0.54, {"T": {"tip": [-0.27, 0.33, 0.90]}}], [0.66, {"T": {"tip": [-0.31, 0.34, 0.87]}}], [1, {"T": {"tip": [-0.30, 0.34, 0.88], "via": [-0.29, 0.62, 0.28]}, "c": [0, 22, 0]}]]],
		"looks": [4.2, [[0, {"T": {"tip": [-0.30, 0.34, 0.88], "via": [-0.29, 0.62, 0.28], "a": 0.72, "down": true, "x": [1, 0, 0], "eR": [-0.7, -0.6, -0.4]}}], [0.26, {"T": {"tip": [-0.14, 0.52, 0.70], "via": [-0.26, 0.74, 0.14]}, "c": [0, 16, 0], "hd": [0, 4]}], [0.44, {"L": _t("L", -0.08, 0.66, 0.60, {"y": [-0.6, 0.6, 0.3], "x": [-0.5, -0.3, 0.8]})}], [0.52, {"L": {"p": [-0.09, 0.63, 0.61]}}], [0.62, {"L": {"p": [-0.02, 0.72, 0.54]}}], [0.78, {"L": _t("L", 0.20, 0.50, 0.22), "T": {"tip": [-0.17, 0.50, 0.74], "via": [-0.26, 0.70, 0.18]}}], [1, {"T": {"tip": [-0.30, 0.34, 0.88], "via": [-0.29, 0.62, 0.28]}, "c": [0, 22, 0], "hd": [0, 0]}]]]},
		"plan": [["holds", 2, 3], ["looks", 1, 1]]},
	"take_up_yoke": _yoke_up(), "set_down_yoke": _yoke_down(), "hang_lantern": _nailed(true), "take_lantern": _nailed(false),
}.merged(_gestures())

# ---------------------------------------------------------------- what he goes with


# ---------------------------------------------------------------- what moves by itself

## The brush over the boards before him and back, along them.
static func _strokes(y: float, c: float) -> Array:
	var o := {"y": [0.15, 0.15, 0.95], "x": [0.0, -0.95, 0.15]}
	return [[0, {"R": _t("R", -0.30, y, 0.35, o), "c": [-10, c, 0], "h": [-0.01, -0.01 * (c - 7), 0]}], [0.42, {"R": _t("R", 0.20, y + 0.02, 0.36, o), "c": [12, c + 1, 0], "h": [0.03, -0.01 * (c - 7), 0]}], [0.52, {"R": {"p": [0.22, y - 0.06, 0.34]}}], [0.92, {"R": {"p": [-0.28, y - 0.07, 0.35]}, "c": [-10, c + 1, 0], "h": [-0.01, -0.01 * (c - 7), 0]}], [1, {"R": {"p": [-0.30, y, 0.35]}}]]

## The dough gives under her hands and draws itself together again, and lies turned after every fold.
static func _dough(_m: Man, A: Doings.At) -> void:
	var d: Node3D = A.by[0]
	var want := smoothstep(0.10, 0.45, A.u) * (1.0 - smoothstep(0.55, 1.0, A.u)) if A.part == "push" else 0.0
	A.own.flat = lerpf(A.own.get("flat", 0.0), want, 0.15)
	if A.part == "fold" and A.own.get("was", "") != "fold": A.own.turn = A.own.get("turn", 0.0) + 1.3
	A.own.was = A.part
	d.rotation.y = lerpf(d.rotation.y, A.own.get("turn", 0.0), 0.05)
	var f: float = A.own.flat
	d.scale = Vector3(1.0 + 0.10 * f, 1.0 - 0.38 * f, 1.0 + 0.34 * f)

## The fish goes with his left hand into the basket, and the next one comes up with it.
static func _cod(m: Man, A: Doings.At) -> void:
	var c: Node3D = A.extra.get("fish")
	if c == null: return
	c.visible = A.part == "next" and not m.far
	if not c.visible: return
	var g := m.f.to_local(m.f.place("L").global_position) + Vector3(-0.06, -0.05, 0.02)
	var lies := Vector3(0.02, 0.835 + A.up, 0.50)
	var k := smoothstep(0.08, 0.20, A.u) * (1.0 - smoothstep(0.76, 0.86, A.u))
	c.transform = Transform3D(Basis(Vector3.BACK, -0.5 * k), lies.lerp(g, k))

static func _throws() -> Array:
	return [[0, _two(0.09, 1.10, 0.36, UPT).merged({"c": [0, 6, 0], "h": [0, -0.02, 0], "hr": [0, 0, 0]})], [0.22, {"R": _t("R", -0.36, 0.96, -0.14, UPR, [-0.4, -0.3, -0.9]), "L": _t("L", 0.22, 1.20, 0.36), "c": [-24, 6, 0], "hr": [-10, 2, 0], "h": [0, -0.06, -0.06]}], [0.36, {"R": _t("R", -0.18, 1.16, 0.56, UPR), "c": [8, 10, 0], "hr": [6, 4, 0], "h": [0, -0.01, 0.06]}], [0.46, {"R": {"p": [-0.12, 1.42, 0.56]}, "c": [12, 2, 0]}], [0.80, HANG.merged({"c": [0, 2, 0], "hr": [0, 0, 0], "h": [0, -0.01, 0]})], [1, _two(0.16, 1.06, 0.34, UPT)]]

static func _catches() -> Array:
	return [[0, _two(0.16, 1.06, 0.34, UPT).merged({"c": [0, 6, 0], "h": [0, -0.03, 0]})], [0.40, _two(0.17, 1.18, 0.44, UPT).merged({"c": [0, 4, 0], "h": [0, -0.05, 0.02]})], [0.66, _two(0.10, 1.22, 0.46, UPT)], [0.74, _two(0.085, 1.16, 0.38, UPT).merged({"c": [0, 9, 0], "h": [0, -0.06, -0.03]})], [1, _two(0.09, 1.10, 0.36, UPT).merged({"c": [0, 6, 0], "h": [0, -0.02, 0]})]]

## One ball between the two: he with the clock has it, and draws it wherever it is.
static func _ball(m: Man, A: Doings.At) -> void:
	var w: Fig = A.own.get("with")
	var b: Node3D = A.own.get("ball")
	if b == null:
		b = Fig.thing("life_ball")
		b.top_level = true
		m.f.add_child(b)
		A.own.ball = b
		A.by.append(b)
	var leads := w == null or not is_instance_valid(w) or w.get_instance_id() >= m.f.get_instance_id()
	b.visible = leads
	if not leads: return
	var mine := A.part.begins_with("mine") == (not A.part.ends_with("2"))
	var from := m.f if mine or w == null else w
	var to := w if mine and w != null else m.f
	var hand := from.place("R").global_transform * Vector3(0.0, 0.0, 0.07)
	var held := (from.place("R").global_position + from.place("L").global_position) * 0.5
	var far := (to.place("R").global_position + to.place("L").global_position) * 0.5
	var u := A.u
	var at := held.lerp(hand, smoothstep(0.04, 0.16, u))
	if u > 0.37:
		if not A.own.has("flew"): A.own.flew = hand
		var k := clampf((u - 0.37) / 0.31, 0.0, 1.0)
		at = (A.own.flew as Vector3).lerp(far, k) + Vector3(0, 4.0 * k * (1.0 - k) * 0.16 * (A.own.flew as Vector3).distance_to(far), 0)
	else: A.own.erase("flew")
	b.global_position = at
	b.rotation += Vector3(0.11, 0.05, 0) if u > 0.37 and u < 0.68 else Vector3.ZERO

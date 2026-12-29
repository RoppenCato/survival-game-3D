class_name Trolls
extends Object
## The trolls (docs/state/trolls.md): what they look like is laid on here, how each kind fights stands in KIND, `spawn` sets one in the world.
## One that fights is src/troll.gd, how its body stands on the ground src/troll_body.gd. How they are made: tools/sculpt/trolls.

static var _mats := {}

## The hide, the hair and the eyes, each a material shared by all of a kind.
static func material(kind: String, part: String) -> ShaderMaterial:
	var what := "hair" if part.begins_with("hair") else "eye" if part.begins_with("eye") else "skin"
	var key := kind + what
	if _mats.has(key): return _mats[key]
	var m := ShaderMaterial.new()
	m.shader = load({"hair": "res://shaders/troll_hair.gdshader", "eye": "res://shaders/troll_eye.gdshader", "skin": "res://shaders/troll.gdshader"}[what])
	if what == "skin": m.set_shader_parameter("hide", load("res://models/troll_hide.png"))
	var own: Dictionary = LOOK.get(kind, {}).get(what, {})
	for k: String in own: m.set_shader_parameter(k, own[k])
	_mats[key] = m
	return m

## How coarse the hide is, how the hair is cut and what the eyes are like, by kind.
const LOOK := {
	"troll_brute": {"skin": {"grain": 1.5, "rough": 1.0}, "hair": {"locks": 5.0}},
	"troll_stokk": {"skin": {"grain": 1.6, "rough": 0.8}, "hair": {"locks": 4.0, "sway": 0.02}, "eye": {"iris": Color(0.42, 0.24, 0.10), "wide": 0.76, "pupil": 0.30, "gleam": Color(0.80, 0.70, 0.45)}},
	"troll_mosa": {"skin": {"grain": 1.8, "rough": 0.7}, "hair": {"locks": 4.0, "sway": 0.02}, "eye": {"iris": Color(0.40, 0.34, 0.14), "wide": 0.80, "pupil": 0.32, "gleam": Color(0.80, 0.70, 0.45)}},
	"troll_kvist": {"skin": {"grain": 2.0, "rough": 0.6}, "hair": {"locks": 4.0, "sway": 0.03}, "eye": {"iris": Color(0.42, 0.46, 0.20), "wide": 0.80, "pupil": 0.36, "gleam": Color(0.80, 0.70, 0.45)}},
	"troll_grastein": {"skin": {"grain": 1.2, "rough": 1.0}, "hair": {"locks": 4.0, "sway": 0.02}, "eye": {"iris": Color(0.46, 0.45, 0.36), "wide": 0.78, "pupil": 0.28, "gleam": Color(0.80, 0.76, 0.60)}},
	"troll_harung": {"skin": {"grain": 2.6, "rough": 0.5}, "hair": {"locks": 4.0, "sway": 0.03}, "eye": {"iris": Color(0.32, 0.22, 0.10), "wide": 0.84, "pupil": 0.42, "gleam": Color(0.80, 0.70, 0.45)}},
	"troll_thurs": {"skin": {"grain": 0.70, "rough": 1.0}, "hair": {"locks": 4.5, "wave": 0.5, "sway": 0.03}, "eye": {"iris": Color(0.55, 0.62, 0.64), "wide": 0.84, "pupil": 0.20, "rays": 0.35, "gleam": Color(0.80, 0.92, 0.95)}},
	"troll_old": {"skin": {"grain": 0.20, "rough": 1.2, "veil": 2.8}, "hair": {"locks": 4.0, "wave": 0.6, "sway": 0.02, "veil": 2.8}, "eye": {"veil": 2.8, "iris": Color(0.60, 0.50, 0.26), "wide": 0.86, "pupil": 0.22, "rays": 0.4, "gleam": Color(0.90, 0.80, 0.50)}},
	"troll_jutul": {"skin": {"grain": 2.2, "rough": 0.7}, "hair": {"locks": 5.0, "sway": 0.02}, "eye": {"iris": Color(0.47, 0.47, 0.33), "wide": 0.64, "pupil": 0.15, "rays": 0.5, "gleam": Color(0.86, 0.86, 0.60)}},
	"troll_crawler": {"skin": {"grain": 3.0, "rough": 0.7}, "hair": {"locks": 3.0, "sway": 0.02}, "eye": {"iris": Color(0.70, 0.71, 0.64), "wide": 0.80, "pupil": 0.13, "rays": 0.12, "gleam": Color(0.92, 0.95, 0.80)}},
}

## A figure out of game/models/troll_*.glb in its own materials.
static func dress(f: Fig) -> Fig:
	for n: String in f.parts: (f.parts[n] as MeshInstance3D).material_override = material(f.kind, n)
	return f

# ---------------------------------------------------------------- those that fight

## A blow. clip: its movement; wind: until when in it he draws back; hit: when it lands; end: when he is done (seconds into the movement, as in tools/sculpt/trolls/moves_*.py). from, least: how far off he begins it;
## off: how far to the side one may stand. how: "spot" (at: how far before him it comes down, wide: how far round that it strikes), "sweep" (from one side to the other, out to reach, nobody nearer than near),
## "grab", "lob" (a stone thrown). d: how hard, times the kind's dmg; crush: a shield does not stop it; w: how gladly; cd: how long until he does it again; then: the blow he may go on with.
static func _blow(o: Dictionary) -> Dictionary:
	var q := {"n": o.clip, "from": 3.6, "least": 0.0, "off": 0.6, "d": 1.0, "w": 1.0, "cd": 0.0, "rest": 0.5, "arc": 1.2, "go": 0.0, "reach": 3.0, "heavy": true, "ring": 1.0}
	q.merge(o, true)
	q.dur = q.end - q.wind
	q.hits = q.hit                             # by the movement's own clock
	q.hit = (q.hits - q.wind) / q.dur          # and as Foes and Fight count it: a part of the stroke
	return q

## r: how thick he is; tall; walk, run: metres a second; pace: how far one round of each carries him; turn: how fast he turns, radians a second, and aim, while he draws back; knees: so much on his legs brings him down,
## for so long; fire: how much he minds a torch; day: daylight makes a stone of him; room: how wide a ring he needs.
static var KIND := {
	"brute": {"n": "Troll", "foe": true, "boss": true, "troll": true, "firm": true, "hp": 520.0, "dmg": 44.0, "see": 20.0, "r": 0.85, "len": 0.9, "tall": 3.3, "scale": 1.0, "wide": 0.95,
		"walk": 1.55, "run": 4.9, "trot": 1.6, "pace": [1.68, 4.55], "turn": 1.9, "aim": 1.1, "wait": [0.35, 1.3], "voice": "brute", "knees": 120.0, "down": 4.6, "fire": 0.35, "day": true, "falls": 3.6, "room": 17.0, "atk": [
			_blow({"clip": "slam", "wind": 1.50, "hit": 1.62, "end": 3.0, "how": "spot", "at": 2.95, "wide": 1.15, "least": 1.7, "from": 4.1, "off": 0.45, "crush": true, "d": 1.15, "w": 1.2, "rest": 0.7}),
			_blow({"clip": "sweep", "wind": 1.12, "hit": 1.36, "end": 2.6, "how": "sweep", "reach": 3.9, "near": 1.15, "from": 3.9, "least": 1.2, "off": 1.1, "over": [-1.3, 1.7], "secs": [1.17, 1.62], "d": 0.8, "w": 1.3, "then": "back", "rest": 0.35}),
			_blow({"clip": "back", "wind": 0.60, "hit": 0.84, "end": 2.1, "how": "sweep", "reach": 3.8, "near": 1.15, "over": [1.7, -1.4], "secs": [0.64, 1.08], "d": 0.7, "w": 0.0, "rest": 0.5}),
			_blow({"clip": "stamp", "wind": 0.80, "hit": 0.94, "end": 1.9, "how": "spot", "at": 0.45, "wide": 1.45, "from": 1.9, "off": 3.2, "crush": true, "d": 0.7, "w": 1.6, "rest": 0.3}),
			_blow({"clip": "grab", "wind": 0.80, "hit": 1.02, "end": 2.1, "how": "grab", "reach": 3.2, "near": 0.9, "from": 3.3, "least": 1.3, "off": 0.8, "arc": 0.62, "d": 0.2, "w": 0.7, "cd": 9.0, "rest": 0.4}),
			_blow({"clip": "lob", "wind": 1.85, "hit": 2.0, "end": 3.0, "how": "lob", "from": 24.0, "least": 7.5, "off": 0.5, "d": 0.9, "w": 1.0, "cd": 4.0, "crush": true, "rest": 0.4})]},
	"thurs": {"n": "Rime-thurs", "foe": true, "boss": true, "troll": true, "firm": true, "hp": 1500.0, "dmg": 62.0, "see": 17.0, "r": 1.6, "len": 2.4, "tall": 9.8, "scale": 2.7, "big": 3.0, "far": 900.0, "wide": 2.2, "foot": 0.80, "over": 2.2, "slow": 2.0, "stand": 7.0,
		"walk": 2.0, "run": 4.7, "trot": 2.1, "pace": [5.70, 9.38], "turn": 0.75, "aim": 0.55, "wait": [0.5, 1.6], "voice": "thurs", "knees": 230.0, "down": 6.5, "kneels": 1.15, "fire": 0.0, "day": true, "bears": 5.0, "hardens": 6.0, "falls": 6.0, "thuds": 3.95, "room": 26.0, "stone": 1.5, "tears": 1.55, "wades": 3.2, "atk": [
			_blow({"clip": "slam", "wind": 2.30, "hit": 2.53, "end": 5.0, "how": "spot", "at": 5.6, "long": 6.0, "wide": 1.0, "big": 1.9, "least": 5.0, "from": 11.8, "off": 0.30, "crush": true, "d": 1.2, "w": 1.3, "rest": 0.6}),
			_blow({"clip": "sweep", "wind": 1.85, "hit": 2.25, "end": 4.3, "how": "sweep", "reach": 11.6, "near": 4.4, "from": 11.0, "least": 4.6, "off": 1.0, "over": [-1.2, 1.6], "secs": [1.95, 2.62], "d": 0.85, "w": 1.1, "rest": 0.5}),
			_blow({"clip": "heel", "wind": 1.15, "hit": 1.36, "end": 2.8, "how": "spot", "at": -2.5, "side": -1.1, "wide": 2.0, "big": 1.6, "from": 5.6, "off": 3.2, "behind": 1.6, "crush": true, "d": 0.8, "w": 1.6, "rest": 0.4}),
			_blow({"clip": "stamp", "wind": 1.40, "hit": 1.62, "end": 3.1, "how": "spot", "at": 1.6, "side": 1.3, "wide": 1.75, "big": 1.6, "from": 3.9, "off": 1.7, "crush": true, "d": 0.8, "w": 1.6, "rest": 0.4}),
			_blow({"clip": "swat", "wind": 1.30, "hit": 1.55, "end": 3.4, "how": "spot", "at": 4.9, "side": 0.9, "wide": 1.7, "big": 1.7, "from": 6.9, "least": 2.6, "off": 0.55, "crush": true, "d": 0.9, "w": 1.2, "rest": 0.5}),
			_blow({"clip": "lob", "wind": 3.0, "hit": 3.23, "end": 4.7, "how": "lob", "from": 40.0, "least": 13.0, "off": 0.4, "d": 1.0, "w": 1.0, "cd": 7.0, "crush": true, "rest": 0.6})]},
	"jutul": {"n": "Troll", "foe": true, "boss": true, "troll": true, "firm": true, "hands": true, "hp": 480.0, "dmg": 58.0, "see": 22.0, "r": 0.55, "len": 0.7, "tall": 4.1, "scale": 1.0, "wide": 0.62, "foot": 0.22, "over": 0.9, "slow": 0.9, "stand": 3.1,
		"feel": [["thiL", "shiL", 0.15, 1.0, "leg"], ["shiL", "footL", 0.13, 1.0, "leg"], ["thiR", "shiR", 0.15, 1.0, "leg"], ["shiR", "footR", 0.13, 1.0, "leg"], ["hips", "spine2", 0.28, 1.0, "body"], ["spine2", "chest", 0.32, 1.0, "body"],
			["armL", "foreL", 0.13, 0.8, "arm"], ["foreL", "handL", 0.12, 0.9, "arm"], ["armR", "foreR", 0.13, 0.8, "arm"], ["foreR", "handR", 0.12, 0.9, "arm"], ["neck", "head", 0.20, 1.7, "head"], ["head", "head", 0.24, 2.0, "head"]],
		"walk": 1.6, "run": 5.0, "trot": 1.7, "pace": [2.24, 4.33], "turn": 2.6, "aim": 1.5, "wait": [0.2, 0.8], "voice": "jutul", "knees": 145.0, "down": 2.8, "fire": 0.15, "day": true, "bears": 2.0, "hardens": 3.0, "falls": 4.4, "thuds": 2.6, "kneels": 0.6, "room": 17.0, "stone": 0.30, "tears": 0.70, "atk": [
			_blow({"clip": "snuff", "wind": 1.12, "hit": 1.28, "end": 2.2, "how": "snuff", "reach": 3.9, "from": 3.6, "least": 1.2, "off": 0.6, "arc": 0.8, "d": 0.0, "w": 0.0, "cd": 5.0, "heavy": false, "rest": 0.1}),
			_blow({"clip": "rake", "wind": 0.90, "hit": 1.08, "end": 2.2, "how": "sweep", "reach": 3.7, "near": 0.9, "from": 3.6, "least": 0.8, "off": 1.1, "over": [-1.2, 1.4], "secs": [0.95, 1.30], "d": 0.75, "w": 1.3, "then": "back", "rest": 0.3}),
			_blow({"clip": "back", "wind": 0.55, "hit": 0.74, "end": 1.9, "how": "sweep", "reach": 3.7, "near": 0.9, "over": [1.2, -1.4], "secs": [0.60, 0.95], "d": 0.7, "w": 0.0, "rest": 0.4}),
			_blow({"clip": "stab", "wind": 1.05, "hit": 1.20, "end": 2.6, "how": "spot", "at": 2.35, "wide": 0.75, "big": 0.6, "from": 3.3, "least": 1.2, "off": 0.45, "crush": true, "d": 1.1, "w": 1.0, "rest": 0.5}),
			_blow({"clip": "lob", "wind": 1.42, "hit": 1.58, "end": 2.5, "how": "lob", "from": 20.0, "least": 6.0, "off": 0.5, "d": 0.6, "w": 0.9, "cd": 3.5, "heavy": false, "rest": 0.3})]},
	"crawler": {"n": "Troll", "foe": true, "troll": true, "firm": true, "hands": true, "hp": 290.0, "dmg": 38.0, "see": 15.0, "r": 0.5, "len": 1.0, "tall": 1.35, "scale": 1.0, "wide": 0.55, "foot": 0.16, "over": 0.55, "slow": 0.55,
		"solid": ["head", "chest", "spine1", "hips"], "feel": [["hips", "spine1", 0.22, 1.0, "body"], ["spine1", "chest", 0.25, 1.0, "body"], ["chest", "neck", 0.22, 1.1, "body"], ["neck", "head", 0.20, 1.6, "head"], ["head", "head", 0.24, 1.8, "head"],
			["armL", "foreL", 0.12, 0.8, "arm"], ["foreL", "handL", 0.11, 0.8, "leg"], ["armR", "foreR", 0.12, 0.8, "arm"], ["foreR", "handR", 0.11, 0.8, "leg"], ["thiL", "shiL", 0.12, 0.8, "leg"], ["shiL", "footL", 0.11, 0.8, "leg"], ["thiR", "shiR", 0.12, 0.8, "leg"], ["shiR", "footR", 0.11, 0.8, "leg"]],
		"walk": 1.15, "run": 5.0, "trot": 1.2, "pace": [0.92, 2.19], "turn": 4.6, "aim": 3.0, "wait": [0.1, 0.6], "voice": "crawler", "knees": 42.0, "down": 2.2, "fire": 1.0, "day": true, "bears": 1.6, "hardens": 2.4, "falls": 3.5, "room": 12.0, "atk": [
			_blow({"clip": "bite", "wind": 0.55, "hit": 0.68, "end": 1.25, "how": "bite", "reach": 2.15, "from": 2.1, "off": 0.5, "arc": 0.55, "d": 1.0, "w": 1.3, "heavy": false, "rest": 0.35}),
			_blow({"clip": "claw", "wind": 0.60, "hit": 0.75, "end": 1.22, "how": "sweep", "reach": 2.35, "near": 0.0, "from": 2.3, "off": 0.9, "over": [-1.2, 0.9], "secs": [0.63, 0.86], "d": 0.75, "w": 1.0, "heavy": false, "then": "bite", "rest": 0.25}),
			_blow({"clip": "coil", "wind": 0.62, "hit": 0.63, "end": 0.66, "how": "leap", "from": 8.0, "least": 3.0, "off": 0.5, "d": 1.15, "w": 1.6, "cd": 3.5, "rest": 0.5})]},
	"tussar": {"n": "The tussar", "troll": true, "hp": 1.0, "dmg": 0.0, "see": 0.0, "r": 0.3, "len": 0.3, "tall": 2.3, "scale": 1.0, "walk": 1.0, "run": 1.0, "pace": [1.0, 1.0], "wait": [1.0, 2.0], "turn": 1.0, "aim": 0.0, "voice": "tussar", "day": true, "room": 14.0, "atk": []},      # looked at in the arena
	"old": {"n": "The very old one", "foe": true, "boss": true, "troll": true, "firm": true, "hp": 560.0, "dmg": 46.0, "see": 40.0, "r": 1.5, "len": 1.5, "tall": 2.6, "scale": 1.0, "big": 9.0, "far": 900.0, "wide": 1.0, "slow": 3.0,
		"feel": [["handL", "f11L", 1.45, 1.0, "handL"], ["handR", "f11R", 1.45, 1.0, "handR"], ["foreL", "handL", 1.7, 0.6, "handL"], ["foreR", "handR", 1.7, 0.6, "handR"], ["head", "head", 2.5, 0.5, "head"], ["lidR", "lidR", 0.55, 3.0, "eye"]],
		"walk": 1.25, "run": 1.25, "pace": [11.0, 11.0], "turn": 0.10, "aim": 0.0, "wait": [1.2, 2.6], "voice": "old", "day": true, "room": 17.0, "sore": 150.0, "atk": [
			_blow({"clip": "slam", "wind": 1.90, "hit": 2.14, "end": 6.2, "how": "hand", "wide": 1.9, "from": 60.0, "d": 1.1, "w": 1.5, "crush": true, "up": 4.9}),
			_blow({"clip": "sweep", "wind": 1.85, "hit": 1.90, "end": 5.4, "how": "hand", "wide": 1.5, "from": 60.0, "d": 0.8, "w": 1.0, "cd": 9.0, "crush": true, "secs": [1.88, 2.98]}),
			_blow({"clip": "breath", "wind": 2.65, "hit": 2.75, "end": 5.4, "how": "breath", "from": 60.0, "d": 0.0, "w": 1.6, "cd": 24.0, "heavy": false})]}
}

## One more, set out in the world. kind: brute, crawler, jutul, thurs. o: what Foe lets its maker say (once, den, home, leash, see, dm, wk, dummy) and `under`, a function that tells how high the ground is
## where he is not on the land's own (a built hall). Under the rock (Cave) he stands on the cave's floor by himself.
static func one(kind: String, x: float, z: float, o := {}) -> Troll:
	match kind:
		"crawler": return TrollCrawler.new(kind, x, z, o)
		"thurs": return TrollThurs.new(kind, x, z, o)
		"jutul": return TrollLean.new(kind, x, z, o)
		"old": return TrollOld.new(kind, x, z, o)
		"tussar": return TrollGuests.new(kind, x, z, o)
	return Troll.new(kind, x, z, o)

## What a dead one has for him who kills him, and what is in the stone the day makes of him: a hide is no hide any more, but what he had swallowed is there.
const GIVES := {"brute": {"trollHide": 2, "trollTooth": 2, "trollHeart": 1}, "thurs": {"trollHide": 4, "trollTooth": 2, "trollHeart": 1}, "jutul": {"trollHide": 1, "trollTooth": 1, "trollHeart": 1}, "crawler": {"trollHide": 1, "trollTooth": 1, "trollHeart": 1}, "old": {"trollHide": 3, "silver": 40}}
const IN_STONE := {"brute": {"silver": 12, "trollTooth": 1, "stone": 5}, "thurs": {"silver": 30, "trollTooth": 2, "stone": 10}, "jutul": {"silver": 16, "stone": 4}, "crawler": {"silver": 6, "stone": 3}}

## What E does by one of them (Play.what): take what he leaves, or break the stone he has become.
static func what(add: Callable, at: Vector3) -> void:
	for b: Foe in Beasts.list:
		if not b is Troll or b.alive or (b as Troll).looted or b.fig == null or not b.visible: continue
		var c: Vector3 = b.fig.bone("chest").origin if b.st == "dead" else b.p
		if absf(b.p.y - at.y) > 2.5: continue
		var far: float = Vector2(c.x - at.x, c.z - at.z).length() - b.K.r * b.size
		if far > 2.2: continue
		if b.st == "dead" and b.gone > b.K.get("falls", 1.3): add.call("Take the hide", c.x, minf(c.y + 0.8, at.y + 1.9), c.z, far - 1.0, (b as Troll).gives, {"who": b})
		elif b.st == "stone" and b.turned >= 1.0: add.call("Break the stone", c.x, at.y + 1.6, c.z, far - 0.4, (b as Troll).breaks, {"who": b})

## One of the friendly family, for Folk's list or anywhere a Soul's `fig` is wanted: who: stokk (the father), mosa (the mother, the least one on her hip), kvist (the young one), grastein (the old one), harung (a child).
static func person(who: String) -> Fig:
	var f := dress(Fig.beast("troll_" + who))
	TrollFolk.new(f)
	return f

static func spawn(kind: String, x: float, z: float, o := {}) -> Foe:
	return Beasts.make(kind, x, z, o)

# ---------------------------------------------------------------- what all of them do to the world

## What each says (docs/state/sound-names.md, "The trolls"): what happens, by its name there. "tell" is the breath before a blow.
const VOICE := {
	"brute": {"idle": "brute_breath", "notice": "brute_sniff", "grunt": "brute_grunt", "tell": "brute_tell", "roar": "brute_roar", "hurt": "brute_hurt", "die": "brute_die", "step": "brute_step", "slam": "brute_slam", "fall": "brute_slam"},
	"old": {"step": "old_step", "idle": "old_breath", "tell": "old_tell", "roar": "old_note", "slam": "old_hand", "swing": "old_drag", "hurt": "old_hurt", "leaves": "old_note"},
	"crawler": {"idle": "crawl_breath", "notice": "crawl_click", "tell": "crawl_tell", "roar": "crawl_shriek", "hurt": "crawl_hurt", "die": "crawl_die", "step": "crawl_nails", "slam": "crawl_drop", "fall": "crawl_drop", "bite": "crawl_click"},
	"jutul": {"idle": "lean_whisper", "notice": "lean_wake", "grunt": "lean_fingers", "tell": "lean_tell", "roar": "lean_laugh", "swing": "lean_swing", "throw": "lean_throw", "slam": "lean_slam", "fall": "lean_fall", "hurt": "lean_hurt", "die": "lean_die", "step": "lean_step", "snuff": "lean_snuff"},
	"thurs": {"idle": "thurs_groan", "notice": "thurs_notice", "rise": "thurs_rise", "lies": "thurs_lies", "breath": "thurs_breath", "swing": "thurs_swing", "throw": "thurs_throw", "grunt": "thurs_ice", "tell": "thurs_tell", "roar": "thurs_roar", "hurt": "thurs_hurt", "die": "thurs_die", "step": "thurs_step", "slam": "thurs_slam", "fall": "thurs_fall"}}
## What sounds the same whoever does it: the name, how loud, how high.
const ALL := {"swing": ["swish_great", 1.5, 0.62], "throw": ["swish_great", 1.3, 0.75], "slam": ["leap_slam", 1.6, 0.6], "fall": ["thud", 2.0, 0.42], "kneel": ["thud", 1.5, 0.5], "grab": ["thud", 0.9, 0.9], "step": ["thud", 0.5, 0.62],
	"bite": ["bite", 1.0, 0.9], "stone": ["to_stone", 1.2, 1.0], "crack": ["stone_shatter", 0.9, 1.0]}
static func say(kind: String, what: String, at: Vector3, v := 1.0, rate := 1.0) -> void:
	var n: String = VOICE.get(kind, {}).get(what, "")
	if n: Snd.at(n, at, v, rate)
	elif ALL.has(what): Snd.at(ALL[what][0], at, v * ALL[what][1], rate * ALL[what][2])

## Something heavy comes down: dust in a ring, clods, small stones that jump all round. The picture never shakes.
static func thump(at: Vector3, big := 1.0) -> void:
	var on := Bits.under(at)
	if on == "water":
		Bits.splash(at.x, at.z, 1.4 * big)
		return
	Bits.cloud(at, Vector3.ZERO, minf(2.2 * big, 3.0))
	for i in 6:
		var u := Vector3(sin(i * TAU / 6.0 + big), 0, cos(i * TAU / 6.0 + big))
		Bits.cloud(at + u * 0.9 * big, u * 1.6, minf(1.2 * big, 1.7))
	if on == "": Bits.burst("clod", at, int(16 * big), 1.0 * big, 1.5)
	Bits.burst("stone", at, int(10 * big), 0.8 * big, 1.3)
	Bits.burst("stone", at, int(14 * big), 3.2 * big, 0.75)      # what lay loose round about leaps up where it lies

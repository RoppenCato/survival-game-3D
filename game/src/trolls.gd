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
}

## One more, set out in the world. kind: brute, crawler, jutul, thurs. o: what Foe lets its maker say (once, den, home, leash, see, dm, wk, dummy) and `under`, a function that tells how high the ground is
## where he is not on the land's own (a built hall). Under the rock (Cave) he stands on the cave's floor by himself.
static func spawn(kind: String, x: float, z: float, o := {}) -> Foe:
	return Beasts.make(kind, x, z, o)

# ---------------------------------------------------------------- what all of them do to the world

## What each says (docs/state/sound-names.md, "The trolls"): what happens, by its name there. "tell" is the breath before a blow.
const VOICE := {
	"brute": {"idle": "brute_breath", "notice": "brute_sniff", "grunt": "brute_grunt", "tell": "brute_tell", "roar": "brute_roar", "hurt": "brute_hurt", "die": "brute_die", "step": "brute_step", "slam": "brute_slam", "fall": "brute_slam"},
	"crawler": {"idle": "crawl_breath", "notice": "crawl_click", "tell": "crawl_tell", "roar": "crawl_shriek", "hurt": "crawl_hurt", "die": "crawl_die", "step": "crawl_nails", "slam": "crawl_drop", "fall": "crawl_drop"},
	"jutul": {"idle": "lean_whisper", "notice": "lean_chuckle", "grunt": "lean_fingers", "tell": "lean_tell", "roar": "lean_chuckle", "hurt": "lean_hurt", "die": "lean_die", "step": "lean_step", "snuff": "lean_snuff"},
	"thurs": {"idle": "thurs_groan", "notice": "thurs_groan", "grunt": "thurs_ice", "tell": "thurs_tell", "roar": "thurs_roar", "hurt": "thurs_hurt", "die": "thurs_die", "step": "thurs_step", "slam": "thurs_slam", "fall": "thurs_slam"}}
## What sounds the same whoever does it: the name, how loud, how high.
const ALL := {"swing": ["swish_great", 1.5, 0.62], "throw": ["swish_great", 1.3, 0.75], "slam": ["leap_slam", 1.6, 0.6], "fall": ["thud", 2.0, 0.42], "kneel": ["thud", 1.5, 0.5], "grab": ["thud", 0.9, 0.9], "step": ["thud", 0.5, 0.62],
	"stone": ["to_stone", 1.2, 1.0], "crack": ["stone_shatter", 0.9, 1.0]}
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
	Bits.cloud(at, Vector3.ZERO, 2.2 * big)
	for i in 6:
		var u := Vector3(sin(i * TAU / 6.0 + big), 0, cos(i * TAU / 6.0 + big))
		Bits.cloud(at + u * 0.9 * big, u * 1.6, 1.2 * big)
	if on == "": Bits.burst("clod", at, int(16 * big), 1.0 * big, 1.5)
	Bits.burst("stone", at, int(10 * big), 0.8 * big, 1.3)
	Bits.burst("stone", at, int(14 * big), 3.2 * big, 0.75)      # what lay loose round about leaps up where it lies

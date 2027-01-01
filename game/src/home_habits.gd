class_name HomeHabits
extends RefCounted
## Who does what at his home: the callings and habits of his fellows and of Arnor, and the errands only a home has, beside those of the villages (src/acts.gd). Plain data; src/hird_home.gd lives by it. All of it mine
## (Ross), after who they are in waters.json, "fellows", and docs/reference-life.md; how a row reads is told in src/acts.gd.

## Callings of the villages' that fit each, what is his own ("warden": he makes the round; "singer", "teller"), and how he stands with nothing in his hands (Ways.HANDS).
const TAGS := {"sven": ["fisher", "singer"], "eskil": ["farmer", "warden"], "dunstan": ["woodcutter"], "vagn": ["hunter", "quiet_one"], "signe": ["fisher", "shipwright"], "gro": ["cook", "farmer"], "wilfred": ["carter", "farmer"],
	"tola": ["weaver", "herbs", "quiet_one"], "stig": ["cooper", "warden", "teller"], "hrafn": ["woodcutter", "teller"], "hervor": ["farmer", "hunter"], "skuli": ["farmer", "fisher"], "arnor": ["smith"], "butcher": ["butcher", "kitchen"]}
const STANDS := {"sven": "fisher", "signe": "fisher", "tola": "weaver", "gro": "weaver", "arnor": "smith"}
const FIGHTS := ["shield", "axe", "sword", "wall", "spear", "torch"]      ## who is good at one of these practises

## Three or four things a day, at an hour, by which one comes to know them.
const HABIT := {
	"butcher": [[6.5, "h_carve"], [9.4, "h_wood"], [12.6, "h_doze"], [14.0, "h_carve"], [17.0, "h_carve"], [20.1, "h_tafl"]],
	"arnor": [[6.5, "h_grind"], [6.7, "smith"], [9.8, "h_yard"], [12.3, "whittle"], [15.0, "bench"], [20.0, "h_tafl"]],
	"sven": [[6.4, "angle"], [10.4, "net"], [13.0, "h_doze"], [16.0, "goods"], [20.2, "h_lyre"]], "eskil": [[6.6, "h_round"], [9.9, "h_spar"], [12.8, "h_doze"], [17.2, "h_round"]],
	"dunstan": [[7.0, "split"], [9.7, "h_spar"], [14.6, "split"], [19.8, "h_tafl"]], "vagn": [[6.2, "look"], [11.0, "h_hone"], [15.2, "whittle"], [17.6, "h_wood"]],
	"signe": [[6.8, "h_net"], [11.2, "goods"], [14.0, "lapnet"], [17.4, "look"]], "gro": [[6.6, "h_wood"], [10.6, "cut"], [16.2, "pot"], [17.6, "h_sweep"]],
	"wilfred": [[7.2, "water"], [11.0, "goods"], [15.0, "h_wood"], [19.4, "h_tafl"]], "tola": [[7.0, "h_herbs"], [11.0, "weave"], [14.6, "spin"], [17.0, "weed"]],
	"stig": [[6.4, "h_round"], [10.2, "bench"], [13.2, "h_doze"], [17.0, "h_round"], [19.6, "h_tell"]], "hrafn": [[7.4, "h_wood"], [10.0, "h_spar"], [15.0, "split"], [20.2, "h_tell"]],
	"hervor": [[7.2, "h_hone"], [9.8, "h_spar"], [14.2, "weed"], [16.4, "h_glima"]], "skuli": [[7.8, "h_wood"], [10.1, "h_spar"], [13.4, "h_glima"], [18.0, "h_poke"]]}

## His own errands. "ring", "yard", "table", "before", "gate", "edge", "new": src/home_ground.gd.
const WORK := ["h_carve", "h_grind"]      ## only while he has something in hand (Crafts.has_work)
const MORE := {
	"h_carve": {"who": ["butcher"], "w": 9.0, "wet": 9.0, "h": [6.4, 19.4], "again": 0.0, "twice": true, "steps": [{"to": "board", "do": "cut", "t": [45, 80], "r": 60, "talk": false}]},
	"h_grind": {"who": ["smith"], "w": 6.0, "wet": 6.0, "h": [6.4, 19.4], "again": 0.2, "twice": true, "steps": [{"to": "stone", "do": "hone", "t": [35, 60], "r": 60, "talk": false}]},
	"h_new": {"who": ["all"], "w": 7.0, "eve": 2.0, "wet": 0.0, "h": [5.4, 21.4], "with": 2, "again": 0.5, "key": "look", "steps": [{"to": "new", "do": "", "t": [6, 10], "r": 60}]},
	"h_wood": {"who": ["all"], "not": ["smith"], "w": 1.0, "wet": 0.8, "eve": 0.8, "h": [5.4, 20.8], "best": [16.6, 18.4], "again": 3.0, "key": "firewood", "steps": [
		{"to": "pile", "do": "take_up", "t": [2, 3]},
		{"to": "fire", "by": "last", "load": "firewood", "do": "feed_fire", "t": [8, 12], "leave": "flare", "r": 60}]},
	"h_poke": {"who": ["all"], "w": 0.3, "wet": 1.0, "eve": 1.0, "h": [5.4, 21.6], "again": 4.0, "steps": [{"to": "fire", "do": "poke_fire", "t": [16, 26]}]},
	"h_warm": {"who": ["all"], "w": 0.3, "wet": 1.4, "eve": 0.8, "h": [5.4, 21.6], "best": [5.4, 7.6], "with": 2, "again": 3.0, "steps": [{"to": "fire", "do": "warm", "t": [18, 30]}]},
	"h_sweep": {"who": ["woman", "carter", "shield"], "w": 0.7, "h": [7.0, 18.4], "again": 6.0, "day": 1, "steps": [{"to": "before", "do": "sweep", "t": [22, 34]}]},
	"h_round": {"who": ["warden"], "w": 1.0, "wet": 0.7, "eve": 0.9, "h": [6.0, 21.6], "again": 3.5, "steps": [
		{"to": "gate", "or": ["view", "stroll"], "do": "lookout", "t": [7, 11], "r": 60},
		{"to": "stroll", "t": [3.2, 4.8], "least": 9, "r": 45, "by": "last"},
		{"to": "view", "or": "stroll", "do": "lookout", "t": [7, 11], "least": 8, "r": 60, "other": true},
		{"to": "stroll", "t": [3.2, 4.8], "least": 9, "r": 45, "by": "last", "other": true}]},
	"h_yard": {"who": ["smith"], "w": 0.8, "h": [8.0, 18.6], "again": 3.0, "key": "look", "steps": [      # what has been built, a smith looks over
		{"to": "door", "or": ["before", "stroll"], "own": false, "do": "", "t": [5, 8], "r": 50},
		{"to": "stroll", "t": [3.2, 4.8], "least": 7, "r": 45, "by": "last"}]},
	"h_herbs": {"who": ["herbs", "cook"], "w": 0.8, "h": [6.6, 18.0], "when": ["spring", "summer", "autumn"], "again": 5.0, "steps": [{"to": "meadow", "do": "pick", "t": [24, 36], "r": 46}]},
	"h_net": {"who": ["sea"], "w": 1.6, "h": [6.4, 18.6], "again": 3.0, "with": 2, "key": "net", "steps": [{"to": "edge", "do": "net", "t": [40, 60], "r": 70}]},
	"h_hone": {"who": ["fighter", "hunter"], "w": 0.8, "wet": 0.8, "h": [7.0, 18.6], "again": 4.0, "steps": [{"to": "gate", "or": ["stroll"], "do": "hone", "t": [22, 34], "r": 40}]},
	"h_doze": {"who": ["all"], "not": ["smith", "cook"], "w": 0.25, "h": [11.8, 17.0], "best": [12.4, 13.8], "again": 9.0, "day": 1, "steps": [{"to": "seat", "do": "doze", "t": [50, 80]}]},
	"h_twine": {"who": ["sea", "old", "woodcutter"], "w": 0.6, "wet": 1.2, "h": [7.6, 18.6], "again": 4.0, "steps": [{"to": "seat", "do": "twine", "t": [34, 52]}]},
	"h_spar": {"who": ["fighter"], "w": 1.3, "h": [7.6, 18.0], "best": [9.4, 11.4], "with": 2, "again": 4.0, "key": "drill", "steps": [{"to": "yard", "do": "spar", "t": [26, 38], "talk": false}]},
	"h_glima": {"who": ["man", "fighter"], "not": ["smith", "cooper"], "w": 0.5, "h": [10.0, 18.6], "with": 2, "again": 6.0, "steps": [{"to": "yard", "do": "glima", "t": [16, 24], "talk": false}]},
	"h_dice": {"who": ["man"], "w": 0.35, "h": [11.4, 18.4], "best": [12.0, 13.6], "with": 2, "again": 5.0, "steps": [{"to": "yard", "do": "dice", "t": [44, 70], "talk": false}]},
	"h_tafl": {"who": ["all"], "w": 0.35, "wet": 1.8, "eve": 2.0, "h": [11.4, 22.0], "with": 2, "again": 4.0, "steps": [{"to": "table", "do": "tafl", "t": [70, 110], "talk": false}]},
	"h_lyre": {"who": ["singer"], "w": 0.0, "eve": 3.0, "h": [18.8, 21.6], "again": 2.0, "steps": [{"to": "logs", "do": "lyre", "t": [70, 100]}]},
	"h_tell": {"who": ["teller"], "w": 0.0, "eve": 2.4, "h": [18.8, 21.6], "again": 2.0, "steps": [{"to": "logs", "do": "tell", "t": [60, 90]}]}}

## What is done on a seat, done on the ground: the same with the hands so much lower (src/doings_of.gd's numbers are for a seat of 0.45 m).
const LOW := {"eat_bowl": "eat_low", "whittle": "whittle_low", "comb": "comb_low", "lyre": "lyre_low", "tell": "tell_low", "listen": "listen_low", "net": "net_low", "warm_sit": "warm_low"}
const LOWER := 0.36

## What one of them is at, for the small line under his name (Angus, GD, 2026-12-31: "try what they are doing in the second line"); by the errand. What is not here (a meal, a sleeper) one sees for oneself, and his calling stands there instead.
const SAYS := {"h_carve": "cutting up a beast", "h_grind": "putting an edge on", "water": "fetching water", "split": "splitting wood", "firewood": "seeing to the fire", "h_wood": "seeing to the fire", "h_poke": "seeing to the fire", "pot": "cooking", "fish": "hanging fish", "angle": "fishing", "cut": "cutting up supper",
	"mow": "mowing", "rake": "raking hay", "weed": "in the garden", "spin": "spinning", "wash": "washing", "take_in": "taking in the wash", "weave": "weaving", "smith": "at the forge", "tool": "at the forge", "bench": "at the bench", "net": "mending nets",
	"lapnet": "mending nets", "h_net": "mending nets", "whittle": "whittling", "fire_whittle": "whittling", "goods": "carrying goods", "h_sweep": "sweeping", "h_round": "on his round", "h_herbs": "picking herbs", "h_hone": "honing a blade",
	"h_twine": "making rope", "h_spar": "at practice", "h_glima": "wrestling", "h_dice": "at dice", "h_tafl": "at tafl", "h_lyre": "playing", "h_tell": "telling a story"}

static var _book: Array = []
static func book() -> Array:
	if _book.is_empty():
		var o := {}
		for n: String in LOW: o[LOW[n]] = _lower(Doings.of(n))
		_book = [o, {}]
	return _book

static func _lower(r: Dictionary) -> Dictionary:
	r = r.duplicate(true)
	r.sits = "sit_ground"
	if r.has("base"): r.base = _key(r.base)
	for k: String in r.parts: r.parts[k] = [r.parts[k][0], (r.parts[k][1] as Array).map(func(q: Array) -> Array: return [q[0], _key(q[1])])]
	if r.has("look"): r.look = _down(r.look)
	for k: String in r.get("eyes", {}): r.eyes[k] = _down(r.eyes[k]) if not r.eyes[k][0] is Array else r.eyes[k].map(func(q: Array) -> Array: return [q[0], _down(q[1])])
	for b: Array in r.get("beside", []): if b[2] > 0.3: b[2] -= LOWER
	for c: Array in r.get("cords", []): for i in 2: if not c[i][0] is String and c[i][1] > 0.3: c[i] = _down(c[i])
	return r

static func _down(v: Variant) -> Array: return [v[0], v[1] - LOWER, v[2]]

static func _key(k: Dictionary) -> Dictionary:
	k = k.duplicate(true)
	for w: String in ["R", "L"]: if k.get(w) is Dictionary and k[w].has("p"): k[w].p = _v(k[w].p)
	if k.has("T"): for w: String in ["tip", "via"]: if k.T.has(w): k.T[w] = _v(k.T[w])
	return k

static func _v(p: Variant) -> Variant: return p - Vector3(0, LOWER, 0) if p is Vector3 else _down(p)
